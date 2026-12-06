// The strict CBOR reader of fa/core/cbor.h (RFC 8949).
#include "fa/core/cbor.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>
#include <unordered_set>

#include "fa/core/strings.h"

namespace fa {

namespace {

std::string at_byte(std::size_t offset) { return "CBOR at byte " + std::to_string(offset) + ": "; }

Error type_error(const CborValue& v, const char* wanted) {
    return make_error(std::string("this CBOR item is ") + v.type_name() + ", not " + wanted,
                      "Check the structure of the object (the attestation object is a map with the keys fmt, attStmt "
                      "and authData).");
}

}  // namespace

const char* CborValue::type_name() const {
    switch (type_) {
        case CborType::Unsigned: return "an unsigned integer";
        case CborType::Negative: return "a negative integer";
        case CborType::Bytes: return "a byte string";
        case CborType::Text: return "a text string";
        case CborType::Array: return "an array";
        case CborType::Map: return "a map";
        case CborType::Tag: return "a tagged item";
        case CborType::False: return "false";
        case CborType::True: return "true";
        case CborType::Null: return "null";
        case CborType::Float: return "a float";
    }
    return "an unknown item";
}

Result<std::uint64_t> CborValue::as_uint() const {
    if (type_ != CborType::Unsigned) return type_error(*this, "an unsigned integer");
    return number_;
}

Result<std::int64_t> CborValue::as_int() const {
    if (type_ == CborType::Unsigned) {
        if (number_ > std::uint64_t(INT64_MAX))
            return make_error("this CBOR integer " + std::to_string(number_) + " does not fit a signed 64-bit integer",
                              "Read it with as_uint().");
        return std::int64_t(number_);
    }
    if (type_ == CborType::Negative) return std::int64_t(-1) - std::int64_t(number_);  // number_ <= INT64_MAX: decoder
    return type_error(*this, "an integer");
}

Result<std::span<const std::uint8_t>> CborValue::as_bytes() const {
    if (type_ != CborType::Bytes) return type_error(*this, "a byte string");
    return std::span<const std::uint8_t>(bytes_);
}

Result<std::string_view> CborValue::as_text() const {
    if (type_ != CborType::Text) return type_error(*this, "a text string");
    return std::string_view(text_);
}

Result<bool> CborValue::as_bool() const {
    if (type_ == CborType::True) return true;
    if (type_ == CborType::False) return false;
    return type_error(*this, "true or false");
}

Result<double> CborValue::as_double() const {
    if (type_ != CborType::Float) return type_error(*this, "a float");
    return float_;
}

Result<std::uint64_t> CborValue::tag_number() const {
    if (type_ != CborType::Tag) return type_error(*this, "a tagged item");
    return number_;
}

const CborValue* CborValue::find_text(std::string_view key) const {
    if (type_ != CborType::Map) return nullptr;
    for (std::size_t i = 0; i + 1 < items_.size(); i += 2)
        if (items_[i].type_ == CborType::Text && items_[i].text_ == key) return &items_[i + 1];
    return nullptr;
}

const CborValue* CborValue::find_int(std::int64_t key) const {
    if (type_ != CborType::Map) return nullptr;
    for (std::size_t i = 0; i + 1 < items_.size(); i += 2) {
        const CborValue& k = items_[i];
        if (key >= 0 ? (k.type_ == CborType::Unsigned && k.number_ == std::uint64_t(key))
                     : (k.type_ == CborType::Negative && k.number_ == std::uint64_t(-(key + 1))))
            return &items_[i + 1];
    }
    return nullptr;
}

// ---- the decoder ----------------------------------------------------------------------------------------------------

class CborReader {
public:
    CborReader(std::span<const std::uint8_t> bytes, const CborLimits& limits)
        : in_(bytes), limits_(limits), maxDepth_(std::min(limits.maxDepth, kCborDepthCeiling)) {}

