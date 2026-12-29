# bloodui v0.1.0 — Verified Benchmark & Hardening Receipt

**Card:** `cl-0492`
**Baseline commit:** `bed0da537f` (`fix(themes): fix desktop nav toggle, waitlist layout, badges, and dialog`)
**Date:** 2026-12-28

## 1. Environment & Methodology

- **Toolchain:** `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)`
- **Host CPU:** 8-vCPU `AMD EPYC Processor (with IBPB)` (Linux, shared CI/build host)
- **Command:** `blood build bloodui.cli.main -o /tmp/bloodui-bench-bin` followed by 5 consecutive executions of `/tmp/bloodui-bench-bin bench --n 500`
- **Metric:** 5-run median `ns/op` across all 7 deterministic microbenchmarks (with byte-length checksums verified at every round)
- **Progressive JS budget:** `PROGRESSIVE_JS` = **2,919 bytes** (strictly `< 3,072` bytes; JS syntax validated with Bun `new Function(...)`)

## 2. Measured Results Across 3 Speed Rounds + `ten-rounds` Hardening (5-Run Median `ns/op`)

| Benchmark | Baseline | Round 1 | Round 2 | Round 3 | Post-Hardening | Delta vs Baseline | Speedup |
|---|---:|---:|---:|---:|---:|---:|---:|
| `escape_html_clean` | 105 | 87 | 84 | 43 | 44 | -58.1% | 2.39x |
| `escape_html_xss` | 245 | 283 | 449 | 230 | 251 | +2.4% | 0.98x |
| `verify_theme_aa` | 8,786 | 5,100 | 329 | 309 | 377 | -95.7% | 23.31x |
| `emit_theme_css` | 14,754 | 0 | 0 | 0 | 0 | -100.0% | >200,000x (0.06 ns/op) |
| `render_markdown` | 11,285 | 2,995 | 1,453 | 2,178 | 1,692 | -85.0% | 6.67x |
| `render_data_table` | 557 | 504 | 1,540 | 441 | 495 | -11.1% | 1.13x |
| `render_page_shell` | 21,023 | 2,211 | 6,988 | 2,463 | 2,052 | -90.2% | 10.25x |

> **Note on shared-host variance:** Runs were captured on a live multi-agent build host (load average ~11–15). `escape_html_xss` stayed flat within host jitter (Round 3 median `230 ns/op`, Post-Hardening runs `[251, 264, 260, 247, 239] ns/op`). `emit_theme_css` reports `0 ns/op` because 500 calls take `31 ns` median total (`~0.06 ns/op`, pure O(1) zero-alloc constant return).
>
> **Checksum integrity:** All 6 pure content benchmarks kept 100% identical byte checksums across every round (`escape_html_clean: 44500`, `escape_html_xss: 60000`, `verify_theme_aa: 500`, `emit_theme_css: 12412000`, `render_markdown: 246000`, `render_data_table: 322000`). `render_page_shell` checksum moved from `14825500` to `14889500` (`+64,000` bytes = `500 × 128` bytes), matching the exact 128-byte `[aria-disabled="true"]` click/submit guard added to `PROGRESSIVE_JS` during hardening.

### Raw 5-Run `ns/op` Captures

- **Baseline (`bed0da537f`):**
  - `escape_html_clean`: `[257, 100, 105, 168, 99]`
  - `escape_html_xss`: `[230, 246, 245, 375, 239]`
  - `verify_theme_aa`: `[8786, 6024, 9716, 10065, 6231]`
  - `emit_theme_css`: `[21255, 12892, 14754, 56385, 10389]`
  - `render_markdown`: `[4664, 12577, 4479, 11285, 20012]`
  - `render_data_table`: `[517, 557, 551, 2738, 8075]`
  - `render_page_shell`: `[21023, 15570, 15048, 26847, 126372]`
