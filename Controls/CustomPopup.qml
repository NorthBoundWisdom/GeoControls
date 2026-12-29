// SPDX-FileCopyrightText: Shanghai Astroform Software Ltd.
// SPDX-License-Identifier: MIT

import QtQuick
import QtQuick.Controls
import GeoControls 1.0

Popup {
    id: control

    property int cornerRadius: ControlState.radiusLarge
    property color surfaceColor: Theme.popupSurfaceColor
    property color borderColor: Theme.dividerColor

    popupType: Popup.Item
    focus: true
    padding: Fonts.size8
    background: Rectangle {
        color: control.surfaceColor
        border.color: control.borderColor
        border.width: ControlState.borderThin
        radius: control.cornerRadius
    }
    Overlay.modal: Rectangle {
        color: Theme.shadowColor
        opacity: Theme.dark ? 0.55 : 0.35
    }
    Overlay.modeless: Item {}
}
