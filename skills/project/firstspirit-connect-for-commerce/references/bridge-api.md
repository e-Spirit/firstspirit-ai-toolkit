# The Bridge: API contract, `fcecom-bridge-commons`, building your own

The Bridge is the only part that talks to the shop backend for FirstSpirit. It
implements the **Bridge API** so the CFC module can fill its reports and Data Access
Plugins, resolve storefront URLs and (optionally) create content pages in the shop.
It stores nothing.

Sources: How-To *Bridge* 26.4.0 `[odfs]`; the Bridge API spec, API version 3.3.1,
OpenAPI 3.1.0 (`openapi.yaml` in `fcecom-bridge-commons` — identical to the file the
published documentation serves — rendered as the
[Bridge API documentation](https://docs.e-spirit.com/ecom/fsconnect-com-api/FirstSpirit_Connect_for_Commerce_Bridge_API_EN.html)
and published on GitHub `e-Spirit/fcecom-bridge-commons` → `src/api/openapi.yaml`);
`fcecom-bridge-commons` 2.4.3 and the reference Bridges `[core]`.

---

## Four ways to get a Bridge (How-To *Bridge*)

| Option | What you do | You maintain |
|---|---|---|
| **Available Bridge** | run a reference Bridge (SAP Commerce Cloud, Salesforce B2C, Spryker, BigCommerce, Shopify) as is | operation only |
| **Customised Bridge** | fork a reference Bridge, add features | the fork |
| **Bridge commons** | `npm i fcecom-bridge-commons`, write only the shop-specific service functions | your services |
| **Self-implementation** | any technology, any host (stand-alone service, part of middleware or the shop backend) — implement the spec | everything |

FirstSpirit supports only the code it provides, not custom implementations. The Bridge is
the cheapest part to replace — as long as the **identifier** does not change.

## The contract

- **Base path** `/api` (spec `servers`). The module appends the paths below to the
  *Bridge API URL* configured in the project component, so a Bridge on commons is
  configured as `https://<host>/api`.
- **Auth:** HTTP Basic on every operation; the credentials are entered in the project
  component.
- **Paging:** `page` (integer, from 1). Responses carry **`X-Total`** (total items) and,
  on search endpoints, **`X-HasNext`** (boolean). The module reads `X-Total` `[core]`.
- **Language:** `lang` query parameter = the FirstSpirit project language abbreviation;
  map it to the shop locale in the Bridge.
- **Ids** must not contain commas, backslashes or whitespace — the `…/ids/{a,b,c}` paths
  split on commas.
- **Errors:** body `{"error": "…"}`; 400 bad request, 401 auth, 404, 500 shop backend not
  available, 501 not implemented.
- **Project header:** the spec declares an optional `X-FS-Project-UUID` request header
  on the GET and POST operations (not on PUT / DELETE `/content/{contentId}` or the HEAD
  probes); the module (3.17.x) sends `FS-Project-UUID` `[core]`. A Bridge that serves
  several projects should accept both names.

| Endpoint | Method | Parameters | 200 response | Used by |
|---|---|---|---|---|
| `/categories/` | GET | `parentId`, `q`, `lang`, `page` | `[{id, label}]` + `X-Total`, `X-HasNext` | category report (search, parent filter) |
| `/categories/ids/{categoryIds}` | GET | `lang` | `[{id, label}]` + `X-Total` (spec: `null` for an id that does not exist) | resolving referenced categories (DAP) |
| `/categories/ids` | HEAD | — | 200 / 404 | feature probe |
| `/categories/tree` | GET | `parentId`, `lang` | `[{id, label, children: [...]}]` + `X-Total` | category filter dropdowns in both reports |
| `/categories/tree` | HEAD | — | 200 / 404 | **404 hides the category filter** |
| `/products/` | GET | `categoryId`, `q`, `lang`, `page` | `[{id, label, extract, image, thumbnail}]` + `X-Total`, `X-HasNext` | product report |
| `/products/ids/{productIds}` | GET | `lang` | same items + `X-Total` | resolving referenced products |
| `/products/ids` | HEAD | — | 200 / 404 | feature probe |
| `/content/` | GET | `q`, `lang`, `page` | `[{id, label, extract}]` + `X-Total`, `X-HasNext` | content-pages report |
| `/content/` | HEAD | — | 200 / 404 | **404 hides the content report** |
| `/content/ids/{contentIds}` | GET | `lang` | same items + `X-Total` | resolving referenced content pages |
| `/content/` | POST | body `Content` | `{id}` | creating a shop content page from FirstSpirit |
| `/content/{contentId}` | PUT | body `Content` | spec: 201, 404 if unknown | `BridgeFsService.updateContent` |
| `/content/{contentId}` | DELETE | — | spec: 204, 404 if unknown | `BridgeFsService.deleteContent` |
| `/storefront-url` | GET | `type` (`product`·`category`·`content`, required), `id` (required), `lang` | `{url}` | opening an item in the storefront |
| `/lookup-url` | GET | `url` (required) | `{id, type, lang}` or `{}` | mapping a storefront URL to a shop object |

`Content` body: `{"label": {"<lang>": "…"}, "path": {"<lang>": "…"}, "template": "<page
template UID>", "pageUid": "<FirstSpirit page UID>", "released": <bool>}` — `label`,
`path` and `template` required; `released` "defines visibility of a page" (spec).

**Image fields:** `image` is shown in the report flyout (scaled down above 30vw),
`thumbnail` in the list (scaled down above 100×100) — spec descriptions.

**What *not* to return:** prices, stock and other fast-changing data. The data in
FirstSpirit is deliberately thin; the storefront fetches live values itself (How-To
*Bridge*).

**Optional groups** (How-To *Bridge*): *Content*, *Products*, *Categories* each back a
report and can be left out; *Mapping* (`/storefront-url`, `/lookup-url`) links FirstSpirit
pages and shop pages. Content write operations (`POST`/`PUT`/`DELETE`) are needed only if
FirstSpirit should create pages in the shop (project component: *Deactivate creation of
content pages via Bridge* off).

History that still bites (release notes): the old `/categories/{ids}` and
`/products/{ids}` paths and the `contentpages` endpoints are **removed** (use `…/ids/…` and
`/content`); since CFC 24.6.2 the category report needs `q` on `/categories/`
(Bridge 2.5.0+); since 24.11.0 `X-Total` is expected on `/categories/tree` and the ids
endpoints.

## Building on `fcecom-bridge-commons` `[core]`

`fcecom-bridge-commons` (npm, Apache-2.0, Node 18) contains the spec, the Express
server, routing, Basic auth, parameter validation, Swagger UI at `/docs` and the
controllers. You add one service module per controller.

```js
// server.js — the shape every reference Bridge uses
require('dotenv').config();
const path = require('path');
const { BridgeCore } = require('fcecom-bridge-commons');

BridgeCore({
  username: process.env.BRIDGE_AUTH_USERNAME,     // required
  password: process.env.BRIDGE_AUTH_PASSWORD,     // required
  servicesDir: path.join(process.cwd(), './src/service'),   // required
  port: process.env.PORT || 3000,                  // the Frontend API backend defaults to 3001: both run side by side locally
  logLevel: process.env.LOG_LEVEL,                 // DEBUG | INFO | WARNING | ERROR | NONE
  features: { contentPages: true, categoryTree: true },     // drive the HEAD probes
  useSsl: process.env.CONN_MODE === 'HTTPS',
  sslCert: process.env.SSL_CERT,
  sslKey: process.env.SSL_KEY,
});
```

`BridgeCore` returns `{ getAppInstance }` for adding your own middleware or routes.

**Service files** in `servicesDir` — the name must be `<Controller>Service.js`, or the
controller registers no routes (the Bridge log reports the missing service):

| File | Export (argument order as commons **calls** it) | Return |
|---|---|---|
| `CategoriesService.js` | `categoriesGet(parentId, q, lang, page)` | `{categories, total, hasNext}` |
| | `categoriesCategoryIdsGet(categoryIds[], lang)` | `{categories, total}` |
| | `categoryTreeGet(parentId, lang)` | `{categorytree, total}` — lower-case key |
| `ProductsService.js` | `productsGet(categoryId, q, lang, page)` | `{products, total, hasNext}` |
| | `productsProductIdsGet(productIds[], lang)` | `{products, total}` |
| `ContentService.js` | `contentGet(q, lang, page)` | `{content, total, hasNext}` |
| | `contentContentIdsGet(contentIds[], lang)` | `{content, total}` |
| | `contentPost(body)` | `{id}` |
| | `contentContentIdPut(contentId, body)` | anything |
| | `contentContentIdDelete(contentId)` | anything |
| `MappingService.js` | `lookupUrlGet(url)` | `{id, type, lang}` or `{}` |
| | `storefrontUrlGet(type, id, lang)` | `{url}` |

Commons turns `total` / `hasNext` into the `X-Total` / `X-HasNext` headers.

> **Trap — argument order.** The service names and argument orders above are the ones
> commons 2.4.3 calls; where the package README differs, follow the table. In particular **commons 2.4.3 changed `contentContentIdPut` from
> `(body, contentId)` to `(contentId, body)`** (2.4.2 and earlier: body first); a service still written as `(body, contentId)` receives them
> swapped `[core]`. Check a Bridge written for an older commons after the update, and test PUT
> through commons (an HTTP call), not by calling the service function directly.

**Errors** (exported from commons): throw `ParameterValidationError` → 400,
`BodyValidationError(message, { cause: [{ field, cause, code }] })` → 400 with field
errors, `ShopError` → 500, or reject with `{ status, data }` to pass a status through.
`ErrorCode` values the module understands in field errors: `TEMPLATE_NOT_MAPPED` (1020),
`FIELD_MUST_BE_UNIQUE` (1030), `FIELD_REQUIRED` (1040), `UNKNOWN` (0000).

**Helpers:** `getNumber`, `getString`, `getObject` (validation), `createLogger` /
`getLogger`.

**Behaviour of commons 2.4.3 to know** `[core]`, differing from the spec:

- HEAD `/categories/ids` and `/products/ids` always answer 200; HEAD `/categories/tree`
  and `/content` answer from `features.categoryTree` / `features.contentPages` — set them
  to what your services really implement.
- Responses default to 200, also for PUT and DELETE (spec: 201 / 204).
- A service file that exists but lacks a method answers **500**, not 501.
- Commons has **no caching**; cache in your services if the shop API is slow or
  rate-limited (the reference Bridges keep small in-memory maps for URL lookups).

## Building a Bridge — steps

1. Agree the **identifier** with the storefront team (SKU, product id, category id …).
2. `npm i fcecom-bridge-commons`; copy `server.js` and `.env` handling from a reference
   Bridge.
3. Implement the four service files; map shop objects to the minimal shapes; return
   `total`/`hasNext`; map FirstSpirit language abbreviations to shop locales (a
   `LanguageMap.json` or a `DEFAULT_LANG`, as the references do).
4. Implement `MappingService` if the storefront should open items or FirstSpirit should
   resolve storefront URLs — via the shop's routing API or URL patterns.
5. Make shop downtime an **error response**, never a hang — editing in FirstSpirit must
   keep working while the shop is down (How-To *Bridge*).
6. Test with Jest by mocking your HTTP client (the references' `*.spec.js` pattern), and
   in Swagger UI at `/docs`.
7. Deploy where the **FirstSpirit server** can reach it — FirstSpirit does not host Bridges.
   One container per tenant; `CONN_MODE=HTTPS` with a certificate.
8. Configure the project component (URL incl. `/api`, credentials) and run **Test
   connection** — it shows per-endpoint results, disabled features and deprecated
   endpoints.
9. Done when the ContentCreator reports show shop data — the end-to-end test the How-To
   names.

The reference Bridges, their environment variables and their limitations:
[reference-implementations.md](reference-implementations.md).
