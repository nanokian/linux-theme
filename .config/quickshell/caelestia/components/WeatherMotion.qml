import QtQuick

Canvas {
    id: motion
    required property string kind
    required property color ink
    required property var reading
    readonly property bool valid: typeof reading === "number" && isFinite(reading)
    readonly property real amount: valid ? reading : 0
    readonly property bool active: visible && valid && Window.window?.visible === true
    property real time: 0

    onAmountChanged: requestPaint()
    onInkChanged: requestPaint()
    onKindChanged: requestPaint()
    onVisibleChanged: requestPaint()
    Timer {
        interval: 40
        repeat: true
        running: motion.active && (motion.kind !== "air" || motion.amount > 0)
        onTriggered: {
            motion.time += 0.04
            motion.requestPaint()
        }
    }

    onPaint: {
        const c = getContext("2d")
        c.reset()
        c.clearRect(0, 0, width, height)
        if (!valid) return
        c.scale(width / 40, height / 40)
        c.strokeStyle = ink
        c.fillStyle = ink
        c.lineWidth = 2.2
        c.lineCap = "round"
        c.lineJoin = "round"
        const t = time
        if (kind === "air") {
            // Trace short travelling segments along three curled streamlines.
            for (let i = 0; i < 3; i++) {
                const y = 13 + i * 7
                const end = [23, 32, 25][i]
                const side = i === 0 ? -1 : 1
                const r = i === 1 ? 3 : 4
                const phase = amount <= 0 ? 0.5 : (t * Math.min(1.9, 0.33 + amount / 36) + i * 0.36) % 1
                for (let pass = 0; pass < 2; pass++) {
                    c.globalAlpha = pass ? 1 : 0.32
                    c.beginPath()
                    for (let j = 0; j <= 48; j++) {
                        if (pass && Math.abs(j / 48 - (phase * 1.6 - 0.3)) > 0.29) continue
                        const a = Math.max(0, j - 30) * 0.23
                        const x = j < 30 ? end - (30 - j) * 0.63 : end + r * Math.sin(a)
                        c.lineTo(x, y + side * r * (1 - Math.cos(a)))
                    }
                    c.stroke()
                }
            }
        } else if (kind === "thermostat") {
            const level = Math.max(0, Math.min(1, (amount + 20) / 65))
            c.beginPath()
            c.moveTo(11, 23)
            c.lineTo(11, 8)
            c.arc(15, 8, 4, Math.PI, 2 * Math.PI)
            c.lineTo(19, 23)
            c.arc(15, 29, 7.2, -0.98, Math.PI + 0.98)
            c.closePath()
            c.stroke()
            c.fillStyle = amount <= 5 ? "#89d6ff" : amount >= 25 ? "#ff9475" : ink
            c.beginPath()
            c.arc(15, 29, 4, 0, Math.PI * 2)
            c.fill()
            c.fillRect(13.4, 24 - level * 16, 3.2, 5 + level * 16)
            for (let i = 0; i < 2; i++) {
                const f = (t * (0.36 + level * 0.35) + i / 2) % 1
                const y = 6 + 14 * (amount < 10 ? f : 1 - f)
                const x = 26 + i * 6
                c.globalAlpha = Math.sin(f * Math.PI)
                c.beginPath()
                c.moveTo(x, y + 9)
                c.bezierCurveTo(x + 5, y + 6, x - 5, y + 3, x, y)
                c.stroke()
            }
        } else {
            const surface = amount >= 100 ? 1 : 36 - Math.max(0, Math.min(100, amount)) * 0.33
            c.beginPath()
            c.moveTo(20, 3)
            c.bezierCurveTo(16, 10, 7, 18, 7, 24)
            c.arc(20, 24, 13, Math.PI, 0, true)
            c.bezierCurveTo(33, 18, 24, 10, 20, 3)
            c.stroke()
            if (amount <= 0) return
            c.clip()
            c.beginPath()
            c.moveTo(5, 39)
            for (let x = 5; x <= 35; x++)
                c.lineTo(x, surface + 1.6 * Math.sin(x * 0.26 + t * 3))
            c.lineTo(35, 39)
            c.globalAlpha = 0.72
            c.fill()
            c.clip()
            c.fillStyle = "#ffffff"
            for (let i = 0; i < 3; i++) {
                const f = (t * 0.5 + i / 3) % 1
                c.beginPath()
                c.arc(14 + i * 6 + Math.sin(t * 3 + i), 36 - f * (36 - surface), 1.3, 0, Math.PI * 2)
                c.fill()
            }
        }
    }
}
