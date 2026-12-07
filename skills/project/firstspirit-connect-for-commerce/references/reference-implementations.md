# Reference implementations — what exists, what to reuse, what to watch

FirstSpirit publishes reference code for every part a customer hosts. All of it is
Apache-2.0 on GitHub (topic [`connect-for-commerce`](https://github.com/topics/connect-for-commerce),
Bridges under [`connect-for-commerce-bridge`](https://github.com/topics/connect-for-commerce-bridge)).
**Use it as is, or fork it — either way you operate and maintain it** (Documentation →
FAQ). FirstSpirit maintains the CFC module and the Frontend API packages.

Sources: Documentation → FAQ 26.4.0 `[odfs]`; repository READMEs, changelogs and code
`[core]`. Versions are those read on 2026-10-02.

---

## Catalogue

| Part | Repository (`github.com/e-Spirit/…`) | Version read | Use as |
|---|---|---|---|
| FirstSpirit reference project | `fcecom-reference-project` | 1.9.0 | starting project: page, section and link templates, scripts, schedule, module configuration — see below |
| Bridge — SAP Commerce Cloud (OCC + CMS webservices) | `fcecom-bridge-api-sap-commerce-cloud` | 2.6.3 | ready Bridge incl. content write |
| Bridge — Salesforce B2C (OCAPI) | `fcecom-bridge-api-salesforce` | 2.5.8 | ready Bridge, read-only content |
| Bridge — Spryker (Glue) | `fcecom-bridge-api-spryker` | 2.5.5 | ready Bridge, read-only content |
| Bridge — BigCommerce | `fcecom-bridge-api-bigcommerce` | 2.5.5 | ready Bridge incl. content write |
| Bridge — Shopify (Admin GraphQL) | `fcecom-bridge-api-shopify` | 1.0.0 (CFC 25.8.0) | ready Bridge incl. content write |
| Bridge scaffold | `fcecom-bridge-commons` (npm) | 2.4.3 | base for your own Bridge — [bridge-api.md](bridge-api.md) |
| Frontend API backend | `fcecom-frontend-api-backend` | 2.8.6 | ready backend — [frontend-api.md](frontend-api.md) |
| Storefront — Salesforce PWA Kit (Retail React App 6.1) | `fcecom-b2c-commerce-react-preview` | 1.4.3 | headless reference |
| Storefront — Shopify Hydrogen (Remix) | `fcecom-shopify-hydrogen-preview` | 1.0.1 (CFC 25.9.0) | headless reference, port of the PWA Kit one |
| Storefront — Spryker B2C Demo Shop (Yves) | `cfc-spryker-content` | not read for this page | **static** (server-rendered) reference |
| ContentCreator extension | `fcecom-frontend-extension` | 1.1.4 | only for storefronts without the Frontend API |
| Frontend API showcase | `fcecom-frontend-api-showcase` (CFC 23.10.0) | — | examples for hooks, transformers, deciders |

## Bridges — specifics `[core]`

All reference Bridges share one `server.js` shape on `fcecom-bridge-commons`
(`BRIDGE_AUTH_USERNAME`, `BRIDGE_AUTH_PASSWORD`, `PORT`, `LOG_LEVEL`, `CONN_MODE`,
`SSL_KEY`, `SSL_CERT`), Swagger UI at `/docs`, a Dockerfile and a two-tenant
`docker-compose.yml`, Jest tests that mock the HTTP client.

| Bridge | Shop env vars (names) | Notes |
|---|---|---|
| SAP Commerce Cloud | `OAUTH_TOKEN_URL`, `OCC_BASE_URL`, `OCC_PATH`, `CMS_BASE_URL`, `CMS_PATH`, `MEDIA_CDN_URL`, `BASE_SITE_ID`, `CATALOG_ID`, `CATALOG_VERSION`, `CONTENT_CATALOG_ID`, `CONTENT_CATALOG_VERSION`, `API_USERNAME`, `API_PASSWORD`, `CLIENT_ID`, `CLIENT_SECRET`, optional `AIR_KEY`; `DEFAULT_LANG` **required** (the server exits without it) | needs the OCC REST API and the CMS item API (`cmswebservices`); defaults assume the Spartacus `electronics-spa` sample store. OAuth **password grant** (a SAP user plus client). Categories: whole catalog loaded, paged in memory (20). Products: OCC search; labels come in the shop's default language. Content = CMS `ContentPage` items via `cmsitems`, incl. `POST`/`PUT`/`DELETE`; `released: false` is written as page status `DELETED`. FirstSpirit → SAP template mapping in `src/resources/FStoSAPTemplateMapping.json`. URL lookup by fixed pattern: `…/p/<code>` → product, `…/categories/<code>` → category, anything else looked up as a content-page label. With commons 2.4.3 check the argument order of `contentContentIdPut` (`bridge-api.md`). |
| Salesforce | `BASE_URL`, `STOREFRONT`, `OAUTH_URL`, `CLIENT_ID`, `CLIENT_SECRET`, `OCAPI_VERSION` | **no** content `POST`/`PUT`/`DELETE`, **no** `/lookup-url` / `/storefront-url` ("OCAPI restrictions"). Content search without `q` returns nothing (query mandatory since CFC 24.4.0). `LanguageMap.json` maps `DE`/`EN` to SFCC locales |
| Spryker | `SPRYKER_GLUE_LOCATION`, `DEFAULT_LANG` | anonymous Glue calls; product page size fixed to Spryker's 12/24/36; **no content write**; URL lookups warm an in-memory cache |
| BigCommerce | `GRAPHQL_URL`, `API_BASE_URL`, `ACCESS_TOKEN` | full set; categories loaded fully and paged in memory; content `POST` writes a `<caas-content content="ID"/>` placeholder into the BigCommerce page; with commons 2.4.3 check the argument order of `contentContentIdPut` (`bridge-api.md`); numeric ids enforced |
| Shopify | `SHOPIFY_BASE_URL`, `API_VERSION`, `ACCESS_TOKEN`, `DEFAULT_LANG` (Node 20) | categories = collections (flat); cursor paging emulated (slow on big catalogues — cache cursors); keyword filter only in the default language; mapping by URL pattern `/{lang}/{products|collections|pages}/{handle}` |

## Reference project — what is in it `[core]`

An FS-CLI export. Importing it yourself needs administrative privileges on the FirstSpirit
server (README); on the Cloud, follow the Server administrators manual. Import:
`fs-cli … import -lm *:CREATE_NEW --updateExistingPermissions` (public README). The export
expects the CFC module, CaaS Connect, the Navigation Service and BasicWorkflows on the
server; take the versions from the release notes of the CFC release you install. Languages
EN (master, `en_GB`) and DE (`de_DE`).

**Page templates** — output is `json(#this)` at page level; section channels are empty.

| UID | `type` default | Content areas | Notes |
|---|---|---|---|
| `product` | `product` | `stage`, `sup_content`, `sub_content` | `keywords` field |
| `category` | `category` | `stage`, `sup_content`, `sub_content` | — |
| `contentpage` | `content` | `stage`, `content` | metadata fields `pt_md_*` |
| `homepage` | `content` | `stage`, `content` | `pt_modals` (modal sections) |
| `landingpage` | `content` | `stage`, `left_content`, `right_content`, `content`, `sub_content` | — |
| `project_settings` | — | — | logo and theme colours for the project properties |

There is **no page template with UID `content`** — `content` is the `type` value of the
three content-page templates.

**How it hides `id` / `type`:** not with `hidden="yes"` (the Getting Started sample) but
in a `CMS_GROUP name="technical"` that a rule shows only in the template store or to the
`Administrators` group; `type` gets its value through the template's default values with
`preset="copy"`. Either way works — editors must not change them.

**Sections:** stage areas allow `banner`, `carousel`; content areas `text_image`,
`interactive_image`, `interactive_youtube_video`, plus `featured_products` (on product and
category pages only in `sub_content`). Shop data enters through `FS_INDEX` with the
**Products DAP** (`featured_products.st_products`, `product_teaser`,
`interactive_video_product_item`, `interactive_product_link`) and the **Categories DAP**
(`category_teaser`). `teaser_grid` and `multi_slot_container` exist but no content area
allows them.

**Link templates:** `product_link` / `dom_product_link` (Products DAP),
`category_link` / `dom_category_link` (Categories DAP), `internal_link` /
`dom_content_link` (SiteStore page reference), `external_link` / `dom_external_link`,
`cta_link` (wraps the others), `interactive_product_link`. The **ContentPages DAP is not
used** anywhere — shop content pages are reached through page references.

**Scripts:** `bulk_product_page_creation` and `bulk_category_page_creation` call the module executables (copy them for your own
bulk runs); `navigation_service_custom_data` adds `pageTemplate` and `ecomShopId` (the
`id` field) to the Navigation Service `customData` — what the storefronts route on;
`tpp_teaser_grid_update` and `css_variants` are called from the preview;
`set_application_url` sets the ContentCreator external preview URL.

**Configured:** a schedule entry *Bridge Connection Test* (HEAD `/categories/tree`,
`/categories/ids`, `/content`; 2 s delay, 10 s total); CaaS Connect and Navigation
Service generation entries; ContentCreator feature *new section* off. The stored CFC
project-component configuration has the ContentCreator extension off and *Deactivate
creation of content pages via Bridge* **on**, report category level 3. The release and
delete workflows are BasicWorkflows without CFC steps — deleting a page does not delete
anything in the shop.

## Storefronts — the patterns worth copying `[core]`

The PWA Kit and Hydrogen references share one structure; reuse it in any React-based
shop:

- **One provider** creates `EcomApi`, calls `setDefaultLocale` and `init()`, and keeps
  `{ api, isPreview }` in app state (Recoil there). Hydrogen imports the client
  dynamically inside an effect to stay SSR-safe.
- **`EcomPage`** calls `setPage(target)` when in preview; **`EcomPageSlot`** renders
  `extractSlotSections(page, slotName)` inside `data-fcecom-slot-name`;
  **`FirstSpiritComponentSelector`** maps `sectionType` → component (`text_image`,
  `banner`, `carousel`, `interactive_image`, `featured_products`,
  `interactive_youtube_video`; anything else → a JSON fallback). Each component root sets
  `data-preview-id={section.previewId}`; an *empty state* keeps that attribute so
  untranslated sections stay selectable.
- **Page targets:** home `{id: 'homepage', type: 'content', fsPageTemplate: 'homepage'}`;
  PDP `{id: <product id>, type: 'product', fsPageTemplate: 'product'}`; PLP
  `{id: <category id>, type: 'category', fsPageTemplate: 'category'}`; FirstSpirit pages
  `{isFsDriven: true, fsPageId, fsPageTemplate: 'contentpage' | 'landingpage'}`. Hydrogen
  also maps Shopify *Pages* to shop-driven `contentpage`s.
- **Revisions:** hooks bump a revision counter that the data selectors depend on → a
  re-fetch, without page reloads.
- **Catch-all route** (`EcomPageDecider`) for FirstSpirit-driven pages via
  `seoRouteMap` / `idMap`.
- **Link resolution** from the reference project's link templates (`lt_*` fields):
  `content_link` / `internal_link` → SEO route (the project itself ships `internal_link`
  and `dom_content_link`, no `content_link`), `external_link` → `lt_linkUrl`,
  `category_link` / `product_link` → shop URL from `.identifier`, `cta_link` → its inner
  link, `dom_*` variants alike. Hydrogen resolves Shopify handles from ids through a
  small server route.
- **ContentCreator → storefront navigation:** `REQUEST_PREVIEW_ELEMENT` / `PAGE_CREATED`
  split `previewId` into id and locale, switch locale if needed, and route by
  `customData.pageTemplate`; `OPEN_STOREFRONT_URL` routes to `/product/{id}` or
  `/category/{id}`.
- **Locale conversion** everywhere: FirstSpirit `en_GB`, PWA Kit `en-GB`, Hydrogen
  `en-gb`.
- **Marking:** the PWA Kit reference wraps every change to vendor files in
  `/** CFC Start **/ … /** CFC End **/` — keeps upgrades of the vendor template manageable.
- **Section field names** come from the reference project's section templates (`st_*`,
  e.g. `st_image.resolutions['16x9_L'].url`, `st_headline`, `st_products`) — your own
  templates mean your own names.

Gotchas from these repos:

- `frame-ancestors` must list your ContentCreator host; the PWA Kit reference also needs
  the FirstSpirit origin in `ALLOWED_FIRSTSPIRIT_ORIGINS` (`overrides/app/constants.js`,
  README).
- Replace the example hosts in the configuration files with your own.
- Hydrogen: check the port the container exposes against the port `preview` serves on.

## Choosing

- **Supported shop with a reference Bridge?** Start with that Bridge as is, check its
  limitations above, fork only for missing features.
- **Other shop?** `fcecom-bridge-commons` + four service files; copy the closest
  reference (Shopify for GraphQL APIs, BigCommerce for REST with writes).
- **React / Remix storefront?** Copy the provider / page / slot / selector structure from
  the PWA Kit or Hydrogen reference.
- **Server-rendered shop?** `static.js` + your shop backend calling the Frontend API
  backend; the Spryker Yves reference shows it.
- **Backend:** start from the reference backend; configure CORS for your storefront origins and run
  one instance per tenant. Write your own only when you need a custom preview decider,
  transformers or a different runtime.
