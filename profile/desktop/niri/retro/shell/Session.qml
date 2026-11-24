pragma Singleton

import QtQuick
import Quickshell

// Which overlays are open. Only one popup is open at a time.
Singleton {
    id: root

    property string popup: "" // "launcher", "control", "power" or ""
    property bool locked: false
    property bool dnd: false

    function toggle(name) {
        popup = popup === name ? "" : name;
    }

    function close() {
        popup = "";
    }

    function lock() {
        popup = "";
        locked = true;
    }
}
