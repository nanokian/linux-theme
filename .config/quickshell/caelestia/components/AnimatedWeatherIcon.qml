pragma ComponentBehavior: Bound
import QtQuick
import qs.services

Item {
    id: sky

    property alias text: glyph.text
    property alias fontStyle: glyph.fontStyle
    property alias color: glyph.color
    property alias animate: glyph.animate
    property bool previewEnabled: false
    implicitWidth: glyph.implicitWidth
    implicitHeight: glyph.implicitHeight
    readonly property int code: preview.running ? 61 : (Weather.cc?.weatherCode ?? -1)

    Timer {
        id: preview
        interval: 8000
    }

    TapHandler {
        enabled: sky.previewEnabled
        onTapped: preview.running ? preview.stop() : preview.start()
    }

    readonly property real elapsed: scene.elapsed
    NanoSky {
        id: scene
        anchors.fill: parent
        code: sky.code
        day: Weather.cc?.isDay !== 0
        ink: sky.color
    }

    // Retain the theme's original font metrics for each layout.
    MaterialIcon {
        id: glyph
        visible: false
    }
}
