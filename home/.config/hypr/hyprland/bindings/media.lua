local media = require("hyprland.shared").commands.media

-- locked: also work on the lock screen. Toggles must not repeat, or holding the key flickers.
local function bind(key, command, description, repeating)
	hl.bind(key, hl.dsp.exec_cmd(command), { description = description, locked = true, repeating = repeating })
end

bind("XF86AudioRaiseVolume", media.volume_up, "Raise volume", true)
bind("XF86AudioLowerVolume", media.volume_down, "Lower volume", true)
bind("XF86AudioMute", media.toggle_mute, "Toggle mute")
bind("XF86AudioMicMute", media.toggle_mic_mute, "Toggle microphone mute")

bind("XF86AudioNext", media.next, "Next track")
bind("XF86AudioPrev", media.previous, "Previous track")
bind("XF86AudioPlay", media.play_pause, "Play/pause")
bind("XF86AudioPause", media.play_pause, "Play/pause")
