# AGENTS.md — Hard Rules for All Voucha Agents

These rules are mandatory for every agent working on `voucha` and `voucha-lab`. Violations block PR merge.

## Rule 0: Sync Before Any Work (`git pull` First)
Before reading, editing, branching, or running commands in either repository, run `git pull` on **both** `voucha` and `voucha-lab` first to ensure local state matches `origin/main`.

```bash
git -C voucha-lab pull --ff-only
git -C voucha pull --ff-only
```

*(Exception: while `voucha` has 0 commits on `origin`, verify with `git ls-remote` before pulling.)*

## Rule 1: Main Branch Authority
**Only the Orchestrator can push to `main` (and approve/merge PRs into `main`).**
- All other agents must branch off `main` (e.g., `feat/<scope>`, `fix/<scope>`, `chore/<scope>`), push to their feature branch, and open a PR to be reviewed and merged by the Orchestrator.
- Default branch for both `voucha` and `voucha-lab` is `main`. The `master` branch must not exist.

## Rule 2: Repository Separation
- **`voucha-lab` (Private / Internal):** Internal documentation, `AGENTS.md`, `ORCHESTRATOR.md`, `BUILD_PLAN.md`, `MEMORY.md`, `FRICTION_LOG.md`, `voucha_blueprint.md`, handoffs, prompts, and research artifacts.
- **`voucha` (Public Product Repo):** Production code, tests, CI workflows, `.env.example`, and public documentation (`README.md`, screenshots/GIFs, CoinGecko attribution).
- **Never** commit internal lab docs, agent scratchpads, private keys, API keys, or `.env` files into `voucha`.

## Rule 3: Bundle & Worktree Handoff Protocol (Current Solo-Orchestrator Mode)
When running in cloud-sandbox mode without direct push access to GitHub:
1. Work on a dedicated feature branch off `main` (except bootstrapping an empty repo's initial `main` commit).
2. Run all feasible tests, typechecks, and lint checks in the sandbox and report exact results.
3. Export a clean `git bundle` containing the branch commits (`git bundle create <name>.bundle main..<branch>`, or `--all` for an initial repo bootstrap) and provide exact local worktree + PR commands for the human operator.
4. Any test or command that requires local secrets, wallets, live RPC/API keys, or unsupported runtimes must be handed off with exact copy-paste commands.

## Rule 4: Zero Hallucinated Data & Strict Evidence Grounding
- Every forensic metric (`ORPR`, realized PnL, transfer-seeded supply, anomalous volume, `CW_median`, launchpad attribution) must be deterministically computed from real CoinGecko API / Solana RPC payloads or explicitly labeled fixture data in unit tests.
- Never fabricate wallet addresses, transaction signatures, CoinGecko response fields, or test pass results.
- Never claim a command or test passed unless it was actually executed and exited `0`.

## Rule 5: Mandatory Logging
- **Every significant change, milestone, architectural decision, or PR handoff** must be logged in `voucha-lab/MEMORY.md`.
- **Every bug, failed assumption, API quirk, or environment mismatch** (and its fix) must be logged in `voucha-lab/FRICTION_LOG.md`.
- **Every architectural or scope decision by the Orchestrator** must be recorded in `voucha-lab/ORCHESTRATOR.md`.

## Rule 6: Security & Secrets Hygiene
- Never hardcode or commit CoinGecko API keys, Solana keypairs, RPC keys, or x402 facilitator secrets.
- All configuration must read from environment variables documented in `voucha/.env.example`.
- All Solana signing or onchain memo anchoring in automated tests must use ephemeral/mocked keypairs or devnet fixtures—never mainnet private keys.

## Rule 7: Quality Gates Before Handoff
Every code PR in `voucha` must pass before merge:
- TypeScript typecheck (`npm run typecheck`)
- Unit & integration tests (`npm test`)
- Production build (`npm run build`)
- Clean `git status` with no untracked temporary artifacts

## Rule 8: PR Traceability
Every PR opened against `main` must carry a clear, structured description of the work done (summary of changes, files/packages affected, and verification results) in its commit body and PR body for full auditability.
