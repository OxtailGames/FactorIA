// Eight skin influences a vertex (M120 .6a) on the real device of this build: a bending cylinder whose vertices follow
// eight joints each, against the same pose blended on the CPU and drawn as a static mesh.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/rig_glb.h"
#include "fa/scene/skeleton.h"
#include "postprocess.h"
#include "renderer_test_access.h"
#include "rt_scene.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

// Errors logged while alive (the sink may run on a job thread).
struct ErrorLog {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ErrorLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level < LogLevel::Error) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~ErrorLog() { remove_log_sink(id); }
    ErrorLog(const ErrorLog&) = delete;
    ErrorLog& operator=(const ErrorLog&) = delete;
    std::string joined() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        std::string out;
        for (const std::string& line : shared->lines) out += line + "\n";
        return out;
    }
};

Json tint() { return {{"tint", Json::array({1.0, 0.0, 0.0, 1.0})}}; }

constexpr int kJoints = 8, kSegments = 16, kRings = 25;
constexpr float kHeight = 2.0f, kRadius = 0.35f, kStep = kHeight / float(kJoints - 1);

struct Cylinder {
    std::vector<float> positions, normals, weights;  // weights: kJoints per vertex, joint order, sum 1
    std::vector<std::uint16_t> indices;
};

// Every vertex follows all eight joints of the chain, the nearest ones most.
Cylinder cylinder() {
    Cylinder c;
    for (int r = 0; r < kRings; ++r) {
        const float y = kHeight * float(r) / float(kRings - 1);
        for (int s = 0; s < kSegments; ++s) {
            const float a = 6.2831853f * float(s) / float(kSegments);
            const float x = std::cos(a), z = std::sin(a);
            c.positions.insert(c.positions.end(), {x * kRadius, y, z * kRadius});
            c.normals.insert(c.normals.end(), {x, 0.0f, z});
            std::array<float, kJoints> w{};
            float sum = 0;
            for (int j = 0; j < kJoints; ++j)
                sum += w[std::size_t(j)] = 1.0f / (1.0f + 5.0f * std::fabs(y - float(j) * kStep));
            for (const float v : w) c.weights.push_back(v / sum);
        }
    }
    for (int r = 0; r + 1 < kRings; ++r)
        for (int s = 0; s < kSegments; ++s) {
            const auto at = [&](int ring, int seg) { return std::uint16_t(ring * kSegments + seg % kSegments); };
            c.indices.insert(c.indices.end(),
                             {at(r, s), at(r + 1, s), at(r + 1, s + 1), at(r, s), at(r + 1, s + 1), at(r, s + 1)});
        }
    return c;
}

// A glTF being put together: one buffer inline, one view and one accessor per array.
struct Gltf {
    std::vector<std::uint8_t> bytes;
    Json views = Json::array(), accessors = Json::array();

    template <class T>
    int add(const std::vector<T>& values, int componentType, const char* type, int width) {
        while (bytes.size() % 4) bytes.push_back(0);
        const std::size_t at = bytes.size(), size = values.size() * sizeof(T);
        bytes.resize(at + size);
        std::memcpy(bytes.data() + at, values.data(), size);
        views.push_back({{"buffer", 0}, {"byteOffset", at}, {"byteLength", size}});
        Json a = {{"bufferView", views.size() - 1},
                  {"componentType", componentType},
                  {"count", values.size() / std::size_t(width)},
                  {"type", type}};
        accessors.push_back(a);
        return int(accessors.size()) - 1;
    }
    std::string text(Json root) {
        root["asset"] = {{"version", "2.0"}};
        root["buffers"] = Json::array(
            {{{"byteLength", bytes.size()},
              {"uri", "data:application/octet-stream;base64," + base64_encode(bytes.data(), bytes.size())}}});
        root["bufferViews"] = views;
        root["accessors"] = accessors;
        return root.dump();
    }
};

