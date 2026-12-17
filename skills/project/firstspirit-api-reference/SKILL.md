---
name: firstspirit-api-reference
description: >-
  Concrete lookup reference for the FirstSpirit Java Access API object model: the
  store trees and their interfaces (StoreElement/IDProvider, Page, Body, Section,
  Content2, Dataset, PageRef, Media, PageTemplate/SectionTemplate/…), UID types
  and Store types, the SpecialistsBroker and its agents (StoreAgent, QueryAgent,
  LanguageAgent, ProjectAgent, OperationAgent, …), value objects (FormData,
  Language, TemplateSet, Entity), and the QueryAgent search syntax. Use this skill
  whenever you need to know which interface an object has, how the stores nest,
  which agent yields a store or service, how to load an element by UID, or how to
  write an fs query — for example "what interface is a section", "how do I get the
  PageStore", "which UidType for a media", or "fs query to find an element by
  uid", or a module's own API (ContentCreator, Collaboration, Multisite Management). Pair with firstspirit-scripting (how to run code + the script contexts)
  and firstspirit-module-development (how to package it).
metadata:
  source-commit: "1923994"
  published: "2026-12-17"
  toolkit-version: "0.11.0"
---

> **Beta.** Early public release. Feedback welcome; behaviour and structure may change.

# FirstSpirit Access API reference

Fast, factual lookup for the **FirstSpirit Java Access API object model** — the
"nouns" you read and manipulate from scripts (`firstspirit-scripting`) and modules
(`firstspirit-module-development`). Where those skills cover *how you run code*,
this skill answers *what objects exist, how they relate, and how you reach them*.

This is a compact orientation layer distilled from the FirstSpirit Access API: enough to
find the right interface and the right agent, not a course. For the exhaustive 146-package
Javadoc, defer to the public Access API Javadoc.

## Public API only

Scripts and modules access FirstSpirit through the **public API**
(`de.espirit.firstspirit.access.*`, `de.espirit.firstspirit.agency.*`, …). Classes
and methods **not** in the public API carry no support guarantee — they may change
or vanish without notice. Only use documented, public types.

FirstSpirit exposes **one public Access API** (Java) — the historical "Access API
vs Developer API" split no longer applies. Per the ODFS *API documentation* page,
deprecated elements are marked `@Deprecated` (and listed in the release notes),
then removed **no earlier than six additional releases**; `@ApiStatus.Experimental`
marks provisional additions that may change as early as the next release. Check the
release notes when changing versions. Source:
`docs.e-spirit.com/odfs/template-develo/firstspirit-api/api-documentati/`.

## How to use this skill

- **Look up, don't lecture.** Give the interface, method, UID type, agent, or
  query — then stop. Point into `references/` for the full catalogue.
- **State vs release matters.** Most store access takes a `boolean release`
  (`false` = current/edit state, `true` = released state). Name which you mean.
- **Not every `IDProvider` can be released.** `release()`, `isReleased()` and `getReleaseStatus()` sit on
  `IDProvider` `[jar]`, so every store element type shows them, templates included
  (`TemplateStoreElement extends IDProvider` `[jar]`). **Nothing in the TemplateStore can be released**
  (templates of every kind, scripts, schemas `[observed]`; the REST API has no release action for templates). Do not call
  `release()` on a TemplateStore element or promise a "released template"; guard any generic release code with
  `isReleaseSupported()` `[javadoc]`. Template store content moves between projects by transport or Git.
- **Reach objects through agents, never `new`.** Obtain stores and services from
  the `SpecialistsBroker` via `requireSpecialist(...)`. See
  [references/agents.md](references/agents.md).
- **Defer.** Script contexts / BeanShell → `firstspirit-scripting`. Module
  packaging & component types → `firstspirit-module-development`. Template
  language & GOM → `firstspirit-templating-reference`.

## Quick answers

