// UsdPreviewSurface materials as glTF materials (usd_import.h). The inputs are followed through node graphs and material
// interfaces to a constant or a UsdUVTexture; channels are moved to where glTF reads them (roughness G, metalness B,
// opacity in the alpha of the base color).
#include <algorithm>
#include <bit>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "usd_import.h"

namespace fa::usd {

namespace {

constexpr int kMaxConnections = 16;

// Where an input leads: an output of a shader, or a value.
struct Source {
    Prim* shader = nullptr;
    std::string output;  // without "outputs:"
    ValuePtr value;
    const Site* site = nullptr;  // that holds the value: asset paths are relative to its layer
};

// A UsdUVTexture as an input reads it.
struct Texture {
    std::shared_ptr<const Picture> picture;
    int channel = -1;  // 0..3 for r, g, b, a; -1 for rgb
    std::array<double, 4> scale{1, 1, 1, 1}, bias{0, 0, 0, 0};
    UvMap uv;
    std::string uvSet;
};

// One input of the surface: a texture, else a constant.
struct Input {
    std::optional<Texture> texture;
    std::array<double, 3> constant{0, 0, 0};
};

float unit_float(double v) { return std::isfinite(v) ? float(std::clamp(v, 0.0, 1.0)) : 0.0f; }

struct Builder {
    Importer& im;
    std::string name;  // of the material, for warnings

    Result<Source> resolve(Prim& node, const std::string& property, int depth = 0) {
        const std::vector<std::string> connections = im.stage.targets(node, property);
        if (!connections.empty() && depth < kMaxConnections) {
            const std::string& target = connections.front();
            const std::size_t dot = target.find('.');
            if (dot != std::string::npos) {
                auto found = im.stage.find(std::string_view(target).substr(0, dot));
                if (!found.ok()) return found.error();
                if (Prim* prim = *found) {
                    const std::string output = target.substr(dot + 1);
                    if (prim->typeName == "Shader")
                        return Source{prim, output.starts_with("outputs:") ? output.substr(8) : output, nullptr,
                                      nullptr};
                    return resolve(*prim, output, depth + 1);  // a node graph or the material's interface
                }
            }
            im.warn(
                std::format("Material '{}': '{}' is connected to <{}>, which is not there.", name, property, target));
        }
        const Attribute a = im.stage.attribute(node, property);
        return Source{nullptr, {}, a.rest(), a.site};
    }

    std::shared_ptr<const Picture> missing(const std::string& label, const std::string& why,
                                           const std::string& more = {}) {
        if (im.missingTextures.insert(label).second) im.out.details["missingTextures"].push_back(label);
        im.warn(std::format("Material '{}': texture '{}' {} and the material keeps its color only{}", name, label, why,
                            more.empty() ? "." : more));
        return nullptr;
    }

    std::shared_ptr<const Picture> picture(const std::string& asset, const Site& site) {
        if (asset.find("<UDIM>") != std::string::npos)
            return missing(asset, "is a tiled (UDIM) set, which is not read");
        auto found = im.files.find(site.entry->anchor, asset);
        if (!found.ok())
            return missing(asset, "is not read", ", since " + found.error().message + " " + found.error().hint);
        if (!*found) return missing(asset, "was not found next to the file (textures are read from its folder only)");
        const std::string key =
            (*found)->package ? "package:" + std::to_string(std::bit_cast<std::uintptr_t>((*found)->package.get())) +
                                    "/" + (*found)->path
                              : "file:" + (*found)->path;
        if (const auto it = im.pictures.find(key); it != im.pictures.end()) return it->second;
        im.pictures[key] = nullptr;
        auto bytes = im.files.read(**found);
        if (!bytes.ok()) return missing(asset, "is not read (" + bytes.error().message + ")");
        auto image = decode_image((*bytes)->data(), (*bytes)->size(), im.budget.limits, asset);
        if (!image.ok())
            return missing(asset, "cannot be read (" + image.error().message + ")" +
                                      (is_import_limit_error(image.error()) ? ". " + image.error().hint : ""));
        auto p = std::make_shared<Picture>();
        std::string stem = (*found)->path.substr((*found)->path.find_last_of('/') + 1);
        stem = stem.substr(0, stem.find_last_of('.'));
        p->key = key;
        p->stem = assets_detail::safe_file_name(stem, "texture");
        const std::vector<std::uint8_t>& data = **bytes;
        const bool png = data.size() > 8 && data[0] == 0x89 && data[1] == 'P' && data[2] == 'N' && data[3] == 'G';
        p->jpeg = data.size() > 3 && data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF;
        p->bytes = png || p->jpeg ? data : encode_png(*image);
        im.pictures[key] = p;
        return p;
    }

