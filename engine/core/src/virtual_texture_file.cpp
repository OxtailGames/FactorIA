#include "fa/core/virtual_texture_file.h"

#include <algorithm>
#include <cstring>
#include <format>

#include "fa/core/compress.h"
#include "fa/core/jobs.h"

namespace fa {
namespace {

constexpr std::uint32_t kVersion = 1;
constexpr std::size_t kHeaderBytes = 32;
constexpr std::size_t kEntryBytes = 12;
constexpr std::uint32_t kMaxNote = 4096;
// A page packed in any way is not larger than its pixels and a container's header.
constexpr std::uint32_t kMaxPageFileBytes = std::uint32_t(kVtPageBytes + 4096);

void put32(std::vector<std::uint8_t>& out, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}
std::uint32_t get32(const std::uint8_t* p) {
    std::uint32_t v = 0;
    for (int i = 0; i < 4; ++i) v |= std::uint32_t(p[i]) << (8 * i);
    return v;
}
std::uint64_t get64(const std::uint8_t* p) { return std::uint64_t(get32(p)) | std::uint64_t(get32(p + 4)) << 32; }

Error bad(std::string_view name, const std::string& what) {
    return Error{
        "'" + std::string(name) + "' is not a usable virtual texture page file: " + what,
        "Delete the file (the dev cache under .factoria/cache/vt is made again), or export the project again."};
}

// The sink that puts a file together in memory.
VtSink into(std::vector<std::uint8_t>& out) {
    return [&out](const std::uint8_t* data, std::size_t size, std::uint64_t total) -> Result<void> {
        if (out.empty()) {
            if (total > out.max_size())
                return Error{"the page file does not fit in memory", "Export on a 64-bit computer."};
            out.reserve(std::size_t(total));
        }
        out.insert(out.end(), data, data + size);
        return {};
    };
}

// One level while the picture goes by row after row: keeps the rows its next pages need, the first rows (the last pages wrap
// onto them) and hands every pair of rows, averaged, to the next level.
struct Level {
    int level = 0, width = 0, height = 0, pagesX = 0, pagesY = 0, firstPage = 0;
    int cap = 0;   // rows kept: all of a short level
    int head = 0;  // rows [0, head) are kept apart
    int received = 0;
    int nextRow = 1;  // the next page row to cut while the rows arrive (row 0 wraps, so it waits for the end)
    std::vector<std::uint8_t> first, ring, pair;

    const std::uint8_t* row(int y) const {
        y %= height;
        if (y < 0) y += height;
        const std::size_t bytes = std::size_t(width) * 4;
        if (y < head) return first.data() + std::size_t(y) * bytes;
        return ring.data() + std::size_t(y % cap) * bytes;
    }
};

struct Writer {
    VtGeometry geometry;
    const VtWriteOptions& options;
    std::vector<Level> levels;
    std::vector<std::vector<std::uint8_t>> pages;

    Result<void> init() {
        const int count = geometry.levels();
        pages.resize(std::size_t(geometry.page_count()));
        levels.resize(std::size_t(count));
        for (int i = 0; i < count; ++i) {
            Level& l = levels[std::size_t(i)];
            l.level = i;
            l.width = geometry.level_width(i);
            l.height = geometry.level_height(i);
            l.pagesX = geometry.pages_x(i);
            l.pagesY = geometry.pages_y(i);
            l.firstPage = geometry.first_page(i);
            const int whole = 2 * kVtPageTexels;
            l.cap = std::min(l.height, whole);
            l.head = std::min(l.height, kVtPageTexels);
            l.first.resize(std::size_t(l.head) * l.width * 4);
            l.ring.resize(std::size_t(l.cap) * l.width * 4);
            l.pair.resize(std::size_t(l.width) * 4);
        }
        return {};
    }

