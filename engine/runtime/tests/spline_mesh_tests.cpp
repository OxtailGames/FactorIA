// SplineMesh (docs/modeling/MODELING_SPLINES.md): the system that keeps a mesh and its colliders along a Spline, with and without the whole
// engine. A world, a physics and a cache drive the system directly (so the tests can count rebuilds and read the state); one engine test
// checks the hooks: the mesh follows an edit made through a command, is never saved, and goes with the scene.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/spline_mesh_system.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_mesh.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// Smooth points along +x, `n` of them, `spacing` metres apart; `zig` moves every other one sideways.
Json line_points(int n, float spacing, float y = 0.0f, float zig = 0.0f) {
    Json pts = Json::array();
    for (int i = 0; i < n; ++i)
        pts.push_back(
            Json{{"position", Json::array({spacing * float(i), y, (i % 2) ? zig : 0.0f})}, {"mode", "smooth"}});
    return pts;
}

struct Sim {
    World world;
    Physics physics;
    SplineMeshCache cache;
    Sim() {
        ensure_builtin_components();
        physics.init(PhysicsSettings{});
    }
    Entity road(const Json& points, SplineMesh sm = {}, const char* id = "road") {
        const Entity e = world.create(id, id);
        world.add<Spline>(e).points = points;
        world.set(e, std::move(sm));
        return e;
    }
    void tick(bool edit = false) { update_spline_meshes(world, cache, edit); }
    // One fixed step's worth: the system, the bodies it asked for, the deferred destroys.
    void settle(bool edit = false) {
        tick(edit);
        physics.sync(world);
        world.flush();
    }
    // What an edit of a point does: the data changes and the revision with it.
    void set_point_y(Entity e, std::size_t i, double y) {
        world.get<Spline>(e)->points[i]["position"][1] = y;
        world.bump_revision(e);
    }
    void touch(Entity e) { world.bump_revision(e); }
    const SplineMeshCache::State& state(Entity e) {
        const SplineMeshCache::State* s = cache.find(e);
        REQUIRE(s != nullptr);
        return *s;
    }
    std::uint64_t version(const std::string& id) {
        const MeshStore::Entry* m = world.meshes().find(id);
        REQUIRE(m != nullptr);
        return m->version;
    }
    // The first hit of a ray straight down at (x, z), from y = 10; the y of the point, or -1000.
    float ground_y(float x, float z = 0.5f) {
        const auto hit = physics.raycast3d(world, {x, 10.0f, z}, {0, -1, 0}, 100.0f);
        return hit ? hit->point.y : -1000.0f;
    }
};

}  // namespace

TEST_CASE("spline mesh: a road makes one hidden child with a mesh, a material and nothing else") {
    Sim s;
    SplineMesh sm;
    sm.material = "assets/road.material.json";
    sm.texture = "assets/asphalt.png";
    sm.castShadows = false;
    const Entity road = s.road(line_points(3, 20.0f), sm);
    s.tick();
    REQUIRE(s.world.children(road).size() == 1);
    const Entity child = s.world.children(road)[0];
    CHECK(s.world.info(child).streamedProxy);
    const MeshRenderer* mr = s.world.get<MeshRenderer>(child);
    REQUIRE(mr != nullptr);
    CHECK(MeshStore::is_id(mr->mesh));
    CHECK(mr->material == "assets/road.material.json");
    CHECK(mr->texture == "assets/asphalt.png");
    CHECK_FALSE(mr->castShadows);
    const MeshStore::Entry* mesh = s.world.meshes().find(mr->mesh);
    REQUIRE(mesh != nullptr);
    CHECK(mesh->data.triangle_count() > 4);
    CHECK(mesh->data.bmax.x == doctest::Approx(40.0f).epsilon(0.01));  // the whole 40 m
    CHECK(mesh->data.bmax.z == doctest::Approx(2.0f).epsilon(0.01));   // the ribbon is 4 m wide
    CHECK(s.state(road).error.empty());
    CHECK(s.state(road).rebuilds == 1);
    CHECK_FALSE(s.world.has<Collider3D>(child));  // no collider asked
    CHECK(s.world.meshes().size() == 1);

    // nothing changed: nothing is made again, whatever the number of calls
    for (int i = 0; i < 20; ++i) s.settle();
    CHECK(s.state(road).rebuilds == 1);
    CHECK(s.version(mr->mesh) == 1);
    CHECK(s.world.children(road).size() == 1);
    // a revision with the same data (a move of the entity, a tag) does not rebuild either
    s.world.get<Transform>(road)->position = {5, 0, 0};
    s.touch(road);
    s.settle();
    CHECK(s.state(road).rebuilds == 1);
    CHECK(s.version(mr->mesh) == 1);
}