    // Follows the `st` input to the primvar it reads, collecting the transforms on the way.
    Result<void> coordinates(Prim& node, const std::string& property, UvMap& uv, std::string& set, int depth) {
        auto source = resolve(node, property);
        if (!source.ok()) return source.error();
        Prim* shader = source->shader;
        if (!shader || depth >= kMaxConnections) return {};
        const std::string id = im.token(*shader, "info:id");
        if (id == "UsdPrimvarReader_float2") {
            auto varname = resolve(*shader, "inputs:varname");
            if (!varname.ok()) return varname.error();
            if (varname->value) set = std::string(varname->value->text());
            return {};
        }
        if (id != "UsdTransform2d") {
            im.warn(std::format("Material '{}': texture coordinates through '{}' are not followed.", name, id));
            return {};
        }
        if (auto r = coordinates(*shader, "inputs:in", uv, set, depth + 1); !r.ok()) return r;
        auto pair = [&](const char* input, double x, double y) {
            const ValuePtr v = im.value(*shader, input);
            return std::pair<double, double>(v ? v->number(0, x) : x, v ? v->number(1, y) : y);
        };
        const auto [sx, sy] = pair("inputs:scale", 1, 1);
        const auto [tx, ty] = pair("inputs:translation", 0, 0);
        const double degrees = im.number(*shader, "inputs:rotation", 0);
        const DQuat turn = fbx::euler_quat({0, 0, degrees}, 0);
        const D3 x = turn.rotate({1, 0, 0});  // (cos, sin, 0)
        // p' = turn(p * scale) + translation, after what came before.
        const double a = x.x * sx, b = -x.y * sy, c = x.y * sx, d = x.x * sy;
        uv = UvMap{a * uv.a + b * uv.c, a * uv.b + b * uv.d,        c * uv.a + d * uv.c,
                   c * uv.b + d * uv.d, a * uv.tx + b * uv.ty + tx, c * uv.tx + d * uv.ty + ty};
        return {};
    }

    Result<std::optional<Texture>> texture(const Source& source) {
        std::optional<Texture> none;
        if (!source.shader) return none;
        Prim& shader = *source.shader;
        const std::string id = im.token(shader, "info:id");
        if (id != "UsdUVTexture") {
            im.warn(std::format("Material '{}' computes an input with '{}', which is not read: only UsdUVTexture.",
                                name, id));
            return none;
        }
        auto file = resolve(shader, "inputs:file");
        if (!file.ok()) return file.error();
        if (!file->value || !file->site || file->value->text().empty()) return none;
        Texture t;
        t.picture = picture(std::string(file->value->text()), *file->site);
        if (!t.picture) return none;
        const std::string& out = source.output;
        t.channel = out == "r" ? 0 : out == "g" ? 1 : out == "b" ? 2 : out == "a" ? 3 : -1;
        for (const auto& [input, to] : {std::pair{"inputs:scale", &t.scale}, std::pair{"inputs:bias", &t.bias}})
            if (const ValuePtr v = im.value(shader, input))
                for (std::size_t i = 0; i < 4; ++i) (*to)[i] = v->number(i, (*to)[i]);
        for (const char* input : {"inputs:wrapS", "inputs:wrapT"}) {
            const std::string wrap = im.token(shader, input);
            if (wrap == "clamp" || wrap == "mirror" || wrap == "black")
                im.warn("Textures that clamp, mirror or show black outside 0..1 repeat instead: the engine repeats "
                        "material textures.");
        }
        if (auto r = coordinates(shader, "inputs:st", t.uv, t.uvSet, 0); !r.ok()) return r.error();
        return std::optional<Texture>(std::move(t));
    }

