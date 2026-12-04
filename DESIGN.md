---
name: Voucha (Expo.dev Design System)
colors:
  surface: '#ffffff'
  on-surface: '#1c2024'
  primary: '#1c2024'
  primary-container: '#f0f0f3'
  secondary: '#60646c'
  accent: '#0090ff'
  outline: '#d9d9e0'
---

# Design System: Voucha (Adapted from Expo.dev)

*Extracted from live production stylesheets at `https://expo.dev` (434 CSS custom properties, Radix Slate/Blue/Green/Red scales, Inter + JetBrains Mono typography) and adapted for Voucha's Solana smart-money veracity platform.*

## 1. Visual Theme & Atmosphere

Voucha adopts Expo.dev's crisp, light-first architectural developer aesthetic: high-contrast charcoal ink set over pure white and whisper-slate canvases, punctuated by hairline neutral borders and generous editorial whitespace (48px–80px between marketing sections, 16px–24px inside application containers). The mood is authoritative, forensic, and calm—never neon or speculative—allowing real numbers (Headline PnL vs. Verified Organic PnL, copy-window latency, and evidence Merkle roots) to command attention while surrounding chrome stays quiet.

## 2. Color Palette & Roles

### Primary Foundation
- **Pure Paper White** (`#ffffff`): Root page background, primary card surfaces, and sticky header canvas.
- **Whisper Slate** (`#fcfcfd`): Secondary screen backdrop (`--slate-1`) used for in-app workspace shells and recessed panels.
- **Cloud Mist** (`#f9f9fb`): Subtle tinted surface (`--slate-2`) for code blocks, table headers, callouts, and secondary containers.
- **Soft Fog** (`#f0f0f3`): Interactive element surface (`--slate-3`) for secondary buttons, preset pills, and inactive chips.
- **Hover Ash** (`#e8e8ec`): Subtle hover fill (`--slate-4`) on neutral buttons and table rows.
- **Hairline Silver** (`#d9d9e0`): Primary structural border (`--slate-6`) separating cards, tables, navigation, and inputs.
- **Defined Pewter** (`#cdced6`): Stronger border (`--slate-7`) for form inputs and emphasized interactive controls.

### Accent & Interactive
- **Deep Charcoal Ink** (`#1c2024`): Primary CTA button background, logo mark tile background, and active navigation indicator (`--slate-12`).
- **Electric Cobalt** (`#0090ff`): Primary interactive focus ring and live accent emphasis (`--blue-9`).
- **Ocean Link Blue** (`#0d74ce`): Text links, inline documentation anchors, and secondary interactive text (`--blue-11`).
- **Ice Blue Wash** (`#e6f4fe`): Informational callout background and subtle active tag fill (`--blue-3`).

### Typography & Text Hierarchy
- **Deep Charcoal Ink** (`#1c2024`): Primary headings, body copy, and primary financial numerals (`--slate-12`).
- **Slate Graphite** (`#60646c`): Secondary descriptions, table labels, navigation links, and supporting copy (`--slate-11`).
- **Muted Pewter** (`#80838d`): Tertiary metadata, timestamps, and subtle captions (`--slate-10`).

### Functional States
- **Mint Wash / Emerald Solid / Forest Ink** (`#e6f6eb` / `#30a46c` / `#218358`): `VERIFIED_COPYABLE` (`ALLOW`) verdicts, verified organic PnL figures, and passing check indicators.
- **Amber Wash / Ochre Solid / Deep Bronze** (`#fff7db` / `#e59500` / `#9a5b13`): `ORGANIC_BUT_UNCOPYABLE` and `MIXED_PROVENANCE` warnings and caution flags.
- **Blush Wash / Crimson Solid / Ruby Ink** (`#feebec` / `#e5484d` / `#ce2c31`): `STAGED_PNL_REFUSE` (`BLOCK`) verdicts, `DEV_HANDOFF` / `TRANSFER_SEEDED_SUPPLY` deductions, and error states.

## 3. Typography Rules

