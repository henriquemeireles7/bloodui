# AGENTS.md — `bloodui` Contributor & AI Agent Contract

`bloodui` is a Layer 2 `Apache-2.0` Pure-Blood Web & Site UI Kit (`bloodui.core`, `bloodui.themes`, `bloodui.site`, `bloodui.wasm`, `bloodui.cli`).
Load [`skills/bloodui/SKILL.md`](skills/bloodui/SKILL.md) (and [`CLAUDE.md`](CLAUDE.md) forwards here) for full usage patterns, `bui-onboard`, and Mode B registry workflows.

## Verify Before Finishing

```sh
blood check && blood test
./scripts/sync-registry-parity.sh --check
./scripts/embed-registry.sh --check
```

## Non-Negotiable Invariants

- **Layer 2 purity:** Never import `spine` or any downstream commercial app (`eddy`, `decidy`, `unstucky`, `yappy`, `scaly`, `story`, `findy`).
- **Capability purity:** `bloodui.core`, `bloodui.themes`, `bloodui.site`, and `bloodui.wasm` MUST stay `caps: []` and `test_caps: []` with zero `std.sys.*.Live` providers.
- **WCAG 2.2 AA & light/dark parity:** Every theme token pair MUST pass `>= 4.5:1` contrast in both light and dark modes across all presets, and interactive controls MUST preserve `44px` minimum touch targets and keyboard focus (`aria-disabled`, never native `disabled` on buttons).
- **XSS & unknown-never-zero safety:** Always escape untrusted text/attributes (`escape_html`, `escape_attr`), sanitize URLs/IDs (`sanitize_url`, `sanitize_id`), keep progressive JS `< 3,072` bytes, and render missing metrics as `"—"` (never `"0"`).
- **Registry parity:** When adding or editing any component/section/theme in `packages/`, mirror it in `registry/` + `registry.json` and run `./scripts/sync-registry-parity.sh && ./scripts/embed-registry.sh`.
- **Zero secrets or personal paths:** Never commit API keys, tokens, `.env` files, or hardcoded personal home directory paths. Use env vars or `$HOME` fallbacks in scripts.

## CLI & Machine Output Rules

- Use read-only checks (`bloodui list --json`, `bloodui qa`, `bloodui css --preset paper`) before modifying files.
- Keep `--json` stdout pure single-document JSON; send diagnostics to stderr.
- Conventional Commits (`feat:`, `fix:`, `perf:`, `docs:`, `test:`, `chore:`).
