# **ADR 003: Unified Custom Admin Dashboard & Client Portal (Next.js \+ Supabase)**

* **Status:** Proposed  
* **Date:** November 2026  
* **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1\. Context & Problem Statement**

Rather than splitting studio operations across third-party tools (such as Notion or Airtable) and a separate public website, the entire ecosystem—public magazine portfolio, Kass's internal Master Command Center, and private Client Portals—will live inside a single unified web application.

Key architectural and operational drivers include:

* **Single-Platform Brand Cohesion:** Clients interact with a white-labeled, custom-designed portal under Kass's own domain (e.g., `/portal`) that matches the editorial aesthetic of the public magazine portfolio.  
* **Database-Level Security (RBAC & RLS):** Kass requires unrestricted access to all active projects, financials, invoice logs, and contractor RFIs. Clients must be strictly isolated to their own project roadmap, approved drawings, and meeting logs, enforced at the database layer rather than relying on manual page sharing.  
* **Zero Recurring Overhead:** The project operates under a **\$7,000 MXN** fixed budget and targets a **\$0 MXN/month** baseline operating cost for the client.  
* **AI-Accelerated Delivery:** While a custom dashboard traditionally adds backend overhead, modern AI-assisted scaffolding makes building typed Next.js routes, Tailwind UI components, and Supabase schemas fast and maintainable within the project timeline.

# **2\. Requirements**

## **Functional Requirements (FR)**

* **FR-01 (Role-Based Access Control):** Support two distinct authenticated roles: `admin` (Kass, full read/write access via `/admin`) and `client` (project owners, scoped read \+ approval-action access via `/portal`).  
* **FR-02 (Master Studio Command Center — `/admin`):** Multi-project pipeline tracker (Inquiry \-\> Feasibility \-\> Schematic Design \-\> Design Development \-\> Permitting \-\> Construction \-\> Handover), critical path milestones, drawing version links, internal financials, and incoming `/contact` leads.  
* **FR-03 (Isolated Client Portal — `/portal`):** Dedicated project dashboard displaying the live 5-phase architectural roadmap, read-only drawing repository (WIP, For Client Review, Permit Set, IFC), interactive milestone sign-off checkboxes, and chronological meeting logs.  
* **FR-04 (One-Click Client Onboarding):** Admin flow to create a new project record, auto-seed the 5 standard architectural phases, and send a magic-link or email invite to the client.  
* **FR-05 (Unified Navigation):** Seamless integration with the Next.js App Router frontend (ADR 001\) and Sanity.io Studio (`/studio`, ADR 002\) under one repository and deployment.

## **Non-Functional Requirements (NFR)**

* **NFR-01 (Strict Data Isolation):** Enforce PostgreSQL Row-Level Security (RLS) policies so an authenticated client cannot query another client's project or any internal studio financial columns, even via direct API calls.  
* **NFR-02 (\$0/Month Baseline Cost):** Operate comfortably within Supabase's Free Tier (500 MB PostgreSQL database, 50,000 monthly active users, 1 GB file storage) and Vercel's Free Tier.  
* **NFR-03 (Maintainability & Handoff):** Strongly typed TypeScript schema (auto-generated from Supabase), clean Server Actions/API routes, and full `README.md` documentation so any future software engineer can extend the platform.

# **3\. Decision: Custom Unified Web App (Next.js App Router \+ Supabase)**

We will build both the **Admin Command Center (`/admin`)** and the **Client Portal (`/portal`)** directly inside the existing **Next.js (App Router)** repository, backed by **Supabase (PostgreSQL \+ Auth)**.

## **Architectural Rationale**

1. **One Codebase, One Domain:** Eliminates context switching between external SaaS tools. Public visitors browse `/`, Kass manages studio operations at `/admin` (and publishes magazine spreads at `/studio`), and clients log in at `/portal`.  
2. **True Row-Level Security (RLS):** Supabase Auth pairs natively with PostgreSQL RLS policies. Access control is enforced at the database engine level, guaranteeing that client queries only ever return rows where `client_id = auth.uid()`.  
3. **Zero Monthly SaaS Fees (\$0 MXN/month):** Avoids per-seat portal pricing (Airtable/Softr) and recurring USD subscriptions (Monograph/Houzz Pro), keeping Kass's fixed operating cost at \$0/month.  
4. **Direct Intake-to-Project Pipeline:** Submissions from the public `/contact` form write directly into the `inquiries` table in Supabase, appearing immediately in Kass's `/admin` dashboard ready to be converted into an active project with one click.

# **4\. Alternatives Considered & Client Maintenance Costs**

