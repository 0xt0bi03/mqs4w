-- Quickshell application launcher keybind.
-- This file is included from ~/.config/hypr/hyprland.lua.
hl.bind(
    "SUPER + Return",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w call launcher toggle")
)
