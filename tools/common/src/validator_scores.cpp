#include "fa/tooling/validator_scores.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <cmath>
#include <fstream>
#include <future>
#include <limits>
#include <optional>
#include <tuple>

#include "fa/core/compress.h"
#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/process.h"
#include "fa/core/pubkey.h"
#include "fa/core/strings.h"
#include "fa/runtime/score_gate.h"
#include "fa/services/platform.h"
#include "fa/tooling/self_update.h"
#include "fa/tooling/validator_steam.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

// The child's report (`factoria run --json`) is read up to this size; a longer one is cut and the replay is refused as
// unreadable.
constexpr std::size_t kMaxReportBytes = 16u << 20;
// A recording older than this is an orphan of a crashed run: the longest replay is 600 s (the ceiling of wallSeconds),
// plus a margin.
constexpr int kOrphanRecordingSeconds = 600 + 300;

struct Bad {
    std::string pointer, message;
};

std::string text_field(const Json& body, const char* key, std::size_t maxBytes, bool required,
                       std::string fallback = {}) {
    const auto it = body.find(key);
    if (it == body.end() || it->is_null()) {
        if (required) throw Bad{std::string("/") + key, "is missing"};
        return fallback;
    }
    if (!it->is_string()) throw Bad{std::string("/") + key, "must be a string"};
    const std::string& s = it->get_ref<const std::string&>();
    if (required && s.empty()) throw Bad{std::string("/") + key, "must not be empty"};
    if (s.size() > maxBytes)
        throw Bad{std::string("/") + key,
                  "is " + std::to_string(s.size()) + " bytes; at most " + std::to_string(maxBytes) + " are accepted"};
    return s;
}

// A whole number in [lo, hi]; absent: `fallback` when `required` is false.
std::optional<long long> int_field(const Json& body, const std::string& pointer, const char* key, long long lo,
                                   long long hi, bool required) {
    const auto it = body.find(key);
    if (it == body.end() || it->is_null()) {
        if (required) throw Bad{pointer + "/" + key, "is missing"};
        return std::nullopt;
    }
    if (!it->is_number_integer())
        throw Bad{pointer + "/" + key, "must be a whole number, got " + describe_json_value(*it)};
    long long v = 0;
    if (it->is_number_unsigned()) {
        const auto u = it->get<unsigned long long>();
        if (u > static_cast<unsigned long long>(hi)) throw Bad{pointer + "/" + key, "is above " + std::to_string(hi)};
        v = static_cast<long long>(u);
    } else {
        v = it->get<long long>();
    }
    if (v < lo || v > hi)
        throw Bad{pointer + "/" + key,
                  "is " + std::to_string(v) + "; it must be from " + std::to_string(lo) + " to " + std::to_string(hi)};
    return v;
}

bool valid_id(const std::string& s) {
    return !s.empty() && s.size() <= 64 && std::all_of(s.begin(), s.end(), [](unsigned char c) {
        return std::isalnum(c) || c == '_' || c == '.' || c == '-';
    });
}

// ---- the section of validator.json ----

Error section_error(const std::string& source, const std::string& pointer, const std::string& message,
                    const std::string& hint) {
    return make_error(source + " " + pointer + ": " + message, hint);
}

Result<int> read_int(const Json& section, const std::string& source, const char* key, int lo, int hi, int fallback) {
    const auto it = section.find(key);
    if (it == section.end() || it->is_null()) return fallback;
    const std::string pointer = std::string("/scores/") + key;
    if (!it->is_number_integer() || it->get<double>() < lo || it->get<double>() > hi)
        return section_error(source, pointer,
                             "expected a whole number from " + std::to_string(lo) + " to " + std::to_string(hi) +
                                 ", got " + describe_json_value(*it),
                             std::string("Write e.g. \"") + key + "\": " + std::to_string(fallback) + ".");
    return it->get<int>();
}

std::string trim_text(std::string s, std::size_t maxChars) {
    while (!s.empty() && (s.back() == '\n' || s.back() == '\r' || s.back() == ' ')) s.pop_back();
    if (s.size() > maxChars) s = s.substr(0, maxChars) + "...";
    return s;
}

// Waits for the answer, up to `seconds` + 5; `cancel` set (the server is stopping) ends the wait at once with
// `cancelled`.
HttpResponse send_sync(HttpClient& client, HttpRequest request, double seconds, const CancelFlag& cancel,
                       bool& cancelled) {
    auto promise = std::make_shared<std::promise<HttpResponse>>();
    auto future = promise->get_future();
    request.timeoutSec = seconds;
    client.send(std::move(request), [promise](HttpResponse r) {
        try {
            promise->set_value(std::move(r));
        } catch (const std::future_error&) {  // answered twice: the first one stands
        }
    });
    const auto until =
        std::chrono::steady_clock::now() + std::chrono::milliseconds(static_cast<long long>((seconds + 5.0) * 1000.0));
    while (future.wait_for(std::chrono::milliseconds(100)) != std::future_status::ready) {
        if (cancel.load()) {
            cancelled = true;
            HttpResponse r;
            r.error = "the validator is stopping";
            return r;
        }
        if (std::chrono::steady_clock::now() < until) continue;
        HttpResponse r;
        r.error = "no answer in " + std::to_string(static_cast<int>(seconds)) + " s";
        r.timedOut = true;
        return r;
    }
    return future.get();
}

std::string form_encode(const std::string& s) {
    static const char* hex = "0123456789ABCDEF";
    std::string out;
    for (unsigned char c : s) {
        if (std::isalnum(c) || c == '-' || c == '_' || c == '.' || c == '~') {
            out += static_cast<char>(c);
        } else {
            out += '%';
            out += hex[c >> 4];
            out += hex[c & 15];
        }
    }
    return out;
}

}  // namespace

struct ValidatorScores::Parsed {
    std::string store, boardId, storeBoardId, proof, level, order, period, periodKey, playerId, version, ticket,
        identity;
    long long score = 0;
    std::optional<long long> timeMs;
    std::uint64_t frame = 0, seed = 1;
    std::size_t recordingFrames = 0;
    std::string recordingData;
    PlatformLeaderboard board;
};

