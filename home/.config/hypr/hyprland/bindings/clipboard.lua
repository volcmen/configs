local shared = require("hyprland.shared")

local mod = shared.modifiers.main

-- Explicit down/up instead of hl.dsp.send_shortcut, which can leave the synthetic key stuck/repeating.
-- https://github.com/hyprwm/Hyprland/discussions/14099
local function send_shortcut_once(mods, key)
	return function()
		local w = hl.get_active_window()
		if not w then
			return
		end

		-- Resolve the release target before focus can change or the window can close.
		local release = hl.dsp.send_key_state({ mods = mods, key = key, state = "up", window = w })
		hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down", window = w }))
		hl.timer(function()
			hl.dispatch(release)
		end, { timeout = 50, type = "oneshot" })
	end
end

hl.bind(mod .. " + C", send_shortcut_once("CTRL", "Insert"), { description = "Universal copy" })
hl.bind(mod .. " + V", send_shortcut_once("SHIFT", "Insert"), { description = "Universal paste" })
hl.bind(mod .. " + X", send_shortcut_once("CTRL", "code:53"), { description = "Universal cut" })
hl.bind(
	mod .. " + CTRL + V",
	hl.dsp.exec_cmd(shared.uwsm.shell(shared.commands.clipboard)),
	{ description = "Clipboard history" }
)
