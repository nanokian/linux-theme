import QtQuick
import QtQuick.Shapes
import Caelestia.Config
import qs.components
import qs.components.effects
import qs.services
import qs.utils

Item {
    id: root

    implicitWidth: Math.round(Tokens.font.body.large.pointSize * 1.2)
    implicitHeight: Math.round(Tokens.font.body.large.pointSize * 1.2)

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const screenState = ShellState.forActive();
            screenState.launcher = !screenState.launcher;
        }
    }

    Item {
        id: themedNanogram
        anchors.centerIn: parent
        width: Math.round(Tokens.font.body.large.pointSize * 1.2)
        height: width

        Shape {
            anchors.fill: parent
            ShapePath {
                strokeColor: Colours.palette.m3tertiary
                strokeWidth: themedNanogram.width * 0.145
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                startX: themedNanogram.width * 0.16
                startY: themedNanogram.height * 0.87
                PathLine { x: themedNanogram.width * 0.16; y: themedNanogram.height * 0.23 }
                PathLine { x: themedNanogram.width * 0.82; y: themedNanogram.height * 0.86 }
                PathLine { x: themedNanogram.width * 0.82; y: themedNanogram.height * 0.44 }
            }
        }
        Rectangle {
            width: parent.width * 0.24
            height: width
            radius: width / 2
            x: parent.width * 0.82 - radius
            y: parent.height * 0.14 - radius
            color: Colours.palette.m3primary
            antialiasing: true
        }
    }
}
