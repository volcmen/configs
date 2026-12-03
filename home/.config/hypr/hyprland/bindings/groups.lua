local mod = require("hyprland.shared").modifiers.main

hl.bind(mod .. " + G", hl.dsp.group.toggle(), { description = "Toggle group" })
hl.bind(mod .. " + ALT + G", hl.dsp.window.move({ out_of_group = true }), { description = "Move window out of group" })

for _, d in ipairs({ { "LEFT", "left" }, { "RIGHT", "right" }, { "UP", "up" }, { "DOWN", "down" } }) do
	local key, dir = d[1], d[2]
	hl.bind(
		mod .. " + ALT + " .. key,
		hl.dsp.window.move({ into_or_create_group = dir }),
		{ description = "Join/create group " .. dir }
	)
end

hl.bind(mod .. " + ALT + TAB", hl.dsp.group.next(), { description = "Next window in group" })
hl.bind(mod .. " + ALT + SHIFT + TAB", hl.dsp.group.prev(), { description = "Previous window in group" })
hl.bind(mod .. " + CTRL + LEFT", hl.dsp.group.prev(), { description = "Previous window in group" })
hl.bind(mod .. " + CTRL + RIGHT", hl.dsp.group.next(), { description = "Next window in group" })
