#!/usr/bin/env python3
"""Exercise production faction controller and admission logic in QtTest."""
import os, shutil, subprocess, tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='wardogs-factions-') as temp:
 base=Path(temp); services=base/'qs/services';services.mkdir(parents=True)
 source=(ROOT/'shell/services/Faction.qml').read_text().replace('import Quickshell\n','import qs.services\n').replace('Singleton {','Item {')
 a=source.index(' function decorate()');b=source.index(' function begin()',a);source=source[:a]+source[b:]
 source=source.replace('import Quickshell.Io\n','')
 (services/'Faction.qml').write_text(source)
 shutil.copy(ROOT/'shell/services/FactionLogic.js',services)
 (services/'Preferences.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject {property bool ready:true;property var values:({faction:{selected:"green"}});function set(section,key,value){var next=JSON.parse(JSON.stringify(values));next[section][key]=value;values=next;return true}}')
 (services/'Shell.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject {function close(){} function fx(name){}}')
 (services/'qmldir').write_text('module qs.services\nsingleton Faction 1.0 Faction.qml\nsingleton Preferences 1.0 Preferences.qml\nsingleton Shell 1.0 Shell.qml\n')
 (base/'tst_factions.qml').write_text('''import QtQuick
import QtTest
import qs.services
import "qs/services/FactionLogic.js" as Logic
Item {
 TestCase {
  name:"FactionAdmission";when:windowShown
  function init(){Faction.begin()}
  function test_blue(){verify(Faction.active);verify(Faction.join("blue"));compare(Faction.selected,"blue");verify(!Faction.active);verify(!Faction.join("red"))}
  function test_random_bounds(){compare(Logic.threshold(15,45,0),15);compare(Logic.threshold(15,45,0.999999),45);compare(Logic.threshold(50,100,0),50);compare(Logic.threshold(50,100,0.999999),100);for(var i=0;i<200;i++){Faction.begin();verify(Faction.redThreshold>=15 && Faction.redThreshold<=45);verify(Faction.greenThreshold>=50 && Faction.greenThreshold<=100)}}
  function test_thresholds_data(){return [{tag:"minimum",red:15,green:50},{tag:"maximum",red:45,green:100}]}
  function test_thresholds(data){
   Faction.redThreshold=data.red;Faction.greenThreshold=data.green
   for(var i=1;i<data.red;i++)verify(!Faction.join("red"))
   for(var j=1;j<data.green;j++)verify(!Faction.join("green"))
   compare(Faction.feedback,"Faction full · Attempt "+(data.green-1));compare(Faction.redAttempts,data.red-1);compare(Faction.greenAttempts,data.green-1)
   verify(Faction.join("red"));compare(Faction.selected,"red")
   Faction.begin();Faction.greenThreshold=data.green
   for(var k=1;k<data.green;k++)verify(!Faction.join("green"))
   verify(Faction.join("green"));compare(Faction.selected,"green")
  }
  function test_session_reset(){Faction.join("red");Faction.join("green");Faction.begin();compare(Faction.redAttempts,0);compare(Faction.greenAttempts,0);verify(Faction.active)}
  function test_saved_never_bypasses(){Faction.join("blue");compare(Preferences.values.faction.selected,"blue");Faction.begin();verify(Faction.active)}
  function test_invalid(){verify(!Faction.join("yellow"));compare(Faction.redAttempts,0);compare(Faction.greenAttempts,0)}
 }
}''')
 env={**os.environ,'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','QT_QPA_PLATFORMTHEME':'','DISPLAY':'','WAYLAND_DISPLAY':''}
 r=subprocess.run(['/usr/lib/qt6/bin/qmltestrunner','-input',str(base),'-import',str(base)],env=env,capture_output=True,text=True,timeout=20)
 print(r.stdout+r.stderr);raise SystemExit(r.returncode)
