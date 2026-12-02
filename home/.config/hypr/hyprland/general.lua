------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
	output = "",
	mode = "highrr",
	position = "auto",
	scale = "auto",
})

-- Disable variable refresh rate while investigating fullscreen blackouts.
hl.config({
	cursor = {
		min_refresh_rate = 30,
	},
	misc = {
		vrr = 0,
	},
})
