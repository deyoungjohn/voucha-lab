# FRICTION_LOG.md — Bugs, Wrong Assumptions & Fixes

Log every bug, unexpected environment behavior, API discrepancy, or incorrect assumption here along with root cause and resolution so agents never repeat the same mistake.

## Entry Template
```markdown
### FL-XXX: Short Title (YYYY-MM-DD)
- **Repo / Component:**
- **Symptom / Assumption:**
- **Root Cause:**
- **Fix / Mitigation:**
- **Status:** Open | Resolved
```

---

## Logged Entries

### FL-001: Attached `voucha` File Was GitHub HTML Instead of Zip Archive (2026-12-03)
- **Repo / Component:** Workspace setup / `voucha`
- **Symptom / Assumption:** Assumed both attached repos (`voucha` and `voucha-lab`) were git repos or zip archives. `voucha-lab` was a zip archive, while `voucha` was an HTML document (`deyoungjohn/voucha · GitHub`).
- **Root Cause:** `https://github.com/deyoungjohn/voucha.git` was an empty repository (0 commits), so GitHub's archive download returned the repository HTML page.
- **Fix / Mitigation:** Verified both public remotes via `git ls-remote`, cloned `voucha-lab` (`origin/main` at `913594d`) and `voucha` (empty repo on `main`) directly via HTTPS git.
- **Status:** Resolved.

### FL-002: Blueprint Launchpad Count Discrepancy — "18 DEX IDs" vs. 20 Listed IDs (2026-12-03)
- **Repo / Component:** `voucha_blueprint.md` Section 3 / `packages/core/src/launchpads.ts`
- **Symptom / Assumption:** Section 3 header says "18 DEX IDs" (10 Tier-1 + "8 IDs" in row 2), but row 2 actually lists 10 IDs (`daos-fun`, `virtuals-solana`, `clanker-solana`, `stonkfun`, `memefun`, `wavebreak`, `token-mill`, `printr-v2`, `easya-kickstart`, `zora`), making 20 total `dex_id` entries.
- **Root Cause:** Counting mismatch in the blueprint table header vs. rows.
- **Fix / Mitigation:** Live-verified against `/networks/solana/dexes` on 2026-12-03: **all 20/20 `dex_id`s are live and active**. Registered all 20 verified IDs in `packages/core/src/launchpads.ts` with unit tests.
- **Status:** Resolved.

### FL-003: Cloud Sandbox Node.js Version Is `v18.20.4` (2026-12-03)
- **Repo / Component:** Cloud sandbox runtime / `apps/web` & tooling
- **Symptom / Assumption:** Newer frontend frameworks (e.g., Next.js 15/16, Vite 6+) often require Node `>=20.9`.
- **Root Cause:** Cloud sandbox ships with Node `v18.20.4` and npm `9.2.0`.
- **Fix / Mitigation:** Pinned `vitest@2.1.8`, `typescript@5.6.3`, and `@types/node@18.19.64` (and will pin Next.js 14.2.x in Phase 5) so all builds and tests run cleanly in both sandbox Node 18.20.4 and GitHub Actions Node 20.
- **Status:** Resolved (adopted in ADR-005).

### FL-004: `npm run <script> --workspaces --if-present` Fails When Zero Workspaces Exist (2026-12-03)
- **Repo / Component:** `voucha` / root `package.json` & CI
- **Symptom / Assumption:** Assumed `--if-present` would exit `0` when `packages/*` and `apps/*` only contained `.gitkeep` placeholders.
- **Root Cause:** `npm` throws `npm ERR! No workspaces found!` if no directory matching `"workspaces"` contains a `package.json`.
- **Fix / Mitigation:** Added `packages/core/package.json` (`@voucha/core`) in Phase 0 so `npm install`, `npm run typecheck`, `npm test`, and `npm run build` all pass cleanly.
- **Status:** Resolved.

### FL-005: `fetch-voucha-bundles.sh` `nullglob` Did Not Skip Literal `voucha.bundle` Entry (2026-12-03)
- **Repo / Component:** Local WSL automation / `fetch-voucha-bundles.sh`
- **Symptom / Assumption:** Assumed `shopt -s nullglob` would skip non-existent literal filenames like `"$DOWNLOADS_DIR"/voucha.bundle` in a `for` loop.
- **Root Cause:** Bash `nullglob` only expands away patterns containing glob metacharacters (`*`, `?`, `[...]`); literal paths remain in the loop even when missing.
- **Fix / Mitigation:** Added `[ -f "$f" ] || continue` guard at the top of both `for` loops in `fetch-voucha-bundles.sh`.
- **Status:** Resolved.

### FL-006: CoinGecko `/pnl` Is All-Time While `/transfers` and `/trades` Default to 7 Days (2026-12-03)
- **Repo / Component:** `voucha` / `packages/core/src/coingecko-client.ts` & `dual-gate.ts`
- **Symptom / Assumption:** Live smoke test on wallet `3FqnJwZ5r1bYWFfKnyU5Rh1C3ZYw77AS3gTGQ7tL8NMr` returned `totalRealizedPnlUsd: 960.33` (`tokenPnlCount: 7`) alongside `transfersCount: 0` and `tradesCount: 0`.
- **Root Cause:** CoinGecko's `/pnl` endpoint reports all-time realized PnL, whereas `/transfers` and `/trades` default to only the most recent 7 days when `from`/`to` are omitted (max window 30 days).
- **Fix / Mitigation:** Defaulted `fetchWalletForensicData()` to a 29d 23h (~30-day) lookback window when `from`/`to` are omitted, and added `HISTORICAL_PNL_OUTSIDE_WINDOW` diagnostic flag in `evaluateDualGate()` so wallets with no verifiable trade window cannot receive `VERIFIED_COPYABLE`.
- **Status:** Resolved.

### FL-007: `gh pr checks --watch` Exits Immediately Before GitHub Actions Registers Check Runs (2026-12-03)
- **Repo / Component:** Local WSL automation / `apply-voucha-bundles.sh`
- **Symptom / Assumption:** Running `gh pr checks "$BRANCH" --watch` right after `gh pr create` exited with `no checks reported on the '<branch>' branch`.
- **Root Cause:** GitHub Actions takes several seconds after PR creation to register the workflow check run on the commit/PR.
- **Fix / Mitigation:** Added `wait_and_watch_pr_checks` polling `gh pr view --json statusCheckRollup --jq '.statusCheckRollup | length'` every 5 seconds for up to 5 minutes (`300s`) before invoking `gh pr checks --watch --interval 5`.
- **Status:** Resolved.

