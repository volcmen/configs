local mod = require("hyprland.shared").modifiers.main

hl.bind(mod .. " + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mod .. " + ALT + L", hl.dsp.exec_cmd("loginctl lock-session"), { description = "Lock session" })

hl.bind(mod .. " + O", hl.dsp.layout("togglesplit"), { description = "Toggle split direction" }) -- dwindle
hl.bind(mod .. " + P", hl.dsp.window.pseudo(), { description = "Toggle pseudotile" })
hl.bind(mod .. " + ALT + P", hl.dsp.window.pin(), { description = "Pin floating window to all workspaces" })
hl.bind(mod .. " + T", hl.dsp.window.float(), { description = "Toggle floating" })
hl.bind(mod .. " + F", hl.dsp.window.fullscreen(), { description = "Fullscreen" })
hl.bind(mod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Maximize" })

-- Focus: mod + arrows/hjkl, swap: + SHIFT
local directions = {
	{ arrow = "LEFT", vim = "H", dir = "left" },
	{ arrow = "RIGHT", vim = "L", dir = "right" },
	{ arrow = "UP", vim = "K", dir = "up" },
	{ arrow = "DOWN", vim = "J", dir = "down" },
}

for _, d in ipairs(directions) do
	for _, key in ipairs({ d.arrow, d.vim }) do
		hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = d.dir }), { description = "Focus " .. d.dir })
		hl.bind(
			mod .. " + SHIFT + " .. key,
			hl.dsp.window.swap({ direction = d.dir }),
			{ description = "Swap window " .. d.dir }
		)
	end
end

-- Resize (hold to repeat): mod + CTRL + hjkl, or mod + -/= (width) and + SHIFT (height)
local step = 100
local resizes = {
	{ keys = { "CTRL + H", "minus" }, x = -step, y = 0, description = "Shrink width" },
	{ keys = { "CTRL + L", "equal" }, x = step, y = 0, description = "Grow width" },
	{ keys = { "CTRL + K", "SHIFT + minus" }, x = 0, y = -step, description = "Shrink height" },
	{ keys = { "CTRL + J", "SHIFT + equal" }, x = 0, y = step, description = "Grow height" },
}

for _, r in ipairs(resizes) do
	for _, key in ipairs(r.keys) do
		hl.bind(
			mod .. " + " .. key,
			hl.dsp.window.resize({ x = r.x, y = r.y, relative = true }),
			{ description = r.description, repeating = true }
		)
	end
end
