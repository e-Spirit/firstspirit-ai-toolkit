---
name: firstspirit-template-design
description: >-
  Design principles and review guidance for FirstSpirit templates. Use whenever creating, reviewing, fixing or auditing FirstSpirit templates and their output channels: page, section, format and link templates, input components and forms (GOM), headless and CaaS, content modelling, editorial usability (editorId so editors can select a section, edit text in place and crop a picture in the ContentCreator preview; snippets so lists show content, not the template name; a preview image so editors pick the right template), localisation, cutting HTML into templates, chapters and anchors on a long page. Trigger it for any template task, also a channel handed over to correct — e.g. "build a section template", "review this template", "which input component should I use", "turn this HTML into FirstSpirit templates", "editors cannot select the section or crop the picture", "the catalog shows every entry under the template name", "editors pick the wrong template". Pair with firstspirit-technical-tone-of-voice for prose.
metadata:
  source-commit: "1923994"
  published: "2026-12-17"
  toolkit-version: "0.11.0"
---

> **Beta.** Early public release. Feedback welcome; behaviour and structure may change.

# FirstSpirit template design

Design judgement for FirstSpirit template development, for two jobs: building templates well, and reviewing templates against a consistent standard. The principles below state what to aim for and how to tell whether a template meets it. The detail behind them (component catalogue, tag syntax, datatype mapping, naming tables) lives in `references/`, loaded when a specific question comes up.

## How to use this skill

- **Generating.** Apply the principles as you design a template. Reach into `references/` for the concrete syntax, the right input component, or the correct prefix.
- **Reviewing.** Read each principle's "good looks like" line as a check against the template in front of you. Name what is missing or wrong, and point to the convention it breaks.

A template can be technically correct and still be a poor design. These principles are about the design, not the syntax. When a principle and a project's own house rules disagree, the project's rules win; note the difference rather than silently overriding it.

## Know the output mode and client first

Several principles below change depending on two things. Settle both before applying the rest.

- **Output mode.** Classic projects generate HTML or similar files. Headless projects deliver JSON, usually through CaaS, where FirstSpirit renders the JSON in a fixed setup and nests components into each other. The output mode changes naming (principle 7) and template structure (principle 4).
- **Client.** Much of the established template material uses the SiteArchitect, the Java client. Templates can also be built in the ContentCreator with the Development Tools MicroApp, which has its own installation (`firstspirit-installation`, `development-tools.md`). Treat SiteArchitect-specific steps with that in mind.
- **What the client stores.** Before you build a format template or an import for an editor's content (lists, tables, links in a DOM field), create one sample by hand in the client and read the stored form back (over REST or an export). Design against that form, not against the HTML you would write yourself: a list in FirstSpirit is a `<ul>` with list properties, not an `<ol>` (`[observed]` 2026-10-09), and a home-made format template or counter for the "missing" element is a detour that has to be removed later. When a format template is dropped from a GOM's `FORMATS`, remove the reference first and the template second, or the reference dangles.
- **A sample for a field type that has no template yet.** The advice to create one sample by hand first needs a field
  to make it in, and for a table (or any new editor type) that field does not exist before the template does. Create a
  scratch template with only that field, make the sample there, read it back, and delete the scratch template.
  `[observed]` 2026-12-14 (FirstSpirit 5.2.261216).

## Principles

### 1. Keep content and presentation separate

The page template holds the fixed layout and everything shown on every page of this type, including the navigation reference from the site structure. Section templates hold everything an editor supplies. The split is the whole point of the model: editors work on content, developers own presentation.

Good looks like: nothing an editor needs to change is hard-coded in the page template, and nothing structural is left for an editor to get wrong in a section.

### 2. Put once-only content in the page template

Sections repeat on a page without limit, so anything that should appear exactly once belongs in the page template, not a section. The page title is the standard example.

Good looks like: single-occurrence elements live in the page template; sections carry only what can sensibly recur.

### 3. Constrain what can go where

A content area can be restricted to the section templates that make sense in it. Use that. Allowing every section everywhere pushes layout decisions onto editors and invites broken pages.

The same applies inside rich text. A format template offered in a `CMS_INPUT_DOM` cannot be limited in how often it is used (`[verify]`), so whitelist the formats and link types a field may use, and give anything that must occur once or sparingly on a page, such as the `h1`, its own component instead of a DOM format. A heading format that is never used in content is then expected, not a gap.

