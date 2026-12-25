// Native plugins: loading the libraries, the FaPluginApi they register through, and installing what they registered
// into an engine (fa/runtime/plugins.h).
#include "fa/runtime/plugins.h"

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <system_error>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/services/platform.h"
#include "plugin_backend.h"

#if defined(_WIN32)
#include <cwctype>

#include <windows.h>
#elif !defined(__EMSCRIPTEN__)
#include <dlfcn.h>
#endif
#if defined(__ANDROID__)
#include "sokol_app.h"
#endif

// One call of a handler: what reply() or fail() answered.
struct FaCall {
    fa::Json result;
    std::string error, hint;
    bool failed = false, answered = false;
};

namespace fa {

namespace stdfs = std::filesystem;

namespace {

struct Command {
    CommandInfo info;
    CommandHandler call;  // the FaHandler and its user pointer, through invoke()
};

// A plugin this process opened. Never unloaded: its handlers and the api pointer it keeps stay valid.
struct Loaded {
    std::string name, library;
    std::string error;  // why it is not loaded ("" = loaded)
    std::vector<Command> commands;
    std::vector<ScriptPlugin::Function> functions;
    std::optional<PluginBackendSpec> backend;  // what add_backend registered (ABI version 2)
    FaTextInputHandler textInput = nullptr;    // what add_text_input registered (ABI version 3)
    void* textInputUser = nullptr;
    int steamDeck = -1;              // what set_device_fact("steamDeck") said (ABI version 4); -1 nothing
    std::optional<PluginQuit> quit;  // what request_quit said (ABI version 6); kept when the entry point then fails
    bool initializing = false;  // add_command / add_function / add_backend are accepted only inside the entry point
    FaPluginApi api{};
};

std::mutex g_mutex;

std::map<std::string, std::unique_ptr<Loaded>>& loaded() {  // key: name + '\n' + library
    static std::map<std::string, std::unique_ptr<Loaded>> m;
    return m;
}

// Text plugins handed back with submit_text, until the next frame takes it (any thread may add).
std::mutex g_submittedMutex;
std::vector<std::string>& submitted() {
    static std::vector<std::string> v;
    return v;
}

std::map<std::string, FaPluginInitFn>& statics() {
    static std::map<std::string, FaPluginInitFn> m;
    return m;
}

Loaded* of(const FaPluginApi* api) { return api ? static_cast<Loaded*>(api->host) : nullptr; }

// What the plugins of the running game may read (ABI version 6): a copy of the project's factoria.json and whether the game
// is an exported one. Its own lock, never g_mutex: read_project_json is called inside fa_plugin_init, which runs under
// g_mutex. Set by install_plugins before it opens anything; a later engine of the process replaces it.
std::mutex g_gameMutex;
std::optional<Json> g_gameSettings;  // guarded by g_gameMutex
bool g_gameExported = false;         // guarded by g_gameMutex

int refuse(const Loaded& p, const char* what, const std::string& why);

constexpr std::size_t kMaxSettingText = 65536;  // the longest value read_project_json hands out

// The value an RFC 6901 pointer names, or null. No exceptions: the pointer is split and walked by hand.
const Json* resolve_pointer(const Json& root, std::string_view pointer, bool& malformed) {
    malformed = false;
    if (pointer.empty()) return &root;
    if (pointer.front() != '/') {
        malformed = true;
        return nullptr;
    }
    const Json* at = &root;
    std::size_t start = 1;
    for (;;) {
        const std::size_t end = pointer.find('/', start);
        std::string token(pointer.substr(start, end == std::string_view::npos ? end : end - start));
        std::string key;
        for (std::size_t i = 0; i < token.size(); ++i) {
            if (token[i] != '~') {
                key += token[i];
            } else if (i + 1 < token.size() && token[i + 1] == '0') {
                key += '~';
                ++i;
            } else if (i + 1 < token.size() && token[i + 1] == '1') {
                key += '/';
                ++i;
            } else {
                malformed = true;
                return nullptr;
            }
        }
        if (at->is_object()) {
            auto it = at->find(key);
            if (it == at->end()) return nullptr;
            at = &*it;
        } else if (at->is_array()) {
            const bool digits = !key.empty() && key.size() <= 9 &&
                                std::all_of(key.begin(), key.end(), [](char c) { return c >= '0' && c <= '9'; });
            if (!digits || (key.size() > 1 && key[0] == '0')) return nullptr;
            const std::size_t index = std::stoul(key);
            if (index >= at->size()) return nullptr;
            at = &(*at)[index];
        } else {
            return nullptr;
        }
        if (end == std::string_view::npos) return at;
        start = end + 1;
    }
}

int read_project_json(const FaPluginApi*, const char* pointer, char* buffer, std::uint32_t capacity) {
    std::string text;
    {
        std::lock_guard<std::mutex> lock(g_gameMutex);
        if (!g_gameSettings) return -4;
        bool malformed = false;
        const Json* found = resolve_pointer(*g_gameSettings, pointer ? pointer : "", malformed);
        if (malformed) return -3;
        if (!found) return -1;
        text = found->dump();
    }
    if (text.size() > kMaxSettingText) return -2;
    const std::size_t length = text.size();
    if (length >= capacity || !buffer) {
        if (buffer && capacity > 0) buffer[0] = '\0';
        return static_cast<int>(length);
    }
    std::memcpy(buffer, text.c_str(), length + 1);
    return static_cast<int>(length);
}

int is_exported_game(const FaPluginApi*) {
    std::lock_guard<std::mutex> lock(g_gameMutex);
    return g_gameExported ? 1 : 0;
}

void request_quit(const FaPluginApi* api, int exitCode, const char* message) {
    Loaded* p = of(api);
    if (!p) return;
    if (!p->initializing) {
        refuse(*p, "request_quit", "ask for the quit inside fa_plugin_init only (the engine reads it when it returns)");
        return;
    }
    p->quit = PluginQuit{p->name, exitCode, message ? message : ""};
}

bool is_snake(const std::string& s) {
    return !s.empty() && s[0] >= 'a' && s[0] <= 'z' && std::all_of(s.begin(), s.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_';
    });
}

bool is_js_identifier(const std::string& s) {
    auto start = [](char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || c == '$'; };
    return !s.empty() && start(s[0]) &&
           std::all_of(s.begin(), s.end(), [&](char c) { return start(c) || (c >= '0' && c <= '9'); });
}

Json invoke(FaHandler handler, void* user, const Json& args) {
    FaCall call;
    const std::string text = args.dump();
    handler(&call, text.c_str(), user);
    if (call.failed) throw CommandError("failed", call.error, call.hint);
    return call.result;  // null when the handler did not answer
}

int refuse(const Loaded& p, const char* what, const std::string& why) {
    FA_ERROR(p.name, "{} refused: {}", what, why);
    return 1;
}

int add_command(const FaPluginApi* api, const FaCommandDesc* d) {
    Loaded* p = of(api);
    if (!p || !d) return 1;
    const std::string name = d->name ? d->name : "";
    const std::string prefix = p->name + ".";
    if (!p->initializing)
        return refuse(*p, "add_command", "'" + name + "': register commands inside fa_plugin_init only");
    if (name.rfind(prefix, 0) != 0 || !is_snake(name.substr(prefix.size())))
        return refuse(*p, "add_command",
                      "'" + name + "' is not a command name of this plugin: use \"" + prefix +
                          "<verb>\" in snake_case, e.g. \"" + prefix + "status\"");
    if (!d->summary || !*d->summary)
        return refuse(*p, "add_command",
                      "'" + name +
                          "' has no summary: every command needs a doc string, one imperative line "
                          "(\"Unlock an achievement.\") that MCP clients and `factoria commands` show");
    if (!d->handler) return refuse(*p, "add_command", "'" + name + "' has no handler");
    if (std::any_of(p->commands.begin(), p->commands.end(), [&](const Command& c) { return c.info.name == name; }))
        return refuse(*p, "add_command", "'" + name + "' is registered twice");
    Command c;
    c.info.name = name;
    c.info.summary = d->summary;
    c.info.description = d->description ? d->description : "";
    c.info.readOnly = d->read_only != 0;
    c.info.category = p->name;
    if (d->input_schema && *d->input_schema) {
        auto schema = parse_json(d->input_schema, name + " input_schema");
        if (!schema.ok() || !schema->is_object())
            return refuse(*p, "add_command",
                          "the input_schema of '" + name + "' is not a JSON Schema object" +
                              (schema.ok() ? std::string() : ": " + schema.error().message) +
                              ". Example: {\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"}}}");
        c.info.inputSchema = std::move(schema.value());
    }
    c.call = [handler = d->handler, user = d->user](const Json& args) { return invoke(handler, user, args); };
    p->commands.push_back(std::move(c));
    return 0;
}

