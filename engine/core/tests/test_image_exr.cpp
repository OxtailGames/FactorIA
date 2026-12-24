// OpenEXR reading and writing (fa/core/image_exr.h). The engine writes only scanline files with none, RLE, ZIPS and
// ZIP, so everything else it reads (tiles, PIZ, PXR24, multi-part, layers, windows) is built here by a small encoder of
// its own. Those cases prove that the reader reads the format as this file understands it, not that another program's
// files read: the encoder and the reader share an author.
#include <doctest.h>

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <functional>
#include <limits>
#include <map>
#include <random>
#include <string>
#include <vector>

#include "fa/core/compress.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/image_exr.h"

using namespace fa;

namespace {

using Bytes = std::vector<std::uint8_t>;

constexpr int kUint = 0, kHalf = 1, kFloat = 2;
constexpr int kNone = 0, kZips = 2, kZip = 3, kPiz = 4, kPxr24 = 5;  // (RLE is the writer's own test)

int bytes_of(int type) { return type == kHalf ? 2 : 4; }

void u16(Bytes& out, std::uint32_t v) {
    out.push_back(std::uint8_t(v & 0xFF));
    out.push_back(std::uint8_t((v >> 8) & 0xFF));
}
void u32(Bytes& out, std::uint32_t v) {
    u16(out, v & 0xFFFF);
    u16(out, v >> 16);
}
void u64(Bytes& out, std::uint64_t v) {
    u32(out, std::uint32_t(v));
    u32(out, std::uint32_t(v >> 32));
}
void f32(Bytes& out, float v) {
    std::uint32_t bits = 0;
    std::memcpy(&bits, &v, 4);
    u32(out, bits);
}
void text(Bytes& out, const std::string& s) {
    for (char c : s) out.push_back(std::uint8_t(c));
    out.push_back(0);
}
void append(Bytes& out, const Bytes& more) {
    for (std::uint8_t b : more) out.push_back(b);
}
void attribute(Bytes& out, const std::string& name, const std::string& type, const Bytes& value) {
    text(out, name);
    text(out, type);
    u32(out, std::uint32_t(value.size()));
    append(out, value);
}
std::uint32_t float_bits(float v) {
    std::uint32_t bits = 0;
    std::memcpy(&bits, &v, 4);
    return bits;
}
// The value of a half, for the expected pixels (normal and subnormal ones).
float from_half(std::uint32_t h) {
    const int exponent = int((h >> 10) & 31);
    const int mantissa = int(h & 1023);
    const float magnitude =
        exponent == 0 ? std::ldexp(float(mantissa), -24) : std::ldexp(float(mantissa + 1024), exponent - 25);
    return (h & 0x8000) ? -magnitude : magnitude;
}

struct Window {
    int x0 = 0, y0 = 0, x1 = 0, y1 = 0;
    int width() const { return x1 - x0 + 1; }
    int height() const { return y1 - y0 + 1; }
};

struct TestChannel {
    std::string name;
    int type = kHalf;
    // The raw bits of the sample at data coordinates (x, y).
    std::function<std::uint32_t(int, int)> bits;
    int xs = 1, ys = 1;
};

struct TestPart {
    std::vector<TestChannel> channels;
    int compression = kNone;
    Window data, display;
    int tileW = 0, tileH = 0;  // 0 = scanlines
    int levelMode = 0;         // 1 = mip levels after the full one
    std::string name;
    std::vector<float> chromaticities;
    float pixelAspect = 1.0f;
};

struct BuildOptions {
    bool multipart = false;
    bool zeroOffsets = false;
    bool reverseChunks = false;
};

struct Built {
    Bytes file;
    int compressedChunks = 0;  // chunks the compression shrank (the others are stored raw)
    std::size_t firstChunk = 0;
};

// ---- PIZ, the writing side ------------------------------------------------------------------------------------

struct BitWriter {
    Bytes out;
    std::uint64_t held = 0;
    int count = 0;
    std::uint64_t written = 0;
    void put(int bits, std::uint64_t value) {
        for (int i = bits - 1; i >= 0; --i) {
            held = (held << 1) | ((value >> i) & 1);
            ++count;
            ++written;
            if (count == 8) {
                out.push_back(std::uint8_t(held));
                held = 0;
                count = 0;
            }
        }
    }
    void flush() {
        if (count) out.push_back(std::uint8_t(held << (8 - count)));
        held = 0;
        count = 0;
    }
};

void forward_step(bool narrow, std::uint16_t a, std::uint16_t b, std::uint16_t& low, std::uint16_t& high) {
    if (narrow) {
        const int as = static_cast<std::int16_t>(a), bs = static_cast<std::int16_t>(b);
        low = static_cast<std::uint16_t>((as + bs) >> 1);
        high = static_cast<std::uint16_t>(as - bs);
    } else {
        const int ao = (a + 32768) & 0xFFFF;
        int m = (ao + b) >> 1;
        int d = ao - b;
        if (d < 0) m = (m + 32768) & 0xFFFF;
        d &= 0xFFFF;
        low = static_cast<std::uint16_t>(m);
        high = static_cast<std::uint16_t>(d);
    }
}

void wavelet_forward(std::uint16_t* in, int nx, int ox, int ny, int oy, std::uint16_t maxValue) {
    const bool narrow = maxValue < (1 << 14);
    const int n = std::min(nx, ny);
    for (int p = 1, p2 = 2; p2 <= n; p = p2, p2 <<= 1) {
        const int oy1 = oy * p, oy2 = oy * p2, ox1 = ox * p, ox2 = ox * p2;
        int py = 0;
        for (; py <= oy * (ny - p2); py += oy2) {
            int px = py;
            for (; px <= py + ox * (nx - p2); px += ox2) {
                const int p01 = px + ox1, p10 = px + oy1, p11 = p10 + ox1;
                std::uint16_t i00, i01, i10, i11;
                forward_step(narrow, in[px], in[p01], i00, i01);
                forward_step(narrow, in[p10], in[p11], i10, i11);
                forward_step(narrow, i00, i10, in[px], in[p10]);
                forward_step(narrow, i01, i11, in[p01], in[p11]);
            }
            if (nx & p) {
                std::uint16_t i00;
                forward_step(narrow, in[px], in[px + oy1], i00, in[px + oy1]);
                in[px] = i00;
            }
        }
        if (ny & p) {
            for (int px = py; px <= py + ox * (nx - p2); px += ox2) {
                std::uint16_t i00;
                forward_step(narrow, in[px], in[px + ox1], i00, in[px + ox1]);
                in[px] = i00;
            }
        }
    }
}

// Every used symbol gets the same code length (at least `minLength`), the one after the largest is the run symbol.
Bytes huffman(const std::vector<std::uint16_t>& words, int minLength) {
    std::vector<std::uint8_t> length(65537, 0);
    std::uint32_t first = 65536, last = 0, used = 0;
    for (std::uint16_t w : words) {
        if (!length[w]) ++used;
        length[w] = 1;
        first = std::min<std::uint32_t>(first, w);
        last = std::max<std::uint32_t>(last, w);
    }
    ++last;  // the run symbol
    length[last] = 1;
    ++used;
    int bits = std::max(1, minLength);
    while ((std::uint32_t(1) << bits) < used) ++bits;
    for (std::uint8_t& l : length)
        if (l) l = std::uint8_t(bits);
    // Canonical codes, longest first.
    std::uint64_t count[59] = {}, base[59] = {};
    for (std::uint8_t l : length) ++count[l];
    std::uint64_t c = 0;
    for (int l = 58; l >= 1; --l) {
        base[l] = c;
        c = (c + count[l]) >> 1;
    }
    std::vector<std::uint64_t> code(65537, 0);
    for (std::uint32_t s = 0; s < 65537; ++s)
        if (length[s]) code[s] = base[length[s]]++;

    BitWriter table;
    for (std::uint32_t s = first; s <= last; ++s) {
        if (length[s] == 0) {
            std::uint32_t run = 1;
            while (s < last && run < 255 + 6 && length[s + 1] == 0) {
                ++s;
                ++run;
            }
            if (run >= 6) {
                table.put(6, 63);
                table.put(8, run - 6);
                continue;
            }
            if (run >= 2) {
                table.put(6, 59 + run - 2);
                continue;
            }
        }
        table.put(6, length[s]);
    }
    table.flush();

    BitWriter data;
    std::size_t i = 0;
    while (i < words.size()) {
        const std::uint16_t w = words[i];
        std::size_t run = 1;
        while (i + run < words.size() && words[i + run] == w && run < 256) ++run;
        data.put(bits, code[w]);
        if (run > 3) {
            data.put(bits, code[last]);
            data.put(8, run - 1);
        } else {
            for (std::size_t k = 1; k < run; ++k) data.put(bits, code[w]);
        }
        i += run;
    }
    const std::uint64_t dataBits = data.written;
    data.flush();

    Bytes out;
    u32(out, first);
    u32(out, last);
    u32(out, std::uint32_t(table.out.size()));
    u32(out, std::uint32_t(dataBits));
    u32(out, 0);
    append(out, table.out);
    append(out, data.out);
    return out;
}

struct PizShape {
    int nx, ny, words;  // words per sample
};

Bytes piz(const Bytes& raw, const std::vector<PizShape>& shapes, const std::vector<std::vector<int>>& lineOwners,
          int minLength) {
    // Gather each channel's words (all its lines together).
    std::vector<std::vector<std::uint16_t>> perChannel(shapes.size());
    std::size_t at = 0;
    for (const std::vector<int>& line : lineOwners)
        for (int c : line)
            for (int x = 0; x < shapes[std::size_t(c)].nx * shapes[std::size_t(c)].words; ++x, at += 2)
                perChannel[std::size_t(c)].push_back(std::uint16_t(raw[at] | (raw[at + 1] << 8)));
    std::vector<std::uint16_t> words;
    for (const auto& channel : perChannel)
        for (std::uint16_t w : channel) words.push_back(w);

    std::vector<std::uint8_t> bitmap(8192, 0);
    for (std::uint16_t w : words) bitmap[w >> 3] = std::uint8_t(bitmap[w >> 3] | (1 << (w & 7)));
    bitmap[0] &= std::uint8_t(0xFE);
    std::vector<std::uint16_t> packedOf(65536, 0);
    int present = 0;
    for (int v = 0; v < 65536; ++v)
        if (v == 0 || (bitmap[std::size_t(v >> 3)] & (1 << (v & 7))))
            packedOf[std::size_t(v)] = std::uint16_t(present++);
    for (std::uint16_t& w : words) w = packedOf[w];

    std::size_t start = 0;
    for (const PizShape& s : shapes) {
        for (int j = 0; j < s.words; ++j)
            if (s.nx > 0 && s.ny > 0)
                wavelet_forward(words.data() + start + j, s.nx, s.words, s.ny, s.nx * s.words,
                                std::uint16_t(present - 1));
        start += std::size_t(s.nx) * std::size_t(s.ny) * std::size_t(s.words);
    }

    int lowest = 8191, highest = 0;
    for (int i = 0; i < 8192; ++i)
        if (bitmap[std::size_t(i)]) {
            lowest = std::min(lowest, i);
            highest = std::max(highest, i);
        }
    Bytes out;
    u16(out, std::uint32_t(lowest));
    u16(out, std::uint32_t(highest));
    for (int i = lowest; i <= highest; ++i) out.push_back(bitmap[std::size_t(i)]);
    const Bytes coded = huffman(words, minLength);
    u32(out, std::uint32_t(coded.size()));
    append(out, coded);
    return out;
}

// ---- The file builder ------------------------------------------------------------------------------------------

Bytes filtered(const Bytes& raw) {  // the ZIP step: even bytes, then odd ones, as differences
    Bytes split;
    split.reserve(raw.size());
    for (std::size_t i = 0; i < raw.size(); i += 2) split.push_back(raw[i]);
    for (std::size_t i = 1; i < raw.size(); i += 2) split.push_back(raw[i]);
    Bytes out = split;
    for (std::size_t i = 1; i < split.size(); ++i) out[i] = std::uint8_t(split[i] - split[i - 1] + 128);
    return out;
}

Bytes zlib(const Bytes& raw) {
    const std::string z = zlib_compress(std::string_view(reinterpret_cast<const char*>(raw.data()), raw.size()));
    return Bytes(z.begin(), z.end());
}

bool on(int v, int s) { return v % s == 0; }

// The chunk of the rectangle [x0, x1] x [y0, y1] of `part`, compressed (or raw when that does not shrink it).
Bytes chunk_data(const TestPart& part, int x0, int y0, int x1, int y1, int minLength, int& compressed) {
    Bytes raw;
    std::vector<std::vector<int>> owners;
    std::vector<PizShape> shapes;
    for (const TestChannel& c : part.channels) {
        PizShape s{0, 0, bytes_of(c.type) / 2};
        for (int x = x0; x <= x1; ++x) s.nx += on(x, c.xs);
        for (int y = y0; y <= y1; ++y) s.ny += on(y, c.ys);
        shapes.push_back(s);
    }
    for (int y = y0; y <= y1; ++y) {
        owners.emplace_back();
        for (std::size_t i = 0; i < part.channels.size(); ++i) {
            const TestChannel& c = part.channels[i];
            if (!on(y, c.ys)) continue;
            owners.back().push_back(int(i));
            for (int x = x0; x <= x1; ++x) {
                if (!on(x, c.xs)) continue;
                const std::uint32_t v = c.bits(x, y);
                if (c.type == kHalf)
                    u16(raw, v);
                else
                    u32(raw, v);
            }
        }
    }
    Bytes packed;
    if (part.compression == kZip || part.compression == kZips) packed = zlib(filtered(raw));
    if (part.compression == kPiz) packed = piz(raw, shapes, owners, minLength);
    if (part.compression == kPxr24) {
        Bytes planes;
        std::size_t at = 0;
        for (const std::vector<int>& line : owners)
            for (int c : line) {
                const int type = part.channels[std::size_t(c)].type;
                const int nx = shapes[std::size_t(c)].nx;
                const int count = type == kUint ? 4 : type == kHalf ? 2 : 3;
                std::vector<Bytes> plane(static_cast<std::size_t>(count));
                std::uint32_t previous = 0;
                for (int x = 0; x < nx; ++x) {
                    std::uint32_t v = 0;
                    for (int b = 0; b < bytes_of(type); ++b) v |= std::uint32_t(raw[at++]) << (8 * b);
                    // A float keeps its top 24 bits (a caller passes values that have no more than that).
                    if (type == kFloat) v >>= 8;
                    const std::uint32_t difference = v - previous;
                    previous = v;
                    for (int p = 0; p < count; ++p)
                        plane[std::size_t(p)].push_back(std::uint8_t(difference >> (8 * (count - 1 - p))));
                }
                for (const Bytes& p : plane) append(planes, p);
            }
        packed = zlib(planes);
    }
    if (part.compression != kNone && packed.size() < raw.size()) {
        ++compressed;
        return packed;
    }
    return raw;
}

int lines_of(int compression) {
    return compression == kZip || compression == kPxr24 ? 16 : compression == kPiz ? 32 : 1;
}

struct TestChunk {
    std::vector<int> key;  // y, or tx ty lx ly
    Bytes data;
};

std::vector<TestChunk> chunks_of(const TestPart& part, int minLength, int& compressed) {
    std::vector<TestChunk> chunks;
    const Window& w = part.data;
    if (part.tileW == 0) {
        const int lines = lines_of(part.compression);
        for (int y = w.y0; y <= w.y1; y += lines)
            chunks.push_back(
                {{y}, chunk_data(part, w.x0, y, w.x1, std::min(y + lines - 1, w.y1), minLength, compressed)});
        return chunks;
    }
    int width = w.width(), height = w.height();
    for (int level = 0;; ++level) {
        int ignored = 0;
        for (int ty = 0; ty * part.tileH < height; ++ty)
            for (int tx = 0; tx * part.tileW < width; ++tx) {
                const int x0 = w.x0 + tx * part.tileW, y0 = w.y0 + ty * part.tileH;
                chunks.push_back({{tx, ty, level, level},
                                  chunk_data(part, x0, y0, std::min(x0 + part.tileW, w.x0 + width) - 1,
                                             std::min(y0 + part.tileH, w.y0 + height) - 1, minLength,
                                             level == 0 ? compressed : ignored)});
            }
        if (part.levelMode == 0 || (width == 1 && height == 1)) break;
        width = std::max(1, width / 2);
        height = std::max(1, height / 2);
    }
    return chunks;
}

Built build(std::vector<TestPart> parts, const BuildOptions& options = {}, int minLength = 1) {
    Built built;
    Bytes& out = built.file;
    u32(out, 20000630);
    const bool singleTiled = !options.multipart && parts.front().tileW != 0;
    u32(out, 2u | (options.multipart ? 0x1000u : 0u) | (singleTiled ? 0x200u : 0u));
    std::vector<std::vector<TestChunk>> chunks;
    for (TestPart& part : parts) {
        std::sort(part.channels.begin(), part.channels.end(),
                  [](const TestChannel& a, const TestChannel& b) { return a.name < b.name; });
        chunks.push_back(chunks_of(part, minLength, built.compressedChunks));
        Bytes list;
        for (const TestChannel& c : part.channels) {
            text(list, c.name);
            u32(list, std::uint32_t(c.type));
            u32(list, 0);
            u32(list, std::uint32_t(c.xs));
            u32(list, std::uint32_t(c.ys));
        }
        list.push_back(0);
        attribute(out, "channels", "chlist", list);
        attribute(out, "compression", "compression", Bytes(1, std::uint8_t(part.compression)));
        const auto box = [&out](const std::string& name, const Window& w) {
            Bytes b;
            for (int v : {w.x0, w.y0, w.x1, w.y1}) u32(b, std::uint32_t(v));
            attribute(out, name, "box2i", b);
        };
        box("dataWindow", part.data);
        box("displayWindow", part.display);
        attribute(out, "lineOrder", "lineOrder", Bytes(1, std::uint8_t(options.reverseChunks ? 1 : 0)));
        Bytes aspect;
        f32(aspect, part.pixelAspect);
        attribute(out, "pixelAspectRatio", "float", aspect);
        if (!part.chromaticities.empty()) {
            Bytes b;
            for (float v : part.chromaticities) f32(b, v);
            attribute(out, "chromaticities", "chromaticities", b);
        }
        if (part.tileW) {
            Bytes b;
            u32(b, std::uint32_t(part.tileW));
            u32(b, std::uint32_t(part.tileH));
            b.push_back(std::uint8_t(part.levelMode));
            attribute(out, "tiles", "tiledesc", b);
        }
        if (options.multipart) {
            attribute(out, "name", "string", Bytes(part.name.begin(), part.name.end()));
            const std::string type = part.tileW ? "tiledimage" : "scanlineimage";
            attribute(out, "type", "string", Bytes(type.begin(), type.end()));
            Bytes count;
            u32(count, std::uint32_t(chunks.back().size()));
            attribute(out, "chunkCount", "int", count);
        }
        out.push_back(0);
    }
    if (options.multipart) out.push_back(0);
    std::vector<std::size_t> tableAt;
    for (const auto& c : chunks) {
        tableAt.push_back(out.size());
        out.resize(out.size() + c.size() * 8);
    }
    built.firstChunk = out.size();
    for (std::size_t p = 0; p < parts.size(); ++p) {
        for (std::size_t n = 0; n < chunks[p].size(); ++n) {
            const std::size_t i = options.reverseChunks ? chunks[p].size() - 1 - n : n;
            if (!options.zeroOffsets) {
                Bytes offset;
                u64(offset, out.size());
                std::copy(offset.begin(), offset.end(), out.begin() + std::ptrdiff_t(tableAt[p] + i * 8));
            }
            if (options.multipart) u32(out, std::uint32_t(p));
            for (int k : chunks[p][i].key) u32(out, std::uint32_t(k));
            u32(out, std::uint32_t(chunks[p][i].data.size()));
            append(out, chunks[p][i].data);
        }
    }
    return built;
}

// Half values that differ between pixels and channels but repeat, so every compression can shrink them.
std::function<std::uint32_t(int, int)> pattern(int channel, int type) {
    return [channel, type](int x, int y) -> std::uint32_t {
        const int v = ((x / 3 + y / 2) % 11) + channel * 16;
        if (type == kUint) return std::uint32_t(v);
        if (type == kFloat) return float_bits(float(v) * 0.25f);
        return std::uint32_t(0x3C00 + v * 8);  // 1.0 and up
    };
}
float expected(int type, std::uint32_t bits) {
    if (type == kUint) return float(bits);
    if (type == kFloat) {
        float v = 0;
        std::memcpy(&v, &bits, 4);
        return v;
    }
    return from_half(bits);
}

TestPart rgb_part(int w, int h, int type, int compression) {
    TestPart part;
    part.data = part.display = {0, 0, w - 1, h - 1};
    part.compression = compression;
    for (int c = 0; c < 3; ++c) part.channels.push_back({std::string(1, "RGB"[c]), type, pattern(c, type)});
    return part;
}

void check_pattern(const ImageF& image, int type) {
    int wrong = 0;
    for (int y = 0; y < image.height; ++y)
        for (int x = 0; x < image.width; ++x)
            for (int c = 0; c < 3; ++c)
                if (image.at(x, y)[c] != expected(type, pattern(c, type)(x, y))) ++wrong;
    CHECK(wrong == 0);
}

std::string why(const Result<ImageF>& r) { return r.ok() ? std::string() : r.error().message; }

Result<ImageF> read(const Bytes& file, const ExrReadOptions& options = {}, ExrInfo* info = nullptr) {
    return decode_exr(file.data(), file.size(), options, info);
}

ImageF random_image(int w, int h, int channels, std::uint32_t seed, float range) {
    ImageF img = ImageF::create(w, h, channels).value();
    std::mt19937 rng(seed);
    for (float& v : img.data) {
        const float unit = float(rng() >> 8) / float(1 << 24);
        v = unit * unit * range;
    }
    return img;
}

}  // namespace

