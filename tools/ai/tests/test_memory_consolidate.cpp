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
    Result<ConsolidateResult> run(const ConsolidateOptions& o) {
        return memory_consolidate(proj.str(), cfg, registry, o);
    }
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
    const std::string b = f.add("preference", "menus use the  PIXEL font!", "ai", {other});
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
    CHECK(kept->source == "ai");
    CHECK(kept->links == std::vector<std::string>{other});  // the links of both are joined
    CHECK(f.find(s, b) == nullptr);
    // The entry that went away is on the deleted list (its text and links), so it can be restored.
    REQUIRE(s.deleted.size() == 1);
    CHECK(s.deleted[0].entry.id == b);
    CHECK(s.deleted[0].entry.text == "menus use the  PIXEL font!");
    CHECK(s.deleted[0].entry.links == std::vector<std::string>{other});
    CHECK(s.deleted[0].reason == "merged into " + a);
    CHECK(s.deleted[0].automatic);
}

TEST_CASE("consolidate rules: a text inside a longer one of the same kind is merged into it; short texts and other "
          "kinds are not") {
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
    CHECK(f.find(s, shortOld)->text ==
          "The player moves at 4 units per second on flat ground, 2 on mud");  // ...with the longer text
    CHECK(f.find(s, longNew) == nullptr);
    CHECK(f.find(s, tiny));  // under 12 characters: too short to say it is the same
    CHECK(f.find(s, tinyLong));
    CHECK(f.find(s, decision));
}

