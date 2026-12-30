// Routing of the pointer, the wheel, the keyboard and text on the nodes of the last build, and where the keyboard is
// (docs/design/TOOLUI.md, "Input").
#include <algorithm>
#include <cmath>
#include <utility>

#include "clean_value.h"
#include "clip.h"
#include "fa/toolui/tree.h"
#include "input_state.h"

namespace fa::toolui {

namespace {

// What a group remembers: where Tab goes back to.
struct GroupMemory {
    std::string last;
};

bool interactive(const Interaction& i) {
    return i.click || i.drag || i.focus || i.text || i.context || i.foreign || i.hover || i.set || i.wheel ||
           i.motion || i.tabs || i.arrows || i.pan;
}

// Half open, so that of two nodes side by side one point is in one of them.
bool under(const Node& n, Vec2 p) {
    const auto in = [&](const Rect& r) { return p.x >= r.x && p.y >= r.y && p.x < r.x + r.w && p.y < r.y + r.h; };
    return in(n.rect) && in(n.clip);
}

bool navigation_key(UiKey key) {
    return key == UiKey::Left || key == UiKey::Right || key == UiKey::Up || key == UiKey::Down || key == UiKey::Home ||
           key == UiKey::End || key == UiKey::PageUp || key == UiKey::PageDown;
}

// Whether a shortcut may take this chord from a node that is being typed in: a function key, Ctrl+Tab, or one with
// the platform's modifier that no field uses to edit. A chord with Alt types characters on several keyboards.
bool passes_text(UiKey key, std::uint8_t held, bool mac) {
    if (key >= UiKey::F1 && key <= UiKey::F12) return true;
    if (held & mods::kAlt) return false;
    if (key == UiKey::Tab && (held & mods::kCtrl)) return true;  // the next panel, on every platform
    if (!(held & (mac ? mods::kSuper : mods::kCtrl))) return false;
    return !(navigation_key(key) || key == UiKey::A || key == UiKey::C || key == UiKey::V || key == UiKey::X ||
             key == UiKey::Y || key == UiKey::Z || key == UiKey::Backspace || key == UiKey::Insert ||
             key == UiKey::Delete);
}

// The undo and redo chords of a node that is typed in, when it has nothing to undo or redo.
bool passes_history(const Interaction& input, UiKey key, std::uint8_t held, bool mac) {
    const std::uint8_t primary = mac ? mods::kSuper : mods::kCtrl;
    if (key == UiKey::Z && held == primary) return input.passUndo;
    if (key == UiKey::Z && held == std::uint8_t(primary | mods::kShift)) return input.passRedo;
    return !mac && key == UiKey::Y && held == mods::kCtrl && input.passRedo;
}

float finite_or(float v, float fallback) { return std::isfinite(v) ? std::clamp(v, -1.0e6f, 1.0e6f) : fallback; }

int code_points(const std::string& text) {
    int n = 0;
    for (const char c : text)
        if ((static_cast<unsigned char>(c) & 0xC0) != 0x80) ++n;
    return n;
}

}  // namespace

// ---- Looking things up ----------------------------------------------------------------------------------------------

NodeIndex Ui::top_at(Vec2 point) const {
    for (std::size_t k = paint_.size(); k-- > 0;) {
        const Node& n = nodes_[paint_[k]];
        if (under(n, point) && !n.input.passThrough && !n.input.hollow) return paint_[k];
    }
    return kNoNode;
}

// The node that acts for a point on `hit`: it, or the nearest ancestor that does anything. An overlay does not pass what
// lands on it to the node that declared it.
NodeIndex Ui::target_of(NodeIndex hit) const {
    for (NodeIndex i = hit; i != kNoNode; i = nodes_[i].parent) {
        if (interactive(nodes_[i].input)) return i;
        if (nodes_[i].overlay) break;
    }
    return kNoNode;
}

NodeIndex Ui::pan_area(NodeIndex hit) const {
    for (NodeIndex i = hit; i != kNoNode; i = nodes_[i].parent) {
        if (nodes_[i].input.pan && nodes_[i].enabled) return i;
        if (nodes_[i].overlay) break;
    }
    return kNoNode;
}

bool Ui::space_held() const { return io_->spaceHeld; }

NodeIndex Ui::top_modal() const {
    NodeIndex top = kNoNode;
    for (std::size_t i = 0; i < count_; ++i) {
        const Node& n = nodes_[i];
        if (n.input.modal && n.shown && n.order != kNotPainted && (top == kNoNode || n.order > nodes_[top].order))
            top = NodeIndex(i);
    }
    return top;
}

// A modal keeps everything that is not inside it or drawn above it out of reach.
bool Ui::allowed(NodeIndex node, NodeIndex modal) const {
    if (modal == kNoNode) return true;
    if (node >= modal && node < nodes_[modal].metrics.end) return true;
    return nodes_[node].layer > 0 && nodes_[node].order != kNotPainted && nodes_[node].order > nodes_[modal].order;
}

NodeIndex Ui::blocking_modal(NodeIndex node) const {
    if (building_ || node >= count_) return kNoNode;
    const NodeIndex modal = top_modal();
    return allowed(node, modal) ? kNoNode : modal;
}

bool Ui::focus_blocked() const {
    const Node* n = focus_.empty() ? nullptr : find(focus_);
    return n && blocking_modal(NodeIndex(n - nodes_.data())) != kNoNode;
}

static bool takes_keys(const Node& n) { return n.input.focus || n.input.text || n.input.foreign; }

bool Ui::can_focus(NodeIndex i, NodeIndex modal) const {
    const Node& n = nodes_[i];
    if (!takes_keys(n)) return false;
    if (!n.shown || !n.enabled || n.order == kNotPainted || n.rect.w <= 0 || n.rect.h <= 0 || !allowed(i, modal))
        return false;
    if (n.visible()) return true;
    for (NodeIndex p = n.parent; p != kNoNode; p = nodes_[p].parent)
        if (nodes_[p].layout.scroll != ScrollAxis::None) return true;  // it can be scrolled to
    return false;
}

// Where a press on `hit` puts the keyboard in a window whose presses take none: see Interaction::keepsKeyboard.
NodeIndex Ui::panel_keys(NodeIndex hit, NodeIndex modal) const {
    NodeIndex canvas = kNoNode, panel = hit;
    const auto holds = [](const Node& n) { return n.input.pan || n.input.panelKeys; };
    for (; panel != kNoNode && !nodes_[panel].input.keepsKeyboard; panel = nodes_[panel].parent)
        if (canvas == kNoNode && holds(nodes_[panel]) && can_focus(panel, modal)) canvas = panel;
    if (panel == kNoNode || canvas != kNoNode) return panel == kNoNode ? kNoNode : canvas;
    // A canvas of the panel that has the keyboard keeps it: Delete after "Fit" is still the canvas's.
    if (const Node* held = focus_.empty() ? nullptr : find(focus_); held && holds(*held)) {
        const NodeIndex at = NodeIndex(held - nodes_.data());
        NodeIndex up = at;
        while (up != kNoNode && up != panel) up = nodes_[up].parent;
        if (up == panel && can_focus(at, modal)) return at;
    }
    if (can_focus(panel, modal)) return panel;
    for (NodeIndex i = nodes_[panel].firstChild; i != kNoNode;) {
        if (holds(nodes_[i]) && can_focus(i, modal)) return i;
        if (nodes_[i].firstChild != kNoNode) {
            i = nodes_[i].firstChild;
            continue;
        }
        while (i != panel && nodes_[i].nextSibling == kNoNode) i = nodes_[i].parent;
        if (i == panel) break;
        i = nodes_[i].nextSibling;
    }
    return kNoNode;
}

// The node the keyboard is on, when it can take keys now.
NodeIndex Ui::focused_node() const {
    if (focus_.empty()) return kNoNode;
    const Node* n = find(focus_);
    if (!n || !n->shown) return kNoNode;
    const NodeIndex i = NodeIndex(n - nodes_.data());
    return allowed(i, top_modal()) ? i : kNoNode;
}

NodeIndex Ui::target_at(float x, float y) const {
    if (building_) return kNoNode;
    const NodeIndex hit = top_at({x, y});
    if (hit == kNoNode || !allowed(hit, top_modal())) return kNoNode;
    return target_of(hit);
}

NodeIndex Ui::node_at(float x, float y) const { return building_ ? kNoNode : top_at({x, y}); }

bool Ui::pointer_down() const { return io_->captured; }

std::optional<AppCursor> Ui::cursor() const {
    const InputState& io = *io_;
    if (building_ || !io.pointerKnown) return std::nullopt;
    if (io.drag.active) return io.drag.refused ? AppCursor::NotAllowed : AppCursor::Arrow;
    const Node* held = nullptr;
    if (io.captured) {
        // What is held keeps its shape wherever the pointer goes.
        if (io.captureForeign || io.capture.empty()) return std::nullopt;
        held = find(io.capture);
    } else if (const NodeIndex at = target_at(io.pointer.x, io.pointer.y); at != kNoNode && at != 0) {
        held = &nodes_[at];
    }
    if (!held || held->input.foreign) return std::nullopt;
    if (!held->enabled) return AppCursor::Arrow;
    switch (held->role) {
        // A handle is thin across the way it moves.
        case Role::Splitter: return held->rect.w < held->rect.h ? AppCursor::ColumnResize : AppCursor::RowResize;
        case Role::TextField: return AppCursor::Text;
        case Role::Link: return AppCursor::Pointer;
        default: return AppCursor::Arrow;
    }
}

std::uint64_t Ui::pointer_stirred() const { return io_->stirred; }

void Ui::end_gesture() { io_->lastClick.clear(); }

// ---- Keeping track ----------------------------------------------------------------------------------------------------

void Ui::note(const Node& node, const char* event, const Json& value) {
    if (!node.fromData) return;
    std::vector<UiEvent>& events = io_->events;
    if (events.size() >= kMaxQueued) events.erase(events.begin());
    events.push_back({std::string(node.id), event, value, node.secret});
}

void Ui::end_composition() {
    if (io_->composition.text.empty()) return;
    io_->composition = {};
    ++io_->cancels;
    io_->again = true;
}

// Leaving a field keeps what was being composed in it, as a native field does: it is typed there, and the platform is
// told to forget its composition.
void Ui::confirm_composition() {
    InputState& io = *io_;
    if (io.composition.text.empty()) return;
    const Node* n = find(focus_);
    if (n && n->shown && n->enabled && n->input.text)
        deliver(InputEvent::commit(io.composition.text, io.now), FieldInput::Kind::Commit);
    end_composition();
}

NodeIndex Ui::group_of(NodeIndex node) const {
    for (NodeIndex p = nodes_[node].parent; p != kNoNode; p = nodes_[p].parent)
        if (nodes_[p].input.group != FocusGroup::None) return p;
    return kNoNode;
}

void Ui::move_focus(const std::string& id, bool byKeyboard) {
    InputState& io = *io_;
    if (id == focus_) {
        if (byKeyboard != io.focusVisible) io.again = true;
        io.focusVisible = byKeyboard;
        return;
    }
    confirm_composition();
    if (!focus_.empty()) {
        if (const Node* left = find(focus_); left && left->input.text) io.leftText = true;
        io.pending[focus_].focusLost = true;
        std::erase(io.history, focus_);
        io.history.push_back(focus_);
        if (io.history.size() > kMaxFocusHistory) io.history.erase(io.history.begin());
    }
    focus_ = id;
    if (!focus_.empty()) io.pending[focus_].focusGained = true;
    io.focusVisible = byKeyboard;
    io.caretRect = {};
    io.blinkFrom = io.now;
    io.again = true;
    if (!building_) {
        if (const Node* n = find(focus_)) {
            const NodeIndex group = group_of(NodeIndex(n - nodes_.data()));
            if (group != kNoNode) state<GroupMemory>(nodes_[group].id).last = focus_;
        }
    }
}

void Ui::set_focus(std::string_view id) {
    InputState& io = *io_;
    if (building_) {
        // Whether it may go there is only known once everything is declared: end_input() decides.
        if (!io.codeFocus) io.focusBefore = focus_;
        io.codeFocus = true;
        focus_ = id;
        return;
    }
    const Node* n = find(id);
    if (n && blocking_modal(NodeIndex(n - nodes_.data())) != kNoNode) return;
    move_focus(std::string(id), io.focusVisible);
}

void Ui::give_back_focus(std::string_view id) {
    set_focus(id);
    if (!focus_.empty() && focus_ == id) io_->pending[focus_].focusResumed = true;
}

void Ui::move_hot(const std::string& id) {
    if (id == hot_) return;
    hot_ = id;
    io_->hotSince = io_->now;
    io_->again = true;
}

// ---- The build --------------------------------------------------------------------------------------------------------

void Ui::begin_input() {
    InputState& io = *io_;
    io.current = std::move(io.pending);
    io.pending.clear();
    io.again = false;
    io.dirty.store(false);
    io.wakeAt = io.holdAt;  // infinity unless a finger is held still
    io.animating = false;
    io.stringsGeneration = strings_.generation();
    io.frame = frame_;
    // What the code is about to act on may change what it declares before reading it: one more build shows it.
    for (const auto& [id, r] : io.current) {
        if (r.clicks > 0 || r.doubleClicked || r.context || r.middle || r.dismissed || r.dragStarted || r.dragEnded ||
            r.dragCancelled || r.focusGained || r.focusLost || r.setValue || !r.input.empty() ||
            r.dragDelta.x != 0.0f || r.dragDelta.y != 0.0f || r.wheel.x != 0.0f || r.wheel.y != 0.0f || r.pinch != 1.0f)
            io.again = true;
    }
}

void Ui::end_input() {
    InputState& io = *io_;
    io.current.clear();

    // What set_focus() asked for. Refused, it changes nothing: a build that asks every time must come to rest.
    if (std::exchange(io.codeFocus, false)) {
        std::string to = std::exchange(focus_, std::move(io.focusBefore));
        const NodeIndex over = top_modal();
        const Node* n = find(to.empty() ? focus_ : to);
        // A node that takes no keys itself gives the keyboard to the first one inside it that does.
        if (!to.empty() && n && !takes_keys(*n)) {
            const auto depth = n->depth;
            for (auto i = std::size_t(n - nodes_.data()) + 1; i < count_ && nodes_[i].depth > depth; ++i) {
                if (!takes_keys(nodes_[i]) || !nodes_[i].shown || !nodes_[i].enabled) continue;
                n = &nodes_[i];
                to = std::string(n->id);
                break;
            }
        }
        const bool inReach = n && n->shown && allowed(NodeIndex(n - nodes_.data()), over);
        // A dialog keeps the keyboard it has: taking it away would only have it taken again.
        if (to.empty() ? over == kNoNode || !inReach : inReach) {
            move_focus(to, io.focusVisible);
        } else if (!to.empty() && n && n->shown) {  // behind a dialog: where the keyboard goes back to when it closes
            std::erase(io.history, to);
            io.history.push_back(to);
        }
    }

    // An edit whose node is gone would leave the host's Undo step open.
    for (auto it = io.edits.begin(); it != io.edits.end();) {
        const Node* n = find(it->first);
        if (n && n->shown) {
            ++it;
            continue;
        }
        const std::string id = it->first;
        const Json last = it->second.last;
        ++it;
        edit_commit(id, last);
    }

    if (io.captured && !io.capture.empty()) {
        const Node* n = find(io.capture);
        if (!n || !n->shown) {
            release(true);
            io.captured = true;  // the button is still down: its release is used up
        }
    }

    const NodeIndex modal = top_modal();
    // The node with the keyboard is gone: back to where it was.
    if (!focus_.empty()) {
        const Node* n = find(focus_);
        if (!n || !n->shown) {
            end_composition();
            focus_.clear();
            for (std::size_t k = io.history.size(); k-- > 0 && focus_.empty();) {
                const Node* back = find(io.history[k]);
                // What is behind a dialog is kept: the keyboard goes back to it when the dialog closes.
                if (back && !allowed(NodeIndex(back - nodes_.data()), modal)) continue;
                if (back && can_focus(NodeIndex(back - nodes_.data()), modal)) focus_ = io.history[k];
                io.history.erase(io.history.begin() + std::ptrdiff_t(k));
            }
            if (!focus_.empty()) io.pending[focus_].focusGained = true;
            io.caretRect = {};
            io.again = true;
        }
    }
    // A modal takes the keyboard when it appears.
    if (modal != kNoNode) {
        const Node* n = focus_.empty() ? nullptr : find(focus_);
        if (!n || !allowed(NodeIndex(n - nodes_.data()), modal)) {
            const NodeIndex to = dialog_focus(modal);
            if (to != kNoNode) move_focus(std::string(nodes_[to].id), io.focusVisible);
        }
    }
    if (const Node* n = focus_.empty() ? nullptr : find(focus_)) {
        const NodeIndex group = group_of(NodeIndex(n - nodes_.data()));
        if (group != kNoNode) state<GroupMemory>(nodes_[group].id).last = focus_;
        if (!(n->input.text && n->enabled))
            end_composition();
        else if (!allowed(NodeIndex(n - nodes_.data()), modal))
            confirm_composition();  // a dialog with nothing to focus came over the field
    }

    // What is under the pointer may have moved.
    if (io.pointerKnown) {
        const NodeIndex target = target_at(io.pointer.x, io.pointer.y);
        std::string id = target == kNoNode ? std::string() : std::string(nodes_[target].id);
        if (io.captured && (id != io.capture || io.panning)) id.clear();
        move_hot(id);
    }

    io.hasLive = io.spinning = false;
    for (const NodeIndex i : paint_) {
        if (nodes_[i].input.live) io.hasLive = true;
        if (nodes_[i].input.spins && !io.settings.reduceMotion && nodes_[i].visible()) io.spinning = true;
    }
    // A picture made for another size than the node got: it is made again.
    for (std::size_t i = 0; i < count_; ++i) {
        const Node& n = nodes_[i];
        if (n.canvas && n.shown && (n.canvas->width != n.rect.w || n.canvas->height != n.rect.h)) io.again = true;
    }
    io.spinDrawn = std::floor(io.now * kSpinSteps);
    io.caretDrawn = caret_visible();
}

NodeIndex Ui::dialog_focus(NodeIndex modal) const {
    const auto first_in = [&](NodeIndex from) {
        for (NodeIndex i = from; i < nodes_[from].metrics.end; ++i)
            if (can_focus(i, modal)) return i;
        return kNoNode;
    };
    NodeIndex marked = kNoNode, to = kNoNode;
    for (const std::string& id : initialFocus_) {
        const Node* n = find(id);
        if (!n) continue;
        const NodeIndex i = NodeIndex(n - nodes_.data());
        if (i < modal || i >= nodes_[modal].metrics.end) continue;
        to = first_in(i);
        if (to != kNoNode) {
            marked = i;
            break;
        }
    }
    if (to == kNoNode) to = first_in(modal);
    if (to == kNoNode || to == marked) return to;
    // A group that is entered at its selection (radios, segments, tabs, list items): the selected one.
    const NodeIndex group = group_of(to);
    if (group == kNoNode || !nodes_[group].input.groupAtSelected) return to;
    for (NodeIndex i = group; i < nodes_[group].metrics.end; ++i)
        if (nodes_[i].selected && group_of(i) == group && can_focus(i, modal)) return i;
    return to;
}

// ---- Events -------------------------------------------------------------------------------------------------------------

bool Ui::press_shortcut(const InputEvent& event) {
    if (building_ || count_ == 0 || event.type != EventType::KeyDown) return false;
    // A dialog waits for its answer in its own window: a key of another one does not give it.
    if (top_modal() != kNoNode) return false;
    if (std::isfinite(event.time) && event.time > io_->now) io_->now = event.time;
    return run_shortcut(event, kNoNode);
}

void Ui::feed_held() {
    InputState& io = *io_;
    io.leftText = false;
    const std::vector<InputEvent> held = std::exchange(io.heldEvents, {});
    for (const InputEvent& event : held) feed(event);
    io.heldOver.reset();
}

InputResult Ui::feed(const InputEvent& event) {
    InputResult out;
    if (building_ || count_ == 0) return out;
    InputState& io = *io_;
    if (std::isfinite(event.time) && event.time > io.now) io.now = event.time;
    const bool moves = event.type == EventType::PointerMove;
    if (!io.heldEvents.empty() && !moves) feed_held();  // anything else keeps its order: nothing waits any longer
    const bool lifts = event.type == EventType::PointerUp && io.leftText && io.captured && !io.captureForeign &&
                       !io.dragging && !io.panning && event.button == io.button;
    if (lifts || (moves && !io.heldEvents.empty())) {
        if (lifts) {
            const NodeIndex hit = top_at({event.x, event.y});
            const NodeIndex target = hit == kNoNode || !allowed(hit, top_modal()) ? kNoNode : target_of(hit);
            io.heldOver = target != kNoNode && nodes_[target].id == io.capture;
        }
        io.heldEvents.push_back(event);
        io.again = true;
        out.used = io.pressUsed;
        return out;
    }
    switch (event.type) {
        case EventType::PointerMove:
        case EventType::PointerDown:
        case EventType::PointerUp:
        case EventType::PointerLeave:
        case EventType::PointerCancel: pointer_event(event, out); break;
        case EventType::Wheel:
        case EventType::Pinch: wheel_event(event, out); break;
        case EventType::KeyDown: io.stirred = 0; [[fallthrough]];
        case EventType::KeyUp: {
            const bool held = top_modal() != kNoNode;  // before the key closes it
            key_event(event, out);
            out.used = out.used || held;  // under a modal nothing is left for the host
            break;
        }
        case EventType::Text:
        case EventType::Composition:
        case EventType::CompositionCommit:
            io.stirred = 0;
            text_event(event, out);
            break;
        case EventType::SetValue: set_event(event, out); break;
        case EventType::WindowFocus:
            if (!event.focused) {
                confirm_composition();  // what was being composed is kept, as when the keyboard leaves the field
                release(true);
                io.escapeTaken = false;  // its release will not arrive
                io.spaceHeld = false;
                io.spaceFor.clear();
                io.pointerKnown = false;
                move_hot({});
            }
            if (io.windowFocused != event.focused) io.again = true;
            io.windowFocused = event.focused;
            io.blinkFrom = io.now;
            break;
    }
    return out;
}

void Ui::release(bool cancelled) {
    InputState& io = *io_;
    if (!io.captured) return;
    if (io.dragging && !io.captureForeign && !io.capture.empty()) {
        Response& r = io.pending[io.capture];
        (cancelled ? r.dragCancelled : r.dragEnded) = true;
        r.panDrag = io.panDrag;
    }
    drag_released(cancelled);
    io.captured = io.dragging = io.panning = io.captureForeign = false;
    io.capture.clear();
    io.panArea.clear();
    io.barArea.clear();
    pressed_.clear();
    io.holdAt = std::numeric_limits<double>::infinity();
    io.again = true;
}

std::uint64_t Ui::presses() const { return io_->presses; }
const std::string& Ui::pressed_content() const { return io_->pressedContent; }

void Ui::finger_held() {
    InputState& io = *io_;
    if (!io.captured || io.now < io.holdAt) return;
    io.holdAt = std::numeric_limits<double>::infinity();
    const Node* held = io.capture.empty() ? nullptr : find(io.capture);
    if (!held || !held->enabled) return;
    for (NodeIndex c = NodeIndex(held - nodes_.data()); c != kNoNode;
         c = nodes_[c].overlay ? kNoNode : nodes_[c].parent) {
        if (!nodes_[c].input.context) continue;
        // As the right button: the release then presses nothing.
        Response& asked = io.pending[std::string(nodes_[c].id)];
        asked.context = true;
        asked.modifiers = io.pressModifiers;
        note(nodes_[c], "context");
        io.captureContext = true;
        io.lastClick.clear();
        pressed_.clear();
        io.again = true;
        return;
    }
}

// What was done to `id` and to what it holds was done to another object (edit_retarget()).
void Ui::retarget_input(std::string_view id) {
    InputState& io = *io_;
    const auto within = [id](std::string_view other) {
        return other.starts_with(id) && (other.size() == id.size() || other[id.size()] == '/');
    };
    std::vector<std::string> open;
    for (const auto& [key, edit] : io.edits)
        if (within(key)) open.push_back(key);
    for (const std::string& key : open) edit_cancel(key);
    if (io.captured && within(io.capture)) {
        release(true);
        io.captured = true;  // the button is still down: its release is used up
    }
    // Nothing of it is told, the end of that drag included: the widget drops what it kept of it (edit_retarget()).
    std::erase_if(io.current, [&](const auto& held) { return within(held.first); });
    std::erase_if(io.pending, [&](const auto& held) { return within(held.first); });
    if (within(focus_)) end_composition();
    io.again = true;
}

// A press closes what is open beside it, the top-most first, until one that it lands in or under.
std::vector<NodeIndex> Ui::closed_by_press(NodeIndex hit) const {
    std::vector<NodeIndex> open;
    const NodeIndex modal = top_modal();  // behind it a press closes nothing
    for (std::size_t i = 0; i < count_; ++i) {
        const Node& n = nodes_[i];
        if ((n.input.dismiss == Dismiss::Outside || n.input.dismiss == Dismiss::Swallow) && n.shown &&
            n.order != kNotPainted && allowed(NodeIndex(i), modal))
            open.push_back(NodeIndex(i));
    }
    std::sort(open.begin(), open.end(), [&](NodeIndex a, NodeIndex b) { return nodes_[a].order > nodes_[b].order; });
    const auto kept = std::find_if(open.begin(), open.end(), [&](NodeIndex d) {
        return hit != kNoNode && ((hit >= d && hit < nodes_[d].metrics.end) || nodes_[hit].order > nodes_[d].order);
    });
    open.erase(kept, open.end());
    // A press on the anchor of one that lets presses through is the anchor's: the button that opened it closes it.
    std::erase_if(open, [&](NodeIndex d) {
        const Node& n = nodes_[d];
        if (hit == kNoNode || n.input.dismiss != Dismiss::Outside || !n.overlay || n.overlay->anchor.empty())
            return false;
        const Node* anchor = find(n.overlay->anchor);
        if (!anchor) anchor = find(std::string(nodes_[0].id) + "/" + n.overlay->anchor);
        if (!anchor) return false;
        const NodeIndex a = NodeIndex(anchor - nodes_.data());
        return a != 0 && hit >= a && hit < anchor->metrics.end;
    });
    return open;
}

void Ui::outside_press(NodeIndex hit, bool& swallowed) {
    for (const NodeIndex d : closed_by_press(hit)) {
        io_->pending[std::string(nodes_[d].id)].dismissed = true;
        note(nodes_[d], "dismiss");
        io_->again = true;
        if (nodes_[d].input.dismiss == Dismiss::Swallow) swallowed = true;
    }
}

void Ui::pointer_event(const InputEvent& event, InputResult& out) {
    InputState& io = *io_;
    if (event.type == EventType::PointerLeave) {
        if (io.captured) return;  // a drag goes on outside the window
        io.pointerKnown = false;
        move_hot({});
        out.left = std::exchange(io.foreignHover, {});
        return;
    }
    if (event.type == EventType::PointerCancel) {
        if (io.captured && io.captureForeign) {
            out.host = true;
            out.owner = io.capture;
        }
        out.used = io.captured && io.pressUsed;
        release(true);
        io.pointerKnown = false;
        move_hot({});
        return;
    }
    if (!std::isfinite(event.x) || !std::isfinite(event.y)) return;
    const Vec2 p{finite_or(event.x, 0.0f), finite_or(event.y, 0.0f)};
    if (event.type == EventType::PointerMove && (!io.pointerKnown || p.x != io.pointer.x || p.y != io.pointer.y))
        io.stirred = ++io.moves;
    io.pointerKnown = true;
    io.pointer = p;

    const NodeIndex modal = top_modal();
    const NodeIndex hit = top_at(p);
    const bool blocked = hit != kNoNode && !allowed(hit, modal);
    NodeIndex target = blocked || hit == kNoNode ? kNoNode : target_of(hit);
    // The middle button, or the main one with Space held, pans what can be panned, whatever inside it is under it.
    bool pans = false;
    if (event.type == EventType::PointerDown && !io.captured && !blocked && hit != kNoNode &&
        (event.button == PointerButton::Middle || (event.button == PointerButton::Primary && io.spaceHeld))) {
        const NodeIndex area = pan_area(hit);
        if (area != kNoNode) {
            target = area;
            pans = true;
        }
    }
    const std::string id = target == kNoNode ? std::string() : std::string(nodes_[target].id);
    const bool foreign = target != kNoNode && nodes_[target].input.foreign && nodes_[target].enabled;
    // The window itself is nothing: a press on it is left to whoever is below.
    const bool ours = blocked || target != kNoNode || (hit != kNoNode && hit != 0);

    {
        std::string now = io.captured && io.captureForeign ? io.capture : (foreign ? id : std::string());
        if (now != io.foreignHover) {
            out.left = io.foreignHover;
            io.foreignHover = std::move(now);
        }
    }
    if (io.captured) {
        move_hot(id == io.capture && !io.panning ? id : std::string());
    } else {
        move_hot(id);
    }
    const float scale = scale_;
    // Logical units of a node are of its own size (NodeDesc::placed).
    const auto logical_of = [this](std::string_view key) {
        const auto found = retained_.find(key);
        return 1.0f / (found == retained_.end() ? scale_ : scale_ * found->second.lastZoom);
    };

    if (event.type == EventType::PointerDown) {
        io.blinkFrom = io.now;
        if (io.captured) {  // a second button while one is held
            out.used = io.pressUsed;
            if (io.captureForeign) {
                out.host = true;
                out.owner = io.capture;
            }
            return;
        }
        io.captured = true;
        io.capture.clear();
        io.button = event.button;
        io.pressModifiers = event.modifiers;
        io.pressAt = io.lastAt = p;
        io.dragging = io.panning = io.captureForeign = io.doublePress = false;
        io.touch = event.touch;
        io.panArea.clear();
        io.captureContext =
            event.button == PointerButton::Secondary ||
            (io.settings.mac && event.button == PointerButton::Primary && (event.modifiers & mods::kCtrl) != 0);
        const bool secondary =
            io.captureContext && target != kNoNode && nodes_[target].enabled && nodes_[target].input.secondary;
        if (secondary) io.captureContext = false;
        io.secondary = secondary;
        io.panDrag = pans && !io.captureContext;
        if (io.panDrag && io.spaceHeld) io.spaceFor.clear();  // used to pan: its release says nothing
        bool swallowed = false;
        outside_press(hit, swallowed);
        if (swallowed || blocked) {
            out.used = io.pressUsed = true;
            return;
        }
        out.used = io.pressUsed = ours;
        if (event.button == PointerButton::Primary && !io.captureContext && press_bar(hit, p)) {
            out.used = io.pressUsed = true;
            move_hot({});
            return;
        }
        if (io.touch) {
            for (NodeIndex i = hit; i != kNoNode; i = nodes_[i].parent) {
                if (nodes_[i].layout.scroll != ScrollAxis::None &&
                    (nodes_[i].contentSize.x > nodes_[i].rect.w || nodes_[i].contentSize.y > nodes_[i].rect.h)) {
                    io.panArea = nodes_[i].id;
                    break;
                }
                if (nodes_[i].overlay) break;
            }
        }
        io.capture = id;
        io.pressedLast = hit != kNoNode ? std::string(nodes_[hit].id) : std::string();
        io.pressedContent = hit != kNoNode && nodes_[hit].layer == 0 ? io.pressedLast : std::string();
        ++io.presses;
        if (foreign) {
            io.captureForeign = true;
            pressed_ = id;
            move_focus(id, false);
            out.host = true;
            out.owner = id;
            out.used = io.pressUsed = true;
            io.foreignHover = id;
            return;
        }
        // The keyboard follows the press; on something disabled it stays.
        if (target == kNoNode || nodes_[target].enabled) {
            NodeIndex f = hit;
            while (f != kNoNode && !can_focus(f, modal)) f = nodes_[f].overlay ? kNoNode : nodes_[f].parent;
            if (!io.settings.pressTakesKeyboard && hit != kNoNode && nodes_[hit].layer == 0 &&
                (f == kNoNode || !nodes_[f].input.text)) {
                const Node* held = focus_.empty() ? nullptr : find(focus_);
                if (const NodeIndex keys = panel_keys(hit, modal); keys != kNoNode) {
                    if (nodes_[keys].id == focus_) confirm_composition();
                    move_focus(std::string(nodes_[keys].id), false);
                } else if (held && (held->input.focus || held->input.text) && !held->input.foreign)
                    move_focus({}, false);
            } else if (f != kNoNode) {
                if (nodes_[f].id == focus_) confirm_composition();  // a click inside the field ends it too
                move_focus(std::string(nodes_[f].id), false);
            } else if (hit != kNoNode)
                move_focus({}, false);
        }
        if (target == kNoNode || !nodes_[target].enabled) return;
        pressed_ = id;
        io.again = true;
        const Node& n = nodes_[target];
        if (io.touch && event.button == PointerButton::Primary && !io.captureContext && !io.panDrag) {
            io.holdAt = io.now + io.settings.longPressSeconds;
            io.wakeAt = std::min(io.wakeAt, io.holdAt);
        }
        if (io.captureContext) {
            for (NodeIndex c = target; c != kNoNode; c = nodes_[c].overlay ? kNoNode : nodes_[c].parent) {
                if (!nodes_[c].input.context) continue;
                Response& asked = io.pending[std::string(nodes_[c].id)];
                asked.context = true;
                asked.modifiers = event.modifiers;
                note(nodes_[c], "context");
                break;
            }
        } else if (event.button == PointerButton::Primary && !io.panDrag && io.lastClick == id &&
                   io.now - io.lastClickTime <= io.settings.doubleClickSeconds &&
                   distance(p, io.lastClickAt) <= io.settings.clickSlop * scale) {
            io.pending[id].doubleClicked = true;
            io.pending[id].modifiers = event.modifiers;
            io.doublePress = true;
            // A handler of a button from data gets its two presses and nothing more: a third event would run it again.
            if (n.role != Role::Button && n.role != Role::Toggle) note(n, "doubleClick");
        }
        if ((event.button == PointerButton::Primary || io.secondary) && !io.captureContext && !io.panDrag &&
            n.input.presses) {
            const bool again = io.pressNode == id && io.now - io.pressTime <= io.settings.doubleClickSeconds &&
                               distance(p, io.pressPoint) <= io.settings.clickSlop * scale;
            io.pressCount = again ? io.pressCount % 3 + 1 : 1;
            io.pressNode = id;
            io.pressTime = io.now;
            io.pressPoint = p;
            const Rect r = last_rect(id);
            FieldInput press;
            press.kind = FieldInput::Kind::Press;
            press.modifiers = event.modifiers;
            press.presses = io.pressCount;
            press.secondary = io.secondary;
            press.at = (p - Vec2{r.x, r.y}) * logical_of(id);
            std::vector<FieldInput>& into = io.pending[id].input;
            if (into.size() < kMaxFieldInputs) into.push_back(std::move(press));
        }
        return;
    }

    if (event.type == EventType::PointerMove) {
        if (!io.captured) {
            out.used = ours;
            if (foreign) {
                out.host = true;
                out.owner = id;
            }
            if (target != kNoNode && nodes_[target].input.motion) io.again = true;
            return;
        }
        out.used = io.pressUsed;
        if (!io.barArea.empty()) {
            drag_bar(p);
            return;
        }
        if (io.captureForeign) {
            out.host = true;
            out.owner = io.capture;
            io.lastAt = p;
            return;
        }
        const Node* n = io.capture.empty() ? nullptr : find(io.capture);
        if (distance(p, io.pressAt) > io.settings.dragThreshold * scale)
            io.holdAt = std::numeric_limits<double>::infinity();
        if (!io.dragging && !io.panning && distance(p, io.pressAt) > io.settings.dragThreshold * scale) {
            if (n && n->enabled && n->input.dragUp && !n->input.drag && io.button == PointerButton::Primary &&
                !io.captureContext) {
                // The drag is the list's, not the row's: the press on the row presses nothing any more.
                for (NodeIndex i = n->parent; i != kNoNode; i = nodes_[i].overlay ? kNoNode : nodes_[i].parent) {
                    if (!nodes_[i].input.drag) continue;
                    n = &nodes_[i];
                    io.capture = n->id;
                    pressed_ = io.capture;
                    break;
                }
            }
            if (n && n->enabled && !io.captureContext &&
                (io.panDrag ? n->input.pan : n->input.drag && (io.button == PointerButton::Primary || io.secondary))) {
                io.dragging = true;
                io.pending[io.capture].dragStarted = true;
                io.pending[io.capture].panDrag = io.panDrag;
                io.pending[io.capture].secondaryDrag = io.secondary;
                io.pending[io.capture].modifiers = io.pressModifiers;
                io.lastAt = io.pressAt;
            } else if (io.touch && !io.panArea.empty()) {
                io.panning = true;  // the finger moves the view: it presses nothing any more
                io.lastAt = io.pressAt;
                pressed_.clear();
                move_hot({});
                io.again = true;
            }
        }
        if (io.dragging) {
            Response& r = io.pending[io.capture];
            r.dragDelta = r.dragDelta + (p - io.lastAt) * logical_of(io.capture);
            r.dragTotal = (p - io.pressAt) * logical_of(io.capture);
            r.held = io.dragHeld = event.modifiers;
            r.panDrag = io.panDrag;
            io.again = true;
        }
        if (io.panning) {
            if (const Node* area = find(io.panArea)) {
                Vec2 by = (io.lastAt - p) * logical_of(io.panArea);
                scroll_by(NodeIndex(area - nodes_.data()), by);
            }
        }
        if (n && n->input.motion) io.again = true;
        // Before the threshold the last point stays at the press.
        if (io.dragging || io.panning) io.lastAt = p;
        return;
    }

    // PointerUp
    if (!io.captured || event.button != io.button) {
        out.used = io.captured ? io.pressUsed : ours;
        if (foreign && !io.captured) {
            out.host = true;
            out.owner = id;
        }
        return;
    }
    out.used = io.pressUsed;
    finger_held();  // held long enough, though no frame said so before it was lifted
    if (io.captureForeign) {
        out.host = true;
        out.owner = io.capture;
        release(false);
    } else {
        const Node* n = io.capture.empty() ? nullptr : find(io.capture);
        // A release that waited for a build was over the node of the press or not when it came: the build may have moved it.
        const bool over =
            io.heldOver ? *io.heldOver && n && allowed(NodeIndex(n - nodes_.data()), modal) : id == io.capture;
        if (io.dragging) {
            Response& r = io.pending[io.capture];
            r.dragDelta = r.dragDelta + (p - io.lastAt) * logical_of(io.capture);
            r.dragTotal = (p - io.pressAt) * logical_of(io.capture);
            r.held = event.modifiers;
        } else if (!io.panning && !io.panDrag && n && n->enabled && !io.captureContext && over) {
            if (io.button == PointerButton::Primary && n->input.click) {
                ++io.pending[io.capture].clicks;
                io.pending[io.capture].modifiers = io.pressModifiers;
                note(*n, "press");
            } else if (io.button == PointerButton::Middle && n->input.click) {
                io.pending[io.capture].middle = true;
                note(*n, "middle");
            }
            if (io.button == PointerButton::Primary) {
                io.lastClick = io.doublePress ? std::string() : io.capture;
                io.lastClickTime = io.now;
                io.lastClickAt = p;
            }
        }
        release(false);
    }
    if (io.touch) {  // a finger leaves no pointer behind
        io.pointerKnown = false;
        move_hot({});
    } else {
        move_hot(id);
    }
}

// A press in the strip of a scroll area's bar takes hold of the thumb; beside the thumb it first brings it there.
bool Ui::press_bar(NodeIndex hit, Vec2 p) {
    InputState& io = *io_;
    for (NodeIndex i = hit; i != kNoNode; i = nodes_[i].overlay ? kNoNode : nodes_[i].parent) {
        for (const bool vertical : {true, false}) {
            const float scale = scale_ * nodes_[i].zoom;
            const Rect track = scroll_track(nodes_[i], theme_, scale, vertical);
            if (p.x < track.x || p.y < track.y || p.x >= track.x + track.w || p.y >= track.y + track.h) continue;
            const Rect thumb = scroll_thumb(nodes_[i], theme_, scale, vertical);
            const float at = vertical ? p.y : p.x;
            const float start = vertical ? thumb.y : thumb.x;
            const float length = vertical ? thumb.h : thumb.w;
            const bool onThumb = at >= start && at < start + length;
            io.barArea = nodes_[i].id;
            io.barVertical = vertical;
            io.barGrab = onThumb ? at - start : length * 0.5f;
            if (!onThumb) drag_bar(p);
            io.again = true;
            return true;
        }
    }
    return false;
}

void Ui::drag_bar(Vec2 p) {
    InputState& io = *io_;
    const Node* n = find(io.barArea);
    if (!n) return;
    const NodeIndex area = NodeIndex(n - nodes_.data());
    const bool vertical = io.barVertical;
    const float scale = scale_ * n->zoom;
    const Rect thumb = scroll_thumb(*n, theme_, scale, vertical);
    const float length = vertical ? n->rect.h : n->rect.w;
    const float content = vertical ? n->contentSize.y : n->contentSize.x;
    const float room = length - (vertical ? thumb.h : thumb.w);
    if (room <= 0.0f || content <= length) return;
    const float start = (vertical ? p.y - n->rect.y : p.x - n->rect.x) - io.barGrab;
    const float to = std::clamp(start / room, 0.0f, 1.0f) * (content - length) / scale;
    Entry& entry = *entries_[area];
    float& offset = vertical ? entry.scroll.y : entry.scroll.x;
    if (offset == to) return;
    offset = to;
    io.again = true;
}

bool Ui::scroll_by(NodeIndex area, Vec2& logical) {
    const Node& n = nodes_[area];
    Entry& entry = *entries_[area];
    bool moved = false;
    const auto axis = [&](float& offset, float& by, float content, float size) {
        const float most = std::max(0.0f, content - size) / (scale_ * n.zoom);
        const float at = std::clamp(offset, 0.0f, most);
        if (!((by > 0.0f && at < most) || (by < 0.0f && at > 0.0f))) return;
        offset = std::clamp(at + by, 0.0f, most);
        by = 0.0f;
        moved = true;
    };
    axis(entry.scroll.x, logical.x, n.contentSize.x, n.rect.w);
    axis(entry.scroll.y, logical.y, n.contentSize.y, n.rect.h);
    if (moved) io_->again = true;
    return moved;
}

void Ui::wheel_event(const InputEvent& event, InputResult& out) {
    InputState& io = *io_;
    if (!std::isfinite(event.x) || !std::isfinite(event.y)) return;
    const Vec2 p{finite_or(event.x, 0.0f), finite_or(event.y, 0.0f)};
    io.pointerKnown = true;
    io.pointer = p;
    const NodeIndex hit = top_at(p);
    if (hit == kNoNode) return;
    if (!allowed(hit, top_modal())) {
        out.used = true;
        return;
    }
    const NodeIndex target = target_of(hit);
    if (target != kNoNode && nodes_[target].input.foreign && nodes_[target].enabled) {
        out.used = out.host = true;
        out.owner = nodes_[target].id;
        return;
    }
    if (event.type == EventType::Pinch) {
        const float factor = std::clamp(1.0f + finite_or(event.dy, 0.0f), 0.5f, 2.0f);
        for (NodeIndex i = hit; i != kNoNode; i = nodes_[i].parent) {
            if (!nodes_[i].input.wheel || !nodes_[i].enabled) continue;
            Response& r = io.pending[std::string(nodes_[i].id)];
            r.pinch = std::clamp(r.pinch * factor, 1.0e-3f, 1.0e3f);
            io.again = true;
            out.used = true;
            return;
        }
        out.used = hit != 0;
        return;
    }
    Vec2 by{finite_or(event.dx, 0.0f), finite_or(event.dy, 0.0f)};
    if ((event.modifiers & mods::kShift) && by.x == 0.0f) by = {by.y, 0.0f};  // the wheel goes sideways
    const float step = event.precise ? 1.0f : io.settings.wheelStep;
    Vec2 rest = by * step;
    out.used = hit != 0;
    for (NodeIndex i = hit; i != kNoNode; i = nodes_[i].parent) {
        const Node& n = nodes_[i];
        if (n.input.wheel && n.enabled) {
            const ScrollAxis axes = n.input.wheelAxes;
            // Of what is left: a scroll area further in may have used one of the two ways.
            const bool zoom = n.input.wheelZooms && (event.modifiers & (mods::kCtrl | mods::kSuper)) != 0;
            const bool ended =
                !zoom && ((rest.y < 0.0f && n.input.wheelAtStart) || (rest.y > 0.0f && n.input.wheelAtEnd));
            const Vec2 taken{
                (axes == ScrollAxis::X || axes == ScrollAxis::Both) && rest.x != 0.0f ? rest.x / step : 0.0f,
                (axes == ScrollAxis::Y || axes == ScrollAxis::Both) && rest.y != 0.0f && !ended ? rest.y / step : 0.0f};
            if (taken.x != 0.0f || taken.y != 0.0f) {
                Response& r = io.pending[std::string(n.id)];
                r.wheel = r.wheel + taken;
                r.preciseWheel = event.precise;
                r.wheelModifiers = event.modifiers;
                io.again = true;
                out.used = true;
                if (taken.x != 0.0f) rest.x = 0.0f;
                if (taken.y != 0.0f) rest.y = 0.0f;
            }
        }
        if (n.layout.scroll != ScrollAxis::None && !n.layout.ownScroll && scroll_by(i, rest)) out.used = true;
        if (n.overlay || (rest.x == 0.0f && rest.y == 0.0f)) break;
    }
}

bool Ui::scroll_into_view(std::string_view id, NodeIndex* clippedBy) {
    const Node* found = find(id);
    if (building_ || !found || !found->shown) return false;
    const NodeIndex self = NodeIndex(found - nodes_.data());
    Rect r = found->rect;
    Rect seen = r;  // what the containers leave of it, where they will be
    NodeIndex clips = r.w > 0.0f && r.h > 0.0f ? kNoNode : self;
    const auto cut = [&](NodeIndex by) {
        const Rect& a = nodes_[by].rect;
        const float x = std::max(seen.x, a.x), y = std::max(seen.y, a.y);
        const float w = std::min(seen.x + seen.w, a.x + a.w) - x, h = std::min(seen.y + seen.h, a.y + a.h) - y;
        seen = {x, y, std::max(0.0f, w), std::max(0.0f, h)};
        if (clips == kNoNode && (seen.w <= 0.0f || seen.h <= 0.0f)) clips = by;
    };
    NodeIndex i = self;
    for (; i != 0 && !nodes_[i].overlay; i = nodes_[i].parent) {
        const NodeIndex p = nodes_[i].parent;
        const Node& area = nodes_[p];
        if (area.layout.scroll == ScrollAxis::None) {
            cut(p);
            continue;
        }
        Entry& entry = *entries_[p];
        const auto axis = [&](float& offset, float& start, float& seenStart, float length, float areaStart,
                              float areaLength, float content) {
            float by = 0.0f;
            if (start < areaStart)
                by = start - areaStart;
            else if (start + length > areaStart + areaLength)
                by = std::min(start + length - (areaStart + areaLength), start - areaStart);
            const float scale = scale_ * area.zoom;
            const float most = std::max(0.0f, content - areaLength) / scale;
            const float at = std::clamp(offset, 0.0f, most);
            const float to = std::clamp(at + by / scale, 0.0f, most);
            if (to == at) return;
            offset = to;
            start -= (to - at) * scale;
            seenStart -= (to - at) * scale;
            io_->again = true;
        };
        axis(entry.scroll.x, r.x, seen.x, r.w, area.rect.x, area.rect.w, area.contentSize.x);
        axis(entry.scroll.y, r.y, seen.y, r.h, area.rect.y, area.rect.h, area.contentSize.y);
        cut(p);
    }
    if (i != 0) cut(0);  // an overlay is cut by the window only
    if (clippedBy) *clippedBy = clips;
    return true;
}

// ---- The keyboard -----------------------------------------------------------------------------------------------------

void Ui::deliver(const InputEvent& event, FieldInput::Kind kind, const std::string* to) {
    InputState& io = *io_;
    Response& r = io.pending[to ? *to : focus_];
    if (r.input.size() < kMaxFieldInputs) {
        FieldInput in;
        in.kind = kind;
        if (kind == FieldInput::Kind::Key) {
            in.key = event.key;
            in.modifiers = event.modifiers;
            in.repeat = event.repeat;
        } else {
            in.text = clipped(event.text, kMaxTextBytes);
        }
        r.input.push_back(std::move(in));
    }
    io.blinkFrom = io.now;
    io.again = true;
}

bool Ui::cycle_focus(bool back) {
    const NodeIndex modal = top_modal();
    NodeIndex from = focused_node();
    const NodeIndex fromGroup = from == kNoNode ? kNoNode : group_of(from);
    // Nothing has the keyboard (the press was on something that does not take it): it goes on from what was pressed last.
    if (from == kNoNode && !io_->pressedLast.empty())
        if (const Node* last = find(io_->pressedLast); last && last->shown) from = NodeIndex(last - nodes_.data());
    // The stops in the order of the tree. A group is one of them: where the keyboard was in it last.
    std::vector<NodeIndex> stops;
    std::vector<NodeIndex> groups;
    std::size_t at = static_cast<std::size_t>(-1);
    for (std::size_t k = 0; k < count_; ++k) {
        NodeIndex i = NodeIndex(k);
        if (!can_focus(i, modal)) continue;
        const NodeIndex group = group_of(i);
        if (group != kNoNode) {
            if (std::find(groups.begin(), groups.end(), group) != groups.end()) continue;
            groups.push_back(group);
            const std::string last =
                nodes_[group].input.groupAtSelected ? std::string() : state<GroupMemory>(nodes_[group].id).last;
            const Node* remembered = last.empty() ? nullptr : find(last);
            NodeIndex pick = kNoNode;
            if (remembered) {
                const NodeIndex r = NodeIndex(remembered - nodes_.data());
                if (group_of(r) == group && can_focus(r, modal)) pick = r;
            }
            for (NodeIndex m = i; pick == kNoNode && m < nodes_[group].metrics.end; ++m)
                if (nodes_[m].selected && group_of(m) == group && can_focus(m, modal)) pick = m;
            if (pick != kNoNode) i = pick;
        }
        if (from != kNoNode && (i == from || (group != kNoNode && group == fromGroup))) at = stops.size();
        stops.push_back(i);
    }
    if (stops.empty()) return false;
    std::size_t next;
    if (at != static_cast<std::size_t>(-1)) {
        next = back ? (at + stops.size() - 1) % stops.size() : (at + 1) % stops.size();
    } else {
        next = back ? stops.size() - 1 : 0;
        if (from != kNoNode) {  // on a node that is no stop: go on from where it is
            for (std::size_t s = 0; s < stops.size(); ++s) {
                if (!back && stops[s] > from) {
                    next = s;
                    break;
                }
                if (back && stops[s] < from) next = s;
            }
        }
    }
    const std::string id(nodes_[stops[next]].id);
    move_focus(id, true);
    scroll_into_view(id);
    return true;
}

bool Ui::group_key(NodeIndex focused, UiKey key) {
    const NodeIndex group = group_of(focused);
    if (group == kNoNode) return false;
    const FocusGroup axis = nodes_[group].input.group;
    const bool across = axis == FocusGroup::Horizontal || axis == FocusGroup::Both;
    const bool down = axis == FocusGroup::Vertical || axis == FocusGroup::Both;
    int step = 0;
    if ((across && key == UiKey::Left) || (down && key == UiKey::Up))
        step = -1;
    else if ((across && key == UiKey::Right) || (down && key == UiKey::Down))
        step = 1;
    else if (key != UiKey::Home && key != UiKey::End)
        return false;
    const NodeIndex modal = top_modal();
    std::vector<NodeIndex> members;
    std::size_t at = static_cast<std::size_t>(-1);
    for (NodeIndex i = group; i < nodes_[group].metrics.end; ++i) {
        if (group_of(i) != group || !can_focus(i, modal)) continue;
        if (i == focused) at = members.size();
        members.push_back(i);
    }
    if (at == static_cast<std::size_t>(-1)) return false;
    std::size_t next = key == UiKey::Home ? 0 : members.size() - 1;
    if (step != 0) next = (at + members.size() + static_cast<std::size_t>(step)) % members.size();
    const std::string id(nodes_[members[next]].id);
    move_focus(id, true);
    scroll_into_view(id);
    return true;
}

bool Ui::run_shortcut(const InputEvent& event, NodeIndex focused) {
    const NodeIndex modal = top_modal();
    NodeIndex best = kNoNode;
    int bestScope = -1;
    for (std::size_t k = 0; k < count_; ++k) {
        const NodeIndex i = NodeIndex(k);
        const Node& n = nodes_[i];
        if (!n.input.shortcut.matches(event.key, event.modifiers, io_->settings.mac)) continue;
        if (!n.shown || !n.enabled || n.order == kNotPainted || !allowed(i, modal)) continue;
        NodeIndex scope = n.parent;
        while (scope != kNoNode && !nodes_[scope].input.shortcutScope) scope = nodes_[scope].parent;
        if (scope != kNoNode && (focused == kNoNode || focused < scope || focused >= nodes_[scope].metrics.end))
            continue;
        const int depth = scope == kNoNode ? 0 : nodes_[scope].depth + 1;
        // The closest scope wins, then what is drawn above.
        if (best == kNoNode || depth > bestScope || (depth == bestScope && n.order > nodes_[best].order)) {
            best = i;
            bestScope = depth;
        }
    }
    if (best == kNoNode) return false;
    // Enter held down does not answer one dialog after another, as it does not press a button again and again.
    if (event.repeat && event.key == UiKey::Enter && event.modifiers == 0) return true;
    ++io_->pending[std::string(nodes_[best].id)].clicks;
    note(nodes_[best], "press");
    io_->again = true;
    return true;
}

bool Ui::dismiss_top(NodeIndex above) {
    const NodeIndex modal = top_modal();
    NodeIndex top = kNoNode;
    for (std::size_t k = 0; k < count_; ++k) {
        const NodeIndex i = NodeIndex(k);
        const Node& n = nodes_[i];
        if (n.input.dismiss == Dismiss::None || !n.shown || n.order == kNotPainted || !allowed(i, modal)) continue;
        if (above != kNoNode && (n.layer == 0 || n.order <= nodes_[above].order)) continue;
        if (top == kNoNode || n.order > nodes_[top].order) top = i;
    }
    if (top == kNoNode) return false;
    Response& closed = io_->pending[std::string(nodes_[top].id)];
    closed.dismissed = closed.escaped = true;
    note(nodes_[top], "dismiss");
    io_->again = true;
    return true;
}

NodeIndex Ui::confirm_claimant(NodeIndex focused) const {
    const NodeIndex modal = top_modal();
    const Node* under = hot_.empty() ? nullptr : find(hot_);
    const NodeIndex hot = under ? NodeIndex(under - nodes_.data()) : kNoNode;
    // Where the person is working: the keyboard's node, or what was pressed last when the press took no keyboard.
    if (focused == kNoNode && !io_->pressedLast.empty())
        if (const Node* last = find(io_->pressedLast)) focused = NodeIndex(last - nodes_.data());
    for (std::size_t k = 0; k < count_; ++k) {
        const NodeIndex i = NodeIndex(k);
        const Node& c = nodes_[i];
        if (!c.input.confirms || !c.enabled || !c.shown || c.order == kNotPainted || !allowed(i, modal)) continue;
        if (hot != kNoNode && hot >= i && hot < c.metrics.end) return i;
        NodeIndex scope = i;
        while (scope != kNoNode && !nodes_[scope].input.shortcutScope) scope = nodes_[scope].parent;
        if (scope == kNoNode || focused == kNoNode || focused < scope || focused >= nodes_[scope].metrics.end) continue;
        bool popup = false;  // the keyboard is in a list or a menu of the panel: its keys are its own
        for (NodeIndex at = focused; at != scope && at != kNoNode; at = nodes_[at].parent)
            popup = popup || nodes_[at].input.dismiss != Dismiss::None;
        if (!popup) return i;
    }
    return kNoNode;
}

void Ui::key_event(const InputEvent& event, InputResult& out) {
    InputState& io = *io_;
    const NodeIndex f = focused_node();
    const Node* n = f == kNoNode ? nullptr : &nodes_[f];
    const bool foreign = n && n->input.foreign && n->enabled;
    if (event.type == EventType::KeyUp && event.key == UiKey::Space && io.spaceHeld) {
        io.spaceHeld = false;
        const std::string to = std::exchange(io.spaceFor, {});
        // Released without having panned: the node it was held for hears of the press.
        if (const Node* area = to.empty() ? nullptr : find(to)) {
            std::vector<FieldInput>& into = io.pending[std::string(area->id)].input;
            if (area->enabled && into.size() < kMaxFieldInputs) {
                FieldInput tap;
                tap.key = UiKey::Space;
                into.push_back(std::move(tap));
                io.again = true;
            }
            out.used = true;
            return;
        }
    }
    if (event.type == EventType::KeyUp) {
        if (n && n->input.foreign) {  // off since the press, or not: the owner hears the release of what it got
            if (event.key == UiKey::Escape && std::exchange(io.escapeTaken, false)) {
                out.used = true;
                return;
            }
            out.used = out.host = true;
            out.owner = focus_;
        }
        return;
    }
    const UiKey key = event.key;
    const std::uint8_t held = event.modifiers;
    if (key == UiKey::Escape && !event.repeat) io.escapeTaken = false;  // a new press, whatever became of the last one
    const bool mac = io.settings.mac;
    const bool plain = (held & (mods::kCtrl | mods::kAlt | mods::kSuper)) == 0;
    const bool typing = n && n->input.text && n->enabled;
    // The input method has the keys, but for Tab, which leaves the field and confirms what was composed.
    const bool leaves = key == UiKey::Tab && plain && n && !n->input.tabs;
    if (typing && !io.composition.text.empty() && !leaves) {
        out.used = true;
        return;
    }
    if (foreign) {
        // A popup or a menu over the owner closes first, and that Escape is not the owner's.
        // Only its press does: the repeats and the release go to whoever had that.
        if (key == UiKey::Escape) {
            if (!event.repeat && held == 0) io.escapeTaken = dismiss_top(f);
            if (io.escapeTaken) {
                out.used = true;
                return;
            }
        }
        // The shortcuts of the interface stay: those with the platform's modifier, unless the owner is typing.
        if ((held & (mac ? mods::kSuper : mods::kCtrl)) && (!n->input.text || passes_text(key, held, mac)) &&
            run_shortcut(event, f)) {
            out.used = true;
            return;
        }
        out.used = out.host = true;
        out.owner = focus_;
        return;
    }
    // Space over a canvas (or with the keyboard on one) is held to pan with the main button: nothing else is pressed.
    // With the keyboard on another control, the key is that control's, wherever the mouse rests.
    if (key == UiKey::Space && held == 0 && !typing && !(io.focusVisible && n && !n->input.pan)) {
        if (!event.repeat) {
            io.spaceHeld = true;
            io.spaceFor.clear();
            NodeIndex area = n && n->input.pan ? f : kNoNode;
            if (const Node* under = hot_.empty() ? nullptr : find(hot_)) {
                const NodeIndex at = pan_area(NodeIndex(under - nodes_.data()));
                if (at != kNoNode) area = at;
            }
            if (area != kNoNode) io.spaceFor = nodes_[area].id;
        }
        if (!io.spaceFor.empty()) {
            out.used = true;
            return;
        }
    }
    if (key == UiKey::Tab && plain) {
        if (n && n->input.tabs && n->enabled && !(n->input.tabsOnly && (held & mods::kShift))) {
            deliver(event, FieldInput::Kind::Key);
            out.used = true;
            return;
        }
        confirm_composition();  // also where the field is the only stop and keeps the focus
        out.used = cycle_focus((held & mods::kShift) != 0);
        return;
    }
    if (key == UiKey::Escape && held == 0) {
        if (io.captured && (io.dragging || io.panning)) {
            release(true);
            io.captured = true;  // the button is still down: its release is used up
            out.used = true;
        } else if (n && n->enabled && (n->input.escape || editing(focus_))) {
            deliver(event, FieldInput::Kind::Key);
            out.used = true;
        } else if (!event.repeat && dismiss_top()) {  // held down, it closes one thing
            io.escapeTaken = true;
            out.used = true;
        } else if (io.escapeTaken) {
            out.used = true;  // a repeat of the press that closed it is not the host's either
        } else if (const NodeIndex to = typing || event.repeat ? kNoNode : confirm_claimant(f); to != kNoNode) {
            const std::string id(nodes_[to].id);
            deliver(event, FieldInput::Kind::Key, &id);
            out.used = true;
        } else if (n && n->enabled) {
            deliver(event, FieldInput::Kind::Key);
            out.used = n->input.text;
        }
        return;
    }
    // Enter confirms from the panel too, but not from a control the keyboard was walked to: that one is pressed.
    if (key == UiKey::Enter && (held & (mods::kCtrl | mods::kSuper)) == 0 && !typing && !event.repeat &&
        !(n && n->input.click && io.focusVisible)) {
        if (const NodeIndex to = confirm_claimant(f); to != kNoNode) {
            const std::string id(nodes_[to].id);
            deliver(event, FieldInput::Kind::Key, &id);
            out.used = true;
            return;
        }
    }
    if (n) {
        if (n->input.context && n->enabled &&
            ((key == UiKey::Menu && held == 0) || (key == UiKey::F10 && held == mods::kShift))) {
            io.pending[focus_].context = true;
            note(*n, "context");
            io.focusVisible = true;
            io.again = true;
            out.used = true;
            return;
        }
        if (n->input.click && n->enabled && !n->input.text && held == 0 &&
            (key == UiKey::Enter || key == UiKey::Space)) {
            if (!event.repeat) {  // held down it does not press again and again
                ++io.pending[focus_].clicks;
                note(*n, "press");
                io.focusVisible = true;
                io.again = true;
            }
            out.used = true;
            return;
        }
        if (n->input.arrows && n->enabled && plain && navigation_key(key)) {
            deliver(event, FieldInput::Kind::Key);
            out.used = true;
            return;
        }
        // A text field keeps the keys that move its caret.
        const bool caretKey = key == UiKey::Left || key == UiKey::Right || key == UiKey::Home || key == UiKey::End;
        if (held == 0 && !(typing && caretKey) && group_key(f, key)) {
            out.used = true;
            return;
        }
        // With nothing of its own to undo the chord is the host's; not while the field has keys it has yet to apply.
        if (typing && passes_history(n->input, key, held, mac)) {
            const auto waiting = io.pending.find(focus_);
            if (waiting == io.pending.end() || waiting->second.input.empty()) {
                out.used = run_shortcut(event, f);
                return;
            }
        }
        if (typing && !passes_text(key, held, mac)) {
            deliver(event, FieldInput::Kind::Key);
            out.used = true;
            return;
        }
    }
    if (run_shortcut(event, f)) {
        out.used = true;
        return;
    }
    if (n && n->enabled) deliver(event, FieldInput::Kind::Key);
}

void Ui::text_event(const InputEvent& event, InputResult& out) {
    InputState& io = *io_;
    const NodeIndex f = focused_node();
    const Node* n = f == kNoNode ? nullptr : &nodes_[f];
    if (n && n->input.foreign && n->enabled) {
        out.used = out.host = true;
        out.owner = focus_;
        return;
    }
    const bool typing = n && n->input.text && n->enabled;
    if (event.type == EventType::Composition) {
        if (!typing) {
            end_composition();
            return;
        }
        Composition c;
        c.text = clipped(event.text, kMaxCompositionBytes);
        const int length = code_points(c.text);
        c.caret = std::clamp(event.caret, 0, length);
        c.selection = std::clamp(event.selection, 0, length - c.caret);
        io.composition = std::move(c);
        io.blinkFrom = io.now;
        io.again = true;
        out.used = true;
        return;
    }
    if (event.type == EventType::CompositionCommit) {
        io.composition = {};
        io.again = true;
        if (!typing) return;
        deliver(event, FieldInput::Kind::Commit);
        out.used = true;
        return;
    }
    if (event.text.empty() || !n || !n->enabled) return;
    deliver(event, FieldInput::Kind::Text);  // to a list too: typing finds a row
    out.used = typing;
}

void Ui::set_event(const InputEvent& event, InputResult& out) {
    NodeIndex target = target_at(event.x, event.y);
    if (target == kNoNode) return;
    if (nodes_[target].input.foreign && nodes_[target].enabled) {
        out.used = out.host = true;
        out.owner = nodes_[target].id;
        return;
    }
    // A part of a widget (an option of a group) passes the value to the widget it is in.
    while (target != kNoNode && !nodes_[target].input.set)
        target = nodes_[target].overlay ? kNoNode : nodes_[target].parent;
    if (target == kNoNode || !nodes_[target].enabled) return;
    const Node& n = nodes_[target];
    const Json value = clean_value(event.value);
    io_->pending[std::string(n.id)].setValue = value;
    note(n, "set", value);
    io_->again = true;
    out.used = true;
}

// ---- What the code reads ------------------------------------------------------------------------------------------------

void Ui::set_input_settings(const InputSettings& settings) {
    io_->settings = settings;
    io_->again = true;
}

const InputSettings& Ui::input_settings() const { return io_->settings; }

Response Ui::response(std::string_view id) const {
    const InputState& io = *io_;
    Response out;
    if (id.empty()) return out;
    const std::string key(id);
    // While building, what was collected before this build; between builds, what has been collected for the next one.
    const auto& from = building_ ? io.current : io.pending;
    if (const auto it = from.find(key); it != from.end()) out = it->second;
    const std::uint8_t shown = preview_of(id);
    out.hovered = key == hot_ || (shown & preview::kHot) != 0;
    out.pressed = key == pressed_ || (shown & preview::kPressed) != 0;
    out.focused = key == focus_ || (shown & preview::kFocused) != 0;
    out.hoveredFor = out.hovered ? io.now - io.hotSince : 0.0;
    out.dragging = io.captured && io.dragging && io.capture == key;
    const auto entry = retained_.find(id);
    const float scale = entry == retained_.end() ? scale_ : scale_ * entry->second.lastZoom;
    if (out.dragging) out.dragTotal = (io.pointer - io.pressAt) * (1.0f / scale);
    if (out.dragging) out.panDrag = io.panDrag;
    if (out.dragging) out.held = io.dragHeld;  // as the pointer's last movement had them, though it rests
    if (io.pointerKnown) {
        const Rect r = last_rect(id);
        out.pointer = (io.pointer - Vec2{r.x, r.y}) * (1.0f / scale);
    }
    return out;
}

Response Ui::response(NodeIndex node) const { return node < count_ ? response(nodes_[node].id) : Response{}; }

std::string Ui::keyboard_owner() const {
    const auto it = retained_.find(focus_);
    if (it == retained_.end() || !it->second.foreign || focus_blocked()) return {};
    const Node* n = find(focus_);
    return !n || n->enabled ? focus_ : std::string();
}

bool Ui::focus_visible() const { return io_->focusVisible && !focus_.empty(); }

TextInputState Ui::text_input() const {
    TextInputState out;
    out.cancels = io_->cancels;
    const Node* n = focus_.empty() ? nullptr : find(focus_);
    if (!io_->windowFocused || !n || !n->shown || !n->enabled || !n->input.text || focus_blocked()) return out;
    out.wanted = true;
    out.id = focus_;
    out.caret = io_->caretRect;
    out.secret = n->secret;
    return out;
}

void Ui::set_caret_rect(const Rect& rect) {
    io_->caretRect = {finite_or(rect.x, 0.0f), finite_or(rect.y, 0.0f), std::max(0.0f, finite_or(rect.w, 0.0f)),
                      std::max(0.0f, finite_or(rect.h, 0.0f))};
}

Composition Ui::composition() const { return io_->composition; }

}  // namespace fa::toolui
