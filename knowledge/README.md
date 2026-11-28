# Kass Architecture Studio — AI SDLC Knowledge Base

> **Living engineering playbook** for developing **Kass Architecture Studio** (`Next.js App Router + Tailwind CSS + Sanity.io + Supabase + Resend + Vercel`) using the **Agent SDLC Brain** in VS Code (Google Antigravity extension), `agy` CLI, and Antigravity IDE.

---

## 1. What Lives in `knowledge/`?

| Path | Purpose |
| :--- | :--- |
| [`SDLC-LIFECYCLE.md`](./SDLC-LIFECYCLE.md) | **Start here:** End-to-end visual lifecycle map, Phase → Skill (`00`–`16`) matrix, and exact `git`/`gh` commands |
| [`SDLC-CHANGELOG.md`](./SDLC-CHANGELOG.md) | Versioned upgrade & modification log of the global `agent-sdlc-brain` methodology |
| [`policies/GEMINI.md`](./policies/GEMINI.md) | Universal engineering identity, 6 Core SDLC Principles, Quality Bar, and GitHub Rules |
| [`policies/AGENTS.md`](./policies/AGENTS.md) | Mandatory SDLC decision tree mapping scenarios to skills `00`–`16` |
| [`skills/`](./skills/) | Complete catalog of all **17 SDLC skills** (`00-agent-setup` … `16-documentation`), templates, references, and scripts |
| [`checklists/`](./checklists/) | 5 mandatory gate checklists (`new-project-kickoff`, `feature-lifecycle`, `pre-merge`, `pre-deployment`, `post-mortem`) |
| Root [`GEMINI.md`](../GEMINI.md) | Project Kass rules: ADR 000's 6 Engineering Filters, 4 Hard Operational Guardrails, and ADR 007 SDET gates |
| Root [`CHANGELOG.md`](../CHANGELOG.md) | Project Kass system-wide upgrade & modification log (app, ADRs, infra, governance) |

> **Golden Rule (Prevents CI Policy Blockers):**
> Always follow **Issue (`05`) → Plan (`06`) → Branch (`13`) → Code & Tests (`07`, `09`–`12`) → PR with `Closes #<N>` (`08`, `13`)**. Run `gh issue create` (or verify `#<N>` via `gh issue view`) *before* creating a branch or opening a PR.

> **How discovery works without duplication:**
> Your machine's global **`agent-sdlc-brain`** plugin (`~/.gemini/config/plugins/agent-sdlc-brain/`) automatically activates all 17 skills and global hooks in Antigravity. Keeping this copy inside `knowledge/` makes the full methodology transparent, version-controlled, and handoff-ready for Kass's future engineers without causing duplicate skill registrations.

---

## 2. How to Use Each Skill to Develop Project Kass

### Phase 0 — Bootstrap
| # | Skill | Kass Application | Prompt Example |
| :--- | :--- | :--- | :--- |
| **00** | [`00-agent-setup`](./skills/00-agent-setup/SKILL.md) | Refresh `knowledge/`, `.githooks/`, `.github/` after updating `agent_brain` | *"Run `agent-setup` to refresh `knowledge/` from the latest brain."* |

### Phase 1 — Define (Completed / Living Reference)
| # | Skill | Kass Application | Prompt Example |
| :--- | :--- | :--- | :--- |
| **01** | [`01-requirements-gathering`](./skills/01-requirements-gathering/SKILL.md) | Elicit client revision rounds & new scope items against [`docs/PRD.md`](../docs/PRD.md) | *"Use `requirements-gathering` to capture Kass's Round 1 feedback as stories."* |
| **02** | [`02-requirements-analysis`](./skills/02-requirements-analysis/SKILL.md) | Turn FRs/NFRs into Gherkin acceptance criteria & MoSCoW scope | *"Use `requirements-analysis` to write ACs for the `/portal` sign-off gate."* |
| **03** | [`03-software-architecture`](./skills/03-software-architecture/SKILL.md) | Maintain [`docs/adr/ADR 000–007`](../docs/adr/) using ADR 000's 6-section format | *"Use `software-architecture` to draft ADR 008 following ADR 000."* |
| **04** | [`04-project-planning`](./skills/04-project-planning/SKILL.md) | Sequence 8–12 h/week sprints across Next.js scaffold, CMS, Portal, QA | *"Use `project-planning` to map ADR 001–007 Phase A tasks into sprints."* |
| **05** | [`05-ticket-management`](./skills/05-ticket-management/SKILL.md) | Create tracked GitHub Issues (`feature`, `bug`, `spike`, `tech-debt`) | *"Use `ticket-management` to create GitHub Issues for ADR 004 `/qr` route."* |

