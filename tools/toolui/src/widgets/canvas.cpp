// canvas_view(): the widget of fa/toolui/widgets/canvas.h.
#include <algorithm>
#include <cmath>
#include <unordered_map>
#include <utility>

#include "canvas_core.h"
#include "fa/core/strings.h"
#include "fa/toolui/menu_model.h"
#include "widget.h"

namespace fa::toolui {

namespace {

using canvasui::BoxIndex;
using canvasui::Stamp;

constexpr float kSnapPixels = 6.0f;  // logical units within which a move snaps
constexpr float kHitPixels = 4.0f;   // and the tolerance of a hit on a thin shape

// What the canvas read from the model: made again when its revision or its count changes; the rects that move alone
// are read again in place.
struct Index {
    std::vector<CanvasRect> rects;
    std::vector<std::string> keys;
    std::unordered_map<std::string_view, std::uint32_t> byKey;  // views into keys
    BoxIndex boxes;
    float maxMinSize = 0.0f;
    std::optional<CanvasRect> bounds;
    const CanvasModel* model = nullptr;
    std::weak_ptr<const void> life;
    std::uint64_t revision = 0, moves = 0;
    std::size_t count = 0;
    bool badKeys = false;  // an item has no key, or the key of one before it

    bool fits(const CanvasModel* m) const {
        return m == model &&
               (!m || (!life.expired() && m->revision() == revision && std::min(m->count(), kMaxCanvasItems) == count));
    }
    std::optional<std::uint32_t> find(std::string_view key) const {
        const auto it = byKey.find(key);
        if (it == byKey.end()) return std::nullopt;
        return it->second;
    }
};

std::shared_ptr<Index> read(const CanvasModel* model) {
    auto index = std::make_shared<Index>();
    index->model = model;
    if (!model) return index;
    index->life = model->watch();
    index->revision = model->revision();
    index->moves = model->moves();
    const std::size_t n = std::min(model->count(), kMaxCanvasItems);
    index->count = n;
    index->rects.reserve(n);
    index->keys.reserve(n);
    index->byKey.reserve(n);
    for (std::size_t i = 0; i < n; ++i) {
        const CanvasRect r = canvas_clean(model->rect(i));
        index->rects.push_back(r);
        index->keys.push_back(model->key(i));
        if (!index->byKey.emplace(index->keys.back(), std::uint32_t(i)).second || index->keys.back().empty())
            index->badKeys = true;
        const float least = model->min_size(i);
        if (std::isfinite(least)) index->maxMinSize = std::max(index->maxMinSize, std::clamp(least, 0.0f, 4096.0f));
        index->bounds = index->bounds ? index->bounds->united(r) : r;
    }
    index->boxes.build(index->rects);
    return index;
}

// Reads again the rects of what moved alone since the last time; returns how many.
std::size_t reread(Index& index) {
    const CanvasModel& model = *index.model;
    const std::uint64_t now = model.moves();
    if (now == index.moves) return 0;
    std::vector<std::uint32_t> items;
    const bool told = model.moved_since(index.moves, items);
    index.moves = now;
    const std::size_t n = told ? items.size() : index.count;
    for (std::size_t k = 0; k < n; ++k) {
        const std::size_t i = told ? items[k] : k;
        if (i >= index.count) continue;
        const CanvasRect r = canvas_clean(model.rect(i));
        if (r == index.rects[i]) continue;
        index.rects[i] = r;
        index.boxes.set(std::uint32_t(i), r);
    }
    index.boxes.refit();
    index.bounds = index.boxes.bounds();
    return n;
}

// The rect of an item on screen: never smaller than its min_size.
Rect item_px(const Index& index, const CanvasModel& model, std::uint32_t i, const CanvasTransform& t, float scale) {
    Rect r = t.to_px(index.rects[i]);
    if (index.maxMinSize > 0.0f) {
        const float least = std::clamp(model.min_size(i), 0.0f, 4096.0f) * scale;
        if (r.w < least) r.x -= (least - r.w) * 0.5f, r.w = least;
        if (r.h < least) r.y -= (least - r.h) * 0.5f, r.h = least;
    }
    return r;
}

// The canvas units that hold the pixels around `px`, `by` pixels to each side.
CanvasRect area_around(const CanvasTransform& t, Vec2 px, float by) {
    return t.to_canvas(Rect{px.x - by, px.y - by, 2.0f * by, 2.0f * by});
}

// The top item at a pixel of the node. `index` is of the model as it is now.
std::optional<std::uint32_t> item_at(const Index& index, const CanvasModel& model, const CanvasTransform& t, Vec2 px,
                                     float scale, Vec2 covered, std::vector<std::uint32_t>& near_) {
    if (px.x < covered.x * scale || px.y < covered.y * scale) return std::nullopt;
    near_.clear();
    index.boxes.query(area_around(t, px, std::max(kHitPixels, index.maxMinSize * 0.5f) * scale), near_);
    const CanvasPoint p = t.to_canvas(px);
    const double tolerance = double(kHitPixels * scale) / std::abs(t.sx);
    for (std::size_t k = near_.size(); k-- > 0;) {
        const std::uint32_t i = near_[k];
        if (index.maxMinSize > 0.0f && model.min_size(i) > 0.0f) {
            const Rect r = item_px(index, model, i, t, scale);
            if (px.x >= r.x && px.y >= r.y && px.x <= r.x + r.w && px.y <= r.y + r.h) return i;
        } else if (model.hit(i, p, tolerance)) {
            return i;
        }
    }
    return std::nullopt;
}

// What the registry asks of a canvas: all its items, from what the last build saw.
class CanvasItems : public NodeItems {
public:
    std::string node;
    std::shared_ptr<const Index> index;
    std::shared_ptr<Selection> selection;  // a copy of the keys, for when it is asked
    CanvasTransform transform;
    Vec2 origin;  // of the node, pixels of the framebuffer
    Vec2 covered;
    float scale = 1.0f;

