# Architecture

`bloodui` (**BloodUI Web**) is a clean-room, `Apache-2.0` **Pure-Blood Web & Site UI Kit** (Layer 2 OSS infra) for Blood `0.0.23`. It targets HTML, CSS, ARIA, WCAG 2.2 AA themes, Website/Blog/Docs publishing, deterministic HTML/SVG video plates, and Wasm-compatible pure rendering — without host I/O, without Node/React toolchains, and without coupling to downstream applications.

> **Scope & Provenance:** `bloodui` is strictly a web and site UI kit and is **not affiliated with and shares zero code with** Orchid's unlicensed native desktop `Mail-0/BloodUI` (`blood-ui.com`). See [Naming & Positioning](naming-positioning.md) and [CONTRACT.md](../CONTRACT.md).

## Layer 2 OSS Boundary & Capability Purity

```text
+-------------------------------------------------------------------+
|  Downstream Apps & Layer 3 Framework (`spine`, apps)              |
|  - HTTP routing, auth, DB, brand themes, product workflows        |
+---------------------------------+---------------------------------+
                                  | depends on (caps: [])
                                  v
+-------------------------------------------------------------------+
|  Layer 2 · bloodui (Apache-2.0 OSS, Pure Rendering Libraries)     |
|                                                                   |
|  +-----------------------+     +-------------------------------+  |
|  | bloodui.core          |     | bloodui.themes                |  |
|  | caps: []              |     | caps: []                      |  |
|  | Headless components   |     | WCAG 2.2 AA verifier + CSS    |  |
|  | escape + format       |     | 3 presets (Paper/Obsidian/    |  |
|  +-----------+-----------+     | Forest) + custom ThemeTokens  |  |
|              |                 +---------------+---------------+  |
|              +----------------+----------------+                  |
|                               v                                   |
|                +-------------------------------+                  |
|                | bloodui.site                  |                  |
|                | caps: []                      |                  |
|                | Page shell, sections, docs,   |                  |
|                | Markdown, SEO, progressive JS |                  |
|                +-------------------------------+                  |
+-------------------------------------------------------------------+
|  Layer 1 / Layer 0 · Blood std only (no std.sys.*.Live in libs)   |
+-------------------------------------------------------------------+
```

### Non-Negotiable Boundaries

1. **Zero capabilities in library packages:** `bloodui.core`, `bloodui.themes`, and `bloodui.site` declare `caps: []` and `test_caps: []`. They never instantiate `std.sys.*.Live` providers (no filesystem, network, env, or clock access).
2. **Strict downstream isolation:** `bloodui` never imports `spine` or any private commercial application. Dependencies flow strictly downward toward Blood `std`.
3. **Isolated CLI host I/O:** Host I/O (writing scaffolded files, serving local preview HTTP, timing benchmarks) lives exclusively in `bloodui.cli`, keeping library imports 100% deterministic and side-effect free.
4. **Clean-room web & site scope:** Every primitive and layout module (including keyboard focus-ring routing, context keymaps, viewport-clamped anchored popovers, and HTML/SVG video plates) is 100% clean-room pure Blood scoped to HTML/CSS/ARIA/SVG/Wasm. Zero code is copied from Orchid's unlicensed native desktop `Mail-0/BloodUI` (`blood-ui.com`) or any other unlicensed/proprietary source. See [Naming & Positioning](naming-positioning.md).

---

## Three-Package Separation: Headless -> Styled -> Site

### 1. `bloodui.core` — Headless Contracts Only

`bloodui.core` owns semantic HTML structure, ARIA wiring, escaping, and formatting. It contains **zero colors, zero fonts, and zero CSS**:

