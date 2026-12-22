// The Alembic schemas (abc_scene.h).
#include "abc_scene.h"

#include <algorithm>
#include <cmath>
#include <functional>
#include <map>
#include <optional>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/geo_cache.h"

namespace fa::abc {

namespace {

constexpr double kTimeEpsilon = 1e-5;                   // seconds
constexpr std::uint64_t kMaxSourcePathBytes = 1 << 13;  // the path an instance names its source with
// A mesh has a slot per face set and one for the faces in none.
constexpr std::size_t kMaxFaceSets = geo_cache_format::kMaxMaterials - 1;

const Property* find(const std::vector<Property>& properties, std::string_view name) {
    for (const Property& p : properties)
        if (p.name == name) return &p;
    return nullptr;
}

// What an instance stands for: the object whose content it takes, with that object's properties.
struct Content {
    Object object;
    std::vector<Property> properties;
};

struct Reader {
    Archive& archive;
    Scene scene;
    std::map<std::string, std::pair<std::string, int>> unsupported;  // kind -> first object, how many
    std::vector<std::string> ignoredAttributes;
    int subdivisions = 0;
    std::vector<std::uint64_t> open;  // the groups of the objects being walked, outermost first
    // The children of the objects a source path has gone through, by name (keyed by the object's group).
    std::map<std::uint64_t, std::map<std::string, Object, std::less<>>> listings;
    std::pair<std::string, int> missing;  // the first instance without a source, how many

    Result<std::optional<GeomParam>> geom_param(const Property& p) {
        GeomParam out;
        out.scope = meta_value(p.metadata, "geoScope");
        if (p.kind == Property::Kind::Array) {
            out.values = p;
            return std::optional<GeomParam>(std::move(out));
        }
        if (p.kind != Property::Kind::Compound) return std::optional<GeomParam>();
        auto parts = archive.properties(p);
        if (!parts.ok()) return parts.error();
        const Property* values = find(parts.value(), ".vals");
        const Property* indices = find(parts.value(), ".indices");
        if (!values || values->kind != Property::Kind::Array) return std::optional<GeomParam>();
        out.values = *values;
        if (indices && indices->kind == Property::Kind::Array) out.indices = *indices;
        if (out.scope.empty()) out.scope = meta_value(values->metadata, "geoScope");
        return std::optional<GeomParam>(std::move(out));
    }

