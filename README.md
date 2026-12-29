# Garmin Forerunner 55 — Pie Sector Watch Face

Lightweight Monkey C watch face exclusively targeting the **Garmin Forerunner 55 (`fr55`, 208×208 MIP display)**.

## Features
- **12H / 24H Format Toggle** (`use24Hour` setting):
  - **12-Hour:** 30° per hour
  - **24-Hour:** 15° per hour (`12:00` = 180°, `18:00` = 270°)
- **Hour Sweep Mode** (`smoothHour` setting): Discrete Snap or Continuous Smooth
- **Dial Polarity** (`darkMode` setting): Light (White BG) or Dark (Black BG)
- **Auto-inverting Minute Tick:** Automatically flips color when inside the filled hour sector
- **Low-memory rendering:** Direct `fillPolygon` triangle fan with zero offscreen buffers

## Build `.prg` for FR55
```bash
monkeyc -d fr55 -f monkey.jungle -o bin/PieSectorFR55.prg -y /path/to/developer_key
```

## Interactive Preview
Open `preview/fr55_pie_sector_preview.html` in any browser to test 12H/24H modes, Live Time, presets (`3:48`, `5:09`), Snap/Smooth sweep, and Light/Dark polarity.
