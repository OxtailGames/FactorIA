# Colours, gradients and plots

Three widgets of the [tools' own interface](TOOLUI.md): a colour field with its picker and a gradient editor
(`fa/toolui/widgets/pickers.h`), and plots (`fa/toolui/widgets/plot.h`). What every widget does the same way is in
[TOOLUI_WIDGETS.md](TOOLUI_WIDGETS.md). The host keeps the values: a widget is given one and returns the one to keep.

## Colour field

`color_field` shows a swatch and the hex of a colour; pressing it opens a picker under it:

- A square (saturation across, value up) and a hue bar.
- A slider and a number for red, green and blue (0 to 255), or for hue (degrees), saturation and value (per cent),
  and one for alpha over checkers (`alpha`).
- Intensity in stops (`hdr`): each stop doubles the light, from 0 to 10. A colour over 1 opens as its brightest
  channel at 1 and the stops over it. `linearLight` says what a stop doubles: the light of the colour (a project that
  lights in linear) or its stored numbers.
- Hex, typed in or out: `#RGB`, `#RGBA`, `#RRGGBB` or `#RRGGBBAA`, the `#` optional. Anything else is refused.
- The same colour said in words as sRGB (0 to 255) and as linear light (0 to 1).
- The colour the picker opened with (press it to go back to it), the project's `palette` (at most 128) and the last
  10 colours used in this window.
- The dropper, when the host gives one (`dropper`). The next press anywhere, or Enter at a cursor moved with the arrows
  (Shift: 10 pixels), asks the host for the colour at that pixel; Escape leaves the dropper. The host answers when it
  can, a frame later or more, on the interface's thread. The widget never reads the GPU and never waits.

Everything done while the picker is open is **one edit** of the field: `changed` as it happens, `committed` when the
picker closes, and Escape closes it with `cancelled` and the value it opened with. A value set from the registry with
the picker closed is an edit of its own. If the host gives another value while the picker is open (an undo, another
selection), the edit in course is cancelled and that value is the one Escape goes back to; the `cancel` carries it, so a
host that applies what it is told does not put the old one over it.

The edits carry the colour exactly, not in hex: `[r, g, b, a]` (4 decimals), or `{"r": 2, "g": 1, "b": 1, "a": 1}` when a
channel is over 1 (brighter than white), because the engine reads an array with one as 0 to 255. The registry and a tree
from data take either form, and hex.
In the hex field, Escape first puts back what was typed, and with nothing typed closes the picker.

Keys in the square and the bars: the arrows step (Shift: a tenth of the step), Home and End go to the ends.

## Gradient editor

`gradient_editor` edits the engine's `fa::Gradient` as two rows of stops, alpha above the strip and colour below it. The
engine stores keys of colour and alpha together: a key is made wherever either row has a stop, and reading a gradient
back leaves out the stops that say nothing new. The strip is drawn with `Gradient::eval`.

- A press on a row takes the stop under it, or adds one there and drags it.
- Keys of a row: Left and Right move the stop by 1% (Shift: 0.1%), Up, Down, Page Up and Page Down take the stop before
  or after, Home and End the first or the last, Insert or Enter add one halfway to the next, Delete or Backspace remove
  it.
- **Add stop**, **Remove stop** and **Space evenly** act on the row last used: the last one pressed or given a key, not
  one the focus only goes through. The last stop of a row stays.
- The chosen stop has its position in a field and either a colour field (colour row) or its alpha from 0 to 255.
- A gradient takes at most 16 keys (`kMaxCurveKeys`), shared by the two rows; an add or a move that would make more is
  refused, and a line under the editor says so.
- `hdr` lets the colours of the stops be brighter than white. A stop that already is keeps its intensity without it.

A drag, a key, a button or a typed value is one edit of the editor, and so is all that is done with the colour of a
stop while its picker is open; a press on a row ends that one first. Two stops at the same place are a hard edge. The
engine's gradients blend linearly between keys and have no other blend mode, so the editor offers none.

## Plots

`plot` draws up to 16 series as lines, stacked bars or stacked areas (`PlotKind`). The samples are read while the widget
is declared and are not kept; the host raises `revision` when they change. Without a new revision, size or theme the
picture of the last time is drawn again, and a still plot asks for no frame.

- At most one column per pixel. A line keeps the smallest and the largest sample of each column, in their order
  (`decimate_minmax`); stacked bars and areas keep the largest total, so no peak of the total is lost.
- In a stacked plot negative values count as 0; a value that is not finite counts as 0 everywhere. Of a series longer
  than 1,048,576 samples the last ones are drawn.
- `min`, `max` and `budget` (a line across) set the axis; by default it goes from 0 (or the smallest value) to a little
  over the largest.
- The pointer reads a sample: the legend shows each series' value there (else the last one). A drag selects a range;
  `selection` is the host's to keep. A press without a drag clears it.
- Keys: Left and Right move the cursor by a sample, Page Up and Page Down by a tenth, Home and End to the ends; with
  Shift they extend the range, and Escape clears it.

In a tree from data a series takes at most 20,000 values.

## Properties in a tree from data

### `colorField`

A colour, with a picker that opens under it.

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | color | `"#FFFFFF"` | The colour, in hex or as an edit reports it. |
| `alpha` | bool | `true` | false: it has no transparency. |
| `hdr` | bool | `false` | Brighter than white, in stops. |

### `gradientEditor`

The stops of colour and of alpha of a gradient.

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | gradient | `black to white` | The keys, [[t, colour], ...], t from 0 to 1. |
| `hdr` | bool | `false` | Stops brighter than white. |

### `plot`

A plot of samples, with the value under the cursor and a selected range.

| Property | Type | Default | What it is |
|---|---|---|---|
| `series` | series | none | What it draws: a list of {"name", "values": [numbers]}. |
| `style` | enum: `line`, `bars`, `stacked` | `"line"` | Lines, stacked bars or stacked areas. |
| `unit` | string | none | Written after the values. |
| `min` | number | none | The bottom of the axis; 0 or the smallest value. |
| `max` | number | none | The top of the axis; the largest value. |
| `budget` | number | none | A line across at this value. |
