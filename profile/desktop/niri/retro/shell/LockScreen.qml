import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// Session lock: a login terminal checked against PAM.
Scope {
    id: root

    property string password: ""
    property string status: "" // "", "checking", "denied"
    property int attempts: 0

    function submit() {
        if (password === "" || pam.active)
            return;
        status = "checking";
        pam.start();
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            Session.lock();
        }
    }

    PamContext {
        id: pam

        config: "login"
        onPamMessage: {
            if (pam.responseRequired)
                pam.respond(root.password);
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) {
                root.status = "";
                root.attempts = 0;
                Session.locked = false;
            } else {
                root.status = "denied";
                root.attempts++;
            }
        }
    }

    WlSessionLock {
        locked: Session.locked

        WlSessionLockSurface {
            id: surface

            color: Theme.bg

            Scanlines {
                anchors.fill: parent
                strength: 0.35
            }

            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: Glow {
                    strength: 1.2
                }

                Column {
                    x: Math.round((parent.width - width) / 2)
                    y: Math.round((parent.height - height) / 2) - 40
                    spacing: 14

                    RText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        font.pixelSize: 160
                        color: Theme.hot
                    }

                    RText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "dddd dd MMMM yyyy")
                        caps: true
                        color: Theme.mid
                    }

                    Item {
                        width: 1
                        height: 50
                    }

                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 560
                        spacing: 8

                        RText {
                            text: Sys.host.toUpperCase() + " TERMINAL SYSTEM  //  SESSION LOCKED"
                            color: Theme.mid
                        }

                        Rectangle {
                            width: parent.width
                            height: 1
                            color: Theme.alpha(Theme.fg, 0.4)
                        }

                        Item {
                            width: 1
                            height: 6
                        }

                        RText {
                            text: "LOGIN:    " + (Quickshell.env("USER") ?? "")
                        }

                        Row {
                            RText {
                                text: "PASSWORD: " + "*".repeat(root.password.length)
                            }

                            Cursor {
                                anchors.verticalCenter: parent.verticalCenter
                                active: root.status !== "checking"
                            }
                        }

                        Item {
                            width: 1
                            height: 6
                        }

                        RText {
                            text: root.status === "checking" ? "VERIFYING ..." : root.status === "denied" ? "ACCESS DENIED  //  ATTEMPT " + root.attempts : ""
                            color: root.status === "denied" ? Theme.alert : Theme.fg
                            opacity: root.status === "denied" && !Theme.blink ? 0.3 : 1
                        }
                    }
                }

                RText {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottomMargin: 40
                    text: (Sys.hasBattery ? "BAT " + Theme.pad(Sys.batteryLevel * 100, 3) + "%" + (Sys.onAc ? " AC" : "") + "   " : "") + "KB " + Niri.layout.slice(0, 2).toUpperCase()
                    color: Theme.mid
                }
            }

            // Invisible field that collects keystrokes; the stars above echo it.
            TextInput {
                id: input

                width: 0
                height: 0
                opacity: 0
                focus: true
                echoMode: TextInput.Password
                onTextEdited: {
                    root.password = text;
                    if (root.status === "denied")
                        root.status = "";
                }
                onAccepted: root.submit()
                Keys.onEscapePressed: root.password = ""
                Component.onCompleted: forceActiveFocus()
            }

            // Typing replaces the field's text, so clearing the password is pushed in explicitly.
            Connections {
                target: root

                function onPasswordChanged() {
                    if (input.text !== root.password)
                        input.text = root.password;
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: input.forceActiveFocus()
            }
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
