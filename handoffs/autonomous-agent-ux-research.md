# Autonomous Agent Onboarding, Permissions & Wallet Architecture Research

**Date:** December 8, 2026  
**Project:** Voucha (`AI Agents with CoinGecko Data` — Long Tail: a CoinGecko API Hackathon on Solana, deadline Dec 15, 2026)  
**Goal:** Research how top hackathon winners (`medalist.build` + 2026 Hackathons Census) and 2026 agent-wallet providers execute autonomous **Research → Monitor → Decide → Act** flows so a non-technical user ("normie") can configure Voucha with real, revocable permissions in **under 2 minutes**—with zero CLI commands.

---

## 1. Observations from Medalist.build & the 2026 Winners Corpus

Reviewing our `medalist.build` archive (`29,932` projects, `11,647` winners) and the 2026 Hackathons Census (`144` events, `391+` rewarded submissions) reveals a sharp gap between `$1K` prototypes and `$10K+` winners when many teams build AI agents on the same data API:

### A. Benchmark Winners & Why They Won Big

| Project | Event / Prize | Core Pattern | Lesson for Voucha |
|---|---|---|---|
| **Flowsistant** | Devfolio / `$15,000` (Flow) | Protective wallet-assistant layer ("safer transactions out of the box"). | Judges reward **protective guardrails + frictionless UX** over raw analytics. |
| **Optos-Price-Alerts** | Devfolio / `$14,000` (QuickNode) | Always-on monitoring with instant actionable **Telegram** alerts. | Proactive 24/7 monitoring delivered where traders live multiplies perceived autonomy. |
| **DeFi-Consultant** | Chainlink Chromion / `$10,500` | *"Not a trading bot, your portfolio manager"* — policy-backed advice + execution. | Frame settings as **delegated risk mandates**, not developer config flags. |
| **TxSentinel** | Devfolio / `$10,000` (QuickNode) | Pre-execution transaction firewall that blocks fraud automatically. | Directly validates Voucha's **Copy-Trade Gate** blocking staged PnL before funds move. |
| **cresco** | Stocklana Oct 2026 / 3rd (`$100K` pool) | Guardian-defined, versioned mandates on Solana with **explainable allow/refuse decisions** & replay protection. | Judges explicitly rewarded **versioned user mandates + explainable allow/refuse logs**. |
| **xorr-finance** | Stocklana Oct 2026 / 3rd (`$100K` pool) | Non-custodial Solana AI agents trading under **capped delegations**, per-agent rules, and **1-tap revoke**. | Exact blueprint for Voucha's Settings & Permissions page. |
| **binance-agentguard** | Binance Agent OS Oct 2026 / 3rd (`$60K` pool) | Policy gate authorizes constrained actions → gateway executes → hashed receipts (`VERIFIED` / `BLOCKED` / `FROZEN`). | Mirrors Voucha's `Safe to Copy` / `Blocked` / `Auto-Revoked` + SHA-256 + Solana Memo receipts. |
| **Mulder** | FIND EVIL! Aug 2026 / 1st (`$10,000`) | Staged investigative agent with **typed tool evidence** and visible reasoning steps. | Confirms our `AgentActivity` trace is high-signal; autonomous execution is the tie-breaker. |
| **vouch** | ETHGlobal NY 2026 / Privy Winner | Autonomous copy-trading agent with gated eligibility on Privy embedded wallets. | Proves **embedded wallet + gated copy-trading** resonates directly with judges. |
| **Segugio** | ETHGlobal Winner | Deploy copy-trading bots using **human-readable policy rules** instead of scripts. | Normies should configure rules in plain English / clean toggles, never env vars. |
| **Wallet Whisperer** | ETHGlobal / `$1,250` (Blockscout) | Read-only MCP wallet analysis chat. | **Ceiling warning:** Read-only wallet chat caps at `$1.25K`; real user-scoped execution wins top tier. |

### B. Five Execution Rules Judges Reward in Crowded Agent Tracks

