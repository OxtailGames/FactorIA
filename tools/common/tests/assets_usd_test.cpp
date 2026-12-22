// The USD readers and their composition (assets_usd.cpp, usd_*.cpp). Every file here is written by this test (texts, a
// little .usdc writer and a zip writer that share no code with the readers): no file made by a real program is part of
// these tests.
#include <cgltf.h>
#include <doctest.h>

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <format>
#include <memory>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/core/strings.h"
#include "usd_import.h"

using namespace fa;
using namespace fa::testing;
using fa::assets_detail::import_usd_bytes;
using fa::assets_detail::ImportOutput;
using fa::assets_detail::ImportRequest;

namespace {

using Bytes = std::vector<std::uint8_t>;

Bytes bytes_of(const std::string& text) { return Bytes(text.begin(), text.end()); }

// The composed stage of a text, as the scene the .glb is written from. `root` is where other files are looked for.
Result<usd::Built> build(const std::string& text, usd::Options options = {}, ImportLimits limits = {},
                         const std::filesystem::path& root = {}) {
    usd::Budget budget{limits};
    usd::Files files(root, budget);
    auto opened = files.open(std::make_shared<const Bytes>(bytes_of(text)), usd::Anchor{nullptr, ""}, "test.usda",
                             "file:test.usda");
    if (!opened.ok()) return opened.error();
    return usd::build_scene(files, budget, *opened, options, "test.usda");
}

usd::Built built(const std::string& text, usd::Options options = {}, const std::filesystem::path& root = {}) {
    auto r = build(text, std::move(options), {}, root);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message + " " + r.error().hint));
    return std::move(*r);
}

// A layer in metres with Y up, so that numbers come through as written.
std::string layer(const std::string& body, const std::string& more = "") {
    return "#usda 1.0\n(\n    metersPerUnit = 1\n    upAxis = \"Y\"\n" + more + ")\n" + body;
}

const GltfSceneNode& node(const usd::Built& b, const std::string& name) {
    for (const GltfSceneNode& n : b.scene.nodes)
        if (n.name == name) return n;
    FAIL("no node " << name);
    return b.scene.nodes.front();
}

bool has_node(const usd::Built& b, const std::string& name) {
    return std::any_of(b.scene.nodes.begin(), b.scene.nodes.end(),
                       [&](const GltfSceneNode& n) { return n.name == name; });
}

void check_vec(const Vec3& v, float x, float y, float z) {
    CHECK(v.x == doctest::Approx(x).epsilon(1e-5));
    CHECK(v.y == doctest::Approx(y).epsilon(1e-5));
    CHECK(v.z == doctest::Approx(z).epsilon(1e-5));
}

bool warns(const usd::Built& b, const std::string& needle) {
    return std::any_of(b.warnings.begin(), b.warnings.end(),
                       [&](const std::string& w) { return w.find(needle) != std::string::npos; });
}

// The area of each triangle of a mesh in the XY plane, with its sign (positive: counter-clockwise).
std::vector<double> areas(const MeshData& m) {
    std::vector<double> out;
    auto at = [&](std::size_t corner, int axis) {
        return double(m.positions[std::size_t(m.indices[corner]) * 3 + std::size_t(axis)]);
    };
    for (std::size_t i = 0; i + 2 < m.indices.size(); i += 3)
        out.push_back(0.5 * ((at(i + 1, 0) - at(i, 0)) * (at(i + 2, 1) - at(i, 1)) -
                             (at(i + 1, 1) - at(i, 1)) * (at(i + 2, 0) - at(i, 0))));
    return out;
}

const char* kTriangle = R"(
        int[] faceVertexCounts = [3]
        int[] faceVertexIndices = [0, 1, 2]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]
)";

std::string triangle(const std::string& name, const std::string& more = "") {
    return "def Mesh \"" + name + "\"\n{" + kTriangle + more + "}\n";
}

ImportRequest request(const std::string& source = "model.usda") {
    ImportRequest r;
    r.source = source;
    r.dest = "assets/models/model.glb";
    return r;
}

// ---- a .usdc writer ---------------------------------------------------------------------------------------------

void put(std::string& out, std::uint64_t v, int bytes) {
    for (int i = 0; i < bytes; ++i) out += char((v >> (8 * i)) & 0xFF);
}

// An LZ4 block of literals only, after the "one block" chunk byte.
std::string pack(const std::string& data) {
    std::string out(1, '\0');
    const std::size_t n = data.size();
    out += char(std::min<std::size_t>(n, 15) << 4);
    if (n >= 15) {
        std::size_t rest = n - 15;
        for (; rest >= 255; rest -= 255) out += char(255);
        out += char(rest);
    }
    return out + data;
}

// The integer coding with no common value: every difference in 32 bits.
std::string ints(const std::vector<std::int64_t>& values) {
    std::string plain;
    put(plain, 0, 4);
    plain.append((values.size() * 2 + 7) / 8, char(0xFF));
    std::int64_t previous = 0;
    for (const std::int64_t v : values) {
        put(plain, std::uint64_t(v - previous), 4);
        previous = v;
    }
    const std::string packed = pack(plain);
    std::string out;
    put(out, packed.size(), 8);
    return out + packed;
}

enum : int {
    kInt = 3,
    kFloat = 8,
    kDouble = 9,
    kString = 10,
    kToken = 11,
    kVec3f = 24,
    kVec3d = 23,
    kReferences = 35,
    kSpecifier = 42,
    kTimeSamples = 46,
    kDoubles = 48,
};

