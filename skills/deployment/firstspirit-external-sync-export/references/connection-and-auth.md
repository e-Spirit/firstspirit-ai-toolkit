# Connection and authentication

Gates 2 and 3: **reach the server**, then **authenticate**. Getting the
connection mode wrong looks like a network/transport error; getting auth wrong
looks like a login error. They are distinct — read the message.

## Connection options

fs-cli's global connection options (before the command word):

| Option | Meaning | Note |
|---|---|---|
| `-h`, `--host` | server host | hostname only, no scheme |
| `-port` | port | default by mode: `8000` for HTTP and HTTPS, `1088` for SOCKET (or the `fsport` env var) `[core]`; Cloud needs an explicit `-port 443` |
| `-c`, `--conn-mode` | `HTTP` \| `HTTPS` \| `SOCKET` | default `HTTP` |
| `-e` | error mode: print stack traces | boolean flag, takes no value |
| `-sz`, `--servletzone` | servlet zone | default `/` |
| `-u`, `--user` | FirstSpirit login | |
| `-pwd`, `--password` | password | **avoid** — visible in `ps`; use the `fspwd` env var (see below) |
| `-p`, `--project` | project **name** | not the numeric id |

### Choosing the connection mode

- **`SOCKET`** — the classic direct socket connection (default port `1088`, in
  fs-cli and in the FirstSpirit server tools `[core]`). For self-hosted servers
  exposing the socket port.
- **`HTTP`** — builds `http://host:port`. For servers reachable over plain HTTP.
- **`HTTPS`** — builds `https://host:port` (and `wss://` for the websocket
  channel). **Required for FirstSpirit Cloud** and any TLS-terminating
  front-end.

**Cloud symptom if you use the default `HTTP` on 443:** the request hits the AWS
load balancer as plaintext and is rejected before FirstSpirit ever sees it:

```
IOException: Unexpected HTTP state: (400) … server=awselb/2.0 …
http://<host>:443/servlet/ClientIO/…
```

Switch to `-c HTTPS`. The websocket channel then connects
(`wss://<host>/websocket/ClientIO/… successfully connected`) and you progress to
the auth gate.

> A quick out-of-band check of the host tells you what you're dealing with:
> `curl -sSI https://<host>/` on a Cloud instance 302-redirects to
> the Keycloak SSO host of the platform (`/auth/realms/<realm>/…`) — i.e. it is
> **Keycloak-fronted**, so HTTPS mode is mandatory.

## Authentication

Pass a FirstSpirit login valid for that instance via `-u` and the `fspwd` environment variable (not `-pwd`, which `ps` shows). On a
**Cloud** instance the login is the account in the instance's Keycloak realm
(username is typically the email); fs-cli's HTTPS connection performs the login,
so a normal user/password works — you do **not** hand fs-cli an OAuth token.

Failure at this gate, *after* the transport connects, is:

```
INFO  FSHttpClient 'WebsocketFSHttpClient(wss://…)' successfully connected.
ERROR couldn't authenticate!
de.espirit.firstspirit.server.authentication.AuthenticationException: couldn't authenticate!
```

That means transport is fine and the **credentials** are wrong/placeholder — fix
the login, not the connection mode.

### Handle the password without exposing it

Never type the password into a command that lands in shell history, a shared
terminal, or a log. Read it from a file the operator owns, and redact it from
anything you print.

```bash
# the operator creates this once, with their own values; you never read it back
cat > ~/.fs-cli-creds.env <<'EOF'
FS_USER=<login>
FS_PWD=<password>
EOF
chmod 600 ~/.fs-cli-creds.env
```

```bash
# at run time: source it, use the vars, redact on the way out
. ~/.fs-cli-creds.env            # shell-local; passed to fs-cli per call below, not exported
redact=$(mktemp); chmod 600 "$redact"
printf 's/%s/***/g\n' "$(printf '%s' "$FS_PWD" | sed 's/[][\.*^$\/+?(){}|]/\\&/g')" > "$redact"
fsuser="$FS_USER" fspwd="$FS_PWD" fs-cli … 2>&1 | sed -E -f "$redact"
rm -f "$redact"
```

With the wrapper `scripts/fs-cli-export.sh` there is a way without a password in any file: set `FS_PASSWORD_SOURCE='keychain:NAME'`
and the wrapper reads the password from the system's password store (macOS Keychain, or `secret-tool` on Linux; entry `NAME`,
account `FS_USER` / `FS_USERNAME`). `FS_CONNECTION_FILE=/path/file.env` names a file that fills whatever of the wrapper's
variables is not in the environment; it is read line by line, never sourced. Both go through `scripts/fs-connection.sh`, the
connection reader the toolkit's scripts share (needs bash); its header gives the format and the command that stores the entry.
The lookup was run on macOS with a test entry on 2026-12-17 `[observed]`; not run against a server or on Linux `[verify]`.

Notes:
- The `<<'EOF'` (quoted heredoc) stops the shell expanding `$` in the password.
- The redaction pattern goes to `sed` through a mode-600 file (`-f`), not on its command line, where every user of the
  machine could read it in the process list for as long as the export runs.
- Any pre-existing project `.env` with a different variable naming
  (`FS_USERNAME` / `FS_PASSWORD`, `FS_REST_BASE_URL`, `FS_PROJECT_ID`) is fine —
  map its names onto `fsuser` / `fspwd`. Confirm its **non-secret** fields (base URL,
  project id) point at the intended server before trusting its secrets.
- `-pwd` has a documented default of `Admin`; never rely on it.

## Test before you export

`fs-cli … test` (= `test connection`) checks transport and login only — it **does not open the
project**. It still prints `Project: <name>` from its configuration, even for a project that does
not exist, and `Project: null` without `-p` (observed once on fs-cli 4.8.9, 2026-10-07). A wrong
project name therefore surfaces only at `export` — or with `test project`, which does open it.
Use the two to separate the gates cleanly:

```bash
. ~/.fs-cli-creds.env            # shell-local; passed to fs-cli per call below, not exported
fsuser="$FS_USER" fspwd="$FS_PWD" fs-cli -h <host> -port 443 -c HTTPS test
fsuser="$FS_USER" fspwd="$FS_PWD" fs-cli -h <host> -port 443 -c HTTPS -p "<Project Name>" test project
```

fs-cli reads `fsuser` / `fspwd` from the environment when `-u` / `-pwd` are omitted (fs-cli 4.8.9
source), which keeps the password out of the process list; `-pwd` on the command line is visible to
every local user via `ps` (observed, 2026-10-07).

Success looks like:

```
INFO Connected to FirstSpirit server at <host> of version <build> (ISOLATED)
INFO Test was successful
```

Only then run the export (`export-command.md`).

---
*Sources: fs-cli 4.8.9 `help`; a verified HTTPS/Keycloak connection to a
FirstSpirit 5.2.260815 Cloud instance (2026-08-03); `[core]` = read in the FSDevTools 4.8.9
source (connection-type defaults, port resolution) and the FirstSpirit server tools. Cloud
identity specifics are owned by `firstspirit-cloud/references/identity-and-access.md`.*
