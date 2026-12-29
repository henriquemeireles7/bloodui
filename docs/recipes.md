# Recipes

Copy-pasteable Blood `0.0.23` recipes built on verified `bloodui.core`, `bloodui.themes`, and `bloodui.site` APIs.

---

## 1. SaaS Landing Page with Test-Locked Pricing Grid & Waitlist

`PricingGridProps` defaults to `test_mode: true`, keeping checkout disclosures locked until you explicitly flip `test_mode: false`.

```blood
namespace myapp.landing

pub fn render_landing_page() -> str {
    let nav = bloodui.site.render_navbar(bloodui.site.NavbarProps {
        id: "main-nav",
        brand: "PulseDB",
        brand_href: "/",
        links: [
            bloodui.site.NavLink { label: "Features", href: "#features" },
            bloodui.site.NavLink { label: "Pricing", href: "#pricing" },
            bloodui.site.NavLink { label: "Docs", href: "/docs" },
        ],
        cta_label: "Join Waitlist",
        cta_href: "#waitlist",
    })

    let hero = bloodui.site.render_hero(bloodui.site.HeroProps {
        eyebrow: "Blood 0.0.23",
        title: "Zero-config edge analytics in one binary",
        subtitle: "Sub-millisecond queries without heavyweight client bundles.",
        primary_cta_label: "Read Quickstart",
        primary_cta_href: "/docs/quickstart",
        secondary_cta_label: "View Pricing",
        secondary_cta_href: "#pricing",
    })

    let benchmarks = bloodui.site.render_benchmark_strip([
        bloodui.site.BenchmarkMetric { label: "Client JS", value: .Some("2.7 KB"), note: "no bundler" },
        bloodui.site.BenchmarkMetric { label: "Contrast Pairs", value: .Some("96/96 AA"), note: ">= 4.5:1" },
        bloodui.site.BenchmarkMetric { label: "Live Region P99", value: .None, note: "pending launch" },
    ])

    let pricing = bloodui.site.render_pricing_grid(bloodui.site.PricingGridProps {
        heading: "Transparent Pricing",
        subheading: "Start free and scale when traffic arrives.",
        tiers: [
            bloodui.site.PricingTier {
                id: "starter",
                name: "Starter",
                price_total: "$0/mo",
                summary: "For prototypes and hobby projects.",
                features: ["100k events/month", "30-day retention"],
                cta_label: "Start Free",
                cta_href: "#waitlist",
            },
            bloodui.site.PricingTier {
                id: "pro",
                name: "Pro",
                price_total: "$29/mo",
                price_equiv: "$24/mo billed annually",
                summary: "For production teams.",
                features: ["5M events/month", "12-month retention", "SSO"],
                cta_label: "Reserve Pro",
                cta_href: "#waitlist",
                highlighted: true,
                badge: "Popular",
            },
        ],
        // test_mode defaults to true: displays the safe test-mode banner automatically.
    })

    let waitlist = bloodui.site.render_waitlist_block(bloodui.site.WaitlistProps {
        id: "waitlist",
        heading: "Get early access",
        description: "We onboard new workspaces every Tuesday.",
        action: "/api/waitlist",
        submit_label: "Request Invite",
    })

    let footer = bloodui.site.render_legal_footer(bloodui.site.LegalFooterProps {
        brand: "PulseDB",
        tagline: "Fast, honest analytics.",
        copyright: "2026 PulseDB",
    })

    bloodui.site.render_page_shell(
        bloodui.site.SiteMeta {
            site_name: "PulseDB",
            base_url: "https://pulsedb.example.com",
            title: "Edge Analytics",
            description: "Zero-config edge analytics built with pure Blood.",
            canonical_path: "/",
            preset: .Obsidian,
            default_mode: .Dark,
        },
        nav,
        "${hero}${benchmarks}${pricing}${waitlist}",
        footer,
    )
}
```

---

## 2. Documentation Portal with `DocsShell` + Safe Markdown + `llms.txt`

`render_markdown` strips raw HTML passthrough, adds slugified heading anchors, sanitizes links, and emits copyable code blocks automatically.

