// The tree (fa/toolui/widgets/lists.h): the nodes that are open, laid out as the rows of a list. The flat list of them is
// made again only when the tree, what is open or the filter changes.
#include <algorithm>
#include <cmath>
#include <unordered_map>
#include <unordered_set>
#include <utility>

#include "clip.h"
#include "fa/core/strings.h"
#include "widgets/lists_core.h"
#include "widgets/widget.h"

namespace fa::toolui {

void OpenKeys::set(std::string_view key, bool open, bool startOpen) {
    if (open == startOpen) {
        const auto it = other_.find(key);
        if (it == other_.end()) return;
        other_.erase(it);
    } else if (!other_.emplace(key).second) {
        return;
    }
    ++revision_;
}

namespace lists {

namespace {

constexpr std::size_t kMaxTreeRows = std::size_t(1) << 21;  // rows of one tree
constexpr int kMaxTreeDepth = 256;                          // levels followed down
constexpr int kMaxIndent = 24;                              // levels that move a row to the right
constexpr std::size_t kMaxParents = 4096;                   // followed up to open them

bool holds(std::string_view text, std::string_view what) {
    const auto lower = [](char c) { return c >= 'A' && c <= 'Z' ? char(c - 'A' + 'a') : c; };
    const auto it = std::search(text.begin(), text.end(), what.begin(), what.end(),
                                [&](char a, char b) { return lower(a) == lower(b); });
    return it != text.end() || what.empty();
}

// The rows a tree shows.
class TreeRows : public ListModel {
public:
    struct Row {
        std::string key;
        int depth = 0;
        bool children = false, open = false;
    };
    const TreeModel* model = nullptr;
    std::vector<Row> rows;
    std::unordered_map<std::string, std::size_t> index;
    std::uint64_t built = 0;

    std::size_t count() const override { return rows.size(); }
    std::string key(std::size_t i) const override { return rows[i].key; }
    std::optional<std::size_t> index_of(std::string_view k) const override {
        const auto it = index.find(std::string(k));
        return it == index.end() ? std::nullopt : std::optional<std::size_t>(it->second);
    }
    std::string text(std::size_t i) const override { return model->text(rows[i].key); }
    std::optional<Icon> icon(std::size_t i) const override { return model->icon(rows[i].key); }
    bool can_rename(std::size_t i) const override { return model->can_rename(rows[i].key); }
    std::uint64_t revision() const override { return built; }

    // Every node in the order of the tree, each once: a key met again (a loop in the model) is left out. `enter` says
    // whether the children of a node are walked.
    template <class Enter>
    void walk(Enter&& enter) const {
        struct Pending {
            std::string key;
            int depth;
            std::size_t parent;
        };
        std::vector<Pending> stack;
        std::unordered_set<std::string> seen;
        const auto push = [&](std::string_view of, int depth, std::size_t parent) {
            const std::size_t n = std::min(model->child_count(of), kMaxTreeRows);
            for (std::size_t i = n; i-- > 0;) stack.push_back({model->child(of, i), depth, parent});
        };
        push("", 0, kMaxTreeRows);
        std::size_t at = 0;
        while (!stack.empty() && at < kMaxTreeRows) {
            Pending next = std::move(stack.back());
            stack.pop_back();
            if (next.key.empty() || !seen.insert(next.key).second) continue;
            if (enter(next.key, next.depth, next.parent) && next.depth < kMaxTreeDepth)
                push(next.key, next.depth + 1, at);
            ++at;
        }
    }

    void build(const OpenKeys& open, bool startOpen, const std::string& filter) {
        rows.clear();
        index.clear();
        ++built;
        if (!model) return;
        if (filter.empty()) {
            walk([&](const std::string& key, int depth, std::size_t) {
                const bool children = model->child_count(key) > 0;
                const bool isOpen = children && depth < kMaxTreeDepth && open.open(key, startOpen);
                rows.push_back({key, depth, children, isOpen});
                return isOpen;
            });
        } else {
            // What matches and the parents of what matches, all opened.
            std::vector<Row> all;
            std::vector<std::size_t> parents;
            std::vector<char> kept;
            walk([&](const std::string& key, int depth, std::size_t parent) {
                all.push_back({key, depth, false, false});
                parents.push_back(parent);
                kept.push_back(holds(model->text(key), filter) ? 1 : 0);
                return true;
            });
            for (std::size_t i = all.size(); i-- > 0;) {
                const std::size_t p = parents[i];
                if (kept[i] && p < all.size()) {
                    kept[p] = 1;
                    all[p].children = all[p].open = true;
                }
            }
            for (std::size_t i = 0; i < all.size(); ++i)
                if (kept[i]) rows.push_back(std::move(all[i]));
        }
        index.reserve(rows.size());
        for (std::size_t i = 0; i < rows.size(); ++i) index.emplace(rows[i].key, i);
    }
};

// Kept by the tree's id.
struct TreeState {
    TreeRows rows;
    OpenKeys own;
    std::uint64_t modelRevision = 0, openRevision = 0;
    const OpenKeys* open = nullptr;
    std::string filter;
    bool startOpen = false, built = false;
    // What the row check of the last build asks: kept here so that the check is one pointer (RowCheck).
    std::weak_ptr<const void> checkedLife;
    const TreeModel* checked = nullptr;
    bool filtered = false;
};

class TreeView : public View {
public:
    TreeView(Ui& ui, std::string_view key, ViewSpec spec, TreeState& tree, const TreeProps& props, ListResult& out)
        : View(ui, key, std::move(spec), &tree.rows, out), tree_(tree), props_(props),
          open_(props.open ? *props.open : tree.own) {
        rebuild();
    }

