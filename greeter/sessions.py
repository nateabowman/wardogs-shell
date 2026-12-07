#!/usr/bin/env python3
"""Discover installed Wayland sessions; launch argv, never a shell expression."""
import configparser,shlex,json
from pathlib import Path

def discover(folder='/usr/share/wayland-sessions'):
 result=[]
 for p in sorted(Path(folder).glob('*.desktop')):
  c=configparser.ConfigParser(interpolation=None)
  try:
   c.read(p);e=c['Desktop Entry']
   if e.get('Hidden','false').lower()=='true':continue
   command=shlex.split(e['Exec'])
   # Session desktop Exec field codes have no selected-file context.
   command=[a for a in command if not a.startswith('%')]
   if command:result.append({'name':e.get('Name',p.stem),'command':command})
  except (KeyError,ValueError,configparser.Error):continue
 return result
if __name__=='__main__':print(json.dumps(discover()))
