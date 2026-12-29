// This translation unit owns the stb_image / stb_image_write implementations for the
// whole engine. Other modules must include the stb headers WITHOUT *_IMPLEMENTATION.
#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_WRITE_IMPLEMENTATION
#define STBI_NO_STDIO
#define STBI_WRITE_NO_STDIO
#define STBI_NO_HDR
// MSVC: no warnings from the vendored implementation compiled here (its flow-analysis warnings, such as C4701
// and C4702, are reported in this file under /WX; external/ is not edited).
#if defined(_MSC_VER)
#pragma warning(push, 0)
#endif
#include <stb_image.h>
#include <stb_image_write.h>
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

#include "fa/core/image.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <format>
#include <limits>
#include <new>
#include <stdexcept>

#include "fa/core/asset_manifest.h"
#include "fa/core/compress.h"
#include "fa/core/fs.h"
#include "fa/core/import_limits.h"
#include "fa/core/ktx2_file.h"
#include "fa/core/palette.h"
#include "fa/core/strings.h"
#include "compress_internal.h"

namespace fa {

Color Image::pixel(int x, int y) const {
    if (x < 0 || y < 0 || x >= width || y >= height) return Color{0, 0, 0, 0};
    const std::uint8_t* p = &rgba[(std::size_t(y) * width + x) * 4];
    return Color::rgba8(p[0], p[1], p[2], p[3]);
}

void Image::set_pixel(int x, int y, Color c) {
    if (x < 0 || y < 0 || x >= width || y >= height) return;
    std::uint8_t* p = &rgba[(std::size_t(y) * width + x) * 4];
    auto q = [](float v) { return std::uint8_t(saturate(v) * 255.0f + 0.5f); };
    p[0] = q(c.r);
    p[1] = q(c.g);
    p[2] = q(c.b);
    p[3] = q(c.a);
}

void Image::flip_vertical() {
    std::size_t stride = std::size_t(width) * 4;
    for (int y = 0; y < height / 2; ++y)
        std::swap_ranges(rgba.begin() + y * stride, rgba.begin() + (y + 1) * stride,
                         rgba.begin() + std::size_t(height - 1 - y) * stride);
}

namespace {

// What the header of a picture asks for, before stb_image allocates it: the sides and the pixels, then the bytes the decoder
// holds (its own channels at their depth, and the RGBA8 it converts to: the larger) against maxDecompressedBytes. 64-bit.
Result<void> check_picture(const ImportLimits& limits, int width, int height, int channels, bool sixteenBit,
                           std::string_view file) {
    if (auto fit = check_image_size(limits, width, height, file); !fit.ok()) return fit;
    const std::uint64_t w = std::uint64_t(width < 0 ? -std::int64_t(width) : width);
    const std::uint64_t h = std::uint64_t(height < 0 ? -std::int64_t(height) : height);
    const std::uint64_t perPixel =
        std::max<std::uint64_t>(4, std::uint64_t(std::max(channels, 1)) * (sixteenBit ? 2 : 1));
    const std::uint64_t pixels = w * h;  // within maxImagePixels, which is at most 2^53 (import_limits_from_json)
    const std::uint64_t bytes = pixels > UINT64_MAX / perPixel ? UINT64_MAX : pixels * perPixel;
    return check_import_limit(limits, ImportLimit::DecompressedBytes, bytes, file,
                              std::format("{} x {} pixels unpacked", w, h));
}

}  // namespace

Result<Image> decode_image(const std::uint8_t* data, std::size_t size, const ImportLimits& limits,
                           std::string_view file) {
    if (!data || size == 0 || size > std::size_t(std::numeric_limits<int>::max()))
        return make_error(size == 0 ? "Cannot decode image: the file is empty"
                                    : "Cannot decode image: the file is larger than 2 GB",
                          "Supported formats: PNG, JPG, TGA, BMP (also GIF/PSD first frame). "
                          "Re-export the file from your image editor.");
    if (is_raw_ktx2(data, size)) return decode_raw_ktx2(data, size, limits, file);  // the twin of a streamed texture
    if (size >= 4 && data[0] == 0x76 && data[1] == 0x2f && data[2] == 0x31 && data[3] == 0x01)  // OpenEXR (image_exr.h)
        return make_error(
            "Cannot decode image: this is an OpenEXR (.exr) picture, which holds floating point values, not "
            "an 8-bit image",
            "Use it where an HDR picture goes (a material's texture, the scene's environmentMap; keep the "
            "extension .exr), or save it as PNG from your image editor for an 8-bit use.");
    // The header says the size before anything is allocated: a file that claims more pixels than any GPU holds (a few
    // bytes of PNG header can claim 16384 x 16384 and more) is refused here, not after stb_image has asked for the memory.
    // A BMP header may carry a negative height (rows top-down), hence the absolute values.
    int hw = 0, hh = 0, hcomp = 0;
    if (stbi_info_from_memory(data, int(size), &hw, &hh, &hcomp))
        if (auto fit = check_picture(limits, hw, hh, hcomp, stbi_is_16_bit_from_memory(data, int(size)) != 0, file);
            !fit.ok())
            return fit.error();
    int w = 0, h = 0, comp = 0;
    unsigned char* px = stbi_load_from_memory(data, int(size), &w, &h, &comp, 4);
    if (!px) {
        const char* why = stbi_failure_reason();
        return make_error(std::string("Cannot decode image: ") + (why ? why : "unknown format"),
                          "Supported formats: PNG, JPG, TGA, BMP (also GIF/PSD first frame). Re-export the file from "
                          "your image editor.");
    }
    if (w <= 0 || h <= 0) {  // a BMP header may say "8 x 0", and stb_image answers with an empty picture
        stbi_image_free(px);
        return make_error(std::format("Cannot decode image: it is {} x {} pixels, a picture needs at least one in each "
                                      "direction",
                                      w, h),
                          "The file is damaged. Re-export it from your image editor.");
    }
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(px, px + std::size_t(w) * h * 4);
    stbi_image_free(px);
    return img;
}

Result<GrayImage16> decode_gray16(const std::uint8_t* data, std::size_t size, const ImportLimits& limits,
                                  std::string_view file) {
    if (!data || size == 0 || size > std::size_t(std::numeric_limits<int>::max()))
        return make_error(size == 0 ? "Cannot decode image: the file is empty"
                                    : "Cannot decode image: the file is larger than 2 GB",
                          "Use a 16-bit greyscale PNG. Re-export the file from your image editor.");
    if (is_raw_ktx2(data, size)) {  // the twin of an 8-bit picture: its luminance, widened as stb_image widens it
        auto img = decode_raw_ktx2(data, size, limits, file);
        if (!img) return img.error();
        GrayImage16 gray;
        gray.width = img->width;
        gray.height = img->height;
        gray.samples.resize(std::size_t(img->width) * std::size_t(img->height));
        for (std::size_t i = 0; i < gray.samples.size(); ++i) {
            const std::uint8_t* px = img->rgba.data() + i * 4;
            const unsigned y = (px[0] * 77u + px[1] * 150u + px[2] * 29u) >> 8;
            gray.samples[i] = std::uint16_t(y * 257u);
        }
        return gray;
    }
    int hw = 0, hh = 0, hcomp = 0;
    if (stbi_info_from_memory(data, int(size), &hw, &hh, &hcomp))
        if (auto fit = check_picture(limits, hw, hh, hcomp, stbi_is_16_bit_from_memory(data, int(size)) != 0, file);
            !fit.ok())
            return fit.error();
    const bool sixteen = stbi_is_16_bit_from_memory(data, int(size)) != 0;
    int w = 0, h = 0, comp = 0;
    stbi_us* px = stbi_load_16_from_memory(data, int(size), &w, &h, &comp, 1);
    if (!px) {
        const char* why = stbi_failure_reason();
        return make_error(std::string("Cannot decode image: ") + (why ? why : "unknown format"),
                          "Use a 16-bit greyscale PNG. Re-export the file from your image editor.");
    }
    if (w <= 0 || h <= 0) {
        stbi_image_free(px);
        return make_error(std::format("Cannot decode image: it is {} x {} pixels, a picture needs at least one in each "
                                      "direction",
                                      w, h),
                          "The file is damaged. Re-export it from your image editor.");
    }
    GrayImage16 img;
    img.width = w;
    img.height = h;
    img.sixteenBit = sixteen;
    img.samples.assign(px, px + std::size_t(w) * std::size_t(h));
    stbi_image_free(px);
    return img;
}

Result<GrayImage16> decode_channel16(const std::uint8_t* data, std::size_t size, int channel,
                                     const ImportLimits& limits, std::string_view file) {
    const std::string name = file.empty() ? std::string("the file") : std::string(file);
    constexpr const char* kFix = "Use a PNG (16 bits keep their precision). Re-export the file from your image editor.";
    if (channel < 0 || channel > 3)
        return make_error(std::format("{}: there is no channel {}", name, channel), "The channels are r, g, b and a.");
    if (!data || size == 0 || size > std::size_t(std::numeric_limits<int>::max()))
        return make_error(std::format("{}: cannot decode the image: {}", name,
                                      size == 0 ? "the file is empty" : "the file is larger than 2 GB"),
                          kFix);
    if (is_raw_ktx2(data, size)) {  // the twin of an 8-bit picture
        auto img = decode_raw_ktx2(data, size, limits, file);
        if (!img) return img.error();
        GrayImage16 out;
        out.width = img->width;
        out.height = img->height;
        out.samples.resize(std::size_t(img->width) * std::size_t(img->height));
        for (std::size_t i = 0; i < out.samples.size(); ++i)
            out.samples[i] = std::uint16_t(img->rgba[i * 4 + std::size_t(channel)] * 257u);
        return out;
    }
    int hw = 0, hh = 0, hcomp = 0;
    if (stbi_info_from_memory(data, int(size), &hw, &hh, &hcomp))
        if (auto fit = check_picture(limits, hw, hh, 4, stbi_is_16_bit_from_memory(data, int(size)) != 0, file);
            !fit.ok())
            return fit.error();
    const bool sixteen = stbi_is_16_bit_from_memory(data, int(size)) != 0;
    int w = 0, h = 0, comp = 0;
    stbi_us* px = stbi_load_16_from_memory(data, int(size), &w, &h, &comp, 4);
    if (!px) {
        const char* why = stbi_failure_reason();
        return make_error(std::format("{}: cannot decode the image: {}", name, why ? why : "unknown format"), kFix);
    }
    if (w <= 0 || h <= 0) {
        stbi_image_free(px);
        return make_error(std::format("{}: the image has no pixels", name), kFix);
    }
    GrayImage16 img;
    img.width = w;
    img.height = h;
    img.sixteenBit = sixteen;
    img.samples.resize(std::size_t(w) * std::size_t(h));
    for (std::size_t i = 0; i < img.samples.size(); ++i) img.samples[i] = px[i * 4 + std::size_t(channel)];
    stbi_image_free(px);
    return img;
}

Result<Image> load_image(std::string_view path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(picture_file(path));
    if (!bytes) return bytes.error();
    auto img = decode_image(bytes->data(), bytes->size(), limits, std::string(path));
    if (!img && is_import_limit_error(img.error())) return img.error();  // it names the file already
    if (!img) return make_error("'" + std::string(path) + "': " + img.error().message, img.error().hint);
    return img;
}

namespace {

// sRGB byte -> linear light (0..1) and back, for the mip chain of a colour texture that the GPU decodes as sRGB.
struct SrgbTables {
    static constexpr int kLinearSteps = 16384;
    float toLinear[256];
    std::uint8_t toByte[kLinearSteps + 1];
    SrgbTables() {
        for (int i = 0; i < 256; ++i) {
            const double c = double(i) / 255.0;
            toLinear[i] = float(c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4));
        }
        for (int i = 0; i <= kLinearSteps; ++i) {
            const double l = double(i) / double(kLinearSteps);
            const double c = l <= 0.0031308 ? l * 12.92 : 1.055 * std::pow(l, 1.0 / 2.4) - 0.055;
            toByte[i] = std::uint8_t(std::clamp(int(std::lround(c * 255.0)), 0, 255));
        }
    }
};
const SrgbTables& srgb_tables() {
    static const SrgbTables t;
    return t;
}

}  // namespace

