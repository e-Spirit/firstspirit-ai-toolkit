# Architecture and concepts

What Connect for Commerce (CFC) is, how its pieces fit, and the decisions a project
takes before anyone writes code. Read this to **explain** the product; the other
references are for **building** with it.

Source: the public Connect for Commerce documentation, version 26.4.0 (2026-08-20) —
[Documentation](https://docs.e-spirit.com/ecom/fsconnect-com/FirstSpirit_Connect_for_Commerce_Documentation_EN.html),
[Getting Started](https://docs.e-spirit.com/ecom/fsconnect-com/FirstSpirit_Connect_for_Commerce_Getting_Started_EN.html).
Everything here is `[odfs]` unless tagged otherwise.

---

## One sentence

CFC connects FirstSpirit to **any** commerce system: editors see the shop's products,
categories and content pages in ContentCreator, build content around them, and the
**storefront** — not FirstSpirit — renders that content next to the shop's own data.

FirstSpirit takes over *creating and maintaining* editorial content; *delivery* stays
with the storefront.

## The parts

```
                         ┌─────────── FirstSpirit-hosted ───────────┐
 shop backend ◀──Bridge API── Bridge ◀──HTTP+Basic── FirstSpirit + CFC module
 (catalogue)                (you host)              │  (reports, DAPs, page creation)
                                                    │ CaaS Connect     Navigation Service
                                                    ▼                  ▼
                                                   CaaS ──────▶ Frontend API backend ◀── storefront
                                                                (you host; holds the     (you host;
                                                                 CaaS key)                 Frontend API client)
```

| Part | What it does | Who provides it | Who hosts / maintains |
|---|---|---|---|
| **CFC module** (FSM) | Requests products, categories and content pages from the Bridge; shows them in ContentCreator **reports**; makes them referenceable through **Data Access Plugins**; creates shop-driven pages; talks to the storefront in the preview | FirstSpirit (product) | FirstSpirit installs and updates it on the Cloud |
| **Bridge** | Implements the Bridge API against the shop's own API. Stores nothing | Reference implementations, or `fcecom-bridge-commons` as a scaffold, or your own | **You** |
| **CaaS** + **CaaS Connect** | Content as JSON, preview and release collections | FirstSpirit | FirstSpirit |
| **Navigation Service** | Page structure and routes of FirstSpirit-driven pages | FirstSpirit | FirstSpirit |
| **Frontend API** | Two npm packages: `fcecom-frontend-api-client` (storefront) and `fcecom-frontend-api-server` (Node.js backend) | FirstSpirit (product) | FirstSpirit maintains the packages |
| **Frontend API backend** | A service built on the server package: reads CaaS and the Navigation Service, hides the CaaS API key, decides preview vs release | Reference implementation, or your own | **You** |
| **Storefront** + **shop backend** | Render and sell. Third-party, not part of the CFC package | — | **You** |

Hosting and maintenance (Documentation → *Target architecture → Hosting*, *FAQ*):
FirstSpirit operates the FirstSpirit server, CaaS and the Navigation Service and installs/updates the
CFC module. **FirstSpirit does not host the Bridge, the Frontend API backend, the shop or
the storefront.** FirstSpirit maintains the CFC module and the Frontend API; maintenance of
the **reference implementations** — reference project, Bridges, Frontend API backend,
storefronts — is the **customer's** responsibility.

**CFC is Cloud-only** `[odfs]`: the FAQ in the Documentation answers "Can Connect for Commerce
be operated on-premises?" with "designed exclusively for operation in the Cloud" and "not
possible to run … in an on-premises environment". The installation steps in
[firstspirit-module-and-project.md](firstspirit-module-and-project.md) are the Server
administrators manual's; on the Cloud they are carried out for you.

For CaaS, CaaS Connect, the Navigation Service and OCM/TPP themselves see
`firstspirit-headless`; this file covers only how CFC uses them.

## Product vs reference implementation

Use it as is, or as a reference? The documentation answers per part:

- **Product, use as is:** the CFC module and the two Frontend API packages — the parts
  the FAQ says FirstSpirit maintains. You configure and extend these through their
  documented extension points; you do not fork them.
- **Scaffold:** `fcecom-bridge-commons`, the npm package "included in the delivery" that
  a Bridge is built on; "exclusively a starting point" (How-To Bridge). The FAQ's
  maintenance list names the module and the Frontend API.
- **Reference, use as is *or* fork:** the Bridges (SAP Commerce Cloud, Salesforce
  Commerce Cloud, Spryker, BigCommerce, Shopify), the Frontend API backend, the
  storefront integrations, and the FirstSpirit reference project. All are Apache-2.0 on
  GitHub (FAQ). Once you change one, you own it — FirstSpirit "only provides support and
  updates for the source code it provides" (How-To Bridge).
- **Always yours:** shop, storefront components that render FirstSpirit sections,
  caching, hosting.

Effort for an MVP (Documentation → *Empirical values for an MVP*, explicitly an estimate):

| Task | With reference implementation | Custom |
|---|---|---|
| Bridge | 1 day | 1 week |
| FirstSpirit project | 1 day | 1 week |
| Storefront integration (Frontend API, shop-driven pages, FirstSpirit-driven pages, one component) | 1 day | 2 + 3 + 3 + 3 days |

## Page types

| | **Shop-driven page** | **FirstSpirit-driven page** |
|---|---|---|
| Exists in | FirstSpirit **and** the shop | FirstSpirit only |
| Examples | homepage, product detail, category page, cart, shop content page | campaign, landing, editorial content page |
| Identified by | `type` (`product` · `category` · `content`) + `id` (the shop's identifier), stored in the page's form data | its FirstSpirit page (CaaS id); route from the Navigation Service |
| Created | automatically when an editor clicks **Add content** in an empty slot (Frontend API `setPage`), or by `createPage` / an executable | with the **+** button in ContentCreator |
| In the storefront navigation | already there (the shop's) | must be added from the Navigation Service |

*Commerce concepts*, in the documentation's words: **shop-driven commerce** — the shop
owns the structure, CFC enriches existing pages and adds pages; **content-driven
commerce** — FirstSpirit leads and specifies structure and content. CFC supports both
and their combination.

## How a shop page becomes editable

1. A FirstSpirit **page template** has **content areas** (slots), e.g. `stage`,
   `sup_content`, `sub_content`.
2. The storefront marks the matching HTML elements with
   `data-fcecom-slot-name="<content area>"`. Names must match exactly.
3. In ContentCreator the storefront runs in an iframe. The Frontend API client detects
   this, the backend serves **preview** CaaS content, and the client wires OCM so
   sections carry `data-preview-id` and get edit frames; empty slots get an
   **Add content** button.
4. Each **section template** corresponds to a storefront component; the storefront
   renders section JSON with its own components.
5. Save → preview collection. Release (usually a workflow) → release collection. The
   live storefront reads release.

The storefront must allow being framed by ContentCreator (CSP `frame-ancestors`).

## The identifier — decide first

Shop data and FirstSpirit content are joined by **one identifier per object** (e.g. the
product SKU), chosen by the Bridge and stored in FirstSpirit form data, then in CaaS.
The documentation is emphatic (*Choosing an identifier*):

- Decide it **at project start**; the Bridge and the storefront build on it.
- Changing it later means changing every component and **migrating** stored FirstSpirit
  data; otherwise pages can no longer be found.
- The Bridge itself is stateless and cheap to replace — **as long as the identifier
  stays the same**.

## Headless vs static storefront

| | Headless (PWA / SPA, incl. SSR frameworks) | Static (server-side scripting: PHP, JSP, ASP.NET) |
|---|---|---|
| Frontend API client | npm package in the storefront: fetches content **and** drives preview editing | `static.js` script tag: drives **only** preview editing |
| Content fetch | client → Frontend API backend | shop server → Frontend API backend directly |
| After an edit | hook callback re-renders the component | hook callback (default: reload the page) |

The preview decision is the same in both: the client sends a header, the backend decides
preview vs release (by default from the ContentCreator origin; replaceable).

## Data flow concerns every integration has

The documentation lists five, whether or not you use the Frontend API:
**authentication** (the CaaS API key is a password — never in the browser),
**retrieval** (by identifier), **transformation** (CaaS JSON is nested and verbose —
reduce it and resolve media URLs), **output** (storefront merges shop and CaaS data) and
**caching** (every storefront call would otherwise hit CaaS — "strongly recommend" a
project-specific strategy).

## Performance levers (Documentation → *Performance*)

- **Index:** the CFC module creates a CaaS index on `page.formData.type.value`,
  `page.formData.id.value`, `locale.language`, `locale.country` in preview and release —
  what a shop-driven page lookup needs. Add your own for other frequent filters.
- **Aggregations:** none shipped; build your own if needed (see
  `firstspirit-headless/references/caas-platform.md`).
- **Caching:** in the storefront (headless) or the shop backend (static), per area or
  per page; plus browser cache headers.
- **Templates:** avoid deep nesting — it inflates CaaS documents.

## Skills a CFC project needs (Documentation → *Skills*)

Shop and storefront technology (the main work: components for FirstSpirit content), a
service developer for the Bridge, light FirstSpirit knowledge for a project based on
the reference project (more for custom templates), and operations for Bridge, backend
and storefront.

## Editor's view, briefly (Documentation → *Editorial perspective*)

Preview looks like the storefront; editable sections have a blue frame; **Add content**
in a slot opens the section-type dialog; product and category **reports** list shop data,
support drag and drop into sections, and navigate — clicking an entry opens its page,
and the category report can jump to the product report filtered by that category.
