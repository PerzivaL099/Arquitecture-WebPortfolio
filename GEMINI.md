# Project Kass — Agent Engineering Guide

## Project Overview
Unified Next.js (App Router) + TypeScript + Tailwind CSS application for Kass Architecture Studio:
- `/` — Public dual-page editorial magazine portfolio (Sanity.io CMS at `/studio`)
- `/admin` — Internal Studio Command Center (Supabase PostgreSQL + Auth)
- `/portal` — Isolated Client Portal (enforced via PostgreSQL RLS)
- `/qr` — Dynamic Edge redirect route for printed business cards

## Hard Architectural Guardrails (Never Violate)
1. **$0/month baseline:** Never introduce paid SaaS dependencies or self-hosted servers.
2. **Metadata-only Supabase:** Never upload PDFs, CAD files, or images to Supabase Storage or Postgres columns. Client deliverables strictly use validated `https://` external cloud URLs.
3. **Strict RLS isolation:** Clients may only query their own project (omitting `internal_financials`, `contractor_rfis`, and `WIP` deliverables) and may only update `client_signed_off` / `signed_off_at`.
4. **Dynamic `/qr` caching:** Always return HTTP `307 Temporary Redirect` with `Cache-Control: no-store` (never `301`), reading the target from Sanity `siteSettings` with a `/` fallback.
5. **Non-blocking email:** Resend email failures must never block or roll back Supabase database writes.
6. **Core Web Vitals & Responsive Breakpoints:** Dual-page spread at `>=1024px`, swipe on tablet (`768px–1024px`), vertical unroll `<768px` with zero horizontal overflow (`LCP <= 2.0s`, `CLS < 0.05`).

## Documentation Index (Read Before Implementing)
Before modifying a subsystem, read its corresponding ADR in `/docs/adr/`:
- Governance & principles: `/docs/adr/ADR-000-governance.md`
- Frontend, magazine spread & Vercel: `/docs/adr/ADR-001-frontend-hosting.md`
- Sanity Studio & `projectSpread` schema: `/docs/adr/ADR-002-headless-cms.md`
- Supabase schema, Auth, RLS & Free Tier guardrails: `/docs/adr/ADR-003-admin-client-portal.md`
- `/qr` Edge route, UTM persistence & analytics: `/docs/adr/ADR-004-qr-routing-analytics.md`
- Resend custom SMTP & notification triggers: `/docs/adr/ADR-005-transactional-email.md`
- Sanity CDN, SVG lightbox & external link validation: `/docs/adr/ADR-006-media-asset-storage.md`
- Playwright E2E, Lighthouse CI & GitHub Actions cron ops: `/docs/adr/ADR-007-qa-ci-ops.md`