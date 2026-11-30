#!/usr/bin/env bash
# fs-rest.sh — one call to the FirstSpirit REST API, with the connection taken from a file. Use it instead of
# writing a client: every call is one line, the password never reaches a command line or the output.
#
#   scripts/fs-rest.sh GET  /pages/home                               # path relative to the project
#   scripts/fs-rest.sh GET  /pages/ | jq '.[].uid'                    # body on stdout, status on stderr
#   scripts/fs-rest.sh PATCH /pages/home/sections/1/form/st_text/DE --json tmp/payload.json
#   scripts/fs-rest.sh PUT  /templates/section-templates/teaser/channel-sources/html --text tmp/teaser.html
#   scripts/fs-rest.sh PUT  /templates/section-templates/teaser/gom --xml tmp/teaser.gom.xml
#   scripts/fs-rest.sh PUT  /media/hero/data --file hero.jpg          # multipart, part "file"
#   scripts/fs-rest.sh POST /pages/home/actions --json tmp/release.json
#   scripts/fs-rest.sh GET  /projects/                                # a path starting with /projects, /server or /openapi
#                                                                     # is taken relative to the server, not the project
#   scripts/fs-rest.sh GET  /v3/api-docs --out spec.json              # the OpenAPI document (/rest/v3/api-docs)
#   scripts/fs-rest.sh --target                                       # host, project id and name, user; no password.
#                                                                     # Exit 1 when the server does not answer 2xx
#
# Options:  --env FILE   the connection file (default: $FS_CONNECTION_FILE, else ./connection.env, ./.env, ~/connection.env)
#           --json FILE | --text FILE | --xml FILE | --file FILE    the body and its Content-Type (never inline JSON:
#                        quotes in content break the shell; write the file first)
#           --out FILE   write the body there instead of stdout
#           --raw        print only the body (no status line on stderr)
#           --status     print the status code on stdout after the body, on its own line
# Exit: 0 on 2xx, 1 on any other status, 2 on a usage or connection-file error. Needs curl; jq is yours to add.
# A write (POST, PUT, PATCH, DELETE) names the project id and the connection file in its status line on stderr.
#
# The connection file holds FS_USERNAME, FS_PASSWORD, FS_PROJECT_ID and either FS_REST_BASE_URL
# (https://host[:port]/rest/v1) or FS_HOST (host only; FS_SCHEME and FS_PORT optional). It is read line by line, never
# sourced: KEY=VALUE, a value in single or double quotes (no escapes inside) or bare up to an inline ` #` comment.
# The credentials reach curl through a config file (mode 600, deleted at exit), not through -u.
set -u
usage() { sed -n '2,/^set -u$/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//' >&2; exit 2; }
die() { echo "fs-rest: $*" >&2; exit 2; }

ENV_FILE=""; METHOD=""; PATH_IN=""; BODY=""; CTYPE=""; MULTI=0; OUT=""; RAW=0; SHOW_STATUS=0; TARGET=0
while [ $# -gt 0 ]; do
  case "$1" in
    --env)    shift; ENV_FILE="${1:?--env needs a path}" ;;
    --json)   shift; BODY="${1:?--json needs a file}"; CTYPE="application/json" ;;
    --text)   shift; BODY="${1:?--text needs a file}"; CTYPE="text/plain" ;;
    --xml)    shift; BODY="${1:?--xml needs a file}"; CTYPE="application/xml" ;;
    --file)   shift; BODY="${1:?--file needs a file}"; MULTI=1 ;;
    --out)    shift; OUT="${1:?--out needs a path}" ;;
    --raw)    RAW=1 ;;
    --status) SHOW_STATUS=1 ;;
    --target) TARGET=1 ;;
    -h|--help) usage ;;
    -*)       die "unknown option $1" ;;
    *)        if [ -z "$METHOD" ]; then METHOD="$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]')"
              elif [ -z "$PATH_IN" ]; then PATH_IN="$1"
              else die "unexpected argument $1"; fi ;;
  esac
  shift