TEST_CASE("exr: what the writer writes reads back, for every compression, type, channel count and odd sizes") {
    const int sizes[][2] = {{1, 1}, {2, 3}, {7, 5}, {33, 17}, {64, 40}, {129, 3}, {1, 41}};
    for (const ExrCompression compression :
         {ExrCompression::None, ExrCompression::Rle, ExrCompression::Zips, ExrCompression::Zip})
        for (const ExrPixelType type : {ExrPixelType::Half, ExrPixelType::Float})
            for (const int channels : {3, 4})
                for (const auto& size : sizes) {
                    ImageF image = random_image(size[0], size[1], channels, 5, 30.0f);
                    // Flat areas, so that the compressions shrink some chunks and leave others as they are.
                    for (int y = 0; y < image.height / 2; ++y)
                        for (int x = 0; x < image.width; ++x)
                            for (int c = 0; c < channels; ++c) image.at(x, y)[c] = 0.5f;
                    if (channels == 4)
                        for (std::size_t i = 3; i < image.data.size(); i += 4)
                            image.data[i] = float((i / 4) % 4 + 1) * 0.25f;
                    ExrWriteOptions options;
                    options.type = type;
                    options.compression = compression;
                    const auto file = encode_exr(image, options);
                    REQUIRE(file.ok());
                    CHECK(*encode_exr(image, options) == *file);  // the same bytes
                    ExrInfo info;
                    const auto back = decode_exr(file->data(), file->size(), {}, &info);
                    REQUIRE_MESSAGE(back.ok(), why(back));
                    CHECK(info.compression == compression);
                    CHECK(info.pixelType == (type == ExrPixelType::Half ? "half" : "float"));
                    CHECK(info.notes.empty());
                    REQUIRE(back->width == image.width);
                    REQUIRE(back->height == image.height);
                    REQUIRE(back->channels == channels);
                    const float tolerance = type == ExrPixelType::Half ? 2.0e-3f : 1.0e-6f;
                    int wrong = 0;
                    for (std::size_t i = 0; i < image.data.size(); ++i)
                        if (!(std::abs(back->data[i] - image.data[i]) <= tolerance * image.data[i] + 1.0e-4f)) ++wrong;
                    CHECK(wrong == 0);
                }
}

