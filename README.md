# Kass Architecture Studio — Digital Magazine Portfolio & Studio Portal

Unified **Next.js (App Router)** web application combining Kass Architecture Studio's public dual-page editorial magazine portfolio, embedded **Sanity.io** CMS (`/studio`), internal **Admin Command Center** (`/admin`), isolated **Client Portal** (`/portal`), and dynamic **Business Card QR Router** (`/qr`).

Built for **$0 MXN/month** baseline operating costs, zero server maintenance, and clean developer handoff.

---

## Architecture Overview

| Route | Purpose | Primary Engine | Access |
| :--- | :--- | :--- | :--- |
| `/` & `/projects/[slug]` | Public dual-page editorial magazine portfolio (Verso/Recto spreads) | Next.js + Sanity CDN (`next/image`) | Public |
| `/about` & `/contact` | Studio ethos, bio, and structured project inquiry intake | Next.js + Supabase (`inquiries`) + Resend | Public |
| `/qr` | Dynamic Edge redirect (`307`) for printed business cards with UTM injection | Next.js Edge Route + Sanity `siteSettings` | Public |
| `/studio` | Embedded Headless CMS for publishing magazine issues & repointing `/qr` | Sanity Studio v3 | Admin (Kass) |
| `/admin` | Master Studio Command Center (pipeline, leads, deliverables, financials) | Next.js + Supabase (PostgreSQL + Auth) | `role = 'admin'` |
| `/portal` | Isolated Client Portal (5-phase roadmap, sign-off gates, approved links) | Next.js + Supabase (PostgreSQL RLS) | `role = 'client'` |

### Architecture Decision Records (`/docs/adr/`)
All major engineering, security, and cost decisions are documented under `/docs/adr/`:
- **[PRD](./docs/PRD.md):** Master Product Specification, UX flows, and MVP scope
- **[ADR 000](./docs/adr/ADR-000-governance.md):** ADR Governance & 6 Engineering Filters
- **[ADR 001](./docs/adr/ADR-001-frontend-hosting.md):** Next.js App Router + Tailwind CSS + Vercel Hosting
- **[ADR 002](./docs/adr/ADR-002-headless-cms.md):** Sanity.io Headless CMS (`/studio`) & `projectSpread` Schema
- **[ADR 003](./docs/adr/ADR-003-admin-client-portal.md):** Unified Admin/Client Portal (Supabase + RLS + Free-Tier Guardrails)
- **[ADR 004](./docs/adr/ADR-004-qr-routing-analytics.md):** Dynamic `/qr` Edge Routing, UTM Attribution & Vercel Analytics
- **[ADR 005](./docs/adr/ADR-005-transactional-email.md):** Resend Custom SMTP (Supabase Auth) & Notification Pipeline
- **[ADR 006](./docs/adr/ADR-006-media-asset-storage.md):** Three-Tier Asset Strategy (Sanity CDN, SVG Lightbox, External Cloud Links)
- **[ADR 007](./docs/adr/ADR-007-qa-ci-ops.md):** Playwright E2E/RLS Suite, Lighthouse CI & GitHub Actions Cron Ops

---

## Hard Operational Guardrails

1. **Metadata-Only Supabase:** Never upload architectural PDFs, CAD/BIM sets, or images to Supabase Storage or Postgres columns. Keep drawings in Google Drive / Dropbox / BIMcloud and store only validated `https://` URLs in Supabase.
2. **Custom SMTP Required:** Supabase Auth must route through Resend (`smtp.resend.com`) to bypass Supabase's 2-email/hour testing cap.
3. **Never Cache `/qr` Permanently:** `/qr` must always return HTTP `307 Temporary Redirect` with `Cache-Control: no-store` (never `301`).
4. **Non-Blocking Email:** Resend failures must never roll back or block database writes on `/contact` or `/portal`.

---

## Local Development Setup

### Prerequisites
- Node.js `>= 20.x`
- npm / pnpm
- Accounts: Sanity.io, Supabase, Resend, Vercel

### 1. Install Dependencies
```bash
npm install