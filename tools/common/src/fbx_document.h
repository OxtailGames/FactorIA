// The container of an FBX file, binary or ASCII, read into one tree of records (docs/assets/ASSETS_IMPORT.md, "FBX").
//
// A record has a name, a list of values and child records. Binary (7.x: 32-bit offsets before 7500, 64-bit from there on)
// and ASCII files give the same tree: an ASCII `Name: *N { a: ... }` array is the one array value a binary record holds.
// What the records mean is fbx_scene.h's business.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa::fbx {

struct Value {
    enum class Kind : std::uint8_t { Int, Real, Text, Raw, Ints, Reals };
    Kind kind = Kind::Int;
    std::int64_t i = 0;
    double d = 0.0;
    std::string text;  // Text, Raw
    std::vector<std::int64_t> ints;
    std::vector<double> reals;
};

struct Node {
    std::string name;
    std::vector<Value> values;
    std::vector<Node> children;

    // The first child of that name, or null.
    const Node* child(std::string_view childName) const;
    // Value `at` as a number (0 / `fallback` when it is missing or is no number), and as text ("" when it is no text).
    std::int64_t integer(std::size_t at = 0, std::int64_t fallback = 0) const;
    double number(std::size_t at = 0, double fallback = 0.0) const;
    const std::string& text(std::size_t at = 0) const;
};

struct Document {
    std::uint32_t version = 0;  // 7400 = FBX 7.4
    bool binary = false;
    Node root;  // its children are the top-level records
};

// How to get a file that is read, for the hint of every error about the file itself.
extern const char* const kExportAgain;

// Reads the bytes of a .fbx file. `file` names it in errors, which give the offset (binary) or the line (ASCII). Every
// size is checked before it is allocated; the arrays together stay within limits.maxDecompressedBytes and the records
// within 25 times limits.maxNodes. Versions before 7.0, encrypted files and files cut short are errors.
Result<Document> parse_document(std::span<const std::uint8_t> bytes, const ImportLimits& limits, std::string_view file);

}  // namespace fa::fbx