    Result<Input> input(Prim& surface, const char* property, std::array<double, 3> fallback) {
        Input out;
        out.constant = fallback;
        auto source = resolve(surface, property);
        if (!source.ok()) return source.error();
        if (source->value && source->value->kind == Value::Kind::Number)
            for (std::size_t i = 0; i < 3; ++i)
                out.constant[i] = source->value->number(std::min(i, source->value->numbers.size() - 1), fallback[i]);
        auto t = texture(*source);
        if (!t.ok()) return t.error();
        out.texture = std::move(*t);
        return out;
    }

    // ---- pictures ------------------------------------------------------------------------------------------------

    int add_image(const std::string& key, const std::string& stem, const std::string& extension,
                  const std::vector<std::uint8_t>& bytes) {
        if (const auto it = im.imageCache.find(key); it != im.imageCache.end()) return it->second;
        for (std::size_t i = 0; i < im.out.textures.size(); ++i)
            if (im.out.textures[i].bytes == bytes) return im.imageCache[key] = int(i);
        std::string file = stem + extension;
        for (int n = 2; !im.fileNames.insert(to_lower(file)).second; ++n)
            file = std::format("{}_{}{}", stem, n, extension);
        GltfSceneImage image;
        image.name = stem;
        image.uri = file;
        im.out.textures.push_back({file, bytes});
        const int index = int(im.out.scene.images.size());
        im.out.scene.images.push_back(std::move(image));
        return im.imageCache[key] = index;
    }

    int direct(const Picture& p) { return add_image(p.key, p.stem, p.jpeg ? ".jpg" : ".png", p.bytes); }

    std::optional<Image> pixels(const Picture& p) {
        auto image = decode_image(p.bytes.data(), p.bytes.size(), im.budget.limits, p.stem);
        if (!image.ok()) return std::nullopt;
        return std::move(*image);
    }

    // A white picture to write channels into, counted against the limit on unpacked bytes.
    std::optional<Image> blank(int width, int height) {
        const std::uint64_t bytes = std::uint64_t(width) * std::uint64_t(height) * 4;
        im.textureBytes += bytes;
        if (auto fits = check_import_limit(im.budget.limits, ImportLimit::DecompressedBytes, im.textureBytes, im.file,
                                           "bytes of packed textures");
            !fits.ok()) {
            im.warn("Some maps are not packed into one (" + fits.error().message + "). " + fits.error().hint);
            return std::nullopt;
        }
        Image image;
        image.width = width;
        image.height = height;
        image.rgba.assign(std::size_t(bytes), 255);
        return image;
    }

    // Copies channel `from` of `source` (stretched to the size of `to`, nearest) into channel `channel` of `to`.
    static void copy_channel(const Image& source, int from, Image& to, int channel) {
        for (int y = 0; y < to.height; ++y) {
            const std::size_t sy = std::size_t(std::int64_t(y) * source.height / to.height);
            for (int x = 0; x < to.width; ++x) {
                const std::size_t sx = std::size_t(std::int64_t(x) * source.width / to.width);
                to.rgba[(std::size_t(y) * std::size_t(to.width) + std::size_t(x)) * 4 + std::size_t(channel)] =
                    source.rgba[(sy * std::size_t(source.width) + sx) * 4 + std::size_t(from)];
            }
        }
    }