struct Crate {
    struct Node {
        std::string name;
        bool property = false;
        int form = 6;  // 6 prim, 1 attribute, 8 relationship
        std::vector<std::pair<std::string, std::uint64_t>> fields;
        std::vector<Node> children;
    };

    std::string data = std::string(88, '\0');
    std::vector<std::string> tokens, strings;

    std::uint64_t token(const std::string& s) {
        const auto it = std::find(tokens.begin(), tokens.end(), s);
        if (it != tokens.end()) return std::uint64_t(it - tokens.begin());
        tokens.push_back(s);
        return tokens.size() - 1;
    }
    static std::uint64_t rep(int type, std::uint64_t payload, std::uint64_t flags = 0) {
        return flags | (std::uint64_t(type) << 48) | payload;
    }
    static constexpr std::uint64_t kArray = 1ull << 63, kInlined = 1ull << 62, kCompressed = 1ull << 61;

    std::uint64_t inline_token(const std::string& s) { return rep(kToken, token(s), kInlined); }
    std::uint64_t inline_float(int type, float f) { return rep(type, std::bit_cast<std::uint32_t>(f), kInlined); }
    std::uint64_t specifier_def() { return rep(kSpecifier, 0, kInlined); }

    // Writes `bytes` into the value area and gives where they are.
    std::uint64_t blob(const std::string& bytes) {
        const std::uint64_t at = data.size();
        data += bytes;
        return at;
    }
    std::uint64_t vec3d(double x, double y, double z) {
        std::string b;
        for (const double v : {x, y, z}) put(b, std::bit_cast<std::uint64_t>(v), 8);
        return rep(kVec3d, blob(b));
    }
    std::uint64_t vec3f_array(const std::vector<float>& values) {
        std::string b;
        put(b, values.size() / 3, 8);
        for (const float v : values) put(b, std::bit_cast<std::uint32_t>(v), 4);
        return rep(kVec3f, blob(b), kArray);
    }
    std::uint64_t int_array(const std::vector<std::int64_t>& values) {
        std::string b;
        put(b, values.size(), 8);
        if (values.size() >= 16) return rep(kInt, blob(b + ints(values)), kArray | kCompressed);
        for (const std::int64_t v : values) put(b, std::uint64_t(v), 4);
        return rep(kInt, blob(b), kArray);
    }
    std::uint64_t token_array(const std::vector<std::string>& values) {
        std::string b;
        put(b, values.size(), 8);
        for (const std::string& v : values) put(b, token(v), 4);
        return rep(kToken, blob(b), kArray);
    }
    // An explicit list of one reference to a prim of the same layer, by its index in the path table.
    std::uint64_t internal_reference(std::uint32_t path) {
        std::string b;
        b += char(0x3);
        put(b, 1, 8);
        put(b, strings.size(), 4);  // the empty asset
        strings.push_back("");
        put(b, path, 4);
        put(b, std::bit_cast<std::uint64_t>(0.0), 8);
        put(b, std::bit_cast<std::uint64_t>(1.0), 8);
        put(b, 0, 8);  // no custom data
        return rep(kReferences, blob(b));
    }
    std::uint64_t samples(const std::vector<std::pair<double, std::uint64_t>>& values) {
        std::string times;
        put(times, values.size(), 8);
        for (const auto& [t, v] : values) put(times, std::bit_cast<std::uint64_t>(t), 8);
        const std::uint64_t timesRep = rep(kDoubles, blob(times));
        std::string b;
        put(b, 8, 8);
        put(b, timesRep, 8);
        put(b, 8, 8);
        put(b, values.size(), 8);
        for (const auto& [t, v] : values) put(b, v, 8);
        return rep(kTimeSamples, blob(b));
    }

    Bytes finish(const Node& root) {
        // The tree, depth first.
        std::vector<std::int64_t> paths, elements, jumps, sets, forms, fieldTokens, fieldSets;
        std::string reps;
        auto walk = [&](auto&& self, const Node& n, bool sibling) -> std::size_t {
            const std::size_t at = paths.size();
            paths.push_back(std::int64_t(at));
            elements.push_back(at == 0 ? 0 : (n.property ? -std::int64_t(token(n.name)) : std::int64_t(token(n.name))));
            jumps.push_back(0);
            sets.push_back(std::int64_t(fieldSets.size()));
            forms.push_back(at == 0 ? 7 : n.form);
            for (const auto& [name, value] : n.fields) {
                fieldSets.push_back(std::int64_t(fieldTokens.size()));
                fieldTokens.push_back(std::int64_t(token(name)));
                put(reps, value, 8);
            }
            fieldSets.push_back(-1);
            std::size_t size = 1;
            for (std::size_t i = 0; i < n.children.size(); ++i)
                size += self(self, n.children[i], i + 1 < n.children.size());
            jumps[at] = !n.children.empty() ? (sibling ? std::int64_t(size) : -1) : (sibling ? 0 : -2);
            return size;
        };
        token("-");  // token 0 is never a property name (a negative zero would not say so)
        walk(walk, root, false);

        std::vector<std::pair<std::string, std::string>> sections;
        std::string text;
        for (const std::string& t : tokens) text += t + '\0';
        const std::string packedText = pack(text);
        std::string s;
        put(s, tokens.size(), 8);
        put(s, text.size(), 8);
        put(s, packedText.size(), 8);
        sections.emplace_back("TOKENS", s + packedText);
        s.clear();
        put(s, strings.size(), 8);
        for (const std::string& t : strings) put(s, token_index(t), 4);
        sections.emplace_back("STRINGS", s);
        s.clear();
        put(s, fieldTokens.size(), 8);
        s += ints(fieldTokens);
        const std::string packedReps = pack(reps);
        put(s, packedReps.size(), 8);
        sections.emplace_back("FIELDS", s + packedReps);
        s.clear();
        put(s, fieldSets.size(), 8);
        sections.emplace_back("FIELDSETS", s + ints(fieldSets));
        s.clear();
        put(s, paths.size(), 8);
        put(s, paths.size(), 8);
        sections.emplace_back("PATHS", s + ints(paths) + ints(elements) + ints(jumps));
        s.clear();
        put(s, paths.size(), 8);
        sections.emplace_back("SPECS", s + ints(paths) + ints(sets) + ints(forms));

        std::string toc;
        put(toc, sections.size(), 8);
        for (const auto& [name, body] : sections) {
            std::string padded = name;
            padded.resize(16, '\0');
            toc += padded;
            put(toc, data.size(), 8);
            put(toc, body.size(), 8);
            data += body;
        }
        std::string head = "PXR-USDC";
        head += char(0);
        head += char(8);
        head += char(0);
        head.resize(16, '\0');
        put(head, data.size(), 8);
        std::memcpy(data.data(), head.data(), head.size());
        data += toc;
        return bytes_of(data);
    }
    // The tokens of the string table are written before the token section is (the empty string).
    std::uint64_t token_index(const std::string& s) const {
        return std::uint64_t(std::find(tokens.begin(), tokens.end(), s) - tokens.begin());
    }
};

