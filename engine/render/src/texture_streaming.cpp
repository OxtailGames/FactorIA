#include "texture_streaming.h"

#include <algorithm>
#include <cstddef>

#include "fa/core/strings.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fa::render {

int texture_streaming_platform_budget_mb(const TextureStreamingSettings& s) {
#if defined(__EMSCRIPTEN__)
    return s.webBudgetMB;
#elif defined(__ANDROID__) || (defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE)
    return s.mobileBudgetMB;
#else
    return s.budgetMB;
#endif
}

Json texture_streaming_to_json(const TextureStreamingSettings& s) {
    Json j = Json::object();
    j["enabled"] = s.enabled;
    j["budgetMB"] = s.budgetMB;
    j["mobileBudgetMB"] = s.mobileBudgetMB;
    j["webBudgetMB"] = s.webBudgetMB;
    return j;
}

Result<TextureStreamingSettings> parse_texture_streaming_settings(const Json& j, std::string_view where) {
    if (!j.is_object())
        return make_error(std::string(where) +
                              ": expected an object like {\"enabled\": true, \"budgetMB\": 512}, got " +
                              describe_json_value(j),
                          "Every key is optional: enabled, budgetMB, mobileBudgetMB, webBudgetMB.");
    static const std::vector<std::string> keys = {"enabled", "budgetMB", "mobileBudgetMB", "webBudgetMB"};
    for (auto e = j.begin(); e != j.end(); ++e)
        if (std::find(keys.begin(), keys.end(), e.key()) == keys.end())
            return make_error(std::string(where) + "/" + e.key() + ": '" + e.key() +
                                  "' is not a texture streaming setting",
                              did_you_mean(e.key(), keys));
    TextureStreamingSettings s;
    if (auto it = j.find("enabled"); it != j.end()) {
        if (!it->is_boolean())
            return make_error(
                std::string(where) + "/enabled: expected true or false, got " + describe_json_value(*it),
                "true streams the mip levels of textures; false (the default) loads every texture whole.");
        s.enabled = it->get<bool>();
    }
    int* const budgets[] = {&s.budgetMB, &s.mobileBudgetMB, &s.webBudgetMB};
    for (std::size_t i = 0; i < 3; ++i) {
        auto it = j.find(keys[i + 1]);
        if (it == j.end()) continue;
        const double v = it->is_number() ? it->get<double>() : -1.0;
        if (!(v >= kTextureStreamingMinMB && v <= kTextureStreamingMaxMB))
            return make_error(std::string(where) + "/" + keys[i + 1] + ": expected a number of megabytes from " +
                                  std::to_string(kTextureStreamingMinMB) + " to " +
                                  std::to_string(kTextureStreamingMaxMB) + ", got " + describe_json_value(*it),
                              "It is the video memory the streamed textures may take: 512 suits a desktop game.");
        *budgets[i] = int(v);
    }
    return s;
}

int stream_tail_level(int width, int height, int levels) {
    int level = 0;
    while (level + 1 < levels && std::max(width >> level, height >> level) > kStreamTailSide) ++level;
    return level;
}

void set_level_bytes(StreamEntry& e, int blockBytes) {
    e.levels = std::clamp(e.levels, 1, kStreamMaxLevels);
    for (int first = 0; first < e.levels; ++first) {
        const bool blocks =
            blockBytes > 0 && std::max(e.width >> first, 1) % 4 == 0 && std::max(e.height >> first, 1) % 4 == 0;
        std::uint64_t total = 0;
        for (int i = first; i < e.levels; ++i) {
            const std::uint64_t w = std::uint64_t(std::max(e.width >> i, 1)),
                                h = std::uint64_t(std::max(e.height >> i, 1));
            total += blocks ? ((w + 3) / 4) * ((h + 3) / 4) * std::uint64_t(blockBytes) : w * h * 4;
        }
        e.from[std::size_t(first)] = total;
    }
    e.tail = stream_tail_level(e.width, e.height, e.levels);
}

