# Frontend API: client, server, backend — integrating a storefront

The Frontend API connects a storefront to CaaS and the Navigation Service and brings
ContentCreator editing (OCM) into the storefront. Two npm packages, both Apache-2.0,
versioned in lockstep (1.9.0 at the time of writing):

| Package | Runs in | Job |
|---|---|---|
| `fcecom-frontend-api-client` | the storefront (browser) — npm bundle, or `static.js` for server-rendered shops | tells FirstSpirit which page is shown, fetches content through the backend, in preview loads OCM, adds **Add content** buttons, fires hooks |
| `fcecom-frontend-api-server` | your Node.js (≥ 18) backend | Express router that reads CaaS / Navigation Service (via `fsxa-api`), keeps the CaaS API keys server-side, decides preview vs release, verifies ShareView tokens |

The **Frontend API backend** (`fcecom-frontend-api-backend`, reference implementation)
is a ready Express service around the server package. Use it, fork it, or mount the
router in your own service.

Sources: [Frontend API documentation](https://docs.e-spirit.com/ecom/fsconnect-com-api/fsconnect-com-frontend-api/latest/)
1.9.0 `[odfs]` (with its TypeDoc references for client and server); package sources and
the reference backend `[core]`. For the full type definitions read the TypeDoc — this
file is the working map.

---

## Prerequisites in FirstSpirit (Frontend API *Getting started*)

- Modules: Connect for Commerce, CaaS Connect; a Bridge.
- Page templates with `id` and `type` fields —
  [firstspirit-module-and-project.md](firstspirit-module-and-project.md).
- Project component: **ContentCreator extension path empty, *Use ContentCreator
  Extension* off** — the client contains it.
- `CXT ContentCreator: Preview Configuration ProjectApp` → `CaaS Connect Preview
  Rendering Plugin`; `CaaS Connect Web App` installed in the ContentCreator web app.
- `CXT ContentCreator: Feature Configuration` → **disable `Preview: Create Section`**.
- ContentCreator's external preview URL = the storefront.

## Backend

### Reference backend (quickest)

```bash
git clone https://github.com/e-Spirit/fcecom-frontend-api-backend
cd fcecom-frontend-api-backend
npm i
# create config/local.yml (from config/example.yml) — git-ignored, never commit keys
npm start                       # default port 3001, base path /api (a Bridge on commons defaults to 3000)
```

Configuration is node-config YAML; every key also has an environment variable
(`config/custom-environment-variables.yml`) `[core]`:

| `core.…` key | Env var | Value / where to find it |
|---|---|---|
| `project.caasURL` | `CAAS_URL` | CaaS Connect project app |
| `project.projectID` | `PROJECT_ID` | project UUID (CaaS Connect project app) |
| `project.tenantID` | `TENANT_ID` | CaaS tenant |
| `project.apiKey.master` / `.preview` / `.release` | `MASTER_KEY` / `PREVIEW_KEY` / `RELEASE_KEY` | CaaS API keys; valid sets: master · master+release · master+preview · preview+release |
| `project.navigationServiceURL` | `NAVIGATION_SERVICE_URL` | Navigation Project Configuration; no trailing slash |
| `project.fields.id` / `.type` | `CUSTOM_FIELDS_ID` / `CUSTOM_FIELDS_TYPE` | only if renamed (server ≥ 1.5.0) |
| `project.shareView.secret` | `JWT_SECRET` | base64; = the CFC project component's ShareView secret |
| `project.removeUntranslatedSections` | (README: `REMOVE_UNTRANSLATED_SECTIONS`) | drop sections without content in the requested language |
| `project.remotes` | `MEDIA_ID`, `MEDIA_LOCALE` | `fsxa-api` remote projects, e.g. a media project |
| `fsServerOrigin` | `FS_SERVER_ORIGIN` | **origin of the ContentCreator server** — drives preview detection |
| `defaultLocale` | `DEFAULT_LOCALE` | e.g. `de_DE` |
| `logLevel` | `LOG_LEVEL` | 0 DEBUG … 4 NONE |

Server keys: `server.port` (`PORT`), `server.basePath` (`BASE_PATH`),
`server.ssl.*` (`USE_SSL`, `SSL_KEY_PATH`, `SSL_CERT_PATH`), `server.docs.*`
(`SERVE_DOCS`, `DOCS_BASE_PATH` — Swagger UI, off by default). `GET /` is a status page,
`GET /status` the same as JSON. `docker-compose.yml` shows one container per tenant.

> Configure CORS for your storefront origins before going live.

### Your own backend

```ts
import express from 'express';
import { getEcomEndpoints } from 'fcecom-frontend-api-server';

const app = express();
// add CORS for the storefront origin(s) here — the router does not
app.use('/api', getEcomEndpoints(coreConfig));   // coreConfig = the `core` object above
```

`getEcomEndpoints` validates the configuration, initialises preview and release
APIs and the CaaS change stream, and returns an `express.Router` — or `undefined` if
initialisation failed `[core]`.

### Endpoints the client calls (server API scheme)

| Method + path | Input | Returns |
|---|---|---|
| `GET /findPage` | `id`, `type`, `locale` | the shop-driven page (slots + sections) or `null` |
| `GET /findElement` | `fsPageId`, `locale` | a FirstSpirit-driven page |
| `GET /fetchNavigation` | `locale`, `initialPath` | Navigation Service data (`idMap`, `seoRouteMap`, `structure`, `pages`, `meta`) |
| `POST /fetchByFilter` | body: filters, `locale`, `page`, `pagesize`, `sort`, `normalized` … | CaaS query result |
| `GET /fetchProjectProperties` | `locale` | project settings |
| `GET /getAvailableLocales` | — | `string[]` |
| `GET /ispreview` | — | `{isPreview, isShareSession}` |
| `GET /caas-change-stream` | — | Server-Sent Events of CaaS changes (since 1.9.0) |

Any client that implements this scheme can replace the server package (How-To
*Storefront*); the OpenAPI file is published as *Server API scheme* in the docs.

### Preview vs release

The default **PreviewDecider** compares the origin ContentCreator frames the storefront
from with `fsServerOrigin`. A valid ShareView token also selects preview.
Everything else reads release `[core]`.

To apply your own criteria (session, network), register your own decider (Frontend API
*Custom Preview Decider*):

```ts
import { PreviewDecider, PreviewDeciderTemplate } from 'fcecom-frontend-api-server';

class MyDecider implements PreviewDeciderTemplate {
  async isPreview(req): Promise<boolean> { /* e.g. check a session or IP range */ }
}
PreviewDecider.registerDecider(new MyDecider());
```

### Server-side extension points

- **Data transformation** — post-process what an endpoint returns, one transformer per
  endpoint:
  `DataTransformer.registerTransformer(Transformer.FIND_PAGE, async (page) => ({ … }))`.
  Transformers exist for findPage, findElement, fetchNavigation, fetchByFilter,
  fetchProjectProperties, getAvailableLocales.
- **Raw CaaS access** — `new FSXARemoteApi(EcomConfig.getFSXAConfig().preview)` (or
  `.release`) gives a fully configured `fsxa-api` instance; needs `npm i fsxa-api`.
  `fsxa-api` itself: `firstspirit-headless`.

## Client

### Initialise once

```js
import { EcomApi, LogLevel } from 'fcecom-frontend-api-client';

const api = new EcomApi(
  'https://backend.example.com/api',   // backend base URL
  LogLevel.INFO,                        // DEBUG 0 … NONE 4, browser console, prefix "FCECOM API"
  3000                                  // optional: ms to wait for a CaaS change-stream event (default 3000)
);
api.setDefaultLocale('de_DE');
const isPreview = await api.init();     // true only inside ContentCreator (or a ShareView session)
```

Under SSR frameworks import the client **in the browser only** (dynamic import in an
effect, `ssr.noExternal` in Vite) — it needs `document` and `window`; outside a browser
`init()` resolves `false` `[core]`.

### Tell FirstSpirit which page is shown — `setPage`

Call on **every navigation**, with the page the storefront is showing:

```js
// shop-driven (product, category, shop content page)
await api.setPage({
  isFsDriven: false,
  id: product.id,               // the shop identifier = FirstSpirit `id` field
  type: 'product',              // product | category | content
  fsPageTemplate: 'product',    // page template UID used if the page has to be created
  displayNames: { EN: 'Shoe', DE: 'Schuh' },   // keys = FirstSpirit language abbreviations, upper case
  locale: 'en_GB',
  ensureExistence: true,        // create the FirstSpirit page if missing
});

// FirstSpirit-driven (exists only in FirstSpirit)
await api.setPage({ isFsDriven: true, fsPageId: caasDocumentId, locale: 'en_GB' });
```

**`setPage` does nothing outside preview** — it returns `null` immediately when OCM is
not loaded `[core]`. For rendering on the live site use `findPage` / `findElement`.
`setElement` is the deprecated predecessor.

### Fetch and render

```js
const page = await api.findPage({ id: product.id, type: 'product', locale: 'en_GB' });
const sections = EcomApi.extractSlotSections(page, 'sub_content');
```

```html
<div data-fcecom-slot-name="sub_content">
  <div data-preview-id="<section.previewId>"> … your component for section.sectionType … </div>
</div>
```

- `data-fcecom-slot-name` = the content area name in the page template. Empty slots get
  an **Add content** button in preview.
- `data-preview-id` on each section root makes it editable (blue frame, edit button).
- Map `section.sectionType` (the section template UID) to a storefront component;
  fall back to something visible for unknown types.
- `findPage` returns a **single item** (since 0.16.0); older examples use
  `.items[0]`.

Other reads: `fetchNavigation({ locale })` (menus and routes for FirstSpirit-driven
pages), `fetchByFilter({ filters, locale, page, pagesize, normalized })` with Mongo-style
operators (`$eq`, `$in`, `$and`, `$regex` …; filter on the CFC index fields
`page.formData.type.value`, `page.formData.id.value`, `locale.*` for speed),
`fetchProjectProperties({ locale })` (if it fails, release the project properties once),
`getAvailableLocales()`.

Write actions (preview only): `createPage({ id, type, fsPageTemplate, displayNames })`
(runs the module's *Create Reference Page* executable), `createSection({ pageId:
page.previewId, slotName })`, `addContentButton({ slotName, handleClick })` for a custom
button. `clear()` removes injected buttons.

### FirstSpirit-driven pages: routing

A catch-all route resolves the path through the navigation:
`seoRouteMap[path]` → page id → `idMap[id]` → `caasDocumentId` (and
`customData.pageTemplate` to choose the layout) → `findElement({ fsPageId:
caasDocumentId })`. Right after an editor creates a page the navigation may not have it
yet — the reference storefronts poll a few times with back-off `[core]`. Navigation
Service internals: `firstspirit-headless/references/navigation-service.md`.

### Built on TPP

The client's preview editing (the hooks below, `data-preview-id`, click-to-edit) is the headless preview
mechanism, ThirdPartyPreview with its `TPP_SNAP` API, wrapped for storefronts. What TPP is, its API, the
attributes and the hooks it calls are in `firstspirit-headless/references/preview-and-editing.md`; this skill only
covers what the Frontend API adds on top.

### Hooks — react to editing

`api.addHook(EcomHooks.X, fn)` / `api.removeHook(EcomHooks.X, fn)` (same function
instance). Every callback receives one object.

| Hook | When | Typical reaction |
|---|---|---|
| `CONTENT_CHANGED` | a section was edited (payload without resolved references) | re-fetch the page |
| `SECTION_CREATED` · `SECTION_CREATION_CANCELLED` | after **Add content** | re-fetch / close overlay |
| `RERENDER_VIEW` | ContentCreator asks for a re-render | re-fetch |
| `PAGE_CREATING` · `PAGE_CREATED` · `ENSURED_PAGE_EXISTS` · `PAGE_CREATION_FAILED` | page creation life cycle | overlay; navigate to the new page |
| `REQUEST_PREVIEW_ELEMENT` | editor navigated in ContentCreator (`previewId` = `<id>.<locale>`) | route the storefront there |
| `OPEN_STOREFRONT_URL` | editor clicked a report entry (`{id, type, url}`) | route to the product / category page |
| `PREVIEW_INITIALIZED` | OCM ready; payload `{ TPP_BROKER }` | custom buttons, dialogs, workflows (below) |
| `START_SHARED_PREVIEW` · `END_SHARED_PREVIEW` | ShareView session starts / ends | re-fetch |

Register editing hooks only when `init()` returned `true`; the reference storefronts
re-fetch the page on every navigation as well, so no cached version is shown.

**CaaS change stream (1.9.0):** before a re-render or a navigation after an edit, the
client waits for the matching CaaS change event from the backend's
`/caas-change-stream`, at most the constructor timeout. No code needed; if the preview
shows stale content, check that endpoint is reachable (Frontend API *Hooks*).

### Beyond the API — `TPP_BROKER`

`PREVIEW_INITIALIZED` hands over `TPP_BROKER`, a wrapper around OCM's `TPP_SNAP`:
`execute`, `getElementStatus`, `getPreviewElement`, `registerButton`, `showEditDialog`,
`showMetaDataDialog`, `showMessage`, `showQuestion`, `startWorkflow`, `processWorkflow`,
`moveSection`, `renderElement`, `triggerChange` `[core]`. The docs mark these examples
"not maintained". The `TPP_SNAP` API itself: `firstspirit-headless/references/preview-and-editing.md`.

### ShareView — preview outside ContentCreator

Share unreleased content by link, without a ContentCreator login (CFC 25.2.0, Frontend
API 1.4.0):

1. Generate a secret in the CFC project component (*ShareView* tab); set the same value
   as `core.project.shareView.secret` (base64) in the backend.
2. In preview: `await api.getShareViewLink({ id, type, lifetimeMs })` (one shop-driven
   page), `{ isFsDriven: true, fsPageId, lifetimeMs }` (one FirstSpirit page) or
   `{ universalAllow: true, lifetimeMs }` (all pages). The module issues an
   encrypted, signed token; the call returns the current URL with the token as a query
   parameter.
3. The recipient's client keeps the token, sends it with every request; the backend
   decrypts it with the secret and serves preview content for the allowed pages
   (navigation always).

Token lifetime "several hours to several days" is the docs' suggestion.

### Static (server-rendered) shops — `static.js`

```html
<body data-fs-page-id="1234" data-fs-page-type="product" data-fs-page-template="product"
      data-fs-name-en="Shoe" data-fs-name-de="Schuh">
  …
  <div data-fcecom-slot-name="stage"> … </div>
  <script src="https://unpkg.com/fcecom-frontend-api-client@<version>/dist/static.js"
          data-fs-base-url="https://backend.example.com/api" data-fs-log-level="1"></script>
