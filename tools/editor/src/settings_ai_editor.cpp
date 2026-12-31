// The editor's side of the AI pages of the Settings window (settings_ai_pages.h): what they are declared with and
// what their buttons do.
#include <algorithm>

#include "editor_internal.h"
#include "settings_dock.h"

namespace fa::editor {

using toolui::operator""_k;

// ai.json was written by a page: the editor's configuration follows it, and so does everything that was read from it.
void Editor::ai_config_saved(const std::string& notice) {
    const Result<void> loaded = ai_user_config_reload();
    if (!loaded) {
        notify(toolui::Text("editor.settings_ai.say.savedButAiJsonNo"_k, Json{{"error", loaded.error().to_string()}}),
               2);
        return;
    }
    // The window that still holds the other tabs keeps what was typed in them.
    if (aiSettings_.loaded) {
        const ai::AiConfig cfg = ai_user_config();
        ai_settings_load(cfg, AiDraftKeep::Typed);
    }
    notify(toolui::literal_text(notice));
    if (!aiDetecting_.load()) ai_refresh_providers();
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "panels");
}

void Editor::settings_agents_page(SettingsForm& form) {
    SettingsDock& d = settings_dock();
    if (!aiDetected_.load()) {
        if (!aiDetecting_.load()) ai_refresh_providers();
        form.row("agents.mode", [&] { form.note("reading", toolui::Text("editor.settings_ai.say.readingAiJson"_k)); });
        form.window.still_reading();
        form.ui.wake_in(0.1);
        return;
    }
    std::uint64_t revision = 0;
    {
        std::lock_guard<std::mutex> lock(aiProjMu_);
        revision = aiProjGen_;
    }
    if (d.agentsRevision != revision) {
        d.agentsRevision = revision;
        std::lock_guard<std::mutex> lock(aiMu_);
        d.agentProviders = agent_providers(aiConfig_);
        d.aiConfigError = aiConfigError_;
    }
    const AgentsRequest asked = declare_agents_page(form, d.agentProviders, d.agents, d.aiConfigError);
    if (asked.act == AgentsAct::None) return;
    const std::string mode = asked.act == AgentsAct::Save ? asked.mode : std::string();
    std::string path;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        path = aiConfig_.sourcePath;
    }
    if (path.empty()) path = ai::default_config_path();
    if (const Result<void> saved = ai::save_provider_permission_mode(asked.provider, mode, path); !saved) {
        d.agents.message = saved.error().to_string();
        d.agents.failed = true;
        return;
    }
    d.agents.picked.erase(asked.provider);
    d.agents.confirm.clear();
    d.agents.failed = false;
    const auto it = std::ranges::find(d.agentProviders, asked.provider, &AgentProvider::name);
    d.agents.message = asked.act == AgentsAct::Save
                           ? asked.provider + ": permission mode " + mode + " saved."
                           : asked.provider + ": back to the default (" +
                                 (it == d.agentProviders.end() ? std::string() : it->fallback) + ").";
    ai_config_saved("Permission mode saved. The next message to the AI uses it.");
}

}  // namespace fa::editor
