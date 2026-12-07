-- Independent WARDOGS session. No host profile is sourced.
hl.monitor({output="",mode="preferred",position="auto",scale=1})
hl.config({general={border_size=2},misc={disable_hyprland_logo=true,disable_splash_rendering=true}})
require("wardogs")
hl.bind("SUPER + Return",hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + Q",hl.dsp.window.close())
hl.bind("SUPER + SHIFT + F",hl.dsp.window.float({action="toggle"}))
for i=1,9 do
 hl.bind("SUPER + "..i,hl.dsp.focus({workspace=tostring(i)}))
 hl.bind("SUPER + SHIFT + "..i,hl.dsp.window.move({workspace=tostring(i)}))
end
