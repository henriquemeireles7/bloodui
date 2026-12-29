# `bloodui` 60-Second Quickstart Example

A standalone Blood `0.0.23` example that renders a complete, accessible light/dark HTML5 page with the shared **`bui-onboard`** 3-step first-run onboarding stepper + demo banner, WCAG 2.2 AA `paper` theme CSS, and `< 3 KiB` progressive JS — using pure `caps: []` library packages and zero external JS build tools.

## Run in < 60 Seconds

```sh
cd examples/quickstart
blood pkg lock
blood check
blood run > preview.html
```

Open `preview.html` in any browser to inspect:
- The `bui-onboard` demo banner (`Reset demo` / `Start blank`) and 3-step onboarding checklist.
- Built-in light/dark theme toggle (`data-bui-theme-toggle`) and dismissible onboarding card (`data-bui-onboard-dismiss`).
- WCAG 2.2 AA contrast tokens (`--bui-*`) and responsive desktop/mobile layout.

## Files

- `package.blood` — Standalone `.Git` dependency on `bloodui.site` (automatically resolves `bloodui.core` and `bloodui.themes` with `caps: []` and zero `grants:`).
- `src/main.blood` — Builds a full HTML5 page combining `render_navbar`, `render_onboard`, `render_hero`, `render_legal_footer`, and `render_page_shell`.
