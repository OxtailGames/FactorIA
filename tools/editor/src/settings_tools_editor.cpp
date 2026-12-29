// The Tool servers page of Settings (settings_tools_page.cpp): reading ai.json, saving its "mcpServers" and nothing
// else, and the Test buttons, which connect on a thread of their own. docs/AI_PROVIDERS.md ("External tools").
#include "editor_internal.h"
#include "fa/platform/app.h"
#include "settings_dock.h"

namespace fa::editor {

using toolui::operator""_k;

using namespace toolui;

void Editor::ai_tool_test(const ai::ToolServer& server) {
    if (aiToolTestRunning_.load() || !settings_) return;
    if (aiToolTestThread_.joinable()) aiToolTestThread_.join();
    auto tests = settings_->tools.tests;
    {
        std::lock_guard<std::mutex> lock(tests->mu);
        tests->text[server.name] = "Testing...";
        tests->ok.erase(server.name);
    }
    aiToolTestCancel_ = std::make_shared<CancelFlag>(false);
    aiToolTestRunning_ = true;
    aiToolTestThread_ = std::thread([this, tests, server, cancel = aiToolTestCancel_, transport = aiToolTransport_] {
        const AppWakeOnExit wake("tool server test");
        bool ok = false;
        std::string text = test_tool_server(server, ai::system_env(), transport, cancel.get(), ok);
        {
            std::lock_guard<std::mutex> lock(tests->mu);
            tests->text[server.name] = std::move(text);
            tests->ok[server.name] = ok;
        }
        aiToolTestRunning_ = false;
    });
}

namespace {
constexpr const char* kPersonSaves =
    "Only you can save the tool servers: they are programs that are run. An agent cannot.";
}  // namespace

// Writes the list to ai.json and follows it; false with the reason on the page. A file whose servers are not the ones
// the list was read from is left alone, but for `over` (the page's "Save anyway").
bool Editor::save_tool_server_list(bool over) {
    ToolsState& tools = settings_->tools;
    const std::string source = ai_user_config().sourcePath;
    tools.saveError.clear();
    if (pressed_by_agent()) {
        tools.saveError = kPersonSaves;
        return false;
    }
    bool changed = false;
    if (auto saved = ai::save_tool_servers(tools.servers, source.empty() ? ai::default_config_path() : source,
                                           over ? nullptr : &tools.saved, &changed);
        !saved) {
        tools.saveError = saved.error().to_string();
        tools.changedOutside = tools.changedOutside || changed;
        return false;
    }
    tools.saved = tools.servers;
    tools.changedOutside = false;
    ai_config_saved("Tool servers saved. The next message to the AI uses them.");
    return true;
}

bool Editor::save_unsaved_tool_servers() {
    if (!settings_) return true;
    if (pressed_by_agent()) {  // before what is typed is taken into the list
        notify("editor.settings.say.toolServersPersonOnly"_k, 2);
        return false;
    }
    if (apply_tool_typing(settings_->tools) && save_tool_server_list(false)) return true;
    const std::string& why = settings_->tools.pasteFailed         ? settings_->tools.pasteMessage
                             : settings_->tools.saveError.empty() ? settings_->tools.editError
                                                                  : settings_->tools.saveError;
    notify(toolui::Text("editor.settings_tools.say.toolServersNotSaved"_k, Json{{"why", why}}), 2);
    return false;
}

void Editor::settings_tools_page(SettingsForm& form, bool footer) {
    SettingsDock& d = *settings_;
    if (!aiDetected_.load() && !aiDetecting_.load()) ai_refresh_providers();
    if (!aiDetected_.load()) {
        if (!footer) {
            form.row("tools.servers", [&] { form.note("reading", "editor.settings.ai.reading"_k); });
            form.row("tools.paste", [] {});
            form.window.still_reading();
            form.ui.wake_in(0.1);
        }
        return;
    }
    std::uint64_t revision = 0;
    {
        std::lock_guard<std::mutex> lock(aiProjMu_);
        revision = aiProjGen_;
    }
    ToolsView view;
    ai::AiConfig cfg;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        view.configError = aiConfigError_;
        if (d.tools.readRevision != revision) cfg = aiConfig_;
    }
    if (d.tools.readRevision != revision) read_tool_servers(d.tools, cfg, revision);
    {
        const std::string source = ai_user_config().sourcePath;
        view.path = source.empty() ? ai::default_config_path() : source;
    }
    view.testing = aiToolTestRunning_.load();
    if (view.testing) form.ui.wake_in(0.1);
    const ToolsRequest asked =
        footer ? declare_tools_footer(form, d.tools, view) : declare_tools_page(form, d.tools, view);
    if (asked.test) ai_tool_test(asked.server);
    if (asked.cancelTest && aiToolTestCancel_) aiToolTestCancel_->store(true);
    if (asked.reread) {
        (void)ai_user_config_reload();
        d.tools.servers = d.tools.saved;
        d.tools.readRevision = ~std::uint64_t(0);
    }
    if (asked.save) (void)save_tool_server_list(asked.saveOver);
}

}  // namespace fa::editor
