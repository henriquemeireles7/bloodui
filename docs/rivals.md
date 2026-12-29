# Rivals Teardown: bloodui

## 1. Verified Baseline
- **Target user & core job:** Blood developers and AI agents who need accessible, server-rendered HTML UI primitives, WCAG 2.2 AA themes, and a marketing/docs/blog/SEO site kit with zero Node/React, zero host capabilities (`caps: []`), Mode A package imports, Mode B standalone copy-in templates, and a sub-3 KB progressive JS layer.
- **Built capabilities (verified from repo, 2026-12-28, `a22588cb`):**
  - `bloodui.core` (`caps: []`): button, badge, card, avatar, alert, empty state, text input, textarea, select, contact field, OTP code input, money input, checkbox, radio group, switch, dialog (mobile sheet), tabs (`tab_after_key`), accordion, menu, toast region, anchored popover (`compute_popover_position`, `flip_placement`), tooltip (`render_tooltip`), focus scopes + context keymaps + kbd cheatsheet, data table, plan picker (default `test_mode: true`), approval panel, XSS escaping (`escape_html`, `escape_attr`, `sanitize_url`, `sanitize_css_value`), "unknown never zero" formatting (`format_metric_*`, `format_money_cents`).
  - `bloodui.themes` (`caps: []`): WCAG 2.2 AA/AAA contrast ratio verifier (96 starter pairs verified), palette audit, light/dark token parity, `Paper`/`Obsidian`/`Forest` presets, CSS variable emitters, component CSS with `prefers-reduced-motion` and 44px mobile touch targets.
  - `bloodui.site` (`caps: []`): navbar, hero, benchmark strip, feature split, pricing grid (default `test_mode: true`), FAQ, waitlist, legal footer, page shell, docs shell with sidebar + on-page TOC (`extract_toc`, `render_docs_toc`) + prev/next pagination, blog post, changelog list, copyable code block, safe markdown renderer with unique heading `id`s, OpenGraph, JSON-LD, `sitemap.xml`, `robots.txt`, `llms.txt`, offline wasm32 playground, deterministic HTML/SVG video plates.
  - `bloodui.wasm` (`caps: []`): zero-alloc fixed-arena wasm32 module (`12,230 B` gzipped, 0 JS imports); `bloodui` CLI: `list`, `init`, `add` (with embedded Mode B registry working outside a clone), `preview` (defaulting to `bloodkit.http.serve_loop`), `playground`, `qa` (via `bloodkit.visual` + `clot.lib`), `bench`; `packages/registry-parity` verifying byte-level Mode B copy-in parity across all 38 templates (`148/148` passing tests).
- **UX flows & architectural boundaries:** Pure render functions return `str` HTML; behavior relies on semantic HTML + ARIA contracts + optional `< 3,072 B` progressive JS (`3,030 B` currently); strict Layer 2 boundary (never imports `spine` or commercial apps).
- **Observed friction (verified live + downstream consumer cards):**
  - No RSS 2.0 / Atom feed renderer or public `escape_xml` (blocking `personal-henry` `cl-f60b` and `personal-indy` `cl-d9e0` from deleting local feed code).
  - `render_markdown` lacks GitHub-style admonitions (`> [!NOTE|TIP|WARNING|DANGER]`), nested inline `code`/`link` inside `**strong**`/`*em*`, an input byte cap, ASCII whitespace rejection in `sanitize_url`, plain `<pre><code>` / heading-offset options, and leaks a stray `)` on unsafe links like `[x](javascript:alert(1))` (blocking `personal-henry` `cl-f04a` and `personal-indy` `cl-30ef`).
  - Missing `skeleton` and `breadcrumb` core primitives, and live CLI dead ends for agents (`add buton` gives no suggestion, `list --kind widget` exits 0 with empty table, `add`/`init --json` rejected, skipped files omit `--force` hint, subcommand `--help` exits 2, `playground --out nested/dir` fails without creating parent directories — tracked in `cl-bbbc`, `cl-a523`).
  - Missing static CSS bundle CLI (`cl-1054`), no-flash theme switcher, static docs search, combobox/listbox, slider/stepper, drawer, fieldset/error-summary, RTL/i18n shell attributes, nested collapsible docs sidebar, API reference block, spacing/radius/shadow scale tokens, `.bui-prose` styles, and reusable app shell/stack/grid primitives.

## 2. Sixteen Competitors (8 Direct + 8 Indirect)

### Direct Competitors
1. **shadcn/ui** — Own-the-code copy-in registry and CLI DX bar that `bloodui`'s Mode B directly competes with.
2. **daisyUI** — Drop-in semantic themes and static CSS bundle ergonomics for zero-bundler apps and SPAs.
3. **Headless UI** — Compact accessible primitives whose Combobox and Listbox set the typeahead keyboard bar.
4. **Ark UI** — Framework-neutral state machines for ranged sliders and numeric steppers.
5. **React Aria Components** — Adobe's accessibility benchmark for form validation summaries, fieldsets, and progress indicators.
6. **Radix Primitives** — Composable headless overlays (drawers, collapsibles, separators) built for design systems.
7. **Pico CSS** — Classless semantic HTML typography that makes raw rendered Markdown look polished out of the box.
8. **Bootstrap** — Predictable responsive app shells, stacks, and grids that eliminate ad-hoc layout CSS.

