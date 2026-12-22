// Objects, connections, properties, the node tree and its transforms, axes and units, cameras and lights (fbx_scene.h).
//
// THE TRANSFORM of a node, from its properties (the formula of Autodesk's SDK documentation):
//   local = T * Roff * Rp * Rpre * R * Rpost^-1 * Rp^-1 * Soff * Sp * S * Sp^-1
// R applies the three angles of Lcl Rotation in the order of RotationOrder; Rpre and Rpost are always XYZ; all three
// count only when RotationActive is set. The linear part is Rpre R Rpost^-1 S, so every node is exactly a translation, a
// rotation and a scale: nothing is lost to a matrix decomposition. The Geometric* transform moves the node's own mesh
// and not its children.
#include <algorithm>
#include <cmath>
#include <format>
#include <tuple>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fbx_scene.h"

namespace fa::fbx {

namespace {

constexpr double kDeg = 3.141592653589793 / 180.0;

DQuat axis_quat(int axis, double degrees) {
    double s = 0, c = 1;
    det::f64::sin_cos(std::fmod(degrees, 720.0) * kDeg * 0.5, s, c);
    return {axis == 0 ? s : 0, axis == 1 ? s : 0, axis == 2 ? s : 0, c};
}

bool finite(D3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

bool uniform(D3 s) { return std::fabs(s.x - s.y) <= 1e-5 && std::fabs(s.x - s.z) <= 1e-5; }

}  // namespace

DQuat euler_quat(D3 degrees, int order) {
    const DQuat x = axis_quat(0, degrees.x), y = axis_quat(1, degrees.y), z = axis_quat(2, degrees.z);
    switch (order) {
        case 1: return y * z * x;   // XZY: X first
        case 2: return x * z * y;   // YZX
        case 3: return z * x * y;   // YXZ
        case 4: return y * x * z;   // ZXY
        case 5: return x * y * z;   // ZYX
        default: return z * y * x;  // XYZ
    }
}

// ---- DMat ------------------------------------------------------------------------------------------------------

DMat DMat::trs(D3 t, const DQuat& r, D3 s) {
    DMat o;
    const D3 columns[3] = {r.rotate({1, 0, 0}) * s.x, r.rotate({0, 1, 0}) * s.y, r.rotate({0, 0, 1}) * s.z};
    for (int c = 0; c < 3; ++c)
        for (int k = 0; k < 3; ++k) o.m[std::size_t(c * 4 + k)] = columns[c][k];
    o.m[12] = t.x;
    o.m[13] = t.y;
    o.m[14] = t.z;
    return o;
}

DMat DMat::operator*(const DMat& o) const {
    DMat r;
    for (int c = 0; c < 4; ++c)
        for (int row = 0; row < 4; ++row) {
            double sum = 0;
            for (int k = 0; k < 4; ++k) sum += m[std::size_t(k * 4 + row)] * o.m[std::size_t(c * 4 + k)];
            r.m[std::size_t(c * 4 + row)] = sum;
        }
    return r;
}

D3 DMat::point(D3 p) const {
    const D3 d = direction(p);
    return {d.x + m[12], d.y + m[13], d.z + m[14]};
}

D3 DMat::direction(D3 v) const {
    return {m[0] * v.x + m[4] * v.y + m[8] * v.z, m[1] * v.x + m[5] * v.y + m[9] * v.z,
            m[2] * v.x + m[6] * v.y + m[10] * v.z};
}

std::array<double, 9> DMat::normal_matrix(double& det) const {
    // Cofactors of the upper 3x3, column-major: cof[c * 3 + r].
    auto a = [&](int row, int column) { return m[std::size_t(column * 4 + row)]; };
    std::array<double, 9> cof{};
    for (int row = 0; row < 3; ++row)
        for (int column = 0; column < 3; ++column) {
            const int r1 = (row + 1) % 3, r2 = (row + 2) % 3, c1 = (column + 1) % 3, c2 = (column + 2) % 3;
            cof[std::size_t(column * 3 + row)] = a(r1, c1) * a(r2, c2) - a(r1, c2) * a(r2, c1);
        }
    det = a(0, 0) * cof[0] + a(0, 1) * cof[3] + a(0, 2) * cof[6];
    // The inverse transpose is cof / det; only the sign of det matters for a direction that is normalised again.
    if (det < 0)
        for (double& v : cof) v = -v;
    return cof;
}

bool DMat::inverse(DMat& out) const {
    double det = 0;
    std::array<double, 9> cof = normal_matrix(det);
    if (!std::isfinite(det) || std::fabs(det) < 1e-30) return false;
    const double scale = 1.0 / std::fabs(det);  // cof already carries the sign of det
    out = DMat{};
    for (int row = 0; row < 3; ++row)
        for (int column = 0; column < 3; ++column)
            out.m[std::size_t(column * 4 + row)] = cof[std::size_t(row * 3 + column)] * scale;
    const D3 t = out.direction({m[12], m[13], m[14]});
    out.m[12] = -t.x;
    out.m[13] = -t.y;
    out.m[14] = -t.z;
    return true;
}

double DMat::distance(const DMat& o) const {
    double worst = 0;
    for (std::size_t i = 0; i < 16; ++i) worst = std::max(worst, std::fabs(m[i] - o.m[i]));
    return worst;
}

// ---- values ----------------------------------------------------------------------------------------------------

const Value* child_array(const Node& node, std::string_view name) {
    const Node* c = node.child(name);
    if (!c || c->values.empty()) return nullptr;
    const Value& v = c->values[0];
    return v.kind == Value::Kind::Ints || v.kind == Value::Kind::Reals ? &v : nullptr;
}

bool read_ints(const Value* v, std::vector<std::int64_t>& out) {
    out.clear();
    if (!v) return true;
    if (v->reals.empty()) {
        out = v->ints;
        return true;
    }
    return false;
}

bool read_doubles(const Value* v, std::vector<double>& out) {
    out.clear();
    if (!v) return true;
    out.resize(array_size(v));
    for (std::size_t i = 0; i < out.size(); ++i) {
        out[i] = array_number(*v, i);
        if (!std::isfinite(out[i]) || std::fabs(out[i]) > 1e30) return false;
    }
    return true;
}

std::optional<DMat> child_matrix(const Node& node, std::string_view name) {
    std::vector<double> v;
    if (!read_doubles(child_array(node, name), v) || v.size() != 16) return std::nullopt;
    DMat out;
    std::copy(v.begin(), v.end(), out.m.begin());
    return out;
}

float to_float(double v) { return std::isfinite(v) && std::fabs(v) < 1e30 ? float(v) : 0.0f; }

// ---- Model -----------------------------------------------------------------------------------------------------

DQuat Model::rotation_at(D3 lclR) const {
    if (!rotationActive) return euler_quat(lclR, 0);
    return euler_quat(preRotation, 0) * euler_quat(lclR, rotationOrder) * euler_quat(postRotation, 0).conjugate();
}

D3 Model::translation_at(D3 lclT, D3 lclR, D3 lclS) const {
    const D3 inner = scalingOffset + scalingPivot - lclS * scalingPivot - rotationPivot;
    return lclT + rotationOffset + rotationPivot + rotation_at(lclR).rotate(inner);
}

bool Model::translation_is_independent() const { return scalingPivot == D3{} && scalingOffset == rotationPivot; }

double MorphChannel::weight(std::size_t at, double deformPercent) const {
    // Full weights ascending, with the base shape at 0: linear between neighbours, the first and last segments go on.
    const std::size_t n = fullWeights.size();
    std::size_t segment = 0;  // between fullWeights[segment - 1] (0 for the base) and fullWeights[segment]
    while (segment + 1 < n && deformPercent > fullWeights[segment]) ++segment;
    const double low = segment ? fullWeights[segment - 1] : 0.0, high = fullWeights[segment];
    const double f = high > low ? (deformPercent - low) / (high - low) : deformPercent / 100.0;
    if (at == segment) return f;
    if (segment && at == segment - 1) return 1.0 - f;
    return 0.0;
}

// ---- Importer: the objects ----------------------------------------------------------------------------------------

Error Importer::error(const std::string& what, const std::string& hint) const {
    return make_error(std::format("'{}': {}", file, what), hint);
}

namespace {

const Node* find_p(const Node* properties, std::string_view name) {
    if (!properties) return nullptr;
    for (const Node& p : properties->children)
        if (p.name == "P" && p.text(0) == name) return &p;
    return nullptr;
}

}  // namespace

const Node* Importer::property(const Object& object, std::string_view name) const {
    if (const Node* p = find_p(object.node->child("Properties70"), name)) return p;
    if (auto it = templates.find(object.kind); it != templates.end())
        for (const Node* t : it->second)
            if (const Node* p = find_p(t, name)) return p;
    return nullptr;
}

double Importer::number(const Object& object, std::string_view name, double fallback) const {
    const Node* p = property(object, name);
    const double v = p ? p->number(4, fallback) : fallback;
    return std::isfinite(v) && std::fabs(v) < 1e30 ? v : fallback;
}

D3 Importer::vector(const Object& object, std::string_view name, D3 fallback) const {
    const Node* p = property(object, name);
    if (!p) return fallback;
    const D3 v{p->number(4, fallback.x), p->number(5, fallback.y), p->number(6, fallback.z)};
    return finite(v) && std::fabs(v.x) < 1e30 && std::fabs(v.y) < 1e30 && std::fabs(v.z) < 1e30 ? v : fallback;
}

std::string Importer::string(const Object& object, std::string_view name) const {
    const Node* p = property(object, name);
    return p ? p->text(4) : std::string();
}

const Object* Importer::find(std::int64_t id) const {
    const auto it = objects.find(id);
    return it == objects.end() ? nullptr : &it->second;
}

std::vector<const Object*> Importer::connected(std::int64_t id, std::string_view kind,
                                               std::string_view subclass) const {
    std::vector<const Object*> out_;
    if (auto it = sources.find(id); it != sources.end())
        for (const Link& l : it->second) {
            const Object* o = find(l.other);
            if (o && o->kind == kind && (subclass.empty() || o->subclass == subclass)) out_.push_back(o);
        }
    return out_;
}

namespace {

// Strings of the file end up in messages and JSON: cut at a NUL, and bytes that are not UTF-8 (an old ANSI export)
// become '_'.
std::string readable(std::string text) {
    if (const std::size_t cut = text.find('\0'); cut != std::string::npos) text.resize(cut);
    if (!is_valid_utf8(text))
        for (char& c : text)
            if (static_cast<unsigned char>(c) >= 0x80) c = '_';
    return text;
}

}  // namespace

Result<void> Importer::read_objects() {
    const Node* list = doc.root.child("Objects");
    if (!list) return error("the file holds no objects (there is no Objects record).");
    if (auto fits = check_import_limit(limits, ImportLimit::Nodes, list->children.size(), file, "FBX objects");
        !fits.ok())
        return fits.error();
    for (const Node& n : list->children) {
        if (n.values.empty() || n.values[0].kind != Value::Kind::Int) continue;  // not an object
        Object o;
        o.id = n.values[0].i;
        o.kind = n.name;
        o.name = n.text(1);
        if (doc.binary) {
            if (const std::size_t cut = o.name.find('\0'); cut != std::string::npos) o.name.resize(cut);
        } else if (const std::size_t cut = o.name.find("::"); cut != std::string::npos) {
            o.name.erase(0, cut + 2);
        }
        o.name = readable(o.name);
        o.subclass = readable(n.text(2));
        o.node = &n;
        const std::int64_t id = o.id;
        if (id == 0) continue;  // 0 is the root of the connections
        const auto [it, added] = objects.emplace(id, std::move(o));
        if (added)
            order.push_back(&it->second);
        else
            warn(std::format("Two objects have the id {}: the second is ignored.", id));
    }

    std::size_t missing = 0;
    std::set<std::tuple<std::int64_t, std::int64_t, std::string>> connected_;  // a connection said twice counts once
    if (const Node* connections = doc.root.child("Connections"))
        for (const Node& c : connections->children) {
            if (c.name != "C" || c.values.size() < 3) continue;
            const std::string& type = c.text(0);
            if (type != "OO" && type != "OP") continue;
            const std::int64_t from = c.integer(1), to = c.integer(2);
            if (!find(from) || (to != 0 && !find(to))) {
                ++missing;
                continue;
            }
            const std::string property_ = type == "OP" ? readable(c.text(3)) : std::string();
            if (!connected_.insert({from, to, property_}).second) continue;
            sources[to].push_back({from, property_});
            targets[from].push_back({to, property_});
        }
    if (missing) warn(std::format("{} connections name an object that is not in the file: they are ignored.", missing));

    if (const Node* definitions = doc.root.child("Definitions"))
        for (const Node& type : definitions->children) {
            if (type.name != "ObjectType") continue;
            for (const Node& t : type.children)
                if (t.name == "PropertyTemplate")
                    if (const Node* p = t.child("Properties70")) templates[type.text(0)].push_back(p);
        }

    std::map<std::string, int> unsupported;
    for (const Object* o : order) {
        if (o->kind == "Constraint")
            ++unsupported["constraints"];
        else if (o->kind == "Geometry" && o->subclass != "Mesh" && o->subclass != "Shape")
            ++unsupported["curves, NURBS and patches (" + (o->subclass.empty() ? o->kind : o->subclass) + ")"];
        else if (o->kind == "Cache" || (o->kind == "Deformer" && o->subclass == "VertexCacheDeformer"))
            ++unsupported["external vertex caches"];
    }
    for (const auto& [what, count] : unsupported)
        warn(std::format("Not imported: {} {} (the rest of the file is). Bake or convert them to meshes before "
                         "exporting.",
                         count, what));
    return {};
}

// ---- Importer: the node tree --------------------------------------------------------------------------------------

Result<void> Importer::read_models() {
    for (const Object* o : order)
        if (o->kind == "Model") {
            modelOf[o->id] = int(models.size());
            models.push_back({});
            models.back().object = o;
        }
    for (std::size_t i = 0; i < models.size(); ++i) {
        Model& m = models[i];
        const Object& o = *m.object;
        if (auto it = targets.find(o.id); it != targets.end())
            for (const Link& l : it->second) {
                if (!l.property.empty()) continue;
                const auto parent = modelOf.find(l.other);
                if (parent == modelOf.end()) continue;
                if (m.parent < 0)
                    m.parent = parent->second;
                else if (m.parent != parent->second)
                    warn(std::format("Node '{}' is connected to two parents: the first is used.", o.name));
            }
        m.t = vector(o, "Lcl Translation", {});
        m.r = vector(o, "Lcl Rotation", {});
        m.s = vector(o, "Lcl Scaling", {1, 1, 1});
        m.preRotation = vector(o, "PreRotation", {});
        m.postRotation = vector(o, "PostRotation", {});
        m.rotationOffset = vector(o, "RotationOffset", {});
        m.rotationPivot = vector(o, "RotationPivot", {});
        m.scalingOffset = vector(o, "ScalingOffset", {});
        m.scalingPivot = vector(o, "ScalingPivot", {});
        const double rotationOrder = number(o, "RotationOrder", 0);
        m.rotationOrder = rotationOrder >= 0 && rotationOrder <= 6 ? int(rotationOrder) : 0;
        // With RotationSpaceForLimitOnly the pre/post rotations and the order only frame the rotation limits.
        m.rotationActive = number(o, "RotationActive", 0) != 0 && number(o, "RotationSpaceForLimitOnly", 0) == 0;
        if (m.rotationActive && m.rotationOrder == 6)
            warn(std::format("Node '{}' uses the spherical rotation order: it is read as XYZ.", o.name));
        const double inherit = number(o, "InheritType", 0);
        m.inheritType = inherit == 0 ? 0 : inherit == 2 ? 2 : 1;
        m.geometricT = vector(o, "GeometricTranslation", {});
        m.geometricR = vector(o, "GeometricRotation", {});
        m.geometricS = vector(o, "GeometricScaling", {1, 1, 1});
        m.visible = number(o, "Visibility", 1) > 0;
    }

    // Parents before children, and no cycles.
    std::vector<int> state(models.size(), 0);
    for (std::size_t i = 0; i < models.size(); ++i) {
        std::vector<int> chain;
        int at = int(i);
        while (at >= 0 && state[std::size_t(at)] == 0) {
            state[std::size_t(at)] = 1;
            chain.push_back(at);
            at = models[std::size_t(at)].parent;
        }
        if (at >= 0 && state[std::size_t(at)] == 1)
            return error(std::format("the connections of node '{}' form a cycle (it is its own ancestor).",
                                     models[std::size_t(at)].object->name));
        for (std::size_t k = chain.size(); k-- > 0;) {
            state[std::size_t(chain[k])] = 2;
            topological.push_back(chain[k]);
        }
    }

    std::vector<bool> stretched(models.size(), false);  // a non-uniform scale on the node or above it
    for (const int i : topological) {
        Model& m = models[std::size_t(i)];
        if (m.parent >= 0) {
            const Model& p = models[std::size_t(m.parent)];
            const D3 parentScale = p.scale_at(p.s);
            if (m.inheritType == 2) {  // Rrs: the parent's own scale does not reach this node's size
                if (uniform(parentScale) && parentScale.x != 0)
                    m.inheritScale = parentScale.x;
                else
                    warn(std::format("Node '{}' ignores its parent's scale (InheritType Rrs) and that scale is not "
                                     "uniform: it cannot be written to glTF, so the node inherits it.",
                                     m.object->name));
            }
            if (m.inheritType == 0 && stretched[std::size_t(m.parent)] && !(m.rotation_at(m.r).w > 0.999999))
                warn(std::format("Node '{}' is rotated under a non-uniform scale with InheritType RrSs: glTF applies "
                                 "the parent's scale after the rotation, so its shape differs.",
                                 m.object->name));
        }
        stretched[std::size_t(i)] = !uniform(m.s) || (m.parent >= 0 && stretched[std::size_t(m.parent)]);
    }

    restGlobal.resize(models.size());
    for (const int i : topological) {
        const Model& m = models[std::size_t(i)];
        const DMat local = DMat::trs(m.translation_at(m.t, m.r, m.s), m.rotation_at(m.r), m.scale_at(m.s));
        restGlobal[std::size_t(i)] = m.parent >= 0 ? restGlobal[std::size_t(m.parent)] * local : local;
    }

    for (Model& m : models) {
        GltfSceneNode node;
        node.name = m.object->name;
        node.parent = m.parent;
        node.translation = m.translation_at(m.t, m.r, m.s).vec3();
        node.rotation = m.rotation_at(m.r).quat();
        node.scale = m.scale_at(m.s).vec3();
        m.node = int(out.scene.nodes.size());
        out.scene.nodes.push_back(std::move(node));
    }
    return {};
}

namespace {

// ---- cameras and lights --------------------------------------------------------------------------------------------

// The nodes that move in some clip: themselves or a node above them.
std::vector<bool> moving_models(const Importer& im) {
    std::vector<bool> out(im.models.size(), false);
    for (const int i : im.topological) {
        const Model& m = im.models[std::size_t(i)];
        bool moves = m.parent >= 0 && out[std::size_t(m.parent)];
        if (const auto links = im.sources.find(m.object->id); links != im.sources.end())
            for (const Link& l : links->second) {
                if (l.property != "Lcl Translation" && l.property != "Lcl Rotation" && l.property != "Lcl Scaling")
                    continue;
                moves = moves || !im.connected(l.other, "AnimationCurve").empty();
            }
        out[std::size_t(i)] = moves;
    }
    return out;
}

void read_cameras_and_lights(Importer& im) {
    constexpr double kRadians = kDeg;
    const std::vector<bool> moving = im.options.animations ? moving_models(im) : std::vector<bool>();
    for (std::size_t index = 0; index < im.models.size(); ++index) {
        const Model& m = im.models[index];
        const Object& model = *m.object;
        if (model.subclass != "Camera" && model.subclass != "Light") continue;
        const auto attributes = im.connected(model.id, "NodeAttribute");
        const Object& a = attributes.empty() ? model : *attributes.front();
        if (!moving.empty() && moving[index] &&
            ((model.subclass == "Camera" && im.options.cameras) || (model.subclass == "Light" && im.options.lights)))
            im.warn(std::format("{} '{}' is animated (itself or a node above it): the prefab places it where it is at "
                                "rest and does not move it.",
                                model.subclass, model.name));
        if (model.subclass == "Camera" && im.options.cameras) {
            GltfSceneCamera c;
            c.name = model.name;
            const double near_ = im.number(a, "NearPlane", 10.0), far_ = im.number(a, "FarPlane", 4000.0);
            c.znear = to_float(near_ > 0 ? near_ : 10.0);
            c.zfar = to_float(far_ > near_ ? far_ : 0.0);
            const double width = im.number(a, "AspectWidth", 0), height = im.number(a, "AspectHeight", 0);
            double aspect = width > 0 && height > 0 ? width / height : im.number(a, "FilmAspectRatio", 0);
            const bool ownAspect = aspect > 0 && aspect < 100;
            if (!ownAspect) aspect = 16.0 / 9.0;
            if (im.number(a, "CameraProjectionType", 0) == 1) {
                c.orthographic = true;
                const double zoom = im.number(a, "OrthoZoom", 1.0);
                c.ymag = to_float(zoom > 0 ? zoom : 1.0);
                c.xmag = to_float((zoom > 0 ? zoom : 1.0) * aspect);
                im.warn(std::format("Camera '{}' is orthographic: its size is taken from OrthoZoom, check it.",
                                    model.name));
                if (c.zfar <= c.znear) c.zfar = c.znear + 10000.0f;
            } else {
                // ApertureMode 0 = both angles, 1 = horizontal, 2 = vertical (the default), 3 = focal length (mm,
                // with the film's height in inches). FieldOfView is the horizontal angle except in mode 2.
                const double mode = im.number(a, "ApertureMode", 2);
                const double fovY = im.number(a, "FieldOfViewY", 0), fov = im.number(a, "FieldOfView", 40.0);
                const double focal = im.number(a, "FocalLength", 0), film = im.number(a, "FilmHeight", 0);
                double vertical = 0;
                if (mode == 3 && focal > 0 && film > 0)
                    vertical = 2.0 * det::f64::atan2(film * 25.4, 2.0 * focal);
                else if (mode == 0 && fovY > 0)
                    vertical = fovY * kRadians;
                else if (mode == 2)
                    vertical = fov * kRadians;
                else
                    vertical =
                        2.0 * det::f64::atan2(det::f64::tan(std::clamp(fov, 1.0, 179.0) * kRadians * 0.5), aspect);
                c.yfov = to_float(std::clamp(vertical, 0.01, 3.1));
                if (ownAspect) c.aspectRatio = to_float(aspect);
            }
            im.out.scene.nodes[std::size_t(m.node)].camera = int(im.out.scene.cameras.size());
            im.out.scene.cameras.push_back(std::move(c));
        }
        if (model.subclass == "Light" && im.options.lights) {
            GltfSceneLight l;
            l.name = model.name;
            const double type = im.number(a, "LightType", 0);
            l.type = type == 1 ? GltfLightType::Directional : type == 2 ? GltfLightType::Spot : GltfLightType::Point;
            if (type > 2)
                im.warn(std::format("Light '{}' is an area or volume light: it becomes a point light.", model.name));
            const D3 color = im.vector(a, "Color", {1, 1, 1});
            l.color = {to_float(std::clamp(color.x, 0.0, 1.0)), to_float(std::clamp(color.y, 0.0, 1.0)),
                       to_float(std::clamp(color.z, 0.0, 1.0)), 1.0f};
            l.intensity = to_float(std::clamp(im.number(a, "Intensity", 100.0) / 100.0, 0.0, 1e6));
            if (im.number(a, "EnableFarAttenuation", 0) != 0)
                l.range = to_float(std::max(0.0, im.number(a, "FarAttenuationEnd", 0)));
            if (l.type == GltfLightType::Spot) {
                // FBX gives full cone angles in degrees.
                // ("Cone angle" and "HotSpot" are the names older files use.)
                const double outer =
                    std::clamp(im.number(a, "OuterAngle", im.number(a, "Cone angle", 45.0)), 1.0, 179.0);
                const double inner =
                    std::clamp(im.number(a, "InnerAngle", im.number(a, "HotSpot", 0.0)), 0.0, outer - 0.5);
                l.outerCone = to_float(outer * 0.5 * kRadians);
                l.innerCone = to_float(inner * 0.5 * kRadians);
            }
            im.out.scene.nodes[std::size_t(m.node)].light = int(im.out.scene.lights.size());
            im.out.scene.lights.push_back(std::move(l));
        }
    }
}

// ---- conventions -----------------------------------------------------------------------------------------------

GltfAxis signed_axis(int axis, bool negative) { return GltfAxis(axis * 2 + (negative ? 1 : 0)); }

const char* axis_text(GltfAxis a) {
    constexpr const char* kNames[] = {"x", "-x", "y", "-y", "z", "-z"};
    return kNames[std::size_t(a)];
}

struct Conventions {
    GltfSceneAxes axes;
    double unitScaleFactor = 1.0;
};

Conventions read_conventions(Importer& im) {
    const Node* settings = im.doc.root.child("GlobalSettings");
    const Node* properties = settings ? settings->child("Properties70") : nullptr;
    auto value = [&](std::string_view name, double fallback) {
        const Node* p = find_p(properties, name);
        const double v = p ? p->number(4, fallback) : fallback;
        return std::isfinite(v) ? v : fallback;
    };
    auto axis = [&](std::string_view name, int fallback) {
        const double v = value(name, fallback);
        return v == 0 || v == 1 || v == 2 ? int(v) : fallback;
    };
    int up = axis("UpAxis", 1), front = axis("FrontAxis", 2), coord = axis("CoordAxis", 0);
    bool upNegative = value("UpAxisSign", 1) < 0, frontNegative = value("FrontAxisSign", 1) < 0,
         coordNegative = value("CoordAxisSign", 1) < 0;
    if (up == front || up == coord || front == coord) {
        im.warn("GlobalSettings names one axis twice: Y up, Z front is assumed.");
        up = 1, front = 2, coord = 0;
        upNegative = frontNegative = coordNegative = false;
    }
    // Right-handed when coord = up x front (Y up, Z front, X: the usual case).
    auto unit = [](int a, bool negative) {
        D3 v;
        v.at(a) = negative ? -1.0 : 1.0;
        return v;
    };
    const D3 u = unit(up, upNegative), f = unit(front, frontNegative), c = unit(coord, coordNegative);
    const D3 cross{u.y * f.z - u.z * f.y, u.z * f.x - u.x * f.z, u.x * f.y - u.y * f.x};

    Conventions out_;
    out_.axes.leftHanded = !(cross == c);
    out_.axes.up = im.options.up.value_or(signed_axis(up, upNegative));
    out_.axes.forward = im.options.front.value_or(signed_axis(front, frontNegative));
    out_.unitScaleFactor = value("UnitScaleFactor", 1.0);
    if (!(out_.unitScaleFactor > 0) || out_.unitScaleFactor > 1e9) {
        im.warn("GlobalSettings UnitScaleFactor is not a positive number: 1 (centimetres) is assumed.");
        out_.unitScaleFactor = 1.0;
    }
    out_.axes.metresPerUnit = to_float(out_.unitScaleFactor * 0.01 * im.options.scale);
    out_.axes.cameraForward = GltfAxis::PosX;  // FBX cameras look along +X of their node, lights shine along -Y
    out_.axes.cameraUp = GltfAxis::PosY;
    out_.axes.lightForward = GltfAxis::NegY;

    // TimeMode -> frames per second (FbxTime::EMode).
    constexpr double kRates[] = {30,
                                 120,
                                 100,
                                 60,
                                 50,
                                 48,
                                 30,
                                 30,
                                 30000.0 / 1001,
                                 30000.0 / 1001,
                                 25,
                                 24,
                                 1000,
                                 24000.0 / 1001,
                                 0,
                                 96,
                                 72,
                                 60000.0 / 1001,
                                 120000.0 / 1001};
    const double mode = value("TimeMode", 0);
    const int at = mode >= 0 && mode <= 18 ? int(mode) : 0;
    im.frameRate = at == 14 ? value("CustomFrameRate", 30) : kRates[at];
    if (!(im.frameRate >= 1)) im.frameRate = 30;
    im.frameRate = std::min(im.frameRate, 240.0);  // the highest rate clips are sampled at

    // A header of 1004 or later may choose the finer time unit (TCDefinition other than 127).
    if (const Node* header = im.doc.root.child("FBXHeaderExtension")) {
        const Node* version = header->child("FBXHeaderVersion");
        const Node* flags = header->child("OtherFlags");
        const Node* definition = flags ? flags->child("TCDefinition") : nullptr;
        if (!definition) definition = header->child("TCDefinition");
        if (version && version->integer() >= 1004 && definition && definition->integer() != 127)
            im.ticksPerSecond = 141120000.0;
    }
    return out_;
}

}  // namespace

// ---- the scene --------------------------------------------------------------------------------------------------

Result<Built> build_scene(const Document& doc, const Options& options, const std::filesystem::path& sourceDir,
                          const ImportLimits& limits, std::string_view file) {
    Importer im{doc, options, sourceDir, limits, std::string(file)};
    im.out.details = Json::object({{"version", std::format("{}.{}", doc.version / 1000, doc.version % 1000 / 100)},
                                   {"encoding", doc.binary ? "binary" : "ascii"}});
    im.out.details["missingTextures"] = Json::array();
    if (auto r = im.read_objects(); !r.ok()) return r.error();
    const Conventions conventions = read_conventions(im);
    if (auto r = im.read_models(); !r.ok()) return r.error();
    if (im.models.empty())
        return im.error("there is no node (Model) in the file: nothing to import.",
                        "Export the objects, not only their materials or animation curves. " +
                            std::string(kExportAgain));
    if (options.meshes)
        if (auto r = im.build_meshes(); !r.ok()) return r.error();
    read_cameras_and_lights(im);
    if (options.animations)
        if (auto r = im.build_animations(); !r.ok()) return r.error();

    if (auto r = convert_gltf_scene(im.out.scene, conventions.axes); !r.ok())
        return im.error(r.error().message + " (from the upAxis / frontAxis options)", r.error().hint);

    const GltfScene& s = im.out.scene;
    std::size_t vertices = 0, triangles = 0, joints = 0, targets = 0;
    for (const GltfSceneMesh& mesh : s.meshes) {
        vertices += mesh.data.vertex_count();
        triangles += mesh.data.indices.size() / 3;
        targets = std::max(targets, mesh.morphs.targets.size());
    }
    for (const GltfSceneSkin& skin : s.skins) joints = std::max(joints, skin.joints.size());
    Json clips = Json::array();
    for (const AnimClip& clip : s.clips)
        clips.push_back(Json::object({{"name", clip.name},
                                      {"duration", std::round(double(clip.duration) * 10000.0) / 10000.0},
                                      {"channels", clip.channels.size()}}));
    Json& d = im.out.details;
    d["upAxis"] = axis_text(conventions.axes.up);
    d["frontAxis"] = axis_text(conventions.axes.forward);
    d["unitScaleFactor"] = conventions.unitScaleFactor;
    d["frameRate"] = std::round(im.frameRate * 1000.0) / 1000.0;
    d["nodes"] = s.nodes.size();
    d["meshes"] = s.meshes.size();
    d["vertices"] = vertices;
    d["triangles"] = triangles;
    d["materials"] = s.materials.size();
    d["textures"] = s.images.size();
    d["skins"] = s.skins.size();
    d["joints"] = joints;
    d["morphTargets"] = targets;
    d["cameras"] = s.cameras.size();
    d["lights"] = s.lights.size();
    d["clips"] = std::move(clips);
    return std::move(im.out);
}

}  // namespace fa::fbx
