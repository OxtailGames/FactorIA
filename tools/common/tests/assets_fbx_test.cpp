// The FBX reader (assets_fbx.cpp, fbx_*.cpp). Every file here is written by the little writer below, binary and ASCII
// from one description: no file made by a real program is part of these tests.
#include <cgltf.h>
#include <doctest.h>

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <format>
#include <memory>
#include <string>
#include <variant>
#include <vector>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/core/compress.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"

using namespace fa;
using namespace fa::testing;
using fa::assets_detail::import_fbx_bytes;
using fa::assets_detail::ImportOutput;
using fa::assets_detail::ImportRequest;

namespace {

// ---- the writer -------------------------------------------------------------------------------------------------

struct ObjectName {  // "Kind::name" in ASCII, name \0 \1 Kind in binary
    std::string kind, name;
};
struct Blob {
    std::string bytes;
};
using Val = std::variant<int, std::int64_t, double, std::string, ObjectName, Blob, std::vector<int>,
                         std::vector<std::int64_t>, std::vector<float>, std::vector<double>, std::vector<std::int8_t>>;
struct Rec {
    std::string name;
    std::vector<Val> values;
    std::vector<Rec> kids;
};

void put(std::string& out, std::uint64_t v, int bytes) {
    for (int i = 0; i < bytes; ++i) out += char((v >> (8 * i)) & 0xFF);
}

template <class T>
void put_array(std::string& out, char type, const std::vector<T>& list, int width, bool deflate) {
    std::string data;
    for (const T x : list) {
        if constexpr (std::is_same_v<T, float>)
            put(data, std::bit_cast<std::uint32_t>(x), width);
        else if constexpr (std::is_same_v<T, double>)
            put(data, std::bit_cast<std::uint64_t>(x), width);
        else
            put(data, std::uint64_t(x), width);
    }
    if (deflate) data = zlib_compress(data);
    out += type;
    put(out, list.size(), 4);
    put(out, deflate ? 1 : 0, 4);
    put(out, data.size(), 4);
    out += data;
}

void put_value(std::string& out, const Val& v, bool deflate) {
    auto text = [&](char type, const std::string& s) {
        out += type;
        put(out, s.size(), 4);
        out += s;
    };
    if (const auto* i = std::get_if<int>(&v)) {
        out += 'I';
        put(out, std::uint32_t(*i), 4);
    } else if (const auto* l = std::get_if<std::int64_t>(&v)) {
        out += 'L';
        put(out, std::uint64_t(*l), 8);
    } else if (const auto* d = std::get_if<double>(&v)) {
        out += 'D';
        put(out, std::bit_cast<std::uint64_t>(*d), 8);
    } else if (const auto* s = std::get_if<std::string>(&v)) {
        text('S', *s);
    } else if (const auto* n = std::get_if<ObjectName>(&v)) {
        text('S', n->name + std::string("\x00\x01", 2) + n->kind);
    } else if (const auto* b = std::get_if<Blob>(&v)) {
        text('R', b->bytes);
    } else if (const auto* ai = std::get_if<std::vector<int>>(&v)) {
        put_array(out, 'i', *ai, 4, deflate);
    } else if (const auto* al = std::get_if<std::vector<std::int64_t>>(&v)) {
        put_array(out, 'l', *al, 8, deflate);
    } else if (const auto* af = std::get_if<std::vector<float>>(&v)) {
        put_array(out, 'f', *af, 4, deflate);
    } else if (const auto* ac = std::get_if<std::vector<std::int8_t>>(&v)) {
        put_array(out, 'c', *ac, 1, deflate);
    } else {
        put_array(out, 'd', std::get<std::vector<double>>(v), 8, deflate);
    }
}

void put_record(std::string& out, const Rec& r, int word, bool deflate) {
    std::string values;
    for (const Val& v : r.values) put_value(values, v, deflate);
    const std::size_t start = out.size();
    out.append(std::size_t(word) * 3, '\0');
    out += char(r.name.size());
    out += r.name;
    out += values;
    if (!r.kids.empty() || r.values.empty()) {
        for (const Rec& kid : r.kids) put_record(out, kid, word, deflate);
        out.append(std::size_t(word) * 3 + 1, '\0');
    }
    std::string head;
    put(head, out.size(), word);
    put(head, r.values.size(), word);
    put(head, values.size(), word);
    out.replace(start, head.size(), head);
}

std::string ascii_value(const Val& v) {
    auto list = [](const auto& a) {
        std::string out = std::format("*{} {{\n a: ", a.size());
        for (std::size_t i = 0; i < a.size(); ++i) out += std::format("{}{}", i ? "," : "", a[i]);
        return out + "\n }";
    };
    if (const auto* i = std::get_if<int>(&v)) return std::format("{}", *i);
    if (const auto* l = std::get_if<std::int64_t>(&v)) return std::format("{}", *l);
    if (const auto* d = std::get_if<double>(&v)) return std::format("{}", *d);
    if (const auto* s = std::get_if<std::string>(&v)) return "\"" + *s + "\"";
    if (const auto* n = std::get_if<ObjectName>(&v)) return "\"" + n->kind + "::" + n->name + "\"";
    if (const auto* b = std::get_if<Blob>(&v)) return "\"" + base64_encode(b->bytes.data(), b->bytes.size()) + "\"";
    if (const auto* ai = std::get_if<std::vector<int>>(&v)) return list(*ai);
    if (const auto* al = std::get_if<std::vector<std::int64_t>>(&v)) return list(*al);
    if (const auto* af = std::get_if<std::vector<float>>(&v)) return list(*af);
    if (const auto* ac = std::get_if<std::vector<std::int8_t>>(&v)) return list(*ac);
    return list(std::get<std::vector<double>>(v));
}

void ascii_record(std::string& out, const Rec& r, int depth) {
    out += std::string(std::size_t(depth), '\t') + r.name + ": ";
    if (r.name == "Content") out += ", ";
    for (std::size_t i = 0; i < r.values.size(); ++i) out += (i ? ", " : "") + ascii_value(r.values[i]);
    if (!r.kids.empty() || r.values.empty()) {
        out += " {\n";
        for (const Rec& kid : r.kids) ascii_record(out, kid, depth + 1);
        out += std::string(std::size_t(depth), '\t') + "}";
    }
    out += "\n";
}

Rec one(const std::string& name, Val v) { return {name, {std::move(v)}, {}}; }
Rec group(const std::string& name, std::vector<Rec> kids) { return {name, {}, std::move(kids)}; }

// A line of Properties70: the values start at the fifth place.
template <class... Numbers>
Rec prop(const std::string& name, Numbers... numbers) {
    Rec r{"P", {name, std::string(), std::string(), std::string("A")}, {}};
    (r.values.emplace_back(double(numbers)), ...);
    return r;
}
Rec props(std::vector<Rec> lines) { return group("Properties70", std::move(lines)); }

struct Fbx {
    int version = 7400;
    std::vector<Rec> header, settings, objects, links;
    std::int64_t next = 1000;

