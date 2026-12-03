# Voucha — Phased Build Plan

**Source:** `voucha_blueprint.md`  
**Hackathon:** Long Tail: a CoinGecko API Hackathon on Solana (CoinGecko API × Superteam)  
**Target Track:** AI Agents with CoinGecko Data  
**Timeline:** Dec 3 – Dec 15, 2026 (12 days remaining; submission deadline Dec 15, 2026)

---

## Phase 0: Workspace, Governance & CI Foundation (Dec 3)
**Goal:** Establish clean repo separation, agent governance, monorepo scaffolding, and automated CI.
- **Deliverables (`voucha-lab`):**
  - `AGENTS.md`, `ORCHESTRATOR.md`, `BUILD_PLAN.md`, `MEMORY.md`, `FRICTION_LOG.md`, `handoffs/`
- **Deliverables (`voucha`):**
  - npm workspaces monorepo scaffold (`packages/core`, `packages/solana`, `packages/mcp`, `apps/web`, `apps/copy-gate-bot`)
  - Shared `tsconfig.base.json`, `.gitignore`, `.env.example`, starter `README.md`
  - GitHub Actions CI workflow (`.github/workflows/ci.yml`) running install, typecheck, test, and build
- **Exit Gate:** Both repos on `main` (no `master`), CI workflow valid, bundles cleanly applied and merged.

---

