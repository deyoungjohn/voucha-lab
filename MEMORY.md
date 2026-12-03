# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-03
- **Current Phase:** Phase 4 Complete (PR bundle ready) -> Next: Phase 5 (Next.js Web UI & Reference Copy-Trade Gate Bot)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): `origin/main` at `480f903`
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): `origin/main` at `6404d4b` (PR #3 auto-merged)

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0: Workspace setup, governance docs, monorepo + CI scaffold
- [x] Phase 1: CoinGecko forensic data layer & Solana RPC fallback (`packages/core`) — merged PR #1
- [x] Phase 2: Dual-Gate reconciliation engine (`ORPR` + `Copy-Window` + Merkle root + `auditSolanaWallet`) — merged PR #2
- [x] Phase 3: Grounded AI agent & Voucha MCP Server (`packages/mcp`) — merged PR #3
- [x] Phase 4: Solana Memo attestations, Actions/Blinks & x402 USDC gate (`packages/solana`) — 33/33 tests passing across all 3 packages
- [ ] Phase 5: Voucha Web UI (`apps/web`) & Reference Copy-Trade Gate Bot (`apps/copy-gate-bot`)
- [ ] Phase 6: 10-wallet real-world validation, README polish & demo video

---

## Key Decisions Log
- **2026-12-03 (ADR-001):** Strict separation between `voucha-lab` and `voucha`. Default branch is `main` on both; `master` disallowed.
- **2026-12-03 (ADR-002):** TypeScript npm workspaces monorepo (`packages/core`, `packages/solana`, `packages/mcp`, `apps/web`, `apps/copy-gate-bot`).
- **2026-12-03 (ADR-003):** Deterministic Dual-Gate accounting in `packages/core`; AI/MCP layer strictly cites deterministic outputs and CoinGecko payloads.
- **2026-12-03 (ADR-004):** Pagination caps (`maxTransferPages=3`, `maxTradePages=3`) + 5-min TTL caching (~6–10 CoinGecko calls/audit).
- **2026-12-03 (ADR-005):** Node `>=18.20` compatibility in sandbox (`v18.20.4`) while CI runs on Node 20.
- **2026-12-03 (ADR-006):** Zero-runtime-dependency `@voucha/core` data layer + 20 live-verified Solana launchpad `dex_id`s.
- **2026-12-03 (ADR-007):** 30-day default lookback window + `HISTORICAL_PNL_OUTSIDE_WINDOW` guard + canonical-JSON SHA-256 binary Merkle root.
- **2026-12-03 (ADR-008):** Official `@modelcontextprotocol/sdk` (`McpServer` + `StdioServerTransport`) for `@voucha/mcp`; shared `voucha:v1|...` Memo receipt format; CI `build -> typecheck -> test`.
- **2026-12-03 (ADR-009):** Implement Solana onchain primitives in `@voucha/solana` on `@solana/web3.js@^1.95.8` with root `overrides: { uuid: "^9.0.1" }` (fixing `rpc-websockets` CJS/ESM `require(esm)` on Node 18/20); expose reusable Memo, Actions/Blinks v2.2.1, and x402 USDC `$0.01` gate modules directly consumed by Phase 5 web API routes and copy-gate bot.

---

## Change & Update Log
### 2026-12-03 — Phase 4 Solana Memo, Actions/Blinks & x402 Gate (`feat/phase4-solana-onchain`)
- Implemented `@voucha/solana` (`packages/solana`):
  - `src/memo.ts`: `SOLANA_MEMO_PROGRAM_ID`, `encodeSolanaMemoReceipt()`, `parseSolanaMemoReceipt()`, `buildMemoAttestationInstruction()`, `buildUnsignedMemoTransaction()`, `anchorAuditOnSolana()`, `extractMemoFromSerializedTransaction()`, and `verifyOnchainMemoAttestation()`.
  - `src/blinks.ts`: `SOLANA_ACTIONS_CORS_HEADERS` (Actions v2.2.1 + mainnet/devnet CAIP-2 IDs), `buildActionsJson()`, `buildVouchaBlinkGetResponse()`, and `buildVouchaBlinkPostResponse()`.
  - `src/x402.ts`: `USDC_MINTS`, `buildX402PaymentRequired()` (`402` + `X-Payment-Required`), `encodeX402PaymentHeader()`, `parseX402PaymentHeader()`, and `verifyX402Payment()` with free-tier bypass, `$0.01 USDC` (`10000` atomic units) validation, recipient/mint checks, replay protection (`consumedSignatures`), and optional onchain verification hook.
- Added 3 Vitest suites (`memo.test.ts`, `blinks.test.ts`, `x402.test.ts`).
- Resolved `FL-008` (`rpc-websockets` requiring ESM `uuid`) via root `overrides.uuid = "^9.0.1"`.
- Verified `npm run clean && npm run build && npm run typecheck && npm test`: **10 test files, 33/33 tests passed** (21 core + 3 mcp + 9 solana).
