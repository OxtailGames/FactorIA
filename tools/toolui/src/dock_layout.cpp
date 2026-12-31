#include "fa/toolui/dock_layout.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstddef>
#include <set>

#include "fa/core/strings.h"
#include "fa/toolui/theme.h"

namespace fa::toolui {

namespace {

constexpr float kMaxSize = 100000.0f;
// The centre keeps this much (logical) while the side groups have length to give, and this much in any case.
constexpr float kCentreComfort[2] = {480.0f, 270.0f};
constexpr float kCentreMin[2] = {240.0f, 160.0f};
constexpr int kDefaultLength[2] = {300, 240};

using Kind = DockNode::Kind;

float sane_size(float v) { return std::isfinite(v) && v > 0.0f ? std::min(v, kMaxSize) : 0.0f; }

bool has_centre(const DockNode& n) {
    if (n.kind == Kind::Group) return n.centre;
    return std::any_of(n.children.begin(), n.children.end(), [](const DockNode& c) { return has_centre(c); });
}

template <class Node, class Fn>
void each_group(Node& n, const Fn& fn) {
    if (n.kind == Kind::Group)
        fn(n);
    else
        for (auto& child : n.children) each_group(child, fn);
}

DockNode* find_node(DockNode& n, std::uint32_t id) {
    if (n.id == id) return &n;
    for (DockNode& child : n.children)
        if (DockNode* found = find_node(child, id)) return found;
    return nullptr;
}

DockNode* find_parent(DockNode& n, std::uint32_t id) {
    for (DockNode& child : n.children) {
        if (child.id == id) return &n;
        if (DockNode* found = find_parent(child, id)) return found;
    }
    return nullptr;
}

int depth_of(const DockNode& n, std::uint32_t id) {
    if (n.id == id) return 0;
    for (const DockNode& child : n.children)
        if (const int d = depth_of(child, id); d >= 0) return d + 1;
    return -1;
}

// How many splits and groups lie on the longest way down, the node itself included, minus one.
int height_of(const DockNode& n) {
    int deepest = 0;
    for (const DockNode& child : n.children) deepest = std::max(deepest, height_of(child) + 1);
    return deepest;
}

std::size_t group_count(const DockNode& root) {
    std::size_t n = 0;
    each_group(root, [&](const DockNode&) { ++n; });
    return n;
}

int tab_index(const DockNode& group, std::string_view panel, std::string_view file) {
    for (std::size_t i = 0; i < group.tabs.size(); ++i)
        if (group.tabs[i].is(panel, file)) return int(i);
    return -1;
}

// After the tab at `gone` left: the one in front stays; when it was that one, the one seen last takes its place.
void forget_tab(DockNode& group, int gone) {
    const int count = int(group.tabs.size());
    if (gone < group.active) {
        --group.active;
    } else if (gone == group.active) {
        int best = std::min(gone, std::max(0, count - 1));
        for (int i = 0; i < count; ++i)
            if (group.tabs[std::size_t(i)].stamp > group.tabs[std::size_t(best)].stamp) best = i;
        group.active = best;
    }
    group.active = std::clamp(group.active, 0, std::max(0, count - 1));
}

// Removes what is empty and what only wraps one thing, and joins a split with a child that goes the same way.
void tidy_node(DockNode& n) {
    if (n.kind == Kind::Group) return;
    std::vector<DockNode> kept;
    for (DockNode& child : n.children) {
        tidy_node(child);
        if (child.kind == Kind::Group && child.tabs.empty() && !child.centre) continue;
        if (child.kind != n.kind) {
            kept.push_back(std::move(child));
            continue;
        }
        // The same direction: its children come up, sharing the length it had.
        float sum = 0.0f;
        bool all = child.size > 0.0f && !has_centre(child);
        for (const DockNode& inner : child.children) {
            sum += inner.size;
            all = all && inner.size > 0.0f;
        }
        for (DockNode& inner : child.children) {
            if (all) inner.size = inner.size * child.size / sum;
            kept.push_back(std::move(inner));
        }
    }
    n.children = std::move(kept);
    if (n.children.size() == 1) {
        DockNode only = std::move(n.children.front());
        only.size = n.size;
        n = std::move(only);
    } else if (n.children.empty()) {
        n.kind = Kind::Group;
    }
}

// Every group under `n`, as one list of tabs (a tree too deep, too many groups).
void gather_tabs(DockNode& n, std::vector<PanelTab>& out, bool& centre) {
    centre = centre || n.centre;
    for (PanelTab& tab : n.tabs) out.push_back(std::move(tab));
    for (DockNode& child : n.children) gather_tabs(child, out, centre);
}

void limit_depth(DockNode& n, int depth) {
    if (n.kind == Kind::Group) return;
    if (depth >= kMaxDockDepth) {
        DockNode flat;
        flat.size = n.size;
        gather_tabs(n, flat.tabs, flat.centre);
        n = std::move(flat);
        return;
    }
    for (DockNode& child : n.children) limit_depth(child, depth + 1);
}

std::uint32_t renumber(DockNode& n, std::uint32_t next) {
    n.id = next++;
    for (DockNode& child : n.children) next = renumber(child, next);
    return next;
}

// Puts `node` at an end of the root along `direction`, wrapping the root in a split of it when it is not one.
void add_at_edge(DockNode& root, Kind direction, bool front, DockNode node, std::uint32_t& nextId) {
    if (root.kind != direction) {
        DockNode split;
        split.kind = direction;
        split.id = nextId++;
        root.size = 0.0f;
        split.children.push_back(std::move(root));
        root = std::move(split);
    }
    root.children.insert(front ? root.children.begin() : root.children.end(), std::move(node));
}

// Puts `node` beside the node `target`, before or after it along `direction`.
void add_beside(DockNode& root, std::uint32_t target, Kind direction, bool before, DockNode node,
                std::uint32_t& nextId) {
    DockNode* parent = find_parent(root, target);
    if (parent && parent->kind == direction) {
        auto at = parent->children.begin();
        while (at != parent->children.end() && at->id != target) ++at;
        if (!has_centre(*at) && at->size > 0.0f) {
            // Among sides the lengths are shares: the two halves keep what the one had.
            node.size = std::floor(at->size * 0.5f);
            at->size -= node.size;
        } else if (!has_centre(*at)) {
            node.size = 0.0f;
        }
        parent->children.insert(before ? at : at + 1, std::move(node));
        return;
    }
    DockNode* found = find_node(root, target);
    if (!found) return;
    DockNode split;
    split.kind = direction;
    split.id = nextId++;
    split.size = found->size;
    DockNode old = std::move(*found);
    old.size = 0.0f;
    if (!has_centre(old)) node.size = 0.0f;  // two sides of the same share
    if (before) {
        split.children.push_back(std::move(node));
        split.children.push_back(std::move(old));
    } else {
        split.children.push_back(std::move(old));
        split.children.push_back(std::move(node));
    }
    *found = std::move(split);
}

bool same_node(const DockNode& a, const DockNode& b) {
    if (a.kind != b.kind || a.centre != b.centre || a.active != b.active || std::fabs(a.size - b.size) > 1e-3f ||
        (a.kind == Kind::Group && !a.centre && a.place != b.place) || a.tabs.size() != b.tabs.size() ||
        a.children.size() != b.children.size())
        return false;
    for (std::size_t i = 0; i < a.tabs.size(); ++i)
        if (a.tabs[i].panel != b.tabs[i].panel || a.tabs[i].file != b.tabs[i].file ||
            a.tabs[i].extra != b.tabs[i].extra)
            return false;
    for (std::size_t i = 0; i < a.children.size(); ++i)
        if (!same_node(a.children[i], b.children[i])) return false;
    return true;
}

bool usable_id(std::string_view id) {
    return !id.empty() && id.size() <= kMaxPanelIdBytes &&
           std::none_of(id.begin(), id.end(), [](char c) { return static_cast<unsigned char>(c) < 0x20; });
}

}  // namespace

const char* panel_group_name(PanelGroup group) {
    static constexpr const char* kNames[] = {"always", "file", "publish", "help", "own", "selection", "level"};
    return kNames[std::size_t(group)];
}

const char* dock_place_name(DockPlace place) {
    static constexpr const char* kNames[] = {"left", "right", "rightLower", "bottom", "centre", "besideCentre"};
    return kNames[std::size_t(place)];
}

std::optional<DockPlace> dock_place_from_name(std::string_view name) {
    for (int i = 0; i <= int(DockPlace::BesideCentre); ++i)
        if (name == dock_place_name(DockPlace(i))) return DockPlace(i);
    return std::nullopt;
}

std::uint64_t DockSerial::next() {
    static std::atomic<std::uint64_t> last{0};
    return ++last;
}

Result<void> PanelRegistry::add(PanelDef def) {
    if (!usable_id(def.id))
        return Error{"a panel's id is empty, too long or has a control character",
                     "Give it a short name such as \"hierarchy\"."};
    if (!is_valid_utf8(def.id))
        return Error{"a panel's id is not UTF-8", "Give it a short name such as \"hierarchy\"."};
    if (def.id.find_first_of("/%@") != std::string::npos)
        return Error{"a panel's id cannot have '/', '%' or '@': '" + def.id + "'",
                     "Those mark the parts of a node's id; separate words with '.' or '-', as in \"tools.bake\"."};
    if (find(def.id)) return Error{"there is already a panel '" + def.id + "'", "Give each panel an id of its own."};
    def.minWidth = std::clamp(def.minWidth, 0, 4096);
    def.minHeight = std::clamp(def.minHeight, 0, 4096);
    def.width = std::clamp(def.width, def.minWidth, 8192);
    def.height = std::clamp(def.height, def.minHeight, 8192);
    if (def.permanent) def.place = DockPlace::Centre;
    defs_.push_back(std::move(def));
    serial_.bump();
    return {};
}

Result<void> PanelRegistry::set(PanelDef def) {
    for (PanelDef& old : defs_) {
        if (old.id != def.id) continue;
        def.minWidth = std::clamp(def.minWidth, 0, 4096);
        def.minHeight = std::clamp(def.minHeight, 0, 4096);
        def.width = std::clamp(def.width, def.minWidth, 8192);
        def.height = std::clamp(def.height, def.minHeight, 8192);
        if (def.permanent) def.place = DockPlace::Centre;
        old = std::move(def);
        serial_.bump();
        return {};
    }
    return add(std::move(def));
}

void PanelRegistry::remove(std::string_view id) {
    if (std::erase_if(defs_, [&](const PanelDef& def) { return def.id == id; })) serial_.bump();
}

const PanelDef* PanelRegistry::find(std::string_view id) const {
    for (const PanelDef& def : defs_)
        if (def.id == id) return &def;
    return nullptr;
}

DockLayout::DockLayout() : windows_(1) {
    DockNode& root = windows_.front().root;
    root.centre = true;
    root.place = DockPlace::Centre;
    root.id = nextId_++;
}

DockLayout DockLayout::standard(const PanelRegistry& panels,
                                const std::vector<std::pair<std::string, bool>>* switches) {
    DockLayout out;
    for (const PanelDef& def : panels.all()) {
        bool open = def.openByDefault;
        if (switches && !def.perFile)  // one per file needs a file to open
            for (const auto& [id, on] : *switches)
                if (id == def.id) open = on;
        if (open || def.permanent) out.place(panels, {def.id, {}, {}, 0}, def.place);
    }
    return out;
}

void DockLayout::adopt(std::vector<DockWindow> windows, const PanelRegistry& panels) {
    if (windows.empty()) windows.emplace_back();
    std::set<std::pair<std::string, std::string>> seen;
    std::size_t total = 0;
    bool centre = false;
    for (std::size_t w = 0; w < windows.size(); ++w) {
        DockWindow& window = windows[w];
        window.scale =
            std::isfinite(window.scale) && window.scale > 0.0f ? std::clamp(window.scale, 0.25f, 8.0f) : 1.0f;
        limit_depth(window.root, 0);
        const auto repair = [&](auto&& self, DockNode& n) -> void {
            n.size = sane_size(n.size);
            if (n.kind != Kind::Group) {
                n.tabs.clear();
                n.centre = false;
                for (DockNode& child : n.children) self(self, child);
                return;
            }
            n.children.clear();
            n.centre = n.centre && w == 0 && !centre;
            centre = centre || n.centre;
            const bool inRange = n.active >= 0 && std::size_t(n.active) < n.tabs.size();
            const std::string front = inRange ? n.tabs[std::size_t(n.active)].panel : std::string();
            const std::string frontFile = inRange ? n.tabs[std::size_t(n.active)].file : std::string();
            std::vector<PanelTab> kept;
            for (PanelTab& tab : n.tabs) {
                if (!usable_id(tab.panel) || tab.file.size() > kMaxPanelFileBytes || total >= kMaxDockPanels) continue;
                const PanelDef* def = panels.find(tab.panel);
                if (def && !def->perFile) tab.file.clear();
                if (!seen.insert({tab.panel, tab.file}).second) continue;
                ++total;
                kept.push_back(std::move(tab));
            }
            n.tabs = std::move(kept);
            const int at = tab_index(n, front, frontFile);
            n.active = at >= 0 ? at : 0;
        };
        repair(repair, window.root);
    }
    windows_ = std::move(windows);
    for (DockWindow& window : windows_) window.id = 0;
    number_windows();
    maximized_.clear();
    for (DockWindow& window : windows_) {
        tidy_node(window.root);
        nextId_ = renumber(window.root, nextId_);
    }
    if (!centre) {
        DockNode node;
        node.centre = true;
        node.place = DockPlace::Centre;
        node.id = nextId_++;
        DockNode& root = windows_.front().root;
        if (root.kind == Kind::Group && root.tabs.empty())
            root = std::move(node);
        else
            add_at_edge(root, Kind::Row, true, std::move(node), nextId_);
    }
    // The windows past the limit and the groups past it: their panels come to the centre.
    while (windows_.size() > kMaxDockWindows) {
        std::vector<PanelTab> tabs;
        bool unused = false;
        gather_tabs(windows_.back().root, tabs, unused);
        windows_.pop_back();
        DockNode& to = centre_group();
        for (PanelTab& tab : tabs) to.tabs.push_back(std::move(tab));
    }
    for (DockWindow& window : windows_) {
        if (group_count(window.root) <= kMaxDockGroups) continue;
        std::vector<PanelTab> tabs;
        std::size_t kept = 0;
        each_group(window.root, [&](DockNode& g) {
            if (g.centre || ++kept < kMaxDockGroups) return;
            for (PanelTab& tab : g.tabs) tabs.push_back(std::move(tab));
            g.tabs.clear();
        });
        tidy_node(window.root);
        DockNode& to = centre_group();
        for (PanelTab& tab : tabs) to.tabs.push_back(std::move(tab));
    }
    // The panels that never close are in the centre, first.
    for (const PanelDef& def : panels.all()) {
        if (!def.permanent) continue;
        PanelTab tab{def.id, {}, {}, 0};
        if (DockNode* at = mutable_group_of(def.id, {})) {
            if (at->centre) continue;
            const int i = tab_index(*at, def.id, {});
            tab = std::move(at->tabs[std::size_t(i)]);
            at->tabs.erase(at->tabs.begin() + i);
            forget_tab(*at, i);
        }
        DockNode& to = centre_group();
        to.tabs.insert(to.tabs.begin(), std::move(tab));
        if (to.tabs.size() > 1) ++to.active;
    }
    tidy();
    changed();
}

// The main window is 0; another one keeps its number, or gets one that was never given.
void DockLayout::number_windows() {
    windows_.front().id = 0;
    for (std::size_t w = 1; w < windows_.size(); ++w)
        if (windows_[w].id == 0) windows_[w].id = nextWindow_++;
}

void DockLayout::fold_windows(const PanelRegistry& panels) {
    if (windows_.size() < 2) return;
    std::erase_if(maximized_, [&](const PanelTab& one) { return window_of(one.panel, one.file) != 0; });
    std::vector<PanelTab> tabs;
    bool unused = false;
    for (std::size_t w = 1; w < windows_.size(); ++w) gather_tabs(windows_[w].root, tabs, unused);
    windows_.resize(1);
    for (PanelTab& tab : tabs) {
        const PanelDef* def = panels.find(tab.panel);
        place(panels, std::move(tab), def ? def->place : DockPlace::Right);
    }
    changed();
}

const DockNode* DockLayout::group_of(std::string_view panel, std::string_view file) const {
    const DockNode* found = nullptr;
    for (const DockWindow& window : windows_)
        each_group(window.root, [&](const DockNode& g) {
            if (!found && tab_index(g, panel, file) >= 0) found = &g;
        });
    return found;
}

DockNode* DockLayout::mutable_group_of(std::string_view panel, std::string_view file) {
    return const_cast<DockNode*>(group_of(panel, file));
}

bool DockLayout::contains(std::string_view panel, std::string_view file) const { return group_of(panel, file); }

DockNode* DockLayout::mutable_node(std::uint32_t id) {
    for (DockWindow& window : windows_)
        if (DockNode* found = find_node(window.root, id)) return found;
    return nullptr;
}

const DockNode* DockLayout::node(std::uint32_t id) const { return const_cast<DockLayout*>(this)->mutable_node(id); }

DockNode& DockLayout::centre_group() {
    DockNode* found = nullptr;
    each_group(windows_.front().root, [&](DockNode& g) {
        if (g.centre) found = &g;
    });
    return found ? *found : windows_.front().root;  // there is always one
}

std::vector<const PanelTab*> DockLayout::tabs() const {
    std::vector<const PanelTab*> out;
    for (const DockWindow& window : windows_)
        each_group(window.root, [&](const DockNode& g) {
            for (const PanelTab& tab : g.tabs) out.push_back(&tab);
        });
    return out;
}

void DockLayout::place(const PanelRegistry& panels, PanelTab tab, DockPlace where) {
    DockNode& root = windows_.front().root;
    const PanelDef* def = panels.find(tab.panel);
    DockNode* at = nullptr;
    each_group(root, [&](DockNode& g) {
        if (!at && !g.centre && g.place == where) at = &g;
    });
    if (where == DockPlace::Centre) at = &centre_group();
    if (at) {
        at->tabs.push_back(std::move(tab));
        return;
    }
    if (group_count(root) >= kMaxDockGroups || depth_of(root, centre_group().id) >= kMaxDockDepth - 2) {
        centre_group().tabs.push_back(std::move(tab));
        return;
    }
    DockNode group;
    group.id = nextId_++;
    group.place = where;
    const int width = def ? def->width : kDefaultLength[0];
    const int height = def ? def->height : kDefaultLength[1];
    group.tabs.push_back(std::move(tab));
    switch (where) {
        case DockPlace::Left:
        case DockPlace::Right:
            group.size = float(width);
            add_at_edge(root, Kind::Row, where == DockPlace::Left, std::move(group), nextId_);
            break;
        case DockPlace::Bottom:
            group.size = float(height);
            add_beside(root, centre_group().id, Kind::Column, false, std::move(group), nextId_);
            break;
        case DockPlace::BesideCentre:
            group.size = float(width);
            add_beside(root, centre_group().id, Kind::Row, true, std::move(group), nextId_);
            break;
        case DockPlace::RightLower: {
            DockNode* right = nullptr;
            each_group(root, [&](DockNode& g) {
                if (!right && !g.centre && g.place == DockPlace::Right) right = &g;
            });
            if (!right) {
                group.size = float(width);
                add_at_edge(root, Kind::Row, false, std::move(group), nextId_);
                break;
            }
            add_beside(root, right->id, Kind::Column, false, std::move(group), nextId_);
            break;
        }
        case DockPlace::Centre: break;
    }
}

void DockLayout::tidy() {
    for (DockWindow& window : windows_) tidy_node(window.root);
    // Another window with nothing in it goes; the main one stays.
    for (std::size_t w = windows_.size(); w-- > 1;) {
        const DockNode& root = windows_[w].root;
        if (root.kind == Kind::Group && root.tabs.empty())
            windows_.erase(windows_.begin() + static_cast<std::ptrdiff_t>(w));
    }
}

const DockWindow* DockLayout::window(std::uint32_t id) const {
    for (const DockWindow& window : windows_)
        if (window.id == id) return &window;
    return nullptr;
}

std::uint32_t DockLayout::window_of(std::string_view panel, std::string_view file) const {
    for (const DockWindow& window : windows_) {
        bool found = false;
        each_group(window.root, [&](const DockNode& g) { found = found || tab_index(g, panel, file) >= 0; });
        if (found) return window.id;
    }
    return 0;
}

bool DockLayout::shown_in(std::string_view panel, std::string_view file, std::uint32_t window) {
    for (Shown& s : shownIn_)
        if (s.panel == panel && s.file == file) return std::exchange(s.window, window) != window;
    shownIn_.push_back({std::string(panel), std::string(file), window});
    return false;
}

std::uint32_t DockLayout::float_panel(const PanelRegistry& panels, std::string_view panel, std::string_view file,
                                      const DockWindow& placement) {
    const std::string id(panel), name(file);  // the arguments may point into the layout
    const PanelDef* def = panels.find(id);
    DockNode* source = mutable_group_of(id, name);
    if (!source || (def && def->permanent)) return 0;
    const std::uint32_t from = window_of(id, name);
    if (from != 0) {
        const DockNode& root = window(from)->root;
        if (root.kind == Kind::Group && root.tabs.size() == 1) {
            place_window(from, placement);
            activate(id, name);
            return from;
        }
    }
    if (windows_.size() >= kMaxDockWindows) return 0;
    const int at = tab_index(*source, id, name);
    not_maximized(id, name);
    PanelTab tab = std::move(source->tabs[std::size_t(at)]);
    source->tabs.erase(source->tabs.begin() + at);
    forget_tab(*source, at);
    DockWindow next;
    next.root.id = nextId_++;
    next.root.tabs.push_back(std::move(tab));
    next.id = nextWindow_++;
    const std::uint32_t made = next.id;
    windows_.push_back(std::move(next));
    place_window(made, placement);
    tidy();
    ++revision_;
    activate(id, name);
    return made;
}

bool DockLayout::join(const PanelRegistry& panels, std::string_view panel, std::string_view file) {
    const std::string id(panel), name(file);
    if (window_of(id, name) == 0) return false;
    DockNode* source = mutable_group_of(id, name);
    const int at = tab_index(*source, id, name);
    not_maximized(id, name);
    PanelTab tab = std::move(source->tabs[std::size_t(at)]);
    source->tabs.erase(source->tabs.begin() + at);
    forget_tab(*source, at);
    const PanelDef* def = panels.find(id);
    place(panels, std::move(tab), def ? def->place : DockPlace::Right);
    tidy();
    ++revision_;
    activate(id, name);
    return true;
}

bool DockLayout::place_window(std::uint32_t id, const DockWindow& placement) {
    for (DockWindow& window : windows_) {
        if (window.id != id) continue;
        const int width = std::max(placement.width, 0), height = std::max(placement.height, 0);
        const float scale =
            std::isfinite(placement.scale) && placement.scale > 0.0f ? std::clamp(placement.scale, 0.25f, 8.0f) : 1.0f;
        if (window.monitor == placement.monitor && window.x == placement.x && window.y == placement.y &&
            window.width == width && window.height == height && std::fabs(window.scale - scale) <= 1e-3f)
            return false;
        window.monitor = placement.monitor.substr(0, 256);
        window.x = placement.x;
        window.y = placement.y;
        window.width = width;
        window.height = height;
        window.scale = scale;
        ++revision_;
        return true;
    }
    return false;
}

std::vector<PanelTab> DockLayout::close_window(const PanelRegistry& panels, std::uint32_t id) {
    std::vector<PanelTab> refused;
    if (id == 0 || !window(id)) return refused;
    std::vector<std::pair<std::string, std::string>> open;
    each_group(window(id)->root, [&](const DockNode& g) {
        for (const PanelTab& tab : g.tabs) open.emplace_back(tab.panel, tab.file);
    });
    for (const auto& [panel, file] : open)
        if (close(panels, panel, file) == DockClose::Refused) refused.push_back({panel, file, {}, 0});
    return refused;
}

std::vector<PanelTab> DockLayout::unsaved(const PanelRegistry& panels) const {
    std::vector<PanelTab> out;
    for (const PanelTab* tab : tabs()) {
        const PanelDef* def = panels.find(tab->panel);
        if (def && def->canClose && !def->canClose(tab->file)) out.push_back({tab->panel, tab->file, {}, 0});
    }
    return out;
}

bool DockLayout::open(const PanelRegistry& panels, std::string_view panel, std::string_view file) {
    const PanelDef* def = panels.find(panel);
    if (!def || file.size() > kMaxPanelFileBytes) return false;
    if (!def->perFile) file = {};
    if (!contains(panel, file)) {
        if (tabs().size() >= kMaxDockPanels) return false;
        place(panels, {std::string(panel), std::string(file), {}, 0}, def->place);
        changed();
    }
    activate(panel, file);
    return true;
}

DockClose DockLayout::close(const PanelRegistry& panels, std::string_view panel, std::string_view file, bool force) {
    if (!contains(panel, file)) return DockClose::NotOpen;
    const std::string id(panel), name(file);  // the arguments may point into the layout
    const PanelDef* def = panels.find(id);
    if (def && def->permanent) return DockClose::Permanent;
    if (!force && def && def->canClose) {
        const auto ask = def->canClose;
        if (!ask(name)) return DockClose::Refused;
    }
    DockNode* group = mutable_group_of(id, name);
    if (!group) return DockClose::NotOpen;
    const int at = tab_index(*group, id, name);
    not_maximized(id, name);
    group->tabs.erase(group->tabs.begin() + at);
    forget_tab(*group, at);
    tidy();
    changed();
    // Last, so that what it does sees the layout without the panel.
    def = panels.find(id);
    if (def && def->onClose) {
        const auto done = def->onClose;
        done(name);
    }
    return DockClose::Closed;
}

bool DockLayout::activate(std::string_view panel, std::string_view file) {
    DockNode* group = mutable_group_of(panel, file);
    if (!group) return false;
    const int at = tab_index(*group, panel, file);
    if (group->active != at) {
        group->active = at;
        changed();
    }
    group->tabs[std::size_t(at)].stamp = ++stamp_;
    const std::uint32_t here = window_of(panel, file);
    std::erase_if(maximized_,
                  [&](const PanelTab& one) { return !one.is(panel, file) && window_of(one.panel, one.file) == here; });
    serial_.bump();  // the stamp says which tab of a joined group is in front
    return true;
}

bool DockLayout::move(const PanelRegistry& panels, std::string_view panel, std::string_view file,
                      const DockTarget& to) {
    const std::string id(panel), name(file);
    DockNode* source = mutable_group_of(id, name);
    const PanelDef* def = panels.find(id);
    if (!source || (def && def->permanent)) return false;
    DockNode* target = nullptr;
    std::uint32_t into = to.window;  // the window the panel goes to
    if (to.group != 0) {
        target = mutable_node(to.group);
        if (!target || target->kind != Kind::Group) return false;
        for (DockWindow& window : windows_)
            if (find_node(window.root, to.group)) into = window.id;
    } else if (to.zone == DockZone::Into || !window(into)) {
        return false;
    }
    DockNode& root = const_cast<DockNode&>(window(into)->root);
    const bool across = to.zone == DockZone::Left || to.zone == DockZone::Right;
    const Kind direction = across ? Kind::Row : Kind::Column;
    const int from = tab_index(*source, id, name);
    if (target == source && to.zone == DockZone::Into) {
        const int count = int(source->tabs.size());
        int index = to.index < 0 || to.index > count ? count : to.index;
        if (index > from) --index;
        if (index == from) return false;
        PanelTab tab = std::move(source->tabs[std::size_t(from)]);
        source->tabs.erase(source->tabs.begin() + from);
        source->tabs.insert(source->tabs.begin() + index, std::move(tab));
        source->active = index;
        changed();
        not_maximized(id, name);
        activate(id, name);
        return true;
    }
    if (target == source && source->tabs.size() == 1 && !source->centre) return false;
    if (to.zone != DockZone::Into) {
        if (group_count(root) >= kMaxDockGroups) return false;
        if (target && depth_of(root, target->id) + 1 >= kMaxDockDepth) return false;
        // At an edge of the dock a tree of the other direction goes one split further in, all of it.
        if (!target && root.kind != direction && height_of(root) + 1 >= kMaxDockDepth) return false;
    }
    not_maximized(id, name);  // it is shown where it goes
    PanelTab tab = std::move(source->tabs[std::size_t(from)]);
    source->tabs.erase(source->tabs.begin() + from);
    forget_tab(*source, from);
    if (to.zone == DockZone::Into) {
        const int count = int(target->tabs.size());
        const int index = to.index < 0 || to.index > count ? count : to.index;
        target->tabs.insert(target->tabs.begin() + index, std::move(tab));
        target->active = index;
    } else {
        const bool before = to.zone == DockZone::Left || to.zone == DockZone::Top;
        DockNode group;
        group.id = nextId_++;
        group.size = float(across ? (def ? def->width : kDefaultLength[0]) : (def ? def->height : kDefaultLength[1]));
        group.tabs.push_back(std::move(tab));
        if (target) {
            group.place = target->centre ? (to.zone == DockZone::Bottom ? DockPlace::Bottom : DockPlace::BesideCentre)
                                         : target->place;
            add_beside(root, target->id, direction, before, std::move(group), nextId_);
        } else {
            group.place = across ? (before ? DockPlace::Left : DockPlace::Right) : DockPlace::Bottom;
            add_at_edge(root, direction, before, std::move(group), nextId_);
        }
    }
    tidy();
    changed();
    activate(id, name);
    return true;
}

bool DockLayout::set_sizes(const std::vector<std::pair<std::uint32_t, float>>& sizes) {
    bool any = false;
    for (const auto& [id, size] : sizes) {
        DockNode* n = mutable_node(id);
        const float value = sane_size(size);
        if (!n || n->size == value) continue;
        n->size = value;
        any = true;
    }
    if (any) changed();
    return any;
}

void DockLayout::replace(const PanelRegistry& panels, DockLayout next) {
    std::vector<std::pair<std::string, std::string>> gone, both;  // both: open now and in `next`
    std::vector<PanelTab> stay, now;
    for (const PanelTab* tab : tabs()) now.push_back(*tab);  // copies: canClose is the host's and may change the layout
    for (PanelTab& tab : now) {
        const PanelDef* def = panels.find(tab.panel);
        if (DockNode* kept = next.mutable_group_of(tab.panel, tab.file)) {
            kept->tabs[std::size_t(tab_index(*kept, tab.panel, tab.file))].stamp = tab.stamp;
            both.emplace_back(tab.panel, tab.file);
            continue;
        }
        // A panel the registry does not have now is not the business of a reset or of another layout.
        bool keep = !def;
        if (def && def->canClose) {
            const auto ask = def->canClose;
            keep = !ask(tab.file);
        }
        if (keep)
            stay.push_back(std::move(tab));
        else
            gone.emplace_back(tab.panel, tab.file);
    }
    // What the host closed while it was asked about is closed already, with its side effects: not put back, not twice.
    std::erase_if(stay, [&](const PanelTab& tab) { return !contains(tab.panel, tab.file); });
    std::erase_if(gone, [&](const auto& one) { return !contains(one.first, one.second); });
    for (const auto& [panel, file] : both) {
        const PanelDef* def = panels.find(panel);
        if (contains(panel, file) || (def && def->permanent)) continue;
        DockNode* group = next.mutable_group_of(panel, file);
        const int at = group ? tab_index(*group, panel, file) : -1;
        if (at < 0) continue;
        group->tabs.erase(group->tabs.begin() + at);
        forget_tab(*group, at);
        next.tidy();
    }
    for (PanelTab& tab : stay) {
        const PanelDef* def = panels.find(tab.panel);
        next.place(panels, std::move(tab), def ? def->place : DockPlace::Right);
    }
    // The other windows of the new layout take the numbers of the ones there are, so a host keeps them open.
    for (std::size_t w = 0; w < next.windows_.size(); ++w)
        next.windows_[w].id = w < windows_.size() ? windows_[w].id : 0;
    windows_ = std::move(next.windows_);
    number_windows();
    for (DockWindow& window : windows_) nextId_ = renumber(window.root, nextId_);
    maximized_.clear();
    changed();
    for (const auto& [panel, file] : gone) {
        const PanelDef* def = panels.find(panel);
        if (def && def->onClose && !contains(panel, file)) {
            const auto done = def->onClose;
            done(file);
        }
    }
}

bool DockLayout::maximize(std::string_view panel, std::string_view file) {
    const std::string id(panel), name(file);
    if (!activate(id, name)) return false;
    if (!maximized(window_of(id, name))) maximized_.push_back({id, name, {}, 0});  // activate left only this one
    serial_.bump();
    return true;
}

void DockLayout::restore(std::uint32_t window) {
    if (std::erase_if(maximized_, [&](const PanelTab& one) { return window_of(one.panel, one.file) == window; }) > 0)
        serial_.bump();
}

std::optional<PanelTab> DockLayout::maximized(std::uint32_t window) const {
    for (const PanelTab& one : maximized_)
        if (window_of(one.panel, one.file) == window) return one;
    return std::nullopt;
}

void DockLayout::not_maximized(std::string_view panel, std::string_view file) {
    std::erase_if(maximized_, [&](const PanelTab& one) { return one.is(panel, file); });
}

bool operator==(const DockLayout& a, const DockLayout& b) {
    if (a.windows().size() != b.windows().size()) return false;
    for (std::size_t i = 0; i < a.windows().size(); ++i) {
        const DockWindow &x = a.windows()[i], &y = b.windows()[i];
        if (x.monitor != y.monitor || x.x != y.x || x.y != y.y || x.width != y.width || x.height != y.height ||
            std::fabs(x.scale - y.scale) > 1e-3f || !same_node(x.root, y.root))
            return false;
    }
    return true;
}

// ---- Where everything stands -----------------------------------------------------------------------------------------
namespace {

// The tree as it will be shown: what cannot be seen is left out, and groups that do not fit are joined.
struct Work {
    Kind kind = Kind::Group;
    std::uint32_t id = 0, slot = 0;
    float size = 0.0f;
    std::vector<Work> children;
    std::vector<const PanelTab*> tabs;
    const PanelTab* front = nullptr;
    bool centre = false;
};

struct Solver {
    const PanelRegistry& panels;
    const DockMetrics& metrics;
    float scale;
    int handle, strip;

