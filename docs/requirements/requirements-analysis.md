# Project Kass — Requirements Analysis, Acceptance Criteria & Traceability Matrix

- **Project:** Kass Architecture Studio — Digital Magazine Portfolio & Unified Studio Portal
- **SDLC Skill:** `02-requirements-analysis`
- **Source Baseline:** [`docs/PRD.md`](../PRD.md) and Accepted ADRs [`ADR-000`](../adr/ADR-000-governance.md)–[`ADR-007`](../adr/ADR-007-qa-ci-ops.md)
- **Date:** 2026-11-28
- **Status:** Approved Baseline (Ready for `04-project-planning` & `05-ticket-management`)

---

## 1. Unified Functional Requirements Catalog (`FR-001`–`FR-024`)

Consolidates and deduplicates all per-ADR requirements (previously restarting at `FR-01` in each ADR) into a single globally unique registry.

| ID | Domain | Requirement Statement | Source | MoSCoW |
| :--- | :--- | :--- | :--- | :--- |
| **FR-001** | Public Portfolio | Render Home (`/`) with editorial hero statement, flagship issue spotlight, design ethos, and direct entry to the magazine reader. | PRD §2, ADR-001 | Must |
| **FR-002** | Public Portfolio | Render filterable `/projects` index supporting categories: *Residential*, *Commercial*, *Renovation*, *Interior*, *Unbuilt*. | PRD §2, ADR-001 | Must |
| **FR-003** | Spread Engine | Render `/projects/[slug]` as synchronized dual-page spreads (Verso: 3D renders, WIP construction, 2D blueprints, metadata matrix; Recto: finished hero photography, macro vignettes, 150–250 word narrative, materiality swatches) on desktop (`>= 1024px`). | PRD §2, ADR-001 | Must |
| **FR-004** | Spread Navigation | Support keyboard (`ArrowLeft` / `ArrowRight`) navigation and spread thumbnail selection on desktop (`>= 1024px`), plus horizontal touch-swipe on tablet (`768px–1024px`). | PRD §2, ADR-001 | Must |
| **FR-005** | Mobile Adaptation | Automatically unroll dual-page spreads into a single chronological vertical editorial article below `768px` with zero horizontal scroll overflow (`scrollWidth <= clientWidth`). | PRD §2, ADR-001, ADR-007 | Must |
| **FR-006** | Blueprint Lightbox | Render Verso 2D architectural drawings (SVG/high-DPI WebP) in an interactive zoom/pan lightbox modal (`+`, `-`, `Reset`, `Esc`, mobile pinch-to-zoom) using an `<img>` element (never raw `dangerouslySetInnerHTML`). | PRD §2, ADR-001, ADR-006 | Must |
| **FR-007** | Public About | Render `/about` with principal architect bio, studio philosophy, awards/press, and 5-phase practice methodology. | PRD §2 | Must |
| **FR-008** | Headless CMS | Embed Sanity Studio v3 at `/studio` inside the Next.js App Router deployment for autonomous publishing without code deploys. | PRD §2, ADR-002 | Must |
| **FR-009** | Spread Validation | Enforce TypeScript schema validation on `projectSpread` in `/studio` requiring paired Verso/Recto fields, `hotspot: true` on raster images, and blueprint upload caps (soft warning `> 2 MB`, hard cap `5 MB`). | ADR-002, ADR-006 | Must |
| **FR-010** | Editorial Preview | Allow Kass to preview desktop spread and mobile vertical order before publishing in `/studio`. | ADR-002 | Should |
| **FR-011** | Dynamic QR Config | Provide a `siteSettings` singleton in `/studio` exposing `qrTargetIssue` (reference), `qrCustomPathOverride` (validated relative path starting with `/`), and `qrDefaultUtmCampaign`. | PRD §3, ADR-004 | Must |
| **FR-012** | Dynamic QR Edge Route | Expose `/qr` Edge Route Handler returning HTTP `307 Temporary Redirect` + `Cache-Control: no-store` to the active Sanity target with `?utm_source=presentation_card&utm_medium=print` (and optional `?c=` campaign passthrough), falling back safely to `/` on CMS failure. | PRD §3, ADR-004 | Must |
| **FR-013** | Print QR Assets | Deliver print-ready vector QR files (SVG & EPS/PDF) encoding `https://<kass-domain>/qr` with Error Correction Level Q/M and `>= 20 mm x 20 mm` quiet-zone spec. | PRD §3, ADR-004 | Must |
| **FR-014** | UTM Session Persistence | Persist incoming `utm_source` and `utm_medium` query params in `sessionStorage` on landing and attach them silently to `/contact` inquiry submissions. | PRD §3, ADR-004 | Must |
| **FR-015** | Inquiry Intake Form | Expose structured `/contact` form capturing prospect name, email, typology, budget range, site location, timeline, and hidden `utm_source`, persisting to Supabase `inquiries` with honeypot + rate-limit spam protection. | PRD §2, ADR-003, ADR-005 | Must |
| **FR-016** | Transactional Alerts | Send non-blocking Resend emails on `/contact` submission (New Inquiry Alert with `utm_source` badge to Kass + Confirmation Receipt to prospect) and on `/portal` phase sign-off (Alert to Kass). | PRD §4, ADR-005 | Must |
| **FR-017** | Auth & Role Guard | Authenticate users via Supabase Auth (Email/Password + Magic Link routed through Resend custom SMTP) with Next.js middleware guarding `/admin/*` (`role === 'admin'`) and `/portal/*` (authenticated session). | PRD §4, ADR-003, ADR-005 | Must |
| **FR-018** | Admin Command Center | Provide `/admin` dashboard for `admin` (Kass) with full CRUD over projects pipeline, `/contact` leads inbox, internal financials, contractor RFIs, deliverables, and meeting logs. | PRD §4, ADR-003 | Must |
| **FR-019** | One-Click Onboarding | Provide "Convert to Project" flow in `/admin` that creates a `projects` record with validated `https://` `cloud_folder_url`, auto-seeds the 5 standard architectural phases in `project_phases`, and sends a branded Supabase/Resend magic-link invite to the client. | PRD §4, ADR-003 | Must |
| **FR-020** | External Deliverable Links | Enforce metadata-only deliverable management in `/admin`: strictly validated `https://` `file_url` + version tag (`WIP`, `For Client Review`, `Permit Set`, `IFC`) with inline sharing-permission hint — never `<input type="file">`. | PRD §4, ADR-003, ADR-006 | Must |
| **FR-021** | Client Portal Dashboard | Provide `/portal` dashboard scoped via PostgreSQL RLS to `client_id = auth.uid()`, displaying the client's 5-phase roadmap, non-`WIP` deliverable links (`rel="noopener noreferrer"`), and chronological meeting logs while omitting `internal_financials` and `contractor_rfis`. | PRD §4, ADR-003, ADR-006 | Must |
| **FR-022** | Client Sign-Off Gate | Allow authenticated `client` users in `/portal` to toggle `client_signed_off` and record `signed_off_at` on their own project phases (blocking edits to any other column or project) and reflect timestamps live in `/admin`. | PRD §4, ADR-003 | Must |
| **FR-023** | Web Analytics | Enable cookieless Vercel Web Analytics in root layout (with optional `NEXT_PUBLIC_GA_ID` GA4 toggle) without logging pageviews to Supabase. | ADR-004 | Must (Vercel) / Should (GA4) |
| **FR-024** | Automated Free-Tier Ops | Provide GitHub Actions workflows for PR CI (`ci.yml`), Lighthouse audits (`lighthouse.yml`), 3-day Supabase keep-alive (`supabase-keepalive.yml`), and weekly encrypted `pg_dump` backup (`supabase-backup.yml`). | PRD §5, ADR-003, ADR-007 | Must |

