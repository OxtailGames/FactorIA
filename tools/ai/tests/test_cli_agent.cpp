#include <algorithm>
#include <atomic>
#include <fstream>
#include <optional>
#include <chrono>
#include <cstdlib>
#include <thread>

#include "fa/ai/cli_agent.h"
#include "fa/ai/provider.h"
#include "fa/core/command.h"
#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "test_common.h"

using namespace fa;
using namespace fa::ai;
using namespace fa::ai::test;

#ifndef _WIN32

TEST_CASE("find_cli: PATH first, then the installers' folders under HOME (a GUI app's PATH lacks them)") {
    TempDir home;
    const std::string name = "fa_fake_cli_not_on_path";
    auto env = fake_env({{"HOME", home.path.string()}});
    CHECK(find_cli(name, env).empty());
    const auto bin = home.path / ".local/bin";
    std::filesystem::create_directories(bin);
    std::ofstream(bin / name) << "#!/bin/sh\n";
    CHECK(find_cli(name, env).empty());  // not executable
    std::filesystem::permissions(bin / name, std::filesystem::perms::owner_all);
    CHECK(find_cli(name, env) == (bin / name).string());
    CHECK(find_cli("sh", env) == which("sh"));         // PATH wins
    CHECK(find_cli("/no/such/" + name, env).empty());  // a path is only checked as given
}

TEST_CASE("fallback_models: Claude Code's aliases, nothing for other kinds") {
    auto m = fallback_models(ProviderKind::ClaudeCode);
    REQUIRE(m.size() == 4);
    CHECK(m[0].id == "default");
    CHECK(m[1].id == "opus");
    CHECK(fallback_models(ProviderKind::Codex).empty());
    CHECK(fallback_models(ProviderKind::Anthropic).empty());
}

static std::string script(const char* name) { return std::string(FA_AI_FIXTURES) + "/" + name; }

static ProviderConfig claude_cfg() {
    ProviderConfig c = default_config().providers["claude-code"];
    c.command = script("fake_claude.sh");
    return c;
}

TEST_CASE("cli agents are started with FACTORIA_CALLER=agent (a factoria they run is an AI's call), unless one is "
          "already set") {
    ProviderConfig cfg = claude_cfg();
    auto po = cli_process_options(cfg);
    REQUIRE(po);
    if (!command_caller_from_env()) {  // a runner that exports it keeps its own value: the child inherits that one
        REQUIRE(po->env.count(kCallerEnvVar) == 1);
        CHECK(po->env.at(kCallerEnvVar) == "agent");
    }
    cfg.env[kCallerEnvVar] = "mcp";  // the provider's own value is not overwritten
    po = cli_process_options(cfg);
    REQUIRE(po);
    CHECK(po->env.at(kCallerEnvVar) == "mcp");
}

namespace {
// Sets a variable of this process for one test and puts back what was there.
struct ScopedEnv {
    std::string name, old;
    bool had = false;
    ScopedEnv(std::string n, const char* value) : name(std::move(n)) {
        if (const char* o = std::getenv(name.c_str())) {
            had = true;
            old = o;
        }
        ::setenv(name.c_str(), value, 1);
    }
    ~ScopedEnv() {
        if (had)
            ::setenv(name.c_str(), old.c_str(), 1);
        else
            ::unsetenv(name.c_str());
    }
};

// NAME=value lines of a file written by `env`.
bool env_has(const std::string& text, const std::string& line) {
    return ("\n" + text).find("\n" + line + "\n") != std::string::npos;
}
bool env_names(const std::string& text, const std::string& name) {
    return ("\n" + text).find("\n" + name + "=") != std::string::npos;
}
}  // namespace