Json bounds_of(const std::vector<float>& p, bool top) {
    Json out = Json::array();
    for (int k = 0; k < 3; ++k) {
        float v = p[std::size_t(k)];
        for (std::size_t i = std::size_t(k); i < p.size(); i += 3) v = top ? std::max(v, p[i]) : std::min(v, p[i]);
        out.push_back(v);
    }
    return out;
}

// The rig: a chain of eight joints up the cylinder; the clip "Bend" turns each of the seven above the root about Z.
void write_skinned(const char* path, const Cylinder& c) {
    Gltf g;
    const std::size_t count = c.positions.size() / 3;
    std::vector<std::uint16_t> joints0, joints1;
    std::vector<float> weights0, weights1;
    for (std::size_t v = 0; v < count; ++v)
        for (int k = 0; k < 4; ++k) {
            joints0.push_back(std::uint16_t(k));
            joints1.push_back(std::uint16_t(k + 4));
            weights0.push_back(c.weights[v * kJoints + std::size_t(k)]);
            weights1.push_back(c.weights[v * kJoints + std::size_t(k) + 4]);
        }
    const int pos = g.add(c.positions, 5126, "VEC3", 3);
    g.accessors[std::size_t(pos)]["min"] = bounds_of(c.positions, false);
    g.accessors[std::size_t(pos)]["max"] = bounds_of(c.positions, true);
    Json attributes = {{"POSITION", pos}, {"NORMAL", g.add(c.normals, 5126, "VEC3", 3)}};
    attributes["JOINTS_0"] = g.add(joints0, 5123, "VEC4", 4);
    attributes["WEIGHTS_0"] = g.add(weights0, 5126, "VEC4", 4);
    attributes["JOINTS_1"] = g.add(joints1, 5123, "VEC4", 4);
    attributes["WEIGHTS_1"] = g.add(weights1, 5126, "VEC4", 4);
    const int indices = g.add(c.indices, 5123, "SCALAR", 1);
    std::vector<float> inverse;
    for (int j = 0; j < kJoints; ++j) {
        const float m[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -float(j) * kStep, 0, 1};
        inverse.insert(inverse.end(), m, m + 16);
    }
    const int inverseBind = g.add(inverse, 5126, "MAT4", 16);
    const std::vector<float> times = {0.0f, 1.0f};
    const int input = g.add(times, 5126, "SCALAR", 1);
    g.accessors[std::size_t(input)]["min"] = Json::array({0.0});
    g.accessors[std::size_t(input)]["max"] = Json::array({1.0});
    const float half = 0.5f * radians(22.0f);
    const std::vector<float> turn = {0, 0, 0, 1, 0, 0, std::sin(half), std::cos(half)};
    const int output = g.add(turn, 5126, "VEC4", 4);

    Json nodes = Json::array({{{"name", "body"}, {"mesh", 0}, {"skin", 0}}});
    Json skinJoints = Json::array(), channels = Json::array();
    for (int j = 0; j < kJoints; ++j) {
        Json node = {{"name", "j" + std::to_string(j)}};
        if (j > 0) node["translation"] = Json::array({0.0f, kStep, 0.0f});
        if (j + 1 < kJoints) node["children"] = Json::array({j + 2});
        nodes.push_back(node);
        skinJoints.push_back(j + 1);
        if (j > 0) channels.push_back({{"sampler", 0}, {"target", {{"node", j + 1}, {"path", "rotation"}}}});
    }
    Json root = {
        {"scene", 0},
        {"scenes", Json::array({{{"nodes", Json::array({0, 1})}}})},
        {"nodes", nodes},
        {"meshes", Json::array({{{"primitives", Json::array({{{"attributes", attributes}, {"indices", indices}}})}}})},
        {"skins", Json::array({{{"joints", skinJoints}, {"inverseBindMatrices", inverseBind}}})},
        {"animations", Json::array({{{"name", "Bend"},
                                     {"samplers", Json::array({{{"input", input}, {"output", output}}})},
                                     {"channels", channels}}})}};
    REQUIRE(fs::write_text(path, g.text(root)).ok());
}