### FL-008: `@solana/web3.js` `rpc-websockets` CJS `require()` Fails on ESM `uuid@13` in Node 18/20 (2026-12-03)
- **Repo / Component:** `voucha` / `packages/solana` (`@solana/web3.js@^1.95.8`)
- **Symptom / Assumption:** Importing `Keypair`/`PublicKey` from `@solana/web3.js` in Vitest threw `Error: require() of ES Module .../rpc-websockets/node_modules/uuid/dist-node/index.js from .../rpc-websockets/dist/index.cjs not supported`.
- **Root Cause:** Transitive dependency `rpc-websockets` resolved `uuid@13` (pure ESM) from a CommonJS entry file (`index.cjs`), which fails on Node 18 and Node 20 without `--experimental-require-module`.
- **Fix / Mitigation:** Added root `"overrides": { "uuid": "^9.0.1" }` in `voucha/package.json` and regenerated `package-lock.json`. All 33/33 tests across `@voucha/core`, `@voucha/mcp`, and `@voucha/solana` now pass cleanly on both Node 18 and Node 20.
- **Status:** Resolved.

### FL-009: `apply-voucha-bundles.sh` Aborted on Diverged Local `main` in `voucha` (2026-12-03)
- **Repo / Component:** Local WSL automation / `apply-voucha-bundles.sh`
- **Symptom / Assumption:** `git pull --ff-only origin main` failed with `fatal: Not possible to fast-forward` when local `main` had unpushed commits.
- **Root Cause:** PR merges happen on GitHub `origin/main`, making `origin/main` canonical.
- **Fix / Mitigation:** Switched `voucha` sync step to `git fetch origin main && git checkout main && git reset --hard origin/main`, and added auto-merge + worktree cleanup on CI pass.
- **Status:** Resolved.

### FL-010: Next.js Client Component Transitive Import of `node:crypto` via `showcase.ts` (2026-12-03)
- **Repo / Component:** `voucha` / `apps/web`
- **Symptom / Assumption:** `next build` failed with `UnhandledSchemeError: Reading from "node:crypto"` when `"use client"` `VouchaDashboard.tsx` imported `SHOWCASE_PRESETS` from `src/lib/showcase.ts`.
- **Root Cause:** `showcase.ts` also imported `@voucha/core` (which uses `node:crypto` for SHA-256 hashing), pulling Node built-ins into the client webpack bundle.
- **Fix / Mitigation:** Extracted client-safe `SHOWCASE_PRESETS` into `apps/web/src/lib/presets.ts` (zero server imports). `next build` compiled cleanly (90.9 kB First Load JS).
- **Status:** Resolved.

### FL-011: `gh pr merge --delete-branch` Fails Inside Secondary Worktree Because `main` Is Checked Out in Primary Repo (2026-12-03)
- **Repo / Component:** Local WSL automation / `apply-voucha-bundles.sh`
- **Symptom / Assumption:** Running `gh pr merge "$BRANCH" --merge --delete-branch` while `cwd` was `$WT_PATH` merged the PR on GitHub but exited with `fatal: 'main' is already used by worktree at '/home/dell/Projects/voucha-lab/voucha'`.
- **Root Cause:** `gh pr merge --delete-branch` attempts to run `git checkout main` in the current worktree after merging.
- **Fix / Mitigation:** `cd "$VOUCHA_DIR"` and remove `$WT_PATH` BEFORE running `gh pr merge "$BRANCH" --merge --delete-branch` so `gh` runs directly in the primary repo where `main` is checked out.
- **Status:** Resolved.

### FL-012: Initial Phase 5 Dark UI Had Raw JSON Overflow in Flag Cards & Missing Favicon (2026-12-04)
- **Repo / Component:** `voucha` / `apps/web`
- **Symptom / Assumption:** User screenshot (`image_9ef7c8.png`) showed raw `JSON.stringify(flag)` overflowing horizontally past the Forensic Flags card border across the right column, generic dark-mode slop styling, and a Next.js dev error badge.
- **Root Cause:** Unwrapped `<div className="mono">{JSON.stringify(flag)}</div>` inside a CSS grid child without `min-width: 0` or `overflow-wrap: anywhere`, plus missing `icon.svg` favicon and placeholder dark theme.
- **Fix / Mitigation:** Extracted live `expo.dev` design tokens into `voucha-lab/DESIGN.md`, rebuilt all 4 pages (`/`, `/user-guide`, `/docs`, `/app`) on the light-first Radix Slate system, replaced raw JSON flags with structured human-readable flag cards + wrapped `meta-kv` chips, enforced `min-width: 0` and `overflow-wrap: anywhere` globally, installed `voucha.svg` + `icon.svg`, and completed an `@unslop` pass removing `backdrop-filter` and middle-dot meta strings.
- **Status:** Resolved.

### FL-013: Headless Chromium Hangs in Container Without D-Bus (2026-12-04)
- **Repo / Component:** Cloud sandbox visual verification
- **Symptom / Assumption:** `/usr/bin/chromium --headless --screenshot` timed out waiting on `/run/dbus/system_bus_socket`.
- **Root Cause:** Cloud sandbox container does not run a D-Bus daemon for Chromium headless screenshots.
- **Fix / Mitigation:** Verified live Next.js production server (`next start`) via HTTP 200 + full rendered HTML/DOM/CSS assertions across all 4 pages and API routes; provided local Playwright/browser verification command for visual screenshot capture on the user's WSL/Windows machine.
- **Status:** Resolved (documented workaround).

### FL-014: Next.js Build Warning Downloading External Google Fonts Stylesheet (2026-12-04)
- **Repo / Component:** `voucha` / `apps/web/src/app/layout.tsx`
- **Symptom / Assumption:** `next build` logged `Failed to download the stylesheet for https://fonts.googleapis.com/css2?family=Inter... Skipped optimizing this font.`
- **Root Cause:** External `<link href="https://fonts.googleapis.com/...">` triggers Next.js build-time font optimization over the network, which fails in restricted or flaky network environments.
- **Fix / Mitigation:** Bundled `@fontsource-variable/inter` and `@fontsource-variable/jetbrains-mono` directly into `apps/web` (imported in `layout.tsx`), updated `--font-sans` / `--font-mono` in `globals.css`, and removed all external Google Fonts links. Zero network calls required for fonts at build or runtime.
- **Status:** Resolved.

