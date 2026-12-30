// The non-UI half of the Memory window (ai_memory_model.h): grouping and search, the age of an entry, what the add box refuses, the lines
// of the Tidy preview, and the model driving the real ai.memory* commands on a temporary project.
#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <thread>

#include "ai_memory_model.h"
#include "editor_rig.h"
#include "doctest.h"
#include "fa/core/fs.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

using fa::editor::testing::en;

namespace {

struct TempProject {
    stdfs::path dir = fs::make_temp_dir("fa_ai_memory_model").value();
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::string path() const { return fs::path_to_utf8(dir); }
};

ai::AiCommandOptions options() {
    ai::AiCommandOptions o;
    o.loadConfig = []() -> Result<ai::AiConfig> { return ai::default_config(); };
    return o;
}

ai::MemoryEntry entry(const char* id, const char* kind, const char* text, const char* source = "ai") {
    ai::MemoryEntry e;
    e.id = id;
    e.kind = kind;
    e.text = text;
    e.source = source;
    return e;
}

}  // namespace

TEST_CASE("memory window: entries are grouped by kind in a fixed order and the search keeps text or id matches") {
    const std::vector<ai::MemoryEntry> all = {
        entry("mem-1", "preference", "Menus use the pixel font"), entry("mem-2", "fact", "The player is a cat"),
        entry("mem-3", "decision", "Ten levels, no more"), entry("mem-4", "fact", "Enemies are dogs")};
    const auto groups = memory_groups(all, "");
    REQUIRE(groups.size() == 3);
    CHECK(groups[0].kind == "fact");
    CHECK(en(groups[0].title) == "Facts");
    CHECK(groups[0].entries.size() == 2);
    CHECK(groups[0].entries[0].id == "mem-2");  // the order of the list is kept inside a group
    CHECK(groups[1].kind == "decision");
    CHECK(groups[2].kind == "preference");

    const auto cat = memory_groups(all, "CAT");
    REQUIRE(cat.size() == 1);
    CHECK(cat[0].entries[0].id == "mem-2");
    const auto byId = memory_groups(all, "mem-3");
    REQUIRE(byId.size() == 1);
    CHECK(byId[0].kind == "decision");
    CHECK(memory_groups(all, "zebra").empty());
    CHECK(memory_groups({}, "").empty());
}

TEST_CASE("memory window: the age of an entry reads from the memory's own time format") {
    const long long t = memory_epoch_seconds("2026-12-09T10:00:00Z");
    CHECK(t == 1796810400);
    CHECK(memory_epoch_seconds("1970-01-02T00:00:00Z") == 86400);
    CHECK(memory_epoch_seconds("2026-12-09 10:00:00") == -1);
    CHECK(memory_epoch_seconds("") == -1);
    CHECK(memory_epoch_seconds("2026-13-09T10:00:00Z") == -1);
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t + 20)) == "just now");
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t - 500)) == "just now");  // a clock a little behind
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t + 5 * 60)) == "5 min ago");
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t + 3 * 3600)) == "3 h ago");
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t + 86400)) == "1 day ago");
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t + 5 * 86400)) == "5 days ago");
    CHECK(en(memory_age_label("2026-12-09T10:00:00Z", t + 90LL * 86400)) == "2026-12-09");
    CHECK(en(memory_age_label("not a time", t)) == "not a time");
}

TEST_CASE("memory window: the add box says what it will not store") {
    CHECK(memory_text_problem("Use the pixel font").empty());
    CHECK(en(memory_text_problem("  \n ")).find("empty") != std::string::npos);
    CHECK(en(memory_text_problem("<private>only a secret</private>")).find("Nothing to store") != std::string::npos);
    CHECK(memory_text_problem("Keep <private>this</private> out").empty());
    CHECK(memory_text_problem(std::string(ai::kMemoryMaxTextBytes, 'x')).empty());
    const std::string tooLong = en(memory_text_problem(std::string(ai::kMemoryMaxTextBytes + 1, 'x')));
    CHECK(tooLong.find("Too long") != std::string::npos);
    CHECK(tooLong.find(std::to_string(ai::kMemoryMaxTextBytes)) != std::string::npos);
    CHECK(memory_has_private("a <PRIVATE>b</private> c"));
    CHECK_FALSE(memory_has_private("a b c"));
}

