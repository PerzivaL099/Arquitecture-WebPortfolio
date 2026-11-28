# Project Kass — Project Roadmap (M1–M5)

- **Project Name:** Kass Architecture Studio — Digital Magazine Portfolio & Unified Studio Portal
- **Vision / Goal:** Deliver a unified `$0 MXN/month` Next.js (App Router) architectural magazine portfolio (`/`), embedded Sanity CMS (`/studio`), dynamic business-card QR router (`/qr`), internal Studio Command Center (`/admin`), and PostgreSQL RLS-isolated Client Portal (`/portal`) under a fixed `$7,000 MXN` scope with a 60-day post-launch warranty.
- **Cadence & Bandwidth:** Solo Lead Engineer @ **8–12 hours/week** across **5 two-week sprints (10 weeks total, ~84–113 hours / 56 Story Points)**.
- **SDLC Skills:** `04-project-planning` & `05-ticket-management`
- **Aligned With:** [`docs/PRD.md`](../PRD.md), [`docs/requirements/requirements-analysis.md`](../requirements/requirements-analysis.md), [`docs/architecture/system-design.md`](../architecture/system-design.md), and [`ADR-000`](../adr/ADR-000-governance.md)–[`ADR-007`](../adr/ADR-007-qa-ci-ops.md).

---

## 1. Milestones Overview (M1–M5)

