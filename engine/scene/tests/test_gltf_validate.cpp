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
            {{"primitives",
              Json::array({Json::object({{"attributes", Json::object({{"POSITION", 0}, {"NORMAL", 1}, {"TEXCOORD_0", 2}})},
                                         {"indices", 3}})})}})});
        j["bufferViews"] = Json::array({view(oPos, pos.size() * 4), view(oNrm, nrm.size() * 4), view(oUv, uv.size() * 4),
                                        view(oIdx, idx.size() * 2)});
        if (!extraBin.empty()) j["bufferViews"].push_back(view(oExtra, bin.size() - oExtra));
        j["accessors"] = Json::array(
            {Json::object({{"bufferView", 0}, {"componentType", 5126}, {"count", pos.size() / 3}, {"type", "VEC3"},
                           {"min", posMin}, {"max", posMax}}),
             Json::object({{"bufferView", 1}, {"componentType", 5126}, {"count", nrm.size() / 3}, {"type", "VEC3"}}),
             Json::object({{"bufferView", 2}, {"componentType", 5126}, {"count", uv.size() / 2}, {"type", "VEC2"}}),
             Json::object({{"bufferView", 3}, {"componentType", 5123}, {"count", idx.size()}, {"type", "SCALAR"}})});
        j["buffers"] = Json::array({Json::object(
            {{"byteLength", bin.size()}, {"uri", "data:application/octet-stream;base64," + base64(bin)}})});
        if (tweak) tweak(j);
        const std::string text = j.dump();
        return std::vector<std::uint8_t>(text.begin(), text.end());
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
    CHECK(find(validate(m.bytes([](Json& j) { j["bufferViews"][1]["byteOffset"] = j["bufferViews"][1]["byteOffset"].get<int>() + 2; })), "accessor_alignment"));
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
        j["bufferViews"].push_back(Json::object({{"buffer", 0}, {"byteOffset", j["bufferViews"][4]["byteOffset"].get<int>() + 12}, {"byteLength", 48}}));
        j["accessors"].push_back(Json::object({{"bufferView", 4}, {"componentType", 5121}, {"count", 3}, {"type", "VEC4"}}));
        j["accessors"].push_back(Json::object({{"bufferView", 5}, {"componentType", 5126}, {"count", 3}, {"type", "VEC4"}}));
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

    SUBCASE("a skin with 129 joints") {
        Model plain;
        const auto big = plain.bytes([](Json& j) {
            j["nodes"][0]["skin"] = 0;
            Json joints = Json::array();
            for (int i = 0; i < 129; ++i) {
                j["nodes"].push_back(Json::object({{"name", "j"}}));
                joints.push_back(i + 1);
            }
            j["skins"] = Json::array({Json::object({{"joints", joints}})});
        });
        CHECK(find(validate(big), "skin_joints"));
    }
}

TEST_CASE("gltf validate: materials without UVs or tangents") {
    Model m;
    const auto bytes = m.bytes([](Json& j) {
        j["meshes"][0]["primitives"][0]["material"] = 0;
        j["materials"] = Json::array({Json::object({{"normalTexture", Json::object({{"index", 0}})},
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
        j["accessors"][0] = Json::object({{"bufferView", 4}, {"componentType", 5122}, {"normalized", true}, {"count", 3}, {"type", "VEC3"}});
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
        j["bufferViews"][0] = Json::object(
            {{"buffer", 0}, {"byteLength", 36},
             {"extensions", Json::object({{"EXT_meshopt_compression",
                                           Json::object({{"buffer", 0}, {"byteOffset", 0}, {"byteLength", 12}, {"byteStride", 12},
                                                         {"mode", "ATTRIBUTES"}, {"count", 3}})}})}});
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
        o.readSidecar = [&](const std::string& uri, std::vector<std::uint8_t>& out) {
            if (uri != "m.bin") return false;
            out.assign(size, 0);
            return true;
        };
        const auto r = validate(external, o);
        CHECK(find(r, "buffer_missing") == nullptr);
    }
    SUBCASE("a uri that leaves the folder is never asked for") {
        bool asked = false;
        GltfValidateOptions o;
        o.readSidecar = [&](const std::string&, std::vector<std::uint8_t>&) {
            asked = true;
            return true;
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
        n += validate(bad).findings.size() >= 0 ? 1 : 0;
    }
    for (std::size_t len = 0; len < good.size(); len += 41) {
        const std::vector<std::uint8_t> cut(good.begin(), good.begin() + std::ptrdiff_t(len));
        n += validate(cut).findings.size() >= 0 ? 1 : 0;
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
