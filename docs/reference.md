# API Reference

Every type, field, enum variant, constant, and function below is verified against `bloodui` `v0.1.0` (`packages/{core,themes,site}/src/`).

---

## `bloodui.core` (`packages/core`, `caps: []`)

### Package Helpers & Shared Types

```blood
pub fn package_name() -> str           // "bloodui.core"
pub fn version() -> str                // "0.1.0"

pub enum Tone { Neutral, Accent, Success, Warning, Danger }
pub enum HeadingLevel { H2, H3, H4 }
pub struct KeyVal { pub label: str, pub value: str }

pub fn tone_attr(tone: Tone) -> str
pub fn heading_tag(level: HeadingLevel) -> str
```

### Escaping & Sanitization

| Function | Behavior |
| --- | --- |
| `escape_html(s: str) -> str` | Escapes `&`, `<`, `>`, `"`, `'` with a zero-copy fast path for clean strings. |
| `escape_attr(s: str) -> str` | Escapes `&`, `<`, `>`, `"`, `'`, and `` ` `` for quoted HTML attributes. |
| `sanitize_url(url: str) -> str` | Allows `/...`, `#...`, `https://`, `http://`, `mailto:`, and scheme-less relative paths; blocks control bytes, `javascript:`, `data:`, `vbscript:` -> `"#"`. |
| `sanitize_id(raw: str) -> str` | Keeps ASCII `[A-Za-z0-9_-]` only; returns `"bui-id"` if empty. |

### Formatting ("Unknown Never Zero")

```blood
pub const UNKNOWN_DASH: str = "—"

pub fn format_metric_i64(val: Option<i64>, unit: str, unknown_label: str) -> str
pub fn format_metric_f64(val: Option<f64>, decimals: u64, unit: str, unknown_label: str) -> str
pub fn format_percent(val: Option<f64>, unknown_label: str) -> str
pub fn format_money_cents(cents: Option<i64>, currency_symbol: str, unknown_label: str) -> str
pub fn clean_code(typed: str, length: u64) -> str
pub fn initials_of(name: str) -> str
```

- Passing `unknown_label: ""` falls back to `UNKNOWN_DASH` (`"—"`).
- `format_metric_f64` and `format_percent` treat `.None`, `NaN`, and `Infinity` as unknown (decimals clamped to `6`).
- `format_money_cents` defaults `currency_symbol` to `"$"` when empty and formats negatives cleanly (e.g. `-$0.50`).

### Controls (Primitives 1–6)

1. **Button** — `render_button(props: ButtonProps) -> str`
   - `ButtonVariant`: `Primary`, `Secondary`, `Ghost`, `Danger`
   - `ButtonType`: `Button` (default), `Submit`, `Reset`
   - `ButtonProps`: `id: str = ""`, `label: str = ""`, `variant: ButtonVariant = .Primary`, `button_type: ButtonType = .Button`, `disabled: bool = false`, `busy: bool = false`, `busy_lock: bool = false`, `disabled_reason: str = ""`, `aria_label: str = ""`, `name: str = ""`, `value: str = ""`
   - Uses `aria-disabled="true"` (never native `disabled`), wires `aria-describedby` to `disabled_reason`, and emits `data-bui-busy-lock="true"` when `busy_lock` is set.
2. **Badge** — `render_badge(label: str, tone: Tone) -> str`
3. **Card** — `render_card(tag: CardTag, tone: Tone, heading: str, body_html: str) -> str`
   - `CardTag`: `Article`, `Section`, `Div`
4. **Avatar** — `render_avatar(name: str, img_url: str, decorative: bool) -> str`
   - Renders UTF-8-safe initials fallback (`initials_of`), sanitizes `img_url`, and uses `aria-hidden="true"` when decorative or `role="img" aria-label="..."` otherwise.
