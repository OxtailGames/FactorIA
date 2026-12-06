// The `platform` object of the "factoria" module and `game.platform` of "factoria:test", run against the fake backend
// (fa_services) through the script test host. The dispatcher and the fake have their own tests in engine/services.
#include <doctest.h>

#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

Json settings() {
    return Json::parse(R"({
      "platform": {
        "achievements": [{"id": "first_win", "name": "First win"}, {"id": "veteran", "name": "Veteran"}],
        "stats": [{"id": "wins"}, {"id": "distance", "type": "float"}],
        "leaderboards": [
          {"id": "high_score", "name": "High score"},
          {"id": "daily_route", "name": "Daily route", "order": "ascending", "period": "daily"},
          {"id": "weekly_best", "name": "Weekly best", "period": "weekly"}
        ],
        "ads": {"placements": [{"id": "more_time", "type": "rewarded", "description": "20 s more"}, {"id": "double_coins"}]},
        "products": [
          {"id": "gems_100", "type": "consumable", "title": "100 gems", "price": 0.99},
          {"id": "remove_ads", "type": "nonConsumable", "title": "Remove ads", "price": 2.99, "currency": "EUR"}
        ]
      }
    })");
}

}  // namespace

TEST_CASE("platform api: calls answer through promises, in tests with await") {
    TestHost h("platform_await", settings());
    h.file("tests/platform.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("the fake backend is what tests talk to", async () => {
  expect(platform.backend).toBe("fake");
  expect(platform.has("purchases")).toBe(true);
  const player = await platform.signIn();
  expect(player).toEqual({ id: "fake-player", name: "Player", signedIn: true });
  expect(platform.player.name).toBe("Player");
});

test("achievements, stats and leaderboards", async () => {
  const unlocked = await platform.achievements.unlock("first_win");
  expect(unlocked).toEqual({ id: "first_win", unlocked: true, newly: true });
  expect((await platform.achievements.unlock("first_win")).newly).toBe(false);
  expect(await platform.achievements.progress("veteran", 0.5)).toEqual({ id: "veteran", progress: 0.5, unlocked: false });
  expect((await platform.achievements.list()).map((a) => a.id + ":" + a.unlocked)).toEqual(["first_win:true", "veteran:false"]);
  expect(await platform.stats.get("wins")).toBe(0);
  expect(await platform.stats.set("wins", 4)).toBe(4);
  expect(await platform.stats.add("wins", 3)).toBe(7);
  expect(await platform.stats.add("distance", 1.5)).toBe(1.5);
  // Two adds made before the first answer arrives both count: the fake adds on the value it holds when it serves each request.
  const both = [platform.stats.add("wins", 1), platform.stats.add("wins", 1)];
  expect(await Promise.all(both)).toEqual([8, 9]);
  expect(await platform.stats.get("wins")).toBe(9);
  expect(game.platform.calls().map((c) => c.method)).toContain("stats.add");
  expect((await platform.leaderboards.submit("high_score", 120)).best).toBe(120);
  const rows = await platform.leaderboards.entries("high_score", { range: "around", count: 3 });
  expect(rows.length).toBe(1);
  expect(rows[0].isPlayer).toBe(true);
});

test("cloud saves keep any JSON value", async () => {
  expect(await platform.cloud.load("slot1")).toBeUndefined();
  await platform.cloud.save("slot1", { level: 3, items: ["a", "b"], name: "Ann" });
  expect(await platform.cloud.load("slot1")).toEqual({ level: 3, items: ["a", "b"], name: "Ann" });
  expect(await platform.cloud.list()).toEqual(["slot1"]);
  await platform.cloud.remove("slot1");
  expect(await platform.cloud.load("slot1")).toBeUndefined();
});

test("cloud.stat tells the size and the time without the text, and a missing key is no error", async () => {
  expect(await platform.cloud.stat("slot1")).toEqual({ exists: false });
  await platform.cloud.save("slot1", { level: 3 });
  const first = await platform.cloud.stat("slot1");
  expect(first).toEqual({ exists: true, size: 11, modified: 1767225600 }); // the fake's own clock: no wall time
  await platform.cloud.save("slot1", { level: 30 });
  const second = await platform.cloud.stat("slot1");
  expect(second.modified).toBe(first.modified + 1);
  expect(second.size).toBe(12);
  game.platform.set({ cloudClock: 1800000000 });
  await platform.cloud.save("slot2", {});
  expect((await platform.cloud.stat("slot2")).modified).toBe(1800000000);
  await platform.cloud.remove("slot1");
  await platform.cloud.remove("slot2");
  expect(await platform.cloud.stat("slot1")).toEqual({ exists: false });
  game.platform.reset();
});