int add_function(const FaPluginApi* api, const FaFunctionDesc* d) {
    Loaded* p = of(api);
    if (!p || !d) return 1;
    const std::string name = d->name ? d->name : "";
    if (!p->initializing)
        return refuse(*p, "add_function", "'" + name + "': register functions inside fa_plugin_init only");
    if (!is_js_identifier(name))
        return refuse(*p, "add_function",
                      "'" + name + "' is not a JavaScript identifier (scripts call plugins." + p->name +
                          ".<name>(...)): use letters, digits, _ and $, e.g. \"unlockAchievement\"");
    if (!d->doc || !*d->doc)
        return refuse(*p, "add_function",
                      "'" + name +
                          "' has no doc: say what it does, its arguments and its result; it goes "
                          "into types/factoria.d.ts, which is what AIs read");
    if (!d->handler) return refuse(*p, "add_function", "'" + name + "' has no handler");
    if (std::any_of(p->functions.begin(), p->functions.end(),
                    [&](const ScriptPlugin::Function& f) { return f.name == name; }))
        return refuse(*p, "add_function", "'" + name + "' is registered twice");
    p->functions.push_back({name, d->doc, [handler = d->handler, user = d->user](const Json& args) {
                                return invoke(handler, user, args);
                            }});
    return 0;
}

