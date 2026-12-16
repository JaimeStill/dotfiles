-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("hypr.workspace-restore")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })
--
-- hypr/envs.lua holds per-machine environment variables and isn't tracked in
-- dotfiles, same as hypr/monitors.lua. pcall so a machine without one yet
-- doesn't fail the whole config.
pcall(require, "hypr.envs")

-- Proton Pass cuts off its right edge in a narrow tile, so float it at a size
-- that fits the full three-pane layout, scaled down on smaller screens.
o.window("^proton-pass$", {
  float = true,
  center = true,
  size = { "min(1600,monitor_w*0.9)", "min(1150,monitor_h*0.85)" },
})
