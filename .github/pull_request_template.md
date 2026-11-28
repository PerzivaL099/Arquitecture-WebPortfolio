# Summary
[Provide a clear, concise summary of what changed and why.]

## Related Issue
Closes #[Issue Number]

## Type of Change
- [ ] Bug fix (`fix`)
- [ ] New feature (`feat`)
- [ ] Breaking change (`!` / `BREAKING CHANGE:`)
- [ ] Refactor (`refactor`)
- [ ] Documentation / ADR update (`docs`)
- [ ] Chore / CI / Ops (`chore` / `ci`)

## Project Kass Hard Guardrails Check (`GEMINI.md` & ADRs)
- [ ] **Guardrail 1 (Metadata-Only Supabase):** No PDFs, CAD/BIM sets, or images uploaded to Supabase Storage or Postgres.
- [ ] **Guardrail 2 (Custom SMTP):** Auth/notifications respect Resend SMTP setup (`ADR 005`).
- [ ] **Guardrail 3 (`/qr` Redirects):** `/qr` uses HTTP `307` + `Cache-Control: no-store` (never `301`).
- [ ] **Guardrail 4 (Non-Blocking Email):** Email failures never roll back or block `/contact` or `/portal` DB writes.
- [ ] **ADR 000 ($0 MXN/mo Baseline):** No new paid recurring SaaS dependencies introduced without an ADR.

## How Has This Been Tested?
- [ ] Typecheck (`npx tsc --noEmit`) & Lint (`npm run lint`)
- [ ] Production Build (`npm run build`)
- [ ] Unit / Integration Tests
- [ ] Playwright E2E / RLS Suite (`ADR 007`)

## Screenshots / Recordings (if UI changed)
[Attach desktop `1440px`, tablet `768px`, and mobile `375px` verification if applicable.]

## Pre-Merge Checklist
- [ ] Reviewed against `knowledge/checklists/pre-merge-checklist.md`.
- [ ] No hardcoded secrets, leftover debug logs, or dead code.
- [ ] Documentation / ADRs updated if behavior or architecture changed.
