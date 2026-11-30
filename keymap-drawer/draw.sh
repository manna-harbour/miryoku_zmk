#!/usr/bin/env bash
# Draw all layers of config/<keyboard>.keymap to keymap-drawer/<keyboard>.svg.
# Usage: keymap-drawer/draw.sh [keyboard]   (default: corne)
set -euo pipefail
cd "$(dirname "$0")/.."

kb="${1:-corne}"
[ -f "config/$kb.keymap" ] || { echo "no such keymap: config/$kb.keymap" >&2; exit 1; }
kd() { uvx --from keymap-drawer==0.23.0 keymap -c keymap-drawer/config.yaml "$@"; }

kd parse -z "config/$kb.keymap" | kd draw - -o "keymap-drawer/$kb.svg"
echo "keymap-drawer/$kb.svg"
