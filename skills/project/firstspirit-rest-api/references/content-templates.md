# Template Development via REST API

## Table of Contents
- [Create Templates](#create-templates)
- [GOM (Form Definition)](#gom-form-definition)
- [Rules](#rules)
- [Channel-Sources (HTML Output)](#channel-sources)
- [Full Workflow Example](#full-workflow)

---

## Create Templates

### Section Template
```bash
curl -s -K "$FS_CURLRC" \
  -X POST -H "Content-Type: application/json" \
  -d '{"uid":"hero_teaser","name":"Hero Teaser","description":"A hero section with headline and image."}' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/"
```

### Page Template
```bash
curl -s -K "$FS_CURLRC" \
  -X POST -H "Content-Type: application/json" \
  -d '{"uid":"standard_page","name":"Standard Page","description":"Default page layout",
       "bodies":[{"name":"content","allowedTemplates":["hero_teaser","text"]},
                 {"name":"sidebar","allowedTemplates":[]}]}' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/page-templates/"
```
The `bodies` array defines the content areas the page template provides. Each entry is a
`TemplateBodyDTO {name, allowedTemplates}` (the OpenAPI document), not a bare string.

> **Two things about `bodies` that the API document does not say** *(observed live,
> 2026-08-07/08 — one project each):*
> - **`allowedTemplates` is optional to read and required to write.** A body sent as
>   `{"name":"chrome"}` answered `500 … Instantiation of [TemplateBodyDTO] value failed`. Send
>   the key always, `[]` for a body that allows nothing. The section templates it names must
>   already exist (import them first); an allow-list that was imported earlier in the same run
>   was read back intact.
> - **Bodies are create-only up to `0.0.24-beta`.** No resource adds a content area to an
>   existing page template. A template created without the right bodies is repaired only by
>   `DELETE` and re-create, and every section write against a body name that does not exist
>   answers 404. Decide the body names before the first POST. **From `0.0.25-beta`** the page
>   template has a `bodies` resource — see the next block.

### Content areas of an existing page template (`0.0.25-beta`)

Present in the OpenAPI document of `0.0.25-beta` (read live 2026-10-06); the write semantics below
were exercised on a throwaway page template and page on 2026-10-30 (`0.0.25-beta`, FS 5.2.261116)
`[observed]`:

```
GET    /projects/{id}/templates/page-templates/{uid}/bodies/            # [TemplateBodyDTO] with the *effective* allowed templates
POST   /projects/{id}/templates/page-templates/{uid}/bodies/            # {"name","allowedTemplates"?} → 201; 409 name exists; 400 unknown template uid
PUT    /projects/{id}/templates/page-templates/{uid}/bodies/{bodyName}  # rename and/or replace the whitelist → 200; 409 target name in use
DELETE /projects/{id}/templates/page-templates/{uid}/bodies/{bodyName}  # 204, also while pages use the template
```

- `POST /templates/page-templates/ {uid,name,description}` creates a page template with no content
  area (`"bodies":[]`); `DELETE /templates/page-templates/{uid}` removes it (204) `[observed]`.
- `POST …/bodies/ {"name":"content"}` answers 201 with the new area; a second POST with the same
  name is 409 (`A content area with name 'content' already exists …`), an unknown uid in
  `allowedTemplates` is 400 (`Section/table template with uid '…' not found`) `[observed]`.
- **Whitelists are evaluated per page template, not per content area** `[observed]`. While no
  area has a whitelist, the GET lists *every* section and table template of the project for every
  area. As soon as one area gets a whitelist (`{"name":"side","allowedTemplates":["text"]}`), every
  other area without one answers `"allowedTemplates":[]` — it allows nothing. So an empty list
  means "everything" in an unrestricted template and "nothing" next to a restricted area.
- `PUT …/bodies/side {"name":"aside"}` renames and keeps the whitelist; a rename onto an existing
  name is 409. `PUT …/bodies/aside {"allowedTemplates":[]}` drops that area's whitelist — with no
  restricted area left, every area lists everything again. Omitting `allowedTemplates` on PUT keeps
  the current whitelist `[observed]`.
- A page created from the template carries one `bodies[]` entry per area (`{id,name,sections}`).
  `DELETE …/bodies/aside` answers 204 while that page exists; the page's GET then lists the
  remaining areas only `[observed]` (the deleted area was empty in that run — what happens to
  sections stored in a deleted area is not probed; do not try it on a shared project).
- Adding and renaming on a template already used by pages: the API document describes both as
  safe with existing content preserved; the 2026-10-30 run only created the page after the areas existed
  `[verify]`.

The GET is in the smoke test (R12); the writes are not yet (`scripts/claim-coverage.md`).

> **Create-time facts** `[observed]` 2026-12-14 (FirstSpirit 5.2.261216): `POST …/page-templates/` needs `name` as well as `uid` (without it the answer is
> `400` "required field 'name' is missing"); format templates are created with `uid` alone. A **section or page template
> gets one name for all languages** (`POST` takes `name`, and no resource renames it per language afterwards), so a
> template named "Figure" reads "Figure" in German; format and link templates take `displayNames`, and the German
> display name of a section or page template is set in the client.

### Format Template
```bash
curl -s -K "$FS_CURLRC" \
  -X POST -H "Content-Type: application/json" \
  -d '{"uid":"bold_format"}' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/format-templates/"
```
A format template is created with `uid` and `displayNames`; `PATCH …/format-templates/{uid}/settings {"display":"BLOCK"}`
makes it a block format and reads back as `BLOCK` `[observed]` 2026-12-14 (FirstSpirit 5.2.261216).

### Link Template
> **A link template built over REST lacks its properties:** the link text field, the drop target and the external
> address field. The link then shows no text in the rich-text field and marked text is not taken over. They are
> returned by `GET …/link-templates/{uid}` as `textEditorName`, `dropEditorName` and `externalUrlEditorName`; set
> them in the client `[observed]` 2026-12-14 (FirstSpirit 5.2.261216); writing them over REST is not verified `[verify]`. Carry the visible text of the
> link in a field of its own (such as `lt_text`): the stored anchor text is `FIRSTSPIRIT_LINK`.
```bash
curl -s -K "$FS_CURLRC" \
  -X POST -H "Content-Type: application/json" \
  -d '{"uid":"internal_link"}' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/link-templates/"
```

---

## GOM (Form Definition)

The GOM defines what input components (editors) a template has. Sent and received as **raw XML** with Content-Type `application/xml`.

### Read GOM
```bash
curl -s -K "$FS_CURLRC" \
  -H "Accept: application/xml" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/gom"
```

### Write GOM
```bash
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: application/xml" \
  -d '<CMS_MODULE>
    <CMS_INPUT_TEXT name="st_headline" hFill="yes" singleLine="yes" useLanguages="yes">
        <LANGINFOS>
            <LANGINFO lang="*" label="Headline" description="The main headline"/>
            <LANGINFO lang="DE" label="Überschrift"/>
        </LANGINFOS>
    </CMS_INPUT_TEXT>
    <CMS_INPUT_DOM name="st_text" hFill="yes" useLanguages="yes">
        <LANGINFOS>
            <LANGINFO lang="*" label="Text"/>
        </LANGINFOS>
    </CMS_INPUT_DOM>
    <FS_REFERENCE name="st_image" hFill="yes" useLanguages="no">
        <LANGINFOS>
            <LANGINFO lang="*" label="Image"/>
        </LANGINFOS>
        <FILTER>
            <ALLOW type="MEDIA"/>
        </FILTER>
    </FS_REFERENCE>
</CMS_MODULE>' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/gom"
```

> **The write answers an empty `200`, and that is success.** `PUT …/gom` (and `PUT …/rules`)
> return an **empty body** — do not read it as a failed write. Send `Accept: */*`; a JSON-only
> `Accept` can `500` here. GOM and rules go as **raw XML**. *(Verified live, 2026-08-07.)*
>
> **A GOM the parser rejects leaves the template CREATED WITH NO FORM.** The `PUT` answers
> `400 Parsing error: Unsupported Tag '<tag>'! (at line N, column M)` naming the offending element,
> and the template stays in the project as an empty shell that renders nothing. The one shape that
> trips this in practice: `<LINKEDITORS>` takes `<LINKEDITOR name="…"/>` children, while
> `<FORMATS>` takes `<TEMPLATE name="…"/>` — a `<TEMPLATE>` inside `<LINKEDITORS>` is the 400.
> Re-`PUT` the corrected GOM; nothing else needs undoing. *(Observed twice on two projects,
> 2026-08-27.)* Three more shapes are rejected the same way `[core]`: a bare `<LANGINFO>` directly inside an
> `<ENTRY>` of COMBOBOX / CHECKBOX / RADIOBUTTON / LIST (`<ENTRY>` takes only a `<LANGINFOS>` block);
> `hFill` on `FS_CATALOG` (fixed value, "Unsupported attribute"); `<TEMPLATES>` on `CMS_INPUT_LINK`
> (link editors are allow-listed with `<LINKEDITORS>`). An `FS_CATALOG` `<TEMPLATES>` without
> `type="section"` or `type="link"` fails verification instead ("Must define the type of templates.").

**Further traps when writing a GOM** `[observed]` (`0.0.25-beta`, 2026-10-14):
- The root is `<CMS_MODULE>` with the editors as direct children. Wrapping them in `<FORM>` answers `400 Form elements must be named!`.
- A link template that an `FS_CATALOG` (`<TEMPLATES type="link">`) or a link editor names must exist before the `PUT`; otherwise the write answers `500`. Create order: link templates, section templates, page templates, then the whitelist of a content area.
- Creating a template is `POST` (create), then `PUT …/gom`, then `PUT …/channel-sources/html`.
- **Restructuring a form that already has content works in place** `[observed]` (2026-11-04, FirstSpirit 2026.11,
  nine templates with filled pages): a `PUT …/gom` that wraps the existing editors in `<CMS_GROUP>` blocks and
  changes labels keeps every stored value, as long as the editor names stay the same; the page content read back
  unchanged. A `<LANGINFO>` listed twice for one language is merged by the server, not rejected. Rename an editor
  and its content is gone: for that, add the new editor, copy the values over `PATCH …/form/…`, then remove the old one.

### Read Parsed Form Summary (read-only)
Returns JSON list of editors with name, type, description — no content values:
```bash
curl -s -K "$FS_CURLRC" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/gom/form"
```
Response:
```json
{
  "editors": [
    {"name": "st_headline", "type": "CMS_INPUT_TEXT", "description": "The main headline"},
    {"name": "st_text", "type": "CMS_INPUT_DOM", "description": null},
    {"name": "st_image", "type": "FS_REFERENCE", "description": null}
  ]
}
```
`description` is the `description` attribute of the editor's `<LANGINFO>` (`<LANGINFO lang="*" label="Headline" description="The main headline"/>`),
not the label; an editor without that attribute answers `null`. [core]

### Common GOM Elements

```xml
<!-- Text input (single-line or multi-line) -->
<CMS_INPUT_TEXT name="st_headline" hFill="yes" singleLine="yes" useLanguages="yes">
    <LANGINFOS><LANGINFO lang="*" label="Headline"/></LANGINFOS>
</CMS_INPUT_TEXT>

<!-- Textarea (multi-line, no formatting) -->
<CMS_INPUT_TEXTAREA name="st_description" hFill="yes" useLanguages="yes">
    <LANGINFOS><LANGINFO lang="*" label="Description"/></LANGINFOS>
</CMS_INPUT_TEXTAREA>

<!-- Rich text (DOM editor) -->
<CMS_INPUT_DOM name="st_richtext" hFill="yes" useLanguages="yes">
    <LANGINFOS><LANGINFO lang="*" label="Content"/></LANGINFOS>
</CMS_INPUT_DOM>

<!-- Number -->
<CMS_INPUT_NUMBER name="st_count" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Count"/></LANGINFOS>
</CMS_INPUT_NUMBER>

<!-- Date -->
<CMS_INPUT_DATE name="st_date" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Date"/></LANGINFOS>
</CMS_INPUT_DATE>

<!-- Toggle/Boolean -->
<CMS_INPUT_TOGGLE name="st_active" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Active"/></LANGINFOS>
</CMS_INPUT_TOGGLE>

<!-- Combobox (single-select dropdown) -->
<CMS_INPUT_COMBOBOX name="st_color" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Color"/></LANGINFOS>
    <ENTRIES>
        <ENTRY value="red"><LANGINFOS><LANGINFO lang="*" label="Red"/></LANGINFOS></ENTRY>
        <ENTRY value="blue"><LANGINFOS><LANGINFO lang="*" label="Blue"/></LANGINFOS></ENTRY>
    </ENTRIES>
</CMS_INPUT_COMBOBOX>

<!-- Checkbox (multi-select) -->
<CMS_INPUT_CHECKBOX name="st_tags" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Tags"/></LANGINFOS>
    <ENTRIES>
        <ENTRY value="featured"><LANGINFOS><LANGINFO lang="*" label="Featured"/></LANGINFOS></ENTRY>
        <ENTRY value="new"><LANGINFOS><LANGINFO lang="*" label="New"/></LANGINFOS></ENTRY>
    </ENTRIES>
</CMS_INPUT_CHECKBOX>

<!-- Radiobutton (single-select) -->
<CMS_INPUT_RADIOBUTTON name="st_layout" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Layout"/></LANGINFOS>
    <ENTRIES>
        <ENTRY value="left"><LANGINFOS><LANGINFO lang="*" label="Left"/></LANGINFOS></ENTRY>
        <ENTRY value="right"><LANGINFOS><LANGINFO lang="*" label="Right"/></LANGINFOS></ENTRY>
    </ENTRIES>
</CMS_INPUT_RADIOBUTTON>

<!-- List (multi-select list) -->
<CMS_INPUT_LIST name="st_categories" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Categories"/></LANGINFOS>
    <ENTRIES>
        <ENTRY value="news"><LANGINFOS><LANGINFO lang="*" label="News"/></LANGINFOS></ENTRY>
        <ENTRY value="blog"><LANGINFOS><LANGINFO lang="*" label="Blog"/></LANGINFOS></ENTRY>
    </ENTRIES>
</CMS_INPUT_LIST>

<!-- Reference (to media, page, etc.) -->
<FS_REFERENCE name="st_image" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Image"/></LANGINFOS>
    <FILTER>
        <ALLOW type="MEDIA"/>
    </FILTER>
</FS_REFERENCE>

<!-- Catalog (repeating cards). No hFill: FS_CATALOG always fills (fixed value, the attribute is
     rejected as unsupported). TEMPLATES needs type="section" or type="link" or the GOM fails verification. [core] -->
<FS_CATALOG name="st_slides" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Slides"/></LANGINFOS>
    <TEMPLATES type="section">
        <TEMPLATE uid="slide_card"/>
    </TEMPLATES>
</FS_CATALOG>

<!-- Dataset reference -->
<FS_DATASET name="st_product" hFill="yes" useLanguages="no">
    <LANGINFOS><LANGINFO lang="*" label="Product"/></LANGINFOS>
</FS_DATASET>

<!-- Rich text with an allow-list of format templates AND of link templates -->
<CMS_INPUT_DOM name="st_body" hFill="yes" useLanguages="yes">
    <LANGINFOS><LANGINFO lang="*" label="Body"/></LANGINFOS>
    <FORMATS>
        <TEMPLATE name="b"/>              <!-- FORMATS takes TEMPLATE … -->
        <TEMPLATE name="i"/>
    </FORMATS>
    <LINKEDITORS>
        <LINKEDITOR name="internal_link"/> <!-- … LINKEDITORS takes LINKEDITOR, never TEMPLATE -->
    </LINKEDITORS>
</CMS_INPUT_DOM>

<!-- Link. Link templates are allow-listed with LINKEDITORS, exactly as in CMS_INPUT_DOM;
     CMS_INPUT_LINK has no TEMPLATES child (unsupported tag → 400). [core] -->
<CMS_INPUT_LINK name="st_link" hFill="yes" useLanguages="yes">
    <LANGINFOS><LANGINFO lang="*" label="Link"/></LANGINFOS>
    <LINKEDITORS>
        <LINKEDITOR name="internal_link"/>
    </LINKEDITORS>
</CMS_INPUT_LINK>

<!-- Group (visual grouping, no data) -->
<CMS_GROUP>
    <LANGINFOS><LANGINFO lang="*" label="Settings"/></LANGINFOS>
    <!-- nested editors here -->
</CMS_GROUP>
```

---

## Rules

Rules define validation, visibility, and computed behavior. Sent and received as **raw XML** with Content-Type `application/xml`.

### Read Rules
```bash
curl -s -K "$FS_CURLRC" \
  -H "Accept: application/xml" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/rules"
```

### Write Rules
```bash
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: application/xml" \
  -d '<RULES>
    <RULE when="ONSAVE">
        <WITH>
            <NOT>
                <PROPERTY name="EMPTY" source="st_headline"/>
            </NOT>
        </WITH>
        <DO>
            <VALIDATION scope="save">
                <PROPERTY name="VALID" source="st_headline"/>
                <MESSAGE lang="*" text="Headline is required"/>
                <MESSAGE lang="DE" text="Überschrift ist erforderlich"/>
            </VALIDATION>
        </DO>
    </RULE>
</RULES>' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/rules"
```

### Empty Rules
```bash
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: application/xml" \
  -d '<RULES/>' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/rules"
```

### Important: Rules XML must follow the FirstSpirit Rules schema exactly.
Consult the FirstSpirit ODFS documentation (or `firstspirit-templating-reference`) for Rules syntax — never construct Rules from memory.

---

## Channel-Sources

Channel-Sources contain the HTML/output template code. Sent and received as **raw text** with Content-Type `text/plain`.

### Read Channel-Source
```bash
curl -s -K "$FS_CURLRC" \
  -H "Accept: text/plain" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/channel-sources/html"
```

### Write Channel-Source

An **empty body cannot be written**: `PUT …/channel-sources/{ts}` with no content answers `400` "request body is
missing". A template that has nothing to say in a channel keeps the channel as created (or says so deliberately with
`#global.stopGenerate`, see `firstspirit-template-design`) `[observed]` 2026-12-14 (FirstSpirit 5.2.261216).

Template code goes in a **file**, never inline in `-d '…'`: a single apostrophe in the markup
(`$CMS_VALUE(#nav.label)$'s`, a German quote) ends the shell string. Same rule as for JSON.

```bash
# hero_teaser.html
$CMS_IF(!st_headline.isEmpty)$
<section class="hero">
    <h1>$CMS_VALUE(st_headline)$</h1>
    $CMS_IF(!st_text.isEmpty)$
    <div class="hero__text">$CMS_VALUE(st_text)$</div>
    $CMS_END_IF$
    $CMS_IF(!st_image.isEmpty)$
    <img src="$CMS_REF(st_image)$" alt="$CMS_VALUE(st_headline.convert2)$" />
    $CMS_END_IF$
</section>
$CMS_END_IF$
```

```bash
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: text/plain" \
  --data-binary @hero_teaser.html \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/channel-sources/html"
```

**The loop that keeps REST-driven template work reviewable** (a site rebuild ran
about fifty templates through it `[observed]`):

1. **GET and keep** the current source in a git-tracked directory before every PUT. The PUT
   replaces the whole channel; there is no server-side history you can diff against.
2. **Balance-check before PUT:** every `$CMS_IF$` has its `$CMS_END_IF$`, `$CMS_FOR$` /
   `$CMS_END_FOR$`, `$CMS_SET(x)$` block form / `$CMS_END_SET$`, `$CMS_SWITCH$` /
   `$CMS_END_SWITCH$`, `<CMS_ARRAY_ELEMENT>` pairs and `<![CDATA[ … ]]>` inside
   `<CMS_HEADER>`. The endpoint accepts unbalanced code; the preview fails later.
3. **PUT**, then a human redeploys or previews and checks the page. Template changes do not
   show in the delivered site until generation runs.
4. **GET again** into the same directory and commit, so the repository is the export.

Note that only channel sources travel this way. GOM and Rules have their own endpoints, and
database-schema templates expose no channel source over REST at all (the schema collection can
only be listed).

### List Available Channel-Sources
```bash
curl -s -K "$FS_CURLRC" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/hero_teaser/channel-sources/"
```

### Determine Template-Set UID
```bash
curl -s -K "$FS_CURLRC" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/template-sets/"
```
Use the `uid` value (e.g., `html`) as `{templateSetUid}`.

---

## Full Workflow

Complete example: Create a Section Template with form, rules, and HTML output.

Steps 3–5 are independent and **must be sent as parallel tool calls**.

```bash
source .env

# 1. Create template
curl -s -K "$FS_CURLRC" \
  -X POST -H "Content-Type: application/json" \
  -d '{"uid":"cta_button","name":"CTA Button","description":"Call-to-action button"}' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/"

# 2. Verify the template exists (HTTP 200) before calling any sub-endpoints.
#    The listing alone is not a reliable existence proof — always confirm with a direct GET.
curl -s -K "$FS_CURLRC" \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/cta_button"

# 3. Set GOM (∥ with 4 and 5 — send as parallel tool calls)
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: application/xml" \
  -d '<CMS_MODULE>
    <CMS_INPUT_TEXT name="st_label" hFill="yes" singleLine="yes" useLanguages="yes">
        <LANGINFOS><LANGINFO lang="*" label="Button Label"/></LANGINFOS>
    </CMS_INPUT_TEXT>
    <CMS_INPUT_TEXT name="st_url" hFill="yes" singleLine="yes" useLanguages="no">
        <LANGINFOS><LANGINFO lang="*" label="URL"/></LANGINFOS>
    </CMS_INPUT_TEXT>
    <CMS_INPUT_COMBOBOX name="st_style" hFill="yes" useLanguages="no">
        <LANGINFOS><LANGINFO lang="*" label="Style"/></LANGINFOS>
        <ENTRIES>
            <ENTRY value="primary"><LANGINFOS><LANGINFO lang="*" label="Primary"/></LANGINFOS></ENTRY>
            <ENTRY value="secondary"><LANGINFOS><LANGINFO lang="*" label="Secondary"/></LANGINFOS></ENTRY>
        </ENTRIES>
    </CMS_INPUT_COMBOBOX>
</CMS_MODULE>' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/cta_button/gom"

# 4. Set Rules (∥ with 3 and 5)
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: application/xml" \
  -d '<RULES>
    <RULE when="ONSAVE">
        <WITH><NOT><PROPERTY name="EMPTY" source="st_label"/></NOT></WITH>
        <DO>
            <VALIDATION scope="save">
                <PROPERTY name="VALID" source="st_label"/>
                <MESSAGE lang="*" text="Label is required"/>
            </VALIDATION>
        </DO>
    </RULE>
</RULES>' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/cta_button/rules"

# 5. Set Channel-Source HTML (∥ with 3 and 4)
curl -s -K "$FS_CURLRC" \
  -X PUT -H "Content-Type: text/plain" \
  -d '<a href="$CMS_VALUE(st_url)$" class="btn btn--$CMS_VALUE(st_style)$">
    $CMS_VALUE(st_label)$
</a>' \
  "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/templates/section-templates/cta_button/channel-sources/html"

# 6. Verify all components (∥ — send GOM/rules/channel-sources GETs as parallel tool calls)
```
