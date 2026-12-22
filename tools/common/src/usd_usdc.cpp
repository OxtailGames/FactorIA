// The binary ("crate") form of a USD layer (usd_layer.h), written for the engine from public descriptions of the format.
//
// A file starts with "PXR-USDC", three version bytes and the offset of a table of contents, which names the sections:
//   TOKENS     the strings of the file, one after another with a NUL each, compressed
//   STRINGS    indices into TOKENS
//   FIELDS     (name token, value) pairs; the value is 8 bytes: flags, type and a 48-bit payload (itself or an offset)
//   FIELDSETS  runs of field indices, each ended by 0xFFFFFFFF
//   PATHS      the tree of prim and property paths as three integer arrays
//   SPECS      (path, field set, kind of spec), one per prim, property, variant ...
// Integer arrays are stored as differences with a 2-bit code each, then LZ4 compressed; compressed data starts with a
// count of chunks (0: one LZ4 block follows).
//
// Every offset, count and index is checked against the bytes, and every allocation against the budget, before use.
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>
#include <set>
#include <unordered_map>

#include "fa/core/compress.h"
#include "fa/core/strings.h"
#include "usd_layer.h"

namespace fa::usd {

namespace {

using Bytes = std::span<const std::uint8_t>;

constexpr std::uint32_t kNoIndex = 0xFFFFFFFFu;
constexpr std::uint64_t kPayloadMask = 0x0000FFFFFFFFFFFFull;

enum class Type : std::uint8_t {
    Bool = 1,
    UChar,
    Int,
    UInt,
    Int64,
    UInt64,
    Half,
    Float,
    Double,
    String,
    Token,
    Asset,
    Matrix2d,
    Matrix3d,
    Matrix4d,
    Quatd,
    Quatf,
    Quath,
    Vec2d,
    Vec2f,
    Vec2h,
    Vec2i,
    Vec3d,
    Vec3f,
    Vec3h,
    Vec3i,
    Vec4d,
    Vec4f,
    Vec4h,
    Vec4i,
    Dictionary,
    TokenListOp,
    StringListOp,
    PathListOp,
    ReferenceListOp,
    IntListOp,
    Int64ListOp,
    UIntListOp,
    UInt64ListOp,
    PathVector,
    TokenVector,
    Specifier,
    Permission,
    Variability,
    VariantSelectionMap,
    TimeSamples,
    Payload,
    DoubleVector,
    LayerOffsetVector,
    StringVector,
    ValueBlock,
    Value,
    UnregisteredValue,
    UnregisteredValueListOp,
    PayloadListOp,
    TimeCode,
};

// How the numbers of a numeric type are stored.
enum class Scalar : std::uint8_t { Bool, UChar, Int, UInt, Int64, UInt64, Half, Float, Double };

struct Shape {
    Scalar scalar;
    std::uint8_t width;
};

std::optional<Shape> numeric_shape(Type t) {
    switch (t) {
        case Type::Bool: return Shape{Scalar::Bool, 1};
        case Type::UChar: return Shape{Scalar::UChar, 1};
        case Type::Int: return Shape{Scalar::Int, 1};
        case Type::UInt: return Shape{Scalar::UInt, 1};
        case Type::Int64: return Shape{Scalar::Int64, 1};
        case Type::UInt64: return Shape{Scalar::UInt64, 1};
        case Type::Half: return Shape{Scalar::Half, 1};
        case Type::Float: return Shape{Scalar::Float, 1};
        case Type::Double:
        case Type::TimeCode: return Shape{Scalar::Double, 1};
        case Type::Matrix2d: return Shape{Scalar::Double, 4};
        case Type::Matrix3d: return Shape{Scalar::Double, 9};
        case Type::Matrix4d: return Shape{Scalar::Double, 16};
        case Type::Quatd: return Shape{Scalar::Double, 4};
        case Type::Quatf: return Shape{Scalar::Float, 4};
        case Type::Quath: return Shape{Scalar::Half, 4};
        case Type::Vec2d: return Shape{Scalar::Double, 2};
        case Type::Vec2f: return Shape{Scalar::Float, 2};
        case Type::Vec2h: return Shape{Scalar::Half, 2};
        case Type::Vec2i: return Shape{Scalar::Int, 2};
        case Type::Vec3d: return Shape{Scalar::Double, 3};
        case Type::Vec3f: return Shape{Scalar::Float, 3};
        case Type::Vec3h: return Shape{Scalar::Half, 3};
        case Type::Vec3i: return Shape{Scalar::Int, 3};
        case Type::Vec4d: return Shape{Scalar::Double, 4};
        case Type::Vec4f: return Shape{Scalar::Float, 4};
        case Type::Vec4h: return Shape{Scalar::Half, 4};
        case Type::Vec4i: return Shape{Scalar::Int, 4};
        default: return std::nullopt;
    }
}

std::size_t scalar_size(Scalar s) {
    switch (s) {
        case Scalar::Bool:
        case Scalar::UChar: return 1;
        case Scalar::Half: return 2;
        case Scalar::Int:
        case Scalar::UInt:
        case Scalar::Float: return 4;
        default: return 8;
    }
}

double half_value(std::uint16_t h) {
    const int exponent = (h >> 10) & 31, mantissa = h & 1023;
    double v;
    if (exponent == 0)
        v = std::ldexp(double(mantissa), -24);
    else if (exponent == 31)
        v = mantissa ? std::numeric_limits<double>::quiet_NaN() : std::numeric_limits<double>::infinity();
    else
        v = std::ldexp(double(mantissa + 1024), exponent - 25);
    return (h & 0x8000) ? -v : v;
}

// Little-endian reads that never leave the bytes: a read past the end gives 0 and sets `bad`.
struct Cursor {
    Bytes bytes;
    std::uint64_t pos = 0;
    bool bad = false;