### Indirect Competitors
1. **Hugo** — Static site generator whose deterministic RSS 2.0 / Atom feeds are the baseline for blogs and changelogs.
2. **Docusaurus** — Technical documentation standard for Markdown admonitions, clean inline parsing, and configurable code/heading rendering.
3. **Pagefind** — Zero-server static docs search index for fast keyboard-first discovery.
4. **Astro Starlight** — Accessible documentation theme with first-class RTL/i18n attributes and ordered Steps blocks.
5. **Nextra** — Hierarchical collapsible docs sidebar navigation for multi-section documentation trees.
6. **Mintlify** — Developer docs bar-setter for structured HTTP API endpoint reference blocks.
7. **VitePress** — Docs reading experience standard for active-heading TOC sync and page footer metadata ("Edit this page" / last updated).
8. **Tailwind CSS** — Consistent spacing, radius, and shadow design-token scales used across modern web interfaces.

## 3. Competitive Teardown & Verified Gap Analysis

### Hugo (`Indirect`)
- **What Users Love (Evidence-Backed):** Built-in deterministic RSS 2.0 and Atom XML feeds for every blog and changelog section with valid RFC 822 / RFC 3339 timestamps and `<link rel="alternate">` discovery tags (public Hugo docs).
- **Verified Gaps:** `Missing` `render_rss_feed` / `render_rss_xml`, `render_atom_feed`, `iso_date_to_rfc822`, and public `escape_xml` in `bloodui.site`; `Partial` `render_page_shell` emits OpenGraph/canonical tags but has no optional RSS/Atom `<link rel="alternate">` tag.
- **80/20 Clean-Room Adaptation:** Ship pure `caps: []` `packages/site/src/feeds.blood` with `RssChannel`, `RssItem`, `render_rss_feed`, `render_rss_xml`, `render_atom_feed`, `iso_date_to_rfc822`, public `escape_xml`, bounded item cap, strict URL sanitization, optional `feed_url`/`feed_title` on `PageShellProps`, and Mode B registry template + parity tests.
- **What NOT to Copy:** Go `html/template` syntax, taxonomy page generation, or iTunes/podcast XML namespaces.

### Docusaurus (`Indirect`)
- **What Users Love (Evidence-Backed):** Clear Markdown admonitions (`note`, `tip`, `warning`, `danger`), reliable inline formatting inside bold/italic text, and flexible heading/code rendering for embedded docs (public Docusaurus docs).
- **Verified Gaps:** `Missing` GitHub-style `> [!NOTE|TIP|WARNING|DANGER]` admonitions and `MarkdownOptions` (`plain_code`, `heading_offset`) in `packages/site/src/markdown.blood`; `Partial` `render_markdown` misses nested inline `code`/`link` inside `**strong**`/`*em*`, lacks an input byte cap, allows ASCII whitespace inside `sanitize_url`, and leaks a stray `)` on unsafe links like `[x](javascript:alert(1))`.
- **80/20 Clean-Room Adaptation:** Extend `packages/site/src/markdown.blood` + `packages/core/src/escape.blood` (and Mode B `registry/` counterparts) with `> [!NOTE|TIP|WARNING|DANGER]` mapped onto AA-verified `.bui-alert` tones, safe linear nested inline parsing inside strong/em, `128 KiB` input cap, ASCII whitespace rejection in `sanitize_url`, balanced-paren fix for unsafe links, and `MarkdownOptions` (`plain_code`, `heading_offset`) via `render_markdown_with_options`.
- **What NOT to Copy:** MDX/React runtime, Remark/Rehype plugin tree, or versioned docs directory duplication.

### shadcn/ui (`Direct`)
- **What Users Love (Evidence-Backed):** Own-the-code copy-in registry with crisp CLI feedback (helpful errors, JSON/scriptable output, non-destructive skip hints) plus everyday building blocks like `Skeleton` and `Breadcrumb` (public shadcn/ui docs & CLI).
- **Verified Gaps:** `Missing` `render_skeleton` and `render_breadcrumb` primitives in `packages/core` and `registry.json`; `Partial` `bloodui` CLI supports `list`/`init`/`add` outside a clone, but lacks did-you-mean suggestions (`add buton`), exit-2 validation on unknown `--kind`, `--json` output for `add`/`init`, `--force` hint when skipping existing files, subcommand `--help` (currently exits 2), auto `make_dir_all` on `playground --out`, and valid-preset hints in error messages.
- **80/20 Clean-Room Adaptation:** Ship pure `render_skeleton` (`aria-hidden="true"`, `prefers-reduced-motion` static fallback) and `render_breadcrumb` (`<nav aria-label="Breadcrumb">` + `aria-current="page"`) in `bloodui.core`, `bloodui.themes`, and Mode B `registry/`, plus upgrade `packages/cli` to eliminate all 7 agent/developer CLI dead ends (`cl-bbbc`, `cl-a523`).
- **What NOT to Copy:** Radix/Tailwind dependency tree, React component templates, or shadcn block marketing copy.

