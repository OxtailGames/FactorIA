#include "fa/scene/level_bake.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <unordered_map>
#include <unordered_set>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/lightmap_uv.h"

namespace fa {

namespace {

constexpr const char* kDocSuffix = ".level.json";

// The SHA-256 of a file read through fa::fs, "" when it cannot be read.
std::string file_sha256(const std::string& path) {
    auto bytes = fs::read_bytes(path);
    return bytes ? sha256_hex(bytes->data(), bytes->size()) : std::string();
}

double round4(double v) { return std::round(v * 10000.0) / 10000.0; }
Json vec_json(Vec3 v) { return Json::array({round4(v.x), round4(v.y), round4(v.z)}); }

std::string file_name_of(std::string_view path) {
    const auto slash = path.find_last_of("/\\");
    return std::string(slash == std::string_view::npos ? path : path.substr(slash + 1));
}

Error bad(std::string_view file, const std::string& pointer, const std::string& what) {
    return Error{std::format("{}: {}: {}", file, pointer, what),
                 "The file is written by level.bake: run level.bake again on the level document to make it, and do not "
                 "edit it by "
                 "hand."};
}

}  // namespace

const LevelBakeCell* LevelBakeManifest::find(std::int32_t x, std::int32_t z) const {
    for (const LevelBakeCell& c : cells)
        if (c.x == x && c.z == z) return &c;
    return nullptr;
}

std::string level_bake_cell_file(LevelCellCoord coord) { return std::format("cell_{}_{}.glb", coord.x, coord.z); }

std::string level_bake_doc_name(std::string_view documentPath) {
    std::string name = file_name_of(documentPath);
    if (ends_with(to_lower(name), kDocSuffix)) name.resize(name.size() - std::string_view(kDocSuffix).size());
    return name;
}

std::string level_bake_default_folder(std::string_view documentPath) {
    return "assets/levels/" + level_bake_doc_name(documentPath);
}

std::string level_bake_file_path(std::string_view folder, std::string_view file) {
    std::string out(folder);
    while (!out.empty() && out.back() == '/') out.pop_back();
    return out.empty() ? std::string(file) : out + "/" + std::string(file);
}

std::string level_bake_manifest_path(std::string_view folder, std::string_view documentPath) {
    return level_bake_file_path(folder, level_bake_doc_name(documentPath) + kLevelBakeManifestSuffix);
}

std::string level_bake_cell_hash(const LevelDoc& doc, const LevelCell& cell) {
    LevelDoc part;
    part.cellSize = doc.cellSize;
    part.materials = doc.materials;
    for (std::uint32_t i : cell.brushes) {
        if (i >= doc.brushes.size()) continue;
        LevelBrush b = doc.brushes[i];
        b.id.clear();
        b.name.clear();
        b.tags.clear();
        b.group.clear();
        b.locked = false;
        part.brushes.push_back(std::move(b));
    }
    Json j = level_doc_to_json(part);
    j["coord"] = Json::array({cell.coord.x, cell.coord.z});
    j["bakeVersion"] = kLevelBakeVersion;
    j["lightmapUvVersion"] = kLightmapUvVersion;
    return sha256_hex(std::string_view(j.dump()));
}

std::string level_bake_doc_hash(const LevelDoc& doc) {
    return sha256_hex(std::string_view(level_doc_to_json(doc).dump()));
}

Json level_bake_manifest_to_json(const LevelBakeManifest& m) {
    Json cells = Json::array();
    for (const LevelBakeCell& c : m.cells)
        cells.push_back(Json::object({{"x", c.x},
                                      {"z", c.z},
                                      {"file", c.file},
                                      {"inputHash", c.inputHash},
                                      {"bytes", c.bytes},
                                      {"sha256", c.sha256},
                                      {"bounds", Json::object({{"min", vec_json(c.bmin)}, {"max", vec_json(c.bmax)}})},
                                      {"vertices", c.vertices},
                                      {"triangles", c.triangles}}));
    Json slots = Json::array();
    for (const std::string& s : m.slotsWithMaterialFile) slots.push_back(s);
    return Json::object({{"format", kLevelBakeFormat},
                         {"document", m.document},
                         {"cellSize", round4(m.cellSize)},
                         {"bakeVersion", m.bakeVersion},
                         {"lightmapUvVersion", m.lightmapUvVersion},
                         {"docHash", m.docHash},
                         {"slotsWithMaterialFile", slots},
                         {"cells", cells}});
}

Result<LevelBakeManifest> parse_level_bake_manifest(const Json& json, std::string_view file) {
    if (!json.is_object()) return bad(file, "/", "expected an object");
    if (json.value("format", std::string()) != kLevelBakeFormat)
        return bad(file, "/format", std::string("expected \"") + kLevelBakeFormat + "\"");
    LevelBakeManifest m;
    m.document = json.value("document", std::string());
    if (m.document.empty()) return bad(file, "/document", "expected the project path of the level document");
    if (!json.contains("cellSize") || !json["cellSize"].is_number()) return bad(file, "/cellSize", "expected a number");
    m.cellSize = json["cellSize"].get<float>();
    if (!json.contains("bakeVersion") || !json["bakeVersion"].is_number_integer())
        return bad(file, "/bakeVersion", "expected a whole number");
    m.bakeVersion = json["bakeVersion"].get<int>();
    if (!json.contains("lightmapUvVersion") || !json["lightmapUvVersion"].is_number_integer())
        return bad(file, "/lightmapUvVersion", "expected a whole number");
    m.lightmapUvVersion = json["lightmapUvVersion"].get<int>();
    m.docHash = json.value("docHash", std::string());
    if (json.contains("slotsWithMaterialFile")) {
        const Json& s = json["slotsWithMaterialFile"];
        if (!s.is_array()) return bad(file, "/slotsWithMaterialFile", "expected a list of slot names");
        for (const Json& e : s)
            if (e.is_string()) m.slotsWithMaterialFile.push_back(e.get<std::string>());
    }
    if (!json.contains("cells") || !json["cells"].is_array()) return bad(file, "/cells", "expected a list of columns");
    const Json& cells = json["cells"];
    if (cells.size() > kLevelBakeMaxCells)
        return bad(file, "/cells",
                   std::format("lists {} columns, more than the {} a level has", cells.size(), kLevelBakeMaxCells));
    for (std::size_t i = 0; i < cells.size(); ++i) {
        const Json& c = cells[i];
        const std::string at = "/cells/" + std::to_string(i);
        if (!c.is_object()) return bad(file, at, "expected an object");
        LevelBakeCell out;
        for (const char* key : {"x", "z"}) {
            if (!c.contains(key) || !c[key].is_number_integer())
                return bad(file, at + "/" + key, "expected a whole number");
            const long long v = c[key].get<long long>();
            if (v < -100000 || v > 100000) return bad(file, at + "/" + key, "is out of range");
            (key[0] == 'x' ? out.x : out.z) = std::int32_t(v);
        }
        if (c.contains("file") && !c["file"].is_string())
            return bad(file, at + "/file", "expected a file name (a string)");
        out.file = c.value("file", std::string());
        // The only names level.bake writes: "" (a column with nothing to draw) or the cell's own name. Anything else could
        // point level.bake's cleanup at another file of the bake folder (the manifest, the level document, a live cell).
        if (!out.file.empty() && out.file != level_bake_cell_file({out.x, out.z}))
            return bad(file, at + "/file",
                       "expected \"" + level_bake_cell_file({out.x, out.z}) + "\" (the name of column " +
                           std::to_string(out.x) + "," + std::to_string(out.z) +
                           ") or \"\" for a column with nothing to draw, got \"" + out.file + "\"");
        out.inputHash = c.value("inputHash", std::string());
        out.sha256 = c.value("sha256", std::string());
        if (!c.contains("bytes") || !c["bytes"].is_number_unsigned())
            return bad(file, at + "/bytes", "expected a size in bytes");
        out.bytes = c["bytes"].get<std::uint64_t>();
        out.vertices = c.value("vertices", std::uint64_t(0));
        out.triangles = c.value("triangles", std::uint64_t(0));
        if (c.contains("bounds") && c["bounds"].is_object()) {
            auto read = [](const Json& a, Vec3& v) {
                if (a.is_array() && a.size() == 3 && a[0].is_number() && a[1].is_number() && a[2].is_number())
                    v = {a[0].get<float>(), a[1].get<float>(), a[2].get<float>()};
            };
            read(c["bounds"].value("min", Json()), out.bmin);
            read(c["bounds"].value("max", Json()), out.bmax);
        }
        m.cells.push_back(std::move(out));
    }
    return m;
}

Result<LevelBakeManifest> load_level_bake_manifest(std::string_view path) {
    auto text = fs::read_text(path);
    if (!text)
        return Error{std::string(path) + ": cannot read the level bake manifest: " + text.error().message,
                     "Run level.bake on the level document to write it."};
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    return parse_level_bake_manifest(*json, path);
}

const char* level_bake_cell_state_name(LevelBakeCellState s) {
    switch (s) {
        case LevelBakeCellState::Fresh: return "fresh";
        case LevelBakeCellState::Stale: return "stale";
        case LevelBakeCellState::Missing: return "missing";
        case LevelBakeCellState::Removed: return "removed";
    }
    return "missing";
}

int LevelBakeCheck::count(LevelBakeCellState s) const {
    return int(std::count_if(cells.begin(), cells.end(), [&](const LevelBakeCellStatus& c) { return c.state == s; }));
}

LevelBakeCheck level_bake_check(const LevelDoc& doc, const std::vector<LevelCell>& cells,
                                const LevelBakeManifest* manifest, std::string_view folder, bool verifyHash) {
    LevelBakeCheck out;
    out.manifestFound = manifest != nullptr;
    auto add = [&](LevelCellCoord coord, LevelBakeCellState state, std::string reason) {
        out.cells.push_back({coord, state, std::move(reason)});
        if (state != LevelBakeCellState::Fresh && out.reason.empty())
            out.reason = std::format("column ({}, {}) is {}: {}", coord.x, coord.z, level_bake_cell_state_name(state),
                                     out.cells.back().reason);
    };
    if (!manifest) {
        for (const LevelCell& c : cells)
            out.cells.push_back({c.coord, LevelBakeCellState::Missing, "no bake was found"});
        out.reason = "the level has not been baked (no manifest)";
        return out;
    }
    const bool versions =
        manifest->bakeVersion == kLevelBakeVersion && manifest->lightmapUvVersion == kLightmapUvVersion;
    const bool sameSize = std::abs(manifest->cellSize - doc.cellSize) < 0.0001f;
    // the manifest's columns by coordinate: a lookup per document column must not scan the manifest (a level has thousands)
    const auto key = [](std::int32_t x, std::int32_t z) {
        return (std::uint64_t(std::uint32_t(x)) << 32) | std::uint32_t(z);
    };
    std::unordered_map<std::uint64_t, const LevelBakeCell*> byCoord;
    byCoord.reserve(manifest->cells.size());
    for (const LevelBakeCell& b : manifest->cells) byCoord.emplace(key(b.x, b.z), &b);
    std::unordered_set<std::uint64_t> listedCoords;
    listedCoords.reserve(cells.size());
    for (const LevelCell& c : cells) listedCoords.insert(key(c.coord.x, c.coord.z));
    for (const LevelCell& c : cells) {
        const auto found = byCoord.find(key(c.coord.x, c.coord.z));
        const LevelBakeCell* baked = found == byCoord.end() ? nullptr : found->second;
        if (!baked) {
            add(c.coord, LevelBakeCellState::Missing, "the manifest does not list it");
            continue;
        }
        const std::int64_t size = baked->file.empty() ? 0 : fs::file_size(level_bake_file_path(folder, baked->file));
        if (size < 0) {
            add(c.coord, LevelBakeCellState::Missing, "'" + baked->file + "' is not there");
        } else if (!versions || !sameSize) {
            add(c.coord, LevelBakeCellState::Stale, "baked with another version of the bake or another cellSize");
        } else if (baked->inputHash != level_bake_cell_hash(doc, c)) {
            add(c.coord, LevelBakeCellState::Stale, "the document changed since it was baked");
        } else if (std::uint64_t(size) != baked->bytes) {
            add(c.coord, LevelBakeCellState::Stale, "'" + baked->file + "' has another size than the manifest says");
        } else if (verifyHash && !baked->file.empty() && !baked->sha256.empty() &&
                   file_sha256(level_bake_file_path(folder, baked->file)) != baked->sha256) {
            add(c.coord, LevelBakeCellState::Stale,
                "'" + baked->file + "' is not the file that was baked (its hash differs from the manifest's)");
        } else {
            add(c.coord, LevelBakeCellState::Fresh, {});
        }
    }
    for (const LevelBakeCell& b : manifest->cells) {
        if (listedCoords.find(key(b.x, b.z)) == listedCoords.end())
            add({b.x, b.z}, LevelBakeCellState::Removed, "the document has nothing in it any more");
    }
    out.fresh = out.reason.empty();
    return out;
}

}  // namespace fa
