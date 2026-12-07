-- Start only the independent WARDOGS instance.
local conf = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c 'command -v wl-paste >/dev/null && command -v cliphist >/dev/null && exec wl-paste --watch cliphist store'")
    hl.exec_cmd("qs -p " .. string.format("%q", conf .. "/quickshell/wardogs") .. " -n -d")
end)