    std::int64_t add(const std::string& kind, const std::string& name, const std::string& subclass,
                     std::vector<Rec> kids = {}) {
        const std::int64_t id = next++;
        objects.push_back({kind, {id, ObjectName{kind, name}, subclass}, std::move(kids)});
        return id;
    }
    void link(std::int64_t from, std::int64_t to) { links.push_back({"C", {std::string("OO"), from, to}, {}}); }
    void link(std::int64_t from, std::int64_t to, const std::string& property) {
        links.push_back({"C", {std::string("OP"), from, to, property}, {}});
    }
    // A node under `parent` (0 = the root).
    std::int64_t model(const std::string& name, const std::string& subclass = "Mesh", std::vector<Rec> lines = {},
                       std::int64_t parent = 0) {
        const std::int64_t id = add("Model", name, subclass, {props(std::move(lines))});
        link(id, parent);
        return id;
    }
    std::vector<Rec> top() const {
        std::vector<Rec> head{one("FBXVersion", version)};
        head.insert(head.end(), header.begin(), header.end());
        return {group("FBXHeaderExtension", std::move(head)), group("GlobalSettings", {props(settings)}),
                group("Objects", objects), group("Connections", links)};
    }
    std::vector<std::uint8_t> binary(bool deflate = false) const {
        std::string out("Kaydara FBX Binary  \0\x1a\0", 23);
        put(out, std::uint32_t(version), 4);
        const int word = version >= 7500 ? 8 : 4;
        for (const Rec& r : top()) put_record(out, r, word, deflate);
        out.append(std::size_t(word) * 3 + 1, '\0');
        out += "footer bytes that are never read";
        return {out.begin(), out.end()};
    }
    std::vector<std::uint8_t> ascii() const {
        std::string out = "; FBX 7.4.0 project file\n; written by a test\n\n";
        for (const Rec& r : top()) ascii_record(out, r, 0);
        return {out.begin(), out.end()};
    }
};

// ---- geometry -----------------------------------------------------------------------------------------------------

// A Geometry from points and polygons (lists of point indices), plus layer elements.
std::int64_t geometry(Fbx& f, std::int64_t model, const std::vector<double>& points,
                      const std::vector<std::vector<int>>& polygons, std::vector<Rec> layers = {}) {
    std::vector<int> corners;
    for (const auto& polygon : polygons)
        for (std::size_t i = 0; i < polygon.size(); ++i)
            corners.push_back(i + 1 == polygon.size() ? ~polygon[i] : polygon[i]);
    std::vector<Rec> kids{one("Vertices", points), one("PolygonVertexIndex", corners)};
    kids.insert(kids.end(), layers.begin(), layers.end());
    const std::int64_t id = f.add("Geometry", "shape", "Mesh", std::move(kids));
    f.link(id, model);
    return id;
}

Rec layer(const std::string& kind, const std::string& mapping, const std::string& values, std::vector<double> data,
          const std::string& indexName = "", std::vector<int> index = {}, int number = 0) {
    Rec r{kind,
          {number},
          {one("MappingInformationType", mapping),
           one("ReferenceInformationType", std::string(index.empty() ? "Direct" : "IndexToDirect")),
           one(values, std::move(data))}};
    if (!index.empty()) r.kids.push_back(one(indexName, std::move(index)));
    return r;
}

// A triangle with a corner at each of the three points.
std::int64_t triangle(Fbx& f, std::int64_t model, std::array<double, 9> p = {0, 0, 0, 100, 0, 0, 0, 100, 0}) {
    return geometry(f, model, {p.begin(), p.end()}, {{0, 1, 2}});
}

// ---- animation ------------------------------------------------------------------------------------------------------

constexpr std::int64_t kSecond = 46186158000;
constexpr int kConstant = 0x2, kLinear = 0x4, kCubic = 0x8;

struct Take {
    std::int64_t stack = 0, layer = 0;
};

std::int64_t add_layer(Fbx& f, std::int64_t stack, std::vector<Rec> lines = {}) {
    const std::int64_t id = f.add("AnimationLayer", "Base", "", {props(std::move(lines))});
    f.link(id, stack);
    return id;
}

Take take(Fbx& f, const std::string& name) {
    Take t;
    t.stack = f.add("AnimationStack", name, "");
    t.layer = add_layer(f, t.stack);
    return t;
}

struct Keys {
    std::string channel;  // "d|X"
    std::vector<double> seconds, values;
    int flags = kLinear;
    Val data = std::vector<float>{0, 0, 0, 0};  // KeyAttrDataFloat
    std::int64_t second = kSecond;              // the file's ticks in one second
};

void animate(Fbx& f, std::int64_t layer, std::int64_t target, const std::string& property,
             const std::vector<Keys>& curves) {
    const std::int64_t node = f.add("AnimationCurveNode", "curves", "");
    f.link(node, layer);
    f.link(node, target, property);
    for (const Keys& k : curves) {
        std::vector<std::int64_t> times;
        for (const double s : k.seconds) times.push_back(std::int64_t(s * double(k.second)));
        std::vector<float> values;
        for (const double v : k.values) values.push_back(float(v));
        const std::int64_t curve =
            f.add("AnimationCurve", "", "",
                  {one("KeyTime", times), one("KeyValueFloat", values), one("KeyAttrFlags", std::vector<int>{k.flags}),
                   one("KeyAttrDataFloat", k.data), one("KeyAttrRefCount", std::vector<int>{int(k.seconds.size())})});
        f.link(curve, node, k.channel);
    }
}

// ---- skins ----------------------------------------------------------------------------------------------------------

std::vector<double> translation(double x, double y, double z) {
    return {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, y, z, 1};
}

void cluster(Fbx& f, std::int64_t skin, std::int64_t bone, std::vector<int> points, std::vector<double> weights,
             std::vector<double> transform, std::vector<double> link) {
    const std::int64_t id = f.add("Deformer", "cluster", "Cluster",
                                  {one("Indexes", std::move(points)), one("Weights", std::move(weights)),
                                   one("Transform", std::move(transform)), one("TransformLink", std::move(link))});
    f.link(id, skin);
    f.link(bone, id);
}

// A leg of two bones (hip at the origin, knee 1 m above) and a triangle two metres in front of them. In "Bend" the knee
// turns 90 degrees about Z in one second. `relative`: Transform is written relative to the bone, as some programs do.
Fbx leg(bool relative) {
    Fbx f;
    f.settings = {prop("UnitScaleFactor", 100)};
    const std::int64_t mesh = f.model("Leg", "Mesh", {prop("Lcl Translation", 0, 0, 2)});
    const std::int64_t shape = triangle(f, mesh, {0, 0.5, 0, 0, 2, 0, 1, 1, 0});
    const std::int64_t hip = f.model("Hip", "LimbNode");
    const std::int64_t knee = f.model("Knee", "LimbNode", {prop("Lcl Translation", 0, 1, 0)}, hip);
    f.model("Toe", "LimbNode", {prop("Lcl Translation", 0, 1, 0)}, knee);  // moves no vertex
    const std::int64_t skin = f.add("Deformer", "skin", "Skin");
    f.link(skin, shape);
    cluster(f, skin, hip, {0, 2}, {1, 0.5}, translation(0, 0, 2), translation(0, 0, 0));
    cluster(f, skin, knee, {1, 2}, {1, 0.5}, relative ? translation(0, -1, 2) : translation(0, 0, 2),
            translation(0, 1, 0));
    const Take t = take(f, "Bend");
    animate(f, t.layer, knee, "Lcl Rotation", {{"d|Z", {0, 1}, {0, 90}, kLinear}});
    return f;
}

// ---- reading what came out ------------------------------------------------------------------------------------------

ImportOutput convert(const std::vector<std::uint8_t>& bytes, ImportRequest request = {}) {
    if (request.source.empty()) request.source = "scene.fbx";  // no folder: no file is looked up
    if (request.dest.empty()) request.dest = "assets/models/scene.glb";
    auto r = import_fbx_bytes(bytes, request);
    REQUIRE_MESSAGE(r.ok(), r.error().message);
    return std::move(*r);
}

std::string refusal(const std::vector<std::uint8_t>& bytes, const ImportRequest& request = {}) {
    ImportRequest copy = request;
    copy.source = "scene.fbx";
    copy.dest = "assets/models/scene.glb";
    auto r = import_fbx_bytes(bytes, copy);
    REQUIRE_FALSE(r.ok());
    return r.error().message + " | " + r.error().hint;
}

bool warned(const ImportOutput& out, const std::string& needle) {
    return std::any_of(out.warnings.begin(), out.warnings.end(),
                       [&](const std::string& w) { return w.find(needle) != std::string::npos; });
}

struct CgltfDeleter {
    void operator()(cgltf_data* d) const { cgltf_free(d); }
};
using Cgltf = std::unique_ptr<cgltf_data, CgltfDeleter>;

Cgltf parse(const std::vector<std::uint8_t>& bytes) {
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, bytes.data(), bytes.size(), &data) == cgltf_result_success);
    Cgltf out(data);
    REQUIRE(cgltf_load_buffers(&options, data, nullptr) == cgltf_result_success);
    REQUIRE(cgltf_validate(data) == cgltf_result_success);
    return out;
}

std::vector<float> unpack(const cgltf_accessor* a) {
    std::vector<float> v(cgltf_accessor_unpack_floats(a, nullptr, 0));
    cgltf_accessor_unpack_floats(a, v.data(), v.size());
    return v;
}

std::vector<float> attribute(const cgltf_primitive& prim, const std::string& name) {
    for (std::size_t a = 0; a < prim.attributes_count; ++a)
        if (name == prim.attributes[a].name) return unpack(prim.attributes[a].data);
    return {};
}

// Where every corner of every triangle is, in the space of the model: skinned and morphed as the engine does it, at
// `seconds` of clip `clip` (-1 = at rest).
std::vector<Vec3> corners(const ImportOutput& out, int clip = -1, float seconds = 0.0f) {
    const std::vector<std::uint8_t>& glb = out.files.front().bytes;
    auto skeleton = parse_skeleton(glb, "test.glb");
    REQUIRE_MESSAGE(skeleton.ok(), skeleton.error().message);
    const Cgltf file = parse(glb);
    Pose pose = rest_pose(*skeleton);
    if (clip >= 0) {
        REQUIRE(std::size_t(clip) < skeleton->clips.size());
        sample_clip(*skeleton, skeleton->clips[std::size_t(clip)], seconds, pose);
    }
    const std::vector<Mat4> globals = pose_globals(*skeleton, pose);
    std::vector<Vec3> result;
    for (std::size_t i = 0; i < file->nodes_count; ++i) {
        const cgltf_node& node = file->nodes[i];
        if (!node.mesh) continue;
        std::vector<Mat4> palette;
        if (node.skin) palette = skin_palette(*skeleton, pose, int(node.skin - file->skins));
        for (std::size_t p = 0; p < node.mesh->primitives_count; ++p) {
            const cgltf_primitive& prim = node.mesh->primitives[p];
            const std::vector<float> positions = attribute(prim, "POSITION"), joints = attribute(prim, "JOINTS_0"),
                                     weights = attribute(prim, "WEIGHTS_0");
            std::vector<std::vector<float>> deltas;
            std::vector<float> amounts;
            for (std::size_t t = 0; t < prim.targets_count; ++t) {
                deltas.push_back(unpack(prim.targets[t].attributes[0].data));
                float amount = node.mesh->weights[t];
                if (const float* driven = pose.find_weight(node.mesh->target_names[t])) amount = *driven;
                amounts.push_back(amount);
            }
            for (std::size_t k = 0; k < prim.indices->count; ++k) {
                const std::size_t v = cgltf_accessor_read_index(prim.indices, k);
                Vec3 at{positions[v * 3], positions[v * 3 + 1], positions[v * 3 + 2]};
                for (std::size_t t = 0; t < deltas.size(); ++t)
                    at += Vec3{deltas[t][v * 3], deltas[t][v * 3 + 1], deltas[t][v * 3 + 2]} * amounts[t];
                if (!node.skin) {
                    result.push_back(globals[i].transform_point(at));
                    continue;
                }
                Vec3 sum{};
                for (std::size_t j = 0; j < 4; ++j)
                    sum += palette[std::size_t(joints[v * 4 + j])].transform_point(at) * weights[v * 4 + j];
                result.push_back(sum);
            }
        }
    }
    return result;
}

void check_at(Vec3 got, double x, double y, double z) {
    CAPTURE(got.x);
    CAPTURE(got.y);
    CAPTURE(got.z);
    CHECK(std::fabs(double(got.x) - x) < 2e-5);
    CHECK(std::fabs(double(got.y) - y) < 2e-5);
    CHECK(std::fabs(double(got.z) - z) < 2e-5);
}

// The same three corners, whatever corner each triangle starts with.
void check_triangle(const std::vector<Vec3>& got, const std::array<std::array<double, 3>, 3>& want) {
    REQUIRE(got.size() == 3);
    for (std::size_t i = 0; i < 3; ++i) check_at(got[i], want[i][0], want[i][1], want[i][2]);
}

// ---- scenes used by several tests -----------------------------------------------------------------------------------

