// fa/script/snapshot.h: the script heap captured and put back in place goes on the same.
#include <doctest.h>

#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <map>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "../src/script_arena.h"
#include "fa/scene/components.h"
#include "fa/script/snapshot.h"
#include "test_host.h"

using namespace fa;
using fa::test::TestHost;

namespace {
std::string run(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r.value().is_string() ? r.value().get<std::string>() : r.value().dump();
}

std::size_t differing_bytes(const std::vector<std::uint8_t>& a, const std::vector<std::uint8_t>& b) {
    std::size_t n = a.size() > b.size() ? a.size() - b.size() : b.size() - a.size();
    for (std::size_t i = 0; i < std::min(a.size(), b.size()); ++i) n += a[i] != b[i];
    return n;
}

Entity scripted(TestHost& h, const std::string& name, const std::string& path) {
    Entity e = h.w.create(name);
    h.w.add<Script>(e).path = path;
    return e;
}

void capture(TestHost& h, ScriptImage& image) {
    auto r = ScriptSnapshotAccess::capture(h.scripts, image);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
}
void restore(TestHost& h, const ScriptImage& image) {
    auto r = ScriptSnapshotAccess::restore(h.scripts, image);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    CHECK(std::string(ScriptSnapshotAccess::check_arena(h.scripts)).empty());
}
}  // namespace

TEST_CASE("snapshot arena: the allocator keeps its blocks, its limits and repeats itself after a restore") {
    auto arena = ScriptArena::create(64u << 20);
    REQUIRE(arena);
    std::uint64_t state = 12345;
    auto next = [&state](std::uint64_t n) {
        state = state * 6364136223846793005ULL + 1442695040888963407ULL;
        return (state >> 33) % n;
    };
    struct Live {
        std::uint8_t* p;
        std::size_t size;
        std::uint8_t tag;
    };
    std::vector<Live> live;
    auto sound = [&](const Live& l) {
        for (std::size_t i = 0; i < l.size; ++i)
            if (l.p[i] != l.tag) return false;
        return true;
    };
    auto churn = [&](int rounds, std::vector<const void*>* log) {
        for (int i = 0; i < rounds; ++i) {
            const std::uint64_t op = next(10);
            const std::size_t size = next(20) == 0 ? 1 + next(200000) : 1 + next(700);
            const auto tag = static_cast<std::uint8_t>(1 + next(250));
            if (op < 4 || live.empty()) {
                auto* p = static_cast<std::uint8_t*>(arena->allocate(size));
                REQUIRE(p);
                REQUIRE(reinterpret_cast<std::uintptr_t>(p) % 16 == 0);
                REQUIRE(ScriptArena::usable_size(p) >= size);
                std::memset(p, tag, size);
                live.push_back({p, size, tag});
            } else {
                const std::size_t at = next(live.size());
                REQUIRE(sound(live[at]));
                if (op < 7) {
                    arena->free(live[at].p);
                    live[at] = live.back();
                    live.pop_back();
                } else {
                    auto* p = static_cast<std::uint8_t*>(arena->reallocate(live[at].p, size));
                    REQUIRE(p);
                    live[at].p = p;
                    live[at].size = std::min(live[at].size, size);
                    REQUIRE(sound(live[at]));
                    std::memset(p, tag, size);
                    live[at] = {p, size, tag};
                }
            }
            if (log && !live.empty()) log->push_back(live.back().p);
            if (i % 500 == 0) REQUIRE(std::string(arena->check()).empty());
        }
    };
    churn(6000, nullptr);
    std::vector<std::uint8_t> image;
    arena->capture(image);
    const std::vector<Live> liveThen = live;
    const std::uint64_t stateThen = state;
    std::vector<const void*> first, second;
    churn(4000, &first);
    REQUIRE(arena->restore(image));
    live = liveThen;
    state = stateThen;
    for (const Live& l : live) REQUIRE(sound(l));
    churn(4000, &second);
    CHECK(first == second);  // the same addresses from the same requests
    for (const Live& l : live) arena->free(l.p);
    CHECK(std::string(arena->check()).empty());
    CHECK(arena->used() < 32u << 10);  // everything coalesced and the top came back down
    CHECK(arena->allocate(1u << 30) == nullptr);
    CHECK(std::string(arena->check()).empty());
}