```blood
namespace myapp.docs

pub fn render_docs_page(markdown_src: str) -> str {
    let prose_html = bloodui.site.render_markdown(markdown_src)

    let shell = bloodui.site.render_docs_shell(bloodui.site.DocsShellProps {
        title: "Quickstart",
        subtitle: "Install and verify your first page in 60 seconds.",
        groups: [
            bloodui.site.DocsNavGroup {
                title: "Getting Started",
                links: [
                    bloodui.site.DocsNavLink { label: "Quickstart", href: "/docs/quickstart", active: true },
                    bloodui.site.DocsNavLink { label: "Architecture", href: "/docs/architecture" },
                ],
            },
        ],
        content_html: prose_html,
        next: .Some(bloodui.site.DocsNavLink { label: "Architecture", href: "/docs/architecture" }),
    })

    let nav = bloodui.site.render_navbar(bloodui.site.NavbarProps {
        brand: "PulseDB Docs",
        brand_href: "/docs",
        links: [bloodui.site.NavLink { label: "Quickstart", href: "/docs/quickstart", active: true }],
    })

    let footer = bloodui.site.render_legal_footer(bloodui.site.LegalFooterProps {
        brand: "PulseDB",
        copyright: "2026 PulseDB",
    })

    bloodui.site.render_page_shell(
        bloodui.site.SiteMeta {
            site_name: "PulseDB Docs",
            base_url: "https://pulsedb.example.com",
            title: "Quickstart",
            description: "Install PulseDB in 60 seconds.",
            canonical_path: "/docs/quickstart",
            preset: .Paper,
            default_mode: .Light,
        },
        nav,
        shell,
        footer,
    )
}

pub fn render_docs_llms_txt() -> str {
    bloodui.site.render_llms_txt(bloodui.site.LlmsTxtConfig {
        project_name: "PulseDB",
        tagline: "Single-binary edge analytics.",
        overview: "All docs pages are static HTML backed by pure-Blood Markdown.",
        links: [
            bloodui.site.LlmsDocLink {
                title: "Quickstart",
                url: "https://pulsedb.example.com/docs/quickstart",
                summary: "Install and run in 60 seconds.",
            },
            bloodui.site.LlmsDocLink {
                title: "Architecture",
                url: "https://pulsedb.example.com/docs/architecture",
                summary: "Storage engine and capability boundaries.",
            },
        ],
    })
}
```

---

## 3. High-Trust Approval Flow (`ApprovalPanel` + `ToastRegion` + Busy Lock)

Combine `render_approval_panel`, `add_toast` / `render_toast_region`, and `render_button` with `busy_lock: true` for destructive or financial actions.

```blood
namespace myapp.approvals

pub fn render_payout_review(
    status: bloodui.core.ApprovalStatus,
    busy_action: str,
    existing_toasts: [bloodui.core.ToastItem],
) -> str {
    let panel = bloodui.core.render_approval_panel(bloodui.core.ApprovalPanelProps {
        id: "payout-42",
        title: "Approve Vendor Payout #42",
        summary: "Verify invoice total before releasing funds.",
        status: status,
        details: [
            bloodui.core.KeyVal { label: "Recipient", value: "Northwind Supplies" },
            bloodui.core.KeyVal { label: "Amount", value: bloodui.core.format_money_cents(.Some(125000i64), "$", "") },
            bloodui.core.KeyVal { label: "Tax Reference", value: "" }, // renders "—"
        ],
        approve_label: "Approve Payout",
        reject_label: "Reject",
        busy_action: busy_action,
    })

    let toasts = bloodui.core.add_toast(
        existing_toasts,
        bloodui.core.ToastItem {
            id: "toast-audit",
            message: "Audit trail logged for payout #42.",
            tone: .Success,
        },
    )

    let export_btn = bloodui.core.render_button(bloodui.core.ButtonProps {
        id: "export-pdf",
        label: "Download Receipt",
        variant: .Secondary,
        disabled_reason: "Available after approval completes.",
    })

    let toast_html = bloodui.core.render_toast_region(toasts.view_of())
    "${panel}${export_btn}${toast_html}"
}
```

---

## 4. Custom WCAG 2.2 AA Verified Brand Theme

Start from a preset, override brand tokens, verify both token parity and `>= 4.5:1` contrast in tests, and emit sanitized CSS.

