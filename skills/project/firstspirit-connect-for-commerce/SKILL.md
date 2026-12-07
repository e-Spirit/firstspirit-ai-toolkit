---
name: firstspirit-connect-for-commerce
description: >-
  Develop with and explain FirstSpirit Connect for Commerce (CFC, fcecom), the connector
  that puts a commerce system's products, categories and content pages into
  ContentCreator and delivers FirstSpirit content to the storefront. Covers the CFC
  module (project component, id/type page fields, Data Access Plugins, reports,
  executables, BridgeFsService), the Bridge API and fcecom-bridge-commons, the Frontend
  API client and server (setPage, findPage, slots, hooks, ShareView, preview decider,
  static.js), the reference Bridges, backend, storefronts and project, and the error
  codes. Use for "how do I build a Connect for Commerce bridge", "integrate my
  storefront with the Frontend API", "shop-driven vs FirstSpirit-driven pages", "why is
  my page created twice", "what is error 3020", or "can we use the reference
  implementation as is". CaaS, Navigation Service and TPP internals:
  firstspirit-headless.
metadata:
  source-commit: "f887838"
  published: "2026-12-07"
  toolkit-version: "0.10.0"
---

> **Beta.** Early public release. Feedback welcome; behaviour and structure may change.

# FirstSpirit Connect for Commerce

Connect for Commerce (CFC) joins FirstSpirit to **any** commerce system. Editors see the
shop's catalogue in ContentCreator and build content around it; the **storefront**
renders that content next to the shop's own data. FirstSpirit owns content creation,
the storefront owns delivery. Cloud-only.

```
shop backend ◀── Bridge API ── Bridge ◀── FirstSpirit + CFC module ──CaaS Connect──▶ CaaS
                              (yours)      (FirstSpirit Cloud)        Nav Service ──▶  │
storefront + Frontend API client ──▶ Frontend API backend (yours) ◀───────────────────┘
```

## Product or reference implementation?

| Part | Kind | Maintained by |
|---|---|---|
| CFC module (FSM) | product — configure it | FirstSpirit (installs/updates on the Cloud) |
| `fcecom-frontend-api-client` / `-server` | product — use, extend at documented points | FirstSpirit |
| `fcecom-bridge-commons` | scaffold for your Bridge | FirstSpirit provides it |
| Bridges (SAP CC, Salesforce, Spryker, BigCommerce, Shopify), Frontend API backend, storefronts, reference project | **reference** — run as is or fork | **you**, once deployed |
| Shop, storefront components, caching, hosting of Bridge/backend/storefront | yours | you |

FirstSpirit hosts the FirstSpirit server, CaaS and the Navigation Service — **not** the Bridge, the
Frontend API backend, the shop or the storefront.

## How to use this skill

- **Find the layer first.** Catalogue data in ContentCreator → Bridge. Pages, templates,
  reports, executables → module. Rendering, preview, editing in the storefront →
  Frontend API. Then open that reference.
- **Name the contract that crosses layers.** Most CFC defects are one of five shared
  values that must match everywhere: the **identifier** (shop id in the `id` field), the
  **`type`** (`product`·`category`·`content`), the **page template UID**
  (`product`/`category` are special), the **slot name** (content area =
  `data-fcecom-slot-name`), the **ShareView secret**.
- **Say preview vs release.** Saving changes preview; only a release (workflow) changes
  what the live storefront shows.
- **Say what is reference code.** When advising to change a Bridge, backend or
  storefront, say the customer then owns that fork.
- **Tags:** `[odfs]` public CFC / Frontend API documentation 26.4.0 / 1.9.0; `[core]`
  read in the product repositories; `[verify]` not yet confirmed.

## Quick answers

- **Make a shop page editable:** page template with content areas → storefront marks
  them `data-fcecom-slot-name="<area>"` → `api.setPage({ isFsDriven: false, id, type,
  fsPageTemplate, displayNames, locale, ensureExistence: true })` on every navigation →
  render `EcomApi.extractSlotSections(page, area)` with `data-preview-id` per section. →
  [frontend-api.md](references/frontend-api.md)