1. **Zero CLI / Zero Operator-Only Shortcuts:** A single server `.env` wallet only works for the developer. Judges test as a fresh user—if they cannot set up, cap, pause, and revoke an agent from the browser in `< 2 minutes`, it reads as a demo hack rather than a product.
2. **Real Enforcement, Not Prompt-Only Guardrails:** Guardrails enforced at the key/enclave/smart-account layer (spend caps, program allowlists, expiry, 1-click revoke) beat prompt-level promises every time.
3. **Visible Kill Switch & Spend Telemetry:** Users trust autonomous agents when they see live remaining budget (`0.01 / 0.05 SOL used today`), active delegation status, expiration timer, and a 1-click **Revoke Access** button.
4. **One Coherent Vertical Loop (`92.7%` of 2026 winners):** Keep everything inside Voucha's single loop—*Research (CoinGecko) → Monitor (Watchlist + Telegram) → Decide (Dual-Gate Policy) → Act (Scoped Jupiter Execution / Auto-Revoke + Onchain Receipt)*.
5. **Zero-Friction Testability for Judges:** Judges rarely want to wire real money into an unfamiliar hackathon app on minute one. Providing a **Paper / Simulation Mode** toggle right next to **Live Scoped Execution** (plus tiny `$1–$5` test caps like `0.01 SOL`) lets judges verify the full loop immediately and optionally test real Mainnet execution with pocket change.

---

## 2. External Agent Wallet Provider Audit (Altana vs. Solana-Ready Options)

### Critical Finding: Altana Is EVM-Only (No Solana Support)

- **Altana** (formerly Functor Network; `https://www.altana.network/`, `https://docs.altana.network/`) offers a standout UX: passkey (Face ID/Touch ID) sign-in, self-custodial smart agentic wallet, scoped session keys (spend caps, contract allowlists, expiry, 1-click revoke), x402/b402, and ERC-8004.
- **Blocker:** Altana's supported mainnet chains are **BNB Chain, Ethereum, Celo, and Base**—it **does not support Solana**.
- **Takeaway:** Borrow Altana's **permission UX patterns** (passkey onboarding, visible spend-cap pills, allowlist chips, expiry countdown, 1-click revoke), but implement on a **Solana-native provider**.

### Solana-Capable Agent Wallet Providers (Dec 2026)

| Provider | Solana Support | Normie Onboarding (<2 min) | Policy / Spend-Cap Enforcement | Revocation | Free Tier (Hackathon Fit) | Trade-Offs |
|---|---|---|---|---|---|---|
| **Privy Agent Wallets** (`docs.privy.io/agent-wallets`) | **Yes (Native)** + `<200ms` Solana Swap API | **Best:** Email / Google / Passkey → auto-creates embedded Solana wallet; optional Stripe/Apple Pay onramp | **TEE Policy Engine** (`programId` allowlist, Anchor IDL `solana_instruction_data`, transfer caps, time-bound signers) | **Instant** (offchain TEE revoke, no tx needed) | **0–499 MAU, 50K free sigs/mo, all core policy features included** | Policy enforcement is in Privy's hardware TEE (not an onchain Solana PDA); requires Privy App ID + Key Quorum setup (~2–4 hrs). |
| **Crossmint Agent Wallets** (`docs.crossmint.com/agents/wallets`) | **Yes (Native Solana Smart Account)** | **Strong:** Email / Passkey + card onramp (`160+` countries) + `$50` gas sponsorship | **Onchain** smart-wallet delegated signers (spend caps, counterparties, expiry) | **Onchain** signer removal (user keeps same address & funds) | **5,000 free MAWs** + delegated signers free | **Watch pricing:** Crossmint's public pricing table lists `Policy engine` & `Quorum signers` as Custom/Enterprise—verify before relying on policy rules on Free tier. |
| **Squads v4 / Smart Account** (`squads.xyz`) | **Yes (Solana-native, formally verified)** | **Medium:** Needs existing wallet (or passkey Smart Account API) + PDA rent / fee relayer | **100% Onchain** Spending Limits (token, amount, daily/weekly/monthly) + Session Keys | **Onchain** remove spending limit / session key | Open-source `@sqds/multisig` SDK (only Solana tx/rent fees) | Highest onchain credibility on Solscan, but slower normie UX (~60s extra) unless paired with a fee relayer + passkey wrapper. |
| **Turnkey** (`turnkey.com`) | **Yes** | Good (Passkeys + embedded wallets) | AWS Nitro Enclave policy engine | Instant enclave revoke | Developer free tier | Lower-level API than Privy; more boilerplate to build normie modals in <7 days. |
| **WalletConnect for Agents** (launched Solana Dec 4, 2026) | **Yes (narrow)** | Waitlisted; requires Phantom/Solflare | Human must approve **every** tx in wallet app; SOL/USDC transfers only | Per-tx approval | Waitlist | **Not autonomous** (no background execution or Jupiter swaps yet). |
| **BYO Phantom / Solflare + Scoped Session Vault** | **Yes (Native)** | **Fast for crypto users** (1-click connect + 1 funding tx); hard for non-crypto normies | Isolated session wallet funded with exact max budget (e.g. `0.05 SOL`) + server policy gate | 1-click **Withdraw All & Revoke** back to Phantom | **$0 / Zero vendor dependency** | User's main wallet is never exposed, worst-case loss is capped to funded vault balance, works today without third-party approval—great **companion path** alongside Privy. |

