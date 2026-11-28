# Project Kass — System Design Document

- **Project:** Kass Architecture Studio — Digital Magazine Portfolio & Unified Studio Portal
- **SDLC Skill:** `03-software-architecture`
- **Author:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)
- **Date:** 2026-11-28
- **Status:** Accepted Baseline (Aligned with [`PRD.md`](../PRD.md), [`requirements-analysis.md`](../requirements/requirements-analysis.md), and [`ADR-000`](../adr/ADR-000-governance.md)–[`ADR-007`](../adr/ADR-007-qa-ci-ops.md))

---

## 1. Overview

Project Kass consolidates an architectural studio's public editorial magazine portfolio (`/`), embedded headless CMS (`/studio`), dynamic physical business-card QR router (`/qr`), internal studio command center (`/admin`), and strictly isolated client portal (`/portal`) into a **single Next.js (App Router) + TypeScript + Tailwind CSS deployment** on Vercel.

All baseline infrastructure operates at **$0 MXN/month** with zero self-hosted servers, database-enforced PostgreSQL Row-Level Security (RLS), non-blocking transactional email via Resend, and automated GitHub Actions QA/ops workflows protecting the contractual **60-day post-launch warranty**.

---

## 2. Goals & Non-Goals

### Goals
- **Unified Editorial & Portal Platform:** One repository and one domain serving public visitors, Kass (`admin`), and signed clients (`client`).
- **Hard `$0 MXN/month` Baseline:** Stay comfortably within Vercel Hobby, Sanity Free, Supabase Free, Resend Free, and GitHub Actions Free quotas with explicit scaling upgrade triggers.
- **Database-Enforced Multi-Tenant Privacy:** Guarantee via PostgreSQL RLS + restricted SQL views + update triggers that clients can never read other clients, studio financials, RFIs, or `WIP` deliverables.
- **Mobile 4G Performance:** Enforce `LCP <= 2.0s`, `CLS < 0.05`, and Lighthouse Performance `>= 90` for prospects scanning printed presentation cards.
- **Developer-Independent Handoff:** Complete documentation, accepted ADRs, typed schemas, and automated Playwright E2E/RLS tests for 100% ownership transfer.

### Non-Goals (Out of Scope for MVP)
- Uploading binary architectural PDFs, CAD/BIM sets, or images to Supabase Storage or PostgreSQL (`ADR-003` / `ADR-006`).
- Self-hosted servers (VPS/EC2) or paid recurring SaaS subscriptions (`ADR-000`).
- Online payment/checkout flows, real-time client chat, or multi-architect team roles beyond `admin` and `client`.

---

## 3. System Context Diagram (C4 Level 1)

```mermaid
flowchart TB
  Prospect["Prospective Client\n(Public Visitor / QR Card Scanner)"]
  Client["Signed Architectural Client\n(Authenticated role = client)"]
  Kass["Kassandra Romanillo\n(Principal Architect / role = admin)"]

  KassApp["Project Kass Platform\n(Unified Next.js App Router on Vercel)"]

  Sanity["Sanity.io Content Lake & CDN\n(Editorial Media + siteSettings)"]
  Supabase["Supabase\n(PostgreSQL + RLS + Auth)"]
  Resend["Resend\n(Custom SMTP + Transactional Email API)"]
  ExtCloud["External Cloud Storage\n(Google Drive / Dropbox / BIMcloud)"]
  VercelAnalytics["Vercel Web Analytics\n(Cookieless Traffic & Optional GA4)"]
  GHA["GitHub Actions\n(PR CI, Lighthouse, 3-Day Keep-Alive, Weekly pg_dump)"]

  Prospect -->|"Browses magazine, scans /qr, submits /contact"| KassApp
  Client -->|"Views 5-phase roadmap & signs off milestones at /portal"| KassApp
  Kass -->|"Publishes spreads at /studio; manages leads & projects at /admin"| KassApp

  KassApp -->|"GROQ queries & WebP/AVIF CDN images"| Sanity
  KassApp -->|"Auth sessions & RLS-scoped SQL via Supavisor"| Supabase
  KassApp -->|"Non-blocking alerts & inquiry receipts"| Resend
  Supabase -->|"Magic links & invites via Custom SMTP"| Resend
  Client -->|"Opens approved external https:// drawing links"| ExtCloud
  Kass -->|"Pastes external https:// folder & deliverable links"| KassApp
  KassApp -->|"Pageview & funnel events (no DB writes)"| VercelAnalytics
  GHA -->|"Runs Playwright/Lighthouse, SELECT 1 keep-alive & pg_dump"| Supabase
  GHA -->|"Runs PR quality & policy gates"| KassApp
```

---