- **Almost every store node is an `IDProvider`** (extends `StoreElement`): `getId()`,
  `getUid()`/`getUidType()`/`hasUid()`, `getName()`, `getParent()`,
  `getChildren(...)`, `getStore()`, plus `setLock`/`save`/`revert`. The exceptions are plain
  `StoreElement`s with none of the id/uid/revert methods: `Picture` and `File` (via
  `MediaElement`), `PictureResolution`, `DocLink`, `TemplateBody` `[jar]`.
- **Get a store:** `broker.requireSpecialist(StoreAgent.TYPE).getStore(Store.Type.PAGESTORE, false)`.
- **Load by UID:** `broker.requireSpecialist(StoreElementAgent.TYPE).loadStoreElement("uid", IDProvider.UidType.PAGESTORE, false)`.
- **Search:** `broker.requireSpecialist(QueryAgent.TYPE).answer("fs.uid = my_uid", null)`.
- **The six stores:** Page content (PageStore), Site structure (SiteStore), Media
  (MediaStore), Data sources (ContentStore), Global settings (GlobalStore),
  Templates (TemplateStore). See the object-model diagram in
  [references/object-model.md](references/object-model.md).

## References

Loaded on demand — read the file that matches the question.

| File | Covers | Read when |
| --- | --- | --- |
| [references/object-model.md](references/object-model.md) | The six store trees → their interfaces (the "FirstSpirit objects" map), `StoreElement`/`IDProvider` common methods, `Store.Type`, `IDProvider.UidType`, lock/save/revert | You need to know an element's interface, how the trees nest, or the right UID/Store type |
| [references/stores.md](references/stores.md) | Per store: root element, the key element interfaces and their most-used methods (Page/Body/Section, Content2/Dataset, PageRef/DocumentGroup, Media, the Template interfaces, GCA) | You need methods on a specific element type |
| [references/agents.md](references/agents.md) | `SpecialistsBroker` (`requireSpecialist`/`requestSpecialist`) and the agent catalogue — StoreAgent, StoreElementAgent, QueryAgent, LanguageAgent, ProjectAgent, OperationAgent, ImageAgent, RenderingAgent, Url/PreviewUrlAgent, ModuleAdminAgent, … | You need to reach a store/service/operation and don't know which agent |
| [references/values-and-data.md](references/values-and-data.md) | Value objects: `FormData`/`FormField`, `Language`/master language, `TemplateSet`, Content-Store `Dataset`/`Entity`/`EntityType`, editor values | You need to read/write field values, languages, or dataset content |
| [references/querying.md](references/querying.md) | `QueryAgent` usage and the FirstSpirit query (`fs.*`) syntax with worked examples | You need to search the repository from code |
| [references/references.md](references/references.md) | `ReferenceEntry` and the reference graph: `getOutgoingReferences()` / `getIncomingReferences()` / `hasIncomingReferences()` on every `StoreElement`, the nullable-`Set` and deprecated-namesake traps, the type constants, `isBroken()` semantics, and the "all media on a page and its sections" recipe | You need to know what an element points at, what points at it, or which references are broken |
| [references/module-apis.md](references/module-apis.md) | The online Javadoc of the module APIs (ContentCreator Java and JavaScript, Collaboration, Multisite Management) and the Multisite Management API's agents and types | You need a module's API, not the core's: "where is the Javadoc for the ContentCreator plug-in API", "bundles and subscriptions in Multisite Management" |

Visual: [assets/firstspirit-object-model.md](assets/firstspirit-object-model.md)
— the six store trees mapped to their interfaces (text trees + element index).

---

*Sources: the FirstSpirit Access API Javadoc; the object and
context maps in `assets/` are text renderings of the classic "FirstSpirit Objects" and
"FirstSpirit Contexts" overview diagrams.*

<!-- feedback-footer:v1 -->

## Feedback

Found something wrong, unclear, or missing? **Tell me in the chat — I'll log it for you**
(no form to fill). To report it yourself, open an issue on
this skill's repository.