    std::uint64_t left() const { return pos <= bytes.size() ? bytes.size() - pos : 0; }
    Bytes take(std::uint64_t n) {
        if (bad || n > left()) {
            bad = true;
            return {};
        }
        const Bytes out = bytes.subspan(std::size_t(pos), std::size_t(n));
        pos += n;
        return out;
    }
    std::uint64_t uint(std::size_t n) {
        const Bytes b = take(n);
        std::uint64_t v = 0;
        for (std::size_t i = 0; i < b.size(); ++i) v |= std::uint64_t(b[i]) << (8 * i);
        return v;
    }
    std::uint8_t u8() { return std::uint8_t(uint(1)); }
    std::uint32_t u32() { return std::uint32_t(uint(4)); }
    std::uint64_t u64() { return uint(8); }
    double f64() { return std::bit_cast<double>(u64()); }
    void seek(std::uint64_t to) {
        if (to > bytes.size())
            bad = true;
        else
            pos = to;
    }
    // An offset stored relative to the place it is stored at.
    void jump() {
        const std::uint64_t at = pos;
        const std::uint64_t offset = u64();  // signed, wrapping
        seek(at + offset);
    }
};

double scalar_value(Cursor& c, Scalar s) {
    switch (s) {
        case Scalar::Bool: return c.u8() != 0 ? 1.0 : 0.0;
        case Scalar::UChar: return double(c.u8());
        case Scalar::Int: return double(std::int32_t(c.u32()));
        case Scalar::UInt: return double(c.u32());
        case Scalar::Int64: return double(std::int64_t(c.u64()));
        case Scalar::UInt64: return double(c.u64());
        case Scalar::Half: return half_value(std::uint16_t(c.uint(2)));
        case Scalar::Float: return double(std::bit_cast<float>(c.u32()));
        default: return c.f64();
    }
}

struct PathNode {
    std::uint32_t parent = kNoIndex;
    std::uint32_t token = 0;
    bool property = false;
    bool present = false;
    int depth = 0;
};

struct Field {
    std::uint32_t token = 0;
    std::uint64_t rep = 0;
};

class Reader {
public:
    Reader(Bytes bytes, std::string_view file, Budget& budget) : bytes_(bytes), file_(file), budget_(budget) {}

    Result<std::unique_ptr<Layer>> read() {
        auto layer = std::make_unique<Layer>();
        if (auto r = structure(); !r.ok()) return r.error();
        if (auto r = specs(*layer); !r.ok()) return r.error();
        if (error_) return *error_;
        layer->warnings = std::move(warnings_);
        return layer;
    }

private:
    Error damaged(const std::string& what) const {
        return Error{std::string(file_) + ": the .usdc file is damaged: " + what + ".",
                     "The file is cut short or changed: export it again."};
    }
    bool failed() const { return error_.has_value(); }
    void fail(const Error& e) {
        if (!error_) error_ = e;
    }
    void warn(const std::string& what) {
        if (std::find(warnings_.begin(), warnings_.end(), what) == warnings_.end()) warnings_.push_back(what);
    }
    bool take(std::uint64_t bytes) {
        if (auto r = budget_.take(bytes, file_); !r.ok()) {
            fail(r.error());
            return false;
        }
        return true;
    }

    // ---- compression --------------------------------------------------------------------------------------------

    // Decompresses into at most `bound` bytes: a chunk count byte, then one block or int32-sized blocks.
    Result<std::vector<std::uint8_t>> inflate(Bytes data, std::uint64_t bound) {
        // An LZ4 block gives less than 256 bytes per byte.
        bound = std::min<std::uint64_t>(bound, std::uint64_t(data.size()) * 256 + 64);
        if (!take(bound)) return *error_;
        std::vector<std::uint8_t> out(std::size_t(bound), 0);
        if (data.empty()) return damaged("a compressed block is empty");
        Cursor c{data};
        const std::uint8_t chunks = c.u8();
        std::size_t written = 0;
        for (int i = 0; i < std::max<int>(chunks, 1); ++i) {
            const std::uint64_t size = chunks == 0 ? c.left() : std::uint64_t(c.u32());
            const Bytes block = c.take(size);
            if (c.bad) return damaged("a compressed chunk runs past its block");
            auto n = lz4_decompress_bounded(block, std::span(out).subspan(written));
            if (!n.ok()) return damaged("a compressed block cannot be read (" + n.error().message + ")");
            written += n.value();
        }
        out.resize(written);
        return out;
    }

    // `count` integers of `width` bytes (4 or 8): u64 compressed size, then the coded differences.
    Result<std::vector<std::int64_t>> integers(Cursor& c, std::uint64_t count, int width) {
        const std::uint64_t size = c.u64();
        const Bytes data = c.take(size);
        if (c.bad) return damaged("an integer array runs past its section");
        std::vector<std::int64_t> out;
        if (count == 0) return out;
        // Each integer needs at least 2 bits of the decompressed data.
        if (count / 4 > std::uint64_t(data.size()) * 256 + 64)
            return damaged("an integer array claims too many values");
        const std::uint64_t codeBytes = (count * 2 + 7) / 8;
        auto plain = inflate(data, std::uint64_t(width) + codeBytes + count * std::uint64_t(width));
        if (!plain.ok()) return plain.error();
        Cursor in{*plain};
        const auto signed_value = [&](int bytes) {
            std::uint64_t v = in.uint(std::size_t(bytes));
            if (bytes < 8) {
                const std::uint64_t sign = std::uint64_t{1} << (bytes * 8 - 1);
                v = (v ^ sign) - sign;
            }
            return v;
        };
        const std::uint64_t common = signed_value(width);
        const Bytes codes = in.take(codeBytes);
        if (in.bad) return damaged("an integer array is cut short");
        if (!take(count * sizeof(std::int64_t))) return *error_;
        out.reserve(std::size_t(count));
        std::uint64_t previous = 0;
        for (std::uint64_t i = 0; i < count; ++i) {
            const int code = (codes[std::size_t(i / 4)] >> (2 * (i % 4))) & 3;
            const std::uint64_t delta = code == 0   ? common
                                        : code == 1 ? signed_value(width / 4)
                                        : code == 2 ? signed_value(width / 2)
                                                    : signed_value(width);
            previous += delta;
            if (width == 4) previous = std::uint64_t(std::int64_t(std::int32_t(std::uint32_t(previous))));
            out.push_back(std::int64_t(previous));
        }
        if (in.bad) return damaged("an integer array is cut short");
        return out;
    }

    // ---- the sections -------------------------------------------------------------------------------------------

