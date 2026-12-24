# Changelog

## GCodeGuard for Mac 0.1.2 (2026-12-23)

The first public build of the app. It checks up to 64 files against several printers at once and saves a report.

## 0.1.1 (2026-12-19)

- The simulator recognises Creality K2, K2 Pro and Ender-3 V3 Plus in slicer comments and accepts
  `--machine k2`, `--machine k2-pro` and `--machine ender3-v3-plus`. All three use estimated travel.
- The [first example](README.md#try-it) now explains the expected printer mismatch in Simplified Chinese,
  Spanish, Brazilian Portuguese, French and Arabic.

## 0.1.0 (2026-12-06)

First release.

- `gcodeguard check FILE` and `gcodeguard stats FILE`: 51 rules over the machine envelope, motion, heat,
  printer-changing commands, firmware-dependent extrusion and file integrity, plus layer, extent, filament,
  time, speed, flow and temperature statistics. Text report or `--json` envelope; exit codes 0, 1, 2 and 4.
- 43 built-in machine profiles (`gcodeguard machines`), or `--bed X,Y[,Z]` / `--bed-round D[,Z]`. Machine and
  firmware are taken from slicer metadata and the file's own commands when not given.
- Firmware models for Marlin 1, Marlin 2, Prusa, Klipper, RepRapFirmware, Bambu and UltiMaker
  (`--firmware griffin`; Ultimaker 2 `UltiGCode` files with volumetric E are recognised).
- Slicer metadata from PrusaSlicer, SuperSlicer, OrcaSlicer, Bambu Studio, Cura, Simplify3D, ideaMaker,
  KISSlicer, Kiri:Moto and Slic3r headers and footers, including declared time, filament (length or volume)
  and layer counts.
- CNC, laser and plotter programs are recognised, or forced with `--dialect cnc`, and get syntax, unit, feed
  and travel checks only.
- `gcodeguard mcp`: stdio MCP server with `gcode_check`, `gcode_stats`, `list_machines` and `list_rules`.
- `gcodeguard --describe`: commands, flags, error codes, exit codes and MCP tools as JSON.
- Binaries: macOS arm64 and x86_64 (macOS 11 or later), static Linux x86_64, arm64 and armv7, Windows x86_64,
  and one `.mcpb` bundle for macOS and Windows.
- Three example files in `examples/`, used by the README and checked by the release smoke test.
