# **ADR 000: Architecture Decision Record (ADR) Governance & Decision-Making Framework**

* **Status:** Accepted
* **Date:** November 2026
* **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1. Context & Problem Statement**

Project Kass is a solo freelance engagement developed alongside full-time Software Development Engineer in Test (SDET) responsibilities (~8–12 hours/week) under a fixed $7,000 MXN budget. Upon final payment, 100% ownership of the codebase, infrastructure, and connected accounts transfers to Kass, accompanied by technical documentation enabling any future software engineer to maintain or extend the platform independently.

Without a lightweight record of why specific technologies were selected—and equally important, why alternatives were rejected—future engineers risk reversing deliberate cost or security guardrails (for example, introducing paid SaaS dependencies or uploading raw architectural PDFs into a free-tier database). This meta-ADR establishes the decision-making criteria, structural format, and lifecycle rules governing every ADR in this repository.

# **2. Core Decision Principles (The 6 Engineering Filters)**

Every architectural choice across Project Kass is evaluated against six non-negotiable filters before a technology or pattern is approved:

1. **$0 MXN/Month Baseline & Transparent Scaling Triggers:**
   * All baseline infrastructure must operate at **$0 MXN/month** within legitimate free tiers. Platforms requiring mandatory recurring USD subscriptions (e.g., Webflow, Framer, Monograph) are rejected.
   * Whenever a chosen service has a realistic paid upgrade ceiling (such as Supabase Pro at $25 USD/month or Sanity scaling at ~$15 USD/month), the exact threshold that triggers an upgrade is explicitly documented for the client.
2. **Zero-Ops Solo Maintainability:**
   * Managed SaaS/PaaS platforms (Vercel, Sanity Content Lake, Supabase) are favored over self-hosted servers (VPS, EC2, self-hosted Strapi) to eliminate OS patching, server administration, and recurring hosting bills.
   * Consolidating the public magazine, `/studio`, `/admin`, and `/portal` into a single Next.js repository minimizes deployment complexity and context switching within an 8–12 hour/week schedule.
3. **Production Failure-Mode First (Free-Tier Reality Check):**
   * Technologies are evaluated by the operational limits that actually break small production apps first—not just headline marketing quotas.
   * Examples include mitigating Supabase's 7-day inactivity pause and 2-email/hour default SMTP cap, avoiding HTTP `301` browser caching on dynamic `/qr` redirects, and enforcing metadata-only external URLs for 50–200 MB architectural drawings.
4. **Cross-ADR System Integrity:**
   * Each ADR must verify that its design does not create hidden load, security gaps, or billing pressure on previously accepted ADRs.
   * For example, ADR 002 embeds Sanity Studio directly into the ADR 001 Next.js deployment; ADR 003 isolates client data via PostgreSQL Row-Level Security (RLS) rather than shared views; and ADR 004 keeps raw QR/page analytics out of the 500 MB Supabase database.
5. **Clean Contractual Handoff ("Why Not X?"):**
   * Every ADR explicitly documents rejected and deferred alternatives alongside their cost and trade-offs. This satisfies the contractual developer-independence clause and prevents future engineers from re-debating settled constraints.
6. **Built-In Verification (SDET Quality Gates):**
   * No architectural decision is complete without a concrete verification plan. Every ADR maps its Functional (FR) and Non-Functional Requirements (NFR) into testable QA gates—covering Core Web Vitals (LCP <= 2.0s, CLS < 0.05), multi-breakpoint viewport shifts, RLS permission boundary tests, and end-to-end client workflows—directly de-risking the contractual **60-day post-launch bug warranty**.

# **3. Decision: Standardized 6-Section ADR Format**

All architectural decisions for Project Kass will be recorded as numbered, immutable documents (`ADR 001`, `ADR 002`, etc.) using the following standardized blueprint:

| Section | Required Content | Purpose |
| :---- | :---- | :---- |
| **Header Metadata** | Status (Proposed, Accepted, or Superseded), Date, Author/Decider, Project | Establishes ownership and lifecycle state. |
| **1. Context & Problem Statement** | Business/UX goal from the Master PRD translated into technical, security, and budget constraints | Grounds the decision in real project requirements. |
| **2. Requirements (FR & NFR)** | Numbered Functional Requirements (what it does) and Non-Functional Requirements (speed, security, cost, handoff) | Creates objective pass/fail criteria for evaluating options. |
| **3. Decision & Architectural Rationale** | Clear statement of the chosen stack/pattern plus numbered technical justifications tied back to the FRs/NFRs | Makes the final call unambiguous at a glance. |
| **4. Alternatives Considered & Costs** | Comparative table showing Architecture Model, Initial Monthly Cost, Scaling Cost, and Verdict (Accepted / Rejected / Deferred) | Prevents future engineers from repeating rejected trade-offs and keeps client costs transparent. |
| **5. Technical Contract & Guardrails** | Concrete schemas, RLS policies, routing specs, or free-tier mitigations | Bridges architecture directly into implementation with zero ambiguity. |
| **6. Phased Task Matrix** | Sequential breakdown across Phase A: Development, Phase B: QA (SDET Perspective), and Phase C: Deployment & Handoff | Aligns execution with side-project bandwidth, QA gates, and Loom/README handoff deliverables. |

# **4. ADR Lifecycle & Governance Rules**

* **When to Write an ADR:** Draft a new ADR whenever a decision introduces a new external service, database schema, security boundary, cost tier, or cross-cutting routing pattern. Do not write ADRs for minor UI tweaks or routine component refactors.
* **Immutability & Superseding:** Once an ADR is marked Accepted and implemented, do not silently rewrite its history. If a major architectural pivot occurs (such as moving from Notion to a custom Supabase portal or migrating off Vercel Hobby), either append a dated addendum (for operational guardrails) or issue a new ADR that marks the earlier one Superseded by ADR XXX.
* **Repository & Client Handoff:** All accepted ADRs live in the project repository under `/docs/adr/` and are referenced from the root `README.md` delivered at final handoff.

# **5. Project Kass ADR Index**

| ADR | Title | Scope / Core Stack | Status |
| :--- | :--- | :--- | :--- |
| **[ADR 000](./ADR-000-governance.md)** | ADR Governance & Decision-Making Framework | Decision filters, template, and lifecycle rules | Accepted |
| **[ADR 001](./ADR-001-frontend-hosting.md)** | Frontend Framework, Magazine Engine & Hosting | Next.js (App Router) + Tailwind CSS + Vercel | Accepted |
| **[ADR 002](./ADR-002-headless-cms.md)** | Headless CMS Engine & Maintenance Cost Model | Sanity.io (`/studio`) + Verso/Recto schema | Accepted |
| **[ADR 003](./ADR-003-admin-client-portal.md)** | Unified Admin Dashboard & Client Portal | Next.js + Supabase (PostgreSQL, Auth, RLS) + Free-Tier Guardrails | Accepted |
| **[ADR 004](./ADR-004-qr-routing-analytics.md)** | Dynamic QR Routing, UTM Attribution & Analytics | Next.js `/qr` Edge Route (`307`) + Sanity Singleton + Vercel Analytics | Accepted |
| **[ADR 005](./ADR-005-transactional-email.md)** | Transactional Email & Notification Pipeline | Resend Custom SMTP for Supabase Auth & Next.js `/contact` / `/portal` alerts | Accepted |
| **[ADR 006](./ADR-006-media-asset-storage.md)** | Media, Vector Blueprints & External Asset Storage Strategy | Three-tier split: Sanity CDN + SVG Lightbox + External Cloud Links | Accepted |
| **[ADR 007](./ADR-007-qa-ci-ops.md)** | QA Automation, E2E Testing & CI/CD Ops | Playwright matrix, Lighthouse CI gates, GitHub Actions keep-alive & `pg_dump` backups | Accepted |