int add_backend(const FaPluginApi* api, const FaBackendDesc* d) {
    Loaded* p = of(api);
    if (!p || !d) return 1;
    const std::string name = d->name ? d->name : "";
    if (!p->initializing)
        return refuse(*p, "add_backend", "'" + name + "': register the backend inside fa_plugin_init only");
    if (p->backend)
        return refuse(*p, "add_backend",
                      "'" + name + "': this plugin already registered the backend '" + p->backend->name +
                          "'; a plugin has one backend (make another plugin for another store)");
    if (!is_snake(name))
        return refuse(*p, "add_backend",
                      "'" + name +
                          "' is not a backend name: use lower-case letters, digits and underscores, "
                          "e.g. \"steam\" (the \"ids\" of the catalog in factoria.json are keyed by it)");
    if (!d->request)
        return refuse(*p, "add_backend",
                      "'" + name +
                          "' has no request handler: it receives every platform request "
                          "(\"achievements.unlock\", \"purchases.buy\", ...; docs/PLATFORM.md lists them)");
    const std::string services = d->services ? d->services : "";
    std::vector<std::string> all = platform_services_all();
    all.push_back("lobbies");  // version 7: not a service of platform.*, the lobby client's
    const std::string example = "e.g. \"services\": \"[\\\"achievements\\\",\\\"stats\\\"]\" (all of them: " +
                                join(all, ", ") + ")";
    if (services.empty())
        return refuse(*p, "add_backend",
                      "'" + name + "' has no services: pass a JSON array of the ones it offers, " + example);
    auto parsed = parse_json(services, name + " services");
    if (!parsed.ok() || !parsed->is_array())
        return refuse(*p, "add_backend",
                      "the services of '" + name + "' are not a JSON array of strings (" +
                          (parsed.ok() ? std::string("got ") + parsed->type_name() : parsed.error().message) + "), " +
                          example);
    std::vector<std::string> offered;
    for (const Json& item : parsed.value()) {
        const std::string service = item.is_string() ? item.get<std::string>() : "";
        if (service == "http")
            return refuse(*p, "add_backend",
                          "'" + name +
                              "' lists 'http', which a plugin cannot offer: the engine serves http.fetch itself "
                              "with the system's HTTP client (docs/NETWORKING.md)");
        if (std::find(all.begin(), all.end(), service) == all.end())
            return refuse(*p, "add_backend",
                          "'" + name + "' lists " + (item.is_string() ? "'" + service + "'" : item.dump()) +
                              ", which is not a platform service. " + did_you_mean(service, all));
        if (std::find(offered.begin(), offered.end(), service) == offered.end()) offered.push_back(service);
    }
    if (offered.empty())
        return refuse(*p, "add_backend", "'" + name + "' offers no service: list at least one, " + example);
    PluginBackendSpec spec;
    spec.api = &p->api;
    spec.plugin = p->name;
    spec.name = name;
    spec.services = std::move(offered);
    spec.request = d->request;
    spec.frame = d->frame;
    spec.user = d->user;
    p->backend = std::move(spec);
    return 0;
}

