// The Log panel's rows: filters, joined lines, slices, dropped and cleared lines, where a message points.
#include <doctest.h>

#include <memory>
#include <string>
#include <vector>

#include "log_model.h"

using namespace fa;
using fa::editor::LogJoin;
using fa::editor::LogQuery;
using fa::editor::LogRows;

namespace {

// What the history of fa/core/log.h gives, made by hand: blocks of `block` lines, the oldest ones droppable.
struct Store {
    std::size_t block = 4;
    std::vector<std::shared_ptr<std::vector<LogEntry>>> blocks;
    std::uint64_t next = 1;
    std::uint64_t clears = 0;

    void add(std::string_view message, LogLevel level = LogLevel::Info, std::string_view category = "game") {
        if (blocks.empty() || blocks.back()->size() == block) {
            blocks.push_back(std::make_shared<std::vector<LogEntry>>());
            blocks.back()->reserve(block);
        }
        LogEntry e;
        e.seq = next++;
        e.level = level;
        e.category = std::string(category);
        e.message = std::string(message);
        blocks.back()->push_back(std::move(e));
    }
    void drop_block() { blocks.erase(blocks.begin()); }
    void clear() {
        blocks.clear();
        ++clears;
    }
    void give(LogRows& rows) const {
        LogHistory h;
        h.clears = clears;
        std::vector<LogSpan> spans;
        if (!blocks.empty()) {
            h.first = blocks.front()->front().seq;
            h.last = blocks.back()->back().seq;
            for (const auto& b : blocks) {
                const std::uint64_t first = b->front().seq;
                const std::size_t skip = rows.seen() >= first ? std::size_t(rows.seen() - first + 1) : 0;
                if (skip < b->size()) spans.push_back({b, b->data() + skip, b->size() - skip});
            }
        }
        rows.take(h, std::move(spans));
    }
    void feed(LogRows& rows) const {
        give(rows);
        rows.work(10.0);
    }
};

// "message" or "message x3" of each row.
std::vector<std::string> shown(const LogRows& rows) {
    std::vector<std::string> out;
    for (std::size_t i = 0; i < rows.count(); ++i) {
        std::string s = rows.text(i);
        if (rows.row(i).count > 1) s += " x" + std::to_string(rows.row(i).count);
        out.push_back(std::move(s));
    }
    return out;
}

using Lines = std::vector<std::string>;

}  // namespace

TEST_CASE("log rows: level, category and text filter the lines") {
    Store s;
    s.add("loading", LogLevel::Debug, "scene");
    s.add("ready", LogLevel::Info, "scene");
    s.add("low Battery", LogLevel::Warn, "game");
    s.add("boom\n  at update (scripts/a.js:3:1)", LogLevel::Error, "script");
    LogRows rows;
    s.feed(rows);
    CHECK(shown(rows) == Lines{"ready", "low Battery", "boom"});
    LogQuery q;
    q.level = LogLevel::Trace;
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows).size() == 4);
    q.text = "BATT";
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"low Battery"});
    q.text = "a.js";  // the whole message, not only its first line
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"boom"});
    q.text = "scen";  // the category too
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"loading", "ready"});
    q.text.clear();
    q.category = "script";
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"boom"});
    CHECK(rows.categories().size() == 3);
}

TEST_CASE("log rows: equal lines join in a row, everywhere or not at all") {
    Store s;
    for (const char* m : {"a", "a", "b", "a", "a", "a"}) s.add(m);
    s.add("a", LogLevel::Warn);  // another level is another line
    LogRows rows;
    s.feed(rows);
    CHECK(shown(rows) == Lines{"a x2", "b", "a x3", "a"});
    LogQuery q;
    q.join = LogJoin::Off;
    rows.set_query(q);
    rows.work(10.0);
    CHECK(rows.count() == 7);
    q.join = LogJoin::All;
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"a x5", "b", "a"});
    CHECK(rows.shown(0).seq == 6);  // the newest of them
    // New lines join the same way, without another pass.
    s.add("b");
    s.add("c");
    s.feed(rows);
    CHECK(shown(rows) == Lines{"a x5", "b x2", "a", "c"});
    CHECK(rows.appended() == 2);
    q.join = LogJoin::InARow;
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"a x2", "b", "a x3", "a", "b", "c"});
    s.add("c");
    s.feed(rows);
    CHECK(shown(rows) == Lines{"a x2", "b", "a x3", "a", "b", "c x2"});
    // Lines that are equal among the ones shown join too.
    q.text = "b";
    rows.set_query(q);
    rows.work(10.0);
    CHECK(shown(rows) == Lines{"b x2"});
}