TEST_CASE("snapshot: the language state goes on the same after a restore") {
    TestHost h("snap_lang");
    h.scripts.set_snapshots(true);
    REQUIRE(h.start());
    REQUIRE(ScriptSnapshotAccess::available(h.scripts));
    run(h, R"JS(
        globalThis.log = [];
        const makeCounter = () => { let n = 0; return () => ++n; };
        globalThis.c = makeCounter();
        globalThis.gen = (function*() { let i = 0; while (true) { const x = yield i; i += (x ?? 1); } })();
        gen.next();
        globalThis.resolvers = [];
        const sleep = () => new Promise((r) => resolvers.push(r));
        globalThis.task = (async () => { for (let i = 0; ; i++) { await sleep(); log.push("a" + i + ":" + c()); } })();
        globalThis.settled = Promise.resolve(41);
        globalThis.never = new Promise(() => {});
        globalThis.wm = new WeakMap(); globalThis.keyA = { k: 1 }; wm.set(keyA, "A");
        globalThis.dropped = { big: "x".repeat(1000) }; dropped.self = dropped;  // only a collection frees it
        globalThis.wr = new WeakRef(dropped);
        globalThis.fin = [];
        globalThis.reg = new FinalizationRegistry((v) => fin.push(v));
        globalThis.map = new Map([["z", 1], ["a", 2], ["m", 3]]);
        globalThis.ta = new Float64Array(64);
        globalThis.re = /o+/g; globalThis.hay = "foo boo zoooo loo ";
        globalThis.d = new Date(2020, 0, 1);
        globalThis.late = null;
        globalThis.step = (i) => {
            const out = [i, c(), gen.next(i % 3).value];
            const r = resolvers.shift(); if (r) r("v");
            const m = re.exec(hay); out.push(m ? m.index : -1, re.lastIndex);
            map.set("k" + i, i); if (i % 2) map.delete("a"); else map.set("a", i);
            out.push([...map.keys()].slice(-4).join(","));
            ta[i % 64] += Math.sin(i); out.push(ta.reduce((a, b) => a + b, 0).toFixed(12));
            out.push(Math.random(), Math.random());
            d.setTime(d.getTime() + 1000); out.push(d.toISOString());
            if (i === 7) { reg.register(dropped, "gone" + i); dropped = null; }
            out.push(wr.deref() ? 1 : 0, fin.join(","), wm.get(keyA));
            try { if (i % 4 === 0) throw new TypeError("t" + i); }
            catch (e) { out.push(e.message, e.stack.split("\n").length); }
            settled.then((v) => log.push("s" + v));
            out.push(log.splice(0).join(";"));
            // objects made after the capture: new shapes, atoms, strings and arrays
            if (i === 9) late = Array.from({ length: 2000 }, (_, k) => ({ ["p" + k]: k, name: "late" + k }));
            if (i === 15) late = null;
            out.push(late ? late.length + Object.keys(late[123])[0] : "-");
            return JSON.stringify(out);
        };
        for (let i = 0; i < 5; i++) step(i);
    )JS");

    // Math.random draws from world.rng(): the World's part, taken back by hand here.
    Rng rngThen;
    auto back_to = [&](const ScriptImage& img, const Rng& rng) {
        restore(h, img);
        h.w.rng() = rng;
    };
    auto steps = [&](int from, int to, int gcAt) {
        std::vector<std::string> trace;
        for (int i = from; i < to; ++i) {
            if (i == gcAt) ScriptSnapshotAccess::run_gc(h.scripts);
            trace.push_back(run(h, "step(" + std::to_string(i) + ")"));
        }
        return trace;
    };

    ScriptSnapshotAccess::run_gc(h.scripts);  // a collection before the capture
    ScriptImage image;
    capture(h, image);
    rngThen = h.w.rng();
    const auto first = steps(5, 30, 12);
    ScriptImage afterFirst;
    capture(h, afterFirst);
    const Rng rngAfterFirst = h.w.rng();
    CHECK(first[6] != first[7]);
    CHECK(first[20].find("gone7") != std::string::npos);  // the collection reached the finalization registry

    back_to(image, rngThen);
    ScriptImage back;
    capture(h, back);  // a capture right after a restore is the same image
    CHECK(differing_bytes(ScriptSnapshotAccess::heap(image), ScriptSnapshotAccess::heap(back)) == 0);
    const auto second = steps(5, 30, 12);
    for (std::size_t i = 0; i < first.size(); ++i) {
        CAPTURE(i);
        REQUIRE(second[i] == first[i]);
    }
    ScriptImage afterSecond;
    capture(h, afterSecond);
    MESSAGE("heap bytes that differ between the two runs: "
            << differing_bytes(ScriptSnapshotAccess::heap(afterFirst), ScriptSnapshotAccess::heap(afterSecond))
            << " of " << ScriptSnapshotAccess::heap(afterFirst).size());

    back_to(back, rngThen);  // the image captured after a restore, and twice to the same one
    CHECK(steps(5, 30, 12) == first);
    back_to(image, rngThen);
    ScriptSnapshotAccess::run_gc(h.scripts);  // a collection right after a restore
    CHECK(steps(5, 30, 12) == first);
    back_to(afterFirst, rngAfterFirst);
    const auto onwards = steps(30, 40, -1);
    back_to(afterFirst, rngAfterFirst);
    CHECK(steps(30, 40, -1) == onwards);
}

