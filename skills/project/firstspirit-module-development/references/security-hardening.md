# Module security hardening — checklist for authors and reviewers

Design guidance for modules that run on a shared server or on FirstSpirit Cloud: a service
that clients can call, a web app, an executable that a schedule starts, a configuration dialog.
It is engineering advice, not a statement about product behaviour: it names no API and makes
no claim about what FirstSpirit does. Where a rule depends on the platform, the pointer says
where the fact lives. Beta: extend it with what your reviews find.

Use it in two ways: as a list to design against, and as a list of questions for a code review.
"Caller" means whoever invokes the code: a user in a client, a script, a schedule, a browser
reaching a web app.

## 1. Scope: stay local

- Build the web app at **project level** unless a technical reason says it cannot work there.
  "One endpoint for several projects" or "one deployment instead of three" is operating
  convenience, not a technical reason. Custom global web apps are not available on FirstSpirit
  Cloud as a rule; the platform facts are in the `firstspirit-cloud` skill (its reference
  `cloud-constraints.md`).
- If a web app must be global, keep its set of endpoints, paths and methods small and fixed, and
  write down why local does not work.

## 2. Authorisation: never trust an identifier from the caller

- Every method that takes a project id, element id or asset id checks that **this caller** may
  use it, taken from the caller's own connection, not from a parameter. This includes service
  methods: if the service has a proxy, assume any client-side caller can invoke every method
  ([component-types.md](component-types.md) for the service shape).
- Administrative methods (create a schedule entry, send a test mail, read a configuration) are
  restricted to administrators.
- Run the check **before** a cache lookup or a download, not after.
- Code that runs with a system connection (a schedule task, a repair job) is started only by
  something the caller cannot forge, such as a failure count a user can trigger. State who can
  start it.

## 3. Secrets

- A secret (client secret, API key, token) is used only for the **stored** configuration of the
  project it belongs to. Never combine a stored or environment secret with an address, URL or
  host from the request: the server then sends the secret to whatever host the caller names.
- Secrets do not appear in return objects, log lines, mail texts or exception messages that
  reach a client. Return "present: yes/no", not the value.
- A configuration dialog does not read secrets back into the client in clear text; show a
  placeholder and write only what the user changed.
- A configuration store that rewrites its whole file must refuse to save after a failed read:
  otherwise one read error plus one save wipes every secret.
- Prefer a mechanism the operator controls (environment variable, secret store) over a plain
  file, and say in the module's documentation who can read the file and its backups.

## 4. Outbound requests

- Call only fixed, configured hosts, over https. A "test connection" button that takes a URL
  from the form is a server-side request forgery vector: restrict it to the saved address.
- Check **every redirect hop**, not only the first URL. Block loopback, link-local and private
  address ranges after name resolution; a host-name check alone is not enough.
- Set a connect timeout, a response timeout **and an overall deadline for reading the body**; cap
  the body size.
- Error messages that differ per cause (refused, timeout, TLS, not found) turn a test button into
  a port scanner. Return one generic failure to the caller and log the detail.

## 5. Limits and failure handling

- Limits (connections, sessions, requests, downloads) apply **per user and per source address**,
  not only globally; a global cap can be filled by one user. Give every connection an absolute
  maximum lifetime, not only an idle timeout.
- Every login, connect and download has a timeout; a reservation of a slot expires. A hanging
  upstream must not pin the whole pool.
- A failed-login limiter exists once per application (not once per servlet), counts **every**
  failure that is not the system's fault, does not reset its counter on a success, and does not
  key on the connection's remote address alone when a proxy sits in front.
- One failing upstream call must not put every project into an outage state, send mails or start
  repair jobs. Distinguish "the upstream is down" from "this request was refused".
- Negative results (not found, not allowed) are cached briefly, otherwise random identifiers
  become free upstream load.

## 6. Components and web endpoints

- No test, mock, demo or dummy component in the production module. A public component is callable
  by scripts. Detect components by exact name, not by substring of a script's source.
- State-changing POST endpoints require a custom request header; reject GET for them.
  Responses carrying tokens send `no-store`.
- No secrets and, where avoidable, no login tickets in URLs: URLs reach logs, proxies and
  referrers. If a ticket must be in the URL, send `no-referrer` and tell the operator which logs
  see it.
- Set session cookie flags (HttpOnly, Secure, SameSite) explicitly; rotate the session id on login;
  restrict methods (TRACE, OPTIONS, HEAD) and check the error pages.
- Images and files from outside: cap decoded dimensions, not only bytes; a small file can decode
  to a very large bitmap.

## 7. Build and supply chain

- Every release carries an SBOM and a scan result. Suppressions are time-limited and justified;
  the file they refer to (a VEX statement) is committed with the module.
- Re-scan the SBOM on a schedule even when the module is not rebuilt: vulnerabilities appear
  without code changes.
- Remove merge and backup leftovers (`*.orig`, `*.rej`, `*.bak`) from the repository.

## 8. Tests that prove the above

- HTTP-level tests per servlet: methods, headers, status codes, the denial paths.
- At least one test per rule in sections 2 to 5, including "caller without rights is refused" and
  "failure other than a bad credential still counts".
- Tests with mocks do not prove behaviour on the platform. Test the login with a real server, the
  proxy address that arrives at the container, and an ordinary editor calling the service, on a
  test stage before a further stage.

## Reviewing a module with this list

Read the code for each section; do not stop at the descriptor. The questions that found the most
in practice: which caller can reach each service method, what happens with a blank secret and a
foreign address, what happens when the upstream hangs, which limiter counts what, and what ships
in the production module.
