# Changelog

All notable changes to `bloodui` are documented in this file.

## [0.1.0] - 2026-12-29

### Added
- **`bui-onboard` (`bloodui.core.render_onboard` + `emit_onboard_css` + `registry/components/onboard.blood`):** Shared WCAG 2.2 AA 3-step first-run onboarding stepper and demo workspace banner with light/dark parity, desktop/mobile layout, dismissible state, `Reset demo` / `Start blank` actions, semantic ARIA landmarks, and XSS/URL sanitization.
- **Standalone quickstart example (`examples/quickstart/`):** Copy-pasteable Blood example rendering a full accessible page with `bui-onboard`, WCAG 2.2 AA theme CSS, and progressive JS.
- **Contributor & agent kit:** Added `AGENTS.md`, `CONTRIBUTING.md`, `SECURITY.md`, and GitHub issue forms.
- **Headless primitives (`bloodui.core`, `caps: []`):** Button, badge, card, avatar, alert, empty state, form fields, select, checkbox, radio group, switch, dialog, tabs, accordion, menu, toast, popover, tooltip, skeleton, breadcrumb, KPI sparkline, plan picker, approval panel, and focus keymap.
- **WCAG 2.2 AA themes (`bloodui.themes`, `caps: []`):** 7 verified presets (`paper`, `obsidian`, `forest`, `amber`, `terracotta`, `coral`, `cobalt`), `--bui-*` / custom prefix CSS emitter, and automated light/dark contrast verification.
- **Static site & docs kit (`bloodui.site`, `caps: []`):** Page shell, navbar, hero, benchmark strip, feature split, test-mode-locked pricing grid, FAQ, docs shell, safe Markdown, RSS/Atom feeds, SEO/JSON-LD/`llms.txt`, deterministic video plates, and offline Wasm32 playground (`bloodui.wasm`).
- **Mode B selective copy CLI (`bloodui.cli`):** `list`, `init`, `add`, `css`, `preview`, `playground`, `qa`, and `bench` with compiled-in registry templates.

### Changed
- Standardized repository license to `Apache-2.0` across `LICENSE`, docs, and package defaults.
- Scrubbed hardcoded user paths from `scripts/wasm-cc.sh` and `scripts/wasm-ld.sh` in favor of portable `BLOODUI_ZIG` / `ZIG_BIN` / `$HOME` lookup.