TEST_CASE("consolidate rules: a fact that names a file or a command that is gone is dropped (and can be restored); the "
          "rest stays") {
    Fx f;
    f.touch("factoria.json", "{}");
    f.touch("scripts/player.js");
    f.touch("data/levels.json");
    const std::string gone = f.add("fact", "Movement lives in `scripts/old_player.js`");
    const std::string here = f.add("fact", "Movement lives in `scripts/player.js`");
    const std::string noCmd = f.add("fact", "Load a scene with `scene.gone_command` first");
    const std::string cmd = f.add("fact", "List things with `scene.list_entities`");
    const std::string unquoted = f.add("fact", "The levels are in data/missing_levels.json for now");
    const std::string decision = f.add("decision", "Never use `scripts/old_player.js` again");  // only facts go stale
    const std::string built = f.add("fact", "The web build goes to `build/web/index.html`");    // made on this computer
    const std::string plain = f.add("fact", "Version 1.2 of the player is final.");             // not a file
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

TEST_CASE(
    "consolidate: a dry run reports what would change and writes nothing; a real run keeps a backup of the old file") {
    Fx f;
    f.touch("factoria.json", "{}");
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
    // A real run reports it too and leaves the file where it is (only a command that stores something moves a broken file aside).
    for (bool useModel : {false, true}) {
        ConsolidateOptions o = f.rules_only();
        o.useModel = useModel;
        REQUIRE_FALSE(f.run(o));
        CHECK(fsys::exists(f.file()));
        CHECK(read_file(f.file().string()) == "[1]");
        CHECK_FALSE(fsys::exists(f.backup()));
        int broken = 0;
        for (const auto& it : fsys::directory_iterator(f.file().parent_path()))
            if (has(it.path().filename().string(), "broken")) ++broken;
        CHECK(broken == 0);
    }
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
        R"("link":[{"a":")" +
        c + R"(","b":")" + d + R"(","reason":"both about level files"}]})";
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
    const std::string reply = R"({"merge":[{"keep":"mem-99","drop":[")" + a +
                              R"("]},)"  // invented keep
                              R"({"keep":")" +
                              a +
                              R"(","drop":["mem-42"]},)"  // invented drop
                              R"({"keep":")" +
                              a +
                              R"(","drop":["mem-3"]},)"  // a fact into a decision
                              R"({"keep":")" +
                              a + R"(","drop":[")" + b + R"(",")" + b +
                              R"("]},)"  // the same id twice
                              R"({"keep":")" +
                              a +
                              R"(","drop":[]}],)"  // nothing to merge
                              R"("link":[{"a":")" +
                              a + R"(","b":"mem-77"},{"a":")" + a + R"(","b":")" + a + R"("}]})";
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
    for (const std::string& reply : std::vector<std::string>{std::string("I think you should merge mem-1 and mem-2."),
                                                             std::string("{\"merge\":\"all\"}"), std::string("[1,2]"),
                                                             std::string("{\"merge\":[{\"keep\":1,\"drop\":[]}]}")}) {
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
    failing.model = [](const std::string&, const std::string&) -> Result<std::string> {
        return make_error("network is down");
    };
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

TEST_CASE("consolidate rules: a merge keeps the removed entry and the survivor's old text, and both can be restored") {
    Fx f;
    const std::string shortOld = f.add("fact", "The player moves at 4 units per second", "ai", {});
    const std::string other = f.add("decision", "Ten levels, no more");
    const std::string longNew =
        f.add("fact", "The player moves at 4 units per second on flat ground, 2 on mud", "ai", {other});
    REQUIRE(f.run(f.rules_only()));
    MemoryStore s = f.store();
    REQUIRE(s.entries.size() == 2);
    CHECK(f.find(s, shortOld)->text == "The player moves at 4 units per second on flat ground, 2 on mud");
    REQUIRE(s.deleted.size() == 2);
    std::string oldCopy;
    for (const MemoryDeleted& d : s.deleted) {
        CHECK(has(d.reason, "merged into " + shortOld));
        CHECK(d.automatic);
        if (d.entry.id == longNew) {
            CHECK(d.entry.links == std::vector<std::string>{other});  // its links are kept too
        } else {
            CHECK(d.entry.text == "The player moves at 4 units per second");  // the text that was rewritten
            CHECK(d.entry.id != shortOld);  // a fresh id: the survivor still uses its own
            oldCopy = d.entry.id;
        }
    }
    REQUIRE_FALSE(oldCopy.empty());
    REQUIRE(memory_restore(f.proj.str(), longNew));
    REQUIRE(memory_restore(f.proj.str(), oldCopy));
    s = f.store();
    CHECK(s.entries.size() == 4);
    CHECK(f.find(s, oldCopy)->text == "The player moves at 4 units per second");
    CHECK(s.deleted.empty());
}

TEST_CASE("consolidate: the five newest backups are kept, never only the last one") {
    Fx f;
    for (int round = 0; round < 7; ++round) {
        const std::string tag = std::string(1, static_cast<char>('a' + round));
        f.add("fact", "Round " + tag + " camera follows the player closely");
        f.add("fact", "Round " + tag + " camera follows the PLAYER closely.");
        auto r = f.run(f.rules_only());
        REQUIRE_MESSAGE(r, r.error().message);
        REQUIRE(r->changed);
    }
    fsys::path p = f.backup();
    CHECK(fsys::exists(p));
    for (int n = 1; n <= 4; ++n) {
        fsys::path q = f.backup();
        q += "." + std::to_string(n);
        CHECK_MESSAGE(fsys::exists(q), q.string());
    }
    fsys::path gone = f.backup();
    gone += ".5";
    CHECK_FALSE(fsys::exists(gone));
    // The newest backup is older than the file (it is the file before the last pass); the oldest kept is older still.
    CHECK(read_file(f.backup().string()) != read_file(f.file().string()));
    fsys::path oldest = f.backup();
    oldest += ".4";
    CHECK(read_file(oldest.string()) != read_file(f.backup().string()));
}

TEST_CASE("consolidate: a pass that would push out a deletion the user made is not applied, and says so") {
    Fx f;
    f.touch("factoria.json", "{}");
    // The deleted list is full of the user's own deletions.
    auto fill = memory_update(
        f.proj.str(),
        [](MemoryStore& st) -> Result<bool> {
            for (std::size_t i = 0; i < kMemoryMaxDeleted; ++i) {
                MemoryEntry e;
                e.id = memory_new_id(st);
                e.kind = "fact";
                e.source = "ai";
                e.text = "Deleted by hand " + std::to_string(i);
                memory_push_deleted(st, e, "deleted");
            }
            return true;
        },
        false);
    REQUIRE_MESSAGE(fill, fill.error().message);
    f.add("fact", "The camera follows the player closely");
    f.add("fact", "The camera follows the PLAYER closely.");
    f.add("fact", "Gone: `scripts/missing.js`");
    const std::string before = read_file(f.file().string());
    auto r = f.run(f.rules_only());
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK_FALSE(r->changed);
    CHECK(r->merged.empty());
    CHECK(r->dropped.empty());
    REQUIRE(r->notes.size() == 1);
    CHECK(has(r->notes[0], "nothing was changed"));
    CHECK(has(r->summary(), "nothing was changed"));
    CHECK(read_file(f.file().string()) == before);
    CHECK(f.store().deleted.size() == kMemoryMaxDeleted);
}

TEST_CASE("consolidate: automatic originals are forgotten first, the user's own deletions last") {
    MemoryStore st;
    for (std::size_t i = 0; i < 3; ++i) {
        MemoryEntry e;
        e.id = memory_new_id(st);
        e.kind = "fact";
        e.text = "by hand " + std::to_string(i);
        memory_push_deleted(st, e, "deleted");
    }
    for (std::size_t i = 0; i < kMemoryMaxDeleted; ++i) {
        MemoryEntry e;
        e.id = memory_new_id(st);
        e.kind = "fact";
        e.text = "automatic " + std::to_string(i);
        memory_push_deleted(st, e, "merged into mem-1", true);
    }
    CHECK(st.deleted.size() == kMemoryMaxDeleted);
    std::size_t byHand = 0;
    for (const MemoryDeleted& d : st.deleted) byHand += d.automatic ? 0 : 1;
    CHECK(byHand == 3);  // the 3 older deletions made by a person are still there
}

TEST_CASE(
    "consolidate rules: a text is inside another only as whole words, and entries of different sources never merge") {
    Fx f;
    const std::string four = f.add("fact", "the player speed is 4");
    const std::string forty = f.add("fact", "the player speed is 40 on mud");
    const std::string inside = f.add("fact", "the player speed is 4 on mud");
    const std::string mine = f.add("preference", "Menus use the pixel font", "user");
    const std::string note = f.add("preference", "Menus use the pixel font", "ai");
    auto r = f.run(f.rules_only(true));
    REQUIRE(r);
    // "speed is 4" is inside "speed is 4 on mud" (whole words), not inside "speed is 40 on mud".
    REQUIRE(r->merged.size() == 1);
    CHECK(r->merged[0]["kept"] == four);
    CHECK(r->merged[0]["removed"] == Json::array({inside}));
    (void)forty;
    (void)mine;
    (void)note;
    CHECK(r->merged.size() == 1);  // the user's and the ai's identical entries stay two
    CHECK(f.store().entries.size() == 5);
}

TEST_CASE("consolidate rules: things that only look like a file are never dropped as a missing file") {
    Fx f;
    f.touch("factoria.json", "{}");
    f.add("fact", "The frame budget is `16.6/33.3` ms");
    f.add("fact", "Quality goes 3.5/4.0 in the review");
    f.add("fact", "Docs are at example.com/guide.md for now");
    f.add("fact", "The icon comes from C:/art/icon.png on the artist's PC");
    f.add("fact", "The sprite is `player.png`");
    f.add("fact", "Use ratio 1/2 for the splits");
    f.add("fact", "Open https://example.com/docs/a.md and read it");
    const std::string gone = f.add("fact", "Movement lives in `scripts/old_player.js`");
    auto r = f.run(f.rules_only());
    REQUIRE_MESSAGE(r, r.error().message);
    REQUIRE(r->dropped.size() == 1);
    CHECK(r->dropped[0]["id"] == gone);
    CHECK(r->notes.empty());
    CHECK(f.store().entries.size() == 7);
}

TEST_CASE("consolidate rules: with no factoria.json, or with most cited files missing, nothing is dropped and the "
          "summary says why") {
    {
        Fx f;  // not a project folder
        f.add("fact", "Movement lives in `scripts/old_player.js`");
        f.add("fact", "Camera code is in `scripts/camera.js`");
        auto r = f.run(f.rules_only());
        REQUIRE(r);
        CHECK(r->dropped.empty());
        CHECK_FALSE(r->changed);
        REQUIRE(r->notes.size() == 1);
        CHECK(has(r->notes[0], "factoria.json"));
        CHECK(has(r->summary(), "factoria.json"));
        CHECK(f.store().entries.size() == 2);
    }
    {
        Fx f;  // a project, but 4 of the 5 files the facts name are missing: probably not the project that was loaded
        f.touch("factoria.json", "{}");
        f.touch("scripts/a.js");
        for (const char* name : {"b", "c", "d", "e"})
            f.add("fact", std::string("Uses `scripts/") + name + ".js` heavily");
        f.add("fact", "Uses `scripts/a.js` heavily");
        auto r = f.run(f.rules_only());
        REQUIRE(r);
        CHECK(r->dropped.empty());
        REQUIRE(r->notes.size() == 1);
        CHECK(has(r->notes[0], "4 of the 5"));
        CHECK(f.store().entries.size() == 5);
    }
    {
        Fx f;  // 2 of 5 missing: the usual case of a few stale facts
        f.touch("factoria.json", "{}");
        for (const char* name : {"a", "b", "c"}) f.touch(std::string("scripts/") + name + ".js");
        for (const char* name : {"a", "b", "c", "d", "e"})
            f.add("fact", std::string("Uses `scripts/") + name + ".js` heavily");
        auto r = f.run(f.rules_only());
        REQUIRE(r);
        CHECK(r->dropped.size() == 2);
        CHECK(r->notes.empty());
    }
}

TEST_CASE("consolidate rules: a project.* command is kept when the project has JS tools; an unknown one of another "
          "group is dropped") {
    Fx f;
    f.touch("factoria.json", "{}");
    f.touch("tools/bake.js", "// tool");
    CommandInfo proj;
    proj.name = "project.bake";
    proj.summary = "A tool of the project.";
    f.registry.add(proj, [](const Json&) { return Json::object(); });
    const std::string kept = f.add("fact", "Run `project.gone_tool` before a release");
    const std::string dropped = f.add("fact", "Run `scene.gone_command` before a release");
    auto r = f.run(f.rules_only());
    REQUIRE_MESSAGE(r, r.error().message);
    REQUIRE(r->dropped.size() == 1);
    CHECK(r->dropped[0]["id"] == dropped);
    CHECK(f.find(f.store(), kept));
    // Without tools/*.js the same fact is judged by the registry.
    Fx g;
    g.touch("factoria.json", "{}");
    g.registry.add(proj, [](const Json&) { return Json::object(); });
    const std::string stale = g.add("fact", "Run `project.gone_tool` before a release");
    auto r2 = g.run(g.rules_only());
    REQUIRE(r2);
    REQUIRE(r2->dropped.size() == 1);
    CHECK(r2->dropped[0]["id"] == stale);
}

TEST_CASE("consolidate model: the user's entries are never removed or rewritten, and a text that is not theirs is "
          "stored as ai") {
    Fx f;
    const std::string mine = f.add("decision", "Menus use the pixel font", "user");
    const std::string note = f.add("decision", "All menus are drawn with pixel.ttf at 16 px", "ai");
    const std::string a = f.add("fact", "The level editor is a scene", "ai");
    const std::string b = f.add("fact", "Levels are saved as scene files", "ai");
    // 1. the model drops the user's entry in favour of an ai note: ignored.
    // 2. the model merges an ai note into the user's entry and writes its own text: the user's text stays, the source stays user.
    // 3. the model merges two ai entries with its own text: the result is the model's text, source ai.
    const std::string reply = R"({"merge":[{"keep":")" + note + R"(","drop":[")" + mine +
                              R"("],"text":"model words one","reason":"x"},)"
                              R"({"keep":")" +
                              mine + R"(","drop":[")" + note +
                              R"("],"text":"model words two","reason":"y"},)"
                              R"({"keep":")" +
                              a + R"(","drop":[")" + b +
                              R"("],"text":"The level editor is a scene saved as scene files","reason":"z"}]})";
    auto r = f.run(with_model(reply));
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK(r->ignored.size() == 1);
    CHECK(has(r->ignored[0]["why"].get<std::string>(), "user"));
    REQUIRE(r->merged.size() == 2);
    const MemoryStore s = f.store();
    REQUIRE(f.find(s, mine));
    CHECK(f.find(s, mine)->text == "Menus use the pixel font");
    CHECK(f.find(s, mine)->source == "user");
    CHECK(f.find(s, note) == nullptr);
    REQUIRE(f.find(s, a));
    CHECK(f.find(s, a)->text == "The level editor is a scene saved as scene files");
    CHECK(f.find(s, a)->source == "ai");
    // what the merges replaced can be restored
    bool oldA = false, noteGone = false;
    for (const MemoryDeleted& d : s.deleted) {
        oldA = oldA || (d.entry.text == "The level editor is a scene" && d.entry.id != a);
        noteGone = noteGone || (d.entry.id == note && has(d.reason, "merged into " + mine));
    }
    CHECK(oldA);
    CHECK(noteGone);
}

