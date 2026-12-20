---
name: gcodeguard
description: >-
  Preflight-checks 3D-printer G-code files before they reach a printer: moves outside the machine's travel,
  cold extrusion, heaters left on, EEPROM/calibration/firmware/network commands, firmware-dependent extruder
  modes (Marlin 2 vs Marlin 1/Prusa/Klipper vs RepRapFirmware), truncated or binary files, plus layer, filament,
  time and flow statistics. 46 built-in printer profiles. Read-only CLI with --json and --describe, and a stdio
  MCP server (gcodeguard mcp) with gcode_check, gcode_stats, list_machines and list_rules.
---

# Skill: gcodeguard

## Install

```bash
brew install raydeoliveira/tap/gcodeguard      # macOS and Linux
gcodeguard --version
```

Without Homebrew, download the archive for the platform from
https://github.com/raydeoliveira/gcodeguard/releases (macOS arm64 and x86_64, static Linux x86_64, arm64 and
armv7, Windows x86_64), check it against `SHA256SUMS.txt`, and put `gcodeguard` on the `PATH`. The binary has
no dependencies and needs no configuration, licence key or network access.

## Discover

```bash
gcodeguard --describe          # commands, flags, error codes, exit codes, MCP tools (JSON)
gcodeguard rules --json        # 51 rules: id, default severity, message, fix hint
gcodeguard machines --json     # 46 profiles: id, firmware, bed, travel limits, temperature limits
```

## Check a file before printing

```bash
gcodeguard check FILE --json                    # machine and firmware from the file's metadata
gcodeguard check FILE --machine ender3 --json   # the printer the job is about to go to
gcodeguard check - --bed 220,220,250 --json < FILE
```

Pass the printer that will run the job (`--machine ID`, or `--bed X,Y,Z` / `--bed-round D,Z`) whenever you
know it: without one, the envelope checks use what the slicer recorded, or are skipped (`NO_MACHINE_PROFILE`).
Use `--dialect cnc` for a router, laser or plotter program that the report shows as `dialect: "fdm"`.
Use `--firmware marlin|marlin1|marlin2|prusa|klipper|rrf|bambu|griffin` when you know the firmware and the file does not
say.

## Read the result

- Envelope: `{"schema_version":1,"ok":bool,"data":{...},"error":null|{"code","message","hint"}}`.
- `data.verdict` is `pass`, `warn` or `fail`; `data.findings[]` has `rule`, `severity`, `count`, `first_line`,
  `last_line`, `message`, `hint` and up to `--max-samples` `samples[]` of `{line, detail}`.
- `error.code`: `PREFLIGHT_FAILED` (exit 1: `check` found errors, or warnings with `--fail-on warning`; the
  full report is still in `data`), `NOT_GCODE` (exit 1, `stats` only: `check` reports a binary or prose file
  as a `NOT_GCODE` finding under `PREFLIGHT_FAILED`), `READ_ERROR` (exit 1), `INVALID_ARGUMENT` and
  `INPUT_NOT_FOUND` (exit 2), `PERMISSION_DENIED` (exit 4).
- Exit 0 also covers `warn` unless `--fail-on warning` is given.

## How to act on findings

- Errors (`MOVE_OUTSIDE_TRAVEL`, `COLD_EXTRUSION`, `EEPROM_WRITE` for M502/SAVE_CONFIG, `FILE_TRUNCATED`,
  `E_MODE_FIRMWARE_DEPENDENT`, ...): do not send the file. Report the rule, line and hint to the user.
- `MACHINE_MISMATCH`: the file was sliced for another printer. Ask for the right file; do not edit coordinates.
- The fix is almost always to re-slice or re-export. Do not hand-edit G-code to silence a finding, and do not
  add `--skip` for a rule unless the user confirms the behaviour is intended (for example a setup file that
  saves calibration on purpose).
- `info` findings (`OPAQUE_MACRO`, `FLAVOR_ASSUMED`, `ARC_SUPPORT_REQUIRED`, ...) describe what was not or could
  not be checked; mention them when they matter for the user's printer.
- A `pass` means no rule fired, not that the print is safe: gcodeguard models the machine and firmware, it does
  not see the real printer's configuration or Klipper macro bodies.

## MCP

```bash
claude mcp add gcodeguard -- gcodeguard mcp
```

Tools (all read-only, idempotent, closed-world): `gcode_check` and `gcode_stats` take exactly one of `path` (a
file on this machine) or `gcode` (inline text), plus `machine`, `bed`, `bed_round`, `origin`, `travel_margin`,
`firmware`, `dialect`, `max_nozzle`, `max_bed`, `min_extrude_temp`, `max_flow`, `filament_diameter`, `accel`;
`gcode_check` also takes `skip`, `fail_on` and `max_samples`. `list_machines` and `list_rules` take no
arguments. A failing verdict is a normal result (`isError: false`, `ok: false`, `PREFLIGHT_FAILED`), and so is
`NOT_GCODE` from `gcode_stats`. `isError` is true for an invalid option value (`INVALID_ARGUMENT`) and for a
path that cannot be read (`INPUT_NOT_FOUND`, `PERMISSION_DENIED`, `READ_ERROR`). Giving neither or both of
`path` and `gcode`, or an unknown tool name, is a JSON-RPC error (`-32602`), not a tool result.
