// The FBX container (fbx_document.h). Binary layout: a 27-byte header (21 bytes of magic with its NUL, 0x1A 0x00, the
// version) and records [end offset, value count, value bytes] (32-bit, 64-bit from 7500), [name length, name], values,
// child records closed by an all-zero record. Everything comes from anyone (fuzz target `fbx`): offsets and counts are
// checked against the bytes that are there before anything is read or allocated.
#include "fbx_document.h"

#include <algorithm>
#include <bit>
#include <cerrno>
#include <cstdlib>
#include <cstring>
#include <format>

#include "fa/core/compress.h"
#include "fa/core/number_format.h"

namespace fa::fbx {

const char* const kExportAgain = "Export it again as FBX 7.4 binary (Blender: File > Export > FBX; Maya, 3ds Max and "
                                 "others: choose \"FBX 2014/2015\" "
                                 "or newer in the export options), or export glTF (.glb) and import that.";

const Node* Node::child(std::string_view childName) const {
    for (const Node& c : children)
        if (c.name == childName) return &c;
    return nullptr;
}

std::int64_t Node::integer(std::size_t at, std::int64_t fallback) const {
    if (at >= values.size()) return fallback;
    const Value& v = values[at];
    if (v.kind == Value::Kind::Int) return v.i;
    if (v.kind == Value::Kind::Real && v.d >= -9.2e18 && v.d <= 9.2e18) return std::int64_t(v.d);
    return fallback;
}

double Node::number(std::size_t at, double fallback) const {
    if (at >= values.size()) return fallback;
    const Value& v = values[at];
    if (v.kind == Value::Kind::Int) return double(v.i);
    if (v.kind == Value::Kind::Real) return v.d;
    return fallback;
}

const std::string& Node::text(std::size_t at) const {
    static const std::string kNone;
    if (at >= values.size() || (values[at].kind != Value::Kind::Text && values[at].kind != Value::Kind::Raw))
        return kNone;
    return values[at].text;
}

namespace {

constexpr std::string_view kMagic("Kaydara FBX Binary  \0\x1a\0", 23);
constexpr int kMaxDepth = 64;

// What one file may make us allocate, counted as it is read.
struct Budget {
    const ImportLimits& limits;
    std::string_view file;
    std::uint64_t units = 0;       // records plus values
    std::uint64_t arrayBytes = 0;  // array elements, 8 bytes each in memory

    Result<void> add_unit() {
        ++units;
        if (units % 50 == 1)
            return check_import_limit(limits, ImportLimit::Nodes, units / 50 + 1, file,
                                      "FBX records and values (50 count as one node)");
        return {};
    }
    Result<void> add_elements(std::uint64_t count) {
        // Saturating: a hostile count must not wrap around.
        const std::uint64_t bytes = count > (std::uint64_t(1) << 56) ? ~std::uint64_t(0) / 2 : count * 8;
        arrayBytes = arrayBytes > ~std::uint64_t(0) - bytes ? ~std::uint64_t(0) : arrayBytes + bytes;
        return check_import_limit(limits, ImportLimit::DecompressedBytes, arrayBytes, file, "bytes of FBX arrays");
    }
};

// ---- binary ---------------------------------------------------------------------------------------------------

struct Binary {
    std::span<const std::uint8_t> b;
    Budget budget;
    std::uint32_t version = 0;
    bool wide = false;

    Error damaged(std::size_t offset, const std::string& what) const {
        return make_error(std::format("'{}': FBX {}.{} is damaged or cut short at byte {}: {}.", budget.file,
                                      version / 1000, version % 1000 / 100, offset, what),
                          std::string("Copy the whole file again. ") + kExportAgain);
    }

    std::uint64_t little(std::size_t at, int bytes) const {
        std::uint64_t v = 0;
        for (int i = bytes - 1; i >= 0; --i) v = (v << 8) | b[at + std::size_t(i)];
        return v;
    }

