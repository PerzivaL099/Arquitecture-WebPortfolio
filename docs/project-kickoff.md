# Project Kass — New Project Kickoff Checklist Tracker

> **Source Template:** [`knowledge/checklists/new-project-kickoff.md`](../knowledge/checklists/new-project-kickoff.md)
> **Owner:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)
> **Last Updated:** 2026-11-28 (Phase 1 Define Closeout — Issue #5)

---

## Section 1: Discovery & Requirements (`01-requirements-gathering` & `02-requirements-analysis`)

- [x] **Stakeholders identified:** Kassandra Romanillo (Client / Studio Lead — decision-maker), Mario Eduardo Estrada Sanchez (Lead Engineer), Prospective Clients, Signed Clients (`docs/PRD.md`).
- [x] **Functional & Non-Functional Requirements documented & uniquely numbered:** `FR-001`–`FR-024` and `NFR-001`–`NFR-014` consolidated in [`docs/requirements/requirements-analysis.md`](./requirements/requirements-analysis.md).
- [x] **Constraints, commercial terms & risks documented:** Fixed `$7,000 MXN` fee, `$0 MXN/month` baseline, 2 consolidated revision rounds, 60-day post-launch warranty, 8–12 h/week solo cadence (`docs/PRD.md`, `ADR-000`).
- [x] **INVEST User Stories & BDD/Gherkin Acceptance Criteria authored:** `US-01`–`US-08` in [`docs/requirements/requirements-analysis.md`](./requirements/requirements-analysis.md).
- [x] **MoSCoW prioritization & Scope Boundary established:** Added in [`docs/PRD.md`](./PRD.md) §6.1.
- [x] **Requirements Traceability Matrix (RTM) built:** Links Business Goals → Req IDs → User Stories → ADRs → Planned Tests (`docs/requirements/requirements-analysis.md` §5).
- [x] **Project Definition of Done (DoD) documented:** Added in [`docs/PRD.md`](./PRD.md) §6.2.

---

## Section 2: Software Architecture & ADRs (`03-software-architecture`)

- [x] **ADR Governance & 6 Engineering Filters established:** [`docs/adr/ADR-000-governance.md`](./adr/ADR-000-governance.md).
- [x] **All 8 ADRs normalized, unified in English, and promoted to `Accepted`:** [`ADR-000`](./adr/ADR-000-governance.md) through [`ADR-007`](./adr/ADR-007-qa-ci-ops.md).
- [x] **System Design Document & C4 Level 1/2 Diagrams created:** [`docs/architecture/system-design.md`](./architecture/system-design.md).
- [x] **Database ER Diagram, SQL DDL & RLS Policy Blueprint created:** [`docs/database/supabase-schema-rls.md`](./database/supabase-schema-rls.md).
- [x] **Hard Operational Guardrails codified in `GEMINI.md`, `.agents/hooks.json`, and `pr-policy.yml`.**

---

## Section 3: Repository, AI SDLC & GitHub Setup (`00-agent-setup` & `05-ticket-management`)

- [x] **GitHub repository initialized:** `PerzivaL099/Arquitecture-WebPortfolio`.
- [x] **`00-agent-setup` scaffolded & verified:** `knowledge/` (`00`–`16` skills, policies, 5 checklists, `SDLC-LIFECYCLE.md`, `SDLC-CHANGELOG.md`), root `GEMINI.md`, `CHANGELOG.md`, `.githooks/`, `.agents/hooks.json`, `.github/` templates & `pr-policy.yml`.
- [x] **GitHub CLI (`gh`) installed & authenticated** (`v2.106.0`).
- [x] **Standardized SDLC labels seeded:** All 20 `type:*`, `priority:*`, `status:*`, `size:*` labels live on GitHub.
- [ ] **Branch Protection on `main` enabled in GitHub Settings:** Require PR + passing `policy-gates` (and `ci.yml` once M1 lands). *(Manual GitHub UI check for repo owner)*
- [x] **Milestones M1–M5 & INVEST Backlog Issues created (`Phase 2: 04-project-planning` + `05-ticket-management`):** Milestones `#1`–`#5`, 15 INVEST Issues (`#8`–`#22`), [`docs/planning/roadmap.md`](./planning/roadmap.md), and [`docs/planning/sprint-1-plan.md`](./planning/sprint-1-plan.md).
- [ ] **GitHub Projects Kanban board configured (`Backlog` → `Ready` → `In Progress` → `In Review` → `Done`):** Run `gh auth refresh -s project` + `gh project create` (or enable via GitHub **Projects** tab — see [`docs/planning/roadmap.md`](./planning/roadmap.md) §6).

---

## Section 4: Foundation, Testing Strategy & CI/CD Skeleton (Milestone M1 — Pre-Feature Gate)

- [ ] **Test Strategy Document finalized (`12-test-strategy`)** aligned with `ADR-007`.
- [ ] **Next.js App Router + TypeScript + Tailwind CSS scaffold initialized** (`package.json`, `tsconfig.json`, ESLint, Prettier).
- [ ] **Playwright & Lighthouse CI harnesses configured** (`playwright.config.ts`, `tests/e2e/`).
- [ ] **CI & Free-Tier Ops workflows committed (`14-cicd-pipelines`):** `ci.yml`, `lighthouse.yml`, `supabase-keepalive.yml`, `supabase-backup.yml`.
- [ ] **Cloud accounts & staging env vars provisioned:** Vercel, Sanity.io, Supabase (with Resend Custom SMTP), Resend DNS (SPF/DKIM/DMARC).
