#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# voucha.sh — One-command Lightsail deployment & ops CLI for Voucha
# Usage:
#   voucha.sh --deploy   First-time setup (auto-installs Node/git/curl, build, systemd, proxy, TLS)
#   voucha.sh --update   Pull origin/main, rebuild, restart, verify HTTP 200
#   voucha.sh --status   Show service state, RAM/disk, git SHA, & live health
#   voucha.sh --backup   Snapshot .env, systemd, proxy & data into lab/backups
#   voucha.sh --env      Push local .env to server (chmod 600) and restart
#   voucha.sh --logs     Follow live systemd logs
#   voucha.sh --restart  Restart voucha.service
# ==============================================================================

SSH_HOST="${SSH_HOST:-lightsail2}"
REPO_URL="${REPO_URL:-https://github.com/deyoungjohn/voucha.git}"
DOMAIN="${DOMAIN:-voucha.incepture.dev}"
APP_PORT="${APP_PORT:-41780}"
SERVICE_NAME="${SERVICE_NAME:-voucha}"
LAB_DIR="${LAB_DIR:-$HOME/Projects/voucha-lab}"
LOCAL_ENV="${LOCAL_ENV:-$LAB_DIR/voucha/.env}"
BACKUP_DIR="${BACKUP_DIR:-$LAB_DIR/backups}"

usage() {
  cat << EOF
Usage: $(basename "$0") <flag>

Flags:
  --deploy    First-time server setup (auto-installs deps, clone, build, systemd, proxy, TLS)
  --update    Pull latest main on $SSH_HOST, rebuild, restart, and health-check
  --status    Check systemd state, memory, disk, deployed commit, and HTTP health
  --backup    Download timestamped backup (.env, systemd, proxy, data) to $BACKUP_DIR
  --refresh   Run a staggered live leaderboard refresh on $SSH_HOST (and install 6h timer)
  --seed-100  Discover & audit 100+ active Solana mainnet traders into the leaderboard on $SSH_HOST
  --watch-check Run proactive Watchlist Guardian check & send Telegram degradation alerts
  --sync-kols   Sync 100-1000 real Solana KOL/SNS wallets into kol-registry.json on $SSH_HOST
  --telegram-setup Register Telegram webhook & bot commands using ~/voucha/.env on $SSH_HOST
  --sync-agent-wallet Upload local ~/.voucha/agent-wallet.json to $SSH_HOST (chmod 600) & restart
  --env       Upload local .env to $SSH_HOST and restart service
  --logs      Stream live journalctl logs for $SERVICE_NAME
  --restart   Restart $SERVICE_NAME on $SSH_HOST
  --help      Show this help
EOF
}

find_local_env() {
  for candidate in "$LOCAL_ENV" "$LAB_DIR/voucha/apps/web/.env.local" "$LAB_DIR/.env"; do
    if [ -f "$candidate" ]; then
      echo "$candidate"
      return 0
    fi
  done
  return 1
}

sync_env() {
  local found_env=""
  if found_env="$(find_local_env)"; then
    local missing=()
    for var in VOUCHA_SESSION_SECRET VOUCHA_VAULT_ENCRYPTION_KEY TELEGRAM_WEBHOOK_SECRET VOUCHA_INTERNAL_SECRET; do
      local val
      val="$(grep -E "^${var}=" "$found_env" | head -n1 | cut -d= -f2- | tr -d '"' | tr -d "'" || true)"
      if [ -z "$val" ]; then
        missing+=("$var")
      fi
    done
    if [ "${#missing[@]}" -gt 0 ]; then
      echo "[env] ABORTED: $found_env is missing required security secrets: ${missing[*]}" >&2
      echo "[env] Add them to $found_env first (or pull from $SSH_HOST:~/voucha/.env) so --env does not wipe remote secrets." >&2
      return 1
    fi
    echo "[env] Uploading $found_env -> $SSH_HOST:~/voucha/.env (chmod 600)..."
    ssh "$SSH_HOST" "mkdir -p ~/voucha"
    scp -q "$found_env" "$SSH_HOST:~/voucha/.env"
    ssh "$SSH_HOST" "chmod 600 ~/voucha/.env"
    echo "[env] Synced."
  else
    echo "[env] No local .env found — leaving remote .env untouched (or seeding from .env.example)."
  fi
}

