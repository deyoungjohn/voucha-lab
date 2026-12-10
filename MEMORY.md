# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-04
- **Current Phase:** Phase 5 UI Redesign & Design System Complete (PR bundle ready) -> Next: Phase 6 (10-Wallet Validation, README Polish & Demo Video)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): `origin/main` at `07d6d6d`
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): `origin/main` at `f0b8e73` (PR #5 merged)

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0–4: Governance, `@voucha/core`, Dual-Gate Engine, `@voucha/mcp`, `@voucha/solana` (PRs #1–#4 merged)
- [x] Phase 5: Web UI & Copy-Trade Gate Bot (PR #5 merged)
- [x] Phase 5.5 (UI Overhaul): Extracted live Expo.dev tokens into `voucha-lab/DESIGN.md`, rebuilt `apps/web` across `/`, `/user-guide`, `/docs`, and `/app` (no footer on in-app routes), installed `voucha.svg` logo & favicon (no wordmark), and completed one full `@unslop` round
- [ ] Phase 6: 10-wallet real-world validation, README polish & demo video

---

## Key Decisions Log
- **2026-12-03 (ADR-001 – ADR-010):** Repo split, npm workspaces monorepo, deterministic Dual-Gate engine, 30-day default lookback, `@modelcontextprotocol/sdk`, `@voucha/solana` Memo/Blinks/x402, Next.js 14 App Router + dual-transport copy-gate bot.
- **2026-12-04 (ADR-011):** Adopt Expo.dev's light-first Radix Slate design system (`DESIGN.md`, extracted from 434 live CSS tokens on `expo.dev`: `#ffffff`, `#fcfcfd`, `#f9f9fb`, `#d9d9e0`, `#1c2024`, `#60646c`, `#0090ff`, Inter + JetBrains Mono). Split routes into external pages (`/`, `/user-guide`, `/docs`) using `ExternalShell` (header + footer) and in-app pages (`/app`) using `AppShell` (header only, **zero footer**). Render `voucha.svg` inside a `32x32` `#1c2024` tile with no wordmark, and wrap it as `apps/web/src/app/icon.svg` for the favicon.

---

## Change & Update Log
### 2026-12-04 — Expo.dev `DESIGN.md`, Multi-Page Architecture & `@unslop` Overhaul (`feat/phase5-expo-design-system`)
- Extracted 434 real CSS custom properties from `https://expo.dev` production stylesheets and authored Stitch-compatible `voucha-lab/DESIGN.md`.
- Copied `voucha-lab/UI/assets/voucha.svg` (`#ffffff` geometric mark) to `apps/web/public/voucha.svg` and generated dark-backed favicon `apps/web/src/app/icon.svg`.
- Rebuilt `apps/web` to strict `DESIGN.md` tokens & 4px spacing grid:
  - External pages (`ExternalShell` with header + footer, logo only / no wordmark): `/` (landing page with real Dual-Gate forensic preview card), `/user-guide`, `/docs`.
  - In-app page (`AppShell` with compact header and **no footer**): `/app` (redesigned `VouchaDashboard` replacing raw JSON flag dumps with structured human-readable flag cards and wrapped metadata chips).
- Ran `@unslop` pass: removed dark-mode slop, raw JSON overflow, `backdrop-filter` glassmorphism, and middle-dot meta strings.
- Verified live Next.js server HTTP 200 on `/`, `/user-guide`, `/docs`, `/app` (footer hidden), `/icon.svg`, `/api/audit/[wallet]`, and `/api/actions/voucha/[wallet]`; all 5 workspaces built/typechecked and 35/35 tests passed.

### 2026-12-04 — Dark Mode, Animated View-Transitions ThemeToggle & Cloud-Mode.md (`feat/dark-mode-theme-toggle`)
- Wired Expo.dev Radix Slate dark mode (`:root[data-theme="dark"]`: `#111113`, `#18191b`, `#212225`, `#363a3f`, `#edeef0`) into `apps/web/src/app/globals.css`.
- Implemented `apps/web/src/components/ThemeToggle.tsx` (`useThemeToggle` + `ThemeToggle` with View Transitions `circle`, `rectangle`, `circle-blur`, `blinds` reveals and `prefers-reduced-motion` fallback) and added it to both `ExternalShell` and `AppShell`.
- Added no-flash inline theme init script + `suppressHydrationWarning` in `apps/web/src/app/layout.tsx`.
- Added `Cloud-Mode.md` to `voucha-lab` documenting the full Cloud-Sandbox-to-WSL shipping workflow with worktrees inside `$LAB_DIR/worktrees/`.

### 2026-12-04 — Self-Hosted Fonts Fix (`fix/self-host-fonts`)
- Replaced external Google Fonts `<link>` tags in `apps/web/src/app/layout.tsx` with self-hosted `@fontsource-variable/inter` and `@fontsource-variable/jetbrains-mono` packages bundled directly into Next.js (resolving `FL-014`).

### 2026-12-06 — Linear Dark-Mode-Only UI Overhaul & 5 Medalist Upgrades (`feat/medalist-upgrades-and-linear-ui`)
- Added `voucha_upgrade.md` and replaced `DESIGN.md` with the Linear dark-first design system in `voucha-lab`.
- Overhauled `apps/web` to dark-mode-only Linear tokens (`#08090a`, `#0f1011`, `#191a1b`, `#5e6ad2`), removed `ThemeToggle`, kept `voucha.svg` logo-only branding and zero footer on `/app`.
- Implemented all 5 Medalist upgrades across `packages/core`, `packages/solana`, `apps/copy-gate-bot`, and `apps/web`:
  1. Screenshot-to-Audit (`screenshot-claim.ts`, `POST /api/v1/audit/screenshot`, client 1024px WebP compression, editable Charcoal claim chips).
  2. Two-Sided Live Open Leaderboard (`leaderboard.ts`, `GET /api/v1/leaderboard`, Verified vs. Debunked tabs + launchpad filters).
  3. Composable Solana PDA Verdicts (`pda-verdict.ts`, Anchor `voucha_verdict/src/lib.rs`, `isVouchaCopyable()` fail-closed TTL check).
  4. `.sol` SNS & KOL Identity Resolver (`identity.ts`, Bonfida SNS 24h cache + open KOL attribution).
  5. Closed-Loop x402 Gate (`GET /api/v1/gate/[wallet]`) + bounded Jupiter quote client (`jupiter.ts`).
- Verified `npm run clean && npm run build && npm run typecheck && npm test` -> **15 test files, 44/44 tests passed**; measured live `next-server` RSS at **125.6 MB**.

### 2026-12-06 — Nomu-Layout Landing Page Rebuild (`feat/nomu-layout-landing-page`)
- Added `UI/references/nomu-landing-page.png` to `voucha-lab`.
- Rebuilt `apps/web/src/app/page.tsx` top-to-bottom matching all 9 sections of `nomu-landing-page.png` while preserving 100% of Voucha's Linear dark-mode-only colors (`#08090a`, `#0f1011`, `#191a1b`, `#5e6ad2`), typography (`Inter Variable` + `JetBrains Mono Variable`), and design tokens.
- Added interactive 6-step forensic pipeline stage (`LandingPipeline.tsx`), `?wallet=` query handoff into `/app`, FAQ accordion, and Linear Lavender-Indigo full-width footer card.

- **2026-12-06 — Inter-Only Font, Liquid Glass Components & Normie UX Overhaul (`feat/liquid-glass-normie-ux`):**
  - Imported all 35 files of `fairbook-lab/UI/components/liquid-glass` into `voucha-lab/UI/components/liquid-glass/`.
  - Hardcoded `@fontsource-variable/inter` as the sole bundled webfont in `apps/web/src/app/layout.tsx` (removed JetBrains Mono webfont; monospace strictly scoped to `.mono-copy` for copyable wallet addresses, code blocks, and hashes).
  - Replaced selects, switches, range sliders, modals, menus, tabs, and tooltips across all 5 `/app/*` pages with Liquid Glass components powered by the copied WebGL2/Canvas physics engine (`GlassSwitch`, `GlassRangeSlider`, `GlassSelect`, `GlassModal`, `GlassMenu`, `GlassTabs`, `GlassTooltip`).
  - Restored the `Voucha` wordmark immediately after `voucha.svg` across the desktop sidebar, mobile top bar, and mobile drawer.
  - De-jargoned `/app` ("Check a Wallet") and all sibling pages: 3-second plain-English verdict hero, 4 simple metrics with `?` Liquid Glass tooltips, plain-English red flags, Settings `GlassMenu`, and a Liquid Glass "Technical Proof & Onchain Receipt" modal for PDA/Merkle/Memo/Citations.

- **2026-12-07 — Production Lightsail Deployment, Real Mainnet Discovery, OpSec Guard, Gemma 4 OCR & 6-Issue QA Pass (PRs #14–#19):**
  - Deployed Voucha live to `https://voucha.incepture.dev` on `lightsail2` (`~/voucha`, `127.0.0.1:41780`, `voucha.service` capped at `512M` RAM) managed via `voucha-lab/scripts/voucha.sh` (`--deploy`, `--update`, `--status`, `--backup`, `--refresh`, `--env`, `--logs`, `--restart`).
  - Audited 39 real public Solana trader wallets live against `voucha.incepture.dev`, replaced all synthetic fixtures with **10 real mainnet wallets** (`Naruza`, `Toxic weast`, `Cupsey`, `Orangie`, `Cented`, `Cented FN`, `Oracle Dev`, `+1M Whale`, `The Doc`, `big bags bobby`), added atomic JSON disk persistence (`apps/web/data/leaderboard.json`) + 6-hour `voucha-refresh.timer`.
  - Calibrated `WASH_LOOP_DETECTED` in `packages/core/src/dual-gate.ts` (`washVolumeRatio >= 10%` or `>= 2` pairs at `>= 3%` volume), scrubbed public `voucha/README.md` for pre-submission stealth, and added `packages/core/tests/opsec-readme.test.ts` CI guard (with Dec 14 reminder to remove and publish full README).
  - Switched Screenshot-to-Audit OCR (`POST /api/v1/audit/screenshot`) to **Gemma 4 31B (`gemma-4-31b-it`, 14.4K RPD free)** default -> `gemma-4-26b-a4b-it` -> `gemini-2.5-flash-lite` -> **OpenRouter free vision fallback** (`OPENROUTER_API_KEY`).
  - Shipped 6 visual & data QA fixes (`fix/qa-6-issues`): removed `showcase.ts` array-index hijack on real wallets, fixed `LeaderboardView` status badge to read `row.verdict`, cleaned `GlassSelect` pills (`Safe`/`Mixed`/`Staged`), compacted Settings `GlassRangeSlider`/`GlassSwitch` to `size="sm"`, portaled `GlassTooltip` to `document.body` (`position: fixed`), and required real browser wallet signing (`Phantom`/`Backpack`/`Solflare`) for `Anchor Proof Onchain` with `?` tooltips on every proof box.

### Live Solana Devnet Proof Anchor (2026-12-07)
- Confirmed Voucha Memo v1 attestation transaction on Solana Devnet: `https://explorer.solana.com/tx/4zJTKXXpSZzCz9xJixoQGH1NbuhSGYcDJygdr3hSrzVu4xAghRQ2PRjgaUs3xXZWY4mSzbvk15zSbxY36knsCejL?cluster=devnet`
- Proof modal now hides Memo Payload & CoinGecko Payload Citations behind a smooth `See more` pop-over, morphs into a compact Anchored modal after signing, and links directly to Solana Explorer.

### Step 5 Closed-Loop Copy-Trade Bot Live Verification (2026-12-07)
- `npm run demo:live --workspace=@voucha/copy-gate-bot` verified live against `https://voucha.incepture.dev/api/v1/gate/[wallet]` and `https://lite-api.jup.ag/swap/v1/quote`:
  - `Naruza` -> `ALLOW` (`VERIFIED_COPYABLE`, `86.8%` ORPR, `2832s` hold) -> bounded Jupiter quote (`0.05 SOL` cap -> `2.9741 USDC`, `0%` impact, `2` routes)
  - `Cupsey` -> `BLOCK` (`MIXED_PROVENANCE`, `46.4%` ORPR) -> refused before routing
  - `Oracle Dev` -> `BLOCK` (`STAGED_PNL_REFUSE`, `5.5%` ORPR) -> refused before routing
- `/api/v1/gate/[wallet]` now deduplicates flags and supports `?x402=1` (`VOUCHA_X402_DEMO=1`) for live HTTP `402` `$0.01 USDC` Devnet challenge/settlement demos without blocking free-tier users.

### Mainnet x402 Agent Wallet & Onchain Verifier (2026-12-07)
- Added `packages/solana/src/x402-onchain.ts` (SPL USDC ATA derivation, `CreateIdempotent` + `TransferChecked`, and real Solana Mainnet RPC `createSolanaOnchainX402Verifier`).
- `/api/v1/gate/[wallet]?x402=mainnet` enforces real onchain Mainnet USDC (`EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v`, `>= $0.01`) settlement to `X402_PAY_TO_ADDRESS` (refuses with `503` if placeholder treasury is still set).
- Added `npm run wallet:create`, `wallet:balance`, and `demo:x402-mainnet` in `apps/copy-gate-bot` (stores local keypair at `~/.voucha/agent-wallet.json` with `chmod 600`).

### Live Solana Mainnet x402 Payment Confirmed (2026-12-08)
- Autonomous agent (`3tsrFn4AgWfpPm5gB2CaxKLY6qQtFiJGu6NyxyqvX6V8`) paid real `$0.01` Mainnet USDC to treasury (`9T3y4oaQYcab5RDMS9zU7qpg5uosNfEkN4FsvSgbYqvu`), verified onchain by `https://voucha.incepture.dev/api/v1/gate/...?x402=mainnet`, unlocked `VERIFIED_COPYABLE (ALLOW)` for `Naruza` (`86.8%` ORPR, `2832s` hold), and fetched bounded Jupiter quote (`0.05 SOL -> 2.9679 USDC`, `0%` impact).
- Mainnet Solana Explorer Tx: `https://explorer.solana.com/tx/jPYyqijgXJfkQcSYaKWmDDrJfaSLEKqhfjajCPK6vt91oAZKFJBi4zTSP5X9Gdjii6ownH7XX6Juho6yLMZDSia`

### Telegram `@thevouchabot` Integration (2026-12-08)
- Added zero-extra-RAM Next.js webhook `POST /api/telegram/webhook` (`apps/web/src/app/api/telegram/webhook/route.ts`) + helper `apps/web/src/lib/telegram.ts` + `npm run telegram:setup --workspace=@voucha/web`.
- Supports: (1) DM wallet & screenshot audits, (2) Group replies/tags (`@thevouchabot` or `/vouch` on a wallet or PnL screenshot), and (3) Inline `@thevouchabot <wallet>` in any personal chat or group with clickable `Open Full Proof on Voucha` button.

### Pagination, No-Claim Screenshots & 100+ Leaderboard Seeder (2026-12-08)
- Added BeUI-inspired spring `MotionPagination` (`apps/web/src/components/MotionPagination.tsx`) enforcing strict 10-row max across `/app`, `/app/leaderboard`, and `/app/copy-gate`.
- Added `has_pnl_claim` / `noClaimDetected` handling in `/api/v1/audit/screenshot`, Web UI, and Telegram `@thevouchabot` so screenshots without PnL claims never trigger false claim reconciliation.
- Disabled `Load Proof` (`/app/attestations`) and `Check Wallet` (`/app`) until a valid Solana address is entered.
- Added `apps/web/scripts/seed-leaderboard-100.mjs` + `voucha.sh --seed-100` to discover and audit 100+ real active Solana mainnet traders into `apps/web/data/leaderboard.json`.

### Voucha Agent Console Reframe (Upgrade 1 & 3 — 2026-12-08)
- Repositioned `/app` for **AI Agents with CoinGecko Data** based on `medalist.build` + `2026_Hackathons_Census_2026_10_29.zip` research.
- Added `POST /api/v1/agent/run` with natural-language intent parsing, 5-step investigative tool trace, grounded Gemini/Gemma decision memo (zero hallucinated figures), and live bounded Jupiter quote on `ALLOW` (or verifiable refusal receipt on `BLOCK`).
- Reordered sidebar around the autonomous agent lifecycle (`Voucha Agent` -> `Copy-Trade Gate` -> `Monitored Wallets` -> `Onchain Proofs` -> `MCP & x402 API`), surfaced the confirmed Mainnet `\$0.01 USDC` x402 tx on `/app/copy-gate`, and displayed `Data by CoinGecko API` across all app screens.

### Hard Engineering & Product Standards (User Directive — 2026-12-08)
- **Never optimize for the happy/easy path.** Do not cut corners, avoid real LLM/API costs, or shy away from hard tasks — tackle complex requirements head-on with real end-to-end execution.
- **Zero raw internals in UI:** Never leak snake_case tool/variable names, ALL_CAPS enum codes (`VERIFIED_COPYABLE`, `STAGED_PNL_REFUSE`), uncapped decimals/percentages, or cluttered stat parentheses into any user-facing screen.
- **Strict-schema LLM pipeline:** Natural-language agent inputs are parsed by `gemini-2.5-flash` (fallback `gemini-2.5-flash-lite`) with `responseMimeType: "application/json"` + `responseSchema`, strictly validated server-side before hitting CoinGecko API, and synthesized into clean plain-English reasoning + follow-up actions.
- **Permanent research reference:** `voucha-lab/handoffs/medalist-winners-research.md` holds the merged `medalist.build` + `2026_Hackathons_Census_2026_10_29.zip` winner analysis — refer back to it before every major feature decision.

### Forward .sol SNS Resolution & Proactive Watchlist Guardian (Upgrade 2 — 2026-12-08)
- Added `resolveSolDomainToAddress` and `resolveWalletOrDomain` in `@voucha/core` (`packages/core/src/identity.ts`, cached 24h) + expanded `KNOWN_KOL_WALLETS` with all 10 live-audited mainnet KOLs.
- Forward `.sol` resolution now works across Web Agent (`POST /api/v1/agent/run`), REST API (`/api/audit/toly.sol`, `/api/v1/gate/toly.sol`), and Telegram `@thevouchabot` (DMs, groups, inline).
- Built 24/7 Watchlist Guardian (`apps/web/src/lib/watchlist.ts`, `POST /api/internal/watchlist/check`, `apps/web/scripts/check-watchlist.mjs`, `voucha.sh --watch-check`, and `/watch`, `/unwatch`, `/watchlist` in `@thevouchabot`) pushing proactive Telegram alerts on verdict degradation or `>= 15%` real profit share drop.

### 387 Real KOL/SNS Sync, Local `.env` Auto-Loader & Real LLM Comparison Fix (2026-12-08)
- **Rule reinforced:** Always log every code/ops/bugfix milestone in `voucha-lab` (`MEMORY.md` + `FRICTION_LOG.md`) and deliver a companion `voucha-lab` bundle on every push.
- **KOL Registry scaled 10 -> 387 real Solana wallets:** Deployed `apps/web/scripts/sync-kol-registry.mjs` + `voucha.sh --sync-kols` (`kol-registry.json` hot-reloaded in `apps/web/src/lib/kol-registry.ts`); first live run on `lightsail2` saved **387** real Solana KOL wallets (`10` curated + `377` from Kolscan).
- **Local `.env` auto-loader & Telegram deep link:** Added `apps/web/scripts/load-env.mjs`, root `npm run telegram:setup` / `voucha.sh --telegram-setup`, and one-tap **Watch in Telegram** (`https://t.me/thevouchabot?start=watch_<wallet>`) wired into `/start` in `/api/telegram/webhook` (strictly per-`chatId` private/group isolation). Verified BotFather Privacy Mode = `ENABLED` (`can_read_all_group_messages: false`) is the intended default.
- **Real LLM Agent Decoding & Two-Wallet Comparison (`73f1f29`):** Fixed `gemini-2.5-flash` silent fallback (`thinkingConfig: { thinkingBudget: 0 }`, `maxOutputTokens: 1200`, `12s` timeout + automatic OpenRouter structured-JSON fallback + server error logging), added `wallet_profile`, `compare_wallets`, and `explain_tokens` intents with parallel two-wallet auditing and a side-by-side Comparison Card in `/app`, and prevented follow-up chips from comparing a wallet with itself.

### BeUI AgentActivity Trace, Auto `.sol` SNS Probe & Conversational Fallback (2026-12-08)
- Built `apps/web/src/components/AgentActivity.tsx` modeled directly on `beui.dev/components/agents/agent-activity` (live `ThinkingShimmer` working state, staggered row reveal, collapsible spring disclosure pill with tool/reasoning step counts + elapsed seconds).
- Added automatic Bonfida `.sol` SNS probing for bare handles extracted from natural-language prompts (so `"who is toly"` resolves `toly.sol` automatically without requiring the `.sol` suffix).
- Replaced the blunt HTTP 400 error on non-wallet prompts with `answerGeneralAgentQuestion` (`kind: "chat_answer"`), allowing Voucha Agent to respond conversationally with grounded capabilities + clickable follow-ups and a BeUI trace when no wallet matches.
- Upgraded Stage 2 synthesis (`temperature: 0.35`) to highlight top organic winning tokens, hold style, and stripped transfers for profile queries like `"who is naruza"`.

### Scoped Autonomous Solana Agent Wallet & Mandate Action Layer (2026-12-08)
- Closed the final **Act** loop for the **AI Agents with CoinGecko Data** track (Research -> Monitor -> Decide -> Act):
  - Created `apps/web/src/lib/agent-wallet.ts` loading the scoped Solana keypair (`VOUCHA_AGENT_SECRET_KEY_JSON`, `VOUCHA_AGENT_KEYPAIR_PATH`, or `~/.voucha/agent-wallet.json`) with hard non-bypassable server-side caps (`<= 0.02 SOL/trade`, `<= 0.05 SOL/24h rolling`, `VERIFIED_COPYABLE` + `ALLOW` required).
  - Added `GET /api/v1/agent/wallet`, `POST /api/v1/agent/autonomous-execute` (server-gated autonomous Jupiter v6 Mainnet swap or Memo v2 onchain anchor via pure HTTP confirmation polling), and `GET/POST /api/v1/agent/mandates` (arm/revoke scoped copy-trade mandates).
  - Wired autonomous mandate revocation into `POST /api/internal/watchlist/check`: when a mandated trader degrades, Voucha autonomously revokes the mandate, anchors a `VOUCHA:REVOKE` Memo v2 tx onchain, logs the action in `agent-executions.json`, and notifies Telegram.
  - Added **Auto-Execute (0.005 SOL)**, **Arm/Revoke Mandate**, **Auto-Anchor Refusal (Agent)**, and the **Scoped Autonomous Agent Wallet** status/ledger panel in `VouchaDashboard.tsx`.
  - Switched `.input` in `globals.css` from monospace to Inter (`var(--font-sans)`) and removed row icons from `AgentActivity` reasoning trace per user directive.
  - Added `voucha.sh --sync-agent-wallet` to securely push `~/.voucha/agent-wallet.json` (`chmod 600`) to `lightsail2`.

### 2026-12-08 — Normie <2-Min Agent Onboarding, Real `/app/settings` Permissions Page & Per-User Isolated Solana Vaults
- **Research Archive:** Saved full `medalist.build` + 2026 winners + Solana agent wallet provider audit (Altana EVM-only vs. Privy TEE, Crossmint, Squads v4, WalletConnect for Agents, and Isolated Session Vaults) to `handoffs/autonomous-agent-ux-research.md`.
- **Per-User Scoped Agent Settings & Isolated Solana Vault (`apps/web/src/lib/agent-settings.ts`):**
  - Replaced operator-only CLI setup for end users with 1-click browser provisioning: each user gets an `HttpOnly` session (`voucha_agent_uid`) and can provision a dedicated, AES-256-GCM encrypted **Isolated Solana Session Vault** (`data/agent-vaults.json`, `0600`) in `< 2s` with zero CLI commands.
  - Added real persisted `AgentUserSettings` (`data/agent-settings.json`) with **Paper / Simulation Mode** (`$0` risked, live Jupiter v6 quotes + deterministic SHA-256 receipts) vs. **Live Mainnet**, guardrail presets (`Conservative` / `Balanced` / `Custom`), per-trade & 24h SOL caps, slippage ceiling, session auto-expiry, CoinGecko Dual-Gate veracity floors (`minOrganicProfitPct`, `minHoldTimeSec`, `blockWashLoops`, `autoRevokeOnDegrade`, `requireManualAboveSol`), and Telegram alert toggles.
  - Wired real server-side enforcement into `/api/v1/agent/autonomous-execute` and `/api/v1/agent/wallet`, plus new endpoints: `GET/PATCH /api/v1/agent/settings`, `POST /api/v1/agent/settings/provision`, `POST /api/v1/agent/settings/revoke` (instant Pause / Resume / Emergency Revoke Signer), and `POST /api/v1/agent/settings/withdraw` (onchain SOL sweep back to owner wallet).
- **UI (`/app/settings`, `AgentSettingsView.tsx`, `VouchaDashboard.tsx`):**
  - Added **Agent Settings** to the app sidebar (`nav.ts` + `icons.tsx`), 4-step `< 2-minute` Guided Setup flow, Trust Bar with live SOL balance + 24h Spend Meter + Mode Switch + Emergency Kill Switch, 1-click Phantom/Solflare wallet connect & vault funding (`solana-wallet-anchor.ts`), Active Copy Mandates table, and exportable Verifiable Audit Log.

### 2026-12-08 — Privy Email / Google / Passkey Embedded Solana Wallets & TEE Delegation
- **Client SDK (`@privy-io/react-auth@2.25.0`):**
  - Added `apps/web/src/components/PrivyClientProvider.tsx` and wrapped `apps/web/src/app/app/layout.tsx` passing runtime `NEXT_PUBLIC_PRIVY_APP_ID` (gracefully passes through when unset so CI/local builds never crash).
  - Built `apps/web/src/components/app-shell/PrivyOnboardingControl.tsx` wired into Step 1 and the Trust Bar of `/app/settings` (`AgentSettingsView.tsx`): provides 1-click **Sign In with Email / Passkey**, automatic non-custodial embedded Solana wallet creation (`createOnLogin: "all-users"`), **Approve Privy TEE Signer** (`delegateWallet({ address, chainType: "solana" })`), **Revoke Privy TEE** (`revokeWallets()`), and **Sign Out**.
- **Server Sync (`POST /api/v1/agent/settings/privy`):**
  - Persists the user's Privy embedded Solana wallet address, email label, and TEE delegation state into `AgentUserSettings` (`walletProvider: "privy_tee"`) and logs every link/delegate/revoke event in the verifiable audit log.
  - Deploy note for `lightsail2`: after applying bundle, run `npm install --legacy-peer-deps` (or `voucha.sh --deploy`) and ensure `https://voucha.incepture.dev` is added to **Allowed Origins** in the Privy Dashboard (plus **Embedded Solana Wallets** & **Delegated Actions** enabled).

### 2026-12-08 — SNS `.sol` Resolution Fix (`toly.sol` + `sdk-proxy.sns.id`) & 12/12 Agent Endpoint QA
- **Root Cause (`FL-028`):** `resolveSolDomainToAddress` in `packages/core/src/identity.ts` only queried legacy `https://sns-sdk-proxy.bonfida.workers.dev`, which can fail/rate-limit from cloud IPs, causing `audit toly.sol` to report no registry match.
- **Fix (`fix/sns-resolution-and-toly-sol`):** Added verified `toly.sol` (`86xCnPeV69n6t3DnyGvkKobf9FdN2H9oiVDdaMpo2MMY`) to `KNOWN_KOL_WALLETS` and upgraded `resolveSolDomainToAddress` to try `https://sdk-proxy.sns.id/resolve/<domain>` first with automatic 4s-timeout fallback to `https://sns-sdk-proxy.bonfida.workers.dev/resolve/<domain>`.
- **End-to-End Agent Endpoint QA (12/12 Passed):** Verified `/app/settings` SSR (200), `GET/PATCH /api/v1/agent/settings` (`HttpOnly` cookie + persisted caps/rules), `POST /api/v1/agent/settings/provision` (isolated Solana vault), `GET /api/v1/agent/wallet`, `POST /api/v1/agent/settings/privy` (Privy TEE link/delegate), `POST /api/v1/agent/autonomous-execute` (Paper Mode live Jupiter quote `0.01 SOL -> 0.6040 USDC`, `0 SOL` spent + PAUSED Kill Switch refusal), `POST /api/v1/agent/settings/revoke` (pause + emergency revoke), `POST /api/v1/agent/settings/withdraw` (400 validation), `GET /api/v1/agent/mandates`, and `resolveSolDomainToAddress('toly.sol')`.

### 2026-12-09 — BeUI AgentMessage Thread, AgentProgress Indicator, Default-Closed Reasoning & Standard Agent Chatbox
- **Bugfixes (`FL-029`):**
  - Changed `AgentActivity` defaults to `defaultOpen = false` and `collapseOnComplete = true` (and updated `VouchaDashboard.tsx` callers) so completed reasoning/tool traces collapse cleanly by default after every task.
  - Fixed `0 reasoning steps` on wallet audits by mapping `copy_window` -> `"thinking"` and `policy_action` -> `"message"` in `mapStepsToBeuiItems` (so standard 5-step audits accurately report `3 tool calls · 2 reasoning steps · Xs` instead of `5 tool calls · 0 reasoning steps`).
  - Removed the glowing blue `.beui-pulse-dot` and replaced it with a BeUI-modeled `AgentProgress` indicator (`apps/web/src/components/AgentActivity.tsx`) featuring a monochrome 3×3 animated activity glyph, shimmering action label, and live `tabular-nums` elapsed timer.
- **Appending Conversation Thread & Standard Agent Chatbox (`feat/beui-agent-message-and-progress`):**
  - Added `apps/web/src/components/AgentMessage.tsx` modeled on `beui.dev/components/agents/message` (`MessageGroup`, `Message`, `MessageAvatar`, `MessageContent`, `MessageHeader`, `MessageBubble`, `MessageFooter`).
  - Refactored `VouchaDashboard.tsx` to maintain an appending `conversation: AgentTurn[]` thread where each prompt appends a user bubble and an assistant turn containing its collapsible `AgentActivity`, grounded verdict/response, comparison cards, executable CTAs (`Auto-Execute`, `Arm/Revoke Mandate`, `My Wallet`, `Auto-Anchor Refusal`, `My Wallet Proof`), and follow-up chips.
  - Rebuilt the prompt input into a standard agent chatbox (`textarea` in Inter font, `Enter` sends / `Shift+Enter` newline, `Run Agent` inside the input box, `Select a real Solana wallet...`, `Upload Screenshot`, and `Settings` cleanly below the input box).

### 2026-12-09 — Anchored AI Chat Layout, Embedded Audit Stats, Tabbed Mobile-Responsive Settings & Atomic Write Fix
- **Anchored Standard AI Chat (`VouchaDashboard.tsx`, `globals.css`):**
  - Removed all stat cards, verdict banners, flags, token tables, and the scoped wallet panel from below the chat composer.
  - Rebuilt `/app` as a full-height anchored AI chat workspace (`.voucha-chat-shell`): compact top bar with inline Agent Wallet status pill (`Balance · 24h left · Mandates · Settings →`), scrollable BeUI `MessageGroup` stream, and sticky bottom-anchored composer (`.voucha-chat-dock`) with `Run Agent` inside the input and `Select a real Solana wallet...`, `Upload Screenshot`, and `Settings` (`placement="up-left"`) anchored right below it.
  - Embedded each wallet audit's 4-KPI stat strip, plain-English findings, collapsible `Top Tokens Checked` table, and action links (`Watch in Telegram`, `Technical Proof`, `Copy Link`) cleanly inside its assistant `MessageBubble`.
- **Settings UX & Race-Condition Fixes (`AgentSettingsView.tsx`, `agent-settings.ts`, `FL-030`):**
  - Replaced raw `<select>` for `fundAmountSol` with Liquid Glass `<GlassSelect />`.
  - Fixed snappy/jumping sliders by using local optimistic slider drafts (`draftMaxPerTrade`, `draftMaxDaily`, `draftMinOrganic`) with 450ms debounced `PATCH` saves and request sequence gating (`patchSeqRef`).
  - Fixed `ENOENT` rename crash in `writeJsonFileAtomic` (`apps/web/src/lib/agent-settings.ts`) by adding a per-filename promise mutex (`fileWriteLocks`) and a 6-byte random hex nonce to `.tmp` filenames.
  - Grouped `/app/settings` into 4 mobile-responsive horizontal tabs (`Setup`, `Guardrails`, `Alerts`, `Audit Log`).
- **Headless Chromium Mobile QA (`390×844`):**
  - Verified `/app` and `/app/settings` (all tabs) in headless Chromium with `scrollW === innerW === 390` (zero horizontal overflow), single-line `Blocked by Policy` labels, all 4 tabs fitting on a single mobile row, and compact 2-row mobile chat toolbar.

### 2026-12-09 — Position-Aware Liquid Glass Select & Real Settings Persistence Gate (`FL-031`)
- **Position-Aware `<GlassSelect />` (`apps/web/src/components/liquid-glass/GlassSelect.tsx`, `globals.css`):**
  - Added synchronous `computePlacement()` measuring `triggerRef.current.getBoundingClientRect()` against `window.innerHeight` and `window.innerWidth` **before** setting `open = true` (and on `resize` / `scroll`).
  - Automatically flips upward (`.lg-select-menu-up` / `data-side="top"`, `top: auto !important; bottom: calc(100% + 8px) !important;`) when below-space is insufficient, aligns left/right inside horizontal bounds, and clamps `maxListHeight` so bottom-docked selects (like `Select a real Solana wallet...` on `/app`) never clip off the viewport.
- **Real Settings Persistence Gate (`AgentSettingsView.tsx`, `PrivyOnboardingControl.tsx`, `api/v1/agent/settings/route.ts`):**
  - Enforced server-side identity gating on `PATCH /api/v1/agent/settings`: returns HTTP `401` (`"Sign in with Email/Passkey or connect @thevouchabot on Telegram first to save persistent settings."`) unless `walletProvider === "privy_tee"` (with `agentPublicKey`) or `notifications.telegramLinked === true`.
  - Added explicit `.settings-auth-gate` banner at the top of `/app/settings` presenting the only two real persistence paths (**Sign In with Email / Passkey** via Privy or **Connect via Telegram (`@thevouchabot`)**), locked all persistent settings controls (Paper/Live Mode, Fund/Withdraw, Activate/Revoke, Guardrails, Alerts) until connected, and added `showUnavailableHint` on `PrivyOnboardingControl` so missing `NEXT_PUBLIC_PRIVY_APP_ID` is surfaced clearly instead of silently hiding the button.
- **Headless Chromium CDP QA Verified:**
  - `/app` (`1280×800`): `Select a real Solana wallet...` opened upward (`data-side="top"`, `menu.top=376`, `menu.bottom=730 <= trigger.top=738`, `fitsViewport: true`).
  - `/app/settings` (`1280×800` & `390×844`): `.settings-auth-gate` rendered cleanly with zero mobile overflow (`390 === 390`), and unauthenticated `PATCH /api/v1/agent/settings` returned HTTP `401`.

### 2026-12-09 — Hard Settings Auth Wall, 2dp SOL, 1.00 SOL Beta Cap & BeUI Stepped SOL/USDC Amount Control (`FL-032`)
- **Hard Auth Wall Across Frontend + All 5 Backend Mutation Routes:**
  - Stopped `getUserAgentSettings` from auto-writing anonymous cookie records into `data/agent-settings.json` on `GET`.
  - Added shared `hasConnectedPersistentIdentity(settings)` helper in `apps/web/src/lib/agent-settings.ts` and enforced HTTP `401` across all 5 mutation routes (`PATCH /api/v1/agent/settings`, `POST /api/v1/agent/settings/provision`, `POST /api/v1/agent/settings/revoke`, `POST /api/v1/agent/settings/withdraw`, `POST /api/v1/agent/mandates`) when neither Privy Sign-In nor Telegram (`@thevouchabot`) is linked.
  - Replaced the soft banner in `AgentSettingsView.tsx` with a full `.settings-auth-wall` that completely hides/blocks vault controls, mode toggles, `Activate Agent`, `Fund`, `Withdraw`, and tabs until authenticated.
  - Added `isValidPrivyAppId` validation + React `ErrorBoundary` in `PrivyClientProvider.tsx` so malformed/placeholder `NEXT_PUBLIC_PRIVY_APP_ID` values never crash `/app`.
- **2dp SOL, 1.00 SOL Beta Hard Cap & BeUI Stepped SOL/USDC Input (`SteppedSolAmountInput.tsx`):**
  - Capped all SOL displays to 2 decimal places (`0.00 SOL`) across `/app/settings` and `/app`.
  - Enforced `BETA_MAX_SOL_ALLOWANCE = 1.0` (`1.00 SOL` hard beta cap) on both deposit amounts and guardrail caps (`maxPerTradeSol`, `maxDailySol`, mandates).
  - Created `apps/web/src/components/SteppedSolAmountInput.tsx` with a numeric-only input box, inline `SOL | USDC` segmented tab (live CoinGecko SOL/USD conversion via `getLiveSolUsdPrice()`), and a BeUI-modeled stepped range slider (`0.05`, `0.10`, `0.25`, `0.50`, `0.75`, `1.00 SOL` ticks) directly underneath.
- **Headless Chromium CDP QA Verified:**
  - Confirmed all 5 unauthenticated mutation endpoints return HTTP `401`.
  - Verified `.settings-auth-wall` renders with zero trust bar / activate button / fake banner while logged out, and unlocked settings show `0.00 SOL`, live SOL↔USDC conversion, and stepped ticks.

### 2026-12-09 — Phase 1 Security Hardening: Signed Sessions, Privy JWT Verification, Telegram Token Linking & Fail-Closed Vault (`FL-033`)
- **Audit Findings Resolved:** Critical Findings **#1** (Unauthenticated Privy/Telegram identity linking), **#2** (Unauthenticated operator wallet fallback in `/autonomous-execute`), and **#3** (Unsigned `voucha_agent_uid` cookie, unrestricted withdraw destination, hardcoded vault encryption key fallback).
- **HMAC-Signed Sessions & One-Time Telegram Link Tokens (`apps/web/src/lib/session.ts`):**
  - Replaced raw `voucha_agent_uid` cookies with HMAC-SHA256 signed cookies (`<uid>.<sig>`) verified via `crypto.timingSafeEqual` against `VOUCHA_SESSION_SECRET` (fails closed if unset or `<32` chars).
  - Added server-generated 15-minute single-use Telegram link tokens (`issueTelegramLinkToken`, `consumeTelegramLinkToken`) stored SHA-256 hashed in `data/telegram-link-tokens.json` with a per-file write lock.
- **Server-Side Privy ES256 JWT Verification (`apps/web/src/lib/privy-server.ts`, `api/v1/agent/settings/privy/route.ts`, `PrivyOnboardingControl.tsx`):**
  - Implemented zero-dependency ES256 JWT verification against Privy's live JWKS (`https://auth.privy.io/api/v1/apps/<appId>/jwks.json`, cached 15m, `dsaEncoding: "ieee-p1363"`), checking `alg`, `iss`, `aud`, `exp`, `nbf`.
  - Fetches authoritative Solana wallet & `delegated` status from Privy's Server API (`https://auth.privy.io/api/v1/users/<sub>`) instead of trusting client-supplied `walletAddress` or `privyUserId`; stopped writing `privyEmail` into `outputSummary`.
  - Updated `PrivyOnboardingControl.tsx` to send `Authorization: Bearer <getAccessToken()>` on `link`, `delegate`, and `revoke`.
- **Fail-Closed Vault Encryption & Zero Operator Fallback (`apps/web/src/lib/agent-settings.ts`, `autonomous-execute/route.ts`, `withdraw/route.ts`, `telegram/webhook/route.ts`):**
  - `deriveVaultEncryptionKey()` now throws if `VOUCHA_VAULT_ENCRYPTION_KEY` is unset or `<32` chars (removed `VOUCHA_INTERNAL_SECRET`, `COINGECKO_API_KEY`, and `"voucha-local-dev-vault-key-v1"` fallbacks).
  - Removed `operator_fallback` from `getEffectiveSignerForUser()`; `POST /api/v1/agent/autonomous-execute` requires a verified signed session + connected identity (`401`), defaults to `"paper"` mode, and requires the user's own vault signer (`403`) for `"live"` mode.
  - Restricted `POST /api/v1/agent/settings/withdraw` to `destinationAddress === currentSettings.connectedOwnerWallet` (`403` otherwise).
  - Removed client-side `PATCH { telegramLinked: true }` bypass in `AgentSettingsView.tsx` and `settings/route.ts`; Telegram linking now occurs exclusively via `@thevouchabot` `/start link_<32-hex>` webhook redemption.
- **Verification:** `npm run typecheck` (0 errors), `npm run build --workspace=@voucha/web` (passed), `npm test` (51/51 passed), and 5/5 live HTTP security regression tests passed against a production Next.js server.

### 2026-12-09 — Phase 2 Security Hardening: Multi-Tenant Isolation & Atomic Spend Ledger (`FL-034`)
- **Audit Findings Resolved:** High Finding **#5** (Cross-tenant IDOR & global shared mandates/executions/24h spend cap) and Medium Finding **#10** (Unlocked concurrent file writes & spend-cap TOCTOU race condition in `agent-wallet.ts`).
- **Tenant-Scoped Mandates, Executions & Daily Spend Cap (`apps/web/src/lib/agent-wallet.ts`, `agent-settings.ts`, `wallet/route.ts`, `mandates/route.ts`, `autonomous-execute/route.ts`, `privy/route.ts`, `watchlist/check/route.ts`):**
  - Added `userId: string` to `AgentMandate` and `AgentExecutionRecord`; scoped `listAgentMandates(userId)`, `upsertAgentMandate`, `revokeAgentMandate(userId, ...)`, `listAgentExecutions(userId, limit)`, and `getSpentLast24hSol(userId)` strictly by `userId` with per-tenant execution retention (`MAX_EXECUTIONS_PER_USER = 100`).
  - Added internal-only `listAllActiveAgentMandatesInternal()` for `/api/internal/watchlist/check` so auto-revocations record and revoke under each mandate's own `mandate.userId`.
  - Gated `GET /api/v1/agent/wallet` and `GET /api/v1/agent/mandates` behind `getVerifiedSessionUserId(request)` (`401` on unauthenticated or forged cookies), removed the unauthenticated global operator wallet fallback from `GET /api/v1/agent/wallet` and `POST /api/v1/agent/autonomous-execute`, and returned `404` when a user attempts to revoke a mandate not owned by their account.
- **Per-File Write Locks & Atomic Pre-Spend Reservation (`apps/web/src/lib/agent-wallet.ts`):**
  - Added per-filename promise mutex (`withFileLock`) and 6-byte random hex temp suffixes (`writeJsonFileAtomicUnlocked`) for `agent-executions.json` and `agent-mandates.json`.
  - Implemented `reserveDailySpendSlot`, `finalizeSpendReservation`, and `rollbackSpendReservation` (`status: "RESERVED"` with 5-minute stale-reservation expiry) so `executeAutonomousBoundedSwap` atomically reserves daily spend inside the file lock before calling Jupiter/Solana and rolls back to `FAILED` (`0 SOL`) on any error.
- **Verification:** `npm run typecheck` (0 errors), `npm run build --workspace=@voucha/web` (passed), `npm test` (51/51 passed), 3/3 live HTTP cross-tenant isolation assertions passed, and 10× concurrent `reserveDailySpendSlot` Vitest race test passed (2 reserved / 8 refused against `0.05 SOL` cap, 0 `ENOENT`, clean rollback).

### 2026-12-09 — Phase 3 Security Hardening: x402 Onchain Replay Protection & Fail-Closed Cron/Webhook Auth (`FL-035`)
- **Audit Findings Resolved:** High Findings **#6** (x402 payment gate bypass & onchain transaction replay) and **#7** (Host-header `localhost` auth bypass on `/api/internal/watchlist/check` & fail-open Telegram webhook).
- **x402 Onchain Verification, Recency, Payer Binding & Persisted Replay Store (`packages/solana/src/x402-onchain.ts`, `x402.ts`, `apps/web/src/lib/x402-replay-store.ts`, `api/audit/[wallet]/route.ts`, `api/v1/gate/[wallet]/route.ts`):**
  - Added `verifyParsedX402Transaction` enforcing `tx.blockTime` recency (`<= 300s`), `payment.payload.payer` present in transaction `signers`, `meta.err === null`, and exact recipient SPL USDC delta `>= requiredAtomic`.
  - Added `X402ReplayStore` (`has` + atomic `claim`) to `verifyX402Payment` and created disk-persisted `x402ReplayStore` (`data/x402-consumed-signatures.json`, 24h TTL, per-file mutex + random-nonce atomic rename).
  - Wired `createSolanaOnchainX402Verifier` and `x402ReplayStore` into both `/api/audit/[wallet]` and `/api/v1/gate/[wallet]` whenever `x402Enabled` is `true` (on both mainnet and devnet).
- **Fail-Closed Internal Cron & Telegram Webhook (`api/internal/watchlist/check/route.ts`, `api/telegram/webhook/route.ts`, `scripts/check-watchlist.mjs`):**
  - Removed the `Host: localhost` / `127.0.0.1` bypass on `POST /api/internal/watchlist/check`; now fails closed (`503` if neither `VOUCHA_INTERNAL_SECRET` nor `TELEGRAM_WEBHOOK_SECRET` is configured, `401` on missing/mismatched `x-voucha-internal-secret` via `crypto.timingSafeEqual`).
  - Made `POST /api/telegram/webhook` fail closed (`503` if `TELEGRAM_WEBHOOK_SECRET` is unset, `401` via `crypto.timingSafeEqual` on invalid `x-telegram-bot-api-secret-token`).
- **Verification:** `npm run build --workspace=@voucha/solana`, `npm run typecheck` (0 errors), `npm run build --workspace=@voucha/web` (passed), `npm test` (52/52 passed, including new `verifyParsedX402Transaction` recency/signer tests), and 3/3 live HTTP security regression groups passed.

### 2026-12-09 — Phase 4 Security Hardening: Security Headers, Host-Header Lock & Screenshot Limits (`FL-036`)
- **Audit Findings Resolved:** Medium Findings **#8** (Host-header poisoning on Blink/x402 URLs & unbounded Vision LLM screenshot endpoint) and **#9** (Missing HTTP security headers, `x-powered-by` fingerprinting, and overbroad Blinks `PUT` CORS method).
- **Security Headers & Narrowed Blinks CORS (`apps/web/next.config.mjs`, `packages/solana/src/blinks.ts`):**
  - Disabled `poweredByHeader` (`poweredByHeader: false`) and added global `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, and `Permissions-Policy: camera=(), microphone=(), geolocation=()` headers.
  - Narrowed `SOLANA_ACTIONS_CORS_HEADERS["Access-Control-Allow-Methods"]` from `"GET,POST,PUT,OPTIONS"` to `"GET,POST,OPTIONS"`.
- **Canonical Origin Lock (`apps/web/src/lib/site-origin.ts`, `api/actions/voucha/[wallet]/route.ts`, `api/v1/gate/[wallet]/route.ts`, `api/audit/[wallet]/route.ts`):**
  - Created `getCanonicalSiteOrigin()` backed strictly by `NEXT_PUBLIC_SITE_URL` (defaulting to `https://voucha.incepture.dev`), removing all reliance on untrusted `X-Forwarded-Host` / `X-Forwarded-Proto` headers for Blink action URLs and x402 resource links.
- **Screenshot Endpoint Limits (`apps/web/src/app/api/v1/audit/screenshot/route.ts`):**
  - Added strict MIME allowlist (`image/png`, `image/jpeg`, `image/webp`) validated on both `body.mimeType` and any embedded `data:` prefix (`400` on invalid MIME like `image/svg+xml`).
  - Enforced 5 MB decoded payload cap (`413`), stripped caller-supplied `data:` prefixes before reconstructing `dataUrl` from the allowlisted MIME, and added a 10 req/min sliding-window per-IP/session rate limiter (`429` with `Retry-After`).
- **Verification:** `npm run build --workspace=@voucha/solana`, `npm run typecheck` (0 errors), `npm run build --workspace=@voucha/web` (passed), `npm test` (52/52 passed), and 4/4 live HTTP security tests passed.

### 2026-12-09 — Phase 5 Security Hardening: Major Dependency CVE Upgrades (`FL-037`)
- **Audit Finding Resolved:** Critical Finding **#4** (Vulnerable `next@14.2.21`, `@privy-io/react-auth@2.25.0`, `vitest@2.1.8`, and transitive production CVEs in `postcss`, `ws`, `zod`, `stream-json`, and `uuid`).
- **Upgrades & Overrides (`package.json`, `apps/web/package.json`, `packages/mcp/package.json`, `package-lock.json`):**
  - Upgraded `next` (`14.2.21` -> `15.5.29`, Node 18.18+ compatible), `@privy-io/react-auth` (`^2.25.0` -> `^3.53.0` + Solana peer deps `@solana/kit`, `@solana-program/{memo,system,token}`), `vitest` (`^2.1.8` -> `^3.2.7`), and `zod` (`^3.23.8` -> `^4.6.7`).
  - Added root `overrides` (`postcss: ^8.5.34`, `ws: ^8.23.1`, `zod: ^4.6.7`, `stream-json: ^3.9.0`, `uuid: ^11.1.1`) and regenerated `package-lock.json` cleanly.
- **Next.js 15 & Privy v3 Code Migrations:**
  - Updated `apps/web/src/app/app/layout.tsx` to `await cookies()`, and updated dynamic route handlers (`api/actions/voucha/[wallet]`, `api/audit/[wallet]`, `api/v1/gate/[wallet]`) to `context: { params: Promise<{ wallet: string }> }`.
  - Migrated `PrivyOnboardingControl.tsx` from removed `useSolanaWallets` to `@privy-io/react-auth/solana` (`useWallets`, `useCreateWallet`, `created?.wallet?.address`), and added `apps/web/node_modules` to `next.config.mjs` `webpack.resolve.modules` so hoisted Privy v3 resolves workspace-nested Solana peer deps.
- **Verification:** `npm audit --omit=dev --audit-level=high` (`0` vulnerabilities, exit `0`), `npm audit --omit=dev` (`0` vulnerabilities), `npm run typecheck` (5/5 workspaces, 0 errors), `npm run build` (all 5 workspaces + 19 Next.js routes passed), `npm test` (52/52 passed on Vitest 3.2.7), and live `next start` smoke test passed on `/`, `/app`, `/app/settings`, `/api/v1/agent/settings`, `/api/v1/agent/wallet` (`401`), `/api/v1/gate/[wallet]`, and `/api/audit/[wallet]`.

### 2026-12-10 — Hackathon Review Remediation: Detector Calibration, Neutral Labels, Real Token Copy-Trading & Honest Proofs (`FL-038`)
- **Review Findings Resolved (`voucha-audit.md` Items #1–#7):**
  1. **Detector Calibration (`packages/core/src/dual-gate.ts`):** Added `isQuoteOrStableAsset()` excluding SOL, WSOL, USDC, USDT, USD1, USDS, PYUSD, DAI, EURC, and SOL LSTs (`JitoSOL`, `mSOL`, `bSOL`, `JupSOL`, `INF`) from token PnL provenance; excluded transfers from self/same-funder/bidirectional sibling wallets; required observed non-PDA, non-self inbound transfers with complete non-truncated history (unless direct `DEV_HANDOFF`) to trigger `TRANSFER_SEEDED_SUPPLY`, eliminating false positives on pre-window carried inventory and stablecoin deposits. Added 4 regression tests (`packages/core/tests/dual-gate.test.ts`).
  2. **Neutral Forensic Labels & Leaderboard Deduplication (`LeaderboardView.tsx`, `leaderboard.ts`, `VouchaDashboard.tsx`, `telegram.ts`, `agent-llm.ts`, `page.tsx`):** Replaced `"Fake PnL Caught"` / `"Fake PnL"` / `"Debunked"` with `"Gated / Low Organic"` and `"Low Organic Share — Copy Blocked"`; deduplicated leaderboard entries by canonical trader name so multi-wallet traders (e.g., Cupsey) never appear twice.
  3. **Real Target-Token Mirroring (`dual-gate.ts`, `api/v1/agent/run/route.ts`, `lib/agent-wallet.ts`):** Added `selectCopyTargetToken(audit)` to pick the verified trader's highest-organic-PnL non-stable token and wired both live Jupiter quotes and `executeAutonomousBoundedSwap` (Paper + Live) to mirror **SOL → `<trader's token>`** instead of hardcoded `SOL → USDC` (refusing cleanly when no eligible organic token exists).
  4. **Honest Onchain Proofs (`AttestationsView.tsx`, `VouchaDashboard.tsx`, `DevelopersView.tsx`, `page.tsx`):** Led with live Solana Memo v1 proofs and SHA-256 Evidence Merkle Roots, and explicitly labeled derived PDA addresses as `(Anchor Spec · Offchain Derived)` rather than claiming an undeployed program is live.
  5. **Fresh-Clone `npm test` & Hero Polish (`package.json`, `page.tsx`, `LandingPipeline.tsx`):** Added `pretest` script so `npm test` builds internal workspace packages automatically on a fresh clone; replaced fictional `kolwhale.sol` hero card with real audited trader `Naruza` (`6kbwsK...8322`, `86.8% ORPR`, `2,832s`), sharpened hero pitch to the single grounded copy-trading agent story, and fixed mobile PnL card overflow (`clamp` + `auto-fit` grid).
- **Verification:** Fresh-clone `npm ci && npm test` (`56/56` passed, 0 failures), `npm run typecheck` (5/5 workspaces, 0 errors), and `npm run build` (5/5 workspaces + 19 Next.js routes passed).

### 2026-12-10 — Sidebar Wallet Connection Pill & Leaderboard Rescore Wait/Retry (`FL-039`)
- **Sidebar Bottom Pill (`apps/web/src/components/app-shell/AppSidebar.tsx`):** Replaced the static `Solana Mainnet` network card with an interactive `WalletStatusCard` wired to Privy (`usePrivy` + `@privy-io/react-auth/solana` `useWallets`). Displays muted `Connect Wallet / Not connected` (clicking triggers Privy login) when signed out, and green-dot shortened Solana address + account email when connected, with a popover offering 1-click copy address, `Settings`, `Sign Out`, and CoinGecko API attribution.
- **Leaderboard Rescore Fix (`apps/web/scripts/seed-leaderboard-100.mjs`):** Added `waitForLocalServer()` (up to 20s startup retry against `127.0.0.1:41780` with cause diagnostics, fixing immediate `fetch failed` right after `systemctl start voucha`) and added `--rescore` / `RESCORE=1` mode so existing leaderboard wallets are re-audited under the calibrated Dual-Gate detector instead of exiting early when `existing.size >= 100`.
- **Verification:** `node --check apps/web/scripts/seed-leaderboard-100.mjs`, `npm run typecheck` (5/5 workspaces, 0 errors), and Next.js 15.5.29 build compile + 19/19 static page generation passed.

### 2026-12-10 — OpenRouter Primary LLM & Vision Swap + Leaderboard Rescore Confirmed (`FL-040`)
- **Leaderboard Rescore Verified on `lightsail2`:** `RESCORE=1 npm run leaderboard:seed100` completed (`Re-scored=97, failed=3 | Safe to Copy: 47, Gated/Low Organic: 53`), shifting the live leaderboard from `18/83` to a calibrated `47/53` split under the updated Dual-Gate detector.
- **Agent LLM Provider Swap (`apps/web/src/lib/agent-llm.ts`):**
  - Promoted **OpenRouter** to primary (`DEFAULT_OPENROUTER_MODELS = ["meta-llama/llama-3.3-70b-instruct:free", "qwen/qwen3-32b:free", "openai/gpt-4o-mini", "google/gemma-3-27b-it:free"]`, overridable via `OPENROUTER_AGENT_MODELS`).
  - Added `callOpenAiCompatibleJson()` with automatic HTTP `400` retry without `response_format: { type: "json_object" }` so free-tier OpenRouter models that reject `response_format` still return valid parsed JSON.
  - Added optional secondary OpenAI-compatible provider (`OPENAI_API_KEY`, `OPENAI_BASE_URL`, `OPENAI_MODEL`).
  - Demoted direct Google AI Studio (`GEMINI_API_KEY`) to last-resort fallback and added `DISABLE_GEMINI_API=true` kill-switch to skip Gemini calls completely.
- **Screenshot Vision OCR Swap (`apps/web/src/app/api/v1/audit/screenshot/route.ts`):**
  - Promoted **OpenRouter Vision** to `Wave 1` (`nvidia/nemotron-3.5-super-vl:free` + `nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free`) and `Wave 2` (`google/gemma-4-26b-a4b-it:free` + `google/gemma-4-31b-it:free`).
  - Demoted direct Google AI Studio (`GEMINI_API_KEY`) to `Wave 3` last resort, skipped whenever OpenRouter succeeds or `DISABLE_GEMINI_API=true`.
- **Verification:** Clean copy in `/tmp/voucha-or-check`: `npm ci --no-fund`, `@voucha/{core,mcp,solana}` builds, and `npm run typecheck` (5/5 workspaces, 0 errors).

### 2026-12-10 — Privy Solana Wallet Detection & Prioritized Wallet List (`FL-041`)
- **Solana External Wallet Connectors (`apps/web/src/components/PrivyClientProvider.tsx`):**
  - Wired `toSolanaWalletConnectors({ shouldAutoConnect: true })` from `@privy-io/react-auth/solana` into `externalWallets.solana.connectors` (memoized via `useMemo`) so Privy detects installed Solana Wallet Standard browser extensions instead of redirecting users to wallet download pages.
  - Set `appearance.walletList` to `["phantom", "solflare", "backpack", "jupiter", "detected_solana_wallets", "wallet_connect_qr_solana"]` and `showWalletLoginFirst: true`, prioritizing the top Solana wallets and any other detected browser extensions over the 153-wallet alphabetical WalletConnect list.
- **Sidebar Connected Wallet Display (`apps/web/src/components/app-shell/AppSidebar.tsx`):** Updated `PrivyWalletStatusCard` to prefer the connected external Solana wallet (displaying `<WalletName> · Solana` + address) over the Privy embedded wallet when an external wallet is connected.
- **Verification:** Clean copy in `/tmp/voucha-privy-check`: `npm ci --no-fund`, `@voucha/{core,mcp,solana}` builds, `npm run typecheck` (5/5 workspaces, 0 errors), and `npm run build --workspace=@voucha/web` (19/19 static pages passed).

### 2026-12-10 — OOM-Safe `voucha.sh --update` Build (`FL-042`)
- **Ops Script Fix (`scripts/voucha.sh`):** Updated `cmd_update()` to stop `voucha.service` before running `NODE_OPTIONS="--max-old-space-size=1536" npm run build` and always restart `voucha.service` afterward (even on build failure), eliminating Linux OOM-killer exit `137` (`Killed` during Next.js 15 typecheck/lint) on `lightsail2`. Also added `NODE_OPTIONS="--max-old-space-size=1536"` to `cmd_deploy()`.
- **Verification:** `bash -n scripts/voucha.sh` passed.

### 2026-12-11 — Fix Desktop Mobile-Bar Leak, Agent Settings Error State & `--env` Secret Guard (`FL-043`)
- **Desktop Mobile-Bar Regression Fixed (`apps/web/src/components/app-shell/AppSidebar.tsx`):** Restored `<aside className="shell-desktop-aside"><div className="shell-floating-sidebar ...">` and `<div className="shell-mobile-bar-wrap">` (accidentally dropped in `b7a6f1a`), hiding the mobile top bar on desktop (`>= 860px`) and restoring the floating sidebar styling and responsive drawer scrim/close controls.
- **Agent Settings Error Handling (`apps/web/src/components/app-shell/AgentSettingsView.tsx`):** Split `if (loading)` from `if (!data)` and parsed API JSON error messages in `loadState()` so failed `/api/v1/agent/settings` calls display the real error + a `Retry` button instead of staying stuck on `"Loading Agent Settings..."`.
- **Root Cause of Live Settings 500 & Ops Guard (`voucha-lab/scripts/voucha.sh`):** Live `GET /api/v1/agent/settings` returned HTTP 500 (`VOUCHA_SESSION_SECRET must be set (>= 32 characters).`) because `voucha.sh --env` overwrote `lightsail2:~/voucha/.env` with a local `.env` missing the 4 Phase-1/2/3 security secrets. Added a pre-upload guard in `sync_env()` that aborts if any of `VOUCHA_SESSION_SECRET`, `VOUCHA_VAULT_ENCRYPTION_KEY`, `TELEGRAM_WEBHOOK_SECRET`, or `VOUCHA_INTERNAL_SECRET` is missing.
- **Verification:** `npm run typecheck` (5/5 workspaces, 0 errors) and `bash -n scripts/voucha.sh` passed.
