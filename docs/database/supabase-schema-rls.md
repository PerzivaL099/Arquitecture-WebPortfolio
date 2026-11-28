# Project Kass — Supabase PostgreSQL Schema, RLS Policies & Sanity Contract

- **Project:** Kass Architecture Studio — Digital Magazine Portfolio & Unified Studio Portal
- **SDLC Skill:** `03-software-architecture`
- **Aligned With:** [`ADR-002`](../adr/ADR-002-headless-cms.md), [`ADR-003`](../adr/ADR-003-admin-client-portal.md), [`ADR-004`](../adr/ADR-004-qr-routing-analytics.md), [`ADR-006`](../adr/ADR-006-media-asset-storage.md), [`ADR-007`](../adr/ADR-007-qa-ci-ops.md)
- **Date:** 2026-11-28
- **Guardrail:** **Metadata-Only Supabase** — zero binary file uploads, zero `bytea` asset columns, and zero `supabase.storage.from(...)` buckets.

---

## 1. Entity-Relationship Diagram (Supabase PostgreSQL)

```mermaid
erDiagram
  AUTH_USERS ||--|| PROFILES : "1:1 (id = auth.users.id)"
  PROFILES ||--o{ PROJECTS : "client_id owns 0..N"
  PROJECTS ||--|{ PROJECT_PHASES : "auto-seeds 5 phases"
  PROJECTS ||--o{ DELIVERABLES : "has external https:// links"
  PROJECTS ||--o{ MEETING_LOGS : "has chronological logs"
  INQUIRIES }o--o| PROJECTS : "converted_project_id (optional)"

  PROFILES {
    uuid id PK
    text full_name
    text email
    text role "admin | client"
    timestamptz created_at
  }

  PROJECTS {
    uuid id PK
    uuid client_id FK
    text name
    text typology
    text current_phase
    date next_milestone_date
    text cloud_folder_url "https:// only"
    jsonb internal_financials "ADMIN ONLY"
    text contractor_rfis "ADMIN ONLY"
    timestamptz created_at
  }

  PROJECT_PHASES {
    uuid id PK
    uuid project_id FK
    smallint phase_number "1..5"
    text phase_name
    text status "pending | in_progress | awaiting_signoff | approved"
    boolean client_signed_off
    timestamptz signed_off_at
  }

  DELIVERABLES {
    uuid id PK
    uuid project_id FK
    text title
    text version_tag "WIP | For Client Review | Permit Set | IFC"
    text file_url "https:// only"
    timestamptz uploaded_at
  }

  MEETING_LOGS {
    uuid id PK
    uuid project_id FK
    date meeting_date
    text summary
    text decisions
    text next_steps
    timestamptz created_at
  }

  INQUIRIES {
    uuid id PK
    text prospect_name
    text email
    text typology
    text budget_range
    text location
    text timeline
    text utm_source
    text status "new | contacted | converted | archived"
    uuid converted_project_id FK
    timestamptz created_at
  }
```

---

## 2. Canonical PostgreSQL DDL Blueprint

> Intended as the reference blueprint for the initial Supabase SQL migration in Milestone M4 (`supabase/migrations/0001_initial_schema.sql`).

```sql
-- =============================================================================
-- 1. Core Tables (Metadata-Only: Strictly https:// URLs, No Binary Columns)
-- =============================================================================

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  role text not null default 'client' check (role in ('admin', 'client')),
  created_at timestamptz not null default now()
);

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.profiles(id) on delete restrict,
  name text not null,
  typology text not null check (typology in ('Residential', 'Commercial', 'Renovation', 'Interior', 'Unbuilt')),
  current_phase text not null default 'Schematic Design',
  next_milestone_date date,
  cloud_folder_url text check (cloud_folder_url is null or cloud_folder_url ~* '^https://'),
  internal_financials jsonb not null default '{}'::jsonb,
  contractor_rfis text not null default '',
  created_at timestamptz not null default now()
);

create table public.project_phases (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  phase_number smallint not null check (phase_number between 1 and 5),
  phase_name text not null,
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'awaiting_signoff', 'approved')),
  client_signed_off boolean not null default false,
  signed_off_at timestamptz,
  unique (project_id, phase_number)
);

create table public.deliverables (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  version_tag text not null check (version_tag in ('WIP', 'For Client Review', 'Permit Set', 'IFC')),
  file_url text not null check (file_url ~* '^https://'),
  uploaded_at timestamptz not null default now()
);

create table public.meeting_logs (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  meeting_date date not null,
  summary text not null,
  decisions text not null default '',
  next_steps text not null default '',
  created_at timestamptz not null default now()
);

create table public.inquiries (
  id uuid primary key default gen_random_uuid(),
  prospect_name text not null,
  email text not null,
  typology text not null,
  budget_range text not null,
  location text not null,
  timeline text not null,
  utm_source text,
  status text not null default 'new' check (status in ('new', 'contacted', 'converted', 'archived')),
  converted_project_id uuid references public.projects(id) on delete set null,
  created_at timestamptz not null default now()
);

-- Indexes for common RLS and dashboard query paths
create index idx_projects_client_id on public.projects(client_id);
create index idx_project_phases_project_id on public.project_phases(project_id);
create index idx_deliverables_project_id on public.deliverables(project_id);
create index idx_meeting_logs_project_id on public.meeting_logs(project_id);
create index idx_inquiries_status_created on public.inquiries(status, created_at desc);
```

