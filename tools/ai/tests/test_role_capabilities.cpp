// What each AI role may do (role_capabilities): the sets, the tools a role is offered, the refusal of a call outside the set and
// the environment that carries the set to the factoria a CLI agent starts.
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <map>
#include <sstream>
#include <string>

#include "fa/ai/cli_agent.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/screenshot_files.h"
#include "fa/tooling/asset_import.h"
#include "fa/tooling/audio_analysis.h"
#include "fa/tooling/tooling.h"
#include "test_common.h"

using namespace fa;
using namespace fa::ai;
using namespace fa::ai::test;

namespace {

bool contains(const std::vector<std::string>& v, const std::string& s) {
    return std::find(v.begin(), v.end(), s) != v.end();
}

std::vector<std::string> tool_names(const std::vector<ToolDef>& tools) {
    std::vector<std::string> out;
    for (const auto& t : tools) out.push_back(t.name);
    return out;
}

// scene.save (edits the project), the two filmstrips ({read,state} like the real ones: a play tool whose optional `path`
// is written only after require_capability(writeProject)) and "scene.export_anywhere", which writes outside the project
// (writeAnywhere). `ran` counts the handlers that ran, by command name.
CommandRegistry capability_registry(std::map<std::string, int>& ran) {
    CommandRegistry r;
    auto add = [&](const char* name, bool readOnly, CapabilitySet caps) {
        CommandInfo c;
        c.name = name;
        c.summary = name;
        c.readOnly = readOnly;
        c.capabilities = caps;
        if (std::string(name).find("filmstrip") != std::string::npos)
            c.inputSchema = Json::parse(R"({"type":"object","properties":{"path":{"type":"string"}}})");
        const std::string n = name;
        r.add(c, [&ran, n](const Json& args) {
            if (n.find("filmstrip") != std::string::npos && args.contains("path"))
                require_capability(Capability::WriteProject, n, "writing to the `path` you gave");
            ++ran[n];
            return Json::object();
        });
    };
    add("scene.save", false, {});  // derived: read, state, writeProject
    add("scene.list_entities", true, {});
    add("anim.filmstrip", false, CapabilitySet{Capability::Read, Capability::State});
    add("vfx.filmstrip", false, CapabilitySet{Capability::Read, Capability::State});
    add("anim.exposure", false, CapabilitySet{Capability::Read, Capability::State});
    add("game.screenshot_diff", false, CapabilitySet{Capability::Read, Capability::State});
    add("scene.diff", true, {});
    add("scene.export_anywhere", false, CapabilitySet{Capability::Read, Capability::WriteAnywhere});
    return r;
}

const CommandInfo* info_of(const CommandRegistry& reg, const char* name) {
    for (const CommandInfo* i : reg.list())
        if (i->name == name) return i;
    return nullptr;
}

}  // namespace

TEST_CASE("role capabilities: builders get the agent set, the critics only look and play, none ever more than that") {
    for (const char* role : {kRoleOrchestrator, kRoleWorker, kRoleFast, kRoleArtist, kRoleAudio})
        CHECK_MESSAGE(role_capabilities(role) == capability_sets::agent(), role);
    for (const char* role : {kRoleArtCritic, kRoleReviewer}) {
        const CapabilitySet set = role_capabilities(role);
        CHECK(set == CapabilitySet({Capability::Read, Capability::State}));
        CHECK(set == capability_sets::mcp_read_only());
        for (Capability c : {Capability::WriteProject, Capability::WriteAnywhere, Capability::Network,
                             Capability::Process, Capability::Spend, Capability::Publish})
            CHECK_FALSE(set.has(c));
    }
    CHECK(role_capabilities("nobody") == role_capabilities(kRoleReviewer));  // what cannot be read is not widened
    CHECK_FALSE(role_capabilities(kRoleWorker).has(Capability::WriteAnywhere));
    CHECK_FALSE(role_capabilities(kRoleWorker).has(Capability::Publish));
    // the words of a refusal come from a hint provider; an unknown role has none (the registry's generic hint)
    CHECK(role_denial_hint(kRoleReviewer) != nullptr);
    CHECK(role_denial_hint(kRoleWorker) != nullptr);
    CHECK(role_denial_hint("nobody") == nullptr);
}

