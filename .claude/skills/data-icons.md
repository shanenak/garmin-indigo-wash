# Skill: data-icons

Redesign BloomFace data elements to use small programmatic icons for data fields
(steps, calories, battery) paired with compact numeric values. No text labels.

## Usage
`/data-icons`

---

## Overview

Two approaches used in production Garmin watch faces:

1. **Icon font** (industry standard) — encode glyphs in a `.fnt` bitmap font, call
   `dc.drawText()`. Best for consistent look across many sizes.
2. **DC primitives** (current Bloom approach) — `dc.fillCircle`, `dc.fillPolygon`,
   `dc.drawRectangle`. Fine for 3–5 simple icons at fixed sizes.

Bloom uses approach 2. The patterns below are drawn from real open-source repos:
crystal-face, BYOD-Watchface, ravenfeld/Connect-IQ-WatchFace, douglasr/connectiq-logo-analog.

---

## Font generation (Playfair Display)

Run `python3 tools/generate_fonts.py` from the project root.

The script uses **freetype-py + Pillow** with 2× supersampling (renders at 2× size,
downscales with LANCZOS) and the correct yoffset formula:
`yoff = round((ascender_hi - face.glyph.bitmap_top) / SCALE)`

Three fonts generated:
- `TimeFont` — 68px, chars `0123456789:`
- `DateFont` — 22px, chars `A-Z 0-9 SPACE`
- `ValueFont` — 24px, chars `0123456789,%`

Output: `resources/fonts/XFont.fnt` + `resources/fonts/XFont_0.png`

Register in `resources/fonts/fonts.xml` (NOT in drawables.xml):
```xml
<resources>
    <fonts>
        <font id="TimeFont"  filename="TimeFont.fnt"  filter="0123456789:" />
        <font id="DateFont"  filename="DateFont.fnt"  filter="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 " />
        <font id="ValueFont" filename="ValueFont.fnt" filter="0123456789,%" />
    </fonts>
</resources>
```

Load in `onLayout` (NOT directly in drawText — Rez.Fonts.* is a ResourceId, not a font):
```monkey-c
mTimeFont  = WatchUi.loadResource(Rez.Fonts.TimeFont);
mDateFont  = WatchUi.loadResource(Rez.Fonts.DateFont);
mValueFont = WatchUi.loadResource(Rez.Fonts.ValueFont);
```

---

## Icon drawing functions

### Battery — outline rect + proportional fill + nub
Pattern used by crystal-face, ravenfeld, douglasr:

```monkey-c
function drawIconBattery(dc as Dc, cx as Number, cy as Number, pct as Number) as Void {
    var bw = 14;
    var bh = 8;
    var bx = cx - bw / 2;
    var by = cy - bh / 2;

    // Terminal nub on right
    dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
    dc.fillRectangle(cx + bw / 2, cy - 2, 2, 4);

    // Outer shell
    dc.setPenWidth(1);
    dc.drawRectangle(bx, by, bw, bh);

    // Fill — colour-coded: red ≤20%, normal otherwise
    var fillColor = COLOR_TEXT;
    if (pct <= 20) { fillColor = 0xB83020; }
    dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
    var fw = pct * (bw - 2) / 100;
    if (fw < 1)      { fw = 1;      }
    if (fw > bw - 2) { fw = bw - 2; }
    dc.fillRectangle(bx + 1, by + 1, fw, bh - 2);
}
```

### Steps — footstep (heel + arch + toes)
Heel oval (two stacked circles) + three toe bumps:

```monkey-c
function drawIconSteps(dc as Dc, cx as Number, cy as Number) as Void {
    dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
    dc.fillCircle(cx,     cy + 4, 5);   // heel
    dc.fillCircle(cx,     cy - 1, 3);   // arch
    dc.fillCircle(cx - 4, cy - 6, 2);   // toe left
    dc.fillCircle(cx,     cy - 7, 2);   // toe centre
    dc.fillCircle(cx + 4, cy - 6, 2);   // toe right
}
```

### Flame — teardrop polygon (calories)
6-point convex polygon for the flame body + background-coloured inner dot for
a cutout suggestion (pattern from BYOD-Watchface move-bar polygon technique):

```monkey-c
function drawIconFlame(dc as Dc, cx as Number, cy as Number) as Void {
    dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
    var pts = [[cx,     cy - 9],
               [cx + 5, cy - 2],
               [cx + 5, cy + 3],
               [cx,     cy + 7],
               [cx - 5, cy + 3],
               [cx - 5, cy - 2]] as Array;
    dc.fillPolygon(pts);
    // Inner cutout suggestion
    dc.setColor(COLOR_BACKGROUND, Graphics.COLOR_TRANSPARENT);
    dc.fillCircle(cx, cy + 3, 2);
    dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
}
```

