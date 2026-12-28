# bloodui

Pure-Blood headless & styled UI primitives, WCAG 2.2 AA themes, and a Website, Blog & Docs Kit.

- **Language & License:** Blood `0.0.23` (`blood-toolchain.toml`), MIT licensed (Layer 2 OSS infra).
- **Capability Purity:** Every library package declares `caps: []` and `test_caps: []` — zero host I/O, zero `grants:` required in your workspace.
- **Zero Bloat:** No Node, no React, no bundler pipeline. Progressive client enhancement ships in **2,791 bytes (`< 3 KB`)** of plain JS.

## Choose Your Install Path

### Option A — Per-Package `.Git` Dependency (Zero Repo Clone, Auto-Updatable)

Add only the package(s) you need in your `package.blood`. Because every library package declares `caps: []`, your workspace needs **zero `grants:`**.

```blood
Package {
    name: "myapp.web"
    version: "0.1.0"
    caps: []
    test_caps: []
    deps: [
        Dep {
            name: "bloodui.core",
            source: .Git { url: "https://github.com/henriquemeireles7/bloodui.git", tag: "v0.1.0", path: "packages/core" },
            caps: []
        }
        Dep {
            name: "bloodui.themes",
            source: .Git { url: "https://github.com/henriquemeireles7/bloodui.git", tag: "v0.1.0", path: "packages/themes" },
            caps: []
        }
        Dep {
            name: "bloodui.site",
            source: .Git { url: "https://github.com/henriquemeireles7/bloodui.git", tag: "v0.1.0", path: "packages/site" },
            caps: []
        }
    ]
}
```

> **Tip:** Importing `bloodui.site` alone automatically resolves workspace siblings `bloodui.core` and `bloodui.themes` in `package.lock`, with zero `grants:` required.

Then lock and verify:

```bash
blood pkg lock && blood check && blood test
```

### Option B — Selective Copy CLI (shadcn-style File Ownership)

Prefer to own and edit every `.blood` file directly inside your repository with zero external dependencies? Scaffold only the components you need into your namespace:

```bash
bloodui list
bloodui init --out ./src/ui --namespace myapp
bloodui add button dialog pricing-grid --out ./src/ui --namespace myapp
```

### Live Preview & Benchmarks

Inspect rendered pages locally in light or dark mode across all three starter presets (`paper`, `obsidian`, `forest`), or benchmark rendering throughput:

```bash
bloodui preview --out ./preview-dist --preset paper --theme light
bloodui preview --serve --port 4321 --preset obsidian --theme dark
bloodui bench --n 500
```

## 60-Second Example

Render an accessible double-click-locked button, a WCAG 2.2 AA stylesheet, and a complete HTML5 page with OpenGraph tags, JSON-LD, skip link, and 2,791-byte progressive JS:

```blood
namespace myapp.web

pub fn render_home_page() -> str {
    let nav = bloodui.site.render_navbar(bloodui.site.NavbarProps {
        brand: "Acme Blood",
        brand_href: "/",
        links: [
            bloodui.site.NavLink { label: "Docs", href: "/docs" },
            bloodui.site.NavLink { label: "Pricing", href: "/pricing" },
        ],
        cta_label: "Get Started",
        cta_href: "/start",
    })

    let cta_btn = bloodui.core.render_button(bloodui.core.ButtonProps {
        id: "deploy-btn",
        label: "Deploy Workspace",
        variant: .Primary,
        busy_lock: true,
    })

    let body = bloodui.site.render_hero(bloodui.site.HeroProps {
        eyebrow: "Blood 0.0.23",
        title: "Ship accessible UI with zero JS bloat",
        subtitle: "Pure-Blood primitives, verified contrast, and static-first speed.",
        preview_html: bloodui.core.render_card(.Section, .Accent, "One-click deploy", cta_btn),
    })

    let footer = bloodui.site.render_legal_footer(bloodui.site.LegalFooterProps {
        brand: "Acme Blood",
        copyright: "2026 Acme Blood",
    })

    // Need raw CSS for a custom shell? Call `bloodui.themes.emit_theme_css(.Paper)`.
    bloodui.site.render_page_shell(
        bloodui.site.SiteMeta {
            site_name: "Acme Blood",
            base_url: "https://example.com",
            title: "Home",
            description: "Pure-Blood web UI powered by bloodui.",
            canonical_path: "/",
            preset: .Paper,
            default_mode: .Light,
        },
        nav,
        body,
        footer,
    )
}
```

## Packages

| Package | Path | Caps | What It Provides |
| --- | --- | --- | --- |
| `bloodui.core` | `packages/core` | `[]` | 19 headless accessible UI primitives, XSS/URL/ID escaping, unknown-never-zero formatting |
| `bloodui.themes` | `packages/themes` | `[]` | WCAG 2.2 AA contrast & parity verifier, sanitized `--bui-*` CSS emitter, 3 presets (`paper`, `obsidian`, `forest`) |
| `bloodui.site` | `packages/site` | `[]` | Page shell, 8 landing sections, DocsShell, blog/changelog, safe Markdown, SEO (`sitemap.xml`, `robots.txt`, `llms.txt`), 2,791 B progressive JS |
| `bloodui.cli` | `packages/cli` | host I/O | `list`, `init`, `add` scaffolder, static/live `preview`, and `bench` runner |

## Safety & Craft Guarantees

- **XSS & Injection Defense:** `escape_html`, `escape_attr`, `sanitize_url` (blocks `javascript:`, `data:`, `vbscript:`), `sanitize_id`, `sanitize_css_value`, JSON-LD `\u003c` escaping, and zero raw HTML passthrough in `render_markdown`.
- **WCAG 2.2 AA Contrast (`>= 4.5:1`):** Verified in Blood tests across all **96 preset token pairs** (16 pairs x 2 modes x 3 presets) plus light/dark token parity checks.
- **44px Touch Targets & Keyboard Parity:** Every interactive control meets `min-height: 44px; min-width: 44px`, keeps focus via `aria-disabled` (never native `disabled` on buttons), supports roving-tabindex tabs, and converts dialogs to bottom sheets on mobile (`<= 640px`).
- **Test-Mode Pricing Lock:** Both `PlanPickerProps` and `PricingGridProps` default to `test_mode: true`, rendering an explicit test-mode notice until you opt into live billing.
- **Unknown Never Zero:** Missing metrics (`Option.None`, empty strings, `NaN`, `Infinity`) render `"—"` (`UNKNOWN_DASH`) or your explicit unknown label — never `"0"` or `"$0.00"`.

## Documentation

- [Quickstart](docs/quickstart.md) — Mode A (`.Git` dep) & Mode B (selective copy CLI) walkthroughs + live preview.
- [Architecture](docs/architecture.md) — Layer 2 OSS boundary, headless/styled/site split, progressive JS, and security model.
- [API Reference](docs/reference.md) — Verified signatures for `bloodui.core`, `bloodui.themes`, `bloodui.site`, and CLI commands.
- [Recipes](docs/recipes.md) — Copy-pasteable SaaS landing page, docs portal, approval flow, custom AA theme, and safe dashboard patterns.
- [Frozen Contract](CONTRACT.md) — Layer wall and non-negotiable safety invariants.