    Result<Cursor> section(std::string_view name) {
        const auto it = sections_.find(std::string(name));
        if (it == sections_.end()) return damaged("the section " + std::string(name) + " is missing");
        return Cursor{bytes_.subspan(std::size_t(it->second.first), std::size_t(it->second.second))};
    }

    Result<void> structure() {
        Cursor c{bytes_};
        c.take(8);
        major_ = c.u8();
        minor_ = c.u8();
        const int patch = c.u8();
        c.seek(16);
        const std::uint64_t toc = c.u64();
        if (c.bad) return damaged("it is shorter than its header");
        if (major_ != 0 || minor_ < 4 || minor_ > 13)
            return Error{
                std::format("{}: .usdc version {}.{}.{} is not read (0.4 to 0.13 are).", file_, major_, minor_, patch),
                "Export it again as .usda, or with a tool that writes version 0.8."};
        c.seek(toc);
        const std::uint64_t count = c.u64();
        if (c.bad || count > 64) return damaged("its table of contents is outside the file");
        for (std::uint64_t i = 0; i < count; ++i) {
            const Bytes name = c.take(16);
            const std::uint64_t start = c.u64(), size = c.u64();
            if (c.bad || start > bytes_.size() || size > bytes_.size() - start)
                return damaged("a section lies outside the file");
            const auto end = std::find(name.begin(), name.end(), 0);
            sections_[std::string(name.begin(), end)] = {start, size};
        }
        if (auto r = tokens(); !r.ok()) return r;
        if (auto r = strings(); !r.ok()) return r;
        if (auto r = fields(); !r.ok()) return r;
        if (auto r = field_sets(); !r.ok()) return r;
        return paths();
    }

    Result<void> tokens() {
        auto s = section("TOKENS");
        if (!s.ok()) return s.error();
        Cursor c = *s;
        const std::uint64_t count = c.u64(), plainSize = c.u64(), packedSize = c.u64();
        const Bytes data = c.take(packedSize);
        if (c.bad) return damaged("the token section is cut short");
        if (count > plainSize) return damaged("there are more tokens than bytes of them");
        if (count == 0) return {};
        auto plain = inflate(data, plainSize);
        if (!plain.ok()) return plain.error();
        if (plain->size() != plainSize || plain->back() != 0)
            return damaged("the tokens do not have the size they say");
        if (!take(count * sizeof(std::string) + plainSize)) return *error_;
        tokens_.reserve(std::size_t(count));
        const char* p = reinterpret_cast<const char*>(plain->data());
        const char* const end = p + plain->size();
        while (p < end && tokens_.size() < count) {
            tokens_.emplace_back(p);  // the data ends with a NUL
            p += tokens_.back().size() + 1;
            if (!is_valid_utf8(tokens_.back()))
                return Error{std::format("{}: token {} is not valid UTF-8.", file_, tokens_.size() - 1),
                             "Names and texts of a USD file are UTF-8: export it again."};
        }
        if (tokens_.size() != count) return damaged("there are fewer tokens than it says");
        return {};
    }

    Result<void> strings() {
        auto s = section("STRINGS");
        if (!s.ok()) return s.error();
        Cursor c = *s;
        const std::uint64_t count = c.u64();
        if (c.bad || count > c.left() / 4) return damaged("the string section is cut short");
        if (!take(count * 4)) return *error_;
        strings_.resize(std::size_t(count));
        for (std::uint32_t& v : strings_) v = c.u32();
        return {};
    }

    Result<void> fields() {
        auto s = section("FIELDS");
        if (!s.ok()) return s.error();
        Cursor c = *s;
        const std::uint64_t count = c.u64();
        if (c.bad) return damaged("the field section is cut short");
        auto names = integers(c, count, 4);
        if (!names.ok()) return names.error();
        const std::uint64_t packedSize = c.u64();
        const Bytes data = c.take(packedSize);
        if (c.bad) return damaged("the field section is cut short");
        if (count == 0) return {};
        auto reps = inflate(data, count * 8);
        if (!reps.ok()) return reps.error();
        if (reps->size() != count * 8) return damaged("the field values do not have the size they say");
        if (!take(count * sizeof(Field))) return *error_;
        Cursor r{*reps};
        fields_.resize(std::size_t(count));
        for (std::size_t i = 0; i < fields_.size(); ++i) fields_[i] = {std::uint32_t((*names)[i]), r.u64()};
        return {};
    }

    Result<void> field_sets() {
        auto s = section("FIELDSETS");
        if (!s.ok()) return s.error();
        Cursor c = *s;
        const std::uint64_t count = c.u64();
        if (c.bad) return damaged("the field set section is cut short");
        auto indices = integers(c, count, 4);
        if (!indices.ok()) return indices.error();
        fieldSets_.reserve(indices->size());
        for (const std::int64_t v : *indices) fieldSets_.push_back(std::uint32_t(v));
        return {};
    }

    Result<void> paths() {
        auto s = section("PATHS");
        if (!s.ok()) return s.error();
        Cursor c = *s;
        const std::uint64_t total = c.u64(), encoded = c.u64();
        if (c.bad || encoded > total || total - encoded > 1) return damaged("the path section is cut short");
        auto indices = integers(c, encoded, 4);
        if (!indices.ok()) return indices.error();
        auto elements = integers(c, encoded, 4);
        if (!elements.ok()) return elements.error();
        auto jumps = integers(c, encoded, 4);
        if (!jumps.ok()) return jumps.error();
        if (!take(total * sizeof(PathNode))) return *error_;
        paths_.assign(std::size_t(total), PathNode{});

        // The tree is stored depth first. jumps: > 0 a child follows and the sibling is that far on; -1 only a child
        // follows; 0 only a sibling follows; -2 a leaf.
        struct Todo {
            std::uint64_t at;
            std::uint32_t parent;
            int depth;
        };
        std::vector<Todo> todo;
        if (encoded) todo.push_back({0, kNoIndex, 0});
        std::uint64_t visited = 0;
        while (!todo.empty()) {
            const Todo t = todo.back();
            todo.pop_back();
            if (t.at >= encoded || ++visited > encoded) return damaged("the path tree loops or leaves its arrays");
            const std::int64_t index = (*indices)[std::size_t(t.at)], element = (*elements)[std::size_t(t.at)],
                               jump = (*jumps)[std::size_t(t.at)];
            if (index < 0 || std::uint64_t(index) >= total || paths_[std::size_t(index)].present)
                return damaged("a path index is used twice or is out of range");
            PathNode& node = paths_[std::size_t(index)];
            node.present = true;
            node.parent = t.parent;
            node.depth = t.depth;
            if (t.parent != kNoIndex) {
                node.property = element < 0;
                const std::uint64_t token = std::uint64_t(element < 0 ? -element : element);
                if (token >= tokens_.size()) return damaged("a path names a token that does not exist");
                node.token = std::uint32_t(token);
            }
            const bool child = jump > 0 || jump == -1, sibling = jump >= 0;
            if (child) {
                if (t.depth >= kMaxDepth * 3) return damaged("paths nest too deep");
                if (sibling) todo.push_back({t.at + std::uint64_t(jump), t.parent, t.depth});
                todo.push_back({t.at + 1, std::uint32_t(index), t.depth + 1});
            } else if (sibling) {
                todo.push_back({t.at + 1, t.parent, t.depth});
            }
        }
        return {};
    }

