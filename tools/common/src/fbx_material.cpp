// Materials and textures (fbx_scene.h).
//
// FBX has Lambert and Phong materials, and the tools that have a PBR material add their own properties to them
// ("Maya|...", "3dsMax|..."). Both become glTF's metallic-roughness: a PBR property wins over the classic one; a texture
// that loads replaces the color or number it is connected to (a color factor still multiplies). A texture that does not
// load changes nothing: the material keeps the values the file has.
//
// A picture is taken, in this order, from the file itself (embedded), from the relative path the file records, and from
// its file name next to the FBX (also in "textures" and "<name>.fbm"). Absolute paths are never opened, and a relative
// one goes no higher than the folder around the FBX's own. It is written under a safe name next to the .glb, once for
// each distinct content.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>

#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fbx_scene.h"

namespace fa::fbx {

namespace {

bool is_png(const std::vector<std::uint8_t>& b) {
    return b.size() > 8 && b[0] == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G';
}
bool is_jpeg(const std::vector<std::uint8_t>& b) {
    return b.size() > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF;
}

std::string clean(std::string text) {
    std::replace(text.begin(), text.end(), '\\', '/');
    if (!is_valid_utf8(text))
        for (char& c : text)
            if (static_cast<unsigned char>(c) >= 0x80) c = '_';
    if (text.find('\0') != std::string::npos) text.resize(text.find('\0'));
    return text;
}

// The name alone: a drive goes too ("C:a.png" is relative to that drive's folder and would replace the FBX's).
std::string last_part(const std::string& path) { return path.substr(path.find_last_of("/:") + 1); }

bool is_absolute(const std::string& path) {
    return !path.empty() && (path.front() == '/' || (path.size() > 1 && path[1] == ':'));
}

// True when the relative path, taken from the FBX's folder, stays inside the folder around it ("../textures/a.png"
// does). A name of only dots and spaces is refused too: Windows reads some of them as "..".
bool stays_near(const std::string& path) {
    std::size_t depth = 1;  // folders that can still be left, counting from the parent of the FBX's folder
    for (std::size_t at = 0; at <= path.size();) {
        const std::size_t end = std::min(path.find('/', at), path.size());
        const std::string part = path.substr(at, end - at);
        at = end + 1;
        if (part.empty() || part == ".") continue;
        if (part == "..") {
            if (depth == 0) return false;
            --depth;
        } else if (part.find_first_not_of(". ") == std::string::npos) {
            return false;
        } else {
            ++depth;
        }
    }
    return true;
}

std::string child_text(const Node& node, std::string_view name) {
    const Node* c = node.child(name);
    return c ? clean(c->text()) : std::string();
}

// What a Texture object points at: the names it records and the bytes its Video embeds.
struct Reference {
    std::vector<std::string> relative, named;  // relative paths; every name, to take its last part
    std::vector<std::uint8_t> embedded;
    std::string label;  // for messages
};

Reference read_reference(const Importer& im, const Object& texture) {
    Reference out;
    auto add = [&](const std::string& path, bool relative) {
        if (path.empty()) return;
        if (relative && !is_absolute(path)) out.relative.push_back(path);
        out.named.push_back(path);
    };
    add(child_text(*texture.node, "RelativeFilename"), true);
    for (const Object* video : im.connected(texture.id, "Video")) {
        add(child_text(*video->node, "RelativeFilename"), true);
        if (const Node* content = video->node->child("Content");
            content && !content->values.empty() && out.embedded.empty()) {
            const Value& first = content->values.front();
            if (first.kind == Value::Kind::Raw || im.doc.binary) {
                out.embedded.assign(first.text.begin(), first.text.end());
            } else {
                // Each string is base64 of its own (with its own padding): the bytes are joined, not the text.
                for (const Value& v : content->values) {
                    const std::vector<std::uint8_t> part = base64_decode(v.text);
                    out.embedded.insert(out.embedded.end(), part.begin(), part.end());
                }
            }
        }
        add(child_text(*video->node, "Filename"), false);
    }
    add(child_text(*texture.node, "FileName"), false);
    out.label = out.named.empty() ? texture.name : last_part(out.named.front());
    return out;
}

// The picture of a Texture object; null when it is missing or cannot be read (both are reported once).
const Picture* picture(Importer& im, const Object& texture, std::string& key) {
    key = std::to_string(texture.id);
    if (auto it = im.pictures.find(key); it != im.pictures.end()) return it->second ? &*it->second : nullptr;
    std::optional<Picture>& slot = im.pictures[key];

    const Reference ref = read_reference(im, texture);
    auto missing = [&](const std::string& why) -> const Picture* {
        Json& list = im.out.details["missingTextures"];
        bool listed = false;
        for (const Json& entry : list) listed = listed || entry.get<std::string>() == ref.label;
        if (!listed) list.push_back(ref.label);
        im.warn(std::format("Texture '{}' {}: the material keeps its color only.", ref.label, why));
        return nullptr;
    };

    std::vector<std::uint8_t> bytes = ref.embedded;
    if (bytes.empty() && !im.sourceDir.empty()) {
        std::vector<std::string> candidates;
        for (const std::string& path : ref.relative)
            if (stays_near(path))
                candidates.push_back(path);
            else
                im.warn(std::format("Texture '{}' records the path '{}', which leads far from the FBX: it is not "
                                    "followed, only the file name is looked for next to the FBX.",
                                    ref.label, path));
        std::string stem = last_part(clean(im.file));
        stem = stem.substr(0, stem.find_last_of('.'));
        for (const char* folder : {"", "textures/"})
            for (const std::string& n : ref.named) candidates.push_back(folder + last_part(n));
        for (const std::string& n : ref.named) candidates.push_back(stem + ".fbm/" + last_part(n));
        for (const std::string& candidate : candidates) {
            const std::filesystem::path path = im.sourceDir / fs::path_from_utf8(candidate);
            std::error_code ec;
            if (!std::filesystem::is_regular_file(path, ec)) continue;
            if (auto fits = assets_detail::check_file_size(path, im.limits); !fits.ok())
                return missing("is not read (" + fits.error().message + "). " + fits.error().hint);
            auto read = assets_detail::read_bytes(path);
            if (!read.ok()) continue;
            bytes = std::move(*read);
            break;
        }
    }
    if (bytes.empty())
        return missing("was not found in the file, at its relative path or next to the FBX (embed the textures when "
                       "you export, or copy them next to it)");

    // Each byte is kept once per texture object: the total is bounded like any other decompressed data.
    im.textureBytes += bytes.size();
    if (auto fits = check_import_limit(im.limits, ImportLimit::DecompressedBytes, im.textureBytes, im.file,
                                       "bytes of textures");
        !fits.ok())
        return missing("is not read (" + fits.error().message + "). " + fits.error().hint);
    auto image = decode_image(bytes.data(), bytes.size(), im.limits, ref.label);
    if (!image.ok())
        return missing("cannot be read (" + image.error().message + ")" +
                       (is_import_limit_error(image.error()) ? ". " + image.error().hint : std::string()));
    Picture p;
    std::string name = ref.label;
    name = name.substr(0, name.find_last_of('.'));
    p.stem = assets_detail::safe_file_name(name, "texture");
    p.extension = is_jpeg(bytes) ? ".jpg" : ".png";
    p.bytes = is_png(bytes) || is_jpeg(bytes) ? std::move(bytes) : encode_png(*image);
    slot = std::move(p);
    return &*slot;
}

int add_image(Importer& im, const std::string& key, const std::string& stem, const std::string& extension,
              const std::vector<std::uint8_t>& bytes) {
    if (auto it = im.imageOf.find(key); it != im.imageOf.end()) return it->second;
    const std::size_t hash = std::hash<std::string_view>{}({reinterpret_cast<const char*>(bytes.data()), bytes.size()});
    for (auto [it, end] = im.imageByHash.equal_range(hash); it != end; ++it)
        if (im.out.textures[std::size_t(it->second)].bytes == bytes) return im.imageOf[key] = it->second;
    std::string name = stem + extension;
    int& n = im.nextFileName[to_lower(name)];
    while (!im.fileNames.insert(to_lower(name)).second) {
        n = n < 2 ? 2 : n + 1;
        name = std::format("{}_{}{}", stem, n, extension);
    }
    GltfSceneImage image;
    image.name = stem;
    image.uri = name;
    im.out.textures.push_back({name, bytes});
    const int index = int(im.out.scene.images.size());
    im.out.scene.images.push_back(std::move(image));
    im.imageByHash.emplace(hash, index);
    return im.imageOf[key] = index;
}

int direct_image(Importer& im, const Object* texture) {
    if (!texture) return -1;
    std::string key;
    const Picture* p = picture(im, *texture, key);
    return p ? add_image(im, key, p->stem, p->extension, p->bytes) : -1;
}

struct Pixels {
    Image image;
    std::string key;
    std::string stem;
};

std::optional<Pixels> pixels(Importer& im, const Object* texture) {
    if (!texture) return std::nullopt;
    Pixels out;
    const Picture* p = picture(im, *texture, out.key);
    if (!p) return std::nullopt;
    auto image = decode_image(p->bytes.data(), p->bytes.size(), im.limits, p->stem);
    if (!image.ok()) return std::nullopt;
    out.image = std::move(*image);
    out.stem = p->stem;
    return out;
}

// The pixel of `image` at the place (x, y) has in a picture of `width` x `height` (nearest).
const std::uint8_t* sample(const Image& image, int x, int y, int width, int height) {
    const std::size_t sx = std::size_t(std::int64_t(x) * image.width / width);
    const std::size_t sy = std::size_t(std::int64_t(y) * image.height / height);
    return image.rgba.data() + (sy * std::size_t(image.width) + sx) * 4;
}

std::optional<Image> blank(Importer& im, int width, int height) {
    const std::uint64_t bytes = std::uint64_t(width) * std::uint64_t(height) * 4;
    if (auto fits = check_import_limit(im.limits, ImportLimit::DecompressedBytes, bytes, im.file, "bytes of a texture");
        !fits.ok()) {
        im.warn("Two maps are not packed into one (" + fits.error().message + "). " + fits.error().hint);
        return std::nullopt;
    }
    Image image;
    image.width = width;
    image.height = height;
    image.rgba.assign(std::size_t(bytes), 255);
    return image;
}

// glTF keeps roughness (G) and metalness (B) in one picture.
int packed_image(Importer& im, const Object* roughness, const Object* metalness) {
    const std::optional<Pixels> rough = pixels(im, roughness), metal = pixels(im, metalness);
    if (!rough && !metal) return -1;
    const std::string key = (rough ? rough->key : "") + "+metal" + (metal ? metal->key : "");
    if (auto it = im.imageOf.find(key); it != im.imageOf.end()) return it->second;
    const int width = std::max(rough ? rough->image.width : 0, metal ? metal->image.width : 0);
    const int height = std::max(rough ? rough->image.height : 0, metal ? metal->image.height : 0);
    std::optional<Image> out = blank(im, width, height);
    if (!out) return -1;
    for (int y = 0; y < height; ++y)
        for (int x = 0; x < width; ++x) {
            std::uint8_t* to = out->rgba.data() + (std::size_t(y) * std::size_t(width) + std::size_t(x)) * 4;
            if (rough) to[1] = sample(rough->image, x, y, width, height)[0];
            if (metal) to[2] = sample(metal->image, x, y, width, height)[0];
        }
    return add_image(im, key, (rough ? rough->stem : metal->stem) + "_mr", ".png", encode_png(*out));
}

// The base color picture with the opacity map in its alpha. `inverted`: the map is a transparency map (white = clear).
int cutout_image(Importer& im, const Object* base, const Object* opacity, bool inverted) {
    const std::optional<Pixels> color = pixels(im, base), mask = pixels(im, opacity);
    if (!mask) return direct_image(im, base);
    bool hasAlpha = false;
    for (std::size_t i = 3; i < mask->image.rgba.size(); i += 4) hasAlpha = hasAlpha || mask->image.rgba[i] < 255;
    if (hasAlpha) inverted = false;  // its alpha channel is the opacity
    const std::string key = (color ? color->key : "") + "+alpha" + mask->key + (inverted ? "-" : "");
    if (auto it = im.imageOf.find(key); it != im.imageOf.end()) return it->second;
    const int width = color ? color->image.width : mask->image.width;
    const int height = color ? color->image.height : mask->image.height;
    std::optional<Image> out = blank(im, width, height);
    if (!out) return direct_image(im, base);
    if (color) out->rgba = color->image.rgba;
    for (int y = 0; y < height; ++y)
        for (int x = 0; x < width; ++x) {
            std::uint8_t* to = out->rgba.data() + (std::size_t(y) * std::size_t(width) + std::size_t(x)) * 4;
            const std::uint8_t* from = sample(mask->image, x, y, width, height);
            const int alpha = hasAlpha ? from[3] : inverted ? 255 - from[0] : from[0];
            to[3] = std::uint8_t((to[3] * alpha + 127) / 255);
        }
    if (inverted)
        im.warn(std::format("The transparency map '{}' is read as white = transparent: if the model looks inside out, "
                            "invert the picture.",
                            mask->stem));
    return add_image(im, key, (color ? color->stem : mask->stem) + "_alpha", ".png", encode_png(*out));
}

struct Maps {
    const Object* base = nullptr;
    const Object* normal = nullptr;
    const Object* emissive = nullptr;
    const Object* metalness = nullptr;
    const Object* roughness = nullptr;
    const Object* occlusion = nullptr;
    const Object* opacity = nullptr;
    const Object* specular = nullptr;
    bool transparency = false;  // `opacity` came from a transparency property
};

Maps read_maps(Importer& im, const Object& material) {
    Maps out;
    const auto links = im.sources.find(material.id);
    if (links == im.sources.end()) return out;
    auto use = [](const Object*& slot, const Object* texture) {
        if (!slot) slot = texture;
    };
    // A material that has a switch for its maps ("use_color_map" and the like) says 0 for one it does not use.
    auto off = [&](const char* name) { return im.number(material, name, 1) == 0; };
    const Object* emissionWeight = nullptr;
    for (const Link& link : links->second) {
        const Object* texture = im.find(link.other);
        if (!texture || link.property.empty()) continue;
        if (texture->kind == "LayeredTexture") {
            const auto layers = im.connected(texture->id, "Texture");
            if (layers.empty()) continue;
            if (layers.size() > 1)
                im.warn(std::format("Material '{}' uses a layered texture: only its first layer is imported.",
                                    material.name));
            texture = layers.front();
        }
        if (texture->kind != "Texture") continue;
        const std::string slot = to_lower(link.property.substr(link.property.find_last_of('|') + 1));
        auto is = [&](std::initializer_list<const char*> names) {
            return std::any_of(names.begin(), names.end(), [&](const char* n) { return slot == n; });
        };
        if (is({"diffusecolor", "diffuse", "basecolor", "base_color", "base_color_map", "basecolormap",
                "tex_color_map"})) {
            if (!off("Maya|use_color_map")) use(out.base, texture);
        } else if (is({"normalmap", "normal_map", "norm_map", "norm", "normal", "normalcamera", "tex_normal_map"})) {
            if (!off("Maya|use_normal_map")) use(out.normal, texture);
        } else if (is({"bump", "bumpfactor", "bump_map"})) {
            // A "bump" connection holds a height map or, in many exports, a normal map.
            const Reference ref = read_reference(im, *texture);
            const std::string name = to_lower(ref.label);
            if (name.find("normal") != std::string::npos || name.find("_n.") != std::string::npos ||
                name.find("nrm") != std::string::npos)
                use(out.normal, texture);
            else
                im.warn(std::format("Material '{}' has a bump (height) map ('{}'): only normal maps are imported; "
                                    "bake it to a normal map.",
                                    material.name, ref.label));
        } else if (is({"emissivecolor", "emissive", "emissioncolor", "emission_color", "emission_color_map",
                       "emit_color", "emit_color_map", "emissive_map", "tex_emissive_map"})) {
            if (!off("Maya|use_emissive_map")) use(out.emissive, texture);
        } else if (is({"emission", "emission_map"})) {
            use(emissionWeight, texture);  // a weight; it stands for the color map when there is none
        } else if (is({"metalness", "metalness_map", "tex_metallic_map"})) {
            if (!off("Maya|use_metallic_map")) use(out.metalness, texture);
        } else if (is({"specularroughness", "roughness", "roughness_map", "tex_roughness_map"})) {
            if (!off("Maya|use_roughness_map")) use(out.roughness, texture);
        } else if (is({"tex_ao_map", "ao_map", "ao", "ambientocclusion"})) {
            if (!off("Maya|use_ao_map")) use(out.occlusion, texture);
        } else if (is({"opacity", "opacity_map", "cutout", "cutout_map", "alpha"})) {
            use(out.opacity, texture);
        } else if (is({"transparentcolor", "transparencyfactor"})) {
            if (!out.opacity) out.transparency = true;
            use(out.opacity, texture);
        } else if (is({"specularcolor"})) {
            use(out.specular, texture);
        } else {
            im.warn(std::format("Material '{}': the map connected to '{}' has no place in a glTF material and is not "
                                "imported.",
                                material.name, link.property));
        }
        const D3 scale = im.vector(*texture, "Scaling", {1, 1, 1}), move = im.vector(*texture, "Translation", {});
        if (scale.x != 1 || scale.y != 1 || move.x != 0 || move.y != 0)
            im.warn(std::format("Texture '{}' is tiled or moved in the file: that is not imported (bake it into the "
                                "uvs).",
                                texture->name));
    }
    if (!out.emissive) out.emissive = emissionWeight;
    return out;
}

float unit(double v) { return float(std::clamp(v, 0.0, 1.0)); }

}  // namespace

int Importer::material(const Object& object) {
    if (auto it = materialOf.find(object.id); it != materialOf.end()) return it->second;
    GltfSceneMaterial m;
    m.name = object.name;
    const Maps maps = read_maps(*this, object);

    // The first of these properties the object has.
    auto first = [&](std::initializer_list<const char*> names) -> std::string_view {
        for (const char* n : names)
            if (property(object, n)) return n;
        return {};
    };
    // A property record with three numbers, not one.
    auto is_color = [&](std::string_view name) {
        const Node* p = name.empty() ? nullptr : property(object, name);
        return p && p->values.size() >= 7;
    };
    const Node* shading = object.node->child("ShadingModel");
    const bool lambert = shading && to_lower(shading->text()) == "lambert";

    // Maps first: only one that loads changes the values. When the color picture is also the opacity map, its own alpha
    // channel is the opacity.
    std::string key;
    const bool colorLoaded = maps.base && picture(*this, *maps.base, key);
    const bool sameFile = maps.base && maps.opacity &&
                          read_reference(*this, *maps.base).label == read_reference(*this, *maps.opacity).label;
    const bool opacityLoaded = maps.opacity && (sameFile ? colorLoaded : picture(*this, *maps.opacity, key) != nullptr);
    m.baseColorTexture.image = maps.opacity && !sameFile
                                   ? cutout_image(*this, maps.base, maps.opacity, maps.transparency)
                                   : direct_image(*this, maps.base);
    m.normalTexture.image = direct_image(*this, maps.normal);
    m.emissiveTexture.image = direct_image(*this, maps.emissive);
    if (maps.roughness || maps.metalness)
        m.metallicRoughnessTexture.image = packed_image(*this, maps.roughness, maps.metalness);
    const bool packed = m.metallicRoughnessTexture.image >= 0;
    const bool roughnessLoaded = packed && maps.roughness && picture(*this, *maps.roughness, key);
    const bool metalnessLoaded = packed && maps.metalness && picture(*this, *maps.metalness, key);
    m.occlusionTexture.image = direct_image(*this, maps.occlusion);
    m.specularColorTexture.image = direct_image(*this, maps.specular);

    // Base color.
    D3 base{0.8, 0.8, 0.8};
    double factor = 1.0;
    const std::string_view color = first({"Maya|base_color", "Maya|baseColor", "3dsMax|Parameters|base_color",
                                          "3dsMax|main|base_color", "3dsMax|main|baseColor"});
    if (!color.empty()) {
        base = vector(object, color, base);
        if (color == "Maya|baseColor") factor = number(object, "Maya|base", 1.0);
        if (color == "3dsMax|Parameters|base_color") factor = number(object, "3dsMax|Parameters|base_weight", 1.0);
    } else {
        base = vector(object, "DiffuseColor", vector(object, "Diffuse", base));
        factor = number(object, "DiffuseFactor", 1.0);
    }
    if (colorLoaded) base = {1, 1, 1};
    base = base * factor;

    // Opacity.
    double alpha = 1.0;
    const std::string_view opacity =
        first({"Maya|opacity", "3dsMax|main|opacity", "3dsMax|Parameters|cutout", "3dsMax|main|Alpha"});
    if (!opacity.empty()) {
        const D3 c = is_color(opacity) ? vector(object, opacity, {1, 1, 1}) : D3{};
        alpha = is_color(opacity) ? (c.x + c.y + c.z) / 3.0 : number(object, opacity, 1.0);
    } else if (property(object, "Opacity")) {
        alpha = number(object, "Opacity", 1.0);
    } else if (property(object, "TransparentColor")) {
        const D3 t = vector(object, "TransparentColor", {});
        alpha = 1.0 - (t.x + t.y + t.z) / 3.0 * number(object, "TransparencyFactor", 1.0);
    }
    if (opacityLoaded) alpha = 1.0;  // the map says it
    if (alpha <= 0.001) {
        warn(std::format("Material '{}' is fully transparent in the file: it is imported opaque.", object.name));
        alpha = 1.0;
    }
    m.baseColor = {unit(base.x), unit(base.y), unit(base.z), unit(alpha)};
    if (alpha < 0.999 || opacityLoaded) m.alphaMode = GltfAlphaMode::Blend;

    // Roughness and metalness. A picture that holds only one of them is white in the other channel: the number stays.
    double roughness = 1.0, metallic = 0.0;
    const std::string_view rough =
        first({"Maya|roughness", "Maya|specularRoughness", "3dsMax|Parameters|roughness", "3dsMax|main|roughness"});
    if (!rough.empty()) {
        roughness = number(object, rough, 1.0);
    } else if (!lambert) {
        if (const std::string_view shine = first({"Shininess", "ShininessExponent"}); !shine.empty())
            roughness = std::sqrt(2.0 / (std::max(0.0, number(object, shine, 20.0)) + 2.0));
    }
    const std::string_view metal =
        first({"Maya|metallic", "Maya|metalness", "3dsMax|Parameters|metalness", "3dsMax|main|metalness"});
    if (!metal.empty()) metallic = number(object, metal, 0.0);
    m.roughness = roughnessLoaded ? 1.0f : float(std::clamp(roughness, 0.05, 1.0));
    m.metallic = metalnessLoaded ? 1.0f : unit(metallic);

    // Emission.
    D3 emissive = vector(object, "EmissiveColor", vector(object, "Emissive", {}));
    double strength = number(object, "EmissiveFactor", 1.0);
    const std::string_view main = first({"3dsMax|main|emit_color", "3dsMax|main|emissionColor"});
    const std::string_view emit = first({"Maya|emissive", "Maya|emissionColor", "3dsMax|Parameters|emit_color"});
    if (!emit.empty()) {
        emissive = vector(object, emit, {});
        strength = number(object,
                          emit == "Maya|emissive"        ? "Maya|emissive_intensity"
                          : emit == "Maya|emissionColor" ? "Maya|emission"
                                                         : "3dsMax|Parameters|emission",
                          1.0);
    } else if (!main.empty()) {
        emissive = vector(object, main, {});
        strength = is_color("3dsMax|main|emission") ? 1.0 : number(object, "3dsMax|main|emission", 1.0);
    } else if (is_color("3dsMax|main|emission")) {
        emissive = vector(object, "3dsMax|main|emission", {});
        strength = 1.0;
    }
    if (m.emissiveTexture.image >= 0) emissive = {1, 1, 1};
    emissive = emissive * std::clamp(strength, 0.0, 1000.0);
    auto light = [](double v) { return float(std::clamp(v, 0.0, 1000.0)); };
    m.emissive = {light(emissive.x), light(emissive.y), light(emissive.z), 1.0f};

    const int index = int(out.scene.materials.size());
    out.scene.materials.push_back(std::move(m));
    materialOf[object.id] = index;
    return index;
}

}  // namespace fa::fbx
