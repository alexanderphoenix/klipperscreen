#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$SCRIPT_DIR/common.sh"

install -d "$(dirname "$HOST_AUTOSTART_PATH")"
render_template "$REPO_ROOT/scripts/.config/autostart/klipperscreen.desktop" "$HOST_AUTOSTART_PATH"

printf 'Installed autostart entry: %s\n' "$HOST_AUTOSTART_PATH"
