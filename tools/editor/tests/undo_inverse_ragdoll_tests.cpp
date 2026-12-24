// Undo of scene.destroy of a character whose ragdoll holds something: the hold lets go when it is destroyed, and the
// undo brings it back whole.
#include <doctest.h>

#include <string>

#include "../../common/tests/ragdoll_test_helpers.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "undo_inverse.h"

using namespace fa;
using namespace fa::editor;
using namespace fa::testing;

TEST_CASE("undo inverse: destroying a character that holds something brings its holds back with their joints") {
    Rag r(kPersonModel, "humanoid");
    World& w = r.world();
    r.run("scene.spawn", {{"name", "crate"},
                          {"components",
                           {{"Transform", {{"position", {-1.0, 1.0, 0.0}}}},
                            {"RigidBody3D", Json::object()},
                            {"Collider3D", {{"size", {0.3, 0.3, 0.3}}}}}}});
    r.spawn(r.glb);  // the last root: only that one has a destroy plan
    r.run("ragdoll.create", {{"entity", "hero"}});
    r.engine.step(2);
    r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_r"}, {"to", "crate"}});
    r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_l"}, {"to", {1.0, 1.0, 0.0}}});
    r.engine.step(3);
    r.run("script.eval", {{"code", "globalThis.freed = []; world.on('ragdoll.released', e => freed.push(e))"}});
    auto released = [&] { return r.run("script.eval", {{"code", "freed.length"}}).at("value").get<int>(); };
    auto grabs = [&] { return w.get<Ragdoll>(w.find("hero"))->reactions.at("grabs").size(); };

    REQUIRE(w.get<Joint3D>(w.find("crate")) != nullptr);
    const Json args = {{"id", w.id_of(w.find("hero"))}};
    const Json before = snapshot_scene(w);
    std::optional<UndoPlan> plan = plan_undo(w, "scene.destroy", args);
    REQUIRE(plan.has_value());
    const Json result = r.run("scene.destroy", args);
    REQUIRE(finish_undo_plan(w, "scene.destroy", *plan, result));
    CHECK(w.get<Joint3D>(w.find("crate")) == nullptr);
    for (const UndoCommand& c : plan->inverse) r.run(c.cmd, c.args);
    CHECK(snapshot_scene(w) == before);

    r.engine.step(5);
    CHECK(released() == 2);  // the destroy's two, heard at this step: the undo ends nothing
    const Entity hero = w.find("hero");
    const Joint3D* jt = w.get<Joint3D>(w.find("crate"));
    REQUIRE(jt != nullptr);
    CHECK(jt->type == JointType3D::Ball);
    CHECK(w.parent(jt->connected) == hero);
    CHECK(grabs() == 2);

    r.run("scene.destroy", args);  // the redo
    r.engine.step(2);
    CHECK(released() == 4);
    CHECK(w.get<Joint3D>(w.find("crate")) == nullptr);
    for (const UndoCommand& c : plan->inverse) r.run(c.cmd, c.args);
    r.engine.step(5);
    CHECK(released() == 4);
    CHECK(r.run("ragdoll.release", {{"entity", "hero"}}).at("released") == 2);
    CHECK(w.get<Joint3D>(w.find("crate")) == nullptr);
}
