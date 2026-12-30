// The data of the Play sessions tab of the Reports panel (reports_panel.h): the sessions under .factoria/sessions/ as rows,
// which one "Attach last play session" picks for the AI chat, one session as the report shows it, two sessions side by
// side and the removal of one. Plain logic over session.json (fa/runtime/play_session.h): no drawing, no Editor; tests
// call it directly. What reads or removes files takes the folder of the sessions, so that it can run on a thread.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/json.h"

namespace fa::editor {

// One session.json as a list row. `isAuto`: written by play.auto (the bot played), not by a person pressing Play .. Stop.
struct PlaySessionRow {
    std::string name;  // folder name under .factoria/sessions/
    bool isAuto = false;
    std::string scene;
    double durationSec = 0;
    std::string ended;  // auto sessions: won | lost | timeout | stuck | broken | quit | aborted
    int marks = 0;      // the player's F9 marks, or the problems the bot found
    int logs = 0;       // warnings and errors logged while it ran
    std::string error;  // session.json could not be read: why ("" = fine)
};
// "Attach last play session" looks at the newest ones (a cap on the work, not on the folder).
inline constexpr std::size_t kPlaySessionRows = 30;
// Caps of what is read: of the sessions listed, of the bytes of one session.json, and of what a report shows of it.
inline constexpr std::size_t kReportSessions = 100000;
inline constexpr std::uintmax_t kSessionFileBytes = 16u << 20;
inline constexpr std::size_t kReportMarks = 40, kReportStages = 60;

// The row of one session.json (`name` is its folder).
PlaySessionRow play_session_row(const std::string& name, const Json& sessionJson);
// The newest `max` sessions in `folder` (<project>/.factoria/sessions), newest first (reads their session.json files).
// `cancel` stops it between two files.
std::vector<PlaySessionRow> read_play_sessions(const std::filesystem::path& folder, std::size_t max,
                                               const std::atomic<bool>* cancel = nullptr);

// A problem the bot found, or a mark the player made.
struct SessionMark {
    int number = 0;
    double time = 0;
    std::string kind, note, screenshot;  // the screenshot is a file of the session's folder ("" = none)
    bool replayable = true;
    std::string scene;   // where it happened: the scene of the stage it is in, else the session's
    std::string entity;  // the id of the first entity of its close-ups ("" = none)
};
struct SessionStage {
    std::string name;
    double time = 0;
};
// One session as the report shows it. `error` not empty: its session.json could not be read, and only `name` is set.
struct SessionReport {
    std::string name, error;
    PlaySessionRow row;
    std::string summary, endedWhy, score, replay, endScreenshot;
    std::vector<std::string> notes;
    std::vector<SessionStage> stages;  // the first kReportStages of stagesAll
    std::vector<SessionMark> marks;    // the first kReportMarks of row.marks
    std::size_t stagesAll = 0;
    bool timed = false;  // it says how long its frames took; false: the numbers below say nothing
    double frames = 0, avgMs = 0, p95Ms = 0, maxMs = 0, over16 = 0, over33 = 0;
};
SessionReport session_report(const std::string& name, const Json& sessionJson);
SessionReport read_session_report(const std::filesystem::path& folder, const std::string& name);

// Two sessions side by side: what is compared (a key of the editor's strings under editor.reports.compare.) and what each
// says. A row neither of them says anything about is left out.
struct SessionCompare {
    std::string what, first, second;
};
std::vector<SessionCompare> compare_sessions(const SessionReport& first, const SessionReport& second);

// Whether `name` can be the folder of one session: a name, never a path.
bool is_session_folder_name(const std::string& name);
// Removes the folder of one session for good. "" when it is gone, else why not.
std::string delete_play_session(const std::filesystem::path& folder, const std::string& name);

// Which session "Attach last play session" puts in the AI chat. A person who presses it means their own play: the newest session
// they played, and only when there is none the newest automatic one, which `fellBack` marks so the caller says so. nullptr
// when there are no sessions. `rows` are newest first.
const PlaySessionRow* session_to_attach(const std::vector<PlaySessionRow>& rows, bool& fellBack);

// The row's one-line label: "20261107-001214-auto  AI  timeout, 2 problems" / "20261107-001200  you  3 marks".
std::string play_session_label(const PlaySessionRow& row);

// The words for a session's "ended": "reached the end of the level" ... for the report's header line.
std::string play_session_ended_words(const std::string& ended);

}  // namespace fa::editor