TEST_CASE("log rows: a question is answered in slices, newest lines first") {
    Store s;
    s.block = 100;
    for (int i = 0; i < 1000; ++i) s.add("line " + std::to_string(i));
    LogRows rows;
    s.give(rows);
    CHECK_FALSE(rows.settled());
    CHECK_FALSE(rows.work(10.0, 10));
    REQUIRE(rows.count() == 10);
    CHECK(rows.text(0) == "line 990");
    CHECK(rows.text(9) == "line 999");
    // A line that comes in the middle of it is at the end at once.
    s.add("new");
    s.give(rows);
    CHECK_FALSE(rows.work(10.0, 1));
    CHECK(rows.text(rows.count() - 1) == "new");
    int slices = 0;
    while (!rows.work(10.0, 100)) ++slices;
    CHECK(slices == 9);
    REQUIRE(rows.count() == 1001);
    CHECK(rows.text(0) == "line 0");
    CHECK(rows.kept() == 1001);
}

TEST_CASE("log rows: the keys stay as lines come and go, and dropped lines leave their rows") {
    for (const LogJoin join : {LogJoin::Off, LogJoin::InARow, LogJoin::All}) {
        CAPTURE(int(join));
        Store s;
        for (const char* m : {"x", "x", "keep", "x", "y", "x", "x", "z"}) s.add(m);
        LogRows rows;
        LogQuery q;
        q.join = join;
        rows.set_query(q);
        s.feed(rows);
        const std::string key = rows.key(rows.count() - 1);  // "z"
        s.add("x");
        s.feed(rows);
        const std::optional<std::size_t> z = rows.index_of(key);
        REQUIRE(z);
        CHECK(rows.text(*z) == "z");
        s.drop_block();  // "x", "x", "keep", "x"
        s.feed(rows);
        REQUIRE(rows.index_of(key));
        CHECK(rows.text(*rows.index_of(key)) == "z");
        CHECK(rows.kept() == 5);
        if (join == LogJoin::Off) CHECK(shown(rows) == Lines{"y", "x", "x", "z", "x"});
        if (join == LogJoin::InARow) CHECK(shown(rows) == Lines{"y", "x x2", "z", "x"});
        if (join == LogJoin::All) CHECK(shown(rows) == Lines{"x x3", "y", "z"});
        s.drop_block();  // "y", "x", "x", "z"
        s.feed(rows);
        CHECK(shown(rows) == Lines{"x"});
        CHECK(rows.kept() == 1);
    }
}

TEST_CASE("log rows: dropped lines while older ones still wait, a clear and a release") {
    Store s;
    for (int i = 0; i < 12; ++i) s.add("n" + std::to_string(i));
    LogRows rows;
    s.give(rows);
    rows.work(10.0, 2);  // n10, n11
    s.drop_block();
    s.feed(rows);
    CHECK(rows.count() == 8);
    CHECK(rows.text(0) == "n4");
    // Lines the panel never took go by: it starts over with what there is.
    for (int i = 12; i < 24; ++i) s.add("n" + std::to_string(i));
    while (s.blocks.size() > 2) s.drop_block();
    s.feed(rows);
    CHECK(rows.count() == 8);
    CHECK(rows.text(0) == "n16");
    rows.release();
    CHECK(rows.count() == 0);
    CHECK(rows.kept() == 0);
    s.feed(rows);
    CHECK(rows.count() == 8);
    s.clear();
    s.feed(rows);
    CHECK(rows.count() == 0);
    s.add("after");
    s.feed(rows);
    CHECK(shown(rows) == Lines{"after"});
}

TEST_CASE("log rows: the real history of the log") {
    set_log_format(LogFormat::None);
    set_log_history({});
    clear_recent_logs();
    set_log_history({200, 1 << 20});
    LogRows rows;
    const auto pull = [&rows] {
        std::vector<LogSpan> spans;
        const LogHistory h = read_log_history(rows.seen(), spans);
        rows.take(h, std::move(spans));
        rows.work(10.0);
    };
    for (int i = 0; i < 150; ++i) FA_INFO("t", "line {}", i);
    pull();
    CHECK(rows.count() == 150);
    for (int i = 150; i < 500; ++i) FA_INFO("t", "line {}", i);
    pull();
    CHECK(rows.count() == rows.kept());
    CHECK(rows.count() <= 200);
    CHECK(rows.count() > 190);
    CHECK(rows.text(rows.count() - 1) == "line 499");
    set_log_history({});
    clear_recent_logs();
    set_log_format(LogFormat::Text);
}

