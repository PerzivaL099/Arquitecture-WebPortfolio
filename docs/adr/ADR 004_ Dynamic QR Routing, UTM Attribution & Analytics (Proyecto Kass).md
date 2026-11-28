# **ADR 004: Dynamic QR Routing, UTM Attribution & Analytics**

* **Status:** Proposed  
* **Date:** November 2026  
* **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1\. Context & Problem Statement**

Kass's physical presentation cards will feature a printed QR code that bridges in-person networking directly into her digital magazine portfolio. Because printed cards cannot be updated once distributed, hardcoding a specific project or magazine issue URL into the QR code creates permanent link rot whenever Kass releases a new volume or restructures her site.

Key architectural and operational drivers include:

* **Zero Reprinting Overhead:** Kass must be able to repoint her printed presentation cards to a newly published magazine volume, flagship project spread, or competition showcase at any time without reprinting cards or requiring a code deployment.  
* **Instant Mobile Experience:** Prospects scanning the card during in-person meetings are typically on 4G/5G mobile networks. The redirect must execute at the server edge with zero client-side hydration flicker, landing directly on the mobile-adapted vertical editorial layout.  
* **Lead Attribution:** Kass needs visibility into how many visitors and `/contact` inquiries originate from her printed cards, feeding source data cleanly into the `inquiries.utm_source` column established in ADR 003\.  
* **Free Tier Protection (\$0 MXN/month):** Both the dynamic redirect mechanism and traffic analytics must operate at **\$0 MXN/month** and must **not** log raw pageviews or bot hits into the 500 MB Supabase PostgreSQL database.

# **2\. Requirements**

## **Functional Requirements (FR)**

* **FR-01 (Managed Redirect Endpoint):** Expose a clean, short server-side route (`/qr`) on Kass's custom domain to encode into the physical QR graphic.  
* **FR-02 (Autonomous Destination Control):** Allow Kass to update the `/qr` destination target (e.g., selecting the latest Magazine Issue or entering a custom internal route) from her existing Sanity Studio (`/studio`) without touching code.  
* **FR-03 (Automatic UTM Injection):** Automatically append standardized tracking parameters (`?utm_source=presentation_card&utm_medium=print`) to the destination URL during redirection, while preserving optional campaign overrides (e.g., `/qr?c=expo2026` for event flyers).  
* **FR-04 (Session-to-Inquiry Persistence):** Persist incoming UTM parameters across the visitor's browsing session so that if a prospect reads multiple spreads before navigating to `/contact`, the `utm_source` is still captured in the Supabase `inquiries` table.  
* **FR-05 (Print-Ready Vector Asset):** Deliver a high-resolution vector QR code (SVG/EPS) pointing strictly to `https://<kass-domain>/qr` ready for her print shop.

## **Non-Functional Requirements (NFR)**

* **NFR-01 (No Permanent Browser Caching):** Use HTTP **307 Temporary Redirect** with `Cache-Control: no-store` (or short edge revalidation) rather than `301 Permanent Redirect`, preventing smartphones from permanently caching an outdated issue URL.  
* **NFR-02 (Zero Database Bloat):** Keep raw clickstream and pageview analytics completely decoupled from Supabase PostgreSQL to protect the 500 MB storage cap and 5 GB egress limit.  
* **NFR-03 (Resilient Fallback):** If the CMS configuration fetch fails or times out, `/qr` must gracefully fall back to `/` (Home) so the physical card never returns a `500` or `404` error.  
* **NFR-04 (\$0/Month Baseline Cost):** Operate entirely within Vercel's and Sanity's free tiers with zero paid QR SaaS subscriptions.

# **3\. Decision: Next.js Edge Route (`/qr`) \+ Sanity Singleton Config \+ Vercel Web Analytics**

We will implement dynamic QR routing natively inside the existing **Next.js App Router** repository (`app/qr/route.ts`), backed by a **`siteSettings` singleton in Sanity.io** for destination management and Vercel Web Analytics (with optional Google Analytics 4\) for traffic attribution.

