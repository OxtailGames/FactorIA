// Structured logging.
//
// Every log line has a level, a category ("render", "script", "physics"...) and
// a message. Lines go to stderr (text or JSON-lines, see set_log_format) and to
// an in-memory ring buffer that tools read back: the editor console, the MCP
// `game_logs` tool and `factoria run --headless` reports. Thread-safe.
#pragma once

#include <cstdint>
#include <format>
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

namespace fa {

enum class LogLevel : std::uint8_t { Trace, Debug, Info, Warn, Error };

const char* log_level_name(LogLevel level);                  // "trace".."error"
bool parse_log_level(std::string_view name, LogLevel& out);  // case-insensitive

struct LogEntry {
    std::uint64_t seq = 0;    // monotonically increasing id
    double time = 0.0;        // seconds since process start
    std::uint64_t frame = 0;  // engine frame index when logged (0 before the loop starts)
    std::int64_t wallMs = 0;  // computer clock (system_clock) when logged: milliseconds since the Unix epoch
    LogLevel level = LogLevel::Info;
    std::string category;
    std::string message;
};

enum class LogFormat : std::uint8_t { Text, Json, None };

void log(LogLevel level, std::string_view category, std::string message);

// The local time of day of a wall-clock stamp: "14:03:22.517". A stamp of 0 (not set) gives "--:--:--.---".
std::string log_wall_time(std::int64_t wallMs);
// The same moment as ISO 8601 local time with the UTC offset: "2026-10-28T14:03:22.517+01:00" (the form of the
// `wallTime` field in JSON). Empty for a stamp of 0.
std::string log_wall_iso(std::int64_t wallMs);
// The current computer clock in the unit of LogEntry::wallMs.
std::int64_t log_wall_now_ms();

// One entry as the text format writes it, without the newline:
// "14:03:22.517 [  1.234] WARN  render: message" (local time, seconds since start, level, category).
std::string format_log_line(const LogEntry& entry);

void set_log_level(LogLevel minLevel);  // affects stderr sink + ring buffer
LogLevel log_level();
void set_log_format(LogFormat format);    // stderr format; Json = one object per line
void set_log_frame(std::uint64_t frame);  // engine updates this every frame
// While one of these lives, what the thread that made it logs is dropped (no ring, no sinks, no stderr): an engine plays
// again steps it has already run (fa/runtime/snapshot.h), and what they would log was logged the first time. An error
// whose category and message are not in the ring is new (only the played-again step has it) and is logged. They nest.
class LogMute {
public:
    LogMute();
    ~LogMute();
    LogMute(const LogMute&) = delete;
    LogMute& operator=(const LogMute&) = delete;
};

// Optional filter for the stderr sink only (sinks and the ring buffer are unaffected): return false to keep an entry
// off stderr. Pass an empty function to remove it. Used to capture a category (e.g. test output) without echoing it.
using LogFilter = std::function<bool(const LogEntry&)>;
void set_log_stderr_filter(LogFilter filter);
std::uint64_t log_last_seq();  // seq of the most recent entry that passed the level filter (0 = none yet)

// Extra sinks (editor console, files). Returns an id for remove_log_sink. A sink runs on the thread that logs, a
// job worker (fa/core/jobs.h) too, and may run several at once: it must be thread-safe (lock what it writes). The log
// calls a copy of the sink list outside its own lock, so a sink may still run once just after remove_log_sink: own
// what it writes (a shared_ptr captured by value), never a reference to a local.
using LogSink = std::function<void(const LogEntry&)>;
int add_log_sink(LogSink sink);
void remove_log_sink(int id);

// Ring buffer (last 4096 entries). afterSeq lets pollers fetch only new lines.
std::vector<LogEntry> recent_logs(std::size_t maxCount = 200, LogLevel minLevel = LogLevel::Trace,
                                  std::uint64_t afterSeq = 0);
void clear_recent_logs();   // empties the ring and the history, and sets error_count() back to 0
std::size_t error_count();  // errors logged since start / last clear_recent_logs

// ---- The long history ----
// The ring is what the log.* commands and the reports read. A tool that shows the whole log (the editor's Log panel)
// asks for a longer history besides; it is off until then, so a game's player keeps the ring alone. Its lines sit in
// blocks that are never moved nor changed once written: a reader takes references to them without copying a line, and
// a thread that logs never waits for what the reader does with them.
struct LogHistoryLimits {
    std::size_t lines = 0;  // at most this many lines; 0: no history
    std::size_t bytes = 0;  // and at most about this much memory (text plus records): whichever is reached first
};
// Turns the history on or off, or changes its limits. Turned on, it starts with what the ring holds. The oldest lines
// are dropped a block at a time (1024 lines at most), and the newest block is always kept. A message longer than
// kLogHistoryLine bytes is cut in the history, which says so at its end.
void set_log_history(LogHistoryLimits limits);
LogHistoryLimits log_history_limits();
inline constexpr std::size_t kLogHistoryLine = std::size_t(1) << 20;

// Lines that follow one another (their seq goes up by one), in a block of the history. `keep` owns them.
struct LogSpan {
    std::shared_ptr<const void> keep;
    const LogEntry* lines = nullptr;
    std::size_t count = 0;
};
struct LogHistory {
    std::uint64_t first = 0;   // seq of the oldest line kept (0: none); the ones before are gone
    std::uint64_t last = 0;    // seq of the newest (0: none); every seq from first to last is kept
    std::uint64_t clears = 0;  // how often clear_recent_logs() ran: another count empties what a reader kept
    std::size_t bytes = 0;     // what the history holds, as the limit counts it
    std::size_t errors = 0;    // error_count()
};
// Appends to `spans` the kept lines after `afterSeq`, oldest first, a span per block.
LogHistory read_log_history(std::uint64_t afterSeq, std::vector<LogSpan>& spans);

}  // namespace fa

#define FA_LOG(level, category, ...) ::fa::log(level, category, std::format(__VA_ARGS__))
#define FA_TRACE(category, ...) FA_LOG(::fa::LogLevel::Trace, category, __VA_ARGS__)
#define FA_DEBUG(category, ...) FA_LOG(::fa::LogLevel::Debug, category, __VA_ARGS__)
#define FA_INFO(category, ...) FA_LOG(::fa::LogLevel::Info, category, __VA_ARGS__)
#define FA_WARN(category, ...) FA_LOG(::fa::LogLevel::Warn, category, __VA_ARGS__)
#define FA_ERROR(category, ...) FA_LOG(::fa::LogLevel::Error, category, __VA_ARGS__)
