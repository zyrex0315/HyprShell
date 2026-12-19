import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../services"
import "../../components"
import "../../ui"

ColumnLayout {
    id: root

    readonly property bool needsKeyboard: true

    width: Config.popouts.width
    spacing: 8

    function persist(): void {
        save.stop();
        if (ShellState.note !== editor.text)
            ShellState.set("note", editor.text);
    }

    Component.onDestruction: persist()

    SectionLabel {
        text: "Important note"

        IconButton {
            icon: "delete"
            visible: ShellState.note !== ""
            size: 26
            iconSize: Config.iconSize - 5
            onClicked: ShellState.set("note", "")
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 220
        color: Tokens.surface
        border.width: 1
        border.color: Tokens.line2

        Flickable {
            id: scroll

            anchors.fill: parent
            anchors.margins: 12
            clip: true
            contentWidth: width
            contentHeight: Math.max(height, editor.contentHeight)
            boundsBehavior: Flickable.StopAtBounds

            TextEdit {
                id: editor

                width: scroll.width
                height: Math.max(scroll.height, contentHeight)
                text: ShellState.note
                color: Tokens.fg
                selectionColor: Tokens.accent
                selectedTextColor: Tokens.accentFg
                font.family: Tokens.display
                font.pixelSize: 14
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                persistentSelection: true
                onTextChanged: save.restart()
            }

            Text {
                visible: editor.text === ""
                text: "Write something important…"
                color: Tokens.mute
                font.family: Tokens.display
                font.pixelSize: 14
            }
        }
    }

    Lbl {
        text: "AUTO-SAVED LOCALLY"
        size: 9
    }

    Timer {
        id: save

        interval: 400
        onTriggered: root.persist()
    }
}
