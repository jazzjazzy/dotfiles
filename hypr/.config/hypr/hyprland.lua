-- Jason's Hyprland config, converted from hyprland.conf (18 May 2026) to Lua
-- for Hyprland 0.57, which no longer reads .conf files. Converted 01/12/2026.
-- The old hyprland.conf is kept beside this file for reference.

local home = os.getenv("HOME")

---------------------------
---- PYWAL COLOURS ----
---------------------------
-- The .conf used `source = ~/.cache/wal/colors-hyprland.conf`. Lua can't source
-- that, so read the $name = value lines from it here. Falls back to the old
-- defaults if the file is missing.
local wal = {}
do
    local f = io.open(home .. "/.cache/wal/colors-hyprland.conf", "r")
    if f then
        for line in f:lines() do
            local k, v = line:match("^%$(%w+)%s*=%s*(.-)%s*$")
            if k then wal[k] = v end
        end
        f:close()
    end
end
local color1     = wal.color1     or "rgba(33ccffee)"
local color15    = wal.color15    or "rgba(00ff99ee)"
local background = wal.background or "rgba(595959aa)"

------------------
---- MONITORS ----
------------------
hl.monitor({ output = "eDP-1",   mode = "1920x1080@60", position = "0x360",  scale = 1 })
hl.monitor({ output = "DVI-I-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "DVI-I-2", mode = "1920x1080@60", position = "3840x0", scale = 1 })

-- Workspaces 1-6 on the laptop screen, 7-12 and 13-18 on the dock monitors
for i = 1, 18 do
    local mon = (i <= 6) and "eDP-1" or (i <= 12 and "DVI-I-1" or "DVI-I-2")
    hl.workspace_rule({ workspace = tostring(i), monitor = mon })
end

---------------------
---- MY PROGRAMS ----
---------------------
local terminal    = "ghostty"
local fileManager = "thunar"
local browser     = "google-chrome-stable"
local menu        = "pkill rofi || ~/.config/rofi/launchers/type-6/launcher.sh"
local lockscreen  = "swaylock --screenshots --ignore-empty-password --daemonize --indicator-caps-lock --indicator --clock --timestr ' %Hh %Mm %Ss' --datestr ' %b-%d-%Y' --show-failed-attempts --indicator-idle-visible --effect-greyscale --effect-blur 10x6"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
    hl.exec_cmd("wal -R")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("waybar & swaync")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("~/.local/bin/hypr-autorotate")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 10,
        border_size = 1,
        col = {
            active_border   = { colors = { color1, color15 }, angle = 45 },
            inactive_border = background,
        },
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 5,
        active_opacity   = 0.9,
        inactive_opacity = 0.6,
        blur = {
            enabled           = true,
            size              = 10,
            passes            = 3,
            new_optimizations = true,
            brightness        = 1.0,
            vibrancy          = 0.9,
        },
    },

    animations = { enabled = true },

    dwindle = { preserve_split = true },
    master  = { new_status = "master" },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },

    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad     = { natural_scroll = false },
    },

    xwayland = { force_zero_scaling = true },
})

