// OpenEXR (.exr) writer (fa/core/image_exr.h): one scanline part, the header attributes in alphabetical order, the
// chunks from the top line down.
#include <algorithm>
#include <bit>
#include <cfloat>
#include <cmath>
#include <format>
#include <new>

#include "fa/core/compress.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/image_exr.h"
#include "image_exr_internal.h"

namespace fa {

namespace {

using Bytes = std::vector<std::uint8_t>;

void put_u32(Bytes& out, std::uint32_t v) {
    for (int shift = 0; shift < 32; shift += 8) out.push_back(std::uint8_t(v >> shift));
}
void put_f32(Bytes& out, float v) { put_u32(out, std::bit_cast<std::uint32_t>(v)); }
void put_text(Bytes& out, std::string_view text) {
    for (char ch : text) out.push_back(std::uint8_t(ch));
    out.push_back(0);
}
void attribute(Bytes& out, std::string_view name, std::string_view type, const Bytes& value) {
    put_text(out, name);
    put_text(out, type);
    put_u32(out, std::uint32_t(value.size()));
    for (const std::uint8_t byte : value) out.push_back(byte);
}

Bytes header(const ImageF& image, const ExrWriteOptions& options) {
    Bytes out;
    put_u32(out, exr::kMagic);
    put_u32(out, 2);
    Bytes channels;
    for (const char name : std::string_view(image.channels == 4 ? "ABGR" : "BGR")) {
        put_text(channels, std::string_view(&name, 1));
        put_u32(channels, std::uint32_t(options.type == ExrPixelType::Half ? exr::kHalf : exr::kFloat));
        put_u32(channels, 0);  // pLinear and three reserved bytes
        put_u32(channels, 1);  // x sampling
        put_u32(channels, 1);  // y sampling
    }
    channels.push_back(0);
    attribute(out, "channels", "chlist", channels);
    if (!options.comments.empty())
        attribute(out, "comments", "string", Bytes(options.comments.begin(), options.comments.end()));
    const std::uint8_t compression = static_cast<std::uint8_t>(options.compression);
    attribute(out, "compression", "compression", Bytes(1, compression));
    Bytes window;
    put_u32(window, 0);
    put_u32(window, 0);
    put_u32(window, std::uint32_t(image.width - 1));
    put_u32(window, std::uint32_t(image.height - 1));
    attribute(out, "dataWindow", "box2i", window);
    attribute(out, "displayWindow", "box2i", window);
    attribute(out, "lineOrder", "lineOrder", Bytes(1, 0));
    Bytes one;
    put_f32(one, 1.0f);
    attribute(out, "pixelAspectRatio", "float", one);
    Bytes centre;
    put_f32(centre, 0.0f);
    put_f32(centre, 0.0f);
    attribute(out, "screenWindowCenter", "v2f", centre);
    attribute(out, "screenWindowWidth", "float", one);
    out.push_back(0);
    return out;
}

// One line of the file: each channel's samples together, in the order of the header (A, B, G, R).
void put_line(Bytes& raw, const ImageF& image, int y, ExrPixelType type) {
    const int components = image.channels;
    for (int k = components - 1; k >= 0; --k) {
        for (int x = 0; x < image.width; ++x) {
            const float* p = image.at(x, y);
            float v = p[k];
            if (components == 4 && k < 3) v *= std::isnan(p[3]) ? 0.0f : p[3];  // stored multiplied by the alpha
            if (type == ExrPixelType::Half) {
                const std::uint16_t half = exr::float_to_half(v);
                raw.push_back(std::uint8_t(half));
                raw.push_back(std::uint8_t(half >> 8));
            } else {
                put_f32(raw, v == v ? std::clamp(v, -FLT_MAX, FLT_MAX) : 0.0f);
            }
        }
    }
}

}  // namespace

Result<std::vector<std::uint8_t>> encode_exr(const ImageF& image, const ExrWriteOptions& options) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("An .exr image", Feature::Mesh3D, "it from the project");
    const bool sized = image.width >= 1 && image.height >= 1 && image.width <= kMaxImageFloatSide &&
                       image.height <= kMaxImageFloatSide && (image.channels == 3 || image.channels == 4);
    if (!sized || image_float_bytes(image.width, image.height, image.channels) > kMaxImageFloatBytes ||
        image.data.size() != std::size_t(image.width) * std::size_t(image.height) * std::size_t(image.channels))
        return make_error(std::format("Cannot write an EXR of {} x {} pixels with {} channels", image.width,
                                      image.height, image.channels),
                          std::format("Write an RGB or RGBA picture of at most {} pixels a side and {} MB.",
                                      kMaxImageFloatSide, kMaxImageFloatBytes >> 20));
    const ExrCompression compression = options.compression;
    if (compression != ExrCompression::None && compression != ExrCompression::Rle &&
        compression != ExrCompression::Zips && compression != ExrCompression::Zip)
        return make_error(std::format("Cannot write an EXR with {} compression", exr_compression_name(compression)),
                          "Write with ZIP (the default), ZIPS, RLE or none.");
    try {
        Bytes out = header(image, options);
        const int lines = compression == ExrCompression::Zip ? 16 : 1;
        const int chunks = (image.height + lines - 1) / lines;
        const std::size_t table = out.size();
        out.resize(table + std::size_t(chunks) * 8);
        Bytes raw;
        for (int chunk = 0; chunk < chunks; ++chunk) {
            const std::uint64_t offset = out.size();
            for (std::size_t b = 0; b < 8; ++b)
                out[table + std::size_t(chunk) * 8 + b] = std::uint8_t(offset >> (8 * b));
            raw.clear();
            const int first = chunk * lines;
            for (int y = first; y < std::min(first + lines, image.height); ++y) put_line(raw, image, y, options.type);
            put_u32(out, std::uint32_t(first));
            Bytes packed;
            if (compression == ExrCompression::Rle) {
                packed = exr::rle_encode(exr::predict(raw));
            } else if (compression != ExrCompression::None) {
                const Bytes filtered = exr::predict(raw);
                const std::string deflated =
                    zlib_compress(std::string_view(reinterpret_cast<const char*>(filtered.data()), filtered.size()));
                packed.assign(deflated.begin(), deflated.end());
            }
            // A chunk that does not shrink is stored as it is (a reader tells by its size).
            const Bytes& stored = compression == ExrCompression::None || packed.size() >= raw.size() ? raw : packed;
            put_u32(out, std::uint32_t(stored.size()));
            out.insert(out.end(), stored.begin(), stored.end());
        }
        return out;
    } catch (const std::bad_alloc&) {
        return make_error("Cannot write the EXR: not enough memory", "Write a smaller picture.");
    }
}

Result<void> save_exr(const ImageF& image, std::string_view path, const ExrWriteOptions& options) {
    auto bytes = encode_exr(image, options);
    if (!bytes) return bytes.error();
    return fs::write_bytes(path, bytes->data(), bytes->size());
}

}  // namespace fa