int add_text_input(const FaPluginApi* api, FaTextInputHandler handler, void* user) {
    Loaded* p = of(api);
    if (!p) return 1;
    if (!p->initializing)
        return refuse(*p, "add_text_input", "register the text input handler inside fa_plugin_init only");
    if (!handler)
        return refuse(*p, "add_text_input",
                      "no handler: it receives a FaTextInput each time a TextField takes or loses the focus "
                      "with a gamepad, and returns 1 when the platform shows its own keyboard");
    if (p->textInput)
        return refuse(*p, "add_text_input", "this plugin already registered a text input handler (one per plugin)");
    p->textInput = handler;
    p->textInputUser = user;
    return 0;
}

void set_device_fact(const FaPluginApi* api, const char* name, int value) {
    Loaded* p = of(api);
    if (!p) return;
    if (name && std::string_view(name) == "steamDeck") {
        p->steamDeck = value != 0 ? 1 : 0;
        return;
    }
    refuse(*p, "set_device_fact",
           std::string("unknown fact '") + (name ? name : "") + "'; the only one is \"steamDeck\"");
}

int set_command_capabilities(const FaPluginApi* api, const char* command, const char* capabilities_json) {
    Loaded* p = of(api);
    if (!p) return 1;
    const std::string name = command ? command : "";
    if (!p->initializing)
        return refuse(*p, "set_command_capabilities",
                      "'" + name + "': declare capabilities inside fa_plugin_init only");
    auto it =
        std::find_if(p->commands.begin(), p->commands.end(), [&](const Command& c) { return c.info.name == name; });
    if (it == p->commands.end()) {
        std::vector<std::string> added;
        for (const Command& c : p->commands) added.push_back(c.info.name);
        return refuse(*p, "set_command_capabilities",
                      "'" + name + "' is not a command of this plugin: call add_command first. " +
                          did_you_mean(name, added));
    }
    auto json = parse_json(capabilities_json ? capabilities_json : "", name + " capabilities");
    if (!json.ok())
        return refuse(*p, "set_command_capabilities",
                      "the capabilities of '" + name + "' are not JSON: " + json.error().message +
                          ". Example: [\"read\",\"network\"]");
    auto set = CapabilitySet::parse_declaration(*json, "/capabilities");
    if (!set.ok())
        return refuse(*p, "set_command_capabilities",
                      "'" + name + "': " + set.error().message + " " + set.error().hint);
    it->info.capabilities = *set;
    it->info.capabilitiesDeclared = true;
    it->info.readOnly = set->without(Capability::Read).empty();
    return 0;
}

void submit_text(const FaPluginApi* api, const char* text) {
    if (!of(api)) return;
    std::lock_guard<std::mutex> lock(g_submittedMutex);
    submitted().push_back(text ? text : "");
}

void reply(FaCall* call, const char* json) {
    if (!call || call->answered) return;  // the first answer counts
    call->answered = true;
    auto parsed = parse_json(json ? json : "null", "plugin result");
    if (!parsed.ok()) {
        call->failed = true;
        call->error = "the plugin answered with text that is not JSON (" + parsed.error().message + ")";
        call->hint =
            "reply() takes JSON text: a number \"3\", a string \"\\\"text\\\"\" (with its quotes), an object \"{...}\"";
        return;
    }
    call->result = std::move(parsed.value());
}

void fail(FaCall* call, const char* message, const char* hint) {
    if (!call || call->answered) return;
    call->answered = true;
    call->failed = true;
    call->error = message && *message ? message : "the plugin reported a failure without a message";
    call->hint = hint ? hint : "";
}

void plugin_log(const FaPluginApi* api, int level, const char* message) {
    const Loaded* p = of(api);
    const LogLevel l = level <= 0   ? LogLevel::Debug
                       : level == 1 ? LogLevel::Info
                       : level == 2 ? LogLevel::Warn
                                    : LogLevel::Error;
    log(l, p ? p->name : std::string("plugin"), message ? message : "");
}

void* native_handle(const char* name) {
#if defined(__ANDROID__)
    if (name && std::string_view(name) == "android.activity")
        return const_cast<void*>(sapp_android_get_native_activity());
#else
    (void)name;
#endif
    return nullptr;
}

