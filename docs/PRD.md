# Project Kass — Master Product Requirements Document (PRD)

- **Project:** Kass Architecture Studio — Digital Magazine Portfolio & Unified Studio Portal
- **Client:** Kassandra Romanillo (Principal Architect / Studio Lead)
- **Lead Software Engineer:** Mario Eduardo Estrada Sanchez
- **Status:** Finalized Specification (Aligned with ADR 000–007)

---

## 1. Executive Summary & Ecosystem Vision

Project Kass positions the architectural practice as design-led, detail-oriented, and technologically modern. Rather than a generic web gallery paired with disconnected third-party tools, the entire ecosystem operates inside **one unified web application** built around three pillars:

1. **Public Editorial Magazine Portfolio (`/`):** Presents architectural commissions as tactile, dual-page magazine spreads tracing each project from 3D concept and raw construction to finished photography and spatial narrative.
2. **Master Studio Command Center (`/admin` & `/studio`):** Gives Kass full autonomous control to publish new magazine issues, repoint her physical business card QR code, triage incoming leads, and track all active architectural commissions in one place.
3. **Isolated Client Portal (`/portal`):** Provides each signed client a branded, private window into their project's 5-phase architectural roadmap, approved drawing links, interactive milestone sign-offs, and meeting logs—with strict database-level isolation from internal studio financials and other clients.

---

## 2. Public Portfolio: The Architectural Magazine Concept

### Information Architecture & Sitemap
- **`/` (Home):** Editorial hero statement, flagship issue spotlight, design ethos, and direct entry into the magazine reader.
- **`/projects`:** Filterable project index (*Residential*, *Commercial*, *Renovation*, *Interior*, *Unbuilt*).
- **`/projects/[slug]`:** Dual-page magazine spread reader for each project.
- **`/about`:** Principal bio, studio philosophy, awards/press, and practice methodology.
- **`/contact`:** Structured project inquiry form capturing typology, budget range, site location, timeline, and hidden `utm_source`.
- **`/qr`:** Managed dynamic redirect endpoint printed on physical presentation cards.
- **`/studio`:** Embedded Sanity.io CMS for autonomous publishing.
- **`/admin` & `/portal`:** Authenticated studio management and client dashboards.

### Dual-Page Spread Structure (`projectSpread`)
Each project operates as a synchronized two-page feature story:
- **Left Page — Verso (The Process & Technicals):**
  - 3D concept renders and volumetric massing models
  - Active on-site construction WIP photography (formwork, framing, concrete pours)
  - High-contrast 2D architectural drawings (floor plans, cross-sections, axonometrics) with zoom/pan lightbox inspection
  - Technical metadata matrix (Gross Floor Area, Location, Year, Typology, Collaborators)
- **Right Page — Recto (The Realization & Narrative):**
  - Full-bleed finished architectural hero photography
  - Macro detail vignettes (joinery, lighting, surface textures)
  - 150–250 word editorial narrative (site constraints, passive climatic strategy, brief resolution)
  - Tactile materiality swatch schedule

### Multi-Platform Responsive Adaptation
- **Desktop (`>= 1024px`):** Classic side-by-side 2-page open spread with horizontal transitions, keyboard navigation (`ArrowLeft` / `ArrowRight`), and spread thumbnails.
- **Tablet (`768px – 1024px`):** Horizontal touch-swipe navigation preserving the editorial pairing.
- **Mobile (`< 768px`):** Automatically unrolls into a continuous vertical editorial article flowing chronologically from concept/construction and floor plans into finished photography and narrative, with zero horizontal overflow.

---

## 3. Dynamic Business Card QR & Lead Attribution

- **Physical Card Asset:** Vector QR code (SVG/EPS, minimum 20 mm x 20 mm, Q/M error correction) encoding `https://<kass-domain>/qr`.
- **Dynamic Repointing:** Kass selects the target Magazine Issue (or custom path override) inside `/studio` (`siteSettings`) without reprinting cards or deploying code.
- **Redirect Mechanics:** `/qr` executes an Edge `307 Temporary Redirect` (`Cache-Control: no-store`) injecting `?utm_source=presentation_card&utm_medium=print`, falling back safely to `/` if unset.
- **Attribution Persistence:** Incoming UTM tags persist in `sessionStorage` and attach automatically to `/contact` submissions in Supabase `inquiries`.

