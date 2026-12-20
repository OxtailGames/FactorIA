// MagicaVoxel .vox format (versions 150 and 200, with its scene graph extension) -> a voxel document (<name>.voxel.json,
// engine/scene/include/fa/scene/voxel_doc.h). Everything in the file is read from a byte vector, and every size and count is
// checked BEFORE the memory it asks for is allocated, because the file comes from anyone (fuzz target `vox`).
//
// WHAT IS READ. MAIN holds the chunks SIZE + XYZI (one model each, in order), RGBA (the palette), IMAP (the order MagicaVoxel
// shows the palette in), MATL (materials), LAYR (layers) and the scene graph nTRN (transform), nGRP (group) and nSHP (shape).
// Other chunks (cameras, notes, objects) are skipped.
//
// AXES. MagicaVoxel is Z up, right handed, and looks at a model from -Y. The engine grid is Y up, right handed, +Z towards the
// viewer. A voxel at MagicaVoxel (x, y, z) becomes the engine cell (x, z, maxY - y): the up axis moves from z to y and the depth
// axis is flipped, so the model keeps its handedness (it is turned, never mirrored) and its front still faces the viewer.
//
// PLACEMENT. A model of size (sx, sy, sz) is turned about its true centre: with the doubled coordinates v = 2p - (size - 1) of
// a voxel p (whole numbers, 0 at the centre) the turned voxel is w = M * v, M being the 3 x 3 matrix of the `_r` byte of its nTRN
// nodes (the 24 rotations and the 24 mirrors; the byte lists the matrix's ROWS and a vector is the column M * v). The turned model
// is a model like any other, whose size along each axis is the size of the axis it took, and like any other model its cell
// floor(size / 2) sits at `_t`: the cell is (w + size' - 1) / 2 - floor(size' / 2) + t. For an odd size that is M * (p - (size -
// 1) / 2) + t (a model turned in place stays put); for an even size it is the box of the voxel that turns about the grid line
// between its two middle cells. The nodes of the path from the root are multiplied together.
// The document is one grid at the bounds of all the placed models (their boxes, not only their filled cells); its `pivot` is
// MagicaVoxel's origin in cells. The placement is checked against the format text and the readers that are published, not
// against files saved by MagicaVoxel itself.
#include <algorithm>
#include <array>
#include <cerrno>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <format>
#include <limits>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/voxel_doc.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr int kMaxDepth = 64;                                       // nodes between the root and a shape
constexpr std::uint64_t kMaxPlacedVoxels = std::uint64_t(1) << 28;  // voxels written in all frames (work, not memory)

// The palette MagicaVoxel uses when a file has no RGBA chunk: entry i is the colour of colour index i + 1 (the order of the
// chunk), 0xRRGGBB, all opaque. Entry 255 is colour index 0, which is never drawn.
constexpr std::array<std::uint32_t, 256> kDefaultPalette = {
    0xffffff, 0xffffcc, 0xffff99, 0xffff66, 0xffff33, 0xffff00, 0xffccff, 0xffcccc, 0xffcc99, 0xffcc66, 0xffcc33,
    0xffcc00, 0xff99ff, 0xff99cc, 0xff9999, 0xff9966, 0xff9933, 0xff9900, 0xff66ff, 0xff66cc, 0xff6699, 0xff6666,
    0xff6633, 0xff6600, 0xff33ff, 0xff33cc, 0xff3399, 0xff3366, 0xff3333, 0xff3300, 0xff00ff, 0xff00cc, 0xff0099,
    0xff0066, 0xff0033, 0xff0000, 0xccffff, 0xccffcc, 0xccff99, 0xccff66, 0xccff33, 0xccff00, 0xccccff, 0xcccccc,
    0xcccc99, 0xcccc66, 0xcccc33, 0xcccc00, 0xcc99ff, 0xcc99cc, 0xcc9999, 0xcc9966, 0xcc9933, 0xcc9900, 0xcc66ff,
    0xcc66cc, 0xcc6699, 0xcc6666, 0xcc6633, 0xcc6600, 0xcc33ff, 0xcc33cc, 0xcc3399, 0xcc3366, 0xcc3333, 0xcc3300,
    0xcc00ff, 0xcc00cc, 0xcc0099, 0xcc0066, 0xcc0033, 0xcc0000, 0x99ffff, 0x99ffcc, 0x99ff99, 0x99ff66, 0x99ff33,
    0x99ff00, 0x99ccff, 0x99cccc, 0x99cc99, 0x99cc66, 0x99cc33, 0x99cc00, 0x9999ff, 0x9999cc, 0x999999, 0x999966,
    0x999933, 0x999900, 0x9966ff, 0x9966cc, 0x996699, 0x996666, 0x996633, 0x996600, 0x9933ff, 0x9933cc, 0x993399,
    0x993366, 0x993333, 0x993300, 0x9900ff, 0x9900cc, 0x990099, 0x990066, 0x990033, 0x990000, 0x66ffff, 0x66ffcc,
    0x66ff99, 0x66ff66, 0x66ff33, 0x66ff00, 0x66ccff, 0x66cccc, 0x66cc99, 0x66cc66, 0x66cc33, 0x66cc00, 0x6699ff,
    0x6699cc, 0x669999, 0x669966, 0x669933, 0x669900, 0x6666ff, 0x6666cc, 0x666699, 0x666666, 0x666633, 0x666600,
    0x6633ff, 0x6633cc, 0x663399, 0x663366, 0x663333, 0x663300, 0x6600ff, 0x6600cc, 0x660099, 0x660066, 0x660033,
    0x660000, 0x33ffff, 0x33ffcc, 0x33ff99, 0x33ff66, 0x33ff33, 0x33ff00, 0x33ccff, 0x33cccc, 0x33cc99, 0x33cc66,
    0x33cc33, 0x33cc00, 0x3399ff, 0x3399cc, 0x339999, 0x339966, 0x339933, 0x339900, 0x3366ff, 0x3366cc, 0x336699,
    0x336666, 0x336633, 0x336600, 0x3333ff, 0x3333cc, 0x333399, 0x333366, 0x333333, 0x333300, 0x3300ff, 0x3300cc,
    0x330099, 0x330066, 0x330033, 0x330000, 0x00ffff, 0x00ffcc, 0x00ff99, 0x00ff66, 0x00ff33, 0x00ff00, 0x00ccff,
    0x00cccc, 0x00cc99, 0x00cc66, 0x00cc33, 0x00cc00, 0x0099ff, 0x0099cc, 0x009999, 0x009966, 0x009933, 0x009900,
    0x0066ff, 0x0066cc, 0x006699, 0x006666, 0x006633, 0x006600, 0x0033ff, 0x0033cc, 0x003399, 0x003366, 0x003333,
    0x003300, 0x0000ff, 0x0000cc, 0x000099, 0x000066, 0x000033, 0xee0000, 0xdd0000, 0xbb0000, 0xaa0000, 0x880000,
    0x770000, 0x550000, 0x440000, 0x220000, 0x110000, 0x00ee00, 0x00dd00, 0x00bb00, 0x00aa00, 0x008800, 0x007700,
    0x005500, 0x004400, 0x002200, 0x001100, 0x0000ee, 0x0000dd, 0x0000bb, 0x0000aa, 0x000088, 0x000077, 0x000055,
    0x000044, 0x000022, 0x000011, 0xeeeeee, 0xdddddd, 0xbbbbbb, 0xaaaaaa, 0x888888, 0x777777, 0x555555, 0x444444,
    0x222222, 0x111111, 0x000000,
};