    // glTF keeps roughness (G) and metalness (B) in one picture.
    int packed(const std::optional<Texture>& rough, const std::optional<Texture>& metal) {
        auto channel = [](const Texture& t) { return std::max(t.channel, 0); };
        const std::string key = "mr:" + (rough ? rough->picture->key + std::to_string(channel(*rough)) : "") + "+" +
                                (metal ? metal->picture->key + std::to_string(channel(*metal)) : "");
        if (const auto it = im.imageCache.find(key); it != im.imageCache.end()) return it->second;
        // Already where glTF wants them.
        if (rough && metal && rough->picture == metal->picture && channel(*rough) == 1 && channel(*metal) == 2)
            return direct(*rough->picture);
        const std::optional<Image> a = rough ? pixels(*rough->picture) : std::nullopt;
        const std::optional<Image> b = metal ? pixels(*metal->picture) : std::nullopt;
        if (!a && !b) return -1;
        std::optional<Image> out =
            blank(std::max(a ? a->width : 0, b ? b->width : 0), std::max(a ? a->height : 0, b ? b->height : 0));
        if (!out) return -1;
        if (a) copy_channel(*a, channel(*rough), *out, 1);
        if (b) copy_channel(*b, channel(*metal), *out, 2);
        return add_image(key, (rough ? rough->picture->stem : metal->picture->stem) + "_mr", ".png", encode_png(*out));
    }

    // The base color picture (or white) with the opacity map in its alpha.
    int cutout(const Texture* color, const Texture& opacity) {
        const int from = std::max(opacity.channel, 0);
        if (color && color->picture == opacity.picture && from == 3) return direct(*color->picture);
        const std::string key =
            "alpha:" + (color ? color->picture->key : "") + "+" + opacity.picture->key + std::to_string(from);
        if (const auto it = im.imageCache.find(key); it != im.imageCache.end()) return it->second;
        const std::optional<Image> mask = pixels(*opacity.picture);
        const std::optional<Image> base = color ? pixels(*color->picture) : std::nullopt;
        if (!mask) return color ? direct(*color->picture) : -1;
        std::optional<Image> out = blank(base ? base->width : mask->width, base ? base->height : mask->height);
        if (!out) return color ? direct(*color->picture) : -1;
        if (base) out->rgba = base->rgba;
        copy_channel(*mask, from, *out, 3);
        return add_image(key, (color ? color->picture->stem : opacity.picture->stem) + "_alpha", ".png",
                         encode_png(*out));
    }

    // Occlusion is read from R.
    int red(const Texture& t) {
        const int from = std::max(t.channel, 0);
        if (from == 0) return direct(*t.picture);
        const std::string key = "r:" + t.picture->key + std::to_string(from);
        if (const auto it = im.imageCache.find(key); it != im.imageCache.end()) return it->second;
        const std::optional<Image> source = pixels(*t.picture);
        if (!source) return -1;
        std::optional<Image> out = blank(source->width, source->height);
        if (!out) return -1;
        for (int c = 0; c < 3; ++c) copy_channel(*source, from, *out, c);
        return add_image(key, t.picture->stem + "_ao", ".png", encode_png(*out));
    }

    // A normal map made for the other direction of v has its green upside down.
    int flipped(const Texture& t) {
        const std::string key = "flip:" + t.picture->key;
        if (const auto it = im.imageCache.find(key); it != im.imageCache.end()) return it->second;
        std::optional<Image> source = pixels(*t.picture);
        if (!source) return -1;
        std::optional<Image> out = blank(source->width, source->height);
        if (!out) return -1;
        out->rgba = source->rgba;
        for (std::size_t i = 1; i < out->rgba.size(); i += 4) out->rgba[i] = std::uint8_t(255 - out->rgba[i]);
        return add_image(key, t.picture->stem + "_flipg", ".png", encode_png(*out));
    }

    // ---- the material --------------------------------------------------------------------------------------------