---

## 4. Unified Admin Command Center (`/admin`) & Client Portal (`/portal`)

### Data Isolation & Role-Based Access Control
Enforced at the PostgreSQL layer via **Supabase Row-Level Security (RLS)**:
- **`admin` (Kass):** Full CRUD across all projects, incoming `/contact` leads, internal financials, contractor RFIs, `WIP` drawings, deliverables, and meeting logs.
- **`client` (Project Owners):** Scoped strictly to `client_id = auth.uid()`. Can view their live 5-phase roadmap, non-`WIP` drawing links (`For Client Review`, `Permit Set`, `IFC`), and meeting logs; can update **only** `client_signed_off` and `signed_off_at`. Zero visibility into other clients or internal studio financials.

### The 5 Architectural Phases & Sign-Off Gates
Every new project auto-seeds five standard architectural stages:
1. **Schematic Design** -> *Sign-Off 1: Approve Concept*
2. **Design Development** -> *Sign-Off 2: Approve Finishes*
3. **Construction Documents** -> *Sign-Off 3: Approve Permit Set*
4. **Permitting Review** -> *Sign-Off 4: City Clearance*
5. **Construction Administration** -> *Final Handover: Closeout & Photos*

### End-to-End Client Onboarding Workflow
1. Prospect scans `/qr` (or visits site) and submits `/contact`.
2. Submission writes to Supabase `inquiries`; Resend triggers an instant **New Inquiry Alert** to Kass and a confirmation receipt to the prospect.
3. Kass reviews the lead in `/admin`, conducts offline consultation, and executes the architectural agreement.
4. Kass clicks **Convert to Project** in `/admin`, linking the project's external cloud folder (Google Drive / Dropbox / BIMcloud), auto-seeding the 5 phases, and sending a branded Supabase/Resend magic-link invite.
5. Client logs into `/portal` to review drawings, read meeting notes, and check off phase sign-offs (triggering real-time updates in `/admin` and email alerts to Kass).

---

## 5. Non-Functional Requirements & Guardrails

- **Performance:** Mobile 4G Core Web Vitals `LCP <= 2.0s`, `CLS < 0.05`, Lighthouse Performance `>= 90`.
- **Operating Cost:** **$0 MXN/month** baseline using Vercel Hobby, Sanity Free, Supabase Free, Resend Free, and GitHub Actions Free.
- **Asset Separation:** Public photography on Sanity CDN (`next/image`); 2D blueprints in an XSS-safe `<img>` zoom/pan lightbox; 50–200 MB client drawing sets strictly as external cloud URLs in Supabase.
- **Automated Ops:** GitHub Actions workflows for PR CI/Playwright RLS tests, 3-day Supabase keep-alive pings, and weekly `pg_dump` backups.

---

## 6. MVP Scope Deliverables

- [ ] Responsive dual-page magazine portfolio loaded with initial pack of 3–5 flagship projects
- [ ] Embedded Sanity.io Studio (`/studio`) with validated Verso/Recto `projectSpread` and `siteSettings` schemas
- [ ] Dynamic `/qr` Edge redirect route + print-ready vector QR files (SVG/EPS)
- [ ] Structured `/contact` intake form wired to Supabase + Resend email alerts
- [ ] Unified `/admin` Studio Command Center and RLS-isolated `/portal` Client Portal
- [ ] Automated Playwright E2E/RLS test suite and GitHub Actions ops workflows
- [ ] Complete developer `README.md`, ADRs (`/docs/adr/`), and client Loom walkthrough videos

### 6.1 MoSCoW Scope Boundary (Fixed $7,000 MXN MVP Guardrail)

> Detailed requirement IDs (`FR-001`–`FR-024`, `NFR-001`–`NFR-014`), BDD/Gherkin Acceptance Criteria, and the Requirements Traceability Matrix live in [`docs/requirements/requirements-analysis.md`](./requirements/requirements-analysis.md).