TEST_CASE("cli agents do not inherit the editor's environment: the provider's key and its inheritEnv names reach them, "
          "signing passwords and other providers' keys do not") {
    ScopedEnv secret("FACTORIA_TEST_SECRET", "hunter2");
    ScopedEnv pfx("FACTORIA_WINDOWS_PFX_PASSWORD", "pfx-pass");
    ScopedEnv openai("OPENAI_API_KEY", "sk-other-provider");
    ScopedEnv mine("FAKE_PROVIDER_KEY", "sk-mine");
    ScopedEnv global("FAKE_GLOBAL_NAME", "from-global");
    ScopedEnv listed("FAKE_LISTED_NAME", "from-provider");
    ScopedEnv prefixed("FAKE_PREFIX_ONE", "one");
    ScopedEnv proxy("HTTPS_PROXY", "http://proxy.example:3128");
    ScopedEnv claudeDir("CLAUDE_CONFIG_DIR", "/somewhere/claude");

    TempDir scratch;
    const std::string envFile = (scratch.path / "env.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.apiKeyEnv = "FAKE_PROVIDER_KEY";
    cfg.env["FAKE_ENV_FILE"] = envFile;
    cfg.env["FROM_PROVIDER_ENV"] = "set-by-config";
    cfg.inheritEnv = {"FAKE_LISTED_NAME", "FAKE_PREFIX_*"};
    cfg.inheritEnvGlobal = {"FAKE_GLOBAL_NAME"};

    TempDir dir;
    CliAgent agent(cfg);
    auto r = agent.run({"Make a game", "sonnet", dir.str()}, [](const AgentEvent&) {}, nullptr);
    REQUIRE(r);
    const std::string seen = read_file(envFile);
    REQUIRE_FALSE(seen.empty());

    // what the CLI needs to start and to stay logged in
    CHECK(env_names(seen, "PATH"));
    CHECK(env_names(seen, "HOME"));  // Claude Code finds its login (the macOS keychain, ~/.claude) through it
    CHECK(env_has(seen, "CLAUDE_CONFIG_DIR=/somewhere/claude"));
    CHECK(env_has(seen, "HTTPS_PROXY=http://proxy.example:3128"));
    CHECK(env_has(seen, "FROM_PROVIDER_ENV=set-by-config"));
    CHECK(env_has(seen, "FACTORIA_CALLER=agent"));
    CHECK(env_has(seen, "FAKE_PROVIDER_KEY=sk-mine"));  // this provider's own key
    // what the user listed
    CHECK(env_has(seen, "FAKE_LISTED_NAME=from-provider"));
    CHECK(env_has(seen, "FAKE_PREFIX_ONE=one"));
    CHECK(env_has(seen, "FAKE_GLOBAL_NAME=from-global"));
    // what it must never get unasked
    CHECK_FALSE(env_names(seen, "FACTORIA_TEST_SECRET"));
    CHECK_FALSE(env_names(seen, "FACTORIA_WINDOWS_PFX_PASSWORD"));
    CHECK_FALSE(env_names(seen, "OPENAI_API_KEY"));
    CHECK_FALSE(seen.find("hunter2") != std::string::npos);
    CHECK_FALSE(seen.find("sk-other-provider") != std::string::npos);

    // the same options serve model listing, plugin installs and the other CLI calls
    auto po = cli_process_options(cfg);
    REQUIRE(po);
    REQUIRE(po->inheritEnv.has_value());
    CHECK(std::find(po->inheritEnv->begin(), po->inheritEnv->end(), "FAKE_PROVIDER_KEY") != po->inheritEnv->end());
    CHECK(std::find(po->inheritEnv->begin(), po->inheritEnv->end(), "OPENAI_API_KEY") == po->inheritEnv->end());
}

TEST_CASE("provider_inherit_env: Codex gets OPENAI_* and CODEX_*, not Anthropic's variables; nothing else is added") {
    ProviderConfig codex = default_config().providers["codex"];
    codex.command = script("fake_codex.sh");
    auto po = cli_process_options(codex);
    REQUIRE(po);
    REQUIRE(po->inheritEnv.has_value());
    const auto& names = *po->inheritEnv;
    auto has_name = [&](const char* n) { return std::find(names.begin(), names.end(), n) != names.end(); };
    CHECK(has_name("OPENAI_*"));
    CHECK(has_name("CODEX_*"));
    CHECK(has_name("PATH"));
    CHECK_FALSE(has_name("ANTHROPIC_*"));
    CHECK_FALSE(has_name("ANTHROPIC_API_KEY"));
    CHECK_FALSE(has_name("NODE_OPTIONS"));
}

TEST_CASE("claude-code agent: stream-json events, usage, MCP config, argv") {
    TempDir dir;
    TempDir scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    std::vector<AgentEvent> events;
    CliAgent agent(cfg);
    auto r =
        agent.run({"Make a game", "sonnet", dir.str()}, [&](const AgentEvent& e) { events.push_back(e); }, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    CHECK(r->finalText == "Done: project is valid.");
    CHECK(r->costUsd == doctest::Approx(0.0123));
    CHECK(r->usage.inputTokens == 100);
    CHECK(r->usage.outputTokens == 20);
    CHECK(r->usage.cacheReadTokens == 50);
    CHECK(r->turns == 2);
    CHECK(r->sessionId == "sess-1");

    std::string text, tools, toolEnds, infos;
    for (auto& e : events) {
        if (e.type == AgentEvent::Type::TextDelta) text += e.text + "|";
        if (e.type == AgentEvent::Type::ToolStart) tools += e.toolName + ";";
        if (e.type == AgentEvent::Type::ToolEnd)
            toolEnds += e.toolName + (e.isError ? "!" : "") + ":" + e.toolResult.get<std::string>() + ";";
        if (e.type == AgentEvent::Type::Info) infos += e.text;
    }
    CHECK(text.find("Looking at the project.|") != std::string::npos);
    CHECK(text.find("All good.|") != std::string::npos);
    CHECK(text.find("plain warning line that is not json\n|") != std::string::npos);  // unknown lines pass through
    CHECK(tools == "mcp__factoria__project_validate;");
    CHECK(toolEnds == "mcp__factoria__project_validate:{\"ok\":true};");
    CHECK(infos.find("MCP server 'other' is failed") != std::string::npos);
    CHECK(infos.find("'other' is failed (is `factoria` on PATH?)") ==
          std::string::npos);  // the hint is for FactorIA's server

    std::string argv = read_file(argvFile);
    CHECK(argv.find("-p\n--output-format\n") == 0);
    // the built-in argv asks for stream-json on stdin: ONE JSON line holding the prompt
    CHECK(argv.find("--input-format\nstream-json\n") != std::string::npos);
    {
        std::string line = argv.substr(argv.rfind("stdin:") + 6);
        Json msg = Json::parse(line);
        CHECK(msg["type"] == "user");
        CHECK(msg["message"]["content"][0]["text"] == "Make a game");
    }
    CHECK(argv.find("--output-format\nstream-json\n") != std::string::npos);
    CHECK(argv.find("--model\nsonnet\n") != std::string::npos);
    CHECK(argv.find("--permission-mode\nacceptEdits\n") != std::string::npos);

    // generated MCP config: a file of this run (the fake CLI copied it), deleted when the run ended
    const std::size_t at = argv.find("--mcp-config\n");
    REQUIRE(at != std::string::npos);
    const std::string mcpPath = argv.substr(at + 13, argv.find('\n', at + 13) - (at + 13));
    const std::string mcpName = std::filesystem::path(mcpPath).filename().string();
    CHECK(mcpName.rfind("fa-run-mcp-claude-code-", 0) == 0);
    CHECK(std::filesystem::path(mcpPath).parent_path() == dir.path / ".factoria" / "ai");
    CHECK_FALSE(std::filesystem::exists(mcpPath));
    Json mcp = Json::parse(read_file(argvFile + ".mcpconfig"));
    CHECK(mcp["mcpServers"]["factoria"]["command"] == "factoria");
    CHECK(mcp["mcpServers"]["factoria"]["timeout"] ==
          kMcpToolTimeoutMs);  // Claude Code's per-call ceiling: ai_run runs long
    CHECK(mcp["mcpServers"]["factoria"]["args"] == Json::parse(R"(["mcp","--project",")" + dir.str() + R"("])"));
}

TEST_CASE("claude-code agent: when the owner-only write in the project fails, the MCP config goes to the user's "
          "temporary folder") {
    TempDir dir, scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    // The failure, injected: .factoria/ai is a plain file, so no run file can be created in it (as on a share that refuses the
    // owner-only ACL).
    std::filesystem::create_directories(dir.path / ".factoria");
    std::ofstream(dir.path / ".factoria" / "ai") << "not a folder";
    CliRunRequest req{"x", "", dir.str()};
    auto r = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    const std::string argv = read_file(argvFile);
    const std::size_t at = argv.find("--mcp-config\n");
    REQUIRE(at != std::string::npos);
    const std::filesystem::path mcpPath =
        fa::fs::path_from_utf8(argv.substr(at + 13, argv.find('\n', at + 13) - (at + 13)));
    CHECK(mcpPath.filename().string().rfind("fa-run-mcp-claude-code-", 0) == 0);
    // (the temporary folder may be spelled with or without a trailing separator)
    CHECK(std::filesystem::equivalent(mcpPath.parent_path().parent_path(), std::filesystem::temp_directory_path()));
    CHECK(mcpPath.parent_path().filename().string().rfind("factoria-run", 0) == 0);
    CHECK(Json::parse(read_file(argvFile + ".mcpconfig"))["mcpServers"]["factoria"]["command"] ==
          "factoria");                                            // the CLI read it
    CHECK_FALSE(std::filesystem::exists(mcpPath));                // removed with the run,
    CHECK_FALSE(std::filesystem::exists(mcpPath.parent_path()));  // and its folder with it
}

TEST_CASE("sweep_stale_temp_run_dirs: takes a crashed run's folder, spares a run in progress (own folder, not the real "
          "/tmp)") {
    TempDir base;
    namespace fsys = std::filesystem;
    const auto longAgo = fsys::file_time_type::clock::now() - std::chrono::hours(48);
    const auto make = [&](const char* name, bool recentFile) {
        const fsys::path d = base.path / name;
        fsys::create_directories(d / "fa-run-mcp-x");
        std::ofstream(d / "fa-run-mcp-x" / "cfg.json") << "{}";
        if (!recentFile) fsys::last_write_time(d / "fa-run-mcp-x" / "cfg.json", longAgo);
        fsys::last_write_time(d / "fa-run-mcp-x", longAgo);
        fsys::last_write_time(d, longAgo);
        return d;
    };
    const fsys::path crashed = make("factoria-run_crashed", false);
    // Old folder, but its newest file is recent: the run is still writing there. The rule is the newest file, not the folder.
    const fsys::path active = make("factoria-run_active", true);
    const fsys::path young = base.path / "factoria-run_young";
    fsys::create_directories(young);
    const fsys::path foreign = base.path / "other-folder";
    fsys::create_directories(foreign);
    fsys::last_write_time(foreign, longAgo);
    sweep_stale_temp_run_dirs(base.path);
    CHECK_FALSE(fsys::exists(crashed));
    CHECK(fsys::exists(active));
    CHECK(fsys::exists(young));
    CHECK(fsys::exists(foreign));  // not a run's name: never touched
}

TEST_CASE("claude-code agent: argv template is overridable from the config") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    cfg.argv = {"--print", "{prompt}", "--output-format", "stream-json"};
    CliAgent agent(cfg);
    auto r = agent.run({"hi", "m", dir.str()}, nullptr, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    // the prompt passed as an argument goes last, after "--": a prompt that starts with "-" is not read as an option
    CHECK(read_file(argvFile) == "--print\n--output-format\nstream-json\n--\nhi\n");
}

TEST_CASE("claude-code agent: a prompt that looks like an option reaches the CLI as the prompt, and added flags go "
          "before \"--\"") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    cfg.argv = {"-p", "{prompt}", "--output-format", "stream-json"};
    CliRunRequest req{"--help me with {model}", "sonnet", dir.str()};
    req.disallowedTools = {"Task"};  // appended by apply_role_restrictions: must stay an option
    auto r = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    CHECK(read_file(argvFile) == "-p\n--output-format\nstream-json\n--disallowedTools\nTask\n--\n--help me with "
                                 "{model}\n");  // one pass: {model} stays
}

TEST_CASE("CliAgent: a prompt that is \"--\" is not taken for the template's end of options") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    cfg.argv = {"--print", "--append-system-prompt", "{prompt}"};  // {prompt} is a flag's value: no "--" is added
    CliRunRequest req{"--", "sonnet", dir.str()};
    req.disallowedTools = {"Task"};
    auto r = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r);
    CHECK(read_file(argvFile) ==
          "--print\n--append-system-prompt\n--\n--disallowedTools\nTask\n");  // flags after the value
}

