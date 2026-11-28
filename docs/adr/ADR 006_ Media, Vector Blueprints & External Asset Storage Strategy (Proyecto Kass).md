# **ADR 006: Media, Vector Blueprints & External Asset Storage Strategy**

* **Status:** Proposed  
* **Date:** November 2026  
* **Author / Decider:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1\. Context & Problem Statement**

An architecture portfolio and client management portal handles three fundamentally different asset classes—ranging from 200 KB editorial detail shots to 200 MB multi-page CAD/BIM drawing packages. Treating all assets through a single upload pipeline causes two predictable production failures:

* **Performance Degradation on Mobile:** Serving uncompressed architectural photography or 3D renders on the public magazine portfolio breaks Core Web Vitals (LCP \<= 2.0s, CLS \< 0.05) when prospects scan Kass's presentation card QR code on 4G/5G networks.  
* **Free-Tier Storage & Egress Exhaustion:** As identified in **ADR 003**, Supabase's Free Tier caps file storage at **1 GB** and monthly egress at **5 GB**. Uploading 10–15 client architectural PDFs, CAD sets, or 3D walkthroughs (50–200 MB each) into Supabase Storage would exhaust both quotas within days.

This ADR codifies a strict **three-tier asset separation strategy** so editorial photography, interactive 2D vector blueprints, and heavy private client deliverables each run on the pipeline built for their size, security boundary, and \$0 MXN/month operating budget.

# **2\. Requirements**

## **Functional Requirements (FR)**

* **FR-01 (High-Resolution Editorial Media):** Support uploading and rendering full-bleed finished photography, 3D concept renders, active construction WIP photos, and material swatch thumbnails in Sanity Studio (`/studio`) for the dual-page Verso/Recto spreads.  
* **FR-02 (Interactive 2D Architectural Drawings):** Render crisp 2D floor plans, longitudinal sections, and axonometric diagrams inside a zoomable/pannable lightbox modal without pixelation.  
* **FR-03 (Heavy Client Deliverable Linking):** Allow Kass to attach versioned drawing sets (`WIP`, `For Client Review`, `Permit Set`, `IFC`) and 3D walkthroughs to projects in `/admin` so clients can access them cleanly inside `/portal`.  
* **FR-04 (Aspect-Ratio & Layout Stabilization):** Enforce image cropping/hotspot metadata and explicit dimensions so editorial grids never shift or clip across desktop (`1440px`), tablet (`768px`), and mobile (`375px`) viewports.

## **Non-Functional Requirements (NFR)**

* **NFR-01 (Core Web Vitals Compliance):** Serve all raster editorial images in modern formats (**WebP/AVIF**) via responsive `srcset` sizing, maintaining LCP \<= 2.0s and CLS \< 0.05 on 4G throttling.  
* **NFR-02 (Strict Metadata-Only Supabase Policy):** Prohibit binary file uploads to Supabase Storage or PostgreSQL columns so Supabase remains strictly a metadata/auth engine well below its 500 MB DB and 5 GB egress caps.  
* **NFR-03 (SVG Security Hygiene):** Sanitize uploaded vector SVG blueprints before rendering to prevent XSS injection from untrusted inline scripts inside CAD-exported SVGs.  
* **NFR-04 (\$0/Month Baseline Cost):** Operate completely within Sanity's free CDN quota (10 GB assets), Vercel's free image/hosting limits, and Kass's existing Google Drive / Dropbox / BIMcloud storage.

# **3\. Decision: Three-Tier Asset Pipeline (Sanity CDN \+ SVG Lightbox \+ External Cloud Links)**

We separate all platform assets into three strict storage and delivery tiers:

| Asset Tier | Examples | Storage & Delivery Engine | Access Boundary |
| :---- | :---- | :---- | :---- |
| **Tier 1: Editorial Raster Media** | Finished photography, 3D renders, construction WIP shots, material swatches | **Sanity Content Lake CDN** \+ `@sanity/image-url` \+ `next/image` | Public (Magazine spreads) |
| **Tier 2: Technical 2D Blueprints** | Floor plans, cross-sections, elevation cuts, axonometric diagrams | **Sanity File/Image Asset (SVG / High-DPI WebP)** \-\> Interactive **Zoom/Pan Lightbox** (`<img>` or sanitized canvas) | Public (Verso page modal) |
| **Tier 3: Heavy Client Deliverables** | Permit PDFs, CAD/DWG sets, Revit/BIM models, 3D walkthroughs (50–200 MB each) | **External Cloud Storage** (Google Drive, Dropbox, or BIMcloud) referenced as URLs (`cloud_folder_url`, `file_url`) in Supabase | Private (Scoped to client in `/portal` via RLS) |

## **Architectural Rationale**

1. **On-the-Fly CDN Optimization (`next/image` \+ Sanity):** Sanity's CDN handles automatic WebP/AVIF transcoding, focal-point hotspot cropping, and responsive resizing at the edge, preventing uncompressed architectural photos from hurting mobile LCP or consuming Vercel compute.  
2. **Crisp Vector Blueprints Without DOM Bloat:** Rendering CAD-exported SVGs inside an `<img>` tag (rather than raw `dangerouslySetInnerHTML`) wrapped in a lightweight pan/zoom lightbox keeps vector line weights razor-sharp at 400% zoom while automatically blocking embedded `<script>` execution.  
3. **Zero Egress Risk on Supabase:** Because architects already organize active CAD, BIM, and city permit packages in Google Drive, Dropbox, or BIMcloud, storing only the external URL and revision tag (`For Client Review`, `Permit Set`, `IFC`) in Supabase respects Kass's existing studio workflow while keeping Supabase egress strictly to tiny JSON payloads.  
4. **Clear Separation of Public vs. Private Assets:** Public portfolio assets live in Sanity (optimized for anonymous edge caching), while private client project links live behind Supabase Row-Level Security (RLS) in `/portal`.

# **4\. Alternatives Considered & Client Maintenance Costs**