// The text with every byte that is not part of a valid UTF-8 sequence replaced by U+FFFD, so that what is compared for
// uniqueness is what the document will hold (the JSON writer would do the same, after the check).
std::string sanitize_utf8(const std::string& s) {
    if (is_valid_utf8(s)) return s;
    auto cont = [&](std::size_t i, unsigned lo, unsigned hi) {
        return i < s.size() && static_cast<unsigned char>(s[i]) >= lo && static_cast<unsigned char>(s[i]) <= hi;
    };
    std::string out;
    for (std::size_t i = 0; i < s.size();) {
        const unsigned c = static_cast<unsigned char>(s[i]);
        std::size_t n = 0;
        if (c < 0x80)
            n = 1;
        else if (c >= 0xC2 && c <= 0xDF)
            n = cont(i + 1, 0x80, 0xBF) ? 2 : 0;
        else if (c >= 0xE0 && c <= 0xEF) {
            const unsigned lo = c == 0xE0 ? 0xA0 : 0x80, hi = c == 0xED ? 0x9F : 0xBF;
            n = cont(i + 1, lo, hi) && cont(i + 2, 0x80, 0xBF) ? 3 : 0;
        } else if (c >= 0xF0 && c <= 0xF4) {
            const unsigned lo = c == 0xF0 ? 0x90 : 0x80, hi = c == 0xF4 ? 0x8F : 0xBF;
            n = cont(i + 1, lo, hi) && cont(i + 2, 0x80, 0xBF) && cont(i + 3, 0x80, 0xBF) ? 4 : 0;
        }
        if (n == 0) {
            out += "\xEF\xBF\xBD";
            ++i;
        } else {
            out.append(s, i, n);
            i += n;
        }
    }
    return out;
}

struct Mat {
    int m[3][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
};
using Vec = std::array<std::int64_t, 3>;

Mat operator*(const Mat& a, const Mat& b) {
    Mat r;
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j) r.m[i][j] = a.m[i][0] * b.m[0][j] + a.m[i][1] * b.m[1][j] + a.m[i][2] * b.m[2][j];
    return r;
}

Vec mat_apply(const Mat& a, const Vec& v) {
    Vec r{};
    for (int i = 0; i < 3; ++i) r[std::size_t(i)] = a.m[i][0] * v[0] + a.m[i][1] * v[1] + a.m[i][2] * v[2];
    return r;
}

// The `_r` byte: bits 0-1 the column of the one non-zero entry of row 0, bits 2-3 of row 1, row 2 takes the third column, bits
// 4-6 the signs of the three rows. False for a byte that is none of the 48 turns and mirrors.
bool decode_rotation(long byte, Mat& out) {
    if (byte < 0 || byte > 127) return false;
    const int i0 = int(byte & 3), i1 = int((byte >> 2) & 3);
    if (i0 > 2 || i1 > 2 || i0 == i1) return false;
    const int i2 = 3 - i0 - i1;
    Mat m;
    for (auto& row : m.m)
        for (int& v : row) v = 0;
    m.m[0][i0] = (byte & 16) ? -1 : 1;
    m.m[1][i1] = (byte & 32) ? -1 : 1;
    m.m[2][i2] = (byte & 64) ? -1 : 1;
    out = m;
    return true;
}

using Dict = std::vector<std::pair<std::string, std::string>>;

const std::string* dict_get(const Dict& d, const char* key) {
    for (const auto& [k, v] : d)
        if (k == key) return &v;
    return nullptr;
}

// Reads a keyframe number: digits only, 0 to 2^32 - 1 (the same on every platform, whatever the size of a `long`).
bool parse_frame_number(const std::string& s, std::uint32_t& out) {
    if (s.empty() || s[0] < '0' || s[0] > '9') return false;
    errno = 0;
    char* end = nullptr;
    const unsigned long long v = std::strtoull(s.c_str(), &end, 10);
    if (errno == ERANGE || *end != 0 || v > std::numeric_limits<std::uint32_t>::max()) return false;
    out = std::uint32_t(v);
    return true;
}

// Reads "x y z" (three integers inside the 32 bit range).
bool parse_vec3(const std::string& s, Vec& out) {
    const char* p = s.c_str();
    for (int i = 0; i < 3; ++i) {
        char* end = nullptr;
        const long long v = std::strtoll(p, &end, 10);
        if (end == p || v < std::numeric_limits<std::int32_t>::min() || v > std::numeric_limits<std::int32_t>::max())
            return false;
        out[std::size_t(i)] = v;
        p = end;
    }
    while (*p == ' ') ++p;
    return *p == 0;
}

