# Changelog — Kass Architecture Studio (Project Kass)

> System-wide log of all upgrades, feature deliveries, architectural decisions (ADRs), infrastructure changes, and AI SDLC governance modifications for **Project Kass**.
> Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).
> For upgrades to the global `agent-sdlc-brain` framework itself, see [`knowledge/SDLC-CHANGELOG.md`](./knowledge/SDLC-CHANGELOG.md).

---

## [Unreleased]

### Added
- **Project Planning & GitHub Backlog (`04-project-planning` & `05-ticket-management`)**: Authored [`docs/planning/roadmap.md`](./docs/planning/roadmap.md) (M1–M5 on an 8–12 h/week solo cadence) and [`docs/planning/sprint-1-plan.md`](./docs/planning/sprint-1-plan.md), created GitHub Milestones M1–M5, and seeded 15 INVEST GitHub Issues (`#8`–`#22`) mapped 1:1 to `FR-001`–`FR-024`, `NFR-001`–`NFR-014`, and `ADR-000`–`ADR-007` (#7).
- **Requirements Analysis (`02-requirements-analysis`)**: Authored [`docs/requirements/requirements-analysis.md`](./docs/requirements/requirements-analysis.md) with unified `FR-001`–`FR-024`, `NFR-001`–`NFR-014`, 6 architectural conflict/gap resolutions, INVEST user stories (`US-01`–`US-08`) with BDD/Gherkin Acceptance Criteria, and a full Requirements Traceability Matrix (#5).
- **Architecture Closeout (`03-software-architecture`)**: Authored [`docs/architecture/system-design.md`](./docs/architecture/system-design.md) (C4 Level 1 & 2 diagrams, route/API contracts, security design, free-tier scaling ceilings), [`docs/database/supabase-schema-rls.md`](./docs/database/supabase-schema-rls.md) (Mermaid ER diagram, SQL DDL, RLS policy matrix, client sign-off update guard trigger, 5-phase auto-seed trigger, Sanity schema contract), and [`docs/project-kickoff.md`](./docs/project-kickoff.md) (#5).
- **Unified End-to-End Lifecycle Playbook** ([`knowledge/SDLC-LIFECYCLE.md`](./knowledge/SDLC-LIFECYCLE.md)) documenting all SDLC phases, skill invocation order (`00`–`16`), checklists, and exact `git`/`gh` commands (#3).
- **System Upgrade & Modification Logs**: Added repository root `CHANGELOG.md` and [`knowledge/SDLC-CHANGELOG.md`](./knowledge/SDLC-CHANGELOG.md) (#3).
- **Pre-PR Issue Guardrail Hook** in [`.agents/hooks.json`](./.agents/hooks.json) and [`.agents/scripts/kass-guardrail-check.ps1`](./.agents/scripts/kass-guardrail-check.ps1) (and synced globally to `agent-sdlc-brain`) flagging `gh pr create` calls missing a linked GitHub Issue (`Closes|Fixes|Resolves|Refs #<N>`) or Conventional Commit title (#3).
- **Standardized GitHub Label Taxonomy**: Seeded all 20 SDLC labels (`type:*`, `priority:*`, `status:*`, `size:*`) on `PerzivaL099/Arquitecture-WebPortfolio` (#3).

### Changed
- **PRD & ADR Normalization**: Cleaned stray export header/fence in [`docs/PRD.md`](./docs/PRD.md) and added MoSCoW Scope Boundary (§6.1) + Project DoD (§6.2); renamed all 8 ADRs to canonical kebab-case (`ADR-000`–`ADR-007`), translated [`ADR-002-headless-cms.md`](./docs/adr/ADR-002-headless-cms.md) to English, promoted `ADR-001`–`ADR-007` to `Accepted`, and stripped Google Docs markdown escapes (#5).
- Updated `00-agent-setup`, `05-ticket-management`, `13-git-workflow`, `feature-lifecycle.md`, and `knowledge/README.md` so every branch and PR enforces Issue-first creation via `gh` CLI and removes the contradictory unlinked `chore/` branch rule (#3).

---

## [0.1.0] - 2026-11-28

### Added
- **Project Documentation & ADRs**: Organized `docs/PRD.md`, `.env.example`, and `docs/adr/ADR 000`–`ADR 007` establishing Project Kass's `$0 MXN/month` Next.js + Sanity + Supabase + Resend + Vercel architecture.
- **AI SDLC Brain Bootstrap (PR #1 / Closes #2)**: Scaffolded `knowledge/` (`00`–`16` skills, policies, 5 checklists), root `GEMINI.md`, Antigravity `PreToolUse` guardrails (`.agents/hooks.json`), local `.githooks/` (`pre-commit`, `commit-msg`), GitHub Issue/PR templates, and `.github/workflows/pr-policy.yml`.