Good looks like: each content area allows only the sections it should, so an editor cannot place a section where it does not belong; every rich-text field whitelists its formats; once-only elements are components, not formats.

### 4. Match template structure to how it is consumed

How content is consumed shapes how templates should nest. In a classic HTML project, structure serves the rendered page. In a headless project delivered through CaaS, FirstSpirit renders the JSON in a fixed setup and nests components into each other, so deep nesting becomes awkward for the frontend. For a project that targets CaaS, keep nesting flatter and shape it around what frontend developers need to consume.

Good looks like: in headless projects, component nesting is shallow and predictable for the frontend; in classic projects, structure follows the page.

### 5. Choose the input component for the editor's task, not the data

Start from how the editor thinks about the field and what makes their job clear and safe, then pick the component whose behaviour and resulting datatype fit. Toggle, combo box, radio buttons and a checkbox can all express a choice; they are not interchangeable for the editor or for the dependency they create. Filter selectable objects (for example with the `FILTER` tag on `FS_REFERENCE`) so only valid options appear.

Good looks like: the component matches the editorial intent, yields the right datatype and dependency, and offers only valid choices. See `references/choosing-an-input-component.md` for the editor need to component table, and `references/components-and-tags.md` for the catalogue and the datatype mapping.

### 6. Make the form clear, guiding and safe for the editor

The form is the editor's workspace, so design it for them. Label each component clearly: the label is the field name the editor reads. Use the component description as help; it shows on mouseover as a tip. In AI Suite projects, the description is also used to carry prompts or instructions for an assistant, so treat it as a working field, not decoration (`[verify]` against the AI Suite documentation). Keep a long form navigable. Use `CMS_GROUP` to gather fields that belong together, and tabs to give the editor a concise overview, so they can see where their content goes. This matters most in complex, content-heavy templates. Group an image's fields together, for example the reference, a caption and a styling toggle, or put all metadata in one tab that a different person or an assistant fills. Use an in-form label (`CMS_LABEL`) where the editor needs an instruction in place.

Then use default values, dynamic forms and validation so the form shows only what is relevant and an editor cannot easily produce broken output. Rules do four jobs: validate a field, show or hide it, make it editable or locked, and set or calculate its value. Their targets are single fields or whole groups, so a rule can reveal an entire tab from a toggle (show the image tab only when the editor turns an image on) or restrict a tab to the editors who should maintain it, such as a metadata tab tied to a group-membership check (`IN_GROUP`).

Rules are an editor-layer mechanism. They shape the form in ContentCreator and SiteArchitect, but they do not apply to content set by a script or the API, which can bypass validation (practice, `[verify]`). So use rules to guide and structure the editor, not as a security control or a guarantee for sensitive data. Expect the same in AI Suite: if an assistant fills the form through the API, a rule will not constrain it, so the constraint belongs in the prompt, not in a rule applied afterwards.

Three design points matter more than the syntax. First, choose the restriction level deliberately. `INFO`, the default, shows the message as a hint under the field with no further consequence. `RELEASE` blocks release of the page the violation sits in, while still letting the editor save and fix it later. `SAVE` blocks saving altogether, so use it sparingly and only where it truly matters, or the form becomes painful to work in. Mark a field required with a not-empty validation at the level you have chosen; do not reach for the legacy `allowEmpty` attribute, which predates rules and cannot express a conditional or per-language requirement. Second, hide what does not apply rather than leaving it editable, so the form stays small and the editor is not faced with dead controls, and constrain catalog or index sizes with rules where the layout needs a minimum or a maximum. Third, mind the validation inversion: a validation fires when its condition evaluates to false, so a "must not be empty" check is written by negating the empty test, and getting this backwards passes exactly when it should fail, and fails quietly.

The rule patterns themselves live in the firstspirit-templating-reference skill's rules references (validation, visibility, editability, value manipulation, and the real-world combinations). Reach there for the XML; keep the design decision here.

Good looks like: fields are clearly labelled and grouped so the editor can see where their content goes, descriptions help the editor (and carry assistant instructions in AI Suite projects), the restriction level fits the workflow, required fields are validated, irrelevant fields are hidden rather than disabled, sensible defaults are pre-filled, and rules are used to guide the editor rather than to secure data or constrain API or assistant input.

### 7. Name for traceability, and fix naming debt at once