ValidatorScores::~ValidatorScores() { cancel_.store(true); }

Result<std::unique_ptr<ValidatorScores>> ValidatorScores::create(const Json& section, const std::string& source,
                                                                 const stdfs::path& baseDir, const std::string& gameId,
                                                                 const std::string& dataDir, ExportEnvLookup env) {
    if (!section.is_object())
        return section_error(source, "/scores",
                             "the scores section must be an object, got " + describe_json_value(section),
                             "Write \"scores\": {\"builds\": {\"1.0.0\": \"builds/1.0.0\"}} "
                             "(docs/platform/PLATFORM_VALIDATOR.md, \"Scores\").");
    static const std::vector<std::string> known = {"builds",     "factoria", "maxConcurrent", "wallSeconds",
                                                   "cpuSeconds", "memoryMB", "maxFrames",     "steam"};
    for (auto it = section.begin(); it != section.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            return section_error(source, "/scores/" + it.key(), "unknown key of the scores section.",
                                 "The keys are " + join(known, ", ") + ". " + did_you_mean(it.key(), known));
    std::unique_ptr<ValidatorScores> s(new ValidatorScores());
    ValidatorScoresSettings& st = s->settings_;
    const auto builds = section.find("builds");
    if (builds == section.end() || !builds->is_object() || builds->empty())
        return section_error(
            source, "/scores/builds",
            "expected an object that maps each build's version to its folder, e.g. {\"1.0.0\": \"builds/1.0.0\"}",
            "Export or copy each build you ship (the project folder with factoria.json and its assets) "
            "and list it here: the validator replays runs on THESE copies.");
    for (auto it = builds->begin(); it != builds->end(); ++it) {
        const std::string pointer = "/scores/builds/" + it.key();
        if (!it->is_string() || it->get<std::string>().empty())
            return section_error(source, pointer,
                                 "expected the build's folder as text, got " + describe_json_value(*it),
                                 "Write the folder of the project copy, absolute or relative to validator.json.");
        stdfs::path dir = fs::path_from_utf8(it->get<std::string>());
        if (dir.is_relative()) dir = baseDir / dir;
        std::error_code ec;
        const stdfs::path manifest = dir / "factoria.json";
        if (!stdfs::is_regular_file(manifest, ec))
            return section_error(source, pointer, "there is no factoria.json in " + fs::path_to_utf8(dir),
                                 "Point it at the folder of the exported project copy (the one with factoria.json).");
        auto project = load_json_file(fs::path_to_utf8(manifest));
        if (!project.ok())
            return section_error(source, pointer,
                                 "cannot read " + fs::path_to_utf8(manifest) + ": " + project.error().message,
                                 project.error().hint);
        if (!project->is_object() || project->value("id", std::string()) != gameId)
            return section_error(source, pointer,
                                 "the project in " + fs::path_to_utf8(dir) + " has the id \"" +
                                     (project->is_object() ? project->value("id", std::string()) : std::string()) +
                                     "\", but this validator serves \"" + gameId + "\"",
                                 "Each build must be a copy of this game; check the folder.");
        // The build's boards are the policy of this validator: a board a typo dropped (a limit that is not a number) would be
        // served with a weaker policy, so a build whose platform section has an error does not start the validator.
        const PlatformCatalogParse parsed = parse_platform_catalog(project->value("platform", Json()));
        for (const PlatformIssue& issue : parsed.issues)
            if (!issue.warning)
                return section_error(
                    source, pointer,
                    "the platform section of " + fs::path_to_utf8(manifest) + " has an error: " + issue.pointer + " " +
                        issue.message,
                    "Fix it in that build's factoria.json (`factoria validate` names every problem): the "
                    "validator would serve the board with a weaker policy than the game declares. " +
                        issue.hint);
        st.builds[it.key()] = dir;
    }
    {  // what an earlier run left behind (a crash): the recordings are copies, nobody needs them
        std::error_code ec;
        const stdfs::path scoresDir = fs::path_from_utf8(dataDir) / "scores";
        if (stdfs::is_directory(scoresDir, ec)) {
            std::vector<stdfs::path> stale;
            for (stdfs::directory_iterator d(scoresDir, ec), end; !ec && d != end; d.increment(ec)) {
                const std::string name = fs::path_to_utf8(d->path().filename());
                if (name.rfind("run-", 0) != 0 || d->path().extension() != ".json") continue;
                // Another validator may share the data folder and be replaying right now: only a file older than the longest
                // replay (wallSeconds at most 600 s) plus a margin is an orphan.
                const auto written = stdfs::last_write_time(d->path(), ec);
                if (ec) {
                    ec.clear();
                    continue;
                }
                if (stdfs::file_time_type::clock::now() - written > std::chrono::seconds(kOrphanRecordingSeconds))
                    stale.push_back(d->path());
            }
            for (const stdfs::path& f : stale) stdfs::remove(f, ec);
        }
    }
    if (const auto f = section.find("factoria"); f != section.end() && !f->is_null()) {
        if (!f->is_string() || f->get<std::string>().empty())
            return section_error(source, "/scores/factoria", "expected the path of the factoria program as text",
                                 "Leave it out to run this program as the child.");
        st.factoria = f->get<std::string>();
    }
    for (auto [key, lo, hi, dst] :
         {std::tuple<const char*, int, int, int*>{"maxConcurrent", 1, kScoresMaxConcurrent, &st.maxConcurrent},
          {"wallSeconds", 1, 600, &st.wallSeconds},
          {"cpuSeconds", 0, 600, &st.cpuSeconds},
          {"memoryMB", 0, 1 << 20, &st.memoryMB},
          {"maxFrames", 1, static_cast<int>(kScoreMaxFrames), &st.maxFrames}}) {
        auto v = read_int(section, source, key, lo, hi, *dst);
        if (!v.ok()) return v.error();
        *dst = *v;
    }
    if (const auto steam = section.find("steam"); steam != section.end() && !steam->is_null()) {
        const std::string sp = "/scores/steam";
        if (!steam->is_object())
            return section_error(source, sp,
                                 "expected an object like {\"appId\": \"480\"}, got " + describe_json_value(*steam),
                                 "See docs/platform/PLATFORM_VALIDATOR.md, \"Scores\".");
        static const std::vector<std::string> steamKeys = {"appId", "keyEnv", "baseUrl", "boards"};
        for (auto it = steam->begin(); it != steam->end(); ++it)
            if (std::find(steamKeys.begin(), steamKeys.end(), it.key()) == steamKeys.end())
                return section_error(source, sp + "/" + it.key(), "unknown key of the steam section.",
                                     "The keys are " + join(steamKeys, ", ") + ". " +
                                         did_you_mean(it.key(), steamKeys));
        st.steam.enabled = true;
        const auto text = [&](const char* key, std::string& dst, bool required) -> Result<void> {
            const auto it = steam->find(key);
            if (it == steam->end() || it->is_null()) {
                if (required)
                    return section_error(source, sp + "/" + key, "missing",
                                         std::string("Add \"") + key +
                                             "\" (the app id of the game on Steam, as text).");
                return {};
            }
            if (!it->is_string() || it->get<std::string>().empty())
                return section_error(source, sp + "/" + key,
                                     "expected a non-empty string, got " + describe_json_value(*it), "");
            dst = it->get<std::string>();
            return {};
        };
        if (auto r = text("appId", st.steam.appId, true); !r.ok()) return r.error();
        if (auto r = text("keyEnv", st.steam.keyEnv, false); !r.ok()) return r.error();
        if (auto r = text("baseUrl", st.steam.baseUrl, false); !r.ok()) return r.error();
        if (!std::all_of(st.steam.appId.begin(), st.steam.appId.end(), [](unsigned char c) { return std::isdigit(c); }))
            return section_error(source, sp + "/appId", "the app id must be digits, got \"" + st.steam.appId + "\"",
                                 "It is the number in the game's Steam store address.");
        if (auto u = parse_http_url(st.steam.baseUrl); !u.ok()) {
            return section_error(source, sp + "/baseUrl", u.error().message, u.error().hint);
        } else if (u->scheme != "https" && !NetworkPolicy::is_loopback(u->host)) {
            return section_error(
                source, sp + "/baseUrl",
                "\"" + st.steam.baseUrl + "\" is not https: the publisher key travels in the request",
                "Use https://partner.steam-api.com (http is accepted for a loopback address only: tests).");
        }
        while (!st.steam.baseUrl.empty() && st.steam.baseUrl.back() == '/') st.steam.baseUrl.pop_back();
        if (const auto b = steam->find("boards"); b != steam->end() && !b->is_null()) {
            if (!b->is_object())
                return section_error(source, sp + "/boards",
                                     "expected an object {\"<board name on Steam>\": <numeric id>}",
                                     "Optional: without it the validator looks the ids up by name.");
            for (auto it = b->begin(); it != b->end(); ++it) {
                if (!it->is_number_integer() || it->get<long long>() <= 0)
                    return section_error(source, sp + "/boards/" + it.key(),
                                         "expected the leaderboard's numeric id, got " + describe_json_value(*it), "");
                st.steam.boards[it.key()] = it->get<long long>();
            }
        }
    }
    s->gameId_ = gameId;
    s->dataDir_ = dataDir;
    s->env_ = std::move(env);
    return s;
}

std::string ValidatorScores::describe() const {
    std::string builds;
    for (const auto& [version, dir] : settings_.builds) builds += (builds.empty() ? "" : ", ") + version;
    return "scores: builds " + builds + "; " + std::to_string(settings_.maxConcurrent) + " replays at a time, " +
           std::to_string(settings_.wallSeconds) + " s wall" + (settings_.steam.enabled ? "; forwards to Steam" : "");
}

void ValidatorScores::set_http_client(std::shared_ptr<HttpClient> http) {
    std::lock_guard<std::mutex> lock(mutex_);
    http_ = std::move(http);
}

std::shared_ptr<HttpClient> ValidatorScores::http() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (!http_) http_ = std::shared_ptr<HttpClient>(make_system_http_client().release());
    return http_;
}