namespace {

std::uint64_t bytes_at(const StreamEntry& e, int level) { return e.from[std::size_t(level)]; }

// Least useful first: the lower priority, then the longer since it was last asked at its level, then the path.
bool less_useful(const StreamEntry* a, const StreamEntry* b) {
    if (a->priority != b->priority) return a->priority < b->priority;
    if (a->heldFrame != b->heldFrame) return a->heldFrame < b->heldFrame;
    return a->key < b->key;
}

void erase_from(std::vector<StreamEntry*>& list, const StreamEntry* e) { std::erase(list, e); }

}  // namespace

void TextureStreamer::set_budget(std::uint64_t bytes) {
    if (budget_ == bytes) return;
    budget_ = bytes;
    dirty_ = true;
}

void TextureStreamer::add(StreamEntry& e) {
    e.resident = std::clamp(e.resident, 0, e.tail);
    e.wanted = e.target = e.pinned ? 0 : e.resident;
    e.recent = e.tail;
    e.pending = -1;
    e.heldFrame = frame_;
    ++count_;
    tails_ += bytes_at(e, e.tail);
    resident_ += bytes_at(e, e.resident);
    if (e.pinned || e.resident < e.tail) list_raised(e);
    if (e.resident != e.target) list_unsettled(e);
    dirty_ = true;
}

void TextureStreamer::remove(StreamEntry& e) {
    --count_;
    tails_ -= bytes_at(e, e.tail);
    resident_ -= bytes_at(e, e.resident);
    if (e.pending >= 0) --loading_;
    if (e.failed) --failed_;
    erase_from(touched_, &e);
    erase_from(order_, &e);
    if (e.raised) erase_from(raised_, &e);
    if (e.unsettled) erase_from(unsettled_, &e);
    e.raised = e.unsettled = false;
    dirty_ = true;
}

void TextureStreamer::want(StreamEntry& e, int level) {
    level = std::clamp(level, 0, e.tail);
    if (e.seenFrame != frame_) {
        e.seenFrame = frame_;
        e.seen = level;
        touched_.push_back(&e);
    } else {
        e.seen = std::min(e.seen, level);
    }
}

void TextureStreamer::list_raised(StreamEntry& e) {
    if (e.raised) return;
    e.raised = true;
    raised_.push_back(&e);
}

void TextureStreamer::list_unsettled(StreamEntry& e) {
    if (e.unsettled) return;
    e.unsettled = true;
    unsettled_.push_back(&e);
}

void TextureStreamer::pin(StreamEntry& e) {
    if (e.pinned) return;
    e.pinned = true;
    e.wanted = 0;
    list_raised(e);
    dirty_ = true;
}

void TextureStreamer::set_priority(StreamEntry& e, int priority) {
    if (e.priority == priority) return;
    e.priority = priority;
    dirty_ = true;
}

void TextureStreamer::begin_frame() {
    for (StreamEntry* e : touched_) {
        if (e->pinned) continue;
        if (e->seen <= e->wanted) {  // still needed, or finer: at once
            if (e->seen < e->wanted) {
                e->wanted = e->seen;
                dirty_ = true;
                if (e->wanted < e->tail) list_raised(*e);
            }
            e->heldFrame = frame_;
            e->recent = e->tail;
        } else {
            e->recent = std::min(e->recent, e->seen);
        }
    }
    touched_.clear();
    ++frame_;
    retiring_[frame_ % kStreamRetireFrames] = 0;
    // A level that has not been asked for in a while drops to the finest asked since.
    for (StreamEntry* e : raised_) {
        if (e->pinned || e->wanted >= e->tail || frame_ - e->heldFrame < kStreamDropFrames) continue;
        e->wanted = e->recent;
        e->recent = e->tail;
        e->heldFrame = frame_;
        dirty_ = true;
    }
    if (dirty_) plan();
}

void TextureStreamer::plan() {
    dirty_ = false;
    std::uint64_t total = tails_;
    order_.clear();
    for (StreamEntry* e : raised_) {
        e->target = e->pinned ? 0 : e->wanted;
        total += bytes_at(*e, e->target) - bytes_at(*e, e->tail);
        if (!e->pinned && e->target < e->tail) order_.push_back(e);
    }
    if (total > budget_) {
        std::sort(order_.begin(), order_.end(), less_useful);
        // Each pass takes one level from the textures, the least useful first, until the rest fits.
        for (bool dropped = true; dropped && total > budget_;) {
            dropped = false;
            for (StreamEntry* e : order_) {
                if (total <= budget_) break;
                if (e->target >= e->tail) continue;
                total -= bytes_at(*e, e->target) - bytes_at(*e, e->target + 1);
                ++e->target;
                dropped = true;
            }
        }
    }
    // Back to the tail with nothing to hold: out of the raised list.
    std::erase_if(raised_, [this](StreamEntry* e) {
        if (e->resident != e->target) list_unsettled(*e);
        if (e->pinned || e->wanted < e->tail || e->resident < e->tail) return false;
        e->raised = false;
        return true;
    });
}

