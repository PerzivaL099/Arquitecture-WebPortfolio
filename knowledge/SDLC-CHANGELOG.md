# Agent SDLC Brain — System Upgrade & Modification Log

> Tracks all upgrades, rule refinements, hook additions, and skill modifications to the global **`agent-sdlc-brain`** framework (`OneDrive\Desktop\agent_brain` → `~/.gemini/config/plugins/agent-sdlc-brain` → repository `knowledge/`).
> Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

---

## [1.1.0] - 2026-11-28

### Added
- **Unified Lifecycle Playbook Template** (`skills/00-agent-setup/templates/sdlc-lifecycle-template.md`) scaffolded into `knowledge/SDLC-LIFECYCLE.md` on every bootstrapped repository, documenting the end-to-end flow (Mermaid diagram + Phase → Skill `00`–`16` → Checklist → `git`/`gh` CLI commands → Gate).
- **System Upgrade Logs**: Added global `CHANGELOG.md` (synced to `knowledge/SDLC-CHANGELOG.md`) and automatic scaffolding of repo root `CHANGELOG.md` in `bootstrap-project.ps1`.
- **Pre-PR Issue Guardrail (`PreToolUse` Hook)** in `sdlc-pretool-guard.ps1`: intercepts `gh pr create` commands missing a linked GitHub Issue (`Closes|Fixes|Resolves|Refs #<N>`) or using a non-Conventional PR title (`force_ask`).
- **GitHub CLI (`gh`) Execution Guide** in `05-ticket-management/SKILL.md` (auth check, label taxonomy seeding, capturing returned `#<N>` before branch creation).
- **Bootstrap Issue & Label Seeding Step (Step 6)** in `00-agent-setup/SKILL.md` so bootstrap PRs never fail `pr-policy.yml`.

### Changed
- **`13-git-workflow/SKILL.md`**: Removed the contradictory `(if no issue linked)` exception for `chore/` and `docs/` branches so every branch requires a verified `#<N>`, and added mandatory pre-PR issue verification + `gh pr create --body-file` steps.
- **`checklists/feature-lifecycle.md`**: Cross-referenced every phase header (Phases 1–16) with its corresponding canonical SDLC skill (`01`–`16`).
- **`skills/00-agent-setup/templates/knowledge-readme-template.md`**: Added prominent links to `SDLC-LIFECYCLE.md`, `SDLC-CHANGELOG.md`, and the *"Issue → Branch → PR"* golden rule.

---

## [1.0.0] - 2026-11-28

### Added
- Initial `agent-sdlc-brain` global plugin and bootstrapper (`00-agent-setup` through `16-documentation`, 5 gate checklists, master policies `GEMINI.md` and `AGENTS.md`).
- Deterministic Antigravity `PreToolUse` / `Stop` hooks (`sdlc-pretool-guard.ps1`, `sdlc-stop-guard.ps1`), local `.githooks/` (`pre-commit`, `commit-msg`), and GitHub Actions `pr-policy.yml`.
