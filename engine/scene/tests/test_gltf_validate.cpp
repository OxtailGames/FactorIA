// gltf_validate.h: a glTF file checked for faults. Every case builds a small .gltf whose one buffer is a base64 data URI.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/gltf_validate.h"

using namespace fa;

namespace {

std::string base64(const std::vector<std::uint8_t>& in) {
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < in.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(in[i]) << 16) | (i + 1 < in.size() ? std::uint32_t(in[i + 1]) << 8 : 0) |
                                (i + 2 < in.size() ? in[i + 2] : 0);
        out += t[(v >> 18) & 63];
        out += t[(v >> 12) & 63];
        out += i + 1 < in.size() ? t[(v >> 6) & 63] : '=';
        out += i + 2 < in.size() ? t[v & 63] : '=';
    }
    return out;
}

// A one-mesh glTF: POSITION, NORMAL, TEXCOORD_0 and indices of one triangle, each field replaceable.
struct Model {
    std::vector<float> pos{0, 0, 0, 1, 0, 0, 0, 1, 0};
    std::vector<float> nrm{0, 0, 1, 0, 0, 1, 0, 0, 1};
    std::vector<float> uv{0, 0, 1, 0, 0, 1};
    std::vector<std::uint16_t> idx{0, 1, 2};
    Json posMin = Json::array({0, 0, 0}), posMax = Json::array({1, 1, 0});
    std::vector<std::uint8_t> extraBin;  // appended after the data (joints, weights, anything)
    Json doc;                            // tweaks applied last: a function of the built document

    std::vector<std::uint8_t> bytes(const std::function<void(Json&)>& tweak = {}) const {
        std::vector<std::uint8_t> bin;
        Json j = document(bin);
        j["buffers"] = Json::array({Json::object(
            {{"byteLength", bin.size()}, {"uri", "data:application/octet-stream;base64," + base64(bin)}})});
        if (tweak) tweak(j);
        const std::string text = j.dump();
        return std::vector<std::uint8_t>(text.begin(), text.end());
    }

    // A real binary glTF: the JSON chunk (padded with spaces to `jsonPad` bytes more than a multiple of 4, to misalign the BIN data)
    // and the BIN chunk, buffer 0 with no uri.
    std::vector<std::uint8_t> glb(const std::function<void(Json&)>& tweak = {}, std::size_t misalign = 0) const {
        std::vector<std::uint8_t> bin;
        Json j = document(bin);
        j["buffers"] = Json::array({Json::object({{"byteLength", bin.size()}})});
        if (tweak) tweak(j);
        std::string text = j.dump();
        while (text.size() % 4 != misalign) text += ' ';
        std::vector<std::uint8_t> out;
        auto u32 = [&](std::uint32_t v) {
            for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
        };
        auto tag = [&](const char* t) { out.insert(out.end(), t, t + 4); };
        tag("glTF");
        u32(2);
        u32(std::uint32_t(12 + 8 + text.size() + 8 + bin.size()));
        u32(std::uint32_t(text.size()));
        tag("JSON");
        out.insert(out.end(), text.begin(), text.end());
        u32(std::uint32_t(bin.size()));
        tag("BIN\0");
        out.insert(out.end(), bin.begin(), bin.end());
        return out;
    }

    // The document without its buffers entry; `bin` gets the data.
    Json document(std::vector<std::uint8_t>& bin) const {
        auto put = [&](const void* p, std::size_t n) {
            while (bin.size() % 4) bin.push_back(0);
            const std::size_t at = bin.size();
            bin.insert(bin.end(), static_cast<const std::uint8_t*>(p), static_cast<const std::uint8_t*>(p) + n);
            return at;
        };
        const std::size_t oPos = put(pos.data(), pos.size() * 4), oNrm = put(nrm.data(), nrm.size() * 4),
                          oUv = put(uv.data(), uv.size() * 4), oIdx = put(idx.data(), idx.size() * 2);
        while (bin.size() % 4) bin.push_back(0);
        const std::size_t oExtra = bin.size();
        bin.insert(bin.end(), extraBin.begin(), extraBin.end());
        while (bin.size() % 4) bin.push_back(0);
        auto view = [](std::size_t off, std::size_t len) {
            return Json::object({{"buffer", 0}, {"byteOffset", off}, {"byteLength", len}});
        };
        Json j = Json::object({{"asset", Json::object({{"version", "2.0"}})},
                               {"scene", 0},
                               {"scenes", Json::array({Json::object({{"nodes", Json::array({0})}})})},
                               {"nodes", Json::array({Json::object({{"mesh", 0}})})}});
        j["meshes"] = Json::array({Json::object(
            {{"primitives", Json::array({Json::object(
                                {{"attributes", Json::object({{"POSITION", 0}, {"NORMAL", 1}, {"TEXCOORD_0", 2}})},
                                 {"indices", 3}})})}})});
        j["bufferViews"] = Json::array({view(oPos, pos.size() * 4), view(oNrm, nrm.size() * 4),
                                        view(oUv, uv.size() * 4), view(oIdx, idx.size() * 2)});
        if (!extraBin.empty()) j["bufferViews"].push_back(view(oExtra, bin.size() - oExtra));
        j["accessors"] = Json::array(
            {Json::object({{"bufferView", 0},
                           {"componentType", 5126},
                           {"count", pos.size() / 3},
                           {"type", "VEC3"},
                           {"min", posMin},
                           {"max", posMax}}),
             Json::object({{"bufferView", 1}, {"componentType", 5126}, {"count", nrm.size() / 3}, {"type", "VEC3"}}),
             Json::object({{"bufferView", 2}, {"componentType", 5126}, {"count", uv.size() / 2}, {"type", "VEC2"}}),
             Json::object({{"bufferView", 3}, {"componentType", 5123}, {"count", idx.size()}, {"type", "SCALAR"}})});
        return j;
    }
};

