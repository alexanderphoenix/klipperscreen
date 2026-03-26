#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$SCRIPT_DIR/common.sh"

require_command toolbox
require_command xhost

if [[ -z "${DISPLAY:-}" ]]; then
  if [[ -n "${SSH_CONNECTION:-${SSH_CLIENT:-}}" ]]; then
    require_command systemctl
    if ! systemctl --user list-unit-files klipperscreen.service >/dev/null 2>&1; then
      cat >&2 <<'EOF'
KlipperScreen user service is not installed.
Run `make setup-host` once from the host account, then retry.
EOF
      exit 1
    fi
    if ! systemctl --user show-environment | grep -q '^DISPLAY='; then
      cat >&2 <<'EOF'
No graphical session environment is registered with the user systemd instance.
Log into GNOME on jarvis once and run `make install-autostart`, or run `~/.local/bin/start-klipperscreen-service` from the local desktop session.
EOF
      exit 1
    fi
    exec systemctl --user restart klipperscreen.service
  fi

  cat >&2 <<'EOF'
KlipperScreen needs an active X11 display.
Run `make run` from the local GNOME session, or over SSH after the user service has been installed with `make setup-host`.
EOF
  exit 1
fi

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
