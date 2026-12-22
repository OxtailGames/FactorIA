// LevelGeometry (docs/modeling/MODELING_LEVELS.md): the system that keeps a mesh, a collider and an occluder per column of a level
// document. A world, a physics and a cache drive the system directly (so the tests can count builds and read the state); one engine test
// checks the hooks: the level follows an edit of its document, is never saved and goes with the scene.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <map>
#include <string>

#include "fa/core/fs.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/level_geometry_system.h"
#include "fa/scene/components.h"
#include "fa/scene/level_bake.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/lightmap_uv.h"
#include "fa/scene/serialize.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

LevelBrush box(const char* id, Vec3 pos, Vec3 size) {
    LevelBrush b;
    b.id = id;
    b.kind = LevelBrushKind::Box;
    b.position = pos;
    b.size = size;
    return b;
}

// Two 16 m floors side by side (columns (0, 0) and (1, 0), top at y = 0) and a tower on the second one.
LevelDoc two_floors() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floorA", {8, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("floorB", {24, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("tower", {24, 1.5f, 8}, {2, 3, 2}));
    return d;
}

bool has(const std::string& text, const char* needle) { return text.find(needle) != std::string::npos; }

struct Sim {
    World world;
    Physics physics;
    LevelGeometryCache cache;
    stdfs::path dir;
    std::string path;
    Entity owner = kNullEntity;
    Sim() {
        ensure_builtin_components();
        physics.init(PhysicsSettings{});
        dir = fs::make_temp_dir("fa_levelgeo_test").value();
        path = (dir / "test.level.json").generic_string();
    }
    ~Sim() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    // The system tells a changed file by its size and time, and a file time is coarse (15 ms on Windows, less elsewhere): a file
    // written again with the same size in the same tick would look unchanged. A newline appended while the stamp is the one the
    // last write left makes every write of a test a visible change.
    std::map<std::string, std::string> lastStamps;
    void make_visible(const std::string& file) {
        auto stamp = [&] {
            return std::to_string(fs::modified_time(file)) + ":" + std::to_string(fs::file_size(file));
        };
        while (stamp() == lastStamps[file])
            std::ofstream(stdfs::path(fs::path_from_utf8(file)), std::ios::binary | std::ios::app) << '\n';
        lastStamps[file] = stamp();
    }
    void save(const LevelDoc& d) {
        auto r = save_level_doc(path, d);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        make_visible(path);
    }
    void write_raw(const std::string& text) {
        std::ofstream(dir / "test.level.json", std::ios::binary) << text;
        make_visible(path);
    }
    Entity make(const LevelDoc& d, bool occluders = false, LevelCollision collision = LevelCollision::Mesh) {
        save(d);
        owner = world.create("level", "level");
        LevelGeometry lg;
        lg.document = path;
        lg.occluders = occluders;
        lg.collision = collision;
        world.set(owner, std::move(lg));
        return owner;
    }
    // One fixed step's worth: the system, the bodies it asked for, the deferred destroys.
    void settle(bool spendBudget = true) {
        update_level_geometry(world, cache, spendBudget);
        physics.sync(world);
        world.flush();
    }
    // What an edit of the document does: the file changes and the revision with it.
    void edit(const LevelDoc& d) {
        save(d);
        world.bump_revision(owner);
        settle();
    }
    // The files a bake of `d` writes in `folder` (absolute): the manifest as level.bake writes it, and for each column a file of the
    // size it names. The system compares sizes and never opens them, so they hold placeholder bytes.
    void write_bake(const LevelDoc& d, const std::string& folder) {
        LevelBakeManifest m;
        m.document = path;
        m.cellSize = d.cellSize;
        m.lightmapUvVersion = kLightmapUvVersion;
        m.docHash = level_bake_doc_hash(d);
        auto cells = level_cells_of(d);
        REQUIRE(cells.ok());
        for (const LevelCell& c : *cells) {
            LevelBakeCell bc;
            bc.x = c.coord.x;
            bc.z = c.coord.z;
            bc.file = level_bake_cell_file(c.coord);
            bc.inputHash = level_bake_cell_hash(d, c);
            bc.bytes = 64;
            bc.sha256 = std::string(64, '0');
            bc.bmax = {16, 1, 16};
            bc.vertices = 24;
            bc.triangles = 12;
            REQUIRE(fs::write_text(level_bake_file_path(folder, bc.file), std::string(64, 'x')).ok());
            m.cells.push_back(bc);
        }
        const std::string manifestPath = level_bake_manifest_path(folder, path);
        REQUIRE(fs::write_text(manifestPath, level_bake_manifest_to_json(m).dump(2)).ok());
        make_visible(manifestPath);
    }
    std::string bake_folder() const { return (dir / "bake").generic_string(); }
    void set_baked(const std::string& folder) {
        world.get<LevelGeometry>(owner)->baked = folder;
        world.bump_revision(owner);
        settle();
    }
    const LevelGeometryCache::State& state() {
        const LevelGeometryCache::State* s = cache.find(owner);
        REQUIRE(s != nullptr);
        return *s;
    }
    const LevelGeometryCache::Cell& cell(int x, int z) {
        const LevelGeometryCache::Cell* c = cache.find_cell(owner, x, z);
        REQUIRE(c != nullptr);
        return *c;
    }
    std::uint64_t version(const std::string& id) {
        const MeshStore::Entry* m = world.meshes().find(id);
        REQUIRE(m != nullptr);
        return m->version;
    }
    float ground_y(float x, float z = 8.0f) {
        const auto hit = physics.raycast3d(world, {x, 10.0f, z}, {0, -1, 0}, 100.0f);
        return hit ? hit->point.y : -1000.0f;
    }
};

}  // namespace

