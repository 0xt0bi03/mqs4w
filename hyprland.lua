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
