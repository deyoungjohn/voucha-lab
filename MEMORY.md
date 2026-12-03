# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-03
- **Current Phase:** Phase 2 Complete (PR bundle ready) -> Next: Phase 3 (Grounded AI Agent & MCP Server)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): `origin/main` at `203963b`
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): `origin/main` at `5b2a9e6` (PR #1 merged)

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0: Workspace setup, governance docs (`AGENTS.md`, `ORCHESTRATOR.md`, `BUILD_PLAN.md`, `MEMORY.md`, `FRICTION_LOG.md`), and `voucha` monorepo + CI scaffold
- [x] Phase 1: CoinGecko forensic data layer & Solana RPC fallback (`packages/core`) — merged via PR #1, live smoke test verified (8 API calls, real Solana mainnet RPC funding extraction)
- [x] Phase 2: Dual-Gate reconciliation engine (`ORPR` + `Copy-Window` + evidence Merkle root + `auditSolanaWallet` orchestrator) — 21/21 unit tests passing, typecheck & build green
- [ ] Phase 3: Grounded AI agent & MCP server (`packages/mcp`)
- [ ] Phase 4: Solana Memo attestations, Actions/Blinks & x402 USDC gate (`packages/solana`)
- [ ] Phase 5: Voucha Web UI (`apps/web`) & Reference Copy-Trade Gate Bot (`apps/copy-gate-bot`)
- [ ] Phase 6: 10-wallet real-world validation, README polish & demo video

---

## Key Decisions Log
- **2026-12-03 (ADR-001):** Strict separation between `voucha-lab` (internal docs/memory/blueprints/handoffs) and `voucha` (public product repo). Default branch is `main` on both; `master` disallowed.
- **2026-12-03 (ADR-002):** TypeScript npm workspaces monorepo (`packages/core`, `packages/solana`, `packages/mcp`, `apps/web`, `apps/copy-gate-bot`) for `voucha`.
- **2026-12-03 (ADR-003):** Deterministic Dual-Gate accounting in `packages/core`; AI/MCP layer strictly cites deterministic outputs and CoinGecko payloads.
- **2026-12-03 (ADR-004):** Pagination caps (`maxTransferPages=3`, `maxTradePages=3`) + 5-min TTL caching to stay within ~6–10 CoinGecko calls/audit and <5s latency.
- **2026-12-03 (ADR-005):** Keep package compatibility aligned with Node `>=18.20` (cloud sandbox runs Node `v18.20.4`; CI tests on Node 20).
- **2026-12-03 (ADR-006):** Zero-external-runtime-dependency `@voucha/core` data layer using native `fetch`, `node:crypto` SHA-256 payload citations, and pure Solana JSON-RPC. Verified all 20 blueprint launchpad `dex_id`s live.
- **2026-12-03 (ADR-007):** Default `fetchWalletForensicData()` to a 30-day lookback window (CoinGecko's max per query) instead of 7 days; never grant `VERIFIED_COPYABLE` when `median_copy_window_sec` is `null` (emit `HISTORICAL_PNL_OUTSIDE_WINDOW` and classify as `MIXED_PROVENANCE` / `BLOCK`); anchor evidence with deterministic canonical-JSON SHA-256 binary Merkle root.

---

## Change & Update Log
### 2026-12-03 — Phase 2 Dual-Gate Reconciliation Engine (`feat/phase2-dual-gate-engine`)
- Incorporated live smoke test findings (`3FqnJwZ5...NMr`: 8 API calls, `$960.33` realized PnL, `0` trades/transfers in default 7-day window -> logged as `FL-006`).
- Upgraded `CoinGeckoSolanaClient.fetchWalletForensicData()` to default to a 29d 23h (~30-day) lookback window when `from`/`to` are omitted.
- Implemented in `packages/core`:
  - `src/types/verdict.ts`: Canonical Blueprint Section 6 `VouchaAuditResult`, `VouchaVerdictTier`, `CopyTradeGateDecision`, `TokenProvenanceBreakdown`, and all 7 flag schemas.
  - `src/merkle.ts`: `canonicalJson()` + deterministic SHA-256 binary `computeEvidenceMerkleRoot()`.
  - `src/dual-gate.ts`: `detectWashLoops()` (3-block near-identical buy/sell pairs), `evaluateDualGate()` (`Q_unfunded`, bonding-curve PDA exclusion, `DEV_HANDOFF`, `is_anomalous` + wash deduction, `ORPR`, `CW_median`, verdict tiers, `evidence_merkle_root`).
  - `src/auditor.ts`: High-level `auditSolanaWallet()` combining CoinGecko + Solana RPC PDA/funding fallback + Dual-Gate Engine.
  - Upgraded `src/scripts/smoke.ts` to output the full Dual-Gate Audit JSON.
- Added `tests/merkle.test.ts` and `tests/dual-gate.test.ts`; total **6 test files, 21/21 tests passed**; `npm run typecheck`, `npm test`, and `npm run build` all exited `0`.

### 2026-12-03 — Phase 1 Forensic Data Layer (Merged PR #1, `5b2a9e6`)
- Implemented CoinGecko 4 Solana wallet endpoints + token info + 20-launchpad verified registry + Solana RPC fallback (`12/12` tests passing).
- Live smoke test succeeded against CoinGecko Pro API + Solana mainnet RPC.
- Patched `apply-voucha-bundles.sh` to poll `statusCheckRollup` every 5s up to 5 minutes (`300s`) before running `gh pr checks --watch`.