const GltfFinding* find(const GltfValidateReport& r, const std::string& code) {
    for (const GltfFinding& f : r.findings)
        if (f.code == code) return &f;
    return nullptr;
}

GltfValidateReport validate(const std::vector<std::uint8_t>& b, GltfValidateOptions o = {}) {
    return validate_gltf(b, "assets/models/t.gltf", o);
}

}  // namespace

TEST_CASE("gltf validate: a clean model has no finding, and the stats count it") {
    const auto r = validate(Model{}.bytes());
    for (const GltfFinding& f : r.findings) MESSAGE(f.code << ": " << f.message);
    CHECK(r.findings.empty());
    CHECK(r.ok());
    CHECK(r.stats.parsed);
    CHECK(r.stats.triangles == 1);
    CHECK(r.stats.vertices == 3);
    CHECK(r.stats.hasBounds);
    CHECK(r.stats.bmax[0] == doctest::Approx(1.0));
}

TEST_CASE("gltf validate: data faults are findings with a place and a fix") {
    SUBCASE("NaN in a position") {
        Model m;
        m.pos[4] = std::nanf("");
        const auto r = validate(m.bytes());
        const GltfFinding* f = find(r, "non_finite");
        REQUIRE(f);
        CHECK(f->severity == "error");
        CHECK(f->count == 1);
        CHECK(f->samples == std::vector<std::string>{"/accessors/0"});
        CHECK_FALSE(f->hint.empty());
        CHECK_FALSE(r.ok());
    }
    SUBCASE("an index past the last vertex") {
        Model m;
        m.idx = {0, 1, 7};
        const auto r = validate(m.bytes());
        const GltfFinding* f = find(r, "index_out_of_range");
        REQUIRE(f);
        CHECK(f->samples == std::vector<std::string>{"/meshes/0/primitives/0"});
        CHECK(find(r, "degenerate") == nullptr);  // not measured through a bad index
    }
    SUBCASE("normals that are not unit") {
        Model m;
        m.nrm = {0, 0, 2, 0, 0, 2, 0, 0, 0};
        const auto r = validate(m.bytes());
        const GltfFinding* f = find(r, "normals_not_unit");
        REQUIRE(f);
        CHECK(f->count == 3);
        CHECK(f->severity == "warning");
    }
    SUBCASE("min and max that are not the bounds") {
        Model m;
        m.posMax = Json::array({5, 5, 0});
        CHECK(find(validate(m.bytes()), "bounds_mismatch"));
    }
    SUBCASE("a triangle with no area") {
        Model m;
        m.pos = {0, 0, 0, 1, 0, 0, 2, 0, 0};
        m.posMax = Json::array({2, 0, 0});
        const auto r = validate(m.bytes());
        const GltfFinding* f = find(r, "degenerate");
        REQUIRE(f);
        CHECK(f->count == 1);
        CHECK(f->hint.find("model.import_clean") != std::string::npos);
        CHECK(f->hint.find("assets/models/t.gltf") != std::string::npos);
    }
    SUBCASE("attributes of different lengths") {
        Model m;
        m.uv = {0, 0, 1, 0};
        CHECK(find(validate(m.bytes()), "attribute_count"));
    }
}

TEST_CASE("gltf validate: an accessor past its buffer is reported, never read") {
    Model m;
    const auto bytes = m.bytes([](Json& j) { j["accessors"][0]["count"] = 4000; });
    const auto r = validate(bytes);
    const GltfFinding* f = find(r, "accessor_bounds");
    REQUIRE(f);
    CHECK(f->severity == "error");
    CHECK(f->samples == std::vector<std::string>{"/accessors/0"});
    CHECK(r.errors >= 1);

    // a stride smaller than the element, a view past its buffer, a misaligned offset
    CHECK(find(validate(m.bytes([](Json& j) { j["bufferViews"][1]["byteStride"] = 4; })), "accessor_bounds"));
    CHECK(find(validate(m.bytes([](Json& j) { j["bufferViews"][2]["byteOffset"] = 100000; })), "accessor_bounds"));
    CHECK(find(validate(m.bytes([](Json& j) {
                   j["bufferViews"][1]["byteOffset"] = j["bufferViews"][1]["byteOffset"].get<int>() + 2;
               })),
               "accessor_alignment"));
}