#if defined(_WIN32)
// The plugin's own folder joins the process's user DLL directories, once per folder (as the vendor SDKs' folders do,
// render_upscale_vendor.cpp): a plugin that later loads its SDK by a bare name (LoadLibrary("sdk.dll")) finds it next to
// itself, where the template's CMake copies it, instead of failing now that the current folder and PATH are not searched
// (fa/core/dll_search.h). The cookie AddDllDirectory returns is dropped: a plugin is never unloaded (see Loaded), so
// the folder stays listed for the life of the process, as it must.
void add_plugin_dll_directory(const stdfs::path& folder) {
    static std::mutex mutex;
    static std::set<std::wstring> added;
    static std::set<std::wstring> warned;  // folders Windows refused: reported once, still tried again (not in `added`)
    if (folder.empty()) return;
    // Windows paths are not case-sensitive: the key is the folder in lower case.
    std::wstring key = folder.native();
    std::transform(key.begin(), key.end(), key.begin(), [](wchar_t c) { return wchar_t(::towlower(c)); });
    std::lock_guard<std::mutex> lock(mutex);
    if (added.count(key)) return;
    // The key is remembered as added only once Windows took the folder: a refusal is tried again by the next plugin load from
    // that folder (it may work then), but reported only the first time, so a failing folder does not warn on every load.
    if (AddDllDirectory(folder.c_str())) {
        added.insert(std::move(key));
    } else {
        const DWORD code = GetLastError();  // before anything that allocates can change it
        if (!warned.insert(std::move(key)).second) return;
        FA_WARN(
            "plugin",
            "could not add {} to the DLL search list (Windows error {}): a library the plugin loads later by a bare "
            "name may not be found there; load it by its full path",
            fs::path_to_utf8(folder), std::to_string(code));
    }
}
#endif

// Opens the library (or takes the static entry point) and runs the entry point. Returns false when the library could
// not be opened, which is not cached: the next engine tries again (a plugin built in the meantime).
bool load(Loaded& p, FaPluginInitFn init, std::string& error) {
    if (!init) {
#if defined(_WIN32)
        // The libraries the plugin imports are found next to it (its SDK's DLLs), then in the game's folder, the folders
        // added with AddDllDirectory and System32; never in the current folder or on PATH (fa/core/dll_search.h).
        // LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR needs a full path with backslashes (a '/' fails with error 87).
        std::error_code ec;
        stdfs::path file = fs::path_from_utf8(p.library);
        if (file.is_relative()) {
            stdfs::path full = stdfs::absolute(file, ec);
            if (!ec) file = std::move(full);
        }
        file.make_preferred();
        constexpr DWORD kFlags = LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS;
        HMODULE h = LoadLibraryExW(file.c_str(), nullptr, kFlags);
        if (!h) {
            const DWORD code = GetLastError();  // before the message below allocates
            error = "cannot load " + p.library + ": " + std::system_category().message(int(code)) +
                    ". It must be a 64-bit DLL, and the DLLs it needs must be next to it";
            return false;
        }
        add_plugin_dll_directory(file.parent_path());
        init = reinterpret_cast<FaPluginInitFn>(reinterpret_cast<void*>(GetProcAddress(h, "fa_plugin_init")));
#elif defined(__EMSCRIPTEN__)
        // A browser cannot load a native library at run time: there is no dlopen for a plugin's .so or .dll.
        error = "cannot load " + p.library +
                ": native plugins do not run in a web export (WebAssembly cannot load native "
                "libraries). Move the plugin's work to a script, or call a web API from a script; platform services "
                "use the "
                "fake backend or none on the web";
        return false;
#else
        void* h = dlopen(p.library.c_str(), RTLD_NOW | RTLD_LOCAL);
        if (!h) {
            const char* why = dlerror();
            error =
                "cannot load " + p.library + ": " + (why ? why : "unknown error") +
                ". It must be built for this OS and CPU, and the libraries it needs must be found (an rpath of $ORIGIN "
                "on Linux, @loader_path on macOS)";
            return false;
        }
        init = reinterpret_cast<FaPluginInitFn>(dlsym(h, "fa_plugin_init"));
#endif
        if (!init) {
            p.error = p.library + " has no fa_plugin_init entry point. Define it with FA_PLUGIN_INIT(" + p.name +
                      ") from fa_plugin.h, which exports it with C linkage";
            return true;
        }
    }
    p.api = FaPluginApi{FA_PLUGIN_API_VERSION,
                        p.name.c_str(),
                        runtime_platform(),
                        &p,
                        add_command,
                        add_function,
                        reply,
                        fail,
                        plugin_log,
                        native_handle,
                        add_backend,
                        plugin_resolve,
                        plugin_reject,
                        plugin_emit,
                        add_text_input,
                        submit_text,
                        set_device_fact,
                        set_command_capabilities,
                        read_project_json,
                        is_exported_game,
                        request_quit};
    p.initializing = true;
    const int rc = init(&p.api);
    p.initializing = false;
    if (rc != 0) {
        p.error = "its fa_plugin_init returned " + std::to_string(rc) + " (the plugin's log lines above say why)";
        p.commands.clear();
        p.functions.clear();
        p.backend.reset();
        p.textInput = nullptr;
        p.steamDeck = -1;
    }
    return true;
}

}  // namespace

