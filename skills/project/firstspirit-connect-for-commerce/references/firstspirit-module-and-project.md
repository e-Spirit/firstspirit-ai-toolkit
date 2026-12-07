# The FirstSpirit side: module, project component, templates, executables

Everything a FirstSpirit developer sets up or calls: what the CFC module installs, its
configuration, the template contract, the Data Access Plugins, the executables and the
Java service for the Bridge.

Sources: Getting Started, Server administrators manual, How-To *Page creation* and
*Use API*, all 26.4.0 `[odfs]`; module source `fcecom-fsm` 3.17.x `[core]`.

> **Version note.** CFC releases are numbered by FirstSpirit release (26.4.0 needs
> FirstSpirit 2026-4 / 5.2.260408, Java 21, CaaS Connect 3.92.1 — release notes). The
> module itself has its own version line (3.17.x); the release notes list which component
> versions a CFC release contains.

---

## Installation (Server administrators manual)

**Modules** (ServerManager → Server properties → Modules), each with *All rights*:

| File | When |
|---|---|
| `connect-for-commerce-module-<VERSION>.fsm` | always |
| `caas-connect-<VERSION>.fsm` | always |
| `navigation-service-fsm-<VERSION>.fsm` | when FirstSpirit-driven pages / navigation are used |
| `basicworkflows-fsm-<VERSION>.fsm` | with the reference project |
| `youtube-dap-integration-…fsm`, `interactive-video-…fsm` | only for the Interactive Video section |

Restart the FirstSpirit server once after installing, and after every module update.
The delivery contains only the CFC module; the others come from Technical Support. On
the Cloud, FirstSpirit installs and updates the module (FAQ).

**Web components** (Server properties → Web applications → *ContentCreator* tab, then
install on the active web server): `FirstSpirit Connect for Commerce - Web Application
Component`, `CaaS Connect Web App`, plus `BasicWorkflows_ContentCreator_Library` and the
Interactive Video web apps when used.

**Project:** import `fs-connect-reference-project-<VERSION>.tar.gz`, or use your own
project (see the template contract below). The reference project defines the external
groups `Editors`, `ChiefEditors`, `ProjectAdmins` — usable only with an LDAP connection.

**ContentCreator settings** (Project properties → ContentCreator):
- **External preview URL** = the storefront URL that serves preview content.
- With BasicWorkflows: select the `BasicWorkflows` status provider.
- **OCM 3.0** (since CFC 24.1.1 / Frontend API 1.0.0): configure the project components
  `CXT ContentCreator: Feature Configuration ProjectApp` and `CXT ContentCreator: Preview
  Configuration ProjectApp`; select the `CaaS Connect Preview Rendering Plugin`; **disable
  `Preview: Create Section`** — the Frontend API adds its own button (Frontend API
  *Getting started*). The reference project ships this configuration; Getting Started
  says to change it only after consulting Technical Support.

## What the module contains `[core]`

All component names start with `FirstSpirit Connect for Commerce - `. They are the
strings you call or reference; the Java classes behind them are not a published API (the
GitHub copy of the module is meant to be forked with renamed packages).

| Component | Type | Used by |
|---|---|---|
| `Project Configuration` | project app | ServerManager configuration (below) |
| `Web Application Component` | web app | icons for reports; add to ContentCreator (and Preview) |
| `Client Resource Plugin` | ContentCreator plugin | loads the ContentCreator extension script (for storefronts without the Frontend API), only if enabled |
| `Products Data Access Plugin`, `Categories Data Access Plugin`, `ContentPages Data Access Plugin` | DAPs | reports + `FS_INDEX` sources |
| `Create Reference Page`, `Bulk Create Product Pages`, `Bulk Create Category Pages`, `Preview Message Receiver`, `Test Bridge Connection` | executables | TPP, scripts, schedules (below) |
| Services `Bridge`, `Caas`, `Configuration` | server services | the Java entry point `ServiceFactory` (below) |

On install/update the project app also creates the CFC **CaaS index**; CaaS Connect
must be installed for it.

## Project component configuration

ServerManager → Project properties → Project components →
`FirstSpirit Connect for Commerce - Project Configuration`.