---

## 2. Unified Non-Functional Requirements Catalog (`NFR-001`–`NFR-014`)

| ID | Category | Requirement & Measurable Threshold | Source | MoSCoW |
| :--- | :--- | :--- | :--- | :--- |
| **NFR-001** | Performance | Mobile 4G Core Web Vitals: `LCP <= 2.0s`, `CLS < 0.05`, Lighthouse Performance `>= 90` on `/`, `/projects/[slug]`, and `/contact`. | PRD §5, ADR-001, ADR-007 | Must |
| **NFR-002** | Media Optimization | Serve all editorial raster images via Sanity CDN + `next/image` (WebP/AVIF, responsive `srcset`, LQIP blur-up, `images.remotePatterns` locked to `cdn.sanity.io`). | ADR-001, ADR-006 | Must |
| **NFR-003** | Cost Baseline | Maintain `$0 MXN/month` baseline operating cost across Vercel Hobby, Sanity Free, Supabase Free, Resend Free, and GitHub Actions Free, with upgrade triggers documented. | PRD §5, ADR-000 | Must |
| **NFR-004** | Database Isolation | Enforce PostgreSQL Row-Level Security (RLS) so direct PostgREST calls from `Client A` cannot read `Client B`, `internal_financials`, `contractor_rfis`, or `WIP` deliverables, nor mutate non-sign-off columns. | PRD §4, ADR-003, ADR-007 | Must |
| **NFR-005** | Storage Boundary | Strictly prohibit uploading PDFs, CAD/BIM sets, or images to Supabase Storage or Postgres columns (enforced via code review, `.agents` hook, and `pr-policy.yml`). | PRD §5, ADR-003, ADR-006 | Must |
| **NFR-006** | Redirect Cache Hygiene | Never cache `/qr` permanently (`307 Temporary Redirect` + `Cache-Control: no-store`, never `301`, enforced via `.agents` hook, `pr-policy.yml`, and Playwright). | ADR-004, ADR-007 | Must |
| **NFR-007** | Zero Analytics DB Bloat | Never write raw `/qr` scans or pageview events into Supabase PostgreSQL (protecting 500 MB DB & 5 GB egress limits). | ADR-004 | Must |
| **NFR-008** | Email Deliverability | Authenticate sending domain with SPF, DKIM, and DMARC (`PASS` on Gmail and Outlook/iCloud) and bypass Supabase's 2-email/hr cap via Resend custom SMTP. | ADR-005 | Must |
| **NFR-009** | Non-Blocking Resilience | Resend/SMTP outages must never block or roll back Supabase inserts/updates on `/contact` or `/portal`. | ADR-005, ADR-007 | Must |
| **NFR-010** | Input & SVG Security | Validate external deliverable URLs strictly as `https://` via Zod (reject `javascript:`/`data:`); render SVG blueprints in `<img>` (blocking inline `<script>` XSS); protect `/contact` with honeypot + rate limiting. | ADR-005, ADR-006 | Must |
| **NFR-011** | Connection Pooling | Route Next.js server-side Supabase queries through Supavisor connection pooler (avoiding Nano compute connection exhaustion). | ADR-003 | Must |
| **NFR-012** | CI Feedback Speed | Complete PR CI checks (`tsc --noEmit`, `lint`, `build`, smoke/RLS Playwright specs) in `< 5 minutes`. | ADR-007 | Must |
| **NFR-013** | Maintainability & Handoff | Strict TypeScript codebase, auto-generated Supabase DB types, full `README.md`, accepted ADRs, and client Loom walkthrough videos for 100% ownership transfer. | PRD §7, ADR-000 | Must |
| **NFR-014** | Warranty Protection | Automated Playwright E2E/RLS regression suite protects the contractual 60-day post-launch bug warranty and 2 consolidated revision rounds. | PRD §7, ADR-007 | Must |

