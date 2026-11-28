# **ADR 005: Transactional Email & Notification Pipeline (Custom SMTP)**

* **Status:** Proposed  
* **Date:** November 2026  
* **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1\. Context & Problem Statement**

In **ADR 003**, we established a unified Next.js \+ Supabase architecture for Kass's `/admin` Command Center and /portal Client Portal, alongside a mandatory architectural guardrail: Supabase's built-in Auth email service is strictly limited to 2 emails/hour and is intended only for testing. Relying on the default mailer in production will silently fail or rate-limit real client invitations.

Beyond authentication, the platform requires reliable, branded transactional emails across three core workflows:

* **Client Portal Onboarding (`/portal`):** Delivering magic-link logins, account invitations, and password resets from Kass's own domain (e.g., `studio@<kass-domain>`) rather than a generic Supabase sender.  
* **Instant Lead Alerts (`/contact`):** Notifying Kass immediately when a prospect submits the structured inquiry form—including their project typology, budget range, timeline, and captured `utm_source` (e.g., `presentation_card` from ADR 004).  
* **Milestone Sign-Off Notifications:** Alerting Kass when an active client checks off an architectural phase approval gate (e.g., Sign-Off 1: Approve Concept) inside `/portal`.

All of this must operate at **\$0 MXN/month** with zero server maintenance and clean DNS/account handoff to Kass.

# **2\. Requirements**

## **Functional Requirements (FR)**

* **FR-01 (Supabase Auth Custom SMTP):** Route all Supabase Auth emails (magic links, client invitations, password resets) through a verified custom SMTP provider on Kass's domain.  
* **FR-02 (Lead Intake Notification):** Send an automated email to Kass's inbox whenever a new row is inserted into the `inquiries` table from `/contact`, containing the prospect's details, `utm_source` badge, and a direct link to `/admin`.  
* **FR-03 (Client Sign-Off Alert):** Trigger a lightweight notification email to Kass when a client updates `project_phases.client_signed_off` to `true` in `/portal`.  
* **FR-04 (Prospect Confirmation Receipt):** Send a clean, branded auto-reply to prospects who submit `/contact` confirming receipt of their inquiry.

## **Non-Functional Requirements (NFR)**

* **NFR-01 (Deliverability & Domain Trust):** Authenticate Kass's sending domain with **SPF, DKIM, and DMARC** DNS records so magic links and inquiry confirmations land in primary inboxes rather than spam folders.  
* **NFR-02 (\$0/Month Baseline Cost):** Operate comfortably within a perpetual free tier (a boutique studio sends \< 300 transactional emails/month).  
* **NFR-03 (Non-Blocking Execution):** Email delivery failures must never block or roll back core database writes (e.g., a `/contact` submission must still persist in Supabase `inquiries` even if the SMTP provider has a temporary outage).  
* **NFR-04 (Clean Handoff):** Transfer 100% ownership of the email provider account and DNS records to Kass upon project completion.

# **3\. Decision: Resend (Custom SMTP for Supabase Auth \+ REST API for App Notifications)**

We select **Resend** as the single transactional email provider for both **Supabase Auth (via SMTP)** and **Next.js Server Actions/API routes (via the `resend` Node SDK)**.

## **Architectural Rationale**

1. **Generous \$0/Month Free Tier:** Resend provides **3,000 emails/month (100 emails/day)** for free on 1 verified custom domain—more than 10x the volume a solo architecture studio requires.  
2. **Native Supabase & Next.js Integration:** Resend offers a first-class SMTP relay (`smtp.resend.com`) that drops directly into Supabase's Auth settings in under 5 minutes, while its TypeScript SDK pairs natively with Next.js Server Actions for `/contact` and `/portal` notifications.  
3. **Zero-Ops Branded Templates:** Supports React Email or clean HTML templates directly inside the Next.js repository, keeping email styling aligned with the magazine's minimalist typography without needing an external drag-and-drop email builder.  
4. **Clean Deliverability Diagnostics:** Built-in delivery logs, bounce tracking, and 1-click DNS verification make debugging deliverability during QA and the 60-day warranty window straightforward.

# **4\. Alternatives Considered & Client Maintenance Costs**