void downsample_rows(const std::uint8_t* first, const std::uint8_t* second, int width, int halfWidth, bool srgb,
                     std::uint8_t* out) {
    const SrgbTables* tables = srgb ? &srgb_tables() : nullptr;
    for (int x = 0; x < halfWidth; ++x) {
        const int x0 = std::min(x * 2, width - 1), x1 = std::min(x * 2 + 1, width - 1);
        for (int c = 0; c < 4; ++c) {
            const std::uint8_t p00 = first[std::size_t(x0) * 4 + c], p01 = first[std::size_t(x1) * 4 + c],
                               p10 = second[std::size_t(x0) * 4 + c], p11 = second[std::size_t(x1) * 4 + c];
            std::uint8_t& to = out[std::size_t(x) * 4 + c];
            if (tables && c < 3) {  // the colour of an sRGB texture averages in linear light (alpha is not encoded)
                const float mean =
                    (tables->toLinear[p00] + tables->toLinear[p01] + tables->toLinear[p10] + tables->toLinear[p11]) *
                    0.25f;
                to = tables->toByte[std::clamp(int(mean * float(SrgbTables::kLinearSteps) + 0.5f), 0,
                                               SrgbTables::kLinearSteps)];
            } else {
                to = std::uint8_t((p00 + p01 + p10 + p11 + 2) / 4);
            }
        }
    }
}