---

## 3. Conflict Detection & Gap Analysis

| # | Conflict / Gap Identified | Affected Reqs | Resolution Baked Into Architecture |
| :--- | :--- | :--- | :--- |
| **1** | **Dynamic `/qr` vs. Supabase 7-day inactivity pause:** Storing QR target in Supabase would risk broken business-card scans if Postgres paused. | FR-011, FR-012, NFR-003 | Store `siteSettings` in **Sanity Content Lake** (no inactivity pause) + edge cache with 60s revalidate/webhook + safe `/` fallback (`ADR-004`). |
| **2** | **Client onboarding magic links vs. Supabase 2-email/hr default SMTP cap:** Built-in Supabase mailer fails real client invites. | FR-017, FR-019, NFR-008 | Wire **Resend Custom SMTP** (`smtp.resend.com`, 3,000 emails/mo free) into Supabase Auth on Day 1 (`ADR-005`). |
| **3** | **50–200 MB architectural CAD/PDF sets vs. Supabase 1 GB storage / 5 GB egress cap:** Uploading drawings exhausts free tier in days. | FR-020, NFR-003, NFR-005 | Enforce **metadata-only Supabase** with Zod-validated `https://` external links to Google Drive / Dropbox / BIMcloud (`ADR-006`). |
| **4** | **Client `UPDATE` on `project_phases` vs. column-level immutability:** Standard PostgreSQL row-level RLS `UPDATE` policy allows updating *any* column in the matched row unless restricted. | FR-022, NFR-004 | Enforce column-level immutability via a **`BEFORE UPDATE` PostgreSQL trigger** (or dedicated `SECURITY DEFINER` RPC `sign_off_project_phase`) rejecting changes to `phase_number`, `phase_name`, `status`, or `project_id` by non-`admin` callers (detailed in [`docs/database/supabase-schema-rls.md`](../database/supabase-schema-rls.md)). |
| **5** | **CAD-exported SVGs vs. XSS risk:** Inline SVG rendering via `dangerouslySetInnerHTML` executes embedded `<script>` tags. | FR-006, NFR-010 | Render SVG blueprints strictly inside an `<img>` tag wrapped in a zoom/pan lightbox (`ADR-006`). |
| **6** | **Public `/contact` form vs. Resend 100-email/day free quota:** Automated spam bots could exhaust daily transactional email quota. | FR-015, FR-016, NFR-010 | Add hidden honeypot field + lightweight IP/session rate limiting on the `/contact` Server Action before DB insert or Resend call (`ADR-005`). |