// A little-endian reader over [pos, end) of the file; reading past `end` sets `bad` and returns zeros.
class Cur {
public:
    Cur(const std::vector<std::uint8_t>& b, std::size_t pos, std::size_t end) : b_(b), pos_(pos), end_(end) {}
    bool ok() const { return !bad_; }
    std::size_t left() const { return end_ - pos_; }
    std::size_t pos() const { return pos_; }
    std::uint32_t u32() {
        if (left() < 4) {
            bad_ = true;
            pos_ = end_;
            return 0;
        }
        const std::uint32_t v = std::uint32_t(b_[pos_]) | std::uint32_t(b_[pos_ + 1]) << 8 |
                                std::uint32_t(b_[pos_ + 2]) << 16 | std::uint32_t(b_[pos_ + 3]) << 24;
        pos_ += 4;
        return v;
    }
    std::string str(std::uint32_t n) {
        if (n > left()) {
            bad_ = true;
            pos_ = end_;
            return {};
        }
        std::string s(reinterpret_cast<const char*>(b_.data() + pos_), n);
        pos_ += n;
        return s;
    }
    void skip(std::uint64_t n) {
        if (n > left()) {
            bad_ = true;
            pos_ = end_;
        } else {
            pos_ += std::size_t(n);
        }
    }
    // A dictionary: u32 count, then (u32 length + key, u32 length + value) pairs.
    bool dict(Dict& out) {
        const std::uint32_t n = u32();
        if (bad_ || std::uint64_t(n) * 8 > left()) {
            bad_ = true;
            return false;
        }
        for (std::uint32_t i = 0; i < n && !bad_; ++i) {
            std::string k = str(u32());
            std::string v = str(u32());
            if (!bad_) out.emplace_back(std::move(k), std::move(v));
        }
        return !bad_;
    }

private:
    const std::vector<std::uint8_t>& b_;
    std::size_t pos_;
    std::size_t end_;
    bool bad_ = false;
};

struct Model {
    int sx = 0, sy = 0, sz = 0;
    std::size_t at = 0;       // where its XYZI voxels start in the file (4 bytes each: x, y, z, colour index)
    std::uint32_t count = 0;  // voxels
};

struct TrnFrame {
    std::uint32_t f = 0;
    Mat m;
    Vec t{};
};

struct Node {
    char type = 0;  // 'T' nTRN, 'G' nGRP, 'S' nSHP
    std::size_t at = 0;
    bool hidden = false;
    std::int32_t layer = -1;
    std::uint32_t child = 0;
    std::vector<TrnFrame> frames;                                 // nTRN
    std::optional<TrnFrame> base;                                 // nTRN `_frm_r` / `_frm_t`
    std::vector<std::uint32_t> kids;                              // nGRP
    std::vector<std::pair<std::uint32_t, std::uint32_t>> shapes;  // nSHP: (frame, model)
};

struct LayerInfo {
    std::string name;
    bool hidden = false;
};

struct Parsed {
    std::uint32_t version = 0;
    std::vector<Model> models;
    std::optional<std::array<VoxelColor, 256>> rgba;  // the chunk's order: entry i = colour index i + 1
    std::optional<std::array<std::uint8_t, 256>> imap;
    std::map<int, Dict> materials;  // by colour index 0..255 (256 is 0)
    std::map<std::int32_t, LayerInfo> layers;
    std::map<std::uint32_t, Node> nodes;
    std::uint64_t dropped = 0;  // voxels outside their model's SIZE
};

std::string chunk_name(const std::vector<std::uint8_t>& b, std::size_t at) {
    std::string s;
    for (std::size_t i = 0; i < 4; ++i) {
        const char c = char(b[at + i]);
        s += (c >= 32 && c < 127) ? c : '?';
    }
    return s;
}

std::uint32_t read_u32(const std::vector<std::uint8_t>& b, std::size_t at) {
    return std::uint32_t(b[at]) | std::uint32_t(b[at + 1]) << 8 | std::uint32_t(b[at + 2]) << 16 |
           std::uint32_t(b[at + 3]) << 24;
}

const char* kResave =
    "Re-save the file from MagicaVoxel 0.99 or newer (File > Save), or export the model as glTF or OBJ.";

