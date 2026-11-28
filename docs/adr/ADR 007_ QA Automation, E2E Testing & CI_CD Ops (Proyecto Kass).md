# **ADR 007: QA Automation, E2E Testing & CI/CD Ops**

* **Status:** Proposed  
* **Date:** November 2026  
* **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1\. Context & Problem Statement**

Project Kass combines a media-heavy dual-page editorial magazine, a headless CMS (`/studio`), an authenticated admin/client portal (`/admin` and `/portal`), a dynamic Edge QR router (/qr), and a custom SMTP notification pipeline inside a single Next.js repository.

Because the contract includes a **60-day post-launch bug warranty** alongside a solo **8–12 hour/week** freelance schedule, manual regression testing after every revision round or post-launch fix is both time-consuming and error-prone. In addition, ADR 003 identified two operational gaps in Supabase's Free Tier—a **7-day inactivity pause** and **zero automatic database backups**—that must be automated to prevent silent production downtime.

This ADR defines a lean, \$0 MXN/month automated testing and CI/CD operations suite that leverages SDET best practices without introducing paid QA SaaS tools.

# **2\. Requirements**

## **Functional Requirements (FR)**

* **FR-01 (Multi-Breakpoint Layout E2E):** Automatically verify that dual-page Verso/Recto spreads render side-by-side on desktop (`1440px`), support horizontal navigation on tablet (`768px`), and unroll vertically without horizontal overflow on mobile (`375px`).  
* **FR-02 (Security & RLS Boundary Tests):** Execute automated API/browser tests confirming an authenticated `client` account cannot read another client's project, access `internal_financials` or `contractor_rfis`, or view `WIP` deliverables.  
* **FR-03 (Critical Funnel E2E):** Verify the end-to-end journey: `/qr` returns `307 Temporary Redirect` with UTM params \-\> `/contact` persists an inquiry with `utm_source` in Supabase \-\> client milestone sign-off in `/portal` updates `signed_off_at`.  
* **FR-04 (Automated Free-Tier Ops):** Run scheduled workflows to ping Supabase every 3 days (preventing the 7-day inactivity pause) and export a weekly `pg_dump` backup for disaster recovery.

## **Non-Functional Requirements (NFR)**

* **NFR-01 (Core Web Vitals Enforcement):** Gate production merges on Lighthouse thresholds of LCP \<= 2.0s, CLS \< 0.05, and Performance \>= 90 on mobile 4G throttling.  
* **NFR-02 (\$0/Month Baseline Cost):** Run all CI checks, E2E suites, and scheduled ops jobs within GitHub Actions' free tier (2,000 minutes/month on private repos; unlimited on public repos) and Vercel's built-in preview deployments.  
* **NFR-03 (Fast Feedback Loop):** Keep PR CI checks (TypeScript typecheck, ESLint, build, and smoke E2E) under **5 minutes** to fit tight evening/weekend development blocks.  
* **NFR-04 (Clean Handoff):** Store all test specs and `.github/workflows/*.yml` files directly in the repository with clear `README.md` run instructions so any future engineer can execute the suite locally.

# **3\. Decision: Playwright E2E \+ Lighthouse CI \+ GitHub Actions Ops Workflows**

We will standardize on **Playwright** for end-to-end and API security testing, **Lighthouse CI** for Core Web Vitals auditing, and **GitHub Actions** for pull-request quality gates and scheduled Supabase Free Tier maintenance.

## **Architectural Rationale**

1. **Playwright Across Viewports & APIs:** Playwright natively emulates desktop (`1440x900`), tablet (`768x1024`), and mobile (`375x812`) viewports in headless Chromium/WebKit and supports direct HTTP request testing—allowing one tool to verify UI layout shifts, `/qr` `307` headers, and Supabase PostgREST RLS rejections.  
2. **Zero-Cost CI/CD & Scheduled Ops:** GitHub Actions runs on every pull request against Vercel's automatic preview URLs and executes the two lightweight cron workflows committed in **ADR 003** (3-day keep-alive ping and weekly `pg_dump` backup) at **\$0 MXN/month**.  
3. **Regression Insurance for the 60-Day Warranty:** If Kass requests a revision during Round 1/Round 2 or reports an issue post-launch, running `npx playwright test` verifies within minutes that a CSS or schema tweak didn't silently break mobile scrolling, `/qr` redirects, or `/portal` permissions.  
4. **Self-Documenting System Behavior:** A concise Playwright suite acts as executable documentation for any future developer inheriting the repository.

# **4\. Alternatives Considered & Client Maintenance Costs**

