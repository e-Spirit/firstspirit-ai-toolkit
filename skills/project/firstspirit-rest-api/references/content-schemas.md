# Database schemas, tables and table templates over REST

From the server's OpenAPI document of REST module `0.0.34-beta` on FirstSpirit 5.2.261315 (read 2026-12-17), and run
once end to end on that module the same day: schema, two tables, a table template with form and mapping, a data
source, a dataset, then the replace, conflict and delete calls. Lines marked `[observed]` are from that run; the rest
is the document. An older module has none of these paths: `GET /v3/api-docs` and look for
`/templates/schemas/{schemaUid}/tables/`. Without it, use the script route in
[table-templates.md](table-templates.md).

What REST does not offer on this module: the **snippet** of a table template (the script route writes it), queries,
and **deleting a schema or a data source** (both answer `405` `[observed]`; delete them in the client). Name a test
schema so that it can be found again.

## The order

1. `GET /layers/`: the database layers of the project. A schema needs a layer with `"readOnly": false`. A project
   without a database layer answers `[]` `[observed]`, and then there is nothing to create a schema in.
2. `POST /templates/schemas/`: the schema.
3. `POST /templates/schemas/{schemaUid}/tables/`: one call per table, with its columns and relations.
4. `POST /templates/schemas/{schemaUid}/table-templates/`: the table template of a table, with an empty form and an
   empty mapping.
5. `PUT …/table-templates/{uid}/gom`, then `PATCH …/table-templates/{uid}/mapping`: the form, then which editor is
   stored in which column. Without the mapping a dataset saves and every column stays empty.
6. `PUT …/table-templates/{uid}/channel-sources/{templateSetUid}` and `…/rules` as for any template.
7. `POST /data-sources/`: the data source editors work in (see [content-management.md](content-management.md)).

## Endpoints

```
GET    /projects/{id}/layers/                                   # [{name, projectId, readOnly}]
GET|POST /projects/{id}/templates/schemas/                      # POST {"uid","layer","displayNames"?}; uid and layer required
GET    /projects/{id}/templates/schemas/{schemaUid}
PATCH  /projects/{id}/templates/schemas/{schemaUid}/move        # {"parent":"/folder"} and/or {"index":n}
GET|POST /projects/{id}/templates/schemas/{schemaUid}/tables/   # POST one table
GET|PUT|DELETE /projects/{id}/templates/schemas/{schemaUid}/tables/{tableName}
GET|POST /projects/{id}/templates/schemas/{schemaUid}/table-templates/
GET|DELETE /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}
GET|PUT /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}/gom       # XML
GET    /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}/gom/form   # JSON, read-only
GET|PUT /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}/rules     # XML
GET    /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}/channel-sources/
GET|PUT /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}/channel-sources/{templateSetUid}  # text/plain
GET|PATCH /projects/{id}/templates/schemas/{schemaUid}/table-templates/{uid}/mapping
GET    …/schemas/{schemaUid}/revisions/   …/table-templates/{uid}/revisions/        # and …/revisions/{revisionId}
```

An unknown schema answers `404` with "Schema with uid '…' not found in project …" on `…/tables/` and
`…/table-templates/` `[observed]`.

## A schema

```json
{"uid": "products", "layer": "<layer name from GET /layers/>", "displayNames": {"EN": "Products"}}
```

The schema is created in the root of the schema folder and the uid is used as given (letters, digits and `_`).
Move it with `PATCH …/schemas/{schemaUid}/move`. `[observed]`: the answer is `200` with the schema; a uid that exists
answers `409`, a missing `layer` `400` "required field 'layer' is missing or null", an unknown layer `400` "The layer
'…' does not exist".

## A table

```json
{
  "name": "product",
  "columns": [
    {"name": "title",  "type": "STRING", "length": 255, "nullable": false},
    {"name": "price",  "type": "DECIMAL"},
    {"name": "teaser", "type": "FIRSTSPIRIT_EDITOR"}
  ],
  "relations": [
    {"name": "category", "targetTable": "category", "cardinality": "ONE_TO_MANY"}
  ]
}
```

- **Column types to send:** `STRING`, `INTEGER`, `LONG`, `DECIMAL`, `BOOLEAN`, `DATE` and `FIRSTSPIRIT_EDITOR`.
  `FIRSTSPIRIT_EDITOR` is the column for a complex editor (`FS_REFERENCE`, `CMS_INPUT_DOM`, `FS_CATALOG`). A read can
  also return `XML`, `BINARY`, `UUID`, `JSON` or `UNKNOWN` for a column that was not made this way.
- **Defaults:** `nullable` absent means `true`; `length` absent means 64 for `STRING` and 65535 for
  `FIRSTSPIRIT_EDITOR`. The primary key is the column `fs_id`, which the table gets by itself; do not send one.
- **Relations:** `cardinality` is `ONE_TO_ONE`, `ONE_TO_MANY` or `MANY_TO_MANY`; `oppositeName`, `owner` and
  `aggregation` are optional. `relations` absent means none.
- `POST` creates the table in the schema and the database table.
- `[observed]`: the answer lists the columns in alphabetical order with the defaults filled in, and a relation with
  `"owner": true` on the table that declares it. A table name that exists answers `409`; a type outside the list above
  answers `400` and names the writable types; a column called `fs_id` answers `400` (the name is reserved).

