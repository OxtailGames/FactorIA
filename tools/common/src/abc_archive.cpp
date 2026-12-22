// Ogawa groups and data blocks, and the object/property hierarchy an Alembic archive keeps in them (abc_archive.h).
#include "abc_archive.h"

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstring>
#include <type_traits>

#include "fa/core/fs.h"

namespace fa::abc {

namespace {

constexpr std::uint64_t kHeaderBytes = 16;
constexpr std::uint64_t kMaxChildren = std::uint64_t(1) << 22;
constexpr std::uint64_t kMaxTableBytes = std::uint64_t(64) << 20;  // groups and headers listed, together
constexpr std::size_t kMaxSamplings = 4096;
constexpr std::uint64_t kKeyBytes = 16;  // every sample starts with a hash of itself

std::uint64_t le(const std::uint8_t* p, int bytes) {
    std::uint64_t v = 0;
    for (int i = 0; i < bytes; ++i) v |= std::uint64_t(p[i]) << (8 * i);
    return v;
}

double f64_of(std::uint64_t bits) {
    double v;
    std::memcpy(&v, &bits, 8);
    return v;
}

float f32_of(std::uint32_t bits) {
    float v;
    std::memcpy(&v, &bits, 4);
    return v;
}

// IEEE 754 half precision.
float f16_of(std::uint32_t h) {
    const std::uint32_t sign = (h & 0x8000u) << 16;
    std::uint32_t exponent = (h >> 10) & 0x1fu, mantissa = h & 0x3ffu;
    if (exponent == 31) return f32_of(sign | 0x7f800000u | (mantissa << 13));
    if (exponent == 0) {
        if (mantissa == 0) return f32_of(sign);
        exponent = 1;
        while (!(mantissa & 0x400u)) {
            mantissa <<= 1;
            --exponent;  // wraps below zero and back when the bias is added
        }
        mantissa &= 0x3ffu;
    }
    return f32_of(sign | ((exponent + 112u) << 23) | (mantissa << 13));
}

std::uint32_t pod_bytes(Pod pod) {
    switch (pod) {
        case Pod::Bool:
        case Pod::Uint8:
        case Pod::Int8: return 1;
        case Pod::Uint16:
        case Pod::Int16:
        case Pod::Float16: return 2;
        case Pod::Uint32:
        case Pod::Int32:
        case Pod::Float32: return 4;
        case Pod::Uint64:
        case Pod::Int64:
        case Pod::Float64: return 8;
        case Pod::String:
        case Pod::WString: return 0;
    }
    return 0;
}

// A reader over the bytes of one header block.
struct Cursor {
    const std::vector<std::uint8_t>& data;
    std::size_t end;
    std::size_t at = 0;
    bool ok = true;

