// The canvas of the tools' own interface (docs/design/TOOLUI_CANVAS.md): a surface that is panned and zoomed, with a
// grid, rulers, items with ids in canvas units, box selection, snapping and keyboard nudge. The node graph and the
// timeline are built on the same maths, navigation and painter, and so can another widget (a curve editor).
//
// Three layers of it can be used alone:
//   the maths        CanvasView, CanvasTransform, canvas_zoom_at, canvas_fit, canvas_grid_step, canvas_snap: pure
//   the painter      CanvasPainter turns shapes in canvas units into the picture a node draws (fa/toolui/canvas.h)
//   the widget       canvas_view(): one node that shows the items of a CanvasModel the host owns
//
// Canvas units are whatever the host measures in (pixels of a graph, seconds and values of a curve), as doubles. The
// widget keeps no document: it reads the model, and reports what was done (a move, a removal) for the host to apply.
// Only the items that can be seen are drawn, and none of them is a node: the registry lists them when it is asked
// (Ui::set_items), and registry_scroll_to brings one into view.
#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/canvas.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/lists.h"

namespace fa::toolui {

// ---- Maths -----------------------------------------------------------------------------------------------------------

struct CanvasPoint {
    double x = 0.0, y = 0.0;
};

struct CanvasRect {
    double x = 0.0, y = 0.0, w = 0.0, h = 0.0;

    double right() const { return x + w; }
    double bottom() const { return y + h; }
    CanvasPoint center() const { return {x + w * 0.5, y + h * 0.5}; }
    bool contains(CanvasPoint p) const { return p.x >= x && p.y >= y && p.x <= x + w && p.y <= y + h; }
    bool overlaps(const CanvasRect& o) const {
        return x <= o.x + o.w && o.x <= x + w && y <= o.y + o.h && o.y <= y + h;
    }
    // The smallest rectangle that holds both.
    CanvasRect united(const CanvasRect& o) const;
    // The one between two corners, given in any order.
    static CanvasRect between(CanvasPoint a, CanvasPoint b);
    friend bool operator==(const CanvasRect&, const CanvasRect&) = default;
};

// Nothing a model or a saved view holds goes past this, either way; what is not a number counts as 0.
inline constexpr double kCanvasLimit = 1.0e9;
double canvas_clean(double v);
CanvasRect canvas_clean(const CanvasRect& r);  // sizes are never negative

// What a host asks the canvas to do with its view at the next build.
enum class CanvasRequest : std::uint8_t { None, Fit, FitSelection, Actual };

// Where the canvas is looked at. A host owns one to save it or to move it (then Ui::invalidate()).
struct CanvasView {
    double x = 0.0, y = 0.0;          // the point at the top left corner of the area (bottom left with y up)
    double zoomX = 1.0, zoomY = 1.0;  // logical units of the window per canvas unit
    CanvasRequest request = CanvasRequest::None;
};

// Which zooms a view has: one for both axes, the x axis only (y stays), or one for each.
enum class CanvasAxes : std::uint8_t { Locked, X, Both };

struct CanvasLimits {
    double minZoomX = 0.05, maxZoomX = 8.0;
    double minZoomY = 0.05, maxZoomY = 8.0;  // of CanvasAxes::Both
};

// A view with every number finite and inside the limits.
void canvas_sanitize(CanvasView& view, CanvasAxes axes, const CanvasLimits& limits);

// Between canvas units and the pixels of a node, from its top left.
struct CanvasTransform {
    double originX = 0.0, originY = 0.0;  // the pixel where the canvas point (0, 0) is
    double sx = 1.0, sy = 1.0;            // pixels per canvas unit; sy is negative with y up

