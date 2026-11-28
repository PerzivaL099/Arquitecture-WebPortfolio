---
name: agent-setup
description: >-
  Use this skill whenever starting a new project, onboarding an existing repository
  to the AI SDLC, or when the user asks to "run agent setup", "bootstrap agent brain",
  "set up the knowledge folder", or "enforce SDLC policies". Scaffolds the project's
  knowledge/ folder (skills, policies, checklists, and how-to guide), project GEMINI.md,
  optional .agents/hooks.json guardrails, .githooks/, and .github/ templates and CI gates.
---

# SKILL: Agent Setup (Project AI SDLC Bootstrap)

## Overview

`agent-setup` establishes a complete, self-documenting, and deterministically enforced AI SDLC foundation inside any new or existing repository. It ensures that both Antigravity agents (VS Code Extension, `agy` CLI, Antigravity IDE) and human contributors share the same policies, playbooks, checklists, and quality gates from day one.

## When to Activate

- Starting any new project (Step 0 — before requirements or production code).
- Onboarding an existing repository to the `agent-sdlc-brain` policies.
- Refreshing a project's `knowledge/` folder after updating skills or checklists in `agent_brain`.

## Step-by-Step Procedure

### Step 1: Run the Project Bootstrap Scaffolder

Execute [bootstrap-project.ps1](./scripts/bootstrap-project.ps1) against the target repository:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-skill>/scripts/bootstrap-project.ps1" `
  -ProjectPath "<ABSOLUTE_REPO_PATH>" `
  -ProjectName "<Project Display Name>" `
  -StackSummary "<Primary tech stack summary>"
```

**What this creates automatically:**
- `knowledge/README.md` — Developer & AI playbook explaining how to use all 17 skills, policies, checklists, and hooks to develop the project.
- `knowledge/SDLC-LIFECYCLE.md` — End-to-end visual & practical lifecycle guide mapping every phase to its skill (`00`–`16`), checklist, and `git`/`gh` commands.
- `knowledge/SDLC-CHANGELOG.md` — Upgrade & modification history of the `agent-sdlc-brain` governance system.
- `knowledge/policies/` — Human- and AI-readable copies of `GEMINI.md` (Master SDLC Rules) and `AGENTS.md` (SDLC Decision Tree).
- `knowledge/skills/` — All 17 SDLC skills (`00-agent-setup` through `16-documentation`). Stored under `knowledge/` (not `.agents/skills/`) so it serves as team/handoff documentation without duplicating global plugin skill discovery.
- `knowledge/checklists/` — All 5 SDLC gate checklists.
- `GEMINI.md` (at repo root, only if missing or empty) — Scaffolded from [project-gemini-template.md](./templates/project-gemini-template.md).
- `CHANGELOG.md` (at repo root, only if missing) — System-wide upgrade & modification log following Keep a Changelog.
- `.githooks/pre-commit` & `.githooks/commit-msg` — Zero-dependency Git hooks wired via `git config core.hooksPath .githooks`.
- `.github/pull_request_template.md`, `.github/ISSUE_TEMPLATE/`, and `.github/workflows/pr-policy.yml`.

> Optional flags: `-SkipGitHooks`, `-SkipGitHubTemplates`, `-Force` (overwrite existing `knowledge/README.md` and templates).

### Step 2: Customize Project-Specific `GEMINI.md`

Edit `<repo>/GEMINI.md` so it captures what is unique to **this** repository (keep concise, under 8 KB):
1. Architecture & canonical doc links (`docs/PRD.md`, `docs/adr/`).
2. Project-specific **Hard Operational Guardrails** (security boundaries, cost ceilings, API/caching invariants).
3. Local verification commands (typecheck, lint, unit/integration/E2E tests, build).

### Step 3: Customize `knowledge/README.md`

Tailor `<repo>/knowledge/README.md` to map the 17 skills to the project's actual modules, routes, ADRs, and CI workflows so any engineer or agent can immediately see which skill applies to each task.

### Step 4: Add Project-Specific Agent Hooks (Optional)

If the project has hard architectural invariants (e.g., forbidden API calls, forbidden HTTP status codes, storage restrictions):
1. Copy [project-hooks-template.json](./templates/project-hooks-template.json) to `<repo>/.agents/hooks.json`.
2. Add a project guardrail script under `<repo>/.agents/scripts/`.
3. Use `"decision": "deny"` for hard security blocks (leaked secrets) and `"decision": "force_ask"` for architectural guardrails you may occasionally need to override interactively during spikes.

### Step 5: Verify Setup

Confirm all enforcement layers are active before writing production code:
1. `knowledge/README.md`, `knowledge/SDLC-LIFECYCLE.md`, `knowledge/SDLC-CHANGELOG.md`, `knowledge/policies/` (2 files), `knowledge/skills/` (17 skills), and `knowledge/checklists/` (5 files) all exist.
2. `<repo>/GEMINI.md` is populated and `< 24,000` bytes; `<repo>/CHANGELOG.md` exists.
3. `git config --get core.hooksPath` returns `.githooks`.
4. `.github/` templates and `pr-policy.yml` exist.
5. Remind the user to enable **Branch Protection** on GitHub (`main` requires PR + `policy-gates` status check).

### Step 6: Seed GitHub Labels & Open Bootstrap Tracking Issue Before PR

Because `.github/workflows/pr-policy.yml` immediately requires a linked GitHub Issue on **every** PR (including the bootstrap PR itself):
1. Verify GitHub CLI auth (`gh auth status`).
2. Seed the standardized SDLC labels (`type:*`, `priority:*`, `status:*`, `size:*`) if not yet present on the repository.
3. Create the bootstrap tracking Issue via Skill `05-ticket-management` (`gh issue create --title "chore(sdlc): bootstrap agent-sdlc-brain" --label "type: chore" ...`) and capture the returned `#<N>`.
4. Commit on `chore/<N>-setup-agent-sdlc-brain` and open the PR with `Closes #<N>` in the filled `.github/pull_request_template.md` body.
