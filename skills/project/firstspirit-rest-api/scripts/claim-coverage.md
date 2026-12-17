# Claim coverage — which skill statements the smoke test actually verifies

`scripts/smoke-test.sh` exists so that a skill claim and the live server can be compared
mechanically. This table is the honest inventory: one row per probe with the claim it checks
and where that claim is stated, followed by the skill sections that have **no probe** — those
are verified only by the 2026-09-11 live test and the 2026-09-14 multi-project run, i.e. by
hand, once. Update both halves when a probe is added or a section is rewritten.

Legend: R = read-only (default run) · W = `--write` (W1–W9 page, W10–W12 page reference, W13–W17 medium, W18–W21 dataset, W22–W25 section template, W26–W27 DOM lists on the page, run right after W7) · S = `--scripts` · E/O = environment/spec.

## Probes → claims

| Probe | Claim verified | Stated in |
| --- | --- | --- |
| E1 | a `.env` value starting with `$` must be single-quoted, else 401 with a misleading message | SKILL.md → Setup |
| R1 | Basic auth against `GET /projects/` works; 401 = credentials or E1 | SKILL.md → Setup |
| R2a/b | base URL ends in `/rest/v1`; `/rest/v3` is only the OpenAPI group, spec at `/rest/v3/api-docs` | SKILL.md → Setup |
| O1 | the server's OpenAPI surface is unchanged since the last run (snapshot diff per host; WARN with `<run>.diff.md` on change) | whole skill (staleness guard) |
| R3 | languages listing; abbreviations are UPPERCASE | SKILL.md → Language Handling; content-catalog.md → Language Handling |
| R4 | `GET /templates/section-templates/` is a bare array (`.[]`, not `.content[]`) | SKILL.md → Pagination; content-templates.md → Determine Template-Set UID |
| R5 | listing endpoints (`/pages/`) are bare arrays and ignore `?page/size` (0.0.23-beta) | SKILL.md → Pagination |
| R5b | `/search` is the one paginated endpoint (`{content,pageNumber,pageSize,hasNext}`) | SKILL.md → Pagination; search-and-discovery.md → Full-Text Search |
| R6 | page → `bodies` → `sections` → `form` returns `{editors:[…]}`; the section path segment is the numeric `id` from `0.0.24-beta`, the `name` before (the probe tries the id first and falls back to the name) | content-management.md → Pages, Sections; SKILL.md → Browse Structure, version drift |
| R7 | a single editor `GET …/form/{editor}/{LANG}` is a flat FormEditorDTO carrying the PATCH prerequisites | SKILL.md → The One Rule; content-catalog.md → The One Rule |
| R8 | language suffix must be UPPERCASE; lowercase → 404 | SKILL.md → Language Handling |
| R9 | `GET /search/by-uid?uid=` resolves a page | search-and-discovery.md → Search by UID |
| R10 | MediaStore enumeration answers 200 (was 405 before 0.0.23-beta) | content-management.md → Media |
| R11 | datasets live directly under `/data-sources/{uid}/` — no `/datasets/` segment | content-management.md → Data Sources |
| R12 | `GET /templates/page-templates/{uid}/bodies/` lists content areas (≥ 0.0.25-beta; WARN on an older module) | content-templates.md → Content areas of an existing page template; SKILL.md → Templates |
| W1 | `POST /pages/ {uid, templateUid}` creates a page and returns a numeric `id` | content-management.md → Create Page |
| W2 | `PATCH …/rename` takes `{name, language}` and changes the display name; `{uid}` is rejected; the uid cannot change | content-management.md → Pages (rename) |
| W3 | `POST …/bodies/{body}/sections/ {name,templateUid}` adds a section and answers its numeric `id` (`0.0.24-beta`+); `PUT …/sections/{name} {templateUid}` on `0.0.23-beta` (fallback, logged in the PASS line) | content-management.md → Add Section to Body; SKILL.md → version drift |
| W4 | GET → jq → PATCH round trip on a text editor keeps apostrophes, quotes, umlauts, newline (file-based payload); the fallback section is addressed by the id or name W3 recorded | SKILL.md → The One Rule, Rule 2 |
| W5 | a minimal `{name,type,content}` PATCH is accepted on a scalar editor (`configuration`/`description`/`language` are not required); a rejection is a WARN, not a FAIL — the behaviour may differ by module version and editor type | SKILL.md → Rule 1; content-management.md → PATCH Pattern |
| W6 | wrong Content-Type on PATCH is rejected with 500 (the module never answers 415) | SKILL.md → Critical Content-Type Rules, Error Codes |
| W7 | `POST …/actions {release, checkOnly:true}` dry-run works | content-management.md → Release Workflow; SKILL.md → Actions Pattern |
| W26 | a DOM list written as `<p><ul style="2" start="4">` is stored with `data-list-attributes="start%3D4%3A%7C%3Astyle%3D2"` and the server's own `list-style-type` style (a different encoding is a WARN); the payload is built fresh, never GET → PATCH | content-management.md → CMS_INPUT_DOM (lists) |
| W27 | the same `<ul>` outside a `<p>` is stored as a plain `<ul>` (attributes dropped); kept attributes are a WARN against the `<p>` rule | content-management.md → CMS_INPUT_DOM (lists) |
| (manual) | `POST …/templates/page-templates/{uid}/actions` → 404: nothing in the TemplateStore can be released (templates answer 404; scripts and schemas by statement, not probed) | content-management.md → end of Release Workflow; SKILL.md → Actions Pattern. Observed 2026-10-07 by hand, no probe yet |
| W9 | `DELETE /pages/{uid}` then GET → 404 | content-management.md → Delete Page |
| W10 | `POST /page-references/ {uid, pageId, location}` creates a page reference pointing at the page (server answers 200) | content-management.md → Create PageReference |
| W11 | `GET /page-references/{uid}/settings` is readable (DTO: `filename`, `showInSitemap`) | content-management.md → Set as Start Node |
| W12 | `DELETE /page-references/{uid}` then GET → 404 | content-management.md → Page References |
| W13 | `POST /media/ {uid, filename, type}` mints an empty element (201) | content-management.md → Create Medium |
| W14 | `PUT …/media/{uid}/data` multipart part `file`; `GET …/data` returns the same bytes | content-management.md → Upload / Download File Data |
| W15 | `GET …/data/resolution/{res}` downloads a rendition (ORIGINAL = uploaded bytes) | content-management.md → Get with Resolution |
| W15b | `GET …/media/{uid}/resolutions` lists renditions with width/height/size | content-management.md → Media (resolutions) |
| W16 | medium type is immutable: `PATCH …/media/{uid}` → 405 | content-management.md → Media (drift note) |
| W17 | `DELETE …/media/{uid}` allowed (0.0.23-beta), then GET → 404 | content-management.md → Media (drift note) |
| W18 | `POST /data-sources/{ds}/` with no body creates a dataset; response carries `gid` (201); a data source whose save rule requires a field answers 500 `ValidationError` and the probe moves to the next one | content-management.md → List / Create Datasets |
| W19 | dataset fields follow GET → jq → PATCH on `…/{gid}/form/{editor}[/{LANG}]` | content-management.md → Write Dataset Fields |
| W20 | `…/{gid}/entity` is read-only: PATCH → 405 | content-management.md → Read Entity |
| W21 | `DELETE /data-sources/{ds}/{gid}` → 204, then GET → 404 | content-management.md → Data Sources |
| W22 | `POST /templates/section-templates/ {uid, name, description}` creates a template readable by uid (200) | content-templates.md → Section Template |
| W23 | `PUT …/gom` as `application/xml` answers an EMPTY 200; `gom/form` parses the editors | content-templates.md → Write GOM, Read Parsed Form Summary |
| W24 | `GET …/gom` returns the stored XML | content-templates.md → Read GOM |
| W25 | `DELETE /templates/section-templates/{uid}` → 204, then GET → 404 | content-templates.md → Create Templates |
| S0 | `GET /template-sets/` lists template sets (a 500 here was project-specific: broken conversion table) | content-templates.md → Determine Template-Set UID |
| S1 | `POST /scripts/` ignores `type`/`description`/`location` (stored MENU, description null, location `/`) | SKILL.md → Scripts |
| S2 | there is no `PATCH /scripts/{name}` (404/405) | SKILL.md → Scripts |
| S3 | `PUT …/scripts/{name}/template-sets/{set}` (text/plain) + `POST …/execute` → 2xx; the body is the script's log records (empty for a script that logs nothing); verify by read-back | SKILL.md → Scripts |
| S4 | `/execute` surfaces BeanShell parse errors in the response | SKILL.md → Scripts |
| S5 | the `/execute` context has no `getElement()` | SKILL.md → Scripts |
| S6 | `DELETE /scripts/{name}` | SKILL.md → Scripts |

