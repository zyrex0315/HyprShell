import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell.Widgets
import "../../config"
import "../../services"
import "../../components"

ColumnLayout {
    id: root

    width: Config.popouts.width
    spacing: 10
    focus: true

    readonly property bool needsKeyboard: true

    Keys.onPressed: event => {
        if (!root.canStep)
            return;
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
            root.step(event.key === Qt.Key_Left ? -1 : 1);
            event.accepted = true;
        }
    }

    Component.onCompleted: root.forceActiveFocus()

    readonly property string directory: {
        const path = Wallpaper.currentPath;
        const slash = path.lastIndexOf("/");
        return slash > 0 ? path.slice(0, slash) : "";
    }
    readonly property int index: {
        for (let i = 0; i < wallpapers.count; i++) {
            if (wallpapers.get(i, "filePath") === Wallpaper.currentPath)
                return i;
        }
        return -1;
    }
    readonly property int carouselIndex: index >= 0 ? index : 0
    readonly property bool canStep: wallpapers.count > 0 && (wallpapers.count > 1 || index < 0)

    function pathAt(offset: int): string {
        const count = wallpapers.count;
        if (count < 1)
            return "";
        return wallpapers.get((carouselIndex + offset + count) % count, "filePath");
    }

    function step(direction: int): void {
        const count = wallpapers.count;
        if (count < 1)
            return;
        const next = index < 0 ? (direction > 0 ? 0 : count - 1) : (index + direction + count) % count;
        Wallpaper.set(wallpapers.get(next, "filePath"));
    }

    FolderListModel {
        id: wallpapers

        folder: root.directory ? Qt.resolvedUrl(`file://${root.directory}`) : ""
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.bmp", "*.gif"]
        showDirs: false
        showFiles: true
        caseSensitive: false
    }

    SectionLabel {
        text: "Wallpaper"
    }

    ClippingRectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 190
        radius: Config.radius
        color: Theme.containerHighest

        RowLayout {
            anchors.fill: parent
            anchors.margins: 7
            spacing: 6

            Repeater {
                model: [-1, 0, 1]

                delegate: ClippingRectangle {
                    id: card

                    required property int modelData

                    readonly property bool selected: modelData === 0
                    readonly property string imagePath: selected ? Wallpaper.imageSource : root.pathAt(modelData)

                    Layout.fillWidth: selected
                    Layout.preferredWidth: selected ? 0 : 62
                    Layout.fillHeight: selected
                    Layout.preferredHeight: selected ? 0 : 132
                    radius: selected ? Config.radius / 2 : Config.radius / 3
                    color: Theme.containerHighest
                    visible: selected || wallpapers.count > 1
                    opacity: selected ? 1 : 0.72

                    Image {
                        id: thumbnail

                        anchors.fill: parent
                        source: card.imagePath
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: card.selected ? "transparent" : Colours.alpha(Colours.surface, 0.24)
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: card.selected ? 38 : 28
                        color: Colours.alpha(Colours.surface, card.selected ? 0.82 : 0.7)

                        StyledText {
                            anchors.fill: parent
                            anchors.leftMargin: card.selected ? 12 : 4
                            anchors.rightMargin: card.selected ? 12 : 4
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: card.selected ? Text.AlignLeft : Text.AlignHCenter
                            elide: Text.ElideMiddle
                            text: card.selected
                                ? (root.index >= 0 ? wallpapers.get(root.index, "fileName") : Wallpaper.currentPath.split("/").pop())
                                : (card.modelData < 0 ? "‹" : "›")
                            font.weight: Font.DemiBold
                            font.pixelSize: card.selected ? Config.fontSize : Config.fontSize + 2
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        property real startX: 0
                        enabled: root.canStep

                        onPressed: mouse => startX = mouse.x
                        onReleased: mouse => {
                            if (!card.selected) {
                                Wallpaper.set(root.pathAt(card.modelData));
                                return;
                            }
                            const delta = mouse.x - startX;
                            if (Math.abs(delta) > 36)
                                root.step(delta < 0 ? 1 : -1);
                        }
                    }
                }
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: wallpapers.count < 1
            text: "wallpaper"
            color: Colours.surfaceVariantText
            font.pixelSize: Config.iconSize + 12
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        IconButton {
            icon: "chevron_left"
            disabled: !root.canStep
            onClicked: root.step(-1)
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.index >= 0 ? `${String(root.index + 1).padStart(2, "0")} / ${String(wallpapers.count).padStart(2, "0")}` : `— / ${String(wallpapers.count).padStart(2, "0")}`
                font.family: Config.fontFamilyMono
                font.pixelSize: Config.fontSize - 1
                color: Colours.surfaceVariantText
            }
            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "KEYBOARD ← → · SWIPE"
                font.pixelSize: Config.fontSize - 2
                color: Colours.outline
            }
        }

        IconButton {
            icon: "chevron_right"
            checked: true
            disabled: !root.canStep
            onClicked: root.step(1)
        }
    }

    StyledText {
        Layout.fillWidth: true
        visible: wallpapers.count === 0
        text: "No images beside the current wallpaper."
        color: Colours.surfaceVariantText
        wrapMode: Text.Wrap
    }
}
