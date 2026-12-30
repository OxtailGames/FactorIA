# The editor's window: baseline numbers

What the editor's window costs, measured with `scripts/editor-baseline.sh` (Windows: `editor-baseline.ps1`). The script
writes one JSON file with the time to the first frame, the processor time of an idle editor over 30 s with an empty
scene and with an example game open, frames a second and milliseconds a frame in that time, resident memory after a
minute and the size of the program. It opens real windows, so it needs a display that draws; without one the window
numbers are null.

```bash
scripts/editor-baseline.sh --factoria build/release/tools/cli/factoria --out baseline.json
```

On macOS the file also has `footprintMB`, the memory charged to the process with its compressed pages: `residentMB`
moves by tens of megabytes with the pressure on the machine, so compare memory by the footprint.

The numbers compare changes to the editor on one machine. They say nothing about another machine or backend, and no
test fails on them.

`--input` (`-InputLatency`) measures input latency instead. Fifteen seconds after its start the editor gives its own
window events, one after each frame, and times each from the event to the frame it caused being submitted, without the
wait for the display's picture: the pointer over the Hierarchy, the tallest splitter dragged, the Inspector's tab dragged
into the Hierarchy's group and out again, and the wheel over the Hierarchy. It does so with an empty scene, with the
example game and with a scene of `--entities` entities (100000). `wallMs` and `cpuMs` (the window's thread; not on Windows) are median, 99th
percentile and worst. The budgets are 2, 4 and 8 ms of processor time.

```bash
scripts/editor-baseline.sh --factoria build/release/tools/cli/factoria --input --out input.json
```

## macOS, Apple silicon

10 CPUs, Metal, Release build, window of 2880x1720 pixels (scale 2), example `sky-hopper`, 2026-12-25. Other builds ran
on the machine during the measurements (load average between 6 and 14), so read the milliseconds with that in mind.

| | empty, every frame | empty, on demand | example, every frame | example, on demand |
|---|---|---|---|---|
| Processor, idle (% of one CPU) | 6.0 | 1.3 | 7.6 | 1.5 |
| Frames a second | 59.9 | 3.4 | 59.6 | 4.6 |
| Milliseconds a frame | 0.43 | 0.69 | 0.68 | 2.5 |
| Resident memory after a minute | 124 MB | 148 MB | 171 MB | 171 MB |

"Every frame" is the editor before it drew on demand. A settled editor draws 2 frames a second (its polls); the frames
of the table include what was still going on 30 s after the start. A frame after a sleep costs more than one of a
running loop.

Start to first frame: 440 ms before, 609 ms after (medians of 3, taken an hour apart). The difference is the machine's:
two builds of the same day's sources, one with draw on demand, the input method and the appearance watch turned off,
started in turns, both took 570 to 620 ms, and both held 166 MB after 40 s. Program: 156 MB (128 MB stripped).

### Without the heartbeat (2026-12-26)

The editor no longer draws to look around: what is pending asks for its own frame (`editor.frames`, and `causes` in the
script's output, say who). Same machine and window, measured with a Debug `-O1` build, so only the idle numbers compare:

| Idle, 30 s | empty | example |
|---|---|---|
| Processor (% of one CPU) | 0.0 | 0.0 |
| Frames a second | 0.0 | 0.0 |
| Resident memory after a minute | 161 MB | 167 MB |

No frame ran in either scene, so there is no cause to list. A Mac in use during the 30 s shows frames that are not the
editor's own (pointer and focus events, and the panels' look at their files when the focus comes back).

### The frame on the engine's toolkit (2026-12-26)

The editor whose frame (toolbar, dock, status line) is the toolkit's, with the ImGui panels inside. Same machine and
window size; other builds ran during the runs.

Memory charged to the process (`footprintMB`) 60 to 70 s after the start, two runs where there are two numbers. "ImGui
editor" is 0.80.0, the version before the frame:

| Footprint | empty | example |
|---|---|---|
| ImGui editor | 237, 234 MB | 246, 247 MB |
| New frame, fonts read whole and atlases keeping their pictures | 209 MB | 194 MB |
| New frame now | 190, 190, 172 MB | 175, 175, 175 MB |

The heap in use, counted inside the program, went from 39 to 26 MB (ImGui editor: 29 to 31 MB). The program is 151 MB
(123 MB stripped), the first frame came after 347 ms (median of 3; 430 ms before the fonts and atlases changed), and an
idle window drew 0 frames and used 0.0 % of a processor in 30 s.

Input latency (`--input`, processor time of the window's thread, median / 99th percentile / worst, milliseconds):

| | empty scene | 100,000 entities |
|---|---|---|
| Pointer over the Hierarchy | 0.36 / 0.49 / 0.58 | 20.5 / 22.6 / 23.2 |
| Splitter dragged | 0.38 / 0.47 / 0.50 | 19.6 / 21.0 / 21.9 |
| Tab moved | 0.37 / 0.50 / 0.54 | 20.5 / 23.5 / 23.5 |
| Hierarchy scrolled | 0.44 / 0.53 / 0.59 | 20.0 / 21.9 / 22.1 |

With the large scene every frame is over the budgets. Timers inside the program put it on the ImGui Hierarchy panel
(21.8 ms of a 22.0 ms frame, median): it walks every entity and draws its rows without clipping. The rest of the frame
takes what it takes with an empty scene; the virtual tree that replaces that panel is what removes this cost.

## Windows and Linux

Not measured yet: run the script there and add a table like the one above.
