# Release Notes

## 0.11.0 — 2026-12-17

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 1923994 (beta)
- `firstspirit-templating-reference` @ 1923994 (beta)
- `firstspirit-scripting` @ 1923994 (beta)
- `firstspirit-rest-api` @ 1923994 (beta)
- `firstspirit-external-sync-export` @ 1923994 (beta)
- `firstspirit-operations` @ 1923994 (beta)
- `firstspirit-contentcreator-extensions` @ 1923994 (beta)
- `firstspirit-template-design` @ 1923994 (beta)
- `firstspirit-cloud` @ 1923994 (beta)
- `firstspirit-headless` @ 1923994 (beta)
- `firstspirit-module-development` @ 1923994 (beta)
- `firstspirit-ai-suite` @ 1923994 (beta)
- `firstspirit-smartsearch` @ 1923994 (beta)
- `firstspirit-collaboration` @ 1923994 (beta)
- `firstspirit-technical-product-knowledge` @ 1923994 (beta)
- `firstspirit-technical-tone-of-voice` @ 1923994 (beta)
- `firstspirit-workflow-development` @ 1923994 (beta)
- `firstspirit-installation` @ 1923994 (beta)
- `firstspirit-configuration` @ 1923994 (beta)
- `firstspirit-caastomize` @ 1923994 (beta)
- `firstspirit-connect-for-commerce` @ 1923994 (beta)

Changes:

- **Connection file: one reader, password from the system's password store.** `firstspirit-rest-api`, `firstspirit-external-sync-export` and `firstspirit-configuration` ship the same `fs-connection.sh` (byte-identical copies, so each skill still works alone). It reads the connection file as plain `KEY=VALUE` lines and never runs it as shell; values already in the environment win. New: `FS_PASSWORD_SOURCE='keychain:NAME'` takes the password from the macOS Keychain or, on Linux, from the Secret Service through `secret-tool`, so it need not stand in the file; a non-empty `FS_PASSWORD` still wins. `fs-rest.sh`, `smoke-test.sh`, the table-template helper, `fs-cli-export.sh` and `permissions.py` use the reader in place of their own parsers. A password with special characters (an umlaut, a quote, a backslash) is read correctly from the Keychain. Tested on macOS with a throwaway keychain entry and a local stand-in server; the Linux branch is not run on a Linux machine, and there is no Windows store support.
- **`firstspirit-rest-api`: schemas, tables and table templates over REST** (REST module 0.0.34-beta). New reference `content-schemas.md`, written from the module's OpenAPI document and one end-to-end write run (schema, tables with a relation, table template with form, mapping and channel source, data source, dataset): what a `PUT` on a table refuses, that a `PATCH` to an unmapped editor answers 200 and stores nothing, which deletes are not offered. The script route for table templates stays for older module versions. Also: critical rule 1 has an exception for rich text that holds a list (rebuild, do not write back), `ensureAccessibility` releases the unreleased parent chain, a failed release answers 200 with status `failure`, page reference settings, loading many pages in sequence, and a list of what REST does not offer.
- **`firstspirit-templating-reference`**: new page for the `MenuGroup` header function (from the documentation, FirstSpirit 2026.13; four behaviours it does not settle are marked `[verify]`). Additions to Navigation, PageGroup on a page in no group, untranslated pages and the stop idiom, Site Store facts in the system objects.
- **`firstspirit-template-design`**: the header belongs in the template that reads it, Site Store structure is designed with the templates, a missing translation is a decision, the preview is not the check; cutting an artifact and output conventions extended.
- **`firstspirit-scripting`**: new reference `url-registry-and-schedules.md` (stored URLs, why a path does not change after the URL factory changed, schedule settings by script); a call to a method that does not exist answers 500 and cannot be caught in the script.
- **`firstspirit-module-development`**: new reference `security-hardening.md`, a checklist for authors and reviewers (project-local scope, authorisation of caller-supplied ids, secrets, outbound requests, limits and timeouts, test components, web endpoints, SBOM and scans). It is design guidance and states no product fact. Also: `UrlFactory` and the URL registry, a project setting inside a factory, writing the build stamp into the jar.
- **`firstspirit-api-reference`**: new reference `module-apis.md`, where the Javadoc of the module APIs is online (ContentCreator, Collaboration, Multisite Management) and what Multisite Management offers, from the overview and package pages. `firstspirit-contentcreator-extensions` and `firstspirit-collaboration` link the same Javadoc.
- **`firstspirit-external-sync-export`** and **`firstspirit-cloud`**: `projectproperty:ALL` also exports the configuration of project apps and server-wide services; read the export before it goes into a repository.
- **Module release notes** worked in: CaaS Connect up to 3.106.1 (the focus of a picture as S3 metadata, the extra permission with SSE-KMS) in `firstspirit-installation` and `firstspirit-headless`, CaaS Platform 21.9.2 and BasicWorkflows 1.6.4 (fixes, no manual step), SmartSearch Connect 1.15.5 (what the partial-generation script needs) in `firstspirit-smartsearch`.
- `firstspirit-connect-for-commerce`: the Cloud-only statement carries its source; the two default ports are named side by side.
- The evidence tags (`[jar]`, `[odfs]`, `[observed]`, `[verify]`) stay in the text. All other skills are restamped without content changes.


## 0.10.0 — 2026-12-07

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ fb4dffe (beta)
- `firstspirit-templating-reference` @ fb4dffe (beta)
- `firstspirit-scripting` @ fb4dffe (beta)
- `firstspirit-rest-api` @ fb4dffe (beta)
- `firstspirit-external-sync-export` @ fb4dffe (beta)
- `firstspirit-operations` @ fb4dffe (beta)
- `firstspirit-contentcreator-extensions` @ fb4dffe (beta)
- `firstspirit-template-design` @ fb4dffe (beta)
- `firstspirit-cloud` @ fb4dffe (beta)
- `firstspirit-headless` @ fb4dffe (beta)
- `firstspirit-module-development` @ fb4dffe (beta)
- `firstspirit-ai-suite` @ fb4dffe (beta)
- `firstspirit-smartsearch` @ fb4dffe (beta)
- `firstspirit-collaboration` @ fb4dffe (beta)
- `firstspirit-technical-product-knowledge` @ fb4dffe (beta)
- `firstspirit-technical-tone-of-voice` @ fb4dffe (beta)
- `firstspirit-workflow-development` @ fb4dffe (beta)
- `firstspirit-installation` @ fb4dffe (beta)
- `firstspirit-configuration` @ fb4dffe (beta)
- `firstspirit-caastomize` @ fb4dffe (beta)
- `firstspirit-connect-for-commerce` @ fb4dffe (beta)

Changes:

