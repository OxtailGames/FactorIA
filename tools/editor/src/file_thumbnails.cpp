#include "file_thumbnails.h"

#include <algorithm>
#include <utility>

namespace fa::editor {

void FileThumbnails::set_functions(Textures textures, Decode decode) {
    textures_ = std::move(textures);
    decode_ = std::move(decode);
}

const ThumbnailPicture* FileThumbnails::get(const std::string& path, std::uint64_t stamp, int side) {
    const bool large = side > kTileSide;
    auto& entries = entries_[large ? 1 : 0];
    auto at = entries.find(path);
    if (at == entries.end()) at = entries.emplace(path, Entry{}).first;
    Entry& e = at->second;
    e.used = ++clock_;
    e.shown = true;
    if (!large) {
        e.askedIn = build_;
        if (!e.listed) {
            e.listed = true;
            listed_.push_back(path);
        }
    }
    const bool known = (e.texture != 0 || e.failed) && e.stamp == stamp;
    if (!known && !e.waiting) {
        e.waiting = true;
        e.wanted = stamp;
        e.side = side;
        queue_.push_back(Ask{path, large, side, stamp});
    }
    return e.picture.view != 0 ? &e.picture : nullptr;
}

void FileThumbnails::release(const std::string& path, bool large) {
    auto& entries = entries_[large ? 1 : 0];
    const auto at = entries.find(path);
    if (at == entries.end()) return;
    at->second.shown = false;
    // One with nothing to keep goes: what the thread may still bring for it is thrown away.
    if (at->second.texture == 0 && !at->second.failed) entries.erase(at);
}

void FileThumbnails::end_build() {
    std::size_t kept = 0;
    for (std::size_t i = 0; i < listed_.size(); ++i) {
        const auto at = entries_[0].find(listed_[i]);
        // Gone, or twice in the list: released and asked for again within one build.
        if (at == entries_[0].end() || at->second.countedIn == build_) continue;
        Entry& e = at->second;
        if (e.askedIn == build_) {
            e.countedIn = build_;
            if (kept != i) listed_[kept] = std::move(listed_[i]);
            ++kept;
        } else {
            e.listed = false;
            release(listed_[i]);
        }
    }
    listed_.resize(kept);
    ++build_;
}

bool FileThumbnails::pump() {
    if (job_.ready())
        for (Read& r : job_.take()) arrived_.push_back(std::move(r));
    bool changed = false;
    for (std::size_t made = 0; made < kPerPump && !arrived_.empty();) {
        const Read r = std::move(arrived_.front());
        arrived_.pop_front();
        auto& entries = entries_[r.ask.large ? 1 : 0];
        const auto at = entries.find(r.ask.path);
        if (at == entries.end() || !at->second.waiting || at->second.wanted != r.ask.stamp) continue;
        Entry& e = at->second;
        e.waiting = false;
        e.stamp = r.ask.stamp;
        drop_texture(e);
        std::uint32_t texture = 0, view = 0;
        e.failed = r.image.empty() || !textures_.make || !textures_.make(r.image, texture, view);
        if (!e.failed) {
            e.texture = texture;
            e.picture = ThumbnailPicture{view, r.width, r.height};
            e.bytes = std::size_t(r.image.width) * std::size_t(r.image.height) * 4u;
            bytes_ += e.bytes;
            ++made;
        }
        changed = true;
    }
    if (changed) make_room();
    if (!job_.valid() && arrived_.empty() && !queue_.empty() && decode_) {
        std::vector<Ask> batch;
        while (batch.size() < kPerRead && !queue_.empty()) {
            Ask ask = std::move(queue_.back());
            queue_.pop_back();
            const auto& entries = entries_[ask.large ? 1 : 0];
            const auto at = entries.find(ask.path);
            if (at == entries.end() || !at->second.waiting || at->second.wanted != ask.stamp) continue;
            batch.push_back(std::move(ask));
        }
        if (!batch.empty()) {
            reads_ += int(batch.size());
            job_.start("file pictures", [decode = decode_, batch = std::move(batch)](const std::atomic<bool>& cancel) {
                std::vector<Read> out;
                out.reserve(batch.size());
                for (const Ask& ask : batch) {
                    if (cancel.load()) break;
                    Read r;
                    r.ask = ask;
                    try {
                        r.image = decode(ask.path);
                        r.width = r.image.width;
                        r.height = r.image.height;
                        const int longest = std::max(r.width, r.height);
                        if (!r.image.empty() && longest > ask.side) {
                            const double by = double(ask.side) / double(longest);
                            r.image = resize_image(r.image, std::max(1, int(double(r.width) * by)),
                                                   std::max(1, int(double(r.height) * by)));
                        }
                    } catch (const std::exception&) {  // no memory for it: it shows as a file with no picture
                        r.image = {};
                    }
                    out.push_back(std::move(r));
                }
                return out;
            });
        }
    }
    return changed;
}

bool FileThumbnails::busy() const { return !queue_.empty() || !arrived_.empty() || job_.valid(); }

bool FileThumbnails::failed(const std::string& path, bool large) const {
    const auto& entries = entries_[large ? 1 : 0];
    const auto at = entries.find(path);
    return at != entries.end() && at->second.failed;
}

std::size_t FileThumbnails::held() const {
    std::size_t out = 0;
    for (const auto& entries : entries_)
        for (const auto& [path, e] : entries)
            if (e.texture != 0) ++out;
    return out;
}

void FileThumbnails::drop_texture(Entry& e) {
    if (e.texture == 0) return;
    if (textures_.drop) textures_.drop(e.texture, e.picture.view);
    bytes_ -= e.bytes;
    e.texture = 0;
    e.bytes = 0;
    e.picture = {};
}

void FileThumbnails::make_room() {
    if (bytes_ <= kBudget) return;
    // The least recently asked for first, of those nothing shows.
    std::vector<std::pair<std::uint64_t, std::pair<int, const std::string*>>> spare;
    for (int large = 0; large < 2; ++large)
        for (const auto& [path, e] : entries_[large])
            if (e.texture != 0 && !e.shown && !e.waiting) spare.push_back({e.used, {large, &path}});
    std::sort(spare.begin(), spare.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    for (const auto& [used, which] : spare) {
        if (bytes_ <= kBudget) break;
        auto& entries = entries_[which.first];
        const auto at = entries.find(*which.second);
        drop_texture(at->second);
        entries.erase(at);
    }
}

void FileThumbnails::clear() {
    listed_.clear();
    job_.cancel();
    queue_.clear();
    arrived_.clear();
    for (auto& entries : entries_) {
        for (auto& [path, e] : entries) drop_texture(e);
        entries.clear();
    }
    bytes_ = 0;
}

}  // namespace fa::editor