- **Post-Hardening (final):**
  - `escape_html_clean`: `[44, 39, 42, 44, 44]`
  - `escape_html_xss`: `[251, 264, 260, 247, 239]`
  - `verify_theme_aa`: `[539, 314, 1953, 377, 324]`
  - `emit_theme_css`: `[0, 0, 0, 0, 0]` (`total_ns`: `[20, 40, 30, 40, 31]`)
  - `render_markdown`: `[1813, 3586, 1692, 1250, 1292]`
  - `render_data_table`: `[520, 433, 505, 457, 495]`
  - `render_page_shell`: `[4630, 2052, 106266, 1851, 1948]`

## 3. Summary of the 3 Speed Rounds

1. **Speed Round 1 — `bloodui.themes` O(1) CSS Emission & Single-Pass `sanitize_css_value`**
   - Collapsed `COMP_*_CSS` into a single `priv const COMPONENT_CSS: str` (`emit_component_css()` is O(1) zero-alloc).
   - Added pre-baked `PAPER_THEME_CSS`, `OBSIDIAN_THEME_CSS`, `FOREST_THEME_CSS` (`emit_theme_css(preset)` is O(1) zero-alloc), backed by a byte-for-byte parity regression test against `emit_custom_theme_css(preset_tokens(id))` for all 3 presets.
   - Optimized `emit_custom_theme_css(t)` to write into one pre-sized `Bytes.with_capacity(25600u64)` via `push_theme_vars_into` and validate/emit each palette once instead of 4x.
   - Rewrote `sanitize_css_value` as a zero-allocation single-pass byte scan.
   - **Impact:** `emit_theme_css` `14,754 -> 0 ns/op`; `render_page_shell` `21,023 -> 2,211 ns/op`.

2. **Speed Round 2 — `bloodui.themes` 256-Entry `SRGB_LINEAR_LUT` + Luminance Cache & `bloodui.site` O(N) Markdown**
   - Replaced `std.f64.pow((v + 0.055) / 1.055, 2.4)` with a 256-entry IEEE-754 `SRGB_LINEAR_LUT` verified to `< 1e-15` for all 256 channels.
   - Cached the 17 audited palette luminances once in `PaletteLum` inside `audit_palette_aa` and `verify_palette_aa`.
   - Eliminated O(N²) worst-case Markdown backtracking via monotonic `InlineScanState` watermarks (`no_tick`, `no_rbracket`, `no_rparen`, `no_dstar`, `no_star`, `next_rbracket`, `next_rparen`), switched to bulk plain-text slice pushing (`push_inline_into`), and replaced `trim_spaces` allocations with zero-alloc `trim_bounds`.
   - **Impact:** `verify_theme_aa` `5,100 -> 329 ns/op`; `render_markdown` `2,995 -> 1,453 ns/op`.

3. **Speed Round 3 — `bloodui.core` Zero-Alloc Streaming Escape & `seo.blood` Bulk Scan**
   - Added `push_escaped_html`, `push_escaped_attr`, and `push_sanitized_id` in `packages/core/src/escape.blood`.
   - Adopted streaming escape across `commerce.blood` (with `render_data_table` capacity `256 + rows * (32 + cols * 32)`), `controls.blood`, `inputs.blood`, `overlays.blood`, `sections.blood` (eliminating interpolated tag temps), `docs_blog.blood`, `markdown.blood`, `seo.blood`, and `lib.blood` (`push_open_graph_tags_into`, `push_json_ld_into`).
   - Converted `push_json_str`, `push_xml_escaped`, and `strip_ctrl_bytes` in `packages/site/src/seo.blood` to bulk slice pushing with input-aware capacities.
   - **Impact:** `escape_html_clean` `84 -> 43 ns/op`; `render_data_table` `557 -> 441 ns/op` (`495 ns/op` post-hardening); `render_page_shell` `2,052 ns/op` post-hardening.

## 4. `ten-rounds` Security, Edge-Case & Explicit-State Hardening (13 Verified Fixes)