- **New: `firstspirit-connect-for-commerce`** (beta). FirstSpirit Connect for Commerce: shop-driven and FirstSpirit-driven pages, the module and its project configuration, the Bridge API and building a Bridge on `fcecom-bridge-commons`, the Frontend API (backend, client, preview and release, ShareView), the public reference implementations and what to take from each, error codes and symptoms. Written from the public documentation (26.4.0, Frontend API 1.9.0) and the public repositories; nothing in it was run against a live system. Pointers to it from other skills are real links now.
- **FirstSpirit 2026.13** (release notes) worked into seven skills. `firstspirit-external-sync-export`: `fs-cli download` needs server 2026.11 or later, the changed `-rf` behaviour, the order of FS_INDEX entries in an export. `firstspirit-installation`: a section of changes to check when updating (reserved URL paths and their maximum age, the user name attribute with OIDC, embedded Tomcat, bundled Java), MicroApps connecting through sockets. `firstspirit-cloud`: the OIDC user name attribute. `firstspirit-workflow-development`: rules during a server-side release. `firstspirit-ai-suite`: the Content Assistant on the whole page, the Azure deployment path. `firstspirit-module-development`: the Gradle plugin fix for gadgets. `firstspirit-technical-product-knowledge`: current version.
- **Module release notes** worked in. `firstspirit-installation`: CaaS Platform 21.5.0 to 21.9.0 (MongoDB version, external secrets, Gateway API, JSON logging), CaaS Connect up to 3.105.8, Navigation Service 5.2.23, BasicWorkflows 1.6.3 (the AI review is no longer beta). `firstspirit-smartsearch`: SmartSearch 5.14 (Solr version required, the request size limit and its 413, DOMTABLE content), SmartSearch Connect 1.15.3. `firstspirit-headless`: CaaS query parameters bound to variables, the changed answer to an invalid `notify_when`, the server ping.
- **From field feedback**, each item checked against the runtime jar before it went in. `firstspirit-api-reference`: three structural writes that have no REST route (move a child, display name and visibility of a navigation folder, allow a section template in a page template body). `firstspirit-scripting`: `Page.getBody(String)` does not exist, `getBodyByName(String)` does. `firstspirit-workflow-development`: a hand-over check for automatic activity scripts (every branch ends in a transition, the transition is permitted for the intended group). `firstspirit-contentcreator-extensions`: what the body of a script run over REST contains.
- All other skills are restamped without content changes.


## 0.9.0 — 2026-11-30

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 6c79583 (beta)
- `firstspirit-templating-reference` @ 6c79583 (beta)
- `firstspirit-scripting` @ 6c79583 (beta)
- `firstspirit-rest-api` @ 6c79583 (beta)
- `firstspirit-external-sync-export` @ 6c79583 (beta)
- `firstspirit-operations` @ 6c79583 (beta)
- `firstspirit-contentcreator-extensions` @ 6c79583 (beta)
- `firstspirit-template-design` @ 6c79583 (beta)
- `firstspirit-cloud` @ 6c79583 (beta)
- `firstspirit-headless` @ 6c79583 (beta)
- `firstspirit-module-development` @ 6c79583 (beta)
- `firstspirit-ai-suite` @ 6c79583 (beta)
- `firstspirit-smartsearch` @ 6c79583 (beta)
- `firstspirit-collaboration` @ 6c79583 (beta)
- `firstspirit-technical-product-knowledge` @ 6c79583 (beta)
- `firstspirit-technical-tone-of-voice` @ 6c79583 (beta)
- `firstspirit-workflow-development` @ 6c79583 (beta)
- `firstspirit-installation` @ 6c79583 (beta)
- `firstspirit-configuration` @ 6c79583 (beta)
- `firstspirit-caastomize` @ 6c79583 (beta)

Changes:

- `firstspirit-rest-api`: covers the current REST module, as observed on a server with FirstSpirit build 5.2.261313. Folders can be created, moved and deleted (`DELETE` on a non-empty folder answers 409 and needs `recursive=true`). Elements are moved with `PATCH …/move`; `parent` is the path of the target folder, not its uid. Inline links in rich text use the anchor dialect (`data-link-template` or `data-link-index`; an anchor with neither is rejected with 400). Rich text can be validated before it is written, the editor configuration can be read and changed (`…/gom/editors/{editor}`), and the format template settings can be set. The OpenAPI document is documented at `/rest/v3/api-docs`. The earlier statement that a PATCH with inline links answers 500 is scoped to the old module version. Media are created in the root and then moved. New: the client script `scripts/fs-rest.sh` (one call per line, connection from a file) and a setup section that leads with it; the raw curl form stays as the fallback. Restructuring a form that already has content in place is described with what was observed.
- `firstspirit-rest-api`, after the review of this release: `fs-rest.sh` prints the hint for a network failure, `--target` reports the status and exits 1 when the server does not confirm the project, the help text is complete, the port is omitted only for https on 443 and http on 80, a uid starting with `openapi` stays in the project, and a write names the project id and the connection file.
- `firstspirit-external-sync-export`: `fs-cli download` fetches the Access API jar that matches the server (fs-cli 5.0.0); setup reference and description updated.
- `firstspirit-configuration`: the permissions reference gains a checklist for projects created for a group (workshops, hackathons) and for projects imported with `--permissionMode NONE`, both from observed runs; the overview points at it.
- `firstspirit-template-design` and `firstspirit-templating-reference`: the template language has no ternary operator (`cond ? a : b` stops the parser; the inline form is `if(cond, a, b)`); added to the review checklist and to the variables and conditionals reference.
- The other skills are restamped with the new source commit; their content is unchanged.


## 0.8.1 — 2026-11-04

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ f1ac89f (beta)
- `firstspirit-templating-reference` @ f1ac89f (beta)
- `firstspirit-scripting` @ f1ac89f (beta)
- `firstspirit-rest-api` @ f1ac89f (beta)
- `firstspirit-external-sync-export` @ f1ac89f (beta)
- `firstspirit-operations` @ f1ac89f (beta)
- `firstspirit-contentcreator-extensions` @ f1ac89f (beta)
- `firstspirit-template-design` @ f1ac89f (beta)
- `firstspirit-cloud` @ f1ac89f (beta)
- `firstspirit-headless` @ f1ac89f (beta)
- `firstspirit-module-development` @ f1ac89f (beta)
- `firstspirit-ai-suite` @ f1ac89f (beta)
- `firstspirit-smartsearch` @ f1ac89f (beta)
- `firstspirit-collaboration` @ f1ac89f (beta)
- `firstspirit-technical-product-knowledge` @ f1ac89f (beta)
- `firstspirit-technical-tone-of-voice` @ f1ac89f (beta)
- `firstspirit-workflow-development` @ f1ac89f (beta)
- `firstspirit-installation` @ f1ac89f (beta)
- `firstspirit-configuration` @ f1ac89f (beta)
- `firstspirit-caastomize` @ f1ac89f (beta)

Changes since 0.8.0 — one skill extended; the other nineteen are restamped without a content
change. Evidence tags (`[jar]`, `[odfs]`, `[observed]`, `[verify]`) stay in the text by decision.

- **`firstspirit-rest-api`** — an interim route for what the REST module cannot do: create a
  table template with its database table, field-to-column mappings, snippet and data source
  (Content2), or read and write an existing table template's form, rules and channel. One
  versioned BeanShell script (`scripts/table-templates/rest_table_template.bsh`) is installed
  once into the project's script store and called through `POST /scripts/{name}/execute`; the
  shell tools `fs-table` (`create`, `pull`, `diff`, `push`, `extend`, `content2`, `snippet`),
  `fs-table-install` and `fs-lint` drive it from a file layout documented in
  `references/table-templates.md` and `references/table-templates-file-formats.md`, with a
  worked example under `assets/table-templates/`. `push` and `extend` are guarded by hashes of
  the server state; a failed `create` removes what it had made. The blocks in `SKILL.md` and
  `references/content-management.md` are marked `interim:table-templates` and go when the REST
  module ships table-template endpoints: check the OpenAPI document of your module first. The
  route was tested end to end on a FirstSpirit 2026.11 development server; whether the
  column-type helper used for DOM columns is a public API is still marked `[verify]`.