// The same pose blended here, from the test's own weights (not the reader's), with at most `limit` of the heaviest.
void write_posed(const char* path, const Cylinder& c, const char* rig, float seconds, int limit) {
    auto sk = load_skeleton(rig);
    REQUIRE_MESSAGE(sk.ok(), (sk.ok() ? std::string() : sk.error().message));
    REQUIRE((*sk)->clips.size() == 1);
    Pose pose = rest_pose(**sk);
    sample_clip(**sk, (*sk)->clips[0], seconds, pose);
    const std::vector<Mat4> palette = skin_palette(**sk, pose, 0);
    REQUIRE(palette.size() == std::size_t(kJoints));
    Cylinder out = c;
    for (std::size_t v = 0; v < c.positions.size() / 3; ++v) {
        std::array<int, kJoints> order{};
        for (int j = 0; j < kJoints; ++j) order[std::size_t(j)] = j;
        const float* w = c.weights.data() + v * kJoints;
        std::stable_sort(order.begin(), order.end(), [&](int a, int b) { return w[a] > w[b]; });
        float sum = 0;
        for (int k = 0; k < limit; ++k) sum += w[order[std::size_t(k)]];
        const Vec3 p{c.positions[v * 3], c.positions[v * 3 + 1], c.positions[v * 3 + 2]};
        const Vec3 n{c.normals[v * 3], c.normals[v * 3 + 1], c.normals[v * 3 + 2]};
        Vec3 at{}, normal{};
        for (int k = 0; k < limit; ++k) {
            const int j = order[std::size_t(k)];
            const float share = w[j] / sum;
            at = at + palette[std::size_t(j)].transform_point(p) * share;
            normal = normal +
                     (palette[std::size_t(j)].transform_point(n) - palette[std::size_t(j)].transform_point({})) * share;
        }
        normal = normalize(normal);
        out.positions[v * 3] = at.x, out.positions[v * 3 + 1] = at.y, out.positions[v * 3 + 2] = at.z;
        out.normals[v * 3] = normal.x, out.normals[v * 3 + 1] = normal.y, out.normals[v * 3 + 2] = normal.z;
    }
    Gltf g;
    const int pos = g.add(out.positions, 5126, "VEC3", 3);
    g.accessors[std::size_t(pos)]["min"] = bounds_of(out.positions, false);
    g.accessors[std::size_t(pos)]["max"] = bounds_of(out.positions, true);
    const Json attributes = {{"POSITION", pos}, {"NORMAL", g.add(out.normals, 5126, "VEC3", 3)}};
    const int indices = g.add(out.indices, 5123, "SCALAR", 1);
    Json root = {
        {"scene", 0},
        {"scenes", Json::array({{{"nodes", Json::array({0})}}})},
        {"nodes", Json::array({{{"mesh", 0}}})},
        {"meshes", Json::array({{{"primitives", Json::array({{{"attributes", attributes}, {"indices", indices}}})}}})}};
    REQUIRE(fs::write_text(path, g.text(root)).ok());
}

constexpr const char* kRig = "assets/skin8.gltf";

struct Files {
    Cylinder c = cylinder();
    Files() {
        write_skinned(kRig, c);
        write_posed("assets/posed8_a.gltf", c, kRig, 0.5f, 8);
        write_posed("assets/posed8_b.gltf", c, kRig, 0.25f, 8);
        write_posed("assets/posed4_a.gltf", c, kRig, 0.5f, 4);
        write_posed("assets/posed4_b.gltf", c, kRig, 0.25f, 4);
    }
};