5. **Alert** — `render_alert(tone: AlertTone, title: str, message: str) -> str`
   - `AlertTone`: `Info` (`role="status"`), `Success` (`role="status"`), `Warning` (`role="alert"`), `Danger` (`role="alert"`)
6. **EmptyState** — `render_empty_state(props: EmptyStateProps) -> str`
   - `EmptyKind`: `Empty`, `Loading` (`role="status"`), `Error` (`role="alert"`)
   - `EmptyStateProps`: `kind: EmptyKind = .Empty`, `heading_level: HeadingLevel = .H2`, `title: str = ""`, `description: str = ""`, `action_html: str = ""`

### Form Inputs (Primitives 7–11)

7. **FormField (TextInput & Textarea)** — `render_text_input(props: FieldProps) -> str`, `render_textarea(props: FieldProps) -> str`
   - `FieldProps`: `id: str = ""`, `name: str = ""`, `label: str = ""`, `value: str = ""`, `placeholder: str = ""`, `input_type: str = "text"`, `hint: str = ""`, `error: str = ""`, `required: bool = false`, `rows: u64 = 4u64`
   - Allowlisted `input_type`: `text`, `email`, `password`, `search`, `url`, `tel`, `number`, `date`, `time` (others fall back to `"text"`). Wires `aria-invalid="true"`, `aria-describedby`, and `role="alert"` error text.
8. **Select** — `render_select(props: SelectProps) -> str`
   - `SelectOption`: `value: str`, `label: str`, `disabled: bool = false`
   - `SelectProps`: `id: str = ""`, `name: str = ""`, `label: str = ""`, `selected: str = ""`, `options: Vec<SelectOption> = []`, `hint: str = ""`, `error: str = ""`, `required: bool = false`
9. **ContactField** — `render_contact_field(props: ContactFieldProps) -> str`
   - `ContactPurpose`: `PersonalEmail` (`autocomplete="email"`), `SigninEmail` (`autocomplete="username"`), `InviteEmail` (`autocomplete="off"`), `Phone` (`type="tel"`, `autocomplete="tel"`)
   - `ContactFieldProps`: `id: str = ""`, `name: str = ""`, `label: str = ""`, `value: str = ""`, `placeholder: str = ""`, `purpose: ContactPurpose = .PersonalEmail`, `hint: str = ""`, `error: str = ""`, `required: bool = false`
10. **CodeInput** — `render_code_input(props: CodeInputProps) -> str`
    - `CodeInputProps`: `id: str = ""`, `name: str = ""`, `label: str = ""`, `value: str = ""`, `length: u64 = 6u64` (clamped `1..=12`), `hint: str = ""`, `error: str = ""`, `required: bool = false`
    - Single input with `inputmode="numeric"`, `autocomplete="one-time-code"`, pre-cleaned via `clean_code`.
11. **MoneyInput** — `render_money_input(props: MoneyInputProps) -> str`
    - `MoneyInputProps`: `id: str = ""`, `name: str = ""`, `label: str = ""`, `value: str = ""`, `currency: str = "USD"`, `symbol: str = "$"`, `placeholder: str = "0.00"`, `hint: str = ""`, `error: str = ""`, `required: bool = false`

### Choice Controls (`packages/core/src/choices.blood`)

Native `<input type="checkbox|radio">` controls with a visible `<label for>`, no JavaScript, and a 44px minimum row height. Every label, hint, error, value, and name is escaped; ids go through `sanitize_id`. Hint and error ids are `{id}-hint` / `{id}-error` and are referenced by `aria-describedby`; an error adds `aria-invalid="true"` and `role="alert"` text. Styled by `.bui-checkbox`, `.bui-radio`, and `.bui-switch` rules in `bloodui.themes` (`packages/themes/src/choices_css.blood`), appended by every component/theme CSS emitter.