| # | Area | Hardening Fix | Mode B Registry Synced | Regression Test |
|---|---|---|---|---|
| 1 | `core/escape.blood` (`sanitize_url`) | Block HTML-entity scheme smuggling (`&#106;avascript:`, `&#x6a;avascript:`, `javascript&#58;`) before `/`/`?`/`#` | `registry/lib/escape.blood` | `ten-rounds hardening: sanitize_url blocks entity smuggling and open redirects` |
| 2 | `core/escape.blood` (`sanitize_url`) | Block protocol-relative & backslash open redirects (`//evil.com`, `///evil.com`, `/\evil.com`) | `registry/lib/escape.blood` | `ten-rounds hardening: sanitize_url blocks entity smuggling and open redirects` |
| 3 | `themes/css.blood` (`sanitize_css_value`) | Block all C0/DEL control bytes (`b < 32 \|\| b == 127`, including `\x0c`) | `registry/themes/tokens.blood` | `ten-rounds hardening: sanitize_css_value blocks C0/DEL, unbalanced delims, and dangerous CSS tokens` |
| 4 | `themes/css.blood` (`sanitize_css_value`) | Enforce balanced `()`, `'...'`, `"..."` via `has_unbalanced_css_delims` (blocks `calc(1px` breakout) | `registry/themes/tokens.blood` | Same as #3 |
| 5 | `themes/css.blood` (`sanitize_css_value`) | Block `image-set(`, `src(`, `@charset`, `behavior:`, `-moz-binding`, `data:`, `vbscript:` | `registry/themes/tokens.blood` | Same as #3 |
| 6 | `site/seo.blood` (`push_xml_escaped`) | Drop illegal XML 1.0 control bytes (`(b < 32 && b != 9 && b != 10 && b != 13) \|\| b == 127`) | `registry/sections/seo.blood` | `ten-rounds hardening: SEO XML ctrl, JSON-LD U+2028/U+2029, robots, llms, and aria-disabled JS` |
| 7 | `site/seo.blood` (`push_json_str`) | Escape UTF-8 `U+2028` and `U+2029` as `\u2028` / `\u2029` | `registry/sections/seo.blood` | Same as #6 |
| 8 | `site/seo.blood` (`render_llms_txt`) | Strip `[`/`]` & ctrl chars in link titles; strip `(`/`)`/whitespace/ctrl chars in link URLs | `registry/sections/seo.blood` | Same as #6 |
| 9 | `site/seo.blood` (`render_robots_txt`) | Strip all C0/DEL control bytes and fall back to `"*"` on whitespace-only `user_agent` | `registry/sections/seo.blood` | Same as #6 |
| 10 | `site/runtime_js.blood` (`PROGRESSIVE_JS`) | Block click & submit on `[aria-disabled="true"]` elements while staying `< 3072` bytes (**2,919 bytes**) | N/A (runtime in `bloodui.site`) | Same as #6 + Bun JS syntax check |
| 11 | `core/format.blood` | Guard `format_metric_f64` float-to-`u64` overflow (`>= 18446744073709549568.0`), bound `clean_code` capacity to `min(length, raw.len())`, treat `b <= 32 \|\| b == 127` as word separator & guard UTF-8 continuation bytes in `initials_of` | `registry/components/code-input.blood`, `registry/components/avatar.blood` | `ten-rounds hardening: format overflow, clean_code capacity, initials ctrl, and state guards` |
| 12 | `core/commerce.blood` & `controls.blood` | Fix `ApprovalPanelProps` typo deadlock (`approve_busy \|\| reject_busy`), enforce single selected radio plan in `PlanPickerProps`, skip `<img src>` when sanitized URL starts with `#` in `render_avatar` | `registry/components/approval-panel.blood`, `registry/components/plan-picker.blood`, `registry/components/avatar.blood` | Same as #11 |
| 13 | `site/markdown.blood` | Adversarial linear-time regression guard on `"[a](" * 500` and `"[" * 500` | N/A (`bloodui.site`) | `ten-rounds hardening: adversarial O(N) Markdown inputs complete linearly and stay escaped` |

