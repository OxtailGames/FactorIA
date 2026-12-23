// The VRM importer's materials (MToon becomes the stock toon material), pictures and licence (vrm_import.h;
// docs/assets/ASSETS_CHARACTERS.md, "VRM").
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <optional>
#include <set>

#include "fa/core/strings.h"
#include "toon_material.h"
#include "vrm_import.h"

namespace fa::vrm_detail {

namespace {

constexpr std::size_t kMaxToonFiles = 512;  // material files; a character has a few dozen materials at most
constexpr const char* kOutlineMix =
    "MToon mixes the outline's colour with the light on the surface: the outline here keeps its own colour.";
constexpr const char* kZWrite = "MToon's transparentWithZWrite was not carried over: blended parts do not write depth.";
constexpr const char* kDrawOrder =
    "A material's custom draw order (renderQueue) was not carried over: blended parts are drawn far to near.";

// The PNG or JPEG bytes of image `index`; false when there is none to copy (with a warning).
bool picture_bytes(VrmFile& file, int index, std::vector<std::uint8_t>& out, std::string& extension) {
    const cgltf_image& image = file.data->images[index];
    out.clear();
    if (image.buffer_view) {
        const std::uint8_t* bytes = cgltf_buffer_view_data(image.buffer_view);
        if (bytes && image.buffer_view->size <= file.limits.maxFileBytes)
            out.assign(bytes, bytes + image.buffer_view->size);
    } else if (image.uri) {
        const std::string_view uri = image.uri;
        const std::size_t at = uri.find(";base64,");
        if (starts_with(uri, "data:") && at != std::string_view::npos && uri.size() - at <= file.limits.maxFileBytes) {
            const std::vector<unsigned char> decoded = base64_decode(uri.substr(at + 8));
            out.assign(decoded.begin(), decoded.end());
        }
    }
    constexpr std::uint8_t kPng[] = {0x89, 'P', 'N', 'G'};
    if (out.size() > 8 && std::memcmp(out.data(), kPng, 4) == 0)
        extension = ".png";
    else if (out.size() > 4 && out[0] == 0xff && out[1] == 0xd8 && out[2] == 0xff)
        extension = ".jpg";
    else {
        file.warn(std::format("Image {} is not an embedded PNG or JPEG, so it was left out.", index));
        out.clear();
        return false;
    }
    return true;
}

float srgb(float linear) {
    const float x = std::clamp(linear, 0.0f, 1.0f);
    const float v = x <= 0.0031308f ? x * 12.92f : 1.055f * std::pow(x, 1.0f / 2.4f) - 0.055f;
    return float(rounded(v, 4));
}

float linear(float encoded) {
    const float x = std::clamp(encoded, 0.0f, 1.0f);
    const float v = x <= 0.04045f ? x / 12.92f : std::pow((x + 0.055f) / 1.055f, 2.4f);
    return float(rounded(v, 5));
}

struct Builder {
    VrmFile& file;
    Materials out;
    std::string dir, stem;
    std::vector<int> imageSlot;  // per image of the file: -2 not asked, -1 unusable, else its index in out.images
    std::vector<std::string> imagePath;
    std::uint64_t imageBytes = 0;
    Error failed{};

    // Index in out.images of image `index` of the file, copied next to the model the first time; -1 = none.
    int image(int index) {
        if (index < 0) return -1;
        int& slot = imageSlot[std::size_t(index)];
        if (slot != -2) return slot;
        slot = -1;
        std::vector<std::uint8_t> bytes;
        std::string extension;
        if (!picture_bytes(file, index, bytes, extension)) return slot;
        // Many images may name the same bytes: their copies together stay within the limit.
        imageBytes += bytes.size();
        if (auto ok = check_import_limit(file.limits, ImportLimit::DecompressedBytes, imageBytes, file.name,
                                         "the pictures together");
            !ok.ok()) {
            failed = ok.error();
            return slot;
        }
        const std::string name = std::format("{}_{}{}", stem, index, extension);
        imagePath[std::size_t(index)] = dir + name;
        out.files.push_back({imagePath[std::size_t(index)], std::move(bytes)});
        slot = int(out.images.size());
        out.images.push_back(
            {text_of(Json(file.data->images[index].name ? file.data->images[index].name : ""), 80), {}, name});
        return slot;
    }

