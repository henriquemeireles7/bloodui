# Quickstart

Get `bloodui` — the `Apache-2.0` clean-room **Pure-Blood Web & Site UI Kit** (HTML, CSS, ARIA, WCAG 2.2 AA themes, `bui-onboard` first-run onboarding, Website/Blog/Docs, and HTML/SVG video plates) — running in a Blood `0.0.23` project in under a minute. Pick **Mode A** to import versioned `caps: []` packages directly over Git, or **Mode B** to copy and own individual `.blood` files locally.

> Looking for scope details or disambiguation from Orchid's unrelated native desktop `Mail-0/BloodUI` (`blood-ui.com`)? See [Naming & Positioning](naming-positioning.md).

## Prerequisites

- Blood toolchain `0.0.23` (`blood --version`).
- Git (for Mode A package resolution).
- Optional: `bloodui` CLI binary for Mode B scaffolding, live preview, and benchmarks (see [Mode B step 0](#0-install-the-bloodui-cli-no-full-clone); no full clone needed).

---

## Mode A — Per-Package `.Git` Dependency

Mode A fetches only the package subdirectory you declare — no whole-repo clone and **zero `grants:`** because every `bloodui` library package declares `caps: []`.

### 1. Create a workspace and package manifest

`workspace.blood`:

```blood
Workspace {
    members: [
        "packages/web",
    ]
    toolchain: "0.0.23"
}
```

`packages/web/package.blood` (importing `bloodui.site` alone automatically resolves workspace siblings `bloodui.core` and `bloodui.themes` in `package.lock`):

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

If you only want headless primitives or themes without the website kit, declare them individually instead:

```blood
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
]
```

### 2. Write your first view

`packages/web/src/lib.blood`:

```blood
namespace myapp.web

pub fn render_welcome(user_name: str) -> str {
    let badge = bloodui.core.render_badge("Verified", .Success)
    let card = bloodui.core.render_card(
        .Article,
        .Neutral,
        "Welcome, ${user_name}",
        "<p>Your account is ready.</p>${badge}",
    )
    let css = bloodui.themes.emit_theme_css(.Paper)
    "<!DOCTYPE html><html lang=\"en\"><head><style>${css}</style></head><body>${card}</body></html>"
}

test "welcome page escapes untrusted names and emits theme CSS" {
    let html = render_welcome("<script>alert(1)</script>")
    assert html.contains("&lt;script&gt;alert(1)&lt;/script&gt;")
    assert !html.contains("<script>alert(1)</script>")
    assert html.contains("--bui-accent:")
}
```

### 3. Lock, typecheck, and test

```bash
blood pkg lock
blood check
blood test
```

`blood pkg lock` pins the exact commit for tag `v0.1.0` in `package.lock`. Because `bloodui.core`, `bloodui.themes`, and `bloodui.site` are pure (`caps: []`), no capability grants or sandbox exceptions are required.

---

## Mode B — Selective Copy CLI (shadcn-style Ownership)

Mode B copies only the `.blood` source files you choose directly into your repository and rewrites their `namespace` header to match your package. Use it when you want full local ownership, bespoke markup edits, or zero external dependencies.

### 0. Install the `bloodui` CLI (no full clone)

The registry templates are compiled into the CLI, so you only need `packages/` to build it. A shallow, blob-less, sparse clone downloads just that:

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/henriquemeireles7/bloodui.git
cd bloodui && git sparse-checkout set packages
mkdir -p ~/.local/bin && blood build packages/cli -o ~/.local/bin/bloodui
```

Make sure `~/.local/bin` is on your `PATH`. The binary works from **any directory** with no flags and no `BLOODUI_REGISTRY`; you can delete the clone afterwards. To pick up newer templates, `git pull` in the clone and rebuild.

Lookup order, first match wins: `--registry <dir>` > `BLOODUI_REGISTRY` > a bloodui checkout at `.`, `..`, `../..` or `../../..` > the registry built into the binary. Inside a bloodui checkout the live `registry/` files are used, so template edits show up without rebuilding.

### 1. Inspect available registry items

```bash
bloodui list
```

This prints every available primitive, theme module, and site section alongside its template dependencies.

### 2. Initialize your local UI folder

```bash
bloodui init --out ./src/ui --namespace myapp
```

`init` creates `./src/ui` with the shared base helpers (`escape`, `format`, core enums) and theme token scaffolding under `namespace myapp`.

### 3. Add only the components you need

```bash
bloodui add button dialog pricing-grid --out ./src/ui --namespace myapp
```

`bloodui add` copies the requested components plus any required sibling templates (for example, `pricing-grid` pulls `badge` and `escape` automatically if not already present) and rewrites every namespace declaration to `namespace myapp`.

### 4. Customize and verify

Open `./src/ui/button.blood` or `./src/ui/pricing-grid.blood` and edit classes, copy defaults, or layout structure directly — you own the source. Then run your normal Blood checks:

```bash
blood check
blood test
```

---

## Mode A vs. Mode B

| Criteria | Mode A (`.Git` Dependency) | Mode B (`bloodui add` CLI) |
| --- | --- | --- |
| Upgrade path | Bump `tag` in `package.blood` + `blood pkg lock` | Edit owned files directly or re-run `bloodui add` |
| External deps | Versioned in `package.lock` (`caps: []`) | Zero external UI dependencies |
| Custom markup | Styled via `--bui-*` CSS variables & custom `ThemeTokens` | Full edit access to generated HTML & ARIA |
| Best for | Fast setup, shared design system, docs/marketing sites | Bespoke brand layouts, locked-down single-repo apps |

---

## Live Preview & Benchmarks

Use the `bloodui` CLI to try checkboxes, radio groups, switches and tooltips alongside the other components. Preview the marketing sections, docs shell and Markdown in light and dark modes with the `paper`, `obsidian` and `forest` presets.

### Build a static preview bundle

```bash
bloodui preview --out ./preview-dist --preset paper --theme light
bloodui preview --out ./preview-dist-dark --preset obsidian --theme dark
bloodui preview --out ./preview-dist-forest --preset forest --theme light
```

Open `./preview-dist/index.html` in any browser to inspect desktop (`1440x900`) and mobile (`390x844`) layouts, keyboard navigation, and the theme toggle.

### Serve a live local preview

```bash
bloodui preview --serve --port 4321 --preset obsidian --theme dark
```

Visit `http://127.0.0.1:4321` to test interactive behaviors powered by the progressive JS runtime (theme persistence, code copy buttons, keyboard tabs, accordions, dialogs, and double-click busy locks).

### Run rendering benchmarks

```bash
bloodui bench --n 500
```

Measures pure-Blood HTML and CSS generation throughput over 500 iterations so you can track rendering regressions in CI or local speed rounds.

## Next Steps

- Read [Architecture](architecture.md) to understand the Layer 2 boundary, clean-room scope, and security guarantees.
- Review [Naming & Positioning](naming-positioning.md) for disambiguation from `Mail-0/BloodUI` and brand/naming options.
- Browse the full [API Reference](reference.md) for every struct, enum, and renderer.
- Copy production patterns from [Recipes](recipes.md).
