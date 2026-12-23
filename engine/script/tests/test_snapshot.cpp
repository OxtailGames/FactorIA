// The snapshot prototype (../src/script_snapshot.h): the script heap captured and put back in place goes on the same.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "../src/script_arena.h"
#include "../src/script_snapshot.h"
#include "fa/scene/components.h"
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
    ScriptSnapshotAccess::use_arena(h.scripts, true);
    REQUIRE(h.start());
    REQUIRE(ScriptSnapshotAccess::uses_arena(h.scripts));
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
    auto image = ScriptSnapshotAccess::make_image();
    capture(h, *image);
    rngThen = h.w.rng();
    const auto first = steps(5, 30, 12);
    auto afterFirst = ScriptSnapshotAccess::make_image();
    capture(h, *afterFirst);
    const Rng rngAfterFirst = h.w.rng();
    CHECK(first[6] != first[7]);
    CHECK(first[20].find("gone7") != std::string::npos);  // the collection reached the finalization registry

    back_to(*image, rngThen);
    auto back = ScriptSnapshotAccess::make_image();
    capture(h, *back);  // a capture right after a restore is the same image
    CHECK(differing_bytes(ScriptSnapshotAccess::heap(*image), ScriptSnapshotAccess::heap(*back)) == 0);
    const auto second = steps(5, 30, 12);
    for (std::size_t i = 0; i < first.size(); ++i) {
        CAPTURE(i);
        REQUIRE(second[i] == first[i]);
    }
    auto afterSecond = ScriptSnapshotAccess::make_image();
    capture(h, *afterSecond);
    MESSAGE("heap bytes that differ between the two runs: "
            << differing_bytes(ScriptSnapshotAccess::heap(*afterFirst), ScriptSnapshotAccess::heap(*afterSecond))
            << " of " << ScriptSnapshotAccess::heap_bytes(*afterFirst));

    back_to(*back, rngThen);  // the image captured after a restore, and twice to the same one
    CHECK(steps(5, 30, 12) == first);
    back_to(*image, rngThen);
    ScriptSnapshotAccess::run_gc(h.scripts);  // a collection right after a restore
    CHECK(steps(5, 30, 12) == first);
    back_to(*afterFirst, rngAfterFirst);
    const auto onwards = steps(30, 40, -1);
    back_to(*afterFirst, rngAfterFirst);
    CHECK(steps(30, 40, -1) == onwards);
}

TEST_CASE("snapshot: behaviours, tweens, wait(), timers, listeners and modules loaded after the capture") {
    TestHost h("snap_game");
    ScriptSnapshotAccess::use_arena(h.scripts, true);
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
    auto image = ScriptSnapshotAccess::make_image();
    capture(h, *image);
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
    restore(h, *image);
    const auto second = play();
    CHECK(second == first);
    restore(h, *image);
    CHECK(play() == first);
}

TEST_CASE("snapshot: nav grids and flow fields come back, also the ones collected since") {
    TestHost h("snap_nav");
    ScriptSnapshotAccess::use_arena(h.scripts, true);
    REQUIRE(h.start());
    run(h, R"JS(
        globalThis.grid = nav.createGrid({ width: 16, height: 16 });
        globalThis.field = nav.flowField(grid, [{ col: 15, row: 15 }]);
        globalThis.probe = () => JSON.stringify([field.distance(0, 0), grid.getCost(3, 3), field.pathFrom(0, 0).length]);
    )JS");
    const std::string before = run(h, "probe()");
    auto image = ScriptSnapshotAccess::make_image();
    capture(h, *image);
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
        restore(h, *image);
        CHECK(run(h, "probe()") == before);
        CHECK(change() == first);
    }
    restore(h, *image);
}

TEST_CASE("snapshot: what an image refuses, and a promise whose native request was answered since") {
    TestHost h("snap_refuse", Json::parse(R"({"platform":{"stats":[{"id":"kills"}]}})"));
    ScriptSnapshotAccess::use_arena(h.scripts, true);
    h.file("scripts/util.js", "export const one = 1;\n");
    auto delayed = std::make_unique<FakeBackend>();
    delayed->set_delay_frames(2);  // answered by a later frame, as a real store does
    h.platformServices.set_backend(std::move(delayed), "the test host uses a slow fake");
    REQUIRE(h.start());
    auto image = ScriptSnapshotAccess::make_image();
    run(h, R"JS(
        globalThis.got = "waiting";
        platform.stats.get("kills").then((v) => { got = "answered " + v; }, (e) => { got = "failed"; });
    )JS");
    CHECK(run(h, "got") == "waiting");
    capture(h, *image);
    h.step_frames(5);
    CHECK(run(h, "got") == "answered 0");
    restore(h, *image);
    h.step_frames(10);
    // The limit this prototype states: the answer was delivered once, and the restored promise waits for ever.
    CHECK(run(h, "got") == "waiting");

    TestHost other("snap_other");
    ScriptSnapshotAccess::use_arena(other.scripts, true);
    REQUIRE(other.start());
    CHECK_FALSE(ScriptSnapshotAccess::restore(other.scripts, *image).ok());
    TestHost plain("snap_plain");
    REQUIRE(plain.start());
    if (!ScriptSnapshotAccess::uses_arena(plain.scripts))  // FA_SCRIPT_ARENA=1 turns it on everywhere
        CHECK_FALSE(ScriptSnapshotAccess::capture(plain.scripts, *image).ok());

    capture(h, *image);
    h.scripts.reload_module("scripts/util.js");
    CHECK_FALSE(ScriptSnapshotAccess::restore(h.scripts, *image).ok());
    capture(h, *image);
    restore(h, *image);
}