- **`setPage` returns `null` on the live site** — by design, it only works in preview;
  render with `findPage` / `findElement`.
- **Link a product in a section:** `FS_INDEX` with `SOURCE name="FirstSpirit Connect for
  Commerce/FirstSpirit Connect for Commerce - Products Data Access Plugin"` (or
  `Categories …`, `ContentPages …`). →
  [firstspirit-module-and-project.md](references/firstspirit-module-and-project.md)
- **Page templates need** string fields `id` and `type`, hidden from editors (default value for
  `type`); UIDs `product` and `category` mark those page types.
- **Bridge skeleton:** `npm i fcecom-bridge-commons`, `BridgeCore({...})`, four files
  `CategoriesService.js`, `ProductsService.js`, `ContentService.js`, `MappingService.js`.
  Base path `/api`, HTTP Basic, `X-Total` header. → [bridge-api.md](references/bridge-api.md)
- **Report or category filter missing:** the Bridge answers 404 on `HEAD /content` or
  `HEAD /categories/tree` (commons: `features`).
- **Preview not detected:** backend `fsServerOrigin` ≠ ContentCreator origin, or the
  referrer is stripped; storefront CSP `frame-ancestors` must allow ContentCreator.
- **Two Add-content buttons / none:** disable `Preview: Create Section` in the
  ContentCreator feature configuration; switch the ContentCreator extension **off**
  when using the Frontend API.
- **Pages created twice:** `id`/`type` field names differ between templates, module and
  Frontend API server. → [troubleshooting.md](references/troubleshooting.md)
- **Error code:** 10xx Bridge validation, 20xx page creation, 30xx module ↔ Bridge, 80xx
  Frontend API ↔ CaaS / Navigation Service. → [troubleshooting.md](references/troubleshooting.md)
- **Share unreleased content by link:** ShareView — same secret in project component and
  backend, `api.getShareViewLink({ id, type, lifetimeMs })`.

## References

| File | Read when |
|---|---|
| [architecture-and-concepts.md](references/architecture-and-concepts.md) | explaining CFC: parts, hosting and maintenance split, page types, identifier, headless vs static, data flow, performance, MVP effort |
| [firstspirit-module-and-project.md](references/firstspirit-module-and-project.md) | installing and configuring the module; template contract; DAPs and reports; executables; `BridgeFsService` from scripts |
| [bridge-api.md](references/bridge-api.md) | implementing or debugging a Bridge: endpoints, headers, `fcecom-bridge-commons` service contract, steps |
| [frontend-api.md](references/frontend-api.md) | integrating a storefront: backend config, server endpoints, preview decision, client API, hooks, ShareView, `static.js`, framing |
| [reference-implementations.md](references/reference-implementations.md) | choosing or adapting a reference Bridge, backend, storefront or project; their known limitations |
| [troubleshooting.md](references/troubleshooting.md) | an error code, a log, the scheduled connection test, a field-name rename gone wrong |

## Not in this skill

- CaaS queries, CaaS Connect JSON, Navigation Service, `TPP_SNAP` →
  `firstspirit-headless`. The Frontend API's preview editing is built on TPP
  (`references/frontend-api.md` → *Built on TPP*).
- `FS_INDEX` / DAP template syntax in general → `firstspirit-templating-reference`.
- Calling executables, BeanShell → `firstspirit-scripting`; module packaging →
  `firstspirit-module-development`.
- Which product to choose and licensing → `firstspirit-technical-product-knowledge`.
- *FirstSpirit Connect for SAP Commerce Cloud* and *ContentConnect for Salesforce
  Commerce Cloud* are separate, shop-specific products, not covered here.

<!-- feedback-footer:v1 -->
## Feedback

Found something wrong, unclear, or missing? **Tell me in the chat — I'll log it for you**
(no form to fill). To report it yourself, open an issue on
this skill's repository.
