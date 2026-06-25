# Indigo Wash Watch Face

A Garmin watch face with a dark blue watercolor background, Roboto Light typography,
and clean data displays showing body battery, steps, weather, and device battery.

## Target Device

- **Forerunner 265s** (`fr265s`) — 42mm, 360×360px round display
- Min API level: 3.4.0

## Project Structure

```
watch-face/
├── manifest.xml          # App metadata & device targets
├── monkey.jungle         # Build config
├── source/
│   ├── IndigoWashApp.mc       # App entry point
│   └── IndigoWashView.mc      # All rendering logic
├── resources/
│   ├── layouts/layout.xml
│   ├── strings/strings.xml
│   ├── fonts/            # Generated .fnt + .png atlases
│   └── drawables/
│       ├── drawables.xml      # Icons + LauncherIcon
│       ├── background.png     # Dark blue watercolor 360×360
│       ├── icon_bolt.png      # Body battery icon
│       ├── icon_shoe.png      # Steps icon
│       └── launcher_icon.png  # 60×60 PNG
└── tools/
    ├── generate_fonts.py      # Generates bitmap fonts
    ├── Roboto-Light.ttf       # Time font source
    ├── Roboto-Thin.ttf
    ├── Roboto-Regular.ttf
    ├── PlayfairDisplay-Regular.ttf
    └── DMSerifText-Regular.ttf
```

## Colour Palette

| Variable          | Hex        | Role                              |
|-------------------|------------|-----------------------------------|
| `COLOR_BG`        | `0x000000` | Black background                  |
| `COLOR_TIME`      | `0xD0D8E0` | Silver white — time digits        |
| `COLOR_DATE`      | `0xB0C0D8` | Light blue-grey — date/weather    |
| `COLOR_LABEL`     | `0x7888A0` | Blue-grey — metric labels         |
| `COLOR_VALUE`     | `0xE0E8F0` | Ice white — metric values         |
| `COLOR_BAR`       | `0xA0C8E8` | Ice blue — all progress bars      |
| `COLOR_ACCENT`    | `0x90A8C8` | Steel blue — battery indicator    |
| `COLOR_ICON_BG`   | `0x182030` | Deep navy — icon circle fill      |
| `COLOR_ICON_RIM`  | `0x384860` | Slate blue — icon circle outline  |
| `COLOR_ICON_FG`   | `0xA0C8E8` | Ice blue — icon tint              |
| `COLOR_LINE`      | `0x304060` | Slate — separator lines           |

## Build

```bash
# Regenerate fonts (run after changing font size or typeface)
python3 tools/generate_fonts.py

# Compile
monkeyc -d fr265s -f monkey.jungle -o bin/IndigoWash.prg -y ~/.garmin/developer_key.der --warn

# Open simulator (MUST be running before monkeydo — "Unable to connect to simulator" means this wasn't done first)
open "/Users/shannonmillar/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-9.1.0-2026-03-09-6a872a80b/bin/ConnectIQ.app"
# Wait ~5 seconds for it to fully start, then:
monkeydo bin/IndigoWash.prg fr265s

# Package for store
monkeyc -f monkey.jungle -e -y ~/.garmin/developer_key.der -o IndigoWash.iq
```

## Key APIs

- `System.getClockTime()` — time
- `Gregorian.info()` — date
- `Weather.getCurrentConditions()` — high/low temperature
- `SensorHistory.getBodyBatteryHistory()` — body battery 0–100
- `ActivityMonitor.getInfo().steps` — step count
- `System.getSystemStats().battery` — device battery %
- `System.getSystemStats().batteryInDays` — battery days remaining
- `WatchUi.requestUpdate()` — trigger redraw

## Monkey C Notes

- All layout coordinates are relative to `mCenter` (= `dc.getWidth() / 2`, set in `onLayout`)
- Low-power mode hides data rows; toggled via `onEnterSleep` / `onExitSleep`
- Use `Graphics.COLOR_TRANSPARENT` as the bg arg in `dc.setColor()` when drawing text
- Combine text justify flags with `|`: `TEXT_JUSTIFY_CENTER | TEXT_JUSTIFY_VCENTER`

## Fonts

Generated via `tools/generate_fonts.py` (freetype-py + Pillow).
Uses supersampling (3× for time, 2× for date) with LANCZOS downsample, grayscale anti-aliasing.

| Resource              | Font         | Size   | Chars                          | Used for              |
|-----------------------|--------------|--------|--------------------------------|-----------------------|
| `Rez.Fonts.TimeFont`  | Roboto Light | 112px  | `0123456789:`                  | Time display          |
| `Rez.Fonts.DateFont`  | Roboto Light | 18px   | `A-Z 0-9 SPACE · ° / , -`     | Date, labels, values  |

## Layout (y positions)

| Element        | y     |
|----------------|-------|
| Battery        | 34    |
| Date / Weather | 68    |
| Time           | 140   |
| Body Battery   | 232   |
| Steps          | 290   |