### FL-015: HiDPI WebGL Canvas Overflow on Liquid Glass Slider & Switch (2026-12-06)
- **Repo / Component:** `voucha` / `apps/web/src/components/liquid-glass/` (`GlassRangeSlider.tsx`, `GlassSwitch.tsx`)
- **Symptom / Assumption:** Slider and switch WebGL canvases rendered at 2× physical size on Retina displays, overflowing across adjacent grid columns and covering labels.
- **Root Cause:** `useGlassCanvas` sizes the backing buffer by `dpr` (`2×`), but explicit CSS `width` and `height` in logical pixels were omitted from `<canvas style={{...}}>`.
- **Fix / Mitigation:** Added exact official CSS `width`/`height` px styles and `stretchX`/`stretchY`/`shiftX` physics from `liquidglass.onemorethink.dev`, and mounted `<GlassStyles />` + `className="dark"` in root `layout.tsx`.
- **Status:** Resolved.

### FL-016: GlassTabs Flashed Solid White for ~3s on Click (2026-12-06)
- **Repo / Component:** `voucha` / `apps/web/src/app/globals.css` (`.lg-tab-highlight`)
- **Symptom / Assumption:** Clicking a tab caused the travelling `GlassLens` pill to turn opaque white over white text while settling.
- **Root Cause:** `GlassLens` reads `engine.resolveColor(getComputedStyle(hl).backgroundColor)` without alpha; `rgba(255, 255, 255, 0.16)` resolved as opaque RGB `(255, 255, 255)`.
- **Fix / Mitigation:** Changed `.lg-tab-highlight` to opaque `#2b2d35` and `.lg-tabs-rail` to opaque `#141518`.
- **Status:** Resolved.

### FL-017: `showcase.ts` Array-Index Hijack Overwrote Real Mainnet Wallets in Leaderboard (2026-12-07)
- **Repo / Component:** `voucha` / `apps/web/src/lib/showcase.ts` & `LeaderboardView.tsx`
- **Symptom / Assumption:** Clicking `Open` on `Naruza` or `Toxic weast` in the Leaderboard dropped `Safe to Copy` from `2` to `0`, and `Toxic weast` displayed a red `Fake PnL` badge despite being in `Safe to Copy`.
- **Root Cause:** `showcase.ts` matched `SHOWCASE_PRESETS[0..2]` by index before checking `COINGECKO_API_KEY`, returning synthetic `STAGED_PNL_REFUSE` / `Sniper` fixtures for real wallets and persisting them to `data/leaderboard.json`. Separately, `LeaderboardView.tsx` derived its status badge from `row.primaryFlag` instead of `row.verdict`.
- **Fix / Mitigation:** Scoped offline showcase fixtures strictly to legacy vanity addresses (`DEhkPX...`, `Sn1pEr...`, `0rgTrd...`) so all real mainnet wallets always audit live; updated `LeaderboardView.tsx` to render badges strictly from `row.verdict`.
- **Status:** Resolved.

### FL-018: Edge Tooltips Triggered Horizontal & Vertical Scrollbars (2026-12-07)
- **Repo / Component:** `voucha` / `apps/web/src/components/liquid-glass/GlassTooltip.tsx`
- **Symptom / Assumption:** Hovering `?` tooltips near table or card edges spawned scrollbars inside `.table-wrap` and `.panel`.
- **Root Cause:** `position: absolute` tooltip popovers inside scrollable containers expanded container scroll dimensions.
- **Fix / Mitigation:** Portaled `GlassTooltip` into `document.body` using `position: fixed` computed from `getBoundingClientRect()`, clamped inside viewport bounds `[12px, innerWidth - 260px]` with automatic top/bottom flip.
- **Status:** Resolved.

### FL-019: Intermittent CoinGecko HTTP 400 on `/trades` Near Minute Boundary (2026-12-07)
- **Repo / Component:** `voucha` / `packages/core/src/coingecko-client.ts`
- **Symptom / Assumption:** Clicking an audit near the start of a minute occasionally returned `CoinGecko API request failed (400) for .../trades?from=...&to=...`.
- **Root Cause:** `windowTo` was computed directly from `Date.now()` (`toISOString().slice(0, 16)`), which fails CoinGecko's future-timestamp check whenever server clock skew puts `to` even slightly ahead of CoinGecko's clock.
- **Fix / Mitigation:** Buffered `windowTo` 5 minutes behind `Date.now()` with a safe 29-day window, plus an automatic 400 fallback retrying `/trades` without `from`/`to`.
- **Status:** Resolved.

### FL-020: Gemma 4 31B Thinking Latency & Missing Per-Model Timeouts in Screenshot OCR Benchmark (2026-12-07)
- **Repo / Component:** `voucha` / `apps/web/src/app/api/v1/audit/screenshot/route.ts`
- **Symptom / Assumption:** Benchmarking 12 diverse real X PnL screenshots from the 95-image `voucha-pnl-screenshots.zip` set against `voucha.incepture.dev` timed out at 30s on 8/12 requests, while `openrouter:google/gemma-4-26b-a4b-it:free` succeeded in 10.7s.
- **Root Cause:** Sequential 6-model fallback chain had no per-model timeout, and dense `gemma-4-31b-it` with unconstrained thinking/output tokens exceeded 16K TPM / 30s latency.
- **Fix / Mitigation:** Added `AbortSignal.timeout(10_000)` per model, capped `maxOutputTokens: 300`, prioritized fast MoE `gemma-4-26b-a4b-it` ahead of `gemma-4-31b-it`, and returned `extractionAttempts` diagnostics. Also fixed `VERIFIED_COPYABLE` UI showing red flag titles and removed the visible scrollbar in `GlassSelect`.
- **Status:** Resolved (ready for full 95-image re-benchmark after deploy).

### FL-021: Live 18-Card OCR Benchmark Surfaced Google 503 Saturation, Retired 404 Model IDs & 300-Token Truncation (2026-12-07)
- **Repo / Component:** `voucha` / `apps/web/src/app/api/v1/audit/screenshot/route.ts`
- **Symptom / Assumption:** Stratified 18-card WebP benchmark against `voucha.incepture.dev` achieved 2/18 (`11.1%`) with `extractionAttempts` showing `google:gemma-4-* (HTTP 503)`, `google:gemini-2.5-flash-lite (HTTP 404)`, `openrouter:qwen/qwen2.5-vl-72b-instruct:free (HTTP 404)`, and `google:gemma-4-26b-a4b-it (invalid json)`.
- **Root Cause:** Free Google Gemma 4 servers were saturated (`503`), two fallback IDs were retired (`404`), and `maxOutputTokens: 300` truncated Gemma 4's thinking output before JSON completion.
- **Fix / Mitigation:** Queried live OpenRouter `/api/v1/models` catalog, added independent-provider `nvidia/nemotron-3.5-super-vl:free` and `nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free` + `gemini-3-flash-preview`, and raised output cap to `1024` tokens with `12s` per-model timeout.
- **Status:** Resolved (ready for re-benchmark after deploy).