## **Architectural Rationale**

1. **Zero-Latency Edge Redirect (`app/qr/route.ts`):** Executing the redirect in a Next.js Route Handler on Vercel's Edge Network eliminates client-side loading spinners and ensures fast Time-to-First-Byte (TTFB) on mobile networks.  
2. **Sanity Singleton Over Supabase Config:** Storing the active QR target inside Sanity's `siteSettings` document (as a typed reference to a `magazineIssue` document plus an optional custom path override) keeps content publishing and card routing in one place (`/studio`). It also prevents typos and ensures the public `/qr` route never depends on Supabase's Free Tier connection pool or 7-day inactivity window.  
3. **Clean, Low-Density QR Matrix:** Encoding the short URL (`https://kass-studio.com/qr`) rather than a long URL with embedded UTM strings produces a simpler QR pattern with fewer modules—making it faster to scan when printed small on a physical business card.  
4. **Session UTM Capture for CRM Attribution:** A lightweight client component reads `utm_source` and `utm_medium` on landing and stores them in `sessionStorage`. When the prospect submits `/contact`, the form silently attaches that `utm_source` to the `inquiries` row in Supabase, directly tying physical card handoffs to qualified leads in `/admin`.  
5. **Cookieless, Zero-Bloat Analytics:** Vercel Web Analytics runs natively on the Hobby tier (up to 50,000 events/month) with zero cookies and zero impact on Supabase storage. If Kass later wants granular UTM campaign funnels, GA4 can be toggled on via a single environment variable (`NEXT_PUBLIC_GA_ID`).

# **4\. Alternatives Considered & Client Maintenance Costs**

| Option | Architectural Model | Initial Monthly Cost | Scaling / Maintenance Cost | Verdict |
| :---- | :---- | :---- | :---- | :---- |
| **Next.js `/qr` Edge Route \+ Sanity \+ Vercel Analytics** *(Selected)* | Native server redirect \+ CMS singleton \+ cookieless web analytics | **\$0 MXN/month (Included in Vercel Hobby \+ Sanity Free)** | **\$0 MXN/month** for typical boutique studio traffic; optional free GA4 for deep UTM reporting. | **Accepted:** Full domain branding, zero recurring fees, resilient fallback, and direct `/contact` UTM attribution. |
| **Paid Dynamic QR SaaS** *(Bitly, QR Tiger, Uniqode)* | Third-party redirect & QR management platform | **\$0 (heavily restricted/expiring trials) or \$10–\$35 USD/month** | Permanent recurring USD subscription; if canceled, **all printed cards immediately break**. | **Rejected:** Violates the \$0/month baseline and introduces catastrophic vendor lock-in for physical print assets. |
| **Hardcoded Static QR URL** | Print `/issue-01` directly on the business card | **\$0 MXN/month** | Free, but requires reprinting physical cards to highlight a new volume. | **Rejected:** Defeats the dynamic portfolio requirement. |
| **Custom Click-Tracking Table in Supabase** | Log every `/qr` hit directly into a Postgres `qr_scans` table | **\$0 MXN/month** | Unbounded bot/crawler traffic risks bloating the 500 MB DB cap and egress limits. | **Rejected:** Unnecessary risk to the Supabase Free Tier; dedicated analytics tools handle bot filtering cleanly. |

# **5\. Routing Flow, Configuration Schema & Print Specifications**

## **Redirect & Attribution Flow**

1. **Physical Scan:** Prospect scans the vector QR code encoding `https://<kass-domain>/qr`.  
2. **Edge Lookup:** `app/qr/route.ts` fetches the `qrRedirectTarget` field from Sanity's `siteSettings` singleton (cached at the edge with on-demand revalidation via Sanity webhook or 60-second `revalidate` TTL).  
3. **HTTP 307 Redirect:** Server responds with `307 Temporary Redirect` to `https://<kass-domain>/<target-slug>?utm_source=presentation_card&utm_medium=print` (falling back to `/?utm_source=presentation_card&utm_medium=print` if unset).  
4. **Session Capture:** Landing page records UTM values in `sessionStorage` and fires a pageview event to Vercel Analytics.  
5. **Lead Attribution:** If the visitor later submits `/contact`, the stored `utm_source` populates `inquiries.utm_source` in Supabase and displays as a badge in Kass's `/admin` lead inbox.

