// dialogue.* in scripts: each call becomes the command of that name with the right arguments (fake commands that record them), the
// arguments are checked before any command runs, and dialogue.on is the game event "dialogue.<name>" (not a second path).
#include <doctest.h>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

Json ev(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    if (!r.ok()) FAIL(r.error().to_string());
    return *r;
}
std::string ev_err(TestHost& h, const std::string& code) {
    auto r = h.scripts.eval(code);
    return r.ok() ? std::string() : r.error().message;
}

struct Fake {
    TestHost& h;
    std::vector<std::pair<std::string, Json>> calls;
    explicit Fake(TestHost& host) : h(host) {
        const Json anyObject =
            Json::object({{"type", "object"}, {"properties", Json::object()}, {"additionalProperties", true}});
        for (const char* name : {"dialogue.start", "dialogue.advance", "dialogue.choose", "dialogue.stop",
                                 "dialogue.state", "dialogue.set", "dialogue.snapshot", "dialogue.resume"}) {
            const std::string n = name;
            h.cmds.add({n, "builtin", "", anyObject, false, "game"}, [this, n](const Json& a) {
                calls.emplace_back(n, a);
                Json r = Json::object({{"id", "elder"}, {"state", "line"}});
                if (n == "dialogue.snapshot")
                    r = Json::object({{"id", "elder"}, {"state", Json::object({{"format", "x"}})}});
                return r;
            });
            REQUIRE(h.cmds.declare_capabilities(n, capability_sets::changes_state()));
        }
    }
};

}  // namespace

TEST_CASE("dialogue: each call is the command of its name with the arguments the options give") {
    TestHost h("dialogue_calls");
    Fake f(h);
    REQUIRE(h.start());
    ev(h, "globalThis.d = dialogue;");
    ev(h, R"(globalThis.e = world.spawn({ id: 'elder', components: {} });
        d.start('elder', { file: 'assets/dialogue/elder.dialogue', node: 'who', vars: { gold: 3 } });
        d.start({ file: 'a.dialogue' });
        d.advance(e);
        d.choose(2);
        d.choose('c0de42', 'elder');
        d.stop();
        d.state();
        d.set('gold', 12);
        globalThis.snap = d.snapshot();
        d.resume(snap, 'elder');)");
    REQUIRE(f.calls.size() == 10);
    CHECK(f.calls[0].second ==
          Json::parse(
              R"({"entity":"elder","path":"assets/dialogue/elder.dialogue","node":"who","variables":{"gold":3}})"));
    CHECK(f.calls[1].second == Json::parse(R"({"path":"a.dialogue"})"));
    CHECK(f.calls[2].second == Json::parse(R"({"entity":"elder"})"));
    CHECK(f.calls[3].second == Json::parse(R"({"index":2})"));
    CHECK(f.calls[4].second == Json::parse(R"({"entity":"elder","id":"c0de42"})"));
    CHECK(f.calls[5].second == Json::object());
    CHECK(f.calls[7].second == Json::parse(R"({"name":"gold","value":12})"));
    CHECK(ev(h, "snap.format").get<std::string>() == "x");
    CHECK(f.calls[9].second == Json::parse(R"({"entity":"elder","state":{"format":"x"}})"));
}

TEST_CASE("dialogue: bad arguments throw before any command runs") {
    TestHost h("dialogue_errors");
    Fake f(h);
    REQUIRE(h.start());
    ev(h, "globalThis.d = dialogue;");
    CHECK(ev_err(h, "d.choose(-1)").find("position of the option") != std::string::npos);
    CHECK(ev_err(h, "d.choose()").find("dialogue.choose") != std::string::npos);
    CHECK(ev_err(h, "d.start('e', { vars: 3 })").find("options.vars") != std::string::npos);
    CHECK(ev_err(h, "d.start('e', { node: 4 })").find("options.node") != std::string::npos);
    CHECK(ev_err(h, "d.set(4, 1)").find("dialogue.set") != std::string::npos);
    CHECK(ev_err(h, "d.resume(3)").find("snapshot") != std::string::npos);
    CHECK(ev_err(h, "d.advance(4)").find("DialogueRunner") != std::string::npos);
    CHECK(f.calls.empty());
}

TEST_CASE(
    "dialogue.on: the game event dialogue.<name> reaches it, an unknown name suggests one, and the unsubscribe works") {
    TestHost h("dialogue_events");
    Fake f(h);
    REQUIRE(h.start());
    ev(h, "globalThis.d = dialogue;");
    ev(h, R"(globalThis.log = [];
        globalThis.off = d.on('line', (data) => log.push('line:' + data.text));
        d.on('ended', (data) => log.push('ended:' + data.reason));
        world.on('dialogue.line', (data) => log.push('world:' + data.id));)");
    h.w.events().game.push_back(GameEvent{"dialogue.line", Json::object({{"id", "a1"}, {"text", "Hi"}}), kNullEntity});
    h.step_frames(2);
    h.w.events().game.push_back(GameEvent{"dialogue.ended", Json::object({{"reason", "end"}}), kNullEntity});
    h.step_frames(2);
    CHECK(ev(h, "log.join(' ')").get<std::string>() == "line:Hi world:a1 ended:end");
    ev(h, "off()");
    h.w.events().game.push_back(GameEvent{"dialogue.line", Json::object({{"id", "a2"}, {"text", "Yo"}}), kNullEntity});
    h.step_frames(2);
    CHECK(ev(h, "log.length").get<int>() == 4);
    const std::string err = ev_err(h, "d.on('lines', () => {})");
    CHECK(err.find("did you mean \"line\"") != std::string::npos);
    CHECK(ev_err(h, "d.on('line', 3)").find("expects a function") != std::string::npos);
}