    int image_of_texture(const cgltf_texture* texture) {
        if (!texture) return -1;
        if (!texture->image) {
            file.warn("A texture without a PNG or JPEG picture (KTX2 or WebP only) was left out.");
            return -1;
        }
        return int(texture->image - file.data->images);
    }

    GltfSceneTexture slot_of(const cgltf_texture_view& view) {
        GltfSceneTexture t;
        t.image = image(image_of_texture(view.texture));
        if (t.image < 0) return t;
        t.texCoord = view.texcoord == 1 ? 1 : 0;
        if (view.texcoord > 1) file.warn("A texture reads a third set of UVs: it reads the first.");
        if (view.has_transform) file.warn("Texture transforms (KHR_texture_transform) were not carried over.");
        return t;
    }

    // The project path of the picture of glTF texture `index` (MToon's extra maps); "" = none.
    std::string path_of(const Json& index) {
        const int t = index_of(index, file.data->textures_count);
        if (t < 0) return {};
        const int i = image_of_texture(&file.data->textures[t]);
        return image(i) < 0 ? std::string() : imagePath[std::size_t(i)];
    }
    // The same texture as a map of the glb material.
    GltfSceneTexture slot_of(const Json& index) {
        GltfSceneTexture t;
        const int i = index_of(index, file.data->textures_count);
        if (i >= 0) t.image = image(image_of_texture(&file.data->textures[i]));
        return t;
    }

    GltfSceneMaterial base_material(const cgltf_material& m) {
        GltfSceneMaterial g;
        auto unit = [](float v, float fallback) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : fallback; };
        auto colour = [&](const float* c) { return Color{unit(c[0], 1.0f), unit(c[1], 1.0f), unit(c[2], 1.0f), 1.0f}; };
        if (m.has_pbr_metallic_roughness) {
            const cgltf_pbr_metallic_roughness& p = m.pbr_metallic_roughness;
            g.baseColor = colour(p.base_color_factor);
            g.baseColor.a = unit(p.base_color_factor[3], 1.0f);
            g.metallic = unit(p.metallic_factor, 0.0f);
            g.roughness = unit(p.roughness_factor, 1.0f);
            g.baseColorTexture = slot_of(p.base_color_texture);
            g.metallicRoughnessTexture = slot_of(p.metallic_roughness_texture);
        }
        g.emissive = colour(m.emissive_factor);
        if (m.has_emissive_strength && std::isfinite(m.emissive_strength.emissive_strength))
            g.emissiveStrength = std::clamp(m.emissive_strength.emissive_strength, 0.0f, 100.0f);
        g.emissiveTexture = slot_of(m.emissive_texture);
        g.normalTexture = slot_of(m.normal_texture);
        if (g.normalTexture.image >= 0 && std::isfinite(m.normal_texture.scale))
            g.normalScale = std::clamp(m.normal_texture.scale, -10.0f, 10.0f);
        g.occlusionTexture = slot_of(m.occlusion_texture);
        if (g.occlusionTexture.image >= 0) g.occlusionStrength = unit(m.occlusion_texture.scale, 1.0f);
        g.alphaMode = m.alpha_mode == cgltf_alpha_mode_mask    ? GltfAlphaMode::Mask
                      : m.alpha_mode == cgltf_alpha_mode_blend ? GltfAlphaMode::Blend
                                                               : GltfAlphaMode::Opaque;
        g.alphaCutoff = unit(m.alpha_cutoff, 0.5f);
        g.doubleSided = m.double_sided;
        if (m.has_clearcoat || m.has_sheen || m.has_transmission || m.has_anisotropy || m.has_specular || m.has_volume)
            file.warn("Only the metallic-roughness part of a material is carried over (VRM has no other layers).");
        return g;
    }

