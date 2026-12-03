// Base64, PEM and the strict DER reader of fa/core/pubkey.h.
#include <algorithm>
#include <cstring>

#include "fa/core/pubkey.h"

namespace fa::crypto {

namespace {

constexpr char kUrl[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";

int b64_value(char c, bool url) {
    if (c >= 'A' && c <= 'Z') return c - 'A';
    if (c >= 'a' && c <= 'z') return c - 'a' + 26;
    if (c >= '0' && c <= '9') return c - '0' + 52;
    if (c == (url ? '-' : '+')) return 62;
    if (c == (url ? '_' : '/')) return 63;
    return -1;
}

Result<Bytes> b64_decode(std::string_view text, bool url, bool padded) {
    std::size_t end = text.size();
    std::size_t pad = 0;
    if (padded) {
        if (text.size() % 4 != 0)
            return make_error(
                "base64 text has " + std::to_string(text.size()) + " characters, which is not a multiple of 4",
                "Standard base64 is padded with '=' to a multiple of 4 characters; check that the text was not cut.");
        while (end > 0 && text[end - 1] == '=' && pad < 3) --end, ++pad;
        if (pad > 2)
            return make_error("base64 text ends with too many '=' padding characters",
                              "At most two '=' end a base64 text.");
    } else if (text.size() % 4 == 1) {
        return make_error("base64url text has " + std::to_string(text.size()) +
                              " characters, which no byte string encodes to",
                          "The length is never 1 more than a multiple of 4; check that the text was not cut.");
    }
    Bytes out;
    out.reserve(end / 4 * 3 + 3);
    std::uint32_t acc = 0;
    int bits = 0;
    for (std::size_t i = 0; i < end; ++i) {
        const int v = b64_value(text[i], url);
        if (v < 0)
            return make_error("base64 text has a character that is not part of the " +
                                  std::string(url ? "base64url" : "base64") + " alphabet at offset " +
                                  std::to_string(i),
                              url ? "Use only A-Z a-z 0-9 '-' and '_', without padding or white space."
                                  : "Use only A-Z a-z 0-9 '+' and '/', with '=' padding only at the end.");
        acc = (acc << 6) | std::uint32_t(v);
        bits += 6;
        if (bits >= 8) {
            bits -= 8;
            out.push_back(std::uint8_t((acc >> bits) & 0xFF));
        }
    }
    if (bits > 0 && (acc & ((1u << bits) - 1)) != 0)
        return make_error(
            "base64 text has non-zero bits after its last byte",
            "A byte string has one canonical base64 text; the last character carries bits that are not data.");
    return out;
}

}  // namespace

std::string base64url_encode(ByteView data) {
    std::string out;
    out.reserve((data.size() + 2) / 3 * 4);
    std::size_t i = 0;
    for (; i + 3 <= data.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(data[i]) << 16) | (std::uint32_t(data[i + 1]) << 8) | data[i + 2];
        out += kUrl[(v >> 18) & 63];
        out += kUrl[(v >> 12) & 63];
        out += kUrl[(v >> 6) & 63];
        out += kUrl[v & 63];
    }
    if (data.size() - i == 1) {
        const std::uint32_t v = std::uint32_t(data[i]) << 16;
        out += kUrl[(v >> 18) & 63];
        out += kUrl[(v >> 12) & 63];
    } else if (data.size() - i == 2) {
        const std::uint32_t v = (std::uint32_t(data[i]) << 16) | (std::uint32_t(data[i + 1]) << 8);
        out += kUrl[(v >> 18) & 63];
        out += kUrl[(v >> 12) & 63];
        out += kUrl[(v >> 6) & 63];
    }
    return out;
}

Result<Bytes> base64url_decode(std::string_view text) { return b64_decode(text, true, false); }
Result<Bytes> base64_decode_strict(std::string_view text) { return b64_decode(text, false, true); }

Result<Bytes> pem_decode(std::string_view pem, std::string_view label) {
    const std::string begin = "-----BEGIN " + std::string(label) + "-----";
    const std::string endMark = "-----END " + std::string(label) + "-----";
    const std::size_t b = pem.find(begin);
    if (b == std::string_view::npos) {
        std::string found;
        for (std::size_t at = 0; (at = pem.find("-----BEGIN ", at)) != std::string_view::npos && found.size() < 200;) {
            const std::size_t close = pem.find("-----", at + 11);
            if (close == std::string_view::npos) break;
            if (!found.empty()) found += ", ";
            found += std::string(pem.substr(at + 11, close - at - 11));
            at = close;
        }
        return make_error(
            "no PEM block labelled '" + std::string(label) + "' found" +
                (found.empty() ? std::string(" (no '-----BEGIN' line at all)") : " (found: " + found + ")"),
            "A PEM block starts with '" + begin + "' and ends with '" + endMark + "'.");
    }
    const std::size_t bodyStart = b + begin.size();
    const std::size_t e = pem.find(endMark, bodyStart);
    if (e == std::string_view::npos)
        return make_error("the PEM block '" + std::string(label) + "' has no '" + endMark + "' line",
                          "Check that the text was not cut.");
    std::string body;
    body.reserve(e -
                 bodyStart);  // one allocation: growing the string would leave freed copies of the key's base64 behind
    for (std::size_t i = bodyStart; i < e; ++i) {
        const char c = pem[i];
        if (c == '\n' || c == '\r' || c == ' ' || c == '\t') continue;
        body += c;
    }
    auto decoded = b64_decode(body, false, true);
    // The block may be a private key: the base64 text is as good as the key, so it does not stay in the freed string.
    if (!body.empty()) secure_zero(body.data(), body.size());
    return decoded;
}

// ---- DER ------------------------------------------------------------------------------------------------------------

Result<DerElement> der_read(ByteView data) {
    if (data.size() < 2)
        return make_error("DER element is truncated: " + std::to_string(data.size()) +
                              " byte(s) where a tag and a length are needed",
                          "The data ends before the element does; check that the file or text was not cut.");
    const std::uint8_t tag = data[0];
    if (tag == 0 || (tag & 0x1F) == 0x1F)
        return make_error("DER element has the tag byte 0x" + hex_encode(ByteView(&tag, 1)) +
                              ", which this reader does not accept (the end marker 0 or a tag number of 31 or more)",
                          "The data is not a certificate or key in DER; check the file.");
    std::size_t pos = 1;
    std::size_t length = 0;
    const std::uint8_t first = data[pos++];
    if (first < 0x80) {
        length = first;
    } else {
        if (first == 0x80)
            return make_error("DER element has an indefinite length, which DER does not allow",
                              "The data is BER, not DER; re-encode it as DER.");
        const std::size_t n = first & 0x7F;
        if (n > 4)
            return make_error("DER element has a length of " + std::to_string(n) +
                                  " bytes, which is more than this reader accepts",
                              "No certificate or key is that large; check that the data is DER.");
        if (data.size() < pos + n)
            return make_error("DER element is truncated inside its length",
                              "The data ends before the element does; check that it was not cut.");
        if (data[pos] == 0)
            return make_error("DER length is not in its shortest form (it starts with a zero byte)",
                              "DER lengths use the fewest bytes; the data is not DER.");
        for (std::size_t i = 0; i < n; ++i) length = (length << 8) | data[pos + i];
        if (n == 1 && length < 0x80)
            return make_error("DER length is not in its shortest form (a long form for a value below 128)",
                              "DER lengths use the fewest bytes; the data is not DER.");
        pos += n;
    }
    if (length > kDerMaxSize)
        return make_error("DER element is larger than " + std::to_string(kDerMaxSize) + " bytes (length " +
                              std::to_string(length) + ")",
                          "No certificate, key or token is that large; check that the data is DER.");
    if (length > data.size() - pos)
        return make_error("DER element says it has " + std::to_string(length) + " content bytes but only " +
                              std::to_string(data.size() - pos) + " are left",
                          "The data ends before the element does; check that it was not cut.");
    DerElement e;
    e.tag = tag;
    e.content = data.subspan(pos, length);
    e.encoded = data.subspan(0, pos + length);
    return e;
}

Result<DerElement> der_read_one(ByteView data) {
    auto e = der_read(data);
    if (!e) return e;
    if (e->encoded.size() != data.size())
        return make_error("DER has " + std::to_string(data.size() - e->encoded.size()) +
                              " byte(s) after the end of its element",
                          "A certificate or key is exactly one element; remove what follows it.");
    return e;
}

Result<std::vector<DerElement>> der_children(const DerElement& parent) {
    std::vector<DerElement> out;
    ByteView rest = parent.content;
    while (!rest.empty()) {
        if (out.size() >= 4096)
            return make_error("DER element has more than 4096 children", "No certificate or key has that many parts.");
        auto child = der_read(rest);
        if (!child) return child.error();
        rest = rest.subspan(child->encoded.size());
        out.push_back(*child);
    }
    return out;
}

namespace {

Result<void> validate(ByteView data, int depth, std::size_t& count) {
    while (!data.empty()) {
        if (++count > 100000)
            return make_error("DER has more than 100000 elements", "No certificate or key has that many parts.");
        auto e = der_read(data);
        if (!e) return e.error();
        data = data.subspan(e->encoded.size());
        if (depth > kDerMaxDepth)
            return make_error("DER nests deeper than " + std::to_string(kDerMaxDepth) + " levels",
                              "No certificate or key nests that deep; the data is not what it claims to be.");
        if (e->tag & 0x20) {
            auto r = validate(e->content, depth + 1, count);
            if (!r) return r;
        }
    }
    return {};
}

}  // namespace

Result<void> der_validate(ByteView data) {
    std::size_t count = 0;
    if (data.empty()) return make_error("DER is empty", "Give the bytes of a certificate or key.");
    return validate(data, 1, count);
}

Result<Bytes> der_unsigned_integer(const DerElement& element) {
    if (element.tag != kDerInteger)
        return make_error("expected a DER INTEGER (tag 0x02) but found tag 0x" + hex_encode(ByteView(&element.tag, 1)),
                          "The structure is not the one that was expected; check the file's type.");
    const ByteView c = element.content;
    if (c.empty()) return make_error("a DER INTEGER has no content bytes", "The data is damaged.");
    if (c[0] & 0x80)
        return make_error("a DER INTEGER is negative where a positive number is required", "The data is damaged.");
    if (c.size() > 1 && c[0] == 0 && !(c[1] & 0x80))
        return make_error("a DER INTEGER has a needless leading zero byte",
                          "DER integers are in their shortest form; the data is not DER.");
    if (c.size() > 1 && c[0] == 0) return Bytes(c.begin() + 1, c.end());
    return Bytes(c.begin(), c.end());
}

Result<std::string> der_oid_text(const DerElement& element) {
    if (element.tag != kDerOid)
        return make_error("expected a DER OBJECT IDENTIFIER (tag 0x06) but found tag 0x" +
                              hex_encode(ByteView(&element.tag, 1)),
                          "The structure is not the one that was expected; check the file's type.");
    const ByteView c = element.content;
    if (c.empty() || (c.back() & 0x80))
        return make_error("a DER OBJECT IDENTIFIER is empty or cut short", "The data is damaged.");
    std::string out;
    std::uint64_t arc = 0;
    bool firstArc = true, startOfArc = true;
    int arcBytes = 0;
    for (const std::uint8_t b : c) {
        if (startOfArc && b == 0x80)
            return make_error("a DER OBJECT IDENTIFIER has an arc that is not in its shortest form",
                              "The data is damaged.");
        startOfArc = false;
        if (++arcBytes > 9)
            return make_error("a DER OBJECT IDENTIFIER has an arc that is too large", "The data is damaged.");
        arc = (arc << 7) | (b & 0x7F);
        if (b & 0x80) continue;
        if (firstArc) {
            const std::uint64_t a = arc < 40 ? 0 : arc < 80 ? 1 : 2;
            out = std::to_string(a) + "." + std::to_string(arc - 40 * a);
            firstArc = false;
        } else {
            out += "." + std::to_string(arc);
        }
        arc = 0, startOfArc = true, arcBytes = 0;
    }
    return out;
}

}  // namespace fa::crypto