    int pixels(float logical) const { return px(logical, scale); }

    int min_of(const Work& n, int axis) const {
        if (n.kind == Kind::Group) {
            int out = n.centre ? pixels(kCentreMin[axis]) : 0;
            for (const PanelTab* tab : n.tabs) {
                const PanelDef& def = *panels.find(tab->panel);
                const int least = pixels(float(axis == 0 ? def.minWidth : def.minHeight));
                out = std::max(out, least + (axis == 1 ? strip : 0));
            }
            return out;
        }
        const bool along = (n.kind == Kind::Row) == (axis == 0);
        int out = along ? handle * int(n.children.size() - 1) : 0;
        for (const Work& child : n.children)
            out = along ? out + min_of(child, axis) : std::max(out, min_of(child, axis));
        return out;
    }

    static bool centred(const Work& n) {
        if (n.kind == Kind::Group) return n.centre;
        return std::any_of(n.children.begin(), n.children.end(), [](const Work& c) { return centred(c); });
    }

    // The length the part with the centre wants to keep while the sides have some to give.
    int comfort_of(const Work& n, int axis) const {
        if (!centred(n)) return min_of(n, axis);
        if (n.kind == Kind::Group) return std::max(min_of(n, axis), pixels(kCentreComfort[axis]));
        const bool along = (n.kind == Kind::Row) == (axis == 0);
        int out = along ? handle * int(n.children.size() - 1) : 0;
        for (const Work& child : n.children)
            out = along ? out + comfort_of(child, axis) : std::max(out, comfort_of(child, axis));
        return out;
    }