## Sections with no probe

Ordered by how much the skill teaches versus how little is verified. Tier 2 (media, dataset, section template, page reference — W10–W25) landed 2026-09-14, verified on the designated throwaway project; still open below. Each row is a candidate
probe; the "throwaway" column says what a probe would have to create and delete.

| Skill section | What is claimed | Throwaway needed | Priority |
| --- | --- | --- | --- |
| content-templates.md → Create Templates (page, format, link), Rules XML; content-management.md → Create Data Source, Document Groups, Folders | remaining create endpoints | one of each | medium — same pattern as W22/W25, needs schema/table-template uids for the data source |
| content-templates.md → Content areas of an existing page template | `POST`/`PUT`/`DELETE …/page-templates/{uid}/bodies/…` write semantics: 409 on a duplicate name, rename keeps content, per-template whitelist evaluation, DELETE while pages use the template — probed by hand 2026-10-30 on a throwaway template (`[observed]`, results in content-templates.md); no smoke-test probe for the writes (R12 covers the GET) | a throwaway page template with two areas, one page | medium — write semantics observed once by hand, no automated probe yet; never DELETE on a shared project |
| content-management.md → DOM editor notes | a PATCH whose DOM content contains inline links answers 500 `[observed]`, cause not isolated | a page with a DOM editor and a link template | medium — needs the link markup shape from a GET first |
| content-catalog.md → Read / Write FS_CATALOG | card list `[{id, templateUid, item:{editors}}]`; a PATCH needs `id`/`templateUid` per card and `name`/`type`/`content` per nested editor — probe that a PATCH without `configuration` is accepted | a page with a catalog section | medium — only the scalar case is probed (W5) |
| SKILL.md → Playbook: Duplicate a Page; content-management.md → Copy a Page | `POST …/actions {copy …}` | one copied page | medium |
| content-templates.md → Channel-Sources | `GET …/channel-sources/html` | none (read-only) | low — cheap, add with the next read-only batch |
| search-and-discovery.md → Search by ID, Find References, Invalid / External References | `/search/by-id`, `/search/invalid-references`, `/search/external-references` | none (read-only) | low — cheap |
| SKILL.md → Error Codes | which status each failure produces (400 / 404 / 500) | none | low — partially covered by R8, W2, W6 |
| SKILL.md → Language Handling for non-text editors (DOM, FS_REFERENCE) | GET → jq → PATCH works on structured editors too | a page with such editors | medium — every write probe hits a text field |
| content-management.md → Release Workflow (real release, not `checkOnly`) | release changes state | released throwaway page | not planned — state change on shared projects |
| content-schemas.md (all of it); SKILL.md → Templates, the `0.0.34-beta` block | schemas, tables, table templates, mapping, style and table format templates, template revisions | none; read calls and one write run by hand on 2026-12-17 (schema, tables, table template, mapping, data source); style and table format template writes not run |

## How to add a probe

1. Pick a row above; write the probe next to its family in `smoke-test.sh` (`R` read-only,
   `W` inside the throwaway-page block, `S` inside the script block). Every probe names the
   claim in its `pass`/`fail` text and cites the skill section in a comment.
2. A behaviour the skill *documents as a quirk* (S1, S3) is asserted as documented — the
   probe fails when the server starts behaving "better", because that is when the skill text
   must change.
3. Move the row from "no probe" to "Probes → claims".
4. Run against at least two projects (a second `.env` via `--env`) before committing.
