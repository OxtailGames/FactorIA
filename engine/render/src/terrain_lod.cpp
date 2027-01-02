#include "terrain_lod.h"

#include <algorithm>
#include <cmath>
#include <iterator>

namespace fa::render {

namespace {

// Nodes of a terrain whose distances are made from the larger of its two cell sizes.
float node_size(const TerrainGrid& g, int level) {
    return float(kTerrainPatchCells << level) * std::max(g.cellX, g.cellZ);
}

// The distance on the ground plane (x, z) from `p` to the footprint of a box: the height of the camera and of the node play no part, so
// the diagonal of a node that two neighbours of different levels must stay within is its horizontal one, whatever the terrain's relief.
float footprint_distance(Vec3 bmin, Vec3 bmax, Vec3 p) {
    const float dx = std::max({bmin.x - p.x, 0.0f, p.x - bmax.x});
    const float dz = std::max({bmin.z - p.z, 0.0f, p.z - bmax.z});
    return std::sqrt(dx * dx + dz * dz);
}

}  // namespace

int TerrainGrid::levels() const {
    if (samples < kTerrainMinSamples) return 0;
    int tiles = std::max(cells() / kTerrainPatchCells, 1), n = 1;
    while (tiles > 1) {
        tiles >>= 1;
        ++n;
    }
    return n;
}

TerrainGrid terrain_grid_of(const Terrain3D& t, int samples) {
    TerrainGrid g;
    g.samples = samples;
    const float cells = float(std::max(samples - 1, 1));
    g.cellX = std::max(t.size.x, 0.001f) / cells;
    g.cellZ = std::max(t.size.y, 0.001f) / cells;
    g.heightScale = t.heightScale;
    g.heightOffset = t.heightOffset;
    return g;
}

// ---- the box of every node ----

void TerrainTileBounds::recompute_tile0(const fa::TerrainHeights& h, int tx, int ty) {
    std::uint16_t lo = 65535, hi = 0;
    const int c0 = tx * kTerrainPatchCells, r0 = ty * kTerrainPatchCells;
    for (int r = r0; r <= r0 + kTerrainPatchCells; ++r) {
        const std::uint16_t* row = h.data.data() + std::size_t(r) * std::size_t(h.samples);
        for (int c = c0; c <= c0 + kTerrainPatchCells; ++c) {
            lo = std::min(lo, row[c]);
            hi = std::max(hi, row[c]);
        }
    }
    min_[0][index(0, tx, ty)] = lo;
    max_[0][index(0, tx, ty)] = hi;
}

void TerrainTileBounds::recompute_parent(int level, int tx, int ty) {
    std::uint16_t lo = 65535, hi = 0;
    for (int dy = 0; dy < 2; ++dy)
        for (int dx = 0; dx < 2; ++dx) {
            lo = std::min(lo, min_raw(level - 1, tx * 2 + dx, ty * 2 + dy));
            hi = std::max(hi, max_raw(level - 1, tx * 2 + dx, ty * 2 + dy));
        }
    min_[std::size_t(level)][index(level, tx, ty)] = lo;
    max_[std::size_t(level)][index(level, tx, ty)] = hi;
}

void TerrainTileBounds::build(const fa::TerrainHeights& h) {
    levelDims_.clear();
    min_.clear();
    max_.clear();
    samples_ = 0;
    TerrainGrid g;
    g.samples = h.samples;
    if (!h.valid() || g.levels() == 0) return;
    samples_ = h.samples;
    int tiles = h.cells() / kTerrainPatchCells;
    for (int l = 0; l < g.levels(); ++l) {
        levelDims_.push_back(tiles);
        min_.emplace_back(std::size_t(tiles) * std::size_t(tiles), std::uint16_t(0));
        max_.emplace_back(std::size_t(tiles) * std::size_t(tiles), std::uint16_t(0));
        tiles = std::max(tiles / 2, 1);
    }
    for (int ty = 0; ty < levelDims_[0]; ++ty)
        for (int tx = 0; tx < levelDims_[0]; ++tx) recompute_tile0(h, tx, ty);
    for (int l = 1; l < levels(); ++l)
        for (int ty = 0; ty < levelDims_[std::size_t(l)]; ++ty)
            for (int tx = 0; tx < levelDims_[std::size_t(l)]; ++tx) recompute_parent(l, tx, ty);
}

void TerrainTileBounds::update(const fa::TerrainHeights& h, fa::TerrainRect rect) {
    if (!built() || h.samples != samples_) {
        build(h);
        return;
    }
    rect.c0 = std::max(rect.c0, 0);
    rect.r0 = std::max(rect.r0, 0);
    rect.c1 = std::min(rect.c1, samples_ - 1);
    rect.r1 = std::min(rect.r1, samples_ - 1);
    if (rect.empty()) return;
    const int tiles0 = levelDims_[0];
    // A sample on the border of two tiles belongs to both.
    int x0 = rect.c0 > 0 ? (rect.c0 - 1) / kTerrainPatchCells : 0,
        x1 = std::min(rect.c1 / kTerrainPatchCells, tiles0 - 1);
    int y0 = rect.r0 > 0 ? (rect.r0 - 1) / kTerrainPatchCells : 0,
        y1 = std::min(rect.r1 / kTerrainPatchCells, tiles0 - 1);
    for (int ty = y0; ty <= y1; ++ty)
        for (int tx = x0; tx <= x1; ++tx) recompute_tile0(h, tx, ty);
    for (int l = 1; l < levels(); ++l) {
        x0 >>= 1;
        x1 >>= 1;
        y0 >>= 1;
        y1 >>= 1;
        for (int ty = y0; ty <= y1; ++ty)
            for (int tx = x0; tx <= x1; ++tx) recompute_parent(l, tx, ty);
    }
}

// ---- ranges and morph ----

TerrainLodRanges TerrainLodRanges::make(const TerrainGrid& g, int levels, float lodQuality) {
    TerrainLodRanges r;
    const float q = std::isfinite(lodQuality) ? std::clamp(lodQuality, 0.1f, 4.0f) : 1.0f;
    const int count = std::max(levels, 1);
    // Below 1 the finest levels are not drawn at all (each halving of the quality drops one: nodes of twice the size, so half the
    // detail); from 1 up the ranges grow with the quality.
    const int skipped = q >= 1.0f ? 0 : std::clamp(int(std::lround(std::log2(1.0f / q))), 0, count - 1);
    const float qEff = q * float(1 << skipped);
    float prev = 0.0f;
    for (int l = 0; l < count; ++l) {
        if (l < skipped) {
            r.range.push_back(0.0f);
            continue;
        }
        const float s = node_size(g, l);
        // Three node sizes of the level, scaled by the quality; and never less than three node sizes more than the level below. Then
        // two neighbours in the selection are never more than one level apart, and where a node of level l + 1 meets one of level l
        // the vertices of the coarse node's shared edge have not started to morph (their distance is below its morph start: the
        // finer node's parent was within range[l], and its diagonal is 1.42 node sizes, less than half of the gap), so the finer
        // node's fully morphed edge is the coarse node's edge exactly.
        const float levelRange = std::max(3.0f * s * qEff, prev + 3.0f * s);
        r.range.push_back(levelRange);
        prev = levelRange;
    }
    return r;
}

float TerrainLodRanges::morph_start(int level) const {
    const float before = level > 0 ? range[std::size_t(level - 1)] : 0.0f;
    return before + 0.5f * (range[std::size_t(level)] - before);
}

float TerrainLodRanges::morph(int level, float distance) const {
    const float a = morph_start(level), b = morph_end(level);
    if (!(b > a)) return distance >= b ? 1.0f : 0.0f;
    return std::clamp((distance - a) / (b - a), 0.0f, 1.0f);
}

// ---- selection ----

void terrain_node_box(const TerrainGrid& g, const TerrainNode& n, Vec3& bmin, Vec3& bmax) {
    const int span = n.cells();
    bmin = {g.x_of(float(n.first_column())), g.y_of(float(n.minRaw)), g.z_of(float(n.first_row()))};
    bmax = {g.x_of(float(n.first_column() + span)), g.y_of(float(n.maxRaw)), g.z_of(float(n.first_row() + span))};
    if (bmax.y < bmin.y)
        std::swap(bmin.y, bmax.y);  // a negative heightScale cannot happen (0..100000) but the box must stay valid
}

// ---- relief ----

float TerrainReliefView::range(int j) const {
    float r = 0.0f;
    // Three node sizes of each level past the finer ones, the rule of TerrainLodRanges, so neighbours are one level apart at most
    // and a node's edge has not started to morph where a finer node has finished.
    for (int i = levels; i >= std::max(j, 1); --i) r += 3.0f * float(kTerrainPatchCells >> i) * cell;
    return j > levels ? 0.0f : r;
}

float TerrainReliefView::spacing(float d) const {
    if (levels <= 0) return cell;
    return cell / float(1 << levels) * std::max(1.0f, d / range(levels));
}

float TerrainReliefView::fade(float d) const {
    const float a = 0.7f * distance, b = distance;
    if (!(b > a)) return 0.0f;
    const float t = std::clamp((d - a) / (b - a), 0.0f, 1.0f);
    return 1.0f - t * t * (3.0f - 2.0f * t);
}

namespace {

// The walk behind terrain_relief_triangles: milliseconds with small cells and a long distance.
std::uint64_t walk_relief_triangles(float cell, int levels, float distance) {
    TerrainReliefView v;
    v.levels = std::min(levels, kTerrainMaxFineLevels);
    v.cell = cell;
    v.distance = distance;
    float split[kTerrainMaxFineLevels]{};  // a node of fine level j splits when it is nearer than split[j]
    for (int j = 0; j < v.levels; ++j) split[j] = std::min(v.range(j + 1), distance);
    const float n0 = float(kTerrainPatchCells) * cell;
    struct Walker {
        const float* split;
        int levels;
        float camX = 0.0f, camZ = 0.0f;
        std::uint64_t leaves(float x, float z, float size, int j) const {
            const float dx = std::max({x - camX, 0.0f, camX - (x + size)}),
                        dz = std::max({z - camZ, 0.0f, camZ - (z + size)});
            if (j >= levels || !(dx * dx + dz * dz < split[j] * split[j])) return j > 0 ? 1 : 0;
            std::uint64_t n = 0;
            const float half = 0.5f * size;
            for (int k = 0; k < 4; ++k) n += leaves(x + float(k & 1) * half, z + float(k >> 1) * half, half, j + 1);
            return n;
        }
    } walker{split, v.levels};
    const int reach = int(std::min(std::ceil(distance / n0), 24.0f)) + 1;
    std::uint64_t worst = 0;
    // The places of the camera inside one level 0 node: the lattice repeats, and mirrors give the other half.
    for (int a = 0; a <= 4; ++a)
        for (int b = 0; b <= 4; ++b) {
            walker.camX = n0 * float(a) / 8.0f;
            walker.camZ = n0 * float(b) / 8.0f;
            std::uint64_t n = 0;
            for (int z = -reach; z <= reach; ++z)
                for (int x = -reach; x <= reach; ++x) n += walker.leaves(float(x) * n0, float(z) * n0, n0, 0);
            worst = std::max(worst, n);
        }
    return worst * std::uint64_t(kTerrainTrianglesPerNode);
}

}  // namespace

std::uint64_t terrain_relief_triangles(float cell, int levels, float distance) {
    if (levels <= 0 || !(cell > 0.0f) || !(distance > 0.0f)) return 0;
    // Every terrain asks for up to five of these a frame with numbers that seldom change: the last answers are kept.
    struct Answer {
        float cell = 0.0f, distance = 0.0f;
        int levels = 0;
        std::uint64_t triangles = 0;
    };
    thread_local Answer kept[32];
    thread_local std::size_t next = 0;
    for (const Answer& a : kept)
        if (a.levels == levels && a.cell == cell && a.distance == distance) return a.triangles;
    Answer& a = kept[next++ % std::size(kept)];
    a = {cell, distance, levels, walk_relief_triangles(cell, levels, distance)};
    return a.triangles;
}

TerrainReliefView terrain_relief_view(const TerrainGrid& g, const TerrainLodRanges& ranges,
                                      const fa::TerrainReliefLayers& layers, float distance, int triangleBudget,
                                      Vec3 cameraLocal) {
    TerrainReliefView v;
    v.camera = cameraLocal;
    v.cell = std::max(g.cellX, g.cellZ);
    v.amplitude = layers.amplitude();
    if (ranges.range.empty() || !(ranges.range[0] > 0.0f) || triangleBudget <= 0 || !(v.amplitude > 0.0f) ||
        !std::isfinite(distance))
        return v;
    // Level 0 starts to morph toward level 1 at morph_start(0): the relief is gone before that.
    v.distance = std::min(distance, ranges.morph_start(0));
    const float target = layers.smallest_tile() / 32.0f;
    int k = 0;
    while (k < kTerrainMaxFineLevels && v.cell / float(1 << k) > target) ++k;
    while (k > 0 && terrain_relief_triangles(v.cell, k, v.distance) > std::uint64_t(triangleBudget)) --k;
    v.levels = k;
    v.on = v.distance > 0.0f;
    return v;
}

void select_terrain_nodes(const TerrainGrid& g, const TerrainTileBounds& bounds, const TerrainLodRanges& ranges,
                          Vec3 cameraLocal, const std::function<bool(Vec3, Vec3)>& visible, TerrainSelection& out,
                          const TerrainReliefView* relief) {
    if (relief && !relief->on) relief = nullptr;
    out.nodes.clear();
    out.visited = 0;
    if (!bounds.built() || ranges.range.size() < std::size_t(bounds.levels())) return;
    struct Walker {
        const TerrainGrid& g;
        const TerrainTileBounds& b;
        const TerrainLodRanges& r;
        Vec3 cam;
        const std::function<bool(Vec3, Vec3)>& visible;
        TerrainSelection& out;
        const TerrainReliefView* relief;
        bool seen(Vec3 lo, Vec3 hi) const {
            if (!visible) return true;
            const float a = relief ? relief->amplitude : 0.0f;
            return visible({lo.x, lo.y - a, lo.z}, {hi.x, hi.y + a, hi.z});
        }
        // A node of level 0 or under: split while the camera is nearer than what its children reach.
        void refine(const TerrainNode& n) {
            Vec3 lo, hi;
            terrain_node_box(g, n, lo, hi);
            if (n.fine < relief->levels &&
                footprint_distance(lo, hi, cam) < std::min(relief->range(n.fine + 1), relief->distance)) {
                for (int dy = 0; dy < 2; ++dy)
                    for (int dx = 0; dx < 2; ++dx) {
                        TerrainNode c = n;
                        c.fine = std::uint8_t(n.fine + 1);
                        c.tx = std::uint16_t(int(n.tx) * 2 + dx);
                        c.ty = std::uint16_t(int(n.ty) * 2 + dy);
                        ++out.visited;
                        Vec3 clo, chi;
                        terrain_node_box(g, c, clo, chi);
                        if (seen(clo, chi)) refine(c);
                    }
                return;
            }
            out.nodes.push_back(n);
        }
        void visit(int level, int tx, int ty) {
            ++out.visited;
            TerrainNode n;
            n.level = std::uint8_t(level);
            n.tx = std::uint16_t(tx);
            n.ty = std::uint16_t(ty);
            n.minRaw = b.min_raw(level, tx, ty);
            n.maxRaw = b.max_raw(level, tx, ty);
            Vec3 lo, hi;
            terrain_node_box(g, n, lo, hi);
            if (!seen(lo, hi)) return;
            if (level > 0 && footprint_distance(lo, hi, cam) < r.range[std::size_t(level - 1)]) {
                for (int dy = 0; dy < 2; ++dy)
                    for (int dx = 0; dx < 2; ++dx) visit(level - 1, tx * 2 + dx, ty * 2 + dy);
                return;
            }
            if (level == 0 && relief)
                refine(n);
            else
                out.nodes.push_back(n);
        }
    } walker{g, bounds, ranges, cameraLocal, visible, out, relief};
    walker.visit(bounds.levels() - 1, 0, 0);
}

// ---- the vertex formula (the CPU twin of shaders/terrain.glsl) ----

namespace {
float raw_at(const fa::TerrainHeights& h, int c, int r) {
    c = std::clamp(c, 0, h.samples - 1);
    r = std::clamp(r, 0, h.samples - 1);
    return float(h.data[std::size_t(r) * std::size_t(h.samples) + std::size_t(c)]);
}
}  // namespace

float terrain_vertex_raw(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                         const TerrainNode& node, int gx, int gz, Vec3 cameraLocal) {
    const int st = node.step();
    const int c = node.first_column() + gx * st, r = node.first_row() + gz * st;
    const float fine = raw_at(h, c, r);
    const bool oddX = (gx & 1) != 0, oddZ = (gz & 1) != 0;
    if (!oddX && !oddZ) return fine;
    float coarse;
    if (oddX &&
        oddZ)  // the middle of a coarse cell: on its diagonal (r, c) - (r + 1, c + 1), as the triangles of the grid
        coarse = 0.5f * (raw_at(h, c - st, r - st) + raw_at(h, c + st, r + st));
    else if (oddX)
        coarse = 0.5f * (raw_at(h, c - st, r) + raw_at(h, c + st, r));
    else
        coarse = 0.5f * (raw_at(h, c, r - st) + raw_at(h, c, r + st));
    const float dx = g.x_of(float(c)) - cameraLocal.x, dz = g.z_of(float(r)) - cameraLocal.z;
    const float m = ranges.morph(int(node.level), std::sqrt(dx * dx + dz * dz));
    return fine + (coarse - fine) * m;
}

Vec3 terrain_vertex_position(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                             const TerrainNode& node, int gx, int gz, Vec3 cameraLocal) {
    const int st = node.step();
    const int c = node.first_column() + gx * st, r = node.first_row() + gz * st;
    return {g.x_of(float(c)), g.y_of(terrain_vertex_raw(h, g, ranges, node, gx, gz, cameraLocal)), g.z_of(float(r))};
}

float terrain_level0_raw(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                         float column, float row, Vec3 cameraLocal) {
    const int last = std::max(h.samples - 2, 0);
    const int c = std::clamp(int(std::floor(column)), 0, last), r = std::clamp(int(std::floor(row)), 0, last);
    const float fx = column - float(c), fz = row - float(r);
    // A corner of the cell as level 0 draws it (its patch starts at a multiple of 32, so the sample's parity is the vertex's).
    auto corner = [&](int cc, int rr) {
        const float fine = raw_at(h, cc, rr);
        const bool oddX = (cc & 1) != 0, oddZ = (rr & 1) != 0;
        if (!oddX && !oddZ) return fine;
        const int ox = oddX ? 1 : 0, oz = oddZ ? 1 : 0;
        const float coarse = 0.5f * (raw_at(h, cc - ox, rr - oz) + raw_at(h, cc + ox, rr + oz));
        const float dx = g.x_of(float(cc)) - cameraLocal.x, dz = g.z_of(float(rr)) - cameraLocal.z;
        return fine + (coarse - fine) * ranges.morph(0, std::sqrt(dx * dx + dz * dz));
    };
    // The two triangles of a cell share the diagonal (r, c) - (r + 1, c + 1).
    const float h00 = corner(c, r), h11 = corner(c + 1, r + 1);
    if (fx >= fz) {
        const float h10 = corner(c + 1, r);
        return h00 + (h10 - h00) * fx + (h11 - h10) * fz;
    }
    const float h01 = corner(c, r + 1);
    return h00 + (h01 - h00) * fz + (h11 - h01) * fx;
}

Vec3 terrain_relief_position(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                             const TerrainReliefView& view, const TerrainReliefSource& source, const TerrainNode& node,
                             int gx, int gz) {
    const float st = node.spacing();
    float c = float(node.first_column()) + float(gx) * st, r = float(node.first_row()) + float(gz) * st;
    if (node.level > 0) return terrain_vertex_position(h, g, ranges, node, gx, gz, view.camera);
    const float cells = float(g.cells());
    float raw = 0.0f;
    if (node.fine) {
        const bool oddX = (gx & 1) != 0, oddZ = (gz & 1) != 0;
        auto from_camera = [&] {
            const float dx = g.x_of(c) - view.camera.x, dz = g.z_of(r) - view.camera.z;
            return std::sqrt(dx * dx + dz * dz);
        };
        if (oddX || oddZ) {
            // The odd vertex slides onto the even one before it.
            const float a = view.morph_start(node.fine), b = view.range(node.fine), d = from_camera();
            const float m = b > a ? std::clamp((d - a) / (b - a), 0.0f, 1.0f) : (d >= b ? 1.0f : 0.0f);
            if (oddX) c -= st * m;
            if (oddZ) r -= st * m;
        }
        // Where the relief has ended, every vertex slides onto a sample.
        if (from_camera() >= view.distance) {
            c = std::floor(c);
            r = std::floor(r);
        }
        raw = terrain_level0_raw(h, g, ranges, c, r, view.camera);
    } else {
        raw = terrain_vertex_raw(h, g, ranges, node, gx, gz, view.camera);
    }
    const Vec3 p{g.x_of(c), g.y_of(raw), g.z_of(r)};
    float up = 0.0f;
    if (view.on && source.maps && source.layers) {
        const float d = length(p - view.camera);
        const float fade = view.fade(d);
        if (fade > 0.0f)
            up = fade * fa::terrain_relief_height(*source.maps, *source.layers, h, source.heightBlend, c / cells,
                                                  r / cells, p.x, p.z, view.spacing(d));
    }
    return {p.x, p.y + up, p.z};
}

Vec3 terrain_relief_lift(const TerrainReliefGround& ground, Vec3 world, bool faded) {
    if (!ground.view.on || !ground.heights || !ground.maps) return {};
    const TerrainGrid& g = ground.grid;
    const Vec3 p = ground.inverse.transform_point(world);
    const float cells = float(g.cells());
    if (!(g.cellX > 0.0f) || !(g.cellZ > 0.0f) || !(cells >= 1.0f)) return {};
    const float column = p.x / g.cellX + 0.5f * cells, row = p.z / g.cellZ + 0.5f * cells;
    if (!(column >= 0.0f && column <= cells && row >= 0.0f && row <= cells)) return {};
    const int c = std::clamp(int(column), 0, g.cells() - 1), r = std::clamp(int(row), 0, g.cells() - 1);
    const float fx = column - float(c), fz = row - float(r);
    const fa::TerrainHeights& h = *ground.heights;
    const float h00 = raw_at(h, c, r), h11 = raw_at(h, c + 1, r + 1);
    const float corner = fx >= fz ? raw_at(h, c + 1, r) : raw_at(h, c, r + 1);
    const float raw =
        fx >= fz ? h00 + (corner - h00) * fx + (h11 - corner) * fz : h00 + (corner - h00) * fz + (h11 - corner) * fx;
    const float surface = g.y_of(raw);
    if (!(std::fabs(p.y - surface) <= kTerrainStandTolerance)) return {};
    float fade = 1.0f, spacing = ground.view.spacing(0.0f);
    if (faded) {
        const float d = length(Vec3{p.x, surface, p.z} - ground.view.camera);
        fade = ground.view.fade(d);
        if (!(fade > 0.0f)) return {};
        spacing = ground.view.spacing(d);
    }
    const float up = fade * fa::terrain_relief_height(*ground.maps, ground.layers, h, ground.heightBlend,
                                                      column / cells, row / cells, p.x, p.z, spacing);
    return ground.model.transform_point({p.x, p.y + up, p.z}) - world;
}

}  // namespace fa::render