### FL-022: Blink Metadata Emitted `localhost:41780` Icon URL & 46 Repeated Flags Behind Reverse Proxy (2026-12-07)
- **Repo / Component:** `voucha` / `apps/web/src/app/api/actions/voucha/[wallet]/route.ts` & `packages/solana/src/blinks.ts`
- **Symptom / Assumption:** Live Step 4 probe of `GET /api/actions/voucha/[wallet]` returned `icon: https://localhost:41780/voucha-blink-icon.png` (missing PNG + internal loopback host) and listed `TRANSFER_SEEDED_SUPPLY` 46 times in the Blink description.
- **Root Cause:** Route used `request.nextUrl.origin` without inspecting `x-forwarded-host`/`x-forwarded-proto`, `/public/voucha-blink-icon.png` had not been materialized yet, and `blinks.ts` joined raw flag codes without grouping.
- **Fix / Mitigation:** Resolved public origin from `NEXT_PUBLIC_SITE_URL` / `x-forwarded-host`, generated crisp 512×512 `apps/web/public/voucha-blink-icon.png`, and deduplicated Blink flags (showing `"0 blocking flags"` for `VERIFIED_COPYABLE`).
- **Status:** Resolved.

### FL-023 — `dial.to` Vercel Deployment Paused (`503`) + `Anchor Proof Onchain` Never Triggered Wallet Signing (2026-12-07)
- **Symptom:** Opening `dial.to/?action=solana-action:...` returned HTTP `503` (`x-vercel-error: DEPLOYMENT_PAUSED`), and clicking **Anchor Proof Onchain** in Voucha's Technical Proof modal only showed `Building Tx...` and returned to `Anchor Proof Onchain` with no wallet signature popup or visible result.
- **Root Cause:** (1) Dialect's `dial.to` interstitial deployment is paused on Vercel; (2) `handleAnchorOnchain()` in `VouchaDashboard.tsx` only called `connect()` + `POST /api/actions/voucha/[wallet]` and rendered the base64 output at the bottom of the scrollable modal without deserializing or calling `signTransaction` / `sendRawTransaction`. `AttestationsView.tsx` also posted a placeholder pubkey instead of signing.
- **Fix:** Added `apps/web/src/lib/solana-wallet-anchor.ts` (`anchorAuditOnDevnet`) to detect Phantom/Backpack/Solflare, connect, build the Memo v2 tx via `POST /api/actions/voucha/[wallet]`, trigger `signTransaction`, broadcast directly to Solana Devnet (`https://api.devnet.solana.com`), confirm, and render the Solscan/Explorer Devnet links (or actionable 0-SOL faucet error) at the top of the modal on both `/app` and `/app/attestations`.

### FL-024 — Mainnet x402 WebSocket `403` + Block Height Expired Without Priority Fee (2026-12-07)
- **Symptom:** `sendAndConfirmTransaction` against Alchemy Mainnet RPC spammed `ws error: Unexpected server response: 403` and expired (`block height exceeded`). Also `voucha.sh --env` only uploaded local `.env` without a `set KEY=VALUE` helper.
- **Fix:** Switched `sendSplUsdcPayment` in `packages/solana/src/x402-onchain.ts` to add a `60k CU / 100k microLamports` priority fee (`~0.000006 SOL`) and confirm via pure HTTP `getSignatureStatuses` polling (zero WebSockets, periodic resend every 6s). Added `voucha.sh --env set KEY=VALUE` in `voucha-lab/scripts/voucha.sh` and tightened the empty-string `payTo` guard + public `resourceUrl` in `/api/v1/gate/[wallet]`.

### FL-025 — Neutral `INSUFFICIENT_ACTIVITY` Tier, `Reported Profit` Copy & Mobile Responsive Overhaul (2026-12-08)
- **Symptom:** Clean holder/low-activity wallets (`$0.00`, `$0.09`, `$960` with zero recent DEX trades) were misclassified as `STAGED_PNL_REFUSE` ("Fake PnL — Do Not Copy") while showing "Clean wallet" below; wallet audits showed "Claimed Profit" even though no claim was submitted; mobile Safari/Chrome had clipped `Settings (5s speed)` popover on the left edge, awkward button widths, broken `dial.to` `Share Proof` link, and a combined `Learn more & Onchain Proof` pill button.
- **Fix:** Added neutral `INSUFFICIENT_ACTIVITY` tier (`VERDICT_CODE = 4`) in `@voucha/core`, `@voucha/solana`, web UI, and Telegram `@thevouchabot`; replaced "Claimed Profit" with "Reported Profit" on wallet audits (keeping "Claimed" strictly for screenshot checks); prepended `"Tap to send · "` to Telegram inline cards; replaced broken `dial.to` `Share Proof` with working `Copy Audit Link` (`50/50` with `Technical Proof` on mobile); made `Upload Screenshot` / `Check Wallet` `50/50` on mobile; stacked `Try an example:` above a `100%`-width `GlassSelect`; anchored mobile `Settings` popover cleanly inside the viewport (`left: 0`); and replaced `Learn more & Onchain Proof` with a small caption-style `Learn more ›` text link.

### FL-026 — `gemini-2.5-flash` Thinking-Token Silent Fallback & Dead Self-Comparison Follow-Up Button (2026-12-08)
- **Repo / Component:** `voucha` / `apps/web/src/lib/agent-llm.ts`, `apps/web/src/app/api/v1/agent/run/route.ts`, `apps/web/src/components/VouchaDashboard.tsx`
- **Symptom:** Typing `"who is naruza"` returned the generic boilerplate audit summary instead of answering who Naruza is, and clicking the `"Compare this wallet with Toxic weast"` follow-up chip switched to Toxic weast on click 1 and then acted like a dead button on click 2.
- **Root Cause:** (1) `gemini-2.5-flash` defaults to internal thinking tokens, which consumed `maxOutputTokens: 700` / `7s` timeout and silently fell back to `cleanFallbackSummary` (`catch { continue; }` without logging or OpenRouter fallback); (2) `AgentExecutionPlan` only supported single-wallet audits with no `compare_wallets` action, and `defaultFollowups` hardcoded `"Compare this wallet with Toxic weast"` even when Toxic weast was the active wallet.
- **Fix / Mitigation:** Added `thinkingConfig: { thinkingBudget: 0 }`, raised `maxOutputTokens: 1200` and timeout to `12s`, added automatic OpenRouter structured-JSON fallback + error logging, exposed `plannerModel`/`reasoningModel` in `/api/v1/agent/run`, implemented parallel two-wallet `compare_wallets` auditing + side-by-side Comparison Card in `VouchaDashboard.tsx`, filtered out self-comparison follow-up chips, and added an inline `"Running agent request…"` banner + smooth scroll on follow-up clicks.
- **Status:** Resolved in `voucha` (`73f1f29`).

