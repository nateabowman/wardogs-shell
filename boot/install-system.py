#!/usr/bin/env python3
"""Stage or activate boot/login components, recording exact previous state.

--root stages into a disposable tree without running privileged commands.
--apply is required for actual system changes. The running greeter is never restarted.
"""
import argparse,hashlib,json,os,shutil,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def run(args):return subprocess.run(args,check=True,capture_output=True,text=True).stdout.strip()
def operate(root,action,components,apply=False):
 root=Path(root).resolve();state=root/'var/lib/wardogs-install';manifest=state/'manifest.json'
 if root==Path('/') and not apply:raise ValueError('Use --apply for system installation, or --root /tmp/... for staging.')
 if root==Path('/') and os.geteuid()!=0:raise ValueError('System install needs root.')
 m=json.loads(manifest.read_text()) if manifest.exists() else {'files':{},'previousPlymouth':None,'components':[],'limine':{},'greetd':None}
 if action=='install' and 'limine' in components and not (root/'boot/limine.conf').is_file():raise ValueError('/boot/limine.conf missing; no components were changed')
 state.mkdir(parents=True,exist_ok=True,mode=0o700)
 def target(path):return root/path.lstrip('/')
 def save():manifest.write_text(json.dumps(m,indent=2));manifest.chmod(0o600)
 def write(path,data,mode=0o644):
  p=target(path);key=str(p);record=m['files'].get(key)
  if p.is_symlink():raise ValueError('Refusing symlink '+key)
  if record and p.exists() and hashfile(p)!=record['installed']:raise ValueError('Installed file has later edits: '+key)
  if not record:
   backup=None
   if p.exists():
    b=state/'backups'/hashlib.sha256(key.encode()).hexdigest();b.parent.mkdir(exist_ok=True);shutil.copy2(p,b);backup=str(b)
   record={'backup':backup};m['files'][key]=record
  p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(data);p.chmod(mode);record['installed']=hashfile(p);save()
 if action=='uninstall':
  # Restore only the default-session command, preserving later configuration edits.
  if m.get('greetd'):
   conf=target('/etc/greetd/config.toml')
   if conf.is_file():
    lines=conf.read_text().splitlines();section=''
    for i,line in enumerate(lines):
     if line.strip().startswith('['):section=line.strip()
     if section=='[default_session]' and line.strip()==m['greetd']['installed']:lines[i]=m['greetd']['previous']
    conf.write_text('\n'.join(lines)+'\n')
  # Restore only appearance keys; never restore stale kernel entries or hashes.
  if m.get('limine'):
   import re
   conf=target('/boot/limine.conf')
   if conf.is_file():
    text=conf.read_text()
    for key,r in m['limine'].items():
     pattern=r'^'+key+r'\s*:.*$'
     current=re.search(pattern,text,re.M)
     if current and current.group(0)==r['installed']:
      text=re.sub(pattern,r['previous'] or '',text,flags=re.M)
    conf.write_text(text)

  # Restore the old splash only if WARDOGS remains selected.
  if root==Path('/') and m['previousPlymouth'] and run(['plymouth-set-default-theme'])=='wardogs':run(['plymouth-set-default-theme','-R',m['previousPlymouth']])
  kept=[]
  for key,r in list(m['files'].items()):
   p=Path(key)
   if p.is_symlink() or (p.exists() and hashfile(p)!=r['installed']):kept.append(key);continue
   if r['backup']:shutil.copy2(r['backup'],p)
   elif p.exists():p.unlink()
   del m['files'][key]
  if kept:save();print('Preserved later edits: '+', '.join(kept))
  else:shutil.rmtree(state)
  return
 # All dependency preflights precede changes.
 if root==Path('/'):
  needed=['qs','Hyprland'] if 'login' in components else []
  if 'plymouth' in components:needed+=['plymouth-set-default-theme']
  for tool in needed:
   if not shutil.which(tool):raise ValueError('Missing '+tool)
  if 'limine' in components and not target('/boot/limine.conf').is_file():raise ValueError('/boot/limine.conf missing')
  if 'login' in components and not target('/etc/greetd/config.toml').is_file():raise ValueError('Install/configure greetd first.')
 if 'login' in components:
  import tomllib
  config=target('/etc/greetd/config.toml')
  content=config.read_text() if config.exists() else '[terminal]\nvt=1\n[default_session]\nuser="greeter"\ncommand="agreety"\n'
  parsed=tomllib.loads(content)
  if 'initial_session' in parsed:raise ValueError('Autologin is configured; remove it explicitly before installing a login greeter.')
  user=parsed.get('default_session',{}).get('user','greeter')
  if root==Path('/'):
   import pwd
   pwd.getpwnam(user)
  for p in (ROOT/'greeter').rglob('*'):
   if p.is_file() and '__pycache__' not in p.parts:write('/usr/share/wardogs/greeter/'+str(p.relative_to(ROOT/'greeter')),p.read_bytes())
  write('/usr/share/wardogs/greeter/BarlowCondensed-SemiBold.ttf',(ROOT/'shell/assets/fonts/BarlowCondensed-SemiBold.ttf').read_bytes())
  write('/usr/share/wardogs/greeter/battlefield.png',(ROOT/'shell/assets/battlefield.png').read_bytes())
  for n in ['greeter.lua','greeter-session','greeter-run','user-session']:write('/usr/share/wardogs/'+n,(ROOT/'boot'/n).read_bytes(),0o755 if n in ('greeter-session','greeter-run','user-session') else 0o644)
  write('/usr/share/wayland-sessions/wardogs.desktop',(ROOT/'boot/wardogs.desktop').read_bytes())
  # Retain all original TOML sections; change only default_session.command.
  lines=content.splitlines();section='';found=False
  for i,line in enumerate(lines):
   if line.strip().startswith('['):section=line.strip()
   if section=='[default_session]' and line.strip().startswith('command'):
    if m.get('greetd') and line.strip()!=m['greetd']['installed']:raise ValueError('greetd command was changed after installation; preserve that choice or uninstall first.')
    installed='command = "/usr/share/wardogs/greeter-session"'
    if not m.get('greetd'):m['greetd']={'previous':line,'installed':installed};save()
    lines[i]=installed;found=True
  if not found:raise ValueError('greetd default_session.command missing')
  config.parent.mkdir(parents=True,exist_ok=True);config.write_text('\n'.join(lines)+'\n')
 if 'plymouth' in components:
  if root==Path('/') and m['previousPlymouth'] is None:m['previousPlymouth']=run(['plymouth-set-default-theme']);save()
  for p in (ROOT/'boot/plymouth').iterdir():write('/usr/share/plymouth/themes/wardogs/'+p.name,p.read_bytes())
  if root==Path('/'):run(['plymouth-set-default-theme','-R','wardogs'])
 if 'limine' in components:
  conf=target('/boot/limine.conf')
  if not conf.is_file():raise ValueError('/boot/limine.conf missing')
  import re
  appearance={'interface_branding':'WARDOGS / LOCAL SYSTEM','term_background':'11151a','term_foreground':'f5f6f7'}
  text=conf.read_text()
  for key,value in appearance.items():
   pattern=r'^'+key+r'\s*:.*$'
   match=re.search(pattern,text,re.M)
   if key not in m.setdefault('limine',{}):m['limine'][key]={'previous':match.group(0) if match else None,'installed':key+': '+value}
   text=re.sub(pattern,key+': '+value,text,flags=re.M) if match else key+': '+value+'\n'+text
  conf.write_text(text)
 m['components']=list(set(m['components']+components));save();print('Components staged'+(' and activated for next boot/login.' if root==Path('/') else ' in '+str(root)+'.'))
def main():
 p=argparse.ArgumentParser();p.add_argument('action',choices=['install','uninstall']);p.add_argument('--root',default='/');p.add_argument('--apply',action='store_true');p.add_argument('--components',nargs='+',choices=['login','plymouth','limine'],default=['login','plymouth']);a=p.parse_args()
 try:operate(a.root,a.action,a.components,a.apply)
 except (ValueError,OSError,subprocess.CalledProcessError,KeyError) as e:print(str(e),file=sys.stderr);return 1
 return 0
if __name__=='__main__':raise SystemExit(main())