// A cube of 1 m (in cm) with normals per corner, indexed uvs and one red material.
Fbx cube() {
    Fbx f;
    const std::int64_t box = f.model("Box");
    std::vector<double> normals;
    std::vector<int> uvIndex;
    const std::array<std::array<double, 3>, 6> facing = {
        {{0, 0, 1}, {0, 0, -1}, {1, 0, 0}, {-1, 0, 0}, {0, 1, 0}, {0, -1, 0}}};
    for (const auto& n : facing)
        for (int c = 0; c < 4; ++c) {
            normals.insert(normals.end(), n.begin(), n.end());
            uvIndex.push_back(c);
        }
    geometry(f, box, {-50, -50, -50, 50, -50, -50, 50, 50, -50, -50, 50, -50,
                      -50, -50, 50,  50, -50, 50,  50, 50, 50,  -50, 50, 50},
             {{4, 5, 6, 7}, {1, 0, 3, 2}, {5, 1, 2, 6}, {0, 4, 7, 3}, {7, 6, 2, 3}, {0, 1, 5, 4}},
             {layer("LayerElementNormal", "ByPolygonVertex", "Normals", normals),
              layer("LayerElementUV", "ByPolygonVertex", "UV", {0, 0, 1, 0, 1, 1, 0, 1}, "UVIndex", uvIndex)});
    const std::int64_t red = f.add("Material", "red", "", {props({prop("DiffuseColor", 1, 0, 0)})});
    f.link(red, box);
    return f;
}

void check_outward(const std::vector<Vec3>& c) {
    for (std::size_t i = 0; i + 2 < c.size(); i += 3) {
        const Vec3 centre = (c[i] + c[i + 1] + c[i + 2]) * (1.0f / 3.0f);
        CHECK(dot(cross(c[i + 1] - c[i], c[i + 2] - c[i]), centre) > 0);
    }
}

}  // namespace

TEST_CASE("fbx: binary 7.4 and 7.7, compressed arrays and ASCII of one scene give the same .glb") {
    Fbx f = cube();
    const ImportOutput plain = convert(f.binary());
    CHECK(plain.details["version"] == "7.4");
    CHECK(plain.details["encoding"] == "binary");
    CHECK(plain.details["vertices"] == 24);
    CHECK(plain.details["triangles"] == 12);
    CHECK(plain.details["materials"] == 1);
    const std::vector<Vec3> c = corners(plain);
    REQUIRE(c.size() == 36);
    for (const Vec3 v : c) {
        CHECK(std::fabs(std::fabs(v.x) - 0.5f) < 1e-5f);
        CHECK(std::fabs(std::fabs(v.y) - 0.5f) < 1e-5f);
        CHECK(std::fabs(std::fabs(v.z) - 0.5f) < 1e-5f);
    }
    check_outward(c);

    CHECK(convert(f.binary(true)).files.front().bytes == plain.files.front().bytes);
    const ImportOutput ascii = convert(f.ascii());
    CHECK(ascii.details["encoding"] == "ascii");
    CHECK(ascii.files.front().bytes == plain.files.front().bytes);
    f.version = 7700;  // 64-bit record offsets
    const ImportOutput wide = convert(f.binary());
    CHECK(wide.details["version"] == "7.7");
    CHECK(wide.files.front().bytes == plain.files.front().bytes);
    f.version = 7100;
    CHECK(convert(f.binary()).files.front().bytes == plain.files.front().bytes);
}

TEST_CASE("fbx: the same bytes give the same files, byte for byte") {
    const std::vector<std::uint8_t> bytes = leg(false).binary();
    const ImportOutput a = convert(bytes), b = convert(bytes);
    REQUIRE(a.files.size() == b.files.size());
    for (std::size_t i = 0; i < a.files.size(); ++i) CHECK(a.files[i].bytes == b.files[i].bytes);
    CHECK(a.warnings == b.warnings);
    CHECK(a.details == b.details);
}

TEST_CASE("fbx: pivots, offsets, pre rotation and the geometric transform, worked out by hand") {
    const std::vector<Rec> lines = {
        prop("Lcl Translation", 10, 0, 0), prop("RotationOffset", 0, 1, 0), prop("RotationPivot", 1, 0, 0),
        prop("PreRotation", 0, 0, 90),     prop("Lcl Rotation", 90, 0, 0),  prop("ScalingOffset", 0, 0, 1),
        prop("ScalingPivot", 0, 1, 0),     prop("Lcl Scaling", 2, 2, 2),    prop("GeometricTranslation", 0, 0, 5)};
    auto scene = [&](bool active) {
        Fbx f;
        std::vector<Rec> mine = lines;
        mine.push_back(prop("RotationActive", active ? 1 : 0));
        const std::int64_t parent = f.model("Parent", "Mesh", mine);
        triangle(f, parent, {1, 1, 1, 2, 1, 1, 1, 2, 1});
        const std::int64_t child = f.model("Child", "Mesh", {}, parent);
        triangle(f, child, {0, 0, 0, 1, 0, 0, 0, 1, 0});
        return convert(f.binary());
    };
    // (1,1,1) + geometric = (1,1,6); scaled about (0,1,0) = (2,1,12); + offset = (2,1,13); - rotation pivot = (1,1,13);
    // 90 about X = (1,-13,1); 90 about Z (pre) = (13,1,1); + pivot + offset + translation = (24,2,1). Centimetres.
    const std::vector<Vec3> on = corners(scene(true));
    REQUIRE(on.size() == 6);
    check_at(on[0], 0.24, 0.02, 0.01);
    // The geometric transform moves the parent's mesh only: the child's origin goes through the node transform alone.
    check_at(on[3], 0.12, 0.0, -0.01);
    // RotationActive off: the pre rotation does not count.
    check_at(corners(scene(false))[0], 0.12, -0.12, 0.01);
}

TEST_CASE("fbx: the rotation order says which axis turns first") {
    auto first = [](int order) {
        Fbx f;
        const std::int64_t m = f.model(
            "M", "Mesh", {prop("RotationActive", 1), prop("RotationOrder", order), prop("Lcl Rotation", 90, 90, 0)});
        triangle(f, m, {0, 100, 0, 100, 0, 0, 0, 0, 100});
        return corners(convert(f.binary()))[0];
    };
    check_at(first(0), 1, 0, 0);  // XYZ
    check_at(first(3), 0, 0, 1);  // YXZ
}

TEST_CASE("fbx: up axis, front axis, handedness and units, never a mirrored model") {
    auto scene = [](std::vector<Rec> settings) {
        Fbx f;
        f.settings = std::move(settings);
        const std::int64_t m = f.model("M");
        triangle(f, m, {1, 2, 3, 101, 2, 3, 1, 102, 3});  // its face looks at +Z
        return f.binary();
    };
    auto normal = [](const std::vector<Vec3>& c) { return normalize(cross(c[1] - c[0], c[2] - c[0])); };
    // Z up, -Y front (Blender's default).
    const std::vector<Rec> zUp = {prop("UpAxis", 2),         prop("UpAxisSign", 1), prop("FrontAxis", 1),
                                  prop("FrontAxisSign", -1), prop("CoordAxis", 0),  prop("CoordAxisSign", 1)};
    const ImportOutput z = convert(scene(zUp));
    CHECK(z.details["upAxis"] == "z");
    CHECK(z.details["frontAxis"] == "-y");
    check_at(corners(z)[0], 0.01, 0.03, -0.02);
    check_at(normal(corners(z)), 0, 1, 0);

    ImportRequest times100;
    times100.scale = 100;
    check_at(corners(convert(scene(zUp), times100))[0], 1, 3, -2);
    ImportRequest asIs;
    asIs.upAxis = "y";
    asIs.frontAxis = "z";
    check_at(corners(convert(scene(zUp), asIs))[0], 0.01, 0.02, 0.03);

    // A left-handed file: x is mirrored into glTF's right-handed axes, and the face still looks where its corners turn.
    const ImportOutput left = convert(scene({prop("CoordAxisSign", -1)}));
    const std::vector<Vec3> c = corners(left);
    check_at(normal(c), 0, 0, 1);
    for (const Vec3 v : c) CHECK(v.x < 0);

    // UnitScaleFactor is centimetres per unit.
    check_at(corners(convert(scene({prop("UnitScaleFactor", 2.54)})))[0], 0.0254, 0.0508, 0.0762);
}

TEST_CASE("fbx: layer mappings, uv sets, vertex colours, material slots and concave polygons") {
    Fbx f;
    f.settings = {prop("UnitScaleFactor", 100)};
    const std::int64_t m = f.model("M");
    // An arrow head (concave at (1,1)) with area 3, and a unit square.
    const std::vector<double> points = {0, 0, 0, 2, 0, 0, 2, 2, 0, 1, 1, 0, 0, 2,
                                        0, 3, 0, 0, 4, 0, 0, 4, 1, 0, 3, 1, 0};
    std::vector<double> colors, uv1;
    std::vector<int> edgeless;
    for (int i = 0; i < 9; ++i) {
        colors.insert(colors.end(), {i / 16.0, 0.5, 0.25, 1.0});
        uv1.insert(uv1.end(), {i / 8.0, 0.25});
    }
    geometry(
        f, m, points, {{0, 1, 2, 3, 4}, {5, 6, 7, 8}},
        {layer("LayerElementNormal", "AllSame", "Normals", {0, 0, 1}),
         layer("LayerElementUV", "ByPolygon", "UV", {0.25, 0.25, 0.75, 0.75}),
         layer("LayerElementUV", "ByVertice", "UV", uv1, "UVIndex", {}, 1),
         layer("LayerElementColor", "ByVertice", "Colors", colors),
         {"LayerElementMaterial",
          {0},
          {one("MappingInformationType", std::string("ByPolygon")),
           one("ReferenceInformationType", std::string("IndexToDirect")), one("Materials", std::vector<int>{0, 1})}}});
    for (const char* name : {"red", "blue"}) f.link(f.add("Material", name, ""), m);
    const ImportOutput out = convert(f.binary());
    CHECK(out.details["triangles"] == 5);
    CHECK(out.details["materials"] == 2);
    CHECK(convert(f.ascii()).files.front().bytes == out.files.front().bytes);

    const Cgltf file = parse(out.files.front().bytes);
    REQUIRE(file->meshes_count == 1);
    REQUIRE(file->meshes[0].primitives_count == 2);
    const cgltf_primitive& arrow = file->meshes[0].primitives[0];
    const cgltf_primitive& square = file->meshes[0].primitives[1];
    CHECK(std::string(arrow.material->name) == "red");
    CHECK(std::string(square.material->name) == "blue");
    const std::vector<Vec3> c = corners(out);
    REQUIRE(c.size() == 15);
    float area = 0;
    for (std::size_t i = 0; i < 9; i += 3) {
        const Vec3 n = cross(c[i + 1] - c[i], c[i + 2] - c[i]);
        CHECK(n.z > 0);  // every triangle keeps the polygon's side
        area += n.z * 0.5f;
    }
    CHECK(std::fabs(area - 3.0f) < 1e-4f);  // a fan would cover 4

    // The first uv set is one value per polygon, with v counted from the top; the second follows the control point.
    for (const float v : attribute(arrow, "TEXCOORD_0")) CHECK((v == 0.25f || v == 0.75f));
    const std::vector<float> uv = attribute(square, "TEXCOORD_0"), second = attribute(square, "TEXCOORD_1"),
                             color = attribute(square, "COLOR_0"), position = attribute(square, "POSITION");
    REQUIRE(uv.size() == 8);
    CHECK(uv[0] == 0.75f);
    CHECK(uv[1] == 0.25f);
    for (std::size_t v = 0; v < 4; ++v) {
        // The point of this vertex, found by where it is.
        int point = -1;
        for (int i = 5; i < 9; ++i)
            if (position[v * 3] == float(points[std::size_t(i) * 3]) &&
                position[v * 3 + 1] == float(points[std::size_t(i) * 3 + 1]))
                point = i;
        REQUIRE(point >= 0);
        CHECK(second[v * 2] == float(point) / 8.0f);
        CHECK(second[v * 2 + 1] == 0.75f);
        CHECK(color[v * 4] == float(point) / 16.0f);
    }
}

