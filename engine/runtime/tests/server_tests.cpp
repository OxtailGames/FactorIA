// The dedicated server (run_server; docs/EXPORTING.md, "A server of its own") and its settings ("net": {"server"}).
#include <doctest.h>

#include <atomic>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/platform/net/transport.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    explicit Project(const std::string& settings) {
        dir = fs::make_temp_dir("fa_server").value();
        write("factoria.json",
              R"({"format":"factoria.project/1","name":"Server","mainScene":"scenes/menu.scene.json")" + settings +
                  "}");
        for (const char* scene : {"menu", "arena"})
            write(std::string("scenes/") + scene + ".scene.json",
                  std::string(R"({"format":"factoria.scene/1","entities":[{"id":")") + scene +
                      R"(","components":{"Script":{"path":"scripts/report.js"}}}]})");
        write("scripts/report.js", R"JS(
import { Behaviour, net } from "factoria";
export default class Report extends Behaviour {
  steps = 0;
  onStart() { console.log("in " + this.entity.id + ": " + net.role + " dedicated " + net.dedicated); }
  onFixedUpdate() { if (++this.steps === 5) console.log("step five"); }
}
)JS");
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.memoryStorage = true;
        return c;
    }
};

// The lines logged since `after` that hold `text`.
int logged(std::uint64_t after, const std::string& text) {
    int count = 0;
    for (const LogEntry& e : recent_logs(4096, LogLevel::Info, after))
        if (e.message.find(text) != std::string::npos) ++count;
    return count;
}

}  // namespace

TEST_CASE("server: hosts by itself with the project's settings, and the command line wins") {
    const Project project(
        R"(,"net":{"server":{"port":0,"address":"127.0.0.1","maxPeers":4,"scene":"scenes/arena.scene.json"}})");

    const std::uint64_t first = log_last_seq();
    ServerRunOptions options;
    options.frames = 8;
    CHECK(run_server(project.config(), options) == 0);
    CHECK(logged(first, "listening on 127.0.0.1:") == 1);
    CHECK(logged(first, "in arena: server dedicated true") == 1);
    CHECK(logged(first, "step five") == 1);
    CHECK(logged(first, "stopped") == 1);

    const std::uint64_t second = log_last_seq();
    EngineConfig menu = project.config();
    menu.scene = "scenes/menu.scene.json";
    options.host = Json::object({{"address", "not an address"}});
    CHECK(run_server(menu, options) == 2);
    CHECK(logged(second, "net.host: address:") == 1);
    options.host = Json::object();
    CHECK(run_server(menu, options) == 0);
    CHECK(logged(second, "in menu: server dedicated true") == 1);
}

TEST_CASE("server: a stop asked before the first step, and a port that is taken") {
    const Project project(R"(,"net":{"server":{"port":0,"address":"127.0.0.1"}})");
    const std::uint64_t first = log_last_seq();
    std::atomic<bool> stop{true};
    ServerRunOptions options;
    options.stop = &stop;
    CHECK(run_server(project.config(), options) == 0);
    CHECK(logged(first, "listening on") == 1);
    CHECK(logged(first, "step five") == 0);

    auto identity = net::NetIdentity::generate();
    REQUIRE(identity);
    auto taken = net::listen_udp({net::Address::parse("127.0.0.1", 0).value()}, identity.value(), net::UdpConfig{});
    REQUIRE(taken);
    const std::vector<net::Address> addresses = taken.value()->local_addresses();
    REQUIRE_FALSE(addresses.empty());
    options.host = Json::object({{"port", addresses.front().port}});
    const std::uint64_t second = log_last_seq();
    CHECK(run_server(project.config(), options) == 2);
    CHECK(logged(second, "net.host:") == 1);
}

TEST_CASE("server: a scene that is not there is a failed start, not an empty match") {
    const Project project(R"(,"net":{"server":{"port":0,"address":"127.0.0.1"}})");
    const std::uint64_t first = log_last_seq();
    ServerRunOptions options;
    options.frames = 2;
    EngineConfig config = project.config();
    config.scene = "scenes/arenna.scene.json";
    CHECK(run_server(config, options) == 2);
    CHECK(logged(first, "listening on") == 0);
    CHECK(logged(first, "the scene did not load") == 1);
}

TEST_CASE("server: net.server says where a setting is wrong") {
    const auto error_of = [](const std::string& server) {
        const Project project(",\"net\":" + server);
        auto loaded = load_project(fs::path_to_utf8(project.dir));
        if (loaded) return std::string();
        return loaded.error().to_string();
    };
    CHECK(error_of(R"({"server":{}})").empty());
    CHECK(error_of(R"({"server":{"prot":1}})").find("#/net/server/prot: there is no setting 'prot'") !=
          std::string::npos);
    CHECK(error_of(R"({"server":{"prot":1}})").find("Did you mean 'port'?") != std::string::npos);
    CHECK(error_of(R"({"server":{"port":70000}})").find("#/net/server/port: expected a whole number from 0 to 65535") !=
          std::string::npos);
    CHECK(error_of(R"({"server":{"maxPeers":1.5}})").find("#/net/server/maxPeers") != std::string::npos);
    CHECK(error_of(R"({"server":{"scene":""}})").find("#/net/server/scene") != std::string::npos);
    CHECK(error_of(R"({"sever":{}})").find("#/net/sever") != std::string::npos);
    CHECK(error_of(R"({"server":[]})").find("#/net/server") != std::string::npos);
}