// The same small stage as a text and as a crate: a moved Xform with a mesh of six triangles, and a second prim that
// references the mesh.
const char* kPairText = R"(#usda 1.0
(
    metersPerUnit = 1
    upAxis = "Y"
)
def Xform "World" (
    displayName = "The World"
)
{
    double3 xformOp:translate = (1, 2, 3)
    uniform token[] xformOpOrder = ["xformOp:translate"]
    def Mesh "Fan"
    {
        int[] faceVertexCounts = [3, 3, 3, 3, 3, 3]
        int[] faceVertexIndices = [0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5, 0, 5, 6, 0, 6, 1]
        point3f[] points = [(0, 0, 0), (2, 0, 0), (1, 2, 0), (-1, 2, 0), (-2, 0, 0), (-1, -2, 0), (1, -2, 0)]
    }
}
def "Copy" (
    references = </World/Fan>
)
{
}
)";

Bytes pair_crate() {
    Crate c;
    c.strings.clear();
    c.token("");
    using Node = Crate::Node;
    auto attribute = [&](const std::string& name, const std::string& type, std::uint64_t value) {
        Node n{name, true, 1, {}, {}};
        n.fields = {{"typeName", c.inline_token(type)}, {"default", value}};
        return n;
    };
    auto prim = [&](const std::string& name, const std::string& type) {
        Node n{name, false, 6, {{"specifier", c.specifier_def()}}, {}};
        if (!type.empty()) n.fields.emplace_back("typeName", c.inline_token(type));
        return n;
    };
    Node fan = prim("Fan", "Mesh");
    fan.children = {
        attribute("faceVertexCounts", "int[]", c.int_array({3, 3, 3, 3, 3, 3})),
        attribute("faceVertexIndices", "int[]",
                  c.int_array({0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5, 0, 5, 6, 0, 6, 1})),
        attribute("points", "point3f[]",
                  c.vec3f_array({0, 0, 0, 2, 0, 0, 1, 2, 0, -1, 2, 0, -2, 0, 0, -1, -2, 0, 1, -2, 0}))};
    Node world = prim("World", "Xform");
    world.children = {attribute("xformOp:translate", "double3", c.vec3d(1, 2, 3)),
                      attribute("xformOpOrder", "token[]", c.token_array({"xformOp:translate"})), fan};
    // Path table, depth first: "/" 0, World 1, translate 2, order 3, Fan 4, its three attributes, Copy 8.
    world.fields.emplace_back("displayName", Crate::rep(kString, c.strings.size(), Crate::kInlined));
    c.strings.push_back("The World");
    c.token("The World");
    Node copy = prim("Copy", "");
    copy.fields.emplace_back("references", c.internal_reference(4));
    Node root{"", false, 7, {}, {world, copy}};
    root.fields = {{"metersPerUnit", c.inline_float(kDouble, 1.0f)}, {"upAxis", c.inline_token("Y")}};
    return c.finish(root);
}

// ---- a zip of stored files, each starting at a multiple of 64 ----------------------------------------------------