TEST_CASE("memory window: the Tidy preview lists every operation and note in plain lines") {
    const Json r = Json::parse(R"({
      "merged":[{"kept":"mem-1","removed":["mem-2","mem-5"],"reason":"same text","by":"rules"}],
      "dropped":[{"id":"mem-3","kind":"fact","text":"x","reason":"names a missing file","by":"rules"}],
      "linked":[{"a":"mem-1","b":"mem-4","reason":"same file","by":"rules"}],
      "ignored":[{"what":"merge mem-9","why":"unknown id"}],
      "notes":["no factoria.json: stale facts were not judged"]})");
    const auto lines = memory_tidy_lines(r);
    REQUIRE(lines.size() == 5);
    CHECK(en(lines[0]) == "Merge mem-2, mem-5 into mem-1: same text");
    CHECK(en(lines[1]) == "Drop mem-3 (fact): names a missing file");
    CHECK(en(lines[2]) == "Link mem-1 and mem-4: same file");
    CHECK(en(lines[3]) == "Ignored (merge mem-9): unknown id");
    CHECK(en(lines[4]) == "Note: no factoria.json: stale facts were not judged");
    CHECK(memory_tidy_lines(Json::object()).empty());
    CHECK(memory_tidy_lines(Json()).empty());
}

TEST_CASE("memory window model: add stores as the user without the private text, and Undo takes the add back") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    m.refresh();
    CHECK(m.entries().empty());
    CHECK(m.error().empty());

    CHECK_FALSE(m.add("fact", "   "));
    CHECK(en(m.error()).find("empty") != std::string::npos);
    CHECK_FALSE(m.add("fact", "<private>key</private>"));
    CHECK(m.entries().empty());

    CHECK(m.add("decision", "Use the pixel<private>secret key</private> font"));
    REQUIRE(m.entries().size() == 1);
    const ai::MemoryEntry& e = m.entries()[0];
    CHECK(e.id == "mem-1");
    CHECK(e.text == "Use the pixel font");
    CHECK(e.kind == "decision");
    CHECK(e.source == "user");
    CHECK(en(m.notice()).find("without the <private> text") != std::string::npos);
    CHECK(m.can_undo());
    CHECK(en(m.undo_label()) == "adding mem-1");

    CHECK(m.undo());
    CHECK(m.entries().empty());
    REQUIRE(m.removed().size() == 1);
    CHECK(m.removed()[0].entry.id == "mem-1");
    CHECK_FALSE(m.can_undo());
    CHECK_FALSE(m.undo());
}

TEST_CASE("memory window model: an edit makes the entry the user's and Undo gives back the text, kind and source") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    {
        auto r = ai::memory_upsert(p.path(), entry("", "fact", "The player is a cat", "ai"));
        REQUIRE(r.ok());
    }
    m.refresh();
    REQUIRE(m.entries().size() == 1);
    CHECK(m.entries()[0].source == "ai");

    CHECK(m.edit("mem-1", "preference", "The player is a black cat"));
    CHECK(m.entries()[0].text == "The player is a black cat");
    CHECK(m.entries()[0].kind == "preference");
    CHECK(m.entries()[0].source == "user");
    CHECK(en(m.undo_label()) == "edit of mem-1");

    CHECK_FALSE(m.edit("mem-1", "fact", std::string(ai::kMemoryMaxTextBytes + 1, 'x')));
    CHECK(en(m.error()).find("Too long") != std::string::npos);
    CHECK(m.entries()[0].text == "The player is a black cat");  // a refused edit changes nothing
    CHECK_FALSE(m.edit("mem-9", "fact", "x"));
    CHECK(en(m.error()).find("mem-9") != std::string::npos);

    CHECK(m.undo());
    CHECK(m.entries()[0].text == "The player is a cat");
    CHECK(m.entries()[0].kind == "fact");
    CHECK(m.entries()[0].source == "ai");
}

