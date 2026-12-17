# Module APIs with an online Javadoc

The store model and the agents of the core are in the other files of this skill. A module has its own API, which a
script or a module component reaches through its own entry point. Four of them have an online home at Crownpeak's
documentation site (read 2026-12-14); the page is the authority for names and signatures, this file says what is
there and which skill owns the topic. **[javadoc]**

| API | Online home | Owning skill |
| --- | --- | --- |
| ContentCreator, Java plug-in API (`cxt-cc-api`, page title "3.0.27-SNAPSHOT", a snapshot build) | <https://docs.crownpeak.com/modules/contentcreator/api/> | `firstspirit-contentcreator-extensions` (the Java plug-ins file) |
| ContentCreator, JavaScript APIs (modules *ContentCreator* and *OCM*) | <https://docs.crownpeak.com/modules/contentcreator/jsapi/> | `firstspirit-contentcreator-extensions` |
| Collaboration (`CollaborationAgents`, conversations, messages) | <https://docs.crownpeak.com/modules/collaboration/api/> | `firstspirit-collaboration` |
| Multisite Management (bundles, items, subscriptions, transport) | <https://docs.crownpeak.com/modules/multisite-management/api/> | this file; installation: `firstspirit-installation` (its Multisite Management file) |

The three Java pages are standard Javadoc: a package page is
`<home>/<package path with slashes>/package-summary.html`, a class page `<home>/<package path>/<Type>.html`, a nested
type `<Outer>.<Inner>.html`. The JavaScript page is a generated site whose pages are
`<home>/modules/<ModuleName>.html`. The pages carry no release number except the ContentCreator one, which is a
snapshot: check the API against the version of the module on your server.

## Multisite Management API

Entry point: `MultisiteAgents` in `de.espirit.firstspirit.modules.multisite.agency`. The package list below is the
overview page's; the one-line meanings are from the package pages, in other words. Signatures are not repeated here:
open the page.

| Package | Types | What they are |
| --- | --- | --- |
| `…multisite.agency` | `MultisiteAgents`, `BundleAgent` (with the enum `BundleAgent.BundleState`), `ItemAgent` | the entry point; creating, reading and deleting content bundles, filtered by deletion state; inspecting store elements and transporting them between projects |
| `…multisite.agency.operation` | `MultisiteApiOperation`, `TransportOperation` (with `TransportOperation.Result` and `.State`) | a fluent operation that transports one store element from a source language state to a target project, and its outcome |
| `…multisite.dto` | `Bundle`, `BundleSettings` (with `ReleaseMode`, `SectionRestoreMode`, `StandardContentStrategies`), `BundleVersion`, `BundlingContext`, `BundlingStrategy`, `Item`, `ItemList`, `Subscription`, `SubscriptionList`, `SubscriptionVersion`, `DeploymentProcess`, `DeploymentState` | a bundle groups store elements for coordinated transport; its settings say which content state is moved and how sections in the target are treated; a `BundlingStrategy` is the hook for choosing a bundle's elements; projects subscribe to a bundle; a deployment process is the handle to a rollout |
| `…multisite.exception` | `MultisiteException`, `NoActiveDeploymentException`, `ProjectNotFoundException` | the runtime exceptions; the bundle agent's deployment lookup throws the second when no deployment is queued or running |

Nothing here was run against a server: how a script obtains `MultisiteAgents` from a `SpecialistsBroker`, and whether the
module's classes are visible to a script, are `[verify]`. Running the code: `firstspirit-scripting` or
`firstspirit-module-development`.
