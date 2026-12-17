#!/usr/bin/env bash
# fs-connection.sh — the one reader of a FirstSpirit connection file. Every script of the toolkit that needs the
# connection sources this file (bash) or runs it (anything else), so the format and the password handling are the same
# everywhere. The same file ships with each skill that needs it; do not edit a copy, the copies are kept identical.
#
# The connection file: one KEY=VALUE per line, keys FS_… (FS_USERNAME, FS_PASSWORD, FS_PROJECT_ID, FS_REST_BASE_URL or
# FS_HOST, and whatever else the calling script documents). A value stands in single or double quotes (no escapes
# inside; the closing quote ends it) or bare up to an inline ` #` comment. `export` in front and a CRLF line end are
# accepted. The file is read line by line and never sourced: nothing in it is executed, a `$` is a `$`.
#
# The password need not be in the file: leave FS_PASSWORD out and set FS_PASSWORD_SOURCE='keychain:NAME'. The entry
# NAME of the account FS_USERNAME is then read from the system's password store: the macOS Keychain (security) or, on
# Linux, the Secret Service (secret-tool, attributes service and account). Store it once, the tool asks for the password:
#   security add-generic-password -a 'LOGIN' -s 'NAME' -w                              # macOS
#   secret-tool store --label='FirstSpirit' service 'NAME' account 'LOGIN'             # Linux
# NAME is a label of yours (letters, digits, dot, underscore, hyphen), never a command. A non-empty FS_PASSWORD wins.
#
# Sourced (bash):
#   fs_connection_read FILE [keep]   set the FS_… variables of FILE in this shell (not exported). With `keep`, a
#                                    variable that is already non-empty stays as it is (the environment wins).
#   fs_connection_password [ACCOUNT] fill FS_PASSWORD from FS_PASSWORD_SOURCE when it is empty. ACCOUNT defaults to
#                                    FS_USERNAME. Nothing to do is success.
#   Both return 1 on a problem and put the reason, never a value, into FSC_ERROR. They do not exit and print nothing.
#
# Run (for a script in another language):
#   fs-connection.sh emit [FILE]     start from the FS_… variables of the environment, fill the empty ones from FILE,
#                                    resolve the password, and print every FS_… variable as KEY=VALUE, each ended by a
#                                    NUL byte, on stdout. Read it from a pipe; never show it. Exit 2 with the reason on
#                                    stderr on a problem.
#   fs-connection.sh get KEY [FILE]  the same, for one variable: prints its value and nothing else (empty when it is
#                                    not set). The password store is asked only for KEY = FS_PASSWORD. For a POSIX sh
#                                    script, which cannot source this file:  FS_HOST="$(bash fs-connection.sh get FS_HOST "$file")"
# Needs bash 3.2 or newer; no other tool unless FS_PASSWORD_SOURCE is used.

FSC_ERROR=""

fs_connection_read() {
  local file="${1:-}" keep="${2:-}" line k v
  FSC_ERROR=""
  [ -n "$file" ] && [ -f "$file" ] && [ -r "$file" ] || { FSC_ERROR="connection file not found or not readable: ${file:-(none given)}"; return 1; }
  # The key is checked against a strict pattern BEFORE it reaches `printf -v`: bash evaluates an array subscript in a
  # name (`FS_X[$(cmd)]=…`) before it rejects it, which would run code from the file.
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
    if [ "$keep" = keep ] && [ -n "${!k:-}" ]; then continue; fi
    printf -v "$k" '%s' "$v"
  done < "$file"
  return 0
}

fs_connection_password() {
  local account="${1:-${FS_USERNAME:-}}" source="${FS_PASSWORD_SOURCE:-}" name hint out line hex ch
  FSC_ERROR=""
  [ -z "${FS_PASSWORD:-}" ] && [ -n "$source" ] || return 0
  case "$source" in
    keychain:*) name="${source#keychain:}" ;;
    *) FSC_ERROR="FS_PASSWORD_SOURCE must be keychain:NAME"; return 1 ;;
  esac
  [[ "$name" =~ ^[A-Za-z0-9._][A-Za-z0-9._-]*$ ]] || { FSC_ERROR="the name in FS_PASSWORD_SOURCE may hold letters, digits, dot, underscore and hyphen only"; return 1; }
  [ -n "$account" ] || { FSC_ERROR="the login is empty or missing (FS_USERNAME): the password store is asked for that account"; return 1; }
  if [ "$(uname -s)" = Darwin ] && command -v security >/dev/null; then
    # -g, not -w: -w prints a password that holds anything but plain printable characters (an umlaut, a quote, a
    # backslash) as hex digits, with nothing that tells them from a password. -g marks that form with 0x.
    out="$(security find-generic-password -a "$account" -s "$name" -g 2>&1)" || out=""
    FS_PASSWORD=""
    while IFS= read -r line; do
      case "$line" in
        'password: 0x'*)
          hex="${line#password: 0x}"; hex="${hex%%[[:space:]]*}"
          if [[ "$hex" =~ ^([0-9A-Fa-f][0-9A-Fa-f])+$ ]]; then
            while [ -n "$hex" ]; do printf -v ch '%b' "\\x${hex:0:2}"; FS_PASSWORD="$FS_PASSWORD$ch"; hex="${hex:2}"; done
          fi
          break ;;
        'password: "'*) line="${line#password: \"}"; FS_PASSWORD="${line%\"}"; break ;;
      esac
    done <<< "$out"
    out=""
    hint="security add-generic-password -a 'LOGIN' -s '$name' -w"
  elif command -v secret-tool >/dev/null; then
    FS_PASSWORD="$(secret-tool lookup service "$name" account "$account" 2>/dev/null)" || FS_PASSWORD=""
    hint="secret-tool store --label='FirstSpirit' service '$name' account 'LOGIN'"
  else
    FSC_ERROR="FS_PASSWORD_SOURCE needs the macOS Keychain (security) or the Secret Service (secret-tool); neither is here. Give FS_PASSWORD instead"
    return 1
  fi
  [ -n "$FS_PASSWORD" ] || { FSC_ERROR="the password store has no entry '$name' for the login in FS_USERNAME (or access was denied). Store it with: $hint"; return 1; }
  return 0
}

# Run, not sourced: the emit mode for callers in another language.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  set -u
  _fsc_mode="${1:-}"; _fsc_key=""; _fsc_file=""
  case "$_fsc_mode" in
    emit) _fsc_file="${2:-}" ;;
    get)  _fsc_key="${2:-}"; _fsc_file="${3:-}"
          [[ "$_fsc_key" =~ ^FS_[A-Z0-9_]+$ ]] || { echo "fs-connection: get needs a key of the form FS_…" >&2; exit 2; } ;;
    *) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2 ;;
  esac
  if [ -n "$_fsc_file" ]; then fs_connection_read "$_fsc_file" keep || { echo "fs-connection: $FSC_ERROR" >&2; exit 2; }; fi
  if [ "$_fsc_mode" = get ]; then
    if [ "$_fsc_key" = FS_PASSWORD ]; then fs_connection_password || { echo "fs-connection: $FSC_ERROR" >&2; exit 2; }; fi
    printf '%s' "${!_fsc_key:-}"; exit 0
  fi
  fs_connection_password || { echo "fs-connection: $FSC_ERROR" >&2; exit 2; }
  for _fsc_k in $(compgen -v FS_); do
    [[ "$_fsc_k" =~ ^FS_[A-Z0-9_]+$ ]] || continue
    printf '%s=%s\0' "$_fsc_k" "${!_fsc_k}"
  done
fi
