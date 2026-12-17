hl.config({input={kb_layout="us,ir",kb_options="grp:alt_shift_toggle"}})
hl.env("PATH", os.getenv("HOME") .. "/.local/opt/cykler/bin:" .. os.getenv("PATH"))

hl.on("hyprland.start", function()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/pond-pomodoro --login")
    hl.exec_cmd("/usr/bin/quickshell -n -p " .. os.getenv("HOME") .. "/.config/quickshell/salist-pocket/shell.qml")
end)