    Result<MaterialRef> build(Prim& surface, bool doubleSided) {
        auto diffuse = input(surface, "inputs:diffuseColor", {0.18, 0.18, 0.18});
        auto emissive = input(surface, "inputs:emissiveColor", {0, 0, 0});
        auto metallic = input(surface, "inputs:metallic", {0, 0, 0});
        auto roughness = input(surface, "inputs:roughness", {0.5, 0.5, 0.5});
        auto occlusion = input(surface, "inputs:occlusion", {1, 1, 1});
        auto opacity = input(surface, "inputs:opacity", {1, 1, 1});
        auto normal = input(surface, "inputs:normal", {0, 0, 1});
        auto clearcoat = input(surface, "inputs:clearcoat", {0, 0, 0});
        for (const auto* r : {&diffuse, &emissive, &metallic, &roughness, &occlusion, &opacity, &normal, &clearcoat})
            if (!r->ok()) return r->error();
        if (im.number(surface, "inputs:useSpecularWorkflow", 0) != 0) {
            im.warn(std::format("Material '{}' uses the specular workflow: it is read as non-metallic.", name));
            metallic->texture.reset();
            metallic->constant = {0, 0, 0};
        }
        if (!im.stage.targets(surface, "inputs:displacement").empty()) im.warn("Displacement maps are not imported.");

        GltfSceneMaterial m;
        m.name = name;
        m.doubleSided = doubleSided;
        // The first textured input decides how the texture coordinates move.
        MaterialRef ref;
        bool moved = false;
        auto use = [&](const Texture& t) {
            if (!moved) {
                ref.uv = t.uv;
                ref.uvSet = t.uvSet;
                moved = true;
            } else if (!(t.uv == ref.uv) || t.uvSet != ref.uvSet) {
                im.warn(
                    std::format("Material '{}' moves its textures in different ways: all follow the first one.", name));
            }
        };
        auto plain_bias = [&](const Texture& t) {
            for (int i = 0; i < 4; ++i)
                if (t.bias[std::size_t(i)] != 0) {
                    im.warn(std::format("Material '{}': a texture bias is not applied.", name));
                    return;
                }
        };

        const Texture* base = diffuse->texture ? &*diffuse->texture : nullptr;
        if (base) {
            use(*base);
            plain_bias(*base);
            m.baseColor = {unit_float(base->scale[0]), unit_float(base->scale[1]), unit_float(base->scale[2]), 1};
            m.baseColorTexture.image = direct(*base->picture);
        } else {
            m.baseColor = {unit_float(diffuse->constant[0]), unit_float(diffuse->constant[1]),
                           unit_float(diffuse->constant[2]), 1};
        }
        const double threshold = im.number(surface, "inputs:opacityThreshold", 0);
        bool clear = false;
        if (opacity->texture) {
            const Texture& t = *opacity->texture;
            use(t);
            m.baseColor.a = unit_float(t.scale[std::size_t(std::max(t.channel, 0))]);
            m.baseColorTexture.image = cutout(base, t);
            clear = true;
        } else {
            m.baseColor.a = unit_float(opacity->constant[0]);
            clear = m.baseColor.a < 1.0f;
        }
        if (threshold > 0) {
            m.alphaMode = GltfAlphaMode::Mask;
            m.alphaCutoff = unit_float(threshold);
        } else if (clear) {
            m.alphaMode = GltfAlphaMode::Blend;
        }

        auto factor = [&](const Input& in) {
            if (!in.texture) return unit_float(in.constant[0]);
            use(*in.texture);
            plain_bias(*in.texture);
            return unit_float(in.texture->scale[std::size_t(std::max(in.texture->channel, 0))]);
        };
        m.metallic = factor(*metallic);
        m.roughness = factor(*roughness);
        if (metallic->texture || roughness->texture)
            m.metallicRoughnessTexture.image = packed(roughness->texture, metallic->texture);
        if (occlusion->texture) {
            use(*occlusion->texture);
            m.occlusionTexture.image = red(*occlusion->texture);
        } else if (occlusion->constant[0] != 1.0) {
            im.warn(std::format("Material '{}': a constant occlusion is not imported.", name));
        }

        std::array<double, 3> glow = emissive->constant;
        if (emissive->texture) {
            use(*emissive->texture);
            plain_bias(*emissive->texture);
            for (std::size_t i = 0; i < 3; ++i) glow[i] = emissive->texture->scale[i];
            m.emissiveTexture.image = direct(*emissive->texture->picture);
        }
        const double top = std::max({glow[0], glow[1], glow[2], 0.0});
        const double divide = std::isfinite(top) && top > 1 ? top : 1.0;
        m.emissive = {unit_float(glow[0] / divide), unit_float(glow[1] / divide), unit_float(glow[2] / divide), 1};
        m.emissiveStrength = float(std::min(divide, 1e4));

        if (normal->texture) {
            const Texture& t = *normal->texture;
            use(t);
            // The usual scale (2,2,2,1) and bias (-1,-1,-1,0) turn the picture into a direction; glTF does that itself.
            const bool down = t.scale[1] < 0;
            m.normalTexture.image = down ? flipped(t) : direct(*t.picture);
            const double strength = t.bias[0] < 0 || std::fabs(t.scale[0]) > 1 ? std::fabs(t.scale[0]) / 2.0 : 1.0;
            m.normalScale = float(std::min(strength, 10.0));
        }
        if (clearcoat->texture) {
            use(*clearcoat->texture);
            m.layers.clearcoat = 1.0f;
            m.clearcoatTexture.image = red(*clearcoat->texture);
        } else {
            m.layers.clearcoat = unit_float(clearcoat->constant[0]);
        }
        if (m.layers.clearcoat > 0)
            m.layers.clearcoatRoughness = unit_float(im.number(surface, "inputs:clearcoatRoughness", 0.01));
        const double ior = im.number(surface, "inputs:ior", 1.5);
        if (ior != 1.5) m.layers.ior = float(std::clamp(ior, 1.0, 3.0));

        ref.index = im.add_material(std::move(m));
        return ref;
    }
};

}  // namespace

int Importer::add_material(GltfSceneMaterial m) {
    std::string signature = m.name;
    auto number = [&signature](float v) { signature += ' ' + std::to_string(std::bit_cast<std::uint32_t>(v)); };
    for (const float v : {m.baseColor.r, m.baseColor.g, m.baseColor.b, m.baseColor.a, m.metallic, m.roughness,
                          m.emissive.r, m.emissive.g, m.emissive.b, m.emissiveStrength, m.alphaCutoff, m.normalScale,
                          m.layers.clearcoat, m.layers.clearcoatRoughness, m.layers.ior})
        number(v);
    for (const int v :
         {int(m.alphaMode), int(m.doubleSided), m.baseColorTexture.image, m.metallicRoughnessTexture.image,
          m.normalTexture.image, m.occlusionTexture.image, m.emissiveTexture.image, m.clearcoatTexture.image})
        signature += ' ' + std::to_string(v);
    const auto [it, added] = materialBySignature.try_emplace(signature, int(out.scene.materials.size()));
    if (added) out.scene.materials.push_back(std::move(m));
    return it->second;
}

int Importer::plain_material(const std::array<double, 4>& color, bool doubleSided, bool translucent) {
    GltfSceneMaterial m;
    m.name = "displayColor";
    m.baseColor = {unit_float(color[0]), unit_float(color[1]), unit_float(color[2]), unit_float(color[3])};
    m.roughness = 0.5f;
    m.doubleSided = doubleSided;
    if (translucent || m.baseColor.a < 1.0f) m.alphaMode = GltfAlphaMode::Blend;
    return add_material(std::move(m));
}

Result<MaterialRef> Importer::material(const std::string& path, bool doubleSided) {
    const std::string key = path + (doubleSided ? "|2" : "|1");
    if (const auto it = materialCache.find(key); it != materialCache.end()) return it->second;
    MaterialRef none;
    Builder builder{*this, std::string(path_name(path))};
    auto found = stage.find(path);
    if (!found.ok()) return found.error();
    Prim* prim = *found;
    if (!prim || prim->typeName != "Material") {
        warn(std::format("The bound material <{}> is not there.", path));
        return materialCache[key] = none;
    }
    auto surface = builder.resolve(*prim, "outputs:surface");
    if (!surface.ok()) return surface.error();
    const std::string id = surface->shader ? token(*surface->shader, "info:id") : std::string();
    if (id != "UsdPreviewSurface") {
        warn(std::format("Material '{}' has no UsdPreviewSurface ({}): its meshes show their displayColor.",
                         builder.name, id.empty() ? "no surface shader" : "its surface is " + id));
        return materialCache[key] = none;
    }
    auto ref = builder.build(*surface->shader, doubleSided);
    if (!ref.ok()) return ref.error();
    return materialCache[key] = *ref;
}

}  // namespace fa::usd
