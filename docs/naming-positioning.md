# Naming, Positioning & Clean-Room Provenance

This document defines the public positioning of `henriquemeireles7/bloodui`, disambiguates it from Orchid's unrelated native desktop `Mail-0/BloodUI` project, documents our clean-room provenance guarantee, and captures the concrete brand/naming options for future public-launch decisions.

## Public Positioning

**`bloodui` ("BloodUI Web") is an `Apache-2.0` Pure-Blood Web & Site UI Kit.**

It targets web, documentation, marketing, and deterministic rendering surfaces in Blood `0.0.23`:

- Headless, accessible HTML/ARIA primitives (`bloodui.core`, `caps: []`)
- WCAG 2.2 AA verified semantic themes and responsive CSS (`bloodui.themes`, `caps: []`)
- Website, Blog, Changelog, Docs, SEO, deterministic HTML/SVG video plates, and tiny (`< 3 KB`) progressive enhancement (`bloodui.site`, `caps: []`)
- Zero host I/O in library packages (`caps: []`), zero Node/React/bundler bloat, and Wasm-compatible pure string/struct rendering

---

## Side-by-Side Disambiguation

Because another open-source repository shares a similar name (`Mail-0/BloodUI`), every top-level doc and site entry point states the distinction plainly:

| Dimension | `henriquemeireles7/bloodui` (This Project) | Orchid `Mail-0/BloodUI` (`blood-ui.com`) |
| --- | --- | --- |
| **Role & Target** | **Pure-Blood Web & Site UI Kit** (HTML, CSS, ARIA, WCAG 2.2 AA, Docs/Blogs, HTML/SVG video plates, Wasm-compatible rendering) | Native desktop GUI framework |
| **License** | **Apache-2.0** (permissive OSS, Layer 2 infra) | Unlicensed (no OSI open-source license grant) |
| **Runtime & Capabilities** | Pure Blood library packages with `caps: []` and `test_caps: []`; zero host I/O; optional `< 3 KB` progressive browser JS | Native desktop windowing / GPU / OS host runtime |
| **Affiliation & Code Overlap** | Independent project — **not affiliated** and **zero shared code** | Independent project by Orchid (`Mail-0`) |
| **Provenance** | 100% clean-room pure Blood authored for the `henriquemeireles7/bloodui` workspace | Unrelated external codebase; never referenced or copied |

---

## Clean-Room Provenance Guarantee

As codified in [CONTRACT.md](../CONTRACT.md):

1. **Zero copied code or assets:** `henriquemeireles7/bloodui` contains zero code, API ports, stylesheets, or assets copied from Orchid's unlicensed `Mail-0/BloodUI` (`blood-ui.com`) or any other unlicensed/proprietary source.
2. **Clean-room implementation of web interaction primitives:** Every primitive — including keyboard focus-ring routing, context keymaps, viewport-clamped anchored popovers, and deterministic HTML/SVG video plates — is authored from scratch in pure Blood against standard web platform specifications (HTML5, WAI-ARIA 1.2, WCAG 2.2 AA, CSS Custom Properties).
3. **Web & Site boundary:** `bloodui` stays strictly within web/site/SVG/Wasm UI rendering and does not expand into native OS desktop windowing.

---

## Brand & Naming Options (Founder Decision Reference)

Keeping the technical namespace stable while avoiding search/brand collision with `blood-ui.com` comes down to three concrete options:

### Option 1 — Keep `bloodui` Namespace + Subtitle as "BloodUI Web" *(Recommended for now)*

- **Action:** Retain the `henriquemeireles7/bloodui` repository and package namespace (`bloodui.core`, `bloodui.themes`, `bloodui.site`, `bloodui.cli`). Subtitle prominently everywhere as **"BloodUI Web — Pure-Blood Web & Site UI Kit"** and maintain explicit disambiguation on `README.md`, docs, and the showcase site.
- **Pros:**
  - **Zero migration churn** across Blood ecosystem consumers (`spine`, `hollyblood`, personal brand repos, and existing `package.blood` tags/locks).
  - Consistent naming with sibling Layer 2/3 OSS repos (`bloodkit`, `bloodflows`, `spine`, `bloodserver`).
  - Immediately eliminates licensing or scope confusion for anyone landing on the repo or docs.
- **Cons:**
  - External search queries for `"bloodui"` still collide with `blood-ui.com` in search engines and GitHub search.

### Option 2 — Distinct External Marketing Brand + Package Alias Compatibility *(Recommended if launching publicly to external developers)*

- **Action:** Reserve and promote a distinct external marketing brand (for example, **`bloodweb`** or **`bloodkit-ui`**) for Hacker News, GitHub Explore, docs domains, and social announcements, while preserving `bloodui.*` package alias compatibility (or dual-published tags) for existing ecosystem workspaces.
- **Pros:**
  - Completely eliminates search and mindshare collision with `blood-ui.com` before external developer adoption.
  - Protects internal repos from forced lockfile churn during the transition.
- **Cons:**
  - Requires maintaining two names (marketing brand vs. legacy package prefix) until aliases are retired.

### Option 3 — Full Repo & Package Rename

- **Action:** Rename the GitHub repository, CLI binary, and all package namespaces (`bloodui.*` -> new name) across `workspace.blood`, `package.blood`, `package.lock`, and downstream consumers.
- **Pros:**
  - Single canonical name everywhere with zero alias complexity.
- **Cons:**
  - High churn across `.Git` dependency URLs, tags, CLI invocations, and downstream `package.blood` manifests (`spine`, `hollyblood`, and site repos).
  - Premature unless an external public launch directly collides on the `bloodui` name.

---

## Recommendation & Escalation Trigger

- **Current stance:** Execute **Option 1** today. Keep `bloodui` (`bloodui.core`, `bloodui.themes`, `bloodui.site`, `bloodui.cli`), lead every public surface with **"BloodUI Web — Pure-Blood Web & Site UI Kit"**, and enforce the clean-room provenance invariant in [CONTRACT.md](../CONTRACT.md).
- **Escalation trigger for founder naming decision:** Escalate to a formal founder naming decision (choosing between **Option 2** vs. **Option 3**) **before** any of the following events occur:
  1. Registering a standalone public domain or publishing a public launch post (Hacker News, GitHub Explore, Reddit, X/YouTube announcement) targeting external Blood developers.
  2. Receiving external community/trademark confusion reports with `Mail-0/BloodUI` (`blood-ui.com`).
  3. Freezing a `v1.0.0` public package stability commitment for external consumers.
