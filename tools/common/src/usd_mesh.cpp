// A Mesh prim as a GltfSceneMesh: faces of any size cut into triangles, normals and texture coordinates of every
// interpolation, GeomSubsets as material slots, skin weights and blend shapes (usd_import.h).
#include <algorithm>
#include <bit>
#include <cmath>
#include <format>
#include <unordered_map>

#include "fa/scene/model_kernel.h"
#include "usd_import.h"

namespace fa::usd {

namespace {

// Faces larger than this, or once this much ear clipping work is done (the squares of the face sizes), are cut as fans.
constexpr std::size_t kMaxEarFace = 4096;
constexpr std::uint64_t kMaxEarWork = std::uint64_t(1) << 28;
constexpr int kMaxInfluences = 256;  // what write_gltf_scene takes per vertex

enum class Interp : std::uint8_t { Constant, Uniform, Vertex, FaceVarying };

struct Primvar {
    ValuePtr values, indices;
    Interp interp = Interp::Constant;
    int width = 1;

    explicit operator bool() const { return values != nullptr; }
    // Which value a corner of a face reads.
    std::uint32_t at(std::size_t point, std::size_t face, std::size_t corner) const {
        const std::size_t element = interp == Interp::Constant  ? 0
                                    : interp == Interp::Uniform ? face
                                    : interp == Interp::Vertex  ? point
                                                                : corner;
        return std::uint32_t(indices ? std::size_t(indices->numbers[element]) : element);
    }
    double number(std::uint32_t value, int component) const {
        return values->numbers[std::size_t(value) * std::size_t(width) + std::size_t(component)];
    }
};

struct Sizes {
    std::size_t points = 0, faces = 0, corners = 0;
};

Primvar read_primvar(Importer& im, const Prim& prim, const std::string& name, int width, const char* fallback,
                     const Sizes& sizes) {
    Primvar out;
    const Prim& from = im.holder(prim, name);
    const ValuePtr values = im.value(from, name);
    if (!values || values->kind != Value::Kind::Number || values->numbers.empty()) return out;
    out.width = width;
    out.indices = im.value(from, name + ":indices");
    std::string interp = im.stage.interpolation(from, name);
    if (interp.empty()) interp = fallback;
    out.interp = interp == "uniform"                         ? Interp::Uniform
                 : interp == "vertex" || interp == "varying" ? Interp::Vertex
                 : interp == "faceVarying"                   ? Interp::FaceVarying
                                                             : Interp::Constant;
    const std::size_t needed = out.interp == Interp::Constant  ? 1
                               : out.interp == Interp::Uniform ? sizes.faces
                               : out.interp == Interp::Vertex  ? sizes.points
                                                               : sizes.corners;
    const std::size_t count = values->numbers.size() / std::size_t(width);
    bool fits = values->numbers.size() % std::size_t(width) == 0;
    if (out.indices) {
        fits = fits && out.indices->numbers.size() >= needed;
        for (const double i : out.indices->numbers) fits = fits && i >= 0 && i < double(count);
    } else {
        fits = fits && count >= needed;
    }
    if (!fits) {
        im.warn(std::format("{}: '{}' does not have the values its interpolation '{}' asks for: it is left out.",
                            prim.path, name, interp));
        return Primvar{};
    }
    out.values = values;
    return out;
}

// The primvar of texture coordinates: the one the material reads, else the usual names, else the first of the type.
std::string uv_name(Importer& im, const Prim& prim, const std::string& wanted) {
    auto holds = [&](const std::string& name) { return im.inherited(prim, name) != nullptr; };
    if (!wanted.empty()) {
        if (holds("primvars:" + wanted)) return "primvars:" + wanted;
        im.warn(
            std::format("{}: its material reads the primvar '{}', which the mesh does not have.", prim.path, wanted));
    }
    for (const char* name : {"primvars:st", "primvars:st0", "primvars:UVMap", "primvars:map1", "primvars:uv"})
        if (holds(name)) return name;
    for (const std::string& name : im.stage.property_names(prim, "primvars:")) {
        const Attribute a = im.stage.attribute(prim, name);
        if (a && a.property->typeName.starts_with("texCoord2")) return name;
    }
    return {};
}

D3 cross(D3 a, D3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }

D3 unit(D3 v, D3 fallback = {0, 1, 0}) {
    const double length = std::sqrt(v.x * v.x + v.y * v.y + v.z * v.z);
    return length > 1e-30 && std::isfinite(length) ? v * (1.0 / length) : fallback;
}

// Newell's normal of a polygon: not unit length.
D3 face_normal(const std::vector<D3>& p) {
    D3 n;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const D3 a = p[i] - p[0], b = p[(i + 1) % p.size()] - p[0];
        n = n + cross(a, b);
    }
    return n;
}

// The triangles of one face, as corner positions within it, turning the way the face does.
void triangulate(Importer& im, const std::vector<D3>& p, const D3& normal, std::vector<std::uint32_t>& out) {
    const std::uint32_t n = std::uint32_t(p.size());
    out.clear();
    auto fan = [&] {
        for (std::uint32_t i = 1; i + 1 < n; ++i) out.insert(out.end(), {0, i, i + 1});
    };
    if (n == 3) return fan();
    if (n > kMaxEarFace || im.earWork + std::uint64_t(n) * n > kMaxEarWork) {
        im.warn("Some faces are too large to cut by their shape: they are cut as fans.");
        return fan();
    }
    // Seen along the largest part of the normal, turned so that the outline runs counter-clockwise.
    const D3 a{std::fabs(normal.x), std::fabs(normal.y), std::fabs(normal.z)};
    const int k = a.x >= a.y && a.x >= a.z ? 0 : a.y >= a.z ? 1 : 2;
    const double side = normal[k] < 0 ? -1.0 : 1.0;
    std::vector<Vec2> outline(n);
    for (std::uint32_t i = 0; i < n; ++i) {
        const D3 d = p[i] - p[0];
        outline[i] = {float(d[(k + 1) % 3] * side), float(d[(k + 2) % 3])};
    }
    if (n == 4) {
        bool convex = true;
        for (std::uint32_t i = 0; i < 4; ++i) {
            const Vec2 u = outline[i], v = outline[(i + 1) % 4], w = outline[(i + 2) % 4];
            convex = convex && (v.x - u.x) * (w.y - v.y) - (v.y - u.y) * (w.x - v.x) >= 0;
        }
        if (convex) return fan();
    }
    im.earWork += std::uint64_t(n) * n;
    out = triangulate_polygon(outline, {});
    if (out.empty()) fan();
}

struct Corner {
    std::uint32_t point, normal, uv, color, alpha, map;
    bool operator==(const Corner&) const = default;
};
struct CornerHash {
    std::size_t operator()(const Corner& c) const {
        std::uint64_t h = 1469598103934665603ULL;
        for (const std::uint32_t v : {c.point, c.normal, c.uv, c.color, c.alpha, c.map}) h = (h ^ v) * 1099511628211ULL;
        return std::size_t(h);
    }
};

struct Slot {
    std::string binding;
    MaterialRef material;
};

}  // namespace

