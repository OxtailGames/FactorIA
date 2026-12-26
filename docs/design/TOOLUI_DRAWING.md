# The tools' own interface: drawing, theme and icons

`tools/toolui` (`fa_toolui`, namespace `fa::toolui`) is the base of the developer tools' own interface. It draws with
`render::UiPainter` and depends on `fa_core`, `fa_platform` and `fa_render` only: no ImGui, no World, nothing of the
editor. Players never link it (the root `CMakeLists.txt` fails the configure when one does).

What a window is made of (the tree, layout, texts) is in [TOOLUI.md](TOOLUI.md). The drawing side holds three things,
and none of them is a widget:

| Header | What |
|--------|------|
| `fa/toolui/draw_list.h` | `DrawList`: shapes, lines, pictures and text quads as triangle lists, in layers |
| `fa/toolui/theme.h` | `Theme` and `ThemeState`: colours by role and the scales of sizes, as data |
| `fa/toolui/icons.h` | `Icon`, `rasterize_icon` and `IconAtlas`: the outline icons and the picture that caches them |

## Drawing

Every length and position is in **pixels of the framebuffer**, x to the right and y down, the same space as the text
API's. `DrawList::frame()` writes the vertices in display units (pixels / scale), which is what `UiPainter` and a
producer of lists of its own (ImGui's) use.

One frame, with a text atlas (`render::UiGlyphAtlas`) and the icons:

```cpp
icons.begin_frame();
list.begin({framebufferWidth, framebufferHeight, scale}, icons.white());
list.push_clip(panel);
list.rounded_rect(box, Radii(float(px(theme.radius(Radius::Small), scale))), theme.color(ColorRole::Raised));
icons.draw(list, Icon::Save, iconBox, px(theme.iconSize, scale), theme.color(ColorRole::Text));
list.glyphs(std::span<const render::UiGlyphQuad>(quads), [&](int page) { return glyphAtlas.view(page); });
list.pop_clip();
icons.flush(painter, &error);        // outside any pass, as the glyph atlas's flush
glyphAtlas.flush(painter, &error);
list.resolve_pages([&](int page) { return glyphAtlas.view(page); });  // pages the flush has just made
const render::UiFrame& frame = list.frame();
painter.upload(frame, &error);       // then painter.draw(swapchain, frame) inside the window pass
```

- **Shapes**: `rect`, `rounded_rect` (a radius per corner), `border` (inside the edge; width 1 is one pixel of the
  device at any scale), `line`, `polyline`, `cubic`, `arc`, `circle`, `fill_convex`, `fill_polygon` (simple concave
  outlines, by ear clipping), `shadow` (soft, for what floats), `checkerboard`.
- **Pictures**: `image` (tint, uv, nearest), `nine_slice` (insets in texels), `glyphs` (any quad type with the fields
  of `GlyphQuad`, such as `render::UiGlyphQuad`) and `quad`.
- **Edges** are antialiased by a fringe one pixel wide centred on the outline. An axis-aligned rectangle or border on
  whole pixels is exactly crisp. A 1 px `line` is crisp when its coordinates end in .5 (the middle of a row). A shape or
  a line thinner than a pixel is drawn one pixel wide and fainter.
- **Clips** are a stack per layer, intersected and rounded to whole pixels. An empty clip drops everything until its
  `pop_clip()`. `visible(rect)` lets a widget skip its work.
- **Layers** are `Content`, `Overlay` (popups) and `Tooltip`, drawn in that order whatever the order of the calls.
  `frame(others, below)` places another producer's lists just above the layer `below`.
- **Commands**: consecutive shapes with the same picture, filter and clip are one draw command. Solid shapes sample the
  `WhiteTexel` given to `begin()`: with `IconAtlas::white()` they share their command with the icons. A command that
  would pass what 16-bit indices reach is split.
- **Bad input** (not finite, out of range) and anything past a cap (`DrawList::kMax*`, all work counts) draws nothing
  and is counted in `dropped()`. Nothing asserts.

## The theme

A widget names a role or a step, never a colour or a number.

- `ColorRole`: surfaces (`surface`, `sunken`, `raised`, `hover`, `pressed`), lines (`line`, `lineStrong`), text
  (`text`, `textDim`, `textOff`), `selected`, `selectedLine` and `onSelected`, `play` and `onPlay`, `danger`, `ok`,
  `focus`, `shadow`, `checkerA` and `checkerB`.
- `Theme::syntax`: the colours of code (`keyword`, `string`, `number`, `comment`, `type`, `function`, `punctuation`;
  plain code is `text`). None is amber, and `theme_problems` asks 3:1 of each on `sunken`.
- Scales, in logical units (`px(value, scale)` gives whole pixels): fonts 11, 12, 13, 16, 22 (`FontStep`), spacing
  2, 4, 6, 8, 12, 16, 24 (`Space`), radii 0, 3, 5, 8 (`Radius`); `focusWidth`, `iconSize`, `shadowBlur`. `lineWidth` is
  in pixels of the device.
- Two built-in themes, `Theme::graphite()` (dark) and `Theme::light()`. Amber is used by `selected` and `selectedLine`
  only.
- `theme_problems(theme)` lists what is not readable: text on every surface at 4.5:1 and dim text at 3:1; `danger` and
  `ok` at 4.5:1, the focus ring and the selection mark at 3:1 on `surface`, `sunken` and `raised`; the text on
  `selected` and on `play` at 4.5:1. Disabled text is not checked.

`ThemeState` holds a dark and a light theme and which one is shown: `set_dark` chooses, `set_follow_system(true)` follows
what the platform reports through `set_system_dark`. `generation()` grows when a redraw is needed.

### A theme as JSON

```json
{
  "base": "dark",
  "name": "Midnight",
  "colors": { "surface": "#101418", "focus": "#d0e0ff" },
  "syntax": { "keyword": "#c49bd8", "comment": "#8a8e96" },
  "fonts": { "body": 13 },
  "spaces": { "x8": 10 },
  "radii": { "medium": 6 },
  "lineWidth": 1,
  "focusWidth": 2,
  "iconSize": 16,
  "shadowBlur": 16
}
```

Every key is optional; what is not written comes from the built-in theme of `base` (`dark` or `light`). Colours are
`#rrggbb` or `#rrggbbaa`. An unknown key or a bad value is an error that names its JSON pointer and suggests the right
one. `ThemeState::load_json` puts the theme in the slot of its `base` and leaves both as they were on an error (at most
64 KB). `theme_to_json` writes the full form.

## Icons

The icons are outlines of our own, written as data in `tools/toolui/src/icons.cpp` on a 16 px grid with a 1.5 px line.
`Icon` lists them; `icon_name` and `icon_from_name` convert ("folder-open"). An icon is rasterized at the pixel size
it is shown at (never a scaled picture) and takes its colour when drawn.

`IconAtlas` is one 512 x 512 picture: `create(painter)` once, then each frame `begin_frame()`, `draw()` or `slot()`, and
`flush(painter)` before the frame is uploaded. When an icon finds no room the page is emptied at the next
`begin_frame()`, never in the middle of a frame. After a lost graphics context: `device_lost()` and `create()` again.
Neither this atlas nor the glyph atlas (512 x 512 pages) keeps a copy of its pictures in memory: an icon or a glyph is
written to the texture and its pixels are let go, and after `device_lost()` it is rasterized again when asked for.

To add one: a value in `Icon` (before `Count`), and its name and outline in the table of `icons.cpp`, in the same
order. The commands of an outline are described above the table.

## Looking at it

`fa_toolui_gallery <folder>` draws a sample of every shape, role, size and icon in both themes at 1x and 2x into
`toolui_{dark,light}_{1x,2x}.png` (ctest `toolui_gallery`, skipped where there is no GPU).
