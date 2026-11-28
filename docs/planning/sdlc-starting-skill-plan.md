# Project Kass — SDLC Starting Skill & Define-Phase Plan

> **Purpose:** Persistent handoff memory for picking up Project Kass (`C:\Codigos\Kassandra-WebPortfolio`) in VS Code with the Antigravity extension chat.
> **Last Updated:** 2026-11-28 (Phase 1 Define Closeout — Issue #5)

---

## 1. Current Repository Audit (`00` -> `05`)

| Skill | Status in Repo | Concrete Evidence & Remaining Items |
| :--- | :--- | :--- |
| **`00-agent-setup`** | **Done** | `knowledge/` (`SDLC-LIFECYCLE.md`, `SDLC-CHANGELOG.md`, 17 skills, 5 checklists), root `GEMINI.md`, `CHANGELOG.md`, `.githooks/`, `.agents/hooks.json`, and `.github/` (`pr-policy.yml`, Issue/PR templates) merged via PR #1 & PR #4. Stray `package-lock.json` and stale merged branches cleaned up in Issue #5. |
| **`01-requirements-gathering`** | **Done** | `docs/PRD.md` cleaned (stray lines 1-5 removed) and finalized with MoSCoW Scope Boundary (§6.1) and Project DoD (§6.2). |
| **`02-requirements-analysis`** | **Done (Issue #5)** | `docs/requirements/requirements-analysis.md` consolidates `FR-001`–`FR-024`, `NFR-001`–`NFR-014`, 6 conflict/gap resolutions, INVEST user stories (`US-01`–`US-08`) with BDD/Gherkin ACs, and full RTM. |
| **`03-software-architecture`** | **Done (Issue #5)** | All 8 ADRs renamed to canonical kebab-case (`ADR-000`–`ADR-007`), `ADR-002` translated to English, `ADR-001`–`007` promoted to `Accepted`, markdown escapes cleaned, and `docs/architecture/system-design.md`, `docs/database/supabase-schema-rls.md`, and `docs/project-kickoff.md` authored. |
| **`04-project-planning`** | **Done (Issue #7)** | Authored [`docs/planning/roadmap.md`](./roadmap.md) (M1–M5 on 8–12 h/week cadence, 56 pts, critical-path graph) and [`docs/planning/sprint-1-plan.md`](./sprint-1-plan.md). |
| **`05-ticket-management`** | **Done (Issue #7)** | `gh` CLI (`v2.106.0`) authenticated, all 20 SDLC labels seeded, GitHub Milestones M1–M5 (`#1`–`#5`) and 15 INVEST Issues (`#8`–`#22`) created. *(Optional: run `gh auth refresh -s project` to create GitHub Projects Kanban board.)* |

---

## 2. Recommended Starting Skill & Execution Sequence

**Start on `02-requirements-analysis` (paired with a lean `03-software-architecture` closeout), then move directly into `04-project-planning` + `05-ticket-management`.**

```mermaid
flowchart LR
    S00["00-agent-setup (Done)"] --> S01["01-requirements-gathering (PRD Done)"]
    S01 --> S02["START HERE: 02-requirements-analysis"]
    S02 --> S03["03-software-architecture (Closeout ADRs + C4/ER)"]
    S03 --> S04["04-project-planning + 05-ticket-management"]
    S04 --> S12["12-test-strategy + 14-cicd-pipelines"]
    S12 --> S06["06-implementation-planning -> 07-code-implementation"]
```

### Why Start at `02` (Instead of Skipping Straight to `04`)?
1. **Protects the fixed $7,000 MXN scope & 60-day warranty:** Explicit MoSCoW boundaries and Gherkin `Given/When/Then` Acceptance Criteria eliminate ambiguity during Kass's 2 revision rounds and translate 1:1 into the ADR 007 Playwright/RLS test suite.
2. **Fixes broken repo references before coding:** Normalizing `docs/adr/` filenames, accepting `ADR 001`-`007`, and adding a single C4 + Supabase ER blueprint prevents downstream agent sessions from reading dead links in `GEMINI.md`.
3. **Makes `04-project-planning` & `05-ticket-management` effortless:** Once requirements have unique IDs (`FR-001`...) and ACs, every GitHub Issue in `05` is immediately INVEST-compliant and ready for `06-implementation-planning`.

---

## 3. Confirmed Decisions (2026-11-28)

1. **Entry Path:** **Option A selected & Phase 1 completed** (`02-requirements-analysis` + `03-software-architecture` closeout via Issue #5); next step is Phase 2 (`04-project-planning` + `05-ticket-management`).
2. **`ADR 002` Language:** **Translated to English** (`docs/adr/ADR-002-headless-cms.md`) so all 8 ADRs match for clean developer handoff.
3. **GitHub Automation (`05-ticket-management`):** `gh` CLI is installed & authenticated and all 20 standardized SDLC labels are seeded; ready to draft M1–M5 backlog specs in-repo and create live GitHub Milestones/Issues via `gh`.

---

## 4. Proposed Deliverables

### Phase 1: `02-requirements-analysis` & `03-software-architecture` Closeout
- **`[MODIFY]` `docs/PRD.md`**
  - Remove stray Google Docs copy-paste header/fence (lines 1-5).
  - Add explicit **MoSCoW Scope Boundary** (Must / Should / Could / Won't Have for MVP) and **Project Definition of Done (DoD)**.
- **`[NEW]` `docs/requirements/requirements-analysis.md`**
  - Consolidate all FRs (`FR-001`...) and NFRs (`NFR-001`...) from `docs/PRD.md` and `ADR 001`-`007` with conflict/gap analysis.
  - Author INVEST User Stories with **BDD/Gherkin Acceptance Criteria** (`Given/When/Then`) across all routes (`/`, `/projects/[slug]`, `/contact`, `/qr`, `/studio`, `/admin`, `/portal`).
  - Include **Requirements Traceability Matrix (RTM)**: `Business Goal -> Requirement ID -> User Story -> ADR -> Planned Test Case`.
- **`[MODIFY]` `docs/adr/*`**
  - Rename Google Docs export filenames to the canonical kebab-case paths referenced by `GEMINI.md` and `README.md`:
    - `ADR-000-governance.md`
    - `ADR-001-frontend-hosting.md`
    - `ADR-002-headless-cms.md`
    - `ADR-003-admin-client-portal.md`
    - `ADR-004-qr-routing-analytics.md`
    - `ADR-005-transactional-email.md`
    - `ADR-006-media-asset-storage.md`
    - `ADR-007-qa-ci-ops.md`
  - Promote `ADR 001`-`007` from `Proposed` -> `Accepted` once confirmed, and clean up Google Docs markdown escaping (`\.`, `\$`, `\-`).
- **`[NEW]` `docs/architecture/system-design.md`**
  - Mermaid **C4 Context** & **C4 Container** diagrams (Browser, Next.js App Router on Vercel, Sanity Content Lake, Supabase Auth/PostgreSQL+RLS, Resend SMTP/API, External Cloud Drive links, GitHub Actions Ops).
  - Route & API contract table (`/qr` `307 no-store`, `/contact` intake, `/admin` mutations, `/portal` sign-off gate).
  - Consolidated **Supabase ER Diagram** & RLS policy matrix (`admin` vs. `client`) plus Sanity `projectSpread` / `siteSettings` schema summary.
- **`[NEW]` `docs/project-kickoff.md`**
  - Track completed sections from `knowledge/checklists/new-project-kickoff.md`.

### Phase 2: `04-project-planning` & `05-ticket-management`
- **`[NEW]` `docs/planning/roadmap.md`** sized for an **8-12 hours/week** solo cadence:
  - **M1 — Foundation & CI/CD Ops:** Next.js App Router scaffold, Tailwind, lint/format, Playwright skeleton, `ci.yml` + Supabase keep-alive/backup workflows (`12-test-strategy`, `14-cicd-pipelines`).
  - **M2 — Public Editorial Magazine & Sanity CMS:** `/studio` (`projectSpread`, `siteSettings`), `/`, `/projects`, `/projects/[slug]` responsive Verso/Recto spread + SVG lightbox, `/about`.
  - **M3 — Dynamic QR & Lead Pipeline:** `/qr` Edge `307` route, UTM `sessionStorage` persistence, `/contact` form, Supabase `inquiries`, Resend alerts.
  - **M4 — Unified Admin & RLS Client Portal:** Supabase schema + RLS policies, Resend custom SMTP auth, `/admin` command center, `/portal` 5-phase sign-off workflow.
  - **M5 — Hardening, QA Warranty Suite & Launch:** Full ADR 007 Playwright/RLS suite, Lighthouse CI (`>=90`), print-ready SVG/EPS QR export, staging/prod cutover, client handoff docs (`15-deployment`, `16-documentation`).
- **GitHub Backlog & Board (`05-ticket-management`):**
  - Standardize labels (`type:*`, `priority:*`, `size:*`, `status:*`).
  - Create Milestones M1-M5 and INVEST GitHub Issues mapped 1:1 to stories/tasks with Gherkin ACs.
  - Configure GitHub Projects Kanban board (`Backlog` -> `Ready` -> `In Progress` -> `In Review` -> `Done`).

---

## 5. Verification Plan (For Phase 1 Execution)

- Verify every ADR link in `GEMINI.md` and `README.md` resolves to an existing file on disk:
  ```powershell
  Select-String -Path GEMINI.md, README.md -Pattern 'docs/adr/[^\s\)]+\.md' -AllMatches |
    ForEach-Object { $_.Matches.Value } | Sort-Object -Unique |
    ForEach-Object { [PSCustomObject]@{ Path = $_; Exists = (Test-Path $_) } }
  ```
- Confirm all Git hooks (`.githooks/`) and `.github/workflows/pr-policy.yml` gates pass on the Phase 1 PR (branch naming, Conventional Commits, linked Issue).
