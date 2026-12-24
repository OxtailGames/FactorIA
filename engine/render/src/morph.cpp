#include "morph.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <mutex>

#include "fa/scene/components.h"
#include "render_internal.h"

namespace fa::render {

namespace {
float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }

std::uint64_t fnv(std::uint64_t h, std::string_view s) {
    for (const char c : s) {
        h ^= std::uint8_t(c);
        h *= 0x100000001b3ull;
    }
    h ^= 0xff;  // a separator: ["ab", "c"] and ["a", "bc"] differ
    h *= 0x100000001b3ull;
    return h;
}
}  // namespace

MorphImage morph_pack_image(const MorphData& d, int maxSide) {
    MorphImage img;
    const int side = maxSide > 0 ? maxSide : 4096;
    const std::size_t verts = std::size_t(std::max(0, d.vertices));
    const bool normals = d.hasNormals && d.normals.size() >= std::size_t(std::max(0, d.targets)) * verts * 3;
    const bool tangents = d.hasTangents && d.tangents.size() >= std::size_t(std::max(0, d.targets)) * verts * 3;
    img.flags = (normals ? kMorphFlagNormals : 0) | (tangents ? kMorphFlagTangents : 0);
    img.stride = 1 + (normals ? 1 : 0) + (tangents ? 1 : 0);
    // The targets whose positions are there, at most kMorphMaxTargets, and as many of those as fit side * side texels.
    int targets = std::min(d.targets, kMorphMaxTargets);
    if (verts == 0) targets = 0;
    while (targets > 0 && d.positions.size() < std::size_t(targets) * verts * 3) --targets;
    const std::uint64_t perTarget = std::uint64_t(verts) * std::uint64_t(img.stride);
    const std::uint64_t capacity = std::uint64_t(side) * std::uint64_t(side);
    if (perTarget > 0 && std::uint64_t(targets) * perTarget > capacity) targets = int(capacity / perTarget);
    img.dropped = targets < d.targets;
    img.targets = targets;
    if (targets <= 0) return img;
    const std::uint64_t texels = std::uint64_t(targets) * perTarget;
    int width = std::min(kMorphMinWidth, side);
    while (width < side && (texels + std::uint64_t(width) - 1) / std::uint64_t(width) > std::uint64_t(side)) width *= 2;
    width = std::min(width, side);
    img.width = width;
    img.rows = int((texels + std::uint64_t(width) - 1) / std::uint64_t(width));
    img.texels.assign(std::size_t(img.rows) * std::size_t(width) * 4, 0.0f);
    float maxDelta2 = 0.0f;
    for (std::size_t t = 0; t < std::size_t(targets); ++t)
        for (std::size_t v = 0; v < verts; ++v) {
            const std::size_t src = (t * verts + v) * 3;
            float* out = img.texels.data() + (t * verts + v) * std::size_t(img.stride) * 4;
            const float px = finite_or_zero(d.positions[src]), py = finite_or_zero(d.positions[src + 1]),
                        pz = finite_or_zero(d.positions[src + 2]);
            out[0] = px;
            out[1] = py;
            out[2] = pz;
            maxDelta2 = std::max(maxDelta2, px * px + py * py + pz * pz);
            out += 4;
            if (normals) {
                for (int c = 0; c < 3; ++c) out[c] = finite_or_zero(d.normals[src + std::size_t(c)]);
                out += 4;
            }
            if (tangents)
                for (int c = 0; c < 3; ++c) out[c] = finite_or_zero(d.tangents[src + std::size_t(c)]);
        }
    img.maxDelta = std::sqrt(maxDelta2);
    return img;
}

std::uint64_t morph_names_key(const Json& names, const std::vector<std::string>& targets) {
    std::uint64_t h = 0xcbf29ce484222325ull;
    if (names.is_array()) {
        h ^= std::uint64_t(names.size()) * 0x9e3779b97f4a7c15ull;
        for (std::size_t i = 0; i < names.size(); ++i)
            h = fnv(h, names[i].is_string() ? std::string_view(names[i].get_ref<const std::string&>())
                                            : std::string_view("\x01"));
    }
    h = fnv(h, "\x02");  // between the two lists
    h ^= std::uint64_t(targets.size()) * 0xc2b2ae3d27d4eb4full;
    for (const std::string& t : targets) h = fnv(h, t);
    return h;
}

void morph_map_names(const Json& names, const std::vector<std::string>& targets, MorphNameMap& map) {
    map.key = morph_names_key(names, targets);
    map.index.assign(targets.size(), -1);
    if (!names.is_array() || names.empty()) {
        for (std::size_t t = 0; t < targets.size(); ++t) map.index[t] = int(t);
        return;
    }
    for (std::size_t t = 0; t < targets.size(); ++t)
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i].is_string() && names[i].get_ref<const std::string&>() == targets[t]) {
                map.index[t] = int(i);
                break;
            }
}