    Result<CborValue> run() {
        if (in_.size() > limits_.maxInputBytes)
            return make_error(
                "CBOR input is " + std::to_string(in_.size()) + " bytes, over the limit maxInputBytes = " +
                    std::to_string(limits_.maxInputBytes) + " (the size of the whole input)",
                "A real attestation object is a few KB; this is not one. CborLimits::maxInputBytes raises "
                "the limit for data you trust.");
        CborValue root;
        if (auto r = count_item(0); !r)
            return r.error();  // the root; a container counts its children when it declares them
        if (auto r = item(root, 0); !r) return r.error();
        if (pos_ != in_.size())
            return make_error(at_byte(pos_) + std::to_string(in_.size() - pos_) +
                                  " byte(s) follow the item, which ends at byte " + std::to_string(pos_),
                              "The input must be exactly one CBOR item; cut the extra bytes or the whole input was not "
                              "one object.");
        return root;
    }

private:
    std::span<const std::uint8_t> in_;
    const CborLimits& limits_;
    std::uint32_t maxDepth_;
    std::size_t pos_ = 0;
    std::uint64_t items_ = 0;

    std::size_t remaining() const { return in_.size() - pos_; }

    Error truncated(std::size_t at, std::uint64_t needed) const {
        return make_error(at_byte(at) + "the input ends: " + std::to_string(needed) + " more byte(s) are needed, " +
                              std::to_string(remaining()) + " are left",
                          "The object is cut short or its length fields are damaged; check how it was copied.");
    }

    // Reads `count` bytes (at most 8) big-endian.
    Result<std::uint64_t> read_be(std::size_t count) {
        if (remaining() < count) return truncated(pos_, count);
        std::uint64_t v = 0;
        for (std::size_t i = 0; i < count; ++i) v = (v << 8) | in_[pos_ + i];
        pos_ += count;
        return v;
    }

    Error unsupported(std::size_t at, const std::string& what, const std::string& hint) const {
        return make_error(at_byte(at) + what, hint);
    }

    // The argument of an item whose initial byte had additional information `info` (0 to 27).
    Result<std::uint64_t> argument(std::uint8_t info, std::size_t at) {
        if (info < 24) return std::uint64_t(info);
        if (info == 24) return read_be(1);
        if (info == 25) return read_be(2);
        if (info == 26) return read_be(4);
        if (info == 27) return read_be(8);
        return unsupported(at, "additional information " + std::to_string(info) + " is reserved by RFC 8949",
                           "Only 0 to 27 mean a length or a value; this is not CBOR or it is damaged.");
    }

    Result<void> count_item(std::size_t at) {
        if (items_ >= limits_.maxItems)
            return make_error(at_byte(at) + "more than " + std::to_string(limits_.maxItems) +
                                  " items, over the limit maxItems = " + std::to_string(limits_.maxItems) +
                                  " (data items in the whole input)",
                              "A real attestation object has under a hundred; this input is damaged or hostile. "
                              "CborLimits::maxItems raises the limit for data you trust.");
        ++items_;
        return {};
    }

    Result<void> item(CborValue& out, std::uint32_t depth) {
        const std::size_t start = pos_;
        if (remaining() == 0) return truncated(start, 1);
        const std::uint8_t initial = in_[pos_++];
        const std::uint8_t major = initial >> 5;
        const std::uint8_t info = initial & 0x1f;

        if (info == 31) {
            if (major == 7)
                return unsupported(start, "a break code (0xff) with no indefinite-length item to end",
                                   "The input is damaged or not CBOR.");
            if (major >= 2 && major <= 5)
                return unsupported(
                    start,
                    "an indefinite-length " +
                        std::string(major == 2   ? "byte string"
                                    : major == 3 ? "text string"
                                    : major == 4 ? "array"
                                                 : "map") +
                        " (initial byte 0x" + hex_byte(initial) + ")",
                    "This reader refuses indefinite lengths (App Attest never uses them); have the sender "
                    "write the definite length.");
            return unsupported(start, "initial byte 0x" + hex_byte(initial) + " is not well-formed CBOR",
                               "Additional information 31 only means an indefinite length or a break.");
        }

        if (major == 7) return simple_or_float(out, start, info);

        auto arg = argument(info, start);
        if (!arg) return arg.error();
        const std::uint64_t n = *arg;

        switch (major) {
            case 0:
                out.type_ = CborType::Unsigned;
                out.number_ = n;
                return {};
            case 1:
                if (n > std::uint64_t(INT64_MAX))
                    return unsupported(start, "the negative integer -1 - " + std::to_string(n) + " is below -2^63",
                                       "Integers are read as 64-bit values; a larger one is a big number (tag 3) the "
                                       "caller must read as bytes.");
                out.type_ = CborType::Negative;
                out.number_ = n;
                return {};
            case 2:
            case 3: return string(out, major == 3, n, start);
            case 4: return array(out, n, start, depth);
            case 5: return map(out, n, start, depth);
            default: return tag(out, n, start, depth);  // 6
        }
    }

