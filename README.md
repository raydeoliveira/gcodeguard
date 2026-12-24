# gcodeguard

[![raydeoliveira/gcodeguard MCP server](https://glama.ai/mcp/servers/raydeoliveira/gcodeguard/badges/score.svg)](https://glama.ai/mcp/servers/raydeoliveira/gcodeguard)

> **Install:** `brew install raydeoliveira/tap/gcodeguard` · **Downloads:** [macOS, Linux, Windows](https://github.com/raydeoliveira/gcodeguard/releases/latest) · **MCP Registry:** [io.github.raydeoliveira/gcodeguard](https://registry.modelcontextprotocol.io/v0.1/servers/io.github.raydeoliveira%2Fgcodeguard/versions/latest) · **Inspect the MCP tools:** [Glama](https://glama.ai/mcp/servers/raydeoliveira/gcodeguard) · **Skill:** `npx skills add raydeoliveira/gcodeguard` · Free: no account, no licence key, no network access

gcodeguard runs a G-code preflight check on your computer before you send a file to a 3D printer. It replays the file in a simulator that knows how Marlin, Prusa, Klipper, RepRapFirmware, Bambu and UltiMaker firmware differ, and reports with line numbers what would go wrong: moves outside the machine, a nozzle driven below the bed, cold extrusion, commands that rewrite the printer's stored settings, extrusion that depends on the firmware, and files cut short in transfer.

It is one binary under 0.5 MB with no dependencies, for macOS, Linux (including Raspberry Pi) and Windows, and it is also a stdio MCP server. It reads a file or stdin and prints a report. It never connects to a printer and never changes the file. A 17.1 MB, 584,421-line print was checked in 0.24 s using 2.1 MB of memory (Apple M4 Max, macOS 27.3).

On a Mac, [GCodeGuard for Mac](#gcodeguard-for-mac) runs the same checks in a window, on many files at once.

## Try it

<details>
<summary>简体中文 · Español · Português (Brasil) · Français · العربية</summary>

**简体中文**　解压[下载的压缩包](https://github.com/raydeoliveira/gcodeguard/releases/latest)，在解压目录中运行下面的命令。示例文件按 MK4S 切片，部分移动超出了 Ender-3 的行程。退出码 1 表示检查发现了问题。程序只读取文件，不会连接打印机。

**Español** · Descomprime la [descarga](https://github.com/raydeoliveira/gcodeguard/releases/latest) y ejecuta el comando en esa carpeta. El ejemplo se preparó para una MK4S y supera el recorrido de una Ender-3. El código de salida 1 indica que se detectó el problema. El programa solo lee el archivo y no se conecta a la impresora.

**Português (Brasil)** · Extraia o [arquivo baixado](https://github.com/raydeoliveira/gcodeguard/releases/latest) e execute o comando nessa pasta. O exemplo foi fatiado para uma MK4S e ultrapassa o curso da Ender-3. O código de saída 1 indica que o programa detectou o problema. Ele apenas lê o arquivo, sem se conectar à impressora.

**Français** · Décompressez [l’archive](https://github.com/raydeoliveira/gcodeguard/releases/latest) et lancez la commande dans le dossier extrait. Le fichier préparé pour une MK4S dépasse la course d’une Ender-3. Le code de sortie 1 indique que le contrôle a détecté le problème. Le programme lit le fichier sans se connecter à l’imprimante.

**العربية** · فك ضغط [الملف](https://github.com/raydeoliveira/gcodeguard/releases/latest) وشغّل الأمر من المجلد الناتج. أُعدّ المثال لطابعة MK4S ويتجاوز حدود حركة طابعة Ender-3. يشير رمز الخروج 1 إلى اكتشاف المشكلة. يقرأ البرنامج الملف دون الاتصال بالطابعة.

macOS · Linux

```sh
./gcodeguard check examples/wrong-printer.gcode --machine ender3
```

Windows PowerShell

```powershell
.\gcodeguard.exe check examples\wrong-printer.gcode --machine ender3
```

`MOVE_OUTSIDE_TRAVEL` · `MACHINE_MISMATCH`

</details>

Three small example files ship with every install. This one was sliced for an Original Prusa MK4S; check it against an Ender-3:

```bash
brew install raydeoliveira/tap/gcodeguard
cd "$(brew --prefix)/share/gcodeguard/examples"
gcodeguard check wrong-printer.gcode --machine ender3
```

<!-- doc-test: cwd=examples exit=1 args=check wrong-printer.gcode --machine ender3 -->
```text
gcodeguard check: FAIL  wrong-printer.gcode
[...]
machine   ender3: Creality Ender-3 / Pro / V2 / Neo (builtin)
bed       X 0..220 Y 0..220 mm, height 250 mm; travel X 0..235 Y 0..235 Z 0..250 mm (exact)
limits    nozzle 260 C, bed 110 C
firmware  marlin (machine-profile); extruder mode g90-g91-also-set-extruder-mode
slicer    PrusaSlicer 2.9.0; printer MK4S; material PETG
declared  time 12s; filament 9.4 mm

ERROR    MOVE_OUTSIDE_TRAVEL  4x  lines 12-15
  A move targets a position outside the machine's travel limits.
  line 12: Y-3.000 is outside 0.000..235.000
  line 13: Y-3.000 is outside 0.000..235.000
  line 14: X240.000 is outside 0.000..235.000
  ... and 1 more
  fix: The file was probably sliced for a larger printer. Re-slice for this machine, or pass the
       right --machine / --bed.

WARNING  MACHINE_MISMATCH  1x  file-level
  The slicer metadata names a different printer or bed size than the one being checked.
  file: sliced for 'MK4S' (prusa-mk4), checked as ender3
  fix: Re-slice with this printer's profile; start G-code, temperatures and limits differ between
       machines.
[...]
FAIL: 1 error, 2 warnings, 0 info
```

The process exits 1. Without `--machine`, gcodeguard takes the printer from the slicer's own comments, checks the file against the MK4S it was sliced for, and exits 0 with one warning about the purge line.

The other two examples:

| Command | Result |
|---|---|
| `gcodeguard check untrusted-download.gcode --machine ender3` | exit 1: `EEPROM_WRITE` (`M502` then `M500` wipes the stored calibration), `CALIBRATION_CHANGED` (`M92`), `SOFT_LIMITS_DISABLED` (`M211 S0`) |
| `gcodeguard check mixed-extruder-mode.gcode --firmware marlin --bed 220,220,250` | exit 1: `E_MODE_FIRMWARE_DEPENDENT`. The file sets `M83` before `G90`. Marlin 2 then treats E as absolute and feeds 1 mm in total; Marlin 1, Prusa firmware, Klipper and RepRapFirmware feed 3 mm. `marlin` does not say which Marlin, so the amount is unknown |
| `gcodeguard check mixed-extruder-mode.gcode --firmware klipper --bed 220,220,250` | exit 0: the same finding as a note, because on Klipper the amount is known (3 mm) |

Not using Homebrew? The examples are in the `examples/` folder of each release archive and of this repository.

## GCodeGuard for Mac

GCodeGuard for Mac checks up to 64 G-code files against the printers you select. Each finding comes with its line numbers, and you can save the results as a text or JSON report. The app is free and works offline. Three sample files with deliberate problems are included.

[Download GCodeGuard for Mac 0.1.2](https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/Gcodeguard-macOS-arm64.zip) (1.1 MB). It needs an Apple Silicon Mac with macOS 14 or later. The interface comes in English, Spanish, Brazilian Portuguese, French, Japanese, Simplified Chinese and Arabic.

If a file sets `M83` before `G90`, Marlin 2 goes back to absolute extrusion and can feed too little plastic. The app marks such files for review. Version 0.1.1 of the command-line tool prints the same finding as a note and lets the file pass. A pass can't guarantee a safe print, so keep the printer's own protections on.

Homebrew users can run `brew install --cask raydeoliveira/tap/gcodeguard-app` instead.

macOS blocks the first launch because the app is not notarized by Apple. If you downloaded the ZIP, check it before you extract it. The result should be `f855568464a97db5eb55bf857f7e456f530bee55706f989a9efa4513c20f228b`.

```sh
shasum -a 256 Gcodeguard-macOS-arm64.zip
```

Open the app once, then choose **Open Anyway** under **System Settings → Privacy & Security**.

## What it checks, and what it does not

51 rules (`gcodeguard rules` prints them all with their default severity):

| Area | What is reported | Rule ids |
|---|---|---|
| Machine envelope | moves outside the travel limits, nozzle below Z0, extrusion off the bed, moving before homing, software endstops switched off | `MOVE_OUTSIDE_TRAVEL` `Z_BELOW_BED` `EXTRUSION_OUTSIDE_BED` `MOVE_BEFORE_HOMING` `SOFT_LIMITS_DISABLED` `POSITION_OVERRIDE` |
| Heat | extruding cold or without waiting, temperatures above the machine's limit, heaters left on at the end | `COLD_EXTRUSION` `EXTRUDE_BEFORE_HEAT_WAIT` `NOZZLE_TEMP_OVER_LIMIT` `BED_TEMP_OVER_LIMIT` `HEATERS_LEFT_ON` `COLD_EXTRUSION_ALLOWED` |
| Commands that change the printer | saved or reset settings, calibration changes, firmware update, files written or deleted on the SD card, host commands, pin writes, network settings | `EEPROM_WRITE` `CALIBRATION_CHANGED` `FIRMWARE_UPDATE` `SD_FILE_OP` `HOST_COMMAND` `PIN_WRITE` `NETWORK_CONFIG` `PRINTER_HALT` |
| Firmware differences | extrusion amounts that depend on the firmware, commands another firmware family does not understand, arcs, lines longer than Marlin's command buffer | `E_MODE_FIRMWARE_DEPENDENT` `E_MODE_NOT_DECLARED` `FOREIGN_FIRMWARE_COMMAND` `ARC_SUPPORT_REQUIRED` `LINE_EXCEEDS_FIRMWARE_BUFFER` |
| File integrity | truncated files, bad line checksums, unexpanded slicer placeholders, filament totals that disagree with the slicer's own figure, a file sliced for another printer | `FILE_TRUNCATED` `CHECKSUM_MISMATCH` `UNEXPANDED_PLACEHOLDER` `FILAMENT_TOTAL_MISMATCH` `MACHINE_MISMATCH` `NOT_GCODE` |

It also prints statistics (`gcodeguard stats` prints only these): layers, extents, filament per tool, a time estimate, top speeds, peak volumetric flow and temperatures.

What it reads from the file so you do not have to say it: printer model, bed size, firmware flavour, filament and declared totals from PrusaSlicer, SuperSlicer, OrcaSlicer, Bambu Studio, Cura, Simplify3D, ideaMaker, KISSlicer, Kiri:Moto and Slic3r comments. 46 machine profiles are built in (`gcodeguard machines`); any other printer is `--bed X,Y,Z` or `--bed-round D,Z`.

**Creality profiles added in 0.1.1.** A move to X295 fits a K2 Pro but exceeds the K2’s estimated travel. Use `--machine k2`, `--machine k2-pro` or `--machine ender3-v3-plus` to check a file against the printer you plan to use. Run `gcodeguard machines` to see which profiles your version includes.

Build volumes and temperature limits come from Creality’s [K2 comparison](https://store.creality.com/blogs/buying-guides/creality-k2-plus-vs-k2-pro-vs-k2) and [Ender-3 V3 Plus specifications](https://www.creality.com/ae/support/creality-ender-3-v3-plus). The simulator assumes Klipper motion semantics for these profiles and estimates travel from the build volume.

**Limits you should know before relying on it:**

- A pass means no rule fired. It is not a guarantee that the print is safe or will succeed. Keep the printer's own protections on.
- It sees only the file. Macro bodies (`START_PRINT`, `PRINT_START`, Klipper `gcode_macro`), the live nozzle temperature and the printer's real travel limits are outside its view; a file that calls an unknown macro gets an `OPAQUE_MACRO` note and the checks that depended on it are relaxed.
- Machine profiles come from published specifications. Two (`prusa-mk3s`, `ender3`) use the stock firmware's exact travel limits; the other 44 use the build volume plus an allowance and say `est.` in `gcodeguard machines`. No profile has been confirmed by a print on the physical machine.
- The rules were developed against the documented behaviour of each firmware and against hand-written fixtures modelled on each slicer's start G-code and headers. They have not yet been run over a large corpus of real print files, so false positives are possible. Reporting one takes a minute: use the "False positive or missed problem" issue form.
- CNC, laser and plotter programs get syntax, units, feed and travel checks only (`--dialect cnc`). Resin printer files are not G-code and are not supported.
- Bambu Lab vendor commands are parsed and followed for motion, but not judged.
- The time estimate uses a trapezoid planner with one acceleration value. It excludes heating, homing and probing, and it is not calibrated against any printer.

## Install

| Platform | Archive | Notes |
|---|---|---|
| macOS 11 or later, Apple Silicon | `gcodeguard-0.1.1-macos-arm64.tar.gz` | links only `libSystem` |
| macOS 11 or later, Intel | `gcodeguard-0.1.1-macos-x86_64.tar.gz` | |
| Linux x86_64 | `gcodeguard-0.1.1-linux-x86_64.tar.gz` | static (musl): no glibc version to match |
| Linux arm64 (Raspberry Pi OS 64-bit) | `gcodeguard-0.1.1-linux-arm64.tar.gz` | static |
| Linux armv7 (Raspberry Pi OS 32-bit) | `gcodeguard-0.1.1-linux-armv7.tar.gz` | static |
| Windows 10 or later, x86_64 | `gcodeguard-0.1.1-windows-x86_64.zip` | |

Homebrew (macOS and Linux):

```bash
brew install raydeoliveira/tap/gcodeguard
```

Linux or Raspberry Pi without Homebrew (replace `arm64` with `x86_64` or `armv7`):

```bash
curl -fLO https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/gcodeguard-0.1.1-linux-arm64.tar.gz
curl -fLO https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/SHA256SUMS.txt
sha256sum --ignore-missing -c SHA256SUMS.txt
tar -xzf gcodeguard-0.1.1-linux-arm64.tar.gz
sudo install -m 0755 gcodeguard-0.1.1-linux-arm64/gcodeguard /usr/local/bin/gcodeguard
```

macOS without Homebrew: the same steps with `gcodeguard-0.1.1-macos-arm64.tar.gz` (or `macos-x86_64`) and `shasum -a 256 --ignore-missing -c SHA256SUMS.txt`. The binaries are ad-hoc signed, not notarized: a copy downloaded with a browser is quarantined by macOS until you run `xattr -d com.apple.quarantine gcodeguard`; `curl` and Homebrew do not set the quarantine flag.

Windows (PowerShell):

```powershell
Invoke-WebRequest https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/gcodeguard-0.1.1-windows-x86_64.zip -OutFile gcodeguard.zip
Expand-Archive gcodeguard.zip -DestinationPath .
(Get-FileHash gcodeguard.zip -Algorithm SHA256).Hash   # compare with SHA256SUMS.txt on the release page
.\gcodeguard-0.1.1-windows-x86_64\gcodeguard.exe --version
```

Uninstall: `brew uninstall gcodeguard`, or delete the binary. gcodeguard writes no configuration, cache or state files.

## Use it where files are made and sent

**From a shell or a script.** The exit code is the verdict, so an upload can depend on it:

```bash
gcodeguard check part.gcode --machine ender3 && cp part.gcode /media/sdcard/
gcodeguard check part.gcode --fail-on warning      # warnings also exit 1
gcodeguard check - --bed 220,220,250 < part.gcode  # stdin
```

**From a slicer.** PrusaSlicer can run a command on every exported file (Print settings, Output options, Post-processing scripts; SuperSlicer and OrcaSlicer have the same setting). PrusaSlicer appends the path of the G-code file as the last argument, and gcodeguard accepts its flags before the file, so the line is:

```text
/opt/homebrew/bin/gcodeguard check --machine prusa-mk4
```

The argument order was tested from a shell. We have not yet run gcodeguard from inside a slicer; if you do, a note in [Discussions](https://github.com/raydeoliveira/gcodeguard/discussions) about what the slicer shows when the check fails is welcome.

**From an AI agent.** See the next two sections.

## JSON output for scripts and agents

Every command takes `--json` and prints one envelope on stdout:

```bash
gcodeguard check wrong-printer.gcode --machine ender3 --json
```

<!-- doc-test: cwd=examples exit=1 json=1 args=check wrong-printer.gcode --machine ender3 --json -->
```json
{
  "schema_version": 1,
  "ok": false,
  "data": {
    "verdict": "fail",
    "summary": {"errors": 1, "warnings": 2, "infos": 0},
    "findings": [
      {
        "rule": "MOVE_OUTSIDE_TRAVEL",
        "severity": "error",
        "count": 4,
        "first_line": 12,
        "last_line": 15,
        "samples": [{"line": 12, "detail": "Y-3.000 is outside 0.000..235.000"}]
      }
    ]
  },
  "error": {"code": "PREFLIGHT_FAILED", "message": "1 error, 2 warnings"}
}
```

The envelope above is abridged: `data` also carries `file` (with its SHA-256), `machine`, `firmware`, `dialect`, `slicer` and `stats`, and every finding has `message`, `hint` and up to `--max-samples` sample lines. `gcodeguard --describe` prints the commands, flags, error codes and exit codes as JSON; `gcodeguard rules --json` and `gcodeguard machines --json` print the catalogs.

## MCP server

`gcodeguard mcp` is a stdio MCP server (JSON-RPC 2.0, one message per line, protocol versions `2024-11-05` to `2025-11-25`). It has four read-only tools: `gcode_check`, `gcode_stats`, `list_machines` and `list_rules`. `gcode_check` takes either `path` (a file on the machine) or `gcode` (the text itself), so an agent can check G-code it has just written before sending it anywhere.

Claude Desktop on macOS or Windows: download `gcodeguard-0.1.1.mcpb` from the [release page](https://github.com/raydeoliveira/gcodeguard/releases/tag/v0.1.1) and open it. The bundle carries a universal macOS binary and a Windows x86_64 binary.

Any other client, with gcodeguard on the `PATH`:

```bash
claude mcp add gcodeguard -- gcodeguard mcp     # Claude Code
```

```json
{
  "mcpServers": {
    "gcodeguard": { "command": "gcodeguard", "args": ["mcp"] }
  }
}
```

Agent instructions for the CLI are in [SKILL.md](SKILL.md):

```bash
npx skills add raydeoliveira/gcodeguard
```

## Safety

- Read-only by construction: it opens the named file (or stdin) for reading and writes to stdout and stderr. It opens no sockets and no serial ports, runs no other program and keeps no state between runs. `--dry-run` and `--yes` are accepted and do nothing, so agent harnesses that always pass them keep working.
- G-code is treated as untrusted input. Text copied from the file into a report has every byte outside printable ASCII replaced, so a file cannot send terminal escape sequences through the report. Limits on line length, stdin size and MCP message size are listed in [SECURITY.md](SECURITY.md).
- The test suite runs under AddressSanitizer and UndefinedBehaviorSanitizer and includes a mutation fuzzer for the analyzer.

## Exit codes and CLI reference

| Code | Meaning |
|---|---|
| `0` | pass, or a verdict below `--fail-on` |
| `1` | the check failed (`PREFLIGHT_FAILED`), the input is not G-code, or a read or output error |
| `2` | usage error, invalid value, or the input was not found or is not a regular file |
| `4` | permission denied reading the input |

```text
gcodeguard check <file|-> [options]   full preflight report
gcodeguard stats <file|-> [options]   statistics only (no findings, no verdict)
gcodeguard machines                   built-in machine profiles
gcodeguard rules                      rule catalog
gcodeguard mcp                        stdio MCP server
gcodeguard --describe | --version | --help
```

The options most files need: `--machine ID`, `--bed X,Y[,Z]`, `--firmware marlin|marlin1|marlin2|prusa|klipper|rrf|bambu|griffin`, `--fail-on error|warning`, `--skip RULE[,RULE]` and `--json`. `gcodeguard --help` lists all of them with their ranges and defaults.

## License and support

- Questions and results from real printers: [Discussions](https://github.com/raydeoliveira/gcodeguard/discussions). Wrong findings and bugs: [Issues](https://github.com/raydeoliveira/gcodeguard/issues). Vulnerabilities: see [SECURITY.md](SECURITY.md).
- gcodeguard is free to use, including commercially and in CI or agent sandboxes. The source code is not published.
- Other hardware tools by the same author, each a command-line tool with an MCP server: [raymonddeoliveira.com/software](https://www.raymonddeoliveira.com/software).

Documentation, examples, packaging manifests, Dockerfiles, and skill files in this public distribution repository are licensed under the [MIT License](LICENSE). Compiled release binaries and private source code remain proprietary under [COMMERCIAL_LICENSE.md](COMMERCIAL_LICENSE.md).