void stage(World& w) {
    Entity cam = make(w, "cam", {-0.4f, 1.6f, 4.6f});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 55;
    w.get<Transform>(cam)->rotation = {-8, -5, 0};
    Entity sun = make(w, "sun", {0, 5, 0});
    w.get<Transform>(sun)->rotation = {-40, 35, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    Entity floor = make(w, "floor", {0, -0.05f, 0});
    w.get<Transform>(floor)->scale = {12, 1, 12};
    w.add<MeshRenderer>(floor).mesh = "plane";
}

// Two rigs with the same mesh in different poses (one instanced batch where the renderer batches them).
Entity add_rig(World& w, float x, float seconds, const char* material = "") {
    Entity rig = make(w, "rig", {x, 0, 0});
    auto& mr = w.add<MeshRenderer>(rig);
    mr.mesh = kRig;
    mr.material = material;
    if (*material) mr.materialParams = tint();
    auto& a = w.add<Animator>(rig);
    a.clip = "Bend";
    a.time = seconds;
    a.speed = 0;
    return rig;
}

void add_posed(World& w, float x, const char* mesh, const char* material = "") {
    Entity e = make(w, "posed", {x, 0, 0});
    auto& mr = w.add<MeshRenderer>(e);
    mr.mesh = mesh;
    mr.material = material;
    if (*material) mr.materialParams = tint();
}

Image skinned_picture(Gfx& g, const char* material = "") {
    World w;
    stage(w);
    const Entity a = add_rig(w, -0.2f, 0.0f, material);
    const Entity b = add_rig(w, 1.3f, 0.0f, material);
    update_animators(w, 0.0f);  // enters the clip; the seek comes after
    w.get<Animator>(a)->time = 0.5f;
    w.get<Animator>(b)->time = 0.25f;
    update_animators(w, 0.0f);
    Image img;
    for (int i = 0; i < 6; ++i) img = g.render(w);
    return img;
}

Image posed_picture(Gfx& g, const char* a, const char* b, const char* material = "") {
    World w;
    stage(w);
    add_posed(w, -0.2f, a, material);
    add_posed(w, 1.3f, b, material);
    Image img;
    for (int i = 0; i < 6; ++i) img = g.render(w);
    return img;
}

double error(const Image& a, const Image& b) { return diff_images(a, b, 2.0f / 255.0f).meanError; }

// FA_SKIN_TEST_DUMP=<folder>: the pictures of these cases, to look at when one differs.
void dump(const Image& img, const char* name) {
    if (const char* folder = std::getenv("FA_SKIN_TEST_DUMP"))
        (void)save_png(img, std::string(folder) + "/" + name + ".png");
}

// ---- rigs of many bones (rig_to_glb) ---------------------------------------------------------------------------------

// A square tube from y = 0 to kHeight; `bend` radians turns what is above the middle about Z, the way the last bone of
// the rig below does.
MeshData tube(float bend) {
    constexpr int kLevels = 9;
    MeshInput in;
    const float corner[4][2] = {{-0.25f, 0.25f}, {0.25f, 0.25f}, {0.25f, -0.25f}, {-0.25f, -0.25f}};
    for (int r = 0; r < kLevels; ++r) {
        const float y = kHeight * float(r) / float(kLevels - 1);
        for (const auto& c : corner) {
            const bool turned = r > kLevels / 2;
            const float dy = y - kHeight * 0.5f, cs = std::cos(bend), sn = std::sin(bend);
            if (turned)
                in.positions.insert(in.positions.end(),
                                    {c[0] * cs - dy * sn, kHeight * 0.5f + c[0] * sn + dy * cs, c[1]});
            else
                in.positions.insert(in.positions.end(), {c[0], y, c[1]});
        }
    }
    for (int r = 0; r + 1 < kLevels; ++r)
        for (int s = 0; s < 4; ++s) {
            const auto at = [](int ring, int seg) { return std::uint32_t(ring * 4 + seg % 4); };
            in.indices.insert(in.indices.end(),
                              {at(r, s), at(r, s + 1), at(r + 1, s + 1), at(r, s), at(r + 1, s + 1), at(r + 1, s)});
        }
    in.hasIndices = true;
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    return std::move(*data);
}

// A generated rig of `bones` bones (a chain; only the last one is away from the origin): the tube above the middle
// follows the last, the rest the first. The clip "Bend" turns the last bone by 90 degrees in a second.
void write_long_rig(const char* path, std::size_t bones) {
    const MeshData model = tube(0.0f);
    RigFit fit;
    fit.templateName = "generic";
    for (std::size_t i = 0; i < bones; ++i) {
        RigBoneFit b;
        b.name = "b" + std::to_string(i);
        b.role = "chain";
        b.parentIndex = int(i) - 1;
        b.head = {0, i + 1 == bones ? kHeight * 0.5f : 0.0f, 0};
        b.tail = {0, b.head.y + 0.1f, 0};
        fit.bones.push_back(b);
    }
    RigWeights weights;
    for (std::size_t v = 0; v < model.positions.size() / 3; ++v) {
        const bool upper = model.positions[v * 3 + 1] > kHeight * 0.5f + 0.01f;
        weights.joints.insert(weights.joints.end(), {std::uint16_t(upper ? bones - 1 : 0), 0, 0, 0});
        weights.weights.insert(weights.weights.end(), {1.0f, 0.0f, 0.0f, 0.0f});
    }
    auto glb = rig_to_glb(model, fit, path, &weights);
    REQUIRE_MESSAGE(glb.ok(), (glb.ok() ? std::string() : glb.error().to_string()));

    // the clip, added to the .glb: its keys in a second buffer
    const std::vector<std::uint8_t>& in = *glb;
    const auto u32 = [&](std::size_t at) {
        std::uint32_t v = 0;
        std::memcpy(&v, in.data() + at, 4);
        return v;
    };
    const std::size_t jsonSize = u32(12);
    Json root = Json::parse(std::string(reinterpret_cast<const char*>(in.data()) + 20, jsonSize));
    const float half = 0.5f * radians(90.0f);
    const std::vector<float> keys = {0.0f, 1.0f, 0, 0, 0, 1, 0, 0, std::sin(half), std::cos(half)};
    const std::size_t buffer = root["buffers"].size(), view = root["bufferViews"].size(),
                      accessor = root["accessors"].size();
    root["buffers"].push_back(
        {{"byteLength", keys.size() * 4},
         {"uri", "data:application/octet-stream;base64," +
                     base64_encode(reinterpret_cast<const std::uint8_t*>(keys.data()), keys.size() * 4)}});
    root["bufferViews"].push_back({{"buffer", buffer}, {"byteLength", 8}});
    root["bufferViews"].push_back({{"buffer", buffer}, {"byteOffset", 8}, {"byteLength", 32}});
    root["accessors"].push_back({{"bufferView", view},
                                 {"componentType", 5126},
                                 {"count", 2},
                                 {"type", "SCALAR"},
                                 {"min", Json::array({0.0})},
                                 {"max", Json::array({1.0})}});
    root["accessors"].push_back({{"bufferView", view + 1}, {"componentType", 5126}, {"count", 2}, {"type", "VEC4"}});
    root["animations"] = Json::array(
        {{{"name", "Bend"},
          {"samplers", Json::array({{{"input", accessor}, {"output", accessor + 1}}})},
          {"channels", Json::array({{{"sampler", 0}, {"target", {{"node", bones}, {"path", "rotation"}}}}})}}});
    std::string text = root.dump();
    while (text.size() % 4) text += ' ';
    std::vector<std::uint8_t> out(in.begin(), in.begin() + 8);
    const auto put = [&](std::size_t v) {
        for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
    };
    const std::size_t rest = 20 + jsonSize;  // the BIN chunk, as it was
    put(20 + text.size() + (in.size() - rest));
    put(text.size());
    put(0x4E4F534A);
    out.insert(out.end(), text.begin(), text.end());
    out.insert(out.end(), in.begin() + std::ptrdiff_t(rest), in.end());
    REQUIRE(fs::write_bytes(path, out.data(), out.size()).ok());
}

void write_tube(const char* path, float bend) {
    auto glb = mesh_to_glb(tube(bend), path);
    REQUIRE(glb.ok());
    REQUIRE(fs::write_bytes(path, glb->data(), glb->size()).ok());
}

}  // namespace

