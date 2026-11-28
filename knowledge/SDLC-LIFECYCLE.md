# Kass Architecture Studio â€” End-to-End AI SDLC Lifecycle & Skill Playbook

> **Single canonical guide** documenting the complete software development lifecycle for **Kass Architecture Studio** (`Next.js App Router + Tailwind CSS + Sanity.io + Supabase + Resend + Vercel`) and exactly how, when, and in what order to use all **17 SDLC skills (`00`â€“`16`)**, checklists, `git`/`gh` commands, and automated policy gates.

---

## 1. End-to-End Lifecycle Map

```mermaid
flowchart LR
  P0["Phase 0: Bootstrap\nSkill 00"] --> P1["Phase 1: Define\nSkills 01â€“04"]
  P1 --> P2["Phase 2: Ticket\nSkill 05 (gh issue create)"]
  P2 --> P3["Phase 3: Plan & Branch\nSkill 06 + Skill 13"]
  P3 --> P4["Phase 4: Build & Test\nSkills 07, 09â€“12"]
  P4 --> P5["Phase 5: Review & PR\nSkills 08, 13 (Closes #N)"]
  P5 --> P6["Phase 6: CI & Merge\nSkill 14 (policy-gates)"]
  P6 --> P7["Phase 7: Deploy & Sustain\nSkills 15, 16 + CHANGELOG"]
```

> **The Golden Rule (Prevents CI Policy Blockers):**
> **Issue first â†’ Branch second â†’ Code & Tests third â†’ PR fourth.**
> Never create a branch or open a PR before running `gh issue create` (or confirming an existing `#<N>` with `gh issue view <N>`). Every PR **must** have a Conventional Commit title and `Closes #<N>` (or `Fixes`/`Resolves`/`Refs #<N>`) in its body.

---

## 2. Phase-by-Phase Execution Matrix

| Phase | Trigger / Goal | Skill(s) to Activate | Checklist / Artifact | Key Commands & Outputs | Exit Gate |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **0. Bootstrap** | New repo or SDLC refresh | `00-agent-setup` | `new-project-kickoff.md` | Run `bootstrap-project.ps1`, seed labels, `gh issue create`, open bootstrap PR with `Closes #<N>` | `knowledge/`, `GEMINI.md`, `.githooks/`, `.github/workflows/pr-policy.yml` active & merged |
| **1. Define & Architect** | New project, major feature, or architecture change | `01-requirements-gathering` â†’ `02-requirements-analysis` â†’ `03-software-architecture` â†’ `04-project-planning` | `docs/PRD.md`, `docs/adr/ADR-*.md` | Elicit FR/NFRs, Gherkin ACs, MoSCoW scope, ADRs, milestone roadmap | Approved requirements, ADRs, and sprint plan |
| **2. Create Ticket** | Any unit of work (feature, bug, chore, docs, refactor, spike) | `05-ticket-management` | `.github/ISSUE_TEMPLATE/` | `gh auth status` â†’ `gh issue create --title "..." --label "type: ..." --body-file ...` | Real GitHub Issue `#<N>` exists with labels & ACs |
| **3. Plan & Branch** | Issue `#<N>` is `status: ready` | `06-implementation-planning` â†’ `13-git-workflow` | Implementation plan (on Issue or `/plan`) | `git checkout main && git pull` â†’ `git checkout -b <type>/<N>-<slug>` | Plan reviewed; clean branch named with `#<N>` |
| **4. Build & Test** | Implementing planned sub-tasks | `07-code-implementation` + `09-unit-testing` / `10-integration-testing` / `11-e2e-testing` / `12-test-strategy` | `feature-lifecycle.md` (Phases 6â€“7) | Atomic Conventional Commits (`feat(scope): ...`); run typecheck, lint, tests, build | All local tests & build green; zero guardrail violations |
| **5. Self-Review & PR** | Implementation & tests complete | `08-code-review` â†’ `13-git-workflow` | `pre-merge-checklist.md`, `.github/pull_request_template.md` | `git push -u origin HEAD` â†’ `gh pr create --title "<type>(<scope>): <desc>" --body-file pr.md` (with `Closes #<N>`) | PR opened with filled template, Conventional title, `Closes #<N>` |
| **6. CI & Merge** | PR open on GitHub | `14-cicd-pipelines` + `13-git-workflow` | GitHub Actions (`policy-gates` + CI) | `gh pr checks <PR> --watch` â†’ Squash/Rebase merge â†’ delete branch â†’ fast-forward `main` | All CI checks green; Issue `#<N>` auto-closed |
| **7. Deploy & Document** | Release cutover or user-facing change | `15-deployment` + `16-documentation` | `pre-deployment-checklist.md`, `CHANGELOG.md` | Verify rollback plan, deploy staging â†’ prod, run smoke checks, update `CHANGELOG.md` & `README.md` | Production verified; docs & upgrade log updated |
| **Incident (Anytime)** | Outage, regression, or >10% error spike | `15-deployment` â†’ `05-ticket-management` â†’ `16-documentation` | `post-mortem-template.md` | Mitigate/rollback first â†’ RCA â†’ Blameless post-mortem (48â€“72h for P1/P2) â†’ follow-up Issues & runbooks | Service restored; preventive Issues tracked |