Result<Parsed> parse(const std::vector<std::uint8_t>& b, const std::string& file, const ImportLimits& limits) {
    auto fail = [&](const std::string& what, const std::string& hint) { return make_error(file + ": " + what, hint); };
    auto bad_frame = [&](const std::string& id, std::size_t at, std::uint32_t nid, const std::string& text) {
        return make_error(
            std::format("{}: the {} chunk at byte {} (node {}) has the keyframe \"{}\", which is not a whole "
                        "number from 0 to {}.",
                        file, id, at, nid, text, std::numeric_limits<std::uint32_t>::max()),
            kResave);
    };
    auto chunk_fail = [&](const std::string& id, std::size_t at, const std::string& what, const std::string& hint) {
        return make_error(std::format("{}: the {} chunk at byte {} {}.", file, id, at, what), hint);
    };
    if (b.size() < 4 || std::string_view(reinterpret_cast<const char*>(b.data()), 4) != "VOX ")
        return fail(
            "this is not a MagicaVoxel (.vox) file: it does not start with \"VOX \".",
            "Import a file saved by MagicaVoxel (File > Save). Other voxel formats (.qb, .vxl, .kv6) are not read: "
            "open them in MagicaVoxel and save a .vox.");
    if (b.size() < 8) return fail("the file ends in its header (byte 4: the version is missing).", kResave);
    Parsed out;
    out.version = read_u32(b, 4);
    if (out.version != 150 && out.version != 200)
        return fail(std::format("the file version is {}, and only 150 and 200 (MagicaVoxel 0.98 and 0.99) are read.",
                                out.version),
                    kResave);
    if (b.size() < 20) return fail("the file ends before its MAIN chunk (byte 8).", kResave);
    if (chunk_name(b, 8) != "MAIN")
        return fail(std::format("byte 8 is the {} chunk, but a .vox file starts with a MAIN chunk.", chunk_name(b, 8)),
                    kResave);
    const std::uint64_t mainContent = read_u32(b, 12), mainChildren = read_u32(b, 16);
    if (mainContent > b.size() - 20 || mainChildren > b.size() - 20 - mainContent)
        return chunk_fail(
            "MAIN", 8,
            std::format("says it holds {} bytes of chunks, but the file has only {} after it (the file is "
                        "cut short)",
                        mainContent + mainChildren, b.size() - 20),
            std::string("Copy the whole file again, or ") + kResave);
    std::size_t pos = 20 + std::size_t(mainContent);
    const std::size_t end = pos + std::size_t(mainChildren);

    bool haveSize = false;
    int sx = 0, sy = 0, sz = 0;
    std::uint64_t totalVoxels = 0;
    while (pos < end) {
        if (end - pos < 12)
            return fail(std::format("byte {}: {} bytes are left, too few for a chunk header (the file is cut short).",
                                    pos, end - pos),
                        std::string("Copy the whole file again, or ") + kResave);
        const std::string id = chunk_name(b, pos);
        const std::uint64_t cs = read_u32(b, pos + 4), ch = read_u32(b, pos + 8);
        const std::size_t body = pos + 12;
        if (cs > end - body)
            return chunk_fail(
                id, pos, std::format("claims {} bytes of data, but only {} are left in the file", cs, end - body),
                std::string("The chunk size is wrong or the file is cut short. Copy the file again, or ") + kResave);
        if (ch > end - body - cs)
            return chunk_fail(
                id, pos,
                std::format("claims {} bytes of child chunks, but only {} are left in the file", ch,
                            end - body - std::size_t(cs)),
                std::string("The chunk size is wrong or the file is cut short. Copy the file again, or ") + kResave);
        Cur c(b, body, body + std::size_t(cs));
        auto short_data = [&] {
            return chunk_fail(id, pos, "holds less data than its contents need (its size is wrong)", kResave);
        };
        if (id == "SIZE") {
            const std::uint32_t x = c.u32(), y = c.u32(), z = c.u32();
            if (!c.ok()) return short_data();
            if (x < 1 || y < 1 || z < 1 || x > std::uint32_t(kVoxelMaxSide) || y > std::uint32_t(kVoxelMaxSide) ||
                z > std::uint32_t(kVoxelMaxSide) || !voxel_grid_size_ok(int(x), int(y), int(z)))
                return chunk_fail(id, pos,
                                  std::format("gives a model of {} x {} x {} cells, and a model side must be 1 to {} "
                                              "cells with at most {} cells in all",
                                              x, y, z, kVoxelMaxSide, kVoxelMaxCells),
                                  "Split the model in MagicaVoxel (or make it smaller) and import the parts.");
            sx = int(x);
            sy = int(y);
            sz = int(z);
            haveSize = true;
        } else if (id == "XYZI") {
            const std::uint32_t n = c.u32();
            if (!c.ok()) return short_data();
            if (!haveSize)
                return chunk_fail(id, pos, "comes before any SIZE chunk, so its model has no size",
                                  std::string("The file is damaged. ") + kResave);
            const std::uint64_t cells = std::uint64_t(sx) * std::uint64_t(sy) * std::uint64_t(sz);
            if (std::uint64_t(n) > cells)
                return chunk_fail(id, pos,
                                  std::format("lists {} voxels, more than the {} cells of its {} x {} x {} model", n,
                                              cells, sx, sy, sz),
                                  std::string("The file is damaged. ") + kResave);
            if (std::uint64_t(n) * 4 > c.left())
                return chunk_fail(
                    id, pos,
                    std::format("lists {} voxels ({} bytes) but holds only {} bytes (the file is cut short)", n,
                                std::uint64_t(n) * 4, c.left()),
                    std::string("Copy the whole file again, or ") + kResave);
            totalVoxels += n;
            if (auto fit = check_import_limit(limits, ImportLimit::DecompressedBytes, totalVoxels * 4, file,
                                              std::format("{} voxels (4 bytes each)", totalVoxels));
                !fit.ok())
                return fit.error();
            if (auto fit = check_import_limit(limits, ImportLimit::Nodes, out.models.size() + 1, file,
                                              std::format("{} models", out.models.size() + 1));
                !fit.ok())
                return fit.error();
            Model m;
            m.sx = sx;
            m.sy = sy;
            m.sz = sz;
            m.at = c.pos();
            m.count = n;
            for (std::uint32_t i = 0; i < n; ++i) {
                const std::size_t v = m.at + std::size_t(i) * 4;
                if (b[v] >= sx || b[v + 1] >= sy || b[v + 2] >= sz) ++out.dropped;
            }
            out.models.push_back(m);
            haveSize = false;
        } else if (id == "RGBA") {
            if (cs != 1024)
                return chunk_fail(id, pos,
                                  std::format("holds {} bytes, but a palette is 256 colours of 4 bytes (1024)", cs),
                                  kResave);
            std::array<VoxelColor, 256> pal{};
            for (std::size_t i = 0; i < 256; ++i) {
                const std::size_t at = body + i * 4;
                pal[i] = VoxelColor{b[at], b[at + 1], b[at + 2], b[at + 3]};
            }
            out.rgba = pal;
        } else if (id == "IMAP") {
            if (cs != 256)
                return chunk_fail(id, pos, std::format("holds {} bytes, but its table has 256", cs), kResave);
            std::array<std::uint8_t, 256> map{};
            for (std::size_t i = 0; i < 256; ++i) map[i] = b[body + i];
            out.imap = map;
        } else if (id == "MATL") {
            const std::int32_t mid = std::int32_t(c.u32());
            Dict d;
            if (!c.dict(d)) return short_data();
            out.materials[mid & 0xFF] = std::move(d);
        } else if (id == "LAYR") {
            const std::int32_t lid = std::int32_t(c.u32());
            Dict d;
            if (!c.dict(d)) return short_data();
            if (auto fit = check_import_limit(limits, ImportLimit::Layers, out.layers.size() + 1, file,
                                              std::format("{} layers", out.layers.size() + 1));
                !fit.ok())
                return fit.error();
            LayerInfo info;
            if (const std::string* n = dict_get(d, "_name")) info.name = *n;
            if (const std::string* h = dict_get(d, "_hidden")) info.hidden = *h == "1";
            out.layers[lid] = std::move(info);
        } else if (id == "nTRN" || id == "nGRP" || id == "nSHP") {
            if (auto fit = check_import_limit(limits, ImportLimit::Nodes, out.nodes.size() + 1, file,
                                              std::format("{} scene nodes", out.nodes.size() + 1));
                !fit.ok())
                return fit.error();
            const std::uint32_t nid = c.u32();
            Dict attrs;
            if (!c.dict(attrs)) return short_data();
            Node node;
            node.at = pos;
            if (id == "nTRN") {
                node.type = 'T';
                if (const std::string* h = dict_get(attrs, "_hidden")) node.hidden = *h == "1";
                node.child = c.u32();
                c.u32();  // reserved
                node.layer = std::int32_t(c.u32());
                const std::uint32_t frames = c.u32();
                if (!c.ok()) return short_data();
                if (frames < 1 || std::uint64_t(frames) * 4 > c.left())
                    return chunk_fail(id, pos, std::format("has {} frames, which its data cannot hold", frames),
                                      kResave);
                auto transform = [&](const Dict& d, const char* rKey, const char* tKey, std::uint32_t f,
                                     TrnFrame& t) -> std::optional<Error> {
                    t.f = f;
                    if (const std::string* r = dict_get(d, rKey)) {
                        char* e = nullptr;
                        const long v = std::strtol(r->c_str(), &e, 10);
                        if (e == r->c_str() || *e != 0 || !decode_rotation(v, t.m))
                            return chunk_fail(
                                id, pos,
                                std::format("(node {}) has the rotation \"{}\", which is not one of the 48 turns and "
                                            "mirrors MagicaVoxel writes",
                                            nid, *r),
                                "The file is damaged, or from a MagicaVoxel version that is not known. Re-save it "
                                "from MagicaVoxel 0.99 or newer, or rotate the model in MagicaVoxel by hand and apply "
                                "it (the rotation of the node must be a multiple of 90 degrees).");
                    }
                    if (const std::string* tr = dict_get(d, tKey))
                        if (!parse_vec3(*tr, t.t))
                            return chunk_fail(id, pos,
                                              std::format("(node {}) has the translation \"{}\", which is not three "
                                                          "whole numbers",
                                                          nid, *tr),
                                              kResave);
                    return std::nullopt;
                };
                if (dict_get(attrs, "_frm_r") || dict_get(attrs, "_frm_t")) {
                    TrnFrame base;
                    if (auto e = transform(attrs, "_frm_r", "_frm_t", 0, base)) return *e;
                    node.base = base;
                }
                for (std::uint32_t i = 0; i < frames; ++i) {
                    Dict fd;
                    if (!c.dict(fd)) return short_data();
                    TrnFrame t;
                    std::uint32_t f = 0;
                    if (const std::string* fs = dict_get(fd, "_f"); fs && !parse_frame_number(*fs, f))
                        return bad_frame(id, pos, nid, *fs);
                    if (auto e = transform(fd, "_r", "_t", f, t)) return *e;
                    node.frames.push_back(t);
                }
            } else if (id == "nGRP") {
                node.type = 'G';
                const std::uint32_t kids = c.u32();
                if (!c.ok() || std::uint64_t(kids) * 4 > c.left()) return short_data();
                for (std::uint32_t i = 0; i < kids; ++i) node.kids.push_back(c.u32());
            } else {
                node.type = 'S';
                const std::uint32_t shapes = c.u32();
                if (!c.ok() || shapes < 1 || std::uint64_t(shapes) * 8 > c.left()) return short_data();
                for (std::uint32_t i = 0; i < shapes; ++i) {
                    const std::uint32_t model = c.u32();
                    Dict fd;
                    if (!c.dict(fd)) return short_data();
                    std::uint32_t f = 0;
                    if (const std::string* fs = dict_get(fd, "_f"); fs && !parse_frame_number(*fs, f))
                        return bad_frame(id, pos, nid, *fs);
                    node.shapes.emplace_back(f, model);
                }
            }
            if (!c.ok()) return short_data();
            if (!out.nodes.emplace(nid, std::move(node)).second)
                return chunk_fail(id, pos, std::format("repeats the node id {}", nid),
                                  std::string("The file is damaged. ") + kResave);
        }
        pos = body + std::size_t(cs) + std::size_t(ch);
    }
    if (haveSize)
        return fail("a SIZE chunk is not followed by its XYZI chunk (the file is cut short).",
                    std::string("Copy the whole file again, or ") + kResave);
    return out;
}

