#!/bin/sh
# fs-cli-export.sh — run FS-CLI (fsdevtools) with the settings that actually work
# against a modern FirstSpirit server, without rediscovering the launcher's traps.
#
# It encodes three things this skill documents:
#   1. a JRE/JDK >= the Access API jar's Java version (default: the FirstSpirit launcher's bundled JRE — 21 or 25 depending on the launcher build),
#   2. the --add-opens flags the shipped launcher drops on a JRE (missing javap),
#   3. HTTPS on 443 as the default connection mode (correct for FirstSpirit Cloud); with
#      FS_CONN=HTTP or SOCKET and no FS_PORT, fs-cli's own mode default applies (8000 / 1088).
#
# It is a thin wrapper around `com.espirit.moddev.cli.Main` — every argument after
# the options below is passed straight through, so it runs ANY fs-cli command, e.g.:
#     FS_HOST=my.host FS_PROJECT="My Project" FS_SYNC_DIR=./out \
#     FS_USER=login FS_PWD=secret  fs-cli-export.sh \
#       export projectproperty:ALL templatestore pagestore sitestore mediastore globalstore contentstore
# or just:  FS_HOST=my.host FS_USER=login FS_PWD=secret  fs-cli-export.sh -p "My Project" test
#
# Configuration via environment (all optional except where noted):
#   FS_CLI_HOME  path to the extracted fs-cli dir (contains bin/ lib/ conf/).
#                Default: $FS_CLI_HOME, else ./fsdevtools/fs-cli, else ./fs-cli.
#   JAVA_HOME    a JDK/JRE >= the Access API jar's Java version. If unset, tries
#                the FirstSpirit FSLauncher bundled JRE (21+), then /usr/libexec/java_home.
#   FS_HOST      server host (no scheme).                      [required for connecting commands]
#   FS_PORT      port. Default 443 for HTTPS; otherwise not passed, so fs-cli uses its mode
#                default (HTTP 8000, SOCKET 1088) or the fsport environment variable.
#   FS_CONN      connection mode HTTP|HTTPS|SOCKET. Default HTTPS.
#   FS_USER  / FS_USERNAME   FirstSpirit login.
#   FS_PWD   / FS_PASSWORD   password. Or no password in the environment at all, see the next two.
#   FS_CONNECTION_FILE       a connection file (KEY=VALUE lines, keys FS_…) that fills whatever of the variables
#                            above is not set in the environment. Read by fs-connection.sh next to this script (needs bash):
#                            line by line, never sourced. Keep it chmod 600 and out of Git.
#   FS_PASSWORD_SOURCE       keychain:NAME, in the environment or in that file: the password is read from the
#                            system's password store (macOS Keychain, or secret-tool on Linux), entry NAME of the
#                            account FS_USER / FS_USERNAME. fs-connection.sh says how to store it.
#   FS_PROJECT   project NAME (not id). Passed as -p when set.
#   FS_SYNC_DIR  sync directory. Passed as -sd when set.
#   FS_RESULT    result JSON path. Passed as -rf when set.
#
# The password is handed to fs-cli through the environment variable fspwd (fs-cli reads it when
# -pwd is absent), never on the command line where `ps` would show it, and is redacted from this
# script's own stdout/stderr.
#
# Every run keeps its (redacted) fs-cli output in results/firstspirit-external-sync-export/<run>/fs-cli.log
# and appends one summary line to logs/firstspirit-external-sync-export.log — the portfolio's
# shared output layout. Both live under the output root: $FS_OUT_ROOT if set, else the working
# directory. Add results/ and logs/ to .gitignore when running inside another repo; the
# exported project itself goes where FS_SYNC_DIR says.
#
# Note: we deliberately do NOT use `set -e`. This is a wrapper around a tool that
# is expected to fail sometimes (bad identifier, auth, connection); `set -e` would
# abort before the run's own output could be surfaced/redacted, hiding the very
# diagnostics the operator needs. We capture and propagate fs-cli's exit code
# explicitly instead.
set -u

FS_CLI_HOME="${FS_CLI_HOME:-}"
if [ -z "$FS_CLI_HOME" ]; then
  if [ -d "./fsdevtools/fs-cli" ]; then FS_CLI_HOME="./fsdevtools/fs-cli"
  elif [ -d "./fs-cli" ]; then FS_CLI_HOME="./fs-cli"
  else echo "fs-cli-export: set FS_CLI_HOME to the extracted fs-cli directory" >&2; exit 2; fi
fi
[ -d "$FS_CLI_HOME/lib" ] || { echo "fs-cli-export: no lib/ under FS_CLI_HOME=$FS_CLI_HOME" >&2; exit 2; }

