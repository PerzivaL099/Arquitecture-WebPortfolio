# **Architectural Decision Record: Frontend Framework, Magazine Rendering Engine & Hosting Infrastructure**

* **Status:** Proposed  
* **Date:** October 2026  
* **Deciders:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Project:** Kass Architecture Studio & Magazine Portfolio

# **1\. Context & Problem Statement**

Kass requires an architectural portfolio designed as a tactile, dual-page editorial magazine, paired with a dynamic QR code system for physical presentation cards and a lightweight client portal entry point.

The primary engineering challenges include:

* **Asymmetrical Layout Pairing:** Presenting technical process assets on the Verso (left) page and completed editorial photography on the Recto (right) page.  
* **Responsive Paradigm Shifts:** Supporting a side-by-side spread on desktop, horizontal touch swipe on tablets, and an automated continuous vertical unroll on mobile.  
* **Asset Weight & Performance:** Architectural photography, 3D renders, and vector line drawings require aggressive asset optimization, zero layout shift (CLS), and fast Time-to-First-Byte (TTFB) on mobile networks.  
* **Project Constraints:** Built as a freelance engagement alongside full-time SDET responsibilities within a fixed 7,000 MXN budget, requiring low infrastructure maintenance, modern handoff standards, and zero ongoing server costs for the client.

# **2\. Requirements**

## **Functional Requirements (FR)**

* **FR-01 (Dual-Page Spread Engine):** Deliver a synchronized spread viewer that groups project content into discrete pairs (Verso/Recto) on desktop screens.  
* **FR-02 (Keyboard & Touch Navigation):** Enable Arrow Left/Right key controls on desktop and horizontal touch swipe gestures on touch-enabled devices.  
* **FR-03 (Mobile Adaptive Layout):** Automatically unroll the dual spread into a single, cohesive vertical story when the viewport falls below 768px.  
* **FR-04 (Dynamic QR Routing Endpoint):** Provide a server-side redirect route (`/qr` or `/card`) that reads incoming traffic, logs UTM tracking tags, and dynamically redirects visitors to the latest magazine issue.  
* **FR-05 (Vector Blueprint Lightbox):** Enable high-resolution vector and plan inspection (zoom/pan or modal lightbox) without breaking the editorial grid.  
* **FR-06 (Future Scalability):** Support headless API integration with a CMS (Sanity.io) so new spreads can be published autonomously.

## **Non-Functional Requirements (NFR)**

* **NFR-01 (Performance & Core Web Vitals):** Achieve Largest Contentful Paint (LCP) \$\\le\$ 2.0s and Cumulative Layout Shift (CLS) \< 0.05 across all devices on modern 4G/5G connections.  
* **NFR-02 (Image & Asset Optimization):** Automated conversion of high-res uploads to WebP/AVIF formats with responsive `srcset` generation and lazy loading for off-screen pages.  
* **NFR-03 (Cost to Client):** \$0/month baseline operating cost on standard free-tier hosting limits for personal/small studio traffic.  
* **NFR-04 (Developer Maintainability & Handoff):** Clean, typed codebase (TypeScript \+ standard components) accompanied by documentation so any subsequent engineer can maintain the site independently.

# **3\. Decision: Next.js (App Router) \+ Tailwind CSS \+ Vercel**

We will build the frontend application using Next.js (React/TypeScript) with Tailwind CSS, hosted on Vercel.

## **Architectural Rationale**

1. **Next.js App Router & Server Components (RSC):** Server-side rendering (SSR) and Static Site Generation (SSG) deliver pre-rendered HTML for fast initial loads when a prospect scans the presentation card.  
2. **Built-in Image Pipeline (`next/image`):** Automatically handles WebP/AVIF transcoding, responsive resizing, and layout stabilization.  
3. **Tailwind CSS for Editorial Grids:** Rapid implementation of fluid typography, CSS Grid for editorial page margins, and utility breakpoints.  
4. **Vercel Edge Platform:** Native CI/CD connected to the Git repository, global edge caching, preview environments, and a free tier that incurs no recurring hosting costs for Kass.

# **4\. Alternatives Considered**

| Option | Pros | Cons | Decision |
| :---- | :---- | :---- | :---- |
| **Webflow / Framer** | Rapid visual design; no frontend code needed. | Ongoing subscription costs (\$15–\$29+/mo) billed directly to client; vendor lock-in; messy handoff. | **Rejected** |
| **Plain Astro \+ Static HTML** | Extremely fast static build output. | Higher friction when wiring complex interactive touch/swipe carousels or dynamic client portal embeds later. | **Rejected** |
| **Traditional SPA (Vite \+ React)** | Simple setup and lightweight dev environment. | Poor SEO baseline; larger initial JS bundle; slower mobile LCP when scanning QR codes in low-reception areas. | **Rejected** |

# **5\. Implementation & Task Breakdown**

## **Phase A: Development Tasks**

1. Repository & Foundation Setup.  
2. Editorial Spread Component System.  
3. Responsive Adaptation Logic.  
4. Interactive Asset Modules.  
5. Dynamic QR Server Endpoint.

## **Phase B: Testing & Quality Assurance (SDET Perspective)**

1. Responsive Viewport Verification.  
2. Core Web Vitals & Asset Performance.  
3. Dynamic QR & Routing E2E Test.  
4. Client Revision Round 1 (Consolidated Gate).

## **Phase C: Deployment & Technical Handoff**

1. Production Pipeline.  
2. DNS & Custom Domain Setup.  
3. Repository Handoff & Archival.

