// Console panel: log viewer (fa::recent_logs) + command line.
//   name {json}   runs a registered command through engine.commands()   e.g.  scene.list_entities {}
//   > code        evaluates JavaScript through script.eval              e.g.  > world.entities().length
//   help          lists commands          clear   clears the log
#include <algorithm>
#include <cstring>

#include "editor_internal.h"
#include "fa/live/protocol.h"

namespace fa::editor {

void Editor::run_console_line(const std::string& raw) {
    std::string line = raw;
    size_t a = line.find_first_not_of(" \t");
    if (a == std::string::npos) return;
    line = line.substr(a);
    while (!line.empty() && (line.back() == ' ' || line.back() == '\t')) line.pop_back();
    FA_INFO("console", "> {}", line);
    if (!engine_) {
        FA_WARN("console", "no project open");
        return;
    }
    if (line == "clear") {
        clear_recent_logs();
        return;
    }
    if (line == "help" || line == "?") {
        std::string names;
        for (const CommandInfo* c : engine_->commands().list()) names += c->name + "  ";
        FA_INFO("console", "commands: {}", names);
        FA_INFO("console", "usage: <command> {{json args}}   |   > <javascript>   |   clear");
        return;
    }
    CommandResult r;
    if (line[0] == '>') {
        std::string code = line.substr(1);
        // Pick the argument name from the command's own schema ("code", "source", "expression"...).
        std::string argName = "code";
        if (const CommandInfo* ci = engine_->commands().info("script.eval")) {
            if (ci->inputSchema.contains("properties") && ci->inputSchema["properties"].is_object()) {
                for (auto it = ci->inputSchema["properties"].begin(); it != ci->inputSchema["properties"].end(); ++it)
                    if (it.value().value("type", "") == "string") {
                        argName = it.key();
                        break;
                    }
            }
        }
        fx_preview_stop();  // a script may read or write anything
        r = edit_command("console:" + std::to_string(uiFrame_), "script.eval", Json::object({{argName, code}}), nullptr,
                         false, false);
    } else {
        size_t sp = line.find_first_of(" \t");
        std::string name = line.substr(0, sp);
        std::string rest = sp == std::string::npos ? "{}" : line.substr(sp + 1);
        auto args = parse_json(rest, "console");
        if (!args) {
            FA_ERROR("console", "arguments are not valid JSON: {}", args.error().to_string());
            return;
        }
        if (command_runs_on_device(name, *args)) {
            const CommandInfo* info = engine_->commands().info(name);
            CommandHandler handler = engine_->commands().handler(name);
            if (info && handler) {  // it waits for the game on the device: off the UI thread
                FA_INFO("console", "{}: sent to the device, the answer appears here", name);
                deviceConsole_.start(*info, std::move(handler), std::move(*args));
                return;
            }
        }
        if (name == "assets.move") {  // it plans and writes on a job
            FA_INFO("console", "assets.move: working, the answer appears here");
            defer_asset_move(
                *args,
                [this, name, args = *args](const CommandResult& done) {
                    after_command(name, args, done);
                    console_print(done);
                },
                {}, nullptr, true);
            return;
        }
        fx_preview_before_command(name);
        const CommandInfo* ci = engine_->commands().info(name);
        if (ci && !ci->readOnly && command_edits_scene(name, *args) && play_ == PlayState::Edit) {
            // One undo step: a Command step when the command has an inverse (undo_inverse.h), else a snapshot.
            r = edit_command("console:" + std::to_string(uiFrame_), name, *args, nullptr, false, false);
        } else {
            r = engine_->commands().call(name, *args);
            after_command(name, *args, r);
        }
    }
    console_print(r);
}

void Editor::console_print(const CommandResult& r) {
    if (r.ok)
        FA_INFO("console", "{}", r.result.dump(2));
    else
        FA_ERROR("console", "{}", r.error.dump(2));
}

void Editor::console_poll_device() {
    for (const auto& [name, r] : deviceConsole_.poll()) {
        if (name == "play.auto") playSessionsOutside_ = true;  // the Play sessions window reads the folder again
        console_print(r);
    }
}

namespace {
int history_cb(ImGuiInputTextCallbackData* d) {
    Editor* ed = static_cast<Editor*>(d->UserData);
    if (d->EventFlag == ImGuiInputTextFlags_CallbackHistory) {
        const int n = int(ed->consoleHistory_.size());
        if (n == 0) return 0;
        if (d->EventKey == ImGuiKey_UpArrow)
            ed->consoleHistoryPos_ = ed->consoleHistoryPos_ < 0 ? n - 1 : std::max(0, ed->consoleHistoryPos_ - 1);
        else if (d->EventKey == ImGuiKey_DownArrow)
            ed->consoleHistoryPos_ =
                ed->consoleHistoryPos_ < 0 ? -1 : (ed->consoleHistoryPos_ + 1 >= n ? -1 : ed->consoleHistoryPos_ + 1);
        const char* s = ed->consoleHistoryPos_ >= 0 ? ed->consoleHistory_[size_t(ed->consoleHistoryPos_)].c_str() : "";
        d->DeleteChars(0, d->BufTextLen);
        d->InsertChars(0, s);
    }
    return 0;
}
}  // namespace

void Editor::draw_console() {
    if (!begin_panel("console", "Console")) {
        ImGui::End();
        return;
    }
    static const char* levels[] = {"trace", "debug", "info", "warn", "error"};
    ImGui::SetNextItemWidth(90);
    ImGui::Combo("##lvl", &consoleLevel_, levels, 5);
    ImGui::SetItemTooltip("Minimum log level to show");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(220);
    ImGui::InputTextWithHint("##cf", "Filter...", &consoleFilter_);
    ImGui::SameLine();
    if (ImGui::Button("Clear")) clear_recent_logs();
    ImGui::SameLine();
    ImGui::Checkbox("Auto-scroll", &consoleAutoScroll_);
    ImGui::SameLine();
    ImGui::TextDisabled("%zu errors logged", error_count());

    const float inputH = ImGui::GetFrameHeightWithSpacing() + 2;
    ImGui::BeginChild("##logs", ImVec2(0, -inputH), ImGuiChildFlags_Borders);
    auto logs = recent_logs(1000, LogLevel(consoleLevel_));
    ImGui::PushStyleVar(ImGuiStyleVar_ItemSpacing, ImVec2(4, 1));
    for (const LogEntry& l : logs) {
        if (!consoleFilter_.empty() && !contains_ci(l.message, consoleFilter_) &&
            !contains_ci(l.category, consoleFilter_))
            continue;
        ImGui::PushStyleColor(ImGuiCol_Text, level_color(l.level));
        ImGui::TextDisabled("%s", log_wall_time(l.wallMs).c_str());
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip("%s\nframe %llu, %.2f s since start", log_wall_iso(l.wallMs).substr(0, 10).c_str(),
                              (unsigned long long)l.frame, l.time);
        ImGui::SameLine();
        ImGui::TextColored(ImVec4(0.45f, 0.62f, 0.9f, 1), "[%s]", l.category.c_str());
        ImGui::SameLine();
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextUnformatted(l.message.c_str());
        ImGui::PopTextWrapPos();
        ImGui::PopStyleColor();
    }
    ImGui::PopStyleVar();
    static std::uint64_t lastSeq = 0;
    const std::uint64_t seq = logs.empty() ? 0 : logs.back().seq;
    if (consoleAutoScroll_ && seq != lastSeq) ImGui::SetScrollHereY(1.0f);
    lastSeq = seq;
    ImGui::EndChild();

    ImGui::SetNextItemWidth(-FLT_MIN);
    if (consoleFocusInput_) {
        ImGui::SetKeyboardFocusHere();
        consoleFocusInput_ = false;
    }
    if (ImGui::InputTextWithHint("##cmd", "command {json}   |   > javascript   |   help", &consoleInput_,
                                 ImGuiInputTextFlags_EnterReturnsTrue | ImGuiInputTextFlags_CallbackHistory, history_cb,
                                 this)) {
        std::string line = consoleInput_;
        consoleInput_.clear();
        if (!line.empty()) {
            consoleHistory_.push_back(line);
            consoleHistoryPos_ = -1;
            run_console_line(line);
        }
        consoleFocusInput_ = true;
    }
    ImGui::End();
}

}  // namespace fa::editor