Bytes package(const std::vector<std::pair<std::string, std::string>>& files) {
    std::string out, directory;
    for (const auto& [name, body] : files) {
        const std::size_t offset = out.size();
        const std::size_t plain = offset + 30 + name.size();
        std::size_t extra = (64 - plain % 64) % 64;
        if (extra > 0 && extra < 4) extra += 64;
        std::uint32_t crc = 0xFFFFFFFFu;
        for (const char ch : body) {
            crc ^= std::uint8_t(ch);
            for (int k = 0; k < 8; ++k) crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1u)));
        }
        crc = ~crc;
        auto common = [&](std::string& to) {
            put(to, 20, 2);
            put(to, 0, 2);
            put(to, 0, 2);  // stored
            put(to, 0, 4);
            put(to, crc, 4);
            put(to, body.size(), 4);
            put(to, body.size(), 4);
            put(to, name.size(), 2);
        };
        put(out, 0x04034b50, 4);
        common(out);
        put(out, extra, 2);
        out += name;
        if (extra) {
            put(out, 0x1986, 2);
            put(out, extra - 4, 2);
            out.append(extra - 4, '\0');
        }
        out += body;
        put(directory, 0x02014b50, 4);
        put(directory, 20, 2);
        common(directory);
        put(directory, 0, 2);  // extra
        put(directory, 0, 2);  // comment
        put(directory, 0, 2);
        put(directory, 0, 2);
        put(directory, 0, 4);
        put(directory, offset, 4);
        directory += name;
    }
    const std::size_t start = out.size();
    out += directory;
    put(out, 0x06054b50, 4);
    put(out, 0, 4);
    put(out, files.size(), 2);
    put(out, files.size(), 2);
    put(out, directory.size(), 4);
    put(out, start, 4);
    put(out, 0, 2);
    return bytes_of(out);
}

}  // namespace

// ---- transforms, units and axes -----------------------------------------------------------------------------------

TEST_CASE("usd: xform ops compose in the order of xformOpOrder, pivots too") {
    const usd::Built b = built(layer(R"(
def Xform "Ordered"
{
    double3 xformOp:translate = (1, 2, 3)
    float xformOp:rotateZ = 90
    float3 xformOp:scale = (2, 2, 2)
    uniform token[] xformOpOrder = ["xformOp:translate", "xformOp:rotateZ", "xformOp:scale"]
}
def Xform "Pivot"
{
    float3 xformOp:translate:pivot = (1, 0, 0)
    float xformOp:rotateZ = 90
    uniform token[] xformOpOrder = ["xformOp:translate:pivot", "xformOp:rotateZ", "!invert!xformOp:translate:pivot"]
}
)"));
    const GltfSceneNode& ordered = node(b, "Ordered");
    check_vec(ordered.translation, 1, 2, 3);
    check_vec(ordered.scale, 2, 2, 2);
    CHECK(ordered.rotation.z == doctest::Approx(0.7071068).epsilon(1e-5));
    CHECK(ordered.rotation.w == doctest::Approx(0.7071068).epsilon(1e-5));
    // Turning about (1,0,0) moves the origin to (1,-1,0).
    check_vec(node(b, "Pivot").translation, 1, -1, 0);
}

TEST_CASE("usd: a stage in centimetres with Z up arrives in metres with Y up") {
    const usd::Built b = built(R"(#usda 1.0
(
    upAxis = "Z"
    metersPerUnit = 0.01
)
def Xform "High"
{
    double3 xformOp:translate = (0, 0, 100)
    uniform token[] xformOpOrder = ["xformOp:translate"]
}
)");
    check_vec(node(b, "High").translation, 0, 1, 0);
    CHECK(b.details["upAxis"] == "z");
}

// ---- geometry -------------------------------------------------------------------------------------------------

TEST_CASE("usd: a concave face is cut inside its outline, and leftHanded turns the faces over") {
    const std::string mesh = R"(
def Mesh "L"
{
    int[] faceVertexCounts = [6]
    int[] faceVertexIndices = [0, 1, 2, 3, 4, 5]
    point3f[] points = [(2, 0, 0), (2, 1, 0), (1, 1, 0), (1, 2, 0), (0, 2, 0), (0, 0, 0)]
    uniform token subdivisionScheme = "none"
}
)";
    const usd::Built b = built(layer(mesh));
    REQUIRE(b.scene.meshes.size() == 1);
    const std::vector<double> front = areas(b.scene.meshes[0].data);
    REQUIRE(front.size() == 4);
    double sum = 0;
    for (const double a : front) {
        CHECK(a > 0);
        sum += a;
    }
    CHECK(sum == doctest::Approx(3.0));
    CHECK_FALSE(warns(b, "subdivision"));

    std::string left = mesh;
    left.replace(left.find("uniform token subdivisionScheme"), 0, "uniform token orientation = \"leftHanded\"\n    ");
    for (const double a : areas(built(layer(left)).scene.meshes[0].data)) CHECK(a < 0);
}