TEST_CASE("fbx: meshes without normals, hidden meshes and layer elements that point outside") {
    Fbx f;
    triangle(f, f.model("Plain"));
    triangle(f, f.model("Ghost", "Mesh", {prop("Visibility", 0)}));
    const ImportOutput out = convert(f.binary());
    CHECK(warned(out, "has no normals"));
    CHECK(warned(out, "1 hidden meshes were left out: 'Ghost'"));
    CHECK(out.details["meshes"] == 1);

    Fbx bad;
    geometry(bad, bad.model("M"), {0, 0, 0, 1, 0, 0, 0, 1, 0}, {{0, 1, 2}},
             {layer("LayerElementNormal", "ByPolygonVertex", "Normals", {0, 0, 1}, "NormalsIndex", {0, 0, 7})});
    CHECK(refusal(bad.binary()).find("points outside its own values") != std::string::npos);
    Fbx corner;
    geometry(corner, corner.model("M"), {0, 0, 0, 1, 0, 0, 0, 1, 0}, {{0, 1, 3}});
    CHECK(refusal(corner.binary()).find("names vertex 3, and there are 3") != std::string::npos);
}

TEST_CASE("fbx: a skinned, animated leg bends where hand-computed points say") {
    for (const bool relative : {false, true}) {
        CAPTURE(relative);
        const ImportOutput out = convert(leg(relative).binary());
        CHECK(out.details["skins"] == 1);
        CHECK(out.details["joints"] == 3);  // the toe moves nothing and is a joint too
        REQUIRE(out.details["clips"].size() == 1);
        CHECK(out.details["clips"][0]["name"] == "Bend");
        CHECK(out.details["clips"][0]["duration"] == 1.0);
        check_triangle(corners(out), {{{0, 0.5, 2}, {0, 2, 2}, {1, 1, 2}}});
        check_triangle(corners(out, 0, 0.0f), {{{0, 0.5, 2}, {0, 2, 2}, {1, 1, 2}}});
        // The knee at (0,1,0) turned 90 about Z: (0,2) goes to (-1,1); (1,1), half on each bone, to the middle of
        // (1,1) and (0,2).
        check_triangle(corners(out, 0, 1.0f), {{{0, 0.5, 2}, {-1, 1, 2}, {0.5, 1.5, 2}}});
        const double s = 0.70710678118654752;  // sin 45
        check_triangle(corners(out, 0, 0.5f), {{{0, 0.5, 2}, {-s, 1 + s, 2}, {0.5 * (1 + s), 0.5 * (1 + 1 + s), 2}}});
    }
}

TEST_CASE("fbx: more than 4 influences and more than 512 joints are reported, never pruned in silence") {
    auto scene = [](int bones) {
        Fbx f;
        const std::int64_t m = f.model("M");
        const std::int64_t shape = triangle(f, m);
        const std::int64_t skin = f.add("Deformer", "skin", "Skin");
        f.link(skin, shape);
        std::int64_t root = 0;
        for (int i = 0; i < bones; ++i) {
            const std::int64_t bone = f.model(std::format("b{}", i), "LimbNode", {}, root);
            if (i == 0) root = bone;
            cluster(f, skin, bone, {0, 1, 2}, {double(bones - i), 1, 1}, translation(0, 0, 0), translation(0, 0, 0));
        }
        return convert(f.binary());
    };
    // Five joints a vertex are kept (JOINTS_1 / WEIGHTS_1); past eight the heaviest eight are.
    const ImportOutput five = scene(5);
    CHECK_FALSE(warned(five, "more than 8 joints"));
    CHECK_FALSE(warned(five, "draws a skin"));
    const auto read = parse_skeleton(five.files.at(0).bytes, "assets/models/five.glb");
    REQUIRE(read.ok());
    REQUIRE(read->skinVertices.size() == 1);
    CHECK(read->skinVertices[0].wide());
    // the weights are 5, 4, 3, 2, 1 out of 15
    CHECK(read->skinVertices[0].weight(0, 0) == doctest::Approx(5.0f / 15.0f));
    CHECK(read->skinVertices[0].weight(0, 4) == doctest::Approx(1.0f / 15.0f));
    CHECK(warned(scene(9), "more than 8 joints"));
    const ImportOutput many = scene(520);
    CHECK(many.details["joints"] == 520);
    CHECK(warned(many, "520 joints; the renderer draws a skin of more than 512"));
    CHECK_FALSE(warned(scene(130), "draws a skin"));
}

TEST_CASE("fbx: blend shapes keep their names, in-betweens and animated weights") {
    Fbx f;
    const std::int64_t m = f.model("Face");
    const std::int64_t shape = triangle(f, m);
    const std::int64_t deformer = f.add("Deformer", "shapes", "BlendShape");
    f.link(deformer, shape);
    const std::int64_t channel = f.add("Deformer", "smile", "BlendShapeChannel",
                                       {one("DeformPercent", 25.0), one("FullWeights", std::vector<double>{50, 100})});
    f.link(channel, deformer);
    for (const double z : {100.0, 400.0}) {  // the in-between moves the second corner 1 m, the full shape 4 m
        const std::int64_t target =
            f.add("Geometry", "smile", "Shape",
                  {one("Indexes", std::vector<int>{1}), one("Vertices", std::vector<double>{0, 0, z})});
        f.link(target, channel);
    }
    const Take t = take(f, "Smile");
    animate(f, t.layer, channel, "DeformPercent", {{"d|DeformPercent", {0, 1}, {0, 100}, kLinear}});

    const ImportOutput out = convert(f.binary());
    CHECK(out.details["morphTargets"] == 2);
    const Cgltf file = parse(out.files.front().bytes);
    REQUIRE(file->meshes[0].target_names_count == 2);
    CHECK(std::string(file->meshes[0].target_names[0]) == "smile@50");
    CHECK(std::string(file->meshes[0].target_names[1]) == "smile");
    CHECK(std::fabs(corners(out)[1].z - 0.5f) < 1e-5f);  // 25 %: half of the in-between
    CHECK(std::fabs(corners(out, 0, 0.25f)[1].z - 0.5f) < 1e-4f);
    CHECK(std::fabs(corners(out, 0, 0.5f)[1].z - 1.0f) < 1e-4f);  // the in-between itself
    CHECK(std::fabs(corners(out, 0, 0.75f)[1].z - 2.5f) < 1e-4f);
    CHECK(std::fabs(corners(out, 0, 1.0f)[1].z - 4.0f) < 1e-4f);

    Fbx many;
    const std::int64_t base = triangle(many, many.model("M"));
    const std::int64_t all = many.add("Deformer", "shapes", "BlendShape");
    many.link(all, base);
    for (int i = 0; i < 257; ++i) {
        const std::int64_t c = many.add("Deformer", std::format("s{}", i), "BlendShapeChannel");
        many.link(c, all);
        many.link(many.add("Geometry", "", "Shape",
                           {one("Indexes", std::vector<int>{0}), one("Vertices", std::vector<double>{0, 0, 1})}),
                  c);
    }
    const ImportOutput out257 = convert(many.binary());
    CHECK(out257.details["morphTargets"] == 257);
    CHECK(warned(out257, "257 morph targets"));
}

TEST_CASE("fbx: cubic, linear and constant keys, layers and several stacks") {
    Fbx f;
    f.settings = {prop("UnitScaleFactor", 100)};
    const std::int64_t m = f.model("M");
    triangle(f, m, {0, 0, 0, 1, 0, 0, 0, 1, 0});
    const Take smooth = take(f, "Walk");
    constexpr int kProgressive = 0x4000;  // automatic tangents that are flat at both ends
    animate(f, smooth.layer, m, "Lcl Translation", {{"d|X", {0, 1}, {0, 1}, kCubic | kProgressive}});
    const Take stepped = take(f, "Walk");  // a second stack of the same name
    animate(f, stepped.layer, m, "Lcl Translation", {{"d|X", {0, 0.5, 1}, {0, 3, 5}, kConstant}});
    const Take layered = take(f, "Sum");
    animate(f, layered.layer, m, "Lcl Translation", {{"d|X", {0, 1}, {0, 1}, kLinear}});
    const std::int64_t additive = add_layer(f, layered.stack, {prop("Weight", 50), prop("BlendMode", 0)});
    animate(f, additive, m, "Lcl Translation", {{"d|X", {0, 1}, {2, 2}, kLinear}});
    const Take replaced = take(f, "Over");
    animate(f, replaced.layer, m, "Lcl Translation", {{"d|X", {0, 1}, {0, 1}, kLinear}});
    const std::int64_t over = add_layer(f, replaced.stack, {prop("BlendMode", 1)});
    animate(f, over, m, "Lcl Translation", {{"d|X", {0, 1}, {7, 7}, kLinear}});
    take(f, "Empty");

    const ImportOutput out = convert(f.binary());
    REQUIRE(out.details["clips"].size() == 4);
    CHECK(out.details["clips"][0]["name"] == "Walk");
    CHECK(out.details["clips"][1]["name"] == "Walk_2");
    CHECK(out.details["clips"][2]["name"] == "Sum");
    CHECK(warned(out, "Animation 'Empty' moves nothing"));
    CHECK(out.nextSteps.back().find("\"Walk\", \"Walk_2\"") != std::string::npos);

    auto x = [&](int clip, float time) { return corners(out, clip, time)[0].x; };
    CHECK(std::fabs(x(0, 0.25f) - 0.15625f) < 1e-5f);  // 3s^2 - 2s^3 with flat tangents
    CHECK(std::fabs(x(0, 0.5f) - 0.5f) < 1e-5f);
    CHECK(x(1, 0.49f) == 0.0f);
    CHECK(x(1, 0.75f) == 3.0f);
    CHECK(x(1, 1.0f) == 5.0f);
    CHECK(std::fabs(x(2, 0.0f) - 1.0f) < 1e-5f);  // 0 + 2 * 50 %
    CHECK(std::fabs(x(2, 1.0f) - 2.0f) < 1e-5f);
    CHECK(std::fabs(x(3, 0.5f) - 7.0f) < 1e-5f);

    // Keys that can be written as they are stay as they are.
    const Cgltf file = parse(out.files.front().bytes);
    REQUIRE(file->animations_count == 4);
    CHECK(file->animations[0].samplers[0].interpolation == cgltf_interpolation_type_cubic_spline);
    CHECK(file->animations[0].samplers[0].input->count == 2);
    CHECK(file->animations[1].samplers[0].interpolation == cgltf_interpolation_type_step);
    CHECK(file->animations[1].samplers[0].input->count == 3);
}