| Tab | Setting | Notes |
|---|---|---|
| **General** | ContentCreator Extension (URL of the script) · *Use ContentCreator Extension* | **Off and empty when you use the Frontend API** — the client contains the same functions. Only for a custom frontend without the Frontend API. Missing URL with the switch on → error 3050 |
| | *Deactivate creation of content pages via Bridge* | Off: creating a FirstSpirit content page also `POST`s a content page to the shop through the Bridge — only wanted when the shop must mirror the page structure. On: content pages exist in FirstSpirit only |
| **Bridge** | Bridge API URL · user name · password · **Test connection** | HTTP Basic auth. The module appends `/categories/…`, `/products/…` etc. to this URL as is. The Bridge API spec and every Bridge built on `fcecom-bridge-commons` serve under **`/api`**, so for those the URL ends in `/api` (e.g. `https://bridge.example.com/api`). The path is free since CFC 23.11.1 for Bridges hosted elsewhere `[core]` |
| **Reports** | category levels in the category report / product report | depth of the category filter; default `3` |
| **Cache** | size (default 100 entries `[core]`) · max age `DD:HH:MM:SS` (default 5 min) | balance memory vs. freshness and Bridge load; invalid input resets; applied immediately, existing entries expire on next request. Reports also have an *Invalidate cache* item |
| **Form Fields** | Shop ID field (default `id`) · Page Type field (default `type`) | see *Renaming* in [troubleshooting.md](troubleshooting.md). **Saving this tab creates a CaaS index**, even when unchanged |
| **ShareView** | JWT secret · generate · copy · show | must equal the Frontend API server's `core.project.shareView.secret`. Close all ContentCreator tabs after changing it |

Every Bridge request carries `Accept: application/json` and a project-UUID header (since
CFC 24.9.0), so one Bridge can tell projects apart. The module (3.17.x) sends it as
**`FS-Project-UUID`**; the Bridge API spec names it `X-FS-Project-UUID`. A Bridge that
needs it accepts both `[core]`.

## The template contract

**Page template UIDs carry meaning** (Getting Started; the module maps the template UID to
the type `[core]`):

- UID **`product`** → product detail pages, UID **`category`** → category pages.
- Any other UID → content page. Several content-page templates are fine.

**Every** such page template has two string text inputs the module reads and writes:

```xml
<CMS_INPUT_TEXT name="id" hFill="yes" hidden="yes" singleLine="no" useLanguages="no">
  <LANGINFOS><LANGINFO lang="*" label="id"/></LANGINFOS>
</CMS_INPUT_TEXT>
<CMS_INPUT_TEXT name="type" hFill="yes" hidden="yes" preset="copy" singleLine="no" useLanguages="no">
  <LANGINFOS><LANGINFO lang="*" label="type"/></LANGINFOS>
</CMS_INPUT_TEXT>
```