namespace {

// The replay's own report: its stdout is the JSON of `factoria run --json`.
std::optional<Json> parse_report(const std::string& text) {
    Json j = parse_json_lenient(text);
    if (j.is_object()) return j;
    const std::size_t at = text.find("\n{");
    if (at != std::string::npos) {
        j = parse_json_lenient(text.substr(at + 1));
        if (j.is_object()) return j;
    }
    return std::nullopt;
}

struct Refusal {
    int status = 403;
    std::string code, message, hint;
    bool retryable = false;
};

// The limits of the board against what the run says: nothing here replays anything.
std::optional<Refusal> check_limits(const PlatformLeaderboard& board, long long score, const std::string& level,
                                    const std::optional<long long>& timeMs) {
    const auto& l = board.limits;
    if (l.maxScore && score > *l.maxScore)
        return Refusal{
            422, "score_over_limit",
            "The score " + std::to_string(score) + " is above the most this board allows (" +
                std::to_string(*l.maxScore) + ").",
            "A score that high is impossible in this build (factoria.json platform.leaderboards limits.maxScore).",
            false};
    if (l.minScore && score < *l.minScore)
        return Refusal{422, "score_under_limit",
                       "The score " + std::to_string(score) + " is below the least this board allows (" +
                           std::to_string(*l.minScore) + ").",
                       "factoria.json platform.leaderboards limits.minScore.", false};
    std::optional<long long> minTime = l.minTimeMs;
    if (!l.minTimeMsByLevel.empty()) {
        const auto it = l.minTimeMsByLevel.find(level);
        if (it == l.minTimeMsByLevel.end()) {
            std::vector<std::string> levels;
            for (const auto& [name, ms] : l.minTimeMsByLevel) levels.push_back(name);
            return Refusal{
                422, "unknown_level",
                level.empty()
                    ? std::string("The board declares a least time per level, and the request names no level.")
                    : "The board declares no least time for the level \"" + level + "\".",
                "Submit with {level: ...} one of " + join(levels, ", ") + ". " +
                    (level.empty() ? std::string() : did_you_mean(level, levels)),
                false};
        }
        minTime = it->second;
    }
    if (minTime) {
        if (!timeMs)
            return Refusal{422, "time_required",
                           "The board declares a least time for a run, and the request has no timeMs.",
                           "Submit with {timeMs: <the run's time in milliseconds>}.", false};
        if (*timeMs < *minTime)
            return Refusal{
                422, "time_under_limit",
                "A run of " + std::to_string(*timeMs) + " ms is shorter than the least this board allows (" +
                    std::to_string(*minTime) + " ms" + (level.empty() ? std::string() : " on " + level) + ").",
                "No run is that fast in this build (factoria.json platform.leaderboards limits.minTimeMs).", false};
    }
    return std::nullopt;
}

// What the wrapper prints on stderr when `ulimit` refuses a limit.
constexpr const char* kLimitMarker = "fa-validator-limit-not-set:";

// The child's wrapper says on stderr which `ulimit` it could not set (one line each): takes those lines out of `text`
// (they are not the replay's words) and returns what they name, "CPU" and/or "memory".
std::vector<std::string> take_limit_markers(std::string& text) {
    std::vector<std::string> limits;
    const std::string marker = kLimitMarker;
    for (std::size_t at; (at = text.find(marker)) != std::string::npos;) {
        const std::size_t end = text.find('\n', at);
        limits.push_back(text.compare(at + marker.size(), 3, "cpu") == 0 ? "CPU" : "memory");
        text.erase(at, end == std::string::npos ? std::string::npos : end + 1 - at);
    }
    return limits;
}

// `factoria run`'s own program line, limited: POSIX runs it through `sh -c 'ulimit ...; exec "$0" "$@"'`.
std::vector<std::string> child_argv(const ValidatorScoresSettings& st, const std::string& program,
                                    std::vector<std::string> args) {
    std::vector<std::string> argv;
#if defined(_WIN32)
    (void)st;
    argv.push_back(program);
#else
    std::string script;
    // A limit the system refuses (a lower hard limit is already in force, a container) leaves the run unlimited in that respect:
    // the marker on stderr is logged by the route, so the operator sees it.
    if (st.cpuSeconds > 0)
        script += "ulimit -t " + std::to_string(st.cpuSeconds) + " 2>/dev/null || echo " + std::string(kLimitMarker) +
                  "cpu >&2; ";
#if defined(__linux__)
    if (st.memoryMB > 0)
        script += "ulimit -v " + std::to_string(static_cast<long long>(st.memoryMB) * 1024) + " 2>/dev/null || echo " +
                  std::string(kLimitMarker) + "memory >&2; ";
#endif
    script += "exec \"$0\" \"$@\"";
    argv = {"/bin/sh", "-c", script, program};
#endif
    for (auto& a : args) argv.push_back(std::move(a));
    return argv;
}

// The board of a period is named by the catalog's period and a date: the request's `period` and `storeBoardId` are never used,
// and `periodKey` (the date of the player's day, or of the Monday of the week) is accepted in that shape only, within the
// boards of the last days: a request cannot name a board of another game day, or one that does not exist (each unknown name
// would be a lookup at Steam). It is the player's claim inside that window: the replay does not know the player's calendar.
std::optional<Refusal> check_period_key(const PlatformLeaderboard& board, std::string& key, std::int64_t nowMs) {
    if (board.period != "daily" && board.period != "weekly") {
        key.clear();  // an allTime board has no period, whatever the request says
        return std::nullopt;
    }
    const bool weekly = board.period == "weekly";
    const std::string what = std::string("The board \"") + board.id + "\" is " + board.period + ": its periodKey is ";
    auto date = parse_calendar_date(key, "periodKey");
    if (key.size() != 10 || !date.ok())
        return Refusal{400, "bad_period_key", what + "a date \"YYYY-MM-DD\", got \"" + trim_text(key, 40) + "\".",
                       "Submit through platform.leaderboards.submit, which writes the key of the period.", false};
    if (weekly && date->weekday() != 1)
        return Refusal{400, "bad_period_key", what + "the Monday of the week, and " + key + " is not a Monday.",
                       "Submit through platform.leaderboards.submit, which writes the key of the period.", false};
    const long long msPerDay = 86400000LL;
    const long long today = nowMs >= 0 ? nowMs / msPerDay : -((-nowMs + msPerDay - 1) / msPerDay);
    const long long day = date->days_since_epoch();
    const long long back = weekly ? 14 : 7;
    if (day > today + 1 || day < today - back)
        return Refusal{400, "bad_period_key",
                       what + "a date within the last " + std::to_string(back) +
                           " days (a player's calendar is at most a day ahead of UTC); " + key + " is not.",
                       "The validator takes the boards of the current periods only.", false};
    return std::nullopt;
}

}  // namespace

