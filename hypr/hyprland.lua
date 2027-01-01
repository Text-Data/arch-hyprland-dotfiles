hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. os.getenv("PATH"))

-- Please note not all available settings / options are set here.

-- You can (and should!!) split this configuration into multiple files

------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({ output = "DP-2",     mode = "1920x1080@180", position = "0x0",    scale = 1, bitdepth = 8 })
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60",  position = "1920x0", scale = 1 })
hl.monitor({ output = "DVI-D-1",  mode = "1920x1080@75",  position = "3840x0", scale = 1 })
hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = 1 })

-- Set programs that you use
local terminal    = "alacritty"

-------------------


-- Autostart you're programms

-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/

-- hl.config({

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")

-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 7,

        border_size = 1,

        col = {
            active_border   = "rgba(555566ee)",
            inactive_border = "rgba(181820aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 6,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 1,
            passes    = 1,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true, -- disable random logo
    },
})

----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})

---------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        numlock_by_default = true,
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",
        follow_mouse = 2,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("firefox"))
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("toggle-blur"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(0))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Move focus with mainMod + arrow keys

-- Switch workspaces with mainMod + [0-9]
-- Синхронные слои (1..10) сразу на все 3 монитора
local mons = {
    { name = "DVI-D-1",  offset = 20 },
    { name = "HDMI-A-2", offset = 10 },
    { name = "DP-2",     offset = 0  }
}

for i = 1, 10 do
    local key = i % 10
    for _, m in ipairs(mons) do
        local ws = tostring(m.offset + i)
        hl.workspace_rule({ workspace = ws, monitor = m.name, default = (i == 1) })
    end
    hl.bind(mainMod .. " + " .. key, hl.dsp.exec_cmd("ws-sync " .. i))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.exec_cmd("ws-move " .. i))
end

-- Example special workspace (scratchpad)

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Autostart & Custom Settings
dofile(os.getenv("HOME") .. "/.config/hypr/opacity.lua")

-- Горячие клавиши
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("wall-toggle"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("alacritty -T Btop -e btop"))
hl.bind("Print", hl.dsp.exec_cmd("screenshot-region"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('grim -o "$(hyprctl activeworkspace -j | jq -r .monitor)" - | wl-copy'))

-- Автозапуск (без дублей при reload)
hl.window_rule({ match = { title = "BindsHelp" }, float = true, size = "760 660", center = true })
hl.bind("SUPER + F1", hl.dsp.exec_cmd("alacritty -T Keybinds -e bash -c 'show-binds; read -n 1 -s'"))
hl.bind("SUPER + A", hl.dsp.exec_cmd("radiqctl toggle"))

-- Нативный автозапуск при старте сессии (строго 1 раз, без дублей при reload)

-- Нативный автозапуск при старте сессии (строго 1 раз, без дублей при reload)

-- Нативный автозапуск через systemd --user (строго 1 экземпляр, без дублей при reload)

-- Стандартная инициализация сессии systemd --user
hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start graphical-session.target")
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("music-play"))

hl.bind("SUPER + up",          hl.dsp.exec_cmd("playerctl -p mpv play-pause"))
hl.bind("SUPER + down",        hl.dsp.exec_cmd("music-ctl loop"))
hl.bind("SUPER + left",        hl.dsp.exec_cmd("playerctl -p mpv previous"))
hl.bind("SUPER + right",       hl.dsp.exec_cmd("playerctl -p mpv next"))

hl.config({ cursor = { no_warps = true } })

hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("alacritty -e yazi"))
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd("win-move-mon left"))
hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("win-move-mon right"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("nemo"))
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))

hl.window_rule({ match = { title = "^Btop$" }, float = true, center = true, size = "1100 720" })
hl.window_rule({ match = { class = "^org[.]pulseaudio[.]pavucontrol$" }, float = true, center = true, size = "820 560" })
hl.window_rule({ match = { class = "^nm-connection-editor$" }, float = true, center = true, size = "720 520" })

hl.window_rule({ match = { title = "^Keybinds$" }, float = true, center = true, size = "740 940" })
for n = 0, 9 do
    hl.bind("SUPER + CTRL + " .. n, hl.dsp.exec_cmd("dock-focus " .. n))
end

hl.env("LIBVA_DRIVER_NAME", "radeonsi")
hl.env("VDPAU_DRIVER", "radeonsi")
hl.window_rule({ match = { title = "^Clipboard$" }, float = true, center = true, size = "680 420" })
hl.exec_cmd("pgrep -f 'cliphist store' >/dev/null || wl-paste --type text --watch cliphist store")
hl.bind("SUPER + V", hl.dsp.exec_cmd("$HOME/.local/bin/clip-menu"))
