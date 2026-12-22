// this.on listeners live as long as their behaviour.
#include <doctest.h>

#include <string>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {
Json ev(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    if (!r.ok()) FAIL(r.error().to_string());
    return *r;
}
// One world.emit("x") and the names of the listeners that answered, in order.
std::string shout(TestHost& h) {
    ev(h, "globalThis.LOG = []; world.emit('x'); 0");
    h.step_frames(2);
    return ev(h, "LOG.join(',')").get<std::string>();
}
const char* kListener = R"(
import { Behaviour } from "factoria";
export default class Listener extends Behaviour {
  onStart() {
    globalThis.B[this.entity.id] = this;
    this.off = this.on("x", () => {
      globalThis.LOG.push(this.entity.id);
      if (this.entity.id === "a" && globalThis.victim) this.world.find(globalThis.victim).destroy();
    });
  }
}
)";
void load(TestHost& h) {
    h.file("scripts/listener.js", kListener);
    h.file("scripts/quiet.js",
           R"(import { Behaviour } from "factoria"; export default class Quiet extends Behaviour {})");
    h.file("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
      {"id":"a","components":{"Script":{"path":"scripts/listener.js"}}},
      {"id":"b","components":{"Script":{"path":"scripts/listener.js"}}},
      {"id":"c","components":{"Script":{"path":"scripts/listener.js"}}}]})");
    REQUIRE(h.start());
    ev(h, "globalThis.LOG = []; globalThis.B = {}; 0");
    CHECK(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(1);
}
}  // namespace

TEST_CASE("this.on: ends when the entity is destroyed; unsubscribing twice is safe") {
    TestHost h("listener_destroy");
    load(h);
    CHECK(shout(h) == "a,b,c");
    ev(h, "world.find('a').destroy(); world.find('c').destroy(); 0");
    h.step_frames(1);
    CHECK(shout(h) == "b");
    ev(h, "B.a.off(); B.a.off(); B.b.off(); B.b.off(); 0");
    CHECK(shout(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("this.on: ends when the Script component is removed or points elsewhere; a late this.on adds nothing") {
    TestHost h("listener_remove");
    load(h);
    ev(h, "world.find('a').remove('Script'); world.find('b').set('Script', { path: 'scripts/quiet.js' }); 0");
    h.step_frames(1);
    CHECK(shout(h) == "c");
    // A continuation of an ended behaviour (an await that settles later).
    ev(h, "B.a.on('x', () => LOG.push('late'))(); B.b.on('x', () => LOG.push('late')); 0");
    CHECK(shout(h) == "c");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("this.on: a hot reload leaves one listener per behaviour") {
    TestHost h("listener_reload");
    load(h);
    ev(h, "globalThis.OLD = B.a; 0");
    h.scripts.reload_module("scripts/listener.js");
    h.step_frames(1);
    CHECK(shout(h) == "a,b,c");
    ev(h, "OLD.on('x', () => LOG.push('late')); 0");
    CHECK(shout(h) == "a,b,c");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("this.on: an owner destroyed during an emit does not hear it") {
    TestHost h("listener_emit");
    load(h);
    ev(h, "globalThis.victim = 'b'; 0");
    CHECK(shout(h) == "a,c");
    ev(h, "globalThis.victim = 'a'; 0");  // its own listener runs to the end
    CHECK(shout(h) == "a,c");
    CHECK(shout(h) == "c");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("this.on: a recycled entity slot neither inherits nor loses listeners") {
    TestHost h("listener_reuse");
    load(h);
    ev(h, "globalThis.OFF = B.b.off; world.find('b').destroy(); 0");
    h.step_frames(2);
    ev(h, "world.spawn({ id: 'b', components: { Script: { path: 'scripts/listener.js' } } }); 0");
    h.step_frames(1);
    CHECK(shout(h) == "a,c,b");
    ev(h, "OFF(); 0");  // the old owner's handle of the same slot
    CHECK(shout(h) == "a,c,b");
    ev(h, "world.find('b').destroy(); 0");
    h.step_frames(2);
    ev(h, "world.spawn({ id: 'd' }); 0");
    CHECK(shout(h) == "a,c");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("this.on: a disabled behaviour still listens; world.on has no owner") {
    TestHost h("listener_disabled");
    load(h);
    ev(h, "world.on('x', () => LOG.push('world')); B.a.enabled = false; world.find('b').active = false; 0");
    h.step_frames(1);
    CHECK(shout(h) == "a,b,c,world");
    ev(h, "for (const id of ['a', 'b', 'c']) world.find(id).destroy(); 0");
    h.step_frames(1);
    CHECK(shout(h) == "world");
    CHECK(h.scripts.errors().empty());
}
