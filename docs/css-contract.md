# bloodui Static CSS Bundle & Variable/Class Contract

`bloodui.themes` ships zero-allocation static CSS bundles containing light + dark WCAG 2.2 AA theme custom properties and the complete responsive `.bui-*` component stylesheet. Embedded vanilla-JS SPAs (such as `freewill`, `bloodserver`, `bloodbot`, `decidy`, `openvein`, and `bloodflows`) can consume a generated static `.css` file or compile-time Blood constant and drop local hand-rolled tokens, focus rings, and base styles.

## Quick Usage

### 1. CLI Target (`bloodui css`)

Emit a static stylesheet file during build or in a Makefile / asset pipeline (parent directories are created automatically, and identical files are skipped without rewriting disk):

```bash
# Write full light+dark theme vars + component CSS
bloodui css --preset obsidian --out web/bloodui.css

# Write tokens only (skip .bui-* component rules)
bloodui css --preset paper --vars-only --out web/tokens.css

# Rewrite all CSS custom properties to a custom prefix (--bu-* instead of --bui-*)
bloodui css --preset cobalt --prefix bu --out web/bloodui.css

# Pipe raw CSS directly to stdout
bloodui css --preset forest > web/bloodui.css

# Inspect structured JSON metadata (preset, prefix, vars_only, bytes, css)
bloodui css --preset amber --vars-only --json
```

When `--out <file.css>` is provided, `bloodui css` prints a JSON report:

```json
{"out":"web/bloodui.css","preset":"obsidian","prefix":"bui","vars_only":false,"bytes":41493,"unchanged":false}
```

Re-running with unchanged options skips the disk write and returns `"unchanged":true` while preserving the existing file's inode and mtime. Invalid `--preset` or `--prefix` values fail closed with exit code `2`.

### 2. Compile-Time Blood Constants & Pure Emitter (`caps: []`)

Serve a bundle straight from a compiled Blood binary with zero allocation (`O(1)`):

```blood
namespace myapp.web

pub fn serve_stylesheet() -> str {
    // Zero-allocation compile-time constant (light + dark vars + component CSS)
    bloodui.themes.OBSIDIAN_CSS_BUNDLE
}

pub fn serve_custom_prefixed_css(vars_only: bool) -> str {
    // O(1) const fast path for "" or "bui"; rewrites to --bu-* for custom prefix
    bloodui.themes.emit_static_css_bundle(.Obsidian, "bu", vars_only)
}

pub fn serve_components_only() -> str {
    bloodui.themes.COMPONENT_CSS_BUNDLE
}
```

Available compile-time `pub const` bundles in `bloodui.themes`:
- `PAPER_CSS_BUNDLE`
- `OBSIDIAN_CSS_BUNDLE`
- `FOREST_CSS_BUNDLE`
- `AMBER_CSS_BUNDLE`
- `TERRACOTTA_CSS_BUNDLE`
- `CORAL_CSS_BUNDLE`
- `COBALT_CSS_BUNDLE`
- `COMPONENT_CSS_BUNDLE` (component + site rules only, no `:root` token declarations)

---

## Stable CSS Custom Property Contract (`--bui-*`)

Every theme bundle emits **26 stable CSS custom properties**: **18 semantic color tokens**, **3 font tokens**, **3 radius tokens**, and **2 shadow tokens**.

### Color Tokens (18)

All foreground/background and ink/fill pairs are verified in tests to meet **WCAG 2.2 AA (`>= 4.5:1`)** in both light and dark modes for every built-in preset.

| Custom Property | Role & Contrast Contract |
| --- | --- |
| `--bui-bg` | Page canvas background |
| `--bui-surface` | Primary card, input, header, and panel background |
| `--bui-surface-elevated` | Elevated/hover surface, muted container, code block header |
| `--bui-border` | Hairline border for inputs, cards, dividers, tables |
| `--bui-text` | Primary body and heading foreground (`>= 4.5:1` on `bg`, `surface`, `surface-elevated`) |
| `--bui-text-muted` | Secondary labels, hints, metadata (`>= 4.5:1` on `bg`, `surface`, `surface-elevated`) |
| `--bui-accent` | Primary action fill (buttons, active controls, switches) |
| `--bui-accent-ink` | Text/icon color drawn on `--bui-accent` (`>= 4.5:1` on `accent`) |
| `--bui-accent-text` | Link and accent text on neutral surfaces (`>= 4.5:1` on `bg`, `surface`) |
| `--bui-accent-secondary` | Secondary highlight/badge fill |
| `--bui-accent-secondary-ink` | Text/icon color drawn on `--bui-accent-secondary` (`>= 4.5:1`) |
| `--bui-success` | Positive status fill / indicator |
| `--bui-success-ink` | Text/icon color drawn on `--bui-success` (`>= 4.5:1`) |
| `--bui-warning` | Warning status fill / indicator |
| `--bui-warning-ink` | Text/icon color drawn on `--bui-warning` (`>= 4.5:1`) |
| `--bui-danger` | Destructive action, error border, alert fill |
| `--bui-danger-ink` | Text/icon color drawn on `--bui-danger` (`>= 4.5:1`) |
| `--bui-focus-ring` | Keyboard `:focus-visible` outline color (`>= 4.5:1` on `bg`, `surface`) |

