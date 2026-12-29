// Play sessions in the editor: records Play .. Stop (input, frame times, warnings/errors), F9 problem marks, and writes
// .factoria/sessions/<name>/ at Stop. File format and the play.sessions / play.report commands: fa/runtime/play_session.h.
#include <ctime>
#include <filesystem>

#include "editor_internal.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "reports_panel.h"

namespace fa::editor {

using toolui::operator""_k;

void Editor::session_begin() {
    if (!engine_) return;
    run_ = PlayRun{};
    run_.active = true;
    run_.startFrame = engine_->frame_index();
    run_.logSeq = log_last_seq();  // wall clock: only for the folder name
    engine_
        ->start_input_recording();  // the engine hears the keys, mouse, pads, frame times and clipboard reads of the game
    PlaySession& s = run_.session;
    s.name = play_session_name(std::time(nullptr));
    s.scene = scenePath_;
    s.fixedHz = engine_->fixed_dt() > 0 ? 1.0 / engine_->fixed_dt() : 60.0;
    playNotice_.clear();
    profView_.reset();
    Profiler::get().set_enabled(
        true);  // the session records where the time goes; profile_tick() keeps it on until Stop
    run_.profile.add_memory(engine_->profile_memory());
    engine_->dialogue_seen(true);  // the dialogue lines shown in this session start counting here
}

// Going back in time stops the input recording: how far the replay of this session goes.
void Editor::session_note_input_end() {
    if (run_.session.inputEnds < 0 && !engine_->input_recording())
        run_.session.inputEnds = static_cast<std::int64_t>(engine_->input_recording_frames());
}

void Editor::session_frame(double dt, std::uint64_t frameBefore) {
    if (!run_.active) return;
    session_note_input_end();
    if (run_.skipNext) {
        run_.skipNext = false;
        return;
    }
    if (Profiler::on() && engine_->frame_index() > frameBefore) run_.profile.add_frame(Profiler::get().last());
    const double ms = dt * 1000.0;
    run_.frameMs.push_back(ms);
    run_.session.durationSec += dt;
    const std::vector<PlaySpike>& sp = run_.session.spikes;
    if (ms > 20.0 && (sp.size() < 10 || ms > sp.back().ms)) {  // only the slow ones pay for the stats
        PlaySpike k;
        k.frame = frameBefore - run_.startFrame;
        k.ms = ms;
        k.entities = int(world().entity_count());
        if (engine_->renderer()) k.renderStats = engine_->renderer()->stats(false).to_json();
        keep_worst_spike(run_.session.spikes, std::move(k));
    }
}

void Editor::session_end() {
    if (!run_.active) return;
    run_.active = false;
    const Json loading = engine_->loading_report();
    engine_->end_load_trace();  // hands the first-use order to the background writer (EngineConfig::loadOrderSink)
    PlaySession s = std::move(run_.session);
    s.loading = loading;
    s.frames = engine_->frame_index() - run_.startFrame;
    if (s.frames == 0 && s.marks.empty()) return;  // nothing was played
    s.perf = compute_frame_stats(run_.frameMs);
    if (run_.profile.frames() > 0) {
        run_.profile.add_memory(engine_->profile_memory());
        s.profile = run_.profile.to_json();
    }
    for (const LogEntry& l : recent_logs(200, LogLevel::Warn, run_.logSeq))
        s.logs.push_back(Json::object({{"seq", l.seq},
                                       {"frame", l.frame >= run_.startFrame ? l.frame - run_.startFrame : 0},
                                       {"level", log_level_name(l.level)},
                                       {"category", l.category},
                                       {"message", l.message}}));
    if (s.inputEnds < 0 && !engine_->input_recording())
        s.inputEnds = static_cast<std::int64_t>(engine_->input_recording_frames());
    s.input = engine_->stop_input_recording();
    s.dialogueSeen = engine_->dialogue_seen(true);
    auto w = write_play_session(std::string(kPlaySessionsDir) + "/" + s.name, s);
    if (!w.ok()) {
        notify(toolui::Text("editor.play_session.say.couldNotSaveThePlay"_k, Json{{"error", w.error().to_string()}}),
               2);
        return;
    }
    if (!s.marks.empty() || !s.logs.empty()) {
        playNotice_ = "Last play: " + std::to_string(s.marks.size()) + " mark(s), " + std::to_string(s.logs.size()) +
                      " warning(s)/error(s).";
    }
    if (reports_) reports_->sessions_changed();  // the Reports panel lists it
    FA_INFO("editor", "play session saved: {}/{}", kPlaySessionsDir, s.name);
}

void Editor::mark_problem() {
    if (!engine_ || !run_.active || play_ != PlayState::Playing || markOpen_) return;
    pause();  // the game stops exactly here; Resume happens when the note is saved
    const std::uint64_t frame = engine_->frame_index() - run_.startFrame;
    session_note_input_end();
    PlayMark m;
    m.frame = frame;
    m.time = double(frame) * engine_->fixed_dt();
    m.screenshot = "mark-" + std::to_string(run_.session.marks.size() + 1) + ".png";
    std::string err;
    if (!engine_->screenshot(std::string(kPlaySessionsDir) + "/" + run_.session.name + "/" + m.screenshot, &err)) {
        notify(toolui::Text("editor.play_session.say.markWithoutPicture"_k, Json{{"err", err}}), 1);
        m.screenshot.clear();
    }
    markPending_ = m;
    markNote_.clear();
    markOpen_ = true;
}

void Editor::mark_finish(bool save) {
    if (!markOpen_) return;
    markOpen_ = false;
    if (save) {
        markPending_.note = markNote_.empty() ? "(no note)" : markNote_;
        run_.session.marks.push_back(markPending_);
        const bool lost =
            run_.session.inputEnds >= 0 && markPending_.frame > static_cast<std::uint64_t>(run_.session.inputEnds);
        notify(toolui::Text(lost ? toolui::TextKey("editor.playSession.say.markedLost"_k)
                                 : toolui::TextKey("editor.playSession.say.marked"_k),
                            Json{{"frame", markPending_.frame}, {"note", markPending_.note}}));
    } else if (!markPending_.screenshot.empty()) {
        std::error_code ec;
        std::filesystem::remove(
            fs::resolve(std::string(kPlaySessionsDir) + "/" + run_.session.name + "/" + markPending_.screenshot), ec);
    }
    if (engine_ && play_ == PlayState::Paused) {  // back to the game
        engine_->set_paused(false);
        play_ = PlayState::Playing;
        run_.skipNext = true;
    }
}

// Closed from elsewhere (Stop): the dialog is not declared and goes.
bool Editor::declare_mark_ask() {
    if (!markOpen_) return false;
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.mark.title"_k;
    ask.message = toolui::Text("editor.app.mark.ask"_k, Json::object({{"frame", std::to_string(markPending_.frame)}}));
    ask.buttons = {{.key = "cancel", .name = "editor.app.cancel"_k, .cancel = true},
                   {.key = "save", .name = "editor.app.mark.save"_k, .primary = true}};
    ask.layout.width = 520.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/mark", ask);
    toolui::TextFieldProps note;
    note.name = "editor.app.mark.note"_k;
    note.value = markNote_;
    const toolui::TextFieldResult typed = toolui::text_field(ui, "note", note);
    name_node("mark:note", typed.node);
    if (typed.changed || typed.committed || typed.submitted) markNote_ = typed.value;
    if (typed.submitted) answer.submit = true;
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer, {{"mark:save", "save"}, {"mark:cancel", "cancel"}});
    if (answer.chosen.empty()) return true;
    mark_finish(answer.chosen == "save");
    ui.invalidate();
    return true;
}

}  // namespace fa::editor
