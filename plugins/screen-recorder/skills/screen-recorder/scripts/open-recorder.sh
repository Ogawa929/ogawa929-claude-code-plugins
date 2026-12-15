#!/usr/bin/env bash
# Open the bundled screen recorder page (assets/recorder.html) in the user's browser.
#
# Usage: open-recorder.sh [--print] [--help]
#   --print   Detect the environment and print where the page is, without opening it.
#
# Output is "key: value" lines for the caller to read:
#   environment  macos | linux | wsl | windows | unknown
#   page         the page's path on this machine
#   target       what is handed to the opener (a Windows path on WSL / Git Bash)
#   file-url     a file:// URL to paste into a browser's address bar by hand
#   opener       the command that was used
#   status       launched | printed | failed | no-display
#
# Exit codes: 0 launched or printed, 1 no opener worked, 2 no graphical display (remote shell).
#
# Environment:
#   BROWSER                       used first when set (colon-separated list; "%s" marks the target)
#   SCREEN_RECORDER_PATH_STYLE    on WSL, "windows" (default) hands $BROWSER a Windows path;
#                                 "linux" hands it the Linux path (for a Linux browser under WSLg)

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
page="$(cd "$script_dir/../assets" && pwd)/recorder.html"

mode=open
case "${1:-}" in
  --print) mode=print ;;
  -h|--help) sed -n '2,21p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "unknown option: $1 (try --help)" >&2; exit 64 ;;
esac

if [ ! -f "$page" ]; then
  echo "status: failed"
  echo "error: page not found at $page" >&2
  exit 1
fi

detect_environment() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    MINGW*|MSYS*|CYGWIN*) echo windows ;;
    Linux)
      if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
        echo wsl
      else
        echo linux
      fi ;;
    *) echo unknown ;;
  esac
}

# Percent-encode the characters that break a file:// URL.
url_path() {
  printf '%s' "$1" | sed -e 's/%/%25/g' -e 's/ /%20/g' -e 's/#/%23/g' -e 's/?/%3F/g'
}

env_name="$(detect_environment)"
target="$page"
file_url="file://$(url_path "$page")"

case "$env_name" in
  wsl)
    if win_path="$(wslpath -w "$page" 2>/dev/null)"; then
      # \\wsl.localhost\Ubuntu\home\...  ->  file://wsl.localhost/Ubuntu/home/...
      file_url="file:$(url_path "$(printf '%s' "$win_path" | tr '\\' '/')")"
      [ "${SCREEN_RECORDER_PATH_STYLE:-windows}" = "linux" ] || target="$win_path"
    fi ;;
  windows)
    if command -v cygpath >/dev/null 2>&1; then
      win_path="$(cygpath -w "$page")"
      target="$win_path"
      file_url="file:///$(url_path "$(printf '%s' "$win_path" | tr '\\' '/')")"
    fi ;;
esac

echo "environment: $env_name"
echo "page: $page"
echo "target: $target"
echo "file-url: $file_url"

if [ "$mode" = print ]; then
  echo "status: printed"
  exit 0
fi

# Run an opener in the background. It counts as launched if it is still running
# after a short wait (a browser binary that stays open) or exited with status 0.
launch() {
  "$@" >/dev/null 2>&1 &
  local pid=$! i
  for i in 1 2 3 4 5 6; do
    if ! kill -0 "$pid" 2>/dev/null; then
      wait "$pid"
      return $?
    fi
    sleep 0.5
  done
  disown "$pid" 2>/dev/null || true
  return 0
}

# Same, for openers whose exit status means nothing (explorer.exe always exits 1).
launch_ignoring_status() {
  "$@" >/dev/null 2>&1 &
  sleep 1
  return 0
}

# $BROWSER may hold several commands separated by ":"; "%s" marks where the target goes.
try_browser_var() {
  local entry word replaced i
  local -a entries words
  IFS=':' read -r -a entries <<< "$BROWSER"
  for entry in "${entries[@]}"; do
    [ -n "$entry" ] || continue
    read -r -a words <<< "$entry"
    [ "${#words[@]}" -gt 0 ] || continue
    replaced=0
    for i in "${!words[@]}"; do
      word="${words[$i]}"
      if [[ "$word" == *%s* ]]; then
        # Splice instead of ${word//%s/$target}: bash 5.2 rewrites backslashes in a
        # substitution's replacement, which would mangle a \\wsl.localhost\... path.
        words[$i]="${word%%%s*}$target${word#*%s}"
        replaced=1
      fi
    done
    [ "$replaced" = 1 ] || words+=("$target")
    if launch "${words[@]}"; then
      echo "opener: \$BROWSER ($entry)"
      return 0
    fi
  done
  return 1
}

succeed() { echo "opener: $1"; echo "status: launched"; exit 0; }

if [ -n "${BROWSER:-}" ] && try_browser_var; then
  echo "status: launched"
  exit 0
fi

case "$env_name" in
  macos)
    command -v open >/dev/null 2>&1 && launch open "$page" && succeed "open" ;;
  wsl)
    command -v wslview >/dev/null 2>&1 && launch wslview "$page" && succeed "wslview"
    if [ "$target" != "$page" ]; then
      command -v explorer.exe >/dev/null 2>&1 && launch_ignoring_status explorer.exe "$target" && succeed "explorer.exe"
      command -v cmd.exe >/dev/null 2>&1 && launch cmd.exe /c start "" "$target" && succeed "cmd.exe /c start"
    fi ;;
  windows)
    command -v explorer.exe >/dev/null 2>&1 && launch_ignoring_status explorer.exe "$target" && succeed "explorer.exe"
    command -v cmd.exe >/dev/null 2>&1 && launch cmd.exe //c start "" "$target" && succeed "cmd.exe /c start" ;;
  linux|unknown)
    if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
      echo "status: no-display"
      echo "hint: no graphical session here (SSH, container or CI?). The page must open on the machine whose screen is recorded; see references/launching.md." >&2
      exit 2
    fi
    for opener in xdg-open gio sensible-browser x-www-browser; do
      command -v "$opener" >/dev/null 2>&1 || continue
      if [ "$opener" = gio ]; then
        launch gio open "$page" && succeed "gio open"
      else
        launch "$opener" "$page" && succeed "$opener"
      fi
    done ;;
esac

echo "status: failed"
echo "hint: no opener worked. Open file-url in Chrome, Edge or Firefox by hand, or see references/launching.md." >&2
exit 1
