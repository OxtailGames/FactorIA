// The tree (fa/toolui/widgets/lists.h): the nodes that are open, laid out as the rows of a list. The flat list of them is
// made again only when the tree, what is open or the filter changes.
#include <algorithm>
#include <cmath>
#include <memory>
#include <unordered_map>
#include <unordered_set>
#include <utility>

#include "clip.h"
#include "fa/core/jobs.h"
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

// A node of the list of them.
struct TreeRow {
    std::string key;
    int depth = 0;
    bool children = false, open = false;
};

// Every node in the order of the tree, each once: a key met again (a loop in the model) is left out. It can stop after
// any node and go on later; of a model that changed since, after recount().
class TreeWalk {
public:
    explicit TreeWalk(const TreeModel& model) : model_(&model) { push({}, 0, kMaxTreeRows); }

    // `once` takes a key and says whether it is new. `enter` takes a new node, how deep it is and the number (in the
    // order walked) of its parent, and says whether its children are walked. True: the walk is over.
    template <class Once, class Enter>
    bool step(Slice& slice, Once&& once, Enter&& enter) {
        while (!stack_.empty() && at_ < kMaxTreeRows) {
            Frame& top = stack_.back();
            if (top.next >= top.count) {
                stack_.pop_back();
                continue;
            }
            std::string key = model_->child(top.of, top.next++);
            const int depth = top.depth;
            const std::size_t parent = top.parent;
            if (!key.empty() && once(key)) {
                if (enter(key, depth, parent) && depth < kMaxTreeDepth) push(std::move(key), depth + 1, at_);
                ++at_;
            }
            if (!slice.more()) return false;
        }
        return true;
    }

    // The model changed: the nodes that left it are not asked about, and what is walked may lack some of the new ones.
    void recount() {
        for (Frame& frame : stack_)
            frame.count = !frame.of.empty() && !model_->parent(frame.of)
                              ? 0
                              : std::min(model_->child_count(frame.of), kMaxTreeRows);
    }

private:
    struct Frame {
        std::string of;
        std::size_t next = 0, count = 0;
        int depth = 0;
        std::size_t parent = 0;
    };
    void push(std::string of, int depth, std::size_t parent) {
        const std::size_t n = std::min(model_->child_count(of), kMaxTreeRows);
        if (n > 0) stack_.push_back({std::move(of), 0, n, depth, parent});
    }
    const TreeModel* model_;
    std::vector<Frame> stack_;
    std::size_t at_ = 0;
};

// The rows a tree shows. The list of a large one is made over several builds: the rows it had are shown until then (the
// first ones, when it had none), and are replaced whole.
class TreeRows : public ListModel {
public:
    using Row = TreeRow;
    using Index = std::unordered_map<std::string, std::size_t>;
    const TreeModel* model = nullptr;
    std::vector<Row> rows;
    Index index;
    std::uint64_t built = 0;

    std::size_t count() const override { return rows.size(); }
    std::string key(std::size_t i) const override { return rows[i].key; }
    std::optional<std::size_t> index_of(std::string_view k) const override {
        const auto it = index.find(std::string(k));
        return it == index.end() ? std::nullopt : std::optional<std::size_t>(it->second);
    }
    // While the old rows are shown, one of a node that left the model is not asked about.
    bool gone(std::size_t i) const { return shows_old() && !model->parent(rows[i].key); }
    std::string text(std::size_t i) const override { return gone(i) ? std::string() : model->text(rows[i].key); }
    std::string edit_text(std::size_t i) const override {
        return gone(i) ? std::string() : model->edit_text(rows[i].key);
    }
    std::string tip(std::size_t i) const override { return gone(i) ? std::string() : model->tip(rows[i].key); }
    std::optional<Icon> icon(std::size_t i) const override { return gone(i) ? std::nullopt : model->icon(rows[i].key); }
    bool can_rename(std::size_t i) const override { return !gone(i) && model->can_rename(rows[i].key); }
    std::uint64_t revision() const override { return built; }

    // The whole walk at once, for what asks about one node.
    template <class Enter>
    void walk(Enter&& enter) const {
        std::unordered_set<std::string> seen;
        Slice all = Slice::whole();
        TreeWalk(*model).step(all, [&](const std::string& key) { return seen.insert(key).second; }, enter);
    }

    bool building() const { return job_ != nullptr; }
    bool shows_old() const { return job_ && (!job_->first || job_->stale); }

    // Starts the list again. `another`: what there is now is of another model and is not shown meanwhile.
    void start(const OpenKeys& open, bool startOpen, const std::string& filter, bool another) {
        job_.reset();
        if (another || !model) {
            rows.clear();
            index.clear();
            ++built;
        }
        if (!model) return;
        job_ = std::make_unique<Job>(*model);
        job_->open = &open;
        job_->startOpen = startOpen;
        job_->filter = filter;
        job_->first = rows.empty() && filter.empty();  // shown as it grows
        if (!job_->first && filter.empty()) {
            job_->rows.reserve(rows.size());
            job_->index.reserve(rows.size());
        }
    }

    // The model, or what is open, changed while the list is being made: that goes on, or one that keeps changing would
    // never be read. The next one starts when this is shown.
    void model_changed() {
        job_->walk.recount();
        job_->stale = true;
    }

