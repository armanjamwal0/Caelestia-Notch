import QtQuick
import qs.services

Text {
    property real fill: 0
    property font fontStyle: Tokens.icon(20)

    font.family: fontStyle.family
    font.pixelSize: Math.max(1, fontStyle.pixelSize)
    font.variableAxes: ({ "FILL": fill })
    color: Colours.palette.primary
}