- **Must Have (Non-Negotiable MVP Launch Gate):**
  - Public routes `/`, `/projects` (category filter), `/projects/[slug]` (desktop dual-page Verso/Recto spread, tablet swipe, mobile vertical unroll with zero horizontal overflow), `/about`, `/contact`.
  - Embedded `/studio` Sanity v3 CMS with strict Verso/Recto `projectSpread` validation and `siteSettings` singleton.
  - Interactive XSS-safe `<img>` zoom/pan lightbox for 2D vector blueprints (`ADR-006`).
  - Dynamic `/qr` Edge route (`307 Temporary Redirect`, `Cache-Control: no-store`, UTM injection, `/` fallback) + print-ready vector QR files (SVG/EPS).
  - `/contact` inquiry form persisting to Supabase `inquiries` with `sessionStorage` UTM attribution, honeypot/rate-limit guard, and non-blocking Resend alerts + prospect receipt.
  - `/admin` Command Center (leads inbox, convert-to-project with 5-phase auto-seed, external `https://` deliverable link manager, internal financials/RFIs, meeting logs) and `/portal` Client Portal strictly isolated by PostgreSQL RLS (`client` can update only `client_signed_off` / `signed_off_at` and never sees `WIP`, `internal_financials`, or `contractor_rfis`).
  - Custom Resend SMTP wired into Supabase Auth (SPF/DKIM/DMARC verified).
  - Automated Playwright E2E/RLS suite (`magazine-responsive`, `qr-attribution`, `portal-rls-security`, `email-resilience`), Lighthouse CI gates (`LCP <= 2.0s`, `CLS < 0.05`, `Performance >= 90`), and GitHub Actions ops (`supabase-keepalive.yml`, `supabase-backup.yml`).
- **Should Have (Included if Schedule Permits Within MVP):**
  - Optional `NEXT_PUBLIC_GA_ID` Google Analytics 4 toggle alongside Vercel Web Analytics.
  - Campaign query passthrough on `/qr?c=<campaign>` for print flyers/expos.
  - Spread thumbnail strip and keyboard shortcut hints on desktop `/projects/[slug]`.
- **Could Have (Post-MVP Enhancements — Tracked Separately):**
  - Multi-language (ES/EN) editorial toggle on public portfolio spreads.
  - Automated email digest reminders for overdue client sign-off milestones.
  - Public press/editorial PDF issue export.
- **Won't Have (Explicitly Out of Scope for Fixed-Fee MVP):**
  - Binary file uploads (PDF/CAD/BIM/images) to Supabase Storage or PostgreSQL (`ADR-003` / `ADR-006` hard prohibition).
  - Paid SaaS subscriptions or self-hosted VPS infrastructure (`ADR-000` `$0 MXN/month` baseline).
  - Online payment processing / client invoicing checkout (SPEI/invoicing stays offline; `/admin` stores lightweight financial notes only).
  - Real-time client chat/messaging threads or multi-architect team RBAC beyond `admin` + `client`.

### 6.2 Project Definition of Done (DoD)

A feature or user story is **Done** only when all of the following gates pass:
1. Linked to a tracked GitHub Issue (`Closes #<N>`) and implemented on a Conventional branch (`feat/<N>-...`, `fix/<N>-...`).
2. `npx tsc --noEmit` (zero errors), `npm run lint` (zero errors), and `npm run build` succeed cleanly.
3. Unit, integration/RLS, and Playwright E2E tests covering its Gherkin Acceptance Criteria pass locally and in CI.
4. All 6 Hard Architectural Guardrails in `GEMINI.md` and `ADR-000`–`ADR-007` are verified (zero live secrets, metadata-only Supabase, `/qr` `307 no-store`, non-blocking email, Core Web Vitals `LCP <= 2.0s` & `CLS < 0.05`).
5. PR self-reviewed against `knowledge/checklists/pre-merge-checklist.md`, CI green (`policy-gates` + `ci.yml`), and relevant docs/`CHANGELOG.md` updated.

---

## 7. Commercial Terms, Guardrails & Handoff

- **Total Project Fee:** **$7,000 MXN** fixed flat fee (50% kickoff retainer of $3,500 MXN; 50% final delivery of $3,500 MXN via SPEI).
- **Revision Policy:** Exactly **two (2) consolidated revision rounds** (Round 1: Design/Prototype Review; Round 2: Pre-Launch Staging).
- **Post-Launch Warranty:** **60 calendar days** of bug-fix coverage after launch for any technical defects or responsive display issues in the delivered code.
- **Ownership & Handoff:** 100% ownership of the codebase, domains, and cloud accounts transfers to Kass upon full payment, accompanied by developer-independent documentation. Lead developer retains a private read-only archival copy for safekeeping and portfolio attribution.