| Option | Architectural Model | Initial Monthly Cost | Scaling / Maintenance Cost | Verdict |
| :---- | :---- | :---- | :---- | :---- |
| **Next.js \+ Supabase** *(Selected)* | Unified Custom Web App \+ Managed PostgreSQL & Auth | **\$0 MXN/month** *(Free Tier: 500 MB DB, 50k MAU, 1 GB storage)* | **\$25 USD/month** (\~\$500 MXN) only if DB exceeds 500 MB or needs daily automated backups. *(Note: Free tier pauses after 7 days of zero DB activity; mitigated via lightweight cron ping or Pro upgrade.)* | **Accepted:** Unifies the entire system in one place, delivers white-labeled UX, enforces true RLS security, and stays at \$0/month. |
| **Notion** | Private Master DB \+ Duplicated Client Pages | **\$0 MXN/month** *(Free Plan)* | **\~\$10–\$12 USD/month** if adding team seats. | **Rejected:** Splits the experience off-domain; lacks native database-level row security for shared databases. |
| **Airtable \+ Interfaces** | Relational DB \+ Client Portal Wrapper | **\$0 MXN/month** *(Read-only views)* | **\~\$20 USD/user/month** for interactive seats or **\$49+/month** for portal tools. | **Rejected:** Interactive client approvals require paid per-seat licenses. |
| **Architecture SaaS** *(Monograph, Houzz Pro)* | Dedicated Practice Management SaaS | **\~\$45–\$100+ USD/month** | Recurring annual USD subscription. | **Rejected:** Disproportionate recurring overhead for an emerging solo studio. |

# **5\. Database Schema & Security Architecture (PostgreSQL / Supabase)**

| Table | Key Columns | Access Policy (RLS) |
| :---- | :---- | :---- |
| **profiles** | `id` (UUID, FK to `auth.users`), `full_name`, `email`, `role` (`'admin'` or `'client'`) | Users can read their own profile; `admin` can read/update all. |
| **projects** | `id`, `client_id` (FK), `name`, `typology`, `current_phase`, `next_milestone_date`, `cloud_folder_url`, `internal_financials` (JSONB/Text), `contractor_rfis` (Text) | `admin`: full CRUD. `client`: `SELECT` only where `client_id = auth.uid()` (via a restricted SQL view that omits `internal_financials` and `contractor_rfis`). |
| **project\_phases** | `id`, `project_id`, `phase_number` (1–5), `phase_name`, `status`, `client_signed_off` (Boolean), `signed_off_at` (Timestamp) | `admin`: full CRUD. `client`: `SELECT` own project phases; `UPDATE` restricted strictly to `client_signed_off` and `signed_off_at`. |
| **deliverables** | `id`, `project_id`, `title`, `version_tag` (`WIP`, `For Client Review`, `Permit Set`, or `IFC`), `file_url`, `uploaded_at` | `admin`: full CRUD. `client`: `SELECT` only non-`WIP` records for their own project. |
| **meeting\_logs** | `id`, `project_id`, `meeting_date`, `summary`, `decisions`, `next_steps` | `admin`: full CRUD. `client`: `SELECT` own project logs. |
| **inquiries** | `id`, `prospect_name`, `email`, `typology`, `budget_range`, `location`, `timeline`, `utm_source`, `status` | Public `INSERT` (from `/contact` form); `SELECT`/`UPDATE` restricted strictly to `admin`. |

# **6\. Implementation & Task Breakdown Matrix**

## **Phase A: Development (AI-Accelerated Scaffolding)**

1. **Supabase Setup & Migrations:** Provision Supabase project, write SQL migrations for the 6 core tables, configure Row-Level Security (RLS) policies, and generate TypeScript types.  
2. **Auth & Middleware:** Implement Supabase Auth (Email/Password \+ Magic Link) with Next.js middleware protecting `/admin/*` (requires `role === 'admin'`) and `/portal/*` (requires authenticated session).  
3. **Admin Command Center (`/admin`):** Build the multi-project pipeline table, lead intake inbox, project creation modal (auto-seeding the 5 architectural phases), deliverables manager, and meeting log editor.  
4. **Client Portal (`/portal`):** Build the branded single-project dashboard displaying the 5-phase roadmap, interactive sign-off checkboxes, read-only drawing links, and meeting history.

## **Phase B: Testing & QA (SDET Perspective)**

