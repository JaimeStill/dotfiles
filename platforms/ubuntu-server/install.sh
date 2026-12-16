#!/usr/bin/env bash
# User-level setup for a headless Ubuntu Server (no sudo). Run by the top-level install.sh after
# the shared links; idempotent. Root-level setup is platforms/ubuntu-server/system-setup.sh.
set -euo pipefail

platform_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$platform_dir/../.." && pwd)"
source "$repo/lib/platform.sh"
require_platform ubuntu-server

echo "==> Shell"
env_line="[ -f ~/dotfiles/platforms/ubuntu-server/env.sh ] && . ~/dotfiles/platforms/ubuntu-server/env.sh"
grep -qF "$env_line" "$HOME/.profile" 2>/dev/null || printf '\n%s\n' "$env_line" >>"$HOME/.profile"
grep -qF "$env_line" "$HOME/.bashrc" || sed -i "1i $env_line" "$HOME/.bashrc"
grep -qF 'platforms/ubuntu-server/bashrc' "$HOME/.bashrc" ||
  printf '\n[ -f ~/dotfiles/platforms/ubuntu-server/bashrc ] && source ~/dotfiles/platforms/ubuntu-server/bashrc\n' >>"$HOME/.bashrc"
source "$platform_dir/env.sh"

# Ubuntu's ~/.bashrc colors the prompt only for the terminals it lists, and kitty isn't one.
sed -i 's/xterm-color|\*-256color)/xterm-color|xterm-kitty|*-256color)/' "$HOME/.bashrc"

echo "==> mise"
command -v mise >/dev/null || curl -fsSL https://mise.run | sh

echo
echo "Ubuntu Server dotfiles deployed. Log out and back in to use them."