    // Without a light: the colour is what it emits.
    static void unlit(GltfSceneMaterial& g) {
        g.emissive = Color{g.baseColor.r, g.baseColor.g, g.baseColor.b, 1.0f};
        g.emissiveTexture = g.baseColorTexture;
        g.baseColor = Color{0.0f, 0.0f, 0.0f, g.baseColor.a};
        g.metallic = 0.0f;
        g.roughness = 1.0f;
    }

    static void set_colour(Json& params, const char* name, float r, float g, float b) {
        params[name] = Json::array({r, g, b, 1.0f});
    }
    void set_texture(Json& textures, const char* name, const Json& index) {
        if (std::string path = path_of(index); !path.empty()) textures[name] = path;
    }
    static void set_outline(assets_detail::ToonSpec& spec, bool screen, float width, float r, float g, float b) {
        if (!(width > 0.0f)) return;
        spec.outline = screen ? "screen" : "world";
        spec.params["outlineWidth"] = rounded(std::min(width, screen ? 0.05f : 0.2f), 5);
        set_colour(spec.params, "outlineColor", r, g, b);
    }

    // VRMC_materials_mtoon (VRM 1.0): colour factors are linear, the material's parameters sRGB.
    assets_detail::ToonSpec toon_1(const Json& m) {
        assets_detail::ToonSpec spec;
        auto colour = [&](const char* key, const char* name, float fallback) {
            const Vec3 c = vector3(at(m, key), {fallback, fallback, fallback});
            set_colour(spec.params, name, srgb(c.x), srgb(c.y), srgb(c.z));
        };
        auto value = [&](const char* key, const char* name, float fallback, float lo, float hi) {
            spec.params[name] = rounded(number(at(m, key), fallback, lo, hi), 4);
        };
        colour("shadeColorFactor", "shadeColor", 0.0f);
        spec.params["shadeFromBase"] = 0.0;  // MToon's shade colour is the shaded colour itself
        value("shadingShiftFactor", "shadingShift", 0.0f, -1.0f, 1.0f);
        value("shadingToonyFactor", "shadingToony", 0.9f, 0.0f, 1.0f);
        value("giEqualizationFactor", "ambientFlat", 0.9f, 0.0f, 1.0f);
        colour("parametricRimColorFactor", "rimColor", 0.0f);
        value("parametricRimFresnelPowerFactor", "rimPower", 5.0f, 0.1f, 50.0f);
        value("parametricRimLiftFactor", "rimLift", 0.0f, -1.0f, 1.0f);
        value("rimLightingMixFactor", "rimLighting", 1.0f, 0.0f, 1.0f);
        set_texture(spec.textures, "shadeTex", at(at(m, "shadeMultiplyTexture"), "index"));
        set_texture(spec.textures, "rimTex", at(at(m, "rimMultiplyTexture"), "index"));
        set_texture(spec.textures, "matcapTex", at(at(m, "matcapTexture"), "index"));
        if (spec.textures.contains("matcapTex")) colour("matcapFactor", "matcapColor", 1.0f);
        const std::string mode = text_of(at(m, "outlineWidthMode"), 40);
        if (mode == "worldCoordinates" || mode == "screenCoordinates") {
            const Vec3 c = vector3(at(m, "outlineColorFactor"), {});
            set_outline(spec, mode == "screenCoordinates", number(at(m, "outlineWidthFactor"), 0.0f, 0.0f, 1.0f),
                        srgb(c.x), srgb(c.y), srgb(c.z));
            if (spec.outline != "none")
                set_texture(spec.textures, "outlineMask", at(at(m, "outlineWidthMultiplyTexture"), "index"));
            if (spec.outline != "none" && std::max({c.x, c.y, c.z}) > 0.0f &&
                number(at(m, "outlineLightingMixFactor"), 1.0f, 0.0f, 1.0f) > 0.0f)
                file.warn(kOutlineMix);
        }
        if (!at(m, "shadingShiftTexture").is_null() || !at(m, "uvAnimationMaskTexture").is_null() ||
            number(at(m, "uvAnimationScrollXSpeedFactor"), 0.0f, -1e6f, 1e6f) != 0.0f ||
            number(at(m, "uvAnimationScrollYSpeedFactor"), 0.0f, -1e6f, 1e6f) != 0.0f ||
            number(at(m, "uvAnimationRotationSpeedFactor"), 0.0f, -1e6f, 1e6f) != 0.0f)
            file.warn("MToon's shading shift texture and UV animation have no place in the toon material.");
        return spec;
    }