    Result<void> array(char type, std::size_t& at, std::size_t end, Value& v) {
        const std::size_t width = type == 'd' || type == 'l' ? 8 : type == 'b' || type == 'c' ? 1 : 4;
        if (end - at < 12) return damaged(at, "an array header does not fit its record");
        const std::uint64_t count = little(at, 4), encoding = little(at + 4, 4), stored = little(at + 8, 4);
        at += 12;
        if (stored > end - at) return damaged(at, "an array claims more bytes than its record holds");
        if (encoding > 1) return damaged(at, std::format("array encoding {} is not 0 (plain) or 1 (zlib)", encoding));
        const std::uint64_t expected = count * width;  // count < 2^32 and width <= 8: no overflow
        if (auto fits = budget.add_elements(count); !fits.ok()) return fits.error();
        std::string inflated;
        const std::uint8_t* data = b.data() + at;
        if (encoding == 1) {
            if (auto fits = check_inflate_size(budget.limits, expected, stored, budget.file, "an FBX array");
                !fits.ok())
                return fits.error();
            if (expected) {
                auto out = zlib_decompress(std::string_view(reinterpret_cast<const char*>(data), std::size_t(stored)),
                                           std::size_t(expected), budget.limits, budget.file);
                if (!out.ok())
                    return damaged(at, "a compressed array cannot be decompressed (" + out.error().message + ")");
                inflated = std::move(*out);
                if (inflated.size() != expected)
                    return damaged(at, std::format("a compressed array holds {} bytes, its header says {}",
                                                   inflated.size(), expected));
                data = reinterpret_cast<const std::uint8_t*>(inflated.data());
            }
        } else if (stored != expected) {
            return damaged(at, std::format("an array of {} bytes says it stores {}", expected, stored));
        }
        at += std::size_t(stored);
        auto element = [&](std::size_t i) {
            std::uint64_t x = 0;
            for (int k = int(width) - 1; k >= 0; --k) x = (x << 8) | data[i * width + std::size_t(k)];
            return x;
        };
        if (type == 'f' || type == 'd') {
            v.kind = Value::Kind::Reals;
            v.reals.resize(std::size_t(count));
            for (std::size_t i = 0; i < count; ++i)
                v.reals[i] = type == 'f' ? double(std::bit_cast<float>(std::uint32_t(element(i))))
                                         : std::bit_cast<double>(element(i));
        } else {
            v.kind = Value::Kind::Ints;
            v.ints.resize(std::size_t(count));
            for (std::size_t i = 0; i < count; ++i)
                v.ints[i] = type == 'l'   ? std::int64_t(element(i))
                            : type == 'i' ? std::int64_t(std::int32_t(std::uint32_t(element(i))))
                            : type == 'c' ? std::int64_t(std::int8_t(std::uint8_t(element(i))))
                                          : std::int64_t(element(i) & 1);
        }
        return {};
    }

    Result<void> value(std::size_t& at, std::size_t end, Value& v) {
        if (at >= end) return damaged(at, "a record holds fewer values than it says");
        const char type = char(b[at++]);
        auto need = [&](std::size_t n) { return end - at >= n; };
        const auto scalar = [&](int n) {
            const std::uint64_t x = little(at, n);
            at += std::size_t(n);
            return x;
        };
        const int size = type == 'C' ? 1 : type == 'Y' ? 2 : type == 'I' || type == 'F' ? 4 : 8;
        switch (type) {
            case 'C':
            case 'Y':
            case 'I':
            case 'L':
            case 'F':
            case 'D': {
                if (!need(std::size_t(size))) return damaged(at, "a value does not fit its record");
                const std::uint64_t x = scalar(size);
                if (type == 'F' || type == 'D') {
                    v.kind = Value::Kind::Real;
                    v.d = type == 'F' ? double(std::bit_cast<float>(std::uint32_t(x))) : std::bit_cast<double>(x);
                } else {
                    v.kind = Value::Kind::Int;
                    v.i = type == 'C'   ? std::int64_t(x & 1)
                          : type == 'Y' ? std::int64_t(std::int16_t(std::uint16_t(x)))
                          : type == 'I' ? std::int64_t(std::int32_t(std::uint32_t(x)))
                                        : std::int64_t(x);
                }
                return {};
            }
            case 'S':
            case 'R': {
                if (!need(4)) return damaged(at, "a string does not fit its record");
                const std::uint64_t length = scalar(4);
                if (length > end - at) return damaged(at, "a string claims more bytes than its record holds");
                v.kind = type == 'S' ? Value::Kind::Text : Value::Kind::Raw;
                v.text.assign(reinterpret_cast<const char*>(b.data() + at), std::size_t(length));
                at += std::size_t(length);
                return {};
            }
            case 'f':
            case 'd':
            case 'l':
            case 'i':
            case 'b':
            case 'c': return array(type, at, end, v);
            default: break;
        }
        return damaged(at - 1, std::format("unknown value type 0x{:02x}", unsigned(std::uint8_t(type))));
    }