TEST_CASE(
    "CliAgent: a flag whose value is \"--\" keeps it; the added flags go before the \"--\" that ends the options") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    cfg.argv = {"--sep", "--", "-p", "{prompt}"};  // "--" is the value of --sep, not the end of the options
    CliRunRequest req{"-rf everything", "sonnet", dir.str()};
    req.disallowedTools = {"Task"};
    auto r = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r);
    CHECK(read_file(argvFile) == "--sep\n--\n-p\n--disallowedTools\nTask\n--\n-rf everything\n");
    // the same with a prompt that is "--" too
    std::filesystem::remove(argvFile);  // the fake CLI appends
    req.prompt = "--";
    REQUIRE(CliAgent(cfg).run(req, nullptr, nullptr));
    CHECK(read_file(argvFile) == "--sep\n--\n-p\n--disallowedTools\nTask\n--\n--\n");
}

TEST_CASE("with_end_of_options: Claude Code and Codex get \"--\" before a positional {prompt}; other templates stay as "
          "written") {
    using V = std::vector<std::string>;
    CHECK(with_end_of_options(ProviderKind::ClaudeCode, {"-p", "{prompt}", "--model", "{model}"}) ==
          V{"-p", "--model", "{model}", "--", "{prompt}"});
    CHECK(with_end_of_options(ProviderKind::ClaudeCode, {"{prompt}"}) == V{"--", "{prompt}"});
    CHECK(with_end_of_options(ProviderKind::Codex, {"exec", "{prompt}", "--json"}) ==
          V{"exec", "--json", "--", "{prompt}"});
    // the value of a flag, a template that already ends its options, a prompt inside an element, stdin, a generic CLI
    CHECK(with_end_of_options(ProviderKind::Codex, {"exec", "--ask", "{prompt}"}) == V{"exec", "--ask", "{prompt}"});
    CHECK(with_end_of_options(ProviderKind::ClaudeCode, {"-p", "--", "{prompt}"}) == V{"-p", "--", "{prompt}"});
    // a "--" that is not right before {prompt} may be a flag's value: the prompt still gets its own "--"
    CHECK(with_end_of_options(ProviderKind::ClaudeCode, {"--sep", "--", "-p", "{prompt}"}) ==
          V{"--sep", "--", "-p", "--", "{prompt}"});
    CHECK(with_end_of_options(ProviderKind::ClaudeCode, {"--prompt={prompt}"}) == V{"--prompt={prompt}"});
    CHECK(with_end_of_options(ProviderKind::ClaudeCode, {"-p", "--model", "{model}"}) == V{"-p", "--model", "{model}"});
    CHECK(with_end_of_options(ProviderKind::GenericCli, {"sh", "{prompt}"}) == V{"sh", "{prompt}"});
    // the built-in templates send the prompt on standard input: nothing to move, and they stay as they are
    for (ProviderKind k : {ProviderKind::ClaudeCode, ProviderKind::Codex}) {
        const V builtIn = default_cli_argv(k);
        CHECK(std::find(builtIn.begin(), builtIn.end(), "{prompt}") == builtIn.end());
        CHECK(with_end_of_options(k, builtIn) == builtIn);
    }
}

TEST_CASE("expand_cli_argv: placeholders are expanded in one pass; empty optional ones drop their flag") {
    CliRunRequest req{"use {model} in {project} with {session}", "", "/proj/{prompt}"};
    const auto out = expand_cli_argv({"--ask", "{prompt}", "--model", "{model}", "--dir", "{project}", "x{session}y"},
                                     req, "/cfg/{model}.json", "factoria");
    CHECK(out ==
          std::vector<std::string>{"--ask", "use {model} in {project} with {session}", "--dir", "/proj/{prompt}"});
    const auto mcp = expand_cli_argv({"--mcp", "{mcp_config}", "{factoria}"}, req, "/cfg/{model}.json", "fa {prompt}");
    CHECK(mcp == std::vector<std::string>{"--mcp", "/cfg/{model}.json", "fa {prompt}"});
    // a plugin folder whose name holds a placeholder is passed as it is, once per folder after its flag
    const auto plugins = expand_cli_argv({"--plugin", "{plugin_dirs}"}, req, "", "factoria", "", {"/a/{model}", "/b"});
    CHECK(plugins == std::vector<std::string>{"--plugin", "/a/{model}", "--plugin", "/b"});
}

namespace {
std::vector<std::filesystem::path> run_files(const std::filesystem::path& project, const std::string& prefix) {
    std::vector<std::filesystem::path> out;
    std::error_code ec;
    for (const auto& e : std::filesystem::directory_iterator(project / ".factoria" / "ai", ec))
        if (fa::fs::path_to_utf8(e.path().filename()).rfind(prefix, 0) == 0) out.push_back(e.path());
    return out;
}
}  // namespace

