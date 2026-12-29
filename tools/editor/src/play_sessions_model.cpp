// The data of the Play sessions tab (play_sessions_model.h).
#include "play_sessions_model.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <fstream>
#include <iterator>

#include "fa/core/fs.h"
#include "fa/runtime/play_session.h"

namespace fa::editor {

PlaySessionRow play_session_row(const std::string& name, const Json& j) {
    PlaySessionRow r;
    r.name = name;
    if (!j.is_object()) {
        r.error = "session.json is not an object";
        return r;
    }
    const auto count = [&j](const char* key) {
        const auto it = j.find(key);
        return it != j.end() && it->is_array() ? int(std::min<std::size_t>(it->size(), 100000)) : 0;
    };
    r.isAuto = session_text(j, "source") == "auto";
    r.scene = session_text(j, "scene");
    r.durationSec = session_number(j, "durationSec");
    r.ended = session_text(j, "ended");
    r.marks = count("marks");
    r.logs = count("logs");
    return r;
}

namespace {

// session.json of one session; an error says why in words.
Result<Json> read_session_json(const std::filesystem::path& folder, const std::string& name) {
    const std::filesystem::path file = folder / fs::path_from_utf8(name) / "session.json";
    std::error_code ec;
    const std::uintmax_t size = std::filesystem::file_size(file, ec);
    if (ec)
        return Error{"session.json cannot be read: " + ec.message(),
                     "the session may have been deleted: press Refresh"};
    if (size > kSessionFileBytes)
        return Error{
            std::format("session.json is {} MB, more than the {} a report reads", size >> 20, kSessionFileBytes >> 20),
            "delete the session, or read the file with another program"};
    std::ifstream in(file, std::ios::binary);
    std::string text(static_cast<std::size_t>(size), '\0');
    if (!in || !in.read(text.data(), std::streamsize(text.size())))
        return Error{"session.json cannot be read", "another program may hold it: press Refresh"};
    return parse_json(text, name + "/session.json");
}

int rounded_to_int(double v, double limit) {
    return std::isfinite(v) ? static_cast<int>(std::clamp(v, 0.0, limit)) : 0;
}

const Json* array_of(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_array() ? &*it : nullptr;
}

}  // namespace

std::vector<PlaySessionRow> read_play_sessions(const std::filesystem::path& folder, std::size_t max,
                                               const std::atomic<bool>* cancel) {
    const auto stopped = [cancel] { return cancel && cancel->load(); };
    std::vector<std::string> names;
    std::error_code ec;
    for (std::filesystem::directory_iterator it(folder, ec), end; !ec && it != end && !stopped(); it.increment(ec)) {
        std::error_code one;
        if (it->is_directory(one) && std::filesystem::exists(it->path() / "session.json", one))
            names.push_back(fs::path_to_utf8(it->path().filename()));
    }
    std::sort(names.rbegin(), names.rend());  // the names are timestamps: newest first
    std::vector<PlaySessionRow> rows;
    rows.reserve(std::min(names.size(), max));
    for (const std::string& name : names) {
        if (rows.size() >= max || stopped()) break;
        Result<Json> doc = read_session_json(folder, name);
        if (!doc.ok()) {
            PlaySessionRow bad;
            bad.name = name;
            bad.error = doc.error().to_string();
            rows.push_back(std::move(bad));
            continue;
        }
        rows.push_back(play_session_row(name, doc.value()));
    }
    return rows;
}

SessionReport session_report(const std::string& name, const Json& j) {
    SessionReport r;
    r.name = name;
    r.row = play_session_row(name, j);
    if (!r.row.error.empty()) {
        r.error = r.row.error;
        return r;
    }
    r.summary = play_session_summary(j);
    r.endedWhy = session_text(j, "endedWhy");
    r.endScreenshot = session_text(j, "endScreenshot");
    if (const auto it = j.find("score"); it != j.end() && it->is_number()) r.score = it->dump();
    if (const auto it = j.find("auto"); it != j.end() && it->is_object()) r.replay = session_text(*it, "replay");
    if (const Json* notes = array_of(j, "notes"))
        for (const Json& n : *notes)
            if (n.is_string() && r.notes.size() < kReportMarks) r.notes.push_back(n.get<std::string>());
    std::vector<std::pair<double, std::string>> scenes;  // where each stage began
    if (const Json* phases = array_of(j, "phases")) {
        r.stagesAll = phases->size();
        for (const Json& p : *phases) {
            if (!p.is_object()) continue;
            if (r.stages.size() < kReportStages)
                r.stages.push_back({session_text(p, "name"), session_number(p, "time")});
            if (std::string scene = session_text(p, "scene"); !scene.empty())
                scenes.emplace_back(session_number(p, "frame"), std::move(scene));
        }
    }
    if (const Json* marks = array_of(j, "marks")) {
        int n = 0;
        for (const Json& m : *marks) {
            if (r.marks.size() >= kReportMarks) break;
            ++n;
            if (!m.is_object()) continue;
            SessionMark mark;
            mark.number = rounded_to_int(session_number(m, "n", n), 1e6);
            mark.time = session_number(m, "time");
            mark.kind = session_text(m, "kind");
            mark.note = session_text(m, "note");
            mark.screenshot = session_text(m, "screenshot");
            if (const auto kept = m.find("replayable"); kept != m.end() && kept->is_boolean())
                mark.replayable = kept->get<bool>();
            mark.scene = r.row.scene;
            const double frame = session_number(m, "frame", -1);
            for (const auto& [from, scene] : scenes)
                if (from <= frame) mark.scene = scene;
            if (const Json* ups = array_of(m, "closeUps"); ups && !ups->empty() && (*ups)[0].is_object())
                mark.entity = session_text((*ups)[0], "entity");
            r.marks.push_back(std::move(mark));
        }
    }
    if (const auto it = j.find("perf"); it != j.end() && it->is_object()) {
        r.timed = true;
        r.frames = session_number(j, "frames");
        r.avgMs = session_number(*it, "avgMs");
        r.p95Ms = session_number(*it, "p95Ms");
        r.maxMs = session_number(*it, "maxMs");
        r.over16 = session_number(*it, "over16ms");
        r.over33 = session_number(*it, "over33ms");
    }
    return r;
}

SessionReport read_session_report(const std::filesystem::path& folder, const std::string& name) {
    Result<Json> doc = read_session_json(folder, name);
    if (doc.ok()) return session_report(name, doc.value());
    SessionReport r;
    r.name = r.row.name = name;
    r.error = r.row.error = doc.error().to_string();
    return r;
}

std::vector<SessionCompare> compare_sessions(const SessionReport& first, const SessionReport& second) {
    std::vector<SessionCompare> out;
    const auto add = [&out](const char* what, std::string a, std::string b) {
        if (a.empty() && b.empty()) return;
        if (a.empty()) a = "-";
        if (b.empty()) b = "-";
        out.push_back({what, std::move(a), std::move(b)});
    };
    const auto number = [&](const char* what, double SessionReport::* field, int digits) {
        const auto say = [field, digits](const SessionReport& r) {
            return r.error.empty() && r.timed ? std::format("{:.{}f}", r.*field, digits) : std::string();
        };
        add(what, say(first), say(second));
    };
    const auto text = [&](const char* what, auto get) {
        add(what, first.error.empty() ? get(first) : std::string(), second.error.empty() ? get(second) : std::string());
    };
    text("played", [](const SessionReport& r) { return std::string(r.row.isAuto ? "AI" : "you"); });
    text("scene", [](const SessionReport& r) { return r.row.scene; });
    text("duration", [](const SessionReport& r) { return std::format("{:.1f}", r.row.durationSec); });
    text("ended", [](const SessionReport& r) { return r.row.ended; });
    text("score", [](const SessionReport& r) { return r.score; });
    text("marks", [](const SessionReport& r) { return std::format("{}", r.row.marks); });
    text("logs", [](const SessionReport& r) { return std::format("{}", r.row.logs); });
    text("stages", [](const SessionReport& r) { return r.stagesAll ? std::format("{}", r.stagesAll) : std::string(); });
    number("frames", &SessionReport::frames, 0);
    number("avgMs", &SessionReport::avgMs, 1);
    number("p95Ms", &SessionReport::p95Ms, 1);
    number("maxMs", &SessionReport::maxMs, 1);
    number("over16", &SessionReport::over16, 0);
    number("over33", &SessionReport::over33, 0);
    return out;
}

bool is_session_folder_name(const std::string& name) {
    return !name.empty() && name != "." && name != ".." && name.find_first_of("/\\:") == std::string::npos &&
           name.find('\0') == std::string::npos;
}

std::string delete_play_session(const std::filesystem::path& folder, const std::string& name) {
    if (folder.empty() || !is_session_folder_name(name)) return "'" + name + "' is not the name of a session";
    const std::filesystem::path dir = folder / fs::path_from_utf8(name);
    std::error_code ec;
    if (!std::filesystem::exists(dir / "session.json", ec)) return "there is no session '" + name + "'";
    // session.json goes last: a folder that could only be emptied in part stays in the list and can be removed again.
    const std::string left = "'" + name + "' could not be removed: ";
    const char* hint = ". Close what has its files open and try again.";
    for (std::filesystem::directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec)) {
        if (it->path().filename() == "session.json") continue;
        std::error_code failed;
        std::filesystem::remove_all(it->path(), failed);
        if (failed) return left + failed.message() + hint;
    }
    if (!ec) std::filesystem::remove_all(dir, ec);
    return ec ? left + ec.message() + hint : std::string();
}