### Typography, Radius & Elevation Tokens (8)

| Category | Custom Properties |
| --- | --- |
| **Fonts (3)** | `--bui-font-display`, `--bui-font-body`, `--bui-font-mono` |
| **Radii (3)** | `--bui-radius-sm`, `--bui-radius-md`, `--bui-radius-lg` |
| **Shadows (2)** | `--bui-shadow-sm`, `--bui-shadow-md` |

---

## Light / Dark Theme Toggle Contract

Every theme bundle emits four deterministic selector blocks in cascade order:

1. `:root` — sets `color-scheme` (`light` or `dark` matching the preset's `default_mode`), all 8 typography/radius/shadow tokens, and the preset's default mode palette.
2. `[data-theme="light"]` — forces `color-scheme: light` and the full light palette.
3. `[data-theme="dark"]` — forces `color-scheme: dark` and the full dark palette.
4. `@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { ... } }` — automatically tracks OS dark mode unless the app explicitly sets `data-theme="light"` on `<html>`.

Minimal vanilla-JS toggle for embedded SPAs:

```js
const root = document.documentElement;
function setTheme(mode) {
  if (mode === "light" || mode === "dark") {
    root.setAttribute("data-theme", mode);
  } else {
    root.removeAttribute("data-theme"); // follow prefers-color-scheme
  }
}
```

---

## Custom `--prefix` Support

Apps migrating from an existing token prefix (for example `--bu-*` or `--gz-*`) can pass `--prefix <name>` to `bloodui css` or `emit_static_css_bundle(preset, prefix, vars_only)`:

- **Validation:** Prefix must match ASCII `[a-z][a-z0-9-]*` (1–32 bytes).
  - `bloodui css --prefix <bad>` rejects invalid prefixes with exit code `2`.
  - Pure library APIs (`emit_static_css_bundle`, `emit_theme_css_with_prefix`) sanitize invalid inputs back to `"bui"` and expose `bloodui.themes.is_valid_css_prefix(prefix)`.
- **Rewrite scope:** Every `--bui-*` declaration and `var(--bui-*)` reference is rewritten to `--<prefix>-*` / `var(--<prefix>-*)`. Component class names (`.bui-*`) stay unchanged so HTML markup remains portable.

---

## Built-In WCAG 2.2 AA Presets (7)

| Preset (`--preset`) | `pub const` | Default Mode | Light `bg` / `accent` | Dark `bg` / `accent` | Display Font |
| --- | --- | --- | --- | --- | --- |
| `paper` | `PAPER_CSS_BUNDLE` | `light` | `#FAF8F4` / `#1D4ED8` | `#0F1420` / `#60A5FA` | Newsreader |
| `obsidian` | `OBSIDIAN_CSS_BUNDLE` | `dark` | `#F7F7F5` / `#F59E0B` | `#0B0C10` / `#F59E0B` | Space Grotesk |
| `forest` | `FOREST_CSS_BUNDLE` | `light` | `#F5F6F1` / `#1F5E48` | `#101713` / `#59C199` | Fraunces |
| `amber` | `AMBER_CSS_BUNDLE` | `dark` | `#F7F7F5` / `#F59E0B` | `#0B0C10` / `#F59E0B` | Space Grotesk |
| `terracotta` | `TERRACOTTA_CSS_BUNDLE` | `light` | `#FAF7F2` / `#D95D39` | `#171614` / `#E26D4B` | Fraunces |
| `coral` | `CORAL_CSS_BUNDLE` | `light` | `#FCFBF9` / `#FF4D2E` | `#0E0E10` / `#FF5C3E` | Syne |
| `cobalt` | `COBALT_CSS_BUNDLE` | `light` | `#F8FAFC` / `#2563EB` | `#0F172A` / `#3B82F6` | Satoshi |

---

## Stable `.bui-*` Class Families

Embedded vanilla-JS SPAs can rely on these semantic class families included in every full bundle (`COMPONENT_CSS_BUNDLE`):

| Family | Classes & Accessibility Invariants |
| --- | --- |
| **App Shell & Layout** | `.bui-container`, `.bui-stack`, `.bui-cluster`, `.bui-skip`, `.bui-app-header`, `.bui-app-nav`, `.bui-app-main`, `.bui-macos` (macOS titlebar drag/no-drag safe insets), `.bui-navbar`, `.bui-navbar-inner`, `.bui-brand`, `.bui-nav`, `.bui-nav-link`, `.bui-nav-toggle`, `.bui-nav-actions`, `.bui-footer`, `.bui-footer-grid`, `.bui-footer-legal`, `.bui-muted`, `.bui-mono` |
| **Buttons & Focus** | `.bui-btn`, `.bui-btn--primary`, `.bui-btn--secondary`, `.bui-btn--ghost`, `.bui-btn--danger`, `.bui-btn--sm`, `.bui-btn--lg`, `.bui-tap`; enforces `min-height: 44px; min-width: 44px`, `[aria-busy="true"]` double-click lock, `[aria-disabled="true"]` keyboard-focusable disabled state, and `2px solid var(--bui-focus-ring)` `:focus-visible` rings |
| **Badges, Alerts, Toasts & Avatars** | `.bui-badge` (`--neutral`, `--accent`, `--secondary`, `--success`, `--warning`, `--danger`), `.bui-alert` (`--info`, `--success`, `--warning`, `--danger`, `.bui-alert-title`), `.bui-toast-region`, `.bui-toast-stack`, `.bui-toast` (`--success`, `--warning`, `--danger`), `.bui-avatar` (`--sm`, `--lg`), `.bui-empty` (`-title`, `-body`, `-actions`) |
| **Cards, Tables, KPI & Approvals** | `.bui-card`, `.bui-card--elevated`, `.bui-card-header`, `.bui-card-body`, `.bui-card-footer`, `.bui-table-wrap`, `.bui-table`, `.bui-table-num`, `.bui-kpi`, `.bui-kpi-head`, `.bui-kpi-label`, `.bui-kpi-value` (`tabular-nums`), `.bui-sparkline`, `.bui-approval`, `.bui-approval-header`, `.bui-approval-meta`, `.bui-approval-actions` |
| **Forms, Inputs & Choices** | `.bui-field`, `.bui-label`, `.bui-input`, `.bui-textarea`, `.bui-select` (16px font prevents iOS zoom, 44px height), `.bui-input-group`, `.bui-input-prefix`, `.bui-input-suffix`, `.bui-prefix`, `.bui-hint`, `.bui-error`, `.bui-money-wrap`, `.bui-money-input`, `.bui-otp-group`, `.bui-code-input`, `.bui-choice-field`, `.bui-choice-label`, `.bui-choice-hint`, `.bui-checkbox`, `.bui-checkbox-input` (supports `[data-indeterminate="true"]`), `.bui-radio`, `.bui-radio-group`, `.bui-radio-options`, `.bui-radio-input`, `.bui-switch`, `.bui-switch-input` (`forced-colors: active` safe) |
| **Dialogs, Tabs, Tooltips, Popovers & Menus** | `.bui-dialog-backdrop`, `.bui-dialog` (bottom-sheet on `<= 640px`), `.bui-dialog-header`, `.bui-dialog-body`, `.bui-dialog-footer`, `.bui-dialog-preview`, `.bui-tabs`, `.bui-tablist`, `.bui-tab`, `.bui-tabpanel`, `.bui-tooltip`, `.bui-tooltip-trigger`, `.bui-tooltip-bubble`, `.bui-popover`, `.bui-popover-panel`, `.bui-popover-header`, `.bui-popover-title`, `.bui-popover-close`, `.bui-popover-body`, `.bui-menu`, `.bui-menu-item`, `.bui-menu-divider`, `.bui-accordion`, `.bui-accordion-item`, `.bui-accordion-trigger`, `.bui-accordion-panel`, `.bui-keymap-sheet`, `.bui-keymap-list`, `.bui-kbd` |
| **Skeleton & Breadcrumb** | `.bui-skeleton-group`, `.bui-skeleton`, `.bui-skeleton--line`, `.bui-skeleton--circle`, `.bui-skeleton--card`, `.bui-breadcrumb`, `.bui-breadcrumb-list`, `.bui-breadcrumb-item`, `.bui-breadcrumb-link` (44px touch target), `.bui-breadcrumb-text`, `.bui-breadcrumb-current`, `.bui-breadcrumb-sep` |
| **Legal & Consent** | `.bui-legal`, `.bui-legal-meta`, `.bui-consent-banner`, `.bui-consent-copy`, `.bui-consent-actions` |
| **Site, Docs & Pricing** | `.bui-hero*`, `.bui-benchmarks*`, `.bui-split*`, `.bui-pricing-*`, `.bui-plan-*`, `.bui-plans*`, `.bui-price-total`, `.bui-faq*`, `.bui-waitlist*`, `.bui-docs-shell*`, `.bui-docs-sidebar`, `.bui-docs-nav-link`, `.bui-docs-content`, `.bui-docs-toc*`, `.bui-prose`, `.bui-code-block`, `.bui-code-header`, `.bui-code-copy`, `.bui-post-*`, `.bui-changelog-*` |
| **Motion & Reduced Motion** | `.bui-mo-fade`, `.bui-mo-stagger`, `.bui-mo-press`; all animations and transitions disable cleanly under `@media (prefers-reduced-motion: reduce)` and never use `transition: all` or `backdrop-filter` |