TEST_CASE("skin influences: a Crowd draws eight influences baked as it draws them skinned, and four when limited") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    ensure_builtin_components();
    if (!TypeRegistry::global().find("Crowd")) return;  // a playable tree leaves it out
    g.renderer.clear_asset_cache();
    const Cylinder c = cylinder();
    write_skinned(kRig, c);
    auto sk = load_skeleton(kRig);
    REQUIRE(sk.ok());
    auto baked = bake_named_clip(**sk, "Bend", kBakeDefaultFps, true);
    REQUIRE(baked.ok());
    const float phase = (std::floor(float((*baked)->frames) * 0.5f) + 0.05f) / float((*baked)->frames);
    const auto picture = [&](CrowdTier tier) {
        World w;
        stage(w);
        Entity e = make(w, "crowd", {0, 0, 0});
        w.add<MeshRenderer>(e).mesh = kRig;
        auto& crowd = w.add<Crowd>(e);
        crowd.model = kRig;
        crowd.clips = Json::object({{"idle", "Bend"}, {"walk", "Bend"}, {"run", "Bend"}});
        for (const float x : {-0.2f, 1.3f}) {
            crowd.rt.position.push_back({x, 0, 0});
            crowd.rt.velocity.push_back({0, 0, 0});
            crowd.rt.facing.push_back(0);
            crowd.rt.phase.push_back(phase);
            crowd.rt.clipIndex.push_back(1);
            crowd.rt.tint.push_back(0xFFFFFFu);
            crowd.rt.tier.push_back(tier);
            crowd.rt.alive.push_back(1);
        }
        Image img;
        for (int i = 0; i < 6; ++i) img = g.render(w);
        CHECK(g.renderer.stats().crowdBaked == (tier == CrowdTier::Baked ? 2 : 0));
        CHECK(g.renderer.stats().crowdFull == (tier == CrowdTier::Full ? 2 : 0));
        return img;
    };
    ErrorLog log;
    const Image full = picture(CrowdTier::Full);
    const Image bakedEight = picture(CrowdTier::Baked);
    QualityLimits limits;
    limits.maxSkinInfluences = 4;
    g.renderer.set_quality(limits);
    const Image bakedFour = picture(CrowdTier::Baked);
    g.renderer.set_quality(QualityLimits{});
    CHECK(log.joined() == "");
    dump(full, "crowd_full");
    dump(bakedEight, "crowd_baked8");
    const double apart = error(bakedEight, bakedFour);
    INFO("baked against full " << error(bakedEight, full) << ", 8 against 4 " << apart);
    CHECK(apart > 1e-4);
    CHECK(error(bakedEight, full) < apart * 0.25);
}

