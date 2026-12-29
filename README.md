<!-- standalone-oss-split: henriquemeireles7/bloodui (Apache-2.0) from getzenyOS -->
<div align="center">

<img src="assets/bloodui-logo.svg" alt="bloodui" width="288" height="84" />

**Pure-Blood Web & Site UI Kit — accessible HTML/ARIA primitives, WCAG 2.2 AA light/dark themes, and static Website/Blog/Docs pages with zero React bloat.**

[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Blood 0.0.23](https://img.shields.io/badge/blood-0.0.23-dc1f3a.svg)](blood-toolchain.toml)
[![Layer 2](https://img.shields.io/badge/layer-2%20OSS-18181b.svg)](#architecture)
[![Zero React](https://img.shields.io/badge/js%20runtime-Zero%20React%20%3C3%20KiB-16a34a.svg)](#safety--craft-guarantees)
[![BloodPkg](https://bloodpkg.org/badge/henriquemeireles7/bloodui.svg)](https://bloodpkg.org/pkg/henriquemeireles7/bloodui/)

[Quickstart](#quickstart) · [Examples](#examples) · [Architecture](#architecture) · [Integrations](docs/INTEGRATIONS.md) · [Agent Skill](skills/bloodui/SKILL.md) · [Contributing](CONTRIBUTING.md)

<br />

<img src="assets/demo-animated.svg" alt="bloodui animated demo: bui-onboard 3-step stepper, WCAG 2.2 AA light and dark tokens, and zero-React output" width="820" />

</div>

> [!NOTE]
> **Status & Trust:** Pre-1.0 (`Apache-2.0`, zero telemetry). All library packages (`bloodui.core`, `bloodui.themes`, `bloodui.site`, `bloodui.wasm`) declare `caps: []` with verified WCAG 2.2 AA light/dark contrast (`>= 4.5:1`), strict XSS escaping, and `< 3 KiB` progressive JS. Unrelated to Orchid's native desktop `Mail-0/BloodUI` — see [Naming & Positioning](docs/naming-positioning.md).

## Quickstart

Use `bloodui` directly as standalone `caps: []` Blood packages, via [`spine`](https://github.com/henriquemeireles7/spine), or via the shadcn-style CLI ([`registry.json`](registry.json)):

```bash
# Build the CLI once (sparse clone fetches only packages/)
git clone --depth 1 --filter=blob:none --sparse https://github.com/henriquemeireles7/bloodui.git
cd bloodui && git sparse-checkout set packages
mkdir -p ~/.local/bin && blood build packages/cli -o ~/.local/bin/bloodui

# Preview all components, themes, and offline Wasm WCAG playground locally
bloodui preview --serve --port 4321 --preset paper --theme light
bloodui list --json && bloodui qa --preset paper

# Or copy only the components you want (including bui-onboard) into your own namespace
bloodui init --out ./src/ui --namespace myapp
bloodui add button dialog onboard pricing-grid --out ./src/ui --namespace myapp
```

Prefer pinned `.Git` imports? Run the standalone starter in [`examples/quickstart/`](examples/quickstart/README.md):

```bash
cd examples/quickstart && blood pkg lock && blood check && blood run > preview.html
```

**AI-Agent Prompt (1-line copy-paste):**
> `Read skills/bloodui/SKILL.md and AGENTS.md, run read-only bloodui list --json and bloodui qa --preset paper first, then build accessible WCAG 2.2 AA UI using bloodui.{core,themes,site} without weakening contrast or caps: [] purity.`

## Examples

### 1. Themed Card + Busy-Locked Button + AA Verification (`bloodui.core` + `bloodui.themes`)

```blood
pub fn render_deploy_card() -> str {
    let ok = try bloodui.themes.verify_theme_aa(bloodui.themes.preset_tokens(.Paper)) catch { _ => false }
    let btn = bloodui.core.render_button(bloodui.core.ButtonProps {
        id: "deploy-btn",
        label: if ok { "Deploy Workspace" } else { "Check Theme Tokens" },
        variant: .Primary,
        busy_lock: true,
    })
    bloodui.core.render_card(.Section, .Accent, "One-click deploy", btn)
}
```

### 2. Shared 3-Step Onboarding Stepper (`bui-onboard`)

```blood
pub fn render_first_run() -> str {
    bloodui.core.render_onboard(bloodui.core.OnboardProps {
        id: "first-run",
        heading: "Get started in 3 steps",
        demo_mode: true,
        reset_demo_href: "/?demo=reset",
        start_blank_href: "/?demo=blank",
        steps: [
            bloodui.core.OnboardStep { id: "sample", title: "Try sample workspace", state: .Done },
            bloodui.core.OnboardStep { id: "connect", title: "Connect data or stay local", state: .Current, action_label: "Settings", action_href: "/settings" },
            bloodui.core.OnboardStep { id: "action", title: "Complete 1 real action", state: .Pending, action_label: "Create", action_href: "/new" },
        ],
    })
}
```

### 3. Static HTML5 Page Shell (`bloodui.site`)

```blood
pub fn render_home(body_html: str) -> str {
    let nav = bloodui.site.render_navbar(bloodui.site.NavbarProps {
        brand: "Acme Blood",
        brand_href: "/",
        links: [bloodui.site.NavLink { label: "Docs", href: "/docs" }],
        cta_label: "Get Started",
        cta_href: "/start",
    })
    let footer = bloodui.site.render_legal_footer(bloodui.site.LegalFooterProps {
        brand: "Acme Blood", copyright: "2026 Acme Blood", license_label: "Apache-2.0",
    })
    bloodui.site.render_page_shell(
        bloodui.site.SiteMeta { site_name: "Acme Blood", base_url: "https://example.com", title: "Home", preset: .Paper, default_mode: .Light },
        nav, body_html, footer,
    )
}
```

See [`examples/README.md`](examples/README.md) and [`examples/quickstart/`](examples/quickstart/README.md) for the complete runnable starter.

## Choose Your Install Path

### Mode A — Per-Package `.Git` Dependency (Zero Repo Clone, Zero `grants:`)

Import only the package(s) you need in `package.blood` (importing `bloodui.site` automatically resolves `bloodui.core` and `bloodui.themes`):

```blood
Package {
    name: "myapp.web"
    version: "0.1.0"
    caps: []
    test_caps: []
    deps: [
        Dep {
            name: "bloodui.site",
            source: .Git { url: "https://github.com/henriquemeireles7/bloodui.git", tag: "v0.1.0", path: "packages/site" },
            caps: []
        }
    ]
}
```

### Mode B — Selective Copy CLI (shadcn-Style Ownership)

Browse [`registry.json`](registry.json) and copy individual `.blood` files into your own namespace with `bloodui init` and `bloodui add`. Lookup order: `--registry <dir>` > `BLOODUI_REGISTRY` > local checkout > templates embedded in the CLI binary.

## Architecture

`bloodui` sits at **Layer 2** of the Blood stack (`caps: []` libraries; zero imports from `spine` or downstream apps). See [Architecture](docs/architecture.md) and [Frozen Contract](CONTRACT.md) for full details.

### Repository Map

| Path | Role | Caps |
| --- | --- | --- |
| `packages/core` | `bloodui.core`: accessible primitives (`button`, `dialog`, `tabs`, `onboard` / `bui-onboard`, `popover`, `approval-panel`), XSS/URL/ID escaping, unknown-never-zero formatting | `[]` |
| `packages/themes` | `bloodui.themes`: WCAG 2.2 AA contrast & parity verifier, sanitized `--bui-*` CSS emitter, 7 presets (`paper`, `obsidian`, `forest`, `amber`, `terracotta`, `coral`, `cobalt`) | `[]` |
| `packages/site` | `bloodui.site`: HTML5 page shell, 8 landing sections, DocsShell, blog/changelog, safe Markdown, video plates, offline Wasm32 WCAG playground, SEO, `< 3 KiB` progressive JS | `[]` |
| `packages/wasm` | `bloodui.wasm`: zero-alloc fixed-arena `wasm32` module (`27,914 B` raw / `12,116 B` gzipped, 0 JS imports) exposing 13 `bui_*` functions | `[]` |
| `packages/cli` | `bloodui.cli`: `list`, `init`, `add`, `css`, static/live `preview`, single-file `playground`, `qa`, `bench`, `completions` (`bash\|zsh\|fish`, honors `NO_COLOR=1`) | host I/O |
| `schemas/` | Checked-in JSON Schema ([`schemas/registry.schema.json`](schemas/registry.schema.json)) for `registry.json` | — |
| `registry/` + `registry.json` | Copy-in Mode B component/section/theme templates verified by `packages/registry-parity` | `[]` |
| `examples/` | Runnable standalone starters ([`examples/quickstart/`](examples/quickstart/README.md)) | `std.sys.Stdio` |
| `skills/bloodui/` | AI coding-agent skill ([`SKILL.md`](skills/bloodui/SKILL.md)), paired with [`AGENTS.md`](AGENTS.md) and [`CLAUDE.md`](CLAUDE.md) | — |

## Safety & Craft Guarantees

- **XSS & Injection Defense:** `escape_html`, `escape_attr`, `sanitize_url` (blocks `javascript:`, `data:`, `vbscript:`), `sanitize_id`, `sanitize_css_value`, JSON-LD `\u003c` escaping, and zero raw HTML passthrough in `render_markdown`.
- **WCAG 2.2 AA Contrast (`>= 4.5:1`):** Verified in Blood tests across all preset token pairs in light and dark modes.
- **44px Touch Targets & Keyboard Parity:** Every interactive control meets `min-height: 44px; min-width: 44px`, keeps focus via `aria-disabled`, supports roving-tabindex tabs, and adapts dialogs and `bui-onboard` cleanly on mobile (`<= 640px`).
- **Test-Mode Pricing Lock:** Both `PlanPickerProps` and `PricingGridProps` default to `test_mode: true`, rendering an explicit test-mode notice until you opt into live billing.
- **Unknown Never Zero:** Missing metrics (`Option.None`, empty strings, `NaN`, `Infinity`) render `"—"` (`UNKNOWN_DASH`) or your explicit unknown label — never `"0"` or `"$0.00"`.

## Platform & Prerequisites

| Requirement | Supported / Pinned | Notes |
| --- | --- | --- |
| **Blood Toolchain** | `0.0.23` ([`blood-toolchain.toml`](blood-toolchain.toml)) | Required for `blood check`, `blood test`, `blood build` |
| **OS / Arch** | Linux (`x86_64`, `aarch64`), macOS (`arm64`, `x86_64`) | Pure library packages also target `wasm32-unknown-unknown` |
| **C Toolchain & Git** | Clang 16+, Git 2.30+ | Needed for native builds and `.Git` package locking |
| **Browser Runtime** | Any modern browser (no Node/npm/bundler) | Progressive enhancement is optional plain JS (`< 3 KiB`) |

## Troubleshooting & FAQ

- **Registry parity check fails after editing `packages/`:** Mirror the template change in `registry/` and `registry.json`, then run `./scripts/sync-registry-parity.sh && ./scripts/embed-registry.sh`.
- **Why does `bloodui.core` reject `std.sys.*` or `.Live` calls?** Library packages (`core`, `themes`, `site`, `wasm`) enforce `caps: []` so they run identically in pure tests, server rendering, and freestanding `wasm32`.
- **Pricing component shows a test-mode banner:** Intentional safety lock — both `PlanPickerProps` and `PricingGridProps` default to `test_mode: true` until you explicitly opt into live billing.
- **Is this related to `Mail-0/BloodUI`?** No. This is a clean-room `Apache-2.0` web/site UI kit; see [Naming & Positioning](docs/naming-positioning.md).

## Blood Ecosystem (`Apache-2.0`)

| Layer | Repository | Role |
| --- | --- | --- |
| Layer 0 | [`clot`](https://github.com/henriquemeireles7/clot) | Sub-100ms local gate, anti-cheat linter, secret scanner, issue board, and merge queue |
| Layer 1 | [`bloodkit`](https://github.com/henriquemeireles7/bloodkit) | Core runtime primitives: HTTP, SQLite WAL, MCP, Vault, Resilience, OTel, Proc, Browser, Visual |
| Layer 2 | [`bloodbot`](https://github.com/henriquemeireles7/bloodbot) | Subscription-native internal agent cockpit and autonomous engineering fleet runner |
| Layer 2 | [`freewill`](https://github.com/henriquemeireles7/freewill) | Headless decision ledger, For-You ranking, CRM, Four-Stops money locks, and telemetry |
| Layer 2 | [`openvein`](https://github.com/henriquemeireles7/openvein) | Pure-Blood LLM router and minimalist Pi agent loop for apps and local models |
| Layer 2 | [`hollyblood`](https://github.com/henriquemeireles7/hollyblood) | 100% headless video editing, BYO-key AI media generation, and 3D motion graphics |
| Layer 2 | **[`bloodui`](https://github.com/henriquemeireles7/bloodui)** | **Headless & styled UI primitives, WCAG 2.2 AA themes, and static Website/Blog/Docs kit** |
| Layer 2 | [`bloodflows`](https://github.com/henriquemeireles7/bloodflows) | Headless transactional workflow engine, 30 business blueprints, and SQLite/UI adapters |
| Layer 2 | [`bloodserver`](https://github.com/henriquemeireles7/bloodserver) | Self-hosted fleet control plane: distributed compute balancer, SSH deployer, and cleaner |
| Layer 3 | [`spine`](https://github.com/henriquemeireles7/spine) | Opinionated single-binary full-stack Blood framework composing Layers 0–2 |

## Documentation & Community

- [Quickstart](docs/quickstart.md) · [Examples](examples/README.md) · [Integrations](docs/INTEGRATIONS.md) · [Architecture](docs/architecture.md) · [API Reference](docs/reference.md) · [Static CSS Contract](docs/css-contract.md) · [Recipes](docs/recipes.md) · [Wasm32 Playground](docs/wasm-playground.md)
- [Registry Schema](schemas/registry.schema.json) · [Frozen Contract](CONTRACT.md) · [Agent Skill](skills/bloodui/SKILL.md) · [AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md) · [Contributing](CONTRIBUTING.md) · [Code of Conduct](CODE_OF_CONDUCT.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md) · [License (Apache-2.0)](LICENSE)