    // "VRM/MToon" (VRM 0.x): Unity material properties, colours already sRGB. Overrides the glTF material's colour,
    // maps, alpha and culling, which 0.x exporters fill in only roughly.
    assets_detail::ToonSpec toon_0(const Json& m, GltfSceneMaterial& g) {
        assets_detail::ToonSpec spec;
        const Json& floats = at(m, "floatProperties");
        const Json& vectors = at(m, "vectorProperties");
        const Json& textures = at(m, "textureProperties");
        auto scalar = [&](const char* key, float fallback) { return number(at(floats, key), fallback, -1e4f, 1e4f); };
        auto vec = [&](const char* key, Color fallback) {
            const Json& v = at(vectors, key);
            auto part = [&](std::size_t i, float d) { return number(at(v, i), d, 0.0f, 1.0f); };
            return Color{part(0, fallback.r), part(1, fallback.g), part(2, fallback.b), part(3, fallback.a)};
        };
        auto colour = [&](const char* key, const char* name, Color fallback) {
            const Color c = vec(key, fallback);
            set_colour(spec.params, name, float(rounded(c.r, 4)), float(rounded(c.g, 4)), float(rounded(c.b, 4)));
        };

        if (!at(vectors, "_Color").is_null()) {
            const Color c = vec("_Color", {1.0f, 1.0f, 1.0f, 1.0f});
            g.baseColor = Color{linear(c.r), linear(c.g), linear(c.b), c.a};
        }
        if (auto t = slot_of(at(textures, "_MainTex")); t.image >= 0) g.baseColorTexture = t;
        if (auto t = slot_of(at(textures, "_BumpMap")); t.image >= 0) {
            g.normalTexture = t;
            g.normalScale = std::clamp(scalar("_BumpScale", 1.0f), -10.0f, 10.0f);
        }
        // The one colour 0.x writes linear and past 1 (an HDR property): the part above 1 is the emissive strength.
        if (const Json& v = at(vectors, "_EmissionColor"); !v.is_null()) {
            auto part = [&](std::size_t i) { return number(at(v, i), 0.0f, 0.0f, 100.0f); };
            const float r = part(0), green = part(1), blue = part(2), m1 = std::max({1.0f, r, green, blue});
            g.emissive =
                Color{float(rounded(r / m1, 5)), float(rounded(green / m1, 5)), float(rounded(blue / m1, 5)), 1.0f};
            g.emissiveStrength = float(rounded(m1, 4));
        }
        if (auto t = slot_of(at(textures, "_EmissionMap")); t.image >= 0) g.emissiveTexture = t;
        g.metallic = 0.0f;
        g.roughness = 1.0f;
        const float blend = scalar("_BlendMode", 0.0f);
        g.alphaMode = blend >= 1.5f   ? GltfAlphaMode::Blend
                      : blend >= 0.5f ? GltfAlphaMode::Mask
                                      : GltfAlphaMode::Opaque;
        if (g.alphaMode == GltfAlphaMode::Mask) g.alphaCutoff = std::clamp(scalar("_Cutoff", 0.5f), 0.0f, 1.0f);
        // Off (0) and Front (1) both show back faces; only Back (2) is one-sided.
        g.doubleSided = scalar("_CullMode", 2.0f) < 1.5f;

        // The 0.x shading numbers in 1.0's terms.
        const float shade = std::clamp(scalar("_ShadeShift", 0.0f), -1.0f, 1.0f);
        const float hard = std::clamp(scalar("_ShadeToony", 0.9f), 0.0f, 1.0f);
        const float toony = hard + (1.0f - hard) * (0.5f + 0.5f * shade);
        colour("_ShadeColor", "shadeColor", {0.97f, 0.81f, 0.86f, 1.0f});
        spec.params["shadeFromBase"] = 0.0;
        spec.params["shadingShift"] = rounded(std::clamp(-shade - (1.0f - toony), -1.0f, 1.0f), 4);
        spec.params["shadingToony"] = rounded(std::clamp(toony, 0.0f, 1.0f), 4);
        spec.params["ambientFlat"] = rounded(1.0f - std::clamp(scalar("_IndirectLightIntensity", 0.1f), 0.0f, 1.0f), 4);
        colour("_RimColor", "rimColor", {0.0f, 0.0f, 0.0f, 1.0f});
        spec.params["rimPower"] = rounded(std::clamp(scalar("_RimFresnelPower", 1.0f), 0.1f, 50.0f), 4);
        spec.params["rimLift"] = rounded(std::clamp(scalar("_RimLift", 0.0f), -1.0f, 1.0f), 4);
        spec.params["rimLighting"] = rounded(std::clamp(scalar("_RimLightingMix", 0.0f), 0.0f, 1.0f), 4);
        set_texture(spec.textures, "shadeTex", at(textures, "_ShadeTexture"));
        // Without a shade picture the shaded side takes the main one (times the shade colour), so it keeps its detail.
        if (!spec.textures.contains("shadeTex")) set_texture(spec.textures, "shadeTex", at(textures, "_MainTex"));
        set_texture(spec.textures, "rimTex", at(textures, "_RimTexture"));
        set_texture(spec.textures, "matcapTex", at(textures, "_SphereAdd"));
        if (spec.textures.contains("matcapTex")) set_colour(spec.params, "matcapColor", 1.0f, 1.0f, 1.0f);
        const float mode = scalar("_OutlineWidthMode", 0.0f);
        if (mode >= 0.5f) {
            const bool screen = mode >= 1.5f;
            const Color c = vec("_OutlineColor", {0.0f, 0.0f, 0.0f, 1.0f});
            // 0.x widths are in centimetres (world) or half per cent of the screen's height (screen).
            const float width = std::clamp(scalar("_OutlineWidth", 0.5f), 0.0f, 100.0f) * (screen ? 0.005f : 0.01f);
            set_outline(spec, screen, width, float(rounded(c.r, 4)), float(rounded(c.g, 4)), float(rounded(c.b, 4)));
            if (spec.outline != "none") set_texture(spec.textures, "outlineMask", at(textures, "_OutlineWidthTexture"));
            if (spec.outline != "none" && std::max({c.r, c.g, c.b}) > 0.0f &&
                scalar("_OutlineColorMode", 0.0f) >= 0.5f && scalar("_OutlineLightingMix", 1.0f) > 0.0f)
                file.warn(kOutlineMix);
        }
        if (blend >= 2.5f) file.warn(kZWrite);
        // Blended parts alone: the order of opaque ones changes nothing that is drawn.
        if (g.alphaMode == GltfAlphaMode::Blend) {
            const int queue = int(number(at(m, "renderQueue"), -1.0f, -1.0f, 10000.0f));
            if (queue != -1 && queue != (blend >= 2.5f ? 2501 : 3000)) file.warn(kDrawOrder);
        }
        return spec;
    }
};

}  // namespace

