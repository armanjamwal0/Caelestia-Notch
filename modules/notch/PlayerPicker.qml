pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

RowLayout {
    id: root
    required property var sources
    required property var current
    required property bool pinned
    signal selected(var source)
    spacing: Tokens.spacing.extraSmall

    function cycle(step) {
        const count = sources.length;
        if (count > 0)
            selected(sources[(sources.indexOf(current) + count + step) % count]);
    }

    IconButton {
        Layout.preferredWidth: 36
        Layout.maximumWidth: 36
        clip: true
        icon: "chevron_left"
        padding: Tokens.padding.small
        enabled: root.sources.length > 1
        onClicked: root.cycle(-1)
    }
    Text {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        text: Players.getIdentity(root.current)
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        color: Colours.palette.onSurface
        font: Tokens.font.label.large
    }
    IconButton {
        Layout.preferredWidth: 36
        Layout.maximumWidth: 36
        clip: true
        icon: "chevron_right"
        padding: Tokens.padding.small
        enabled: root.sources.length > 1
        onClicked: root.cycle(1)
    }
    ActionButton {
        text: qsTr("Auto")
        selected: !root.pinned
        onClicked: root.selected(null)
    }
}
