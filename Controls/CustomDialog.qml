// SPDX-FileCopyrightText: Shanghai Astroform Software Ltd.
// SPDX-License-Identifier: MIT

import QtQuick
import QtQuick.Controls
import GeoControls 1.0

Dialog {
    id: control
    popupType: Popup.Item
    font: Fonts.standardFont
    padding: Fonts.size20
    topPadding: Fonts.size16
    bottomPadding: Fonts.size18
    focus: true
    background: DialogSurface {}
    header: DialogHeading {
        title: control.title
        onCloseRequested: control.reject()
    }
    footer: DialogButtonBox {
        visible: count > 0
        alignment: Qt.AlignRight
        padding: Fonts.size20
        topPadding: Fonts.size12
        bottomPadding: Fonts.size14
        spacing: Fonts.size8
        standardButtons: control.standardButtons
        delegate: DialogActionButton {
            primary: DialogButtonBox.buttonRole === DialogButtonBox.AcceptRole || DialogButtonBox.buttonRole === DialogButtonBox.YesRole
        }
        background: Rectangle {
            color: "transparent"
            Rectangle {
                width: parent.width
                height: 1
                color: Qt.alpha(Theme.dividerColor, 0.55)
            }
        }
    }
    Overlay.modal: Rectangle {
        color: Qt.alpha("#000000", Theme.dark ? 0.52 : 0.30)
    }
}
