# Voucha — Startup-Grade Product Blueprint

**Tagline:** Autonomous Solana smart-money veracity agent and copy-trade gate across all 18 CoinGecko-indexed Solana launchpads—separating organic, copyable DEX profit from transfer-seeded supply, wash loops, and uncopyable snipers.

**Target Hackathon:** [Long Tail: a CoinGecko API Hackathon on Solana](https://superteam.fun/earn/hackathon/long-tail) (CoinGecko API × Superteam, Dec 1–15, 2026; results Dec 22, 2026)  
**Primary Track:** [AI Agents with CoinGecko Data](https://superteam.fun/earn/listing/long-tail-ai-agents-with-coingecko-data/) (\$27,310 track pool: \$6,250 USDC + 1-year CoinGecko API plans)  
**API Tier Included:** Complimentary CoinGecko Analyst Plan (500,000 monthly calls, 500 RPM, 10 concurrent WebSockets, exclusive Solana Wallet & Onchain endpoints) through Dec 31, 2026

## 1. Problem Statement & Market Evidence

Solana copy-trading and social-trading leaderboards are systematically distorted by manufactured profits:

* **74% of Headline "Top Trader" Profit Is Staged:** Bitquery's October 22, 2026 forensic study of Pump.fun's biggest wallet winners proved that **only 26% of headline profits came from real open-market trading**—roughly \$384M of \$752M in paper profits came from off-market token transfers, liquidity pool manipulation, or wash trading ([Bitquery, Oct 22, 2026](https://bitquery.io/investigations/who-got-rich-on-pumpfun); [Binance Square, Oct 25, 2026](https://www.binance.com/en/square/post/381166509177945)).
* **Transfer-Seeded Traps for Copy-Traders:** 22% of wash-loop wallets also signed direct token hand-offs specifically to inflate PnL, hide "dev sold" warnings, and bait copy-traders and paying followers ([Bitquery, Oct 22, 2026](https://bitquery.io/investigations/who-got-rich-on-pumpfun)).
* **Social Copy-Trading Amplifies the Blast Radius:** Social trading apps like **[fomo.family](https://fomo.family/)** (2.5M traders, \$4.78M 30-day revenue on [DefiLlama](https://defillama.com/revenue/chain/solana)) turn anonymous Solana wallets into ranked public "stars" that retail users copy with one tap—making fake PnL and 2-second sniper wallets an immediate retail loss vector.
* **Why Now (Dec 1, 2026 Unlock):** Until December 1, 2026, CoinGecko's wallet endpoints lacked Solana `balances` and `transfers` alongside `pnl` and `trades`. All four Solana wallet endpoints plus `is_anomalous` trade flags now live in a single API ([CoinGecko API Changelog](https://docs.coingecko.com/changelog)), enabling deterministic, real-time PnL provenance auditing for the first time.

## 2. Competitive Landscape & Whitespace

| Competitor / Precedent | What It Does Today | Voucha's Differentiation |
|---|---|---|
| **GMGN.ai (`gmgn-wallet-analysis`)** ([Skill Docs, Nov 5, 2026](https://deska.dev/skills/gmgnai/gmgn-skills/gmgn-wallet-analysis)) | Closest precedent: read-only 4-gate agent skill checking `wash_trader`, `bundler`, `insider`, `conviction_share`, and copy-window latency via `gmgn-cli`. | Locked to GMGN's tight rate-limited CLI (300-row cap, no batching); does **not** reconcile SPL `transfers` against DEX `trades` to isolate transfer-seeded supply; issues no onchain attestation and no x402 execution gate. |
| **Kolscan & `kol-quest`** ([GitHub, Nov 12, 2026](https://github.com/nirholas/kol-quest)) | Aggregates Kolscan + GMGN KOL leaderboards with an MCP server and community wallet vouching. | Ranks wallets by raw headline PnL and manual vouches rather than deterministic transfer-provenance accounting. |
| **Cielo, Axiom, BullX, Photon, Trojan** ([Gate Learn, Nov 2026](https://www.gate.com/learn/articles/top-10-meme-trading-bots/5195)) | Real-time wallet alerts, PnL profiles, and high-speed copy-trade execution. | Optimized for execution speed; none filter out transfer-seeded supply or anomalous wash swaps before mirroring. |
| **Bubblemaps & RugCheck** ([RugCheck Review](https://staging.cryptouniversity.network/reviews/rugcheck-explained-how-to-spot-scam-tokens-on-solana-in-2-minutes)) | Token-centric holder cluster visualization and contract authority audits. | Analyze *tokens*, not a *wallet's* cross-token realized PnL provenance; RugCheck explicitly cannot detect wash trading. |
| **Past Hackathon Winners** (*Parasocial* [GitHub](https://github.com/frederik-maker/parasocial-bot); *Sentry402* [GitHub](https://github.com/vallhalorz/sentry402)) | Telegram wallet-mirroring bot and x402 wallet-risk scorer. | Neither reconciles Solana `transfers` vs. `trades` + `is_anomalous` flags nor enforces a combined provenance + copy-window gate. |

## 3. Supported CoinGecko-Indexed Solana Launchpad Scope (18 DEX IDs)

Voucha scopes strictly to **CoinGecko's natively indexed Solana launchpads** (verified live from `/onchain/networks/solana/dexes`) and intentionally excludes unindexed curves (such as `FomoPad` / `FOMO.fund`) from launchpad-level indexing:

| Tier | Indexed Launchpads (`dex_id`) |
|---|---|
| **Tier-1 Meme Launchpads (10 IDs)** | **Pump.fun** (`pump-fun`) + **PumpSwap** (`pumpswap`), **letsbonk.fun** (`letsbonk-fun`), **Raydium LaunchLab** (`raydium-launchlab`), **Meteora DBC** (`meteora-dbc`, powering Believe/LaunchCoin & DBC launches), **Boop.fun** (`boop-fun`), **Bags.fm** (`bags-fm`), **Moonshot** (`moonshot`), **Moonit** (`moonit`), **Heaven** (`heaven`) |
| **Creator, Agent & Niche Launchpads (8 IDs)** | **Daos.fun** (`daos-fun`), **Virtuals Solana** (`virtuals-solana`), **Clanker Solana** (`clanker-solana`), **StonkFun** (`stonkfun`), **Meme.fun** (`memefun`), **Wavebreak** (`wavebreak`), **Token Mill** (`token-mill`), **Printr V2** (`printr-v2`), **EasyA Kickstart** (`easya-kickstart`), **Zora** (`zora`) |

**`fomo.family` Distribution Compatibility:** Because [fomo.family](https://fomo.family/) routes swaps through standard indexed Solana DEX pools (Raydium, Meteora, PumpSwap, Pump.fun), auditing any `fomo.family` leaderboard trader's Solana wallet works natively on CoinGecko's wallet endpoints without custom launchpad indexing.

## 4. System Architecture

```mermaid
flowchart LR
    IN["Wallet Address Input (Web UI / fomo.family & X Blink / MCP Client)"] --> PAY{"Solana x402 Gate ($0.01 USDC Deep Audit)"}
    PAY -->|"Paid / Free Tier"| AGENT["Voucha Forensic Agent (CoinGecko MCP + Deterministic Verifier)"]
    AGENT --> W1["CG Solana Wallet Balances & PnL"]
    AGENT --> W2["CG Solana Wallet Transfers (SPL Cursor-Paginated)"]
    AGENT --> W3["CG Solana Wallet Trades (include_anomalous=true)"]
    AGENT --> W4["CG Token Info (developer_address, launchpad_details across 18 DEX IDs)"]
    AGENT --> RPC["Lightweight Solana RPC Fallback (Native SOL Gas-Funding & Curve PDA Check)"]
    W1 & W2 & W3 & W4 & RPC --> RECON["Dual-Gate Engine: Organic PnL Ratio + Copy-Window Latency"]
    RECON --> ATT["Solana Memo / Attestation Receipt (Hash-Anchored)"]
    RECON --> GATE["Copy-Trade Allow/Block Output (JSON + Shareable Blink Card)"]
```

## 5. CoinGecko API, Solana Primitives & Technical Mitigations

### CoinGecko Endpoints (All 4 Solana Wallet Endpoints Live as of Dec 1, 2026)

1. **Headline Holdings & PnL:** `GET /onchain/wallets/{address}/balances` and `GET /onchain/wallets/{address}/pnl` (realized & unrealized PnL broken down by token).
2. **SPL Transfer Provenance (New Dec 1, 2026):** `GET /onchain/networks/solana/wallets/{address}/transfers` (cursor-paginated SPL token transfers to detect off-market supply received without DEX purchases).
3. **Trade, Wash-Loop & Timing Inspection:** `GET /onchain/networks/solana/wallets/{address}/trades?include_anomalous=true` (leverages CoinGecko's Oct 20, 2026 `is_anomalous` flag for rounding errors, zero-value swaps, irregular price impact, and irregular total USD, plus trade timestamps for copy-window calculation).
4. **Launchpad & Creator Attribution:** `GET /onchain/networks/solana/tokens/{address}/info` (`developer_address`, `developer_holding_percentage`, `launchpad_details` graduation status across indexed launchpads) and `Top Token Traders` (`token_balance_desc`).
5. **Agentic Runtime:** Built with the [CoinGecko MCP Server & Agent Skill](https://docs.coingecko.com/docs/ai-agents-llm-apps) so every forensic finding cites its exact CoinGecko response payload (zero hallucinated figures).

### Built-In Technical Mitigations

* **Pre-Graduation Curve PDA Exclusion:** If a token was bought on an unindexed bonding curve and sold after graduating onto Raydium/Meteora/PumpSwap, `transfers` shows an inbound SPL transfer from a program PDA rather than a peer wallet. Voucha verifies whether inbound transfer senders are program PDAs (excluding verified bonding-curve program vaults from `TRANSFER_SEEDED_SUPPLY`) to prevent false positives.
* **Native SOL Funding-Cluster Fallback:** CoinGecko's [`Token Transfers by Wallet Address`](https://docs.coingecko.com/reference/wallet-token-transfers) covers all SPL tokens on Solana but does not yet support native SOL transfers. Voucha runs one lightweight Solana RPC call (`getSignaturesForAddress` on the wallet's oldest funding transaction) to flag shared SOL gas-funding rings (e.g., fresh sniper wallets funded from one parent wallet).

### Analyst Plan Credit Budget

* **Per-Wallet Deep Audit Cost:** ~6–10 CoinGecko REST calls (`1` balances + `1` pnl + `1–2` paginated transfers + `1–2` paginated trades + `2–4` top-winning-token info calls).
* **Throughput:** Supports ~50,000–80,000 full wallet audits within the complimentary 500,000-call Analyst quota (500 RPM), with 5-minute Redis caching for repeated Blink lookups of viral wallets.

### Solana Onchain Integration

* **Verifiable Onchain Attestations:** Writes a compact SHA-256 verdict hash (`wallet`, `organic_pnl_ratio`, `median_copy_window_sec`, `verdict`, `audit_timestamp`, `evidence_merkle_root`) via a Solana Memo transaction so any copy-trade bot or leaderboard can independently verify the audit.
* **Solana x402 Pay-Per-Audit:** Autonomous copy-trade bots call Voucha's MCP/REST endpoint and pay \$0.01 USDC on Solana per deep audit via x402.
* **Shareable Verification Blinks:** Generates a Solana Action/Blink card for X, Telegram, and `fomo.family` Clans (*"Voucha-check this trader before copying"*).

## 6. Core Dual-Gate Reconciliation Algorithm

For each profitable token $i$ in the wallet's `pnl` breakdown, Voucha runs **Gate 1 (PnL Provenance)** and **Gate 2 (Copyability)**:

1. **Unfunded-Sale Detection (Transfer-Seeded PnL):**

   $$Q_{\text{unfunded}, i} = \max\left(0,\; Q_{\text{sold on DEX}, i} - Q_{\text{bought on DEX}, i}\right)$$

   If $Q_{\text{unfunded}, i} > 0$, Voucha inspects `transfers` for inbound SPL transfers of token $i$ (excluding verified bonding-curve PDAs). Profit attributable to $Q_{\text{unfunded}, i}$ is classified as **Transfer-Seeded PnL** and flagged `DEV_HANDOFF` if the sender matches `developer_address`.

2. **Anomalous / Wash-Trade Deduction:**
   Any swap in `trades` where `is_anomalous == true` OR where matching buy/sell legs execute within 3 blocks with near-identical size is deducted as **Anomalous/Wash PnL**.

3. **Organic Realized Profit Ratio (`ORPR`):**

   $$\text{ORPR} = \frac{\sum_i \text{Realized PnL}_{\text{organic}, i}}{\max\left(1,\; \sum_i \text{Realized PnL}_{\text{headline}, i}\right)}$$

4. **Copy-Window Latency Gate (`CW`):**
   Computes the median time elapsed (in seconds) between the wallet's first buy and first sell per token across its last 20 profitable positions. If $\text{CW}_{\text{median}} < 3 \times \text{User Copy Latency}$ (default: `< 15s`), the wallet is flagged `UNCOPYABLE_SNIPER` even when organic PnL is real.

5. **Deterministic Verdict Tiers:**
   * `VERIFIED_COPYABLE`: $\text{ORPR} \ge 0.80$, zero `DEV_HANDOFF` flags, `< 5%` anomalous volume, and $\text{CW}_{\text{median}} \ge 15\text{s}$.
   * `ORGANIC_BUT_UNCOPYABLE`: $\text{ORPR} \ge 0.80$, but $\text{CW}_{\text{median}} < 15\text{s}$ (sniper/MEV bot).
   * `MIXED_PROVENANCE`: $0.40 \le \text{ORPR} < 0.80$.
   * `STAGED_PNL_REFUSE`: $\text{ORPR} < 0.40$ OR confirmed `DEV_HANDOFF` / anomalous wash loop.

```json
{
  "agent": "voucha-v1",
  "wallet_address": "DEhkPX...6QKJ",
  "network": "solana",
  "launchpads_detected": ["pump-fun", "letsbonk-fun", "meteora-dbc"],
  "headline_realized_pnl_usd": 1120450.00,
  "organic_realized_pnl_usd": 4320.15,
  "organic_profit_ratio": 0.0039,
  "median_copy_window_sec": 4.2,
  "verdict": "STAGED_PNL_REFUSE",
  "flags": [
    {
      "code": "TRANSFER_SEEDED_SUPPLY",
      "token_mint": "So111...",
      "launchpad": "pump-fun",
      "unfunded_sell_pct": 94.2,
      "inbound_transfer_sender": "4t7dHZ...5BHdu",
      "matches_developer_address": true
    },
    {
      "code": "ANOMALOUS_TRADES_DETECTED",
      "anomalous_trade_count": 14,
      "anomalous_volume_usd": 418900.00
    },
    {
      "code": "UNCOPYABLE_SNIPER",
      "median_copy_window_sec": 4.2,
      "required_min_sec": 15.0
    }
  ],
  "evidence_merkle_root": "0x9f2c...",
  "solana_attestation_sig": "3mQp..."
}
```

## 7. User Experience & 3-Minute Demo Storyboard

1. **0:00–0:30 (The Hook):** Cite the 26% real-profit finding on Pump.fun and pull up a flashy "+\$1.1M PnL" Solana wallet spanning Pump.fun, letsbonk.fun, and Meteora DBC.
2. **0:30–1:25 (The Magic Moment):** Paste the wallet into Voucha's agent UI (or invoke via MCP). Watch Voucha call CoinGecko's Solana `pnl`, `balances`, `transfers`, and `trades?include_anomalous=true` live, trace the inbound transfer from `developer_address` + anomalous wash swaps + 4.2s copy window, and collapse "Headline PnL: \$1.12M" down to **"Voucha Verified Organic PnL: \$4.3K (0.4%) — STAGED_PNL_REFUSE."**
3. **1:25–2:20 (Solana Action & Copy-Trade Gate):** Click **"Anchor Verdict Onchain"** (Solana Memo attestation), then show a live copy-trade bot calling Voucha via MCP + Solana x402—automatically **blocking** the staged wallet and an `ORGANIC_BUT_UNCOPYABLE` 3-second sniper while **allowing** a `VERIFIED_COPYABLE` organic trader.
4. **2:20–3:00 (Viral Blink & B2B Scale):** Preview the shareable X / Telegram / `fomo.family` Clan Blink card and the B2B API for Solana trading terminals and KOL leaderboards.

## 8. 14-Day Build Plan (Dec 1–15, 2026)

* **Days 1–3 (Forensic Pipeline):** Build the deterministic TypeScript/Python reconciler connecting CoinGecko's 4 Solana wallet endpoints (`balances`, `transfers`, `pnl`, `trades?include_anomalous=true`), `developer_address` + `launchpad_details` across all 18 indexed Solana launchpads, and the lightweight Solana RPC fallback for native SOL funding + PDA checks.
* **Days 4–6 (Dual-Gate Engine, Agent & MCP Server):** Implement the `ORPR` + `Copy-Window` gates and wrap them in a grounded AI agent (using CoinGecko MCP) outputting evidence-cited reports + machine-readable JSON verdicts.
* **Days 7–10 (Solana Integration & Web UI):** Build the Voucha wallet-audit web app, Solana Memo attestation signer, Solana Actions/Blinks shareable card (`/api/actions/voucha/[wallet]`), and x402 payment middleware.
* **Days 11–12 (Reference Copy-Trade Gate Bot):** Ship a lightweight reference copy-trade filter bot consuming Voucha over MCP/x402 to demonstrate end-to-end autonomous agent gating.
* **Days 13–14 (Testing, Attribution & Submission):** Validate against 10 real Solana wallets across Pump.fun, letsbonk.fun, Meteora DBC, and Bags.fm (mix of organic traders, snipers, and transfer-seeded whales), finalize README (`How CoinGecko API is used`, `How Solana is used`, `.env.example`, 2–4 screenshots/GIFs, CoinGecko attribution), and record the 3-minute demo video.

## 9. Startup Go-To-Market, Monetization & Open Questions

* **Monetization:** Free single-wallet summary; **Copy-Trader Pro (\$29/mo)** for continuous watchlist monitoring & Telegram/bot alerts; **x402 Agent API (\$0.01 USDC/audit)** for autonomous copy-trade bots; **B2B "Voucha Verified" Leaderboard API (\$500–\$2,500/mo)** for Solana social-trading apps (`fomo.family`), trading terminals (Axiom, Photon, BullX, Trojan), and KOL-ranking sites.
* **Distribution Wedge:** Launch `@VouchaBot` on X—any trader replies to a viral PnL screenshot or `fomo.family` star profile with a wallet address and gets an instant Voucha Blink card showing Organic vs. Staged profit and copy-window latency.
* **Open Questions:** (1) How should Voucha distinguish legitimate cold-to-hot self-transfers from insider hand-offs without falsely penalizing real traders—via shared SOL funding-source heuristics or optional wallet-cluster verification? (2) What pagination depth cap on `transfers` and `trades` keeps deep-audit latency under 5 seconds for ultra-high-frequency wallets (>10,000 txs)?