| Milestone | Sprint / Window | Target Date | Effort | Goals | Key Deliverables | Success Criteria |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **[M1: Foundation, Test Strategy & CI/CD Ops](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/milestone/1)** | Sprint 1 (Weeks 1–2) | 2026-12-13 | 9 pts (~14–20 h) | Establish clean codebase, QA harness, and free-tier ops automation before features | - Next.js App Router + Tailwind + TS scaffold ([#8](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/8))<br>- Test Strategy (`12`) + Playwright/Lighthouse harnesses ([#9](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/9))<br>- `ci.yml`, `lighthouse.yml`, `supabase-keepalive.yml`, `supabase-backup.yml` ([#10](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/10)) | `tsc`, `lint`, `build`, smoke Playwright & CI pass `< 5 min` |
| **[M2: Public Editorial Magazine & Sanity CMS](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/milestone/2)** | Sprint 2 (Weeks 3–4) | 2026-12-27 | 15 pts (~21–28 h) | Ship autonomous CMS publishing & signature Verso/Recto magazine portfolio | - Embedded `/studio` (`projectSpread`, `siteSettings`) ([#20](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/20))<br>- `/`, `/projects`, `/about` ([#11](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/11))<br>- Responsive `/projects/[slug]` spread reader ([#21](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/21))<br>- XSS-safe 2D `<BlueprintLightbox/>` ([#12](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/12)) | Desktop spread, tablet swipe, mobile zero-overflow unroll; **Revision Round 1 ready** |
| **[M3: Dynamic QR Routing, UTM Attribution & Lead Intake](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/milestone/3)** | Sprint 3 (Weeks 5–6) | 2027-01-10 | 6 pts (~11–14 h) | Connect physical business cards to `/contact` leads with non-blocking Resend alerts | - Edge `/qr` `307 no-store` + `sessionStorage` UTM + Vercel Analytics ([#13](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/13))<br>- `/contact` intake + honeypot/rate-limit + non-blocking Resend ([#14](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/14)) | `qr-attribution.spec.ts` & `email-resilience.spec.ts` green |
| **[M4: Unified Admin Command Center & RLS Client Portal](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/milestone/4)** | Sprint 4 (Weeks 7–8) | 2027-01-24 | 18 pts (~23–31 h) | Deliver secure studio pipeline & multi-tenant client sign-off portal | - Supabase DDL, `client_projects` view, RLS & triggers ([#15](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/15))<br>- Supabase Auth + Resend Custom SMTP + RBAC middleware ([#16](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/16))<br>- `/admin` Command Center ([#17](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/17))<br>- `/portal` Client Portal + sign-off gates ([#18](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/18)) | `portal-rls-security.spec.ts` green; 4 consecutive SMTP invites pass SPF/DKIM/DMARC |
| **[M5: SDET QA Warranty Suite, Revisions & Production Launch](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/milestone/5)** | Sprint 5 (Weeks 9–10) | 2027-02-07 | 8 pts (~14–18 h) | Lock 60-day warranty shield, pass Round 2 staging, cut over DNS, transfer ownership | - Full ADR-007 Playwright/RLS & Lighthouse 4G suite + backup restore dry-run ([#22](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/22))<br>- Print-ready SVG/EPS QR files, prod cutover, `README`/`CHANGELOG`, Loom handoff ([#19](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/19)) | Lighthouse `>=90` (`LCP <= 2.0s`, `CLS < 0.05`), Round 2 signed off, 100% ownership transferred |

---

## 2. Critical-Path Dependency Map

```mermaid
flowchart LR
  I8["#8 Next.js Scaffold (M1)"] --> I9["#9 Test Strategy & Harnesses (M1)"]
  I9 --> I10["#10 CI & Ops Workflows (M1)"]
  I8 --> I20["#20 Sanity Studio /studio (M2)"]
  I20 --> I11["#11 Home, /projects, /about (M2)"]
  I20 --> I21["#21 Spread Reader /projects/[slug] (M2)"]
  I21 --> I12["#12 2D Blueprint Lightbox (M2)"]
  I20 --> I13["#13 /qr Edge 307 + UTM (M3)"]
  I8 --> I15["#15 Supabase Schema & RLS (M4)"]
  I13 --> I14["#14 /contact + Non-Blocking Email (M3)"]
  I15 --> I14
  I15 --> I16["#16 Auth + Resend SMTP + Middleware (M4)"]
  I16 --> I17["#17 /admin Command Center (M4)"]
  I17 --> I18["#18 /portal RLS Sign-Offs (M4)"]
  I12 --> I22["#22 Full ADR-007 E2E/RLS & Lighthouse (M5)"]
  I14 --> I22
  I18 --> I22
  I22 --> I19["#19 Vector QR, Prod Cutover & Handoff (M5)"]
```

> **Scheduling Tip:** Starting `#15` (Supabase schema & RLS) right after `#8` or early in Sprint 3 lets `#14` (`/contact`) write directly against the real `inquiries` table without throwaway mocks.

---

## 3. Master INVEST Backlog (15 GitHub Issues)

| Issue | Key | Milestone | Type | Priority | Size | Pts | Est. Hours | Requirements Covered |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| [#8](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/8) | M1-1 | M1 | `chore` | `critical` | `m` | 3 | 4–6 h | `NFR-003`, `NFR-013` |
| [#9](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/9) | M1-2 | M1 | `chore` | `high` | `m` | 3 | 5–7 h | `NFR-001`, `NFR-012`, `NFR-014` |
| [#10](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/10) | M1-3 | M1 | `chore` | `high` | `m` | 3 | 5–7 h | `FR-024`, `NFR-003`, `NFR-012` |
| [#20](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/20) | M2-1 | M2 | `feature` | `critical` | `l` | 5 | 6–8 h | `FR-008`–`FR-011`, `NFR-002` |
| [#11](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/11) | M2-2 | M2 | `feature` | `high` | `m` | 3 | 5–7 h | `FR-001`, `FR-002`, `FR-007`, `NFR-001`–`002` |
| [#21](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/21) | M2-3 | M2 | `feature` | `critical` | `l` | 5 | 7–9 h | `FR-003`–`FR-005`, `NFR-001`–`002` |
| [#12](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/12) | M2-4 | M2 | `feature` | `high` | `s` | 2 | 3–4 h | `FR-006`, `NFR-010` |
| [#13](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/13) | M3-1 | M3 | `feature` | `critical` | `m` | 3 | 5–6 h | `FR-012`, `FR-014`, `FR-023`, `NFR-006`–`007` |
| [#14](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/14) | M3-2 | M3 | `feature` | `critical` | `m` | 3 | 6–8 h | `FR-015`, `FR-016`, `NFR-008`–`010` |
| [#15](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/15) | M4-1 | M4 | `feature` | `critical` | `l` | 5 | 6–8 h | `FR-019`, `FR-021`–`022`, `NFR-004`–`005`, `NFR-011` |
| [#16](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/16) | M4-2 | M4 | `feature` | `critical` | `m` | 3 | 4–6 h | `FR-017`, `NFR-008` |
| [#17](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/17) | M4-3 | M4 | `feature` | `critical` | `l` | 5 | 7–9 h | `FR-018`–`FR-020`, `NFR-005`, `NFR-010` |
| [#18](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/18) | M4-4 | M4 | `feature` | `critical` | `l` | 5 | 6–8 h | `FR-021`–`022`, `FR-016`, `NFR-004`, `NFR-009` |
| [#22](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/22) | M5-1 | M5 | `feature` | `critical` | `l` | 5 | 8–10 h | `FR-024`, `NFR-001`, `NFR-004`, `NFR-006`, `NFR-009`, `NFR-014` |
| [#19](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/19) | M5-2 | M5 | `chore` | `high` | `m` | 3 | 6–8 h | `FR-013`, `NFR-003`, `NFR-008`, `NFR-013` |

---

## 4. Dependencies, Client Gates & External Factors

- **Cloud Account Provisioning (Before M2 / M3):** Provision free-tier accounts under handoff-ready emails for **Vercel Hobby**, **Sanity.io**, **Supabase** (1 Staging + 1 Production slot), and **Resend**.
- **Custom Domain & DNS Registrar Access (Before M4 / M5):** Needed to verify Resend SPF/DKIM/DMARC records (`#16`) and lock the final `https://<kass-domain>/qr` URL before generating print-ready vector QR files (`#19`).
- **Flagship Content Pack (Before Round 1):** Kass provides 3–5 initial architectural projects (3D renders, WIP construction shots, 2D SVG/WebP blueprints, finished hero photography, and 150–250 word narratives) to load into `/studio`.
- **Contractual Revision Gates:**
  - **Revision Round 1 (End of M2):** Consolidated design & responsive spread prototype review.
  - **Revision Round 2 (End of M5 Staging):** Consolidated pre-launch review covering `/`, `/studio`, `/qr`, `/contact`, `/admin`, and `/portal` before DNS cutover.

---

## 5. High-Level Risks & Mitigations

- **Risk 1 (Solo Bandwidth Spillover in M4 — 18 pts / 23–31 h):** M4 is the heaviest milestone (`#15`–`#18`). → **Mitigation:** Start `#15` (Supabase schema) in Sprint 3 alongside `#13` (M3 is only 6 pts / 11–14 h), smoothing utilization across Sprints 3 and 4 to ~12 pts/sprint.
- **Risk 2 (Client Content / DNS Delay Blocking Launch):** Delayed domain access or flagship photography could stall M5. → **Mitigation:** Develop M2–M4 using realistic architectural mock projects and Vercel preview domains; isolate DNS/print-QR delivery in `#19`.
- **Risk 3 (Scope Creep During Revision Rounds):** Requests outside the `$7,000 MXN` fixed fee (e.g., online payments, chat, Supabase binary uploads). → **Mitigation:** Anchor every revision check against [`docs/PRD.md`](../PRD.md) §6.1 MoSCoW *Won't Have* list and track post-MVP ideas as `priority: low` GitHub Issues.

---

## 6. GitHub Projects Kanban Board Setup

All 5 Milestones and 15 Issues are live on GitHub. Your current `gh` CLI token has scopes `gist, read:org, repo, workflow` (GitHub Projects v2 requires the `project` scope). To create and populate the Kanban board (`Backlog` → `Ready` → `In Progress` → `In Review` → `Done`) via CLI:

```powershell
gh auth refresh -s project
gh project create --owner PerzivaL099 --title "Project Kass — SDLC Kanban"
```

Then link repository `PerzivaL099/Arquitecture-WebPortfolio` and add Issues `#8`–`#22` (or create the board in one click under the repository's **Projects** tab using the **Kanban** template).
