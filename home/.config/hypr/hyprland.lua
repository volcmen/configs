-- Hyprland (Lua config) — https://wiki.hypr.land/configuring/
--
-- Session runs under uwsm. Environment lives in ~/.config/uwsm/env, and autostart is
-- systemd user units, not exec-once: waybar, hypridle, hyprpaper, hyprsunset,
-- hyprpolkitagent, cliphist (`systemctl --user list-unit-files --state=enabled`);
-- mako is D-Bus activated.
-- For a one-off: hl.on("hyprland.start", function() hl.exec_cmd("uwsm-app -- foo") end)
--
-- Editor completion: .luarc.json points lua-language-server at /usr/share/hypr/stubs.

require("hyprland.monitors")
require("hyprland.input")
require("hyprland.looknfeel")
require("hyprland.rules")
require("hyprland.keybinds")