    // What a node asks for when the layout says nothing.
    int default_of(const Work& n, int axis) const {
        if (n.kind == Kind::Group) {
            if (n.tabs.empty()) return pixels(float(kDefaultLength[axis]));
            const PanelDef& def = *panels.find(n.tabs.front()->panel);
            return pixels(float(axis == 0 ? def.width : def.height));
        }
        const bool along = (n.kind == Kind::Row) == (axis == 0);
        int out = 0;
        for (const Work& child : n.children)
            out = along ? out + default_of(child, axis) : std::max(out, default_of(child, axis));
        return out;
    }

    void place(const Work& n, DockRect rect, DockShown& out) const {
        out.kind = n.kind;
        out.id = n.id;
        out.slot = n.slot;
        out.rect = rect;
        out.centre = n.centre;
        if (n.kind == Kind::Group) {
            out.tabs = n.tabs;
            for (std::size_t i = 0; i < n.tabs.size(); ++i)
                if (n.tabs[i] == n.front) out.active = int(i);
            return;
        }
        const int axis = n.kind == Kind::Row ? 0 : 1;
        const std::size_t count = n.children.size();
        std::vector<int> length(count, 0), pref(count, 0);
        out.mins.resize(count);
        long long sumMin = 0;
        for (std::size_t i = 0; i < count; ++i) {
            const Work& child = n.children[i];
            out.mins[i] = min_of(child, axis);
            sumMin += out.mins[i];
            const int asked = child.size > 0.0f ? pixels(child.size) : default_of(child, axis);
            pref[i] = std::max(asked, out.mins[i]);
            if (out.flex < 0 && centred(child)) out.flex = int(i);
        }
        out.prefs = pref;
        if (out.flex >= 0) out.comfort = comfort_of(n.children[std::size_t(out.flex)], axis);
        const int total = axis == 0 ? rect.width : rect.height;
        const int avail = std::max(0, total - handle * int(count - 1));
        // Parts of `whole` in proportion to `weight`, which add up to it exactly.
        const auto share = [&](long long whole, const std::vector<int>& weight, const std::vector<char>& in) {
            long long sum = 0, before = 0;
            for (std::size_t i = 0; i < count; ++i) sum += in[i] ? weight[i] : 0;
            std::vector<int> parts(count, 0);
            for (std::size_t i = 0; i < count && sum > 0; ++i) {
                if (!in[i]) continue;
                const long long from = whole * before / sum;
                before += weight[i];
                parts[i] = int(whole * before / sum - from);
            }
            return parts;
        };
        if (sumMin >= avail) {  // a window too small for anything: every part gets its share of too little
            length = share(avail, out.mins, std::vector<char>(count, 1));
            out.squeezed = true;
        } else if (out.flex >= 0) {
            const std::size_t flex = std::size_t(out.flex);
            long long sumPref = 0, slack = 0;
            std::vector<char> others(count, 1);
            others[flex] = 0;
            std::vector<int> spare(count, 0);
            for (std::size_t i = 0; i < count; ++i) {
                if (i == flex) continue;
                sumPref += pref[i];
                spare[i] = pref[i] - out.mins[i];
                slack += spare[i];
            }
            const long long take = std::clamp((long long)out.comfort - (avail - sumPref), 0LL, slack);
            const std::vector<int> taken = share(take, spare, others);
            long long used = 0;
            for (std::size_t i = 0; i < count; ++i) {
                if (i == flex) continue;
                length[i] = pref[i] - taken[i];
                used += length[i];
            }
            length[flex] = int(std::max<long long>(0, avail - used));
            out.squeezed = take > 0;
        } else {
            // In proportion to what each asks for; whoever would go under its minimum keeps it, and the rest share.
            std::vector<char> open(count, 1);
            long long rest = avail;
            for (bool again = true; again;) {
                again = false;
                long long sum = 0;
                for (std::size_t i = 0; i < count; ++i) sum += open[i] ? pref[i] : 0;
                for (std::size_t i = 0; i < count && sum > 0; ++i) {
                    if (!open[i] || rest * pref[i] / sum >= out.mins[i]) continue;
                    open[i] = 0;
                    length[i] = out.mins[i];
                    rest -= out.mins[i];
                    again = true;
                    break;
                }
            }
            const std::vector<int> parts = share(std::max(0LL, rest), pref, open);
            for (std::size_t i = 0; i < count; ++i)
                if (open[i]) length[i] = parts[i];
        }
        for (std::size_t i = 0; i < count; ++i)
            if (int(i) != out.flex && length[i] < pref[i]) out.squeezed = true;
        out.children.resize(count);
        int at = axis == 0 ? rect.x : rect.y;
        const int end = at + total;
        for (std::size_t i = 0; i < count; ++i) {
            DockRect r = rect;
            const int start = std::min(at, end);
            const int size = std::clamp(length[i], 0, end - start);
            if (axis == 0) {
                r.x = start;
                r.width = size;
            } else {
                r.y = start;
                r.height = size;
            }
            place(n.children[i], r, out.children[i]);
            at += length[i] + handle;
        }
    }
};

std::optional<Work> shown_tree(const DockNode& n, const PanelRegistry& panels) {
    Work out;
    out.kind = n.kind;
    out.id = out.slot = n.id;
    out.size = n.size;
    out.centre = n.centre;
    if (n.kind == Kind::Group) {
        for (std::size_t i = 0; i < n.tabs.size(); ++i) {
            if (!panels.find(n.tabs[i].panel)) continue;
            out.tabs.push_back(&n.tabs[i]);
            if (int(i) == n.active) out.front = &n.tabs[i];
        }
        if (out.tabs.empty() && !n.centre) return std::nullopt;
        if (!out.front && !out.tabs.empty())
            out.front = *std::max_element(out.tabs.begin(), out.tabs.end(),
                                          [](const PanelTab* a, const PanelTab* b) { return a->stamp < b->stamp; });
        return out;
    }
    for (const DockNode& child : n.children) {
        std::optional<Work> work = shown_tree(child, panels);
        if (!work) continue;
        if (work->kind != n.kind) {
            out.children.push_back(std::move(*work));
            continue;
        }
        for (Work& inner : work->children) out.children.push_back(std::move(inner));
    }
    if (out.children.empty()) return std::nullopt;
    if (out.children.size() == 1) {
        Work only = std::move(out.children.front());
        only.slot = n.id;
        only.size = n.size;
        return only;
    }
    return out;
}

// Takes the group `id` out of the tree (its parent with one child left becomes that child).
bool take_group(Work& n, std::uint32_t id, Work& taken) {
    for (std::size_t i = 0; i < n.children.size(); ++i) {
        if (n.children[i].kind == Kind::Group && n.children[i].id == id) {
            taken = std::move(n.children[i]);
            n.children.erase(n.children.begin() + static_cast<std::ptrdiff_t>(i));
        } else if (!take_group(n.children[i], id, taken)) {
            continue;
        } else if (n.children[i].kind == n.kind) {
            std::vector<Work> inner = std::move(n.children[i].children);
            auto at = n.children.erase(n.children.begin() + static_cast<std::ptrdiff_t>(i));
            n.children.insert(at, std::make_move_iterator(inner.begin()), std::make_move_iterator(inner.end()));
        }
        if (n.children.size() == 1) {
            Work only = std::move(n.children.front());
            only.slot = n.slot;
            only.size = n.size;
            n = std::move(only);
        }
        return true;
    }
    return false;
}

Work* work_group(Work& n, std::uint32_t id) {
    if (n.kind == Kind::Group) return n.id == id ? &n : nullptr;
    for (Work& child : n.children)
        if (Work* found = work_group(child, id)) return found;
    return nullptr;
}

// `victim`'s tabs become tabs of the side group beside it, else of the centre.
void join(Work& root, std::uint32_t victim) {
    std::vector<const Work*> groups;
    const auto list = [&](auto&& self, const Work& n) -> void {
        if (n.kind == Kind::Group) groups.push_back(&n);
        for (const Work& child : n.children) self(self, child);
    };
    list(list, root);
    std::size_t at = 0;
    while (at < groups.size() && groups[at]->id != victim) ++at;
    std::uint32_t to = 0;
    for (std::size_t step = 1; step < groups.size() && to == 0; ++step) {
        if (step <= at && !groups[at - step]->centre)
            to = groups[at - step]->id;
        else if (at + step < groups.size() && !groups[at + step]->centre)
            to = groups[at + step]->id;
    }
    for (const Work* g : groups)
        if (to == 0 && g->centre) to = g->id;
    Work taken;
    if (!take_group(root, victim, taken)) return;
    Work* target = work_group(root, to);
    if (!target) return;
    for (const PanelTab* tab : taken.tabs) {
        target->tabs.push_back(tab);
        // The one seen last is in front of the joined group.
        if (!target->front || (taken.front == tab && tab->stamp > target->front->stamp)) target->front = tab;
    }
}

}  // namespace

DockShown solve_dock(const DockLayout& layout, const PanelRegistry& panels, const DockMetrics& metrics,
                     std::uint32_t window) {
    const float scale = std::isfinite(metrics.scale) && metrics.scale > 0.0f ? metrics.scale : 1.0f;
    const Solver solver{panels, metrics, scale, std::clamp(metrics.handle, 0, 256), std::clamp(metrics.strip, 0, 1024)};
    const DockRect whole{0, 0, std::clamp(metrics.width, 0, 1 << 20), std::clamp(metrics.height, 0, 1 << 20)};
    std::optional<Work> root;
    if (const auto alone = layout.maximized(window)) {
        if (const DockNode* group = layout.group_of(alone->panel, alone->file); group && panels.find(alone->panel)) {
            Work work;
            work.id = work.slot = group->id;
            work.centre = group->centre;
            for (const PanelTab& tab : group->tabs)
                if (tab.is(alone->panel, alone->file)) work.tabs.push_back(&tab);
            work.front = work.tabs.front();
            root = std::move(work);
        }
    }
    const DockWindow* of = layout.window(window);
    if (!root && of) root = shown_tree(of->root, panels);
    DockShown out;
    if (!root) return out;
    // While the minimum sizes do not fit, the side group whose going helps most becomes tabs of another.
    const auto over = [&](const Work& n) {
        return (long long)std::max(0, solver.min_of(n, 0) - whole.width) +
               std::max(0, solver.min_of(n, 1) - whole.height);
    };
    while (over(*root) > 0 && root->kind != Kind::Group) {
        std::vector<std::uint32_t> sides;
        const auto list = [&](auto&& self, const Work& n) -> void {
            if (n.kind == Kind::Group && !n.centre) sides.push_back(n.id);
            for (const Work& child : n.children) self(self, child);
        };
        list(list, *root);
        if (sides.empty()) break;
        long long best = -1;
        Work chosen;
        for (auto it = sides.rbegin(); it != sides.rend(); ++it) {
            Work trial = *root;
            join(trial, *it);
            const long long left = over(trial);
            if (best < 0 || left < best) {
                best = left;
                chosen = std::move(trial);
            }
            if (best == 0) break;
        }
        root = std::move(chosen);
    }
    solver.place(*root, whole, out);
    return out;
}

std::pair<int, int> move_handle(const DockShown& shown, std::size_t before, int delta) {
    if (before + 1 >= shown.children.size() || before + 1 >= shown.mins.size()) return {0, 0};
    const bool row = shown.kind == DockNode::Kind::Row;
    const DockRect &a = shown.children[before].rect, &b = shown.children[before + 1].rect;
    const int first = row ? a.width : a.height;
    const int second = row ? b.width : b.height;
    const int total = first + second;
    int least = shown.mins[before], leastAfter = shown.mins[before + 1];
    if (shown.flex == int(before)) least = std::max(least, shown.comfort);
    if (shown.flex == int(before + 1)) leastAfter = std::max(leastAfter, shown.comfort);
    least = std::min(least, first);
    const int most = std::max(least, total - std::min(leastAfter, second));
    const int length = int(std::clamp<long long>((long long)first + delta, least, most));
    return {length, total - length};
}

std::vector<std::pair<std::uint32_t, float>> handle_sizes(const DockShown& shown, std::size_t before,
                                                          std::pair<int, int> lengths, float scale) {
    std::vector<std::pair<std::uint32_t, float>> out;
    const std::size_t after = before + 1, count = shown.children.size();
    if (after >= count || shown.mins.size() < count || shown.prefs.size() < count || !(scale > 0.0f)) return out;
    const auto write = [&](std::size_t i, double pixels) {
        out.emplace_back(shown.children[i].slot, float(pixels / double(scale)));
    };
    const bool row = shown.kind == DockNode::Kind::Row;
    if (shown.flex >= 0) {  // the part with the centre takes what the others leave
        if (shown.squeezed) {
            // Everyone stands shorter than it asks for, and what is asked for is shared out again at each solve: the
            // sizes seen are what stays, or the handle would not be where the pointer left it.
            long long least = 0, whole = 0;
            for (std::size_t i = 0; i < count; ++i) {
                least += shown.mins[i];
                whole += row ? shown.children[i].rect.width : shown.children[i].rect.height;
            }
            if (least >= whole) return out;  // under every minimum: nothing to move
            for (std::size_t i = 0; i < count; ++i)
                if (i != before && i != after && int(i) != shown.flex)
                    write(i, row ? shown.children[i].rect.width : shown.children[i].rect.height);
        }
        if (shown.flex != int(before)) write(before, lengths.first);
        if (shown.flex != int(after)) write(after, lengths.second);
        return out;
    }
    // Without the centre the sizes are shares of the whole: the two divide what both asked for, so the others keep
    // theirs.
    const DockRect &a = shown.children[before].rect, &b = shown.children[after].rect;
    const int seen = (row ? a.width : a.height) + (row ? b.width : b.height);
    double unit = seen > 0 ? double(shown.prefs[before] + shown.prefs[after]) / seen : 0.0;
    if (!(unit > 0.0)) unit = 1.0;
    // A share under the minimum would be read as the minimum: then all are written larger, in the same proportions.
    const bool under = unit * lengths.first < shown.mins[before] || unit * lengths.second < shown.mins[after];
    const double grow = under ? 1.0 / unit : 1.0;
    for (std::size_t i = 0; i < count && under; ++i)
        if (i != before && i != after) write(i, shown.prefs[i] * grow);
    write(before, lengths.first * unit * grow);
    write(after, lengths.second * unit * grow);
    return out;
}

}  // namespace fa::toolui