- **Toolkit** — the CI shellcheck step also covers the extensionless scripts under
  `skills/*/*/scripts/*/`, and `.gitattributes` keeps those scripts and the `.bsh` on LF so a
  Windows checkout does not break the shebang line or the uploaded script.


## 0.8.0 — 2026-11-02

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 17f78f9 (beta)
- `firstspirit-templating-reference` @ 17f78f9 (beta)
- `firstspirit-scripting` @ 17f78f9 (beta)
- `firstspirit-rest-api` @ 17f78f9 (beta)
- `firstspirit-external-sync-export` @ 17f78f9 (beta)
- `firstspirit-operations` @ 17f78f9 (beta)
- `firstspirit-contentcreator-extensions` @ 17f78f9 (beta)
- `firstspirit-template-design` @ 17f78f9 (beta)
- `firstspirit-cloud` @ 17f78f9 (beta)
- `firstspirit-headless` @ 17f78f9 (beta)
- `firstspirit-module-development` @ 17f78f9 (beta)
- `firstspirit-ai-suite` @ 17f78f9 (beta)
- `firstspirit-smartsearch` @ 17f78f9 (beta)
- `firstspirit-collaboration` @ 17f78f9 (beta)
- `firstspirit-technical-product-knowledge` @ 17f78f9 (beta)
- `firstspirit-technical-tone-of-voice` @ 17f78f9 (beta)
- `firstspirit-workflow-development` @ 17f78f9 (beta)
- `firstspirit-installation` @ 17f78f9 (beta)
- `firstspirit-configuration` @ 17f78f9 (beta)
- `firstspirit-caastomize` @ 17f78f9 (beta)

Changes since 0.7.0 — one new skill, a review of every published skill against the product
documentation and the current runtime, and a DevCon variant of the feedback note. Evidence tags
(`[jar]`, `[odfs]`, `[observed]`, `[verify]`) stay in the text by decision.

- **`firstspirit-caastomize`** — new, experimental. Caastomize is a pre-release FirstSpirit module
  that sends a lean, template-customisable JSON to CaaS: the `CaastomizeJSON` output channel and the
  `leanJSON` variable (`remove`, `rename`, `put`, own JSON, bodies on section and link templates),
  the lean JSON format, service and project app, full sync and eventing, the collections it writes
  beside CaaS Connect. The skill names the module version it describes and says what is not
  generally available; ask for the installed version first. `firstspirit-headless` keeps no pointer
  to it yet.
- **`firstspirit-headless`** — OCM 2 (`snap.js`) and OCM 3 (`live.js`) told apart throughout:
  how each bridge script is loaded, `enableCaasMode` is OCM 2 only, GID-based preview ids under
  OCM 3, and a section on waiting for CaaS under OCM 3 (the Preview Rendering Plugin, or an
  `_etag` poll when the delivery module writes asynchronously). CaaS Platform responses as seen
  live: documents in `_embedded["rh:doc"]`, `_size` and `_total_pages` only with `?count`,
  `np=false` does not restore collection metadata. Read-only API keys include `OPTIONS`.