TEST_CASE("spline mesh: an edit rebuilds the SAME mesh (its version grows), a bad one keeps the last good mesh") {
    Sim s;
    const Entity road = s.road(line_points(3, 20.0f));
    s.tick();
    const std::string id = s.state(road).meshId;
    REQUIRE_FALSE(id.empty());
    CHECK(s.version(id) == 1);
    CHECK(s.world.meshes().find(id)->data.bmax.y == doctest::Approx(0.0f).epsilon(0.01));

    s.set_point_y(road, 1, 3.0);  // the middle point goes up
    s.settle();
    CHECK(s.state(road).rebuilds == 2);
    CHECK(s.state(road).meshId == id);
    CHECK(s.version(id) == 2);
    CHECK(s.world.meshes().find(id)->data.bmax.y > 2.5f);
    CHECK(s.world.children(road).size() == 1);

    // a change of the component rebuilds too
    s.world.get<SplineMesh>(road)->profile = "wall";
    s.touch(road);
    s.settle();
    CHECK(s.state(road).rebuilds == 3);
    CHECK(s.version(id) == 3);
    CHECK(s.world.meshes().find(id)->data.bmax.y > 5.0f);  // a wall 2.4 m high on top of the hill

    // a mistake: the error teaches, the last good mesh stays, and the same data is not tried again every frame
    s.world.get<SplineMesh>(road)->profile = "raod";
    s.touch(road);
    s.settle();
    CHECK(s.state(road).error.find("road") != std::string::npos);
    CHECK(s.state(road).rebuilds == 3);
    CHECK(s.version(id) == 3);
    CHECK(s.world.children(road).size() == 1);
    s.settle();
    s.settle();
    CHECK(s.state(road).rebuilds == 3);
    // the fix clears it
    s.world.get<SplineMesh>(road)->profile = "road";
    s.touch(road);
    s.settle();
    CHECK(s.state(road).error.empty());
    CHECK(s.state(road).rebuilds == 4);
    CHECK(s.version(id) == 4);
}

