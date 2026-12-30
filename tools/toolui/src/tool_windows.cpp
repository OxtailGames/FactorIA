#include "fa/toolui/tool_windows.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <optional>
#include <utility>

#include "fa/platform/app.h"
#include "fa/platform/clipboard.h"

namespace fa::toolui {

namespace {

constexpr double kRetryMissed = 0.1;                  // seconds before a window that had no surface is tried again
constexpr double kHiddenAnimation = 1.0 / 60;         // while the app's window is hidden and another one moves
constexpr int kLeastWidth = 360, kLeastHeight = 320;  // logical: of a window a panel is put in
constexpr float kNowhere = -1e6f;                     // where a window sees the pointer that is over another one

std::uint64_t mix(std::uint64_t h, std::uint64_t value) { return (h ^ value) * 1099511628211ull; }

std::uint64_t mix_text(std::uint64_t h, std::string_view text) {
    for (const char c : text) h = mix(h, std::uint8_t(c));
    return mix(h, text.size());
}

// Another number when a window shows something else: its own tree, not where it stands on the desktop.
std::uint64_t tree_stamp(const DockNode& node, std::uint64_t h = 1469598103934665603ull) {
    h = mix(h, std::uint64_t(node.kind));
    h = mix(h, node.id);
    h = mix(h, std::uint64_t(std::llround(double(node.size) * 64.0)));
    h = mix(h, std::uint64_t(node.active));
    for (const PanelTab& tab : node.tabs) h = mix_text(mix_text(h, tab.panel), tab.file);
    for (const DockNode& child : node.children) h = tree_stamp(child, h);
    return mix(h, node.children.size());
}

// What a window shows: its tree, and the panel that is alone over it.
std::uint64_t window_stamp(const DockLayout& layout, const DockWindow& window) {
    std::uint64_t h = tree_stamp(window.root);
    if (const auto alone = layout.maximized(window.id)) h = mix_text(mix_text(h, alone->panel), alone->file);
    return h;
}

// While one lives, ToolWindows opens and closes no window.
struct Walk {
    explicit Walk(int& count) : walking(++count) {}
    ~Walk() { --walking; }
    Walk(const Walk&) = delete;
    Walk& operator=(const Walk&) = delete;
    int& walking;
};

// The first panel a window shows: the front tab of its first group, of those the registry has.
const PanelTab* first_front(const DockNode& node, const PanelRegistry& panels) {
    if (node.kind == DockNode::Kind::Group) {
        if (node.tabs.empty()) return nullptr;
        const PanelTab& front = node.tabs[std::size_t(std::clamp(node.active, 0, int(node.tabs.size()) - 1))];
        if (panels.find(front.panel)) return &front;
        for (const PanelTab& tab : node.tabs)
            if (panels.find(tab.panel)) return &tab;
        return nullptr;
    }
    for (const DockNode& child : node.children)
        if (const PanelTab* found = first_front(child, panels)) return found;
    return nullptr;
}

std::string window_title(const DockWindow& window, const PanelRegistry& panels, const Strings& strings) {
    const PanelTab* front = first_front(window.root, panels);
    if (!front) return {};
    if (!front->file.empty()) {
        const std::size_t at = front->file.find_last_of("/\\");
        return at == std::string::npos ? front->file : front->file.substr(at + 1);
    }
    const PanelDef* def = panels.find(front->panel);
    return def ? strings.resolve(def->name) : std::string();
}

// The monitor a rectangle is on: the one with its middle, else the one it shares most with, else the primary one.
const ToolMonitor* monitor_of(const std::vector<ToolMonitor>& monitors, const DesktopRect& rect) {
    const ToolMonitor* best = nullptr;
    long long most = 0;
    for (const ToolMonitor& monitor : monitors) {
        const DesktopRect& b = monitor.bounds;
        if (b.contains(rect.x + rect.width / 2, rect.y + rect.height / 2)) return &monitor;
        const long long width = std::min(rect.x + rect.width, b.x + b.width) - std::max(rect.x, b.x);
        const long long height = std::min(rect.y + rect.height, b.y + b.height) - std::max(rect.y, b.y);
        const long long shared = std::max(width, 0LL) * std::max(height, 0LL);
        if (shared > most) {
            most = shared;
            best = &monitor;
        }
    }
    if (best) return best;
    for (const ToolMonitor& monitor : monitors)
        if (monitor.primary) return &monitor;
    return monitors.empty() ? nullptr : &monitors.front();
}

DockWindow placement_of(const std::vector<ToolMonitor>& monitors, const DesktopRect& rect) {
    DockWindow out;
    if (const ToolMonitor* on = monitor_of(monitors, rect)) {
        out.monitor = on->name.substr(0, 256);
        out.scale = on->unitsPerLogical;
    }
    out.x = rect.x;
    out.y = rect.y;
    out.width = rect.width;
    out.height = rect.height;
    return out;
}

bool same_place(const DockWindow& a, const DockWindow& b) {
    return a.monitor == b.monitor && a.x == b.x && a.y == b.y && a.width == b.width && a.height == b.height &&
           std::fabs(a.scale - b.scale) <= 1e-3f;
}

bool can_show(const ToolWindowState& state) {
    return !state.minimized && !state.covered && state.framebufferWidth > 0 && state.framebufferHeight > 0;
}

}  // namespace

std::optional<InputEvent> tool_input(const ToolEvent& event, double now) {
    const PointerButton button = event.button == 1   ? PointerButton::Secondary
                                 : event.button == 2 ? PointerButton::Middle
                                                     : PointerButton::Primary;
    switch (event.type) {
        case ToolEvent::Type::PointerMove: return InputEvent::move(event.x, event.y, now, event.modifiers);
        case ToolEvent::Type::PointerDown: return InputEvent::down(event.x, event.y, now, button, event.modifiers);
        case ToolEvent::Type::PointerUp: return InputEvent::up(event.x, event.y, now, button, event.modifiers);
        case ToolEvent::Type::PointerLeave: return InputEvent::leave(now);
        case ToolEvent::Type::PointerCancel: return InputEvent::cancel(now);
        case ToolEvent::Type::Wheel:
            return InputEvent::wheel(event.x, event.y, event.dx, event.dy, event.precise, now, event.modifiers);
        case ToolEvent::Type::KeyDown:
        case ToolEvent::Type::KeyUp: {
            const std::optional<UiKey> key =
                event.menuKey ? std::optional<UiKey>(UiKey::Menu) : ui_key_from_name(key_name(event.key));
            if (!key || *key == UiKey::None) return std::nullopt;
            if (event.type == ToolEvent::Type::KeyUp) return InputEvent::key_up(*key, event.modifiers, now);
            return InputEvent::key_down(*key, event.modifiers, now, event.repeat);
        }
        case ToolEvent::Type::Text: return InputEvent::typed(event.text, now);
        case ToolEvent::Type::Composition:
            return InputEvent::composition(event.text, event.caret, event.selection, now);
        case ToolEvent::Type::CompositionCommit: return InputEvent::commit(event.text, now);
        case ToolEvent::Type::FocusIn: return InputEvent::window_focus(true, now);
        case ToolEvent::Type::FocusOut: return InputEvent::window_focus(false, now);
        case ToolEvent::Type::CloseRequest:
        case ToolEvent::Type::Changed: break;
    }
    return std::nullopt;
}

ToolWindows::ToolWindows(DockLayout& layout, const PanelRegistry& panels, const Strings& strings, Ui& main,
                         std::unique_ptr<ToolWindowSystem> system, ToolWindowsHooks hooks)
    : layout_(layout), panels_(panels), strings_(strings), main_(main), system_(std::move(system)),
      hooks_(std::move(hooks)) {
    if (!system_) layout_.fold_windows(panels_);
    serial_ = layout_.serial();
    strings_generation_ = strings_.generation();
    mainStamp_ = window_stamp(layout_, layout_.windows().front());
}

ToolWindows::~ToolWindows() = default;

ToolPane* ToolWindows::pane(std::uint32_t id) {
    for (const std::unique_ptr<ToolPane>& p : panes_)
        if (p->id == id) return p.get();
    return nullptr;
}

Ui* ToolWindows::ui_of(std::uint32_t id) {
    if (id == 0) return &main_;
    ToolPane* found = pane(id);
    return found ? found->ui.get() : nullptr;
}

Ui* ToolWindows::ui_showing(std::string_view panel, std::string_view file) {
    return ui_of(layout_.window_of(panel, file));
}

ToolWindowState ToolWindows::state_of(std::uint32_t id) {
    if (ToolPane* found = pane(id)) return found->window->state();
    return system_ ? system_->main_window() : ToolWindowState{};
}

void ToolWindows::invalidate() {
    main_.invalidate();
    for (const std::unique_ptr<ToolPane>& p : panes_) p->ui->invalidate();
}

bool ToolWindows::open_pane(const DockWindow& window, bool focus) {
    const std::uint32_t id = window.id;
    ToolWindowDesc desc;
    desc.title = window_title(window, panels_, strings_);
    if (window.width > 0 && window.height > 0)
        desc.rect = tool_window_place({window.x, window.y, window.width, window.height}, window.monitor, window.scale,
                                      system_->monitors());
    desc.aboveMain = aboveMain_;
    desc.focus = focus;
    std::string error;
    std::unique_ptr<ToolWindow> made = system_->create(desc, error);
    if (!made) {
        // Its panels come back: none is left where it cannot be seen.
        std::vector<std::pair<std::string, std::string>> there;
        for (const PanelTab* tab : layout_.tabs())
            if (layout_.window_of(tab->panel, tab->file) == id) there.emplace_back(tab->panel, tab->file);
        for (const auto& [panel, file] : there) layout_.join(panels_, panel, file);
        if (hooks_.failed) hooks_.failed(error);
        return false;
    }
    auto out = std::make_unique<ToolPane>();
    out->id = id;
    out->window = std::move(made);
    out->title = desc.title;
    out->placed = window;
    out->placed.root = {};
    out->stamp = window_stamp(layout_, window);
    out->ui = std::make_unique<Ui>("tool" + std::to_string(id), strings_);
    out->ui->set_wake([] { app_wake("toolwindow"); });
    out->ui->set_clipboard(&system_clipboard());
    if (hooks_.setup) hooks_.setup(*out->ui);
    if (!icon_.empty()) out->window->set_icon(icon_, iconWidth_, iconHeight_);
    out->build = out->draw = true;
    panes_.push_back(std::move(out));
    return true;
}

void ToolWindows::sync() {
    if (walking_ > 0) return;  // whoever walks syncs after, or the next turn does
    const Walk walk(walking_);
    if (!system_) {
        if (layout_.windows().size() > 1) layout_.fold_windows(panels_);
    } else {
        // A window of panels the registry does not have (a plugin not loaded) is kept in the layout and not opened.
        const auto shows = [&](std::uint32_t id) {
            const DockWindow* window = layout_.window(id);
            return window && first_front(window->root, panels_);
        };
        std::erase_if(panes_, [&](const std::unique_ptr<ToolPane>& p) { return !shows(p->id); });
        if (visiting_ && *visiting_ != 0 && !pane(*visiting_)) visiting_.reset();
        // A drag whose window went, or that its own build gave up, leaves the window it was over too.
        if (const Ui* from = ui_of(source_); visiting_ && (!from || !from->drag_data())) end_visit();
        std::vector<std::uint32_t> ids;
        for (const DockWindow& window : layout_.windows())
            if (window.id != 0) ids.push_back(window.id);
        for (const std::uint32_t id : ids) {
            const DockWindow* window = layout_.window(id);
            if (!window) continue;
            ToolPane* there = pane(id);
            if (!first_front(window->root, panels_)) {
                if (std::find(waiting_.begin(), waiting_.end(), id) == waiting_.end()) waiting_.push_back(id);
            } else if (!there) {
                // One that waited for its panels is not one the person just asked for: it does not take the keyboard.
                const bool waited = std::erase(waiting_, id) > 0;
                open_pane(*window, started_ && !waited);
            } else if (!same_place(there->placed, *window)) {
                // The layout says another place (a named layout, a reset).
                there->placed = *window;
                there->placed.root = {};
                if (window->width > 0 && window->height > 0)
                    there->window->set_rect(tool_window_place({window->x, window->y, window->width, window->height},
                                                              window->monitor, window->scale, system_->monitors()));
            }
        }
        started_ = true;
    }
    if (revealed_) {
        const std::uint32_t window = layout_.window_of(revealed_->panel, revealed_->file);
        if (ToolPane* there = pane(window))
            there->window->raise();
        else if (system_)
            system_->raise_main();
        revealed_.reset();
    }
    if (layout_.serial() == serial_ && strings_.generation() == strings_generation_) return;
    const bool words = strings_.generation() != strings_generation_;
    serial_ = layout_.serial();
    strings_generation_ = strings_.generation();
    if (const std::uint64_t now = window_stamp(layout_, layout_.windows().front()); now != mainStamp_) {
        mainStamp_ = now;
        main_.invalidate();
    }
    for (const std::unique_ptr<ToolPane>& p : panes_) {
        const DockWindow* window = layout_.window(p->id);
        if (!window) continue;
        if (const std::uint64_t now = window_stamp(layout_, *window); now != p->stamp) {
            p->stamp = now;
            p->ui->invalidate();
        }
        std::string title = window_title(*window, panels_, strings_);
        if (words) p->ui->invalidate();
        if (title == p->title) continue;
        p->title = std::move(title);
        p->window->set_title(p->title);
    }
}

void ToolWindows::text_input(ToolPane& p) {
    const TextInputState state = p.ui->text_input();
    const bool cancel = state.cancels != p.cancels;
    p.cancels = state.cancels;
    p.window->set_text_input(state.wanted && !state.secret, state.caret, cancel);
}

// The system moved, resized, hid or showed a window.
void ToolWindows::changed(ToolPane& p) {
    const ToolWindowState state = p.window->state();
    if (p.missed || state.framebufferWidth != p.size.width || state.framebufferHeight != p.size.height ||
        state.scale != p.size.scale)
        p.draw = true;
    if (state.minimized || state.rect.width <= 0 || state.rect.height <= 0) return;
    layout_.place_window(p.id, placement_of(system_->monitors(), state.rect));
    if (const DockWindow* window = layout_.window(p.id)) {
        p.placed = *window;
        p.placed.root = {};
    }
}

void ToolWindows::end_visit() {
    if (!visiting_) return;
    if (Ui* ui = ui_of(*visiting_)) ui->cancel_drag();
    visiting_.reset();
}

// The window where the button went down gets the pointer until it is let go, wherever it is: what it drags is handed to
// the window under the pointer from here. The event to give the window itself: while another window has the drag, it
// sees the pointer nowhere (windows overlap, and only one of them shows where the tab would go).
InputEvent ToolWindows::route_drag(std::uint32_t source, const InputEvent& event) {
    if (!system_ || (event.type != EventType::PointerMove && event.type != EventType::PointerUp)) return event;
    Ui* from = ui_of(source);
    const DragData* drag = from ? from->drag_data() : nullptr;
    if (!drag || drag->kind != kDockDrag || !drag->data.is_object() || (visiting_ && *visiting_ == source))
        return event;
    source_ = source;
    const std::optional<Vec2> pointer = system_->pointer();
    if (!pointer) return event;
    const std::optional<const ToolWindow*> under = system_->window_under_pointer();
    std::optional<std::uint32_t> over;
    if (under) {
        if (!*under) over = 0;
        for (const std::unique_ptr<ToolPane>& p : panes_)
            if (p->window.get() == *under) over = p->id;
    }
    Ui* to = over && *over != source ? ui_of(*over) : nullptr;
    if (to) {
        if (visiting_ != over) end_visit();
        const ToolWindowState state = state_of(*over);
        const float x =
            (pointer->x - float(state.rect.x)) * float(state.framebufferWidth) / float(std::max(state.rect.width, 1));
        const float y =
            (pointer->y - float(state.rect.y)) * float(state.framebufferHeight) / float(std::max(state.rect.height, 1));
        to->drag_external(*drag, x, y);
        visiting_ = over;
    } else {
        end_visit();
    }
    InputEvent seen = event;
    if (visiting_) seen.x = seen.y = kNowhere;
    if (event.type != EventType::PointerUp || event.button != PointerButton::Primary) return seen;
    if (visiting_) {
        to->drop_external();
        visiting_.reset();
        from->cancel_drag();
        return seen;
    }
    const DesktopRect mine = state_of(source).rect;
    if (under || mine.contains(int(std::floor(pointer->x)), int(std::floor(pointer->y)))) return seen;
    const std::string panel = drag->data.value("panel", std::string());
    const std::string file = drag->data.value("file", std::string());
    DockWindow where = placement_near(panel, pointer->x, pointer->y);
    where.x -= int(std::lround(60.0f * where.scale));  // the pointer on the tab it was taken by
    where.y += int(std::lround(12.0f * where.scale));
    layout_.float_panel(panels_, panel, file, where);
    from->cancel_drag();
    main_.invalidate();
    return seen;
}

DockWindow ToolWindows::placement_near(std::string_view panel, float x, float y) const {
    const DesktopRect at{int(std::lround(x)), int(std::lround(y)), 1, 1};
    DockWindow out = placement_of(system_->monitors(), at);
    const PanelDef* def = panels_.find(panel);
    out.width = int(std::lround(float(std::max(def ? def->width : 0, kLeastWidth)) * out.scale));
    out.height = int(std::lround(float(std::max(def ? def->height : 0, kLeastHeight)) * out.scale));
    return out;
}

// Escape gives up a drag shown in another window, whichever window has the keyboard.
void ToolWindows::escape_visit(std::uint32_t window, const InputEvent& event) {
    if (!visiting_ || window == source_ || event.type != EventType::KeyDown || event.key != UiKey::Escape) return;
    if (Ui* from = ui_of(source_)) from->cancel_drag();
    end_visit();
}

InputResult ToolWindows::feed_main(const InputEvent& event) {
    escape_visit(0, event);
    const InputResult out = main_.feed(route_drag(0, event));
    // A drag given up where it began (Escape) leaves the window it was over too.
    if (visiting_ && source_ == 0 && !main_.drag_data()) end_visit();
    return out;
}

void ToolWindows::pump(double now) {
    sync();
    std::vector<std::uint32_t> closing;
    std::optional<Walk> walk(walking_);
    for (const std::unique_ptr<ToolPane>& p : panes_) {
        const std::vector<ToolEvent> events = p->window->take_events();
        for (const ToolEvent& event : events) {
            if (event.type == ToolEvent::Type::CloseRequest) {
                closing.push_back(p->id);
                continue;
            }
            if (event.type == ToolEvent::Type::Changed) {
                changed(*p);
                continue;
            }
            const std::optional<InputEvent> input = tool_input(event, now);
            if (!input) continue;
            escape_visit(p->id, *input);
            const InputResult result = p->ui->feed(route_drag(p->id, *input));
            if (visiting_ && source_ == p->id && !p->ui->drag_data()) end_visit();
            // The shortcuts of the program work from every window; what a panel or the game took stays there.
            if (input->type == EventType::KeyDown && !result.used && !result.host) main_.press_shortcut(*input);
            if ((result.host || !result.left.empty()) && hooks_.host) hooks_.host(p->id, *input, result);
        }
        if (!events.empty()) text_input(*p);
    }
    walk.reset();
    for (const std::uint32_t id : closing) {
        const std::vector<PanelTab> refused = layout_.close_window(panels_, id);
        if (refused.empty()) continue;
        if (ToolPane* there = pane(id)) there->window->raise();
        if (hooks_.refused) hooks_.refused(id, refused);
    }
    sync();
}

bool ToolWindows::float_out(std::string_view panel, std::string_view file, std::uint32_t from) {
    if (!system_) return false;
    const DesktopRect source = state_of(from).rect;
    const float units = placement_of(system_->monitors(), source).scale;
    const DockWindow where = placement_near(panel, float(source.x) + 48.0f * units, float(source.y) + 48.0f * units);
    if (!layout_.float_panel(panels_, panel, file, where)) return false;
    main_.invalidate();  // wakes the loop, which opens the window
    return true;
}

bool ToolWindows::reveal(std::string_view panel, std::string_view file) {
    PanelTab asked{std::string(panel), std::string(file), {}, 0};
    if (!layout_.activate(asked.panel, asked.file)) return false;
    revealed_ = std::move(asked);
    sync();
    if (revealed_) main_.invalidate();  // asked for while walking: the loop comes round to sync
    return true;
}

void ToolWindows::set_above_main(bool above) {
    aboveMain_ = above;
    for (const std::unique_ptr<ToolPane>& p : panes_) p->window->set_above_main(above);
}

void ToolWindows::set_icon(std::vector<std::uint8_t> rgba, int width, int height) {
    if (width <= 0 || height <= 0 || rgba.size() / 4 / std::size_t(width) < std::size_t(height)) return;
    icon_ = std::move(rgba);
    iconWidth_ = width;
    iconHeight_ = height;
    for (const std::unique_ptr<ToolPane>& p : panes_) p->window->set_icon(icon_, iconWidth_, iconHeight_);
}

void ToolWindows::request_frames(double now, FrameRequest& request) {
    sync();
    for (const std::unique_ptr<ToolPane>& p : panes_) {
        const ToolWindowState state = p->window->state();
        if (!can_show(state)) continue;
        const FrameNeed need = p->ui->next_frame(now, {state.framebufferWidth, state.framebufferHeight, state.scale});
        p->build = p->build || need.build;
        p->draw = p->draw || need.draw || p->build;
        if (p->draw && !p->missed) {
            if (!request.work) request.workOwner = "toolwindow";
            request.work = true;
        }
        if (need.animate) {
            if (!request.animate) request.animateOwner = "toolwindow";
            request.animate = true;
            if (request.hiddenSeconds < 0.0 || request.hiddenSeconds > kHiddenAnimation)
                request.hiddenSeconds = kHiddenAnimation;
        }
        double wake = need.build || need.animate ? -1.0 : need.wakeIn;
        if (p->missed) wake = kRetryMissed;
        if (wake >= 0.0 && (request.wakeIn < 0.0 || wake < request.wakeIn)) {
            request.wakeIn = wake;
            request.wakeOwner = "toolwindow";
        }
    }
}

std::vector<ToolPane*> ToolWindows::build_due(double now, const Theme& theme) {
    sync();  // what the app's own build changed
    std::vector<std::uint32_t> built;
    std::optional<Walk> walk(walking_);
    for (const std::unique_ptr<ToolPane>& p : panes_) {
        const ToolWindowState state = p->window->state();
        if (!can_show(state)) continue;
        const DrawSize size{state.framebufferWidth, state.framebufferHeight, state.scale};
        // Also what became due after request_frames(): this frame's input and commands.
        const FrameNeed need = p->ui->next_frame(now, size);
        p->build = p->build || need.build;
        p->draw = p->draw || need.draw || p->build;
        if (!p->draw) continue;
        if (p->build) {
            p->ui->begin(size, theme);
            if (hooks_.declare) hooks_.declare(*p->ui, p->id);
            p->ui->end();
            p->size = size;
            p->build = false;
            text_input(*p);
        }
        p->draw = false;
        p->missed = false;
        built.push_back(p->id);
    }
    walk.reset();
    if (revealed_) sync();  // a build asked for a window: now, and what it closed is not painted
    std::vector<ToolPane*> out;
    for (const std::uint32_t id : built)
        if (ToolPane* there = pane(id)) out.push_back(there);
    // A build changed the layout: the next turn syncs.
    if (layout_.serial() != serial_) app_wake("toolwindow");
    return out;
}

void ToolWindows::missed(std::uint32_t id) {
    if (ToolPane* found = pane(id)) found->draw = found->missed = true;
}

}  // namespace fa::toolui