TEST_CASE(
    "role capabilities: the filmstrips are play tools, scene.save is not, and a play tool must fit the critics' set") {
    std::map<std::string, int> ran;
    CommandRegistry reg = capability_registry(ran);
    for (const char* name : {"anim.filmstrip", "vfx.filmstrip", "anim.exposure"})
        CHECK_MESSAGE(is_read_only_tool(*info_of(reg, name)), name);
    CHECK_FALSE(is_read_only_tool(*info_of(reg, "scene.save")));
    CHECK_FALSE(is_read_only_tool(*info_of(reg, "scene.export_anywhere")));
    const auto ro = tool_names(tools_from_registry(reg, false, true));
    CHECK(contains(ro, "anim_filmstrip"));
    CHECK(contains(ro, "vfx_filmstrip"));
<<<<<<< HEAD
    CHECK(contains(ro, "anim_exposure"));
=======
    // The diffs are offered to the critics too: a play tool that only looks.
    CHECK(is_read_only_tool(*info_of(reg, "game.screenshot_diff")));
    CHECK(is_read_only_tool(*info_of(reg, "scene.diff")));
    CHECK(contains(ro, "game_screenshot_diff"));
    CHECK(contains(ro, "scene_diff"));
>>>>>>> m117/integrated
    CHECK_FALSE(contains(ro, "scene_save"));
    const auto rev = cli_disallowed_tools(reg, kRoleReviewer, false);
    CHECK_FALSE(contains(rev, "mcp__factoria__anim_filmstrip"));
    CHECK_FALSE(contains(rev, "mcp__factoria__vfx_filmstrip"));
    CHECK_FALSE(contains(rev, "mcp__factoria__anim_exposure"));
    CHECK(contains(rev, "mcp__factoria__scene_save"));
    // A play command that declares more than the critics may do (a process) is not a play command, whatever its name.
    CommandRegistry other;
    CommandInfo c;
    c.name = "anim.filmstrip";
    c.summary = "x";
    c.readOnly = false;
    c.capabilities = CapabilitySet{Capability::Read, Capability::Process};
    other.add(c, [](const Json&) { return Json::object(); });
    CHECK_FALSE(is_read_only_tool(*info_of(other, "anim.filmstrip")));
}

TEST_CASE("role capabilities: a CLI role is told to switch off what its set does not cover, builders included") {
    std::map<std::string, int> ran;
    CommandRegistry reg = capability_registry(ran);
    const auto worker = cli_disallowed_tools(reg, kRoleWorker, false);
    CHECK(contains(worker, "mcp__factoria__scene_export_anywhere"));  // writeAnywhere: the user's, not the agent's
    CHECK_FALSE(contains(worker, "mcp__factoria__scene_save"));
    CHECK_FALSE(contains(worker, "Edit"));
}

TEST_CASE(
    "role capabilities: a reviewer run cannot call scene.save, a worker run can but not a writeAnywhere command") {
    std::map<std::string, int> ran;
    CommandRegistry reg = capability_registry(ran);

    auto run_role = [&](const char* role, const std::vector<const char*>& toolNames) {
        TempDir dir;
        auto provider = std::make_shared<FakeProvider>();
        std::vector<ToolCall> calls;
        int n = 0;
        for (const char* t : toolNames) {
            ToolCall c;
            c.id = "t" + std::to_string(++n);
            c.name = t;
            calls.push_back(c);
        }
        provider->script = {tool_response(calls), text_response("Done.\n```json\n{\"score\":6}\n```")};
        AiConfig cfg = default_config();
        SessionOptions so;
        so.projectDir = dir.str();
        so.role = role;
        so.allowDelegation = false;
        AgentSession s(reg, cfg, so);
        s.set_provider_factory([&](const ProviderConfig&) -> Result<std::shared_ptr<ChatProvider>> {
            return std::static_pointer_cast<ChatProvider>(provider);
        });
        const auto result = s.run("go");
        CHECK(result.ok);
        return provider;
    };

    {  // the reviewer: scene_save is not even offered, and the forced call is refused and does not run
        auto p = run_role(kRoleReviewer, {"scene_save"});
        REQUIRE(p->requests.size() == 2);
        CHECK_FALSE(contains(tool_names(p->requests[0].tools), "scene_save"));
        REQUIRE(p->requests[1].messages.back().toolResults.size() == 1);
        CHECK(p->requests[1].messages.back().toolResults[0].isError);
        CHECK(ran["scene.save"] == 0);
    }
    {  // the worker: scene.save runs, the writeAnywhere command is not offered and the forced call does not run
        auto p = run_role(kRoleWorker, {"scene_save", "scene_export_anywhere"});
        REQUIRE(p->requests.size() == 2);
        const auto offered = tool_names(p->requests[0].tools);
        CHECK(contains(offered, "scene_save"));
        CHECK_FALSE(contains(offered, "scene_export_anywhere"));
        const auto& results = p->requests[1].messages.back().toolResults;
        REQUIRE(results.size() == 2);
        CHECK_FALSE(results[0].isError);
        CHECK(results[1].isError);
        CHECK(ran["scene.save"] == 1);
        CHECK(ran["scene.export_anywhere"] == 0);
    }
}

