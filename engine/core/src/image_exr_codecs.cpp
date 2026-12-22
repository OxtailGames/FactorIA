// The chunk compressions of OpenEXR (RLE, ZIP, PXR24, PIZ) and the half float conversions. Layouts as the format's
// public description and its file behaviour define them; the code is the engine's own.
#include <algorithm>
#include <array>
#include <bit>
#include <cstring>
#include <string_view>

#include "fa/core/compress.h"
#include "image_exr_internal.h"

namespace fa::exr {

float half_to_float(std::uint16_t half) {
    const std::uint32_t sign = std::uint32_t(half & 0x8000u) << 16;
    std::uint32_t exponent = (half >> 10) & 31u;
    std::uint32_t mantissa = half & 0x3FFu;
    if (exponent == 0) {
        if (mantissa == 0) return std::bit_cast<float>(sign);
        // A subnormal half is a normal float: shift until the leading one is in place.
        exponent = 127 - 14;
        while ((mantissa & 0x400u) == 0) {
            mantissa <<= 1;
            --exponent;
        }
        return std::bit_cast<float>(sign | (exponent << 23) | ((mantissa & 0x3FFu) << 13));
    }
    if (exponent == 31) return std::bit_cast<float>(sign | 0x7F800000u | (mantissa << 13));
    return std::bit_cast<float>(sign | ((exponent + 112) << 23) | (mantissa << 13));
}

std::uint16_t float_to_half(float value) {
    std::uint32_t x = std::bit_cast<std::uint32_t>(value);
    const std::uint32_t sign = (x >> 16) & 0x8000u;
    x &= 0x7FFFFFFFu;
    if (x > 0x7F800000u) return 0;                               // NaN
    if (x >= 0x477FF000u) return std::uint16_t(sign | 0x7BFFu);  // 65520 and up: the largest half
    if (x < 0x33000000u) return std::uint16_t(sign);             // under 2^-25: zero
    if (x < 0x38800000u) {                                       // under 2^-14: a subnormal half (units of 2^-24)
        const std::uint32_t mantissa = (x & 0x7FFFFFu) | 0x800000u;
        const std::uint32_t shift = 126u - (x >> 23);  // 14..24
        const std::uint32_t half = 1u << (shift - 1);
        return std::uint16_t(sign | ((mantissa + half - 1 + ((mantissa >> shift) & 1u)) >> shift));
    }
    const std::uint32_t rebased = x - 0x38000000u;
    return std::uint16_t(sign | ((rebased + 0xFFFu + ((rebased >> 13) & 1u)) >> 13));
}

std::vector<std::uint8_t> predict(std::span<const std::uint8_t> raw) {
    std::vector<std::uint8_t> out(raw.size());
    const std::size_t half = (raw.size() + 1) / 2;
    for (std::size_t i = 0; i < raw.size(); ++i) out[(i & 1) ? half + i / 2 : i / 2] = raw[i];
    if (out.empty()) return out;
    std::uint8_t previous = out[0];
    for (std::size_t i = 1; i < out.size(); ++i) {
        const std::uint8_t value = out[i];
        out[i] = std::uint8_t(int(value) - int(previous) + 128 + 256);
        previous = value;
    }
    return out;
}

void unpredict(std::span<const std::uint8_t> filtered, std::span<std::uint8_t> out) {
    const std::size_t n = std::min(filtered.size(), out.size());
    if (n == 0) return;
    const std::size_t half = (n + 1) / 2;
    std::uint8_t value = filtered[0];
    out[0] = value;
    for (std::size_t i = 1; i < n; ++i) {
        value = std::uint8_t(int(value) + int(filtered[i]) - 128);
        out[i < half ? 2 * i : 2 * (i - half) + 1] = value;
    }
}

std::vector<std::uint8_t> rle_encode(std::span<const std::uint8_t> data) {
    constexpr std::size_t kMinRun = 3, kMaxRun = 127;
    std::vector<std::uint8_t> out;
    out.reserve(data.size() + data.size() / 64 + 16);
    std::size_t start = 0;
    while (start < data.size()) {
        std::size_t end = start + 1;
        while (end < data.size() && data[end] == data[start] && end - start - 1 < kMaxRun) ++end;
        if (end - start >= kMinRun) {
            out.push_back(std::uint8_t(end - start - 1));
            out.push_back(data[start]);
        } else {
            // A literal run: until three equal bytes start, or it is full.
            while (end < data.size() && end - start < kMaxRun &&
                   ((end + 1 >= data.size() || data[end] != data[end + 1]) ||
                    (end + 2 >= data.size() || data[end + 1] != data[end + 2])))
                ++end;
            out.push_back(std::uint8_t(256 - (end - start)));
            for (std::size_t i = start; i < end; ++i) out.push_back(data[i]);
        }
        start = end;
    }
    return out;
}

bool rle_decode(const std::uint8_t* data, std::size_t size, std::span<std::uint8_t> out, std::string& why) {
    std::vector<std::uint8_t> filtered(out.size());
    std::size_t in = 0, at = 0;
    while (in < size) {
        const int count = static_cast<std::int8_t>(data[in++]);
        const std::size_t length = count < 0 ? std::size_t(-count) : std::size_t(count) + 1;
        const std::size_t needed = count < 0 ? length : 1;
        if (needed > size - in) {
            why = "an RLE run goes past the end of the chunk";
            return false;
        }
        if (length > filtered.size() - at) {
            why = "the RLE data unpacks to more bytes than the chunk holds";
            return false;
        }
        if (count < 0)
            std::memcpy(filtered.data() + at, data + in, length);
        else
            std::memset(filtered.data() + at, data[in], length);
        in += needed;
        at += length;
    }
    if (at != filtered.size()) {
        why = "the RLE data unpacks to fewer bytes than the chunk holds";
        return false;
    }
    unpredict(filtered, out);
    return true;
}

namespace {

// The zlib stream of a chunk, which must unpack to exactly `expected` bytes.
bool inflate_exactly(const std::uint8_t* data, std::size_t size, std::size_t expected, std::string& bytes,
                     std::string& why) {
    ImportLimits limits;
    limits.maxDecompressedBytes = expected;
    auto unpacked = zlib_decompress(std::string_view(reinterpret_cast<const char*>(data), size), expected, limits);
    if (!unpacked) {
        why = "its zlib stream is damaged, cut short or bigger than the chunk";
        return false;
    }
    if (unpacked->size() != expected) {
        why = "its zlib stream unpacks to fewer bytes than the chunk holds";
        return false;
    }
    bytes = std::move(*unpacked);
    return true;
}

}  // namespace

bool zip_decode(const std::uint8_t* data, std::size_t size, std::span<std::uint8_t> out, std::string& why) {
    std::string filtered;
    if (!inflate_exactly(data, size, out.size(), filtered, why)) return false;
    unpredict(std::span(reinterpret_cast<const std::uint8_t*>(filtered.data()), filtered.size()), out);
    return true;
}

// PXR24: each line of each channel as byte planes (most significant first) of the differences between neighbouring
// values; a float keeps its top 24 bits.
bool pxr24_decode(const std::uint8_t* data, std::size_t size, const ChunkShape& shape, std::span<std::uint8_t> out,
                  std::string& why) {
    const auto planes_of = [](int type) -> std::size_t { return type == kUint ? 4 : type == kHalf ? 2 : 3; };
    std::size_t packed = 0;
    for (int line = 0; line < shape.lines; ++line)
        for (const ChunkChannel& c : shape.channels)
            if ((shape.firstY + line) % c.ySampling == 0) packed += std::size_t(c.nx) * planes_of(c.type);
    std::string bytes;
    if (!inflate_exactly(data, size, packed, bytes, why)) return false;
    const std::uint8_t* in = reinterpret_cast<const std::uint8_t*>(bytes.data());
    std::size_t at = 0;
    for (int line = 0; line < shape.lines; ++line) {
        for (const ChunkChannel& c : shape.channels) {
            if ((shape.firstY + line) % c.ySampling != 0) continue;
            const std::size_t n = std::size_t(c.nx), planes = planes_of(c.type), width = std::size_t(bytes_of(c.type));
            if (n * width > out.size() - at) {
                why = "the chunk is smaller than its channels";
                return false;
            }
            std::uint32_t value = 0;
            for (std::size_t x = 0; x < n; ++x) {
                std::uint32_t difference = 0;
                for (std::size_t p = 0; p < planes; ++p) difference = (difference << 8) | in[p * n + x];
                if (c.type == kFloat) difference <<= 8;
                value += difference;
                for (std::size_t b = 0; b < width; ++b) out[at++] = std::uint8_t(value >> (8 * b));
            }
            in += planes * n;
        }
    }
    return true;
}

// ---- PIZ: a lookup table that closes the gaps between the values present, a wavelet transform and Huffman coding ----
namespace {

constexpr int kSymbols = 65536 + 1;  // 16-bit values and the run-length symbol
constexpr int kMaxCodeLength = 58;
constexpr int kTableBits = 12;
constexpr std::size_t kBitmapBytes = 8192;

// Bits from the most significant end of each byte.
struct BitReader {
    const std::uint8_t* data;
    std::size_t size;
    std::size_t next = 0;
    std::uint64_t buffer = 0;
    int held = 0;

