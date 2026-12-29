import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import GeoControls 1.0

CustomButton {
    Layout.minimumWidth: 80
    implicitWidth: Math.max(80, implicitContentWidth + leftPadding + rightPadding)
    defaultHeight: 32
    defaultRadius: ControlState.radiusMedium
}
