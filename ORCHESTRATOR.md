# ORCHESTRATOR.md — Orchestrator Operating Protocol & Decision Log

## Role & Current Mode
- **Orchestrator:** Gemini (currently operating as both Orchestrator and sole build agent).
- **Execution Model:** Orchestrator writes code, runs tests in cloud sandbox, and delivers `.bundle` files to the human operator (`deyoungjohn`), who applies each bundle to a separate worktree, opens a PR, runs CI, and merges to `main`.
- **Authority:** Only the Orchestrator may merge to `main` (via human operator PR approval/merge in bundle mode). All other agents must push to feature branches and open PRs.

## Mandatory Pre-Flight Rule
**Before doing anything in either repo, run `git pull` on both `voucha` and `voucha-lab` first.**

```bash
git -C voucha-lab pull --ff-only
git -C voucha pull --ff-only
```

*(While `voucha` has 0 commits on `origin`, verify remote refs via `git ls-remote` before pulling.)*

---

## Architecture Decision Records (ADRs)

### ADR-001: Repository Split & Branch Standard (2026-12-03)
- **Decision:** Maintain strict separation between `voucha-lab` (internal docs, blueprints, handoffs, agent memory, friction log) and `voucha` (public hackathon & startup product repo). Default branch for both repos is `main`; `master` is deleted/disallowed.
- **Status:** Accepted. Both GitHub repos verified to use `main` with no `master` branch on `origin`.

### ADR-002: TypeScript Monorepo Architecture for `voucha` (2026-12-03)
- **Decision:** Structure `voucha` as an npm workspaces TypeScript monorepo:
  - `packages/core`: CoinGecko Solana API client (4 wallet endpoints + token info + launchpad registry), Solana RPC fallback (PDA verification + oldest SOL funding tx), and deterministic Dual-Gate Engine (`ORPR` + `Copy-Window` + verdict tiers + evidence Merkle root).
  - `packages/mcp`: Grounded Voucha MCP server exposing forensic wallet audit tools with exact CoinGecko payload citations and optional x402 payment gate support.
  - `packages/solana`: Solana Memo attestation builder/verifier, Solana Actions/Blinks payload generator, and x402 USDC payment verification middleware.
  - `apps/web`: Next.js web UI for wallet auditing, live forensic breakdown, Solana Action/Blink endpoint (`/api/actions/voucha/[wallet]`), and "Anchor Verdict Onchain" flow.
  - `apps/copy-gate-bot`: Lightweight reference copy-trade filter bot consuming Voucha over MCP/REST + x402 to demonstrate autonomous allow/block gating.
- **Rationale:** Single language (TypeScript) across core reconciler, MCP SDK, `@solana/web3.js`, Next.js web app, and Blinks eliminates cross-language serialization bugs and maximizes velocity for the Dec 15 deadline.
- **Status:** Accepted.

### ADR-003: Deterministic Math First, LLM Synthesis Second (2026-12-03)
- **Decision:** All numerical accounting (`Q_unfunded`, `ORPR`, anomalous trade volume, `CW_median`, verdict tier classification, and SHA-256 evidence hash) is computed deterministically in `packages/core`. Any AI/agent narrative layer strictly cites the deterministic JSON output and raw CoinGecko payload references—never recalculating numbers in prose.
- **Rationale:** Directly satisfies the blueprint's zero-hallucination requirement and makes the core engine 100% unit-testable with offline fixtures.
- **Status:** Accepted.

### ADR-004: Pagination & Latency Guardrails (2026-12-03)
- **Decision:** Implement configurable cursor pagination caps (`MAX_TRANSFER_PAGES=3`, `MAX_TRADE_PAGES=3`, `TOP_TOKENS_LIMIT=5`) plus in-memory/Redis TTL caching (default 5 minutes) to keep deep audits within ~6–10 CoinGecko calls and <5s latency, while flagging `TRUNCATED_HISTORY` in metadata if a whale wallet exceeds the cap.
- **Rationale:** Addresses Blueprint Open Question #2 and protects the 500,000-call Analyst quota (500 RPM).
- **Status:** Proposed (to be tuned against real Solana whale wallets in Phase 1 & Phase 6).

