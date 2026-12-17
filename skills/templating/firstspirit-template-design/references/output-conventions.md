# Output conventions for HTML templates

Three habits for HTML output channels that make a template testable and editable in ContentCreator without
later rework. They are practice from template development, not product rules; each says what to do unless the
project asks otherwise `[verify]`. Syntax of `$CMS_VALUE$` is in the
`firstspirit-templating-reference` skill (`templates/variables-conditionals.md`); the parameters of `editorId(...)` and
which element gets the call per component, dataset and content area are in the `firstspirit-contentcreator-extensions`
skill (its `editing-in-the-preview.md`).

## 1. Give every output a default, unless a condition surrounds it

A variable that can be empty or null belongs either inside an `$CMS_IF$` that handles the empty case, or in
`$CMS_VALUE(var, default:"")$`. A bare `$CMS_VALUE(var)$` outside a condition is the case to avoid: whether it
prints nothing, "null" or breaks the markup depends on the type. Use `default:""` when empty should print
nothing, or a meaningful default text where the page needs one. Remember that a field with `preset="COPY"`
counts as filled (`.isEmpty` is false), so a guard on emptiness does not catch it (practice, `[verify]`).

## 2. Set `editorId` on HTML output by default

Emit `editorId` for every HTML output channel unless the project says otherwise. It lets ContentCreator select
and edit in place, lets tests find the element, and avoids a dedicated change to every template later. Three
places, all in the first build, not added afterwards `[verify]`:

- **Section level.** The outer element of each section template carries `$CMS_VALUE(editorId())$` (no
  arguments: it resolves against the section). A section without it cannot be selected in ContentCreator (`[observed]` 2026-10-16).
- **Text fields.** The element that shows a `CMS_INPUT_TEXT`, `CMS_INPUT_TEXTAREA` or `CMS_INPUT_DOM` value
  carries `editorId` with the component's name as a string (`editorId(editorName:"st_title")`), so the value is
  edited in place. The quotes matter: `editorName:` takes the name of the component; a bare `st_title` would pass the
  field's value. Only a render template that receives the name in a parameter passes that variable (the
  `prm_inputName` example in `firstspirit-templating-reference`, `templates/real-world.md`). Give the element a
  fallback (a non-breaking space) when the field can be empty, or no frame is drawn (fact in
  `firstspirit-contentcreator-extensions`, `editing-in-the-preview.md`).
- **Pictures.** An `FS_REFERENCE` limited to pictures always gets `editorId` with its name and, if the
  template uses one, the resolution (`editorId(editorName:"st_picture", resolution:"teaser")`, a list of
  resolutions when several are rendered; the render-template form with parameters is in
  `firstspirit-templating-reference`, `templates/real-world.md`). Without it the editor cannot crop in ContentCreator.

When no HTML element carries the value (a small template that outputs a bare value, or a section without a
surrounding element), do not skip it silently. Put a comment in the output channel that states the editorId is
missing and why, for example `<!-- editorId: no element to attach to for st_title -->`. A developer reviewing
the code then decides either to add an element that exists only in the preview, or that inline editing is not
needed there.

## 3. Inline editing or the whole form

Inline editing, `editorId` with a component variable, is the default for **text fields** (above). For every other
component type the developer decides and says so in the spec or the template documentation; do not add it by
default.

- **In place** suits values the editor sees on the page and changes on their own: a headline, a paragraph.
- **In the form** suits values that do not appear in the output as such (settings, selections, metadata,
  visibility switches), values that depend on each other, and structured fields such as catalogs and datasets.
- If the output has no element for a form-only value, a comment is enough; do not invent markup for the live site.

## 4. Readable output: indentation and line breaks

Render with line breaks and indentation, one tab per level (SiteArchitect shows a tab as four spaces, `[observed]`), not on a single line.
Single-line output is hard to read in the preview, in a diff and in a test failure.

- **Empty lines** left by `$CMS_IF$` and `$CMS_FOR$` are an issue only when they matter (the documentation recommends `$CMS_TRIM$` with level 2 or higher in every project `[odfs]`; the judgement here is narrower); then wrap the block in
  `$CMS_TRIM(level:1)$` (consecutive blank rows become one) or `level:2` (blank rows removed). Levels 3 and 4
  also remove the indentation, and level 4 breaks JavaScript `[odfs]`; keep them for values, JSON or PDF, not for HTML.
