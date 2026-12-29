import QtQuick
import QtQuick.Controls
import GeoControls 1.0

CustomTextField {
    id: control

    alignRightWhenFocused: false
    showEmptyIndicator: false
    showClipIndicator: false
    useCustomCommitHandling: false
    defaultRadius: ControlState.radiusMedium
    defaultHeight: Math.max(ControlState.minInputHeight, Fonts.size30)
    rightPadding: padding + (clearButton.visible ? clearButton.width : 0)

    CustomToolButton {
        id: clearButton
        anchors.right: parent.right
        anchors.rightMargin: Fonts.size2
        anchors.verticalCenter: parent.verticalCenter
        visible: control.text.length > 0 && !control.readOnly
        width: height
        height: Math.min(Fonts.size24, control.height - Fonts.size4)
        display: AbstractButton.TextOnly
        leftPadding: 0
        rightPadding: 0
        text: "×"
        Accessible.name: qsTr("Clear search")
        onClicked: {
            control.clear()
            control.forceActiveFocus()
        }
    }
}
