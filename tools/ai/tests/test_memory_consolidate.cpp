// Tidying the project memory (fa/ai/memory_consolidate.h): each rule, a dry run that writes nothing, the backup, a fake text model
// (a valid reply applied, an invented id ignored, a malformed reply ignored), the ai.memory_consolidate command and the automatic
// pass every `memory.consolidateEveryRuns` finished runs.
#include <algorithm>
#include <fstream>

#include "fa/ai/commands.h"
#include "fa/ai/memory.h"
#include "fa/ai/memory_consolidate.h"
#include "fa/ai/session.h"
#include "test_common.h"

using namespace fa;
using namespace fa::ai;
using namespace fa::ai::test;
namespace fsys = std::filesystem;

namespace {

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

struct Fx {
    TempDir proj;
    CommandRegistry registry = make_registry();
    AiConfig cfg = default_config();
    std::shared_ptr<FakeProvider> provider = std::make_shared<FakeProvider>();
    Fx() {
        AiCommandOptions o;
        o.loadConfig = [this]() -> Result<AiConfig> { return cfg; };
        o.projectDir = [this] { return proj.str(); };
        o.providerFactory = [this](const ProviderConfig&) -> Result<std::shared_ptr<ChatProvider>> {
            return std::static_pointer_cast<ChatProvider>(provider);
        };
        register_ai_commands(registry, o);
    }
    fsys::path file() const { return proj.path / kMemoryFile; }
    fsys::path backup() const { return proj.path / kMemoryBackupFile; }
    void touch(const std::string& rel, const std::string& body = "x") {
        fsys::create_directories((proj.path / rel).parent_path());
        std::ofstream(proj.path / rel, std::ios::binary) << body;
    }
    // Adds an entry; `seen` orders them (the id is mem-<n> in the order added).
    std::string add(const std::string& kind, const std::string& text, const std::string& source = "ai",
                    const std::vector<std::string>& links = {}) {
        MemoryEntry e;
        e.kind = kind;
        e.text = text;
        e.source = source;
        e.links = links;
        auto w = memory_upsert(proj.str(), e);
        REQUIRE_MESSAGE(w, w.error().message);
        return w->entry.id;
    }
    MemoryStore store() {
        auto s = memory_load(proj.str(), false);
        REQUIRE(s);
        return *s;
    }
    const MemoryEntry* find(const MemoryStore& s, const std::string& id) const {
        for (const MemoryEntry& e : s.entries)
            if (e.id == id) return &e;
        return nullptr;
    }
    ConsolidateOptions rules_only(bool dry = false) const {
        ConsolidateOptions o;
        o.useModel = false;
        o.dryRun = dry;
        return o;
    }
    Result<ConsolidateResult> run(const ConsolidateOptions& o) { return memory_consolidate(proj.str(), cfg, registry, o); }
};

ConsolidateOptions with_model(const std::string& reply, int* calls = nullptr, std::string* seen = nullptr) {
    ConsolidateOptions o;
    o.model = [reply, calls, seen](const std::string&, const std::string& user) -> Result<std::string> {
        if (calls) ++*calls;
        if (seen) *seen = user;
        return reply;
    };
    return o;
}

}  // namespace

TEST_CASE("consolidate rules: the same text (case, spacing and punctuation aside) is merged, the older id stays") {
    Fx f;
    const std::string a = f.add("preference", "Menus use the pixel font", "ai");
    const std::string other = f.add("decision", "Ten levels, no more");
    const std::string b = f.add("preference", "menus use the  PIXEL font!", "user", {other});
    auto r = f.run(f.rules_only());
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK(r->changed);
    REQUIRE(r->merged.size() == 1);
    CHECK(r->merged[0]["kept"] == a);
    CHECK(r->merged[0]["removed"] == Json::array({b}));
    CHECK(has(r->merged[0]["reason"].get<std::string>(), "same text"));
    CHECK(r->merged[0]["by"] == "rules");
    const MemoryStore s = f.store();
    REQUIRE(s.entries.size() == 2);
    const MemoryEntry* kept = f.find(s, a);
    REQUIRE(kept);
    CHECK(kept->source == "user");  // the user's word wins
    CHECK(kept->links == std::vector<std::string>{other});  // the links of both are joined
    CHECK(f.find(s, b) == nullptr);
    CHECK(s.deleted.empty());  // a merged entry says the same as the kept one: nothing to restore
}

