# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-03
- **Current Phase:** Phase 1 Complete (PR bundle ready) -> Next: Phase 2 (Dual-Gate Engine)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): `origin/main` at `96afde5`
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): `origin/main` at `67d5a8e`

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0: Workspace setup, governance docs (`AGENTS.md`, `ORCHESTRATOR.md`, `BUILD_PLAN.md`, `MEMORY.md`, `FRICTION_LOG.md`), and `voucha` monorepo + CI scaffold
- [x] Phase 1: CoinGecko forensic data layer & Solana RPC fallback (`packages/core`) — 12/12 unit tests passing, typecheck & build green
- [ ] Phase 2: Dual-Gate reconciliation engine (`ORPR` + `Copy-Window` + evidence Merkle root)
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
- **2026-12-03 (ADR-006):** Zero-external-runtime-dependency `@voucha/core` data layer using native `fetch`, `node:crypto` SHA-256 payload citations, and pure Solana JSON-RPC (`getAccountInfo` + `getSignaturesForAddress` + `getTransaction`). Verified all 20 blueprint launchpad `dex_id`s live against `/networks/solana/dexes`.

---

## Change & Update Log
### 2026-12-03 — Phase 1 Forensic Data Layer (`feat/phase1-forensic-data-layer`)
- Verified exact CoinGecko Pro/Analyst API schemas from official docs for all 5 endpoints (`balances`, `pnl`, `transfers`, `trades?include_anomalous=true`, `tokens/{address}/info`), including `x-cg-pro-api-key` header, `balance_raw`/`amount_raw` null fallbacks, `from`/`to` 30-day pair constraint, and cursor pagination (`meta.next_cursor`).
- Live-verified all 20/20 blueprint Solana launchpad `dex_id`s against `/networks/solana/dexes` (resolving `FL-002`).
- Implemented `@voucha/core` (`packages/core`):
  - `src/types/coingecko.ts`: Exact CoinGecko response types, normalized forensic types, and `parseCoinGeckoAmount` fallback.
  - `src/launchpads.ts`: 20-launchpad verified registry + known Solana bonding-curve program IDs.
  - `src/cache.ts`: `CacheAdapter` + `MemoryTtlCache` (5-min default TTL, LRU eviction).
  - `src/coingecko-client.ts`: `CoinGeckoSolanaClient` with retry/backoff on `429`/`5xx`, caching, cursor pagination with `truncated` flag, SHA-256 payload citations, and `fetchWalletForensicData` orchestrator.
  - `src/solana-rpc.ts`: `SolanaRpcFallbackClient` for bonding-curve PDA/vault exclusion and oldest native SOL funding source extraction.
  - `src/scripts/smoke.ts`: Live CLI smoke test (`npm --workspace=@voucha/core run smoke -- <wallet>`).
- Added 4 Vitest suites (`12/12` tests passing); `npm run typecheck`, `npm test`, and `npm run build` all exited `0`.

### 2026-12-03 — Phase 0 Workspace Initialization
- Bootstrapped `voucha-lab` governance docs (`96afde5`) and `voucha` monorepo + CI scaffold (`67d5a8e`) on `origin/main`.
- Added stateful WSL bundle automation scripts (`fetch-voucha-bundles.sh` and `apply-voucha-bundles.sh`).

---

## Active Open Questions (From Blueprint)
1. **Self-transfer vs. insider hand-off heuristic:** Address in Phase 2 using `SolanaRpcFallbackClient.getOldestSolFundingSource` + `developer_address` matching.
2. **Pagination depth cap for ultra-high-frequency wallets (>10,000 txs):** Defaulted to 3 pages (`per_page=300`, up to 900 transfers/trades) with `truncated: true` metadata; tune against live whale wallets in Phase 6.
