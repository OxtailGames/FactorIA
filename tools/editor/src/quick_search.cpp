#include "quick_search.h"

#include <algorithm>
#include <system_error>

#include "inspector_model.h"  // skip_project_dir

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

std::string utf8(const stdfs::path& path) {
    const std::u8string text = path.generic_u8string();
    return std::string(reinterpret_cast<const char*>(text.data()), text.size());
}

}  // namespace

std::string one_line(std::string_view text, std::size_t bytes) {
    if (text.size() > bytes) {
        std::size_t end = bytes;
        while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
        text = text.substr(0, end);
    }
    std::string out(text);
    for (char& c : out)
        if (static_cast<unsigned char>(c) < 0x20 || c == 0x7F) c = ' ';
    return out;
}

QuickFile quick_file(std::string path) {
    QuickFile file;
    file.folded = toolui::fold_for_search(path);
    const std::size_t slash = file.folded.rfind('/');
    file.name = slash == std::string::npos ? 0 : slash + 1;
    file.path = std::move(path);
    return file;
}

QuickFiles walk_quick_files(const stdfs::path& root, const std::atomic<bool>& cancel, std::size_t limit) {
    QuickFiles out;
    std::error_code ec;
    stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
    for (; !ec && it != end && !cancel.load(std::memory_order_relaxed); it.increment(ec)) {
        std::error_code entry;
        if (it->is_directory(entry)) {
            if (skip_project_dir(utf8(it->path().filename()))) it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(entry)) continue;
        if (utf8(it->path().filename()).starts_with('.')) continue;
        if (out.list.size() >= limit) {
            out.truncated = true;
            break;
        }
        QuickFile file = quick_file(utf8(it->path().lexically_relative(root)));
        out.at.emplace(file.path, out.list.size());
        out.list.push_back(std::move(file));
    }
    return out;
}

void QuickSearch::set_fixed(std::vector<QuickFixed> items) {
    fixed_ = std::move(items);
    fixedFolded_.clear();
    fixedFolded_.reserve(fixed_.size());
    for (const QuickFixed& item : fixed_)
        fixedFolded_.emplace_back(toolui::fold_for_search(item.name),
                                  toolui::fold_for_search(item.detail + "\n" + item.also));
    restart(true);
}

bool QuickSearch::wants_objects(std::uint64_t key, double now) const {
    if (indexing_) return false;
    if (!hasObjects_) return true;
    return objectsKey_ != key && !searching_ && now >= refreshedAt_ + kRefreshSeconds;
}

void QuickSearch::set_objects(std::uint64_t key, std::vector<std::uint64_t> ids, double now) {
    refreshedAt_ = now;
    ids_ = std::move(ids);
    nextKey_ = key;
    next_.reserve(ids_.size());
    indexed_ = nextCount_ = 0;
    indexing_ = true;
}

void QuickSearch::stop_index() {
    indexing_ = false;
    next_ = {};
    nextCount_ = 0;
    ids_ = {};
}

double QuickSearch::due_in(std::uint64_t key, double now) const {
    const bool scene = hasObjects_ && !indexing_ && objectsKey_ != key;
    if (!scene && !dirty_) return -1.0;
    return std::max(0.0, refreshedAt_ + kRefreshSeconds - now);
}

void QuickSearch::set_files(QuickFiles files) {
    files_ = std::move(files);
    restart(true);
}

void QuickSearch::change_file(const std::string& path, bool exists) {
    for (std::size_t from = 0; from < path.size();) {
        const std::size_t slash = path.find('/', from);
        const std::string_view part = std::string_view(path).substr(from, slash - from);
        if (slash != std::string::npos && skip_project_dir(part)) return;
        if (slash == std::string::npos) {
            if (part.starts_with('.')) return;
            break;
        }
        from = slash + 1;
    }
    const auto found = files_.at.find(path);
    if (exists) {
        if (found != files_.at.end() || files_.list.size() >= kMaxQuickFiles) return;
        files_.at.emplace(path, files_.list.size());
        files_.list.push_back(quick_file(path));
    } else {
        if (found == files_.at.end()) return;  // the watcher tells of each file, also of a folder's
        const std::size_t at = found->second;
        files_.at.erase(found);
        if (at + 1 != files_.list.size()) {
            files_.list[at] = std::move(files_.list.back());
            files_.at[files_.list[at].path] = at;
        }
        files_.list.pop_back();
        // The pass under way knows files by their place, and the last one has moved.
        std::vector<Best>& best = best_[std::size_t(QuickKind::File)];
        std::erase_if(best, [at](const Best& b) { return b.index == at; });
        for (Best& moved : best)
            if (moved.index == files_.list.size()) moved.index = at;
        file_ = std::min(file_, files_.list.size());
        const auto gone = std::erase_if(hits_, [this, &path](const QuickHit& hit) {
            return hit.kind == QuickKind::File && foundFiles_[hit.index].path == path;
        });
        if (gone > 0) ++revision_;
    }
    dirty_ = true;
}

void QuickSearch::set_query(std::string_view text) {
    if (text == query_) return;
    query_ = std::string(text);
    wanted_ = toolui::SearchQuery(text);
    restart(false);
}