done
if [ "$TARGET" = 0 ]; then
  [ -n "$METHOD" ] && [ -n "$PATH_IN" ] || usage
  case "$METHOD" in GET|POST|PUT|PATCH|DELETE) ;; *) die "method must be GET, POST, PUT, PATCH or DELETE" ;; esac
  [ -z "$BODY" ] || [ -r "$BODY" ] || die "body file not readable: $BODY"
fi
command -v curl >/dev/null || die "curl is not installed"

# ---- the connection file ---------------------------------------------------------------------------------------
if [ -z "$ENV_FILE" ]; then
  for c in "${FS_CONNECTION_FILE:-}" ./connection.env ./.env "$HOME/connection.env"; do
    [ -n "$c" ] && [ -f "$c" ] && { ENV_FILE="$c"; break; }
  done
fi
[ -n "$ENV_FILE" ] && [ -f "$ENV_FILE" ] || die "no connection file: pass --env FILE, set FS_CONNECTION_FILE, or put connection.env or .env in the working directory"
for k in FS_USERNAME FS_PASSWORD FS_PROJECT_ID FS_REST_BASE_URL FS_HOST FS_SCHEME FS_PORT; do printf -v "$k" '%s' ''; done
# Read literally, nothing executed; the key is checked before printf -v sees it (an array subscript in a name would run code).
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"
  line="${line#"${line%%[![:space:]]*}"}"
  case "$line" in ''|'#'*) continue ;; esac
  case "$line" in export[[:space:]]*) line="${line#export}"; line="${line#"${line%%[![:space:]]*}"}" ;; esac
  case "$line" in *=*) ;; *) continue ;; esac
  k="${line%%=*}"; v="${line#*=}"
  [[ "$k" =~ ^FS_[A-Z0-9_]+$ ]] || continue
  case "$v" in
    \'*) v="${v#\'}"; v="${v%%\'*}" ;;
    \"*) v="${v#\"}"; v="${v%%\"*}" ;;
    *)   v="${v%%[[:space:]]#*}"; v="${v%"${v##*[![:space:]]}"}" ;;
  esac
  printf -v "$k" '%s' "$v"
done < "$ENV_FILE"
if [ -z "$FS_REST_BASE_URL" ] && [ -n "$FS_HOST" ]; then
  FS_HOST="${FS_HOST#*://}"; FS_HOST="${FS_HOST%%/*}"
  s="${FS_SCHEME:-https}"; p="${FS_PORT:-}"
  if [ -n "$p" ] && ! { [ "$s" = https ] && [ "$p" = 443 ]; } && ! { [ "$s" = http ] && [ "$p" = 80 ]; }; then FS_REST_BASE_URL="$s://$FS_HOST:$p/rest/v1"; else FS_REST_BASE_URL="$s://$FS_HOST/rest/v1"; fi
fi
for v in FS_USERNAME FS_PASSWORD FS_PROJECT_ID FS_REST_BASE_URL; do
  [ -n "${!v}" ] || die "$v is empty or missing in $ENV_FILE (FS_REST_BASE_URL, or FS_HOST for the host alone)"
done
FS_REST_BASE_URL="${FS_REST_BASE_URL%/}"
case "$FS_REST_BASE_URL" in */rest/v1) ;; *) FS_REST_BASE_URL="$FS_REST_BASE_URL/rest/v1" ;; esac

CURLRC="$(mktemp "${TMPDIR:-/tmp}/fs-rest.XXXXXX")" || die "cannot create the curl config file"
chmod 600 "$CURLRC"
esc() { printf '%s' "$1" | sed 's/[\\"]/\\&/g'; }
printf 'user = "%s:%s"\n' "$(esc "$FS_USERNAME")" "$(esc "$FS_PASSWORD")" > "$CURLRC"
trap 'rm -f "$CURLRC"' EXIT