TEST_CASE("consolidate model: it may only operate on the entries it was shown (the newest 150)") {
    Fx f;
    MemoryStore st;
    for (int i = 0; i < 155; ++i) {
        MemoryEntry e;
        e.id = memory_new_id(st);
        e.kind = "fact";
        e.source = "ai";
        char buf[16];
        std::snprintf(buf, sizeof buf, "%04d", i);
        e.text = std::string("Distinct note number ") + buf + " about nothing";
        e.created = e.lastSeen =
            "2026-01-01T00:00:" + std::string(i % 60 < 10 ? "0" : "") + std::to_string(i % 60) + "Z";
        st.entries.push_back(e);
    }
    // lastSeen decides what is sent: the first 5 are the oldest.
    for (int i = 0; i < 155; ++i)
        st.entries[static_cast<std::size_t>(i)].lastSeen = i < 5 ? "2020-01-01T00:00:00Z" : "2026-01-01T00:00:00Z";
    auto saved = memory_update(
        f.proj.str(),
        [&](MemoryStore& cur) -> Result<bool> {
            cur = st;
            return true;
        },
        false);
    REQUIRE_MESSAGE(saved, saved.error().message);
    const std::string reply = R"({"merge":[{"keep":"mem-1","drop":["mem-2"],"reason":"never shown"},)"
                              R"({"keep":"mem-20","drop":["mem-21"],"reason":"shown"}],)"
                              R"("link":[{"a":"mem-3","b":"mem-30","reason":"one never shown"}]})";
    std::string seen;
    auto r = f.run(with_model(reply, nullptr, &seen));
    REQUIRE_MESSAGE(r, r.error().message);
    CHECK_FALSE(has(seen, "mem-1 |"));
    CHECK(has(seen, "mem-20 |"));
    CHECK(r->merged.size() == 1);
    CHECK(r->merged[0]["kept"] == "mem-20");
    CHECK(r->linked.empty());
    CHECK(r->ignored.size() == 2);
    for (const Json& i : r->ignored) CHECK(has(i["why"].get<std::string>(), "not among the entries"));
}