const PlaySessionRow* session_to_attach(const std::vector<PlaySessionRow>& rows, bool& fellBack) {
    fellBack = false;
    for (const PlaySessionRow& r : rows)
        if (!r.isAuto) return &r;
    if (rows.empty()) return nullptr;
    fellBack = true;
    return &rows.front();
}

std::string play_session_ended_words(const std::string& ended) {
    if (ended == "won") return "the bot finished the game";
    if (ended == "lost") return "the bot lost";
    if (ended == "timeout") return "it played all the time it had, with no problem";
    if (ended == "stuck") return "it got stuck";
    if (ended == "broken") return "it found something broken";
    if (ended == "quit") return "the game quit";
    if (ended == "aborted") return "it was aborted";
    return ended.empty() ? std::string("(not said)") : ended;
}

std::string play_session_label(const PlaySessionRow& r) {
    if (!r.error.empty()) return r.name + "  (unreadable)";
    std::string out = r.name + (r.isAuto ? "  AI  " : "  you  ");
    if (r.isAuto) {
        out += r.ended.empty() ? "?" : r.ended;
        if (r.marks > 0) out += std::format(", {} problem{}", r.marks, r.marks == 1 ? "" : "s");
    } else {
        out += std::format("{:.0f} s", r.durationSec);
        if (r.marks > 0) out += std::format(", {} mark{}", r.marks, r.marks == 1 ? "" : "s");
    }
    return out;
}

}  // namespace fa::editor