Result<Materials> read_materials(VrmFile& file, const std::string& dir, const std::string& stem) {
    const std::size_t count = file.data->materials_count;
    Builder b{file,
              {},
              dir,
              stem,
              std::vector<int>(file.data->images_count, -2),
              std::vector<std::string>(file.data->images_count),
              0,
              {}};
    std::map<std::string, int> names, fileNames;
    std::size_t toons = 0;
    const Json& materials = at(file.gltf, "materials");
    const Json& properties = at(file.vrm, "materialProperties");
    for (std::size_t i = 0; i < count; ++i) {
        const cgltf_material& m = file.data->materials[i];
        GltfSceneMaterial g = b.base_material(m);
        // The name as the JSON means it (cgltf keeps the escapes), which is the name the engine reads from the model and
        // the key of MeshRenderer.materials. A quote or a backslash has to be escaped again in the written model.
        std::string name = text_of(at(at(materials, i), "name"), 80);
        for (char& c : name)
            if (c == '"' || c == '\\') c = '_';
        if (name.empty()) name = "material_" + std::to_string(i);
        g.name = unique_name(name, names);

        assets_detail::ToonSpec spec;
        bool toon = false;
        if (file.v1) {
            const Json& mtoon = at(at(at(materials, i), "extensions"), "VRMC_materials_mtoon");
            if (mtoon.is_object()) {
                spec = b.toon_1(mtoon);
                toon = true;
                spec.alphaMode = g.alphaMode == GltfAlphaMode::Mask    ? "clip"
                                 : g.alphaMode == GltfAlphaMode::Blend ? "blend"
                                                                       : "opaque";
                spec.doubleSided = g.doubleSided;
                const Json& zwrite = at(mtoon, "transparentWithZWrite");
                if (zwrite.is_boolean() && zwrite.get<bool>()) file.warn(kZWrite);
                if (g.alphaMode == GltfAlphaMode::Blend &&
                    number(at(mtoon, "renderQueueOffsetNumber"), 0.0f, -100.0f, 100.0f) != 0.0f)
                    file.warn(kDrawOrder);
            } else if (m.unlit) {
                Builder::unlit(g);
            }
        } else {
            const Json& p = at(properties, i);
            const std::string shader = text_of(at(p, "shader"), 80);
            // Offset x, y and scale x, y of the main picture; the toon and unlit materials here have no such setting.
            if (const Json& st = at(at(p, "vectorProperties"), "_MainTex"); st.is_array()) {
                constexpr std::array<float, 4> kIdentity{0.0f, 0.0f, 1.0f, 1.0f};
                for (std::size_t k = 0; k < kIdentity.size(); ++k)
                    if (std::fabs(number(at(st, k), kIdentity[k], -1e4f, 1e4f) - kIdentity[k]) > 1e-4f)
                        file.warn("The offset or scale of a material's main texture was not carried over.");
            }
            if (shader == "VRM/MToon") {
                spec = b.toon_0(p, g);
                toon = true;
                spec.alphaMode = g.alphaMode == GltfAlphaMode::Mask    ? "clip"
                                 : g.alphaMode == GltfAlphaMode::Blend ? "blend"
                                                                       : "opaque";
                spec.doubleSided = g.doubleSided;
            } else if (starts_with(shader, "VRM/Unlit") || m.unlit) {
                if (auto t = b.slot_of(at(at(p, "textureProperties"), "_MainTex")); t.image >= 0)
                    g.baseColorTexture = t;
                Builder::unlit(g);
            }
        }
        if (toon && toons >= kMaxToonFiles) {
            file.warn(std::format("Only the first {} toon materials were written.", kMaxToonFiles));
            toon = false;
        }
        if (toon) {
            if (spec.alphaMode == "clip") spec.params["alphaCutoff"] = rounded(g.alphaCutoff, 4);
            spec.doc = "Toon material of '" + g.name + "', from " + file.name + ".";
            auto document = assets_detail::toon_material_document(spec);
            if (!document.ok()) return document.error();
            const std::string safe = assets_detail::safe_file_name(g.name, "material");
            const std::string path = dir + stem + "." + unique_name(safe.substr(0, 60), fileNames) + ".material.json";
            const std::string text = document->dump(2) + "\n";
            b.out.files.push_back({path, std::vector<std::uint8_t>(text.begin(), text.end())});
            b.out.assignment[g.name] = path;
            ++toons;
        }
        if (!b.failed.message.empty()) return b.failed;
        b.out.materials.push_back(std::move(g));
    }
    if (toons > 0) {
        auto source = assets_detail::toon_shader_source();
        if (!source.ok()) return source.error();
        assets_detail::OutFile shader{assets_detail::kToonShaderPath,
                                      std::vector<std::uint8_t>(source->begin(), source->end())};
        shader.shared = true;
        b.out.files.push_back(std::move(shader));
    }
    return std::move(b.out);
}