    void items(std::vector<NodeItem>& out) const override {
        const CanvasModel* model = current();
        if (!model) return;
        out.reserve(out.size() + index->count);
        for (std::uint32_t i = 0; i < index->count; ++i) {
            out.push_back(made(*model, i));
            const std::size_t parts = std::min<std::size_t>(model->part_count(i), 4096);
            const std::string owner = out.back().id;
            for (std::size_t k = 0; k < parts; ++k) out.push_back(made_part(*model, owner, i, k));
        }
    }
    std::optional<NodeItem> item(std::string_view id) const override {
        const CanvasModel* model = current();
        if (!model || id.size() <= node.size() + 1 || !id.starts_with(node) || id[node.size()] != '/')
            return std::nullopt;
        const std::string_view rest = id.substr(node.size() + 1);
        const std::size_t slash = rest.find('/');
        const std::optional<std::uint32_t> i = index->find(unescaped(rest.substr(0, slash)));
        if (!i) return std::nullopt;
        if (slash == std::string_view::npos) return made(*model, *i);
        const std::string part = unescaped(rest.substr(slash + 1));
        const std::size_t parts = std::min<std::size_t>(model->part_count(*i), 4096);
        for (std::size_t k = 0; k < parts; ++k)
            if (model->part(*i, k).key == part)
                return made_part(*model, node + "/" + std::string(rest.substr(0, slash)), *i, k);
        return std::nullopt;
    }
    std::string at(Vec2 point) const override {
        const CanvasModel* model = current();
        if (!model) return {};
        std::vector<std::uint32_t> near_;
        const auto i = item_at(*index, *model, transform, point - origin, scale, covered, near_);
        return i ? node + "/" + menus::escaped_key(index->keys[*i]) : std::string();
    }

private:
    static std::string unescaped(std::string_view text) {
        std::string out;
        for (std::size_t k = 0; k < text.size(); ++k) {
            if (text.substr(k, 3) == "%2F")
                out += '/', k += 2;
            else if (text.substr(k, 3) == "%25")
                out += '%', k += 2;
            else
                out += text[k];
        }
        return out;
    }
    NodeItem made_part(const CanvasModel& model, const std::string& owner, std::uint32_t i, std::size_t k) const {
        const CanvasPart part = model.part(i, k);
        NodeItem out;
        out.id = owner + "/" + menus::escaped_key(part.key);
        out.name = part.name;
        out.role = part.role;
        out.rect = transform.to_px(canvas_clean(part.rect));
        out.rect.x += origin.x;
        out.rect.y += origin.y;
        return out;
    }
    const CanvasModel* current() const {
        return index && index->model && index->fits(index->model) ? index->model : nullptr;
    }
    NodeItem made(const CanvasModel& model, std::uint32_t i) const {
        NodeItem out;
        out.id = node + "/" + menus::escaped_key(index->keys[i]);
        out.name = model.name(i);
        out.rect = item_px(*index, model, i, transform, scale);
        out.rect.x += origin.x;
        out.rect.y += origin.y;
        out.selected = selection && selection->contains(index->keys[i]);
        return out;
    }
};

enum class Gesture : std::uint8_t { None, Move, Box, Tool };

struct State {
    CanvasView view;
    Selection selection;
    std::shared_ptr<Index> index;
    std::shared_ptr<CanvasItems> items;

    Gesture gesture = Gesture::None;
    std::string target;  // Ui::edit_target() when the gesture began
    Vec2 pressAt;        // logical units from the node's top left
    std::uint64_t selectionVersion = 1;
    std::vector<std::uint8_t> picked;          // one per item: it is selected
    std::shared_ptr<const Index> pickedIndex;  // the index and the selection `picked` was made for
    std::uint64_t pickedVersion = 0;
    std::string narrow;               // a press on one of several selected: released without a drag, only it stays
    std::string pick;                 // a plain press on an item: released without a drag, it is `picked`
    std::vector<std::string> moving;  // the keys of the drag
    std::vector<std::uint32_t> movingItems;  // where they are in the index, rising
    std::vector<std::uint8_t> movingBit;     // and by index, for what is drawn
    CanvasRect movingBounds;                 // of them, where they were
    CanvasPoint grab;
    double dx = 0.0, dy = 0.0;         // as last reported
    std::vector<double> snapX, snapY;  // the edges and middles of the items around, sorted
    std::optional<double> guideX, guideY;
    KeySet before;  // selected when the box began, to add to or to put back
    bool toggles = false;
    CanvasPoint boxFrom, boxTo;
    std::vector<std::uint32_t> boxed;  // what the box holds, rising: only what enters or leaves it is named

