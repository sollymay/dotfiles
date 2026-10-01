-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Migrated from the pre-quattro bindings.conf. Each overridden key is
-- unbound from its Omarchy default first, then bound to the old behavior.

-- === Application overrides ===

-- SUPER+P was: Pseudo window
hl.unbind("SUPER + P")
o.bind("SUPER + P", "Omashot Screenshot", "omarchy-shell b.omashot show")

-- SUPER+SHIFT+M was: Music (spotify)
hl.unbind("SUPER + SHIFT + M")
o.bind("SUPER + SHIFT + M", "Proton Mail", "omarchy-launch-or-focus proton-mail")

-- SUPER+SHIFT+D was: Docker
hl.unbind("SUPER + SHIFT + D")
o.bind("SUPER + SHIFT + D", "Proton Drive", { webapp = "https://drive.proton.me" })

-- SUPER+SHIFT+P was: Google Photos
hl.unbind("SUPER + SHIFT + P")
o.bind("SUPER + SHIFT + P", "Proton Pass", "omarchy-launch-or-focus protonpass")

-- SUPER+SHIFT+A was: ChatGPT
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Lumo AI", { webapp = "https://lumo.proton.me" })

-- SUPER+SHIFT+C was: Calendar
hl.unbind("SUPER + SHIFT + C")
o.bind("SUPER + SHIFT + C", "Beeper", "omarchy-launch-or-focus beeper")

-- SUPER+SHIFT+S was: Google Maps
hl.unbind("SUPER + SHIFT + S")
o.bind("SUPER + SHIFT + S", "Music TUI", { tui = "cliamp", focus = true })

-- === Fullscreen swap ===
-- SUPER+F was: Full screen (fullscreen mode) — now full width (maximized)
hl.unbind("SUPER + F")
o.bind("SUPER + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- SUPER+ALT+F was: Full width (maximized) — now full screen (fullscreen mode)
hl.unbind("SUPER + ALT + F")
o.bind("SUPER + ALT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- === Window tiling overrides ===

-- SUPER+J was: Toggle window split — now cycle windows clockwise
hl.unbind("SUPER + J")
o.bind("SUPER + J", "Cycle windows clockwise", hl.dsp.window.cycle_next())

-- SUPER+K was: Keybindings menu — now cycle windows counter-clockwise
hl.unbind("SUPER + K")
o.bind("SUPER + K", "Cycle windows counter-clockwise", hl.dsp.window.cycle_next({ next = false }))

-- SUPER+SHIFT+J/K: move the active window one step clockwise / counter-clockwise
-- through the layout order, matching the SUPER+J / SUPER+K cycle direction.
o.bind("SUPER + SHIFT + J", "Move window clockwise", hl.dsp.window.swap({ next = true }))
o.bind("SUPER + SHIFT + K", "Move window counter-clockwise", hl.dsp.window.swap({ prev = true }))

-- SUPER+L was: Toggle workspace layout
hl.unbind("SUPER + L")
o.bind("SUPER + L", "Resize window right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }))

o.bind("SUPER + H", "Resize window left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }))
o.bind("SUPER + SHIFT + H", "Resize window up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }))
o.bind("SUPER + SHIFT + L", "Resize window down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }))

-- SUPER+SLASH was: Monitor scaling up
hl.unbind("SUPER + SLASH")
o.bind("SUPER + code:61", "Toggle window split", hl.dsp.layout("togglesplit"))

-- SUPER+ALT+K was: Tmux keybindings
hl.unbind("SUPER + ALT + K")
o.bind("SUPER + ALT + K", "Show key bindings", "omarchy-menu-keybindings")

-- === Media / mouse overrides ===

o.bind("mouse:274", "Play/Pause", "omarchy-shell media playPause")
o.bind("mouse:276", "Next track", "omarchy-shell media next")
o.bind("mouse:275", "Previous track", "omarchy-shell media previous")

o.bind("SHIFT + mouse:276", "Volume up", "omarchy-audio-output-volume raise", { locked = true, release = true })
o.bind("SHIFT + mouse:275", "Volume down", "omarchy-audio-output-volume lower", { locked = true, release = true })
o.bind("SUPER + SHIFT + T", "Toggle Todoist", "omarchy-shell shell toggle io.github.aryan-techie.todoist")

-- === Proton VPN ===
o.bind("SUPER + SHIFT + V", "Proton VPN", "omarchy-shell io.github.grichard99.omaproton-vpn toggle")