TEST_CASE(
    "claude-code agent: the MCP config is a private file of each run, deleted when the run ends, also when it fails") {
    TempDir dir, scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    // Seen from the CLI while it runs: its file is there, owner-only.
    std::vector<std::string> seen;
    CliRunRequest req{"x", "", dir.str()};
    req.onStart = [&](long long) {
        for (const auto& p : run_files(dir.path, "fa-run-mcp-claude-code-")) {
            seen.push_back(p.filename().string());
            CHECK((std::filesystem::status(p).permissions() & std::filesystem::perms::group_all) ==
                  std::filesystem::perms::none);
            CHECK((std::filesystem::status(p).permissions() & std::filesystem::perms::others_all) ==
                  std::filesystem::perms::none);
        }
    };
    REQUIRE(CliAgent(cfg).run(req, nullptr, nullptr));
    REQUIRE(CliAgent(cfg).run(req, nullptr, nullptr));
    REQUIRE(seen.size() == 2);
    CHECK(seen[0] != seen[1]);  // a name of its own each run: runs of other chats may run at the same time
    CHECK(run_files(dir.path, "fa-run-mcp-").empty());
    // a CLI that crashes, and a run that is cancelled, leave nothing either
    cfg.env["FAKE_MODE"] = "crash";
    auto crashed = CliAgent(cfg).run(req, nullptr, nullptr);
    CHECK((!crashed || !crashed->ok));
    CHECK(run_files(dir.path, "fa-run-mcp-").empty());
    cfg.env["FAKE_MODE"] = "slow";
    CancelFlag cancel{true};
    auto cancelled = CliAgent(cfg).run(req, nullptr, &cancel);
    REQUIRE(cancelled);
    CHECK(cancelled->cancelled);
    CHECK(run_files(dir.path, "fa-run-mcp-").empty());
}

TEST_CASE(
    "claude-code agent: an MCP config another program holds open at the end is reported, kept, and swept a day later") {
    TempDir dir, scratch;
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = (scratch.path / "argv.txt").string();
    const bool wasOn = fs::windows_rules();
    fs::set_windows_rules(true);  // a file open through ReadStream cannot be deleted, as on Windows
    std::optional<fs::ReadStream> holder;
    CliRunRequest req{"x", "", dir.str()};
    req.onStart = [&](long long) {
        const auto files = run_files(dir.path, "fa-run-mcp-claude-code-");
        CHECK(files.size() == 1);
        if (!files.empty()) holder.emplace(files[0]);
    };
    auto r = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r);
    CHECK(r->ok);  // the run itself went fine
    auto left = run_files(dir.path, "fa-run-mcp-claude-code-");
    REQUIRE(left.size() == 1);  // still held: it stays (the log says so)
    holder.reset();
    fs::set_windows_rules(wasOn);
    // A later run sweeps it once it is a day old; a younger one (another run's) stays.
    std::filesystem::last_write_time(left[0], std::filesystem::file_time_type::clock::now() - std::chrono::hours(25));
    const auto young = dir.path / ".factoria" / "ai" / "fa-run-mcp-other-1-2-3.json";
    std::ofstream(young) << "{}";
    // A day-old file that is not a run's (no fa-run- prefix) is never touched.
    const auto foreign = dir.path / ".factoria" / "ai" / "mcp-notes.json";
    std::ofstream(foreign) << "{}";
    std::filesystem::last_write_time(foreign, std::filesystem::file_time_type::clock::now() - std::chrono::hours(48));
    // 0.19.0 named its run files without the prefix: a day-old one goes too, a young one stays, and names that only look
    // alike (no provider and two numbers) are never touched.
    const auto aiDir = dir.path / ".factoria" / "ai";
    const auto oldMcp = aiDir / "mcp-claude-code-123456-0.json";
    const auto oldSettings = aiDir / "settings-claude-code-123456-1.json";
    const auto oldSkills = aiDir / "ext-skills-claude-code-123456-2";
    const auto youngLegacy = aiDir / "settings-claude-code-999-3.json";
    const auto lookalike = aiDir / "settings-1-2.json";
    const auto userSettings = aiDir / "settings.json";
    std::filesystem::create_directories(oldSkills / "skills");
    std::ofstream(oldSkills / "skills" / "SKILL.md") << "x";
    for (const auto& p : {oldMcp, oldSettings, youngLegacy, lookalike, userSettings}) std::ofstream(p) << "{}";
    for (const auto& p : {oldMcp, oldSettings, oldSkills / "skills" / "SKILL.md", oldSkills / "skills", oldSkills,
                          lookalike, userSettings})
        std::filesystem::last_write_time(p, std::filesystem::file_time_type::clock::now() - std::chrono::hours(48));
    req.onStart = nullptr;
    REQUIRE(CliAgent(cfg).run(req, nullptr, nullptr));
    CHECK_FALSE(std::filesystem::exists(left[0]));
    CHECK(std::filesystem::exists(young));
    CHECK(std::filesystem::exists(foreign));
    CHECK_FALSE(std::filesystem::exists(oldMcp));
    CHECK_FALSE(std::filesystem::exists(oldSettings));
    CHECK_FALSE(std::filesystem::exists(oldSkills));
    CHECK(std::filesystem::exists(youngLegacy));
    CHECK(std::filesystem::exists(lookalike));
    CHECK(std::filesystem::exists(userSettings));
}

TEST_CASE("claude-code agent: --disallowedTools carries the tools a role must not have, as one argument") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    CliRunRequest req{"Review it", "opus", dir.str()};
    req.disallowedTools = {"Agent", "Task", "Edit", "mcp__factoria__scene_spawn"};
    req.readOnly = true;
    auto r = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    const std::string argv = read_file(argvFile);
    CHECK(argv.find("--disallowedTools\nAgent,Task,Edit,mcp__factoria__scene_spawn\n") != std::string::npos);
    CHECK(argv.find("--allowedTools\nmcp__factoria\n") != std::string::npos);  // the deny list wins over the allow list
}

TEST_CASE(
    "apply_role_restrictions: Claude Code and Codex are restricted, other CLIs and unrestricted runs are left alone") {
    CliRunRequest req{"x", "m", "/p"};
    std::vector<std::string> plain = {"-p", "--model", "m"};
    auto untouched = plain;
    apply_role_restrictions(ProviderKind::ClaudeCode, true, req, untouched);
    CHECK(untouched == plain);  // no disallowed tools, nothing added

    req.disallowedTools = {"Agent", "Task"};
    auto claude = plain;
    apply_role_restrictions(ProviderKind::ClaudeCode, true, req, claude);
    CHECK(claude == std::vector<std::string>{"-p", "--model", "m", "--disallowedTools", "Agent,Task"});
    auto generic = plain;
    apply_role_restrictions(ProviderKind::GenericCli, true, req, generic);
    CHECK(generic == plain);

    // Codex, read-only role, built-in argv: its sandbox and a read-only FactorIA MCP server
    req.readOnly = true;
    std::vector<std::string> codex = {"exec", "--json", "-c",
                                      "mcp_servers.factoria.args=[\"mcp\",\"--project\",\"/p\"]", "-"};
    apply_role_restrictions(ProviderKind::Codex, true, req, codex);
    CHECK(codex == std::vector<std::string>{"exec", "--json", "-c",
                                            "mcp_servers.factoria.args=[\"mcp\",\"--read-only\",\"--project\",\"/p\"]",
                                            "--sandbox", "read-only", "-"});
    // not read-only, or the user's own argv: untouched
    CliRunRequest open{"x", "m", "/p"};
    auto codexOpen = std::vector<std::string>{"exec", "-"};
    apply_role_restrictions(ProviderKind::Codex, true, open, codexOpen);
    CHECK(codexOpen == std::vector<std::string>{"exec", "-"});
    auto custom = std::vector<std::string>{"exec", "-"};
    apply_role_restrictions(ProviderKind::Codex, false, req, custom);
    CHECK(custom == std::vector<std::string>{"exec", "-"});
}