TEST_CASE("skin influences: rigs of 129 and 512 bones draw what their last bone does") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    write_tube("assets/tube_rest.glb", 0.0f);
    write_tube("assets/tube_bent.glb", radians(45.0f));
    ErrorLog log;
    const Image rest = posed_picture(g, "assets/tube_rest.glb", "assets/tube_rest.glb");
    const Image bent = posed_picture(g, "assets/tube_bent.glb", "assets/tube_bent.glb");
    const double apart = error(rest, bent);
    CHECK(apart > 1e-3);
    for (const auto& [bones, path] :
         {std::pair<std::size_t, const char*>{129, "assets/rig129.glb"}, {512, "assets/rig512bones.glb"}}) {
        CAPTURE(bones);
        write_long_rig(path, bones);
        World w;
        stage(w);
        for (const float x : {-0.2f, 1.3f}) {
            Entity e = make(w, "rig", {x, 0, 0});
            w.add<MeshRenderer>(e).mesh = path;
            auto& a = w.add<Animator>(e);
            a.clip = "Bend";
            a.speed = 0;
        }
        update_animators(w, 0.0f);  // enters the clip; the seek comes after
        w.each<Animator>([](Entity, Animator& a) { a.time = 0.5f; });
        update_animators(w, 0.0f);
        Image img;
        for (int i = 0; i < 6; ++i) img = g.render(w);
        INFO("off the CPU pose by " << error(img, bent) << " of " << apart);
        CHECK(error(img, bent) < apart * 0.1);
    }
    CHECK(log.joined() == "");
}