// ---- the scene graph -----------------------------------------------------------------------------------------

struct Placement {
    std::uint32_t model = 0;
    Mat m;
    Vec t{};
    std::int32_t layer = 0;
};

// The keyframe in force at animation frame `f`: the one with the largest `_f` that is not after it, else the first one.
template <typename K, typename Get>
const K* pick(const std::vector<K>& keys, std::uint32_t f, Get frame_of) {
    const K* best = nullptr;
    const K* first = nullptr;
    for (const K& k : keys) {
        if (!first || frame_of(k) < frame_of(*first)) first = &k;
        if (frame_of(k) <= f && (!best || frame_of(k) > frame_of(*best))) best = &k;
    }
    return best ? best : first;
}

std::optional<Error> too_many_placed(const std::string& file) {
    return make_error(
        std::format("{}: the scene places over {} voxels in all (its models are repeated by many nodes or "
                    "frames), and at most {} are imported.",
                    file, kMaxPlacedVoxels, kMaxPlacedVoxels),
        "Import the models that are repeated once, or keep fewer frames.");
}

struct Walk {
    const Parsed& p;
    const std::string& file;
    const ImportLimits& limits;
    std::uint64_t& visits;  // nodes visited in ALL the frames: maxNodes covers the whole file
    std::uint64_t& voxels;  // voxels of the models placed in ALL the frames so far
    std::uint32_t frame = 0;
    std::set<std::uint32_t> hidden;  // transform nodes skipped because MagicaVoxel hides them
    std::vector<std::uint32_t> path;
    std::vector<Placement> out;

