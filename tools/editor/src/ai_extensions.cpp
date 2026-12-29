// The draft of Settings > AI > Extensions and Token savers (settings_extensions_editor.cpp, settings_savers_editor.cpp):
// what the user's ai.json ("extensions", "savers") and the open project's .factoria/extensions.json say.
#include "editor_internal.h"
#include "fa/ai/extension_plan.h"

namespace fa::editor {

void Editor::ai_extensions_load(const ai::AiConfig& cfg) {
    auto& x = aiSettings_.ext;
    x = AiSettingsDraft::ExtensionsDraft{};
    ++aiTrustGen_;
    x.user = cfg.extensions.entries;
    x.userLoaded = x.user;
    x.inherit = cfg.extensions.inheritUserPlugins;
    x.inheritLoaded = x.inherit;
    x.savers = cfg.savers;
    x.saversLoaded = cfg.savers;
    {
        std::lock_guard<std::mutex> lock(aiPluginJob_->mu);
        aiPluginJob_->probeDone = false;  // the tab asks the Claude Code CLI again about TokenEconomizer
    }
    if (projectDir_.empty()) return;
    ai::ProjectExtensions p = ai::load_project_extensions(projectDir_);
    x.projectExists = p.exists;
    x.projectError = p.error;
    x.projectHash = p.hash;
    x.project = p.entries;
    x.projectLoaded = p.entries;
    const ai::ClaudeProjectSettings claude = ai::load_claude_project_settings(projectDir_);
    x.claudeHash = claude.hash;
    x.claudeGrants = claude.describe();
    const std::string cfgPath = cfg.sourcePath.empty() ? ai::default_config_path() : cfg.sourcePath;
    x.projectTrusted =
        p.error.empty() && ai::project_extensions_trusted(ai::extensions_trust_path(cfgPath), projectDir_, p.hash,
                                                          nullptr, false, claude.hash);
}

}  // namespace fa::editor
