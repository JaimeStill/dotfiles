#!/usr/bin/env bash
# Omarchy-only configs. Run by the top-level install.sh after the shared links; idempotent.
set -euo pipefail

platform_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$platform_dir/../.." && pwd)"
source "$repo/lib/platform.sh"
source "$repo/lib/link.sh"
require_platform omarchy

config="$platform_dir/config"

mkdir -p "$HOME/.config"/{hypr,kitty,alacritty,ghostty,foot,omarchy/hooks/post-update.d,omarchy/backgrounds,aether} "$HOME/.local/bin" "$HOME/.local/state/dotfiles"

# The shared nvim and kitty configs load their theme from ~/.local/state/dotfiles/theme; on
# Omarchy that's the live theme, so theme switches and hot-reload keep working.
ln -sfn "$HOME/.local/state/omarchy/current/theme" "$HOME/.local/state/dotfiles/theme"

ln -sf "$config/hypr/bindings.lua" "$HOME/.config/hypr/bindings.lua"
ln -sf "$config/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
ln -sf "$config/hypr/looknfeel.lua" "$HOME/.config/hypr/looknfeel.lua"
ln -sf "$config/hypr/workspace-restore.lua" "$HOME/.config/hypr/workspace-restore.lua"

# hyprland.lua requires hypr.envs for per-machine env vars (GPU driver, cursor
# theme, etc.) — not tracked here since it doesn't travel between machines.
# Scaffold an empty one if this machine doesn't have one yet, so the require
# always resolves; never overwrite one that already exists.
if [[ ! -f "$HOME/.config/hypr/envs.lua" ]]; then
  cat >"$HOME/.config/hypr/envs.lua" <<'LUA'
-- Machine-specific Hyprland env vars. Not tracked in dotfiles.
-- hl.env("LIBVA_DRIVER_NAME", "iHD")
LUA
fi

ln -sf "$config/kitty/platform.conf" "$HOME/.config/kitty/platform.conf"
ln -sf "$config/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
ln -sf "$config/ghostty/config" "$HOME/.config/ghostty/config"
ln -sf "$config/foot/foot.ini" "$HOME/.config/foot/foot.ini"

ln -sf "$config/omarchy/shell.json" "$HOME/.config/omarchy/shell.json"
ln -sf "$config/omarchy/hooks/post-update.d/keep-agents-native.hook" \
  "$HOME/.config/omarchy/hooks/post-update.d/keep-agents-native.hook"
link_dir "$config/omarchy/backgrounds/catppuccin" "$HOME/.config/omarchy/backgrounds/catppuccin"

ln -sf "$config/aether/settings.json" "$HOME/.config/aether/settings.json"
ln -sf "$config/aether/favorites.json" "$HOME/.config/aether/favorites.json"
ln -sf "$config/aether/wallhaven.json" "$HOME/.config/aether/wallhaven.json"
link_dir "$config/aether/blueprints" "$HOME/.config/aether/blueprints"

ln -sf "$platform_dir/bin/omarchy-font-size-set" "$HOME/.local/bin/omarchy-font-size-set"
# Retired: Super + L uses the stock layout toggle again (floating included).
rm -f "$HOME/.local/bin/omarchy-workspace-layout-tiling-toggle"
# Retired: spotifast replaced the official Spotify client and its Wayland flags.
rm -f "$HOME/.config/spotify-flags.conf"

# Agent Insights replaces the stock omarchy.agents bar widget (shell.json's bar
# layout names it). Last and non-fatal: offline or with no running shell, the rest
# of this script still runs, and a re-run finishes the install. A symlinked folder
# is a local dev checkout and is left alone.
insights_dir="$HOME/.config/omarchy/plugins/jaimestill.agent-insights"
insights_url="https://github.com/JaimeStill/omarchy-agent-insights.git"
if [[ -L $insights_dir ]]; then
  echo "Agent Insights is a dev symlink ($(readlink "$insights_dir")); skipping."
elif [[ -d $insights_dir/.git ]]; then
  omarchy plugin update jaimestill.agent-insights --yes ||
    echo "WARN: Agent Insights update failed; re-run install.sh later." >&2
elif [[ -e $insights_dir ]]; then
  echo "WARN: $insights_dir exists but is not a git checkout; leaving it alone." >&2
else
  omarchy plugin add "$insights_url" --yes ||
    echo "WARN: Agent Insights not installed (offline, or no running shell?); re-run install.sh." >&2
fi

echo "Omarchy dotfiles deployed."
echo
echo "Not automated by this script:"
echo "  - hypr/monitors.lua: set up per-machine, hardware differs"
echo "  - hypr/envs.lua: scaffolded empty if missing, fill in this machine's env vars by hand"
echo "  - sudo platforms/omarchy/system-setup.sh: udev rules (Keychron Launcher access)"
echo "  - platforms/omarchy/packages/install-packages.sh: installs the curated pacman/AUR package set"
echo "  - mise install, then packages/install-go-tools.sh: tool versions + go install targets"