TEST_CASE("memory window model: delete keeps the entry restorable and Undo of a delete restores it") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "One", "ai")).ok());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "Two", "user")).ok());
    m.refresh();
    REQUIRE(m.entries().size() == 2);

    CHECK(m.remove("mem-1"));
    CHECK(m.entries().size() == 1);
    CHECK(m.find("mem-1") == nullptr);
    REQUIRE(m.removed().size() == 1);
    CHECK(m.removed()[0].reason == "deleted");

    CHECK(m.undo());
    CHECK(m.find("mem-1") != nullptr);
    CHECK(m.removed().empty());

    CHECK(m.remove("mem-2"));
    CHECK(m.restore("mem-2"));
    CHECK(m.find("mem-2") != nullptr);
    CHECK_FALSE(m.remove("mem-77"));
    CHECK(en(m.error()).find("mem-77") != std::string::npos);
    CHECK_FALSE(m.restore("mem-77"));
}

TEST_CASE("memory window model: a file changed by somebody else is noticed with one stat and read again") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    m.refresh();
    CHECK_FALSE(m.changed_on_disk());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "An agent wrote this", "ai")).ok());
    CHECK(m.changed_on_disk());
    m.refresh();
    CHECK_FALSE(m.changed_on_disk());
    CHECK(m.entries().size() == 1);

    // A file that cannot be read is an error that says so, and the entries are empty rather than stale.
    {
        std::ofstream out(p.dir / ".factoria" / "ai" / "memory.json", std::ios::binary);
        out << "{ not json";
    }
    m.refresh();
    CHECK(m.entries().empty());
    CHECK(en(m.error()).find("Cannot read the project memory") != std::string::npos);
    CHECK(m.changed_on_disk() == false);
}

TEST_CASE("memory window model: a read aside keeps what it had until it is taken, and a newer read drops it") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "One", "ai")).ok());
    m.refresh_aside();
    CHECK(m.reading());
    CHECK(m.entries().empty());
    CHECK(m.revision() == 0);
    m.wait_read();
    CHECK_FALSE(m.reading());
    REQUIRE(m.entries().size() == 1);
    CHECK_FALSE(m.changed_on_disk());

    m.refresh_aside();
    CHECK(m.add("fact", "Two"));  // reads again itself: the older answer must not come back over it
    CHECK_FALSE(m.reading());
    CHECK_FALSE(m.poll_read());
    CHECK(m.entries().size() == 2);

    std::ofstream(p.dir / ai::kMemoryFile, std::ios::trunc) << "{ not json";
    m.refresh_aside();
    m.wait_read();
    CHECK(m.entries().empty());
    CHECK(m.unreadable());
    CHECK(en(m.error()).find("Cannot read the project memory: ") == 0);
}

TEST_CASE("memory window model: Tidy shows a dry run that writes nothing, then Apply merges and keeps a backup") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "Ten levels, no more", "ai")).ok());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "ten levels, no more", "ai")).ok());
    m.refresh();
    REQUIRE(m.tidy_available());
    const std::filesystem::path file = p.dir / ".factoria" / "ai" / "memory.json";
    const auto sizeBefore = stdfs::file_size(file);

    REQUIRE(m.start_tidy(true, false));
    m.wait_tidy();
    CHECK(m.poll_tidy());
    REQUIRE(m.tidy_report().has_value());
    CHECK(m.tidy_report()->ok);
    CHECK(m.tidy_report()->dryRun);
    CHECK(m.tidy_report()->result.value("changed", false));
    CHECK(m.entries().size() == 2);
    CHECK(stdfs::file_size(file) == sizeBefore);
    CHECK_FALSE(stdfs::exists(p.dir / ".factoria" / "ai" / "memory.json.bak"));
    const auto lines = memory_tidy_lines(m.tidy_report()->result);
    REQUIRE_FALSE(lines.empty());
    CHECK(en(lines[0]).rfind("Merge mem-2 into mem-1", 0) == 0);

    REQUIRE(m.start_tidy(false, false));
    m.wait_tidy();
    CHECK(m.poll_tidy());
    REQUIRE(m.tidy_report().has_value());
    CHECK(m.tidy_report()->ok);
    CHECK_FALSE(m.tidy_report()->dryRun);
    CHECK(m.entries().size() == 1);
    CHECK(m.entries()[0].id == "mem-1");
    REQUIRE(m.removed().size() >= 1);
    CHECK(m.removed()[0].reason.find("merged into mem-1") != std::string::npos);
    CHECK(stdfs::exists(p.dir / ".factoria" / "ai" / "memory.json.bak"));
    CHECK_FALSE(m.can_undo());  // an undo step may name an entry the pass merged away

    // The merged copy comes back with Restore.
    CHECK(m.restore("mem-2"));
    CHECK(m.entries().size() == 2);

    m.dismiss_tidy();
    CHECK_FALSE(m.tidy_report().has_value());
}

