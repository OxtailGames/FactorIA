// SplineMesh (fa/scene/spline_mesh.h): the component, its parsing into kernel options and its validation.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline_mesh.h"

using namespace fa;

namespace {

std::string problem_text(const std::vector<WorldProblem>& issues) {
    std::string text;
    for (const WorldProblem& p : issues)
        text += std::string(p.error ? "error " : "warning ") + p.pointer + ": " + p.message + " | " + p.hint + "\n";
    return text;
}
bool has(const std::string& text, const char* needle) { return text.find(needle) != std::string::npos; }

}  // namespace

TEST_CASE("SplineMesh: reflected with a doc string on every field, and the doc names its page") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no SplineMesh (it draws a 3D mesh)
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("SplineMesh");
    REQUIRE(t != nullptr);
    CHECK_FALSE(t->doc.empty());
    CHECK(has(t->doc, "MODELING_SPLINES.md"));
    CHECK(t->fields.size() >= 40);
    for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), "SplineMesh.", f.name);
    // every preset is listed in the doc of `profile`
    for (const FieldInfo& f : t->fields)
        if (f.name == "profile")
            for (const std::string& n : spline_mesh_profile_names()) CHECK_MESSAGE(has(f.doc, n.c_str()), n);
}

TEST_CASE("SplineMesh: the defaults make a road, and every preset gives a usable profile") {
    SplineMesh m;
    auto o = spline_mesh_options(m);
    REQUIRE(o.ok());
    CHECK(o->kind == SplineMeshKind::Extrude);
    CHECK(o->extrude.profile.size() >= 2);
    CHECK_FALSE(o->extrude.closedProfile);
    CHECK(o->extrude.useWidth);  // auto: the road follows the width of the spline
    CHECK(o->collision.maxLength == doctest::Approx(4.0));
    CHECK(spline_mesh_problems(m).empty());

    for (const std::string& name : spline_mesh_profile_names()) {
        SplineMesh p;
        p.profile = name;
        auto r = spline_mesh_options(p);
        REQUIRE_MESSAGE(r.ok(), name);
        CHECK_MESSAGE(r->extrude.profile.size() >= 2, name);
        CHECK_MESSAGE(spline_mesh_problems(p).empty(), name);
        // a solid profile closes its ends, a ribbon does not
        CHECK_MESSAGE(r->extrude.caps == r->extrude.closedProfile, name);
    }
    SplineMesh wall;
    wall.profile = "wall";
    CHECK_FALSE(spline_mesh_options(wall)->extrude.useWidth);  // auto: off for a solid
    wall.useWidth = SplineMeshWidth::On;
    CHECK(spline_mesh_options(wall)->extrude.useWidth);
    SplineMesh road;
    road.useWidth = SplineMeshWidth::Off;
    CHECK_FALSE(spline_mesh_options(road)->extrude.useWidth);
}

TEST_CASE("SplineMesh: profilePoints replace the preset and are read with a JSON pointer on a mistake") {
    SplineMesh m;
    m.profile = "nonsense";  // ignored: the points win
    m.profilePoints = Json::parse("[[-1,0],[1,0],[1,1],[-1,1]]");
    m.closedProfile = true;
    auto o = spline_mesh_options(m);
    REQUIRE(o.ok());
    REQUIRE(o->extrude.profile.size() == 4);
    CHECK(o->extrude.profile[2].y == 1.0f);
    CHECK(o->extrude.closedProfile);
    CHECK_FALSE(o->extrude.useWidth);  // auto: off for your own points
    CHECK(spline_mesh_problems(m).empty());

    m.profilePoints = Json::parse("[[-1,0],[1,0],[\"a\",1]]");
    const std::string text = problem_text(spline_mesh_problems(m));
    INFO(text);
    CHECK(has(text, "/profilePoints/2"));
    CHECK_FALSE(spline_mesh_options(m).ok());

    m.profilePoints = Json::parse("[[0,0]]");
    CHECK(has(problem_text(spline_mesh_problems(m)), "/profilePoints"));
    m.profilePoints = Json::parse("{}");
    CHECK(has(problem_text(spline_mesh_problems(m)), "/profilePoints"));
}

TEST_CASE("SplineMesh: an unknown preset says what is there and suggests the nearest") {
    SplineMesh m;
    m.profile = "raod";
    const std::string text = problem_text(spline_mesh_problems(m));
    INFO(text);
    CHECK(has(text, "/profile"));
    CHECK(has(text, "road"));  // the presets list and the suggestion
    auto o = spline_mesh_options(m);
    REQUIRE_FALSE(o.ok());
    CHECK(has(o.error().message, "raod"));
    CHECK(has(o.error().message + o.error().hint, "road"));
    CHECK(has(o.error().hint, "profilePoints"));
}