- **Checkbox** — `render_checkbox(props: CheckboxProps) -> str`
  - `CheckboxProps`: `id: str = ""`, `name: str = ""` (defaults to the sanitized id), `label: str = ""`, `value: str = "on"`, `checked: bool = false`, `indeterminate: bool = false`, `disabled: bool = false`, `required: bool = false`, `hint: str = ""`, `error: str = ""`
  - `indeterminate: true` renders `data-indeterminate="true" aria-checked="mixed"` (drawn as a dash by CSS) and wins over `checked`. Without JS the attribute is static, so clear it server-side once the user decides.
- **Switch** — `render_switch(props: SwitchProps) -> str`
  - `SwitchProps`: `id`, `name`, `label`, `value = "on"`, `checked = false`, `disabled = false`, `required = false`, `hint`, `error`
  - A native checkbox with `role="switch"` and `aria-checked="true|false"` matching `checked`; submits like a checkbox.
- **RadioGroup** — `render_radio_group(props: RadioGroupProps) -> str`
  - `RadioOption`: `value: str`, `label: str`, `hint: str = ""` (wired to that radio via `aria-describedby`), `disabled: bool = false`
  - `RadioGroupProps`: `id: str = ""`, `name: str = ""` (defaults to the sanitized id), `label: str = ""` (rendered as the `<legend>`), `selected: str = ""`, `options: Vec<RadioOption> = []`, `hint: str = ""`, `error: str = ""`, `required: bool = false`, `disabled: bool = false`
  - Renders `<fieldset role="radiogroup">` + `<legend>`; `required` adds `aria-required="true"` on the group and `required` on each radio; `disabled` disables the whole fieldset. Option ids are index-based (`{id}-opt-0`, `{id}-opt-1`, ...) so duplicate or unsafe values never collide. Empty `selected` checks nothing; with duplicate values only the first match is checked.

### Overlays & Disclosure (Primitives 12–16)

12. **Dialog** — `render_dialog(props: DialogProps) -> str`
    - `DialogProps`: `id: str = "dialog"`, `title: str = ""`, `body_html: str = ""`, `open: bool = false`, `mobile_sheet: bool = true`, `close_label: str = "Close"`
    - Returns `""` when `open: false`; renders `role="dialog" aria-modal="true"` with named Close button last in DOM order.
13. **Tabs** — `render_tabs(props: TabsProps) -> str`, `tab_after_key(ids: [str], current: str, key: str) -> Option<str>`
    - `TabItem`: `id: str`, `label: str`, `panel_html: str`, `disabled: bool = false`
    - `TabsProps`: `id: str = "tabs"`, `label: str = ""`, `active_id: str = ""`, `tabs: Vec<TabItem> = []`
    - Falls back to first enabled tab when `active_id` is missing or disabled; `tab_after_key` handles `ArrowLeft`, `ArrowRight`, `Home`, `End`.
14. **Accordion** — `render_accordion(id: str, items: [AccordionItem]) -> str`
    - `AccordionItem`: `id: str`, `title: str`, `body_html: str`, `open: bool = false`
15. **Menu** — `render_menu(props: MenuProps) -> str`
    - `MenuItem`: `id: str = ""`, `label: str = ""`, `disabled: bool = false`, `separator: bool = false`, `danger: bool = false`
    - `MenuProps`: `id: str = "menu"`, `trigger_label: str = "Menu"`, `open: bool = false`, `items: Vec<MenuItem> = []`
16. **ToastRegion** — `MAX_TOASTS: u64 = 3u64`, `add_toast(existing: [ToastItem], next: ToastItem) -> Vec<ToastItem>`, `render_toast_region(toasts: [ToastItem]) -> str`
    - `ToastItem`: `id: str`, `message: str`, `tone: Tone = .Neutral`
    - `add_toast` evicts the oldest non-`.Danger` toast before evicting a `.Danger` toast. Always mounts both `role="alert"` and `role="status"` regions.

### Commerce, Data & Approvals (Primitives 17–19)

