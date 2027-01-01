# rj's NixOS configuration

NixOS desktop configuration currently in use on `nixos` (Hyprland + Caelestia shell,
KDE Plasma 6 kept as a fallback session), including system config, desktop apps,
wallpapers, SDDM theme and the Neovim (LazyVim) configuration.

## Layout

| Path | What it is |
| --- | --- |
| `flake.nix`, `flake.lock` | Flake entry point (`nixosConfigurations.nixos`) |
| `configuration.nix` | System config: boot, networking, desktop, packages |
| `hardware-configuration.nix` | Hardware-specific settings for this machine |
| `home.nix` | Home Manager config (Caelestia shell, Hyprland, kitty, starship, btop, fastfetch, …) |
| `helium.nix` | Package definition for the Helium browser |
| `caelestia/` | Caelestia/Hyprland Lua config, btop, fastfetch, starship |
| `rj-login/` | SDDM login theme |
| `wallpapers/` | Desktop wallpapers |
| `nvim/` | Neovim config (LazyVim), symlink/copy to `~/.config/nvim` |
| `kitty.conf` | Kitty terminal config (linked by Home Manager) |
| `keys.txt` | Hyprland keybind cheat sheet |
| `start.html` | Start page |

## Apply

```bash
sudo nixos-rebuild switch --flake /etc/nixos#nixos
```

## Neovim

```bash
ln -s "$PWD/nvim" ~/.config/nvim   # or copy it
```

`hardware-configuration.nix` is machine specific; regenerate it on a new machine
with `nixos-generate-config`.