TEST_CASE("consolidate rules: a text inside a longer one of the same kind is merged into it; short texts and other kinds are not") {
    Fx f;
    const std::string shortOld = f.add("fact", "The player moves at 4 units per second");
    const std::string longNew = f.add("fact", "The player moves at 4 units per second on flat ground, 2 on mud");
    const std::string tiny = f.add("fact", "Ten levels");
    const std::string tinyLong = f.add("fact", "Ten levels are planned for the first release");
    const std::string decision = f.add("decision", "The player moves at 4 units per second");  // another kind
    auto r = f.run(f.rules_only());
    REQUIRE(r);
    REQUIRE(r->merged.size() == 1);
    CHECK(r->merged[0]["kept"] == shortOld);  // the older id stays...
    const MemoryStore s = f.store();
    CHECK(f.find(s, shortOld)->text == "The player moves at 4 units per second on flat ground, 2 on mud");  // ...with the longer text
    CHECK(f.find(s, longNew) == nullptr);
    CHECK(f.find(s, tiny));  // under 12 characters: too short to say it is the same
    CHECK(f.find(s, tinyLong));
    CHECK(f.find(s, decision));
}

TEST_CASE("consolidate rules: a fact that names a file or a command that is gone is dropped (and can be restored); the rest stays") {
    Fx f;
    f.touch("scripts/player.js");
    f.touch("data/levels.json");
    const std::string gone = f.add("fact", "Movement lives in `scripts/old_player.js`");
    const std::string here = f.add("fact", "Movement lives in `scripts/player.js`");
    const std::string noCmd = f.add("fact", "Load a scene with `scene.gone_command` first");
    const std::string cmd = f.add("fact", "List things with `scene.list_entities`");
    const std::string unquoted = f.add("fact", "The levels are in data/missing_levels.json for now");
    const std::string decision = f.add("decision", "Never use `scripts/old_player.js` again");  // only facts go stale
    const std::string built = f.add("fact", "The web build goes to `build/web/index.html`");     // made on this computer
    const std::string plain = f.add("fact", "Version 1.2 of the player is final.");              // not a file
    auto r = f.run(f.rules_only());
    REQUIRE_MESSAGE(r, r.error().message);
    std::vector<std::string> dropped;
    for (const Json& d : r->dropped) {
        dropped.push_back(d["id"].get<std::string>());
        CHECK_FALSE(d["reason"].get<std::string>().empty());
    }
    std::sort(dropped.begin(), dropped.end());
    std::vector<std::string> want = {gone, noCmd, unquoted};
    std::sort(want.begin(), want.end());
    CHECK(dropped == want);
    for (const Json& d : r->dropped) {
        if (d["id"] == gone) CHECK(has(d["reason"].get<std::string>(), "scripts/old_player.js"));
        if (d["id"] == noCmd) CHECK(has(d["reason"].get<std::string>(), "scene.gone_command"));
    }
    const MemoryStore s = f.store();
    for (const std::string& id : {here, cmd, decision, built, plain}) CHECK_MESSAGE(f.find(s, id), id);
    REQUIRE(s.deleted.size() == 3);
    CHECK(has(s.deleted[0].reason, "stale"));
    // The user can bring one back.
    REQUIRE(memory_restore(f.proj.str(), gone));
    CHECK(f.find(f.store(), gone));
}

TEST_CASE("consolidate rules: entries that name the same file, command or entity are linked, in both directions") {
    Fx f;
    f.touch("data/levels.json");
    const std::string a = f.add("fact", "Levels are listed in `data/levels.json`");
    const std::string b = f.add("decision", "Add levels only by editing `data/levels.json`");
    const std::string c = f.add("preference", "Call `scene.list_entities` before editing");
    const std::string d = f.add("fact", "`scene.list_entities` is cheap on small scenes");
    const std::string e = f.add("fact", "The `player` entity has a Health component");
    const std::string g = f.add("decision", "The `Player` entity never moves in cutscenes");
    const std::string lone = f.add("fact", "Nothing in common with anything here at all");
    auto r = f.run(f.rules_only());
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK(r->linked.size() == 3);
    const MemoryStore s = f.store();
    const auto linked = [&](const std::string& x, const std::string& y) {
        const auto& lx = f.find(s, x)->links;
        const auto& ly = f.find(s, y)->links;
        return std::count(lx.begin(), lx.end(), y) == 1 && std::count(ly.begin(), ly.end(), x) == 1;
    };
    CHECK(linked(a, b));
    CHECK(linked(c, d));
    CHECK(linked(e, g));
    CHECK(f.find(s, lone)->links.empty());
    CHECK_FALSE(linked(a, c));
    for (const Json& l : r->linked) CHECK(has(l["reason"].get<std::string>(), "both name"));
    // Run again: nothing more to do.
    auto again = f.run(f.rules_only());
    REQUIRE(again);
    CHECK_FALSE(again->changed);
    CHECK(again->backup.empty());
}

