#include "voxel_model.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>

namespace fa::editor {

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
    if (!r.is_object() || r.value("command", std::string()) != "voxel.restore" || !r.contains("args") ||
        !r["args"].is_object())
        return std::nullopt;
    return Json::object({{"$voxel", r}});
}

Json voxel_undo_args(const Json& entry) {
    if (!entry.is_object() || !entry.contains("$voxel") || !entry["$voxel"].is_object() ||
        !entry["$voxel"].contains("args") || !entry["$voxel"]["args"].is_object())
        return nullptr;
    return entry["$voxel"]["args"];
}

std::string voxel_no_undo_note(const Json& commandResult) {
    if (!commandResult.is_object() || !commandResult.contains("restoreSkipped")) return std::string();
    const Json& s = commandResult["restoreSkipped"];
    return "This edit cannot be undone" + (s.is_string() ? ": " + s.get<std::string>() : std::string("."));
}

}  // namespace fa::editor
