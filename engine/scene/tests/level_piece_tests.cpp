// M103.5a: the Connector and LevelPiece components and the piece measures of fa/scene/level_piece.h.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <filesystem>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/level_piece.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

Entity make(World& w, const char* id, Vec3 pos, Vec3 rotation = {0, 0, 0}, Vec3 scale = {1, 1, 1},
            Entity parent = kNullEntity) {
    Entity e = w.create(id, id);
    Transform* t = w.get<Transform>(e);
    t->position = pos;
    t->rotation = rotation;
    t->scale = scale;
    if (parent != kNullEntity) w.set_parent(e, parent);
    return e;
}

void sprite(World& w, Entity e, Vec2 size, Vec2 pivot = {0.5f, 0.5f}) {
    Sprite& s = w.add<Sprite>(e);
    s.size = size;
    s.pivot = pivot;
}

MeshInput quad_mesh() {  // a unit quad in XY, x and y 0..1
    MeshInput in;
    in.positions = {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0};
    in.uvs = {0, 1, 1, 1, 1, 0, 0, 0};
    in.indices = {0, 1, 2, 0, 2, 3};
    in.hasIndices = true;
    return in;
}

struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_levelpiece_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

bool any_mentions(const std::vector<std::string>& v, const char* a, const char* b = "") {
    for (const std::string& m : v)
        if (m.find(a) != std::string::npos && m.find(b) != std::string::npos) return true;
    return false;
}

}  // namespace

TEST_CASE("level piece: Connector and LevelPiece have defaults and every field has a doc string") {
    ensure_builtin_components();
    for (const char* name : {"Connector", "LevelPiece"}) {
        const TypeInfo* t = TypeRegistry::global().find(name);
        REQUIRE(t != nullptr);
        CHECK(!t->doc.empty());
        for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), f.name);
    }
    const Connector c;
    CHECK(c.type == "door");
    CHECK(c.size == doctest::Approx(1.0f));
    CHECK(c.facing.x == doctest::Approx(1.0f));
    CHECK(c.facing.y == doctest::Approx(0.0f));
    const LevelPiece p;
    CHECK(p.autoBounds);
    CHECK(p.tags.is_array());
}

TEST_CASE("level piece: both components survive a scene save and load") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"room","components":{"LevelPiece":{"boundsMin":[-2,-1,0],"boundsMax":[2,3,0],"autoBounds":false,"tags":["start"]}}},
      {"id":"door","components":{"Connector":{"type":"gate","size":2.5,"facing":[0,-1,0]}}}]})");
    REQUIRE(load_scene(w, scene, "pieces.scene.json").ok());
    World again;
    REQUIRE(load_scene(again, save_scene(w), "again.scene.json").ok());
    int pieces = 0, connectors = 0;
    again.each<LevelPiece>([&](Entity, LevelPiece& p) {
        ++pieces;
        CHECK(!p.autoBounds);
        CHECK(p.boundsMin.x == doctest::Approx(-2.0f));
        CHECK(p.boundsMax.y == doctest::Approx(3.0f));
        REQUIRE(p.tags.size() == 1);
        CHECK(p.tags[0].get<std::string>() == "start");
    });
    again.each<Connector>([&](Entity, Connector& c) {
        ++connectors;
        CHECK(c.type == "gate");
        CHECK(c.size == doctest::Approx(2.5f));
        CHECK(c.facing.y == doctest::Approx(-1.0f));
    });
    CHECK(pieces == 1);
    CHECK(connectors == 1);
}