# --- resolve a Java >= 21 ----------------------------------------------------
if [ -z "${JAVA_HOME:-}" ]; then
  for c in "$HOME"/.firstspirit/FSLauncher/jre/*/jre-mac-arm/*/Contents/Home \
           "$HOME"/.firstspirit/FSLauncher/jre/*/jre-mac/*/Contents/Home; do
    [ -x "$c/bin/java" ] && { JAVA_HOME="$c"; break; }
  done
fi
if [ -z "${JAVA_HOME:-}" ] && [ -x /usr/libexec/java_home ]; then
  JAVA_HOME="$(/usr/libexec/java_home -v 21+ 2>/dev/null || /usr/libexec/java_home 2>/dev/null || true)"
fi
[ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ] || {
  echo "fs-cli-export: no usable JAVA_HOME (need a JDK/JRE >= the Access API jar's version, normally 21)" >&2; exit 2; }
export JAVA_HOME

# --- assemble connection options from env ------------------------------------
for a in "$@"; do
  case "$a" in
    -pwd | --password | -pwd=* | --password=*)   # spaced so the password gate does not read "=*|--…" as a literal
      echo "fs-cli-export: refusing -pwd on the command line (visible in ps); set FS_PWD (or FS_PASSWORD) instead" >&2; exit 2 ;;
  esac
done
USER_VAL="${FS_USER:-${FS_USERNAME:-}}"
PWD_VAL="${FS_PWD:-${FS_PASSWORD:-}}"
# A connection file or the password store: both through fs-connection.sh (bash; this wrapper is POSIX sh, so the reader
# is run, not sourced). The environment wins, the file fills what is not set. Nothing to do when neither is asked for.
if [ -n "${FS_CONNECTION_FILE:-}" ] || { [ -z "$PWD_VAL" ] && [ -n "${FS_PASSWORD_SOURCE:-}" ]; }; then
  FSC_READER="$(dirname "$0")/fs-connection.sh"
  [ -f "$FSC_READER" ] || { echo "fs-cli-export: fs-connection.sh is missing: it belongs next to this script" >&2; exit 2; }
  command -v bash >/dev/null || { echo "fs-cli-export: a connection file or FS_PASSWORD_SOURCE needs bash; without it, set the variables in the environment" >&2; exit 2; }
  FSC_FILE="${FS_CONNECTION_FILE:-}"
  [ -z "$FSC_FILE" ] || [ -f "$FSC_FILE" ] || { echo "fs-cli-export: connection file not found: $FSC_FILE" >&2; exit 2; }
  fsc_get() { if [ -n "$FSC_FILE" ]; then bash "$FSC_READER" get "$1" "$FSC_FILE"; else bash "$FSC_READER" get "$1"; fi; }
  FS_HOST="$(fsc_get FS_HOST)" || exit 2
  FS_PORT="$(fsc_get FS_PORT)" || exit 2
  FS_CONN="$(fsc_get FS_CONN)" || exit 2
  FS_PROJECT="$(fsc_get FS_PROJECT)" || exit 2
  FS_SYNC_DIR="$(fsc_get FS_SYNC_DIR)" || exit 2
  FS_RESULT="$(fsc_get FS_RESULT)" || exit 2
  FS_PASSWORD_SOURCE="$(fsc_get FS_PASSWORD_SOURCE)" || exit 2
  [ -n "$USER_VAL" ] || { USER_VAL="$(fsc_get FS_USER)" || exit 2; }
  [ -n "$USER_VAL" ] || { USER_VAL="$(fsc_get FS_USERNAME)" || exit 2; }
  [ -n "$PWD_VAL" ] || { PWD_VAL="$(fsc_get FS_PWD)" || exit 2; }
  if [ -z "$PWD_VAL" ]; then
    # FS_USERNAME and FS_PASSWORD_SOURCE for this one call only: the store is asked for the login this wrapper uses.
    if [ -n "$FSC_FILE" ]; then PWD_VAL="$(env FS_USERNAME="$USER_VAL" FS_PASSWORD_SOURCE="$FS_PASSWORD_SOURCE" bash "$FSC_READER" get FS_PASSWORD "$FSC_FILE")" || exit 2
    else PWD_VAL="$(env FS_USERNAME="$USER_VAL" FS_PASSWORD_SOURCE="$FS_PASSWORD_SOURCE" bash "$FSC_READER" get FS_PASSWORD)" || exit 2; fi
  fi
fi

# fs-cli wants: <global options> <command> [args]. The caller's command+args are
# in "$@"; we append the env-derived global options after them, then rotate the
# caller args to the end so the globals lead. (Doing this without clobbering the
# caller args, and preserving values that contain spaces, e.g. FS_SYNC_DIR.)
orig_count=$#
# the caller's command word (for the run log) = first argument that is not an option or its value.
# Value-taking global options (fs-cli 4.8.9 GlobalConfig) skip their value; -e and the other
# boolean flags (--dont-create-sync-dir, -a) take none.
CMD=""; skip=0
for a in "$@"; do
  if [ "$skip" = 1 ]; then skip=0; continue; fi
  case "$a" in
    -p|--project|-sd|--syncDir|-rf|--resultFile|-h|--host|-port|-c|--conn-mode|--conn-encryption|--conn-compression|-sz|--servletzone|-hph|--httpproxyhost|-hpp|--httpproxyport|-u|--user) skip=1 ;;
    -*) ;;
    *) [ -n "$CMD" ] || CMD="$a" ;;
  esac
