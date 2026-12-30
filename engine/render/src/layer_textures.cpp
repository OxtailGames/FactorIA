// Packs the textures of the glTF layer extensions into the maps a mesh part already binds (render_internal.h,
// pack_layer_textures). Any thread: it reads files through fa::fs and decodes them, nothing of the GPU.
#include <cstring>
#include <format>
#include <map>
#include <memory>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/ktx2_file.h"
#include "render_internal.h"

namespace fa::render {

bool LayerTextureRefs::any() const {
    for (const PreparedTextureRef* r : {&clearcoat, &clearcoatRoughness, &clearcoatNormal, &sheenColor, &sheenRoughness,
                                        &anisotropy, &specular, &specularColor})
        if (r->kind != PreparedTextureRef::Kind::None) return true;
    return false;
}

namespace {

// One channel of a source picture, or (image null) 255.
struct Channel {
    const Image* image = nullptr;
    int index = 0;  // 0 r .. 3 a
};

// Where destination pixel `d` of `dn` pixels reads a source axis of `sn` pixels: the two source pixels and the weight (0..255) of the
// second. The source coordinate (d + 0.5) * sn / dn - 0.5 in units of 1 / (2 dn); integer arithmetic with 8 bits of weight, so the
// result does not depend on the compiler or the CPU.
struct AxisTap {
    int i0 = 0, i1 = 0, f = 0;
};

AxisTap axis_tap(int d, int dn, int sn) {
    std::int64_t num = std::int64_t(2 * d + 1) * sn - dn;
    if (num < 0) num = 0;
    const std::int64_t den = std::int64_t(2) * dn;
    AxisTap t;
    t.i0 = int(num / den);
    t.f = int((num % den) * 256 / den);
    t.i1 = std::min(t.i0 + 1, sn - 1);
    t.i0 = std::min(t.i0, sn - 1);
    return t;
}

// The taps of every destination pixel along one axis (the divisions are made once per row and column, not once per pixel and channel).
std::vector<AxisTap> axis_taps(int dn, int sn) {
    std::vector<AxisTap> t{};
    t.resize(std::size_t(dn));
    for (int d = 0; d < dn; ++d) t[std::size_t(d)] = axis_tap(d, dn, sn);
    return t;
}

// Bilinear sample of channel `c` of `src` at the centre of a destination pixel, from its taps.
std::uint8_t sample(const Channel& c, const AxisTap& tx, const AxisTap& ty) {
    const Image& s = *c.image;
    auto at = [&](int px, int py) {
        return int(s.rgba[(std::size_t(py) * std::size_t(s.width) + std::size_t(px)) * 4 + std::size_t(c.index)]);
    };
    const int top = at(tx.i0, ty.i0) * (256 - tx.f) + at(tx.i1, ty.i0) * tx.f;
    const int bottom = at(tx.i0, ty.i1) * (256 - tx.f) + at(tx.i1, ty.i1) * tx.f;
    return std::uint8_t((top * (256 - ty.f) + bottom * ty.f + 32768) >> 16);
}

Image compose(const Channel (&ch)[4], int w, int h) {
    Image out;
    out.width = w;
    out.height = h;
    out.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    std::vector<AxisTap> xs[4], ys[4];
    for (int c = 0; c < 4; ++c)
        if (ch[c].image) {
            xs[c] = axis_taps(w, ch[c].image->width);
            ys[c] = axis_taps(h, ch[c].image->height);
        }
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint8_t* p = &out.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4];
            for (int c = 0; c < 4; ++c)
                p[c] = ch[c].image ? sample(ch[c], xs[c][std::size_t(x)], ys[c][std::size_t(y)]) : std::uint8_t(255);
        }
    return out;
}

// The decoded pictures of this material's textures, by name (a texture used for two things is decoded once).
struct Sources {
    explicit Sources(const ImportLimits& l) : limits(l) {}
    const ImportLimits& limits;  // the project's importLimits for every picture read here
    std::map<std::string, std::shared_ptr<Image>> decoded;
    std::map<std::string, std::string> failed;  // name -> why