TEST_CASE("level geometry: an entity gets one child per column with a picture, a floor and, when asked, an occluder") {
    Sim s;
    s.make(two_floors(), true);
    s.settle();
    REQUIRE(s.state().built.size() == 2);
    CHECK(s.state().error.empty());
    REQUIRE(s.world.children(s.owner).size() == 2);
    for (const LevelGeometryCache::Cell& c : s.state().built) {
        REQUIRE(s.world.alive(c.entity));
        const MeshRenderer* mr = s.world.get<MeshRenderer>(c.entity);
        REQUIRE(mr != nullptr);
        CHECK(mr->mesh == c.meshId);
        CHECK(s.world.meshes().find(c.meshId) != nullptr);
        // the floor is the picture: the same mesh id
        const Collider3D* col = s.world.get<Collider3D>(c.entity);
        REQUIRE(col != nullptr);
        CHECK(col->shape == ColliderShape3D::Mesh);
        CHECK(col->mesh == c.meshId);
        CHECK(s.world.get<RigidBody3D>(c.entity)->type == BodyType::Static);
        CHECK(s.world.info(c.entity).streamedProxy);
        // the occluder child
        REQUIRE(s.world.children(c.entity).size() == 1);
        const Occluder* oc = s.world.get<Occluder>(c.occluderEntity);
        REQUIRE(oc != nullptr);
        CHECK(oc->shape == OccluderShape::Mesh);
        CHECK(oc->mesh == c.occluderMeshId);
        CHECK(s.world.meshes().find(c.occluderMeshId) != nullptr);
        CHECK(c.occluderMeshId != c.meshId);
    }
    // the floor is solid, also across the border of the columns
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(15.99f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(16.01f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(28.0f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(24.0f) == doctest::Approx(3.0f).epsilon(0.02));  // the tower
    // the navigation bake finds the floor
    Entity nav = s.world.create("navmesh", "navmesh");
    s.world.get<Transform>(nav)->position = {16, 2, 8};
    NavMesh3D& n = s.world.add<NavMesh3D>(nav);
    n.size = {32, 6, 16};
    s.physics.sync(s.world);
    auto bake = s.physics.nav_bake(s.world);
    REQUIRE_MESSAGE(bake.ok(), (bake.ok() ? std::string() : bake.error().to_string()));
    REQUIRE(bake.value().size() == 1);
    CHECK(bake.value()[0].walkableCells > 100);
    // the top of the tower is a region of its own; the two floors are one: a path crosses the border of the columns
    auto path = s.physics.nav_find_path(s.world, {4, 0, 4}, {28, 0, 4});
    REQUIRE(path.ok());
    CHECK(path.value().found);
}

TEST_CASE("level geometry: collision none and occluders off leave the columns with a picture only") {
    Sim s;
    s.make(two_floors(), false, LevelCollision::None);
    s.settle();
    REQUIRE(s.state().built.size() == 2);
    for (const LevelGeometryCache::Cell& c : s.state().built) {
        CHECK(s.world.get<MeshRenderer>(c.entity) != nullptr);
        CHECK(s.world.get<Collider3D>(c.entity) == nullptr);
        CHECK(s.world.get<RigidBody3D>(c.entity) == nullptr);
        CHECK(c.occluderMeshId.empty());
        CHECK(s.world.children(c.entity).empty());
    }
    CHECK(s.ground_y(4.0f) == doctest::Approx(-1000.0f));
    // switching them on through the component adds the body and the occluder to the same entities, without a new mesh
    const std::string idA = s.cell(0, 0).meshId;
    const Entity entityA = s.cell(0, 0).entity;
    LevelGeometry* lg = s.world.get<LevelGeometry>(s.owner);
    lg->collision = LevelCollision::Mesh;
    lg->occluders = true;
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(s.cell(0, 0).meshId == idA);
    CHECK(s.cell(0, 0).entity == entityA);
    CHECK(s.world.get<Collider3D>(entityA) != nullptr);
    CHECK_FALSE(s.cell(0, 0).occluderMeshId.empty());
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.0f).epsilon(0.02));
    // and off again: the occluder child and its mesh go
    const std::string occ = s.cell(0, 0).occluderMeshId;
    lg = s.world.get<LevelGeometry>(s.owner);
    lg->occluders = false;
    s.world.bump_revision(s.owner);
    s.settle();
    s.settle();
    CHECK(s.cell(0, 0).occluderMeshId.empty());
    CHECK(s.world.children(entityA).empty());
    CHECK(s.world.meshes().find(occ) == nullptr);
}

