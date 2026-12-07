pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
Singleton {
    id: root
    property var conflicts: []
    property string message: ""
    function refresh() { if (!query.running) query.running=true }
    Process {
        id: query; command: ["hyprctl","binds","-j"]
        stdout: StdioCollector { onStreamFinished: {
            try {
                var rows=JSON.parse(text),seen={},duplicates=[]
                for (var row of rows) {
                    var key=String(row.modmask)+":"+row.key+":"+String(!!row.release)+":"+(row.submap || "")
                    if (seen[key] && seen[key]!==row.dispatcher+" "+row.arg) duplicates.push(row.key+" has conflicting bindings: "+seen[key]+" / "+row.dispatcher+" "+row.arg)
                    seen[key]=row.dispatcher+" "+row.arg
                }
                root.conflicts=duplicates; root.message=duplicates.length ? "Review conflicting bindings in your Hyprland configuration" : "No duplicate binding conflicts reported"
            } catch (error) { root.message="Shortcut information unavailable; requires hyprctl" }
        } }
    }
}
