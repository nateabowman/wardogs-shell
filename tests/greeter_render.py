#!/usr/bin/env python3
"""Capture production greeter layout in authenticated-action-disabled offscreen mode."""
from pathlib import Path
import os,subprocess,shutil,tempfile,json,re
ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'docs/screenshots';OUT.mkdir(exist_ok=True)
for width,height,scale in [(1280,720,1),(1920,1080,1),(1280,720,1.5),(1920,1080,1.5)]:
 with tempfile.TemporaryDirectory(prefix='wardogs-greeter-layout-') as folder:
  base=Path(folder);g=base/'greeter';shutil.copytree(ROOT/'greeter',g)
  shutil.copy(ROOT/'shell/assets/battlefield.png',g);shutil.copy(ROOT/'shell/assets/fonts/BarlowCondensed-SemiBold.ttf',g)
  runtime=base/'runtime';runtime.mkdir(mode=0o700)
  text=(g/'shell.qml').read_text();text=text.replace(' PanelWindow {',' FloatingWindow {').replace(' model:Quickshell.screens',' model:[{}]').replace(' screen:modelData','')
  text=re.sub(r'^ anchors \{top:true;bottom:true;left:true;right:true\}\n','',text,flags=re.M)
  text=re.sub(r'^ (?:exclusionMode:|WlrLayershell\.)[^\n]+\n','',text,flags=re.M)
  text=text.replace(' implicitWidth:1280;implicitHeight:800',f' width:{int(width/scale)};height:{int(height/scale)}')
  output=OUT/f'greeter-{width}-{scale}.png'
  text=text.replace(' id:window',f''' Item {{id:captureBody;parent:window.contentItem;anchors.fill:parent}}
 Timer {{interval:1200;running:true;onTriggered:{{var children=[];for(var child of window.contentItem.children)children.push(child);for(var child of children)if(child!==captureBody)child.parent=captureBody;captureBody.grabToImage(result=>{{result.saveToFile({json.dumps(str(output))});Qt.quit()}},Qt.size({width},{height}))}}}}
 id:window''')
  (g/'shell.qml').write_text(text)
  env={**os.environ,'WARDOGS_PREVIEW':'1','QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','QT_QPA_PLATFORMTHEME':'generic','XDG_RUNTIME_DIR':str(runtime),'QT_SCALE_FACTOR':'1','DBUS_SESSION_BUS_ADDRESS':'unix:path='+str(base/'none'),'DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+str(base/'none'),'XDG_CONFIG_HOME':str(base/'config')}
  try:r=subprocess.run(['/usr/bin/qs','-p',str(g),'--no-color'],env=env,text=True,capture_output=True,timeout=10)
  except subprocess.TimeoutExpired as e:
   print(e.stdout,e.stderr);raise
  log=r.stdout+r.stderr;(OUT/f'greeter-{width}-{scale}.log').write_text(log)
  assert r.returncode==0 and output.exists() and not any(s in log for s in ['Failed to load configuration','ReferenceError:','TypeError:','Binding loop detected']),log[-2500:]
  print('PASS greeter',width,height,'scale',scale)