TEST_CASE(
    "level geometry: an edit rebuilds only the columns it touches, and the others keep their mesh id and version") {
    Sim s;
    LevelDoc d = two_floors();
    s.make(d);
    s.settle();
    REQUIRE(s.state().built.size() == 2);
    CHECK(s.state().cellBuilds == 2);
    const std::string idA = s.cell(0, 0).meshId, idB = s.cell(1, 0).meshId;
    const std::uint64_t verA = s.version(idA), verB = s.version(idB);
    // nothing changed: more calls and a touched entity cost no build (the document is read, found equal and dropped)
    for (int i = 0; i < 5; ++i) s.settle();
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(s.state().cellBuilds == 2);
    CHECK(s.version(idA) == verA);
    // the name and the tags of a brush are not geometry
    d.brushes[2].name = "the tower";
    d.brushes[2].tags = {"landmark"};
    s.edit(d);
    CHECK(s.state().cellBuilds == 2);
    // the tower grows: only its column is built again, in place
    d.brushes[2].size = {2, 4, 2};
    d.brushes[2].position = {24, 2.0f, 8};
    s.edit(d);
    CHECK(s.state().cellBuilds == 3);
    CHECK(s.cell(0, 0).meshId == idA);
    CHECK(s.cell(1, 0).meshId == idB);
    CHECK(s.version(idA) == verA);
    CHECK(s.version(idB) == verB + 1);
    CHECK(s.cell(0, 0).rebuilds == 1);
    CHECK(s.cell(1, 0).rebuilds == 2);
    CHECK(s.ground_y(24.0f) == doctest::Approx(4.0f).epsilon(0.02));  // the collider followed
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.0f).epsilon(0.02));
    // a brush that is moved to the other column dirties both
    d.brushes[2].position = {8, 2.0f, 8};
    s.edit(d);
    CHECK(s.state().cellBuilds == 5);
    CHECK(s.ground_y(8.0f) == doctest::Approx(4.0f).epsilon(0.02));
    CHECK(s.ground_y(24.0f) == doctest::Approx(0.0f).epsilon(0.02));
    // the entity moved: nothing to rebuild
    s.world.get<Transform>(s.owner)->position = {0, 5, 0};
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(s.state().cellBuilds == 5);
}

