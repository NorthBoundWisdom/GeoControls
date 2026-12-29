import QtQuick
import QtQuick.Controls.impl
import QtQuick.Controls 2.15
import QtQuick.Templates as T
import GeoControls 1.0

T.ToolButton {
    id: control

    property bool primary: false
    property bool selected: false
    property color iconTint: "transparent"
    property bool showSelectedIndicator: false
    property int defaultRadius: ControlState.radiusSmall
    readonly property bool marked: selected || checked
    readonly property color foreground: !enabled ? disabledColor : primary ? highlightedTextColor : marked ? highlightColor : textColor

    property int defaultHeight: Fonts.toolbarHeight
    property int defaultPadding: ControlState.borderThin

    property int iconSize: Fonts.iconButtonSize
    property string actionName: ""
    property string iconSource: ""
    property var parameter: null
    property string shortcutSequence: ""
    property bool handleInCpp: true
    property string displayName: ""
    property string tooltip: ""

    signal actionRequested(var parameter)

    property color textColor: Theme.buttonTextColor
    property color disabledColor: Qt.alpha(Theme.textColor, Theme.dark ? 0.30 : 0.28)
    property color highlightColor: Theme.highlightColor
    property color midlightColor: Theme.midlightColor
    property color hoveredColor: Theme.actionButtonHoveredColor
    property color pressedColor: Theme.actionButtonPressedColor
    property color borderColor: Theme.actionButtonBorderColor
    property color highlightedTextColor: Theme.highlightedTextColor
    font: Fonts.standardFont

    implicitHeight: display === AbstractButton.TextUnderIcon ? Math.max(defaultHeight, implicitContentHeight + topPadding + bottomPadding) : defaultHeight

    implicitWidth: display === AbstractButton.IconOnly ? implicitHeight : Math.max(implicitHeight, implicitContentWidth + leftPadding + rightPadding)
    padding: defaultPadding
    spacing: ControlState.iconGap
    leftPadding: display === AbstractButton.TextOnly || display === AbstractButton.TextBesideIcon ? Math.max(padding, Fonts.size8) : padding
    rightPadding: leftPadding
    hoverEnabled: true
    focusPolicy: Qt.NoFocus

    icon.width: iconSize
    icon.height: iconSize
    icon.source: iconSource
    text: displayName || actionName
    display: AbstractButton.IconOnly

    palette.buttonText: textColor
    palette.text: textColor

    icon.color: enabled && !primary && !marked && !down && iconTint.a > 0 ? iconTint : foreground

    contentItem: IconLabel {
        icon: control.icon
        text: control.text
        font: control.font
        color: control.foreground
        display: control.display
        spacing: control.spacing
        mirrored: control.mirrored
    }

    background: Rectangle {
        color: {
            if (!control.enabled)
                return "transparent"
            if (control.primary)
                return control.down ? Qt.darker(control.highlightColor, 1.15) : control.hovered ? Qt.lighter(control.highlightColor, 1.08) : control.highlightColor
            if (control.down)
                return control.pressedColor
            if (control.marked)
                return Qt.alpha(control.highlightColor, control.hovered ? 0.22 : 0.14)
            return control.hovered ? control.hoveredColor : "transparent"
        }
        border.color: control.visualFocus ? control.highlightColor : control.borderColor
        border.width: !control.enabled ? 0 : control.visualFocus ? ControlState.borderFocus : control.hovered && !control.primary ? ControlState.borderThin : 0
        radius: control.defaultRadius
        Behavior on color {
            enabled: control.enabled
            ColorAnimation {
                duration: ControlState.animationFast
            }
        }
        Rectangle {
            visible: control.enabled && control.showSelectedIndicator && control.marked
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * 0.65
            height: Fonts.size2
            radius: height / 2
            color: control.primary ? control.highlightedTextColor : control.highlightColor
        }
    }

    HoverHandler {
        id: hover
    }

    onClicked: {
        if (handleInCpp) {
            control.actionRequested(parameter)
        }
    }

    CustomToolTip {
        visible: hover.hovered && (control.tooltip.length > 0 || control.shortcutSequence.length > 0)
        delay: ToolTipConfig.longDelay
        text: control.tooltip + (control.shortcutSequence ? " (" + control.shortcutSequence + ")" : "")
    }
}
