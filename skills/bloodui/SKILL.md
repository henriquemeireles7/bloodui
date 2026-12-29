---
name: bloodui
description: Pure-Blood Web & Site UI Kit (Layer 2, Apache-2.0): headless HTML/ARIA primitives, WCAG 2.2 AA light/dark themes, bui-onboard 3-step onboarding stepper, static bloodui.site pages, and shadcn-style registry copy-in. Use when building web UIs, static sites/docs/blogs, or onboarding flows in Blood via spine or standalone packages.
---

# `bloodui` Agent Skill

Pure-Blood Web & Site UI Kit (`Apache-2.0`, Layer 2 OSS). Zero Node, zero React, zero bundler bloat, `< 3 KiB` progressive browser JS, and `caps: []` across all library packages (`bloodui.core`, `bloodui.themes`, `bloodui.site`, `bloodui.wasm`).

## When to Use

- **Via [`spine`](https://github.com/henriquemeireles7/spine):** Enable the `ui` module in a full-stack Blood app; `spine` re-exports `bloodui` primitives, themes, and site sections.
- **Standalone Mode A (`.Git` packages):** Import `bloodui.core`, `bloodui.themes`, or `bloodui.site` directly in `package.blood` with `caps: []` and zero `grants:`.
- **Standalone Mode B (copy-paste via `registry.json`):** Own editable `.blood` component files locally with `bloodui init --out ./src/ui --namespace myapp` and `bloodui add button dialog onboard pricing-grid --out ./src/ui --namespace myapp`.

## Safe Read-Only Discovery First

Always inspect the catalog, presets, and contrast QA before editing files:

```sh
bloodui list --json
bloodui qa --preset paper
bloodui css --preset paper --vars-only
```

- Keep `--json` stdout pure single-document JSON; send diagnostics to stderr; exit `0` clean, non-zero on error. Honors `NO_COLOR=1`.
- Shell completions: `bloodui completions <bash|zsh|fish>`.
- Machine schema & editor/CI setup: [`schemas/registry.schema.json`](../../schemas/registry.schema.json) and [`docs/INTEGRATIONS.md`](../../docs/INTEGRATIONS.md).

## Key Contracts & Guardrails

1. **`bui-onboard` 3-Step Onboarding Stepper:**
   - Use `bloodui.core.render_onboard(bloodui.core.OnboardProps { ... })` for first-run flows with `demo_mode: true`, `reset_demo_href`, `start_blank_href`, and 3 `OnboardStep` items (`.Done`, `.Current`, `.Pending`).
   - Built-in progressive JS hooks handle `data-bui-onboard-dismiss` and `data-bui-theme-toggle` without extra client dependencies.
2. **WCAG 2.2 AA Light & Dark Token Rules:**
   - Every semantic token pair across all 7 presets (`paper`, `obsidian`, `forest`, `amber`, `terracotta`, `coral`, `cobalt`) MUST pass `>= 4.5:1` contrast in both `.Light` and `.Dark` modes (`bloodui.themes.verify_theme_aa`).
   - Keep `>= 44px` touch targets on interactive controls, keyboard focus via `aria-disabled` (never native `disabled` on buttons), and `prefers-reduced-motion` support.
3. **XSS, Pricing & Unknown-Never-Zero Safety:**
   - Always escape untrusted text/attributes with `escape_html` / `escape_attr`, sanitize links/IDs with `sanitize_url` / `sanitize_id`, and keep progressive JS `< 3,072` bytes.
   - Keep `PlanPickerProps` and `PricingGridProps` at `test_mode: true` by default until live checkout is explicitly approved.
   - Render missing metrics (`Option.None`, empty strings, `NaN`, `Infinity`) as `"—"` (`UNKNOWN_DASH`) — never `"0"` or `"$0.00"`.
4. **Strict Layer 2 & Capability Purity:**
   - Never import `spine` or commercial apps. Library packages (`core`, `themes`, `site`, `wasm`) MUST remain `caps: []` and `test_caps: []` with zero `std.sys.*` or `.Live` providers.

## Verify Before Finishing

```sh
blood check && blood test
./scripts/sync-registry-parity.sh --check
./scripts/embed-registry.sh --check
```

If you add or modify any component, section, or theme under `packages/`, mirror the change in `registry/` and `registry.json`, then regenerate parity and embedded templates:

```sh
./scripts/sync-registry-parity.sh && ./scripts/embed-registry.sh
```