TEST_CASE("level geometry: a column the document loses goes away and its meshes are released, and a new one appears") {
    Sim s;
    LevelDoc d = two_floors();
    s.make(d);
    s.settle();
    const std::string idB = s.cell(1, 0).meshId;
    const Entity entityB = s.cell(1, 0).entity;
    d.brushes.pop_back();  // the tower
    d.brushes.pop_back();  // floor B
    s.edit(d);
    CHECK(s.cache.find_cell(s.owner, 1, 0) == nullptr);
    CHECK_FALSE(s.world.alive(entityB));
    s.settle();
    CHECK(s.world.meshes().find(idB) == nullptr);
    CHECK(s.world.children(s.owner).size() == 1);
    // a new column
    d.brushes.push_back(box("floorC", {8, -0.25f, 24}, {16, 0.5f, 16}));
    s.edit(d);
    CHECK(s.cache.find_cell(s.owner, 0, 1) != nullptr);
    CHECK(s.world.children(s.owner).size() == 2);
    CHECK(s.ground_y(8.0f, 24.0f) == doctest::Approx(0.0f).epsilon(0.02));
}

TEST_CASE(
    "level geometry: disabling, removing the component or destroying the entity frees the columns and their meshes") {
    Sim s;
    s.make(two_floors(), true);
    s.settle();
    CHECK(s.world.meshes().size() == 4);  // a picture and an occluder per column
    LevelGeometry* lg = s.world.get<LevelGeometry>(s.owner);
    lg->enabled = false;
    s.world.bump_revision(s.owner);
    s.settle();
    s.settle();
    CHECK(s.cache.find(s.owner) == nullptr);
    CHECK(s.world.children(s.owner).empty());
    CHECK(s.world.meshes().size() == 0);
    CHECK(s.ground_y(4.0f) == doctest::Approx(-1000.0f));
    lg = s.world.get<LevelGeometry>(s.owner);
    lg->enabled = true;
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(s.world.children(s.owner).size() == 2);
    CHECK(s.world.meshes().size() == 4);
    s.world.remove<LevelGeometry>(s.owner);
    s.settle();
    s.settle();
    CHECK(s.world.meshes().size() == 0);
    CHECK(s.world.children(s.owner).empty());
    s.world.add<LevelGeometry>(s.owner).document = s.path;
    s.settle();
    CHECK(s.world.meshes().size() == 2);
    s.world.destroy(s.owner);
    s.settle();
    s.settle();
    CHECK(s.world.meshes().size() == 0);
    CHECK(s.cache.find(s.owner) == nullptr);
}

TEST_CASE(
    "level geometry: a document that cannot be read keeps the level as it was and reports once, and an edit fixes it") {
    Sim s;
    LevelDoc d = two_floors();
    s.make(d);
    s.settle();
    const std::string idA = s.cell(0, 0).meshId;
    s.write_raw("{ this is not json");
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK_FALSE(s.state().error.empty());
    CHECK(s.state().built.size() == 2);
    CHECK(s.cell(0, 0).meshId == idA);
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.0f).epsilon(0.02));
    const int reloads = s.state().reloads;
    for (int i = 0; i < 5; ++i) s.settle();  // not read again while nothing changed
    CHECK(s.state().reloads == reloads);
    // a document with a wrong field is refused by its validator with the pointer
    LevelDoc bad = d;
    bad.brushes[0].size = {0, 1, 1};
    s.write_raw(level_doc_to_json(bad).dump(2));
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(has(s.state().error, "/brushes/0"));
    CHECK(s.state().built.size() == 2);
    // fixed
    s.edit(d);
    CHECK(s.state().error.empty());
    CHECK(s.state().built.size() == 2);
    // a file that is not there (yet)
    LevelGeometry* lg = s.world.get<LevelGeometry>(s.owner);
    lg->document = (s.dir / "later.level.json").generic_string();
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK_FALSE(s.state().error.empty());
    CHECK(s.state().built.empty());
}