    bool more() const { return ok && at < end; }
    const std::uint8_t* take(std::size_t n) {
        if (!ok || n > end - at) {
            ok = false;
            return nullptr;
        }
        const std::uint8_t* p = data.data() + at;
        at += n;
        return p;
    }
    std::uint64_t number(int bytes) {
        const std::uint8_t* p = take(static_cast<std::size_t>(bytes));
        return p ? le(p, bytes) : 0;
    }
    std::string text(std::size_t n) {
        const std::uint8_t* p = take(n);
        return p ? std::string(reinterpret_cast<const char*>(p), n) : std::string();
    }
};

class BytesSource : public Source {
public:
    explicit BytesSource(std::span<const std::uint8_t> bytes) : bytes_(bytes) {}
    std::uint64_t size() const override { return bytes_.size(); }
    bool read(std::uint64_t offset, std::uint8_t* out, std::size_t count) override {
        if (offset > bytes_.size() || count > bytes_.size() - offset) return false;
        if (count) std::memcpy(out, bytes_.data() + offset, count);
        return true;
    }

private:
    std::span<const std::uint8_t> bytes_;
};

class FileSource : public Source {
public:
    FileSource(const std::filesystem::path& file) : in_(fs::os_path(file), std::ios::binary) {
        if (!in_) return;
        in_.seekg(0, std::ios::end);
        const std::streamoff end = in_.tellg();
        size_ = end > 0 ? static_cast<std::uint64_t>(end) : 0;
    }
    bool opened() const { return static_cast<bool>(in_); }
    std::uint64_t size() const override { return size_; }
    bool read(std::uint64_t offset, std::uint8_t* out, std::size_t count) override {
        in_.clear();
        in_.seekg(static_cast<std::streamoff>(offset), std::ios::beg);
        in_.read(reinterpret_cast<char*>(out), static_cast<std::streamsize>(count));
        return static_cast<std::size_t>(in_.gcount()) == count;
    }

private:
    fs::ReadStream in_;
    std::uint64_t size_ = 0;
};

}  // namespace

std::unique_ptr<Source> bytes_source(std::span<const std::uint8_t> bytes) {
    return std::make_unique<BytesSource>(bytes);
}

Result<std::unique_ptr<Source>> file_source(const std::filesystem::path& file) {
    auto source = std::make_unique<FileSource>(file);
    if (!source->opened())
        return make_error("Cannot open '" + fs::path_to_utf8(file) + "' for reading", "Check file permissions.");
    return std::unique_ptr<Source>(std::move(source));
}

double TimeSampling::time(std::uint64_t i) const {
    const std::uint64_t n = times.size();
    if (acyclic) return times[static_cast<std::size_t>(std::min<std::uint64_t>(i, n - 1))];
    return times[static_cast<std::size_t>(i % n)] + timePerCycle * static_cast<double>(i / n);
}

std::uint64_t Property::stored_index(std::uint64_t i) const {
    if (samples > 0) i = std::min<std::uint64_t>(i, samples - 1);
    if (i < firstChanged || (firstChanged == 0 && lastChanged == 0)) return 0;
    if (i >= lastChanged) return std::uint64_t(lastChanged) - firstChanged + 1;
    return i - firstChanged + 1;
}

std::string meta_value(std::string_view metadata, std::string_view key) {
    std::size_t at = 0;
    while (at < metadata.size()) {
        std::size_t end = metadata.find(';', at);
        if (end == std::string_view::npos) end = metadata.size();
        const std::string_view pair = metadata.substr(at, end - at);
        if (pair.size() > key.size() && pair.substr(0, key.size()) == key && pair[key.size()] == '=')
            return std::string(pair.substr(key.size() + 1));
        at = end + 1;
    }
    return {};
}

Error Archive::error(const std::string& what) const {
    return make_error(file_ + ": " + what,
                      "The file is damaged or incomplete: export it again from the program that made it.");
}

Result<std::vector<std::uint8_t>> Archive::block(std::uint64_t offset, std::uint64_t count) {
    if (offset > source_->size() || count > source_->size() - offset) return error("the file ends early (truncated)");
    std::vector<std::uint8_t> out(static_cast<std::size_t>(count));
    if (count && !source_->read(offset, out.data(), out.size())) return error("cannot be read");
    return out;
}

Result<std::uint64_t> Archive::word(std::uint64_t offset) {
    std::uint8_t bytes[8] = {};
    if (offset > source_->size() || source_->size() - offset < 8) return error("the file ends early (truncated)");
    if (!source_->read(offset, bytes, 8)) return error("cannot be read");
    return le(bytes, 8);
}

Result<std::uint64_t> Archive::child_count(Ref ref) {
    if (ref.is_data()) return error("data where a group should be");
    if (ref.offset() == 0) return std::uint64_t(0);
    if (ref.offset() < kHeaderBytes) return error("a group inside the header");
    auto count = word(ref.offset());
    if (!count.ok()) return count.error();
    if (count.value() > kMaxChildren || count.value() > (source_->size() - ref.offset() - 8) / 8)
        return error("a group with more children than the file holds");
    return count.value();
}

Result<Ref> Archive::child(Ref ref, std::uint64_t i) {
    auto count = child_count(ref);
    if (!count.ok()) return count.error();
    if (i >= count.value()) return error("a group is missing a child");
    auto value = word(ref.offset() + 8 + i * 8);
    if (!value.ok()) return value.error();
    return Ref{value.value()};
}

Result<std::vector<Ref>> Archive::group(Ref ref) {
    auto count = child_count(ref);
    if (!count.ok()) return count.error();
    tableBytes_ += 8 + count.value() * 8;
    if (tableBytes_ > kMaxTableBytes)
        return error("the hierarchy is larger than any real one (does it repeat itself?)");
    std::vector<Ref> out;
    if (count.value() == 0) return out;
    auto bytes = block(ref.offset() + 8, count.value() * 8);
    if (!bytes.ok()) return bytes.error();
    out.reserve(static_cast<std::size_t>(count.value()));
    for (std::size_t i = 0; i < static_cast<std::size_t>(count.value()); ++i)
        out.push_back(Ref{le(bytes.value().data() + i * 8, 8)});
    return out;
}

Result<std::pair<std::uint64_t, std::uint64_t>> Archive::data(Ref ref) {
    if (!ref.is_data()) return error("a group where data should be");
    if (ref.offset() == 0) return std::pair<std::uint64_t, std::uint64_t>{0, 0};
    if (ref.offset() < kHeaderBytes) return error("data inside the header");
    auto count = word(ref.offset());
    if (!count.ok()) return count.error();
    if (count.value() > source_->size() - ref.offset() - 8) return error("data past the end of the file (truncated)");
    return std::pair<std::uint64_t, std::uint64_t>{ref.offset() + 8, count.value()};
}

Result<std::vector<std::uint8_t>> Archive::header_data(Ref ref) {
    auto at = data(ref);
    if (!at.ok()) return at.error();
    tableBytes_ += at.value().second;
    if (at.value().second > kMaxTableBytes || tableBytes_ > kMaxTableBytes)
        return error("the hierarchy is larger than any real one (does it repeat itself?)");
    return block(at.value().first, at.value().second);
}

std::string Archive::indexed_metadata(std::uint32_t index, bool& ok) const {
    if (index >= indexed_.size()) {
        ok = false;
        return {};
    }
    return indexed_[index];
}

Result<std::unique_ptr<Archive>> Archive::open(std::unique_ptr<Source> source, std::string file,
                                               const ImportLimits& limits) {
    std::unique_ptr<Archive> archive(new Archive());
    Archive& a = *archive;
    a.source_ = std::move(source);
    a.file_ = std::move(file);
    a.limits_ = limits;
    const std::uint64_t size = a.source_->size();
    std::uint8_t head[16] = {};
    if (size >= 8 && a.source_->read(0, head, 8) && std::memcmp(head, "\x89HDF\r\n\x1a\n", 8) == 0)
        return make_error(a.file_ + ": an Alembic file in the old HDF5 container, which is not read",
                          "Export it again as Ogawa (the default of current programs; in an export window it may be "
                          "called \"format\" or \"file type\").");
    if (size < kHeaderBytes || !a.source_->read(0, head, kHeaderBytes) || std::memcmp(head, "Ogawa", 5) != 0)
        return make_error(a.file_ + ": not an Alembic (Ogawa) file",
                          "Export the animation as Alembic (.abc) with the Ogawa format.");
    if (head[5] != 0xff)
        return make_error(a.file_ + ": the file was never finished (the program writing it stopped before closing it)",
                          "Export it again and let the export end.");
    if (head[6] != 0 || head[7] != 1) return a.error("an Ogawa version that is not read");

    auto root = a.group(Ref{le(head + 8, 8)});
    if (!root.ok()) return root.error();
    if (root.value().size() < 6) return a.error("not an Alembic archive (its root group is too small)");
    const std::vector<Ref>& r = root.value();
    auto version = a.header_data(r[0]);
    if (!version.ok()) return version.error();
    if (version.value().size() != 4 || le(version.value().data(), 4) != 0)
        return a.error("an Alembic format version that is not read");
    auto metadata = a.header_data(r[3]);
    if (!metadata.ok()) return metadata.error();
    a.metadata_.assign(metadata.value().begin(), metadata.value().end());

    auto samplings = a.header_data(r[4]);
    if (!samplings.ok()) return samplings.error();
    {
        const std::vector<std::uint8_t>& bytes = samplings.value();
        Cursor c{bytes, bytes.size()};
        while (c.more()) {
            c.number(4);  // the largest sample count of the properties that use it
            TimeSampling sampling;
            sampling.timePerCycle = f64_of(c.number(8));
            const std::uint64_t n = c.number(4);
            if (!c.ok || n == 0 || n > (c.end - c.at) / 8 || a.samplings_.size() >= kMaxSamplings)
                return a.error("damaged time samplings");
            sampling.acyclic = sampling.timePerCycle >= DBL_MAX / 32.0;
            sampling.times.resize(static_cast<std::size_t>(n));
            for (std::size_t i = 0; i < sampling.times.size(); ++i) {
                sampling.times[i] = f64_of(c.number(8));
                if (!(std::fabs(sampling.times[i]) <= 1e12) || (i > 0 && !(sampling.times[i] >= sampling.times[i - 1])))
                    return a.error("damaged time samplings (times must be finite and not go back)");
            }
            if (!sampling.acyclic && !(sampling.timePerCycle > 0.0 && sampling.timePerCycle <= 1e9))
                return a.error("damaged time samplings (the length of a cycle)");
            a.samplings_.push_back(std::move(sampling));
        }
        if (!c.ok) return a.error("damaged time samplings");
    }
    if (a.samplings_.empty()) a.samplings_.push_back(TimeSampling{});

    auto indexed = a.header_data(r[5]);
    if (!indexed.ok()) return indexed.error();
    {
        const std::vector<std::uint8_t>& bytes = indexed.value();
        Cursor c{bytes, bytes.size()};
        a.indexed_.emplace_back();  // number 0 is "no metadata"
        while (c.more() && a.indexed_.size() < 256) {
            const std::size_t n = c.number(1);
            a.indexed_.push_back(c.text(n));
        }
        if (!c.ok) return a.error("damaged metadata table");
    }
    a.top_.name = "ABC";
    a.top_.group = r[2];
    return std::move(archive);
}

Result<std::vector<Object>> Archive::children(const Object& object) {
    auto refs = group(object.group);
    if (!refs.ok()) return refs.error();
    std::vector<Object> out;
    if (refs.value().size() < 2) return out;
    auto header = header_data(refs.value().back());
    if (!header.ok()) return header.error();
    const std::vector<std::uint8_t>& bytes = header.value();
    if (bytes.size() <= 32) return out;  // two hashes and no child
    Cursor c{bytes, bytes.size() - 32};
    while (c.more()) {
        Object child;
        child.name = c.text(c.number(4));
        const auto index = static_cast<std::uint32_t>(c.number(1));
        if (index == 0xff) {
            child.metadata = c.text(c.number(4));
        } else {
            child.metadata = indexed_metadata(index, c.ok);
        }
        if (!c.ok || child.name.empty() || out.size() + 2 >= refs.value().size())
            return error("damaged object headers below '" + object.name + "'");
        child.group = refs.value()[out.size() + 1];
        if (auto ok = check_import_limit(limits_, ImportLimit::Nodes, ++nodes_, file_, "objects and properties");
            !ok.ok())
            return ok.error();
        out.push_back(std::move(child));
    }
    if (!c.ok) return error("damaged object headers below '" + object.name + "'");
    return out;
}

Result<std::vector<Property>> Archive::properties(const Object& object) {
    auto count = child_count(object.group);
    if (!count.ok()) return count.error();
    if (count.value() == 0) return std::vector<Property>();
    auto compound = child(object.group, 0);
    if (!compound.ok()) return compound.error();
    return properties_of(compound.value());
}

Result<std::vector<Property>> Archive::properties(const Property& compound) {
    if (compound.kind != Property::Kind::Compound)
        return error("property '" + compound.name + "' should hold other properties");
    return properties_of(compound.group);
}

Result<std::vector<Property>> Archive::properties_of(Ref compound) {
    auto refs = group(compound);
    if (!refs.ok()) return refs.error();
    std::vector<Property> out;
    if (refs.value().empty()) return out;
    auto header = header_data(refs.value().back());
    if (!header.ok()) return header.error();
    Cursor c{header.value(), header.value().size()};
    while (c.more()) {
        Property p;
        const auto info = static_cast<std::uint32_t>(c.number(4));
        const std::uint32_t type = info & 3u, hint = (info >> 2) & 3u;
        if (!c.ok || hint == 3) return error("damaged property headers");
        const int width = 1 << hint;  // 1, 2 or 4 bytes
        if (type != 0) {
            p.kind = type == 1 ? Property::Kind::Scalar : Property::Kind::Array;
            const std::uint32_t pod = (info >> 4) & 15u;
            if (pod > static_cast<std::uint32_t>(Pod::WString)) return error("a property of an unknown type");
            p.pod = static_cast<Pod>(pod);
            p.extent = (info >> 12) & 0xffu;
            p.samples = static_cast<std::uint32_t>(c.number(width));
            if (info & 0x200u) {
                p.firstChanged = static_cast<std::uint32_t>(c.number(width));
                p.lastChanged = static_cast<std::uint32_t>(c.number(width));
            } else if (!(info & 0x800u) && p.samples > 0) {
                p.firstChanged = 1;
                p.lastChanged = p.samples - 1;
            }
            if (info & 0x100u) p.timeSampling = static_cast<std::uint32_t>(c.number(width));
            if (p.extent == 0 || p.firstChanged > p.lastChanged || (p.samples > 0 && p.lastChanged >= p.samples) ||
                p.timeSampling >= samplings_.size())
                return error("damaged property headers");
        }
        const std::uint32_t meta = (info >> 20) & 0xffu;
        p.name = c.text(c.number(width));
        if (meta == 0xff)
            p.metadata = c.text(c.number(width));
        else
            p.metadata = indexed_metadata(meta, c.ok);
        if (!c.ok || out.size() + 1 >= refs.value().size()) return error("damaged property headers");
        p.group = refs.value()[out.size()];
        if (auto ok = check_import_limit(limits_, ImportLimit::Nodes, ++nodes_, file_, "objects and properties");
            !ok.ok())
            return ok.error();
        out.push_back(std::move(p));
    }
    if (!c.ok) return error("damaged property headers");
    return out;
}

Result<std::pair<std::uint64_t, std::uint64_t>> Archive::sample(const Property& property, std::uint64_t i) {
    if (property.kind == Property::Kind::Compound || property.samples == 0)
        return error("property '" + property.name + "' has no samples");
    const std::uint64_t stored = property.stored_index(i);
    auto ref = child(property.group, property.kind == Property::Kind::Array ? stored * 2 : stored);
    if (!ref.ok()) return ref.error();
    auto at = data(ref.value());
    if (!at.ok()) return at.error();
    if (at.value().second != 0 && at.value().second < kKeyBytes)
        return error("damaged sample of property '" + property.name + "'");
    return at;
}

Result<std::uint64_t> Archive::sample_id(const Property& property, std::uint64_t i) {
    auto at = sample(property, i);
    if (!at.ok()) return at.error();
    return at.value().first;
}

Result<std::uint64_t> Archive::value_count(const Property& property, std::uint64_t i) {
    auto at = sample(property, i);
    if (!at.ok()) return at.error();
    const std::uint64_t width = pod_bytes(property.pod);
    if (width == 0) return error("property '" + property.name + "' is text, not numbers");
    const std::uint64_t bytes = at.value().second == 0 ? 0 : at.value().second - kKeyBytes;
    if (bytes % (width * property.extent) != 0) return error("damaged sample of property '" + property.name + "'");
    return bytes / width;
}

template <class T>
Result<std::vector<T>> Archive::values(const Property& property, std::uint64_t i, std::uint64_t maxValues) {
    auto count = value_count(property, i);
    if (!count.ok()) return count.error();
    if (count.value() > maxValues) return error("property '" + property.name + "' has more values than it may");
    std::vector<T> out;
    if (count.value() == 0) return out;
    auto at = sample(property, i);
    if (!at.ok()) return at.error();
    const std::uint32_t width = pod_bytes(property.pod);
    auto bytes = block(at.value().first + kKeyBytes, count.value() * width);
    if (!bytes.ok()) return bytes.error();
    out.resize(static_cast<std::size_t>(count.value()));
    for (std::size_t k = 0; k < out.size(); ++k) {
        const std::uint8_t* p = bytes.value().data() + k * width;
        const std::uint64_t raw = le(p, static_cast<int>(width));
        switch (property.pod) {
            case Pod::Bool:
            case Pod::Uint8:
            case Pod::Uint16:
            case Pod::Uint32:
            case Pod::Uint64: out[k] = static_cast<T>(raw); break;
            case Pod::Int8: out[k] = static_cast<T>(static_cast<std::int8_t>(raw)); break;
            case Pod::Int16: out[k] = static_cast<T>(static_cast<std::int16_t>(raw)); break;
            case Pod::Int32: out[k] = static_cast<T>(static_cast<std::int32_t>(raw)); break;
            case Pod::Int64: out[k] = static_cast<T>(static_cast<std::int64_t>(raw)); break;
            // ints() refuses these three before: a float that is not a number has no integer.
            case Pod::Float16: out[k] = static_cast<T>(f16_of(static_cast<std::uint32_t>(raw))); break;
            case Pod::Float32: out[k] = static_cast<T>(f32_of(static_cast<std::uint32_t>(raw))); break;
            case Pod::Float64: {
                const double v = f64_of(raw);
                if constexpr (std::is_same_v<T, float>)
                    out[k] = std::fabs(v) <= double(FLT_MAX) ? static_cast<float>(v) : 0.0f;
                else
                    out[k] = static_cast<T>(v);
                break;
            }
            case Pod::String:
            case Pod::WString: break;
        }
    }
    return out;
}

Result<std::vector<float>> Archive::floats(const Property& property, std::uint64_t i, std::uint64_t maxValues) {
    return values<float>(property, i, maxValues);
}

Result<std::vector<double>> Archive::doubles(const Property& property, std::uint64_t i, std::uint64_t maxValues) {
    return values<double>(property, i, maxValues);
}

Result<std::vector<std::int64_t>> Archive::ints(const Property& property, std::uint64_t i, std::uint64_t maxValues) {
    if (property.pod >= Pod::Float16) return error("property '" + property.name + "' should hold integers");
    return values<std::int64_t>(property, i, maxValues);
}

Result<std::string> Archive::text(const Property& property, std::uint64_t i, std::uint64_t maxBytes) {
    if (property.pod != Pod::String) return error("property '" + property.name + "' should hold text");
    auto at = sample(property, i);
    if (!at.ok()) return at.error();
    const std::uint64_t size = at.value().second == 0 ? 0 : at.value().second - kKeyBytes;
    if (size > maxBytes) return error("property '" + property.name + "' is longer than it may be");
    if (size == 0) return std::string();
    auto bytes = block(at.value().first + kKeyBytes, size);
    if (!bytes.ok()) return bytes.error();
    // Each string of a sample ends in a zero byte.
    const auto end = std::find(bytes.value().begin(), bytes.value().end(), std::uint8_t(0));
    return std::string(bytes.value().begin(), end);
}

}  // namespace fa::abc