    // False: nothing changed.
    bool rebuild() {
        const std::uint64_t revision = props_.model ? props_.model->revision() : 0;
        if (tree_.built && tree_.rows.model == props_.model && tree_.modelRevision == revision &&
            tree_.open == &open_ && tree_.openRevision == open_.revision() && tree_.startOpen == props_.startOpen &&
            tree_.filter == props_.filter)
            return false;
        tree_.rows.model = props_.model;
        tree_.modelRevision = revision;
        tree_.open = &open_;
        tree_.openRevision = open_.revision();
        tree_.startOpen = props_.startOpen;
        tree_.filter = props_.filter;
        tree_.built = true;
        tree_.rows.build(open_, props_.startOpen, props_.filter);
        return true;
    }

private:
    bool refresh() override { return rebuild(); }

    // A tree has no count of its nodes: its revision() says it.
    Stamp source_stamp() const override { return {0, props_.model ? props_.model->revision() : 0}; }

    bool row_lost(std::size_t i) const override { return !props_.model->parent(tree_.rows.rows[i].key); }

    RowCheck row_check() override {
        if (!props_.model) return {};
        // tree_ is state of this view, which lives at least until the next build.
        tree_.checkedLife = props_.model->watch();
        tree_.checked = props_.model;
        tree_.filtered = !props_.filter.empty();
        const auto check = [tree = &tree_](std::string_view asked) -> std::optional<NoRow> {
            if (tree->checkedLife.expired()) return std::nullopt;  // nothing to ask
            const TreeModel* model = tree->checked;
            const TreeRows* rows = &tree->rows;
            const bool filtered = tree->filtered;
            std::string key(asked);
            std::vector<std::string> keys;  // for the suggestion, while they are few
            const bool hashed = asked.find('~') != std::string_view::npos;
            if (!model->parent(asked)) {
                bool found = false;
                rows->walk([&](const std::string& node, int, std::size_t) {
                    if (hashed && !found && row_node_key(node) == asked) {
                        found = true;
                        key = node;
                    }
                    if (keys.size() <= kMaxSuggested) keys.push_back(node);
                    return !found;
                });
                if (!found) {
                    NoRow none{"there is no node with the key '" + clipped(std::string(asked), 256) + "'", {}};
                    if (keys.size() <= kMaxSuggested)
                        none.suggestion = did_you_mean(clipped(std::string(asked), 256), keys);
                    return none;
                }
            }
            if (filtered && !rows->index_of(key))
                return NoRow{"the filter hides the node '" + clipped(key, 256) + "'", "Clear the filter first."};
            return std::nullopt;
        };
        static_assert(sizeof(check) <= sizeof(void*) && std::is_trivially_copyable_v<decltype(check)>);
        return check;
    }

    void open_parents(const std::string& key) {
        if (!props_.model) return;
        std::string at = key;
        for (std::size_t i = 0; i < kMaxParents; ++i) {
            std::optional<std::string> parent = props_.model->parent(at);
            if (!parent || parent->empty()) break;
            open_.set(*parent, true, props_.startOpen);
            at = std::move(*parent);
        }
    }

    // A row asked for, by the host or by the registry: its parents open first.
    void read_input() override {
        if (std::optional<std::string> asked = ui_.take_reveal(id_)) {
            *asked = whole_key(std::move(*asked));
            open_parents(*asked);
            mem_.reveal = std::move(asked);
        }
        const Response own = ui_.response(id_);
        if (own.setValue) {
            if (own.setValue->is_string()) open_parents(own.setValue->get<std::string>());
            if (own.setValue->is_array())
                for (const Json& item : *own.setValue)
                    if (item.is_string()) open_parents(item.get<std::string>());
        }
    }

    // The registry knows a row with a very long key by the key of its node: the whole tree is searched for it.
    std::string whole_key(std::string asked) const {
        if (!props_.model || asked.find('~') == std::string::npos || props_.model->parent(asked)) return asked;
        std::string found;
        tree_.rows.walk([&](const std::string& key, int, std::size_t) {
            if (found.empty() && row_node_key(key) == asked) found = key;
            return found.empty();
        });
        return found.empty() ? asked : found;
    }

    void toggle(const TreeRows::Row& row) {
        if (row.children && props_.filter.empty()) open_.set(row.key, !row.open, props_.startOpen);
    }

