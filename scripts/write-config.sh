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

EOF

append_printer_block() {
  local env_path=$1
  local printer_name=
  local moonraker_host=
  local moonraker_port=

  bash -lc '
    set -euo pipefail
    set -a
    source "$1"
    set +a

    : "${PRINTER_NAME:?Required environment variable is not set: PRINTER_NAME}"
    : "${MOONRAKER_HOST:?Required environment variable is not set: MOONRAKER_HOST}"
    : "${MOONRAKER_PORT:?Required environment variable is not set: MOONRAKER_PORT}"

    printf "%s\n" "$PRINTER_NAME"
    printf "%s\n" "$MOONRAKER_HOST"
    printf "%s\n" "$MOONRAKER_PORT"
  ' bash "$env_path" | {
    IFS= read -r printer_name
    IFS= read -r moonraker_host
    IFS= read -r moonraker_port

    cat >>"$tmp" <<EOF

[printer $printer_name]
moonraker_host = $moonraker_host
moonraker_port = $moonraker_port
EOF
  }
}

have_printer_file=false
while IFS= read -r env_path; do
  [[ -n "$env_path" ]] || continue
  have_printer_file=true
  append_printer_block "$env_path"
done < <(discover_env_files)

if [[ "$have_printer_file" == false ]]; then
  cat >>"$tmp" <<EOF

[printer $PRINTER_NAME]
moonraker_host = $MOONRAKER_HOST
moonraker_port = $MOONRAKER_PORT
EOF
fi

if [[ -f "$KLIPPERSCREEN_CONFIG_PATH" ]] && cmp -s "$tmp" "$KLIPPERSCREEN_CONFIG_PATH"; then
  rm -f "$tmp"
else
  mv "$tmp" "$KLIPPERSCREEN_CONFIG_PATH"
fi

printf 'Wrote config: %s\n' "$KLIPPERSCREEN_CONFIG_PATH"