### FL-027 — Bare Handles Like `"who is toly"` Rejected & Static Trace Instead of BeUI AgentActivity (2026-12-08)
- **Repo / Component:** `voucha` / `apps/web/src/lib/agent-llm.ts`, `apps/web/src/app/api/v1/agent/run/route.ts`, `apps/web/src/components/VouchaDashboard.tsx`
- **Symptom:** Prompting `"who is toly"` returned HTTP 400 (`Include a Solana wallet address, a .sol domain, or a known trader name`), and `"who is naruza"` displayed a static 5-step card list without an animated live agent activity trace.
- **Root Cause:** (1) `planAgentIntent` only ran Bonfida SNS forward lookup when `.sol` was typed verbatim, missing bare SNS handles like `toly` -> `toly.sol`; (2) unresolved conversational prompts returned HTTP 400 instead of a grounded conversational response; (3) the UI used a static step list instead of BeUI's collapsible `AgentActivity` trace.
- **Fix / Mitigation:** Added automatic `<handle>.sol` Bonfida SNS probing for bare names, added `answerGeneralAgentQuestion` (`kind: "chat_answer"`), raised Stage 2 synthesis richness (`temperature: 0.35` with top organic tokens), and wired in `apps/web/src/components/AgentActivity.tsx` (modeled on `beui.dev/components/agents/agent-activity`) for both live loading and completed runs.
- **Status:** Resolved.

### FL-028 — `toly.sol` Returned "Not in Registry" on Production (2026-12-08)
- **Symptom:** Typing `audit toly.sol with 0.05 sol` returned a conversational fallback saying `toly.sol` was not found in the registry.
- **Root Cause:** `packages/core/src/identity.ts` only called `https://sns-sdk-proxy.bonfida.workers.dev/resolve/<domain>` without trying Bonfida's newer `https://sdk-proxy.sns.id` endpoint or caching `toly.sol` in `KNOWN_KOL_WALLETS`.
- **Fix:** Added verified `toly.sol` (`86xCnPeV69n6t3DnyGvkKobf9FdN2H9oiVDdaMpo2MMY`) to `KNOWN_KOL_WALLETS` and added multi-endpoint SNS proxy failover (`sdk-proxy.sns.id` → `sns-sdk-proxy.bonfida.workers.dev`, 4s timeout each).

### FL-029 — Completed Reasoning Trace Stayed Open, Reported `0 reasoning steps`, and Showed Glowing Blue Dot (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/src/components/AgentActivity.tsx`, `apps/web/src/components/VouchaDashboard.tsx`, `apps/web/src/app/globals.css`
- **Symptom:** After completing a wallet audit, the `AgentActivity` drawer stayed expanded by default, displayed `5 tool calls · 0 reasoning steps · 11s`, and showed a glowing blue `.beui-pulse-dot` while running.
- **Root Cause:** (1) `AgentActivity` defaulted to `defaultOpen={true}` / `collapseOnComplete={false}` and `VouchaDashboard.tsx` explicitly passed `defaultOpen={true} collapseOnComplete={false}` on wallet audits; (2) `mapStepsToBeuiItems` mapped `copy_window` and `policy_action` to `"run"` (and `status === "blocked"` to `"blocked"`), so `items.filter(i => i.kind === "thinking" || i.kind === "message").length` evaluated to `0` on wallet audits.
- **Fix:** Switched `AgentActivity` to `defaultOpen={false}` and `collapseOnComplete={true}`; mapped `copy_window` (`"thinking"`) and `policy_action` (`"message"`) as reasoning steps; replaced `.beui-pulse-dot` with BeUI `AgentProgress` (monochrome 3×3 animated glyph + shimmer label + live elapsed timer); and wired appending BeUI `AgentMessage` turns with a standard agent chatbox composer.
- **Status:** Resolved in `feat/beui-agent-message-and-progress`.

### FL-030 — `ENOENT` Atomic Rename Crash & Snappy Sliders on `/app/settings` (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/src/lib/agent-settings.ts`, `apps/web/src/components/app-shell/AgentSettingsView.tsx`
- **Symptom:** Dragging guardrail sliders on `/app/settings` caused sliders to snap backwards and threw `ENOENT: no such file or directory, rename '...agent-settings.json.<pid>.<ts>.tmp' -> '...agent-settings.json'`.
- **Root Cause:** (1) `GlassRangeSlider` fired `PATCH /api/v1/agent/settings` on every raw `onChange` tick, causing overlapping responses to overwrite local state mid-drag; (2) `writeJsonFileAtomic` named temp files `${fullPath}.${process.pid}.${Date.now()}.tmp` without a random nonce or write lock, so two concurrent `PATCH` requests in the same millisecond collided on the exact same `.tmp` filename.
- **Fix:** Added a per-filename promise write mutex (`fileWriteLocks`) + 6-byte random hex nonce in `writeJsonFileAtomic`, and switched `AgentSettingsView.tsx` sliders to local optimistic drafts with 450ms debounced `PATCH` saves and sequence-number response gating.
- **Status:** Resolved in `feat/chat-layout-and-settings-tabs`.

### FL-031 — Bottom-Docked `GlassSelect` Clipped Off Viewport & Unauthenticated `/app/settings` Faked Persistence (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/src/components/liquid-glass/GlassSelect.tsx`, `apps/web/src/components/app-shell/AgentSettingsView.tsx`, `apps/web/src/components/app-shell/PrivyOnboardingControl.tsx`, `apps/web/src/app/api/v1/agent/settings/route.ts`, `apps/web/src/app/globals.css`
- **Symptom:** (1) Clicking `Select a real Solana wallet...` in the bottom-anchored chat dock on `/app` opened the dropdown downward past the bottom edge of the viewport, cutting off the wallet list; (2) `/app/settings` allowed toggling `Live Mainnet` and flashed `"Live Mainnet Execution enabled."` even before the user signed in or connected Telegram, and silently hid the Privy Sign-In button when `NEXT_PUBLIC_PRIVY_APP_ID` was unset.
- **Root Cause:** (1) `GlassSelect.tsx` opened without measuring `triggerRef.current.getBoundingClientRect()` and `globals.css` hardcoded `top: calc(100% + 12px); right: 0;`; (2) `PATCH /api/v1/agent/settings` persisted settings to an anonymous cookie without requiring a connected Privy or Telegram identity, and `PrivyOnboardingControl` returned `null` when `usePrivyAvailable()` was `false`.
- **Fix:** Added synchronous pre-open viewport measurement (`computePlacement()`) in `GlassSelect.tsx` with `.lg-select-menu-up`/`.lg-select-menu-down` + left/right alignment and dynamic `maxListHeight`; enforced HTTP `401` server-side identity gating on `PATCH /api/v1/agent/settings` requiring Privy or Telegram (`@thevouchabot`); locked unauthenticated settings controls behind `.settings-auth-gate`; and added `showUnavailableHint` on `PrivyOnboardingControl`.
- **Status:** Resolved in `fix/select-flip-and-settings-auth-gate`.