TEST_CASE("snapshot: behaviours, tweens, wait(), timers, listeners and modules loaded after the capture") {
    TestHost h("snap_game");
    h.scripts.set_snapshots(true);
    h.file("scripts/mover.js", R"JS(
        import { Behaviour, world } from "factoria";
        export default class Mover extends Behaviour {
            onStart() {
                this.n = 0; this.ticks = 0; this.heard = []; this.pos = { x: 0 }; this.tag = this.entity.name;
                this.tween(this.pos, { x: 100 }, { duration: 1.5, ease: "quadInOut", repeat: Infinity, yoyo: true });
                this.every(0.11, () => { this.n++; world.emit("ping", this.tag + this.n); });
                this.on("ping", (v) => this.heard.push(v));
                this.chain();
            }
            async chain() { for (let i = 0; ; i++) { await this.wait(0.07); globalThis.log.push(this.tag + "w" + i); } }
            onUpdate(dt) { this.ticks++; }
            onLateUpdate() {
                globalThis.probes[this.tag] =
                    [this.n, this.ticks, this.pos.x, this.sum, this.heard.length, this.heard.slice(-2)];
            }
            onFixedUpdate(dt) { this.sum = (this.sum ?? 0) + dt * this.pos.x; }
        }
    )JS");
    h.file("scripts/late.js", R"JS(
        import { Behaviour } from "factoria";
        globalThis.lateLoads = (globalThis.lateLoads ?? 0) + 1;
        let calls = 0;
        export default class Late extends Behaviour {
            onUpdate() { globalThis.log.push("late" + lateLoads + ":" + (++calls)); }
        }
    )JS");
    REQUIRE(h.start());
    run(h, "globalThis.log = []; globalThis.probes = {}");
    for (const char* name : {"a", "b", "c"}) scripted(h, name, "scripts/mover.js");
    h.scripts.on_scene_loaded();
    h.step_frames(20);

    const std::string read = "JSON.stringify([log.splice(0), globalThis.lateLoads ?? 0, probes])";
    ScriptImage image;
    capture(h, image);
    const WorldEvents queued = h.w.events();  // what timers emitted and no frame has delivered yet: the World's part
    auto play = [&] {
        h.w.events() = queued;
        std::vector<std::string> trace;
        Entity spawned = kNullEntity;
        for (int i = 0; i < 60; ++i) {
            if (i == 20) spawned = scripted(h, "late", "scripts/late.js");
            if (i == 30) ScriptSnapshotAccess::run_gc(h.scripts);
            h.step_frames(1);
            if (i % 5 == 4) trace.push_back(run(h, read));
        }
        h.w.destroy(spawned);  // the World is another package's: the test takes back what it added
        h.w.flush();
        return trace;
    };
    const auto first = play();
    CHECK(first.back().find("late1:") != std::string::npos);  // the module loaded after the capture, once
    CHECK(first.front() != first.back());
    restore(h, image);
    const auto second = play();
    CHECK(second == first);
    restore(h, image);
    CHECK(play() == first);
}

