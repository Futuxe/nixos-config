# rj's NixOS desktop — start here

Your PC now has **two desktop sessions**:

- **Hyprland (uwsm-managed)** — the new dark Caelestia desktop (default on the login screen).
- **Plasma (Wayland)** — the familiar KDE desktop, kept as a safe fallback.

On the login screen, pick the session in the session menu, enter your password, and log in.
To switch later, log out (or reboot) and choose the other session. Nothing is lost when switching.

---

## The important shortcuts (Hyprland)

| Keys | What it does |
| --- | --- |
| **Super** (tap) or **Super + Space** | Open the app launcher |
| **Super + T** | Open terminal (Kitty) |
| **Super + W** | Open Firefox |
| **Super + C** | Open VS Code |
| **Super + E** | Open file manager (Thunar) |
| **Super + Q** | Close the focused window |
| **Super + F** | Fullscreen |
| **Super + 1 … 0** | Switch workspace 1–10 |
| **Super + Shift + 1 … 0** | Move window to workspace 1–10 |
| **Super + arrows** | Focus a window in that direction |
| **Super + Shift + arrows** | Move window in that direction |
| **Super + left mouse drag** | Move a window |
| **Super + right mouse drag** | Resize a window |
| **Super + Alt + Space** | Toggle floating |
| **Super + M** | Toggle the music workspace (Spotify) |
| **Super + D** | Toggle the communication workspace (Vesktop/Discord) |
| **Ctrl + Shift + Esc** | Toggle the system monitor workspace (btop) |
| **Super + S** | Toggle the scratch workspace |
| **Super + V** | Clipboard history |
| **Super + N** | Toggle the sidebar |
| **Super + K** | Show all shell panels |
| **Super + L** | Lock the screen |
| **Print** | Screenshot (whole screen) |
| **Super + Shift + S** | Screenshot a region |
| **Ctrl + Alt + Del** | Session menu (logout, reboot, shut down) |
| **Ctrl + Alt + V** | Volume mixer (pwvucontrol) |

On the desktop, **right-click** or click the top bar's power/status area for quick settings.
The Caelestia settings window is under the launcher's **Settings** action.

---

## Apps you asked for

- **VS Code** — launcher → `Visual Studio Code`, or `code` in a terminal.
- **Discord** — available as Discord and **Vesktop** (a Discord client that works much better on Linux/Wayland, with screen sharing). Launcher → `Vesktop`.
- **Minecraft with Dawn (was Feather)** — Search for Dawn Launcher. To install or retry, run `flatpak install --user -y https://cdn.dawn.gg/flatpak/gg.dawn.Launcher.flatpakref`.
- **Minecraft with Prism Launcher** — installed natively as well. Use Prism if you want modpacks/instances managed locally. It can use the same Microsoft account.
- **Steam, Spotify, Firefox, LibreOffice, VLC/mpv** are installed too.
- **Gaming extras**: MangoHud and GameMode are installed, and 32-bit graphics is enabled for Steam.

## Voicemeeter? Use these instead

Voicemeeter is Windows-only, so it cannot run natively here. The Linux equivalents are installed:

- **PulseMeeter** — the closest match: virtual inputs/outputs and mixing for apps, microphones and outputs. Launcher → `PulseMeeter`.
- **EasyEffects** — EQ, compression, noise suppression, effects per output/input. Launcher → `EasyEffects`.
- **qpwgraph** — visual patchbay for routing any PipeWire audio stream to any device. Launcher → `qpwgraph`.
- **pwvucontrol** — simple volume/mixer/device controls (also `Ctrl + Alt + V`).

Typical setup: open PulseMeeter, add virtual inputs, assign apps to them, and route them to your headphones/speakers. Use qpwgraph if you want to wire a specific app to a specific output. Your normal mic/headphones work out of the box too.

---

## Everyday maintenance (in a terminal)

The `rebuild`, `update` and `nixconfig` shortcuts are available in any new terminal:

```bash
rebuild     # apply the current /etc/nixos configuration
update      # update packages and apply
nixconfig   # edit configuration.nix with sudo
```

The configuration lives in `/etc/nixos` and belongs to you. It is a clean setup for this PC — no borrowed accounts, no secrets, no personal data from anyone else's repo.

- Configuration: `/etc/nixos/configuration.nix` (system), `/etc/nixos/home.nix` (desktop/apps), `/etc/nixos/caelestia/` (Hyprland/Caelestia theme files).
- If a rebuild ever makes a login session unhappy, choose **Plasma (Wayland)** at the login screen and fix it from there. The previous working system generation is also in the boot menu under **NixOS generations**.

## Wallpaper and colours

The wallpaper is `~/Pictures/Wallpapers/caelestia.webp` (replace or add more images there).
Inside Hyprland you can launch the **Wallpaper** or **Scheme** actions from the launcher (`Super` → type `wallpaper` or `scheme`) to switch wallpaper and recolour the whole desktop automatically.
