#!/usr/bin/env python3
"""Migrate the existing desktop to WARDOGS plus its built-in work mode."""
from pathlib import Path
import os,json,argparse,subprocess,shutil,datetime,re
ROOT=Path(__file__).resolve().parents[1]
def proposed(config):
 root=config/'hypr/hyprland.lua';binds=config/'hypr/config/binds.lua';auto=config/'hypr/config/autostart.lua';stack=config/'hypr/config/stacking.lua'
 if not all(p.is_file() and not p.is_symlink() for p in (root,binds,auto)):raise ValueError('Expected the existing CachyOS Lua configuration; refusing an unknown layout')
 text=root.read_text();text=re.sub(r'^.*(?:-- OVERWATCH|require\("config\.(?:overwatch|titlebars)"\)).*\n','',text,flags=re.M)
 if 'require("wardogs.look")' not in text:text+='\n-- WARDOGS and its built-in work mode\nrequire("wardogs.look")\n'
 changes={root:text}
 s=binds.read_text().replace('quickshell/overwatch/scripts/owctl','quickshell/wardogs/scripts/wdctl').replace('routes to OVERWATCH or Noctalia, whichever is active','WARDOGS and built-in stealth').replace('shellCall .. "swap"','shellCall .. "stealth"').replace('switch between OVERWATCH and Noctalia','toggle built-in work mode')
 if 'mainMod .. " + B"' not in s and not stack.exists():s+='\nhl.bind(mainMod .. " + B", hl.dsp.exec_cmd(shellCall .. "stealth"))\n'
 changes[binds]=s
 changes[auto]=auto.read_text().replace('quickshell/overwatch/scripts/owctl','quickshell/wardogs/scripts/wdctl')
 changes[auto]=re.sub(r'^.*quickshell/overwatch/scripts/owkbd.*\n','',changes[auto],flags=re.M)
 if stack.exists():
  if stack.is_symlink():raise ValueError('Refusing symlink: '+str(stack))
  changes[stack]=stack.read_text().replace('quickshell/overwatch/scripts/owctl','quickshell/wardogs/scripts/wdctl').replace('quickshell/overwatch/scripts/owwin','quickshell/wardogs/scripts/wdwin')
 return changes

def main():
 parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--apply',action='store_true');parser.add_argument('--no-restart',action='store_true');a=parser.parse_args()
 config=Path(os.environ.get('XDG_CONFIG_HOME',str(Path.home()/'.config')));state=Path(os.environ.get('XDG_STATE_HOME',str(Path.home()/'.local/state')))/'wardogs'
 changes=proposed(config)
 if a.apply and not a.no_restart:
  for name in ("wardogs","overwatch"):
   r=subprocess.run(["qs","-c",name,"ipc","call","shell","state"],capture_output=True,text=True)
   if r.returncode==0:
    try:status=json.loads(r.stdout)
    except ValueError:raise RuntimeError("Cannot verify "+name+" lock state")
    if status.get("locked"):raise RuntimeError("Unlock the desktop before migrating its shell")
 subprocess.run(['python3',str(ROOT/'tools/install.py'),'install']+(['--apply'] if a.apply else []),check=True)
 print('Migration files:',*[str(p) for p in changes],sep='\n')
 if not a.apply:
  print('Dry run. --apply backs up settings, installs WARDOGS, routes shortcuts, removes the external shell switch and restarts one WARDOGS.');return
 backup=state/'activation-backups'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f');backup.mkdir(parents=True)
 manifest={}
 for p,text in changes.items():
  dst=backup/p.relative_to(config);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dst);manifest[str(p)]=str(dst);p.write_text(text)
 (backup/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
 # The legacy bridge remains compatible, but no active shortcut depends on it.
 if not a.no_restart:
  subprocess.run(['hyprctl','reload','config-only'],check=True)
  # The previous profile manually loaded this title-bar plugin. Its startup
  # import is removed above; unload any existing themed decorations as well.
  # https://wiki.hypr.land/Plugins/Using-Plugins/
  if Path('/usr/lib/libhyprbars.so').is_file():
   subprocess.run(['hyprctl','plugin','unload','/usr/lib/libhyprbars.so'],check=False,capture_output=True)
  for name in ('overwatch','wardogs','noctalia'):
   for _ in range(20):
    r=subprocess.run(['qs','-c',name,'kill'],capture_output=True,text=True)
    if 'Killed ' not in r.stdout+r.stderr:break
   else:raise RuntimeError('Could not stop all '+name+' shell instances')
  subprocess.run(['qs','-c','wardogs','-n','-d'],check=True)
  subprocess.run(['hyprctl','setcursor','Bibata-Modern-Ice','24'],check=False,capture_output=True)
 print('WARDOGS installed and routed. Super+B toggles its built-in stealth. Backup:',backup)
if __name__=='__main__':main()