TEST_CASE("SplineMesh: repeat and cable options are read, and what does not fit is an error with a pointer") {
    SplineMesh r;
    r.kind = SplineMeshKind::Repeat;
    CHECK(has(problem_text(spline_mesh_problems(r)), "/piece"));  // no piece
    r.piece = "assets/models/post.glb";
    r.repeatMode = SplineMeshRepeatMode::Place;
    r.fit = SplineRepeatFit::KeepSize;
    r.spacing = 3.0f;
    r.axis = SplineAxis::X;
    r.centered = true;
    r.seed = 7;
    r.jitterYaw = 20.0f;
    r.jitterSide = 0.1f;
    CHECK(spline_mesh_problems(r).empty());
    auto ro = spline_mesh_options(r);
    REQUIRE(ro.ok());
    CHECK(ro->piece == "assets/models/post.glb");
    CHECK(ro->repeat.mode == SplineRepeatMode::Place);
    CHECK(ro->repeat.fit == SplineRepeatFit::KeepSize);
    CHECK(ro->repeat.axis == SplineAxis::X);
    CHECK(ro->repeat.spacing == 3.0f);
    CHECK(ro->repeat.centered);
    CHECK(ro->repeat.seed == 7u);
    CHECK(ro->repeat.jitterYawDeg == 20.0f);
    r.repeatMode = SplineMeshRepeatMode::Bend;  // yaw has no meaning when the piece is bent
    CHECK(has(problem_text(spline_mesh_problems(r)), "/jitterYaw"));

    SplineMesh c;
    c.kind = SplineMeshKind::Cable;
    c.sag = 1.5f;
    c.sagIsRatio = true;
    c.radius = 0.05f;
    c.sides = 8;
    c.segments = 20;
    c.everyMetres = 10.0f;
    c.cableShape = SplineCableShape::Parabola;
    CHECK(spline_mesh_problems(c).empty());
    auto co = spline_mesh_options(c);
    REQUIRE(co.ok());
    CHECK(co->cable.sag == 1.5f);
    CHECK(co->cable.sagIsRatio);
    CHECK(co->cable.sides == 8);
    CHECK(co->cable.segments == 20);
    CHECK(co->cable.everyMetres == 10.0f);
    CHECK(co->cable.shape == SplineCableShape::Parabola);
    c.sides = 2;
    c.radius = 0.0f;
    const std::string text = problem_text(spline_mesh_problems(c));
    CHECK(has(text, "/sides"));
    CHECK(has(text, "/radius"));
}

TEST_CASE("SplineMesh: range, sampling and collider values are checked") {
    SplineMesh m;
    m.rangeStart = 10.0f;
    m.rangeEnd = 5.0f;
    CHECK(has(problem_text(spline_mesh_problems(m)), "/rangeEnd"));
    m.rangeEnd = -1.0f;
    CHECK(spline_mesh_problems(m).empty());
    m.sampling = SplineSampling::Fixed;
    m.step = 0.0f;
    CHECK(has(problem_text(spline_mesh_problems(m)), "/step"));
    m.step = 1.0f;
    m.collider = SplineMeshCollider::Pieces;
    m.pieceLength = 0.0f;
    CHECK(has(problem_text(spline_mesh_problems(m)), "/pieceLength"));
    m.pieceLength = 6.0f;
    auto o = spline_mesh_options(m);
    REQUIRE(o.ok());
    CHECK(o->collision.maxLength == doctest::Approx(6.0));
    CHECK(o->extrude.sampling == SplineSampling::Fixed);
    CHECK(o->extrude.rangeStart == doctest::Approx(10.0));
}

TEST_CASE("SplineMesh: saves and loads unchanged, and a bad one in a scene file gets a pointer") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no SplineMesh (it draws a 3D mesh)
    ensure_builtin_components();
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"road","components":{"Spline":{"points":[{"position":[0,0,0]},{"position":[20,0,0]}]},
        "SplineMesh":{"kind":"repeat","piece":"assets/post.glb","repeatMode":"place","fit":"keepSize","spacing":2.5,
                      "collider":"pieces","pieceLength":8,"color":[0.5,0.5,0.5,1],"seed":3}}}]})");
    const LoadReport report = load_scene(w, scene, "sm.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    const SplineMesh* sm = w.get<SplineMesh>(w.find_by_id("road"));
    REQUIRE(sm != nullptr);
    CHECK(sm->kind == SplineMeshKind::Repeat);
    CHECK(sm->repeatMode == SplineMeshRepeatMode::Place);
    CHECK(sm->fit == SplineRepeatFit::KeepSize);
    CHECK(sm->collider == SplineMeshCollider::Pieces);
    CHECK(sm->spacing == 2.5f);
    CHECK(sm->seed == 3);
    CHECK(sm->enabled);
    const Json saved = save_scene(w);
    World w2;
    REQUIRE(load_scene(w2, saved, "sm2.scene.json").ok());
    CHECK(save_scene(w2) == saved);

    World bad;
    const Json badScene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"road","components":{"Spline":{},"SplineMesh":{"profile":"raod","kind":"extrdue"}}}]})");
    const LoadReport r2 = load_scene(bad, badScene, "bad.scene.json");
    std::string text;
    for (const LoadMessage& m : r2.messages) text += m.pointer + ": " + m.message + " " + m.hint + "\n";
    INFO(text);
    CHECK_FALSE(r2.ok());
    CHECK(has(text, "/SplineMesh/kind"));
    CHECK(has(text, "extrude"));  // did you mean
}