Result<std::string> plugin_folder(const std::string& projectDir, const PluginSettings& plugin) {
    const std::string where = std::string(kProjectFileName) + "#/plugins/" + plugin.name + "/path";
    std::string out;
    for (std::size_t i = 0; i < plugin.path.size();) {
        if (plugin.path.compare(i, 2, "${") != 0) {
            out += plugin.path[i++];
            continue;
        }
        const std::size_t end = plugin.path.find('}', i + 2);
        if (end == std::string::npos)
            return make_error(where + ": '" + plugin.path + "' has a '${' without its '}'",
                              "Write an environment variable as ${NAME}, e.g. \"${MY_SDK_PLUGINS}/" + plugin.name +
                                  "\".");
        const std::string var = plugin.path.substr(i + 2, end - i - 2);
        const char* value = var.empty() ? nullptr : std::getenv(var.c_str());
        if (!value || !*value)
            return make_error(where + ": the environment variable " + var + " in '" + plugin.path + "' is not set",
                              "Set " + var +
                                  " to the folder that holds the plugin before starting factoria (it keeps a private "
                                  "SDK outside the repository), or write the folder itself in \"path\".");
        out += value;
        i = end + 1;
    }
    stdfs::path p = fs::path_from_utf8(out);
    if (p.is_relative() && !projectDir.empty()) p = fs::path_from_utf8(projectDir) / p;
    return fs::path_to_utf8(p.lexically_normal());
}

std::string plugin_library(const std::string& name, const std::string& platform) {
    if (platform == "windows") return "windows/" + name + ".dll";
    if (platform == "macos") return "macos/lib" + name + ".dylib";
    if (platform == "linux") return "linux/lib" + name + ".so";
    if (platform == "ios") return "ios/iphoneos/lib" + name + ".a";
    return "android";
}

Result<std::string> plugin_build(const std::string& projectDir, const PluginSettings& plugin,
                                 const std::string& platform) {
    auto folder = plugin_folder(projectDir, plugin);
    if (!folder.ok()) return folder.error();
    const stdfs::path dir = fs::path_from_utf8(folder.value()) / platform;
    const std::string where = std::string(kProjectFileName) + "#/plugins/" + plugin.name + ": ";
    const std::string notFor =
        "or, when it is not made for " + platform + ", list the platforms it is made for in \"platforms\"";
    std::error_code ec;
    std::vector<std::string> missing;
    if (platform == "android") {
        bool found =
            stdfs::is_regular_file(dir / "build.gradle", ec) || stdfs::is_regular_file(dir / "build.gradle.kts", ec);
        for (stdfs::directory_iterator it(dir, ec), end; !found && !ec && it != end; it.increment(ec))
            found = it->path().extension() == ".aar" || it->path().extension() == ".jar";
        if (!found)
            return make_error(
                where + fs::path_to_utf8(dir) + " has no Android build: no build.gradle(.kts), .aar or .jar",
                "Put a Gradle library module there (the one `factoria call project.new_plugin` writes builds "
                "lib" +
                    plugin.name + ".so into src/main/jniLibs/<abi>/), or the plugin's .aar files; " + notFor + ".");
    } else if (platform == "ios") {
        for (const char* sdk : {"iphoneos", "iphonesimulator"})
            if (!stdfs::is_regular_file(dir / sdk / ("lib" + plugin.name + ".a"), ec))
                missing.push_back(std::string("ios/") + sdk + "/lib" + plugin.name + ".a");
    } else if (!stdfs::is_regular_file(fs::path_from_utf8(folder.value()) / plugin_library(plugin.name, platform),
                                       ec)) {
        missing.push_back(plugin_library(plugin.name, platform));
    }
    if (!missing.empty()) {
        return make_error(where + "the " + platform + " build is missing: " + join(missing, ", ") + " not found in " +
                              folder.value(),
                          "Build the plugin for " + platform +
                              " into its folder (its CMakeLists.txt copies the build there, "
                              "docs/EXTENDING.md \"Native plugins\"), " +
                              notFor + ".");
    }
    return fs::path_to_utf8(dir);
}

