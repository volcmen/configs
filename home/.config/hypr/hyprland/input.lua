-- https://wiki.hypr.land/configuring/core/config-options/#input
hl.config({
	input = {
		kb_layout = "us,ru",
		repeat_rate = 50,
		repeat_delay = 200,

		touchpad = { -- Magic Trackpad
			natural_scroll = true,
			tap_to_click = false,
			clickfinger_behavior = true,
			scroll_factor = 0.3,
		},
	},
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