TEST_CASE("AgentSession: a Claude Code orchestrator has Agent and Task switched off, a reviewer cannot edit") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    AiConfig cfg = default_config();
    cfg.providers["claude-code"].command = script("fake_claude.sh");
    cfg.providers["claude-code"].env["FAKE_ARGV_FILE"] = argvFile;
    for (const char* role : {"orchestrator", "reviewer"}) cfg.roles[role].provider = "claude-code";
    CommandRegistry registry = make_registry();
    CommandInfo spawn;
    spawn.name = "scene.spawn";
    spawn.summary = "Spawn.";
    spawn.readOnly = false;
    registry.add(spawn, [](const Json&) { return Json::object(); });
    {
        SessionOptions so;
        so.projectDir = dir.str();
        AgentSession s(registry, cfg, so);
        REQUIRE(s.run("Make a game").ok);
        const std::string argv = read_file(argvFile);
        const std::size_t at = argv.find("--disallowedTools\n");
        REQUIRE(at != std::string::npos);
        const std::string list = argv.substr(at + 18, argv.find('\n', at + 18) - (at + 18));
        CHECK(list.find("Agent") != std::string::npos);
        CHECK(list.find("Task") != std::string::npos);
        CHECK(list.find("mcp__factoria__ai_review") != std::string::npos);
        CHECK(list.find("mcp__factoria__ai_run") == std::string::npos);  // the orchestrator delegates with it
        CHECK(list.find("Edit") == std::string::npos);
    }
    std::filesystem::remove(argvFile);
    {
        SessionOptions so;
        so.projectDir = dir.str();
        so.role = "reviewer";
        so.allowDelegation = false;
        AgentSession s(registry, cfg, so);
        REQUIRE(s.run("Review the game").ok);
        const std::string argv = read_file(argvFile);
        const std::size_t at = argv.find("--disallowedTools\n");
        REQUIRE(at != std::string::npos);
        const std::string list = argv.substr(at + 18, argv.find('\n', at + 18) - (at + 18));
        for (const char* t : {"Edit", "Write", "Bash", "mcp__factoria__scene_spawn", "mcp__factoria__ai_run"})
            CHECK_MESSAGE(list.find(t) != std::string::npos, t);
    }
}

TEST_CASE("AgentSession: the asset sites reach Claude Code as WebFetch rules, onlyListed also switches WebSearch off") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    AiConfig cfg = default_config();
    cfg.providers["claude-code"].command = script("fake_claude.sh");
    cfg.providers["claude-code"].env["FAKE_ARGV_FILE"] = argvFile;
    for (const char* role : {"orchestrator", "worker"}) cfg.roles[role].provider = "claude-code";
    cfg.assetSources.images = {{"https://opengameart.org/art-search", "CC0 packs"}};
    CommandRegistry registry = make_registry();
    const auto run = [&](bool onlyListed) {
        std::filesystem::remove(argvFile);
        cfg.assetSources.onlyListed = onlyListed;
        SessionOptions so;
        so.projectDir = dir.str();
        AgentSession s(registry, cfg, so);
        REQUIRE(s.run("Find a tileset").ok);
        const std::string argv = read_file(argvFile);
        const auto value_of = [&](const std::string& flag) {
            const std::size_t at = argv.find(flag + "\n");
            REQUIRE(at != std::string::npos);
            const std::size_t from = at + flag.size() + 1;
            return argv.substr(from, argv.find('\n', from) - from);
        };
        return std::pair{value_of("--allowedTools"), value_of("--disallowedTools")};
    };
    const auto [allowed, disallowed] = run(false);
    CHECK(allowed == "mcp__factoria,WebFetch(domain:opengameart.org),WebFetch(domain:www.opengameart.org)");
    CHECK(disallowed.find("WebSearch") == std::string::npos);
    const auto [allowedOnly, disallowedOnly] = run(true);
    CHECK(allowedOnly == allowed);
    CHECK(disallowedOnly.find("WebSearch") != std::string::npos);
    CHECK(disallowedOnly.find("Agent") != std::string::npos);
    // no site, no change to the arguments
    cfg.assetSources = {};
    const auto [plainAllowed, plainDisallowed] = run(false);
    CHECK(plainAllowed == "mcp__factoria");
    CHECK(plainDisallowed.find("WebSearch") == std::string::npos);
}

TEST_CASE("claude-code agent: not logged in gives an actionable error") {
    TempDir dir;
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_MODE"] = "notloggedin";
    auto r = CliAgent(cfg).run({"x", "", dir.str()}, nullptr, nullptr);
    REQUIRE(r);
    CHECK_FALSE(r->ok);
    CHECK(r->error.find("not logged in") != std::string::npos);
    CHECK(r->hint.find("claude") != std::string::npos);
    CHECK(r->hint.find("npm i -g @anthropic-ai/claude-code") != std::string::npos);
}

TEST_CASE("claude-code agent: crash surfaces stderr, missing CLI explains how to install") {
    TempDir dir;
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_MODE"] = "crash";
    auto r = CliAgent(cfg).run({"x", "", dir.str()}, nullptr, nullptr);
    REQUIRE(r);
    CHECK_FALSE(r->ok);
    CHECK(r->exitCode == 3);
    CHECK(r->error.find("boom: something exploded") != std::string::npos);

    ProviderConfig missing = default_config().providers["claude-code"];
    missing.command = "definitely-not-installed-claude";
    auto m = CliAgent(missing).run({"x", "", dir.str()}, nullptr, nullptr);
    REQUIRE_FALSE(m.ok());
    CHECK(m.error().message.find("not found") != std::string::npos);
    CHECK(m.error().hint.find("npm i -g @anthropic-ai/claude-code") != std::string::npos);
    CHECK(m.error().hint.find("log in") != std::string::npos);
    ProviderConfig codex = default_config().providers["codex"];
    codex.command = "definitely-not-installed-codex";
    auto c = CliAgent(codex).run({"x", "", dir.str()}, nullptr, nullptr);
    REQUIRE_FALSE(c.ok());
    CHECK(c.error().hint.find("@openai/codex") != std::string::npos);
}