TEST_CASE("exr: values outside a half, not numbers, negative ones and transparent pixels") {
    ImageF image = ImageF::create(6, 1, 3).value();
    const float inf = std::numeric_limits<float>::infinity();
    const float values[6] = {1.0e6f, -1.0e6f, inf, std::nanf(""), -2.5f, 65519.0f};
    for (int x = 0; x < 6; ++x)
        for (int c = 0; c < 3; ++c) image.at(x, 0)[c] = values[x];
    const auto half = encode_exr(image);
    REQUIRE(half.ok());
    const auto back = read(*half);
    REQUIRE(back.ok());
    CHECK(back->at(0, 0)[0] == 65504.0f);
    CHECK(back->at(1, 0)[0] == -65504.0f);
    CHECK(back->at(2, 0)[0] == 65504.0f);
    CHECK(back->at(3, 0)[0] == 0.0f);
    CHECK(back->at(4, 0)[0] == -2.5f);
    CHECK(back->at(5, 0)[0] == 65504.0f);
    ExrWriteOptions options;
    options.type = ExrPixelType::Float;
    const auto wide = read(*encode_exr(image, options));
    REQUIRE(wide.ok());
    CHECK(wide->at(0, 0)[0] == 1.0e6f);
    CHECK(wide->at(2, 0)[0] == doctest::Approx(1.0e30f));  // the writer keeps FLT_MAX, the reader clamps to 1e30
    CHECK(wide->at(3, 0)[0] == 0.0f);

    // An .exr stores colour multiplied by alpha; reading with alpha divides it back, without it keeps what is stored.
    ImageF cut = ImageF::create(2, 1, 4).value();
    cut.set_pixel(0, 0, {0.8f, 0.4f, 0.2f, 0.5f});
    cut.set_pixel(1, 0, {0.8f, 0.4f, 0.2f, 0.0f});
    const auto file = encode_exr(cut);
    REQUIRE(file.ok());
    const auto straight = read(*file);
    REQUIRE(straight.ok());
    REQUIRE(straight->channels == 4);
    CHECK(straight->pixel(0, 0).r == doctest::Approx(0.8f).epsilon(0.002));
    CHECK(straight->pixel(0, 0).a == 0.5f);
    CHECK(straight->pixel(1, 0).r == 0.0f);
    ExrReadOptions three;
    three.channels = 3;
    const auto stored = read(*file, three);
    REQUIRE(stored.ok());
    CHECK(stored->pixel(0, 0).r == doctest::Approx(0.4f).epsilon(0.002));
    // The float picture of a sky: three channels, the same as the .hdr of the same picture.
    const auto sky = decode_float_picture(file->data(), file->size());
    REQUIRE(sky.ok());
    CHECK(sky->channels == 3);
    CHECK(sky->data == stored->data);
}

