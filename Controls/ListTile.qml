pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.impl
import QtQuick.Layouts 1.15
import GeoControls 1.0

Rectangle {
    id: control

    property string title: ""
    property string subtitle: ""
    property string iconSource: ""
    property color iconColor: control.enabled ? Theme.textColor : Theme.disabledTextColor
    property bool showDivider: true
    property bool alternating: false
    property int rowIndex: -1
    property var trailingTags: []
    property bool selected: ListView.isCurrentItem
    readonly property bool marked: selected || checked
    property bool showCheckBox: false
    property bool checkable: false
    property bool checked: false
    property bool hovered: mouseArea.containsMouse
    property bool showDisclosure: false

    signal clicked

    implicitWidth: tileLayout.implicitWidth + Fonts.size20
    implicitHeight: Math.max(tileLayout.implicitHeight + Fonts.size12, Fonts.size40)
    radius: ControlState.radiusMedium
    color: {
        if (mouseArea.pressed)
            return Qt.alpha(Theme.highlightColor, Theme.dark ? 0.36 : 0.22)
        if (marked)
            return Qt.alpha(Theme.highlightColor, Theme.dark ? 0.28 : 0.16)
        if (hovered)
            return Qt.alpha(Theme.textColor, Theme.dark ? 0.08 : 0.05)
        if (alternating && rowIndex % 2 === 1)
            return Qt.alpha(Theme.textColor, Theme.dark ? 0.03 : 0.025)
        return "transparent"
    }
    Behavior on color {
        ColorAnimation {
            duration: ControlState.animationFast
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(0, parent.width - Fonts.size20)
        height: ControlState.borderThin
        visible: control.showDivider && !control.marked && !control.hovered && !mouseArea.pressed
        color: Qt.alpha(Theme.dividerColor, Theme.dark ? 0.55 : 0.70)
    }
    Rectangle {
        visible: control.marked
        anchors.verticalCenter: parent.verticalCenter
        width: Fonts.size3
        height: parent.height * 0.6
        radius: width / 2
        color: Theme.highlightColor
    }
    border.color: Theme.highlightColor
    border.width: activeFocus ? ControlState.borderFocus : 0
    opacity: control.enabled ? 1.0 : 0.65
    activeFocusOnTab: true

    RowLayout {
        id: tileLayout
        anchors.fill: parent
        anchors.leftMargin: Fonts.size10
        anchors.rightMargin: Fonts.size10
        spacing: Fonts.size10

        Loader {
            active: control.showCheckBox
            visible: active
            sourceComponent: CustomCheckBox {
                checked: control.marked
                focusPolicy: Qt.NoFocus
            }
        }

        IconImage {
            color: control.iconColor
            visible: control.iconSource.length > 0
            source: control.iconSource
            sourceSize.width: Fonts.iconSize
            sourceSize.height: Fonts.iconSize
            Layout.preferredWidth: visible ? Fonts.iconSize : 0
            Layout.preferredHeight: Fonts.iconSize
            fillMode: Image.PreserveAspectFit
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Fonts.size2

            CustomLabel {
                Layout.fillWidth: true
                text: control.title
                elide: Text.ElideRight
                font: control.selected ? Fonts.makeBoldFont(Fonts.standardFont) : Fonts.standardFont
            }

            CustomLabel {
                visible: control.subtitle.length > 0
                Layout.fillWidth: true
                text: control.subtitle
                color: Theme.placeholderTextColor
                font: Fonts.annotationFont
                elide: Text.ElideRight
            }
        }

        Row {
            visible: tags.count > 0
            spacing: Fonts.size4
            Layout.maximumWidth: tileLayout.width * 0.5
            clip: true

            Repeater {
                id: tags
                model: control.trailingTags.filter(tag => typeof tag === "string" && tag.trim().length > 0)
                Rectangle {
                    required property string modelData
                    width: label.implicitWidth + Fonts.size12
                    height: label.implicitHeight + Fonts.size4
                    radius: ControlState.radiusSmall
                    color: Qt.alpha(Theme.textColor, Theme.dark ? 0.09 : 0.06)
                    border.width: ControlState.borderThin
                    border.color: Qt.alpha(Theme.midColor, 0.55)
                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: parent.modelData
                        textFormat: Text.PlainText
                        font: Fonts.annotationFont
                        color: Theme.dark ? Qt.alpha(Theme.textColor, 0.88) : Theme.textColor
                    }
                }
            }
        }

        CustomLabel {
            visible: control.showDisclosure
            text: ">"
            color: Theme.placeholderTextColor
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        enabled: control.enabled
        onClicked: {
            control.forceActiveFocus()
            if (control.checkable)
                control.checked = !control.checked
            control.clicked()
        }
    }
}
