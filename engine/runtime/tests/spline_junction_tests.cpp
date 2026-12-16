// SplineJunction and the "segments" collider (docs/modeling/MODELING_SPLINES.md): the system that builds the junction surface and cuts
// the roads, the command spline.connect and its errors, and one collider per N metres.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/spline_mesh_system.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_junction.h"
#include "fa/scene/spline_mesh.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

Json two_points(Vec3 a, Vec3 b) {
    Json pts = Json::array();
    pts.push_back(Json{{"position", Json::array({a.x, a.y, a.z})}, {"mode", "corner"}, {"width", 6.0}});
    pts.push_back(Json{{"position", Json::array({b.x, b.y, b.z})}, {"mode", "corner"}, {"width", 6.0}});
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
    Entity road(const char* id, Vec3 a, Vec3 b, SplineMesh sm = {}) {
        const Entity e = world.create(id, id);
        world.add<Spline>(e).points = two_points(a, b);
        world.set(e, std::move(sm));
        return e;
    }
    Entity junction(std::initializer_list<std::pair<const char*, const char*>> arms) {
        const Entity e = world.create("junction", "junction");
        SplineJunction& j = world.add<SplineJunction>(e);
        j.arms = Json::array();
        for (const auto& a : arms) j.arms.push_back(Json{{"spline", a.first}, {"end", a.second}});
        return e;
    }
    void tick(bool edit = false) { update_spline_meshes(world, cache, edit); }
    void settle() {
        tick();
        physics.sync(world);
        world.flush();
    }
    const SplineMeshCache::State& state(Entity e) {
        const SplineMeshCache::State* s = cache.find(e);
        REQUIRE(s != nullptr);
        return *s;
    }
    const SplineJunctionState& jstate(Entity e) {
        const SplineJunctionState* s = cache.find_junction(e);
        REQUIRE(s != nullptr);
        return *s;
    }
    std::uint64_t version(const std::string& id) {
        const MeshStore::Entry* m = world.meshes().find(id);
        REQUIRE(m != nullptr);
        return m->version;
    }
};

struct Tee {
    Sim s;
    Entity a, b, c, j;
    Tee() {
        a = s.road("a", {-30, 0, 0}, {0, 0, 0});
        b = s.road("b", {30, 0, 0}, {0, 0, 0});
        c = s.road("c", {0, 0, 30}, {0, 0, 0});
        j = s.junction({{"a", "end"}, {"b", "end"}, {"c", "end"}});
        s.settle();
    }
};

}  // namespace

TEST_CASE("spline junction: a T builds a surface and cuts every road back") {
    Tee t;
    const SplineJunctionState& js = t.s.jstate(t.j);
    INFO(js.error);
    CHECK(js.error.empty());
    REQUIRE(js.trims.size() == 3);
    CHECK(js.triangles >= 3);
    REQUIRE(t.s.world.alive(js.child));
    CHECK(t.s.world.info(js.child).streamedProxy);
    CHECK(t.s.world.get<MeshRenderer>(js.child) != nullptr);
    for (const auto& tr : js.trims) CHECK(tr.trim > 3.0);  // half the width (3 m for the default road) plus the corner
    // the road is shorter by the trim: its last x is the trim away from the middle
    for (Entity r : {t.a, t.b, t.c}) {
        const SplineMeshCache::State& st = t.s.state(r);
        CHECK(st.error.empty());
        CHECK((st.trimStart > 0.0 || st.trimEnd > 0.0));
    }
    const MeshData& road = t.s.world.meshes().find(t.s.state(t.a).meshId)->data;
    CHECK(road.bmax.x < -3.0f);  // it stops before the junction
}

TEST_CASE(
    "spline junction: editing a member spline rebuilds the junction and the trims; nothing changed rebuilds nothing") {
    Tee t;
    const int before = t.s.jstate(t.j).rebuilds;
    for (int i = 0; i < 10; ++i) t.s.settle();
    CHECK(t.s.jstate(t.j).rebuilds == before);

    const std::uint64_t v = t.s.version(t.s.jstate(t.j).meshId);
    // the road c turns: its last point moves 1 m, so the junction (its mouth) moves with it
    t.s.world.get<Spline>(t.c)->points[0]["position"][0] = 4.0;
    t.s.world.bump_revision(t.c);
    t.s.settle();
    CHECK(t.s.jstate(t.j).rebuilds > before);
    CHECK(t.s.version(t.s.jstate(t.j).meshId) > v);

    // the junction moves: it is built in its own space, so the child follows
    const Entity child = t.s.jstate(t.j).child;
    CHECK(t.s.world.parent(child) == t.j);
}