std::vector<Image> mip_chain(Image base, bool srgb) {
    constexpr int kMaxMipLevels = 16;
    std::vector<Image> chain;
    const bool whole =
        base.width > 0 && base.height > 0 && base.rgba.size() >= std::size_t(base.width) * std::size_t(base.height) * 4;
    chain.push_back(std::move(base));
    while (whole && (chain.back().width > 1 || chain.back().height > 1) && int(chain.size()) < kMaxMipLevels) {
        const Image& prev = chain.back();
        const int w = prev.width, h = prev.height;
        Image next;
        next.width = std::max(1, w / 2);
        next.height = std::max(1, h / 2);
        next.rgba.resize(std::size_t(next.width) * next.height * 4);
        for (int y = 0; y < next.height; ++y) {
            const int y0 = std::min(y * 2, h - 1), y1 = std::min(y * 2 + 1, h - 1);
            downsample_rows(prev.rgba.data() + std::size_t(y0) * w * 4, prev.rgba.data() + std::size_t(y1) * w * 4, w,
                            next.width, srgb, next.rgba.data() + std::size_t(y) * next.width * 4);
        }
        chain.push_back(std::move(next));
    }
    return chain;
}

Result<ImageSize> ktx2_size(const std::uint8_t* data, std::size_t size) {
    // KTX2 header: the 12-byte identifier, then vkFormat, typeSize, pixelWidth, pixelHeight (little-endian u32).
    static const std::uint8_t magic[12] = {0xAB, 'K', 'T', 'X', ' ', '2', '0', 0xBB, 0x0D, 0x0A, 0x1A, 0x0A};
    if (size < 28 || std::memcmp(data, magic, sizeof(magic)) != 0)
        return make_error("Not a KTX2 file",
                          "A .ktx2 twin is written by `factoria export`; delete it and export again.");
    auto u32 = [&](std::size_t at) {
        return std::uint32_t(data[at]) | std::uint32_t(data[at + 1]) << 8 | std::uint32_t(data[at + 2]) << 16 |
               std::uint32_t(data[at + 3]) << 24;
    };
    const std::uint32_t w = u32(20), h = u32(24);
    if (w == 0 || h == 0 || w > 16384 || h > 16384)
        return make_error("The KTX2 file has an invalid size", "Export the texture again.");
    return ImageSize{int(w), int(h)};
}

Result<ImageSize> image_size(const std::uint8_t* data, std::size_t size) {
    if (is_raw_ktx2(data, size)) return ktx2_size(data, size);
    int w = 0, h = 0, comp = 0;
    const bool readable = data && size != 0 && size <= std::size_t(std::numeric_limits<int>::max()) &&
                          stbi_info_from_memory(data, int(size), &w, &h, &comp) && w > 0 && h > 0;
    if (!readable)
        return make_error("cannot read the image size",
                          "Supported formats: PNG, JPG, TGA, BMP. Re-export the file from your image editor.");
    return ImageSize{w, h};
}

Result<ImageSize> texture_size(std::string_view path) {
    std::string key = fs::normalize(path);
    if (key.empty()) key = path;
    auto of_file = [](const std::string& file) -> Result<ImageSize> {
        auto bytes = fs::read_bytes(file);
        if (!bytes) return bytes.error();
        if (fs::extension(file) == kTextureTwinExtension) return ktx2_size(bytes->data(), bytes->size());
        auto size = image_size(bytes->data(), bytes->size());
        if (!size) return make_error("'" + file + "': " + size.error().message, size.error().hint);
        return size;
    };
    if (fs::exists(key)) return of_file(key);
    if (const assets::PackedTexture packed = assets::packed_texture(key); !packed.atlas.empty())
        return ImageSize{packed.w, packed.h};
    const std::string twin = key + kTextureTwinExtension;
    if (fs::exists(twin)) return of_file(twin);
    return make_error("file not found: " + key);
}

std::vector<std::uint8_t> encode_png(const Image& img) {
    std::vector<std::uint8_t> out;
    if (img.empty()) return out;
    auto write = [](void* ctx, void* data, int size) {
        auto* v = static_cast<std::vector<std::uint8_t>*>(ctx);
        const auto* p = static_cast<const std::uint8_t*>(data);
        v->insert(v->end(), p, p + size);
    };
    stbi_write_png_to_func(write, &out, img.width, img.height, 4, img.rgba.data(), img.width * 4);
    return out;
}

std::vector<std::uint8_t> encode_png_gray8(int width, int height, const std::uint8_t* data) {
    std::vector<std::uint8_t> out;
    if (width < 1 || height < 1 || !data) return out;
    auto write = [](void* ctx, void* bytes, int size) {
        auto* v = static_cast<std::vector<std::uint8_t>*>(ctx);
        const auto* p = static_cast<const std::uint8_t*>(bytes);
        v->insert(v->end(), p, p + size);
    };
    stbi_write_png_to_func(write, &out, width, height, 1, data, width);
    return out;
}

std::vector<std::uint8_t> encode_png_rgb(const Image& img) {
    std::vector<std::uint8_t> out;
    if (img.empty()) return out;
    std::vector<std::uint8_t> rgb(std::size_t(img.width) * img.height * 3);
    for (std::size_t i = 0, n = std::size_t(img.width) * img.height; i < n; ++i) {
        rgb[i * 3 + 0] = img.rgba[i * 4 + 0];
        rgb[i * 3 + 1] = img.rgba[i * 4 + 1];
        rgb[i * 3 + 2] = img.rgba[i * 4 + 2];
    }
    auto write = [](void* ctx, void* data, int size) {
        auto* v = static_cast<std::vector<std::uint8_t>*>(ctx);
        const auto* p = static_cast<const std::uint8_t*>(data);
        v->insert(v->end(), p, p + size);
    };
    stbi_write_png_to_func(write, &out, img.width, img.height, 3, rgb.data(), img.width * 3);
    return out;
}