TEST_CASE("level geometry: a file changed on disk is picked up by the poll, with no edit of the entity") {
    Sim s;
    LevelDoc d = two_floors();
    s.make(d);
    s.settle();
    CHECK(s.state().built.size() == 2);
    d.brushes.push_back(box("floorC", {8, -0.25f, 24}, {16, 0.5f, 16}));
    s.save(d);  // a longer file: the stamp (size and time) differs on every file system
    for (int i = 0; i <= kLevelFilePollEvery + 1; ++i) s.settle();
    CHECK(s.state().built.size() == 3);
}

TEST_CASE("level geometry: after the first build a call builds a fixed number of columns, in row order") {
    Sim s;
    LevelDoc d = make_level_doc();
    for (int i = 0; i < 6; ++i) {
        const std::string id = "floor" + std::to_string(i);
        d.brushes.push_back(box(id.c_str(), {8.0f + 16.0f * float(i), -0.25f, 8}, {16, 0.5f, 16}));
    }
    s.cache.cellBudget = 2;
    s.make(d);
    s.settle();
    CHECK(s.state().built.size() == 6);  // the first build has no budget: the level appears whole
    CHECK(s.state().pendingCells() == 0);
    for (LevelBrush& b : d.brushes) b.position.y += 0.1f;
    s.edit(d);
    CHECK(s.state().pendingCells() == 4);
    CHECK(s.state().cellBuilds == 8);
    s.settle();
    CHECK(s.state().pendingCells() == 2);
    s.settle();
    CHECK(s.state().pendingCells() == 0);
    CHECK(s.state().cellBuilds == 12);
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.1f).epsilon(0.05));
    CHECK(s.ground_y(84.0f) == doctest::Approx(0.1f).epsilon(0.05));
}

TEST_CASE("level geometry: a level wider than the cap of columns is a teaching error and builds nothing") {
    Sim s;
    LevelDoc d = make_level_doc();
    d.cellSize = 1.0f;
    d.brushes.push_back(box("a", {0.5f, 0.5f, 0.5f}, {1, 1, 1}));
    d.brushes.push_back(box("far", {5000.5f, 0.5f, 0.5f}, {1, 1, 1}));
    s.dir = s.dir;  // (the raw writer below does not go through the validator that save_level_doc runs)
    s.write_raw(level_doc_to_json(d).dump(2));
    s.owner = s.world.create("level", "level");
    s.world.add<LevelGeometry>(s.owner).document = s.path;
    s.settle();
    CHECK_FALSE(s.state().error.empty());
    CHECK(has(s.state().error, "column"));
    CHECK_FALSE(s.state().error.find("hint") == std::string::npos);
    CHECK(s.state().built.empty());
    CHECK(s.world.children(s.owner).empty());
    CHECK(s.world.meshes().size() == 0);
}

TEST_CASE("level geometry: the scene's mesh budget is a teaching error, and the level builds once there is room") {
    Sim s;
    s.world.meshes().set_budget(40, 100);  // a floor column is 24 vertices
    s.make(two_floors());
    s.settle();
    CHECK(has(s.state().error, "vertices"));
    CHECK(has(s.state().error, "level column"));
    CHECK(s.state().built.size() == 1);  // the first column fitted
    CHECK(s.world.children(s.owner).size() == 1);
    s.world.meshes().set_budget(kMaxProceduralTotalVertices, kMaxProceduralTotalIndices);
    s.world.bump_revision(s.owner);  // the failed column is tried again at the next edit
    s.settle();
    CHECK(s.state().error.empty());
    CHECK(s.state().built.size() == 2);
}

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Level Test", "id": "com.example.leveltest", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "settings": { "gravity3D": [0, 0, 0] },
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 6, 10] }, "Camera": { "projection": "perspective" } } },
    { "id": "level", "components": { "LevelGeometry": { "document": "levels/a.level.json", "occluders": true } } }
  ]
})";

}  // namespace

