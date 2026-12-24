// OpenEXR (.exr) reader (fa/core/image_exr.h). The layout is the public description of the file format: a header of
// named attributes per part, one chunk offset table per part and the chunks (blocks of scanlines, or tiles).
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <new>
#include <optional>
#include <set>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/image_exr.h"
#include "fa/core/strings.h"
#include "image_exr_internal.h"

namespace fa {

bool is_exr(const std::uint8_t* data, std::size_t size) {
    return data != nullptr && size >= 4 && exr::load_u32(data) == exr::kMagic;
}

std::string_view exr_compression_name(ExrCompression compression) {
    switch (compression) {
        case ExrCompression::None: return "none";
        case ExrCompression::Rle: return "RLE";
        case ExrCompression::Zips: return "ZIPS";
        case ExrCompression::Zip: return "ZIP";
        case ExrCompression::Piz: return "PIZ";
        case ExrCompression::Pxr24: return "PXR24";
        case ExrCompression::B44: return "B44";
        case ExrCompression::B44a: return "B44A";
        case ExrCompression::Dwaa: return "DWAA";
        case ExrCompression::Dwab: return "DWAB";
        case ExrCompression::Other: break;
    }
    return "unknown";
}

namespace {

constexpr std::size_t kMaxParts = 128;
constexpr std::size_t kMaxChannels = 1024;
constexpr std::size_t kMaxAttributes = 4096;
constexpr std::size_t kMaxName = 255;
constexpr std::int64_t kMaxCoordinate = std::int64_t(1) << 30;
constexpr std::int64_t kMaxDataSide = 32768;
constexpr std::int64_t kMaxDataPixels = std::int64_t(1) << 28;
constexpr std::int64_t kMaxTileSide = 32768;
constexpr std::uint64_t kMaxChunkBytes = std::uint64_t(256) << 20;

const char* const kSaveAgainHint =
    "Save the picture again as an OpenEXR with ZIP, ZIPS, PIZ, PXR24, RLE or no compression, or as a Radiance .hdr.";

Error exr_error(const std::string& what, const std::string& hint = kSaveAgainHint) {
    return make_error("Cannot decode EXR image: " + what, hint);
}
Error damaged(const std::string& what) {
    return exr_error(what, "The file is damaged or cut short: save or export it again.");
}

// Text of the file shown in an error: printable ASCII, short.
std::string shown(std::string_view text) {
    std::string s;
    for (char ch : text.substr(0, 48)) s += (ch >= 32 && ch < 127) ? ch : '?';
    if (text.size() > 48) s += "...";
    return s;
}

std::string quoted_list(const std::vector<std::string>& names) {
    std::string s;
    for (std::size_t i = 0; i < names.size() && i < 16; ++i)
        s += (i ? ", '" : "'") + (names[i].empty() ? std::string("(no layer)") : shown(names[i])) + "'";
    if (names.size() > 16) s += std::format(" and {} more", names.size() - 16);
    return s;
}

struct Channel {
    std::string name;
    int type = exr::kHalf;
    int xSampling = 1, ySampling = 1;
};

// The channels of one layer that have a meaning: their index in the part, -1 for none.
struct Layer {
    int r = -1, g = -1, b = -1, a = -1, x = -1, y = -1, z = -1, ry = -1, by = -1;
    int first = -1;  // the first channel of the layer, of any name
    int count = 0;
};

std::string_view layer_of(std::string_view name) {
    const std::size_t dot = name.rfind('.');
    return dot == std::string_view::npos ? std::string_view() : name.substr(0, dot);
}
std::string_view base_of(std::string_view name) {
    const std::size_t dot = name.rfind('.');
    return dot == std::string_view::npos ? name : name.substr(dot + 1);
}

struct Box {
    std::int64_t x0 = 0, y0 = 0, x1 = -1, y1 = -1;
    std::int64_t width() const { return x1 - x0 + 1; }
    std::int64_t height() const { return y1 - y0 + 1; }
};

struct Part {
    std::vector<Channel> channels;
    std::map<std::string, Layer, std::less<>> layers;  // the channels by layer name ("" = no layer)
    std::vector<std::string> layerOrder;               // the layer names, as their first channel comes
    int compression = -1;
    std::optional<Box> data, display;
    std::optional<std::array<float, 8>> chromaticities;
    float pixelAspect = 1.0f;
    bool hasTiles = false;
    std::uint32_t tileWidth = 0, tileHeight = 0;
    int levelMode = 0, rounding = 0;
    std::string name, type;
    std::optional<std::int64_t> chunkCount;
    bool tiled = false, deep = false;
};

struct File {
    std::vector<Part> parts;
    bool multipart = false;
    std::size_t tablesStart = 0;
};

ExrCompression compression_of(int value) {
    return value >= 0 && value <= 9 ? ExrCompression(value) : ExrCompression::Other;
}

int lines_per_chunk(ExrCompression compression) {
    switch (compression) {
        case ExrCompression::Zip:
        case ExrCompression::Pxr24: return 16;
        case ExrCompression::Piz: return 32;
        default: return 1;
    }
}

struct Cursor {
    const std::uint8_t* data;
    std::size_t size;
    std::size_t at = 0;

