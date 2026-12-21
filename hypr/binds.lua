-- Default programs for the application shortcuts below. Change these here.
local terminal    = "kitty"
local fileManager = "dolphin"
local browser     = "firefox"

-- Close the focused window.
hl.bind("SUPER + Q", hl.dsp.window.close())

-- Open the terminal.
hl.bind("SUPER + W", hl.dsp.exec_cmd(terminal))

-- Toggle floating / tiled for the focused window.
hl.bind("SUPER + F", hl.dsp.window.float({ action = "toggle" }))

-- Open the default browser.
hl.bind("SUPER + B", hl.dsp.exec_cmd(browser))

-- Open the default file manager.
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager))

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