---

## 3. The "< 2-Minute Normie" Setup Blueprint

To beat other hackathon submissions, Voucha should support **Dual-Entry Onboarding** (Email/Passkey for normies via Privy **or** Connect Phantom/Solflare for Solana natives) leading into the **exact same 4-step guided flow**:

| Time | Step | What the User Actually Does | What Happens Under the Hood |
|---|---|---|---|
| **0:00 – 0:25** | **1. Sign In & Create Agent Wallet** | Click **Set Up My Agent** → sign in with Email, Google, or Passkey (or connect Phantom/Solflare). | Embedded non-custodial Solana wallet is provisioned automatically (zero seed phrase, zero CLI). |
| **0:25 – 0:55** | **2. Choose Guardrails (1-Click Preset or Custom)** | Pick **Conservative** (`0.01 SOL/tx`, `0.03 SOL/day`), **Balanced** (`0.02 SOL/tx`, `0.05 SOL/day`), or customize sliders & toggles. | Builds a structured permission policy: allowed programs (**Jupiter v6 + SPL Memo v2 only**, raw transfers **DENIED**), per-tx cap, 24h cap, max slippage, expiry, and veracity thresholds (`>= 70%` real profit, `>= 15s` hold time). |
| **0:55 – 1:25** | **3. Approve Scoped Delegation & Fund** | Tap **Approve Permissions** (1 passkey/wallet confirmation), then either toggle **Paper Mode** (`$0` needed) or top up `0.05 SOL` (QR/address, Phantom transfer, or card onramp). | Calls Privy `useSigners().addSigners({ signerId, policyIds })` (enforcing caps inside TEE) or creates a funded isolated session vault. Voucha **never** holds the user's root key. |
| **1:25 – 1:55** | **4. Link Telegram & Pick Wallets to Watch** | Tap **Connect `@thevouchabot`** (1-click deep link) and select 1–3 verified traders (e.g., Naruza) to watch & mirror. | Binds the user's Telegram `chatId` to their policy + watchlist. Every autonomous trade, blocked scam, or auto-revocation pushes a live alert + Solscan receipt to Telegram and the Settings Audit Log. |

**Result:** A complete normie goes from zero wallet to a live, bounded, 24/7 autonomous Solana agent in **~90–115 seconds**.

---

## 4. Real Settings & Permissions Page Architecture

Replace the minimal `Settings (5s speed)` popover with a dedicated **Agent Settings & Permissions** view (accessible from the sidebar and header) with real, per-user persisted controls:

### Section 1: Agent Wallet & Status Header (At-a-Glance Trust Bar)
- **Mode Switch:** `Paper / Simulation Mode` vs. `Live Autonomous Execution` (clear visual distinction so judges can test safely in 5 seconds or run live Mainnet).
- **Wallet Card:** Connected wallet address (copy + Solscan link), live SOL/USDC balance, **Deposit / Top Up** button, and **Withdraw to Main Wallet** button.
- **Delegation Badge:** `Scoped Signer Active · Expires in 7d` (with provider badge, e.g. `Privy TEE Policy` or `Isolated Session Vault`).
- **24h Spend Meter:** Visual progress bar (`0.010 / 0.050 SOL used today`) + remaining budget.
- **Emergency Kill Switch:** Prominent red **Pause Agent** toggle + **Revoke Signer Immediately** button (cuts off server signing in 1 click without moving funds).

### Section 2: Spending & Execution Permissions (Hard Guardrails)
- **Max Trade Size (`SOL`):** Slider/presets (`0.01`, `0.02`, `0.05`, `0.10 SOL`).
- **24-Hour Rolling Cap (`SOL`):** Hard daily ceiling (`0.03`, `0.05`, `0.10`, `0.25 SOL`).
- **Max Slippage (`bps`):** `50` / `100` / `150` / `300 bps` (default `150 bps` = `1.5%`).
- **Session Expiry:** `24 Hours` / `7 Days` / `30 Days` (auto-expires delegation).
- **Allowed Onchain Programs (Read-Only Verified Chips):**
  - `Jupiter Aggregator v6` (`JUP6...`) — **Allowed**
  - `SPL Memo v2` (`MemoSq4...`) — **Allowed** (onchain decision receipts)
  - `Arbitrary SOL / SPL Transfers` — **Blocked by Policy** (agent can never drain funds to an external address)

