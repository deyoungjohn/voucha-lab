# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-03
- **Current Phase:** Phase 5 Complete (PR bundle ready) -> Next: Phase 6 (Real-Wallet Validation, README Polish & Demo Submission)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): `origin/main` at `a818bb0`
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): `origin/main` at `023bb3c` (PR #4 merged)

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0: Workspace setup, governance docs, monorepo + CI scaffold
- [x] Phase 1: CoinGecko forensic data layer & Solana RPC fallback (`packages/core`) — merged PR #1
- [x] Phase 2: Dual-Gate reconciliation engine (`ORPR` + `Copy-Window` + Merkle root + `auditSolanaWallet`) — merged PR #2
- [x] Phase 3: Grounded AI agent & Voucha MCP Server (`packages/mcp`) — merged PR #3
- [x] Phase 4: Solana Memo attestations, Actions/Blinks & x402 USDC gate (`packages/solana`) — merged PR #4
- [x] Phase 5: Voucha Web UI (`apps/web`) & Reference Copy-Trade Gate Bot (`apps/copy-gate-bot`) — all 5 workspaces built, typechecked, 35/35 tests passing, CLI bot demo verified
- [ ] Phase 6: 10-wallet real-world validation, README polish & demo video

---

## Key Decisions Log
- **2026-12-03 (ADR-001 – ADR-009):** Repo split, npm workspaces monorepo, deterministic Dual-Gate engine, 30-day default lookback, official `@modelcontextprotocol/sdk`, `@voucha/solana` Memo/Blinks/x402 with `uuid@^9.0.1` override.
- **2026-12-03 (ADR-010):** Build `apps/web` on Next.js `14.2.21` App Router (Node 18.20+ compatible) with strict client/server module separation (`presets.ts` vs. `showcase.ts`) so `@voucha/core`'s `node:crypto` stays strictly server-side. Build `apps/copy-gate-bot` supporting both live `@modelcontextprotocol/sdk` MCP and HTTP+x402 `$0.01 USDC` payment retry. Order root `npm run build` deterministically: `core -> mcp -> solana -> copy-gate-bot -> web`.

---

## Change & Update Log
### 2026-12-03 — Phase 5 Web UI & Reference Copy-Trade Gate Bot (`feat/phase5-web-and-bot`)
- Implemented `@voucha/copy-gate-bot` (`apps/copy-gate-bot`):
  - `src/gate-bot.ts`: `VouchaCopyGateBot` supporting MCP (`voucha_check_copy_gate`) and HTTP+x402 (`402 -> X-PAYMENT -> 200`) with TTL decision caching.
  - `src/demo.ts`: Runnable CLI demo (`npm --workspace=@voucha/copy-gate-bot run demo`) demonstrating automatic `BLOCK` on staged whale + 3.2s sniper and `ALLOW` on verified organic trader.
  - `tests/gate-bot.test.ts`: End-to-end Vitest integration tests over real `InMemoryTransport` MCP + x402 payment flow.
- Implemented `@voucha/web` (`apps/web`, Next.js 14 App Router):
  - `src/lib/presets.ts` & `src/lib/showcase.ts`: 3 cryptographically valid showcase wallets (computed via `evaluateDualGate()`) + live CoinGecko/Solana RPC fallback when `COINGECKO_API_KEY` is configured.
  - `src/app/api/audit/[wallet]/route.ts`: REST audit endpoint protected by `@voucha/solana`'s `verifyX402Payment()`.
  - `src/app/actions.json/route.ts` & `src/app/api/actions/voucha/[wallet]/route.ts`: Spec-compliant Solana Actions/Blinks v2.2.1 `GET`/`POST`/`OPTIONS` endpoints returning Blink cards and unsigned Memo transactions.
  - `src/components/VouchaDashboard.tsx` & `src/app/globals.css`: Dark institutional forensic terminal UI with Headline -> Organic PnL collapse cards, ORPR/CW gauges, copy-latency slider, flags, token provenance table, one-click Anchor Verdict Onchain, shareable Blink URL copy, and CoinGecko payload citations.
- Verified `npm run clean && npm run build && npm run typecheck && npm test` -> **all 5 workspaces built cleanly, 11 test files, 35/35 tests passed**.
