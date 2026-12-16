#!/usr/bin/env bash
# System-level (root) setup for a headless Ubuntu Server. Idempotent; re-run any time.
#
#   sudo platforms/ubuntu-server/system-setup.sh [step...]
#
# With no steps, runs every step in order: timezone apt tailscale
set -euo pipefail

platform_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$platform_dir/../.." && pwd)"
source "$repo/lib/platform.sh"
require_platform ubuntu-server

steps=("$@")
[[ ${#steps[@]} -eq 0 ]] && steps=(timezone apt tailscale)

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo." >&2
  exit 1
fi

step() { printf '\n==> %s\n' "$*"; }

do_timezone() {
  step "Time zone"
  timedatectl set-timezone America/New_York
}

do_apt() {
  step "Updates and base packages"
  apt-get update
  apt-get full-upgrade -y
  # kitty-terminfo: SSH sessions from kitty arrive as TERM=xterm-kitty, which Ubuntu doesn't know.
  apt-get install -y curl git jq kitty-terminfo rsync smartmontools
}

do_tailscale() {
  step "Tailscale"
  if ! command -v tailscale >/dev/null; then
    local codename base=https://pkgs.tailscale.com/stable/ubuntu
    codename="$(. /etc/os-release && echo "$VERSION_CODENAME")"
    curl -fsSL "$base/$codename.noarmor.gpg" -o /usr/share/keyrings/tailscale-archive-keyring.gpg
    curl -fsSL "$base/$codename.tailscale-keyring.list" -o /etc/apt/sources.list.d/tailscale.list
    apt-get update
    apt-get install -y tailscale
  fi
  if tailscale status >/dev/null 2>&1; then
    echo "Already connected to the tailnet."
  else
    echo "Not connected yet. Run: sudo tailscale up --ssh, with the tags this server needs"
  fi
}

for s in "${steps[@]}"; do
  case "$s" in
    timezone | apt | tailscale) "do_$s" ;;
    *)
      echo "Unknown step: $s" >&2
      exit 1
      ;;
  esac
done

printf '\nSystem setup complete.\n'
