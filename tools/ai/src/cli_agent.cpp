#include "fa/ai/cli_agent.h"
#include "fa/ai/hooks.h"
#include "fa/ai/extension_plan.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <map>
#include <thread>
#include <ctime>
#include <filesystem>
#include <iterator>
#include <fstream>
#include <random>
#include <string_view>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "ai_env.h"
#include "util.h"

namespace fa::ai {

using namespace util;
namespace fsys = std::filesystem;

namespace {
#ifdef _WIN32
constexpr char kPathListSep = ';';
#else
constexpr char kPathListSep = ':';
#endif

// A host path as UTF-8 text for a command line or a config file, in the host's own form (backslashes on Windows).
std::string host_utf8(const fsys::path& p) {
    std::string s = fs::path_to_utf8(p);
#ifdef _WIN32
    std::replace(s.begin(), s.end(), '/', '\\');
#endif
    return s;
}

// A tag no other run has, in this process or another one started at the same time (the editor and a `factoria mcp`).
std::string run_file_tag() {
    static std::atomic<unsigned> counter{0};
    static const unsigned salt = [] {
        std::random_device rd;
        return static_cast<unsigned>(rd() & 0xFFFFFFu);
    }();
    const auto stamp = std::chrono::steady_clock::now().time_since_epoch().count();
    return std::to_string(stamp % 1000000000000LL) + "-" + std::to_string(salt) + "-" + std::to_string(counter++);
}

// Files of runs that ended without deleting them (a crash, or a file another program held open on Windows): an MCP config
// carries the endpoint token and the tool servers' keys, so it does not stay. Only files a day old and older go, and only
// the first kMaxSweptEntries entries of the folder are looked at (a count, never a time).
constexpr std::size_t kMaxSweptEntries = 4096;
constexpr auto kStaleRunFileAge = std::chrono::hours(24);
// Every file and folder a run writes in .factoria/ai starts with this, and the sweep looks at nothing else (but the names
// 0.19.0 used, legacy_run_file).
constexpr const char* kRunFilePrefix = "fa-run-";
// The prefix fs::make_temp_dir gets for the folder that holds the run files when the project refuses an owner-only write.
constexpr const char* kTempRunDirPrefix = "factoria-run_";

// The run files of FactorIA 0.19.0, which had no prefix yet: mcp-<provider>-<stamp>-<n>.json (the MCP config with the
// tool servers' keys), settings-<provider>-<stamp>-<n>.json (hook commands) and the folder ext-skills-<provider>-<stamp>-<n>.
// Matched whole (a provider name, then two numbers), so a user's settings.json or mcp-notes.json never is.
// LEGACY: remove this (and its test) in 0.22 or later, when no project keeps files of 0.19.0.
bool legacy_run_file(const std::string& name) {
    std::string_view rest = name;
    auto take = [&rest](std::string_view prefix) {
        if (rest.substr(0, prefix.size()) != prefix) return false;
        rest.remove_prefix(prefix.size());
        return true;
    };
    auto take_suffix = [&rest](std::string_view suffix) {
        if (rest.size() < suffix.size() || rest.substr(rest.size() - suffix.size()) != suffix) return false;
        rest.remove_suffix(suffix.size());
        return true;
    };
    if (take("mcp-") || take("settings-")) {
        if (!take_suffix(".json")) return false;
    } else if (!take("ext-skills-")) {
        return false;
    }
    auto take_number = [&rest] {  // "-<digits>" at the end
        std::size_t k = rest.size();
        while (k > 0 && rest[k - 1] >= '0' && rest[k - 1] <= '9') --k;
        if (k == rest.size() || k == 0 || rest[k - 1] != '-') return false;
        rest = rest.substr(0, k - 1);
        return true;
    };
    const bool first = take_number();  // two calls, each takes one number
    return first && take_number() && !rest.empty();
}

// True when something inside the folder `dir` was written within the stale age: a run still using its folder (it writes its
// MCP config and settings there as it goes) must not lose it just because the folder itself, whose time only changes when an
// entry is added or removed, is old. Only the first kMaxSweptEntries entries are looked at (a count, never a time).
bool has_recent_content(const fsys::path& dir, fsys::file_time_type now) {
    std::error_code ec;
    fsys::recursive_directory_iterator it(dir, ec), end;
    if (ec) return false;
    for (std::size_t seen = 0; it != end && seen < kMaxSweptEntries; it.increment(ec), ++seen) {
        if (ec) break;
        std::error_code tec;
        const auto when = it->last_write_time(tec);
        if (!tec && now - when <= kStaleRunFileAge) return true;
    }
    return false;
}

// Entries of `dir` (the first kMaxSweptEntries) that `wanted` accepts and that are a day old, deleted. A folder is spared
// while anything inside it is younger than a day (has_recent_content): that is the rule for "a run may still be using it".
template <class Wanted>
void sweep_stale_in(const fsys::path& dir, Wanted wanted) {
    std::error_code ec;
    fsys::directory_iterator it(dir, ec), end;
    if (ec) return;
    const auto now = fsys::file_time_type::clock::now();
    std::vector<fsys::path> stale;
    for (std::size_t seen = 0; it != end && seen < kMaxSweptEntries; it.increment(ec), ++seen) {
        if (ec) break;
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (!wanted(name, it->path())) continue;
        std::error_code tec;
        const auto when = it->last_write_time(tec);
        if (tec || now - when <= kStaleRunFileAge) continue;
        std::error_code sec;
        if (fsys::symlink_status(it->path(), sec).type() == fsys::file_type::directory &&
            has_recent_content(it->path(), now))
            continue;
        stale.push_back(it->path());
    }
    for (const fsys::path& p : stale) {
        std::error_code rec;
        fs::remove_tree(p, rec);  // one held open stays for a later sweep
    }
}

void sweep_stale_run_files(const fsys::path& aiDir) {
    // (sweep_stale_temp_run_dirs is declared in cli_agent.h)
    // only what a run wrote: fa-run-mcp-*, fa-run-settings-*, ..., and 0.19.0's names
    sweep_stale_in(aiDir, [](const std::string& name, const fsys::path&) {
        return name.rfind(kRunFilePrefix, 0) == 0 || legacy_run_file(name);
    });
    // and the private folders a run made in the temporary folder when the project refused the owner-only write
    const auto tmpBase = fs::temp_base();  // where fs::make_temp_dir makes them
    if (!tmpBase.ok()) return;
    sweep_stale_temp_run_dirs(*tmpBase);
}
}  // namespace

void sweep_stale_temp_run_dirs(const std::filesystem::path& tmpBase) {
    // a real folder only: a link of that name is left alone
    sweep_stale_in(tmpBase, [](const std::string& name, const fsys::path& p) {
        if (name.rfind(kTempRunDirPrefix, 0) != 0) return false;
        std::error_code sec;
        return fsys::symlink_status(p, sec).type() == fsys::file_type::directory;
    });
}

std::string find_cli(const std::string& command, const EnvLookup& env) {
    if (std::string onPath = which(command); !onPath.empty() || command.find_first_of("/\\") != std::string::npos) {
        return onPath;
    }
#ifdef _WIN32
    const std::string home = env("USERPROFILE");
#else
    const std::string home = env("HOME");
#endif
    std::vector<fsys::path> dirs;
    if (!home.empty()) {
        const fsys::path h = home;
        for (const char* d :
             {".local/bin", ".claude/local", ".npm-global/bin", ".bun/bin", ".volta/bin", ".yarn/bin"}) {
            dirs.push_back(h / d);
        }
        std::error_code ec;  // nvm: every installed node version, newest name last
        std::vector<fsys::path> nvm;
        for (const auto& e : fsys::directory_iterator(h / ".nvm/versions/node", ec)) nvm.push_back(e.path() / "bin");
        std::sort(nvm.rbegin(), nvm.rend());
        dirs.insert(dirs.end(), nvm.begin(), nvm.end());
    }
#ifdef _WIN32
    if (const std::string appData = env("APPDATA"); !appData.empty()) dirs.push_back(fsys::path(appData) / "npm");
#else
    for (const char* d : {"/opt/homebrew/bin", "/usr/local/bin"}) dirs.push_back(d);
#endif
    for (const fsys::path& d : dirs) {
#ifdef _WIN32
        for (const char* ext : {".exe", ".cmd", ".bat", ""}) {
            const fsys::path p = d / (command + ext);
            std::error_code ec;
            if (fsys::is_regular_file(p, ec)) return p.string();
        }
#else
        const std::string p = which((d / command).string());
        if (!p.empty()) return p;
#endif
    }
    return {};
}

std::string cli_install_hint(const ProviderConfig& cfg) {
    switch (cfg.kind) {
        case ProviderKind::ClaudeCode:
            return "Install Claude Code: npm i -g @anthropic-ai/claude-code, then run `claude` once to log in.";
        case ProviderKind::Codex:
            return "Install Codex: npm i -g @openai/codex, then run `codex` once (or `codex login`) to sign in with "
                   "ChatGPT.";
        default:
            return "Install the CLI '" + cfg.command + "' and make sure it is on PATH (see \"command\" for provider '" +
                   cfg.name + "' in ~/.factoria/ai.json).";
    }
}

bool looks_like_auth_failure(std::string_view text) {
    std::string t = lower(std::string(text));
    for (const char* p :
         {"not logged in", "please run /login", "run `claude` to log in", "invalid api key", "authentication_error",
          "authentication failed", "not authenticated", "please log in", "please login", "codex login",
          "401 unauthorized", "unauthorized", "log in to continue", "sign in", "token expired", "credentials"}) {
        if (t.find(p) != std::string::npos) return true;
    }
    return false;
}

Result<ProcessOptions> cli_process_options(const ProviderConfig& cfg) {
    std::string command = cfg.command.empty() ? default_cli_command(cfg.kind) : cfg.command;
    if (command.empty()) {
        return make_error("CLI provider '" + cfg.name + "' has no \"command\"",
                          "Set \"command\" and \"argv\" for it in ~/.factoria/ai.json.");
    }
    std::string exe = find_cli(command);
    if (exe.empty()) {
        return make_error("'" + command + "' was not found in PATH (provider '" + cfg.name + "')",
                          cli_install_hint(cfg));
    }
    ProcessOptions po;
    po.env = cfg.env;
    po.unsetEnv = cfg.unsetEnv;
    po.inheritEnv =
        provider_inherit_env(cfg);  // not the whole environment: no other provider's key, no signing password
    // A `factoria` this agent runs from its shell (`factoria call ai.settings.set ...`) is the agent's call, not the user's:
    // it reads this variable (CommandCallerFloor). A value the user already put in the environment stays (it can only be a
    // stricter or equal one: the CLI maps any value to Agent or Mcp), and so does one in the provider's own "env".
    if (!po.env.contains(kCallerEnvVar) && !command_caller_from_env()) po.env[kCallerEnvVar] = "agent";
    if (which(command).empty() && !po.env.contains("PATH")) {
        // Found outside PATH: its folder goes first, so a script CLI (npm's `claude` is `#!/usr/bin/env node`) finds the
        // node installed next to it.
        const char* path = std::getenv("PATH");
        po.env["PATH"] = fsys::path(exe).parent_path().string() + kPathListSep + (path ? path : "");
    }
    po.argv = {std::move(exe)};
    return po;
}

std::map<std::string, std::string> cli_capability_env(const CliRunRequest& req,
                                                      const std::map<std::string, std::string>& providerEnv,
                                                      CapabilitySet calling) {
    CapabilitySet set = req.capabilities.intersect(calling);
    // A set the user's environment or the provider's "env" already holds is kept when it is narrower: the child never gets more.
    if (const auto fromEnv = command_capabilities_from_env()) set = set.intersect(*fromEnv);
    if (const auto it = providerEnv.find(kCapabilitiesEnvVar); it != providerEnv.end()) {
        if (const auto own = command_capabilities_from_env_value(it->second.c_str())) set = set.intersect(*own);
    }
    std::map<std::string, std::string> out;
    out[kCapabilitiesEnvVar] = capabilities_env_value(set);
    if (!req.role.empty()) out[kRoleEnvVar] = req.role;
    out[kAgentDepthEnvVar] = std::to_string(req.agentDepth);
    if (const auto it = providerEnv.find(kCallerEnvVar); it != providerEnv.end()) {
        out[kCallerEnvVar] = it->second;
    } else if (const char* fromProcess = std::getenv(kCallerEnvVar); fromProcess && *fromProcess) {
        out[kCallerEnvVar] = fromProcess;
    } else {
        out[kCallerEnvVar] = "agent";
    }
    return out;
}

std::vector<std::string> codex_factoria_env_args(const std::map<std::string, std::string>& factoriaEnv) {
    if (factoriaEnv.empty()) return {};
    std::string table = "{";
    for (const auto& [k, v] : factoriaEnv)
        table += (table.size() > 1 ? "," : "") + k + "=" + dump(Json(v));  // a JSON string is a TOML basic string
    return {"-c", "mcp_servers.factoria.env=" + table + "}"};
}

Json make_mcp_config(const std::string& projectDir, const std::string& factoriaCommand, const std::string& mcpUrl,
                     const std::vector<ResolvedToolServer>& servers,
                     const std::map<std::string, std::string>& factoriaEnv) {
    Json server =
        mcpUrl.empty()
            ? Json::object({{"command", factoriaCommand}, {"args", Json::array({"mcp", "--project", projectDir})}})
            : Json::object({{"type", "http"}, {"url", mcpUrl}});
    if (mcpUrl.empty() && !factoriaEnv.empty()) {
        Json env = Json::object();
        for (const auto& [k, v] : factoriaEnv) env[k] = v;
        server["env"] = std::move(env);
    }
    server["timeout"] = kMcpToolTimeoutMs;  // Claude Code: milliseconds a tool call may take at most
    Json all = Json::object({{"factoria", server}});
    for (const ResolvedToolServer& s : servers) {
        Json entry = Json::object();
        if (s.is_stdio()) {
            entry["command"] = s.command;
            if (!s.args.empty()) entry["args"] = s.args;
            if (!s.env.empty()) {
                Json env = Json::object();
                for (const auto& [k, v] : s.env) env[k] = v;
                entry["env"] = std::move(env);
            }
        } else {
            entry["type"] = "http";
            entry["url"] = s.url;
            if (!s.headers.empty()) {
                Json h = Json::object();
                for (const auto& [k, v] : s.headers) h[k] = v;
                entry["headers"] = std::move(h);
            }
        }
        entry["timeout"] = static_cast<long long>(s.timeoutSeconds * 1000);
        all[s.name] = std::move(entry);
    }
    return Json::object({{"mcpServers", std::move(all)}});
}

std::vector<std::string> codex_tool_server_args(const std::vector<ResolvedToolServer>& servers,
                                                std::map<std::string, std::string>& env) {
    std::vector<std::string> out;
    const auto toml = [](const std::string& s) { return dump(Json(s)); };  // a JSON string is a valid TOML basic string
    const auto toml_array = [&](const std::vector<std::string>& v) {
        std::string a = "[";
        for (std::size_t i = 0; i < v.size(); ++i) a += (i ? "," : "") + toml(v[i]);
        return a + "]";
    };
    const auto add = [&](const std::string& server, const std::string& key, const std::string& value) {
        out.push_back("-c");
        out.push_back("mcp_servers." + server + "." + key + "=" + value);
    };
    const auto env_var_part = [](const std::string& text) {
        std::string v;
        for (char c : text)
            v += std::isalnum(static_cast<unsigned char>(c))
                     ? static_cast<char>(std::toupper(static_cast<unsigned char>(c)))
                     : '_';
        return v;
    };
    for (const ResolvedToolServer& s : servers) {
        // Codex keys: a server name with '-' or '_' is a plain TOML key; the config has been checked to use [A-Za-z0-9_-] only.
        if (s.is_stdio()) {
            add(s.name, "command", toml(s.command));
            if (!s.args.empty()) add(s.name, "args", toml_array(s.args));
            std::vector<std::string> pass;
            std::string literal;
            for (const auto& [k, v] : s.env) {
                const bool special = k == "PATH" || k == "HOME" || k == "USERPROFILE" || k == "SHELL" || k == "TMPDIR";
                if (special)
                    literal += (literal.empty() ? "" : ",") + toml(k) + "=" + toml(v);
                else {
                    env[k] = v;  // the value never appears in Codex's argument list
                    pass.push_back(k);
                }
            }
            if (!pass.empty()) add(s.name, "env_vars", toml_array(pass));
            if (!literal.empty()) add(s.name, "env", "{" + literal + "}");
        } else {
            add(s.name, "url", toml(s.url));
            std::string headers;
            int index = 0;
            for (const auto& [k, v] : s.headers) {
                const std::string var = "FACTORIA_MCP_" + env_var_part(s.name) + "_H" + std::to_string(index++);
                env[var] = v;
                headers += (headers.empty() ? "" : ",") + toml(k) + "=" + toml(var);
            }
            if (!headers.empty()) add(s.name, "env_http_headers", "{" + headers + "}");
        }
        add(s.name, "tool_timeout_sec", std::to_string(static_cast<long long>(std::ceil(s.timeoutSeconds))));
        add(s.name, "startup_timeout_sec", "60");
    }
    return out;
}

std::vector<std::string> web_fetch_rules(const std::vector<std::string>& domains) {
    std::vector<std::string> rules;
    const auto add = [&rules](const std::string& host) {
        const std::string rule = "WebFetch(domain:" + host + ")";
        if (std::find(rules.begin(), rules.end(), rule) == rules.end()) rules.push_back(rule);
    };
    for (const std::string& host : domains) {
        if (host.empty()) continue;
        add(host);
        add(host.rfind("www.", 0) == 0 ? host.substr(4) : "www." + host);
    }
    return rules;
}

namespace {

bool argv_has(const std::vector<std::string>& argv, std::initializer_list<const char*> flags) {
    for (const std::string& a : argv) {
        for (const char* f : flags) {
            const std::size_t n = std::strlen(f);
            if (a == f || (a.size() > n && a.compare(0, n, f) == 0 && a[n] == '=')) return true;
        }
    }
    return false;
}

// Codex also takes the sandbox as a config override: `-c sandbox_mode="read-only"`.
bool argv_has_codex_sandbox_override(const std::vector<std::string>& argv) {
    return std::any_of(argv.begin(), argv.end(), [](const std::string& a) { return a.rfind("sandbox_mode=", 0) == 0; });
}

}  // namespace

void apply_permission_mode(ProviderKind kind, bool builtInArgv, const std::string& permissionMode, bool readOnly,
                           std::vector<std::string>& argv) {
    if (kind != ProviderKind::ClaudeCode && kind != ProviderKind::Codex) return;
    // The built-in argv always carries the mode (the default when none is set); a template of the user's only when the provider
    // names one, and a flag the template already has wins over both.
    std::string mode = permissionMode;
    if (mode.empty() && builtInArgv) mode = default_permission_mode(kind);
    if (mode.empty()) return;
    if (kind == ProviderKind::ClaudeCode) {
        if (argv_has(argv, {"--permission-mode", "--dangerously-skip-permissions"})) return;
        // A read-only role is never run with the modes that skip or loosen the checks (its edit tools are switched off too).
        if (readOnly && (mode == "bypassPermissions" || mode == "auto")) mode = "acceptEdits";
        argv.push_back("--permission-mode");
        argv.push_back(mode);
        return;
    }
    if (argv_has(argv, {"--sandbox", "-s", "--full-auto", "--dangerously-bypass-approvals-and-sandbox", "--yolo"}) ||
        argv_has_codex_sandbox_override(argv)) {
        return;
    }
    if (readOnly) mode = "read-only";
    if (mode == "default") return;  // no flag: Codex's own configuration decides
    const auto stdinMarker = std::find(argv.begin(), argv.end(), "-");
    argv.insert(stdinMarker, {"--sandbox", mode});
}

void apply_role_restrictions(ProviderKind kind, bool builtInArgv, const CliRunRequest& req,
                             std::vector<std::string>& argv) {
    if (kind == ProviderKind::ClaudeCode) {
        std::vector<std::string> disallowed = req.disallowedTools;
        const bool webOnly = req.webOnlyListed && !req.webDomains.empty();
        if (webOnly) disallowed.push_back("WebSearch");  // a search result is not one of the listed sites
        if (!disallowed.empty()) {
            // One comma-separated argument: the option is variadic and the prompt goes to standard input.
            std::string list;
            for (const auto& t : disallowed) list += (list.empty() ? "" : ",") + t;
            argv.push_back("--disallowedTools");
            argv.push_back(std::move(list));
        }
        // Claude Code asks before every MCP tool in -p mode; the user's tool servers are allowed whole (`mcp__<name>`).
        auto rules = web_fetch_rules(req.webDomains);
        for (const ResolvedToolServer& s : req.toolServers) rules.push_back("mcp__" + s.name);
        if (!rules.empty()) {
            std::string list;
            for (const auto& r : rules) list += (list.empty() ? "" : ",") + r;
            // Into the --allowedTools the argv already has (a second flag might replace the first instead of adding to it).
            auto at = std::find(argv.begin(), argv.end(), "--allowedTools");
            if (at != argv.end() && at + 1 != argv.end() && (at + 1)->rfind("--", 0) != 0) {
                *(at + 1) += "," + list;
            } else {
                argv.push_back("--allowedTools");
                argv.push_back(std::move(list));
            }
        }
    }
    if (kind == ProviderKind::Codex && req.readOnly && builtInArgv) {
        for (auto& a : argv) {
            // `factoria mcp --read-only`: the server offers and runs only commands that do not change the project.
            const std::string from = "[\"mcp\",\"--project\",";
            if (a.rfind("mcp_servers.factoria.args=", 0) == 0)
                a = fa::replace_all(std::move(a), from, "[\"mcp\",\"--read-only\",\"--project\",");
        }
        // apply_permission_mode normally put the read-only sandbox there already.
        if (!argv_has(argv, {"--sandbox", "-s"}) && !argv_has_codex_sandbox_override(argv)) {
            auto stdinMarker = std::find(argv.begin(), argv.end(), "-");
            argv.insert(stdinMarker, {"--sandbox", "read-only"});
        }
    }
}

std::vector<std::string> expand_cli_argv(const std::vector<std::string>& tmpl, const CliRunRequest& req,
                                         const std::string& mcpConfigPath, const std::string& factoriaCommand,
                                         const std::string& settingsPath, const std::vector<std::string>& pluginDirs) {
    const std::string projectJson = dump(Json(req.projectDir)), factoriaJson = dump(Json(factoriaCommand));
    // The last slot is {plugin_dirs}, set per folder below. Expanded in one pass (util::expand_placeholders): a prompt that
    // contains "{model}" or a path that contains "{prompt}" is passed as written.
    util::Placeholder subs[] = {{"{prompt}", req.prompt},        {"{model}", req.model},
                                {"{project}", req.projectDir},   {"{mcp_config}", mcpConfigPath},
                                {"{session}", req.sessionId},    {"{settings}", settingsPath},
                                {"{project_json}", projectJson}, {"{factoria_json}", factoriaJson},
                                {"{factoria}", factoriaCommand}, {"{plugin_dirs}", {}}};
    constexpr std::size_t kSubs = std::size(subs);
    const auto optional_slot = [](std::string_view key) {
        return key == "{model}" || key == "{mcp_config}" || key == "{session}" || key == "{settings}";
    };
    const auto is_bare_flag = [](const std::string& a) {
        return a.size() > 1 && a[0] == '-' && a.find('{') == std::string::npos && a.find('=') == std::string::npos;
    };
    std::vector<std::string> out;
    // Expands one element; false when an optional placeholder in it is empty (the element is dropped).
    const auto expand_one = [&](const std::string& el, std::string& result) {
        std::vector<bool> found;
        result = util::expand_placeholders(el, subs, kSubs, &found);
        for (std::size_t k = 0; k < kSubs; ++k)
            if (found[k] && subs[k].value.empty() && optional_slot(subs[k].key)) return false;
        return true;
    };
    for (const auto& el : tmpl) {
        if (el.find("{plugin_dirs}") != std::string::npos) {
            if (pluginDirs.empty()) {
                if (!out.empty() && is_bare_flag(out.back())) out.pop_back();
                continue;
            }
            const bool bare = el == "{plugin_dirs}";
            const std::string flag = bare && !out.empty() && is_bare_flag(out.back()) ? out.back() : std::string();
            for (std::size_t i = 0; i < pluginDirs.size(); ++i) {
                std::string one;
                if (bare) {
                    one = pluginDirs[i];  // a folder name is never expanded
                } else {
                    subs[kSubs - 1].value = pluginDirs[i];
                    expand_one(el, one);
                }
                if (i > 0 && !flag.empty()) out.push_back(flag);
                out.push_back(std::move(one));
            }
            subs[kSubs - 1].value = {};
            continue;
        }
        std::string s;
        if (!expand_one(el, s)) {
            if (!out.empty() && is_bare_flag(out.back())) out.pop_back();
            continue;
        }
        out.push_back(std::move(s));
    }
    return out;
}

std::vector<std::string> with_end_of_options(ProviderKind kind, std::vector<std::string> tmpl) {
    // Claude Code (commander) and Codex (clap) both end their options at "--" and take the prompt as their last
    // positional argument. A generic CLI may not ("sh -c '...' sh {prompt}" would get "--" as $1): left as written.
    if (kind != ProviderKind::ClaudeCode && kind != ProviderKind::Codex) return tmpl;
    const auto at = std::find(tmpl.begin(), tmpl.end(), "{prompt}");
    if (at == tmpl.end()) return tmpl;  // no prompt argument (stdin), or one inside a larger element ("--ask={prompt}")
    // The template ends the options itself. Only a "--" right before the prompt counts: one elsewhere may be a flag's value
    // ("--sep", "--").
    if (at != tmpl.begin() && *(at - 1) == "--") return tmpl;
    // The prompt is a positional argument unless it is the value of the flag before it. Claude Code's -p/--print takes no
    // value (the usual `claude -p {prompt}`); another flag right before it may take one, so the template stays as it is.
    if (at != tmpl.begin()) {
        const std::string& before = *(at - 1);
        const bool flag = before.size() > 1 && before[0] == '-';
        const bool valueless = kind == ProviderKind::ClaudeCode && (before == "-p" || before == "--print");
        if (flag && !valueless) return tmpl;
    }
    tmpl.erase(at);
    tmpl.push_back("--");
    tmpl.push_back("{prompt}");
    return tmpl;
}

void apply_extension_args(ProviderKind kind, bool templateHasPluginDirs, bool templateHasSettings,
                          const CliRunRequest& req, const std::vector<std::string>& pluginDirs,
                          const std::string& settingsPath, std::vector<std::string>& argv) {
    if (kind != ProviderKind::ClaudeCode) return;
    if (!templateHasPluginDirs) {
        for (const std::string& d : pluginDirs) {
            argv.push_back("--plugin-dir");
            argv.push_back(d);
        }
    }
    if (!templateHasSettings && !settingsPath.empty() &&
        std::find(argv.begin(), argv.end(), "--settings") == argv.end()) {
        argv.push_back("--settings");
        argv.push_back(settingsPath);
    }
    if ((req.userPluginsOff || req.projectSettingsOff) &&
        std::find(argv.begin(), argv.end(), "--setting-sources") == argv.end()) {
        // The sources Claude Code keeps: user (your ~/.claude) unless inheritUserPlugins is off; project and local (the
        // project's .claude) unless the project is not trusted. FactorIA's own --settings file is not a source.
        std::string sources;
        if (!req.userPluginsOff) sources += "user";
        if (!req.projectSettingsOff) sources += std::string(sources.empty() ? "" : ",") + "project,local";
        argv.push_back("--setting-sources");
        argv.push_back(sources);
    }
}

bool cli_supports_resume(const ProviderConfig& cfg) {
    const std::vector<std::string> tmpl = cfg.argv.empty() ? default_cli_argv(cfg.kind) : cfg.argv;
    return std::any_of(tmpl.begin(), tmpl.end(),
                       [](const std::string& a) { return a.find("{session}") != std::string::npos; });
}

bool argv_wants_stream_json_input(const std::vector<std::string>& argv) {
    for (std::size_t i = 0; i < argv.size(); ++i) {
        if (argv[i] == "--input-format" && i + 1 < argv.size() && argv[i + 1] == "stream-json") return true;
        if (argv[i] == "--input-format=stream-json") return true;
    }
    return false;
}

std::string make_stream_json_input(const std::string& text, const std::vector<ImageData>& images) {
    Json content = Json::array();
    content.push_back(Json::object({{"type", "text"}, {"text", text}}));
    for (const auto& img : images) {
        content.push_back(Json::object(
            {{"type", "image"},
             {"source", Json::object({{"type", "base64"}, {"media_type", img.mediaType}, {"data", img.base64}})}}));
    }
    Json msg = Json::object({{"type", "user"}, {"message", Json::object({{"role", "user"}, {"content", content}})}});
    return dump(msg);  // compact: exactly one line
}

std::string prompt_with_image_paths(const std::string& prompt, const std::vector<std::string>& paths) {
    if (paths.empty()) return prompt;
    std::string out = prompt + "\n\nAttached images (read them): ";
    for (std::size_t i = 0; i < paths.size(); ++i) out += (i ? ", " : "") + paths[i];
    return out;
}

static std::string limit_name_for_minutes(double minutes, const std::string& fallback) {
    const long m = static_cast<long>(minutes + 0.5);
    return m == 300 ? "five_hour" : m == 10080 ? "seven_day" : fallback;  // other lengths: the JSON key names it
}

std::vector<LimitWindow> parse_codex_rate_limits(const Json& rateLimits, i64 now) {
    std::vector<LimitWindow> out;
    if (!rateLimits.is_object()) return out;
    for (const auto& [key, w] : rateLimits.items()) {
        if (!w.is_object()) continue;
        LimitWindow lw;
        lw.name = limit_name_for_minutes(num(w, "window_minutes"), key);
        if (w.contains("used_percent") && w["used_percent"].is_number()) {
            lw.usedFraction = std::clamp(num(w, "used_percent") / 100.0, 0.0, 1.0);
        }
        if (w.contains("resets_at") && w["resets_at"].is_number())
            lw.resetsAt = static_cast<i64>(num(w, "resets_at"));
        else if (w.contains("resets_in_seconds") && w["resets_in_seconds"].is_number())
            lw.resetsAt = now + static_cast<i64>(num(w, "resets_in_seconds"));
        out.push_back(std::move(lw));
    }
    return out;
}

// ---------------------------------------------------------------------------
// Stream parsing

static std::string summarize_content(const Json& c) {
    if (c.is_string()) return c.get<std::string>();
    if (c.is_array()) {
        std::string out;
        for (const auto& b : c) {
            if (b.is_object() && str(b, "type") == "text")
                out += str(b, "text");
            else if (b.is_object() && str(b, "type") == "image")
                out += "[image]";
        }
        return out;
    }
    return c.is_null() ? std::string() : dump(c);
}

static std::string clip(std::string s, std::size_t n = 2000) {
    if (s.size() > n) {
        s.resize(n);
        s += "...";
    }
    return s;
}

void CliStreamParser::feed_line(std::string_view line, std::vector<AgentEvent>& out) {
    if (fa::trim(line).empty()) return;
    Json j;
    if (kind_ != ProviderKind::GenericCli || line.front() == '{')
        j = parse(line);
    else
        j = Json::value_t::discarded;
    if (j.is_discarded() || !j.is_object()) {
        // Unknown lines pass through as text.
        AgentEvent e;
        e.type = AgentEvent::Type::TextDelta;
        e.text = std::string(line) + "\n";
        out.push_back(e);
        if (kind_ == ProviderKind::GenericCli) finalText_ += e.text;
        return;
    }
    if (kind_ == ProviderKind::ClaudeCode)
        feed_claude(j, out);
    else if (kind_ == ProviderKind::Codex)
        feed_codex(j, out);
    else {
        // generic: best effort on common field names
        std::string text;
        for (const char* k : {"text", "result", "message", "content"}) {
            text = str(j, k);
            if (!text.empty()) break;
        }
        AgentEvent e;
        e.type = AgentEvent::Type::TextDelta;
        e.text = (text.empty() ? std::string(line) : text) + "\n";
        out.push_back(e);
        finalText_ += e.text;
    }
}

// The UI-facing snapshot: cumulative usage + cost, the context numbers known so far, and `limits` when the CLI just
// reported some. (A consumer applies what is non-empty.)
void CliStreamParser::usage_event(std::vector<AgentEvent>& out, std::vector<LimitWindow> limits) const {
    AgentEvent e;
    e.type = AgentEvent::Type::Usage;
    e.usage = usage_;
    e.costUsd = costUsd_;
    e.costIsEstimate = !costFinal_;
    e.limits = std::move(limits);
    e.contextTokens = contextTokens_;
    e.contextWindow = contextWindow_;
    out.push_back(std::move(e));
}

void merge_limit_windows(std::vector<LimitWindow>& into, const std::vector<LimitWindow>& from) {
    for (const auto& w : from) {
        auto it = std::find_if(into.begin(), into.end(), [&](const LimitWindow& l) { return l.name == w.name; });
        if (it == into.end())
            into.push_back(w);
        else
            *it = w;
    }
}

// Claude Code: {"rate_limit_info": {"unifiedWindows": {"five_hour": {"utilization": 0.06, "resetsAt": 1792021800}, ...}}}.
// Every entry is taken (the CLI may add windows); without unifiedWindows the top-level window is used.
static std::vector<LimitWindow> parse_claude_rate_limits(const Json& info) {
    std::vector<LimitWindow> out;
    auto window = [](const std::string& name, const Json& w) {
        LimitWindow lw;
        lw.name = name;
        if (w.contains("utilization") && w["utilization"].is_number())
            lw.usedFraction = std::clamp(num(w, "utilization"), 0.0, 1.0);
        lw.resetsAt = static_cast<i64>(num(w, "resetsAt"));
        return lw;
    };
    if (const Json* uw = child(info, "unifiedWindows"); uw && uw->is_object()) {
        for (const auto& [name, w] : uw->items()) {
            if (w.is_object()) out.push_back(window(name, w));
        }
    }
    if (out.empty() && !str(info, "rateLimitType").empty()) out.push_back(window(str(info, "rateLimitType"), info));
    return out;
}

// One assistant message's usage, counted once however many events repeat it (Claude Code writes one `assistant` event per
// content block with the same message.id; the cache and input numbers repeat, output_tokens may grow: the largest wins).
// A sub-agent's messages count too (their tokens are paid), only the context in use ignores them.
bool CliStreamParser::count_message(const Json& msg) {
    const Json* u = child(msg, "usage");
    if (!u || !u->is_object()) return false;
    std::string id = str(msg, "id");
    if (id.empty()) id = "#" + std::to_string(++anonMessages_);
    MessageUsage& m = messages_[id];
    Usage now;
    now.inputTokens = static_cast<u64>(num(*u, "input_tokens"));
    now.outputTokens = static_cast<u64>(num(*u, "output_tokens"));
    now.cacheCreationTokens = static_cast<u64>(num(*u, "cache_creation_input_tokens"));
    now.cacheReadTokens = static_cast<u64>(num(*u, "cache_read_input_tokens"));
    now.inputTokens = std::max(now.inputTokens, m.usage.inputTokens);
    now.outputTokens = std::max(now.outputTokens, m.usage.outputTokens);
    now.cacheCreationTokens = std::max(now.cacheCreationTokens, m.usage.cacheCreationTokens);
    now.cacheReadTokens = std::max(now.cacheReadTokens, m.usage.cacheReadTokens);
    // Claude Code writes its prompt cache with a 1-hour lifetime, billed at twice the input price instead of the
    // 5-minute write price in Pricing::cacheWrite: {"cache_creation": {"ephemeral_1h_input_tokens": n, ...}}.
    u64 write1h = 0;
    if (const Json* cc = child(*u, "cache_creation"); cc && cc->is_object())
        write1h = static_cast<u64>(num(*cc, "ephemeral_1h_input_tokens"));
    write1h = std::min(std::max(write1h, m.cacheWrite1h), now.cacheCreationTokens);
    if (now.inputTokens == m.usage.inputTokens && now.outputTokens == m.usage.outputTokens &&
        now.cacheCreationTokens == m.usage.cacheCreationTokens && now.cacheReadTokens == m.usage.cacheReadTokens &&
        write1h == m.cacheWrite1h && m.seen) {
        return false;
    }
    m.seen = true;
    const std::string model = str(msg, "model");
    // The price the user set on the provider, as pricing_for does; then the one listed for the model of each message (a run
    // may use several), then the highest one listed.
    Pricing price = pricing_;
    if (!price.known) price = builtin_pricing(model);
    if (!price.known && kind_ == ProviderKind::ClaudeCode) price = highest_claude_pricing();
    if (price.assumed && now.total() > 0 && !assumedNotes_.count(model))
        newNote_ = assumedNotes_[model] = assumed_price_note(model, price);
    double cost = estimate_cost(now, price);
    if (price.known)
        cost += prompt_price_factor(now, price) * static_cast<double>(write1h) *
                (2.0 * price.input - price.cacheWrite) / 1e6;
    usage_.inputTokens += now.inputTokens - m.usage.inputTokens;
    usage_.outputTokens += now.outputTokens - m.usage.outputTokens;
    usage_.cacheCreationTokens += now.cacheCreationTokens - m.usage.cacheCreationTokens;
    usage_.cacheReadTokens += now.cacheReadTokens - m.usage.cacheReadTokens;
    if (!costFinal_) costUsd_ += cost - m.cost;
    m.usage = now;
    m.cacheWrite1h = write1h;
    m.cost = cost;
    return true;
}

void CliStreamParser::feed_claude(const Json& j, std::vector<AgentEvent>& out) {
    const std::string type = str(j, "type");
    if (type == "rate_limit_event") {
        const Json* info = child(j, "rate_limit_info");
        std::vector<LimitWindow> windows = info ? parse_claude_rate_limits(*info) : std::vector<LimitWindow>{};
        if (windows.empty()) return;
        usage_event(out, std::move(windows));
        return;
    }
    if (type == "system") {
        if (str(j, "subtype") == "init") {
            sessionId_ = str(j, "session_id");
            AgentEvent e;
            e.type = AgentEvent::Type::Info;
            e.text =
                "Claude Code started" + (str(j, "model").empty() ? std::string() : " (model " + str(j, "model") + ")");
            if (const Json* mcp = child(j, "mcp_servers"); mcp && mcp->is_array()) {
                for (const auto& s : *mcp) {
                    std::string status = str(s, "status");
                    if (!status.empty() && status != "connected") {
                        // Only FactorIA's own server depends on `factoria`; the user's servers fail for their own reasons.
                        e.text += "; MCP server '" + str(s, "name") + "' is " + status +
                                  (str(s, "name") == "factoria" ? " (is `factoria` on PATH?)" : "");
                    }
                }
            }
            out.push_back(e);
        }
    } else if (type == "assistant") {
        const Json* msg = child(j, "message");
        // Context in use = the prompt of the model's last call (input + cache). A sub-agent's calls have their own context.
        const Json* parent = child(j, "parent_tool_use_id");
        const bool fromSubAgent = parent && parent->is_string() && !parent->get<std::string>().empty();
        bool changed = msg && count_message(*msg);
        if (!newNote_.empty()) {
            AgentEvent note;
            note.type = AgentEvent::Type::Info;
            note.text = std::move(newNote_);
            newNote_.clear();
            out.push_back(std::move(note));
        }
        if (const Json* u = msg ? child(*msg, "usage") : nullptr; u && u->is_object() && !fromSubAgent) {
            const u64 ctx = static_cast<u64>(num(*u, "input_tokens")) +
                            static_cast<u64>(num(*u, "cache_creation_input_tokens")) +
                            static_cast<u64>(num(*u, "cache_read_input_tokens"));
            if (ctx > 0 && ctx != contextTokens_) {
                contextTokens_ = ctx;
                changed = true;
            }
        }
        if (changed) usage_event(out);
        const Json* content = msg ? child(*msg, "content") : nullptr;
        if (!content || !content->is_array()) return;
        for (const auto& b : *content) {
            std::string bt = str(b, "type");
            if (bt == "text") {
                AgentEvent e;
                e.type = AgentEvent::Type::TextDelta;
                e.text = str(b, "text");
                out.push_back(e);
            } else if (bt == "tool_use") {
                AgentEvent e;
                e.type = AgentEvent::Type::ToolStart;
                e.toolName = str(b, "name");
                e.toolId = str(b, "id");
                if (const Json* in = child(b, "input")) e.toolInput = *in;
                toolNames_[str(b, "id")] = e.toolName;
                out.push_back(e);
            } else if (bt == "thinking") {
                AgentEvent e;
                e.type = AgentEvent::Type::ThinkingDelta;
                e.text = str(b, "thinking");
                out.push_back(e);
            }
        }
    } else if (type == "user") {
        const Json* msg = child(j, "message");
        const Json* content = msg ? child(*msg, "content") : nullptr;
        if (!content || !content->is_array()) return;
        for (const auto& b : *content) {
            if (str(b, "type") != "tool_result") continue;
            AgentEvent e;
            e.type = AgentEvent::Type::ToolEnd;
            e.toolName = toolNames_[str(b, "tool_use_id")];
            e.toolId = str(b, "tool_use_id");
            e.isError = flag(b, "is_error");
            if (const Json* c = child(b, "content")) e.toolResult = clip(summarize_content(*c));
            out.push_back(e);
        }
    } else if (type == "result") {
        sawResult_ = true;
        resultIsError_ = flag(j, "is_error") || (str(j, "subtype") != "success" && !str(j, "subtype").empty());
        std::string result = str(j, "result");
        if (resultIsError_ && result.empty()) {
            // error_during_execution has no `result`; its reasons are in `errors` ("No conversation found with session ID: ...").
            if (const Json* errs = child(j, "errors"); errs && errs->is_array()) {
                for (const auto& er : *errs)
                    result += (result.empty() ? "" : "; ") + (er.is_string() ? er.get<std::string>() : dump(er));
            }
        }
        if (resultIsError_)
            errorText_ = result.empty() ? str(j, "subtype") : result;
        else
            finalText_ = result;
        costUsd_ = num(j, "total_cost_usd", num(j, "cost_usd"));
        costFinal_ = true;
        // The context window comes with the totals per model; the main model is the one that used the most tokens.
        if (const Json* mu = child(j, "modelUsage"); mu && mu->is_object()) {
            double best = -1;
            for (const auto& [model, m] : mu->items()) {
                if (!m.is_object() || num(m, "contextWindow") <= 0) continue;
                const double used = num(m, "inputTokens") + num(m, "outputTokens") + num(m, "cacheReadInputTokens") +
                                    num(m, "cacheCreationInputTokens");
                if (used > best) {
                    best = used;
                    contextWindow_ = static_cast<u64>(num(m, "contextWindow"));
                }
            }
        }
        turns_ = static_cast<int>(num(j, "num_turns"));
        if (std::string sid = str(j, "session_id"); !sid.empty()) sessionId_ = sid;
        if (const Json* u = child(j, "usage")) {
            usage_.inputTokens = static_cast<u64>(num(*u, "input_tokens"));
            usage_.outputTokens = static_cast<u64>(num(*u, "output_tokens"));
            usage_.cacheCreationTokens = static_cast<u64>(num(*u, "cache_creation_input_tokens"));
            usage_.cacheReadTokens = static_cast<u64>(num(*u, "cache_read_input_tokens"));
        }
        usage_event(out);
    }
}

void CliStreamParser::feed_codex(const Json& j, std::vector<AgentEvent>& out) {
    // Plan windows: legacy events carry them in msg.rate_limits (token_count), newer ones may carry the same object at the
    // top level or in `payload`, on any event.
    for (const char* holder : {"", "msg", "payload"}) {
        const Json* h = *holder ? child(j, holder) : &j;
        const Json* rl = h ? child(*h, "rate_limits") : nullptr;
        if (!rl || !rl->is_object()) continue;
        std::vector<LimitWindow> windows = parse_codex_rate_limits(*rl, static_cast<i64>(std::time(nullptr)));
        if (windows.empty()) continue;
        usage_event(out, std::move(windows));
        break;
    }
    std::string type = str(j, "type");
    // Older format wraps events as {"id": "..", "msg": {"type": ..}}.
    const Json* legacy = child(j, "msg");
    if (type.empty() && legacy && legacy->is_object()) {
        const Json& m = *legacy;
        std::string mt = str(m, "type");
        if (mt == "agent_message") {
            finalText_ = str(m, "message");
            AgentEvent e;
            e.type = AgentEvent::Type::TextDelta;
            e.text = finalText_;
            out.push_back(e);
        } else if (mt == "task_complete") {
            sawResult_ = true;
            if (std::string t = str(m, "last_agent_message"); !t.empty()) finalText_ = t;
        } else if (mt == "error") {
            errorText_ = str(m, "message");
            AgentEvent e;
            e.type = AgentEvent::Type::Error;
            e.text = errorText_;
            e.isError = true;
            out.push_back(e);
        } else if (mt == "mcp_tool_call_begin") {
            AgentEvent e;
            e.type = AgentEvent::Type::ToolStart;
            if (const Json* inv = child(m, "invocation")) {
                e.toolName = str(*inv, "tool");
                if (const Json* a = child(*inv, "arguments")) e.toolInput = *a;
            }
            out.push_back(e);
        } else if (mt == "mcp_tool_call_end") {
            AgentEvent e;
            e.type = AgentEvent::Type::ToolEnd;
            if (const Json* inv = child(m, "invocation")) e.toolName = str(*inv, "tool");
            out.push_back(e);
        } else if (mt == "token_count") {
            usage_.inputTokens = static_cast<u64>(num(m, "input_tokens", static_cast<double>(usage_.inputTokens)));
            usage_.outputTokens = static_cast<u64>(num(m, "output_tokens", static_cast<double>(usage_.outputTokens)));
        }
        return;
    }
    if (type == "thread.started") {
        sessionId_ = str(j, "thread_id");
        AgentEvent e;
        e.type = AgentEvent::Type::Info;
        e.text = "Codex started";
        out.push_back(e);
    } else if (type == "item.started" || type == "item.completed") {
        const Json* item = child(j, "item");
        if (!item) return;
        const bool completed = type == "item.completed";
        std::string it = str(*item, "type");
        if (it == "agent_message" && completed) {
            finalText_ = str(*item, "text");
            AgentEvent e;
            e.type = AgentEvent::Type::TextDelta;
            e.text = finalText_;
            out.push_back(e);
        } else if (it == "reasoning" && completed) {
            AgentEvent e;
            e.type = AgentEvent::Type::ThinkingDelta;
            e.text = str(*item, "text");
            out.push_back(e);
        } else if (it == "mcp_tool_call") {
            AgentEvent e;
            e.type = completed ? AgentEvent::Type::ToolEnd : AgentEvent::Type::ToolStart;
            e.toolName = str(*item, "tool");
            if (const Json* a = child(*item, "arguments")) e.toolInput = *a;
            if (completed) {
                const std::string status = str(*item, "status");
                e.isError = status == "failed" || status == "declined";
                const Json* err = child(*item, "error");
                const std::string errMsg = err ? str(*err, "message") : std::string();
                if (!errMsg.empty()) {  // a failed call: `error.message`, `result` is null
                    e.isError = true;
                    e.toolResult = clip(errMsg);
                } else if (const Json* r = child(*item, "result"); r && !r->is_null()) {
                    e.toolResult = clip(dump(*r));
                }
            }
            out.push_back(e);
        } else if (it == "command_execution") {
            AgentEvent e;
            e.type = completed ? AgentEvent::Type::ToolEnd : AgentEvent::Type::ToolStart;
            e.toolName = "shell";
            e.toolInput = Json::object({{"command", str(*item, "command")}});
            if (completed) {
                // A declined command has status "declined" and exit_code null.
                const std::string status = str(*item, "status");
                e.isError = status == "failed" || status == "declined" || num(*item, "exit_code") != 0;
                e.toolResult = clip(str(*item, "aggregated_output"));
            }
            out.push_back(e);
        } else if (it == "file_change" && completed) {
            AgentEvent e;
            e.type = AgentEvent::Type::Info;
            e.text = "Codex changed files";
            out.push_back(e);
        }
    } else if (type == "turn.completed") {
        sawResult_ = true;
        ++turns_;
        if (const Json* u = child(j, "usage")) {
            u64 in = static_cast<u64>(num(*u, "input_tokens"));
            u64 cached = static_cast<u64>(num(*u, "cached_input_tokens"));
            usage_.cacheReadTokens += cached;
            usage_.inputTokens += in > cached ? in - cached : 0;
            usage_.outputTokens += static_cast<u64>(num(*u, "output_tokens"));
        }
        costUsd_ = estimate_cost(usage_, pricing_);  // 0 when the price is unknown; Codex never reports a cost
        AgentEvent e;
        e.type = AgentEvent::Type::Usage;
        e.usage = usage_;
        e.costUsd = costUsd_;
        e.costIsEstimate = true;
        out.push_back(e);
    } else if (type == "turn.failed" || type == "error") {
        std::string msg = str(j, "message");
        if (const Json* er = child(j, "error")) msg = str(*er, "message", msg);
        errorText_ = msg;
        resultIsError_ = true;
        AgentEvent e;
        e.type = AgentEvent::Type::Error;
        e.text = msg;
        e.isError = true;
        out.push_back(e);
    }
}

// ---------------------------------------------------------------------------

static std::string tail(const std::string& s, std::size_t n = 800) {
    return s.size() <= n ? s : "..." + s.substr(s.size() - n);
}

Result<CliRunResult> CliAgent::run(const CliRunRequest& req, const EventHandler& onEvent,
                                   const CancelFlag* cancel) const {
    auto base = cli_process_options(cfg_);
    if (!base) return base.error();
    // What the role may do reaches every `factoria` the agent starts (MCP server or shell): a read-only role's CLI cannot do more
    // over MCP than the role. The caller kind stays what cli_process_options decided.
    const std::map<std::string, std::string> factoriaEnv = cli_capability_env(req, base->env, caller_capabilities());
    for (const auto& [k, v] : factoriaEnv) base->env[k] = v;
    const std::string command = cfg_.command.empty() ? default_cli_command(cfg_.kind) : cfg_.command;
    std::vector<std::string> tmpl = cfg_.argv.empty() ? default_cli_argv(cfg_.kind) : cfg_.argv;
    if (tmpl.empty()) {
        return make_error(
            "Provider '" + cfg_.name + "' has no \"argv\" template",
            "Add e.g. \"argv\": [\"--ask\", \"{prompt}\"] (placeholders {prompt} {model} {project} {mcp_config}).");
    }
    // A user template that passes the prompt as an argument gets "--" before it where the CLI takes one.
    if (!cfg_.argv.empty()) tmpl = with_end_of_options(cfg_.kind, std::move(tmpl));
    const fsys::path root =
        req.projectDir.empty() ? fsys::current_path() : fsys::absolute(fs::path_from_utf8(req.projectDir));
    const std::string projectDir = host_utf8(root);
    const fsys::path aiDir = root / ".factoria" / "ai";

    // Files and folders made for this run only (the MCP config, the hooks settings, the skills plugin): removed on every
    // way out of run(). One that cannot be removed (on Windows, a file another program holds open) is reported in the log
    // and left for the sweep of a later run.
    std::vector<fsys::path> runFiles;
    struct RemoveAtExit {
        std::vector<fsys::path>& paths;
        ~RemoveAtExit() {
            for (const auto& p : paths) {
                std::error_code ec;
                fs::remove_tree(p, ec);
                if (ec)
                    FA_WARN("ai", "Could not delete the run file {}: {}. It is deleted by a later run.",
                            fs::path_to_utf8(p), ec.message());
            }
        }
    } removeRunFiles{runFiles};

    // A run file that holds a secret goes to the project's .factoria/ai. When the owner-only write fails there (a project on SMB
    // or a NAS: the Windows ACL with the local user's SID can be refused, or the folder cannot be made), the file goes to a
    // private folder in the user's temporary folder instead, and the log says why. The folder is removed with the run files.
    fsys::path fallbackDir;
    auto write_run_file = [&](const fsys::path& file, const std::string& text) -> Result<fsys::path> {
        auto first = write_private_file(fs::path_to_utf8(file), text);
        if (first) return file;
        FA_WARN("ai", "Could not write the private run file {}: {}. Using the temporary folder of this user instead.",
                fs::path_to_utf8(file), first.error().message);
        if (fallbackDir.empty()) {
            // (owner-only on Linux and macOS and never a folder that existed before: fs::make_temp_dir)
            auto made = fs::make_temp_dir("factoria-run");
            if (!made.ok())
                return make_error(
                    "Cannot write the private run file " + fs::path_to_utf8(file) + ": " + first.error().message +
                        "; no private folder could be made in the temporary folder either: " + made.error().message,
                    made.error().hint);
            fallbackDir = *made;
            runFiles.push_back(fallbackDir);  // pushed first: a half-written file goes too
        }
        const fsys::path moved = fallbackDir / file.filename();
        if (auto second = write_private_file(fs::path_to_utf8(moved), text); !second) {
            return make_error("Cannot write the private run file " + fs::path_to_utf8(file) + ": " +
                                  first.error().message + "; the fallback " + fs::path_to_utf8(moved) +
                                  " failed too: " + second.error().message,
                              "Check that the project folder and the temporary folder are writable by your account.");
        }
        // the file in the project was never made: do not try to delete it (and warn) at the end of the run
        runFiles.erase(std::remove(runFiles.begin(), runFiles.end(), file), runFiles.end());
        return moved;
    };

    // MCP config file for CLIs that take one (Claude Code). A file of this run only: runs of other chats and roles start at
    // the same time with other endpoints and tool servers, and the user's tool servers put keys in it. The editor's endpoint
    // URL carries a per-session token for a loopback port; the file is readable by its owner only and sits in the project's
    // git-ignored .factoria folder until run() returns.
    std::string mcpPath;
    bool needsMcp = cfg_.kind == ProviderKind::ClaudeCode;
    for (const auto& a : tmpl) needsMcp = needsMcp || a.find("{mcp_config}") != std::string::npos;
    if (needsMcp) {
        std::error_code ec;
        fsys::create_directories(aiDir, ec);
        sweep_stale_run_files(aiDir);
        const fsys::path file = aiDir / fs::path_from_utf8(std::string(kRunFilePrefix) + "mcp-" + cfg_.name + "-" +
                                                           run_file_tag() + ".json");
        runFiles.push_back(file);  // pushed first: a half-written file goes too
        const Json config = make_mcp_config(projectDir, cfg_.factoriaCommand, req.mcpUrl, req.toolServers, factoriaEnv);
        auto written = write_run_file(file, dump_pretty(config) + "\n");
        if (!written) return written.error();
        mcpPath = host_utf8(*written);
    }

    // Extensions: hooks go to a private settings file, skills to a plugin written for the run (Claude Code only; a generic
    // CLI takes plugin folders and a settings file through {plugin_dirs} and {settings}).
    bool templateHasPluginDirs = false, templateHasSettings = false;
    for (const auto& a : tmpl) {
        templateHasPluginDirs = templateHasPluginDirs || a.find("{plugin_dirs}") != std::string::npos;
        templateHasSettings = templateHasSettings || a.find("{settings}") != std::string::npos;
    }
    std::string settingsPath;
    std::vector<std::string> pluginDirs;
    if (cfg_.kind == ProviderKind::ClaudeCode || cfg_.kind == ProviderKind::GenericCli) {
        const bool canSettings = cfg_.kind == ProviderKind::ClaudeCode || templateHasSettings;
        const bool canPlugins = cfg_.kind == ProviderKind::ClaudeCode || templateHasPluginDirs;
        // beforeCommand / afterCommand are the engine's and Claude Code never sees them; a "js" handler becomes `factoria hooks run`.
        const Json cliHooks =
            req.hooks.is_object() ? hooks_for_claude_code(req.hooks, cfg_.factoriaCommand, projectDir) : Json::object();
        const bool wantsHooks = !cliHooks.empty() && canSettings;
        const bool wantsSkills = cfg_.kind == ProviderKind::ClaudeCode && !req.skillDirs.empty();
        if (wantsHooks || wantsSkills) {
            std::error_code ec;
            fsys::create_directories(aiDir, ec);
            const std::string tag = cfg_.name + "-" + run_file_tag();
            if (wantsHooks) {
                // Hooks run programs, and a hook's command line may carry a secret: owner-only, like the MCP config.
                const fsys::path file =
                    aiDir / fs::path_from_utf8(std::string(kRunFilePrefix) + "settings-" + tag + ".json");
                runFiles.push_back(file);
                auto written = write_run_file(file, dump_pretty(Json::object({{"hooks", cliHooks}})) + "\n");
                if (!written) return written.error();
                settingsPath = host_utf8(*written);
            }
            if (wantsSkills) {
                const fsys::path skills = aiDir / fs::path_from_utf8(std::string(kRunFilePrefix) + "ext-skills-" + tag);
                runFiles.push_back(skills);
                if (auto ok = write_skills_plugin(fs::path_to_utf8(skills), req.skillDirs); !ok) return ok.error();
                pluginDirs.push_back(host_utf8(skills));
            }
        }
        if (canPlugins) pluginDirs.insert(pluginDirs.begin(), req.pluginDirs.begin(), req.pluginDirs.end());
    }
    // Codex reads skills from <project>/.agents/skills: the folders of this run sit there until it ends.
    if (cfg_.kind == ProviderKind::Codex && !req.skillDirs.empty()) {
        static std::atomic<unsigned> skillCounter{0};
        const std::string tag =
            std::to_string(std::chrono::steady_clock::now().time_since_epoch().count() % 100000000) + "-" +
            std::to_string(skillCounter++);
        auto made = write_agents_skills(fs::path_to_utf8(root / ".agents" / "skills"),
                                        std::string(kAgentsSkillsPrefix) + "r" + tag + "-", req.skillDirs);
        if (!made) return made.error();
        for (const std::string& m : *made) runFiles.emplace_back(m);  // write_agents_skills gives native path text
    }
    CliRunRequest effective = req;
    effective.projectDir = projectDir;

    ProcessOptions po = std::move(*base);
    std::vector<std::string> expanded =
        expand_cli_argv(tmpl, effective, mcpPath, cfg_.factoriaCommand, settingsPath, pluginDirs);
    // Pictures: inline in the stdin JSON when the CLI reads stream-json, else the prompt names their files.
    const bool jsonInput = argv_wants_stream_json_input(expanded);
    if (!jsonInput && !req.imagePaths.empty()) {
        effective.prompt = prompt_with_image_paths(req.prompt, req.imagePaths);
        expanded = expand_cli_argv(tmpl, effective, mcpPath, cfg_.factoriaCommand, settingsPath,
                                   pluginDirs);  // {prompt} carries the paths too
    }
    const std::size_t templateArgs = expanded.size();
    apply_permission_mode(cfg_.kind, cfg_.argv.empty(), cfg_.permissionMode, req.readOnly, expanded);
    apply_role_restrictions(cfg_.kind, cfg_.argv.empty(), req, expanded);
    apply_extension_args(cfg_.kind, templateHasPluginDirs, templateHasSettings, req, pluginDirs, settingsPath,
                         expanded);
    // The flags added above go before the "--" that ends the template's options (with_end_of_options puts one right before
    // the prompt): after it they would be read as more of the prompt. Only that "--" counts: not a prompt that is "--", nor
    // a "--" elsewhere in the template, which may be a flag's value ("--sep", "--").
    if (std::adjacent_find(tmpl.begin(), tmpl.end(), [](const std::string& a, const std::string& b) {
            return a == "--" && b == "{prompt}";
        }) != tmpl.end()) {
        for (std::size_t i = templateArgs; i >= 2;
             --i) {  // the last such pair: the template's, after anything it expands
            if (expanded[i - 2] == "--" && expanded[i - 1] == effective.prompt) {
                std::rotate(expanded.begin() + static_cast<std::ptrdiff_t>(i - 2),
                            expanded.begin() + static_cast<std::ptrdiff_t>(templateArgs), expanded.end());
                break;
            }
        }
    }
    if (cfg_.kind == ProviderKind::Codex &&
        cfg_.argv.empty()) {  // the built-in argv starts `factoria mcp` itself (never the editor's endpoint)
        auto env = codex_factoria_env_args(factoriaEnv);
        auto stdinMarker = std::find(expanded.begin(), expanded.end(), "-");
        expanded.insert(stdinMarker, env.begin(), env.end());
    }
    if (cfg_.kind == ProviderKind::Codex && cfg_.argv.empty() && !req.toolServers.empty()) {
        auto extra = codex_tool_server_args(req.toolServers, po.env);
        auto stdinMarker = std::find(expanded.begin(), expanded.end(), "-");
        expanded.insert(stdinMarker, extra.begin(), extra.end());
    }
    for (auto& a : expanded) po.argv.push_back(std::move(a));
    po.workingDir = projectDir;
    // A template without {prompt} gets the prompt on standard input (one stream-json line when the CLI asks for that).
    if (jsonInput)
        po.stdinText = make_stream_json_input(req.prompt, req.images);
    else if (std::none_of(tmpl.begin(), tmpl.end(),
                          [](const std::string& a) { return a.find("{prompt}") != std::string::npos; }))
        po.stdinText = effective.prompt;
    po.cancel = cancel;
    po.captureStdout = false;
    po.onStart = req.onStart;
    po.endWithChild = true;  // the CLI died but a job it started holds the pipes: do not wait for them forever
    CliStreamParser parser(cfg_.kind);
    parser.set_pricing(cfg_.pricing);
    std::vector<AgentEvent> events;
    // stopWhen kills the CLI: the process only polls one flag, so a relay thread merges the caller's flag and ours.
    CancelFlag stopFlag{false};
    std::atomic<bool> relayDone{false};
    std::thread relay;
    if (req.stopWhen) {
        po.cancel = &stopFlag;
        relay = std::thread([&] {
            while (!relayDone.load()) {
                if (is_cancelled(cancel)) stopFlag = true;
                std::this_thread::sleep_for(std::chrono::milliseconds(50));
            }
        });
    }
    po.onStdoutLine = [&](std::string_view line) {
        events.clear();
        parser.feed_line(line, events);
        if (onEvent)
            for (auto& e : events) onEvent(e);
        if (req.stopWhen && !stopFlag.load() && !events.empty() &&
            req.stopWhen(parser.usage(), parser.cost_usd(), parser.cost_is_estimate())) {
            stopFlag = true;
        }
    };
    auto pr = run_process(po);
    relayDone = true;
    if (relay.joinable()) relay.join();
    if (!pr) return make_error(pr.error().message, pr.error().hint.empty() ? cli_install_hint(cfg_) : pr.error().hint);

    CliRunResult res;
    res.exitCode = pr->exitCode;
    res.cancelled = pr->cancelled;
    res.finalText = parser.final_text();
    res.usage = parser.usage();
    res.costUsd = parser.cost_usd();
    res.costIsEstimate = parser.cost_is_estimate();
    if (res.costIsEstimate) res.assumedPriceNotes = parser.assumed_price_notes();
    res.turns = parser.turns();
    res.sessionId = parser.session_id();
    if (pr->cancelled) {
        res.error = "cancelled";
        return res;
    }
    const std::string stderrText = pr->stderrText;
    const bool failed = pr->exitCode != 0 || parser.result_is_error() ||
                        (cfg_.kind != ProviderKind::GenericCli && !parser.saw_result());
    if (!failed) {
        res.ok = true;
        return res;
    }
    std::string detail = !parser.error_text().empty() ? parser.error_text() : std::string(fa::trim(stderrText));
    if (detail.empty()) detail = res.finalText;
    if (looks_like_auth_failure(detail) || looks_like_auth_failure(stderrText)) {
        res.error = "'" + command + "' is not logged in or its credentials were rejected: " + clip(detail, 400);
        res.hint = cfg_.kind == ProviderKind::ClaudeCode
                       ? "Run `claude` once in a terminal and log in (or `claude setup-token`), then retry. " +
                             cli_install_hint(cfg_)
                   : cfg_.kind == ProviderKind::Codex ? "Run `codex login` in a terminal, then retry."
                                                      : "Log in with the CLI in a terminal, then retry.";
    } else {
        res.error = "'" + command + "' failed (exit code " + std::to_string(pr->exitCode) + ")" +
                    (detail.empty() ? std::string() : ": " + tail(detail));
        res.hint = stderrText.empty() ? "Run the same command in a terminal to see what it prints." : "";
        if (parser.saw_result() == false && pr->exitCode == 0)
            res.hint = "The CLI exited without a result. Check the argv template for provider '" + cfg_.name +
                       "' (CLI flags change between versions).";
    }
    return res;
}

}  // namespace fa::ai
