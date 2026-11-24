import QtQuick
import Quickshell
import Quickshell.Wayland

// The desktop is the face of the tube: a vector sunset (Landscape.qml) under
// the scanlines. niri puts it in the backdrop (see style.nix), so it stays
// still behind the workspaces in the overview.
PanelWindow {
    required property var modelData

    screen: modelData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.bg
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "retro-wallpaper"

    Landscape {
        anchors.fill: parent
    }

    Scanlines {
        anchors.fill: parent
        strength: 0.35
    }
}
