## Summary

<!-- Describe what this PR changes and why in 1–3 concise bullets. -->

-

## Linked Issue

<!-- Reference the issue or discussion (e.g. Closes #123). -->

## Verification

- [ ] `blood check && blood test` passes cleanly
- [ ] `./scripts/sync-registry-parity.sh --check` passes (registry mirrors `packages/`)
- [ ] `./scripts/embed-registry.sh --check` passes
- [ ] WCAG 2.2 AA light/dark contrast (`>= 4.5:1`) and `44px` touch targets preserved
- [ ] `bloodui.core`, `bloodui.themes`, `bloodui.site`, and `bloodui.wasm` stay `caps: []`
- [ ] Zero secrets, personal paths, or higher-layer (`spine`/app) imports introduced

## Notes for Reviewers

<!-- Optional: screenshots, contrast measurements, or progressive JS byte delta. -->
