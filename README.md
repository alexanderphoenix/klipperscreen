# KlipperScreen on Fedora Silverblue with Toolbox

This repo installs and runs KlipperScreen inside a Fedora Toolbox container named `klipperscreen`, while keeping the GNOME launcher and autostart entry on the Silverblue host.

## What it does

- Creates or reuses a toolbox named `klipperscreen`
- Installs the required Fedora packages inside the toolbox, including `mpv-libs`
- Clones `KlipperScreen` into `~/git/KlipperScreen`
- Creates `~/git/KlipperScreen/.venv` and installs `scripts/KlipperScreen-requirements.txt`
- Writes `~/KlipperScreen/klipperscreen.conf` from environment variables
- Installs `~/.local/bin/start-klipperscreen` on the host
- Installs `~/.config/autostart/klipperscreen.desktop` on the host
- Launches KlipperScreen with `GDK_BACKEND=x11`

## Files

- `.env.example`: deployment variables to copy into `.env`
- `Makefile`: entry points for setup and runtime
- `scripts/setup-host.sh`: installs the host launcher
- `scripts/setup-toolbox.sh`: provisions the toolbox and Python environment
- `scripts/write-config.sh`: writes `KlipperScreen.conf`
- `scripts/install-autostart.sh`: installs the GNOME autostart entry
- `scripts/run.sh`: runs the same launch sequence manually

## New machine deployment

1. Clone this repo on the Silverblue host.
2. Copy the environment file.

```bash
cp .env.example .env
```

3. Edit `.env` and set at least:

```bash
MOONRAKER_HOST=your.moonraker.host
MOONRAKER_PORT=30125
```

4. Install the host launcher.

```bash
make setup-host
```

5. Create the toolbox, install packages in it, clone KlipperScreen, and build the venv.

```bash
make setup-toolbox
```

6. Write the KlipperScreen config from `.env`.

```bash
make write-config
```

7. Install the GNOME autostart entry.

```bash
make install-autostart
```

8. Test the launch manually before logging out.

```bash
make run
```

9. Log out and back into GNOME, or reboot, to verify autostart.

## Variables

These can be overridden in `.env`:

```bash
TOOLBOX_NAME=klipperscreen
KLIPPERSCREEN_REPO_URL=https://github.com/KlipperScreen/KlipperScreen.git
KLIPPERSCREEN_APP_DIR=$HOME/git/KlipperScreen
KLIPPERSCREEN_CONFIG_DIR=$HOME/KlipperScreen
PRINTER_NAME=ai3m
MOONRAKER_HOST=10.0.0.8
MOONRAKER_PORT=30125
SHOW_CURSOR=True
USE_DPMS=False
SCREEN_BLANKING=off
```

## Manual diagnostics

Check Moonraker:

```bash
curl "http://${MOONRAKER_HOST}:${MOONRAKER_PORT}/server/info"
curl "http://${MOONRAKER_HOST}:${MOONRAKER_PORT}/printer/info"
```

Run KlipperScreen directly from the repo scripts:

```bash
make run
```

Run the installed host launcher directly:

```bash
~/.local/bin/start-klipperscreen
```

Test the webcam stream:

```bash
toolbox run -c klipperscreen mpv http://10.0.0.8:30081/stream
```

## Notes

- `make setup-host` expects `toolbox` and `xhost` to already exist on the Silverblue host.
- `make setup-toolbox` uses `sudo dnf install` inside the toolbox.
- `make write-config` overwrites the generated config file with the current `.env` values.
- `GDK_BACKEND=x11` is intentional because the KlipperScreen camera panel needs X11/XWayland.
