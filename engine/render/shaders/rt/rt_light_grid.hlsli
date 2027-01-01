// The world-space grid of lights (M125, engine/render/src/light_grid.h, docs/design/ARCHITECTURE_LIGHT_GRID.md): the lights
// that reach a point, and one of them chosen at random with a known probability. rt_light_grid.msli is the Metal twin and
// light_grid.cpp the C++ one: change the three together. The caller declares the four buffers and passes them in.
#ifndef FA_RT_LIGHT_GRID_HLSLI
#define FA_RT_LIGHT_GRID_HLSLI

#define RT_LIGHT_GRID_LEVELS 15
#define RT_LIGHT_GRID_FOUND 16  // one cell per level and the list of the lights larger than any cell

// BEGIN RtGridLight
struct RtGridLight {
    float4 posRange;
    float4 colorType;
    float4 dirCos;
    float4 axisU;
    float4 axisV;
    float cosInner;
    float extent;
    float shape;
    float power;
    uint id;
    uint flags;
    uint first;
    uint count;
};
// END RtGridLight

// BEGIN RtGridTriangle
struct RtGridTriangle {
    float4 v0Area;
    float4 e1Cdf;
    float4 e2;
};
// END RtGridTriangle

// BEGIN RtGridCell
struct RtGridCell {
    int x;
    int y;
    int z;
    uint level;
    uint first;
    uint count;
    uint total;
    float weight;
};
// END RtGridCell

// BEGIN RtGridEntry
struct RtGridEntry {
    uint light;
    float cdf;
};
// END RtGridEntry

// BEGIN RtGridParams
struct RtGridParams {
    float4 anchor;
    uint levelMask;
    uint tableMask;
    uint maxProbe;
    uint directionalCount;
    uint globalFirst;
    uint globalCount;
    uint globalTotal;
    float globalWeight;
    uint lightCount;
    uint triangleCount;
    uint globalEmitters;
    uint pad1;
};
// END RtGridParams

// A cell that holds the point: its list is entries [first, first + count), every light of it [first, first + total).
struct RtGridFound {
    uint first;
    uint count;
    uint total;
    float weight;
    uint emitters;  // how many of the total are emitters
};

struct RtGridPick {
    int light;  // -1: no light reaches the point (the directional ones are apart: lights [0, directionalCount))
    float pdf;
};

uint rt_light_grid_hash(int x, int y, int z, uint level) {
    uint h = asuint(x) * 73856093u ^ asuint(y) * 19349663u ^ asuint(z) * 83492791u ^ level * 2654435761u;
    h ^= h >> 16;
    h *= 0x7feb352du;
    h ^= h >> 15;
    return h;
}

// The lookup: the cells that hold `p`, each with its list, the lights that contribute most to it first. Returns how many.
uint rt_light_grid_cells(RtGridParams params, StructuredBuffer<RtGridCell> table, float3 p,
                         out RtGridFound found[RT_LIGHT_GRID_FOUND]) {
    for (uint k = 0; k < RT_LIGHT_GRID_FOUND; ++k) {
        found[k].first = 0;
        found[k].count = 0;
        found[k].total = 0;
        found[k].weight = 0.0;
        found[k].emitters = 0;
    }
    uint n = 0;
    // A NaN or infinite point is in no cell (by the bits: a compiler may assume there are none).
    if (any((asuint(p) & 0x7f800000u) == 0x7f800000u)) return 0;
    for (uint level = 0; level < RT_LIGHT_GRID_LEVELS; ++level) {
        if ((params.levelMask & (1u << level)) == 0) continue;
        const float inv = asfloat((129u - level) << 23);  // 2^(2 - level)
        const int3 c = int3(clamp(floor((p + params.anchor.xyz) * inv), -1.0e9, 1.0e9));
        uint s = rt_light_grid_hash(c.x, c.y, c.z, level) & params.tableMask;
        for (uint i = 0; i < params.maxProbe; ++i, s = (s + 1) & params.tableMask) {
            const RtGridCell cell = table[s];
            if (cell.total == 0) break;
            if (cell.x == c.x && cell.y == c.y && cell.z == c.z && (cell.level & 0xffu) == level) {
                found[n].first = cell.first;
                found[n].count = cell.count;
                found[n].total = cell.total;
                found[n].weight = cell.weight;
                found[n].emitters = cell.level >> 8;
                ++n;
                break;
            }
        }
    }
    if (params.globalTotal != 0) {
        found[n].first = params.globalFirst;
        found[n].count = params.globalCount;
        found[n].total = params.globalTotal;
        found[n].weight = params.globalWeight;
        found[n].emitters = params.globalEmitters;
        ++n;
    }
    return n;
}

