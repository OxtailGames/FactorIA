#include "model_paint_bake.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <optional>
#include <unordered_map>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/model_texture.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/project_fs.h"
#include "model_texture_bake.h"
#include "util.h"

namespace fa::model_paint_detail {

namespace {

namespace stdfs = std::filesystem;

constexpr float kHeightDepth = 0.02f;  // the whole height range, as a fraction of the model's diagonal

bool in_project(const std::string& projectDir, const std::string& rel) {
    auto path = resolve_project_path(projectDir, rel);
    std::error_code ec;
    return path.ok() && stdfs::is_regular_file(*path, ec);
}

Result<void> write_picture(const std::string& projectDir, const std::string& rel, const Image& image) {
    auto path = assets_detail::project_write_path(projectDir, rel);
    if (!path.ok()) return path.error();
    const std::vector<std::uint8_t> png = encode_png(image);
    const std::string_view bytes(reinterpret_cast<const char*>(png.data()), png.size());
    if (auto old = tooling_detail::read_file(*path); old && *old == bytes) return {};
    std::string err;
    if (!tooling_detail::write_file(*path, bytes, &err))
        return make_error("Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    return {};
}

// The composed picture of a channel document, brought up to date (and resized to the atlas when its size changed).
Result<Image> channel_picture(const std::string& projectDir, const std::string& rel, int size, std::string& png,
                              bool& resized) {
    const auto text = tooling_detail::read_file(assets_detail::project_file(projectDir, rel));
    if (!text) return make_error("Cannot read '" + rel + "'.", "Check the file.");
    auto json = parse_json(*text, rel);
    if (!json.ok())
        return make_error(rel + ": " + json.error().message,
                          "Fix the JSON, or delete the file: what was painted on that channel is lost with it.");
    const auto side = [&json](const char* key) {
        const auto it = json->is_object() ? json->find(key) : json->end();
        return it != json->end() && it->is_number_integer() ? it->get<std::int64_t>() : std::int64_t(0);
    };
    resized = side("width") != size || side("height") != size;
    if (resized && json->is_object()) {
        (*json)["width"] = size;
        (*json)["height"] = size;
        auto saved = save_image_document(projectDir, rel, *json, true);
        if (!saved.ok()) return make_error(rel + ": " + saved.error().message, saved.error().hint);
        png = saved->output;
    } else {
        auto loaded = load_image_document(projectDir, rel);
        if (!loaded.ok()) return make_error(loaded.error().message, loaded.error().hint);
        png = image_document_output(*loaded, rel);
        auto baked = bake_image_document(projectDir, rel, {true});
        if (!baked.ok()) return make_error(rel + ": " + baked.error().message, baked.error().hint);
    }
    auto image = assets_detail::load_image(assets_detail::project_file(projectDir, png),
                                           assets_detail::project_import_limits(projectDir));
    if (!image.ok()) return make_error(png + ": " + image.error().message, image.error().hint);
    if (image->width != size || image->height != size)
        return make_error(
            std::format("'{}' is {}x{}, not the {}x{} of the atlas.", png, image->width, image->height, size, size),
            "Run image.bake on '" + rel + "'.");
    return image;
}

bool anything_painted(const Image& image) {
    for (std::size_t i = 3; i < image.rgba.size(); i += 4)
        if (image.rgba[i] != 0) return true;
    return false;
}

std::uint8_t to_byte(float v) { return std::uint8_t(std::lround((v > 0 ? (v < 1 ? v : 1) : 0) * 255.0f)); }

float srgb_to_linear(float v) { return v <= 0.04045f ? v / 12.92f : det::pow((v + 0.055f) / 1.055f, 2.4f); }
float linear_to_srgb(float v) { return v <= 0.0031308f ? v * 12.92f : 1.055f * det::pow(v, 1.0f / 2.4f) - 0.055f; }

struct Atlas {
    ModelTexelMap map;
    std::vector<std::uint32_t> submesh;  // per triangle

    std::size_t texels() const { return std::size_t(map.size) * std::size_t(map.size); }
    // the submesh whose material a texel shows (the first one where no triangle reaches)
    std::size_t material_of(std::size_t i) const { return map.has(i) ? submesh[std::size_t(map.triangle[i])] : 0; }
};

Image blank(int size, std::array<std::uint8_t, 4> fill) {
    Image out;
    out.width = out.height = size;
    out.rgba.resize(std::size_t(size) * std::size_t(size) * 4);
    for (std::size_t i = 0; i < out.rgba.size(); ++i) out.rgba[i] = fill[i % 4];
    return out;
}

// glTF's metallic-roughness picture: G roughness, B metal. Unpainted texels keep the material's numbers.
Image metal_rough_map(const Atlas& atlas, const MeshData& mesh, const Image* rough, const Image* metal) {
    Image out = blank(atlas.map.size, {255, 255, 0, 255});
    for (std::size_t i = 0; i < atlas.texels(); ++i) {
        const MeshMaterial& m = mesh.submeshes[atlas.material_of(i)].material;
        const auto value = [i](const Image* painted, float base) {
            if (!painted) return base;
            const float a = float(painted->rgba[i * 4 + 3]) / 255.0f;
            return base * (1 - a) + float(painted->rgba[i * 4]) / 255.0f * a;
        };
        out.rgba[i * 4 + 1] = to_byte(value(rough, m.roughness.value_or(0.6f)));
        out.rgba[i * 4 + 2] = to_byte(value(metal, m.metallic.value_or(0.0f)));
    }
    return out;
}

// The tangent-space normal map (glTF: +x along u, +y up the picture) of the painted heights.
Image normal_map(const Atlas& atlas, const MeshData& mesh, const Image& height) {
    const ModelTexelMap& map = atlas.map;
    const int size = map.size;
    Vec3 lo = map.positions.front()[0], hi = lo;
    for (const auto& t : map.positions)
        for (const Vec3& p : t) {
            lo = min(lo, p);
            hi = max(hi, p);
        }
    const float depth = length(hi - lo) * kHeightDepth;

    // the length in metres of one texel along u and along v, per triangle
    std::vector<Vec2> step(map.positions.size());
    for (std::size_t t = 0; t < map.positions.size(); ++t) {
        const auto& p = map.positions[t];
        std::array<Vec2, 3> uv{};
        for (std::size_t k = 0; k < 3; ++k) {
            const std::size_t v = mesh.indices[t * 3 + k];
            uv[k] = {mesh.uvs[v * 2] * float(size), mesh.uvs[v * 2 + 1] * float(size)};
        }
        const Vec2 d1{uv[1].x - uv[0].x, uv[1].y - uv[0].y}, d2{uv[2].x - uv[0].x, uv[2].y - uv[0].y};
        const float area = d1.x * d2.y - d2.x * d1.y;
        if (!(std::fabs(area) > 1e-6f)) continue;
        const Vec3 e1 = p[1] - p[0], e2 = p[2] - p[0];
        step[t] = {length((e1 * d2.y - e2 * d1.y) / area), length((e2 * d1.x - e1 * d2.x) / area)};
    }

    const auto level = [&height](std::size_t i) {
        const float a = float(height.rgba[i * 4 + 3]) / 255.0f;
        return 0.5f + a * (float(height.rgba[i * 4]) / 255.0f - 0.5f);
    };
    // A bled texel repeats the surface point of the texel it was bled from: it takes that texel's normal.
    struct Key {
        std::int32_t triangle;
        std::uint32_t b1, b2;
        bool operator==(const Key&) const = default;
    };
    struct Hash {
        std::size_t operator()(const Key& k) const {
            return std::size_t(k.b1) * 0x9e3779b1u ^ std::size_t(k.b2) * 0x85ebca77u ^ std::size_t(k.triangle);
        }
    };
    const auto key_of = [&map](std::size_t i) {
        Key k{map.triangle[i], 0, 0};
        std::memcpy(&k.b1, &map.b1[i], 4);
        std::memcpy(&k.b2, &map.b2[i], 4);
        return k;
    };
    std::unordered_map<Key, std::array<std::uint8_t, 3>, Hash> bled;  // looked up only, never walked
    for (std::size_t i = 0; i < atlas.texels(); ++i)
        if (map.has(i) && map.bled[i]) bled.emplace(key_of(i), std::array<std::uint8_t, 3>{128, 128, 255});

    Image out = blank(size, {128, 128, 255, 255});
    for (std::size_t i = 0; i < atlas.texels(); ++i) {
        if (!map.has(i) || map.bled[i]) continue;
        const Vec2 len = step[std::size_t(map.triangle[i])];
        const int x = int(i % std::size_t(size)), y = int(i / std::size_t(size));
        const Vec3 here = map.point(i);
        const float centre = level(i);
        const auto slope = [&](int dx, int dy, float texel) {
            if (!(texel > 0)) return 0.0f;
            float ends[2] = {centre, centre};
            int sides = 0;
            for (int s = 0; s < 2; ++s) {
                const int nx = x + (s ? dx : -dx), ny = y + (s ? dy : -dy);
                if (nx < 0 || ny < 0 || nx >= size || ny >= size) continue;
                const std::size_t j = std::size_t(ny) * std::size_t(size) + std::size_t(nx);
                // a neighbour in the atlas that is another place on the model says nothing about the slope here
                if (!map.has(j) || length(map.point(j) - here) > texel * 4) continue;
                ends[s] = level(j);
                ++sides;
            }
            return sides ? (ends[1] - ends[0]) * depth / (float(sides) * texel) : 0.0f;
        };
        const Vec3 n = normalize(Vec3{-slope(1, 0, len.x), slope(0, 1, len.y), 1.0f});
        const std::array<std::uint8_t, 3> rgb = {to_byte(n.x * 0.5f + 0.5f), to_byte(n.y * 0.5f + 0.5f),
                                                 to_byte(n.z * 0.5f + 0.5f)};
        std::copy(rgb.begin(), rgb.end(), &out.rgba[i * 4]);
        if (auto it = bled.find(key_of(i)); it != bled.end()) it->second = rgb;
    }
    for (std::size_t i = 0; i < atlas.texels(); ++i)
        if (map.has(i) && map.bled[i]) {
            const auto& rgb = bled.find(key_of(i))->second;
            std::copy(rgb.begin(), rgb.end(), &out.rgba[i * 4]);
        }
    return out;
}

// The emissive picture: painted colours over each material's own emission. `scale` is the factor the materials get.
Image emissive_map(const Atlas& atlas, const MeshData& mesh, const Image& painted, float& scale) {
    scale = 1;
    for (const MeshSubmesh& sm : mesh.submeshes)
        scale = std::max({scale, sm.material.emissive.r, sm.material.emissive.g, sm.material.emissive.b});
    std::array<float, 256> decode{};
    for (std::size_t v = 0; v < 256; ++v) decode[v] = srgb_to_linear(float(v) / 255.0f);
    // unpainted texels of one material are all alike
    std::vector<std::array<std::uint8_t, 4>> own;
    for (const MeshSubmesh& sm : mesh.submeshes) {
        const Color e = sm.material.emissive;
        own.push_back({to_byte(linear_to_srgb(std::max(0.0f, e.r) / scale)),
                       to_byte(linear_to_srgb(std::max(0.0f, e.g) / scale)),
                       to_byte(linear_to_srgb(std::max(0.0f, e.b) / scale)), 255});
    }
    Image out = blank(atlas.map.size, {0, 0, 0, 255});
    for (std::size_t i = 0; i < atlas.texels(); ++i) {
        const std::size_t m = atlas.material_of(i);
        const float a = float(painted.rgba[i * 4 + 3]) / 255.0f;
        if (!(a > 0)) {
            std::copy(own[m].begin(), own[m].end(), &out.rgba[i * 4]);
            continue;
        }
        const Color e = mesh.submeshes[m].material.emissive;
        const float base[3] = {e.r, e.g, e.b};
        for (std::size_t c = 0; c < 3; ++c) {
            const float linear = decode[painted.rgba[i * 4 + c]] * a + std::max(0.0f, base[c]) * (1 - a);
            out.rgba[i * 4 + c] = to_byte(linear_to_srgb(linear / scale));
        }
    }
    return out;
}

}  // namespace

std::string channel_document(const ModelDoc& doc, const std::string& output, PaintChannel channel) {
    if (channel == PaintChannel::Base) return model_texture_detail::document_path(doc, output);
    return model_texture_detail::output_stem(output) + "." + paint_channel_name(channel) + kImageDocSuffix;
}

Json new_channel_document(const std::string& projectDir, const std::string& rel, PaintChannel channel,
                          const std::string& output, int size, const std::string& doing, const std::string& otherwise,
                          const char* painters) {
    const std::string name = paint_channel_name(channel);
    const auto exists = [&projectDir](const std::string& file) {
        auto path = resolve_project_path(projectDir, file);
        return path.ok() && tooling_detail::read_file(*path).has_value();
    };
    if (exists(rel))
        assets_detail::fail("invalid_argument",
                            doing + " '" + rel + "', which already exists and was not made by model.paint.",
                            "Move or rename that file" + otherwise + ".");
    // the picture the document bakes to must not be a file somebody else made
    const std::string png = image_document_output(ImageDocument{}, rel);
    if (exists(png)) {
        const Json recipe = assets_detail::recipe_of(assets::entry(png));
        const Json args = recipe.is_object() ? recipe.value("args", Json()) : Json();
        const auto text = [](const Json& object, const char* key) {
            const auto it = object.is_object() ? object.find(key) : object.end();
            return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
        };
        if (text(recipe, "command") != "image.bake" || text(args, "path") != rel)
            assets_detail::fail("invalid_argument",
                                doing + " '" + png + "', which already exists and was not made by it.",
                                "Move or rename that file.");
    }
    return Json::object({{"format", kImageDocFormat},
                         {"paintChannel", name},
                         {"width", size},
                         {"height", size},
                         {"description", "What was painted on the " + name + " of the model " + output + " (" +
                                             painters + "). Transparent: the material's own value."},
                         {"layers", Json::array()}});
}

bool is_paint_document(const std::string& projectDir, const std::string& rel, PaintChannel channel) {
    if (!in_project(projectDir, rel)) return false;
    const auto text = tooling_detail::read_file(assets_detail::project_file(projectDir, rel));
    if (!text) return false;
    const auto json = parse_json(*text, rel);
    if (!json.ok()) return text->find("\"paintChannel\"") != std::string::npos;
    if (!json->is_object()) return false;
    const auto it = json->find("paintChannel");
    return it != json->end() && it->is_string() && it->get<std::string>() == paint_channel_name(channel);
}

std::vector<std::pair<PaintChannel, std::string>> painted_channels(const std::string& projectDir, const ModelDoc& doc,
                                                                   const std::string& output) {
    std::vector<std::pair<PaintChannel, std::string>> out;
    if (!doc.texturing) return out;
    for (const PaintChannel c : kPaintChannels) {
        if (c == PaintChannel::Base) continue;
        std::string rel = channel_document(doc, output, c);
        if (is_paint_document(projectDir, rel, c)) out.emplace_back(c, std::move(rel));
    }
    return out;
}

std::vector<std::string> derived_files(const std::string& output) {
    const std::string stem = model_texture_detail::output_stem(output);
    return {stem + ".baked_metalrough.png", stem + ".baked_normal.png", stem + ".baked_emissive.png"};
}

Result<PaintedMaps> apply_paint(const std::string& projectDir, const ModelDoc& doc, MeshData& mesh,
                                const std::string& output, int size, int bleed, bool layoutMoved) {
    PaintedMaps out;
    std::array<std::optional<Image>, std::size(kPaintChannels)> painted;
    for (const auto& [channel, rel] : painted_channels(projectDir, doc, output)) {
        std::string png;
        bool resized = false;
        auto image = channel_picture(projectDir, rel, size, png, resized);
        if (!image.ok()) return image.error();
        out.inputs.push_back(rel);
        out.inputs.push_back(png);
        if (!anything_painted(*image)) continue;
        // what the wear entries paint is measured again at every bake: only paint of yours can be left behind
        if ((resized || layoutMoved) && model_texture_detail::user_painted(projectDir, rel))
            out.warnings.push_back(
                std::format("The uv layout or the texture size changed since the last bake: what you painted on the {} "
                            "channel ('{}') "
                            "keeps its pixels, which no longer line up with the model. Paint it again.",
                            paint_channel_name(channel), rel));
        painted[std::size_t(channel)] = std::move(*image);
    }
    const auto of = [&painted](PaintChannel c) -> const Image* {
        const auto& image = painted[std::size_t(c)];
        return image ? &*image : nullptr;
    };
    const Image* rough = of(PaintChannel::Roughness);
    const Image* metal = of(PaintChannel::Metal);
    const Image* height = of(PaintChannel::Height);
    const Image* emission = of(PaintChannel::Emission);
    if ((!rough && !metal && !height && !emission) || mesh.submeshes.empty()) return out;

    Atlas atlas;
    {
        auto map = model_texel_map(mesh, size, std::max(bleed, 2));
        if (!map.ok()) return map.error();
        atlas.map = std::move(*map);
    }
    if (atlas.map.positions.empty()) return out;
    atlas.submesh.assign(atlas.map.positions.size(), 0);
    for (std::size_t s = 0; s < mesh.submeshes.size(); ++s) {
        const MeshSubmesh& sm = mesh.submeshes[s];
        const std::size_t end = std::min(atlas.submesh.size(), (std::size_t(sm.start) + sm.count) / 3);
        for (std::size_t t = sm.start / 3; t < end; ++t) atlas.submesh[t] = std::uint32_t(s);
    }

    const std::vector<std::string> files = derived_files(output);
    const auto write = [&](const std::string& rel, const Image& image) -> Result<void> {
        out.files.push_back(rel);
        return write_picture(projectDir, rel, image);
    };
    if (rough || metal) {
        if (auto w = write(files[0], metal_rough_map(atlas, mesh, rough, metal)); !w.ok()) return w.error();
        for (MeshSubmesh& sm : mesh.submeshes) {
            sm.material.metalRoughTexture = files[0];
            sm.material.metallic = 1.0f;
            sm.material.roughness = 1.0f;
        }
    }
    if (height) {
        if (auto w = write(files[1], normal_map(atlas, mesh, *height)); !w.ok()) return w.error();
        for (MeshSubmesh& sm : mesh.submeshes) {
            sm.material.normalTexture = files[1];
            sm.material.normalScale = 1.0f;
        }
    }
    if (emission) {
        float scale = 1;
        if (auto w = write(files[2], emissive_map(atlas, mesh, *emission, scale)); !w.ok()) return w.error();
        for (MeshSubmesh& sm : mesh.submeshes) {
            sm.material.emissiveTexture = files[2];
            sm.material.emissive = Color{scale, scale, scale, 1};
        }
    }
    return out;
}

}  // namespace fa::model_paint_detail