TEST_CASE("claude-code agent: cancellation kills the CLI") {
    TempDir dir;
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_MODE"] = "slow";
    CancelFlag cancel{false};
    std::thread t([&] {
        std::this_thread::sleep_for(std::chrono::milliseconds(400));
        cancel = true;
    });
    auto t0 = std::chrono::steady_clock::now();
    auto r = CliAgent(cfg).run({"x", "", dir.str()}, nullptr, &cancel);
    t.join();
    REQUIRE(r);
    CHECK(r->cancelled);
    CHECK_FALSE(r->ok);
    CHECK(std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count() < 15);
}

TEST_CASE("codex agent: JSON events and codex argv") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = default_config().providers["codex"];
    cfg.command = script("fake_codex.sh");
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    std::vector<AgentEvent> events;
    auto r =
        CliAgent(cfg).run({"Fix bug", "gpt-x", dir.str()}, [&](const AgentEvent& e) { events.push_back(e); }, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    CHECK(r->finalText == "Validated the project.");
    CHECK(r->usage.outputTokens == 40);
    CHECK(r->usage.cacheReadTokens == 100);
    CHECK(r->usage.inputTokens == 200);
    std::string tools;
    for (auto& e : events)
        if (e.type == AgentEvent::Type::ToolStart) tools += e.toolName;
    CHECK(tools == "project_validate");
    std::string argv = read_file(argvFile);
    CHECK(argv.find("exec\n--json\n-m\ngpt-x\n-c\nmcp_servers.factoria.command=\"factoria\"\n-c\n") == 0);
    CHECK(argv.find("mcp_servers.factoria.args=[\"mcp\",\"--project\",\"" + dir.str() + "\"]") != std::string::npos);
    CHECK(argv.rfind("-\nstdin:Fix bug\n") == argv.size() - std::string("-\nstdin:Fix bug\n").size());
}

