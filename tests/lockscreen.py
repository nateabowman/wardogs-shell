#!/usr/bin/env python3
"""Exercise production lock input and authentication lifecycle without locking a desktop."""
from pathlib import Path
import os, shutil, subprocess, tempfile
ROOT = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='wardogs-lock-test-') as folder:
    base = Path(folder)
    source = (ROOT/'shell/lock/Lock.qml').read_text()
    for line in ('import Quickshell\n','import Quickshell.Wayland\n','import Quickshell.Services.Pam\n','import qs.core\n','import qs.services\n'):
        source = source.replace(line, '')
    source = source.replace('Scope {','Item {',1).replace('WlSessionLock {','FixtureLock {').replace('WlSessionLockSurface {','FixtureSurface {').replace('PamContext {','FixturePam {').replace('SystemClock.Seconds','1').replace('PamResult.Success','0')
    source = source.replace('id: root','id: root\n    property alias testLock: lock\n    property alias testPam: pam\n    property alias testSurface: surface',1)
    source = source.replace('id: surface','id: surface\n            property alias testField: field',1)
    (base/'Lock.qml').write_text(source)
    (base/'FixtureLock.qml').write_text('import QtQuick\nItem { property bool locked: false; property bool secure: false }')
    (base/'FixtureSurface.qml').write_text('import QtQuick\nRectangle { width: 1000; height: 800; property var screen: null; visible: parent.locked }')
    (base/'FixturePam.qml').write_text('import QtQuick\nQtObject { property string config; property bool responseRequired: false; property bool startResult: true; property int starts: 0; property int aborts: 0; signal pamMessage(); signal completed(int result); signal error(); function start() { starts++; return startResult } function abort() { aborts++ } function respond(value) {} }')
    (base/'SystemClock.qml').write_text('import QtQuick\nItem { property int precision; property date date: new Date() }')
    theme = '''pragma Singleton
import QtQuick
QtObject {
 property bool stealth: false; property bool fullMotion: false; property bool ambientMotion: false
 property color base: "#101820"; property color panelSolid: "#101820"; property color border: "#555555"
 property color teal: "#00ffff"; property color tealDim: "#008888"; property color white: "white"
 property color red: "red"; property color muted: "#aaaaaa"; property color amber: "yellow"
 property string label: "sans-serif"; property string mono: "monospace"; property string glyphs: ""
 property int feedbackDuration: 0
 function t(a,b) { return a }
}'''
    for name, content in {
        'Theme':theme,
        'Assets':'pragma Singleton\nimport QtQuick\nQtObject { property string wallpaperSource: "" }',
        'Faction':'pragma Singleton\nimport QtQuick\nQtObject { property string name: "WARDOGS" }',
        'Shell':'''pragma Singleton
import QtQuick
QtObject { property bool locked: false; property bool lockSecure: false; signal lockRequested(); signal lockTestRequested(); signal denyPreviewRequested(); function close() {} function unlocked() {} function denied() {} }''',
        'Emblem':'import QtQuick\nItem {}',
        'StaticBurst':'import QtQuick\nItem {}',
        'Chamfer':'import QtQuick\nItem { property int cut; property bool tr; property bool bl; property color fillColor; property color strokeColor }',
        'Label':'import QtQuick\nText {}',
        'DecodeText':'import QtQuick\nText { property string target; text: target }',
    }.items():
        (base/(name+'.qml')).write_text(content)
    (base/'qmldir').write_text('\n'.join('singleton '+name+' 1.0 '+name+'.qml' for name in ('Theme','Assets','Faction','Shell')))
    (base/'tst_lock.qml').write_text('''import QtQuick
import QtTest
Item {
 width: 1000; height: 800
 Lock { id: lock }
 TestCase {
  name: "Lockscreen"; when: windowShown
  function init() { lock.release(true); lock.testLock.secure=false; lock.testPam.startResult=true; lock.engage(false); wait(1) }
  function cleanup() { lock.release(true) }
  function test_visible_focus() { verify(lock.testSurface.testField.activeFocus); keyClick(Qt.Key_A); compare(lock.credential,"a"); keyClick(Qt.Key_Escape); compare(lock.credential,"") }
  function test_click_restores_focus() { forceActiveFocus(); mouseClick(lock.testSurface,800,700); verify(lock.testSurface.testField.activeFocus) }
  function test_surface_reappears() { lock.testSurface.visible=false; forceActiveFocus(); lock.testSurface.visible=true; wait(1); verify(lock.testSurface.testField.activeFocus) }
  function test_monitor_change() { forceActiveFocus(); lock.testSurface.screen={name:"laptop"}; wait(1); verify(lock.testSurface.testField.activeFocus) }
  function test_failed_start_retry() { lock.testPam.startResult=false; lock.submit("test"); compare(lock.state,"denied"); compare(lock.secret,""); verify(lock.testLock.locked); lock.testPam.startResult=true; lock.submit("retry"); compare(lock.state,"checking"); lock.testPam.error(); compare(lock.state,"denied"); verify(lock.testSurface.testField.enabled) }
  function test_success() { lock.submit("test"); lock.testPam.completed(0); verify(!lock.testLock.locked); compare(lock.secret,""); compare(lock.credential,"") }
  function test_trial_release_ignores_late_auth() { lock.release(true); lock.testSeconds=30; lock.engage(true); lock.submit("test"); lock.release(false); lock.testPam.completed(1); compare(lock.state,"idle"); verify(!lock.testLock.locked) }
  function test_production_cannot_auto_release() { lock.testSeconds=30; lock.engage(false); lock.release(false); verify(lock.testLock.locked); compare(lock.testSeconds,0) }
 }
}''')
    env = {**os.environ,'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','QT_QPA_PLATFORMTHEME':'','QT_STYLE_OVERRIDE':'Fusion','DISPLAY':'','WAYLAND_DISPLAY':'','DBUS_SESSION_BUS_ADDRESS':'unix:path='+str(base/'none')}
    result = subprocess.run([shutil.which('qmltestrunner') or '/usr/lib/qt6/bin/qmltestrunner','-input',str(base),'-import',str(base)],env=env,text=True,capture_output=True,timeout=20)
    print(result.stdout+result.stderr)
    raise SystemExit(result.returncode)