    // Goes on with the list. True: the rows shown changed.
    bool step(Slice& slice) {
        if (!job_) return false;
        Job& job = *job_;
        std::vector<Row>& into = job.first ? rows : job.rows;
        Index& at = job.first ? index : job.index;
        const bool done = job.filter.empty() ? step_open(job, slice, into, at) : step_filtered(job, slice, into, at);
        if (!done) {
            if (!job.first) return false;
            ++built;
            return true;
        }
        if (!job.first) {
            rows.swap(job.rows);
            index.swap(job.index);
        }
        const std::unique_ptr<Job> was = std::move(job_);
        if (!was->first) release(std::move(was->rows), std::move(was->index));  // the rows that were shown
        if (was->stale) start(*was->open, was->startOpen, was->filter, false);
        ++built;
        return true;
    }

private:
    // A long list is freed on a job: its hundred thousand names take the milliseconds a build has.
    static void release(std::vector<Row>&& old, Index&& at) {
        if (old.size() <= kSyncNodes) return;
        auto held = std::make_shared<std::pair<std::vector<Row>, Index>>(std::move(old), std::move(at));
        jobs::submit("toolui.tree.release", [held = std::move(held)]() mutable { held.reset(); });
    }

    struct Job {
        explicit Job(const TreeModel& model) : walk(model) {}
        TreeWalk walk;
        const OpenKeys* open = nullptr;
        bool startOpen = false, first = false, walked = false;
        bool stale = false;  // the model changed meanwhile
        std::string filter;
        std::vector<Row> rows;  // the new list, while the old one is shown
        Index index;
        // With a filter: every node, which parent it has and whether it stays.
        std::unordered_set<std::string> seen;
        std::vector<Row> all;
        std::vector<std::size_t> parents;
        std::vector<char> kept;
        std::size_t up = 0, down = 0;  // parents marked from the end; nodes taken from the start
    };

    // The open nodes: the index is also what has been met.
    bool step_open(Job& job, Slice& slice, std::vector<Row>& into, Index& at) const {
        return job.walk.step(
            slice, [&](const std::string& key) { return at.emplace(key, into.size()).second; },
            [&](const std::string& key, int depth, std::size_t) {
                const bool children = model->child_count(key) > 0;
                const bool isOpen = children && depth < kMaxTreeDepth && job.open->open(key, job.startOpen);
                into.push_back({key, depth, children, isOpen});
                return isOpen;
            });
    }

    // What matches and the parents of what matches, all opened.
    bool step_filtered(Job& job, Slice& slice, std::vector<Row>& into, Index& at) const {
        if (!job.walked) {
            if (!job.walk.step(
                    slice, [&](const std::string& key) { return job.seen.insert(key).second; },
                    [&](const std::string& key, int depth, std::size_t parent) {
                        job.all.push_back({key, depth, false, false});
                        job.parents.push_back(parent);
                        job.kept.push_back(holds(model->text(key), job.filter) ? 1 : 0);
                        return true;
                    }))
                return false;
            job.walked = true;
            job.up = job.all.size();
        }
        while (job.up > 0) {
            const std::size_t i = --job.up, p = job.parents[i];
            if (job.kept[i] && p < job.all.size()) {
                job.kept[p] = 1;
                job.all[p].children = job.all[p].open = true;
            }
            if (!slice.more()) return false;
        }
        while (job.down < job.all.size()) {
            const std::size_t i = job.down++;
            if (job.kept[i]) {
                at.emplace(job.all[i].key, into.size());
                into.push_back(std::move(job.all[i]));
            }
            if (!slice.more()) return false;
        }
        return true;
    }

    std::unique_ptr<Job> job_;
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

    // False: the rows are as they were.
    bool rebuild() {
        const std::uint64_t revision = props_.model ? props_.model->revision() : 0;
        const std::uint64_t was = tree_.rows.built;
        const bool same = tree_.built && tree_.rows.model == props_.model && tree_.open == &open_ &&
                          tree_.startOpen == props_.startOpen && tree_.filter == props_.filter;
        const bool changed = tree_.modelRevision != revision || tree_.openRevision != open_.revision();
        if (same && changed && tree_.rows.building()) {
            tree_.modelRevision = revision;
            tree_.openRevision = open_.revision();
            tree_.rows.model_changed();
        } else if (!same || changed) {
            const bool another = !tree_.built || tree_.rows.model != props_.model;
            tree_.rows.model = props_.model;
            tree_.modelRevision = revision;
            tree_.open = &open_;
            tree_.openRevision = open_.revision();
            tree_.startOpen = props_.startOpen;
            tree_.filter = props_.filter;
            tree_.built = true;
            tree_.rows.start(open_, props_.startOpen, props_.filter, another);
        }
        if (tree_.rows.building() && !stepped_) {  // one part of a long walk in each build
            stepped_ = true;
            Slice slice(kSyncNodes);
            tree_.rows.step(slice);
        }
        return tree_.rows.built != was;
    }

private:
    bool refresh() override { return rebuild(); }
    bool settled() const override { return !tree_.rows.building(); }
    bool stale() const override { return tree_.rows.shows_old(); }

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
    bool stepped_ = false;  // this build has done its part of a long walk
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
    spec.renameCheck = &props.renameCheck;
    spec.typeToFind = props.typeToFind;
    if (props.rename) spec.rename = &*props.rename;
    spec.dropBetween = props.dropBetween;
    spec.dropInto = props.dropInto;
    spec.name = props.name;
    spec.placeholder = props.placeholder;
    spec.drag = &props.drag;
    spec.accept = &props.accept;
    spec.dropsInto = &props.dropsInto;
    spec.content = &props.content;
    spec.tail = &props.tail;
    spec.above = &props.above;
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