TEST_CASE("snapshot: nav grids and flow fields come back, also the ones collected since") {
    TestHost h("snap_nav");
    h.scripts.set_snapshots(true);
    REQUIRE(h.start());
    run(h, R"JS(
        globalThis.grid = nav.createGrid({ width: 16, height: 16 });
        globalThis.field = nav.flowField(grid, [{ col: 15, row: 15 }]);
        globalThis.probe = () => JSON.stringify([field.distance(0, 0), grid.getCost(3, 3), field.pathFrom(0, 0).length]);
    )JS");
    const std::string before = run(h, "probe()");
    ScriptImage image;
    capture(h, image);
    auto change = [&] {
        return run(h, R"JS(
            for (let r = 0; r < 16; r++) grid.setCost(8, r, 5);
            const changed = probe();
            globalThis.grid = null; globalThis.field = null;  // both objects are freed: their finalizers run
            for (let i = 0; i < 50; i++) nav.createGrid({ width: 8, height: 8 });
            changed;
        )JS");
    };
    const std::string first = change();
    CHECK(first != before);
    for (int i = 0; i < 3; ++i) {
        restore(h, image);
        CHECK(run(h, "probe()") == before);
        CHECK(change() == first);
    }
    restore(h, image);
}

TEST_CASE("snapshot: what an image refuses, and an answer that arrived after the capture is handed again") {
    TestHost h("snap_refuse", Json::parse(R"({"platform":{"stats":[{"id":"kills"}]}})"));
    h.scripts.set_snapshots(true);
    h.file("scripts/util.js", "export const one = 1;\n");
    auto delayed = std::make_unique<FakeBackend>();
    delayed->set_delay_frames(2);  // answered by a later frame, as a real store does
    h.platformServices.set_backend(std::move(delayed), "the test host uses a slow fake");
    REQUIRE(h.start());
    ScriptImage image;
    CHECK(image.empty());
    CHECK_FALSE(ScriptSnapshotAccess::restore(h.scripts, image).ok());  // nothing captured into it
    run(h, R"JS(
        globalThis.got = "waiting";
        platform.stats.get("kills").then((v) => { got = "answered " + v; }, (e) => { got = "failed"; });
    )JS");
    CHECK(run(h, "got") == "waiting");
    capture(h, image);
    CHECK(image.bytes() > 100000);
    h.step_frames(5);
    CHECK(run(h, "got") == "answered 0");
    for (int round = 0; round < 2; ++round) {
        restore(h, image);
        CHECK(run(h, "got") == "waiting");
        h.step_frames(5);
        CHECK(run(h, "got") == "answered 0");  // the promise settles again, from the record
    }

    run(h, "globalThis.u = 0; import('./scripts/util.js').then((m) => { u = m.one; });");  // before other hosts
    TestHost other("snap_other");
    other.scripts.set_snapshots(true);
    REQUIRE(other.start());
    CHECK_FALSE(ScriptSnapshotAccess::restore(other.scripts, image).ok());
    TestHost plain("snap_plain");
    REQUIRE(plain.start());
    if (!ScriptSnapshotAccess::available(plain.scripts))  // the web, phones and ASan: only when asked
        CHECK_FALSE(ScriptSnapshotAccess::capture(plain.scripts, image).ok());

    capture(h, image);
    h.scripts.reload_module("scripts/util.js");
    const auto refused = ScriptSnapshotAccess::restore(h.scripts, image);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().to_string().find("reloaded since the capture") != std::string::npos);
    CHECK(refused.error().to_string().find("capture again") != std::string::npos);
    capture(h, image);
    restore(h, image);
}

namespace {
void spawn(TestHost& h, const std::string& body) {
    h.file("scripts/outside.js", "import { Behaviour, platform, storage, websocket, render } from \"factoria\";\n"
                                 "export default class Outside extends Behaviour {\n"
                                 "  onFixedUpdate() { globalThis.tick++; const tick = globalThis.tick; " +
                                     body + " }\n}\n");
    REQUIRE(h.start());
    run(h, "globalThis.tick = 0; globalThis.log = []; globalThis.fire = true");
    scripted(h, "outside", "scripts/outside.js");
    h.scripts.on_scene_loaded();
}
std::string logged(TestHost& h) { return run(h, "JSON.stringify(log)"); }
}  // namespace