    // Cuts and packs page row `py` of a level, a page a job.
    Result<void> cut(Level& l, int py) {
        std::vector<Result<void>> done(std::size_t(l.pagesX), Result<void>{});
        const Result<void> ran = jobs::parallel_for("vt-pages", std::size_t(l.pagesX), 1, [&](const jobs::Chunk& c) {
            for (std::size_t px = c.begin; px < c.end; ++px) {
                std::vector<std::uint8_t> rgba(kVtPageBytes);
                const int x0 = int(px) * kVtPageSize - kVtBorder;
                for (int y = 0; y < kVtPageTexels; ++y) {
                    const std::uint8_t* src = l.row(py * kVtPageSize - kVtBorder + y);
                    std::uint8_t* dst = rgba.data() + std::size_t(y) * kVtPageTexels * 4;
                    for (int x = 0; x < kVtPageTexels;) {  // runs up to where the picture repeats
                        int sx = (x0 + x) % l.width;
                        if (sx < 0) sx += l.width;
                        const int run = std::min(kVtPageTexels - x, l.width - sx);
                        std::memcpy(dst + std::size_t(x) * 4, src + std::size_t(sx) * 4, std::size_t(run) * 4);
                        x += run;
                    }
                }
                Result<std::vector<std::uint8_t>> packed =
                    options.encoder ? options.encoder(rgba) : compress(rgba, CompressOptions{Codec::Zstd, 0});
                if (!packed) {
                    done[px] = packed.error();
                    continue;
                }
                pages[std::size_t(l.firstPage) + std::size_t(py) * l.pagesX + px] = std::move(*packed);
            }
        });
        if (!ran) return ran;
        for (const Result<void>& r : done)
            if (!r) return r;
        return {};
    }

    Result<void> push(std::size_t index, const std::uint8_t* data) {
        Level& l = levels[index];
        const std::size_t bytes = std::size_t(l.width) * 4;
        const int y = l.received++;
        if (y < l.head) std::memcpy(l.first.data() + std::size_t(y) * bytes, data, bytes);
        std::memcpy(l.ring.data() + std::size_t(y % l.cap) * bytes, data, bytes);
        // A page row whose rows (border included) are all in, without wrapping.
        while (l.nextRow < l.pagesY && l.nextRow * kVtPageSize + kVtPageSize + kVtBorder <= l.received) {
            if (Result<void> r = cut(l, l.nextRow); !r) return r;
            ++l.nextRow;
        }
        if (index + 1 >= levels.size()) return {};
        Level& n = levels[index + 1];
        const bool odd = (y & 1) != 0;
        if (l.height > 1 && !odd) {
            std::memcpy(l.pair.data(), data, bytes);
            return {};
        }
        if (y / 2 >= n.height) return {};  // the last row of an odd height has no row of its own
        std::vector<std::uint8_t> half(std::size_t(n.width) * 4);
        downsample_rows(l.height > 1 ? l.pair.data() : data, data, l.width, n.width, options.srgb, half.data());
        return push(index + 1, half.data());
    }

