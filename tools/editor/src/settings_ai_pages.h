// The pages of the Settings window about the AI (settings_window.h): what each one shows and what its widgets asked
// for. No Editor in it, so a test declares a page without one; settings_ai_editor.cpp does what was asked.
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "fa/ai/config.h"
#include "settings_window.h"

namespace fa::editor {

// ---- Agent permissions ----
struct AgentProvider {
    std::string name, title;
    std::vector<ai::PermissionMode> modes;
    std::string saved, fallback;  // the mode in force and the agent's default
    bool explicitMode = false;    // ai.json says it
    bool ownArgv = false;         // the provider has its own command line
};
// The command-line agents of `cfg`: the providers that have a permission mode.
std::vector<AgentProvider> agent_providers(const ai::AiConfig& cfg);

struct AgentsState {
    std::map<std::string, std::string> picked;  // provider -> a mode chosen and not saved
    std::string confirm;                        // the provider whose dangerous mode waits for a yes
    std::string message;
    bool failed = false;
};
enum class AgentsAct : std::uint8_t { None, Save, UseDefault };
struct AgentsRequest {
    AgentsAct act = AgentsAct::None;
    std::string provider, mode;
};
// `configError`: why ai.json cannot be read, "" when it can; then nothing is saved.
AgentsRequest declare_agents_page(SettingsForm& form, const std::vector<AgentProvider>& providers, AgentsState& state,
                                  const std::string& configError);

}  // namespace fa::editor