# ---- the URL -----------------------------------------------------------------------------------------------------
IN_PROJECT=1
case "$PATH_IN" in
  /projects|/projects/*|/server|/server/*|/openapi|/openapi/*) URL="$FS_REST_BASE_URL$PATH_IN"; IN_PROJECT=0 ;;
  /v3/*) URL="${FS_REST_BASE_URL%/v1}$PATH_IN"; IN_PROJECT=0 ;;   # the OpenAPI document: /rest/v3/api-docs
  /*) URL="$FS_REST_BASE_URL/projects/$FS_PROJECT_ID$PATH_IN" ;;
  "") URL="" ;;
  *)  URL="$FS_REST_BASE_URL/projects/$FS_PROJECT_ID/$PATH_IN" ;;
esac
HOST="${FS_REST_BASE_URL#*://}"; HOST="${HOST%%/*}"

if [ "$TARGET" = 1 ]; then
  RESP="$(mktemp "${TMPDIR:-/tmp}/fs-rest-body.XXXXXX")" || die "cannot create the response file"
  trap 'rm -f "$CURLRC" "$RESP"' EXIT
  STATUS="$(curl -s -K "$CURLRC" -o "$RESP" -w '%{http_code}' "$FS_REST_BASE_URL/projects/$FS_PROJECT_ID" 2>/dev/null)"
  [ -n "$STATUS" ] || STATUS=000
  name="$(sed -n 's/.*"name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$RESP" | head -1)"
  echo "host $HOST, project $FS_PROJECT_ID${name:+ ($name)}, user $FS_USERNAME, file $ENV_FILE, status $STATUS"
  case "$STATUS" in
    2??) exit 0 ;;
    000) echo "fs-rest: no answer from $HOST (network, DNS or TLS): the target is NOT confirmed" >&2 ;;
    401) echo "fs-rest: 401, the login was refused (user or password in $ENV_FILE): the target is NOT confirmed" >&2 ;;
    404) echo "fs-rest: 404, no project with the id $FS_PROJECT_ID on $HOST (FS_PROJECT_ID in $ENV_FILE): the target is NOT confirmed" >&2 ;;
    *)   echo "fs-rest: the server answered $STATUS for project $FS_PROJECT_ID: the target is NOT confirmed" >&2 ;;
  esac
  exit 1
fi

# ---- the call ----------------------------------------------------------------------------------------------------
RESP="$(mktemp "${TMPDIR:-/tmp}/fs-rest-body.XXXXXX")" || die "cannot create the response file"
trap 'rm -f "$CURLRC" "$RESP"' EXIT
args=(-s -K "$CURLRC" -X "$METHOD" -o "$RESP" -w '%{http_code}')
if [ "$MULTI" = 1 ]; then args+=(-F "file=@$BODY")
elif [ -n "$BODY" ]; then args+=(-H "Content-Type: $CTYPE" --data-binary "@$BODY"); fi
STATUS="$(curl "${args[@]}" "$URL" 2>/dev/null)"   # curl prints 000 itself when there is no answer
[ -n "$STATUS" ] || STATUS=000
if [ -n "$OUT" ]; then cp "$RESP" "$OUT"
else { cat "$RESP"; [ -s "$RESP" ] && [ "$(tail -c1 "$RESP" | od -An -c | tr -d ' ')" != '\n' ] && echo; } 2>/dev/null; fi   # quiet when the reader stops early (head)
[ "$SHOW_STATUS" = 1 ] && echo "$STATUS"
WHERE=""; [ "$METHOD" = GET ] || [ "$IN_PROJECT" = 0 ] || WHERE=" (project $FS_PROJECT_ID, $ENV_FILE)"
[ "$RAW" = 1 ] || echo "fs-rest: $METHOD ${URL#"$FS_REST_BASE_URL"} -> $STATUS$WHERE" >&2
case "$STATUS" in
  2??) exit 0 ;;
  000) echo "fs-rest: no answer from $HOST (network, DNS or TLS)" >&2; exit 1 ;;
  401) echo "fs-rest: 401, the login was refused (user or password in $ENV_FILE; a \$ in the password must be quoted)" >&2; exit 1 ;;
  403) echo "fs-rest: 403, the user lacks the right for this (store permission in the project, or the group has none)" >&2; exit 1 ;;
  404) if [ "$IN_PROJECT" = 1 ]; then echo "fs-rest: 404, no such endpoint or element (path, uid, or the project id $FS_PROJECT_ID)" >&2
       else echo "fs-rest: 404, no such endpoint or element (path or uid)" >&2; fi; exit 1 ;;
  *)   exit 1 ;;
esac