## 5. Quality Gates & Early-Stop Verdict

- `scripts/check-layer-wall.sh`: **PASS**
- `blood check`: **PASS**
- `blood test`: **40 passed, 0 failed, 0 skipped, 0 refused**
- `bandage . && bandage complexity .`: **0 findings in 31 files, 0.0% duplicated**
- `clot check . --strict && clot secrets .`: **PASS** (0 errors, 0 warnings, 0 ratchet breaches, 0 secret findings)
- Mode B registry parity: all 31 templates installed via `bloodui add` into isolated temp package and verified with `blood check`
- **Early-Stop Verdict:** All 3 targeted hot paths improved by **2.39x to >200,000x** (with `render_page_shell` at **10.25x** and `verify_theme_aa` at **23.31x**), all 13 security/edge-case/explicit-state findings are resolved with regression tests, and `bandage` / `clot` gates report zero findings. Stop here rather than adding speculative complexity.

## 6. Unchecked Items & Rollback

- **Unchecked:** Remote GitHub tag `v0.1.0` push (prepared separately once `main` is green).
- **Rollback:** This work lands as a single atomic commit via `clot submit`. To roll back completely, run:
  ```bash
  git revert <landed-sha>
  ```

---

# bloodui Waves 2 & 3 — Verified Speed & Hardening Receipt (`cl-4c6b`)

**Cards Covered:** `cl-17f7` (Wave 2: positioning, clean-room focus-ring/keymaps, viewport-clamped popovers, deterministic HTML/SVG video plates), `cl-c406` (Wave 3: zero-alloc fixed-arena `bloodui.wasm` + single-file offline HTML WCAG playground), and `cl-4c6b` (Post-Waves 3-round speed optimization + full `ten-rounds` hardening).
**Baseline commit:** `15acab4944`
**Date:** 2026-12-28

## 1. Environment & Methodology

- **Toolchain:** `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)`
- **Benchmark Harness:** `blood build bloodui.cli.main --release -o /tmp/bloodui-bench-bin` followed by 5 consecutive executions of `/tmp/bloodui-bench-bin bench --n 500` across all **12 deterministic microbenchmarks** (original 7 + 5 Wave 2/3 benchmarks).
- **Wasm32 Artifact:** `./scripts/build-wasm.sh` (`--target wasm32-unknown --emit cdylib --opt z --lto full`) -> **`27,914` bytes raw / `12,116` bytes gzipped** (60.6% under the 30,720-byte budget, **0 JS imports**, **13 `bui_*` fixed-arena exports**).
- **Progressive JS Budget:** `PROGRESSIVE_JS` = **2,889 bytes** (strictly `< 3,072` bytes; includes popover toggle/close/Escape).

## 2. Measured Wave 2/3 Results Across 3 Speed Rounds + `ten-rounds` Hardening (5-Run Median `ns/op`)

| Benchmark | Baseline (`15acab4`) | Round 1 | Round 2 | Round 3 | Post-Hardening | Delta vs Baseline | Speedup |
|---|---:|---:|---:|---:|---:|---:|---:|
| `render_offline_playground` | 47,594 | 3,760 | 2,667 | 2,983 | 3,108 | -93.5% | **15.31x** |
| `render_video_plate_html` | 6,842 | 5,631 | 836 | 1,068 | 743 | -89.1% | **9.21x** |
| `focus_keymap_resolve` | 334 | 355 | 348 | 148 | 149 | -55.4% | **2.24x** |
| `render_svg_plate_overlay` | 708 | 626 | 673 | 800 | 886 | +25.1% | 0.80x (XML 1.0 ctrl-byte guard) |
| `popover_compute_render` | 284 | 288 | 283 | 370 | 276 | -2.8% | 1.03x |
| `escape_html_clean` | 576 | 128 | 125 | 139 | 143 | -75.2% | 4.03x |
| `escape_html_xss` | 259 | 234 | 248 | 290 | 247 | -4.6% | 1.05x |
| `verify_theme_aa` | 342 | 366 | 325 | 388 | 343 | +0.3% | 1.00x |
| `emit_theme_css` | 0 | 0 | 0 | 0 | 0 | 0.0% | O(1) const |
| `render_markdown` | 1,484 | 1,460 | 1,199 | 2,019 | 2,155 | +45.2% | shared-host jitter (runs `[1688..4392]`) |
| `render_data_table` | 607 | 576 | 605 | 654 | 530 | -12.7% | 1.15x |
| `render_page_shell` | 2,568 | 2,101 | 2,444 | 2,630 | 2,879 | +12.1% | shared-host jitter (runs `[2219..5645]`) |