test("Remote Play guests: sessions, and the connect and disconnect events", async () => {
  expect(platform.has("remotePlay")).toBe(true);
  expect(await platform.remotePlay.sessions()).toEqual([]);
  const seen = [];
  const off = platform.on("remotePlay", (e) => seen.push(e.status + " " + e.session.id + " " + e.session.guestName));
  const ana = game.platform.remotePlayConnect({ guestName: "Ana", formFactor: "phone" });
  expect(ana.id).toBe(1);
  expect(ana.deviceName).toBe("Fake device");
  game.platform.remotePlayConnect();
  expect(seen).toEqual([]); // events arrive at the next step, like the others
  game.step(1);
  expect(seen).toEqual(["connected 1 Ana", "connected 2 Guest 2"]);
  const listed = await platform.remotePlay.sessions();
  expect(listed.map((g) => g.id + ":" + g.formFactor)).toEqual(["1:phone", "2:computer"]);
  expect(listed[1].resolution).toEqual({ width: 1920, height: 1080 });
  seen.length = 0;
  game.platform.remotePlayDisconnect(1);
  game.step(1);
  expect(seen).toEqual(["disconnected 1 Ana"]);
  expect((await platform.remotePlay.sessions()).map((g) => g.id)).toEqual([2]);
  expect(() => game.platform.remotePlayDisconnect(1)).toThrow("no guest has the session id 1");
  expect(() => game.platform.remotePlayConnect({ formFactor: "phon" })).toThrow("phone");
  off();
  game.platform.remotePlayConnect();
  game.step(1);
  expect(seen).toEqual(["disconnected 1 Ana"]); // nobody listens any more
  game.platform.reset();
});

test("purchases: buy, finish, restore", async () => {
  const products = await platform.purchases.products();
  expect(products.map((p) => p.id + " " + p.price)).toEqual(["gems_100 $0.99", "remove_ads 2.99 EUR"]);
  const bought = await platform.purchases.buy("gems_100");
  expect(bought.status).toBe("purchased");
  expect(bought.productId).toBe("gems_100");
  expect(bought.transactionId).toBe("fake-1");
  await platform.purchases.finish(bought.transactionId);
  await platform.purchases.buy("remove_ads");
  const owned = await platform.purchases.restore();
  expect(owned.map((o) => o.productId)).toEqual(["remove_ads"]);
});

test("overlay and presence", async () => {
  await platform.overlay.open("achievements", "first_win");
  await platform.presence.set("In level 3", { level: "3" });
  expect(game.platform.state().fake.presence).toEqual({ text: "In level 3", data: { level: "3" } });
  // The call log keeps every call of the file; the last two are the ones just made.
  expect(game.platform.calls().map((c) => c.method).slice(-2)).toEqual(["overlay.open", "presence.set"]);
});

test("integrity tokens answer { token }, numbered from 1 like transactions", async () => {
  expect(platform.has("integrity")).toBe(true);
  const challenge = "dGhpcy1pcy1hLW5vbmNl"; // what the game's server made
  expect(await platform.integrity.token(challenge)).toEqual({ token: "fake-integrity-1" });
  expect((await platform.integrity.token(challenge)).token).toBe("fake-integrity-2");
  const last = game.platform.calls().slice(-1)[0];
  expect(last.method).toBe("integrity.token");
  expect(last.args).toEqual({ challenge });
  game.platform.respond("integrity.token", { error: "unavailable", hint: "Install Google Play services." });
  let caught;
  await platform.integrity.token(challenge).catch((e) => { caught = e; });
  expect(caught.code).toBe("unavailable");
  game.platform.reset();
  expect((await platform.integrity.token(challenge)).token).toBe("fake-integrity-1");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/platform.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 8);
}