TEST_CASE("skin influences: eight joints a vertex draw as the CPU blends them, shadows included; a limit of four too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const Files files;
    ErrorLog log;
    const Image eight = skinned_picture(g);
    const Image cpu8 = posed_picture(g, "assets/posed8_a.gltf", "assets/posed8_b.gltf");
    const Image cpu4 = posed_picture(g, "assets/posed4_a.gltf", "assets/posed4_b.gltf");
    dump(eight, "eight");
    dump(cpu8, "cpu8");
    QualityLimits limits;
    limits.maxSkinInfluences = 4;
    g.renderer.set_quality(limits);
    const Image four = skinned_picture(g);
    g.renderer.set_quality(QualityLimits{});
    CHECK(log.joined() == "");
    const double apart = error(cpu8, cpu4);
    INFO("8 against its CPU twin " << error(eight, cpu8) << ", 4 against its own " << error(four, cpu4)
                                   << ", 8 against 4 on the CPU " << apart);
    CHECK(apart > 1e-3);  // the weights past the fourth move something that shows
    CHECK(error(eight, cpu8) < apart * 0.1);
    CHECK(error(four, cpu4) < apart * 0.1);
}

TEST_CASE("skin influences: the wide vertex keeps its influences first, wherever the file has its zeros") {
    struct Case {
        std::array<int, 8> joint;
        std::array<float, 8> weight;
        std::vector<int> kept;
    };
    const float tiny = 0.000001f;  // under half of 1/65535: stored as 0
    const std::vector<Case> cases = {
        {{3, 0, 0, 0, 0, 0, 0, 0}, {1.0f, 0, 0, 0, 0, 0, 0, 0}, {3}},
        {{9, 4, 9, 6, 0, 0, 0, 0}, {0, 0.5f, 0, 0.5f, 0, 0, 0, 0}, {4, 6}},
        {{0, 1, 0, 0, 0, 0, 0, 0}, {0, 1.0f, 0, 0, 0, 0, 0, 0}, {1}},
        {{5, 300, 2, 0, 0, 0, 0, 511}, {0.25f, tiny, -1.0f, 0, 0, 0, 0, 0.75f}, {5, 511}},
        {{7, 6, 5, 4, 3, 2, 1, 0}, {0.3f, 0.2f, 0.1f, 0.1f, 0.1f, 0.1f, 0.05f, 0.05f}, {7, 6, 5, 4, 3, 2, 1, 0}}};
    for (const Case& c : cases) {
        CAPTURE(c.kept);
        const SkinVertexWide v = pack_skin_vertex_wide(c.joint, c.weight);
        int sum = 0;
        for (int k = 0; k < 8; ++k) {
            sum += v.weights[k];
            CHECK((v.weights[k] > 0) == (k < int(c.kept.size())));  // the shader stops at the first 0
            if (k >= int(c.kept.size())) continue;
            CHECK(skin_joint(v, k) == c.kept[std::size_t(k)]);
            const auto from = std::find_if(c.joint.begin(), c.joint.end(), [&](const int& j) {
                return j == skin_joint(v, k) && c.weight[std::size_t(&j - c.joint.data())] > tiny;
            });
            REQUIRE(from != c.joint.end());
            CHECK(skin_weight(v, k) == doctest::Approx(c.weight[std::size_t(from - c.joint.begin())]).epsilon(0.001));
        }
        CHECK(sum == 65535);
    }
}