    std::optional<Error> go(std::uint32_t id, std::size_t from, const Mat& m, const Vec& t, std::int32_t layer) {
        const auto it = p.nodes.find(id);
        if (it == p.nodes.end())
            return make_error(
                std::format("{}: the node at byte {} refers to the node {}, which no chunk defines.", file, from, id),
                std::string("The file is damaged. ") + kResave);
        const Node& n = it->second;
        if (std::find(path.begin(), path.end(), id) != path.end())
            return make_error(std::format("{}: the scene graph loops: the {} chunk at byte {} (node {}) is its own "
                                          "ancestor.",
                                          file,
                                          n.type == 'T'   ? "nTRN"
                                          : n.type == 'G' ? "nGRP"
                                                          : "nSHP",
                                          n.at, id),
                              std::string("A scene cannot contain itself. ") + kResave);
        if (path.size() >= std::size_t(kMaxDepth))
            return make_error(
                std::format("{}: the scene graph is nested more than {} nodes deep at byte {}.", file, kMaxDepth, n.at),
                "Flatten the groups in MagicaVoxel, or re-save the file.");
        if (auto fit = check_import_limit(limits, ImportLimit::Nodes, ++visits, file,
                                          std::format("a scene graph that visits {} nodes", visits));
            !fit.ok())
            return fit.error();
        path.push_back(id);
        std::optional<Error> result;
        if (n.type == 'T') {
            if (n.hidden) {
                hidden.insert(id);
            } else {
                const TrnFrame* k = pick(n.frames, frame, [](const TrnFrame& x) { return x.f; });
                if (n.base && k && k->f > frame) k = &*n.base;
                const Mat mm = m * k->m;
                const Vec tt = [&] {
                    Vec r = mat_apply(m, k->t);
                    for (std::size_t i = 0; i < 3; ++i) r[i] += t[i];
                    return r;
                }();
                result = go(n.child, n.at, mm, tt, n.layer >= 0 ? n.layer : layer);
            }
        } else if (n.type == 'G') {
            for (std::uint32_t kid : n.kids) {
                result = go(kid, n.at, m, t, layer);
                if (result) break;
            }
        } else {
            const auto* k =
                pick(n.shapes, frame, [](const std::pair<std::uint32_t, std::uint32_t>& x) { return x.first; });
            if (k->second >= p.models.size())
                result =
                    make_error(std::format("{}: the nSHP chunk at byte {} (node {}) uses model {}, but the file has "
                                           "{} models.",
                                           file, n.at, id, k->second, p.models.size()),
                               std::string("The file is damaged. ") + kResave);
            else {
                voxels += p.models[k->second].count;
                if (voxels > kMaxPlacedVoxels)
                    result = too_many_placed(file);
                else
                    out.push_back({k->second, m, t, layer});
            }
        }
        path.pop_back();
        return result;
    }
};

// The cell of voxel `p` of a model of size `size` once it is placed (the PLACEMENT note at the top). Output axis j takes the
// input axis k of the one non-zero entry of row j of M, so the turned model is size[k] cells wide there; w + size[k] - 1 is even
// (w has the parity of size[k] - 1) and not negative, so the division is exact.
Vec place_cell(const Placement& pl, const Vec& p, const Vec& size) {
    Vec cell{};
    for (std::size_t j = 0; j < 3; ++j) {
        std::int64_t w = 0, wide = 1;
        for (std::size_t k = 0; k < 3; ++k) {
            const std::int64_t entry = pl.m.m[j][k];
            if (entry == 0) continue;
            w = entry * (2 * p[k] - (size[k] - 1));
            wide = size[k];
        }
        cell[j] = (w + wide - 1) / 2 - wide / 2 + pl.t[j];
    }
    return cell;
}

std::string cell_count(std::uint64_t n) { return std::to_string(n); }

double rounded(double v) { return std::round(v * 10000.0) / 10000.0; }

