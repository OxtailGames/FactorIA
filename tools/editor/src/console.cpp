// The lines of the command line of the Log panel (log_panel.cpp): what each one runs.
//   name {json}   runs a registered command through engine.commands()   e.g.  scene.list_entities {}
//   > code        evaluates JavaScript through script.eval              e.g.  > world.entities().length
//   help          lists commands          clear   clears the log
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
            (void)finish_aside_writes();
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
        if (name == "play.auto") playSessionsOutside_ = true;  // the Reports panel reads the folder again
        console_print(r);
    }
}

}  // namespace fa::editor