- **Primary Sans (`Inter`):** `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif` — neutral geometric-humanist sans for all headings, UI labels, navigation, and editorial prose.
- **Monospace (`JetBrains Mono`):** `"JetBrains Mono", ui-monospace, SFMono-Regular, Menlo, monospace` — used strictly for Solana wallet addresses, token mints, SHA-256 Merkle roots, Memo receipts, CLI commands, API endpoints, and tabular financial numerals (`font-variant-numeric: tabular-nums`).

| Role | Size | Weight | Line Height | Letter Spacing | Usage |
|---|---|---|---|---|---|
| Display Hero (`H1`) | `44px–52px` | `700` (Bold) | `1.08` | `-0.03em` | External landing page hero headline |
| Section Heading (`H2`) | `28px–32px` | `600` (Semibold) | `1.2` | `-0.02em` | Major landing, guide, and docs sections |
| Card / Sub-heading (`H3`) | `18px–20px` | `600` (Semibold) | `1.3` | `-0.015em` | Feature blocks, forensic panel titles |
| Body Copy | `15px–16px` | `400` (Regular) | `1.6` | `-0.005em` | Narrative explanations, user guide, docs |
| UI Control / Table Cell | `13px–14px` | `500` (Medium) | `1.4` | `0` | Buttons, nav items, table rows, inputs |
| Meta / Caption | `12px` | `500` (Medium) | `1.4` | `0.01em` | Table column headers, timestamps, badges |

Avoid excessive `800`/`900` weights, avoid over-tracked uppercase eyebrow pills, and keep body copy measure within `62ch–72ch`.

## 4. Component Stylings

- **Brand Mark (Logo Only — No Wordmark):** `voucha.svg` (pure white geometric mark) centered inside a `32px × 32px` Deep Charcoal Ink (`#1c2024`) rounded square (`8px` radius). Never place a text wordmark next to the mark in the header.
- **Buttons:** Softly rounded (`6px` radius) with balanced horizontal padding (`10px 16px` standard, `12px 20px` hero). Primary buttons use Deep Charcoal Ink (`#1c2024`) with Pure Paper White (`#ffffff`) text; secondary buttons use Pure Paper White (`#ffffff`) with Hairline Silver (`#d9d9e0`) borders and subtle Hover Ash (`#e8e8ec`) hover states. Zero hue-to-hue gradients or colored box shadows.
- **Cards & Containers:** Pure Paper White (`#ffffff`) or Cloud Mist (`#f9f9fb`) surfaces with `10px–12px` corner radius, crisp `1px` Hairline Silver (`#d9d9e0`) borders, generous `20px–24px` internal padding, and flat or ultra-subtle hairline elevation (`0 1px 2px rgba(28, 32, 36, 0.04)`). All long hashes, JSON payloads, and Solana addresses must wrap cleanly (`overflow-wrap: anywhere`) so text never overflows card bounds.
- **Navigation:**
  - *External pages (`/`, `/user-guide`, `/docs`):* Sticky `64px` Pure Paper White header with `1px` bottom border, `voucha.svg` mark on the left, clean sentence-case links (`User Guide`, `Docs`) in the center/right, and a single Deep Charcoal Ink `Launch App` CTA button on the far right. Accompanied by a structured light-slate footer with CoinGecko API attribution.
  - *In-app pages (`/app` and future app routes):* Dedicated compact `56px` application shell header with `voucha.svg` (linking back to `/`), active app route links, and external quick links (`User Guide`, `Docs`). **The site footer is strictly hidden on all in-app pages.**
