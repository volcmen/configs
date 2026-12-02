--------------------
---- RULES ----
--------------------

hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

-- mako notifications: frosted-glass blur behind the translucent background,
-- slide in from the right edge
hl.layer_rule({
	name = "mako-notifications",
	match = { namespace = "^notifications$" },
	blur = true,
	ignore_alpha = 0.5,
	animation = "slide right",
})