TEST_CASE("fbx: a rotation about two axes is sampled, visibility switches the mesh off, other curves are named") {
    Fbx f;
    f.settings = {prop("UnitScaleFactor", 100), prop("TimeMode", 6)};  // 30 frames a second
    const std::int64_t m = f.model("M");
    triangle(f, m, {0, 1, 0, 1, 1, 0, 0, 2, 0});
    const Take t = take(f, "Spin");
    animate(f, t.layer, m, "Lcl Rotation", {{"d|X", {0, 1}, {0, 90}, kLinear}, {"d|Y", {0, 1}, {0, 90}, kLinear}});
    animate(f, t.layer, m, "Visibility", {{"d|Visibility", {0, 0.5}, {1, 0}, kConstant}});
    animate(f, t.layer, m, "FieldOfView", {{"d|X", {0, 1}, {1, 2}, kLinear}});
    const ImportOutput out = convert(f.binary());
    CHECK(out.details["frameRate"] == 30.0);
    CHECK(warned(out, "The animation of 'FieldOfView' of 'M' is not imported"));
    check_at(corners(out)[0], 0, 1, 0);
    // At frame 15 both angles are 45: (0,1,0) -> (0, c, s) about X -> (s*s, c, s*c) about Y.
    check_at(corners(out, 0, 0.4f)[0], 0.345492, 0.809017, 0.475528);  // 36 degrees, frame 12
    for (const Vec3 v : corners(out, 0, 0.75f)) check_at(v, 0, 0, 0);
}

TEST_CASE("fbx: materials, textures next to the file, inside it and missing, and nothing written outside") {
    TempDir source;
    const std::string red = png_string(make_image(2, 2, {255, 0, 0, 255})),
                      green = png_string(make_image(2, 2, {0, 255, 0, 255})),
                      blue = png_string(make_image(2, 2, {0, 0, 255, 255}));
    std::filesystem::create_directories(std::filesystem::path(source.path) / "files" / "tex");
    write_all(source.path / "files" / "tex" / "brick.png", red);
    write_all(source.path / "files" / "stone.png", green);
    write_all(source.path / "outside.png", blue);

    Fbx f;
    const std::int64_t m = f.model("M");
    geometry(f, m, {0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0}, {{0, 1, 2}},
             {layer("LayerElementUV", "ByPolygonVertex", "UV", {0, 0, 1, 0, 0, 1})});
    const std::int64_t wall = f.add(
        "Material", "wall", "",
        {props({prop("DiffuseColor", 0.5, 0.5, 0.5), prop("EmissiveColor", 1, 0.5, 0.25), prop("EmissiveFactor", 4),
                prop("TransparencyFactor", 0.25), prop("TransparentColor", 1, 1, 1)})});
    f.link(wall, m);
    auto texture = [&](const std::string& relative, const std::string& property, const std::string& content = "") {
        const std::int64_t t = f.add("Texture", "t", "", {one("RelativeFilename", relative)});
        f.link(t, wall, property);
        if (!content.empty()) f.link(f.add("Video", "v", "Clip", {one("Content", Blob{content})}), t);
    };
    texture("tex\\brick.png", "DiffuseColor");
    texture("C:\\work\\textures\\stone.png", "EmissiveColor");
    texture("..\\..\\somewhere\\else\\gone.png", "NormalMap");
    texture("inside.png", "SpecularColor", blue);

    ImportRequest request;
    request.source = source.path / "files" / "room.fbx";
    request.dest = "assets/models/room.glb";
    const ImportOutput out = convert(f.binary(), request);
    for (const auto& file : out.files) {
        CAPTURE(file.path);
        CHECK(file.path.starts_with("assets/models/"));
        CHECK(file.path.find("..") == std::string::npos);
        CHECK(file.path.find('\\') == std::string::npos);
        CHECK(file.path.find('/', std::string("assets/models/").size()) == std::string::npos);
    }
    auto holds = [&](const std::string& name, const std::string& bytes) {
        return std::any_of(out.files.begin(), out.files.end(), [&](const auto& file) {
            return file.path == "assets/models/" + name && std::string(file.bytes.begin(), file.bytes.end()) == bytes;
        });
    };
    CHECK(holds("brick.png", red));
    CHECK(holds("stone.png", green));
    REQUIRE(out.details["missingTextures"].size() == 1);
    CHECK(out.details["missingTextures"][0].get<std::string>().find("gone.png") != std::string::npos);

    // ASCII carries the embedded picture as base64: the same files come out.
    const ImportOutput ascii = convert(f.ascii(), request);
    REQUIRE(ascii.files.size() == out.files.size());
    for (std::size_t i = 0; i < out.files.size(); ++i) CHECK(ascii.files[i].bytes == out.files[i].bytes);

    const Cgltf file = parse(out.files.front().bytes);
    REQUIRE(file->materials_count == 1);
    const cgltf_material& mat = file->materials[0];
    CHECK(mat.alpha_mode == cgltf_alpha_mode_blend);
    CHECK(mat.pbr_metallic_roughness.base_color_factor[3] == doctest::Approx(0.75f));
    REQUIRE(mat.pbr_metallic_roughness.base_color_texture.texture);
    CHECK(mat.emissive_texture.texture);
    CHECK_FALSE(mat.normal_texture.texture);
    CHECK(mat.has_emissive_strength);

    // An editable mesh keeps light above 1 (KHR_materials_emissive_strength).
    auto mesh = read_gltf_mesh_bytes(out.files.front().bytes, "assets/models/room.glb");
    REQUIRE_MESSAGE(mesh.ok(), mesh.error().message);
    REQUIRE(mesh->materials.size() == 1);
    // A texture takes the colour's place; the factor of 4 stays.
    CHECK(mesh->materials[0].emissive.r == doctest::Approx(4.0f));
    CHECK(mesh->materials[0].emissive.g == doctest::Approx(4.0f));
    CHECK(mesh->materials[0].emissive.b == doctest::Approx(4.0f));
    CHECK(mesh->materials[0].texture == "assets/models/brick.png");

    // Without the materials, nothing of them is read.
    request.skip = {"materials"};
    const ImportOutput bare = convert(f.binary(), request);
    CHECK(bare.files.size() == 1);
    CHECK(bare.details["materials"] == 0);
}

TEST_CASE("fbx: a mesh written from an editable mesh keeps an emissive above 1") {
    MeshData mesh;
    mesh.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    mesh.normals = {0, 0, 1, 0, 0, 1, 0, 0, 1};
    mesh.uvs = {0, 0, 1, 0, 0, 1};
    mesh.tangents = {1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1};
    mesh.indices = {0, 1, 2};
    MeshSubmesh sub;
    sub.count = 3;
    sub.material.name = "lamp";
    sub.material.emissive = {3.0f, 1.5f, 0.75f, 1.0f};
    mesh.submeshes.push_back(sub);
    auto glb = mesh_to_glb(mesh, "assets/lamp.glb");
    REQUIRE_MESSAGE(glb.ok(), glb.error().message);
    const Cgltf file = parse(*glb);
    REQUIRE(file->materials_count == 1);
    CHECK(file->materials[0].has_emissive_strength);
    CHECK(file->materials[0].emissive_strength.emissive_strength == doctest::Approx(3.0f));
    CHECK(file->materials[0].emissive_factor[1] == doctest::Approx(0.5f));
    auto read = read_gltf_mesh_bytes(*glb, "assets/lamp.glb");
    REQUIRE_MESSAGE(read.ok(), read.error().message);
    REQUIRE(read->materials.size() == 1);
    CHECK(read->materials[0].emissive.r == doctest::Approx(3.0f));
    CHECK(read->materials[0].emissive.g == doctest::Approx(1.5f));
    CHECK(read->materials[0].emissive.b == doctest::Approx(0.75f));
}