namespace {

// A text model that does not answer until it is let go (or the model's cancel flag is set): a Tidy that stays running.
struct GateProvider : ai::ChatProvider {
    std::atomic<bool> entered{false};
    std::atomic<bool> release{false};
    std::string name() const override { return "gate"; }
    Result<ai::ChatResponse> chat(const ai::ChatRequest&, const ai::ChatHooks&, const CancelFlag* cancel) override {
        entered = true;
        const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(20);  // a safety net, never reached
        while (!release && !(cancel && cancel->load()) && std::chrono::steady_clock::now() < limit)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        ai::ChatResponse r;
        r.message.role = ai::Role::Assistant;
        r.message.text = R"({"merge":[],"link":[]})";
        r.stopReason = ai::StopReason::EndTurn;
        return r;
    }
};

ai::AiCommandOptions gated_options(const std::shared_ptr<GateProvider>& gate) {
    ai::AiCommandOptions o = options();
    o.providerFactory = [gate](const ai::ProviderConfig&) -> Result<std::shared_ptr<ai::ChatProvider>> {
        return std::static_pointer_cast<ai::ChatProvider>(gate);
    };
    return o;
}

void wait_entered(const std::shared_ptr<GateProvider>& gate) {
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
    while (!gate->entered && std::chrono::steady_clock::now() < limit)
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    REQUIRE(gate->entered.load());
}

void seed_two(const TempProject& p) {
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "The camera follows the player", "ai")).ok());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "decision", "Menus use the pixel font", "ai")).ok());
}

}  // namespace

TEST_CASE("memory window model: while Tidy runs every change and Undo is refused and the file stays as it is") {
    TempProject p;
    auto gate = std::make_shared<GateProvider>();
    AiMemoryModel m(p.path(), gated_options(gate));
    seed_two(p);
    m.refresh();
    REQUIRE(m.add("fact", "A third entry"));  // gives Undo something to take back
    REQUIRE(m.can_undo());
    const std::filesystem::path file = p.dir / ".factoria" / "ai" / "memory.json";
    const auto sizeBefore = stdfs::file_size(file);

    REQUIRE(m.start_tidy(true, true));
    wait_entered(gate);
    CHECK(m.tidy_running());
    CHECK_FALSE(m.start_tidy(true, false));  // one at a time
    CHECK_FALSE(m.add("fact", "Not now"));
    CHECK(en(m.error()).find("Tidy is running") != std::string::npos);
    m.clear_messages();
    CHECK_FALSE(m.edit("mem-1", "fact", "Not now either"));
    CHECK(en(m.error()).find("Tidy is running") != std::string::npos);
    m.clear_messages();
    CHECK_FALSE(m.remove("mem-1"));
    CHECK(en(m.error()).find("Tidy is running") != std::string::npos);
    m.clear_messages();
    CHECK_FALSE(m.restore("mem-1"));
    CHECK(en(m.error()).find("Tidy is running") != std::string::npos);
    m.clear_messages();
    CHECK_FALSE(m.undo());
    CHECK(en(m.error()).find("Tidy is running") != std::string::npos);
    CHECK(m.can_undo());  // a refused Undo keeps its step
    CHECK(stdfs::file_size(file) == sizeBefore);

    gate->release = true;
    m.wait_tidy();
    CHECK(m.poll_tidy());
    CHECK_FALSE(m.tidy_running());
    REQUIRE(m.tidy_report().has_value());
    CHECK(m.tidy_report()->ok);
    CHECK(m.add("fact", "Now it works"));
}