    Result<void> mesh(const Object& object, const std::vector<Property>& properties, int node, bool subd) {
        const Property* geom = find(properties, ".geom");
        if (!geom) {
            scene.warnings.push_back("Mesh '" + object.name + "' has no geometry and was left out.");
            return {};
        }
        auto parts = archive.properties(*geom);
        if (!parts.ok()) return parts.error();
        const Property* p = find(parts.value(), "P");
        const Property* indices = find(parts.value(), ".faceIndices");
        const Property* counts = find(parts.value(), ".faceCounts");
        const auto array = [](const Property* x) { return x && x->kind == Property::Kind::Array && x->samples > 0; };
        if (!array(p) || !array(indices) || !array(counts)) {
            scene.warnings.push_back("Mesh '" + object.name + "' has no points or faces and was left out.");
            return {};
        }
        if (p->extent != 3) return archive.error("the points of '" + object.name + "' are not 3D");
        Mesh out;
        out.source = object.group.value;
        out.node = node;
        out.positions = *p;
        out.faceIndices = *indices;
        out.faceCounts = *counts;
        if (const Property* v = find(parts.value(), ".velocities"); array(v) && v->extent == 3) out.velocities = *v;
        if (const Property* n = find(parts.value(), "N")) {
            auto param = geom_param(*n);
            if (!param.ok()) return param.error();
            out.normals = std::move(param.value());
        }
        if (const Property* uv = find(parts.value(), "uv")) {
            auto param = geom_param(*uv);
            if (!param.ok()) return param.error();
            out.uvs = std::move(param.value());
        }
        if (const Property* extra = find(parts.value(), ".arbGeomParams");
            extra && extra->kind == Property::Kind::Compound) {
            auto params = archive.properties(*extra);
            if (!params.ok()) return params.error();
            for (const Property& q : params.value()) {
                auto param = geom_param(q);
                if (!param.ok()) return param.error();
                bool color = false;
                if (param.value()) {
                    const Property& values = param.value()->values;
                    std::string meaning = meta_value(values.metadata, "interpretation");
                    if (meaning.empty()) meaning = meta_value(q.metadata, "interpretation");
                    color = (meaning == "rgb" && values.extent == 3) || (meaning == "rgba" && values.extent == 4);
                }
                if (color && !out.colors)
                    out.colors = std::move(param.value());
                else if (std::find(ignoredAttributes.begin(), ignoredAttributes.end(), q.name) ==
                             ignoredAttributes.end() &&
                         ignoredAttributes.size() < 16)
                    ignoredAttributes.push_back(q.name);
            }
        }
        // Face sets are objects under the mesh. Counted before any is read: each costs a pass over its faces.
        auto children = archive.children(object);
        if (!children.ok()) return children.error();
        const auto is_face_set = [](const Object& child) {
            return meta_value(child.metadata, "schema").starts_with("AbcGeom_FaceSet");
        };
        const auto sets =
            static_cast<std::size_t>(std::count_if(children.value().begin(), children.value().end(), is_face_set));
        if (sets > kMaxFaceSets)
            return make_error(archive.file() + ": mesh '" + object.name + "' has " + std::to_string(sets) +
                                  " face sets; the most is " + std::to_string(kMaxFaceSets),
                              "Merge face sets in the program that made it.");
        for (const Object& child : children.value()) {
            if (!is_face_set(child)) continue;
            auto own = archive.properties(child);
            if (!own.ok()) return own.error();
            const Property* set = find(own.value(), ".faceset");
            if (!set) continue;
            auto inner = archive.properties(*set);
            if (!inner.ok()) return inner.error();
            const Property* faces = find(inner.value(), ".faces");
            if (array(faces)) out.faceSets.push_back({child.name, *faces});
        }
        if (subd) ++subdivisions;
        scene.nodes[static_cast<std::size_t>(node)].mesh = static_cast<int>(scene.meshes.size());
        scene.meshes.push_back(std::move(out));
        return {};
    }

    Result<void> xform(const Object& object, const std::vector<Property>& properties, int node) {
        Xform out;
        if (const Property* compound = find(properties, ".xform")) {
            auto parts = archive.properties(*compound);
            if (!parts.ok()) return parts.error();
            const Property* ops = find(parts.value(), ".ops");
            const Property* values = find(parts.value(), ".vals");
            if (const Property* inherits = find(parts.value(), ".inherits"); inherits && inherits->samples > 0)
                out.inherits = *inherits;
            if (ops && values && ops->samples > 0 && values->samples > 0) {
                auto codes = archive.ints(*ops, 0, 4096);
                if (!codes.ok()) return codes.error();
                static constexpr int kChannels[] = {3, 3, 4, 16, 1, 1, 1};
                for (std::int64_t code : codes.value()) {
                    const auto type = static_cast<int>((code & 0xff) >> 4);
                    if (type > 6) return archive.error("'" + object.name + "' has a transform operation not known");
                    out.ops.push_back({type, kChannels[type]});
                    out.channels += kChannels[type];
                }
                out.values = *values;
            }
        }
        scene.nodes[static_cast<std::size_t>(node)].xform = static_cast<int>(scene.xforms.size());
        scene.xforms.push_back(std::move(out));
        return {};
    }