(Getting Started.) The reference project instead keeps them visible inside a
`CMS_GROUP name="technical"` that a rule shows only to administrators — see
[reference-implementations.md](reference-implementations.md#reference-project--what-is-in-it-core).

- `id` = the shop's identifier; `type` = `product` · `category` · `content`.
- Hide both; give `type` a **default value** per template so new pages carry it.
- Pages without the fields are ignored by CFC `[core]`.
- Field names configurable (Form Fields tab) — then *all* parts must follow.

**Content areas** of the page template = slot names in the storefront
(`data-fcecom-slot-name`). Reference project: homepage and content page `stage`,
`content`; category and product page `stage`, `sup_content`, `sub_content`; landing page
`stage`, `left_content`, `right_content`, `content`, `sub_content`.

**Languages:** project language abbreviations must match the shop's (case-insensitive).
The reference project has `DE` and `EN`; replace them with e.g. `en_GB` if the shop uses
locale codes.

**Where the module creates pages** `[core]`: product and category pages under PageStore
folders `_products` / `_categories` (display names `[products]` / `[categories]`), with
matching invisible SiteStore folders kept out of the sitemap; bulk-creation subfolders get
the prefix `p_` / `c_`. Content pages at the store roots.

## Data Access Plugins and reports

Three DAPs, each backing a **ContentCreator report** and usable as an `FS_INDEX` source:

```xml
<FS_INDEX name="st_product" height="1" useLanguages="no">
  <LANGINFOS><LANGINFO lang="*" label=""/></LANGINFOS>
  <SOURCE name="FirstSpirit Connect for Commerce/FirstSpirit Connect for Commerce - Products Data Access Plugin"/>
</FS_INDEX>
```

Swap the last part for `… - Categories Data Access Plugin` or
`… - ContentPages Data Access Plugin`. How to read an `FS_INDEX` value in a template
(CFC records expose `.entity.<field>`) is in
`firstspirit-templating-reference/references/datatypes.md`.

Report behaviour `[core]`:

- Shown only if the project app is added to the project; the content report only if the
  Bridge answers `HEAD /content` with 2xx.
- Products: text search + category filter (from `/categories/tree`, if the Bridge has it).
  Categories: text search + parent filter; item action *Show products* opens the product
  report filtered by that category. Content: text search.
- Pagination 1-based, total from the Bridge's `x-total` header.
- An entry gets a **"managed" icon** when a FirstSpirit page with that id and type exists.
- Clicking an entry opens it in the storefront (`OPEN_STOREFRONT_URL` hook).

Which Bridge endpoint each report calls: [bridge-api.md](bridge-api.md).

## Executables

Called by **component name**. From the storefront through OCM:
`TPP_SNAP.execute('class:<name>', params)`. From a script or schedule:
`ModuleAgent.getTypeForName(<name>, Executable.class).newInstance().execute(params…)` —
general mechanics in `firstspirit-scripting`. In a schedule entry script,
`#!executable-class` + name on the next line runs it with the context supplied.

| Name (prefix `FirstSpirit Connect for Commerce - `) | Parameters | Use |
|---|---|---|
| `Create Reference Page` | `id`, `fsPageTemplate`, `type` (all required), `displayNames` (map, optional) | create one shop-driven page. Missing display names → `<type>_<id>`. Returns JSON `{"success": …, "error": {"code", "cause"}}` `[core]`. The Frontend API's `createPage` calls this |
| `Bulk Create Product Pages` | `context`; `bulk_product_page_creation_template` (required); `…_subcategory`; `…_subfolder`; `…_release` (`"true"`) | one page per product (optionally of one category); existing pages skipped `[core]` |
| `Bulk Create Category Pages` | same with `bulk_category_page_creation_*` | one page per subcategory |
| `Preview Message Receiver` | `topic` = `requestedPreviewElement` + `pageRefId`, `language` | keeps ContentCreator navigation and storefront in step; creates the shop content page through the Bridge unless disabled. The Frontend API calls it on every preview-element request; call it yourself only **without** the Frontend API (`TPP_SNAP.onRequestPreviewElement` handler — How-To *Page creation*) |
| `Test Bridge Connection` | see [troubleshooting.md](troubleshooting.md) | scheduled connection test |

Call them by the component names above.

Bulk creation from BeanShell (How-To *Page creation*):

```java
import de.espirit.firstspirit.access.*;
import de.espirit.firstspirit.access.script.Executable;

parameters = new HashMap();
parameters.put("context", context);
parameters.put("bulk_product_page_creation_template", "product");
parameters.put("bulk_product_page_creation_subcategory", "smart-tvs");
parameters.put("bulk_product_page_creation_subfolder", "smart_tvs");   // reference-name rules
parameters.put("bulk_product_page_creation_release", "true");
context.requireSpecialist(ModuleAgent.TYPE)
    .getTypeForName("FirstSpirit Connect for Commerce - Bulk Create Product Pages", Executable.class)
    .newInstance()
    .execute(parameters, null, null);
```

## Calling the Bridge from FirstSpirit code — `BridgeFsService`

`ServiceFactory.getBridgeService(context)` returns the module's Bridge service (How-To
*Use API*). Packages: `com.crownpeak.firstspirit.ecom.connect.module.ServiceFactory`,
`com.crownpeak.firstspirit.ecom.connect.bridge.EcomElementDTO` `[core]`. The public GitHub
copy shows the same interface under the placeholder package `to.be.renamed.bridge`.

Methods (How-To *Use API*): `getCategories`, `findCategories`, `getCategoriesTree`,
`hasCategoryTree`, `getProducts`, `findProducts`, `hasContent`, `getContent`,
`findContent`, `createContent`, `updateContent`, `deleteContent`, `getStoreFrontUrl`,
`resolveStoreFrontUrl`. The How-To gives the method names only; read the
parameter lists in the interface in the public module repository.

```java
import com.crownpeak.firstspirit.ecom.connect.module.ServiceFactory;
import com.crownpeak.firstspirit.ecom.connect.bridge.EcomElementDTO;

Map labels = new HashMap(); labels.put("en", "mynewpage");
Map paths  = new HashMap(); paths.put("en", "/mynewpage");
// template UID, released, FirstSpirit page UID, labels per language, paths per language
EcomElementDTO data = new EcomElementDTO("content", false, "myNewPageUID", labels, paths);
bridge = ServiceFactory.getBridgeService(context);
String id = bridge.createContent(data);     // → POST /content
bridge.updateContent(id, data);              // → PUT /content/{id}
bridge.deleteContent(id);                    // → DELETE /content/{id}
```

Typical home: a workflow step or schedule that mirrors FirstSpirit content pages into the
shop. The module itself only calls `createContent` `[core]`.

## Forking the module (reference use)

The GitHub copy of the module is published so customers can build their own module from
it (its README, `[core]`). If you fork: rename the packages, and note that **every**
component name is derived from the module name — changing the module name changes every
`class:` string and every DAP `SOURCE`, in templates and in the Frontend API client.
Packaging a module in general: `firstspirit-module-development`.
