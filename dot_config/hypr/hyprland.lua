-- Alpine palette, from /etc/wallpaper.jpg (installed by nixos-homelab).
local c = {
    base     = "16191c",
    surface0 = "22262b",
    overlay  = "575d62",
    ice      = "a9bccb",
}

local mod      = "SUPER"
local terminal = "uwsm app -- kitty"
local menu     = 'fuzzel --launch-prefix="uwsm app -- "'
local files    = "uwsm app -- nautilus"
local browser  = "uwsm app -- google-chrome-stable"
local editor   = "uwsm app -- emacsclient -c -a ''"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "desc:ASUSTek COMPUTER INC VG32VQ1B", mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "desc:ASUSTek COMPUTER INC VG279QR", mode = "preferred", position = "2560x-480", scale = 1, transform = 3 })

hl.on("hyprland.start", function()
    hl.exec_cmd("uwsm app -- swaybg -i /etc/wallpaper.jpg -m fill")
    hl.exec_cmd("uwsm app -- waybar")
    hl.exec_cmd("uwsm app -- ~/.config/hypr/close-on-blur.sh")
    hl.exec_cmd("uwsm app -- ~/.config/hypr/bar-autohide.sh")
    hl.exec_cmd("uwsm app -- mako")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("uwsm app -- wl-paste --watch cliphist store")
end)

hl.config({
    cursor = { no_hardware_cursors = true },

    input = {
        kb_layout     = "us",
        follow_mouse  = 1,
        accel_profile = "flat",
    },

    general = {
        gaps_in     = 5,
        gaps_out    = 12,
        border_size = 2,
        layout      = "dwindle",
        col = {
            active_border   = { colors = { "rgba(" .. c.ice .. "ee)", "rgba(" .. c.overlay .. "ee)" }, angle = 45 },
            inactive_border = "rgba(" .. c.surface0 .. "aa)",
        },
    },

    decoration = {
        rounding         = 10,
        rounding_power   = 2,
        active_opacity   = 1.0,
        inactive_opacity = 0.94,
        blur = {
            enabled  = true,
            size     = 8,
            passes   = 3,
            noise    = 0.02,
            vibrancy = 0.15,
        },
        shadow = {
            enabled      = true,
            range        = 18,
            render_power = 3,
            color        = 0xcc0c0e10,
        },
    },

    animations = { enabled = true },

    dwindle = { preserve_split = true },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = "rgb(" .. c.base .. ")",
    },
})

hl.curve("glide", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("drift", { type = "spring", mass = 1, stiffness = 220, damping = 24 })

hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4,   spring = "drift", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2,   bezier = "glide", style = "popin 90%" })
hl.animation({ leaf = "border",     enabled = true, speed = 6,   bezier = "glide" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4,   bezier = "glide" })
hl.animation({ leaf = "layersIn",   enabled = true, speed = 3.5, bezier = "glide", style = "fade" })
hl.animation({ leaf = "layersOut",  enabled = true, speed = 2,   bezier = "glide", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4,   bezier = "glide", style = "slidefade 15%" })

for _, ns in ipairs({ "waybar", "launcher", "notifications" }) do
    hl.layer_rule({
        name         = "blur-" .. ns,
        match        = { namespace = "^" .. ns .. "$" },
        blur         = true,
        ignore_alpha = 0.1,
    })
end

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name   = "float-utilities",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|\\.blueman-manager-wrapped|nm-connection-editor|blueman-manager)$" },
    float  = true,
    size   = "880 620",
    center = true,
})

hl.bind(mod .. " + Return",      hl.dsp.exec_cmd(terminal), { desc = "Terminal" })
hl.bind(mod .. " + D",           hl.dsp.exec_cmd(menu),     { desc = "App launcher" })
hl.bind(mod .. " + E",           hl.dsp.exec_cmd(files),    { desc = "File manager" })
hl.bind(mod .. " + B",           hl.dsp.exec_cmd(browser),  { desc = "Browser" })
hl.bind(mod .. " + C",           hl.dsp.exec_cmd(editor),   { desc = "Emacs" })
hl.bind(mod .. " + Q",           hl.dsp.window.close(),                        { desc = "Close window" })
hl.bind(mod .. " + F",           hl.dsp.window.fullscreen(),                   { desc = "Fullscreen" })
hl.bind(mod .. " + V",           hl.dsp.window.float({ action = "toggle" }),   { desc = "Toggle floating" })
hl.bind(mod .. " + P",           hl.dsp.window.pseudo(),                       { desc = "Pseudotile" })
hl.bind(mod .. " + J",           hl.dsp.layout("togglesplit"),                 { desc = "Toggle split" })
hl.bind(mod .. " + L",           hl.dsp.exec_cmd("loginctl lock-session"),     { desc = "Lock screen" })
hl.bind(mod .. " + SHIFT + E",   hl.dsp.exec_cmd("uwsm stop"),                 { desc = "Exit session" })
hl.bind(mod .. " + SHIFT + V",   hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu | cliphist decode | wl-copy"), { desc = "Clipboard history" })
hl.bind("Print",                 hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'), { desc = "Screenshot region" })
hl.bind("SHIFT + Print",         hl.dsp.exec_cmd("grim - | wl-copy"),               { desc = "Screenshot screen" })

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. dir,           hl.dsp.focus({ direction = dir }),       { desc = dir == "left" and "Focus (arrow keys)" or nil })
    hl.bind(mod .. " + SHIFT + " .. dir,   hl.dsp.window.move({ direction = dir }), { desc = dir == "left" and "Move window (arrow keys)" or nil })
end

for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }),         { desc = i == 1 and "Workspace 1-10" or nil })
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }),   { desc = i == 1 and "Move to workspace 1-10" or nil })
end

hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("scratch"),            { desc = "Toggle scratchpad" })
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:scratch" }), { desc = "Send to scratchpad" })

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, desc = "Drag window" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, desc = "Resize window" })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })

hl.bind("Super_L",          hl.dsp.exec_cmd("~/.config/hypr/keyhelp.sh press"),   { non_consuming = true })
hl.bind("SUPER + Super_L",  hl.dsp.exec_cmd("~/.config/hypr/keyhelp.sh release"), { release = true, non_consuming = true })
