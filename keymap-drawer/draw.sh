#!/usr/bin/env bash
# Draw all layers of config/<keyboard>.keymap to keymap-drawer/<keyboard>.svg.
# Usage: keymap-drawer/draw.sh [keyboard] [option ...]
#   keyboard  default: corne
#   option    build option as it appears in the firmware artifact name,
#             e.g. alphas_QWERTY nav_vi (becomes #define MIRYOKU_ALPHAS_QWERTY).
#             Default: the options in keymap-drawer/<keyboard>.options, if present.
set -euo pipefail
cd "$(dirname "$0")/.."

kb="${1:-corne}"
[ -f "config/$kb.keymap" ] || { echo "no such keymap: config/$kb.keymap" >&2; exit 1; }
shift || true

if [ $# -eq 0 ] && [ -f "keymap-drawer/$kb.options" ]; then
  set -- $(grep -v '^#' "keymap-drawer/$kb.options")
fi

# Mirror the GitHub workflow: each non-default option becomes a MIRYOKU_ define
# ahead of the keymap.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
wrapper="$tmp/$kb.keymap"
for option in "$@"; do
  case "$option" in
    *_ | *_default) ;;
    *) echo "#define MIRYOKU_$(echo "$option" | tr 'a-z' 'A-Z')" >> "$wrapper" ;;
  esac
done
echo "#include \"$PWD/config/$kb.keymap\"" >> "$wrapper"

kd() { uvx --from keymap-drawer==0.23.0 keymap -c keymap-drawer/config.yaml "$@"; }

kd parse -z "$wrapper" | kd draw - -o "keymap-drawer/$kb.svg"
echo "keymap-drawer/$kb.svg${*:+ ($*)}"