### ADR-005: Node.js Runtime Compatibility (2026-12-03)
- **Decision:** Target Node.js `>=18.20.0` compatibility in `packages/*` and CI (testing on Node 20 in GitHub Actions while keeping cloud sandbox Node 18.20.4 runnable for core/MCP/solana packages), or pin Next.js to a version compatible with Node 18.20+ (Next.js 14.2.x) unless Node 20 is installed in the sandbox.
- **Rationale:** Cloud sandbox currently runs Node `v18.20.4`. Choosing Next.js 14.2.x (or upgrading sandbox Node if needed) guarantees we can build and test `apps/web` inside the cloud sandbox without friction.
- **Status:** Accepted.

### ADR-006: Zero-Dependency Core Data Layer & Live-Verified 20-Launchpad Registry (2026-12-03)
- **Decision:** Keep `@voucha/core`'s Phase 1 data clients (`CoinGeckoSolanaClient` and `SolanaRpcFallbackClient`) free of heavy runtime dependencies by using Node's native `fetch` and `node:crypto` (for SHA-256 payload citations) plus direct Solana JSON-RPC calls. Include all 20 live-verified Solana launchpad `dex_id`s from `/networks/solana/dexes`.
- **Rationale:** Zero dependency bloat, fast CI/sandbox installs (~6s), full offline testability via injectable `fetchFn`, and 100% alignment with CoinGecko's live Solana DEX index.
- **Status:** Accepted.

### ADR-007: Dual-Gate Verification Policy & 30-Day Default Window (2026-12-03)
- **Decision:** Default `fetchWalletForensicData()` to a 30-day window (`29d 23h`) when `from`/`to` are omitted. In `evaluateDualGate()`, never grant `VERIFIED_COPYABLE` (`ALLOW`) unless `median_copy_window_sec` is observed within the trade window and `>= requiredMinCopyWindowSec`; wallets with positive all-time PnL and zero trades in window emit `HISTORICAL_PNL_OUTSIDE_WINDOW` and classify as `MIXED_PROVENANCE` (`BLOCK`). Anchor audit evidence with a deterministic canonical-JSON SHA-256 binary Merkle root (`evidence_merkle_root`).
- **Rationale:** Prevents stale/historical wallets with unverified copyability from bypassing the copy-trade gate, while maximizing CoinGecko's 30-day query window.
- **Status:** Accepted.

### ADR-008: Official MCP SDK, Shared Memo Receipt Format & Workspace CI Build Order (2026-12-03)
- **Decision:** Build `@voucha/mcp` on the official `@modelcontextprotocol/sdk` (`McpServer` + `StdioServerTransport`) with `zod` input validation, exposing `voucha_audit_wallet`, `voucha_check_copy_gate`, and `voucha_verify_attestation`. Standardize the compact Solana Memo receipt format (`voucha:v1|<wallet>|<orpr>|<cw>|<verdict>|<ts>|<merkleRoot>|<hash16>`) across Phase 3 verification and Phase 4 Memo signing. Order CI steps as `build -> typecheck -> test` with `@voucha/core` compiled first so dependent workspaces resolve `.d.ts` declarations cleanly.
- **Rationale:** Official MCP SDK ensures drop-in compatibility with Claude Desktop, Cursor, and autonomous agent harnesses; sharing one canonical Memo format eliminates Phase 3/4 drift.
- **Status:** Accepted.

### ADR-009: `@voucha/solana` Primitives & `uuid@^9.0.1` Override for Node 18/20 Compatibility (2026-12-03)
- **Decision:** Package all Solana onchain primitives (Memo attestation builder/signer/verifier, Solana Actions/Blinks v2.2.1 GET/POST + `actions.json`, and Solana x402 `$0.01 USDC` payment gate with replay protection) inside `@voucha/solana` on `@solana/web3.js@^1.95.8`, with root `overrides.uuid = "^9.0.1"` to keep `rpc-websockets` compatible across Node 18 and Node 20.
- **Rationale:** Keeps Next.js API routes and the copy-trade bot thin, reusable, and 100% unit-tested offline while remaining ready for devnet/mainnet-beta signing.
- **Status:** Accepted.

