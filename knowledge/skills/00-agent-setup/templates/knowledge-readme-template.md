# [PROJECT_NAME] — AI SDLC Knowledge Base

> **Living engineering playbook** for developing **[PROJECT_NAME]** (`[STACK_SUMMARY]`) using the **Agent SDLC Brain** in VS Code (Google Antigravity extension), `agy` CLI, and Antigravity IDE.

---

## What Is in `knowledge/`?

| Folder / File | Purpose |
| :--- | :--- |
| [`SDLC-LIFECYCLE.md`](./SDLC-LIFECYCLE.md) | **Start here:** End-to-end visual lifecycle map, Phase → Skill (`00`–`16`) matrix, and exact `git`/`gh` commands |
| [`SDLC-CHANGELOG.md`](./SDLC-CHANGELOG.md) | Versioned upgrade & modification log of the global `agent-sdlc-brain` methodology |
| [`policies/GEMINI.md`](./policies/GEMINI.md) | Master always-on engineering identity, 6 Core SDLC Principles, Quality Bar, and GitHub Rules |
| [`policies/AGENTS.md`](./policies/AGENTS.md) | Mandatory SDLC decision tree mapping every scenario to the exact skills and checklists |
| [`skills/`](./skills/) | All **17 SDLC skills** (`00-agent-setup` … `16-documentation`) with templates, references, and scripts |
| [`checklists/`](./checklists/) | 5 mandatory gate checklists (`new-project-kickoff`, `feature-lifecycle`, `pre-merge`, `pre-deployment`, `post-mortem`) |
| Root [`GEMINI.md`](../GEMINI.md) | Project-specific architecture guardrails, ADRs, and local verification gates (highest precedence) |
| Root [`CHANGELOG.md`](../CHANGELOG.md) | Project-wide system upgrade & modification log (code, ADRs, infra, governance) |

> **Golden Rule (Prevents CI Policy Blockers):**
> Always follow **Issue (`05`) → Plan (`06`) → Branch (`13`) → Code & Tests (`07`, `09`–`12`) → PR with `Closes #<N>` (`08`, `13`)**. Never open a PR before creating or confirming its GitHub Issue with `gh issue create` / `gh issue view`.

> **Why `knowledge/` instead of `.agents/skills/`?**
> Your machine's global **`agent-sdlc-brain`** plugin already registers all 17 skills automatically in Antigravity. Keeping them under `knowledge/` gives human developers, reviewers, and any AI tool complete repository-local documentation without duplicating skill registrations.

---

## How to Develop with These Skills

### Phase 0 — Bootstrap
| # | Skill | When to Invoke | Example Prompt in Antigravity |
| :--- | :--- | :--- | :--- |
| **00** | [`00-agent-setup`](./skills/00-agent-setup/SKILL.md) | Starting a repo or refreshing SDLC scaffolding | *"Run `agent-setup` to refresh `knowledge/` and verify hooks."* |

### Phase 1 — Define
| # | Skill | When to Invoke | Example Prompt in Antigravity |
| :--- | :--- | :--- | :--- |
| **01** | [`01-requirements-gathering`](./skills/01-requirements-gathering/SKILL.md) | Eliciting requirements & user stories | *"Use `requirements-gathering` to draft user stories for X."* |
| **02** | [`02-requirements-analysis`](./skills/02-requirements-analysis/SKILL.md) | Writing acceptance criteria & prioritization | *"Use `requirements-analysis` to write Gherkin ACs and MoSCoW priorities."* |
| **03** | [`03-software-architecture`](./skills/03-software-architecture/SKILL.md) | Designing modules, APIs, schemas, or ADRs | *"Use `software-architecture` to draft ADR-XXX for Y."* |
| **04** | [`04-project-planning`](./skills/04-project-planning/SKILL.md) | Roadmaps, milestones, sprint planning | *"Use `project-planning` to break Phase 1 into milestones."* |
| **05** | [`05-ticket-management`](./skills/05-ticket-management/SKILL.md) | Creating GitHub Issues (feature, bug, spike, debt) | *"Use `ticket-management` to draft a feature issue for Z."* |

### Phase 2 — Build
| # | Skill | When to Invoke | Example Prompt in Antigravity |
| :--- | :--- | :--- | :--- |
| **06** | [`06-implementation-planning`](./skills/06-implementation-planning/SKILL.md) | Designing implementation approach before coding | *"Use `implementation-planning` to plan Issue #12 before editing code."* |
| **07** | [`07-code-implementation`](./skills/07-code-implementation/SKILL.md) | Writing production code (SOLID, clean code, security) | *"Implement Issue #12 following `code-implementation` and `GEMINI.md`."* |
| **08** | [`08-code-review`](./skills/08-code-review/SKILL.md) | Self-reviewing diffs, writing PRs, handling feedback | *"Run `code-review` on my current branch diff before opening a PR."* |

### Phase 3 — Verify
| # | Skill | When to Invoke | Example Prompt in Antigravity |
| :--- | :--- | :--- | :--- |
| **09** | [`09-unit-testing`](./skills/09-unit-testing/SKILL.md) | Writing isolated unit tests (AAA pattern) | *"Use `unit-testing` to add unit tests for module X."* |
| **10** | [`10-integration-testing`](./skills/10-integration-testing/SKILL.md) | Testing API, DB, and service boundaries | *"Use `integration-testing` to test endpoint Y and DB policies."* |
| **11** | [`11-e2e-testing`](./skills/11-e2e-testing/SKILL.md) | Automating critical end-to-end user journeys | *"Use `e2e-testing` to write Playwright specs for flow Z."* |
| **12** | [`12-test-strategy`](./skills/12-test-strategy/SKILL.md) | Designing the test pyramid & coverage gates | *"Use `test-strategy` to define our test plan and coverage thresholds."* |

### Phase 4 — Ship & Sustain
| # | Skill | When to Invoke | Example Prompt in Antigravity |
| :--- | :--- | :--- | :--- |
| **13** | [`13-git-workflow`](./skills/13-git-workflow/SKILL.md) | Branching, worktrees, atomic commits, PRs | *"Use `git-workflow` to branch `feat/12-...` and prepare the PR."* |
| **14** | [`14-cicd-pipelines`](./skills/14-cicd-pipelines/SKILL.md) | Designing & maintaining GitHub Actions | *"Use `cicd-pipelines` to configure `ci.yml` and scheduled ops."* |
| **15** | [`15-deployment`](./skills/15-deployment/SKILL.md) | Staging/prod releases, rollbacks, smoke checks | *"Use `deployment` + `pre-deployment-checklist` to plan release v1.0."* |
| **16** | [`16-documentation`](./skills/16-documentation/SKILL.md) | READMEs, CHANGELOGs, API docs, runbooks | *"Use `documentation` to update README and CHANGELOG for this release."* |

---

## How Policies Are Enforced

1. **Always-On Rules:** Global `agent-sdlc-brain` plugin rules + project root [`GEMINI.md`](../GEMINI.md).
2. **Deterministic Antigravity Hooks:**
   - **Hard `deny`**: Blocks writing live API keys/secrets outside `.env.example`.
   - **Interactive `force_ask`**: Prompts explicit confirmation before committing directly to `main`, using non-Conventional Commits, force-pushing, or tripping project-specific guardrails.
3. **Repo-Native Git & GitHub Gates:** `.githooks/` (`pre-commit`, `commit-msg`) + `.github/` Issue/PR templates + `.github/workflows/pr-policy.yml`.