TEST_CASE("log rows: where a message points, and its suggestion") {
    using fa::editor::log_location;
    using fa::editor::log_suggestion;
    auto at = log_location("scripts/player.js:12:5: x is not a function (entity 'hero')\n  at (other.js:1)");
    CHECK(at.file == "scripts/player.js");
    CHECK(at.line == 12);
    CHECK(at.column == 5);
    CHECK(at.entity == "hero");
    at =
        log_location("scenes/main.scene.json#/entities/3/components: unknown component (hint: Did you mean 'Sprite'?)");
    CHECK(at.file == "scenes/main.scene.json");
    CHECK(at.pointer == "/entities/3/components");
    CHECK(at.line == 0);
    at = log_location("Script error in caf\xc3\xa9/a.js:7: boom");
    CHECK(at.file == "caf\xc3\xa9/a.js");
    CHECK(at.line == 7);
    CHECK(log_location("Entity 'door 2': no body").entity == "door 2");
    for (const char* none :
         {"", "frame 12:30", "v1.2:3", "ratio 3:2", "http://x.com:80", "a.js", "a.js:x", "#/a", ".js:3"}) {
        CAPTURE(none);
        CHECK(log_location(none).file.empty());
    }
    CHECK(log_suggestion("Unknown component 'Sprit'. did you mean 'Sprite'? Try this.") == "Did you mean 'Sprite'?");
    CHECK(log_suggestion("plain").empty());
}

TEST_CASE("log rows: the copied text of the selection") {
    Store s;
    s.add("one");
    s.add("two");
    s.add("two");
    s.add("three");
    LogRows rows;
    s.feed(rows);
    toolui::KeySet keys{rows.key(1), rows.key(2)};
    std::size_t left = 7;
    const std::string text = rows.text_of(keys, 10000, &left);
    CHECK(left == 0);
    CHECK(text.find("one") == std::string::npos);
    CHECK(text.find("two (x2)\n") != std::string::npos);
    CHECK(text.find("three\n") != std::string::npos);
    CHECK(rows.text_of(keys, 3, &left).empty());
    CHECK(left == 2);
}

TEST_CASE("log rows: a JSON pointer names a line of the file") {
    const std::string text = "{\n  // a comment with } and \"\n  \"entities\": [\n    {\"name\": \"a, ]\"},\n"
                             "    {\n      \"name\": \"b\",\n      \"a/b\": 1\n    }\n  ]\n}\n";
    using fa::editor::json_pointer_line;
    CHECK(json_pointer_line(text, "#/entities") == 3);
    CHECK(json_pointer_line(text, "#/entities/0/name") == 4);
    CHECK(json_pointer_line(text, "#/entities/1") == 5);
    CHECK(json_pointer_line(text, "#/entities/1/name") == 6);
    CHECK(json_pointer_line(text, "#/entities/1/a~1b") == 7);
    CHECK(json_pointer_line(text, "#/entities/1/missing") == 5);  // as deep as it goes
    CHECK(json_pointer_line("not json", "#/a") == 0);
    CHECK(json_pointer_line(std::string(100'000, '['), "#/0") >= 0);  // no recursion to run out of
}

TEST_CASE("log rows: the tooltip of a line has its date, frame and seconds, and its message cut") {
    Store s;
    s.add(std::string(2000, 'x'));
    s.blocks.back()->back().wallMs = 1'700'000'000'000;
    s.blocks.back()->back().frame = 42;
    s.blocks.back()->back().time = 1.25;
    LogRows rows;
    s.feed(rows);
    const std::string tip = rows.tip(0);
    CHECK(tip.find("frame 42") != std::string::npos);
    CHECK(tip.find("1.25 s") != std::string::npos);
    CHECK(tip.find("2023-11-1") != std::string::npos);
    CHECK(tip.ends_with("xxx..."));
    CHECK(tip.size() < 800);
}