### Section 3: Veracity & Copy-Trade Decision Rules (CoinGecko Dual-Gate)
- **Minimum Organic Profit Share:** Default `70%` (blocks transfer-seeded or airdrop-inflated KOLs).
- **Minimum Copy-Window Hold Time:** Default `15s` (matches user's execution speed: `5s` / `15s` / `30s` / `60s`).
- **Block Wash Loops & Anomalous Swaps:** Toggle (`ON` by default).
- **Auto-Revoke Mandate on Degradation:** Toggle (`ON` by default — if a watched trader drops from `Safe to Copy` to `Mixed` or `Staged`, Voucha automatically revokes their copy mandate and alerts Telegram).
- **Require Manual Approval Above Threshold:** Optional human-in-the-loop toggle (e.g., auto-execute `<= 0.02 SOL`, ask Telegram/UI confirmation above `0.02 SOL`).

### Section 4: Monitoring, Alerts & Activity Audit Log
- **Telegram Guardian Link:** Connected `@thevouchabot` status + granular alert toggles (`Trade Executed`, `Scam / Staged PnL Blocked`, `Trader Degraded & Auto-Revoked`, `Daily Budget Cap Reached`).
- **Active Copy Mandates Table:** Each watched/mirrored trader with live CoinGecko verdict badge, per-trader cap, pause/resume toggle, and 1-click revoke.
- **Verifiable Action Log:** Timestamped feed of every `EXECUTED` (with Solscan tx), `BLOCKED` (with reason + `0 SOL` risked), and `REVOKED` event—exportable as JSON/CSV for auditability.

---

## 5. Recommended Architecture Options (Given Dec 15 Deadline — 7 Days Left)

| Option | Stack | Build Effort | Normie UX | Security / Judge Impact |
|---|---|---|---|---|
| **Option A (Recommended): Privy Embedded Solana Wallets + TEE Policy Engine + Paper Mode** | `@privy-io/react-auth` + `@privy-io/server-auth` + Privy Policy Engine (`programId` + spend limits) + optional Phantom connect | ~1.5–2 days | **10/10** (Email/Passkey → live in `< 90s`, no Phantom needed) | **Highest:** Cryptographic TEE policy enforcement, instant revoke, real multi-user support, free up to 499 MAU / 50K sigs. |
| **Option B: Phantom/Solflare Connect + Per-User Encrypted Session Vault** | Wallet Adapter + per-user isolated Solana keypair (encrypted at rest, funded with capped budget) + Settings UI | ~1 day | **7/10** (Fast for Solana natives, requires Phantom/Solflare for normies) | **Strong:** Zero external vendor dependency, works immediately, worst-case exposure strictly capped to vault balance. |
| **Option C: Squads v4 Onchain Spending Limits** | `@sqds/multisig` + Wallet Adapter + relayer | ~2.5–3 days | **6/10** (Multiple signatures + rent/PDA creation friction) | **High onchain purity**, but slower normie setup and higher risk of eating remaining hackathon polish time. |

**Bottom Line:** **Option A (Privy + Paper Mode fallback)** delivers the exact Altana-grade passkey/scoped-permission experience **natively on Solana**, works for both normies and judges in under 2 minutes, and keeps all policy enforcement cryptographic rather than UI-only. If we want zero vendor friction as a Day-1 fallback while Privy keys are provisioned, we can structure Voucha's `WalletProvider` interface cleanly so **Privy TEE Delegated Wallet** and **BYO Phantom Session Vault** plug into the exact same Settings & Permissions UI.

---

## Sources & References
- `voucha-lab/handoffs/medalist-winners-research.md` (`medalist.build` archive + 2026 Hackathons Census)
- Privy Agent Wallets & Policy Engine: `https://docs.privy.io/agent-wallets/overview`, `https://docs.privy.io/controls/policies/overview`, `https://docs.privy.io/recipes/wallets/user-and-server-signers`, `https://www.privy.io/pricing`
- Crossmint Agent Wallets & Pricing: `https://docs.crossmint.com/agents/wallets/overview`, `https://www.crossmint.com/pricing`
- Altana Smart Agentic Wallet (EVM-only verification): `https://docs.altana.network/`, `https://www.altana.network/blog/altana-is-live-on-celo`
- Squads v4 Spending Limits: `https://squads.xyz/blog/update-spending-limits`
- WalletConnect for Agents on Solana (Dec 4, 2026): `https://solanacompass.com/news/walletconnect-for-agents-adds-solana-ai-agents-can-request-sol-and-usdc-transfers`
