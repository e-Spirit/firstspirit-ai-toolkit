---
name: firstspirit-templating-reference
description: >-
  Lookup reference for FirstSpirit template development: template language ($CMS_VALUE$, $CMS_IF$, $CMS_FOR$, $CMS_REF$, $CMS_RENDER$, system objects, string operations, Navigation, PageGroup, MenuGroup, content projection), GOM input components (CMS_INPUT_*, FS_REFERENCE, FS_CATALOG, FS_INDEX, FS_DATASET), the datatype each yields, database schemas (table templates, queries, Remote Data), Rules, identifiers and casing, deprecated components, the Snippet tab (label, extract, thumbnail expressions), the preview image (Properties tab), where the editorId call goes, PDF output (Apache FOP). Use for exact syntax, the right input component, how to read a component's value in the output channel, or whether something is deprecated: "the preview prints my $CMS_ tags", "which component for a single choice", "is FS_LIST supported", "untranslated page still generated", "what goes in the snippet of a section template", "editorId parameters for a picture", "where do I set the image editors see when picking a template".
metadata:
  source-commit: "1923994"
  published: "2026-12-17"
  toolkit-version: "0.11.0"
---

> **Beta.** Early public release. Feedback welcome; behaviour and structure may change.

# FirstSpirit templating reference

A fast, factual **lookup** reference for FirstSpirit template development — the "what/how".
It answers the concrete questions that come up mid-task: exact tag syntax, the right input
component, the datatype a component yields and how to read it, the applicable rule, and whether
something is deprecated.

This skill states **facts about the language**. Design judgement (what good looks like, naming
conventions/prefixes) lives in `firstspirit-template-design`; scripting (BeanShell, Access API)
in `firstspirit-scripting`; the export's folder structure is a project-analysis topic (downstream analysis).

## How to use this skill

- **Look up, then stop.** Answer with the exact syntax, component, datatype, or rule and point
  into the reference file below — don't restate a whole catalogue inline.
- **Settle output mode and client when they change the answer.** Classic (HTML) vs. headless
  (JSON/CaaS) differs for some questions; so does SiteArchitect (the Java client) vs. ContentCreator (the
  focus of new features). Note which applies when it matters.
- **Defer design decisions.** When the real question is "which design is right" or "what should
  I name this", hand off to `firstspirit-template-design`.

## Most-common lookups

```
$CMS_VALUE(st_x)$                       output a field's value
$CMS_REF(st_x)$                         resolve a media/reference URL
$CMS_IF(...)$ … $CMS_END_IF$            conditional
$CMS_FOR(item, st_list)$ … $CMS_END_FOR$  iterate
$CMS_RENDER(template:"…")$              include another (format) template
```

- **Which component yields which datatype, and how to read it** → `references/datatypes.md`.
- **Is it deprecated / what replaces it** (e.g. `FS_LIST`, `CMS_INPUT_PICTURE`) →
  `references/deprecated.md`.
- **Reference-name (UID) and casing rules** → `references/identifiers-and-casing.md`.

## Interpreting a sync-export file

This skill explains what is **inside** an export's files; the export **structure** is a
project-analysis topic (downstream analysis) (store folders, `StoreElement.xml`, UID/`templateid` semantics).

| Export file | Holds | Interpret with |
|---|---|---|
| `GomSource.xml` | the GOM form (input components) | `references/gom/`, `references/datatypes.md` |
| `Ruleset.xml` | validation / visibility / editability / value rules | `references/rules/` |
| `ChannelSource_<set>_<channel>.<ext>` | one output channel (template language) | `references/templates/` |
| `SnippetHeader.txt`, `SnippetExtract.txt`, `SnippetThumb.txt` | the Snippet tab (label, extract, thumbnail) | `references/templates/snippets.md` |
| `StoreElement.xml`, `FS_*.txt`, store/folder layout | element identity & structure | → downstream analysis |

## References

Loaded on demand — read the file that matches the question.

### Core lookups
| File | Covers |
|---|---|
| `references/datatypes.md` | GOM component → stored datatype → output access (the spine) |
| `references/deprecated.md` | deprecated/removed components & usage → current replacement |
| `references/identifiers-and-casing.md` | reference-name (UID) rule; where casing matters |