### daisyUI (`Direct`)
- **What Users Love (Evidence-Backed):** Instant semantic themes via one `data-theme` attribute and a single drop-in CSS stylesheet usable from plain HTML or vanilla-JS SPAs (public daisyUI docs).
- **Verified Gaps:** `Partial` `bloodui.themes` ships 3 AA-verified presets (`Paper`/`Obsidian`/`Forest`); `Missing` `bloodui css --preset <id> --out <file.css>` static CSS bundle command for embedded SPAs (`cl-1054`) and a `< 400 B` pre-paint no-flash theme switcher helper.
- **80/20 Clean-Room Adaptation:** Add `bloodui css` CLI target emitting deterministic light+dark CSS variables + component CSS with a documented `--bui-*` contract, plus `render_theme_switcher` with AA verification on every preset.
- **What NOT to Copy:** 30+ unverified novelty color palettes, daisyUI class vocabulary, or Tailwind plugin config.

### Pagefind (`Indirect`)
- **What Users Love (Evidence-Backed):** Zero-server static docs search with instant keyboard navigation and small client payload (public Pagefind docs).
- **Verified Gaps:** `Missing` build-time docs search index builder and keyboard-driven search modal in `bloodui.site`.
- **80/20 Clean-Room Adaptation:** Pure `render_search_index_json(pages)` producing escaped title/heading/excerpt JSON plus a search dialog reusing `render_dialog` and `focus_keymap` `/` shortcut while staying inside the `< 3,072 B` JS budget.
- **What NOT to Copy:** Rust WASM chunked-fragment index format or multilingual stemmer binaries.

### Headless UI (`Direct`)
- **What Users Love (Evidence-Backed):** Accessible Combobox and Listbox with typeahead filtering, `aria-activedescendant` keyboard navigation, and empty-result announcements (public Headless UI docs).
- **Verified Gaps:** `Missing` combobox and listbox primitives in `bloodui.core`; `Partial` `render_select` covers native `<select>` only.
- **80/20 Clean-Room Adaptation:** Pure `render_combobox`, `filter_options`, and `next_active_option` in `bloodui.core` with a tiny progressive JS hook staying within the `< 3,072 B` budget.
- **What NOT to Copy:** React/Vue Transition wrappers or Tailwind class hooks.

### Ark UI (`Direct`)
- **What Users Love (Evidence-Backed):** Predictable clamped state logic for sliders and numeric steppers with readable `aria-valuetext` formatting (public Ark UI docs).
- **Verified Gaps:** `Missing` range slider and numeric stepper primitives in `bloodui.core`.
- **80/20 Clean-Room Adaptation:** Native `<input type="range">` wrapper (`render_slider`) and numeric stepper (`render_number_stepper`) backed by pure `clamp_step` and existing `format_metric_*` ("unknown never zero") helpers.
- **What NOT to Copy:** Full Zag.js statechart engine or custom drag-pointer geometry.

### React Aria Components (`Direct`)
- **What Users Love (Evidence-Backed):** Rigorous form-level accessibility wiring: grouped `<fieldset>`/`<legend>`, top-of-form validation error summaries with anchor jump links, and accessible `<progress>` / `role="progressbar"` indicators (public React Aria docs).
- **Verified Gaps:** `Partial` `bloodui.core` ships checkbox, radio group, switch, text, select, OTP, contact, and money inputs; `Missing` `render_fieldset`, `render_error_summary`, and `render_progress`.
- **80/20 Clean-Room Adaptation:** Pure semantic HTML `render_fieldset`, `render_error_summary` (with `role="alert"` and safe `#id` jump links), and `render_progress` (indeterminate + determinate, unknown never shown as 0%).
- **What NOT to Copy:** React hook state models (`useX`), virtualized collection hooks, or Adobe docs copy.

### Radix Primitives (`Direct`)
- **What Users Love (Evidence-Backed):** Composable focus-managed side drawers, accessible separators, and lightweight collapsible sections (public Radix docs).
- **Verified Gaps:** `Partial` `bloodui.core` ships dialog, popover, tooltip, tabs, accordion, and menu; `Missing` side slide-over `render_drawer` and `render_separator`.
- **80/20 Clean-Room Adaptation:** `render_drawer` (left/right slide-over reusing dialog ARIA contract + Escape/backdrop close + reduced-motion transform) and semantic `render_separator` (`role="separator"`, horizontal/vertical).
- **What NOT to Copy:** Portal/Slot `asChild` composition or React context plumbing.

### Astro Starlight (`Indirect`)
- **What Users Love (Evidence-Backed):** First-class `lang`/`dir="rtl"` internationalization on page and docs shells, logical CSS properties, and visual numbered `Steps` guides (public Starlight docs).
- **Verified Gaps:** `Missing` `lang`/`dir` attributes on `PageShellProps` / `DocsShellProps`, logical CSS audit, and `render_steps` ordered guide primitive.
- **80/20 Clean-Room Adaptation:** Add defaulted `lang: str = "en"` and `dir: str = "ltr"` (sanitized to `ltr|rtl|auto`) on page shells, switch directional padding/margins in `component_css.blood` to logical CSS properties, and add `render_steps`.
- **What NOT to Copy:** Astro islands runtime, content collections schema, or i18n routing filesystem magic.

