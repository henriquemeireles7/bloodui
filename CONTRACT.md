# bloodui Frozen Contract & Layer Wall

1. **Layer 2 OSS Purity:** `bloodui.*` packages MUST stay `Apache-2.0` clean and MUST NEVER import `spine` or any downstream commercial app (`eddy`, `unstucky`, `yappy`, `scaly`, `story`, `findy`, `decidy`).
2. **Clean-Room Provenance & Scope:** `bloodui` is strictly a **Pure-Blood Web & Site UI Kit** (HTML, CSS, ARIA, WCAG 2.2 AA themes, Website/Blog/Docs kit, deterministic HTML/SVG video plates, and Wasm-compatible pure rendering). Every module and primitive MUST be 100% clean-room pure Blood; zero code, design source, or assets may be copied from Orchid's unlicensed native desktop `Mail-0/BloodUI` (`blood-ui.com`) or any other unlicensed or proprietary source.
3. **Headless / Styled Separation:** `bloodui.core` MUST remain `caps: []` with zero hardcoded brand colors or product copy. Brand tokens belong in `bloodui.themes` or downstream app presets.
4. **Safety & Craft Invariants:**
   - Every HTML renderer escapes untrusted strings against XSS.
   - Every theme pair passes WCAG 2.2 AA contrast checks (`>= 4.5:1`) in both light and dark modes.
   - Pricing/checkout UI blocks default to safe test-mode disclosure; unknown metrics render as unknown/gap, never zero.
   - Zero Node/React runtime bloat; progressive JS stays tiny (`< 3 KB`).
5. **Workflow:** Use `clot wt open --name <slug>` -> verify (`blood check`, `blood test`, `bandage . && bandage complexity .`, `clot check . --strict && clot secrets .`) -> `clot submit` -> `clot wt finish`. Zero GitHub Actions, zero PRs.