    // The text of a path, for relationship targets and arcs. Variant selections are left out.
    std::string path_text(std::uint64_t index) {
        if (index >= paths_.size() || !paths_[std::size_t(index)].present) return {};
        std::vector<const PathNode*> chain;
        for (std::uint32_t at = std::uint32_t(index); at != kNoIndex && chain.size() <= std::size_t(kMaxDepth) * 3 + 1;
             at = paths_[at].parent)
            chain.push_back(&paths_[at]);
        // The size first: nothing is built that is too long or does not fit the budget.
        std::uint64_t size = 0;
        for (const PathNode* n : chain)
            if (n->parent != kNoIndex && (n->property || !tokens_[n->token].starts_with('{')))
                size += 1 + tokens_[n->token].size();
        if (size > kMaxPathBytes) {
            fail(damaged(std::format("a path is longer than {} bytes", kMaxPathBytes)));
            return {};
        }
        if (!take(size + sizeof(std::string))) return {};
        std::string out;
        out.reserve(std::size_t(size));
        for (std::size_t i = chain.size(); i-- > 0;) {
            const PathNode& n = *chain[i];
            if (n.parent == kNoIndex) continue;
            const std::string& token = tokens_[n.token];
            if (n.property)
                out += '.';
            else if (token.starts_with('{'))
                continue;
            else
                out += '/';
            out += token;
        }
        if (out.empty()) out = "/";
        return out;
    }

    // ---- values -------------------------------------------------------------------------------------------------

    std::string token(std::uint64_t index) {
        if (index >= tokens_.size()) {
            fail(damaged("a value names a token that does not exist"));
            return {};
        }
        // Charged before the copy: many values may name one long token.
        if (!take(tokens_[std::size_t(index)].size() + sizeof(std::string))) return {};
        return tokens_[std::size_t(index)];
    }
    std::string string(std::uint64_t index) {
        if (index >= strings_.size()) {
            fail(damaged("a value names a string that does not exist"));
            return {};
        }
        return token(strings_[std::size_t(index)]);
    }

    static Type type_of(std::uint64_t rep) { return Type((rep >> 48) & 0xFF); }
    static bool is_array(std::uint64_t rep) { return (rep >> 63) & 1; }
    static bool is_inlined(std::uint64_t rep) { return (rep >> 62) & 1; }
    static bool is_compressed(std::uint64_t rep) { return (rep >> 61) & 1; }

    ValuePtr value(std::uint64_t rep) {
        if (const auto it = cache_.find(rep); it != cache_.end()) return it->second;
        auto out = std::make_shared<Value>();
        take(sizeof(Value) + 32);
        if (!failed()) decode(rep, *out);
        if (failed()) *out = Value{};
        cache_.emplace(rep, out);
        return out;
    }

    void decode(std::uint64_t rep, Value& out) {
        const Type type = type_of(rep);
        const std::uint64_t payload = rep & kPayloadMask;
        if (type == Type::ValueBlock) return;
        out.array = is_array(rep);
        if (type == Type::String || type == Type::Token || type == Type::Asset) {
            out.kind = type == Type::Asset ? Value::Kind::Asset : Value::Kind::Text;
            if (!out.array) {
                if (is_inlined(rep)) {
                    out.texts.push_back(type == Type::String ? string(payload & 0xFFFFFFFFu)
                                                             : token(payload & 0xFFFFFFFFu));
                } else {
                    Cursor c{bytes_};
                    c.seek(payload);
                    const std::uint32_t index = c.u32();
                    if (c.bad) return fail(damaged("a value lies outside the file"));
                    out.texts.push_back(type == Type::Token ? token(index) : string(index));
                }
                return;
            }
            if (payload == 0) return;
            Cursor c{bytes_};
            c.seek(payload);
            const std::uint64_t count = array_count(c);
            if (c.bad || count > c.left() / 4) return fail(damaged("an array runs past the end of the file"));
            if (!take(count * sizeof(std::string))) return;
            out.texts.reserve(std::size_t(count));
            for (std::uint64_t i = 0; i < count && !failed(); ++i) {
                const std::uint32_t index = c.u32();
                out.texts.push_back(type == Type::Token ? token(index) : string(index));
            }
            return;
        }
        const std::optional<Shape> shape = numeric_shape(type);
        if (!shape) {
            out.kind = Value::Kind::Unsupported;
            return;
        }
        out.kind = Value::Kind::Number;
        out.width = shape->width;
        const bool matrix = type == Type::Matrix2d || type == Type::Matrix3d || type == Type::Matrix4d;
        if (!out.array) {
            if (!take(shape->width * sizeof(double))) return;
            if (is_inlined(rep)) return inlined(*shape, matrix, std::uint32_t(payload), out);
            Cursor c{bytes_};
            c.seek(payload);
            for (int i = 0; i < shape->width; ++i) out.numbers.push_back(scalar_value(c, shape->scalar));
            if (c.bad) return fail(damaged("a value lies outside the file"));
            return;
        }
        if (payload == 0) return;
        Cursor c{bytes_};
        c.seek(payload);
        const std::uint64_t count = array_count(c);
        if (c.bad) return fail(damaged("an array lies outside the file"));
        if (is_compressed(rep) && count >= 16 && shape->width == 1) return compressed_array(c, *shape, count, out);
        const std::uint64_t size = scalar_size(shape->scalar) * shape->width;
        if (count > c.left() / size) return fail(damaged("an array runs past the end of the file"));
        if (!take(count * shape->width * sizeof(double))) return;
        out.numbers.resize(std::size_t(count * shape->width));
        for (double& v : out.numbers) v = scalar_value(c, shape->scalar);
    }

