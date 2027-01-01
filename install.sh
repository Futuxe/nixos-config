#!/usr/bin/env bash
# Install this NixOS configuration onto a mounted target filesystem.
#
# Run as root from the NixOS installer (live ISO), after partitioning and
# mounting the new root at /mnt and the EFI system partition at /mnt/boot.
# It:
#   1. generates hardware-configuration.nix for the new machine
#   2. copies this repo to /mnt/etc/nixos
#   3. runs nixos-install with the flake
#   4. asks for the password of user rj
#   5. installs the Neovim config to /home/rj/.config/nvim
#
# Environment overrides: TARGET (default /mnt), HOST (default nixos),
# USER_NAME (default rj).

set -euo pipefail

TARGET="${TARGET:-/mnt}"
HOST="${HOST:-nixos}"
USER_NAME="${USER_NAME:-rj}"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(id -u)" -ne 0 ]; then
  echo "error: run this script as root (from the NixOS installer)." >&2
  exit 1
fi

if ! mountpoint -q "$TARGET"; then
  echo "error: nothing is mounted at $TARGET. Mount your new root filesystem there first." >&2
  exit 1
fi

if ! mountpoint -q "$TARGET/boot"; then
  echo "error: the EFI system partition must be mounted at $TARGET/boot." >&2
  exit 1
fi

echo "==> Generating hardware-configuration.nix for this machine"
nixos-generate-config --root "$TARGET" --show-hardware-config > "$REPO_DIR/hardware-configuration.nix"

echo "==> Copying configuration to $TARGET/etc/nixos"
mkdir -p "$TARGET/etc/nixos"
cp -a "$REPO_DIR"/. "$TARGET/etc/nixos/"

echo "==> Installing NixOS ($HOST)"
nixos-install --flake "$TARGET/etc/nixos#$HOST" --no-root-passwd

echo "==> Setting a password for user $USER_NAME"
nixos-enter --root "$TARGET" -c "passwd $USER_NAME"

echo "==> Installing Neovim config to $TARGET/home/$USER_NAME/.config/nvim"
UID_NUM="$(nixos-enter --root "$TARGET" -c "id -u $USER_NAME")"
GID_NUM="$(nixos-enter --root "$TARGET" -c "id -g $USER_NAME")"
install -d -m 700 "$TARGET/home/$USER_NAME/.config"
rm -rf "$TARGET/home/$USER_NAME/.config/nvim"
cp -a "$REPO_DIR/nvim" "$TARGET/home/$USER_NAME/.config/nvim"
chown -R "$UID_NUM:$GID_NUM" "$TARGET/home/$USER_NAME/.config/nvim"

echo
echo "==> Done. You can reboot now (umount -R $TARGET && reboot)."
echo "    Log in as $USER_NAME with the password you just set."
