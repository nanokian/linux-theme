import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services
import qs.utils

Item {
    id: root

    readonly property color ink: Colours.palette.m3onSurface
    readonly property color mutedInk: Colours.palette.m3onSurfaceVariant
    readonly property color accent: Colours.palette.m3primary
    readonly property bool day: Weather.cc?.isDay !== 0
    readonly property bool freezing: Weather.cc?.tempC <= 0
    readonly property bool hot: Weather.cc?.tempC >= 30
    readonly property var today: Weather.forecast && Weather.forecast.length > 0 ? Weather.forecast[0] : null

    implicitWidth: layout.implicitWidth > 800 ? layout.implicitWidth : 840
    implicitHeight: layout.implicitHeight
    Component.onCompleted: Weather.reload()

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.leftMargin: Tokens.padding.large
            Layout.rightMargin: Tokens.padding.large
            Layout.fillWidth: true

            Column {
                spacing: Tokens.spacing.extraSmall

                StyledText {
                    text: Weather.city || Tr.tr("Loading...")
                    font: Tokens.font.body.builders.large.size(28).weight(Font.DemiBold).build()
                    color: Colours.palette.m3onSurface
                }

                StyledText {
                    text: Tr.formatDateTime(new Date(), "dddd, MMMM d")
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Row {
                spacing: Tokens.spacing.largeIncreased

                WeatherStat {
                    icon: "wb_twilight"
                    label: Tr.tr("Sunrise")
                    value: Weather.sunrise
                    colour: Colours.palette.m3tertiary
                }

                WeatherStat {
                    icon: "bedtime"
                    label: Tr.tr("Sunset")
                    value: Weather.sunset
                    colour: Colours.palette.m3tertiary
                }
            }
        }

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: bigInfoRow.implicitHeight + Tokens.padding.small

            radius: Tokens.rounding.extraLarge * 2
            color: Colours.tPalette.m3surfaceContainer

            Item {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.8
                height: 1
                clip: true
                Rectangle {
                    id: refreshSweep
                    visible: root.visible && Weather.refreshing
                    width: parent.width / 3
                    height: parent.height
                    color: root.accent
                    NumberAnimation on x {
                        running: refreshSweep.visible
                        from: -refreshSweep.width
                        to: refreshSweep.parent.width
                        duration: 950
                        loops: Animation.Infinite
                        easing.type: Easing.InOutSine
                    }
                }
            }

            RowLayout {
                id: bigInfoRow
                property real reveal: 1
                NumberAnimation on reveal {
                    running: root.visible && bigInfoRow.visible
                    from: 0
                    to: 1
                    duration: 260
                    easing.type: Easing.OutCubic
                }
                opacity: reveal

                anchors.centerIn: parent
                spacing: Tokens.spacing.largeIncreased

                AnimatedWeatherIcon {
                    id: skyIcon
                    previewEnabled: true
                    Layout.alignment: Qt.AlignVCenter
                    text: Weather.icon
                    fontStyle: Tokens.font.icon.builders.extraLarge.scale(3).build()
                    color: Colours.palette.m3secondary
                    animate: true
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: -Tokens.spacing.small

                    StyledText {
                        id: temperature
                        text: Weather.temp
                        property real roll: 1
                        opacity: roll
                        transform: Translate {
                            y: 10 * (1 - temperature.roll)
                        }
                        onTextChanged: if (root.visible && temperature.visible)
                            rollIn.restart()
                        NumberAnimation {
                            id: rollIn
                            target: temperature
                            property: "roll"
                            from: 0
                            to: 1
                            duration: 320
                            easing.type: Easing.OutCubic
                        }

                        font: Tokens.font.body.builders.large.size(28 * 2).weight(Font.Medium).build()
                        color: Colours.palette.m3primary
                    }

                    StyledText {
                        Layout.leftMargin: Tokens.padding.extraSmall
                        text: Weather.description
                        font: Tokens.font.body.medium
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }
                Rectangle {
                    id: thermalBadge
                    visible: root.freezing || root.hot
                    readonly property color tint: root.ink.hslLightness > 0.5 ? (root.freezing ? "#91deff" : "#ffb372") : (root.freezing ? "#00648a" : "#a13c08")
                    implicitWidth: label.implicitWidth + 36
                    implicitHeight: 22
                    radius: 11
                    color: Qt.alpha(tint, 0.12)
                    border.color: Qt.alpha(tint, 0.32)
                    Text {
                        id: label
                        x: 26
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.freezing ? "Freezing" : "Hot"
                        color: thermalBadge.tint
                        font.family: Tokens.font.body.small.family
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    Canvas {
                        x: 5
                        y: 2
                        width: 18
                        height: 18
                        property real phase: 0
                        NumberAnimation on phase {
                            running: thermalBadge.visible && root.visible
                            from: 0
                            to: 2 * Math.PI
                            duration: 3000
                            loops: Animation.Infinite
                        }
                        onPhaseChanged: requestPaint()
                        onVisibleChanged: requestPaint()
                        onPaint: {
                            const c = getContext("2d");
                            c.clearRect(0, 0, width, height);
                            c.save();
                            c.translate(9, 9);
                            c.strokeStyle = thermalBadge.tint;
                            c.lineWidth = 1.4;
                            c.lineCap = "round";
                            c.beginPath();
                            if (root.freezing) {
                                c.rotate(phase / 6);
                                for (let i = 0; i < 6; ++i) {
                                    c.moveTo(0, 0);
                                    c.lineTo(0, -7);
                                    c.moveTo(-2, -5);
                                    c.lineTo(0, -3.5);
                                    c.lineTo(2, -5);
                                    c.rotate(Math.PI / 3);
                                }
                            } else {
                                for (let i = -1; i <= 1; ++i) {
                                    const x = 4.5 * i, y = Math.sin(phase + i) - (i === 0 ? 1 : 0);
                                    c.moveTo(x, y + 6);
                                    c.bezierCurveTo(x + 4, y + 2, x - 4, y - 2, x, y - 5);
                                }
                            }
                            c.stroke();
                            c.restore();
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            DetailCard {
                icon: "water_drop"
                label: Tr.tr("Humidity")
                value: Strings.percent(Weather.humidity)
                colour: Colours.palette.m3secondary
            }
            DetailCard {
                icon: "thermostat"
                label: Tr.trCtx("Feels like", "apparent temperature")
                value: Weather.feelsLike
                colour: Colours.palette.m3primary
            }
            DetailCard {
                icon: "air"
                label: Tr.tr("Wind")
                value: Number.isFinite(Weather.cc?.windSpeed) ? Tr.tr("%1 km/h").arg(Weather.windSpeed) : "--"
                colour: Colours.palette.m3tertiary
            }
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.medium
            Layout.leftMargin: Tokens.padding.medium
            visible: forecastRepeater.count > 0
            text: Tr.tr("7-day forecast")
            font: Tokens.font.body.builders.medium.weight(Font.DemiBold).build()
            color: Colours.palette.m3onSurface
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            Repeater {
                id: forecastRepeater

                model: Weather.forecast

                StyledRect {
                    id: forecastItem
                    property real reveal: 0
                    opacity: reveal
                    transform: Translate {
                        y: (1 - forecastItem.reveal) * 8
                    }
                    SequentialAnimation {
                        running: root.visible && forecastItem.visible
                        PropertyAction {
                            target: forecastItem
                            property: "reveal"
                            value: 0
                        }
                        PauseAnimation {
                            duration: forecastItem.index * 65
                        }
                        NumberAnimation {
                            target: forecastItem
                            property: "reveal"
                            to: 1
                            duration: 240
                            easing.type: Easing.OutCubic
                        }
                    }

                    required property int index
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: forecastItemColumn.implicitHeight + Tokens.padding.medium * 2

                    radius: Tokens.rounding.large
                    color: Colours.tPalette.m3surfaceContainer

                    ColumnLayout {
                        id: forecastItemColumn

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: forecastItem.index === 0 ? Tr.trCtx("Today", "forecast column") : Tr.formatDateTime(new Date(forecastItem.modelData.date), "ddd")
                            font: Tokens.font.body.builders.medium.weight(Font.DemiBold).build()
                            color: Colours.palette.m3primary
                        }

                        StyledText {
                            Layout.topMargin: -Tokens.spacing.extraSmall
                            Layout.alignment: Qt.AlignHCenter
                            text: Tr.formatDateTime(new Date(forecastItem.modelData.date), "MMM d")
                            font: Tokens.font.body.small
                            opacity: 0.7
                            color: Colours.palette.m3onSurfaceVariant
                        }

                        MaterialIcon {
                            Layout.alignment: Qt.AlignHCenter
                            text: forecastItem.modelData.icon
                            fontStyle: Tokens.font.icon.extraLarge
                            color: Colours.palette.m3secondary
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: {
                                const min = Weather.formatTemp(forecastItem.modelData.minTempC, true);
                                const max = Weather.formatTemp(forecastItem.modelData.maxTempC, true);
                                return Tr.trCtx("%1 / %2", "min/max temperature").arg(min).arg(max);
                            }
                            font: Tokens.font.body.builders.small.weight(Font.DemiBold).build()
                            color: Colours.palette.m3tertiary
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            visible: forecastItem.modelData.chance != null
                            text: (forecastItem.modelData.chance ?? 0) + "% rain"
                            font: Tokens.font.label.small
                            color: root.mutedInk
                        }
                        Rectangle {
                            readonly property var chance: forecastItem.modelData.chance
                            visible: chance != null
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 68
                            implicitHeight: 3
                            radius: 1.5
                            color: Qt.alpha(root.ink, 0.10)
                            Rectangle {
                                id: rainFill
                                height: parent.height
                                radius: parent.radius
                                width: parent.width * (parent.chance ?? 0) / 100 * forecastItem.reveal
                                clip: true
                                Rectangle {
                                    width: 14
                                    height: parent.height
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop {
                                            position: 0
                                            color: "#00ffffff"
                                        }
                                        GradientStop {
                                            position: 0.5
                                            color: "#aaffffff"
                                        }
                                        GradientStop {
                                            position: 1
                                            color: "#00ffffff"
                                        }
                                    }
                                    // Share the sky clock and stagger the glints across the forecast.
                                    x: -width + (width + rainFill.width) * Math.min(1, ((skyIcon.elapsed + 4 - forecastItem.index * 0.32) % 5) / 1.1)
                                    visible: rainFill.width >= 5
                                }
                                color: root.day ? "#88dfff" : "#b2b1ff"
                                Behavior on color {
                                    ColorAnimation {
                                        duration: 150
                                    }
                                }
                                Behavior on width {
                                    NumberAnimation {
                                        duration: 320
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component DetailCard: StyledRect {
        id: detailRoot

        property string icon
        property string label
        property string value
        property color colour

        Layout.fillWidth: true
        Layout.preferredHeight: 60
        radius: Tokens.rounding.medium
        color: Colours.tPalette.m3surfaceContainer

        Row {
            anchors.centerIn: parent
            spacing: Tokens.spacing.medium

            WeatherMotion {
                id: metricMotion
                width: 36
                height: 36
                anchors.verticalCenter: parent.verticalCenter
                kind: detailRoot.icon
                ink: detailRoot.colour
                reading: kind === "water_drop" ? Weather.cc?.humidity : kind === "thermostat" ? Weather.cc?.feelsLikeC : kind === "air" ? Weather.cc?.windSpeed : undefined
                visible: valid
            }

            MaterialIcon {
                visible: !metricMotion.valid
                text: detailRoot.icon
                color: detailRoot.colour
                fontStyle: Tokens.font.icon.large
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                StyledText {
                    text: detailRoot.label
                    font: Tokens.font.body.small
                    opacity: 0.7
                    horizontalAlignment: Text.AlignLeft
                }
                StyledText {
                    text: detailRoot.value
                    font: Tokens.font.body.builders.small.weight(Font.DemiBold).build()
                    horizontalAlignment: Text.AlignLeft
                }
            }
        }
    }

    component WeatherStat: Row {
        id: weatherStat

        property string icon
        property string label
        property string value
        property color colour

        spacing: Tokens.spacing.small

        MaterialIcon {
            text: weatherStat.icon
            fontStyle: Tokens.font.icon.extraLarge
            color: weatherStat.colour
        }

        Column {
            StyledText {
                text: weatherStat.label
                font: Tokens.font.body.small
                color: Colours.palette.m3onSurfaceVariant
            }
            StyledText {
                text: weatherStat.value
                font: Tokens.font.body.builders.small.weight(Font.DemiBold).build()
                color: Colours.palette.m3onSurface
            }
        }
    }
}