// A new pass of the search. `keepShown`: what is shown stays until the pass is whole (the same question, asked again).
void QuickSearch::restart(bool keepShown) {
    for (std::vector<Best>& best : best_) best.clear();
    object_ = file_ = 0;
    keepShown_ = keepShown;
    dirty_ = false;  // the new pass sees every change
    if (wanted_.empty()) {
        searching_ = false;
        if (!hits_.empty()) {
            hits_.clear();
            ++revision_;
        }
        return;
    }
    searching_ = true;
    for (std::size_t i = 0; i < fixed_.size(); ++i) {
        ++looked_;
        const auto& [name, detail] = fixedFolded_[i];
        const int rank = wanted_.rank(name, detail);
        if (rank >= 0) take(fixed_[i].kind, rank, name.size(), i);
    }
    if (!keepShown) publish();
}

void QuickSearch::take(QuickKind kind, int rank, std::size_t length, std::size_t index) {
    std::vector<Best>& best = best_[std::size_t(kind)];
    const auto before = [](const Best& a, const Best& b) {
        if (a.rank != b.rank) return a.rank < b.rank;
        // Panels and actions stay as their menu lists them; names go the shortest first.
        if (a.length != b.length) return a.length < b.length;
        return a.index < b.index;
    };
    const Best now{rank, length, index};
    if (best.size() >= kPerKind && !before(now, best.back())) return;
    best.insert(std::upper_bound(best.begin(), best.end(), now, before), now);
    if (best.size() > kPerKind) best.pop_back();
}

void QuickSearch::publish() {
    std::size_t order[kQuickKinds] = {0, 1, 2, 3};
    std::stable_sort(std::begin(order), std::end(order), [&](std::size_t a, std::size_t b) {
        const int ra = best_[a].empty() ? 100 : best_[a].front().rank;
        const int rb = best_[b].empty() ? 100 : best_[b].front().rank;
        return ra < rb;
    });
    std::vector<QuickHit> hits;
    std::vector<QuickObject> objects;
    std::vector<QuickFile> files;
    for (const std::size_t kind : order) {
        for (const Best& best : best_[kind]) {
            std::size_t index = best.index;
            if (QuickKind(kind) == QuickKind::Object) {
                index = objects.size();
                objects.push_back(objects_[best.index]);
            } else if (QuickKind(kind) == QuickKind::File) {
                index = files.size();
                files.push_back(files_.list[best.index]);
            }
            hits.push_back({QuickKind(kind), index, best.rank});
        }
    }
    const bool same =
        hits == hits_ &&
        std::equal(objects.begin(), objects.end(), foundObjects_.begin(), foundObjects_.end(),
                   [](const QuickObject& a, const QuickObject& b) { return a.id == b.id && a.name == b.name; }) &&
        std::equal(files.begin(), files.end(), foundFiles_.begin(), foundFiles_.end(),
                   [](const QuickFile& a, const QuickFile& b) { return a.path == b.path; });
    if (same) return;
    hits_ = std::move(hits);
    foundObjects_ = std::move(objects);
    foundFiles_ = std::move(files);
    ++revision_;
}

void QuickSearch::index_slice(const NameOf& name_of) {
    const std::size_t end = std::min(ids_.size(), indexed_ + kIndexSlice);
    for (; indexed_ < end; ++indexed_) {
        std::string name = name_of(ids_[indexed_]);
        if (name.empty()) continue;
        if (name.size() > kMaxQuickNameBytes) name = one_line(name);
        // In the place of what the index before the last one had there: a scene that changes all the time is indexed
        // twice a second, and freeing 100,000 names at once would be felt.
        if (nextCount_ == next_.size()) next_.emplace_back();
        QuickObject& object = next_[nextCount_++];
        object.id = ids_[indexed_];
        object.folded = toolui::fold_for_search(name);
        object.name = std::move(name);
    }
    if (indexed_ < ids_.size()) return;
    next_.resize(nextCount_);
    std::swap(objects_, next_);
    ids_.clear();
    objectsKey_ = nextKey_;
    hasObjects_ = true;
    indexing_ = false;
    if (dirty_ && !changing_) {
        restart(true);
    } else if (!wanted_.empty()) {
        // The objects are looked at again; what was found of the rest stands.
        best_[std::size_t(QuickKind::Object)].clear();
        object_ = 0;
        if (!searching_) keepShown_ = true;
        searching_ = true;
    }
}

void QuickSearch::search_slice() {
    std::size_t left = kSearchSlice;
    const auto look_at_files = [this, &left](std::size_t budget) {
        for (; file_ < files_.list.size() && budget > 0; ++file_, --budget, --left) {
            ++looked_;
            const QuickFile& file = files_.list[file_];
            const std::string_view whole = file.folded;
            const std::string_view name = whole.substr(std::min(file.name, whole.size()));
            const int rank = wanted_.rank(name, whole);
            if (rank >= 0) take(QuickKind::File, rank, name.size(), file_);
        }
    };
    // The files have half a slice of their own: however many objects there are, they do not wait for them.
    if (object_ < objects_.size()) look_at_files(kSearchSlice / 2);
    for (; object_ < objects_.size() && left > 0; ++object_, --left) {
        ++looked_;
        const int rank = wanted_.rank(objects_[object_].folded);
        if (rank >= 0) take(QuickKind::Object, rank, objects_[object_].folded.size(), object_);
    }
    look_at_files(left);
    searching_ = object_ < objects_.size() || file_ < files_.list.size();
    if (!searching_ || !keepShown_) publish();
}

bool QuickSearch::step(const NameOf& name_of, double now) {
    if (indexing_) index_slice(name_of);
    if (dirty_ && !searching_ && !changing_ && !wanted_.empty() && now >= refreshedAt_ + kRefreshSeconds) {
        refreshedAt_ = now;
        restart(true);
    }
    if (searching_) search_slice();
    return busy();
}

}  // namespace fa::editor
