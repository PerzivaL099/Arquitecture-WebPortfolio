# Changelog — Kass Architecture Studio (Project Kass)

> System-wide log of all upgrades, feature deliveries, architectural decisions (ADRs), infrastructure changes, and AI SDLC governance modifications for **Project Kass**.
> Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).
> For upgrades to the global `agent-sdlc-brain` framework itself, see [`knowledge/SDLC-CHANGELOG.md`](./knowledge/SDLC-CHANGELOG.md).

---

## [Unreleased]

### Added
- **Unified End-to-End Lifecycle Playbook** ([`knowledge/SDLC-LIFECYCLE.md`](./knowledge/SDLC-LIFECYCLE.md)) documenting all SDLC phases, skill invocation order (`00`–`16`), checklists, and exact `git`/`gh` commands (#3).
- **System Upgrade & Modification Logs**: Added repository root `CHANGELOG.md` and [`knowledge/SDLC-CHANGELOG.md`](./knowledge/SDLC-CHANGELOG.md) (#3).
- **Pre-PR Issue Guardrail Hook** in [`.agents/hooks.json`](./.agents/hooks.json) and [`.agents/scripts/kass-guardrail-check.ps1`](./.agents/scripts/kass-guardrail-check.ps1) (and synced globally to `agent-sdlc-brain`) flagging `gh pr create` calls missing a linked GitHub Issue (`Closes|Fixes|Resolves|Refs #<N>`) or Conventional Commit title (#3).
- **Standardized GitHub Label Taxonomy**: Seeded all 20 SDLC labels (`type:*`, `priority:*`, `status:*`, `size:*`) on `PerzivaL099/Arquitecture-WebPortfolio` (#3).

### Changed
- Updated `00-agent-setup`, `05-ticket-management`, `13-git-workflow`, `feature-lifecycle.md`, and `knowledge/README.md` so every branch and PR enforces Issue-first creation via `gh` CLI and removes the contradictory unlinked `chore/` branch rule (#3).

---

## [0.1.0] - 2026-11-28

### Added
- **Project Documentation & ADRs**: Organized `docs/PRD.md`, `.env.example`, and `docs/adr/ADR 000`–`ADR 007` establishing Project Kass's `$0 MXN/month` Next.js + Sanity + Supabase + Resend + Vercel architecture.
- **AI SDLC Brain Bootstrap (PR #1 / Closes #2)**: Scaffolded `knowledge/` (`00`–`16` skills, policies, 5 checklists), root `GEMINI.md`, Antigravity `PreToolUse` guardrails (`.agents/hooks.json`), local `.githooks/` (`pre-commit`, `commit-msg`), GitHub Issue/PR templates, and `.github/workflows/pr-policy.yml`.