TEST_CASE("ai.memory_consolidate: through the registry, a dry run first; the configured fast role answers") {
    Fx f;
    const std::string a = f.add("decision", "Menus use the pixel font");
    const std::string b = f.add("decision", "All menus are drawn with pixel.ttf");
    const std::string reply =
        R"({"merge":[{"keep":")" + a + R"(","drop":[")" + b + R"("],"reason":"same rule"}],"link":[]})";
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
    // The model part of the automatic pass is opt-in.
    CHECK_FALSE(default_config().memory.consolidateWithModel);
    auto withModel = parse_config(Json::parse(R"({"memory":{"consolidateWithModel":true}})"), "ai.json");
    REQUIRE_MESSAGE(withModel, withModel.error().message);
    CHECK(withModel->memory.consolidateWithModel);
    CHECK(config_to_json(*withModel)["memory"]["consolidateWithModel"] == true);
}

namespace {

struct RunFx : Fx {
    TempDir home;
    std::vector<AgentEvent> events;
    std::vector<ChatResponse>
        after;  // what the provider answers after the run's own "done" (a model pass of the memory)
    SessionResult run_once(bool fails = false) {
        SessionOptions so;
        so.projectDir = proj.str();
        so.env = fake_env({{"HOME", home.str()}});
        so.extensionsTrustPath = (home.path / "ai-trust.json").string();
        AgentSession s(registry, cfg, so);
        s.set_provider_factory([this](const ProviderConfig&) -> Result<std::shared_ptr<ChatProvider>> {
            return std::static_pointer_cast<ChatProvider>(provider);
        });
        s.set_event_handler([this](const AgentEvent& e) { events.push_back(e); });
        if (!fails) provider->script.push_back(text_response("done"));  // no answer scripted: the run ends in an error
        for (const ChatResponse& r : after) provider->script.push_back(r);
        return s.run("go");
    }
    bool said(const std::string& part) const {
        for (const AgentEvent& e : events)
            if (e.type == AgentEvent::Type::Info && has(e.text, part)) return true;
        return false;
    }
};

}  // namespace