TEST_CASE("role capabilities: the scope a tool call runs in refuses with the role's name, even for a command offered "
          "by mistake") {
    std::map<std::string, int> ran;
    CommandRegistry reg = capability_registry(ran);
    for (const char* role : {kRoleReviewer, kRoleWorker}) {
        CommandCallerScope caller(CommandCaller::Agent);
        CommandCapabilityScope caps(role_capabilities(role), role_denial_hint(role));
        const CommandResult r = reg.call("scene.export_anywhere");
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "capability_denied");
        const std::string hint = r.error["hint"].get<std::string>();
        CHECK(hint.find(role_display_name(role)) != std::string::npos);
        CHECK(hint.find("scene.export_anywhere") != std::string::npos);
        CHECK(hint.find("the user") != std::string::npos);
        // it describes what the role has, not a fixed claim
        CHECK(hint.find(role_capabilities(role).to_string()) != std::string::npos);
    }
    {
        CommandCallerScope caller(CommandCaller::Agent);
        CommandCapabilityScope caps(role_capabilities(kRoleWorker));
        CHECK(reg.call("scene.save").ok);  // a builder saves
    }
    {  // a reviewer cannot save: scene.save needs writeProject, which the critics' set lacks
        CommandCallerScope caller(CommandCaller::Agent);
        CommandCapabilityScope caps(role_capabilities(kRoleReviewer), role_denial_hint(kRoleReviewer));
        const CommandResult r = reg.call("scene.save");
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "capability_denied");
        CHECK(r.error["hint"].get<std::string>().find("Reviewer") != std::string::npos);
        CHECK(r.error["hint"].get<std::string>().find("builder role") != std::string::npos);
        // a filmstrip works without a path and is refused with one (the handler asks for writeProject only then)
        CHECK(reg.call("anim.filmstrip", Json::object()).ok);
        const CommandResult withPath = reg.call("anim.filmstrip", Json::object({{"path", "shots/strip.png"}}));
        REQUIRE_FALSE(withPath.ok);
        CHECK(withPath.error["code"] == "capability_denied");
        CHECK(reg.call("vfx.filmstrip", Json::object({{"path", "shots/fx.png"}})).error["code"] == "capability_denied");
    }
    {  // a builder may pass the path
        CommandCallerScope caller(CommandCaller::Agent);
        CommandCapabilityScope caps(role_capabilities(kRoleWorker));
        CHECK(reg.call("anim.filmstrip", Json::object({{"path", "shots/strip.png"}})).ok);
    }
    CHECK(ran["scene.export_anywhere"] == 0);
    CHECK(ran["scene.save"] == 1);
}

