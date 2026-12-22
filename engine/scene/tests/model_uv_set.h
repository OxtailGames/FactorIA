// The fixed set of our own models the uv methods are compared on, and the helper that measures one method on one of them:
// seam in sight, stretch and how full the texture is. To compare a new method, add it to `methods()`.
#pragma once

#include <doctest.h>

#include <format>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_uv.h"
#include "fa_test_paths.h"

namespace uv_set {

// Model documents of the repository, of different kinds: a lathed gem, a figure of rounded boxes and capsules, a noisy rock, a
// tree of noisy cones, a radial array, logs (cylinders), two animals (capsules, spheres, cones) and a figure of many parts.
inline const std::vector<std::string>& models() {
    static const std::vector<std::string> list = {
        "examples/gem-roller/assets/models/gem.model.json",
        "examples/gem-roller/assets/models/scout.model.json",
        "examples/kindlewatch/assets/models/alpha_wolf.model.json",
        "examples/kindlewatch/assets/models/campfire.model.json",
        "examples/kindlewatch/assets/models/fuel_log.model.json",
        "examples/kindlewatch/assets/models/log_pile.model.json",
        "examples/kindlewatch/assets/models/pine.model.json",
        "examples/kindlewatch/assets/models/rock.model.json",
        "examples/kindlewatch/assets/models/warden.model.json",
        "examples/kindlewatch/assets/models/wolf.model.json",
    };
    return list;
}

inline const std::vector<fa::ModelUvMethod>& methods() {
    static const std::vector<fa::ModelUvMethod> list = {fa::ModelUvMethod::Unwrap,   fa::ModelUvMethod::Box,
                                                        fa::ModelUvMethod::Cylinder, fa::ModelUvMethod::Sphere,
                                                        fa::ModelUvMethod::Planar,   fa::ModelUvMethod::Hidden};
    return list;
}

// One model of the set as the uv maker takes it.
struct Source {
    fa::ModelMesh mesh;
    std::vector<std::string> parts;
};

inline Source load(const std::string& path) {
    const auto old = fa::fs::project_root();
    fa::fs::set_project_root(FA_REPO_ROOT);
    const auto text = fa::fs::read_text(path);
    fa::fs::set_project_root(old);
    REQUIRE_MESSAGE(text.ok(), path);
    auto json = fa::parse_json(*text, path);
    REQUIRE(json.ok());
    auto doc = fa::parse_model_doc(*json, path);
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    auto built = fa::evaluate_model(*doc);
    REQUIRE_MESSAGE(built.ok(), (built.ok() ? std::string() : built.error().to_string()));

    Source out;
    const fa::MeshData& d = built->data;
    for (std::size_t i = 0; i + 2 < d.positions.size(); i += 3)
        out.mesh.positions.push_back({d.positions[i], d.positions[i + 1], d.positions[i + 2]});
    for (std::size_t i = 0; i + 2 < d.normals.size(); i += 3)
        out.mesh.normals.push_back({d.normals[i], d.normals[i + 1], d.normals[i + 2]});
    out.mesh.uvs.assign(out.mesh.positions.size(), fa::Vec2{});
    out.mesh.indices = d.indices;
    out.mesh.triParts.assign(d.triangle_count(), 0);
    for (std::size_t s = 0; s < d.submeshes.size(); ++s) {
        out.parts.push_back(d.submeshes[s].part);
        const std::size_t end = std::size_t(d.submeshes[s].start) + d.submeshes[s].count;
        for (std::size_t k = d.submeshes[s].start; k < end && k / 3 < out.mesh.triParts.size(); k += 3)
            out.mesh.triParts[k / 3] = std::uint32_t(s);
    }
    return out;
}

// The uvs of `method` on every part of the model, with the default settings, and their measurements.
inline fa::Result<fa::ModelUvResult> run(const Source& source, fa::ModelUvMethod method) {
    fa::ModelUvSettings settings;
    settings.method = method;
    return fa::model_uv_apply(source.mesh, source.parts, settings);
}

// One line of the comparison table.
inline std::string row(const std::string& model, fa::ModelUvMethod method, const fa::ModelUvReport& r) {
    const std::string name = model.substr(model.rfind('/') + 1);
    return std::format("{:<24} {:<8} tris {:>5} seams {:>8.3f} m, in sight {:>8.3f} m ({:.3f}) | stretch {:.3f} (worst "
                       "{:.2f}) | used {:.3f} overlap {:.3f}",
                       name.substr(0, name.find('.')), fa::model_uv_method_name(method), r.triangles, r.seamLength,
                       r.seamInSight ? r.seamInSight->length : -1.0, r.seamInSight ? r.seamInSight->share : -1.0,
                       r.stretchMean, r.stretchMax, r.utilization, r.overlap);
}

}  // namespace uv_set