Prefixes let you read a variable's origin and purpose from its name. They serve two practical ends: they make debugging easier, and they stop you fetching a value from the wrong context by accident. For example, if a page template and a section nested in it both have a `headline`, an empty section value can silently resolve to the page's value; distinct prefixes prevent that. Keep reference names lower case, English, underscore-separated and short, and correct a wrong reference name immediately. Reference names are developer-facing and stable; display names follow business and editorial-language demands.

Output mode changes this. The prefix convention matters most when the output is HTML or similar. In a pure headless project the variable names surface in the JSON and frontend developers prefer clean keys, so the convention is not always applied. Decide per project, by agreement with the frontend team.

Templates themselves carry no type prefix, so their role is read from where they sit: group them in folders named for that role (cards, entries, formats, render templates). A reader, and a diagnostic, classifies a template by its folder and name before anything else; a flat template store makes every later review guess.

Good looks like: in classic projects, variables carry the correct prefix and reference names follow the convention; in headless projects, naming keeps the JSON clean while keeping contexts unambiguous; templates sit in folders that name their role. See `references/naming-and-conventions.md`.

### 8. Reuse instead of repeat

Factor recurring template code into a format template. Prefer template code over a script. Use the global content area for content shared across pages, and read shared values rather than copying them. A global content area renders itself: its template holds the output for everything it covers, and the page template only places it with `$CMS_VALUE(#global.gca("REFERENCE_NAME"))$`, never by looping through its form data (`references/global-content-areas.md`) `[odfs]`.

Good looks like: no copy-pasted template logic, shared code lives in a format template, and cross-page content comes from the global content area rather than being duplicated.

### 9. Centralise what should stay consistent

Settings that several templates depend on, such as a date format, belong in project settings, maintained once. Repeating them per template guarantees they drift.

Two more things to keep in one place. Define only the media resolutions that templates render: every resolution in the project settings is a crop the editor may have to make on every image. And in a master project that is rolled out to cloned projects, keep content shared across all projects (a dictionary, legal text) and content each clone replaces (a logo) in separate templates, so a clone changes one without touching the other.

Good looks like: shared formats and configuration are read from project settings, not redefined in each template; no resolution exists that no template uses; in a master, shared and clone-specific content do not share a template.

### 10. Write display names and descriptions for the editor

Display names and template descriptions are how an editor picks the right template or section, so write them for the editor, not only for developers. Give each template a meaningful, unique, language-independent description and a clear display name, and give site store folders proper display names.

The other half of the choice is what the editor does not see. Keep every template an editor never chooses out of their way. Page and link templates have a selection-list switch on the Properties tab (*In selection list: hide*, *Hide in selection list*); section and table templates are kept out by the content areas and `TEMPLATES` lists that admit them, format templates by the `FORMATS` whitelist of each DOM field (facts in `firstspirit-templating-reference`, `templates/template-properties.md`). In a master project this also covers the global content templates whose pages ship inside the master. A hidden template needs no snippet and no editor-facing description; a technical template that is visible is a finding, because it appears in the ContentCreator chooser next to the real ones.

Good looks like: an editor can choose the right template from its name and description alone, the chooser shows nothing technical, and the site map is readable.

### 11. Model structured and repeated content as data, and respect its dependencies

Content that is structured, repeated across pages, or queryable belongs in the content store as datasets, output through content projection, not rebuilt as page-bound sections. Follow the schema naming conventions (tables plural, rows singular). How a projection is wired and paginated (entries per page, generated page group, the PageGroup function) is a fact question for the firstspirit-templating-reference skill's templates references (content-projection, page-group).

