#include "fa/scene/voxel_doc.h"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <mutex>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/vfx.h"

namespace fa {

namespace {

// The shortest decimal that reads back as exactly this float (to_json(float) rounds to 4 decimals, which loses 1/30 and
// 0.00015). The JSON number is the double of that decimal, which prints with its own shortest digits and parses back to the
// same float.
Json exact_float(float v) {
    char buf[64];
    const auto r = std::to_chars(buf, buf + sizeof buf, v);
    if (r.ec != std::errc()) return Json(double(v));
    return Json(std::strtod(std::string(buf, r.ptr).c_str(), nullptr));
}

// The largest file load_voxel_doc reads: the biggest legal document (64 Mi cells of one-cell runs) is about 171 MB of text.
constexpr std::int64_t kMaxDocFileBytes = std::int64_t{256} << 20;

const char* kVoxelForm =
    "A voxel document is {\"format\": \"factoria.voxel/1\", \"size\": [16, 16, 16], \"palette\": [\"#c0392b\"], "
    "\"frames\": [{\"duration\": 0.1, \"chunks\": [[{\"at\": [0, 0, 0], \"cells\": \"<base64 of the RLE>\"}]]}]}; "
    "only \"format\" and \"size\" are required (see the header fa/scene/voxel_doc.h and schemas/voxel.schema.json).";

// The longest RLE of one chunk: no two neighbours equal, so one pair per cell.
constexpr std::size_t kChunkCells = std::size_t(kVoxelChunk) * kVoxelChunk * kVoxelChunk;
constexpr std::size_t kMaxChunkBytes = kChunkCells * 2;
constexpr std::size_t kMaxChunkText = (kMaxChunkBytes + 2) / 3 * 4;

Error doc_error(std::string_view file, const std::string& pointer, const std::string& message,
                const std::string& hint) {
    return Error{std::format("{}: {}: {}", file, pointer.empty() ? "/" : pointer, message), hint};
}

Result<void> check_keys(const Json& obj, const std::string& base, const std::vector<std::string>& known,
                        std::string_view file, const char* what) {
    for (auto it = obj.begin(); it != obj.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            return doc_error(file, base + "/" + it.key(), std::format("unknown key '{}' in {}", it.key(), what),
                             did_you_mean(it.key(), known) + " " + kVoxelForm);
    return {};
}

// An integer in [lo, hi]: the range is checked before the value is narrowed.
bool read_int(const Json& v, long long lo, long long hi, int& out) {
    if (!v.is_number_integer()) return false;
    const double d = v.get<double>();
    if (!(d >= double(lo) && d <= double(hi))) return false;
    out = int(v.get<long long>());
    return true;
}

// A number in (lo, hi] or [lo, hi].
Result<void> read_float(const Json& v, const std::string& ptr, std::string_view file, const char* what, double lo,
                        double hi, bool loOpen, float& out) {
    if (!v.is_number() || !std::isfinite(v.get<double>()))
        return doc_error(file, ptr, std::format("{} must be a number", what),
                         std::format("Write a number from {} to {}.", lo, hi));
    const double d = v.get<double>();
    if (d > hi || d < lo || (loOpen && d <= lo))
        return doc_error(file, ptr,
                         std::format("{} is {}, outside {}{} to {}", what, d, loOpen ? "above " : "", lo, hi),
                         std::format("Use a number from {} to {}.", lo, hi));
    out = float(d);
    return {};
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool parse_color(const std::string& s, VoxelColor& out) {
    if ((s.size() != 7 && s.size() != 9) || s[0] != '#') return false;
    int v[8] = {0, 0, 0, 0, 0, 0, 15, 15};
    for (std::size_t i = 1; i < s.size(); ++i) {
        v[i - 1] = hex_digit(s[i]);
        if (v[i - 1] < 0) return false;
    }
    out = VoxelColor{std::uint8_t(v[0] * 16 + v[1]), std::uint8_t(v[2] * 16 + v[3]), std::uint8_t(v[4] * 16 + v[5]),
                     std::uint8_t(v[6] * 16 + v[7])};
    return true;
}

std::string color_text(const VoxelColor& c) {
    return c.a == 255 ? std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b)
                      : std::format("#{:02x}{:02x}{:02x}{:02x}", c.r, c.g, c.b, c.a);
}

// The cells of the chunk (cx, cy, cz) of a grid: where it starts and how far it reaches (cut by the grid's edge).
struct ChunkBox {
    int x0, y0, z0, w, h, d;
};
bool chunk_box(const VoxelGrid& g, int cx, int cy, int cz, ChunkBox& b) {
    if (cx < 0 || cy < 0 || cz < 0) return false;
    b.x0 = cx * kVoxelChunk;
    b.y0 = cy * kVoxelChunk;
    b.z0 = cz * kVoxelChunk;
    if (b.x0 >= g.sx || b.y0 >= g.sy || b.z0 >= g.sz) return false;
    b.w = std::min(kVoxelChunk, g.sx - b.x0);
    b.h = std::min(kVoxelChunk, g.sy - b.y0);
    b.d = std::min(kVoxelChunk, g.sz - b.z0);
    return true;
}

int chunks_along(int cells) { return (cells + kVoxelChunk - 1) / kVoxelChunk; }

bool base64_text_ok(std::string_view t) {
    if (t.size() % 4 != 0) return false;
    std::size_t pad = 0;
    for (std::size_t i = 0; i < t.size(); ++i) {
        const char c = t[i];
        if (c == '=') {
            if (i + 2 < t.size() || ++pad > 2) return false;
            continue;
        }
        if (pad) return false;  // a letter after the padding
        const bool ok =
            (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '+' || c == '/';
        if (!ok) return false;
    }
    return true;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ chunks --
std::string voxel_encode_chunk(const VoxelGrid& grid, int cx, int cy, int cz) {
    ChunkBox b{};
    if (!chunk_box(grid, cx, cy, cz, b)) return {};
    std::vector<std::uint8_t> bytes;
    bool any = false;
    int run = 0;
    std::uint8_t value = 0;
    auto flush = [&] {
        if (run > 0) {
            bytes.push_back(std::uint8_t(run - 1));
            bytes.push_back(value);
        }
        run = 0;
    };
    for (int y = 0; y < b.h; ++y)
        for (int z = 0; z < b.d; ++z) {
            const std::uint8_t* row = &grid.cells[grid.index(b.x0, b.y0 + y, b.z0 + z)];
            for (int x = 0; x < b.w; ++x) {
                const std::uint8_t c = row[x];
                any = any || c != 0;
                if (run > 0 && c == value && run < 256) {
                    ++run;
                } else {
                    flush();
                    value = c;
                    run = 1;
                }
            }
        }
    flush();
    if (!any) return {};
    return base64_encode(bytes.data(), bytes.size());
}

Result<void> voxel_decode_chunk(std::string_view text, VoxelGrid& grid, int cx, int cy, int cz) {
    ChunkBox b{};
    if (!chunk_box(grid, cx, cy, cz, b))
        return make_error(
            std::format("chunk [{}, {}, {}] is outside the grid ({} x {} x {} cells, {} x {} x {} chunks)", cx, cy, cz,
                        grid.sx, grid.sy, grid.sz, chunks_along(grid.sx), chunks_along(grid.sy), chunks_along(grid.sz)),
            "Chunk coordinates count 32-cell blocks from 0; remove the chunk or make \"size\" larger.");
    if (text.size() > kMaxChunkText)
        return make_error(std::format("the chunk text has {} characters, more than the {} the longest chunk needs",
                                      text.size(), kMaxChunkText),
                          "A chunk is the base64 of the run-length pairs of at most 32 x 32 x 32 cells.");
    if (!base64_text_ok(text))
        return make_error("the chunk text is not standard base64 with padding",
                          "Write the base64 (A-Z a-z 0-9 + /, padded with =) of the (count - 1, value) byte pairs.");
    const std::vector<unsigned char> bytes = base64_decode(text);
    if (bytes.size() % 2 != 0)
        return make_error(std::format("the chunk has {} bytes, which is odd", bytes.size()),
                          "The bytes come in pairs: (run length - 1, palette index).");
    const std::size_t total = std::size_t(b.w) * std::size_t(b.h) * std::size_t(b.d);
    std::size_t done = 0;
    int x = 0, z = 0, y = 0;
    for (std::size_t i = 0; i < bytes.size(); i += 2) {
        const std::size_t n = std::size_t(bytes[i]) + 1;
        if (n > total - done)
            return make_error(
                std::format("the runs of the chunk cover more than its {} cells (pair {})", total, i / 2),
                std::format("This chunk is {} x {} x {} cells (a chunk on the edge of the grid is smaller "
                            "than 32); the pairs must add up to exactly that.",
                            b.w, b.h, b.d));
        const std::uint8_t v = bytes[i + 1];
        for (std::size_t k = 0; k < n; ++k) {
            grid.cells[grid.index(b.x0 + x, b.y0 + y, b.z0 + z)] = v;
            if (++x == b.w) {
                x = 0;
                if (++z == b.d) {
                    z = 0;
                    ++y;
                }
            }
        }
        done += n;
    }
    if (done != total)
        return make_error(std::format("the runs of the chunk cover {} cells, but it has {}", done, total),
                          std::format("This chunk is {} x {} x {} cells; add the missing runs.", b.w, b.h, b.d));
    return {};
}

// ---------------------------------------------------------------------------------------------------------- document --
bool operator==(const VoxelDoc& a, const VoxelDoc& b) {
    return a.size == b.size && a.voxelSize == b.voxelSize && a.pivot.x == b.pivot.x && a.pivot.y == b.pivot.y &&
           a.pivot.z == b.pivot.z && a.palette == b.palette && a.materials == b.materials && a.layers == b.layers &&
           a.frames == b.frames && a.grids == b.grids;
}

Result<VoxelDoc> make_voxel_doc(VoxelCoord size) {
    if (!voxel_grid_size_ok(size.x, size.y, size.z))
        return make_error(std::format("a voxel model of {} x {} x {} cells is not allowed", size.x, size.y, size.z),
                          std::format("Each side is 1 to {} cells and the whole model at most {} cells.", kVoxelMaxSide,
                                      kVoxelMaxCells));
    VoxelDoc doc;
    doc.size = size;
    doc.layers.push_back(VoxelLayer{"Layer 1", true});
    doc.frames.push_back(VoxelFrame{});
    doc.grids.emplace_back(size.x, size.y, size.z);
    return doc;
}

Result<VoxelDoc> parse_voxel_doc(const Json& json, std::string_view file) {
    if (!json.is_object()) return doc_error(file, "", "a voxel document is a JSON object", kVoxelForm);
    static const std::vector<std::string> topKeys = {"$schema", "format",    "size",   "voxelSize", "pivot",
                                                     "palette", "materials", "layers", "frames"};
    if (auto r = check_keys(json, "", topKeys, file, "a voxel document"); !r) return r.error();
    if (!json.contains("format") || !json["format"].is_string() || json["format"].get<std::string>() != kVoxelFormat)
        return doc_error(file, "/format", std::format("\"format\" must be \"{}\"", kVoxelFormat),
                         std::string("Add \"format\": \"") + kVoxelFormat + "\". " + kVoxelForm);

    VoxelDoc doc;
    // size
    if (!json.contains("size"))
        return doc_error(file, "/size", "\"size\" is missing", "Add \"size\": [x, y, z], the cells along each axis.");
    {
        const Json& s = json["size"];
        if (!s.is_array() || s.size() != 3)
            return doc_error(file, "/size", "\"size\" must be an array of three integers [x, y, z]",
                             "Write \"size\": [16, 24, 16].");
        int side[3] = {1, 1, 1};
        for (std::size_t i = 0; i < 3; ++i)
            if (!read_int(s[i], 1, kVoxelMaxSide, side[i]))
                return doc_error(file, "/size/" + std::to_string(i),
                                 std::format("the {} side must be an integer from 1 to {}",
                                             i == 0 ? "x" : (i == 1 ? "y" : "z"), kVoxelMaxSide),
                                 "Count the cells along the axis; use a smaller model or split it in several.");
        if (!voxel_grid_size_ok(side[0], side[1], side[2]))
            return doc_error(
                file, "/size",
                std::format("{} x {} x {} is {} cells, more than the {} one grid may hold", side[0], side[1], side[2],
                            std::uint64_t(side[0]) * std::uint64_t(side[1]) * std::uint64_t(side[2]), kVoxelMaxCells),
                "Make one side smaller; a model of 256 x 256 x 256 is the usual limit of voxel art.");
        doc.size = VoxelCoord{side[0], side[1], side[2]};
    }
    if (json.contains("voxelSize"))
        if (auto r = read_float(json["voxelSize"], "/voxelSize", file, "\"voxelSize\"", 0.0001, 1000.0, false,
                                doc.voxelSize);
            !r)
            return r.error();
    if (json.contains("pivot")) {
        const Json& p = json["pivot"];
        if (!p.is_array() || p.size() != 3)
            return doc_error(file, "/pivot", "\"pivot\" must be an array of three numbers [x, y, z] (in cells)",
                             "Write \"pivot\": [8, 0, 8] for the middle of the bottom of a 16-cell-wide model.");
        float v[3] = {};
        for (std::size_t i = 0; i < 3; ++i)
            if (auto r = read_float(p[i], "/pivot/" + std::to_string(i), file, "a pivot component", -1.0e6, 1.0e6,
                                    false, v[i]);
                !r)
                return r.error();
        doc.pivot = Vec3{v[0], v[1], v[2]};
    }
    // palette
    if (json.contains("palette")) {
        const Json& pal = json["palette"];
        if (!pal.is_array() || pal.size() > 255)
            return doc_error(file, "/palette", "\"palette\" must be an array of at most 255 colour strings",
                             "Index 0 is the empty cell and has no entry: the first colour is index 1.");
        for (std::size_t i = 0; i < pal.size(); ++i) {
            VoxelColor c;
            if (!pal[i].is_string() || !parse_color(pal[i].get<std::string>(), c))
                return doc_error(file, "/palette/" + std::to_string(i),
                                 "a palette entry must be \"#rrggbb\" or \"#rrggbbaa\"",
                                 "Write the colour in hexadecimal, for example \"#c0392b\" (red) or \"#ffffff80\" "
                                 "(half transparent white).");
            doc.palette[i + 1] = c;
        }
    }
    // materials
    if (json.contains("materials")) {
        const Json& mats = json["materials"];
        if (!mats.is_object())
            return doc_error(file, "/materials", "\"materials\" must be an object {\"<palette index>\": {...}}",
                             "Write \"materials\": {\"3\": {\"emissive\": 0.6}}.");
        static const std::vector<std::string> matKeys = {"emissive", "roughness", "metalness", "transparency"};
        for (auto it = mats.begin(); it != mats.end(); ++it) {
            const std::string ptr = "/materials/" + it.key();
            int index = 0;
            const std::string& k = it.key();
            const bool digits = !k.empty() && k.size() <= 3 &&
                                std::all_of(k.begin(), k.end(), [](char c) { return c >= '0' && c <= '9'; });
            if (digits) index = std::stoi(k);
            if (!digits || index < 1 || index > 255 || std::to_string(index) != k)
                return doc_error(file, ptr, std::format("'{}' is not a palette index", k),
                                 "The keys of \"materials\" are the palette indices 1 to 255 as text: \"3\".");
            const Json& m = it.value();
            if (!m.is_object())
                return doc_error(file, ptr, "a material is an object {\"emissive\": 0.6}",
                                 "The keys are emissive, roughness, metalness and transparency, each 0..1.");
            if (auto r = check_keys(m, ptr, matKeys, file, "a material"); !r) return r.error();
            VoxelMaterial& out = doc.materials[std::size_t(index)];
            struct Slot {
                const char* key;
                float* field;
            };
            for (const Slot& s : {Slot{"emissive", &out.emissive}, Slot{"roughness", &out.roughness},
                                  Slot{"metalness", &out.metalness}, Slot{"transparency", &out.transparency}})
                if (m.contains(s.key))
                    if (auto r = read_float(m[s.key], ptr + "/" + s.key, file, std::format("\"{}\"", s.key).c_str(),
                                            0.0, 1.0, false, *s.field);
                        !r)
                        return r.error();
        }
    }
    // layers
    if (json.contains("layers")) {
        const Json& ls = json["layers"];
        if (!ls.is_array() || ls.empty() || ls.size() > std::size_t(kVoxelMaxLayers))
            return doc_error(
                file, "/layers", std::format("\"layers\" must be an array of 1 to {} layers", kVoxelMaxLayers),
                "Write \"layers\": [{\"name\": \"body\", \"visible\": true}], or leave the key out for one "
                "layer.");
        static const std::vector<std::string> layerKeys = {"name", "visible"};
        std::set<std::string> names;
        for (std::size_t i = 0; i < ls.size(); ++i) {
            const std::string ptr = "/layers/" + std::to_string(i);
            const Json& l = ls[i];
            if (!l.is_object()) return doc_error(file, ptr, "a layer is an object {\"name\": \"body\"}", kVoxelForm);
            if (auto r = check_keys(l, ptr, layerKeys, file, "a layer"); !r) return r.error();
            if (!l.contains("name") || !l["name"].is_string() || l["name"].get<std::string>().empty())
                return doc_error(file, ptr + "/name", "every layer needs a \"name\" (a non-empty string)",
                                 "Write \"name\": \"body\".");
            VoxelLayer layer;
            layer.name = l["name"].get<std::string>();
            if (!names.insert(layer.name).second)
                return doc_error(file, ptr + "/name", std::format("two layers are named '{}'", layer.name),
                                 "Give every layer its own name: commands and scripts name a layer by it.");
            if (l.contains("visible")) {
                if (!l["visible"].is_boolean())
                    return doc_error(file, ptr + "/visible", "\"visible\" must be true or false",
                                     "A hidden layer is kept in the file but left out of flatten, meshes and sheets.");
                layer.visible = l["visible"].get<bool>();
            }
            doc.layers.push_back(std::move(layer));
        }
    } else {
        doc.layers.push_back(VoxelLayer{"Layer 1", true});
    }
    // frames: the count first, the total number of cells next, and only then the memory.
    const std::size_t frameCount = json.contains("frames") && json["frames"].is_array() ? json["frames"].size() : 1;
    if (json.contains("frames")) {
        const Json& fs = json["frames"];
        if (!fs.is_array() || fs.empty() || fs.size() > std::size_t(kVoxelMaxFrames))
            return doc_error(file, "/frames",
                             std::format("\"frames\" must be an array of 1 to {} frames", kVoxelMaxFrames),
                             "Write \"frames\": [{\"duration\": 0.1}], or leave the key out for one frame.");
    }
    const std::uint64_t cellsPerGrid =
        std::uint64_t(doc.size.x) * std::uint64_t(doc.size.y) * std::uint64_t(doc.size.z);
    const std::uint64_t totalCells = cellsPerGrid * std::uint64_t(doc.layers.size()) * std::uint64_t(frameCount);
    if (totalCells > kVoxelDocMaxCells)
        return doc_error(
            file, json.contains("frames") ? "/frames" : "/layers",
            std::format("{} frames x {} layers x {} cells = {} cells, more than the {} one document may hold",
                        frameCount, doc.layers.size(), cellsPerGrid, totalCells, kVoxelDocMaxCells),
            "Make the model smaller, or keep fewer layers or frames (one grid is held in memory for each "
            "frame and layer).");
    doc.frames.reserve(frameCount);
    doc.grids.assign(frameCount * doc.layers.size(), VoxelGrid(doc.size.x, doc.size.y, doc.size.z));
    if (!json.contains("frames")) {
        doc.frames.push_back(VoxelFrame{});
        return doc;
    }
    static const std::vector<std::string> frameKeys = {"duration", "chunks"};
    static const std::vector<std::string> chunkKeys = {"at", "cells"};
    const int cxN = chunks_along(doc.size.x), cyN = chunks_along(doc.size.y), czN = chunks_along(doc.size.z);
    for (std::size_t f = 0; f < frameCount; ++f) {
        const Json& fr = json["frames"][f];
        const std::string fp = "/frames/" + std::to_string(f);
        if (!fr.is_object())
            return doc_error(file, fp, "a frame is an object {\"duration\": 0.1, \"chunks\": [...]}", kVoxelForm);
        if (auto r = check_keys(fr, fp, frameKeys, file, "a frame"); !r) return r.error();
        VoxelFrame frame;
        if (fr.contains("duration"))
            if (auto r = read_float(fr["duration"], fp + "/duration", file, "\"duration\"", 0.0, 3600.0, true,
                                    frame.duration);
                !r)
                return r.error();
        doc.frames.push_back(frame);
        if (!fr.contains("chunks")) continue;
        const Json& perLayer = fr["chunks"];
        if (!perLayer.is_array() || perLayer.size() > doc.layers.size())
            return doc_error(file, fp + "/chunks",
                             std::format("\"chunks\" must be an array with one list of chunks per layer (at most {})",
                                         doc.layers.size()),
                             "Write \"chunks\": [[chunks of layer 0], [chunks of layer 1]]; a shorter list leaves the "
                             "last layers empty.");
        for (std::size_t l = 0; l < perLayer.size(); ++l) {
            const std::string lp = fp + "/chunks/" + std::to_string(l);
            const Json& list = perLayer[l];
            if (!list.is_array())
                return doc_error(file, lp,
                                 "the chunks of a layer are an array of {\"at\": [cx, cy, cz], \"cells\": \"...\"}",
                                 "Write [] for a layer with no cells.");
            VoxelGrid& grid = doc.grid(f, l);
            std::vector<char> seen(std::size_t(cxN) * std::size_t(cyN) * std::size_t(czN), 0);
            for (std::size_t c = 0; c < list.size(); ++c) {
                const std::string cp = lp + "/" + std::to_string(c);
                const Json& ch = list[c];
                if (!ch.is_object())
                    return doc_error(file, cp, "a chunk is an object {\"at\": [cx, cy, cz], \"cells\": \"<base64>\"}",
                                     kVoxelForm);
                if (auto r = check_keys(ch, cp, chunkKeys, file, "a chunk"); !r) return r.error();
                if (!ch.contains("at") || !ch["at"].is_array() || ch["at"].size() != 3)
                    return doc_error(file, cp + "/at", "\"at\" must be the chunk coordinates [cx, cy, cz]",
                                     "A chunk is 32 x 32 x 32 cells: the cell (40, 3, 0) is in the chunk [1, 0, 0].");
                int at[3] = {0, 0, 0};
                const int limit[3] = {cxN, cyN, czN};
                for (std::size_t i = 0; i < 3; ++i)
                    if (!read_int(ch["at"][i], 0, limit[i] - 1, at[i]))
                        return doc_error(
                            file, cp + "/at/" + std::to_string(i),
                            std::format("the chunk coordinate must be an integer from 0 to {}", limit[i] - 1),
                            std::format("The model is {} x {} x {} cells, which is {} x {} x {} chunks of 32.",
                                        doc.size.x, doc.size.y, doc.size.z, cxN, cyN, czN));
                char& mark = seen[std::size_t(at[0]) +
                                  std::size_t(cxN) * (std::size_t(at[2]) + std::size_t(czN) * std::size_t(at[1]))];
                if (mark)
                    return doc_error(file, cp + "/at",
                                     std::format("the chunk [{}, {}, {}] is listed twice", at[0], at[1], at[2]),
                                     "Keep one entry per chunk.");
                mark = 1;
                if (!ch.contains("cells") || !ch["cells"].is_string())
                    return doc_error(
                        file, cp + "/cells", "\"cells\" must be the base64 text of the chunk's runs",
                        "Use voxel.set and the other voxel commands to write cells, or see the format at the "
                        "top of fa/scene/voxel_doc.h.");
                if (auto r = voxel_decode_chunk(ch["cells"].get<std::string>(), grid, at[0], at[1], at[2]); !r)
                    return doc_error(file, cp + "/cells", r.error().message, r.error().hint);
            }
        }
    }
    return doc;
}

Json voxel_doc_to_json(const VoxelDoc& doc) {
    Json out = Json::object();
    out["format"] = kVoxelFormat;
    out["size"] = Json::array({doc.size.x, doc.size.y, doc.size.z});
    out["voxelSize"] = exact_float(doc.voxelSize);
    out["pivot"] = Json::array({exact_float(doc.pivot.x), exact_float(doc.pivot.y), exact_float(doc.pivot.z)});
    Json palette = Json::array();
    int last = 0;
    for (int i = 1; i < 256; ++i)
        if (!(doc.palette[std::size_t(i)] == VoxelColor{})) last = i;
    for (int i = 1; i <= last; ++i) palette.push_back(color_text(doc.palette[std::size_t(i)]));
    out["palette"] = palette;
    Json mats = Json::object();
    for (int i = 1; i < 256; ++i) {
        const VoxelMaterial& m = doc.materials[std::size_t(i)];
        if (m == VoxelMaterial{}) continue;
        const VoxelMaterial d;
        Json o = Json::object();
        if (m.emissive != d.emissive) o["emissive"] = exact_float(m.emissive);
        if (m.roughness != d.roughness) o["roughness"] = exact_float(m.roughness);
        if (m.metalness != d.metalness) o["metalness"] = exact_float(m.metalness);
        if (m.transparency != d.transparency) o["transparency"] = exact_float(m.transparency);
        mats[std::to_string(i)] = std::move(o);
    }
    if (!mats.empty()) out["materials"] = std::move(mats);
    Json layers = Json::array();
    for (const VoxelLayer& l : doc.layers) layers.push_back(Json{{"name", l.name}, {"visible", l.visible}});
    out["layers"] = std::move(layers);
    Json frames = Json::array();
    const int cxN = chunks_along(doc.size.x), cyN = chunks_along(doc.size.y), czN = chunks_along(doc.size.z);
    for (std::size_t f = 0; f < doc.frames.size(); ++f) {
        Json perLayer = Json::array();
        for (std::size_t l = 0; l < doc.layers.size(); ++l) {
            Json list = Json::array();
            const VoxelGrid& grid = doc.grid(f, l);
            for (int cy = 0; cy < cyN; ++cy)
                for (int cz = 0; cz < czN; ++cz)
                    for (int cx = 0; cx < cxN; ++cx) {
                        std::string text = voxel_encode_chunk(grid, cx, cy, cz);
                        if (text.empty()) continue;
                        list.push_back(Json{{"at", Json::array({cx, cy, cz})}, {"cells", std::move(text)}});
                    }
            perLayer.push_back(std::move(list));
        }
        frames.push_back(Json{{"duration", exact_float(doc.frames[f].duration)}, {"chunks", std::move(perLayer)}});
    }
    out["frames"] = std::move(frames);
    return out;
}

int voxel_doc_clamp_frame(const VoxelDoc& doc, int frame) {
    const int last = int(std::min<std::size_t>(doc.frames.size(), std::size_t(1) << 30)) - 1;
    return std::clamp(frame, 0, std::max(last, 0));
}

VoxelGrid voxel_doc_flatten(const VoxelDoc& doc, int frame) {
    VoxelGrid out(doc.size.x, doc.size.y, doc.size.z);
    if (frame < 0 || std::size_t(frame) >= doc.frames.size()) return out;
    for (std::size_t l = 0; l < doc.layers.size(); ++l) {
        if (!doc.layers[l].visible) continue;
        const VoxelGrid& g = doc.grid(std::size_t(frame), l);
        for (std::size_t i = 0; i < out.cells.size(); ++i)
            if (g.cells[i] != 0) out.cells[i] = g.cells[i];
    }
    return out;
}

// ---------------------------------------------------------------------------------------------------------------- load --
namespace {
struct CacheEntry {
    std::int64_t mtime = 0;
    std::int64_t size = 0;
    std::uint64_t hash = 0;
    std::shared_ptr<const VoxelDoc> doc;
};
std::mutex g_mutex;
std::map<std::string, CacheEntry>& cache() {
    static auto* c = new std::map<std::string, CacheEntry>();  // leaked: a volume may load while statics are destroyed
    return *c;
}
std::uint64_t content_hash(std::string_view text) {
    std::uint64_t h = 1469598103934665603ULL;  // FNV-1a
    for (unsigned char c : text) h = (h ^ c) * 1099511628211ULL;
    return h;
}
}  // namespace

Result<std::shared_ptr<const VoxelDoc>> load_voxel_doc(std::string_view path) {
    return load_voxel_doc_at(path, fs::file_time_ns(std::filesystem::file_time_type::clock::now()));
}

Result<std::shared_ptr<const VoxelDoc>> load_voxel_doc_at(std::string_view pathView, std::int64_t nowNs) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    std::shared_ptr<const VoxelDoc> cached;
    std::uint64_t cachedHash = 0;
    VfxCacheUse use = VfxCacheUse::Parse;
    {
        std::lock_guard lock(g_mutex);
        auto it = cache().find(path);
        if (it != cache().end()) {
            use = vfx_cache_use(mtime, size, nowNs, true, it->second.mtime, it->second.size, false);
            if (use != VfxCacheUse::Parse) {
                cached = it->second.doc;
                cachedHash = it->second.hash;
            }
        }
    }
    if (use == VfxCacheUse::Trust) return cached;
    if (size > kMaxDocFileBytes)
        return make_error(
            std::format("{}: the voxel document is {} MiB, more than the {} MiB a voxel document may have", path,
                        size >> 20, kMaxDocFileBytes >> 20),
            "Split the model into several documents, make its size smaller or drop frames and layers; "
            "the limits are in fa/scene/voxel_doc.h.");
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the voxel document: " + text.error().message,
                          text.error().hint.empty() ? "Voxel documents are *.voxel.json files; check the path."
                                                    : text.error().hint);
    const std::uint64_t hash = content_hash(*text);
    if (cached && hash == cachedHash) {
        std::lock_guard lock(g_mutex);  // the file is the same: remember its new time so the next call trusts it again
        cache()[path] = CacheEntry{mtime, size, hash, cached};
        return cached;
    }
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto parsed = parse_voxel_doc(*json, path);
    if (!parsed) return parsed.error();
    std::shared_ptr<const VoxelDoc> shared = std::make_shared<const VoxelDoc>(std::move(*parsed));
    std::lock_guard lock(g_mutex);
    cache()[path] = CacheEntry{mtime, size, hash, shared};
    return shared;
}

void clear_voxel_doc_cache() {
    std::lock_guard lock(g_mutex);
    cache().clear();
}

// -------------------------------------------------------------------------------------------------------------- schema --
Json voxel_schema() {
    const Json integerSide = Json{{"type", "integer"}, {"minimum", 1}, {"maximum", kVoxelMaxSide}};
    Json s = Json::object();
    s["$schema"] = "https://json-schema.org/draft/2020-12/schema";
    s["$id"] = "https://factoria.dev/schemas/voxel.schema.json";
    s["title"] = "FactorIA voxel model (*.voxel.json)";
    s["description"] =
        "A model made of cubes of one palette colour: a size in cells, a palette of up to 255 colours, layers, and "
        "frames of "
        "cells stored per layer in 32 x 32 x 32 chunks (run-length pairs, base64). Edited by the voxel.* commands and "
        "the "
        "editor's Voxel panel; drawn by a VoxelVolume, baked to a .glb by voxel.bake and cut into a sprite stack by "
        "assets.bake_stack. Errors name the file and the JSON pointer. See fa/scene/voxel_doc.h for the cell order and "
        "the "
        "run-length format.";
    s["type"] = "object";
    s["required"] = Json::array({"format", "size"});
    s["additionalProperties"] = false;
    Json p = Json::object();
    p["$schema"] = Json{{"type", "string"}, {"description", "Optional schema reference for editors."}};
    p["format"] =
        Json{{"const", kVoxelFormat}, {"description", "File format identifier. Always \"factoria.voxel/1\"."}};
    Json size = Json{{"type", "array"}, {"minItems", 3}, {"maxItems", 3}, {"items", integerSide}};
    size["description"] = std::format("Cells along x, y and z (+X right, +Y up, +Z towards the viewer). Each 1 to {}, "
                                      "and the three multiplied at most {}.",
                                      kVoxelMaxSide, kVoxelMaxCells);
    p["size"] = std::move(size);
    p["voxelSize"] = Json{{"type", "number"},
                          {"minimum", 0.0001},
                          {"maximum", 1000},
                          {"default", 0.1},
                          {"description", "World units of one cell side. A VoxelVolume can override it."}};
    p["pivot"] =
        Json{{"type", "array"},
             {"minItems", 3},
             {"maxItems", 3},
             {"items", Json{{"type", "number"}}},
             {"description", "Where the model's origin sits, in cells [x, y, z]. [0, 0, 0] (default) = the corner "
                             "with the lowest x, y and z."}};
    p["palette"] = Json{{"type", "array"},
                        {"maxItems", 255},
                        {"items", Json{{"type", "string"}, {"pattern", "^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$"}}},
                        {"description", "The colours of the palette indices 1, 2, 3...: \"#rrggbb\" or \"#rrggbbaa\". "
                                        "Index 0 is the empty cell and has no entry."}};
    p["materials"] =
        Json{{"type", "object"},
             {"additionalProperties", Json{{"$ref", "#/$defs/material"}}},
             {"description", "Properties beyond the colour, keyed by the palette index as text (\"3\"). Only "
                             "indices that differ from the defaults are written."}};
    p["layers"] =
        Json{{"type", "array"},
             {"minItems", 1},
             {"maxItems", kVoxelMaxLayers},
             {"items", Json{{"$ref", "#/$defs/layer"}}},
             {"description", std::format("The layers, drawn in order (a later layer wins where it is not empty). At "
                                         "most {}, with unique names. Default: one layer \"Layer 1\".",
                                         kVoxelMaxLayers)}};
    p["frames"] =
        Json{{"type", "array"},
             {"minItems", 1},
             {"maxItems", kVoxelMaxFrames},
             {"items", Json{{"$ref", "#/$defs/frame"}}},
             {"description", std::format("The animation frames, each with the cells of every layer. At most {}, and "
                                         "frames x layers x cells at most {}. Default: one empty frame of 0.1 s.",
                                         kVoxelMaxFrames, kVoxelDocMaxCells)}};
    s["properties"] = std::move(p);

    Json defs = Json::object();
    defs["material"] =
        Json{{"type", "object"},
             {"additionalProperties", false},
             {"description", "What a palette index looks like beyond its colour."},
             {"properties",
              Json{{"emissive", Json{{"type", "number"},
                                     {"minimum", 0},
                                     {"maximum", 1},
                                     {"default", 0},
                                     {"description", "0..1: how much of its colour the cell gives out as light."}}},
                   {"roughness", Json{{"type", "number"},
                                      {"minimum", 0},
                                      {"maximum", 1},
                                      {"default", 0.8},
                                      {"description", "0..1: 0 = a mirror, 1 = fully rough."}}},
                   {"metalness",
                    Json{{"type", "number"}, {"minimum", 0}, {"maximum", 1}, {"default", 0}, {"description", "0..1."}}},
                   {"transparency", Json{{"type", "number"},
                                         {"minimum", 0},
                                         {"maximum", 1},
                                         {"default", 0},
                                         {"description", "0..1: 0 = opaque, 1 = invisible."}}}}}};
    defs["layer"] = Json{
        {"type", "object"},
        {"required", Json::array({"name"})},
        {"additionalProperties", false},
        {"properties",
         Json{{"name", Json{{"type", "string"}, {"minLength", 1}, {"description", "Unique in the document."}}},
              {"visible", Json{{"type", "boolean"},
                               {"default", true},
                               {"description", "A hidden layer is kept in the file but left out of the model."}}}}}};
    defs["frame"] =
        Json{{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              Json{{"duration", Json{{"type", "number"},
                                     {"exclusiveMinimum", 0},
                                     {"maximum", 3600},
                                     {"default", 0.1},
                                     {"description", "Seconds this frame shows in an animation."}}},
                   {"chunks", Json{{"type", "array"},
                                   {"items", Json{{"type", "array"}, {"items", Json{{"$ref", "#/$defs/chunk"}}}}},
                                   {"description",
                                    "One list of chunks per layer, in the order of `layers`; a shorter list leaves "
                                    "the last layers empty. Only chunks with a non-empty cell are written."}}}}}};
    defs["chunk"] = Json{
        {"type", "object"},
        {"required", Json::array({"at", "cells"})},
        {"additionalProperties", false},
        {"description", "The 32 x 32 x 32 cells at chunk coordinates `at` (a chunk on the model's edge is smaller)."},
        {"properties",
         Json{{"at",
               Json{{"type", "array"},
                    {"minItems", 3},
                    {"maxItems", 3},
                    {"items", Json{{"type", "integer"}, {"minimum", 0}, {"maximum", kVoxelMaxSide / kVoxelChunk - 1}}},
                    {"description", "Chunk coordinates [cx, cy, cz]: the first cell is [cx * 32, cy * 32, cz * 32]."}}},
              {"cells",
               Json{{"type", "string"},
                    {"maxLength", kMaxChunkText},
                    {"description", "Base64 (standard, padded) of byte pairs (n, v): the next n + 1 cells (in the "
                                    "order x, then z, then y, inside the chunk) hold palette index v. The pairs "
                                    "cover exactly the chunk's cells."}}}}}};
    s["$defs"] = std::move(defs);
    return s;
}

}  // namespace fa