    void fill() {
        while (held <= 56 && next < size) {
            buffer = (buffer << 8) | data[next++];
            held += 8;
        }
    }
    // The next `count` (<= 32) bits without taking them; zeros past the end.
    std::uint32_t peek(int count) {
        fill();
        const std::uint64_t mask = (std::uint64_t(1) << count) - 1;
        const std::uint64_t bits = held >= count ? buffer >> (held - count) : buffer << (count - held);
        return std::uint32_t(bits & mask);
    }
    bool take(int count, std::uint32_t& out) {
        out = peek(count);
        return skip(count);
    }
    bool skip(int count) {
        if (count > held) return false;
        held -= count;
        return true;
    }
    std::size_t used_bits() const { return next * 8 - std::size_t(held); }
};

bool huffman_decode(const std::uint8_t* data, std::size_t size, std::span<std::uint16_t> out, std::string& why) {
    if (size < 20) {
        why = "the Huffman header is cut short";
        return false;
    }
    const std::uint32_t first = load_u32(data), last = load_u32(data + 4), bitCount = load_u32(data + 12);
    if (first >= std::uint32_t(kSymbols) || last >= std::uint32_t(kSymbols) || first > last) {
        why = "the Huffman table has an impossible symbol range";
        return false;
    }
    // The code lengths of the symbols first..last, 6 bits each, with two forms of runs of unused symbols.
    std::vector<std::uint8_t> lengths(std::size_t(last) + 1, 0);
    BitReader table{data + 20, size - 20};
    for (std::uint32_t symbol = first; symbol <= last; ++symbol) {
        std::uint32_t length = 0, run = 0;
        if (!table.take(6, length)) {
            why = "the Huffman table is cut short";
            return false;
        }
        if (length == 63) {
            if (!table.take(8, run)) {
                why = "the Huffman table is cut short";
                return false;
            }
            run += 6;
        } else if (length >= 59) {
            run = length - 59 + 2;
        } else {
            lengths[symbol] = std::uint8_t(length);
            continue;
        }
        if (run > last - symbol + 1) {
            why = "a run of the Huffman table goes past its last symbol";
            return false;
        }
        symbol += run - 1;
    }
    // Canonical codes: longer codes have the smaller values; within a length they follow the symbols.
    std::array<std::uint64_t, kMaxCodeLength + 1> count{}, base{};
    for (std::uint8_t length : lengths) ++count[length];
    count[0] = 0;
    std::uint64_t code = 0;
    for (int length = kMaxCodeLength; length >= 1; --length) {
        const std::size_t l = std::size_t(length);
        base[l] = code;
        if (code + count[l] > (std::uint64_t(1) << length)) {
            why = "the Huffman table is not a prefix code";
            return false;
        }
        code = (code + count[l]) >> 1;
    }
    std::array<std::uint32_t, kMaxCodeLength + 1> start{};
    std::uint32_t total = 0;
    for (int length = 1; length <= kMaxCodeLength; ++length) {
        start[std::size_t(length)] = total;
        total += std::uint32_t(count[std::size_t(length)]);
    }
    std::vector<std::uint32_t> sorted(total);
    std::array<std::uint32_t, kMaxCodeLength + 1> filled{};
    struct Entry {
        std::uint32_t symbol = 0;
        std::uint8_t length = 0;
    };
    std::vector<Entry> fast(std::size_t(1) << kTableBits);
    for (std::uint32_t symbol = first; symbol <= last; ++symbol) {
        const int length = lengths[symbol];
        if (length == 0) continue;
        const std::size_t l = std::size_t(length);
        const std::uint64_t own = base[l] + filled[l];
        sorted[start[l] + filled[l]++] = symbol;
        if (length <= kTableBits) {
            const std::size_t from = std::size_t(own) << (kTableBits - length);
            for (std::size_t i = from; i < from + (std::size_t(1) << (kTableBits - length)); ++i)
                fast[i] = {symbol, std::uint8_t(length)};
        }
    }
    const std::size_t dataStart = 20 + (table.used_bits() + 7) / 8;
    if (dataStart > size || bitCount > (size - dataStart) * std::uint64_t(8)) {
        why = "the Huffman data is cut short";
        return false;
    }
    BitReader bits{data + dataStart, (std::size_t(bitCount) + 7) / 8};
    std::size_t at = 0;
    while (at < out.size()) {
        std::uint32_t symbol = 0;
        const Entry entry = fast[bits.peek(kTableBits)];
        if (entry.length != 0) {
            symbol = entry.symbol;
            if (!bits.skip(entry.length)) break;
        } else {
            std::uint64_t read = 0;
            int length = 0;
            bool found = false;
            std::uint32_t bit = 0;
            while (!found && length < kMaxCodeLength && bits.take(1, bit)) {
                read = (read << 1) | bit;
                const std::size_t l = std::size_t(++length);
                if (read >= base[l] && read - base[l] < count[l]) {
                    symbol = sorted[start[l] + std::size_t(read - base[l])];
                    found = true;
                }
            }
            if (!found) break;
        }
        if (bits.used_bits() > bitCount) break;
        if (symbol == last) {  // the run-length symbol: the previous value again, `n` times
            std::uint32_t n = 0;
            if (!bits.take(8, n) || bits.used_bits() > bitCount || at == 0 || n > out.size() - at) {
                why = "a repeat in the Huffman data has no value to repeat or goes past the chunk";
                return false;
            }
            std::fill_n(out.begin() + std::ptrdiff_t(at), n, out[at - 1]);
            at += n;
        } else {
            out[at++] = std::uint16_t(symbol);
        }
    }
    if (at != out.size()) {
        why = "the Huffman data ends before the chunk is full";
        return false;
    }
    return true;
}

// One step of the inverse wavelet: (low, high) back into the two values. `narrow`: the values fit in 14 bits.
inline void unstep(bool narrow, std::uint16_t low, std::uint16_t high, std::uint16_t& a, std::uint16_t& b) {
    if (narrow) {
        const int l = static_cast<std::int16_t>(low), h = static_cast<std::int16_t>(high);
        const int first = l + (h & 1) + (h >> 1);
        a = static_cast<std::uint16_t>(first);
        b = static_cast<std::uint16_t>(first - h);
    } else {
        const int m = low, d = high;
        const int second = (m - (d >> 1)) & 0xFFFF;
        a = static_cast<std::uint16_t>((d + second - (1 << 15)) & 0xFFFF);
        b = static_cast<std::uint16_t>(second);
    }
}

// Undoes the 2D wavelet on an nx x ny grid whose columns are `ox` apart and whose rows are `oy` apart in `in`.
void wavelet_decode(std::uint16_t* in, std::ptrdiff_t nx, std::ptrdiff_t ox, std::ptrdiff_t ny, std::ptrdiff_t oy,
                    std::uint16_t maxValue) {
    const bool narrow = maxValue < (1 << 14);
    const std::ptrdiff_t n = std::min(nx, ny);
    std::ptrdiff_t p = 1;
    while (p <= n) p <<= 1;
    p >>= 1;
    std::ptrdiff_t p2 = p;
    p >>= 1;
    while (p >= 1) {
        const std::ptrdiff_t oy1 = oy * p, oy2 = oy * p2, ox1 = ox * p, ox2 = ox * p2;
        std::ptrdiff_t py = 0;
        const std::ptrdiff_t ey = oy * (ny - p2);
        for (; py <= ey; py += oy2) {
            std::ptrdiff_t px = py;
            const std::ptrdiff_t ex = py + ox * (nx - p2);
            for (; px <= ex; px += ox2) {
                const std::ptrdiff_t p01 = px + ox1, p10 = px + oy1, p11 = p10 + ox1;
                std::uint16_t i00, i01, i10, i11;
                unstep(narrow, in[px], in[p10], i00, i10);
                unstep(narrow, in[p01], in[p11], i01, i11);
                unstep(narrow, i00, i01, in[px], in[p01]);
                unstep(narrow, i10, i11, in[p10], in[p11]);
            }
            if (nx & p) {
                const std::ptrdiff_t p10 = px + oy1;
                std::uint16_t i00;
                unstep(narrow, in[px], in[p10], i00, in[p10]);
                in[px] = i00;
            }
        }
        if (ny & p) {
            std::ptrdiff_t px = py;
            const std::ptrdiff_t ex = py + ox * (nx - p2);
            for (; px <= ex; px += ox2) {
                const std::ptrdiff_t p01 = px + ox1;
                std::uint16_t i00;
                unstep(narrow, in[px], in[p01], i00, in[p01]);
                in[px] = i00;
            }
        }
        p2 = p;
        p >>= 1;
    }
}

}  // namespace

bool piz_decode(const std::uint8_t* data, std::size_t size, const ChunkShape& shape, std::span<std::uint8_t> out,
                std::string& why) {
    std::size_t at = 0;
    if (size < 4) {
        why = "the PIZ header is cut short";
        return false;
    }
    const std::size_t lowest = load_u16(data), highest = load_u16(data + 2);
    at = 4;
    if (highest >= kBitmapBytes) {
        why = "the PIZ value bitmap is larger than 8192 bytes";
        return false;
    }
    std::vector<std::uint8_t> bitmap(kBitmapBytes, 0);
    if (lowest <= highest) {
        const std::size_t length = highest - lowest + 1;
        if (length > size - at) {
            why = "the PIZ value bitmap is cut short";
            return false;
        }
        std::memcpy(bitmap.data() + lowest, data + at, length);
        at += length;
    }
    // The values present, in order: what the packed 0, 1, 2... stand for.
    std::vector<std::uint16_t> values(65536, 0);
    std::size_t present = 0;
    for (std::uint32_t v = 0; v < 65536; ++v)
        if (v == 0 || (bitmap[v >> 3] & (1u << (v & 7)))) values[present++] = std::uint16_t(v);
    const std::uint16_t maxValue = std::uint16_t(present - 1);
    if (size - at < 4) {
        why = "the PIZ data length is cut short";
        return false;
    }
    const std::uint32_t length = load_u32(data + at);
    at += 4;
    if (length > size - at) {
        why = "the PIZ data is longer than the chunk";
        return false;
    }
    std::vector<std::uint16_t> words(out.size() / 2);
    if (!huffman_decode(data + at, length, words, why)) return false;

    // The words hold one channel after the other (all its lines); a channel of 32-bit values is two interleaved
    // planes, the low half first.
    std::size_t start = 0;
    for (const ChunkChannel& c : shape.channels) {
        const std::ptrdiff_t wordsPerSample = bytes_of(c.type) / 2;
        const std::size_t total = std::size_t(c.nx) * std::size_t(c.ny) * std::size_t(wordsPerSample);
        if (total > words.size() - start) {
            why = "the chunk is smaller than its channels";
            return false;
        }
        if (c.nx > 0 && c.ny > 0)
            for (std::ptrdiff_t j = 0; j < wordsPerSample; ++j)
                wavelet_decode(words.data() + start + std::size_t(j), c.nx, wordsPerSample, c.ny,
                               std::ptrdiff_t(c.nx) * wordsPerSample, maxValue);
        start += total;
    }
    for (std::uint16_t& w : words) w = values[w];

    std::vector<std::size_t> cursor(shape.channels.size(), 0);
    std::size_t channelStart = 0;
    for (std::size_t i = 0; i < shape.channels.size(); ++i) {
        const ChunkChannel& c = shape.channels[i];
        cursor[i] = channelStart;
        channelStart += std::size_t(c.nx) * std::size_t(c.ny) * std::size_t(bytes_of(c.type) / 2);
    }
    std::size_t written = 0;
    for (int line = 0; line < shape.lines; ++line) {
        for (std::size_t i = 0; i < shape.channels.size(); ++i) {
            const ChunkChannel& c = shape.channels[i];
            if ((shape.firstY + line) % c.ySampling != 0) continue;
            const std::size_t n = std::size_t(c.nx) * std::size_t(bytes_of(c.type) / 2);
            if (n * 2 > out.size() - written || n > words.size() - cursor[i]) {
                why = "the chunk is smaller than its channels";
                return false;
            }
            for (std::size_t x = 0; x < n; ++x) {
                const std::uint16_t w = words[cursor[i] + x];
                out[written++] = std::uint8_t(w & 0xFF);
                out[written++] = std::uint8_t(w >> 8);
            }
            cursor[i] += n;
        }
    }
    return true;
}

}  // namespace fa::exr