TEST_CASE("gltf validate: skins, weights, joints and UVs") {
    Model m;
    // JOINTS_0 (4 x uint8) and WEIGHTS_0 (4 x float) for 3 vertices, one skin of one joint
    std::vector<std::uint8_t> extra;
    const std::uint8_t joints[12] = {0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0};  // vertex 1 uses joint 3
    extra.insert(extra.end(), joints, joints + 12);
    const float weights[12] = {1, 0, 0, 0, 1, 0, 0, 0, 0.5f, 0, 0, 0};  // vertex 2 sums to 0.5
    extra.resize(extra.size() + sizeof(weights));
    std::memcpy(extra.data() + 12, weights, sizeof(weights));
    m.extraBin = extra;
    auto skinned = [](Json& j) {
        j["nodes"][0]["skin"] = 0;
        j["nodes"].push_back(Json::object({{"name", "bone"}}));
        j["skins"] = Json::array({Json::object({{"joints", Json::array({1})}})});
        j["bufferViews"][4]["byteLength"] = 12;
        j["bufferViews"].push_back(Json::object(
            {{"buffer", 0}, {"byteOffset", j["bufferViews"][4]["byteOffset"].get<int>() + 12}, {"byteLength", 48}}));
        j["accessors"].push_back(
            Json::object({{"bufferView", 4}, {"componentType", 5121}, {"count", 3}, {"type", "VEC4"}}));
        j["accessors"].push_back(
            Json::object({{"bufferView", 5}, {"componentType", 5126}, {"count", 3}, {"type", "VEC4"}}));
        j["meshes"][0]["primitives"][0]["attributes"]["JOINTS_0"] = 4;
        j["meshes"][0]["primitives"][0]["attributes"]["WEIGHTS_0"] = 5;
    };
    const auto r = validate(m.bytes(skinned));
    const GltfFinding* joint = find(r, "joint_out_of_range");
    REQUIRE(joint);
    CHECK(joint->count == 1);
    const GltfFinding* weight = find(r, "weights_not_normalised");
    REQUIRE(weight);
    CHECK(weight->count >= 1);
    CHECK(weight->severity == "warning");

    SUBCASE("a skin with 513 joints (129 and 512 draw)") {
        for (const int count : {129, 512, 513}) {
            CAPTURE(count);
            Model plain;
            const auto big = plain.bytes([count](Json& j) {
                j["nodes"][0]["skin"] = 0;
                Json joints = Json::array();
                for (int i = 0; i < count; ++i) {
                    j["nodes"].push_back(Json::object({{"name", "j"}}));
                    joints.push_back(i + 1);
                }
                j["skins"] = Json::array({Json::object({{"joints", joints}})});
            });
            CHECK((find(validate(big), "skin_joints") != nullptr) == (count > 512));
        }
    }
}

TEST_CASE("gltf validate: skin budgets per platform") {
    const auto skinned = [](int joints) {
        return Model().bytes([joints](Json& j) {
            j["nodes"][0]["skin"] = 0;
            Json list = Json::array();
            for (int i = 0; i < joints; ++i) {
                j["nodes"].push_back(Json::object({{"name", "j"}}));
                list.push_back(i + 1);
            }
            j["skins"] = Json::array({Json::object({{"joints", list}})});
        });
    };
    SUBCASE("the classes: each finding names the platforms it is over on, with their limits") {
        const auto r = validate(skinned(100));
        const GltfFinding* f = find(r, "skin_joints_heavy");
        REQUIRE(f);
        CHECK(f->severity == "info");
        CHECK(f->message.find("100 joints, over the budget on mobile (64) (budgets.skinJoints)") != std::string::npos);
        CHECK(f->message.find("4800 bytes") != std::string::npos);
        CHECK(f->hint.find("assets.optimize_skin") != std::string::npos);
        CHECK(f->hint.find("assets/models/t.gltf") != std::string::npos);
        CHECK(find(validate(skinned(64)), "skin_joints_heavy") == nullptr);
        CHECK(find(validate(skinned(129)), "skin_joints_heavy")->message.find("on mobile (64) and web (128)") !=
              std::string::npos);
    }
    SUBCASE("a project's own limits, and only the platforms asked for") {
        GltfValidateOptions o;
        GltfSkinBudget phone = gltf_default_skin_budget("android");
        phone.joints = 32;
        o.budgets = {gltf_default_skin_budget("linux"), phone};
        const auto r = validate(skinned(40), o);
        REQUIRE(find(r, "skin_joints_heavy"));
        CHECK(find(r, "skin_joints_heavy")->message.find("on android (32)") != std::string::npos);
        o.budgets = {gltf_default_skin_budget("linux")};
        CHECK(find(validate(skinned(200), o), "skin_joints_heavy") == nullptr);
    }
    SUBCASE("vertices, skins and morph targets; budgetsOnly keeps to them") {
        GltfSkinBudget tiny;
        tiny.platform = "web";
        tiny.vertices = 4;
        tiny.palettes = 1;
        tiny.morphTargets = 1;
        GltfValidateOptions o;
        o.budgets = {tiny};
        const auto two = Model().bytes([](Json& j) {
            const Json target = Json::object({{"POSITION", 0}});
            j["meshes"][0]["primitives"][0]["targets"] = Json::array({target, target});
            j["nodes"] =
                Json::array({Json::object({{"mesh", 0}, {"skin", 0}}), Json::object({{"mesh", 0}, {"skin", 1}}),
                             Json::object({{"name", "a"}}), Json::object({{"name", "b"}})});
            j["scenes"][0]["nodes"] = Json::array({0, 1, 2, 3});
            j["skins"] = Json::array(
                {Json::object({{"joints", Json::array({2})}}), Json::object({{"joints", Json::array({3})}})});
        });
        const auto r = validate(two, o);
        REQUIRE(find(r, "skinned_vertices_heavy"));
        CHECK(find(r, "skinned_vertices_heavy")->message.find("6 skinned vertices") != std::string::npos);
        REQUIRE(find(r, "skin_palettes_heavy"));
        CHECK(find(r, "skin_palettes_heavy")->message.find("2 skins") != std::string::npos);
        REQUIRE(find(r, "morph_targets_heavy"));
        CHECK(find(r, "morph_targets_heavy")->message.find("on web (1)") != std::string::npos);
        CHECK(find(r, "texcoord_missing") == nullptr);
        o.budgetsOnly = true;
        const auto only = validate(two, o);
        CHECK(only.findings.size() == 3);
        for (const GltfFinding& f : only.findings) CHECK(is_skin_budget_code(f.code));
    }
}