TEST_CASE("snapshot: a background load's progress comes again, and the load is not started twice") {
    struct LoadingHost : TestHost {
        using TestHost::TestHost;
        int started = 0;
        Result<int> background_load_start(int, const std::vector<std::string>&, const Json*) override {
            return ++started;
        }
    } h("snap_loads");
    h.scripts.set_snapshots(true);
    h.file("scripts/loader.js",
           "import { Behaviour, assets } from \"factoria\";\n"
           "export default class Loader extends Behaviour {\n"
           "  onFixedUpdate() {\n"
           "    if (++globalThis.tick !== 3) return;\n"
           "    assets.preload([\"a.bin\"]).promise.then((r) => log.push(`loaded ${r.bytes} at ${globalThis.tick}`));\n"
           "  }\n}\n");
    REQUIRE(h.start());
    run(h, "globalThis.tick = 0; globalThis.log = []");
    scripted(h, "loader", "scripts/loader.js");
    h.scripts.on_scene_loaded();
    const Json done = Json::parse(R"([{"id":1,"done":1,"total":1,"bytes":10,"finished":true}])");

    ScriptImage before, pending;
    capture(h, before);  // the load is not asked for yet
    h.step_frames(4);
    capture(h, pending);  // asked for, not finished
    h.scripts.deliver_background_loads(done);
    h.step_frames(4);
    const std::string first = logged(h);
    CHECK(first == R"(["loaded 10 at 4"])");
    for (const ScriptImage* image : {&pending, &before}) {
        restore(h, *image);
        CHECK(logged(h) == "[]");
        h.step_frames(8);  // nothing is delivered by the host this time
        CHECK(logged(h) == first);
        CHECK(h.started == 1);
    }
}

TEST_CASE("snapshot: refused around an async scene load, whose switch a replay would not repeat") {
    struct LoadingHost : TestHost {
        using TestHost::TestHost;
        int started = 0;
        Result<int> background_load_start(int, const std::vector<std::string>&, const Json*) override {
            return ++started;
        }
    } h("snap_scene_load");
    h.scripts.set_snapshots(true);
    h.file("scenes/next.scene.json", R"({"entities":[]})");
    REQUIRE(h.start());
    ScriptImage before, after;
    capture(h, before);
    restore(h, before);
    run(h, "globalThis.load = scene.load('scenes/next.scene.json', null, { async: true }); load.promise.catch(() => "
           "{}); 0");
    REQUIRE(h.started == 1);
    const auto reading = ScriptSnapshotAccess::capture(h.scripts, after);
    REQUIRE_FALSE(reading.ok());
    CHECK(reading.error().message.find("async: true") != std::string::npos);
    CHECK(after.empty());
    CHECK_FALSE(ScriptSnapshotAccess::issues(h.scripts).empty());
    const auto older = ScriptSnapshotAccess::restore(h.scripts, before);
    REQUIRE_FALSE(older.ok());
    CHECK(older.error().message.find("async: true") != std::string::npos);
    CHECK(run(h, "typeof load") == "object");  // nothing went back

    h.scripts.deliver_background_loads(Json::parse(R"([{"id":1,"done":1,"total":1,"bytes":10,"finished":true}])"));
    capture(h, after);
    restore(h, after);
    CHECK_FALSE(ScriptSnapshotAccess::restore(h.scripts, before).ok());

    run(h, "globalThis.load = scene.load('scenes/next.scene.json', null, { async: true }); load.cancel(); 0");
    capture(h, after);  // a cancelled one is not waited for
}

TEST_CASE("snapshot: a request made again by a replay is not sent twice; one it does not make is dropped") {
    TestHost h("snap_requests", Json::parse(R"({"platform":{"stats":[{"id":"kills"}]}})"));
    h.scripts.set_snapshots(true);
    h.use_store_like_platform_backend();
    spawn(h, R"JS(
        if (fire && tick === 3) platform.stats.get("kills").then(() => log.push("got at " + tick + "/" + globalThis.tick),
                                                                 () => log.push("failed"));
    )JS");
    ScriptImage image;
    capture(h, image);
    h.step_frames(10);
    const std::string first = logged(h);
    CHECK(first == R"(["got at 3/3"])");
    CHECK(h.storeLikeBackend->requests == 1);
    restore(h, image);
    h.step_frames(10);
    CHECK(logged(h) == first);
    CHECK(h.storeLikeBackend->requests == 1);  // the replay was told the same id and its answer

    restore(h, image);
    run(h, "globalThis.fire = false");  // this time the game does not ask
    h.step_frames(12);
    CHECK(logged(h) == "[]");
    CHECK(h.storeLikeBackend->requests == 1);
    // ...and a game that asks later is answered normally.
    run(h, "platform.stats.get('kills').then(() => log.push('new'))");
    h.step_frames(3);
    CHECK(logged(h) == R"(["new"])");
    CHECK(h.storeLikeBackend->requests == 2);
}

