#include "selection.h"

#include <algorithm>
#include <string_view>
#include <utility>

namespace fa::editor {

namespace {
// Longer selections are looked up in a set of their ids.
constexpr size_t kLinear = 32;
}  // namespace

int Selection::index_of(const std::string& id) const {
    const auto it = std::find(ids_.begin(), ids_.end(), id);
    return it == ids_.end() ? -1 : int(it - ids_.begin());
}

void Selection::erase_at(size_t i) {
    const bool wasPrimary = ids_[i] == primary_;
    if (indexed_) index_.erase(ids_[i]);
    ++revision_;
    ids_.erase(ids_.begin() + std::ptrdiff_t(i));
    if (wasPrimary) primary_ = ids_.empty() ? std::string() : ids_.back();
}

void Selection::replace(const std::string& id) {
    const std::string one = id;  // it may be one of ids_
    clear();
    if (one.empty()) return;
    ids_.push_back(one);
    primary_ = one;
}

void Selection::set(const std::vector<std::string>& ids, const std::string& primary) {
    std::vector<std::string> unique;
    std::unordered_set<std::string_view> seen;
    unique.reserve(ids.size());
    for (const std::string& id : ids)
        if (!id.empty() && seen.insert(id).second) unique.push_back(id);
    const std::string wanted = seen.count(primary) ? primary : std::string();
    take(std::move(unique), wanted);
}

void Selection::take(std::vector<std::string> ids, const std::string& primary) {
    const std::string wanted = primary;  // it may be one of ids_
    clear();
    ids_ = std::move(ids);
    if (ids_.empty()) return;
    primary_ = wanted.empty() ? ids_.back() : wanted;
}

void Selection::add(const std::string& id) {
    if (id.empty()) return;
    if (!contains(id)) {
        ids_.push_back(id);
        if (indexed_) index_.insert(id);
    }
    primary_ = id;
    ++revision_;
}

void Selection::toggle(const std::string& id) {
    if (id.empty()) return;
    const int i = index_of(id);
    if (i < 0)
        add(id);
    else
        erase_at(size_t(i));
}

bool Selection::range(const std::string& from, const std::string& to, const std::vector<std::string>& ordered,
                      bool additive) {
    const auto a = std::find(ordered.begin(), ordered.end(), from);
    const auto b = std::find(ordered.begin(), ordered.end(), to);
    if (a == ordered.end() || b == ordered.end()) return false;
    const std::string end = to;  // `from` and `to` may be ids of the selection that is cleared
    if (!additive) clear();
    const auto lo = std::min(a, b), hi = std::max(a, b);
    for (auto it = lo; it <= hi; ++it) add(*it);
    primary_ = end;
    ++revision_;
    return true;
}

void Selection::remove(const std::string& id) {
    const int i = index_of(id);
    if (i >= 0) erase_at(size_t(i));
}

void Selection::clear() {
    ids_.clear();
    primary_.clear();
    index_.clear();
    indexed_ = false;
    ++revision_;
}

int Selection::prune(const std::function<bool(const std::string&)>& exists) {
    const size_t before = ids_.size();
    ids_.erase(std::remove_if(ids_.begin(), ids_.end(), [&](const std::string& id) { return !exists(id); }),
               ids_.end());
    if (ids_.size() == before) return 0;
    index_.clear();
    indexed_ = false;
    ++revision_;
    if (index_of(primary_) < 0) primary_ = ids_.empty() ? std::string() : ids_.back();
    return int(before - ids_.size());
}

bool Selection::contains(const std::string& id) const {
    if (ids_.size() <= kLinear) return index_of(id) >= 0;
    if (!indexed_) {
        index_.clear();
        index_.insert(ids_.begin(), ids_.end());
        indexed_ = true;
    }
    return index_.count(id) != 0;
}

void click_in_list(Selection& sel, const std::string& id, SelectMods mods, std::string& anchor,
                   const std::vector<std::string>& ordered) {
    if (id.empty()) return;
    if (mods.shift) {
        auto shown = [&](const std::string& s) {
            return std::find(ordered.begin(), ordered.end(), s) != ordered.end();
        };
        std::string from = anchor;
        if (!shown(from)) from = sel.primary();
        if (!shown(from)) from = id;
        if (sel.range(from, id, ordered, mods.ctrl)) {
            anchor = from;
            return;
        }
        // `id` itself is not in the list (it should be): select it alone
        sel.replace(id);
        anchor = id;
        return;
    }
    if (mods.ctrl)
        sel.toggle(id);
    else
        sel.replace(id);
    anchor = id;
}

void click_in_space(Selection& sel, const std::string& id, SelectMods mods) {
    if (id.empty()) return;
    if (mods.ctrl)
        sel.toggle(id);
    else if (mods.shift)
        sel.add(id);
    else
        sel.replace(id);
}

void apply_marquee(Selection& sel, const std::vector<std::string>& hits, SelectMods mods) {
    if (!mods.ctrl && !mods.shift) sel.clear();
    for (const std::string& id : hits) {
        if (mods.ctrl)
            sel.toggle(id);
        else
            sel.add(id);
    }
}

std::vector<std::string> without_selected_descendants(const std::vector<std::string>& ids,
                                                      const std::function<std::string(const std::string&)>& parent_of) {
    std::vector<std::string> out;
    const std::unordered_set<std::string_view> selected(ids.begin(), ids.end());
    for (const std::string& id : ids) {
        bool covered = false;
        // The walk up ends at a root; the step count guards against a parent_of that loops.
        std::string p = parent_of(id);
        for (size_t guard = 0; !p.empty() && guard < 100000 && !covered; ++guard) {
            covered = selected.count(p) != 0;
            p = parent_of(p);
        }
        if (!covered) out.push_back(id);
    }
    return out;
}

}  // namespace fa::editor