    std::uint64_t array_count(Cursor& c) {
        if (minor_ < 5) c.u32();  // a rank that is always 1
        return minor_ < 7 ? c.u32() : c.u64();
    }

    void inlined(const Shape& shape, bool matrix, std::uint32_t payload, Value& out) {
        const std::uint8_t bytes[4] = {std::uint8_t(payload), std::uint8_t(payload >> 8), std::uint8_t(payload >> 16),
                                       std::uint8_t(payload >> 24)};
        if (matrix) {  // the diagonal, one signed byte each
            const int side = shape.width == 4 ? 2 : shape.width == 9 ? 3 : 4;
            out.numbers.assign(shape.width, 0.0);
            for (int i = 0; i < side; ++i) out.numbers[std::size_t(i * side + i)] = double(std::int8_t(bytes[i]));
            return;
        }
        const std::size_t size = scalar_size(shape.scalar);
        if (shape.width == 1) {
            // Wider types are inlined when a 4-byte form holds them exactly.
            switch (shape.scalar) {
                case Scalar::Double: out.numbers.push_back(double(std::bit_cast<float>(payload))); return;
                case Scalar::Int64: out.numbers.push_back(double(std::int32_t(payload))); return;
                case Scalar::UInt64: out.numbers.push_back(double(payload)); return;
                default: break;
            }
        }
        Cursor c{Bytes(bytes, 4)};
        if (size * shape.width <= 4) {  // the value's own bytes
            for (int i = 0; i < shape.width; ++i) out.numbers.push_back(scalar_value(c, shape.scalar));
            return;
        }
        for (int i = 0; i < shape.width && i < 4; ++i) out.numbers.push_back(double(std::int8_t(bytes[i])));
    }

    void compressed_array(Cursor& c, const Shape& shape, std::uint64_t count, Value& out) {
        const bool floating =
            shape.scalar == Scalar::Half || shape.scalar == Scalar::Float || shape.scalar == Scalar::Double;
        const bool integral = shape.scalar == Scalar::Int || shape.scalar == Scalar::UInt ||
                              shape.scalar == Scalar::Int64 || shape.scalar == Scalar::UInt64;
        if (!floating && !integral) return fail(damaged("an array of this type cannot be compressed"));
        std::uint8_t code = 0;
        std::vector<double> table;
        if (floating) {
            code = c.u8();
            if (code == 't') {
                const std::uint64_t size = c.u32();
                if (c.bad || size > c.left() / scalar_size(shape.scalar))
                    return fail(damaged("a lookup table runs past the end of the file"));
                if (!take(size * sizeof(double))) return;
                table.resize(std::size_t(size));
                for (double& v : table) v = scalar_value(c, shape.scalar);
            } else if (code != 'i') {
                return fail(damaged("a compressed array of reals has an unknown code"));
            }
        }
        const int width = shape.scalar == Scalar::Int64 || shape.scalar == Scalar::UInt64 ? 8 : 4;
        auto values = integers(c, count, width);
        if (!values.ok()) return fail(values.error());
        if (!take(count * sizeof(double))) return;
        out.numbers.reserve(values->size());
        for (const std::int64_t v : *values) {
            if (code == 't') {
                const std::uint64_t i = std::uint32_t(v);
                if (i >= table.size()) return fail(damaged("a compressed array points outside its table"));
                out.numbers.push_back(table[std::size_t(i)]);
            } else if (shape.scalar == Scalar::UInt) {
                out.numbers.push_back(double(std::uint32_t(v)));
            } else if (shape.scalar == Scalar::UInt64) {
                out.numbers.push_back(double(std::uint64_t(v)));
            } else {
                out.numbers.push_back(double(v));
            }
        }
    }

    // A count that each take at least `size` bytes of what follows.
    std::uint64_t counted(Cursor& c, std::uint64_t size) {
        const std::uint64_t count = c.u64();
        if (c.bad || count > c.left() / size) {
            c.bad = true;
            return 0;
        }
        if (!take(count * (sizeof(std::string) + 16))) return 0;
        return count;
    }

    Cursor at_value(std::uint64_t rep) {
        Cursor c{bytes_};
        c.seek(rep & kPayloadMask);
        return c;
    }

    void skip_dictionary(Cursor& c) {
        const std::uint64_t count = c.u64();
        for (std::uint64_t i = 0; i < count && !c.bad; ++i) {
            // Charged: one list may be read for many prims.
            if (!take(16)) return;
            c.u32();
            const std::uint64_t at = c.pos;
            c.jump();
            c.u64();
            if (c.pos <= at) c.bad = true;  // entries only move forward
        }
    }

    Arc arc(Cursor& c, bool payload) {
        Arc out;
        const std::uint32_t asset = c.u32(), prim = c.u32();
        if (c.bad) return out;
        if (asset < strings_.size()) out.asset = string(asset);
        out.prim = path_text(prim);
        if (out.prim == "/") out.prim.clear();
        if (!payload || minor_ >= 8) {
            out.offset = c.f64();
            out.scale = c.f64();
        }
        if (!payload) skip_dictionary(c);
        if (!std::isfinite(out.offset) || !(out.scale > 0) || !std::isfinite(out.scale)) {
            warn("a layer offset whose scale is 0 or less");
            out.offset = 0;
            out.scale = 1;
        }
        return out;
    }

