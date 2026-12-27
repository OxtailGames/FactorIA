#include "hierarchy_model.h"

#include <algorithm>
#include <cctype>
#include <iterator>
#include <memory>
#include <utility>

#include "inspector_model.h"

namespace fa::editor {

namespace {

void append_lower(std::string& to, std::string_view s) {
    for (const char c : s) to += char(std::tolower(static_cast<unsigned char>(c)));
}

bool has_row_child(const World& world, Entity e) {
    const std::vector<Entity>& kids = world.children(e);
    return std::any_of(kids.begin(), kids.end(), [&](Entity kid) { return hierarchy_lists(world, kid); });
}

}  // namespace

bool hierarchy_lists(const World& world, Entity e) {
    return world.alive(e) && !world.pending_destroy(e) && !world.info(e).streamedProxy;
}

std::string hierarchy_label(const World& world, Entity e) {
    const EntityInfo& info = world.info(e);
    return tree_label(info.name, info.id);
}

namespace {

std::string id_tip(const World* world, std::string_view id) {
    const Entity e = world ? world->find_by_id(id) : kNullEntity;
    return e.is_null() || world->info(e).name.empty() ? std::string() : "id: " + std::string(id);
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------- the tree

void HierarchyTree::look(const World* world, toolui::OpenKeys& open, bool hold) {
    if (world == world_ &&
        (!world || (world->scene_generation() == generation_ && (hold || world->list_revision() == list_))))
        return;
    world_ = world;
    ++revision_;
    roots_.clear();
    if (!world) return;
    generation_ = world->scene_generation();
    list_ = world->list_revision();
    for (const Entity e : world->roots()) {
        if (!hierarchy_lists(*world, e)) continue;
        roots_.push_back(e);
        if (world->children(e).empty() || !has_row_child(*world, e)) continue;
        const std::string& id = world->id_of(e);
        if (opened_.insert(id).second) open.set(id, true, false);
    }
}

std::size_t HierarchyTree::child_count(std::string_view key) const {
    if (!world_) return 0;
    if (key.empty()) return roots_.size();
    const Entity e = world_->find_by_id(key);
    if (e.is_null() || !has_row_child(*world_, e)) return 0;
    return world_->children(e).size();
}

std::string HierarchyTree::child(std::string_view key, std::size_t i) const {
    if (!world_) return {};
    Entity kid = kNullEntity;
    if (key.empty()) {
        if (i < roots_.size()) kid = roots_[i];
    } else if (const Entity e = world_->find_by_id(key); !e.is_null()) {
        const std::vector<Entity>& kids = world_->children(e);
        if (i < kids.size()) kid = kids[i];
    }
    return !kid.is_null() && hierarchy_lists(*world_, kid) ? world_->id_of(kid) : std::string();
}

std::optional<std::string> HierarchyTree::parent(std::string_view key) const {
    if (!world_) return std::nullopt;
    const Entity e = world_->find_by_id(key);
    if (e.is_null() || !hierarchy_lists(*world_, e)) return std::nullopt;
    const Entity p = world_->parent(e);
    return p.is_null() ? std::string() : world_->id_of(p);
}

std::string HierarchyTree::text(std::string_view key) const {
    if (!world_) return {};
    const Entity e = world_->find_by_id(key);
    return e.is_null() ? std::string() : hierarchy_label(*world_, e);
}

std::string HierarchyTree::edit_text(std::string_view key) const {
    if (!world_) return {};
    const Entity e = world_->find_by_id(key);
    return e.is_null() ? std::string() : world_->info(e).name;
}

std::string HierarchyTree::tip(std::string_view key) const { return id_tip(world_, key); }

// -------------------------------------------------------------------------------------------------------- the search

void HierarchySearch::query(std::string_view words) {
    if (words == words_) return;
    words_ = std::string(words);
    wanted_.clear();
    std::string word;
    for (std::size_t i = 0; i <= words_.size(); ++i) {
        if (i < words_.size() && words_[i] != ' ') {
            word += char(std::tolower(static_cast<unsigned char>(words_[i])));
        } else if (!word.empty()) {
            wanted_.push_back(std::move(word));
            word.clear();
        }
    }
    forget();
}

void HierarchySearch::forget() {
    world_ = nullptr;
    running_ = false;
    first_ = true;
    stamp_ = {};
    pass_.clear();
    found_.clear();
    next_.clear();
    ++revision_;
}

bool HierarchySearch::matches(const EntityInfo& info) {
    hay_.clear();
    append_lower(hay_, info.name);
    hay_ += '\n';
    append_lower(hay_, info.id);
    return std::all_of(wanted_.begin(), wanted_.end(),
                       [&](const std::string& word) { return hay_.find(word) != std::string::npos; });
}

bool HierarchySearch::step(const World& world, std::size_t budget, bool hold) {
    if (!active()) return false;
    if (world_ && world_ != &world) forget();
    world_ = &world;
    const Stamp now{world.scene_generation(), world.list_revision(), world.revision()};
    if (!running_) {
        if (!first_ && (now == stamp_ || (hold && now.generation == stamp_.generation))) return false;
        if (!first_ && now.generation != stamp_.generation) forget(), world_ = &world;
        stamp_ = now;
        pass_ = world.entities();
        at_ = 0;
        next_.clear();
        running_ = true;
    }
    // The first pass of these words shows what it finds as it goes; a later one only when it is whole.
    Found& into = first_ ? found_ : next_;
    const std::size_t end = std::min(pass_.size(), at_ + std::max<std::size_t>(1, budget));
    bool added = false;
    for (; at_ < end; ++at_) {
        const Entity e = pass_[at_];
        if (!hierarchy_lists(world, e)) continue;
        const EntityInfo& info = world.info(e);
        if (!matches(info)) continue;
        into.index.emplace(info.id, into.ids.size());
        into.ids.push_back(info.id);
        added = true;
    }
    if (first_ && added) ++revision_;
    if (at_ < pass_.size()) return true;
    running_ = false;
    if (first_) {
        first_ = false;
        ++revision_;
    } else {
        if (next_.ids != found_.ids) {
            std::swap(found_, next_);
            ++revision_;
        }
        next_.clear();
    }
    return false;
}

std::optional<std::size_t> HierarchySearch::index_of(std::string_view key) const {
    const auto it = found_.index.find(std::string(key));
    if (it == found_.index.end()) return std::nullopt;
    return it->second;
}

std::string HierarchySearch::text(std::size_t row) const {
    if (!world_) return {};
    const Entity e = world_->find_by_id(found_.ids[row]);
    return e.is_null() ? found_.ids[row] : hierarchy_label(*world_, e);
}

std::string HierarchySearch::edit_text(std::size_t row) const {
    if (!world_) return {};
    const Entity e = world_->find_by_id(found_.ids[row]);
    return e.is_null() ? std::string() : world_->info(e).name;
}

std::string HierarchySearch::tip(std::size_t row) const { return id_tip(world_, found_.ids[row]); }

void HierarchySearch::sort_as_shown(std::vector<std::string>& ids) const {
    std::stable_sort(ids.begin(), ids.end(), [&](const std::string& a, const std::string& b) {
        return index_of(a).value_or(found_.ids.size()) < index_of(b).value_or(found_.ids.size());
    });
}

// ----------------------------------------------------------------------------------------------------- the selection

void hierarchy_sort_as_shown(const World& world, std::vector<std::string>& ids) {
    if (ids.size() < 2) return;
    std::unordered_map<std::string_view, std::size_t> wanted;
    for (std::size_t i = 0; i < ids.size(); ++i) wanted.emplace(ids[i], i);
    std::vector<std::size_t> order;
    order.reserve(ids.size());
    std::vector<Entity> stack = world.roots();
    std::reverse(stack.begin(), stack.end());
    while (!stack.empty() && order.size() < wanted.size()) {
        const Entity e = stack.back();
        stack.pop_back();
        if (!hierarchy_lists(world, e)) continue;
        if (const auto it = wanted.find(world.id_of(e)); it != wanted.end()) order.push_back(it->second);
        const std::vector<Entity>& kids = world.children(e);
        stack.insert(stack.end(), kids.rbegin(), kids.rend());
    }
    std::vector<std::string> sorted;
    sorted.reserve(ids.size());
    std::vector<bool> taken(ids.size());
    for (const std::size_t i : order) taken[i] = true;
    for (std::size_t i = 0; i < ids.size(); ++i)
        if (!taken[i]) order.push_back(i);
    wanted.clear();  // its keys point into ids
    for (const std::size_t i : order) sorted.push_back(std::move(ids[i]));
    ids = std::move(sorted);
}

void hierarchy_show_selection(const Selection& from, toolui::Selection& view) {
    const std::vector<std::string>& ids = from.ids();
    if (ids.size() < kHierarchyManyKeys) {
        view.keys = toolui::KeySet(toolui::KeySet::Set(ids.begin(), ids.end()));
    } else {
        auto rows = std::make_shared<toolui::KeySet::Rows>();
        rows->keys = ids;
        view.keys = toolui::KeySet(std::move(rows), {});
    }
    view.cursor = view.anchor = from.primary();
}

void hierarchy_take_selection(const toolui::Selection& view, Selection& to,
                              const std::function<void(std::vector<std::string>&)>& sort) {
    std::vector<std::string> ids;
    ids.reserve(view.keys.size());
    if (view.keys.size() < kHierarchyManyKeys && to.size() < kHierarchyManyKeys) {
        for (const std::string& id : to.ids())
            if (view.keys.contains(id)) ids.push_back(id);
        std::vector<std::string> added;
        for (const std::string& id : view.keys)
            if (!to.contains(id)) added.push_back(id);
        if (sort) sort(added);
        std::move(added.begin(), added.end(), std::back_inserter(ids));
    }
    // Many at once: one pass says where the cursor and the old primary are. Asking the set for them would make it index
    // its hundred thousand keys first.
    bool hasCursor = false, hasPrimary = false;
    if (ids.empty())
        for (const std::string& id : view.keys) {
            hasCursor = hasCursor || id == view.cursor;
            hasPrimary = hasPrimary || id == to.primary();
            ids.push_back(id);
        }
    else {
        hasCursor = view.keys.contains(view.cursor);
        hasPrimary = view.keys.contains(to.primary());
    }
    std::string primary = hasCursor ? view.cursor : std::string();
    if (primary.empty() && hasPrimary) primary = to.primary();
    if (primary.empty() && !ids.empty()) primary = ids.back();
    to.take(std::move(ids), primary);
}

}  // namespace fa::editor