    // The picture of `r`, or null with `why` (empty when r names no texture).
    const Image* get(const PreparedTextureRef& r, std::string& label, std::string& why) {
        why.clear();
        switch (r.kind) {
            case PreparedTextureRef::Kind::None: return nullptr;
            case PreparedTextureRef::Kind::Image:
                label = r.name;
                if (!r.image || r.image->empty()) {
                    why = "the embedded image is empty";
                    return nullptr;
                }
                return r.image.get();
            case PreparedTextureRef::Kind::Missing:
                label = r.name.empty() ? std::string("a texture") : r.name;
                why = r.error.empty() ? std::string("the texture file is missing") : r.error;
                return nullptr;
            case PreparedTextureRef::Kind::Path: break;
        }
        label = r.path;
        if (auto it = decoded.find(r.path); it != decoded.end()) return it->second.get();
        if (auto it = failed.find(r.path); it != failed.end()) {
            why = it->second;
            return nullptr;
        }
        auto image = std::make_shared<Image>();
        std::string error;
        auto bytes = fs::read_bytes(r.path);
        if (bytes) {
            // The size from the header first: a hostile or huge file is refused before its pixels are allocated.
            auto size = image_size(bytes->data(), bytes->size());
            if (!size) {
                error = size.error().message;
            } else if (std::uint64_t(size->width) * std::uint64_t(size->height) > kMaxLayerPackPixels) {
                error = std::format("it is {} x {} pixels, over the {} x {} limit of a packed map", size->width,
                                    size->height, 4096, 4096);
            } else if (auto img = decode_image(bytes->data(), bytes->size(), limits, r.path); img) {
                *image = std::move(*img);
            } else {
                error = img.error().message;
                if (is_import_limit_error(img.error())) error += " " + img.error().hint;
            }
        } else if (usable_texture_twin(r.path + kTextureTwinExtension)) {  // the slim player reads raw twins only (M89)
            if (auto twin = fs::read_bytes(r.path + kTextureTwinExtension); twin) {
                // An export replaces the picture by its GPU twin: read the twin as RGBA8.
                Result<TranscodedTexture> tex = make_error("its GPU twin cannot be read as RGBA8 here");
                if (is_raw_ktx2(twin->data(), twin->size())) {
                    auto raw = decode_raw_ktx2(twin->data(), twin->size(), limits, r.path);
                    if (raw)
                        tex = TranscodedTexture{
                            raw->width, raw->height, gpu::PixelFormat::Rgba8, {std::move(raw->rgba)}, {}};
                    else
                        tex = raw.error();
                } else if (feature_on(player_features(), Feature::KTX2)) {
                    tex = transcode_ktx2_as(twin->data(), twin->size(), gpu::PixelFormat::Rgba8, limits, r.path);
                }
                if (tex && !tex->levels.empty() && tex->width > 0 && tex->height > 0 &&
                    tex->levels[0].size() == std::size_t(tex->width) * std::size_t(tex->height) * 4 &&
                    std::uint64_t(tex->width) * std::uint64_t(tex->height) <= kMaxLayerPackPixels) {
                    image->width = tex->width;
                    image->height = tex->height;
                    image->rgba = std::move(tex->levels[0]);
                } else {
                    error = tex ? "its GPU twin cannot be read as RGBA8 here" : tex.error().message;
                    if (!tex && is_import_limit_error(tex.error())) error += " " + tex.error().hint;
                }
            } else {
                error = bytes.error().message;
            }
        } else {
            error = bytes.error().message;
        }
        if (image->empty()) {
            failed[r.path] = error.empty() ? std::string("it cannot be decoded") : error;
            why = failed[r.path];
            return nullptr;
        }
        decoded[r.path] = image;
        return image.get();
    }
};

}  // namespace

