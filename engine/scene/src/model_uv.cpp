// The UV maker's front door: the settings, and model_uv_apply, which projects or unwraps each part, packs or tiles the charts and measures
// what came out. The pieces are model_uv_project.cpp (projections), model_uv_pack.cpp (xatlas), model_uv_hidden.cpp (the `hidden`
// method) and model_uv_measure.cpp.
#include "fa/scene/model_uv.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>

#include "fa/scene/model_select.h"
#include "model_uv_internal.h"

namespace fa {

namespace {

// The edges each query of `cuts` or `keep` (`field`) chooses on the mesh, as welded ids; a query that chooses none is a warning.
Result<std::vector<std::vector<uv::EdgeKey>>> query_edges(const ModelMesh& mesh, const std::vector<Json>& queries,
                                                          const char* field, const ModelEditContext& context,
                                                          std::vector<std::string>& warnings) {
    if (queries.size() > std::size_t(kModelUvMaxEdgeQueries))
        return make_error(
            std::format("/uv/{}: {} edge queries, at most {} are taken", field, queries.size(), kModelUvMaxEdgeQueries),
            "Join them in fewer: {\"by\": \"or\", \"of\": [...]}.");
    std::vector<std::vector<uv::EdgeKey>> out;
    for (std::size_t i = 0; i < queries.size(); ++i) {
        const std::string pointer = std::format("/uv/{}/{}", field, i);
        std::vector<ModelIssue> issues;
        check_model_selection(queries[i], ModelSelectKind::Edges, pointer, issues);
        if (!issues.empty())
            return make_error(issues.front().pointer + ": " + issues.front().message, issues.front().hint);
        std::vector<uv::EdgeKey> edges = model_select_edges(mesh, queries[i], context).edges;
        if (edges.empty())
            for (const std::string& warning :
                 model_select_report(mesh, queries[i], ModelSelectKind::Edges, context).warnings)
                warnings.push_back(pointer + ": " + warning);
        out.push_back(std::move(edges));
    }
    return out;
}

std::vector<uv::EdgeKey> all_of(const std::vector<std::vector<uv::EdgeKey>>& lists) {
    std::vector<uv::EdgeKey> out;
    for (const std::vector<uv::EdgeKey>& list : lists) out.insert(out.end(), list.begin(), list.end());
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
    return out;
}

// Per part, the length in metres a flat piece of the `hidden` method should not pass: the side of the texture the atlas
// is expected to take (the asked one, else the first power of two that holds the whole surface at 60% use).
std::vector<double> longest_pieces(const uv::Work& w, const std::vector<float>& density,
                                   const ModelUvSettings& settings) {
    double texels = 0;
    for (std::size_t t = 0; t < w.triangle_count(); ++t)
        texels += double(w.area(t)) * double(density[w.part[t]]) * double(density[w.part[t]]);
    int side = settings.textureSize > 0 ? settings.textureSize : kModelUvMinTextureSize;
    while (settings.textureSize == 0 && side < kModelUvMaxTextureSize && double(side) * side * 0.6 < texels) side *= 2;
    double room = std::max(1, side - 2 * settings.padding - 2);
    // a texture too small for the surface at this density: the packer lowers the density, so longer pieces fit in it
    if (const double fits = 0.6 * double(side) * side; texels > fits) room *= std::sqrt(texels / fits);
    std::vector<double> longest;
    longest.reserve(density.size());
    for (float d : density) longest.push_back(room / double(d));
    return longest;
}

}  // namespace

const std::vector<std::string>& model_uv_method_names() {
    static const std::vector<std::string> names = {"unwrap", "hidden", "box", "cylinder", "sphere", "planar"};
    return names;
}

const char* model_uv_method_name(ModelUvMethod method) {
    switch (method) {
        case ModelUvMethod::Unwrap: return "unwrap";
        case ModelUvMethod::Box: return "box";
        case ModelUvMethod::Cylinder: return "cylinder";
        case ModelUvMethod::Sphere: return "sphere";
        case ModelUvMethod::Planar: return "planar";
        case ModelUvMethod::Hidden: return "hidden";
    }
    return "unwrap";
}

const ModelUvPartSettings* ModelUvSettings::part_settings(const std::string& part) const {
    for (const auto& [name, s] : parts)
        if (name == part) return &s;
    return nullptr;
}

ModelUvMethod ModelUvSettings::method_of(const std::string& part) const {
    if (const ModelUvPartSettings* p = part_settings(part); p && p->method) return *p->method;
    if (method) return *method;
    return layout == "tile" ? ModelUvMethod::Box : ModelUvMethod::Unwrap;
}

char ModelUvSettings::axis_of(const std::string& part) const {
    if (const ModelUvPartSettings* p = part_settings(part); p && p->axis) return *p->axis;
    return axis;
}

Json model_uv_settings_json(const ModelUvSettings& s) {
    Json j = Json::object();
    j["layout"] = s.layout;
    if (s.method) j["method"] = model_uv_method_name(*s.method);
    j["axis"] = std::string(1, s.axis);
    if (s.texelsPerUnit) j["texelsPerUnit"] = *s.texelsPerUnit;
    if (s.textureSize > 0) j["textureSize"] = s.textureSize;
    j["padding"] = s.padding;
    j["seams"] = s.seams;
    if (s.rotate) j["rotate"] = *s.rotate;
    if (!s.cuts.empty()) j["cuts"] = s.cuts;
    if (!s.keep.empty()) j["keep"] = s.keep;
    if (!s.parts.empty()) {
        Json parts = Json::object();
        for (const auto& [name, p] : s.parts) {
            Json o = Json::object();
            if (p.method) o["method"] = model_uv_method_name(*p.method);
            if (p.axis) o["axis"] = std::string(1, *p.axis);
            if (p.texelsPerUnit) o["texelsPerUnit"] = *p.texelsPerUnit;
            parts[name] = o;
        }
        j["parts"] = parts;
    }
    return j;
}

Result<ModelUvResult> model_uv_apply(const ModelMesh& mesh, const std::vector<std::string>& partNames,
                                     const ModelUvSettings& settings, const ModelUvOptions& options) {
    using namespace uv;
    if (mesh.empty())
        return make_error("the mesh has no triangles to give uvs", "Evaluate a model that makes geometry first.");
    if (mesh.triParts.size() != mesh.triangle_count() && !mesh.triParts.empty())
        return make_error("the mesh's triParts does not have one entry per triangle",
                          "This is a bug in the caller of model_uv_apply.");
    const bool tile = settings.layout == "tile";
    if (!tile && settings.layout != "atlas")
        return make_error("layout must be \"atlas\" or \"tile\", got \"" + settings.layout + "\"",
                          "Use \"atlas\" for a texture painted for this model, \"tile\" for a seamless repeating one.");
    if (settings.textureSize != 0 &&
        (settings.textureSize < kModelUvMinTextureSize || settings.textureSize > kModelUvMaxTextureSize))
        return make_error(std::format("textureSize {} is outside {} to {}", settings.textureSize,
                                      kModelUvMinTextureSize, kModelUvMaxTextureSize),
                          "Use a power of two such as 512, 1024 or 2048, or 0 to let it be chosen.");
    if (settings.padding < 0 || settings.padding > kModelUvMaxPadding)
        return make_error(std::format("padding {} is outside 0 to {}", settings.padding, kModelUvMaxPadding),
                          "2 to 4 texels is usual.");
    ModelMesh source = mesh;
    if (source.triParts.empty()) source.triParts.assign(source.triangle_count(), 0);
    Work w = make_work(source, partNames);
    const float baseDensity = settings.texelsPerUnit              ? *settings.texelsPerUnit
                              : options.defaultTexelsPerMeter > 0 ? std::max(1.0f, options.defaultTexelsPerMeter)
                                                                  : kModelUvDefaultTexelsPerMeter;
    if (!(baseDensity > 0))
        return make_error("texelsPerUnit must be above 0", "Pixels of texture per metre of surface, e.g. 128.");

    const std::size_t partCount = w.names.size();
    std::vector<std::vector<std::uint32_t>> tris(partCount);
    for (std::size_t t = 0; t < w.triangle_count(); ++t) tris[w.part[t]].push_back(std::uint32_t(t));
    std::vector<ModelUvMethod> methods(partCount);
    std::vector<float> density(partCount);
    bool anyProjection = false, anyHidden = false;
    std::vector<std::vector<std::uint32_t>> unwrapTris(partCount);
    HiddenRequest hidden;
    hidden.partTris.resize(partCount);
    for (std::size_t p = 0; p < partCount; ++p) {
        const std::string& name = w.names[p];
        methods[p] = settings.method_of(name);
        const ModelUvPartSettings* ps = settings.part_settings(name);
        density[p] = ps && ps->texelsPerUnit ? *ps->texelsPerUnit : baseDensity;
        if (methods[p] == ModelUvMethod::Unwrap || methods[p] == ModelUvMethod::Hidden) {
            if (tile)
                return make_error("part \"" + name + "\" is set to " + model_uv_method_name(methods[p]) +
                                      ", but a tiling texture cannot be cut and packed",
                                  "Give it a projection (\"box\", \"cylinder\", \"sphere\" or \"planar\") in uv.parts, "
                                  "or use layout \"atlas\".");
            if (methods[p] == ModelUvMethod::Hidden) {
                hidden.partTris[p] = tris[p];
                anyHidden = true;
            } else {
                unwrapTris[p] = tris[p];
            }
        } else {
            anyProjection = true;
        }
    }
    std::vector<std::string> warnings;
    if (!settings.cuts.empty() || !settings.keep.empty()) {
        if (!anyHidden)
            return make_error(std::format("/uv/{}: only the method \"hidden\" takes edges to cut or to keep",
                                          settings.cuts.empty() ? "keep" : "cuts"),
                              "Set uv.method (or a part's) to \"hidden\", or leave `cuts` and `keep` out.");
        const ModelEditContext context{partNames, {}, Mat4::identity(), {}};
        auto cuts = query_edges(source, settings.cuts, "cuts", context, warnings);
        if (!cuts) return cuts.error();
        auto keep = query_edges(source, settings.keep, "keep", context, warnings);
        if (!keep) return keep.error();
        hidden.cuts = all_of(*cuts);
        hidden.keep = all_of(*keep);
        for (std::size_t i = 0; i < cuts->size(); ++i)
            for (std::size_t j = 0; j < keep->size(); ++j) {
                std::vector<EdgeKey> both;
                std::set_intersection((*cuts)[i].begin(), (*cuts)[i].end(), (*keep)[j].begin(), (*keep)[j].end(),
                                      std::back_inserter(both));
                if (!both.empty())
                    return make_error(
                        std::format("/uv/cuts/{} and /uv/keep/{} both choose {} edge(s): an edge cannot be cut and "
                                    "kept",
                                    i, j, both.size()),
                        "Take them out of one of the two, e.g. {\"by\": \"and\", \"of\": [<keep query>, {\"by\": "
                        "\"not\", \"of\": <cuts query>}]}.");
            }
    }
    if (anyHidden) hidden.longest = longest_pieces(w, density, settings);
    HiddenResult hid = hidden_charts(w, hidden);
    warnings.insert(warnings.end(), hid.warnings.begin(), hid.warnings.end());
    for (std::uint32_t p : hid.fallback) {
        unwrapTris[p] = tris[p];
        hidden.partTris[p].clear();
        methods[p] = ModelUvMethod::Unwrap;
    }
    auto unwrapped = unwrap_parts(w, unwrapTris, baseDensity, settings.seams);
    if (!unwrapped) return unwrapped.error();
    for (std::size_t p = 0; p < partCount; ++p) {
        if (tris[p].empty()) continue;
        const char axis = settings.axis_of(w.names[p]);
        switch (methods[p]) {
            case ModelUvMethod::Unwrap:
            case ModelUvMethod::Hidden: break;  // already laid out
            case ModelUvMethod::Box: project_box(w, tris[p]); break;
            case ModelUvMethod::Planar: project_planar(w, tris[p], axis); break;
            case ModelUvMethod::Cylinder: project_cylinder(w, tris[p], axis); break;
            case ModelUvMethod::Sphere: project_sphere(w, tris[p], axis); break;
        }
    }

    ModelUvResult result;
    int textureSize = settings.textureSize;
    double shrink = 1;
    if (tile) {
        if (textureSize == 0) textureSize = 1024;
        tile_uvs(w, density, textureSize);
    } else {
        PackRequest request;
        request.texelsPerMeter = density;
        request.textureSize = settings.textureSize;
        request.padding = settings.padding;
        // the packer turns a piece by swapping u and v, which mirrors it: never for a model with hidden pieces
        const bool laidOut = std::any_of(hidden.partTris.begin(), hidden.partTris.end(),
                                         [](const std::vector<std::uint32_t>& t) { return !t.empty(); });
        request.rotate = !laidOut && (settings.rotate ? *settings.rotate : !anyProjection);
        if (laidOut && settings.rotate && *settings.rotate) {
            std::string names;
            for (std::size_t p = 0; p < partCount; ++p)
                if (!hidden.partTris[p].empty()) names += (names.empty() ? "\"" : ", \"") + w.names[p] + "\"";
            warnings.push_back("uv.rotate is not used in this model: part " + names +
                               " is \"hidden\", whose pieces are already turned to lie along their longest side.");
        }
        auto packed = pack_atlas(w, request);
        if (!packed) return packed.error();
        hidden_degenerate_uvs(w, hidden.partTris);
        textureSize = packed->textureSize;
        shrink = packed->shrink;
    }
    result.mesh = rebuild_mesh(w);
    result.report = model_uv_measure(result.mesh, partNames, settings.layout, textureSize, options.seamInSight);
    ModelUvReport& r = result.report;
    r.texelsPerUnit = baseDensity;
    r.texelsPerUnitUsed = baseDensity * shrink;
    for (ModelUvPartReport& pr : r.parts)
        for (std::size_t p = 0; p < partCount; ++p)
            if (w.names[p] == pr.part) pr.method = model_uv_method_name(methods[p]);
    r.warnings.insert(r.warnings.begin(), warnings.begin(), warnings.end());
    if (shrink < 0.999)
        r.warnings.insert(
            r.warnings.begin(),
            std::format("the charts did not fit a {0}x{0} texture at {1:g} texels per metre: the density was lowered "
                        "to {2:.1f} for every part. Raise `textureSize` or lower `texelsPerUnit`.",
                        textureSize, baseDensity, baseDensity * shrink));
    return result;
}

ModelUvSplit model_uv_split(const ModelMesh& before, const ModelMesh& after) {
    return {before.vertex_count(), before.indices, before.triParts, after.indices, after.uvs};
}

std::optional<ModelMesh> model_uv_apply_split(const ModelMesh& mesh, const ModelUvSplit& split) {
    if (mesh.vertex_count() != split.vertices || mesh.indices != split.indices || mesh.triParts != split.triParts)
        return std::nullopt;
    const std::size_t n = split.uvs.size();
    std::vector<std::uint32_t> from(n, 0);  // per vertex after the cut: the vertex of `mesh` it copies
    for (std::size_t c = 0; c < split.cut.size(); ++c) from[split.cut[c]] = mesh.indices[c];
    ModelMesh out;
    out.triParts = mesh.triParts;
    out.indices = split.cut;
    out.uvs = split.uvs;
    const bool normals = mesh.normals.size() == mesh.positions.size();
    const bool colors = mesh.colors.size() == mesh.positions.size();
    const bool wind = mesh.windData.size() == mesh.positions.size();
    out.positions.reserve(n);
    for (const std::uint32_t v : from) {
        out.positions.push_back(mesh.positions[v]);
        if (normals) out.normals.push_back(mesh.normals[v]);
        if (colors) out.colors.push_back(mesh.colors[v]);
        if (wind) out.windData.push_back(mesh.windData[v]);
    }
    return out;
}

}  // namespace fa