TEST_CASE("usd: face sets become material slots of preview surfaces") {
    const usd::Built b = built(layer(R"(
def Xform "Root"
{
    def Mesh "Two"
    {
        int[] faceVertexCounts = [3, 3]
        int[] faceVertexIndices = [0, 1, 2, 1, 3, 2]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0), (1, 1, 0)]
        texCoord2f[] primvars:st = [(0, 0), (1, 0), (0, 1), (1, 1)] (interpolation = "vertex")
        uniform token subsetFamily:materialBind:familyType = "partition"
        def GeomSubset "a" (prepend apiSchemas = ["MaterialBindingAPI"])
        {
            uniform token familyName = "materialBind"
            int[] indices = [0]
            rel material:binding = </Root/Red>
        }
        def GeomSubset "b" (prepend apiSchemas = ["MaterialBindingAPI"])
        {
            uniform token familyName = "materialBind"
            int[] indices = [1]
            rel material:binding = </Root/Glass>
        }
    }
    def Material "Red"
    {
        token outputs:surface.connect = </Root/Red/S.outputs:surface>
        def Shader "S"
        {
            uniform token info:id = "UsdPreviewSurface"
            color3f inputs:diffuseColor = (1, 0, 0)
            float inputs:metallic = 1
            float inputs:roughness = 0.25
            token outputs:surface
        }
    }
    def Material "Glass"
    {
        token outputs:surface.connect = </Root/Glass/S.outputs:surface>
        float inputs:alpha = 0.5
        def Shader "S"
        {
            uniform token info:id = "UsdPreviewSurface"
            float inputs:opacity.connect = </Root/Glass.inputs:alpha>
            token outputs:surface
        }
    }
}
)"));
    REQUIRE(b.scene.meshes.size() == 1);
    const GltfSceneMesh& mesh = b.scene.meshes[0];
    REQUIRE(mesh.data.submeshes.size() == 2);
    REQUIRE(mesh.materials.size() == 2);
    REQUIRE(b.scene.materials.size() == 2);
    const GltfSceneMaterial& red = b.scene.materials[std::size_t(mesh.materials[0])];
    CHECK(red.name == "Red");
    CHECK(red.baseColor.r == doctest::Approx(1));
    CHECK(red.baseColor.g == doctest::Approx(0));
    CHECK(red.metallic == doctest::Approx(1));
    CHECK(red.roughness == doctest::Approx(0.25));
    CHECK(red.alphaMode == GltfAlphaMode::Opaque);
    const GltfSceneMaterial& glass = b.scene.materials[std::size_t(mesh.materials[1])];
    CHECK(glass.baseColor.a == doctest::Approx(0.5));
    CHECK(glass.alphaMode == GltfAlphaMode::Blend);
}

// ---- composition ------------------------------------------------------------------------------------------------

namespace {

// One prim that hears about its translation from every arc whose letter is in `arcs` (l local, i inherits, v variant,
// r reference, p payload, s specializes); each says another x.
float composed_x(const std::string& arcs) {
    auto has = [&](char c) { return arcs.find(c) != std::string::npos; };
    auto op = [](int x) { return std::format("    double3 xformOp:translate = ({}, 0, 0)\n", x); };
    std::string text = "class \"FromInherit\"\n{\n" + (has('i') ? op(2) : std::string()) + "}\n";
    text += "class \"FromSpecialize\"\n{\n" + (has('s') ? op(6) : std::string()) + "}\n";
    text += "def \"FromReference\"\n{\n" + (has('r') ? op(4) : std::string()) + "}\n";
    text += "def \"FromPayload\"\n{\n" + (has('p') ? op(5) : std::string()) + "}\n";
    text += R"(def Xform "Prim" (
    inherits = </FromInherit>
    specializes = </FromSpecialize>
    references = </FromReference>
    payload = </FromPayload>
    variantSets = "v"
    variants = { string v = "on" }
)
{
    uniform token[] xformOpOrder = ["xformOp:translate"]
)";
    if (has('l')) text += op(1);
    text += "    variantSet \"v\" = {\n        \"on\" {\n" + (has('v') ? op(3) : std::string()) + "        }\n    }\n}\n";
    return node(built(layer(text)), "Prim").translation.x;
}

}  // namespace

TEST_CASE("usd: local opinions win over inherits, variants, references, payloads and specializes, in that order") {
    CHECK(composed_x("livrps") == doctest::Approx(1));
    CHECK(composed_x("ivrps") == doctest::Approx(2));
    CHECK(composed_x("vrps") == doctest::Approx(3));
    CHECK(composed_x("rps") == doctest::Approx(4));
    CHECK(composed_x("ps") == doctest::Approx(5));
    CHECK(composed_x("s") == doctest::Approx(6));
}

TEST_CASE("usd: a variant option picks a variant, and the result lists the sets") {
    const std::string text = layer(R"(
def Xform "Car" (
    variantSets = ["wheels"]
    variants = { string wheels = "four" }
)
{
    variantSet "wheels" = {
        "four" {
            def Xform "Four"
            {
            }
        }
        "six" {
            def Xform "Six"
            {
            }
        }
    }
}
)");
    const usd::Built authored = built(text);
    CHECK(has_node(authored, "Four"));
    CHECK_FALSE(has_node(authored, "Six"));
    REQUIRE(authored.details["variants"].size() == 1);
    CHECK(authored.details["variants"][0]["selected"] == "four");
    CHECK(authored.details["variants"][0]["options"].size() == 2);

    for (const char* key : {"wheels", "/Car{wheels}"}) {
        usd::Options options;
        options.variants[key] = "six";
        const usd::Built picked = built(text, options);
        CHECK(has_node(picked, "Six"));
        CHECK_FALSE(has_node(picked, "Four"));
    }

    usd::Options options;
    options.variants["wheel"] = "six";
    auto wrong = build(text, options);
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().hint.find("Did you mean 'wheels'") != std::string::npos);
    options.variants = {{"wheels", "eight"}};
    auto unknown = build(text, options);
    REQUIRE_FALSE(unknown.ok());
    CHECK(unknown.error().hint.find("six") != std::string::npos);
}