17. **DataTable** — `render_data_table(props: DataTableProps) -> str`
    - `SortDir`: `None`, `Asc`, `Desc`
    - `TableColumn`: `key: str`, `label: str`, `sort: SortDir = .None`, `numeric: bool = false`
    - `TableRow`: `id: str = ""`, `cells: Vec<str> = []`
    - `DataTableProps`: `caption: str = ""`, `columns: Vec<TableColumn> = []`, `rows: Vec<TableRow> = []`, `empty_message: str = "No rows yet."`
    - Empty cells render `UNKNOWN_DASH` (`"—"`).
18. **PlanPicker** — `render_plan_picker(props: PlanPickerProps) -> str`
    - `PlanOption`: `id: str`, `name: str`, `total: str`, `equivalent: str = ""`, `badge: str = ""`, `selected: bool = false`
    - `PlanPickerProps`: `id: str = "plan-picker"`, `name: str = "plan"`, `legend: str = "Choose a plan"`, `plans: Vec<PlanOption> = []`, `terms: str = ""`, `test_mode: bool = true`
19. **ApprovalPanel** — `render_approval_panel(props: ApprovalPanelProps) -> str`
    - `ApprovalStatus`: `Waiting`, `Approved`, `Rejected`
    - `ApprovalPanelProps`: `id: str = "approval"`, `title: str = ""`, `summary: str = ""`, `status: ApprovalStatus = .Waiting`, `details: Vec<KeyVal> = []`, `error: str = ""`, `approve_label: str = "Approve"`, `reject_label: str = "Reject"`, `busy_action: str = ""`
    - Renders busy-locked Approve/Reject actions only when `status == .Waiting`.

### Keyboard Focus-Ring Routing, Context Keymaps & Popovers (Wave 2 — Clean-Room `caps: []`)

20. **FocusRing & Context Keymaps** (`packages/core/src/focus_keymap.blood`):
    - `FocusDirection`: `Next`, `Prev`, `First`, `Last`
    - `FocusNode { id, group = "", disabled = false, hidden = false, tab_index = 0 }`, `FocusRing { id, nodes, trap = true, restore_id = "" }`
    - `is_node_focusable(node) -> bool`, `next_focus_id(ring, current_id, dir) -> Option<str>`, `focus_group_ids(ring, group) -> Vec<str>`, `render_focus_scope_attrs(ring) -> str`
    - `KeyCombo { key, ctrl, alt, shift, meta }`, `KeyBinding { context = "global", combo, action, label, enabled = true, prevent_default = true }`, `KeyEvent { key, ctrl, alt, shift, meta, in_editable = false }`
    - `normalize_key_name(raw) -> str`, `key_combo_matches(combo, evt) -> bool`, `format_key_combo(combo) -> str`, `resolve_keymap(bindings, active_contexts, evt) -> Option<KeyBinding>` (blocks unmodified plain keys inside editable inputs), `render_kbd_shortcut(combo) -> str`, `render_keymap_cheatsheet(id, title, bindings) -> str`
21. **Anchored Popover** (`packages/core/src/popover.blood`):
    - `PopoverPlacement`: `BottomStart`, `BottomCenter`, `BottomEnd`, `TopStart`, `TopCenter`, `TopEnd`, `RightStart`, `RightCenter`, `LeftStart`, `LeftCenter`
    - `Rect { x, y, width, height }`, `Viewport { width, height, padding = 8.0 }`, `PopoverPosition { x, y, placement, flipped, clamped, max_width, max_height }`
    - `placement_attr(p) -> str`, `flip_placement(p) -> PopoverPlacement`, `compute_popover_position(anchor, popover_w, popover_h, viewport, preferred, offset) -> PopoverPosition`
    - `PopoverProps { id, trigger_label, title = "", body_html, open = false, placement = .BottomStart, offset_px = 8, close_label = "Close" }`, `render_popover(props) -> str`

### Tooltip