TEST_CASE("platform api: a mistake in the call throws at once, a store failure rejects with code and hint") {
    TestHost h("platform_errors", settings());
    h.file("tests/errors.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("an undeclared id throws with a suggestion and where to declare it", () => {
  let message = "";
  try { platform.achievements.unlock("first_wn"); } catch (e) { message = e.message; }
  expect(message).toContain('platform.achievements.unlock("first_wn")');
  expect(message).toContain('"first_wn" is not an achievement of this game (did you mean "first_win"?)');
  expect(message).toContain("factoria.json platform.achievements");
  expect(() => platform.purchases.buy("gems_10")).toThrow("did you mean");
  expect(() => platform.stats.get("wins ")).toThrow("did you mean");
});

test("wrong arguments throw", async () => {
  expect(() => platform.achievements.progress("veteran", 2)).toThrow("fraction from 0 to 1");
  expect(() => platform.stats.set("wins", 1.5)).toThrow("is an int");
  expect(() => platform.leaderboards.submit("high_score", 1.5)).toThrow("whole number");
  expect(() => platform.leaderboards.entries("high_score", { range: "tops" })).toThrow('did you mean "top"');
  expect(() => platform.cloud.save("bad key", {})).toThrow("is not valid");
  expect(() => platform.cloud.save("k", undefined)).toThrow("cannot be saved");
  expect(() => platform.cloud.stat("bad key")).toThrow("is not valid");
  expect(() => platform.presence.set("x", { level: 3 })).toThrow("must be strings");
  expect(() => platform.overlay.open("achievments")).toThrow('did you mean "achievements"');
  expect(() => platform.stats.add("wins", "1")).toThrow("delta must be a finite number");
  expect(() => platform.stats.add("wins", 0.5)).toThrow("is an int");
  // An unknown transaction is a store-like failure, not a mistake in the call: the Promise rejects with unknownId.
  let finishError;
  await platform.purchases.finish("nope").catch((e) => { finishError = e; });
  expect(finishError.code).toBe("unknownId");
  expect(finishError.message).toContain("is not one this game was told about");
});

test("a bad integrity challenge throws at once, naming the character and what to do", () => {
  expect(() => platform.integrity.token()).toThrow('the argument "challenge" is missing');
  expect(() => platform.integrity.token(12345)).toThrow("must be a string");
  expect(() => platform.integrity.token("too-short")).toThrow("too short: 9 characters, it needs 16 to 500");
  expect(() => platform.integrity.token("a".repeat(501))).toThrow("too long: 501 characters");
  let message = "";
  try { platform.integrity.token("abcdefg+hijklmnopqrstuv=="); } catch (e) { message = e.message; }
  expect(message).toContain('platform.integrity.token("abcdefg+hijklmnopqrstuv==")');
  expect(message).toContain('the character "+" at position 8');
  expect(message).toContain("Make the challenge on your server");
  expect(game.platform.calls().some((c) => c.method === "integrity.token")).toBe(false); // nothing was sent
});

test("unknown services and events throw with a suggestion", () => {
  expect(() => platform.has("purchase")).toThrow('did you mean "purchases"');
  expect(() => platform.on("purchased", () => {})).toThrow('did you mean "purchase"');
  expect(() => platform.on("purchase")).toThrow("expects a function");
});

test("a store failure rejects with an Error that has code and hint", async () => {
  game.platform.respond("purchases.buy", { error: "network", message: "no route to the store", hint: "check the connection" });
  let caught;
  await platform.purchases.buy("gems_100").catch((e) => { caught = e; });
  expect(caught.code).toBe("network");
  expect(caught.hint).toBe("check the connection");
  expect(caught.message).toBe('platform.purchases.buy("gems_100") failed: no route to the store (hint: check the connection)');
  // Nothing was bought.
  expect(game.platform.state().fake.owned).toEqual([]);
});

test("not signed in rejects everything but signIn", async () => {
  game.platform.set({ signedIn: false });
  let code = "";
  await platform.achievements.unlock("first_win").catch((e) => { code = e.code; });
  expect(code).toBe("notSignedIn");
  expect((await platform.signIn()).signedIn).toBe(false);
  game.platform.set({ signedIn: true });
  expect((await platform.achievements.unlock("first_win")).unlocked).toBe(true);
});

