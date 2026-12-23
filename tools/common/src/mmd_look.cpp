// A MikuMikuDance model's materials as toon materials, and its pictures (mmd_import.h). Textures are read from the
// model's folder only, their names matched without case and with either slash; BMP and TGA become PNG.
#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <optional>

#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "mmd_import.h"
#include "toon_material.h"
#include "vrm_import.h"  // rounded, unique_name

namespace fa::mmd {

namespace {

namespace stdfs = assets_detail::stdfs;
using vrm_detail::rounded;
using vrm_detail::unique_name;

constexpr std::size_t kMaxFolderEntries = 20000;
constexpr std::size_t kMaxListed = 50;  // textures named in the report
// The program's light leaves a lit colour near ambient + 0.6 x diffuse.
constexpr float kDiffuseShare = 0.6f;
// The shade of one of the program's ten shared ramps, as our own single ramp.
constexpr float kRampShade[3] = {0.8f, 0.76f, 0.78f};
// The outline width, as a share of the screen's height, of an edge of size 1.
constexpr float kEdgeWidth = 0.0015f;

struct Picture {
    int image = -1;  // in Look::images, -1 = not usable
    std::string path;
    float cut = 0.0f;          // the share of pixels under half alpha
    float soft = 0.0f;         // the share of pixels neither opaque nor gone
    Color bottom{1, 1, 1, 1};  // the middle of the last row: the shade of a toon ramp
};

struct Builder {
    const Model& model;
    stdfs::path folder;
    const std::string& dir;
    const std::string& stem;
    const std::string& file;
    const ImportLimits& limits;
    Look out;
    std::map<std::string, Picture> read;    // by the name the model gives, lower case with '/'
    std::map<std::string, Picture> byFile;  // by the file found
    std::uint64_t bytes = 0;
    Error failed{};

    void missing(const std::string& name, const char* why) {
        if (out.missing.size() < kMaxListed) out.missing.push_back(name);
        if (out.warnings.size() < kMaxListed) out.warnings.push_back(std::format("Texture '{}' {}.", name, why));
    }

    // The file the model's `name` means, inside the folder; nothing when there is none.
    std::optional<stdfs::path> find(const std::string& name) {
        std::vector<std::string> parts;
        std::size_t start = 0;
        while (start <= name.size()) {
            const std::size_t end = std::min(name.find('/', start), name.size());
            const std::string part = name.substr(start, end - start);
            start = end + 1;
            if (part.empty() || part == ".") continue;
            if (part == ".." || part.find(':') != std::string::npos || part.find('\0') != std::string::npos)
                return std::nullopt;
            parts.push_back(part);
        }
        if (parts.empty() || parts.size() > 16 || name.starts_with('/')) return std::nullopt;
        stdfs::path at = folder;
        std::error_code ec;
        for (const std::string& part : parts) {
            // The name as written first: a volume that ignores how accents are composed (macOS) finds it where a
            // comparison of the listed bytes does not.
            if (const stdfs::path exact = at / fs::path_from_utf8(part); stdfs::exists(exact, ec)) {
                at = exact;
                continue;
            }
            const std::string low = to_lower(part);
            std::string best;
            std::size_t entries = 0;
            for (stdfs::directory_iterator it(at, ec), end; !ec && it != end && entries < kMaxFolderEntries;
                 it.increment(ec), ++entries) {
                const std::string entry = fs::path_to_utf8(it->path().filename());
                if (entry == part) {
                    best = entry;
                    break;
                }
                // Several that differ only by case: always the same one.
                if (to_lower(entry) == low && (best.empty() || entry < best)) best = entry;
            }
            if (best.empty()) return std::nullopt;
            at /= fs::path_from_utf8(best);
        }
        if (!stdfs::is_regular_file(at, ec)) return std::nullopt;
        // A link may lead anywhere.
        const std::string real = fs::path_to_utf8(stdfs::weakly_canonical(at, ec));
        const std::string root = fs::path_to_utf8(stdfs::weakly_canonical(folder, ec));
        // The folder's path ends in a separator, so that "model-other" is not inside "model".
        std::string inside = root;
        if (!inside.empty() && inside.back() != '/' && inside.back() != '\\')
            inside += static_cast<char>(stdfs::path::preferred_separator);
        if (ec || !real.starts_with(inside)) return std::nullopt;
        return at;
    }