    // A text ending in 0, at most kMaxName bytes.
    bool text(std::string& out) {
        const std::size_t start = at;
        while (at < size && data[at] != 0 && at - start <= kMaxName) ++at;
        if (at >= size || data[at] != 0) return false;
        out.assign(reinterpret_cast<const char*>(data) + start, at - start);
        ++at;
        return true;
    }
};

std::int64_t load_i32(const std::uint8_t* p) { return std::int32_t(exr::load_u32(p)); }
float load_f32(const std::uint8_t* p) { return std::bit_cast<float>(exr::load_u32(p)); }

// One pass over the channels: a header may name a great many, so nothing here or later compares each with each.
void index_layers(Part& part) {
    part.layers.clear();
    part.layerOrder.clear();
    for (std::size_t i = 0; i < part.channels.size(); ++i) {
        const std::string_view name = part.channels[i].name, base = base_of(name);
        const auto [at, added] = part.layers.try_emplace(std::string(layer_of(name)));
        if (added) part.layerOrder.push_back(at->first);
        Layer& layer = at->second;
        const int index = int(i);
        const auto take = [index, base](int& slot, std::string_view wanted) {
            if (slot < 0 && base == wanted) slot = index;
        };
        take(layer.r, "R");
        take(layer.g, "G");
        take(layer.b, "B");
        take(layer.a, "A");
        take(layer.x, "X");
        take(layer.y, "Y");
        take(layer.z, "Z");
        take(layer.ry, "RY");
        take(layer.by, "BY");
        if (layer.first < 0) layer.first = index;
        ++layer.count;
    }
}

Result<void> parse_channels(const std::uint8_t* value, std::size_t size, Part& part) {
    Cursor c{value, size};
    part.channels.clear();
    for (;;) {
        Channel channel;
        if (!c.text(channel.name)) return damaged("its channel list is cut short");
        if (channel.name.empty()) {
            index_layers(part);
            return {};
        }
        if (c.size - c.at < 16) return damaged("its channel list is cut short");
        const std::int64_t type = load_i32(value + c.at), xs = load_i32(value + c.at + 8),
                           ys = load_i32(value + c.at + 12);
        c.at += 16;
        if (type < 0 || type > 2)
            return damaged(
                std::format("channel '{}' has pixel type {}, not uint, half or float", shown(channel.name), type));
        if (xs < 1 || ys < 1 || xs > kMaxDataSide || ys > kMaxDataSide)
            return damaged(
                std::format("channel '{}' has an impossible sampling ({} x {})", shown(channel.name), xs, ys));
        channel.type = int(type);
        channel.xSampling = int(xs);
        channel.ySampling = int(ys);
        if (part.channels.size() >= kMaxChannels)
            return exr_error(std::format("it has more than {} channels", kMaxChannels),
                             "Save only the channels you need (R, G, B and A).");
        part.channels.push_back(std::move(channel));
    }
}

// One part's header from `c`, up to and with its closing 0 byte.
Result<void> parse_header(Cursor& c, Part& part) {
    for (std::size_t attributes = 0;; ++attributes) {
        std::string name, type;
        if (!c.text(name)) return damaged("the header is cut short");
        if (name.empty()) return {};
        if (attributes >= kMaxAttributes) return damaged("the header has too many attributes");
        if (!c.text(type) || c.size - c.at < 4) return damaged("the header is cut short");
        const std::int64_t length = load_i32(c.data + c.at);
        c.at += 4;
        if (length < 0 || std::uint64_t(length) > c.size - c.at)
            return damaged(std::format("the header attribute '{}' is cut short", shown(name)));
        const std::uint8_t* v = c.data + c.at;
        const std::size_t n = std::size_t(length);
        c.at += n;
        const auto wrong_size = [&] {
            return damaged(std::format("the header attribute '{}' has {} bytes", shown(name), n));
        };
        const auto box = [&](std::optional<Box>& out) -> bool {
            if (n != 16) return false;
            out = Box{load_i32(v), load_i32(v + 4), load_i32(v + 8), load_i32(v + 12)};
            return true;
        };
        if (name == "channels") {
            if (auto r = parse_channels(v, n, part); !r) return r;
        } else if (name == "compression") {
            if (n != 1) return wrong_size();
            part.compression = v[0];
        } else if (name == "dataWindow") {
            if (!box(part.data)) return wrong_size();
        } else if (name == "displayWindow") {
            if (!box(part.display)) return wrong_size();
        } else if (name == "pixelAspectRatio") {
            if (n != 4) return wrong_size();
            part.pixelAspect = load_f32(v);
        } else if (name == "chromaticities") {
            if (n != 32) return wrong_size();
            std::array<float, 8> xy{};
            for (std::size_t i = 0; i < 8; ++i) xy[i] = load_f32(v + 4 * i);
            part.chromaticities = xy;
        } else if (name == "tiles") {
            if (n != 9) return wrong_size();
            part.hasTiles = true;
            part.tileWidth = exr::load_u32(v);
            part.tileHeight = exr::load_u32(v + 4);
            part.levelMode = v[8] & 15;
            part.rounding = v[8] >> 4;
        } else if (name == "name") {
            part.name.assign(reinterpret_cast<const char*>(v), std::min(n, kMaxName));
        } else if (name == "type") {
            part.type.assign(reinterpret_cast<const char*>(v), std::min(n, kMaxName));
        } else if (name == "chunkCount") {
            if (n != 4) return wrong_size();
            part.chunkCount = load_i32(v);
        }
    }
}

Result<void> check_window(const Box& box, const char* what) {
    if (std::abs(box.x0) > kMaxCoordinate || std::abs(box.y0) > kMaxCoordinate || std::abs(box.x1) > kMaxCoordinate ||
        std::abs(box.y1) > kMaxCoordinate || box.width() < 1 || box.height() < 1)
        return damaged(
            std::format("its {} ({}, {}) to ({}, {}) is not a rectangle", what, box.x0, box.y0, box.x1, box.y1));
    return {};
}

Result<void> check_part(const Part& part) {
    if (part.channels.empty()) return damaged("a part has no channels");
    if (part.compression < 0) return damaged("the header does not say the compression");
    if (!part.data || !part.display) return damaged("the header lacks the dataWindow or the displayWindow");
    if (auto r = check_window(*part.data, "dataWindow"); !r) return r;
    if (auto r = check_window(*part.display, "displayWindow"); !r) return r;
    if (part.data->width() > kMaxDataSide || part.data->height() > kMaxDataSide ||
        part.data->width() * part.data->height() > kMaxDataPixels)
        return exr_error(std::format("its data window is {} x {} pixels, more than the engine reads",
                                     part.data->width(), part.data->height()),
                         "Crop or resize the picture before saving it.");
    if (part.tiled) {
        if (!part.hasTiles) return damaged("a tiled part has no tile size");
        if (part.tileWidth < 1 || part.tileHeight < 1 || part.tileWidth > kMaxTileSide ||
            part.tileHeight > kMaxTileSide || part.levelMode > 2)
            return damaged(std::format("its tile description ({} x {}, level mode {}) is impossible", part.tileWidth,
                                       part.tileHeight, part.levelMode));
    }
    return {};
}

Result<File> parse_file(const std::uint8_t* data, std::size_t size) {
    if (!is_exr(data, size)) return exr_error("it does not start with the OpenEXR magic number (76 2F 31 01)");
    if (size < 8) return damaged("the file ends after the magic number");
    const std::uint32_t version = exr::load_u32(data + 4);
    constexpr std::uint32_t known =
        0xFFu | exr::kFlagTiled | exr::kFlagLongNames | exr::kFlagDeep | exr::kFlagMultipart;
    if ((version & 0xFFu) < 1 || (version & 0xFFu) > 2 || (version & ~known) != 0)
        return exr_error(
            std::format("it uses a version of the format the engine does not know (field 0x{:x})", version));
    File file;
    file.multipart = (version & exr::kFlagMultipart) != 0;
    Cursor c{data, size, 8};
    for (;;) {
        if (file.multipart) {
            if (c.at >= size) return damaged("the header is cut short");
            if (data[c.at] == 0 && !file.parts.empty()) {
                ++c.at;
                break;
            }
        }
        if (file.parts.size() >= kMaxParts) return exr_error(std::format("it has more than {} parts", kMaxParts));
        Part part;
        if (auto r = parse_header(c, part); !r) return r.error();
        if (file.multipart) {
            if (part.type == "tiledimage" || part.type == "deeptile")
                part.tiled = true;
            else if (part.type.empty())
                part.tiled = part.hasTiles;
            part.deep = part.type.starts_with("deep");
        } else {
            part.deep = (version & exr::kFlagDeep) != 0;
            part.tiled = part.deep ? part.type == "deeptile" : (version & exr::kFlagTiled) != 0;
        }
        file.parts.push_back(std::move(part));
        if (!file.multipart) break;
    }
    file.tablesStart = c.at;
    for (const Part& part : file.parts) {
        if (part.deep) continue;  // skipped, never decoded
        if (auto r = check_part(part); !r) return r.error();
    }
    return file;
}

// ---- Which channels ----------------------------------------------------------------------------------------------

struct Selection {
    std::size_t part = 0;
    std::string layer;
    int r = -1, g = -1, b = -1, a = -1, grey = -1;  // channel indices
    bool colour = false;                            // real R, G, B: chromaticities apply
};

bool is_vector(const Layer& l) { return l.x >= 0 && l.y >= 0 && l.z >= 0; }

// A layer is a picture when it has R, G or B, or a Y that is not the middle of an X, Y, Z vector.
bool has_colour(const Part& part, std::string_view layer) {
    const auto at = part.layers.find(layer);
    if (at == part.layers.end()) return false;
    const Layer& l = at->second;
    return l.r >= 0 || l.g >= 0 || l.b >= 0 || (l.y >= 0 && !is_vector(l));
}

std::vector<std::string> colour_layers(const Part& part) {
    std::vector<std::string> out;
    for (const std::string& layer : part.layerOrder)
        if (has_colour(part, layer)) out.push_back(layer);
    const auto root = std::find(out.begin(), out.end(), std::string());
    if (root != out.end()) std::rotate(out.begin(), root, root + 1);
    return out;
}

Result<Selection> from_layer(const Part& part, std::size_t index, const std::string& layer) {
    Selection s;
    s.part = index;
    s.layer = layer;
    const auto at = part.layers.find(layer);
    if (at == part.layers.end()) return s;
    const Layer& l = at->second;
    if (l.ry >= 0 || l.by >= 0)
        return exr_error("it stores luminance and chroma (Y, RY, BY), which the engine does not read",
                         "Save it again with R, G and B channels.");
    if (l.count == 1) {  // one channel, whatever its name (a depth.Z, a mask): grey
        s.grey = l.first;
        return s;
    }
    s.a = l.a;
    if (l.r >= 0 || l.g >= 0 || l.b >= 0) {
        s.r = l.r;
        s.g = l.g;
        s.b = l.b;
        s.colour = true;
    } else if (is_vector(l)) {  // a vector asked for by name: X, Y, Z as red, green, blue
        s.r = l.x;
        s.g = l.y;
        s.b = l.z;
    } else {
        s.grey = l.y;
    }
    return s;
}

Selection one_channel(std::size_t part, std::size_t channel, const std::string& name) {
    Selection s;
    s.part = part;
    s.layer = name;
    s.grey = int(channel);
    return s;
}

// Every name `layer` can take, for the errors.
std::vector<std::string> layer_names(const File& file) {
    std::vector<std::string> out;
    std::set<std::string_view> seen;  // views into `file`, which outlives it
    const auto add = [&out, &seen](const std::string& name) {
        if (!name.empty() && seen.insert(name).second) out.push_back(name);
    };
    for (const Part& part : file.parts) {
        if (part.deep) continue;
        add(part.name);
        for (const std::string& layer : part.layerOrder)
            if (has_colour(part, layer)) add(layer);
        for (const Channel& channel : part.channels) add(channel.name);
    }
    return out;
}

Result<Selection> select(const File& file, const std::string& wanted) {
    std::vector<std::size_t> flat;
    for (std::size_t i = 0; i < file.parts.size(); ++i)
        if (!file.parts[i].deep) flat.push_back(i);
    if (flat.empty())
        return exr_error("it holds deep data (several samples per pixel), which the engine does not read",
                         "Flatten the picture and save it as a scanline or tiled OpenEXR.");
    if (!wanted.empty()) {
        for (std::size_t i : flat)
            if (file.parts[i].name == wanted) {
                const std::vector<std::string> layers = colour_layers(file.parts[i]);
                if (!layers.empty()) return from_layer(file.parts[i], i, layers.front());
            }
        for (std::size_t i : flat) {
            const Part& part = file.parts[i];
            if (part.layers.contains(wanted)) {
                auto s = from_layer(part, i, wanted);
                if (!s) return s;
                if (s->r >= 0 || s->g >= 0 || s->b >= 0 || s->grey >= 0) return s;
            }
        }
        for (std::size_t i : flat)
            for (std::size_t c = 0; c < file.parts[i].channels.size(); ++c)
                if (file.parts[i].channels[c].name == wanted) return one_channel(i, c, wanted);
        const std::vector<std::string> names = layer_names(file);
        return exr_error(std::format("it has no layer or channel '{}'", shown(wanted)),
                         did_you_mean(wanted, names, 16));
    }
    // The default: the channels without a layer name of the first flat part that has them, else the only layer.
    for (std::size_t i : flat)
        if (has_colour(file.parts[i], "")) return from_layer(file.parts[i], i, "");
    for (std::size_t i : flat) {
        const std::vector<std::string> layers = colour_layers(file.parts[i]);
        if (layers.size() == 1) return from_layer(file.parts[i], i, layers.front());
        if (layers.size() > 1)
            return exr_error("it has no R, G, B or Y channels of its own, only the layers " + quoted_list(layers),
                             "Say which layer to read (the `layer` option of asset.import), or save one layer alone.");
    }
    const Part& first = file.parts[flat.front()];
    if (first.channels.size() == 1) return one_channel(flat.front(), 0, first.channels.front().name);
    return exr_error("it has no R, G or B channels and no Y outside an X, Y, Z vector, only " +
                         quoted_list(layer_names(file)),
                     "Say which channel to read (the `layer` option of asset.import), or save it with R, G and B.");
}

// ---- Colour --------------------------------------------------------------------------------------------------------

using Matrix = std::array<double, 9>;  // row major

Matrix multiply(const Matrix& a, const Matrix& b) {
    Matrix out{};
    for (std::size_t r = 0; r < 3; ++r)
        for (std::size_t c = 0; c < 3; ++c)
            out[r * 3 + c] = a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c];
    return out;
}

std::optional<Matrix> inverse(const Matrix& m) {
    const double c0 = m[4] * m[8] - m[5] * m[7], c1 = m[5] * m[6] - m[3] * m[8], c2 = m[3] * m[7] - m[4] * m[6];
    const double det = m[0] * c0 + m[1] * c1 + m[2] * c2;
    if (!(std::abs(det) > 1e-9)) return std::nullopt;
    const double k = 1.0 / det;
    return Matrix{c0 * k, (m[2] * m[7] - m[1] * m[8]) * k, (m[1] * m[5] - m[2] * m[4]) * k,
                  c1 * k, (m[0] * m[8] - m[2] * m[6]) * k, (m[2] * m[3] - m[0] * m[5]) * k,
                  c2 * k, (m[1] * m[6] - m[0] * m[7]) * k, (m[0] * m[4] - m[1] * m[3]) * k};
}

constexpr std::array<float, 8> kRec709 = {0.64f, 0.33f, 0.30f, 0.60f, 0.15f, 0.06f, 0.3127f, 0.3290f};

using Vector = std::array<double, 3>;

Vector matrix_times(const Matrix& m, const Vector& v) {
    return {m[0] * v[0] + m[1] * v[1] + m[2] * v[2], m[3] * v[0] + m[4] * v[1] + m[5] * v[2],
            m[6] * v[0] + m[7] * v[1] + m[8] * v[2]};
}

// The XYZ (with Y = 1) of a chromaticity; nullopt for one that is no colour.
std::optional<Vector> xyz_of(float x, float y) {
    if (!(x >= -1.0f && x <= 2.0f && y > 1e-4f && y <= 2.0f)) return std::nullopt;
    return Vector{double(x) / double(y), 1.0, (1.0 - double(x) - double(y)) / double(y)};
}

std::optional<Matrix> rgb_to_xyz(const std::array<float, 8>& xy, const Vector& white) {
    const auto r = xyz_of(xy[0], xy[1]), g = xyz_of(xy[2], xy[3]), b = xyz_of(xy[4], xy[5]);
    if (!r || !g || !b) return std::nullopt;
    const Matrix primaries{(*r)[0], (*g)[0], (*b)[0], 1, 1, 1, (*r)[2], (*g)[2], (*b)[2]};
    const auto back = inverse(primaries);
    if (!back) return std::nullopt;
    const Vector s = matrix_times(*back, white);
    return multiply(primaries, Matrix{s[0], 0, 0, 0, s[1], 0, 0, 0, s[2]});
}

// Linear RGB of `xy` to linear Rec.709, the white points adapted (Bradford).
std::optional<Matrix> to_rec709(const std::array<float, 8>& xy) {
    const auto white = xyz_of(xy[6], xy[7]), white709 = xyz_of(kRec709[6], kRec709[7]);
    if (!white || !white709) return std::nullopt;
    const auto source = rgb_to_xyz(xy, *white), target = rgb_to_xyz(kRec709, *white709);
    if (!source || !target) return std::nullopt;
    const Matrix cone{0.8951, 0.2664, -0.1614, -0.7502, 1.7135, 0.0367, 0.0389, -0.0685, 1.0296};
    const Vector from = matrix_times(cone, *white), to = matrix_times(cone, *white709);
    if (!(from[0] > 1e-9 && from[1] > 1e-9 && from[2] > 1e-9)) return std::nullopt;
    const Matrix scale{to[0] / from[0], 0, 0, 0, to[1] / from[1], 0, 0, 0, to[2] / from[2]};
    const auto coneBack = inverse(cone), targetBack = inverse(*target);
    if (!coneBack || !targetBack) return std::nullopt;
    return multiply(*targetBack, multiply(multiply(*coneBack, multiply(scale, cone)), *source));
}

bool is_rec709(const std::array<float, 8>& xy) {
    for (std::size_t i = 0; i < 8; ++i)
        if (!(std::abs(xy[i] - kRec709[i]) < 5e-4f)) return false;
    return true;
}

// ---- The header's answer ---------------------------------------------------------------------------------------

struct Plan {
    File file;
    Selection selection;
    ExrInfo info;
    std::optional<Matrix> colour;
};

Result<Plan> plan_read(const std::uint8_t* data, std::size_t size, const ExrReadOptions& options) {
    if (options.channels != 0 && options.channels != 3 && options.channels != 4)
        return make_error(std::format("Cannot read an EXR with {} channels", options.channels), "Ask for 0, 3 or 4.");
    auto file = parse_file(data, size);
    if (!file) return file.error();
    auto selection = select(*file, options.layer);
    if (!selection) return selection.error();
    Plan plan{std::move(*file), std::move(*selection), {}, {}};
    const Part& part = plan.file.parts[plan.selection.part];
    const ExrCompression compression = compression_of(part.compression);
    if (compression == ExrCompression::B44 || compression == ExrCompression::B44a ||
        compression == ExrCompression::Dwaa || compression == ExrCompression::Dwab)
        return exr_error(std::format("it is compressed with {} (lossy), which the engine does not read",
                                     exr_compression_name(compression)));
    if (compression == ExrCompression::Other)
        return exr_error(
            std::format("it uses compression number {}, which the engine does not read", part.compression));

    ExrInfo& info = plan.info;
    const Selection& s = plan.selection;
    const Box &display = *part.display, &window = *part.data;
    info.compression = compression;
    info.tiled = part.tiled;
    info.layer = s.layer;
    info.channels = options.channels != 0 ? options.channels : (s.a >= 0 ? 4 : 3);
    for (const int index : {s.r, s.g, s.b, s.grey, s.a}) {
        if (index < 0) continue;
        const Channel& channel = part.channels[std::size_t(index)];
        if (info.pixelType.empty())
            info.pixelType = channel.type == exr::kHalf ? "half" : channel.type == exr::kFloat ? "float" : "uint";
        if (channel.xSampling != 1 || channel.ySampling != 1)
            return exr_error(std::format("channel '{}' is subsampled", shown(channel.name)),
                             "Save it again with every channel at full size (R, G, B).");
    }
    if (info.pixelType.empty()) return exr_error("the layer has no channel to read");
    const std::uint64_t cap = std::min(options.maxBytes, kMaxImageFloatBytes);
    if (display.width() > kMaxImageFloatSide || display.height() > kMaxImageFloatSide ||
        image_float_bytes(display.width(), display.height(), info.channels) > cap)
        return exr_error(std::format("it is {} x {} pixels, more than the {} MB this read may take (and {} a side)",
                                     display.width(), display.height(), cap >> 20, kMaxImageFloatSide),
                         "Resize the picture to a smaller size before saving it.");
    info.width = int(display.width());
    info.height = int(display.height());

    std::set<std::string> listed;
    for (const Part& other : plan.file.parts) {
        if (&other != &part && !other.name.empty()) info.otherParts.push_back(other.name);
        if (other.deep) continue;
        for (const std::string& layer : colour_layers(other))
            if (listed.insert(layer).second) info.layers.push_back(layer);
    }
    if (window.x0 != display.x0 || window.y0 != display.y0 || window.x1 != display.x1 || window.y1 != display.y1)
        info.notes.push_back(std::format(
            "The data window ({}, {}) to ({}, {}) is not the display window: the picture is the {} x {} display window "
            "(pixels outside it are cut off, pixels without data are 0).",
            window.x0, window.y0, window.x1, window.y1, info.width, info.height));
    if (part.chromaticities && s.colour && !is_rec709(*part.chromaticities)) {
        plan.colour = to_rec709(*part.chromaticities);
        info.notes.push_back(plan.colour
                                 ? "The file's primaries are not Rec.709: its colours were converted to Rec.709."
                                 : "The file's chromaticities are impossible: its colours were read as they are.");
    }
    if (!(std::abs(part.pixelAspect - 1.0f) < 1e-3f))
        info.notes.push_back("The pixel aspect ratio of the file is not 1: its pixels are taken as square.");
    return plan;
}

// ---- Chunks ----------------------------------------------------------------------------------------------------

// The chunks of the full-size level of a part: a grid of tiles, or one column of scanline blocks.
struct Grid {
    std::int64_t across = 1, down = 1, width = 0, height = 0;
    std::int64_t count() const { return across * down; }
};

Grid grid_of(const Part& part) {
    Grid g;
    if (part.tiled) {
        g.width = part.tileWidth;
        g.height = part.tileHeight;
        g.across = (part.data->width() + g.width - 1) / g.width;
    } else {
        g.width = part.data->width();
        g.height = lines_per_chunk(compression_of(part.compression));
    }
    g.down = (part.data->height() + g.height - 1) / g.height;
    return g;
}

// The entries of a single-part file's offset table: every level of a tiled one.
std::int64_t table_entries(const Part& part) {
    if (!part.tiled || part.levelMode == 0) return grid_of(part).count();
    const std::int64_t width = part.data->width(), height = part.data->height();
    const auto levels = [&part](std::int64_t side) {
        std::int64_t n = 1;
        while ((std::int64_t(1) << n) <= side) ++n;  // floor(log2(side)) + 1
        if (part.rounding == 1 && (std::int64_t(1) << (n - 1)) != side) ++n;
        return n;
    };
    const auto size_at = [&part](std::int64_t side, std::int64_t level) {
        const std::int64_t step = std::int64_t(1) << level;
        return std::max<std::int64_t>(1, part.rounding == 1 ? (side + step - 1) / step : side / step);
    };
    const auto tiles = [](std::int64_t side, std::int64_t tile) { return (side + tile - 1) / tile; };
    std::int64_t total = 0;
    if (part.levelMode == 1) {
        for (std::int64_t l = 0; l < levels(std::max(width, height)); ++l)
            total += tiles(size_at(width, l), part.tileWidth) * tiles(size_at(height, l), part.tileHeight);
    } else {
        std::int64_t across = 0, down = 0;
        for (std::int64_t l = 0; l < levels(width); ++l) across += tiles(size_at(width, l), part.tileWidth);
        for (std::int64_t l = 0; l < levels(height); ++l) down += tiles(size_at(height, l), part.tileHeight);
        total = across * down;
    }
    return total;
}

struct Chunk {
    std::size_t part = 0;
    std::int64_t index =
        -1;  // in the grid of the full-size level, -1 for a chunk of another level or an unreadable key
    std::size_t data = 0, size = 0;
    std::size_t end = 0;
};

// The chunk at `offset`, when its header is whole and its data is inside the file.
std::optional<Chunk> chunk_at(const File& file, const std::uint8_t* data, std::size_t size, std::uint64_t offset,
                              std::size_t onlyPart) {
    if (offset >= size) return std::nullopt;
    std::size_t at = std::size_t(offset);
    Chunk chunk;
    chunk.part = onlyPart;
    if (file.multipart) {
        if (size - at < 4) return std::nullopt;
        const std::int64_t number = load_i32(data + at);
        at += 4;
        if (number < 0 || std::uint64_t(number) >= file.parts.size()) return std::nullopt;
        chunk.part = std::size_t(number);
    }
    const Part& part = file.parts[chunk.part];
    const std::size_t keys = part.tiled ? 16u : 4u, sizes = part.deep ? 24u : 4u;
    if (size - at < keys + sizes) return std::nullopt;
    std::uint64_t length = 0;
    if (part.deep) {
        for (std::size_t i = 0; i < 2; ++i) {  // packed offset table, packed samples
            std::uint64_t n = 0;
            for (std::size_t b = 0; b < 8; ++b) n |= std::uint64_t(data[at + keys + i * 8 + b]) << (8 * b);
            if (n > size) return std::nullopt;
            length += n;
        }
    } else {
        const std::int64_t n = load_i32(data + at + keys);
        if (n < 0) return std::nullopt;
        length = std::uint64_t(n);
    }
    chunk.data = at + keys + sizes;
    if (length > size - chunk.data) return std::nullopt;
    chunk.size = std::size_t(length);
    chunk.end = chunk.data + chunk.size;
    if (!part.deep) {
        const Grid g = grid_of(part);
        if (part.tiled) {
            const std::int64_t tx = load_i32(data + at), ty = load_i32(data + at + 4), lx = load_i32(data + at + 8),
                               ly = load_i32(data + at + 12);
            if (lx == 0 && ly == 0 && tx >= 0 && ty >= 0 && tx < g.across && ty < g.down)
                chunk.index = ty * g.across + tx;
        } else {
            const std::int64_t line = load_i32(data + at) - part.data->y0;
            if (line >= 0 && line % g.height == 0 && line / g.height < g.down) chunk.index = line / g.height;
        }
    }
    return chunk;
}

// Where the chunks of the selected part are: from its offset table, or, when that is wrong (a file that was never
// finished has zeros there), by walking the chunks from the first one.
Result<std::vector<Chunk>> find_chunks(const File& file, const std::uint8_t* data, std::size_t size,
                                       std::size_t selected) {
    const Part& part = file.parts[selected];
    const std::int64_t wanted = grid_of(part).count();
    std::uint64_t before = 0, all = 0;
    for (std::size_t i = 0; i < file.parts.size(); ++i) {
        std::int64_t entries = 0;
        if (file.multipart) {
            const auto& count = file.parts[i].chunkCount;
            if (!count || *count < 0) return damaged("a part of a multi-part file does not say its chunk count");
            entries = *count;
        } else {
            entries = table_entries(file.parts[i]);
        }
        if (i < selected) before += std::uint64_t(entries);
        if (i == selected && entries < wanted) return damaged("its chunk count is smaller than its picture needs");
        all += std::uint64_t(entries);
    }
    // Every chunk takes at least 8 bytes of header, so a file cannot hold the picture it claims with fewer.
    if (std::uint64_t(wanted) > size / 8 || (before + std::uint64_t(wanted)) * 8 > size - file.tablesStart)
        return damaged("it is too small for its chunks");
    std::vector<Chunk> chunks(static_cast<std::size_t>(wanted));
    std::int64_t found = 0;
    for (std::int64_t i = 0; i < wanted; ++i) {
        const std::uint8_t* entry = data + file.tablesStart + std::size_t(before + std::uint64_t(i)) * 8;
        std::uint64_t offset = 0;
        for (std::size_t b = 0; b < 8; ++b) offset |= std::uint64_t(entry[b]) << (8 * b);
        const auto chunk = chunk_at(file, data, size, offset, selected);
        if (chunk && chunk->part == selected && chunk->index == i) {
            chunks[std::size_t(i)] = *chunk;
            ++found;
        }
    }
    if (found == wanted) return chunks;
    if (all <= (size - file.tablesStart) / 8) {
        std::uint64_t at = file.tablesStart + all * 8;
        while (found < wanted) {
            const auto chunk = chunk_at(file, data, size, at, selected);
            if (!chunk) break;
            if (chunk->part == selected && chunk->index >= 0 && chunks[std::size_t(chunk->index)].index < 0) {
                chunks[std::size_t(chunk->index)] = *chunk;
                ++found;
            }
            at = chunk->end;
        }
    }
    if (found != wanted) return damaged(std::format("only {} of its {} chunks are in the file", found, wanted));
    return chunks;
}

std::int64_t floor_div(std::int64_t a, std::int64_t b) { return a >= 0 ? a / b : -((-a + b - 1) / b); }
// How many x (or y) in first..last are a multiple of `sampling`.
std::int64_t samples(std::int64_t first, std::int64_t last, std::int64_t sampling) {
    return floor_div(last, sampling) - floor_div(first - 1, sampling);
}

Result<ImageF> decode(const Plan& plan, const std::uint8_t* data, std::size_t size) {
    const File& file = plan.file;
    const Selection& s = plan.selection;
    const Part& part = file.parts[s.part];
    const Box &window = *part.data, &display = *part.display;
    const Grid g = grid_of(part);

    // The biggest chunk first: nothing is allocated for a file whose chunks would not fit.
    std::uint64_t largest = 0;
    for (const Channel& channel : part.channels) {
        const std::uint64_t width = std::uint64_t(std::min<std::int64_t>(g.width, window.width()));
        const std::uint64_t height = std::uint64_t(std::min<std::int64_t>(g.height, window.height()));
        largest += width * height * std::uint64_t(exr::bytes_of(channel.type));
    }
    if (largest > kMaxChunkBytes)
        return exr_error(std::format("one of its chunks unpacks to {} MB", largest >> 20),
                         "Save only the channels you need, or smaller tiles.");

    auto chunks = find_chunks(file, data, size, s.part);
    if (!chunks) return chunks.error();
    auto image = ImageF::create(plan.info.width, plan.info.height, plan.info.channels);
    if (!image) return image.error();
    ImageF& out = *image;

    // Which output components each channel of the file feeds, as a bit mask.
    std::vector<std::uint8_t> feeds(part.channels.size(), 0);
    const auto feed = [&feeds](int channel, int bits) {
        if (channel >= 0) feeds[std::size_t(channel)] = std::uint8_t(feeds[std::size_t(channel)] | bits);
    };
    feed(s.r, 1);
    feed(s.g, 2);
    feed(s.b, 4);
    feed(s.grey, 7);
    if (out.channels == 4) {
        feed(s.a, 8);
        if (s.a < 0)
            for (std::size_t i = 3; i < out.data.size(); i += 4) out.data[i] = 1.0f;
    }

    std::vector<exr::ChunkChannel> layout(part.channels.size());
    std::vector<std::uint8_t> bytes;
    for (std::size_t index = 0; index < chunks->size(); ++index) {
        const Chunk& chunk = (*chunks)[index];
        const std::int64_t x0 = window.x0 + std::int64_t(index % std::size_t(g.across)) * g.width;
        const std::int64_t y0 = window.y0 + std::int64_t(index / std::size_t(g.across)) * g.height;
        const std::int64_t width = std::min(g.width, window.x1 - x0 + 1);
        const std::int64_t lines = std::min(g.height, window.y1 - y0 + 1);
        if (x0 > display.x1 || x0 + width - 1 < display.x0 || y0 > display.y1 || y0 + lines - 1 < display.y0) continue;
        std::uint64_t raw = 0;
        for (std::size_t i = 0; i < part.channels.size(); ++i) {
            const Channel& channel = part.channels[i];
            layout[i] = {channel.type, int(samples(x0, x0 + width - 1, channel.xSampling)),
                         int(samples(y0, y0 + lines - 1, channel.ySampling)), channel.ySampling};
            raw +=
                std::uint64_t(layout[i].nx) * std::uint64_t(layout[i].ny) * std::uint64_t(exr::bytes_of(channel.type));
        }
        bytes.resize(std::size_t(raw));
        const std::uint8_t* pixels = data + chunk.data;
        const exr::ChunkShape shape{layout, int(y0), int(lines)};
        std::string why;
        bool good = true;
        if (chunk.size != raw) {  // a chunk that would not shrink is stored as it is
            const ExrCompression compression = compression_of(part.compression);
            if (chunk.size > raw || compression == ExrCompression::None) {
                good = false;
                why = std::format("it has {} bytes where {} are expected", chunk.size, raw);
            } else if (compression == ExrCompression::Rle) {
                good = exr::rle_decode(pixels, chunk.size, bytes, why);
            } else if (compression == ExrCompression::Pxr24) {
                good = exr::pxr24_decode(pixels, chunk.size, shape, bytes, why);
            } else if (compression == ExrCompression::Piz) {
                good = exr::piz_decode(pixels, chunk.size, shape, bytes, why);
            } else {
                good = exr::zip_decode(pixels, chunk.size, bytes, why);
            }
            pixels = bytes.data();
        }
        if (!good) return damaged(std::format("chunk {} of {}: {}", index + 1, chunks->size(), why));

        std::size_t at = 0;
        for (std::int64_t line = 0; line < lines; ++line) {
            const std::int64_t y = y0 + line;
            for (std::size_t i = 0; i < part.channels.size(); ++i) {
                const exr::ChunkChannel& c = layout[i];
                if (y % c.ySampling != 0) continue;
                const std::size_t stride = std::size_t(exr::bytes_of(c.type));
                if (feeds[i] != 0 && y >= display.y0 && y <= display.y1) {
                    const std::int64_t from = std::max(x0, display.x0), to = std::min(x0 + width - 1, display.x1);
                    for (std::int64_t x = from; x <= to; ++x) {
                        const std::uint8_t* p = pixels + at + std::size_t(x - x0) * stride;
                        const float value = c.type == exr::kHalf    ? exr::half_to_float(exr::load_u16(p))
                                            : c.type == exr::kFloat ? load_f32(p)
                                                                    : float(exr::load_u32(p));
                        float* target = out.at(int(x - display.x0), int(y - display.y0));
                        for (int k = 0; k < out.channels; ++k)
                            if (feeds[i] & (1 << k)) target[k] = value;
                    }
                }
                at += std::size_t(c.nx) * stride;
            }
        }
    }

    // Primaries, straight alpha and numbers every consumer can take.
    const bool straight = out.channels == 4 && s.a >= 0;
    for (std::size_t p = 0; p < out.data.size(); p += std::size_t(out.channels)) {
        float* v = &out.data[p];
        for (int k = 0; k < out.channels; ++k) v[k] = std::isnan(v[k]) ? 0.0f : std::clamp(v[k], -1e30f, 1e30f);
        if (plan.colour) {
            const Vector c = matrix_times(*plan.colour, Vector{v[0], v[1], v[2]});
            for (std::size_t k = 0; k < 3; ++k) v[k] = float(std::clamp(c[k], -1e30, 1e30));
        }
        if (straight && v[3] > 0.0f && v[3] != 1.0f)
            for (int k = 0; k < 3; ++k) v[k] = std::clamp(v[k] / v[3], -1e30f, 1e30f);
    }
    return image;
}

}  // namespace