| Option | Architectural Model | Initial Monthly Cost | Scaling / Maintenance Cost | Verdict |
| :---- | :---- | :---- | :---- | :---- |
| **Resend** *(Selected)* | Developer-first SMTP relay \+ TypeScript REST API | **\$0 MXN/month** *(Free Tier: 3,000 emails/mo, 100/day, 1 custom domain)* | **\$20 USD/month** (\~\$400 MXN) only if volume exceeds 3,000 emails/month or needs multiple domains. | **Accepted:** Best Next.js/Supabase DX, clean DNS setup, and ample free-tier headroom. |
| **Brevo (formerly Sendinblue)** | Marketing \+ Transactional SMTP SaaS | **\$0 MXN/month** *(300 emails/day, \~9,000/mo)* | **\$9–\$15+ USD/month** for higher tiers or removing Brevo branding on marketing campaigns. | **Backup Option:** Viable free fallback if Resend ever changes its free-tier limits. |
| **Supabase Built-In SMTP** | Default Auth mailer | **\$0 MXN/month** | Hard-capped at **2 emails/hour**; intended for testing only. | **Rejected:** Breaks real `/portal` client onboarding in production. |
| **AWS SES / SendGrid** | Enterprise cloud email infrastructure | **\~\$0.10 / 1,000 emails** (SES) or **\$19.95+/mo** (SendGrid) | Requires AWS account/sandbox exit approval (SES) or paid plans (SendGrid removed permanent free tier). | **Rejected:** Unnecessary cloud ops overhead or paid monthly fees for a boutique studio. |

# **5\. Email Architecture, DNS Authentication & Trigger Map**

## **Sending Domain & DNS Records**

Configure a dedicated subdomain or root sender (e.g., `studio@<kass-domain>` or noreply@mail.\<kass-domain\>) on Kass's DNS registrar:

* **SPF (TXT):** Authorizes Resend's servers to send on behalf of Kass's domain.  
* **DKIM (TXT / CNAME):** Cryptographically signs outgoing emails to prevent spoofing.  
* **DMARC (TXT):** `v=DMARC1; p=none;` (monitoring mode initially, upgradeable to `p=quarantine` after launch).

## **Transactional Trigger Matrix**

| Event / Trigger | Origin | Recipient | Mechanism | Failure Behavior |
| :---- | :---- | :---- | :---- | :---- |
| **Client Invite / Magic Link** | `/admin invite or /portal login` | Client | Supabase Auth \-\> Resend SMTP | User sees friendly retry message in UI. |
| **New Inquiry Alert** | `/contact form submission` | Kass (admin) | Next.js Server Action \-\> Resend SDK | DB insert into `inquiries` succeeds first; email error logged silently without blocking the user. |
| **Inquiry Confirmation** | `/contact form submission` | Prospect | Next.js Server Action \-\> Resend SDK | Non-blocking; confirmation screen still displays in browser. |
| **Phase Sign-Off Alert** | Client checks off phase in /portal | Kass (admin) | Next.js Server Action \-\> Resend SDK | Sign-off timestamp persists in `project_phases` regardless of email status. |

# **6\. Implementation & Task Breakdown Matrix**

## **Phase A: Development**

1. **Resend Account & Domain Verification:** Provision Resend account, add Kass's custom domain, and configure SPF, DKIM, and DMARC records on her DNS registrar.  
2. **Supabase Custom SMTP Wiring:** Configure `smtp.resend.com` (Port `465` SSL), API key, and branded sender address inside Supabase Auth settings, and customize the default Supabase Magic Link / Invite HTML templates in Spanish.  
3. **App Notification Service (`lib/email.ts`):** Create a lightweight Resend wrapper with clean HTML templates for New Inquiry Alert (displaying `utm_source`), Prospect Auto-Reply, and Client Phase Sign-Off.  
4. **Spam & Abuse Guardrail:** Add a honeypot field and lightweight server-side rate limiting on `/contact` so bots cannot drain the 100-email/day Resend free-tier quota.

## **Phase B: Testing & QA (SDET Perspective)**

1. **Deliverability & Auth Check:** Send test magic links and `/contact` alerts to both **Gmail** and **Outlook/iCloud** inboxes; inspect raw email headers to confirm `SPF: PASS`, `DKIM: PASS`, and `DMARC: PASS` with zero spam-folder routing.  
2. **Rate-Limit & Sandbox Bypass Test:** Trigger 4 consecutive client invites/magic links within 10 minutes to verify Supabase's 2-email/hour default cap is completely bypassed.  
3. **Non-Blocking Resilience Test:** Temporarily pass an invalid `RESEND_API_KEY` in staging and submit `/contact`; verify the inquiry row still writes cleanly to Supabase and the user still receives a success state.

## **Phase C: Deployment & Technical Handoff**

1. **Production Secrets:** Set `RESEND_API_KEY` and `STUDIO_NOTIFICATION_EMAIL` in Vercel production environment variables.  
2. **Ownership Transfer & Documentation:** Transfer Resend account ownership to Kass, document all DNS records and environment variables in `README.md`, and note the 3,000-email/month free-tier ceiling in her handoff guide.

