---
name: Voucha
colors:
  surface: '#0f1011'
  on-surface: '#f7f8f8'
  primary: '#5e6ad2'
  primary-container: '#191a1b'
  secondary: '#8a8f98'
  accent: '#7170ff'
  outline: '#23252a'
  background: '#08090a'
  status-verified: '#27a644'
  status-warning: '#e5a00d'
  status-refuse: '#e5484d'
---

# Design System: Voucha (Adapted from Linear)

> Extracted from [linear.app](https://linear.app) design tokens ([Linear Brand Guidelines](https://linear.app/brand) and live 2026 token extractions) and adapted for **Voucha**, a Solana smart-money veracity agent and copy-trade gate. Adapted using the `extract-design-md` format from `google-labs-code/stitch-skills` (Apache-2.0).

## 1. Visual Theme & Atmosphere

Voucha adopts Linear's **dark-first technical minimalism**: a near-black obsidian canvas (`#08090a`) where forensic financial data emerges from darkness with surgical clarity. Rather than relying on heavy drop shadows, neon crypto gradients, or noisy color blocks, visual hierarchy is sculpted through subtle luminance steps—moving from the deep page void (`#08090a`) to graphite panels (`#0f1011`), charcoal elevated containers (`#191a1b`), and razor-thin translucent borders (`rgba(255, 255, 255, 0.08)`).

The atmosphere feels like precision forensic software rather than a loud memecoin terminal: cool neutral grays, crisp typographic contrast, generous breathing room around high-stakes verdicts (`VERIFIED_COPYABLE` vs. `STAGED_PNL_REFUSE`), and strict chromatic restraint where Linear's signature lavender-indigo (`#5e6ad2`) is reserved for primary interactive actions and focus states, leaving semantic status hues immediately legible at a glance.

## 2. Color Palette & Roles

### Primary Foundation
- **Obsidian Canvas** (`#08090a`): Primary root page background for both landing views and the Voucha forensic workspace. (Linear's deepest marketing hero backdrop also uses `#010102` for full-bleed contrast sections.)
- **Graphite Panel** (`#0f1011`): Primary card, sidebar, leaderboard container, and forensic audit panel surface.
- **Charcoal Elevation** (`#191a1b`): Elevated level-3 surfaces including dropdown menus, modal sheets, editable screenshot-claim chips, and nested evidence cards.
- **Slate Hover Surface** (`#28282c`): Interactive hover state for table rows, secondary buttons, and selectable wallet/launchpad filters.
- **Hairline Graphite** (`#23252a` / `rgba(255, 255, 255, 0.08)`): 1px structural borders separating panels, leaderboard rows, and navbar scroll dividers without visual clutter.

### Accent & Interactive
- **Linear Lavender-Indigo** (`#5e6ad2`): Primary brand voltage used sparingly for primary CTA buttons ("Audit Wallet", "Anchor Verdict Onchain"), active tab indicators, and focus rings.
- **Electric Violet** (`#7170ff`): Active link states, MCP/x402 protocol badges, and interactive chart highlights.
- **Periwinkle Hover** (`#828fff`): Hover state for primary indigo buttons and active interactive controls.
- **Pure Contrast Pill** (`#ffffff` fill with `#08090a` ink): Reserved exclusively for high-contrast hero or top-bar primary actions ("Connect Wallet" / "Verify Now") over dark surfaces.

### Typography & Text Hierarchy
- **Mercury White** (`#f7f8f8`): Primary headings, wallet `.sol` names, verified PnL totals, and high-priority values.
- **Silver Mist** (`#d0d6e0`): Primary body copy, forensic summary sentences, and standard table cell content.
- **Cool Slate** (`#8a8f98`): Secondary descriptions, navigation links (default state), input placeholders, and column headers.
- **Muted Pewter** (`#62666d`): Tertiary metadata, block timestamps, truncated base58 suffixes, and disabled control labels.

### Functional States
- **Emerald Verified** (`#27a644`): Observed on Linear's live status indicators; used in Voucha for `VERIFIED_COPYABLE` badges, organic DEX profit bars, and passing Copy-Window checks.
- **Amber Caution** (`#e5a00d`): *Voucha domain extension (not observed on Linear's public marketing canvas)*—used for `MIXED_PROVENANCE` and `ORGANIC_BUT_UNCOPYABLE` (sniper/MEV latency) warnings.
- **Crimson Refusal** (`#e5484d`): *Voucha domain extension (not observed on Linear's public marketing canvas)*—used for `STAGED_PNL_REFUSE` verdicts, `DEV_HANDOFF` flags, and anomalous wash-trade deductions.

## 3. Typography Rules

Linear uses three proprietary custom typefaces (**Linear Display**, **Linear Text**, and **Linear Mono**) with `SF Pro Display` as a macOS fallback. Because those families are not publicly distributed, Voucha pairs **`Inter Variable`** (weights 400, 500, 600) for all UI and display copy with **`JetBrains Mono`** (or `Geist Mono`) for Solana addresses, transaction hashes, JSON receipts, and numerical PnL figures—always enabling `font-variant-numeric: tabular-nums` so dollar figures and percentages align cleanly down every column.

| Role | Family | Size | Weight | Line Height | Letter Spacing | Usage in Voucha |
|---|---|---|---|---|---|---|
| **Display Hero (H1)** | Inter Variable | `56px`–`64px` (up to `80px` on wide hero) | `500`–`600` (Medium/SemiBold) | `1.05`–`1.1` | `-0.03em` to `-0.04em` | Landing hero headline & headline-to-organic PnL delta callout |
| **Section Title (H2)** | Inter Variable | `32px`–`40px` | `500`–`600` (Medium/SemiBold) | `1.15` | `-0.025em` | Major workspace sections (Leaderboard, How It Works) |
| **Card / Panel Title (H3)** | Inter Variable | `20px`–`24px` | `500` (Medium) | `1.25` | `-0.015em` | Wallet audit header (`trader.sol`), Verdict card titles |
| **Subheading (H4)** | Inter Variable | `16px` | `500` (Medium) | `1.4` | `-0.01em` | Forensic breakdown subsections, modal titles |
| **Body Default** | Inter Variable | `14px`–`15px` | `400` (Regular) | `1.55` | `0em` | Forensic explanations, audit notes, descriptions |
| **UI Control / Nav** | Inter Variable | `13px`–`14px` | `500` (Medium) | `1.2` | `0em` | Navbar links, buttons, filter tabs, badge labels |
| **Micro / Table Header** | Inter Variable | `11px`–`12px` | `500` (Medium) | `1.3` | `0.02em` | Table column labels, launchpad tags, timestamps |
| **Forensic Mono** | JetBrains Mono | `12px`–`13px` | `400`–`500` | `1.45` | `0em` | Base58 wallets, `tx_hash`, `ORPR`, copy-window seconds, JSON |

## 4. Component Stylings

- **Buttons:** Clean, compact, and deliberate. Primary actions use softly rounded corners (`6px`–`8px` radius) with a Linear Lavender-Indigo (`#5e6ad2`) fill, crisp white (`#ffffff`) 13px–14px Medium text, and comfortable horizontal padding (roughly 2:1 horizontal-to-vertical ratio, e.g., `8px 16px`), shifting to Periwinkle Hover (`#828fff`) on hover. Hero and top-right primary CTAs optionally use a full pill (`9999px` radius) in Pure Contrast White (`#ffffff`) with Obsidian (`#08090a`) ink. Secondary and ghost buttons sit on Charcoal Elevation (`#191a1b`) or transparent fills with a `1px` Hairline Graphite (`#23252a`) border and brighten to `#28282c` on hover.
- **Cards & Containers:** Structured as flat Graphite Panels (`#0f1011`) bounded by `1px` Hairline Graphite borders (`#23252a` / `rgba(255, 255, 255, 0.08)`) with `8px`–`12px` border radius (slightly rounder than buttons) and `20px`–`24px` internal padding. Elevation comes from surface lightness stepping (`#08090a` → `#0f1011` → `#191a1b`) rather than heavy blur shadows; soft dark shadows are reserved exclusively for floating popovers, command palettes, and modals.
- **Navigation:** A fixed top bar (`56px`–`64px` height) over a translucent Obsidian Canvas (`rgba(8, 9, 10, 0.8)`) with subtle backdrop blur and a `1px` bottom hairline border that appears on scroll. Left side holds the Voucha wordmark in Mercury White; center holds sentence-case 14px Medium links in Cool Slate (`#8a8f98`) that brighten to Mercury White when active; right side holds the Solana wallet connect pill and quick `⌘K` wallet-lookup trigger.
- **Inputs & Forms:** Single-line wallet address inputs and the screenshot drag-and-drop audit box sit on `#0f1011` or `#191a1b` fills with `1px` `#23252a` borders and `8px` radius, Cool Slate (`#8a8f98`) placeholder text, and a crisp `2px` Linear Lavender-Indigo (`#5e6ad2`) focus ring with subtle outer offset.
- **Voucha Signature Components:**
  - **Dual-Gate Verdict Banner:** Full-width `#0f1011` header strip with a `1px` tinted left accent bar (Emerald `#27a644`, Amber `#e5a00d`, or Crimson `#e5484d`), bold verdict chip (`VERIFIED_COPYABLE` / `STAGED_PNL_REFUSE`), resolved `.sol` identity, and side-by-side tabular comparison of **Headline PnL → Verified Organic PnL** and **Median Copy Window**.
  - **PnL Provenance Reconciliation Bar:** Segmented horizontal bar (`8px` height, `4px` radius) visually splitting a wallet's headline profit into Organic DEX Profit (Emerald), Transfer-Seeded Supply (Crimson), and Anomalous/Wash Volume (Muted Slate/Amber).
  - **Editable Screenshot Claim Chips:** Compact Charcoal (`#191a1b`) pills (`6px` radius) displaying vision-extracted fields (`Platform: Axiom`, `Token: $TICKER`, `Claimed: +$42.1K`) with inline click-to-edit affordance right above the reconciliation table.
  - **Two-Sided Leaderboard Rows:** Dense, scannable `52px`-tall rows with `1px` bottom hairlines, hover lift to `#191a1b`, monospace `ORPR %` and copy-window metrics, launchpad micro-tags, and a one-click "Anchor / Inspect" action.

## 5. Layout Principles

- **Max Width & Grid:** Marketing and overview pages center within a `1080px`–`1200px` container; the interactive Voucha forensic workspace expands cleanly to `1280px` max-width on a 12-column CSS grid with `16px`–`24px` gutters.
- **Spacing Rhythm:** Built on a strict 4px base scale (`4px`, `8px`, `12px`, `16px`, `24px`, `32px`, `48px`, `64px`). Dense tabular forensics use tight `8px`–`12px` internal spacing while major page sections breathe with `48px`–`64px` vertical separation.
- **Alignment & Visual Weight:** Left-align all headings, forensic explanations, and text columns; right-align all numeric financial columns (`Headline PnL`, `Organic PnL`, `ORPR %`, `Copy Window`) using `tabular-nums`. Keep one dominant focal point per screen (the Audit Input on landing; the Verdict Banner on a wallet page; the Active Tab table on the Leaderboard).
- **Responsive Behavior:** *Note: Exact hidden mobile breakpoints were not directly observed from a multi-viewport live crawl.* Follow Linear's standard responsive collapse: 12-column desktop grids collapse to 2 columns below `1024px` and a single stacked column below `768px`, converting wide leaderboard tables into horizontally scrollable strips or stacked summary cards while keeping the wallet/screenshot audit input pinned at the top.

## 6. Design System Notes for Stitch Generation

**Atmosphere & Palette Prompt Ingredients:**
Use "dark-first technical minimalism inspired by Linear", "near-black Obsidian Canvas (`#08090a`) with Graphite Panels (`#0f1011`) and Charcoal Elevation (`#191a1b`)", "1px hairline borders (`#23252a`)", "Mercury White (`#f7f8f8`) headlines in tight negative-tracked Inter Variable and tabular JetBrains Mono numbers", "Linear Lavender-Indigo (`#5e6ad2`) reserved strictly for primary CTAs and focus states", and "Emerald (`#27a644`), Amber (`#e5a00d`), and Crimson (`#e5484d`) strictly for forensic verdict chips."

**Example Stitch Component Prompts:**

1. **Voucha Hero & Screenshot/Wallet Audit Bar:**
   > "Design a dark-first hero section for Voucha on an Obsidian Canvas (`#08090a`) with a fixed translucent top navbar (`56px` height, `1px` `#23252a` bottom border) showing the Voucha wordmark in Mercury White (`#f7f8f8`), Cool Slate (`#8a8f98`) nav links ('Leaderboard', 'MCP / x402', 'Blinks'), and a white pill 'Connect Wallet' button (`#ffffff` fill, `#08090a` text). Center a tight negative-tracked 56px Inter Variable headline in `#f7f8f8` ('Verify real Solana PnL before you copy') with a `#8a8f98` subtitle. Directly below, render a unified Graphite Panel (`#0f1011`, `12px` radius, `1px` `#23252a` border) combining a Solana wallet / `.sol` search input, a drag-and-drop 'Upload PnL Screenshot' zone, and a primary Linear Lavender-Indigo (`#5e6ad2`, `8px` radius) 'Run Audit' button. No decorative neon gradients or heavy shadows."

2. **Dual-Gate Forensic Verdict Panel:**
   > "Create a precision forensic audit panel on `#08090a` using stacked Graphite Panels (`#0f1011`, `1px` `#23252a` border, `10px` radius). At the top, display a Verdict Banner with a `2px` Crimson (`#e5484d`) left accent, a 'STAGED_PNL_REFUSE' pill badge, resolved identity 'kolwhale.sol' in Mercury White (`#f7f8f8`) beside its muted JetBrains Mono address (`#62666d`), and a compact row of editable Charcoal (`#191a1b`) chips showing extracted screenshot claims ('Platform: Axiom', 'Claimed: +$1.12M'). Below, show three equal metric cards in tabular JetBrains Mono: 'Headline PnL: $1,120,450' (strikethrough muted), 'Verified Organic PnL: $4,320' in Crimson, and 'Median Copy Window: 4.2s (Sniper)' in Amber (`#e5a00d`), followed by a horizontal segmented PnL provenance bar and a primary `#5e6ad2` button labeled 'Anchor Onchain Verdict'."

3. **Two-Sided Voucha Leaderboard:**
   > "Build a high-density dark data table inside a `#0f1011` container (`1px` `#23252a` border, `10px` radius) on `#08090a`. Include a segmented tab switcher in `#191a1b` toggling between 'Voucha Verified (Copyable)' with an Emerald dot (`#27a644`) and 'Staged PnL Debunked' with a Crimson dot (`#e5484d`), alongside subtle launchpad filter chips ('Pump.fun', 'letsbonk.fun', 'Meteora DBC', 'Bags.fm'). Render crisp 52px rows separated by `1px` `#23252a` hairlines with left-aligned `.sol` trader names, launchpad micro-tags, right-aligned tabular JetBrains Mono columns for Headline PnL, Organic PnL, ORPR %, and Copy Window (sec), and a ghost 'Inspect' button that highlights on `#28282c` hover."

**Iteration & Handoff Guidance:**
- Keep chromatic noise near zero: if a screen has more than one indigo CTA and one status color family visible in the same viewport, pull back to `#0f1011` / `#191a1b` / `#8a8f98` neutrals.
- To push this design system directly into Google Stitch locally, save this file to `.stitch/DESIGN.md` and pass it to Stitch's `manage-design-system` workflow or Stitch MCP server.