TEST_CASE("spline junction: a road that is not named is not cut, and a junction that fails cuts nothing") {
    Tee t;
    const Entity other = t.s.road("other", {0, 0, -40}, {0, 0, -10});
    t.s.settle();
    CHECK(t.s.state(other).trimStart == 0.0);
    CHECK(t.s.state(other).trimEnd == 0.0);

    // a junction of roads 5 m apart: the message says what to do and nothing is cut
    t.s.world.get<Spline>(t.c)->points = two_points({5, 0, 30}, {5, 0, 0});
    t.s.world.bump_revision(t.c);
    t.s.settle();
    const SplineJunctionState& js = t.s.jstate(t.j);
    CHECK_FALSE(js.error.empty());
    CHECK(js.trims.empty());
    CHECK(t.s.state(t.a).trimEnd == 0.0);
    CHECK(t.s.state(t.a).trimStart == 0.0);
}

TEST_CASE("spline junction: switching it off or destroying it gives the roads back") {
    Tee t;
    const double cut = t.s.state(t.a).trimEnd + t.s.state(t.a).trimStart;
    CHECK(cut > 3.0);
    t.s.world.get<SplineJunction>(t.j)->enabled = false;
    t.s.world.bump_revision(t.j);
    t.s.settle();
    t.s.settle();
    CHECK(t.s.state(t.a).trimEnd + t.s.state(t.a).trimStart == 0.0);
    CHECK(t.s.cache.find_junction(t.j) == nullptr);
    t.s.world.get<SplineJunction>(t.j)->enabled = true;
    t.s.world.bump_revision(t.j);
    t.s.settle();
    CHECK(t.s.state(t.a).trimEnd + t.s.state(t.a).trimStart == doctest::Approx(cut));
    const Entity child = t.s.jstate(t.j).child;
    t.s.world.destroy(t.j);
    t.s.world.flush();
    t.s.settle();
    t.s.settle();
    CHECK_FALSE(t.s.world.alive(child));
    CHECK(t.s.state(t.a).trimEnd + t.s.state(t.a).trimStart == 0.0);
}

namespace {

// The vertices of `m` nearest to the origin (the junction's centre): the last ring of a road that was cut back to meet it.
std::vector<Vec3> ring_at_centre(const MeshData& m) {
    float best = 1e30f;
    for (std::size_t i = 0; i < m.vertex_count(); ++i)
        best = std::min(best, length(Vec3{m.positions[i * 3], m.positions[i * 3 + 1], m.positions[i * 3 + 2]}));
    std::vector<Vec3> out;
    for (std::size_t i = 0; i < m.vertex_count(); ++i) {
        const Vec3 p{m.positions[i * 3], m.positions[i * 3 + 1], m.positions[i * 3 + 2]};
        if (length(p) <= best + 0.5f) out.push_back(p);
    }
    return out;
}

bool has_vertex_near(const MeshData& m, Vec3 p) {
    for (std::size_t i = 0; i < m.vertex_count(); ++i)
        if (length(Vec3{m.positions[i * 3], m.positions[i * 3 + 1], m.positions[i * 3 + 2]} - p) <= 1e-4f) return true;
    return false;
}

}  // namespace