1. **RLS & Permission Boundary Testing:** Authenticate as Client A and attempt direct API/PostgREST calls to read Client B's project, read `internal_financials`, or mutate `projects.current_phase`; verify PostgreSQL rejects all unauthorized requests.  
2. **End-to-End Workflow Verification:** Test the full lifecycle: `/contact` submission \-\> appears in `/admin` \-\> convert to active project \-\> invite client \-\> client logs into `/portal` and checks off Sign-Off 1: Approve Concept \-\> timestamp reflects live in `/admin`.  
3. **Post-Launch Coverage:** All auth, database, and UI bugs are covered under the contractual **60-day bug warranty**.

## **Phase C: Deployment & Technical Handoff**

1. **Environment & Ownership Transfer:** Configure Supabase environment variables in Vercel and transfer 100% ownership of the Supabase organization and GitHub repository to Kass upon final payment.  
2. **Documentation & Walkthrough:** Document the database schema, RLS policies, and local Supabase setup in `README.md` for future engineers, and record a short Loom walkthrough showing Kass how to manage projects and invite clients from `/admin`.

# **7\. Supabase Free Tier Constraints & Architectural Guardrails**

## **Free Tier Limits That Actually Bite First**

While the 500 MB PostgreSQL storage cap is unlikely to be reached with metadata-only records, the following five Free Tier constraints directly affect production operations and must be planned for upfront:

| Free Tier Constraint | Exact Limit | Real-World Impact on Kass's App | Practical Mitigation |
| :---- | :---- | :---- | :---- |
| **Inactivity Pausing** | Pauses after **7 days** of zero DB activity | If Kass takes a week off and no clients log in, Postgres shuts down. The next client visiting `/portal` hits a connection error until Kass manually clicks "Restore" in Supabase. | Add a lightweight scheduled ping (e.g., a GitHub Action or Vercel Cron running a `SELECT 1` query every 3–4 days) — or upgrade to Pro (\$25/mo) for guaranteed uptime. |
| **Built-in Auth Emails** | **2 emails/hour** (testing only, team addresses) | ADR 003 uses email/magic-link invites to onboard clients to `/portal`. Supabase's default SMTP will silently fail or rate-limit real client invites. | Connect a free custom SMTP provider (e.g., **Resend** gives 3,000 emails/month free) in Supabase Auth settings on Day 1\. |
| **File Storage & Egress** | **1 GB** storage / **5 GB** monthly egress (+ 5 GB cached) | Architectural PDFs, CAD sets, and 3D walkthroughs easily run 50–200 MB each. Hosting 10–15 drawing sets in Supabase Storage would exhaust both storage and bandwidth in days. | **Do not use Supabase Storage for drawings.** Stick to external cloud links (`cloud_folder_url`, `file_url`) so Supabase egress stays strictly to tiny JSON API payloads. |
| **Backups & Logs** | **No automatic backups**; **1-day** log retention | If a migration goes wrong or Kass accidentally deletes a project with meeting logs and sign-off timestamps, there is no built-in restore point. | Run a free weekly GitHub Action (`pg_dump` encrypted to a private repo or Drive) for basic disaster recovery, or upgrade to Pro (includes 7-day daily backups). |
| **Compute & Projects** | **Nano** (Shared CPU, 500 MB RAM) / **2 active projects** max | Plenty of horsepower for a boutique studio, though parallel Next.js Server Component queries can spike connections. | Route Next.js server queries through Supabase's **Supavisor connection pooler** (200 pooled clients) instead of direct connections. Because Kass owns her own Supabase org upon handoff, her 2 free slots cleanly cover **1 Production \+ 1 Staging** project. |

## **Architectural Guardrails to Bake Into the Build**

To keep Kass comfortably at **\$0 MXN/month** without unexpected downtime during the 60-day post-launch warranty window, the following four guardrails will be implemented as part of the build:

1. **Custom SMTP is mandatory:** Configure Resend (or Brevo) in Supabase Auth before testing `/portal` magic links so client onboarding never hits the 2-email/hour sandbox cap.  
2. **Keep Supabase strictly "metadata-only":** Enforce in the UI that `/admin` deliverables accept external URLs (Google Drive / Dropbox / BIMcloud) rather than raw file uploads.  
3. **Automate the two Free Tier gaps:** Drop two lightweight YAML workflows into the GitHub repository—one to ping a read-only endpoint every 3 days (preventing the 7-day inactivity pause) and one to run a weekly `pg_dump` backup.  
4. **Set a clear upgrade trigger for Kass:** Document in her `README.md` and handoff Loom walkthrough that she only needs to switch to **Supabase Pro (\$25 USD/month)** if she wants native daily backups, custom auth domains, or SLA-backed uptime as her studio grows.