TEST_CASE("level geometry: through the engine - the level is drawn and solid, never saved, and goes with the scene") {
    const stdfs::path dir = fs::make_temp_dir("fa_levelgeo_engine").value();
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
    put("levels/a.level.json", level_doc_to_json(two_floors()).dump(2));

    EngineConfig cfg;
    cfg.projectDir = dir.generic_string();
    cfg.headless = true;
    cfg.hotReload = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    e.step(3);
    World& w = e.world();
    const Entity level = w.find_by_id("level");
    REQUIRE(w.alive(level));
    REQUIRE(w.children(level).size() == 2);
    const LevelGeometryCache::State* st = e.runtime_impl().levelGeometry.find(level);
    REQUIRE(st != nullptr);
    CHECK(st->error.empty());
    {
        const auto hit = e.physics().raycast3d(w, {4, 10, 8}, {0, -1, 0}, 100.0f);
        REQUIRE(hit.has_value());
        CHECK(hit->point.y == doctest::Approx(0.0f).epsilon(0.02));
    }
    // running steps changes nothing
    const int builds = st->cellBuilds;
    e.step(30);
    CHECK(st->cellBuilds == builds);
    // never saved
    const Json saved = save_scene(w);
    CHECK(saved["entities"].size() == 2);
    CHECK(saved.dump().find("mesh:") == std::string::npos);
    CHECK(saved.dump().find("LevelGeometry") != std::string::npos);
    // a new scene: the columns and their meshes are gone
    REQUIRE(e.load_scene("scenes/empty.scene.json", &err));
    e.step(3);
    CHECK(w.meshes().size() == 0);
    CHECK(w.entities_with<MeshRenderer>().empty());
    REQUIRE(e.load_scene("scenes/main.scene.json", &err));
    e.step(3);
    const Entity level2 = w.find_by_id("level");
    CHECK(w.children(level2).size() == 2);
}

TEST_CASE(
    "level geometry: a fresh bake is drawn from its files, and with no collider or occluder nothing is built live") {
    Sim s;
    s.make(two_floors(), false, LevelCollision::None);
    s.write_bake(two_floors(), s.bake_folder());
    s.set_baked(s.bake_folder());
    REQUIRE(s.state().built.size() == 2);
    CHECK(s.state().bakeFresh);
    CHECK(s.state().bakeWarning.empty());
    CHECK(s.state().cellBuilds == 0);
    CHECK(s.world.meshes().size() == 0);
    for (const LevelGeometryCache::Cell& c : s.state().built) {
        const MeshRenderer* mr = s.world.get<MeshRenderer>(c.entity);
        REQUIRE(mr != nullptr);
        CHECK(mr->mesh == level_bake_file_path(s.bake_folder(), level_bake_cell_file(c.coord)));
        CHECK(s.world.get<Collider3D>(c.entity) == nullptr);
        CHECK(c.triangles == 12);
    }
    // Back to live: the baked field emptied draws the live meshes again.
    s.set_baked("");
    CHECK_FALSE(s.state().bakeFresh);
    CHECK(s.state().cellBuilds == 2);
    for (const LevelGeometryCache::Cell& c : s.state().built) {
        CHECK(s.world.get<MeshRenderer>(c.entity)->mesh == c.meshId);
        CHECK(s.world.meshes().find(c.meshId) != nullptr);
    }
}

TEST_CASE("level geometry: with a fresh bake the collider and the occluder stay live meshes of the document") {
    Sim s;
    s.make(two_floors(), true, LevelCollision::Mesh);
    s.write_bake(two_floors(), s.bake_folder());
    s.set_baked(s.bake_folder());
    REQUIRE(s.state().built.size() == 2);
    CHECK(s.state().bakeFresh);
    for (const LevelGeometryCache::Cell& c : s.state().built) {
        CHECK_FALSE(c.meshId.empty());
        CHECK(s.world.get<MeshRenderer>(c.entity)->mesh ==
              level_bake_file_path(s.bake_folder(), level_bake_cell_file(c.coord)));
        const Collider3D* col = s.world.get<Collider3D>(c.entity);
        REQUIRE(col != nullptr);
        CHECK(col->mesh == c.meshId);
        CHECK(s.world.meshes().find(c.meshId) != nullptr);
        const Occluder* oc = s.world.get<Occluder>(c.occluderEntity);
        REQUIRE(oc != nullptr);
        CHECK(oc->mesh == c.occluderMeshId);
    }
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.0f).epsilon(0.02));
}