    Vec2 to_px(CanvasPoint p) const;  // kept within DrawList::kMaxCoordinate
    CanvasPoint to_canvas(Vec2 px) const;
    Rect to_px(const CanvasRect& r) const;
    CanvasRect to_canvas(const Rect& px) const;
};
CanvasTransform canvas_transform(const CanvasView& view, Vec2 sizePx, float scale, bool yUp = false);

// Zooms by the factors keeping the canvas point under `px` where it is. With CanvasAxes::Locked factorX is the one.
void canvas_zoom_at(CanvasView& view, Vec2 px, double factorX, double factorY, Vec2 sizePx, float scale, bool yUp,
                    CanvasAxes axes, const CanvasLimits& limits);
// Moves what is seen with the pointer: by (10, 0) pixels, the content goes 10 pixels to the right.
void canvas_pan(CanvasView& view, Vec2 px, float scale, bool yUp);
// Shows `content` with `margin` logical units around it: with CanvasAxes::Locked at no more than 100 %, with X and Both
// filling the area (with X the y position stays). An empty content puts (0, 0) in the middle at 100 %.
void canvas_fit(CanvasView& view, const std::optional<CanvasRect>& content, Vec2 sizePx, float scale, bool yUp,
                CanvasAxes axes, const CanvasLimits& limits, float margin = 24.0f);
// Moves the view, not the zoom, so that `r` is in the middle.
void canvas_center(CanvasView& view, const CanvasRect& r, Vec2 sizePx, float scale);

// The step of a grid or a ruler whose lines stand at least `minPx` pixels apart: 1, 2 or 5 times a power of ten, or,
// with a `unit`, unit times a power of five (so that zooming keeps the lines it had).
double canvas_grid_step(double pxPerUnit, double minPx, double unit = 0.0);
// The nearest of the sorted `targets` within `tolerance` of `value`; of two as near, the smaller.
std::optional<double> canvas_snap(double value, std::span<const double> sortedTargets, double tolerance);
// A label of a ruler: as many decimals as a step needs.
std::string canvas_tick_label(double value, double step);

// ---- Painter ---------------------------------------------------------------------------------------------------------

struct CanvasTextLook {
    ColorRole color = ColorRole::Text;
    FontStep font = FontStep::Small;
    bool bold = false;
    bool tabular = true;
    float maxWidth = 0.0f;  // logical units; 0: as long as it is. Longer, it ends in an ellipsis.
    render::UiTextAlign align = render::UiTextAlign::Start;
    bool scales = false;  // its size grows and shrinks with the zoom (the text of a node of a graph)
};

// Adds to the picture of a node. What is given to it is drawn in the order given. Positions are canvas units (`px_`
// ones: pixels of the node), lengths of lines, corners and text are logical units of the window.
struct CanvasTextMemory;  // the layouts a canvas keeps from one frame to the next

class CanvasPainter {
public:
    // With a `memory`, a zoom lays out again only so many texts in a frame; the others keep for a few frames the
    // layout they had.
    CanvasPainter(Ui& ui, Canvas& out, const CanvasTransform& transform, Vec2 sizePx, float zoom,
                  CanvasTextMemory* memory = nullptr);

    const CanvasTransform& transform() const { return transform_; }
    const Theme& theme() const;
    float scale() const { return scale_; }  // pixels per logical unit
    float zoom() const { return zoom_; }    // what `scales` texts and corners are multiplied by
    Vec2 size_px() const { return size_; }
    CanvasRect visible() const { return visible_; }  // the canvas units on screen
    bool visible(const CanvasRect& r) const { return r.overlaps(visible_); }
    Color color(ColorRole role, float alpha = 1.0f) const;

    void box(const CanvasRect& r, Color color, float radius = 0.0f);
    void border(const CanvasRect& r, Color color, float radius = 0.0f, float width = 1.0f);
    void line(CanvasPoint a, CanvasPoint b, Color color, float width = 1.0f);
    void curve(CanvasPoint a, CanvasPoint b, CanvasPoint c, CanvasPoint d, Color color, float width = 1.0f);
    void dot(CanvasPoint center, float radius, Color color);
    // With its top left at `at`. Returns its size in pixels.
    Vec2 text(CanvasPoint at, std::string_view utf8, const CanvasTextLook& look = {});

    // Under every shape of the picture, whenever they are added: the squares behind what has transparency, and over
    // them the pictures (a texture's view), in the order added.
    void px_checker(const Rect& r, float cell, Color a, Color b);
    void px_image(const CanvasImage& image);

    void px_box(const Rect& r, Color color, float radius = 0.0f);
    void px_border(const Rect& r, Color color, float radius = 0.0f, float width = 1.0f);
    void px_line(Vec2 a, Vec2 b, Color color, float width = 1.0f);
    void px_curve(Vec2 a, Vec2 b, Vec2 c, Vec2 d, Color color, float width = 1.0f);
    void px_dot(Vec2 center, float radius, Color color);
    void px_path(std::span<const Vec2> points, Color color, float width = 1.0f);  // one line through them all
    // `clip`: what of the node it may draw in, empty for all of it.
    Vec2 px_text(Vec2 at, std::string_view utf8, const CanvasTextLook& look = {}, const Rect& clip = {});
    // The size the text would have, in pixels.
    Vec2 measure(std::string_view utf8, const CanvasTextLook& look = {});

