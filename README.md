# bloodui

Open-source pure-Blood **headless & styled UI library + Website/Docs Kit** (Layer 2 OSS infra, MIT licensed).

Pinned to Blood `0.0.23` (`blood-toolchain.toml`), zero Node/React/Electron runtime bloat, gated by `clot` and `bandage`.

## Packages

- `bloodui.core` (`packages/core`, `caps: []`): **Headless UI primitives** (accessible HTML/ARIA contracts, keyboard & 44px touch targets, double-click busy locks, safe form/contact/OTP/money inputs, "unknown never zero" formatting, zero forced brand styles).
- `bloodui.themes` (`packages/themes`, `caps: []`): **Styled theme layer** (WCAG 2.2 AA contrast verifier, light/dark token parity, semantic CSS variable emitter, and optional drop-in presets).
- `bloodui.site` (`packages/site`, `caps: []`): **Website, Blog & Docs Kit** (Navbar, Hero, Benchmark Strip, Feature Split, Pricing Grid with test-mode lock, FAQ, Docs Shell, Markdown renderer, OpenGraph/JSON-LD/`sitemap.xml`/`robots.txt`/`llms.txt`, and waitlist/legal blocks).

## Layer Contract

- Depends only on Blood `std`, `clot.lib` (`caps: []`), and `bloodkit` when needed.
- Never imports `bloodspine` or any private `getzeny/apps/*` package.
- Usable directly by both OSS repos (`bloodbot`, `freewill`, `decidy`, ecosystem docs) and private commercial apps (`getzeny/apps/*`, `personal-henry`, `personal-indy`) via `bloodspine`.