TEST_CASE("role capabilities: cli_capability_env narrows by the calling thread, the provider's own value and the "
          "process, never widens") {
    CliRunRequest req;
    req.role = kRoleReviewer;
    req.capabilities = role_capabilities(kRoleReviewer);
    auto env = cli_capability_env(req, {}, CapabilitySet::all());
    CHECK(*command_capabilities_from_env_value(env[kCapabilitiesEnvVar].c_str()) == role_capabilities(kRoleReviewer));
    CHECK(env[kRoleEnvVar] == kRoleReviewer);
    CHECK(env.count(kCallerEnvVar) == 1);
    // the thread that starts the run may itself be narrower (a read-only MCP client calling ai_run)
    env = cli_capability_env(req, {}, CapabilitySet{Capability::Read});
    CHECK(*command_capabilities_from_env_value(env[kCapabilitiesEnvVar].c_str()) == CapabilitySet{Capability::Read});
    // a provider "env" that already limits it is kept
    env = cli_capability_env(req, {{kCapabilitiesEnvVar, "read,state"}}, CapabilitySet::all());
    CHECK(*command_capabilities_from_env_value(env[kCapabilitiesEnvVar].c_str()) ==
          CapabilitySet({Capability::Read, Capability::State}));
    // ... and one that cannot be read closes it
    env = cli_capability_env(req, {{kCapabilitiesEnvVar, "wirteProject"}}, CapabilitySet::all());
    CHECK(env[kCapabilitiesEnvVar] == "none");
    // the depth of the agent the CLI runs travels to the stdio `factoria mcp` (ai.run reads it as the caller's depth plus one)
    req.agentDepth = 2;
    env = cli_capability_env(req, {}, CapabilitySet::all());
    CHECK(env[kAgentDepthEnvVar] == "2");
    req.agentDepth = 1;
    // a builder never gets what the agent set lacks, whatever the request says
    CliRunRequest builder;
    builder.role = kRoleWorker;
    builder.capabilities = CapabilitySet::all();
    env = cli_capability_env(builder, {}, capability_sets::agent());
    CHECK(*command_capabilities_from_env_value(env[kCapabilitiesEnvVar].c_str()) == capability_sets::agent());
}

TEST_CASE("role capabilities: the factoria server of the MCP config and Codex's arguments carry the floor") {
    const std::map<std::string, std::string> env = {{kCapabilitiesEnvVar, "read,state"}, {kRoleEnvVar, "reviewer"}};
    const Json stdio = make_mcp_config("/proj", "factoria", {}, {}, env);
    CHECK(stdio["mcpServers"]["factoria"]["env"][kCapabilitiesEnvVar] == "read,state");
    CHECK(stdio["mcpServers"]["factoria"]["env"][kRoleEnvVar] == "reviewer");
    const Json http = make_mcp_config("/proj", "factoria", "http://127.0.0.1:1/mcp/token", {},
                                      env);  // the editor's endpoint enforces it itself
    CHECK_FALSE(http["mcpServers"]["factoria"].contains("env"));
    const Json none = make_mcp_config("/proj", "factoria");
    CHECK_FALSE(none["mcpServers"]["factoria"].contains("env"));

    const auto args = codex_factoria_env_args(env);
    REQUIRE(args.size() == 2);
    CHECK(args[0] == "-c");
    CHECK(args[1] == R"(mcp_servers.factoria.env={FACTORIA_CAPABILITIES="read,state",FACTORIA_ROLE="reviewer"})");
    CHECK(codex_factoria_env_args({}).empty());
}

namespace {
std::string env_value(const std::string& envDump, const std::string& name) {
    std::istringstream in(envDump);
    for (std::string line; std::getline(in, line);)
        if (line.rfind(name + "=", 0) == 0) return line.substr(name.size() + 1);
    return "<unset>";
}
}  // namespace

#ifndef _WIN32  // fake_claude.sh records its environment (FAKE_ENV_FILE is POSIX only)
TEST_CASE(
    "role capabilities: the CLI agent of a reviewer starts with the reviewer's floor, a worker's with the agent set") {
    ProviderConfig cfg = default_config().providers["claude-code"];
    cfg.command = std::string(FA_AI_FIXTURES) + "/fake_claude.sh";
    TempDir scratch;
    const std::string envFile = (scratch.path / "env.txt").string();
    const std::string argvFile = (scratch.path / "argv.txt").string();
    cfg.env["FAKE_ENV_FILE"] = envFile;
    cfg.env["FAKE_ARGV_FILE"] = argvFile;

    for (const char* role : {kRoleReviewer, kRoleWorker}) {
        TempDir dir;
        CliRunRequest req{"Review it", "sonnet", dir.str()};
        req.role = role;
        req.capabilities = role_capabilities(role);
        req.readOnly = is_review_role(role);
        CliAgent agent(cfg);
        REQUIRE(agent.run(req, [](const AgentEvent&) {}, nullptr));
        const std::string seen = read_file(envFile);
        CHECK(env_value(seen, kCapabilitiesEnvVar) == capabilities_env_value(role_capabilities(role)));
        CHECK(env_value(seen, kRoleEnvVar) == role);
        // Claude Code starts the MCP server with a short environment: the floor is also in the server's own "env"
        const Json mcp = Json::parse(read_file(argvFile + ".mcpconfig"));
        CHECK(mcp["mcpServers"]["factoria"]["env"][kCapabilitiesEnvVar] ==
              capabilities_env_value(role_capabilities(role)));
        CHECK(mcp["mcpServers"]["factoria"]["env"][kRoleEnvVar] == role);
    }
    CHECK(capabilities_env_value(role_capabilities(kRoleReviewer)).find("publish") == std::string::npos);
    CHECK(capabilities_env_value(role_capabilities(kRoleWorker)).find("writeAnywhere") == std::string::npos);
}
#endif

