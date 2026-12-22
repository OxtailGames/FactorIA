// A zlib (RFC 1950) / deflate (RFC 1951) decoder that stops at an output size the caller gives, for streams nobody can
// trust (fa/core/compress.h, zlib_decompress and deflate_decompress). stb_image's inflater grows its buffer for as long as the stream
// goes on (up to 2 GB), so a 1 MB stream of zeros asks for a gigabyte before anything can say no; this one never writes
// past the cap and never reads past the input. The Adler-32 trailer is not checked (stb's reader did not either).
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <vector>

#include "compress_internal.h"

namespace fa::codec {

namespace {

constexpr int kMaxBits = 15;

// A canonical Huffman code as one lookup table indexed by the next `bits` input bits (deflate packs codes from their first
// bit, so the table is indexed by the bit-reversed code). An entry is (symbol << 4) | length, 0 where no code lies.
struct Huffman {
    std::vector<std::uint16_t> table;
    int bits = 0;

    // False for an over-subscribed set of lengths. An incomplete set is allowed: its unused entries refuse when read.
    bool build(const std::uint8_t* lengths, int count) {
        std::array<int, kMaxBits + 1> counts{};
        for (int i = 0; i < count; ++i) ++counts[lengths[i]];
        counts[0] = 0;
        int left = 1, longest = 0;
        for (int len = 1; len <= kMaxBits; ++len) {
            left = (left << 1) - counts[len];
            if (left < 0) return false;
            if (counts[len]) longest = len;
        }
        bits = std::max(longest, 1);
        table.assign(std::size_t(1) << bits, 0);
        std::array<int, kMaxBits + 2> next{};
        for (int len = 1; len <= kMaxBits; ++len) next[len + 1] = (next[len] + counts[len]) << 1;
        for (int sym = 0; sym < count; ++sym) {
            const int len = lengths[sym];
            if (len == 0) continue;
            int code = next[len]++, rev = 0;
            for (int i = 0; i < len; ++i, code >>= 1) rev = (rev << 1) | (code & 1);
            for (std::size_t at = std::size_t(rev); at < table.size(); at += std::size_t(1) << len)
                table[at] = static_cast<std::uint16_t>((sym << 4) | len);
        }
        return true;
    }
};

struct Reader {
    const std::uint8_t* in;
    std::size_t size;
    std::size_t pos = 0;
    std::uint64_t buf = 0;
    int have = 0;  // bits in buf