    static std::string hex_byte(std::uint8_t b) {
        static const char digits[] = "0123456789abcdef";
        return std::string{digits[b >> 4], digits[b & 15]};
    }

    Result<void> string(CborValue& out, bool text, std::uint64_t n, std::size_t start) {
        if (n > limits_.maxStringBytes)
            return make_error(at_byte(start) + std::string(text ? "a text" : "a byte") + " string of " +
                                  std::to_string(n) + " bytes is over the limit maxStringBytes = " +
                                  std::to_string(limits_.maxStringBytes) + " (bytes of one string)",
                              "The length field is damaged or hostile. CborLimits::maxStringBytes raises the limit for "
                              "data you trust.");
        if (n > remaining()) return truncated(start, n);
        const auto* first = in_.data() + pos_;
        if (text) {
            std::string value(reinterpret_cast<const char*>(first), std::size_t(n));
            if (!is_valid_utf8(value))
                return unsupported(start, "a text string of " + std::to_string(n) + " bytes is not valid UTF-8",
                                   "CBOR text must be UTF-8; a byte string (major type 2) carries other bytes.");
            out.type_ = CborType::Text;
            out.text_ = std::move(value);
        } else {
            out.type_ = CborType::Bytes;
            out.bytes_.assign(first, first + n);
        }
        pos_ += std::size_t(n);
        return {};
    }

    // The items a container declares are counted when it declares them (and not again when they are read), before they exist
    // (resize): the memory the whole tree reserves is at most maxItems items, however the counts are nested.
    Result<void> declare(std::uint64_t children, std::size_t start) {
        if (children > limits_.maxItems - items_)
            return make_error(at_byte(start) + "a container declares " + std::to_string(children) +
                                  " more items, over the limit maxItems = " + std::to_string(limits_.maxItems) +
                                  " (data items in the whole input)",
                              "The count is damaged or hostile. CborLimits::maxItems raises the limit for data you "
                              "trust.");
        items_ += children;
        return {};
    }

    Result<void> enter(std::size_t start, std::uint32_t depth) {
        if (depth >= maxDepth_)
            return make_error(at_byte(start) + "nesting is deeper than the limit maxDepth = " +
                                  std::to_string(maxDepth_) + " (arrays, maps and tags inside each other)",
                              "A real attestation object nests 4 levels; this input is damaged or hostile. "
                              "CborLimits::maxDepth raises the limit for data you trust (up to " +
                                  std::to_string(kCborDepthCeiling) + ").");
        return {};
    }

    Result<void> array(CborValue& out, std::uint64_t n, std::size_t start, std::uint32_t depth) {
        if (auto r = enter(start, depth); !r) return r;
        // Every item takes at least one byte, so a count above the bytes left is a lie: refuse before reserving.
        if (n > remaining())
            return make_error(at_byte(start) + "an array claims " + std::to_string(n) + " items but only " +
                                  std::to_string(remaining()) + " byte(s) are left",
                              "The count is damaged, or the input is cut short.");
        if (auto r = declare(n, start); !r) return r;
        out.type_ = CborType::Array;
        out.items_.resize(std::size_t(n));
        for (auto& child : out.items_)
            if (auto r = item(child, depth + 1); !r) return r;
        return {};
    }