---

## 3. Restricted Client View, Auto-Seed Trigger & Column-Level Sign-Off Guard

```sql
-- =============================================================================
-- 2. Helper Function: Check Admin Role
-- =============================================================================
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- =============================================================================
-- 3. Restricted Client Projects View (Omits internal_financials & contractor_rfis)
-- =============================================================================
create or replace view public.client_projects
with (security_invoker = true) as
select
  id,
  client_id,
  name,
  typology,
  current_phase,
  next_milestone_date,
  cloud_folder_url,
  created_at
from public.projects;

-- Revoke direct SELECT on sensitive columns from authenticated role;
-- clients query public.client_projects while admin policies read full table.
revoke select (internal_financials, contractor_rfis) on public.projects from authenticated;

-- =============================================================================
-- 4. Auto-Seed 5 Standard Architectural Phases on New Project Creation (FR-019)
-- =============================================================================
create or replace function public.seed_default_project_phases()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.project_phases (project_id, phase_number, phase_name, status)
  values
    (new.id, 1, 'Schematic Design — Sign-Off 1: Approve Concept', 'in_progress'),
    (new.id, 2, 'Design Development — Sign-Off 2: Approve Finishes', 'pending'),
    (new.id, 3, 'Construction Documents — Sign-Off 3: Approve Permit Set', 'pending'),
    (new.id, 4, 'Permitting Review — Sign-Off 4: City Clearance', 'pending'),
    (new.id, 5, 'Construction Administration — Final Handover: Closeout & Photos', 'pending');
  return new;
end;
$$;

create trigger trg_seed_project_phases
after insert on public.projects
for each row execute function public.seed_default_project_phases();

-- =============================================================================
-- 5. Column-Level Immutability Guard on project_phases for Clients (FR-022)
-- =============================================================================
create or replace function public.enforce_client_signoff_only()
returns trigger
language plpgsql
as $$
begin
  if not public.is_admin() then
    if new.id is distinct from old.id
       or new.project_id is distinct from old.project_id
       or new.phase_number is distinct from old.phase_number
       or new.phase_name is distinct from old.phase_name
       or new.status is distinct from old.status then
      raise exception 'Clients may only update client_signed_off and signed_off_at.';
    end if;

    if new.client_signed_off = true and old.client_signed_off = false then
      new.signed_off_at := now();
    elsif new.client_signed_off = false then
      new.signed_off_at := null;
    end if;
  end if;
  return new;
end;
$$;

create trigger trg_enforce_client_signoff_only
before update on public.project_phases
for each row execute function public.enforce_client_signoff_only();
```

---

## 4. Row-Level Security (RLS) Policy Matrix

All 6 tables run with `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` (zero unrestricted tables).

| Table / View | `anon` (Public) | `client` (`auth.uid()`) | `admin` (`is_admin()`) |
| :--- | :--- | :--- | :--- |
| **`profiles`** | Deny all | `SELECT` own row (`id = auth.uid()`) | Full `SELECT` / `INSERT` / `UPDATE` |
| **`projects`** | Deny all | `SELECT` own rows (`client_id = auth.uid()`) with `internal_financials` & `contractor_rfis` column-revoked (query via `client_projects` view) | Full CRUD |
| **`project_phases`** | Deny all | `SELECT` own project phases; `UPDATE` own project phases restricted by `trg_enforce_client_signoff_only` to `client_signed_off` & `signed_off_at` | Full CRUD |
| **`deliverables`** | Deny all | `SELECT` own project rows **only where `version_tag <> 'WIP'`** | Full CRUD |
| **`meeting_logs`** | Deny all | `SELECT` own project rows | Full CRUD |
| **`inquiries`** | `INSERT` allowed (from `/contact` intake) | Deny `SELECT` / `UPDATE` / `DELETE` | Full `SELECT` / `UPDATE` / `DELETE` |

> **SDET Security Gate (`ADR-007`):** `tests/e2e/portal-rls-security.spec.ts` authenticates directly as `Client A` and verifies that PostgREST queries for `Client B`'s project, `internal_financials`, `contractor_rfis`, `WIP` deliverables, or `PATCH project_phases.status` are all rejected or return zero rows.

---

## 5. Sanity.io v3 Content Lake Schema Contract (`ADR-002` & `ADR-004`)

| Document Type | Kind | Key Fields & Validation Rules |
| :--- | :--- | :--- |
| **`projectSpread`** | Collection | `title` (req), `slug` (unique, req), `typology` (`Residential \| Commercial \| Renovation \| Interior \| Unbuilt`, req), `year`, `location`, `areaSqm`, `collaborators[]`; **Verso:** `conceptRenders[]` (`hotspot: true`), `constructionWip[]` (`hotspot: true`), `blueprints[]` (`.svg`/`.webp`/`.png`, soft warn `> 2 MB`, hard cap `5 MB`); **Recto:** `heroPhoto` (`hotspot: true`, req), `detailVignettes[]` (`hotspot: true`), `editorialNarrative` (150–250 words), `materialSwatches[]`. |
| **`siteSettings`** | Singleton | `qrTargetIssue` (reference to `projectSpread`), `qrCustomPathOverride` (optional string validated with regex `^/`), `qrDefaultUtmCampaign` (default `business_card`). |
