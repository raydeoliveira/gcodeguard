# Security policy: gcodeguard

## Reporting

Report a vulnerability privately through GitHub Security Advisories on
https://github.com/raydeoliveira/gcodeguard ("Report a vulnerability"), with the input file or the smallest
part of it that reproduces the problem. Please do not open a public issue for a crash or memory error.

## What gcodeguard trusts and what it does not

G-code files and MCP messages are untrusted input, and gcodeguard treats them as data only:

- It reads the named file or stdin and writes only to stdout and stderr. It opens no network sockets, no serial
  ports and no other files, runs no commands, and keeps no state between runs.
- A path is opened only after `stat()` reports a regular file. On POSIX it is opened with `O_NONBLOCK` and
  checked again with `fstat()`, so a FIFO or device swapped in between cannot block the process.
- Text taken from the file (slicer name, printer model, sample lines) is stored with every byte outside
  printable ASCII replaced by `?`, and the text report applies the same rule to everything it prints, so a
  file cannot send terminal escape sequences or start a new report line. JSON output is valid UTF-8: control
  characters are escaped and malformed UTF-8 becomes U+FFFD.

## Limits

| Input | Limit | Over the limit |
|---|---|---|
| One G-code line | 4096 bytes | the rest of the line is not read; a command line cut this way is reported (`MALFORMED_PARAMETER`) |
| stdin (`-`) | 512 MiB | refused with exit 2 before analysis; pass the file path instead |
| One MCP message | 96 MiB, which also bounds inline `gcode` | one `-32700` error; the rest of the line is discarded |
| MCP JSON | nesting depth 64, 1,048,576 values | `-32700` |

Memory use does not depend on file size: peak resident memory was 2.02 MB for a one-line file and 2.06 MB
for a 17.1 MB, 584,421-line file (macOS 27.3, Apple M4 Max).

## Testing

`make test` builds the unit suites and the CLI with AddressSanitizer and UndefinedBehaviorSanitizer (recovery
off, so any report fails the run) on macOS and Linux, then runs the end-to-end CLI and MCP tests and checks
the output quoted in the README against the binary. The suites
include a seeded mutation fuzzer for the analyzer (`tests/test_fuzz.c`, 1500 iterations per run). Mutated
slicer, firmware and CNC snippets must keep every report invariant, give the same report when the input
arrives in short reads, and turn an input that changes between the two passes into a read error. Longer runs:
`GG_FUZZ_ITERS=300000 GG_FUZZ_SEED=7 "$BUILD_DIR/gcodeguard_test"`.

The fuzzer found two defects before the first release, both fixed and covered by unit tests: skipping the
`NOT_GCODE` rule let a non-G-code file pass without being analyzed, and a declared print time large enough
to overflow became an infinite statistic.