### GOM — forms & input components (`references/gom/`)
| File | Covers |
|---|---|
| `structure.md` | `CMS_MODULE` wrapper, common attributes, `LANGINFOS`/`ENTRIES` |
| `text-inputs.md` | `CMS_INPUT_TEXT` / `TEXTAREA` / `DOM` / `DOMTABLE`, `CMS_LABEL` |
| `selection-inputs.md` | `COMBOBOX` / `RADIOBUTTON` / `CHECKBOX` / `LIST`, `CMS_INCLUDE_OPTIONS` |
| `numeric-date-boolean.md` | `NUMBER` / `DATE` / `TOGGLE` |
| `references-links.md` | `FS_REFERENCE`, `CMS_INPUT_LINK`, `FS_DATASET`, `FS_BUTTON`, `IMAGEMAP`, `CMS_INPUT_PERMISSION` |
| `parameters.md` | which parameter exists on which component, with defaults and whether to use it |
| `catalogs-indexes.md` | `FS_CATALOG` / `FS_INDEX` / `CMS_INPUT_SECTIONLIST` |
| `database-schema.md` | schema → table templates → data source → datasets; `fs_id` / `FS_GID`, language-dependent columns, **column types and the components that map onto them**, what each dataset-backed component stores (`<KEY>`, GID, foreign key, index entries), cross-schema references vs schema-bound queries, Remote Data, deleting, `Entity` vs `Dataset` |
| `real-world.md` | production form shapes |

### Rules (`references/rules/`)
| File | Covers |
|---|---|
| `validation.md` | validation rules (`<VALIDATION>` fires when `<WITH>` is FALSE) |
| `visibility.md` | show/hide, client scoping (`WEB` / `NOT WEB`) |
| `editability.md` | editable / locked |
| `value-manipulation.md` | set / calculate values |
| `real-world.md` | production rule shapes |
| `form-properties.md` | `BODY`, `CONTAINERTYPE`, `PRESET`, `TRANSLATED`, `GID` / `ID` / `UID`, `FOCUS`, `SECTION`, `SELECT` / `DESELECT`, `COPY`, `EDIT` |
| `contains.md` | `<CONTAINS/>`: does a checkbox, list, catalog or index hold a value |

### Template language (`references/templates/`)
| File | Covers |
|---|---|
| `variables-conditionals.md` | `$CMS_VALUE$` / `$CMS_SET$` / `$CMS_IF$` / `$CMS_SWITCH$` |
| `loops-lists.md` | `$CMS_FOR$` |
| `composition.md` | `$CMS_RENDER$` (include a format template / script / channel), `$CMS_TRIM$` |
| `system-objects.md` | `#global` / `#nav` / `#row` / page / section / dataset context; `#cs` (multiple pages), `#docGroup` / `#docNode`, `#mathContext`, `#startdate`, `#tr` |
| `string-operations.md` | string methods + output escaping / XSS safety |
| `dom-media.md` | DOM output; format templates in their DOM-styling role; `$CMS_REF$` media |
| `snippets.md` | the Snippet tab: thumbnail, label and extract, where they show, expression syntax, restrictions |
| `editorid.md` | `editorId(...)`: call form (`editorId()`, `editorName:"st_headline"` as a string, inside the opening tag), the empty-element rule, the parameter names; meaning and placement per object in the `firstspirit-contentcreator-extensions` skill (`editing-in-the-preview.md`), the default of setting it on every section, text field and picture in the `firstspirit-template-design` skill (`output-conventions.md`) |
| `preview-image.md` | the template's preview image (Properties tab), shown when the template is chosen; not the snippet |
| `template-properties.md` | Properties-tab switches that decide what editors see: the selection-list switch of page and link templates, the format template's *Section* box, how section and table templates are admitted |
| `pdf-fop.md` | PDF output through a second template set and the Apache FOP module: setup, page sequences, bookmarks, table of contents, format templates for lists and tables in XSL-FO |
| `navigation-function.md` | the `Navigation` header function: the six hooks and their order, `expansionVisibility` values, `wholePathSelected`, `#nav`, breadcrumb |
| `page-group.md` | the `PageGroup` header function: previous/next/first/last fragments, table of contents, `groupSize` |
| `menu-group.md` | the `MenuGroup` header function: previous/next/first/last and a table of contents across the folders of one menu level; ignores "Display in navigation menu?" |
| `content-projection.md` | datasets rendered as pages: PageRef → page → content section → table template, entries per page, `#global.pageParams`, detail pages |
| `expressions.md` | arithmetic operators and precedence; constants (string, number, boolean, list, range, map, set) |
| `small-functions.md` | `$CMS_INCLUDE$`, header functions `define`, `Table`, `Font`, instruction functions `font(...)`, `dataAssociation(...)` |
| `real-world.md` | production output shapes |

> Scripting is covered in `firstspirit-scripting`; `references/common-patterns.md` still holds a few
> Java Access-API patterns (lock, modify, unlock) that belong there.

<!-- feedback-footer:v1 -->

## Feedback

Found something wrong, unclear, or missing? **Tell me in the chat — I'll log it for you**
(no form to fill). To report it yourself, open an issue on
this skill's repository.
