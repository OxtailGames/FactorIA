// Display screens (M80.3, docs/rendering/RENDERING_SCREENS.md): the finished picture is shown the way an old display showed it, a CRT (scanlines,
// phosphor mask, curvature, glow, persistence), an LCD (pixel grid, ghosting, tint), a composite video signal (NTSC or PAL colour bleed, dot crawl,
// fringing) or a VHS tape (tracking bands, noise, chroma shift, wobble); or as text: cells of glyphs of a font, picked by the brightness (and the
// edges) of the picture under each cell.
//
// One output-size pass at the very end of the frame: after the HUD (the screen covers the whole picture, the HUD and the UI included) and before the
// accessibility colour filter (which then works on what the screen shows). With render.lowRes on, the scanlines, the grid and the colour bleed follow
// the pixels of the low-resolution picture (one scanline per row of it); otherwise they follow the pixels of the output picture. Off (the default,
// mode "none") adds no pass and allocates nothing: an old project's look does not change. The text mode also keeps a glyph atlas and a picture of
// one texel per cell, made when the mode is turned on and freed when it changes.
//
// This header is the pure part (settings, validation, the sizes); both the renderer and the tests use it.
#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/render/lowres.h"

namespace fa::render {

// Which display the picture is shown on. "none" draws no pass at all.
enum class ScreenMode : std::int32_t { None, Crt, Lcd, Composite, Vhs, Text };
inline constexpr int kScreenModeCount = 6;
inline constexpr std::array<std::string_view, kScreenModeCount> kScreenModeNames = {"none",      "crt", "lcd",
                                                                                    "composite", "vhs", "text"};

// The phosphor mask of a CRT: aperture (vertical RGB stripes, a Trinitron), slot (stripes broken into slots, offset row by row) and shadow (RGB dots in
// a staggered triad, a classic TV); none draws no mask.
enum class CrtMask : std::int32_t { None, Aperture, Slot, Shadow };
inline constexpr int kCrtMaskCount = 4;
inline constexpr std::array<std::string_view, kCrtMaskCount> kCrtMaskNames = {"none", "aperture", "slot", "shadow"};

// The colour system of a composite signal: ntsc (the phase of the colour carrier moves every frame: dot crawl) or pal (it flips on every line, which
// cancels most of the crawl and the hue errors, and averages the colour of two lines).
enum class CompositeStandard : std::int32_t { Ntsc, Pal };
inline constexpr int kCompositeStandardCount = 2;
inline constexpr std::array<std::string_view, kCompositeStandardCount> kCompositeStandardNames = {"ntsc", "pal"};

struct CrtSettings {
    float scanlines = 0.5f;  // 0 to 1: how dark the gap between two scanlines is
    CrtMask mask = CrtMask::Aperture;
    float maskStrength = 0.3f;  // 0 to 1: how much the phosphor mask tints the pixels
    float curvature = 0.1f;     // 0 to 1: how much the tube bulges (black outside the tube)
    float bloom = 0.15f;        // 0 to 1: the glow of bright pixels
    float persistence = 0.0f;   // 0 to 1: how much of the last frame's light is still there (phosphor afterglow)
    float vignette = 0.2f;      // 0 to 1: darkening of the corners
    bool operator==(const CrtSettings&) const = default;
};

struct LcdSettings {
    float gridStrength = 0.35f;  // 0 to 1: how dark the gaps between the pixels are
    float ghosting = 0.0f;       // 0 to 1: how much of the last frame's picture is still there (slow pixel response)
    std::array<float, 3> tint = {1.0f, 1.0f,
                                 1.0f};  // 0 to 1 per channel: the colour of the backlight (green-grey for a handheld)
    bool operator==(const LcdSettings&) const = default;
};

struct CompositeSettings {
    CompositeStandard standard = CompositeStandard::Ntsc;
    float artefacts = 0.5f;  // 0 to 1: chroma bleed, dot crawl and colour fringing
    bool operator==(const CompositeSettings&) const = default;
};

struct VhsSettings {
    float tracking = 0.3f;     // 0 to 1: the tracking bands that roll up the picture
    float noise = 0.3f;        // 0 to 1: tape noise
    float chromaShift = 0.4f;  // 0 to 1: how far the colour is shifted off the picture
    float wobble = 0.3f;       // 0 to 1: the horizontal jitter of the lines
    bool operator==(const VhsSettings&) const = default;
};

// What colour the glyphs of the text screen are: the mean colour of the picture under the cell, one colour for all of them, or the nearest colour of
// a palette to the cell's mean colour.
enum class TextColors : std::int32_t { Cell, Mono, Palette };
inline constexpr int kTextColorsCount = 3;
inline constexpr std::array<std::string_view, kTextColorsCount> kTextColorsNames = {"cell", "mono", "palette"};

// The colour behind a glyph: black, or the cell's own mean colour dimmed (kTextCellBackground of it).
enum class TextBackground : std::int32_t { Black, Cell };
inline constexpr int kTextBackgroundCount = 2;
inline constexpr std::array<std::string_view, kTextBackgroundCount> kTextBackgroundNames = {"black", "cell"};

// Limits of the text screen: the cell sizes in output pixels, the glyphs of a charset, the side of the glyph atlas image (2048 is what every
// backend, WebGL2 included, can make) and the brightness of a "cell" background.
inline constexpr int kTextMinCell = 4;
inline constexpr int kTextMaxCell = 64;
inline constexpr int kTextMaxGlyphs = 128;
inline constexpr int kTextAtlasSide = 2048;
inline constexpr float kTextCellBackground = 0.3f;
inline constexpr std::string_view kTextDefaultCharset = " .:-=+*#%@";
inline constexpr std::string_view kTextDefaultFont = "builtin:pixel";

struct TextScreenSettings {
    std::string font =
        std::string(kTextDefaultFont);  // "builtin:pixel", "" (the built-in DejaVu Sans) or a project .ttf / .otf
    int cellWidth = 0;                  // output pixels, kTextMinCell..kTextMaxCell; 0 = the font's own cell
    int cellHeight = 0;                 // the same
    std::string charset = std::string(kTextDefaultCharset);  // glyphs from dark to light (UTF-8), up to kTextMaxGlyphs
    bool edges = false;  // where the picture has a strong edge, draw | / - \ along it instead of the brightness glyph
    TextColors colors = TextColors::Cell;
    std::array<float, 3> foreground = {1.0f, 1.0f,
                                       1.0f};  // colors "mono": the colour of every glyph, 0 to 1 per channel
    std::string
        palette;  // colors "palette": a built-in palette name or a .pal/.gpl/.hex/.png file; "" = the default one
    TextBackground background = TextBackground::Black;
    bool operator==(const TextScreenSettings&) const = default;
};

struct ScreenSettings {
    ScreenMode mode = ScreenMode::None;
    CrtSettings crt;
    LcdSettings lcd;
    CompositeSettings composite;
    VhsSettings vhs;
    TextScreenSettings text;
    bool operator==(const ScreenSettings&) const = default;
};

constexpr std::string_view screen_mode_name(ScreenMode v) {
    const int i = int(v);
    return (i >= 0 && i < kScreenModeCount) ? kScreenModeNames[std::size_t(i)] : std::string_view("none");
}
constexpr std::string_view crt_mask_name(CrtMask v) {
    const int i = int(v);
    return (i >= 0 && i < kCrtMaskCount) ? kCrtMaskNames[std::size_t(i)] : std::string_view("none");
}
constexpr std::string_view composite_standard_name(CompositeStandard v) {
    const int i = int(v);
    return (i >= 0 && i < kCompositeStandardCount) ? kCompositeStandardNames[std::size_t(i)] : std::string_view("ntsc");
}

// {"mode", "crt": {...}, "lcd": {...}, "composite": {...}, "vhs": {...}, "text": {...}} (every key always present).
Json screen_to_json(const ScreenSettings& s);

// Reads the keys of `j` that are present over `base` (a partial object changes only those; a mode's own object changes only the keys it names). An
// error names the place (`where` + "/crt/scanlines", e.g. "factoria.json#/render/screen/crt/scanlines"), what is wrong, the valid values or range and
// a "did you mean" for a misspelt name or key. Nothing is stored.
Result<ScreenSettings> parse_screen_settings(const Json& j, std::string_view where, const ScreenSettings& base);

// The feature row of render.supports that answers for `mode` ("screen.crt" ... "screen.text"); empty for "none".
std::string_view screen_feature_name(ScreenMode mode);

// How much of the last frame the mode keeps, 0 to kScreenMaxPersistence: the CRT's persistence, the LCD's ghosting, 0 for the other modes. Above 0
// the renderer keeps a history image (and two while it is on); at 0 it keeps none.
inline constexpr float kScreenMaxPersistence = 0.95f;
float screen_persistence(const ScreenSettings& s);

// The size of the picture the screen pass draws, as a whole multiple of the output (design) size. 1 unless the source is a low-resolution picture
// that covers fewer than kScreenMinRowPixels output rows per source row: then the pass is made bigger so a scanline has room for its shape (the
// result is shown by scaling it down to the window). Capped so no side passes kScreenMaxSide pixels.
inline constexpr int kScreenMinRowPixels = 4;
inline constexpr int kScreenMaxScale = 8;
inline constexpr int kScreenMaxSide = 4096;
// `srcRows`: the rows of the low-resolution picture, `placedRows` the output rows it covers (both 0 without low-resolution rendering).
int screen_scale(int srcRows, int placedRows, int outW, int outH);

// ---- The text screen: the maths the shader repeats, on the CPU (the tests check the GPU's picture against it) ----

// The code points of a charset (UTF-8; a malformed byte is U+FFFD, as everywhere in the engine).
std::vector<char32_t> text_charset_glyphs(std::string_view utf8);
// The cells that cover an image of `imageW` x `imageH` output pixels: whole cells, the last column and row may reach past the edge. The cell size is
// clamped to kTextMinCell..kTextMaxCell.
struct TextGrid {
    int cellW = kTextMinCell, cellH = kTextMinCell;
    int cols = 1, rows = 1;
};
TextGrid text_grid(int imageW, int imageH, int cellW, int cellH);
// The brightness of a display-value colour, 0 to 1 (Rec. 709 weights).
float text_luma(float r, float g, float b);
// The charset glyph of a cell of brightness `luma` among `count`: the brightness splits 0..1 into `count` equal steps, from the first glyph (dark) to
// the last (light); 1 is the last glyph.
int text_glyph_for_luma(float luma, int count);
// The edge glyphs follow the charset's in the atlas, in this order.
enum TextEdge : int { EdgeVertical = 0, EdgeSlash = 1, EdgeHorizontal = 2, EdgeBackslash = 3, kTextEdgeCount = 4 };
// Below this length of the Sobel gradient (a step from black to white is 1) a cell has no edge.
inline constexpr float kTextEdgeThreshold = 0.25f;
// The Sobel gradient of the brightness of the 3 x 3 cells around a cell (row-major, the first row on top), a step from 0 to 1 being 1 long.
void text_sobel(const float (&luma)[9], float& gx, float& gy);
// The edge glyph along the edge a gradient (gx right, gy down) stands across, or -1 for a gradient shorter than `threshold`. The line is
// perpendicular to the gradient: a bright right side is a vertical edge, `|`; a bright bottom a horizontal one, `-`; the diagonals in between are
// told apart at 22.5 degrees.
int text_edge_glyph(float gx, float gy, float threshold = kTextEdgeThreshold);
// The atlas slot a cell draws: the charset glyph of its brightness, or, with `edges`, the edge glyph (slot count + TextEdge) where the cell has
// an edge. `luma`: the 3 x 3 brightness, the cell itself at [4].
int text_pick_slot(const float (&luma)[9], int count, bool edges);

// Where the screen pass draws and how its pattern is laid out (the uniforms of screen.glsl), from the picture it reads.
struct ScreenLayout {
    int outW = 0, outH = 0;  // the size of the image the pass draws: the design size times `scale`
    int scale = 1;           // screen_scale
    std::array<float, 4> rect = {
        0, 0, 1, 1};  // the picture's rectangle in that image (top-down, 0..1): x, y, width, height; the rest is black
    std::array<float, 2> grid = {
        1,
        1};  // cells of the pattern across the image (the pixels of the low-resolution picture, else a few output pixels)
    std::array<float, 2> origin = {
        0, 0};  // where the first whole cell starts, in cells (the low-resolution picture placed inside a bigger image)
    float cellPx = 1.0f;  // output pixels in one cell across (the LCD's pixel size)
    bool snap = false;    // the picture is the low-resolution one itself: reads snap to the centre of a row / cell
};
// `low`: render.lowRes (null or disabled: the pattern follows the output pixels). `srcW` x `srcH`: the picture's size (the low resolution when it is on);
// `placed`: the picture is the design-size image the upscale stage made, with the low-resolution picture already placed in it (and the HUD drawn over it).
// `designW` x `designH`: the size of the window's image.
ScreenLayout screen_layout(ScreenMode mode, const LowResSettings* low, bool placed, int srcW, int srcH, int designW,
                           int designH);

}  // namespace fa::render
