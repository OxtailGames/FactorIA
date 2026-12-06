// A strict CBOR (RFC 8949) reader for bytes somebody else wrote: the attestation object of Apple's App Attest, which the
// validator server checks (fa/core/pubkey.h reads the certificates inside it).
//
// What it reads: unsigned and negative integers (64-bit: a negative below -2^63 is refused, not rounded), byte strings, text
// strings (must be valid UTF-8), arrays, maps (keys are integers or text; a repeated key is refused), tags (the tag number
// and the item under it), the simple values false, true and null, and half, single and double floats.
//
// What it refuses, with the byte offset and what to do: indefinite lengths (`0x5f`, `0x7f`, `0x9f`, `0xbf` and the break
// `0xff`; App Attest never uses them and a streaming reader is a larger attack surface), `undefined` and every other simple
// value, the reserved additional information 28 to 30, map keys that are not an integer or text, a repeated map key, text
// that is not UTF-8, a length that claims more bytes than the input has, and bytes left after the item (`cbor_decode`).
// The shortest form of a number is NOT required (the RFC allows decoders to accept longer ones).
//
// Every size is checked against CborLimits BEFORE it is allocated, so a few bytes cannot claim a gigabyte, a million nested
// arrays or a billion items: all limits are counts (never time) and the same on every machine. The defaults are far above a
// real attestation object (a few KB, 4 levels deep, under 100 items). They follow fa/core/pubkey.h's DER reader
// (kDerMaxSize, kDerMaxDepth, 100000 elements); the asset limits of fa/core/import_limits.h do not apply, because this is
// not an asset importer and a project setting must not loosen what a server accepts from the network.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/types.h"

namespace fa {

struct CborLimits {
    // Bytes of the whole input.
    std::uint64_t maxInputBytes = std::uint64_t(1) << 20;
    // Nested arrays, maps and tags (the top-level item is level 1 when it is one of them). Never above kCborDepthCeiling.
    std::uint32_t maxDepth = 16;
    // Data items in all: every integer, string, array, map key, map value and tag counts one.
    std::uint64_t maxItems = 100000;
    // Bytes of one byte string or text string.
    std::uint64_t maxStringBytes = std::uint64_t(1) << 20;
};

// The deepest nesting any CborLimits can ask for: the decoder recurses once per level, and a limit above this is lowered to it.
inline constexpr std::uint32_t kCborDepthCeiling = 64;

enum class CborType { Unsigned, Negative, Bytes, Text, Array, Map, Tag, False, True, Null, Float };

// One decoded item and everything under it. Strings are copied out of the input, so a value outlives its bytes. The
// accessors that need a type return an Error that says which type the item is when it is another one.
class CborValue {
public:
    CborType type() const { return type_; }
    // "unsigned integer", "byte string", "map" ...: for messages.
    const char* type_name() const;

    // Unsigned: the value. Any other type is an error.
    Result<std::uint64_t> as_uint() const;
    // Unsigned that fits int64, or a Negative: the value.
    Result<std::int64_t> as_int() const;
    // The views of as_bytes() and as_text() point into this item and live as long as the ROOT value that owns it: never
    // keep one past the CborValue, and never take one from a temporary (`cbor_decode(x)->as_text()` dangles at the `;`).
    Result<std::span<const std::uint8_t>> as_bytes() const;
    Result<std::string_view> as_text() const;  // valid UTF-8
    Result<bool> as_bool() const;              // False or True
    Result<double> as_double() const;          // any Float (a half or single is widened); may be NaN or infinite
    bool is_null() const { return type_ == CborType::Null; }

    // Array: its items. nullptr for any other type.
    const std::vector<CborValue>* array() const { return type_ == CborType::Array ? &items_ : nullptr; }

    // Map: the entries in the order they were written. Keys are Unsigned, Negative or Text, and all different.
    // map_size() is 0 for any other type.
    std::size_t map_size() const { return type_ == CborType::Map ? items_.size() / 2 : 0; }
    // nullptr when this is not a map or `index >= map_size()`.
    const CborValue* map_key(std::size_t index) const { return index < map_size() ? &items_[index * 2] : nullptr; }
    const CborValue* map_value(std::size_t index) const {
        return index < map_size() ? &items_[index * 2 + 1] : nullptr;
    }
    // The value under a text key or an integer key, nullptr when the key is absent or this is not a map. A linear search:
    // maps of real objects have a handful of entries.
    const CborValue* find_text(std::string_view key) const;
    const CborValue* find_int(std::int64_t key) const;

    // Tag: the tag number and the item under it (nullptr for any other type).
    Result<std::uint64_t> tag_number() const;
    const CborValue* tag_content() const { return type_ == CborType::Tag ? &items_.front() : nullptr; }

private:
    friend class CborReader;  // cbor.cpp: the decoder fills a value in
    CborType type_ = CborType::Null;
    // Unsigned: the value. Negative: the value is -1 - number_. Tag: the tag number.
    std::uint64_t number_ = 0;
    double float_ = 0;
    std::vector<std::uint8_t> bytes_;
    std::string text_;
    std::vector<CborValue> items_;  // Array: the items. Map: key, value, key, value... Tag: the one item.
};

// Decodes one item that is the whole input: bytes left after it are an error (so a message cannot hide a second item).
Result<CborValue> cbor_decode(std::span<const std::uint8_t> bytes, const CborLimits& limits = {});

}  // namespace fa
