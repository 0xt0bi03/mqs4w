-- Application launcher.
hl.bind(
    "SUPER + Return",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w/quickshell call launcher toggle")
)

-- Power dropdown.
hl.bind(
    "SUPER + Escape",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w/quickshell call power toggle")
)

-- Wallpaper picker.
hl.bind(
    "SUPER + comma",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w/quickshell call wall_switcher toggle")
)

-- Lockscreen.
hl.bind(
    "SUPER + L",
    hl.dsp.exec_cmd("qs ipc -p /home/tharunn/Projects/mqs4w/quickshell call lockscreen lock")
)