### FL-032 — Unauthenticated `Activate Agent` Bypass, Anonymous Disk Persistence & Missing Custom SOL/USDC Deposit Control (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/src/lib/agent-settings.ts`, `apps/web/src/app/api/v1/agent/settings/{provision,revoke,withdraw}/route.ts`, `apps/web/src/app/api/v1/agent/mandates/route.ts`, `apps/web/src/components/app-shell/AgentSettingsView.tsx`, `apps/web/src/components/SteppedSolAmountInput.tsx`, `apps/web/src/components/PrivyClientProvider.tsx`
- **Symptom:** (1) Clicking `Activate Agent` on `/app/settings` provisioned an anonymous vault without signing in; (2) `GET /api/v1/agent/settings` auto-wrote anonymous `usr_*` records to `data/agent-settings.json`, causing stale settings/banners to persist anonymously; (3) placeholder `NEXT_PUBLIC_PRIVY_APP_ID=YOUR_PRIVY_APP_ID` crashed `/app` with a client-side exception; (4) SOL showed 4dp (`0.0000 SOL`) and lacked custom deposit entry with USDC readability.
- **Fix:** Enforced `hasConnectedPersistentIdentity` (HTTP `401`) on all 5 mutation routes (`PATCH /settings`, `POST /provision`, `/revoke`, `/withdraw`, `/mandates`); stopped `GET` from writing anonymous records to disk; replaced the soft banner with a full `.settings-auth-wall` hiding interactive settings until signed in; added `PrivyClientProvider` App ID validation + ErrorBoundary; capped SOL to 2dp (`0.00 SOL`) with a `1.00 SOL` hard beta allowance; and added `SteppedSolAmountInput` (numeric-only input + inline `SOL | USDC` tab + BeUI stepped range slider).
- **Status:** Resolved in `fix/select-flip-and-settings-auth-gate`.

### FL-033 — Critical Auth Bypass, Unsigned Session Cookie, Operator Wallet Fallback & Hardcoded Vault Key Fallback (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/src/lib/session.ts`, `apps/web/src/lib/privy-server.ts`, `apps/web/src/lib/agent-settings.ts`, `apps/web/src/app/api/v1/agent/settings/{route,privy/route,provision/route,revoke/route,withdraw/route}.ts`, `apps/web/src/app/api/v1/agent/{mandates/route,autonomous-execute/route}.ts`, `apps/web/src/app/api/telegram/webhook/route.ts`, `PrivyOnboardingControl.tsx`, `AgentSettingsView.tsx`
- **Symptom:** Security audit (`voucha-audit-results-v1.md`) identified Critical Findings #1, #2, and #3: (1) `/api/v1/agent/settings/privy` and `PATCH /api/v1/agent/settings` trusted client-supplied Privy wallet/user IDs and `telegramLinked: true` without cryptographic verification; (2) `/api/v1/agent/autonomous-execute` allowed unauthenticated callers to execute live mainnet trades using the server's `operator_fallback` wallet; (3) `voucha_agent_uid` cookie was unsigned, `/settings/withdraw` accepted any `destinationAddress`, and `deriveVaultEncryptionKey()` fell back to a hardcoded string (`"voucha-local-dev-vault-key-v1"`).
- **Fix:** Implemented HMAC-SHA256 signed session cookies (`VOUCHA_SESSION_SECRET`), server-side Privy ES256 JWKS JWT verification + Privy Server API lookup, one-time SHA-256 hashed Telegram `/start link_<token>` webhook redemption, fail-closed `VOUCHA_VAULT_ENCRYPTION_KEY` enforcement, removal of `operator_fallback` from user execution routes, and `connectedOwnerWallet` enforcement on withdrawals. Verified via `typecheck`, `next build`, 51/51 unit tests, and 5/5 live HTTP security assertions.
- **Status:** Resolved in `fix/phase1-auth-signed-sessions-vault` (Phase 1 of 5).

### FL-034 — Cross-Tenant IDOR on Mandates/Executions/Spend Cap & Concurrent Spend-Cap TOCTOU Race (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/src/lib/agent-wallet.ts`, `apps/web/src/lib/agent-settings.ts`, `apps/web/src/app/api/v1/agent/{wallet,mandates,autonomous-execute,settings/privy}/route.ts`, `apps/web/src/app/api/internal/watchlist/check/route.ts`
- **Symptom:** Security audit (`voucha-audit-results-v1.md`) identified High Finding #5 and Medium Finding #10: (1) `agent-mandates.json` and `agent-executions.json` had no `userId` key, `GET /api/v1/agent/wallet` and `GET /api/v1/agent/mandates` were unauthenticated and exposed global state, any user could revoke another user's mandate, and `getSpentLast24hSol()` summed spend across all tenants; (2) `agent-wallet.ts` wrote JSON files without a mutex or random temp suffix and checked `getSpentLast24hSol()` before Jupiter calls without reserving spend (TOCTOU race).
- **Fix:** Scoped `AgentMandate`, `AgentExecutionRecord`, and all read/write/spend helpers by `userId`; gated `GET /wallet` and `GET /mandates` behind verified signed cookies (`401`); enforced tenant ownership on mandate revocation (`404` on mismatch); added per-file promise write locks with random temp suffixes; and implemented atomic pre-spend reservation (`reserveDailySpendSlot` + `finalizeSpendReservation` + `rollbackSpendReservation`). Verified via `typecheck`, `next build`, 51/51 unit tests, 3/3 live HTTP isolation tests, and 10× concurrent TOCTOU race tests.
- **Status:** Resolved in `fix/phase2-multitenant-isolation-atomic-ledger` (Phase 2 of 5).

