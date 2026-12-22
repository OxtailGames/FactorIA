// The traversal of a composed stage: which prims become nodes, their transforms, cameras, lights and point instancers,
// and the units and axes of the whole scene (usd_import.h).
#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "usd_import.h"

namespace fa::usd {

namespace {

constexpr double kDegrees = 3.141592653589793 / 180.0;
constexpr int kMaxInstancerDepth = 4;

float to_float(double v) { return std::isfinite(v) ? float(std::clamp(v, -1e30, 1e30)) : 0.0f; }

bool one_of(std::string_view type, std::initializer_list<std::string_view> names) {
    return std::find(names.begin(), names.end(), type) != names.end();
}

bool is_light(std::string_view type) { return type.ends_with("Light") || type.ends_with("Light_1"); }

// Prims that hold data for others and are no node of the scene.
bool is_data(std::string_view type) {
    return one_of(type, {"Material", "Shader", "NodeGraph", "SkelAnimation", "BlendShape", "GeomSubset"});
}

D3 vector3(const ValuePtr& v, std::size_t at, D3 fallback) {
    if (!v || v->kind != Value::Kind::Number || v->numbers.size() < at * 3 + 3) return fallback;
    return {v->numbers[at * 3], v->numbers[at * 3 + 1], v->numbers[at * 3 + 2]};
}

DQuat unit_quat(const std::vector<double>& n, std::size_t at) {
    if (n.size() < at * 4 + 4) return {};
    DQuat q{n[at * 4], n[at * 4 + 1], n[at * 4 + 2], n[at * 4 + 3]};
    const double length = std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
    if (!(length > 1e-12) || !std::isfinite(length)) return {};
    return {q.x / length, q.y / length, q.z / length, q.w / length};
}

// The matrix of one transform op. False when the op is not one.
bool op_matrix(std::string_view kind, const Value& v, DMat& out) {
    const auto& n = v.numbers;
    auto three = [&n](D3 fallback) { return n.size() >= 3 ? D3{n[0], n[1], n[2]} : fallback; };
    if (kind == "translate") {
        out = DMat::trs(three({}), {}, {1, 1, 1});
    } else if (kind == "scale") {
        out = DMat::trs({}, {}, three({1, 1, 1}));
    } else if (kind == "rotateX" || kind == "rotateY" || kind == "rotateZ") {
        D3 angles;
        angles.at(kind.back() - 'X') = v.number();
        out = DMat::trs({}, fbx::euler_quat(angles, 0), {1, 1, 1});
    } else if (kind.starts_with("rotate") && kind.size() == 9) {
        // The letters are the order the rotations apply in: fbx::euler_quat's orders.
        constexpr std::string_view kOrders[] = {"XYZ", "XZY", "YZX", "YXZ", "ZXY", "ZYX"};
        const auto order = std::find(std::begin(kOrders), std::end(kOrders), kind.substr(6));
        if (order == std::end(kOrders)) return false;
        out = DMat::trs({}, fbx::euler_quat(three({}), int(order - std::begin(kOrders))), {1, 1, 1});
    } else if (kind == "orient") {
        out = DMat::trs({}, unit_quat(n, 0), {1, 1, 1});
    } else if (kind == "transform") {
        if (n.size() < 16) return false;
        for (std::size_t i = 0; i < 16; ++i) out.m[i] = n[i];
        out.m[3] = out.m[7] = out.m[11] = 0;
        out.m[15] = 1;
    } else {
        return false;
    }
    return true;
}

double dot(D3 a, D3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
D3 cross(D3 a, D3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
D3 unit(D3 v) {
    const double length = std::sqrt(dot(v, v));
    return length > 1e-30 ? v * (1.0 / length) : D3{};
}

// The rotation whose columns are x, y, z (orthonormal, right-handed).
DQuat basis_quat(D3 x, D3 y, D3 z) {
    const double trace = x.x + y.y + z.z;
    DQuat q;
    if (trace > 0) {
        const double s = std::sqrt(trace + 1.0) * 2;
        q = {(y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, s / 4};
    } else if (x.x > y.y && x.x > z.z) {
        const double s = std::sqrt(std::max(0.0, 1.0 + x.x - y.y - z.z)) * 2;
        q = {s / 4, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s};
    } else if (y.y > z.z) {
        const double s = std::sqrt(std::max(0.0, 1.0 + y.y - x.x - z.z)) * 2;
        q = {(y.x + x.y) / s, s / 4, (z.y + y.z) / s, (z.x - x.z) / s};
    } else {
        const double s = std::sqrt(std::max(0.0, 1.0 + z.z - x.x - y.y)) * 2;
        q = {(z.x + x.z) / s, (z.y + y.z) / s, s / 4, (x.y - y.x) / s};
    }
    return unit_quat({q.x, q.y, q.z, q.w}, 0);
}

// The linear colour of a black body at `kelvin` (1667..25000), its largest channel 1: the Planckian locus as cubic
// splines (Kim et al.), then CIE XYZ to linear sRGB. Only arithmetic, so it is the same everywhere.
D3 blackbody(double kelvin) {
    const double t = std::isfinite(kelvin) ? std::clamp(kelvin, 1667.0, 25000.0) : 6500.0;
    const double a = 1000.0 / t, a2 = a * a, a3 = a2 * a;
    const double x = t <= 4000 ? -0.2661239 * a3 - 0.2343589 * a2 + 0.8776956 * a + 0.179910
                               : -3.0258469 * a3 + 2.1070379 * a2 + 0.2226347 * a + 0.240390;
    const double x2 = x * x, x3 = x2 * x;
    const double y = t <= 2222   ? -1.1063814 * x3 - 1.34811020 * x2 + 2.18555832 * x - 0.20219683
                     : t <= 4000 ? -0.9549476 * x3 - 1.37418593 * x2 + 2.09137015 * x - 0.16748867
                                 : 3.0817580 * x3 - 5.87338670 * x2 + 3.75112997 * x - 0.37001483;
    const double cx = x / y, cz = (1.0 - x - y) / y;
    D3 rgb{std::max(0.0, 3.2406 * cx - 1.5372 - 0.4986 * cz), std::max(0.0, -0.9689 * cx + 1.8758 + 0.0415 * cz),
           std::max(0.0, 0.0557 * cx - 0.2040 + 1.0570 * cz)};
    const double top = std::max({rgb.x, rgb.y, rgb.z, 1e-12});
    return {rgb.x / top, rgb.y / top, rgb.z / top};
}

struct Scene {
    Importer& im;

    // Whether a prim without a type of its own has anything under it that the scene shows.
    Result<bool> has_content(Prim& prim) {
        auto kids = im.stage.children(prim);
        if (!kids.ok()) return kids.error();
        for (Prim* kid : *kids) {
            if (!kid->active || kid->specifier != Specifier::Def || is_data(kid->typeName)) continue;
            if (kid->typeName != "Scope" && !kid->typeName.empty()) return true;
            auto below = has_content(*kid);
            if (!below.ok() || *below) return below;
        }
        return false;
    }

    // How many nodes a copy of a prim's subtree takes, counted no further than `cap`.
    Result<std::uint64_t> subtree(Prim& prim, std::uint64_t cap) {
        std::uint64_t count = 1;
        if (prim.typeName == "PointInstancer") return count;
        if (prim.typeName == "Skeleton") {  // every copy has its own joints
            const ValuePtr joints = im.value(prim, "joints");
            return count + (joints ? joints->texts.size() : 0);
        }
        auto kids = im.stage.children(prim);
        if (!kids.ok()) return kids.error();
        for (Prim* kid : *kids) {
            if (count > cap) break;
            auto below = subtree(*kid, cap - count);
            if (!below.ok()) return below;
            count += *below;
        }
        return count;
    }

    // Whether something under a guide or proxy prim declares a purpose that shows again.
    Result<bool> has_shown(Prim& prim) {
        auto kids = im.stage.children(prim);
        if (!kids.ok()) return kids.error();
        for (Prim* kid : *kids) {
            if (!kid->active || kid->specifier != Specifier::Def || is_data(kid->typeName)) continue;
            const std::string purpose = im.token(*kid, "purpose");
            if (purpose == "render" || purpose == "default") return true;
            auto below = has_shown(*kid);
            if (!below.ok() || *below) return below;
        }
        return false;
    }

    void camera(const Prim& prim, int node) {
        GltfSceneCamera c;
        c.name = prim.name;
        c.orthographic = im.token(prim, "projection") == "orthographic";
        const double focal = im.number(prim, "focalLength", 50.0);
        const double wide = im.number(prim, "horizontalAperture", 20.955);
        const double high = im.number(prim, "verticalAperture", 15.2908);
        const ValuePtr clip = im.value(prim, "clippingRange");
        const double near_ = clip ? clip->number(0, 1.0) : 1.0, far_ = clip ? clip->number(1, 1e6) : 1e6;
        c.znear = to_float(near_ > 0 ? near_ : 1.0);
        c.zfar = to_float(far_ > c.znear ? far_ : 0.0);
        if (c.orthographic) {
            // The apertures of an orthographic camera are in tenths of a scene unit.
            c.xmag = to_float(wide > 0 ? wide / 20.0 : 1.0);
            c.ymag = to_float(high > 0 ? high / 20.0 : 1.0);
            if (!(c.zfar > c.znear)) c.zfar = c.znear + 10000.0f;
        } else {
            const double fov = focal > 0 && high > 0 ? 2.0 * det::f64::atan2(high, 2.0 * focal) : 0.8;
            c.yfov = to_float(std::clamp(fov, 0.01, 3.1));
            const double aspect = high > 0 ? wide / high : 0;
            if (aspect > 0 && aspect < 100) c.aspectRatio = to_float(aspect);
        }
        for (const char* name : {"focalLength", "horizontalAperture", "verticalAperture"})
            if (im.stage.attribute(prim, name).animated())
                im.warn("Animated camera lenses are not imported: a camera keeps the lens it starts with.");
        im.out.scene.nodes[std::size_t(node)].camera = int(im.out.scene.cameras.size());
        im.out.scene.cameras.push_back(std::move(c));
    }

    void light(const Prim& prim, int node) {
        const std::string& type = prim.typeName;
        if (!one_of(type, {"DistantLight", "SphereLight", "RectLight", "DiskLight", "CylinderLight"})) {
            im.warn(
                std::format("Not imported: {} prims (dome, portal and geometry lights have no counterpart).", type));
            return;
        }
        GltfSceneLight l;
        l.name = prim.name;
        l.type = type == "DistantLight" ? GltfLightType::Directional : GltfLightType::Point;
        if (type == "RectLight" || type == "DiskLight" || type == "CylinderLight")
            im.warn("Area lights (rect, disk, cylinder) become point lights.");
        // Older files leave out the "inputs:" prefix.
        auto read = [&](const char* input, const char* old) {
            const ValuePtr v = im.value(prim, input);
            return v ? v : im.value(prim, old);
        };
        const ValuePtr intensity = read("inputs:intensity", "intensity"),
                       exposure = read("inputs:exposure", "exposure");
        const double power = det::f64::exp2(std::clamp(exposure ? exposure->number() : 0.0, -64.0, 64.0));
        l.intensity = to_float(std::clamp((intensity ? intensity->number() : 1.0) * power, 0.0, 1e6));
        const D3 color = vector3(read("inputs:color", "color"), 0, {1, 1, 1});
        D3 tint{std::clamp(color.x, 0.0, 1.0), std::clamp(color.y, 0.0, 1.0), std::clamp(color.z, 0.0, 1.0)};
        const ValuePtr warm = read("inputs:enableColorTemperature", "enableColorTemperature");
        if (warm && warm->number() != 0) {
            const ValuePtr kelvin = read("inputs:colorTemperature", "colorTemperature");
            const D3 black = blackbody(kelvin ? kelvin->number() : 6500.0);
            tint = {tint.x * black.x, tint.y * black.y, tint.z * black.z};
        }
        l.color = {to_float(tint.x), to_float(tint.y), to_float(tint.z), 1.0f};
        if (const ValuePtr angle = read("inputs:shaping:cone:angle", "shaping:cone:angle");
            angle && l.type == GltfLightType::Point && angle->number() < 90.0) {
            l.type = GltfLightType::Spot;
            const double outer = std::clamp(angle->number(), 1.0, 89.0);
            const ValuePtr soft = read("inputs:shaping:cone:softness", "shaping:cone:softness");
            const double softness = std::clamp(soft ? soft->number() : 0.0, 0.0, 1.0);
            l.outerCone = to_float(outer * kDegrees);
            l.innerCone = to_float(std::min(outer * (1.0 - softness), outer - 0.5) * kDegrees);
        }
        im.warn("Light intensities are copied as written (intensity x 2^exposure): USD light units differ between "
                "programs, check them.");
        im.out.scene.nodes[std::size_t(node)].light = int(im.out.scene.lights.size());
        im.out.scene.lights.push_back(std::move(l));
    }

    Result<void> instancer(Prim& prim, int node, const Context& context, int depth) {
        if (depth >= kMaxInstancerDepth)
            return im.error(prim.path, "point instancers nest too deep.", "Flatten the instances before exporting.");
        const std::vector<std::string> targets = im.stage.targets(prim, "prototypes");
        std::vector<Prim*> prototypes;
        for (const std::string& path : targets) {
            if (path_within(prim.path, path))
                return im.error(prim.path, "its prototype <" + path + "> holds the instancer itself.");
            auto found = im.stage.find(path);
            if (!found.ok()) return found.error();
            if (!*found) im.warn(std::format("{}: the prototype <{}> is not there.", prim.path, path));
            prototypes.push_back(*found);
        }
        const ValuePtr indices = im.value(prim, "protoIndices"), positions = im.value(prim, "positions"),
                       scales = im.value(prim, "scales"), ids = im.value(prim, "ids"),
                       hidden = im.value(prim, "invisibleIds");
        ValuePtr turns = im.value(prim, "orientationsf");
        if (!turns) turns = im.value(prim, "orientations");
        if (!indices || indices->numbers.empty()) return {};
        for (const char* name : {"protoIndices", "positions", "orientations", "orientationsf", "scales"}) {
            const Attribute a = im.stage.attribute(prim, name);
            if (a.animated() && a.property->samples.size() > 1)
                im.warn("Animated point instancers are not imported: the instances stay where they start.");
        }
        const std::size_t count = indices->numbers.size();
        if (positions && positions->numbers.size() < count * 3)
            return im.error(prim.path,
                            std::format("{} instances but {} positions.", count, positions->numbers.size() / 3));
        std::set<double> invisible;
        if (hidden) invisible.insert(hidden->numbers.begin(), hidden->numbers.end());

        // The whole size is counted before the first copy is made.
        const std::uint64_t limit = im.budget.limits.maxNodes;
        std::vector<std::uint64_t> sizes(prototypes.size(), 0);
        std::uint64_t total = im.out.scene.nodes.size();
        std::vector<std::pair<std::size_t, std::size_t>> shown;  // instance, prototype
        for (std::size_t i = 0; i < count; ++i) {
            const double id = ids && i < ids->numbers.size() ? ids->numbers[i] : double(i);
            if (invisible.contains(id)) continue;
            const double at = indices->numbers[i];
            if (!(at >= 0) || at >= double(prototypes.size()))
                return im.error(prim.path, std::format("protoIndices[{}] = {:g} but there are {} prototypes.", i, at,
                                                       prototypes.size()));
            const std::size_t p = std::size_t(at);
            if (!prototypes[p]) continue;
            if (!sizes[p]) {
                auto size = subtree(*prototypes[p], limit);
                if (!size.ok()) return size.error();
                sizes[p] = *size;
            }
            total += sizes[p] + 1;
            if (auto fits = check_import_limit(im.budget.limits, ImportLimit::Nodes, total, im.file,
                                               "nodes with the instances of " + prim.path);
                !fits.ok())
                return fits;
            shown.emplace_back(i, p);
        }
        for (const auto& [i, p] : shown) {
            auto copy = im.add_node(std::format("{}_{}", prototypes[p]->name, i), node);
            if (!copy.ok()) return copy.error();
            GltfSceneNode& n = im.out.scene.nodes[std::size_t(*copy)];
            n.translation = vector3(positions, i, {}).vec3();
            if (turns) n.rotation = unit_quat(turns->numbers, i).quat();
            n.scale = vector3(scales, i, {1, 1, 1}).vec3();
            Context inside = context;  // a skeleton of the prototype is one per copy
            inside.copy = std::make_shared<CopyScope>(CopyScope{prototypes[p]->path, ++im.copies, context.copy});
            if (auto r = im.visit(*prototypes[p], *copy, inside, depth + 1); !r.ok()) return r;
            ++im.instances;
        }
        return {};
    }
};

}  // namespace

double Importer::number(const Prim& prim, std::string_view name, double fallback) const {
    const ValuePtr v = value(prim, name);
    const double n = v && v->kind == Value::Kind::Number ? v->number(0, fallback) : fallback;
    return std::isfinite(n) ? n : fallback;
}

std::string Importer::token(const Prim& prim, std::string_view name) const {
    const ValuePtr v = value(prim, name);
    return v ? std::string(v->text()) : std::string();
}

Result<int> Importer::add_node(const std::string& name, int parent) {
    if (auto fits = check_import_limit(budget.limits, ImportLimit::Nodes, out.scene.nodes.size() + 1, file, "nodes");
        !fits.ok())
        return fits.error();
    GltfSceneNode node;
    node.name = name;
    node.parent = parent;
    out.scene.nodes.push_back(std::move(node));
    return int(out.scene.nodes.size()) - 1;
}

DMat Importer::local_transform(const Prim& prim, const double* time, bool& reset) {
    reset = false;
    DMat m;
    const ValuePtr order = value(prim, "xformOpOrder");
    if (!order) return m;
    for (const std::string& entry : order->texts) {
        std::string_view op = entry;
        if (op == "!resetXformStack!") {
            reset = true;
            m = DMat{};
            continue;
        }
        const bool inverted = op.starts_with("!invert!");
        if (inverted) op.remove_prefix(8);
        const Attribute attribute = stage.attribute(prim, op);
        const ValuePtr v = time ? attribute.at(*time) : attribute.rest();
        if (!v || v->kind != Value::Kind::Number) continue;
        std::string_view kind = op.starts_with("xformOp:") ? op.substr(8) : op;
        kind = kind.substr(0, kind.find(':'));
        DMat part;
        if (!op_matrix(kind, *v, part)) {
            warn(
                std::format("{}: the transform op '{}' is not one the importer knows: it is left out.", prim.path, op));
            continue;
        }
        if (inverted) {
            DMat inverse;
            if (!part.inverse(inverse)) {
                warn(std::format("{}: the transform op '{}' cannot be inverted: it is left out.", prim.path, op));
                continue;
            }
            part = inverse;
        }
        m = m * part;
    }
    for (const double n : m.m)
        if (!std::isfinite(n) || std::fabs(n) > 1e30) {
            warn(std::format("{}: its transform holds numbers out of range: it is left out.", prim.path));
            return DMat{};
        }
    return m;
}

void Importer::place(GltfSceneNode& node, const DMat& matrix, const std::string& path) {
    const auto& m = matrix.m;
    D3 columns[3] = {{m[0], m[1], m[2]}, {m[4], m[5], m[6]}, {m[8], m[9], m[10]}};
    D3 scale, axes[3];
    for (int c = 0; c < 3; ++c) {
        scale.at(c) = std::sqrt(dot(columns[c], columns[c]));
        axes[c] = unit(columns[c]);
    }
    // A mirror goes into the x scale.
    if (dot(cross(columns[0], columns[1]), columns[2]) < 0) {
        scale.x = -scale.x;
        axes[0] = -axes[0];
    }
    // An axis scaled to nothing still needs a direction.
    for (int c = 0; c < 3; ++c)
        if (std::fabs(scale[c]) < 1e-12) axes[c] = unit(cross(axes[(c + 1) % 3], axes[(c + 2) % 3]));
    const bool flat = dot(axes[0], axes[0]) == 0 || dot(axes[1], axes[1]) == 0 || dot(axes[2], axes[2]) == 0;
    if (!flat && (std::fabs(dot(axes[0], axes[1])) > 1e-4 || std::fabs(dot(axes[0], axes[2])) > 1e-4 ||
                  std::fabs(dot(axes[1], axes[2])) > 1e-4)) {
        warn(std::format("{}: its transform shears, which a node cannot: the closest rotation and scale are used.",
                         path));
        axes[1] = unit(axes[1] - axes[0] * dot(axes[0], axes[1]));
        axes[2] = cross(axes[0], axes[1]);
    }
    node.translation = D3{m[12], m[13], m[14]}.vec3();
    node.rotation = flat ? Quat{} : basis_quat(axes[0], axes[1], axes[2]).quat();
    node.scale = scale.vec3();
}

void Importer::bind_context(const Prim& prim, Context& context) {
    for (const char* name : {"material:binding", "material:binding:preview", "material:binding:full"}) {
        const std::vector<std::string> targets = stage.targets(prim, name);
        if (targets.empty()) continue;
        if (!context.material.stronger)
            context.material = {targets.front(), stage.stronger_than_descendants(prim, name)};
        break;
    }
    if (!stage.property_names(prim, "material:binding:collection").empty())
        warn("Collection-based material bindings are not read: only direct material:binding relationships.");
    if (const auto targets = stage.targets(prim, "skel:skeleton"); !targets.empty()) context.skeleton = targets.front();
    if (const auto targets = stage.targets(prim, "skel:animationSource"); !targets.empty())
        context.animation = targets.front();
}

Result<void> Importer::visit(Prim& prim, int parent, Context context, int instancerDepth) {
    const std::string& type = prim.typeName;
    if (!prim.active || prim.specifier != Specifier::Def || is_data(type)) return {};
    // A prim has the purpose it declares, else the one above it: under a guide or proxy only a prim that declares another
    // one shows, and what leads to it stays as a plain node.
    if (const std::string purpose = token(prim, "purpose"); !purpose.empty()) context.purpose = purpose;
    const bool helper = context.purpose == "guide" || context.purpose == "proxy";
    if (helper) {
        warn("Not imported: prims whose purpose is guide or proxy.");
        auto shown = Scene{*this}.has_shown(prim);
        if (!shown.ok()) return shown.error();
        if (!*shown) return {};
    }
    if (token(prim, "visibility") == "invisible") {
        warn("Not imported: invisible prims.");
        return {};
    }
    if (stage.attribute(prim, "visibility").animated())
        warn("Animated visibility is not imported: a prim shows as it starts.");
    if (one_of(type, {"BasisCurves", "NurbsCurves", "HermiteCurves"})) {
        warn("Not imported: curves.");
        return {};
    }
    if (type == "Points") {
        warn("Not imported: point clouds (Points).");
        return {};
    }
    if (type == "Volume") {
        warn("Not imported: volumes.");
        return {};
    }
    if (one_of(type, {"NurbsPatch", "TetMesh"})) {
        warn("Not imported: NURBS patches and tetrahedral meshes.");
        return {};
    }
    if (one_of(type, {"Cube", "Sphere", "Cylinder", "Cylinder_1", "Cone", "Capsule", "Capsule_1", "Plane"})) {
        warn("Not imported: implicit shapes (Cube, Sphere, Cylinder...): turn them into meshes before exporting.");
        return {};
    }
    if (type.empty() || type == "Scope") {
        auto content = Scene{*this}.has_content(prim);
        if (!content.ok()) return content.error();
        if (!*content) return {};
    }

    auto node = add_node(prim.displayName.empty() ? prim.name : prim.displayName, parent);
    if (!node.ok()) return node.error();
    bool reset = false;
    const DMat local = local_transform(prim, nullptr, reset);
    {
        GltfSceneNode& n = out.scene.nodes[std::size_t(*node)];
        if (reset) n.parent = -1;
        place(n, local, prim.path);
    }
    if (const ValuePtr order = value(prim, "xformOpOrder"); order && options.animations)
        for (std::string_view op : order->texts) {
            if (op.starts_with("!invert!")) op.remove_prefix(8);
            const Attribute a = stage.attribute(prim, op);
            if (a.animated() && a.property->samples.size() > 1) animatedNodes[*node] = &prim;
        }
    nodeOfPath[prim.path] = *node;
    bind_context(prim, context);
    if (auto r = budget.take(0, file); !r.ok()) return r;  // its targets may have spent it

    if (!helper && type == "Mesh" && options.meshes) meshJobs.push_back({&prim, *node, context});
    if (!helper && type == "Camera" && options.cameras) Scene{*this}.camera(prim, *node);
    if (!helper && is_light(type) && options.lights) Scene{*this}.light(prim, *node);
    if (!helper && type == "Skeleton") {
        if (options.skins || options.animations)
            if (auto s = skeleton(prim.path, *node, context); !s.ok()) return s.error();
        return {};
    }
    if (!helper && type == "PointInstancer") return Scene{*this}.instancer(prim, *node, context, instancerDepth);

    auto kids = stage.children(prim);
    if (!kids.ok()) return kids.error();
    for (Prim* kid : *kids)
        if (auto r = visit(*kid, *node, context, instancerDepth); !r.ok()) return r;
    return {};
}

Result<Built> build_scene(Files& files, Budget& budget, const Loaded& root, const Options& options,
                          const std::string& name) {
    Stage stage(files, budget);
    if (auto r = stage.open(root, options.variants); !r.ok()) return r.error();
    Importer im{stage, files, budget, options, name};
    im.out.details = Json::object({{"missingTextures", Json::array()}});

    const Layer& layer = stage.root_layer();
    if (layer.startTimeCode && std::isfinite(*layer.startTimeCode)) {
        im.startTime = *layer.startTimeCode;
        im.hasStartTime = true;
    }
    im.timeCodesPerSecond = layer.timeCodesPerSecond.value_or(layer.framesPerSecond.value_or(24.0));
    if (!(im.timeCodesPerSecond > 0) || im.timeCodesPerSecond > 1e6) im.timeCodesPerSecond = 24.0;
    im.metersPerUnit = layer.metersPerUnit.value_or(0.01);
    if (!(im.metersPerUnit > 0) || im.metersPerUnit > 1e9) {
        im.warn("metersPerUnit is not a positive number: 0.01 (centimetres) is assumed.");
        im.metersPerUnit = 0.01;
    }
    if (!layer.upAxis.empty() && layer.upAxis != "Y" && layer.upAxis != "Z")
        im.warn("upAxis is neither Y nor Z: Y is assumed.");
    GltfSceneAxes axes;
    axes.up = options.up.value_or(layer.upAxis == "Z" ? GltfAxis::PosZ : GltfAxis::PosY);
    axes.forward = options.front.value_or(int(axes.up) / 2 == 2 ? GltfAxis::NegY : GltfAxis::PosZ);
    axes.metresPerUnit = to_float(im.metersPerUnit * options.scale);

    auto roots = stage.children(stage.root());
    if (!roots.ok()) return roots.error();
    Context context;
    for (Prim* prim : *roots)
        if (auto r = im.visit(*prim, -1, context, 0); !r.ok()) return r.error();
    if (im.out.scene.nodes.empty())
        return im.error("/", "there is nothing to import: the stage defines no visible prim.",
                        "Export the objects with `def`; a layer of `over` and `class` prims alone shows nothing.");

    for (const MeshJob& job : im.meshJobs)
        if (auto r = im.build_mesh(job); !r.ok()) return r.error();
    if (auto r = im.build_clip(); !r.ok()) return r.error();

    // A variant option that names nothing is an error: the import would silently show something else.
    const std::vector<std::string> known = stage.known_variant_sets();
    for (const std::string& key : stage.unused_variants()) {
        const std::size_t open = key.find('{');
        const std::string set = open == std::string::npos ? key : key.substr(open + 1, key.find('}') - open - 1);
        if (std::find(known.begin(), known.end(), set) != known.end()) {
            im.warn(std::format("The variant option '{}' matched no prim that is imported.", key));
            continue;
        }
        return Error{std::format("/variants/{}: {} has no variant set '{}'.", key, name, set),
                     known.empty() ? std::string("The file has no variant sets: leave \"variants\" out.")
                                   : did_you_mean(set, known)};
    }

    // A camera or a light under something that moves is placed at rest by the prefab.
    for (std::size_t i = 0; i < im.out.scene.nodes.size(); ++i) {
        const GltfSceneNode& node = im.out.scene.nodes[i];
        if (node.camera < 0 && node.light < 0) continue;
        for (int at = int(i); at >= 0; at = im.out.scene.nodes[std::size_t(at)].parent)
            if (im.animatedNodes.contains(at)) {
                im.warn(std::format("'{}' is animated (itself or a node above it): the prefab places its camera or "
                                    "light where it is at rest and does not move it.",
                                    node.name));
                break;
            }
    }

    if (auto r = convert_gltf_scene(im.out.scene, axes); !r.ok())
        return im.error("/", r.error().message + " (from the upAxis / frontAxis options)", r.error().hint);

    if (auto r = budget.take(0, name); !r.ok()) return r.error();
    for (const std::string& what : stage.warnings())  // capped by the stage
        if (im.warned.insert(what).second) im.out.warnings.push_back(what);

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
    Json variants = Json::array();
    for (const VariantReport& v : stage.variants())
        variants.push_back(
            Json::object({{"prim", v.prim}, {"set", v.set}, {"selected", v.selected}, {"options", Json(v.options)}}));
    constexpr const char* kAxis[] = {"x", "-x", "y", "-y", "z", "-z"};
    Json& d = im.out.details;
    d["upAxis"] = kAxis[std::size_t(axes.up)];
    d["frontAxis"] = kAxis[std::size_t(axes.forward)];
    d["metersPerUnit"] = im.metersPerUnit;
    d["frameRate"] = std::round(im.timeCodesPerSecond * 1000.0) / 1000.0;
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
    d["instances"] = im.instances;
    d["clips"] = std::move(clips);
    d["variants"] = std::move(variants);
    return std::move(im.out);
}

}  // namespace fa::usd
