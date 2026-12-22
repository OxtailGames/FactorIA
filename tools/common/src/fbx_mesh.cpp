// Geometry, material slots, skins and blend shapes (fbx_scene.h).
//
// A geometry is control points (Vertices), polygons (PolygonVertexIndex: the last corner of each is stored as ~index) and
// layer elements (normals, uvs, colours, tangents, materials) whose values belong to a corner, a control point, a
// polygon, an edge or the whole mesh, directly or through an index list. It is unrolled to one vertex per corner,
// triangulated (ear clipping, so concave polygons keep their shape) and welded again.
//
// SKINS. A cluster holds a bone's weights, TransformLink (the bone's global matrix when it was bound) and Transform (the
// mesh's matrix at that time). Writers disagree on the latter: it is read as the mesh's global matrix when it matches
// the mesh's bind pose, and as the mesh's matrix relative to the bone otherwise. A skinned mesh is written in its bind
// pose in world space, on its own root node, so it looks the same with and without its skeleton.
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <format>
#include <tuple>
#include <unordered_map>

#include "fa/scene/model_kernel.h"
#include "fbx_scene.h"

namespace fa::fbx {

namespace {

constexpr std::size_t kNone = ~std::size_t(0);
constexpr int kBonesKept = 128;  // bones without weights are listed as joints only up to the renderer's joints

D3 cross(D3 a, D3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
double dot(D3 a, D3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
D3 normalized(D3 v, D3 fallback) {
    const double length = std::sqrt(dot(v, v));
    return length > 1e-12 ? v * (1.0 / length) : fallback;
}
D3 apply(const std::array<double, 9>& m, D3 v) {
    return {m[0] * v.x + m[3] * v.y + m[6] * v.z, m[1] * v.x + m[4] * v.y + m[7] * v.z,
            m[2] * v.x + m[5] * v.y + m[8] * v.z};
}

struct Polygons {
    std::vector<D3> points;              // the control points
    std::vector<std::uint32_t> corners;  // the control point of each polygon corner
    std::vector<std::uint32_t> start;    // the first corner of each polygon, and one past the last
    std::vector<std::size_t> polygonOf;  // of each corner
    std::vector<std::size_t> edgeOf;     // of each corner: the edge to the next corner (kNone = not listed)
};

// One layer element: where the value of a corner is.
struct Layer {
    enum class Mapping : std::uint8_t { Corner, Point, Polygon, Edge, All };
    Mapping mapping = Mapping::Corner;
    std::vector<double> data;
    std::vector<std::int64_t> index;
    bool indexed = false;
    int width = 3;
    std::string what;

    std::size_t key(const Polygons& p, std::size_t corner) const {
        switch (mapping) {
            case Mapping::Corner: return corner;
            case Mapping::Point: return p.corners[corner];
            case Mapping::Polygon: return p.polygonOf[corner];
            case Mapping::Edge: return p.edgeOf[corner];
            case Mapping::All: return 0;
        }
        return kNone;
    }
    // The value of a corner; null = none (an index of -1); `bad` = the file points outside its own data.
    const double* at(const Polygons& p, std::size_t corner, bool& bad) const {
        std::size_t k = key(p, corner);
        if (k == kNone) return nullptr;
        if (indexed) {
            if (k >= index.size()) {
                bad = true;
                return nullptr;
            }
            if (index[k] < 0) return nullptr;
            k = std::size_t(index[k]);
        }
        if (k >= data.size() / std::size_t(width)) {
            bad = true;
            return nullptr;
        }
        return data.data() + k * std::size_t(width);
    }
};

std::optional<Layer::Mapping> mapping_of(const Node& element) {
    const Node* m = element.child("MappingInformationType");
    const std::string text = m ? m->text() : std::string();
    if (text == "ByPolygonVertex") return Layer::Mapping::Corner;
    if (text == "ByVertice" || text == "ByVertex" || text == "ByControlPoint") return Layer::Mapping::Point;
    if (text == "ByPolygon") return Layer::Mapping::Polygon;
    if (text == "ByEdge") return Layer::Mapping::Edge;
    if (text == "AllSame") return Layer::Mapping::All;
    return std::nullopt;
}

// The geometry's elements named `name`, ordered by their layer number.
std::vector<const Node*> elements(const Node& geometry, std::string_view name) {
    std::vector<const Node*> out;
    for (const Node& c : geometry.children)
        if (c.name == name) out.push_back(&c);
    std::stable_sort(out.begin(), out.end(), [](const Node* a, const Node* b) { return a->integer() < b->integer(); });
    return out;
}

std::optional<Layer> read_layer(Importer& im, const std::string& mesh, const Node& element, std::string_view values,
                                std::string_view index, std::string_view indexOther, int width) {
    Layer layer;
    layer.width = width;
    layer.what = std::string(values) + " of mesh '" + mesh + "'";
    const auto mapping = mapping_of(element);
    if (!mapping || !read_doubles(child_array(element, values), layer.data) || layer.data.empty()) {
        im.warn(std::format("The {} are not readable (an unknown mapping, no values or values that are not finite): "
                            "they are left out.",
                            layer.what));
        return std::nullopt;
    }
    layer.mapping = *mapping;
    const Node* reference = element.child("ReferenceInformationType");
    const std::string how = reference ? reference->text() : std::string("Direct");
    if (how == "IndexToDirect" || how == "Index") {
        const Value* list = child_array(element, index);
        if (!list) list = child_array(element, indexOther);
        layer.indexed = list && read_ints(list, layer.index) && !layer.index.empty();
    }
    return layer;
}

Result<Polygons> read_polygons(Importer& im, const Object& geometry) {
    const std::string at = "mesh '" + geometry.name + "': ";
    Polygons p;
    const Value* vertices = child_array(*geometry.node, "Vertices");
    const Value* indices = child_array(*geometry.node, "PolygonVertexIndex");
    if (auto fits = check_import_limit(im.limits, ImportLimit::Vertices,
                                       std::max(array_size(vertices) / 3, array_size(indices)), im.file,
                                       "vertices of " + at.substr(0, at.size() - 2));
        !fits.ok())
        return fits.error();
    std::vector<double> points;
    if (!read_doubles(vertices, points)) return im.error(at + "a vertex position is not a finite number.");
    if (points.size() % 3) return im.error(at + "the Vertices array does not hold three numbers per vertex.");
    for (std::size_t i = 0; i + 2 < points.size(); i += 3)
        p.points.push_back({points[i], points[i + 1], points[i + 2]});
    std::vector<std::int64_t> list;
    if (!read_ints(indices, list)) return im.error(at + "PolygonVertexIndex is not a list of whole numbers.");
    p.start.push_back(0);
    for (const std::int64_t raw : list) {
        const std::int64_t point = raw < 0 ? ~raw : raw;
        if (point < 0 || std::uint64_t(point) >= p.points.size())
            return im.error(std::format("{}polygon corner {} names vertex {}, and there are {}.", at, p.corners.size(),
                                        point, p.points.size()));
        p.polygonOf.push_back(p.start.size() - 1);
        p.corners.push_back(std::uint32_t(point));
        if (raw < 0) p.start.push_back(std::uint32_t(p.corners.size()));
    }
    if (p.start.back() != p.corners.size())
        return im.error(at + "the last polygon is not closed (the file is cut short).");

    p.edgeOf.assign(p.corners.size(), kNone);
    std::vector<std::int64_t> edges;
    if (read_ints(child_array(*geometry.node, "Edges"), edges) && !edges.empty()) {
        auto next = [&](std::size_t corner) {
            const std::size_t polygon = p.polygonOf[corner];
            return corner + 1 < p.start[polygon + 1] ? corner + 1 : std::size_t(p.start[polygon]);
        };
        auto pair = [&](std::size_t corner) {
            const std::uint64_t a = p.corners[corner], b = p.corners[next(corner)];
            return std::min(a, b) << 32 | std::max(a, b);
        };
        std::unordered_map<std::uint64_t, std::size_t> edge;
        for (std::size_t e = 0; e < edges.size(); ++e)
            if (edges[e] >= 0 && std::uint64_t(edges[e]) < p.corners.size())
                edge.emplace(pair(std::size_t(edges[e])), e);
        for (std::size_t c = 0; c < p.corners.size(); ++c)
            if (const auto it = edge.find(pair(c)); it != edge.end()) p.edgeOf[c] = it->second;
    }
    return p;
}

// ---- triangles ------------------------------------------------------------------------------------------------

D3 newell(const Polygons& p, std::size_t first, std::size_t end) {
    D3 n;
    const D3 origin = p.points[p.corners[first]];
    for (std::size_t i = first; i < end; ++i) {
        const D3 a = p.points[p.corners[i]] - origin, b = p.points[p.corners[i + 1 < end ? i + 1 : first]] - origin;
        n = n + D3{(a.y - b.y) * (a.z + b.z), (a.z - b.z) * (a.x + b.x), (a.x - b.x) * (a.y + b.y)};
    }
    return n;
}

// Appends the corners of the triangles of one polygon (three or more corners), turned as the polygon is.
void triangulate(Importer& im, const std::string& mesh, const Polygons& p, std::size_t first, std::size_t end,
                 std::vector<std::uint32_t>& out) {
    const std::size_t n = end - first;
    auto fan = [&] {
        for (std::size_t i = 1; i + 1 < n; ++i)
            for (const std::size_t c : {first, first + i, first + i + 1}) out.push_back(std::uint32_t(c));
    };
    if (n == 3) return fan();
    constexpr std::size_t kEarCorners = 2048;  // ear clipping is cubic in the worst case
    // What all the polygons of a file may cost together (corners cubed, a count and not a time): two of 2048 corners,
    // or thousands of 200.
    constexpr std::uint64_t kEarWork = std::uint64_t(1) << 34;
    const D3 normal = normalized(newell(p, first, end), {});
    if (n > kEarCorners || normal == D3{}) {
        im.warn(std::format("Mesh '{}' has a polygon with no area or more than {} corners: it is filled as a fan.",
                            mesh, kEarCorners));
        return fan();
    }
    const std::uint64_t work = std::uint64_t(n) * n * n;
    if (work > kEarWork - im.earWork) {
        im.warn(std::format("Mesh '{}': the file's polygons with many corners are more than the importer triangulates, "
                            "so the rest are filled as fans (triangulate them before exporting).",
                            mesh));
        return fan();
    }
    im.earWork += work;
    // A plane basis with u x v = normal, so the outline is counter-clockwise in it.
    int least = 0;
    for (int k = 1; k < 3; ++k)
        if (std::fabs(normal[k]) < std::fabs(normal[least])) least = k;
    D3 axis;
    axis.at(least) = 1;
    const D3 u = normalized(cross(axis, normal), {1, 0, 0}), v = cross(normal, u);
    std::vector<Vec2> outline;
    const D3 origin = p.points[p.corners[first]];
    for (std::size_t i = first; i < end; ++i) {
        const D3 q = p.points[p.corners[i]] - origin;
        outline.push_back({to_float(dot(q, u)), to_float(dot(q, v))});
    }
    const std::vector<std::uint32_t> tris = triangulate_polygon(outline, {});
    if (tris.empty() || tris.size() % 3) return fan();
    if (tris.size() != (n - 2) * 3)
        im.warn(std::format("Mesh '{}' has a polygon that crosses itself: parts of it may be missing.", mesh));
    for (const std::uint32_t i : tris) out.push_back(std::uint32_t(first + std::min<std::size_t>(i, n - 1)));
}

// ---- skins ------------------------------------------------------------------------------------------------------

struct SkinData {
    GltfSceneSkin skin;
    std::vector<std::vector<std::pair<std::uint32_t, double>>> weights;  // per control point: (joint, weight)
    DMat bind;                                                           // the mesh's global matrix when it was bound
};

struct Cluster {
    int bone = -1;  // a model index
    DMat link;      // the bone's global matrix at bind time
    std::optional<DMat> transform;
    const Object* object = nullptr;
};

std::optional<SkinData> read_skin(Importer& im, const Object& geometry, int meshModel,
                                  const std::map<std::int64_t, DMat>& pose, std::size_t points) {
    const auto skins = im.connected(geometry.id, "Deformer", "Skin");
    if (skins.empty()) return std::nullopt;
    if (skins.size() > 1) im.warn(std::format("Mesh '{}' has several skins: the first is used.", geometry.name));

    auto bind_global = [&](int model) {
        const auto it = pose.find(im.models[std::size_t(model)].object->id);
        return it != pose.end() ? it->second : im.restGlobal[std::size_t(model)];
    };
    std::vector<Cluster> clusters;
    for (const Object* c : im.connected(skins.front()->id, "Deformer", "Cluster")) {
        const auto bones = im.connected(c->id, "Model");
        const auto bone = bones.empty() ? im.modelOf.end() : im.modelOf.find(bones.front()->id);
        if (bone == im.modelOf.end()) {
            im.warn(std::format("A cluster of mesh '{}' has no bone: its weights are left out.", geometry.name));
            continue;
        }
        Cluster cluster;
        cluster.object = c;
        cluster.bone = bone->second;
        const auto link = child_matrix(*c->node, "TransformLink");
        cluster.link = link ? *link : bind_global(cluster.bone);
        cluster.transform = child_matrix(*c->node, "Transform");
        clusters.push_back(std::move(cluster));
    }
    if (clusters.empty()) return std::nullopt;

    SkinData out;
    out.skin.name = skins.front()->name.empty() ? geometry.name : skins.front()->name;
    out.weights.resize(points);
    const DMat reference = bind_global(meshModel);
    std::vector<DMat> toBone;  // mesh space -> bone space, per cluster
    bool haveBind = false;
    out.bind = reference;
    for (const Cluster& c : clusters) {
        DMat linkInverse;
        if (!c.link.inverse(linkInverse))
            im.warn(std::format("A bone of mesh '{}' has a bind matrix that cannot be inverted (a scale of 0).",
                                geometry.name));
        DMat m = linkInverse * reference;
        if (c.transform) {
            const double asGlobal = c.transform->distance(reference);
            const double asRelative = (c.link * *c.transform).distance(reference);
            m = asGlobal < 0.01 && asGlobal < asRelative ? linkInverse * *c.transform : *c.transform;
            if (!haveBind) {
                out.bind = c.link * m;
                haveBind = true;
            }
        }
        toBone.push_back(m);
    }
    DMat unbind;
    if (!out.bind.inverse(unbind)) {
        im.warn(std::format("Mesh '{}' was bound with a matrix that cannot be inverted: its skin is left out.",
                            geometry.name));
        return std::nullopt;
    }

    auto add_joint = [&](int bone, const DMat& inverse) {
        out.skin.joints.push_back(im.models[std::size_t(bone)].node);
        Mat4 b;
        for (std::size_t i = 0; i < 16; ++i) b.m[i] = to_float(inverse.m[i]);
        b.m[3] = b.m[7] = b.m[11] = 0.0f;
        b.m[15] = 1.0f;
        out.skin.inverseBind.push_back(b);
    };
    std::map<int, std::uint32_t> jointOf;  // bone model -> joint
    for (std::size_t c = 0; c < clusters.size(); ++c) {
        const Cluster& cluster = clusters[c];
        auto [joint, added] = jointOf.emplace(cluster.bone, std::uint32_t(out.skin.joints.size()));
        if (added) add_joint(cluster.bone, toBone[c] * unbind);
        std::vector<std::int64_t> indices;
        std::vector<double> weights;
        if (!read_ints(child_array(*cluster.object->node, "Indexes"), indices) ||
            !read_doubles(child_array(*cluster.object->node, "Weights"), weights) || indices.size() != weights.size()) {
            im.warn(std::format("A cluster of mesh '{}' has weights that do not match its vertex list: they are left "
                                "out.",
                                geometry.name));
            continue;
        }
        for (std::size_t i = 0; i < indices.size(); ++i) {
            if (indices[i] < 0 || std::uint64_t(indices[i]) >= points || !(weights[i] > 0)) continue;
            auto& list = out.weights[std::size_t(indices[i])];
            const auto same =
                std::find_if(list.begin(), list.end(), [&](const auto& w) { return w.first == joint->second; });
            if (same != list.end())
                same->second += weights[i];
            else if (list.size() < 4096)
                list.emplace_back(joint->second, weights[i]);
        }
    }

    // Bones under a skinned bone that move no vertex (finger tips, sockets) are joints too, while they fit.
    std::vector<bool> under(im.models.size(), false);  // some node above is a joint
    for (const int i : im.topological) {
        const int parent = im.models[std::size_t(i)].parent;
        under[std::size_t(i)] = parent >= 0 && (under[std::size_t(parent)] || jointOf.count(parent));
    }
    std::vector<int> others;
    for (std::size_t i = 0; i < im.models.size(); ++i)
        if (under[i] && im.models[i].object->subclass == "LimbNode" && !jointOf.count(int(i))) others.push_back(int(i));
    if (out.skin.joints.size() + others.size() <= std::size_t(kBonesKept))
        for (const int bone : others) {
            DMat inverse;
            if (bind_global(bone).inverse(inverse)) add_joint(bone, inverse);
        }
    return out;
}

// ---- blend shapes -------------------------------------------------------------------------------------------------

struct Shape {
    std::string name;
    std::vector<std::pair<std::uint32_t, D3>> positions, normals;  // (control point, delta), in geometry space
};

using Channels = std::vector<std::pair<MorphChannel, std::vector<Shape>>>;

// `vertices` is what each morph target will hold: the limit is checked before a shape is copied.
Result<Channels> read_shapes(Importer& im, const Object& geometry, std::size_t points, std::size_t vertices) {
    Channels out;
    std::uint64_t bytes = 0;
    for (const Object* deformer : im.connected(geometry.id, "Deformer", "BlendShape"))
        for (const Object* channel : im.connected(deformer->id, "Deformer", "BlendShapeChannel")) {
            const auto shapes = im.connected(channel->id, "Geometry", "Shape");
            if (shapes.empty()) continue;
            MorphChannel info;
            info.id = channel->id;
            const Node* percent = channel->node->child("DeformPercent");
            info.percent = percent ? percent->number() : im.number(*channel, "DeformPercent", 0);
            if (!std::isfinite(info.percent)) info.percent = 0;
            std::vector<double> full;
            const Value* weights = child_array(*channel->node, "FullWeights");
            if (array_size(weights) != shapes.size() || !read_doubles(weights, full)) {
                full.clear();
                for (std::size_t i = 0; i < shapes.size(); ++i)
                    full.push_back(100.0 * double(i + 1) / double(shapes.size()));
            }
            std::vector<std::size_t> order(shapes.size());
            for (std::size_t i = 0; i < order.size(); ++i) order[i] = i;
            std::stable_sort(order.begin(), order.end(),
                             [&](std::size_t a, std::size_t b) { return full[a] < full[b]; });

            std::vector<Shape> read;
            for (const std::size_t at : order) {
                const Object& shape = *shapes[at];
                const Value* indexList = child_array(*shape.node, "Indexes");
                const Value* deltaList = child_array(*shape.node, "Vertices");
                const Value* normalList = child_array(*shape.node, "Normals");
                const std::size_t listed = array_size(indexList);
                bytes += std::uint64_t(std::max({points, vertices, listed})) * 24;
                if (auto fits = check_import_limit(im.limits, ImportLimit::DecompressedBytes, bytes, im.file,
                                                   "bytes of blend shapes");
                    !fits.ok())
                    return fits.error();
                Shape s;
                s.name = channel->name.empty() ? shape.name : channel->name;
                if (s.name.empty()) s.name = "shape";
                if (at != order.back()) s.name += std::format("@{}", std::lround(std::clamp(full[at], -1e6, 1e6)));
                std::vector<std::int64_t> indices;
                std::vector<double> delta, normal;
                if (array_size(deltaList) != listed * 3 || !read_ints(indexList, indices) ||
                    !read_doubles(deltaList, delta)) {
                    im.warn(std::format("Blend shape '{}' of mesh '{}' does not match its vertex list: it is empty.",
                                        s.name, geometry.name));
                    indices.clear();
                }
                if (array_size(normalList) != indices.size() * 3 || !read_doubles(normalList, normal)) normal.clear();
                for (std::size_t i = 0; i < indices.size(); ++i) {
                    if (indices[i] < 0 || std::uint64_t(indices[i]) >= points) continue;
                    const std::uint32_t point = std::uint32_t(indices[i]);
                    s.positions.push_back({point, {delta[i * 3], delta[i * 3 + 1], delta[i * 3 + 2]}});
                    if (!normal.empty())
                        s.normals.push_back({point, {normal[i * 3], normal[i * 3 + 1], normal[i * 3 + 2]}});
                }
                info.fullWeights.push_back(full[at]);
                read.push_back(std::move(s));
            }
            out.emplace_back(std::move(info), std::move(read));
        }
    return out;
}

// ---- normals a file does not give ---------------------------------------------------------------------------------

// The normal of each polygon corner: the polygons around its control point weighted by their area, as far as the
// smoothing of the file joins them (groups per polygon are bit masks that must share a bit; per edge, 0 is hard).
// Without smoothing, all of them.
std::vector<D3> computed_normals(Importer& im, const std::string& mesh, const Node& geometry, const Polygons& p) {
    const std::size_t faces = p.start.size() - 1;
    std::vector<D3> face(faces), out(p.corners.size());
    for (std::size_t f = 0; f < faces; ++f)
        if (p.start[f + 1] - p.start[f] >= 3) face[f] = newell(p, p.start[f], p.start[f + 1]);

    std::vector<std::int64_t> smoothing;
    std::optional<Layer::Mapping> mapping;
    if (const auto e = elements(geometry, "LayerElementSmoothing");
        !e.empty() && read_ints(child_array(*e.front(), "Smoothing"), smoothing) && !smoothing.empty())
        mapping = mapping_of(*e.front());
    const bool hasEdges = std::any_of(p.edgeOf.begin(), p.edgeOf.end(), [](std::size_t e) { return e != kNone; });
    auto computed = [&](const char* from) {
        im.warn(std::format("Mesh '{}' has no normals: they were computed from its smoothing {}.", mesh, from));
    };

    if (mapping == Layer::Mapping::Polygon) {
        constexpr std::size_t kMasks = 64;  // distinct groups around one point; a corner of a further one is flat
        std::vector<std::vector<std::pair<std::uint32_t, D3>>> around(p.points.size());
        auto mask = [&](std::size_t f) { return f < smoothing.size() ? std::uint32_t(smoothing[f]) : 0u; };
        for (std::size_t c = 0; c < p.corners.size(); ++c) {
            const std::size_t f = p.polygonOf[c];
            if (!mask(f)) continue;
            auto& list = around[p.corners[c]];
            const auto same = std::find_if(list.begin(), list.end(), [&](const auto& g) { return g.first == mask(f); });
            if (same != list.end())
                same->second = same->second + face[f];
            else if (list.size() < kMasks)
                list.emplace_back(mask(f), face[f]);
        }
        for (std::size_t c = 0; c < p.corners.size(); ++c) {
            const std::size_t f = p.polygonOf[c];
            const auto& list = around[p.corners[c]];
            const bool known = std::any_of(list.begin(), list.end(), [&](const auto& g) { return g.first == mask(f); });
            if (!known) {
                out[c] = face[f];
                continue;
            }
            for (const auto& [group, sum] : list)
                if (group & mask(f)) out[c] = out[c] + sum;
        }
        computed("groups");
    } else if (mapping == Layer::Mapping::Edge && hasEdges) {
        // Corners of one control point are one where a smooth edge joins their polygons.
        std::vector<std::size_t> root(p.corners.size());
        for (std::size_t c = 0; c < root.size(); ++c) root[c] = c;
        auto find = [&](std::size_t c) {
            while (root[c] != c) c = root[c] = root[root[c]];
            return c;
        };
        std::unordered_map<std::size_t, std::pair<std::size_t, std::size_t>> first;  // edge -> its two corners
        for (std::size_t c = 0; c < p.corners.size(); ++c) {
            const std::size_t f = p.polygonOf[c], e = p.edgeOf[c];
            if (e == kNone || e >= smoothing.size() || !smoothing[e] || p.start[f + 1] - p.start[f] < 3) continue;
            std::size_t low = c, high = c + 1 < p.start[f + 1] ? c + 1 : std::size_t(p.start[f]);
            if (p.corners[low] > p.corners[high]) std::swap(low, high);
            const auto [it, added] = first.try_emplace(e, low, high);
            if (added) continue;
            root[find(low)] = find(it->second.first);
            root[find(high)] = find(it->second.second);
        }
        std::vector<D3> sum(p.corners.size());
        for (std::size_t c = 0; c < p.corners.size(); ++c) sum[find(c)] = sum[find(c)] + face[p.polygonOf[c]];
        for (std::size_t c = 0; c < p.corners.size(); ++c) out[c] = sum[find(c)];
        computed("edges");
    } else if (mapping == Layer::Mapping::All && smoothing.front() == 0) {
        for (std::size_t c = 0; c < p.corners.size(); ++c) out[c] = face[p.polygonOf[c]];
        im.warn(std::format("Mesh '{}' has no normals and its smoothing is off: they were computed flat.", mesh));
    } else {
        std::vector<D3> smooth(p.points.size());
        for (std::size_t c = 0; c < p.corners.size(); ++c)
            smooth[p.corners[c]] = smooth[p.corners[c]] + face[p.polygonOf[c]];
        for (std::size_t c = 0; c < p.corners.size(); ++c) out[c] = smooth[p.corners[c]];
        im.warn(std::format("Mesh '{}' has no normals: smooth ones were computed (export normals or smoothing to keep "
                            "hard edges).",
                            mesh));
    }
    return out;
}

// ---- one mesh ----------------------------------------------------------------------------------------------------

struct Vertex {
    std::uint32_t point = 0;
    std::array<float, 15> values{};  // normal 3, uv 2, uv1 2, colour 4, tangent 4
    bool operator==(const Vertex& o) const {
        return point == o.point && std::memcmp(values.data(), o.values.data(), sizeof values) == 0;
    }
};

struct VertexHash {
    std::size_t operator()(const Vertex& v) const {
        std::uint64_t h = 1469598103934665603ull ^ v.point;
        for (const float f : v.values) h = (h ^ std::bit_cast<std::uint32_t>(f)) * 1099511628211ull;
        return std::size_t(h);
    }
};

struct Made {
    int mesh = -1;
    int skin = -1;
};

Result<Made> make_mesh(Importer& im, const Object& geometry, int meshModel, const std::vector<int>& materials,
                       const DMat& geometric, const std::map<std::int64_t, DMat>& pose) {
    auto read = read_polygons(im, geometry);
    if (!read.ok()) return read.error();
    const Polygons& p = *read;
    const Node& node = *geometry.node;
    const std::string& name = geometry.name;

    std::optional<SkinData> skin;
    if (im.options.skins) skin = read_skin(im, geometry, meshModel, pose, p.points.size());
    const DMat bake = skin ? skin->bind * geometric : geometric;
    double det = 1.0;
    const std::array<double, 9> turn = bake.normal_matrix(det);

    std::optional<Layer> normals, tangents, binormals, colors;
    std::vector<Layer> uvs;
    if (const auto e = elements(node, "LayerElementNormal"); !e.empty())
        normals = read_layer(im, name, *e.front(), "Normals", "NormalsIndex", "NormalIndex", 3);
    if (const auto e = elements(node, "LayerElementTangent"); !e.empty())
        tangents = read_layer(im, name, *e.front(), "Tangents", "TangentsIndex", "TangentIndex", 3);
    if (const auto e = elements(node, "LayerElementBinormal"); !e.empty())
        binormals = read_layer(im, name, *e.front(), "Binormals", "BinormalsIndex", "BinormalIndex", 3);
    if (const auto e = elements(node, "LayerElementColor"); !e.empty()) {
        colors = read_layer(im, name, *e.front(), "Colors", "ColorIndex", "ColorsIndex", 4);
        if (e.size() > 1)
            im.warn(std::format("Mesh '{}' has {} vertex colour sets: the first is kept.", name, e.size()));
    }
    {
        const auto e = elements(node, "LayerElementUV");
        for (std::size_t i = 0; i < e.size() && uvs.size() < 2; ++i)
            if (auto layer = read_layer(im, name, *e[i], "UV", "UVIndex", "UVsIndex", 2))
                uvs.push_back(std::move(*layer));
        if (e.size() > 2) im.warn(std::format("Mesh '{}' has {} uv sets: the first two are kept.", name, e.size()));
    }
    const bool useTangents = tangents && normals && !uvs.empty();

    std::vector<D3> computed;  // per corner, for a mesh without normals
    if (!normals) computed = computed_normals(im, name, node, p);

    // The material slot of each polygon.
    std::vector<std::int64_t> slots;
    bool allSame = true;
    if (const auto e = elements(node, "LayerElementMaterial"); !e.empty()) {
        read_ints(child_array(*e.front(), "Materials"), slots);
        const auto mapping = mapping_of(*e.front());
        allSame = !mapping || *mapping != Layer::Mapping::Polygon;
    }

    std::unordered_map<Vertex, std::uint32_t, VertexHash> welded;
    std::vector<Vertex> vertices;
    std::vector<D3> sourceNormals;  // of each vertex, as the file has it (blend shapes add to it)
    std::map<std::int64_t, std::vector<std::uint32_t>> bySlot;  // material slot -> triangle corners as vertices
    std::vector<std::uint32_t> triangles;
    std::vector<std::uint32_t> vertexOf(p.corners.size(), ~0u);
    bool badIndex = false;
    std::size_t lines = 0;

    auto vertex = [&](std::size_t corner) {
        std::uint32_t& known = vertexOf[corner];
        if (known != ~0u) return known;
        Vertex v;
        v.point = p.corners[corner];
        auto value = [&](const std::optional<Layer>& layer) {
            return layer ? layer->at(p, corner, badIndex) : nullptr;
        };
        D3 n{0, 1, 0};
        if (const double* d = value(normals))
            n = {d[0], d[1], d[2]};
        else if (!normals)
            n = computed[corner];
        const D3 turned = normalized(apply(turn, n), {0, 1, 0});
        for (int k = 0; k < 3; ++k) v.values[std::size_t(k)] = to_float(turned[k]);
        for (std::size_t set = 0; set < uvs.size(); ++set)
            if (const double* d = uvs[set].at(p, corner, badIndex)) {
                v.values[3 + set * 2] = to_float(d[0]);
                v.values[4 + set * 2] = to_float(1.0 - d[1]);  // FBX counts v from the bottom
            }
        for (std::size_t k = 7; k < 11; ++k) v.values[k] = 1.0f;
        if (const double* d = value(colors))
            for (std::size_t k = 0; k < 4; ++k) v.values[7 + k] = to_float(d[k]);
        if (useTangents) {
            D3 t{1, 0, 0};
            double side = 1.0;
            if (const double* d = value(tangents)) t = {d[0], d[1], d[2]};
            if (const double* d = value(binormals)) side = dot(cross(n, t), {d[0], d[1], d[2]}) < 0 ? -1.0 : 1.0;
            const D3 along = normalized(bake.direction(t), {1, 0, 0});
            for (int k = 0; k < 3; ++k) v.values[11 + std::size_t(k)] = to_float(along[k]);
            v.values[14] = float(det < 0 ? -side : side);
        }
        const auto [it, added] = welded.emplace(v, std::uint32_t(vertices.size()));
        if (added) {
            vertices.push_back(v);
            sourceNormals.push_back(n);
        }
        return known = it->second;
    };

    std::vector<std::uint32_t> corners;
    const std::int64_t slotCount = std::int64_t(materials.size());
    for (std::size_t f = 0; f + 1 < p.start.size(); ++f) {
        const std::size_t first = p.start[f], end = p.start[f + 1];
        if (end - first < 3) {
            ++lines;
            continue;
        }
        std::int64_t slot = 0;
        if (!slots.empty()) slot = allSame ? slots.front() : f < slots.size() ? slots[f] : 0;
        if (slot < 0 || slot >= slotCount) slot = 0;
        corners.clear();
        triangulate(im, name, p, first, end, corners);
        std::vector<std::uint32_t>& list = bySlot[slot];
        for (std::size_t i = 0; i + 2 < corners.size(); i += 3) {
            const std::uint32_t a = vertex(corners[i]), b = vertex(corners[i + 1]), c = vertex(corners[i + 2]);
            // A bake that mirrors turns the faces inside out: turn them back.
            list.push_back(a);
            list.push_back(det < 0 ? c : b);
            list.push_back(det < 0 ? b : c);
        }
    }
    if (badIndex) return im.error(std::format("mesh '{}': a layer element points outside its own values.", name));
    if (lines) im.warn(std::format("Mesh '{}': {} polygons with fewer than three corners were left out.", name, lines));
    if (vertices.empty()) {
        im.warn(std::format("Mesh '{}' has no faces: it is left out.", name));
        return Made{};
    }

    GltfSceneMesh mesh;
    mesh.name = name.empty() ? im.models[std::size_t(meshModel)].object->name : name;
    MeshData& d = mesh.data;
    for (const Vertex& v : vertices) {
        const D3 position = bake.point(p.points[v.point]);
        d.positions.insert(d.positions.end(), {to_float(position.x), to_float(position.y), to_float(position.z)});
        d.normals.insert(d.normals.end(), v.values.begin(), v.values.begin() + 3);
        if (!uvs.empty()) d.uvs.insert(d.uvs.end(), v.values.begin() + 3, v.values.begin() + 5);
        if (uvs.size() > 1) d.uvs1.insert(d.uvs1.end(), v.values.begin() + 5, v.values.begin() + 7);
        if (colors) d.colors.insert(d.colors.end(), v.values.begin() + 7, v.values.begin() + 11);
        if (useTangents) d.tangents.insert(d.tangents.end(), v.values.begin() + 11, v.values.end());
    }
    for (const auto& [slot, list] : bySlot) {
        if (list.empty()) continue;
        MeshSubmesh sub;
        sub.start = std::uint32_t(d.indices.size());
        sub.count = std::uint32_t(list.size());
        d.indices.insert(d.indices.end(), list.begin(), list.end());
        d.submeshes.push_back(sub);
        if (slotCount) mesh.materials.push_back(materials[std::size_t(slot)]);
    }

    if (skin) {
        std::size_t most = 4;
        for (auto& list : skin->weights) {
            std::stable_sort(list.begin(), list.end(), [](const auto& a, const auto& b) {
                return a.second > b.second || (a.second == b.second && a.first < b.first);
            });
            if (list.size() > 256) list.resize(256);
            most = std::max(most, list.size());
        }
        if (auto fits = check_import_limit(im.limits, ImportLimit::DecompressedBytes,
                                           std::uint64_t(most) * vertices.size() * 8, im.file, "bytes of skin weights");
            !fits.ok())
            return fits.error();
        mesh.influences = int(most);
        mesh.joints.assign(vertices.size() * most, 0);
        mesh.weights.assign(vertices.size() * most, 0.0f);
        for (std::size_t i = 0; i < vertices.size(); ++i) {
            const auto& list = skin->weights[vertices[i].point];
            for (std::size_t k = 0; k < list.size(); ++k) {
                mesh.joints[i * most + k] = list[k].first;
                mesh.weights[i * most + k] = to_float(list[k].second);
            }
        }
    }

    std::vector<MorphChannel> channels;
    if (im.options.blendShapes) {
        auto shapes = read_shapes(im, geometry, p.points.size(), vertices.size());
        if (!shapes.ok()) return shapes.error();
        std::set<std::string> names;
        std::map<std::string, int> nextName;
        std::vector<D3> delta(p.points.size()), normalDelta(p.points.size());
        for (auto& [channel, list] : *shapes) {
            for (std::size_t s = 0; s < list.size(); ++s) {
                Shape& shape = list[s];
                MeshMorphTarget target;
                target.name = unique_name(names, nextName, shape.name);
                std::fill(delta.begin(), delta.end(), D3{});
                std::fill(normalDelta.begin(), normalDelta.end(), D3{});
                for (const auto& [point, d3] : shape.positions) delta[point] = d3;
                for (const auto& [point, d3] : shape.normals) normalDelta[point] = d3;
                for (const Vertex& v : vertices) {
                    const D3 moved = bake.direction(delta[v.point]);
                    target.positions.insert(target.positions.end(),
                                            {to_float(moved.x), to_float(moved.y), to_float(moved.z)});
                }
                if (!shape.normals.empty() && normals) {
                    // The turned normal with the delta applied, minus the turned normal.
                    for (std::size_t i = 0; i < vertices.size(); ++i) {
                        const Vertex& v = vertices[i];
                        const D3 base{v.values[0], v.values[1], v.values[2]};
                        D3 change;
                        if (!(normalDelta[v.point] == D3{}))
                            change = normalized(apply(turn, sourceNormals[i] + normalDelta[v.point]), base) - base;
                        target.normals.insert(target.normals.end(),
                                              {to_float(change.x), to_float(change.y), to_float(change.z)});
                    }
                }
                target.defaultWeight = to_float(channel.weight(s, channel.percent));
                channel.targets.push_back(int(mesh.morphs.targets.size()));
                mesh.morphs.targets.push_back(std::move(target));
            }
            channels.push_back(channel);
        }
    }

    Made made;
    made.mesh = int(im.out.scene.meshes.size());
    im.out.scene.meshes.push_back(std::move(mesh));
    im.morphChannels.push_back(std::move(channels));
    if (skin) {
        made.skin = int(im.out.scene.skins.size());
        im.out.scene.skins.push_back(std::move(skin->skin));
    }
    return made;
}

// The bind pose the file records (Pose objects of type BindPose): node id -> global matrix.
std::map<std::int64_t, DMat> read_bind_pose(const Importer& im) {
    std::map<std::int64_t, DMat> out;
    for (const Object* o : im.order) {
        if (o->kind != "Pose" || o->subclass != "BindPose") continue;
        for (const Node& entry : o->node->children) {
            if (entry.name != "PoseNode") continue;
            const Node* node = entry.child("Node");
            const auto matrix = child_matrix(entry, "Matrix");
            if (node && matrix) out.emplace(node->integer(), *matrix);
        }
    }
    return out;
}

bool switched_by_a_curve(const Importer& im, const Model& m) {
    const auto links = im.sources.find(m.object->id);
    return links != im.sources.end() && std::any_of(links->second.begin(), links->second.end(), [&](const Link& l) {
               return l.property == "Visibility" && !im.connected(l.other, "AnimationCurve").empty();
           });
}

// glTF wants the joints of a skin in one tree: skins whose bones hang from several roots get a common one.
void join_skin_roots(GltfScene& scene) {
    std::vector<int> known(scene.nodes.size(), -1);  // each chain of parents is walked once
    auto root = [&](int at) {
        std::vector<int> chain;
        while (known[std::size_t(at)] < 0 && scene.nodes[std::size_t(at)].parent >= 0) {
            chain.push_back(at);
            at = scene.nodes[std::size_t(at)].parent;
        }
        const int top = known[std::size_t(at)] < 0 ? at : known[std::size_t(at)];
        for (const int n : chain) known[std::size_t(n)] = top;
        return top;
    };
    std::set<int> loose;
    for (const GltfSceneSkin& skin : scene.skins) {
        std::set<int> roots;
        for (const int j : skin.joints) roots.insert(root(j));
        if (roots.size() > 1) loose.insert(roots.begin(), roots.end());
    }
    if (loose.empty()) return;
    const int added = int(scene.nodes.size());
    GltfSceneNode top;
    top.name = "Root";
    scene.nodes.push_back(std::move(top));
    for (const int r : loose) scene.nodes[std::size_t(r)].parent = added;
}

}  // namespace

Result<void> Importer::build_meshes() {
    const std::map<std::int64_t, DMat> pose = read_bind_pose(*this);
    std::map<std::tuple<std::int64_t, std::vector<int>, std::array<double, 16>, int>, Made> made;
    std::vector<std::string> hidden;
    std::uint64_t total = 0;
    const std::size_t count = models.size();
    // A hidden node hides what is under it. It is left out, unless a curve switches it on and off (fbx_anim.cpp).
    std::vector<bool> shown(count, false);
    for (const int i : topological) {
        const Model& m = models[std::size_t(i)];
        shown[std::size_t(i)] = (m.parent < 0 || shown[std::size_t(m.parent)]) &&
                                (m.visible || (options.animations && switched_by_a_curve(*this, m)));
    }
    for (std::size_t i = 0; i < count; ++i) {
        const Model& m = models[i];
        const auto geometries = connected(m.object->id, "Geometry", "Mesh");
        if (geometries.empty()) continue;
        if (!shown[i]) {
            hidden.push_back(m.object->name);
            continue;
        }
        if (geometries.size() > 1)
            warn(std::format("Node '{}' has several meshes: the first is used.", m.object->name));
        const Object& geometry = *geometries.front();
        std::vector<int> slots;
        if (options.materials)
            for (const Object* o : connected(m.object->id, "Material")) slots.push_back(material(*o));
        const DMat geometric = DMat::trs(m.geometricT, euler_quat(m.geometricR, 0), m.geometricS);
        // A skinned mesh is baked with the matrix of its own binding, so two nodes that share it make two.
        const bool skinned = options.skins && !connected(geometry.id, "Deformer", "Skin").empty();
        const auto key = std::make_tuple(geometry.id, slots, geometric.m, skinned ? int(i) : -1);
        auto it = made.find(key);
        if (it == made.end()) {
            auto built = make_mesh(*this, geometry, int(i), slots, geometric, pose);
            if (!built.ok()) return built.error();
            if (built->mesh >= 0) {
                total += out.scene.meshes[std::size_t(built->mesh)].data.vertex_count();
                if (auto fits =
                        check_import_limit(limits, ImportLimit::Vertices, total, file, "vertices of all meshes");
                    !fits.ok())
                    return fits.error();
            }
            it = made.emplace(key, *built).first;
        }
        if (it->second.mesh < 0) continue;
        if (it->second.skin < 0) {
            out.scene.nodes[std::size_t(m.node)].mesh = it->second.mesh;
            meshNodeOf[int(i)] = m.node;
        } else {
            GltfSceneNode node;
            node.name = m.object->name + " mesh";
            node.mesh = it->second.mesh;
            node.skin = it->second.skin;
            meshNodeOf[int(i)] = int(out.scene.nodes.size());
            out.scene.nodes.push_back(std::move(node));
        }
    }
    if (!hidden.empty()) {
        std::string list;
        for (std::size_t i = 0; i < hidden.size() && i < 8; ++i) list += (i ? ", '" : "'") + hidden[i] + "'";
        warn(std::format("{} hidden meshes were left out: {}{}.", hidden.size(), list,
                         hidden.size() > 8 ? ", ..." : ""));
    }
    join_skin_roots(out.scene);
    return {};
}

}  // namespace fa::fbx