cmd_deploy() {
  echo "=== [deploy] Deploying Voucha to $SSH_HOST ($DOMAIN -> 127.0.0.1:$APP_PORT) ==="

  ssh "$SSH_HOST" bash -s -- "$REPO_URL" "$DOMAIN" "$APP_PORT" "$SERVICE_NAME" << 'REMOTE'
set -euo pipefail
REPO_URL="$1"
DOMAIN="$2"
APP_PORT="$3"
SERVICE_NAME="$4"
APP_DIR="$HOME/voucha"

# Load nvm/fnm/volta paths if present in non-interactive SSH shells
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
if [ -s "$HOME/.nvm/nvm.sh" ]; then
  # shellcheck disable=SC1091
  . "$HOME/.nvm/nvm.sh"
fi

echo "[1/5] Ensuring git, curl, and Node.js 20 LTS are installed..."
install_pkg_base() {
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -y
    sudo apt-get install -y curl git ca-certificates gnupg
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y curl git ca-certificates
  elif command -v yum >/dev/null 2>&1; then
    sudo yum install -y curl git ca-certificates
  else
    echo "Unsupported package manager — install curl, git, and Node.js 20 manually." >&2
    exit 1
  fi
}

if ! command -v git >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
  install_pkg_base
fi

NEED_NODE=0
if ! command -v node >/dev/null 2>&1; then
  NEED_NODE=1
else
  NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
  if [ "$NODE_MAJOR" -lt 18 ]; then
    echo "Found Node.js v$(node -v) (< 18) — upgrading to Node.js 20 LTS..."
    NEED_NODE=1
  fi
fi

if [ "$NEED_NODE" -eq 1 ]; then
  echo "Installing Node.js 20 LTS..."
  if command -v apt-get >/dev/null 2>&1; then
    install_pkg_base
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt-get install -y nodejs
  elif command -v dnf >/dev/null 2>&1; then
    curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo -E bash -
    sudo dnf install -y nodejs
  elif command -v yum >/dev/null 2>&1; then
    curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo -E bash -
    sudo yum install -y nodejs
  else
    echo "Unsupported OS for automatic Node.js install." >&2
    exit 1
  fi
fi

echo "Using Node $(node -v) & npm $(npm -v)"

echo "[2/5] Cloning or updating $APP_DIR..."
if [ ! -d "$APP_DIR/.git" ]; then
  if [ -d "$APP_DIR" ]; then
    TMP_ENV=""
    if [ -f "$APP_DIR/.env" ]; then
      TMP_ENV="$(mktemp)"
      cp "$APP_DIR/.env" "$TMP_ENV"
    fi
    rm -rf "$APP_DIR"
    git clone "$REPO_URL" "$APP_DIR"
    if [ -n "$TMP_ENV" ]; then
      mv "$TMP_ENV" "$APP_DIR/.env"
      chmod 600 "$APP_DIR/.env"
    fi
  else
    git clone "$REPO_URL" "$APP_DIR"
  fi
fi
cd "$APP_DIR"
git fetch origin main
git checkout main
git pull --ff-only origin main

if [ ! -f "$APP_DIR/.env" ]; then
  cp "$APP_DIR/.env.example" "$APP_DIR/.env"
  chmod 600 "$APP_DIR/.env"
  echo "WARNING: Created $APP_DIR/.env from .env.example — fill in COINGECKO_API_KEY and GEMINI_API_KEY, then run: voucha.sh --env"
fi

echo "[3/5] Installing dependencies & building..."
npm ci
NODE_OPTIONS="--max-old-space-size=1536" npm run build

echo "[4/5] Installing systemd service ($SERVICE_NAME.service)..."
NPX_BIN="$(command -v npx)"
NODE_BIN_DIR="$(dirname "$(command -v node)")"
sudo tee "/etc/systemd/system/${SERVICE_NAME}.service" > /dev/null << EOF
[Unit]
Description=Voucha Solana Veracity Web App
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$APP_DIR/apps/web
EnvironmentFile=$APP_DIR/.env
Environment=PATH=$NODE_BIN_DIR:/usr/local/bin:/usr/bin:/bin
Environment=NODE_ENV=production
Environment=HOST=127.0.0.1
Environment=PORT=$APP_PORT
Environment=NODE_OPTIONS=--max-old-space-size=384
ExecStart=$NPX_BIN next start -H 127.0.0.1 -p $APP_PORT
Restart=always
RestartSec=3
MemoryMax=512M

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now "${SERVICE_NAME}"
sudo systemctl restart "${SERVICE_NAME}"

echo "[5/5] Configuring reverse proxy for $DOMAIN..."
if command -v caddy >/dev/null 2>&1 && [ -f /etc/caddy/Caddyfile ]; then
  if ! grep -q "$DOMAIN" /etc/caddy/Caddyfile; then
    sudo tee -a /etc/caddy/Caddyfile > /dev/null << EOF

$DOMAIN {
    reverse_proxy 127.0.0.1:$APP_PORT
}
EOF
    sudo systemctl reload caddy
    echo "Added $DOMAIN to /etc/caddy/Caddyfile and reloaded Caddy."
  else
    echo "$DOMAIN already present in /etc/caddy/Caddyfile."
  fi
elif command -v nginx >/dev/null 2>&1; then
  if [ ! -f "/etc/nginx/sites-available/${SERVICE_NAME}" ]; then
    sudo tee "/etc/nginx/sites-available/${SERVICE_NAME}" > /dev/null << EOF
server {
    server_name $DOMAIN;

    location / {
        proxy_pass http://127.0.0.1:$APP_PORT;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
EOF
    sudo ln -sf "/etc/nginx/sites-available/${SERVICE_NAME}" "/etc/nginx/sites-enabled/${SERVICE_NAME}"
    sudo nginx -t && sudo systemctl reload nginx
    if command -v certbot >/dev/null 2>&1; then
      sudo certbot --nginx -d "$DOMAIN" --non-interactive --agree-tos --register-unsafely-without-email || true
    fi
    echo "Configured Nginx for $DOMAIN."
  else
    echo "Nginx config for $SERVICE_NAME already exists."
  fi
else
  echo "No Caddy or Nginx detected — installing Caddy for automatic HTTPS..."
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get install -y debian-keyring debian-archive-keyring apt-transport-https
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg --yes
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list > /dev/null
    sudo apt-get update -y
    sudo apt-get install -y caddy
    sudo tee -a /etc/caddy/Caddyfile > /dev/null << EOF

$DOMAIN {
    reverse_proxy 127.0.0.1:$APP_PORT
}
EOF
    sudo systemctl enable --now caddy
    sudo systemctl reload caddy
    echo "Installed Caddy and configured $DOMAIN."
  else
    echo "Configure your reverse proxy manually to http://127.0.0.1:$APP_PORT."
  fi
fi

sleep 2
for i in $(seq 1 20); do
  if curl -fsS -o /dev/null "http://127.0.0.1:$APP_PORT/app" 2>/dev/null; then
    echo "Local health (127.0.0.1:$APP_PORT/app): HTTP 200 OK"
    exit 0
  fi
  sleep 1
done

echo "WARNING: Service did not respond on 127.0.0.1:$APP_PORT within 15s — recent logs:" >&2
sudo journalctl -u "${SERVICE_NAME}" -n 25 --no-pager >&2
exit 1
REMOTE

  if find_local_env >/dev/null 2>&1; then
    sync_env
    ssh "$SSH_HOST" "sudo systemctl restart ${SERVICE_NAME}"
  fi
}

cmd_update() {
  echo "=== [update] Updating Voucha on $SSH_HOST ==="
  ssh "$SSH_HOST" bash -s -- "$APP_PORT" "$SERVICE_NAME" << 'REMOTE'
set -euo pipefail
APP_PORT="$1"
SERVICE_NAME="$2"
APP_DIR="$HOME/voucha"

export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh"

cd "$APP_DIR"
OLD_LOCK="$(sha256sum package-lock.json | awk '{print $1}')"
git fetch origin main
git checkout main
git pull --ff-only origin main
NEW_LOCK="$(sha256sum package-lock.json | awk '{print $1}')"

if [ "$OLD_LOCK" != "$NEW_LOCK" ]; then
  echo "[update] package-lock.json changed — running npm ci..."
  npm ci
else
  echo "[update] Dependencies unchanged — skipping npm ci."
fi

echo "[update] Stopping ${SERVICE_NAME} to free RAM for Next.js build..."
sudo systemctl stop "${SERVICE_NAME}" || true
build_status=0
NODE_OPTIONS="--max-old-space-size=1536" npm run build || build_status=$?
sudo systemctl start "${SERVICE_NAME}"
if [ "$build_status" -ne 0 ]; then
  echo "[update] Build failed (exit $build_status) — restarted ${SERVICE_NAME}." >&2
  exit "$build_status"
fi

sleep 2
for i in $(seq 1 20); do
  if curl -fsS -o /dev/null "http://127.0.0.1:$APP_PORT/app" 2>/dev/null; then
    echo "[update] Live! Commit: $(git log -1 --oneline)"
    exit 0
  fi
  sleep 1
done

echo "[update] Health check failed — recent logs:" >&2
sudo journalctl -u "${SERVICE_NAME}" -n 25 --no-pager >&2
exit 1
REMOTE
}

cmd_status() {
  echo "=== [status] Voucha on $SSH_HOST ($DOMAIN) ==="
  ssh "$SSH_HOST" bash -s -- "$DOMAIN" "$APP_PORT" "$SERVICE_NAME" << 'REMOTE'
set -euo pipefail
DOMAIN="$1"
APP_PORT="$2"
SERVICE_NAME="$3"
APP_DIR="$HOME/voucha"

echo "--- Service ---"
sudo systemctl status "${SERVICE_NAME}" --no-pager -n 5 || true

echo ""
echo "--- Git Commit ---"
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" log -1 --pretty='format:%h %ad %s (%an)' --date=short
  echo ""
else
  echo "Not deployed at $APP_DIR"
fi

echo ""
echo "--- Endpoint Health ---"
curl -sS -o /dev/null -w "Local  /app         -> HTTP %{http_code} (%{time_total}s)\n" "http://127.0.0.1:$APP_PORT/app" || echo "Local /app -> UNREACHABLE"
curl -sS -o /dev/null -w "Local  /actions.json-> HTTP %{http_code} (%{time_total}s)\n" "http://127.0.0.1:$APP_PORT/actions.json" || echo "Local /actions.json -> UNREACHABLE"
curl -sS -o /dev/null -w "Public https://$DOMAIN/app -> HTTP %{http_code} (%{time_total}s)\n" "https://$DOMAIN/app" 2>/dev/null || echo "Public https://$DOMAIN/app -> UNREACHABLE"

echo ""
echo "--- Server Resources ---"
free -h | awk 'NR<=2{print}'
df -h / | awk 'NR<=2{print}'
REMOTE
}

cmd_backup() {
  mkdir -p "$BACKUP_DIR"
  TS="$(date +%Y%m%d-%H%M%S)"
  REMOTE_TAR="/tmp/voucha-backup-${TS}.tar.gz"
  LOCAL_TAR="$BACKUP_DIR/voucha-backup-${TS}.tar.gz"

  echo "=== [backup] Creating snapshot on $SSH_HOST ==="
  ssh "$SSH_HOST" bash -s -- "$REMOTE_TAR" "$SERVICE_NAME" << 'REMOTE'
set -euo pipefail
REMOTE_TAR="$1"
SERVICE_NAME="$2"
APP_DIR="$HOME/voucha"
STAGE="$(mktemp -d)"

[ -f "$APP_DIR/.env" ] && cp "$APP_DIR/.env" "$STAGE/.env"
[ -f "$APP_DIR/apps/web/data/leaderboard.json" ] && cp "$APP_DIR/apps/web/data/leaderboard.json" "$STAGE/leaderboard.json"
[ -f "$APP_DIR/apps/web/data/watchlist.json" ] && cp "$APP_DIR/apps/web/data/watchlist.json" "$STAGE/watchlist.json"
[ -f "$APP_DIR/apps/web/data/kol-registry.json" ] && cp "$APP_DIR/apps/web/data/kol-registry.json" "$STAGE/kol-registry.json"
[ -f "$APP_DIR/apps/web/data/agent-mandates.json" ] && cp "$APP_DIR/apps/web/data/agent-mandates.json" "$STAGE/agent-mandates.json"
[ -f "$APP_DIR/apps/web/data/agent-executions.json" ] && cp "$APP_DIR/apps/web/data/agent-executions.json" "$STAGE/agent-executions.json"
[ -f "/etc/systemd/system/${SERVICE_NAME}.service" ] && cp "/etc/systemd/system/${SERVICE_NAME}.service" "$STAGE/${SERVICE_NAME}.service"
[ -f "/etc/caddy/Caddyfile" ] && cp "/etc/caddy/Caddyfile" "$STAGE/Caddyfile"
[ -f "/etc/nginx/sites-available/${SERVICE_NAME}" ] && cp "/etc/nginx/sites-available/${SERVICE_NAME}" "$STAGE/nginx-${SERVICE_NAME}.conf"
[ -d "$APP_DIR/.git" ] && git -C "$APP_DIR" log -5 --oneline > "$STAGE/git-manifest.txt"

tar -czf "$REMOTE_TAR" -C "$STAGE" .
rm -rf "$STAGE"
REMOTE

  scp -q "$SSH_HOST:$REMOTE_TAR" "$LOCAL_TAR"
  chmod 600 "$LOCAL_TAR"
  ssh "$SSH_HOST" "rm -f '$REMOTE_TAR'"
  echo "[backup] Saved $LOCAL_TAR ($(du -h "$LOCAL_TAR" | awk '{print $1}'))"
}

cmd_refresh() {
  echo "=== [refresh] Refreshing real mainnet leaderboard on $SSH_HOST & ensuring 6h timer ==="
  ssh "$SSH_HOST" bash -s -- "$APP_PORT" "$SERVICE_NAME" << 'REMOTE'
set -euo pipefail
APP_PORT="$1"
SERVICE_NAME="$2"
APP_DIR="$HOME/voucha"

export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh"
NODE_BIN="$(command -v node)"

# Install/update 6-hour systemd oneshot + timer
sudo tee "/etc/systemd/system/${SERVICE_NAME}-refresh.service" > /dev/null << EOF
[Unit]
Description=Voucha 6-Hour Leaderboard Refresher
After=${SERVICE_NAME}.service

[Service]
Type=oneshot
User=$USER
WorkingDirectory=$APP_DIR/apps/web
EnvironmentFile=$APP_DIR/.env
Environment=VOUCHA_LOCAL_URL=http://127.0.0.1:$APP_PORT
ExecStart=$NODE_BIN $APP_DIR/apps/web/scripts/refresh-leaderboard.mjs
ExecStartPost=-$NODE_BIN $APP_DIR/apps/web/scripts/check-watchlist.mjs
EOF

sudo tee "/etc/systemd/system/${SERVICE_NAME}-refresh.timer" > /dev/null << EOF
[Unit]
Description=Run Voucha Leaderboard Refresher every 6 hours

[Timer]
OnBootSec=5min
OnUnitActiveSec=6h
Persistent=true

[Install]
WantedBy=timers.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now "${SERVICE_NAME}-refresh.timer"
VOUCHA_LOCAL_URL="http://127.0.0.1:$APP_PORT" "$NODE_BIN" "$APP_DIR/apps/web/scripts/refresh-leaderboard.mjs"
VOUCHA_LOCAL_URL="http://127.0.0.1:$APP_PORT" "$NODE_BIN" "$APP_DIR/apps/web/scripts/check-watchlist.mjs" || true
REMOTE
}

case "${1:-}" in
  --deploy)  cmd_deploy ;;
  --update)  cmd_update ;;
  --status)  cmd_status ;;
  --backup)  cmd_backup ;;
  --refresh) cmd_refresh ;;
  --sync-agent-wallet)
    LOCAL_KEYPAIR="${VOUCHA_AGENT_KEYPAIR_PATH:-$HOME/.voucha/agent-wallet.json}"
    if [ ! -f "$LOCAL_KEYPAIR" ]; then
      echo "[agent-wallet] Missing $LOCAL_KEYPAIR. Create it first with: npm run wallet:create --workspace=@voucha/copy-gate-bot" >&2
      exit 1
    fi
    echo "[agent-wallet] Uploading $LOCAL_KEYPAIR -> $SSH_HOST:~/.voucha/agent-wallet.json (chmod 600)..."
    ssh "$SSH_HOST" "mkdir -p ~/.voucha && chmod 700 ~/.voucha"
    scp -q "$LOCAL_KEYPAIR" "$SSH_HOST:~/.voucha/agent-wallet.json"
    ssh "$SSH_HOST" "chmod 600 ~/.voucha/agent-wallet.json && sudo systemctl restart ${SERVICE_NAME}"
    echo "[agent-wallet] Synced & restarted ${SERVICE_NAME}."
    ;;
  --telegram-setup)
    ssh "$SSH_HOST" bash -s << 'REMOTE_TG'
