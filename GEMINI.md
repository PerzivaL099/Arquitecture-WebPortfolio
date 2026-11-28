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
Before modifying a subsystem, read its corresponding specification or ADR:
- Requirements & RTM (`02`): `/docs/PRD.md` & `/docs/requirements/requirements-analysis.md`
- System Design & C4 (`03`): `/docs/architecture/system-design.md`
- Supabase Schema & RLS (`03`): `/docs/database/supabase-schema-rls.md`
- Roadmap & Sprint 1 Plan (`04`/`05`): `/docs/planning/roadmap.md` & `/docs/planning/sprint-1-plan.md`
- Kickoff Checklist: `/docs/project-kickoff.md`
- Governance & principles: `/docs/adr/ADR-000-governance.md`
- Frontend, magazine spread & Vercel: `/docs/adr/ADR-001-frontend-hosting.md`
- Sanity Studio & `projectSpread` schema: `/docs/adr/ADR-002-headless-cms.md`
- Supabase schema, Auth, RLS & Free Tier guardrails: `/docs/adr/ADR-003-admin-client-portal.md`
- `/qr` Edge route, UTM persistence & analytics: `/docs/adr/ADR-004-qr-routing-analytics.md`
- Resend custom SMTP & notification triggers: `/docs/adr/ADR-005-transactional-email.md`
- Sanity CDN, SVG lightbox & external link validation: `/docs/adr/ADR-006-media-asset-storage.md`
- Playwright E2E, Lighthouse CI & GitHub Actions cron ops: `/docs/adr/ADR-007-qa-ci-ops.md`

## Active SDLC State & Handoff Memory
> **Full plan:** Read `/docs/planning/roadmap.md`, `/docs/planning/sprint-1-plan.md`, and `/knowledge/SDLC-LIFECYCLE.md` before starting Sprint 1.

- **Completed (Define Stage 100% Complete):**
  - `00-agent-setup` (PR #1 & PR #4; `gh` CLI authenticated and all 20 SDLC labels seeded)
  - `01-requirements-gathering` (`docs/PRD.md` with MoSCoW scope & DoD)
  - `02-requirements-analysis` (`docs/requirements/requirements-analysis.md` — `FR-001`–`FR-024`, `NFR-001`–`NFR-014`, Gherkin ACs, RTM; PR #6)
  - `03-software-architecture` (`ADR-000`–`ADR-007` Accepted in English; `docs/architecture/system-design.md`; `docs/database/supabase-schema-rls.md`; `docs/project-kickoff.md`; PR #6)
  - `04-project-planning` & `05-ticket-management` (GitHub Milestones M1–M5, 15 INVEST Issues `#8`–`#22`, `docs/planning/roadmap.md`, `docs/planning/sprint-1-plan.md`; Issue #7)
- **Next Recommended Work (Sprint 1 / Milestone M1):** Start with **Issue `#8`** (`06-implementation-planning` → `07-code-implementation` Next.js App Router + Tailwind + TypeScript scaffold), followed by **Issue `#9`** (`12-test-strategy` + Playwright/Lighthouse harnesses) and **Issue `#10`** (`14-cicd-pipelines` `ci.yml`, `lighthouse.yml`, `supabase-keepalive.yml`, `supabase-backup.yml`).
