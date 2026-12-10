-- Quickshell keybinds.
-- This file is included from ~/.config/hypr/hyprland.lua.

-- Application launcher.
hl.bind(
    "SUPER + Return",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w call launcher toggle")
)

-- Power dropdown.
hl.bind(
    "SUPER + Escape",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w call power toggle")
)

-- Wallpaper picker.
hl.bind(
    "SUPER + comma",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w call wall_switcher toggle")
)

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 5,

        border_size = 0
    },

    decoration = {
        rounding       = 0,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 2,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = false,
    },
})