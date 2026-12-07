//@ pragma UseQApplication
import QtQuick
import Quickshell
import "bar"
import "wallpaper"
import "panels"
import "overlay"
import "lock"
import "taskbar"
import "faction"
import "hud"
import qs.core
import qs.services

ShellRoot {
    FontLoader { source: "assets/fonts/BarlowCondensed-SemiBold.ttf" }
    Component.onCompleted: { Sounds.init(); Faction.begin() }

    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Wallpaper { screen: perScreen.modelData }
            Hud { screen: perScreen.modelData }
            Bar { screen: perScreen.modelData; visible:Theme.stealth && !Shell.locked && !Faction.active }
            Taskbar { screen: perScreen.modelData }

            FactionSelection { screen: perScreen.modelData }

        }
    }
    HudTip { }
    Launcher { }
    WorkLauncher { }
    Directives { }
    Osd { }
    NotifPopups { }
    NotifHistory { }
    Control { }
    Diagnostics { }
    Settings { }
    WindowMenu { }
    TaskPreview { }
    Snap { }
    Overview { }
    Calendar { }
    Switcher { }
    Idle { }
    Lock { }
}
