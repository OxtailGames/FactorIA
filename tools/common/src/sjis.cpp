#include "sjis.h"

#include <cstdint>

namespace fa::mmd {

namespace {

#include "sjis_table.inl"

constexpr std::uint32_t kReplacement = 0xFFFD;

void put(std::string& out, std::uint32_t c) {
    if (c < 0x80) {
        out += char(c);
    } else if (c < 0x800) {
        out += char(0xC0 | (c >> 6));
        out += char(0x80 | (c & 0x3F));
    } else if (c < 0x10000) {
        out += char(0xE0 | (c >> 12));
        out += char(0x80 | ((c >> 6) & 0x3F));
        out += char(0x80 | (c & 0x3F));
    } else {
        out += char(0xF0 | (c >> 18));
        out += char(0x80 | ((c >> 12) & 0x3F));
        out += char(0x80 | ((c >> 6) & 0x3F));
        out += char(0x80 | (c & 0x3F));
    }
}

bool lead_byte(std::uint8_t b) { return (b >= 0x81 && b <= 0x9F) || (b >= 0xE0 && b <= 0xFC); }

// The character of a two byte code, 0 when the code page has none.
std::uint32_t double_byte(std::uint8_t lead, std::uint8_t trail) {
    if (trail < 0x40 || trail > 0xFC || trail == 0x7F) return 0;
    const std::uint32_t column = std::uint32_t(trail) - (trail > 0x7F ? 0x41u : 0x40u);
    // The user-defined rows map in order into the private use area.
    if (lead >= 0xF0 && lead <= 0xF9) return 0xE000u + (std::uint32_t(lead) - 0xF0u) * 188u + column;
    for (std::size_t row = 0; row < sizeof(kLeadBytes); ++row)
        if (kLeadBytes[row] == lead) return kRows[row][column];
    return 0;
}

// Reads one UTF-8 sequence at `i`: its code point and length, length 0 when the bytes there are not UTF-8.
std::uint32_t utf8_at(std::string_view s, std::size_t i, std::size_t& length) {
    length = 0;
    const auto at = [&](std::size_t k) { return std::uint8_t(s[k]); };
    const std::uint8_t first = at(i);
    if (first < 0x80) {
        length = 1;
        return first;
    }
    const std::size_t want = first >= 0xF0 ? 4 : first >= 0xE0 ? 3 : 2;
    if (first < 0xC2 || first > 0xF4 || s.size() - i < want) return 0;
    std::uint32_t c = first & (0xFFu >> (want + 1));
    for (std::size_t k = 1; k < want; ++k) {
        if ((at(i + k) & 0xC0) != 0x80) return 0;
        c = (c << 6) | (at(i + k) & 0x3Fu);
    }
    if ((want == 3 && (c < 0x800 || (c >= 0xD800 && c <= 0xDFFF))) || (want == 4 && (c < 0x10000 || c > 0x10FFFF)))
        return 0;
    length = want;
    return c;
}

}  // namespace

std::string decode_cp932(std::string_view bytes, std::size_t& replaced) {
    std::string out;
    out.reserve(bytes.size() * 3 / 2);
    for (std::size_t i = 0; i < bytes.size(); ++i) {
        const std::uint8_t b = std::uint8_t(bytes[i]);
        if (b == 0) break;
        std::uint32_t c = 0;
        if (b < 0x80) {
            c = b;
        } else if (b >= 0xA1 && b <= 0xDF) {
            c = 0xFF61u + (std::uint32_t(b) - 0xA1u);  // half width katakana
        } else if (lead_byte(b) && i + 1 < bytes.size()) {
            c = double_byte(b, std::uint8_t(bytes[i + 1]));
            if (c != 0) ++i;  // else only the lead is dropped: the next byte may be a character of its own
        }
        if (c == 0) {
            c = kReplacement;
            ++replaced;
        }
        put(out, c);
    }
    return out;
}

std::string decode_utf16le(std::string_view bytes, std::size_t& replaced) {
    std::string out;
    out.reserve(bytes.size());
    const auto unit = [&](std::size_t i) {
        return std::uint32_t(std::uint8_t(bytes[i])) | (std::uint32_t(std::uint8_t(bytes[i + 1])) << 8);
    };
    std::size_t i = 0;
    for (; i + 1 < bytes.size(); i += 2) {
        std::uint32_t c = unit(i);
        if (c >= 0xD800 && c <= 0xDBFF && i + 3 < bytes.size() && unit(i + 2) >= 0xDC00 && unit(i + 2) <= 0xDFFF) {
            c = 0x10000u + ((c - 0xD800u) << 10) + (unit(i + 2) - 0xDC00u);
            i += 2;
        } else if (c >= 0xD800 && c <= 0xDFFF) {
            c = kReplacement;
            ++replaced;
        }
        put(out, c);
    }
    if (i < bytes.size()) {
        put(out, kReplacement);
        ++replaced;
    }
    return out;
}

std::string clean_utf8(std::string_view bytes, std::size_t& replaced) {
    std::string out;
    out.reserve(bytes.size());
    for (std::size_t i = 0; i < bytes.size();) {
        std::size_t length = 0;
        utf8_at(bytes, i, length);
        if (length == 0) {
            put(out, kReplacement);
            ++replaced;
            ++i;
        } else {
            out.append(bytes.substr(i, length));
            i += length;
        }
    }
    return out;
}

std::size_t cp932_length(std::string_view utf8) {
    std::size_t out = 0;
    for (std::size_t i = 0; i < utf8.size();) {
        std::size_t length = 0;
        const std::uint32_t c = utf8_at(utf8, i, length);
        out += (length != 0 && (c < 0x80 || (c >= 0xFF61 && c <= 0xFF9F))) ? 1u : 2u;
        i += length == 0 ? 1 : length;
    }
    return out;
}

}  // namespace fa::mmd