**Note:** `fillPolygon` requires `Lang.Array` of `[x, y]` pairs. Points must be
convex or Garmin will render unpredictably — use `as Array` cast.

### Heart rate — two circles + triangle (optional, not currently in Bloom)
Community approach for a ~14px heart glyph:

```monkey-c
function drawIconHeart(dc as Dc, cx as Number, cy as Number) as Void {
    dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
    // Upper lobes
    dc.fillCircle(cx - 3, cy - 3, 4);
    dc.fillCircle(cx + 3, cy - 3, 4);
    // Lower triangle
    var pts = [[cx - 7, cy - 1], [cx + 7, cy - 1], [cx, cy + 6]] as Array;
    dc.fillPolygon(pts);
}
```

### Progress arc (steps or battery — alternative to flat icon)
Pattern from crystal-face / ravenfeld for any circular progress indicator:

```monkey-c
// Background track
dc.setColor(COLOR_SECONDARY, Graphics.COLOR_TRANSPARENT);
dc.setPenWidth(4);
dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, -270); // full 360° track

// Progress fill (clockwise from 12 o'clock)
var sweepDeg = (value.toFloat() / maxValue * 360).toNumber();
if (sweepDeg > 0) {
    dc.setColor(COLOR_ACCENT, Graphics.COLOR_TRANSPARENT);
    dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, 90 - sweepDeg);
}
```

**Thick arc without antialiasing** (BYOD-Watchface technique for older SDK targets):
Draw 4–6 arcs at adjacent radii (e.g., r=21, 22, 23, 24, 25) with `setPenWidth(1)`.
Gives a smooth wide arc appearance without needing `setAntiAlias`.

---

## Data row layout

Three cells evenly spaced below the time rule. Current positions in BloomFaceView.mc:

```monkey-c
function drawDataRow(dc as Dc) as Void {
    var info  = ActivityMonitor.getInfo();
    var steps = 0;
    var cal   = 0;
    if (info != null) {
        if (info.steps    != null) { steps = info.steps;    }
        if (info.calories != null) { cal   = info.calories; }
    }
    var pct = getBattery();

    var iconY = mCenter + 22;   // icon centre y
    var valY  = mCenter + 40;   // value text y
    var lx    = mCenter - 72;   // steps cell
    var cx2   = mCenter;        // calories cell
    var rx    = mCenter + 72;   // battery cell

    dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);

    drawIconSteps(dc, lx, iconY);
    dc.drawText(lx, valY, Graphics.FONT_TINY,
        formatNumber(steps),
        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

    drawIconFlame(dc, cx2, iconY);
    dc.drawText(cx2, valY, Graphics.FONT_TINY,
        cal.toString(),
        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

    drawIconBattery(dc, rx, iconY, pct);
    dc.drawText(rx, valY, Graphics.FONT_TINY,
        pct.toString() + "%",
        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
}
```

Replace `Graphics.FONT_TINY` with `mValueFont` once ValueFont is confirmed rendering.

**Spacing notes:**
- `iconY` and `valY` gap should be at least `iconHeight/2 + fontHeight/2 + 4px`
- At icon height ~18px and FONT_TINY ~14px: gap of 18 is correct (22→40)
- Cells at ±72 give 144px total spread on a 360px face — tighter looks better
  than ±80 which bumps into the wreath at the edges

---

## Number formatting

```monkey-c
// Comma-format integers ≥ 1000: 10000 → "10,000"
function formatNumber(n as Number) as String {
    if (n >= 1000) {
        return (n / 1000).toString() + "," + (n % 1000).format("%03d");
    }
    return n.toString();
}
```

---

## Build and verify

```bash
python3 tools/generate_fonts.py   # regenerate if font config changed
monkeyc -d fr265s -f monkey.jungle -o bin/BloomFace.prg -y ~/.garmin/developer_key.der --warn
monkeydo bin/BloomFace.prg fr265s
```

Verify:
- [ ] Three cells evenly spaced, not clipped by wreath
- [ ] Footstep, flame, battery icons each visible at iconY
- [ ] Values rendered at valY with no overlap with icons
- [ ] Battery icon fill proportional; red tint below 20%
- [ ] Steps number comma-formatted (e.g. "8,762")

---

## Sources
- crystal-face (warmsound) — battery meter, rounded rect
- ravenfeld/Connect-IQ-WatchFace — battery arc, step arc, colour-coded fill
- NickSteen/BYOD-Watchface — chevron polygon, multi-radius thick arc technique
- douglasr/connectiq-logo-analog — step indicator arc, battery bar
- CodyJung/connectiq-apps SectorWatch — fillPolygon sector technique
- sashjakk/nothing-watchface — dot-matrix via iterated fillCircle