TEST_CASE("gltf validate: materials without UVs or tangents") {
    Model m;
    const auto bytes = m.bytes([](Json& j) {
        j["meshes"][0]["primitives"][0]["material"] = 0;
        j["materials"] = Json::array(
            {Json::object({{"normalTexture", Json::object({{"index", 0}})},
                           {"pbrMetallicRoughness",
                            Json::object({{"baseColorTexture", Json::object({{"index", 0}, {"texCoord", 1}})}})}}),
             Json::object({{"name", "never used"}})});
        j["textures"] = Json::array({Json::object({{"source", 0}})});
        j["images"] = Json::array({Json::object({{"uri", "a.png"}}), Json::object({{"uri", "b.png"}})});
    });
    const auto r = validate(bytes);
    const GltfFinding* uv = find(r, "texcoord_missing");
    REQUIRE(uv);
    CHECK(uv->message.find("TEXCOORD_1") != std::string::npos);
    CHECK(find(r, "tangents_missing"));
    CHECK(find(r, "unused_materials"));
    CHECK(find(r, "unused_images"));
    CHECK(find(r, "unused_textures") == nullptr);
    CHECK(r.ok());
}

TEST_CASE("gltf validate: transforms, units and axes") {
    Model m;
    SUBCASE("a mirrored node") {
        const auto r = validate(m.bytes([](Json& j) { j["nodes"][0]["scale"] = Json::array({-1, 1, 1}); }));
        CHECK(find(r, "mirrored_node"));
    }
    SUBCASE("a model of a millimetre") {
        const auto r = validate(m.bytes([](Json& j) { j["nodes"][0]["scale"] = Json::array({0.001, 0.001, 0.001}); }));
        const GltfFinding* f = find(r, "units");
        REQUIRE(f);
        CHECK(f->hint.find("\"height\"") != std::string::npos);
    }
    SUBCASE("a scaled root") {
        const auto r = validate(m.bytes([](Json& j) { j["nodes"][0]["scale"] = Json::array({100, 100, 100}); }));
        CHECK(find(r, "root_scale"));
        CHECK(find(r, "units") == nullptr);  // 100 m exactly is not over the limit
    }
    SUBCASE("a Z-up person") {
        Model tall;
        tall.pos = {0, 0, 0, 0.5f, 0, 0, 0, 0.2f, 1.8f};
        tall.posMax = Json::array({0.5, 0.2, 1.8});
        const auto r = validate(tall.bytes());
        const GltfFinding* f = find(r, "up_axis");
        REQUIRE(f);
        CHECK(f->hint.find("upAxis") != std::string::npos);
    }
}

