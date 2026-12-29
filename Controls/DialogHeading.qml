import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import GeoControls 1.0

Item {
    id: heading
    property alias title: label.text
    property alias showCloseButton: closeButton.visible
    property int contentMargin: Fonts.size20
    signal closeRequested
    implicitHeight: Math.max(44, Math.round(Fonts.standardFontMetrics.height * 2.4))
    implicitWidth: label.implicitWidth + contentMargin + 48

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: heading.contentMargin
        anchors.rightMargin: Fonts.size10
        CustomLabel {
            id: label
            Layout.fillWidth: true
            elide: Text.ElideRight
            font: Fonts.makeScaledFont(Fonts.makeBoldFont(Fonts.standardFont), 1.06)
        }
        CustomToolButton {
            id: closeButton
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            defaultRadius: ControlState.radiusSmall
            handleInCpp: false
            iconSource: "qrc:/GeoControls/icons/Close.svg"
            iconSize: Fonts.size16
            textColor: Theme.textColor
            Accessible.name: qsTr("Close")
            onClicked: heading.closeRequested()
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 2
        height: 1
        color: Qt.alpha(Theme.dividerColor, 0.55)
    }
}