TEST_CASE("exr: tiles, PIZ and PXR24, with half, float and uint channels (files built by the test)") {
    for (const int compression : {kNone, kZips, kZip, kPiz, kPxr24})
        for (const int type : {kHalf, kFloat, kUint})
            for (const int tile : {0, 16}) {
                CAPTURE(compression);
                CAPTURE(type);
                CAPTURE(tile);
                TestPart part = rgb_part(71, 45, type, compression);
                part.tileW = part.tileH = tile;
                const Built built = build({part});
                if (compression != kNone) CHECK(built.compressedChunks > 0);
                ExrInfo info;
                const auto image = read(built.file, {}, &info);
                REQUIRE_MESSAGE(image.ok(), why(image));
                CHECK(info.tiled == (tile != 0));
                REQUIRE(image->width == 71);
                REQUIRE(image->height == 45);
                check_pattern(*image, type);
            }
    // Small and narrow pictures, where the wavelet has odd rows and columns or nothing to do.
    const int sizes[][2] = {{1, 1}, {1, 40}, {40, 1}, {2, 2}, {3, 5}, {17, 33}, {64, 64}};
    for (const auto& size : sizes)
        for (const int type : {kHalf, kFloat}) {
            const Built built = build({rgb_part(size[0], size[1], type, kPiz)});
            const auto image = read(built.file);
            REQUIRE_MESSAGE(image.ok(), why(image));
            check_pattern(*image, type);
        }
}

