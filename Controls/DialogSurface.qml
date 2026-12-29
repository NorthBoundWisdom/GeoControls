import QtQuick
import GeoControls 1.0

Item {
    id: surface
    property int cornerRadius: Fonts.size10

    Repeater {
        model: 2
        Rectangle {
            required property int index
            readonly property int spread: index === 0 ? 6 : 3
            anchors.fill: parent
            anchors.margins: -spread
            radius: surface.cornerRadius + spread
            color: Qt.alpha("#000000", (Theme.dark ? 0.09 : 0.04) * (index + 1))
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: surface.cornerRadius
        color: Theme.popupSurfaceColor
    }
    Rectangle {
        anchors.fill: parent
        radius: surface.cornerRadius
        color: "transparent"
        border.width: 1
        border.color: Theme.dark ? Qt.alpha("#ffffff", 0.14) : Qt.alpha("#000000", 0.14)
    }
}