`render_tooltip(TooltipProps)` connects a focusable trigger to an escaped, plain-text hint with `aria-describedby`. Use a unique `id` for repeated hints. Omitting it derives an ID from the hint text. Set `label_trigger: true` to name an icon-only trigger with `aria-labelledby`.

```blood
let hint = bloodui.core.render_tooltip(bloodui.core.TooltipProps {
    id: "contrast-tip",
    text: "Text needs 4.5:1 contrast.",
    trigger_html: bloodui.core.render_button(bloodui.core.ButtonProps {
        id: "contrast-help", label: "Contrast help",
    }),
    placement: .TopStart,
})
```

Pass only trusted HTML to `trigger_html`. Supply a single focusable element with quoted lowercase ARIA attributes, or escape plain trigger text with `escape_html`. Empty hint text leaves the trigger alone. The theme shows the hint on hover or focus. Placement uses `PopoverPlacement` and defaults to `.TopCenter`. Choose a side with room for the label near screen edges. For interactive content use a popover.

The package runtime adds Escape dismissal. The standalone `bloodui add tooltip` template includes the CSS and popover helpers. It works without scripts for hover and focus.

---

## `bloodui.themes` (`packages/themes`, `caps: []`)

### Presets & Token Types

```blood
pub fn package_name() -> str           // "bloodui.themes"
pub fn version() -> str                // "0.1.0"

pub enum ThemeMode { Light, Dark }
pub enum ThemePresetId { Paper, Obsidian, Forest }

pub struct ThemePalette {
    pub bg: str, pub surface: str, pub surface_elevated: str, pub border: str,
    pub text: str, pub text_muted: str,
    pub accent: str, pub accent_ink: str, pub accent_text: str,
    pub accent_secondary: str, pub accent_secondary_ink: str,
    pub success: str, pub success_ink: str,
    pub warning: str, pub warning_ink: str,
    pub danger: str, pub danger_ink: str,
    pub focus_ring: str,
}

pub struct ThemeTokens {
    pub id: str, pub display_name: str, pub default_mode: ThemeMode,
    pub font_display: str, pub font_body: str, pub font_mono: str,
    pub radius_sm: str, pub radius_md: str, pub radius_lg: str,
    pub shadow_sm: str, pub shadow_md: str,
    pub light: ThemePalette, pub dark: ThemePalette,
}

pub fn preset_tokens(id: ThemePresetId) -> ThemeTokens
pub fn preset_by_name(name: str) -> Option<ThemePresetId>
pub fn all_preset_ids() -> Vec<ThemePresetId>
pub fn palette_for(tokens: ThemeTokens, mode: ThemeMode) -> ThemePalette
```

### WCAG 2.2 AA Contrast & Parity Verifier

```blood
pub struct Rgb { pub r: u8, pub g: u8, pub b: u8 }
pub struct ContrastFailure {
    pub pair: str, pub fg: str, pub bg: str, pub ratio: f64, pub required: f64,
}

pub fn parse_hex_rgb(hex: str) -> Rgb fails { std.Malformed }
pub fn srgb_channel_linear(c: u8) -> f64
pub fn relative_luminance(hex: str) -> f64 fails { std.Malformed }
pub fn contrast_ratio(fg_hex: str, bg_hex: str) -> f64 fails { std.Malformed }
pub fn meets_aa_normal(fg_hex: str, bg_hex: str) -> bool fails { std.Malformed }   // >= 4.5:1
pub fn meets_aa_large(fg_hex: str, bg_hex: str) -> bool fails { std.Malformed }    // >= 3.0:1
pub fn meets_aaa_normal(fg_hex: str, bg_hex: str) -> bool fails { std.Malformed }  // >= 7.0:1
pub fn audit_palette_aa(p: ThemePalette) -> Vec<ContrastFailure> fails { std.Malformed }
pub fn verify_palette_aa(p: ThemePalette) -> bool fails { std.Malformed }
pub fn verify_theme_aa(t: ThemeTokens) -> bool fails { std.Malformed }
pub fn verify_token_parity(t: ThemeTokens) -> bool
```

