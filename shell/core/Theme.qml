pragma Singleton
import Quickshell
import QtQuick
import Quickshell.Services.UPower
import qs.services

// Single source for colours, fonts and sizes. `stealth` swaps the whole shell to a
// plain, neutral work look: no Tactical wording, art, glyphs or cut corners.
Singleton {
    readonly property bool stealth: Assets.stealth
    function t(themed, plain) { return stealth ? plain : themed }

    readonly property color teal: stealth ? "#6ea8dc" : Faction.accent       // accent
    readonly property color tealDim: stealth ? "#3d5f80" : Qt.darker(Faction.accent, 1.8)
    readonly property color white: stealth ? "#f2f4f6" : "#f5f6f7"
    readonly property color text: stealth ? "#d9dde2" : "#d4d8dd"
    readonly property color muted: stealth ? "#98a1ab" : "#929aa3"
    readonly property color faint: stealth ? "#3b424b" : "#353c44"
    readonly property color steel: stealth ? "#262b32" : "#242a31"
    readonly property color base: stealth ? "#1c2026" : "#11151a"
    readonly property color amber: "#ffb347"
    readonly property color red: stealth ? "#e0645c" : "#ff5a4f"

    readonly property color panel: stealth ? Qt.rgba(0.110, 0.125, 0.149, 0.97) : Qt.rgba(0.075, 0.090, 0.110, 0.96)
    readonly property color panelSolid: stealth ? Qt.rgba(0.125, 0.141, 0.165, 0.99) : Qt.rgba(0.075, 0.090, 0.110, 0.99)
    readonly property color line: stealth ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.16)
    readonly property color fill: stealth ? Qt.rgba(0.431, 0.659, 0.863, 0.16) : Qt.rgba(teal.r, teal.g, teal.b, 0.16)

    readonly property var families: Qt.fontFamilies()
    readonly property string plainFont: families.indexOf("Adwaita Sans") >= 0 ? "Adwaita Sans" : "Noto Sans"
    readonly property string label: stealth ? plainFont : "Barlow Condensed"
    readonly property string glyphs: ""    // Tactical script, decoration only
    readonly property string mono: stealth ? plainFont : (families.indexOf("Share Tech Mono") >= 0 ? "Share Tech Mono" : "monospace")
    readonly property string icons: "MesloLGS Nerd Font Mono"
    readonly property real spacing: stealth ? 0 : 1.2

    readonly property int barHeight: Math.round(34 * textScale)
    readonly property int cut: 3
    readonly property color surface: stealth ? "#20242a" : "#181d23"
    readonly property color surfaceRaised: steel
    readonly property color border: faint
    readonly property color textPrimary: white
    readonly property color textSecondary: muted
    readonly property color interaction: teal
    readonly property color interactionFill: fill
    readonly property color warning: amber
    readonly property color error: red
    readonly property color focusRing: teal
    readonly property int unit: 4
    readonly property real textScale: Preferences.appearance.textScale
    readonly property int bodySize: Math.round(14 * textScale)
    readonly property int secondarySize: Math.round(12 * textScale)
    readonly property int controlHeight: Math.round((Preferences.appearance.density === "compact" ? 32 : 36) * textScale)
    readonly property int feedbackDuration: Preferences.motion.mode === "disabled" ? 0 : 120
    readonly property int surfaceDuration: Preferences.motion.mode === "disabled" ? 0 : Preferences.motion.mode === "reduced" ? 80 : 220
    readonly property bool fullMotion: !stealth && Preferences.motion.mode === "full"
    readonly property bool ambientMotion: fullMotion && !UPower.onBattery && !stealth && Preferences.appearance.atmosphere === "Cinematic"
}