---

## 4. INVEST User Stories & BDD/Gherkin Acceptance Criteria

### US-01: Responsive Dual-Page Editorial Magazine Spread (`/`, `/projects`, `/projects/[slug]`)
*As a prospective architectural client, I want to browse Kass's projects as a tactile dual-page magazine on desktop and a seamless vertical story on mobile so that I can appreciate both technical process and finished spaces on any device.*
*(Covers: `FR-001`–`FR-005`, `NFR-001`, `NFR-002`)*

- **Scenario 1 (Desktop Dual-Page Spread & Keyboard Navigation):**
  - **Given** a visitor opens `/projects/casa-nogal` on a `1440x900` desktop viewport
  - **When** the spread finishes loading and the visitor presses `ArrowRight`
  - **Then** the Verso (process/blueprints) and Recto (finished photography/narrative) panels render side-by-side, `ArrowRight` advances to the next spread pair, and `LCP <= 2.0s` with `CLS < 0.05`.
- **Scenario 2 (Mobile Continuous Vertical Unroll):**
  - **Given** a visitor opens `/projects/casa-nogal` on a `375x812` mobile viewport
  - **When** the page renders and the visitor scrolls through the full project
  - **Then** the dual-page spread unrolls vertically from concept/construction and blueprints into finished photography and narrative with zero horizontal overflow (`document.documentElement.scrollWidth <= window.innerWidth`).
- **Scenario 3 (Category Filtering on `/projects`):**
  - **Given** a visitor is on `/projects` with spreads across multiple typologies
  - **When** they select the `Residential` filter
  - **Then** only `Residential` project spreads are displayed, and selecting `All` restores the full index.

---

### US-02: XSS-Safe Vector Blueprint Lightbox (`/projects/[slug]`)
*As a prospective client inspecting a project's technical drawings, I want to zoom and pan high-resolution 2D floor plans without pixelation or page breakage.*
*(Covers: `FR-006`, `NFR-010`)*

