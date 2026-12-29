// SPDX-FileCopyrightText: Shanghai Astroform Software Ltd.
// SPDX-License-Identifier: MIT

import QtQuick
import QtQuick.Controls
import GeoControls 1.0

Frame {
    id: control

    property int cornerRadius: ControlState.radiusMedium
    property color surfaceColor: Theme.contentSurfaceColor
    property color borderColor: Theme.dividerColor

    padding: Fonts.size8
    background: Rectangle {
        color: control.surfaceColor
        border.color: control.borderColor
        border.width: ControlState.borderThin
        radius: control.cornerRadius
    }
}
