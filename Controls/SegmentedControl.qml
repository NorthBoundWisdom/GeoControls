import QtQuick 2.15
import QtQuick.Layouts 1.15
import GeoControls 1.0

Rectangle {
    id: control

    property font font: Fonts.standardFont
    property var model: []
    property int currentIndex: 0

    // Layout & visual customization tokens
    property int trackPadding: 3
    property int segmentSpacing: 2
    property color indicatorColor: Theme.highlightColor
    property color indicatorBorderColor: "transparent"
    property color selectedTextColor: Theme.highlightedTextColor
    property color unselectedTextColor: Theme.placeholderTextColor
    property color hoveredTextColor: Theme.textColor
    property color hoverColor: Qt.alpha(Theme.textColor, Theme.dark ? 0.08 : 0.06)
    property color separatorColor: Theme.midColor
    property bool showSeparators: true
    property bool animateSelection: true

    signal activated(int index)

    readonly property int segmentCount: Array.isArray(control.model) ? control.model.length : 0
    readonly property int innerRadius: Math.max(2, Math.round(control.radius - control.border.width - control.trackPadding + 1))
    property int hoveredIndex: -1
    property bool _layoutReady: false
    property bool _animatingSelection: false

    onCurrentIndexChanged: {
        if (_layoutReady && animateSelection) {
            _animatingSelection = true
            animResetTimer.restart()
        }
    }

    Timer {
        id: animResetTimer
        interval: 190
        repeat: false
        onTriggered: control._animatingSelection = false
    }

    implicitWidth: segmentLayout.implicitWidth + (control.border.width + control.trackPadding) * 2
    implicitHeight: ControlState.minInputHeight
    radius: ControlState.radiusMedium
    color: Theme.baseColor
    border.color: Theme.midColor
    border.width: ControlState.borderThin
    clip: false

    Item {
        id: segmentTrack
        anchors.fill: parent
        anchors.margins: control.border.width + control.trackPadding

        readonly property Item activeItem: (control.currentIndex >= 0 && control.currentIndex < segmentRepeater.count) ? segmentRepeater.itemAt(control.currentIndex) : null

        onWidthChanged: {
            if (width > 0 && !control._layoutReady) {
                layoutReadyTimer.restart()
            }
        }

        Timer {
            id: layoutReadyTimer
            interval: 1
            repeat: false
            onTriggered: control._layoutReady = true
        }

        // Subtle vertical separators between adjacent unselected/unhovered segments
        Repeater {
            model: control.showSeparators ? Math.max(0, control.segmentCount - 1) : 0

            Rectangle {
                required property int index
                readonly property Item leftItem: segmentRepeater.itemAt(index)
                readonly property Item rightItem: segmentRepeater.itemAt(index + 1)
                readonly property bool adjacentToActive: (control.currentIndex === index) || (control.currentIndex === index + 1)
                readonly property bool adjacentToHover: (control.hoveredIndex === index) || (control.hoveredIndex === index + 1)

                visible: leftItem !== null && rightItem !== null
                x: leftItem && rightItem ? Math.round(leftItem.x + leftItem.width + (rightItem.x - (leftItem.x + leftItem.width)) / 2) : 0
                y: Math.round((segmentTrack.height - height) / 2)
                width: ControlState.borderThin
                height: Math.max(10, Math.round(segmentTrack.height * 0.48))
                radius: width / 2
                color: control.separatorColor
                opacity: (adjacentToActive || adjacentToHover) ? 0.0 : 0.72

                Behavior on opacity {
                    NumberAnimation {
                        duration: ControlState.animationFast
                    }
                }
            }
        }

        // Concentric rounded sliding active pill (never clips or pokes past outer rounded border)
        Rectangle {
            id: selectionPill
            visible: segmentTrack.activeItem !== null && width > 0
            x: segmentTrack.activeItem ? segmentTrack.activeItem.x : 0
            y: 0
            width: segmentTrack.activeItem ? segmentTrack.activeItem.width : 0
            height: segmentTrack.height
            radius: control.innerRadius
            color: control.indicatorColor
            border.color: control.indicatorBorderColor
            border.width: control.indicatorBorderColor.a > 0 ? ControlState.borderThin : 0

            Behavior on x {
                enabled: control.animateSelection && control._animatingSelection
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on width {
                enabled: control.animateSelection && control._animatingSelection
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            // Subtle top inner sheen for gentle tactile depth
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: Math.max(2, parent.radius * 0.6)
                anchors.rightMargin: Math.max(2, parent.radius * 0.6)
                anchors.topMargin: 1
                height: 1
                radius: 0.5
                color: "#FFFFFF"
                opacity: Theme.dark ? 0.16 : 0.28
            }
        }

        RowLayout {
            id: segmentLayout
            anchors.fill: parent
            spacing: control.segmentSpacing

            Repeater {
                id: segmentRepeater
                model: Array.isArray(control.model) ? control.model : []

                SegmentedButton {
                    required property int index
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitHeight: 1
                    font: control.font
                    text: String(modelData)
                    selected: control.currentIndex === index
                    useExternalIndicator: true
                    defaultRadius: control.innerRadius
                    selectedTextColor: control.selectedTextColor
                    unselectedTextColor: control.unselectedTextColor
                    hoveredTextColor: control.hoveredTextColor
                    hoveredFillColor: control.hoverColor

                    onHoveredChanged: {
                        if (hovered) {
                            control.hoveredIndex = index
                        } else if (control.hoveredIndex === index) {
                            control.hoveredIndex = -1
                        }
                    }

                    onClicked: {
                        if (control.currentIndex === index)
                            return
                        control.currentIndex = index
                        control.activated(index)
                    }
                }
            }
        }
    }
}