std::vector<std::uint8_t> encode_png_indexed(int width, int height, std::span<const std::uint8_t> indices,
                                             const Palette& palette) {
    std::vector<std::uint8_t> out;
    const std::size_t colors = palette.colors.size();
    if (width < 1 || height < 1 || colors == 0 || colors > kMaxPaletteColors) return out;
    const std::uint64_t pixels = std::uint64_t(width) * std::uint64_t(height);
    if (indices.size() != pixels) return out;
    for (std::uint8_t index : indices)
        if (index >= colors) return out;
    const int depth = colors <= 2 ? 1 : colors <= 4 ? 2 : colors <= 16 ? 4 : 8;
    const std::uint64_t rowBytes = (std::uint64_t(width) * std::uint64_t(depth) + 7) / 8;
    const std::uint64_t rawBytes =
        (rowBytes + 1) * std::uint64_t(height);  // each row is a filter byte and the packed pixels
    if (rawBytes > std::uint64_t(std::numeric_limits<int>::max()) / 2) return out;
    std::vector<std::uint8_t> raw(std::size_t(rawBytes), 0);  // filter type 0 (none) on every row
    const int perByte = 8 / depth;
    for (int y = 0; y < height; ++y) {
        std::uint8_t* row = &raw[std::size_t(y) * std::size_t(rowBytes + 1)] + 1;
        for (int x = 0; x < width; ++x) {
            const int shift = 8 - depth * (x % perByte + 1);
            row[x / perByte] = std::uint8_t(row[x / perByte] |
                                            (indices[std::size_t(y) * std::size_t(width) + std::size_t(x)] << shift));
        }
    }
    int zlen = 0;
    unsigned char* zlib = stbi_zlib_compress(raw.data(), int(raw.size()), &zlen, stbi_write_png_compression_level);
    if (!zlib) return out;
    auto be32 = [&](std::uint32_t v) {
        for (int shift = 24; shift >= 0; shift -= 8) out.push_back(std::uint8_t(v >> shift));
    };
    // length, tag, data, CRC of tag and data
    auto chunk = [&](const char* tag, const std::uint8_t* data, std::size_t size) {
        be32(std::uint32_t(size));
        const std::size_t from = out.size();
        out.insert(out.end(), tag, tag + 4);
        out.insert(out.end(), data, data + size);
        be32(stbiw__crc32(out.data() + from, int(size + 4)));
    };
    static const std::uint8_t signature[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    out.insert(out.end(), signature, signature + 8);
    const std::uint8_t header[13] = {std::uint8_t(width >> 24),
                                     std::uint8_t(width >> 16),
                                     std::uint8_t(width >> 8),
                                     std::uint8_t(width),
                                     std::uint8_t(height >> 24),
                                     std::uint8_t(height >> 16),
                                     std::uint8_t(height >> 8),
                                     std::uint8_t(height),
                                     std::uint8_t(depth),
                                     3,
                                     0,
                                     0,
                                     0};
    chunk("IHDR", header, sizeof(header));
    std::vector<std::uint8_t> plte;
    std::size_t transparent = 0;  // entries of tRNS: up to the last colour that is not opaque
    for (std::size_t i = 0; i < colors; ++i) {
        plte.push_back(palette.colors[i].r);
        plte.push_back(palette.colors[i].g);
        plte.push_back(palette.colors[i].b);
        if (palette.colors[i].a != 255) transparent = i + 1;
    }
    chunk("PLTE", plte.data(), plte.size());
    if (transparent > 0) {
        std::vector<std::uint8_t> trns;
        for (std::size_t i = 0; i < transparent; ++i) trns.push_back(palette.colors[i].a);
        chunk("tRNS", trns.data(), trns.size());
    }
    chunk("IDAT", zlib, std::size_t(zlen));
    STBIW_FREE(zlib);
    chunk("IEND", nullptr, 0);
    return out;
}

std::vector<std::uint8_t> encode_jpeg(const Image& img, int quality) {
    std::vector<std::uint8_t> out;
    if (img.empty()) return out;
    auto write = [](void* ctx, void* data, int size) {
        auto* v = static_cast<std::vector<std::uint8_t>*>(ctx);
        const auto* p = static_cast<const std::uint8_t*>(data);
        v->insert(v->end(), p, p + size);
    };
    stbi_write_jpg_to_func(write, &out, img.width, img.height, 4, img.rgba.data(),
                           std::clamp(quality, 1, 100));  // alpha ignored
    return out;
}

Result<void> save_png(const Image& img, std::string_view path) {
    if (img.empty()) return make_error("Cannot save an empty image to '" + std::string(path) + "'");
    std::vector<std::uint8_t> png = encode_png(img);
    if (png.empty()) return make_error("PNG encoding failed for '" + std::string(path) + "'");
    return fs::write_bytes(path, png.data(), png.size());
}

namespace {

struct PngChunk {
    std::size_t start = 0;  // the length field
    std::size_t data = 0;   // the first data byte
    std::size_t size = 0;   // data bytes
    char type[4] = {0, 0, 0, 0};
    std::size_t end() const { return data + size + 4; }  // past the CRC
    bool is(const char* t) const { return std::memcmp(type, t, 4) == 0; }
};

std::uint32_t png_be32(const std::uint8_t* p) {
    return (std::uint32_t(p[0]) << 24) | (std::uint32_t(p[1]) << 16) | (std::uint32_t(p[2]) << 8) | std::uint32_t(p[3]);
}

// The four letters of a chunk type for a message: a byte that is not a letter (a damaged file) is shown as \xNN.
std::string png_chunk_name(const PngChunk& c) {
    std::string out;
    for (char ch : c.type) {
        const unsigned char u = static_cast<unsigned char>(ch);
        if ((u >= 'A' && u <= 'Z') || (u >= 'a' && u <= 'z')) {
            out.push_back(ch);
        } else {
            static const char hex[] = "0123456789abcdef";
            out += "\\x";
            out.push_back(hex[u >> 4]);
            out.push_back(hex[u & 15]);
        }
    }
    return out;
}

// The chunks of `png` in order, up to and including IEND. `error` says why not when the bytes are not a whole PNG
// (the chunks found so far stay in `out`). Lengths are checked against the bytes in 64 bits before anything is read.
bool walk_png_chunks(std::span<const std::uint8_t> png, std::vector<PngChunk>& out, std::string& error) {
    static const std::uint8_t signature[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    if (png.size() < 8 || std::memcmp(png.data(), signature, 8) != 0) {
        error = "the bytes do not start with the PNG signature";
        return false;
    }
    std::size_t pos = 8;
    while (true) {
        if (png.size() - pos < 12) {  // pos <= size always: every step checks the chunk fits
            error = "the file ends inside a chunk header (it is cut short; no IEND)";
            return false;
        }
        PngChunk c;
        c.start = pos;
        c.data = pos + 8;
        const std::uint64_t len = png_be32(png.data() + pos);
        std::memcpy(c.type, png.data() + pos + 4, 4);
        if (len > 0x7FFFFFFFu || len + 12 > std::uint64_t(png.size() - pos)) {
            error = "a chunk '" + png_chunk_name(c) + "' says it has " + std::to_string(len) +
                    " bytes but the file ends first (it is cut short)";
            return false;
        }
        c.size = std::size_t(len);
        if (out.empty() && !c.is("IHDR")) {
            error = "the first chunk is not IHDR";
            return false;
        }
        out.push_back(c);
        pos = c.end();
        if (c.is("IEND")) return true;
    }
}

bool png_chunk_crc_ok(std::span<const std::uint8_t> png, const PngChunk& c) {
    if (c.size > 0x7FFFFFF0u) return false;  // the CRC routine counts bytes in an int: type + data must fit
    const std::uint32_t crc =
        std::uint32_t(stbiw__crc32(const_cast<std::uint8_t*>(png.data()) + c.start + 4, int(c.size + 4)));
    return crc == png_be32(png.data() + c.data + c.size);
}

// The keyword at the start of a tEXt, zTXt or iTXt chunk (up to its NUL), or an empty view when there is none in the data.
std::string_view png_chunk_keyword(std::span<const std::uint8_t> png, const PngChunk& c) {
    const char* d = reinterpret_cast<const char*>(png.data() + c.data);
    const void* nul = c.size ? std::memchr(d, 0, c.size) : nullptr;
    return nul ? std::string_view(d, std::size_t(static_cast<const char*>(nul) - d)) : std::string_view();
}

bool png_text_chunk(const PngChunk& c) { return c.is("tEXt") || c.is("zTXt") || c.is("iTXt"); }

}  // namespace

Result<void> png_text_set(std::vector<std::uint8_t>& png, std::string_view key, std::string_view value) {
    if (key.empty() || key.size() > 79 || key.front() == ' ' || key.back() == ' ')
        return make_error("A PNG text key has 1 to 79 characters and no leading or trailing space; got '" +
                              std::string(key) + "'",
                          "Use a key such as \"factoria.recipe\".");
    for (char ch : key)
        if (static_cast<unsigned char>(ch) < 32 || static_cast<unsigned char>(ch) > 126)
            return make_error("The PNG text key '" + std::string(key) + "' has a character that is not printable ASCII",
                              "Use letters, digits and punctuation only, such as \"factoria.recipe\".");
    if (value.find('\0') != std::string_view::npos)
        return make_error("The PNG text value for '" + std::string(key) + "' has a NUL character",
                          "Text chunks cannot hold NUL: store JSON text (it escapes control characters).");
    if (!is_valid_utf8(value))
        return make_error("The PNG text value for '" + std::string(key) + "' is not valid UTF-8",
                          "iTXt chunks hold UTF-8: convert the text first.");
    if (value.size() > 0x40000000u)
        return make_error("The PNG text value for '" + std::string(key) + "' is " + std::to_string(value.size()) +
                              " bytes, over the 1 GiB a chunk may hold here",
                          "Keep the text short: a recipe is a few kilobytes.");
    std::vector<PngChunk> chunks;
    std::string why;
    if (!walk_png_chunks(png, chunks, why))
        return make_error("Not a whole PNG: " + why, "Pass the bytes of a complete PNG file.");

    // iTXt: keyword, NUL, compression flag 0, compression method 0, language tag "" + NUL, translated keyword "" + NUL, text
    std::vector<std::uint8_t> body;
    body.insert(body.end(), key.begin(), key.end());
    body.insert(body.end(), {0, 0, 0, 0, 0});
    body.insert(body.end(), value.begin(), value.end());
    std::vector<std::uint8_t> chunk;
    chunk.reserve(body.size() + 12);
    auto be32 = [&](std::uint32_t v) {
        for (int shift = 24; shift >= 0; shift -= 8) chunk.push_back(std::uint8_t(v >> shift));
    };
    be32(std::uint32_t(body.size()));
    chunk.insert(chunk.end(), {'i', 'T', 'X', 't'});
    chunk.insert(chunk.end(), body.begin(), body.end());
    be32(std::uint32_t(stbiw__crc32(chunk.data() + 4, int(body.size() + 4))));

    std::vector<std::uint8_t> out;
    out.reserve(png.size() + chunk.size());
    out.insert(out.end(), png.begin(), png.begin() + 8);
    for (std::size_t i = 0; i < chunks.size(); ++i) {
        const PngChunk& c = chunks[i];
        const bool drop = png_text_chunk(c) && png_chunk_keyword(png, c) == key;
        if (!drop) out.insert(out.end(), png.begin() + std::ptrdiff_t(c.start), png.begin() + std::ptrdiff_t(c.end()));
        if (i == 0) out.insert(out.end(), chunk.begin(), chunk.end());  // right after IHDR
    }
    // Bytes after IEND are not a chunk: they stay where they were.
    out.insert(out.end(), png.begin() + std::ptrdiff_t(chunks.back().end()), png.end());
    png = std::move(out);
    return {};
}

Result<std::optional<std::string>> png_text_find(std::span<const std::uint8_t> png, std::string_view key) {
    if (key.empty()) return std::optional<std::string>();  // a PNG keyword has 1 to 79 bytes
    std::vector<PngChunk> chunks;
    std::string why;
    (void)walk_png_chunks(png, chunks, why);  // a cut file still gives the chunks before the cut
    for (const PngChunk& c : chunks) {
        if (!png_text_chunk(c)) continue;
        if (c.end() > png.size() || !png_chunk_crc_ok(png, c)) continue;
        const std::string_view name = png_chunk_keyword(png, c);
        if (name != key) continue;
        const char* d = reinterpret_cast<const char*>(png.data() + c.data);
        std::size_t at = name.size() + 1;  // past the keyword's NUL
        const std::string where = "the PNG chunk " + std::string(c.type, 4) + " '" + std::string(key) + "'";
        auto latin1 = [&](std::string_view text) {
            std::string out;
            for (char raw : text) {  // Latin-1 to UTF-8
                const unsigned char ch = static_cast<unsigned char>(raw);
                if (ch < 0x80) {
                    out.push_back(char(ch));
                } else {
                    out.push_back(char(0xC0 | (ch >> 6)));
                    out.push_back(char(0x80 | (ch & 0x3F)));
                }
            }
            return out;
        };
        auto inflate = [&](std::size_t from) -> Result<std::string> {
            // A text chunk holds a small document: a hostile file must not make a reader unpack a gigabyte.
            ImportLimits textLimits;
            textLimits.maxDecompressedBytes = std::uint64_t(16) << 20;
            auto r = zlib_decompress(std::string_view(d + from, c.size - from), 0, textLimits, where);
            if (!r.ok())
                return make_error(where + " is compressed and cannot be unpacked: " + r.error().message,
                                  "The chunk is damaged: write the text again, or remove it.");
            return *r;
        };
        if (c.is("tEXt")) return std::optional<std::string>(latin1(std::string_view(d + at, c.size - at)));
        if (c.is("zTXt")) {  // keyword NUL, compression method (0 = deflate), then the zlib stream of Latin-1 text
            if (at >= c.size || d[at] != 0)
                return make_error(where + " has a compression method that is not deflate",
                                  "Only method 0 (deflate) exists in the PNG spec; write the text again.");
            auto text = inflate(at + 1);
            if (!text.ok()) return text.error();
            return std::optional<std::string>(latin1(*text));
        }
        // iTXt: keyword NUL, compression flag, compression method, language tag NUL, translated keyword NUL, text
        if (at + 2 > c.size)
            return make_error(where + " is cut short before its text",
                              "The chunk is damaged: write the text again, or remove it.");
        const bool compressed = d[at] == 1;
        if (d[at] > 1 || (compressed && d[at + 1] != 0))
            return make_error(where + " has a compression flag or method the PNG spec does not define",
                              "Write the text again as uncompressed or deflate-compressed UTF-8.");
        at += 2;                                   // flag and method
        for (int field = 0; field < 2; ++field) {  // language tag, translated keyword: each ends in a NUL
            const void* nul = at < c.size ? std::memchr(d + at, 0, c.size - at) : nullptr;
            if (!nul) {
                at = c.size + 1;
                break;
            }
            at = std::size_t(static_cast<const char*>(nul) - d) + 1;
        }
        if (at > c.size)
            return make_error(where + " is cut short before its text",
                              "The chunk is damaged: write the text again, or remove it.");
        if (!compressed) return std::optional<std::string>(std::string(d + at, c.size - at));
        auto text = inflate(at);
        if (!text.ok()) return text.error();
        return std::optional<std::string>(std::move(*text));
    }
    return std::optional<std::string>();
}

std::optional<std::string> png_text_get(std::span<const std::uint8_t> png, std::string_view key) {
    auto r = png_text_find(png, key);
    return r.ok() ? std::move(*r) : std::optional<std::string>();
}

namespace {

// One axis of a separable resample: for every destination index, the source indices and their weights (summing to 1).
struct Tap {
    int index;
    float weight;
};

std::vector<std::vector<Tap>> make_taps(int srcN, int dstN) {
    std::vector<std::vector<Tap>> taps;
    taps.resize(std::size_t(dstN));
    const double scale = double(srcN) / double(dstN);  // source pixels per destination pixel
    for (int i = 0; i < dstN; ++i) {
        std::vector<Tap>& t = taps[std::size_t(i)];
        if (dstN < srcN) {
            // Area average: destination pixel i covers the source interval [i * scale, (i + 1) * scale).
            const double lo = double(i) * scale, hi = double(i + 1) * scale;
            const int first = int(std::floor(lo)), last = std::min(srcN - 1, int(std::ceil(hi)) - 1);
            for (int s = first; s <= last; ++s) {
                const double overlap = std::min(hi, double(s + 1)) - std::max(lo, double(s));
                if (overlap > 0.0) t.push_back({s, float(overlap / scale)});
            }
        } else if (dstN == srcN) {
            t.push_back({i, 1.0f});
        } else {
            // Bilinear between the two source pixel centers around the destination pixel center.
            const double c = (double(i) + 0.5) * scale - 0.5;
            const int s0 = int(std::floor(c));
            const float f = float(c - double(s0));
            const int a = std::clamp(s0, 0, srcN - 1), b = std::clamp(s0 + 1, 0, srcN - 1);
            if (a == b) {
                t.push_back({a, 1.0f});
            } else {
                t.push_back({a, 1.0f - f});
                t.push_back({b, f});
            }
        }
    }
    return taps;
}

}  // namespace

Image resize_image(const Image& src, int width, int height) {
    Image out;
    if (src.empty() || width < 1 || height < 1) return out;
    if (src.width == width && src.height == height) return src;

    const auto xTaps = make_taps(src.width, width);
    const auto yTaps = make_taps(src.height, height);

    // Premultiplied RGBA as floats: colour channels are c * a / 255 (0..255), alpha is a (0..255).
    std::vector<float> pre(std::size_t(src.width) * src.height * 4);
    for (std::size_t i = 0, n = std::size_t(src.width) * src.height; i < n; ++i) {
        const float a = src.rgba[i * 4 + 3];
        const float k = a / 255.0f;
        pre[i * 4 + 0] = src.rgba[i * 4 + 0] * k;
        pre[i * 4 + 1] = src.rgba[i * 4 + 1] * k;
        pre[i * 4 + 2] = src.rgba[i * 4 + 2] * k;
        pre[i * 4 + 3] = a;
    }

    // Horizontal pass: width x src.height.
    std::vector<float> mid(std::size_t(width) * src.height * 4, 0.0f);
    for (int y = 0; y < src.height; ++y) {
        const float* row = &pre[std::size_t(y) * src.width * 4];
        float* dst = &mid[std::size_t(y) * width * 4];
        for (int x = 0; x < width; ++x)
            for (const Tap& t : xTaps[std::size_t(x)])
                for (int c = 0; c < 4; ++c) dst[x * 4 + c] += row[t.index * 4 + c] * t.weight;
    }
    pre = {};

    // Vertical pass, straight into bytes (un-premultiplied).
    out.width = width;
    out.height = height;
    out.rgba.assign(std::size_t(width) * height * 4, 0);
    std::vector<float> acc(std::size_t(width) * 4);
    for (int y = 0; y < height; ++y) {
        std::fill(acc.begin(), acc.end(), 0.0f);
        for (const Tap& t : yTaps[std::size_t(y)]) {
            const float* row = &mid[std::size_t(t.index) * width * 4];
            for (std::size_t i = 0; i < acc.size(); ++i) acc[i] += row[i] * t.weight;
        }
        std::uint8_t* dst = &out.rgba[std::size_t(y) * width * 4];
        for (int x = 0; x < width; ++x) {
            const float a = std::clamp(acc[std::size_t(x) * 4 + 3], 0.0f, 255.0f);
            if (a <= 0.0f) continue;  // fully transparent: black (0, 0, 0, 0)
            const float inv = 255.0f / a;
            for (int c = 0; c < 3; ++c)
                dst[x * 4 + c] =
                    std::uint8_t(std::clamp(acc[std::size_t(x) * 4 + std::size_t(c)] * inv, 0.0f, 255.0f) + 0.5f);
            dst[x * 4 + 3] = std::uint8_t(a + 0.5f);
        }
    }
    return out;
}

Image cover_image(const Image& src, int width, int height) {
    if (src.empty() || width < 1 || height < 1) return Image{};
    // Largest part of src with the aspect ratio of the result: compare width * height crosswise, in 64 bits.
    int cropW = src.width, cropH = src.height;
    if (std::int64_t(src.width) * height > std::int64_t(src.height) * width)
        cropW = int(std::max<std::int64_t>(1, std::int64_t(src.height) * width / height));
    else
        cropH = int(std::max<std::int64_t>(1, std::int64_t(src.width) * height / width));
    if (cropW == src.width && cropH == src.height) return resize_image(src, width, height);
    const int x0 = (src.width - cropW) / 2, y0 = (src.height - cropH) / 2;
    Image part;
    part.width = cropW;
    part.height = cropH;
    part.rgba.resize(std::size_t(cropW) * cropH * 4);
    for (int y = 0; y < cropH; ++y)
        std::copy_n(&src.rgba[(std::size_t(y0 + y) * src.width + x0) * 4], std::size_t(cropW) * 4,
                    &part.rgba[std::size_t(y) * cropW * 4]);
    return resize_image(part, width, height);
}

Image fit_image(const Image& src, int size, float scale, Color background) {
    Image out;
    if (size < 1) return out;
    out.width = size;
    out.height = size;
    out.rgba.resize(std::size_t(size) * size * 4);
    const Color bg = background;
    const auto q = [](float v) { return std::uint8_t(saturate(v) * 255.0f + 0.5f); };
    for (std::size_t i = 0, n = std::size_t(size) * size; i < n; ++i) {
        out.rgba[i * 4 + 0] = q(bg.r);
        out.rgba[i * 4 + 1] = q(bg.g);
        out.rgba[i * 4 + 2] = q(bg.b);
        out.rgba[i * 4 + 3] = q(bg.a);
    }
    if (src.empty() || !(scale > 0.0f)) return out;

    const double target = double(size) * double(scale);  // length of the longer side, in pixels
    const double longest = double(std::max(src.width, src.height));
    const int tw = std::max(1, int(std::lround(double(src.width) * target / longest)));
    const int th = std::max(1, int(std::lround(double(src.height) * target / longest)));
    const Image scaled = resize_image(src, tw, th);
    const int ox = (size - tw) / 2, oy = (size - th) / 2;  // truncates toward zero: a crop is centered within a pixel

    for (int y = 0; y < th; ++y) {
        const int dy = oy + y;
        if (dy < 0 || dy >= size) continue;
        for (int x = 0; x < tw; ++x) {
            const int dx = ox + x;
            if (dx < 0 || dx >= size) continue;
            const std::uint8_t* s = &scaled.rgba[(std::size_t(y) * tw + x) * 4];
            std::uint8_t* d = &out.rgba[(std::size_t(dy) * size + dx) * 4];
            const float sa = s[3] / 255.0f, ba = d[3] / 255.0f;
            const float oa = sa + ba * (1.0f - sa);
            if (oa <= 0.0f) {
                d[0] = d[1] = d[2] = d[3] = 0;
                continue;
            }
            for (int c = 0; c < 3; ++c) {
                const float v = (s[c] * sa + d[c] * ba * (1.0f - sa)) / oa;
                d[c] = std::uint8_t(std::clamp(v, 0.0f, 255.0f) + 0.5f);
            }
            d[3] = std::uint8_t(oa * 255.0f + 0.5f);
        }
    }
    return out;
}

ImageDiff diff_images(const Image& a, const Image& b, float tolerance) {
    ImageDiff d;
    d.sameSize = a.width == b.width && a.height == b.height;
    if (!d.sameSize) {
        d.meanError = 1.0;
        d.maxError = 1.0;
        d.differingPixels = std::max(std::size_t(std::max(a.width, 0)) * std::size_t(std::max(a.height, 0)),
                                     std::size_t(std::max(b.width, 0)) * std::size_t(std::max(b.height, 0)));
        return d;
    }
    std::size_t pixels = std::size_t(a.width) * a.height;
    if (pixels == 0) return d;
    double sum = 0.0;
    for (std::size_t i = 0; i < pixels; ++i) {
        bool differs = false;
        for (int c = 0; c < 4; ++c) {
            double e = std::abs(int(a.rgba[i * 4 + c]) - int(b.rgba[i * 4 + c])) / 255.0;
            sum += e;
            d.maxError = std::max(d.maxError, e);
            if (e > double(tolerance) + 1e-9) differs = true;
        }
        if (differs) ++d.differingPixels;
    }
    d.meanError = sum / double(pixels * 4);
    return d;
}

namespace {

float srgb_to_linear(float v) { return v <= 0.04045f ? v / 12.92f : std::pow((v + 0.055f) / 1.055f, 2.4f); }
float linear_to_srgb(float v) {
    v = saturate(v);
    return v <= 0.0031308f ? v * 12.92f : 1.055f * std::pow(v, 1.0f / 2.4f) - 0.055f;
}

// Machado, Oliveira, Fernandes 2009, "A Physiologically-based Model for Simulation of Color Vision Deficiency", severity
// 1.0 (the cone is missing), rows of the 3x3 matrix applied to linear RGB. The shader (colorfilter.glsl) uses the same numbers.
constexpr float kProtanopia[9] = {0.152286f, 1.052583f,  -0.204868f, 0.114503f, 0.786281f,
                                  0.099216f, -0.003882f, -0.048116f, 1.051998f};
constexpr float kDeuteranopia[9] = {0.367322f, 0.860646f,  -0.227968f, 0.280085f, 0.672501f,
                                    0.047413f, -0.011820f, 0.042940f,  0.968881f};
constexpr float kTritanopia[9] = {1.255528f, -0.076749f, -0.178779f, -0.078411f, 0.930809f,
                                  0.147602f, 0.004733f,  0.691367f,  0.303900f};

}  // namespace

Result<ColorSimulation> parse_color_simulation(std::string_view name) {
    static const std::pair<const char*, ColorSimulation> kModes[] = {{"none", ColorSimulation::None},
                                                                     {"greyscale", ColorSimulation::Greyscale},
                                                                     {"protanopia", ColorSimulation::Protanopia},
                                                                     {"deuteranopia", ColorSimulation::Deuteranopia},
                                                                     {"tritanopia", ColorSimulation::Tritanopia}};
    std::vector<std::string> names;
    for (const auto& [n, m] : kModes) {
        if (name == n) return m;
        names.push_back(n);
    }
    return make_error("Unknown colour simulation '" + std::string(name) + "'.", did_you_mean(name, names));
}

Color simulate_color_vision(Color c, ColorSimulation mode) {
    if (mode == ColorSimulation::None) return c;
    const float r = srgb_to_linear(saturate(c.r)), g = srgb_to_linear(saturate(c.g)), b = srgb_to_linear(saturate(c.b));
    float o[3];
    if (mode == ColorSimulation::Greyscale) {
        o[0] = o[1] = o[2] = 0.2126f * r + 0.7152f * g + 0.0722f * b;
    } else {
        const float* m = mode == ColorSimulation::Protanopia     ? kProtanopia
                         : mode == ColorSimulation::Deuteranopia ? kDeuteranopia
                                                                 : kTritanopia;
        for (int i = 0; i < 3; ++i) o[i] = m[i * 3] * r + m[i * 3 + 1] * g + m[i * 3 + 2] * b;
    }
    return Color{linear_to_srgb(o[0]), linear_to_srgb(o[1]), linear_to_srgb(o[2]), c.a};
}

void simulate_color_vision(Image& img, ColorSimulation mode) {
    if (mode == ColorSimulation::None) return;
    for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) {
        std::uint8_t* p = &img.rgba[i];
        const Color o = simulate_color_vision(Color::rgba8(p[0], p[1], p[2], p[3]), mode);
        auto q = [](float v) { return std::uint8_t(saturate(v) * 255.0f + 0.5f); };
        p[0] = q(o.r);
        p[1] = q(o.g);
        p[2] = q(o.b);
    }
}

}  // namespace fa