TEST_CASE("generic-cli: placeholders, raw text passthrough") {
    TempDir dir, scratch;
    std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg;
    cfg.name = "my-agent";
    cfg.kind = ProviderKind::GenericCli;
    cfg.command = "sh";
    cfg.argv = {"-c", "echo \"got: $1 in $2\"; echo second", "sh", "{prompt}", "{project}"};
    std::vector<AgentEvent> events;
    auto r = CliAgent(cfg).run({"do thing", "", dir.str()}, [&](const AgentEvent& e) { events.push_back(e); }, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    CHECK(r->finalText == "got: do thing in " + dir.str() + "\nsecond\n");
    (void)argvFile;
}

#include "fa/ai/session.h"

TEST_CASE("AgentSession with a CLI provider forwards the CLI's events") {
    TempDir dir;
    CommandRegistry registry = make_registry();
    AiConfig cfg = default_config();
    cfg.providers["claude-code"].command = script("fake_claude.sh");
    cfg.roles["orchestrator"] = {"claude-code", "sonnet", "", 0};
    SessionOptions so;
    so.projectDir = dir.str();
    AgentSession session(registry, cfg, so);
    std::vector<AgentEvent> events;
    session.set_event_handler([&](const AgentEvent& e) { events.push_back(e); });
    auto r = session.run("Do it");
    CHECK(r.ok);
    CHECK(r.finalText == "Done: project is valid.");
    CHECK(r.costUsd == doctest::Approx(0.0123));
    CHECK(r.usage.outputTokens == 20);
    bool sawTool = false, sawDone = false;
    for (auto& e : events) {
        sawTool = sawTool || (e.type == AgentEvent::Type::ToolStart && e.toolName == "mcp__factoria__project_validate");
        sawDone = sawDone || e.type == AgentEvent::Type::Done;
    }
    CHECK(sawTool);
    CHECK(sawDone);
    REQUIRE_FALSE(r.transcriptPath.empty());

    // login problem is reported through the session with the hint
    cfg.providers["claude-code"].env["FAKE_MODE"] = "notloggedin";
    AgentSession s2(registry, cfg, so);
    auto bad = s2.run("Do it");
    CHECK_FALSE(bad.ok);
    CHECK(bad.hint.find("claude") != std::string::npos);
}

#endif  // !_WIN32

// ---------------------------------------------------------------------------------------------------------------------
// Conversations through the fake claude CLI (fake_claude.sh on POSIX, fake_claude.cmd on Windows): what is sent on
// stdin, what argv a follow-up gets, what the usage events carry. Both fakes record one block per invocation: the argv,
// one argument per line, then "stdin:<what the CLI was sent>".

namespace {

std::string fake_claude_path() {
#ifdef _WIN32
    return std::filesystem::path(std::string(FA_AI_FIXTURES) + "/fake_claude.cmd").make_preferred().string();
#else
    return std::string(FA_AI_FIXTURES) + "/fake_claude.sh";
#endif
}

struct Recorded {
    std::vector<std::string> argv;
    std::string stdinText;
    bool has(const std::string& a) const { return std::find(argv.begin(), argv.end(), a) != argv.end(); }
    bool has_pair(const std::string& a, const std::string& b) const {
        for (std::size_t i = 0; i + 1 < argv.size(); ++i)
            if (argv[i] == a && argv[i + 1] == b) return true;
        return false;
    }
};

// A one-line stdin ends an invocation. (Multi-line text prompts are read with read_file instead.)
std::vector<Recorded> parse_recorded(const std::string& file) {
    std::vector<Recorded> out;
    Recorded cur;
    std::string text = read_file(file);
    std::size_t pos = 0;
    while (pos < text.size()) {
        std::size_t nl = text.find('\n', pos);
        if (nl == std::string::npos) nl = text.size();
        std::string line = text.substr(pos, nl - pos);
        if (!line.empty() && line.back() == '\r') line.pop_back();  // the Windows fake writes CRLF
        pos = nl + 1;
        if (line.rfind("stdin:", 0) == 0) {
            cur.stdinText = line.substr(6);
            out.push_back(std::move(cur));
            cur = {};
        } else {
            cur.argv.push_back(line);
        }
    }
    return out;
}

// 1x1 PNG
constexpr const char* kTinyPng =
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";

std::string write_tiny_png(const std::filesystem::path& file) {
    auto bytes = fa::base64_decode(kTinyPng);
    std::ofstream(file, std::ios::binary)
        .write(reinterpret_cast<const char*>(bytes.data()), static_cast<std::streamsize>(bytes.size()));
    return file.string();
}

}  // namespace

TEST_CASE("claude-code CLI: stopWhen sees the live usage and kills the CLI when the limit is crossed") {
    TempDir dir;
    ProviderConfig cfg = default_config().providers["claude-code"];
    cfg.command = fake_claude_path();
    cfg.env["FAKE_MODE"] = "spend";
    CliRunRequest req;
    req.prompt = "go";
    req.projectDir = dir.str();
    double seenCost = 0;
    u64 seenTokens = 0;
    bool seenEstimate = false;
    req.stopWhen = [&](const Usage& u, double cost, bool estimate) {
        seenCost = cost;
        seenTokens = u.total();
        seenEstimate = estimate;
        return u.total() >= 2000;  // after the first call (1100 tokens) it goes on, after the second (2200) it stops
    };
    const auto start = std::chrono::steady_clock::now();
    auto r = CliAgent(cfg).run(req, [](const AgentEvent&) {}, nullptr);
    REQUIRE(r);
    CHECK(r->cancelled);
    CHECK_FALSE(r->ok);
    CHECK(std::chrono::steady_clock::now() - start < std::chrono::seconds(20));  // not the fake's 30 s of silence
    CHECK(seenTokens == 2200);
    CHECK(seenEstimate);
    CHECK(seenCost == doctest::Approx(2 * (1000 * 2.0 + 100 * 10.0) / 1e6));
    CHECK(r->costIsEstimate);
    CHECK(r->usage.total() == 2200);
}

TEST_CASE("claude-code CLI: stdin is stream-json with the images; a follow-up resumes; usage events") {
    TempDir dir, scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = default_config().providers["claude-code"];
    cfg.command = fake_claude_path();
    cfg.env["FAKE_ARGV_FILE"] = argvFile;

    CliRunRequest req;
    req.prompt = "Make a game";
    req.model = "sonnet";
    req.projectDir = dir.str();
    req.images = {{"image/png", "QUJD"}};
    std::vector<AgentEvent> events;
    auto r = CliAgent(cfg).run(req, [&](const AgentEvent& e) { events.push_back(e); }, nullptr);
    REQUIRE(r);
    CHECK(r->ok);
    CHECK(r->sessionId == "sess-1");
    auto recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK(recs[0].has_pair("--input-format", "stream-json"));
    CHECK_FALSE(recs[0].has("--resume"));  // the first message has nothing to resume
    Json msg = Json::parse(recs[0].stdinText);
    CHECK(msg["type"] == "user");
    CHECK(msg["message"]["content"][0]["text"] == "Make a game");
    CHECK(msg["message"]["content"][1]["source"]["media_type"] == "image/png");
    CHECK(msg["message"]["content"][1]["source"]["data"] == "QUJD");

    // plan windows, context in use, and the window size come out as Usage events
    const AgentEvent* limits = nullptr;
    const AgentEvent* context = nullptr;
    u64 window = 0;
    for (const auto& e : events) {
        if (e.type != AgentEvent::Type::Usage) continue;
        if (!e.limits.empty()) limits = &e;
        if (e.contextTokens > 0 && !context) context = &e;
        window = std::max(window, e.contextWindow);
    }
    REQUIRE(limits);
    REQUIRE(limits->limits.size() == 2);
    CHECK(limits->limits[0].name == "five_hour");
    CHECK(limits->limits[0].usedFraction == doctest::Approx(0.06));
    CHECK(limits->limits[1].name == "seven_day");
    REQUIRE(context);
    CHECK(context->contextTokens == 5002);  // 2 + 1000 + 4000
    CHECK(window == 1000000);

    // follow-up: --resume <id>, no picture
    std::filesystem::remove(argvFile);
    req.sessionId = r->sessionId;
    req.images.clear();
    req.prompt = "Now add a coin";
    auto r2 = CliAgent(cfg).run(req, nullptr, nullptr);
    REQUIRE(r2);
    CHECK(r2->ok);
    recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK(recs[0].has_pair("--resume", "sess-1"));
    CHECK(Json::parse(recs[0].stdinText)["message"]["content"].size() == 1);
}

TEST_CASE(
    "AgentSession with the Claude CLI: follow-ups resume and send only the task; each message reports its own cost") {
    TempDir dir, scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    CommandRegistry registry = make_registry();
    AiConfig cfg = default_config();
    cfg.providers["claude-code"].command = fake_claude_path();
    cfg.providers["claude-code"].env["FAKE_ARGV_FILE"] = argvFile;
    cfg.roles["orchestrator"] = {"claude-code", "sonnet", "", 0};
    std::vector<AgentEvent> events;
    auto run = [&](const std::string& task, const Conversation& conv, const std::vector<std::string>& images = {}) {
        SessionOptions so;
        so.projectDir = dir.str();
        so.projectInTrustRecord = [] { return true; };  // a recorded project: a session is resumed only in one
        so.conversation = conv;
        AgentSession s(registry, cfg, so);
        s.set_event_handler([&](const AgentEvent& e) { events.push_back(e); });
        return s.run(task, images);
    };

    SessionResult r1 = run("Make a game", {});
    REQUIRE(r1.ok);
    CHECK(r1.conversation.key == "claude-code");
    CHECK(r1.conversation.cliSessionId == "sess-1");
    CHECK(r1.conversation.cliCostUsd == doctest::Approx(0.0123));
    CHECK(r1.costUsd == doctest::Approx(0.0123));
    auto recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK_FALSE(recs[0].has("--resume"));
    std::string first = Json::parse(recs[0].stdinText)["message"]["content"][0]["text"].get<std::string>();
    CHECK(first.find("FactorIA engine guide") != std::string::npos);  // the first message carries the system prompt
    CHECK(first.find("# Task\nMake a game") != std::string::npos);
    CHECK(first.find("Use ai_run {role, task}") != std::string::npos);  // the CLI orchestrator delegates over MCP

    // Claude Code reports the running total of a resumed session: this message costs the difference
    std::filesystem::remove(argvFile);
    cfg.providers["claude-code"].env["FAKE_COST"] = "0.0200";
    events.clear();
    SessionResult r2 = run("Add a coin", r1.conversation);
    REQUIRE(r2.ok);
    CHECK(r2.costUsd == doctest::Approx(0.0077));
    CHECK(r2.conversation.cliCostUsd == doctest::Approx(0.02));
    CHECK(r2.conversation.cliSessionId == "sess-1");
    recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK(recs[0].has_pair("--resume", "sess-1"));
    CHECK(Json::parse(recs[0].stdinText)["message"]["content"][0]["text"] == "Add a coin");  // only the task
    const AgentEvent* lastUsage = nullptr;
    for (const auto& e : events) {
        if (e.type == AgentEvent::Type::Usage && e.usage.total() > 0) lastUsage = &e;
    }
    REQUIRE(lastUsage);
    CHECK(lastUsage->costUsd == doctest::Approx(0.0077));  // the event agrees with the result

    // a picture goes with the message
    std::filesystem::remove(argvFile);
    SessionResult r3 = run("Look", r2.conversation, {write_tiny_png(dir.path / "pic.png")});
    REQUIRE(r3.ok);
    recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK(Json::parse(recs[0].stdinText)["message"]["content"][1]["source"]["data"] == kTinyPng);

    // a conversation of another provider is not resumed
    std::filesystem::remove(argvFile);
    Conversation foreign = r3.conversation;
    foreign.key = "codex";
    SessionResult r4 = run("Hello", foreign);
    REQUIRE(r4.ok);
    recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK_FALSE(recs[0].has("--resume"));
    CHECK(Json::parse(recs[0].stdinText)["message"]["content"][0]["text"].get<std::string>().find("# Task\nHello") !=
          std::string::npos);
    CHECK(r4.conversation.key == "claude-code");

    // the CLI forgot the session: carry on in a new one and say so
    std::filesystem::remove(argvFile);
    cfg.providers["claude-code"].env["FAKE_MODE"] = "resume_fails";
    events.clear();
    SessionResult r5 = run("Again", r2.conversation);
    REQUIRE(r5.ok);
    CHECK(r5.conversation.cliSessionId == "sess-1");
    recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 2);
    CHECK(recs[0].has("--resume"));
    CHECK_FALSE(recs[1].has("--resume"));
    CHECK(Json::parse(recs[1].stdinText)["message"]["content"][0]["text"].get<std::string>().find("# Task\nAgain") !=
          std::string::npos);
    bool told = false;
    for (const auto& e : events)
        told = told || (e.type == AgentEvent::Type::Info && e.text.find("could not be resumed") != std::string::npos);
    CHECK(told);
    CHECK(r5.costUsd == doctest::Approx(0.02));  // the fresh session's own total
}