TEST_CASE("snapshot: storage reads and writes are replayed, not performed again") {
    TestHost h("snap_storage");
    h.scripts.set_snapshots(true);
    spawn(h, R"JS(
        if (tick === 2) { const n = storage.get("n", 0); log.push("read " + n); storage.set("n", n + 1); }
        if (tick === 4) storage.setAsync("m", tick).then(() => log.push("written after " + globalThis.tick));
    )JS");
    ScriptImage image;
    capture(h, image);
    h.step_frames(4);
    // The write runs on a worker thread: the step that hears of it is the machine's to choose, and the record keeps it.
    int frames = 4;
    while (logged(h).find("written after") == std::string::npos && frames < 5000) {
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        h.step_frames(1);
        ++frames;
    }
    const std::string first = logged(h);
    CHECK(first.find("read 0") != std::string::npos);
    REQUIRE(first.find("written after") != std::string::npos);
    restore(h, image);
    h.step_frames(frames);  // no waiting: the record hands the answer over at the same step
    CHECK(logged(h) == first);
    CHECK(run(h, "storage.get('n')") == "1");  // written once
}

TEST_CASE("snapshot: web socket events come again, and nothing is sent or opened a second time") {
    TestHost h("snap_socket", Json::parse(R"({"network":{"hosts":["game.example.com"]}})"));
    h.scripts.set_snapshots(true);
    spawn(h, R"JS(
        if (tick === 1) {
            globalThis.before = websocket.connect("wss://game.example.com/a");
            before.on("message", (m) => { log.push("a:" + m.data + "@" + globalThis.tick); before.send("ack " + m.data); });
        }
        if (tick === 5) {
            const after = websocket.connect("wss://game.example.com/b");
            after.on("open", () => after.send("hello"));
            after.on("message", (m) => log.push("b:" + m.data + "@" + globalThis.tick));
        }
    )JS");
    h.step_frames(3);
    REQUIRE(h.websockets.peer_count() == 1);
    ScriptImage image;
    capture(h, image);
    h.websockets.peer(0)->send_text("one");
    h.step_frames(4);
    REQUIRE(h.websockets.peer_count() == 2);
    h.websockets.peer(1)->send_text("two");
    h.step_frames(3);
    const std::string first = logged(h);
    CHECK(first.find("a:one@") != std::string::npos);
    CHECK(first.find("b:two@") != std::string::npos);
    const std::size_t sentA = h.websockets.peer(0)->received.size(), sentB = h.websockets.peer(1)->received.size();
    CHECK(sentA == 1);
    CHECK(sentB == 1);
    restore(h, image);
    h.step_frames(7);
    CHECK(logged(h) == first);
    CHECK(h.websockets.peer_count() == 2);
    CHECK(h.websockets.peer(0)->received.size() == sentA);
    CHECK(h.websockets.peer(1)->received.size() == sentB);
    // Past the replay both connections are live again.
    h.websockets.peer(1)->send_text("three");
    h.step_frames(2);
    CHECK(logged(h).find("b:three@") != std::string::npos);

    // A scene change drops the connections with no event: the scripts of the image would wait for ever on theirs.
    ScriptImage open;
    capture(h, open);
    h.scripts.on_scene_loaded();
    const auto refused = ScriptSnapshotAccess::restore(h.scripts, open);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("WebSocket") != std::string::npos);
}

TEST_CASE("snapshot: the record is bounded; an image whose record was dropped is refused with what to do") {
    TestHost h("snap_bounds");
    h.scripts.set_snapshots(true);
    spawn(h, R"JS( storage.get("n", 0); )JS");
    ScriptImage old;
    capture(h, old);
    ScriptSnapshotAccess::set_record_limits(h.scripts, 1u << 20, 8);
    h.step_frames(30);
    CHECK(ScriptSnapshotAccess::record_bytes(h.scripts) < 4096);
    const auto refused = ScriptSnapshotAccess::restore(h.scripts, old);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().to_string().find("forget_before") != std::string::npos);
    CHECK(run(h, "tick") == "30");  // nothing changed
    ScriptImage recent;
    capture(h, recent);
    h.step_frames(3);
    ScriptSnapshotAccess::forget_before(h.scripts, recent);
    restore(h, recent);
    CHECK(run(h, "tick") == "30");
}