// How many lights of a list are not emitters: they are its first entries.
uint rt_light_grid_lamps(RtGridFound f) { return f.total - min(f.emitters, f.total); }

// One light of a point whose cells are `found[0..n)` (rt_light_grid_cells), chosen by `u` in [0, 1): a cell by its weight,
// then a light of the cell by its own. `lamps`: among the lights that are not emitters alone, `pdf` the chance among those.
RtGridPick rt_light_grid_pick_found(StructuredBuffer<RtGridEntry> entries, RtGridFound found[RT_LIGHT_GRID_FOUND], uint n,
                                    float u, bool lamps) {
    RtGridPick result;
    result.light = -1;
    result.pdf = 0.0;
    if (n == 0) return result;
    // A cell's weight among the lamps alone is what the lamps, its first entries, are of its list. The cdf is read only
    // where the cell lists an emitter too (only while the path tracer draws): the others are all lamps.
    float weights[RT_LIGHT_GRID_FOUND];
    float best = 0.0;
    for (uint a = 0; a < n; ++a) {
        weights[a] = found[a].weight;
        if (lamps && found[a].emitters != 0) {
            const uint count = rt_light_grid_lamps(found[a]);
            weights[a] *= count != 0 ? entries[found[a].first + count - 1].cdf : 0.0;
        }
        best = max(best, weights[a]);
    }
    const float least = best * (1.0 / 64.0);
    float total = 0.0;
    for (uint b = 0; b < n; ++b)
        if (!lamps || rt_light_grid_lamps(found[b]) != 0) total += max(weights[b], least);
    if (!(total > 0.0)) return result;
    const float t = u * total;
    uint chosen = 0;
    float before = 0.0;
    float share = 0.0;
    float sum = 0.0;
    for (uint c = 0; c < n; ++c) {
        if (lamps && rt_light_grid_lamps(found[c]) == 0) continue;
        chosen = c;
        before = sum;
        share = max(weights[c], least);
        sum += share;
        if (t < sum) break;
    }
    const uint count = lamps ? rt_light_grid_lamps(found[chosen]) : found[chosen].total;
    const float part = lamps && found[chosen].emitters != 0 ? entries[found[chosen].first + count - 1].cdf : 1.0;
    const float v = clamp((t - before) / share, 0.0, 0.99999994) * part;
    uint lo = found[chosen].first;
    uint hi = found[chosen].first + count - 1;
    while (lo < hi) {
        const uint mid = lo + (hi - lo) / 2;
        if (entries[mid].cdf > v)
            hi = mid;
        else
            lo = mid + 1;
    }
    float prev = 0.0;
    if (lo > found[chosen].first) prev = entries[lo - 1].cdf;
    result.light = int(entries[lo].light);
    result.pdf = share / total * ((entries[lo].cdf - prev) / part);
    return result;
}

// The same at `p`.
RtGridPick rt_light_grid_pick(RtGridParams params, StructuredBuffer<RtGridCell> table,
                              StructuredBuffer<RtGridEntry> entries, float3 p, float u) {
    RtGridFound found[RT_LIGHT_GRID_FOUND];
    const uint n = rt_light_grid_cells(params, table, p, found);
    return rt_light_grid_pick_found(entries, found, n, u, false);
}

// The probability with which the pick above gives `light` (not a directional one) at the point of `found`; 0 when none of its
// cells holds it. A light is in one cell of a point at most.
float rt_light_grid_pdf(StructuredBuffer<RtGridEntry> entries, RtGridFound found[RT_LIGHT_GRID_FOUND], uint n, uint light) {
    float best = 0.0;
    for (uint a = 0; a < n; ++a) best = max(best, found[a].weight);
    const float least = best * (1.0 / 64.0);
    float total = 0.0;
    for (uint b = 0; b < n; ++b) total += max(found[b].weight, least);
    for (uint c = 0; c < n; ++c) {
        float prev = 0.0;
        for (uint i = found[c].first; i < found[c].first + found[c].total; ++i) {
            const RtGridEntry e = entries[i];
            if (e.light == light) return max(found[c].weight, least) / total * (e.cdf - prev);
            prev = e.cdf;
        }
    }
    return 0.0;
}

#endif
