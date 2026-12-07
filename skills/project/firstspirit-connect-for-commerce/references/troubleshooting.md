# Troubleshooting

Error codes, where each part logs, the scheduled Bridge connection test, and the failure
modes of renaming the `id` / `type` form fields.

Source: [Troubleshooting](https://docs.e-spirit.com/ecom/fsconnect-com/FirstSpirit_Connect_for_Commerce_Troubleshooting_EN.html)
and Frontend API *Getting started → Troubleshooting*, both 26.4.0 `[odfs]`.

---

## Where to look first

| Part | Logs to |
|---|---|
| Frontend API client | browser console |
| Frontend API server / backend | stdout |
| CFC module | the FirstSpirit server log |
| Reference Bridges | stdout |

Errors raised by an action inside ContentCreator are shown to the editor as a dialog
with a **fixed four-digit code**.

## Error codes

| Code | Meaning | Fix |
|---|---|---|
| 0000 | Unknown error | — |
| 1010 | URL already exists | use an unused URL |
| 1020 | Template is not mapped (Bridge) | the FirstSpirit templates used must match the shop's template mapping in the Bridge |
| 1030 | Field is not unique | another value for that field |
| 1040 | Mandatory field is not filled out | fill it |
| 2010 | Page already exists in FirstSpirit | check whether the page already exists in CaaS |
| 2020 | Template is not mapped (FirstSpirit) | compare the page template reference names with the Bridge's mapping; the reference project 1.9.0 uses `contentpage`, `homepage`, `landingpage`, `product`, `category` `[core]` |
| 2030 | Invalid page type | `type` must be `product`, `category` or `content` |
| 2040 | Invalid `displayNames` format | see the Frontend API *Create Page* use case |
| 2050 | A required parameter is missing (page creation) | see *Create Page* |
| 3010 | FirstSpirit cannot connect to the Bridge | project component → *Bridge API URL* |
| 3020 | FirstSpirit gets 401 from the Bridge | project component → user name / password |
| 3030 | Bridge answered 500 (module error code `[core]`) | the Bridge could not reach the shop — Bridge log |
| 3040 | Bridge request timed out — 408 (module error code `[core]`) | Bridge / shop latency |
| 3050 | FirstSpirit cannot connect to the ContentCreator extension | project component → *ContentCreator Extension* path; or switch *Use ContentCreator Extension* off when using the Frontend API |
| 8010 | Frontend API server cannot reach CaaS | backend `caasURL`; the right value is in the *CaaS Connect Project App* |
| 8020 | Frontend API server gets 401 from CaaS | backend `apiKey`, `projectID`, `tenantID` (values in the *CaaS Connect Project App*) |
| 8030 | Frontend API server cannot reach the Navigation Service | backend `navigationServiceURL` (value in *Navigation Project Configuration*) |
| 8040 | Frontend API server gets 401 from the Navigation Service | backend `projectID` |
| 8050 | Cannot create section using TPP | if the page already exists in FirstSpirit, the existing one must be deleted from CaaS |
| 8060 | Page not found in CaaS after creation | check the CaaS deployment and the backend's CaaS configuration |
| 8070 | Missing parameter for `findPage` | see `FindPageParams` in the client reference |
| 8080 | Missing parameter for `fetchNavigation` | see `FetchNavigationParams` |
| 8090 | Cannot create page, unknown reason | — |
| 9010 | Invalid parameters passed to a client method (client only `[core]`) | check the call's arguments |

The configuration keys in the 80xx rows are those of the Frontend API backend, see
[frontend-api.md](frontend-api.md).

## Symptom → cause

Derived from the setup requirements in Getting Started and the Frontend API documentation.

| Symptom | Usual cause |
|---|---|
| Storefront does not show in ContentCreator | external preview URL not set (ServerManager → Project properties → ContentCreator), or the storefront forbids framing (`X-Frame-Options` / CSP `frame-ancestors`) |
| No edit frames, no **Add content** buttons | slot names in `data-fcecom-slot-name` don't match the page template's content areas; or `setPage` not called on navigation; or the old ContentCreator extension is still enabled next to the Frontend API (it must be **off**) |
| Two "create section" buttons | ContentCreator feature *Preview: Create Section* not disabled — the Frontend API brings its own |
| Reports empty | Bridge unreachable or wrong credentials (3010 / 3020); run the connection test |
| Preview shows stale content after an edit | the backend's CaaS change stream (`/caas-change-stream`) not reachable, or the client's wait timeout too short (default 3000 ms, third `EcomApi` argument) |
| `fetchProjectProperties` fails | release the project properties once (Frontend API docs note) |
| Duplicate / orphaned shop-driven pages | form field names renamed in one place only — see below |

## Bridge connection test

**Interactive:** project component → *Bridge* tab → test button. The log shows each
endpoint's result, disabled features, deprecated endpoints, and whether the
`FS-Project-UUID` header reached the Bridge.

**Scheduled:** the module ships the executable
`FirstSpirit Connect for Commerce - Test Bridge Connection`, meant for a schedule entry
(*Default schedule* → action *Execute script*). Parameters:

| Key | Value |
|---|---|
| `context` | the script context |
| `test_connection_requests` | `List` of `TestConnectionRequest.withParams(httpMethod, path)` — path relative to the configured Bridge URL |
| `test_connection_interval_delay` | seconds between rounds; minimum and fallback **2**, maximum 10 minutes |
| `test_connection_interval_overall_time` | total run time in seconds; at most **100 rounds** |

All requests of a round run in parallel. The first round logs full details; later rounds
log "Same result as before" until a result changes. Logs are English only.

```java
import com.crownpeak.firstspirit.ecom.connect.bridge.TestConnectionRequest;
import de.espirit.firstspirit.access.*;
import de.espirit.firstspirit.access.script.Executable;

parameters = new HashMap();
parameters.put("context", context);
requests = new ArrayList();
requests.add(TestConnectionRequest.withParams("HEAD", "/categories/tree"));
requests.add(TestConnectionRequest.withParams("HEAD", "/content"));
parameters.put("test_connection_requests", requests);
parameters.put("test_connection_interval_delay", 2);
parameters.put("test_connection_interval_overall_time", 10);

context.requireSpecialist(ModuleAgent.TYPE)
    .getTypeForName("FirstSpirit Connect for Commerce - Test Bridge Connection", Executable.class)
    .newInstance()
    .execute(parameters);
```

How an executable is called from a script in general: `firstspirit-scripting`.

## Renaming `id` / `type` — what goes wrong

The form field names that hold the shop id and page type can be changed (module
25.3.0+, Frontend API **1.5.0+**). It has to be done **in one pass** across:

1. every page template for products, categories and shop content pages (string fields
   only — the module reads only string inputs);
2. every script that reads the fields;
3. the project component's *Form Fields* tab;
4. the Frontend API server configuration (`core.project.fields.id` / `.type`).

If one place is missed, a lookup filters on the wrong field, finds nothing, and the next
**Add content** creates a **second page reference** for the same shop object. Editing the
orphan does not repair it: finish the rename, delete the orphans, recreate the pages.

### CaaS index after a rename

Saving the *Form Fields* tab creates (if missing) an index named
`idx_pageType_pageId_lang_country_with_<type field>_and_<id field>` — even when nothing
changed; on large projects this takes time. The pre-25.3 index is called
`idx_pageType_pageId_lang_country` and keeps working until deleted.

To inspect or remove an index (preview and release collections separately):

```bash
# the key is read from the environment, never typed on the command line
curl -s -H "Authorization: Bearer $CAAS_API_KEY" \
  'https://<CaaS host>/<tenant>/<project UUID>.<preview|release>.content/_indexes'

curl -X DELETE -H "Authorization: Bearer $CAAS_API_KEY" \
  'https://<CaaS host>/<tenant>/<project UUID>.<preview|release>.content/_indexes/<index name>'
```

Delete **only** the CFC index you mean; the other indexes carry the project's
performance. CaaS indexes in general: `firstspirit-headless/references/caas-platform.md`.
