// The colour field with its picker and the gradient editor (docs/design/TOOLUI_PICKERS.md).
#pragma once

#include <cstddef>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/curve.h"
#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// ---- Colour arithmetic ----------------------------------------------------------------------------------------------

struct Hsv {
    float h = 0.0f;  // 0 to 1: once around the wheel
    float s = 0.0f;  // 0 to 1
    float v = 0.0f;  // the largest of the three channels
};
// Of the rgb; a grey has no hue (h = 0).
Hsv rgb_to_hsv(const Color& color);
Color hsv_to_rgb(const Hsv& hsv, float alpha = 1.0f);
// "#rrggbb", or "#rrggbbaa" with `alpha`, lower case; channels past 0 and 1 are cut.
std::string color_to_hex(const Color& color, bool alpha);
struct HexColor {
    Color color;
    bool alpha = false;  // the text gave one (4 or 8 digits)
};
// 3, 4, 6 or 8 hexadecimal digits, with or without '#', blanks around it allowed; anything else is none.
std::optional<HexColor> color_from_hex(std::string_view text);
// A colour brighter than white as one that is not and the stops over it (each doubles the light). `linearLight`: the
// project lights in linear (SceneSettings.colorSpace "linear"), so a stop doubles the linear value, not the stored one.
struct HdrColor {
    Color base;
    float stops = 0.0f;  // 0 when no channel passes 1
};
HdrColor split_hdr(const Color& color, bool linearLight);
Color join_hdr(const Color& base, float stops, bool linearLight);

// ---- The dropper ----------------------------------------------------------------------------------------------------

// The answer of the host: the colour of the pixel, or none when it cannot say. Call it once, on the thread that builds
// the interface, in the same build or a later one; after the picker is gone it does nothing.
using ColorPicked = std::function<void(std::optional<Color>)>;
// The host reads the colour of the picture at `pixel` (of the window's framebuffer). It must not block: it keeps
// `picked` and calls it when it knows.
using ColorAt = std::function<void(Vec2 pixel, ColorPicked picked)>;

// ---- Colour -----------------------------------------------------------------------------------------------------------

struct PaletteColor {
    Color color;
    Text name;  // empty: it is called by its hex
};
// The most colours of a palette that are shown, and of the last used ones that are kept.
inline constexpr std::size_t kMaxPaletteColors = 128, kRecentColors = 10;
// The colours last chosen in this Ui, the newest first: for a host that keeps them from run to run.
std::vector<Color>& recent_colors(Ui& ui);

struct ColorFieldProps {
    Text name;
    Color value;
    bool alpha = true;                  // it has one to choose
    bool hdr = false;                   // it may be brighter than white: an intensity in stops
    bool linearLight = false;           // the project lights in linear: what a stop doubles
    std::vector<PaletteColor> palette;  // of the project
    ColorAt dropper;                    // none: no button for it
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    bool reportsEdits = true;  // false: a part of a bigger widget: take_edits() is silent
};
struct ColorFieldResult : WidgetResult {
    Color value;
    bool open = false;     // its picker is
    bool picking = false;  // the dropper waits for a press
};
// A swatch and its hex that open a picker. Everything done while the picker is open is one edit: `changed` as it
// happens, `committed` when the picker is closed, `cancelled` when Escape closes it (`changed` too: put `value` back).
ColorFieldResult color_field(Ui& ui, std::string_view key, const ColorFieldProps& props);

// ---- Gradient ---------------------------------------------------------------------------------------------------------

struct GradientEditorProps {
    Text name;
    Gradient value;
    std::vector<PaletteColor> palette;
    ColorAt dropper;
    bool hdr = false;  // the stops take colours brighter than white; a stop that already is keeps that without it
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct GradientEditorResult : WidgetResult {
    Gradient value;
};
// The strip with its stops of alpha above and of colour below, and the chosen stop's position and colour. A drag, a key
// or a typed value is one edit; a colour picker open on a stop is one too.
GradientEditorResult gradient_editor(Ui& ui, std::string_view key, const GradientEditorProps& props);

}  // namespace fa::toolui
