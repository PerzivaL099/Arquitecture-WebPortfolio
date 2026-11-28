# ADR 002: Headless CMS Engine, Project Publishing & Maintenance Cost Model

- **Status:** Accepted (2026-11-28)
- **Date:** October 2026 (Translated & Accepted: November 2026)
- **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)
- **Project:** Kass Architecture Studio & Magazine Portfolio

---

## 1. Context & Problem Statement

Kass requires complete autonomy to publish new architectural commissions as dual-page editorial magazine spreads without relying on engineering support for routine portfolio updates.

Key technical and operational challenges include:

- **Asymmetrical Data Structure:** Each project requires strictly paired content blocks: the **Verso (left) page** (3D concept renders, raw on-site construction WIP photography, 2D vector architectural drawings, technical metadata matrix) and the **Recto (right) page** (full-bleed finished architectural photography, macro detail vignettes, materiality swatch schedule, and a 150–250 word editorial narrative).
- **Asset Weight & Layout Integrity:** Uploading high-resolution architectural photography and vector blueprints (SVG/WebP) without degrading mobile Core Web Vitals or breaking the editorial spread grid.
- **Fixed Budget & Operating Cost Ceiling:** Built under a fixed **$7,000 MXN** development budget with a **$0 MXN/month** baseline operating cost, while transparently documenting scaling costs and paid alternatives if the studio outgrows free-tier limits.

---

## 2. Requirements

### Functional Requirements (FR)

- **FR-01 (Mandatory Dual-Page Spread Schema):** Enforce schema validation so a project cannot be published without paired Verso (process/technical) and Recto (realization/narrative) assets. *(Global ID: `FR-009`)*
- **FR-02 (Editorial Preview):** Enable Kass to preview spread pairing on desktop and vertical unroll order on mobile before publishing. *(Global ID: `FR-010`)*
- **FR-03 (Vector Blueprints & Rich Narrative):** Support 2D vector blueprint uploads (SVG/high-DPI WebP) alongside rich-text/Markdown editorial narratives and hotspot-enabled raster imagery. *(Global ID: `FR-006`, `FR-009`)*
- **FR-04 (Embedded Studio & QR Config):** Embed Sanity Studio at `/studio` inside the Next.js deployment and expose a `siteSettings` singleton for dynamic `/qr` targeting (`ADR-004`). *(Global ID: `FR-008`, `FR-011`)*

### Non-Functional Requirements (NFR)

- **NFR-01 (Zero Server Maintenance):** Fully managed SaaS platform where database infrastructure, security patches, and CDN scaling are handled by the provider. *(Global ID: `NFR-003`)*
- **NFR-02 ($0 MXN/Month Baseline Cost):** Free tier must comfortably cover initial traffic, API requests, and asset volume for a boutique architectural studio without recurring subscriptions. *(Global ID: `NFR-003`)*
- **NFR-03 (Headless API Integration):** Native TypeScript/GROQ integration with the Next.js App Router frontend (`ADR-001`) for SSG/ISR rendering and edge image optimization (`next/image` + Sanity CDN). *(Global ID: `NFR-002`)*

---

## 3. Decision: Sanity.io (Headless Content Lake & Embedded `/studio`)

We select **Sanity.io (Sanity Studio v3 + Content Lake)** as the decoupled Headless CMS.

### Architectural Rationale

1. **Managed Sanity Content Lake ($0/Month Free Tier):** Cloud document database with a permanent free tier (generous API/CDN quotas and 10 GB assets), eliminating fixed monthly CMS fees for Kass.
2. **Embedded Studio (`/studio`):** Sanity Studio v3 mounts directly inside the Next.js App Router repository (`src/app/studio/[[...tool]]/page.tsx`) and deploys on the same Vercel URL, maintaining one codebase and unified deployment pipeline.
3. **Typed Schemas & Strict Validation:** TypeScript document schemas enforce required Verso/Recto fields, focal-point hotspots (`hotspot: true`), and file-size guardrails at publish time, preventing broken editorial layouts.
4. **On-the-Fly Media CDN:** Sanity's built-in image pipeline handles WebP/AVIF transcoding, hotspot cropping, and LQIP blur placeholders cleanly with `next/image` and `@sanity/image-url` without extra server compute.

