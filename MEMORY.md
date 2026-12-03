# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-03
- **Current Phase:** Phase 3 Complete (PR bundle ready) -> Next: Phase 4 (Solana Memo Attestations, Actions/Blinks & x402 Gate)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): `origin/main` at `c5691c7`
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): `origin/main` at `d58e773` (PR #2 merged)

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0: Workspace setup, governance docs (`AGENTS.md`, `ORCHESTRATOR.md`, `BUILD_PLAN.md`, `MEMORY.md`, `FRICTION_LOG.md`), and `voucha` monorepo + CI scaffold
- [x] Phase 1: CoinGecko forensic data layer & Solana RPC fallback (`packages/core`) — merged via PR #1
- [x] Phase 2: Dual-Gate reconciliation engine (`ORPR` + `Copy-Window` + evidence Merkle root + `auditSolanaWallet`) — merged via PR #2
- [x] Phase 3: Grounded AI agent & Voucha MCP Server (`packages/mcp`) — 24/24 tests passing across `@voucha/core` + `@voucha/mcp`, clean build & typecheck green
- [ ] Phase 4: Solana Memo attestations, Actions/Blinks & x402 USDC gate (`packages/solana`)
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
- **2026-12-03 (ADR-008):** Use official `@modelcontextprotocol/sdk` (`^1.20.0`) + `zod` for `@voucha/mcp`, exposing `voucha_audit_wallet`, `voucha_check_copy_gate`, and `voucha_verify_attestation`; standardize compact Solana Memo receipt format `voucha:v1|<wallet>|<orpr>|<cw>|<verdict>|<ts>|<merkleRoot>|<hash16>` shared between Phase 3 verifier and Phase 4 Memo signer; order CI `build -> typecheck -> test` so workspace `.d.ts` declarations compile cleanly.

---

## Change & Update Log
### 2026-12-03 — Phase 3 Grounded AI Agent & MCP Server (`feat/phase3-mcp-agent`)
- Implemented `@voucha/mcp` (`packages/mcp`):
  - `src/formatter.ts`: `formatGroundedForensicReport()`, `describeFlag()`, and `buildCopyGateReason()` rendering strictly from deterministic `VouchaAuditResult` values and CoinGecko payload SHA-256 hashes.
  - `src/attestation-verifier.ts`: `encodeVouchaMemoReceipt()`, `parseVouchaMemoReceipt()`, and `verifyAuditEvidence()` recomputing canonical Merkle roots and validating Solana Memo receipts.
  - `src/server.ts`: `createVouchaMcpServer()` using official `@modelcontextprotocol/sdk` (`McpServer`) exposing `voucha_audit_wallet`, `voucha_check_copy_gate`, and `voucha_verify_attestation`.
  - `src/bin.ts`: Executable stdio MCP server entrypoint (`voucha-mcp`).
  - `tests/mcp-server.test.ts`: End-to-end MCP protocol tests over `InMemoryTransport` + formatter & tamper-detection tests.
- Updated root `package.json` (`build` compiles `@voucha/core` first) and `.github/workflows/ci.yml` (`build -> typecheck -> test`).
- Verified `npm run clean && npm run build && npm run typecheck && npm test` -> **7 test files, 24/24 tests passed**.
- Upgraded `apply-voucha-bundles.sh` to populate rich PR descriptions from commit bodies and auto-merge PRs to `main` on CI pass.