TEST_CASE("exr: PIZ with more than 16384 distinct values and with long Huffman codes (built by the test)") {
    TestPart part = rgb_part(200, 120, kHalf, kPiz);
    for (TestChannel& c : part.channels)
        if (c.name == "R") c.bits = [](int x, int y) { return std::uint32_t(x + y * 200); };
    for (const int minLength : {1, 17}) {
        const Built built = build({part}, {}, minLength);
        CHECK(built.compressedChunks > 0);
        const auto image = read(built.file);
        REQUIRE_MESSAGE(image.ok(), why(image));
        int wrong = 0;
        for (int y = 0; y < 120; ++y)
            for (int x = 0; x < 200; ++x) {
                if (image->at(x, y)[0] != from_half(std::uint32_t(x + y * 200))) ++wrong;
                if (image->at(x, y)[1] != from_half(pattern(1, kHalf)(x, y))) ++wrong;
            }
        CHECK(wrong == 0);
    }
}

TEST_CASE("exr: mip levels, chunks in another order and an offset table that was never written (built by the test)") {
    TestPart mips = rgb_part(40, 24, kHalf, kZip);
    mips.tileW = mips.tileH = 16;
    mips.levelMode = 1;
    for (const bool zero : {false, true}) {
        BuildOptions options;
        options.zeroOffsets = zero;
        const auto image = read(build({mips}, options).file);
        REQUIRE_MESSAGE(image.ok(), why(image));
        REQUIRE(image->width == 40);
        check_pattern(*image, kHalf);
    }
    for (const bool zero : {false, true}) {
        BuildOptions options;
        options.zeroOffsets = zero;
        options.reverseChunks = true;
        const auto image = read(build({rgb_part(9, 70, kHalf, kZip)}, options).file);
        REQUIRE(image.ok());
        check_pattern(*image, kHalf);
    }
}