TEST_CASE("spline mesh: collider \"mesh\" is a static body on the road that follows the edits") {
    Sim s;
    SplineMesh sm;
    sm.collider = SplineMeshCollider::Mesh;
    const Entity road = s.road(line_points(3, 20.0f), sm);
    s.settle();
    const SplineMeshCache::State& st = s.state(road);
    REQUIRE(s.world.alive(st.child));
    const RigidBody3D* rb = s.world.get<RigidBody3D>(st.child);
    const Collider3D* col = s.world.get<Collider3D>(st.child);
    REQUIRE(rb != nullptr);
    REQUIRE(col != nullptr);
    CHECK(rb->type == BodyType::Static);
    CHECK(col->shape == ColliderShape3D::Mesh);
    CHECK(col->mesh == st.colliderMeshId);
    CHECK(col->mesh != st.meshId);  // a mesh of its own: the triangles only
    CHECK(s.world.meshes().size() == 2);
    CHECK(s.ground_y(20.0f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(10.0f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(60.0f) == -1000.0f);  // past the end: no road

    s.set_point_y(road, 1, 3.0);
    s.settle();
    CHECK(s.state(road).colliderRebuilds == 2);
    CHECK(s.ground_y(20.0f) == doctest::Approx(3.0f).epsilon(0.02));
    CHECK(s.version(col->mesh) == 2);

    // the collider is dropped when asked to
    s.world.get<SplineMesh>(road)->collider = SplineMeshCollider::None;
    s.touch(road);
    s.settle();
    s.settle();
    CHECK_FALSE(s.world.has<Collider3D>(s.state(road).child));
    CHECK(s.world.meshes().size() == 1);
    CHECK(s.ground_y(20.0f) == -1000.0f);
}

TEST_CASE(
    "spline mesh: collider \"pieces\" are convex children, refreshed in place and trimmed when the road shortens") {
    Sim s;
    SplineMesh sm;
    sm.profile = "wall";
    sm.collider = SplineMeshCollider::Pieces;
    sm.pieceLength = 10.0f;
    const Entity road = s.road(line_points(3, 20.0f), sm);
    s.settle();
    const std::vector<Entity> before = s.state(road).pieceEntities;
    const std::vector<std::string> meshesBefore = s.state(road).pieceMeshIds;
    REQUIRE(before.size() >= 4);
    REQUIRE(before.size() <= 6);
    for (Entity p : before) {
        CHECK(s.world.info(p).streamedProxy);
        CHECK(s.world.parent(p) == s.state(road).child);
        const Collider3D* c = s.world.get<Collider3D>(p);
        REQUIRE(c != nullptr);
        CHECK(c->shape == ColliderShape3D::Convex);
        CHECK(MeshStore::is_id(c->mesh));
        CHECK(s.world.get<RigidBody3D>(p)->type == BodyType::Static);
    }
    const float top = s.ground_y(15.0f, 0.0f);
    CHECK(top > 2.0f);
    CHECK(top < 2.6f);

    // the road goes up a metre: the same bodies, the hulls updated
    for (std::size_t i = 0; i < 3; ++i) s.set_point_y(road, i, 1.0);
    s.settle();
    CHECK(s.state(road).pieceEntities == before);
    CHECK(s.state(road).pieceMeshIds == meshesBefore);
    CHECK(s.version(meshesBefore[0]) == 2);
    CHECK(s.ground_y(15.0f, 0.0f) == doctest::Approx(top + 1.0f).epsilon(0.02));

    // shorter: the surplus pieces and their meshes are removed once the destroy is flushed
    s.world.get<Spline>(road)->points = line_points(2, 20.0f, 1.0f);
    s.touch(road);
    s.settle();
    s.settle();
    const std::size_t now = s.state(road).pieceEntities.size();
    CHECK(now >= 2);
    CHECK(now < before.size());
    for (std::size_t i = now; i < before.size(); ++i) {
        CHECK_FALSE(s.world.alive(before[i]));
        CHECK(s.world.meshes().find(meshesBefore[i]) == nullptr);
    }
    CHECK(s.world.meshes().size() == 1 + now);
}

TEST_CASE("spline mesh: a long road has at most kSplineMeshMaxPieces convex pieces") {
    Sim s;
    SplineMesh sm;
    sm.profile = "wall";
    sm.collider = SplineMeshCollider::Pieces;
    sm.pieceLength = 2.0f;  // 500 pieces of a 1 km road: raised to fit
    const Entity road = s.road(line_points(11, 100.0f), sm);
    s.settle();
    CHECK(s.state(road).error.empty());
    CHECK(s.state(road).pieceEntities.size() <= std::size_t(kSplineMeshMaxPieces));
    CHECK(s.state(road).pieceEntities.size() >= 32);
    CHECK(s.world.meshes().size() <= kMaxProceduralMeshes);
}

TEST_CASE(
    "spline mesh: destroying the spline, removing the component or switching it off removes the child and the meshes") {
    SplineMesh pieces;
    pieces.profile = "wall";
    pieces.collider = SplineMeshCollider::Pieces;
    pieces.pieceLength = 10.0f;
    SplineMesh solid;
    solid.collider = SplineMeshCollider::Mesh;
    for (int how = 0; how < 3; ++how) {
        INFO("how " << how);
        Sim s;
        const Entity a = s.road(line_points(3, 20.0f), pieces, "a");
        const Entity b = s.road(line_points(3, 20.0f), solid, "b");
        s.settle();
        REQUIRE(s.world.meshes().size() >= 6);
        const Entity childA = s.state(a).child;
        const std::vector<Entity> piecesA = s.state(a).pieceEntities;
        const std::size_t others = 2;  // b's two meshes
        if (how == 0) s.world.destroy(a);
        if (how == 1) s.world.remove<SplineMesh>(a);
        if (how == 2) s.world.get<SplineMesh>(a)->enabled = false;
        if (how != 0) s.touch(a);
        s.settle();
        s.settle();
        CHECK_FALSE(s.world.alive(childA));
        for (Entity p : piecesA) CHECK_FALSE(s.world.alive(p));
        CHECK(s.cache.find(a) == nullptr);
        CHECK(s.world.meshes().size() == others);
        // the other road is untouched
        CHECK(s.state(b).rebuilds == 1);
        CHECK(s.world.alive(s.state(b).child));
        CHECK(s.ground_y(10.0f) == doctest::Approx(0.0f).epsilon(0.02));
    }
}

TEST_CASE("spline mesh: a spline entity that is not the owner, and one that loses its Spline") {
    Sim s;
    const Entity curve = s.world.create("curve", "curve");
    s.world.add<Spline>(curve).points = line_points(3, 20.0f);
    const Entity owner = s.world.create("owner", "owner");
    SplineMesh sm;
    sm.spline = curve;
    s.world.set(owner, sm);
    s.tick();
    REQUIRE(s.state(owner).error.empty());
    CHECK(s.world.parent(s.state(owner).child) == curve);  // the child lives under the spline's entity
    CHECK(s.world.children(owner).empty());
    s.world.remove<Spline>(curve);
    s.touch(curve);
    s.settle();
    s.settle();
    CHECK(s.state(owner).error.find("no Spline") != std::string::npos);
    CHECK(s.world.meshes().size() == 0);
    s.world.add<Spline>(curve).points = line_points(3, 20.0f);
    s.touch(curve);
    s.settle();
    CHECK(s.state(owner).error.empty());
    CHECK(s.world.meshes().size() == 1);
}

TEST_CASE("spline mesh: the proxies are never written by scene.save") {
    Sim s;
    SplineMesh sm;
    sm.collider = SplineMeshCollider::Pieces;
    sm.profile = "wall";
    s.road(line_points(3, 20.0f), sm);
    s.settle();
    REQUIRE(s.world.entities_with<MeshRenderer>().size() == 1);
    const Json saved = save_scene(s.world);
    REQUIRE(saved["entities"].size() == 1);
    CHECK(saved["entities"][0]["id"] == "road");
    CHECK(saved["entities"][0]["components"].contains("SplineMesh"));
    CHECK_FALSE(saved["entities"][0]["components"].contains("MeshRenderer"));
    CHECK(saved.dump().find("mesh:") == std::string::npos);
}

TEST_CASE("spline mesh: repeat with a piece (a mesh of the store) in both modes, and a cable") {
    Sim s;
    // A box 0.2 x 1 x 0.2 with uvs: a post, 1 m high, long in z when turned; here long along z: 1 m.
    MeshInput in;
    const float h = 0.1f;
    const float xs[2] = {-h, h};
    for (int zi = 0; zi < 3; ++zi)
        for (int xi = 0; xi < 2; ++xi) {
            in.positions.insert(in.positions.end(), {xs[xi], 0.0f, 0.5f * float(zi)});
            in.normals.insert(in.normals.end(), {0.0f, 1.0f, 0.0f});
            in.uvs.insert(in.uvs.end(), {float(xi), 0.5f * float(zi)});
        }
    for (std::uint32_t i = 0; i < 2; ++i)
        in.indices.insert(in.indices.end(), {i * 2, i * 2 + 2, i * 2 + 1, i * 2 + 1, i * 2 + 2, i * 2 + 3});
    in.hasIndices = true;
    auto piece = s.world.meshes().create(in);
    REQUIRE(piece.ok());
    const std::size_t pieceVerts = s.world.meshes().find(*piece)->data.vertex_count();

    SplineMesh place;
    place.kind = SplineMeshKind::Repeat;
    place.piece = *piece;
    place.repeatMode = SplineMeshRepeatMode::Place;
    place.fit = SplineRepeatFit::KeepSize;
    place.spacing = 3.0f;  // a piece every 4 m
    const Entity posts = s.road(line_points(2, 20.0f), place, "posts");
    SplineMesh bend;
    bend.kind = SplineMeshKind::Repeat;
    bend.piece = *piece;
    bend.fit = SplineRepeatFit::Stretch;
    const Entity rail = s.road(line_points(2, 20.0f), bend, "rail");
    SplineMesh cable;
    cable.kind = SplineMeshKind::Cable;
    cable.sag = 1.0f;
    cable.radius = 0.05f;
    const Entity wire = s.road(line_points(3, 20.0f, 6.0f), cable, "wire");
    s.settle();
    for (Entity e : {posts, rail, wire}) {
        INFO(s.world.id_of(e));
        CHECK(s.state(e).error.empty());
        CHECK(s.world.get<MeshRenderer>(s.state(e).child) != nullptr);
    }
    // 20 m with a 1 m piece and 3 m gaps: five pieces
    CHECK(s.state(posts).vertices == 5 * pieceVerts);
    CHECK(s.state(rail).vertices >= 20 * pieceVerts);  // stretched to fill the 20 m
    // the cable hangs: it dips below the straight line between its points, which is at y = 6
    const MeshData& wireMesh = s.world.meshes().find(s.state(wire).meshId)->data;
    CHECK(wireMesh.bmin.y < 5.5f);
    CHECK(wireMesh.bmax.y < 6.2f);

    // a piece that is not a model: a message that names the field
    s.world.get<SplineMesh>(posts)->piece = "assets/nothing.txt";
    s.touch(posts);
    s.settle();
    CHECK(s.state(posts).error.find("piece") != std::string::npos);
    CHECK(s.state(posts).vertices == 5 * pieceVerts);  // the last good mesh stays
    // and the one a script destroyed
    s.world.get<SplineMesh>(posts)->piece = "mesh:9999";
    s.touch(posts);
    s.settle();
    CHECK_FALSE(s.state(posts).error.empty());
}

TEST_CASE("spline mesh: in the edit view the colliders wait for the edits to stop, the mesh does not") {
    Sim s;
    SplineMesh sm;
    sm.collider = SplineMeshCollider::Mesh;
    const Entity road = s.road(line_points(3, 20.0f), sm);
    s.settle(true);
    const std::string render = s.state(road).meshId, coll = s.state(road).colliderMeshId;
    REQUIRE_FALSE(coll.empty());
    CHECK(s.state(road).colliderRebuilds == 1);
    // a drag: an edit every call
    const int edits = 30;
    for (int i = 0; i < edits; ++i) {
        s.set_point_y(road, 1, 0.1 * double(i + 1));
        s.settle(true);
        CHECK(s.version(render) == std::uint64_t(i + 2));  // the picture follows every edit
    }
    CHECK(s.state(road).rebuilds == edits + 1);
    CHECK(s.state(road).colliderRebuilds >= 2);  // now and then while it goes on
    CHECK(s.state(road).colliderRebuilds <= 1 + edits / 6);
    // the edits stop: the next call brings the collider up to date, and then nothing more is made
    s.settle(true);
    const int done = s.state(road).colliderRebuilds;
    CHECK_FALSE(s.state(road).colliderDirty);
    CHECK(s.ground_y(20.0f) == doctest::Approx(3.0f).epsilon(0.02));
    for (int i = 0; i < 20; ++i) s.settle(true);
    CHECK(s.state(road).colliderRebuilds == done);
    CHECK(s.state(road).rebuilds == edits + 1);

    // in play (not the edit view) the collider follows every edit at once
    s.set_point_y(road, 1, 5.0);
    s.settle(false);
    CHECK(s.ground_y(20.0f) == doctest::Approx(5.0f).epsilon(0.02));
}

TEST_CASE("spline mesh: a loop, a range and a 2 km road (the time to rebuild it is printed)") {
    Sim s;
    // a loop of 12 smooth points: a solid wall around it, closed, with no caps
    Json ring = Json::array();
    for (int i = 0; i < 12; ++i) {
        const double a = 6.283185307179586 * i / 12.0;
        ring.push_back(
            Json{{"position", Json::array({30.0 * std::cos(a), 0.0, 30.0 * std::sin(a)})}, {"mode", "smooth"}});
    }
    SplineMesh wall;
    wall.profile = "wall";
    const Entity loop = s.road(ring, wall, "loop");
    s.world.get<Spline>(loop)->closed = true;
    s.touch(loop);
    SplineMesh part;
    part.rangeStart = 10.0f;
    part.rangeEnd = 30.0f;
    const Entity piece = s.road(line_points(3, 20.0f), part, "part");
    s.tick();
    CHECK(s.state(loop).error.empty());
    CHECK(s.state(loop).triangles > 100);
    CHECK(s.state(piece).error.empty());
    CHECK(s.world.meshes().find(s.state(piece).meshId)->data.bmin.x == doctest::Approx(10.0f).epsilon(0.01));
    CHECK(s.world.meshes().find(s.state(piece).meshId)->data.bmax.x == doctest::Approx(30.0f).epsilon(0.01));

    // the 2 km road: 21 points 100 m apart, zig-zagging 30 m
    Sim big;
    SplineMesh sm;
    sm.collider = SplineMeshCollider::Mesh;
    const Entity road = big.road(line_points(21, 100.0f, 0.0f, 30.0f), sm, "big");
    const auto t0 = std::chrono::steady_clock::now();
    big.settle();
    const double first = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    REQUIRE(big.state(road).error.empty());
    const std::size_t verts = big.state(road).vertices;
    CHECK(verts > 1000);
    big.set_point_y(road, 10, 4.0);
    const auto t1 = std::chrono::steady_clock::now();
    big.settle();
    const double edit = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t1).count();
    big.set_point_y(road, 10, 8.0);
    const auto t2 = std::chrono::steady_clock::now();
    big.tick(true);  // in the edit view: the render mesh only
    const double editView = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t2).count();
    std::printf("[spline mesh] 2 km road (%zu vertices, %zu triangles): first build + physics sync %.1f ms, edit "
                "(render + mesh collider + sync) "
                "%.1f ms, edit in the edit view (render mesh only) %.1f ms; state says %.1f ms\n",
                verts, big.state(road).triangles, first, edit, editView, big.state(road).lastBuildMs);
    // the same 2 km as a wall with convex pieces (at most kSplineMeshMaxPieces of them)
    Sim wall2;
    SplineMesh wm;
    wm.profile = "wall";
    wm.collider = SplineMeshCollider::Pieces;
    const Entity wallRoad = wall2.road(line_points(21, 100.0f, 0.0f, 30.0f), wm, "wall");
    const auto t3 = std::chrono::steady_clock::now();
    wall2.settle();
    const double wallFirst = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t3).count();
    REQUIRE(wall2.state(wallRoad).error.empty());
    wall2.set_point_y(wallRoad, 10, 4.0);
    const auto t4 = std::chrono::steady_clock::now();
    wall2.settle();
    const double wallEdit = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t4).count();
    std::printf("[spline mesh] 2 km wall (%zu vertices) with %zu convex pieces: first build + physics sync %.1f ms, "
                "edit %.1f ms\n",
                wall2.state(wallRoad).vertices, wall2.state(wallRoad).pieceEntities.size(), wallFirst, wallEdit);
    CHECK(wall2.state(wallRoad).pieceEntities.size() <= std::size_t(kSplineMeshMaxPieces));
    // a safety net far above any machine's speed, not a budget
    CHECK(first < 20000.0);
    CHECK(edit < 20000.0);
    CHECK(wallEdit < 20000.0);
}

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Spline Mesh Test", "id": "com.example.splinemesh", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "settings": { "gravity3D": [0, 0, 0] },
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 6, 10] }, "Camera": { "projection": "perspective" } } },
    { "id": "road", "components": {
        "Spline": { "points": [ {"position": [0, 0, 0], "mode": "smooth"}, {"position": [20, 0, 0], "mode": "smooth"},
                                {"position": [40, 0, 0], "mode": "smooth"} ] },
        "SplineMesh": { "collider": "mesh", "material": "assets/road.material.json" } } },
    { "id": "fence", "components": {
        "Spline": { "points": [ {"position": [0, 0, 5]}, {"position": [20, 0, 5]} ] },
        "SplineMesh": { "kind": "repeat", "piece": "assets/post.model.json", "repeatMode": "place", "fit": "keepSize", "spacing": 1.0 } } }
  ]
})";

