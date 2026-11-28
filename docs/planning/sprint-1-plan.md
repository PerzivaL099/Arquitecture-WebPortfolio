# Sprint 1 Plan — Milestone M1 (Foundation, Test Strategy & CI/CD Ops)

- **Sprint:** Sprint 1 (Milestone M1: Foundation, Test Strategy & CI/CD Ops)
- **Dates:** 2026-11-30 to 2026-12-13 (2 weeks)
- **Sprint Goal:** Establish a clean, strictly typed Next.js App Router + Tailwind CSS foundation with an automated Playwright/Vitest/Lighthouse test harness and GitHub Actions CI + Supabase Free-Tier ops workflows so every subsequent feature PR merges behind green automated gates.
- **GitHub Milestone:** [M1: Foundation, Test Strategy & CI/CD Ops](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/milestone/1)

---

## 1. Team Capacity

- **Engineer:** Mario Eduardo Estrada Sanchez (Solo Lead Engineer)
- **Weekly Bandwidth:** 8–12 hours/week
- **Total Sprint Capacity:** 16–24 hours (Target commitment: **9 Story Points / ~14–20 hours**, leaving 2–4 hours buffer for cloud account / env provisioning)
- **Known Absences / Constraints:** Full-time SDET schedule; development concentrated in evening and weekend blocks (`ADR-000`).

---

## 2. Committed Issues

| Issue # | Title | Skills | Pts | Est. Hours | Priority | Dependencies / Execution Order |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| [#8](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/8) | `chore(foundation): scaffold Next.js App Router, TypeScript, Tailwind CSS, and ESLint/Prettier` | `06`, `07`, `13` | 3 | 4–6 h | `critical` | **Start first** — unblocks `#9`, `#10`, `#20`, `#15` |
| [#9](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/9) | `chore(qa): author Test Strategy (12) and configure Playwright + Lighthouse CI harnesses` | `12`, `09`, `11` | 3 | 5–7 h | `high` | Depends on `#8` |
| [#10](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/10) | `ci(ops): implement ci.yml, lighthouse.yml, supabase-keepalive.yml, and supabase-backup.yml` | `14`, `07`, `16` | 3 | 5–7 h | `high` | Depends on `#8` & `#9` |

**Stretch Item (Only if M1 completes early):** Begin [#15](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/15) (Supabase SQL migration & RLS setup) or [#20](https://github.com/PerzivaL099/Arquitecture-WebPortfolio/issues/20) (Sanity Studio `/studio` embed).

---

## 3. Execution Sequence (Per `knowledge/SDLC-LIFECYCLE.md`)

For each committed issue (`#8` → `#9` → `#10`):
1. Run `06-implementation-planning` before editing code.
2. Cut branch `chore/<N>-<short-slug>` from `main`.
3. Implement (`07-code-implementation` / `12-test-strategy` / `14-cicd-pipelines`) with atomic Conventional Commits.
4. Verify locally (`npx tsc --noEmit`, `npm run lint`, `npm run build`, unit + Playwright smoke tests).
5. Self-review against `knowledge/checklists/pre-merge-checklist.md`, open PR with `Closes #<N>`, and confirm `policy-gates` + `ci.yml` pass.

---

## 4. Dependency Blockers & Pre-Requisites

- **GitHub Branch Protection (Owner action):** Enable branch protection on `main` requiring PR + `policy-gates` (and add `ci.yml` check once `#10` merges).
- **Supabase & Vercel Accounts (Before `#10` dry-run):** Provision free-tier Supabase project (for `SUPABASE_DB_URL` secret needed to dry-run `supabase-keepalive.yml` and `supabase-backup.yml`) and connect Vercel Hobby preview deployments to `PerzivaL099/Arquitecture-WebPortfolio`.

---

## 5. Sprint Risks

- **Windows Playwright Browser Install / CI Parity:** Playwright WebKit/Chromium versions must stay pinned in `package.json` and `ci.yml` with npm/Playwright caching so PR CI stays strictly `< 5 minutes` (`NFR-012`).
- **Node.js / Next.js + Sanity v3 Compatibility:** Pin compatible React / Next.js App Router and `next-sanity` versions in `#8` to prevent peer-dependency churn when embedding `/studio` in `#20`.
