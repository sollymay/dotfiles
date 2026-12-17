-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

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

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Always open Beeper on workspace 3.
o.window("Beeper", { workspace = "3" })

-- The agent drawer is a floating terminal by design: it sits centered under the
-- bar, and when hidden it rests above the top edge of the screen.
--
-- float is what keeps the drawer working. Hyprland tiles a window as soon as it
-- lands on a workspace, and a tiled window has no size or position of its own,
-- so the drawer's own sizing would be overwritten the moment it arrived. Setting
-- float here fixes that at map time, before the first frame, instead of trying
-- to undo it afterwards.
--
-- workspace sends the window to the special workspace when it is launched, and
-- only then. That is what keeps a fresh drawer from being drawn in the middle of
-- the monitor: it appears on a workspace nobody is looking at, and the script
-- then slides it down onto the active workspace. Without this the window lands
-- centered and visible, and the slide would start by hiding it.
--
-- size is a starting guess for this monitor. The script applies the real size
-- (settings or the 44%/50% default) before the drawer is on screen, so the
-- guess is never seen. A different monitor just gets a slightly wrong first
-- resize.
--
-- There is deliberately no animation here. Hyprland animates on map and unmap,
-- and the drawer is never unmapped -- hiding slides it up above the top edge,
-- keeping the agent session alive -- so a window rule animation would have
-- nothing to attach to. The slide is driven by the script instead; see
-- agent-drawer-slide.
--
-- special:agent-drawer is only where the window first maps, so a cold launch
-- never puts a terminal in the middle of the screen. The script moves it to the
-- current workspace on the first show and leaves it there; Hyprland clamps a
-- window into the workspace it lands in, which would put it back on screen at
-- the exact spot the slide ends at.
o.window("org.omarchy.agent-drawer", {
  float = true,
  size = { 1689, 1080 },
  workspace = "special:agent-drawer",
})

-- Visible cursor theme (Catppuccin Macchiato Pink).
-- NOTE: requires a relogin to take effect (env vars are read at compositor start).
hl.env("XCURSOR_THEME", "catppuccin-macchiato-pink-cursors")
hl.env("HYPRCURSOR_THEME", "catppuccin-macchiato-pink-cursors")

-- No window controls: Omarchy's titlebars (floating windows) are the only
-- thing drawing close/tile/maximize/minimize buttons, so leave the plugin off.
-- This must stay at the end, after require("default.hypr.toggles"), because
-- that is what reloads the titlebar options and would turn them back on.
hl.config({ plugin = { hyprbars = { enabled = false } } })
