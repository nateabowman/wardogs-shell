#!/usr/bin/env python3
"""Send real Qt autorepeat events through the production Join-button component."""
import os,shutil,tempfile
from pathlib import Path
os.environ.update(QT_QPA_PLATFORM='offscreen',QT_QUICK_BACKEND='software',QT_QPA_PLATFORMTHEME='')
from PySide6.QtCore import QEvent,Qt,QUrl
from PySide6.QtGui import QGuiApplication,QKeyEvent
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtTest import QTest
ROOT=Path(__file__).resolve().parents[1]
app=QGuiApplication([])
with tempfile.TemporaryDirectory(prefix='wardogs-repeat-') as folder:
 base=Path(folder);core=base/'qs/core';core.mkdir(parents=True)
 shutil.copy(ROOT/'shell/core/Button.qml',core)
 (core/'Theme.qml').write_text('''pragma Singleton
import QtQuick
QtObject {
 property int controlHeight:36;property int bodySize:14;property string plainFont:"sans-serif"
 property bool stealth:false;property color interactionFill:"#304050";property color surfaceRaised:"#202730"
 property color focusRing:"#6bb7ee";property color error:"#ed6c78";property color border:"#444444"
 property int feedbackDuration:0;property color textPrimary:"white"
}''')
 (core/'qmldir').write_text('module qs.core\nsingleton Theme 1.0 Theme.qml\nButton 1.0 Button.qml\n')
 file=base/'main.qml';file.write_text('''import QtQuick
import qs.core
Window {id:root;width:400;height:200;visible:true;property int attempts:0
 Button {objectName:"join";text:"JOIN VALKYRA";onClicked:root.attempts++}
}''')
 engine=QQmlApplicationEngine();engine.addImportPath(str(base));engine.load(QUrl.fromLocalFile(str(file)))
 assert engine.rootObjects(), 'Button did not load'
 window=engine.rootObjects()[0];button=window.findChild(__import__('PySide6.QtCore',fromlist=['QObject']).QObject,'join');button.forceActiveFocus();app.processEvents()
 def event(kind,key,repeat=False):app.sendEvent(window,QKeyEvent(kind,key,Qt.NoModifier,'',repeat,1));app.processEvents()
 for key in [Qt.Key_Space,Qt.Key_Return,Qt.Key_Enter]:
  before=window.property('attempts');event(QEvent.KeyPress,key);assert window.property('attempts')==before+1
  for _ in range(100):event(QEvent.KeyPress,key,True)
  assert window.property('attempts')==before+1, 'Held key admitted extra attempts'
  event(QEvent.KeyRelease,key);event(QEvent.KeyPress,key);event(QEvent.KeyRelease,key)
  assert window.property('attempts')==before+2
 print('PASS: Space, Return and Enter ignore 100 autorepeat events and count separate activations')
 engine.deleteLater();app.processEvents()
