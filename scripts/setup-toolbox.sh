#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$SCRIPT_DIR/common.sh"

require_command toolbox

packages=(
  git
  python3
  python3-pip
  python3-virtualenv
  python3-devel
  python3-gobject
  python3-cairo
  python3-netifaces
  gtk3
  gtk3-devel
  cairo-devel
  cairo-gobject-devel
  gobject-introspection-devel
  gcc
  make
  meson
  ninja-build
  pkgconf-pkg-config
  mpv
  mpv-libs
  xhost
)

if toolbox_exists; then
  printf 'Toolbox already exists: %s\n' "$TOOLBOX_NAME"
else
  toolbox create --container "$TOOLBOX_NAME"
fi

toolbox run -c "$TOOLBOX_NAME" bash -s -- \
  "$KLIPPERSCREEN_REPO_URL" \
  "$KLIPPERSCREEN_APP_DIR" \
  "$KLIPPERSCREEN_VENV_DIR" \
  "${packages[@]}" <<'EOF'
set -euo pipefail

repo_url=$1
app_dir=$2
venv_dir=$3
shift 3
packages=("$@")

sudo dnf install -y "${packages[@]}"

mkdir -p "$(dirname "$app_dir")"
if [[ ! -d "$app_dir/.git" ]]; then
  git clone "$repo_url" "$app_dir"
fi

cd "$app_dir"

if [[ ! -d "$venv_dir" ]]; then
  python3 -m venv "$venv_dir"
fi

# Re-running pip install keeps the environment converged with upstream requirements.
source "$venv_dir/bin/activate"
python3 -m pip install --upgrade pip setuptools wheel
python3 -m pip install --requirement scripts/KlipperScreen-requirements.txt
EOF

printf 'Toolbox ready: %s\n' "$TOOLBOX_NAME"
