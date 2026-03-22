#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$SCRIPT_DIR/common.sh"

require_command toolbox
require_command xhost

install -d "$(dirname "$HOST_LAUNCHER_PATH")"
render_template "$REPO_ROOT/scripts/.local/bin/start-klipperscreen" "$HOST_LAUNCHER_PATH"
chmod 0755 "$HOST_LAUNCHER_PATH"

printf 'Installed launcher: %s\n' "$HOST_LAUNCHER_PATH"