- **Scenario 1 (Zoom/Pan & Dismissal):**
  - **Given** a visitor is viewing a project spread containing a 2D floor plan on the Verso page
  - **When** they click the blueprint thumbnail, click Zoom In (`+`), and press `Escape`
  - **Then** the lightbox opens displaying the vector drawing inside an `<img>` element, zooms crisply without layout shift, and closes cleanly on `Escape`.
- **Scenario 2 (SVG XSS Protection):**
  - **Given** an uploaded SVG asset contains an embedded `<script>` payload
  - **When** a visitor opens that blueprint in the lightbox
  - **Then** the blueprint is rendered via `<img src="...">` and zero inline script execution occurs.

---

### US-03: Autonomous Sanity Studio Publishing (`/studio`)
*As Kass (Studio Lead), I want to publish new magazine spreads and repoint my business card QR destination from `/studio` without touching code or breaking the visual layout.*
*(Covers: `FR-008`–`FR-011`)*

- **Scenario 1 (Valid Spread Publication):**
  - **Given** Kass is authenticated in `/studio` and creates a new `projectSpread` with required Verso assets, Recto hero photo (with hotspot), 150–250 word narrative, and metadata matrix
  - **When** she clicks **Publish**
  - **Then** Sanity accepts the document and the spread becomes live at `/projects/[slug]`.
- **Scenario 2 (Incomplete Spread Blocked):**
  - **Given** Kass creates a `projectSpread` missing its required Recto hero photo or Verso process asset
  - **When** she attempts to publish
  - **Then** Sanity Studio blocks publication with inline field-level validation errors.
- **Scenario 3 (QR Override Validation):**
  - **Given** Kass edits `siteSettings.qrCustomPathOverride`
  - **When** she enters an invalid path not starting with `/` (e.g., `http://evil.com`)
  - **Then** Sanity validation rejects the value and requires a relative path starting with `/`.

---

### US-04: Dynamic Business Card `/qr` Redirect & UTM Attribution (`/qr` → `/contact`)
*As Kass networking in person, I want my printed presentation card QR code to redirect immediately to my current featured issue and attribute resulting `/contact` inquiries to my printed cards.*
*(Covers: `FR-012`–`FR-014`, `FR-023`, `NFR-006`, `NFR-007`)*

- **Scenario 1 (Dynamic Edge 307 Redirect):**
  - **Given** `siteSettings` in Sanity points to `/projects/casa-nogal`
  - **When** a client requests `GET /qr` (with redirects disabled)
  - **Then** the response status is `307`, `Cache-Control` includes `no-store`, and `Location` resolves to `/projects/casa-nogal?utm_source=presentation_card&utm_medium=print`.
- **Scenario 2 (Resilient Fallback on CMS Failure):**
  - **Given** Sanity `siteSettings` is unset, unreachable, or times out
  - **When** a visitor requests `GET /qr`
  - **Then** `/qr` still returns `307` redirecting safely to `/?utm_source=presentation_card&utm_medium=print` without returning `500` or `404`.
- **Scenario 3 (Session-to-Inquiry UTM Persistence):**
  - **Given** a prospect lands from `/qr` with `utm_source=presentation_card`
  - **When** they browse two project spreads and subsequently submit `/contact`
  - **Then** `sessionStorage` hydrates the hidden `utm_source` field and the persisted `inquiries` row in Supabase stores `utm_source = 'presentation_card'`.

---

### US-05: Structured Inquiry Intake & Non-Blocking Email Alerts (`/contact`)
*As a prospective client, I want to submit my architectural project inquiry and receive confirmation while Kass receives an immediate alert—even if the email provider experiences a transient outage.*
*(Covers: `FR-015`, `FR-016`, `NFR-008`–`NFR-010`)*

- **Scenario 1 (Happy Path Submission):**
  - **Given** a prospect fills valid name, email, typology, budget range, location, and timeline on `/contact`
  - **When** they submit the form
  - **Then** a new row is inserted in Supabase `inquiries`, Resend sends an alert to Kass and a confirmation email to the prospect, and the UI shows a confirmation message.