const char* kPost = R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[0.2,1.2,0.2],"position":[0,0.6,0]}]})";

}  // namespace

TEST_CASE("spline mesh: through the engine - the mesh follows a command, is never saved, a model file is a piece, a "
          "new scene clears it") {
    const stdfs::path dir = fs::make_temp_dir("fa_splinemesh_test").value();
    struct Cleanup {
        stdfs::path dir;
        ~Cleanup() {
            std::error_code ec;
            stdfs::remove_all(dir, ec);
        }
    } cleanup{dir};
    auto put = [&](const char* rel, const std::string& text) {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    };
    put("factoria.json", kProject);
    put("scenes/main.scene.json", kScene);
    put("scenes/empty.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
    put("assets/post.model.json", kPost);

    EngineConfig cfg;
    cfg.projectDir = dir.generic_string();
    cfg.headless = true;
    cfg.hotReload = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    e.step(3);
    World& w = e.world();
    const Entity road = w.find_by_id("road"), fence = w.find_by_id("fence");
    REQUIRE(w.alive(road));
    REQUIRE(w.children(road).size() == 1);
    REQUIRE(w.children(fence).size() == 1);
    const Entity roadChild = w.children(road)[0], fenceChild = w.children(fence)[0];
    const std::string roadMesh = w.get<MeshRenderer>(roadChild)->mesh;
    const MeshStore::Entry* rm = w.meshes().find(roadMesh);
    REQUIRE(rm != nullptr);
    CHECK(rm->version == 1);
    CHECK(w.get<MeshRenderer>(roadChild)->material == "assets/road.material.json");
    const MeshStore::Entry* fm = w.meshes().find(w.get<MeshRenderer>(fenceChild)->mesh);
    REQUIRE(fm != nullptr);
    CHECK(fm->data.vertex_count() >= 5 * 8);  // a post every 2.2 m or so over 20 m: several boxes
    // the colliders took part in the first step: the road is solid
    {
        const auto hit = e.physics().raycast3d(w, {20, 10, 0.5f}, {0, -1, 0}, 100.0f);
        REQUIRE(hit.has_value());
        CHECK(hit->point.y == doctest::Approx(0.0f).epsilon(0.02));
    }
    // running steps changes nothing
    e.step(30);
    CHECK(w.meshes().find(roadMesh)->version == 1);

    // an edit through the command: the mesh is rebuilt in place and the collider follows
    auto r = e.commands().call(
        "scene.set_component",
        Json{{"id", "road"},
             {"component", "Spline"},
             {"fields",
              Json{{"points", Json::array({Json{{"position", Json::array({0, 0, 0})}, {"mode", "smooth"}},
                                           Json{{"position", Json::array({20, 3, 0})}, {"mode", "smooth"}},
                                           Json{{"position", Json::array({40, 0, 0})}, {"mode", "smooth"}}})}}}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    e.step(2);
    CHECK(w.get<MeshRenderer>(roadChild)->mesh == roadMesh);
    CHECK(w.meshes().find(roadMesh)->version == 2);
    {
        const auto hit = e.physics().raycast3d(w, {20, 10, 0.5f}, {0, -1, 0}, 100.0f);
        REQUIRE(hit.has_value());
        CHECK(hit->point.y == doctest::Approx(3.0f).epsilon(0.02));
    }
    // and through the component
    r = e.commands().call("scene.set_component",
                          Json{{"id", "road"}, {"component", "SplineMesh"}, {"fields", Json{{"profile", "wall"}}}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    e.step(2);
    CHECK(w.meshes().find(roadMesh)->version == 3);

    // never saved
    const Json saved = save_scene(w);
    CHECK(saved["entities"].size() == 3);
    CHECK(saved.dump().find("mesh:") == std::string::npos);
    CHECK(saved.dump().find("SplineMesh") != std::string::npos);

    // a new scene: the children and their meshes are gone, and the engine goes on
    REQUIRE(e.load_scene("scenes/empty.scene.json", &err));
    e.step(3);
    CHECK(w.meshes().size() == 0);
    CHECK(w.entities_with<MeshRenderer>().empty());
    REQUIRE(e.load_scene("scenes/main.scene.json", &err));
    e.step(3);
    const Entity road2 = w.find_by_id("road");
    REQUIRE(w.children(road2).size() == 1);
    CHECK(w.meshes().find(w.get<MeshRenderer>(w.children(road2)[0])->mesh) != nullptr);
}

TEST_CASE("spline mesh: a repeat piece that a script makes later is picked up when it exists, and a failed build is "
          "not run every frame") {
    Sim s;
    // a dummy mesh, so the next id is predictable: the store counts up
    MeshInput in;
    in.positions = {-0.1f, 0, 0, 0.1f, 0, 0, -0.1f, 0, 1, 0.1f, 0, 1};
    in.normals = {0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0};
    in.uvs = {0, 0, 1, 0, 0, 1, 1, 1};
    in.indices = {0, 2, 1, 1, 2, 3};
    in.hasIndices = true;
    auto first = s.world.meshes().create(in);
    REQUIRE(first.ok());
    const std::string later = "mesh:" + std::to_string(std::stoi(first->substr(5)) + 1);
    REQUIRE(s.world.meshes().find(later) == nullptr);

    SplineMesh sm;
    sm.kind = SplineMeshKind::Repeat;
    sm.piece = later;
    sm.fit = SplineRepeatFit::Stretch;
    const Entity e = s.road(line_points(2, 10.0f), sm, "later");
    s.settle();
    CHECK_FALSE(s.state(e).error.empty());
    CHECK(s.state(e).rebuilds == 0);
    // frames go by with nothing made: still failed, still one message, no mesh
    for (int i = 0; i < 5; ++i) s.settle();
    CHECK(s.state(e).rebuilds == 0);
    CHECK(s.state(e).meshId.empty());

    auto made = s.world.meshes().create(in);
    REQUIRE(made.ok());
    REQUIRE(*made == later);
    s.settle();  // nobody touched the entity: the piece appearing is enough
    CHECK(s.state(e).error.empty());
    CHECK(s.state(e).rebuilds == 1);
    CHECK_FALSE(s.state(e).meshId.empty());
    s.settle();
    CHECK(s.state(e).rebuilds == 1);  // and it is quiet again
}

TEST_CASE("spline mesh: a cable's collider pieces start at the beginning of the cable whatever rangeStart says") {
    Sim s;
    SplineMesh cable;
    cable.kind = SplineMeshKind::Cable;
    cable.sag = 0.5f;
    cable.radius = 0.05f;
    cable.collider = SplineMeshCollider::Pieces;
    cable.pieceLength = 5.0f;
    cable.rangeStart = 15.0f;  // a cable hangs between the anchors of the whole spline and ignores the range
    const Entity wire = s.road(line_points(2, 40.0f, 6.0f), cable, "wire");
    s.settle();
    const auto& st = s.state(wire);
    REQUIRE(st.error.empty());
    REQUIRE(st.pieceMeshIds.size() >= 6);
    float lo = 1e9f;
    for (const std::string& id : st.pieceMeshIds) lo = std::min(lo, s.world.meshes().find(id)->data.bmin.x);
    CHECK(lo < 1.0f);  // the first piece is at the start of the cable, not 15 m along
}