Model the relations deliberately. A parent that owns an ordered list of children carries an `FS_INDEX` over the child table (1:n, editor order kept). A child that belongs to one parent and must be found by it in a query, in content projection or in CaaS carries an `FS_DATASET` linked to a foreign key of the schema (n:1). Do not do both for the same relation. Controlled values that several tables or projects share (a category, a status, an owner) are a small table with a `key` column and translated names, not an `<ENTRIES>` list repeated in each form; a database-backed combobox with `<KEY>` then stores that key. Components may reference a table in any schema of the project, but a query joins only tables of its own schema, so keep tables that must be joined in one schema and split schemas by who maintains and consumes them (Remote Data needs the shared schema in the source project's standard layer). A key must be unique and rules cannot see other rows: uniqueness is enforced by whatever writes the rows (editor discipline, seed script, REST client), and the documentation names it. Use one ordering mechanism per relation, the index order or an `order` column, never both. Decide `useLanguages` per column: a key is never translated, a display name usually is, and a language-dependent component needs one physical column per language, which also means a newly added project language gets no data until its columns exist. Do not make a column mandatory in the schema editor (*Allow empty value* off): the dataset then cannot be saved and the editor sees the database's error, not a hint. Express "required" as a not-empty rule on the form, as for any other field (principle 6). Decide per dataset reference whether it maps onto a foreign-key relation (the database knows the link, queries and aggregation can use it) or onto a column (editorial only); an `FS_INDEX` never maps onto a relation. The facts behind this (column types, what each component stores, foreign keys, queries, Remote Data) are in the firstspirit-templating-reference skill's `gom/database-schema.md`.

Structured content nests, and the nested pieces have dependencies: a component that points at another object needs that object to exist first. An `FS_CATALOG` restricted to a section template cannot be saved until that template exists. A person building the template in the client is guided to create the inner object as they go, so this stays invisible, but it bites on programmatic writes through the API or REST, where nothing stops a broken reference being saved. There the order must be deliberate: create dependencies before the things that point to them, delete in the reverse order, and confirm a destructive or side-effectful write before running it. The write mechanics live in the firstspirit-rest-api skill; the dependency thinking lives here.

For database content the chain is: schema, then its table templates (with foreign keys between them), then one data source per table template, then rows. Rows of a vocabulary table come before the rows that reference them; when the child holds the `FS_DATASET`, the parent row exists first; when the parent holds the `FS_INDEX`, the child rows exist first. Delete in reverse, and for a table template that means the data source first, then the template. The data source goes first (why the server insists on that order: `firstspirit-templating-reference`, `gom/database-schema.md`). A foreign key marked *Aggregation* deletes and releases the linked datasets with their owner. In code, a row has two faces: the `Entity` is the raw record, the `Dataset` is the Content Store element that wraps it with its table template, form data and per-language release state. Change values through the dataset's form data and save the dataset; writing the entity directly bypasses the form mapping.

Good looks like: structured or reusable content is modelled once in the content store and projected where needed; and every reference resolves to an object that already exists, created inner-first and removed outer-first, with destructive API or REST writes confirmed.

### 12. Avoid deprecated and removed components

Do not build new templates on components that have been deprecated or removed. The trap, especially in doc-driven or headless work, is that deprecated components stay in the ODFS and keep working, so a documentation search surfaces them as if they were a live choice. The component existing in the docs is not the same as it being current.

There are two cases. `FS_LIST` is removed (versions in `firstspirit-templating-reference`, `references/deprecated.md`), and its replacement depends on the FS_LIST type. A larger group of older `CMS_INPUT_*` components (`PICTURE`, `FILE`, `PAGEREF`, `LINKLIST`, `CONTENTLIST`, `OBJECTCHOOSER`, `TABLIST`, and others) is deprecated and consolidated into the `FS_*` components. For example, image selection is `FS_REFERENCE` with a `picture` filter, not `CMS_INPUT_PICTURE`. Treat the ODFS deprecated list as the authority, and check it before adopting any component you have not used recently.

The full list, with the replacement for each component, is `firstspirit-templating-reference/references/deprecated.md`; this skill's `references/deprecated.md` holds the design view only. Note the scope: this principle is about keeping new templates clean. Migrating a removed component in an existing project is specialist, multi-step, cross-version work that sits outside this skill, so the review flags it for a FirstSpirit expert rather than planning it here. In practice this is rare, since the affected components are very old.

The same goes for syntax that the product has superseded, such as the pre-5.2 rule blocks (`<ON_EVENT>`, `<ON_SAVE>`, `<ON_RELEASE>`) in place of `<RULE>`, or old script visibility code: do not copy it from legacy projects or older documentation. The templating-reference skill lists the superseded forms next to the components.

Good looks like: no deprecated or removed components, and no superseded rule or script syntax, in new templates. Where an existing project still contains one, it is flagged for a FirstSpirit expert, not migrated as part of the review.

### 13. Document the template set as you build it

When you create a template, or a set of templates, produce a documentation alongside it. Capture the instruction that drove the work — the prompt, a wireframe, a spec or a ticket — and then the template set itself: which templates, organised by store type (page, section, format and link templates, scripts, database schemas, workflows), and for each form the components, their variables, whether each value is language-dependent, and whether it is required and how that is enforced.

This does two jobs. It gives the template designer a point to intervene: the documentation is a plan they can read, correct and sign off before anything is written, which matters most on programmatic API or REST writes where no client guides the build (principle 11). And it leaves the project documented — a record of what was built and why, that a later developer or editor can read instead of reverse-engineering the forms.

Produce it before the build where the designer needs to approve, and keep it in step with the result afterwards; a documentation that has drifted from the templates is worse than none. Remember that a required field is enforced with a not-empty validation rule at a restriction level the developer chooses (principle 6) — not with the legacy `allowEmpty` attribute — so record both the requirement and the level that enforces it.

The pattern to fill in — the store-type inventory, the per-component table (variable, label, component, datatype, language, required), and the build order — is in `references/template-documentation.md`.

Good looks like: every generated template set ships with a documentation that states the originating instruction, lists the templates by store type, and for each form records the components with their variables, language settings and requirement status; the designer has had a chance to correct it before any write; and the documentation matches the templates that exist.

### 14. Decide language per component, and keep the two language dimensions apart

FirstSpirit has two separate language dimensions, and conflating them is the usual mistake. One is the editor-facing language of labels, display names and descriptions; the other is `useLanguages`, whether the content itself is translated or held once for all languages. Settle each deliberately.

Editor-facing text can be given per project language, with a default (fallback) language marked `*`; unspecified languages fall back to it, so only the default has to be filled in. Reference names stay single and English regardless (principle 7).

For content, decide `useLanguages` per component. Link templates are never translated (`useLanguages="no"`). Format templates are language-neutral, unless one is used as a render template whose output branches on `#global.language`. For input components the rule of thumb is to assume the content is translated unless the context makes clear it is not — dates, names, visual settings (image position, colour, theme) and access flags are the common language-neutral cases. It is a pattern, not a hard rule.

Catalog and index are the subtle case. The rule is at most one language-dependent level per nesting chain: `useLanguages="yes"` stores deviating values per language, and you may set it at a single level of a nested catalog only. Where you set it decides what varies — a language-dependent *field* inside a language-neutral catalog gives the same entries with translated values (the common setup), whereas a language-dependent *catalog* gives each language its own independent set of entries. Two or more language-dependent levels is the polyglot hierarchy FirstSpirit no longer honours: `forbidPolyglotDataHierarchy="yes"` interprets the inner level as language-independent; no error is raised. The parameter's own default is `no`; projects created with 5.2R5 or later disallow the nesting through a project setting, and the parameter counts only where that setting is enabled `[odfs]` (the reference's `gom/parameters.md`). Turning that setting on in a legacy project that already has nested language-dependent content can lose data `[odfs]`, which is an expert migration, not new-template design (principle 12).