### Nextra (`Indirect`)
- **What Users Love (Evidence-Backed):** Collapsible multi-level docs sidebar groups that automatically expand the active section (public Nextra docs).
- **Verified Gaps:** `Partial` `bloodui.site` docs sidebar renders a flat link list; `Missing` nested collapsible `DocsNavGroup` sections.
- **80/20 Clean-Room Adaptation:** Pure `DocsNavGroup` rendered with zero-JS `<details>` / `<summary>`, auto-setting `open` when any child carries `active: true` (`aria-current="page"`).
- **What NOT to Copy:** Next.js App Router file-tree scanning or `_meta.json` loaders.

### Mintlify (`Indirect`)
- **What Users Love (Evidence-Backed):** Scannable HTTP API endpoint documentation blocks pairing method badge, path, parameter table, and response example (public Mintlify docs).
- **Verified Gaps:** `Missing` `render_api_endpoint` block in `bloodui.site`; `Partial` badge, data table, and copyable code block already exist.
- **80/20 Clean-Room Adaptation:** Compose `render_api_endpoint` directly from existing `render_badge`, `render_data_table`, and `render_code_block` with escaped paths and AA-verified method tones.
- **What NOT to Copy:** Hosted SaaS proxy, live API key runner, or embedded AI chat widget.

### VitePress (`Indirect`)
- **What Users Love (Evidence-Backed):** Clean docs page footer ("Edit this page" link + last-updated date) and subtle active-heading highlight in the right-hand "On this page" TOC (public VitePress docs).
- **Verified Gaps:** `Partial` `extract_toc`, `render_docs_toc`, and prev/next pagination already shipped; `Missing` optional `edit_url` / `last_updated` footer metadata in `DocsShellProps` and lightweight active-anchor sync.
- **80/20 Clean-Room Adaptation:** Add optional `edit_url` (sanitized via `sanitize_url`) and `last_updated` metadata fields to `DocsShellProps` plus optional CSS `:target` highlight (0 JS bytes required).
- **What NOT to Copy:** Vue/Vite HMR runtime or heavy `IntersectionObserver` scroll-spy bundles.

### Tailwind CSS (`Indirect`)
- **What Users Love (Evidence-Backed):** Predictable spacing, radius, and shadow token scales that eliminate magic numbers across components (public Tailwind CSS docs).
- **Verified Gaps:** `Partial` color tokens have full light/dark AA parity; `Missing` standardized `--bui-space-1..8`, `--bui-radius-*`, and `--bui-shadow-*` scale tokens plus optional CSS variable prefix for embedded frameworks (`cl-eb94`).
- **80/20 Clean-Room Adaptation:** Emit deterministic spacing/radius/shadow scale tokens in `packages/themes/src/css.blood` with parity tests and optional prefix helper.
- **What NOT to Copy:** Utility-class JIT compiler, PostCSS pipeline, or arbitrary-value class syntax.

### Pico CSS (`Direct`)
- **What Users Love (Evidence-Backed):** Readable article and documentation typography on plain semantic HTML without adding classes to every `<p>`, `<ul>`, or `<table>` (public Pico CSS docs).
- **Verified Gaps:** `Missing` scoped `.bui-prose` stylesheet in `bloodui.themes` for `render_markdown` and blog post output.
- **80/20 Clean-Room Adaptation:** Ship `emit_prose_css()` scoped strictly to `.bui-prose` using existing `--bui-*` theme tokens and AA-verified link/code/blockquote contrast.
- **What NOT to Copy:** Global classless element resets that collide with host apps or Pico variable names.

### Bootstrap (`Direct`)
- **What Users Love (Evidence-Backed):** Responsive layout primitives (app shell, stack, grid) that let teams assemble dashboards and forms without rewriting flex/grid boilerplate (public Bootstrap docs).
- **Verified Gaps:** `Partial` layout exists only inside site landing sections; `Missing` reusable `render_stack`, `render_grid`, and responsive `render_app_shell` (desktop sidebar + mobile nav, `cl-eb94`).
- **80/20 Clean-Room Adaptation:** Pure CSS-grid `render_stack`, `render_grid`, and `render_app_shell` driven by `--bui-space-*` tokens with 44px mobile touch targets and zero JS.
- **What NOT to Copy:** 12-column responsive class explosion, Sass mixins, or legacy JS plugins.

### Master Comparison Matrix
| Capability Pillar | Ours | shadcn/ui | daisyUI | Headless UI | Ark UI | React Aria | Radix | Pico | Bootstrap | Hugo | Docusaurus | Pagefind | Starlight | Nextra | Mintlify | VitePress | Tailwind |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Core forms + tooltip + TOC | Full | Full | Full | Partial | Full | Full | Full | Partial | Full | None | Partial | None | Partial | Partial | Partial | Full | None |
| RSS 2.0 & Atom feeds | Missing | None | None | None | None | None | None | None | None | Full | Partial | None | Partial | None | None | Partial | None |
| Markdown admonitions & options | Missing | None | None | None | None | None | None | None | None | Partial | Full | None | Full | Partial | Full | Full | None |
| Skeleton, breadcrumb & CLI DX | Partial | Full | Full | None | Partial | Partial | None | None | Full | None | None | None | None | None | None | None | None |
| Static CSS bundle & switcher | Partial | Partial | Full | None | None | None | None | Full | Full | None | Partial | None | Full | Partial | Partial | Full | Full |
| Static docs search | Missing | None | None | None | None | None | None | None | None | Partial | Full | Full | Full | Full | Full | Full | None |
| AA contrast + zero-cap render | Full | None | None | None | None | None | None | Partial | None | Full | None | None | None | None | None | None | Partial |