StreamEntry* TextureStreamer::next(std::uint64_t uploaded, std::uint64_t uploadLimit) {
    StreamEntry* drop = nullptr;
    StreamEntry* add = nullptr;
    std::uint64_t retiring = 0;
    for (const std::uint64_t r : retiring_) retiring += r;
    std::erase_if(unsettled_, [](StreamEntry* e) {
        if (e->resident != e->target || e->pending >= 0) return false;
        e->unsettled = false;
        return true;
    });
    for (StreamEntry* e : unsettled_) {
        if (e->pending >= 0 || e->failed || !e->ready || e->resident == e->target) continue;
        const std::uint64_t bytes = bytes_at(*e, e->target);
        if (uploaded > 0 && (bytes > uploadLimit || uploaded > uploadLimit - bytes)) continue;
        if (e->target > e->resident) {
            if (!drop || less_useful(e, drop)) drop = e;
        } else {
            // It must fit with the image it replaces gone, and with the ones still in flight.
            if (!e->pinned && resident_ - bytes_at(*e, e->resident) + bytes + retiring > budget_) continue;
            if (!add || less_useful(add, e)) add = e;
        }
    }
    return drop ? drop : add;
}

void TextureStreamer::loading(StreamEntry& e, int level) {
    if (e.pending < 0) ++loading_;
    e.pending = level;
    list_unsettled(e);
}

void TextureStreamer::loaded(StreamEntry& e, int level) {
    if (e.pending >= 0) --loading_;
    e.pending = -1;
    retiring_[frame_ % kStreamRetireFrames] += bytes_at(e, e.resident);
    ++swaps_;
    set_resident(e, level);
}

void TextureStreamer::force(StreamEntry& e, int level) {
    level = std::clamp(level, 0, e.tail);
    if (level < e.resident) retiring_[frame_ % kStreamRetireFrames] += bytes_at(e, e.resident);
    if (level <= e.wanted) {  // held as if something had just asked for it
        if (level < e.wanted) dirty_ = true;
        e.wanted = level;
        e.heldFrame = frame_;
        if (level < e.target) {
            dirty_ = true;  // past what the budget had allowed: the others yield at the next plan
            e.target = level;
        }
    }
    set_resident(e, level);
}

void TextureStreamer::cancelled(StreamEntry& e) {
    if (e.pending >= 0) --loading_;
    e.pending = -1;
}

void TextureStreamer::set_resident(StreamEntry& e, int level) {
    level = std::clamp(level, 0, e.tail);
    resident_ += bytes_at(e, level);
    resident_ -= bytes_at(e, e.resident);
    e.resident = level;
    if (level < e.tail) list_raised(e);
    if (e.resident != e.target) list_unsettled(e);
    if (e.raised && !e.pinned && e.wanted >= e.tail && level >= e.tail) dirty_ = true;  // out of the list
}

void TextureStreamer::fail(StreamEntry& e) {
    if (e.pending >= 0) --loading_;
    e.pending = -1;
    if (!e.failed) ++failed_;
    e.failed = true;
}

TextureStreamingStats TextureStreamer::stats() const {
    TextureStreamingStats s;
    s.enabled = true;
    s.textures = count_;
    s.residentBytes = resident_;
    s.budgetBytes = budget_;
    s.swaps = swaps_;
    s.failed = failed_;
    s.wantedBytes = tails_;
    for (const StreamEntry* e : raised_) s.wantedBytes += bytes_at(*e, e->wanted) - bytes_at(*e, e->tail);
    for (const StreamEntry* e : unsettled_)
        if (e->resident != e->target && !e->failed) ++s.pending;
    return s;
}

}  // namespace fa::render