    Result<void> map(CborValue& out, std::uint64_t n, std::size_t start, std::uint32_t depth) {
        if (auto r = enter(start, depth); !r) return r;
        // Every entry takes at least two bytes (a key and a value).
        if (n > remaining() / 2)
            return make_error(at_byte(start) + "a map claims " + std::to_string(n) + " entries but only " +
                                  std::to_string(remaining()) + " byte(s) are left",
                              "The count is damaged, or the input is cut short.");
        if (auto r = declare(n * 2, start); !r) return r;  // n <= remaining / 2: no overflow
        out.type_ = CborType::Map;
        out.items_.resize(std::size_t(n) * 2);
        std::unordered_set<std::string> seen;
        for (std::size_t i = 0; i < out.items_.size(); i += 2) {
            const std::size_t keyAt = pos_;
            CborValue& key = out.items_[i];
            if (auto r = item(key, depth + 1); !r) return r;
            if (key.type_ != CborType::Unsigned && key.type_ != CborType::Negative && key.type_ != CborType::Text)
                return unsupported(keyAt, std::string("a map key is ") + key.type_name(),
                                   "Map keys must be integers or text strings.");
            std::string id;  // the key's type and value, one string each
            if (key.type_ == CborType::Text) {
                id = "t" + key.text_;
            } else {
                id = key.type_ == CborType::Unsigned ? "u" : "n";
                for (int shift = 56; shift >= 0; shift -= 8) id.push_back(char((key.number_ >> shift) & 0xff));
            }
            if (!seen.insert(std::move(id)).second)
                return unsupported(keyAt, "the map key " + describe_key(key) + " appears twice",
                                   "A map must not repeat a key: two readers could pick different values. The input is "
                                   "damaged or hostile.");
            if (auto r = item(out.items_[i + 1], depth + 1); !r) return r;
        }
        return {};
    }

    static std::string describe_key(const CborValue& key) {
        if (key.type_ == CborType::Text) return "\"" + key.text_.substr(0, 40) + "\"";
        if (key.type_ == CborType::Unsigned) return std::to_string(key.number_);
        return std::to_string(std::int64_t(-1) - std::int64_t(key.number_));  // number_ <= INT64_MAX
    }

    Result<void> tag(CborValue& out, std::uint64_t number, std::size_t start, std::uint32_t depth) {
        if (auto r = enter(start, depth); !r) return r;
        if (auto r = declare(1, start); !r) return r;
        out.type_ = CborType::Tag;
        out.number_ = number;
        out.items_.resize(1);
        return item(out.items_.front(), depth + 1);
    }

    Result<void> simple_or_float(CborValue& out, std::size_t start, std::uint8_t info) {
        switch (info) {
            case 20: out.type_ = CborType::False; return {};
            case 21: out.type_ = CborType::True; return {};
            case 22: out.type_ = CborType::Null; return {};
            case 25: {
                auto bits = read_be(2);
                if (!bits) return bits.error();
                out.type_ = CborType::Float;
                out.float_ = half_to_double(std::uint16_t(*bits));
                return {};
            }
            case 26: {
                auto bits = read_be(4);
                if (!bits) return bits.error();
                const std::uint32_t b32 = std::uint32_t(*bits);
                float f;
                std::memcpy(&f, &b32, sizeof f);
                out.type_ = CborType::Float;
                out.float_ = double(f);
                return {};
            }
            case 27: {
                auto bits = read_be(8);
                if (!bits) return bits.error();
                const std::uint64_t b64 = *bits;
                std::memcpy(&out.float_, &b64, sizeof b64);
                out.type_ = CborType::Float;
                return {};
            }
            case 23:
                return unsupported(start, "the simple value `undefined` (0xf7)",
                                   "Only false, true, null and floats are read.");
            default:
                return unsupported(start, "simple value (initial byte 0x" + hex_byte(std::uint8_t(0xe0 | info)) + ")",
                                   "Only false, true, null and floats are read; this is not an App Attest object.");
        }
    }

    static double half_to_double(std::uint16_t h) {
        const int exponent = (h >> 10) & 0x1f;
        const int mantissa = h & 0x3ff;
        double v;
        if (exponent == 0)
            v = std::ldexp(double(mantissa), -24);
        else if (exponent != 31)
            v = std::ldexp(double(mantissa + 1024), exponent - 25);
        else
            v = mantissa == 0 ? std::numeric_limits<double>::infinity() : std::nan("");
        return (h & 0x8000) ? -v : v;
    }
};

Result<CborValue> cbor_decode(std::span<const std::uint8_t> bytes, const CborLimits& limits) {
    return CborReader(bytes, limits).run();
}

}  // namespace fa