| Option | Architectural Model | Initial Monthly Cost | Scaling / Maintenance Cost | Verdict |
| :---- | :---- | :---- | :---- | :---- |
| **Three-Tier Split (Sanity CDN \+ External Cloud Links)** *(Selected)* | Sanity CDN for magazine media \+ Google Drive/Dropbox/BIMcloud URLs for client sets | **\$0 MXN/month** *(Sanity Free 10 GB assets \+ Kass's existing Drive/Dropbox)* | **\~\$15 USD/month** (Sanity) only if public portfolio exceeds 10 GB or extreme bandwidth. | **Accepted:** Zero redundant uploads for Kass, protects Supabase Free Tier, and hits mobile Core Web Vitals. |
| **Supabase Storage for Everything** | Upload both magazine photos and client PDFs/CAD sets to Supabase Storage buckets | **\$0 MXN/month** *(1 GB storage, 5 GB egress)* | **\$25+ USD/month** (Pro) \+ **\$0.09/GB** overage egress once large drawing sets are downloaded. | **Rejected:** 10–15 architectural drawing packages exhaust the 1 GB / 5 GB free cap in days. |
| **Cloudflare R2 / AWS S3 Custom Pipeline** | Presigned URL uploads to S3/R2 buckets managed via custom Next.js API routes | **\$0/mo** (R2 10 GB free) or pay-as-you-go (S3) | Requires custom upload UI, presigned URL auth, CORS config, and a credit card on file for cloud billing. | **Rejected:** Unnecessary engineering and cloud-account handoff overhead when Kass already uses Google Drive/Dropbox. |
| **Cloudinary / Imgix** | Dedicated third-party image transformation CDN | **\$0/month** *(Free credit tier)* | **\$89+/month** paid jump; adds another vendor account to transfer at handoff. | **Rejected:** Redundant because Sanity's built-in CDN \+ `next/image` already handles WebP/AVIF resizing and hotspots. |

# **5\. Asset Standards, Validation Rules & UI Enforcement**

## **Tier 1 & Tier 2 Upload Guardrails (Sanity Studio `/studio`)**

* **Raster Editorial Images:** Enable `hotspot: true` on all `projectSpread` image fields so Kass can set the focal point for both wide desktop Recto crops and vertical mobile cards. Recommend uploading JPG/PNG \<= 5 MB (Sanity CDN compresses on delivery).  
* **Vector Blueprints (Verso Page):** Accept `.svg` (preferred for crisp zoom) or high-DPI `.png`/`.webp` fallback. Configure Sanity schema validation to reject multi-megabyte unflattened CAD exports (soft warning \> 2 MB, hard cap 5 MB).  
* **Lightbox Component:** Use a lightweight pan/zoom modal (e.g., `react-zoom-pan-pinch`) rendering the blueprint URL inside a standard `<img>` tag to guarantee XSS safety and smooth pinch-to-zoom on mobile/tablet.

## **Tier 3 External URL Guardrails (`/admin` & `/portal`)**

* **Metadata-Only UI Enforcement:** The `/admin` Deliverables form strictly accepts a validated `https://` URL (`file_url`) plus a version badge (`WIP`, `For Client Review`, `Permit Set`, `IFC`)—never a raw `<input type="file">`.  
* **URL Sanitization:** Validate that `cloud_folder_url` and `file_url` use strictly `https://` protocols (rejecting `javascript:` or malformed strings) before persisting to Supabase.  
* **Permission Reminder UX:** Display a small inline hint in `/admin` reminding Kass to set external Google Drive/Dropbox links to "Anyone with the link: Viewer" (or share directly with the client's email) before tagging a deliverable as `For Client Review`.

# **6\. Implementation & Task Breakdown Matrix**

## **Phase A: Development**

1. **Sanity Image Helper (`lib/sanityImage.ts`):** Configure `@sanity/image-url` builder with `auto('format')`, responsive `sizes` attributes, and blur-up LQIP (`blurDataURL`) placeholders for `next/image`.  
2. **Vector Blueprint Lightbox:** Build `<BlueprintLightbox/>` with zoom controls (`+`, `-`, `Reset`), keyboard `Esc` dismissal, and mobile pinch-to-zoom for Verso 2D drawings.  
3. **Admin Deliverable Link Validator:** Implement strict `https://` Zod schema validation on `cloud_folder_url` and `deliverables.file_url` in `/admin` Server Actions.

## **Phase B: Testing & QA (SDET Perspective)**

1. **Heavy Media Performance Audit:** Upload a full mock project containing 8–10 high-resolution architectural photos (3–5 MB source files) and 2 SVG floor plans; run Lighthouse on throttled 4G to verify WebP/AVIF delivery, LCP \<= 2.0s, and CLS \< 0.05.  
2. **Blueprint Zoom & Security Check:** Test pinch-to-zoom on iOS/Android and desktop zoom controls on a complex architectural floor plan; confirm crisp vector rendering and verify an SVG containing an embedded `<script>` tag does not execute when opened in the lightbox.  
3. **External Link & RLS Verification:** Add a `WIP` deliverable and a `For Client Review` deliverable in `/admin`; verify `/portal` hides the `WIP` item and opens the external cloud URL cleanly in a new tab (`rel="noopener noreferrer"`).

## **Phase C: Deployment & Technical Handoff**

1. **Next.js Image Domain Whitelist:** Lock `images.remotePatterns` in `next.config.ts` strictly to `cdn.sanity.io`.  
2. **Client Asset Guide (Loom & `README.md`):** Include a 2-minute section in Kass's handoff guide explaining how to export clean SVGs from AutoCAD/Illustrator/Archicad, set Sanity image hotspots, and paste Google Drive/BIMcloud links into `/admin` without ever touching Supabase Storage.

