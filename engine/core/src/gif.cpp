// GIF reader and writer (fa/core/gif.h): our own LZW coder, frames composed the way a browser shows them.
#include "fa/core/gif.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <string>
#include <unordered_map>
#include <utility>

#include "fa/core/palette.h"

namespace fa {

namespace {

// ---- reading ------------------------------------------------------------------------------------------------------

struct PicRect {
    int x = 0, y = 0, w = 0, h = 0;
};

class Failure {
public:
    Failure(std::string_view file) : name_(file.empty() ? "the GIF" : std::string(file)) {}
    Error at(std::size_t offset, const std::string& what, const std::string& hint = {}) const {
        return make_error(std::format("{}: {} (at byte {}).", name_, what, offset),
                          hint.empty()
                              ? "The file is damaged or not a GIF: save it again from the program that made it, or "
                                "convert it to PNG frames."
                              : hint);
    }
    const std::string& name() const { return name_; }

private:
    std::string name_;
};

std::uint32_t le16(const std::uint8_t* p) { return std::uint32_t(p[0]) | (std::uint32_t(p[1]) << 8); }

// Appends the data sub-blocks that start at `pos` to `out` (when not null) and moves `pos` past the terminator. False when the
// file ends inside them.
bool read_sub_blocks(const std::uint8_t* d, std::size_t n, std::size_t& pos, std::vector<std::uint8_t>* out) {
    for (;;) {
        if (pos >= n) return false;
        const std::size_t len = d[pos++];
        if (len == 0) return true;
        if (n - pos < len) return false;
        if (out) out->insert(out->end(), d + pos, d + pos + len);
        pos += len;
    }
}

// The LZW stream `in` as up to `count` colour indices. False when the codes are not valid (`why` says which). A stream that
// ends before `count` pixels is not an error (browsers show what is there): `out` is shorter than `count`.
bool lzw_decode(const std::vector<std::uint8_t>& in, int minCode, std::size_t count, std::vector<std::uint8_t>& out,
                std::string& why) {
    out.clear();
    // A code of 12 bits stands for at most 4095 pixels, so a stream cannot unpack to more than this: a picture that declares
    // 65535 x 65535 pixels over a few bytes of data reserves nothing.
    out.reserve(std::min<std::size_t>(count, in.size() * 4096));
    const int clear = 1 << minCode, eoi = clear + 1;
    std::array<std::uint16_t, 4096> prefix{};
    std::array<std::uint8_t, 4096> suffix{};
    std::array<std::uint8_t, 4097> stack{};
    for (int i = 0; i < clear; ++i) suffix[std::size_t(i)] = std::uint8_t(i);
    int size = minCode + 1, next = eoi + 1, prev = -1;
    std::uint8_t first = 0;
    std::uint32_t bits = 0;
    int have = 0;
    std::size_t at = 0;
    while (out.size() < count) {
        while (have < size && at < in.size()) {
            bits |= std::uint32_t(in[at++]) << have;
            have += 8;
        }
        if (have < size) break;  // the data ended
        const int code = int(bits & ((1u << size) - 1));
        bits >>= size;
        have -= size;
        if (code == clear) {
            size = minCode + 1;
            next = eoi + 1;
            prev = -1;
            continue;
        }
        if (code == eoi) break;
        if (prev < 0) {
            if (code >= clear) {
                why = std::format("the first code after a clear is {}, but only colours 0..{} exist there", code,
                                  clear - 1);
                return false;
            }
            out.push_back(std::uint8_t(code));
            first = std::uint8_t(code);
            prev = code;
            continue;
        }
        if (code > next || (code == next && next >= 4096)) {
            why = std::format("code {} is not in the table yet (the table has {} entries)", code, next);
            return false;
        }
        int cur = code;
        std::size_t top = 0;
        if (code == next) {
            stack[top++] = first;
            cur = prev;
        }
        while (cur >= clear) {
            if (top >= stack.size() - 1) {
                why = "a code chain is longer than the table (a loop in the table)";
                return false;
            }
            stack[top++] = suffix[std::size_t(cur)];
            cur = prefix[std::size_t(cur)];
        }
        stack[top++] = std::uint8_t(cur);
        first = std::uint8_t(cur);
        while (top > 0 && out.size() < count) out.push_back(stack[--top]);
        if (next < 4096) {
            prefix[std::size_t(next)] = std::uint16_t(prev);
            suffix[std::size_t(next)] = first;
            ++next;
            if (next >= (1 << size) && size < 12) ++size;  // ">=": a minimum code size of 1 starts the table at 4
        }
        prev = code;
    }
    return true;
}

}  // namespace

Result<GifAnimation> decode_gif(const std::uint8_t* d, std::size_t n, const ImportLimits& limits,
                                std::string_view file) {
    const Failure fail(file);
    if (!d || n < 6) return fail.at(0, "the file is too short to be a GIF");
    if (std::memcmp(d, "GIF87a", 6) != 0 && std::memcmp(d, "GIF89a", 6) != 0)
        return fail.at(0, "the file does not start with GIF87a or GIF89a");
    if (n < 13) return fail.at(6, "the file ends inside the logical screen descriptor");
    const int width = int(le16(d + 6)), height = int(le16(d + 8));
    if (width < 1 || height < 1)
        return fail.at(6, std::format("the canvas is {} x {} pixels", width, height),
                       "A GIF canvas is at least 1 x 1: the file is damaged.");
    if (auto ok = check_image_size(limits, width, height, fail.name()); !ok.ok()) return ok.error();
    const int packed = d[10];
    std::size_t pos = 13;
    std::vector<std::array<std::uint8_t, 3>> globalTable;
    if (packed & 0x80) {
        const std::size_t count = std::size_t(2) << (packed & 7);
        if (n - pos < count * 3) return fail.at(pos, "the file ends inside the global colour table");
        for (std::size_t i = 0; i < count; ++i)
            globalTable.push_back({d[pos + i * 3], d[pos + i * 3 + 1], d[pos + i * 3 + 2]});
        pos += count * 3;
    }

    GifAnimation anim;
    anim.width = width;
    anim.height = height;
    anim.loopCount = -1;
    const std::size_t canvasPixels = std::size_t(width) * std::size_t(height);
    std::vector<std::uint8_t> canvas(canvasPixels * 4, 0), saved;
    // The graphic control of the next picture, and what to do with the last picture before the next one is drawn.
    int disposal = 0, delayCs = 0, transparent = -1;
    int lastDisposal = 0;
    PicRect lastRect;
    bool sawTrailer = false;
    std::vector<std::uint8_t> chunk, indices;

    while (pos < n) {
        const std::size_t blockAt = pos;
        const std::uint8_t kind = d[pos++];
        if (kind == 0x3B) {
            sawTrailer = true;
            break;
        }
        if (kind == 0x21) {  // an extension
            if (pos >= n) return fail.at(blockAt, "the file ends inside an extension");
            const std::uint8_t label = d[pos++];
            if (label == 0xF9) {  // graphic control: applies to the next picture
                if (pos >= n || n - pos < 1 + std::size_t(d[pos]))
                    return fail.at(blockAt, "the file ends inside a graphic control extension");
                const std::size_t len = d[pos];
                if (len >= 4) {
                    const int flags = d[pos + 1];
                    disposal = (flags >> 2) & 7;
                    delayCs = int(le16(d + pos + 2));
                    transparent = (flags & 1) ? int(d[pos + 4]) : -1;
                }
                ++pos;
                pos += len;
                if (!read_sub_blocks(d, n, pos, nullptr))
                    return fail.at(blockAt, "the file ends inside a graphic control extension");
            } else if (label == 0xFF) {  // application: NETSCAPE2.0 holds the loop count
                std::vector<std::uint8_t> body;
                if (pos >= n || n - pos < 1 + std::size_t(d[pos]))
                    return fail.at(blockAt, "the file ends inside an application extension");
                const std::size_t idLen = d[pos];
                const bool netscape = idLen == 11 && std::memcmp(d + pos + 1, "NETSCAPE2.0", 11) == 0;
                pos += 1 + idLen;
                if (!read_sub_blocks(d, n, pos, &body))
                    return fail.at(blockAt, "the file ends inside an application extension");
                if (netscape && body.size() >= 3 && body[0] == 1) anim.loopCount = int(le16(body.data() + 1));
            } else if (!read_sub_blocks(d, n, pos, nullptr)) {  // comment, plain text, anything else: skipped
                return fail.at(blockAt, "the file ends inside an extension");
            }
            continue;
        }
        if (kind != 0x2C)
            return fail.at(
                blockAt, std::format("unknown block type 0x{:02X}", int(kind)),
                "Only extensions (0x21), pictures (0x2C) and the trailer (0x3B) can follow the colour table: the file "
                "is damaged.");
        // ---- a picture ----
        if (n - pos < 9) return fail.at(blockAt, "the file ends inside a picture descriptor");
        PicRect r{int(le16(d + pos)), int(le16(d + pos + 2)), int(le16(d + pos + 4)), int(le16(d + pos + 6))};
        const int ipacked = d[pos + 8];
        pos += 9;
        if (r.w < 1 || r.h < 1)
            return fail.at(blockAt, std::format("a picture of {} x {} pixels", r.w, r.h),
                           "The file is damaged: a picture is at least 1 x 1.");
        // Browsers draw the part of a picture that lies inside the canvas and ignore the rest.
        const int clipW = std::max(0, std::min(r.w, width - r.x)), clipH = std::max(0, std::min(r.h, height - r.y));
        if ((clipW < r.w || clipH < r.h) && anim.warnings.size() < kMaxGifWarnings)
            anim.warnings.push_back(std::format(
                "{}: picture {} of {} x {} pixels at ({}, {}) does not fit the {} x {} canvas; only the part inside is "
                "drawn, as browsers do.",
                fail.name(), anim.frames.size(), r.w, r.h, r.x, r.y, width, height));
        if (auto ok = check_import_limit(limits, ImportLimit::ImagePixels, std::uint64_t(r.w) * std::uint64_t(r.h),
                                         fail.name(), std::format("a picture of {} x {} pixels", r.w, r.h));
            !ok.ok())
            return ok.error();
        if (anim.frames.size() >= kMaxGifFrames)
            return fail.at(blockAt, std::format("more than {} pictures", kMaxGifFrames),
                           "Cut the animation to fewer frames (it becomes one sprite sheet).");
        if (auto ok = check_import_limit(
                limits, ImportLimit::ImagePixels, std::uint64_t(canvasPixels) * (anim.frames.size() + 1), fail.name(),
                std::format("{} frames of {} x {} pixels", anim.frames.size() + 1, width, height));
            !ok.ok())
            return ok.error();
        std::vector<std::array<std::uint8_t, 3>> localTable;
        if (ipacked & 0x80) {
            const std::size_t count = std::size_t(2) << (ipacked & 7);
            if (n - pos < count * 3) return fail.at(pos, "the file ends inside a local colour table");
            for (std::size_t i = 0; i < count; ++i)
                localTable.push_back({d[pos + i * 3], d[pos + i * 3 + 1], d[pos + i * 3 + 2]});
            pos += count * 3;
        }
        const auto& table = (ipacked & 0x80) ? localTable : globalTable;
        if (table.empty()) return fail.at(blockAt, "a picture has no colour table (neither a local nor a global one)");
        if (pos >= n) return fail.at(pos, "the file ends before the picture data");
        const int minCode = d[pos++];
        if (minCode < 1 || minCode > 8)
            return fail.at(pos - 1, std::format("the LZW minimum code size is {}, it must be 1..8", minCode));
        const std::size_t dataAt = pos;
        chunk.clear();
        if (!read_sub_blocks(d, n, pos, &chunk)) return fail.at(dataAt, "the file ends inside the picture data");
        // Interlaced pictures store the rows in four passes: rowOf[stored row] = row of the picture.
        const bool interlaced = (ipacked & 0x40) != 0;
        std::vector<int> rowOf(std::size_t(r.h));
        if (interlaced) {
            int row = 0;
            for (const auto& [start, step] : {std::pair{0, 8}, std::pair{4, 8}, std::pair{2, 4}, std::pair{1, 2}})
                for (int y = start; y < r.h; y += step) rowOf[std::size_t(row++)] = y;
        } else {
            for (int y = 0; y < r.h; ++y) rowOf[std::size_t(y)] = y;
        }
        // Only the stored rows that land inside the canvas are decoded (the last one of them ends the work): a picture that
        // is mostly outside the canvas costs what its visible part costs, whatever the stream would expand to.
        std::size_t storedRows = 0;
        for (int sy = 0; sy < r.h; ++sy)
            if (clipW > 0 && rowOf[std::size_t(sy)] < clipH) storedRows = std::size_t(sy) + 1;
        const std::size_t declared = std::size_t(r.w) * std::size_t(r.h);
        const std::size_t needed = std::size_t(r.w) * storedRows;
        std::string why;
        if (!lzw_decode(chunk, minCode, needed, indices, why))
            return fail.at(dataAt, "the picture data is damaged: " + why);
        if (indices.size() < needed && anim.warnings.size() < kMaxGifWarnings)
            anim.warnings.push_back(std::format("{}: the data of picture {} ends after {} of {} pixels; the rest is "
                                                "left as it was, as browsers show it.",
                                                fail.name(), anim.frames.size(), indices.size(), declared));

        // The last picture is disposed of before this one is drawn.
        if (!anim.frames.empty()) {
            if (lastDisposal == 2) {
                for (int y = lastRect.y; y < lastRect.y + lastRect.h; ++y)
                    std::memset(&canvas[(std::size_t(y) * std::size_t(width) + std::size_t(lastRect.x)) * 4], 0,
                                std::size_t(lastRect.w) * 4);
            } else if (lastDisposal == 3 && saved.size() == canvas.size()) {
                canvas = saved;
            }
        }
        if (disposal == 3) saved = canvas;
        for (int sy = 0; sy < r.h; ++sy) {
            if (std::size_t(sy) * std::size_t(r.w) >= indices.size())
                break;  // the data ended: the rows below are not drawn
            const int y = r.y + rowOf[std::size_t(sy)];
            if (y >= height) continue;  // outside the canvas: never decoded
            for (int x = 0; x < clipW; ++x) {
                const std::size_t at = std::size_t(sy) * std::size_t(r.w) + std::size_t(x);
                if (at >= indices.size()) break;
                const int idx = indices[at];
                if (idx == transparent) continue;
                std::uint8_t* p = &canvas[(std::size_t(y) * std::size_t(width) + std::size_t(r.x + x)) * 4];
                if (std::size_t(idx) < table.size()) {
                    p[0] = table[std::size_t(idx)][0];
                    p[1] = table[std::size_t(idx)][1];
                    p[2] = table[std::size_t(idx)][2];
                } else {
                    p[0] = p[1] = p[2] = 0;  // an index past the table: black, as the browsers draw it
                }
                p[3] = 255;
            }
        }
        Image frame;
        frame.width = width;
        frame.height = height;
        frame.rgba = canvas;
        anim.frames.push_back(std::move(frame));
        anim.delaysMs.push_back(delayCs * 10);
        lastDisposal = disposal;
        lastRect = PicRect{r.x, r.y, clipW, clipH};
        disposal = 0;
        delayCs = 0;
        transparent = -1;
    }
    if (anim.frames.empty())
        return fail.at(sawTrailer ? pos - 1 : n, "the file holds no picture",
                       "A GIF needs at least one picture block: the file is damaged or was cut short.");
    return anim;
}

// ---- writing ------------------------------------------------------------------------------------------------------

namespace {

// Packed colour of a pixel for the planning: 0 = transparent, otherwise 0xFF000000 | b << 16 | g << 8 | r.
constexpr std::uint32_t pack(std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    return 0xFF000000u | (std::uint32_t(b) << 16) | (std::uint32_t(g) << 8) | r;
}

class BitWriter {
public:
    void put(int code, int size) {
        bits_ |= std::uint32_t(code) << have_;
        have_ += size;
        while (have_ >= 8) {
            bytes_.push_back(std::uint8_t(bits_ & 255));
            bits_ >>= 8;
            have_ -= 8;
        }
    }
    std::vector<std::uint8_t> finish() {
        if (have_ > 0) bytes_.push_back(std::uint8_t(bits_ & 255));
        bits_ = 0;
        have_ = 0;
        return std::move(bytes_);
    }

private:
    std::vector<std::uint8_t> bytes_;
    std::uint32_t bits_ = 0;
    int have_ = 0;
};

// LZW with the variable code size of GIF; the table is cleared when it is full, so every decoder copes.
std::vector<std::uint8_t> lzw_encode(const std::vector<std::uint8_t>& idx, int minCode) {
    const int clear = 1 << minCode, eoi = clear + 1;
    constexpr int kSlots = 16384;
    struct Slot {
        std::int32_t key = -1;
        std::uint16_t code = 0;
    };
    std::vector<Slot> table(kSlots);
    BitWriter out;
    int size = minCode + 1, next = eoi + 1;
    auto reset = [&] {
        std::fill(table.begin(), table.end(), Slot{});
        size = minCode + 1;
        next = eoi + 1;
    };
    out.put(clear, size);
    if (idx.empty()) {
        out.put(eoi, size);
        return out.finish();
    }
    int prefix = idx[0];
    for (std::size_t i = 1; i < idx.size(); ++i) {
        const int c = idx[i];
        const std::int32_t key = (prefix << 8) | c;
        std::size_t slot = (std::uint32_t(key) * 2654435761u) >> 18;  // 14 bits
        bool found = false;
        while (table[slot].key >= 0) {
            if (table[slot].key == key) {
                found = true;
                break;
            }
            slot = (slot + 1) & (kSlots - 1);
        }
        if (found) {
            prefix = table[slot].code;
            continue;
        }
        out.put(prefix, size);
        table[slot] = {key, std::uint16_t(next)};
        const int added = next++;
        if (added == (1 << size)) ++size;
        if (next == 4096) {  // full: tell the decoder to start again
            out.put(clear, size);
            reset();
        }
        prefix = c;
    }
    out.put(prefix, size);
    // The decoder adds a table entry for that last code and widens its codes one step before this encoder does: the end code
    // is read with the wider size, which a strict reader needs the bits of.
    if (next == (1 << size) && size < 12) ++size;
    out.put(eoi, size);
    return out.finish();
}

void put16(std::vector<std::uint8_t>& out, int v) {
    out.push_back(std::uint8_t(v & 255));
    out.push_back(std::uint8_t((v >> 8) & 255));
}

int bits_for(std::size_t entries) {  // colour table field: 2^bits entries, at least 2
    int bits = 1;
    while ((std::size_t(1) << bits) < entries) ++bits;
    return bits;
}

void put_table(std::vector<std::uint8_t>& out, const Palette& pal, int bits) {
    const std::size_t total = std::size_t(1) << bits;
    for (std::size_t i = 0; i < total; ++i) {
        const PaletteColor c = i < pal.colors.size() ? pal.colors[i] : PaletteColor{0, 0, 0, 255};
        out.push_back(c.r);
        out.push_back(c.g);
        out.push_back(c.b);
    }
}

// The colours of `sample` (opaque packed colours) as a palette of at most `maxColours`.
Palette palette_of(const std::vector<std::uint32_t>& sample, int maxColours) {
    if (sample.empty()) return {};
    Image img;
    img.width = int(std::min<std::size_t>(sample.size(), 4096));
    img.height = int((sample.size() + std::size_t(img.width) - 1) / std::size_t(img.width));
    img.rgba.assign(std::size_t(img.width) * std::size_t(img.height) * 4, 0);
    for (std::size_t i = 0; i < sample.size(); ++i) {
        img.rgba[i * 4 + 0] = std::uint8_t(sample[i] & 255);
        img.rgba[i * 4 + 1] = std::uint8_t((sample[i] >> 8) & 255);
        img.rgba[i * 4 + 2] = std::uint8_t((sample[i] >> 16) & 255);
        img.rgba[i * 4 + 3] = 255;
    }
    return quantize_colours(img, maxColours);
}

// Maps colours to their nearest palette entry, remembering each answer.
class ColourMap {
public:
    explicit ColourMap(const Palette& pal) : pal_(pal), matcher_(pal) {}
    int index(std::uint32_t colour) {
        auto it = cache_.find(colour);
        if (it != cache_.end()) return it->second;
        const int idx = matcher_.nearest(std::uint8_t(colour & 255), std::uint8_t((colour >> 8) & 255),
                                         std::uint8_t((colour >> 16) & 255));
        cache_.emplace(colour, idx);
        return idx;
    }
    std::uint32_t colour(int index) const {
        const PaletteColor& c = pal_.colors[std::size_t(index)];
        return pack(c.r, c.g, c.b);
    }

private:
    const Palette& pal_;
    PaletteMatcher matcher_;
    std::unordered_map<std::uint32_t, int> cache_;
};

}  // namespace

Result<std::vector<std::uint8_t>> encode_gif(const GifAnimation& anim, const GifEncodeOptions& opt) {
    const std::size_t n = anim.frames.size();
    if (n == 0)
        return make_error("encode_gif: the animation has no frames.",
                          "Give it at least one frame (GifAnimation::frames).");
    if (n > kMaxGifFrames)
        return make_error(
            std::format("encode_gif: {} frames is more than the {} a GIF is written with.", n, kMaxGifFrames),
            "Use fewer frames (drop every other one, or cut the clip).");
    if (anim.width < 1 || anim.height < 1 || anim.width > 65535 || anim.height > 65535)
        return make_error(std::format("encode_gif: the canvas is {} x {} pixels; a GIF is 1..65535 on each side.",
                                      anim.width, anim.height),
                          "Scale the frames down (a GIF is a small picture format).");
    if (anim.delaysMs.size() != n)
        return make_error(std::format("encode_gif: {} delays for {} frames.", anim.delaysMs.size(), n),
                          "Give one delay in milliseconds per frame (GifAnimation::delaysMs).");
    const std::size_t w = std::size_t(anim.width), h = std::size_t(anim.height), pixels = w * h;
    if (pixels * n > kMaxImagePixels)
        return make_error(
            std::format("encode_gif: {} frames of {} x {} pixels are more than the {} pixels one animation may hold.",
                        n, anim.width, anim.height, kMaxImagePixels),
            "Use fewer or smaller frames.");
    for (std::size_t i = 0; i < n; ++i) {
        const Image& f = anim.frames[i];
        if (f.width != anim.width || f.height != anim.height || f.rgba.size() != pixels * 4)
            return make_error(std::format("encode_gif: frame {} is {} x {} pixels, the canvas is {} x {}.", i, f.width,
                                          f.height, anim.width, anim.height),
                              "Every frame must have the size of the canvas: pad or crop the frames first.");
    }

    // ---- the frames as packed colours: 0 transparent, else opaque ----
    std::vector<std::vector<std::uint32_t>> tgt(n, std::vector<std::uint32_t>(pixels));
    bool anyTransparent = false;
    for (std::size_t i = 0; i < n; ++i) {
        const std::uint8_t* src = anim.frames[i].rgba.data();
        for (std::size_t p = 0; p < pixels; ++p, src += 4) {
            if (opt.transparent && src[3] < 128) {
                tgt[i][p] = 0;
                anyTransparent = true;
            } else {
                tgt[i][p] = pack(src[0], src[1], src[2]);
            }
        }
    }
    // A frame past the first leaves unchanged pixels to the one before: it needs the transparent index in every table.
    const bool reserve = n > 1 || anyTransparent;
    const int maxGlobal = reserve ? 255 : 256;

    Palette globalPal;
    int globalBits = 0;
    if (opt.palette == GifPalette::Global) {
        std::vector<std::uint32_t> sample;
        for (const auto& f : tgt)
            for (std::uint32_t c : f)
                if (c != 0) sample.push_back(c);
        globalPal = palette_of(sample, maxGlobal);
        if (!globalPal.empty()) {
            ColourMap map(globalPal);
            for (auto& f : tgt)
                for (std::uint32_t& c : f)
                    if (c != 0) c = map.colour(map.index(c));
        }
        globalBits = bits_for(globalPal.size() + (reserve ? 1 : 0));
    }
    std::unordered_map<std::uint32_t, int> globalIndex;
    for (std::size_t i = 0; i < globalPal.colors.size(); ++i)
        globalIndex.emplace(pack(globalPal.colors[i].r, globalPal.colors[i].g, globalPal.colors[i].b), int(i));

    // A frame needs the frame before disposed of when a pixel turns from opaque to transparent.
    std::vector<bool> needClear(n, false);
    for (std::size_t i = 1; i < n; ++i)
        for (std::size_t p = 0; p < pixels; ++p)
            if (tgt[i - 1][p] != 0 && tgt[i][p] == 0) {
                needClear[i] = true;
                break;
            }

    std::vector<std::uint8_t> out;
    out.insert(out.end(), {'G', 'I', 'F', '8', '9', 'a'});
    put16(out, anim.width);
    put16(out, anim.height);
    if (opt.palette == GifPalette::Global) {
        out.push_back(std::uint8_t(0x80 | (7 << 4) | (globalBits - 1)));
        out.push_back(0);
        out.push_back(0);
        put_table(out, globalPal, globalBits);
    } else {
        out.insert(out.end(), {0x70, 0, 0});
    }
    if (opt.loop >= 0) {
        out.insert(out.end(), {0x21, 0xFF, 0x0B, 'N', 'E', 'T', 'S', 'C', 'A', 'P', 'E', '2', '.', '0', 0x03, 0x01});
        put16(out, std::min(opt.loop, 65535));
        out.push_back(0);
    }

    std::vector<std::uint8_t> indices;
    for (std::size_t i = 0; i < n; ++i) {
        const std::vector<std::uint32_t>* before = (i == 0 || needClear[i]) ? nullptr : &tgt[i - 1];
        auto old_at = [&](std::size_t p) -> std::uint32_t { return before ? (*before)[p] : 0u; };
        auto grow = [&](std::size_t p, int& x0, int& y0, int& x1, int& y1) {
            const int x = int(p % w), y = int(p / w);
            x0 = std::min(x0, x);
            y0 = std::min(y0, y);
            x1 = std::max(x1, x);
            y1 = std::max(y1, y);
        };
        int x0 = anim.width, y0 = anim.height, x1 = -1, y1 = -1;
        for (std::size_t p = 0; p < pixels; ++p)
            if (tgt[i][p] != 0 && tgt[i][p] != old_at(p)) grow(p, x0, y0, x1, y1);
        const bool disposeNext = i + 1 < n && needClear[i + 1];
        if (disposeNext)  // the next frame starts from a bare canvas: this one's disposal must wipe everything it shows
            for (std::size_t p = 0; p < pixels; ++p)
                if (tgt[i][p] != 0) grow(p, x0, y0, x1, y1);
        if (x1 < 0) x0 = y0 = x1 = y1 = 0;
        const int rw = x1 - x0 + 1, rh = y1 - y0 + 1;

        // Which pixels of the rectangle this frame writes; the others show what is below.
        std::vector<std::uint8_t> written(std::size_t(rw) * std::size_t(rh), 0);
        bool anyUnwritten = false;
        std::vector<std::uint32_t> sample;
        for (int y = 0; y < rh; ++y)
            for (int x = 0; x < rw; ++x) {
                const std::size_t p = std::size_t(y0 + y) * w + std::size_t(x0 + x);
                const bool wr = tgt[i][p] != 0 && tgt[i][p] != old_at(p);
                written[std::size_t(y) * std::size_t(rw) + std::size_t(x)] = wr ? 1 : 0;
                if (!wr)
                    anyUnwritten = true;
                else if (opt.palette == GifPalette::PerFrame)
                    sample.push_back(tgt[i][p]);
            }

        Palette localPal;
        int bits = globalBits;
        int tIndex = int(globalPal.size());
        std::unordered_map<std::uint32_t, int> localIndex;
        const std::unordered_map<std::uint32_t, int>* lookup = &globalIndex;
        if (opt.palette == GifPalette::PerFrame) {
            localPal = palette_of(sample, anyUnwritten ? 255 : 256);
            tIndex = int(localPal.size());
            bits = bits_for(localPal.size() + (anyUnwritten ? 1 : 0));
            if (!localPal.empty()) {
                ColourMap map(localPal);
                for (int y = 0; y < rh; ++y)
                    for (int x = 0; x < rw; ++x)
                        if (written[std::size_t(y) * std::size_t(rw) + std::size_t(x)]) {
                            std::uint32_t& c = tgt[i][std::size_t(y0 + y) * w + std::size_t(x0 + x)];
                            const int idx = map.index(c);
                            c = map.colour(idx);  // what the viewer shows from now on
                            localIndex.emplace(c, idx);
                        }
            }
            lookup = &localIndex;
        }

        indices.assign(std::size_t(rw) * std::size_t(rh), std::uint8_t(tIndex));
        for (int y = 0; y < rh; ++y)
            for (int x = 0; x < rw; ++x) {
                const std::size_t q = std::size_t(y) * std::size_t(rw) + std::size_t(x);
                if (written[q])
                    indices[q] = std::uint8_t(lookup->at(tgt[i][std::size_t(y0 + y) * w + std::size_t(x0 + x)]));
            }

        const int disposal = (i + 1 == n || disposeNext) ? 2 : 1;
        const int cs = std::clamp(int(std::lround(anim.delaysMs[i] / 10.0)), 0, 65535);
        out.insert(out.end(), {0x21, 0xF9, 0x04, std::uint8_t((disposal << 2) | (anyUnwritten ? 1 : 0))});
        put16(out, cs);
        out.push_back(std::uint8_t(anyUnwritten ? tIndex : 0));
        out.push_back(0);
        out.push_back(0x2C);
        put16(out, x0);
        put16(out, y0);
        put16(out, rw);
        put16(out, rh);
        if (opt.palette == GifPalette::PerFrame) {
            out.push_back(std::uint8_t(0x80 | (bits - 1)));
            put_table(out, localPal, bits);
        } else {
            out.push_back(0);
        }
        const int minCode = std::max(2, bits);
        out.push_back(std::uint8_t(minCode));
        const std::vector<std::uint8_t> packed = lzw_encode(indices, minCode);
        for (std::size_t at = 0; at < packed.size(); at += 255) {
            const std::size_t len = std::min<std::size_t>(255, packed.size() - at);
            out.push_back(std::uint8_t(len));
            out.insert(out.end(), packed.begin() + std::ptrdiff_t(at), packed.begin() + std::ptrdiff_t(at + len));
        }
        out.push_back(0);
    }
    out.push_back(0x3B);
    return out;
}

}  // namespace fa