</body>
```

The script only drives editing; the shop server fetches content from the backend itself.
Hooks: `FCECOM.addHook()` / `FCECOM.removeHook()`. Without hooks: report clicks navigate,
content changes and new sections **reload the page**. Pin a version instead of `@latest`.

## Making ContentCreator show the storefront

- The storefront must allow framing by the ContentCreator origin: CSP `frame-ancestors`
  (or no `X-Frame-Options: DENY`). The reference storefronts also list the FirstSpirit and
  media hosts in `script-src`, `img-src` and the backend in `connect-src` `[core]`.
- Serve the storefront over HTTPS in development too; the reference storefronts run
  behind a local TLS proxy `[core]`.
- If `init()` returns `false` inside ContentCreator: the referrer did not reach the
  backend (referrer policy) or does not match `fsServerOrigin`.

## Versions that changed integrations (release notes / changelogs)

| Version | Change |
|---|---|
| 1.9.0 (CFC 26.4.0) | CaaS change stream; third constructor argument |
| 1.7.0 / 1.6.0 | `fetchByFilter` / `getAvailableLocales` |
| 1.5.0 | custom `id`/`type` field names |
| 1.4.0 | ShareView |
| 1.0.0 (CFC 24.5.0) | GA; requires OCM 3.0 setup (Preview Rendering Plugin, *Create Section* disabled) |
| 0.18.0 | `setPage` replaces `setElement` |
| 0.16.0 | `findPage` returns one item |
| backend 2.0.0 | ES modules; server ≥ 0.19.0 |
