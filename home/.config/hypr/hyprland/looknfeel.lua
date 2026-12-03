-- https://wiki.hypr.land/configuring/core/config-options/
-- Only non-default values live here; `hyprctl descriptions` lists defaults.

-- Tokyo Night, matching waybar / fuzzel / mako
local c = {
	bg = "rgb(1a1b26)",
	blue = "rgba(7aa2f7ee)",
	magenta = "rgba(bb9af7ee)",
	yellow = "rgba(e0af68ee)",
	muted = "rgba(414868aa)",
}

hl.config({
	general = {
		gaps_out = 10,
		border_size = 2,
		col = {
			active_border = { colors = { c.blue, c.magenta }, angle = 45 },
			inactive_border = c.muted,
		},
		snap = { enabled = true }, -- floating windows snap to edges and each other
	},

	decoration = {
		rounding = 10,
		blur = { size = 3 },
	},

	group = {
		col = {
			border_active = c.yellow,
			border_inactive = c.muted,
		},
		groupbar = {
			col = {
				active = c.blue,
				inactive = c.muted,
			},
		},
	},

	dwindle = {
		preserve_split = true,
	},

	master = { new_status = "master" },

	misc = {
		-- hyprpaper draws the wallpaper; show a plain theme colour until it does
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		background_color = c.bg,
	},

	ecosystem = {
		no_donation_nag = true,
	},
})

-- https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
-- Softer than the stock spring (stiffness 238.1191, damping 24.21279333)
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, damping = 15.8273644 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })
