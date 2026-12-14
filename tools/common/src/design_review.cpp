// design.review (fa/tooling/design_review.h): grades play sessions against the rule table below.
#include "fa/tooling/design_review.h"

#include <algorithm>
#include <cmath>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/play_session.h"
#include "util.h"

namespace fa {
namespace design_review {

namespace {
namespace stdfs = std::filesystem;

const char* const kBroken = "Broken builds are not design problems";

// The rule table. Each rule names the section of docs/GAME_DESIGN.md it comes from; a test checks that the section exists.
const std::vector<Rule> kRules = {
    {"D01", "ended-broken", "error", kBroken,
     "Fix what ended the run (endedWhy, the problem marks, scriptErrors) and play.auto again: a build that breaks "
     "cannot be "
     "judged on its design."},
    {"D02", "ended-stuck", "error", "Readable goals and feedback",
     "The bot stopped making progress: look at the stuck mark's screenshot. If a person would be as lost, show the "
     "goal "
     "(a prompt, an arrow, a highlighted object); if only the bot is lost, teach scripts/autoplay.js the way."},
    {"D03", "script-errors", "error", kBroken,
     "Read the errors (script_errors, game_logs) and fix the first; a script that throws leaves its behaviour half "
     "run."},
    {"D04", "problem-marks", "warning", kBroken,
     "Open each mark with play.report {\"mark\": n}: a fall, a menu the bot could not leave, a non-finite position, an "
     "exception every frame or a hook that did not load."},
    {"D05", "slow-first-stage", "warning", "The first 30 seconds",
     "The first phase mark (game.phase) or scene change after the start came after 30 s of game time. Mark it at the "
     "moment "
     "the player achieves something (a first goal, a first reward), not at t=0, and bring that moment inside 30 "
     "seconds: "
     "start in the action, cut the intro or make it skippable."},
    {"D06", "no-stages", "info", "Numbers a play session gives",
     "The run has no game.phase marks and no scene change after the first scene, so the first stage and the pacing "
     "cannot "
     "be graded: mark the stages in scripts/autoplay.js with game.phase(name)."},
    {"D07", "lopsided-phase", "warning", "Difficulty curve and pacing",
     "One stage takes far longer than the others: split it with a goal or a reward in the middle, or cut what "
     "repeats."},
    {"D08", "slow-frames", "warning", "Numbers a play session gives",
     "The 95th percentile frame is over 33 ms: open play.report's profile and spikes, and the performance checks "
     "(docs_read ai-guide, section 13). The frame times depend on the machine the session ran on: a slow or busy "
     "machine "
     "gives slow frames the game does not have elsewhere, so measure again on the target machine before you chase "
     "the number."},
    {"D09", "frame-spike", "warning", "Numbers a play session gives",
     "One frame took over 200 ms: look at the spike's frame in play.report spikes (entities, render stats) and what "
     "the game "
     "loaded or spawned there. One slow frame can come from the machine it ran on (a busy or slow computer, a first "
     "load): run the session again and act only on a spike that comes back."},
    {"D10", "always-won", "info", "Difficulty curve and pacing",
     "Every run was won with no problem: if the game should challenge, add pressure that costs something (an enemy, a "
     "timer, "
     "a limited resource). The bot is not a person, so judge by hand too."},
    {"D11", "never-won", "warning", "Difficulty curve and pacing",
     "At least 3 runs were lost or timed out and none was won: check that the way through exists (play.auto with a "
     "hook "
     "that finishes the level), then ease the early difficulty. A bot that never wins may only mean the hook is "
     "missing; a "
     "game with no win condition (an endless game) should ignore this rule."},
    {"D12", "not-auto", "info", "Numbers a play session gives",
     "A session recorded in the editor has no end state, stages or score: run play.auto to have them graded."},
};

struct Finding {
    const Rule* rule;
    std::vector<std::string> sessions;
    Json evidence;
    int phase = 0;  // 1-based; 0 = none
};

const Rule& rule_named(const char* id) {
    for (const Rule& r : kRules)
        if (std::string_view(r.id) == id) return r;
    return kRules.front();  // unreachable: the ids below come from the table
}

double round1(double v) { return std::round(v * 10.0) / 10.0; }

struct Phase {
    std::string name;
    double time = 0;
};

std::vector<Phase> phases_of(const Json& s) {
    std::vector<Phase> out;
    const auto it = s.find("phases");
    if (it == s.end() || !it->is_array()) return out;
    for (const Json& p : *it)
        if (p.is_object()) out.push_back({session_text(p, "name"), session_number(p, "time")});
    return out;
}

void grade_one(const std::string& name, const Json& s, std::vector<Finding>& out) {
    const std::string source = session_text(s, "source");
    const std::string ended = session_text(s, "ended");
    const double duration = session_number(s, "durationSec");
    if (source != "auto") {
        out.push_back({&rule_named("D12"), {name}, Json::object({{"source", source.empty() ? "editor" : source}})});
    }
    if (ended == "broken")
        out.push_back(
            {&rule_named("D01"), {name}, Json::object({{"ended", ended}, {"endedWhy", session_text(s, "endedWhy")}})});
    if (ended == "stuck")
        out.push_back(
            {&rule_named("D02"),
             {name},
             Json::object({{"ended", ended}, {"endedWhy", session_text(s, "endedWhy")}, {"durationSec", duration}})});
    if (const auto it = s.find("scriptErrors"); it != s.end() && it->is_array() && !it->empty()) {
        Json first = Json::array();
        for (std::size_t i = 0; i < it->size() && i < 3; ++i) first.push_back((*it)[i]);
        out.push_back({&rule_named("D03"), {name}, Json::object({{"count", it->size()}, {"first", first}})});
    }
    if (const auto it = s.find("marks"); it != s.end() && it->is_array()) {
        Json marks = Json::array();
        for (const Json& m : *it) {
            const std::string kind = session_text(m, "kind");
            if (kind.empty()) continue;
            if (kind == "stuck" && ended == "stuck") continue;  // D02 says it
            marks.push_back(Json::object({{"n", session_number(m, "n")},
                                          {"kind", kind},
                                          {"time", session_number(m, "time")},
                                          {"note", session_text(m, "note")}}));
        }
        if (!marks.empty()) out.push_back({&rule_named("D04"), {name}, Json::object({{"marks", marks}})});
    }
    if (source == "auto") {
        const std::vector<Phase> phases = phases_of(s);
        if (phases.size() <= 1) {
            if (duration >= 60)
                out.push_back(
                    {&rule_named("D06"), {name}, Json::object({{"phases", phases.size()}, {"durationSec", duration}})});
        } else {
            if (phases[1].time > kFirstStageSeconds)
                out.push_back({&rule_named("D05"),
                               {name},
                               Json::object({{"firstStage", phases[1].name},
                                             {"atSec", round1(phases[1].time)},
                                             {"limitSec", kFirstStageSeconds}}),
                               2});
            std::vector<double> len;
            for (std::size_t i = 0; i < phases.size(); ++i) {
                const double end = i + 1 < phases.size() ? phases[i + 1].time : std::max(duration, phases[i].time);
                len.push_back(std::max(0.0, end - phases[i].time));
            }
            if (len.size() >= 3) {
                const std::size_t big =
                    static_cast<std::size_t>(std::max_element(len.begin(), len.end()) - len.begin());
                // the median of the OTHER phases with a duration: the longest one must not move it, and the scene phase at
                // t=0 (duration 0) is not a stage
                std::vector<double> sorted;
                for (std::size_t i = 0; i < len.size(); ++i)
                    if (i != big && len[i] > 0) sorted.push_back(len[i]);
                std::sort(sorted.begin(), sorted.end());
                const double median = sorted.empty() ? 0.0 : sorted[sorted.size() / 2];
                if (!sorted.empty() && len[big] >= kLopsidedMinSeconds && len[big] > kLopsidedFactor * median)
                    out.push_back({&rule_named("D07"),
                                   {name},
                                   Json::object({{"phase", phases[big].name},
                                                 {"lastsSec", round1(len[big])},
                                                 {"medianSec", round1(median)}}),
                                   static_cast<int>(big) + 1});
            }
        }
    }
    if (const auto it = s.find("perf"); it != s.end() && it->is_object()) {
        const double p95 = session_number(*it, "p95Ms"), mx = session_number(*it, "maxMs");
        if (p95 > kP95FrameMs)
            out.push_back({&rule_named("D08"), {name}, Json::object({{"p95Ms", p95}, {"limitMs", kP95FrameMs}})});
        if (mx > kMaxFrameMs)
            out.push_back({&rule_named("D09"), {name}, Json::object({{"maxMs", mx}, {"limitMs", kMaxFrameMs}})});
    }
}

}  // namespace

const std::vector<Rule>& rules() { return kRules; }

Json grade(const std::vector<std::pair<std::string, Json>>& sessions) {
    std::vector<Finding> found;
    std::vector<std::string> autoNames, won, lostOrTimeout;
    std::size_t winners = 0;
    for (const auto& [name, s] : sessions) {
        const std::size_t before = found.size();
        grade_one(name, s, found);
        if (session_text(s, "source") != "auto") continue;
        autoNames.push_back(name);
        const std::string ended = session_text(s, "ended");
        // a note (info) is not a problem: only errors and warnings keep a won run from counting as "no problem"
        const bool problem = std::any_of(found.begin() + static_cast<std::ptrdiff_t>(before), found.end(),
                                         [](const Finding& f) { return std::string_view(f.rule->severity) != "info"; });
        if (ended == "won") {
            ++winners;
            if (!problem) won.push_back(name);
        } else if (ended == "lost" || ended == "timeout") {
            lostOrTimeout.push_back(
                name);  // broken, stuck, aborted (a wall-clock cap) and quit say nothing about difficulty
        }
    }
    if (autoNames.size() >= kMinSetSessions && won.size() == autoNames.size())
        found.push_back(
            {&rule_named("D10"), autoNames, Json::object({{"autoSessions", autoNames.size()}, {"won", winners}})});
    else if (lostOrTimeout.size() >= kMinSetSessions && winners == 0)
        found.push_back(
            {&rule_named("D11"), lostOrTimeout,
             Json::object({{"autoSessions", autoNames.size()}, {"lostOrTimedOut", lostOrTimeout.size()}, {"won", 0}})});
    // errors first, then warnings, then notes; the order of grading inside each
    auto rank = [](const Finding& f) {
        return std::string_view(f.rule->severity) == "error"     ? 0
               : std::string_view(f.rule->severity) == "warning" ? 1
                                                                 : 2;
    };
    std::stable_sort(found.begin(), found.end(), [&](const Finding& a, const Finding& b) { return rank(a) < rank(b); });
    int counts[3] = {0, 0, 0};
    Json list = Json::array();
    for (const Finding& f : found) {
        ++counts[rank(f)];
        Json o = Json::object({{"rule", f.rule->id}, {"name", f.rule->name}, {"severity", f.rule->severity}});
        o["sessions"] = Json(f.sessions);
        if (f.phase > 0) o["phase"] = f.phase;
        o["evidence"] = f.evidence;
        o["fix"] = f.rule->fix;
        o["doc"] = std::string("docs/GAME_DESIGN.md, \"") + f.rule->section + "\"";
        list.push_back(std::move(o));
    }
    Json names = Json::array();
    for (const auto& p : sessions) names.push_back(p.first);
    const char* verdict = counts[0] > 0 ? "errors" : counts[1] > 0 ? "warnings" : "ok";
    Json out =
        Json::object({{"sessions", names},
                      {"graded", sessions.size()},
                      {"verdict", verdict},
                      {"counts", Json::object({{"error", counts[0]}, {"warning", counts[1]}, {"info", counts[2]}})},
                      {"findings", list}});
    out["note"] = "A bot is not a person: these numbers find broken, stuck, slow and lopsided builds; whether the game "
                  "is clear, fair or "
                  "fun is still judged by playing it and looking at the screenshots (docs/GAME_DESIGN.md).";
    return out;
}

}  // namespace design_review

namespace {
namespace stdfs = std::filesystem;
using namespace design_review;

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

std::vector<std::string> session_names(const std::string& projectDir) {
    std::vector<std::string> names;
    std::error_code ec;
    const stdfs::path dir = stdfs::path(projectDir) / kPlaySessionsDir;
    for (stdfs::directory_iterator it(fs::os_path(dir), ec), end; !ec && it != end; it.increment(ec))
        if (it->is_directory(ec) && stdfs::exists(it->path() / "session.json", ec))
            names.push_back(fs::path_to_utf8(it->path().filename()));
    std::sort(names.rbegin(), names.rend());
    return names;
}

Json run_design_review(const Json& a, const std::string& projectDir) {
    const int given = int(a.contains("session")) + int(a.contains("sessions")) + int(a.contains("last"));
    if (given > 1)
        bad(a.contains("session") ? "/session" : "/sessions",
            "session, sessions and last each pick the sessions to grade, so only one can be given.",
            "Pass one of them: a name, a list of names, or how many of the latest to grade.");
    const std::vector<std::string> names = session_names(projectDir);
    std::vector<std::string> pick;
    if (a.contains("session")) {
        if (!a["session"].is_string())
            bad("/session", "must be a session folder name.", "Use a name from play.sessions.");
        pick.push_back(a["session"].get<std::string>());
    } else if (a.contains("sessions")) {
        if (!a["sessions"].is_array() || a["sessions"].empty() || a["sessions"].size() > kMaxSessions)
            bad("/sessions", "must be a list of 1 to " + std::to_string(kMaxSessions) + " session folder names.",
                "Use names from play.sessions.");
        for (std::size_t i = 0; i < a["sessions"].size(); ++i) {
            const Json& v = a["sessions"][i];
            if (!v.is_string())
                bad("/sessions/" + std::to_string(i), "must be a session folder name.",
                    "Use a name from play.sessions.");
            pick.push_back(v.get<std::string>());
        }
    } else {
        double last = 1;
        if (a.contains("last")) {
            if (!a["last"].is_number_integer())
                bad("/last", "must be a whole number from 1 to " + std::to_string(kMaxSessions) + ".",
                    "Use last: 3 to grade the 3 newest sessions.");
            last = a["last"].get<double>();
            if (last < 1 || last > double(kMaxSessions))
                bad("/last",
                    "is " + std::to_string(static_cast<long long>(last)) + "; it must be from 1 to " +
                        std::to_string(kMaxSessions) + ".",
                    "Use last: 3 to grade the 3 newest sessions.");
        }
        if (names.empty())
            throw CommandError("not_found",
                               "No play session found under " + std::string(kPlaySessionsDir) +
                                   ", so there is nothing to grade.",
                               "Run play.auto first (factoria call play.auto '{\"seconds\":60}'), once per seed for a "
                               "set (\"seed\": 1, 2, 3), then call design.review again.");
        for (std::size_t i = 0; i < names.size() && i < static_cast<std::size_t>(last); ++i) pick.push_back(names[i]);
    }
    std::vector<std::pair<std::string, Json>> sessions;
    for (std::size_t i = 0; i < pick.size(); ++i) {
        const std::string& n = pick[i];
        const std::string at = a.contains("sessions") ? "/sessions/" + std::to_string(i) : "/session";
        if (std::find(names.begin(), names.end(), n) == names.end())
            throw CommandError("not_found", at + ": no play session named '" + n + "'. " + did_you_mean(n, names),
                               names.empty() ? "Run play.auto first to record one." : "play.sessions lists them.");
        auto j = load_json_file(
            fs::path_to_utf8(stdfs::path(projectDir) / kPlaySessionsDir / fs::path_from_utf8(n) / "session.json"));
        if (!j.ok())
            throw CommandError("invalid_argument", at + ": session '" + n + "' cannot be read: " + j.error().message,
                               j.error().hint);
        if (!j.value().is_object())
            throw CommandError("invalid_argument", at + ": session '" + n + "' is not a JSON object.",
                               "Delete the folder or record the session again.");
        sessions.emplace_back(n, std::move(j.value()));
    }
    return grade(sessions);
}

}  // namespace

void register_design_review_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo c;
    c.name = "design.review";
    c.category = "play";
    c.readOnly = true;
    c.summary =
        "Grade play sessions against game-design rules (stuck, broken, slow first stage, lopsided pacing, too easy, "
        "too hard, perf) with the evidence and what to fix.";
    c.description = "Reads recorded play sessions (the latest by default; `session`, `sessions` or `last` pick others) "
                    "and applies the rule "
                    "table: each finding has a rule id, a severity (error, warning, info), the session and phase, the "
                    "numbers it is based "
                    "on, a fix and the section of docs/GAME_DESIGN.md it comes from. Run play.auto first, several "
                    "seeds for a set. Changes "
                    "nothing. Example: {\"last\":3}." FA_COMMAND_DETAILS
                    "Rules: D01 ended broken; D02 ended stuck; D03 script errors; D04 problem marks (fall, menu, not "
                    "finite, exception loop, "
                    "hook); D05 the first stage change (second phase) comes after 30 s of game time; D06 a long run "
                    "with no game.phase marks "
                    "(info); D07 a phase at least 20 s long and over 4 times the median of the other phases; D08 p95 "
                    "frame over 33.3 ms; D09 a frame over "
                    "200 ms; D10 at least 3 play.auto sessions, every one won with no error or warning (too easy, "
                    "info); D11 at least 3 play.auto "
                    "sessions lost or timed out and none won (too hard, or the bot has no hook; stuck, broken, aborted "
                    "and quit runs do not count; ignore it for an endless game). D12 a session recorded in the editor, "
                    "which has no end state "
                    "(info). Returns {sessions, graded, verdict (ok, warnings, errors), counts, findings: [{rule, "
                    "name, severity, sessions, "
                    "phase?, evidence, fix, doc}], note}. A bot is not a person: a clean verdict means the build works "
                    "and its numbers are "
                    "sane, not that the game is fun.";
    c.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{
        "session":{"type":"string","description":"One session folder name from play.sessions. Cannot be combined with sessions or last."},
        "sessions":{"type":"array","minItems":1,"maxItems":30,"items":{"type":"string"},"description":"Session folder names to grade together (a set of play.auto runs, to find too easy and too hard)."},
        "last":{"type":"integer","minimum":1,"maximum":30,"description":"Grade this many of the newest sessions. Default (when no session is picked): 1, the latest. Cannot be combined with session or sessions."}}})");
    registry.add(c, [projectDir](const Json& a) { return run_design_review(a, projectDir); });
    registry.declare_capabilities("design.review", capability_sets::reads());
}

}  // namespace fa