**`PUT …/tables/{tableName}` replaces the columns and relations**, it does not merge. Read the table, change the
answer and send all of it:

- A column or relation that is missing from the request is removed from the schema. The database column and its
  data stay in the database, but FirstSpirit no longer reads them.
- A changed `type` or `length` makes a new database column and does not copy the values. Treat it as remove and add,
  and move the data yourself if it is needed.
- A removed or re-created relation loses its stored links.
- A many-to-many relation cannot be removed or changed (`409`), from either table.
- The table cannot be renamed (`name` other than the one in the path answers `400` `[observed]`), and the order of
  columns in the request has no effect.
- **A column that a table template maps cannot be removed or changed:** the request answers `409` and names the
  template and the column `[observed]`. Remove the mapping first (`PATCH …/mapping` with an empty string), replace
  the table, then map again.
- `[observed]` once: removing an unmapped column, adding a column and dropping the relation answered `200`; a length
  change from 255 to 400 on an unmapped column kept the value stored in it. Do not rely on that for other changes; the
  rule above is the documented one.

**`DELETE …/tables/{tableName}`** removes the table from the schema (`204`); the database table stays. It answers
`409` while a table template or a query uses the table ("is used by: …") or a relation connects it to another table
("remove these relations first") `[observed]`. A table with a many-to-many relation cannot be deleted.

**Order for taking a test set-up down:** the datasets, the data source (in the client), the table template, the
relation (replace the table without it), then the tables. A table template answers `409` while a data source uses it.

## A table template

```json
{"uid": "products.product", "name": "Product", "table": "product"}
```

`uid`, `name` (in the master language) and `table` (a saved table of the schema) are required; `description` is
optional. The uid is used as given; the clients suggest `<schemaUid>.<name>`. The template starts with an empty form
(`<CMS_MODULE>` without content) and an empty mapping (`[]`) `[observed]`. `DELETE` answers `409` while a data source
uses the template or another element references it. `[observed]`: a uid that exists answers `409`, an unknown table
`404` "Table '…' not found in schema '…'".

The form, the rules and the channel sources are written as for a section template
([content-templates.md](content-templates.md)), at the paths above. **After a form change the mapping of an editor
that kept its name is kept, and the mapping of every other editor is dropped**, so write the form first and the
mapping after it, and send the mapping again after renaming an editor. `[observed]`: after one editor was renamed in
the form, the other four kept column, visibility and width, and the renamed one came back unmapped.

## The mapping

`GET …/mapping` returns one entry per form editor, in the order of the data source overview:

```json
[{"editorName": "cs_title", "editorType": "CMS_INPUT_TEXT", "languageDependent": true,
  "columns": {"EN": "title_EN", "DE": "title_DE"}, "column": null,
  "compatibleColumns": ["title_EN", "title_DE"], "visible": true, "columnWidth": 120}]
```

`compatibleColumns` lists the columns and relations of the table this editor accepts; choose from it.
`editorType`, `languageDependent` and `compatibleColumns` are read-only. `[observed]`: right after the form is
written every editor is listed unmapped (`"column": null`, or `{"EN": null, "DE": null}` under `columns`), with
`"visible": true` and `"columnWidth": 120`. In that run a text editor accepted the `STRING` columns, a number editor the
numeric ones, a toggle the `BOOLEAN` one, and every editor also the `FIRSTSPIRIT_EDITOR` column.

`PATCH …/mapping` changes only what the body names:

```json
{
  "mappings": [
    {"editorName": "cs_title",  "columns": {"EN": "title_EN", "DE": "title_DE"}},
    {"editorName": "cs_price",  "column": "price", "visible": true},
    {"editorName": "cs_teaser", "column": "teaser"},
    {"editorName": "cs_old",    "column": ""}
  ],
  "order": ["cs_title", "cs_price"]
}
```

- **`column`** for a language-independent editor, **`columns`** (one entry per language abbreviation) for a
  language-dependent one. A language that is not listed keeps its mapping.
- An **empty string** removes the reference (of the editor, or of that language).
- A complex editor (`CMS_INPUT_DOM`, `FS_REFERENCE`, `FS_CATALOG`) maps to a `FIRSTSPIRIT_EDITOR` column;
  `FS_DATASETSELECT` maps to a relation.
- `visible` and `columnWidth` are the column of the data source overview; absent means unchanged.
- `order` moves the named editors to the front of the overview in that order; the others follow as they were.
- An editor that is not listed keeps its mapping. The answer is the whole mapping after the change.

A language-dependent editor needs one column per language, so the table needs those columns first.

`[observed]` answers to a wrong request, all `400` and all naming the cause: a column the editor does not accept
("… is not compatible with editor '…'; compatible: …"), an unknown editor, and `column` for a language-dependent editor
("use 'columns'").

## Check that values are stored

`[observed]`: a data source created on the new table template (`POST /data-sources/` with `uid`, `schemaUid`,
`tableTemplateUid`) and an empty dataset (`POST /data-sources/{ds}/` → `201`) took values through
`PATCH …/form/{editor}`, and `GET …/{gid}/entity` showed them in the mapped columns, one column per language for the
language-dependent editor. **A `PATCH` to an editor without a mapping also answers `200`, and the value is not
stored:** the read-back has `"content": null`. So after building a table template, write one value per editor and
read `…/entity` before handing the data source to editors.
