# Watch Face Design Plan

## Design Principles
- Background is the hero — the watercolor should breathe
- Cool color mood: lavender, dusty blue, soft mint, silver
- Time slightly dominant but not heavy
- Clean and refined — no clunky labels
- Feminine without being fussy

## Color Palette (Cool)

| Role         | Options                                      |
|--------------|----------------------------------------------|
| Time text    | `0xE8E8F0` — near-white with cool blue tint  |
| Date text    | `0xB0B8CC` — soft blue-grey                  |
| Ring / data  | `0xC4B5D4` lavender, `0x9BB5C8` dusty blue, `0xA8C4BC` sage mint |
| Track bg     | `0xFFFFFF` at low opacity / `0xD8DCE8` pale grey-blue |
| Alert        | `0xE8A0B0` — soft rose (not red)              |

---

## Direction A — Whisper

**Concept:** Maximum restraint. Background dominates. UI is barely-there.

**Time:** Roboto Light or Thin, larger than current, soft white with cool tint. Centered.

**Date:** One line above time, very small, letter-spaced.

**Data visualization:** Three tiny status indicators below the time — could be:
- Dots (filled = full, ring = empty)
- Short horizontal tick marks
- A single slim arc that encodes all three as segments
No text labels. Icons only, or symbols (♥ · ⚡ · ◉) with the number beside them in FONT_XTINY.

**Ring:** Optional single ultra-thin ring at the edge of the display (outermost), very low contrast against background.

**Feel:** Like a piece of art with a clock on it.

---

## Direction B — Painterly Arcs

**Concept:** Keep three arcs but make them feel crafted, not technical.

**Arcs:**
- All one color family — lavender light → dusty blue → slate, outermost to innermost
- Same thin stroke width (6–7px), tapered or rounded ends (Garmin supports `ARC_CLOCKWISE` with round pen caps via `setPenWidth`)
- No gap/break aesthetic — full 360° track, fill shown by arc length
- Gaps repositioned so all three open at the same quadrant (e.g. lower-left), creating a clean asymmetric composition

**Time:** Larger, Roboto Light, centered, cool near-white

**Date:** Small, above time, same cool grey

**Data labels:** Symbol + number only, placed *outside* the outermost ring near each arc's endpoint
e.g. `♥ 80` at the end of the HR arc fill

**Feel:** Refined smartwatch — somewhere between Apple Watch and a luxury analog.

---

## Direction D — Refined Minimal

**Concept:** Current layout, fully rethought aesthetically. Same structure, new soul.

**Arcs:** Thinner (5–6px), cool palette (all desaturated — no traffic-light colors)
- HR: `0x9BB5C8` dusty blue
- BB: `0xC4B5D4` lavender  
- BAT: `0xA8C4BC` sage mint

**Time:** Larger (bump TimeFont to ~76–80px), Roboto Light weight, cool white

**Date:** Same position, slightly more letter-spacing, soft grey-blue

**Data labels:** Replaced with minimal format — no "HR"/"BB"/"BAT" prefixes
- Just `80 · 88 · 50` on one line below the time, color-coded to match their rings
- Or three values with tiny symbols: `♥ 80  ❋ 88  ⬡ 50`

**Feel:** The current watch face but polished — like it went to design school.

---

## Convergence Ideas (mix-and-match)

- **A + D:** Whisper layout with D's refined arc colors — three very thin cool-toned arcs, minimal data line below time
- **B's arc colors + D's label style:** Painterly palette but keep the three-ring structure, single compact data line
- All directions benefit from: switching time font to Roboto Light (generate new TimeFont), and dropping the colored text labels in favor of a single neutral or color-coded compact line

---

---

## Data Visualization Options (contrast-safe for light watercolor bg)

The pale-on-pale approach failed — light colors disappear against the watercolor.
All options below use dark or high-contrast elements to survive the background.

### Option 2 — Dark Arc Tracks ✅ Implemented
Dark navy track (`0x1A1A2E`) with saturated cool fills.
- HR: `0x5B9EC9` dusty blue · BB: `0x9B7FC4` lavender · BAT: `0x4EADA0` teal-mint
- Track grounds the rings; fill color pops clearly against it
- Least disruptive change from current layout

### Option 3 — Dark Data Panel
Semi-transparent dark rectangle behind the time + data area only.
- Background panel: dark navy ~50% alpha
- White time + light cool data text inside
- Rings either removed or kept as Option 2
- Feel: "window + data panel" — clear split between art and UI

### Option 4 — Segmented Dots
Three horizontal rows of dots below the time, each row = one metric.
- 10 dots per row, filled vs hollow shows level (e.g. 8/10 filled = 80%)
- Dots drawn as small filled/outlined circles using `dc.fillCircle` / `dc.drawCircle`
- Each row a different saturated cool color matching Option 2 palette
- No text labels needed — purely graphical
- Very clean, minimal — works especially well with Direction A (Whisper)

### Option 5 — Single Tri-Color Arc
One arc at outermost ring position, divided into three 96.7° segments.
- Each third = one metric (HR / BB / BAT), each a different color
- Fill shown by drawing the colored portion of each third
- Only one ring = much less visual clutter, more background shows through
- Implementation: draw three sequential `drawArc` calls with calculated sweep per segment

---

## Next Steps (choose one to implement first)

- [x] Generate Roboto Light font (replace Regular in `tools/generate_fonts.py`)
- [x] Implement Direction D as the baseline refinement
- [x] Option 2 — dark arc tracks with saturated cool fills
- [ ] Prototype Option 3 — dark data panel
- [ ] Prototype Option 4 — segmented dots
- [ ] Prototype Option 5 — single tri-color arc
