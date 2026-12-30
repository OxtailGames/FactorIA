#include "fa/core/ktx2_file.h"

#include <algorithm>
#include <cstring>
#include <format>
#include <utility>

#include "fa/core/compress.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"

namespace fa {

namespace {

constexpr std::uint8_t kIdentifier[12] = {0xAB, 'K', 'T', 'X', ' ', '2', '0', 0xBB, 0x0D, 0x0A, 0x1A, 0x0A};
constexpr std::size_t kHeaderBytes = 80, kLevelBytes = 24;
constexpr std::uint32_t kSchemeNone = 0, kSchemeBasisLz = 1, kSchemeZstd = 2;
constexpr std::uint64_t kMaxSideTableBytes = 64 * 1024;  // the data format descriptor, and the key/value data read

std::uint32_t get32(const std::uint8_t* p) {
    return std::uint32_t(p[0]) | std::uint32_t(p[1]) << 8 | std::uint32_t(p[2]) << 16 | std::uint32_t(p[3]) << 24;
}
std::uint64_t get64(const std::uint8_t* p) { return std::uint64_t(get32(p)) | std::uint64_t(get32(p + 4)) << 32; }
void put32(std::vector<std::uint8_t>& out, std::size_t at, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out[at + std::size_t(i)] = std::uint8_t(v >> (8 * i));
}
void put64(std::vector<std::uint8_t>& out, std::size_t at, std::uint64_t v) {
    put32(out, at, std::uint32_t(v & 0xffffffffu));
    put32(out, at + 4, std::uint32_t(v >> 32));
}
void add32(std::vector<std::uint8_t>& out, std::uint32_t v) {
    out.resize(out.size() + 4);
    put32(out, out.size() - 4, v);
}

int side_at(int side, int level) { return std::max(side >> level, 1); }

Error damaged(std::string_view name, const std::string& what) {
    return make_error(std::string(name) + ": the KTX2 file is damaged: " + what,
                      "Export the project again (`factoria export` writes these files), or delete "
                      ".factoria/cache/mips to have it made again.");
}

// Exactly `size` bytes at `offset`, which the caller already checked against the file.
Result<std::vector<std::uint8_t>> read_exact(const Ktx2Reader& read, std::uint64_t offset, std::uint64_t size,
                                             std::string_view name) {
    auto bytes = read(offset, size);
    if (!bytes) return bytes.error();
    if (bytes->size() != size)
        return damaged(name, std::format("it ends before byte {} that its index points at", offset + size));
    return std::move(*bytes);
}

bool inside(std::uint64_t offset, std::uint64_t length, std::uint64_t fileSize) {
    return offset <= fileSize && length <= fileSize - offset;
}

// The value of `key` in a key/value block (entries: u32 length, key, NUL, value, padded to 4 bytes).
std::string find_value(const std::vector<std::uint8_t>& kvd, std::string_view key) {
    std::size_t at = 0;
    while (at + 4 <= kvd.size()) {
        const std::size_t length = get32(kvd.data() + at);
        if (length > kvd.size() - at - 4) break;
        const std::string_view entry(reinterpret_cast<const char*>(kvd.data()) + at + 4, length);
        if (const std::size_t nul = entry.find('\0'); nul != std::string_view::npos && entry.substr(0, nul) == key) {
            std::string_view value = entry.substr(nul + 1);
            while (!value.empty() && value.back() == '\0') value.remove_suffix(1);
            return std::string(value);
        }
        at += 4 + ((length + 3) & ~std::size_t(3));
    }
    return {};
}

}  // namespace

Ktx2Reader ktx2_file_reader(std::string path) {
    return [file = std::move(path)](std::uint64_t offset, std::uint64_t size) {
        return fs::read_range(file, offset, size);
    };
}

Ktx2Reader ktx2_memory_reader(const std::uint8_t* data, std::size_t size) {
    return [data, size](std::uint64_t offset, std::uint64_t count) -> Result<std::vector<std::uint8_t>> {
        const std::uint64_t from = std::min<std::uint64_t>(offset, size);
        const std::uint64_t take = std::min<std::uint64_t>(count, size - from);
        return std::vector<std::uint8_t>(data + from, data + from + take);
    };
}

bool is_raw_ktx2(const std::uint8_t* data, std::size_t size) {
    if (!data || size < kHeaderBytes || std::memcmp(data, kIdentifier, sizeof(kIdentifier)) != 0) return false;
    const std::uint32_t vk = get32(data + 12);
    return vk == 37 || vk == 43;
}

bool usable_texture_twin(const std::string& file) {
    if (!fs::exists(file)) return false;
    if (feature_on(player_features(), Feature::KTX2)) return true;
    const auto head = fs::read_range(file, 0, kHeaderBytes);
    return head && is_raw_ktx2(head->data(), head->size());
}

std::string picture_file(std::string_view path) {
    std::string file(path);
    if (file.empty() || fs::exists(file)) return file;
    const std::string twin = file + kTextureTwinExtension;
    if (fs::exists(twin)) {
        const auto head = fs::read_range(twin, 0, kHeaderBytes);
        if (head && is_raw_ktx2(head->data(), head->size())) return twin;
    }
    return file;
}

Result<Image> decode_raw_ktx2(const std::uint8_t* data, std::size_t size, const ImportLimits& limits,
                              std::string_view name) {
    const Ktx2Reader read = ktx2_memory_reader(data, size);
    const std::string what = name.empty() ? std::string("the KTX2 file") : std::string(name);
    auto info = read_ktx2_info(read, size, limits, what);
    if (!info) return info.error();
    auto levels = read_raw_levels(read, *info, 0, limits, what);
    if (!levels) return levels.error();
    Image out;
    out.width = levels->width;
    out.height = levels->height;
    out.rgba = std::move(levels->levels.front());
    return out;
}

Result<Ktx2Info> read_ktx2_info(const Ktx2Reader& read, std::uint64_t fileSize, const ImportLimits& limits,
                                std::string_view name) {
    if (fileSize < kHeaderBytes) return damaged(name, "it is shorter than a KTX2 header");
    auto head = read_exact(read, 0, kHeaderBytes, name);
    if (!head) return head.error();
    const std::uint8_t* h = head->data();
    if (std::memcmp(h, kIdentifier, sizeof(kIdentifier)) != 0) return damaged(name, "it does not start as a KTX2 file");
    Ktx2Info info;
    info.fileSize = fileSize;
    info.vkFormat = get32(h + 12);
    const std::uint32_t width = get32(h + 20), height = get32(h + 24), depth = get32(h + 28), layers = get32(h + 32),
                        faces = get32(h + 36), levels = get32(h + 40);
    info.scheme = get32(h + 44);
    info.dfdOffset = get32(h + 48);
    info.dfdLength = get32(h + 52);
    const std::uint32_t kvdOffset = get32(h + 56), kvdLength = get32(h + 60);
    info.sgdOffset = get64(h + 64);
    info.sgdLength = get64(h + 72);
    if (width == 0 || height == 0)
        return damaged(name, std::format("its header claims a picture of {} x {} pixels", width, height));
    if (auto fit = check_image_size(limits, std::int64_t(width), std::int64_t(height), name); !fit.ok())
        return fit.error();
    if (depth != 0 || layers > 1 || faces != 1) return damaged(name, "it is not a single 2D texture");
    if (info.vkFormat != 0 && !info.raw())
        return damaged(name, std::format("its pixel format (vkFormat {}) is neither RGBA8 nor Basis", info.vkFormat));
    if (info.scheme > kSchemeZstd || (info.raw() && info.scheme == kSchemeBasisLz))
        return damaged(name, std::format("its supercompression scheme {} is not one for its format", info.scheme));
    std::uint32_t sideBits = 0;
    for (std::uint32_t side = std::max(width, height); side > 0; side >>= 1) ++sideBits;
    if (levels == 0 || levels > sideBits)
        return damaged(name,
                       std::format("it claims {} mip levels for a picture of {} x {} pixels, which has at most {}",
                                   levels, width, height, sideBits));
    info.width = int(width);
    info.height = int(height);
    const std::uint64_t indexEnd = kHeaderBytes + kLevelBytes * std::uint64_t(levels);
    if (indexEnd > fileSize) return damaged(name, "its level index does not fit in the file");
    auto index = read_exact(read, kHeaderBytes, kLevelBytes * std::uint64_t(levels), name);
    if (!index) return index.error();
    info.levels.resize(levels);
    for (std::uint32_t i = 0; i < levels; ++i) {
        const std::uint8_t* e = index->data() + kLevelBytes * i;
        Ktx2Info::Level& l = info.levels[i];
        l.offset = get64(e);
        l.length = get64(e + 8);
        l.unpacked = get64(e + 16);
        if (l.offset < indexEnd || !inside(l.offset, l.length, fileSize))
            return damaged(name, std::format("mip level {} lies outside the file", i));
        // ETC1S says 0 unpacked bytes (BasisLZ); every other level says how long it is once unpacked.
        if (info.scheme == kSchemeNone && l.unpacked != l.length)
            return damaged(name, std::format("mip level {} stores another number of bytes than it unpacks to", i));
        if (info.raw()) {
            const std::uint64_t pixels = std::uint64_t(side_at(info.width, int(i))) * side_at(info.height, int(i));
            if (l.unpacked != pixels * 4)
                return damaged(name, std::format("mip level {} does not hold {} pixels", i, pixels));
            // A zstd frame of incompressible pixels is a little longer than they are, never twice.
            if (info.scheme == kSchemeZstd && (l.length == 0 || l.length > l.unpacked * 2 + 1024))
                return damaged(name, std::format("mip level {} has an impossible packed length", i));
        }
    }
    if (info.dfdLength > kMaxSideTableBytes || !inside(info.dfdOffset, info.dfdLength, fileSize))
        return damaged(name, "its data format descriptor lies outside the file");
    if (info.sgdLength > 0 && !inside(info.sgdOffset, info.sgdLength, fileSize))
        return damaged(name, "its supercompression data lies outside the file");
    if (kvdLength > 0 && kvdLength <= kMaxSideTableBytes && inside(kvdOffset, kvdLength, fileSize)) {
        auto kvd = read_exact(read, kvdOffset, kvdLength, name);
        if (!kvd) return kvd.error();
        info.source = find_value(*kvd, "faSource");
    }
    return info;
}

Result<Ktx2Pixels> read_raw_levels(const Ktx2Reader& read, const Ktx2Info& info, int first, const ImportLimits& limits,
                                   std::string_view name) {
    const int count = int(info.levels.size());
    if (!info.raw() || first < 0 || first >= count) return damaged(name, "it has no such mip level");
    std::uint64_t total = 0;
    for (int i = first; i < count; ++i) total += info.levels[std::size_t(i)].unpacked;
    if (auto fit = check_import_limit(limits, ImportLimit::DecompressedBytes, total, name,
                                      std::format("{} mip levels of RGBA8", count - first));
        !fit.ok())
        return fit.error();
    Ktx2Pixels out;
    out.width = side_at(info.width, first);
    out.height = side_at(info.height, first);
    out.levels.resize(std::size_t(count - first));
    for (int i = first; i < count; ++i) {
        const Ktx2Info::Level& l = info.levels[std::size_t(i)];
        auto bytes = read_exact(read, l.offset, l.length, name);
        if (!bytes) return bytes.error();
        std::vector<std::uint8_t>& level = out.levels[std::size_t(i - first)];
        if (info.scheme == kSchemeZstd) {
            level.resize(std::size_t(l.unpacked));
            if (auto ok = decompress_into(Codec::Zstd, *bytes, level); !ok.ok())
                return damaged(name, std::format("mip level {} does not unpack: {}", i, ok.error().message));
        } else {
            level = std::move(*bytes);
        }
    }
    const int lastWidth = side_at(info.width, count - 1), lastHeight = side_at(info.height, count - 1);
    if (std::max(lastWidth, lastHeight) <= 64) {  // for the average colour
        out.smallest.width = lastWidth;
        out.smallest.height = lastHeight;
        out.smallest.rgba = out.levels.back();
    }
    return out;
}

Result<std::vector<std::uint8_t>> slice_ktx2(const Ktx2Reader& read, const Ktx2Info& info, int first,
                                             std::string_view name) {
    const int count = int(info.levels.size());
    if (info.raw() || first < 0 || first >= count) return damaged(name, "it has no such mip level");
    const std::size_t levels = std::size_t(count - first);
    std::vector<std::uint8_t> out(kHeaderBytes + kLevelBytes * levels, 0);
    std::memcpy(out.data(), kIdentifier, sizeof(kIdentifier));
    put32(out, 16, 1);  // typeSize
    put32(out, 20, std::uint32_t(side_at(info.width, first)));
    put32(out, 24, std::uint32_t(side_at(info.height, first)));
    put32(out, 36, 1);  // faces
    put32(out, 40, std::uint32_t(levels));
    put32(out, 44, info.scheme);
    auto dfd = read_exact(read, info.dfdOffset, info.dfdLength, name);
    if (!dfd) return dfd.error();
    put32(out, 48, std::uint32_t(out.size()));
    put32(out, 52, info.dfdLength);
    out.insert(out.end(), dfd->begin(), dfd->end());
    if (info.scheme == kSchemeBasisLz) {
        // ETC1S global data: a 20 byte header, one 20 byte descriptor per level, then the codebooks every level shares.
        const std::uint64_t front = 20 + 20 * std::uint64_t(count);
        if (info.sgdLength < front || info.sgdLength > 64u * 1024 * 1024)
            return damaged(name, "its ETC1S global data has an impossible length");
        auto sgd = read_exact(read, info.sgdOffset, info.sgdLength, name);
        if (!sgd) return sgd.error();
        while (out.size() % 8 != 0) out.push_back(0);
        const std::size_t at = out.size();
        out.insert(out.end(), sgd->begin(), sgd->begin() + 20);
        out.insert(out.end(), sgd->begin() + 20 + 20 * std::ptrdiff_t(first), sgd->begin() + std::ptrdiff_t(front));
        out.insert(out.end(), sgd->begin() + std::ptrdiff_t(front), sgd->end());
        put64(out, 64, at);
        put64(out, 72, out.size() - at);
    }
    std::uint64_t total = 0;
    for (std::size_t i = levels; i-- > 0;) {  // smallest first, as the format stores them
        const Ktx2Info::Level& l = info.levels[std::size_t(first) + i];
        total += l.length;
        if (total > 512u * 1024 * 1024) return damaged(name, "its levels are longer than a texture can be");
        auto bytes = read_exact(read, l.offset, l.length, name);
        if (!bytes) return bytes.error();
        while (out.size() % 16 != 0) out.push_back(0);
        put64(out, kHeaderBytes + kLevelBytes * i, out.size());
        put64(out, kHeaderBytes + kLevelBytes * i + 8, l.length);
        put64(out, kHeaderBytes + kLevelBytes * i + 16, l.unpacked);
        out.insert(out.end(), bytes->begin(), bytes->end());
    }
    return out;
}

Result<std::vector<std::uint8_t>> encode_ktx2_rgba(const std::vector<Image>& chain, const RawKtx2Options& options) {
    if (chain.empty() || chain.size() > 31) return make_error("cannot write a KTX2 file without a picture");
    const int width = chain.front().width, height = chain.front().height;
    for (std::size_t i = 0; i < chain.size(); ++i)
        if (chain[i].width != side_at(width, int(i)) || chain[i].height != side_at(height, int(i)) ||
            chain[i].rgba.size() != std::size_t(chain[i].width) * std::size_t(chain[i].height) * 4)
            return make_error(std::format("cannot write a KTX2 file: level {} is not the size of a mip level", i));
    const std::uint32_t levels = std::uint32_t(chain.size());
    std::vector<std::uint8_t> out(kHeaderBytes + kLevelBytes * std::size_t(levels), 0);
    std::memcpy(out.data(), kIdentifier, sizeof(kIdentifier));
    put32(out, 12, options.srgb ? 43u : 37u);
    put32(out, 16, 1);
    put32(out, 20, std::uint32_t(width));
    put32(out, 24, std::uint32_t(height));
    put32(out, 36, 1);
    put32(out, 40, levels);
    put32(out, 44, options.zstd ? kSchemeZstd : kSchemeNone);

    // The data format descriptor KTX2 asks for: one basic block with four 8-bit samples.
    const std::size_t dfdAt = out.size();
    add32(out, 4 + 24 + 16 * 4);
    add32(out, 0);                                                  // Khronos, basic descriptor
    add32(out, 2u | (88u << 16));                                   // version 1.3, block size
    add32(out, 1u | (1u << 8) | ((options.srgb ? 2u : 1u) << 16));  // RGBSDA, BT.709, transfer
    add32(out, 0);                                                  // 1x1x1x1 texel block
    add32(out, 4);                                                  // bytes of plane 0
    add32(out, 0);
    const std::uint32_t channels[4] = {0, 1, 2, options.srgb ? 0x1Fu : 15u};  // alpha is linear in sRGB
    for (std::uint32_t c = 0; c < 4; ++c) {
        add32(out, (c * 8) | (7u << 16) | (channels[c] << 24));
        add32(out, 0);
        add32(out, 0);
        add32(out, 255);
    }
    put32(out, 48, std::uint32_t(dfdAt));
    put32(out, 52, std::uint32_t(out.size() - dfdAt));

    if (!options.source.empty()) {
        const std::size_t kvdAt = out.size();
        const std::string key = "faSource";
        add32(out, std::uint32_t(key.size() + 1 + options.source.size() + 1));
        out.insert(out.end(), key.begin(), key.end());
        out.push_back(0);
        out.insert(out.end(), options.source.begin(), options.source.end());
        out.push_back(0);
        while (out.size() % 4 != 0) out.push_back(0);
        put32(out, 56, std::uint32_t(kvdAt));
        put32(out, 60, std::uint32_t(out.size() - kvdAt));
    }

    for (std::uint32_t i = levels; i-- > 0;) {  // smallest first
        std::vector<std::uint8_t> packed;
        const std::vector<std::uint8_t>* bytes = &chain[i].rgba;
        if (options.zstd) {
            auto block = compress(chain[i].rgba, {Codec::Zstd, 3});
            if (!block) return block.error();
            packed = std::move(*block);
            bytes = &packed;
        }
        const std::size_t entry = kHeaderBytes + kLevelBytes * std::size_t(i);
        put64(out, entry, out.size());
        put64(out, entry + 8, bytes->size());
        put64(out, entry + 16, chain[i].rgba.size());
        out.insert(out.end(), bytes->begin(), bytes->end());
        while (out.size() % 4 != 0) out.push_back(0);
    }
    return out;
}

}  // namespace fa