TEST_CASE("gltf validate: compressed and quantised files are not broken") {
    Model m;
    // positions as normalized int16 and a node scale: KHR_mesh_quantization
    const std::int16_t q[9] = {0, 0, 0, 32767, 0, 0, 0, 32767, 0};
    std::vector<std::uint8_t> extra(sizeof(q) + 2);
    std::memcpy(extra.data(), q, sizeof(q));
    m.extraBin = extra;
    const auto r = validate(m.bytes([](Json& j) {
        const int off = j["bufferViews"][4]["byteOffset"].get<int>();
        j["bufferViews"][4]["byteLength"] = 18;
        j["accessors"][0] = Json::object(
            {{"bufferView", 4}, {"componentType", 5122}, {"normalized", true}, {"count", 3}, {"type", "VEC3"}});
        (void)off;
        j["extensionsUsed"] = Json::array({"KHR_mesh_quantization"});
    }));
    for (const GltfFinding& f : r.findings) MESSAGE(f.code << ": " << f.message);
    CHECK(r.ok());
    CHECK(r.stats.quantized);
    CHECK(r.stats.hasBounds);
    CHECK(r.stats.bmax[0] == doctest::Approx(1.0));

    // a meshopt-compressed view: opaque, an info finding, never an error (the bytes are not valid meshopt data and are not read)
    Model c;
    const auto z = validate(c.bytes([](Json& j) {
        j["extensionsUsed"] = Json::array({"EXT_meshopt_compression"});
        j["extensionsRequired"] = Json::array({"EXT_meshopt_compression"});
        j["bufferViews"][0] =
            Json::object({{"buffer", 0},
                          {"byteLength", 36},
                          {"extensions", Json::object({{"EXT_meshopt_compression", Json::object({{"buffer", 0},
                                                                                                 {"byteOffset", 0},
                                                                                                 {"byteLength", 12},
                                                                                                 {"byteStride", 12},
                                                                                                 {"mode", "ATTRIBUTES"},
                                                                                                 {"count", 3}})}})}});
    }));
    for (const GltfFinding& f : z.findings) MESSAGE(f.code << ": " << f.message);
    CHECK(z.ok());
    CHECK(z.stats.compressed);
    const GltfFinding* info = find(z, "compressed_data");
    REQUIRE(info);
    CHECK(info->severity == "info");
    CHECK(find(z, "bounds_mismatch") == nullptr);
}

TEST_CASE("gltf validate: external buffers, limits and unreadable files") {
    Model m;
    const auto external = m.bytes([](Json& j) { j["buffers"][0]["uri"] = "m.bin"; });
    SUBCASE("a missing .bin") {
        const auto r = validate(external);
        const GltfFinding* f = find(r, "buffer_missing");
        REQUIRE(f);
        CHECK(f->message.find("m.bin") != std::string::npos);
        CHECK(find(r, "accessor_bounds") == nullptr);  // not a second error for the same cause
    }
    SUBCASE("a .bin the callback gives") {
        // the buffer of the same model, written out
        const auto inlineBytes = m.bytes();
        auto j = parse_json(std::string(inlineBytes.begin(), inlineBytes.end()), "t").value();
        // decode is not needed: the callback returns zeros of the declared size, the checks must cope with any content
        GltfValidateOptions o;
        const std::size_t size = j["buffers"][0]["byteLength"].get<std::size_t>();
        const std::vector<std::uint8_t> zeros(size, 0);
        o.readSidecar = [&](const std::string& uri, std::string&) -> const std::vector<std::uint8_t>* {
            return uri == "m.bin" ? &zeros : nullptr;
        };
        const auto r = validate(external, o);
        CHECK(find(r, "buffer_missing") == nullptr);
    }
    SUBCASE("a uri that leaves the folder is never asked for") {
        bool asked = false;
        GltfValidateOptions o;
        const std::vector<std::uint8_t> none;
        o.readSidecar = [&](const std::string&, std::string&) -> const std::vector<std::uint8_t>* {
            asked = true;
            return &none;
        };
        const auto r = validate(m.bytes([](Json& j) { j["buffers"][0]["uri"] = "../secret.bin"; }), o);
        CHECK_FALSE(asked);
        CHECK(find(r, "buffer_missing"));
    }
    SUBCASE("a project limit") {
        GltfValidateOptions o;
        o.limits.maxVertices = 2;
        const auto r = validate(m.bytes(), o);
        const GltfFinding* f = find(r, "unreadable");
        REQUIRE(f);
        CHECK(f->message.find("maxVertices") != std::string::npos);
        CHECK_FALSE(r.stats.parsed);
    }
    SUBCASE("not glTF at all") {
        const std::string text = "this is not a model";
        const auto r = validate(std::vector<std::uint8_t>(text.begin(), text.end()));
        CHECK(find(r, "unreadable"));
        CHECK(r.errors == 1);
    }
    SUBCASE("ignore") {
        Model bad;
        bad.nrm = {0, 0, 2, 0, 0, 2, 0, 0, 2};
        GltfValidateOptions o;
        o.ignore = {"normals_not_unit"};
        CHECK(validate(bad.bytes(), o).findings.empty());
    }
}

TEST_CASE("gltf validate: the findings come in a fixed order, errors first, and the catalog lists every code") {
    Model m;
    m.pos[4] = std::nanf("");
    m.nrm = {0, 0, 2, 0, 0, 2, 0, 0, 2};
    const auto bytes = m.bytes([](Json& j) { j["materials"] = Json::array({Json::object({{"name", "x"}})}); });
    const auto a = validate(bytes), b = validate(bytes);
    REQUIRE(a.findings.size() == b.findings.size());
    REQUIRE(a.findings.size() >= 3);
    for (std::size_t i = 0; i < a.findings.size(); ++i) CHECK(a.findings[i].code == b.findings[i].code);
    CHECK(a.findings.front().severity == "error");
    CHECK(a.findings.back().severity == "info");
    for (const GltfFinding& f : a.findings) {
        bool listed = false;
        for (const GltfValidateKind& k : gltf_validate_kinds()) listed = listed || k.code == f.code;
        CHECK_MESSAGE(listed, f.code);
        CHECK_FALSE(f.hint.empty());
    }
}

TEST_CASE("gltf validate: damaged files never crash and never read outside the buffers") {
    // every byte of a small model's JSON replaced in turn (the checks and the sanitizers do the rest), and every prefix of it
    Model m;
    const auto good = m.bytes();
    std::size_t n = 0;
    for (std::size_t i = 0; i < good.size() && i < 700; i += 3) {
        auto bad = good;
        bad[i] = std::uint8_t(bad[i] ^ 0x5a);
        (void)validate(bad);
        ++n;
    }
    for (std::size_t len = 0; len < good.size(); len += 41) {
        const std::vector<std::uint8_t> cut(good.begin(), good.begin() + std::ptrdiff_t(len));
        (void)validate(cut);
        ++n;
    }
    CHECK(n > 0);

    // numbers that are wrong in every way an accessor can be
    for (const char* field : {"count", "byteOffset", "componentType"})
        for (const Json& value : {Json(0), Json(-1), Json(1e30), Json(4294967296.0), Json("x"), Json(1.5)}) {
            const auto bytes = m.bytes([&](Json& j) {
                for (Json& a : j["accessors"]) a[field] = value;
                for (Json& v : j["bufferViews"]) v[field == std::string("count") ? "byteLength" : field] = value;
            });
            (void)validate(bytes);
        }
}

TEST_CASE("gltf validate: a real .glb is read through its BIN chunk") {
    const auto good = validate(Model{}.glb());
    for (const GltfFinding& f : good.findings) MESSAGE(f.code << ": " << f.message);
    CHECK(good.findings.empty());
    CHECK(good.stats.triangles == 1);
    CHECK(good.stats.hasBounds);

    Model bad;
    bad.idx = {0, 1, 7};
    const auto r = validate(bad.glb());
    CHECK(find(r, "index_out_of_range"));
    CHECK(find(r, "buffer_missing") == nullptr);

    // NaN and a broken accessor in the BIN chunk are found too
    Model nan;
    nan.pos[1] = std::nanf("");
    CHECK(find(validate(nan.glb()), "non_finite"));
    CHECK(find(validate(Model{}.glb([](Json& j) { j["accessors"][1]["count"] = 4000; })), "accessor_bounds"));

    // a JSON chunk that is not a multiple of 4 puts the BIN data at an odd address: floats cannot be read from there
    const auto odd = validate(Model{}.glb({}, 2));
    CHECK(find(odd, "accessor_alignment"));
    CHECK_FALSE(odd.ok());

    // a BIN chunk shorter than the buffer says, and a buffer with no uri in a file that has no BIN chunk
    const auto shortBin = validate(Model{}.glb([](Json& j) { j["buffers"][0]["byteLength"] = 4000; }));
    const GltfFinding* f = find(shortBin, "buffer_missing");
    REQUIRE(f);
    CHECK(f->message.find("BIN chunk") != std::string::npos);
    const auto none = validate(Model{}.bytes([](Json& j) { j["buffers"][0].erase("uri"); }));
    const GltfFinding* g = find(none, "buffer_missing");
    REQUIRE(g);
    CHECK(g->message.find("no uri and no BIN chunk") != std::string::npos);
}

TEST_CASE("gltf validate: a very long node chain is walked once, and a loop is reported") {
    constexpr int kNodes = 100000;
    Model m;
    // a chain 0 -> 1 -> ... -> n-1 with the mesh on the last node and a scale on the root
    const auto chain = m.bytes([](Json& j) {
        Json nodes = Json::array();
        for (int i = 0; i < kNodes; ++i) {
            Json n = Json::object();
            if (i + 1 < kNodes)
                n["children"] = Json::array({i + 1});
            else
                n["mesh"] = 0;
            if (i == 0) n["scale"] = Json::array({1, 1, 1});
            nodes.push_back(std::move(n));
        }
        j["nodes"] = std::move(nodes);
    });
    const auto r = validate(chain);
    CHECK(r.stats.parsed);
    CHECK(find(r, "node_cycle") == nullptr);
    CHECK(r.stats.nodes == kNodes);
    CHECK(r.stats.hasBounds);
    CHECK(r.stats.bmax[0] == doctest::Approx(1.0));

    // the same chain closed into a loop: every node is on it
    const auto loop = m.bytes([](Json& j) {
        Json nodes = Json::array();
        for (int i = 0; i < kNodes; ++i) {
            Json n = Json::object({{"children", Json::array({(i + 1) % kNodes})}});
            if (i == kNodes - 1) n["mesh"] = 0;
            nodes.push_back(std::move(n));
        }
        // the scene's root is a node of its own: a scene root with a parent is a file cgltf refuses to read at all
        nodes.push_back(Json::object({{"mesh", 0}}));
        const int root = int(nodes.size()) - 1;
        j["nodes"] = std::move(nodes);
        j["scenes"][0]["nodes"] = Json::array({root});
    });
    const auto l = validate(loop);
    REQUIRE(l.stats.parsed);
    const GltfFinding* f = find(l, "node_cycle");
    REQUIRE(f);
    CHECK(f->count == kNodes);
}