    // One record at `at`, which may not end after `limit`. `null` = it is the all-zero record that closes a list.
    Result<void> record(std::size_t& at, std::size_t limit, int depth, Node& out, bool& null) {
        const std::size_t word = wide ? 8 : 4, header = word * 3 + 1, start = at;
        if (limit - at < header) return damaged(at, "the file ends where a record should start");
        const std::uint64_t endOffset = little(at, int(word)), count = little(at + word, int(word)),
                            length = little(at + word * 2, int(word));
        const std::size_t nameLength = b[at + word * 3];
        at += header;
        null = endOffset == 0 && count == 0 && length == 0 && nameLength == 0;
        if (null) return {};
        if (endOffset > limit || endOffset < at || nameLength > endOffset - at || length > endOffset - at - nameLength)
            return damaged(start, "a record points outside the file or its parent");
        if (count > length) return damaged(start, "a record says it holds more values than its bytes can");
        if (depth >= kMaxDepth) return damaged(start, "records are nested too deeply");
        if (auto fits = budget.add_unit(); !fits.ok()) return fits.error();
        out.name.assign(reinterpret_cast<const char*>(b.data() + at), nameLength);
        at += nameLength;
        const std::size_t valuesEnd = at + std::size_t(length);
        for (std::uint64_t i = 0; i < count; ++i) {
            if (auto fits = budget.add_unit(); !fits.ok()) return fits.error();
            Value v;
            if (auto read = value(at, valuesEnd, v); !read.ok()) return read.error();
            out.values.push_back(std::move(v));
        }
        if (at != valuesEnd) return damaged(at, "a record's values do not fill the bytes it gives them");
        const std::size_t end = std::size_t(endOffset);
        while (at < end) {
            Node child;
            bool last = false;
            if (auto read = record(at, end, depth + 1, child, last); !read.ok()) return read.error();
            if (last) break;
            out.children.push_back(std::move(child));
        }
        if (at != end) return damaged(at, "a record does not end where it says");
        return {};
    }
};

Result<void> check_encryption(const Node& header, std::string_view file) {
    const Node* type = header.child("EncryptionType");
    if (type && type->integer() != 0)
        return make_error(std::format("'{}': the FBX file is encrypted (EncryptionType {}).", file, type->integer()),
                          std::string("Export it without encryption or a password. ") + kExportAgain);
    return {};
}

Result<void> check_version(std::uint32_t version, std::string_view file) {
    if (version < 7000)
        return make_error(std::format("'{}': this is FBX {}.{}, and only FBX 7.x (2011 and newer) is read.", file,
                                      version / 1000, version % 1000 / 100),
                          kExportAgain);
    if (version >= 8000)
        return make_error(std::format("'{}': this is FBX {}.{}, newer than the 7.x that is read.", file, version / 1000,
                                      version % 1000 / 100),
                          kExportAgain);
    return {};
}

Result<Document> parse_binary(std::span<const std::uint8_t> bytes, const ImportLimits& limits, std::string_view file) {
    if (bytes.size() < 27)
        return make_error(std::format("'{}': the FBX file ends in its header (byte {}).", file, bytes.size()),
                          std::string("Copy the whole file again. ") + kExportAgain);
    Binary in{bytes, {limits, file}};
    in.version = std::uint32_t(in.little(23, 4));
    if (auto ok = check_version(in.version, file); !ok.ok()) return ok.error();
    in.wide = in.version >= 7500;
    Document doc;
    doc.binary = true;
    doc.version = in.version;
    std::size_t at = 27;
    for (;;) {
        Node node;
        bool null = false;
        if (auto read = in.record(at, bytes.size(), 0, node, null); !read.ok()) return read.error();
        if (null) break;  // what follows is the footer
        if (node.name == "FBXHeaderExtension")
            if (auto plain = check_encryption(node, file); !plain.ok()) return plain.error();
        doc.root.children.push_back(std::move(node));
    }
    return doc;
}

// ---- ASCII ----------------------------------------------------------------------------------------------------

struct Ascii {
    std::string_view s;
    Budget budget;
    std::size_t at = 0;
    std::size_t line = 1;

    Error bad(const std::string& what) const {
        return make_error(std::format("'{}': ASCII FBX, line {}: {}.", budget.file, line, what),
                          std::string("The file is damaged or cut short. Copy it again. ") + kExportAgain);
    }