int pack_layer_textures(LayerTextureRefs& refs, const std::string& what, const std::string& compositeName,
                        PreparedTextureRef& occlusion, PreparedTextureRef& metalRough,
                        std::vector<std::string>& warnings, const ImportLimits& limits) {
    using Kind = PreparedTextureRef::Kind;
    // What is never packed: said first, with what is used instead.
    auto unused = [&](const PreparedTextureRef& r, const char* name, const char* instead) {
        if (r.kind == Kind::None) return;
        warnings.push_back(
            std::format("{}: {} '{}' is not used ({}).", what, name, r.kind == Kind::Path ? r.path : r.name, instead));
    };
    unused(refs.clearcoatNormal, "clearcoatNormalTexture",
           "the clear coat has no normal map of its own and follows the geometric normal");
    unused(refs.sheenColor, "sheenColorTexture", "sheenColorFactor is used for the whole surface");
    unused(refs.specularColor, "specularColorTexture", "specularColorFactor is used for the whole surface");

    Sources src(limits);
    std::string label, why;
    // The picture of an extension texture; a texture that cannot be read is named and its factor alone is used.
    auto get = [&](const PreparedTextureRef& r, const char* name) -> const Image* {
        const Image* img = src.get(r, label, why);
        if (!img && r.kind != Kind::None)
            warnings.push_back(
                std::format("{}: {} '{}' cannot be used ({}); its factor alone is used.", what, name, label, why));
        return img;
    };
    const Image* coat = get(refs.clearcoat, "clearcoatTexture");
    const Image* coatRough = get(refs.clearcoatRoughness, "clearcoatRoughnessTexture");
    const Image* sheenRough = get(refs.sheenRoughness, "sheenRoughnessTexture");
    const Image* aniso = get(refs.anisotropy, "anisotropyTexture");
    const Image* spec = get(refs.specular, "specularTexture");
    if (aniso)
        warnings.push_back(
            std::format("{}: the direction of anisotropyTexture is not used (its blue channel, the strength, "
                        "is); the direction is the tangent turned by anisotropyRotation.",
                        what));

    // The maps the part has: read again (not owned by `src` when they are paths), so a missing one still reports itself.
    auto base = [&](PreparedTextureRef& own, const char* name, bool& broken) -> const Image* {
        const Image* img = src.get(own, label, why);
        broken = !img && own.kind != Kind::None;
        if (broken)
            warnings.push_back(
                std::format("{}: the {} '{}' cannot be read ({}); the layer textures that would share its "
                            "map are not used, their factors alone are.",
                            what, name, label, why));
        return img;
    };
    int packed = 0;
    auto dims = [&](std::initializer_list<const Image*> list, int& w, int& h) {
        w = h = 0;
        for (const Image* i : list)
            if (i) {
                w = std::max(w, i->width);
                h = std::max(h, i->height);
            }
    };
    auto fits = [&](int w, int h, const char* map) {
        if (std::uint64_t(w) * std::uint64_t(h) <= kMaxLayerPackPixels) return true;
        warnings.push_back(
            std::format("{}: the textures packed into the {} map would be {} x {}, over the {} x {} limit; "
                        "their factors alone are used.",
                        what, map, w, h, 4096, 4096));
        return false;
    };

    if (coat || coatRough || sheenRough) {
        bool broken = false;
        const Image* occ = base(occlusion, "occlusionTexture", broken);
        int w, h;
        dims({occ, coat, coatRough, sheenRough}, w, h);
        if (!broken && fits(w, h, "occlusion")) {
            const Channel ch[4] = {{occ, 0}, {coat, 0}, {coatRough, 1}, {sheenRough, 3}};
            PreparedTextureRef out;
            out.kind = Kind::Image;
            out.name = compositeName + ":occlusion";
            out.image = std::make_shared<const Image>(compose(ch, w, h));
            occlusion = std::move(out);
            packed |= 1;
        }
    }
    if (aniso || spec) {
        bool broken = false;
        const Image* mr = base(metalRough, "metallicRoughnessTexture", broken);
        int w, h;
        dims({mr, aniso, spec}, w, h);
        if (!broken && fits(w, h, "metallic-roughness")) {
            const Channel ch[4] = {{aniso, 2}, {mr, 1}, {mr, 2}, {spec, 3}};
            PreparedTextureRef out;
            out.kind = Kind::Image;
            out.name = compositeName + ":metalRough";
            out.image = std::make_shared<const Image>(compose(ch, w, h));
            metalRough = std::move(out);
            packed |= 2;
        }
    }
    return packed;
}

}  // namespace fa::render
