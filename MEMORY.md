# MEMORY.md — Permanent Build Log & Agent Memory

This file is the canonical running log of workspace state, changes, decisions, bugs fixed, and next steps across sessions.

---

## Current Workspace State
- **Date:** 2026-12-03
- **Current Phase:** Phase 0 (Workspace, Governance & CI Foundation)
- **Active Agent:** Orchestrator (sole agent; bundle-to-PR handoff mode)
- **Repositories:**
  - `voucha-lab` (`https://github.com/deyoungjohn/voucha-lab.git`): Default branch `main` (base commit `913594d`), no `master` branch.
  - `voucha` (`https://github.com/deyoungjohn/voucha.git`): Empty repository on `origin` (0 commits), default branch `main`, no `master` branch.

## Phase Progress
- [x] Blueprint read (`voucha_blueprint.md`)
- [x] Phase 0: Workspace setup, governance docs (`AGENTS.md`, `ORCHESTRATOR.md`, `BUILD_PLAN.md`, `MEMORY.md`, `FRICTION_LOG.md`), and `voucha` monorepo + CI scaffold
- [ ] Phase 1: CoinGecko forensic data layer & Solana RPC fallback (`packages/core`)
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
- **2026-12-03 (ADR-004):** Pagination caps + 5-min TTL caching to stay within 6–10 CoinGecko calls/audit and <5s latency.
- **2026-12-03 (ADR-005):** Keep package compatibility aligned with Node `>=18.20` (cloud sandbox runs Node `v18.20.4`; CI tests on Node 20).

---

## Change & Update Log
### 2026-12-03 — Phase 0 Workspace Initialization
- Pulled `voucha-lab` (`origin/main` at `913594d`, already up to date) and verified `voucha` remote is empty (0 commits).
- Verified both repos already use `main` and have no `master` branch on `origin`.
- Created `voucha-lab` governance & planning files on branch `chore/workspace-setup`:
  - `AGENTS.md` (Rule 0 `git pull` first, Rule 1 Orchestrator-only `main` authority, repo separation, grounding, logging, security, quality gates)
  - `ORCHESTRATOR.md` (protocol + ADR-001 through ADR-005)
  - `BUILD_PLAN.md` (Phases 0–6 anchored to Dec 3–15, 2026)
  - `MEMORY.md` (this log)
  - `FRICTION_LOG.md` (initial entries FL-001, FL-002, FL-003)
  - `handoffs/.gitkeep`
- Created `voucha` initial Phase 0 monorepo & CI scaffold on `main`:
  - `.gitignore`, `.env.example`, `package.json`, `tsconfig.base.json`, `README.md`, `.github/workflows/ci.yml`
  - Workspace directory stubs for `packages/core`, `packages/solana`, `packages/mcp`, `apps/web`, `apps/copy-gate-bot`

---

## Active Open Questions (From Blueprint)
1. **Self-transfer vs. insider hand-off heuristic:** How to distinguish cold-to-hot self-transfers from `DEV_HANDOFF` / wash-loop transfers without false positives (planned for Phase 1/2 via shared SOL funding-source check + explicit non-dev self-transfer heuristics).
2. **Pagination depth cap for ultra-high-frequency wallets (>10,000 txs):** Tune page cap in Phase 1/6 to keep deep audit under 5s while flagging truncated history transparently.
3. **Launchpad ID count reconciliation:** Blueprint Section 3 header says "18 DEX IDs" while the table lists 20 IDs (10 Tier-1 + 10 Creator/Agent/Niche). Verify exact live IDs against `/onchain/networks/solana/dexes` in Phase 1.
