// Morph targets of an engine-made mesh: validation and the delta between two meshes (mesh_store.h, MeshMorphs).
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"

namespace fa {

namespace {

Result<void> check_array(const std::vector<float>& v, std::size_t n, const std::string& where, const char* what) {
    if (v.size() != n * 3)
        return make_error(
            std::format("{}: {} has {} numbers, the mesh needs {} (3 per vertex, {} vertices)", where, what, v.size(),
                        n * 3, n),
            "Give one x,y,z delta per vertex of the mesh the target belongs to, in the mesh's vertex order "
            "(compute_morph_delta builds it from an edited copy).");
    for (std::size_t i = 0; i < v.size(); ++i)
        if (!std::isfinite(v[i]))
            return make_error(std::format("{}: {}[{}] (vertex {}) is not a finite number", where, what, i, i / 3),
                              "Deltas must be finite: replace the NaN or infinity with 0 or a real offset.");
    return {};
}

bool differs(const std::vector<float>& a, const std::vector<float>& b, std::size_t i, float eps) {
    for (std::size_t k = 0; k < 3; ++k)
        if (std::fabs(b[i * 3 + k] - a[i * 3 + k]) >= eps) return true;
    return false;
}

}  // namespace

Result<void> validate_morphs(const MeshData& mesh, const MeshMorphs& m) {
    const std::size_t n = mesh.vertex_count();
    if (m.targets.size() > std::size_t(kMorphMaxTargets))
        return make_error(std::format("/targets: {} morph targets, at most {} are kept by the renderer",
                                      m.targets.size(), kMorphMaxTargets),
                          "Remove the targets the model does not use, or split it into two models.");
    std::set<std::string> seen;
    for (std::size_t t = 0; t < m.targets.size(); ++t) {
        const MeshMorphTarget& tg = m.targets[t];
        const std::string where = std::format("/targets/{}", t);
        if (tg.name.empty())
            return make_error(
                where + "/name: the target has no name",
                "Name it (for example \"smile\" or \"blink_l\"): animations and MorphWeights find a target by name.");
        if (!seen.insert(tg.name).second)
            return make_error(std::format("{}/name: the name '{}' is used by two targets", where, tg.name),
                              "Give every target its own name; weights and clips are addressed by it.");
        if (tg.positions.empty() && n > 0)
            return make_error(where + "/positions: the target has no position deltas",
                              "Every target moves positions; give 3 numbers per vertex (zeros where nothing moves).");
        if (auto r = check_array(tg.positions, n, where + "/positions", "positions"); !r) return r.error();
        if (!tg.normals.empty())
            if (auto r = check_array(tg.normals, n, where + "/normals", "normals"); !r) return r.error();
        if (!tg.tangents.empty()) {
            if (mesh.tangents.empty())
                return make_error(where + "/tangents: the mesh has no tangents to morph",
                                  "Drop the tangent deltas, or give the mesh tangents first.");
            if (auto r = check_array(tg.tangents, n, where + "/tangents", "tangents"); !r) return r.error();
        }
        if (!std::isfinite(tg.defaultWeight))
            return make_error(where + "/defaultWeight: not a finite number", "Use a number such as 0 or 1.");
    }
    return {};
}

Result<MeshMorphTarget> compute_morph_delta(const MeshData& base, const MeshData& edited, float epsilon) {
    constexpr const char* kKeep =
        "A morph target moves vertices and never adds or removes any. Model ops that keep the topology: bend, twist, "
        "taper, noise and smooth, and any change of a node's size, position or parameters that leaves the same "
        "primitives. "
        "Ops that add or merge vertices (solidify, weld, mirror, array) change the vertex count: do them in the base "
        "model "
        "too, before the target is made.";
    if (base.vertex_count() != edited.vertex_count())
        return make_error(
            std::format("the edited mesh has {} vertices and the base has {}: a morph target needs the same "
                        "vertices in the same order",
                        edited.vertex_count(), base.vertex_count()),
            kKeep);
    if (base.indices.size() != edited.indices.size())
        return make_error(std::format("the edited mesh has {} indices and the base has {}: the triangles differ",
                                      edited.indices.size(), base.indices.size()),
                          kKeep);
    for (std::size_t i = 0; i < base.indices.size(); ++i)
        if (base.indices[i] != edited.indices[i])
            return make_error(std::format("index {} is {} in the edited mesh and {} in the base: the triangles are "
                                          "connected differently",
                                          i, edited.indices[i], base.indices[i]),
                              kKeep);
    const std::size_t n = base.vertex_count();
    MeshMorphTarget out;
    out.positions.assign(n * 3, 0.0f);
    std::vector<float> nrm(n * 3, 0.0f), tng(n * 3, 0.0f);
    const bool hasN = base.normals.size() == n * 3 && edited.normals.size() == n * 3;
    const bool hasT = base.tangents.size() == n * 4 && edited.tangents.size() == n * 4;
    bool anyN = false, anyT = false;
    for (std::size_t i = 0; i < n; ++i) {
        if (differs(base.positions, edited.positions, i, epsilon))
            for (std::size_t k = 0; k < 3; ++k)
                out.positions[i * 3 + k] = edited.positions[i * 3 + k] - base.positions[i * 3 + k];
        if (hasN && differs(base.normals, edited.normals, i, epsilon)) {
            anyN = true;
            for (std::size_t k = 0; k < 3; ++k) nrm[i * 3 + k] = edited.normals[i * 3 + k] - base.normals[i * 3 + k];
        }
        if (hasT) {
            bool moved = false;
            for (std::size_t k = 0; k < 3; ++k)
                if (std::fabs(edited.tangents[i * 4 + k] - base.tangents[i * 4 + k]) >= epsilon) moved = true;
            if (moved) {
                anyT = true;
                for (std::size_t k = 0; k < 3; ++k)
                    tng[i * 3 + k] = edited.tangents[i * 4 + k] - base.tangents[i * 4 + k];
            }
        }
    }
    if (anyN) out.normals = std::move(nrm);
    if (anyT) out.tangents = std::move(tng);
    return out;
}

}  // namespace fa