// ---------------------------------------------------------------------------------------------------------- licence --

Meta read_meta(VrmFile& file) {
    Meta out;
    const Json& meta = at(file.vrm, "meta");
    const std::string name = text_of(at(meta, file.v1 ? "name" : "title"), 200);
    std::vector<std::string> authors;
    if (file.v1) {
        const Json& list = at(meta, "authors");
        for (std::size_t i = 0; i < std::min<std::size_t>(size_of(list), 16); ++i)
            if (std::string a = text_of(at(list, i), 100); !a.empty()) authors.push_back(std::move(a));
    } else if (std::string a = text_of(at(meta, "author"), 100); !a.empty()) {
        authors.push_back(std::move(a));
    }
    const std::string author = text_of(Json(join(authors, ", ")), 500);

    Json& d = out.details;
    auto keep = [&](const char* key, std::size_t max = 300) {
        const Json& v = at(meta, key);
        if (std::string s = text_of(v, max); !s.empty())
            d[key] = s;
        else if (v.is_boolean())
            d[key] = v.get<bool>();
    };
    if (const Json& list = at(meta, "references"); file.v1 && list.is_array()) {
        Json references = Json::array();
        for (std::size_t i = 0; i < std::min<std::size_t>(size_of(list), 16); ++i)
            if (std::string r = text_of(at(list, i), 300); !r.empty()) references.push_back(std::move(r));
        if (!references.empty()) d["references"] = std::move(references);
    }
    for (const char* key : {"version",
                            "contactInformation",
                            "copyrightInformation",
                            "thirdPartyLicenses",
                            "licenseUrl",
                            "avatarPermission",
                            "allowExcessivelyViolentUsage",
                            "allowExcessivelySexualUsage",
                            "commercialUsage",
                            "allowPoliticalOrReligiousUsage",
                            "allowAntisocialOrHateUsage",
                            "creditNotation",
                            "allowRedistribution",
                            "modification",
                            "otherLicenseUrl",
                            "reference",
                            "allowedUserName",
                            "violentUssageName",
                            "sexualUssageName",
                            "commercialUssageName",
                            "otherPermissionUrl",
                            "licenseName"})
        keep(key);
    if (!name.empty()) d["name"] = name;
    if (!author.empty()) d["authors"] = author;

    // The terms in words, which the export's licence check reads (docs/EXPORTING.md).
    std::vector<std::string> terms;
    std::string id = file.v1 ? "LicenseRef-VRM-1.0" : "LicenseRef-VRM";
    std::optional<bool> redistribution, modification, commercial;  // empty: the licence does not say
    bool credit = false;
    std::string url;
    if (file.v1) {
        const Json& redistribute = at(meta, "allowRedistribution");
        const bool shareable = redistribute.is_boolean() && redistribute.get<bool>();
        redistribution = shareable;
        terms.emplace_back(shareable ? "redistribution allowed" : "redistribution prohibited");
        const std::string change = text_of(at(meta, "modification"), 60);
        modification = change == "allowModification" || change == "allowModificationRedistribution";
        terms.emplace_back(
            change == "allowModificationRedistribution" ? "modification and redistribution of changes allowed"
            : change == "allowModification" ? "modification allowed, changed versions not to be redistributed"
                                            : "no derivatives (modification prohibited)");
        const std::string use = text_of(at(meta, "commercialUsage"), 40);
        commercial = use == "corporation" || use == "personalProfit";
        terms.emplace_back(use == "corporation"      ? "commercial use allowed"
                           : use == "personalProfit" ? "commercial use by individuals only"
                                                     : "non-commercial use only");
        credit = text_of(at(meta, "creditNotation"), 40) != "unnecessary";
        terms.emplace_back(credit ? "credit required" : "credit not required");
        url = text_of(at(meta, "licenseUrl"), 300);
    } else {
        const std::string licence = text_of(at(meta, "licenseName"), 60);
        const std::pair<const char*, const char*> kCreativeCommons[] = {{"CC0", "CC0-1.0"},
                                                                        {"CC_BY", "CC-BY-4.0"},
                                                                        {"CC_BY_NC", "CC-BY-NC-4.0"},
                                                                        {"CC_BY_SA", "CC-BY-SA-4.0"},
                                                                        {"CC_BY_NC_SA", "CC-BY-NC-SA-4.0"},
                                                                        {"CC_BY_ND", "CC-BY-ND-4.0"},
                                                                        {"CC_BY_NC_ND", "CC-BY-NC-ND-4.0"}};
        for (const auto& [from, to] : kCreativeCommons)
            if (licence == from) {
                id = to;
                terms.emplace_back(to);
                redistribution = true;
                modification = licence.find("_ND") == std::string::npos;
                commercial = licence.find("_NC") == std::string::npos;
            }
        // "Other", an empty name or one that is not of the list says nothing: no permission is assumed.
        if (licence == "Redistribution_Prohibited") {
            redistribution = false;
            terms.emplace_back("redistribution prohibited");
        }
        credit = starts_with(licence, "CC_BY");
        const std::string use = text_of(at(meta, "commercialUssageName"), 20);
        if (use == "Disallow") {
            commercial = false;
            terms.emplace_back("non-commercial use only");
        } else if (use == "Allow") {
            if (!commercial) commercial = true;
            terms.emplace_back("commercial use allowed");
        }
        if (!redistribution)
            terms.emplace_back("redistribution and modification undetermined (see the author's terms)");
        url = text_of(at(meta, "otherLicenseUrl"), 300);
    }
    if (!url.empty()) terms.push_back(url);

    Json& p = out.provenance;
    if (!author.empty()) p["author"] = author;
    p["license"] = (file.v1 ? std::string("VRM 1.0 licence: ") : std::string("VRM licence: ")) + join(terms, "; ");
    p["licenseId"] = id;
    if (credit && !author.empty())
        p["attribution"] = text_of(Json((name.empty() ? file.name : name) + " by " + author), 900);
    if (redistribution == false)
        file.warn("The model's licence does not allow redistributing it: shipping it inside a game may need the "
                  "author's permission.");
    if (modification == false)
        file.warn("The model's licence does not allow modifying it, and importing converts it: check that your use is "
                  "allowed.");
    if (commercial == false) file.warn("The model's licence allows non-commercial use only.");
    if (!redistribution)
        file.warn(
            "The model's licence does not say whether it may be redistributed or modified (licenseName 'Other' or "
            "empty): check the author's terms before you ship it.");
    auto answer = [](std::optional<bool> v) { return v ? Json(*v) : Json("undetermined"); };
    d["redistributionAllowed"] = answer(redistribution);
    d["modificationAllowed"] = answer(modification);
    d["commercialUseAllowed"] = answer(commercial);

    const int thumbnail = file.v1 ? index_of(at(meta, "thumbnailImage"), file.data->images_count) : [&] {
        const int t = index_of(at(meta, "texture"), file.data->textures_count);
        const cgltf_image* image = t < 0 ? nullptr : file.data->textures[t].image;
        return image ? int(image - file.data->images) : -1;
    }();
    if (thumbnail >= 0 && !picture_bytes(file, thumbnail, out.thumbnail, out.thumbnailExtension)) out.thumbnail.clear();
    return out;
}

}  // namespace fa::vrm_detail