### Sanitized CSS Emitter

```blood
pub fn is_safe_hex_color(value: str) -> bool
pub fn sanitize_css_value(value: str, fallback: str) -> str
pub fn emit_palette_vars(p: ThemePalette) -> str
pub fn emit_theme_vars_css(t: ThemeTokens) -> str
pub fn emit_component_css() -> str
pub fn emit_custom_theme_css(t: ThemeTokens) -> str
pub fn emit_theme_css(preset: ThemePresetId) -> str
```

---

## `bloodui.site` (`packages/site`, `caps: []`)

### Page Shell & Navigation

```blood
pub fn package_name() -> str           // "bloodui.site"
pub fn version() -> str                // "0.1.0"

pub struct NavLink { pub label: str, pub href: str, pub active: bool = false }
pub struct SiteMeta {
    pub site_name: str = "", pub base_url: str = "", pub title: str = "",
    pub description: str = "", pub og_image: str = "", pub canonical_path: str = "/",
    pub author: str = "", pub twitter_handle: str = "",
    pub preset: bloodui.themes.ThemePresetId = .Paper,
    pub default_mode: bloodui.themes.ThemeMode = .Light,
    pub json_ld_html: str = "",
}

pub fn render_page_shell(meta: SiteMeta, nav_html: str, body_html: str, footer_html: str) -> str
```

### Landing & Marketing Sections

| Renderer | Props & Item Structs |
| --- | --- |
| `render_navbar(props: NavbarProps) -> str` | `NavbarProps { id, brand, brand_href, links: Vec<NavLink>, cta_label, cta_href, show_theme_toggle, dark_mode }` |
| `render_hero(props: HeroProps) -> str` | `HeroProps { eyebrow, title, subtitle, primary_cta_label, primary_cta_href, secondary_cta_label, secondary_cta_href, preview_html }` |
| `render_benchmark_strip(metrics: [BenchmarkMetric]) -> str` | `BenchmarkMetric { label, value: Option<str> = .None, delta, note }` |
| `render_feature_split(props: FeatureSplitProps) -> str` | `FeatureSplitProps { heading, subheading, items: Vec<FeatureItem> }`; `FeatureItem { eyebrow, title, description, bullets: Vec<str>, visual_html }` |
| `render_pricing_grid(props: PricingGridProps) -> str` | `PricingGridProps { heading, subheading, tiers: Vec<PricingTier>, terms, test_mode = true }`; `PricingTier { id, name, price_total, price_equiv, summary, features: Vec<str>, cta_label, cta_href, highlighted, badge }` |
| `render_faq(id: str, heading: str, items: [FaqItem]) -> str` | `FaqItem { id, question, answer, open = false }` |
| `render_waitlist_block(props: WaitlistProps) -> str` | `WaitlistProps { id, heading, description, action, email_label, email_placeholder, submit_label, privacy_note }` |
| `render_legal_footer(props: LegalFooterProps) -> str` | `LegalFooterProps { brand, tagline, copyright, columns: Vec<FooterColumn>, privacy_href, terms_href, license_label, license_href }`; `FooterColumn { heading, links: Vec<NavLink> }` |

### Docs, Blog, Changelog & Safe Markdown