Result<void> Importer::build_mesh(const MeshJob& job) {
    const Prim& prim = *job.prim;
    const ValuePtr points = value(prim, "points"), counts = value(prim, "faceVertexCounts"),
                   indices = value(prim, "faceVertexIndices");
    if (!points || !counts || !indices || points->numbers.empty() || counts->numbers.empty()) {
        warn(std::format("{}: a mesh without points or faces is left out.", prim.path));
        return {};
    }
    if (const Attribute a = stage.attribute(prim, "points"); a.animated() && a.property->samples.size() > 1)
        warn("Animated mesh points (vertex animation) are not imported, only their first pose: use a skeleton or blend "
             "shapes, or export the deformation as Alembic (.abc).");

    Sizes sizes;
    sizes.points = points->numbers.size() / 3;
    sizes.faces = counts->numbers.size();
    sizes.corners = indices->numbers.size();
    if (auto fits = check_import_limit(budget.limits, ImportLimit::Vertices, std::max(sizes.points, sizes.corners),
                                       file, "points or face corners of " + prim.path);
        !fits.ok())
        return fits;
    std::uint64_t sum = 0;
    for (std::size_t f = 0; f < sizes.faces; ++f) {
        const double n = counts->numbers[f];
        if (!(n >= 0) || n > double(sizes.corners) || n != std::floor(n))
            return error(prim.path, std::format("faceVertexCounts[{}] = {:g} is not a face size.", f, n));
        sum += std::uint64_t(n);
    }
    if (sum != sizes.corners)
        return error(prim.path, std::format("faceVertexCounts add up to {} but faceVertexIndices has {} entries.", sum,
                                            sizes.corners));
    for (std::size_t i = 0; i < sizes.corners; ++i) {
        const double v = indices->numbers[i];
        if (!(v >= 0) || v >= double(sizes.points) || v != std::floor(v))
            return error(prim.path,
                         std::format("faceVertexIndices[{}] = {:g} but there are {} points.", i, v, sizes.points));
    }
    const ValuePtr holes = value(prim, "holeIndices");
    const bool leftHanded = token(prim, "orientation") == "leftHanded";
    const bool subdivision = token(prim, "subdivisionScheme") != "none";
    if (subdivision)
        warn("Subdivision surfaces are imported as their cage (the coarse mesh): apply the subdivision before "
             "exporting, or set subdivisionScheme to \"none\".");
    const bool doubleSided = number(prim, "doubleSided", 0) != 0;

    Primvar normals = read_primvar(*this, prim, "primvars:normals", 3, "constant", sizes);
    if (!normals) normals = read_primvar(*this, prim, "normals", 3, "vertex", sizes);
    const Primvar colors = read_primvar(*this, prim, "primvars:displayColor", 3, "constant", sizes);
    const Primvar opacity = read_primvar(*this, prim, "primvars:displayOpacity", 1, "constant", sizes);

    // Material slots: the mesh's own binding, then one per subset.
    std::vector<Slot> slots{{job.context.material.material, {}}};
    std::vector<std::uint32_t> slotOfFace(sizes.faces, 0);
    std::vector<ValuePtr> subsetFaces;
    auto kids = stage.children(*job.prim);
    if (!kids.ok()) return kids.error();
    for (Prim* kid : *kids) {
        if (kid->typeName != "GeomSubset" || !kid->active) continue;
        const std::string family = token(*kid, "familyName");
        Context context = job.context;
        context.material.material.clear();
        bind_context(*kid, context);
        const bool bound = !context.material.material.empty();
        if (family != "materialBind" && !(family.empty() && bound)) continue;
        const std::string elements = token(*kid, "elementType");
        if (!elements.empty() && elements != "face") continue;
        const ValuePtr faces = value(*kid, "indices");
        if (!faces) continue;
        Slot slot;
        slot.binding =
            job.context.material.stronger || !bound ? job.context.material.material : context.material.material;
        const std::uint32_t id = std::uint32_t(slots.size());
        for (const double f : faces->numbers) {
            if (!(f >= 0) || f >= double(sizes.faces))
                return error(kid->path,
                             std::format("indices has face {:g} but the mesh has {} faces.", f, sizes.faces));
            if (slotOfFace[std::size_t(f)] == 0) slotOfFace[std::size_t(f)] = id;
        }
        slots.push_back(std::move(slot));
        subsetFaces.push_back(faces);
    }

    // What the faces without a material show: the constant displayColor and displayOpacity, or white under the vertex
    // colors, which carry what varies.
    const bool varyingColor = colors && colors.interp != Interp::Constant;
    const bool varyingOpacity = opacity && opacity.interp != Interp::Constant;
    bool translucent = false;  // some vertex lets light through
    if (varyingOpacity)
        for (const double v : opacity.values->numbers) translucent = translucent || v < 1.0;
    std::array<double, 4> flat{1, 1, 1, 1};
    if (colors && !varyingColor)
        for (int c = 0; c < 3; ++c) flat[std::size_t(c)] = colors.number(colors.at(0, 0, 0), c);
    if (opacity && opacity.interp == Interp::Constant) flat[3] = opacity.number(opacity.at(0, 0, 0), 0);
    std::vector<bool> plain(slots.size(), false);
    for (std::size_t s = 0; s < slots.size(); ++s) {
        if (!options.materials) continue;
        if (!slots[s].binding.empty()) {
            auto found = material(slots[s].binding, doubleSided);
            if (!found.ok()) return found.error();
            slots[s].material = *found;
        }
        if (slots[s].material.index < 0) {
            plain[s] = true;
            if (colors || opacity || doubleSided)
                slots[s].material.index = plain_material(flat, doubleSided, translucent);
        }
    }
    const bool vertexColors =
        (varyingColor || varyingOpacity) && std::find(plain.begin(), plain.end(), true) != plain.end();

    std::string wanted;
    for (const Slot& slot : slots)
        if (!slot.material.uvSet.empty()) {
            if (!wanted.empty() && wanted != slot.material.uvSet)
                warn(std::format("{}: its materials read different texture coordinate sets: only '{}' is kept.",
                                 prim.path, wanted));
            else
                wanted = slot.material.uvSet;
        }
    const std::string uvAttribute = uv_name(*this, prim, wanted);
    Primvar uvs;
    if (!uvAttribute.empty()) uvs = read_primvar(*this, prim, uvAttribute, 2, "constant", sizes);

    const bool skinned =
        options.skins && !job.context.skeleton.empty() && inherited(prim, "primvars:skel:jointIndices") != nullptr;
    const ValuePtr shapeNames = value(prim, "skel:blendShapes");
    const bool shaped = options.blendShapes && shapeNames && !shapeNames->texts.empty();

    // Meshes with the same arrays and materials (references, instances) are one mesh.
    std::vector<std::uintptr_t> key;
    if (!skinned && !shaped) {
        for (const ValuePtr& v : {points, counts, indices, holes, normals.values, normals.indices, uvs.values,
                                  uvs.indices, colors.values, colors.indices, opacity.values, opacity.indices})
            key.push_back(reinterpret_cast<std::uintptr_t>(v.get()));
        key.push_back(std::uintptr_t(leftHanded) | std::uintptr_t(subdivision) << 1 | std::uintptr_t(doubleSided) << 2 |
                      std::uintptr_t(normals.interp) << 3 | std::uintptr_t(uvs.interp) << 6 |
                      std::uintptr_t(colors.interp) << 9 | std::uintptr_t(opacity.interp) << 12);
        for (const Slot& slot : slots) {
            key.push_back(std::uintptr_t(slot.material.index + 1));
            // The material's move of the texture coordinates is baked into the mesh.
            const UvMap& uv = slot.material.uv;
            for (const double v : {uv.a, uv.b, uv.c, uv.d, uv.tx, uv.ty}) {
                const std::uint64_t bits = std::bit_cast<std::uint64_t>(v);
                key.push_back(std::uintptr_t(bits & 0xFFFFFFFFu));
                key.push_back(std::uintptr_t(bits >> 32));
            }
        }
        for (const ValuePtr& v : subsetFaces) key.push_back(reinterpret_cast<std::uintptr_t>(v.get()));
        if (const auto it = meshCache.find(key); it != meshCache.end()) {
            out.scene.nodes[std::size_t(job.node)].mesh = it->second;
            return {};
        }
    }
    totalCorners += sizes.corners;
    if (auto fits =
            check_import_limit(budget.limits, ImportLimit::Vertices, totalCorners, file, "face corners of all meshes");
        !fits.ok())
        return fits;

    auto position = [&](std::size_t p) {
        return D3{points->numbers[p * 3], points->numbers[p * 3 + 1], points->numbers[p * 3 + 2]};
    };
    std::vector<std::size_t> start(sizes.faces + 1, 0);
    for (std::size_t f = 0; f < sizes.faces; ++f) start[f + 1] = start[f] + std::size_t(counts->numbers[f]);
    std::vector<bool> hole(sizes.faces, false);
    if (holes)
        for (const double f : holes->numbers)
            if (f >= 0 && f < double(sizes.faces)) hole[std::size_t(f)] = true;

    // Without normals: smooth ones for a subdivision cage, one per face for a polygon mesh.
    std::vector<D3> made;
    std::vector<D3> face;
    if (!normals) {
        made.assign(subdivision ? sizes.points : sizes.faces, D3{});
        for (std::size_t f = 0; f < sizes.faces; ++f) {
            if (hole[f]) continue;
            face.clear();
            for (std::size_t c = start[f]; c < start[f + 1]; ++c)
                face.push_back(position(std::size_t(indices->numbers[c])));
            if (face.size() < 3) continue;
            const D3 n = leftHanded ? -face_normal(face) : face_normal(face);
            if (!subdivision) {
                made[f] = n;
                continue;
            }
            for (std::size_t c = start[f]; c < start[f + 1]; ++c) {
                D3& at = made[std::size_t(indices->numbers[c])];
                at = at + n;
            }
        }
    }

    GltfSceneMesh mesh;
    mesh.name = prim.name;
    std::unordered_map<Corner, std::uint32_t, CornerHash> vertices;
    std::vector<std::uint32_t> pointOf, triangles;
    for (std::size_t s = 0; s < slots.size(); ++s) {
        const UvMap& uv = slots[s].material.uv;
        std::uint32_t map = 0;  // slots that move the coordinates the same way share vertices
        while (map < s && !(slots[map].material.uv == uv && plain[map] == plain[s])) ++map;
        const std::uint32_t first = std::uint32_t(mesh.data.indices.size());
        for (std::size_t f = 0; f < sizes.faces; ++f) {
            const std::size_t n = start[f + 1] - start[f];
            if (slotOfFace[f] != s || hole[f] || n < 3) continue;
            face.clear();
            for (std::size_t c = start[f]; c < start[f + 1]; ++c)
                face.push_back(position(std::size_t(indices->numbers[c])));
            triangulate(*this, face, face_normal(face), triangles);
            if (leftHanded)
                for (std::size_t t = 0; t + 2 < triangles.size(); t += 3) std::swap(triangles[t + 1], triangles[t + 2]);
            for (const std::uint32_t local : triangles) {
                const std::size_t c = start[f] + local;
                const std::size_t p = std::size_t(indices->numbers[c]);
                Corner corner{std::uint32_t(p), 0, 0, 0, 0, map};
                corner.normal = normals ? normals.at(p, f, c) : std::uint32_t(subdivision ? p : f);
                if (uvs) corner.uv = uvs.at(p, f, c);
                if (vertexColors && plain[s]) {
                    if (varyingColor) corner.color = colors.at(p, f, c) + 1;
                    if (varyingOpacity) corner.alpha = opacity.at(p, f, c) + 1;
                }
                const auto [it, added] = vertices.try_emplace(corner, std::uint32_t(pointOf.size()));
                mesh.data.indices.push_back(it->second);
                if (!added) continue;
                pointOf.push_back(corner.point);
                const D3 at = position(p);
                mesh.data.positions.insert(mesh.data.positions.end(), {float(at.x), float(at.y), float(at.z)});
                D3 normal = normals ? D3{normals.number(corner.normal, 0), normals.number(corner.normal, 1),
                                         normals.number(corner.normal, 2)}
                                    : made[corner.normal];
                normal = unit(normal);
                mesh.data.normals.insert(mesh.data.normals.end(), {float(normal.x), float(normal.y), float(normal.z)});
                if (uvs) {
                    const double u = uvs.number(corner.uv, 0), v = uvs.number(corner.uv, 1);
                    mesh.data.uvs.push_back(float(uv.a * u + uv.b * v + uv.tx));
                    mesh.data.uvs.push_back(float(1.0 - (uv.c * u + uv.d * v + uv.ty)));  // glTF counts v from the top
                }
                if (vertexColors) {
                    for (int k = 0; k < 3; ++k)
                        mesh.data.colors.push_back(corner.color ? float(colors.number(corner.color - 1, k)) : 1.0f);
                    const double alpha = corner.alpha ? opacity.number(corner.alpha - 1, 0) : 1.0;
                    mesh.data.colors.push_back(std::isfinite(alpha) ? float(std::clamp(alpha, 0.0, 1.0)) : 1.0f);
                }
            }
        }
        const std::uint32_t count = std::uint32_t(mesh.data.indices.size()) - first;
        if (!count) continue;
        MeshSubmesh submesh;
        submesh.start = first;
        submesh.count = count;
        mesh.data.submeshes.push_back(submesh);
        mesh.materials.push_back(slots[s].material.index);
    }
    if (mesh.data.indices.empty()) {
        warn(std::format("{}: no face has three corners or more: the mesh is left out.", prim.path));
        return {};
    }
    mesh.data.hasUvs = bool(uvs);
    totalVertices += pointOf.size();
    if (auto fits = check_import_limit(budget.limits, ImportLimit::Vertices, totalVertices, file, "vertices");
        !fits.ok())
        return fits;

    // ---- blend shapes ------------------------------------------------------------------------------------------
    MorphUse use;
    if (shaped) {
        const std::vector<std::string> targets = stage.targets(prim, "skel:blendShapeTargets");
        if (targets.size() != shapeNames->texts.size())
            warn(std::format("{}: {} blend shape names but {} targets.", prim.path, shapeNames->texts.size(),
                             targets.size()));
        std::set<std::string> names;
        for (std::size_t i = 0; i < std::min(targets.size(), shapeNames->texts.size()); ++i) {
            auto shape = stage.find(targets[i]);
            if (!shape.ok()) return shape.error();
            const ValuePtr offsets = *shape ? value(**shape, "offsets") : nullptr;
            const std::string& name = shapeNames->texts[i];
            if (name.size() > kMaxNameBytes)
                return error(prim.path, std::format("a blend shape name is longer than {} bytes.", kMaxNameBytes));
            if (!offsets || name.empty() || !names.insert(name).second) {
                warn(std::format("{}: the blend shape '{}' is missing, unnamed, repeated or has no offsets.", prim.path,
                                 name));
                continue;
            }
            const ValuePtr normalOffsets = value(**shape, "normalOffsets"), sparse = value(**shape, "pointIndices");
            const std::size_t count = offsets->numbers.size() / 3;
            if (!stage.property_names(**shape, "inbetweens:").empty())
                warn("In-between blend shapes are not imported: a shape goes straight from 0 to 1.");
            // Which offset each point takes (0 = none).
            std::vector<std::uint32_t> at(sizes.points, 0);
            if (sparse) {
                for (std::size_t k = 0; k < std::min(count, sparse->numbers.size()); ++k) {
                    const double p = sparse->numbers[k];
                    if (!(p >= 0) || p >= double(sizes.points))
                        return error(targets[i], std::format("pointIndices[{}] = {:g} but the mesh has {} points.", k,
                                                             p, sizes.points));
                    at[std::size_t(p)] = std::uint32_t(k + 1);
                }
            } else if (count == sizes.points) {
                for (std::size_t p = 0; p < sizes.points; ++p) at[p] = std::uint32_t(p + 1);
            } else {
                return error(targets[i],
                             std::format("{} offsets without pointIndices for {} points.", count, sizes.points));
            }
            const bool turns = normalOffsets && normalOffsets->numbers.size() >= count * 3;
            if (auto r = budget.take(pointOf.size() * sizeof(float) * (turns ? 6 : 3), targets[i]); !r.ok()) return r;
            if (auto r = budget.take(name.size() * 2 + sizeof(MeshMorphTarget), targets[i]); !r.ok()) return r;
            MeshMorphTarget target;
            target.name = name;
            target.positions.assign(pointOf.size() * 3, 0.0f);
            if (turns) target.normals.assign(pointOf.size() * 3, 0.0f);
            for (std::size_t v = 0; v < pointOf.size(); ++v) {
                const std::uint32_t k = at[pointOf[v]];
                if (!k) continue;
                for (std::size_t c = 0; c < 3; ++c) {
                    target.positions[v * 3 + c] = float(offsets->numbers[(k - 1) * 3 + c]);
                    if (turns) target.normals[v * 3 + c] = float(normalOffsets->numbers[(k - 1) * 3 + c]);
                }
            }
            mesh.morphs.targets.push_back(std::move(target));
            use.names.push_back(name);
        }
    }

    // ---- skin ----------------------------------------------------------------------------------------------------
    int skinIndex = -1;
    std::string animation = job.context.animation;
    if (skinned) {
        auto found = skeleton(job.context.skeleton, -1, job.context);
        if (!found.ok()) return found.error();
        Skeleton* sk = *found;
        const Prim& from = holder(prim, "primvars:skel:jointIndices");
        const ValuePtr joints = value(from, "primvars:skel:jointIndices"),
                       weights = inherited(prim, "primvars:skel:jointWeights");
        const std::size_t size = std::size_t(std::max(1, stage.element_size(from, "primvars:skel:jointIndices")));
        const std::string interpolation = stage.interpolation(from, "primvars:skel:jointIndices");
        const bool rigid = interpolation == "constant" || (&from != &prim && interpolation.empty());
        if (job.context.copy && !copy_of(job.context.skeleton, job.context))
            warn(std::format("{}: its skeleton <{}> is outside the prototype that is copied, so every copy is skinned "
                             "where that one skeleton stands.",
                             prim.path, job.context.skeleton));
        const std::size_t needed = size * (rigid ? 1 : sizes.points);
        if (!sk) {
            warn(std::format("{}: its skeleton <{}> is not there: the mesh is not skinned.", prim.path,
                             job.context.skeleton));
        } else if (!joints || !weights || joints->numbers.size() < needed || weights->numbers.size() < needed) {
            warn(std::format("{}: jointIndices and jointWeights do not have {} values each: the mesh is not skinned.",
                             prim.path, needed));
        } else {
            // A mesh may number the joints in an order of its own.
            std::vector<std::uint32_t> order;
            if (const ValuePtr own = inherited(prim, "skel:joints"); own && !own->texts.empty()) {
                std::map<std::string_view, std::uint32_t> at;
                for (std::size_t j = 0; j < sk->joints.size(); ++j) at.emplace(sk->joints[j], std::uint32_t(j));
                for (const std::string& joint : own->texts) {
                    const auto it = at.find(joint);
                    if (it == at.end())
                        return error(prim.path, "skel:joints names '" + joint + "', which its skeleton does not have.");
                    order.push_back(it->second);
                }
            }
            const std::size_t range = order.empty() ? sk->joints.size() : order.size();
            const std::size_t influences = std::min<std::size_t>(size, kMaxInfluences);
            if (auto r = budget.take(pointOf.size() * influences * 8, prim.path); !r.ok()) return r;
            mesh.influences = int(influences);
            mesh.joints.reserve(pointOf.size() * influences);
            mesh.weights.reserve(pointOf.size() * influences);
            std::vector<std::pair<double, std::uint32_t>> held;
            for (const std::uint32_t p : pointOf) {
                held.clear();
                for (std::size_t k = 0; k < size; ++k) {
                    const std::size_t at = (rigid ? 0 : std::size_t(p) * size) + k;
                    const double joint = joints->numbers[at], weight = weights->numbers[at];
                    if (!(joint >= 0) || joint >= double(range))
                        return error(prim.path,
                                     std::format("jointIndices[{}] = {:g} but there are {} joints.", at, joint, range));
                    const std::uint32_t j = order.empty() ? std::uint32_t(joint) : order[std::size_t(joint)];
                    held.emplace_back(weight > 0 && std::isfinite(weight) ? weight : 0.0, j);
                }
                if (held.size() > influences)
                    std::stable_sort(held.begin(), held.end(),
                                     [](const auto& a, const auto& b) { return a.first > b.first; });
                for (std::size_t k = 0; k < influences; ++k) {
                    mesh.joints.push_back(held[k].second);
                    mesh.weights.push_back(float(held[k].first));
                }
            }
            const ValuePtr bind = inherited(prim, "primvars:skel:geomBindTransform");
            std::string signature = std::to_string(sk->node);
            DMat geomBind;
            if (bind && bind->numbers.size() >= 16)
                for (std::size_t i = 0; i < 16; ++i) geomBind.m[i] = bind->numbers[i];
            for (const double v : geomBind.m) signature += ' ' + std::to_string(std::bit_cast<std::uint64_t>(v));
            const auto [it, added] = skinCache.try_emplace(signature, int(out.scene.skins.size()));
            if (added) {
                GltfSceneSkin skin;
                skin.name = std::string(path_name(job.context.skeleton));
                skin.joints = sk->nodes;
                skin.skeleton = sk->node;
                for (const DMat& joint : sk->bind) {
                    DMat inverse;
                    if (!joint.inverse(inverse))
                        return error(job.context.skeleton, "a bind transform cannot be inverted (a zero scale?).");
                    const DMat m = inverse * geomBind;
                    Mat4 out4;
                    for (std::size_t i = 0; i < 16; ++i) out4.m[i] = float(m.m[i]);
                    skin.inverseBind.push_back(out4);
                }
                out.scene.skins.push_back(std::move(skin));
            }
            skinIndex = it->second;
            if (animation.empty()) animation = sk->animation;
        }
    }

    const int index = int(out.scene.meshes.size());
    out.scene.meshes.push_back(std::move(mesh));
    int node = job.node;
    if (skinIndex >= 0) {
        // glTF places a skinned mesh by its joints alone: it gets a root node of its own.
        auto root = add_node(prim.name, -1);
        if (!root.ok()) return root.error();
        node = *root;
        out.scene.nodes[std::size_t(node)].skin = skinIndex;
    }
    out.scene.nodes[std::size_t(node)].mesh = index;
    if (!use.names.empty()) {
        use.node = node;
        use.mesh = index;
        use.animation = animation;
        morphUses.push_back(std::move(use));
    }
    if (!key.empty()) meshCache.emplace(std::move(key), index);
    return {};
}

}  // namespace fa::usd