- **Scenario 2 (Non-Blocking Resend Failure):**
  - **Given** Resend returns a `500` or invalid API key error
  - **When** a prospect submits valid details on `/contact`
  - **Then** the Supabase `inquiries` insert still succeeds, the error is logged server-side, and the user still sees a clean success confirmation (no `500` crash).
- **Scenario 3 (Spam Honeypot Rejection):**
  - **Given** an automated bot fills the hidden honeypot field on `/contact`
  - **When** the form is posted
  - **Then** the Server Action silently discards the request without inserting into Supabase or consuming Resend quota.

---

### US-06: Master Studio Command Center & Client Onboarding (`/admin`)
*As Kass (`admin`), I want to review incoming leads, convert qualified leads into active projects with auto-seeded 5-phase roadmaps, manage external deliverable links, and track internal financials in one dashboard.*
*(Covers: `FR-017`–`FR-020`, `NFR-005`, `NFR-010`)*

- **Scenario 1 (Role Enforcement on `/admin`):**
  - **Given** an unauthenticated visitor or an authenticated `client` user navigates to `/admin`
  - **When** Next.js middleware evaluates the request
  - **Then** access is denied and the user is redirected (`/login` or `/portal`) with zero `/admin` data exposed.
- **Scenario 2 (Convert Inquiry to Project + 5-Phase Auto-Seed):**
  - **Given** Kass is logged into `/admin` and opens a qualified inquiry
  - **When** she clicks **Convert to Project**, enters a valid `https://` external cloud folder URL, and confirms
  - **Then** a `projects` row is created, 5 standard `project_phases` rows (Schematic Design → Construction Administration) are auto-seeded, and a branded Resend SMTP magic-link invite is dispatched to the client.
- **Scenario 3 (Metadata-Only External URL Validation):**
  - **Given** Kass adds a deliverable in `/admin`
  - **When** she enters a non-HTTPS URL (e.g., `javascript:alert(1)` or `http://insecure.example`)
  - **Then** Zod validation rejects the submission and displays an inline validation error requiring a valid `https://` link (with zero raw file-upload inputs present in the UI).

---

### US-07: RLS-Isolated Client Portal & Interactive Sign-Off Gates (`/portal`)
*As a signed architectural client, I want a private branded portal showing my 5-phase progress, approved drawing links, and meeting notes, where I can check off milestone sign-offs with strict privacy from other clients and studio financials.*
*(Covers: `FR-021`, `FR-022`, `FR-016`, `NFR-004`, `NFR-009`)*

- **Scenario 1 (Strict Cross-Client & Internal-Data RLS Isolation):**
  - **Given** `Client A` is authenticated and issues direct Supabase PostgREST queries for `Client B`'s project, `projects.internal_financials`, `projects.contractor_rfis`, or `deliverables` tagged `WIP`
  - **When** PostgreSQL evaluates RLS policies and the restricted `client_projects` view
  - **Then** zero unauthorized rows or columns are returned.
- **Scenario 2 (Client Phase Sign-Off & Notification):**
  - **Given** `Client A` opens `/portal` and clicks **Sign-Off 1: Approve Concept** on their Schematic Design phase
  - **When** the sign-off action completes
  - **Then** `project_phases.client_signed_off` updates to `true`, `signed_off_at` records the server UTC timestamp, `/admin` displays the updated approval live, and a non-blocking Resend alert notifies Kass.
- **Scenario 3 (Column-Level Immutability Guard):**
  - **Given** `Client A` attempts a direct API `PATCH` modifying `project_phases.status` or `phase_name`
  - **When** PostgreSQL executes the `BEFORE UPDATE` guard trigger
  - **Then** PostgreSQL rejects the mutation with a permission error.

---

### US-08: Automated Free-Tier Operations & CI Warranty Shield
*As the Lead Engineer handing over a zero-ops platform with a 60-day warranty, I want automated CI tests, Core Web Vitals checks, 3-day keep-alive pings, and weekly Postgres backups running at `$0 MXN/month`.*
*(Covers: `FR-024`, `NFR-001`, `NFR-012`, `NFR-014`)*

