# Medalist.build Winners Research — Voucha Track & Feature Strategy

**Source:** `https://medalist.build` (`29,932` projects across `166` ETHGlobal & Devfolio hackathons, `11,647` winning projects, `521` sponsors — scraped Dec 8, 2026)  
**Purpose:** Compare what actually wins top prizes (`$5,000–$15,000`) vs. small pool prizes (`$100–$1,250`) across AI Agents, x402, MCP, Copy Trading, Telegram Bots, and Market-Data API sponsors, then map the exact gaps against Voucha before locking our final build scope for **Long Tail: a CoinGecko API Hackathon on Solana** (deadline Dec 15, 2026).

---

## 1. High-Signal Winners Extracted from Medalist.build

### A. AI Agents, Firewalls & Autonomous Monitoring (`$10,000–$15,000` Tier)
| Project | Prize / Sponsor | What It Actually Does | Why It Won Big |
|---|---|---|---|
| **Flowsistant** (`/projects/devfolio/flowsistant-007a`) | `$15,000` · Flow Foundation | AI-powered assistant API for wallet developers ("Better UX, safer transactions out of the box"). | Positioned as **protective infrastructure + agent API**, not just a static web form. |
| **Optos-Price-Alerts** (`/projects/devfolio/optospricealerts-5984`) | `$14,000` · QuickNode | Continuous multi-chain token alert monitor delivering live actionable alerts directly to **Telegram**. | **Always-on monitoring + push delivery into Telegram** where traders actually live. |
| **DeFi-Consultant** (`/projects/devfolio/deficonsultant-3c89`) | `$10,500` · ElizaOS (Chainlink Chromion 2025) | *"Not a trading bot but your Portfolio manager."* Conversational agent that reasons over portfolio risk and recommends/executes adjustments. | **Decision-maker framing** (advisory + policy + execution) instead of a raw analytics table. |
| **TxSentinel** (`/projects/devfolio/txsentinel-56ee`) | `$10,000` · QuickNode | *"Decentralized firewall for blockchain transactions, leveraging a network of agents to detect risks and reward them for protecting users from fraud."* | **Pre-execution firewall framing** — directly analogous to Voucha's Copy-Trade Gate! |
| **ClawStreet** (`/projects/devfolio/clawstreet-eb10`) | `$10,000` · Hedera (ETHDenver 2026) | Autonomous agent marketplace (OpenClaw). | Native agent-to-agent discovery & autonomous orchestration. |
| **TokenGPT** (`/projects/devfolio/tokengpt-2e6f`) | `$9,588` · **CoinPaprika** (direct market-data API analog to CoinGecko) | *"AI-Powered Token Simulations for Smarter Crypto Moves."* | Used a market-data API for **forward-looking simulations & what-if decisions**, not just backward-looking charts. |
| **FridonAI** (`/projects/devfolio/fridonai-6452`) | Top **CoinPaprika** winner | Autonomous AI analytics & DeFi action agent built on CoinPaprika market data. | Combined live market-data analytics with an **interactive agent chat + execution loop**. |

