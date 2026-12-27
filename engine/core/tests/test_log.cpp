#include <doctest.h>

#include <algorithm>
#include <format>
#include <thread>
#include <vector>

#include "fa/core/log.h"

using namespace fa;

namespace {

// Built before main, so before the first log line, and destroyed after main: what a program's global callbacks do with a
// log sink they hold. AddressSanitizer reports it at the exit of this program when the log's state is already gone.
struct SinkUntilExit {
    int id = 0;
    ~SinkUntilExit() {
        if (id != 0) remove_log_sink(id);
    }
} g_sinkUntilExit;

}  // namespace

TEST_CASE("log: a static object may remove its sink when the program ends") {
    g_sinkUntilExit.id = add_log_sink([](const LogEntry&) {});
    CHECK(g_sinkUntilExit.id > 0);
}

TEST_CASE("log: ring buffer, sinks, counters") {
    set_log_format(LogFormat::None);
    set_log_level(LogLevel::Debug);
    clear_recent_logs();
    set_log_frame(7);
    int sinkHits = 0;
    int id = add_log_sink([&](const LogEntry& e) {
        if (e.category == "t") ++sinkHits;
    });
    FA_INFO("t", "hello {}", 42);
    FA_ERROR("t", "bad");
    FA_TRACE("t", "hidden");  // below the level
    remove_log_sink(id);
    FA_WARN("t", "after sink removed");
    CHECK(sinkHits == 2);
    CHECK(error_count() == 1);

    auto logs = recent_logs();
    REQUIRE(logs.size() == 3);
    CHECK(logs[0].message == "hello 42");
    CHECK(logs[0].frame == 7);
    CHECK(logs[0].seq < logs[1].seq);
    CHECK(logs[1].level == LogLevel::Error);
    CHECK(recent_logs(10, LogLevel::Warn).size() == 2);
    CHECK(recent_logs(10, LogLevel::Trace, logs[1].seq).size() == 1);
    CHECK(recent_logs(1)[0].message == "after sink removed");

    clear_recent_logs();
    CHECK(error_count() == 0);
    CHECK(recent_logs().empty());
    set_log_level(LogLevel::Info);
    set_log_format(LogFormat::Text);
}

TEST_CASE("log: level names and ring capacity") {
    LogLevel l;
    CHECK(parse_log_level("WARN", l));
    CHECK(l == LogLevel::Warn);
    CHECK(!parse_log_level("loud", l));
    CHECK(std::string(log_level_name(LogLevel::Error)) == "error");

    set_log_format(LogFormat::None);
    clear_recent_logs();
    for (int i = 0; i < 5000; ++i) FA_INFO("cap", "{}", i);
    auto all = recent_logs(10000);
    CHECK(all.size() == 4096);
    CHECK(all.back().message == "4999");
    set_log_format(LogFormat::Text);
    clear_recent_logs();
}

TEST_CASE("log: thread safety") {
    set_log_format(LogFormat::None);
    clear_recent_logs();
    std::vector<std::thread> threads;
    for (int t = 0; t < 4; ++t)
        threads.emplace_back([] {
            for (int i = 0; i < 200; ++i) FA_INFO("mt", "line {}", i);
        });
    for (auto& t : threads) t.join();
    CHECK(recent_logs(10000).size() == 800);
    set_log_format(LogFormat::Text);
    clear_recent_logs();
}

TEST_CASE("log: entries carry the computer's wall-clock time") {
    set_log_format(LogFormat::None);
    set_log_level(LogLevel::Info);
    clear_recent_logs();
    const std::int64_t before = log_wall_now_ms();
    FA_INFO("t", "first");
    FA_INFO("t", "second");
    const std::int64_t after = log_wall_now_ms();
    auto logs = recent_logs();
    REQUIRE(logs.size() == 2);
    for (const LogEntry& e : logs) {
        CHECK(e.wallMs >= before);
        CHECK(e.wallMs <= after);
    }
    CHECK(logs[0].wallMs <= logs[1].wallMs);

    // 14:03:22.517 local; ISO form is the same moment with a UTC offset.
    const std::string t = log_wall_time(logs[0].wallMs);
    REQUIRE(t.size() == 12);
    CHECK(t[2] == ':');
    CHECK(t[5] == ':');
    CHECK(t[8] == '.');
    const std::string iso = log_wall_iso(logs[0].wallMs);
    REQUIRE(iso.size() == 29);
    CHECK(iso[10] == 'T');
    CHECK(iso.substr(11, 12) == t);
    CHECK((iso[23] == '+' || iso[23] == '-'));
    CHECK(iso[26] == ':');
    CHECK(format_log_line(logs[0]).rfind(t + " [", 0) == 0);
    CHECK(log_wall_time(0) == "--:--:--.---");
    CHECK(log_wall_iso(0).empty());
    clear_recent_logs();
    set_log_format(LogFormat::Text);
}

TEST_CASE("log: a LogMute drops what its thread logs again, not a new error nor another thread's lines") {
    set_log_format(LogFormat::None);
    clear_recent_logs();
    FA_ERROR("t", "known");
    {
        const LogMute mute;
        FA_ERROR("t", "known");
        FA_WARN("t", "quiet");
        FA_ERROR("t", "new one");
        std::thread([] { FA_WARN("t", "another thread"); }).join();
    }
    const auto logs = recent_logs();
    REQUIRE(logs.size() == 3);
    CHECK(logs[0].message == "known");
    CHECK(logs[1].message == "new one");
    CHECK(logs[2].message == "another thread");
    clear_recent_logs();
    set_log_format(LogFormat::Text);
}

