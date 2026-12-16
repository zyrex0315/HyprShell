import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../services"
import "../../components"

ColumnLayout {
    id: root

    readonly property real ratio: (NightLight.maxTemp - NightLight.temperature) / (NightLight.maxTemp - NightLight.minTemp)

    width: Config.popouts.width
    spacing: 8

    ListItem {
        Layout.fillWidth: true
        icon: NightLight.enabled ? "nightlight" : "wb_sunny"
        title: "Night Light"
        subtitle: NightLight.enabled ? `Active · ${NightLight.temperature}K warm tint` : `Off · ${NightLight.temperature}K preset`
        active: NightLight.enabled
        onClicked: NightLight.toggle()

        Toggle {
            checked: NightLight.enabled
            onToggled: v => NightLight.setEnabled(v)
        }
    }

    SectionLabel {
        text: "Temperature"

        StyledText {
            text: `${NightLight.temperature}K`
            font.family: Config.fontFamilyMono
            font.pixelSize: Config.fontSize - 1
            color: Colours.surfaceVariantText
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        MaterialIcon {
            text: "wb_sunny"
            font.pixelSize: Config.iconSize - 3
            color: Colours.surfaceVariantText
        }

        Slider {
            Layout.fillWidth: true
            value: root.ratio
            wheelStep: 0.05
            onMoved: v => NightLight.setTemperature(NightLight.maxTemp - v * (NightLight.maxTemp - NightLight.minTemp))
        }

        MaterialIcon {
            text: "bedtime"
            font.pixelSize: Config.iconSize - 3
            color: NightLight.enabled ? Theme.accent : Colours.surfaceVariantText
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: [
                { label: "5000K", k: 5000 },
                { label: "4000K", k: 4000 },
                { label: "3200K", k: 3200 },
                { label: "2600K", k: 2600 }
            ]

            Chip {
                required property var modelData

                Layout.fillWidth: true
                text: modelData.label
                checked: NightLight.temperature === modelData.k
                onClicked: NightLight.setTemperature(modelData.k)
            }
        }
    }
}