TEST_CASE("exr: the picture is the display window, whatever the data window covers (built by the test)") {
    TestPart part = rgb_part(1, 1, kFloat, kZip);
    part.display = {0, 0, 7, 5};
    part.data = {3, 2, 11, 9};  // starts inside and ends outside
    ExrInfo info;
    const auto image = read(build({part}).file, {}, &info);
    REQUIRE(image.ok());
    CHECK(image->width == 8);
    CHECK(image->height == 6);
    CHECK(info.notes.size() == 1);
    int wrong = 0;
    for (int y = 0; y < 6; ++y)
        for (int x = 0; x < 8; ++x) {
            const float want = x >= 3 && y >= 2 ? expected(kFloat, pattern(0, kFloat)(x, y)) : 0.0f;
            if (image->at(x, y)[0] != want) ++wrong;
        }
    CHECK(wrong == 0);
    // Negative coordinates: a data window larger than the display window on every side.
    part.display = {0, 0, 4, 4};
    part.data = {-3, -2, 7, 8};
    const auto cropped = read(build({part}).file);
    REQUIRE(cropped.ok());
    CHECK(cropped->width == 5);
    CHECK(cropped->at(0, 0)[0] == expected(kFloat, pattern(0, kFloat)(0, 0)));
    CHECK(cropped->at(4, 4)[2] == expected(kFloat, pattern(2, kFloat)(4, 4)));
}

TEST_CASE("exr: layers, one channel, vectors and several parts (built by the test)") {
    const auto value = [](float v) { return [v](int, int) { return float_bits(v); }; };
    TestPart part = rgb_part(4, 3, kFloat, kZip);
    part.channels.push_back({"diffuse.R", kFloat, value(2.0f)});
    part.channels.push_back({"diffuse.G", kFloat, value(3.0f)});
    part.channels.push_back({"diffuse.B", kFloat, value(4.0f)});
    part.channels.push_back({"depth.Z", kFloat, value(9.0f)});
    part.channels.push_back({"normal.X", kFloat, value(0.25f)});
    part.channels.push_back({"normal.Y", kFloat, value(0.5f)});
    part.channels.push_back({"normal.Z", kFloat, value(0.75f)});
    const Bytes file = build({part}).file;
    ExrInfo info;
    ExrReadOptions options;
    auto image = read(file, options, &info);
    REQUIRE(image.ok());
    check_pattern(*image, kFloat);
    CHECK(info.layers == std::vector<std::string>{"", "diffuse"});  // a normal's Y is not a picture
    options.layer = "diffuse";
    image = read(file, options);
    REQUIRE(image.ok());
    CHECK(image->at(1, 1)[0] == 2.0f);
    CHECK(image->at(1, 1)[2] == 4.0f);
    options.layer = "depth.Z";
    image = read(file, options);
    REQUIRE(image.ok());
    CHECK(image->at(0, 0)[1] == 9.0f);
    options.layer = "normal";
    image = read(file, options);
    REQUIRE(image.ok());
    CHECK(image->at(0, 0)[0] == 0.25f);
    CHECK(image->at(0, 0)[2] == 0.75f);
    options.layer = "difuse";
    image = read(file, options);
    REQUIRE_FALSE(image.ok());
    CHECK(image.error().hint.find("Did you mean 'diffuse'") != std::string::npos);

    // Only one layer with colour: it is read. Several and none of its own: the error names them.
    TestPart layered = rgb_part(2, 2, kFloat, kNone);
    layered.channels = {{"view.R", kFloat, value(5.0f)}, {"view.G", kFloat, value(6.0f)}};
    const auto only = read(build({layered}).file);
    REQUIRE(only.ok());
    CHECK(only->at(0, 0)[0] == 5.0f);
    CHECK(only->at(0, 0)[2] == 0.0f);
    layered.channels.push_back({"other.R", kFloat, value(1.0f)});
    const auto several = read(build({layered}).file);
    REQUIRE_FALSE(several.ok());
    CHECK(several.error().message.find("'view'") != std::string::npos);
    // Grey: Y alone.
    layered.channels = {{"Y", kFloat, value(7.0f)}};
    const auto grey = read(build({layered}).file);
    REQUIRE(grey.ok());
    CHECK(grey->at(0, 0)[2] == 7.0f);

    TestPart beauty = rgb_part(5, 4, kHalf, kZip);
    beauty.name = "beauty";
    TestPart shadow = rgb_part(5, 4, kHalf, kPiz);
    shadow.name = "shadow";
    for (TestChannel& c : shadow.channels) c.bits = [](int, int) { return 0x4000u; };  // 2.0
    BuildOptions multi;
    multi.multipart = true;
    for (const bool zero : {false, true}) {
        multi.zeroOffsets = zero;
        const Bytes two = build({beauty, shadow}, multi).file;
        ExrReadOptions pick;
        auto first = read(two, pick, &info);
        REQUIRE_MESSAGE(first.ok(), why(first));
        check_pattern(*first, kHalf);
        CHECK(info.otherParts == std::vector<std::string>{"shadow"});
        pick.layer = "shadow";
        auto second = read(two, pick, &info);
        REQUIRE(second.ok());
        CHECK(second->at(2, 2)[0] == 2.0f);
        CHECK(info.otherParts == std::vector<std::string>{"beauty"});
    }
}