TEST_CASE(
    "memory.consolidateEveryRuns: every N-th finished run tidies the memory, off by 0, never without a memory file") {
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
    CHECK(f.provider->calls ==
          callsBefore + 1);  // the run's own call only: the rules left one entry, nothing to ask a model

    // 0 = never.
    RunFx never;
    never.cfg.memory.consolidateEveryRuns = 0;
    never.add("fact", "The camera follows the player closely");
    never.add("fact", "The camera follows the player closely.");
    for (int i = 0; i < 4; ++i) REQUIRE(never.run_once().ok);
    CHECK(never.store().entries.size() == 2);
    CHECK_FALSE(never.said("tidied"));
}

TEST_CASE("memory.consolidateEveryRuns: the automatic pass is rules-only unless memory.consolidateWithModel, and it "
          "comes after Done") {
    for (bool opt : {false, true}) {
        RunFx f;
        f.cfg.memory.consolidateEveryRuns = 1;
        f.cfg.memory.consolidateWithModel = opt;
        f.add("fact", "The camera follows the player closely");
        f.add("fact", "The camera follows the player closely.");
        f.add("decision", "Ten levels, no more");
        f.add("decision", "Menus use the pixel font");
        f.after = {text_response(R"({"merge":[],"link":[{"a":"mem-3","b":"mem-4","reason":"both are rules"}]})")};
        const int before = f.provider->calls;
        SessionResult r = f.run_once();
        REQUIRE(r.ok);
        CHECK(f.provider->calls == before + (opt ? 2 : 1));  // the run's own call, and the model's only when opted in
        CHECK(f.store().entries.size() == 3);
        CHECK(f.said("Project memory tidied"));
        CHECK(has(f.store().entries.back().links.empty() ? std::string() : f.store().entries.back().links.front(),
                  "mem") == opt);
        // The chat's answer is out before the memory is tidied.
        int done = -1, tidied = -1;
        for (std::size_t i = 0; i < f.events.size(); ++i) {
            if (f.events[i].type == AgentEvent::Type::Done) done = static_cast<int>(i);
            if (f.events[i].type == AgentEvent::Type::Info && has(f.events[i].text, "Project memory tidied"))
                tidied = static_cast<int>(i);
        }
        CHECK(done >= 0);
        CHECK(tidied > done);
    }
}

TEST_CASE("memory.consolidateEveryRuns: a run that ended in an error is not counted") {
    RunFx f;
    f.cfg.memory.consolidateEveryRuns = 2;
    f.add("fact", "The camera follows the player closely");
    f.add("fact", "The camera follows the player closely.");
    for (int i = 0; i < 4; ++i) CHECK_FALSE(f.run_once(true).ok);
    CHECK(f.store().entries.size() == 2);
    CHECK_FALSE(f.said("tidied"));
    REQUIRE(f.run_once().ok);  // the first counted run
    CHECK(f.store().entries.size() == 2);
    REQUIRE(f.run_once().ok);  // the second
    CHECK(f.store().entries.size() == 1);
}
