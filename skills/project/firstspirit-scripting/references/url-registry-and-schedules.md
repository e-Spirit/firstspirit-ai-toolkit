# Reading stored URLs and schedule settings, filling a table field

Three things a project needs to look at or set and that have no REST resource: the URLs a project has stored, the
settings of a schedule entry, and the value of a table field. Each is a short script. Interfaces and methods are
`[jar]` (FirstSpirit 5.2.261011); what a run showed is `[observed]` 2026-12-17, on FirstSpirit 5.2.261116 for the
stored URLs and on 5.2.261216 for the table field and the translated mark.

## Stored URLs

With Advanced URLs and the registry switched on (`firstspirit-module-development`, `UrlFactory`), the path of a
page reference per language and template set is stored and answered from the store from then on.

```java
import de.espirit.firstspirit.agency.UrlRegistryAgent;

agent = context.requireSpecialist(UrlRegistryAgent.TYPE);
for (entry : agent.getStoredLeafUrls()) {                      // also getStoredFolderUrls(), getStoredMediaUrls()
    context.logInfo(entry.getNodeKey() + " -> " + entry.getPath());
}
context.logInfo("=== DONE");
```

- `UrlRegistryAgent` has `getStoredLeafUrls()`, `getStoredFolderUrls()`, `getStoredMediaUrls()`,
  `getAlternativeLeafUrls()`, `getPath(key)` and `getEntries(String path)` `[jar]`; an entry has `getNodeKey()` and `getPath()` `[jar]`.
- For one element, ask the element: `pageRef.getStoredUrl(language, templateSet, null)` (declared on
  `ContentProducer`) returns the stored path for that language and template set `[jar]`, `[observed]`.
- Before concluding that nothing is stored, cross-check one page reference with `getStoredUrl`.
- `getUrlRegistry()` returns the registry object itself. Its class lies outside the `access` and `agency`
  packages; use it only where the Javadoc of your version lists the method you need `[verify]`.
- **What the entries tell you.** After a change to the logic of a URL factory the generated paths do not change
  until the stored URLs of the project are reset, because the store answers first; a path that
  ends in `-2` means two elements, or two passes, produced the same path `[observed]`.

## The settings of a schedule entry

```java
import de.espirit.firstspirit.access.ServicesBroker;
import de.espirit.firstspirit.access.AdminService;
import de.espirit.firstspirit.access.schedule.GenerateTask;

storage = context.requireSpecialist(ServicesBroker.TYPE).getService(AdminService.class).getScheduleStorage();
for (entry : storage.getScheduleEntries(context.getProject())) {
    for (task : entry.getTasks()) {
        if (task instanceof GenerateTask) {
            context.logInfo(entry.getName() + ": creator=" + task.getUrlCreatorClassName()
                + " prefix=" + task.getUrlPrefix() + " source=" + task.getGenerationSource()
                + " clear=" + task.getDeleteDirectory() + " success=" + task.getSuccessCondition()
                + " errors<=" + task.getErrorThreshold() + " warnings<=" + task.getWarningThreshold());
        }
    }
}
```

All getters `[jar]`: `getUrlCreatorClassName()`, `getUrlPrefix()`, `getGenerationSource()` (`CURRENT` or `RELEASE`),
`getDeleteDirectory()` ("Clear generation directory beforehand"), `getSuccessCondition()` (`NO_ERRORS` or
`MEET_THRESHOLD`), `getErrorThreshold()`, `getWarningThreshold()`, `getGenerateList()` (language and template set
pairs). Which rights the read needs is not checked `[verify]`.

**Read these before judging a generation log.** "Successful only if" has two options `[odfs]` (Documentation for
Administrators → *Execute generation*, FirstSpirit 2026.13): "No fatal errors", and "No fatal errors and remained
within threshold values" with one threshold for normal errors and one for warnings. A fatal error cancels the
generation in both cases. In a schedule script the counts of the run are `context.getFatalErrorCount()`,
`getErrorCount()` and `getWarningCount()` on the `ScheduleContext` `[jar]`.

## Filling a table field (`CMS_INPUT_DOMTABLE`)

REST does not write this component. In a script the value is a `Table` `[jar]`:

```java
page.setLock(true, false);
try {
    data  = page.getFormData();
    table = data.get(language, "pt_table").get();     // de.espirit.firstspirit.access.editor.value.Table
    table.addRow(table.getRows());                    // addRow(int index), addColumn(int index)
    table.getCell(0, 0).appendChild("Text");          // a cell is a DOM node: appendChild(String)
    data.get(language, "pt_table").set(table);
    page.setFormData(data);
    page.save();
} finally { page.setLock(false, false); }
```

`getRows()`, `getColumns()`, `addRow(int)`, `addColumn(int)`, `deleteRow(int)`, `deleteColumn(int)`, `getCell(int, int)`
on `Table`; `appendChild(String)` and `appendChild(FormatTemplate)` on the cell `[jar]`. A project filled its tables
with these calls `[observed]`; lock, save and unlock as in [common-patterns.md](common-patterns.md).

## Marking a page as translated

`page.addTranslated(language)`, `removeTranslated(language)` and `isTranslated(language)` on `Page` `[jar]`, inside the
same lock, save and unlock. A page created over REST carries the mark for the master language only `[observed]`.