// ---- zlib helpers (fa/core/compress.h): they live here because this unit owns the stb implementations ----
#include "fa/core/compress.h"

namespace fa {

std::string zlib_compress(std::string_view data) {
    // stb's compressor writes no block at all for an empty input (its stored-block fallback loops over the input), which is
    // not a stream: the zlib stream of nothing is a header, one empty final fixed block and an Adler-32 of 1.
    if (data.empty()) return std::string("\x78\x9c\x03\x00\x00\x00\x00\x01", 8);
    int outLen = 0;
    unsigned char* z = stbi_zlib_compress(reinterpret_cast<unsigned char*>(const_cast<char*>(data.data())),
                                          static_cast<int>(data.size()), &outLen, 8);
    if (!z) return {};
    std::string out(reinterpret_cast<const char*>(z), static_cast<std::size_t>(outLen));
    STBIW_FREE(z);
    return out;
}

std::vector<std::uint8_t> encode_png_gray16(const GrayImage16& img) {
    if (img.empty() || img.samples.size() != std::size_t(img.width) * std::size_t(img.height)) return {};
    std::string raw;
    raw.reserve((std::size_t(img.width) * 2 + 1) * std::size_t(img.height));
    for (int y = 0; y < img.height; ++y) {
        raw.push_back(0);  // filter type 0 (none)
        for (int x = 0; x < img.width; ++x) {
            const std::uint16_t v = img.samples[std::size_t(y) * std::size_t(img.width) + std::size_t(x)];
            raw.push_back(char(v >> 8));
            raw.push_back(char(v & 0xFF));
        }
    }
    const std::string z = zlib_compress(raw);
    if (z.empty()) return {};
    std::uint32_t table[256];
    for (std::uint32_t n = 0; n < 256; ++n) {
        std::uint32_t c = n;
        for (int k = 0; k < 8; ++k) c = (c & 1) ? 0xEDB88320u ^ (c >> 1) : c >> 1;
        table[n] = c;
    }
    std::vector<std::uint8_t> out = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    auto be32 = [](std::vector<std::uint8_t>& v, std::uint32_t x) {
        for (int s = 24; s >= 0; s -= 8) v.push_back(std::uint8_t(x >> s));
    };
    auto chunk = [&](const char* type, const std::vector<std::uint8_t>& body) {
        be32(out, std::uint32_t(body.size()));
        std::vector<std::uint8_t> crcData(type, type + 4);
        crcData.insert(crcData.end(), body.begin(), body.end());
        out.insert(out.end(), crcData.begin(), crcData.end());
        std::uint32_t crc = 0xFFFFFFFFu;
        for (std::uint8_t b : crcData) crc = table[(crc ^ b) & 0xFF] ^ (crc >> 8);
        be32(out, crc ^ 0xFFFFFFFFu);
    };
    std::vector<std::uint8_t> ihdr;
    be32(ihdr, std::uint32_t(img.width));
    be32(ihdr, std::uint32_t(img.height));
    ihdr.insert(ihdr.end(), {16, 0, 0, 0, 0});  // 16 bits, greyscale, deflate, no filter method change, no interlace
    chunk("IHDR", ihdr);
    chunk("IDAT", std::vector<std::uint8_t>(z.begin(), z.end()));
    chunk("IEND", {});
    return out;
}

Result<std::string> zlib_decompress(std::string_view stream, std::size_t expectedSize, const ImportLimits& limits,
                                    std::string_view file) {
    if (expectedSize > 0)
        if (auto fit = check_inflate_size(limits, expectedSize, stream.size(), file); !fit.ok()) return fit.error();
    // The inflater stops at the limit whether or not the size is known: a stream that goes on is refused when it reaches
    // the limit, not after the buffer has grown to what it asks for. The expected size is only the first allocation.
    const std::uint64_t cap = limits.maxDecompressedBytes;
    std::string out;
    codec::InflateStatus status = codec::InflateStatus::Damaged;
    try {
        status = codec::inflate_zlib_capped(stream, cap, expectedSize > 0 ? expectedSize : stream.size() * 4 + 64, out);
    } catch (const std::bad_alloc&) {
        return Error{std::format("{}: the computer has no memory left for the {} bytes this compressed data unpacks to",
                                 file.empty() ? std::string("the compressed data") : std::string(file), cap),
                     "Close other programs, or lower \"importLimits.maxDecompressedBytes\" in factoria.json so a file "
                     "this large is refused before it uses that much memory."};
    } catch (const std::length_error&) {
        // The string cannot hold what the limit allows (a 32-bit size_t, the web build).
        return Error{
            std::format("{}: this compressed data unpacks to more bytes than one buffer of this build can hold",
                        file.empty() ? std::string("the compressed data") : std::string(file)),
            "Lower \"importLimits.maxDecompressedBytes\" in factoria.json to a value below 2 GiB."};
    }
    switch (status) {
        case codec::InflateStatus::Ok: return out;
        case codec::InflateStatus::OverCap:
            return import_limit_reached(limits, ImportLimit::DecompressedBytes, file,
                                        std::format("a stream that expands to more than {} bytes", cap));
        case codec::InflateStatus::Damaged: break;
    }
    return Error{"the compressed data is damaged or cut short", "Write the value again with storage.set."};
}

Result<std::string> deflate_decompress(std::string_view stream, std::uint64_t maxSize) {
    // maxSize may be what a file claims: the first allocation follows the input's length, and the buffer grows from there.
    const std::uint64_t first = std::min<std::uint64_t>(maxSize, std::uint64_t(stream.size()) * 8 + 65536);
    std::string out;
    codec::InflateStatus status = codec::InflateStatus::Damaged;
    try {
        status = codec::inflate_raw_capped(stream, maxSize, codec::sat_size(first), out);
    } catch (const std::bad_alloc&) {
        return Error{"there is no memory left for the bytes this deflate data unpacks to",
                     "Close other programs, or unpack it on a machine with more memory."};
    } catch (const std::length_error&) {
        return Error{"this deflate data unpacks to more bytes than one buffer of this build can hold",
                     "Unpack it with a 64-bit build."};
    }
    switch (status) {
        case codec::InflateStatus::Ok: return out;
        case codec::InflateStatus::OverCap:
            return Error{std::format("the deflate data unpacks to more than {} bytes", maxSize),
                         "The size the file declares is wrong: make or download the file again."};
        case codec::InflateStatus::Damaged: break;
    }
    return Error{"the deflate data is damaged or cut short", "Make or download the file again."};
}

}  // namespace fa