TEST_CASE("consolidate rules: a name that many entries share is too general to link anything") {
    Fx f;
    for (int i = 0; i < 8; ++i) f.add("fact", "Entry number " + std::to_string(i) + " is about the `player` entity");
    auto r = f.run(f.rules_only());
    REQUIRE(r);
    CHECK(r->linked.empty());
}

TEST_CASE("consolidate: a dry run reports what would change and writes nothing; a real run keeps a backup of the old file") {
    Fx f;
    f.add("fact", "The camera follows the player closely");
    f.add("fact", "The camera follows the PLAYER closely.");
    f.add("fact", "Gone: `scripts/missing.js`");
    const std::string before = read_file(f.file().string());
    auto dry = f.run(f.rules_only(true));
    REQUIRE(dry);
    CHECK(dry->dryRun);
    CHECK(dry->changed);
    CHECK(dry->merged.size() == 1);
    CHECK(dry->dropped.size() == 1);
    CHECK(dry->backup.empty());
    CHECK(read_file(f.file().string()) == before);  // byte for byte
    CHECK_FALSE(fsys::exists(f.backup()));
    CHECK(f.store().entries.size() == 3);

    auto real = f.run(f.rules_only());
    REQUIRE(real);
    CHECK(real->changed);
    CHECK_FALSE(real->backup.empty());
    REQUIRE(fsys::exists(f.backup()));
    CHECK(read_file(f.backup().string()) == before);
    CHECK(f.store().entries.size() == 1);
    CHECK(has(real->summary(), "1 merged, 1 dropped, 0 linked"));
}

TEST_CASE("consolidate: a memory file that cannot be read is an error and nothing is changed") {
    Fx f;
    fsys::create_directories(f.file().parent_path());
    std::ofstream(f.file(), std::ios::binary) << "[1]";
    auto r = f.run(f.rules_only(true));
    REQUIRE_FALSE(r);
    CHECK(fsys::exists(f.file()));
    CHECK_FALSE(fsys::exists(f.backup()));
}

TEST_CASE("consolidate model: a valid reply is applied, with its reasons; <private> text it writes is cut") {
    Fx f;
    const std::string a = f.add("decision", "Menus use the pixel font");
    const std::string b = f.add("decision", "All menus are drawn with pixel.ttf at 16 px");
    const std::string c = f.add("fact", "The level editor is a scene");
    const std::string d = f.add("fact", "Levels are saved as scene files");
    int calls = 0;
    std::string seen;
    const std::string reply =
        R"({"merge":[{"keep":")" + a + R"(","drop":[")" + b +
        R"("],"text":"Menus use the pixel font at 16 px <private>sk-secret</private>","reason":"b says what a says, with the size"}],)"
        R"("link":[{"a":")" + c + R"(","b":")" + d + R"(","reason":"both about level files"}]})";
    auto r = f.run(with_model("Here you go:\n```json\n" + reply + "\n```", &calls, &seen));
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK(calls == 1);
    CHECK(has(seen, "mem-1 | decision"));
    CHECK(r->modelUsed);
    REQUIRE(r->merged.size() == 1);
    CHECK(r->merged[0]["by"] == "model");
    CHECK(r->merged[0]["kept"] == a);
    CHECK(has(r->merged[0]["reason"].get<std::string>(), "size"));
    REQUIRE(r->linked.size() == 1);
    CHECK(r->linked[0]["by"] == "model");
    CHECK(r->ignored.empty());
    const MemoryStore s = f.store();
    CHECK(f.find(s, a)->text == "Menus use the pixel font at 16 px");
    CHECK(f.find(s, b) == nullptr);
    CHECK(f.find(s, c)->links == std::vector<std::string>{d});
    CHECK(f.find(s, d)->links == std::vector<std::string>{c});
    CHECK(fsys::exists(f.backup()));
}

