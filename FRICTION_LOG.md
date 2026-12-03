# FRICTION_LOG.md — Bugs, Wrong Assumptions & Fixes

Log every bug, unexpected environment behavior, API discrepancy, or incorrect assumption here along with root cause and resolution so agents never repeat the same mistake.

## Entry Template
```markdown
### FL-XXX: Short Title (YYYY-MM-DD)
- **Repo / Component:**
- **Symptom / Assumption:**
- **Root Cause:**
- **Fix / Mitigation:**
- **Status:** Open | Resolved
```

---

## Logged Entries

### FL-001: Attached `voucha` File Was GitHub HTML Instead of Zip Archive (2026-12-03)
- **Repo / Component:** Workspace setup / `voucha`
- **Symptom / Assumption:** Assumed both attached repos (`voucha` and `voucha-lab`) were git repos or zip archives. `voucha-lab` was a zip archive, while `voucha` was an HTML document (`deyoungjohn/voucha · GitHub`).
- **Root Cause:** `https://github.com/deyoungjohn/voucha.git` is an empty repository (0 commits), so GitHub's archive download returned the repository HTML page.
- **Fix / Mitigation:** Verified both public remotes via `git ls-remote`, cloned `voucha-lab` (`origin/main` at `913594d`) and `voucha` (empty repo on `main`) directly via HTTPS git.
- **Status:** Resolved.

### FL-002: Blueprint Launchpad Count Discrepancy — "18 DEX IDs" vs. 20 Listed IDs (2026-12-03)
- **Repo / Component:** `voucha_blueprint.md` Section 3 / `packages/core` launchpad registry
- **Symptom / Assumption:** Section 3 is titled "18 DEX IDs" (10 Tier-1 + "8 IDs" in row 2), but row 2 actually lists 10 IDs (`daos-fun`, `virtuals-solana`, `clanker-solana`, `stonkfun`, `memefun`, `wavebreak`, `token-mill`, `printr-v2`, `easya-kickstart`, `zora`), making 20 total `dex_id` entries.
- **Root Cause:** Likely counting error in the blueprint table or pairing of `pump-fun`/`pumpswap` and `moonshot`/`moonit`.
- **Fix / Mitigation:** In Phase 1, query CoinGecko's live `/onchain/networks/solana/dexes` endpoint to verify every active `dex_id`, confirm exact count, and document the verified registry in `packages/core`.
- **Status:** Open (scheduled for Phase 1 verification).

### FL-003: Cloud Sandbox Node.js Version Is `v18.20.4` (2026-12-03)
- **Repo / Component:** Cloud sandbox runtime / `apps/web` & tooling
- **Symptom / Assumption:** Newer frontend frameworks (e.g., Next.js 15/16, Vite 6+) often require Node `>=20.9`.
- **Root Cause:** Cloud sandbox ships with Node `v18.20.4` and npm `9.2.0`.
- **Fix / Mitigation:** Pin `apps/web` to Node 18-compatible versions (e.g., Next.js 14.2.x) and keep `packages/*` compatible with Node `>=18.20` (while CI runs on Node 20), so all builds and tests execute reliably in both sandbox and GitHub Actions.
- **Status:** Resolved (mitigation adopted in ADR-005).

### FL-004: `npm run <script> --workspaces --if-present` Fails When Zero Workspaces Exist (2026-12-03)
- **Repo / Component:** `voucha` / root `package.json` & CI
- **Symptom / Assumption:** Assumed `--if-present` would exit `0` when `packages/*` and `apps/*` only contained `.gitkeep` placeholders.
- **Root Cause:** `npm` throws `npm ERR! No workspaces found!` if no directory matching `"workspaces"` contains a `package.json`.
- **Fix / Mitigation:** Added minimal `packages/core/package.json` (`@voucha/core`) in Phase 0 scaffold so `npm install`, `npm run typecheck`, `npm test`, and `npm run build` all pass cleanly in both sandbox and GitHub Actions CI.
- **Status:** Resolved.