- **Finicky formats** (Markdown tables, YAML, and others where a line break changes the meaning): let a
  `$-- ... --$` comment span the line break, so the break is part of the comment and never reaches the output.
  Open the comment where the line would end and close it at the start of the next line: `$CMS_IF(cond)$$--` newline `--$`.
  The comment can also hold an indent that should not appear, for example a tab inside a `$CMS_FOR$`. Example from a
  Markdown channel `[observed]` (the project's own templates, 2026-10-16):

  ```
  $CMS_IF(!headline.isEmpty)$$--
  --$## $CMS_VALUE(headline)$
  $CMS_END_IF$
  ```

  The same project documents a template's parameters in a leading `$-- ... --$` comment and wraps the body in
  `$CMS_TRIM(level:4)$`; level 4 collapses all whitespace and is right for Markdown, not for HTML or JavaScript.

How much of this is applied today is open: the choices are made by the developer and no gate checks them
`[verify]`.

## What a review of the template sources finds, and the preview does not

None of these shows in the preview, so looking at the page does not catch them; read the template sources for them.

- **No visible text in a channel.** A label such as "Previous", "Contents" or "Last changed" written into an output
  channel is text an editor cannot translate or change. Keep such labels in one place per project (the project
  settings, a global page or a data source) and read them from there by language. Which of the three fits is a decision per project; the language-dependent dictionary in
  `firstspirit-templating-reference`, `templates/variables-conditionals.md`, is the pattern a template carries itself.
- **Read the Site Store with a header function, not by walking nodes.** What the site structure decides (a page tree, a
  breadcrumb, previous and next) comes from the `Navigation`, `MenuGroup` or `PageGroup` function; see
  `firstspirit-templating-reference`, `templates/navigation-function.md`. Do not rebuild it from parent links or by
  collecting the children of a folder in each template. Put the `CMS_HEADER` into the template that reads the result
  (a render template can carry one), not into the page template with the result handed down as a parameter.
- **Decide the Site Store structure with the templates, not after.** A page is a menu item only through a folder of its
  own: label, "Display in navigation" and "Display in sitemap" are settings of the folder. Before a navigation function
  is replaced by template logic because "it does not give the order", look at the Site Store: loose page references in
  one folder have no menu position `[observed]` 2026-12-17 (FirstSpirit 5.2.261216).
- **Say what a page does in a language it is not translated in.** Generated with the master-language content (what
  happens when nothing is said), stopped with `#global.stopGenerate`, or a deliberate fallback: a decision per channel,
  written down. The stop comes before the first output character and holds for that channel only; the other channels of
  the page need their own. Idiom and the language-versus-translation trap: `firstspirit-templating-reference`,
  `templates/system-objects.md`.
- **The preview of the current state is not a check of what is generated.** It shows the current state: a stored value that
  only fails in the generation, or an element whose parent folder was never released, looks right there `[observed]` 2026-12-17 (FirstSpirit 5.2.261216). A review names two more
  checks: a read-back of the stored values against the source, and the log of a generation (or the preview of the
  release state).
- **A render template reads its parameters and `#global`, nothing else.** The callee runs in the caller's scope, so a
  variable the caller set is a parameter nobody documented. Document the parameters in a leading comment.
- **A variable name is used once.** Prefix it with the template (`set_pt_…`, as in `naming-and-conventions.md`): a render
  template that recurses, or two templates rendered in one scope, overwrite each other's variables. Search the template
  set for a name before you reuse it.
- **An empty entry still draws its frame.** An empty `<li>` in a numbered list still gets its number and an empty
  feature item its box `[observed]` 2026-12-14 (FirstSpirit 5.2.261216). A template leaves out an entry whose fields are empty; the CSS
  rarely covers the case.
- **Class names of your own do not start with a name ContentCreator uses.** ContentCreator's injected stylesheet
  styles the class `fs-button` in every preview, with `!important`, for its own button editor; an element of the
  project that carries the class is restyled in the preview only, after the page is drawn, and shifts the layout
  `[observed]` 2026-12-14 (FirstSpirit 5.2.261216). Its other classes begin with `fs-changemask`, `fs-easyedit`, `fs-element-toolbar`,
  `fs-action-toolbar`, `fs-hit-marker` and `fs-search-word-highlight`. Prefix the project's classes with the
  project's own name.
- **Check a layout remark where it was seen.** The plain preview route and the preview inside ContentCreator differ by
  ContentCreator's injected stylesheets.
- **After a template change a page reached through a link in the preview can show the old output.** A reload fetches
  it fresh, and so does the preview address with `/forceRefresh=1` appended `[observed]` 2026-12-14 (FirstSpirit 5.2.261216) (the parameter is `PARAMETER_FORCE_REFRESH` of the `PreviewUrl` interface `[jar]`).