TEST_CASE("fbx: cameras and lights go into a prefab next to the model, looking where they looked") {
    Fbx f;
    // An FBX camera looks along +X of its node: turned 90 about Y it looks at -Z, the engine's forward.
    const std::int64_t eye =
        f.model("Eye", "Camera", {prop("Lcl Translation", 0, 100, 1000), prop("Lcl Rotation", 0, 90, 0)});
    f.link(f.add("NodeAttribute", "eye", "Camera",
                 {props({prop("ApertureMode", 2), prop("FieldOfView", 35), prop("NearPlane", 5),
                         prop("FarPlane", 20000)})}),
           eye);
    // An FBX light shines along -Y of its node: straight down.
    const std::int64_t lamp = f.model("Lamp", "Light", {prop("Lcl Translation", 200, 300, 0)});
    f.link(f.add("NodeAttribute", "lamp", "Light",
                 {props({prop("LightType", 2), prop("Color", 1, 0.5, 0.25), prop("Intensity", 250),
                         prop("OuterAngle", 60), prop("InnerAngle", 30)})}),
           lamp);

    const ScratchShareHome home;
    AssetsProject p;
    const std::filesystem::path fbx = std::filesystem::path(p.tmp.path) / "shot.fbx";
    const std::vector<std::uint8_t> bytes = f.binary();
    write_all(fbx, std::string(bytes.begin(), bytes.end()));
    const Json r = p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(fbx)}}));
    CHECK(r["details"]["cameras"] == 1);
    CHECK(r["details"]["lights"] == 1);
    CHECK(r["details"]["prefab"] == "assets/models/shot.prefab.json");
    CHECK(has_text(r["nextSteps"], "assets/models/shot.prefab.json"));
    REQUIRE(p.exists("assets/models/shot.glb"));
    REQUIRE(p.exists("assets/models/shot.prefab.json"));

    const std::filesystem::path before = fs::project_root();
    fs::set_project_root(p.tmp.path / "game");
    World w;
    LoadReport report;
    const Entity root = instantiate_prefab(w, "assets/models/shot.prefab.json", kNullEntity, report);
    fs::set_project_root(before);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    REQUIRE(!root.is_null());
    const Entity camera = w.find("Eye"), light = w.find("Lamp");
    REQUIRE(w.get<Camera>(camera));
    REQUIRE(w.get<Light>(light));
    CHECK(w.get<Camera>(camera)->fov == doctest::Approx(35.0f));
    CHECK(w.get<Camera>(camera)->nearPlane == doctest::Approx(0.05f));
    CHECK(w.get<Camera>(camera)->farPlane == doctest::Approx(200.0f));
    CHECK_FALSE(w.get<Camera>(camera)->primary);
    check_at(w.get<Transform>(camera)->position, 0, 1, 10);
    check_at(w.get<Transform>(camera)->rotation, 0, 0, 0);
    CHECK(w.get<Light>(light)->type == LightType::Spot);
    CHECK(w.get<Light>(light)->intensity == doctest::Approx(2.5f));
    CHECK(w.get<Light>(light)->spotAngle == doctest::Approx(30.0f));
    CHECK(w.get<Light>(light)->innerAngle == doctest::Approx(15.0f));
    CHECK(w.get<Light>(light)->color.g ==
          doctest::Approx(0.7354f).epsilon(1e-3));  // FBX 0.5 is linear; Light.color is sRGB
    check_at(w.get<Transform>(light)->position, 2, 3, 0);
    const Quat turn = Quat::from_euler_deg(w.get<Transform>(light)->rotation);
    check_at(turn.rotate({0, 0, -1}), 0, -1, 0);

    // A second import without overwrite changes nothing.
    write_all(p.file("assets/models/shot.prefab.json"), "{}\n");
    const CommandResult again = p.call("assets.import", Json::object({{"source", fs::path_to_utf8(fbx)}}));
    CHECK_FALSE(again.ok);
    CHECK(read_all(p.file("assets/models/shot.prefab.json")) == "{}\n");
}