---

## 4. Alternatives Considered & Maintenance Costs

| Platform | Architecture | Initial Monthly Cost | Scaling / Maintenance Cost | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| **Sanity.io** *(Selected)* | Headless CMS SaaS + Embedded Studio | **$0 MXN/month** *(Free Tier: 10 GB assets, generous API/CDN)* | **~$15 USD/month** only if public portfolio exceeds free-tier bandwidth or seat/asset quotas. | **Accepted:** Meets `$0` baseline, embeds in Next.js, enforces typed Verso/Recto validation. |
| **Webflow CMS** | No-Code Platform | ~$29 USD/month | ~$348 USD/year recurring USD cost. | **Rejected:** Annual subscription consumes nearly the entire development budget; vendor lock-in. |
| **Framer CMS** | Visual Designer + CMS | ~$20 USD/month | Permanent recurring USD billing. | **Rejected:** Violates the `$0 MXN/month` operating baseline. |
| **Strapi** | Self-Hosted Open Source | $0 (License) | $7–$12 USD/month VPS + ongoing OS/DB patching. | **Rejected:** Violates Zero-Ops Solo Maintainability (`ADR-000`). |

---

## 5. Technical Contract & Guardrails

### `projectSpread` Document Schema Summary
- `title` (`string`, required), `slug` (`slug`, unique, required), `typology` (`Residential | Commercial | Renovation | Interior | Unbuilt`, required), `year` (`number`), `location` (`string`), `areaSqm` (`number`), `collaborators` (`string[]`).
- **Verso (Process & Technicals):** `conceptRenders` (`image[]`, `hotspot: true`), `constructionWip` (`image[]`, `hotspot: true`), `blueprints` (`file/image[]`, `.svg`/`.webp`/`.png`, soft warning `> 2 MB`, hard cap `5 MB`).
- **Recto (Realization & Narrative):** `heroPhoto` (`image`, `hotspot: true`, required), `detailVignettes` (`image[]`, `hotspot: true`), `editorialNarrative` (`text`, 150–250 words), `materialSwatches` (`array` of swatch image + material label).

### `siteSettings` Singleton Schema Summary (`ADR-004`)
- `qrTargetIssue`: Reference to published `projectSpread` / magazine issue.
- `qrCustomPathOverride`: Optional relative string validated to start with `/` (rejects external URLs).
- `qrDefaultUtmCampaign`: String defaulting to `business_card`.

### Operational Guardrails
- Lock `next.config.ts` `images.remotePatterns` strictly to `cdn.sanity.io` (`ADR-006`).
- Public portfolio media only — never store private client CAD/BIM packages in Sanity (`ADR-006`).

---

## 6. Phased Task Matrix

### Phase A: Development
1. Configure Sanity Studio v3 embedded at `/studio` with CORS and Vercel preview URLs.
2. Author typed `projectSpread` (Verso/Recto) and `siteSettings` singleton schemas with strict validation rules.
3. Implement GROQ queries and `@sanity/image-url` helper (`lib/sanityImage.ts`) wired into Next.js Server Components.

### Phase B: Testing & Quality Assurance (SDET Perspective)
1. **Schema Validation Tests:** Verify incomplete spreads (missing Recto hero or Verso assets) and invalid QR override paths are rejected.
2. **Integration & Performance Tests:** Confirm WebP/AVIF delivery and `LCP <= 2.0s` / `CLS < 0.05` on throttled 4G (`ADR-007`).
3. **User Autonomy UAT:** Verify Kass can publish a complete spread and repoint `/qr` during Round 1/Round 2 review without developer help.
4. **Post-Launch Coverage:** Covered under the contractual **60-day bug warranty**.

### Phase C: Deployment, Ownership Transfer & Handoff
1. Transfer 100% ownership of the Sanity.io project/organization to Kass upon final payment.
2. Document Sanity schemas, GROQ queries, and environment variables in `README.md` for future engineers.
3. Record a short Loom walkthrough showing Kass how to publish spreads, set focal-point hotspots, and repoint `/qr`.