- **Inputs & Controls:** Pure Paper White (`#ffffff`) background, `1px` Defined Pewter (`#cdced6`) border, `6px` radius, `JetBrains Mono` for wallet addresses, transitioning to a clean `2px` Electric Cobalt (`#0090ff`) focus ring.
- **Signature Forensic Components:**
  - *Headline -> Organic PnL Collapse Panel:* Side-by-side tabular financial readout comparing CoinGecko headline realized PnL against Voucha Verified Organic PnL with a restrained semantic verdict badge (`VERIFIED_COPYABLE`, `ORGANIC_BUT_UNCOPYABLE`, `MIXED_PROVENANCE`, or `STAGED_PNL_REFUSE`) and an uncluttered ORPR bar.
  - *Structured Flag Rows:* Human-readable forensic flag cards (no raw unformatted JSON blobs!) showing flag badge, plain-English explanation, and structured key/value metadata chips that wrap cleanly on all viewports.

## 5. Layout Principles

- **Max Width:** `1160px` centered container with `24px` horizontal gutter (`16px` on mobile) for marketing/app shells; `820px` readable column with sticky left table of contents for `/user-guide` and `/docs`.
- **Spacing Rhythm:** Strictly locked to a `4px` base grid (`4, 8, 12, 16, 20, 24, 32, 48, 64, 80px`). Inner group spacing is always tighter than spacing between sibling groups.
- **Grid Structure:** 12-column CSS grid collapsing cleanly to 2-column and 1-column on tablet/mobile (`< 900px`, `< 640px`), with `min-width: 0` enforced on every grid child so monospace strings never break layout columns.

## 6. Design System Notes for Stitch Generation

- **Atmosphere Descriptors:** Crisp light-first developer platform, architectural Swiss clarity, pure paper-white surfaces with hairline silver dividers, deep charcoal ink typography, JetBrains Mono tabular financial precision, quiet chrome with restrained semantic verdict badges.
- **Key Palette References:** Pure Paper White (`#ffffff`), Whisper Slate (`#fcfcfd`), Cloud Mist (`#f9f9fb`), Hairline Silver (`#d9d9e0`), Deep Charcoal Ink (`#1c2024`), Slate Graphite (`#60646c`), Electric Cobalt (`#0090ff`), Emerald Solid (`#30a46c`), Crimson Solid (`#e5484d`).
- **Example Prompts:**
  1. *Landing Hero:* "Design a light-first developer landing page hero on Pure Paper White (`#ffffff`) with a crisp `64px` sticky header showing a `32px` Deep Charcoal Ink (`#1c2024`) geometric logo tile (no wordmark), `User Guide` and `Docs` links, and a dark `Launch App` button. Pair a bold `48px` Inter headline on the left with a real Voucha forensic audit card on the right collapsing `$1,120,450` headline PnL down to `$4,320` organic PnL (`STAGED_PNL_REFUSE`), framed in Hairline Silver (`#d9d9e0`) with JetBrains Mono tabular figures."
  2. *In-App Audit Terminal (`/app`):* "Create a light-mode forensic audit workspace on Whisper Slate (`#fcfcfd`) with no footer. Place a full-width Solana wallet input bar, subtle Soft Fog (`#f0f0f3`) showcase preset chips, a 4-metric tabular KPI strip on Pure Paper White (`#ffffff`) cards, human-readable forensic flag rows, a clean token-by-token provenance table, and a quiet Solana Memo attestation & Blink receipt panel."

### Dark Mode Foundation (Expo.dev Radix Slate Dark)
- **Obsidian Screen** (`#111113`): Root dark screen backdrop (`--slate-1`).
- **Carbon Surface** (`#18191b`): Primary dark cards, sticky headers, and inputs (`--slate-2`).
- **Graphite Element** (`#212225`): Secondary chips, logo tile background, and active nav (`--slate-3`).
- **Slate Divider** (`#363a3f` / `#43484e`): Hairline dark borders (`--slate-6` / `--slate-7`).
- **Chalk Ink / Silver Secondary / Ash Muted** (`#edeef0` / `#b0b4ba` / `#777b84`): Dark text hierarchy (`--slate-12` / `--slate-11` / `--slate-10`).
- **High-Contrast Dark CTA:** Chalk Ink (`#edeef0`) button fill with Obsidian Screen (`#111113`) text; animated View Transitions `ThemeToggle` (`variant="circle"`, `start="top-right"`) in both external and in-app headers.