TEST_CASE("fbx: assets.import options, and what is wrong with them") {
    const ScratchShareHome home;
    AssetsProject p;
    const std::filesystem::path fbx = std::filesystem::path(p.tmp.path) / "leg.fbx";
    const std::vector<std::uint8_t> bytes = leg(false).binary();
    write_all(fbx, std::string(bytes.begin(), bytes.end()));
    auto error = [&](Json args) {
        args["source"] = fs::path_to_utf8(fbx);
        const CommandResult r = p.call("assets.import", args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    };
    // The command's schema refuses these before the file is read...
    CHECK(error(Json::object({{"scale", 0}})).find("/scale") != std::string::npos);
    CHECK(error(Json::object({{"upAxis", "w"}})).find("/upAxis") != std::string::npos);
    CHECK(error(Json::object({{"upAxis", "y"}, {"frontAxis", "-y"}})).find("/frontAxis") != std::string::npos);
    CHECK(error(Json::object({{"skip", Json::array({"animation"})}})).find("/skip/0") != std::string::npos);
    // ...and the reader says the same to whoever calls it without the schema.
    ImportRequest request;
    request.upAxis = "w";
    CHECK(refusal(bytes, request).find("'w' is not an axis") != std::string::npos);
    request.upAxis.clear();
    request.skip = {"animation"};
    CHECK(refusal(bytes, request).find("Did you mean \"animations\"") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/leg.glb"));

    const Json r =
        p.ok("assets.import",
             Json::object({{"source", fs::path_to_utf8(fbx)}, {"skip", Json::array({"animations", "skins"})}}));
    CHECK(r["details"]["clips"].empty());
    CHECK(r["details"]["skins"] == 0);
    CHECK(r["details"]["version"] == "7.4");
    CHECK(p.exists("assets/models/leg.glb"));
    CHECK(p.manifest().dump().find("assets/models/leg.glb") != std::string::npos);
}

TEST_CASE("fbx: what is not imported is named, and the rest still is") {
    Fbx f;
    triangle(f, f.model("M"));
    f.add("Constraint", "aim", "Aim");
    f.add("Geometry", "path", "NurbsCurve");
    f.add("Cache", "cloth", "");
    const ImportOutput out = convert(f.binary());
    CHECK(warned(out, "1 constraints"));
    CHECK(warned(out, "NURBS and patches (NurbsCurve)"));
    CHECK(warned(out, "external vertex caches"));
    CHECK(out.details["meshes"] == 1);
}

TEST_CASE("fbx: old, encrypted, damaged and hostile files are refused with the reason") {
    Fbx f = cube();
    CHECK(refusal({'h', 'e', 'l', 'l', 'o'}).find("not an FBX file") != std::string::npos);
    f.version = 6100;
    const std::string old = refusal(f.binary());
    CHECK(old.find("this is FBX 6.1") != std::string::npos);
    CHECK(old.find("Export it again") != std::string::npos);
    const std::string oldText = "; FBX 6.1.0 project file\nFBXHeaderExtension:  {\n}\n";
    CHECK(refusal({oldText.begin(), oldText.end()}).find("ASCII FBX 6.1") != std::string::npos);
    f.version = 7400;
    f.header = {one("EncryptionType", 1)};
    CHECK(refusal(f.binary()).find("encrypted") != std::string::npos);
    CHECK(refusal(f.ascii()).find("encrypted") != std::string::npos);
    f.header.clear();

    // Cut anywhere: an error or, when only the footer is gone, the whole scene. Never a read past the end.
    for (const std::vector<std::uint8_t>& whole : {f.binary(), f.binary(true), f.ascii()}) {
        std::size_t refused = 0;
        for (std::size_t n = 0; n < whole.size(); n += 7) {
            const std::vector<std::uint8_t> cut(whole.begin(), whole.begin() + std::ptrdiff_t(n));
            ImportRequest request;
            request.source = "cut.fbx";
            request.dest = "assets/cut.glb";
            if (!import_fbx_bytes(cut, request).ok()) ++refused;
        }
        CHECK(refused > whole.size() / 7 - 12);
    }
    std::vector<std::uint8_t> half = f.binary();
    half.resize(half.size() / 2);
    CHECK(refusal(half).find("at byte") != std::string::npos);

    // An array that says it holds 4 billion numbers.
    std::vector<std::uint8_t> huge = f.binary();
    const std::string marker = "Vertices";
    const auto at = std::search(huge.begin(), huge.end(), marker.begin(), marker.end());
    REQUIRE(at != huge.end());
    REQUIRE(*(at + 8) == 'd');
    std::fill(at + 9, at + 13, std::uint8_t(0xFF));
    CHECK(!refusal(huge).empty());

    ImportRequest tight;
    tight.limits.maxNodes = 2;
    CHECK(refusal(f.binary(), tight).find("maxNodes") != std::string::npos);

    Fbx loop;
    const std::int64_t a = loop.add("Model", "A", "Mesh"), b = loop.add("Model", "B", "Mesh");
    loop.link(a, b);
    loop.link(b, a);
    CHECK(refusal(loop.binary()).find("form a cycle") != std::string::npos);

    Fbx nothing;
    nothing.add("Material", "alone", "");
    CHECK(refusal(nothing.binary()).find("there is no node") != std::string::npos);

    Fbx dangling = cube();
    dangling.link(99999, 0);
    CHECK(warned(convert(dangling.binary()), "name an object that is not in the file"));
}

TEST_CASE("fbx: automatic tangents are worked out from the neighbouring keys, not read from the stored floats") {
    constexpr int kAuto = 0x100, kIndependent = 0x2000, kUser = 0x400, kWeighted = 0x03000000;
    // 0x0D050D05 is the pair of weights 3333/9999: stored as an auto bias it is a tiny number that changes nothing.
    const float thirds = std::bit_cast<float>(0x0D050D05u);
    auto curve = [](Keys keys) {
        Fbx f;
        f.settings = {prop("UnitScaleFactor", 100)};
        const std::int64_t m = f.model("M");
        triangle(f, m, {0, 0, 0, 1, 0, 0, 0, 1, 0});
        animate(f, take(f, "T").layer, m, "Lcl Translation", {std::move(keys)});
        return f;
    };
    auto x = [](const Fbx& f, float time, bool ascii = false) {
        return corners(convert(ascii ? f.ascii() : f.binary()), 0, time)[0].x;
    };
    const Fbx a = curve({"d|X", {0, 1}, {0, 1}, kCubic | kAuto | kIndependent, std::vector<float>{0, 0, thirds, 0}});
    CHECK(std::fabs(x(a, 0.25f) - 0.25f) < 1e-5f);  // both ends have the slope of the chord
    CHECK(std::fabs(x(a, 0.25f, true) - 0.25f) < 1e-5f);

    // Slopes 1, 2 and 3.
    const Fbx b = curve({"d|X", {0, 1, 2}, {0, 1, 4}, kCubic | kAuto | kIndependent});
    CHECK(std::fabs(x(b, 0.5f) - 0.375f) < 1e-5f);
    CHECK(std::fabs(x(b, 1.5f) - 2.375f) < 1e-5f);

    // Keys at uneven times without "time independent": the middle slope is 0.75.
    const Fbx c = curve({"d|X", {0, 1, 3}, {0, 1, 2}, kCubic | kAuto});
    CHECK(std::fabs(x(c, 0.5f) - 0.53125f) < 1e-5f);

    // Weights in ASCII: the whole number of their bits, or the text of the tiny float with those bits.
    const int user = kCubic | kUser | kWeighted;
    const Fbx whole = curve({"d|X", {0, 1}, {0, 1}, user, std::vector<double>{0, 0, 218434821, 0}});
    CHECK(std::fabs(x(whole, 0.25f, true) - 0.15625f) < 1e-5f);
    const Fbx text = curve({"d|X", {0, 1}, {0, 1}, user, std::vector<float>{0, 0, thirds, 0}});
    CHECK(std::fabs(x(text, 0.25f, true) - 0.15625f) < 1e-5f);
    CHECK(std::fabs(x(text, 0.25f) - 0.15625f) < 1e-5f);
}

TEST_CASE("fbx: the time unit a newer header chooses, and frame rates up to 240") {
    auto clip = [](std::vector<Rec> header, std::int64_t second, std::vector<Rec> settings = {}) {
        Fbx f;
        f.header = std::move(header);
        f.settings = std::move(settings);
        const std::int64_t m = f.model("M");
        triangle(f, m);
        Keys keys{"d|X", {0, 1}, {0, 1}, kLinear};
        keys.second = second;
        animate(f, take(f, "T").layer, m, "Lcl Translation", {keys});
        return convert(f.binary()).details;
    };
    auto header = [](int definition) {
        return std::vector<Rec>{one("FBXHeaderVersion", 1004), group("OtherFlags", {one("TCDefinition", definition)})};
    };
    CHECK(clip(header(0), 141120000)["clips"][0]["duration"] == 1.0);
    CHECK(clip(header(127), kSecond)["clips"][0]["duration"] == 1.0);
    CHECK(clip({}, kSecond)["clips"][0]["duration"] == 1.0);
    const Json fast = clip({}, kSecond, {prop("TimeMode", 14), prop("CustomFrameRate", 1000)});
    CHECK(fast["frameRate"] == 240.0);
}

TEST_CASE("fbx: ASCII entities, base64 cut into several strings and arrays of bytes") {
    Fbx f;
    triangle(f, f.model("a&quot;b"));
    triangle(f, f.model("R&D &amp;"));
    const std::int64_t painted = f.model("W");
    triangle(f, painted);
    const std::int64_t wall = f.add("Material", "wall", "");
    f.link(wall, painted);
    const std::string red = png_string(make_image(2, 2, {255, 0, 0, 255}));
    const std::int64_t t = f.add("Texture", "t", "", {one("RelativeFilename", std::string("red.png"))});
    f.link(t, wall, "DiffuseColor");
    // Cut where each half needs its own padding.
    f.link(f.add("Video", "v", "Clip", {{"Content", {Blob{red.substr(0, 10)}, Blob{red.substr(10)}}, {}}}), t);

    const ImportOutput out = convert(f.ascii());
    const Cgltf file = parse(out.files.front().bytes);
    auto named = [&](const std::string& name) {
        return std::any_of(file->nodes, file->nodes + file->nodes_count, [&](const cgltf_node& n) {
            std::string decoded = n.name ? n.name : "";  // cgltf keeps the JSON escapes of a name
            decoded.resize(cgltf_decode_string(decoded.data()));
            return decoded == name;
        });
    };
    CHECK(named("a\"b"));
    CHECK(named("R&D &amp;"));
    REQUIRE(out.files.size() == 2);
    CHECK(std::string(out.files[1].bytes.begin(), out.files[1].bytes.end()) == red);

    Fbx bytes;
    triangle(bytes, bytes.model("M"));
    bytes.add("Thing", "x", "", {one("Flags", std::vector<std::int8_t>{1, -1, 0})});
    CHECK(convert(bytes.binary()).details["meshes"] == 1);
}

TEST_CASE("fbx: a camera by focal length, the default aperture, rotation limits, InheritType and old light names") {
    auto camera = [](std::vector<Rec> lines) {
        Fbx f;
        const std::int64_t eye = f.model("Eye", "Camera");
        f.link(f.add("NodeAttribute", "eye", "Camera", {props(std::move(lines))}), eye);
        const ImportOutput out = convert(f.binary());
        const Cgltf file = parse(out.files.front().bytes);
        REQUIRE(file->cameras_count == 1);
        return double(file->cameras[0].data.perspective.yfov) * 57.29577951308232;
    };
    CHECK(std::fabs(camera({prop("ApertureMode", 3), prop("FocalLength", 100), prop("FilmHeight", 0.94488),
                            prop("FieldOfView", 40)}) -
                    13.69) < 0.01);
    CHECK(std::fabs(camera({prop("FieldOfView", 40), prop("AspectWidth", 2), prop("AspectHeight", 1)}) - 40) < 1e-4);

    auto turned = [](double limitOnly) {
        Fbx f;
        const std::int64_t m = f.model(
            "M", "Mesh",
            {prop("RotationActive", 1), prop("RotationSpaceForLimitOnly", limitOnly), prop("PreRotation", -90, 0, 0)});
        triangle(f, m);
        return corners(convert(f.binary()));
    };
    check_triangle(turned(1), {{{0, 0, 0}, {1, 0, 0}, {0, 1, 0}}});
    check_triangle(turned(0), {{{0, 0, 0}, {1, 0, 0}, {0, 0, -1}}});

    // No InheritType anywhere is 0 (RrSs), which glTF cannot say under a parent with a non-uniform scale.
    Fbx scaled;
    const std::int64_t wide = scaled.model("Wide", "Null", {prop("Lcl Scaling", 2, 1, 1)});
    triangle(scaled, scaled.model("M", "Mesh", {prop("Lcl Rotation", 0, 0, 90)}, wide));
    CHECK(warned(convert(scaled.binary()), "with InheritType RrSs"));

    Fbx old;
    const std::int64_t lamp = old.model("Lamp", "Light");
    old.link(old.add("NodeAttribute", "lamp", "Light",
                     {props({prop("LightType", 2), prop("Cone angle", 60), prop("HotSpot", 30)})}),
             lamp);
    const ImportOutput out = convert(old.binary());
    const Cgltf file = parse(out.files.front().bytes);
    REQUIRE(file->lights_count == 1);
    CHECK(file->lights[0].spot_outer_cone_angle == doctest::Approx(0.5235988f));
    CHECK(file->lights[0].spot_inner_cone_angle == doctest::Approx(0.2617994f));
}

TEST_CASE("fbx: without normals, the file's smoothing by polygon or by edge says where the hard edges are") {
    // Two quads that fold along the edge from point 1 to point 2: 6 vertices when smooth, 8 when the edge is hard.
    auto vertices = [](const std::string& mapping, Val smoothing) {
        Fbx f;
        std::vector<Rec> layers;
        if (!mapping.empty())
            layers.push_back({"LayerElementSmoothing",
                              {0},
                              {one("MappingInformationType", mapping), one("Smoothing", std::move(smoothing))}});
        const std::int64_t shape = geometry(f, f.model("M"), {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 2, 0, 1, 2, 1, 1},
                                            {{0, 1, 2, 3}, {1, 4, 5, 2}}, std::move(layers));
        for (Rec& object : f.objects)
            if (std::get<std::int64_t>(object.values[0]) == shape)
                object.kids.push_back(one("Edges", std::vector<int>{0, 1, 2, 3, 4, 5, 6}));
        const ImportOutput out = convert(f.binary());
        const Cgltf file = parse(out.files.front().bytes);
        return file->meshes[0].primitives[0].attributes[0].data->count;
    };
    CHECK(vertices("", std::vector<int>{}) == 6);
    CHECK(vertices("ByPolygon", std::vector<int>{1, 1}) == 6);
    CHECK(vertices("ByPolygon", std::vector<int>{1, 2}) == 8);
    CHECK(vertices("ByEdge", std::vector<std::int8_t>{1, 1, 1, 1, 1, 1, 1}) == 6);
    CHECK(vertices("ByEdge", std::vector<std::int8_t>{1, 0, 1, 1, 1, 1, 1}) == 8);
    CHECK(vertices("AllSame", std::vector<int>{0}) == 8);
}

TEST_CASE("fbx: a mesh without uvs or without normals is still a valid .glb") {
    Fbx plain;
    triangle(plain, plain.model("M"));
    const ImportOutput bare = convert(plain.binary());
    const Cgltf a = parse(bare.files.front().bytes);
    CHECK(attribute(a->meshes[0].primitives[0], "TEXCOORD_0").empty());
    CHECK(attribute(a->meshes[0].primitives[0], "NORMAL").size() == 9);

    Fbx mapped;
    geometry(mapped, mapped.model("M"), {0, 0, 0, 1, 0, 0, 0, 1, 0}, {{0, 1, 2}},
             {layer("LayerElementUV", "ByPolygonVertex", "UV", {0, 0, 1, 0, 0, 1})});
    const ImportOutput uv = convert(mapped.binary());
    const Cgltf b = parse(uv.files.front().bytes);
    CHECK(attribute(b->meshes[0].primitives[0], "TEXCOORD_0").size() == 6);
    CHECK(attribute(b->meshes[0].primitives[0], "NORMAL").size() == 9);

    // The editable mesh's writer leaves out what a mesh does not have.
    MeshData mesh;
    mesh.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    mesh.indices = {0, 1, 2};
    MeshSubmesh sub;
    sub.count = 3;
    mesh.submeshes.push_back(sub);
    auto glb = mesh_to_glb(mesh, "assets/bare.glb");
    REQUIRE_MESSAGE(glb.ok(), glb.error().message);
    const Cgltf c = parse(*glb);
    CHECK(c->meshes[0].primitives[0].attributes_count == 1);
}

TEST_CASE("fbx: a map that does not load changes none of the material's numbers") {
    TempDir source;
    write_all(source.path / "there.png", png_string(make_image(2, 2, {128, 128, 128, 255})));
    auto material = [&](std::vector<Rec> lines, const std::vector<std::pair<std::string, std::string>>& maps) {
        Fbx f;
        const std::int64_t m = f.model("M");
        triangle(f, m);
        const std::int64_t wall = f.add("Material", "wall", "", {props(std::move(lines))});
        f.link(wall, m);
        for (const auto& [property, file] : maps)
            f.link(f.add("Texture", "t", "", {one("RelativeFilename", file)}), wall, property);
        ImportRequest request;
        request.source = source.path / "room.fbx";
        return convert(f.binary(), request);
    };
    const ImportOutput lost = material({prop("Maya|roughness", 0.25)}, {{"EmissiveColor", "no_e.png"},
                                                                        {"Maya|metalness", "no_m.png"},
                                                                        {"Maya|roughness", "no_r.png"},
                                                                        {"TransparentColor", "no_o.png"}});
    const Cgltf a = parse(lost.files.front().bytes);
    const cgltf_material& flat = a->materials[0];
    CHECK(flat.emissive_factor[0] == 0.0f);
    CHECK(flat.pbr_metallic_roughness.metallic_factor == 0.0f);
    CHECK(flat.pbr_metallic_roughness.roughness_factor == 0.25f);
    CHECK(flat.pbr_metallic_roughness.base_color_factor[3] == 1.0f);
    CHECK(flat.alpha_mode == cgltf_alpha_mode_opaque);

    // The color picture is missing and the opacity map is there: the color is the one the material records.
    const ImportOutput cut = material({prop("Maya|base_color", 1, 0, 0)},
                                      {{"Maya|base_color", "no_c.png"}, {"TransparentColor", "there.png"}});
    const Cgltf b = parse(cut.files.front().bytes);
    const cgltf_material& red = b->materials[0];
    CHECK(red.pbr_metallic_roughness.base_color_factor[0] == 1.0f);
    CHECK(red.pbr_metallic_roughness.base_color_factor[1] == 0.0f);
    CHECK(red.alpha_mode == cgltf_alpha_mode_blend);

    // A packed picture with only the roughness in it: the metalness stays the material's number.
    const ImportOutput half =
        material({prop("Maya|metalness", 0)}, {{"Maya|roughness", "there.png"}, {"Maya|metalness", "no_m.png"}});
    const Cgltf c = parse(half.files.front().bytes);
    REQUIRE(c->materials[0].pbr_metallic_roughness.metallic_roughness_texture.texture);
    CHECK(c->materials[0].pbr_metallic_roughness.metallic_factor == 0.0f);
    CHECK(c->materials[0].pbr_metallic_roughness.roughness_factor == 1.0f);
}

TEST_CASE("fbx: the material names of the PBR materials of other programs, and the switches of their maps") {
    TempDir source;
    write_all(source.path / "there.png", png_string(make_image(2, 2, {128, 128, 128, 255})));
    auto material = [&](std::vector<Rec> lines, const std::string& map = "") {
        Fbx f;
        const std::int64_t m = f.model("M");
        triangle(f, m);
        const std::int64_t wall = f.add("Material", "wall", "", {props(std::move(lines))});
        f.link(wall, m);
        if (!map.empty())
            f.link(f.add("Texture", "t", "", {one("RelativeFilename", std::string("there.png"))}), wall, map);
        ImportRequest request;
        request.source = source.path / "room.fbx";
        const ImportOutput out = convert(f.binary(), request);
        const Cgltf file = parse(out.files.front().bytes);
        const cgltf_material& got = file->materials[0];
        const cgltf_pbr_metallic_roughness& pbr = got.pbr_metallic_roughness;
        return std::array<double, 6>{double(pbr.base_color_factor[0]), double(pbr.base_color_factor[1]),
                                     double(pbr.base_color_factor[2]), double(pbr.metallic_factor),
                                     double(pbr.roughness_factor),     pbr.base_color_texture.texture ? 1.0 : 0.0};
    };
    using Six = std::array<double, 6>;
    CHECK(material({prop("Maya|base_color", 1, 0, 0), prop("Maya|metallic", 1), prop("Maya|roughness", 0.25)}) ==
          Six{1, 0, 0, 1, 0.25, 0});
    CHECK(material({prop("3dsMax|main|base_color", 0, 1, 0), prop("3dsMax|main|metalness", 1),
                    prop("3dsMax|main|roughness", 0.5)}) == Six{0, 1, 0, 1, 0.5, 0});
    CHECK(material({prop("Maya|base_color", 1, 0, 0), prop("Maya|use_color_map", 0)}, "Maya|TEX_color_map") ==
          Six{1, 0, 0, 0, 1, 0});
    CHECK(material({prop("Maya|use_color_map", 1)}, "Maya|TEX_color_map")[5] == 1);
}

TEST_CASE("fbx: texture paths stay near the FBX, and one picture is written once") {
    TempDir source;
    const std::filesystem::path root = source.path;
    std::filesystem::create_directories(root / "files" / "models");
    std::filesystem::create_directories(root / "files" / "textures");
    const std::string red = png_string(make_image(2, 2, {255, 0, 0, 255}));
    write_all(root / "files" / "textures" / "x.png", red);
    write_all(root / "outside.png", png_string(make_image(2, 2, {0, 0, 255, 255})));
    Fbx f;
    const std::int64_t m = f.model("M");
    triangle(f, m);
    const std::int64_t wall = f.add("Material", "wall", "");
    f.link(wall, m);
    auto texture = [&](const std::string& relative, const std::string& property) {
        f.link(f.add("Texture", "t", "", {one("RelativeFilename", relative)}), wall, property);
    };
    texture("..\\textures\\x.png", "DiffuseColor");
    texture("../textures/x.png", "EmissiveColor");  // a second Texture object of the same file
    texture("..\\..\\outside.png", "NormalMap");
    ImportRequest request;
    request.source = root / "files" / "models" / "room.fbx";
    const ImportOutput out = convert(f.binary(), request);
    REQUIRE(out.files.size() == 2);
    CHECK(out.files[1].path == "assets/models/x.png");
    CHECK(std::string(out.files[1].bytes.begin(), out.files[1].bytes.end()) == red);
    CHECK(warned(out, "leads far from the FBX"));
    REQUIRE(out.details["missingTextures"].size() == 1);
    CHECK(out.details["missingTextures"][0] == "outside.png");

    // "C:near.png" is relative to a drive's own folder on Windows: only the name counts, next to the FBX.
    write_all(root / "files" / "models" / "near.png", red);
    Fbx g;
    const std::int64_t other = g.model("M");
    triangle(g, other);
    const std::int64_t tiles = g.add("Material", "floor", "");
    g.link(tiles, other);
    g.link(g.add("Texture", "t", "", {one("FileName", std::string("C:near.png"))}), tiles, "DiffuseColor");
    const ImportOutput beside = convert(g.binary(), request);
    REQUIRE(beside.files.size() == 2);
    CHECK(beside.files[1].path == "assets/models/near.png");
}

TEST_CASE("fbx: animated cameras are named, and a mesh under an animated visibility keeps its switch") {
    Fbx f;
    const std::int64_t rig = f.model("Rig", "Null", {prop("Visibility", 0)});
    triangle(f, f.model("Child", "Mesh", {}, rig));
    f.model("Eye", "Camera", {}, rig);
    const Take t = take(f, "Show");
    animate(f, t.layer, rig, "Visibility", {{"d|Visibility", {0, 0.5}, {0, 1}, kConstant}});
    animate(f, t.layer, rig, "Lcl Translation", {{"d|X", {0, 1}, {0, 0}, kLinear}});
    const ImportOutput out = convert(f.binary());
    CHECK(out.details["meshes"] == 1);
    CHECK(warned(out, "Camera 'Eye' is animated (itself or a node above it)"));
    for (const Vec3 v : corners(out, 0, 0.25f)) check_at(v, 0, 0, 0);
    check_triangle(corners(out, 0, 0.75f), {{{0, 0, 0}, {1, 0, 0}, {0, 1, 0}}});
}

TEST_CASE("fbx: names that are not UTF-8 do not break the report") {
    Fbx f;
    const std::int64_t m = f.model("M");
    triangle(f, m);
    f.add("Geometry", "path", "Nurbs\xff");
    animate(f, take(f, "T").layer, m, "Bad\xffProperty", {{"d|X", {0, 1}, {0, 1}, kLinear}});
    const std::int64_t wall = f.add("Material", "wall", "");
    f.link(wall, m);
    f.link(f.add("Texture", "t", ""), wall, "Odd\xffSlot");
    const ImportOutput out = convert(f.binary());
    CHECK(warned(out, "Nurbs_"));
    CHECK(warned(out, "'Bad_Property'"));
    CHECK(warned(out, "'Odd_Slot'"));
    CHECK_NOTHROW(Json(out.warnings).dump());
    CHECK_NOTHROW(out.details.dump());
}

TEST_CASE("fbx: repeated connections, many shapes, equal names and many large polygons cost what they should") {
    auto shapes = [](int channels, int links, const std::string& name) {
        Fbx f;
        const std::int64_t shape = triangle(f, f.model("M"));
        const std::int64_t all = f.add("Deformer", "shapes", "BlendShape");
        f.link(all, shape);
        for (int i = 0; i < channels; ++i) {
            const std::int64_t c = f.add("Deformer", name, "BlendShapeChannel");
            f.link(c, all);
            const std::int64_t target =
                f.add("Geometry", "", "Shape",
                      {one("Indexes", std::vector<int>{0}), one("Vertices", std::vector<double>{0, 0, 1})});
            for (int k = 0; k < links; ++k) f.link(target, c);
        }
        return f;
    };
    CHECK(convert(shapes(1, 500, "once").binary()).details["morphTargets"] == 1);

    const ImportOutput three = convert(shapes(3, 1, "smile").binary());
    const Cgltf file = parse(three.files.front().bytes);
    REQUIRE(file->meshes[0].target_names_count == 3);
    CHECK(std::string(file->meshes[0].target_names[0]) == "smile");
    CHECK(std::string(file->meshes[0].target_names[1]) == "smile_2");
    CHECK(std::string(file->meshes[0].target_names[2]) == "smile_3");

    // 50 shapes of 3 vertices take 3600 bytes of deltas: the limit is met before they are copied.
    ImportRequest tight;
    tight.limits.maxDecompressedBytes = 2000;
    CHECK(refusal(shapes(50, 1, "s").binary(), tight).find("maxDecompressedBytes") != std::string::npos);

    // Three convex polygons of 2048 corners (on a parabola): two are clipped, the third is filled as a fan.
    Fbx big;
    std::vector<double> points;
    std::vector<int> outline;
    for (int i = 0; i < 2048; ++i) {
        points.insert(points.end(), {double(i), double(i) * double(i) / 1000.0, 0});
        outline.push_back(i);
    }
    geometry(big, big.model("M"), points, {outline, outline, outline});
    const ImportOutput out = convert(big.binary());
    CHECK(warned(out, "more than the importer triangulates"));
    CHECK(out.details["meshes"] == 1);
}