## 4. Container & Subsystem Diagram (C4 Level 2)

```mermaid
flowchart LR
  subgraph ClientBrowser["Client Browser (Desktop >=1024px | Tablet 768-1024px | Mobile <768px)"]
    UI["Next.js App Router UI\n(RSC + Tailwind + BlueprintLightbox)"]
    SessionUTM["Client UTM Listener\n(sessionStorage)"]
  end

  subgraph VercelEdge["Vercel Hobby Deployment (Single Next.js Repo)"]
    PublicRoutes["Public Magazine Routes\n/, /projects, /projects/[slug], /about"]
    QRHandler["Edge Route Handler\n/qr (307 + no-store)"]
    ContactAction["Server Action\n/contact (Zod + Honeypot + Rate Limit)"]
    StudioApp["Embedded Sanity Studio v3\n/studio"]
    Middleware["Next.js Auth Middleware\n(/admin role=admin | /portal session)"]
    AdminPortal["Admin Command Center (/admin)\n& Client Portal (/portal)"]
    HealthAPI["Health Endpoint\n/api/health (SELECT 1)"]
  end

  subgraph DataAndServices["Managed External Services ($0/mo Free Tiers)"]
    SanityLake["Sanity Content Lake\n(projectSpread, siteSettings, CDN)"]
    SupaPool["Supabase Supavisor Pooler\n-> PostgreSQL + RLS + Auth"]
    ResendAPI["Resend SMTP & REST API\n(SPF / DKIM / DMARC)"]
  end

  UI --> PublicRoutes
  UI --> QRHandler
  SessionUTM --> ContactAction
  UI --> StudioApp
  UI --> Middleware --> AdminPortal

  PublicRoutes -->|"SSG/ISR GROQ + next/image"| SanityLake
  QRHandler -->|"Edge fetch (60s revalidate) + / fallback"| SanityLake
  StudioApp -->|"Validated schema writes"| SanityLake
  ContactAction -->|"1. INSERT inquiries"| SupaPool
  ContactAction -->|"2. Non-blocking try/catch"| ResendAPI
  AdminPortal -->|"RLS-enforced CRUD & Sign-Off"| SupaPool
  AdminPortal -->|"Non-blocking Sign-Off Alert"| ResendAPI
  SupaPool -->|"Custom SMTP Auth Emails"| ResendAPI
  HealthAPI -->|"Read-only ping"| SupaPool
```

---

## 5. Component & Route Contract Matrix

| Route / Endpoint | Method / Runtime | Auth / Access | Primary Data Store | Key Contract & Guardrails |
| :--- | :--- | :--- | :--- | :--- |
| `/` | `GET` (RSC / ISR) | Public | Sanity (`projectSpread`, `siteSettings`) | Editorial hero + flagship issue spotlight; `LCP <= 2.0s`, `CLS < 0.05`. |
| `/projects` | `GET` (RSC / ISR) | Public | Sanity (`projectSpread`) | Filterable by `typology` (`Residential`, `Commercial`, `Renovation`, `Interior`, `Unbuilt`). |
| `/projects/[slug]` | `GET` (RSC / SSG) | Public | Sanity (`projectSpread`) | Dual-page Verso/Recto spread (`>=1024px`), tablet swipe (`768px–1024px`), vertical unroll (`<768px`, zero horizontal overflow), XSS-safe `<img>` `<BlueprintLightbox/>`. |
| `/about` | `GET` (RSC / Static) | Public | Sanity / Static | Principal bio, studio philosophy, awards/press, 5-phase methodology. |
| `/contact` | `GET` + Server Action | Public (Rate-Limited) | Supabase (`inquiries`) + Resend | Zod validation + hidden honeypot + rate limit; hydrates `utm_source` from `sessionStorage`; DB insert commits before non-blocking Resend calls. |
| `/qr` | `GET` (Edge Route) | Public | Sanity (`siteSettings`) | Always HTTP **`307 Temporary Redirect`** + **`Cache-Control: no-store`**; appends `?utm_source=presentation_card&utm_medium=print` (+ optional `?c=`); falls back to `/` on any CMS error. |
| `/studio` | Embedded SPA | Sanity Auth (Kass) | Sanity Content Lake | Enforces paired Verso/Recto `projectSpread` schema, `hotspot: true`, blueprint size cap (`5 MB`), and leading-`/` validation on `qrCustomPathOverride`. |
| `/admin` | `GET` + Server Actions | Supabase Auth (`role = 'admin'`) | Supabase (all 6 tables) + Resend | Leads inbox, Convert to Project (auto-seeds 5 phases + sends magic link), metadata-only `https://` deliverable URLs, internal financials & RFIs, meeting logs. |
| `/portal` | `GET` + Server Actions | Supabase Auth (`role = 'client'`) | Supabase (RLS + `client_projects` view) + Resend | Read-only own project, 5-phase roadmap, non-`WIP` external links (`rel="noopener noreferrer"`), meeting logs; interactive sign-off updates **only** `client_signed_off` & `signed_off_at` + non-blocking alert to Kass. |
| `/api/health` | `GET` (Route Handler) | Public / Tokenized Cron | Supabase (`SELECT 1`) | Lightweight read-only query triggered every 3 days by `.github/workflows/supabase-keepalive.yml`. |

