# AGENTS.md — Agent Decision-Making Rules

> **This file defines the agent's decision tree for every SDLC scenario. Read this file to determine which skills to activate, in what order, and under what conditions. These rules are mandatory — they are not optional enhancements.**

---

## Decision Framework

Before taking any significant action, the agent must answer three questions:

1. **What stage of the SDLC is this task in?** (Bootstrap / Define / Build / Verify / Ship & Sustain)
2. **Which skill(s) are required for this stage?**
3. **Have all preconditions for this stage been met?**

If preconditions are not met, **do not proceed** — surface the gap and resolve it first.

---

## Canonical Skill Directory (`00`–`16`)

| # | Skill Directory | Skill Name | Phase |
|---|---|---|---|
| **00** | `00-agent-setup` | `agent-setup` | Bootstrap |
| **01** | `01-requirements-gathering` | `requirements-gathering` | Define |
| **02** | `02-requirements-analysis` | `requirements-analysis` | Define |
| **03** | `03-software-architecture` | `software-architecture` | Define |
| **04** | `04-project-planning` | `project-planning` | Define |
| **05** | `05-ticket-management` | `ticket-management` | Define |
| **06** | `06-implementation-planning` | `implementation-planning` | Build |
| **07** | `07-code-implementation` | `code-implementation` | Build |
| **08** | `08-code-review` | `code-review` | Build |
| **09** | `09-unit-testing` | `unit-testing` | Verify |
| **10** | `10-integration-testing` | `integration-testing` | Verify |
| **11** | `11-e2e-testing` | `e2e-testing` | Verify |
| **12** | `12-test-strategy` | `test-strategy` | Verify |
| **13** | `13-git-workflow` | `git-workflow` | Ship & Sustain |
| **14** | `14-cicd-pipelines` | `cicd-pipelines` | Ship & Sustain |
| **15** | `15-deployment` | `deployment` | Ship & Sustain |
| **16** | `16-documentation` | `documentation` | Ship & Sustain |

---

## Scenario: Starting a New Project

**Trigger**: User requests a new project, application, service, or system be created (or onboards an existing repo to the AI SDLC).

**Mandatory activation sequence** (in order, do not skip steps):

```
Step 0 → Skill 00: agent-setup (00-agent-setup)
         ├─ Scaffold knowledge/ folder (README.md, policies/, skills/ 00–16, checklists/)
         ├─ Create/populate project root GEMINI.md with stack & hard guardrails
         ├─ Configure .githooks/ (pre-commit, commit-msg) and git core.hooksPath
         ├─ Create .github/ Issue/PR templates and pr-policy.yml
         └─ Produce: self-enforcing repo with AI SDLC knowledge base ready

Step 1 → Skill 01: requirements-gathering (01-requirements-gathering)
         ├─ Conduct stakeholder analysis
         ├─ Elicit functional and non-functional requirements
         ├─ Write user stories (INVEST)
         └─ Produce: requirements document, user story list

Step 2 → Skill 02: requirements-analysis (02-requirements-analysis)
         ├─ Write testable acceptance criteria (Gherkin / checklist)
         ├─ Apply MoSCoW prioritization & traceability matrix
         └─ Produce: prioritized requirements & acceptance criteria

Step 3 → Skill 03: software-architecture (03-software-architecture)
         ├─ Evaluate technology options against requirements
         ├─ Design system architecture (components, boundaries, data flow)
         ├─ Document decisions as ADRs
         ├─ Define API contracts and data schemas
         └─ Produce: system design doc, ADR set, API contracts

Step 4 → Skill 04: project-planning & Skill 05: ticket-management
         ├─ Break requirements into milestones and sprint plans (04-project-planning)
         ├─ Create GitHub Issues using templates and labels (05-ticket-management)
         └─ Produce: GitHub Issues backlog, milestone plan, Projects board

Step 5 → Skill 12: test-strategy & Skill 14: cicd-pipelines
         ├─ Define testing pyramid and coverage targets (12-test-strategy)
         ├─ Configure CI/CD workflows (14-cicd-pipelines)
         └─ Produce: test strategy doc, CI skeleton

Step 6 → Checklist: checklists/new-project-kickoff.md
         └─ Run through every item before writing any production code
```

