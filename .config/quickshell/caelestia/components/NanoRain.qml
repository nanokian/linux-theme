import QtQuick

Canvas {
    id: root
    required property int code
    required property color ink
    readonly property color accent: "#8ccfff"
    readonly property bool snow: (code >= 71 && code <= 77) || code === 85 || code === 86
    property real time: 0
    onCodeChanged: requestPaint()
    onInkChanged: requestPaint()
    Timer {
        interval: 40
        repeat: true
        running: root.visible && root.Window.window?.visible === true
        onTriggered: {
            root.time += 0.04
            root.requestPaint()
        }
    }

    function drawLightning(c, cloudX, cloudY, storm) {
      const interval = storm ? 5 : 12.5;
      const elapsed = time + interval - 1;
      const age = elapsed % interval;
      const duration = storm ? 0.95 : 0.65;
      if (age >= duration) return;

      const strike = Math.floor(elapsed / interval);
      const x = cloudX + 13 + (strike * 13) % 29;
      const y = cloudY + 13;
      const direction = strike % 2 === 0 ? 1 : -1;
      const strength = Math.min(1, age / 0.1) * Math.pow(1 - age / duration, 1.4);
      c.save();
      c.translate(x, y);
      c.scale(direction, storm ? 1 : 0.78);
      const glow = c.createRadialGradient(0, 0, 0, 0, 0, 40);
      glow.addColorStop(0, Qt.alpha("#e2eaff", strength * (storm ? 0.58 : 0.32)));
      glow.addColorStop(1, Qt.alpha("#e2eaff", 0));
      c.fillStyle = glow;
      c.fillRect(-40, -40, 80, 80);

      // Reveal the channel from cloud to ground, then let its glow decay.
      c.beginPath();
      c.rect(-28, 0, 56, Math.min(1, age / 0.14) * 55);
      c.clip();
      c.beginPath();
      c.moveTo(0, 0);
      c.lineTo(-10, 20);
      c.lineTo(-2, 18);
      c.lineTo(-15, 44);
      if (storm) {
        c.moveTo(-7, 28);
        c.lineTo(3, 32);
        c.lineTo(9, 41);
      }
      c.lineJoin = "round";
      c.lineCap = "round";
      c.lineWidth = storm ? 6 : 4;
      c.strokeStyle = Qt.alpha("#aac9ff", 0.45 * strength);
      c.stroke();
      c.lineWidth = storm ? 2.4 : 1.6;
      c.strokeStyle = Qt.alpha("#fff2c9", strength);
      c.stroke();
      c.restore();
    }

    function drawPrecipitation(c, snow) {
      c.save();
      c.strokeStyle = snow ? root.ink : "#b9eaff";
      c.lineWidth = snow ? 1.7 : 2.2;
      c.lineCap = "round";
      for (let i = 0; i < (root.code < 61 ? 7 : root.code >= 95 ? 19 : 12); i++) {
        const phase = (time * (snow ? 0.25 : 1.25) + i * 0.37) % 1;
        const wind = snow ? 5 * Math.sin(phase * 2 * Math.PI + i) : -8 * phase;
        const x = 173 + (i * 19) % 80 + wind;
        c.globalAlpha = Math.min(1, phase * 12, (1 - phase) * 7);
        c.beginPath();
        if (snow) {
          const y = 102 + 50 * phase;
          const radius = 2 + i % 2;
          for (let arm = 0; arm < 3; arm++) {
            const angle = (phase + arm / 3) * Math.PI + i;
            const dx = radius * Math.cos(angle), dy = radius * Math.sin(angle);
            c.moveTo(x - dx, y - dy);
            c.lineTo(x + dx, y + dy);
          }
        } else if (phase < 0.8) {
          const y = 103 + 60 * phase;
          c.moveTo(x + 2, y - 6);
          c.lineTo(x, y);
        } else {
          const splash = (phase - 0.8) * 5;
          const spread = 5 * splash, rise = 3 * Math.sin(splash * Math.PI);
          c.moveTo(x - spread, 151 - rise);
          c.lineTo(x - spread - 1, 150 - rise);
          c.moveTo(x + spread, 151 - rise);
          c.lineTo(x + spread + 1, 150 - rise);
        }
        c.stroke();
      }
      c.restore();
    }
    function drawGroundRipples(c, snow) {
      c.save();
      c.strokeStyle = Qt.alpha(snow ? root.ink : root.accent, snow ? 0.24 : 0.38);
      c.lineWidth = 1;
      for (let i = 0; i < 4; i++) {
        const phase = (time * 0.38 + i * 0.23) % 1;
        const x = 169 + i * 25;
        const width = 3 + phase * 12;
        c.globalAlpha = (1 - phase) * (snow ? 0.7 : 1);
        c.beginPath();
        c.ellipse(x - width, 150 - phase, width * 2, 2 + phase * 2);
        c.stroke();
      }
      c.restore();
    }

    onPaint: {
        if (!visible || code < 51) return;
        const c = getContext("2d");
        c.reset();
        c.clearRect(0, 0, width, height);
        const scaleFactor = Math.min(width, height) / 140;
        c.translate(width / 2, height / 2);
        c.scale(scaleFactor, scaleFactor);
        c.translate(-208, -91);
        const drift = time * Math.PI / 5;
        const x = 184 + Math.sin(drift) * 9, y = 81 + Math.cos(drift) * 2;
        const lift = 4 * Math.sin(2 * drift);
        const shade=Qt.alpha(root.ink, 0.9);
        // A distant cloud moves more slowly behind the foreground bank.
        const breeze = time * Math.PI / 10;
        const farX = 206 + 37 * Math.sin(breeze);
        const farY = 44 + 4 * Math.cos(2 * breeze);
        c.save();
        c.translate(farX, farY);
        c.fillStyle = Qt.alpha(root.ink, 0.22);
        c.beginPath();
        c.moveTo(-14, 6);
        c.bezierCurveTo(-26, 6, -25, -8, -12, -7);
        c.bezierCurveTo(-9, -22, 10, -22, 12, -6);
        c.bezierCurveTo(24, -8, 25, 6, 14, 6);
        c.closePath();
        c.fill();
        c.restore();
        // Let the cloud breathe and rock around its centre, keeping rain steady.
        c.save();
        c.translate(x + 24, y);
        c.rotate(Math.sin(drift) * 0.035);
        c.scale(1 + Math.sin(2 * drift) * 0.025, 1 - Math.sin(2 * drift) * 0.02);
        c.translate(-x - 24, -y);
        c.beginPath();
        c.moveTo(x, y + 18);
        c.bezierCurveTo(x - 25, y + 18, x - 24, y - 20, x + 1, y - 19);
        c.bezierCurveTo(x + 6, y - 45 - lift, x + 42, y - 46 - lift, x + 48, y - 20);
        c.bezierCurveTo(x + 74, y - 22, x + 76, y + 18, x + 49, y + 18);
        c.closePath();
        c.fillStyle = shade;
        c.fill();
        c.restore();
        if (root.code >= 51) {
          drawPrecipitation(c, root.snow);
          drawGroundRipples(c, root.snow);
        }
        if (root.code >= 95) drawLightning(c, x, y, true);
    }
}
