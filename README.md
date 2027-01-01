# rj's NixOS configuration

NixOS desktop configuration for `nixos` (Hyprland + Caelestia shell, KDE Plasma 6
kept as a fallback session). It includes the system config, desktop apps,
wallpapers, SDDM login theme and the Neovim (LazyVim) configuration.

- **Repo:** <https://github.com/Futuxe/nixos-config>
- **Hostname:** `nixos` · **User:** `rj`
- **Cheat sheet:** [`GUIDE.md`](GUIDE.md) (keybinds, installed apps, maintenance)

## Layout

| Path | What it is |
| --- | --- |
| `flake.nix`, `flake.lock` | Flake entry point (`nixosConfigurations.nixos`) |
| `configuration.nix` | System config: boot, networking, desktop, packages |
| `hardware-configuration.nix` | Hardware-specific settings (regenerated per machine) |
| `home.nix` | Home Manager config (Caelestia shell, Hyprland, kitty, starship, btop, fastfetch, …) |
| `helium.nix` | Package definition for the Helium browser |
| `caelestia/` | Caelestia/Hyprland Lua config, btop, fastfetch, starship |
| `rj-login/` | SDDM login theme |
| `wallpapers/` | Desktop wallpapers |
| `nvim/` | Neovim config (LazyVim) |
| `kitty.conf` | Kitty terminal config (linked by Home Manager) |
| `keys.txt` | Hyprland keybind cheat sheet |
| `start.html` | Start page |
| `install.sh` | One-shot installer for a fresh NixOS install |

---

## Fresh NixOS install (fresh ISO → full system)

Boot the **NixOS minimal ISO**, log in as `root` (or open a terminal from the
graphical ISO), and connect to the network (`nmcli device wifi connect ...` or
Ethernet).

### 1. Partition and mount the target disk

> Adjust `/dev/nvme0n1` to your disk (`lsblk` to check). **This wipes the disk.**
> The layout below is UEFI + ext4 (no swap; add a swap partition/file if you want
> hibernation).

```bash
parted /dev/nvme0n1 -- mklabel gpt
parted /dev/nvme0n1 -- mkpart ESP fat32 1MiB 1GiB
parted /dev/nvme0n1 -- set 1 esp on
parted /dev/nvme0n1 -- mkpart root ext4 1GiB 100%

mkfs.fat -F 32 /dev/nvme0n1p1
mkfs.ext4 -L nixos /dev/nvme0n1p2

mount /dev/nvme0n1p2 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot
```

### 2. Grab the repo and run the installer

The repo is currently **private**. On the live ISO, either clone with `gh`, or
copy the repo folder onto a USB stick and run `install.sh` from it. Easiest is
to authenticate once:

```bash
nix-shell -p git gh --run '
  gh auth login --hostname github.com --git-protocol https --web
  git clone https://github.com/Futuxe/nixos-config.git /tmp/nixos-config
  bash /tmp/nixos-config/install.sh
'
```

Already have the repo on a USB stick? Mount it and run `sudo bash /path/to/nixos-config/install.sh` from inside a `nix-shell -p git --run '...'` shell (NixOS needs internet to fetch packages either way).

> If the repo is made public, the whole thing is simply:
> `nix-shell -p git --run 'git clone https://github.com/Futuxe/nixos-config.git /tmp/nixos-config && bash /tmp/nixos-config/install.sh'`

`install.sh` does everything in one go:

1. regenerates `hardware-configuration.nix` for the new machine
2. copies the repo to `/mnt/etc/nixos`
3. runs `nixos-install --flake /mnt/etc/nixos#nixos`
4. asks you to set the password for user `rj`
5. installs the Neovim config to `/home/rj/.config/nvim`

Then reboot:

```bash
umount -R /mnt
reboot
```

Log in as `rj` on the SDDM screen; pick **Hyprland (uwsm)** (or Plasma as fallback).

### Manual install (without `install.sh`)

```bash
nixos-generate-config --root /mnt --show-hardware-config > /tmp/nixos-config/hardware-configuration.nix
mkdir -p /mnt/etc/nixos && cp -a /tmp/nixos-config/. /mnt/etc/nixos/
nixos-install --flake /mnt/etc/nixos#nixos --no-root-passwd
nixos-enter --root /mnt -c 'passwd rj'
cp -a /tmp/nixos-config/nvim /mnt/home/rj/.config/nvim
chown -R 1000:100 /mnt/home/rj/.config/nvim
```

`hardware-configuration.nix` is machine specific. On this exact PC you can reuse
the one in the repo; on any other machine it **must** be regenerated (the
installer does this automatically), otherwise the disk UUIDs / kernel modules
will not match.

---

## Updating an existing system

On a machine already running this setup, edit the config and rebuild:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#nixos      # or just: rebuild
```

Pull the latest repo changes first (or edit in `/etc/nixos` and commit/push):

```bash
sudo git -C /etc/nixos pull --rebase
sudo nixos-rebuild switch --flake /etc/nixos#nixos
```

Update all flake inputs (nixpkgs, home-manager) and rebuild:

```bash
sudo nix flake update --flake /etc/nixos
sudo nixos-rebuild switch --flake /etc/nixos#nixos      # or just: update
```

Interactive helper aliases (defined in `home.nix`):

| Alias | What it does |
| --- | --- |
| `rebuild` | `sudo nixos-rebuild switch --flake /etc/nixos#nixos` |
| `update` | update flake inputs, then rebuild |
| `nixconfig` | edit `/etc/nixos/configuration.nix` as root |

## Neovim

The installer copies `nvim/` to `~/.config/nvim`. To do it by hand:

```bash
rm -rf ~/.config/nvim
cp -a /path/to/nixos-config/nvim ~/.config/nvim
```
