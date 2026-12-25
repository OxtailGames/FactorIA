# The editor's window: baseline numbers

What the editor's window costs, measured with `scripts/editor-baseline.sh` (Windows: `editor-baseline.ps1`). The script
writes one JSON file with the time to the first frame, the processor time of an idle editor over 30 s with an empty
scene and with an example game open, frames a second and milliseconds a frame in that time, resident memory after a
minute and the size of the program. It opens real windows, so it needs a display that draws; without one the window
numbers are null.

```bash
scripts/editor-baseline.sh --factoria build/release/tools/cli/factoria --out baseline.json
```

The numbers compare changes to the editor on one machine. They say nothing about another machine or backend, and no
test fails on them.

## macOS, Apple silicon

10 CPUs, Metal, Release build, window of 2880x1720 pixels (scale 2), example `sky-hopper`. Other builds ran on the
machine during the measurement (load average between 6 and 12), so read the milliseconds with that in mind.

### Before draw on demand (every frame, 2026-12-25)

| | empty scene | example open |
|---|---|---|
| Processor, idle (% of one CPU) | 6.0 | 7.6 |
| Frames a second | 59.9 | 59.6 |
| Milliseconds a frame | 0.43 | 0.68 |
| Resident memory after a minute | 124 MB | 171 MB |

Start to first frame: 440 ms (median of 3). Program: 156 MB (128 MB stripped).

## Windows and Linux

Not measured yet: run the script there and add a table like the one above.