TEST_CASE("gltf validate: Draco and other accessors with no buffer view are never read") {
    Model m;
    m.pos[4] = std::nanf("");  // the bytes exist but the accessor does not point at them
    const auto r = validate(m.bytes([](Json& j) {
        j["accessors"][0].erase("bufferView");
        j["accessors"][0].erase("min");
        j["accessors"][0].erase("max");
    }));
    CHECK(find(r, "non_finite") == nullptr);
    CHECK(find(r, "bounds_mismatch") == nullptr);
    CHECK(r.ok());

    const auto draco = validate(m.bytes([](Json& j) {
        j["accessors"][0].erase("bufferView");
        j["accessors"][1].erase("bufferView");
        j["extensionsUsed"] = Json::array({"KHR_draco_mesh_compression"});
        j["meshes"][0]["primitives"][0]["extensions"] = Json::object(
            {{"KHR_draco_mesh_compression",
              Json::object({{"bufferView", 3}, {"attributes", Json::object({{"POSITION", 0}, {"NORMAL", 1}})}})}});
    }));
    for (const GltfFinding& f : draco.findings) MESSAGE(f.code << ": " << f.message);
    CHECK(draco.ok());
    CHECK(find(draco, "non_finite") == nullptr);
    CHECK(find(draco, "normals_not_unit") == nullptr);
    CHECK(find(draco, "compressed_data"));
}

TEST_CASE("gltf validate: no degenerate triangles are reported when the position scan ran out of budget") {
    // The budget is 8 x maxVertices elements (800 with 100); no accessor may have more than maxVertices elements and the primitives'
    // vertices together may not pass it. Primitive 0 (12 vertices) reads its positions, normals and texture coordinates (36) and its 99
    // indices twice (198): 234. Three more primitives share its vertices and read 99, 99 and 81 indices twice: 558, so 8 are left. The last
    // primitive has a position accessor of its own (12 elements: the scan does not fit) and one triangle that repeats a vertex (3 + 3 fit).
    // Its bounds are unknown, so the area threshold would be meaningless: the check is skipped, as the `truncated` finding says.
    Model m;
    m.pos.clear();
    m.nrm.clear();
    m.uv.clear();
    for (int i = 0; i < 12; ++i) {
        for (float v : {float(i), 0.01f * float(i * i), 0.0f}) m.pos.push_back(v);
        for (float v : {0.0f, 0.0f, 1.0f}) m.nrm.push_back(v);
        for (float v : {0.0f, 0.0f}) m.uv.push_back(v);
    }
    m.posMax = Json::array({11, 1.21, 0});
    m.idx.clear();
    for (int i = 0; i < 99; ++i) m.idx.push_back(std::uint16_t(i % 3));
    for (std::uint16_t v : {std::uint16_t(0), std::uint16_t(0), std::uint16_t(1)})
        m.idx.push_back(v);  // elements 99..101: a triangle that repeats a vertex
    const auto tweak = [](Json& j) {
        j["accessors"][3]["count"] = 99;
        const Json prim0 = j["meshes"][0]["primitives"][0];
        for (int count : {99, 99, 81}) {
            Json filler = j["accessors"][3];
            filler["count"] = count;
            j["accessors"].push_back(filler);
            Json prim = prim0;
            prim["indices"] = int(j["accessors"].size()) - 1;
            j["meshes"][0]["primitives"].push_back(prim);
        }
        Json tail = j["accessors"][3];  // the repeated vertex: 198 bytes into the index view
        tail["count"] = 3;
        tail["byteOffset"] = 198;
        const Json posCopy = j["accessors"][0];
        j["accessors"].push_back(tail);
        j["accessors"].push_back(posCopy);
        Json last = prim0;
        last["indices"] = int(j["accessors"].size()) - 2;
        last["attributes"]["POSITION"] = int(j["accessors"].size()) - 1;
        j["meshes"][0]["primitives"].push_back(last);
    };
    // with the default limits every scan runs and the repeated vertex is found
    const auto whole = validate(m.bytes(tweak));
    REQUIRE(whole.stats.parsed);
    const GltfFinding* d = find(whole, "degenerate");
    REQUIRE(d);
    CHECK(d->count == 1);
    CHECK(find(whole, "truncated") == nullptr);

    GltfValidateOptions o;
    o.limits.maxVertices = 100;
    const auto r = validate(m.bytes(tweak), o);
    REQUIRE(r.stats.parsed);
    const GltfFinding* t = find(r, "truncated");
    REQUIRE(t);
    CHECK(t->severity == "info");
    CHECK(find(r, "degenerate") == nullptr);
}