    // The object at `path` ("/a/b", from the top), nothing when the file has no such object. A path may go through an
    // instance, whose children are its source's.
    Result<std::optional<Object>> object_at(std::string_view path, int hops) {
        Object current = archive.top();
        int depth = 0;
        for (std::size_t from = 0; from < path.size();) {
            std::size_t to = path.find('/', from);
            if (to == std::string_view::npos) to = path.size();
            const std::string_view name = path.substr(from, to - from);
            from = to + 1;
            if (name.empty()) continue;
            if (++depth > Archive::kMaxDepth) return std::optional<Object>();
            if (meta_value(current.metadata, "isInstance") == "1") {
                auto properties = archive.properties(current);
                if (!properties.ok()) return properties.error();
                auto content = content_of(current, std::move(properties.value()), hops);
                if (!content.ok()) return content.error();
                if (!content.value()) return std::optional<Object>();
                current = std::move(content.value()->object);
            }
            auto [listing, added] = listings.try_emplace(current.group.value);
            if (added) {
                auto children = archive.children(current);
                if (!children.ok()) return children.error();
                for (Object& child : children.value()) {
                    std::string key = child.name;
                    listing->second.emplace(std::move(key), std::move(child));
                }
            }
            const auto found = listing->second.find(name);
            if (found == listing->second.end()) return std::optional<Object>();
            current = found->second;
        }
        if (depth == 0) return std::optional<Object>();
        return std::optional<Object>(std::move(current));
    }

    // Follows the ".instanceSource" of an object (and of the instances that leads to) to the object that has the content.
    // Nothing when a source is not in the file. `hops`: how many instances have been followed to get here.
    Result<std::optional<Content>> content_of(Object object, std::vector<Property> properties, int hops) {
        while (const Property* link = find(properties, ".instanceSource")) {
            if (++hops > Archive::kMaxDepth)
                return archive.error("the source of the instance '" + object.name +
                                     "' is an instance that leads back to it (a cycle)");
            if (link->kind == Property::Kind::Compound || link->pod != Pod::String || link->samples == 0)
                return std::optional<Content>();
            auto path = archive.text(*link, 0, kMaxSourcePathBytes);
            if (!path.ok()) return path.error();
            auto found = object_at(path.value(), hops);
            if (!found.ok()) return found.error();
            if (!found.value()) return std::optional<Content>();
            object = std::move(*found.value());
            auto next = archive.properties(object);
            if (!next.ok()) return next.error();
            properties = std::move(next.value());
        }
        return std::optional<Content>(Content{std::move(object), std::move(properties)});
    }

    std::string path_of(int node, const std::string& name) const {
        std::string out = name;
        for (int p = node; p >= 0 && out.size() <= 1024; p = scene.nodes[static_cast<std::size_t>(p)].parent)
            out = scene.nodes[static_cast<std::size_t>(p)].name + "/" + out;
        return out;
    }

    // The source path an instance names, for a message.
    std::string source_of(const std::vector<Property>& properties) {
        const Property* link = find(properties, ".instanceSource");
        if (!link || link->pod != Pod::String || link->samples == 0) return {};
        auto path = archive.text(*link, 0, kMaxSourcePathBytes);
        return path.ok() ? path.value().substr(0, 256) : std::string();
    }