void morph_resolve_weights(const MorphWeights* w, const MorphNameMap* map, const std::vector<float>& defaults,
                           int targets, std::vector<float>& out) {
    const std::size_t n = std::size_t(std::max(0, targets));
    out.assign(n, 0.0f);
    if (!w) {
        for (std::size_t t = 0; t < n && t < defaults.size(); ++t) out[t] = finite_or_zero(defaults[t]);
        return;
    }
    for (std::size_t t = 0; t < n; ++t) {
        const int i = map && t < map->index.size() ? map->index[t] : int(t);
        if (i >= 0 && std::size_t(i) < w->weights.size()) out[t] = finite_or_zero(w->weights[std::size_t(i)]);
    }
}

void morph_pick(const std::vector<float>& weights, int maxActive, MorphActive& out) {
    const int cap = std::clamp(maxActive, 1, kMorphMaxActive);
    std::array<int, kMorphMaxTargets> cand{};  // every kept target may have a weight
    int n = 0;
    for (std::size_t t = 0; t < weights.size() && t < std::size_t(kMorphMaxTargets); ++t)
        if (weights[t] != 0.0f && std::isfinite(weights[t])) cand[std::size_t(n++)] = int(t);
    if (n > cap) {
        // The largest |weight| first, the lower index on a tie: a strict order, so the pick is the same on every machine.
        std::partial_sort(cand.begin(), cand.begin() + cap, cand.begin() + n, [&](int a, int b) {
            const float wa = std::fabs(weights[std::size_t(a)]), wb = std::fabs(weights[std::size_t(b)]);
            return wa != wb ? wa > wb : a < b;
        });
        n = cap;
        std::sort(cand.begin(), cand.begin() + n);
    }
    out.count = n;
    for (int i = 0; i < n; ++i) {
        out.target[std::size_t(i)] = cand[std::size_t(i)];
        out.weight[std::size_t(i)] = weights[std::size_t(cand[std::size_t(i)])];
    }
}

void morph_pick_part(const MorphWeights* w, const Json& meshNames, const MorphData& md, int targets, int maxActive,
                     MorphNameMap* map, std::vector<float>& scratch, MorphActive& out) {
    const MorphNameMap* use = nullptr;
    if (w && map) {
        const Json& names = w->names.is_array() && !w->names.empty() ? w->names : meshNames;
        if (map->index.size() != md.names.size() || map->key != morph_names_key(names, md.names))
            morph_map_names(names, md.names, *map);
        use = map;
    }
    morph_resolve_weights(w, use, md.defaultWeights, targets, scratch);
    morph_pick(scratch, maxActive, out);
}

void morph_pack_header(const MorphActive& a, int vertices, int width, int flags, float* out) {
    out[0] = float(a.count);
    out[1] = float(vertices);
    out[2] = float(width);
    out[3] = float(flags);
    float* pairs = out + 4;
    for (int i = 0; i < (a.count + 1) / 2 * 2; ++i) {
        const bool used = i < a.count;
        pairs[i * 2] = used ? float(a.target[std::size_t(i)]) : 0.0f;
        pairs[i * 2 + 1] = used ? a.weight[std::size_t(i)] : 0.0f;
    }
}

bool morph_weight_sum(const MorphWeights* w, const Json& meshNames, const MorphData& md, int targets, float& sum) {
    sum = 0.0f;
    // The weights the draw resolves (the same names rule as morph_pick_part), so two targets with one name count twice, as they blend. The
    // name mapping is cached in the MorphData by its key (a few entries: one per distinct names list), so a crowd pays a hash, not
    // targets x names compares, per call. mesh_cull_bounds runs in the parallel gather jobs: the cache has its lock.
    MorphNameMap map;
    const MorphNameMap* use = nullptr;
    const Json* namesOf = w ? (w->names.is_array() && !w->names.empty() ? &w->names : &meshNames) : nullptr;
    if (namesOf && namesOf->is_array() &&
        !namesOf->empty()) {  // no names list: the identity, morph_resolve_weights' own
        const Json& names = *namesOf;
        const std::uint64_t key = morph_names_key(names, md.names);
        std::shared_ptr<const std::vector<int>> found;
        {
            std::lock_guard<std::mutex> lock(md.sumCache.mutex);
            for (const auto& kv : md.sumCache.maps)
                if (kv.first == key && kv.second->size() == md.names.size()) found = kv.second;
        }
        if (!found) {
            morph_map_names(names, md.names, map);
            auto made = std::make_shared<const std::vector<int>>(map.index);
            std::lock_guard<std::mutex> lock(md.sumCache.mutex);
            for (const auto& kv : md.sumCache.maps)  // another culling job may have added it meanwhile
                if (kv.first == key && kv.second->size() == md.names.size()) found = kv.second;
            if (!found) {
                if (md.sumCache.maps.size() >= 8)
                    md.sumCache.maps.clear();  // a bound, not a policy: 8 names lists on one part is already rare
                md.sumCache.maps.emplace_back(key, made);
                found = made;
            }
        }
        map.index = *found;
        use = &map;
    }
    std::vector<float> resolved;
    morph_resolve_weights(w, use, md.defaultWeights, targets, resolved);
    bool any = false;
    for (const float v : resolved)
        if (v != 0.0f) {
            any = true;
            sum += std::fabs(v);
        }
    return any;
}

}  // namespace fa::render