TEST_CASE("spline junction: the last ring of the road the system built is the mouth of the junction, also for a road "
          "that narrows") {
    Sim s;
    // a narrows from 6 m to 2 m over its 30 m: the mouth is as wide as the road is where it is cut, not as it is at its end
    const Entity a = s.world.create("a", "a");
    s.world.add<Spline>(a).points = Json::parse(
        R"([{"position":[-30,0,0],"mode":"corner","width":6},{"position":[0,0,0],"mode":"corner","width":2}])");
    s.world.set(a, SplineMesh{});
    s.road("b", {30, 0, 0}, {0, 0, 0});
    s.road("c", {0, 0, 30}, {0, 0, 0});
    const Entity j = s.junction({{"a", "end"}, {"b", "end"}, {"c", "end"}});
    s.settle();
    const SplineJunctionState& js = s.jstate(j);
    REQUIRE_MESSAGE(js.error.empty(), js.error);
    const MeshData& surface = s.world.meshes().find(js.meshId)->data;
    for (const char* id : {"a", "b", "c"}) {
        const Entity e = s.world.find(id);
        const MeshData& road = s.world.meshes().find(s.state(e).meshId)->data;
        const std::vector<Vec3> ring = ring_at_centre(road);
        REQUIRE(ring.size() >= 2);
        for (const Vec3& p : ring) {
            INFO(id << " " << p.x << " " << p.y << " " << p.z);
            if (length(p) < 12.0f && std::abs(p.y) < 1e-3f)  // the edge points of the cut end
                if (std::abs(p.x) > 0.5f || std::abs(p.z) > 0.5f) CHECK(has_vertex_near(surface, p));
        }
    }
    REQUIRE(s.jstate(j).trims.size() == 3);
    // the narrow road is cut where it is about 3 m wide: its mouth is nowhere near the 6 m of its start
    float mouth = 0.0f;
    for (const Vec3& p : ring_at_centre(s.world.meshes().find(s.state(a).meshId)->data))
        if (p.x < -0.5f) mouth = std::max(mouth, std::abs(p.z));
    CHECK(mouth > 0.5f);
    CHECK(mouth < 2.0f);
}

TEST_CASE(
    "spline junction: a kerb that comes first does not narrow the junction, and one end belongs to one junction") {
    Sim s;
    const Entity a = s.world.create("a", "a");
    s.world.add<Spline>(a).points = two_points({-30, 0, 0}, {0, 0, 0});
    SplineMesh kerb;
    kerb.profile = "kerb";
    kerb.spline = a;
    const Entity kerbOwner = s.world.create("kerb", "kerb");
    s.world.set(kerbOwner, std::move(kerb));  // first in the storage
    s.world.set(a, SplineMesh{});
    s.road("b", {30, 0, 0}, {0, 0, 0});
    s.road("c", {0, 0, 30}, {0, 0, 0});
    const Entity j = s.junction({{"a", "end"}, {"b", "end"}, {"c", "end"}});
    s.settle();
    REQUIRE_MESSAGE(s.jstate(j).error.empty(), s.jstate(j).error);
    CHECK(s.jstate(j).trims[0].trim ==
          doctest::Approx(5.0).epsilon(0.01));  // a 6 m road and radius 2, whatever the kerb is

    // a second junction that names an end of the first one fails and says which junction has it; the first is not touched
    const int rebuilds = s.jstate(j).rebuilds;
    const Entity j2 = s.world.create("junction2", "junction2");
    SplineJunction& sj2 = s.world.add<SplineJunction>(j2);
    sj2.arms = Json::parse(R"([{"spline":"a","end":"end"},{"spline":"b","end":"end"}])");
    s.settle();
    s.settle();
    CHECK(s.jstate(j).error.empty());
    CHECK(s.jstate(j).rebuilds == rebuilds);
    CHECK(s.jstate(j).trims.size() == 3);
    const SplineJunctionState& second = s.jstate(j2);
    CHECK(second.trims.empty());
    CHECK(second.error.find("already belongs to the junction 'junction'") != std::string::npos);
}

