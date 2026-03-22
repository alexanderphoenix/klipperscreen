#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$SCRIPT_DIR/common.sh"

require_env_var MOONRAKER_HOST
require_env_var MOONRAKER_PORT

install -d "$KLIPPERSCREEN_CONFIG_DIR"

tmp=$(mktemp)
cat >"$tmp" <<EOF
[main]
show_cursor = $SHOW_CURSOR
use_dpms = $USE_DPMS
screen_blanking = $SCREEN_BLANKING

[printer $PRINTER_NAME]
moonraker_host = $MOONRAKER_HOST
moonraker_port = $MOONRAKER_PORT
EOF

if [[ -f "$KLIPPERSCREEN_CONFIG_PATH" ]] && cmp -s "$tmp" "$KLIPPERSCREEN_CONFIG_PATH"; then
  rm -f "$tmp"
else
  mv "$tmp" "$KLIPPERSCREEN_CONFIG_PATH"
fi

printf 'Wrote config: %s\n' "$KLIPPERSCREEN_CONFIG_PATH"
