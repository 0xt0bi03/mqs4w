-- Quickshell keybinds.
-- This file is included from ~/.config/hypr/hyprland.lua.



require("/home/tharunn/Projects/mqs4w/hypr/binds.lua")

require("/home/tharunn/Projects/mqs4w/hypr/general.lua")

require("/home/tharunn/Projects/mqs4w/hypr/animations.lua")

-- Lockscreen.
hl.bind(
    "SUPER + L",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w call lockscreen lock")
)