ValidatorResponse ValidatorScores::handle(const ValidatorRequest& req, ValidatorContext& ctx) {
    if (cancel_.load())
        return ctx.error(req, 503, "shutting_down", "The validator is stopping.", "Try again when it is back.", true);
    Parsed p;
    try {
        const Json& b = req.body;
        p.store = text_field(b, "store", 32, true);
        p.boardId = text_field(b, "boardId", 64, true);
        if (!valid_id(p.boardId)) throw Bad{"/boardId", "must be 1-64 letters, digits, '_', '.' or '-'"};
        p.storeBoardId = text_field(b, "storeBoardId", 256, false, p.boardId);
        p.proof = text_field(b, "proof", 16, true);
        if (p.proof != "replay" && p.proof != "limits") throw Bad{"/proof", "must be \"replay\" or \"limits\""};
        p.level = text_field(b, "level", 64, false);
        p.order = text_field(b, "order", 16, false);
        p.period = text_field(b, "period", 16, false);
        p.periodKey = text_field(b, "periodKey", 32, false);
        p.playerId = text_field(b, "playerId", 256, false);
        p.ticket = text_field(b, "ticket", 16 * 1024, false);
        p.identity = text_field(b, "identity", 512, false);
        p.score = *int_field(b, "", "score", -9000000000000000LL, 9000000000000000LL, true);
        p.timeMs = int_field(b, "", "timeMs", 0, 9000000000000LL, false);
        p.frame = static_cast<std::uint64_t>(*int_field(b, "", "frame", 0, 1000000000LL, true));
        p.seed = static_cast<std::uint64_t>(int_field(b, "", "seed", 0, 9000000000000000LL, false).value_or(1));
        const auto build = b.find("build");
        if (build == b.end() || !build->is_object()) throw Bad{"/build", "must be an object {version}"};
        p.version = text_field(*build, "version", 64, true);
        if (p.proof == "replay") {
            const auto rec = b.find("recording");
            if (rec == b.end() || !rec->is_object())
                throw Bad{"/recording", "is missing (a replay proof sends the run's input)"};
            if (text_field(*rec, "encoding", 32, true) != "zlib+base64url")
                throw Bad{"/recording/encoding", "must be \"zlib+base64url\""};
            p.recordingFrames =
                static_cast<std::size_t>(*int_field(*rec, "/recording", "frames", 0, 100000000LL, true));
            p.recordingData = text_field(*rec, "data", kScoreMaxBodyBytes, true);
        }
    } catch (const Bad& bad) {
        return ctx.error(
            req, 400, "bad_request", "The score request's " + bad.pointer + " " + bad.message + ".",
            "POST /v1/score takes {v, gameId, nonce, store, boardId, score, proof, frame, build: {version}, seed, "
            "recording?, level?, timeMs?, ...} (docs/platform/PLATFORM_VALIDATOR.md, \"Scores\").");
    }

    // 1. The build: ITS copy and its declaration of the board.
    const auto buildIt = settings_.builds.find(p.version);
    if (buildIt == settings_.builds.end()) {
        std::vector<std::string> versions;
        for (const auto& [v, dir] : settings_.builds) versions.push_back(v);
        return ctx.error(req, 403, "unknown_build", "This validator does not know the build \"" + p.version + "\".",
                         "Builds it can replay: " + join(versions, ", ") + ". " + did_you_mean(p.version, versions) +
                             " Add the build's folder to validator.json scores.builds.");
    }
    const stdfs::path buildDir = buildIt->second;
    auto project = load_json_file(fs::path_to_utf8(buildDir / "factoria.json"));
    if (!project.ok())
        return ctx.error(req, 500, "build_unreadable",
                         "The validator cannot read the copy of build \"" + p.version +
                             "\": " + project.error().message,
                         "Check validator.json scores.builds on the server.", false);
    const PlatformCatalogParse catalog =
        parse_platform_catalog(project->is_object() ? project->value("platform", Json()) : Json());
    // The copy was read when the validator started and may have been replaced: an error now leaves a board with a weaker policy.
    for (const PlatformIssue& issue : catalog.issues)
        if (!issue.warning)
            return ctx.error(
                req, 500, "build_invalid",
                "The platform section of build \"" + p.version + "\" has an error: " + issue.pointer + " " +
                    issue.message,
                "Fix that build's factoria.json on the server (`factoria validate`) and restart the validator.", false);
    const PlatformLeaderboard* board = catalog.catalog.find_leaderboard(p.boardId);
    if (!board) {
        std::vector<std::string> ids;
        for (const auto& l : catalog.catalog.leaderboards) ids.push_back(l.id);
        return ctx.error(req, 400, "unknown_board",
                         "The build \"" + p.version + "\" has no leaderboard \"" + p.boardId + "\".",
                         (ids.empty() ? std::string("factoria.json platform.leaderboards of that build is empty.")
                                      : "Its boards: " + join(ids, ", ") + ". " + did_you_mean(p.boardId, ids)));
    }
    p.board = *board;
    // What names the store's board is the catalog's, not the request's.
    p.storeBoardId = board->store_id("steam");
    p.period = board->period;
    p.order = board->order;
    if (auto r = check_period_key(*board, p.periodKey, ctx.nowMs()))
        return ctx.error(req, r->status, r->code, r->message, r->hint, r->retryable);
    // The build's declaration decides what proof a board needs: a game cannot ask for the cheaper one.
    if (board->proof == "replay" && p.proof != "replay")
        return ctx.error(req, 403, "proof_required",
                         "The board \"" + p.boardId + "\" of build \"" + p.version +
                             "\" declares \"proof\": \"replay\".",
                         "Submit with {proof: \"replay\"}: a score with only limits is not accepted on this board.");
    if (p.proof == "limits" && !board->limits.any())
        return ctx.error(req, 403, "no_limits",
                         "The board \"" + p.boardId + "\" of build \"" + p.version +
                             "\" declares no limits to check a score against.",
                         "Add \"limits\" to the board in factoria.json, or submit with {proof: \"replay\"}.");
    if (p.proof == "replay" && board->proof != "replay")
        return ctx.error(req, 403, "replay_not_declared",
                         "The board \"" + p.boardId + "\" of build \"" + p.version +
                             "\" does not declare \"proof\": \"replay\".",
                         "Declare it in factoria.json platform.leaderboards, or submit with {proof: \"limits\"}.");

    // 2. The limits (cheap): also for a replay, where the replay then has to reproduce the level and time it sent.
    if (auto r = check_limits(*board, p.score, p.level, p.timeMs))
        return ctx.error(req, r->status, r->code, r->message, r->hint, r->retryable);

    // The player of a score that goes to Steam is the one Steam's session ticket names, never the id the body claims: a recording
    // is a proof of the run, not of whose it is. Asked before the replay starts, so a request that Steam refuses costs no child.
    if (settings_.steam.enabled && p.store == "steam") {
        if (p.ticket.empty())
            return ctx.error(
                req, 403, "invalid_ticket", "A Steam score must carry the player's session ticket.",
                "Send \"ticket\" (the steam plugin's platform.integrity.token) and \"identity\" (the challenge it "
                "was made for); the engine's score gate does it when the Steam backend offers the \"integrity\" "
                "service (Steamworks SDK 1.57 or newer).");
        const SteamTicketResult who = steam_resolve_ticket(*ctx.checkers, p.ticket, p.identity);
        if (!who.ok())
            return ctx.error(req, who.refusal.httpStatus, who.refusal.code, who.refusal.message, who.refusal.hint,
                             who.refusal.retryable);
        p.playerId = who.steamId;
    }

    // The pool counts every request that holds one of the server's workers for long: a replay (its child, and the forward after
    // it) and a Steam forward of a score with limits only. Taken once per request, given back when the request ends.
    struct Slot {
        std::atomic<int>* n = nullptr;
        ~Slot() {
            if (n) --*n;
        }
    } slot;
    const auto take_slot = [&]() -> std::optional<ValidatorResponse> {
        int cur = running_.load();
        for (;;) {
            if (cur >= settings_.maxConcurrent) {
                ValidatorResponse busy =
                    ctx.error(req, 503, "busy",
                              "There are " + std::to_string(cur) + " scores in progress (at most " +
                                  std::to_string(settings_.maxConcurrent) + " at a time).",
                              "Try again in a few seconds.", true);
                busy.headers.emplace_back("Retry-After", "5");
                return busy;
            }
            if (running_.compare_exchange_weak(cur, cur + 1)) break;
        }
        slot.n = &running_;
        return std::nullopt;
    };

    // 3. The replay.
    if (p.proof == "replay") {
        if (p.recordingFrames == 0 || p.recordingFrames > static_cast<std::size_t>(settings_.maxFrames))
            return ctx.error(req, 413, "recording_too_long",
                             "The recording has " + std::to_string(p.recordingFrames) +
                                 " frames; this validator replays at most " + std::to_string(settings_.maxFrames) + ".",
                             "Prove a run that long with {proof: \"limits\"} instead.");
        if (p.frame >= p.recordingFrames)
            return ctx.error(req, 400, "bad_request",
                             "The score was submitted in frame " + std::to_string(p.frame) + ", past the recording's " +
                                 std::to_string(p.recordingFrames) + " frames.",
                             "Send the recording of the run up to the submit.");
        auto packed = crypto::base64url_decode(p.recordingData);
        if (!packed.ok())
            return ctx.error(req, 400, "bad_recording", "The recording is not base64url: " + packed.error().message,
                             "The recording is the input replay JSON, compressed with zlib, as unpadded base64url.");
        ImportLimits limits;
        limits.maxDecompressedBytes =
            kScoreMaxRecordingBytes;  // the child reads the text from a file; the server never parses it
        auto json = zlib_decompress(std::string_view(reinterpret_cast<const char*>(packed->data()), packed->size()), 0,
                                    limits, "the recording");
        if (!json.ok())
            return ctx.error(req, 400, "bad_recording", "The recording cannot be unpacked: " + json.error().message,
                             json.error().hint);
        if (json->empty() || (*json)[0] != '{')
            return ctx.error(req, 400, "bad_recording", "The recording is not an input replay (a JSON object).",
                             "It is the result of input.record / Engine::recorded_input().");

        if (auto busy = take_slot()) return *busy;

        // The recording goes to a file of its own, removed afterwards.
        std::error_code ec;
        const stdfs::path dir = fs::path_from_utf8(dataDir_) / "scores";
        stdfs::create_directories(dir, ec);
        const stdfs::path file =
            dir / ("run-" + std::to_string(counter_.fetch_add(1)) + "-" + req.nonce.substr(0, 16) + ".json");
        struct Cleanup {
            stdfs::path path;
            ~Cleanup() {
                std::error_code e;
                stdfs::remove(path, e);
            }
        } cleanup{file};
        {
            std::ofstream out(file, std::ios::binary);
            out.write(json->data(), static_cast<std::streamsize>(json->size()));
            if (!out)
                return ctx.error(req, 503, "replay_unavailable",
                                 "The validator cannot write the recording to " + fs::path_to_utf8(file) + ".",
                                 "Check the data folder of the validator.", true);
        }
        json->clear();
        json->shrink_to_fit();

        const std::size_t frames =
            p.recordingFrames + 1;  // the submit is handed to the gate one frame after it was made
        std::string program = settings_.factoria;
        if (program.empty()) program = fs::path_to_utf8(executable_path());
        ProcessOptions po;
        po.argv = child_argv(settings_, program,
                             {"run", fs::path_to_utf8(buildDir), "--headless", "--frames", std::to_string(frames),
                              "--input", fs::path_to_utf8(file), "--seed", std::to_string(p.seed), "--json"});
        po.inheritEnv = child_env_allow({});  // never the Steam key or the signing seed of this process
        po.timeoutSeconds = settings_.wallSeconds;
        po.endWithChild = true;
        po.dieWithParent = true;  // Linux: a server killed with SIGKILL takes the replay with it
        po.newSession = true;
        po.maxCapture = kMaxReportBytes;
        po.cancel = &cancel_;  // the server is stopping: the child ends now
        auto run = run_process(po);
        if (!run.ok())
            return ctx.error(req, 500, "replay_unavailable",
                             "The validator could not start the replay: " + run.error().message,
                             "Check validator.json scores.factoria. " + run.error().hint, false);
        if (run->cancelled)
            return ctx.error(req, 503, "shutting_down", "The validator is stopping; the replay was ended.",
                             "Try again when it is back.", true);
        for (const std::string& limit : take_limit_markers(run->stderrText))
            FA_WARN("validator",
                    "the replay child ran without its {} limit: the system refused `ulimit` (is a lower hard limit "
                    "already set?)",
                    limit);
        if (run->timedOut) {
            ValidatorResponse r =
                ctx.error(req, 503, "replay_timeout",
                          "The replay took more than " + std::to_string(settings_.wallSeconds) + " s and was stopped.",
                          "Try again later; a run this long needs {proof: \"limits\"}.", true);
            r.headers.emplace_back("Retry-After", "30");
            return r;
        }
        if (run->exitCode == -1)
            return ctx.error(req, 503, "replay_killed",
                             "The replay was stopped by its CPU or memory limit (or crashed): " +
                                 trim_text(run->stderrText, 300),
                             "Try again later.", true);
        const std::optional<Json> report = parse_report(run->stdoutText);
        if (run->exitCode != 0 || !report) {
            std::string why = trim_text(run->stderrText, 300);
            if (report) {
                if (report->contains("error") && (*report)["error"].is_string())
                    why = (*report)["error"].get<std::string>();
                else if (report->contains("scriptErrors") && (*report)["scriptErrors"].is_array() &&
                         !(*report)["scriptErrors"].empty())
                    why = (*report)["scriptErrors"][0].is_string() ? (*report)["scriptErrors"][0].get<std::string>()
                                                                   : (*report)["scriptErrors"][0].dump();
            }
            return ctx.error(
                req, 422, "replay_failed",
                "The replay did not run cleanly (exit code " + std::to_string(run->exitCode) +
                    "): " + trim_text(why, 400),
                "A recording that this build cannot play is refused. Record the run with the build you submit from.",
                false);
        }
        std::string seen;
        bool matched = false;
        if (const auto it = report->find("scores"); it != report->end() && it->is_array()) {
            for (const Json& e : *it) {
                if (!e.is_object() || e.value("boardId", std::string()) != p.boardId) continue;
                const bool same =
                    e.value("score", std::numeric_limits<long long>::min()) == p.score &&
                    e.value("proof", std::string()) == p.proof && e.value("frame", std::uint64_t(~0ull)) == p.frame &&
                    e.value("level", std::string()) == p.level &&
                    (e.contains("timeMs") ? std::optional<long long>(e["timeMs"].get<long long>()) : std::nullopt) ==
                        p.timeMs;
                if (same) {
                    matched = true;
                    break;
                }
                if (seen.size() < 200)
                    seen += (seen.empty() ? "" : ", ") + std::to_string(e.value("score", 0LL)) + " in frame " +
                            std::to_string(e.value("frame", std::uint64_t(0)));
            }
        }
        if (!matched)
            return ctx.error(
                req, 422, "score_mismatch",
                "The replay of " + std::to_string(frames) + " frames does not reach the score " +
                    std::to_string(p.score) + " on \"" + p.boardId + "\" in frame " + std::to_string(p.frame) + ": " +
                    (seen.empty() ? std::string("it submitted nothing there") : "it submitted " + seen) + ".",
                "The score, board, level, time and frame must be what the recorded run produces on build \"" +
                    p.version + "\".",
                false);
        return refuse_or_forward(req, ctx, p, true);
    }
    if (settings_.steam.enabled && p.store == "steam")
        if (auto busy = take_slot()) return *busy;
    return refuse_or_forward(req, ctx, p, false);
}