## 4. 16-Phase Clean-Room Implementation Plan

### Phase 1: Hugo (`Indirect`) — RSS 2.0 & Atom Feeds
- **Strategic Rationale:** Highest immediate leverage: directly unblocks both `personal-henry` (`cl-f60b`, deletes 363 lines) and `personal-indy` (`cl-d9e0`, deletes 120 lines) while rounding out `bloodui.site`'s SEO/discovery suite next to `sitemap.xml`, `robots.txt`, and `llms.txt`.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `escape_xml`, `iso_date_to_rfc822`, `RssChannel`, `RssItem`, `render_rss_feed`, `render_rss_xml`, `render_atom_feed`, bounded item cap, strict URL sanitization (`http://`/`https://` only), optional `feed_url`/`feed_title` `<link rel="alternate">` in `render_page_shell`. Cuts: no podcast/iTunes/media RSS extensions.
- **How We Out-Execute:** Zero-cap `caps: []` single-buffer XML emission with illegal XML 1.0 control-byte stripping, deterministic output, and byte-verified Mode B copy-in template parity.
- **Technical & UX Specification:** New `packages/site/src/feeds.blood` + `packages/site/src/feeds_tests.blood`, export `escape_xml` (reusing `seo.blood` XML escaping), add optional defaulted `feed_url`/`feed_title` on `PageShellProps` in `packages/site/src/lib.blood`, add `registry/sections/feeds.blood` + `registry.json` entry, sync embedded registry and `packages/registry-parity`.
- **Dependencies:** None.
- **Verification & Acceptance Criteria:** Valid XML 1.0 prolog, escaped `&<>'"` and stripped C0/DEL control bytes, RFC 822 date conversion (leap years, invalid-date fallback), unsafe `javascript:` item links dropped, item count bounded, `<link rel="alternate" type="application/rss+xml">` emitted when `feed_url` is set, 2 speed rounds measured on 20-item & 200-item feeds.

### Phase 2: Docusaurus (`Indirect`) — Markdown Admonitions & Consumer-Ready Markdown
- **Strategic Rationale:** Second highest leverage: directly unblocks `personal-henry` (`cl-f04a`, removes TEMP shim) and `personal-indy` (`cl-30ef`, deletes 683 lines of local markdown code) while adding docs admonitions without raw HTML.
- **Capabilities to Harvest (80/20 Scope + Cuts):** GitHub-style `> [!NOTE|TIP|WARNING|DANGER]` admonition blocks rendered via AA-verified `.bui-alert` tones; nested inline `code`/`link` inside `**strong**`/`*em*` (linear, bounded); `128 KiB` input byte cap (`MAX_MARKDOWN_BYTES`); ASCII whitespace rejection in `bloodui.core.sanitize_url`; fix stray `)` leak on unsafe links like `[x](javascript:alert(1))`; `MarkdownOptions { plain_code: bool = false, heading_offset: u64 = 0u64 }` + `render_markdown_with_options`. Cuts: no tables/footnotes/MDX in this phase.
- **How We Out-Execute:** Single-pass O(N) parser with adversarial input tests (32 KB repeated `[`/`*`/`\``), zero raw HTML passthrough, AA-verified admonition tones, and full Mode B `registry/` parity.
- **Technical & UX Specification:** Update `packages/core/src/escape.blood` (`sanitize_url`), `packages/site/src/markdown.blood`, `packages/site/src/markdown_tests.blood`, `registry/lib/escape.blood`, `registry/sections/markdown.blood`, sync embedded registry and `packages/registry-parity`.
- **Dependencies:** None.
- **Verification & Acceptance Criteria:** Admonition note/tip/warning/danger render with proper ARIA role and escaped inner markdown; unknown `[!FOO]` falls back to plain blockquote; `**Layer 0 (\`clot\`)**` renders nested `<code>`; `[x](javascript:alert(1))` emits no stray `) `; `[sp](https://e.com/a b)` neutralized; `>128 KiB` input safely capped; `plain_code` omits `.bui-code-block` copy button; `heading_offset: 1` shifts `#` -> `<h2>` (clamped at `<h6>`); 2 speed rounds measured on real docs markdown.