### Phase 2 — Build
| # | Skill | Kass Application | Prompt Example |
| :--- | :--- | :--- | :--- |
| **06** | [`06-implementation-planning`](./skills/06-implementation-planning/SKILL.md) | Plan files, schemas, RLS policies, and edge cases before coding | *"Use `implementation-planning` to plan Issue #4 (`/portal` RLS policies)."* |
| **07** | [`07-code-implementation`](./skills/07-code-implementation/SKILL.md) | Build Next.js App Router routes, Sanity schemas, Supabase queries, Resend email | *"Implement Issue #4 using `code-implementation` and Project Kass `GEMINI.md`."* |
| **08** | [`08-code-review`](./skills/08-code-review/SKILL.md) | Self-review diffs against SOLID, security, and Kass's 4 Hard Guardrails | *"Run `code-review` on this branch against `GEMINI.md` and `pre-merge-checklist`."* |

### Phase 3 — Verify (SDET 60-Day Warranty Shield — ADR 007)
| # | Skill | Kass Application | Prompt Example |
| :--- | :--- | :--- | :--- |
| **09** | [`09-unit-testing`](./skills/09-unit-testing/SKILL.md) | Unit-test URL validators, UTM builders, non-blocking email wrappers | *"Use `unit-testing` to test external CAD URL validation and UTM builder."* |
| **10** | [`10-integration-testing`](./skills/10-integration-testing/SKILL.md) | Verify Supabase PostgreSQL RLS isolation (`Client A` vs `Client B`, `WIP`) | *"Use `integration-testing` to verify `/portal` RLS isolation boundaries."* |
| **11** | [`11-e2e-testing`](./skills/11-e2e-testing/SKILL.md) | Implement ADR 007 Playwright matrix (`magazine-responsive`, `qr-attribution`, `portal-rls-security`, `email-resilience`) | *"Use `e2e-testing` to build `tests/e2e/qr-attribution.spec.ts` per ADR 007."* |
| **12** | [`12-test-strategy`](./skills/12-test-strategy/SKILL.md) | Maintain ADR 007 test pyramid & Lighthouse Core Web Vitals gates | *"Use `test-strategy` to review coverage across all 6 Kass routes."* |

### Phase 4 — Ship & Sustain
| # | Skill | Kass Application | Prompt Example |
| :--- | :--- | :--- | :--- |
| **13** | [`13-git-workflow`](./skills/13-git-workflow/SKILL.md) | Branch `feat/<N>-<slug>`, atomic Conventional Commits, clean PRs | *"Use `git-workflow` to create `feat/3-qr-edge-route` and prepare the PR."* |
| **14** | [`14-cicd-pipelines`](./skills/14-cicd-pipelines/SKILL.md) | Implement ADR 007 workflows (`ci.yml`, `lighthouse.yml`, `supabase-keepalive.yml`, `supabase-backup.yml`) | *"Use `cicd-pipelines` to implement `supabase-keepalive.yml` and `supabase-backup.yml`."* |
| **15** | [`15-deployment`](./skills/15-deployment/SKILL.md) | Vercel staging/prod cutover, DNS switch, smoke checks, rollback plan | *"Use `deployment` + `pre-deployment-checklist` to prepare production cutover."* |
| **16** | [`16-documentation`](./skills/16-documentation/SKILL.md) | Client handoff README, runbooks, CHANGELOG, upgrade ceiling docs | *"Use `documentation` to finalize the contractual developer handoff docs."* |

---

## 3. Defense-in-Depth Policy Enforcement

| Layer | Mechanism | What It Enforces |
| :--- | :--- | :--- |
| **1. Always-On Rules** | Global `agent-sdlc-brain` + Root [`GEMINI.md`](../GEMINI.md) | SDLC workflow, ADR 000 filters, 4 Hard Guardrails |
| **2. Antigravity Hooks** | Global `hooks.json` + [`.agents/hooks.json`](../.agents/hooks.json) | **Hard `deny`**: live secrets. **Interactive `force_ask`** (overrideable): commits on `main`, non-Conventional Commits, force pushes, `gh pr create` missing `Closes #<N>` or valid title, `/qr` `301` redirects, `supabase.storage.from(...)` |
| **3. Local Git Hooks** | [`.githooks/`](../.githooks/) (`core.hooksPath = .githooks`) | Enforces branch & Conventional Commit rules for both AI and humans (`ALLOW_MAIN_COMMIT=1` for deliberate overrides) |
| **4. GitHub Gates** | [`.github/`](../.github/) templates + `pr-policy.yml` | PR title format, linked Issue (`Closes #N`), static scan for `/qr` `301` & `supabase.storage.from` |
