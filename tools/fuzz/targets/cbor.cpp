// The CBOR reader of fa/core/cbor.h (cbor_decode) on bytes somebody else wrote, the format of Apple's App Attest attestation
// object. Every input is decoded, and an accepted one is walked to check what the reader promises: nesting and item counts
// inside the limits, every text string valid UTF-8, map keys integers or text and all different, and the typed accessors
// agreeing with the type. The seeds are the RFC 8949 Appendix A examples and a hand-built attestation object, so the
// mutations reach every major type, the float widths and each refusal.
//
// Input: byte 0 picks the limits (0 the defaults, 1 a tight set that the bombs reach quickly), the rest is the CBOR.
#include <cstddef>
#include <cstdint>
#include <span>

#include "fa/core/cbor.h"
#include "fa/core/strings.h"
#include "fuzz_support.h"

namespace {

using fa::CborLimits;
using fa::CborType;
using fa::CborValue;

struct Walk {
    std::uint64_t items = 0;
    std::uint32_t deepest = 0;
};

void walk(const CborValue& v, std::uint32_t depth, Walk& w) {
    ++w.items;
    switch (v.type()) {
        case CborType::Unsigned:
            if (!v.as_uint()) fa::fuzz::fail("as_uint of an Unsigned");
            return;
        case CborType::Negative:
            if (!v.as_int() || *v.as_int() >= 0) fa::fuzz::fail("as_int of a Negative");
            return;
        case CborType::Bytes:
            if (!v.as_bytes()) fa::fuzz::fail("as_bytes of a Bytes");
            return;
        case CborType::Text: {
            const auto text = v.as_text();
            if (!text || !fa::is_valid_utf8(*text)) fa::fuzz::fail("a Text item that is not valid UTF-8");
            return;
        }
        case CborType::Array: {
            w.deepest = depth + 1 > w.deepest ? depth + 1 : w.deepest;
            for (const CborValue& child : *v.array()) walk(child, depth + 1, w);
            return;
        }
        case CborType::Map: {
            w.deepest = depth + 1 > w.deepest ? depth + 1 : w.deepest;
            for (std::size_t i = 0; i < v.map_size(); ++i) {
                const CborValue& key = *v.map_key(i);
                const CborValue& value = *v.map_value(i);
                if (key.type() == CborType::Text) {
                    // The first entry with this text is this entry: a repeated key would find an earlier one.
                    if (v.find_text(*key.as_text()) != &value) fa::fuzz::fail("a repeated text map key");
                } else if (key.type() == CborType::Negative || key.type() == CborType::Unsigned) {
                    const auto asInt = key.as_int();
                    if (asInt && v.find_int(*asInt) != &value) fa::fuzz::fail("a repeated integer map key");
                } else {
                    fa::fuzz::fail("a map key that is not an integer or text");
                }
                walk(key, depth + 1, w);
                walk(value, depth + 1, w);
            }
            return;
        }
        case CborType::Tag:
            w.deepest = depth + 1 > w.deepest ? depth + 1 : w.deepest;
            if (!v.tag_number() || !v.tag_content()) fa::fuzz::fail("a Tag with no number or content");
            walk(*v.tag_content(), depth + 1, w);
            return;
        case CborType::False:
        case CborType::True:
            if (!v.as_bool()) fa::fuzz::fail("as_bool of a boolean");
            return;
        case CborType::Null:
            if (!v.is_null()) fa::fuzz::fail("is_null of a Null");
            return;
        case CborType::Float:
            if (!v.as_double()) fa::fuzz::fail("as_double of a Float");
            return;
    }
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0) return 0;
    CborLimits limits;
    if (data[0] == 1) {
        limits.maxInputBytes = 64;
        limits.maxDepth = 3;
        limits.maxItems = 50;
        limits.maxStringBytes = 16;
    }
    const auto result = fa::cbor_decode(std::span<const std::uint8_t>(data + 1, size - 1), limits);
    if (!result) return 0;
    Walk w;
    walk(*result, 0, w);
    if (w.items > limits.maxItems) fa::fuzz::fail("more items than maxItems");
    if (w.deepest > limits.maxDepth) fa::fuzz::fail("nesting deeper than maxDepth");
    return 0;
}