// A path written in factoria.json that is not part of what was downloaded with the project: absolute, with a ${NAME} part,
// or climbing out of the project folder (the same rule as the trust record's "outsideProject").
static bool plugin_path_outside(const std::string& written) {
    if (written.find("${") != std::string::npos) return true;
    const stdfs::path p = fs::path_from_utf8(written);
    if (p.is_absolute() || p.has_root_name() || p.has_root_directory()) return true;
    const stdfs::path norm = p.lexically_normal();
    return !norm.empty() && *norm.begin() == "..";
}

// The problem of a plugin that is not opened because its project is not trusted: names its library file, says when the
// library is outside the project, and how to trust. Nothing of the plugin has been opened or called.
static std::string untrusted_plugin_problem(const std::string& projectDir, const PluginSettings& ps,
                                            const std::string& platform) {
    std::string file;
    if (auto folder = plugin_folder(projectDir, ps); folder.ok())
        file = folder.value() + "/" + plugin_library(ps.name, platform);
    else
        file = ps.path + "/" + plugin_library(ps.name, platform);  // a ${NAME} that is not set here: as written
    std::string out = "this project is not trusted to run native code, and the plugin's library " + file +
                      " would run with your rights, so it was not opened and none of its code ran";
    if (plugin_path_outside(ps.path))
        out += ". Its path in factoria.json (\"" + ps.path +
               "\") is outside the project (absolute, a ${NAME} variable or going up with ..): it is not part of what "
               "came with the project, so look at who put it there";
    out +=
        ". Once you have read what the project runs, trust it: run `factoria trust \"" + projectDir +
        "\"` in a terminal, or open the project in the editor and answer its trust dialog (File > Project Trust...). "
        "Without the plugin the game runs, and a script that calls plugins." +
        ps.name + " is told this";
    return out;
}

