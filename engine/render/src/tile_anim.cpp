#include "tile_anim.h"

#include <algorithm>
#include <cmath>

#include "fa/scene/tile_rules.h"

namespace fa::render {

namespace {
constexpr int kDenseTiles = 65536;  // tile indices below this are looked up in an array, the rest by a binary search
}

void TileAnimTable::build(const Json& tileAnimations) {
    *this = TileAnimTable();
    std::vector<TileAnimation> parsed = parse_tile_animations_lenient(tileAnimations);
    std::sort(parsed.begin(), parsed.end(),
              [](const TileAnimation& a, const TileAnimation& b) { return a.tile < b.tile; });
    int maxDense = -1;
    for (const TileAnimation& a : parsed) {
        if (a.frames.empty() || !(a.totalMs > 0.0)) continue;
        Anim out;
        out.tile = a.tile;
        out.first = std::uint32_t(ends_.size());
        out.count = std::uint32_t(a.frames.size());
        double end = 0.0;
        for (const TileAnimationFrame& fr : a.frames) {
            end += fr.ms;
            ends_.push_back(end);
            frameTiles_.push_back(fr.tile);
        }
        out.total = end;
        anims_.push_back(out);
        if (a.tile < kDenseTiles) maxDense = std::max(maxDense, a.tile);
    }
    dense_.resize(std::size_t(maxDense + 1));
    for (std::size_t i = 0; i < dense_.size(); ++i) dense_[i] = int(i);
}

void TileAnimTable::set_time(double ms) {
    if (anims_.empty()) return;
    if (!std::isfinite(ms) || ms < 0.0) ms = 0.0;
    if (timed_ && ms == lastMs_) return;
    timed_ = true;
    lastMs_ = ms;
    sparse_.clear();
    for (const Anim& a : anims_) {
        const double t = std::fmod(ms, a.total);
        const double* firstEnd = ends_.data() + a.first;
        const double* it = std::upper_bound(firstEnd, firstEnd + a.count, t);
        const std::size_t k = it == firstEnd + a.count ? std::size_t(a.count) - 1 : std::size_t(it - firstEnd);
        const int shown = frameTiles_[a.first + k];
        if (a.tile < kDenseTiles)
            dense_[std::size_t(a.tile)] = shown;
        else
            sparse_.emplace_back(a.tile, shown);  // anims_ is sorted, so this is too
    }
}

int TileAnimTable::sparse_frame(int index) const {
    auto it = std::lower_bound(sparse_.begin(), sparse_.end(), index,
                               [](const std::pair<int, int>& e, int v) { return e.first < v; });
    return it != sparse_.end() && it->first == index ? it->second : index;
}

void TileAnimCache::begin_frame() {
    ++tick;
    for (auto it = entries.begin(); it != entries.end();) {
        if (it->second.used + 1 < tick)
            it = entries.erase(it);
        else
            ++it;
    }
}

const TileAnimTable* tile_anim_table(TileAnimCache* cache, std::uint64_t key, const Json& tileAnimations, double timeMs,
                                     TileAnimTable& scratch) {
    if (tileAnimations.empty()) return nullptr;  // null, [] and {}: nothing animates, nothing is looked at
    TileAnimTable* table = &scratch;
    if (cache) {
        auto it = cache->entries.find(key);
        if (it == cache->entries.end() || it->second.source != tileAnimations) {
            TileAnimCache::Entry& e = cache->entries[key];
            e.source = tileAnimations;
            e.table.build(tileAnimations);
            ++cache->builds;
            it = cache->entries.find(key);
        }
        it->second.used = cache->tick;
        table = &it->second.table;
    } else {
        scratch.build(tileAnimations);
    }
    if (table->empty()) return nullptr;
    table->set_time(timeMs);
    return table;
}

}  // namespace fa::render
