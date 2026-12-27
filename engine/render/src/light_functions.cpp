#include "light_functions.h"

#include <algorithm>

namespace fa::render {

int LightFunctionSlots::request(const LightFunctionContent& content, const Json& params, std::uint64_t frame) {
    int stale = -1, same = 0;
    for (int i = 0; i < size(); ++i) {
        LightFunctionSlot& s = slots_[std::size_t(i)];
        if (s.what == content) {
            s.lastUsed = frame;
            return i;
        }
        if (s.what.cube() != content.cube()) continue;
        ++same;
        if (s.lastUsed + 1 < frame && (stale < 0 || s.lastUsed < slots_[std::size_t(stale)].lastUsed)) stale = i;
    }
    if (stale < 0) {
        if (same >= (content.cube() ? kMaxLightFunctionCubes : kMaxLightFunctionTiles)) return -1;
        stale = size();
        slots_.emplace_back();
    }
    LightFunctionSlot& s = slots_[std::size_t(stale)];
    s = LightFunctionSlot{};
    s.what = content;
    s.params = params;
    s.lastUsed = frame;
    return stale;
}

std::vector<int> LightFunctionSlots::take_due(const std::vector<LightFunctionWanted>& wanted, int bake, float time,
                                              int already) {
    std::vector<int> must, may;
    std::vector<char> seen(slots_.size(), 0);
    for (const LightFunctionWanted& w : wanted) {
        if (w.slot < 0 || w.slot >= size() || seen[std::size_t(w.slot)]) continue;
        seen[std::size_t(w.slot)] = 1;
        const LightFunctionSlot& s = slots_[std::size_t(w.slot)];
        if (s.drawnBake != bake || s.generation != w.generation)
            must.push_back(w.slot);
        else if (w.animated && s.drawnTime != time)
            may.push_back(w.slot);
    }
    std::sort(may.begin(), may.end(), [this](int a, int b) {
        const std::uint64_t da = slots_[std::size_t(a)].drawnAt, db = slots_[std::size_t(b)].drawnAt;
        return da != db ? da < db : a < b;
    });
    const int room = std::max(0, kLightFunctionDrawsPerFrame - already - int(must.size()));
    if (int(may.size()) > room) may.resize(std::size_t(room));
    must.insert(must.end(), may.begin(), may.end());
    for (int i : must) {
        LightFunctionSlot& s = slots_[std::size_t(i)];
        for (const LightFunctionWanted& w : wanted)
            if (w.slot == i) s.generation = w.generation;
        s.drawnBake = bake;
        s.drawnTime = time;
        s.drawnAt = ++draws_;
    }
    return must;
}

}  // namespace fa::render