TEST_CASE("spline mesh: collider \"segments\" makes one mesh body per pieceLength, unchanged ones are left alone") {
    Sim s;
    SplineMesh sm;
    sm.collider = SplineMeshCollider::Segments;
    sm.pieceLength = 10.0f;
    const Entity road = s.road("road", {0, 0, 0}, {40, 0, 0}, sm);
    s.world.get<Spline>(road)->points = Json::parse(
        R"([{"position":[0,0,0],"mode":"corner"},{"position":[30,0,0],"mode":"corner"},{"position":[40,0,0],"mode":"corner"}])");
    s.settle();
    const SplineMeshCache::State& st = s.state(road);
    REQUIRE(st.pieceEntities.size() >= 4);
    REQUIRE(st.pieceEntities.size() <= 5);
    CHECK(st.pieceKind == SplineMeshCollider::Segments);
    const std::vector<Entity> ents = st.pieceEntities;
    const std::vector<std::string> ids = st.pieceMeshIds;
    for (Entity e : ents) {
        const Collider3D* c = s.world.get<Collider3D>(e);
        REQUIRE(c != nullptr);
        CHECK(c->shape == ColliderShape3D::Mesh);
        CHECK(s.world.get<RigidBody3D>(e)->type == BodyType::Static);
    }
    CHECK(s.world.meshes().size() == 1 + ents.size());
    const auto hit = s.physics.raycast3d(s.world, {35.0f, 10.0f, 0.5f}, {0, -1, 0}, 100.0f);
    REQUIRE(hit.has_value());
    CHECK(hit->point.y == doctest::Approx(0.0f).epsilon(0.02));

    // the far end rises: the first segment keeps its mesh and its version
    s.world.get<Spline>(road)->points = Json::parse(
        R"([{"position":[0,0,0],"mode":"corner"},{"position":[30,0,0],"mode":"corner"},{"position":[40,3,0],"mode":"corner"}])");
    s.world.bump_revision(road);
    s.settle();
    REQUIRE(s.state(road).pieceEntities.size() >= 4);
    CHECK(s.state(road).pieceEntities[0] == ents[0]);  // the road got a little longer: the segments may be one more
    CHECK(s.version(ids.front()) == 1);
    CHECK(s.version(ids.back()) >= 2);

    // to convex pieces and back: no body of the other kind stays
    s.world.get<SplineMesh>(road)->collider = SplineMeshCollider::Pieces;
    s.world.bump_revision(road);
    s.settle();
    s.settle();
    CHECK(s.state(road).pieceKind == SplineMeshCollider::Pieces);
    for (Entity e : s.state(road).pieceEntities) CHECK(s.world.get<Collider3D>(e)->shape == ColliderShape3D::Convex);
    s.world.get<SplineMesh>(road)->collider = SplineMeshCollider::Segments;
    s.world.bump_revision(road);
    s.settle();
    s.settle();
    for (Entity e : s.state(road).pieceEntities) CHECK(s.world.get<Collider3D>(e)->shape == ColliderShape3D::Mesh);
}

TEST_CASE("spline mesh: a cable with segments has a collider per span and a long road stays under the cap") {
    Sim s;
    SplineMesh cable;
    cable.kind = SplineMeshKind::Cable;
    cable.sag = 1.0f;
    cable.radius = 0.05f;
    cable.collider = SplineMeshCollider::Segments;
    cable.pieceLength = 5.0f;
    const Entity wire = s.road("wire", {0, 6, 0}, {20, 6, 0}, cable);
    s.settle();
    CHECK(s.state(wire).error.empty());
    CHECK(s.state(wire).pieceEntities.size() >= 3);
    CHECK(s.state(wire).pieceEntities.size() <= 5);

    SplineMesh far;
    far.collider = SplineMeshCollider::Segments;
    far.pieceLength = 1.0f;
    const Entity longRoad = s.road("long", {0, 0, 10}, {1000, 0, 10}, far);
    s.settle();
    CHECK(s.state(longRoad).pieceEntities.size() <= std::size_t(kSplineMeshMaxSegments));
    CHECK(s.state(longRoad).pieceEntities.size() >= 100);
}

namespace {

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const char* tag) {
        dir = fs::make_temp_dir(tag).value();
        put("factoria.json",
            R"({"format":"factoria.project/1","name":"Junction Test","id":"com.example.junction","mainScene":"scenes/main.scene.json",
            "display":{"width":320,"height":180,"scaleMode":"pixelPerfect"},"physics":{"fixedHz":60,"pixelsPerMeter":100}})");
        put("scenes/main.scene.json", R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[
            {"id":"north","components":{"Spline":{"points":[{"position":[0,0,40],"mode":"corner"},{"position":[0,0,3],"mode":"corner"}]},"SplineMesh":{}}},
            {"id":"east","components":{"Spline":{"points":[{"position":[3,0,0],"mode":"corner"},{"position":[40,0,0],"mode":"corner"}]},"SplineMesh":{}}},
            {"id":"west","components":{"Spline":{"points":[{"position":[-40,0,0],"mode":"corner"},{"position":[-3,0,0],"mode":"corner"}]},"SplineMesh":{}}},
            {"id":"ring","components":{"Spline":{"closed":true,"points":[{"position":[0,0,0]},{"position":[5,0,0]},{"position":[5,0,5]}]}}},
            {"id":"bare","components":{}}]})");
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const char* rel, const std::string& text) {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

}  // namespace