## **Sanity `siteSettings` Singleton Fields**

| Field Name | Type | Purpose & Validation |
| :---- | :---- | :---- |
| **qrTargetIssue** | Reference (`magazineIssue`) | Primary dropdown allowing Kass to select any published Magazine Issue as the active QR destination. |
| **qrCustomPathOverride** | String (Optional) | Optional relative path (must start with `/`, e.g., `/projects/casa-nogal` or `/contact`) that overrides `qrTargetIssue` for special events or competitions. |
| **qrDefaultUtmCampaign** | String (Default: `business_card`) | Allows Kass to tag seasonal print runs without altering code. |

## **Physical Print Asset Specifications (Handoff Deliverable)**

* **Encoded String:** `https://<kass-domain>/qr` (no trailing slash, no query string, keeping QR version/density minimal).  
* **Formats:** Vector **SVG** and **PDF/EPS** for crisp scaling at any print size.  
* **Error Correction:** Level **Q (25%)** or **M (15%)**, ensuring reliable scans even with matte finishes, foil embossing, or minor card wear.  
* **Minimum Print Dimensions:** At least **20 mm x 20 mm** with a clean 4-module quiet zone around all four edges.

# **6\. Implementation & Task Breakdown Matrix**

## **Phase A: Development**

1. **Sanity Singleton Schema:** Add `siteSettings` to Sanity Studio (`/studio`) with `qrTargetIssue` reference and validated `qrCustomPathOverride` field.  
2. **Edge Redirect Handler (`app/qr/route.ts`):** Implement the `307 Temporary Redirect` route with Sanity fetch, UTM injection, optional `?c=` campaign passthrough, `Cache-Control: no-store`, and safe `/` fallback.  
3. **UTM Persistence & Contact Wiring:** Add a tiny client-side UTM listener in the root layout that saves `utm_source` to `sessionStorage` and hydrates the hidden field in the `/contact` form.  
4. **Analytics Setup:** Enable `@vercel/analytics` in `app/layout.tsx` (and wire optional `NEXT_PUBLIC_GA_ID` support).  
5. **Vector QR Generation:** Generate and verify the final print-ready SVG/EPS QR assets once Kass's production domain is locked.

## **Phase B: Testing & QA (SDET Perspective)**

1. **HTTP Header & Caching Verification:** Run `curl -I https://<domain>/qr` to confirm status `307 Temporary Redirect` (never `301`), correct `Location` header with UTM parameters, and `Cache-Control` headers preventing stale browser caching.  
2. **Dynamic Repointing Test:** Change `qrTargetIssue` in Sanity Studio, wait for revalidation, and rescan the exact same printed mockup on both **iOS Camera** and **Android Camera** to verify immediate redirection to the new target.  
3. **Fallback Resilience Test:** Simulate an empty/invalid `siteSettings` response and confirm `/qr` cleanly redirects to `/` without throwing a `500` error.  
4. **End-to-End Attribution Test:** Scan `/qr` \-\> browse 2 spreads \-\> submit `/contact` \-\> verify `utm_source = 'presentation_card'` appears on the new row in Supabase's `inquiries` table and renders in `/admin`.

## **Phase C: Deployment & Technical Handoff**

1. **Production Verification:** Lock the custom domain DNS on Vercel and perform final live scan verification before Kass sends the card artwork to her print shop.  
2. **Deliverables & Documentation:** Hand over the vector QR files (SVG/EPS), document the `/qr` redirect logic and Sanity singleton in `README.md`, and include a 60-second segment in the handoff Loom showing Kass how to repoint her business cards from `/studio`.

