#!/usr/bin/env python3
"""Verify installation upgrades and live routing in temporary XDG directories."""
from pathlib import Path
import tempfile,subprocess,os,json
ROOT=Path(__file__).resolve().parents[1];repair=ROOT.parent/'desktop-releases/tools/repair_wardogs_live.py'
with tempfile.TemporaryDirectory(prefix='wardogs-routing-') as temp:
 base=Path(temp);config=base/'config';state=base/'state';data=base/'data';bin_dir=base/'bin';bin_dir.mkdir()
 env={**os.environ,'XDG_CONFIG_HOME':str(config),'XDG_STATE_HOME':str(state),'XDG_DATA_HOME':str(data),'PATH':str(bin_dir)+':'+os.environ['PATH'],'WD_TEST_LOG':str(base/'calls')}
 qs=bin_dir/'qs';qs.write_text('#!/usr/bin/env python3\nimport os,sys,json\nwith open(os.environ["WD_TEST_LOG"],"a") as f:f.write(json.dumps(sys.argv[1:])+"\\n")\n');qs.chmod(0o755)
 old=config/'quickshell/overwatch/scripts/owctl';old.parent.mkdir(parents=True);old.write_text('#!/bin/bash\nexit 99\n');old.chmod(0o755)
 prefs=config/'wardogs/preferences.json';prefs.parent.mkdir(parents=True);prefs.write_text('{"version":1,"appearance":{"textScale":1.5},"launcher":{"favorites":["terminal.desktop"]}}')
 before=prefs.read_bytes()
 subprocess.run(['python3',str(repair),'--apply'],env=env,check=True,capture_output=True)
 assert prefs.read_bytes()==before,'Installation overwrote saved preferences'
 subprocess.run([str(old),'stealth','toggle'],env=env,check=True)
 subprocess.run([str(config/'quickshell/wardogs/scripts/wdctl'),'start'],env=env,check=True)
 calls=[json.loads(line) for line in (base/'calls').read_text().splitlines()]
 starts=[c for c in calls if '-d' in c]
 assert len(starts)==2 and all(c==['-c','wardogs','-n','-d'] for c in starts),starts
 assert ['-c','wardogs','ipc','call','shell','toggleStealth'] in calls
 assert ['-c','wardogs','ipc','call','shell','selectFaction'] in calls
 assert not any(c[:2]==['-c','overwatch'] and '-d' in c for c in calls)
 subprocess.run(['python3',str(repair),'--undo','--apply'],env=env,check=True,capture_output=True)
 assert not (state/'wardogs/live-routing').exists()
 assert subprocess.run([str(old),'launcher'],env=env).returncode==99
 subprocess.run(['python3',str(ROOT/'tools/install.py'),'uninstall','--apply'],env=env,check=True,capture_output=True)
 assert prefs.read_bytes()==before
 print('PASS: preferences preserved; routed shortcuts target WARDOGS; starts use no-duplicate flag; activation prompts; undo restores routing')