done
[ -n "${FS_HOST:-}" ]    && set -- "$@" -h "$FS_HOST"
# -port only when we know it: FS_PORT, or 443 for the HTTPS (Cloud) default. For HTTP / SOCKET
# fs-cli falls back to the fsport env var, then to its mode default (8000 / 1088).
if [ -n "${FS_PORT:-}" ]; then set -- "$@" -port "$FS_PORT"
elif [ "$(printf '%s' "${FS_CONN:-HTTPS}" | tr '[:lower:]' '[:upper:]')" = HTTPS ]; then set -- "$@" -port 443; fi   # case-insensitive: FS_CONN=https is common
set -- "$@" -c "${FS_CONN:-HTTPS}"
[ -n "$USER_VAL" ]       && set -- "$@" -u "$USER_VAL"
# env, not argv: keeps the password out of `ps`. FS_PWD / FS_PASSWORD win over an fspwd already in the
# caller's environment; with neither set, an inherited fspwd is left as it is. Never falls back to -pwd.
[ -n "$PWD_VAL" ]        && { fspwd="$PWD_VAL"; export fspwd; }
[ -n "${FS_PROJECT:-}" ] && set -- "$@" -p "$FS_PROJECT"
[ -n "${FS_SYNC_DIR:-}" ]&& set -- "$@" -sd "$FS_SYNC_DIR"
[ -n "${FS_RESULT:-}" ]  && set -- "$@" -rf "$FS_RESULT"
i=0
while [ "$i" -lt "$orig_count" ]; do
  a="$1"; shift; set -- "$@" "$a"; i=$((i + 1))
done

# --- shared results/ + logs/ layout (see header) ------------------------------
out_root() {
  if [ -n "${FS_OUT_ROOT:-}" ]; then printf '%s' "$FS_OUT_ROOT"; return; fi
  printf '%s' "$PWD"
}
ROOT_OUT="$(out_root)"
RUN="$(date +%Y-%m-%d-%H%M%S)"
OUT="$ROOT_OUT/results/firstspirit-external-sync-export/$RUN"
[ -e "$OUT" ] && OUT="$OUT-$$"          # two runs in the same second keep separate dirs
RUNLOG="$ROOT_OUT/logs/firstspirit-external-sync-export.log"
mkdir -p "$OUT" "$ROOT_OUT/logs" 2>/dev/null || { OUT="$(mktemp -d)"; RUNLOG=/dev/null; }
STARTED="$(date +%s)"
logrun() {
  st="$1"; res=ok; [ "$st" = 0 ] || res="fail($st)"
  printf '%s %s host=%s project="%s" sync_dir="%s" result=%s took=%ss log=%s\n' \
    "$(date +%Y-%m-%dT%H:%M:%S%z)" "${CMD:-fs-cli}" "${FS_HOST:-}" "${FS_PROJECT:-}" "${FS_SYNC_DIR:-}" \
    "$res" "$(( $(date +%s) - STARTED ))" "${OUT#"$ROOT_OUT"/}/fs-cli.log" >> "$RUNLOG" 2>/dev/null || true
}

# --- run, redacting the password from our own output -------------------------
run() {
  "$JAVA_HOME/bin/java" \
    --add-opens=java.base/sun.reflect.annotation=ALL-UNNAMED \
    --add-opens=java.base/java.util=ALL-UNNAMED \
    --add-opens=java.base/java.lang=ALL-UNNAMED \
    -Xmx512m \
    -Dlog4j.configurationFile="$FS_CLI_HOME/conf/log4j2.xml" \
    -cp "$FS_CLI_HOME/lib/*" com.espirit.moddev.cli.Main "$@"
}

# fs-cli's output is captured, redacted, kept as the run's fs-cli.log and echoed. The
# capture (instead of a pipe) preserves fs-cli's exit code — PIPESTATUS is not POSIX sh.
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
run "$@" >"$tmp" 2>&1; status=$?
if [ -n "$PWD_VAL" ]; then
  esc=$(printf '%s' "$PWD_VAL" | sed 's/[][\.*^$/+?(){}|]/\\&/g')
  sed -E "s/${esc}/***/g" "$tmp" > "$OUT/fs-cli.log"
else
  cp "$tmp" "$OUT/fs-cli.log"
fi
cat "$OUT/fs-cli.log"
logrun "$status"
exit "$status"