TEST_CASE("usd: sublayers and references to files next to the source compose, stronger layers first") {
    TempDir tmp;
    const std::filesystem::path root = tmp.sub("usd");
    std::filesystem::create_directories(root / "parts");
    write_all(root / "parts" / "leaf.usda", "#usda 1.0\n(\n    defaultPrim = \"Leaf\"\n)\ndef Xform \"Leaf\"\n{\n" +
                                                triangle("Tri") + "}\n");
    write_all(root / "weak.usda", "#usda 1.0\ndef Xform \"A\"\n{\n    double3 xformOp:translate = (9, 9, 9)\n"
                                  "    uniform token[] xformOpOrder = [\"xformOp:translate\"]\n}\n"
                                  "def Xform \"OnlyWeak\"\n{\n}\n");
    const usd::Built b = built(layer(R"(
over "A"
{
    double3 xformOp:translate = (1, 0, 0)
}
def Xform "B" (
    references = @./parts/leaf.usda@
)
{
}
)",
                                     "    subLayers = [@weak.usda@]\n"),
                               {}, root);
    check_vec(node(b, "A").translation, 1, 0, 0);
    CHECK(has_node(b, "OnlyWeak"));
    CHECK(has_node(b, "Tri"));
    CHECK(b.scene.meshes.size() == 1);

    // A missing file is a warning; a path out of the folder, or a remote one, is refused.
    CHECK(warns(built(layer("def Xform \"C\" (references = @nothing.usda@</X>)\n{\n}\n"), {}, root), "not found"));
    for (const char* asset : {"../outside.usda", "/etc/outside.usda", "http://example.com/x.usda"}) {
        CAPTURE(asset);
        auto r = build(layer(std::format("def Xform \"C\" (references = @{}@</X>)\n{{\n}}\n", asset)), {}, {}, root);
        CHECK_FALSE(r.ok());
    }

    write_all(root / "ring.usda", "#usda 1.0\n(\n    subLayers = [@ring2.usda@]\n)\n");
    write_all(root / "ring2.usda", "#usda 1.0\n(\n    subLayers = [@ring.usda@]\n)\n");
    auto ring = build(layer("", "    subLayers = [@ring.usda@]\n"), {}, {}, root);
    REQUIRE_FALSE(ring.ok());
    CHECK(ring.error().message.find("cycle") != std::string::npos);
    CHECK(ring.error().message.find("ring2.usda") != std::string::npos);
}

TEST_CASE("usd: composition cycles are errors, and arcs that double the stage stop at the node limit") {
    auto cycle = build(layer(R"(
def Xform "A" (references = </B>)
{
}
def Xform "B" (references = </A>)
{
}
)"));
    REQUIRE_FALSE(cycle.ok());
    CHECK(cycle.error().message.find("cycle") != std::string::npos);

    // /L0 holds two copies of /L1, which holds two of /L2...: 2^30 prims if it were expanded.
    std::string text;
    for (int i = 0; i < 30; ++i)
        text += std::format("def Xform \"L{}\"\n{{\n    def \"a\" (references = </L{}>)\n    {{\n    }}\n"
                            "    def \"b\" (references = </L{}>)\n    {{\n    }}\n}}\n",
                            i, i + 1, i + 1);
    text += "def Xform \"L30\"\n{\n}\n";
    ImportLimits limits;
    limits.maxNodes = 200;
    auto huge = build(layer(text), {}, limits);
    REQUIRE_FALSE(huge.ok());
    CHECK(to_lower(huge.error().message).find("node") != std::string::npos);
}

// ---- skeletons, blend shapes, cameras, lights, instancers --------------------------------------------------------

TEST_CASE("usd: a skeleton with its animation and blend shape, with time codes turned into seconds") {
    const usd::Built b = built(layer(R"(
def SkelRoot "Char"
{
    def Skeleton "Skel" (prepend apiSchemas = ["SkelBindingAPI"])
    {
        uniform token[] joints = ["root", "root/tip"]
        uniform matrix4d[] bindTransforms = [((1,0,0,0),(0,1,0,0),(0,0,1,0),(0,0,0,1)), ((1,0,0,0),(0,1,0,0),(0,0,1,0),(0,1,0,1))]
        uniform matrix4d[] restTransforms = [((1,0,0,0),(0,1,0,0),(0,0,1,0),(0,0,0,1)), ((1,0,0,0),(0,1,0,0),(0,0,1,0),(0,1,0,1))]
        rel skel:animationSource = </Char/Wave>
    }
    def Mesh "Body" (prepend apiSchemas = ["SkelBindingAPI"])
    {
        int[] faceVertexCounts = [3]
        int[] faceVertexIndices = [0, 1, 2]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]
        rel skel:skeleton = </Char/Skel>
        int[] primvars:skel:jointIndices = [0, 0, 1] (elementSize = 1 interpolation = "vertex")
        float[] primvars:skel:jointWeights = [1, 1, 1] (elementSize = 1 interpolation = "vertex")
        uniform token[] skel:blendShapes = ["smile"]
        rel skel:blendShapeTargets = </Char/Body/smile>
        def BlendShape "smile"
        {
            uniform vector3f[] offsets = [(0, 0, 1)]
            uniform int[] pointIndices = [2]
        }
    }
    def SkelAnimation "Wave"
    {
        uniform token[] joints = ["root/tip"]
        float3[] translations.timeSamples = { 10: [(0, 1, 0)], 34: [(0, 2, 0)], }
        quatf[] rotations = [(1, 0, 0, 0)]
        half3[] scales = [(1, 1, 1)]
        uniform token[] blendShapes = ["smile"]
        float[] blendShapeWeights.timeSamples = { 10: [0], 34: [1], }
    }
}
)",
                                     "    timeCodesPerSecond = 24\n    startTimeCode = 10\n"));
    REQUIRE(b.scene.skins.size() == 1);
    CHECK(b.scene.skins[0].joints.size() == 2);
    REQUIRE(b.scene.skins[0].inverseBind.size() == 2);
    CHECK(b.scene.skins[0].inverseBind[1].m[13] == doctest::Approx(-1));
    REQUIRE(b.scene.meshes.size() == 1);
    REQUIRE(b.scene.meshes[0].morphs.targets.size() == 1);
    REQUIRE(b.scene.clips.size() == 1);
    const AnimClip& clip = b.scene.clips[0];
    CHECK(clip.duration == doctest::Approx(1.0));
    bool moved = false, morphed = false;
    for (const AnimChannel& channel : clip.channels) {
        REQUIRE(channel.times.size() == 2);
        CHECK(channel.times[0] == doctest::Approx(0.0));
        if (channel.path == AnimPath::Translation) {
            moved = true;
            CHECK(b.scene.nodes[std::size_t(channel.node)].name == "tip");
            CHECK(channel.values[4] == doctest::Approx(2.0));
        }
        if (channel.path == AnimPath::Weights) {
            morphed = true;
            CHECK(channel.values == std::vector<float>{0, 1});
        }
    }
    CHECK(moved);
    CHECK(morphed);
}

