import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../services"
import "../../components"

ColumnLayout {
    id: root

    property string selectedId: ""
    readonly property var selected: PhoneConnect.devices.find(device => device.id === selectedId) ?? PhoneConnect.devices[0] ?? null

    width: Config.popouts.width
    spacing: 6

    onSelectedChanged: {
        if (selected)
            selectedId = selected.id;
    }

    SectionLabel {
        text: "Phone connect"

        IconButton {
            icon: "refresh"
            checked: PhoneConnect.refreshing || PhoneConnect.busy
            size: 26
            iconSize: Config.iconSize - 5
            onClicked: PhoneConnect.discover()
        }
    }

    StyledText {
        Layout.fillWidth: true
        visible: !PhoneConnect.available && PhoneConnect.error === ""
        text: "Checking KDE Connect…"
        color: Colours.surfaceVariantText
        wrapMode: Text.Wrap
    }

    StyledText {
        Layout.fillWidth: true
        visible: !PhoneConnect.available && PhoneConnect.error !== ""
        text: PhoneConnect.error
        color: Colours.surfaceVariantText
        wrapMode: Text.Wrap
    }

    StyledText {
        Layout.fillWidth: true
        visible: PhoneConnect.available && PhoneConnect.devices.length === 0
        text: "No paired phones. Open KDE Connect on both devices, pair them on the same network, then refresh."
        color: Colours.surfaceVariantText
        wrapMode: Text.Wrap
    }

    ListView {
        id: devices

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(Config.popouts.listHeight, contentHeight)
        visible: PhoneConnect.devices.length > 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: PhoneConnect.devices
        spacing: 2

        delegate: ListItem {
            required property var modelData

            width: devices.width
            icon: "smartphone"
            title: modelData.name
            subtitle: modelData.reachable ? `${modelData.paired ? "Paired" : "Available"} · ${modelData.address || modelData.transport || "online"}` : modelData.paired ? "Paired · offline" : "Available · offline"
            active: root.selected?.id === modelData.id
            onClicked: root.selectedId = modelData.id
        }
    }

    SectionLabel {
        visible: root.selected !== null
        text: root.selected?.name ?? ""
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null
        enabled: !PhoneConnect.busy
        icon: "settings_phone"
        title: "Open KDE Connect"
        subtitle: "Files, SMS, notifications and enabled plugins"
        onClicked: PhoneConnect.openKdeConnect(root.selected?.id ?? "")
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null && !(root.selected?.paired ?? false)
        enabled: !PhoneConnect.busy && (root.selected?.reachable ?? false)
        icon: "link"
        title: "Request pairing"
        subtitle: "Accept the request on the phone"
        onClicked: PhoneConnect.requestPair(root.selected?.id ?? "")
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null
        enabled: !PhoneConnect.mirroring && !PhoneConnect.busy
        icon: "screen_share"
        title: PhoneConnect.mirroring ? "scrcpy is running" : "Mirror phone over USB"
        subtitle: "USB only · authorize debugging · 1280 max · 60 fps"
        active: PhoneConnect.mirroring
        onClicked: PhoneConnect.launchMirror(root.selected)
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null
        enabled: !PhoneConnect.busy && (root.selected?.reachable ?? false)
        icon: "notifications_active"
        title: "Ping phone"
        subtitle: "Send a KDE Connect ping"
        onClicked: PhoneConnect.ping(root.selected?.id ?? "")
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null
        enabled: !PhoneConnect.busy && (root.selected?.reachable ?? false)
        icon: "ring_volume"
        title: "Ring phone"
        subtitle: "Find the paired phone"
        onClicked: PhoneConnect.ring(root.selected?.id ?? "")
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null
        enabled: !PhoneConnect.busy && (root.selected?.reachable ?? false)
        icon: "content_paste"
        title: "Send desktop clipboard"
        subtitle: "KDE Connect clipboard plugin"
        onClicked: PhoneConnect.sendClipboard(root.selected?.id ?? "")
    }

    ListItem {
        Layout.fillWidth: true
        visible: root.selected !== null
        enabled: !PhoneConnect.busy && (root.selected?.paired ?? false)
        icon: "link_off"
        title: "Unpair phone"
        onClicked: PhoneConnect.unpair(root.selected?.id ?? "")
    }

    StyledText {
        Layout.fillWidth: true
        visible: PhoneConnect.busy
        text: `${PhoneConnect.actionLabel}…`
        color: Colours.surfaceVariantText
    }

    StyledText {
        Layout.fillWidth: true
        visible: PhoneConnect.notice !== "" && !PhoneConnect.busy
        text: PhoneConnect.notice
        color: Colours.surfaceVariantText
        wrapMode: Text.Wrap
    }

    StyledText {
        Layout.fillWidth: true
        visible: PhoneConnect.error !== "" && PhoneConnect.available
        text: PhoneConnect.error
        color: Colours.surfaceVariantText
        wrapMode: Text.Wrap
    }
}
