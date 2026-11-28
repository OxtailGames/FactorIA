// M145.3: a project tool that asks for more than {read, state} is not evaluated while nobody trusted the project, and the
// lists an AI reads (MCP tools/list, the agent's tool defs) show it as SKIPPED instead of hiding it, with the way to trust.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>

#include "common.h"  // tools/cli/src: Session
#include "fa/ai/session.h"
#include "fa/core/fs.h"
#include "fa/mcp/server.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/scaffold.h"

namespace stdfs = std::filesystem;
using namespace fa;

namespace {
// FACTORIA_TRUSTED_PROJECTS emptied for the span of a test (the plain CLI honours it), then put back.
struct NoTrustEnv {
    std::string old;
    bool had = false;
    NoTrustEnv() {
        const char* o = std::getenv("FACTORIA_TRUSTED_PROJECTS");
        had = o != nullptr;
        if (had) old = o;
        set("");
    }
    ~NoTrustEnv() { set(had ? old : ""); }
    static void set(const std::string& v) {
#ifdef _WIN32
        _putenv_s("FACTORIA_TRUSTED_PROJECTS", v.c_str());
#else
        setenv("FACTORIA_TRUSTED_PROJECTS", v.c_str(), 1);
#endif
    }
};

struct Scratch {
    stdfs::path oldRoot = fs::project_root();
    stdfs::path root = fs::make_temp_dir("fa_cli_untrusted_tools").value();
    Scratch() { set_project_trust_file_for_test(fs::path_to_utf8(root / "config" / "project-trust.json")); }
    ~Scratch() {
        set_project_trust_file_for_test("");
        fs::set_project_root(oldRoot);
        std::error_code ec;
        stdfs::remove_all(root, ec);
    }
};

bool has(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }
}  // namespace

TEST_CASE("mcp and ai: an untrusted project's wide tool is listed as skipped, and runs nothing") {
    NoTrustEnv noEnv;
    Scratch scratch;
    const std::string dir = fs::path_to_utf8(scratch.root / "game");
    ScaffoldOptions opt;
    opt.writeTypings = false;
    REQUIRE(create_project(dir, "2d-empty", opt).ok());
    stdfs::create_directories(scratch.root / "game" / "tools");
    std::ofstream(scratch.root / "game" / "tools" / "builder.js")
        << "globalThis.BUILDER_TOP = 1;\n"
           "export default { name: 'builder', summary: 'Builds.', capabilities: ['read', 'writeProject'], run() { "
           "return 1; } };\n";
    std::ofstream(scratch.root / "game" / "tools" / "looker.js")
        << "export default { name: 'looker', summary: 'Looks.', capabilities: ['read', 'state'], run() { return 2; } "
           "};\n";
    REQUIRE_FALSE(project_trusted(scratch.root / "game"));

    cli::SessionOptions so;
    so.gfx = cli::Gfx::None;
    auto session = cli::Session::open(dir, so);
    cli::register_cli_commands(session->registry(), dir, &session->engine());

    // The command registry: the narrow tool works, the wide one is a stub that says why.
    CHECK(session->registry().call("project.looker").ok);
    const CommandInfo* stub = session->registry().info("project.builder");
    REQUIRE(stub != nullptr);
    auto called = session->registry().call("project.builder");
    CHECK_FALSE(called.ok);
    CHECK(has(called.error.dump(), "project_not_trusted"));
    CHECK(has(called.error.dump(), "factoria trust"));
    auto top = session->registry().call("script.eval", Json::object({{"code", "typeof globalThis.BUILDER_TOP"}}));
    REQUIRE(top.ok);
    CHECK(top.result["value"].get<std::string>() == "undefined");  // the file was not evaluated

    // MCP tools/list.
    SimpleMcpHost host(session->registry(), dir);
    McpServer server(host);
    Json init = Json::object({{"jsonrpc", "2.0"},
                              {"id", 1},
                              {"method", "initialize"},
                              {"params",
                               {{"protocolVersion", "2025-06-18"},
                                {"capabilities", Json::object()},
                                {"clientInfo", {{"name", "test"}, {"version", "1"}}}}}});
    server.handle_message(init.dump());
    Json list = Json::object({{"jsonrpc", "2.0"}, {"id", 2}, {"method", "tools/list"}, {"params", Json::object()}});
    auto resp = server.handle_message(list.dump());
    REQUIRE(resp.has_value());
    const Json listed = Json::parse(*resp);
    bool sawStub = false, sawNarrow = false;
    for (const Json& t : listed["result"]["tools"]) {
        const std::string desc = t["description"].get<std::string>();
        if (has(desc, "SKIPPED (project not trusted)") && has(desc, "tools/builder.js")) sawStub = true;
        if (has(desc, "Looks.")) {
            sawNarrow = true;
            CHECK_FALSE(has(desc, "SKIPPED"));
        }
    }
    CHECK(sawStub);
    CHECK(sawNarrow);

    // The AI agent's tool defs come from the same registry.
    bool aiStub = false;
    for (const ai::ToolDef& d : ai::tools_from_registry(session->registry(), false))
        if (has(d.description, "SKIPPED (project not trusted)") && has(d.description, "factoria trust")) aiStub = true;
    CHECK(aiStub);

    // project.validate does not evaluate the skipped tool and says it was not checked.
    auto validated = session->registry().call("project.validate", Json::object());
    CAPTURE(validated.error.dump());
    REQUIRE(validated.ok);
    const std::string notes = validated.result.dump();
    CHECK(has(notes, "tools/builder.js"));
    CHECK(has(notes, "not loaded and not checked"));
    auto top2 = session->registry().call("script.eval", Json::object({{"code", "typeof globalThis.BUILDER_TOP"}}));
    REQUIRE(top2.ok);
    CHECK(top2.result["value"].get<std::string>() == "undefined");

    // Trusting the project and reloading the tools evaluates the file.
    REQUIRE(grant_project_trust(scratch.root / "game", TrustMode::Folder).ok());
    REQUIRE(session->registry().call("script.reload").ok);
    auto after = session->registry().call("project.builder");
    CHECK(after.ok);
}
