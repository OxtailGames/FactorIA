// Installing TokenEconomizer from Settings > AI > Token savers (docs/AI_PROVIDERS.md, "Installing a plugin"): a read-only
// dry run of ai::plugin_install says what is already installed, and the install runs on its own thread (the Claude Code
// CLI's plugin commands). The page asks before it installs (settings_savers_editor.cpp).
#include <thread>

#include "editor_internal.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace {

// `claude plugin install tokeneconomizer@tokeneconomizer`: the program is shown by its name, not by its path.
std::string command_text(const Json& argv) {
    std::string out;
    for (std::size_t i = 0; argv.is_array() && i < argv.size(); ++i) {
        std::string a = argv[i].is_string() ? argv[i].get<std::string>() : std::string();
        if (i == 0) a = "claude";
        out += (out.empty() ? "" : " ") + a;
    }
    return out;
}

}  // namespace

void Editor::ai_plugin_start(const ai::AiConfig& cfg, const ai::PluginInstallRequest& request, bool install) {
    auto job = aiPluginJob_;
    {
        std::lock_guard<std::mutex> lock(job->mu);
        if (job->running) return;
        job->running = true;
        job->installing = install;
        job->cancel = false;
        if (install) {
            job->lines.clear();
            job->finished = false;
            job->message.clear();
        }
    }
    if (aiPluginThread_.joinable()) aiPluginThread_.join();
    ai::PluginInstallRequest req = request;
    req.dryRun = !install;
    req.configPath = aiSettings_.path;
    aiPluginThread_ = std::thread([job, cfg, req, install, python = aiPluginPython_] {
        const AppWakeOnExit wake("ai plugin");
        ai::PluginInstallHooks hooks;
        hooks.cancel = &job->cancel;
        hooks.pythonCommands = python;
        if (install) {
            hooks.onStep = [job](const Json& step) {
                const std::string status = step.value("status", std::string());
                const std::string id = step.value("id", std::string());
                std::string line;
                if (status == "running")
                    line = "Running: " +
                           (id == "entry" ? std::string("adding the entry to ai.json") : command_text(step["command"]));
                else if (status == "done")
                    line = "Done: " + id;
                else if (status == "skipped")
                    line = "Skipped " + id + ": " + step.value("detail", std::string());
                else if (status == "failed")
                    line = "Failed " + id + ": " + step.value("detail", std::string());
                if (line.empty()) return;
                std::lock_guard<std::mutex> lock(job->mu);
                job->lines.push_back(line);
            };
        }
        auto result = ai::plugin_install(cfg, req, hooks);
        std::lock_guard<std::mutex> lock(job->mu);
        job->running = false;
        if (install) {
            job->installing = false;
            job->finished = true;
            job->ok = bool(result);
            job->message = result ? result->value("message", std::string("Done.")) : result.error().to_string();
        } else {
            job->probeDone = true;
            job->probeError = result ? std::string() : result.error().to_string();
            job->probe = result ? *result : Json::object();
        }
    });
}

}  // namespace fa::editor