TEST_CASE("memory window model: closing the model while Tidy runs cancels it and waits for the worker") {
    TempProject p;
    auto gate = std::make_shared<GateProvider>();
    seed_two(p);
    const std::filesystem::path file = p.dir / ".factoria" / "ai" / "memory.json";
    const std::string before = [&] {
        std::ifstream in(file, std::ios::binary);
        return std::string(std::istreambuf_iterator<char>(in), {});
    }();
    {
        AiMemoryModel m(p.path(), gated_options(gate));
        m.refresh();
        REQUIRE(m.start_tidy(false, true));
        wait_entered(gate);
        // the destructor sets the cancel flag the provider watches, then joins: it returns, it does not hang
    }
    CHECK(gate->entered.load());
    std::ifstream in(file, std::ios::binary);
    CHECK(std::string(std::istreambuf_iterator<char>(in), {}) == before);  // the cancelled pass wrote nothing
}

TEST_CASE("memory window model: a Tidy that fails says so and the entries stay") {
    TempProject p;
    ai::AiCommandOptions o;
    o.loadConfig = []() -> Result<ai::AiConfig> { return make_error("ai.json is broken", "Fix it."); };
    AiMemoryModel m(p.path(), std::move(o));
    seed_two(p);
    m.refresh();
    REQUIRE(m.tidy_available());
    REQUIRE(m.start_tidy(true, false));
    m.wait_tidy();
    CHECK(m.poll_tidy());
    REQUIRE(m.tidy_report().has_value());
    CHECK_FALSE(m.tidy_report()->ok);
    CHECK(en(m.tidy_report()->error).find("ai.json is broken") != std::string::npos);
    CHECK(en(m.error()).find("Tidy failed:") != std::string::npos);
    CHECK(m.entries().size() == 2);
    CHECK_FALSE(m.tidy_preview_stale());
}

TEST_CASE("memory window model: Undo refuses when the entry is gone or was changed outside, and changes nothing") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    m.refresh();
    // gone
    REQUIRE(m.add("fact", "First"));
    REQUIRE(ai::memory_remove(p.path(), "mem-1").ok());
    CHECK_FALSE(m.undo());
    CHECK(en(m.error()).find("mem-1 is gone") != std::string::npos);
    CHECK(en(m.error()).find("Nothing was changed") != std::string::npos);
    CHECK_FALSE(m.can_undo());  // the step can never apply: it is dropped
    // changed by somebody else after an edit of this window
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "Second", "ai")).ok());
    m.refresh();
    const std::string id = m.entries()[0].id;
    REQUIRE(m.edit(id, "fact", "Second, edited here"));
    ai::MemoryEntry outside = entry(id.c_str(), "fact", "Second, edited by the assistant", "ai");
    REQUIRE(ai::memory_upsert(p.path(), outside).ok());
    CHECK_FALSE(m.undo());
    CHECK(en(m.error()).find("was changed since") != std::string::npos);
    CHECK(m.find(id)->text == "Second, edited by the assistant");  // the outside change was not overwritten
    // an undo of an add whose entry the assistant rewrote is refused the same way
    REQUIRE(m.add("fact", "Third"));
    const std::string third = en(m.undo_label()).substr(std::string("adding ").size());
    REQUIRE(ai::memory_upsert(p.path(), entry(third.c_str(), "fact", "Third, reworded", "ai")).ok());
    CHECK_FALSE(m.undo());
    CHECK(m.find(third) != nullptr);
}

TEST_CASE("memory window model: after an Undo the step below still undoes, and Undo of a delete says the links did not "
          "come back") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "Original", "ai")).ok());
    m.refresh();
    REQUIRE(m.edit("mem-1", "fact", "Edit one"));
    REQUIRE(m.edit("mem-1", "fact", "Edit two"));
    CHECK(m.undo());  // back to "Edit one"
    CHECK(m.entries()[0].text == "Edit one");
    CHECK(m.undo());  // the step below is not refused for the time the first undo wrote
    CHECK(m.entries()[0].text == "Original");
    REQUIRE(m.remove("mem-1"));
    CHECK(m.undo());
    CHECK(en(m.notice()).find("links to other entries did not come back") != std::string::npos);
}

