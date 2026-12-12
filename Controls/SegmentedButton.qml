import QtQuick 2.15
import GeoControls 1.0

CustomButton {
    id: control

    property bool selected: false
    property bool useExternalIndicator: false
    property color selectedTextColor: Theme.highlightedTextColor
    property color unselectedTextColor: Theme.placeholderTextColor
    property color hoveredTextColor: Theme.textColor
    property color hoveredFillColor: Qt.alpha(Theme.textColor, Theme.dark ? 0.08 : 0.06)
    property color pressedFillColor: Qt.alpha(Theme.textColor, Theme.dark ? 0.14 : 0.10)

    buttonColor: (!control.useExternalIndicator && control.selected) ? Theme.highlightColor : "transparent"
    hoveredColor: control.selected ? (control.useExternalIndicator ? "transparent" : Theme.highlightColor) : control.hoveredFillColor
    pressedColor: control.selected ? (control.useExternalIndicator ? "transparent" : Theme.highlightColor) : control.pressedFillColor
    buttonTextColor: control.selected ? control.selectedTextColor : (control.hovered ? control.hoveredTextColor : control.unselectedTextColor)
    highlightedTextColor: control.selected ? control.selectedTextColor : control.hoveredTextColor
    disabledColor: Theme.buttonDisabledColor
    midColor: "transparent"
    darkColor: control.selected ? Theme.highlightColor : Theme.midColor
    defaultHeight: ControlState.minInputHeight
    defaultPadding: Fonts.size6
    defaultRadius: ControlState.radiusMedium
    borderWidth: 0
    topPadding: 0
    bottomPadding: 0
    leftPadding: defaultPadding
    rightPadding: defaultPadding
    hoverEnabled: true

    HoverHandler {
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    contentItem: Item {
        implicitWidth: label.implicitWidth
        implicitHeight: label.implicitHeight

        Text {
            id: label
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            text: control.text
            font.family: control.font.family
            font.pixelSize: control.font.pixelSize
            font.weight: control.selected ? Font.DemiBold : Font.Medium
            color: !control.enabled ? control.disabledTextColor : (control.selected ? control.selectedTextColor : ((control.hovered || control.pressed) ? control.hoveredTextColor : control.unselectedTextColor))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: control.textElideMode

            Behavior on color {
                ColorAnimation {
                    duration: ControlState.animationFast
                }
            }
        }
    }
}