```blood
namespace myapp.theme

pub fn brand_tokens() -> bloodui.themes.ThemeTokens {
    let base = bloodui.themes.preset_tokens(.Paper)
    bloodui.themes.ThemeTokens {
        id: "cobalt",
        display_name: "Cobalt",
        default_mode: .Light,
        font_display: base.font_display,
        font_body: base.font_body,
        font_mono: base.font_mono,
        radius_sm: "6px",
        radius_md: "10px",
        radius_lg: "16px",
        shadow_sm: base.shadow_sm,
        shadow_md: base.shadow_md,
        light: bloodui.themes.ThemePalette {
            bg: "#F8FAFC",
            surface: "#FFFFFF",
            surface_elevated: "#EEF2F6",
            border: "#CBD5E1",
            text: "#0F172A",
            text_muted: "#475569",
            accent: "#1D4ED8",
            accent_ink: "#FFFFFF",
            accent_text: "#1E40AF",
            accent_secondary: "#0F766E",
            accent_secondary_ink: "#FFFFFF",
            success: "#047857",
            success_ink: "#FFFFFF",
            warning: "#9A4D06",
            warning_ink: "#FFFFFF",
            danger: "#B91C1C",
            danger_ink: "#FFFFFF",
            focus_ring: "#1E40AF",
        },
        dark: base.dark,
    }
}

pub fn render_brand_css() -> str {
    bloodui.themes.emit_custom_theme_css(brand_tokens())
}

test "brand theme passes light/dark parity and WCAG 2.2 AA" {
    let tokens = brand_tokens()
    assert bloodui.themes.verify_token_parity(tokens)
    let light_fails = bloodui.themes.audit_palette_aa(tokens.light)?
    let dark_fails = bloodui.themes.audit_palette_aa(tokens.dark)?
    assert light_fails.len() == 0u64
    assert dark_fails.len() == 0u64
    assert bloodui.themes.verify_theme_aa(tokens)?
}
```

---

## 5. Safe Contact, OTP, Money & Unknown-Never-Zero Dashboard

Combine locked contact inputs, single-input OTP verification, decimal money entry, and an accessible `DataTable` where unknown metrics render `"—"` instead of `"0"`.

```blood
namespace myapp.dashboard

pub fn render_billing_panel(email: str, typed_otp: str, pending_cents: Option<i64>, p95_ms: Option<i64>) -> str {
    let contact = bloodui.core.render_contact_field(bloodui.core.ContactFieldProps {
        id: "billing-email",
        name: "billing_email",
        label: "Billing Email",
        value: email,
        purpose: .PersonalEmail,
        hint: "Receipts are sent here.",
        required: true,
    })

    let otp = bloodui.core.render_code_input(bloodui.core.CodeInputProps {
        id: "verify-code",
        name: "otp",
        label: "6-Digit Verification Code",
        value: bloodui.core.clean_code(typed_otp, 6u64),
        length: 6u64,
        required: true,
    })

    let budget = bloodui.core.render_money_input(bloodui.core.MoneyInputProps {
        id: "monthly-cap",
        name: "monthly_cap",
        label: "Monthly Spend Cap",
        value: "250.00",
        currency: "USD",
        symbol: "$",
        hint: "Alerts trigger at 80%.",
    })

    let table = bloodui.core.render_data_table(bloodui.core.DataTableProps {
        caption: "Workspace Usage Summary",
        columns: [
            bloodui.core.TableColumn { key: "metric", label: "Metric", sort: .Asc },
            bloodui.core.TableColumn { key: "value", label: "Current", numeric: true },
        ],
        rows: [
            bloodui.core.TableRow {
                id: "row-spend",
                cells: ["Pending Balance", bloodui.core.format_money_cents(pending_cents, "$", "Unbilled")],
            },
            bloodui.core.TableRow {
                id: "row-latency",
                cells: ["API P95 Latency", bloodui.core.format_metric_i64(p95_ms, " ms", "")],
            },
            bloodui.core.TableRow {
                id: "row-uptime",
                cells: ["30d Uptime", bloodui.core.format_percent(.Some(99.9), "")],
            },
        ],
    })

    "<section class=\"bui-container\">${contact}${otp}${budget}${table}</section>"
}
```