---

## 3. Scenario Quick-Router (Which Skills to Run)

| If you are doing... | Exact Skill Sequence | Branch Pattern | PR Link Keyword |
| :--- | :--- | :--- | :--- |
| **New Project / Repo Onboarding** | `00` â†’ `01` â†’ `02` â†’ `03` â†’ `04` + `05` â†’ `12` + `14` | `chore/<N>-setup-agent-sdlc-brain` | `Closes #<N>` |
| **New Feature** | `05` â†’ `06` â†’ `13` (branch) â†’ `07` â†’ `09`/`10`/`11`/`12` â†’ `13` (PR) â†’ `08` â†’ `16` | `feat/<N>-<short-slug>` | `Closes #<N>` |
| **Bug Fix** | `05` â†’ RCA â†’ Failing test (`09`/`10`/`11`) â†’ `13` (branch) â†’ `07` â†’ `13` (PR) â†’ `08` | `fix/<N>-<short-slug>` | `Fixes #<N>` |
| **Refactor / Tech Debt / Chore** | `05` â†’ Existing test net (`09`â€“`12`) â†’ `13` (branch) â†’ `07` â†’ `13` (PR) â†’ `08` | `refactor/<N>-<slug>` or `chore/<N>-<slug>` | `Closes #<N>` |
| **Docs / ADR Update** | `05` â†’ `03` (if ADR) / `16` â†’ `13` (branch & PR) â†’ `08` | `docs/<N>-<short-slug>` | `Closes #<N>` |
| **Staging / Prod Deployment** | `pre-deployment-checklist.md` â†’ `15` + `14` â†’ `16` (`CHANGELOG.md`) | Release from `main` | Link release Issues |

---

## 4. Tracking System Upgrades & Modifications

Every significant upgrade or modification is logged in two complementary places:
1. **Repository Root [`CHANGELOG.md`](../CHANGELOG.md)** â€” Chronological log of all changes to **Kass Architecture Studio** (application features, architecture/ADRs, CI/CD, and repo-level governance). Updated in Phase 7 (`16-documentation`).
2. **[`knowledge/SDLC-CHANGELOG.md`](./SDLC-CHANGELOG.md)** â€” Versioned log of upgrades to the global **`agent-sdlc-brain`** methodology itself (skills, policies, hooks, templates).

---

## 5. How the Four Enforcement Layers Protect This Lifecycle

1. **Always-On Rules:** Global `agent-sdlc-brain` `rules/AGENTS.md` + repository root [`GEMINI.md`](../GEMINI.md).
2. **Antigravity `PreToolUse` Hooks:**
   - **Global (`sdlc-pretool-guard.ps1`):** Hard `deny` on live secrets; interactive `force_ask` on direct `main` commits, non-Conventional commit messages, destructive `git push --force` / `reset --hard`, and `gh pr create` without a linked Issue (`Closes #<N>`) or Conventional title.
   - **Project-Specific (`.agents/hooks.json`):** Enforces repository-specific architectural invariants.
3. **Local Git Hooks (`.githooks/`):** Enforces branch protection, `.env` secret blocking, and Conventional Commits for both humans and AI tools.
4. **GitHub Actions CI (`.github/workflows/pr-policy.yml`):** Final merge gate verifying PR title, linked GitHub Issue (`Closes|Fixes|Resolves|Refs #<N>`), and static architectural guardrail checks.
