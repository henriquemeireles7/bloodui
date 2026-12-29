# `bloodui` Examples

Self-contained, runnable examples demonstrating `bloodui` with zero external JS build tools and pure `caps: []` library imports.

| Example | What It Demonstrates | Run Command |
| --- | --- | --- |
| [`quickstart/`](quickstart/README.md) | Full HTML5 page shell (`bloodui.site`) + shared **`bui-onboard`** 3-step onboarding stepper + WCAG 2.2 AA `paper` light/dark theme + `< 3 KiB` progressive JS | `cd examples/quickstart && blood pkg lock && blood check && blood run > preview.html` |

## Prerequisites

- **Blood toolchain** pinned in [`../blood-toolchain.toml`](../blood-toolchain.toml) (`0.0.23`)
- **Clang 16+** and **Git 2.30+**

See [`../docs/recipes.md`](../docs/recipes.md) for additional component, docs-shell, and theme-preset patterns.