ValidatorResponse ValidatorScores::refuse_or_forward(const ValidatorRequest& req, ValidatorContext& ctx,
                                                     const Parsed& p, bool verified) {
    Json fields = Json::object({{"accepted", true},
                                {"store", p.store},
                                {"boardId", p.boardId},
                                {"score", p.score},
                                {"proof", p.proof},
                                {"verified", verified},
                                {"forwarded", false}});
    if (settings_.steam.enabled && p.store == "steam") {
        const Forwarded f = forward_to_steam(p);
        if (!f.ok) {
            ValidatorResponse r = ctx.error(req, f.httpStatus, f.code, f.message, f.hint, f.retryable);
            if (f.retryable) r.headers.emplace_back("Retry-After", "10");
            return r;
        }
        fields["forwarded"] = true;
        for (auto it = f.info.begin(); it != f.info.end(); ++it) fields[it.key()] = it.value();
    }
    return ctx.ok(req, "score", std::move(fields));
}

ValidatorScores::Forwarded ValidatorScores::forward_to_steam(const Parsed& p) {
    Forwarded out;
    const auto fail = [&](int status, std::string code, std::string message, std::string hint, bool retryable) {
        out.ok = false;
        out.httpStatus = status;
        out.code = std::move(code);
        out.message = std::move(message);
        out.hint = std::move(hint);
        out.retryable = retryable;
        return out;
    };
    const std::string key = env_ ? env_(settings_.steam.keyEnv) : std::string();
    if (key.empty())
        return fail(500, "store_not_configured",
                    "The validator has no Steam publisher key: the environment variable " + settings_.steam.keyEnv +
                        " is empty.",
                    "Set it on the server (never in validator.json) and restart; the score was not put on the board.",
                    false);
    if (p.playerId.size() < 15 || p.playerId.size() > 20 ||
        !std::all_of(p.playerId.begin(), p.playerId.end(), [](unsigned char c) { return std::isdigit(c); }))
        return fail(400, "player_required",
                    "A Steam score needs the player's SteamID64 (platform.player.id), got \"" + p.playerId + "\".",
                    "Sign the player in (platform.player.signIn()) before submitting.", false);
    if (p.score < -2147483648LL || p.score > 2147483647LL)
        return fail(422, "score_out_of_range",
                    "Steam keeps 32-bit scores; " + std::to_string(p.score) + " does not fit.",
                    "Submit a smaller number (a time in milliseconds fits for 24 days).", false);
    std::string name = p.storeBoardId;
    if (p.period == "daily" || p.period == "weekly") name += " " + p.periodKey;  // one Steam board per period
    const std::shared_ptr<HttpClient> client = http();
    if (!client->available())
        return fail(503, "store_unreachable",
                    "The validator has no HTTP client to reach Steam: " + client->unavailable_reason(),
                    "Install libcurl on the server.", true);
    const std::string base = settings_.steam.baseUrl;

    long long boardNumber = 0;
    if (const auto it = settings_.steam.boards.find(name); it != settings_.steam.boards.end()) {
        boardNumber = it->second;
    } else {
        std::lock_guard<std::mutex> lock(mutex_);
        const auto cached = steamIds_.find(name);
        if (cached != steamIds_.end()) boardNumber = cached->second;
    }
    if (boardNumber == 0) {
        {  // Steam's list was read a moment ago and has no such board: do not ask again for every request
            std::lock_guard<std::mutex> lock(mutex_);
            if (steamListed_ && std::chrono::steady_clock::now() - steamListedAt_ < std::chrono::seconds(30))
                return fail(404, "unknown_store_board",
                            "Steam has no leaderboard named \"" + name + "\" for the app " + settings_.steam.appId +
                                ".",
                            "Its boards: " + join(steamNames_, ", ") +
                                ". Create it in Steamworks (trusted writes) or list its id in "
                                "validator.json scores.steam.boards; the list is read again after 30 s.",
                            false);
        }
        HttpRequest rq;
        rq.method = "GET";
        rq.url = base + "/ISteamLeaderboards/GetLeaderboardsForGame/v2/?key=" + form_encode(key) +
                 "&appid=" + form_encode(settings_.steam.appId);
        bool stopping = false;
        const HttpResponse r = send_sync(*client, std::move(rq), 15.0, cancel_, stopping);
        if (stopping)
            return fail(503, "shutting_down", "The validator is stopping.", "Try again when it is back.", true);
        if (!r.ok)
            return fail(502, "store_unreachable", "Steam did not answer the board lookup: " + r.error,
                        "Try again later.", true);
        const Json j = parse_json_lenient(r.body);
        const Json* inner = j.is_object() ? (j.contains("response") ? &j["response"] : &j) : nullptr;
        if (r.status != 200 || !inner || !inner->is_object())
            return fail(r.status >= 500 || r.status == 429 ? 502 : 403, "store_rejected",
                        "Steam answered HTTP " + std::to_string(r.status) + " to the board lookup.",
                        "Check the publisher key and the appId in validator.json scores.steam.",
                        r.status >= 500 || r.status == 429);
        std::vector<std::string> names;
        std::map<std::string, long long> listed;
        if (const auto lb = inner->find("leaderboards"); lb != inner->end() && lb->is_array())
            for (const Json& e : *lb) {
                if (!e.is_object() || !e.contains("name") || !e["name"].is_string()) continue;
                names.push_back(e["name"].get<std::string>());
                if (e.contains("id") && e["id"].is_number_integer())
                    listed[e["name"].get<std::string>()] = e["id"].get<long long>();
            }
        if (const auto f = listed.find(name); f != listed.end()) boardNumber = f->second;
        {
            std::lock_guard<std::mutex> lock(mutex_);
            for (const auto& [n, id] : listed) steamIds_[n] = id;
            steamNames_ = names;
            steamListed_ = true;
            steamListedAt_ = std::chrono::steady_clock::now();
        }
        if (boardNumber == 0)
            return fail(
                404, "unknown_store_board",
                "Steam has no leaderboard named \"" + name + "\" for the app " + settings_.steam.appId + ".",
                (names.empty() ? std::string("The app has no leaderboards. ")
                               : "Its boards: " + join(names, ", ") + ". " + did_you_mean(name, names)) +
                    " Create it in Steamworks (trusted writes) or list its id in validator.json scores.steam.boards.",
                false);
    }

    HttpRequest rq;
    rq.method = "POST";
    rq.url = base + "/ISteamLeaderboards/SetLeaderboardScore/v1/";
    rq.headers.emplace_back("Content-Type", "application/x-www-form-urlencoded");
    rq.body = "key=" + form_encode(key) + "&appid=" + form_encode(settings_.steam.appId) +
              "&leaderboardid=" + std::to_string(boardNumber) + "&steamid=" + form_encode(p.playerId) +
              "&score=" + std::to_string(p.score) + "&scoremethod=KeepBest";
    bool stopping = false;
    const HttpResponse r = send_sync(*client, std::move(rq), 15.0, cancel_, stopping);
    if (stopping)
        return fail(503, "shutting_down", "The validator is stopping; the score may or may not have reached Steam.",
                    "Submit it again when the validator is back: Steam keeps the better score.", true);
    if (!r.ok)
        return fail(502, "store_unreachable", "Steam did not answer: " + r.error,
                    "The score was proved but not put on the board; try again later.", true);
    const Json j = parse_json_lenient(r.body);
    const Json* inner = j.is_object() ? (j.contains("result") && j["result"].is_object()       ? &j["result"]
                                         : j.contains("response") && j["response"].is_object() ? &j["response"]
                                                                                               : &j)
                                      : nullptr;
    const bool good = r.status == 200 && inner && inner->is_object() && inner->value("result", 0) == 1;
    if (!good)
        return fail(r.status >= 500 || r.status == 429 ? 502 : 403, "store_rejected",
                    "Steam did not take the score (HTTP " + std::to_string(r.status) + "): " + trim_text(r.body, 200),
                    "Check the publisher key, the app id and that the board has trusted writes.",
                    r.status >= 500 || r.status == 429);
    out.ok = true;
    if (inner->contains("global_rank_new") && (*inner)["global_rank_new"].is_number_integer())
        out.info["rank"] = (*inner)["global_rank_new"];
    if (inner->contains("score_changed") && (*inner)["score_changed"].is_boolean())
        out.info["scoreChanged"] = (*inner)["score_changed"];
    return out;
}

namespace {

ValidatorResponse score_route(const ValidatorRequest& req, ValidatorContext& ctx) {
    if (!ctx.scores)
        return ctx.error(req, 403, "scores_not_configured",
                         "This validator has no \"scores\" section in its validator.json.",
                         "Add \"scores\": {\"builds\": {\"<version>\": \"<folder of that build>\"}} "
                         "(docs/platform/PLATFORM_VALIDATOR.md, \"Scores\").");
    return ctx.scores->handle(req, ctx);
}

}  // namespace

void register_score_route(ValidatorRoutes& routes) {
    ValidatorRoute r{"POST", "/v1/score", score_route,
                     "checks a score with a replay or limits and answers the signed verdict"};
    r.maxBodyBytes = kScoreMaxBodyBytes;
    routes.add(std::move(r));
}

}  // namespace fa