### ADR-010: Next.js 14 App Router Web Terminal, Strict Client/Server Boundary & Dual-Transport Copy-Gate Bot (2026-12-03)
- **Decision:** Build `apps/web` on Next.js `14.2.21` App Router with strict separation between client constants (`presets.ts`) and server-only CoinGecko/Solana logic (`showcase.ts` & API routes), exposing `/api/audit/[wallet]` (x402-protected), `/actions.json`, and `/api/actions/voucha/[wallet]` (Blinks v2.2.1). Build `apps/copy-gate-bot` supporting both MCP (`@modelcontextprotocol/sdk`) and HTTP+x402 `$0.01 USDC` payment retry. Order root `npm run build` as `core -> mcp -> solana -> copy-gate-bot -> web`.
- **Rationale:** Keeps First Load JS minimal (~91 kB), guarantees offline judge testing via 3 cryptographically valid showcase wallets while supporting live CoinGecko + Solana RPC audits, and keeps CI deterministic.
- **Status:** Accepted.

### ADR-011: Expo.dev Light-First Design System (`DESIGN.md`), External vs. In-App Shell Split & Logo-Only Branding (2026-12-04)
- **Decision:** Standardize Voucha's UI on Expo.dev's light-first Radix Slate design system (documented in `voucha-lab/DESIGN.md` from live `expo.dev` stylesheets). Separate external pages (`/`, `/user-guide`, `/docs`) using `ExternalShell` (header + footer) from in-app pages (`/app` and future routes) using `AppShell` (compact header, no footer). Use `voucha.svg` inside a `32x32` `#1c2024` tile with no wordmark, and ship a matching `apps/web/src/app/icon.svg` favicon.
- **Rationale:** Eliminates dark-mode AI slop and horizontal text overflows, establishes clean editorial/docs surfaces alongside a distraction-free in-app workspace, and scales cleanly as more in-app pages are added.
- **Status:** Accepted.

### ADR-012: Expo.dev Dark Mode & View-Transitions Theme Toggle (2026-12-04)
- **Decision:** Add full light/dark theme support to `apps/web` using Expo.dev's live-extracted Radix Slate dark palette (`:root[data-theme="dark"]`), a no-flash inline initialization script in `layout.tsx`, and a beUI-style animated View Transitions `ThemeToggle` (`circle`, `rectangle`, `circle-blur`, `blinds` variants with `prefers-reduced-motion` fallback) placed in both `ExternalShell` and `AppShell`.
- **Rationale:** Gives users instant light/dark switching across external and in-app pages with smooth circular View Transition reveals and zero hydration flicker.
- **Status:** Accepted.

### ADR-013: Linear Dark-Mode-Only UI & 5 Medalist-Backed Upgrades (2026-12-06)
- **Decision:** Adopt the Linear dark-first design system (`DESIGN.md`: `#08090a`, `#0f1011`, `#191a1b`, `#23252a`, `#5e6ad2`, dark-mode only, removing `ThemeToggle`) and ship all 5 upgrades from `voucha_upgrade.md`: (1) Screenshot-to-Audit pipeline (`reconcileScreenshotClaim` + `POST /api/v1/audit/screenshot` + client WebP compression & editable Charcoal claim chips), (2) Two-Sided Open Leaderboard (`GET /api/v1/leaderboard` + Verified vs. Debunked tabs), (3) Composable Solana PDA Verdicts (`pda-verdict.ts` 117-byte Borsh SDK + Anchor Rust program `voucha_verdict`), (4) `.sol` SNS & KOL identity resolution (`identity.ts`, 24h cache), and (5) Closed-loop x402 gate endpoint (`GET /api/v1/gate/[wallet]`) + bounded Jupiter quote client (`0.05 SOL` cap, `150 bps` max slippage).
- **Rationale:** Elevates Voucha from a single-wallet audit tool into a viral screenshot verifier, sticky open leaderboard, composable Solana onchain primitive, and closed-loop execution gate while keeping production RAM footprint around ~126 MB RSS on a 4GB Lightsail server.
- **Status:** Accepted.

