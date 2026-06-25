# Indigo Wash

A minimalist Garmin Connect IQ watch face for the **Forerunner 265s** (360×360 round
display). It pairs a dark blue watercolor background with Roboto Light typography and a
unified ice-blue accent to display the time, date, weather high/low, body battery, step
count, and device battery — all rendered with custom anti-aliased bitmap fonts.

## Features

- Dark indigo watercolor background with clean, legible layout
- Custom anti-aliased Roboto Light bitmap fonts (112px time, 18px data)
- At-a-glance metrics: **body battery**, **steps**, **weather** (high/low), **device battery**
- Low-power mode that hides data rows to save battery

## Target Device

- Forerunner 265s (`fr265s`) — 42mm, 360×360px round display
- Minimum API level: 3.4.0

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
└── tools/
    └── generate_fonts.py      # Generates bitmap fonts
```

## Build

```bash
# Regenerate fonts (run after changing font size or typeface)
python3 watch-face/tools/generate_fonts.py

# Compile
cd watch-face
monkeyc -d fr265s -f monkey.jungle -o bin/IndigoWash.prg -y ~/.garmin/developer_key.der --warn

# Run in the Connect IQ simulator (open the simulator app first)
monkeydo bin/IndigoWash.prg fr265s

# Package for the Connect IQ Store
monkeyc -f monkey.jungle -e -y ~/.garmin/developer_key.der -o IndigoWash.iq
```

## License

MIT