    Result<void> walk(const Object& parent, int parentNode, int depth) {
        if (depth > Archive::kMaxDepth)
            return archive.error("objects nested more than " + std::to_string(Archive::kMaxDepth) +
                                 " deep (does the file repeat itself?)");
        auto children = archive.children(parent);
        if (!children.ok()) return children.error();
        open.push_back(parent.group.value);
        for (const Object& child : children.value()) {
            if (meta_value(child.metadata, "schema").starts_with("AbcGeom_FaceSet")) continue;  // read with its mesh
            auto own = archive.properties(child);
            if (!own.ok()) return own.error();
            Object object = child;  // whose content the node takes
            std::vector<Property> properties = std::move(own.value());
            if (find(properties, ".instanceSource")) {
                // An instance: its source's content, again, under this object's name and parent. Every object and
                // property of it is read (and counted against the node limit) once more.
                auto content = content_of(child, properties, 0);
                if (!content.ok()) return content.error();
                if (!content.value()) {
                    if (missing.second++ == 0)
                        missing.first =
                            "'" + path_of(parentNode, child.name) + "', an instance of '" + source_of(properties) + "'";
                    continue;
                }
                object = std::move(content.value()->object);
                properties = std::move(content.value()->properties);
                if (std::find(open.begin(), open.end(), object.group.value) != open.end())
                    return archive.error("'" + path_of(parentNode, child.name) +
                                         "' is an instance of an object that contains it (a cycle)");
            }
            const std::string schema = meta_value(object.metadata, "schema");
            if (schema.starts_with("AbcGeom_FaceSet")) continue;
            Node node;
            node.name = child.name;
            node.parent = parentNode;
            if (const Property* visible = find(properties, "visible");
                visible && visible->kind == Property::Kind::Scalar && visible->samples > 0)
                node.visibility = *visible;
            const auto index = static_cast<int>(scene.nodes.size());
            scene.nodes.push_back(std::move(node));

            if (schema.starts_with("AbcGeom_Xform")) {
                if (auto ok = xform(object, properties, index); !ok.ok()) return ok.error();
            } else if (schema.starts_with("AbcGeom_PolyMesh") || schema.starts_with("AbcGeom_SubD")) {
                const bool subd = schema.starts_with("AbcGeom_SubD");
                if (auto ok = mesh(object, properties, index, subd); !ok.ok()) return ok.error();
            } else if (!schema.empty()) {
                std::string kind = schema;
                if (schema.starts_with("AbcGeom_Curve"))
                    kind = "curves";
                else if (schema.starts_with("AbcGeom_Points"))
                    kind = "points";
                else if (schema.starts_with("AbcGeom_NuPatch"))
                    kind = "NURBS surfaces";
                else if (schema.starts_with("AbcGeom_Camera"))
                    kind = "cameras";
                else if (schema.starts_with("AbcGeom_Light"))
                    kind = "lights";
                else if (schema.starts_with("AbcMaterial"))
                    kind = "materials";
                auto& entry = unsupported[kind];
                if (entry.second++ == 0) entry.first = child.name;
            }
            if (auto ok = walk(object, index, depth + 1); !ok.ok()) return ok.error();
        }
        open.pop_back();
        return {};
    }
};

Matrix rotation(double x, double y, double z, double degrees) {
    Matrix out = identity_matrix();
    const double length = std::sqrt(x * x + y * y + z * z);
    if (!(length > 0.0)) return out;
    x /= length;
    y /= length;
    z /= length;
    double s = 0.0, c = 1.0;
    det::f64::sin_cos(degrees * (3.14159265358979323846 / 180.0), s, c);
    const double t = 1.0 - c;
    out[0] = t * x * x + c;
    out[1] = t * x * y + s * z;
    out[2] = t * x * z - s * y;
    out[4] = t * x * y - s * z;
    out[5] = t * y * y + c;
    out[6] = t * y * z + s * x;
    out[8] = t * x * z + s * y;
    out[9] = t * y * z - s * x;
    out[10] = t * z * z + c;
    return out;
}

}  // namespace

Result<Scene> read_scene(Archive& archive) {
    Reader reader{archive, {}, {}, {}, 0, {}, {}, {}};
    if (auto ok = reader.walk(archive.top(), -1, 1); !ok.ok()) return ok.error();
    Scene& scene = reader.scene;
    if (reader.subdivisions > 0)
        scene.warnings.push_back(std::to_string(reader.subdivisions) +
                                 " subdivision surface(s) were imported as their control cage, not subdivided.");
    for (const auto& [kind, what] : reader.unsupported)
        scene.warnings.push_back("Not imported: " + std::to_string(what.second) + " object(s) of " + kind +
                                 " (the first is '" + what.first + "').");
    if (reader.missing.second > 0)
        scene.warnings.push_back(std::to_string(reader.missing.second) +
                                 " instance(s) whose source is not in the file were left out (the first is " +
                                 reader.missing.first + ").");
    if (!reader.ignoredAttributes.empty()) {
        std::string names;
        for (const std::string& n : reader.ignoredAttributes) names += (names.empty() ? "'" : ", '") + n + "'";
        scene.warnings.push_back("Mesh attributes not imported (only the first colour set is): " + names + ".");
    }
    return std::move(scene);
}

SampleAt sample_at(const Archive& archive, const Property& property, double time) {
    SampleAt out;
    if (property.samples <= 1) return out;
    const TimeSampling& sampling = archive.samplings()[property.timeSampling];
    // The last sample at or before `time`: the times never go back.
    std::uint64_t low = 0, high = property.samples - 1;
    while (low < high) {
        const std::uint64_t mid = low + (high - low + 1) / 2;
        if (sampling.time(mid) <= time + kTimeEpsilon)
            low = mid;
        else
            high = mid - 1;
    }
    out.first = out.second = low;
    if (low + 1 >= property.samples) return out;
    const double a = sampling.time(low), b = sampling.time(low + 1);
    if (!(time > a + kTimeEpsilon) || !(b > a)) return out;
    out.second = low + 1;
    out.alpha = std::clamp((time - a) / (b - a), 0.0, 1.0);
    if (time >= b - kTimeEpsilon) {
        out.first = out.second;
        out.alpha = 0.0;
    }
    return out;
}

Matrix identity_matrix() { return {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1}; }

Matrix multiply(const Matrix& a, const Matrix& b) {
    Matrix out{};
    for (std::size_t column = 0; column < 4; ++column)
        for (std::size_t row = 0; row < 4; ++row) {
            double sum = 0.0;
            for (std::size_t k = 0; k < 4; ++k) sum += a[k * 4 + row] * b[column * 4 + k];
            out[column * 4 + row] = sum;
        }
    return out;
}

Result<Matrix> local_matrix(Archive& archive, const Xform& xform, double time, bool& inherits) {
    inherits = true;
    if (xform.inherits) {
        const SampleAt at = sample_at(archive, *xform.inherits, time);
        auto value = archive.ints(*xform.inherits, at.first, 1);
        if (!value.ok()) return value.error();
        if (!value.value().empty()) inherits = value.value().front() != 0;
    }
    Matrix out = identity_matrix();
    if (!xform.values || xform.ops.empty()) return out;
    const SampleAt at = sample_at(archive, *xform.values, time);
    const auto total = static_cast<std::uint64_t>(xform.channels);
    auto read = archive.doubles(*xform.values, at.first, total);
    if (!read.ok()) return read.error();
    std::vector<double> v = std::move(read.value());
    if (v.size() != total) return archive.error("a transform with a number of values that does not fit its operations");
    if (at.alpha > 0.0) {
        auto next = archive.doubles(*xform.values, at.second, total);
        if (!next.ok()) return next.error();
        if (next.value().size() == v.size())
            for (std::size_t i = 0; i < v.size(); ++i) v[i] += (next.value()[i] - v[i]) * at.alpha;
    }
    for (double d : v)
        if (!(std::fabs(d) <= 1e12)) return archive.error("a transform with a value that is not a usable number");

    std::size_t k = 0;
    for (const XformOp& op : xform.ops) {
        Matrix m = identity_matrix();
        switch (op.type) {
            case 0:
                m[0] = v[k];
                m[5] = v[k + 1];
                m[10] = v[k + 2];
                break;
            case 1:
                m[12] = v[k];
                m[13] = v[k + 1];
                m[14] = v[k + 2];
                break;
            case 2: m = rotation(v[k], v[k + 1], v[k + 2], v[k + 3]); break;
            // The file's 4x4 is row-major for row vectors: the same numbers as a column-major one for column vectors.
            case 3:
                for (std::size_t i = 0; i < 16; ++i) m[i] = v[k + i];
                break;
            case 4: m = rotation(1, 0, 0, v[k]); break;
            case 5: m = rotation(0, 1, 0, v[k]); break;
            default: m = rotation(0, 0, 1, v[k]); break;
        }
        k += static_cast<std::size_t>(op.channels);
        out = multiply(out, m);  // the first operation is the outermost
    }
    return out;
}

Result<int> visibility_at(Archive& archive, const Property& property, double time) {
    const SampleAt at = sample_at(archive, property, time);
    auto value = archive.ints(property, at.first, 1);
    if (!value.ok()) return value.error();
    if (value.value().empty()) return -1;
    return value.value().front() == 0 ? 0 : value.value().front() > 0 ? 1 : -1;
}

}  // namespace fa::abc