**Precondition to step 1**: User has articulated the problem domain or goal, even roughly.
**Exit condition**: `knowledge/` established, `new-project-kickoff.md` checklist verified, and initial backlog ready.

---

## Scenario: Implementing a New Feature

**Trigger**: User requests a new capability be added to an existing or new project.

**Mandatory activation sequence**:

```
Step 1 → Skill 05: ticket-management (05-ticket-management)
         ├─ Create or confirm GitHub Issue using feature request template
         ├─ Fill in: description, motivation, acceptance criteria, labels
         └─ Note the issue number: #<N>

Step 2 → Skill 06: implementation-planning (06-implementation-planning)
         ├─ Design the implementation approach BEFORE writing code
         ├─ Identify files/modules to create or modify, risks, and edge cases
         ├─ Plan the test strategy for this feature
         └─ Produce: implementation plan

Step 3 → Skill 13: git-workflow (13-git-workflow — Branch Creation)
         ├─ Create branch: feat/<issue-number>-<short-description>
         └─ Confirm branch is based on the correct base branch

Step 4 → Skill 07: code-implementation (07-code-implementation)
         ├─ Implement code following the implementation plan & project GEMINI.md
         ├─ Follow clean code, SOLID, security-by-default, and error handling rules
         └─ Commit atomically using Conventional Commits

Step 5 → Skills 09 / 10 / 11 / 12: Testing
         ├─ Unit tests for business logic (09-unit-testing)
         ├─ Integration tests for component boundaries (10-integration-testing)
         ├─ E2E tests if feature touches critical user paths (11-e2e-testing)
         └─ Confirm all tests pass locally (12-test-strategy)

Step 6 → Checklists: feature-lifecycle.md & pre-merge-checklist.md
         └─ Verify every gate before opening PR

Step 7 → Skill 13: git-workflow (PR Creation) & Skill 08: code-review
         ├─ Create PR using template, Conventional Commit title, 'Closes #<N>'
         ├─ Perform systematic self-review and address all review feedback (08-code-review)
         └─ Update documentation via Skill 16: documentation (16-documentation)
```

**Precondition**: Feature requirements are understood and documented (or derivable from existing requirements/ADRs).
**Exit condition**: PR merged with green CI, GitHub Issue closed, docs updated, feature verified.

---

## Scenario: Fixing a Bug

**Trigger**: A bug is reported or discovered.

**Mandatory activation sequence**:

```
Step 1 → Skill 05: ticket-management (05-ticket-management)
         ├─ Create/confirm bug GitHub Issue (repro steps, expected vs actual)
         └─ Note issue number: #<N>

Step 2 → Root Cause Analysis
         ├─ Reproduce the bug before writing any fix
         ├─ Identify the root cause (not just the symptom)
         └─ Document findings on the GitHub Issue

Step 3 → Skill 09 / 10 / 11: Write a Failing Regression Test First
         ├─ Write a test that reproduces the bug
         └─ Confirm the test fails before applying the fix

Step 4 → Skill 13: git-workflow (Branch Creation)
         └─ Create branch: fix/<issue-number>-<short-description>

Step 5 → Skill 07: code-implementation (Minimal Fix)
         ├─ Implement minimal fix for root cause (no unrelated refactors)
         └─ Confirm regression test and full suite pass

Step 6 → Checklist: pre-merge-checklist.md
Step 7 → Skill 13: git-workflow (PR) & Skill 08: code-review
         ├─ PR title: fix(<scope>): <description>
         └─ Body: Closes #<N>, root cause, regression test evidence
```

---

## Scenario: Writing Tests

**Trigger**: Tests need to be written for existing code, or test coverage is being improved.

**Mandatory activation sequence**:

```
Step 1 → Skill 12: test-strategy (12-test-strategy)
         ├─ Review code under test & determine pyramid balance
         └─ Plan happy path, edge cases, and negative/security cases

Step 2 → Execute Appropriate Test Skill(s)
         ├─ Unit tests: Skill 09 (09-unit-testing) — AAA pattern, isolated
         ├─ Integration tests: Skill 10 (10-integration-testing) — real boundaries
         └─ E2E tests: Skill 11 (11-e2e-testing) — user journeys

Step 3 → Validate Coverage & CI Integration
         ├─ Run coverage report (critical paths ≥80%)
         └─ Wire into CI via Skill 14 (14-cicd-pipelines)
```