test("a rejection somebody handles is no script error", async () => {
  game.platform.respond("stats.get", { error: "unknownId" });
  const p = platform.stats.get("wins");
  let code = "";
  try { await p; } catch (e) { code = e.code; }
  expect(code).toBe("unknownId");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/errors.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 7);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE(
    "platform api: without delayFrames the fake answers inside the call, the promise settles in the next microtask") {
    TestHost h("platform_timing", settings());
    h.file("tests/timing.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform, world } from "factoria";

test("the fake's state changes in the call; only the touched achievements are listed", async () => {
  game.platform.reset();
  expect(game.platform.state().fake.achievements).toEqual({});
  let settled = false;
  const p = platform.achievements.unlock("first_win").then((r) => { settled = r.newly; });
  // No game.step and no await yet: the store has the answer already, the continuation has not run.
  expect(game.platform.state().fake.achievements).toEqual({ first_win: { unlocked: true, progress: 1 } });
  expect(game.platform.state().pending).toBe(0);
  expect(settled).toBe(false);
  await p;
  expect(settled).toBe(true);
  // "veteran" is in the catalog but was never touched: it is not in the fake's list (the list() call has the whole catalog).
  expect(Object.keys(game.platform.state().fake.achievements)).toEqual(["first_win"]);
  expect((await platform.achievements.list()).map((a) => a.id)).toEqual(["first_win", "veteran"]);
});

test("a request made inside a frame (an event handler) is answered in that frame", async () => {
  game.platform.reset();
  const off = world.on("test.go", () => { platform.achievements.unlock("veteran").catch(() => {}); });
  world.emit("test.go", {});
  expect(game.platform.state().fake.achievements).toEqual({});  // emit is queued: the handler runs at the next step
  game.step(1);
  expect(game.platform.state().fake.achievements).toEqual({ veteran: { unlocked: true, progress: 1 } });
  off();
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/timing.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 2);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("platform api: delayed answers arrive at the start of a frame, events reach listeners") {
    TestHost h("platform_delay", settings());
    h.file("tests/delay.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("delayFrames holds an answer until the frame it is due", () => {
  game.platform.set({ delayFrames: 2 });
  let status = "waiting";
  platform.purchases.buy("gems_100").then((r) => { status = r.status; });
  game.step(1);
  expect(status).toBe("waiting");
  expect(game.platform.state().pending).toBe(1);
  game.step(1);
  // The continuation of a promise is a microtask: it runs when the frame's jobs run.
  expect(status).toBe("purchased");
  expect(game.platform.state().pending).toBe(0);
  game.platform.set({ delayFrames: 0 });
});

test("emit reaches platform.on at the next step, and the listener can stop", () => {
  const seen = [];
  const off = platform.on("overlay", (e) => seen.push(e.open));
  game.platform.emit("overlay", { open: true });
  expect(seen).toEqual([]);
  game.step(1);
  expect(seen).toEqual([true]);
  game.platform.emit("overlay", { open: false });
  game.step(1);
  expect(seen).toEqual([true, false]);
  off();
  game.platform.emit("overlay", { open: true });
  game.step(1);
  expect(seen).toEqual([true, false]);
});

test("a purchase nobody listens for is kept for the first listener", () => {
  game.platform.emit("purchase", { productId: "gems_100" });
  game.step(1);
  const got = [];
  platform.on("purchase", (e) => got.push(e.transactionId));
  game.step(1);  // the kept event is delivered right after the registration, when the jobs run
  expect(got).toEqual(["fake-2"]);
});

test("the player event updates platform.player", () => {
  game.platform.emit("player", { id: "p9", name: "Zed", signedIn: true });
  game.step(1);
  expect(platform.player.name).toBe("Zed");
});

test("scripted answers are used in order", async () => {
  game.platform.respond("achievements.unlock", { error: "network" }, 2);
  game.platform.respond("achievements.unlock", { newly: false });
  const codes = [];
  for (let i = 0; i < 3; i++) {
    await platform.achievements.unlock("first_win").then((r) => codes.push("ok:" + r.newly), (e) => codes.push(e.code));
  }
  expect(codes).toEqual(["network", "network", "ok:false"]);
});

test("revoke takes a purchase back: restore forgets it and the refund event arrives", async () => {
  game.platform.reset();
  const bought = await platform.purchases.buy("remove_ads");
  await platform.purchases.finish(bought.transactionId);
  expect((await platform.purchases.restore()).length).toBe(1);
  const seen = [];
  platform.on("purchase", (e) => seen.push(e.status + " " + e.productId + " " + e.transactionId));
  game.platform.revoke("remove_ads");
  expect(seen).toEqual([]);
  game.step(1);
  expect(seen).toEqual(["revoked remove_ads " + bought.transactionId]);
  expect(await platform.purchases.restore()).toEqual([]);
  expect(() => game.platform.revoke("remove_ads")).toThrow("is not owned");
});

test("each test file starts with a fresh fake", () => {
  expect(game.platform.state().fake.calls.length > 0).toBe(true);
  game.platform.reset();
  expect(game.platform.state().fake.calls).toEqual([]);
});
)");
    h.file("tests/fresh.test.js", R"(
import { test, expect, game } from "factoria:test";
test("nothing carried over from the other file", () => {
  expect(game.platform.state().fake.calls).toEqual([]);
  expect(game.platform.state().fake.unfinished).toEqual([]);
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/delay.test.js", "tests/fresh.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 8);
}

TEST_CASE("platform api: a host without platform services reports the none backend and explains every call") {
    struct NoPlatformHost : TestHost {
        using TestHost::TestHost;
        PlatformServices* platform_services() override { return nullptr; }
    };
    NoPlatformHost h("platform_none", settings());
    REQUIRE(h.start());
    auto backend = h.scripts.eval("platform.backend");
    REQUIRE(backend.ok());
    CHECK(backend.value() == "none");
    CHECK(h.scripts.eval("platform.has('stats')").value() == false);
    auto call = h.scripts.eval("platform.achievements.unlock('first_win')");
    REQUIRE_FALSE(call.ok());
    CHECK(call.error().message.find("this run has no platform services") != std::string::npos);
    h.scripts.dispatch_platform();  // harmless
}

TEST_CASE("platform api: platform.ownership() answers through the fake, and never shows a proof token") {
    TestHost h("platform_ownership", settings());
    h.file("tests/ownership.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("the fake says it owns the game, and says it is a fake", async () => {
  expect(platform.has("ownership")).toBe(true);
  expect(await platform.ownership()).toEqual({ owned: true, kind: "purchased", dlc: [], verified: false, source: "fake" });
  expect(game.platform.calls().slice(-1)[0].method).toBe("ownership.get");
});

test("a scripted answer is normalised: DLC, an unknown kind, verified forced to false", async () => {
  game.platform.respond("ownership.get", { owned: false, kind: "free" });
  expect(await platform.ownership()).toEqual({ owned: false, kind: "free", dlc: [], verified: false, source: "fake" });
  game.platform.respond("ownership.get", { result: { owned: null, kind: "gift", verified: true, dlc: [{ id: "480001", owned: true }] } });
  const o = await platform.ownership();
  expect(o).toEqual({ owned: null, kind: "unknown", dlc: [{ id: "480001", owned: true }], verified: false, source: "fake" });
  game.platform.respond("ownership.get", { result: { owned: "yes" } });
  let bad;
  await platform.ownership().catch((e) => { bad = e; });
  expect(bad.code).toBe("failed");
  expect(bad.message).toContain('"owned"');
  game.platform.respond("ownership.get", { error: "network" });
  let offline;
  await platform.ownership().catch((e) => { offline = e; });
  expect(offline.code).toBe("network");
});

test("a proof from the backend stays out of the result and out of the call log", async () => {
  game.platform.respond("ownership.get", { proof: { kind: "appTransaction", token: "SECRET.JWS.TOKEN" } });
  const o = await platform.ownership();
  expect(Object.keys(o).sort()).toEqual(["dlc", "kind", "owned", "source", "verified"]);
  expect(JSON.stringify(o)).not.toContain("SECRET");
  expect(JSON.stringify(game.platform.calls())).not.toContain("SECRET");
  expect(JSON.stringify(game.platform.state())).not.toContain("SECRET");
});

test("backend none removes the service: has() is false and the call rejects unavailable", async () => {
  game.platform.set({ backend: "none" });
  expect(platform.has("ownership")).toBe(false);
  let caught;
  await platform.ownership().catch((e) => { caught = e; });
  expect(caught.code).toBe("unavailable");
  expect(caught.message).toContain("ownership");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/ownership.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 4);
}

TEST_CASE("platform api: rewarded ads pay only when watched to the end, and the consent is readable") {
    TestHost h("platform_ads", settings());
    h.file("tests/ads.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("a watched ad pays", async () => {
  expect(platform.release).toBe(false);
  expect(platform.has("ads")).toBe(true);
  expect(await platform.ads.available("more_time")).toBe(true);
  expect(await platform.ads.showRewarded("more_time")).toEqual({ rewarded: true });
  expect(game.platform.state().fake.ads.rewarded).toBe(1);  // the first test of the file
  const call = game.platform.calls().filter((c) => c.method === "ads.showRewarded")[0];
  expect(call.args.placement).toBe("more_time");
  expect(call.args.adUnitId).toBe("more_time");
});

test("an ad closed early does not pay, and the default is back in the next test", async () => {
  const before = game.platform.state().fake.ads;
  game.platform.ad("closedEarly");
  expect(await platform.ads.showRewarded("more_time")).toEqual({ rewarded: false, reason: "closedEarly" });
  const after = game.platform.state().fake.ads;
  expect(after.rewarded).toBe(before.rewarded);
  expect(after.shown).toBe(before.shown + 1);
});

test("fresh fake after a test", async () => {
  expect((await platform.ads.showRewarded("more_time")).rewarded).toBe(true);
});

test("a refused consent shows nothing and says so", async () => {
  game.platform.ad("consentRefused");
  expect(await platform.ads.available("more_time")).toBe(false);
  expect(await platform.ads.showRewarded("more_time")).toEqual({ rewarded: false, reason: "consentRefused" });
  expect(await platform.ads.consent()).toEqual({ gdpr: "denied", tracking: "denied", canShowAds: false, privacyOptions: "notRequired" });
  game.platform.ad("watched", { gdpr: "notRequired", tracking: "notDetermined" });
  expect(await platform.ads.consent()).toEqual({ gdpr: "notRequired", tracking: "notDetermined", canShowAds: true, privacyOptions: "notRequired" });
  expect((await platform.ads.showRewarded("more_time")).rewarded).toBe(true);
});

test("no fill", async () => {
  game.platform.ad("noFill");
  expect(await platform.ads.available("double_coins")).toBe(false);
  expect(await platform.ads.showRewarded("double_coins")).toEqual({ rewarded: false, reason: "noFill" });
});

test("a scripted network error rejects", async () => {
  game.platform.respond("ads.showRewarded", { error: "network" });
  let code = "";
  await platform.ads.showRewarded("more_time").catch((e) => { code = e.code; });
  expect(code).toBe("network");
});

test("mistakes teach", () => {
  expect(() => platform.ads.showRewarded("more_tiem")).toThrow('did you mean "more_time"');
  expect(() => game.platform.ad("closedErly")).toThrow("closedEarly");
  expect(() => game.platform.ad("watched", { gdpr: "maybe" })).toThrow("granted");
});

test("the none backend answers unavailable", async () => {
  game.platform.set({ backend: "none" });
  expect(platform.has("ads")).toBe(false);
  let code = "";
  await platform.ads.showRewarded("more_time").catch((e) => { code = e.code; });
  expect(code).toBe("unavailable");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/ads.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 8);
}

TEST_CASE(
    "platform api: the age of the player reaches the ad network, and the privacy options show only when required") {
    Json mixed = settings();
    mixed["platform"]["ads"]["audience"] = "mixed";
    TestHost h("platform_ads_age", mixed);
    h.file("tests/age.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("a mixed game shows no ad before it knows the age", async () => {
  expect(platform.ads.audience).toBe("mixed");
  expect(platform.ads.underAge).toBe(null);
  expect(platform.adsBackend).toBe("fake");
  expect(await platform.ads.available("more_time")).toBe(false);
  expect(await platform.ads.showRewarded("more_time")).toEqual({ rewarded: false, reason: "consentRefused" });
  expect(game.platform.state().underAge).toBe(null);
});

test("setUnderAge is kept and reaches the requests", async () => {
  game.resetState();
  expect(platform.ads.underAge).toBe(null);  // reset forgets the answer
  await platform.ads.setUnderAge(true);
  expect(platform.ads.underAge).toBe(true);
  expect(await platform.ads.available("more_time")).toBe(true);
  const call = game.platform.calls().filter((c) => c.method === "ads.available")[0];
  expect(call.args.underAge).toBe(true);
  expect(call.args.audience).toBe("mixed");
  expect(game.platform.state().underAge).toBe(true);
});

test("the privacy options form opens only when the consent says it is required", async () => {
  game.resetState();
  await platform.ads.setUnderAge(false);
  expect((await platform.ads.consent()).privacyOptions).toBe("notRequired");
  expect(await platform.ads.privacyOptions()).toEqual({ shown: false });
  game.platform.ad("watched", { privacyOptions: "required" });
  expect((await platform.ads.consent()).privacyOptions).toBe("required");
  expect(await platform.ads.privacyOptions()).toEqual({ shown: true });
  expect(game.platform.state().fake.ads.privacyShown).toBe(1);
});

test("mistakes teach", async () => {
  expect(() => platform.ads.setUnderAge("yes")).toThrow("true or false");
  expect(() => game.platform.ad("watched", { privacyOptions: "sometimes" })).toThrow("required");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/age.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 4);

    Json children = settings();
    children["platform"]["ads"]["audience"] = "children";
    TestHost c("platform_ads_children", children);
    c.file("tests/children.test.js", R"(
import { test, expect } from "factoria:test";
import { platform } from "factoria";

test("a children's game counts every player as under age", async () => {
  expect(platform.ads.underAge).toBe(true);
  let message = "";
  try { await platform.ads.setUnderAge(false); } catch (e) { message = e.message; }
  expect(message).toContain("every player counts as a child");
});
)");
    REQUIRE(c.start());
    TestReport crep = c.scripts.run_tests({"tests/children.test.js"});
    MESSAGE(crep.summary());
    CHECK(crep.ok());
    CHECK(crep.passed == 1);
}

TEST_CASE("platform api: a daily leaderboard is empty again the next day, a weekly one the next week") {
    TestHost h("platform_periods", settings());
    h.file("tests/periods.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

test("daily board starts over with game.setDate", async () => {
  game.setDate("2026-10-23");
  expect((await platform.leaderboards.submit("daily_route", 90000)).best).toBe(90000);
  expect((await platform.leaderboards.submit("daily_route", 95000)).best).toBe(90000);  // ascending: lower is better
  let rows = await platform.leaderboards.entries("daily_route");
  expect(rows.length).toBe(1);
  expect(rows[0].score).toBe(90000);
  game.setDate("2026-10-24");
  expect(await platform.leaderboards.entries("daily_route")).toEqual([]);
  expect((await platform.leaderboards.submit("daily_route", 99000)).best).toBe(99000);
  game.setDate("2026-10-23");
  rows = await platform.leaderboards.entries("daily_route");
  expect(rows[0].score).toBe(90000);
  const call = game.platform.calls().filter((c) => c.method === "leaderboards.submit")[0];
  expect(call.args.period).toBe("daily");
  expect(call.args.periodKey).toBe("2026-10-23");
});

test("a daily board read with yesterday's day returns yesterday's scores", async () => {
  game.setDate("2026-10-23");
  await platform.leaderboards.submit("daily_route", 90000);
  game.setDate("2026-10-24");
  await platform.leaderboards.submit("daily_route", 70000);
  expect((await platform.leaderboards.entries("daily_route"))[0].score).toBe(70000);
  const yesterday = await platform.leaderboards.entries("daily_route", { day: "2026-10-23" });
  expect(yesterday.length).toBe(1);
  expect(yesterday[0].score).toBe(90000);
  expect((await platform.leaderboards.submit("daily_route", 80000, { day: "2026-10-23" })).best).toBe(80000);
  expect(game.platform.calls().filter((c) => c.method === "leaderboards.entries").pop().args.periodKey).toBe("2026-10-23");
  expect(game.today().utc.iso).toBe("2026-10-24");
});

test("weekly board lasts Monday to Sunday", async () => {
  game.setDate("2026-10-19");  // a Monday
  await platform.leaderboards.submit("weekly_best", 10);
  game.setDate("2026-10-25");  // the Sunday of that week
  expect((await platform.leaderboards.entries("weekly_best")).length).toBe(1);
  expect(game.platform.calls().filter((c) => c.method === "leaderboards.entries").pop().args.periodKey).toBe("2026-10-19");
  game.setDate("2026-10-26");  // the next Monday
  expect(await platform.leaderboards.entries("weekly_best")).toEqual([]);
});

test("a store that says when the period runs gives it as properties of the entries array", async () => {
  game.platform.respond("leaderboards.entries", { result: { entries: [{ rank: 1, name: "A", score: 3, playerId: "a", isPlayer: false }],
    periodStart: "2026-10-23T07:00:00Z", periodEnd: "2026-10-24T07:00:00Z" } });
  const rows = await platform.leaderboards.entries("daily_route");
  expect(Array.isArray(rows)).toBe(true);
  expect(rows.length).toBe(1);
  expect(rows[0].name).toBe("A");
  expect(rows.periodStart).toBe("2026-10-23T07:00:00Z");
  expect(rows.periodEnd).toBe("2026-10-24T07:00:00Z");
  expect((await platform.leaderboards.entries("daily_route")).periodEnd).toBe(undefined);
});

test("an all-time board does not care about the date", async () => {
  await platform.leaderboards.submit("high_score", 5);
  game.setDate("2027-01-01");
  expect((await platform.leaderboards.entries("high_score")).length).toBe(1);
  expect(game.platform.calls().pop().args.periodKey).toBe("");
});

test("the date is the test's again", async () => {
  expect((await platform.leaderboards.entries("daily_route")).length).toBe(0);
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/periods.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 6);
}

TEST_CASE("platform api: platform.wallet needs the game's validator, and says so when there is none") {
    TestHost h("platform_wallet", settings());
    h.file("tests/wallet.test.js", R"(
import { test, expect } from "factoria:test";
import { platform } from "factoria";

test("without a validator the wallet is not offered and its calls reject unavailable", async () => {
  expect(platform.has("wallet")).toBe(false);
  let code = "";
  await platform.wallet.balance().catch((e) => { code = e.code; });
  expect(code).toBe("unavailable");
  code = "";
  await platform.wallet.spend("gems", 30, "shop-1", "sword").catch((e) => { code = e.code; });
  expect(code).toBe("unavailable");
});

test("a spend with a bad amount or key rejects with the fix", async () => {
  let message = "";
  await platform.wallet.spend("gems", 0, "shop-1").catch((e) => { message = e.message; });
  expect(message).toContain("amount");
  message = "";
  await platform.wallet.spend("gems", 5, "has space").catch((e) => { message = e.message; });
  expect(message).toContain("key");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/wallet.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 2);
}

namespace {
// A wallet gate that answers every call and keeps the tickets it was given.
class RecordingWalletGate final : public WalletGate {
public:
    std::vector<std::string> tickets;
    void call(WalletGateRequest request, std::function<void(WalletGateVerdict)> done) override {
        tickets.push_back(request.ticket);
        WalletGateVerdict v;
        v.ok = true;
        v.result = Json::object({{"balances", Json::object()}, {"balance", 0}});
        done(std::move(v));
    }
};
}  // namespace

TEST_CASE("platform api: with Steam the wallet calls of one minute share one session ticket") {
    TestHost h("platform_steam_ticket", settings());
    h.use_steam_like_platform_backend();
    auto gate = std::make_shared<RecordingWalletGate>();
    h.platformServices.set_wallet_gate(gate);
    h.file("tests/ticket.test.js", R"(
import { test, expect, game } from "factoria:test";
import { platform } from "factoria";

// The wallet's answers come with the frames (the gate is pumped by them): step while the call is in flight.
async function settled(call) {
  const p = call();
  for (let i = 0; i < 6; i++) { game.step(1); await Promise.resolve(); }
  return p;
}

test("balance and spend reuse the ticket they asked Steam for, concurrent calls ask once", async () => {
  expect(platform.backend).toBe("steam");
  expect(platform.has("integrity")).toBe(true);
  // the first calls of the run, started together: the second finds the ticket the first is still asking for
  await settled(() => Promise.all([platform.wallet.balance(), platform.wallet.balance()]));
  await settled(() => platform.wallet.balance());
  await settled(() => platform.wallet.spend("gems", 1, "shop-1"));
  // past STEAM_PROOF_REUSE_MS (60 s) the kept ticket is not used again: a second ticket is asked
  game.advanceClock(61);
  await settled(() => platform.wallet.balance());
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/ticket.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(h.steamLikeBackend->tickets == 2);  // one for the first four calls, one after the minute
    REQUIRE(gate->tickets.size() == 5);
    for (std::size_t i = 0; i < 4; ++i) CHECK(gate->tickets[i] == "ticket-1");
    CHECK(gate->tickets[4] == "ticket-2");
}
