// Alembic files in their Ogawa container: groups and data blocks, the object and property hierarchy, time samplings and
// samples. Read by ranges (a cache is gigabytes), from a file or from bytes. What the objects mean (meshes, transforms)
// is abc_scene.h. Every offset, count and size of the file is checked, and the hierarchy is walked with a depth limit
// and budgets, so a damaged or hostile file (also one whose groups form cycles) is an error.
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa::abc {

// Where the bytes come from.
class Source {
public:
    virtual ~Source() = default;
    virtual std::uint64_t size() const = 0;
    // `count` bytes at `offset`, which the caller has checked to lie inside size(). False when they cannot be read.
    virtual bool read(std::uint64_t offset, std::uint8_t* out, std::size_t count) = 0;
};
// `bytes` must outlive the source.
std::unique_ptr<Source> bytes_source(std::span<const std::uint8_t> bytes);
Result<std::unique_ptr<Source>> file_source(const std::filesystem::path& file);

// A child of an Ogawa group: the offset of a group or of a data block. Offset 0 is an empty one.
struct Ref {
    std::uint64_t value = 0;
    bool is_data() const { return (value >> 63) != 0; }
    std::uint64_t offset() const { return value & 0x7fffffffffffffffULL; }
};

struct TimeSampling {
    bool acyclic = false;
    double timePerCycle = 1.0;
    std::vector<double> times{0.0};  // of the first cycle (acyclic: of every sample)
    // The time of sample `i`, in seconds.
    double time(std::uint64_t i) const;
};

enum class Pod : std::uint8_t {
    Bool,
    Uint8,
    Int8,
    Uint16,
    Int16,
    Uint32,
    Int32,
    Uint64,
    Int64,
    Float16,
    Float32,
    Float64,
    String,
    WString,
};

struct Property {
    enum class Kind : std::uint8_t { Compound, Scalar, Array };
    Kind kind = Kind::Compound;
    std::string name, metadata;
    Pod pod = Pod::Bool;
    std::uint32_t extent = 1;
    std::uint32_t samples = 0;  // how many the property has (a constant one stores one)
    std::uint32_t firstChanged = 0, lastChanged = 0;
    std::uint32_t timeSampling = 0;  // index in Archive::samplings()
    Ref group;
    // The number of the stored block that holds sample `i`: equal numbers are the same data.
    std::uint64_t stored_index(std::uint64_t i) const;
};

struct Object {
    std::string name, metadata;
    Ref group;
};

// The value of `key` in "key=value;key=value"; "" when it is not there.
std::string meta_value(std::string_view metadata, std::string_view key);

class Archive {
public:
    static constexpr int kMaxDepth = 128;

    // `file` names the source in errors.
    static Result<std::unique_ptr<Archive>> open(std::unique_ptr<Source> source, std::string file,
                                                 const ImportLimits& limits);

    const std::vector<TimeSampling>& samplings() const { return samplings_; }
    const std::string& metadata() const { return metadata_; }
    const std::string& file() const { return file_; }
    const ImportLimits& limits() const { return limits_; }
    const Object& top() const { return top_; }

    // The objects below `object`, in file order. Every object and property read counts against limits.maxNodes.
    Result<std::vector<Object>> children(const Object& object);
    // The properties of an object, or of a compound property.
    Result<std::vector<Property>> properties(const Object& object);
    Result<std::vector<Property>> properties(const Property& compound);

    // What identifies the data of sample `i` of a scalar or array property: samples with the same id are the same bytes
    // (files store a repeated sample once).
    Result<std::uint64_t> sample_id(const Property& property, std::uint64_t i);
    // The number of values (elements x extent) of sample `i`, without reading them.
    Result<std::uint64_t> value_count(const Property& property, std::uint64_t i);
    // Sample `i` of a numeric property, at most `maxValues` values. Any numeric type is converted.
    Result<std::vector<float>> floats(const Property& property, std::uint64_t i, std::uint64_t maxValues);
    Result<std::vector<double>> doubles(const Property& property, std::uint64_t i, std::uint64_t maxValues);
    Result<std::vector<std::int64_t>> ints(const Property& property, std::uint64_t i, std::uint64_t maxValues);
    // Sample `i` of a property holding one string of at most `maxBytes` bytes.
    Result<std::string> text(const Property& property, std::uint64_t i, std::uint64_t maxBytes);

    Error error(const std::string& what) const;

private:
    Archive() = default;
    Result<std::vector<std::uint8_t>> block(std::uint64_t offset, std::uint64_t count);
    Result<std::uint64_t> word(std::uint64_t offset);
    // How many children a group has; child `i` of it; all of them (counted against the budget).
    Result<std::uint64_t> child_count(Ref ref);
    Result<Ref> child(Ref ref, std::uint64_t i);
    Result<std::vector<Ref>> group(Ref ref);
    // The size of a data block, and where its bytes start.
    Result<std::pair<std::uint64_t, std::uint64_t>> data(Ref ref);
    Result<std::vector<std::uint8_t>> header_data(Ref ref);
    Result<std::pair<std::uint64_t, std::uint64_t>> sample(const Property& property, std::uint64_t i);
    Result<std::vector<Property>> properties_of(Ref compound);
    std::string indexed_metadata(std::uint32_t index, bool& ok) const;
    template <class T>
    Result<std::vector<T>> values(const Property& property, std::uint64_t i, std::uint64_t maxValues);

    std::unique_ptr<Source> source_;
    std::string file_, metadata_;
    ImportLimits limits_;
    std::vector<TimeSampling> samplings_;
    std::vector<std::string> indexed_;
    Object top_;
    std::uint64_t nodes_ = 0;       // objects and properties listed so far
    std::uint64_t tableBytes_ = 0;  // bytes of groups and header blocks listed so far
};

}  // namespace fa::abc
