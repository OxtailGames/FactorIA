// The Tool servers page of Settings (settings_tools_page.cpp): reading ai.json, saving its "mcpServers" and nothing
// else, and the Test buttons, which connect on a thread of their own. docs/AI_PROVIDERS.md ("External tools").
#include "editor_internal.h"
#include "fa/ai/mcp_client.h"
#include "fa/platform/app.h"
#include "settings_dock.h"

namespace fa::editor {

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
        std::string text;
        bool ok = false;
        auto resolved = ai::resolve_tool_server(server, ai::system_env());
        std::vector<std::string> secrets = tool_server_secrets(server);
        if (!resolved) {
            text = resolved.error().message + (resolved.error().hint.empty() ? "" : " " + resolved.error().hint);
        } else {
            // What the references of the server stood for is as secret as a key typed in it.
            for (const auto& [name, value] : resolved->headers) secrets.push_back(value);
            for (const auto& [name, value] : resolved->env)
                if (value.size() >= 8) secrets.push_back(value);
            ai::McpOptions mo;
            mo.transport = transport;
            mo.cancel = cancel.get();
            mo.connectTimeoutSeconds = 20;
            auto client = ai::McpClient::connect(*resolved, mo);
            if (!client) {
                text = client.error().message + (client.error().hint.empty() ? "" : " " + client.error().hint);
            } else {
                ok = true;
                const auto& tools = (*client)->tools();
                text = "Connected" +
                       ((*client)->server_description().empty() ? std::string()
                                                                : " to " + (*client)->server_description()) +
                       ": " + std::to_string(tools.size()) + (tools.size() == 1 ? " tool" : " tools");
                for (std::size_t i = 0; i < tools.size() && i < 12; ++i) text += (i == 0 ? " (" : ", ") + tools[i].name;
                if (!tools.empty()) text += tools.size() > 12 ? ", ...)" : ")";
            }
        }
        {
            std::lock_guard<std::mutex> lock(tests->mu);
            tests->text[server.name] = scrubbed(std::move(text), secrets);
            tests->ok[server.name] = ok;
        }
        aiToolTestRunning_ = false;
    });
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
    if (asked.save) {
        d.tools.saveError.clear();
        if (auto saved = ai::save_tool_servers(d.tools.servers, view.path); !saved) {
            d.tools.saveError = saved.error().to_string();
        } else {
            d.tools.saved = d.tools.servers;
            d.tools.changedOutside = false;
            ai_config_saved("Tool servers saved. The next message to the AI uses them.");
        }
    }
}

}  // namespace fa::editor