Result<ExrInfo> exr_info(const std::uint8_t* data, std::size_t size, const ExrReadOptions& options) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("An .exr image", Feature::Mesh3D, "it from the project");
    auto plan = plan_read(data, size, options);
    if (!plan) return plan.error();
    return std::move(plan->info);
}

Result<ImageF> decode_exr(const std::uint8_t* data, std::size_t size, const ExrReadOptions& options, ExrInfo* info) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("An .exr image", Feature::Mesh3D, "it from the project");
    try {
        auto plan = plan_read(data, size, options);
        if (!plan) return plan.error();
        auto image = decode(*plan, data, size);
        if (image && info) *info = std::move(plan->info);
        return image;
    } catch (const std::bad_alloc&) {
        return make_error("Cannot decode EXR image: not enough memory", "Resize the picture to a smaller size.");
    }
}

Result<ImageF> load_exr(std::string_view path, const ExrReadOptions& options) {
    auto bytes = fs::read_bytes(path);
    if (!bytes) return bytes.error();
    auto image = decode_exr(bytes->data(), bytes->size(), options);
    if (!image) return make_error("'" + std::string(path) + "': " + image.error().message, image.error().hint);
    return image;
}

Result<ImageF> decode_float_picture(const std::uint8_t* data, std::size_t size, std::uint64_t maxBytes) {
    if (!is_exr(data, size)) return decode_hdr(data, size, maxBytes);
    ExrReadOptions options;
    options.channels = 3;
    options.maxBytes = maxBytes;
    auto image = decode_exr(data, size, options);
    // Light, as a .hdr holds it: never below black (other primaries converted to Rec.709 can leave small negatives).
    if (image)
        for (float& v : image->data) v = std::max(v, 0.0f);
    return image;
}

Result<HdrInfo> float_picture_info(const std::uint8_t* data, std::size_t size, std::uint64_t maxBytes) {
    if (!is_exr(data, size)) return hdr_info(data, size, maxBytes);
    ExrReadOptions options;
    options.channels = 3;
    options.maxBytes = maxBytes;
    auto info = exr_info(data, size, options);
    if (!info) return info.error();
    return HdrInfo{info->width, info->height, 1.0f};
}

Result<ImageF> load_float_picture(std::string_view path) {
    auto bytes = fs::read_bytes(path);
    if (!bytes) return bytes.error();
    auto image = decode_float_picture(bytes->data(), bytes->size());
    if (!image) return make_error("'" + std::string(path) + "': " + image.error().message, image.error().hint);
    return image;
}

bool is_float_picture_path(std::string_view path) {
    const std::string extension = fs::extension(path);
    return extension == ".hdr" || extension == ".exr";
}

}  // namespace fa
