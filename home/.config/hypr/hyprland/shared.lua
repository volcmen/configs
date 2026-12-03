-- Programs, commands and helpers shared by the other modules.
local shared = {}

shared.modifiers = {
	main = "SUPER",
	hyper = "SUPER + CTRL + ALT + SHIFT",
}

shared.apps = {
	terminal = "kitty",
	file_manager = "kitty -- yazi",
	launcher = "fuzzel", -- launch-prefix (uwsm-app --) is set in ~/.config/fuzzel/fuzzel.ini
	browser = "zen-browser",
}

-- Short-lived commands run directly; only real apps go through uwsm (see shared.uwsm).
shared.commands = {
	language_next = "hyprctl --quiet switchxkblayout all next",

	media = {
		volume_up = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
		volume_down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
		toggle_mute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
		toggle_mic_mute = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
		next = "playerctl next",
		play_pause = "playerctl play-pause",
		previous = "playerctl previous",
	},

	clipboard = table.concat({
		"sel=$(cliphist list | fuzzel --dmenu --with-nth 2 --prompt '󰅌  ' --placeholder 'Search clipboard…')",
		'[ -n "$sel" ]',
		[[printf '%s\n' "$sel" | cliphist decode | wl-copy]],
	}, " && "),

	screenshot = table.concat({
		'dir="${XDG_SCREENSHOTS_DIR:-$HOME/Pictures/Screenshots}"',
		'mkdir -p "$dir" || exit 1',
		'geometry="$(slurp)" && [ -n "$geometry" ] || exit 0',
		'file="$dir/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"',
		'grim -g "$geometry" "$file" && wl-copy --type image/png < "$file"',
	}, "; "),

	voice_toggle = 'uv run --directory "$HOME/Development/tools/record-whisper" --frozen main.py toggle',
}

-- Launch apps in their own systemd scope so they don't live inside the compositor's unit.
-- https://wiki.hypr.land/useful-utilities/uwsm/
shared.uwsm = {}

function shared.uwsm.app(command)
	return "uwsm-app -- " .. command
end

function shared.uwsm.shell(command)
	return shared.uwsm.app("sh -c '" .. command:gsub("'", "'\\''") .. "'")
end

return shared
