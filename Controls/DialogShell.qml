import QtQuick 2.13
import QtQuick.Controls 2.13
import QtQuick.Layouts 1.15
import GeoControls 1.0

CustomPopup {
    id: root

    modal: true
    focus: true
    padding: 0
    closePolicy: Popup.NoAutoClose

    // Optional parent item injected by C++ via context property.
    // Must be declared to avoid ReferenceError when not provided.
    property var parentItem: null

    parent: parentItem || Overlay.overlay
    anchors.centerIn: parent

    property int unit: (typeof fontMetrics !== "undefined" && fontMetrics ? Fonts.standardFontMetrics.height : Fonts.size16)

    property string titleText: ""

    cornerRadius: Fonts.size10
    property int headerHeight: Math.max(44, Math.round(unit * 2.4))
    property int contentMargin: Fonts.size20
    property int topSpacerHeight: Fonts.size16
    property int bottomSpacerHeight: Fonts.size18
    property int footerTopMargin: Fonts.size12
    property int footerBottomMargin: Fonts.size14
    property int footerSpacing: Fonts.size10

    property bool showHeader: true
    property bool showCloseButton: true
    property bool showFooter: true
    property bool showFooterSeparator: true

    // Layout behavior for body area
    // - When `bodyFillHeight` is true, body expands to fill remaining space (good for scrollable content).
    // - When false, dialog height can shrink-wrap to `bodyItem.implicitHeight`.
    property bool bodyFillHeight: true
    // Optional fixed/preferred body height. Set to >=0 to override shrink-wrap behavior.
    property int bodyPreferredHeight: -1

    property Item bodyItem: null
    property Item footerItem: null

    signal closeRequested(string reason)

    function activateHostWindow() {
        if (parentItem && parentItem.window) {
            parentItem.window.raise()
            parentItem.window.requestActivate()
        }
    }

    function requestClose(reason) {
        closeRequested(reason || "")
        close()
    }

    function requestDialogFocus() {
        activateHostWindow()
        keyScope.forceActiveFocus(Qt.ActiveWindowFocusReason)
    }

    function openDialog() {
        activateHostWindow()
        open()
        requestDialogFocus()
        Qt.callLater(function () {
            requestDialogFocus()
        })
    }

    implicitHeight: dialogCol.implicitHeight

    Overlay.modal: Rectangle {
        color: Qt.alpha("#000000", Theme.dark ? 0.52 : 0.30)
    }

    background: DialogSurface {
        cornerRadius: root.cornerRadius
    }

    contentItem: Item {
        id: keyScope
        focus: true
        clip: true
        width: root.width
        height: root.height

        Keys.onEscapePressed: function (event) {
            root.requestClose("escape")
            event.accepted = true
        }

        ColumnLayout {
            id: dialogCol
            anchors.fill: parent
            spacing: 0

            DialogHeading {
                visible: root.showHeader
                Layout.fillWidth: true
                Layout.preferredHeight: root.headerHeight
                contentMargin: root.contentMargin
                title: root.titleText
                showCloseButton: root.showCloseButton
                onCloseRequested: root.requestClose("button")
            }

            Item {
                visible: root.topSpacerHeight > 0
                Layout.preferredHeight: root.topSpacerHeight
                Layout.fillWidth: true
            }

            Item {
                id: bodyHost
                Layout.fillWidth: true
                Layout.fillHeight: root.bodyFillHeight
                Layout.preferredHeight: root.bodyPreferredHeight >= 0 ? root.bodyPreferredHeight : (root.bodyItem ? root.bodyItem.implicitHeight : 0)
                Layout.leftMargin: root.contentMargin
                Layout.rightMargin: root.contentMargin
            }

            Item {
                visible: root.bottomSpacerHeight > 0
                Layout.preferredHeight: root.bottomSpacerHeight
                Layout.fillWidth: true
            }

            Rectangle {
                visible: root.showFooter && root.showFooterSeparator
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Qt.alpha(Theme.dividerColor, 0.55)
            }

            Item {
                id: footerHost
                visible: root.showFooter
                Layout.fillWidth: true
                Layout.preferredHeight: root.footerItem ? root.footerItem.implicitHeight : 0
                Layout.topMargin: root.footerTopMargin
                Layout.bottomMargin: root.footerBottomMargin
                Layout.leftMargin: root.contentMargin
                Layout.rightMargin: root.contentMargin
            }
        }
    }

    onBodyItemChanged: {
        if (!bodyItem) {
            return
        }
        bodyItem.parent = bodyHost
        if (bodyItem.anchors) {
            bodyItem.anchors.fill = bodyHost
        }
    }

    onFooterItemChanged: {
        if (!footerItem) {
            return
        }
        footerItem.parent = footerHost
        if (footerItem.anchors) {
            footerItem.anchors.fill = footerHost
        }
    }

    onOpened: {
        requestDialogFocus()
    }
}
