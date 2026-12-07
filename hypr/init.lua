-- WARDOGS for Hyprland (Lua config, Hyprland 0.56+). Add ONE line at the very end of
-- ~/.config/hypr/hyprland.lua:
--
--     require("wardogs")
--
-- Comment out any part you do not want.
require("wardogs.autostart")   -- start the shell
require("wardogs.binds")       -- keybinds for the shell's panels
require("wardogs.look")        -- borders, blur, animations, stealth look (keep after your own look settings)

-- Optional WARDOGS-owned user choices; no unrelated config is rewritten.
pcall(require, "wardogs.preferences")