TEST_CASE("consolidate model: an invented id, another kind and a repeated id are ignored, never applied") {
    Fx f;
    const std::string a = f.add("decision", "Menus use the pixel font");
    const std::string b = f.add("decision", "Ten levels, no more");
    const std::string fact = f.add("fact", "The font is fonts/pixel.ttf");
    (void)fact;
    f.touch("fonts/pixel.ttf");
    const std::string reply =
        R"({"merge":[{"keep":"mem-99","drop":[")" + a + R"("]},)"        // invented keep
        R"({"keep":")" + a + R"(","drop":["mem-42"]},)"                    // invented drop
        R"({"keep":")" + a + R"(","drop":["mem-3"]},)"                     // a fact into a decision
        R"({"keep":")" + a + R"(","drop":[")" + b + R"(",")" + b + R"("]},)"  // the same id twice
        R"({"keep":")" + a + R"(","drop":[]}],)"                           // nothing to merge
        R"("link":[{"a":")" + a + R"(","b":"mem-77"},{"a":")" + a + R"(","b":")" + a + R"("}]})";
    auto r = f.run(with_model(reply));
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK(r->modelUsed);
    CHECK(r->merged.empty());
    CHECK(r->linked.empty());
    CHECK(r->ignored.size() == 7);
    bool sawInvented = false;
    for (const Json& i : r->ignored) sawInvented = sawInvented || has(i["why"].get<std::string>(), "invented");
    CHECK(sawInvented);
    CHECK_FALSE(r->changed);
    CHECK(f.store().entries.size() == 3);
}

TEST_CASE("consolidate model: a reply that is not the JSON asked for, or a model that fails, keeps the rules' result") {
    for (const std::string reply : {std::string("I think you should merge mem-1 and mem-2."), std::string("{\"merge\":\"all\"}"),
                                    std::string("[1,2]"), std::string("{\"merge\":[{\"keep\":1,\"drop\":[]}]}")}) {
        Fx f;
        f.add("fact", "The camera follows the player closely");
        f.add("fact", "The camera follows the player closely!");
        f.add("decision", "Ten levels, no more");
        auto r = f.run(with_model(reply));
        REQUIRE_MESSAGE(r, r.error().message);
        CHECK_FALSE(r->modelUsed);
        CHECK(has(r->modelNote, "rules' result stands"));
        CHECK(r->merged.size() == 1);  // the rules still ran
        CHECK(r->merged[0]["by"] == "rules");
        CHECK(f.store().entries.size() == 2);
    }
    Fx f;
    f.add("fact", "The camera follows the player closely");
    f.add("decision", "Ten levels, no more");
    ConsolidateOptions failing;
    failing.model = [](const std::string&, const std::string&) -> Result<std::string> { return make_error("network is down"); };
    auto r = f.run(failing);
    REQUIRE(r);
    CHECK_FALSE(r->modelUsed);
    CHECK(has(r->modelNote, "network is down"));
    CHECK_FALSE(r->changed);
}

TEST_CASE("consolidate model: asked only when there is something to ask about, and never in a rules-only pass") {
    Fx f;
    f.add("fact", "The camera follows the player closely");
    f.add("fact", "The camera follows the player closely.");  // the rules leave one entry: nothing to ask
    int calls = 0;
    auto r = f.run(with_model("{}", &calls));
    REQUIRE(r);
    CHECK(calls == 0);
    f.add("decision", "Ten levels, no more");
    ConsolidateOptions rules = with_model("{}", &calls);
    rules.useModel = false;
    REQUIRE(f.run(rules));
    CHECK(calls == 0);
    REQUIRE(f.run(with_model("{}", &calls)));
    CHECK(calls == 1);
}

TEST_CASE("ai.memory_consolidate: through the registry, a dry run first; the configured fast role answers") {
    Fx f;
    const std::string a = f.add("decision", "Menus use the pixel font");
    const std::string b = f.add("decision", "All menus are drawn with pixel.ttf");
    const std::string reply = R"({"merge":[{"keep":")" + a + R"(","drop":[")" + b + R"("],"reason":"same rule"}],"link":[]})";
    f.provider->script = {text_response(reply)};
    auto dry = f.registry.call("ai.memory_consolidate", Json::object({{"dryRun", true}}));
    REQUIRE_MESSAGE(dry.ok, dry.error.dump());
    CHECK(dry.result["dryRun"] == true);
    CHECK(dry.result["changed"] == true);
    CHECK(dry.result["counts"]["merged"] == 1);
    CHECK(dry.result["merged"][0]["by"] == "model");
    CHECK(dry.result["modelUsed"] == true);
    CHECK(f.store().entries.size() == 2);
    CHECK_FALSE(fsys::exists(f.backup()));

    f.provider->script = {text_response(reply)};
    f.provider->calls = 0;
    auto real = f.registry.call("ai.memory_consolidate");
    REQUIRE_MESSAGE(real.ok, real.error.dump());
    CHECK(real.result["changed"] == true);
    CHECK(real.result["summary"] == "1 merged, 0 dropped, 0 linked");
    CHECK(f.provider->calls == 1);
    CHECK(f.store().entries.size() == 1);
    CHECK(fsys::exists(f.backup()));

    // model:false never asks.
    f.add("fact", "The camera follows the player closely");
    f.add("fact", "Something else entirely different");
    f.provider->calls = 0;
    auto free = f.registry.call("ai.memory_consolidate", Json::object({{"model", false}}));
    REQUIRE(free.ok);
    CHECK(f.provider->calls == 0);
    CHECK_FALSE(free.result["modelUsed"].get<bool>());

    // An agent is not offered it (it spends tokens).
    CHECK(is_agent_tool_excluded("ai.memory_consolidate"));
    auto bad = f.registry.call("ai.memory_consolidate", Json::object({{"dryRun", "yes"}}));
    CHECK_FALSE(bad.ok);
}