    Result<void> finish() {
        for (Level& l : levels) {
            if (Result<void> r = cut(l, 0); !r) return r;
            for (int py = l.nextRow; py < l.pagesY; ++py)
                if (Result<void> r = cut(l, py); !r) return r;
        }
        return {};
    }
};

}  // namespace

int VtGeometry::levels() const {
    int n = 1;
    for (int side = std::max(width, height); side > kVtPageSize && n < 16; side >>= 1) ++n;
    return n;
}

int VtGeometry::first_page(int level) const {
    int at = 0;
    for (int i = 0; i < level; ++i) at += pages_x(i) * pages_y(i);
    return at;
}

int vt_level_within(const VtGeometry& g, int maxSide) {
    const int last = g.levels() - 1;
    for (int i = 0; i < last; ++i)
        if (g.level_width(i) <= maxSide && g.level_height(i) <= maxSide) return i;
    return last;
}

Result<void> write_virtual_texture(int width, int height, const VtRowSource& rows, const VtWriteOptions& options,
                                   const VtSink& sink) {
    if (width < 1 || height < 1 || width > kVtMaxSide || height > kVtMaxSide)
        return Error{"a virtual texture of " + std::to_string(width) + " x " + std::to_string(height) +
                         " pixels: each side must be 1 to " + std::to_string(kVtMaxSide),
                     "Scale the picture down, or cut the surface into several textures."};
    if (options.source.size() > kMaxNote) return Error{"the source note of a virtual texture is too long", ""};
    Writer writer{{width, height}, options, {}, {}};
    if (Result<void> r = writer.init(); !r) return r.error();
    std::vector<std::uint8_t> line(std::size_t(width) * 4);
    for (int y = 0; y < height; ++y) {
        if (options.cancel && options.cancel->load(std::memory_order_relaxed))
            return Error{"the page file was not finished: it is no longer wanted", ""};
        if (Result<void> r = rows(y, line.data()); !r) return r.error();
        if (Result<void> r = writer.push(0, line.data()); !r) return r.error();
    }
    if (Result<void> r = writer.finish(); !r) return r.error();

    const std::size_t count = writer.pages.size();
    std::uint64_t at = kHeaderBytes + options.source.size() + std::uint64_t(count) * kEntryBytes;
    std::uint64_t total = at;
    for (const std::vector<std::uint8_t>& p : writer.pages) total += p.size();
    std::vector<std::uint8_t> head;
    head.reserve(std::size_t(at));
    for (char c : {'F', 'A', 'V', 'T'}) head.push_back(std::uint8_t(c));
    put32(head, kVersion);
    put32(head, std::uint32_t(width));
    put32(head, std::uint32_t(height));
    put32(head, std::uint32_t(options.encoding));
    put32(head, options.srgb ? 1u : 0u);
    put32(head, std::uint32_t(options.source.size()));
    put32(head, std::uint32_t(count));
    head.insert(head.end(), options.source.begin(), options.source.end());
    for (const std::vector<std::uint8_t>& p : writer.pages) {
        put32(head, std::uint32_t(at));
        put32(head, std::uint32_t(at >> 32));
        put32(head, std::uint32_t(p.size()));
        at += p.size();
    }
    if (Result<void> r = sink(head.data(), head.size(), total); !r) return r;
    for (std::vector<std::uint8_t>& p : writer.pages) {
        if (Result<void> r = sink(p.data(), p.size(), total); !r) return r;
        std::vector<std::uint8_t>().swap(p);
    }
    return {};
}

Result<std::vector<std::uint8_t>> encode_virtual_texture(int width, int height, const VtRowSource& rows,
                                                         const VtWriteOptions& options) {
    std::vector<std::uint8_t> out;
    if (Result<void> r = write_virtual_texture(width, height, rows, options, into(out)); !r) return r.error();
    return out;
}

Result<std::vector<std::uint8_t>> encode_virtual_texture(const Image& image, const VtWriteOptions& options) {
    if (image.empty() || image.rgba.size() < std::size_t(image.width) * std::size_t(image.height) * 4)
        return Error{"an empty picture cannot be a virtual texture", ""};
    const std::size_t stride = std::size_t(image.width) * 4;
    return encode_virtual_texture(
        image.width, image.height,
        [&](int y, std::uint8_t* out) -> Result<void> {
            std::memcpy(out, image.rgba.data() + std::size_t(y) * stride, stride);
            return {};
        },
        options);
}

Result<VtInfo> read_vt_info(const Ktx2Reader& read, std::uint64_t fileSize, std::string_view name) {
    if (fileSize < kHeaderBytes) return bad(name, "it is shorter than its header");
    auto head = read(0, kHeaderBytes);
    if (!head) return head.error();
    if (head->size() < kHeaderBytes || std::memcmp(head->data(), "FAVT", 4) != 0) return bad(name, "no FAVT header");
    const std::uint8_t* h = head->data();
    if (get32(h + 4) != kVersion) return bad(name, "version " + std::to_string(get32(h + 4)) + " is not known");
    const std::uint32_t w = get32(h + 8), ht = get32(h + 12), encoding = get32(h + 16), flags = get32(h + 20),
                        noteLength = get32(h + 24), pageCount = get32(h + 28);
    if (w < 1 || ht < 1 || w > std::uint32_t(kVtMaxSide) || ht > std::uint32_t(kVtMaxSide))
        return bad(name, "a size of " + std::to_string(w) + " x " + std::to_string(ht));
    if (encoding > std::uint32_t(VtEncoding::Ktx2)) return bad(name, "an unknown page encoding");
    if (noteLength > kMaxNote) return bad(name, "a note that is too long");
    VtInfo info;
    info.width = int(w);
    info.height = int(ht);
    info.encoding = VtEncoding(encoding);
    info.srgb = (flags & 1u) != 0;
    if (pageCount != std::uint32_t(info.page_count())) return bad(name, "the page count does not match the size");
    const std::uint64_t directory = std::uint64_t(pageCount) * kEntryBytes;
    const std::uint64_t data = kHeaderBytes + noteLength + directory;
    if (data > fileSize) return bad(name, "the directory runs past the end of the file");
    auto rest = read(kHeaderBytes, noteLength + directory);
    if (!rest) return rest.error();
    if (rest->size() < noteLength + directory) return bad(name, "it is cut short");
    info.source.assign(rest->begin(), rest->begin() + noteLength);
    info.pages.resize(pageCount);
    for (std::uint32_t i = 0; i < pageCount; ++i) {
        const std::uint8_t* e = rest->data() + noteLength + std::size_t(i) * kEntryBytes;
        VtInfo::Page& p = info.pages[i];
        p.offset = get64(e);
        p.length = get32(e + 8);
        if (p.length == 0 || p.length > kMaxPageFileBytes || p.offset < data || p.offset > fileSize ||
            p.length > fileSize - p.offset)
            return bad(name, "page " + std::to_string(i) + " is not inside the file");
    }
    return info;
}

Result<std::vector<std::uint8_t>> read_vt_page(const Ktx2Reader& read, const VtInfo& info, int index,
                                               std::string_view name) {
    if (index < 0 || std::size_t(index) >= info.pages.size()) return bad(name, "no page " + std::to_string(index));
    const VtInfo::Page& p = info.pages[std::size_t(index)];
    auto bytes = read(p.offset, p.length);
    if (!bytes) return bytes.error();
    if (bytes->size() < p.length) return bad(name, "page " + std::to_string(index) + " is cut short");
    if (info.encoding == VtEncoding::Ktx2) return bytes;
    auto pixels = decompress(Codec::Zstd, *bytes, kVtPageBytes);
    if (!pixels) return bad(name, "page " + std::to_string(index) + " is damaged (" + pixels.error().message + ")");
    return pixels;
}

Result<Image> assemble_vt_level(const Ktx2Reader& read, const VtInfo& info, int level, std::string_view name) {
    if (level < 0 || level >= info.levels() || info.encoding != VtEncoding::Rgba8Zstd)
        return bad(name, "its pixels cannot be put together");
    Image out;
    out.width = info.level_width(level);
    out.height = info.level_height(level);
    out.rgba.resize(std::size_t(out.width) * std::size_t(out.height) * 4);
    for (int py = 0; py < info.pages_y(level); ++py)
        for (int px = 0; px < info.pages_x(level); ++px) {
            auto page = read_vt_page(read, info, info.page_index(level, px, py), name);
            if (!page) return page.error();
            const int x0 = px * kVtPageSize, y0 = py * kVtPageSize;
            const int w = std::min(kVtPageSize, out.width - x0), ht = std::min(kVtPageSize, out.height - y0);
            for (int y = 0; y < ht; ++y)
                std::memcpy(out.rgba.data() + (std::size_t(y0 + y) * out.width + std::size_t(x0)) * 4,
                            page->data() + (std::size_t(y + kVtBorder) * kVtPageTexels + kVtBorder) * 4,
                            std::size_t(w) * 4);
        }
    return out;
}

bool vt_source(std::string_view path) {
    const std::size_t dot = path.rfind('.');
    if (dot == std::string_view::npos) return false;
    std::string ext(path.substr(dot));
    for (char& c : ext)
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
    return ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".bmp" || ext == ".tga";
}

std::vector<std::vector<std::string>> vt_tile_set(const std::string& path,
                                                  const std::function<bool(const std::string&)>& exists) {
    const std::size_t dot = path.rfind('.');
    if (dot == std::string::npos || dot < 5 || path.compare(dot - 5, 5, ".1001") != 0) return {{path}};
    std::vector<std::vector<std::string>> rows;
    std::size_t columns = 1;
    for (int r = 0; r < 99; ++r) {
        std::vector<std::string> row;
        bool any = false;
        for (int c = 0; c < kVtMaxTileColumns; ++c) {
            std::string file = path;
            file.replace(dot - 4, 4, std::to_string(1001 + c + 10 * r));
            if (exists(file)) {
                any = true;
                columns = std::max(columns, std::size_t(c) + 1);
            } else {
                file.clear();
            }
            row.push_back(std::move(file));
        }
        if (!any) break;
        rows.push_back(std::move(row));
    }
    if (rows.empty()) return {{path}};
    for (auto& row : rows) row.resize(columns);
    return rows;
}

bool vt_wanted(std::string_view mode, int width, int height) {
    if (mode == "off") return false;
    const int side = std::max(width, height);
    if (mode == "on") return side > kVtPageSize;
    // A surface, not a strip: a long sprite sheet or gradient stays what it is (only meshes read pages).
    return side > kVtAutoSide && std::min(width, height) >= kVtAutoShortSide;
}

Result<std::vector<std::uint8_t>>
encode_virtual_texture_tiles(const std::vector<std::vector<std::string>>& tiles,
                             const std::function<Result<Image>(const std::string&)>& load,
                             const VtWriteOptions& options) {
    std::vector<std::uint8_t> out;
    if (Result<void> r = write_virtual_texture_tiles(tiles, load, options, into(out)); !r) return r.error();
    return out;
}

Result<void> write_virtual_texture_tiles(const std::vector<std::vector<std::string>>& tiles,
                                         const std::function<Result<Image>(const std::string&)>& load,
                                         const VtWriteOptions& options, const VtSink& sink) {
    if (tiles.empty() || tiles.front().empty()) return Error{"a tile set with no tiles", ""};
    const int rows = int(tiles.size()), columns = int(tiles.front().size());
    auto first = load(tiles.front().front());
    if (!first) return first.error();
    const int tw = first->width, th = first->height;
    if (rows == 1 && columns == 1) {
        const std::size_t stride = std::size_t(tw) * 4;
        return write_virtual_texture(
            tw, th,
            [&](int y, std::uint8_t* out) -> Result<void> {
                std::memcpy(out, first->rgba.data() + std::size_t(y) * stride, stride);
                return {};
            },
            options, sink);
    }
    if (tw * std::int64_t(columns) > kVtMaxSide || th * std::int64_t(rows) > kVtMaxSide)
        return Error{std::format("a set of {} x {} tiles of {} x {} pixels is over {} on a side", columns, rows, tw, th,
                                 kVtMaxSide),
                     "Use smaller tiles, or cut the surface into several materials."};
    // The first tile is in the first band: it is handed to it, not decoded or kept a second time.
    Image head = std::move(*first);
    std::vector<Image> band;
    int loaded = -1;
    return write_virtual_texture(
        tw * columns, th * rows,
        [&](int y, std::uint8_t* out) -> Result<void> {
            // Tile row r sits (rows - r) % rows tiles down, so that uvScale [1 / columns, 1 / rows] with the repeat of the
            // sampler is the usual mapping of a tile set (the V of a model grows downwards).
            const int slot = y / th, r = (rows - slot) % rows;
            if (slot != loaded) {
                band.clear();  // the tiles of the last row are let go before the next ones are decoded
                band.resize(std::size_t(columns));
                for (int c = 0; c < columns; ++c) {
                    const std::string& file = tiles[std::size_t(r)][std::size_t(c)];
                    if (file.empty()) continue;
                    if (r == 0 && c == 0 && !head.empty()) {
                        band[0] = std::move(head);
                        head = Image{};
                        continue;
                    }
                    auto image = load(file);
                    if (!image) return image.error();
                    if (image->width != tw || image->height != th)
                        return Error{std::format("tile '{}' is {} x {}, the first one {} x {}", file, image->width,
                                                 image->height, tw, th),
                                     "Every tile of a set has the same size."};
                    band[std::size_t(c)] = std::move(*image);
                }
                loaded = slot;
            }
            const std::size_t bytes = std::size_t(tw) * 4;
            for (int c = 0; c < columns; ++c) {
                std::uint8_t* to = out + std::size_t(c) * bytes;
                const Image& tile = band[std::size_t(c)];
                if (tile.empty())
                    std::memset(to, 0, bytes);  // a tile the set leaves out
                else
                    std::memcpy(to, tile.rgba.data() + std::size_t(y % th) * bytes, bytes);
            }
            return {};
        },
        options, sink);
}

}  // namespace fa