### ADR-015: Inter-Only Typography, Liquid Glass Controls & Normie-First Audit UX (2026-12-06)
- **Decision:** Standardize Voucha on hardcoded self-hosted Inter (`@fontsource-variable/inter`) as the only webfont, port the Liquid Glass WebGL2/Canvas component suite from `fairbook-lab` into `voucha-lab` and `apps/web`, restore the `Voucha` brand name beside the logo across all `/app/*` routes, and hide technical forensics behind Liquid Glass tooltips and a Technical Proof modal.
- **Details:**
  - Monospace (`ui-monospace`) is strictly reserved for `.mono-copy`, `code`, `pre`, and `.code-block` (copyable wallet addresses, hashes, and code snippets); all KPIs, tables, badges, and UI controls use Inter with `font-variant-numeric: tabular-nums`.
  - Liquid Glass controls (`GlassSwitch`, `GlassRangeSlider`, `GlassSelect`, `GlassModal`, `GlassMenu`, `GlassTabs`, `GlassTooltip`) replace native HTML controls across `/app`, `/app/leaderboard`, `/app/attestations`, `/app/copy-gate`, and `/app/developers`.
  - Primary audit screen leads with an instant plain-English verdict (*Safe to Copy*, *Fake PnL — Do Not Copy*, *Too Fast to Copy*) and 4 plain numbers (*Claimed Profit*, *Real Profit*, *Real Profit Share*, *Time to Copy*), while PDA, SHA-256 Merkle root, Memo payload, and CoinGecko citations live inside the Liquid Glass Technical Proof modal.

### ADR-016: Pre-Submission Stealth README & Automated CI OpSec Guard (2026-12-07)
- **Decision:** Scrub all hackathon/provider strategy keywords (`coingecko`, `long tail`, `superteam`, `hackathon`, `medalist`, `blueprint`, `bounty`, `prize pool`) from public `voucha/README.md` during active development and enforce this with `packages/core/tests/opsec-readme.test.ts` in CI.
- **Details:** Prevents automated GitHub-scanning bots/agents from scraping strategy before submission. Scheduled Google Tasks reminder for **Dec 14, 2026 (9:00 AM)** (1 day before deadline) to remove `opsec-readme.test.ts`, restore full CoinGecko attribution + "How CoinGecko API is used" / "How Solana is used" sections, and publish the 10-wallet validation report.

### ADR-017: Gemma 4 31B Primary + OpenRouter Free Vision Fallback for Screenshot OCR (2026-12-07)
- **Decision:** Switch `POST /api/v1/audit/screenshot` from `gemini-2.5-flash` (capped at 20 RPD on free AI Studio quota) to `gemma-4-31b-it` (14,400 RPD, 30 RPM free) -> `gemma-4-26b-a4b-it` (14,400 RPD) -> `gemini-2.5-flash-lite` -> OpenRouter free vision models (`google/gemma-4-31b-it:free`, `qwen/qwen2.5-vl-72b-instruct:free`, `google/gemma-4-26b-a4b-it:free`).
- **Details:** Places `inline_data` before prompt text per Gemma 4 multimodal best practices, omits `responseMimeType` on Gemma endpoints (stripping markdown fences safely), returns `extractionModel` for live benchmarking, and allows zero-code overrides via `GEMINI_VISION_MODELS` and `OPENROUTER_VISION_MODELS`.

### ADR-018: 2-Wave Parallel Multi-Provider Race for Screenshot OCR (2026-12-07)
- **Decision:** Replace sequential Google -> OpenRouter vision fallback in `POST /api/v1/audit/screenshot` with a 2-wave `Promise.any` parallel race (`9s` per-model timeout).
- **Details:** Live 6-card probe confirmed `nvidia/nemotron-3.5-super-vl:free` extracted GMGN (`$55,810`, `6580%`) and `fomo.family` (`$765,894.85`, `59.11%`) accurately in ~8s, while sequential Google 503s caused 35s client timeouts before OpenRouter ran. Racing primary OpenRouter + Google in Wave 1 cuts latency from ~35s to ~4–8s and isolates Google 503 spikes.
