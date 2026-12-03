local mod = require("hyprland.shared").modifiers.main

-- mod + [0-9]: go to workspace, + SHIFT: move window there, + CTRL: send window there and stay
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }), { description = "Workspace " .. i })
	hl.bind(
		mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i }),
		{ description = "Move window to workspace " .. i }
	)
	hl.bind(
		mod .. " + CTRL + " .. key,
		hl.dsp.window.move({ workspace = i, follow = false }),
		{ description = "Send window to workspace " .. i }
	)
end

hl.bind(mod .. " + TAB", hl.dsp.focus({ workspace = "previous" }), { description = "Previous workspace" })

-- Scratchpad
hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"), { description = "Toggle scratchpad" })
hl.bind(
	mod .. " + ALT + S",
	hl.dsp.window.move({ workspace = "special:magic" }),
	{ description = "Move window to scratchpad" }
)