TEST_CASE("memory window model: a Tidy preview is dropped by a change in the window and marked out of date by a change "
          "outside") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "Ten levels, no more", "ai")).ok());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "ten levels, no more", "ai")).ok());
    m.refresh();
    REQUIRE(m.start_tidy(true, false));
    m.wait_tidy();
    REQUIRE(m.poll_tidy());
    CHECK(m.tidy_report().has_value());
    CHECK_FALSE(m.tidy_preview_stale());
    // somebody else writes the file: the window notices the stamp, reads again and the preview is out of date
    REQUIRE(ai::memory_upsert(p.path(), entry("", "decision", "Something new", "ai")).ok());
    CHECK(m.changed_on_disk());
    m.refresh();
    CHECK(m.tidy_preview_stale());
    m.dismiss_tidy();
    CHECK_FALSE(m.tidy_preview_stale());
    // a preview of the current file is fine, and a change made in this window drops it
    REQUIRE(m.start_tidy(true, false));
    m.wait_tidy();
    REQUIRE(m.poll_tidy());
    CHECK_FALSE(m.tidy_preview_stale());
    CHECK(m.add("fact", "Added in the window"));
    CHECK_FALSE(m.tidy_report().has_value());
}

TEST_CASE("memory window model: an unreadable file is told apart from an empty memory") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    m.refresh();
    CHECK_FALSE(m.unreadable());
    stdfs::create_directories(p.dir / ".factoria" / "ai");
    {
        std::ofstream out(p.dir / ".factoria" / "ai" / "memory.json", std::ios::binary);
        out << "{ not json";
    }
    m.refresh();
    CHECK(m.unreadable());
    CHECK(m.entries().empty());
    // the first change sets the broken file aside and says so; the window then shows the new, empty memory
    CHECK_FALSE(m.add("fact", "A new start"));
    CHECK(en(m.error()).find("memory.json.broken") != std::string::npos);
    CHECK_FALSE(m.unreadable());
    CHECK(stdfs::exists(p.dir / ".factoria" / "ai" / "memory.json.broken"));
    CHECK(m.add("fact", "A new start"));
    CHECK(m.entries().size() == 1);
}

TEST_CASE("memory window model: an outside change to an entry survives the second Undo (the step below is not "
          "re-stamped blindly)") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "A original", "ai")).ok());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "B original", "ai")).ok());
    m.refresh();
    REQUIRE(m.edit("mem-1", "fact", "A edited here"));
    REQUIRE(m.edit("mem-2", "fact", "B edited here"));
    REQUIRE(ai::memory_upsert(p.path(), entry("mem-1", "fact", "A rewritten by the assistant", "ai")).ok());
    CHECK(m.undo());  // B goes back
    CHECK(m.find("mem-2")->text == "B original");
    CHECK_FALSE(m.undo());  // A changed outside: refused
    CHECK(en(m.error()).find("was changed since") != std::string::npos);
    CHECK(m.find("mem-1")->text == "A rewritten by the assistant");
}

TEST_CASE("memory window model: a preview stays valid when only a finished run counted itself in the file") {
    TempProject p;
    AiMemoryModel m(p.path(), options());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "Ten levels, no more", "ai")).ok());
    REQUIRE(ai::memory_upsert(p.path(), entry("", "fact", "ten levels, no more", "ai")).ok());
    m.refresh();
    REQUIRE(m.start_tidy(true, false));
    m.wait_tidy();
    REQUIRE(m.poll_tidy());
    CHECK_FALSE(m.tidy_preview_stale());
    CHECK_FALSE(ai::memory_note_run(p.path(), 1000));  // rewrites the file (runsSinceConsolidation), no entry changes
    CHECK(m.changed_on_disk());
    m.refresh();
    CHECK_FALSE(m.tidy_preview_stale());
    CHECK(m.tidy_report().has_value());
}
