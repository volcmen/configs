-- https://wiki.hypr.land/configuring/core/monitors/

-- Matched by description so it survives port/cable changes.
hl.monitor({
	output = "desc:Dell Inc. Dell AW3418DW",
	mode = "3440x1440@120",
	position = "0x0",
	scale = 1,
})

-- Use the highest refresh rate on other displays.
hl.monitor({ output = "", mode = "highrr", position = "auto", scale = "auto" })

-- VRR is off (the default) since it caused fullscreen blackouts on the AW3418DW.
-- For a fullscreen game/video retry, use the panel's 30 Hz VRR floor.
-- hl.config({ misc = { vrr = 3 }, cursor = { min_refresh_rate = 30 } })
