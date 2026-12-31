#pragma once

#include <atomic>
#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

#include "fa/ai/config.h"
#include "fa/ai/http.h"
#include "fa/core/types.h"
#include "settings_window.h"

namespace fa::editor {

// Nothing but {key}, ${NAME} and the word of an authorization scheme: it can be shown, it holds no key.
bool only_placeholders(std::string_view value);
// A command line with a key written in it (after a flag that names one, or with the shape of one).
bool args_hold_secret(std::string_view args);
// An address with a key in it (user:password@, or a query parameter that names one).
bool url_holds_secret(std::string_view url);
// Every text of a server that could be a key, the longest first.
std::vector<std::string> tool_server_secrets(const ai::ToolServer& server);
// `text` with each of `secrets` as "***".
std::string scrubbed(std::string text, const std::vector<std::string>& secrets);

// Connects to the server and lists its tools, as the Test button does (it blocks: a thread of its own). What it says
// has no key in it: neither a typed one nor what `env` gave for apiKeyEnv and the ${NAME} references.
std::string test_tool_server(const ai::ToolServer& server, const ai::EnvLookup& env, const ai::HttpTransport& transport,
                             const CancelFlag* cancel, bool& ok);

// What the Test buttons found; shared with the thread that runs them.
struct ToolTests {
    std::mutex mu;
    std::map<std::string, std::string> text;  // by server name, with no key in it
    std::map<std::string, bool> ok;
};

struct ToolPair {
    std::string name, value;  // a header, or a variable of the environment
    std::uint64_t id = 0;     // of its fields
};

struct ToolsState {
    std::vector<ai::ToolServer> servers, saved;  // the working copy, and what ai.json had when it was read
    std::vector<std::string> inheritEnvGlobal;
    std::uint64_t readRevision = ~std::uint64_t(0);
    bool changedOutside = false;  // ai.json changed while there were edits
    int editing = -1;             // the server in the form; -1: no form
    bool adding = false;
    ai::ToolServer edit;
    std::vector<ToolPair> headers, env;
    std::string args, newKey, editError;
    std::uint64_t forms = 0, pairs = 0;  // each form and pair has its own fields
    bool showPaste = false, pasteFailed = false;
    std::string paste, pasteName, pasteMessage, saveError;
    std::shared_ptr<ToolTests> tests = std::make_shared<ToolTests>();
};

// The list is another than the one read.
bool tool_servers_changed(const ToolsState& state);
// Something here would be lost if the panel closed: a list that is not saved, or anything typed in the form or the
// paste box.
bool tool_servers_pending(const ToolsState& state);
// Puts what is typed (the paste box, then the open form) into the list. False: a message on the page says why not.
bool apply_tool_typing(ToolsState& state);
// Takes what ai.json holds; with unsaved edits it keeps them and says the file changed.
void read_tool_servers(ToolsState& state, const ai::AiConfig& config, std::uint64_t revision);
// Opens the form on the server `index`, or on a new one (-1).
void open_tool_form(ToolsState& state, int index);
// The server the form describes, or what is wrong with it.
Result<ai::ToolServer> build_tool_form(const ToolsState& state);
// Adds what a service's documentation gives for Claude Code; the message says what was taken, or why nothing was.
void import_tool_json(ToolsState& state);

struct ToolsView {
    std::string path;         // the ai.json it is saved in
    std::string configError;  // why it cannot be read, "" fine
    bool testing = false;
};

struct ToolsRequest {
    bool save = false, cancelTest = false, reread = false;
    bool saveOver = false;  // with save: the person pressed "Save anyway"
    bool test = false;
    ai::ToolServer server;  // to test
};

ToolsRequest declare_tools_page(SettingsForm& form, ToolsState& state, const ToolsView& view);
ToolsRequest declare_tools_footer(SettingsForm& form, ToolsState& state, const ToolsView& view);

}  // namespace fa::editor