TEST_CASE("spline.connect: joins the ends, adds the junction and the engine builds it; its errors teach") {
    TempProject p("fa_splineconnect");
    EngineConfig cfg;
    cfg.projectDir = p.dir.generic_string();
    cfg.headless = true;
    cfg.hotReload = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    auto& c = e.commands();
    const CommandInfo* info = c.info("spline.connect");
    REQUIRE(info != nullptr);
    CHECK_FALSE(info->readOnly);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->description.size() < 1500);

    auto call = [&](const char* json) { return c.call("spline.connect", Json::parse(json)); };
    auto message = [](const auto& r) { return r.error.dump(); };

    auto r = call(R"({"splines":["north"]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("2 to 6") != std::string::npos);
    r = call(R"({"splines":["nort","east"],"point":[0,0,0]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("north") != std::string::npos);  // did you mean
    r = call(R"({"splines":["bare","east"],"point":[0,0,0]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("Spline") != std::string::npos);
    r = call(R"({"splines":["ring","east"],"point":[0,0,0]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("closed") != std::string::npos);
    r = call(R"({"splines":["north","east"]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("point") != std::string::npos);  // auto without a point
    r = call(R"({"splines":[{"spline":"north","end":"strat"},"east"],"point":[0,0,0]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("start") != std::string::npos);
    r = call(R"({"splines":[{"spline":"north","end":"end"},{"spline":"north","end":"end"}],"point":[0,0,0]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("twice") != std::string::npos);
    r = call(R"({"splines":[{"spline":"north","end":"end"},{"spline":"east","end":"start"}],"point":[0,0,100]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("maxMove") != std::string::npos);
    // nothing of the refused calls was made
    CHECK(e.world().find_by_id("Junction").is_null());
    CHECK(e.world().get<Spline>(e.world().find_by_id("north"))->points[1]["position"][2].get<double>() ==
          doctest::Approx(3.0));

    r = call(
        R"({"splines":[{"spline":"north","end":"end"},{"spline":"east","end":"start"},{"spline":"west","end":"end"}],"point":[0,0,0],"cornerRadius":2})");
    REQUIRE_MESSAGE(r.ok, message(r));
    CHECK(r.result["junction"] == "Junction");
    REQUIRE(r.result["arms"].size() == 3);
    CHECK(r.result["arms"][0]["moved"].get<double>() == doctest::Approx(3.0));
    World& w = e.world();
    CHECK(w.get<Spline>(w.find_by_id("north"))->points[1]["position"][2].get<double>() == doctest::Approx(0.0));
    CHECK(w.get<Spline>(w.find_by_id("west"))->points[1]["position"][0].get<double>() == doctest::Approx(0.0));
    e.step(3);
    const Entity jn = w.find_by_id("Junction");
    REQUIRE(w.alive(jn));
    REQUIRE(w.children(jn).size() == 1);  // the surface
    CHECK(w.get<MeshRenderer>(w.children(jn)[0]) != nullptr);
    // the roads stop before the junction: north ends 5 m or so short of z = 0
    const Entity north = w.find_by_id("north");
    REQUIRE(w.children(north).size() == 1);
    const MeshStore::Entry* nm = w.meshes().find(w.get<MeshRenderer>(w.children(north)[0])->mesh);
    REQUIRE(nm != nullptr);
    CHECK(nm->data.bmin.z > 3.0f);

    // an end is in one junction only
    r = call(R"({"splines":[{"spline":"north","end":"end"},{"spline":"east","end":"start"}],"point":[0,0,0]})");
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("already") != std::string::npos);
    e.shutdown();
}