    bool key_input(const FieldInput& input) override {
        if (input.key != UiKey::Left && input.key != UiKey::Right) return false;
        const auto i = cursor_index();
        if (!i || input.modifiers != 0) return true;
        const TreeRows::Row& row = tree_.rows.rows[*i];
        if (input.key == UiKey::Left) {
            if (row.open && props_.filter.empty()) {
                toggle(row);
            } else if (const auto parent = props_.model->parent(row.key); parent && !parent->empty()) {
                if (const auto at = tree_.rows.index_of(*parent)) move(*at, 0);
            }
        } else if (row.children && !row.open) {
            toggle(row);
        } else if (row.open && *i + 1 < count() && tree_.rows.rows[*i + 1].depth > row.depth) {
            move(*i + 1, 0);
        }
        return true;
    }

    void row_input(std::size_t i, const Declared& declared) override {
        const Response twist = ui_.response(declared.id + "/twist");
        if (twist.clicked()) {
            out_.clicked = true;
            toggle(tree_.rows.rows[i]);
        }
    }

    float indent(int depth) const { return float(std::min(depth, kMaxIndent)) * ui_.theme().space(Space::X16); }

    void declare_row(std::size_t i, const std::string& nodeKey) override {
        const TreeRows::Row row = tree_.rows.rows[i];
        NodeDesc desc;
        const RowInfo info = row_desc(i, desc);
        if (row.children) desc.value = row.open;
        desc.layout.direction = Direction::Row;
        desc.layout.align = Align::Center;
        desc.layout.height = desc.layout.minHeight = float(line_size(i));
        desc.layout.paddingX = Space::X4;
        desc.layout.gap = Space::X6;
        ui_.open(nodeKey, desc);
        if (row.depth > 0) {
            NodeDesc guides;
            guides.decor.skin = Skin::Guides;
            // Less the gap that follows, so that the arrow starts a whole number of steps in.
            guides.layout.width = indent(row.depth) - ui_.theme().space(Space::X6);
            guides.layout.shrink = 0.0f;
            guides.layout.alignSelf = Align::Stretch;
            ui_.leaf("indent", guides);
        }
        NodeDesc twist;
        twist.layout.width = ui_.theme().space(Space::X16);
        twist.layout.shrink = 0.0f;
        twist.layout.alignSelf = Align::Stretch;
        if (row.children) {
            twist.kind = "twist";
            twist.role = Role::Button;
            twist.name = row.open ? Text("toolui.lists.close"_k) : Text("toolui.lists.open"_k);
            twist.decor.icon = row.open ? Icon::ChevronDown : Icon::ChevronRight;
            twist.decor.ink = ColorRole::TextDim;
            twist.input.click = true;
            twist.enabled = props_.filter.empty();
        }
        ui_.leaf("twist", twist);
        row_content(i, info);
        if (!changed()) row_tail(info);
        ui_.close();
    }

    Rect mark_of(const DropPlace& place) const override {
        Rect out = View::mark_of(place);
        if (const auto i = tree_.rows.index_of(place.key); i && place.side != DropSide::Into) {
            const float x = indent(tree_.rows.rows[*i].depth);
            out.x += x;
            out.w = std::max(0.0f, out.w - x);
        }
        return out;
    }

    // A closed node that something is held over opens.
    void held_over(const DropPlace& place) override {
        const auto i = place.side == DropSide::Into ? tree_.rows.index_of(place.key) : std::nullopt;
        if (!i || !tree_.rows.rows[*i].children || tree_.rows.rows[*i].open) {
            mem_.hover.clear();
            return;
        }
        const double now = ui_.now();
        if (mem_.hover != place.key) {
            mem_.hover = place.key;
            mem_.hoverSince = now;
        }
        const double left = kOpenSeconds - (now - mem_.hoverSince);
        if (left > 0.0) {
            ui_.wake_in(left);
            return;
        }
        open_.set(place.key, true, props_.startOpen);
        mem_.hover.clear();
        ui_.invalidate();
    }

    TreeState& tree_;
    const TreeProps& props_;
    OpenKeys& open_;
};

}  // namespace
}  // namespace lists

ListResult tree(Ui& ui, std::string_view key, const TreeProps& props) {
    ListResult out;
    lists::ViewSpec spec;
    spec.kind = "tree";
    spec.role = Role::Tree;
    spec.rowRole = Role::TreeItem;
    spec.selection = props.selection;
    spec.multiple = props.multiple;
    spec.renamable = props.renamable;
    spec.dropBetween = props.dropBetween;
    spec.dropInto = props.dropInto;
    spec.name = props.name;
    spec.placeholder = props.placeholder;
    spec.drag = &props.drag;
    spec.accept = &props.accept;
    spec.content = &props.content;
    spec.tail = &props.tail;
    spec.tooltip = props.tooltip;
    spec.reason = props.reason;
    spec.enabled = props.enabled;
    spec.shown = props.shown;
    spec.layout = props.layout;
    lists::TreeState& state = ui.state<lists::TreeState>(ui.child_id(key));
    lists::TreeView(ui, key, std::move(spec), state, props, out).run();
    return out;
}

}  // namespace fa::toolui
