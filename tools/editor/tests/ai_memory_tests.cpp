// The non-UI half of the Memory window (ai_memory_model.h): grouping and search, the age of an entry, what the add box refuses, the lines
// of the Tidy preview, and the model driving the real ai.memory* commands on a temporary project.
#include <filesystem>
#include <fstream>

#include "ai_memory_model.h"
#include "doctest.h"
#include "fa/core/fs.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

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
    const std::vector<ai::MemoryEntry> all = {entry("mem-1", "preference", "Menus use the pixel font"),
                                              entry("mem-2", "fact", "The player is a cat"),
                                              entry("mem-3", "decision", "Ten levels, no more"),
                                              entry("mem-4", "fact", "Enemies are dogs")};
    const auto groups = memory_groups(all, "");
    REQUIRE(groups.size() == 3);
    CHECK(groups[0].kind == "fact");
    CHECK(groups[0].title == "Facts");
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
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t + 20) == "just now");
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t - 500) == "just now");  // a clock a little behind
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t + 5 * 60) == "5 min ago");
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t + 3 * 3600) == "3 h ago");
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t + 86400) == "1 day ago");
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t + 5 * 86400) == "5 days ago");
    CHECK(memory_age_label("2026-12-09T10:00:00Z", t + 90LL * 86400) == "2026-12-09");
    CHECK(memory_age_label("not a time", t) == "not a time");
}

TEST_CASE("memory window: the add box says what it will not store") {
    CHECK(memory_text_problem("Use the pixel font").empty());
    CHECK(memory_text_problem("  \n ").find("empty") != std::string::npos);
    CHECK(memory_text_problem("<private>only a secret</private>").find("Nothing to store") != std::string::npos);
    CHECK(memory_text_problem("Keep <private>this</private> out").empty());
    CHECK(memory_text_problem(std::string(ai::kMemoryMaxTextBytes, 'x')).empty());
    const std::string tooLong = memory_text_problem(std::string(ai::kMemoryMaxTextBytes + 1, 'x'));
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
    CHECK(lines[0] == "Merge mem-2, mem-5 into mem-1: same text");
    CHECK(lines[1] == "Drop mem-3 (fact): names a missing file");
    CHECK(lines[2] == "Link mem-1 and mem-4: same file");
    CHECK(lines[3] == "Ignored (merge mem-9): unknown id");
    CHECK(lines[4] == "Note: no factoria.json: stale facts were not judged");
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
    CHECK(m.error().find("empty") != std::string::npos);
    CHECK_FALSE(m.add("fact", "<private>key</private>"));
    CHECK(m.entries().empty());

    CHECK(m.add("decision", "Use the pixel<private>secret key</private> font"));
    REQUIRE(m.entries().size() == 1);
    const ai::MemoryEntry& e = m.entries()[0];
    CHECK(e.id == "mem-1");
    CHECK(e.text == "Use the pixel font");
    CHECK(e.kind == "decision");
    CHECK(e.source == "user");
    CHECK(m.notice().find("without the <private> text") != std::string::npos);
    CHECK(m.can_undo());
    CHECK(m.undo_label() == "adding mem-1");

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
    CHECK(m.undo_label() == "edit of mem-1");

    CHECK_FALSE(m.edit("mem-1", "fact", std::string(ai::kMemoryMaxTextBytes + 1, 'x')));
    CHECK(m.error().find("Too long") != std::string::npos);
    CHECK(m.entries()[0].text == "The player is a black cat");  // a refused edit changes nothing
    CHECK_FALSE(m.edit("mem-9", "fact", "x"));
    CHECK(m.error().find("mem-9") != std::string::npos);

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
    CHECK(m.error().find("mem-77") != std::string::npos);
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
    CHECK(m.error().find("Cannot read the project memory") != std::string::npos);
    CHECK(m.changed_on_disk() == false);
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
    CHECK(lines[0].rfind("Merge mem-2 into mem-1", 0) == 0);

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