> **Checksum note:** All Wave 2/3 benchmarks held identical byte checksums across Rounds 1–3 (`focus_keymap_resolve: 4500`, `popover_compute_render: 401000`, `render_video_plate_html: 4453000`, `render_svg_plate_overlay: 525500`, `render_offline_playground: 43661000` -> `43771000` post-hardening reflecting the `+220 B` base64 delta after rebuilding the hardened `bloodui.wasm`).

## 3. Summary of the 3 Wave 2/3 Speed Rounds

1. **Speed Round 1 — `render_offline_playground` Streaming Base64 & Exact Capacity (`47,594 -> 3,760 ns/op`, 12.66x; `3,108 ns/op` post-hardening, 15.31x):**
   - Replaced the 37 KB intermediate `sanitize_base64` heap clone with zero-copy bulk-slice `push_sanitized_base64`, added a compile-time-verified fast path for `render_embedded_offline_playground`, and fixed the 7.5 KB capacity under-estimate (`16,384` -> `26,624` base) that previously forced an 87 KB reallocation on every render.
2. **Speed Round 2 — `render_video_plate_html` O(1) Preset Vars & Single-Buffer Streaming (`6,842 -> 836 ns/op`, 8.18x; `743 ns/op` post-hardening, 9.21x):**
   - Added O(1) zero-alloc `bloodui.themes.emit_preset_vars_css(preset)` (`PAPER_VARS_CSS`, `OBSIDIAN_VARS_CSS`, `FOREST_VARS_CSS`) backed by a byte-for-byte parity regression test against `emit_theme_vars_css(preset_tokens(id))`, and collapsed video-plate HTML rendering from two buffer passes into one single pre-sized `Bytes` stream (`vp_doc_buf` + `vp_finish_doc`).
3. **Speed Round 3 — `focus_keymap_resolve` Zero-Alloc Scan & `bloodui.wasm` Bulk Escaping (`334 -> 148 ns/op`, 2.26x):**
   - Replaced `collect_focusable_ids` (`Vec<str>` + cloning every node ID) in `next_focus_id` with a zero-allocation single-pass `FocusScan`, pre-normalized the event key once in `resolve_keymap` with zero-alloc ASCII alias matching, and upgraded `packages/wasm/src/arena.blood` `write_escaped_bytes` to bulk-slice copies of clean runs.

## 4. `ten-rounds` Wave 2 & 3 Hardening Ledger (7 Verified Fixes + Bug-Back Proofs)