TEST_CASE("snapshot: run-time textures made after the capture go, and are made again under the same ids") {
    TestHost h("snap_textures");
    h.scripts.set_snapshots(true);
    REQUIRE(h.start());
    const char* make = "render.textureFromPNG('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+"
                       "M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==')";
    run(h, std::string("globalThis.a = ") + make);
    ScriptImage image;
    capture(h, image);
    const std::string made = run(h, std::string("globalThis.b = ") + make + "; b.id");
    for (int i = 0; i < 3; ++i) {
        restore(h, image);
        CHECK(run(h, "typeof b") == "undefined");
        CHECK(run(h, std::string("globalThis.b = ") + make + "; b.id") == made);  // and the limit is not used up
        CHECK(run(h, "a.toPNG().length > 0") == "true");
    }
}

TEST_CASE("snapshot: a restore keeps the app's own pause as it is now") {
    TestHost h("snap_suspend");
    h.scripts.set_snapshots(true);
    REQUIRE(h.start());
    ScriptImage playing, away;
    capture(h, playing);
    h.scripts.app_event(ScriptSystem::AppLifecycle::Suspend);
    CHECK(run(h, "time.scale") == "0");
    capture(h, away);
    restore(h, playing);  // still in the background: paused
    CHECK(run(h, "time.scale") == "0");
    h.scripts.app_event(ScriptSystem::AppLifecycle::Resume);
    CHECK(run(h, "time.scale") == "1");
    restore(h, away);  // back in front: the pause of the background does not come back
    CHECK(run(h, "time.scale") == "1");
}

TEST_CASE("snapshot: a generation running refuses a capture, and one started after it is dropped") {
    TestHost h("snap_generate");
    h.scripts.set_snapshots(true);
    int nextJob = 40;
    const Json anyObject =
        Json::object({{"type", "object"}, {"properties", Json::object()}, {"additionalProperties", true}});
    h.cmds.add({"tilemap.generate_start", "builtin", "", anyObject, false, "scene"}, [&](const Json&) {
        return Json::object({{"job", ++nextJob}, {"width", 4}, {"height", 4}, {"seed", 1}});
    });
    h.cmds.add({"tilemap.generate_step", "builtin", "", anyObject, false, "scene"}, [](const Json&) {
        return Json::object({{"done", false}, {"progress", 0.0}, {"attempts", 1}, {"work", 0}});
    });
    h.cmds.add({"tilemap.generate_cancel", "builtin", "", anyObject, false, "scene"},
               [](const Json&) { return Json::object({{"cancelled", true}}); });
    for (const char* name : {"tilemap.generate_start", "tilemap.generate_step", "tilemap.generate_cancel"})
        REQUIRE(h.cmds.declare_capabilities(name, capability_sets::changes_state()));
    REQUIRE(h.start());
    ScriptImage image;
    capture(h, image);
    CHECK(ScriptSnapshotAccess::issues(h.scripts).empty());
    run(h, "tilemap.generate({ sample: ['##', '##'], legend: { '#': 0 }, size: [4, 4], seed: 1 }); 1");
    h.step_frames(2);
    ScriptImage during;
    const auto refused = ScriptSnapshotAccess::capture(h.scripts, during);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().to_string().find("tilemap.generate") != std::string::npos);
    CHECK(ScriptSnapshotAccess::issues(h.scripts).size() == 1);
    CHECK(h.droppedJobs.empty());
    restore(h, image);
    CHECK(h.droppedJobs == std::vector<int>{41});
    CHECK(ScriptSnapshotAccess::issues(h.scripts).empty());
    h.step_frames(2);
}

TEST_CASE("snapshot: the check names each read of the wall clock by module and line") {
    TestHost h("snap_clock");
    h.file("scripts/clock.js", R"JS(// Date.now() in a comment is not code
export const label = "new Date() in a string is not either";
export const a = () => Date.now();
export const b = () => new Date();
export const c = () => [new Date(2020, 0, 1), Date.parse("2020-01-01"), level.Date(), myDate(), updateDate];
export const d = () => performance . now () + globalThis.Date.now();
export const e = () => `at ${Date()}`;
export const f = () => new Date;
)JS");
    REQUIRE(h.start());
    run(h, "globalThis.m = 0; import('./scripts/clock.js').then(() => { m = 1; });");
    REQUIRE(run(h, "m") == "1");
    std::vector<std::string> found;
    for (const ScriptSnapshotIssue& i : ScriptSnapshotAccess::issues(h.scripts)) {
        CHECK(i.file == "scripts/clock.js");
        CHECK_FALSE(i.fix.empty());
        found.push_back(std::to_string(i.line) + " " + i.what.substr(0, i.what.find(" reads")));
    }
    CHECK(found == std::vector<std::string>{"3 Date.now()", "4 new Date()", "6 performance.now()", "6 Date.now()",
                                            "7 Date()", "8 new Date()"});
}