- **`firstspirit-templating-reference`** — new pages `templates/editorid.md` (the one home of the
  `editorId(...)` call form, the quoted `editorName`, the empty-element rule) and
  `templates/template-properties.md` (the Properties-tab switches: selection list of page and link
  templates, the format template's Section box). Snippet and preview-image pages re-read against
  the documentation; `#global.preview` instead of an undocumented `isPreview()`;
  `$CMS_SET(#global.stopGenerate, true)`; link-template components are language-independent;
  `CMS_INPUT_DOM.toText()` variants; `forbidPolyglotDataHierarchy` default corrected.
- **`firstspirit-template-design`** — the design advice now matches the reference: `editorName`
  takes the component name as a quoted string, an empty editorId element gets a substitute
  (`&nbsp;`) rather than an empty string, only page and link templates have a selection-list
  switch, the deprecated list and `FS_BUTTON` point at the reference's pages. Snippet guidance
  per store (workflows, thumbnails only where the form has an image field). Documentation on
  the SiteArchitect and the ContentCreator as template clients and on checking what the client
  stores before writing a format template.
- **`firstspirit-contentcreator-extensions`** — editing in the preview is named in the
  description; `WebeditColor` has sixteen constants, `State.NEVER_RELEASED`, `reload(String)` and
  `ClientResourceOperation` cited from their documentation pages, the project-specific
  `fs5webedit_[PROJECT_ID]` root, the `MPP_API` injection name read from the jar, and the one
  object the Restrictions page lists as not displayed.
- **`firstspirit-workflow-development`** — BasicWorkflows facts read back from a live project:
  Start transitions carry uid `start`, fixed rights for Everyone, the Administrators rights on the
  other transitions, the display logic also excludes data sources, where the scripts live. The
  `createWorkflow(String, Map, boolean)` variant does not exist and was removed; the documentation
  pages for tabs, generated `->Target` names, the sixteen automatic activities and release vs
  auto-release projects are cited.
- **`firstspirit-rest-api`** — content areas of a page template: the write semantics (409 on a
  duplicate name, rename keeps content, whitelists evaluated per page template, deleting an area
  pages still use) observed on a throwaway template; five `[verify]` lines are `[observed]`.
  Description rewritten to reach datasets, Global Content Areas, `/actions`, revisions,
  `/execute`, by-uid, pagination and the OpenAPI document.
- **`firstspirit-scripting`** — new section *Template debugging tools in SiteArchitect*
  (preview errors, Template Inspector, Template Debugger, their shared permission switch,
  `/showLog=1` and `/showLog=profile`); the description carries "the preview is slow" and
  "where does this template error come from". The language-dependent release note points at
  `firstspirit-api-reference` instead of restating it.
- **`firstspirit-api-reference`** — language-dependent release rewritten from its documentation
  page (per-project feature, `ReleaseOperation.languages(Language...)`, not backward compatible
  before 2025.1); `IDProviderChange.getChangedLanguages()` and `getReferences(Language...)` are
  marked as present on 5.2.261011 only; `ScheduleTaskAgent` row cites its page.
- **`firstspirit-module-development`** — `getBroker(id)` corrected to `getBrokerByProjectId(id)`
  (the former takes a revision); the Gradle plugin version bullet sourced to the plugin's public
  tag (Gradle 8.11 and JDK 11 since 7.0.0); new section on the start-page launcher button
  (`ApplicationPlugin`) and the Application API packages.
- **`firstspirit-operations`** — `ShowReportOperation` and `OpenMergeDialogOperation` members
  verified on both runtime jars; `PreviewOperation` in both clients,
  `OpenElementMetaFormOperation` and `OpenElementDataFormOperation` facts from the documentation.
- **`firstspirit-configuration`** — the permissions report script recurses into workflow folders
  (a policy naming a workflow inside a folder was refused before); a `[verify]` sentence naming
  the Cloud administrator groups is cut.
- **`firstspirit-external-sync-export`** — the password redaction runs through a mode-600 sed
  script instead of the command line; `ExportOperation` and `ImportOperation` named as the Access
  API entry points (verified on the jar); duplicate heading removed.
- **`firstspirit-technical-product-knowledge`** — current release 2026.11; four unverified
  cells carry `[verify]`; a garbled licence sentence fixed; the Keycloak host line points at
  `firstspirit-cloud`.
- **`firstspirit-cloud`** — the backup-retention bullet no longer says CaaS is not backed up
  at all (it contradicted the same file's Headless section); it points there.
- **`firstspirit-installation`** — BasicWorkflows pointer to the workflow skill; the "Tools for
  developers" documentation page (code completion, Template Inspector, browser tools) told apart
  from the Development Tools module.
- **`firstspirit-technical-tone-of-voice`** — the CaaS gloss follows the owner skill (preview and
  release state, REST and GraphQL).
- **`firstspirit-ai-suite`, `firstspirit-smartsearch`, `firstspirit-collaboration`** — restamped,
  no text change.
- Toolkit: the DevCon variant of the session-end feedback note. `FIRSTSPIRIT_FEEDBACK=devcon`
  writes the same local note as `=1`, with an event header on top (where the file goes at the
  event, the issue form link), a line naming the DevCon hackathon environment as the reference,
  an `Event` row in the facts table and four questions from the toolkit team inside the report.
  The report content, the privacy rules and the hand-in script are unchanged; `=1` writes exactly
  what it wrote before. Bash and PowerShell hooks; README section "At DevCon"; hook tests for the
  header being present with `devcon`, absent with `1`, and nothing written when unset.


## 0.7.0 — 2026-10-28

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 1e54562 (beta)
- `firstspirit-templating-reference` @ 1e54562 (beta)
- `firstspirit-scripting` @ 1e54562 (beta)
- `firstspirit-rest-api` @ 1e54562 (beta)
- `firstspirit-external-sync-export` @ 1e54562 (beta)
- `firstspirit-operations` @ 1e54562 (beta)
- `firstspirit-contentcreator-extensions` @ 1e54562 (beta)
- `firstspirit-template-design` @ 1e54562 (beta)
- `firstspirit-cloud` @ 1e54562 (beta)
- `firstspirit-headless` @ 1e54562 (beta)
- `firstspirit-module-development` @ 1e54562 (beta)
- `firstspirit-ai-suite` @ 1e54562 (beta)
- `firstspirit-smartsearch` @ 1e54562 (beta)
- `firstspirit-collaboration` @ 1e54562 (beta)
- `firstspirit-technical-product-knowledge` @ 1e54562 (beta)
- `firstspirit-technical-tone-of-voice` @ 1e54562 (beta)
- `firstspirit-workflow-development` @ 1e54562 (beta)
- `firstspirit-installation` @ 1e54562 (beta)
- `firstspirit-configuration` @ 1e54562 (beta)

Changes since 0.6.0 — three new setup skills, and the FragmentCreator-module facts in two existing skills.

- **New: `firstspirit-installation`** — installing FirstSpirit on-premises (Java wrapper, ports,
  launcher, licence file, update and backup) and installing, updating and activating modules per
  server and project: BasicWorkflows, Development Tools, CaaS Connect, Navigation Service, OCM 3.0,
  AI Suite, Collaboration, SmartSearch Connect, DQM Connect, Multisite Management,
  VideoManagementPro, Connect for Commerce. Built from the product documentation; the steps marked
  `[verify]` have not been run on a server yet.
- **New: `firstspirit-configuration`** — configuring a project after it exists: groups and roles,
  store and workflow permissions, external groups on FirstSpirit Cloud, ServerManager labels, and a
  plan-apply-verify permissions tool (a role policy as JSON, applied and read back through the REST
  API). First topic is permissions; module configuration is documented, not yet run.
- **New: `firstspirit-workflow-development`** — building your own workflows: the workflow model,
  building one in the Template Store or from a script, why a workflow is not offered on an element
  (store authorisation, Start-transition rights, the ContentCreator flag, display logic, status
  colours, stuck instances), server-side release options and `ReleaseOperation`, the BasicWorkflows
  and ODFS examples as models. The "not offered" checklist's first two items are verified in
  ContentCreator; the Hello World build is documented from the tutorial and marked `[verify]`.
- **`firstspirit-technical-product-knowledge`** — FragmentCreator: maintenance mode since 2025.1,
  not available from 2025.12, and the modules that went with it; the Markdown Editor module left
  on a server breaks the SiteArchitect's form view on the 2026 releases.
- **`firstspirit-module-development`** — a section on modules that stop linking after a server
  update (why the JVM fails a class the module never calls, how to find the module from the
  client's jar cache, the fix).
- **`firstspirit-installation`** also carries the rule of thumb: deactivate modules of
  discontinued products after a server update.
- **`firstspirit-template-design`, `firstspirit-templating-reference`,
  `firstspirit-contentcreator-extensions`** — the ContentCreator edit marker (`editorId` on a
  section, a text field, a picture with its resolution) and the Snippet tab are named in the
  descriptions and point at the one page that holds the parameters
  (`editing-in-the-preview.md`); two pointers that led to files without it and one line that
  called `editorId` a headless hook corrected.
- Toolkit: README rows for the three skills; release-notes provenance and the session-end note
  as data (polish before 0.7.0); an issue form for skill feedback.


## 0.6.0 — 2026-10-21

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 92709aa (beta)
- `firstspirit-templating-reference` @ 92709aa (beta)
- `firstspirit-scripting` @ 92709aa (beta)
- `firstspirit-rest-api` @ 92709aa (beta)
- `firstspirit-external-sync-export` @ 92709aa (beta)
- `firstspirit-operations` @ 92709aa (beta)
- `firstspirit-contentcreator-extensions` @ 92709aa (beta)
- `firstspirit-template-design` @ 92709aa (beta)
- `firstspirit-cloud` @ 92709aa (beta)
- `firstspirit-headless` @ 92709aa (beta)
- `firstspirit-module-development` @ 92709aa (beta)
- `firstspirit-ai-suite` @ 92709aa (beta)
- `firstspirit-smartsearch` @ 92709aa (beta)
- `firstspirit-collaboration` @ 92709aa (beta)
- `firstspirit-technical-product-knowledge` @ 92709aa (beta)
- `firstspirit-technical-tone-of-voice` @ 92709aa (beta)

Changes since 0.5.0 — two new orientation skills, a session-end feedback hook, and content
updates to nine existing skills.

- **New: `firstspirit-technical-product-knowledge`** — product knowledge for project decisions:
  what FirstSpirit is and is not, Cloud vs. self-hosted, static push vs. headless pull via CaaS
  vs. hybrid, the documented reference architectures, which module or extension a requirement
  needs, what needs a licence, and where the official documentation lives. Statements are tied
  to public documentation; where the documentation is silent, the skill says so and points to
  the CSM, Sales or Support.
- **New: `firstspirit-technical-tone-of-voice`** — tone of voice and terminology for technical
  FirstSpirit texts: product and feature names, developer-facing wording, and rewriting
  existing text to match.
- **New: session-end feedback hook** — an opt-in note at the end of a session and a hand-in of
  feedback as a GitHub issue (`hooks/session-end`, `scripts/submit-feedback.sh`). Nothing is
  sent without your confirmation. The README says how to turn it on (`FIRSTSPIRIT_FEEDBACK=1`). It is
  registered for Claude Code and Cursor; the transcript is read in one pass, and the version
  without `jq` reads escaped paths.
- **`firstspirit-template-design`** — choosing an input component from an editor's need, common
  wording mapped to FirstSpirit terms, cutting a page into templates, output conventions
  (`editorId`, inline vs. form), snippets and the template preview image; corrections after
  the DevCon run. New reference on global content areas: the global content area's template
  renders everything it covers, and the page template only places it with `$CMS_VALUE(#global.gca("REFERENCE_NAME"))$`.
- **`firstspirit-templating-reference`** — availability matrix for GOM parameters, new entries
  for `CMS_INPUT_SECTIONLIST` and `CMS_INPUT_PERMISSION`, snippets, label/extract/thumbnail and
  the preview image; `CMS_INPUT_LIST` is not legacy; a section on global content
  areas (`#global.gca`, nested contexts, variable visibility).
- **`firstspirit-headless`** — new `fsxa-api` reference and a pointer to the public example
  repository for the frontend section.
- **`firstspirit-rest-api`** — the REST module's acquisition path (support ticket, Download
  Portal for on-premise) and SaaS availability (DEV and QA only), plus corrections from the
  DevCon tour and a review of the crash and exception wording. The smoke test's S4 and S5 now
  check the PUT status before judging `/execute`.
- **`firstspirit-cloud`** — one Support-ticket bullet for the REST module. **Correction:**
  earlier versions said CaaS is not backed up. CaaS data in the SaaS environment is backed up
  periodically; the text now says so and points to your CSM or Support for scope, frequency and
  restore (a CaaS you operate yourself still needs your own backup).
- **`firstspirit-api-reference`** — snippets in reports and the API.
- Wording: "FirstSpirit" instead of "Crownpeak" in prose; no team names in shipped text.
- CI shellchecks the skills' scripts as well.


## 0.5.0 — 2026-10-14

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ ba64160 (beta)
- `firstspirit-templating-reference` @ ba64160 (beta)
- `firstspirit-scripting` @ ba64160 (beta)
- `firstspirit-rest-api` @ ba64160 (beta)
- `firstspirit-external-sync-export` @ ba64160 (beta)
- `firstspirit-operations` @ ba64160 (beta)
- `firstspirit-contentcreator-extensions` @ ba64160 (beta)
- `firstspirit-template-design` @ ba64160 (beta)
- `firstspirit-cloud` @ ba64160 (beta)
- `firstspirit-headless` @ ba64160 (beta)
- `firstspirit-module-development` @ ba64160 (beta)
- `firstspirit-ai-suite` @ ba64160 (beta)
- `firstspirit-smartsearch` @ ba64160 (beta)
- `firstspirit-collaboration` @ ba64160 (beta)

Changes since 0.4.1 — three new product skills, and a customer-readability pass over every
published skill after a review by the CaaS product team.

- **New: `firstspirit-ai-suite`** — the FirstSpirit AI Suite in ContentCreator: the four assistants
  and their limits, connecting a model (OpenAI or Azure endpoint, API key header, self-hosted
  models), activating assistants per server and project, prompt configuration (system, global,
  shared and project prompts; operations, options, tags, functions), calling AI from a script or
  module (`GenerativeAIAgent`, `PromptConfigurationAgent`, structured output, function calling,
  streaming) and the plugin points. Beta: the product team has not yet confirmed the text; the
  open statements are marked in the skill.
- **New: `firstspirit-smartsearch`** — SmartSearch: Prepared Searches, data generators and
  indexing, the search API (GET and the 5.13 POST variant, autocomplete), smartsearch.js, the
  SmartSearch Connect module and operations. Reviewed by the SmartSearch team before publication;
  describes 5.12.2 with the 5.13 additions marked.
- **New: `firstspirit-collaboration`** — the Collaboration Java API (comment threads on editors in
  ContentCreator): agents, DTOs, enums, anchoring a conversation to an element, posting as an AI
  agent. The API is `@Experimental`; names verified with javap, no live install behind the text.
- **`firstspirit-headless`** — the CaaS product team's pre-publication review applied: internal
  mechanism descriptions, version history and prototype references removed; the aggregation
  timeout and the "internal fields" claim gone; `sync-gql-apps` as documented; CORS and the
  proxy advice attributed; the ContentCreator API section reduced to a pointer; the
  `firstspirit-pwa` pointers replaced by the public fsxa-api / PWA template; no `[verify]` marks
  left in the text.
- **Every published skill** — a readability pass against the public-text rules: process notes
  ("at research time", "first pass", gap markers) removed, internal names and ticket keys removed,
  pointers to unpublished
  or retired skills replaced by the covering skill or the public documentation and Javadoc, the
  ContentCreator focus wording aligned, a Professional Services helper reference removed from
  `firstspirit-template-design`. Facts read in product source now carry a recorded verdict and
  ship only where the documentation names the surface. The evidence tags (`[jar]`, `[javadoc]`,
  `[odfs]`, `[core]`, `[observed]`, `[verify]`) stay by design: they tell the reader how a claim
  was checked; `[verify]` was cleared only in `firstspirit-headless` and `firstspirit-smartsearch`.
- **Renamed:** `firstspirit-headless/references/for-later-configuration-and-install.md` is now
  `references/configuration-and-install.md` (same content, reviewer's title); the skill's index
  points at the new name.
- Restamped with those edits only: `firstspirit-api-reference`, `firstspirit-templating-reference`,
  `firstspirit-scripting`, `firstspirit-rest-api`, `firstspirit-external-sync-export`,
  `firstspirit-operations`, `firstspirit-contentcreator-extensions`, `firstspirit-template-design`,
  `firstspirit-cloud`, `firstspirit-module-development`.


## 0.4.1 — 2026-10-12

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 2e7b7bc (beta)
- `firstspirit-templating-reference` @ 2e7b7bc (beta)
- `firstspirit-scripting` @ 2e7b7bc (beta)
- `firstspirit-rest-api` @ 2e7b7bc (beta)
- `firstspirit-external-sync-export` @ 2e7b7bc (beta)
- `firstspirit-operations` @ 2e7b7bc (beta)
- `firstspirit-contentcreator-extensions` @ 2e7b7bc (beta)
- `firstspirit-template-design` @ 2e7b7bc (beta)
- `firstspirit-cloud` @ 2e7b7bc (beta)
- `firstspirit-headless` @ 2e7b7bc (beta)
- `firstspirit-module-development` @ 2e7b7bc (beta)

Changes since 0.4.0 — a corrections release. No new skills; six skills carry corrections from a
source-check of the 0.4.0 texts against the product sources and from live re-tests, the other
five are republished unchanged from the same source commit.

- **`firstspirit-templating-reference`** — new `references/templates/pdf-fop.md`: PDF output
  through a second template set and the Apache FOP module (setup, page sequences, bookmarks,
  table of contents, format templates for lists and tables in XSL-FO). The `#list`, `#listitem`,
  `#table` and `#cell` system objects and `listConfig` documented from the product documentation;
  an HTML `ul` format with classes; `.toNumber()` in arithmetic. Rules: a validation's scope is
  inherited unchanged and only the rule's inclusion scope is raised; `ONSAVE` rules never block a
  release; the catalog action is `NEW`, not `ADD`; a null toggle keeps a field visible in
  SiteArchitect and hides it in ContentCreator. Description shortened.
- **`firstspirit-rest-api`** — DOM lists: a list keeps its properties only as `<p><ul style
  start>`, a bare `<ul>` loses them and ContentCreator resets the list type on save; `<ol>` is not
  a FirstSpirit list. Smoke probes W26/W27 for both forms and S1 extended (all run on module
  0.0.25-beta). `POST /scripts/` ignores `location` as well as `type` and `description`; the
  `/execute` body is the script's log records, an uncaught exception is a 500. Never rebuild a page
  blind: revisions endpoints return metadata only; replace single sections by id; reload the
  client store after deleting elements.
- **`firstspirit-scripting`** — FS_BUTTON bound variables corrected (`context`, `element`,
  `language`, `properties`, `drop`, `dropdata` plus PARAMs; `values`, `$field$` and `isDrop` never
  existed); `gc` and `context` per context; BeanShell limits settled on a live engine (`class …
  implements` works, one generic type parameter parses, multi-catch does not); `/execute` returns
  the script's log records.
- **`firstspirit-api-reference`** — `TEMPLATESTORE_SCHEMA` as the uid type of table templates
  and queries; `getName()` deprecated in favour of `getUid()`; `LanguageDataProvider` and agent
  surfaces corrected; `UrlRegistryAgent` is internal API and no longer recommended; templates
  expose `getGomSource` / `getFormDefaults` / `getChannelSource` / `getMetaFormData`.
- **`firstspirit-external-sync-export`** — fs-cli port per connection mode (HTTP 8000, SOCKET
  1088, HTTPS 443), `-e` is a boolean flag, schemas export through `entities:`, the `GidAgent`
  route for missing GIDs, every line re-read in the FSDevTools 4.8.9 sources; the wrapper passes
  the password through the environment only.
- **`firstspirit-template-design`** — build one sample in the client and read the stored form
  back before designing format templates or imports; remove the `FORMATS` reference before
  deleting a format template.
- Restamped unchanged: `firstspirit-operations`, `firstspirit-contentcreator-extensions`,
  `firstspirit-cloud`, `firstspirit-headless`, `firstspirit-module-development`.


## 0.4.0 — 2026-10-08

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 9c191a5 (beta)
- `firstspirit-templating-reference` @ 9c191a5 (beta)
- `firstspirit-scripting` @ 9c191a5 (beta)
- `firstspirit-rest-api` @ 9c191a5 (beta)
- `firstspirit-external-sync-export` @ 9c191a5 (beta)
- `firstspirit-operations` @ 9c191a5 (beta)
- `firstspirit-contentcreator-extensions` @ 9c191a5 (beta)
- `firstspirit-template-design` @ 9c191a5 (beta)
- `firstspirit-cloud` @ 9c191a5 (beta)
- `firstspirit-headless` @ 9c191a5 (beta)
- `firstspirit-module-development` @ 9c191a5 (beta)

Changes since 0.3.1 — three skills join the toolkit (all beta); the eight existing skills are
republished from the same source commit with the corrections listed below.

- **New: `firstspirit-cloud`** (`skills/deployment/`) — FirstSpirit Cloud, the managed SaaS on
  AWS: the constraints to plan around (no server file-system or server-admin access, no custom
  global web apps, locked server configuration, what is self-service and what is a Support
  request, SSO and MFA limits, what is backed up and what is not), the DEV/QA/PROD stages and
  promotion, Git-based development and Template Transport, the module build pipeline and its
  Gradle / FSM-plugin / JDK compatibility chain, identity and access (Keycloak realms, external
  identity providers), S3 + CloudFront caching and invalidation, deploy and generation options,
  redirects, patch days and maintenance windows, backup and recovery, logging and monitoring,
  the go-live checklist. Beta: several operational values (patch cadence, invalidation limit,
  shared-bucket delivery) are documented from one environment and marked for confirmation.
- **New: `firstspirit-headless`** (`skills/deployment/`) — the headless delivery stack: CaaS
  Platform (REST and GraphQL, filtering, sort and projection, reference resolution, named
  aggregations and aggregation stages in GraphQL apps, WebSocket change streams, API keys and
  secure tokens, limits and error codes), CaaS Connect (the `toJson` document shape, preview vs
  release collections, media and rendition URLs), the Navigation Service (endpoints, the `caas`
  format with `idMap` / `seoRouteMap`, route resolution, `customData`) and OCM / TPP / SNAP (the
  `TPP_SNAP` API, `data-preview-id` decoration, the non-headless JavaScript APIs to avoid). Built
  from the product documentation and the platform sources, cross-checked against live sessions
  where noted; items the author could not run are marked **(UNVERIFIED)** in the text.
- **New: `firstspirit-module-development`** (`skills/project/`) — building FirstSpirit modules
  (FSM): `module.xml` and the `@…Component` annotations, resource scopes and Isolated Mode, the
  Gradle multi-project layout (`fsServerCompile` / `fsModuleCompile` / `fsWebCompile`, the 7.x
  plugin split, `checkCompliance`), the Cloud build pipeline, every component type with a
  skeleton (`Executable`, `Service` / `ServiceProxy`, `ValueService`, `ProjectApp` and
  `Configurable`, client plugins, schedule tasks, web-app components, `DataAccessPlugin`,
  `Report`, `UrlFactory`, `UploadHook`, `IDProviderEventAgent` listeners, `GadgetSpecification`),
  the broker idioms, the non-public packages to avoid with their public replacements, and
  `ConnectionManager` from a standalone application. Every class and method name was checked
  with `javap` against the 5.2.261011 and 5.2.240208 runtime jars; the official ContentCreator
  example modules compile against the API the skill describes. Beta: a full review by a module
  SME is still open.
- **`firstspirit-rest-api`**: link-template cards, the inline-link 500, list-attribute rewrite,
  table templates — from a live session, tagged `[observed]`. REST module `0.0.25-beta`: the
  content areas of an existing page template are now a resource (`GET|POST
  …/page-templates/{uid}/bodies/`, `PUT|DELETE …/bodies/{bodyName}`, with the whitelist
  semantics the API document states); "bodies are create-only" is gated to older modules; the
  version-drift notes no longer point at a non-existent `info.version`; the smoke test gains a
  read-only probe for the new resource (R12), which checks that the template exists before
  reading a 404 as a version signal. The content-area *write* behaviour stays `[verify]`: the
  read surface was verified live, no write probe exists yet. From the credentialed runs against
  a `0.0.25-beta` module: the smoke test addresses sections by numeric id from `0.0.24-beta`
  (R6/W3/W4, with a GET-verified fallback to the name on older modules); the module never
  answers `415`; only `name`, `type` and `content` are read on a form PATCH; the GOM examples
  parse (`LANGINFOS` inside `ENTRY`, catalog `TEMPLATES type`, `LINKEDITORS` on links); dataset
  writes are marked as not working yet in the beta module. The OpenAPI snapshot directory is
  resolved from the script's location and the previous snapshot is picked by the timestamp in
  its name, not by modification time.
- **`firstspirit-templating-reference`**: `.convert`/`.convert2` apply the template set's
  conversion rule (no rule = text unchanged); inline `if()` evaluates only the chosen branch
  (corrects an earlier observation); the Navigation result's `isEmpty` is never true, so guards
  test the rendered string; page-group `pos` counts from 1; casing of instructions, functions and
  variables is strict, the getter alias is the only tolerance; `CMS_SWITCH` default placement;
  editor order follows the GOM. Settled by Core reading and a probe page previewed on a 2026.11
  server.
- **`firstspirit-api-reference`**: templates expose `getGomSource` / `getFormDefaults` /
  `getChannelSource` / `getMetaFormData`, not `getFormData`; nothing in the TemplateStore can be
  released; pointers to the new skills.
- **`firstspirit-scripting`**: nothing in the TemplateStore can be released; pointers aligned.
- **`firstspirit-external-sync-export`**: `test` proves the connection only (`test project` opens
  the project); the wrapper hands the password to fs-cli through the environment; the client jar
  must be the server's exact build; pointers to the new skills.
- **`firstspirit-contentcreator-extensions`**: pointers to the new skills.
- `firstspirit-operations` and `firstspirit-template-design` are republished unchanged apart from
  the provenance stamp.


## 0.3.1 — 2026-10-01

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 889cb43 (beta)
- `firstspirit-templating-reference` @ 889cb43 (beta)
- `firstspirit-scripting` @ 889cb43 (beta)
- `firstspirit-rest-api` @ 889cb43 (beta)
- `firstspirit-external-sync-export` @ 889cb43 (beta)
- `firstspirit-operations` @ 889cb43 (beta)
- `firstspirit-contentcreator-extensions` @ 889cb43 (beta)
- `firstspirit-template-design` @ 889cb43 (beta)

Changes since 0.3.0 — a hook fix, and the first community corrections to the skills:

- **`firstspirit-api-reference`: seven agents added to the catalogue** (pull request #19 by
  @lopesra): `ModuleAgent`, `ServerConfigurationAgent`, `FileSystemsAgent`, `ProcessAgent`,
  `FeatureToggleAgent`, `UrlRegistryAgent`, `EventBusAgent`, each with its methods. Re-checked
  with `javap` against the 5.2.261011 and 5.2.240208 runtime jars; `FeatureToggleAgent` exists
  only on the newer one and the row says so.
- **`firstspirit-api-reference` / `firstspirit-scripting`: Access API signatures and
  persistence behaviour** (pull requests #17 and #18 by @lopesra, merged into 0.3.0 without a
  release-notes entry — recorded here). Five signatures corrected (`createSection` /
  `createSectionReference` live on `Body`, `Page.getBodyByName`, no `PageRef.getTarget(boolean)`
  / `getUrl()`, `getElementType()` returns `String`, `ClientScriptOperation` is in
  `webedit.server`, release is element-level via `IDProvider.release()`), all confirmed with
  `javap` on both jars. Five persistence statements from a live FirstSpirit 5.2.251308
  (`setFormData` before `save()`, structural operations persist at once, no explicit lock needed
  for `createSection` / `createDataset`, `save("comment")` on an unchanged dataset writes a
  revision, language-independent media return the same binary for any language) are tagged
  `[observed]`. The `createSection` line now also notes the declared `throws LockException`.
- The other six skills are republished unchanged apart from the provenance stamp.

- **Fix (issue #15, second report)**: the PowerShell session-start hook
  (`hooks/session-start.ps1`) failed to parse in Windows PowerShell 5.1. That shell reads a
  `.ps1` without a byte-order mark in the ANSI code page, where the UTF-8 em dash on the
  "Toolkit root" line decodes to a sequence ending in a curly double quote, which PowerShell
  accepts as a string delimiter. The script is now pure ASCII (the em dash and ellipsis are
  built from code points, so the emitted text still matches the bash hook), reads files with
  `-Encoding UTF8`, and escapes non-ASCII in its JSON output as `\uXXXX` so the console code
  page cannot garble it. `scripts/test-manifests.sh` now fails on any non-ASCII byte in
  `hooks/*.ps1`. Not yet confirmed on a Windows machine — see the issue.

## 0.3.0 — 2026-09-30

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 239a7e2 (beta)
- `firstspirit-templating-reference` @ 239a7e2 (beta)
- `firstspirit-scripting` @ 239a7e2 (beta)
- `firstspirit-rest-api` @ 239a7e2 (beta)
- `firstspirit-external-sync-export` @ 239a7e2 (beta)
- `firstspirit-operations` @ 239a7e2 (beta)
- `firstspirit-contentcreator-extensions` @ 239a7e2 (beta)
- `firstspirit-template-design` @ 239a7e2 (beta)

Changes since 0.2.1 — three skills join the toolkit (all beta); the five existing skills are
republished from the same source commit with the corrections and two issue fixes listed below.

- **New: `firstspirit-operations`** (`skills/project/`) — the catalogue of client operations
  obtained through `OperationAgent`: per operation the exact `perform(...)` parameter type
  (`javap`-verified), the configuration setters it really has, the return value, known traps
  and which client (SiteArchitect / ContentCreator) it runs in; the `DataProvider` vs
  `IDProvider` trap behind `bsh.ReflectError: Method perform(…) not found`; the operation ×
  client capability matrix.
- **New: `firstspirit-contentcreator-extensions`** (`skills/project/`) — the ContentCreator
  browser side (`top.WE_API` Common / Dialog / Preview / Report, FSID, `jumpTo` by numeric id,
  partial reload, report shortcodes, `addItemsPlugin`), the server→browser bridges
  `ClientScriptOperation` (the callback-must-fire rule) and `ClientResourceOperation`,
  `top.MPP_API` and `top.JC_API` with the twin table for both `WEBEDIT` branches, a
  "does not work in ContentCreator" list, documentation traps in the ODFS examples, and the
  Java plug-in interfaces (`Webedit…Plugin`, timeline, translation, focus areas) with
  `[jar]`-verified signatures.
- **New: `firstspirit-template-design`** (`skills/templating/`) — fourteen design principles
  for building and reviewing FirstSpirit templates (content vs presentation, constraining
  content areas, headless vs classic structure, component choice, form design and restriction
  levels, naming and prefixes, reuse, datasets and dependency order, deprecated components,
  documenting a template set, the two language dimensions) with references for naming,
  components and tags, deprecated components, template documentation and localisation. The
  prefix tables govern variables, not template reference names (first external contribution).
- `firstspirit-templating-reference`: new `gom/database-schema.md` — schema → table template →
  data source → dataset, `fs_id` / `FS_GID`, one physical column per language, the seven column
  types and which input component maps onto which (a selection component mapped onto a numeric
  column stores a converted number), dataset references as foreign-key relation vs column
  (`FS_INDEX` maps onto a FirstSpirit-editor column only), what each database-backed component
  stores (`<KEY>` value, else GID), cross-schema references vs schema-bound queries, Remote Data,
  why a mandatory schema column is a bad idea (use a rule), never force-delete a table template,
  `Entity` (the database row) vs `Dataset` (what FirstSpirit holds). Facts verified against the
  product source and the ODFS. Rule examples use the current `st_` prefix instead of the legacy
  `cs_` (ContentStore) prefix.
- `firstspirit-api-reference`: how to reach the table template behind a database-backed
  combobox / radiobutton / checkbox through public API (`GomIncludeOptions` →
  `OptionFactory.getOptionModel` → `TableTemplateProvider`) instead of the internal
  `ContentOptionFactory`; the entity type alone cannot identify the template.
- `firstspirit-scripting`: the dataset example uses the `tt_` prefix for table-template inputs.
- `firstspirit-contentcreator-extensions`: a global ContentCreator web-app deployment is the
  normal choice (project-specific web-app components are not wanted on FirstSpirit Cloud), one
  web-app component per module is enough; the `cxt-cc-api` jar is not generally published.
- **Fix (issue #14)**: every published skill's frontmatter description is now at most 1024
  characters, the limit Claude.ai's plugin import enforces (`templating-reference`,
  `api-reference`, `scripting`, `external-sync-export`, `operations`,
  `contentcreator-extensions`, `template-design` were over it — the largest at 2602). Same
  trigger phrases, fewer examples. `scripts/lint-skills.sh` now fails on a longer description,
  and the publishing pipeline stops before a copy can ship over the limit.
- **Fix (issue #15)**: the session-start hook runs on Windows. GitHub Copilot on Windows
  executes plugin hooks through PowerShell, which reported a parse error on the quoted bash
  command in `hooks/hooks.json` (the skills still loaded). The shared command now starts with
  `bash` and the manifests carry a `powershell` variant that runs the new
  `hooks/session-start.ps1` with `-NoProfile -ExecutionPolicy Bypass -File`; the PowerShell twin
  detects the same project markers and emits the same context. `scripts/test-manifests.sh`
  checks both variants. Not yet confirmed on a Windows machine — see the issue.
- **Registry**: the bootstrap skill's *Available Skills* list now has a two-line entry per
  skill — when to use it and what it covers — instead of a truncated description sentence
  (review feedback on 0.2.1; the same entries are on that branch).
- **All skills**: pointers to these three skills are now real links; in 0.2.x they read
  "not part of this toolkit" or were rewritten as documentation pointers
  (`firstspirit-scripting` → operations catalogue, `firstspirit-templating-reference` →
  template-design principles 7 and 12). Pointers to skills still outside the toolkit remain
  softened. Every relative link is checked to resolve inside the published skill.


## 0.2.1 — 2026-09-25

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 30f3b27 (beta)
- `firstspirit-templating-reference` @ 30f3b27 (beta)
- `firstspirit-scripting` @ 30f3b27 (beta)
- `firstspirit-rest-api` @ 30f3b27 (beta)
- `firstspirit-external-sync-export` @ 30f3b27 (beta)

Changes since 0.2.0 — a verification release: every Java name was re-checked with `javap` against
the FirstSpirit runtime jar 5.2.261011 (R2610) and the 5.2.240208 jar, template and rule
semantics against the FirstSpirit product source, REST paths against the REST module source,
and the whole set against the official ODFS example modules. Corrections are tagged in place
(`[jar]`, `[core]`, `[odfs]`, `[observed]`).

- `firstspirit-templating-reference`: new references for the Navigation function (all
  `expansionVisibility` modes, hook order), PageGroup, and content projection / dataset pages;
  rule execution time (`<RULE when=…>`) and scope priority; `INFO` is the XML spelling of the
  internal `EVENT` scope and `scope="EVENT"` is rejected; `<ON_SAVE>` / `<ON_RELEASE>` blocks;
  `scope="SAVE"` blocks the save completely while the rule fails (confirmed internally); the
  getter-shorthand rule and the `.empty` trap on objects without `isEmpty()`; `#sectionList`;
  FS_CATALOG item context (`#fs_catalog`, `#card`, `#index`); `$CMS_RENDER$` macro semantics;
  JSON in an HTML attribute needs `.toJSON` then `.convert2`.
- `firstspirit-rest-api`: breaking drift in REST module 0.0.24-beta documented with version
  gates (sections addressed by numeric id, creation is `POST …/sections/`); Global Content
  Area endpoints; error-code table (403, 409, 410, 413, 429); whole-form GET returns
  `content: null` by design; page bodies require `allowedTemplates`; link-editor GOM shape;
  duplicate script name → 500; WebP/SVG upload as FILE; a language-path PATCH on a
  `useLanguages="no"` FS_CATALOG answers 200 and writes nothing; warning against using
  `/scripts/{name}/execute` exceptions as a return channel.
- `firstspirit-scripting`: the context hierarchy is a Mermaid class diagram plus a text tree
  (was a PNG); datasets persist only changed values, verify with a fresh read; relation lists
  are mutated in place; `Dataset.getEntity()` / `Entity.setValue` verified on the jar.
- `firstspirit-api-reference`: the object model is text trees (was a PNG); `BrokerAgent` by
  project id; `requestSpecialist` vs `requireSpecialist` as an environment probe; the nested
  lock/save/unlock rationale; two sibling links in `references/references.md` fixed.
- `firstspirit-external-sync-export`: external-sync file names confirmed against the product
  source, no text change beyond the stamp.
- All skills: examples are presented as small getting-started material, not as course content;
  every relative link is checked to resolve inside the published skill (new gate).


## 0.2.0 — 2026-09-15

Skills in this release (each SKILL.md carries the same source commit in its `metadata:` block):

- `firstspirit-api-reference` @ 468d904 (beta)
- `firstspirit-templating-reference` @ 6ad95ec (beta)
- `firstspirit-scripting` @ 7ce2e12 (beta)
- `firstspirit-rest-api` @ 2556131 (beta)
- `firstspirit-external-sync-export` @ 978980c (beta)

Changes since 0.1.0:

- First skill batch (beta): the five skills above replace the category stubs, marked beta and
  registered in the bootstrap Available Skills list.
- `firstspirit-rest-api`: "Set as Start Node" corrected to Page Reference Settings (`filename`,
  `showInSitemap`); List Resolutions added; `scripts/claim-coverage.md` ships with the smoke test;
  the smoke test writes `results/firstspirit-rest-api/<run>/` and appends a run line to `logs/`.
- `firstspirit-external-sync-export`: findings from a second FirstSpirit Cloud environment
  (client build-number mismatch, launcher JRE 21 or 25); the fs-cli wrapper keeps each run's
  redacted output under `results/` and appends a run line to `logs/`.
- `firstspirit-scripting`: the `DataProvider` / `IDProvider` trap table is inlined; the pointer to
  an unpublished operations catalogue is replaced by the Javadoc packages.
- All skills: references to skills that are not in this toolkit (template design, module
  development, headless, Cloud, operations) are rewritten as generic pointers, so no skill sends
  the user to something not installed; every SKILL.md carries a provenance stamp
  (`metadata: source-commit / published / toolkit-version`) — quote it when reporting an issue.


## 0.1.0 — 2026-09-01

Initial scaffold. Platform manifests for Claude Code, GitHub Copilot, Codex App,
Gemini CLI, and Cursor. Conditional session-start bootstrap, skill index, and
five domain-category stub skills. Version management, linting, and CI scripts
included.
