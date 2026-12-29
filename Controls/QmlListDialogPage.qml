import QtQuick 2.13
import QtQuick.Controls 2.13
import QtQuick.Layouts 1.15
import GeoControls 1.0

DialogShell {
    id: root
    objectName: "QmlListDialogPage"

    // Unified sizing based on current font metrics
    width: Math.max(Fonts.size300, unit * Fonts.size18)
    height: Math.max(Fonts.size300, unit * Fonts.size18)

    // Properties set by C++ - these will be overridden by context properties
    property string dialogTitle: "Select Item"
    property var dialogItems: []
    property bool allowMultipleSelection: false

    // Internal state
    property var selectedItems: []
    property var selectedIndices: []

    // Signals for different selection modes
    signal itemSelected(string item, int index)
    signal itemsSelected(var items, var indices)
    signal cancelled

    titleText: dialogTitle

    onCloseRequested: root.cancelled()

    function requestInitialFocus() {
        root.requestDialogFocus()
        itemList.forceActiveFocus(Qt.ActiveWindowFocusReason)
    }

    bodyItem: ListView {
        id: itemList
        clip: true
        focus: true
        model: root.dialogItems
        ScrollBar.vertical: CustomScrollBar {
            id: bar
        }

        delegate: ListTile {
            width: itemList.width - bar.width
            title: modelData
            rowIndex: index
            alternating: true
            showDivider: true
            selected: root.allowMultipleSelection && root.selectedIndices.includes(index)
            showCheckBox: root.allowMultipleSelection

            onClicked: {
                if (!root.allowMultipleSelection) {
                    root.itemSelected(modelData, index)
                    root.close()
                    return
                }
                root.selectedIndices = selected ? root.selectedIndices.filter(i => i !== index) : root.selectedIndices.concat(index)
                root.selectedItems = root.selectedIndices.map(i => root.dialogItems[i])
            }
        }
    }

    footerItem: RowLayout {
        spacing: Fonts.size10

        Item {
            Layout.fillWidth: true
        }

        DialogActionButton {
            visible: allowMultipleSelection
            primary: true
            text: qsTr("OK")
            activeFocusOnTab: true
            enabled: root.selectedItems.length > 0
            onClicked: {
                root.itemsSelected(root.selectedItems, root.selectedIndices)
                root.close()
            }
        }

        DialogActionButton {
            text: qsTr("Cancel")
            activeFocusOnTab: true
            onClicked: root.requestClose("cancel")
        }
    }

    onOpened: {
        requestInitialFocus()
    }
}