Good looks like: editor-facing languages and content language-dependence are decided separately; every translatable field is `useLanguages="yes"` and every clearly language-neutral field is `"no"`; links and format templates are language-neutral except for explicit `#global.language` render logic; and each catalog carries a single language-dependent level, placed to give either a translated shared list or a per-language list as intended, never nested language dependence. See `references/localisation.md`.

### 15. Make HTML output testable, editable and readable by default

Give every output of a variable that can be empty a default (`$CMS_VALUE(var, default:"")$`) unless an `$CMS_IF$` around it handles the empty case; an element that carries `editorId` gets a substitute such as `&nbsp;` instead, or ContentCreator draws no frame (`firstspirit-contentcreator-extensions`, `editing-in-the-preview.md`). Set `editorId` on every HTML output channel unless the project says otherwise: on the outer element of each section, on text fields with the component's name (`editorName:"st_headline"`, inline editing), and on every picture reference with its resolution; where no element exists, leave a comment that says so, and let the developer decide between a preview-only element and no inline editing. Other component types are edited inline only when the developer specifies it. Render with line breaks and indentation; remove unwanted blank lines with `$CMS_TRIM$`, not by collapsing the output (practice, `[verify]`; details in `references/output-conventions.md`).

One syntax rule belongs in the same check because it breaks the whole page: the template language has **no ternary operator**. `cond ? a : b`, which code generated from JSP, Twig or JavaScript brings in, stops the parser at the `?` and the page prints the template's tags as text; the inline form is `if(cond, a, b)` (`firstspirit-templating-reference`, `templates/variables-conditionals.md`). Search a handed-over channel for ` ? ` before reviewing anything else.