PluginInstall install_plugins(const ProjectSettings& project, const std::string& projectDir,
                              const std::string& libraryDir, CommandRegistry& commands, ScriptSystem& scripts,
                              const PluginGate& gate) {
    PluginInstall result;
    std::vector<ScriptPlugin> forScripts;
    const std::string platform = runtime_platform();
    {  // what read_project_json and is_exported_game answer from now on (ABI version 6)
        std::lock_guard<std::mutex> lock(g_gameMutex);
        g_gameSettings = project.raw;
        g_gameExported = gate.exportedGame;
    }
    // Asked once, and only when a plugin of this platform is there to load. Before the lock: the answer can hash the
    // whole project, and g_mutex also guards the plugin text a running engine flushes every frame.
    bool trust = false;
    for (const PluginSettings& ps : project.plugins) {
        const std::vector<std::string> platforms = project.plugin_platforms(ps);
        if (std::find(platforms.begin(), platforms.end(), platform) != platforms.end()) {
            trust = gate.trusted && gate.trusted();
            break;
        }
    }
    std::lock_guard<std::mutex> lock(g_mutex);
    for (const PluginSettings& ps : project.plugins) {
        // An exported game that a plugin ended: the plugins after it are not initialised (a second store plugin would
        // start its SDK in a process that is about to quit).
        if (result.quit) break;
        const std::vector<std::string> platforms = project.plugin_platforms(ps);
        if (std::find(platforms.begin(), platforms.end(), platform) == platforms.end())
            continue;  // plugins.<name> undefined

        // Whether the project may run its own code: before anything of the plugin is looked up, opened or called (a static
        // plugin and one that an earlier engine of this process loaded included: an untrusted project never gets them).
        if (!trust) {
            result.heldBackForTrust = true;
            const std::string reason = untrusted_plugin_problem(projectDir, ps, platform);
            const std::string message = "plugin '" + ps.name + "' is not loaded: " + reason;
            FA_WARN("plugin", "{}", message);
            result.problems.push_back(message);
            result.failed.push_back(ps.name);
            forScripts.push_back({ps.name, reason, {}});
            continue;
        }

        // Where its library is.
        std::string library, error;
        const auto st = statics().find(ps.name);
        const FaPluginInitFn staticInit = st != statics().end() ? st->second : nullptr;
        if (staticInit) {
            library = "(linked into the program)";
        } else if (platform == "android") {
            library = "lib" + ps.name + ".so";  // in the APK: the system linker finds it by name
        } else if (platform == "ios") {
            error = "it is not linked into the app (an iOS plugin is a static library that `factoria export --platform "
                    "ios` "
                    "links into the Xcode project: export the game again)";
        } else {
            const std::string file = fs::path_to_utf8(fs::path_from_utf8(plugin_library(ps.name, platform)).filename());
            std::error_code ec;
            if (libraryDir.empty()) {
                auto dir = plugin_build(projectDir, ps, platform);
                if (dir.ok())
                    library = dir.value() + "/" + file;
                else
                    error = dir.error().message + " " + dir.error().hint;
            } else if (library = libraryDir + "/" + file; !stdfs::is_regular_file(fs::path_from_utf8(library), ec)) {
                error = library +
                        " not found next to the game: export it again (`factoria export` copies the plugin's " +
                        platform + " build there)";
            }
        }

        // Load it once per process.
        Loaded* p = nullptr;
        if (error.empty()) {
            const std::string key = ps.name + "\n" + library;
            if (auto it = loaded().find(key); it != loaded().end()) {
                p = it->second.get();
            } else {
                auto fresh = std::make_unique<Loaded>();
                fresh->name = ps.name;
                fresh->library = library;
                // The file the trust check hashed must be the file that is opened: asked right before the dlopen.
                std::string changed;
                if (!staticInit && platform != "android" && gate.libraryUnchanged &&
                    !gate.libraryUnchanged(library, changed))
                    error = changed.empty() ? library + " is not the file the trust check read" : changed;
                else if (load(*fresh, staticInit, error))
                    p = loaded().emplace(key, std::move(fresh)).first->second.get();
            }
            if (p) error = p->error;
        }
        if (p && p->quit) {  // also from a plugin whose entry point then failed
            if (gate.exportedGame) {
                if (!result.quit) result.quit = p->quit;
            } else {
                FA_INFO("plugin", "{} asked to end the game (exit code {}{}), which only an exported game obeys",
                        ps.name, p->quit->exitCode, p->quit->message.empty() ? "" : ": " + p->quit->message);
            }
        }
        if (!error.empty()) {
            const std::string message = "plugin '" + ps.name + "' is not loaded: " + error;
            FA_WARN("plugin", "{}", message);
            result.problems.push_back(message);
            result.failed.push_back(ps.name);
            forScripts.push_back({ps.name, error, {}});
            continue;
        }

        for (const Command& c : p->commands) commands.add(c.info, c.call);
        forScripts.push_back({ps.name, "", p->functions});
        if (p->backend) {
            PluginBackendSpec spec = *p->backend;
            result.backends.push_back(
                {ps.name, spec.name, spec.services, [spec] { return make_plugin_backend(spec); }});
        }
        if (p->textInput) result.textInputs.push_back({ps.name, p->textInput, p->textInputUser});
        if (p->steamDeck >= 0) result.steamDeck = std::max(result.steamDeck, p->steamDeck);
        FA_DEBUG("plugin", "{}: {} command(s), {} function(s){}{} from {}", ps.name, p->commands.size(),
                 p->functions.size(), p->backend ? ", platform backend '" + p->backend->name + "'" : std::string(),
                 p->textInput ? ", text input handler" : "", library);
    }
    scripts.set_plugins(std::move(forScripts));
    return result;
}

void plugin_game_ended() {
    std::lock_guard<std::mutex> lock(g_gameMutex);
    g_gameSettings.reset();
    g_gameExported = false;
}

std::vector<std::string> plugin_take_submitted_text() {
    std::lock_guard<std::mutex> lock(g_submittedMutex);
    std::vector<std::string> out;
    out.swap(submitted());
    return out;
}

}  // namespace fa

extern "C" void fa_register_static_plugin(const char* name, FaPluginInitFn init) {
    if (!name || !*name || !init) return;
    std::lock_guard<std::mutex> lock(fa::g_mutex);
    fa::statics()[name] = init;
}
