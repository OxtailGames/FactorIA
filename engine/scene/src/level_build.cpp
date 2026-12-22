#include "fa/scene/level_build.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <limits>
#include <map>
#include <string>
#include <unordered_map>

#include "fa/scene/level_brush.h"
#include "fa/scene/model_modifiers.h"

namespace fa {

namespace {

constexpr std::uint32_t kCapPart = 0xFFFFFFFFu;  // the part of the triangles the cut makes (no slot has it)

std::int32_t clamp_cell(double v) { return std::int32_t(std::clamp(v, -1.0e9, 1.0e9)); }

Error cell_error(LevelCellCoord c, float cellSize, const Error& e) {
    return make_error(std::format("level column ({}, {}) of {} m: {}", c.x, c.z, cellSize, e.message), e.hint);
}

// ---- the columns a brush overlaps ----
LevelCellRange intersect(const LevelCellRange& a, const LevelCellRange& b) {
    LevelCellRange r;
    if (a.empty || b.empty) return r;
    r.x0 = std::max(a.x0, b.x0);
    r.z0 = std::max(a.z0, b.z0);
    r.x1 = std::min(a.x1, b.x1);
    r.z1 = std::min(a.z1, b.z1);
    r.empty = r.x0 > r.x1 || r.z0 > r.z1;
    return r;
}

// ---- the clip box ----
// The box [lo, hi] as a closed solid whose triangles all have the part `part`.
ModelMesh clip_box(Vec3 lo, Vec3 hi, std::uint32_t part) {
    ModelMesh m;
    auto corner = [&](int ix, int iy, int iz) { return Vec3{ix ? hi.x : lo.x, iy ? hi.y : lo.y, iz ? hi.z : lo.z}; };
    struct Face {
        std::array<std::array<int, 3>, 4> c;
        Vec3 n;
    };
    const Face faces[6] = {
        {{{{1, 0, 0}, {1, 1, 0}, {1, 1, 1}, {1, 0, 1}}}, {1, 0, 0}},
        {{{{0, 0, 0}, {0, 0, 1}, {0, 1, 1}, {0, 1, 0}}}, {-1, 0, 0}},
        {{{{0, 1, 0}, {0, 1, 1}, {1, 1, 1}, {1, 1, 0}}}, {0, 1, 0}},
        {{{{0, 0, 0}, {1, 0, 0}, {1, 0, 1}, {0, 0, 1}}}, {0, -1, 0}},
        {{{{0, 0, 1}, {1, 0, 1}, {1, 1, 1}, {0, 1, 1}}}, {0, 0, 1}},
        {{{{0, 0, 0}, {0, 1, 0}, {1, 1, 0}, {1, 0, 0}}}, {0, 0, -1}},
    };
    for (const Face& f : faces) {
        std::array<Vec3, 4> p;
        for (std::size_t i = 0; i < 4; ++i) p[i] = corner(f.c[i][0], f.c[i][1], f.c[i][2]);
        // the corners are listed in either direction: the face's own normal says which one is counter-clockwise from outside
        if (dot(cross(p[1] - p[0], p[2] - p[0]), f.n) < 0) std::swap(p[1], p[3]);
        const std::uint32_t base = std::uint32_t(m.positions.size());
        for (const Vec3& v : p) {
            m.positions.push_back(v);
            m.normals.push_back(f.n);
            m.uvs.push_back({0, 0});
        }
        for (std::uint32_t i : {0u, 1u, 2u, 0u, 2u, 3u}) m.indices.push_back(base + i);
        m.triParts.push_back(part);
        m.triParts.push_back(part);
    }
    return m;
}

// ---- meshes ----
// The triangles `tris` (indices of triangles) of `in`, as a mesh of their own: the vertices in the order the triangles first use them.
ModelMesh take_triangles(const ModelMesh& in, const std::vector<std::uint32_t>& tris) {
    ModelMesh out;
    std::vector<std::uint32_t> remap(in.positions.size(), 0xFFFFFFFFu);
    const bool hasUv = in.uvs.size() == in.positions.size(), hasN = in.normals.size() == in.positions.size();
    out.indices.reserve(tris.size() * 3);
    out.triParts.reserve(tris.size());
    for (std::uint32_t t : tris) {
        for (std::uint32_t k = 0; k < 3; ++k) {
            const std::uint32_t v = in.indices[std::size_t(t) * 3 + k];
            if (remap[v] == 0xFFFFFFFFu) {
                remap[v] = std::uint32_t(out.positions.size());
                out.positions.push_back(in.positions[v]);
                out.normals.push_back(hasN ? in.normals[v] : Vec3{0, 1, 0});
                out.uvs.push_back(hasUv ? in.uvs[v] : Vec2{});
            }
            out.indices.push_back(remap[v]);
        }
        out.triParts.push_back(in.triParts[t]);
    }
    return out;
}

void append_floats(std::vector<float>& dst, const ModelMesh& m) {
    for (const Vec3& p : m.positions) dst.insert(dst.end(), {p.x, p.y, p.z});
}

MeshMaterial material_of(const LevelMaterial& slot) {
    MeshMaterial m;
    m.name = slot.name;
    m.color = Color::rgba8(slot.color.r, slot.color.g, slot.color.b, slot.color.a);
    m.texture = slot.texture;
    m.roughness = slot.roughness;
    m.metallic = slot.metalness;
    m.blend = slot.color.a < 255;
    return m;
}

// ---- the occluder: the triangles in large flat faces ----
struct DisjointSets {
    std::vector<std::uint32_t> parent;
    explicit DisjointSets(std::size_t n) : parent(n) {
        for (std::size_t i = 0; i < n; ++i) parent[i] = std::uint32_t(i);
    }
    std::uint32_t find(std::uint32_t a) {
        while (parent[a] != a) {
            parent[a] = parent[parent[a]];
            a = parent[a];
        }
        return a;
    }
    void join(std::uint32_t a, std::uint32_t b) {
        a = find(a);
        b = find(b);
        if (a != b) parent[std::max(a, b)] = std::min(a, b);  // the smaller index is the root: the same on every run
    }
};

// The triangles of `m` that belong to a flat face (connected triangles with one normal) of at least `minArea` square metres, in the
// slots `solid` marks (one flag per slot).
std::vector<std::uint32_t> large_faces(const ModelMesh& m, const std::vector<char>& solid, double minArea) {
    const std::size_t nt = m.triangle_count();
    // vertices that meet at the same place are one (the mesh keeps one vertex per face corner)
    std::map<std::array<std::int64_t, 3>, std::uint32_t> places;
    std::vector<std::uint32_t> place(m.positions.size());
    for (std::size_t v = 0; v < m.positions.size(); ++v) {
        const Vec3 p = m.positions[v];
        const std::array<std::int64_t, 3> key{std::int64_t(std::llround(double(p.x) * 1.0e4)),
                                              std::int64_t(std::llround(double(p.y) * 1.0e4)),
                                              std::int64_t(std::llround(double(p.z) * 1.0e4))};
        place[v] = places.emplace(key, std::uint32_t(places.size())).first->second;
    }
    std::vector<Vec3> normal(nt);
    std::vector<double> area(nt, 0.0);
    std::vector<char> usable(nt, 0);
    for (std::size_t t = 0; t < nt; ++t) {
        const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
                   c = m.positions[m.indices[t * 3 + 2]];
        const Vec3 n = cross(b - a, c - a);
        const double len = std::sqrt(double(dot(n, n)));
        area[t] = len * 0.5;
        if (len > 1.0e-12) normal[t] = n * float(1.0 / len);
        const std::uint32_t part = m.triParts[t];
        usable[t] = len > 1.0e-12 && part < solid.size() && solid[part];
    }
    DisjointSets sets(nt);
    std::unordered_map<std::uint64_t, std::uint32_t> edges;
    edges.reserve(nt * 2);
    for (std::size_t t = 0; t < nt; ++t) {
        if (!usable[t]) continue;
        for (std::size_t k = 0; k < 3; ++k) {
            std::uint32_t a = place[m.indices[t * 3 + k]], b = place[m.indices[t * 3 + (k + 1) % 3]];
            if (a == b) continue;
            if (a > b) std::swap(a, b);
            const auto [it, fresh] = edges.emplace((std::uint64_t(a) << 32) | b, std::uint32_t(t));
            if (!fresh && dot(normal[t], normal[it->second]) > 0.9999f) sets.join(std::uint32_t(t), it->second);
        }
    }
    std::vector<double> total(nt, 0.0);
    for (std::size_t t = 0; t < nt; ++t)
        if (usable[t]) total[sets.find(std::uint32_t(t))] += area[t];
    std::vector<std::uint32_t> keep;
    for (std::size_t t = 0; t < nt; ++t)
        if (usable[t] && total[sets.find(std::uint32_t(t))] >= minArea) keep.push_back(std::uint32_t(t));
    return keep;
}

}  // namespace

// ------------------------------------------------------------------------------------------------- the columns ----
LevelCellRange level_brush_build_range(const LevelBrush& brush, float cellSize) {
    const LevelBounds b = level_brush_bounds(brush);
    const double cs = std::max(double(cellSize), 1.0e-3), ov = double(kLevelCellOverlap);
    LevelCellRange r;
    r.empty = false;
    r.x0 = clamp_cell(std::floor((double(b.min.x) - ov) / cs));
    r.z0 = clamp_cell(std::floor((double(b.min.z) - ov) / cs));
    r.x1 = std::max(r.x0, clamp_cell(std::ceil((double(b.max.x) + ov) / cs) - 1.0));
    r.z1 = std::max(r.z0, clamp_cell(std::ceil((double(b.max.z) + ov) / cs) - 1.0));
    return r;
}

Result<std::vector<LevelCell>> level_cells_of(const LevelDoc& doc) {
    std::vector<LevelCell> out;
    if (doc.brushes.size() > std::size_t(kLevelMaxBrushes))
        return make_error(std::format("the level has {} brushes, more than the {} a level document may have",
                                      doc.brushes.size(), kLevelMaxBrushes),
                          "Split the level into several documents, each on its own LevelGeometry entity.");
    const LevelCellRange all = level_cell_range(doc);
    if (all.empty) return out;
    if (all.count() > kLevelMaxCells)
        return make_error(
            std::format("the level covers {} x {} columns of {} m, more than the {} a level may have",
                        std::int64_t(all.x1) - all.x0 + 1, std::int64_t(all.z1) - all.z0 + 1, doc.cellSize,
                        kLevelMaxCells),
            "Make \"cellSize\" larger, bring the brushes closer together, or split the level into several "
            "documents, each on its own LevelGeometry entity.");
    const std::int64_t width = std::int64_t(all.x1) - all.x0 + 1;
    // The size of the lists first (a brush as wide as the level is in every column): the memory is checked before it is allocated.
    std::vector<LevelCellRange> build(doc.brushes.size());
    std::uint64_t refs = 0;
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
        build[i] = intersect(level_brush_build_range(doc.brushes[i], doc.cellSize), all);
        if (build[i].empty) continue;
        refs += std::uint64_t(build[i].count());
        if (refs > kLevelMaxCellBrushRefs)
            return make_error(
                std::format(
                    "/brushes/{}: the brushes of the level overlap {} (brush, column) pairs up to this one, more than "
                    "the {} the builder keeps",
                    i, refs, kLevelMaxCellBrushRefs),
                "Make \"cellSize\" larger so that fewer columns hold each brush, or split the level into several "
                "documents.");
    }
    std::vector<LevelCell> grid(std::size_t(all.count()));
    std::vector<char> listed(grid.size(), 0);
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
        if (build[i].empty) continue;
        for (std::int32_t z = build[i].z0; z <= build[i].z1; ++z)
            for (std::int32_t x = build[i].x0; x <= build[i].x1; ++x)
                grid[std::size_t(std::int64_t(z - all.z0) * width + (x - all.x0))].brushes.push_back(std::uint32_t(i));
        if (doc.brushes[i].mode != LevelBrushMode::Add) continue;
        const LevelCellRange own = intersect(level_brush_cell_range(doc.brushes[i], doc.cellSize), all);
        if (own.empty) continue;
        for (std::int32_t z = own.z0; z <= own.z1; ++z)
            for (std::int32_t x = own.x0; x <= own.x1; ++x)
                listed[std::size_t(std::int64_t(z - all.z0) * width + (x - all.x0))] = 1;
    }
    for (std::size_t k = 0; k < grid.size(); ++k) {
        if (!listed[k]) continue;
        grid[k].coord = {std::int32_t(all.x0 + std::int64_t(k) % width),
                         std::int32_t(all.z0 + std::int64_t(k) / width)};
        out.push_back(std::move(grid[k]));
    }
    return out;  // row by row already
}

