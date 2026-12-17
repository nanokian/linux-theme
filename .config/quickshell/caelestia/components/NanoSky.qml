import QtQuick

Item {
  id: root
  readonly property alias elapsed: scene.time
  required property int code
  required property bool day
  required property color ink
  readonly property color accent: ink
  readonly property color mutedInk: Qt.alpha(ink, 0.72)
  readonly property color sunColor: "#FFD166"
  readonly property bool unavailable: code < 0
  readonly property bool failed: unavailable && timeout.triggeredOnce
  readonly property bool snow: (code >= 71 && code <= 77) || code === 85 || code === 86
  readonly property bool playing: visible && Window.window?.visible === true
  Timer {
    id: timeout
    property bool triggeredOnce: false
    running: root.unavailable && root.playing
    interval: 15000
    onTriggered: triggeredOnce = true
  }
  onUnavailableChanged: if (!unavailable) timeout.triggeredOnce = false
  Canvas {
    id: scene
    property real arrival: 1
    NumberAnimation on arrival {
      running: root.playing
      from: 0; to: 1; duration: 540; easing.type: Easing.OutCubic
    }
    opacity: arrival
    transform: Scale {
      origin.x: width / 2; origin.y: height / 2
      xScale: 0.78 + 0.22 * scene.arrival
      yScale: xScale
    }
    anchors.fill: parent
    property real time: 0
    NumberAnimation on time { from: 0; to: 100; duration: 100000; loops: Animation.Infinite; running: root.playing }
    onTimeChanged: requestPaint()
    // The constellation sits below the moon, clear of the temperature and labels.
    readonly property var constellation: [
      Qt.point(163, 101), Qt.point(177, 95), Qt.point(192, 109),
      Qt.point(214, 98), Qt.point(234, 104)
    ]
    function drawAtmosphere(c) {
      const cycle = time * Math.PI / 10;
      const center = 204 + 8 * Math.sin(cycle);
      // Two translucent folds of light drift behind the stars.
      const sky = c.createLinearGradient(125, 0, 274, 0);
      sky.addColorStop(0, "transparent");
      sky.addColorStop(0.3, "#583ee8be");
      sky.addColorStop(0.65, "#406b9aff");
      sky.addColorStop(1, "transparent");
      for (let i = 0; i < 2; ++i) {
        const a = 34 + 18 * Math.sin(cycle + i * 2);
        const b = 60 + 28 * Math.cos(cycle + i);
        c.beginPath();
        c.moveTo(125, 80);
        c.bezierCurveTo(177, a, 206, b, 274, 18);
        c.bezierCurveTo(208, b + 36, 166, a - 12, 125, 80);
        c.fillStyle = sky;
        c.fill();
      }
    }

    function drawNightSky(c) {
      c.save();
      c.fillStyle = root.ink;
      const skyOpacity = root.code < 3 ? 1 : 0.45;
      for (let i = 0; i < 32; i++) {
        const x = 138 + (i * 47 + i * i * 3) % 131;
        const y = 12 + (i * 31 + i * i * 7) % 106;
        const phase = time * Math.PI * 2 * (16 + i % 11) / 100 + i * 2.4;
        const glow = (1 + Math.cos(phase)) / 2;
        c.globalAlpha = skyOpacity * (0.25 + 0.6 * glow);
        c.beginPath();
        c.arc(x, y, 0.7 + 0.23 * (i % 4), 0, Math.PI * 2);
        c.fill();
      }
      if (root.code < 3) {
        const beat = time % 12.5;
        const segments = constellation.length - 1;
        c.lineWidth = 1;
        c.strokeStyle = root.accent;
        c.globalAlpha = 0.42 * Math.max(0, Math.min(1, (8 - beat) / 2));
        c.beginPath();
        for (let i = 0; i < segments; i++) {
          const progress = Math.min(1, Math.max(0, beat - i));
          const a = constellation[i], b = constellation[i + 1];
          c.moveTo(a.x, a.y);
          c.lineTo(a.x + (b.x - a.x) * progress, a.y + (b.y - a.y) * progress);
        }
        c.stroke();
        for (let i = 0; i < constellation.length; i++) {
          const star = constellation[i];
          const flare = Math.pow((1 + Math.cos((beat - i) * Math.PI * 2 / 6.25)) / 2, 4);
          const radius = 2 + 3 * flare;
          c.globalAlpha = 0.6 + 0.4 * flare;
          c.beginPath();
          for (let tip = 0; tip < 8; tip++) {
            const angle = tip * Math.PI / 4;
            const reach = tip % 2 === 0 ? radius : 0.9;
            const x = star.x + Math.cos(angle) * reach;
            const y = star.y + Math.sin(angle) * reach;
            if (tip === 0) c.moveTo(x, y);
            else c.lineTo(x, y);
          }
          c.closePath();
          c.fill();
        }
      }
      c.restore();
    }

    function drawAsteroids(c) {
      // Five orbits per animation loop keep the motion continuous at reset.
      const turn = time * Math.PI * 2 / 100;
      for (let i = 0; i < 3; ++i) {
        const angle = 5 * turn + i * Math.PI * 2 / 3;
        const radius = 5.3 - i + 0.6 * Math.sin(angle);
        c.save();
        c.translate(42 * Math.cos(angle), 30 * Math.sin(angle));
        c.rotate((i === 1 ? -9 : 7 + i) * turn + i);
        c.scale(radius, radius);
        c.beginPath();
        c.moveTo(-1, -0.15);
        c.lineTo(-0.55, -0.88);
        c.lineTo(0.25, -0.95);
        c.lineTo(0.96, -0.35);
        c.lineTo(0.78, 0.54);
        c.lineTo(0.12, 0.91);
        c.lineTo(-0.8, 0.59);
        c.closePath();
        const rock = c.createLinearGradient(-0.6, -0.8, 0.6, 0.8);
        rock.addColorStop(0, "#eee7db");
        rock.addColorStop(0.55, "#aaa2a9");
        rock.addColorStop(1, "#605b76");
        c.fillStyle = rock;
        c.fill();
        c.fillStyle = "#696175";
        c.beginPath();
        c.arc(-0.3, -0.22, 0.26, 0, Math.PI * 2);
        c.moveTo(0.5, 0.22);
        c.arc(0.35, 0.22, 0.15, 0, Math.PI * 2);
        c.fill();
        c.restore();
      }
    }

    function drawSkyVisitor(c) {
      const progress = root.day ? (time % 10) / 4 : (time % 20) / 1.4;
      if (progress >= 1) return;
      c.save();
      c.globalAlpha = Math.sin(Math.PI * progress);
      c.lineCap = "round";
      c.lineWidth = 1.7;
      c.beginPath();
      if (root.day) {
        const x = 151 + 105 * progress;
        const y = 112 - 13 * Math.sin(Math.PI * progress);
        const wing = 4 * Math.sin(progress * Math.PI * 12);
        c.strokeStyle = root.mutedInk;
        c.moveTo(x - 8, y + wing);
        c.quadraticCurveTo(x - 4, y - 3, x, y + 2);
        c.quadraticCurveTo(x + 4, y - 3, x + 8, y + wing);
      } else {
        const x = 246 - 78 * progress, y = 12 + 30 * progress;
        const trail = c.createLinearGradient(x, y, x + 18, y - 7);
        trail.addColorStop(0, root.ink);
        trail.addColorStop(1, Qt.alpha(root.ink, 0));
        c.strokeStyle = trail;
        c.moveTo(x, y);
        c.lineTo(x + 18, y - 7);
      }
      c.stroke();
      c.restore();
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
      c.lineWidth = snow ? 1 : 1.5;
      c.lineCap = "round";
      for (let i = 0; i < 12; i++) {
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
    function drawWind(c, fog) {
      c.save();
      if (fog) {
        const mist = c.createLinearGradient(130, 0, 280, 0);
        mist.addColorStop(0, "transparent");
        mist.addColorStop(0.55, Qt.alpha(root.ink, 0.45));
        mist.addColorStop(1, "transparent");
        c.strokeStyle = mist;
        for (let i = 0; i < 3; i++) {
          const y = 111 + i * 10;
          const drift = 12 * Math.sin(time * Math.PI / 5 + i);
          c.lineWidth = 3 + i;
          c.beginPath();
          c.moveTo(130, y);
          c.bezierCurveTo(180, y + drift, 225, y - drift, 280, y);
          c.stroke();
        }
      }
      c.lineCap = "round";
      c.lineWidth = fog ? 1.2 : 1.4;
      c.strokeStyle = Qt.alpha(root.ink, fog ? 0.22 : 0.34);
      for (let i = 0; i < 3; i++) {
        const cycle = (time * (0.32 + i * 0.07) + i * 0.31) % 1;
        const x = 145 + cycle * 105;
        const y = 116 + i * 12 + Math.sin(cycle * Math.PI * 2) * 2;
        const length = 20 + i * 8;
        c.globalAlpha = Math.sin(Math.PI * cycle) * (fog ? 0.8 : 1);
        c.beginPath();
        c.moveTo(x, y);
        c.quadraticCurveTo(x + length * 0.45, y - 4, x + length, y);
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
    Connections { target: root; function onCodeChanged() { scene.requestPaint(); } function onUnavailableChanged() { scene.requestPaint(); } function onDayChanged() { scene.requestPaint(); } function onInkChanged() { scene.requestPaint(); } function onAccentChanged() { scene.requestPaint(); } }
    onPaint: {
      const c = getContext("2d"); c.reset(); c.clearRect(0,0,width,height);
      const ratio = Math.min(width, height) / 165;
      c.translate(width / 2, height / 2);
      c.scale(ratio, ratio);
      c.translate(-204, -82);
      function disc(x,y,r,color) { c.beginPath(); c.arc(x,y,r,0,Math.PI*2); c.fillStyle=color; c.fill(); }
      if (!root.day && !root.unavailable && root.code < 3) drawAtmosphere(c);
      if (root.unavailable) {
        const phase = time * Math.PI * 2 / 4;
        const beat = time % 4;
        // A brief head shake followed by a quiet pause signals a failed request.
        const shake = root.failed && beat < 0.8 ? Math.sin(beat * Math.PI * 10) * Math.sin(beat / 0.8 * Math.PI) : 0;
        const x = 207 + shake * 5;
        const y = 59 + Math.sin(phase) * 2;
        c.save();
        c.translate(x, y);
        c.rotate(shake * 0.035);
        c.fillStyle = Qt.alpha(root.ink, 0.09);
        c.strokeStyle = Qt.alpha(root.ink, 0.65);
        c.lineWidth = 2;
        c.lineCap = "round";
        c.beginPath();
        c.moveTo(-26, 20);
        c.bezierCurveTo(-52, 20, -52, -15, -29, -16);
        c.bezierCurveTo(-25, -46, 17, -46, 23, -18);
        c.bezierCurveTo(49, -20, 54, 20, 28, 20);
        c.closePath();
        c.fill();
        c.stroke();
        // A small downturned face makes the unavailable cloud unmistakable.
        const blink = Math.max(0, 1 - Math.abs(beat - 2.4) / 0.14);
        c.save();
        c.translate(0, -5);
        c.scale(1, 1 - 0.85 * blink);
        disc(-12, 0, 2, root.mutedInk);
        disc(12, 0, 2, root.mutedInk);
        c.restore();
        c.beginPath();
        c.moveTo(-7, 9);
        c.quadraticCurveTo(0, root.failed ? 1 : 9, 7, 9);
        c.stroke();
        c.restore();
        c.save();
        c.lineCap = "round";
        c.lineWidth = 2;
        c.strokeStyle = Qt.alpha(root.ink, 0.5);
        c.translate(0, -23);
        // Wi-Fi arcs crossed out on failure; a rotating arc only during retry.
        if (root.failed) {
          for (let r = 9; r <= 17; r += 8) {
            c.beginPath(); c.arc(207, 135, r, Math.PI * 1.24, Math.PI * 1.76); c.stroke();
          }
          disc(207, 135, 2, root.mutedInk);
          c.strokeStyle = root.ink;
          c.beginPath(); c.moveTo(192, 116); c.lineTo(221, 138); c.stroke();
        } else {
          c.beginPath(); c.arc(207, 125, 9, time * 4, time * 4 + Math.PI * 1.4); c.stroke();
        }
        c.restore();
        return;
      }
      if (!root.day) drawNightSky(c);
      if (!root.day || root.code < 3) {
        if (!root.day && root.code < 3) drawSkyVisitor(c);
        const cycle = time * Math.PI * 2 / 5;
        const pulse = (1 - Math.cos(cycle)) / 2;
        const cloudyNight = !root.day && root.code >= 2;
        const x = cloudyNight ? 230 : 211;
        const y = cloudyNight ? 37 - 2 * pulse : 62 - (root.day ? 0 : 5 * pulse);
        c.save();
        if (!root.day) {
          c.translate(x, y);
          if (cloudyNight) c.scale(0.85, 0.85);
          drawAsteroids(c);
          c.rotate(Math.sin(cycle) * 0.14);
          c.translate(-x, -y);
        }
        if (!root.day) {
          disc(x,y,38,Qt.alpha(root.ink, 0.06));
          disc(x,y,27,Qt.alpha(root.ink, 0.12));
          // A slow light sweep stays attached to the moon itself.
          c.save();
          c.translate(x, y);
          c.rotate(time * Math.PI / 25);
          c.strokeStyle = Qt.alpha(root.ink, 0.12 + pulse * 0.12);
          c.lineWidth = 1;
          for (let arc = 0; arc < 2; arc++) {
            c.beginPath();
            c.arc(0, 0, 30 + pulse * 3, arc * Math.PI, arc * Math.PI + 0.8);
            c.stroke();
          }
          c.restore();
        } else {
          disc(x,y,19,root.sunColor);
        }
        if (!root.day) {
          // A four-point sparkle traces the bright rim.
          const angle = 2.7 + 0.9 * Math.sin(cycle);
          const size = 1 + 5 * Math.pow(Math.cos(cycle), 4);
          c.save();
          c.translate(x + 24 * Math.cos(angle), y + 24 * Math.sin(angle));
          c.rotate(cycle / 2);
          c.fillStyle = Qt.alpha(root.ink, 0.45 + size * 0.08);
          c.beginPath();
          c.moveTo(0, -size);
          c.quadraticCurveTo(0, 0, size, 0);
          c.quadraticCurveTo(0, 0, 0, size);
          c.quadraticCurveTo(0, 0, -size, 0);
          c.quadraticCurveTo(0, 0, 0, -size);
          c.closePath();
          c.fill();
          c.restore();
          // Slide a soft shadow across the moon, then return to the crescent.
          const phase = (time % 20) / 20;
          const shadow = Math.pow(Math.sin(Math.PI * phase), 4);
          // Join the two rims at their intersections without erasing the sky.
          const tilt = Math.atan2(-7, 9);
          const offset = 11.4 - 8 * shadow;
          const outer = Math.acos((72 + offset * offset) / (38 * offset));
          const inner = Math.acos((72 - offset * offset) / (34 * offset));
          c.save();
          c.beginPath();
          c.arc(x, y, 19, tilt + outer, tilt - outer + 2 * Math.PI);
          c.arc(x + offset * Math.cos(tilt), y + offset * Math.sin(tilt),
                17, tilt - inner, tilt + inner - 2 * Math.PI, true);
          c.closePath();
          c.fillStyle = root.ink;
          c.fill();
          c.clip();
          disc(x, y, 19, Qt.alpha("#b56c57", shadow * 0.75));
          // A tiny travelling highlight follows the illuminated crescent.
          const glint = time * Math.PI * 2 / 10;
          disc(x - 12 + Math.sin(glint) * 2, y + Math.cos(glint) * 8,
               2 + pulse, Qt.alpha("white", 0.12 + 0.18 * pulse));
          c.restore();
        }
        else {
          const glow = Math.pow(Math.sin(cycle), 2);
          disc(x, y, 19, Qt.alpha("white", 0.22 * glow));
          c.lineCap = "round";
          for (let i = 0; i < 8; i++) {
            const angle = i * Math.PI / 4 + time * Math.PI / 25;
            // Pass a warm highlight from ray to ray.
            const shimmer = Math.pow((1 + Math.cos(cycle - i * Math.PI / 4)) / 2, 8);
            c.strokeStyle = Qt.alpha(root.sunColor, 0.65 + 0.35 * shimmer);
            c.lineWidth = 2 + 1.5 * shimmer;
            const reach = 33 + 4 * Math.sin(cycle + i * Math.PI / 4) + 4 * shimmer;
            c.beginPath();
            c.moveTo(x + Math.cos(angle) * 25, y + Math.sin(angle) * 25);
            c.lineTo(x + Math.cos(angle) * reach, y + Math.sin(angle) * reach);
            c.stroke();
          }
        }
        c.restore();
      }
      if (root.code > 1) {
        const drift = time * Math.PI / 5;
        const x = 184 + Math.sin(drift) * 9, y = 81 + Math.cos(drift) * 2;
        const lift = 4 * Math.sin(2 * drift);
        const shade=Qt.alpha(root.ink, root.code >= 51 ? 0.55 : 0.85);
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
        const storm = root.code >= 95;
        const rain = (root.code >= 61 && root.code <= 67) || (root.code >= 80 && root.code <= 82);
        if (rain || storm) drawLightning(c, x, y, storm);
        if (root.code >= 3 && root.code < 51) drawWind(c, root.code === 45 || root.code === 48);
      }
    }
  }
}
