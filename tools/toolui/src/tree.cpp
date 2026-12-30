// The tree of a window: declarations, ids, kept state and errors (docs/design/TOOLUI.md). Layout is in layout.cpp.
#include "fa/toolui/tree.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <utility>

#include "clip.h"
#include "clean_value.h"
#include "fa/core/strings.h"
#include "fa/platform/clipboard.h"
#include "input_state.h"

namespace fa::toolui {

namespace {

constexpr std::array<std::string_view, std::size_t(Role::Count)> kRoleNames{
    "none",     "window",   "group",    "text",     "button",   "toggle",   "checkbox",   "slider",    "textField",
    "textArea", "list",     "listItem", "tree",     "treeItem", "table",    "row",        "cell",      "tabList",
    "tab",      "menu",     "menuItem", "comboBox", "dialog",   "tooltip",  "scrollArea", "separator", "image",
    "link",     "progress", "canvas",   "alert",    "radio",    "splitter", "panel"};

constexpr std::size_t kMaxErrorName = 512;  // bytes of a message shown in an error node

// "/" separates the levels of an id, so a key may hold one only written another way.
void append_key(std::string& out, std::string_view key) {
    for (const char c : key) {
        if (c == '/')
            out += "%2F";
        else if (c == '%')
            out += "%25";
        else
            out += c;
    }
}

// What a value costs of the text limit: its strings, and 8 bytes for anything else. Stops at `budget`.
std::size_t value_bytes(const Json& value, std::size_t budget, int depth) {
    if (value.is_null()) return 0;
    if (value.is_string()) return value.get_ref<const std::string&>().size();
    if (!value.is_structured()) return 8;
    std::size_t total = 8;
    if (depth >= 4) return total;
    for (const auto& item : value.items()) {
        if (total > budget) break;
        total += item.key().size() + value_bytes(item.value(), budget - total, depth + 1);
    }
    return total;
}

std::string described(std::string_view kind, const std::string& name) {
    std::string out(kind);
    if (!name.empty()) out += " \"" + clipped(name, 64) + "\"";
    return out;
}

}  // namespace

std::string_view node_role_name(Role role) {
    return std::size_t(role) < kRoleNames.size() ? kRoleNames[std::size_t(role)] : std::string_view("none");
}

std::optional<Role> node_role_from_name(std::string_view name) {
    for (std::size_t i = 0; i < kRoleNames.size(); ++i)
        if (kRoleNames[i] == name) return Role(i);
    return std::nullopt;
}

std::string UiError::to_string() const {
    std::string out = "window '" + window + "', widget '" + path + "'";
    if (!pointer.empty()) out += " (" + pointer + ")";
    out += ": " + message;
    if (!hint.empty()) out += " (hint: " + hint + ")";
    return out;
}

Ui::Ui(std::string windowName, const Strings& strings)
    : window_(windowName.empty() ? std::string("window") : valid_utf8(std::move(windowName))), strings_(strings),
      cache_(2 * kMaxNodes, std::size_t(64) << 20), theme_(Theme::graphite()), io_(std::make_shared<InputState>()) {}

Ui::Entry& Ui::touch(std::string_view id) {
    auto it = retained_.find(id);
    if (it == retained_.end()) it = retained_.emplace(std::string(id), Entry{}).first;
    it->second.touched = build_;
    return it->second;
}

void Ui::begin(const DrawSize& frame, const Theme& theme) {
    drag_begin();  // while the last build's nodes are still there
    ++build_;
    building_ = true;
    theme_ = theme;
    frame_.width = std::clamp(frame.width, 0, 1 << 20);
    frame_.height = std::clamp(frame.height, 0, 1 << 20);
    frame_.scale = std::isfinite(frame.scale) && frame.scale > 0.0f ? std::clamp(frame.scale, 0.25f, 8.0f) : 1.0f;
    scale_ = frame_.scale;
    cache_.begin_frame();
    count_ = 0;
    entries_.clear();
    paint_.clear();
    stack_.clear();
    targetsUsed_ = 0;
    errors_.clear();
    errorCount_ = 0;
    textBytes_ = 0;
    nodesFull_ = textFull_ = false;
    scopes_.clear();
    previews_.clear();
    initialFocus_.clear();
    declaringData_ = false;
    begin_input();

    path_.clear();
    append_key(path_, window_);
    NodeDesc root;
    root.kind = "window";
    root.role = Role::Window;
    root.name = literal_text(window_);
    Entry& entry = touch(path_);
    add_node(retained_.find(path_)->first, entry, root);
    stack_.push_back({0, kNoNode, 0});
}

void Ui::end() {
    if (!building_) return;
    if (stack_.size() > 1) {
        add_error(std::string(nodes_[0].id), {}, std::to_string(stack_.size() - 1) + " container(s) were left open",
                  "Call close() once for every open().");
        stack_.resize(1);
    }
    drag_picture();
    lay_out();
    building_ = false;

    bool resized = false;  // a node whose size decides what is declared has another one
    for (std::size_t i = 0; i < count_; ++i) {
        const Rect& now = nodes_[i].rect;
        Rect& last = entries_[i]->lastRect;
        resized = resized || (nodes_[i].decor.measured && (now.w != last.w || now.h != last.h));
        last = now;
        entries_[i]->lastZoom = nodes_[i].zoom;
    }
    // A text that is told whole when cut takes the pointer, before it is asked where the pointer is. Not the text of
    // something that takes it, a tab say: that one tells it, and a press on the text stays its own.
    for (std::size_t i = 0; i < count_; ++i) {
        Node& n = nodes_[i];
        if (!n.decor.tip || !n.textLayout || !n.textLayout->elided()) continue;
        bool part = false;
        for (NodeIndex p = n.parent; p != kNoNode && !part && !n.input.click && !n.input.focus; p = nodes_[p].parent) {
            const Node& of = nodes_[p];
            if (of.overlay || of.layout.scroll != ScrollAxis::None || of.input.group != FocusGroup::None) break;
            part = of.input.click || of.input.focus;
        }
        if (!part) n.input.hover = true;
    }
    end_input();  // where the keyboard and the pointer are now that everything has a place
    if (resized) invalidate();
    drag_end();
    place_carets();
    // Where the text of a node is, for one that asked (Decor::located) or whose text was cut (a tooltip says it whole).
    for (std::size_t i = 0; i < count_; ++i) {
        const Node& n = nodes_[i];
        if (n.decor.located || (n.textLayout && n.textLayout->elided()))
            entries_[i]->placed = {n.textLayout, text_origin(n, theme_, scale_ * n.zoom)};
        else
            entries_[i]->placed = {};
    }
    const bool ring = focus_visible();
    for (std::size_t i = 0; i < count_; ++i) {
        Node& n = nodes_[i];
        const std::uint8_t shown = previews_.empty() ? std::uint8_t(0) : preview_of(n.id);
        n.focused = n.id == focus_ || (shown & preview::kFocused) != 0;
        n.focusVisible = (n.focused && ring) || (shown & preview::kFocused) != 0;
        n.hot = n.id == hot_ || (shown & preview::kHot) != 0;
        n.pressed = n.id == pressed_ || (shown & preview::kPressed) != 0;
    }

    std::size_t kept = 0;
    for (auto it = retained_.begin(); it != retained_.end();) {
        const Entry& entry = it->second;
        if (!entry.keep && build_ - entry.touched >= std::uint64_t(forgetAfter_)) {
            it = retained_.erase(it);
        } else {
            if (entry.declared != build_)
                std::erase_if(it->second.slots, [](const Slot& slot) { return slot.whileDeclared; });
            kept += entry.keep ? 1 : 0;
            ++it;
        }
    }
    if (kept > kMaxKept) forget_kept(kept - kMaxKept);
    // A tree that makes new ids at every build would otherwise grow without end.
    for (auto it = retained_.begin(); it != retained_.end() && retained_.size() > kMaxRetained;) {
        if (!it->second.keep && it->second.touched != build_)
            it = retained_.erase(it);
        else
            ++it;
    }
    feed_held();
}

// The `count` kept ids that were longest ago declared or asked for, never one of this build; by id when as old.
void Ui::forget_kept(std::size_t count) {
    std::vector<std::pair<std::uint64_t, std::string_view>> old;
    for (const auto& [id, entry] : retained_)
        if (entry.keep && entry.touched != build_) old.emplace_back(entry.touched, id);
    count = std::min(count, old.size());
    if (count < old.size()) std::nth_element(old.begin(), old.begin() + static_cast<std::ptrdiff_t>(count), old.end());
    for (std::size_t i = 0; i < count; ++i) retained_.erase(retained_.find(old[i].second));
}

// A buffer kept for the next build, unless it is a big one: a long text that moves from node to node (a log under a list
// that grows) would leave its size in each of them.
static std::string kept(std::string& s) {
    constexpr std::size_t kMost = 1024;
    return s.capacity() <= kMost ? std::move(s) : std::string();
}

NodeIndex Ui::add_node(std::string_view id, Entry& entry, const NodeDesc& desc) {
    const NodeIndex index = NodeIndex(count_);
    if (count_ == nodes_.size()) nodes_.emplace_back();
    ++count_;
    Node& n = nodes_[index];
    // The strings keep their buffers, so building the same tree again does not allocate them again.
    std::string kind = kept(n.kind), name = kept(n.name), text = kept(n.text), reason = kept(n.reason),
                tooltip = kept(n.tooltip);
    Text saidName = std::move(n.saidName), saidTooltip = std::move(n.saidTooltip), saidReason = std::move(n.saidReason);
    n = Node{};
    n.saidName = std::move(saidName);
    n.saidTooltip = std::move(saidTooltip);
    n.saidReason = std::move(saidReason);
    n.kind = std::move(kind);
    n.name = std::move(name);
    n.text = std::move(text);
    n.reason = std::move(reason);
    n.reason.clear();
    n.tooltip = std::move(tooltip);
    n.id = id;
    n.kind = desc.kind;
    n.role = desc.role;
    strings_.resolve_into(desc.name, n.name);
    strings_.resolve_into(desc.text, n.text);
    const bool translating = strings_.language() != "en";
    // Kept for what lists the screen, and only for that: copied into the node's own buffers, so a tree that is built
    // again asks the heap for nothing.
    const auto keep = [translating](const Text& from, Text& into) {
        if (translating && (from.kind() == Text::Kind::Key || from.kind() == Text::Kind::Localized))
            into = from;
        else if (!into.empty())
            into = Text();
    };
    keep(n.name.empty() ? desc.text : desc.name, n.saidName);
    keep(desc.tooltip, n.saidTooltip);
    static const Text kNoReason;
    keep(desc.enabled ? kNoReason : desc.reason, n.saidReason);
    if (n.name.empty()) n.name = n.text;
    n.value = clean_value(desc.value, 0);
    n.valueOnRequest = desc.valueOnRequest;
    n.secret = desc.secret;
    n.look = desc.look;
    n.layout = desc.layout;
    n.overlay = desc.overlay;
    n.input = desc.input;
    n.fromData = desc.fromData || declaringData_;
    n.decor = desc.decor;
    n.canvas = desc.canvas;
    n.placedAt = desc.placed ? std::optional<Vec2>(desc.placed->at) : std::nullopt;
    n.zoom = 1.0f;
    strings_.resolve_into(desc.tooltip, n.tooltip);
    n.selected = desc.selected;
    n.enabled = desc.enabled;
    n.shown = desc.shown;
    if (!desc.enabled) strings_.resolve_into(desc.reason, n.reason);
    if (!stack_.empty()) {
        Open& top = stack_.back();
        Node& parent = nodes_[top.node];
        n.parent = top.node;
        n.depth = parent.depth + 1;
        n.layer = desc.overlay ? std::uint8_t(std::min(int(parent.layer) + 1, 255)) : parent.layer;
        if (!parent.enabled) {
            n.enabled = false;
            if (n.reason.empty()) {
                n.reason = parent.reason;
                n.saidReason = parent.saidReason;
            }
        }
        n.shown = n.shown && parent.shown;
        if (!desc.overlay) n.zoom = parent.zoom;
        if (desc.placed && std::isfinite(desc.placed->zoom) && desc.placed->zoom > 0.0f)
            n.zoom = std::clamp(n.zoom * desc.placed->zoom, 0.05f, 16.0f);
        n.input.passThrough = n.input.passThrough || parent.input.passThrough;
        if (top.lastChild == kNoNode)
            parent.firstChild = index;
        else
            nodes_[top.lastChild].nextSibling = index;
        top.lastChild = index;
    }
    entry.declared = entry.touched = build_;
    entry.node = index;
    entry.fromData = n.fromData;
    entry.foreign = desc.input.foreign;
    entry.secret = desc.secret;
    entries_.push_back(&entry);
    return index;
}

void Ui::add_error(std::string path, std::string pointer, std::string message, std::string hint) {
    ++errorCount_;
    if (errors_.size() >= kMaxErrors) return;
    // Whatever it was made of, an error can be written as JSON.
    errors_.push_back({window_, valid_utf8(std::move(path)), valid_utf8(std::move(pointer)),
                       clipped(std::move(message), 4 * kMaxErrorName), clipped(std::move(hint), 4 * kMaxErrorName)});
}

void Ui::place_error(std::string_view key, const std::string& message) {
    // Only the errors that are listed are shown: thousands of them would cost more than the tree.
    if (errorCount_ > kMaxErrors || count_ >= kMaxNodes || stack_.empty() || stack_.back().node == kNoNode) return;
    const Node& parent = nodes_[stack_.back().node];
    std::string base(parent.id);
    base += '/';
    if (!key.empty() && key.size() <= kMaxKeyBytes && base.size() + 3 * key.size() <= kMaxIdBytes)
        append_key(base, valid_utf8(std::string(key)));
    else
        base += "~error";
    std::string id = base;
    for (std::uint32_t n = 2;; ++n) {
        const auto found = retained_.find(id);
        if (found == retained_.end() || found->second.declared != build_) break;
        id = base + "~" + std::to_string(n);
    }
    NodeDesc d;
    d.kind = "error";
    d.role = Role::Alert;
    d.text = literal_text(clipped(message, kMaxErrorName));
    d.look.wrap = true;
    d.look.maxLines = 6;
    Entry& entry = touch(id);
    add_node(retained_.find(id)->first, entry, d);
}

NodeIndex Ui::declare(std::string_view key, const NodeDesc& desc, std::string_view scope) {
    if (!building_ || stack_.empty() || stack_.back().node == kNoNode) return kNoNode;
    const std::uint32_t ordinal = stack_.back().children++;
    if (nodesFull_) return kNoNode;
    const NodeIndex parent = stack_.back().node;
    const std::string_view parentId = nodes_[parent].id;  // a key of retained_: stays where it is

    const auto fail = [&](std::string_view errorKey, std::string path, const std::string& message,
                          const std::string& hint) {
        add_error(std::move(path), {}, message, hint);
        place_error(errorKey, message + ". " + hint);
        return kNoNode;
    };

    // One node is kept back for the error that says the tree is full.
    if (count_ + 1 >= kMaxNodes) {
        nodesFull_ = true;
        return fail("~full", std::string(parentId), "the window has more than " + std::to_string(kMaxNodes) + " nodes",
                    "Declare only the rows that can be seen, or split the window.");
    }
    if (key.empty() || key.size() > kMaxKeyBytes) {
        const std::string number = "#" + std::to_string(ordinal);
        return fail(number, std::string(parentId) + "/" + number,
                    std::string(key.empty() ? "a node has an empty key" : "a key is longer than 128 bytes") +
                        " (child " + std::to_string(ordinal) + " of '" + std::string(parentId) + "')",
                    "Give every node a short key, unique among its siblings.");
    }
    path_ = scope.empty() ? parentId : scope;
    path_ += '/';
    if (is_valid_utf8(key))
        append_key(path_, key);
    else
        append_key(path_, valid_utf8(std::string(key)));
    if (path_.size() > kMaxIdBytes) {
        const std::string number = "#" + std::to_string(ordinal);
        return fail(number, std::string(parentId), "an id is longer than " + std::to_string(kMaxIdBytes) + " bytes",
                    "Use shorter keys.");
    }
    if (nodes_[parent].depth + 1 > kMaxDepth)
        return fail(key, path_, "the tree is deeper than " + std::to_string(kMaxDepth) + " levels",
                    "Flatten the containers.");

    const auto found = retained_.find(path_);
    if (found != retained_.end() && found->second.declared == build_) {
        const Node& first = nodes_[found->second.node];
        const std::string second = described(desc.kind, strings_.resolve(desc.name.empty() ? desc.text : desc.name));
        return fail(key, path_,
                    "duplicate id '" + path_ + "': the " + described(first.kind, first.name) +
                        " was declared first with this key, and the " + second + " second",
                    "Give each child of '" + std::string(parentId) + "' a key of its own.");
    }

    // The text limit: what the source holds is checked before it is copied, then what it became.
    const std::size_t room = kMaxTextBytes - textBytes_;
    std::size_t bytes = desc.name.source_bytes() + desc.text.source_bytes() + desc.reason.source_bytes() +
                        desc.tooltip.source_bytes() + value_bytes(desc.value, room, 0);
    if (bytes <= room) {
        const NodeIndex previous = stack_.back().lastChild;
        const NodeIndex index = [&] {
            Entry& entry = touch(path_);
            return add_node(retained_.find(path_)->first, entry, desc);
        }();
        const Node& n = nodes_[index];
        bytes = n.text.size() + n.reason.size() + n.tooltip.size() + value_bytes(n.value, room, 0) +
                (n.name == n.text ? 0 : n.name.size());
        if (bytes <= room) {
            textBytes_ += bytes;
            return index;
        }
        // Too much once translated: take the node out again.
        Open& top = stack_.back();
        --count_;
        entries_.pop_back();
        Entry& entry = retained_.find(path_)->second;
        entry.declared = 0;
        if (previous == kNoNode)
            nodes_[parent].firstChild = kNoNode;
        else
            nodes_[previous].nextSibling = kNoNode;
        top.lastChild = previous;
    }
    if (textFull_) return kNoNode;
    textFull_ = true;
    return fail(key, path_, "the window holds more than " + std::to_string(kMaxTextBytes) + " bytes of text",
                "Show the text a part at a time.");
}

NodeIndex Ui::keyed(std::string_view key) {
    NodeDesc d;
    d.kind = "keyed";
    if (building_ && !stack_.empty() && stack_.back().node != kNoNode) {
        const Layout& around = nodes_[stack_.back().node].layout;
        d.layout.direction = around.direction;
        d.layout.gap = around.gap;
        d.layout.align = around.align;
        d.layout.justify = around.justify;
        d.layout.wrap = around.wrap;
    }
    d.layout.shrink = d.layout.wrap ? 1.0f : 0.0f;
    return open(key, d);
}

void Ui::set_initial_focus(std::string_view id) {
    constexpr std::size_t kMost = 64;  // a window has a few dialogs
    if (building_ && initialFocus_.size() < kMost) initialFocus_.emplace_back(id);
}

Direction Ui::direction() const {
    if (stack_.empty() || stack_.back().node == kNoNode) return Direction::Column;
    return nodes_[stack_.back().node].layout.direction;
}

NodeIndex Ui::open(std::string_view key, const NodeDesc& desc) {
    const NodeIndex index = declare(key, desc);
    if (building_) stack_.push_back({index, kNoNode, 0});
    return index;
}

void Ui::close() {
    if (!building_) return;
    if (stack_.size() <= 1) {
        add_error(std::string(nodes_[0].id), {}, "close() without a container that is open",
                  "Call close() once for every open().");
        return;
    }
    stack_.pop_back();
    while (targetsUsed_ && targets_[targetsUsed_ - 1].first > stack_.size()) --targetsUsed_;
}

void Ui::edit_target(std::string_view target) {
    if (!building_) return;
    target = target.substr(0, kMaxIdBytes);
    if (!targetsUsed_ || targets_[targetsUsed_ - 1].first < stack_.size()) {
        if (targetsUsed_ == targets_.size()) targets_.emplace_back();
        targets_[targetsUsed_++].first = stack_.size();
    }
    targets_[targetsUsed_ - 1].second.assign(target);
}

bool Ui::edit_retarget(std::string_view id) {
    const std::string_view now = edit_target();
    const auto found = retained_.find(id);
    if (found == retained_.end() || !found->second.declared) {  // new: nothing was done in it
        if (!now.empty()) touch(id).target.assign(now);
        return false;
    }
    if (found->second.target == now) return false;
    found->second.target.assign(now);
    retarget_input(id);
    return true;
}

NodeIndex Ui::open_rooted(std::string_view scope, std::string_view key, const NodeDesc& desc) {
    const NodeIndex index = declare(key, desc, scope);
    if (building_) stack_.push_back({index, kNoNode, 0});
    return index;
}

NodeIndex Ui::leaf(std::string_view key, const NodeDesc& desc) { return declare(key, desc); }

void Ui::keep_within(std::string_view id) {
    for (auto& [other, entry] : retained_)
        if (other.size() >= id.size() && std::string_view(other).substr(0, id.size()) == id &&
            (other.size() == id.size() || other[id.size()] == '/'))
            entry.keep = true;
}

void Ui::forget_within(std::string_view id) {
    std::erase_if(retained_, [&](const auto& held) {
        const std::string_view other = held.first;
        return held.second.declared != build_ && other.substr(0, id.size()) == id &&
               (other.size() == id.size() || other[id.size()] == '/');
    });
}

void Ui::error(std::string_view key, std::string message, std::string hint, std::string pointer) {
    if (!building_ || stack_.empty() || stack_.back().node == kNoNode || nodesFull_) return;
    ++stack_.back().children;
    std::string path(nodes_[stack_.back().node].id);
    path += '/';
    append_key(path, clipped(std::string(key), kMaxKeyBytes));
    const std::string shownText = hint.empty() ? message : message + ". " + hint;
    add_error(std::move(path), std::move(pointer), std::move(message), std::move(hint));
    place_error(key, shownText);
}

NodeIndex Ui::column(std::string_view key, Layout layout, const Text& name) {
    NodeDesc d;
    d.kind = "column";
    d.role = name.empty() ? Role::None : Role::Group;
    d.name = name;
    d.layout = layout;
    d.layout.direction = Direction::Column;
    return open(key, d);
}

NodeIndex Ui::row(std::string_view key, Layout layout, const Text& name) {
    NodeDesc d;
    d.kind = "row";
    d.role = name.empty() ? Role::None : Role::Group;
    d.name = name;
    d.layout = layout;
    d.layout.direction = Direction::Row;
    return open(key, d);
}

NodeIndex Ui::scroll(std::string_view key, Layout layout, const Text& name) {
    NodeDesc d;
    d.kind = "scroll";
    d.role = Role::ScrollArea;
    d.name = name;
    d.layout = layout;
    if (d.layout.scroll == ScrollAxis::None) d.layout.scroll = ScrollAxis::Y;
    return open(key, d);
}

NodeIndex Ui::overlay(std::string_view key, Overlay where, Layout layout, const Text& name) {
    NodeDesc d;
    d.kind = "overlay";
    d.role = name.empty() ? Role::None : Role::Group;
    d.name = name;
    d.layout = layout;
    d.overlay = std::move(where);
    return open(key, d);
}

NodeIndex Ui::text(std::string_view key, const Text& content, const TextLook& look, const Layout& layout) {
    NodeDesc d;
    d.kind = "text";
    d.role = Role::Text;
    d.text = content;
    d.look = look;
    d.layout = layout;
    return leaf(key, d);
}

NodeIndex Ui::spacer(std::string_view key, float grow) {
    NodeDesc d;
    d.kind = "spacer";
    d.layout.grow = grow;
    return leaf(key, d);
}

std::string Ui::child_id(std::string_view key) const {
    if (!building_ || stack_.empty() || stack_.back().node == kNoNode) return {};
    std::string out(nodes_[stack_.back().node].id);
    out += '/';
    append_key(out, valid_utf8(std::string(key)));
    return out;
}

const Node* Ui::find(std::string_view id) const {
    const auto it = retained_.find(id);
    if (it == retained_.end() || it->second.declared != build_ || it->second.node >= count_) return nullptr;
    return &nodes_[it->second.node];
}

std::vector<const Node*> Ui::find(Role role, std::string_view name) const {
    std::vector<const Node*> out;
    for (std::size_t i = 0; i < count_; ++i)
        if (nodes_[i].role == role && nodes_[i].name == name) out.push_back(&nodes_[i]);
    return out;
}

void Ui::set_button_names(bool on) {
    if (on == buttonNames_) return;
    buttonNames_ = on;
    invalidate();
}

Clipboard& Ui::clipboard() {
    if (clipboard_) return *clipboard_;
    if (!ownClipboard_) ownClipboard_ = std::make_shared<MemoryClipboard>();
    return *ownClipboard_;
}

void Ui::set_preview(std::string_view id, std::uint8_t states) {
    for (auto& [known, bits] : previews_)
        if (known == id) {
            bits = states;
            return;
        }
    previews_.emplace_back(std::string(id), states);
}

std::uint8_t Ui::preview_of(std::string_view id) const {
    for (const auto& [known, bits] : previews_)
        if (known == id) return bits;
    return 0;
}

std::string Ui::tooltip_of(NodeIndex index) const {
    if (building_ || index >= count_) return {};
    const Node& n = nodes_[index];
    const std::string& said = !n.enabled && !n.reason.empty() ? n.reason : n.tooltip;
    if (!said.empty()) {
        // A node that is told whole when cut (a row's name) is, before what else there is to say about it.
        if (n.decor.tip && n.textLayout && n.textLayout->elided()) return n.text + "\n" + said;
        return said;
    }
    for (NodeIndex i = index; i < n.metrics.end; ++i)
        if (nodes_[i].textLayout && nodes_[i].textLayout->elided()) return nodes_[i].text;
    return {};
}

void Ui::place_carets() {
    for (std::size_t i = 0; i < count_; ++i) {
        Node& n = nodes_[i];
        if (n.decor.caret < 0) continue;
        Entry& entry = *entries_[i];
        const float width = std::max(0.0f, n.rect.w - 1.0f);
        float x = 0.0f, content = 0.0f;
        if (n.textLayout) {
            x = n.textLayout->x_of(std::size_t(n.decor.caret));
            content = n.textLayout->width();
        }
        // As little as shows the caret, and never past the end of the text.
        float shift = std::min(entry.textShift, x);
        shift = std::max(shift, x - width);
        shift = std::floor(std::clamp(shift, 0.0f, std::max(0.0f, content - width)));
        entry.textShift = shift;
        n.textShift = shift;
        bool mine = false;
        for (NodeIndex p = NodeIndex(i); p != kNoNode && !mine; p = nodes_[p].parent)
            mine = !focus_.empty() && nodes_[p].id == focus_;
        if (!mine) continue;
        const float scale = scale_ * n.zoom;
        const Vec2 at = text_origin(n, theme_, scale);
        const float height = std::ceil(font_.metrics(theme_.font(n.look.font) * scale).lineHeight);
        set_caret_rect({std::floor(at.x + x), at.y, std::max(1.0f, std::floor(scale)), height});
    }
}

Vec2 text_origin(const Node& node, const Theme& theme, float scale) {
    const auto pad = [&](const std::optional<Space>& step) {
        return step ? float(px(theme.space(*step), scale)) : 0.0f;
    };
    const float height =
        node.textLayout ? std::ceil(node.textLayout->height()) : std::ceil(theme.font(node.look.font) * scale * 1.2f);
    return {node.rect.x + pad(node.layout.paddingX) - node.textShift,
            node.rect.y + std::floor((node.rect.h - height) * 0.5f)};
}

Rect scroll_track(const Node& node, const Theme& theme, float scale, bool vertical) {
    const ScrollAxis axis = node.layout.scroll;
    if (node.layout.ownScroll) return {};
    if (axis != ScrollAxis::Both && axis != (vertical ? ScrollAxis::Y : ScrollAxis::X)) return {};
    const float length = vertical ? node.rect.h : node.rect.w;
    const float content = vertical ? node.contentSize.y : node.contentSize.x;
    if (content <= length || length <= 0.0f) return {};
    const float bar = float(px(theme.size(Size::Bar), scale));
    if (vertical) return {node.rect.x + node.rect.w - bar, node.rect.y, bar, node.rect.h};
    return {node.rect.x, node.rect.y + node.rect.h - bar, node.rect.w, bar};
}

Rect scroll_thumb(const Node& node, const Theme& theme, float scale, bool vertical) {
    Rect out = scroll_track(node, theme, scale, vertical);
    if (out.w <= 0.0f || out.h <= 0.0f) return {};
    const float length = vertical ? node.rect.h : node.rect.w;
    const float content = vertical ? node.contentSize.y : node.contentSize.x;
    const float least = std::min(length, 3.0f * float(px(theme.size(Size::Bar), scale)));
    const float thumb = std::floor(std::max(least, length * length / content));
    const float scrolled = std::clamp(vertical ? node.scroll.y : node.scroll.x, 0.0f, content - length);
    const float at = std::floor((length - thumb) * scrolled / (content - length));
    if (vertical) {
        out.y += at;
        out.h = thumb;
    } else {
        out.x += at;
        out.w = thumb;
    }
    return out;
}

PlacedText Ui::last_text(std::string_view id) const {
    const auto it = retained_.find(id);
    return it == retained_.end() ? PlacedText{} : it->second.placed;
}

Rect Ui::last_rect(std::string_view id) const {
    const auto it = retained_.find(id);
    return it == retained_.end() ? Rect{} : it->second.lastRect;
}

void Ui::set_scroll(std::string_view id, Vec2 offset) {
    const auto sane = [](float v) { return std::isfinite(v) ? std::clamp(v, 0.0f, float(1 << 24)) : 0.0f; };
    touch(id).scroll = {sane(offset.x), sane(offset.y)};
}

Vec2 Ui::scroll_offset(std::string_view id) const {
    const auto it = retained_.find(id);
    return it == retained_.end() ? Vec2{} : it->second.scroll;
}

}  // namespace fa::toolui