    // The grid under a canvas: lines every step of canvas_grid_step, the major ones stronger.
    void grid(bool vertical, bool horizontal, double unit = 0.0);

private:
    bool room() const;
    // `shift`: how far to the right an aligned layout of another width goes.
    std::shared_ptr<const render::UiTextLayout> shaped(std::string_view utf8, const CanvasTextLook& look,
                                                       float* shift = nullptr) const;
    CanvasTextMemory* memory_ = nullptr;
    Ui& ui_;
    Canvas& out_;
    CanvasTransform transform_;
    Vec2 size_;
    CanvasRect visible_;
    float scale_ = 1.0f, zoom_ = 1.0f;
};

// ---- The model -------------------------------------------------------------------------------------------------------

struct CanvasItemState {
    bool selected = false;
    bool hot = false;     // under the pointer
    bool cursor = false;  // where the keyboard is
    bool moving = false;  // being dragged
    bool off = false;     // the canvas is disabled
};

// The items of a canvas, in the order they are painted: the last one is on top. Keys are the model's own and not empty;
// two items never share one.
struct CanvasPart {
    std::string key, name;  // the key is the item's own, not one of the canvas
    CanvasRect rect;
    Role role = Role::Button;
};

class CanvasModel : public ModelLife {
public:
    virtual ~CanvasModel() = default;
    virtual std::size_t count() const = 0;
    virtual std::string key(std::size_t i) const = 0;
    virtual CanvasRect rect(std::size_t i) const = 0;
    virtual std::string name(std::size_t i) const { return key(i); }  // what it is called: drawn, and in the registry
    // Another value whenever the items, their order, rects or names are others, and only then: the canvas reads every
    // item once per revision() and count(). A change of rects alone may be told by moves() instead.
    virtual std::uint64_t revision() const = 0;
    // Another value when some rects are others and nothing else is (the same items, order, keys and names): the canvas
    // then reads those rects again, so that a host that moves items while they are dragged pays for what it moved.
    virtual std::uint64_t moves() const { return 0; }
    // Appends the items whose rects changed since moves() was `since` (one may be there twice). False: it cannot say,
    // and every rect is read again.
    virtual bool moved_since(std::uint64_t, std::vector<std::uint32_t>&) const { return false; }
    // Never drawn or hit smaller than this, in logical units: a handle that keeps its size at every zoom. 0: none.
    virtual float min_size(std::size_t) const { return 0.0f; }
    virtual bool movable(std::size_t) const { return true; }
    // Whether a selection box over `area` takes it. As shipped: they overlap.
    virtual bool boxed(std::size_t i, const CanvasRect& area) const;
    // Appends the items that go wherever this one is moved (what a frame holds): a move does not snap to them.
    virtual void carried(std::size_t, std::vector<std::uint32_t>&) const {}
    // Named places inside an item (the sockets of a graph node): the registry lists them under it.
    virtual std::size_t part_count(std::size_t) const { return 0; }
    virtual CanvasPart part(std::size_t, std::size_t) const { return {}; }
    // Whether the pointer at `at` is on the item; `tolerance` is a few pixels in canvas units, for thin shapes (a curve).
    // Asked of those whose rect is near. As shipped: inside the rect. An item with a min_size is hit inside that square.
    virtual bool hit(std::size_t i, CanvasPoint at, double tolerance) const;
    // Draws one that can be seen. As shipped: a box with its name.
    virtual void draw(std::size_t i, CanvasPainter& painter, const CanvasItemState& state) const;
    // True when an item drawn a second time, over the others, looks as it should under the pointer and at the cursor:
    // the canvas then keeps the picture of the items while the pointer goes from one to another, and draws only that
    // one, over it (under the overlay and the rulers). False: a change of either makes the whole picture again.
    virtual bool draws_over() const { return false; }
    // True for an item that draws nothing unless it is under the pointer or at the cursor, not even when selected or
    // moving: it is not asked to draw otherwise, and what it shows meanwhile the underlay draws, in one walk of the
    // model's own. Asked for every item that can be seen, after the underlay.
    virtual bool quiet(std::size_t) const { return false; }
};

// Which parts of a model moved alone, for moves() and moved_since(). It is no longer than what reading everything again
// would cost: past that it starts over, and a reader that is further behind reads all.
class MoveLog {
public:
    // Entry `entry` moved, of a model of `of` of them.
    void add(std::size_t entry, std::size_t of) {
        if (log_.size() >= std::max<std::size_t>(of, 64)) {
            before_ += log_.size();
            log_.clear();
        }
        log_.push_back(std::uint32_t(entry));
    }
    std::uint64_t count() const { return before_ + log_.size(); }
    // Appends what moved since count() was `since`. False: that is no longer known.
    bool since(std::uint64_t since, std::vector<std::uint32_t>& out) const {
        if (since < before_ || since > count()) return false;
        out.insert(out.end(), log_.begin() + std::ptrdiff_t(since - before_), log_.end());
        return true;
    }

private:
    std::vector<std::uint32_t> log_;
    std::uint64_t before_ = 0;
};

// A model of items the caller holds in a vector. Call changed() after changing them, or moved() for a rect alone.
class VectorCanvasModel : public CanvasModel {
public:
    struct Item {
        std::string key;
        CanvasRect rect;
        std::string name;
    };
    std::vector<Item> items;

