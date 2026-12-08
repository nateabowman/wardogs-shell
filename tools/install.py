#!/usr/bin/env python3
"""Independent user install with hash ownership and restoration of previous files."""
from pathlib import Path
import wallpapers
import argparse,os,shutil,json,hashlib,shlex
ROOT=Path(__file__).resolve().parents[1]
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser();p.add_argument('action',choices=['install','uninstall']);p.add_argument('--apply',action='store_true');a=p.parse_args()
 config=Path(os.environ.get('XDG_CONFIG_HOME',str(Path.home()/'.config')));data=Path(os.environ.get('XDG_DATA_HOME',str(Path.home()/'.local/share')));state=Path(os.environ.get('XDG_STATE_HOME',str(Path.home()/'.local/state')))/'wardogs-install';manifest=state/'manifest.json'
 mapping={}
 gallery=list(wallpapers.sources())
 gallery_names={name for name,_,_ in gallery}
 for source,dest in [(ROOT/'shell',config/'quickshell/wardogs'),(ROOT/'hypr',config/'hypr/wardogs')]:
  for s in source.rglob('*'):
   if s.is_file() and '__pycache__' not in s.parts and s.name not in gallery_names:mapping[dest/s.relative_to(source)]=(s.read_bytes(),s.stat().st_mode&0o777)
 if a.action=='install':
  folder=config/'quickshell/wardogs/assets'
  for name,checksum,url in gallery:
   mapping[folder/name]=(wallpapers.fetch(name,checksum,url,folder) if a.apply else b'',0o644)
 mapping[config/'wardogs/fastfetch.jsonc']=((ROOT/'fastfetch/config.jsonc').read_bytes(),0o644)
 mapping[config/'wardogs/kitty.conf']=((ROOT/'terminal/kitty.conf').read_bytes(),0o644)
 session=config/'wardogs/session';profile=config/'wardogs/hyprland.lua'
 lua_paths=str(config/'hypr/?.lua')+';'+str(config/'hypr/?/init.lua')+';'
 mapping[profile]=(('package.path = '+json.dumps(lua_paths,ensure_ascii=False)+' .. package.path\n'+(ROOT/'hypr/standalone.lua').read_text().replace('hl.dsp.exec_cmd("kitty")','hl.dsp.exec_cmd('+json.dumps('kitty --config '+shlex.quote(str(config/'wardogs/kitty.conf')))+')')).encode(),0o644)
 mapping[session]=(f'#!/bin/bash\nexport XDG_CONFIG_HOME={shlex.quote(str(config))} XDG_DATA_HOME={shlex.quote(str(data))} XDG_STATE_HOME={shlex.quote(str(state.parent))}\nexec dbus-run-session -- Hyprland --config {shlex.quote(str(profile))}\n'.encode(),0o755)
 mapping[data/'wayland-sessions/wardogs.desktop']=(f'[Desktop Entry]\nName=WARDOGS\nComment=Military operations workstation\nExec={json.dumps(str(session),ensure_ascii=False)}\nType=Application\nDesktopNames=Hyprland\n'.encode(),0o644)
 old=json.loads(manifest.read_text()) if manifest.exists() else {}
 targets=mapping if a.action=='install' else old
 print(a.action.upper(),len(targets),'owned files. Session:',session)
 if not a.apply:
  print('Dry run. Add --apply to write. Existing active profiles are untouched.');return
 # Complete preflight before any mutation.
 for target in targets:
  t=Path(target);record=old.get(str(t))
  if t.is_symlink():raise ValueError('Refusing symlink: '+str(t))
  if record and t.exists() and digest(t)!=record['installed']:raise ValueError('Later edits exist: '+str(t))
 if a.action=='uninstall':
  for key,record in old.items():
   t=Path(key)
   if record['backup']:shutil.copy2(record['backup'],t)
   else:t.unlink(missing_ok=True)
  shutil.rmtree(state,ignore_errors=True);return
 state.mkdir(parents=True,exist_ok=True,mode=0o700);(state/'backups').mkdir(exist_ok=True)
 for t,(content,mode) in mapping.items():
  record=old.get(str(t))
  if not record:
   backup=None
   if t.exists():
    b=state/'backups'/hashlib.sha256(str(t).encode()).hexdigest();shutil.copy2(t,b);backup=str(b)
   record={'backup':backup}
  t.parent.mkdir(parents=True,exist_ok=True);t.write_bytes(content);t.chmod(mode);record['installed']=digest(t);old[str(t)]=record
 manifest.write_text(json.dumps(old,indent=2));manifest.chmod(0o600)
 print('Installed. Run the independent session from a spare TTY or session picker.')
if __name__=='__main__':main()
