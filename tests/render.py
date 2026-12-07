#!/usr/bin/env python3
"""Render production WARDOGS surfaces offscreen with external commands blocked."""
import os,re,shutil,tempfile,subprocess,json
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[1];WIDTH=int(os.environ.get('WARDOGS_WIDTH','1280'));HEIGHT=int(os.environ.get('WARDOGS_HEIGHT','720'));SCALE=float(os.environ.get('WARDOGS_SCALE','1'));OUT=Path(os.environ.get('WARDOGS_RENDER_DIR',str(ROOT/'docs/screenshots')));OUT.mkdir(parents=True,exist_ok=True)
with tempfile.TemporaryDirectory(prefix='wardogs-render-') as folder:
 base=Path(folder);shell=base/'shell';shutil.copytree(ROOT/'shell',shell);bin=base/'bin';bin.mkdir();runtime=base/'runtime';runtime.mkdir(mode=0o700)
 python=shutil.which('python3');worker=shell/'scripts/preferences.py'
 (bin/'python3').write_text('#!'+python+'\nimport os,sys\nif len(sys.argv)==2 and sys.argv[1]=='+repr(str(worker))+':os.execv('+repr(python)+',sys.argv)\nraise SystemExit(125)\n')
 for name in ['sh','bash','hyprctl','nmcli','bluetoothctl','brightnessctl','wpctl','wl-copy','wl-paste','cliphist','grim','slurp','wf-recorder','powerprofilesctl','pw-play','qs','systemctl','kitty','uwsm','setsid','pkill','jq','find','fd','ffplay']:(bin/name).write_text('#!'+python+'\nraise SystemExit(125)\n')
 for p in bin.iterdir():p.chmod(0o700)
 for p in shell.rglob('*.qml'):
  s=p.read_text()
  if 'PanelWindow {' in s:
   (p.parent/'FixturePanelWindow.qml').write_text('''import QtQuick
import Quickshell
FloatingWindow {
 width:WIDTH;height:HEIGHT
 property FixtureAnchors anchors:FixtureAnchors {}
 property FixtureMargins margins:FixtureMargins {}
 property int exclusionMode:0
 property int exclusiveZone:0
 property bool aboveWindows:true
 property Item captureBody:Item {id:body;parent:contentItem;anchors.fill:parent}
 function capture(path) {
  var original=[]
  for(var j=0;j<contentItem.children.length;j++)original.push(contentItem.children[j])
  for(var i=0;i<original.length;i++)if(original[i]!==body)original[i].parent=body
  body.grabToImage(r=>r.saveToFile(path))
 }
}
'''.replace('WIDTH',str(WIDTH)).replace('HEIGHT',str(HEIGHT)))
   (p.parent/'FixtureAnchors.qml').write_text('import QtQuick\nQtObject {property bool top:false;property bool bottom:false;property bool left:false;property bool right:false}\n')
   (p.parent/'FixtureMargins.qml').write_text('import QtQuick\nQtObject {property real top:0;property real bottom:0;property real left:0;property real right:0}\n')
   s=s.replace('PanelWindow {','FixturePanelWindow {');s=re.sub(r'^\s*WlrLayershell\.[^\n]+','',s,flags=re.M);p.write_text(s)
 (shell/'shell.qml').write_text('''//@ pragma UseQApplication
import QtQuick
import Quickshell
import "wallpaper"
import "hud"
import "bar"
import "taskbar"
import "faction"
import "panels"
import qs.services
import qs.core
ShellRoot {
 id:root
 FontLoader {source:"assets/fonts/BarlowCondensed-SemiBold.ttf"}
 Wallpaper {id:wallpaper}
 Hud {id:hud;height:80}
 Bar {id:workbar;height:Theme.barHeight}
 Taskbar {id:taskbar;height:Preferences.panels.taskbarSize}
 FactionSelection {id:faction}
 Launcher {id:equipment}
 WorkLauncher {id:worklauncher}
 property var launcher:STEALTH ? worklauncher : equipment
 Control {id:control}
 Settings {id:settings}
 NotifHistory {id:notifs}
 Overview {id:overview}
 Calendar {id:calendar}
 Directives {id:session}
 Osd {id:osd}
 WindowMenu {id:windowmenu}
 Switcher {id:switcher}
 property int step:0
 property var panels:[launcher,control,settings,notifs,overview,calendar,session,windowmenu,switcher]
 property var names:["launcher","control","settings","notifications","overview","calendar","session","windowmenu","switcher"]
 Timer {interval:500;running:true;repeat:true;onTriggered:{
  root.step++
  if(root.step===2){Preferences.set("appearance","stealth",STEALTH);Preferences.set("appearance","textScale",SCALE);Preferences.set("motion","mode","reduced");wallpaper.capture(OUTPUT+"/wallpaper.png");if(STEALTH){workbar.capture(OUTPUT+"/workbar.png");taskbar.capture(OUTPUT+"/taskbar.png")}else hud.capture(OUTPUT+"/bar.png")}
  if(root.step>=3 && root.step<=20){var i=Math.floor((root.step-3)/2);if(root.step%2===1){Shell.close();Shell.toggle(root.names[i])}else root.panels[i].capture(OUTPUT+"/"+root.names[i]+".png")}
  if(root.step===21){Shell.close();Faction.begin()}
  if(root.step===22)faction.capture(OUTPUT+"/faction.png")
  if(root.step===23){Faction.join("red")}
  if(root.step===24)faction.capture(OUTPUT+"/faction-retry.png")
  if(root.step===25){Faction.join("blue");Shell.showOsd("AUDIO",0.7,false)}
  if(root.step===26)osd.capture(OUTPUT+"/osd.png")
  if(root.step===28)Qt.quit()
 }}
}
'''.replace('OUTPUT',json.dumps(str(OUT))).replace('SCALE',str(SCALE)).replace('STEALTH','true' if os.environ.get('WARDOGS_STEALTH')=='1' else 'false'))
 env={**os.environ,'PATH':str(bin),'QT_QPA_PLATFORM':'offscreen','QT_QPA_PLATFORMTHEME':'generic','QT_QUICK_BACKEND':'software','XDG_RUNTIME_DIR':str(runtime),'XDG_CONFIG_HOME':str(base/'config'),'XDG_STATE_HOME':str(base/'state'),'XDG_DATA_HOME':str(base/'data'),'DBUS_SESSION_BUS_ADDRESS':'unix:path='+str(base/'missing'),'DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+str(base/'missing-system'),'PIPEWIRE_REMOTE':'missing','HYPRLAND_INSTANCE_SIGNATURE':''}
 r=subprocess.run(['/usr/bin/qs','-p',str(shell),'--no-color'],env=env,capture_output=True,text=True,timeout=20);(OUT/'render.log').write_text(r.stdout+r.stderr)
 if r.returncode or any(x in r.stdout+r.stderr for x in ['Failed to load configuration','ReferenceError:','TypeError:','Binding loop detected']):raise RuntimeError((r.stdout+r.stderr)[-5000:])
 for name in ['wallpaper',('workbar' if os.environ.get('WARDOGS_STEALTH')=='1' else 'bar'),'launcher','control','settings','notifications','overview','calendar']:
  if not (OUT/(name+'.png')).exists():raise RuntimeError('Missing capture '+name)
 backdrop=Image.open(OUT/'wallpaper.png').convert('RGBA');
 if os.environ.get('WARDOGS_STEALTH')=='1':
  backdrop.alpha_composite(Image.open(OUT/'workbar.png').convert('RGBA'),(0,0));task=Image.open(OUT/'taskbar.png').convert('RGBA');backdrop.alpha_composite(task,(0,HEIGHT-task.height))
 else:backdrop.alpha_composite(Image.open(OUT/'bar.png').convert('RGBA'),(0,HEIGHT-80))
 backdrop.convert('RGB').save(OUT/'desktop.png')
 print('Production surface captures:',OUT)