### B. x402 & MCP Winners (`$1,250–$10,000` Tier)
| Project | Prize / Sponsor | What It Actually Does | Key Lesson |
|---|---|---|---|
| **HTTPayer** (`/projects/devfolio/httpayer-2357`) | `$10,000` · Chainlink Chromion 2025 | Automated x402 payment server for agent-to-agent requests. | Real automated x402 payment settlement wins top-tier prizes. |
| **BMCP** (`/projects/ethglobal/bmcp-pfm11`) | `$7,500` · ETHGlobal Buenos Aires 2025 | Multi-tool Web3 MCP execution layer. | MCP paired with real onchain action beats read-only MCP wrappers. |
| **Etherius** (`/projects/ethglobal/etherius-hk782`) | `$5,000` · ASI Alliance | AI agent querying marketplace data and autonomously buying via **x402**. | **Query data → decide → pay via x402 → execute** closed loop. |
| **OkayOkayOkay** (`/projects/ethglobal/okayokayokay-043ic`) | `$5,000` · Coinbase CDP | Dispute resolution & recourse for x402 payments. | Verifiable receipts + accountability around x402. |
| **x402-flash** (`/projects/ethglobal/x402-flash-yj9wd`) | `$5,000` · ETHGlobal NY 2025 | Fast x402 micropayments. | Live low-latency micropayment UX. |
| **AgentActs.eth** (`/projects/ethglobal/agentacts-eth-89iga`) | `$4,000` · 1inch (Taipei 2025) | Multi-MCP workflow automation + 1inch Fusion+ swap execution. | **MCP + DEX swap execution** in one visible workflow. |
| **NanoCrawl** (`/projects/ethglobal/nanocrawl-egxyi`) | `$2,500` · Arc | MCP server for AI agents to pay-per-page via USDC nanopayments. | Clean pay-per-call agent utility (just like Voucha's `$0.01 USDC` gate). |
| **NewsQuantar** (`/projects/ethglobal/newsquantar-i7c1b`) | `$2,000` · 1inch | News-driven trading agent powered by MCP + DEX APIs. | Live signal ingestion → agent decision → DEX quote/execution. |
| **Wallet Whisperer** (`/projects/ethglobal/wallet-whisperer-dv7jd`) | `$1,250` · Blockscout | AI chat analyzing addresses & txs via Blockscout MCP. | **Critical benchmark:** Read-only wallet-analysis chat alone capped at `$1,250`. |

### C. Copy-Trading & Analytics Winners (`$1,250–$5,000` Tier)
| Project | Prize / Sponsor | What It Actually Does | Key Lesson |
|---|---|---|---|
| **WalletMetrics** (`/projects/devfolio/walletmetrics-google-analytics-for-dapps-7987`) | `$5,000` | Code-free onchain user analytics dashboard. | Pure dashboards cap lower unless paired with live distribution or action. |
| **Habeas Data** (`/projects/ethglobal/habeas-data-vgmcd`) | `$3,000` · Octav (Buenos Aires 2025) | Public portfolio analytics + embeddable widgets with x402 payments. | Data + x402 monetization + shareable widgets. |
| **Arcane - Tachyon** (`/projects/ethglobal/arcane-tachyon-2jkhj`) | `$2,500` · Espresso | Copy-trading vaults with top trader signals. | Non-custodial copy-trading safety resonates strongly. |
| **vouch** (`/projects/ethglobal/vouch-30fos`) | `$1,250` · Privy (NY 2026) | Autonomous copy-trading agent gated by World ID human proof. | **Gated copy-trading** is a proven winning hook; Voucha's CoinGecko provenance + copy-window gate is much deeper than Sybil-only gating. |
| **Segugio** (`/projects/ethglobal/segugio-zu2tw`) | ETHGlobal winner | *"Deploy copy-trading bots directly from a chat bot using human-readable rules."* | **Chat-configured copy-trade policy rules** make an agent feel unmistakably agentic! |

---

## 2. Five Winning Patterns Across Medalist (Why `$10K` Winners Beat `$1K` Winners)

1. **Read-Only Analysis Caps at `$500–$1,250`; Closed-Loop Action Wins `$5,000–$15,000`.**
   - *Wallet Whisperer* (read-only MCP wallet analyzer) won `$1,250`.
   - *TxSentinel* (`$10K`), *DeFi-Consultant* (`$10.5K`), *Optos-Price-Alerts* (`$14K`), *Etherius* (`$5K`), and *AgentActs.eth* (`$4K`) all **monitor continuously, make a policy-backed decision, and trigger a real downstream action** (firewall block, Telegram push alert, x402 payment, or DEX swap route).
2. **Visible Agent Reasoning & Policy Rules > Static Lookup Forms.**
   - Winners in AI Agents show the agent **thinking, calling tools, enforcing user-defined guardrails, and acting** in a single unified console (not hidden behind a "Copy-Trade Bot" 4th sidebar tab).
3. **Proactive Monitoring + Telegram Push Alerts Multiply Perceived Autonomy.**
   - *Optos-Price-Alerts* (`$14,000`) won strictly on proactive monitoring + Telegram delivery. Right now Voucha's `@thevouchabot` is **reactive** (waits for you to tag/paste a wallet); making it **proactively watch wallets and alert you in Telegram when a Safe-to-Copy trader flips to Mixed/Staged or starts wash-trading** turns it into a true 24/7 autonomous guardian!
4. **Forward-Looking Simulation / "What-If" Decisions Beat Backward-Looking Tables.**
   - *TokenGPT* (`$9,588` from CoinPaprika — the closest analog to CoinGecko!) won by letting users simulate *"What happens if I copy this trader with X SOL at Y latency?"* rather than just printing past PnL.
5. **Real Mainnet x402 + MCP Is Still Rare and High-Signal.**
   - *HTTPayer* (`$10K`), *Etherius* (`$5K`), *NanoCrawl* (`$2.5K`), and *BMCP* (`$7.5K`) show judges reward real agent-to-agent payment rails—and Voucha ALREADY has a **confirmed Solana Mainnet `$0.01 USDC` x402 settlement** (`jPYyqij...`) + live Jupiter bounded quote!

---

## 3. Side-by-Side Gap Analysis: Voucha Today vs. `$10K`-Tier AI Agent Winners

| Capability | What Voucha Already Has (Live on Mainnet/Prod) | What's Missing to Feel Unmistakably Like a Top AI Agent |
|---|---|---|
| **Core Data Intelligence** | Deterministic Dual-Gate engine across all 4 CoinGecko Solana wallet endpoints + 18 launchpads + neutral `INSUFFICIENT_ACTIVITY` tier + SHA-256 Merkle proofs. | **Grounded AI Reasoning Memo & Live Tool-Call Trace** visible in the UI (showing the agent calling CoinGecko endpoints step-by-step and explaining its decision in plain language with zero hallucinated numbers). |
| **Front Door / First Impression** | Opens on a static lookup form (`Check a Wallet`), followed by `Leaderboard` and `Proofs & Blinks`. | **Agent-First Home (`/app`):** Natural-language + wallet/screenshot **Voucha Agent Console** with live step-by-step reasoning trace, copy-simulation ("If I mirror with 0.05 SOL at 5s speed..."), and one-click policy action (`ALLOW → Jupiter Quote` / `BLOCK → Refusal Receipt`). |
| **Proactive Monitoring (24/7 Autonomy)** | 6-hour leaderboard refresher script (`refresh-leaderboard.mjs`). | **Autonomous Watchlist Guardian:** Let users `/watch <wallet>` in `@thevouchabot` (or in the web Agent Console) so Voucha periodically re-audits watched traders and **pushes a Telegram alert** if a Safe-to-Copy trader degrades (e.g., dev handoff, wash loop, or sniper shift). |
| **Execution & Payments** | Live Mainnet `$0.01 USDC` x402 payment (`jPYyqij...`), `@voucha/mcp` (4 tools), `apps/copy-gate-bot` + live Jupiter bounded quotes. | **Surface this inside the UI!** Show the real Mainnet x402 receipt, live Jupiter bounded quote preview inside the Agent Console, and a "Simulate Agent Policy" flow right next to the verdict. |
| **External Distribution** | Live Telegram `@thevouchabot` (DMs, group replies, inline queries) + Solana Actions/Blinks v2.2.1. | Add `/watch <wallet>` & `/unwatch <wallet>` to `@thevouchabot` + natural-language questions in Telegram DMs (e.g., *"is ASVzak... safe to copy with 0.05 SOL?"*). |

---

## 4. Recommended Dimensions to Explore Once Combined With User's Census

1. **UI Reframe (Highest ROI, ~1 day):** Promote `Voucha Agent` to Tab 1 with a live step-by-step tool-call trace, grounded Gemini/Gemma analyst decision summary, and inline bounded Jupiter quote / refusal receipt.
2. **Proactive Autonomy (~half day):** Add `/watch <wallet>` proactive Telegram alerts (reusing our existing 6h timer / lightweight watcher) so Voucha literally *monitors, decides, and alerts* 24/7.
3. **What-If Copy Simulator (~half day):** Inspired by CoinPaprika winner *TokenGPT* (`$9.5K`) — show *"If your bot mirrored this wallet with X SOL at Ys latency..."* right inside the Agent Console.

*(Ready to merge with your wider census before locking the final build plan.)*


---

# Part 2: 2026 Hackathons Census Synthesis (`2026_Hackathons_Census_2026_10_29.zip`)

**Corpus Assimilated (Batches 1–2):** `144` structured event records (`391+` rewarded submissions across `73`+ competition units, including `25` Superteam Earn competitions, Colosseum AI Agent Hackathon, Stocklana, Solana Mobile CLOCK IN, Binance Agent OS, FIND EVIL!, Kite AI, Casper Agentic Buildathon, KeeperHub, Sui × OpenClaw, ETHOnline The Graph, and X-Agent MCP).

## 5. Exact 2026 Solana, Superteam & AI Agent Winners Most Relevant to Voucha

| Winner & Event | Award | Core Winning Mechanism | Direct Signal for Voucha |
|---|---|---|---|
| **cresco** (Stocklana Main Track, Oct 2026) | 3rd Place (`$100K` pool) | Guardian-defined, versioned mandates with **explainable allow/refuse decisions**, replay protection, and live market checks on Solana. | Mirrors Voucha's Copy-Trade Gate — judges loved **explainable allow/refuse mandates + replay protection**. |
| **xorr-finance** (Stocklana Main Track, Oct 2026) | 3rd Place (`$100K` pool) | Non-custodial AI agents trading under **capped SPL delegations**, per-agent rules, and one-tap revoke. | Validates Voucha's bounded `0.05 SOL` / `150 bps` copy-trade policy caps. |
| **portfolio-weight-agent** (Binance Agent OS, Oct 2026) | 1st Place (`$60K` pool) | **Deterministic math engine** produces candidate plan → **schema-validated AI explains & selects** → human approves execution. | Exact architecture Voucha should surface on `/app` (deterministic CoinGecko math + grounded AI decision memo). |
| **binance-agentguard** (Binance Agent OS, Oct 2026) | 3rd Place (`$60K` pool) | Policy gate authorizes constrained actions → gateway executes → independent verification generates **hashed receipts (`VERIFIED`/`BLOCKED`/`FROZEN`)**. | Almost 1-to-1 with Voucha's `VERIFIED_COPYABLE`/`STAGED_PNL_REFUSE` + SHA-256 Merkle + Solana Memo receipts! |
| **Mulder** (FIND EVIL! 2026, Aug 2026) | 1st Place (`$10,000` cash) | **Staged investigative agent** linking every finding to **typed tool evidence** and explaining its reasoning. Criteria: *"Autonomous execution breaks ties."* | Adding a visible **live step-by-step tool-call trace** on `/app` directly proves investigative agent autonomy. |
| **gate402** (Hackanation 2026, Jun 2026) | 1st Place (`$2,000`, Solana + x402) | Adds **x402 paywalls to APIs & MCP calls**, verifies **USDC settlement on Solana**, exposes spend limits to agent clients. | Voucha ALREADY proved this on **Solana Mainnet** (`jPYyqij...`) — must be front-and-center in UI & demo! |
| **Zerion CLI Telegram Agent** (Superteam Earn, May 2026) | 2nd Place (`$5K` pool) | **Telegram interface for tracking wallets and proposing bounded mirrored trades.** | Validates `@thevouchabot` + adding `/watch <wallet>` proactive Telegram alerts! |
| **kollateral** (ETHGlobal Lisbon 2026, Jul 2026) | 3rd Place (`$15K` pool) | **Auditable scoring of influencer trading calls.** | Direct validation of Voucha's PnL screenshot verifier + KOL debunking leaderboard. |
| **Superteam GoldRush Track** (Covalent Data API, May 2026) | 1st (`$1.5K`) / 3rd (`$500`) | 1st: Natural-language trading interface on GoldRush data; 3rd: Wallet-risk analysis & protective boundary for agent transactions. | **Natural-language agent interface + protective boundary** outperformed raw data dashboards on Superteam Earn! |

## 6. Key Quantitative Finding from `Winner_Strategy_Analysis_2026_10_18.md`
- **`92.7%` of scope-coded winners (`305` vs `24` suites) deliver ONE coherent vertical workflow**, not a multi-product suite.
- Do **NOT** turn Voucha into 5 unrelated tools. Frame every single module (Agent Console, Copy-Trade Gate, Monitored Watchlist, Onchain Proofs, Telegram `@thevouchabot`, MCP + Mainnet x402) as stages of **ONE autonomous loop**: *Research → Monitor → Decide → Act (Allow/Block + Pay + Attest)*.

## 7. Final Recommended Feature & Repositioning Plan (For `AI Agents with CoinGecko Data`, 7 Days Left)

1. **Upgrade 1 — Promote `Voucha Agent` to Tab 1 (`/app`) with Live Tool Trace + Grounded AI Decision Memo (~1 day):**
   - Natural-language / wallet / screenshot agent input (*"Should my copy-bot follow `ASVzak...` with 0.05 SOL?"*).
   - Visible **5-step live tool-call trace** (`CoinGecko Balances & PnL` → `SPL Transfer Provenance` → `Anomalous & Wash-Loop Check` → `Copy-Window Latency Gate` → `Policy Decision & Jupiter Quote`).
   - Short, grounded **AI Analyst Decision Memo** (Gemini/Gemma fed strictly with Voucha's deterministic output + SHA-256 citation hashes — zero hallucinated numbers).
   - Inline **Action Panel**: if `ALLOW`, live bounded Jupiter quote preview + 1-click **Anchor Proof Onchain**; if `BLOCK`, verifiable refusal receipt (`0 SOL` risked).
2. **Upgrade 2 — Proactive 24/7 Watchlist Guardian in `@thevouchabot` (`/watch` & `/unwatch`, ~half day):**
   - Users add wallets to watch via Telegram `/watch <wallet>` (persisted alongside `data/leaderboard.json`).
   - Existing 6-hour timer re-audits watched wallets and **proactively pushes a Telegram alert** whenever a `Safe to Copy` trader flips to `Mixed` or `Staged` (dev handoff, wash loop, or sniper shift).
3. **Upgrade 3 — Sidebar Reorder & Mainnet x402 Proof Showcase (~2 hours):**
   - Reorder sidebar to tell the agent story from top to bottom: `Voucha Agent` → `Copy-Trade Gate` (featuring the live Mainnet `\$0.01 USDC` x402 Explorer proof + bounded Jupiter quote) → `Monitored Wallets` (100+ live-audited traders) → `Onchain Proofs` → `MCP & x402 API`.
   - Ensure exact CoinGecko attribution (`Data by CoinGecko API`) is visible on every screen.