    template <class T, class Read>
    void list_op(std::uint64_t rep, ListOp<T>& out, std::uint64_t itemSize, Read read) {
        Cursor c = at_value(rep);
        const std::uint8_t header = c.u8();
        out.isExplicit = (header & 0x1) != 0;
        auto items = [&](std::uint8_t bit, std::vector<T>* to) {
            if (!(header & bit)) return;
            const std::uint64_t count = counted(c, itemSize);
            for (std::uint64_t i = 0; i < count && !c.bad && !failed(); ++i) {
                T item = read(c);
                if (to) to->push_back(std::move(item));
            }
        };
        items(0x2, &out.explicitItems);
        items(0x4, &out.added);
        items(0x20, &out.prepended);
        items(0x40, &out.appended);
        items(0x8, &out.deleted);
        items(0x10, nullptr);  // a reorder
        if (c.bad) fail(damaged("a list runs past the end of the file"));
    }

    void paths_op(std::uint64_t rep, ListOp<std::string>& out) {
        if (type_of(rep) != Type::PathListOp) return;
        list_op(rep, out, 4, [&](Cursor& c) { return path_text(c.u32()); });
    }
    void strings_op(std::uint64_t rep, ListOp<std::string>& out) {
        if (type_of(rep) == Type::StringListOp)
            list_op(rep, out, 4, [&](Cursor& c) { return string(c.u32()); });
        else if (type_of(rep) == Type::TokenListOp)
            list_op(rep, out, 4, [&](Cursor& c) { return token(c.u32()); });
    }
    void arcs_op(std::uint64_t rep, ListOp<Arc>& out) {
        if (type_of(rep) == Type::ReferenceListOp) {
            list_op(rep, out, 8 + 16 + 8, [&](Cursor& c) { return arc(c, false); });
        } else if (type_of(rep) == Type::PayloadListOp) {
            list_op(rep, out, 8, [&](Cursor& c) { return arc(c, true); });
        } else if (type_of(rep) == Type::Payload) {
            Cursor c = at_value(rep);
            Arc a = arc(c, true);
            if (c.bad) return fail(damaged("a payload lies outside the file"));
            out.isExplicit = true;
            if (!a.asset.empty() || !a.prim.empty()) out.explicitItems.push_back(std::move(a));
        }
    }

    std::vector<std::string> token_vector(std::uint64_t rep, bool strings) {
        std::vector<std::string> out;
        Cursor c = at_value(rep);
        const std::uint64_t count = counted(c, 4);
        for (std::uint64_t i = 0; i < count && !failed(); ++i) {
            const std::uint32_t index = c.u32();
            out.push_back(strings ? string(index) : token(index));
        }
        if (c.bad) fail(damaged("a list of names runs past the end of the file"));
        return out;
    }