hl.curve("myBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"
local function key(k) return mainMod .. " + " .. k end
local exec = hl.dsp.exec_cmd

hl.bind(key("T"), exec(terminal))
hl.bind(key("Q"), hl.dsp.window.close())
hl.bind(key("M"), hl.dsp.exit())
hl.bind(key("E"), exec(fileManager))
hl.bind(key("V"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("R"), exec(menu))
hl.bind(key("B"), exec(browser))
hl.bind(key("O"), exec("obsidian"))
hl.bind(key("N"), exec("ghostty -e nvim"))
hl.bind(key("C"), exec("code"))
hl.bind("F4", exec("~/bin/dictate.sh start"))
hl.bind("F4", exec("~/bin/dictate.sh stop"), { release = true })

-- voicebox-speak (OD-marketplace plugin). Its own `bind-key` only supports
-- Cinnamon (org.cinnamon.desktop.keybindings), so the keys are bound here.
-- NOTE: these are unmodified keys, so apps never see F5-F8 (e.g. browser reload).
-- Points at the plugin's STABLE copy (made by `remote.py sync`), not the
-- marketplace clone, so moving or updating ~/Workspace/od-marketplace cannot
-- break these keys. Refresh it after a plugin update with:
--   python3 ~/Workspace/od-marketplace/plugins/voicebox/scripts/remote.py \
--     sync ~/Workspace/od-marketplace/plugins/voicebox/scripts -v
local voicebox = home .. "/.local/share/voicebox-speak"
hl.bind("F5", exec(voicebox .. "/stop.sh"))          -- stop the whole reply
hl.bind("F6", exec(voicebox .. "/skip.sh"))          -- skip current paragraph
hl.bind("F7", exec(voicebox .. "/voicebox-replay"))  -- replay latest reply
hl.bind("F8", exec(voicebox .. "/view-next.sh"))     -- cycle now-playing view
hl.bind(key("W"), exec("~/bin/walcycle"))

-- AI tooling
hl.bind(key("SHIFT + B"), exec("~/.config/hypr/scripts/open-ai-chrome.sh"))
hl.bind(key("SHIFT + T"), exec("~/.config/hypr/scripts/ghostty-ai-multitab.sh"))

-- Workspace stepping: next/prev, next/prev with windows, next/prev on this monitor
hl.bind(key("bracketright"),         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("bracketleft"),          hl.dsp.focus({ workspace = "e-1" }))
hl.bind(key("SHIFT + bracketright"), hl.dsp.focus({ workspace = "m+1" }))
hl.bind(key("SHIFT + bracketleft"),  hl.dsp.focus({ workspace = "em-1" }))
hl.bind(key("ALT + bracketright"),   hl.dsp.focus({ workspace = "r+1" }))
hl.bind(key("ALT + bracketleft"),    hl.dsp.focus({ workspace = "r-1" }))

-- Launcher on release of Super+Enter
hl.bind(key("RETURN"), exec(menu), { release = true })

-- Screenshots
hl.bind("PRINT",         exec("hyprshot -m region"))
hl.bind("SHIFT + PRINT", exec("hyprshot -m window"))

-- Lock screen. The old line used "$mainMode" (a typo), so it was bound to plain L
-- with no modifier, or not at all. Fixed here as Super+L.
hl.bind(key("L"), exec(lockscreen))

hl.bind(key("SHIFT + P"), exec("hyprpicker --autocopy"))
hl.bind(key("P"), hl.dsp.window.pseudo())
hl.bind(key("F"), hl.dsp.window.fullscreen())

-- Focus with arrows
hl.bind(key("left"),  hl.dsp.focus({ direction = "left" }))
hl.bind(key("right"), hl.dsp.focus({ direction = "right" }))
hl.bind(key("up"),    hl.dsp.focus({ direction = "up" }))
hl.bind(key("down"),  hl.dsp.focus({ direction = "down" }))

-- Workspaces 1-10 on number keys, 11-18 on F1-F8
for i = 1, 10 do
    local k = tostring(i % 10)
    hl.bind(key(k),             hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ workspace = i }))
end
for i = 11, 18 do
    hl.bind(key("F" .. (i - 10)), hl.dsp.focus({ workspace = i }))
end

-- Scratchpad
hl.bind(key("S"),         hl.dsp.workspace.toggle_special("magic"))
hl.bind(key("SHIFT + S"), hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind(key("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize with mouse
hl.bind(key("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Volume and brightness
hl.bind("XF86AudioRaiseVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   exec("brightnessctl s 10%+"),                           { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", exec("brightnessctl s 10%-"),                           { locked = true, repeating = true })

-- Media keys (playerctl)
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })

--------------------------------
---- WINDOW RULES ----
--------------------------------
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
    center   = true,
})