### Phase 3: shadcn/ui (`Direct`) — Skeleton, Breadcrumb & Agent-Friendly CLI Registry UX
- **Strategic Rationale:** Completes the core loading/navigation primitives requested across our apps while eliminating all 7 live-tested CLI dead ends (`cl-bbbc`, `cl-a523`) so fresh agents and developers succeed on the first try.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_skeleton` (line/circle/card variants, `aria-hidden="true"`, `prefers-reduced-motion` static fallback), `render_breadcrumb` (`<nav aria-label="Breadcrumb">`, `<ol>`, `aria-current="page"` on final item, sanitized links), plus CLI fixes: did-you-mean suggestion on unknown `add` item, exit 2 + valid kinds on unknown `list --kind`, `--json` output on `add`/`init`, `--force` hint when skipping existing files, subcommand `--help` exiting 0, auto `make_dir_all` on `playground --out`, and valid presets listed on `--preset` error. Cuts: no breadcrumb ellipsis dropdown menu.
- **How We Out-Execute:** Zero-JS accessible primitives registered in Mode B `registry.json` + embedded CLI registry with byte-exact parity tests and deterministic machine-readable CLI errors (`what failed / why / exact fix`).
- **Technical & UX Specification:** New `packages/core/src/skeleton_breadcrumb.blood` + tests, CSS in `packages/themes/src/component_css.blood`, `registry/components/skeleton.blood` + `registry/components/breadcrumb.blood` + `registry.json`, CLI upgrades in `packages/cli/src/{main,registry_cli,preview,cli_tests}.blood`, sync embedded registry and `packages/registry-parity`.
- **Dependencies:** None.
- **Verification & Acceptance Criteria:** ARIA/XSS tests for skeleton & breadcrumb; live compiled CLI smoke outside a clone verifying `add buton` suggestion, `list --kind widget` exit 2, `init --json` & `add skeleton --json` valid JSON, skip `--force` hint, `add --help` exit 0, `playground --out nested/dir/pg.html` auto-mkdir; 2 speed rounds measured on CLI + rendering hot paths.

### Phase 4: daisyUI (`Direct`) — Static CSS Bundle CLI & No-Flash Theme Switcher
- **Strategic Rationale:** Unblocks `freewill` (`cl-1054`) and embedded web cockpits (`bloodserver`, `bloodbot`, `decidy`) that need a single static CSS artifact and flicker-free theme toggle.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `bloodui css --preset <id> --out <file.css>` emitting deterministic light+dark variables + component CSS, plus `render_theme_switcher` with `< 400 B` pre-paint script. Cuts: no visual theme builder UI.
- **How We Out-Execute:** Every preset AA-verified at emit time; zero bundler or CSS preprocessor required.
- **Technical & UX Specification:** Add `cmd_css` in `packages/cli`, `render_theme_switcher` in `packages/themes` / `packages/site`, document `--bui-*` contract in `docs/reference.md`.
- **Dependencies:** Phase 3.
- **Verification & Acceptance Criteria:** Generated `.css` file passes syntax/contrast checks; no flash in desktop/mobile light/dark screenshots; JS budget `< 3,072 B` holds.

### Phase 5: Pagefind (`Indirect`) — Static Docs Search Index & Dialog
- **Strategic Rationale:** Once documentation passes ~20 pages, keyboard search (`/`) is the primary navigation path.
- **Capabilities to Harvest (80/20 Scope + Cuts):** Build-time `render_search_index_json` (title, headings, excerpt) + search modal reusing `render_dialog` and `focus_keymap`. Cuts: no fuzzy edit-distance ranking or multilingual stemmers.
- **How We Out-Execute:** Pure Blood index generation, zero external server, progressive JS stays `< 3,072 B`.
- **Technical & UX Specification:** New `packages/site/src/search.blood`, progressive search hook in `runtime_js.blood`.
- **Dependencies:** Phase 2.
- **Verification & Acceptance Criteria:** Escaped JSON index (no `</script>` breakout), keyboard-only search flow verified, JS budget test passes.

### Phase 6: Headless UI (`Direct`) — Combobox & Listbox
- **Strategic Rationale:** Required for searchable timezone, country, and tag pickers where native `<select>` breaks down.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_combobox`, pure `filter_options`, pure `next_active_option`, `aria-activedescendant` wiring, empty-results announcement. Cuts: no multi-select tag chips in v1.
- **How We Out-Execute:** Deterministic filtering and keyboard stepping testable purely in `caps: []` unit tests without a browser.
- **Technical & UX Specification:** New `packages/core/src/combobox.blood`, CSS in `component_css.blood`, registry template + parity tests.
- **Dependencies:** Phase 3.
- **Verification & Acceptance Criteria:** Arrow Up/Down/Enter/Escape state transitions tested, `aria-activedescendant` matches option IDs, XSS-escaped option labels.

### Phase 7: Ark UI (`Direct`) — Range Slider & Number Stepper
- **Strategic Rationale:** Settings panels and calculators in `eddy` and `decidy` need bounded numeric and range controls.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_slider` (`<input type="range">` + live readout) and `render_number_stepper` with pure `clamp_step` and `aria-valuetext`. Cuts: no dual-thumb range sliders.
- **How We Out-Execute:** Native range semantics with "unknown never zero" formatting and 44px +/- stepper buttons.
- **Technical & UX Specification:** New `packages/core/src/range.blood`, CSS in `component_css.blood`, registry entry.
- **Dependencies:** Phase 3.
- **Verification & Acceptance Criteria:** Clamp/step boundary tests, unknown value renders `"—"`, 44px mobile hit targets verified.

### Phase 8: React Aria Components (`Direct`) — Fieldset, Error Summary & Progress Bar
- **Strategic Rationale:** Multi-field forms and async workflows across commercial apps need grouped legends, accessible error jump summaries, and determinate/indeterminate progress bars.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_fieldset`, `render_error_summary` (`role="alert"` + `#field-id` jump list), `render_progress` (`role="progressbar"`). Cuts: no animated SVG circular progress ring.
- **How We Out-Execute:** Zero JS, strict `sanitize_id` anchor safety, unknown progress renders indeterminate instead of `0%`.
- **Technical & UX Specification:** Extend `packages/core/src/inputs.blood` and `controls.blood`, CSS in `component_css.blood`, registry entries.
- **Dependencies:** Phase 3.
- **Verification & Acceptance Criteria:** Error summary anchors match field IDs, unknown progress omits misleading `0%`, AA contrast verified.