- **Stable hooks:** Every primitive emits predictable `.bui-*` class names and `data-*` state attributes (`data-tone`, `data-status`, `data-bui-busy-lock`, `data-bui-tabs`, `data-bui-dialog`, `data-test-mode`).
- **Focus-preserving disabled state:** `render_button` emits `aria-disabled="true"` (and optional `aria-describedby` pointing to `disabled_reason`) instead of native `disabled`, preserving keyboard discoverability for screen-reader users.
- **Input safety invariants:** `ContactField` locks `type`, `inputmode`, `autocomplete`, `spellcheck="false"`, and `autocapitalize="none"` per `ContactPurpose`; `CodeInput` uses a single `inputmode="numeric"` `autocomplete="one-time-code"` input (never split 6-box traps); `MoneyInput` uses `inputmode="decimal"` with an `aria-hidden` currency prefix.
- **Unknown never zero:** `format_metric_i64`, `format_metric_f64`, `format_percent`, `format_money_cents`, `DataTable`, and `ApprovalPanel` render `"—"` (`UNKNOWN_DASH`) or an explicit `unknown_label` for `.None`, empty cells, `NaN`, or `Infinity`.

### 2. `bloodui.themes` — Verified Tokens & Responsive Stylesheet

`bloodui.themes` provides the styled layer via CSS custom properties (`--bui-*`) and a pure-Blood WCAG 2.2 contrast engine:

- **Token parity:** Every `ThemeTokens` defines both `light` and `dark` `ThemePalette` structs (18 `#RRGGBB` semantic color tokens each) plus typography, border radii, and shadows. `verify_token_parity` ensures all 36 colors are strict `#RRGGBB`, all metadata is non-empty, and `relative_luminance(light.bg) > relative_luminance(dark.bg)`.
- **WCAG 2.2 AA contrast audit:** `audit_palette_aa` checks 16 semantic foreground/background pairs per palette against `>= 4.5:1` (`text`, `text_muted`, `accent_text` across `bg`/`surface`/`surface_elevated`; `accent_ink/accent`, `accent_secondary_ink/accent_secondary`, `success_ink/success`, `warning_ink/warning`, `danger_ink/danger`, and `focus_ring` on `bg`/`surface`). All 3 starter presets (`Paper`, `Obsidian`, `Forest`) pass all **96 pairs** (16 x 2 modes x 3 presets).
- **Responsive & accessible CSS:** `emit_theme_vars_css` emits `:root`, `[data-theme="light"]`, `[data-theme="dark"]`, and `@media (prefers-color-scheme: dark)` blocks. `emit_component_css` enforces `44px` minimum touch targets, `16px` input font size (preventing mobile zoom), responsive stacking at `<= 900px`, mobile bottom-sheet dialogs with `safe-area-inset-bottom` at `<= 640px`, and `@media (prefers-reduced-motion: reduce)`.

### 3. `bloodui.site` — Composition Layer for Web, Blog & Docs

`bloodui.site` composes `bloodui.core` and `bloodui.themes` into production page blocks:

- `render_page_shell` assembles `<!DOCTYPE html>`, `<html lang="en" data-theme="...">`, `<meta>` + OpenGraph + Twitter Card + `<link rel="canonical">`, JSON-LD `<script type="application/ld+json">`, inline theme CSS, skip-to-main link (`#bui-main`), `<main>`, and the inline progressive JS runtime.
- Landing sections (`Navbar`, `Hero`, `BenchmarkStrip`, `FeatureSplit`, `PricingGrid`, `Faq`, `WaitlistBlock`, `LegalFooter`) reuse core primitives (`render_badge`, `render_accordion`, `render_contact_field`, `render_button`) instead of duplicating markup or escaping logic.
- Docs & publishing (`DocsShell`, `render_code_block`, `render_changelog_list`, `render_blog_post`, `render_markdown`) and discovery outputs (`render_sitemap_xml`, `render_robots_txt`, `render_llms_txt`) run purely on strings and structs.

---

## Mode B Registry & Template Dependency Graph

When using Mode B (`bloodui init` / `bloodui add`), the CLI resolves components through a static dependency graph:

```text
  escape + format + core types (installed by `bloodui init`)
        |
        +---> button, badge, card, avatar, alert, empty-state
        +---> text-input, textarea, select, contact-field, code-input, money-input
        +---> dialog, tabs, accordion, menu, toast-region
        +---> data-table, plan-picker (needs badge), approval-panel (needs button, badge)
        +---> site sections:
                pricing-grid  ---> badge, escape
                faq           ---> accordion, escape
                waitlist      ---> contact-field, button, escape
                docs-shell    ---> code-block, escape
                markdown      ---> code-block, escape
```

For each requested component, `bloodui add`:
1. Computes the transitive closure of required template files.
2. Rewrites the `namespace` header to your `--namespace` flag (e.g. `namespace myapp`).
3. Writes self-contained `.blood` files into `--out`, skipping files already present unless updated.

---

## Progressive JS Runtime

`bloodui.site.PROGRESSIVE_JS` is a single self-invoking script (unit tests enforce a size under 3,072 UTF-8 bytes) using event delegation on `document`:

| Attribute / Selector | Behavior |
| --- | --- |
| `[data-bui-theme-toggle]` | Toggles `html[data-theme]` between `light` and `dark`, updates `aria-pressed`, persists in `localStorage['bui-theme']` |
| `[data-bui-copy-code]` | Copies `.bui-code-block pre code` via `navigator.clipboard.writeText` with 1.5 s `"Copied"` feedback |
| `[data-bui-nav-toggle]`, `[data-bui-accordion] [aria-controls]` | Toggles `aria-expanded` and target element `hidden` state |
| `[data-bui-tabs] [role="tab"]` | Activates clicked tab or navigates enabled tabs via `ArrowLeft`, `ArrowRight`, `Home`, `End` with roving `tabindex` |
| `[data-bui-dialog] [data-bui-close]` & `Escape` | Closes open modal dialogs (`hidden = true`) |
| `[data-bui-tooltip]` | Escape dismisses the hint until the next hover or focus |
| `[data-bui-busy-lock]` | Sets `aria-busy="true"` on click/submit and prevents duplicate submissions while busy |

If JavaScript is disabled or blocked, links, forms, content, and theme `prefers-color-scheme` CSS continue to work cleanly.

---

## Security Model

Every untrusted string boundary is neutralized at render time:

| Boundary | Mechanism | What It Blocks |
| --- | --- | --- |
| HTML text | `bloodui.core.escape_html` | `&`, `<`, `>`, `"`, `'` (zero-copy fast path when clean) |
| HTML attributes | `bloodui.core.escape_attr` | `&`, `<`, `>`, `"`, `'`, and `` ` `` |
| URLs (`href` / `src`) | `bloodui.core.sanitize_url` | Control bytes (`< 0x20`, `0x7F`), `javascript:`, `data:`, `vbscript:`, unknown schemes -> falls back to `"#"` |
| DOM IDs | `bloodui.core.sanitize_id` | Strips all non-`[A-Za-z0-9_-]`, falls back to `"bui-id"` |
| CSS tokens | `is_safe_hex_color`, `sanitize_css_value` | Invalid hex, values `> 256` B, `;`, `{`, `}`, `<`, `>`, `\`, `</style`, `url(`, `expression(`, `@import`, `javascript:`, `/*`, `*/` |
| JSON-LD | `render_json_ld` | Escapes `"`, `\`, control chars, plus `<` -> `\u003c`, `>` -> `\u003e`, `&` -> `\u0026` to prevent `</script>` breakout |
| Markdown | `render_markdown` | Zero raw HTML passthrough; all text escaped, link URLs passed through `sanitize_url`, code blocks escaped |
| XML / plain text | `render_sitemap_xml`, `render_robots_txt`, `render_llms_txt` | XML entity escaping (`&amp;`, `&lt;`, `&gt;`, `&quot;`, `&apos;`) and `\r`/`\n` stripping against directive injection |

> **Trusted HTML slots:** Fields explicitly suffixed with `_html` (`body_html`, `action_html`, `panel_html`, `preview_html`, `visual_html`, `content_html`, `json_ld_html`) accept pre-rendered HTML from other `bloodui` renderers. Never pass unescaped user text directly into an `_html` slot; pass it through `escape_html` or `render_markdown` first.