// ----------------------------------------------------------------------------------------------------- building ----
Result<LevelCellMesh> level_build_cell(const LevelDoc& doc, const LevelCell& cell, float occluderMinArea) {
    LevelCellMesh out;
    out.coord = cell.coord;
    if (cell.brushes.empty() || doc.materials.empty()) return out;
    const double cs = std::max(double(doc.cellSize), 1.0e-3);

    // 1. the brushes' solids, folded in document order
    std::vector<LevelFoldItem> items;
    items.reserve(cell.brushes.size());
    float yMin = std::numeric_limits<float>::max(), yMax = std::numeric_limits<float>::lowest();
    for (std::uint32_t index : cell.brushes) {
        if (index >= doc.brushes.size())
            return make_error(
                std::format("level column ({}, {}): the brush list names /brushes/{} but the document has {}",
                            cell.coord.x, cell.coord.z, index, doc.brushes.size()),
                "Build the column from level_cells_of of the same document.");
        auto mesh = brush_mesh(doc, index);
        if (!mesh.ok()) return cell_error(cell.coord, doc.cellSize, mesh.error());
        const LevelBounds b = level_brush_bounds(doc.brushes[index]);
        yMin = std::min(yMin, b.min.y);
        yMax = std::max(yMax, b.max.y);
        LevelFoldItem item;
        item.brushIndex = index;
        item.mode = doc.brushes[index].mode;
        item.mesh = std::move(mesh.value());
        items.push_back(std::move(item));
    }
    auto folded = level_fold(items);
    if (!folded.ok()) return cell_error(cell.coord, doc.cellSize, folded.error());
    items.clear();
    if (folded.value().empty()) return out;

    // 2. the cut to the widened column; the faces the cut makes are the only ones with the cap part
    const double ov = double(kLevelCellOverlap);
    const Vec3 lo{float(double(cell.coord.x) * cs - ov), yMin - 1.0f, float(double(cell.coord.z) * cs - ov)};
    const Vec3 hi{float(double(cell.coord.x + 1) * cs + ov), yMax + 1.0f, float(double(cell.coord.z + 1) * cs + ov)};
    auto cut = model_boolean({std::move(folded.value()), clip_box(lo, hi, kCapPart)}, ModelBooleanMode::Intersection,
                             {"the level of the column", "the column"});
    if (!cut.ok()) return cell_error(cell.coord, doc.cellSize, cut.error());
    std::vector<std::uint32_t> keep;
    keep.reserve(cut.value().triangle_count());
    for (std::size_t t = 0; t < cut.value().triangle_count(); ++t)
        if (cut.value().triParts[t] != kCapPart) keep.push_back(std::uint32_t(t));
    if (keep.empty()) return out;
    ModelMesh mesh = take_triangles(cut.value(), keep);

    // 3. world texture coordinates, then the triangles by slot
    if (auto uv = level_world_uv(mesh, doc.materials); !uv.ok())
        return cell_error(cell.coord, doc.cellSize, uv.error());
    const std::size_t nSlots = doc.materials.size();
    std::vector<std::vector<std::uint32_t>> bySlot(nSlots);
    for (std::size_t t = 0; t < mesh.triangle_count(); ++t) {
        const std::uint32_t part = mesh.triParts[t];
        if (part >= nSlots)
            return cell_error(
                cell.coord, doc.cellSize,
                make_error(std::format("a triangle has the material slot {} but the document has {}", part, nSlots),
                           "This is a bug of the brush kernel: report it."));
        bySlot[part].push_back(std::uint32_t(t));
    }
    std::vector<std::uint32_t> sorted;
    sorted.reserve(mesh.triangle_count());
    std::uint32_t start = 0;
    for (std::size_t s = 0; s < nSlots; ++s) {
        if (bySlot[s].empty()) continue;
        MeshSubmesh sub;
        sub.material = material_of(doc.materials[s]);
        sub.part = doc.materials[s].name;
        sub.start = start;
        sub.count = std::uint32_t(bySlot[s].size() * 3);
        start += sub.count;
        out.render.submeshes.push_back(std::move(sub));
        sorted.insert(sorted.end(), bySlot[s].begin(), bySlot[s].end());
    }
    const ModelMesh ordered = take_triangles(mesh, sorted);
    out.render.hasIndices = true;
    append_floats(out.render.positions, ordered);
    for (const Vec3& n : ordered.normals) out.render.normals.insert(out.render.normals.end(), {n.x, n.y, n.z});
    for (const Vec2& uv : ordered.uvs) out.render.uvs.insert(out.render.uvs.end(), {uv.x, uv.y});
    out.render.indices = ordered.indices;
    out.vertices = ordered.vertex_count();
    out.triangles = ordered.triangle_count();

    // 4. the occluder: the large faces of the opaque slots
    std::vector<char> solid(nSlots, 0);
    for (std::size_t s = 0; s < nSlots; ++s) solid[s] = doc.materials[s].color.a == 255 ? 1 : 0;
    const std::vector<std::uint32_t> big = large_faces(mesh, solid, double(std::max(occluderMinArea, 0.0f)));
    if (!big.empty()) {
        const ModelMesh occ = take_triangles(mesh, big);
        out.occluder.hasIndices = true;
        append_floats(out.occluder.positions, occ);
        out.occluder.indices = occ.indices;
        out.occluderTriangles = occ.triangle_count();
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------- dirty ----
bool level_brush_same_geometry(const LevelBrush& a, const LevelBrush& b) {
    auto strip = [](LevelBrush x) {
        x.id.clear();
        x.name.clear();
        x.tags.clear();
        x.group.clear();
        x.locked = false;
        return x;
    };
    return strip(a) == strip(b);
}

std::vector<LevelCellCoord> level_dirty_cells(const LevelDoc& oldDoc, const LevelDoc& newDoc) {
    std::vector<LevelCellCoord> out;
    const LevelCellRange newRange = level_cell_range(newDoc);
    auto everything = [&]() {
        out.clear();
        if (newRange.empty || newRange.count() > kLevelMaxCells) return;
        for (std::int32_t z = newRange.z0; z <= newRange.z1; ++z)
            for (std::int32_t x = newRange.x0; x <= newRange.x1; ++x) out.push_back({x, z});
    };
    if (oldDoc.cellSize != newDoc.cellSize || oldDoc.materials != newDoc.materials) {
        everything();
        return out;
    }
    // The brushes by id; a document that repeats an id is not one a command writes: treat it as "everything changed".
    std::unordered_map<std::string, std::size_t> oldById;
    oldById.reserve(oldDoc.brushes.size());
    for (std::size_t i = 0; i < oldDoc.brushes.size(); ++i)
        if (!oldById.emplace(oldDoc.brushes[i].id, i).second) {
            everything();
            return out;
        }
    std::unordered_map<std::string, std::size_t> newById;
    newById.reserve(newDoc.brushes.size());
    for (std::size_t i = 0; i < newDoc.brushes.size(); ++i)
        if (!newById.emplace(newDoc.brushes[i].id, i).second) {
            everything();
            return out;
        }
    // The order of the brushes that are in both: a different order changes what a subtract cuts.
    std::vector<const std::string*> commonOld, commonNew;
    for (const LevelBrush& b : oldDoc.brushes)
        if (newById.count(b.id)) commonOld.push_back(&b.id);
    for (const LevelBrush& b : newDoc.brushes)
        if (oldById.count(b.id)) commonNew.push_back(&b.id);
    for (std::size_t i = 0; i < commonOld.size(); ++i)
        if (*commonOld[i] != *commonNew[i]) {
            everything();
            return out;
        }

    const LevelCellRange oldRange = level_cell_range(oldDoc);
    LevelCellRange both = newRange;  // the rectangle that holds both documents: a range is cut to it
    if (both.empty)
        both = oldRange;
    else if (!oldRange.empty) {
        both.x0 = std::min(both.x0, oldRange.x0);
        both.z0 = std::min(both.z0, oldRange.z0);
        both.x1 = std::max(both.x1, oldRange.x1);
        both.z1 = std::max(both.z1, oldRange.z1);
    }
    if (both.empty) return out;
    if (both.count() > 2 * std::int64_t(kLevelMaxCells)) {  // not a document that passed level_doc_issues
        everything();
        return out;
    }
    auto mark = [&](const LevelBrush& b) {
        const LevelCellRange r = intersect(level_brush_build_range(b, newDoc.cellSize), both);
        if (r.empty) return;
        for (std::int32_t z = r.z0; z <= r.z1; ++z)
            for (std::int32_t x = r.x0; x <= r.x1; ++x) out.push_back({x, z});
    };
    for (const LevelBrush& b : newDoc.brushes) {
        const auto it = oldById.find(b.id);
        if (it == oldById.end()) {
            mark(b);
        } else if (!level_brush_same_geometry(oldDoc.brushes[it->second], b)) {
            mark(oldDoc.brushes[it->second]);
            mark(b);
        }
    }
    for (const LevelBrush& b : oldDoc.brushes)
        if (!newById.count(b.id)) mark(b);
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
    return out;
}

}  // namespace fa