### Phase 9: Radix Primitives (`Direct`) — Slide-Over Drawer & Separator
- **Strategic Rationale:** Dashboards (`yappy`, `scaly`, `decidy`) use side drawers for detail inspectors and semantic separators inside toolbars/menus.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_drawer` (left/right side sheet with backdrop + Escape close) and `render_separator` (`horizontal`/`vertical`). Cuts: no nested stacked drawers.
- **How We Out-Execute:** Reuses existing dialog ARIA contract and progressive JS close handler with zero added JS bytes.
- **Technical & UX Specification:** Add to `packages/core/src/overlays.blood`, CSS in `component_css.blood`, registry entries.
- **Dependencies:** Phase 3.
- **Verification & Acceptance Criteria:** Focus trap / Escape dismiss verified, `prefers-reduced-motion` respected, mobile full-width sheet verified.

### Phase 10: Astro Starlight (`Indirect`) — RTL/i18n Shells & Steps
- **Strategic Rationale:** Unlocks international sites and step-by-step onboarding guides with logical CSS that mirrors cleanly in RTL.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `lang` and `dir` (`ltr|rtl|auto`) on `PageShellProps` / `DocsShellProps`, logical CSS properties, `render_steps` ordered list. Cuts: no translation catalog loader.
- **How We Out-Execute:** Caps-free deterministic markup with strict `dir` allowlist validation.
- **Technical & UX Specification:** Update `packages/site/src/lib.blood`, `docs_blog.blood`, and `packages/themes/src/component_css.blood`.
- **Dependencies:** Phase 2.
- **Verification & Acceptance Criteria:** Invalid `dir` values default safely to `ltr`; `dir="rtl"` desktop/mobile screenshots mirror cleanly with 0 horizontal overflow.

### Phase 11: Nextra (`Indirect`) — Nested Collapsible Docs Sidebar
- **Strategic Rationale:** Larger documentation sites outgrow flat link lists and need grouped collapsible sections.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `DocsNavGroup` rendered as `<details>`/`<summary>`, auto-opening the active page's group with `aria-current="page"`. Cuts: no filesystem auto-discovery.
- **How We Out-Execute:** 100% native HTML `<details>`, zero JavaScript required.
- **Technical & UX Specification:** Extend `packages/site/src/docs_blog.blood` and `registry/sections/docs-shell.blood`.
- **Dependencies:** Phase 2.
- **Verification & Acceptance Criteria:** Active nested link opens its parent group, inactive groups start collapsed unless marked `default_open`.

### Phase 12: Mintlify (`Indirect`) — API Endpoint Reference Block
- **Strategic Rationale:** Open-source Blood infra repos (`bloodkit`, `bloodserver`, `bloodflows`) need clean HTTP/MCP endpoint docs.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_api_endpoint` combining HTTP method badge, escaped path, parameter table, and response code block. Cuts: no interactive "Try It" proxy.
- **How We Out-Execute:** Pure composition of existing AA-verified primitives with zero duplicated CSS.
- **Technical & UX Specification:** New `packages/site/src/api_docs.blood` + registry entry.
- **Dependencies:** Phase 2.
- **Verification & Acceptance Criteria:** Escaped path/params, AA method badges (GET/POST/PUT/DELETE), mobile horizontal-scroll table safe.

### Phase 13: VitePress (`Indirect`) — Docs Footer Metadata & Heading Active Sync
- **Strategic Rationale:** Gives docs readers freshness signals (`last_updated`) and one-click contribution links (`edit_url`).
- **Capabilities to Harvest (80/20 Scope + Cuts):** Optional `edit_url` and `last_updated` fields on `DocsShellProps` plus CSS `:target` heading highlight. Cuts: no heavy scroll-spy JS.
- **How We Out-Execute:** Zero JS bytes added; unsafe `edit_url` schemes dropped automatically.
- **Technical & UX Specification:** Extend `packages/site/src/docs_blog.blood` and `packages/themes/src/component_css.blood`.
- **Dependencies:** Phase 11.
- **Verification & Acceptance Criteria:** Unsafe `javascript:` `edit_url` omitted; `:target` highlight meets WCAG AA contrast.

### Phase 14: Tailwind CSS (`Indirect`) — Spacing/Radius/Shadow Scale Tokens & Custom Prefix
- **Strategic Rationale:** Eliminates hard-coded pixel offsets and helps `spine` (`cl-eb94`) adopt `bloodui.themes` without breaking downstream CSS variable naming.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `--bui-space-1..8`, `--bui-radius-sm|md|lg|full`, `--bui-shadow-sm|md|lg` scale tokens + optional custom CSS variable prefix helper. Cuts: no utility-class generator.
- **How We Out-Execute:** Deterministic CSS token emission with light/dark parity tests.
- **Technical & UX Specification:** Extend `packages/themes/src/css.blood` and `packages/themes/src/tokens.blood`.
- **Dependencies:** Phase 4.
- **Verification & Acceptance Criteria:** Light/dark parity test passes for all scale tokens; custom prefix sanitized against CSS injection.

