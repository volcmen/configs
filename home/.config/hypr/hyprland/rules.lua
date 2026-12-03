-- https://wiki.hypr.land/configuring/core/rules/window-rules/
-- https://wiki.hypr.land/configuring/core/rules/layer-rules/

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

-- Inhibit idle only while a window is in true fullscreen (state 2).
hl.window_rule({
	name = "idle-inhibit-fullscreen",
	match = { fullscreen_state_internal = 2 },
	idle_inhibit = "fullscreen",
})

-- Browser picture-in-picture: floating, on every workspace, bottom-right.
hl.window_rule({
	name = "picture-in-picture",
	match = { title = "(?i)^picture[- ]in[- ]picture$" },
	float = true,
	pin = true,
	keep_aspect_ratio = true,
	move = { "monitor_w - window_w - 20", "monitor_h - window_h - 20" },
})

-- mako: frosted glass behind the translucent background, slide in from the right
hl.layer_rule({
	name = "mako-notifications",
	match = { namespace = "^notifications$" },
	blur = true,
	ignore_alpha = 0.5,
	animation = "slide right",
})

-- fuzzel: blur behind its translucent background, pop in from the centre
hl.layer_rule({
	name = "fuzzel-launcher",
	match = { namespace = "^launcher$" },
	blur = true,
	ignore_alpha = 0.5,
	animation = "popin 90%",
})