- **Scenario 1 (PR Quality Gate):**
  - **Given** a developer opens a PR against `main`
  - **When** GitHub Actions runs `policy-gates` and `ci.yml`
  - **Then** Conventional Commit title, linked Issue, guardrail static checks, `tsc --noEmit`, `lint`, `build`, and Playwright E2E/RLS specs all execute in `< 5 minutes` and block merge on any failure.
- **Scenario 2 (Scheduled Supabase Keep-Alive & Weekly Backup):**
  - **Given** `supabase-keepalive.yml` (`0 12 */3 * *`) and `supabase-backup.yml` (`0 6 * * 0`) are enabled with repo secrets
  - **When** triggered on schedule or via `workflow_dispatch`
  - **Then** the keep-alive query returns HTTP `200` / `SELECT 1` and the backup uploads a compressed restorable `.sql.gz` artifact.

---

## 5. Requirements Traceability Matrix (RTM)

| Req ID | Summary | Source / Stakeholder | User Story | ADR | Planned Test / Verification | MoSCoW | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| FR-001 | Home editorial hero & issue spotlight | Kass / Prospects | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md) | `magazine-responsive.spec.ts`, Lighthouse | Must | Approved |
| FR-002 | Filterable `/projects` index | Kass / Prospects | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md) | `magazine-responsive.spec.ts` | Must | Approved |
| FR-003 | Desktop dual-page Verso/Recto spread | Kass / Prospects | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md) | `magazine-responsive.spec.ts` (`1440px`) | Must | Approved |
| FR-004 | Keyboard & tablet swipe navigation | Prospects | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md) | `magazine-responsive.spec.ts` (`768px`, `1440px`) | Must | Approved |
| FR-005 | Mobile vertical unroll (zero overflow) | Prospects | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md) | `magazine-responsive.spec.ts` (`375px`) | Must | Approved |
| FR-006 | XSS-safe 2D blueprint zoom/pan lightbox | Prospects | US-02 | [ADR-006](../adr/ADR-006-media-asset-storage.md) | `magazine-responsive.spec.ts` + SVG XSS test | Must | Approved |
| FR-007 | `/about` bio, ethos & methodology | Kass | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md) | Smoke E2E route check | Must | Approved |
| FR-008 | Embedded Sanity Studio `/studio` | Kass | US-03 | [ADR-002](../adr/ADR-002-headless-cms.md) | Studio route & auth verification | Must | Approved |
| FR-009 | `projectSpread` Verso/Recto schema validation | Kass / Engineer | US-03 | [ADR-002](../adr/ADR-002-headless-cms.md), [ADR-006](../adr/ADR-006-media-asset-storage.md) | Unit test on Sanity schema validators | Must | Approved |
| FR-010 | Editorial desktop/mobile preview | Kass | US-03 | [ADR-002](../adr/ADR-002-headless-cms.md) | Manual UAT during Round 1 | Should | Approved |
| FR-011 | `siteSettings` QR singleton config | Kass | US-03, US-04 | [ADR-004](../adr/ADR-004-qr-routing-analytics.md) | Unit test on path validator + E2E | Must | Approved |
| FR-012 | `/qr` Edge `307 no-store` redirect + `/` fallback | Kass / Prospects | US-04 | [ADR-004](../adr/ADR-004-qr-routing-analytics.md) | `qr-attribution.spec.ts` + `curl -I` | Must | Approved |
| FR-013 | Print-ready SVG/EPS vector QR files | Kass | US-04 | [ADR-004](../adr/ADR-004-qr-routing-analytics.md) | iOS/Android physical scan QA | Must | Approved |
| FR-014 | `sessionStorage` UTM persistence to `/contact` | Kass | US-04 | [ADR-004](../adr/ADR-004-qr-routing-analytics.md) | `qr-attribution.spec.ts` + unit test | Must | Approved |
| FR-015 | `/contact` intake form + honeypot/rate-limit | Prospects / Kass | US-05 | [ADR-003](../adr/ADR-003-admin-client-portal.md), [ADR-005](../adr/ADR-005-transactional-email.md) | `email-resilience.spec.ts` + unit test | Must | Approved |
| FR-016 | Non-blocking Resend alerts & receipts | Kass / Prospects | US-05, US-07 | [ADR-005](../adr/ADR-005-transactional-email.md) | `email-resilience.spec.ts` + unit test | Must | Approved |
| FR-017 | Supabase Auth + Resend SMTP + RBAC middleware | Kass / Clients | US-06, US-07 | [ADR-003](../adr/ADR-003-admin-client-portal.md), [ADR-005](../adr/ADR-005-transactional-email.md) | `portal-rls-security.spec.ts` + 4-invite test | Must | Approved |
| FR-018 | `/admin` Studio Command Center CRUD | Kass | US-06 | [ADR-003](../adr/ADR-003-admin-client-portal.md) | Integration & E2E admin flow | Must | Approved |
| FR-019 | One-click Convert to Project + 5-phase seed | Kass | US-06 | [ADR-003](../adr/ADR-003-admin-client-portal.md) | Integration test on DB trigger + E2E | Must | Approved |
| FR-020 | Metadata-only `https://` deliverable link manager | Kass | US-06 | [ADR-006](../adr/ADR-006-media-asset-storage.md) | Unit Zod URL test + `pr-policy.yml` | Must | Approved |
| FR-021 | RLS-isolated `/portal` client dashboard | Clients | US-07 | [ADR-003](../adr/ADR-003-admin-client-portal.md) | `portal-rls-security.spec.ts` | Must | Approved |
| FR-022 | Interactive client phase sign-off gate | Clients / Kass | US-07 | [ADR-003](../adr/ADR-003-admin-client-portal.md) | `portal-rls-security.spec.ts` | Must | Approved |
| FR-023 | Cookieless Vercel Web Analytics (+ optional GA4) | Kass | US-04 | [ADR-004](../adr/ADR-004-qr-routing-analytics.md) | Build & runtime layout check | Must / Should | Approved |
| FR-024 | GitHub Actions CI, Lighthouse, keep-alive, backups | Engineer / Kass | US-08 | [ADR-007](../adr/ADR-007-qa-ci-ops.md) | `workflow_dispatch` dry-runs + restore test | Must | Approved |
| NFR-001–002 | Mobile 4G CWV (`LCP <= 2.0s`, `CLS < 0.05`) + Sanity CDN | Prospects | US-01 | [ADR-001](../adr/ADR-001-frontend-hosting.md), [ADR-006](../adr/ADR-006-media-asset-storage.md) | `lighthouse.yml` (`>= 90`) | Must | Approved |
| NFR-003 | `$0 MXN/month` baseline + upgrade ceilings | Kass | All | [ADR-000](../adr/ADR-000-governance.md) | PR template & ADR review gate | Must | Approved |
| NFR-004–007 | RLS, Metadata-Only DB, `/qr` `307`, zero DB bloat | Engineer / Kass | US-04, US-06, US-07 | [ADR-003](../adr/ADR-003-admin-client-portal.md), [ADR-004](../adr/ADR-004-qr-routing-analytics.md), [ADR-006](../adr/ADR-006-media-asset-storage.md) | `.agents` hook, `pr-policy.yml`, Playwright RLS | Must | Approved |
| NFR-008–010 | SPF/DKIM/DMARC, non-blocking email, URL/SVG security | Kass / Clients | US-02, US-05, US-06 | [ADR-005](../adr/ADR-005-transactional-email.md), [ADR-006](../adr/ADR-006-media-asset-storage.md) | Header inspection, `email-resilience.spec.ts`, Zod tests | Must | Approved |
| NFR-011–014 | Supavisor pooling, CI `< 5 min`, handoff & 60-day warranty | Engineer / Kass | US-08 | [ADR-000](../adr/ADR-000-governance.md), [ADR-003](../adr/ADR-003-admin-client-portal.md), [ADR-007](../adr/ADR-007-qa-ci-ops.md) | `ci.yml` timing, `README.md`, Loom handoff | Must | Approved |