TEST_CASE("level piece: piece_bounds of a 2D piece under a rotated, scaled parent") {
    World w;
    // The root turns 90 degrees and doubles: a 10 x 4 child sprite centred 3 units along the root's x becomes a 8 x 20 box
    // centred 6 units up.
    Entity root = make(w, "root", {100, 0, 0}, {0, 0, 90}, {2, 2, 1});
    Entity child = make(w, "wall", {3, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    sprite(w, child, {10, 4});
    const std::optional<PieceBounds> b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(b->min.x == doctest::Approx(96.0f).epsilon(1e-4));
    CHECK(b->max.x == doctest::Approx(104.0f).epsilon(1e-4));
    CHECK(b->min.y == doctest::Approx(-4.0f).epsilon(1e-4));
    CHECK(b->max.y == doctest::Approx(16.0f).epsilon(1e-4));
    CHECK(b->min.z == doctest::Approx(0.0f));
    CHECK(b->max.z == doctest::Approx(0.0f));
}

TEST_CASE("level piece: an empty piece has no bounds, a manual box replaces the measure") {
    World w;
    Entity root = make(w, "root", {10, 0, 0});
    CHECK(!piece_bounds(w, root).has_value());
    sprite(w, root, {4, 4});
    REQUIRE(piece_bounds(w, root).has_value());
    CHECK(piece_bounds(w, root)->max.x == doctest::Approx(12.0f));
    LevelPiece& lp = w.add<LevelPiece>(root);
    lp.boundsMin = {-1, -1, 0};
    lp.boundsMax = {5, 1, 0};
    CHECK(piece_bounds(w, root)->max.x == doctest::Approx(12.0f));  // autoBounds still true: measured
    lp.autoBounds = false;
    const std::optional<PieceBounds> b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(b->min.x == doctest::Approx(9.0f));
    CHECK(b->max.x == doctest::Approx(15.0f));
    CHECK(b->min.y == doctest::Approx(-1.0f));
    CHECK(b->max.y == doctest::Approx(1.0f));
}

TEST_CASE("level piece: piece_bounds of a 3D piece uses the mesh boxes, signs included") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MeshRenderer
    World w;
    Entity root = make(w, "root", {0, 0, 0}, {0, 90, 0});
    Entity floor = make(w, "floor", {4, 0, 0}, {0, 0, 0}, {6, 2, 2}, root);
    w.add<MeshRenderer>(floor).mesh = "cube";
    const std::optional<PieceBounds> b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(b->is3D);
    // A 6 x 2 x 2 box 4 along the root's x; a +90 degree yaw turns +X onto -Z: z from -7 to -1, x from -1 to 1.
    CHECK(b->min.x == doctest::Approx(-1.0f).epsilon(1e-4));
    CHECK(b->max.x == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(b->min.z == doctest::Approx(-7.0f).epsilon(1e-4));
    CHECK(b->max.z == doctest::Approx(-1.0f).epsilon(1e-4));
    CHECK(b->min.y == doctest::Approx(-1.0f).epsilon(1e-4));
    CHECK(b->max.y == doctest::Approx(1.0f).epsilon(1e-4));
}

TEST_CASE("level piece: the root-space box does not depend on where the instance stands") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MeshRenderer
    World w;
    Entity a = make(w, "a", {0, 0, 0});
    Entity b = make(w, "b", {50, 7, -3}, {0, 90, 0});
    for (Entity r : {a, b}) {
        Entity k = make(w, r == a ? "ka" : "kb", {4, 0, 0}, {0, 0, 0}, {6, 2, 2}, r);
        w.add<MeshRenderer>(k).mesh = "cube";
        Entity d = make(w, r == a ? "da" : "db", {1, 2, 0}, {0, 0, 0}, {1, 1, 1}, r);
        w.add<Connector>(d).facing = {0, 1, 0};
    }
    const auto la = piece_bounds_local(w, a);
    const auto lb = piece_bounds_local(w, b);
    REQUIRE(la.has_value());
    REQUIRE(lb.has_value());
    CHECK(la->min.x == doctest::Approx(1.0f));
    CHECK(la->max.x == doctest::Approx(7.0f));
    CHECK(lb->min.x == doctest::Approx(la->min.x).epsilon(1e-4));
    CHECK(lb->max.z == doctest::Approx(la->max.z).epsilon(1e-4));
    const auto ca = collect_connectors_local(w, a);
    const auto cb = collect_connectors_local(w, b);
    REQUIRE(ca.size() == 1);
    REQUIRE(cb.size() == 1);
    CHECK(ca[0].position.x == doctest::Approx(1.0f));
    CHECK(cb[0].position.x == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(cb[0].position.y == doctest::Approx(2.0f).epsilon(1e-4));
    CHECK(cb[0].facing.y == doctest::Approx(1.0f).epsilon(1e-4));
    // Carrying the root-space box through the instance's matrix gives the world box.
    const PieceBounds viaMatrix = transform_bounds(*lb, w.world_matrix(b));
    const auto world = piece_bounds(w, b);
    REQUIRE(world.has_value());
    CHECK(viaMatrix.min.z == doctest::Approx(world->min.z).epsilon(1e-4));
    CHECK(viaMatrix.max.x == doctest::Approx(world->max.x).epsilon(1e-4));
}

TEST_CASE("level piece: 2D visuals (Shape2D, Tilemap) are measured and add no z") {
    World w;
    Entity root = make(w, "root", {10, 20, 0});
    Entity shape = make(w, "shape", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Shape2D& s = w.add<Shape2D>(shape);
    s.shape = ShapeType::Rectangle;
    s.size = {10, 6};
    s.pivot = {0.5f, 0.5f};
    Entity map = make(w, "map", {20, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Tilemap& t = w.add<Tilemap>(map);
    t.tileSize = {10, 10};
    t.width = 2;
    t.height = 1;
    set_tilemap_tiles(t, Json::parse("[0,0]"));
    const auto b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(!b->is3D);
    CHECK(b->min.x == doctest::Approx(5.0f).epsilon(1e-4));
    CHECK(b->max.x == doctest::Approx(50.0f).epsilon(1e-4));  // the map: x 30..50
    CHECK(b->min.z == 0.0f);
    CHECK(b->max.z == 0.0f);
}

TEST_CASE("level piece: glTF and procedural meshes are measured, unreadable ones are reported") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MeshRenderer
    TempProject project;
    World w;
    auto data = build_mesh_data(quad_mesh());
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, "assets/models/quad.glb");
    REQUIRE(glb.ok());
    REQUIRE(fs::write_bytes("assets/models/quad.glb", glb->data(), glb->size()).ok());
    Result<std::string> id = w.meshes().create(quad_mesh());
    REQUIRE(id.ok());

    Entity root = make(w, "root", {0, 0, 0});
    Entity g = make(w, "fromGltf", {10, 0, 0}, {0, 0, 0}, {2, 2, 2}, root);
    w.add<MeshRenderer>(g).mesh = "assets/models/quad.glb";
    Entity p = make(w, "fromId", {0, 0, 5}, {0, 0, 0}, {1, 1, 1}, root);
    w.add<MeshRenderer>(p).mesh = *id;
    std::vector<std::string> problems;
    const auto b = piece_bounds(w, root, &problems);
    REQUIRE(b.has_value());
    CHECK(problems.empty());
    CHECK(b->is3D);
    CHECK(b->min.x == doctest::Approx(0.0f));
    CHECK(b->max.x == doctest::Approx(12.0f).epsilon(1e-4));  // the glTF quad scaled by 2 at x = 10
    CHECK(b->max.z == doctest::Approx(5.0f).epsilon(1e-4));

    // Unreadable: a missing file, a typo'd primitive and a dead procedural id.
    World bad;
    Entity r2 = make(bad, "room", {0, 0, 0});
    Entity m1 = make(bad, "missing", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, r2);
    bad.add<MeshRenderer>(m1).mesh = "assets/models/nope.glb";
    Entity m2 = make(bad, "ghost", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, r2);
    bad.add<MeshRenderer>(m2).mesh = "mesh:999";
    Entity m3 = make(bad, "typo", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, r2);
    bad.add<MeshRenderer>(m3).mesh = "cubee";
    std::vector<std::string> bp;
    CHECK(!piece_bounds(bad, r2, &bp).has_value());
    CHECK(bp.size() == 3);
    CHECK(any_mentions(bp, "'typo'", "cubee"));
    CHECK(any_mentions(bp, "'missing'", "nope.glb"));
    CHECK(any_mentions(bp, "'ghost'", "mesh:999"));
    CHECK(any_mentions(bp, "autoBounds"));
    CHECK(!piece_bounds(bad, r2).has_value());  // no problems list: still fine
}

TEST_CASE("level piece: a root with a zero scale reports a problem instead of local garbage") {
    World w;
    Entity root = make(w, "flat", {5, 0, 0}, {0, 0, 0}, {1, 0, 1});
    LevelPiece& lp = w.add<LevelPiece>(root);
    lp.autoBounds = false;
    lp.boundsMin = {0, 0, 0};
    lp.boundsMax = {1, 1, 0};
    Entity door = make(w, "door", {1, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Connector& c = w.add<Connector>(door);
    c.type = "gate";
    std::vector<std::string> problems;
    CHECK(!piece_bounds_local(w, root, &problems).has_value());
    CHECK(any_mentions(problems, "'flat'", "non-zero"));
    std::vector<std::string> cp;
    CHECK(collect_connectors_local(w, root, &cp).empty());
    CHECK(any_mentions(cp, "'flat'", "scale"));
    CHECK(!piece_bounds_local(w, root).has_value());  // no problems list: still fine
}

TEST_CASE("level piece: a manual box on a rotated root is carried through its matrix") {
    World w;
    Entity root = make(w, "root", {100, 0, 0}, {0, 0, 90});
    LevelPiece& lp = w.add<LevelPiece>(root);
    lp.autoBounds = false;
    lp.boundsMin = {0, -1, 0};
    lp.boundsMax = {10, 1, 0};
    const auto b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(!b->is3D);
    CHECK(b->min.x == doctest::Approx(99.0f).epsilon(1e-4));
    CHECK(b->max.x == doctest::Approx(101.0f).epsilon(1e-4));
    CHECK(b->min.y == doctest::Approx(0.0f).epsilon(1e-4));
    CHECK(b->max.y == doctest::Approx(10.0f).epsilon(1e-4));
    const auto l = piece_bounds_local(w, root);
    REQUIRE(l.has_value());
    CHECK(l->min.x == doctest::Approx(0.0f).epsilon(1e-4));
    CHECK(l->max.x == doctest::Approx(10.0f).epsilon(1e-4));
}

TEST_CASE("level piece: collect_connectors turns the facing with a 90 degree root, in 2D and 3D") {
    World w;
    Entity root2 = make(w, "r2", {10, 0, 0}, {0, 0, 90});
    Entity d2 = make(w, "d2", {2, 0, 0}, {0, 0, 0}, {1, 1, 1}, root2);
    Connector& c2 = w.add<Connector>(d2);
    c2.type = "gate";
    c2.size = 3.0f;
    const std::vector<PieceConnector> a = collect_connectors(w, root2);
    REQUIRE(a.size() == 1);
    CHECK(a[0].entity == d2);
    CHECK(a[0].id == "d2");
    CHECK(a[0].type == "gate");
    CHECK(a[0].size == doctest::Approx(3.0f));
    CHECK(a[0].position.x == doctest::Approx(10.0f).epsilon(1e-4));
    CHECK(a[0].position.y == doctest::Approx(2.0f).epsilon(1e-4));
    CHECK(a[0].facing.x == doctest::Approx(0.0f).epsilon(1e-4));
    CHECK(a[0].facing.y == doctest::Approx(1.0f).epsilon(1e-4));  // +X turned counter-clockwise: +Y

    Entity root3 = make(w, "r3", {0, 0, 0}, {0, 90, 0});
    Entity d3 = make(w, "d3", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, root3);
    w.add<Connector>(d3).facing = {0, 0, -1};  // 3D forward
    const std::vector<PieceConnector> b = collect_connectors(w, root3);
    REQUIRE(b.size() == 1);
    CHECK(b[0].facing.x == doctest::Approx(-1.0f).epsilon(1e-4));  // a +90 degree yaw turns forward (-Z) onto -X
    CHECK(std::abs(b[0].facing.y) < 1e-4f);
    CHECK(std::abs(b[0].facing.z) < 1e-4f);
}

TEST_CASE("level piece: connectors come depth first in child order, inactive subtrees and bad connectors are skipped") {
    World w;
    Entity root = make(w, "root", {0, 0, 0});
    Entity a = make(w, "a", {1, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Entity a1 = make(w, "a1", {0, 1, 0}, {0, 0, 0}, {1, 1, 1}, a);
    Entity b = make(w, "b", {2, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Entity off = make(w, "off", {3, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Entity offKid = make(w, "offKid", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, off);
    Entity zero = make(w, "zeroFacing", {4, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    Entity thin = make(w, "noSize", {5, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    for (Entity e : {a, a1, b, offKid, zero, thin}) w.add<Connector>(e);
    w.add<Connector>(root);
    w.info(off).active = false;
    w.get<Connector>(zero)->facing = {0, 0, 0};
    w.get<Connector>(thin)->size = 0.0f;
    w.add<Shape2D>(off).size = {100, 100};  // inactive: must not grow the box
    w.add<Shape2D>(b).size = {2, 2};
    std::vector<std::string> problems;
    const auto list = collect_connectors(w, root, &problems);
    REQUIRE(list.size() == 4);
    CHECK(list[0].id == "root");
    CHECK(list[1].id == "a");
    CHECK(list[2].id == "a1");
    CHECK(list[3].id == "b");
    REQUIRE(problems.size() == 2);
    CHECK(any_mentions(problems, "'zeroFacing'", "facing"));
    CHECK(any_mentions(problems, "'noSize'", "size"));
    const auto box = piece_bounds(w, root);
    REQUIRE(box.has_value());
    CHECK(box->max.x == doctest::Approx(3.0f));  // b's 2 x 2 shape at x = 2; the disabled 100 x 100 one is not counted
}

TEST_CASE("level piece: a dead root has no bounds and no connectors") {
    World w;
    Entity root = make(w, "root", {0, 0, 0});
    w.add<Shape2D>(root).size = {2, 2};
    w.destroy_immediate(root);
    CHECK(!piece_bounds(w, root).has_value());
    CHECK(!piece_bounds_local(w, root).has_value());
    CHECK(collect_connectors(w, root).empty());
    CHECK(collect_connectors_local(w, root).empty());
}

TEST_CASE("level piece: bounds_overlap with a margin, 2D and 3D") {
    PieceBounds a{{0, 0, 0}, {10, 10, 0}, false};
    PieceBounds touching{{10, 0, 0}, {20, 10, 0}, false};
    PieceBounds inside{{8, 2, 0}, {18, 6, 0}, false};
    CHECK(!bounds_overlap(a, touching));  // face to face is not an overlap
    CHECK(bounds_overlap(a, inside));
    CHECK(!bounds_overlap(a, inside, 2.5f));    // it penetrates by 2 only
    CHECK(bounds_overlap(a, touching, -0.5f));  // a gap of 0.5 is demanded: touching fails it
    PieceBounds apart{{10.2f, 0, 0}, {20, 10, 0}, false};
    CHECK(!bounds_overlap(a, apart, -0.1f));  // a gap of 0.2 satisfies a demanded 0.1
    CHECK(bounds_overlap(a, apart, -0.5f));
    // 3D: boxes that overlap in x and y but not in z.
    PieceBounds c{{0, 0, 0}, {10, 10, 2}, true};
    PieceBounds d{{2, 2, 5}, {8, 8, 7}, true};
    CHECK(!bounds_overlap(c, d));
    CHECK(bounds_overlap(c, d, 0.0f, true));  // ignoring z they do
}

TEST_CASE("level piece: connectors_match checks type, size and opposite facings") {
    PieceConnector a;
    a.type = "door";
    a.size = 2.0f;
    a.facing = {1, 0, 0};
    PieceConnector b = a;
    b.facing = {-1, 0, 0};
    CHECK(connectors_match(a, b));
    b.size = 2.005f;
    CHECK(connectors_match(a, b));
    b.size = 2.5f;
    CHECK(!connectors_match(a, b));
    b.size = 2.0f;
    b.facing = {1, 0, 0};
    CHECK(!connectors_match(a, b));  // same way
    b.facing = {0, 1, 0};
    CHECK(!connectors_match(a, b));  // at right angles
    b.facing = {-1, 0, 0};
    b.type = "gate";
    CHECK(!connectors_match(a, b));
    ConnectorMatchOptions o;
    o.compatibleTypes = {{"gate", "door"}};
    CHECK(connectors_match(a, b, o));
    CHECK(connectors_match(b, a, o));
    // transform_connector carries a connector through a turn.
    const PieceConnector turned = transform_connector(a, Mat4::rotate_z_deg(90));
    CHECK(turned.facing.y == doctest::Approx(1.0f).epsilon(1e-4));
}

TEST_CASE("level piece: piece_tags keeps the strings only") {
    LevelPiece p;
    p.tags = Json::parse(R"(["start", 3, null, "boss", {"a":1}])");
    const std::vector<std::string> t = piece_tags(p);
    REQUIRE(t.size() == 2);
    CHECK(t[0] == "start");
    CHECK(t[1] == "boss");
    p.tags = Json::object();
    CHECK(piece_tags(p).empty());
}