## Phase 1: CoinGecko Forensic Data Layer & Solana RPC Fallback (Dec 4–5)
**Goal:** Build and test the typed data ingestion layer connecting all 4 CoinGecko Solana wallet endpoints, token/launchpad metadata, and lightweight Solana RPC mitigations.
- **Deliverables (`packages/core`):**
  - Typed CoinGecko Analyst/Pro API client with rate-limit awareness, retry/backoff, and 5-minute TTL cache (in-memory + optional Redis adapter):
    - `GET /onchain/wallets/{address}/balances`
    - `GET /onchain/wallets/{address}/pnl`
    - `GET /onchain/networks/solana/wallets/{address}/transfers` (cursor-paginated)
    - `GET /onchain/networks/solana/wallets/{address}/trades?include_anomalous=true` (cursor-paginated)
    - `GET /onchain/networks/solana/tokens/{address}/info` (`developer_address`, `developer_holding_percentage`, `launchpad_details`)
  - Launchpad registry verified live against `/onchain/networks/solana/dexes` (reconciling the blueprint's 18-launchpad list — see `FRICTION_LOG.md` FL-002).
  - Lightweight Solana RPC fallback client:
    - Bonding-curve program PDA check (excludes verified curve vaults from `TRANSFER_SEEDED_SUPPLY` false positives).
    - Oldest funding transaction lookup (`getSignaturesForAddress`) for native SOL gas-funding cluster heuristics.
- **Exit Gate:** 100% unit tests passing with realistic mock fixtures + live smoke-test script (run locally with `COINGECKO_API_KEY`) verifying all 4 endpoints against real Solana wallets.

---

## Phase 2: Dual-Gate Reconciliation Engine (`ORPR` + `Copy-Window`) (Dec 6–7)
**Goal:** Implement the deterministic forensic accounting engine and verdict schema from Blueprint Section 6.
- **Deliverables (`packages/core`):**
  - **Gate 1 (PnL Provenance):**
    - Unfunded-sale detection: $Q_{\text{unfunded}, i} = \max(0, Q_{\text{sold on DEX}, i} - Q_{\text{bought on DEX}, i})$.
    - Inbound SPL transfer matching (excluding verified bonding-curve PDAs) and `DEV_HANDOFF` attribution against `developer_address`.
    - Anomalous & wash-loop deduction (`is_anomalous == true` OR matching buy/sell legs within 3 blocks with near-identical size).
    - Organic Realized Profit Ratio (`ORPR`) computation.
  - **Gate 2 (Copyability):**
    - Median copy-window latency (`CW_median`) across up to the last 20 profitable positions (first buy to first sell).
    - Configurable user copy latency threshold (default: `< 15s` -> `UNCOPYABLE_SNIPER`).
  - **Verdict Engine & Evidence Hashing:**
    - Deterministic verdict tiers: `VERIFIED_COPYABLE`, `ORGANIC_BUT_UNCOPYABLE`, `MIXED_PROVENANCE`, `STAGED_PNL_REFUSE`.
    - Canonical JSON output matching Blueprint Section 6 schema.
    - Deterministic SHA-256 `evidence_merkle_root` over cited CoinGecko payloads & token breakdowns.
- **Exit Gate:** Comprehensive unit test suite covering all 4 verdict tiers, PDA exclusion, `DEV_HANDOFF`, wash-loop 3-block detection, edge cases (zero PnL, negative PnL, truncated pagination), and deterministic hash stability.

---

## Phase 3: Grounded AI Agent & MCP Server (Dec 8–9)
**Goal:** Wrap the deterministic engine in a grounded MCP server and forensic report generator with zero hallucinated figures.
- **Deliverables (`packages/mcp`):**
  - MCP Server exposing:
    - `voucha_audit_wallet`: Full Dual-Gate audit returning canonical JSON + cited evidence pointers.
    - `voucha_check_copy_gate`: Fast allow/block decision for copy-trade bots (`allow`, `verdict`, `orpr`, `cw_median`, `flags`).
    - `voucha_verify_attestation`: Verifies an onchain Solana Memo attestation hash against an audit payload.
  - Evidence-cited narrative formatter (strictly referencing deterministic output fields and CoinGecko endpoint payloads).
  - Integration harness compatible with CoinGecko MCP Server workflows.
- **Exit Gate:** Automated MCP protocol integration tests (stdio/HTTP transport) verifying schema compliance and zero ungrounded numbers.

---

## Phase 4: Solana Onchain Integration — Memo Attestations, Blinks & x402 Gate (Dec 10–11)
**Goal:** Ship real Solana onchain primitives: verifiable Memo attestations, shareable Solana Actions/Blinks, and x402 USDC pay-per-audit middleware.
- **Deliverables (`packages/solana` + API routes):**
  - **Solana Memo Attestation:** Builds and verifies compact SHA-256 verdict receipt transactions (`wallet`, `orpr`, `cw_median`, `verdict`, `audit_timestamp`, `evidence_merkle_root`) via Solana Memo program (`MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr`).
  - **Solana Actions / Blinks:** Spec-compliant `/api/actions/voucha/[wallet]` endpoint returning `GET` Blink metadata + `POST` unsigned Memo attestation transaction for X, Telegram, and `fomo.family` Clans, plus `actions.json`.
  - **Solana x402 Payment Gate:** HTTP `402 Payment Required` middleware for `$0.01 USDC` per deep audit on Solana (with free summary tier + devnet/mainnet-beta configurable facilitator & bypass toggle for local testing).
- **Exit Gate:** Unit & integration tests for Memo serialization/hashing, Actions/Blinks spec validation (`actions.json` + CORS headers + transaction serialization), and x402 `402` challenge/verification flow; devnet transaction verified locally.

---

## Phase 5: Voucha Web UI & Reference Copy-Trade Gate Bot (Dec 12–13)
**Goal:** Deliver the startup-grade frontend experience and end-to-end autonomous copy-trade bot demo.
- **Deliverables (`apps/web`):**
  - Wallet audit dashboard: paste any Solana wallet -> live pipeline trace across CoinGecko's 4 Solana endpoints -> dramatic "Headline PnL vs. Voucha Verified Organic PnL" collapse card, token-by-token provenance table, copy-window latency chart, and flags breakdown.
  - One-click **"Anchor Verdict Onchain"** (Solana Wallet Adapter / Memo tx) and **"Copy Blink Card"** shareable preview for X / `fomo.family`.
  - Preset showcase wallets (1 `STAGED_PNL_REFUSE`, 1 `ORGANIC_BUT_UNCOPYABLE` sniper, 1 `VERIFIED_COPYABLE` organic trader) for instant judge testing.
- **Deliverables (`apps/copy-gate-bot`):**
  - Lightweight reference copy-trade filter bot consuming Voucha via MCP/REST + x402: subscribes to sample trader signals and automatically **blocks** staged/sniper wallets while **allowing** `VERIFIED_COPYABLE` wallets with logged receipts.
- **Exit Gate:** `npm run build` passes cleanly, responsive UI verified, end-to-end bot simulation passes in CI.

---

## Phase 6: Real-Wallet Validation, Polish & Hackathon Submission (Dec 14–15)
**Goal:** Stress-test against 10 real Solana wallets, finalize documentation & attribution, and record the 3-minute demo video.
- **Deliverables:**
  - Validation report across 10 real Solana wallets spanning Pump.fun, letsbonk.fun, Meteora DBC, and Bags.fm (organic traders, snipers, and transfer-seeded whales) saved in `voucha-lab/handoffs/`.
  - Final `voucha/README.md` including:
    - **How CoinGecko API is used** (all 4 Solana wallet endpoints + token info + attribution)
    - **How Solana is used** (Memo attestations, Actions/Blinks, x402 USDC gate, RPC PDA/funding checks)
    - Setup instructions, `.env.example`, architecture diagram, and 2–4 screenshots/GIFs
  - 3-minute demo video following Blueprint Section 7 storyboard.
- **Exit Gate:** All CI checks green on `main`, live deployment verified, Superteam Earn submission completed before Dec 15 deadline.
