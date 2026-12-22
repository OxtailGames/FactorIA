// Listeners, tweens and timers live as long as their behaviour (and an entity's listeners no longer than the entity).
#include <doctest.h>

#include <string>

#include "fa/core/log.h"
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

// ---------------------------------------------------------------------------------------------------------------------
// The events of one entity (animator, spriteAnimator, textReveal, video, music), ui.on on an Entity, this.tween and ended
// behaviours.
namespace {
const char* kWatcher = R"(
import { Behaviour } from "factoria";
export default class Watcher extends Behaviour {
  onStart() {
    globalThis.B[this.entity.id] = this;
    hear(this.world.find("fx"), this.entity.id);
  }
}
function hear(t, who) {
  t.animator.on("step", () => LOG.push(who + ":anim"));
  t.spriteAnimator.on("clipEnded", () => LOG.push(who + ":sprite"));
  t.textReveal.onEnded(() => LOG.push(who + ":text"));
  t.textReveal.onChar(() => LOG.push(who + ":char"));
  t.video.on("ended", () => LOG.push(who + ":video"));
  t.music.on("beat", () => LOG.push(who + ":music"));
}
)";
// Registers on its own entity after an await.
const char* kLate = R"(
import { Behaviour } from "factoria";
export default class Late extends Behaviour {
  async onStart() {
    globalThis.B[this.entity.id] = this;
    await this.wait(0);
    this.entity.video.on("ended", () => LOG.push(this.entity.id + ":late"));
  }
}
)";
// What another behaviour asks of the entity's own one, by name (send) or through entity.behaviour.
const char* kEnemy = R"(
import { Behaviour } from "factoria";
export default class Enemy extends Behaviour {
  hurt() { this.entity.animator.on("step", () => LOG.push("hurt")); }
  boom() { throw new Error("boom"); }
}
)";
// Tries to make a helper of its own before it listens.
const char* kHelper = R"(
import { Behaviour } from "factoria";
class Helper extends Behaviour {}
export default class Maker extends Behaviour {
  onStart() {
    try { new Helper(); } catch (e) { globalThis.REFUSED = e.message; }
    this.entity.video.on("ended", () => LOG.push("maker"));
  }
}
)";
const char* kFx = R"({ "Animator": {}, "SpriteAnimator": {}, "Text": {}, "Video": {}, "MusicPlayer": {} })";

