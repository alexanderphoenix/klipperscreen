#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd -- "$SCRIPT_DIR/.." && pwd)
ENV_FILE=${ENV_FILE:-"$REPO_ROOT/.env"}

if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

TOOLBOX_NAME=${TOOLBOX_NAME:-klipperscreen}
KLIPPERSCREEN_REPO_URL=${KLIPPERSCREEN_REPO_URL:-https://github.com/KlipperScreen/KlipperScreen.git}
KLIPPERSCREEN_APP_DIR=${KLIPPERSCREEN_APP_DIR:-$HOME/git/KlipperScreen}
KLIPPERSCREEN_VENV_DIR=${KLIPPERSCREEN_VENV_DIR:-$KLIPPERSCREEN_APP_DIR/.venv}
KLIPPERSCREEN_CONFIG_DIR=${KLIPPERSCREEN_CONFIG_DIR:-$HOME/KlipperScreen}
KLIPPERSCREEN_CONFIG_PATH=${KLIPPERSCREEN_CONFIG_PATH:-$KLIPPERSCREEN_CONFIG_DIR/klipperscreen.conf}
HOST_LAUNCHER_PATH=${HOST_LAUNCHER_PATH:-$HOME/.local/bin/start-klipperscreen}
HOST_AUTOSTART_PATH=${HOST_AUTOSTART_PATH:-$HOME/.config/autostart/klipperscreen.desktop}
PRINTER_NAME=${PRINTER_NAME:-ai3m}
SHOW_CURSOR=${SHOW_CURSOR:-True}
USE_DPMS=${USE_DPMS:-False}
SCREEN_BLANKING=${SCREEN_BLANKING:-off}

readonly TOOLBOX_NAME
readonly KLIPPERSCREEN_REPO_URL
readonly KLIPPERSCREEN_APP_DIR
readonly KLIPPERSCREEN_VENV_DIR
readonly KLIPPERSCREEN_CONFIG_DIR
readonly KLIPPERSCREEN_CONFIG_PATH
readonly HOST_LAUNCHER_PATH
readonly HOST_AUTOSTART_PATH
readonly PRINTER_NAME
readonly SHOW_CURSOR
readonly USE_DPMS
readonly SCREEN_BLANKING

require_command() {
  local cmd=$1
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf 'Missing required command: %s\n' "$cmd" >&2
    exit 1
  fi
}

require_env_var() {
  local name=$1
  if [[ -z "${!name:-}" ]]; then
    printf 'Required environment variable is not set: %s\n' "$name" >&2
    exit 1
  fi
}

toolbox_exists() {
  toolbox list --containers 2>/dev/null | grep -Eq "^${TOOLBOX_NAME}([[:space:]]|$)"
}

escape_sed_replacement() {
  printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'
}

render_template() {
  local template=$1
  local output=$2
  local tmp

  tmp=$(mktemp)
  sed \
    -e "s|__TOOLBOX_NAME__|$(escape_sed_replacement "$TOOLBOX_NAME")|g" \
    -e "s|__KLIPPERSCREEN_APP_DIR__|$(escape_sed_replacement "$KLIPPERSCREEN_APP_DIR")|g" \
    -e "s|__KLIPPERSCREEN_VENV_DIR__|$(escape_sed_replacement "$KLIPPERSCREEN_VENV_DIR")|g" \
    -e "s|__KLIPPERSCREEN_CONFIG_PATH__|$(escape_sed_replacement "$KLIPPERSCREEN_CONFIG_PATH")|g" \
    -e "s|__HOST_LAUNCHER_PATH__|$(escape_sed_replacement "$HOST_LAUNCHER_PATH")|g" \
    "$template" >"$tmp"

  if [[ -f "$output" ]] && cmp -s "$tmp" "$output"; then
    rm -f "$tmp"
    return
  fi

  mv "$tmp" "$output"
}