TEST_CASE("level geometry: a stale or missing bake falls back to the live build with one warning, and a rebake is used "
          "again") {
    Sim s;
    LevelDoc d = two_floors();
    s.make(d, false, LevelCollision::None);
    s.write_bake(d, s.bake_folder());
    s.set_baked(s.bake_folder());
    REQUIRE(s.state().bakeFresh);
    // The document changes after the bake: stale.
    d.brushes[2].size = {2, 5, 2};
    s.edit(d);
    CHECK_FALSE(s.state().bakeFresh);
    CHECK(has(s.state().bakeWarning, "level.bake"));
    CHECK(has(s.state().bakeWarning, "not current"));
    const std::string warning = s.state().bakeWarning;
    for (const LevelGeometryCache::Cell& c : s.state().built) {
        CHECK(c.picture.empty());
        CHECK(s.world.get<MeshRenderer>(c.entity)->mesh == c.meshId);
    }
    for (int i = 0; i < 3; ++i) s.settle();
    CHECK(s.state().bakeWarning == warning);  // the same text: logged once
    // A bake of the new document: fresh again.
    s.write_bake(d, s.bake_folder());
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(s.state().bakeFresh);
    CHECK(s.state().bakeWarning.empty());
    for (const LevelGeometryCache::Cell& c : s.state().built) CHECK_FALSE(c.picture.empty());
    // A folder with no manifest.
    s.set_baked((s.dir / "nothing").generic_string());
    CHECK_FALSE(s.state().bakeFresh);
    CHECK(has(s.state().bakeWarning, "cannot be used"));
    CHECK(s.state().built.size() == 2);
    for (const LevelGeometryCache::Cell& c : s.state().built)
        CHECK(s.world.get<MeshRenderer>(c.entity)->mesh == c.meshId);
}

TEST_CASE(
    "level geometry: an edit of the entity that changes nothing the level is built from does not read the file again") {
    Sim s;
    s.make(two_floors());
    s.settle();
    REQUIRE(s.state().built.size() == 2);
    const std::uint64_t reads = fs::disk_reads();
    for (int i = 0; i < 8; ++i) {  // a drag: the transform changes and the revision with it, every frame
        s.world.bump_revision(s.owner);
        s.settle();
    }
    CHECK(fs::disk_reads() == reads);
    CHECK(s.state().reloads == 1);
    // What decides the build changes: the file is read.
    s.world.get<LevelGeometry>(s.owner)->collision = LevelCollision::None;
    s.world.bump_revision(s.owner);
    s.settle();
    CHECK(fs::disk_reads() > reads);
    CHECK(s.world.get<Collider3D>(s.cell(0, 0).entity) == nullptr);
    // The file changes with the revision: read.
    const std::uint64_t reads2 = fs::disk_reads();
    LevelDoc d = two_floors();
    d.brushes.push_back(box("floorC", {8, -0.25f, 24}, {16, 0.5f, 16}));
    s.edit(d);
    CHECK(fs::disk_reads() > reads2);
    CHECK(s.state().built.size() == 3);
}