TEST_CASE("usd: animated transforms become channels, and instances share their mesh") {
    const usd::Built b = built(layer(R"(
def Xform "Slider"
{
    double3 xformOp:translate.timeSamples = { 0: (0, 0, 0), 48: (4, 0, 0), }
    uniform token[] xformOpOrder = ["xformOp:translate"]
}
def PointInstancer "Field"
{
    int[] protoIndices = [0, 0]
    point3f[] positions = [(0, 0, 0), (5, 0, 0)]
    rel prototypes = </Field/Protos/Tri>
    over "Protos"
    {
        def Mesh "Tri"
        {
            int[] faceVertexCounts = [3]
            int[] faceVertexIndices = [0, 1, 2]
            point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]
        }
    }
}
)",
                                     "    timeCodesPerSecond = 24\n"));
    REQUIRE(b.scene.clips.size() == 1);
    CHECK(b.scene.clips[0].duration == doctest::Approx(2.0));
    REQUIRE(b.scene.clips[0].channels.size() == 1);
    CHECK(b.details["instances"] == 2);
    CHECK(b.scene.meshes.size() == 1);
    CHECK(std::count_if(b.scene.nodes.begin(), b.scene.nodes.end(),
                        [](const GltfSceneNode& n) { return n.mesh == 0; }) == 2);
}

// ---- the three containers ---------------------------------------------------------------------------------------

TEST_CASE("usd: the .usdc of a stage gives the same .glb as its text") {
    auto text = import_usd_bytes(bytes_of(kPairText), request());
    REQUIRE_MESSAGE(text.ok(), (text.ok() ? std::string() : text.error().message));
    auto crate = import_usd_bytes(pair_crate(), request("model.usdc"));
    REQUIRE_MESSAGE(crate.ok(), (crate.ok() ? std::string() : crate.error().message));
    CHECK(text->details["encoding"] == "usda");
    CHECK(crate->details["encoding"] == "usdc");
    CHECK(text->details["meshes"] == 1);
    CHECK(text->details["triangles"] == 6);
    CHECK(crate->details["nodes"] == text->details["nodes"]);
    REQUIRE(crate->files.size() == 1);
    CHECK(crate->files[0].bytes == text->files[0].bytes);
    const std::string glb(crate->files[0].bytes.begin(), crate->files[0].bytes.end());
    CHECK(glb.find("\"The World\"") != std::string::npos);  // displayName names the node
    // The same input gives the same bytes.
    auto again = import_usd_bytes(pair_crate(), request("model.usdc"));
    REQUIRE(again.ok());
    CHECK(again->files[0].bytes == crate->files[0].bytes);
}

TEST_CASE("usd: time samples of a .usdc") {
    Crate c;
    c.token("");
    Crate::Node op{"xformOp:translate", true, 1, {}, {}};
    op.fields = {{"typeName", c.inline_token("double3")},
                 {"timeSamples", c.samples({{0.0, c.vec3d(0, 0, 0)}, {24.0, c.vec3d(0, 3, 0)}})}};
    Crate::Node order{"xformOpOrder", true, 1, {}, {}};
    order.fields = {{"typeName", c.inline_token("token[]")}, {"default", c.token_array({"xformOp:translate"})}};
    Crate::Node lift{"Lift", false, 6, {}, {op, order}};
    lift.fields = {{"specifier", c.specifier_def()}, {"typeName", c.inline_token("Xform")}};
    Crate::Node root{"", false, 7, {{"timeCodesPerSecond", c.inline_float(kDouble, 24.0f)}}, {lift}};
    root.fields.emplace_back("metersPerUnit", c.inline_float(kDouble, 1.0f));
    auto out = import_usd_bytes(c.finish(root), request("model.usdc"));
    REQUIRE_MESSAGE(out.ok(), (out.ok() ? std::string() : out.error().message));
    REQUIRE(out->details["clips"].size() == 1);
    CHECK(out->details["clips"][0]["duration"] == 1.0);
    CHECK(out->details["clips"][0]["channels"] == 1);
}