---

## 6. Data Model Summary

Full SQL DDL, Mermaid ER diagram, RLS policies, PostgreSQL triggers, and Sanity document schemas are specified in [`docs/database/supabase-schema-rls.md`](../database/supabase-schema-rls.md):

- **Supabase PostgreSQL (6 tables + 1 view):** `profiles`, `projects`, `client_projects` (view omitting `internal_financials` & `contractor_rfis`), `project_phases`, `deliverables`, `meeting_logs`, `inquiries`.
- **Sanity Content Lake (2 primary schemas):** `projectSpread` (Verso/Recto editorial issues) and `siteSettings` (singleton for `/qr` routing).

---

## 7. Security Design

| Layer | Control | ADR / Guardrail |
| :--- | :--- | :--- |
| **Authentication** | Supabase Auth (Email/Password + Magic Link) routed exclusively through Resend Custom SMTP (`smtp.resend.com`, SSL port `465`) with verified SPF, DKIM, and DMARC DNS records. | `ADR-003`, `ADR-005` |
| **Route Authorization** | Next.js `middleware.ts` validates session cookie and `profiles.role` before rendering `/admin/*` (`admin` only) or `/portal/*` (authenticated users). | `ADR-003` |
| **Database Isolation (RLS)** | Row-Level Security enabled on all 6 tables; `client` reads projects through `client_projects` view (omitting financials/RFIs), sees only `version_tag <> 'WIP'` deliverables, and is blocked by a `BEFORE UPDATE` trigger from altering any `project_phases` column other than `client_signed_off` / `signed_off_at`. | `ADR-003`, `ADR-007` |
| **Input & Asset Hygiene** | Zod schemas validate `https://` protocol on `cloud_folder_url` and `deliverables.file_url` (blocking `javascript:`/`data:`); SVG blueprints render via `<img>` (never `dangerouslySetInnerHTML`); `next.config.ts` locks `images.remotePatterns` to `cdn.sanity.io`. | `ADR-006` |
| **Abuse & Secret Protection** | `/contact` enforces hidden honeypot + rate limiting; Antigravity `PreToolUse` hooks + `.githooks/pre-commit` + `.github/workflows/pr-policy.yml` block live secrets, Supabase Storage uploads, and `/qr` `301` redirects. | `ADR-004`, `ADR-005`, `ADR-006` |

---

## 8. Scalability, Failure Modes & Free-Tier Upgrade Ceilings

| Service | Free-Tier Ceiling | Failure Mode Mitigated | Transparent Client Upgrade Trigger |
| :--- | :--- | :--- | :--- |
| **Vercel Hobby** | Commercial/studio baseline, 50k Web Analytics events/mo | Edge `/qr` `307` caching bugs prevented by `no-store`; `next/image` offloads resizing to Sanity CDN | Upgrade to Vercel Pro ($20 USD/mo) only if commercial team seats or bandwidth exceed Hobby limits |
| **Sanity Free** | 10 GB assets, generous API/CDN quotas | Blueprint upload cap (`5 MB`) + raster `hotspot` & WebP/AVIF compression | Upgrade (~$15 USD/mo) only if public portfolio exceeds 10 GB assets or high CDN traffic |
| **Supabase Free** | 500 MB DB, 50k MAU, 1 GB storage, 5 GB egress, Nano CPU, 7-day pause, no auto-backups | Supavisor pooling, metadata-only external URLs, 3-day keep-alive cron, weekly `pg_dump` cron, Resend Custom SMTP | Upgrade to **Supabase Pro ($25 USD/mo)** if DB > 500 MB or Kass wants native daily backups / SLA uptime |
| **Resend Free** | 3,000 emails/mo (100/day), 1 custom domain | Non-blocking `try/catch` email wrapper; `/contact` honeypot + rate limiting; Brevo documented as free fallback | Upgrade ($20 USD/mo) only if studio exceeds 3,000 transactional emails/month |
| **GitHub Actions** | 2,000 CI mins/mo (private) / unlimited (public) | PR CI kept `< 5 min` (~60 mins/mo total including scheduled cron jobs) | Effectively `$0 MXN/month` indefinitely |
