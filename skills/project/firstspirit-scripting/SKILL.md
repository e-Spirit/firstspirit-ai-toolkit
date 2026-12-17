---
name: firstspirit-scripting
description: >-
  Lookup reference for FirstSpirit scripting with BeanShell: the script types and their bound `context` objects (menu, context-menu, workflow, Content2/dataset, FS_BUTTON, template/generation, schedule, PermissionService), BeanShell essentials, logging and debugging, and the safe Access-API patterns (lock/save/unlock, iteration, store navigation, form data, transitions). Use whenever you write, review or debug a FirstSpirit script — e.g. "which context object do I get in a workflow script", "how do I lock and save an element in BeanShell", "how do I log from a script", "how do I read a form field", "call a script from a template with $CMS_RENDER$", "open a dialog or an element's form from a client script", "where does this template error come from" or "the preview is slow" (Template Inspector, Template Debugger, #global.debugMode, /showLog=profile). Also stored URLs ("the path did not change after I changed the URL factory") and schedule settings by script, and any BeanShell or `.bsh` file.
metadata:
  source-commit: "1923994"
  published: "2026-12-17"
  toolkit-version: "0.11.0"
---

> **Beta.** Early public release. Feedback welcome; behaviour and structure may change.

# FirstSpirit scripting reference

Fast, factual lookup for **FirstSpirit scripting with BeanShell**. Where
the FirstSpirit documentation (ODFS) and the Access API Javadoc are the broad knowledge base,
`firstspirit-templating-reference` covers template-language *output* syntax, and
`firstspirit-api-reference` catalogues the Access-API *object model* (stores,
elements, agents), this skill answers the concrete questions that come up while
writing or reviewing a script: which `context` object you get, the BeanShell
syntax and conventions, how to log, and the safe patterns for reading and
modifying content.

> **Companion skill:** for the objects you manipulate *inside* a script — store
> element interfaces, `IDProvider`/`FormData`, the `SpecialistsBroker` agents,
> `QueryAgent` syntax — use `firstspirit-api-reference`. This skill owns the
> *script* layer (contexts, BeanShell, logging); that one owns the *object* layer.

## Before you script — check first

BeanShell scripts are a **lightweight** way to add behaviour. Before writing one:

1. **Does FirstSpirit already do this?** A standard feature or existing template
   function is always preferable to a script.
2. **Is this long-term, load-bearing behaviour?** If yes, implement it as a
   **module** (executable / plugin), not a script. Scripts are best for
   automation of editorial steps, migrations, and gluing external systems.

## How to use this skill

- **Look up, don't lecture.** Answer the specific question with the exact context
  object, method, or pattern — then stop. Point into `references/` for the full
  catalogue rather than restating it inline.
- **Settle the script *type* first — it decides the `context`.** The variable
  `context` is always bound, but its concrete interface (and therefore which
  methods exist) depends on *where* the script runs. See
  [references/script-contexts.md](references/script-contexts.md).
- **Settle client and mode when it matters.** Some behaviour differs between
  SiteArchitect and ContentCreator, and between preview and release generation.
  Note which applies when it changes the answer.
- **Defer design/API depth.** For the object model and the agents, hand off to
  `firstspirit-api-reference`; for signatures beyond it, the Access API Javadoc. For form
  (GOM) and template-output syntax, use `firstspirit-templating-reference`.

## Quick answers

- **Script header:** first line `//!BeanShell` (case-insensitive). Put all
  `import` statements directly under it.
- **The bound variable is `context`** — its type depends on the script type (see
  contexts table). In a *template/generation* script the `GenerationContext` is
  bound both as `gc` and as `context`; the output is the script's **return value**
  (`result.setValue(...)` is the legacy alternative) `[core]`.
- **Logging:** `context.logInfo/logDebug/logWarning/logError(msg)` — never `print()`
  in production scripts (`print()` is for the BeanShell console).
- **Modify content:** always `setLock(true,false)` → change → `save(...)` →
  `setLock(false,false)` in a `try/finally`. See
  [references/common-patterns.md](references/common-patterns.md).

## References

Loaded on demand — read the file that matches the question.

| File | Covers | Read when |
| --- | --- | --- |
| [references/script-contexts.md](references/script-contexts.md) | Every script type, where it runs, and the concrete `context` interface it binds — `GuiScriptContext`, `WorkflowScriptContext`, `Content2ScriptContext`, `ClientScriptContext` (FS_BUTTON in a SiteArchitect form; other clients differ), `GenerationContext` (`gc`), `ScheduleContext`, `PermissionServiceScriptContext` — with their key methods | You need to know which object `context` is, or which methods are available in a given script type |
| [references/beanshell-language.md](references/beanshell-language.md) | BeanShell basics: `//!BeanShell` header, dynamic typing, imports, the convenience commands (`print`, `show`, `javap`; `getMethods()` is plain reflection, not a command), and the BeanShell console | You need the language syntax, an import rule, or a console/debug helper |
| [references/logging-and-debugging.md](references/logging-and-debugging.md) | The four log levels, `print()` vs logging, extended logging, how to find/trace errors, and the SiteArchitect template tools (Display preview errors, Template Inspector, Template Debugger, `/showLog=profile`) | You need to emit log output or debug a failing script |
| [references/common-patterns.md](references/common-patterns.md) | Copy-paste Access-API patterns: lock/save/unlock, safe iteration, store navigation via `SpecialistsBroker`/`UserService`, reading `FormData`, FS_BUTTON variables, `$CMS_RENDER(script:…)$` (`gc`/`result`), workflow `doTransition`, schedule variables, `Executable` classes | You need working code for a concrete scripting task |
| [references/url-registry-and-schedules.md](references/url-registry-and-schedules.md) | Reading the stored URLs of a project (`UrlRegistryAgent`, `getStoredUrl`), reading the settings of a schedule entry (URL creator, release or current state, success rule and thresholds of a generation task), filling a table field (`CMS_INPUT_DOMTABLE`), marking a page as translated | "Why did the path not change", "which URL creator does this schedule use", "write a table over a script", "page not translated" |
| [references/real-world.md](references/real-world.md) | Fuller task-shaped getting-started examples: the IDE-to-script workflow, change a field value, create page+section, dynamic form dialog (`FormsAgent` + `ShowFormDialogOperation`), read a data source (iterate + `de.espirit.or` query), trigger a schedule | You want an end-to-end worked example, not just a snippet |
| [references/conventions.md](references/conventions.md) | Code style (blocks, indentation, comments) and the Dos & Don'ts (imports in header, correct locking, iterators over lists, log instead of print, script-vs-module) | You are writing or reviewing a script for maintainability |

---

*Sources: FirstSpirit online documentation (Template development → Scripting) and
the FirstSpirit Access API Javadoc.*

<!-- feedback-footer:v1 -->

## Feedback

Found something wrong, unclear, or missing? **Tell me in the chat — I'll log it for you**
(no form to fill). To report it yourself, open an issue on
this skill's repository.
