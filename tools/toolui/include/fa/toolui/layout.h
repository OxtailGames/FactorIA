// How a node of the tools' own interface is sized and placed (docs/design/TOOLUI.md, "Layout"): rows and columns with
// grow, shrink, min, max, gap, padding, align and wrap, scroll areas, and overlays anchored to a rectangle. The one
// free position is NodeDesc::placed (widgets over a canvas). Sizes are logical units; gaps and paddings are steps of the theme's scale of spacing; the result
// is whole pixels of the device.
#pragma once

#include <cstdint>
#include <optional>
#include <string>

#include "fa/core/math.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/theme.h"

namespace fa::toolui {

enum class Direction : std::uint8_t { Column, Row };
// Where the items of a row or column stand across it. Auto (only for alignSelf) takes the parent's align.
enum class Align : std::uint8_t { Auto, Start, Center, End, Stretch };
// Where the items stand along it, when none of them grows.
enum class Justify : std::uint8_t { Start, Center, End, SpaceBetween };
// The directions a scroll area's content may be longer than the area.
enum class ScrollAxis : std::uint8_t { None, Y, X, Both };
// Where an overlay stands next to what it is anchored to. Center is in the middle of it (a dialog over the window).
enum class Side : std::uint8_t { Below, Above, Right, Left, Center };

inline constexpr float kAuto = -1.0f;  // a size that comes from the content, or no limit

struct Layout {
    Direction direction = Direction::Column;  // of the node's children
    float width = kAuto, height = kAuto;      // logical units
    // The smallest size it shrinks to. kAuto: a size asked for above is kept; without one, as small as the content
    // allows (a text a couple of characters, a scroll area nothing).
    float minWidth = kAuto, minHeight = kAuto;
    float maxWidth = kAuto, maxHeight = kAuto;  // kAuto: no limit
    float grow = 0.0f;                          // share of the free space it takes, against the other growing items
    float shrink = 1.0f;  // share of the missing space it gives up (weighted by its size), down to its minimum
    std::optional<Space> gap, paddingX, paddingY;
    Align align = Align::Stretch;  // of the children
    Align alignSelf = Align::Auto;
    Justify justify = Justify::Start;
    bool wrap = false;  // items that do not fit go to another line
    ScrollAxis scroll = ScrollAxis::None;
    // A scroll area that only code moves (a list that declares the rows on screen): it has no bar, the wheel goes past
    // it to what holds it.
    bool ownScroll = false;

    Layout& padding(Space step) {
        paddingX = paddingY = step;
        return *this;
    }
};

// A node that is not part of the flow: it is drawn above everything, next to a node or a rectangle.
struct Overlay {
    std::string anchor;        // the id of a node of this window; empty: the parent
    std::optional<Rect> rect;  // or a rectangle in pixels of the framebuffer (a context menu at the pointer)
    Side side = Side::Below;
    Align align = Align::Start;   // across the side: Start, Center or End
    std::optional<Space> offset;  // the distance to the anchor
    bool matchWidth = false;      // at least as wide as the anchor
    bool avoidAnchor = false;     // never over its anchor: where no side has room for it, it is cut (a tooltip)
    // Inside its anchor, against `side`, from one end of it to the other, as far in as its own size (a sheet).
    bool inside = false;
};

// How the text drawn inside a node looks.
struct TextLook {
    FontStep font = FontStep::Body;
    bool bold = false;
    bool tabular = false;  // figures of equal width
    bool wrap = false;     // several lines; else one line, elided
    render::UiTextElide elide = render::UiTextElide::End;
    int maxLines = 0;  // with wrap, 0 = every line
    render::UiTextAlign align = render::UiTextAlign::Start;
};

}  // namespace fa::toolui
