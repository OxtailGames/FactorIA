// What the widgets built on the canvas share inside (the canvas, the node graph, the timeline): the index that finds what
// can be seen, the pan and zoom of the pointer and the keyboard, and the node they are drawn by.
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <set>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/toolui/widgets/canvas.h"

namespace fa::toolui {

namespace canvasui {

inline constexpr double kWheelZoom = 1.15;     // per notch
inline constexpr double kPreciseZoom = 0.005;  // per logical unit of a trackpad with Mod
inline constexpr double kKeyZoom = 1.25;

// Which rectangles of many touch one, without looking at them all: a static tree over them (sort, tile, group by 16),
// made again when they change, and by refit() when the rects said by set() have left the groups large.
class BoxIndex {
public:
    void build(std::span<const CanvasRect> rects);
    // Appends the indices of those that overlap `area`, in rising order.
    void query(const CanvasRect& area, std::vector<std::uint32_t>& out) const;
    void clear();
    // The rect of item `i` is another one; refit() once they are all said. The groups stay as they were built, until
    // many have moved and the boxes of the groups are three times as large as they were: then refit() builds it again
    // (an index of up to 32,768).
    void set(std::uint32_t i, const CanvasRect& r);
    void refit();
    std::optional<CanvasRect> bounds() const;  // of all of them
    // The boxes the last query compared: what a test counts.
    std::size_t looked() const { return looked_; }

private:
    struct Level {
        std::vector<CanvasRect> boxes;  // of each group of 16 of the level under it
    };
    std::vector<CanvasRect> leaves_;
    std::vector<std::uint32_t> order_;  // leaves_[k] is the rectangle order_[k]
    std::vector<Level> levels_;
    std::vector<std::uint32_t> slot_;          // of item i in leaves_, made at the first set()
    std::vector<std::uint32_t> dirty_;         // the groups of the first level that a set() touched
    std::vector<std::uint8_t> marked_;         // which those are
    double spread_ = 0.0, built_ = 0.0;        // widths plus heights of the first level's boxes, now and at build()
    std::size_t strayed_ = 0;                  // calls of set() since build()
    mutable std::vector<std::uint64_t> bits_;  // of a query that found many: which
    mutable std::size_t looked_ = 0;
};

// Makes `have` hold what `want` holds, allocating only for what differs. True: it held something else.
bool match_keys(KeySet& have, const KeySet& want);

}  // namespace canvasui

// Every text of a canvas that zooms has another size at every frame, and laying one out is what costs. So the layouts
// are kept, and of those that would have to be made again only kTextsPerFrame are in one frame; the others are drawn with
// the one they had, and take their turn in the next frames.
struct CanvasTextMemory {
    struct Entry {
        std::string text;
        float size = 0.0f, width = 0.0f;  // of the text and of the box it was laid out in
        std::shared_ptr<const render::UiTextLayout> layout;
    };
    std::unordered_map<std::uint64_t, Entry> last;     // by who wrote it, the how-many-th of its texts, and the look
    std::uint64_t owner = 0, ordinal = 0;              // the item being drawn (1 more than its index), 0 and max around
    std::shared_ptr<const render::UiTextLayout> face;  // a text of the font the others were laid out with
    std::size_t turn = 0, stale = 0;  // whose turn it is among those that are behind; how many this frame found
    bool behind = false;              // something was drawn with a layout that is not its own

    void begin_frame();
    void draws(std::uint64_t who) { owner = who, ordinal = 0; }
};

namespace canvasui {

constexpr std::size_t kTextsPerFrame = 64;

// How a view is moved by the pointer and the keyboard.
struct Navigation {
    CanvasAxes axes = CanvasAxes::Locked;
    CanvasLimits limits;
    bool yUp = false;
    bool wheelZooms = true;  // notches zoom (else they scroll, as a trackpad does)
};

// The wheel, the pinch and a pan drag of `response`. True when the view is another one.
bool navigate(Ui& ui, const Response& response, CanvasView& view, Vec2 sizePx, const Navigation& how);
// The keys that move the view: = and - zoom, Mod+0 and 1 are 100 %, Mod+arrows pan, Home and F ask to fit (Shift+F the
// selection). True when the key was one of them.
bool view_key(Ui& ui, const FieldInput& input, CanvasView& view, Vec2 sizePx, const Navigation& how);
// Answers view.request. `content` is all there is, `selected` what FitSelection shows; needs a size.
bool answer_request(Ui& ui, CanvasView& view, Vec2 sizePx, const Navigation& how,
                    const std::optional<CanvasRect>& content, const std::optional<CanvasRect>& selected);

// The node of a canvas widget: it takes the pointer, the wheel and the keyboard.
NodeDesc canvas_node(std::string_view kind, const Text& name, const Layout& from, bool enabled, const Text& reason,
                     const Text& tooltip, bool shown);

// The rulers along the top and the left of a picture, and their thickness in pixels.
float ruler_size(const Theme& theme, float scale);
void draw_rulers(CanvasPainter& painter, bool horizontal, bool vertical);

// The picture of a node is made again only when what it shows is another thing: a widget gives every number that changes
// it to a Stamp and keeps the value.
class Stamp {
public:
    Stamp& add(std::uint64_t v) {
        value_ = (value_ ^ v) * 0x100000001b3ull;
        value_ ^= value_ >> 29;
        return *this;
    }
    Stamp& add(double v);
    Stamp& add(std::string_view v);
    Stamp& theme(const Theme& theme, float scale);
    std::uint64_t value() const { return value_; }

private:
    std::uint64_t value_ = 0xcbf29ce484222325ull;
};

}  // namespace canvasui
}  // namespace fa::toolui