Result<ImportOutput> build(const Parsed& p, const std::vector<std::uint8_t>& b, const ImportRequest& request,
                           const std::string& file) {
    ImportOutput out;
    if (p.models.empty())
        return make_error(file + ": the file has no model (no SIZE and XYZI chunks).",
                          std::string("Save the file again with some voxels in it. ") + kResave);

    // Placements per animation frame. A file without a scene graph (version 150) is its models at the origin.
    std::set<std::uint32_t> frameSet{0};
    for (const auto& [id, n] : p.nodes) {
        for (const TrnFrame& f : n.frames) frameSet.insert(f.f);
        for (const auto& s : n.shapes) frameSet.insert(s.first);
    }
    if (frameSet.size() > std::size_t(kVoxelMaxFrames))
        return make_error(
            std::format("{}: the animation has {} keyframes, and a voxel document holds at most {} frames.", file,
                        frameSet.size(), kVoxelMaxFrames),
            "Keep fewer keyframes in MagicaVoxel, or split the animation into several files.");
    const std::vector<std::uint32_t> frames(frameSet.begin(), frameSet.end());
    std::vector<std::vector<Placement>> placed(frames.size());
    std::set<std::uint32_t> hiddenNodes;
    if (p.nodes.empty()) {
        for (std::uint32_t i = 0; i < p.models.size(); ++i) {
            Placement pl;
            pl.model = i;
            pl.t = {p.models[i].sx / 2, p.models[i].sy / 2, p.models[i].sz / 2};
            placed[0].push_back(pl);
        }
        if (p.models.size() > 1)
            out.warnings.push_back(
                std::format("The file has {} models and no scene graph, so they are all placed at the "
                            "origin, on top of each other (a later one wins where two overlap).",
                            p.models.size()));
    } else {
        std::set<std::uint32_t> children;
        for (const auto& [id, n] : p.nodes) {
            if (n.type == 'T') children.insert(n.child);
            for (std::uint32_t k : n.kids) children.insert(k);
        }
        std::uint32_t root = 0;
        if (!p.nodes.count(0)) {
            bool found = false;
            for (const auto& [id, n] : p.nodes)
                if (!children.count(id)) {
                    root = id;
                    found = true;
                    break;
                }
            if (!found)
                return make_error(file + ": every scene node is the child of another one: the scene graph has no root.",
                                  std::string("A scene cannot contain itself. ") + kResave);
        }
        std::uint64_t visits = 0, placedVoxels = 0;
        for (std::size_t fi = 0; fi < frames.size(); ++fi) {
            Walk w{p, file, request.limits, visits, placedVoxels};
            w.frame = frames[fi];
            if (auto e = w.go(root, 0, Mat{}, Vec{}, 0)) return *e;
            placed[fi] = std::move(w.out);
            hiddenNodes.insert(w.hidden.begin(), w.hidden.end());
        }
    }

    // The bounds of every placed model (its box), in MagicaVoxel's coordinates, and the work to fill them.
    Vec lo{std::numeric_limits<std::int64_t>::max(), std::numeric_limits<std::int64_t>::max(),
           std::numeric_limits<std::int64_t>::max()};
    Vec hi{std::numeric_limits<std::int64_t>::min(), std::numeric_limits<std::int64_t>::min(),
           std::numeric_limits<std::int64_t>::min()};
    std::uint64_t work = 0;
    std::set<std::int32_t> usedLayers;
    std::set<std::uint32_t> usedModels;
    for (const auto& list : placed)
        for (const Placement& pl : list) {
            const Model& md = p.models[pl.model];
            if (md.count == 0) continue;
            work += md.count;
            usedModels.insert(pl.model);
            usedLayers.insert(pl.layer);
            const Vec size{md.sx, md.sy, md.sz};
            for (int corner = 0; corner < 8; ++corner) {
                const Vec w = place_cell(
                    pl, Vec{(corner & 1) ? md.sx - 1 : 0, (corner & 2) ? md.sy - 1 : 0, (corner & 4) ? md.sz - 1 : 0},
                    size);
                for (std::size_t i = 0; i < 3; ++i) {
                    lo[i] = std::min(lo[i], w[i]);
                    hi[i] = std::max(hi[i], w[i]);
                }
            }
        }
    if (usedModels.empty())
        return make_error(file + ": the file has no voxels (every model is empty).",
                          "Put some voxels in the model in MagicaVoxel and save again.");
    if (work > kMaxPlacedVoxels) return *too_many_placed(file);
    const std::int64_t spanX = hi[0] - lo[0] + 1, spanY = hi[1] - lo[1] + 1, spanZ = hi[2] - lo[2] + 1;
    // Engine cells: (x, z, maxY - y).
    const std::int64_t ex = spanX, ey = spanZ, ez = spanY;
    if (ex > kVoxelMaxSide || ey > kVoxelMaxSide || ez > kVoxelMaxSide ||
        !voxel_grid_size_ok(int(ex), int(ey), int(ez)))
        return make_error(
            std::format("{}: the placed models span {} x {} x {} cells (width, height, depth), and a voxel "
                        "document holds at most {} cells a side and {} cells in all.",
                        file, ex, ey, ez, kVoxelMaxSide, kVoxelMaxCells),
            "Move the models closer together in MagicaVoxel, or import them one by one.");
    if (usedLayers.size() > std::size_t(kVoxelMaxLayers))
        return make_error(std::format("{}: the scene uses {} layers, and a voxel document holds at most {}.", file,
                                      usedLayers.size(), kVoxelMaxLayers),
                          "Merge layers in MagicaVoxel, or import the models in groups.");
    const std::uint64_t docCells =
        std::uint64_t(ex) * std::uint64_t(ey) * std::uint64_t(ez) * usedLayers.size() * frames.size();
    if (docCells > kVoxelDocMaxCells)
        return make_error(std::format("{}: {} layers x {} frames of {} x {} x {} cells are {} cells, and a voxel "
                                      "document holds at most {}.",
                                      file, usedLayers.size(), frames.size(), ex, ey, ez, docCells, kVoxelDocMaxCells),
                          "Use fewer layers or frames, or a smaller scene.");
    if (auto fit = check_import_limit(request.limits, ImportLimit::DecompressedBytes, docCells, file,
                                      std::format("{} cells of 1 byte (the document)", cell_count(docCells)));
        !fit.ok())
        return fit.error();

    auto made = make_voxel_doc(VoxelCoord{int(ex), int(ey), int(ez)});
    if (!made.ok()) return made.error();
    VoxelDoc doc = std::move(*made);
    doc.pivot = Vec3{float(-lo[0]), float(-lo[2]), float(hi[1] + 1)};

    // Colour indices: IMAP says which file index each shown index stands for.
    std::array<int, 256> shown{};   // colour index in the file -> index in the document (0 = none)
    std::array<int, 256> source{};  // index in the document -> colour index in the file
    for (int i = 0; i < 256; ++i) {
        shown[std::size_t(i)] = i;
        source[std::size_t(i)] = i;
    }
    if (p.imap) {
        std::array<int, 256> inverse{};
        std::array<bool, 256> seen{};
        bool permutation = true;
        for (int i = 0; i < 256; ++i) {
            const int v = (*p.imap)[std::size_t(i)];
            if (seen[std::size_t(v)]) permutation = false;
            seen[std::size_t(v)] = true;
            inverse[std::size_t(v)] = i;
        }
        if (permutation) {
            for (int v = 1; v < 256; ++v) shown[std::size_t(v)] = (1 + inverse[std::size_t(v)]) & 0xFF;
            for (int d = 1; d < 256; ++d) source[std::size_t(d)] = (*p.imap)[std::size_t(d - 1)];
        } else {
            out.warnings.push_back(
                "The IMAP chunk (the order MagicaVoxel shows the palette in) is not a permutation, so "
                "it was ignored.");
        }
    }
    for (int d = 1; d < 256; ++d) {
        const int v = source[std::size_t(d)];
        if (p.rgba) {
            doc.palette[std::size_t(d)] = (*p.rgba)[std::size_t((v + 255) & 255)];
        } else {
            const std::uint32_t c = kDefaultPalette[std::size_t((v + 255) & 255)];
            doc.palette[std::size_t(d)] = VoxelColor{std::uint8_t(c >> 16), std::uint8_t(c >> 8), std::uint8_t(c), 255};
        }
        const auto mat = p.materials.find(v & 0xFF);
        if (mat == p.materials.end()) continue;
        auto number = [&](const char* key) -> std::optional<float> {
            const std::string* s = dict_get(mat->second, key);
            if (!s) return std::nullopt;
            const double x = std::strtod(s->c_str(), nullptr);
            if (!std::isfinite(x)) return std::nullopt;
            return float(rounded(std::clamp(x, 0.0, 1.0)));
        };
        const std::string* type = dict_get(mat->second, "_type");
        if (auto r = number("_rough")) doc.materials[std::size_t(d)].roughness = *r;
        if (auto m = number("_metal")) doc.materials[std::size_t(d)].metalness = *m;
        if (type && *type == "_emit")
            if (auto e = number("_emit")) doc.materials[std::size_t(d)].emissive = *e;
    }

    // Layers: the ones a placed model is on, in the order of their ids.
    doc.layers.clear();
    std::map<std::int32_t, std::size_t> layerSlot;
    std::set<std::string> names;
    for (std::int32_t id : usedLayers) {
        std::string name = "Layer " + std::to_string(std::int64_t(id) + 1);
        bool hidden = false;
        if (const auto it = p.layers.find(id); it != p.layers.end()) {
            const std::string clean = sanitize_utf8(it->second.name);
            if (!clean.empty()) name = clean;
            hidden = it->second.hidden;
        }
        std::string unique = name;
        for (int n = 2; names.count(unique); ++n) unique = name + " (" + std::to_string(n) + ")";
        names.insert(unique);
        layerSlot[id] = doc.layers.size();
        doc.layers.push_back(VoxelLayer{unique, !hidden});
    }
    doc.frames.assign(frames.size(), VoxelFrame{});
    doc.grids.assign(frames.size() * doc.layers.size(), VoxelGrid(int(ex), int(ey), int(ez)));

    std::uint64_t uncoloured = 0;  // voxels whose colour index shows as 0 (no colour): counted once per model
    for (std::uint32_t mi : usedModels) {
        const Model& md = p.models[mi];
        for (std::uint32_t i = 0; i < md.count; ++i) {
            const std::size_t at = md.at + std::size_t(i) * 4;
            if (b[at] < md.sx && b[at + 1] < md.sy && b[at + 2] < md.sz && shown[b[at + 3]] == 0) ++uncoloured;
        }
    }
    std::uint64_t filled = 0;
    for (std::size_t fi = 0; fi < frames.size(); ++fi)
        for (const Placement& pl : placed[fi]) {
            const Model& md = p.models[pl.model];
            if (md.count == 0) continue;
            VoxelGrid& grid = doc.grid(fi, layerSlot[pl.layer]);
            const Vec size{md.sx, md.sy, md.sz};
            for (std::uint32_t i = 0; i < md.count; ++i) {
                const std::size_t at = md.at + std::size_t(i) * 4;
                if (b[at] >= md.sx || b[at + 1] >= md.sy || b[at + 2] >= md.sz) continue;
                const int color = shown[b[at + 3]];
                if (color == 0) continue;
                const Vec w = place_cell(pl, Vec{b[at], b[at + 1], b[at + 2]}, size);
                const std::int64_t mx = w[0], my = w[1], mz = w[2];
                const int cx = int(mx - lo[0]), cy = int(mz - lo[2]), cz = int(hi[1] - my);
                grid.set(cx, cy, cz, std::uint8_t(color));
            }
        }
    for (std::size_t l = 0; l < doc.layers.size(); ++l) filled += doc.grid(0, l).filled();

    if (!hiddenNodes.empty())
        out.warnings.push_back(std::format("{} hidden object{} (the eye icon in MagicaVoxel's scene) {} left out.",
                                           hiddenNodes.size(), hiddenNodes.size() == 1 ? "" : "s",
                                           hiddenNodes.size() == 1 ? "was" : "were"));
    if (uncoloured)
        out.warnings.push_back(std::format("{} voxel{} use{} colour index 0 or the colour that the IMAP chunk shows as "
                                           "the 256th, and a document has no "
                                           "room for either: {} left out.",
                                           uncoloured, uncoloured == 1 ? "" : "s", uncoloured == 1 ? "s" : "",
                                           uncoloured == 1 ? "it was" : "they were"));
    if (p.dropped)
        out.warnings.push_back(
            std::format("{} voxels lie outside the size of their model and were left out.", p.dropped));
    if (frames.size() > 1)
        out.warnings.push_back(std::format(
            "The file animates the scene ({} keyframes): each became a frame of {} s. MagicaVoxel moves things "
            "smoothly "
            "between keyframes, a frame here is the scene exactly at its keyframe; the durations are not carried over.",
            frames.size(), kVoxelDefaultDuration));
    if (usedModels.size() < p.models.size())
        out.warnings.push_back(
            std::format("{} of the {} models are empty or not placed in the scene and were left out.",
                        p.models.size() - usedModels.size(), p.models.size()));
    for (const auto& [id, info] : p.layers)
        if (info.hidden && usedLayers.count(id))
            out.warnings.push_back("The layer \"" + doc.layers[layerSlot[id]].name +
                                   "\" is hidden in the file: it is in the "
                                   "document with visible: false.");

    const std::string text = dump_json(voxel_doc_to_json(doc));
    out.files.push_back({request.dest, std::vector<std::uint8_t>(text.begin(), text.end())});
    out.details = Json::object({{"size", Json::array({int(ex), int(ey), int(ez)})},
                                {"pivot", Json::array({double(doc.pivot.x), double(doc.pivot.y), double(doc.pivot.z)})},
                                {"models", p.models.size()},
                                {"layers", doc.layers.size()},
                                {"frames", doc.frames.size()},
                                {"filledCells", filled},
                                {"palette", p.rgba ? "file" : "default"},
                                {"version", p.version}});
    out.nextSteps.push_back("Show it: a VoxelVolume with \"document\": \"" + request.dest +
                            "\". The cells are `voxelSize` world units wide (the document's default is 0.1), and the "
                            "document's `pivot` is MagicaVoxel's origin.");
    return out;
}

}  // namespace

Result<ImportOutput> import_vox_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    auto parsed = parse(bytes, file, request.limits);
    if (!parsed.ok()) return parsed.error();
    return build(*parsed, bytes, request, file);
}

Result<ImportOutput> import_vox(const ImportRequest& request) {
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    return import_vox_bytes(*bytes, request);
}

}  // namespace fa::assets_detail