Three further defaults keep the output clean. Where a template has nothing to render in a channel, say so with `#global.stopGenerate` instead of leaving an empty channel source; an empty channel reads as unfinished, a stop reads as a decision. The same stop answers what a page does in a language it is not translated in, and the preview of the current state does not replace a look at the generation log (both in `references/output-conventions.md`). Output a rich-text field that allows lists through `.normalize` (`firstspirit-templating-reference`, DOM output), or an editor's list arrives wrapped in a paragraph. And tick each format template's *Section* box (Properties tab) when its HTML is a block and leave it clear for inline formats (`firstspirit-templating-reference`, `templates/template-properties.md`); a block heading left as an inline format ends up inside a paragraph with nothing to catch it.

Good looks like: no `? :` ternary in any channel (`if(cond, a, b)` instead), no bare `$CMS_VALUE$` on a nullable field outside a condition, an `editorId` on each section, text field and picture or a comment saying why it is missing, a deliberate choice for any other inline editing, a stop on every channel a template does not serve, normalised DOM output, formats whose conversion matches their HTML, and output that is readable in the preview.

### 16. Give every editor-facing template a snippet, and a preview image where the editor chooses among variants

The snippet (label, extract, thumbnail) is what the editor sees for each individual section or page in lists, search results and selection dialogs; it is built from the content (a catalog of cards without snippets cannot be told apart). Define it with the form: the label is the field that names the object, the extract adds meaning, the thumbnail is set only where the form has an image field. Guard optional inputs and escape the result. A section, page or table template an editor opens, an `FS_CATALOG` item template and a link template without a snippet is unfinished; a hidden technical template is not (`references/snippets.md`). Snippets cannot be created over REST (`[observed]` 2026-10-16): write the expressions down and hand them over.

The preview image is the other picture the editor meets: it belongs to the template, not to the content, and is shown when the editor picks a template among several to create a section, page or table. It matters in proportion to the number of options, and most where several variants of one thing exist, because names alone do not tell four hero variants apart (`references/preview-image.md`).

Good looks like: each editor-facing template has a label that identifies the object, an extract where one adds meaning, and a thumbnail only where an image field exists; every template an editor chooses among several has a preview image that shows what it does.

## References

- `references/naming-and-conventions.md`: reference and display names, variable prefixes and when they apply, database schema naming, reuse do's.
- `references/components-and-tags.md`: stores, page and section templates, input component catalogue, datatype mapping, CMS tags, header functions.
- `references/choosing-an-input-component.md`: the editor's need mapped to the input component, what it returns, alternatives and cases to avoid, plus required fields, language dependence and layout.
- `references/deprecated.md`: the design view behind principle 12: why deprecated components are a trap, what is in and out of scope, how a review reports a hit; the list itself is in the templating-reference skill.
- `references/template-documentation.md`: the fill-in pattern for documenting a created template set — originating instruction, templates by store type, per-component table, build order.
- `references/common-language-to-fs-terms.md`: how customers and briefs word things ("component", "block", "header", "publish") and which FirstSpirit term each usually means, with the questions to ask when a word is ambiguous.
- `references/cutting-an-artifact.md`: turning an HTML example, wireframes, a design system or a description into templates: the default map from parts of the artifact to template kinds, the question tree when there is no artifact, and the decisions taken once for the whole project.
- `references/global-content-areas.md`: a global content area owns its output and the page template only places it; contexts and variables when the two meet.
- `references/snippets.md`: the snippet of a template (label, extract, thumbnail): which templates need one, what to put in each part, building and reviewing it.
- `references/preview-image.md`: the preview image of a template (principle 16), shown when the template is chosen to create content: when it matters, what to show, style of the reference projects. Not the snippet.
- `references/cutting-an-artifact.md` also holds the decisions for a long page: where the heading lives, where an anchor comes from.
- `references/output-conventions.md`: defaults for variables without a condition, `editorId` on sections, text fields and pictures (with a comment when no element exists), inline editing versus the whole form, indentation and trimming, and what a review of the template sources finds that the preview does not (visible text in a channel, scope of render templates, class names ContentCreator restyles, empty entries).
- `references/localisation.md`: the two language dimensions (editor-facing vs `useLanguages`), language-dependence by template and component type, and the catalog/index shared-structure behaviour.

For anything not covered here or in the references, the authoritative source is the ODFS (Online Documentation FirstSpirit). Some reference detail reflects the SiteArchitect and predates headless projects, so verify headless, CaaS, ContentCreator and AI Suite specifics against current documentation. This skill is a design reference, not a replacement for the FirstSpirit developer courses.

<!-- feedback-footer:v1 -->

## Feedback

Found something wrong, unclear, or missing? **Tell me in the chat — I'll log it for you**
(no form to fill). To report it yourself, open an issue on
this skill's repository.