    Picture picture(std::string name) {
        std::replace(name.begin(), name.end(), '\\', '/');
        if (name.empty()) return {};
        const std::string key = to_lower(name);
        if (const auto it = read.find(key); it != read.end()) return it->second;
        Picture& p = read[key];
        if (folder.empty()) return p;
        const std::optional<stdfs::path> found = find(name);
        if (!found) {
            missing(name, "is not in the model's folder");
            return p;
        }
        const std::string real = fs::path_to_utf8(*found);
        if (const auto it = byFile.find(real); it != byFile.end()) return p = it->second;
        if (auto fit = assets_detail::check_file_size(*found, limits); !fit.ok()) {
            failed = fit.error();
            return p;
        }
        auto raw = assets_detail::read_bytes(*found);
        if (!raw.ok()) {
            missing(name, "cannot be read");
            return p;
        }
        auto image = decode_image(raw->data(), raw->size(), limits, name);
        if (!image.ok()) {
            if (is_import_limit_error(image.error()))
                failed = image.error();
            else
                missing(name, "is not a PNG, JPEG, BMP or TGA picture (DDS and others are not read)");
            return p;
        }
        std::size_t cut = 0, soft = 0;
        for (std::size_t i = 3; i < image->rgba.size(); i += 4) {
            const std::uint8_t a = image->rgba[i];
            cut += a < 128 ? 1u : 0u;
            soft += a > 8 && a < 248 ? 1u : 0u;
        }
        const double pixels = double(std::max(image->width, 1)) * double(std::max(image->height, 1));
        p.cut = float(double(cut) / pixels);
        p.soft = float(double(soft) / pixels);
        p.bottom = image->pixel(image->width / 2, image->height - 1);
        constexpr std::uint8_t kPng[] = {0x89, 'P', 'N', 'G'};
        const bool png = raw->size() > 8 && std::memcmp(raw->data(), kPng, 4) == 0;
        const bool jpeg = raw->size() > 4 && (*raw)[0] == 0xff && (*raw)[1] == 0xd8 && (*raw)[2] == 0xff;
        std::vector<std::uint8_t> kept = png || jpeg ? std::move(*raw) : encode_png(*image);
        bytes += kept.size();
        if (auto fit = check_import_limit(limits, ImportLimit::DecompressedBytes, bytes, file, "the pictures together");
            !fit.ok()) {
            failed = fit.error();
            return p;
        }
        const std::string short_name = std::format("{}_{}{}", stem, out.images.size(), jpeg ? ".jpg" : ".png");
        p.path = dir + short_name;
        p.image = int(out.images.size());
        // The name as the model writes it: the disk's spelling depends on the system.
        const std::string written = name.substr(name.rfind('/') + 1);
        out.images.push_back({clean_name(fs::path_to_utf8(fs::path_from_utf8(written).stem())), {}, short_name});
        out.files.push_back({p.path, std::move(kept)});
        byFile[real] = p;
        return p;
    }
};

float linear(float encoded) {
    const float x = std::clamp(encoded, 0.0f, 1.0f);
    const float v = x <= 0.04045f ? x / 12.92f : std::pow((x + 0.055f) / 1.055f, 2.4f);
    return float(rounded(v, 5));
}

Json colour_array(float r, float g, float b) {
    auto part = [](float v) { return rounded(std::clamp(v, 0.0f, 1.0f), 4); };
    return Json::array({part(r), part(g), part(b), 1.0});
}

}  // namespace

Result<Look> read_look(const Model& model, const stdfs::path& folder, const std::string& dir, const std::string& stem,
                       const std::string& file, const ImportLimits& limits) {
    Builder b{model, folder, dir, stem, file, limits, {}, {}, {}};
    std::map<std::string, int> names, files;
    std::size_t multiply = 0, second = 0;
    for (std::size_t i = 0; i < model.materials.size(); ++i) {
        const Material& m = model.materials[i];
        const std::string own = !m.name.empty()          ? m.name
                                : !m.nameEnglish.empty() ? m.nameEnglish
                                                         : std::format("material_{}", i);
        GltfSceneMaterial g;
        g.name = unique_name(cut_text(own, 80), names);
        auto lit = [&](int k) {
            const float ambient = k == 0 ? m.ambient.x : k == 1 ? m.ambient.y : m.ambient.z;
            return std::clamp(ambient + m.diffuse[std::size_t(k)] * kDiffuseShare, 0.0f, 1.0f);
        };
        const float alpha = std::clamp(m.diffuse[3], 0.0f, 1.0f);
        g.baseColor = Color{linear(lit(0)), linear(lit(1)), linear(lit(2)), float(rounded(alpha, 4))};
        g.doubleSided = m.doubleSided;
        const Picture base = b.picture(m.texture);
        if (base.image >= 0) g.baseColorTexture.image = base.image;

        assets_detail::ToonSpec spec;
        spec.doubleSided = m.doubleSided;
        if (alpha < 0.999f || base.soft > 0.05f)
            g.alphaMode = GltfAlphaMode::Blend;
        else if (base.cut > 0.0f)
            g.alphaMode = GltfAlphaMode::Mask;
        spec.alphaMode = g.alphaMode == GltfAlphaMode::Blend  ? "blend"
                         : g.alphaMode == GltfAlphaMode::Mask ? "clip"
                                                              : "opaque";
        if (g.alphaMode == GltfAlphaMode::Mask) spec.params["alphaCutoff"] = 0.5;

        // The shade: the bottom of the model's own ramp, our ramp for a shared one, none without a ramp.
        const Picture ramp = m.sharedToon < 0 ? b.picture(m.toon) : Picture{};
        if (ramp.image >= 0)
            spec.params["shadeColor"] = colour_array(ramp.bottom.r, ramp.bottom.g, ramp.bottom.b);
        else if (m.sharedToon >= 0 || !m.toon.empty())
            spec.params["shadeColor"] = colour_array(kRampShade[0], kRampShade[1], kRampShade[2]);
        else
            spec.params["shadeColor"] = colour_array(1.0f, 1.0f, 1.0f);
        spec.params["shadeFromBase"] = 1.0;
        spec.params["shadingToony"] = 0.9;

        if (m.sphereMode == 2 && !m.sphere.empty()) {
            const Picture sphere = b.picture(m.sphere);
            if (sphere.image >= 0) {
                spec.textures["matcapTex"] = sphere.path;
                spec.params["matcapColor"] = colour_array(1.0f, 1.0f, 1.0f);
            }
        } else if (!m.sphere.empty()) {
            multiply += m.sphereMode == 1 ? 1 : 0;
            second += m.sphereMode == 3 ? 1 : 0;
        }
        if (m.edge && m.edgeSize > 0.0f && m.edgeColor[3] > 0.0f) {
            spec.outline = "screen";
            spec.params["outlineWidth"] = rounded(std::min(m.edgeSize * kEdgeWidth, 0.05f), 5);
            spec.params["outlineColor"] = colour_array(m.edgeColor[0], m.edgeColor[1], m.edgeColor[2]);
        }
        if (!b.failed.message.empty()) return b.failed;

        spec.doc = "Toon material of '" + g.name + "', from " + file + ".";
        auto document = assets_detail::toon_material_document(spec);
        if (!document.ok()) return document.error();
        std::string safe = assets_detail::safe_file_name(m.nameEnglish, "");
        if (safe.find_first_not_of('_') == std::string::npos) safe = std::format("material{}", i);
        const std::string path = dir + stem + "." + unique_name(safe.substr(0, 60), files) + ".material.json";
        const std::string text = document->dump(2) + "\n";
        b.out.files.push_back({path, std::vector<std::uint8_t>(text.begin(), text.end())});
        b.out.assignment[g.name] = path;
        b.out.materials.push_back(std::move(g));
    }
    if (!model.materials.empty()) {
        auto source = assets_detail::toon_shader_source();
        if (!source.ok()) return source.error();
        assets_detail::OutFile shader{assets_detail::kToonShaderPath,
                                      std::vector<std::uint8_t>(source->begin(), source->end())};
        shader.shared = true;
        b.out.files.push_back(std::move(shader));
    }
    if (multiply)
        b.out.warnings.push_back(std::format("{} materials multiply a sphere map (.sph): the toon material only adds "
                                             "one, so it was left out.",
                                             multiply));
    if (second) b.out.warnings.push_back(std::format("{} materials use a second texture: it was left out.", second));
    return std::move(b.out);
}

}  // namespace fa::mmd
