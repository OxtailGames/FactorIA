#include "voxel_model.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <limits>

#include "fa/scene/voxel_mesh.h"

namespace fa::editor {

using toolui::operator""_k;

std::optional<VoxelSliceHit> voxel_slice_hit(const VoxelSliceGeom& g, float mx, float my) {
    if (!(g.cellPx > 0.0f)) return std::nullopt;
    const float fx = (mx - g.originX) / g.cellPx, fz = (my - g.originY) / g.cellPx;
    if (!(fx >= 0.0f) || !(fz >= 0.0f) || fx >= float(g.sx) || fz >= float(g.sz)) return std::nullopt;
    return VoxelSliceHit{std::min(int(std::floor(fx)), g.sx - 1), std::min(int(std::floor(fz)), g.sz - 1)};
}

void voxel_slice_cell_min(const VoxelSliceGeom& g, int x, int z, float& outX, float& outY) {
    outX = g.originX + float(x) * g.cellPx;
    outY = g.originY + float(z) * g.cellPx;
}

std::vector<VoxelSliceHit> voxel_line(VoxelSliceHit a, VoxelSliceHit b) {
    std::vector<VoxelSliceHit> out;
    const int dx = std::abs(b.x - a.x), dz = -std::abs(b.z - a.z);
    const int stepX = a.x < b.x ? 1 : -1, stepZ = a.z < b.z ? 1 : -1;
    int err = dx + dz, x = a.x, z = a.z;
    for (;;) {
        out.push_back({x, z});
        if (x == b.x && z == b.z) break;
        const int e2 = 2 * err;
        if (e2 >= dz) {
            err += dz;
            x += stepX;
        }
        if (e2 <= dx) {
            err += dx;
            z += stepZ;
        }
    }
    return out;
}

void VoxelSelection::clamp(const VoxelDoc& doc) {
    layer = std::clamp(layer, 0, std::max(0, int(doc.layers.size()) - 1));
    frame = std::clamp(frame, 0, std::max(0, int(doc.frames.size()) - 1));
    color = std::clamp(color, 1, 255);
    sliceY = std::clamp(sliceY, 0, std::max(0, doc.size.y - 1));
}

void VoxelStroke::begin(int layer, int frame, int sliceY, std::uint8_t value, VoxelSliceHit at, int sx, int sz) {
    cancel();
    active_ = true;
    layer_ = layer;
    frame_ = frame;
    y_ = sliceY;
    value_ = value;
    sx_ = sx;
    sz_ = sz;
    last_ = at;
    put(at.x, at.z);
}

void VoxelStroke::put(int x, int z) {
    if (x < 0 || z < 0 || x >= sx_ || z >= sz_ || cells_.size() >= kMaxCells) return;
    if (!seen_.insert(std::uint64_t(x) << 32 | std::uint64_t(z)).second) return;
    cells_.push_back({x, y_, z, value_});
}

void VoxelStroke::add(VoxelSliceHit at) {
    if (!active_) return;
    for (const VoxelSliceHit& h : voxel_line(last_, at)) put(h.x, h.z);
    last_ = at;
}

void VoxelStroke::cancel() {
    active_ = false;
    cells_.clear();
    seen_.clear();
}

int VoxelStroke::preview_at(int x, int z) const {
    if (!active_ || x < 0 || z < 0 || !seen_.count(std::uint64_t(x) << 32 | std::uint64_t(z))) return -1;
    return value_;
}

Json VoxelStroke::args(const std::string& path) const {
    Json cells = Json::array();
    for (const VoxelStrokeCell& c : cells_) cells.push_back(Json::array({c.x, c.y, c.z, int(c.color)}));
    return Json::object({{"path", path}, {"layer", layer_}, {"frame", frame_}, {"cells", std::move(cells)}});
}

Json VoxelStroke::finish(const std::string& path) {
    Json out = cells_.empty() ? Json(nullptr) : args(path);
    cancel();
    return out;
}

std::string voxel_hex(VoxelColor c) {
    static const char* digits = "0123456789abcdef";
    std::string s = "#";
    for (std::uint8_t v : {c.r, c.g, c.b}) {
        s += digits[v >> 4];
        s += digits[v & 15];
    }
    if (c.a != 255) {
        s += digits[c.a >> 4];
        s += digits[c.a & 15];
    }
    return s;
}

int voxel_palette_count(const VoxelDoc& doc) {
    int count = 1;
    for (int i = 1; i < 256; ++i)
        if (!(doc.palette[std::size_t(i)] == VoxelColor{}) || !(doc.materials[std::size_t(i)] == VoxelMaterial{}))
            count = i;
    return count;
}

std::vector<std::uint8_t> voxel_ghost_slice(const VoxelDoc& doc, int frame, int layer, int y) {
    std::vector<std::uint8_t> out(std::size_t(doc.size.x) * std::size_t(doc.size.z), 0);
    if (frame < 0 || std::size_t(frame) >= doc.frames.size() || y < 0 || y >= doc.size.y) return out;
    for (std::size_t l = 0; l < doc.layers.size(); ++l) {
        if (int(l) == layer || !doc.layers[l].visible) continue;
        const VoxelGrid& g = doc.grid(std::size_t(frame), l);
        for (int z = 0; z < doc.size.z; ++z)
            for (int x = 0; x < doc.size.x; ++x)
                if (const std::uint8_t v = g.get(x, y, z))
                    out[std::size_t(x) + std::size_t(doc.size.x) * std::size_t(z)] = v;
    }
    return out;
}

std::uint64_t voxel_ghost_cost(const VoxelDoc& doc, int layer) {
    std::uint64_t others = 0;
    for (std::size_t l = 0; l < doc.layers.size(); ++l)
        if (int(l) != layer && doc.layers[l].visible) ++others;
    return others * std::uint64_t(std::max(0, doc.size.x)) * std::uint64_t(std::max(0, doc.size.z));
}

Json voxel_palette_color_args(const std::string& path, int index, VoxelColor colour) {
    return Json::object({{"path", path}, {"colors", Json::object({{std::to_string(index), voxel_hex(colour)}})}});
}

Json voxel_palette_material_args(const std::string& path, int index, const VoxelMaterial& m) {
    return Json::object(
        {{"path", path},
         {"materials", Json::object({{std::to_string(index), Json::object({{"emissive", m.emissive},
                                                                           {"roughness", m.roughness},
                                                                           {"metalness", m.metalness},
                                                                           {"transparency", m.transparency}})}})}});
}

Json voxel_add_layer_args(const std::string& path, const std::string& name) {
    Json a = Json::object({{"path", path}});
    if (!name.empty()) a["name"] = name;
    return a;
}

Json voxel_add_frame_args(const std::string& path, int copyFrom, float duration) {
    Json a = Json::object({{"path", path}, {"duration", duration}});
    if (copyFrom >= 0) a["copyFrom"] = copyFrom;
    return a;
}

Json voxel_remove_layer_args(const std::string& path, int layer) {
    return Json::object({{"path", path}, {"layer", layer}});
}

Json voxel_remove_frame_args(const std::string& path, int frame) {
    return Json::object({{"path", path}, {"frame", frame}});
}

Json voxel_set_layer_args(const std::string& path, int layer, const std::string& name, int visible) {
    Json a = Json::object({{"path", path}, {"layer", layer}});
    if (!name.empty()) a["name"] = name;
    if (visible >= 0) a["visible"] = visible != 0;
    return a;
}

Json voxel_set_frame_args(const std::string& path, int frame, float duration) {
    return Json::object({{"path", path}, {"frame", frame}, {"duration", duration}});
}

Json voxel_bake_args(const std::string& path) { return Json::object({{"path", path}}); }

std::optional<Json> voxel_undo_entry(const Json& commandResult) {
    if (!commandResult.is_object() || !commandResult.contains("restore")) return std::nullopt;
    const Json& r = commandResult["restore"];
    if (!r.is_object() || !r.contains("command") || !r["command"].is_string() || !r.contains("args") ||
        !r["args"].is_object())
        return std::nullopt;
    const std::string command =
        r["command"].get<std::string>();  // voxel.restore, or the command itself with the old values
    static const char* const allowed[] = {"voxel.restore", "voxel.set_layer", "voxel.set_frame", "voxel.set_info"};
    if (std::find(std::begin(allowed), std::end(allowed), command) == std::end(allowed)) return std::nullopt;
    return Json::object({{"$voxel", r}});
}

Json voxel_undo_args(const Json& entry) {
    if (!entry.is_object() || !entry.contains("$voxel") || !entry["$voxel"].is_object() ||
        !entry["$voxel"].contains("args") || !entry["$voxel"]["args"].is_object())
        return nullptr;
    return entry["$voxel"]["args"];
}

std::string voxel_undo_command(const Json& entry) {
    if (voxel_undo_args(entry).is_null() || !entry["$voxel"].contains("command") ||
        !entry["$voxel"]["command"].is_string())
        return std::string();
    return entry["$voxel"]["command"].get<std::string>();
}

toolui::Text voxel_no_undo_note(const Json& commandResult) {
    if (!commandResult.is_object() || !commandResult.contains("restoreSkipped")) return {};
    const Json& s = commandResult["restoreSkipped"];
    if (!s.is_string()) return toolui::Text("editor.common.cannotUndo"_k);
    return toolui::Text("editor.common.cannotUndoWhy"_k, Json{{"why", s.get<std::string>()}});
}

// ======================================================================================================== the viewport tool ==
VoxelToolMode voxel_tool_mode_for_key(int n) {
    switch (n) {
        case 1: return VoxelToolMode::Add;
        case 2: return VoxelToolMode::Remove;
        case 3: return VoxelToolMode::Paint;
        case 4: return VoxelToolMode::Box;
        case 5: return VoxelToolMode::Extrude;
        default: return VoxelToolMode::Off;
    }
}

toolui::Text voxel_tool_mode_label(VoxelToolMode m) {
    switch (m) {
        case VoxelToolMode::Off: return toolui::Text("editor.voxel.off"_k);
        case VoxelToolMode::Add: return toolui::Text("editor.voxel.add"_k);
        case VoxelToolMode::Remove: return toolui::Text("editor.voxel.erase"_k);
        case VoxelToolMode::Paint: return toolui::Text("editor.voxel.paint"_k);
        case VoxelToolMode::Box: return toolui::Text("editor.voxel.box"_k);
        case VoxelToolMode::Extrude: return toolui::Text("editor.voxel.extrude"_k);
    }
    return {};
}

int voxel_tool_step_color(int color, int delta, int last) { return std::clamp(color + delta, 1, std::max(1, last)); }

const char* voxel_tool_mode_name(VoxelToolMode m) {
    switch (m) {
        case VoxelToolMode::Off: return "Off";
        case VoxelToolMode::Add: return "Add";
        case VoxelToolMode::Remove: return "Remove";
        case VoxelToolMode::Paint: return "Paint";
        case VoxelToolMode::Box: return "Box";
        case VoxelToolMode::Extrude: return "Extrude";
    }
    return "Off";
}

bool voxel_tool_has_opposite(VoxelToolMode m) { return m != VoxelToolMode::Off && m != VoxelToolMode::Paint; }

VoxelPick voxel_pick(const VoxelGrid& grid, float voxelSize, Vec3 pivot, Vec3 worldOrigin, Vec3 worldDir) {
    VoxelPick out;
    const float len = length(worldDir);
    if (!(voxelSize > 0.0f) || grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0 || !(len > 1e-9f) || !std::isfinite(len) ||
        !std::isfinite(worldOrigin.x + worldOrigin.y + worldOrigin.z))
        return out;
    const Vec3 dir{worldDir.x / len, worldDir.y / len, worldDir.z / len};
    const Vec3 o{worldOrigin.x / voxelSize + pivot.x, worldOrigin.y / voxelSize + pivot.y,
                 worldOrigin.z / voxelSize + pivot.z};  // grid units
    const Vec3 centre{float(grid.sx) * 0.5f, float(grid.sy) * 0.5f, float(grid.sz) * 0.5f};
    const float reach = length(o - centre) + length(Vec3{float(grid.sx), float(grid.sy), float(grid.sz)}) + 1.0f;
    const VoxelRayHit h = voxel_raycast(grid, o, dir, reach);

    // The ground: the plane y = 0 of the world, which is y = pivot.y in grid units, inside the grid's footprint.
    float tGround = std::numeric_limits<float>::infinity();
    VoxelCoord groundCell;
    if (std::fabs(dir.y) > 1e-6f && pivot.y >= 0.0f && pivot.y < float(grid.sy)) {
        const float t = (pivot.y - o.y) / dir.y;
        const float px = o.x + t * dir.x, pz = o.z + t * dir.z;
        if (t > 0.0f && px >= 0.0f && pz >= 0.0f && px < float(grid.sx) && pz < float(grid.sz)) {
            tGround = t;
            groundCell = {int(std::floor(px)), int(std::floor(pivot.y)), int(std::floor(pz))};
        }
    }
    if (h.hit && !(tGround < h.distance)) {
        out.valid = true;
        out.cell = h.cell;
        out.normal = h.normal;
        out.before = h.before;
    } else if (tGround < std::numeric_limits<float>::infinity()) {
        out.valid = true;
        out.ground = true;
        out.cell = groundCell;
        out.normal = {0, dir.y < 0.0f ? 1 : -1, 0};
        out.before = groundCell;
    }
    return out;
}

bool voxel_tool_fills(VoxelToolMode mode, bool opposite) {
    switch (mode) {
        case VoxelToolMode::Add:
        case VoxelToolMode::Box: return !opposite;
        case VoxelToolMode::Remove: return opposite;
        case VoxelToolMode::Off:
        case VoxelToolMode::Paint:
        case VoxelToolMode::Extrude: break;
    }
    return false;
}

bool voxel_pick_target(const VoxelPick& pick, VoxelToolMode mode, bool opposite, const VoxelGrid& grid,
                       VoxelCoord& out) {
    if (!pick.valid || mode == VoxelToolMode::Off) return false;
    if (voxel_tool_fills(mode, opposite)) {
        if (!pick.ground && pick.normal == VoxelCoord{})
            return false;  // the ray started inside the cell: no face to build on
        if (!grid.in_bounds(pick.before.x, pick.before.y, pick.before.z)) return false;
        out = pick.before;
        return true;
    }
    if (pick.ground || !grid.in_bounds(pick.cell.x, pick.cell.y, pick.cell.z)) return false;
    out = pick.cell;
    return true;
}

std::string voxel_face_name(VoxelCoord n) {
    if (n == VoxelCoord{1, 0, 0}) return "+x";
    if (n == VoxelCoord{-1, 0, 0}) return "-x";
    if (n == VoxelCoord{0, 1, 0}) return "+y";
    if (n == VoxelCoord{0, -1, 0}) return "-y";
    if (n == VoxelCoord{0, 0, 1}) return "+z";
    if (n == VoxelCoord{0, 0, -1}) return "-z";
    return std::string();
}

std::uint64_t voxel_box_cell_count(VoxelCoord a, VoxelCoord b) {
    constexpr std::uint64_t cap = std::uint64_t{1} << 62;
    std::uint64_t n = 1;
    for (std::int64_t side :
         {std::int64_t(std::abs(std::int64_t(a.x) - b.x)) + 1, std::int64_t(std::abs(std::int64_t(a.y) - b.y)) + 1,
          std::int64_t(std::abs(std::int64_t(a.z) - b.z)) + 1}) {
        if (n > cap / std::uint64_t(side)) return cap;
        n *= std::uint64_t(side);
    }
    return n;
}

namespace {
std::uint64_t coord_key(VoxelCoord c) {
    return (std::uint64_t(std::uint32_t(c.x) & 0x1FFFFF) << 42) | (std::uint64_t(std::uint32_t(c.y) & 0x1FFFFF) << 21) |
           std::uint64_t(std::uint32_t(c.z) & 0x1FFFFF);
}
Json coord_json(VoxelCoord c) { return Json::array({c.x, c.y, c.z}); }
}  // namespace

void VoxelToolStroke::begin(VoxelToolMode mode, bool opposite, int layer, int frame, std::uint8_t color) {
    cancel();
    active_ = mode != VoxelToolMode::Off;
    mode_ = mode;
    opposite_ = opposite && voxel_tool_has_opposite(mode);
    layer_ = layer;
    frame_ = frame;
    color_ = color;
}

bool VoxelToolStroke::add_cell(VoxelCoord c) {
    if (!active_ || (mode_ != VoxelToolMode::Add && mode_ != VoxelToolMode::Remove && mode_ != VoxelToolMode::Paint) ||
        cells_.size() >= kMaxCells)
        return false;
    if (!seen_.insert(coord_key(c)).second) return false;
    cells_.push_back(c);
    return true;
}

void VoxelToolStroke::set_corner_a(VoxelCoord c) {
    if (!active_ || mode_ != VoxelToolMode::Box) return;
    a_ = c;
    hasA_ = true;
    if (!hasB_) b_ = c;
}

void VoxelToolStroke::set_corner_b(VoxelCoord c) {
    if (!active_ || mode_ != VoxelToolMode::Box) return;
    b_ = c;
    hasB_ = true;
}

void VoxelToolStroke::set_face(VoxelCoord cell, VoxelCoord normal) {
    if (!active_ || mode_ != VoxelToolMode::Extrude) return;
    faceCell_ = cell;
    faceNormal_ = normal;
    hasFace_ = true;
}

void VoxelToolStroke::cancel() {
    active_ = false;
    mode_ = VoxelToolMode::Off;
    opposite_ = false;
    hasA_ = hasB_ = hasFace_ = false;
    cells_.clear();
    seen_.clear();
}

bool VoxelToolStroke::empty() const {
    switch (mode_) {
        case VoxelToolMode::Add:
        case VoxelToolMode::Remove:
        case VoxelToolMode::Paint: return cells_.empty();
        case VoxelToolMode::Box: return !hasA_;
        case VoxelToolMode::Extrude: return !hasFace_;
        case VoxelToolMode::Off: break;
    }
    return true;
}

VoxelToolCall VoxelToolStroke::call(const std::string& path) const {
    VoxelToolCall out;
    if (!active_ || empty()) return out;
    Json a = Json::object({{"path", path}, {"layer", layer_}, {"frame", frame_}});
    switch (mode_) {
        case VoxelToolMode::Add:
        case VoxelToolMode::Remove:
        case VoxelToolMode::Paint: {
            const bool erase = (mode_ == VoxelToolMode::Add) == opposite_ && mode_ != VoxelToolMode::Paint;
            const int value = erase ? 0 : int(color_);
            Json cells = Json::array();
            for (const VoxelCoord& c : cells_) cells.push_back(Json::array({c.x, c.y, c.z, value}));
            a["cells"] = std::move(cells);
            out.command = "voxel.set";
            break;
        }
        case VoxelToolMode::Box:
            a["from"] = coord_json(a_);
            a["to"] = coord_json(b_);
            a["color"] = opposite_ ? 0 : int(color_);
            out.command = "voxel.box";
            break;
        case VoxelToolMode::Extrude:
            a["cell"] = coord_json(faceCell_);
            a["face"] = voxel_face_name(faceNormal_);
            a["layers"] = opposite_ ? -1 : 1;
            out.command = "voxel.extrude_face";
            break;
        case VoxelToolMode::Off: return out;
    }
    out.args = std::move(a);
    return out;
}

VoxelToolCall VoxelToolStroke::finish(const std::string& path) {
    VoxelToolCall out = call(path);
    cancel();
    return out;
}

int voxel_index_of_uv(Vec2 uv) {
    const int ix = std::clamp(int(std::floor(uv.x * float(kVoxelPaletteTexels))), 0, kVoxelPaletteTexels - 1);
    const int iy = std::clamp(int(std::floor(uv.y * float(kVoxelPaletteTexels))), 0, kVoxelPaletteTexels - 1);
    return iy * kVoxelPaletteTexels + ix;
}

VoxelPreview voxel_preview_build(const VoxelDoc& doc, int frame, std::uint64_t version) {
    VoxelPreview p;
    p.version = version;
    p.frame = frame;
    const float vs = doc.voxelSize;
    p.boundsMin = {-doc.pivot.x * vs, -doc.pivot.y * vs, -doc.pivot.z * vs};
    p.boundsMax = {(float(doc.size.x) - doc.pivot.x) * vs, (float(doc.size.y) - doc.pivot.y) * vs,
                   (float(doc.size.z) - doc.pivot.z) * vs};
    p.visible = voxel_doc_flatten(doc, frame);
    const std::size_t cells = std::size_t(doc.size.x) * std::size_t(doc.size.y) * std::size_t(doc.size.z);
    if (cells > kVoxelPreviewMaxCells) {
        p.tooBig = true;
        return p;
    }
    VoxelMeshOptions o;
    o.voxelSize = vs;
    o.origin = doc.pivot;
    o.ambientOcclusion = false;
    const Result<ModelMesh> mesh = voxel_mesh_greedy(p.visible, o);
    if (!mesh.ok() || mesh->triangle_count() > kVoxelPreviewMaxTriangles) {
        p.tooBig = !mesh.ok() || mesh->triangle_count() > kVoxelPreviewMaxTriangles;
        return p;
    }
    p.positions = mesh->positions;
    p.indices = mesh->indices;
    const std::size_t tris = mesh->triangle_count();
    p.normals.reserve(tris);
    p.colors.reserve(tris);
    for (std::size_t t = 0; t < tris; ++t) {
        const std::size_t v0 = mesh->indices[t * 3];
        p.normals.push_back(mesh->normals[v0]);
        const int index = mesh->uvs.size() > v0 ? voxel_index_of_uv(mesh->uvs[v0]) : 1;
        p.colors.push_back(doc.palette[std::size_t(index)]);
    }
    return p;
}

}  // namespace fa::editor