TEST_CASE("memory.consolidateEveryRuns: parsed, written back, 20 by default, in the project settings too") {
    CHECK(default_config().memory.consolidateEveryRuns == 20);
    CHECK_FALSE(config_to_json(default_config()).contains("memory"));
    auto cfg = parse_config(Json::parse(R"({"memory":{"consolidateEveryRuns":5}})"), "ai.json");
    REQUIRE_MESSAGE(cfg, cfg.error().message);
    CHECK(cfg->memory.consolidateEveryRuns == 5);
    CHECK(config_to_json(*cfg)["memory"]["consolidateEveryRuns"] == 5);
    auto never = parse_config(Json::parse(R"({"memory":{"consolidateEveryRuns":0}})"), "ai.json");
    REQUIRE(never);
    CHECK(never->memory.consolidateEveryRuns == 0);
    CHECK_FALSE(parse_config(Json::parse(R"({"memory":{"consolidateEveryRuns":-1}})"), "ai.json").ok());
    CHECK_FALSE(parse_config(Json::parse(R"({"memory":{"every":3}})"), "ai.json").ok());
}

namespace {

struct RunFx : Fx {
    TempDir home;
    std::vector<AgentEvent> events;
    SessionResult run_once() {
        SessionOptions so;
        so.projectDir = proj.str();
        so.env = fake_env({{"HOME", home.str()}});
        so.extensionsTrustPath = (home.path / "ai-trust.json").string();
        AgentSession s(registry, cfg, so);
        s.set_provider_factory([this](const ProviderConfig&) -> Result<std::shared_ptr<ChatProvider>> {
            return std::static_pointer_cast<ChatProvider>(provider);
        });
        s.set_event_handler([this](const AgentEvent& e) { events.push_back(e); });
        provider->script.push_back(text_response("done"));
        return s.run("go");
    }
    bool said(const std::string& part) const {
        for (const AgentEvent& e : events)
            if (e.type == AgentEvent::Type::Info && has(e.text, part)) return true;
        return false;
    }
};

}  // namespace

TEST_CASE("memory.consolidateEveryRuns: every N-th finished run tidies the memory, off by 0, never without a memory file") {
    RunFx f;
    f.cfg.memory.consolidateEveryRuns = 3;
    // No memory file yet: runs are not counted and no file is made.
    for (int i = 0; i < 3; ++i) REQUIRE(f.run_once().ok);
    CHECK_FALSE(fsys::exists(f.file()));
    CHECK_FALSE(f.said("Project memory tidied"));

    f.add("fact", "The camera follows the player closely");
    f.add("fact", "The camera follows the player closely.");
    REQUIRE(f.run_once().ok);
    REQUIRE(f.run_once().ok);
    CHECK(f.store().entries.size() == 2);  // two runs: not yet
    CHECK_FALSE(f.said("Project memory tidied"));
    const int callsBefore = f.provider->calls;
    REQUIRE(f.run_once().ok);  // the third
    CHECK(f.said("Project memory tidied: 1 merged"));
    CHECK(f.store().entries.size() == 1);
    CHECK(fsys::exists(f.backup()));
    CHECK(f.provider->calls == callsBefore + 1);  // the run's own call only: the rules left one entry, nothing to ask a model

    // 0 = never.
    RunFx never;
    never.cfg.memory.consolidateEveryRuns = 0;
    never.add("fact", "The camera follows the player closely");
    never.add("fact", "The camera follows the player closely.");
    for (int i = 0; i < 4; ++i) REQUIRE(never.run_once().ok);
    CHECK(never.store().entries.size() == 2);
    CHECK_FALSE(never.said("tidied"));
}