    void skip() {
        while (at < s.size()) {
            const char c = s[at];
            if (c == '\n') {
                ++line;
                ++at;
            } else if (c == ' ' || c == '\t' || c == '\r') {
                ++at;
            } else if (c == ';') {
                while (at < s.size() && s[at] != '\n') ++at;
            } else {
                return;
            }
        }
    }
    bool eat(char c) {
        skip();
        if (at >= s.size() || s[at] != c) return false;
        ++at;
        return true;
    }
    char peek() {
        skip();
        return at < s.size() ? s[at] : '\0';
    }
    static bool word_char(char c) {
        return c != ' ' && c != '\t' && c != '\r' && c != '\n' && c != ',' && c != '{' && c != '}' && c != ':' &&
               c != ';' && c != '"' && c != '\0';
    }
    std::string_view word() {
        skip();
        const std::size_t start = at;
        while (at < s.size() && word_char(s[at])) ++at;
        return s.substr(start, at - start);
    }

    static bool number(std::string_view w, Value& v) {
        char buffer[64];
        if (w.empty() || w.size() >= sizeof buffer) return false;
        std::memcpy(buffer, w.data(), w.size());
        buffer[w.size()] = '\0';
        const char first = buffer[0] == '-' || buffer[0] == '+' ? buffer[1] : buffer[0];
        if (!(first >= '0' && first <= '9') && first != '.') return false;
        char* end = nullptr;
        if (w.find_first_of(".eE#") == std::string_view::npos) {
            errno = 0;
            const long long i = std::strtoll(buffer, &end, 10);
            if (end == buffer + w.size() && errno == 0) {
                v.kind = Value::Kind::Int;
                v.i = i;
                return true;
            }
        }
        double d = 0;  // not strtod: the locale must not matter
        // "1.#INF" and "1.#QNAN" read as 1; nothing valid writes them
        if (!parse_decimal(w.substr(0, w.find_first_not_of("0123456789+-.eE")), d)) return false;
        v.kind = Value::Kind::Real;
        v.d = d;
        return true;
    }

    // A quoted string cannot hold a quote or a line break: the text writes those three as entities, and nothing else.
    static void unescape(std::string& text) {
        if (text.find('&') == std::string::npos) return;
        std::string out;
        out.reserve(text.size());
        for (std::size_t i = 0; i < text.size(); ++i) {
            const std::string_view rest = std::string_view(text).substr(i);
            if (rest.starts_with("&quot;"))
                out += '"', i += 5;
            else if (rest.starts_with("&cr;"))
                out += '\r', i += 3;
            else if (rest.starts_with("&lf;"))
                out += '\n', i += 3;
            else
                out += text[i];
        }
        text = std::move(out);
    }

    // `*N { a: 1,2,3 }`: the one array value of a record.
    Result<void> array(Value& out) {
        Value count;
        if (!number(word(), count) || count.kind != Value::Kind::Int || count.i < 0)
            return bad("expected the length of an array after '*'");
        const std::uint64_t n = std::uint64_t(count.i);
        if (auto fits = budget.add_elements(n); !fits.ok()) return fits.error();
        // Each element takes at least two characters ("1,"): a length the file cannot hold is damage.
        if (n > s.size() - at) return bad(std::format("an array of {} values does not fit the file", n));
        if (!eat('{')) return bad("expected '{' after the length of an array");
        std::vector<std::int64_t> ints;
        std::vector<double> reals;
        bool real = false;
        if (peek() != '}') {
            if (word() != "a" || !eat(':')) return bad("expected 'a:' in an array");
            while (peek() != '}') {
                Value v;
                if (!number(word(), v)) return bad("expected a number in an array");
                if (ints.size() + reals.size() >= n) return bad("an array holds more values than its length says");
                if (v.kind == Value::Kind::Real && !real) {
                    real = true;
                    reals.reserve(std::size_t(n));
                    for (std::int64_t i : ints) reals.push_back(double(i));
                    ints.clear();
                }
                if (real)
                    reals.push_back(v.kind == Value::Kind::Real ? v.d : double(v.i));
                else
                    ints.push_back(v.i);
                if (!eat(',')) break;
            }
        }
        if (!eat('}')) return bad("expected '}' at the end of an array");
        if (ints.size() + reals.size() != n)
            return bad(std::format("an array says it holds {} values and holds {}", n, ints.size() + reals.size()));
        out.kind = real ? Value::Kind::Reals : Value::Kind::Ints;
        out.ints = std::move(ints);
        out.reals = std::move(reals);
        return {};
    }