TEST_CASE("gltf validate: the element scans stop at a budget and say so") {
    // six more primitives, each with its own index accessor (30 indices) over the same data
    auto many = [](Json& j) {
        for (int k = 0; k < 6; ++k) {
            j["accessors"].push_back(j["accessors"][3]);
            Json prim = j["meshes"][0]["primitives"][0];
            prim["indices"] = 4 + k;
            j["meshes"][0]["primitives"].push_back(prim);
        }
    };
    Model m;
    m.idx.clear();
    for (int i = 0; i < 30; ++i) m.idx.push_back(std::uint16_t(i % 3));
    GltfValidateOptions o;
    o.limits.maxVertices = 30;  // 7 primitives x 3 vertices are within it; the budget is 8 x 30 = 240 elements read
    const auto r = validate(m.bytes(many), o);
    for (const GltfFinding& x : r.findings) MESSAGE(x.code << ": " << x.message);
    const GltfFinding* f = find(r, "truncated");
    REQUIRE(f);
    CHECK(f->severity == "info");
    CHECK(r.ok());

    // the same file with the default limits is read whole
    CHECK(find(validate(m.bytes(many)), "truncated") == nullptr);
    // a fault in what was read before the budget ran out is still reported
    Model bad;
    bad.pos[4] = std::nanf("");
    CHECK(find(validate(bad.bytes(many), o), "non_finite"));
}

TEST_CASE("gltf validate: sparse accessors are skipped with a note, and min/max need three numbers") {
    Model m;
    const auto sparse = validate(m.bytes([](Json& j) {
        j["accessors"][0]["sparse"] =
            Json::object({{"count", 1},
                          {"indices", Json::object({{"bufferView", 3}, {"componentType", 5123}})},
                          {"values", Json::object({{"bufferView", 0}})}});
    }));
    for (const GltfFinding& f : sparse.findings) MESSAGE(f.code << ": " << f.message);
    CHECK(find(sparse, "sparse_skipped"));
    CHECK(sparse.ok());

    Model two;
    two.posMin = Json::array({0, 0});
    const auto r = validate(two.bytes());
    const GltfFinding* f = find(r, "bounds_mismatch");
    REQUIRE(f);
    CHECK(f->message.find("3 numbers") != std::string::npos);
}

TEST_CASE("gltf validate: a non-finite finding does not claim which attribute the first hit was") {
    Model m;
    m.pos[0] = std::nanf("");
    m.nrm[0] = std::nanf("");
    const auto r = validate(m.bytes());
    const GltfFinding* f = find(r, "non_finite");
    REQUIRE(f);
    CHECK(f->count == 2);
    CHECK(f->samples == std::vector<std::string>{"/accessors/0", "/accessors/1"});
    CHECK(f->message.find("POSITION data") == std::string::npos);
    CHECK(f->message.find("NORMAL data") == std::string::npos);
}

TEST_CASE("gltf validate: one skin on one mesh is scanned once, however many nodes use it") {
    Model m;
    std::vector<std::uint8_t> extra(12, 0);
    extra[4] = 3;  // vertex 1 uses joint 3 of a skin with one joint
    const float w[12] = {1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0};
    extra.resize(12 + sizeof(w));
    std::memcpy(extra.data() + 12, w, sizeof(w));
    m.extraBin = extra;
    const auto r = validate(m.bytes([](Json& j) {
        j["nodes"][0]["skin"] = 0;
        j["nodes"].push_back(Json::object({{"name", "bone"}}));
        j["nodes"].push_back(Json::object({{"mesh", 0}, {"skin", 0}}));
        j["nodes"].push_back(Json::object({{"mesh", 0}, {"skin", 0}}));
        j["scenes"][0]["nodes"] = Json::array({0, 2, 3});
        j["skins"] = Json::array({Json::object({{"joints", Json::array({1})}})});
        const int off = j["bufferViews"][4]["byteOffset"].get<int>();
        j["bufferViews"][4]["byteLength"] = 12;
        j["bufferViews"].push_back(Json::object({{"buffer", 0}, {"byteOffset", off + 12}, {"byteLength", 48}}));
        j["accessors"].push_back(
            Json::object({{"bufferView", 4}, {"componentType", 5121}, {"count", 3}, {"type", "VEC4"}}));
        j["accessors"].push_back(
            Json::object({{"bufferView", 5}, {"componentType", 5126}, {"count", 3}, {"type", "VEC4"}}));
        j["meshes"][0]["primitives"][0]["attributes"]["JOINTS_0"] = 4;
        j["meshes"][0]["primitives"][0]["attributes"]["WEIGHTS_0"] = 5;
    }));
    const GltfFinding* f = find(r, "joint_out_of_range");
    REQUIRE(f);
    CHECK(f->count == 1);
}