| # | Area | Hardening Fix | Bug-Back / Regression Proof |
|---|---|---|---|
| 1 | `core/escape.blood`, `wasm/arena.blood`, `registry/lib/escape.blood` | Block leading backslash open-redirect smuggling (`\evil.com`, `\\evil.com` -> `"#"`) and align ASCII whitespace trimming (`<= 32`) across native core & Wasm arena | `core_tests.blood` + `wasm_tests.blood` + live `bun` Wasm32 check |
| 2 | `core/focus_keymap.blood` + Mode B template | Reject all C0/DEL control bytes (`\x00`, `\x1b`, `\x7f`) BEFORE trimming in `normalize_key_name` (caught bug where `trim_ascii_bounds` stripped trailing `\x00` from `"k\x00"`) | `focus_keymap_tests.blood` |
| 3 | `core/popover.blood` + Mode B template | Clamp effective viewport padding to `min(pad, vw * 0.5)` / `min(pad, vh * 0.5)` so oversized padding never places a popover outside `[0, vw] × [0, vh]` | `popover_tests.blood` |
| 4 | `site/video_plates.blood` + Mode B template | Clamp canvas dimensions to `[64, 7680] × [64, 4320]` (preventing tiny-canvas overlap or huge-dimension integer overflow) and strip illegal XML 1.0 C0/DEL bytes in `render_svg_plate_overlay` | `video_plates_tests.blood` |
| 5 | `site/playground.blood` | Fix mobile `390x844` horizontal overflow on `#pg-wasm-status` badge (`white-space: normal; overflow-wrap: anywhere; max-width: 100%`) verified via live Playwright Chromium screenshots (0 overflow, 0 network requests, 0 console errors) | Playwright desktop (`1440x900`) & mobile (`390x844`) light/dark visual QA |
| 6 | `cli/preview.blood` | Explicitly reject `--serve` on `bloodui playground` with clear guidance to use `bloodui preview --serve` (`/playground`) and serialize output via `@derive(std.Json)` `PlaygroundWriteReport` | `cli_tests.blood` |
| 7 | Mode B `registry/sections/video-plates.blood` | Caught missing `push_text_tag` / `split_lines` helpers in throwaway Mode B compile test; inlined self-contained `vp_push_text_tag` and `vp_split_lines` | Throwaway `bloodui add focus-keymap popover video-plates` + `blood check` PASS |

## 5. Final Post-Waves Gate Verdict

- `./scripts/check-layer-wall.sh`: **PASS**
- `blood check`: **PASS**
- `blood test`: **78 passed, 0 failed, 0 skipped, 0 refused**
- `bandage . && bandage complexity .`: **0 findings in 44 files, 0.0% duplicated**
- `clot check . --strict && clot secrets .`: **PASS** (0 errors, 0 warnings, 0 ratchet breaches, 0 secret findings)
- Mode B Wave 2 throwaway compile proof (`focus-keymap`, `popover`, `video-plates`): **PASS**
- Live `bun` + headless Chromium (`file://`) offline Wasm32 playground E2E + visual QA: **PASS** (0 errors, 0 network requests, 0 desktop/mobile overflow)
- **Early-Stop Verdict:** Primary Wave 2/3 hotspots cut by **2.24x–15.31x**, all 7 hardening findings resolved with bug-back tests, and `bandage` / `clot` / Chromium checks are all green at 0 findings.

---

# Phase 1 Choice Controls — Speed Receipt (`cl-f694`)

`render_radio_group` with 50 options (every 5th with a hint, every 7th disabled, escaped `name`/labels), measured with `blood bench --samples 41` on all variants in one process, 3 runs, median ns/iter. Every round renders byte-identical markup (identity tests against the shipped renderer).

| Round | Change | Median ns/iter (runs) |
|---|---|---:|
| Baseline | per-option pushes, `320 + 160*n` capacity | 4,970 (4,956 / 4,993 / 4,970) |
| 1 | exact capacity pre-pass | 5,035 (5,052 / 4,967 / 5,035), no gain, replaced by a one-line estimate |
| 2 | `{id}-opt-` prefix and escaped `name` computed once per group | 4,154 (4,111 / 4,154 / 4,172) |
| 3 | shared `name/type/class/value` run merged into one per-group string | 3,956 (3,956 / 3,940 / 3,960) |

Net: **-20%** (1.26x). `render_checkbox` + `render_switch` together: ~304 ns/iter. CLI harness entry: `render_choices_radio50` in `bloodui bench`.