    // Records until '}' (or the end of the file at the top level).
    Result<void> records(Node& parent, int depth) {
        for (;;) {
            const char c = peek();
            if (c == '\0') {
                if (depth) return bad("the file ends inside a record");
                return {};
            }
            if (c == '}') {
                if (!depth) return bad("a '}' closes nothing");
                ++at;
                return {};
            }
            Node node;
            const std::string_view name = word();
            if (name.empty() || !eat(':')) return bad("expected 'Name:'");
            node.name = std::string(name);
            if (auto fits = budget.add_unit(); !fits.ok()) return fits.error();
            eat(',');  // embedded content starts with a comma
            for (;;) {
                const char next = peek();
                Value v;
                if (next == '"') {
                    const std::size_t end = s.find('"', at + 1);
                    if (end == std::string_view::npos) return bad("a string is not closed");
                    v.kind = Value::Kind::Text;
                    v.text = std::string(s.substr(at + 1, end - at - 1));
                    line += std::size_t(std::count(v.text.begin(), v.text.end(), '\n'));
                    unescape(v.text);
                    at = end + 1;
                } else if (next == '*') {
                    ++at;
                    if (auto read = array(v); !read.ok()) return read.error();
                } else if (next != '{' && next != '}' && next != '\0' && next != ',' && next != ':') {
                    const std::size_t startAt = at, startLine = line;
                    const std::string_view w = word();
                    if (peek() == ':') {  // the next record: this one has no (more) values
                        at = startAt;
                        line = startLine;
                        break;
                    }
                    if (!number(w, v)) {
                        v.kind = Value::Kind::Text;
                        v.text = std::string(w);
                    }
                } else {
                    break;
                }
                if (auto fits = budget.add_unit(); !fits.ok()) return fits.error();
                node.values.push_back(std::move(v));
                if (!eat(',')) break;
            }
            if (peek() == '{') {
                ++at;
                if (depth + 1 >= kMaxDepth) return bad("records are nested too deeply");
                if (auto read = records(node, depth + 1); !read.ok()) return read.error();
            }
            if (!depth && node.name == "FBXHeaderExtension")
                if (auto plain = check_encryption(node, budget.file); !plain.ok()) return plain.error();
            parent.children.push_back(std::move(node));
        }
    }
};

Result<Document> parse_ascii(std::string_view text, const ImportLimits& limits, std::string_view file) {
    Ascii in{text, {limits, file}};
    Document doc;
    if (auto read = in.records(doc.root, 0); !read.ok()) return read.error();
    const Node* header = doc.root.child("FBXHeaderExtension");
    const Node* version = header ? header->child("FBXVersion") : nullptr;
    if (!version) return in.bad("there is no FBXHeaderExtension with an FBXVersion");
    const std::int64_t v = version->integer();
    doc.version = v < 0 || v > 100000 ? 0 : std::uint32_t(v);
    if (auto ok = check_version(doc.version, file); !ok.ok()) return ok.error();
    // An export that was cut between two top-level records parses: the connections come last and give it away.
    if (doc.root.child("Objects") && !doc.root.child("Connections"))
        return in.bad("there are Objects and no Connections (the file is cut short)");
    return doc;
}

}  // namespace

Result<Document> parse_document(std::span<const std::uint8_t> bytes, const ImportLimits& limits,
                                std::string_view file) {
    if (auto fits = check_import_limit(limits, ImportLimit::FileBytes, bytes.size(), file); !fits.ok())
        return fits.error();
    const std::string_view text(reinterpret_cast<const char*>(bytes.data()), bytes.size());
    if (text.starts_with(kMagic.substr(0, 18))) return parse_binary(bytes, limits, file);
    std::string_view body = text;
    if (body.starts_with("\xEF\xBB\xBF")) body.remove_prefix(3);
    const std::size_t start = body.find_first_not_of(" \t\r\n");
    const bool looksAscii = start != std::string_view::npos && body.find('\0') == std::string_view::npos &&
                            (body[start] == ';' || body.substr(start).starts_with("FBXHeaderExtension"));
    if (!looksAscii)
        return make_error(
            std::format("'{}': this is not an FBX file (neither the binary header nor an ASCII one).", file),
            kExportAgain);
    // ASCII 6.x writes its version in the first comment; its syntax is another, so say the version at once.
    if (body.substr(start).starts_with("; FBX 6.") || body.substr(start).starts_with("; FBX 5."))
        return make_error(std::format("'{}': this is an ASCII FBX {} file, and only FBX 7.x (2011 and newer) is read.",
                                      file, body.substr(start + 6, 3)),
                          kExportAgain);
    return parse_ascii(body, limits, file);
}

}  // namespace fa::fbx