### FL-035 — x402 Payment Gate Bypass/Replay & Host-Header Cron / Fail-Open Webhook Auth (2026-12-09)
- **Repo / Component:** `voucha` / `packages/solana/src/{x402.ts,x402-onchain.ts}`, `packages/solana/tests/x402-onchain.test.ts`, `apps/web/src/lib/x402-replay-store.ts`, `apps/web/src/app/api/{audit/[wallet],v1/gate/[wallet],internal/watchlist/check,telegram/webhook}/route.ts`, `apps/web/scripts/check-watchlist.mjs`
- **Symptom:** Security audit (`voucha-audit-results-v1.md`) identified High Findings #6 and #7: (1) `/api/audit/[wallet]` omitted `onchainVerifier`, `/api/v1/gate/[wallet]` omitted it on devnet and used a volatile in-memory `Set`, and `createSolanaOnchainX402Verifier` did not verify `blockTime` recency or `payer` signer binding; (2) `/api/internal/watchlist/check` bypassed auth when `Host` started with `localhost`/`127.0.0.1`, and `/api/telegram/webhook` failed open when `TELEGRAM_WEBHOOK_SECRET` was unset with non-constant-time `!==` comparison.
- **Fix:** Enforced `blockTime <= 300s` recency and `payer`-signer binding in `verifyParsedX402Transaction`, added disk-persisted atomic `x402ReplayStore` (`24h` TTL), enabled `onchainVerifier` on both `/api/audit/[wallet]` and `/api/v1/gate/[wallet]` whenever `x402Enabled` is true, removed the `Host: localhost` bypass, and enforced fail-closed (`503`/`401`) `crypto.timingSafeEqual` verification on both internal watchlist check and Telegram webhook. Verified via `typecheck`, `next build`, 52/52 unit tests, and live HTTP regression tests.
- **Status:** Resolved in `fix/phase3-x402-replay-cron-webhook` (Phase 3 of 5).

### FL-036 — Host-Header Poisoning, Unbounded Screenshot Endpoint & Missing Security Headers (2026-12-09)
- **Repo / Component:** `voucha` / `apps/web/next.config.mjs`, `packages/solana/src/blinks.ts`, `apps/web/src/lib/site-origin.ts`, `apps/web/src/app/api/{actions/voucha/[wallet],v1/gate/[wallet],audit/[wallet],v1/audit/screenshot}/route.ts`
- **Symptom:** Security audit (`voucha-audit-results-v1.md`) identified Medium Findings #8 and #9: (1) Blink and x402 routes derived public URLs from untrusted `X-Forwarded-Host`/`X-Forwarded-Proto` headers when `NEXT_PUBLIC_SITE_URL` was unset; (2) `POST /api/v1/audit/screenshot` had no MIME allowlist, size cap, or rate limit and passed caller `data:` prefixes verbatim; (3) Next.js exposed `x-powered-by`, lacked standard security headers, and Blinks CORS allowed `PUT`.
- **Fix:** Added `poweredByHeader: false` and 5 security headers in `next.config.mjs`; narrowed Blinks CORS to `GET,POST,OPTIONS`; locked Blink/x402 URLs to `getCanonicalSiteOrigin()`; and enforced MIME allowlist (`image/png`, `image/jpeg`, `image/webp`), 5 MB cap (`413`), `data:` prefix stripping/reconstruction, and 10 req/min rate limiting (`429`) on `/api/v1/audit/screenshot`. Verified via `typecheck`, `next build`, 52/52 unit tests, and 4/4 live HTTP security tests.
- **Status:** Resolved in `fix/phase4-headers-host-lock-screenshot-limits` (Phase 4 of 5).

### FL-037 — Critical & High Production Dependency CVEs Across Next.js 14, Privy v2 & Transitive Packages (2026-12-09)
- **Repo / Component:** `voucha` / `package.json`, `package-lock.json`, `apps/web/package.json`, `packages/mcp/package.json`, `apps/web/next.config.mjs`, `apps/web/src/app/app/layout.tsx`, `apps/web/src/components/app-shell/PrivyOnboardingControl.tsx`, `apps/web/src/app/api/{actions/voucha/[wallet],audit/[wallet],v1/gate/[wallet]}/route.ts`
- **Symptom:** Security audit (`voucha-audit-results-v1.md`) identified Critical Finding #4: `next@14.2.21` (authorization bypass, cache poisoning, SSRF, DoS), `@privy-io/react-auth@2.25.0` (vulnerable `elliptic`/`viem`/`ws`/`zod` transitive tree), `vitest@2.1.8`, and transitive `postcss`, `stream-json`, and `uuid` advisories.
- **Fix:** Upgraded `next` to `15.5.29` (retaining Node 18.20.4 compatibility), `@privy-io/react-auth` to `^3.53.0` (with Solana peer deps + `next.config.mjs` webpack workspace module resolution), `vitest` to `^3.2.7`, and `zod` to `^4.6.7`, with root `overrides` for `postcss`, `ws`, `zod`, `stream-json`, and `uuid`. Migrated `cookies()`, `[wallet]` route `params`, and Privy v3 `@privy-io/react-auth/solana` hooks. Verified `npm audit --omit=dev --audit-level=high` = `0` vulnerabilities, full build, 52/52 tests, and live `next start` smoke test.
- **Status:** Resolved in `fix/phase5-dependency-cve-upgrades` (Phase 5 of 5 — all 10 audit findings closed).

### FL-038 — TRANSFER_SEEDED_SUPPLY False Positives, Harsh Labels, Hardcoded SOL->USDC Swap & Undeployed PDA Claims (2026-12-10)
- **Repo / Component:** `voucha` / `packages/core/src/dual-gate.ts`, `packages/core/tests/dual-gate.test.ts`, `apps/copy-gate-bot/tests/gate-bot.test.ts`, `apps/web/src/lib/{leaderboard.ts,agent-wallet.ts,telegram.ts,agent-llm.ts}`, `apps/web/src/app/api/v1/agent/run/route.ts`, `apps/web/src/components/{VouchaDashboard.tsx,LandingPipeline.tsx,app-shell/{LeaderboardView.tsx,AttestationsView.tsx,DevelopersView.tsx}}`, `apps/web/src/app/page.tsx`, `package.json`
- **Symptom:** Independent pre-submission audit (`voucha-audit.md`) flagged: (1) `TRANSFER_SEEDED_SUPPLY` fired on all 101 leaderboard wallets because stablecoins/SOL weren't excluded and `sold > bought` fired on pre-window carried inventory with zero inbound transfers; (2) named traders were labeled `"Fake PnL Caught"` with duplicate entries; (3) derived Verdict PDA pointed to an undeployed placeholder program; (4) autonomous copy-trade hardcoded `SOL -> USDC` instead of mirroring the trader's token; (5) `npm test` failed on fresh clone before `npm run build`; (6) hero used fictional `kolwhale.sol` and overflowed on mobile.
- **Fix:** Fixed `dual-gate.ts` (`isQuoteOrStableAsset`, self/sibling wallet exclusion, observed inbound transfer + complete-history requirement, `selectCopyTargetToken`), switched labels to neutral forensic copy + deduplicated leaderboard by trader name, wired real target-token mirroring in `agent/run` and `executeAutonomousBoundedSwap`, labeled Verdict PDA honestly as offchain Anchor spec while leading with live Solana Memo v1 proofs, added `pretest` in root `package.json`, and updated hero to real audited trader `Naruza` with responsive PnL typography. Verified fresh-clone `npm test` (56/56), `typecheck`, and `build`.
- **Status:** Resolved in `fix/detector-calibration-and-labels`.

