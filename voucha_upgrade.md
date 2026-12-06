# Voucha Upgrade Specification — 5 Medalist-Backed Product Upgrades

This specification extends `voucha_blueprint.md` with five concrete upgrades derived from analyzing **11,647 prize-winning projects** on [medalist.build](https://medalist.build) (ETHGlobal + Devfolio through Nov 2026). Each upgrade closes a specific hackathon and startup gap—moving **Voucha** from a single-wallet lookup tool into a viral consumer verifier, a sticky open leaderboard, a composable Solana onchain primitive, and a closed-loop execution gate.

## Upgrade Summary Matrix

| # | Upgrade | Winning Precedents on Medalist.build | Strategic Impact on Voucha |
|---|---|---|---|
| **1** | **Screenshot-to-Audit Verification Pipeline** | *Cap or No Cap* ([Medalist](https://medalist.build/projects/ethglobal/cap-or-no-cap-m8k1t)), *KOLlateral* ([Medalist](https://medalist.build/projects/ethglobal/kollateral-ho1d1)) | Turns viral X/Telegram PnL screenshots into instant CoinGecko-verified forensic audits—creating an unforgettable 3-minute demo hook. |
| **2** | **Live Two-Sided Open Leaderboard** | *RealReturn* ([Medalist](https://medalist.build/projects/ethglobal/realreturn-pu64y)), *KOLlateral* ([Medalist](https://medalist.build/projects/ethglobal/kollateral-ho1d1)) | Gives traders a reason to return every week (*"Voucha Verified"* vs. *"Staged PnL Debunked"*), directly answering Long Tail's retention test. |
| **3** | **Composable Onchain Verdicts (SAS / PDA)** | *Tanuki* ([Medalist](https://medalist.build/projects/ethglobal/tanuki-s8ew9)), *Mr Dolphin's Attestations Bazaar* ([Medalist](https://medalist.build/projects/devfolio/attestations-bazaar-ed30)) | Upgrades raw Memo hashes into machine-readable Solana accounts so any program, vault, or bot can call `is_voucha_copyable(wallet)` onchain. |
| **4** | **Human-Readable `.sol` & KOL Identity Layer** | *InsightAI* ([Medalist](https://medalist.build/projects/ethglobal/insightai-99km1)) | Replaces opaque base58 addresses with resolved `.sol` (SNS) domains and known KOL handles across reports, leaderboards, and Blinks. |
| **5** | **Closed-Loop x402 Copy-Trade Execution Bot** | *Whal-E* ([Medalist](https://medalist.build/projects/ethglobal/whal-e-awzsa)), *Nakal* ([Medalist](https://medalist.build/projects/ethglobal/nakal-qabnf)), *Degenmove* ([Medalist](https://medalist.build/projects/ethglobal/degenmove-tx81a)) | Bridges forensics into live Solana execution—blocking staged wallets & snipers while executing real Jupiter mirror swaps on verified wallets. |

---

## Upgrade 1: Screenshot-to-Audit Verification Pipeline

**Inspiration:** *Cap or No Cap* (\$2,000, ETHGlobal Bangkok 2024) verified fraudulent PnL cards inside Telegram using AI image parsing; *KOLlateral* (\$4,000 Finalist, ETHGlobal Lisbon 2026) created immutable public records of influencer calls so losing calls can't be deleted.

### Architecture Decision: Server-Side Vision LLM (Not Browser OCR)
Classical browser OCR (`Tesseract.js`) fails on dark neon PnL cards from Axiom, Photon, BullX, Trojan, GMGN, and `fomo.family`, ships a ~15–20MB client bundle, and cannot work inside X/Telegram bots or MCP clients. Voucha uses a **hybrid client-compression + server-side multimodal vision** pipeline:

1. **Client-Side Pre-Processing:** Browser resizes and compresses the uploaded PnL card to `max 1024px` WebP (~50–80KB) before posting to `POST /api/v1/audit/screenshot`.
2. **Server-Side Structured Vision Extraction:** A fast multimodal model (Gemini 2.5 Flash or GPT-4o-mini) extracts a strict JSON schema in ~1–2 seconds:
   ```json
   {
     "platform_detected": "Axiom | Photon | BullX | Trojan | GMGN | fomo.family | Unknown",
     "token_symbol": "$TICKER",
     "token_mint_if_visible": "optional_base58",
     "claimed_pnl_usd": 42100.00,
     "claimed_roi_pct": 840.5,
     "claimed_bought_usd": 5000.00,
     "claimed_sold_usd": 47100.00,
     "wallet_or_handle_if_visible": "optional_string",
     "extraction_confidence": 0.96
   }
   ```
3. **Editable Confirmation Chips (UX Safeguard):** Extracted fields render immediately as editable Charcoal chips above the audit panel so a user can fix a blurry ticker in one click—proving to judges that extraction is live and unscripted.
4. **Cross-Reconciliation & Claim Verdict:** Voucha pairs the extracted claim with the target Solana wallet (from screenshot, `.sol` lookup, or user input) and runs CoinGecko's Solana `pnl`, `transfers`, and `trades?include_anomalous=true`, emitting one of four **Claim Verdicts**:
   * `CLAIM_VERIFIED`: Claimed PnL matches CoinGecko organic realized PnL within ±10%.
   * `CLAIM_EXAGGERATED`: Wallet traded organically, but headline/screenshot figure overstates realized profit by >25% (e.g., showing peak unrealized PnL).
   * `TRANSFER_SEEDED_CAP`: Profit exists onchain, but `transfers` proves supply was seeded off-market or via `developer_address` / wash loops.
   * `FABRICATED_SCREENSHOT`: No matching trades or token position exist for that wallet in CoinGecko's Solana history.

---

## Upgrade 2: Live Two-Sided Open Leaderboard ("Voucha Verified" vs. "Staged PnL Debunked")

**Inspiration:** *RealReturn* (\$2,000 Finalist, ETHGlobal NY 2023) built an open leaderboard of verified investment returns to fight fake FOMO; *KOLlateral* turned public accountability into a repeat-visit destination.

### Product Design
Instead of a one-off search box, Voucha's home workspace features a live, filterable two-sided leaderboard spanning all **18 CoinGecko-indexed Solana launchpads** (`pump-fun`, `pumpswap`, `letsbonk-fun`, `raydium-launchlab`, `meteora-dbc`, `boop-fun`, `bags-fm`, `moonshot`, `moonit`, `heaven`, plus the 8 creator/agent launchpads):

* **Tab A — Voucha Verified (Copyable Smart Money):** Ranked by **Organic Copyable Realized PnL**, restricted strictly to wallets passing `ORPR >= 80%`, `DEV_HANDOFF == false`, anomalous volume `< 5%`, and `median_copy_window_sec >= 15s`. Includes a 1-click **"Copy via Gate"** action.
* **Tab B — Staged PnL Debunked (Accountability Feed):** Highlights high-profile wallets whose headline PnL collapses under transfer/wash reconciliation—displaying **Headline PnL → Verified Organic PnL**, exact collapse percentage, primary flag (`DEV_HANDOFF`, `TRANSFER_SEEDED_SUPPLY`, `ANOMALOUS_TRADES`, `UNCOPYABLE_SNIPER`), and a permanent onchain attestation link so KOLs cannot quietly erase debunked calls.

### Credit-Safe Refresh Pipeline
* Maintain a curated seed list of 50–100 active Solana wallets (pulled from CoinGecko `Top Token Traders` across trending Pump.fun / letsbonk.fun / Meteora DBC tokens + user-submitted audits).
* Re-audit top leaderboard wallets on a staggered 6-hour background cron (~600–800 CoinGecko calls/cycle), caching results in Redis/Postgres so unlimited visitors browse the leaderboard with **zero incremental CoinGecko API calls**.

---

## Upgrade 3: Composable Onchain Verdicts (Solana Attestation Service / PDA Schema)

**Inspiration:** *Tanuki* (ETHGlobal Tokyo 2023 Finalist) and *Mr Dolphin's Attestations Bazaar* (\$6,000 across 4 sponsors, ETHDenver 2024) won top prizes by making wallet scores **composable onchain primitives** readable by other smart contracts rather than isolated web badges.

### Onchain Account Upgrade
Alongside human-readable Solana Memo receipts, Voucha writes each completed audit into a deterministic **Solana PDA (or Solana Attestation Service / SAS schema)** keyed by `["voucha_verdict", audited_wallet_pubkey]`:

```rust
pub struct VouchaVerdictAccount {
    pub audited_wallet: Pubkey,       // 32 bytes
    pub authority: Pubkey,            // 32 bytes (Voucha attestor key)
    pub verdict: u8,                  // 0=REFUSE, 1=MIXED, 2=UNCOPYABLE, 3=VERIFIED_COPYABLE
    pub orpr_bps: u16,                // Organic Realized Profit Ratio (0..10000)
    pub median_copy_window_sec: u32,  // Median first-buy to first-sell window
    pub flags_bitmask: u16,           // Bit flags: TRANSFER_SEEDED, DEV_HANDOFF, WASH, SNIPER, SOL_CLUSTER
    pub evidence_hash: [u8; 32],      // SHA-256 of canonical CoinGecko evidence bundle
    pub audited_at: i64,              // Unix timestamp
    pub ttl_secs: u32,                // Freshness window (default: 86400s)
}
```

### Why This Matters
* Any Solana copy-trade vault, Telegram bot, or Anchor program can enforce a **1-line fail-closed onchain check**: `require!(verdict.verdict == 3 && now - verdict.audited_at <= verdict.ttl_secs, ErrorCode::WalletNotVouchaVerified)`.
* Judges immediately see a real reason Voucha belongs *on Solana* beyond a standard web dashboard.

---

## Upgrade 4: Automatic Human-Readable Identity Resolution (`.sol` SNS + KOL Registry)

**Inspiration:** *InsightAI* (HackMoney 2026 ENS Winner) made whale intelligence immediately readable by reverse-resolving raw addresses to ENS names, avatars, and X handles.

### Implementation
* **SNS Reverse Lookup:** On every audit and leaderboard render, resolve the Solana wallet's favorite `.sol` domain via Bonfida Solana Name Service (`@bonfida/spl-name-service` or Helius/RPC lookup), cached for 24 hours.
* **Optional Public KOL Handle Mapping:** Match against a lightweight open JSON registry of publicly known Solana KOL wallets (clearly labeled *"Publicly attributed"* vs. *"SNS `.sol` verified"*).
* **Surface Impact:** Every forensic card, Blink preview, and X bot reply reads `kolwhale.sol · 94% Transfer-Seeded` instead of `DEhkPX...6QKJ`, dramatically improving legibility in screenshots and the 3-minute demo.

---

## Upgrade 5: Closed-Loop Execution — Live x402-Gated Copy-Trade Bot Demo

**Inspiration:** Read-only forensic agents (*brexo*, \$500) won smaller prizes on Medalist than agents that closed the loop into execution (*Whal-E*, \$3,011; *Arcane - Tachyon*, \$2,500; *Nakal*, \$500 x402+1inch; *Degenmove*, \$700).

### Reference Copy-Trade Agent Flow
Voucha ships a lightweight, runnable **Reference Copy-Trade Gate Bot** (`/examples/copy-trade-agent`) inside the same public GitHub repo so judges can watch Voucha gate real capital end-to-end:

1. **Signal Intake:** Bot monitors a watchlist of 3 Solana wallets (1 `STAGED_PNL_REFUSE`, 1 `ORGANIC_BUT_UNCOPYABLE` 3-second sniper, 1 `VERIFIED_COPYABLE` organic trader).
2. **Pre-Copy Gate Check (x402 + SAS):** Before mirroring any buy, the bot checks Voucha's onchain SAS/PDA account; if missing or expired, it calls Voucha's MCP/REST endpoint (`GET /api/v1/gate/{wallet}`) paying **\$0.01 USDC on Solana via x402**.
3. **Fail-Closed Execution:**
   * If `STAGED_PNL_REFUSE` or `ORGANIC_BUT_UNCOPYABLE` → Bot **refuses** the mirror trade and logs a verifiable refusal receipt citing the exact `flags` and `evidence_hash`.
   * If `VERIFIED_COPYABLE` → Bot requests a bounded Jupiter v6 quote (e.g., 0.05 SOL cap, max 150 bps slippage) and executes the real Solana swap.

---

## Updated End-to-End Architecture

```mermaid
flowchart TB
    S1["PnL Screenshot Upload (Compressed WebP)"] --> VIS["Server Vision LLM (Structured Claim JSON)"]
    S2["Wallet / .sol / fomo.family Link"] --> ID["SNS .sol & KOL Identity Resolver"]
    VIS -->|"Editable Claim Chips"| AGENT["Voucha Forensic Agent (CoinGecko MCP)"]
    ID --> AGENT
    AGENT --> CG["CoinGecko Solana Suite (balances, transfers, pnl, trades?include_anomalous=true, 18 Launchpads)"]
    AGENT --> RPC["Solana RPC Fallback (Native SOL Funding & Curve PDA Check)"]
    CG & RPC --> GATE["Dual-Gate Engine (ORPR + Copy-Window + Claim Reconciliation)"]
    GATE --> SAS["Solana Onchain Verdict (SAS / PDA Account + Memo Hash)"]
    GATE --> LB["Two-Sided Live Leaderboard (Verified vs Debunked)"]
    SAS --> BOT["Reference Copy-Trade Bot (x402 $0.01 USDC Gate -> Jupiter Swap / Refusal)"]
```

## Updated 14-Day Sprint Integration Plan (Dec 1–15, 2026)

* **Days 1–3:** Core CoinGecko 4-endpoint Solana reconciler + 18-launchpad attribution + Solana RPC fallback (`transfers` PDA exclusion & native SOL funding).
* **Days 4–5:** **Upgrade 1** (Server-side Vision LLM endpoint + claim reconciliation) & **Upgrade 4** (`.sol` SNS reverse resolution).
* **Days 6–7:** **Upgrade 3** (Lightweight Anchor PDA / SAS attestation program deployed to Solana + TypeScript SDK for `is_voucha_copyable`).
* **Days 8–10:** Next.js UI implementing `DESIGN.md` (Linear dark-first aesthetic), **Upgrade 2** (Two-Sided Live Leaderboard with background cron cache), editable screenshot claim chips, and Solana Blinks.
* **Days 11–12:** **Upgrade 5** (Reference Copy-Trade Gate Bot using Voucha MCP + Solana x402 \$0.01 USDC payment + Jupiter bounded mirror swap).
* **Days 13–14:** End-to-end validation on 10 real Solana wallets + 3 real PnL screenshots, README & CoinGecko attribution check, and 3-minute demo video recording.