TEST_CASE("role capabilities: the commands that look at an asset are read-only tools for the critics, and a path of "
          "their own is refused") {
    TempDir dir;
    CommandRegistry reg;
    register_asset_commands(reg, dir.str());
    register_audio_commands(reg, dir.str());
    const char* const kLooking[] = {"model.preview",
                                    "model.compare_reference",
                                    "assets.contact_sheet",
                                    "assets.preview_sheet",
                                    "assets.preview_in_scene",
                                    "assets.check_art",
                                    "assets.check_set",
                                    "audio.render",
                                    "assets.spectrogram",
                                    "assets.check_mix",
                                    "music.info",
                                    "music.check",
                                    "music.mix",
                                    "anim3d.preview",
                                    "skin3d.preview"};
    for (const char* name : kLooking) {
        const CommandInfo* info = info_of(reg, name);
        REQUIRE_MESSAGE(info != nullptr, name);
        CHECK_MESSAGE(info->capabilities == capability_sets::changes_state(), name);
        CHECK_MESSAGE(is_read_only_tool(*info), name);
    }
    // commands that make project files stay out
    for (const char* name : {"model.bake", "audio.bake", "assets.synth_sound", "assets.import", "model.edit"}) {
        const CommandInfo* info = info_of(reg, name);
        REQUIRE_MESSAGE(info != nullptr, name);
        CHECK_FALSE_MESSAGE(is_read_only_tool(*info), name);
    }
    const auto ro = tool_names(tools_from_registry(reg, false, true));
    for (const char* name : {"model_preview", "assets_contact_sheet", "audio_render", "assets_spectrogram"})
        CHECK_MESSAGE(contains(ro, name), name);
    CHECK_FALSE(contains(ro, "model_bake"));
    const auto rev = cli_disallowed_tools(reg, kRoleReviewer, false);
    CHECK_FALSE(contains(rev, "mcp__factoria__model_preview"));
    CHECK(contains(rev, "mcp__factoria__model_bake"));

    // A critic that gives its own output path does not write into the project: its role's scope has no writeProject.
    std::filesystem::create_directories(dir.path / "assets" / "models");
    {
        std::ofstream crate(dir.path / "assets" / "models" / "crate.model.json");
        crate
            << R"({"format":"factoria.model/1","nodes":[{"op":"rounded_box","size":[1,1,1],"radius":0.05,"position":[0,0.5,0],"part":"body"}]})";
    }
    for (const char* role : {kRoleReviewer, kRoleArtCritic}) {
        CAPTURE(role);
        CommandCallerScope caller(CommandCaller::Agent);
        CommandCapabilityScope caps(role_capabilities(role), role_denial_hint(role));
        const CommandResult r = reg.call(
            "model.preview", Json::object({{"path", "assets/models/crate.model.json"}, {"out", "assets/own.png"}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "capability_denied");
        CHECK_FALSE(std::filesystem::exists(dir.path / "assets" / "own.png"));
    }
}

TEST_CASE("role capabilities: checkpoint.read `out` and feedback.check `reject` write files, so a critic or reviewer "
          "is refused them") {
    TempDir dir;
    CommandRegistry reg;
    register_tooling_commands(reg, dir.str());
    const CommandInfo* checkpointRead = info_of(reg, "checkpoint.read");
    const CommandInfo* feedbackCheck = info_of(reg, "feedback.check");
    REQUIRE(checkpointRead != nullptr);
    REQUIRE(feedbackCheck != nullptr);
    // Both are offered to the read-only roles (they only read by default) ...
    CHECK(is_read_only_tool(*checkpointRead));
    CHECK(is_read_only_tool(*feedbackCheck));
    // ... but the part that writes needs writeProject, which those roles' scope lacks.
    std::filesystem::create_directories(dir.path / "assets");
    {
        std::ofstream keep(dir.path / "assets" / "keep.txt");
        keep << "original";
    }
    {
        std::ofstream fb(dir.path / "ENGINE_FEEDBACK.json");
        fb << R"({"entries":[]})";
    }
    for (const char* role : {kRoleReviewer, kRoleArtCritic}) {
        CAPTURE(role);
        CommandCallerScope caller(CommandCaller::Agent);
        CommandCapabilityScope caps(role_capabilities(role), role_denial_hint(role));
        const CommandResult out =
            reg.call("checkpoint.read",
                     Json::object({{"id", "20260101-000000-1"}, {"path", "scripts/a.js"}, {"out", "assets/keep.txt"}}));
        REQUIRE_FALSE(out.ok);
        CHECK(out.error["code"] == "capability_denied");
        const CommandResult reject = reg.call("feedback.check", Json::object({{"entries", true}, {"reject", true}}));
        REQUIRE_FALSE(reject.ok);
        CHECK(reject.error["code"] == "capability_denied");
        // Reading stays possible.
        CHECK(reg.call("feedback.check", Json::object({{"entries", true}})).ok);
    }
    std::ifstream in(dir.path / "assets" / "keep.txt");
    std::stringstream text;
    text << in.rdbuf();
    CHECK(text.str() == "original");
}

TEST_CASE(
    "role capabilities: a reviewer takes two kept screenshots and diffs them; the kept files survive the attach") {
    auto made = fs::make_temp_dir("fa_keep_role");
    REQUIRE(made.ok());
    const std::filesystem::path dir = *made;
    REQUIRE(fs::write_text((dir / "factoria.json").generic_string(),
                           R"({"format":"factoria.project/1","name":"R","id":"com.example.r","mainScene":"s.json"})")
                .ok());
    CommandRegistry reg;
    register_tooling_commands(reg, dir.generic_string());
    // A stand-in for game.screenshot {keep}: the real one needs a window; it declares the same {read, state}, writes
    // keep_<name>.png and returns an $image that is not temporary.
    int shot = 0;
    CommandInfo c;
    c.name = "game.screenshot";
    c.summary = "x";
    c.readOnly = false;
    c.capabilities = CapabilitySet{Capability::Read, Capability::State};
    c.inputSchema = Json::parse(R"({"type":"object","properties":{"keep":{"type":"string"}}})");
    reg.add(c, [&](const Json& a) {
        const std::string name = a.value("keep", std::string());
        REQUIRE(is_valid_keep_name(name));
        Image img;
        img.width = 64;
        img.height = 48;
        img.rgba.assign(std::size_t(64) * 48 * 4, 120);
        for (std::size_t i = 3; i < img.rgba.size(); i += 4) img.rgba[i] = 255;
        if (++shot == 2)
            for (int y = 5; y < 25; ++y)
                for (int x = 5; x < 25; ++x) img.rgba[(std::size_t(y) * 64 + x) * 4] = 255;
        const std::string rel = kept_screenshot_path(name);
        REQUIRE(save_png(img, (dir / rel).generic_string()).ok());
        return Json::object(
            {{"path", (dir / rel).generic_string()},
             {"kept", name},
             {"$image", Json::object({{"path", (dir / rel).generic_string()}, {"mimeType", "image/png"}})}});
    });
    CHECK(is_read_only_tool(*info_of(reg, "game.screenshot_diff")));
    CommandCallerScope caller(CommandCaller::Agent);
    CommandCapabilityScope caps(role_capabilities(kRoleReviewer), role_denial_hint(kRoleReviewer));
    const CommandResult before = reg.call("game.screenshot", Json::object({{"keep", "before"}}));
    const CommandResult after = reg.call("game.screenshot", Json::object({{"keep", "after"}}));
    REQUIRE_MESSAGE(before.ok, before.error.dump());
    REQUIRE_MESSAGE(after.ok, after.error.dump());
    // what the session does once the bytes are attached: a kept picture is not temporary, so it stays
    CHECK_FALSE(discard_temporary_image(before.result["$image"], dir));
    CHECK(std::filesystem::exists(dir / kept_screenshot_path("before")));
    const CommandResult d =
        reg.call("game.screenshot_diff", Json::object({{"a", before.result["path"]}, {"b", "keep:after"}}));
    REQUIRE_MESSAGE(d.ok, d.error.dump());
    CHECK(d.result["regions"].size() == 1);
    CHECK(d.result["regions"][0]["box"] == Json::array({5, 5, 20, 20}));
    std::error_code ec;
    std::filesystem::remove_all(dir, ec);
}