TEST_CASE("usd: a .usdz gives its layers and textures") {
    Image picture = make_image(4, 4, {200, 40, 20, 255});
    const std::string scene = layer(R"(
def Xform "Root"
{
    def Mesh "Quad"
    {
        int[] faceVertexCounts = [4]
        int[] faceVertexIndices = [0, 1, 2, 3]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0)]
        texCoord2f[] primvars:st = [(0, 0), (1, 0), (1, 1), (0, 1)] (interpolation = "faceVarying")
        rel material:binding = </Root/M>
    }
    def Material "M"
    {
        token outputs:surface.connect = </Root/M/S.outputs:surface>
        def Shader "S"
        {
            uniform token info:id = "UsdPreviewSurface"
            color3f inputs:diffuseColor.connect = </Root/M/T.outputs:rgb>
            token outputs:surface
        }
        def Shader "T"
        {
            uniform token info:id = "UsdUVTexture"
            asset inputs:file = @textures/red.png@
            float2 inputs:st.connect = </Root/M/R.outputs:result>
            float3 outputs:rgb
        }
        def Shader "R"
        {
            uniform token info:id = "UsdPrimvarReader_float2"
            string inputs:varname = "st"
            float2 outputs:result
        }
    }
}
)");
    const Bytes zip = package({{"scene.usda", scene}, {"textures/red.png", png_string(picture)}});
    auto out = import_usd_bytes(zip, request("model.usdz"));
    REQUIRE_MESSAGE(out.ok(), (out.ok() ? std::string() : out.error().message));
    CHECK(out->details["encoding"] == "usdz");
    CHECK(out->details["textures"] == 1);
    CHECK(out->details["missingTextures"].empty());
    REQUIRE(out->files.size() == 2);
    CHECK(out->files[1].path == "assets/models/red.png");
    CHECK(std::string(out->files[1].bytes.begin(), out->files[1].bytes.end()) == png_string(picture));
}

// ---- hostile files ----------------------------------------------------------------------------------------------

TEST_CASE("usd: every truncation of a .usdc and a .usdz is refused, and damaged bytes never break the reader") {
    const Bytes crate = pair_crate();
    for (std::size_t n = 0; n < crate.size(); ++n) {
        CAPTURE(n);
        CHECK_FALSE(import_usd_bytes(Bytes(crate.begin(), crate.begin() + std::ptrdiff_t(n)), request("a.usdc")).ok());
    }
    for (std::size_t i = 0; i < crate.size(); ++i) {
        Bytes damaged = crate;
        damaged[i] ^= 0xFF;
        (void)import_usd_bytes(damaged, request("a.usdc"));
    }
    const Bytes zip = package({{"a.usda", layer("def Xform \"A\"\n{\n}\n")}});
    REQUIRE(import_usd_bytes(zip, request("a.usdz")).ok());
    for (std::size_t n = 0; n < zip.size(); ++n) {
        CAPTURE(n);
        CHECK_FALSE(import_usd_bytes(Bytes(zip.begin(), zip.begin() + std::ptrdiff_t(n)), request("a.usdz")).ok());
    }
    const std::string text = kPairText;
    for (std::size_t n = 0; n < text.size(); ++n) (void)import_usd_bytes(bytes_of(text.substr(0, n)), request());
}

TEST_CASE("usd: a text error names the line and the column") {
    auto r = import_usd_bytes(bytes_of("#usda 1.0\ndef Xform \"A\"\n{\n    float x = (1,\n}\n"), request());
    REQUIRE_FALSE(r.ok());
    CAPTURE(r.error().message);
    CHECK(r.error().message.find("model.usda: line 4, column 15:") != std::string::npos);
}

TEST_CASE("usd: values that do not fit the mesh are errors that name the prim") {
    auto r = import_usd_bytes(
        bytes_of(layer("def Mesh \"Bad\"\n{\n    int[] faceVertexCounts = [3]\n"
                       "    int[] faceVertexIndices = [0, 1, 7]\n"
                       "    point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]\n}\n")),
        request());
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/Bad") != std::string::npos);
}

// ---- the command ------------------------------------------------------------------------------------------------

TEST_CASE("assets.import: a USD file becomes a model with a prefab for its camera and light") {
    AssetsProject p;
    write_all(p.tmp.path / "scene.usda", layer(R"(
def Xform "Set" (
    variantSets = "size"
    variants = { string size = "small" }
)
{
    variantSet "size" = {
        "small" {
        }
        "big" {
            float3 xformOp:scale = (3, 3, 3)
            uniform token[] xformOpOrder = ["xformOp:scale"]
        }
    }
    def Mesh "Floor"
    {
        int[] faceVertexCounts = [4]
        int[] faceVertexIndices = [0, 1, 2, 3]
        point3f[] points = [(0, 0, 0), (1, 0, 0), (1, 0, -1), (0, 0, -1)]
    }
    def Camera "Eye"
    {
        float focalLength = 50
        float2 clippingRange = (0.1, 100)
    }
    def SphereLight "Lamp"
    {
        float inputs:intensity = 2
        color3f inputs:color = (1, 0, 0)
    }
}
)"));
    const Json r = p.ok("assets.import", {{"source", (p.tmp.path / "scene.usda").string()},
                                          {"variants", {{"size", "big"}}},
                                          {"license", "CC0"}});
    CHECK(r["importer"] == "usd");
    CHECK(p.exists("assets/models/scene.glb"));
    CHECK(p.exists("assets/models/scene.prefab.json"));
    CHECK(r["details"]["cameras"] == 1);
    CHECK(r["details"]["lights"] == 1);
    CHECK(r["details"]["variants"][0]["selected"] == "big");
    CHECK(p.manifest().dump().find("CC0") != std::string::npos);

    CommandResult skip = p.call("assets.import", {{"source", (p.tmp.path / "scene.usda").string()},
                                                  {"skip", {"camera"}},
                                                  {"overwrite", true}});
    REQUIRE_FALSE(skip.ok);
    CHECK(skip.error.dump().find("cameras") != std::string::npos);
}