TEST_CASE("Claude Code gets the role's context limit as its auto-compact window, and it is shown as the window") {
    TempDir dir, scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    CommandRegistry registry = make_registry();
    AiConfig cfg = default_config();
    cfg.providers["claude-code"].command = fake_claude_path();
    cfg.providers["claude-code"].env["FAKE_ARGV_FILE"] = argvFile;
    cfg.roles["orchestrator"] = {"claude-code", "sonnet", "", 0, 400000};
    SessionOptions so;
    so.projectDir = dir.str();
    AgentSession s(registry, cfg, so);
    u64 window = 0;
    s.set_event_handler([&](const AgentEvent& e) {
        if (e.type == AgentEvent::Type::Usage && e.contextWindow) window = e.contextWindow;
    });
    REQUIRE(s.run("Hello").ok);
    auto recs = parse_recorded(argvFile);
    REQUIRE(recs.size() == 1);
    CHECK(recs[0].has("compact-window:400000"));
    CHECK(window == 400000);  // the fake reports a 1M model window
}

TEST_CASE("images reach a CLI without stream-json input as file paths in the prompt") {
    TempDir dir, scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    CommandRegistry registry = make_registry();
    AiConfig cfg = default_config();
    ProviderConfig& cc = cfg.providers["claude-code"];
    cc.command = fake_claude_path();
    cc.env["FAKE_ARGV_FILE"] = argvFile;
    cc.argv = {"-p", "--output-format", "stream-json", "--verbose"};  // no --input-format: stdin is plain text
    cfg.roles["orchestrator"] = {"claude-code", "sonnet", "", 0};
    const std::string pic = write_tiny_png(dir.path / "shot.png");
    SessionOptions so;
    so.projectDir = dir.str();
    AgentSession s(registry, cfg, so);
    auto r = s.run("Fix what the picture shows", {pic});
    REQUIRE(r.ok);
    std::string raw;
    for (char c : read_file(argvFile))
        if (c != '\r') raw += c;
    CHECK(raw.find("-p\n--output-format\nstream-json\n--verbose\n") == 0);  // no --input-format, no --resume
    CHECK(raw.find("Fix what the picture shows\n\nAttached images (read them): " + pic) != std::string::npos);
    CHECK(raw.find("\"type\":\"user\"") == std::string::npos);  // plain text, not a JSON message
    CHECK(r.conversation.cliSessionId.empty());                 // this template cannot resume
}

TEST_CASE("list_models: Claude Code answers the initialize request; the hook line before it is skipped") {
    TempDir scratch;
    const std::string argvFile = (scratch.path / "argv.txt").string();
    ProviderConfig cfg = default_config().providers["claude-code"];
    cfg.command = fake_claude_path();
    cfg.env["FAKE_MODE"] = "models";
    cfg.env["FAKE_ARGV_FILE"] = argvFile;
    cfg.env["FAKE_HANG"] = "1";  // the fake keeps running after its answer: it must be killed, not waited for
    const auto start = std::chrono::steady_clock::now();
    auto models = list_models(cfg);
    CHECK(std::chrono::steady_clock::now() - start < std::chrono::seconds(20));
    REQUIRE(models);
    REQUIRE(models->size() == 3);
    CHECK((*models)[0].id == "default");
    CHECK((*models)[0].name == "Default recommended");
    CHECK((*models)[0].description == "Opus 5.5 with 1M context");
    CHECK((*models)[0].resolved == "claude-opus-5-5");
    CHECK((*models)[1].id == "sonnet");
    CHECK((*models)[1].resolved == "claude-sonnet-5-5");
    CHECK((*models)[2].id == "claude-haiku-4-5-20251001");
    CHECK((*models)[2].resolved.empty());
    std::string raw;
    for (char c : read_file(argvFile))
        if (c != '\r') raw += c;
    CHECK(raw.find("-p\n--input-format\nstream-json\n--output-format\nstream-json\n--verbose\n") == 0);
    CHECK(raw.find("--model") == std::string::npos);  // no model call: only the initialize request

    ProviderConfig missing = default_config().providers["claude-code"];
    missing.command = "definitely-not-an-installed-claude";
    auto none = list_models(missing);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("was not found in PATH") != std::string::npos);
    CHECK(none.error().hint.find("npm i -g @anthropic-ai/claude-code") != std::string::npos);

    // A CLI that does not answer (here: the plain run script, no initialize reply) is an error that says to update it.
    cfg.env.erase("FAKE_MODE");
    cfg.env.erase("FAKE_HANG");
    auto silent = list_models(cfg);
    REQUIRE_FALSE(silent.ok());
    CHECK(silent.error().message.find("did not list its models") != std::string::npos);
    CHECK(silent.error().hint.find("Update Claude Code") != std::string::npos);
}

#ifndef _WIN32
TEST_CASE("list_models: a Claude Code that is not logged in says so") {
    ProviderConfig cfg = claude_cfg();
    cfg.env["FAKE_MODE"] = "notloggedin";
    auto models = list_models(cfg);
    REQUIRE_FALSE(models.ok());
    CHECK(models.error().message.find("not logged in") != std::string::npos);
    CHECK(models.error().hint.find("claude") != std::string::npos);
}

TEST_CASE("AgentSession: every transcript line of a CLI agent has a time and tool_end says how long the tool ran") {
    TempDir dir;
    AiConfig cfg = default_config();
    cfg.providers["claude-code"].command = script("fake_claude.sh");
    for (const char* role : {"orchestrator"}) cfg.roles[role].provider = "claude-code";
    CommandRegistry registry = make_registry();
    SessionOptions so;
    so.projectDir = dir.str();
    AgentSession s(registry, cfg, so);
    auto r = s.run("Check the project");
    REQUIRE(r.ok);
    REQUIRE_FALSE(r.transcriptPath.empty());
    std::ifstream in(r.transcriptPath);
    std::string line;
    int lines = 0, toolEnds = 0;
    while (std::getline(in, line)) {
        Json j = Json::parse(line);
        ++lines;
        std::int64_t t = 0;
        CHECK_MESSAGE(parse_iso_utc_ms(j.value("t", std::string()), t), line);
        if (j.value("kind", "") == "tool_end") {
            ++toolEnds;
            CHECK(j.contains("ms"));
            CHECK(j["ms"].get<std::int64_t>() >= 0);
            CHECK(j["tool"] == "mcp__factoria__project_validate");
        }
    }
    CHECK(lines >= 4);
    CHECK(toolEnds == 1);
    // The command reads the newest session of the project.
    auto tl = session_timeline(dir.str(), "", 0);
    REQUIRE(tl);
    CHECK((*tl)["hasTimes"] == true);
}
#endif  // !_WIN32