| Option | Architectural Model | Initial Monthly Cost | Scaling / Maintenance Cost | Verdict |
| :---- | :---- | :---- | :---- | :---- |
| **Playwright \+ Lighthouse CI \+ GitHub Actions** *(Selected)* | Repo-native E2E, perf gates, and cron YAML workflows | **\$0 MXN/month** *(2,000 free CI mins/mo on private GitHub repos)* | **\$0 MXN/month** (total suite \+ weekly cron uses \< 60 mins/month). | **Accepted:** Zero recurring cost, native multi-viewport \+ API testing, and covers both ADR 003 ops guardrails. |
| **Cypress \+ Cypress Cloud** | Browser E2E runner \+ hosted test dashboard | **\$0** (local) / **\$67+/mo** (Cloud teams) | Cloud parallelization and hosted recordings require paid tiers. | **Rejected:** Playwright offers better native WebKit/mobile emulation and zero-cost HTML trace artifacts in GitHub Actions. |
| **Manual QA Only \+ Manual DB Restores** | Ad-hoc browser clicking before launch | **\$0 MXN/month** | High risk of unnoticed RLS regressions, broken mobile spreads, or a 7-day Supabase pause during the 60-day warranty. | **Rejected:** Fragile and wastes scarce freelance hours on repetitive manual checks. |
| **Third-Party Monitoring & Backup SaaS** *(Better Stack, SnapShooter)* | External uptime pingers & scheduled Postgres backup SaaS | **\$0–\$29 USD/month** | Adds extra vendor accounts to transfer and manage at handoff. | **Rejected:** GitHub Actions cron workflows solve both needs inside the same repository at \$0/month. |

# **5\. CI/CD Pipeline, Test Matrix & Automated Ops Workflows**

## **GitHub Actions Workflow Map (`.github/workflows/`)**

| Workflow File | Trigger | Responsibilities | Free-Tier Guardrail Protected |
| :---- | :---- | :---- | :---- |
| **ci.yml** | Push / Pull Request to `main` | Runs `tsc --noEmit`, `npm run lint`, `npm run build`, and Playwright smoke \+ RLS tests against staging/local build. | Prevents broken deploys and security regressions. |
| **lighthouse.yml** | PR to `main` (manual or on-demand) | Audits `/`, `/projects/[slug]`, and `/contact` on throttled 4G; enforces LCP \<= 2.0s and CLS \< 0.05. | Protects mobile QR scan experience. |
| **supabase-keepalive.yml** | Cron (`0 12 */3 * *` — every 3 days) | Calls a lightweight read-only health query (`SELECT 1` or `/api/health`) against Supabase. | Prevents Supabase's **7-day inactivity pause**. |
| **supabase-backup.yml** | Cron (`0 6 * * 0` — weekly Sunday) | Runs `pg_dump --clean --if-exists` via Supabase connection string, encrypts/compresses `.sql.gz`, and uploads as a 90-day GitHub Artifact (or private backup branch). | Covers Supabase Free Tier's **no automatic backups** gap. |

## **Core Playwright Test Matrix (`tests/e2e/`)**

1. **`magazine-responsive.spec.ts`:** Asserts dual-column Verso/Recto visibility at `1440px`, zero horizontal scroll overflow (`scrollWidth <= clientWidth`) at `375px`, keyboard `ArrowRight`/`ArrowLeft` navigation, and SVG blueprint lightbox open/close.  
2. **`qr-attribution.spec.ts`:** Calls `/qr` with `maxRedirects: 0`, asserts HTTP `307`, `Cache-Control: no-store`, and `Location` containing `utm_source=presentation_card`; follows through to `/contact` and asserts `utm_source` persists on submission.  
3. **`portal-rls-security.spec.ts`:** Authenticates as seeded `Client A`; verifies `Client A` can read their own 5 phases and toggle `client_signed_off`, while direct PostgREST queries for `Client B`'s project, `internal_financials`, or `WIP` deliverables return empty/rejected.  
4. **`email-resilience.spec.ts`:** Mocks an SMTP/Resend failure during `/contact` submission and confirms the inquiry row still writes cleanly to Supabase without throwing a `500` error to the user.

# **6\. Implementation & Task Breakdown Matrix**

## **Phase A: Development**

1. **Test Harness Setup:** Install `@playwright/test` with Chromium and Mobile Safari (WebKit) projects, configure `playwright.config.ts` with `webServer`, and seed deterministic staging test accounts (`admin`, `client_a`, `client_b`).  
2. **Core E2E & RLS Suite:** Write the 4 core spec files covering responsive spreads, `/qr` redirects, RLS permission isolation, and non-blocking `/contact` resilience.  
3. **CI & Ops Workflows:** Commit `ci.yml`, `lighthouse.yml`, `supabase-keepalive.yml`, and `supabase-backup.yml` under `.github/workflows/`.

## **Phase B: Testing & QA (SDET Perspective)**

1. **Dry-Run Scheduled Ops:** Manually trigger `workflow_dispatch` on both `supabase-keepalive.yml` and `supabase-backup.yml`; download the generated `.sql.gz` artifact and verify it restores cleanly onto a local/staging Postgres instance.  
2. **Negative Security Verification:** Temporarily loosen an RLS policy in staging and confirm `portal-rls-security.spec.ts` immediately fails CI, proving the security test actually catches regressions.  
3. **Pre-Launch Gate:** Require 100% green `ci.yml` and passing Lighthouse scores before Round 2 Staging sign-off and production DNS cutover.

## **Phase C: Deployment & Technical Handoff**

1. **GitHub Secrets Configuration:** Configure `SUPABASE_DB_URL`, `SUPABASE_SERVICE_ROLE_KEY` (only for CI test seeding/backups), and staging test credentials as encrypted GitHub Repository Secrets under Kass's transferred GitHub account.  
2. **Documentation (`README.md`):** Document how to run `npx playwright test`, where weekly database backup artifacts live in GitHub Actions, and how to disable the keep-alive/backup workflows if Kass upgrades to **Supabase Pro (\$25 USD/month)** in the future.

