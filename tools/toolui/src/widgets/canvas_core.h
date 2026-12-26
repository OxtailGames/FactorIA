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
#include <vector>

#include "fa/toolui/widgets/canvas.h"

namespace fa::toolui::canvasui {

inline constexpr double kWheelZoom = 1.15;     // per notch
inline constexpr double kPreciseZoom = 0.005;  // per logical unit of a trackpad with Mod
inline constexpr double kKeyZoom = 1.25;

// Which rectangles of many touch one, without looking at them all: a static tree over them (sort, tile, group by 16),
// made again when they change.
class BoxIndex {
public:
    void build(std::span<const CanvasRect> rects);
    // Appends the indices of those that overlap `area`, in rising order.
    void query(const CanvasRect& area, std::vector<std::uint32_t>& out) const;
    void clear();
    // The rect of item `i` is another one; refit() once they are all said. The groups stay as they were built.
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
    std::vector<std::uint32_t> slot_;   // of item i in leaves_, made at the first set()
    std::vector<std::uint32_t> dirty_;  // the groups of the first level that a set() touched
    std::vector<std::uint8_t> marked_;  // which those are
    mutable std::size_t looked_ = 0;
};

// Makes `have` hold what `want` holds, allocating only for what differs. True: it held something else.
bool match_keys(std::set<std::string, std::less<>>& have, const std::set<std::string, std::less<>>& want);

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

}  // namespace fa::toolui::canvasui
