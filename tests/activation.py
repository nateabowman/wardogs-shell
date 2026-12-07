#!/usr/bin/env python3
"""Verify the user's actual configuration migration in isolated XDG directories."""
from pathlib import Path
import tempfile,subprocess,os,json,shutil
ROOT=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='wardogs-activation-') as folder:
 base=Path(folder);config=base/'config';state=base/'state';data=base/'data'
 source=Path.home()/'.config/hypr'
 shutil.copytree(source,config/'hypr')
 prefs=config/'wardogs/preferences.json';prefs.parent.mkdir(parents=True);prefs.write_text('{"version":1,"appearance":{"stealth":true,"textScale":1.5},"faction":{"selected":"red"}}')
 before=prefs.read_bytes();rootbefore=(config/'hypr/hyprland.lua').read_bytes()
 env={**os.environ,'XDG_CONFIG_HOME':str(config),'XDG_STATE_HOME':str(state),'XDG_DATA_HOME':str(data)}
 subprocess.run(['python3',str(ROOT/'tools/activate_current.py'),'--apply','--no-restart'],env=env,check=True,capture_output=True)
 root=(config/'hypr/hyprland.lua').read_text();binds=(config/'hypr/config/binds.lua').read_text();auto=(config/'hypr/config/autostart.lua').read_text();stack=(config/'hypr/config/stacking.lua').read_text()
 assert 'require("wardogs.look")' in root and 'require("config.overwatch")' not in root and 'require("config.titlebars")' not in root
 assert 'require("config.monitors")' in root and 'require("config.inputs")' in root
 assert 'quickshell/overwatch/' not in binds+auto+stack
 assert 'shellCall .. "swap"' not in binds and 'noctalia' not in binds.lower()
 assert 'scripts/wdctl stealth' in stack and 'scripts/wdwin' in stack
 assert prefs.read_bytes()==before
 backups=list((state/'wardogs/activation-backups').glob('*/manifest.json'));assert len(backups)==1
 manifest=json.loads(backups[0].read_text());assert Path(manifest[str(config/'hypr/hyprland.lua')]).read_bytes()==rootbefore
 # A second migration retains current settings and does not duplicate imports.
 subprocess.run(['python3',str(ROOT/'tools/activate_current.py'),'--apply','--no-restart'],env=env,check=True,capture_output=True)
 assert (config/'hypr/hyprland.lua').read_text().count('require("wardogs.look")')==1
 assert prefs.read_bytes()==before
 print('PASS: real configuration migration keeps hardware settings and preferences, backs up files, removes external theme switching, and routes WARDOGS plus stealth idempotently')
