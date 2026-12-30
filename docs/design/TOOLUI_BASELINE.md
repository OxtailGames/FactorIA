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

### The editor without Dear ImGui, against 0.83.0 (2026-12-30)

Release builds of both, the same machine and window as above, 5 runs of each in turns (the figures are medians of the
runs), lid closed with the window still drawing, other builds on the machine (load average between 6 and 9). 0.83.0 has
no probe for `--input`, so it was measured with one added for the measurement only; its gestures aim at its own
Hierarchy and Inspector. Memory is the footprint.

What got worse:

| | 0.83.0 (Dear ImGui) | Without it |
|---|---|---|
| Program | 149.1 MB | 165.3 MB (1.11 times) |
| Program, stripped | 121.3 MB | 132.5 MB (1.09 times) |
| Program, stripped and compressed (its share of a package) | 56.7 MB | 61.8 MB (1.09 times) |

Processor time of the frame after an event, empty scene and example, medians over the four gestures: 0.49 to 0.80 ms
before, 0.70 to 1.01 ms now (1.1 to 1.5 times), within the budget of 2 ms. The slowest single event of the first gesture
(the one that starts after a rest) took 10 to 12 ms from event to frame with an empty scene and with 100,000 entities,
against 4 ms with an empty scene before; its processor time was at most 1.34 ms, so the rest was waiting.

What got better or stayed:

| | 0.83.0 (Dear ImGui) | Without it |
|---|---|---|
| Idle frames a second, empty and example | 59.8 | 0.0 |
| Idle processor (% of one CPU), empty / example | 6.9 / 10.4 | 0.0 / 0.0 |
| Memory after a minute, empty / example | 229 / 242 MB | 174 / 178 MB |
| Memory at 60 s / after 10 minutes, example (one run each, side by side) | 243 / 260 MB | 199 / 199 MB |
| Start to first frame (runs from 320 to 800 ms for both) | 617 ms | 579 ms |

Input to submitted frame, processor time, median / 99th percentile / worst in milliseconds:

| | empty, before | empty, now | example, before | example, now | 100,000 entities, before | now |
|---|---|---|---|---|---|---|
| Pointer over the Hierarchy | 0.51 / 1.03 / 1.07 | 0.70 / 0.83 / 1.04 | 0.71 / 1.96 / 2.04 | 0.99 / 1.15 / 1.31 | 26.2 / 30.0 / 30.9 | 0.74 / 0.89 / 1.12 |
| Splitter dragged | 0.66 / 1.01 / 1.04 | 0.73 / 0.89 / 0.95 | 0.75 / 1.98 / 2.11 | 1.01 / 1.27 / 1.33 | 26.6 / 32.2 / 32.8 | 0.78 / 0.95 / 1.04 |
| Tab moved | 0.52 / 0.90 / 1.06 | 0.71 / 0.90 / 0.91 | 0.80 / 1.91 / 1.95 | 1.01 / 1.29 / 1.36 | 26.7 / 32.1 / 32.4 | 0.72 / 0.94 / 1.02 |
| Hierarchy scrolled | 0.49 / 0.80 / 0.85 | 0.72 / 0.82 / 0.93 | 0.67 / 1.48 / 1.56 | 0.99 / 1.12 / 1.27 | 26.4 / 29.4 / 30.0 | 0.78 / 0.95 / 1.01 |

Over the 5 runs of the new editor no event took more than 1.94 ms of processor time. The wall time of one event, with
100,000 entities in the first run, was 36.8 ms (1.12 ms of processor at most in that gesture).

Budgets that need no clock are tests of `fa_test_editor`: every panel costs no frame once still
(`closing_tests.cpp`), ten idle seconds draw nothing and every frame has a name (`frame_policy_tests.cpp`), a tree over
100,000 entities declares only the rows on screen (`hierarchy_tests.cpp`), 50,000 files read only what is shown
(`project_browser_tests.cpp`), an unchanged Model panel allocates nothing (`model_panel_tests.cpp`) and a still time bar
asks the heap fewer than 60 times a build (`timebar_panel_tests.cpp`, where allocations are counted). The times above
are what no test checks.

## Windows and Linux

Not measured yet: run the script there and add a table like the one above.
