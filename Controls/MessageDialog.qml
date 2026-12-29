import QtQuick 2.13
import QtQuick.Controls 2.13
import QtQuick.Layouts 1.15
import GeoControls 1.0

DialogShell {
    id: root
    objectName: "MessageDialog"

    // Unified sizing via Fonts (kept fixed for maintainability)
    width: Math.max(360, Fonts.messageDialogWidth + 60)

    titleText: qsTr("Confirm")
    property string messageText: ""
    // Generic API like QMessageBox
    property var buttons: [qsTr("Cancel"), qsTr("Exit")]
    property string defaultButtonText: ""
    property string resultText: ""
    signal finished(string buttonText)

    signal accepted
    signal rejected

    onCloseRequested: function (reason) {
        root.resultText = qsTr("Cancel")
        root.finished(qsTr("Cancel"))
        if (reason === "escape") {
            root.rejected()
        }
    }

    bodyItem: ColumnLayout {
        spacing: 0

        Keys.onReturnPressed: {
            root.accepted()
            root.close()
        }
        Keys.onEnterPressed: {
            root.accepted()
            root.close()
        }

        CustomLabel {
            text: root.messageText
            wrapMode: Text.Wrap
            lineHeight: 1.35
            color: Theme.textColor
            font: Fonts.standardFont
            Layout.fillWidth: true
        }
    }

    footerItem: RowLayout {
        spacing: Fonts.size10

        Item {
            Layout.fillWidth: true
        }

        Repeater {
            model: buttons
            delegate: DialogActionButton {
                id: dynBtn
                readonly property bool isDefault: (defaultButtonText !== "" && text === defaultButtonText) || (defaultButtonText === "" && index === (buttons.length - 1))
                text: modelData
                readonly property bool isPrimary: ["Exit", "OK", "Yes", "是", "确定", "退出", qsTr("Exit"), qsTr("OK"), qsTr("Yes")].includes(text) || (isDefault && !["Cancel", "No", "取消", "否", qsTr("Cancel"), qsTr("No")].includes(text))
                primary: isPrimary
                activeFocusOnTab: true
                Component.onCompleted: {
                    if (isDefault) {
                        Qt.callLater(function () {
                            dynBtn.forceActiveFocus()
                        })
                    }
                }
                Keys.onPressed: function (event) {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        root.resultText = text
                        root.finished(text)
                        root.close()
                        event.accepted = true
                    }
                }
                onClicked: function () {
                    root.resultText = text
                    root.finished(text)
                    root.close()
                }
            }
        }
    }

    function openWithButtons() {
        open()
    }

    // (Keys moved into keyScope Item to avoid attaching to non-Item Popup)

    // Global fallback: Enter / Return to accept when popup is visible
    Shortcut {
        sequences: [Qt.Key_Return, Qt.Key_Enter]
        context: Qt.WindowShortcut
        enabled: root.visible
        onActivated: {
            root.accepted()
            root.close()
        }
    }
}