namespace {
std::vector<std::string> messages_of(const std::vector<LogSpan>& spans) {
    std::vector<std::string> out;
    for (const LogSpan& span : spans)
        for (std::size_t i = 0; i < span.count; ++i) out.push_back(span.lines[i].message);
    return out;
}
// The history is the process's: each case leaves it off, as a player has it.
struct HistoryCase {
    HistoryCase(std::size_t lines, std::size_t bytes) {
        set_log_format(LogFormat::None);
        set_log_level(LogLevel::Info);
        set_log_history({});
        clear_recent_logs();
        set_log_history({lines, bytes});
    }
    ~HistoryCase() {
        set_log_history({});
        clear_recent_logs();
        set_log_format(LogFormat::Text);
    }
};
}  // namespace

TEST_CASE("log: the history is off until asked for, starts with the ring and reads only what is new") {
    const HistoryCase history(0, 0);
    FA_INFO("t", "before");
    std::vector<LogSpan> spans;
    LogHistory h = read_log_history(0, spans);
    CHECK(h.first == 0);
    CHECK(h.last == 0);
    CHECK(spans.empty());
    set_log_history({1000, 1 << 20});
    CHECK(log_history_limits().lines == 1000);
    FA_INFO("t", "after");
    h = read_log_history(0, spans);
    CHECK(messages_of(spans) == std::vector<std::string>{"before", "after"});
    CHECK(h.last == h.first + 1);
    spans.clear();
    const std::uint64_t seen = h.last;
    CHECK(read_log_history(seen, spans).last == seen);
    CHECK(spans.empty());
    FA_DEBUG("t", "below the level");
    FA_ERROR("t", "one");
    FA_INFO("t", "two");
    h = read_log_history(seen, spans);
    CHECK(messages_of(spans) == std::vector<std::string>{"one", "two"});
    CHECK(h.last == seen + 2);
    CHECK(h.errors == 1);
    CHECK(recent_logs().size() == 4);
}

TEST_CASE("log: the history drops its oldest lines a block at a time, past either limit") {
    const HistoryCase history(640, 16 << 20);
    for (int i = 0; i < 100; ++i) FA_INFO("t", "line {}", i);
    std::vector<LogSpan> early;
    const LogHistory first = read_log_history(0, early);
    for (int i = 100; i < 2000; ++i) FA_INFO("t", "line {}", i);
    std::vector<LogSpan> spans;
    LogHistory h = read_log_history(0, spans);
    const std::vector<std::string> kept = messages_of(spans);
    CHECK(kept.size() <= 640);
    CHECK(kept.size() > 640 - 10 - 1);  // blocks of 640 / 64 lines
    CHECK(kept.back() == "line 1999");
    CHECK(h.first == h.last - kept.size() + 1);
    CHECK(h.first > first.last);
    // What a reader took stays as it was.
    CHECK(messages_of(early).front() == "line 0");
    CHECK(messages_of(early).size() == 100);
    // Asking after a line that is gone starts at the oldest kept one.
    spans.clear();
    read_log_history(first.last, spans);
    CHECK(messages_of(spans) == kept);
    // The bytes: the same 640 lines, of a kilobyte each, do not fit in 64 KB.
    set_log_history({640, 64 << 10});
    for (int i = 0; i < 640; ++i) FA_INFO("t", "{:01000}", i);
    spans.clear();
    h = read_log_history(0, spans);
    CHECK(h.bytes <= (64 << 10));
    CHECK(h.bytes > (48 << 10));
    CHECK(messages_of(spans).back() == std::format("{:01000}", 639));
    // Lower limits drop what no longer fits at once.
    set_log_history({64, 1 << 20});
    spans.clear();
    read_log_history(0, spans);
    CHECK(messages_of(spans).size() <= 64);
}

TEST_CASE("log: clear empties the history and counts; a very long line is cut in it") {
    const HistoryCase history(100, 8 << 20);
    FA_INFO("t", "old");
    std::vector<LogSpan> spans;
    const std::uint64_t clears = read_log_history(0, spans).clears;
    clear_recent_logs();
    spans.clear();
    LogHistory h = read_log_history(0, spans);
    CHECK(h.clears == clears + 1);
    CHECK(h.first == 0);
    CHECK(spans.empty());
    std::string huge(kLogHistoryLine - 1, 'a');
    huge += "\xc3\xa9";  // a letter of two bytes across the cut
    huge += std::string(100, 'b');
    log(LogLevel::Info, "t", huge);
    read_log_history(0, spans);
    const std::vector<std::string> kept = messages_of(spans);
    REQUIRE(kept.size() == 1);
    CHECK(kept[0].substr(0, kLogHistoryLine - 1) == std::string(kLogHistoryLine - 1, 'a'));
    CHECK(kept[0].substr(kLogHistoryLine - 1) ==
          std::format("... (cut here: the line has {} bytes)", huge.size()));
    CHECK(recent_logs().back().message == huge);
}

TEST_CASE("log: threads log while the history is read and trimmed") {
    const HistoryCase history(500, 1 << 20);
    std::vector<std::thread> threads;
    for (int t = 0; t < 4; ++t)
        threads.emplace_back([] {
            for (int i = 0; i < 2000; ++i) FA_INFO("mt", "line {}", i);
        });
    std::uint64_t seen = 0;
    std::size_t wrong = 0;
    std::vector<LogSpan> spans;
    for (int round = 0; round < 200; ++round) {
        spans.clear();
        const LogHistory h = read_log_history(seen, spans);
        std::uint64_t expect = std::max(seen + 1, h.first);
        for (const LogSpan& span : spans)
            for (std::size_t i = 0; i < span.count; ++i, ++expect)
                if (span.lines[i].seq != expect || span.lines[i].message.rfind("line ", 0) != 0) ++wrong;
        seen = std::max(seen, h.last);
    }
    for (auto& t : threads) t.join();
    CHECK(wrong == 0);
}
