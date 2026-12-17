# The `MenuGroup` header function

A **menu group** is the set of menu levels (folders of the Site Store) that stand on the same level. It is not
defined anywhere: starting from a page reference, the group is that reference's menu level and its siblings, in the
order of the Site Store. `[odfs]`

The `MenuGroup` header function renders *previous / next / first / last* links and a table of contents across that
group. It is the sibling of `PageGroup` ([page-group.md](page-group.md)): the same parameters and the same result
object, over folders of one level instead of the pages of a document group. Like `PageGroup`, and unlike
`Navigation` ([navigation-function.md](navigation-function.md)), it does not assemble the output: it returns an
object whose members you place in the template yourself.

Facts marked `[odfs]` are from the FirstSpirit Online Documentation, FirstSpirit 2026.13 (link at the end). What
the page leaves open is listed under *Not yet confirmed*.

## Declaration

```
<CMS_HEADER>
  <CMS_FUNCTION name="MenuGroup" resultname="fr_menuGroup">
    <CMS_PARAM name="cycle" value="0"/>
    <CMS_CDATA_PARAM name="previousAvailable"><![CDATA[<a rel="prev" href="$CMS_REF(#nav.ref)$">$CMS_VALUE(#nav.label)$</a>]]></CMS_CDATA_PARAM>
    <CMS_CDATA_PARAM name="previousNotAvailable"><![CDATA[]]></CMS_CDATA_PARAM>
    <CMS_CDATA_PARAM name="nextAvailable"><![CDATA[<a rel="next" href="$CMS_REF(#nav.ref)$">$CMS_VALUE(#nav.label)$</a>]]></CMS_CDATA_PARAM>
    <CMS_CDATA_PARAM name="nextNotAvailable"><![CDATA[]]></CMS_CDATA_PARAM>
    <CMS_CDATA_PARAM name="directoryRendering"><![CDATA[<a href="$CMS_REF(#nav.ref)$">$CMS_VALUE(#nav.label)$</a>]]></CMS_CDATA_PARAM>
    <CMS_CDATA_PARAM name="directoryRenderingSelected"><![CDATA[<strong>$CMS_VALUE(#nav.label)$</strong>]]></CMS_CDATA_PARAM>
    <CMS_CDATA_PARAM name="delimiter"><![CDATA[ | ]]></CMS_CDATA_PARAM>
  </CMS_FUNCTION>
</CMS_HEADER>
```

Every parameter is optional. `[odfs]` For a continuous navigation the navigation elements have to be on every page
of the group, so every page template involved needs the function. `[odfs]`

## Parameters `[odfs]`

| Parameter | Takes | Fragment for |
|---|---|---|
| `cycle` | a constant or an expression, no fragment | `1` makes the group an endless sequence: the last level comes before the first and the first after the last. Default `0`. |
| `previousAvailable` / `previousNotAvailable` | fragment | the previous level, when there is one / when there is none |
| `nextAvailable` / `nextNotAvailable` | fragment | the next level, when there is one / when there is none or the group is empty |
| `firstAvailable` / `firstNotAvailable` | fragment | the first level, when the group has at least one level / when it is empty |
| `lastAvailable` / `lastNotAvailable` | fragment | the last level, likewise |
| `directoryRendering` | fragment | one **unselected** entry of the table of contents |
| `directoryRenderingSelected` | fragment | the **selected** entry (the current level) |
| `delimiter` | fragment | separator between entries; it is **also output before the first and after the last entry** |

## The result object `[odfs]`

| Member | Yields |
|---|---|
| `fr_menuGroup.previous` / `.next` | the `previous*` / `next*` fragment that applies |
| `fr_menuGroup.first` / `.last` | the `first*` / `last*` fragment that applies |
| `fr_menuGroup.directory` | the table of contents of the whole group |
| `fr_menuGroup.pos` | position of the current level in the group |
| `fr_menuGroup.groupSize` | number of levels in the group |

```
$CMS_IF(fr_menuGroup.groupSize > 1)$
<nav class="pager">$CMS_VALUE(fr_menuGroup.previous)$ $CMS_VALUE(fr_menuGroup.next)$</nav>
$CMS_END_IF$
```

## `#nav` inside the fragments `[odfs]`

Valid only inside the function, read with `$CMS_VALUE(…)$` or `$CMS_REF(…)$`.

| Member | Meaning |
|---|---|
| `#nav.ref` | the level the fragment is about: `$CMS_REF(#nav.ref)$` for the link; `#nav.ref.node.id` is the node's id |
| `#nav.label` | the "Menu name" of the Site Store |
| `#nav.pos` | its position in the group |
| `#nav.media`, `#nav.mediaHighlight`, `#nav.mediaSelected`, `#nav.mediaHighlightSelected` | the four menu pictures of the Site Store (normal, with mouse pointer, selected, selected with mouse pointer) |

The member set is smaller than in `Navigation`; the full `#nav` table is in [system-objects.md](system-objects.md).

## Differences from `Navigation` and `PageGroup`

- **It ignores "Display in navigation menu?".** A folder hidden from the navigation is still a member of the menu
  group and is output. `[odfs]` A pager built with `MenuGroup` therefore steps onto folders the menu does not show;
  decide whether that is wanted.
- **The unit is the menu level, not the page.** Previous and next lead to the neighbouring folder. For the pages of a
  document group or of a content projection use `PageGroup`; for a tree, a breadcrumb or a menu use `Navigation`.
- **Nothing is defined in the project.** A page group is maintained (or generated); a menu group follows from the
  Site Store, so reordering folders reorders the pager.

## Not yet confirmed `[verify]`

The documentation page does not settle these; check them in the preview before a design depends on them:

- which page `$CMS_REF(#nav.ref)$` of a folder leads to;
- whether pages of **one** folder are ever stepped through, or only folders: a pager over all page references of a
  subtree in tree order is a different thing, and not one to build by walking the tree ([navigation-function.md](navigation-function.md), last section);
- whether `pos` counts from 1, as it does in `PageGroup`;
- what the members yield on a page whose folder has no siblings (`groupSize` 1).

## Sources

- FirstSpirit Online Documentation — *Functions in the header: MenuGroup* (FirstSpirit 2026.13, read 2026-12-16)
  `https://docs.e-spirit.com/odfs/template-develo/template-syntax/functions/header/menugroup/index.html`