    void refill() {
        while (have <= 56 && pos < size) {
            buf |= std::uint64_t(in[pos++]) << have;
            have += 8;
        }
    }
    // False when the input ends first.
    bool take(int n, std::uint32_t& value) {
        refill();
        if (n > have) return false;
        value = static_cast<std::uint32_t>(buf & ((std::uint64_t(1) << n) - 1));
        buf >>= n;
        have -= n;
        return true;
    }
    // The symbol of the next code, or -1 for a code that is not in the table or an input that ends inside it.
    int symbol(const Huffman& h) {
        refill();
        const std::uint16_t entry = h.table[static_cast<std::size_t>(buf & ((std::uint64_t(1) << h.bits) - 1))];
        const int len = static_cast<int>(entry & 15);
        if (len == 0 || len > have) return -1;
        buf >>= len;
        have -= len;
        return static_cast<int>(entry >> 4);
    }
};

constexpr std::uint16_t kLengthBase[29] = {3,  4,  5,  6,  7,  8,  9,  10, 11,  13,  15,  17,  19,  23, 27,
                                           31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258};
constexpr std::uint8_t kLengthExtra[29] = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2,
                                           2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0};
constexpr std::uint16_t kDistBase[30] = {1,    2,    3,    4,    5,    7,    9,    13,    17,    25,
                                         33,   49,   65,   97,   129,  193,  257,  385,   513,   769,
                                         1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577};
constexpr std::uint8_t kDistExtra[30] = {0, 0, 0, 0, 1, 1, 2, 2,  3,  3,  4,  4,  5,  5,  6,
                                         6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13};

// The literals, lengths and distances of one block.
InflateStatus inflate_block(Reader& r, const Huffman& lit, const Huffman& dist, std::uint64_t cap, std::string& out) {
    for (;;) {
        const int sym = r.symbol(lit);
        if (sym < 0) return InflateStatus::Damaged;
        if (sym < 256) {
            if (out.size() >= cap) return InflateStatus::OverCap;
            out.push_back(static_cast<char>(sym));
            continue;
        }
        if (sym == 256) return InflateStatus::Ok;
        if (sym > 285) return InflateStatus::Damaged;
        std::uint32_t extra = 0;
        if (!r.take(kLengthExtra[sym - 257], extra)) return InflateStatus::Damaged;
        const std::size_t length = kLengthBase[sym - 257] + extra;
        const int ds = r.symbol(dist);
        if (ds < 0 || ds > 29) return InflateStatus::Damaged;
        if (!r.take(kDistExtra[ds], extra)) return InflateStatus::Damaged;
        const std::size_t distance = kDistBase[ds] + extra;
        if (distance > out.size()) return InflateStatus::Damaged;
        if (length > cap - out.size()) return InflateStatus::OverCap;  // out.size() <= cap always
        const std::size_t from = out.size() - distance;
        out.resize(out.size() + length);
        char* base = out.data();
        for (std::size_t i = 0, to = from + distance; i < length; ++i) base[to + i] = base[from + i];
    }
}

// The deflate blocks the reader stands at, up to the last one, appended to the empty `out`.
InflateStatus inflate_blocks(Reader& r, std::uint64_t cap, std::size_t sizeHint, std::string& out) {
    out.reserve(static_cast<std::size_t>(std::min<std::uint64_t>(cap, sizeHint)));

    static const Huffman fixedLit = [] {
        std::uint8_t lens[288];
        for (int i = 0; i < 288; ++i) lens[i] = static_cast<std::uint8_t>(i < 144 ? 8 : i < 256 ? 9 : i < 280 ? 7 : 8);
        Huffman h;
        h.build(lens, 288);
        return h;
    }();
    static const Huffman fixedDist = [] {
        std::uint8_t lens[30];
        std::fill(lens, lens + 30, static_cast<std::uint8_t>(5));
        Huffman h;
        h.build(lens, 30);
        return h;
    }();

    for (std::uint32_t last = 0; !last;) {
        std::uint32_t type = 0;
        if (!r.take(1, last) || !r.take(2, type)) return InflateStatus::Damaged;
        InflateStatus status = InflateStatus::Ok;
        if (type == 0) {
            r.buf >>= r.have % 8;  // to the next byte
            r.have -= r.have % 8;
            std::uint32_t len = 0, nlen = 0;
            if (!r.take(16, len) || !r.take(16, nlen) || (len ^ 0xFFFFu) != nlen) return InflateStatus::Damaged;
            r.pos -= std::size_t(r.have / 8);  // the whole bytes the reader holds go back to the input
            r.buf = 0;
            r.have = 0;
            if (len > r.size - r.pos) return InflateStatus::Damaged;
            if (len > cap - out.size()) return InflateStatus::OverCap;
            out.append(reinterpret_cast<const char*>(r.in) + r.pos, len);
            r.pos += len;
        } else if (type == 1) {
            status = inflate_block(r, fixedLit, fixedDist, cap, out);
        } else if (type == 2) {
            std::uint32_t hlit = 0, hdist = 0, hclen = 0;
            if (!r.take(5, hlit) || !r.take(5, hdist) || !r.take(4, hclen)) return InflateStatus::Damaged;
            hlit += 257;
            hdist += 1;
            hclen += 4;
            if (hlit > 286 || hdist > 30) return InflateStatus::Damaged;
            static constexpr std::uint8_t order[19] = {16, 17, 18, 0, 8,  7, 9,  6, 10, 5,
                                                       11, 4,  12, 3, 13, 2, 14, 1, 15};
            std::uint8_t lens[286 + 30] = {};
            std::uint8_t codeLens[19] = {};
            for (std::uint32_t i = 0; i < hclen; ++i) {
                std::uint32_t v = 0;
                if (!r.take(3, v)) return InflateStatus::Damaged;
                codeLens[order[i]] = static_cast<std::uint8_t>(v);
            }
            Huffman lengthCode;
            if (!lengthCode.build(codeLens, 19)) return InflateStatus::Damaged;
            for (std::uint32_t i = 0; i < hlit + hdist;) {
                const int sym = r.symbol(lengthCode);
                if (sym < 0) return InflateStatus::Damaged;
                if (sym < 16) {
                    lens[i++] = static_cast<std::uint8_t>(sym);
                    continue;
                }
                std::uint32_t repeat = 0;
                std::uint8_t value = 0;
                if (sym == 16) {
                    if (i == 0 || !r.take(2, repeat)) return InflateStatus::Damaged;
                    value = lens[i - 1];
                    repeat += 3;
                } else if (sym == 17) {
                    if (!r.take(3, repeat)) return InflateStatus::Damaged;
                    repeat += 3;
                } else {
                    if (!r.take(7, repeat)) return InflateStatus::Damaged;
                    repeat += 11;
                }
                if (repeat > hlit + hdist - i) return InflateStatus::Damaged;
                std::fill(lens + i, lens + i + repeat, value);
                i += repeat;
            }
            if (lens[256] == 0) return InflateStatus::Damaged;  // no end-of-block code
            Huffman lit, dist;
            if (!lit.build(lens, int(hlit)) || !dist.build(lens + hlit, int(hdist))) return InflateStatus::Damaged;
            status = inflate_block(r, lit, dist, cap, out);
        } else {
            return InflateStatus::Damaged;
        }
        if (status != InflateStatus::Ok) return status;
    }
    return InflateStatus::Ok;
}

}  // namespace

InflateStatus inflate_zlib_capped(std::string_view stream, std::uint64_t cap, std::size_t sizeHint, std::string& out) {
    out.clear();
    Reader r{reinterpret_cast<const std::uint8_t*>(stream.data()), stream.size()};
    std::uint32_t cmf = 0, flg = 0;
    if (!r.take(8, cmf) || !r.take(8, flg)) return InflateStatus::Damaged;
    if ((cmf & 15) != 8 || (flg & 32) || ((cmf << 8) | flg) % 31 != 0) return InflateStatus::Damaged;
    return inflate_blocks(r, cap, sizeHint, out);
}

InflateStatus inflate_raw_capped(std::string_view stream, std::uint64_t cap, std::size_t sizeHint, std::string& out) {
    out.clear();
    Reader r{reinterpret_cast<const std::uint8_t*>(stream.data()), stream.size()};
    return inflate_blocks(r, cap, sizeHint, out);
}

}  // namespace fa::codec