// The watcher listens to "fx": on "a" (another entity) or, `onFx`, on "fx" itself (its own).
void load_watchers(TestHost& h, bool onFx = false) {
    h.file("scripts/watcher.js", kWatcher);
    h.file("scripts/late.js", kLate);
    h.file("scripts/enemy.js", kEnemy);
    h.file("scripts/helper.js", kHelper);
    const std::string watcher = R"("Script":{"path":"scripts/watcher.js"})";
    h.file("scripts/quiet.js",
           R"(import { Behaviour } from "factoria"; export default class Quiet extends Behaviour {})");
    h.file("scenes/main.scene.json", std::string(R"({"format":"factoria.scene/1","entities":[
      {"id":"fx","components":)") + (onFx ? "{" + watcher + "," + (kFx + 1) : kFx) +
                                         R"(},
      {"id":"a","components":{)" + (onFx ? "" : watcher) +
                                         R"(}},
      {"id":"b","components":{"Script":{"path":"scripts/quiet.js"}}}]})");
    REQUIRE(h.start());
    ev(h, "globalThis.LOG = []; globalThis.B = {}; 0");
    CHECK(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(2);
}
// Emits each of the six events of the entity `id` once; who answered, in order.
std::string heard(TestHost& h, const std::string& id = "fx") {
    ev(h, R"(globalThis.LOG = [];
      for (const n of ['step', 'clipEnded', 'textRevealed', 'textRevealChar', 'video.ended', 'music.beat'])
        world.emit(n, { id: ')" +
              id + R"(' });
      0)");
    h.step_frames(2);
    return ev(h, "LOG.join(',')").get<std::string>();
}
const std::string kAllOfA = "a:anim,a:sprite,a:text,a:char,a:video,a:music";
const std::string kAllOfFx = "fx:anim,fx:sprite,fx:text,fx:char,fx:video,fx:music";
void remove_script(TestHost& h, const std::string& id) {
    ev(h, "world.find('" + id + "').remove('Script'); 0");
    h.step_frames(1);
}
void respawn_fx(TestHost& h) {
    ev(h, "world.find('fx').destroy(); 0");
    h.step_frames(2);
    ev(h, std::string("world.spawn({ id: 'fx', components: ") + kFx + " }); 0");
    h.step_frames(1);
}
int warnings_about_ended() {
    int n = 0;
    for (const LogEntry& e : recent_logs(4096, LogLevel::Warn))
        if (e.message.find("had already ended") != std::string::npos) ++n;
    return n;
}
}  // namespace

TEST_CASE("entity events: on its own entity, a behaviour's listeners end with it and a hot reload leaves one of each") {
    TestHost h("entity_listeners_owner");
    load_watchers(h, true);
    CHECK(heard(h) == kAllOfFx);
    h.scripts.reload_module("scripts/watcher.js");
    h.step_frames(1);
    CHECK(heard(h) == kAllOfFx);
    SUBCASE("Script removed") { remove_script(h, "fx"); }
    SUBCASE("Script points elsewhere") {
        ev(h, "world.find('fx').set('Script', { path: 'scripts/quiet.js' }); 0");
        h.step_frames(1);
    }
    CHECK(heard(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: a compile error and its fix neither lose a listener for good nor double it") {
    TestHost h("entity_listeners_broken");
    load_watchers(h, true);
    h.file("scripts/watcher.js", "export default class {");
    h.scripts.reload_module("scripts/watcher.js");
    h.step_frames(1);
    CHECK_FALSE(h.scripts.errors().empty());
    CHECK(heard(h) == "");
    h.file("scripts/watcher.js", kWatcher);
    h.scripts.reload_module("scripts/watcher.js");
    h.step_frames(1);
    CHECK(heard(h) == kAllOfFx);
}

TEST_CASE("entity events: the listener ends with that entity, and a recycled id does not wake it") {
    TestHost h("entity_listeners_target");
    load_watchers(h);
    // From global code: no owner, but it is about one entity.
    ev(h, "world.find('fx').video.on('ended', () => LOG.push('global')); 0");
    CHECK(heard(h) == "a:anim,a:sprite,a:text,a:char,a:video,global,a:music");
    respawn_fx(h);
    CHECK(heard(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: a listener from global code outlives the behaviours") {
    TestHost h("entity_listeners_global");
    load_watchers(h, true);
    ev(h, "globalThis.OFF = world.find('fx').music.on('beat', () => LOG.push('global')); 0");
    remove_script(h, "fx");
    CHECK(heard(h) == "global");
    ev(h, "OFF(); OFF(); 0");
    CHECK(heard(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: registered on another entity, a listener lives with that entity only") {
    TestHost h("entity_listeners_other");
    load_watchers(h);
    // An effect that removes itself, spawned by a behaviour that dies at once.
    ev(h, R"(B.a.after(0, () => {
        const spark = world.spawn({ id: 'spark', components: { SpriteAnimator: {} } });
        spark.spriteAnimator.on('clipEnded', () => spark.destroy());
        world.find('a').destroy();
      }); 0)");
    h.step_frames(3);
    CHECK(ev(h, "world.find('a') === null").get<bool>());
    ev(h, "world.emit('clipEnded', { id: 'spark' }); 0");
    h.step_frames(3);
    CHECK(ev(h, "world.find('spark') === null").get<bool>());
    CHECK(heard(h) == kAllOfA);
    respawn_fx(h);
    CHECK(heard(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: what send() registers is the receiver's, not the caller's") {
    TestHost h("entity_listeners_send");
    load_watchers(h);
    ev(h, "world.find('fx').add('Script', { path: 'scripts/enemy.js' }); 0");
    h.step_frames(1);
    const std::string hurt = "a:anim,hurt,a:sprite,a:text,a:char,a:video,a:music";
    SUBCASE("the caller dies at once") {
        ev(h, "B.a.after(0, () => { world.find('fx').send('hurt'); world.find('a').destroy(); }); 0");
        h.step_frames(3);
        CHECK(heard(h) == hurt);
        remove_script(h, "fx");
        CHECK(heard(h) == kAllOfA);
    }
    SUBCASE("the caller is itself again afterwards, when the method threw too") {
        ev(h, R"(B.a.after(0, () => {
            const fx = world.find('fx');
            fx.send('hurt');
            try { fx.send('boom'); } catch (e) { globalThis.CAUGHT = e.message; }
            world.find('a').add('Video');
            world.find('a').video.on('ended', () => LOG.push('own'));
          }); 0)");
        h.step_frames(3);
        CHECK(ev(h, "CAUGHT").get<std::string>() == "boom");
        CHECK(heard(h, "a") == "own");
        remove_script(h, "a");
        CHECK(heard(h, "a") == "");
        CHECK(heard(h) == hurt);
    }
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: what entity.behaviour.method() registers outlives the caller and stays with the entity") {
    TestHost h("entity_listeners_behaviour_call");
    load_watchers(h);
    ev(h, "world.find('fx').add('Script', { path: 'scripts/enemy.js' }); 0");
    h.step_frames(1);
    ev(h, "B.a.after(0, () => { world.find('fx').behaviour.hurt(); world.find('a').destroy(); }); 0");
    h.step_frames(3);
    const std::string hurt = "a:anim,hurt,a:sprite,a:text,a:char,a:video,a:music";
    CHECK(heard(h) == hurt);
    remove_script(h, "fx");  // the caller was running, so the listener is the entity's alone
    CHECK(heard(h) == hurt);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: registered from a behaviour's callbacks on its own entity, they are that behaviour's") {
    TestHost h("entity_listeners_callbacks");
    load_watchers(h, true);
    ev(h, R"(const fx = world.find('fx');
      B.fx.after(0, () => fx.video.on('ended', () => LOG.push('timer')));
      B.fx.on('go', () => fx.video.on('ended', () => LOG.push('listener')));
      B.fx.tween(fx, { position: [1, 0, 0] }, { duration: 0.01, onComplete: () => fx.video.on('ended', () => LOG.push('tween')) });
      world.emit('go');
      0)");
    h.step_frames(3);
    const std::string all = heard(h);
    CHECK(all.find("timer") != std::string::npos);
    CHECK(all.find("listener") != std::string::npos);
    CHECK(all.find("tween") != std::string::npos);
    remove_script(h, "fx");
    CHECK(heard(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: what onDisable and onDestroy set up stays, on the behaviour's own entity too") {
    TestHost h("entity_listeners_ondestroy");
    load_watchers(h, true);
    ev(h, R"(const fx = world.find('fx');
      B.fx.hurt = () => fx.video.on('ended', () => LOG.push('sent'));
      B.fx.onDisable = () => fx.video.on('ended', () => LOG.push('disable'));
      B.fx.onDestroy = () => {
        fx.video.on('ended', () => LOG.push('destroy'));
        fx.send('hurt');
      };
      0)");
    remove_script(h, "fx");
    CHECK(heard(h) == "disable,destroy,sent");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: a helper `new` inside onStart is refused and leaves the behaviour running as itself") {
    TestHost h("entity_listeners_helper");
    load_watchers(h);
    ev(h, "world.find('fx').add('Script', { path: 'scripts/helper.js' }); 0");
    h.step_frames(2);
    CHECK(ev(h, "REFUSED").get<std::string>().find("do not call `new`") != std::string::npos);
    CHECK(heard(h).find("maker") != std::string::npos);
    remove_script(h, "fx");
    CHECK(heard(h) == kAllOfA);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("entity events: after an await nothing says who registers, so the listener lives with the entity only") {
    TestHost h("entity_listeners_await");
    load_watchers(h);
    ev(h, "world.find('fx').add('Script', { path: 'scripts/late.js' }); 0");
    h.step_frames(4);
    const std::string late = "a:anim,a:sprite,a:text,a:char,a:video,fx:late,a:music";
    CHECK(heard(h) == late);
    remove_script(h, "fx");  // its own entity included
    CHECK(heard(h) == late);
    respawn_fx(h);
    CHECK(heard(h) == "");
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("ui.on with an Entity target ends with that entity; with an id it hears whoever has the id") {
    TestHost h("ui_on_entity");
    load_watchers(h, true);
    auto ui = [&](const std::string& type, const std::string& reason) {
        ev(h, "globalThis.LOG = []; world.emit('ui." + type + "', { id: 'fx', reason: '" + reason + "' }); 0");
        h.step_frames(2);
        return ev(h, "LOG.join(',')").get<std::string>();
    };
    ev(h, R"(const fx = world.find('fx');
      ui.on('click', fx, () => LOG.push('entity'));
      ui.on('click', 'fx', () => LOG.push('id'));
      ui.on('dragCancel', fx, () => LOG.push('entity'));
      B.fx.after(0, () => ui.on('click', fx, () => LOG.push('own')));
      0)");
    h.step_frames(2);
    CHECK(ui("click", "") == "entity,id,own");
    remove_script(h, "fx");
    CHECK(ui("click", "") == "entity,id");
    ev(h, "globalThis.OLD = world.find('fx'); OLD.destroy(); 0");
    h.step_frames(2);
    CHECK(ui("click", "") == "id");
    CHECK(ui("dragCancel", "gone") == "entity");  // the widget's own drag ending because it was destroyed
    ev(h, "world.spawn({ id: 'fx' }); ui.on('click', OLD, () => LOG.push('dead')); 0");
    h.step_frames(1);
    CHECK(ui("click", "") == "id");
    CHECK(ui("dragCancel", "cancel") == "");
    CHECK(ui("dragCancel", "gone") == "");  // the old widget had its last one
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("ui.on dragCancel registered by the dragged widget's own behaviour") {
    TestHost h("ui_on_own_drag_cancel");
    load_watchers(h, true);
    auto cancel = [&](const std::string& reason) {
        ev(h, "globalThis.LOG = []; world.emit('ui.dragCancel', { id: 'fx', reason: '" + reason + "' }); 0");
        h.step_frames(2);
        return ev(h, "LOG.join(',')").get<std::string>();
    };
    ev(h, "B.fx.after(0, () => ui.on('dragCancel', world.find('fx'), () => LOG.push('own'))); 0");
    h.step_frames(2);
    CHECK(cancel("rejected") == "own");
    SUBCASE("hears the end of the drag that the widget's destruction caused, once") {
        ev(h, "world.find('fx').destroy(); 0");
        h.step_frames(2);
        CHECK(cancel("gone") == "own");
        CHECK(cancel("gone") == "");
    }
    SUBCASE("ends with the behaviour while the widget lives") {
        remove_script(h, "fx");
        CHECK(cancel("rejected") == "");
        CHECK(cancel("gone") == "");
    }
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("this.tween: ends with its behaviour (Script removed, hot reload), like this.after") {
    TestHost h("tween_owner");
    load_watchers(h);
    auto x = [&] { return ev(h, "world.find('fx').position[0]").get<double>(); };
    SUBCASE("Script removed") {
        ev(h, "B.a.tween(world.find('fx'), { position: [10, 0, 0] }, { duration: 1 }).next(world.find('fx'), { "
              "position: [20, 0, 0] }); 0");
        h.step_frames(10);
        ev(h, "world.find('a').remove('Script'); 0");
        h.step_frames(1);
    }
    SUBCASE("hot reload") {
        ev(h, "B.a.tween(world.find('fx'), { position: [10, 0, 0] }, { duration: 1 }).next(world.find('fx'), { "
              "position: [20, 0, 0] }); 0");
        h.step_frames(10);
        h.scripts.reload_module("scripts/watcher.js");
        h.step_frames(1);
    }
    const double stopped = x();
    CHECK(stopped > 0.0);
    CHECK(stopped < 10.0);
    h.step_frames(150);
    CHECK(x() == stopped);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("an ended behaviour: after, every, tween, wait and on do nothing, and the log says so once") {
    TestHost h("ended_behaviour");
    load_watchers(h);
    ev(h, "globalThis.OLD = B.a; world.find('a').remove('Script'); 0");
    h.step_frames(1);
    clear_recent_logs();
    ev(h, R"(globalThis.LOG = [];
      const t = OLD.after(0, () => LOG.push('after'));
      OLD.every(0, () => LOG.push('every'));
      OLD.on('x', () => LOG.push('on'));
      OLD.wait(0).then(() => LOG.push('wait'));
      const w = OLD.tween(world.find('fx'), { position: [5, 0, 0] }, { duration: 0.01 });
      w.next(world.find('fx'), { position: [7, 0, 0] });
      globalThis.ACTIVE = [t.active, w.active];
      t.cancel(); w.cancel();
      world.emit('x');
      0)");
    h.step_frames(10);
    CHECK(ev(h, "LOG.join(',')").get<std::string>() == "");
    CHECK(ev(h, "ACTIVE.join(',')").get<std::string>() == "false,false");
    CHECK(ev(h, "world.find('fx').position[0]").get<double>() == 0.0);
    CHECK(warnings_about_ended() == 1);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("an ended behaviour: a scene load ends it too") {
    TestHost h("ended_by_scene_load");
    load_watchers(h);
    ev(h, "globalThis.OLD = B.a; 0");
    CHECK(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(2);
    ev(h, "globalThis.LOG = []; OLD.after(0, () => LOG.push('old')); OLD.on('video.ended', () => LOG.push('old')); 0");
    h.step_frames(2);
    CHECK(ev(h, "LOG.join(',')").get<std::string>() == "");
    CHECK(heard(h) == kAllOfA);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("timers and tweens: dropping one owner keeps the firing order of the others") {
    TestHost h("timer_order");
    load(h);
    ev(h, R"(globalThis.LOG = [];
      const at = (who, n) => B[who].after(0.1, () => LOG.push(who + n));
      at('a', 1); at('b', 1); at('c', 1); at('a', 2); at('b', 2);
      B.c.after(0.05, () => LOG.push('early'));
      ['a', 'b', 'c', 'a'].forEach((who, i) => B[who].tween(world.spawn({ id: 'probe' + i }), { position: [1, 0, 0] },
        { duration: 0.2, onComplete: () => LOG.push('t:' + who) }));
      world.find('b').destroy();
      0)");
    h.step_frames(20);
    CHECK(ev(h, "LOG.join(',')").get<std::string>() == "early,a1,c1,a2,t:a,t:c,t:a");
    CHECK(h.scripts.errors().empty());
}