    VectorCanvasModel() = default;
    explicit VectorCanvasModel(std::vector<Item> list) : items(std::move(list)) {}
    void changed() { ++revision_; }
    void moved(std::size_t i) { log_.add(i, items.size()); }  // the rect of item `i` is another one, and nothing else
    std::uint64_t moves() const override { return log_.count(); }
    bool moved_since(std::uint64_t since, std::vector<std::uint32_t>& out) const override {
        return log_.since(since, out);
    }
    std::size_t count() const override { return items.size(); }
    std::string key(std::size_t i) const override { return items[i].key; }
    CanvasRect rect(std::size_t i) const override { return items[i].rect; }
    std::string name(std::size_t i) const override { return items[i].name.empty() ? items[i].key : items[i].name; }
    std::uint64_t revision() const override { return revision_; }

private:
    std::uint64_t revision_ = 0;
    MoveLog log_;
};

// ---- The widget ------------------------------------------------------------------------------------------------------

// The most items a canvas shows; the ones past it are left out and it says so in Ui::errors().
inline constexpr std::size_t kMaxCanvasItems = 100000;

// What a widget written on the canvas does with the pointer and the keyboard before the canvas does anything.
class CanvasTool {
public:
    virtual ~CanvasTool() = default;
    // A press of the main button at `at`. True: it is the tool's, and selects, moves and boxes nothing.
    virtual bool press(CanvasPoint at, std::uint8_t modifiers, int presses) = 0;
    // Told before each drag(): the mods:: bits held at the last movement of the press (Shift keeps an axis, Alt draws
    // from the centre...).
    virtual void holding(std::uint8_t) {}
    // While a press it took goes on, and once when it is over (`ended`, or `cancelled` with nothing done).
    virtual void drag(CanvasPoint at, bool ended, bool cancelled) = 0;
    // A key; true: it is the tool's.
    virtual bool key(const FieldInput&) { return false; }
    // A key before the canvas's own that move what is seen (Home, F, Mod with the arrows); true: it is the tool's.
    virtual bool first_key(const FieldInput&) { return false; }
    // Whether Escape is the tool's now, though nothing is selected.
    virtual bool wants_escape() const { return false; }
    // Whether Enter and Escape are the tool's now from anywhere in its panel (a path half drawn, a polygon to close):
    // they come to key() with the keyboard on the canvas, on another control of the panel not walked to with the
    // keyboard, or with the pointer over the canvas. Without it, Enter on the canvas is a press of it.
    virtual bool wants_confirm() const { return false; }
    // Told before each picture: another number whenever the selection has other keys than at the last one.
    virtual void selection_is(std::uint64_t) {}
    // Another value whenever what the underlay, the overlay or the items draw of the tool's state is another.
    virtual std::uint64_t drawn() const { return 0; }
};

struct CanvasViewProps {
    Text name;  // what it is, for the registry and for tools
    const CanvasModel* model = nullptr;
    CanvasView* view = nullptr;      // null: the canvas keeps it
    Selection* selection = nullptr;  // null: the canvas keeps it
    // Like the model's revision(), of selection->keys: another value whenever the host changed them. What the canvas
    // changes itself it knows. 0: the keys are compared with the last ones at every build, which costs as many as are
    // selected.
    std::uint64_t selectionRevision = 0;
    CanvasAxes axes = CanvasAxes::Locked;
    CanvasLimits limits;
    bool yUp = false;        // values grow upwards (curves)
    bool grid = true;        // lines under the items
    double gridUnit = 0.0;   // of the grid and of nudging, canvas units; 0: 1, 2, 5 times powers of ten
    bool rulers = false;     // along the top and the left, in canvas units
    bool multiple = true;    // box selection, Shift and Mod
    bool movable = true;     // items can be dragged and nudged
    bool snapGrid = false;   // moves land on the lines of the grid
    bool snapItems = true;   // and on the edges and middles of the items around (Alt turns both off)
    bool wheelZooms = true;  // the wheel of a mouse zooms; a trackpad pans, and both zoom with Mod
    bool takesWheel = true;  // false: a picture that is only looked at; the wheel scrolls what holds the canvas
    // A canvas inside something that scrolls: a wheel without Mod scrolls what holds it, with Mod it zooms (as a
    // pinch does), and a drag with the middle button or Space pans. `wheelZooms` is not looked at.
    bool wheelPasses = false;
    // Drawn under and over the items, in the picture of the canvas. With one of them, `drawRevision` says when what
    // they draw changed; 0: it may at every build, and the picture is made again at every build.
    std::function<void(CanvasPainter&)> underlay, overlay;
    std::uint64_t drawRevision = 0;
    CanvasTool* tool = nullptr;
    // Logical units at the left and at the top that the widget's own drawing covers (a column of names, a ruler):
    // nothing under it is hit, and the keyboard scrolls an item out from under it.
    Vec2 covered;
    // Keeps the view where it may be, given the area in pixels: called after what moves it and before the picture is
    // made. It may answer view.request itself (and set it to None).
    std::function<void(CanvasView&, Vec2 sizePx)> constrain;
    // Replaces the snapping of a move: `from` holds the items of `moving` (rising indices) where they were, `delta` is
    // how far the pointer took them; returns how far they go, and `guideX` the line they landed on. `free`: Alt is
    // held, and nothing is to be snapped.
    std::function<CanvasPoint(std::span<const std::uint32_t> moving, const CanvasRect& from, CanvasPoint delta,
                              bool free, std::optional<double>& guideX)>
        snapMove;
    // Widgets on the canvas: declared inside its node, each in a node with NodeDesc::placed.
    std::function<void(Ui&, const CanvasTransform&)> content;
    // Whether what is dragged from elsewhere can be dropped at a canvas point, and why not.
    std::function<DropVerdict(const DragData& data, CanvasPoint at)> accept;
    Text placeholder;  // shown while there are no items
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;  // it grows to the room it is given unless told another size
};

// A move of items by (dx, dy) canvas units from where they were when it started. A host remembers the places of `keys`
// at `started`, puts those items at them plus (dx, dy), makes one step of Undo at `ended`, and puts them back at
// `cancelled`. A nudge of the keyboard is started and ended at once.
struct CanvasMove {
    std::vector<std::string>
        keys;  // at `started`, `ended` and `cancelled`; empty in the reports between: the same ones
    double dx = 0.0, dy = 0.0;
    bool started = false, ended = false, cancelled = false;
    std::string target{};  // Ui::edit_target() when it began
};
struct CanvasContext {
    std::string key;  // the item, "" the empty canvas
    CanvasPoint at;
};
struct CanvasDrop {
    DragData data;
    CanvasPoint at;
};

struct CanvasViewResult : WidgetResult {       // `changed`: what is selected is another set
    CanvasPoint pointer;                       // where the pointer is, while `hovered`
    std::string hot;                           // the item under it
    std::optional<std::string> activated;      // a double click or Enter on this item
    std::optional<std::string> picked;         // an item pressed and let go where it was, selected before or not
    std::optional<CanvasPoint> doubleClicked;  // on the empty canvas
    std::optional<CanvasContext> context;
    std::vector<std::string> remove;  // Delete was pressed: the selected items, in their order
    std::optional<CanvasMove> move;
    std::optional<CanvasDrop> dropped;
    bool viewChanged = false;
    std::size_t visible = 0;  // the items this build drew
    Vec2 size;                // of the canvas, logical units
};

// Keyboard: the arrows nudge what is selected by a step of the grid (Shift: ten), or with nothing to nudge go to the
// next item that way, as Alt+arrows always do; Mod+arrows pan; Enter activates; Delete removes; Mod+A selects all;
// Escape selects nothing; Home or F fits; Mod+0 or 1 is 100 %; = and - zoom. Pointer: a drag on an item moves the
// selection, on the empty canvas selects a box; the middle button or Space with the main one pans.
CanvasViewResult canvas_view(Ui& ui, std::string_view key, const CanvasViewProps& props);

}  // namespace fa::toolui