set -euo pipefail
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh"
cd "$HOME/voucha"
npm run telegram:setup
REMOTE_TG
    ;;
  --sync-kols)
    ssh "$SSH_HOST" bash -s -- "${KOL_TARGET:-500}" << 'REMOTE_KOLS'
set -euo pipefail
KOL_TARGET="$1"
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh"
cd "$HOME/voucha"
KOL_TARGET="$KOL_TARGET" npm run kols:sync
REMOTE_KOLS
    ;;
  --watch-check)
    ssh "$SSH_HOST" bash -s -- "$APP_PORT" << 'REMOTE_WATCH'
set -euo pipefail
APP_PORT="$1"
cd "$HOME/voucha"
set -a
[ -f "$HOME/voucha/.env" ] && . "$HOME/voucha/.env"
set +a
VOUCHA_LOCAL_URL="http://127.0.0.1:$APP_PORT" node "$HOME/voucha/apps/web/scripts/check-watchlist.mjs"
REMOTE_WATCH
    ;;
  --seed-100)
    ssh "$SSH_HOST" bash -s -- "$APP_PORT" << 'REMOTE_SEED'
set -euo pipefail
APP_PORT="$1"
cd "$HOME/voucha"
set -a
[ -f "$HOME/voucha/.env" ] && . "$HOME/voucha/.env"
set +a
VOUCHA_LOCAL_URL="http://127.0.0.1:$APP_PORT" LEADERBOARD_TARGET="${LEADERBOARD_TARGET:-100}" node "$HOME/voucha/apps/web/scripts/seed-leaderboard-100.mjs"
REMOTE_SEED
    ;;
  --env)
    if [ "${2:-}" = "set" ] && [ -n "${3:-}" ]; then
      shift 2
      for kv in "$@"; do
        key="${kv%%=*}"
        val="${kv#*=}"
        if [ -z "$key" ] || [ "$key" = "$kv" ]; then
          echo "[env] Invalid KEY=VALUE pair: $kv" >&2
          exit 1
        fi
        ssh "$SSH_HOST" bash -s -- "$key" "$val" << 'REMOTE_ENV'
set -euo pipefail
KEY="$1"
VAL="$2"
ENV_FILE="$HOME/voucha/.env"
touch "$ENV_FILE"
chmod 600 "$ENV_FILE"
sed -i "/^${KEY}=/d" "$ENV_FILE"
printf '%s=%s
' "$KEY" "$VAL" >> "$ENV_FILE"
REMOTE_ENV
        echo "[env] Set $key on $SSH_HOST:~/voucha/.env"
      done
    else
      sync_env
    fi
    ssh "$SSH_HOST" "sudo systemctl restart ${SERVICE_NAME}"
    echo "[env] Restarted $SERVICE_NAME."
    ;;
  --logs)
    ssh -t "$SSH_HOST" "sudo journalctl -u ${SERVICE_NAME} -f"
    ;;
  --restart)
    ssh "$SSH_HOST" "sudo systemctl restart ${SERVICE_NAME} && sudo systemctl is-active ${SERVICE_NAME}"
    ;;
  --help|-h|"")
    usage
    ;;
  *)
    echo "Unknown flag: $1" >&2
    usage
    exit 1
    ;;
esac
