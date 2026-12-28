#include "settings_ai_pages.h"

#include <algorithm>

#include "panel_parts.h"

namespace fa::editor {

using namespace toolui;

namespace {

std::string word(Ui& ui, const Text& text) { return std::string(ui.strings().resolve(text)); }

// What holds the rows of one item of a list: its own ids, the page's spacing.
NodeDesc column() {
    NodeDesc desc;
    desc.layout.gap = Space::X6;
    desc.layout.shrink = 0.0f;
    return desc;
}

void unreadable_config(SettingsForm& form, const std::string& error) {
    if (error.empty()) return;
    form.note("configError", literal_text(word(form.ui, "editor.settings.ai.unreadable"_k) + " " + error), true);
    form.note("configFix", "editor.settings.ai.fixFile"_k);
}

}  // namespace

std::vector<AgentProvider> agent_providers(const ai::AiConfig& cfg) {
    std::vector<AgentProvider> out;
    for (const auto& [name, p] : cfg.providers) {
        AgentProvider a;
        a.modes = ai::permission_modes(p.kind);
        if (a.modes.empty()) continue;
        a.name = name;
        a.title = name + (p.kind == ai::ProviderKind::ClaudeCode ? "  (Claude Code)" : "  (Codex)");
        a.saved = ai::effective_permission_mode(p);
        a.fallback = ai::default_permission_mode(p.kind);
        a.explicitMode = !p.permissionMode.empty();
        a.ownArgv = !p.argv.empty();
        out.push_back(std::move(a));
    }
    return out;
}

AgentsRequest declare_agents_page(SettingsForm& form, const std::vector<AgentProvider>& providers, AgentsState& state,
                                  const std::string& configError) {
    Ui& ui = form.ui;
    AgentsRequest asked;
    const bool readable = configError.empty();
    unreadable_config(form, configError);
    form.note("intro", "editor.settings.agents.intro"_k);
    if (providers.empty())
        form.row("agents.mode", [&] { panel_note(ui, "none", "editor.settings.agents.none"_k); });
    for (const AgentProvider& p : providers) {
        ui.open(p.name, column());
        const auto picked = state.picked.find(p.name);
        const std::string shown = picked == state.picked.end() ? p.saved : picked->second;
        const auto current = std::ranges::find_if(p.modes, [&](const auto& m) { return shown == m.value; });
        const bool dangerous = current != p.modes.end() && current->dangerous;
        const bool changed = shown != p.saved;
        form.heading("provider", literal_text(p.title));

        std::vector<DropOption> options;
        for (const ai::PermissionMode& m : p.modes) {
            std::string label = m.value;
            if (m.dangerous)
                label += " " + word(ui, "editor.settings.agents.dangerous"_k);
            else if (p.fallback == m.value)
                label += " " + word(ui, "editor.settings.agents.default"_k);
            options.push_back({m.value, literal_text(std::move(label))});
        }
        std::string value = shown;
        const std::string mark = "aiset:agents:combo:" + p.name;
        if (form.choice("agents.mode", mark, options, value) && value != shown) {
            if (value == p.saved)
                state.picked.erase(p.name);
            else
                state.picked[p.name] = value;
            if (state.confirm == p.name) state.confirm.clear();
            state.message.clear();
        }
        // One line per value: what it allows. The one picked is marked.
        int line = 0;
        for (const ai::PermissionMode& m : p.modes) {
            const bool is = shown == m.value;
            std::string text = std::string(is ? "> " : "  ") + m.value +
                               (m.dangerous ? " " + word(ui, "editor.settings.agents.dangerous"_k) : std::string()) +
                               ": " + m.allows;
            const std::string key = "mode" + std::to_string(line++);
            if (m.dangerous)
                form.note(key, literal_text(std::move(text)), true);
            else if (is)
                form.warning(key, literal_text(std::move(text)));
            else
                form.note(key, literal_text(std::move(text)));
        }
        if (p.ownArgv) form.note("argv", "editor.settings.agents.ownArgv"_k);
        if (changed && dangerous)
            form.note("guard", literal_text(shown + " " + word(ui, "editor.settings.agents.guard"_k)), true);

        NodeDesc buttons;
        buttons.layout = panel_wrapping_row();
        ui.open("buttons", buttons);
        const bool can = changed && readable;
        const Text whyNot = !readable ? Text("editor.settings.ai.fixFile"_k) : "editor.settings.agents.noChange"_k;
        if (state.confirm == p.name) {
            ButtonProps yes;
            yes.name = "editor.settings.agents.allow"_k;
            yes.style = ButtonStyle::Danger;
            yes.enabled = can;
            yes.reason = whyNot;
            if (form.button("confirm", "aiset:agents:confirm", yes)) {
                state.confirm.clear();
                asked = {AgentsAct::Save, p.name, shown};
            }
            ButtonProps cancel;
            cancel.name = "editor.settings.agents.cancel"_k;
            if (form.button("cancel", "aiset:agents:cancel", cancel)) state.confirm.clear();
        } else {
            ButtonProps save;
            save.name = changed && dangerous ? "editor.settings.agents.saveAsk"_k : "editor.settings.agents.save"_k;
            save.tooltip = "editor.settings.agents.saveTip"_k;
            save.enabled = can;
            save.reason = whyNot;
            if (form.button("save", "aiset:agents:save:" + p.name, save)) {
                if (dangerous)
                    state.confirm = p.name;
                else
                    asked = {AgentsAct::Save, p.name, shown};
            }
        }
        if (p.explicitMode) {
            ButtonProps reset;
            reset.name = "editor.settings.agents.useDefault"_k;
            reset.tooltip = literal_text(word(ui, "editor.settings.agents.useDefaultTip"_k) + " (" + p.fallback + ").");
            reset.enabled = readable;
            reset.reason = "editor.settings.ai.fixFile"_k;
            if (form.button("reset", "aiset:agents:reset:" + p.name, reset))
                asked = {AgentsAct::UseDefault, p.name, {}};
        }
        ui.close();
        ui.close();
    }
    if (!state.message.empty()) form.note("message", literal_text(state.message), state.failed);
    return asked;
}

}  // namespace fa::editor
