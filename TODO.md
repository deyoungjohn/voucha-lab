# Voucha — Remaining Master TODO (Blueprint + Upgrades -> Dec 15 Submission)

**Status as of Dec 7, 2026:** Core monorepo (`@voucha/core`, `@voucha/mcp`, `@voucha/solana`, `@voucha/copy-gate-bot`, `@voucha/web`) is built, passing 44/44 tests, and live at `https://voucha.incepture.dev` (`127.0.0.1:41780`) with a working CoinGecko Analyst API key and 3 real live-audited Solana mainnet example wallets.

Execute the remaining items in order below.

---

## Step 1 — Replace Synthetic Leaderboard Seed with Real Mainnet Wallets + Persistent Storage (DONE)
*Blueprint Phase 6 · Upgrade 2*
- [x] Replace the synthetic in-memory seed rows in `apps/web/src/lib/leaderboard.ts` with 15–20 real live-audited Solana mainnet wallets (balanced between **Safe to Copy** and **Fake PnL Caught**).
- [x] Persist leaderboard snapshots to a local JSON/SQLite store (e.g., `~/voucha/data/leaderboard.json`) so rankings survive `voucha.sh --update` / service restarts.
- [x] Add a staggered 6-hour background refresh script/systemd timer on `lightsail2` (~100–200 CoinGecko calls/cycle) so visitors browse real rankings with zero incremental API cost.

## Step 2 — Calibrate Dual-Gate Wash-Loop Threshold (NEXT) & Write 10-Wallet Validation Report
*Blueprint Phase 2 & 6*
- [x] Tune `WASH_LOOP_DETECTED` in `packages/core` so a single tiny rapid scalp on a high-volume organic trader (e.g. `Schoen` at 86.1% ORPR / 321s hold) doesn't trigger an unconditional `STAGED_PNL_REFUSE` — require meaningful wash volume share (e.g., `>= 10%` of volume or `>= 2` pairs) while keeping true wash/staged wallets blocked.
- [ ] *(Deferred to final pre-submission pass)* Run and save a 10-real-wallet validation report (`voucha-lab/handoffs/validation-10-wallets.md`) spanning Pump.fun, letsbonk.fun, Meteora DBC, and Bags.fm.

## Step 3 — Live End-to-End Screenshot-to-Audit OCR Testing (DONE — 80% pass rate on 10-card live benchmark)
*Upgrade 1*
- [x] Wired Gemma 4 31B (`gemma-4-31b-it`) default + Gemma 4 26B + OpenRouter free vision fallback in `POST /api/v1/audit/screenshot`.
- [x] Added `GEMINI_API_KEY` and `OPENROUTER_API_KEY` and upgraded to 2-wave parallel race (`ADR-018`).
- [x] Live 10-card multi-platform benchmark verified 8/10 (80%, 7.2s–16.9s, zero timeouts) across Axiom, GMGN, Trojan, Jupiter, fomo.family, and Padre. on `https://voucha.incepture.dev/app` and verify live structured extraction, editable claim chips, and all claim verdicts (`CLAIM_VERIFIED`, `CLAIM_EXAGGERATED`, `TRANSFER_SEEDED_CAP`, `FABRICATED_SCREENSHOT`).

## Step 4 — Verify Real Onchain Solana Proof & Live Blink Card (DONE — Live Devnet Memo Tx Confirmed)
*Blueprint Phase 4 · Upgrade 3*
- [x] Anchored real Voucha Memo v1 verdict receipt on Solana Devnet directly from `https://voucha.incepture.dev/app` via browser wallet signing: `https://explorer.solana.com/tx/4zJTKXXpSZzCz9xJixoQGH1NbuhSGYcDJygdr3hSrzVu4xAghRQ2PRjgaUs3xXZWY4mSzbvk15zSbxY36knsCejL?cluster=devnet`
- [x] Verified `/actions.json`, `GET`/`POST /api/actions/voucha/[wallet]`, and `512x512` `voucha-blink-icon.png` returning `HTTP 200` with Solana Actions `2.2.1` CORS headers (`dial.to` itself was paused on Vercel `503 DEPLOYMENT_PAUSED` on Dec 7, 2026; in-app signing hits the exact same `POST /api/actions/voucha/[wallet]` Blink endpoint).
- [ ] *(Optional)* Deploy `packages/solana/programs/voucha_verdict/src/lib.rs` to Solana Devnet and set `VOUCHA_VERDICT_PROGRAM_ID` in `.env`.

