// Collider3D.meshError: a mesh collider cut from the model's cluster file.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <string>
#include <system_error>
#include <vector>

#include "fa/core/fs.h"
#include "fa/physics/physics.h"
#include "fa/scene/mesh_cluster_model.h"

using namespace fa;

namespace {

constexpr int kCells = 160;     // of the ground, each way
constexpr float kSize = 20.0f;  // metres
constexpr int kTriangles = 2 * kCells * kCells;
constexpr float kError = 0.05f;

struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_mesh_error_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

// Hills, with bumps far smaller than the error asked for.
float height(float x, float z) {
    return 0.8f * std::sin(x * 0.6f) * std::cos(z * 0.5f) + 0.008f * std::sin(x * 9.0f) * std::sin(z * 9.0f);
}

std::string write_ground() {
    std::vector<float> positions;
    std::vector<std::uint32_t> indices;
    for (int z = 0; z <= kCells; ++z)
        for (int x = 0; x <= kCells; ++x) {
            const float px = kSize * (float(x) / kCells - 0.5f), pz = kSize * (float(z) / kCells - 0.5f);
            positions.insert(positions.end(), {px, height(px, pz), pz});
        }
    for (int z = 0; z < kCells; ++z)
        for (int x = 0; x < kCells; ++x) {
            const auto a = std::uint32_t(z * (kCells + 1) + x), b = a + 1, c = a + kCells + 1, d = c + 1;
            indices.insert(indices.end(), {a, c, b, b, c, d});
        }
    const std::size_t vertexBytes = positions.size() * 4, indexBytes = indices.size() * 4;
    std::vector<std::uint8_t> bin(vertexBytes + indexBytes);
    std::memcpy(bin.data(), positions.data(), vertexBytes);
    std::memcpy(bin.data() + vertexBytes, indices.data(), indexBytes);
    Json doc = Json::parse(R"({"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0}], "meshes": [{"primitives": [{"attributes": {"POSITION": 0}, "indices": 1}]}],
        "accessors": [{"bufferView": 0, "componentType": 5126, "type": "VEC3", "min": [-10, -1, -10],
        "max": [10, 1, 10]}, {"bufferView": 1, "componentType": 5125, "type": "SCALAR"}]})");
    doc["accessors"][0]["count"] = positions.size() / 3;
    doc["accessors"][1]["count"] = indices.size();
    doc["bufferViews"] = Json::array({Json{{"buffer", 0}, {"byteOffset", 0}, {"byteLength", vertexBytes}},
                                      Json{{"buffer", 0}, {"byteOffset", vertexBytes}, {"byteLength", indexBytes}}});
    doc["buffers"] = Json::array({Json{{"byteLength", bin.size()}, {"uri", "ground.bin"}}});
    REQUIRE(fs::write_bytes("models/ground.bin", bin.data(), bin.size()).ok());
    REQUIRE(fs::write_text("models/ground.gltf", doc.dump()).ok());
    return "models/ground.gltf";
}

struct Ground {
    World world;
    Physics physics;
    Entity ground;
    Ground(const std::string& model, float meshError) {
        physics.init(PhysicsSettings{});
        ground = world.create("ground", "ground");
        Collider3D& c = world.add<Collider3D>(ground);
        c.shape = ColliderShape3D::Mesh;
        c.mesh = model;
        c.meshError = meshError;
    }
    void step() {
        physics.step(world, 1.0f / 60.0f);
        world.advance_clock(1.0f / 60.0f);
        world.flush();
    }
    int triangles() const {
        for (const Json& j : physics.debug_state(world))
            if (j["entity"] == "ground") return j.value("triangles", 0);
        return 0;
    }
};

}  // namespace

TEST_CASE("physics mesh error: a coarser collider of the model's clusters, with no hole for a ball or a ray") {
    TempProject project;
    const std::string model = write_ground();

    SUBCASE("without a cluster file the source mesh collides") {
        Ground g(model, kError);
        g.step();
        CHECK(g.triangles() == kTriangles);
    }

    const auto made = clusters::cluster_model(model, clusters::Mode::On, ImportLimits{});
    REQUIRE(made.ok());
    REQUIRE(!made->file.empty());

    SUBCASE("the cut is coarser, near the source, closed, and the same each time") {
        const auto cut = clusters::cluster_geometry(model, kError, ImportLimits{});
        const auto again = clusters::cluster_geometry(model, kError, ImportLimits{});
        REQUIRE(cut.ok());
        REQUIRE(again.ok());
        CHECK((*cut)->indices == (*again)->indices);
        REQUIRE((*cut)->positions.size() == (*again)->positions.size());
        CHECK(std::memcmp((*cut)->positions.data(), (*again)->positions.data(),
                          (*cut)->positions.size() * sizeof(Vec3)) == 0);
        CHECK((*cut)->indices.size() / 3 < kTriangles / 4);

        Ground coarse(model, kError);
        coarse.step();
        CHECK(coarse.triangles() == int((*cut)->indices.size() / 3));
        int missed = 0;
        float worst = 0.0f;
        for (int z = 0; z < 97; ++z)
            for (int x = 0; x < 97; ++x) {
                const float px = -9.6f + 0.2f * float(x), pz = -9.6f + 0.2f * float(z);
                const auto hit = coarse.physics.raycast3d(coarse.world, {px, 5.0f, pz}, {0, -1, 0}, 10.0f);
                if (!hit)
                    ++missed;
                else
                    worst = std::max(worst, std::abs(hit->point.y - height(px, pz)));
            }
        CHECK(missed == 0);
        CHECK(worst < 2.0f * kError);

        // The field is read as it is now.
        coarse.world.get<Collider3D>(coarse.ground)->meshError = 0.0f;
        coarse.step();
        CHECK(coarse.triangles() == kTriangles);
    }

    SUBCASE("balls roll over it and stay on top") {
        Ground g(model, kError);
        std::vector<Entity> balls;
        for (int i = 0; i < 12; ++i) {
            const std::string id = "ball" + std::to_string(i);
            const Entity e = g.world.create(id, id);
            const float x = -6.0f + 1.1f * float(i), z = -5.0f + 0.9f * float(i);
            g.world.get<Transform>(e)->position = {x, height(x, z) + 1.5f, z};
            Collider3D& c = g.world.add<Collider3D>(e);
            c.shape = ColliderShape3D::Sphere;
            c.radius = 0.2f;
            g.world.add<RigidBody3D>(e);
            balls.push_back(e);
        }
        float lowest = 1.0f, travelled = 0.0f;
        for (int step = 0; step < 240; ++step) {
            g.step();
            for (const Entity e : balls) {
                const Vec3 p = g.world.world_position(e);
                if (std::abs(p.x) < 9.8f && std::abs(p.z) < 9.8f) lowest = std::min(lowest, p.y - height(p.x, p.z));
            }
        }
        for (int i = 0; i < 12; ++i)
            travelled = std::max(travelled, std::abs(g.world.world_position(balls[std::size_t(i)]).x -
                                                     (-6.0f + 1.1f * float(i))));
        CHECK(lowest > 0.2f - 2.0f * kError);  // the centre stays about a radius above the source
        CHECK(travelled > 1.0f);
    }
}