```blood
pub struct DocsNavLink { pub label: str, pub href: str, pub active: bool = false }
pub struct DocsNavGroup { pub title: str, pub links: Vec<DocsNavLink> = [] }
pub struct DocsShellProps {
    pub title: str = "", pub subtitle: str = "", pub groups: Vec<DocsNavGroup> = [],
    pub content_html: str = "", pub prev: Option<DocsNavLink> = .None, pub next: Option<DocsNavLink> = .None,
    pub toc: Vec<TocEntry> = [], pub toc_label: str = "",   // empty toc => markup identical to before
}
pub struct TocEntry { pub level: u64, pub text: str, pub id: str }
pub struct PostEntry {
    pub slug: str, pub title: str, pub date: str, pub version_tag: str = "",
    pub summary: str = "", pub tags: Vec<str> = [], pub body_html: str = "",
}

pub fn render_docs_shell(props: DocsShellProps) -> str
pub fn render_code_block(lang: str, code: str) -> str
pub fn render_changelog_list(heading: str, entries: [PostEntry]) -> str
pub fn render_blog_post(entry: PostEntry) -> str
pub fn render_markdown(md: str) -> str
pub fn extract_toc(md: str) -> Vec<TocEntry>
pub fn render_docs_toc(entries: [TocEntry], heading_label: str) -> str
```

**Heading anchors.** `render_markdown` gives every heading an `id` built from its plain text (inline markers and link URLs dropped, ASCII letters lowercased, digits preserved, spaces, underscores and hyphens collapsed to one `-`, other characters dropped, `bui-id` when nothing is left). Repeated ids within one document get `-1`, `-2`, ... suffixes, skipping any id already taken, so anchors are always unique.

**On-page TOC** (`packages/site/src/docs_toc.blood`). `extract_toc` returns the non-empty h2 and h3 headings outside fenced code, and its ids come from the same function `render_markdown` uses, so `href="#id"` always lands on the rendered heading (h1/h4 ids are still counted for de-duplication). `render_docs_toc` emits `<nav aria-label="…" class="bui-docs-toc">` with h3 entries nested in a sub-list under the previous h2. An h3 with no h2 before it stays at the top level. Text and label are HTML-escaped, ids are re-sanitized, an empty label falls back to "On this page", and no entries render `""`.

```blood
let md = "## Install\n\n### From Git\n\n## Usage"
let html = bloodui.site.render_docs_shell(bloodui.site.DocsShellProps {
    title: "Install",
    content_html: bloodui.site.render_markdown(md),
    toc: bloodui.site.extract_toc(md),
})
```

When `toc` has entries, `render_docs_shell` adds `bui-docs-shell--toc` and renders a sticky right column (`.bui-docs-toc-rail`) at 1024px and wider, and a closed `<details class="bui-docs-toc-disclosure">` labelled by `toc_label` above the content below 1024px. CSS alone shows one of the two, so no JavaScript is needed. The styles live in `packages/themes/src/docs_toc_css.blood` and ship in `emit_component_css` / `emit_theme_css`, using only `--bui-*` tokens.

### Deterministic HTML/SVG Video Plates (`packages/site/src/video_plates.blood`)

Frame-pure, zero-animation-jitter plates with alpha-overlay support (built for headless capture and `hollyblood` compositing):

```blood
pub enum VideoAspect { Landscape16x9, Vertical9x16, Square1x1 }
pub struct PlateCanvas {
    pub width: u64 = 1920u64, pub height: u64 = 1080u64, pub safe_margin_px: u64 = 72u64,
    pub transparent_bg: bool = true, pub preset: bloodui.themes.ThemePresetId = .Obsidian,
    pub mode: bloodui.themes.ThemeMode = .Dark,
}
pub struct PlateFrame { pub frame: u64 = 0u64, pub fps: u64 = 30u64, pub progress_pct: f64 = 100.0 }

pub fn plate_canvas_for(aspect: VideoAspect, transparent_bg: bool) -> PlateCanvas
pub fn clamp_progress_pct(raw: f64) -> f64
pub fn plate_timecode_ms(pf: PlateFrame) -> u64
pub fn render_video_plate_document(canvas: PlateCanvas, inner_html: str) -> str
pub fn render_title_card_plate(canvas: PlateCanvas, pf: PlateFrame, props: TitleCardPlateProps) -> str
pub fn render_lower_third_plate(canvas: PlateCanvas, pf: PlateFrame, props: LowerThirdPlateProps) -> str
pub fn render_stat_callout_plate(canvas: PlateCanvas, pf: PlateFrame, props: StatCalloutPlateProps) -> str
pub fn render_code_card_plate(canvas: PlateCanvas, pf: PlateFrame, props: CodeCardPlateProps) -> str
pub fn render_svg_plate_overlay(canvas: PlateCanvas, pf: PlateFrame, badge: str, title: str, subtitle: str) -> str
```

