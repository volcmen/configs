local shared = require("hyprland.shared")

local apps, cmd, uwsm = shared.apps, shared.commands, shared.uwsm
local mod, hyper = shared.modifiers.main, shared.modifiers.hyper

hl.bind(mod .. " + Space", hl.dsp.exec_cmd(uwsm.app(apps.launcher)), { description = "App launcher" })
hl.bind(hyper .. " + T", hl.dsp.exec_cmd(uwsm.app(apps.terminal)), { description = "Terminal" })
hl.bind(hyper .. " + F", hl.dsp.exec_cmd(uwsm.app(apps.file_manager)), { description = "File manager" })
hl.bind(hyper .. " + B", hl.dsp.exec_cmd(uwsm.app(apps.browser)), { description = "Browser" })

hl.bind(
	hyper .. " + Space",
	hl.dsp.exec_cmd(cmd.language_next),
	{ description = "Next keyboard layout", locked = true }
)

hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(uwsm.shell(cmd.screenshot)), { description = "Screenshot region" })
hl.bind(
	mod .. " + ALT + D",
	hl.dsp.exec_cmd(uwsm.app(cmd.voice_toggle)),
	{ description = "Toggle voice transcription" }
)