TEST_CASE("exr: a vector needs X, Y and Z, and a layer with one channel is grey (built by the test)") {
    const auto value = [](float v) { return [v](int, int) { return float_bits(v); }; };
    TestPart part = rgb_part(2, 2, kFloat, kNone);
    ExrReadOptions options;
    ExrInfo info;

    // A grey picture that carries its depth: Y is the picture, Z is not the end of a vector.
    part.channels = {{"Y", kFloat, value(7.0f)}, {"Z", kFloat, value(9.0f)}};
    auto image = read(build({part}).file, options, &info);
    REQUIRE_MESSAGE(image.ok(), why(image));
    CHECK(image->at(0, 0)[0] == 7.0f);
    CHECK(image->at(0, 0)[2] == 7.0f);
    CHECK(info.layers == std::vector<std::string>{""});

    // A layer with one channel is grey, not a vector with one side.
    part.channels = {{"Y", kFloat, value(7.0f)}, {"depth.Z", kFloat, value(9.0f)}, {"mask.A", kFloat, value(0.5f)}};
    const Bytes file = build({part}).file;
    for (const auto& [layer, expected_value] : {std::pair{"depth", 9.0f}, std::pair{"mask", 0.5f}}) {
        options.layer = layer;
        image = read(file, options, &info);
        REQUIRE_MESSAGE(image.ok(), why(image));
        CHECK(image->channels == 3);
        for (int c = 0; c < 3; ++c) CHECK(image->at(1, 1)[c] == expected_value);
    }

    // X, Y and Z at the top and nothing else is no picture, and the error does not deny the Y it lists.
    part.channels = {{"X", kFloat, value(1.0f)}, {"Y", kFloat, value(2.0f)}, {"Z", kFloat, value(3.0f)}};
    options.layer.clear();
    image = read(build({part}).file, options);
    REQUIRE_FALSE(image.ok());
    CHECK(image.error().message.find("no Y outside an X, Y, Z vector") != std::string::npos);
}

TEST_CASE("exr: a header with a great many layer names is read in one pass (built by the test)") {
    // 64 parts of 1000 layers: comparing each name with each would take billions of string comparisons.
    constexpr int kParts = 64, kLayers = 1000;
    std::vector<TestPart> parts;
    std::vector<std::string> names{""};
    const auto value = [](float v) { return [v](int, int) { return float_bits(v); }; };
    for (int p = 0; p < kParts; ++p) {
        TestPart part = rgb_part(1, 1, kFloat, kNone);
        part.name = std::format("part{:02}", p);
        if (p != 0) part.channels.clear();
        for (int i = 0; i < kLayers; ++i) {
            names.push_back(std::format("layer{:06}", p * kLayers + i));
            part.channels.push_back({names.back() + ".Y", kFloat, value(float(p))});
        }
        parts.push_back(std::move(part));
    }
    BuildOptions multi;
    multi.multipart = true;
    const Bytes file = build(parts, multi).file;
    ExrInfo info;
    ExrReadOptions options;
    auto image = read(file, options, &info);
    REQUIRE_MESSAGE(image.ok(), why(image));
    check_pattern(*image, kFloat);
    CHECK((info.layers == names));  // every part's, the unnamed one first, in the order of the channels
    options.layer = names.back();
    image = read(file, options);
    REQUIRE_MESSAGE(image.ok(), why(image));
    CHECK(image->at(0, 0)[0] == float(kParts - 1));
    options.layer = "no_such_layer";
    image = read(file, options);
    REQUIRE_FALSE(image.ok());
    CHECK(image.error().hint.find("more)") != std::string::npos);
}

TEST_CASE("exr: other primaries are converted to Rec.709 (built by the test)") {
    TestPart part = rgb_part(2, 2, kFloat, kNone);
    for (TestChannel& c : part.channels) c.bits = [](int, int) { return float_bits(0.5f); };
    // The ACES AP1 primaries and its white.
    part.chromaticities = {0.713f, 0.293f, 0.165f, 0.830f, 0.128f, 0.044f, 0.32168f, 0.33767f};
    ExrInfo info;
    auto grey = read(build({part}).file, {}, &info);
    REQUIRE(grey.ok());
    CHECK(info.notes.size() == 1);
    // A grey stays that grey: the white points are adapted.
    for (int c = 0; c < 3; ++c) CHECK(grey->at(0, 0)[c] == doctest::Approx(0.5f).epsilon(0.001));
    for (TestChannel& c : part.channels)
        if (c.name != "G") c.bits = [](int, int) { return float_bits(0.0f); };
    const auto green = read(build({part}).file);
    REQUIRE(green.ok());
    CHECK(green->at(0, 0)[1] > 0.5f);  // a wider green is more than Rec.709's, and needs negative red and blue
    CHECK(green->at(0, 0)[0] < 0.0f);
    CHECK(green->at(0, 0)[2] < 0.0f);
    // Rec.709 written out converts nothing.
    part.chromaticities = {0.64f, 0.33f, 0.30f, 0.60f, 0.15f, 0.06f, 0.3127f, 0.3290f};
    const auto same = read(build({part}).file, {}, &info);
    REQUIRE(same.ok());
    CHECK(info.notes.empty());
    CHECK(same->at(0, 0)[1] == 0.5f);
}