TEST_CASE("level geometry: the columns built per fixed step do not depend on how many frames are settled in between") {
    LevelDoc d = make_level_doc();
    for (int i = 0; i < 6; ++i) {
        const std::string id = "floor" + std::to_string(i);
        d.brushes.push_back(box(id.c_str(), {8.0f + 16.0f * float(i), -0.25f, 8}, {16, 0.5f, 16}));
    }
    auto run = [&](int extraSettles) {
        Sim s;
        s.cache.cellBudget = 2;
        s.make(d);
        s.settle();
        REQUIRE(s.state().built.size() == 6);
        LevelDoc e = d;
        for (LevelBrush& b : e.brushes) b.position.y += 0.1f;
        s.save(e);
        s.world.bump_revision(s.owner);
        std::vector<std::size_t> pending;
        for (int step = 0; step < 4; ++step) {
            for (int i = 0; i < extraSettles; ++i) s.settle(false);  // frames drawn between two steps
            s.settle(true);                                          // the fixed step
            pending.push_back(s.state().pendingCells());
        }
        return pending;
    };
    const std::vector<std::size_t> none = run(0), three = run(3);
    REQUIRE(none.size() == 4);
    CHECK(none == three);
    CHECK(none.front() == 4);  // the first step builds the budget (2 of the 6) and no more
    CHECK(none.back() == 0);
}

TEST_CASE("level geometry: the seam between two columns is solid, also exactly at the edge, and a wall that ends there "
          "keeps its end") {
    Sim s;
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floorA", {8, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("floorB", {24, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("wall", {8, 1.5f, 4}, {16, 3, 1}));  // x 0..16: it ends exactly where column 0 does
    s.make(d);
    s.settle();
    REQUIRE(s.state().built.size() == 2);
    for (float x : {15.99f, 16.0f, 16.005f, 16.01f}) {
        INFO("x = " << x);
        CHECK(s.ground_y(x) == doctest::Approx(0.0f).epsilon(0.02));  // z = 8: past the wall
    }
    CHECK(s.ground_y(15.995f, 4.0f) == doctest::Approx(3.0f).epsilon(0.02));  // on the wall's top
    CHECK(s.ground_y(16.005f, 4.0f) == doctest::Approx(0.0f).epsilon(0.02));  // past its end: the floor
    // the end face of the wall is there: a ray along x from the right meets it at x = 16
    const auto hit = s.physics.raycast3d(s.world, {20.0f, 1.5f, 4.0f}, {-1, 0, 0}, 100.0f);
    REQUIRE(hit);
    CHECK(hit->point.x == doctest::Approx(16.0f).epsilon(0.01));
}

TEST_CASE("level geometry: a first build bigger than its budget takes several calls and the floors appear together") {
    Sim s;
    LevelDoc d = make_level_doc();
    for (int i = 0; i < 6; ++i) {
        const std::string id = "floor" + std::to_string(i);
        d.brushes.push_back(box(id.c_str(), {8.0f + 16.0f * float(i), -0.25f, 8}, {16, 0.5f, 16}));
    }
    s.cache.firstBuildBudget = 4;
    s.make(d);
    s.settle();
    CHECK(s.state().built.size() == 4);
    CHECK(s.state().pendingCells() == 2);
    CHECK_FALSE(s.state().builtOnce);
    CHECK(s.ground_y(4.0f) == -1000.0f);  // no collider yet: they appear with the last column
    s.settle();
    CHECK(s.state().built.size() == 6);
    CHECK(s.state().builtOnce);
    for (int i = 0; i < 6; ++i) CHECK(s.ground_y(4.0f + 16.0f * float(i)) == doctest::Approx(0.0f).epsilon(0.02));
}

TEST_CASE("level geometry: a new cellSize replaces every column at once, none of the old grid stays") {
    Sim s;
    LevelDoc d = make_level_doc();
    for (int i = 0; i < 4; ++i) {
        const std::string id = "floor" + std::to_string(i);
        d.brushes.push_back(box(id.c_str(), {8.0f + 16.0f * float(i), -0.25f, 8}, {16, 0.5f, 16}));
    }
    s.make(d);
    s.settle();
    REQUIRE(s.state().built.size() == 4);
    s.cache.cellBudget = 1;
    d.cellSize = 32.0f;
    s.edit(d);
    CHECK(s.state().pendingCells() == 0);  // not one column a call: the level is built whole
    CHECK(s.state().built.size() == 2);
    CHECK(s.state().error.empty());
    CHECK(s.ground_y(4.0f) == doctest::Approx(0.0f).epsilon(0.02));
    CHECK(s.ground_y(60.0f) == doctest::Approx(0.0f).epsilon(0.02));
}