### FL-039 — Static Solana Mainnet Sidebar Pill & Immediate `fetch failed` on `leaderboard:seed100` (2026-12-10)
- **Repo / Component:** `voucha` / `apps/web/src/components/app-shell/AppSidebar.tsx`, `apps/web/scripts/seed-leaderboard-100.mjs`
- **Symptom:** (1) The sidebar bottom pill showed static `Solana Mainnet / Data by CoinGecko API` instead of wallet connection status and sign-in/sign-out controls; (2) running `npm run leaderboard:seed100` immediately after `systemctl start voucha` exited with `fetch failed` (no server readiness wait) and exited early without re-scoring existing wallets when `existing.size >= 100`.
- **Fix:** Replaced `NetworkStatusCard` with Privy-backed `WalletStatusCard` showing live connection state, address copy, Settings, and Sign Out; added `waitForLocalServer()` (20s retry) and `--rescore` (`RESCORE=1`) mode to `seed-leaderboard-100.mjs`. Verified `node --check`, 5/5 workspace `typecheck`, and Next.js build compile.
- **Status:** Resolved in `fix/sidebar-wallet-pill-and-seed-retry`.

### FL-040 — Google AI Studio Prepayment Block on Gemini API (2026-12-10)
- **Repo / Component:** `voucha` / `apps/web/src/lib/agent-llm.ts`, `apps/web/src/app/api/v1/audit/screenshot/route.ts`
- **Symptom:** Google AI Studio suspended direct `GEMINI_API_KEY` requests pending prepayment (`Complete prepayment to resume your Gemini API service`), blocking both autonomous agent LLM decisions and screenshot OCR calls that defaulted to Gemini first.
- **Fix:** Promoted OpenRouter to primary in both `agent-llm.ts` (multi-model fallback chain with `OPENROUTER_AGENT_MODELS` override, HTTP `400` retry without `response_format`, plus optional `OPENAI_API_KEY` secondary) and `audit/screenshot/route.ts` (OpenRouter Vision Waves 1 & 2 before optional Wave 3). Demoted direct Google AI Studio to last-resort fallback and added `DISABLE_GEMINI_API=true` to bypass Gemini entirely. Verified via 5/5 workspace `npm run typecheck` (0 errors).
- **Status:** Resolved in `feat/openrouter-primary-llm`.

### FL-041 — Privy Modal Missing Installed Solana Wallet Detection & Showing 153 Alphabetical Wallets (2026-12-10)
- **Repo / Component:** `voucha` / `apps/web/src/components/PrivyClientProvider.tsx`, `apps/web/src/components/app-shell/AppSidebar.tsx`
- **Symptom:** Clicking Connect Wallet opened Privy's modal showing "Search through 153 wallets" sorted alphabetically (`1inch Wallet`, `AB Pay`, `Alicebob Wallet`, ...), failed to detect installed Solana browser extensions, and redirected users to wallet download pages.
- **Fix:** Configured `externalWallets.solana.connectors` with `toSolanaWalletConnectors({ shouldAutoConnect: true })` from `@privy-io/react-auth/solana`, set `appearance.walletList` to `["phantom", "solflare", "backpack", "jupiter", "detected_solana_wallets", "wallet_connect_qr_solana"]` with `showWalletLoginFirst: true`, and updated `AppSidebar.tsx` to display the connected external Solana wallet name and address. Verified via 5/5 workspace `typecheck` and full Next.js 15.5.29 build (19/19 routes).
- **Status:** Resolved in `fix/privy-solana-wallet-connectors`.

### FL-042 — `voucha.sh --update` Hit OOM Exit 137 (`Killed`) During `next build` on `lightsail2` (2026-12-10)
- **Repo / Component:** `voucha-lab` / `scripts/voucha.sh`
- **Symptom:** Running `voucha.sh --update` after merging `fix/privy-solana-wallet-connectors` exited with `Killed` / `code 137` during `Linting and checking validity of types ...` because `voucha.service` remained running during `npm run build` without a `NODE_OPTIONS` heap cap.
- **Fix:** Updated `cmd_update()` to stop `voucha.service` before building, run `NODE_OPTIONS="--max-old-space-size=1536" npm run build`, and unconditionally start `voucha.service` afterward (preserving non-zero build exit status). Verified via `bash -n scripts/voucha.sh`.
- **Status:** Resolved in `fix/voucha-sh-oom-safe-build`.

### FL-043 — Mobile Top Bar Leaking on Desktop & `/app/settings` Stuck Loading After `--env` Overwrote Secrets (2026-12-11)
- **Repo / Component:** `voucha` (`apps/web/src/components/app-shell/{AppSidebar.tsx,AgentSettingsView.tsx}`), `voucha-lab` (`scripts/voucha.sh`)
- **Symptom:** (1) The mobile top bar (`≡ | Voucha | ⚙`) appeared on desktop on every `/app/*` page; (2) `/app/settings` stayed stuck on `"Loading Agent Settings..."` indefinitely.
- **Root Cause:** (1) Commit `b7a6f1a` dropped `<div className="shell-mobile-bar-wrap">` (which carries desktop `display: none`) and replaced `shell-desktop-aside`/`shell-floating-sidebar` with unstyled `shell-sidebar`; (2) `voucha.sh --env` uploaded a local `.env` missing `VOUCHA_SESSION_SECRET`, causing live `/api/v1/agent/settings` to return HTTP 500, and `AgentSettingsView.tsx` kept rendering `"Loading Agent Settings..."` whenever `!data`.
- **Fix:** Restored `.shell-desktop-aside`, `.shell-floating-sidebar`, and `.shell-mobile-bar-wrap` in `AppSidebar.tsx`; updated `AgentSettingsView.tsx` to surface API errors with a Retry button; added a pre-upload check in `voucha.sh` `sync_env()` so `--env` refuses to overwrite remote secrets when local `.env` lacks them. Verified with 5/5 workspace `typecheck` and `bash -n`.
- **Status:** Resolved in `fix/shell-mobile-bar-and-settings-error`.