### SEO, Discovery & Progressive JS

```blood
pub struct OpenGraphMeta {
    pub title: str = "", pub description: str = "", pub og_type: str = "website",
    pub url: str = "", pub image: str = "", pub site_name: str = "",
    pub twitter_card: str = "summary_large_image", pub twitter_handle: str = "",
}
pub struct JsonLdDoc {
    pub schema_type: str = "WebPage", pub name: str = "", pub description: str = "",
    pub url: str = "", pub image: str = "", pub author: str = "", pub date_published: str = "",
}
pub struct SitemapEntry { pub loc: str, pub lastmod: str = "", pub changefreq: str = "", pub priority: str = "" }
pub struct RobotsConfig {
    pub user_agent: str = "*", pub allow_paths: Vec<str> = [],
    pub disallow_paths: Vec<str> = [], pub sitemap_url: str = "",
}
pub struct LlmsDocLink { pub title: str, pub url: str, pub summary: str = "" }
pub struct LlmsTxtConfig {
    pub project_name: str, pub tagline: str = "", pub overview: str = "", pub links: Vec<LlmsDocLink> = [],
}

pub fn render_open_graph_tags(og: OpenGraphMeta) -> str
pub fn render_json_ld(doc: JsonLdDoc) -> str
pub fn render_sitemap_xml(entries: [SitemapEntry]) -> str
pub fn render_robots_txt(cfg: RobotsConfig) -> str
pub fn render_llms_txt(cfg: LlmsTxtConfig) -> str

pub const PROGRESSIVE_JS: str          // < 3 KiB
pub fn render_progressive_js() -> str
pub fn progressive_js_byte_len() -> u64
```

---

## `bloodui` CLI Commands & Flags

| Command | Flags & Purpose |
| --- | --- |
| `bloodui list` | Lists all Mode B registry components, theme modules, and site sections. |
| `bloodui init --out <dir> --namespace <ns>` | Scaffolds shared core helpers (`escape`, `format`, enums) into `<dir>` under `namespace <ns>`. |
| `bloodui add <items...> --out <dir> --namespace <ns>` | Copies selected components (e.g. `button dialog pricing-grid`) plus transitive template dependencies into `<dir>` rewritten to `namespace <ns>`. |
| `bloodui preview --out <dir> --preset <name> --theme <mode>` | Generates static preview HTML (`--preset paper\|obsidian\|forest`, `--theme light\|dark`). |
| `bloodui preview --serve --port <port> [--server kit\|legacy] --preset <name> --theme <mode>` | Serves live local preview on `http://127.0.0.1:<port>` (includes `/playground`). `--server` (or env `BLOODUI_PREVIEW_SERVER`; the flag wins) picks the engine: `kit` (default, shared `bloodkit.http` server) or `legacy` (one-release fallback). Both return the same status line, `Content-Type` and body on every route; `kit` adds keep-alive plus its security headers (HTML gets the sandbox CSP, so `localStorage` theme memory and clipboard copy may be off), answers 403 to non-loopback `Host`, 400 to `Transfer-Encoding: chunked` (legacy 413), and JSON rejection bodies. |
| `bloodui playground --out <file.html> --preset <name> --theme <mode>` | Writes a single-file offline HTML WCAG contrast & component playground with embedded `bloodui.wasm` (`27,914 B` raw / `12,116 B` gzipped). |
| `bloodui bench --n <count>` | Runs rendering throughput benchmark over `<count>` iterations (e.g. `--n 500`). Includes `extract_toc_2000_lines` and `render_docs_toc_200_entries`. |