### Phase 15: Pico CSS (`Direct`) — Classless `.bui-prose` Stylesheet
- **Strategic Rationale:** Makes Markdown and blog HTML look typographically crisp without decorating every element with classes.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `emit_prose_css()` scoped strictly to `.bui-prose` using Phase 14 tokens. Cuts: no global un-scoped element resets.
- **How We Out-Execute:** AA-verified contrast for prose text, links, inline code, tables, and blockquotes in both light and dark modes.
- **Technical & UX Specification:** Add `emit_prose_css` in `packages/themes/src/component_css.blood`.
- **Dependencies:** Phase 14.
- **Verification & Acceptance Criteria:** Contrast and visual QA screenshots verified at 390px and 1440px in light and dark modes.

### Phase 16: Bootstrap (`Direct`) — App Shell, Stack & Grid Layout Primitives
- **Strategic Rationale:** Consolidates repeated sidebar + mobile bottom-bar shells and flex/grid wrappers across all commercial apps (`cl-eb94`) onto shared token-backed primitives.
- **Capabilities to Harvest (80/20 Scope + Cuts):** `render_stack`, `render_grid`, and responsive `render_app_shell` (desktop sidebar + mobile bar, 44px touch targets). Cuts: no 12-column responsive class framework.
- **How We Out-Execute:** Pure CSS grid/flex backed by `--bui-space-*` tokens, zero JS required.
- **Technical & UX Specification:** New `packages/core/src/layout.blood`, CSS in `component_css.blood`, registry entries.
- **Dependencies:** Phase 14.
- **Verification & Acceptance Criteria:** Desktop 1440px sidebar and mobile 390px bottom bar render with 0 horizontal overflow and 44px tap targets.

## 5. Executive Summary & Start-Now Slice

### Phased Roadmap Table
| Phase | Competitor | Type | Core Harvest | Effort | Impact | Dependencies |
|---|---|---|---|---|---|---|
| Phase 1 | Hugo | Indirect | RSS 2.0 & Atom feeds + `escape_xml` | S | High | None |
| Phase 2 | Docusaurus | Indirect | Markdown admonitions + consumer options & fixes | M | High | None |
| Phase 3 | shadcn/ui | Direct | Skeleton, breadcrumb & agent-friendly CLI DX | M | High | None |
| Phase 4 | daisyUI | Direct | Static CSS bundle CLI & no-flash theme switcher | S | High | Phase 3 |
| Phase 5 | Pagefind | Indirect | Static docs search index & dialog | M | High | Phase 2 |
| Phase 6 | Headless UI | Direct | Combobox & listbox | L | High | Phase 3 |
| Phase 7 | Ark UI | Direct | Range slider & number stepper | M | Medium | Phase 3 |
| Phase 8 | React Aria Components | Direct | Fieldset, error summary & progress bar | S | Medium | Phase 3 |
| Phase 9 | Radix Primitives | Direct | Slide-over drawer & separator | S | Medium | Phase 3 |
| Phase 10 | Astro Starlight | Indirect | RTL/i18n shells & steps | M | Medium | Phase 2 |
| Phase 11 | Nextra | Indirect | Nested collapsible docs sidebar | S | Medium | Phase 2 |
| Phase 12 | Mintlify | Indirect | API endpoint reference block | M | Medium | Phase 2 |
| Phase 13 | VitePress | Indirect | Docs footer metadata & heading active sync | S | Low | Phase 11 |
| Phase 14 | Tailwind CSS | Indirect | Spacing/radius/shadow scale tokens & prefix | S | Medium | Phase 4 |
| Phase 15 | Pico CSS | Direct | Classless `.bui-prose` stylesheet | S | Low | Phase 14 |
| Phase 16 | Bootstrap | Direct | App shell, stack & grid layout primitives | M | Medium | Phase 14 |

### Top 3 Start-Now Slice
1. **Phase 1 (Hugo):** RSS 2.0 & Atom feeds + `escape_xml` directly unblock `personal-henry` (`cl-f60b`) and `personal-indy` (`cl-d9e0`) to delete 483 lines of duplicate local feed code.
2. **Phase 2 (Docusaurus):** Markdown admonitions + nested inline/cap/URL-whitespace/stray-paren/`MarkdownOptions` fixes directly unblock `personal-henry` (`cl-f04a`) and `personal-indy` (`cl-30ef`) to delete 683 lines of duplicate local markdown code.
3. **Phase 3 (shadcn/ui):** `render_skeleton`, `render_breadcrumb`, and agent-friendly CLI DX (`cl-bbbc`, `cl-a523`) round out core primitives and make Mode B copy-in zero-friction for fresh agents and developers.

### Assumptions & Unverified
- Competitor capabilities reflect public documentation knowledge as of 2026; live upstream release changelogs and Mintlify paid pricing tiers were not re-fetched during this audit.
- "What Users Love" summarizes documented strengths and developer adoption mechanics rather than a fresh user survey.
- Effort sizes (S/M/L) are relative engineering estimates, not timed measurements.
- Downstream line-count savings for `personal-henry` (363 lines RSS) and `personal-indy` (120 lines RSS, 683 lines markdown) are taken directly from their filed cards (`cl-f60b`, `cl-d9e0`, `cl-30ef`) and were not re-counted inside those repos.