    CanvasTextMemory texts;
    std::shared_ptr<const Canvas> picture;
    std::shared_ptr<const Canvas> under;  // of a model that draws_over(): the grid, the underlay and the items
    std::uint64_t stamp = 0, underStamp = 0;
    std::vector<std::uint32_t> visible, scratch;
    // What `visible` was found for: the index, its moves and the area.
    std::uint64_t indexVersion = 0, movingVersion = 0, visibleIndex = 0, visibleMoves = 0;
    CanvasRect visibleArea;
    // Of CanvasViewProps::selectionRevision, when the keys were last compared.
    const Selection* seenSelection = nullptr;
    std::uint64_t seenRevision = 0;
};

// Finds what is being dragged in the index: at the start of a drag and whenever the index is another.
void mark_moving(State& state) {
    ++state.movingVersion;
    state.movingItems.clear();
    state.movingBit.assign(state.index->count, 0);
    for (const std::string& key : state.moving)
        if (const auto i = state.index->find(key)) state.movingItems.push_back(*i), state.movingBit[*i] = 1;
    std::sort(state.movingItems.begin(), state.movingItems.end());
}

std::vector<std::uint32_t> selected_indices(const Index& index, const Selection& selection) {
    std::vector<std::uint32_t> out;
    for (const std::string& key : selection.keys)
        if (const auto i = index.find(key)) out.push_back(*i);
    std::sort(out.begin(), out.end());
    return out;
}

std::optional<CanvasRect> bounds_of(const Index& index, const std::vector<std::uint32_t>& items) {
    std::optional<CanvasRect> out;
    for (const std::uint32_t i : items) out = out ? out->united(index.rects[i]) : index.rects[i];
    return out;
}

// The item next to `from` towards (wayX, wayY) on screen: the nearest, those off the line counting double. With no
// `from`, the one nearest to `point` among those seen.
std::optional<std::uint32_t> next_item(const Index& index, std::optional<std::uint32_t> from, CanvasPoint point,
                                       const CanvasRect& seen, double wayX, double wayY, bool yUp) {
    std::optional<std::uint32_t> best;
    double score = 0.0;
    for (std::uint32_t i = 0; i < index.count; ++i) {
        if (from && i == *from) continue;
        const CanvasPoint c = index.rects[i].center();
        const double x = c.x - point.x, y = (c.y - point.y) * (yUp ? -1.0 : 1.0);
        const double along = wayX * x + wayY * y, across = std::abs(wayX * y - wayY * x);
        if (from && !(along > 0.0)) continue;
        const double s =
            from ? along + 2.0 * across : std::abs(x) + std::abs(y) + (seen.contains(c) ? 0.0 : 4.0 * kCanvasLimit);
        if (!best || s < score) best = i, score = s;
    }
    return best;
}

// Shows an item that is not wholly on screen.
void show(CanvasView& view, const CanvasRect& r, Vec2 size, float scale, bool yUp, Vec2 covered) {
    const Vec2 from = covered * scale;
    const Vec2 room = size - from;
    if (!(room.x > 0.0f) || !(room.y > 0.0f)) return;
    const CanvasTransform t = canvas_transform(view, size, scale, yUp);
    const CanvasRect seen = t.to_canvas(Rect{from.x, from.y, room.x, room.y});
    if (r.x >= seen.x && r.y >= seen.y && r.right() <= seen.right() && r.bottom() <= seen.bottom()) return;
    canvas_center(view, r, room, scale);
    view.x -= double(from.x) / std::abs(t.sx);
    view.y += double(from.y) / std::abs(t.sy) * (yUp ? 1.0 : -1.0);
}

}  // namespace

CanvasViewResult canvas_view(Ui& ui, std::string_view key, const CanvasViewProps& props) {
    CanvasViewResult result;
    const std::string id = ui.child_id(key);
    State& state = ui.state<State>(id);
    // Another object: a gesture on the one before is cancelled.
    const bool retargeted = ui.edit_retarget(id);
    if (state.gesture == Gesture::None) state.target.assign(ui.edit_target());
    const Response response = ui.response(id);
    CanvasView& view = props.view ? *props.view : state.view;
    Selection& selection = props.selection ? *props.selection : state.selection;
    const CanvasModel* model = props.model;
    const float scale = ui.scale();
    const Rect last = ui.last_rect(id);
    const Vec2 size{last.w, last.h};
    const bool yUp = props.yUp;
    const std::uint8_t primary = ui.input_settings().mac ? mods::kSuper : mods::kCtrl;

    canvasui::Navigation how;
    how.axes = props.axes;
    how.limits = props.limits;
    how.yUp = yUp;
    how.wheelZooms = props.wheelZooms && !props.wheelPasses;
    const CanvasView was = view;
    canvas_sanitize(view, props.axes, props.limits);

    bool rebuilt = false;
    std::optional<KeySet> wasSelected;  // before a box began again on other items
    const auto refresh = [&] {
        if (state.index && state.index->fits(model)) {
            if (model) ui.note_work(reread(*state.index));
            return;
        }
        state.index = read(model);
        ++state.indexVersion;
        ui.note_work(state.index->count);
        rebuilt = true;
        if (state.gesture == Gesture::Move) mark_moving(state);
        // Other items: what the box holds is told anew, from what was selected when it began.
        if (state.gesture == Gesture::Box) {
            if (!wasSelected) wasSelected = selection.keys;
            selection.keys = state.before;
            state.boxed.clear();
        }
    };
    refresh();
    if (model && model->count() > kMaxCanvasItems)
        ui.error(std::string(key) + "-items",
                 "the canvas has " + std::to_string(model->count()) + " items and shows the first " +
                     std::to_string(kMaxCanvasItems),
                 "Give it a model of what is being looked at.");
    if (state.index->badKeys)
        ui.error(std::string(key) + "-keys",
                 "an item of the canvas has no key, or the key of another one: what is done to one is done to both",
                 "Give every item its own key.");

    // Kept while the host's model changes under it: asked for again after anything that may change it.
    const auto index = [&]() -> const Index& { return *state.index; };

    if (const std::optional<std::string> wanted = ui.take_reveal(id)) {
        if (const auto i = index().find(*wanted)) {
            canvas_center(view, index().rects[*i], size, scale);
            selection.cursor = *wanted;
        }
    }

    const auto constrain = [&] {
        if (props.constrain && size.x > 0.0f && size.y > 0.0f) props.constrain(view, size);
    };
    canvasui::navigate(ui, response, view, size, how);
    // Keys that move what is seen come first: a request they make is answered in this same build.
    std::vector<const FieldInput*> rest;
    for (const FieldInput& in : response.input) {
        if (in.kind == FieldInput::Kind::Key && props.tool && props.enabled && props.tool->first_key(in)) continue;
        if (!canvasui::view_key(ui, in, view, size, how)) rest.push_back(&in);
    }
    refresh();  // the tool may have changed the model
    constrain();
    canvasui::answer_request(ui, view, size, how, index().bounds,
                             view.request == CanvasRequest::FitSelection
                                 ? bounds_of(index(), selected_indices(index(), selection))
                                 : std::nullopt);

    CanvasTransform t = canvas_transform(view, size, scale, yUp);
    const Vec2 pointerPx = response.pointer * scale;

    // What is being dragged is gone: the drag is over, and nothing is left to move.
    if (state.gesture == Gesture::Move && rebuilt && state.movingItems.size() != state.moving.size()) {
        result.move = CanvasMove{state.moving, 0.0, 0.0, false, false, true};
        state.gesture = Gesture::None;
    }

    const auto select_only = [&](const std::string& k) {
        if (selection.keys.size() != 1 || !selection.contains(k)) result.changed = true;
        selection.select(k);
    };

    // ---- Presses and keys -----------------------------------------------------------------------------------------
    for (const FieldInput* in : rest) {
        if (in->kind == FieldInput::Kind::Press) {
            if (!model) continue;
            state.pressAt = in->at;
            state.narrow.clear();
            state.pick.clear();
            const Vec2 at = in->at * scale;
            if (props.tool && props.enabled && props.tool->press(t.to_canvas(at), in->modifiers, in->presses)) {
                state.gesture = Gesture::Tool;
                refresh();
                t = canvas_transform(view, size, scale, yUp);  // the tool may have moved the view
                continue;
            }
            const auto hit = item_at(index(), *model, t, at, scale, props.covered, state.scratch);
            const bool mod = (in->modifiers & primary) != 0, shift = (in->modifiers & mods::kShift) != 0;
            if (!hit) {
                if (!mod && !shift && !selection.keys.empty()) {
                    selection.keys.clear();
                    result.changed = true;
                }
                if (in->presses == 2) result.doubleClicked = t.to_canvas(at);
                continue;
            }
            const std::string& k = index().keys[*hit];
            if (mod && props.multiple) {
                if (!selection.keys.erase(k)) selection.keys.insert(k);
                result.changed = true;
            } else if (shift && props.multiple) {
                if (selection.keys.insert(k)) result.changed = true;
            } else if (!selection.contains(k)) {
                select_only(k);
            } else if (selection.keys.size() > 1) {
                state.narrow = k;
            }
            selection.cursor = k;
            if (in->presses == 2)
                result.activated = k;
            else if (!mod && !shift)
                state.pick = k;
            continue;
        }
        if (in->kind != FieldInput::Kind::Key) continue;
        if (props.tool && props.enabled && props.tool->key(*in)) {
            refresh();
            t = canvas_transform(view, size, scale, yUp);
            continue;
        }
        const bool mod = (in->modifiers & primary) != 0, shift = (in->modifiers & mods::kShift) != 0;
        const bool alt = (in->modifiers & mods::kAlt) != 0;
        const bool arrow =
            in->key == UiKey::Left || in->key == UiKey::Right || in->key == UiKey::Up || in->key == UiKey::Down;
        if (arrow) {
            const double wayX = in->key == UiKey::Left ? -1.0 : in->key == UiKey::Right ? 1.0 : 0.0;
            const double wayY = in->key == UiKey::Up ? -1.0 : in->key == UiKey::Down ? 1.0 : 0.0;
            std::vector<std::string> nudged;
            if (!alt && props.movable && model && state.gesture == Gesture::None)
                for (const std::uint32_t i : selected_indices(index(), selection))
                    if (model->movable(i)) nudged.push_back(index().keys[i]);
            if (!nudged.empty()) {
                double step =
                    props.gridUnit > 0.0 ? props.gridUnit : canvas_grid_step(std::abs(t.sx), 8.0 * double(scale), 0.0);
                double stepY =
                    props.gridUnit > 0.0 ? props.gridUnit : canvas_grid_step(std::abs(t.sy), 8.0 * double(scale), 0.0);
                if (shift) step *= 10.0, stepY *= 10.0;
                CanvasMove move;
                move.keys = std::move(nudged);
                move.dx = wayX * step;
                move.dy = wayY * stepY * (yUp ? -1.0 : 1.0);
                move.started = move.ended = true;
                // A key held down is one build of several repeats.
                if (result.move && result.move->started && result.move->ended && result.move->keys == move.keys) {
                    move.dx += result.move->dx;
                    move.dy += result.move->dy;
                }
                result.move = std::move(move);
                continue;
            }
            const auto from = index().find(selection.cursor);
            const CanvasRect seen = t.to_canvas(Rect{0.0f, 0.0f, size.x, size.y});
            const CanvasPoint point = from ? index().rects[*from].center() : t.to_canvas(Vec2{0.0f, 0.0f});
            if (const auto to = next_item(index(), from, point, seen, wayX, wayY, yUp)) {
                const std::string& k = index().keys[*to];
                if (shift && props.multiple) {
                    if (selection.keys.insert(k)) result.changed = true;
                } else {
                    select_only(k);
                }
                selection.cursor = k;
                show(view, index().rects[*to], size, scale, yUp, props.covered);
                t = canvas_transform(view, size, scale, yUp);
            }
            continue;
        }
        switch (in->key) {
            case UiKey::Enter:
                if (index().find(selection.cursor)) result.activated = selection.cursor;
                break;
            case UiKey::Delete:
            case UiKey::Backspace:
                for (const std::uint32_t i : selected_indices(index(), selection))
                    result.remove.push_back(index().keys[i]);
                break;
            case UiKey::A:
                if (mod && props.multiple) {
                    for (const std::string& k : index().keys)
                        if (selection.keys.insert(k)) result.changed = true;
                }
                break;
            case UiKey::Escape:
                if (!selection.keys.empty()) {
                    selection.keys.clear();
                    result.changed = true;
                }
                break;
            default: break;
        }
    }

    constrain();
    t = canvas_transform(view, size, scale, yUp);

    // ---- The context menu -----------------------------------------------------------------------------------------
    if (response.context && model) {
        CanvasContext context;
        if (ui.focus_visible()) {  // from the keyboard: of the item it is on
            const auto i = index().find(selection.cursor);
            context.at = i ? index().rects[*i].center() : t.to_canvas(Vec2{size.x * 0.5f, size.y * 0.5f});
            if (i) context.key = selection.cursor;
        } else {
            context.at = t.to_canvas(pointerPx);
            if (const auto i = item_at(index(), *model, t, pointerPx, scale, props.covered, state.scratch))
                context.key = index().keys[*i];
        }
        if (!context.key.empty() && !selection.contains(context.key)) select_only(context.key);
        if (!context.key.empty()) selection.cursor = context.key;
        result.context = std::move(context);
    }

    // ---- The drag -------------------------------------------------------------------------------------------------
    const bool own = !response.panDrag;
    if (own && response.dragStarted && model && !response.dragCancelled && state.gesture != Gesture::Tool) {
        state.narrow.clear();
        const Vec2 at = state.pressAt * scale;
        const auto hit = item_at(index(), *model, t, at, scale, props.covered, state.scratch);
        state.gesture = Gesture::None;
        state.dx = state.dy = 0.0;
        state.guideX = state.guideY = std::nullopt;
        if (hit) {
            if (props.movable && model->movable(*hit) && selection.contains(index().keys[*hit])) {
                state.moving.clear();
                std::vector<std::uint32_t> items;
                for (const std::uint32_t i : selected_indices(index(), selection))
                    if (model->movable(i)) items.push_back(i), state.moving.push_back(index().keys[i]);
                mark_moving(state);
                state.movingBounds = *bounds_of(index(), items);
                state.grab = t.to_canvas(at);
                state.gesture = Gesture::Move;
                state.snapX.clear();
                state.snapY.clear();
                if (props.snapItems) {
                    std::vector<std::uint32_t> along;
                    for (const std::uint32_t i : items) model->carried(i, along);
                    std::sort(along.begin(), along.end());
                    state.scratch.clear();
                    index().boxes.query(t.to_canvas(Rect{0.0f, 0.0f, size.x, size.y}), state.scratch);
                    for (const std::uint32_t i : state.scratch) {
                        if (std::binary_search(items.begin(), items.end(), i) ||
                            std::binary_search(along.begin(), along.end(), i))
                            continue;
                        const CanvasRect& r = index().rects[i];
                        for (const double x : {r.x, r.center().x, r.right()}) state.snapX.push_back(x);
                        for (const double y : {r.y, r.center().y, r.bottom()}) state.snapY.push_back(y);
                    }
                    std::sort(state.snapX.begin(), state.snapX.end());
                    std::sort(state.snapY.begin(), state.snapY.end());
                }
            }
        } else if (props.multiple) {
            state.gesture = Gesture::Box;
            state.boxFrom = state.boxTo = t.to_canvas(at);
            state.toggles = (response.modifiers & primary) != 0;
            state.before = selection.keys;  // empty unless Shift or Mod kept it at the press
            state.boxed.clear();
        }
    }
    const bool over = response.dragEnded || response.dragCancelled;
    const bool going = own && (response.dragging || response.dragStarted || over);
    const Vec2 dragged = (state.pressAt + response.dragTotal) * scale;

    if (state.gesture == Gesture::Tool && props.tool) {
        const bool cancelled = response.dragCancelled || retargeted;
        // Over: the drag ended, or it was never one and the button is up.
        const bool ended =
            !cancelled && (response.dragEnded || (!response.pressed && !response.dragging && !response.dragStarted));
        const Vec2 at =
            response.dragging || response.dragStarted || response.dragEnded ? dragged : state.pressAt * scale;
        props.tool->holding(response.dragging || response.dragStarted || response.dragEnded ? response.held
                                                                                            : response.modifiers);
        props.tool->drag(t.to_canvas(at), ended, cancelled);
        if (ended || cancelled) state.gesture = Gesture::None;
        refresh();
        t = canvas_transform(view, size, scale, yUp);
    } else if (state.gesture == Gesture::Move) {
        if (going && !response.dragCancelled) {
            const CanvasPoint now = t.to_canvas(dragged);
            double dx = now.x - state.grab.x, dy = now.y - state.grab.y;
            state.guideX = state.guideY = std::nullopt;
            if (props.snapMove) {
                const bool free = (response.held & mods::kAlt) != 0;
                const CanvasPoint to =
                    props.snapMove(state.movingItems, state.movingBounds, {dx, dy}, free, state.guideX);
                dx = to.x;
                dy = to.y;
                refresh();
            } else if ((response.held & mods::kAlt) == 0) {
                const auto snapped = [&](double delta, double lo, double mid, double hi, double pxPerUnit,
                                         const std::vector<double>& targets, std::optional<double>& guide) {
                    if (props.snapGrid) {
                        const double step = canvas_grid_step(pxPerUnit, 16.0 * double(scale), props.gridUnit);
                        return std::round((lo + delta) / step) * step - lo;
                    }
                    const double tolerance = double(kSnapPixels * scale) / pxPerUnit;
                    double best = delta, away = tolerance;
                    for (const double edge : {lo, mid, hi}) {
                        const auto target = canvas_snap(edge + delta, targets, tolerance);
                        if (target && std::abs(*target - edge - delta) <= away) {
                            away = std::abs(*target - edge - delta);
                            best = *target - edge;
                            guide = *target;
                        }
                    }
                    return best;
                };
                const CanvasRect& b = state.movingBounds;
                dx = snapped(dx, b.x, b.center().x, b.right(), std::abs(t.sx), state.snapX, state.guideX);
                dy = snapped(dy, b.y, b.center().y, b.bottom(), std::abs(t.sy), state.snapY, state.guideY);
            }
            if (response.dragStarted || response.dragEnded || dx != state.dx || dy != state.dy) {
                result.move = CanvasMove{{}, dx, dy, response.dragStarted, response.dragEnded, false};
                if (response.dragStarted || response.dragEnded) result.move->keys = state.moving;
                state.dx = dx;
                state.dy = dy;
            }
        }
        // Ended, given up, or gone without a word (the node was away for a build).
        if (response.dragCancelled || (!response.dragging && !response.dragEnded && !response.dragStarted)) {
            result.move = CanvasMove{state.moving, 0.0, 0.0, false, false, true};
            state.gesture = Gesture::None;
        } else if (response.dragEnded) {
            state.gesture = Gesture::None;
        }
    } else if (state.gesture == Gesture::Box) {
        bool changed = false;
        if (going && !response.dragCancelled) {
            state.boxTo = t.to_canvas(dragged);
            state.scratch.clear();
            const CanvasRect area = CanvasRect::between(state.boxFrom, state.boxTo);
            index().boxes.query(area, state.scratch);
            if (model) std::erase_if(state.scratch, [&](std::uint32_t i) { return !model->boxed(i, area); });
            // What entered the box or left it, and nothing else, is named.
            const auto take = [&](std::uint32_t i, bool inside) {
                const std::string& k = index().keys[i];
                const bool was = state.before.contains(k);
                if (state.toggles ? was != inside : was || inside) {
                    if (selection.keys.insert(k)) changed = true;
                } else if (selection.keys.erase(k)) {
                    changed = true;
                }
            };
            auto had = state.boxed.cbegin();
            auto has = state.scratch.cbegin();
            while (had != state.boxed.cend() || has != state.scratch.cend()) {
                if (has == state.scratch.cend() || (had != state.boxed.cend() && *had < *has))
                    take(*had++, false);
                else if (had == state.boxed.cend() || *has < *had)
                    take(*has++, true);
                else
                    ++had, ++has;
            }
            state.boxed = state.scratch;
        }
        if (response.dragCancelled && !(selection.keys == state.before)) {
            selection.keys = state.before;
            changed = true;
        }
        if (wasSelected) changed = !(selection.keys == *wasSelected);
        if (changed) result.changed = true;
        if (over || (!response.dragging && !response.dragStarted)) state.gesture = Gesture::None;
    }
    if (state.gesture == Gesture::None) state.guideX = state.guideY = std::nullopt;
    if (!state.narrow.empty() && !response.pressed && !response.dragStarted) {
        select_only(state.narrow);
        state.narrow.clear();
    }
    if (!state.pick.empty()) {
        if (response.dragStarted || response.dragging || response.dragEnded || response.dragCancelled) {
            state.pick.clear();
        } else if (!response.pressed) {
            result.picked = std::move(state.pick);
            state.pick.clear();
        }
    }

    if (result.move) result.move->target = state.target;

    // ---- Drops ----------------------------------------------------------------------------------------------------
    if (props.accept) {
        const DropHover hover = ui.drop_target(id);
        if (hover.data) {
            const CanvasPoint at = t.to_canvas(hover.pointer - Vec2{last.x, last.y});
            const DragData data = *hover.data;
            const DropVerdict verdict = props.accept(data, at);
            ui.drop_verdict(verdict);
            if (hover.dropped && verdict.accept) result.dropped = CanvasDrop{data, at};
            refresh();  // the callback is the host's: it may have changed the model
        }
    }

    const bool dragging = state.gesture != Gesture::None && state.gesture != Gesture::Tool;
    std::optional<std::uint32_t> hot;
    if (response.hovered && !dragging && !ui.space_held() && model)
        hot = item_at(index(), *model, t, pointerPx, scale, props.covered, state.scratch);
    if (response.hovered) result.pointer = t.to_canvas(pointerPx);
    if (hot) result.hot = index().keys[*hot];

    // ---- The picture ----------------------------------------------------------------------------------------------
    if (size.x > 0.0f && size.y > 0.0f) {
        const float margin = index().maxMinSize * scale + 2.0f * scale;
        const CanvasRect area = t.to_canvas(Rect{-margin, -margin, size.x + 2.0f * margin, size.y + 2.0f * margin});
        // Found again only when the items, a rect of one or the area is another one: not for the pointer.
        if (state.visibleIndex != state.indexVersion || state.visibleMoves != index().moves ||
            !(state.visibleArea == area)) {
            state.visible.clear();
            index().boxes.query(area, state.visible);
            state.visibleIndex = state.indexVersion;
            state.visibleMoves = index().moves;
            state.visibleArea = area;
        }
    } else {
        state.visible.clear();
        state.visibleIndex = 0;
    }
    result.visible = state.visible.size();
    ui.note_work(state.visible.size());

    const bool enabled = props.enabled;
    const bool ring = response.focused && ui.focus_visible();
    const std::optional<std::uint32_t> at = ring ? index().find(selection.cursor) : std::nullopt;
    const auto item_state = [&](std::uint32_t i) {
        CanvasItemState s;
        s.selected = i < state.picked.size() && state.picked[i] != 0;
        s.hot = hot && *hot == i;
        s.cursor = at && *at == i;
        s.moving = state.gesture == Gesture::Move && i < state.movingBit.size() && state.movingBit[i] != 0;
        s.off = !enabled;
        return s;
    };

    // The copy of the selection the registry reads; what changes in it is told to the tool, so that it need not look.
    if (model) {
        if (!state.items) state.items = std::make_shared<CanvasItems>();
        CanvasItems& items = *state.items;
        if (!items.selection) items.selection = std::make_shared<Selection>();
        // With a revision, only when the host says the keys are others or this build changed them.
        if (props.selectionRevision == 0 || props.selectionRevision != state.seenRevision ||
            state.seenSelection != &selection || result.changed) {
            // Counted as work also without a revision: a host that forgets it pays this in every build.
            ui.note_work(selection.keys.size());
            if (canvasui::match_keys(items.selection->keys, selection.keys)) ++state.selectionVersion;
            state.seenRevision = props.selectionRevision;
            state.seenSelection = &selection;
        }
        if (props.tool) props.tool->selection_is(state.selectionVersion);
        // Looked up when one of the two changes, not for every item of every build.
        if (state.pickedIndex != state.index || state.pickedVersion != state.selectionVersion) {
            if (props.selectionRevision != 0) ui.note_work(items.selection->keys.size());
            state.picked.assign(index().count, 0);
            for (const std::string& k : items.selection->keys)
                if (const auto i = index().find(k)) state.picked[*i] = 1;
            state.pickedIndex = state.index;
            state.pickedVersion = state.selectionVersion;
        }
    }

    // Scalars alone: nothing here is looked at item by item.
    const bool layered = model && model->draws_over();
    Stamp layerStamp;
    layerStamp.add(state.indexVersion).add(index().moves).add(state.selectionVersion);
    layerStamp.add(state.gesture == Gesture::Move ? state.movingVersion : std::uint64_t(0));
    layerStamp.add(view.x).add(view.y).add(view.zoomX).add(view.zoomY);
    layerStamp.add(double(size.x)).add(double(size.y)).theme(ui.theme(), scale);
    layerStamp.add(std::uint64_t((props.grid ? 1 : 0) | (props.rulers ? 2 : 0) | (yUp ? 4 : 0) | (enabled ? 8 : 0)));
    layerStamp.add(props.gridUnit).add(props.drawRevision).add(props.tool ? props.tool->drawn() : std::uint64_t(0));
    Stamp stamp = layerStamp;
    stamp.add(hot ? std::uint64_t(*hot) + 1 : std::uint64_t(0)).add(at ? std::uint64_t(*at) + 1 : std::uint64_t(0));
    if (state.gesture == Gesture::Box)
        stamp.add(state.boxFrom.x).add(state.boxFrom.y).add(state.boxTo.x).add(state.boxTo.y);
    stamp.add(state.guideX ? *state.guideX : 0.5).add(std::uint64_t(state.guideX ? 1 : 0));
    stamp.add(state.guideY ? *state.guideY : 0.5).add(std::uint64_t(state.guideY ? 1 : 0));

    const bool always =
        ((props.underlay || props.overlay) && props.drawRevision == 0) || state.texts.behind || !state.picture;
    const bool under = layered && (always || !state.under || state.underStamp != layerStamp.value());
    if (!layered) state.under.reset();
    if (always || under || state.stamp != stamp.value()) {
        state.texts.begin_frame();
        const bool sized = size.x > 0.0f && size.y > 0.0f;
        const auto made = [&] {
            auto out = std::make_shared<Canvas>();
            out->width = size.x;
            out->height = size.y;
            return out;
        };
        // A callback that changed the model: what was found no longer names these items.
        const auto fits = [&] {
            if (model && !index().fits(model)) ui.invalidate();
            return model && index().fits(model);
        };
        const auto draw = [&](CanvasPainter& painter, std::uint32_t i, const CanvasItemState& s) {
            state.texts.draws(std::uint64_t(i) + 1);
            model->draw(i, painter, s);
        };
        const auto below = [&](CanvasPainter& painter) {
            if (props.grid) painter.grid(true, true, props.gridUnit);
            if (props.underlay) props.underlay(painter);
            if (!fits()) return;
            for (const std::uint32_t i : state.visible) {
                // Under a picture of its own, the item under the pointer and the cursor are drawn with the one above.
                if (model->quiet(i) && (layered || (hot != i && at != i))) continue;
                CanvasItemState s = item_state(i);
                if (layered) s.hot = s.cursor = false;
                draw(painter, i, s);
            }
        };
        const auto above = [&](CanvasPainter& painter) {
            if (state.gesture == Gesture::Box) {
                const Rect r = t.to_px(CanvasRect::between(state.boxFrom, state.boxTo));
                painter.px_box(r, painter.color(ColorRole::Selected, 0.15f));
                painter.px_border(r, painter.color(ColorRole::SelectedLine), 0.0f, 1.0f / scale);
            }
            const Color guide = painter.color(ColorRole::TextDim);
            if (state.guideX) {
                const float x = t.to_px(CanvasPoint{*state.guideX, 0.0}).x;
                painter.px_line({x, 0.0f}, {x, size.y}, guide, 1.0f / scale);
            }
            if (state.guideY) {
                const float y = t.to_px(CanvasPoint{0.0, *state.guideY}).y;
                painter.px_line({0.0f, y}, {size.x, y}, guide, 1.0f / scale);
            }
            state.texts.draws(~std::uint64_t(0));
            if (props.overlay) props.overlay(painter);
            if (props.rulers) canvasui::draw_rulers(painter, true, true);
        };
        if (under) {
            auto picture = made();
            if (sized) {
                CanvasPainter painter(ui, *picture, t, size, float(view.zoomX), &state.texts);
                below(painter);
            }
            state.under = std::move(picture);
            state.underStamp = layerStamp.value();
        }
        auto picture = made();
        picture->below = state.under;
        if (sized) {
            CanvasPainter painter(ui, *picture, t, size, float(view.zoomX), &state.texts);
            if (!layered) {
                below(painter);
            } else if (fits()) {
                // The cursor, then the item under the pointer: once when they are one.
                // A canvas that is off shows neither, and a second coat of its half transparent ink would show: only
                // what was left out under is drawn.
                for (const std::optional<std::uint32_t>& i : {at, at == hot ? std::nullopt : hot})
                    if (i && (enabled || model->quiet(*i))) draw(painter, *i, item_state(*i));
            }
            above(painter);
        }
        state.picture = std::move(picture);
        state.stamp = stamp.value();
        if (state.texts.behind) ui.invalidate();  // the rest have their turn in the next frames
    }

    // ---- The node -------------------------------------------------------------------------------------------------
    NodeDesc desc = canvasui::canvas_node("canvas", props.name, props.layout, props.enabled, props.reason,
                                          props.tooltip, props.shown);
    desc.input.wheel = props.takesWheel;
    if (props.wheelPasses) {  // the node keeps the wheel with Mod only (input.cpp)
        desc.input.wheelAxes = ScrollAxis::Y;
        desc.input.wheelZooms = desc.input.wheelAtStart = desc.input.wheelAtEnd = true;
    }
    desc.input.escape = response.focused && (!selection.keys.empty() || (props.tool && props.tool->wants_escape()));
    desc.input.confirms = props.tool && props.enabled && props.tool->wants_confirm();
    desc.canvas = state.picture;
    if (!model || model->count() == 0) {
        desc.text = props.placeholder;
        desc.look.wrap = true;
        desc.look.align = render::UiTextAlign::Center;
    }
    if (props.content) {
        result.node = ui.open(key, desc);
        props.content(ui, t);
        ui.close();
    } else {
        result.node = ui.leaf(key, desc);
    }
    widget::note_response(result, response);
    result.viewChanged = view.x != was.x || view.y != was.y || view.zoomX != was.zoomX || view.zoomY != was.zoomY;
    if (scale > 0.0f) result.size = size * (1.0f / scale);
    // The node went to the screen before the host answers what is reported: show what it does with it.
    if (result.viewChanged) ui.invalidate();

    // ---- The registry ---------------------------------------------------------------------------------------------
    if (model) {
        CanvasItems& items = *state.items;
        items.node = id;
        items.index = state.index;
        items.transform = t;
        items.origin = {last.x, last.y};
        items.scale = scale;
        items.covered = props.covered;
        ui.set_items(id, state.items);
        ui.set_virtual_rows(id, id, [kept = state.index](std::string_view wanted) -> std::optional<NoRow> {
            if (kept->find(wanted)) return std::nullopt;
            return NoRow{"the canvas has no item '" + std::string(wanted.substr(0, 128)) + "'",
                         did_you_mean(wanted.substr(0, 128), kept->keys)};
        });
    }
    return result;
}

}  // namespace fa::toolui