TEST_CASE("skin influences: a custom material draws a mesh of eight influences with its own skinned program") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const Files files;
    ErrorLog log;
    const char* material = "materials/full_inst.material.json";
    const Image skinned = skinned_picture(g, material);
    const Image posed = posed_picture(g, "assets/posed8_a.gltf", "assets/posed8_b.gltf", material);
    const Image other = posed_picture(g, "assets/posed4_a.gltf", "assets/posed4_b.gltf", material);
    CHECK(log.joined() == "");
    CHECK(g.renderer.stats().materialFallbacks.empty());
    INFO("against the CPU twin " << error(skinned, posed) << ", 8 against 4 on the CPU " << error(posed, other));
    CHECK(error(posed, other) > 1e-3);
    CHECK(error(skinned, posed) < error(posed, other) * 0.1);
}

TEST_CASE("skin influences: ray traced shadows of a mesh of eight influences match the CPU blend") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const Files files;
    RayTracingSettings on;
    on.enabled = true;
    on.shadows = RtShadows::Hard;
    g.renderer.set_ray_tracing(on);
    const Image skinned = skinned_picture(g);
    const RtScene* scene = RendererTestAccess::rt_scene(g.renderer);
    const bool traces = scene && scene->active() && scene->stats().skinnedInstances == 2;
    const Image posed = posed_picture(g, "assets/posed8_a.gltf", "assets/posed8_b.gltf");
    const Image four = posed_picture(g, "assets/posed4_a.gltf", "assets/posed4_b.gltf");
    g.renderer.set_ray_tracing(RayTracingSettings{});
    if (!traces) {
        MESSAGE("this device does not trace rays: the traced pictures are not checked");
        return;
    }
    INFO("against the CPU twin " << error(skinned, posed) << ", 8 against 4 on the CPU " << error(posed, four));
    CHECK(error(skinned, posed) < error(posed, four) * 0.15);
}

TEST_CASE("skin influences: velocity uses the eight influences of the previous pose too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const Files files;
    Renderer r;
    RendererDesc d;
    d.designWidth = 320;
    d.designHeight = 180;
    d.sampleCount = 1;
    d.headless = true;
    d.adoptContext = true;
    std::string err;
    REQUIRE_MESSAGE(r.init(d, g.gpu.environment(), &err), err);
    RendererTestAccess::force_velocity(r, true);
    World w;
    stage(w);
    const Entity rig = add_rig(w, 0.0f, 0.3f);
    auto frame = [&](float seconds) {
        w.get<Animator>(rig)->time = seconds;
        update_animators(w, 0.0f);
        r.begin_frame();
        r.render_world(w, 0.0f);
        r.end_frame();
        g.gpu.end_frame();
    };
    // The largest motion (uv units) of any pixel that holds a vector.
    auto largest = [&]() {
        std::vector<float> px;
        int width = 0, height = 0;
        std::string why;
        const bool read = RendererTestAccess::read_velocity(r, px, width, height, &why);
        INFO("read_velocity: " << why);
        REQUIRE(read);
        float out = 0;
        for (std::size_t i = 0; i + 3 < px.size(); i += 4) {
            if (VelocityRef::is_none(px[i]) || VelocityRef::is_none(px[i + 1])) continue;
            out = std::max({out, std::fabs(px[i]), std::fabs(px[i + 1])});
        }
        return out;
    };
    frame(0.3f);
    frame(0.3f);
    frame(0.3f);
    CHECK(largest() < 2e-3f);  // nothing moved: both poses are blended the same way
    frame(0.4f);
    const float moved = largest();
    CHECK(moved > 0.01f);
    CHECK(moved < 0.2f);
    r.shutdown();
}
