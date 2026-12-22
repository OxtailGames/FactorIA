// One USD layer in memory, whatever container it came from, and the readers that build it. Private to the usd_*.cpp
// files.
//
//   usd_usda.cpp     the text form (.usda), with the line and column of what is wrong
//   usd_usdc.cpp     the binary "crate" form (.usdc)
//   usd_package.cpp  the .usdz package (a zip of stored entries), telling the forms apart, and finding the files a layer
//                    names (only inside the folder of the source or inside the package)
//   usd_stage.cpp    composition: sublayers, references, payloads, inherits, specializes and variant sets
//   usd_scene.cpp    the composed stage as a GltfScene
//
// Readers never trust their input: sizes are checked before anything is allocated (Budget), and nothing outside the
// bytes is read.
#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa::usd {

// The value of an attribute, a time sample or a metadata field. Numbers of every type are doubles (a float or an int of
// the file is exact in one); quaternions are x, y, z, w; matrices are 4, 9 or 16 numbers row by row, as USD writes
// them (for row vectors, so the 16 numbers are a column-major matrix for column vectors).
struct Value {
    enum class Kind : std::uint8_t {
        Block,        // `None`: the attribute has no value here, whatever a weaker layer says
        Number,       // bool, the integers, the reals, time codes, and vectors, quaternions and matrices of them
        Text,         // string and token
        Asset,        // asset paths
        Unsupported,  // a type the importer does not use (dictionaries, splines, path expressions)
    };
    Kind kind = Kind::Block;
    bool array = false;
    std::uint8_t width = 1;  // numbers in one element
    std::vector<double> numbers;
    std::vector<std::string> texts;

    std::size_t count() const {
        return kind == Kind::Number ? numbers.size() / std::max<std::size_t>(width, 1) : texts.size();
    }
    double number(std::size_t index = 0, double fallback = 0.0) const {
        return index < numbers.size() ? numbers[index] : fallback;
    }
    std::string_view text(std::size_t index = 0) const {
        return index < texts.size() ? std::string_view(texts[index]) : std::string_view();
    }
};
using ValuePtr = std::shared_ptr<const Value>;

// A list as a layer edits it: either it replaces what weaker layers say (`isExplicit`), or it prepends, appends, adds
// and deletes items.
template <class T>
struct ListOp {
    bool isExplicit = false;
    std::vector<T> explicitItems, prepended, appended, added, deleted;

    bool empty() const {
        return !isExplicit && prepended.empty() && appended.empty() && added.empty() && deleted.empty();
    }
};

// A reference or a payload.
struct Arc {
    std::string asset;                 // empty: a prim of the same layer stack
    std::string prim;                  // empty: the default prim of the layer
    double offset = 0.0, scale = 1.0;  // stage time = offset + scale * layer time

    bool operator==(const Arc&) const = default;
};

struct Property {
    bool relationship = false;
    std::string typeName;                              // "float3[]"; empty for a relationship
    ValuePtr value;                                    // the default; null when the layer authors none
    std::vector<std::pair<double, ValuePtr>> samples;  // time samples, by time
    ListOp<std::string> targets;                       // of a relationship, or the connections of an attribute
    // The metadata the importer reads.
    std::string interpolation;  // of a primvar or of normals; empty when not authored
    std::string colorSpace;
    int elementSize = 0;                   // 0 when not authored
    bool strongerThanDescendants = false;  // bindMaterialAs of a material binding
};

enum class Specifier : std::uint8_t { Def, Over, Class };

struct VariantSetSpec;

struct PrimSpec {
    std::string name;
    Specifier specifier = Specifier::Over;
    std::string typeName;
    std::optional<bool> active, instanceable;
    std::optional<std::string> displayName;  // the name a person gave it, when `name` could not hold it
    ListOp<Arc> references, payloads;
    ListOp<std::string> inherits, specializes, variantSetNames;
    std::map<std::string, std::string> variantSelections;
    std::vector<std::pair<std::string, Property>> properties;  // in the order the layer has them
    std::vector<std::unique_ptr<PrimSpec>> children;
    std::vector<std::unique_ptr<VariantSetSpec>> variantSets;
    std::map<std::string, std::size_t, std::less<>> childIndex, propertyIndex;

    const PrimSpec* child(std::string_view childName) const {
        const auto it = childIndex.find(childName);
        return it == childIndex.end() ? nullptr : children[it->second].get();
    }
    const Property* property(std::string_view propertyName) const {
        const auto it = propertyIndex.find(propertyName);
        return it == propertyIndex.end() ? nullptr : &properties[it->second].second;
    }
    // The child or property of that name, made when the spec does not have it yet.
    PrimSpec& add_child(std::string_view childName);
    Property& add_property(std::string_view propertyName);
};

struct VariantSetSpec {
    std::string name;
    std::vector<std::unique_ptr<PrimSpec>> variants;  // the name of each is the variant
};

struct SubLayer {
    std::string asset;
    double offset = 0.0, scale = 1.0;
};

struct Layer {
    PrimSpec root;  // the pseudo-root: its children are the root prims
    std::string defaultPrim, upAxis;
    std::optional<double> metersPerUnit, timeCodesPerSecond, framesPerSecond, startTimeCode, endTimeCode;
    std::vector<SubLayer> subLayers;
    std::vector<std::string> warnings;  // what the layer holds that is not read
};

// What reading one source may still allocate and create. Shared by every layer of the source.
struct Budget {
    ImportLimits limits;
    std::uint64_t valueBytes = 0;  // decoded values and decompressed sections
    std::uint64_t specs = 0;       // prim and variant specs

    // Counts `bytes` more, refusing them (before they are allocated) when the total passes maxDecompressedBytes.
    Result<void> take(std::uint64_t bytes, std::string_view file);
    Result<void> take_spec(std::string_view file);
};

// Prims nest at most this deep, in a layer and in the composed stage.
inline constexpr int kMaxDepth = 128;

// Names (of prims, properties, types, variant sets and variants) are at most this long, and paths (of prims and of
// files) this long: a name is copied into everything that uses it.
inline constexpr std::size_t kMaxNameBytes = 1024;
inline constexpr std::size_t kMaxPathBytes = 16384;

// The layer of a .usda text. `file` names it in errors.
Result<std::unique_ptr<Layer>> read_usda(std::string_view text, std::string_view file, Budget& budget);

// The layer of a .usdc file held in memory.
Result<std::unique_ptr<Layer>> read_usdc(std::span<const std::uint8_t> bytes, std::string_view file, Budget& budget);

// True for the first bytes of a .usdc file, a .usda text and a zip.
bool is_usdc(std::span<const std::uint8_t> bytes);
bool is_usda(std::span<const std::uint8_t> bytes);
bool is_zip(std::span<const std::uint8_t> bytes);

}  // namespace fa::usd
