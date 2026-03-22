#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$SCRIPT_DIR/common.sh"

require_command toolbox
require_command xhost

app_dir_q=$(printf '%q' "$KLIPPERSCREEN_APP_DIR")
venv_dir_q=$(printf '%q' "$KLIPPERSCREEN_VENV_DIR")
config_path_q=$(printf '%q' "$KLIPPERSCREEN_CONFIG_PATH")

xhost +SI:localuser:"$(id -un)" >/dev/null 2>&1 || true

exec toolbox run -c "$TOOLBOX_NAME" bash -lc "
  set -euo pipefail
  cd $app_dir_q
  source $venv_dir_q/bin/activate
  export GDK_BACKEND=x11
  exec python3 screen.py -c $config_path_q
"
