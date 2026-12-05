# WIRES-X Linux Kit (AppImage edition)

[日本語](README.md)

A kit to run YAESU's WIRES-X (a Windows program) on the Linux desktop you already use.
Unlike the "Raspberry Pi kit", which builds a Raspberry Pi from scratch, it installs **without affecting your current setup**.

- This kit is unofficial and not affiliated with YAESU MUSEN CO., LTD. **Use it at your own risk (no warranty)**
- WIRES-X itself is not included. Download it from YAESU's official website (both the Japanese and the international versions work)

## What it does and does not do

- Installs Wine (with the WIRES-X fixes) and box64 (ARM PCs only) **into your home folder only**
  - Location: `~/.local/share/wiresx`
  - System files, and any Wine / box64 already installed, are neither used nor touched
  - `WINEPREFIX`, `BOX64_…` and similar variables in your shell settings do not affect WIRES-X
- The WIRES-X folder is `~/.wine-wiresx` (the same as the Raspberry Pi kit)
- Adds a "WIRES-X" submenu that holds the kit's own items. Other applications' menu items and settings are not touched
- The AppImage is an installer. After installing, the AppImage can be deleted

## Requirements

| Item | Details |
|---|---|
| PC | x86_64 (most PCs) / aarch64 (64-bit ARM such as Raspberry Pi 4 / 5) |
| Distribution | Debian 12 or later, Ubuntu 23.04 or later, Fedora, openSUSE, Arch ... (roughly glibc 2.36 or later) |
| Desktop | X11, or Wayland with XWayland (GNOME, KDE, Xfce, Cinnamon, MATE, LXQt, Raspberry Pi OS ...). To type Japanese in WIRES-X, X11 is recommended (on Wayland, Japanese input may not reach WIRES-X; Raspberry Pi OS can be switched to X11 during installation) |
| Needed | python3 (most desktops have it), GTK3 (used by the bundled dialog tool yad; zenity also works) |
| ARM | A 4K page kernel (the Raspberry Pi 5's default kernel uses 16K pages; it is switched during installation, and the rest continues automatically when you log in after the restart) |
| Radio | HRI-200, or a USB serial cable for PDN (Prolific SCU-20 / SCU-56 ...) |

It cannot be installed on a PC with the Raspberry Pi kit (`/opt/wiresx-lab`).

## Installing

1. Download the AppImage for your PC from [Releases](https://github.com/compact-git/wiresx-pi-setup/releases)
   - Most PCs: `WIRES-X-Setup_v<version>-x86_64.AppImage`
   - Raspberry Pi and other ARM: `WIRES-X-Setup_v<version>-aarch64.AppImage`
2. Make it executable (file properties → "executable", or in a terminal):
   ```
   chmod +x WIRES-X-Setup_v*.AppImage
   ```
3. Double-click it and follow the steps
   - A list of "settings that need the administrator password" appears (see below)
   - At the end you are asked whether to install WIRES-X now. A WIRES-X zip from the official website in your Downloads folder is found automatically
4. After installing, the AppImage can be deleted

To answer the questions in a terminal: `./WIRES-X-Setup_v*.AppImage --cli`.
If the AppImage does not open (no FUSE): `./WIRES-X-Setup_v*.AppImage --appimage-extract-and-run`.

### Settings that need the administrator password

Each is done only once. "Run" asks for the password (pkexec). "I'll do it myself" shows the commands instead (also saved to `~/wiresx-lab/root-commands.sh`).

| Setting | Details |
|---|---|
| Serial port group | Adds you to the `dialout` group (`uucp` on Arch). Takes effect after logging in again |
| udev rule | Creates `/etc/udev/rules.d/70-wiresx-kit.rules`: keeps ModemManager away from the radio cable and the HRI-200, and lets you read the HRI-200's HID |
| Language | Adds the language WIRES-X needs if missing (`ja_JP.UTF-8` for the Japanese version, `en_US.UTF-8` for the international version) |
| Kernel (Raspberry Pi 5 only) | Adds the 4K page kernel to `config.txt`. Takes effect after a restart |
| Desktop (Raspberry Pi OS only) | On a Wayland desktop, switches it to X11 (`raspi-config nonint do_wayland W1`). Takes effect after a restart; at login the keyboard layout of the input method (fcitx5) is set to the system setting |

To do it later: "WIRES-X Environment Check" → 6 in the menu, or `wx-root-tasks` in a terminal.

## Menu ("WIRES-X" submenu)

| Item | Details |
|---|---|
| WIRES-X | Starts WIRES-X |
| Install WIRES-X | Installs the WIRES-X installer (zip / exe) you downloaded |
| WIRES-X Settings | Start at login, watchdog (restart when it crashes or freezes), no sleep while running, device (HRI-200 / PDN), language |
| WIRES-X Environment Check | Checks the setup. Also analyzes logs, tests connections, creates reports and checks the network |
| Wine Settings (for WIRES-X) | Wine settings of the WIRES-X folder only |
| Uninstall WIRES-X Linux Kit | Removes the kit (the WIRES-X folder and settings are kept) |

GNOME does not use menu categories, so the items appear directly in the application list.

In a terminal (with `~/.local/bin` in PATH): `wiresx` / `wx-check` / `wx-settings` / `wx-install-wiresx` / `wx-autostart` / `wx-prefix` / `wx-wine` / `wx-uninstall`

## Notes

- The first start of WIRES-X shows the ID activation screen
- The device is switched automatically at every start (COM3 = PDN, COM4 = HRI-200)
  - Cables are found by their `/dev/serial/by-id/` names, so the USB plug-in order does not matter
  - The environment check may say e.g. "COM1 is the same device as COM4". That number is added by Wine; use COM3 / COM4 in WIRES-X
- If an input method (fcitx / IBus) is running, it works in WIRES-X; when started from a terminal, the kit sets it up automatically
- When WIRES-X does not fit on the screen, it is maximized automatically
- YmLAN.exe, which comes with WIRES-X, is a resident watchdog that always runs whatever the auto-start setting is, and it is what switches auto start on and off (WIRES-X itself has no such setting). The kit does not run YmLAN.exe; its own watchdog and "WIRES-X Settings" take its place. "WIRES-X Auto Start" chosen in the installer is read once at the end of the installation and used as the start-at-login default; change it later in "WIRES-X Settings"
- If a Raspberry Pi's Wi-Fi sometimes fails to connect at start-up (the Wi-Fi chip's authentication timing out), the environment check counts it and shows a fix
- Logs are in `~/wiresx-lab/logs`. When asking for help, use "WIRES-X Environment Check" → 4 (report)

## Updating and uninstalling

- Update: run a newer AppImage. WIRES-X and its settings stay. "WIRES-X Environment Check" tells you when a newer version exists
- Uninstall: "Uninstall WIRES-X Linux Kit" in the menu (or `wx-uninstall`)
  - `~/.wine-wiresx` (WIRES-X, its settings and ID activation), `~/wiresx-lab` (logs) and `~/.config/wiresx-lab` (settings) are kept; delete them yourself if no longer needed
  - The commands to undo the administrator settings are shown

## Building it yourself

```
docker run --rm -v "$PWD:/src" -w /src debian:bookworm sh appimage/build-tools.sh out/tools-$(uname -m)
appimage/build.sh x86_64 out/tools-x86_64      # aarch64 needs the tools built on an aarch64 machine
```

GitHub Actions (`.github/workflows/appimage.yml`) builds both x86_64 and aarch64. A tag `appimage-v<version>` creates a release.

## License

- The kit: MIT (`Copyright (c) compact`, [`LICENSE`](../LICENSE) at the repository root)
- Bundled third-party software: [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) (Wine and the fixes: GNU LGPL 2.1 or later, yad: GPL-3.0, box64: MIT, Noto Sans JP: SIL OFL 1.1)
- WIRES-X is a trademark or registered trademark of YAESU MUSEN CO., LTD., Windows of Microsoft Corporation, Raspberry Pi of Raspberry Pi Ltd