TEST_CASE("exr: what is not read says what to save instead") {
    const auto message = [](TestPart part) {
        const auto image = read(build({std::move(part)}).file);
        REQUIRE_FALSE(image.ok());
        CHECK(image.error().hint.find(".hdr") != std::string::npos);
        return image.error().message;
    };
    CHECK(message(rgb_part(4, 4, kHalf, 6)).find("B44") != std::string::npos);
    CHECK(message(rgb_part(4, 4, kHalf, 8)).find("DWAA") != std::string::npos);
    CHECK(message(rgb_part(4, 4, kHalf, 13)).find("13") != std::string::npos);
    TestPart sub = rgb_part(4, 4, kHalf, kNone);
    sub.channels[0].xs = 2;
    const auto subsampled = read(build({sub}).file);
    REQUIRE_FALSE(subsampled.ok());
    CHECK(subsampled.error().message.find("subsampled") != std::string::npos);
    // A subsampled channel nobody reads is only counted.
    TestPart extra = rgb_part(8, 6, kHalf, kZip);
    extra.channels.push_back({"mask.Z", kHalf, pattern(1, kHalf), 2, 2});
    const auto skipped = read(build({extra}).file);
    REQUIRE_MESSAGE(skipped.ok(), why(skipped));
    check_pattern(*skipped, kHalf);

    Bytes deep = build({rgb_part(2, 2, kHalf, kNone)}).file;
    deep[5] = 0x08;  // the deep data flag
    const auto refused = read(deep);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("deep") != std::string::npos);
    const Bytes png = {0x89, 'P', 'N', 'G', 0, 0, 0, 0};
    CHECK_FALSE(read(png).ok());
    CHECK_FALSE(is_exr(png.data(), png.size()));
}

TEST_CASE("exr: cut, damaged and hostile files are errors, never a crash or a huge allocation") {
    std::vector<Bytes> files;
    for (const int compression : {kNone, kZip, kPiz, kPxr24}) {
        files.push_back(build({rgb_part(19, 35, kHalf, compression)}).file);
        TestPart tiled = rgb_part(19, 35, kFloat, compression);
        tiled.tileW = tiled.tileH = 8;
        files.push_back(build({tiled}).file);
    }
    files.push_back(*encode_exr(random_image(9, 9, 4, 3, 2.0f)));
    ExrWriteOptions rle;
    rle.compression = ExrCompression::Rle;
    files.push_back(*encode_exr(ImageF::create(40, 4, 3).value(), rle));
    for (const Bytes& file : files) {
        // Cut at every length.
        for (std::size_t n = 0; n < file.size(); ++n) {
            const Bytes cut(file.begin(), file.begin() + std::ptrdiff_t(n));
            const auto image = read(cut);
            CHECK_FALSE(image.ok());
        }
        // One byte changed: any answer but a crash, and the size stays within the budget.
        std::mt19937 rng(11);
        for (int i = 0; i < 1500; ++i) {
            Bytes changed = file;
            changed[rng() % changed.size()] = std::uint8_t(rng());
            ExrReadOptions options;
            options.maxBytes = 1 << 22;
            const auto image = read(changed, options);
            if (image.ok()) CHECK(image_float_bytes(image->width, image->height, image->channels) <= (1u << 22));
        }
    }
    // A few bytes that claim a huge picture are refused from the header.
    TestPart huge = rgb_part(2, 2, kFloat, kZip);
    Bytes claim = build({huge}).file;
    const std::string key = "displayWindow";
    const auto at = std::search(claim.begin(), claim.end(), key.begin(), key.end());
    REQUIRE(at != claim.end());
    const std::size_t value = std::size_t(at - claim.begin()) + key.size() + 1 + 6 + 4;  // name, "box2i", size
    claim[value + 9] = 0x3F;                                                             // x1 = 0x3F00
    claim[value + 13] = 0x3F;                                                            // y1
    const auto refused = read(claim);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("MB") != std::string::npos);
    ExrReadOptions small;
    small.maxBytes = 100;
    CHECK_FALSE(read(*encode_exr(ImageF::create(3, 3, 3).value()), small).ok());
    ImageF none;
    CHECK_FALSE(encode_exr(none).ok());
    ExrWriteOptions piz;
    piz.compression = ExrCompression::Piz;
    CHECK_FALSE(encode_exr(ImageF::create(2, 2, 3).value(), piz).ok());
}

TEST_CASE("exr: files go through the file layer, also under a folder with accents") {
    namespace stdfs = std::filesystem;
    struct RootGuard {
        stdfs::path oldRoot = fs::project_root();
        stdfs::path dir = fs::make_temp_dir("fa_test_exr").value();
        RootGuard() { fs::set_project_root(dir); }
        ~RootGuard() {
            fs::set_project_root(oldRoot);
            std::error_code ec;
            stdfs::remove_all(dir, ec);
        }
    } guard;
    const std::string rel = fs::path_to_utf8(stdfs::path(u8"assets/cañón niño/sky.EXR"));
    const ImageF image = random_image(8, 4, 3, 1, 4.0f);
    REQUIRE(save_exr(image, rel).ok());
    REQUIRE(stdfs::exists(guard.dir / stdfs::path(u8"assets/cañón niño/sky.EXR")));
    CHECK(load_exr(rel).ok());
    CHECK(load_float_picture(rel).ok());
    CHECK(is_float_picture_path(rel));
    CHECK(is_float_picture_path("a.hdr"));
    CHECK_FALSE(is_float_picture_path("a.png"));
    REQUIRE(fs::write_bytes("bad.exr", "\x76\x2f\x31\x01", 4).ok());
    const auto bad = load_exr("bad.exr");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("bad.exr") != std::string::npos);
    // The header is enough for the size.
    const auto file = encode_exr(image);
    const auto info = float_picture_info(file->data(), file->size());
    REQUIRE(info.ok());
    CHECK(info->width == 8);
    CHECK(info->height == 4);
}