TEST_CASE("snapshot arena: in blocks that grow (the web), the same allocator") {
    auto arena = ScriptArena::create_chunked(64u << 10, 16u << 20);
    REQUIRE(arena);
    CHECK(arena->chunks() == 1);
    CHECK(arena->committed() <= (128u << 10));
    std::vector<std::pair<std::uint8_t*, std::size_t>> live;
    std::uint64_t state = 99;
    auto next = [&state](std::uint64_t n) {
        state = state * 6364136223846793005ULL + 1442695040888963407ULL;
        return (state >> 33) % n;
    };
    auto churn = [&](int rounds, std::vector<const void*>* log) {
        for (int i = 0; i < rounds; ++i) {
            const std::size_t size = next(40) == 0 ? 1 + next(200000) : 1 + next(900);
            if (live.size() < 400 && (next(10) < 5 || live.empty())) {
                auto* p = static_cast<std::uint8_t*>(arena->allocate(size));
                REQUIRE(p);
                REQUIRE(reinterpret_cast<std::uintptr_t>(p) % 16 == 0);
                std::memset(p, 7, size);
                live.push_back({p, size});
            } else {
                const std::size_t at = next(live.size());
                if (next(2) == 0) {
                    arena->free(live[at].first);
                    live[at] = live.back();
                    live.pop_back();
                } else {
                    auto* p = static_cast<std::uint8_t*>(arena->reallocate(live[at].first, size));
                    REQUIRE(p);
                    for (std::size_t k = 0; k < std::min(size, live[at].second); ++k) REQUIRE(p[k] == 7);
                    std::memset(p, 7, size);
                    live[at] = {p, size};
                }
            }
            if (log && !live.empty()) log->push_back(live.back().first);
            if (i % 200 == 0) REQUIRE(std::string(arena->check()).empty());
        }
    };
    churn(3000, nullptr);
    CHECK(arena->chunks() > 3);
    std::vector<std::uint8_t> image;
    arena->capture(image);
    const auto liveThen = live;
    const std::uint64_t stateThen = state;
    const std::size_t chunksThen = arena->chunks();
    std::vector<const void*> first, second;
    churn(3000, &first);
    const std::size_t chunksAfter = arena->chunks();
    REQUIRE(arena->restore(image));
    CHECK(arena->chunks() >= chunksThen);
    live = liveThen;
    state = stateThen;
    CHECK(std::string(arena->check()).empty());
    churn(3000, &second);
    CHECK(arena->chunks() == chunksAfter);  // blocks taken after the capture are used again
    CHECK(first.size() == second.size());
    for (auto& [p, size] : live) arena->free(p);
    CHECK(std::string(arena->check()).empty());
    CHECK(arena->allocate(64u << 20) == nullptr);
    CHECK(std::string(arena->check()).empty());
}

namespace {
// Sets an environment variable while it lives.
struct ScopedEnv {
    const char* name;
    std::string before;
    ScopedEnv(const char* variable, const char* value) : name(variable) {
        if (const char* v = std::getenv(name)) before = v;
        set(value);
    }
    ~ScopedEnv() { set(before.c_str()); }
    void set(const char* value) const {
#if defined(_WIN32)
        _putenv_s(name, value);  // an empty value removes the variable
#else
        if (*value)
            setenv(name, value, 1);
        else
            unsetenv(name);
#endif
    }
};

bool has_arena(const char* tag, bool exported) {
    TestHost h(tag);
    h.scripts.set_exported_player(exported);
    REQUIRE(h.start());
    return ScriptSnapshotAccess::available(h.scripts);
}
}  // namespace

TEST_CASE("snapshot: FA_SCRIPT_ARENA is for tests, an exported game does not read it") {
    bool byDefault = false;
    {
        const ScopedEnv env("FA_SCRIPT_ARENA", "");
        byDefault = has_arena("snap_env_default", false);
    }
    {
        const ScopedEnv env("FA_SCRIPT_ARENA", "1");
        CHECK(has_arena("snap_env_on", false));
        CHECK(has_arena("snap_env_on_exported", true) == byDefault);
    }
    {
        const ScopedEnv env("FA_SCRIPT_ARENA", "0");
        CHECK_FALSE(has_arena("snap_env_off", false));
        CHECK(has_arena("snap_env_off_exported", true) == byDefault);
    }
}