## Step 5 — Closed-Loop Copy-Trade Bot Live Run (DONE — Live Gate + Jupiter Quote + x402 Verified)
*Blueprint Phase 5 · Upgrade 5*
- [x] Added `npm run demo:live --workspace=@voucha/copy-gate-bot` (`apps/copy-gate-bot/src/demo-live.ts`) and upgraded `/api/v1/gate/[wallet]` (deduplicated flags + `?x402=1` demo challenge mode).
- [x] Verified live against `https://voucha.incepture.dev/api/v1/gate` + `https://lite-api.jup.ag/swap/v1/quote`: `Naruza` -> `ALLOW` (`86.8%` ORPR, `2832s` hold) + bounded Jupiter quote (`0.25 SOL` capped to `0.05 SOL` -> `2.9741 USDC`, `<=150bps` slippage, `0%` impact); `Cupsey` (`46.4%`, `MIXED_PROVENANCE`) & `Oracle Dev` (`5.5%`, `STAGED_PNL_REFUSE`) -> `BLOCK` before routing (`0 SOL` risked).
- [x] Verified x402 `$0.01 USDC` (`10000` atomic units, Devnet mint `4zMMC9srt5Ri5X14GAgXhaHii3GnPAEERYPJgZJDncDU`) HTTP `402` challenge -> `X-PAYMENT` `200 OK` settlement -> replay `402` rejection.

## Step 5b — External Integrations & Live Mainnet x402 (DONE)
- [x] Build local Mainnet agent wallet generator (`wallet:create`), real Mainnet SPL USDC `onchainVerifier` on `/api/v1/gate/[wallet]?x402=mainnet`, and live `demo:x402-mainnet` runner.
- [x] Live Solana Mainnet x402 `$0.01 USDC` autonomous agent payment confirmed & verified onchain via RPC (`HTTP 402` -> SPL USDC transfer -> `HTTP 200 paid_x402` -> `ALLOW` + Jupiter quote `0.05 SOL -> 2.9679 USDC`): `https://explorer.solana.com/tx/jPYyqijgXJfkQcSYaKWmDDrJfaSLEKqhfjajCPK6vt91oAZKFJBi4zTSP5X9Gdjii6ownH7XX6Juho6yLMZDSia`
- [x] Built Telegram `@thevouchabot` (`POST /api/telegram/webhook`, `apps/web/src/lib/telegram.ts`, `apps/web/scripts/setup-telegram-webhook.mjs`) supporting group screenshot/wallet replies, inline `@thevouchabot <wallet>` in any chat, and DM forwarding.

## Step 6 — Pre-Production Polish & Popular Traders Picker (NEXT)
*User Reminder · Polish*
- [ ] Add the curated **Popular Solana Traders** quick-audit picker (linked to real Kolscan/public KOL wallets) before public launch.
- [ ] Double-check CoinGecko API attribution (`Data powered by CoinGecko API`) is clearly visible on `/`, `/app`, `/app/leaderboard`, and MCP/CLI outputs per hackathon rules.
- [x] Overhauled mobile responsiveness (`<= 640px`), fixed `Settings` popover viewport clamping, added neutral `INSUFFICIENT_ACTIVITY` tier, and renamed `Claimed` -> `Reported` on wallet audits.

## Step 7 — Final README, 3-Minute Demo Video & Superteam Earn Submission (Before Dec 15, 23:59 UTC)
*Blueprint Phase 6*
- [ ] **Dec 14 (1 day before deadline):** Remove `packages/core/tests/opsec-readme.test.ts`, restore all CoinGecko/Long Tail keywords, and finalize `voucha/README.md` with:
  - `How CoinGecko API is used` (all 4 Solana wallet endpoints + token info + attribution)
  - `How Solana is used` (Memo v1 receipts, Actions/Blinks v2.2.1, x402 USDC gate, Anchor Verdict PDA, RPC PDA/funding checks)
  - Setup steps, `.env.example`, architecture diagram, and 2–4 real screenshots/GIFs of `https://voucha.incepture.dev`
- [ ] Record 3-minute demo video tailored to **Long Tail: AI Agents with CoinGecko Data** (autonomous loop first: live wallet + screenshot audit -> grounded CoinGecko SHA-256 proof -> onchain Memo/Blink -> copy-trade bot blocking staged whale & allowing verified trader).
- [ ] Submit live URL (`https://voucha.incepture.dev`), public GitHub repo, and demo video on Superteam Earn before **Dec 15, 2026 (23:59 UTC)**.