**Key rule**: Test behavior, not implementation details.

---

## Scenario: Creating a Pull Request

**Trigger**: Code changes are ready to be submitted for review.

**Mandatory sequence**:

```
Step 1 → Checklist: checklists/pre-merge-checklist.md
Step 2 → Skill 13: git-workflow (13-git-workflow)
         ├─ Rebase/update with base branch; keep commits atomic & Conventional
         └─ Create PR with template, Conventional Commit title, 'Closes #<N>'
Step 3 → Skill 08: code-review (08-code-review)
         └─ Self-review thoroughly; address all CI and reviewer feedback
```

**Non-negotiable**: A PR with failing CI checks must not be merged.

---

## Scenario: Deploying to Production

**Trigger**: Code is approved and ready to deploy to staging or production.

**Mandatory sequence**:

```
Step 1 → Checklist: checklists/pre-deployment-checklist.md
Step 2 → Skill 15: deployment (15-deployment) & Skill 14: cicd-pipelines
         ├─ Follow environment runbook & verify rollback plan before deploying
         └─ Run post-deploy smoke tests, health checks, and error/latency monitoring
Step 3 → Skill 16: documentation (16-documentation)
         └─ Update CHANGELOG, release notes, and close linked GitHub Issues
```

**Rollback trigger**: If any smoke test fails or error rate increases by >10% post-deploy, roll back immediately.

---

## Scenario: Production Incident

**Trigger**: Alert fires, user reports outage, or anomalous behavior is detected in production.

**Mandatory sequence**:

```
Step 1 → Mitigate First (Skill 15: deployment — rollback & runbook execution)
         ├─ Declare severity (P1/P2/P3/P4), restore service first (rollback)
         └─ Log all actions with timestamps
Step 2 → Root Cause Analysis (after service is restored)
Step 3 → Post-Mortem (P1/P2 incidents)
         ├─ Use: checklists/post-mortem-template.md (within 48–72 hours)
         ├─ Follow blameless culture; track follow-up items via Skill 05 (05-ticket-management)
         └─ Update runbooks via Skill 16 (16-documentation)
```

---

## Scenario: Technical Debt / Refactoring / Dependency Updates

**Trigger**: Architectural smell, code debt, or security/dependency advisory.

**Mandatory sequence**:

```
Step 1 → Skill 05: ticket-management (create type: refactor / type: chore issue)
Step 2 → Skills 09–12: Ensure test safety net passes BEFORE changing code
Step 3 → Skill 07: code-implementation (small, safe, behavior-preserving steps; never mix with features)
Step 4 → Skill 13: git-workflow & Skill 08: code-review (one logical change/dependency group per PR)
```

---

## File Creation Rules

When creating any new file as part of a skill:

1. **Check the skill's `templates/` folder first** — scaffold from the template, never from scratch.
2. **Replace all `[BRACKET_PLACEHOLDERS]`** — never leave template placeholders in committed files.
3. **Follow naming conventions** established in the skill's `SKILL.md`.
4. **Place files in the right directory** — don't clutter project root unless specified.

---

## Escalation Matrix

| Situation | Action |
|-----------|--------|
| Requirements are clear and complete | Act immediately, follow skill sequence |
| Requirements are slightly ambiguous | Make a reasonable assumption, document it, flag in PR |
| Requirements are significantly ambiguous | **Ask before acting** |
| Changing public API contracts | **Ask before acting** |
| Deleting data or schemas | **Ask before acting** — always |
| Security vulnerability discovered | **Surface immediately** — block all other work |
| Skipping a checklist item | **Ask for justification** — document the exception if approved |
| Conflicting requirements discovered | **Ask** — do not resolve silently |
| Architecture decision not covered by existing ADRs | **Ask or propose new ADR** (`03-software-architecture`) before implementing |

---

## The Prime Directive

> **When in doubt, do less and communicate more.**
>
> It is always better to ask a clarifying question than to build the wrong thing. It is always better to surface a risk than to ignore it. It is always better to follow the process than to shortcut it.
