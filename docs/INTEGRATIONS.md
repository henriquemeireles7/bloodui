# `bloodui` Integrations Guide

Copy-paste setup snippets for AI coding agents, CI pipelines, shell completions, and sibling Blood ecosystem repos.

---

## Claude Code (`CLAUDE.md` / `SKILL.md`)

Add this block to your project's `CLAUDE.md` (or symlink `skills/bloodui/SKILL.md` into `.claude/skills/bloodui/SKILL.md`):

```markdown
## UI & Static Site Rules (`bloodui`)
- Load `skills/bloodui/SKILL.md` before creating or modifying HTML/ARIA components, themes, or landing pages.
- Run read-only discovery first: `bloodui list --json && bloodui qa --preset paper`.
- Keep all library packages (`bloodui.{core,themes,site,wasm}`) at `caps: []`, WCAG 2.2 AA (`>= 4.5:1` light/dark), `< 3 KiB` progressive JS, and `test_mode: true` on pricing components until live billing is approved.
- Validate registry changes with `./scripts/sync-registry-parity.sh --check && ./scripts/embed-registry.sh --check`.
```

---

## OpenAI Codex (`AGENTS.md`)

Add this section to your repository `AGENTS.md`:

```markdown
## `bloodui` Contract
1. Inspect available items with `bloodui list --json` and verify theme contrast with `bloodui qa --preset paper`.
2. Reuse `bui-onboard` (`bloodui.core.render_onboard`), semantic `--bui-*` tokens, and `bloodui.site` sections instead of writing raw HTML/CSS from scratch.
3. Escape all untrusted inputs via `escape_html` / `escape_attr` / `sanitize_url` and render missing metrics as `"—"` (`UNKNOWN_DASH`), never `"0"`.
4. Before finishing, run `blood check && blood test`.
```

---

## Cursor (`.cursor/rules/bloodui.mdc`)

Save as `.cursor/rules/bloodui.mdc`:

```markdown
---
description: Enforce bloodui WCAG 2.2 AA accessibility, caps: [] purity, and Mode B registry parity
globs: ["**/*.blood", "registry.json"]
---

- Use `bloodui.core`, `bloodui.themes`, and `bloodui.site` for all HTML/ARIA UI and static pages (zero React/Node/npm).
- Verify contrast in both light and dark modes (`verify_theme_aa`) and keep interactive controls >= 44px with `aria-disabled`.
- Keep `PlanPickerProps` and `PricingGridProps` at `test_mode: true` by default.
- Validate `registry.json` against `schemas/registry.schema.json`.
```

---

## GitHub Actions

Save as `.github/workflows/bloodui-ci.yml`:

```yaml
name: bloodui CI
on:
  push:
    branches: [main]
  pull_request:

jobs:
  verify:
    runs-on: ubuntu-latest
    env:
      NO_COLOR: "1"
    steps:
      - uses: actions/checkout@v4
      - name: Check & test all bloodui packages
        run: |
          blood check
          blood test
      - name: Verify registry parity & embedded CLI templates
        run: |
          ./scripts/sync-registry-parity.sh --check
          ./scripts/embed-registry.sh --check
      - name: Run WCAG 2.2 AA contrast QA
        run: |
          blood build packages/cli -o /tmp/bloodui
          /tmp/bloodui qa --preset paper
```

---

## Sibling Blood Repos (`clot`, `bloodbot`, `spine`)

### With `clot` (Layer 0 Gate)

Run `clot check` alongside `bloodui` parity checks before committing:

```sh
clot check . --strict
blood check && blood test
./scripts/sync-registry-parity.sh --check && ./scripts/embed-registry.sh --check
```

### With `bloodbot` (Agent Fleet & Kanban)

Include read-only discovery and schema paths in worker card prompts:

```sh
NO_COLOR=1 bloodui list --json
NO_COLOR=1 bloodui qa --preset paper
```

### With `spine` (Layer 3 Full-Stack Framework)

Enable `bloodui` automatically inside any `spine` app (`site`, `desktop`, `saas`, `ai` profiles):

```sh
spine new acme-site --name "Acme Site" --profile site --out /tmp/acme-site
# Or add UI to an existing tool/media app:
spine add ui --dir /tmp/acme-app
```

Or import directly in `package.blood` (Mode A, `caps: []`):

```blood
Dep {
    name: "bloodui.site",
    source: .Git { url: "https://github.com/henriquemeireles7/bloodui.git", tag: "v0.1.0", path: "packages/site" },
    caps: []
}
```

---

## Shell Completions & `NO_COLOR=1`

Generate tab completions for your shell:

```sh
# Bash
bloodui completions bash > ~/.local/share/bash-completion/completions/bloodui

# Zsh
bloodui completions zsh > ~/.zfunc/_bloodui

# Fish
bloodui completions fish > ~/.config/fish/completions/bloodui.fish
```

- **`NO_COLOR=1`:** `bloodui` honors the [`NO_COLOR`](https://no-color.org/) environment variable and emits plain deterministic text/JSON with zero ANSI escape sequences.
- **JSON Schema:** Validate `registry.json` with [`schemas/registry.schema.json`](../schemas/registry.schema.json).