    void time_samples(std::uint64_t rep, std::vector<std::pair<double, ValuePtr>>& out) {
        if (type_of(rep) != Type::TimeSamples) return;
        Cursor c = at_value(rep);
        c.jump();
        const std::uint64_t timesRep = c.u64();
        if (c.bad) return fail(damaged("time samples lie outside the file"));
        // The times are an array of doubles or a vector of them (u64 count, then the values).
        ValuePtr times;
        std::vector<double> list;
        if (type_of(timesRep) == Type::DoubleVector) {
            Cursor t = at_value(timesRep);
            const std::uint64_t count = t.u64();
            if (t.bad || count > t.left() / 8) return fail(damaged("the sample times run past the end of the file"));
            if (!take(count * sizeof(double))) return;
            list.resize(std::size_t(count));
            for (double& v : list) v = t.f64();
        } else {
            times = value(timesRep);
            if (times->kind != Value::Kind::Number) return fail(damaged("the sample times are not numbers"));
            list = times->numbers;
        }
        c.jump();
        const std::uint64_t count = c.u64();
        if (c.bad || count != list.size() || count > c.left() / 8)
            return fail(damaged("time samples and their values do not match"));
        if (!take(count * 48)) return;
        for (std::uint64_t i = 0; i < count && !failed(); ++i) {
            const std::uint64_t valueRep = c.u64();
            if (type_of(valueRep) == Type::TimeSamples) return fail(damaged("time samples hold time samples"));
            if (std::isfinite(list[std::size_t(i)])) out.emplace_back(list[std::size_t(i)], value(valueRep));
        }
        std::stable_sort(out.begin(), out.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        out.erase(std::unique(out.begin(), out.end(), [](const auto& a, const auto& b) { return a.first == b.first; }),
                  out.end());
    }

    // ---- specs --------------------------------------------------------------------------------------------------

    struct Spec {
        std::uint64_t path = 0;
        std::uint32_t fieldSet = 0;
        std::uint32_t form = 0;
    };

    static constexpr std::uint32_t kAttribute = 1, kPrim = 6, kPseudoRoot = 7, kRelationship = 8, kVariant = 10;

    // The fields of one spec: (name, value rep).
    std::vector<std::pair<std::string_view, std::uint64_t>> fields_of(const Spec& spec) {
        std::vector<std::pair<std::string_view, std::uint64_t>> out;
        for (std::size_t i = spec.fieldSet; i < fieldSets_.size() && fieldSets_[i] != kNoIndex; ++i) {
            const std::uint32_t f = fieldSets_[i];
            if (f >= fields_.size() || fields_[f].token >= tokens_.size() || out.size() >= 256) {
                fail(damaged("a spec has fields that do not exist"));
                return out;
            }
            out.emplace_back(tokens_[fields_[f].token], fields_[f].rep);
        }
        take(out.size() * 16 + 16);
        return out;
    }

    // A name longer than kMaxNameBytes is refused: false, and the read fails.
    bool name_fits(std::string_view name) {
        if (name.size() <= kMaxNameBytes) return true;
        fail(damaged(std::format("a name is longer than {} bytes", kMaxNameBytes)));
        return false;
    }

    // The prim or variant spec a path names, made (with its parents) when the layer does not have it yet.
    PrimSpec* prim_at(Layer& layer, std::uint64_t index) {
        if (index >= paths_.size() || !paths_[std::size_t(index)].present) return nullptr;
        if (const auto it = prims_.find(index); it != prims_.end()) return it->second;
        const PathNode& node = paths_[std::size_t(index)];
        PrimSpec* out = nullptr;
        if (node.parent == kNoIndex) {
            out = &layer.root;
        } else if (!node.property) {
            PrimSpec* parent = prim_at(layer, node.parent);  // the depth is bounded in paths()
            if (!parent) return nullptr;
            const std::string& element = tokens_[node.token];
            if (auto r = budget_.take_spec(file_); !r.ok()) {
                fail(r.error());
                return nullptr;
            }
            if (!take(element.size() + sizeof(PrimSpec))) return nullptr;
            if (element.starts_with('{')) {  // {set=variant}
                const std::size_t equals = element.find('=');
                if (equals == std::string::npos || !element.ends_with('}')) {
                    fail(damaged("a variant path is malformed"));
                    return nullptr;
                }
                const std::string set = element.substr(1, equals - 1),
                                  chosen = element.substr(equals + 1, element.size() - equals - 2);
                if (!name_fits(set) || !name_fits(chosen)) return nullptr;
                if (chosen.empty()) return nullptr;  // the variant set itself
                auto& slot = variantSets_[{parent, set}];
                if (!slot) {
                    parent->variantSets.push_back(std::make_unique<VariantSetSpec>());
                    parent->variantSets.back()->name = set;
                    slot = parent->variantSets.back().get();
                }
                PrimSpec*& variant = variants_[{slot, chosen}];
                if (!variant) {
                    slot->variants.push_back(std::make_unique<PrimSpec>());
                    variant = slot->variants.back().get();
                    variant->name = chosen;
                }
                out = variant;
            } else {
                if (element.empty() || !name_fits(element)) return nullptr;
                out = &parent->add_child(element);
            }
        }
        if (out) prims_.emplace(index, out);
        return out;
    }

    Result<void> specs(Layer& layer) {
        auto s = section("SPECS");
        if (!s.ok()) return s.error();
        Cursor c = *s;
        const std::uint64_t count = c.u64();
        if (c.bad) return damaged("the spec section is cut short");
        auto paths = integers(c, count, 4);
        if (!paths.ok()) return paths.error();
        auto sets = integers(c, count, 4);
        if (!sets.ok()) return sets.error();
        auto forms = integers(c, count, 4);
        if (!forms.ok()) return forms.error();
        if (!take(count * sizeof(Spec))) return *error_;
        std::vector<Spec> all(std::size_t(count), Spec{});
        for (std::size_t i = 0; i < all.size(); ++i)
            all[i] = {std::uint64_t(std::uint32_t((*paths)[i])), std::uint32_t((*sets)[i]), std::uint32_t((*forms)[i])};

        // Prims first (their "primChildren" give the order), then properties.
        std::vector<std::pair<PrimSpec*, std::vector<std::string>>> orders;
        // A path has one spec: a second would add its "primChildren" order again, and they are applied to all children.
        std::set<const PrimSpec*> described;
        for (const Spec& spec : all) {
            if (spec.form != kPrim && spec.form != kPseudoRoot && spec.form != kVariant) continue;
            PrimSpec* prim = prim_at(layer, spec.path);
            if (failed()) return *error_;
            if (!prim) continue;
            if (!described.insert(prim).second) return damaged("a prim has two specs");
            if (spec.form == kPseudoRoot)
                layer_fields(layer, spec);
            else
                prim_fields(*prim, spec, orders);
            if (failed()) return *error_;
        }
        for (const Spec& spec : all) {
            if (spec.form != kAttribute && spec.form != kRelationship) continue;
            if (spec.path >= paths_.size() || !paths_[std::size_t(spec.path)].present) continue;
            const PathNode& node = paths_[std::size_t(spec.path)];
            if (!node.property || node.parent == kNoIndex) continue;
            PrimSpec* prim = prim_at(layer, node.parent);
            if (!prim) continue;
            if (!name_fits(tokens_[node.token])) return *error_;
            if (prim->property(tokens_[node.token])) return damaged("a property has two specs");
            if (!take(tokens_[node.token].size() + sizeof(Property))) return *error_;
            Property& p = prim->add_property(tokens_[node.token]);
            p.relationship = spec.form == kRelationship;
            property_fields(p, spec);
            if (failed()) return *error_;
        }
        for (auto& [prim, names] : orders) reorder(*prim, names);
        return {};
    }

    static void reorder(PrimSpec& prim, const std::vector<std::string>& names) {
        std::vector<std::unique_ptr<PrimSpec>> ordered;
        ordered.reserve(prim.children.size());
        for (const std::string& name : names) {
            const auto it = prim.childIndex.find(name);
            if (it != prim.childIndex.end() && prim.children[it->second])
                ordered.push_back(std::move(prim.children[it->second]));
        }
        for (auto& child : prim.children)
            if (child) ordered.push_back(std::move(child));
        prim.children = std::move(ordered);
        for (std::size_t i = 0; i < prim.children.size(); ++i) prim.childIndex[prim.children[i]->name] = i;
    }

    // A name of its own copy: one value may be the name of many specs, so every copy is charged.
    std::string name_value(std::uint64_t rep) {
        const ValuePtr v = value(rep);
        if (!name_fits(v->text()) || !take(v->text().size() + sizeof(std::string))) return {};
        return std::string(v->text());
    }
    std::optional<double> number_value(std::uint64_t rep) {
        const ValuePtr v = value(rep);
        if (v->kind != Value::Kind::Number || v->numbers.empty() || !std::isfinite(v->numbers[0])) return std::nullopt;
        return v->numbers[0];
    }

    void layer_fields(Layer& layer, const Spec& spec) {
        std::vector<std::string> subLayers;
        std::vector<std::pair<double, double>> offsets;
        for (const auto& [name, rep] : fields_of(spec)) {
            if (name == "defaultPrim") {
                layer.defaultPrim = name_value(rep);
            } else if (name == "upAxis") {
                layer.upAxis = name_value(rep);
            } else if (name == "metersPerUnit") {
                layer.metersPerUnit = number_value(rep);
            } else if (name == "timeCodesPerSecond") {
                layer.timeCodesPerSecond = number_value(rep);
            } else if (name == "framesPerSecond") {
                layer.framesPerSecond = number_value(rep);
            } else if (name == "startTimeCode") {
                layer.startTimeCode = number_value(rep);
            } else if (name == "endTimeCode") {
                layer.endTimeCode = number_value(rep);
            } else if (name == "subLayers" && type_of(rep) == Type::StringVector) {
                subLayers = token_vector(rep, true);
            } else if (name == "subLayerOffsets" && type_of(rep) == Type::LayerOffsetVector) {
                Cursor c = at_value(rep);
                const std::uint64_t count = counted(c, 16);
                for (std::uint64_t i = 0; i < count; ++i) {
                    const double offset = c.f64(), scale = c.f64();
                    offsets.emplace_back(offset, scale);
                }
                if (c.bad) fail(damaged("the sublayer offsets run past the end of the file"));
            } else if (name == "layerRelocates" || name == "relocates") {
                warn("relocates");
            }
        }
        for (std::size_t i = 0; i < subLayers.size(); ++i) {
            SubLayer sub{subLayers[i]};
            if (i < offsets.size()) {
                if (std::isfinite(offsets[i].first) && std::isfinite(offsets[i].second) && offsets[i].second > 0) {
                    sub.offset = offsets[i].first;
                    sub.scale = offsets[i].second;
                } else {
                    warn("a layer offset whose scale is 0 or less");
                }
            }
            layer.subLayers.push_back(std::move(sub));
        }
    }

    void prim_fields(PrimSpec& prim, const Spec& spec,
                     std::vector<std::pair<PrimSpec*, std::vector<std::string>>>& orders) {
        for (const auto& [name, rep] : fields_of(spec)) {
            if (failed()) return;
            if (name == "specifier") {
                const std::uint64_t v = rep & kPayloadMask;
                prim.specifier = v == 0 ? Specifier::Def : v == 2 ? Specifier::Class : Specifier::Over;
            } else if (name == "typeName") {
                prim.typeName = name_value(rep);
            } else if (name == "active" || name == "instanceable") {
                const bool v = number_value(rep).value_or(0) != 0;
                (name == "active" ? prim.active : prim.instanceable) = v;
            } else if (name == "displayName") {
                prim.displayName = name_value(rep);
            } else if (name == "references") {
                arcs_op(rep, prim.references);
            } else if (name == "payload") {
                arcs_op(rep, prim.payloads);
            } else if (name == "inheritPaths") {
                paths_op(rep, prim.inherits);
            } else if (name == "specializes") {
                paths_op(rep, prim.specializes);
            } else if (name == "variantSetNames") {
                strings_op(rep, prim.variantSetNames);
                const ListOp<std::string>& op = prim.variantSetNames;
                for (const auto* list : {&op.explicitItems, &op.prepended, &op.appended, &op.added})
                    for (const std::string& set : *list)
                        if (!name_fits(set)) return;
            } else if (name == "variantSelection" && type_of(rep) == Type::VariantSelectionMap) {
                Cursor c = at_value(rep);
                const std::uint64_t count = counted(c, 8);
                for (std::uint64_t i = 0; i < count && !failed(); ++i) {
                    const std::string set = string(c.u32()), chosen = string(c.u32());
                    if (!name_fits(set) || !name_fits(chosen)) return;
                    prim.variantSelections[set] = chosen;
                }
                if (c.bad) fail(damaged("the variant selections run past the end of the file"));
            } else if (name == "primChildren" && type_of(rep) == Type::TokenVector) {
                orders.emplace_back(&prim, token_vector(rep, false));
            } else if (name == "clips" || name == "clipSets") {
                warn("value clips");
            } else if (name == "relocates") {
                warn("relocates");
            }
        }
    }

    void property_fields(Property& p, const Spec& spec) {
        for (const auto& [name, rep] : fields_of(spec)) {
            if (failed()) return;
            if (name == "typeName") {
                p.typeName = name_value(rep);
            } else if (name == "default") {
                p.value = value(rep);
            } else if (name == "timeSamples") {
                time_samples(rep, p.samples);
            } else if (name == "connectionPaths" || name == "targetPaths") {
                paths_op(rep, p.targets);
            } else if (name == "interpolation") {
                p.interpolation = name_value(rep);
            } else if (name == "colorSpace") {
                p.colorSpace = name_value(rep);
            } else if (name == "elementSize") {
                const double v = number_value(rep).value_or(0);
                p.elementSize = v >= 1 && v <= 1024 ? int(v) : 0;
            } else if (name == "bindMaterialAs") {
                p.strongerThanDescendants = name_value(rep) == "strongerThanDescendants";
            } else if (name == "spline") {
                warn("animation splines");
            }
        }
    }

    Bytes bytes_;
    std::string_view file_;
    Budget& budget_;
    int major_ = 0, minor_ = 0;
    std::optional<Error> error_;
    std::vector<std::string> warnings_;
    std::map<std::string, std::pair<std::uint64_t, std::uint64_t>> sections_;
    std::vector<std::string> tokens_;
    std::vector<std::uint32_t> strings_, fieldSets_;
    std::vector<Field> fields_;
    std::vector<PathNode> paths_;
    std::unordered_map<std::uint64_t, ValuePtr> cache_;
    std::unordered_map<std::uint64_t, PrimSpec*> prims_;
    std::map<std::pair<PrimSpec*, std::string>, VariantSetSpec*> variantSets_;
    std::map<std::pair<VariantSetSpec*, std::string>, PrimSpec*> variants_;
};

}  // namespace

bool is_usdc(std::span<const std::uint8_t> bytes) {
    return bytes.size() >= 8 && std::memcmp(bytes.data(), "PXR-USDC", 8) == 0;
}

bool is_usda(std::span<const std::uint8_t> bytes) {
    std::size_t at = bytes.size() >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF ? 3 : 0;
    const std::string_view text(reinterpret_cast<const char*>(bytes.data()), bytes.size());
    return text.substr(at).starts_with("#usda ") || text.substr(at).starts_with("#sdf ");
}

bool is_zip(std::span<const std::uint8_t> bytes) {
    return bytes.size() >= 4 && std::memcmp(bytes.data(), "PK", 2) == 0 && (bytes[2] == 3 || bytes[2] == 5);
}

Result<std::unique_ptr<Layer>> read_usdc(std::span<const std::uint8_t> bytes, std::string_view file, Budget& budget) {
    return Reader(bytes, file, budget).read();
}

}  // namespace fa::usd
