// The two ends of a session (fa/runtime/replication.h), given whatever another machine could send them, and the replay
// of a match, given whatever a file could hold. The target does the handshake itself, so the bytes reach the parsers
// behind it. Input: one byte picks what is fed (bit 0: the server's side; bit 1: a rollback match and not a replicated
// session; bit 2: the inputs of a replay file; bit 3: the client watches the match instead of playing it), then messages,
// each a 16-bit length (little-endian) and that many bytes. Properties: nothing crashes, and a call that only the server
// may make never runs because a client asked for it.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/build_info.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/input.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/replication.h"
#include "fa/scene/components.h"
#include "fa/scene/net_codec.h"
#include "fa/scene/state_hash.h"
#include "fuzz_support.h"
#include "net_match.h"  // private to the runtime: the hash of the project that every machine of a match has to share

namespace {

using namespace fa;
using namespace fa::net;

struct Game {
    std::filesystem::path dir;
    Engine engine;
    std::uint64_t now = 0;

    Game() {
        dir = fs::make_temp_dir("fa_fuzz_").value();
        std::filesystem::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Fuzz","id":"com.example.fuzz","mainScene":"scenes/a.scene.json"})";
        std::ofstream(dir / "scenes/a.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[)"
               R"({"id":"crate","components":{"Transform":{},"Networked":{},"XRGrabbable":{}}},)"
               R"({"id":"rig","components":{"Transform":{},"XROrigin":{},"Networked":{}},"children":[)"
               R"({"id":"head","components":{"Transform":{},"Camera":{}}},)"
               R"({"id":"hand","components":{"Transform":{},"XRTracked":{"track":"rightHand"}}}]}]})";
        EngineConfig config;
        const std::u8string utf8 = dir.generic_u8string();
        config.projectDir.assign(utf8.begin(), utf8.end());
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        std::string error;
        if (!engine.init(config, nullptr, &error)) fa::fuzz::fail(error.c_str());
        Replication& session = Replication::of(engine);
        session.set_clock([this] { return now; });
        session.register_call("open", CallSpec{}, [](const RemoteCall& call) {
            if (call.from != 0) fa::fuzz::fail("a client ran a call of the server's");
        });
    }
    ~Game() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    void step() {
        now += 16'667;
        engine.step(1);
    }
};

void send(Game& game, Transport& from, PeerId to, const std::vector<std::uint8_t>& bytes) {
    (void)from.send(to, bytes, {});
    from.update(game.now);
    game.step();
}

void handshake_as_client(Game& game, Transport& from, PeerId server) {
    const Engine::Impl& impl = game.engine.runtime_impl();
    const Schema schema = build_schema();
    BitWriter hello;
    hello.u8(1);
    hello.bits(0x46414E52, 32);
    hello.varuint(kNetProtocol);
    hello.str(impl.project.version);
    hello.varuint(schema.components.size());
    for (const SchemaComponent& c : schema.components) {
        hello.str(c.name);
        hello.bits(c.hash, 64);
    }
    hello.flag(false);  // not coming back for a lost place
    hello.flag(false);  // playing, not watching
    hello.flag(true);   // could take the host's place
    for (int i = 0; i < 32; ++i) hello.u8(static_cast<std::uint8_t>(i));
    send(game, from, server, hello.data());
    BitWriter ready;
    ready.u8(2);
    ready.varuint(1);  // the generation the server's first welcome says
    ready.bits(impl.netRoster.hash, 64);
    send(game, from, server, ready.data());
}

void handshake_as_server(Game& game, Transport& from, PeerId client) {
    const Engine::Impl& impl = game.engine.runtime_impl();
    BitWriter welcome;
    welcome.u8(16);
    welcome.varuint(1);
    welcome.varuint(0);
    welcome.str("");  // no scene to load: the client keeps its own
    welcome.bits(impl.netRoster.hash, 64);
    welcome.f64(impl.fixedDt);
    welcome.flag(false);
    welcome.varuint(20);  // how long a lost place is kept, and its secret
    for (int i = 0; i < 16; ++i) welcome.u8(static_cast<std::uint8_t>(i));
    welcome.u8(0);       // replicated
    welcome.varuint(0);  // the server's peer number
    send(game, from, client, welcome.data());
    BitWriter joined;
    joined.u8(20);
    send(game, from, client, joined.data());
}

// A client that can take the server's place: the next way in is an end of a memory pair.
JoinOptions heir_options() {
    auto road = std::make_shared<MigrationRoad>();
    auto others = std::make_shared<std::vector<std::unique_ptr<Transport>>>();
    road->claim = [others](int) -> Result<ClaimedWay> {
        auto [listening, connecting] = make_memory_pair();
        others->push_back(std::move(connecting));
        ClaimedWay way;
        way.transport = std::move(listening);
        return way;
    };
    road->reach = [](const MigrationHeir&,
                     const std::vector<fa::crypto::Ed25519PublicKey>&) -> Result<std::unique_ptr<Transport>> {
        return fa::Error{"nobody there", ""};
    };
    JoinOptions out;
    out.road = std::move(road);
    return out;
}

// The host of a match: the welcome says how it is played, then it is started, or shown to a spectator.
void handshake_as_match_host(Game& game, Transport& from, PeerId client, bool spectator) {
    const Engine::Impl& impl = game.engine.runtime_impl();
    BitWriter welcome;
    welcome.u8(16);
    welcome.varuint(1);
    welcome.varuint(0);
    welcome.str("");
    welcome.bits(impl.netRoster.hash, 64);
    welcome.f64(impl.fixedDt);
    welcome.flag(false);
    welcome.varuint(0);
    welcome.u8(1);  // rollback
    welcome.u8(2);  // players
    welcome.u8(2);  // input delay
    welcome.u8(8);  // steps it may go back
    welcome.flag(true);
    welcome.str(engine_version());
    welcome.bits(project_data_hash(), 64);
    welcome.varuint(0);  // the server's peer number
    send(game, from, client, welcome.data());
    BitWriter start;
    start.u8(24);
    start.u8(spectator ? 8 : 1);
    start.bits(7, 64);  // the seed
    start.u8(2);
    start.u8(2);
    start.u8(8);
    if (!spectator) start.u8(1);  // this client is player 1
    start.bits(kSyncSlotBase, 32);
    send(game, from, client, start.data());
}

// Each chunk is the record of one step, under headers that are right, so that the records are what gets read.
void play_replay(Game& game, const std::uint8_t* data, std::size_t size) {
    BitWriter records;
    int steps = 0;
    for (std::size_t at = 1; steps < 32 && at + 2 <= size; ++steps) {
        const std::size_t length =
            std::min({static_cast<std::size_t>(data[at] | (data[at + 1] << 8)), size - at - 2, kMaxMatchRecordBytes});
        records.str(std::string(reinterpret_cast<const char*>(data + at + 2), length));
        at += 2 + length;
    }
    const Json match = Json::object({{"format", 1},
                                     {"engine", engine_version()},
                                     {"data", state_hash_hex(project_data_hash())},
                                     {"scene", "scenes/a.scene.json"},
                                     {"seed", "7"},
                                     {"mode", "rollback"},
                                     {"players", 2},
                                     {"inputDelay", 2},
                                     {"slotBase", kSyncSlotBase},
                                     {"fixedDt", game.engine.runtime_impl().fixedDt},
                                     {"actions", game.engine.input().action_names()},
                                     {"steps", steps},
                                     {"records", base64_encode(records.data().data(), records.data().size())}});
    Replication& session = Replication::of(game.engine);
    if (const auto playing = session.play(match); !playing)
        fa::fuzz::fail(playing.error().message.c_str());  // the headers are right: only the records are anyone's
    for (int i = 0; i < steps + 4; ++i) game.step();
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool ready = [] {
        fa::fuzz::quiet();
        return true;
    }();
    (void)ready;
    static Game game;
    if (size == 0) return 0;
    const bool toServer = (data[0] & 1) != 0;
    const bool match = (data[0] & 2) != 0;
    const bool spectator = match && !toServer && (data[0] & 8) != 0;
    Replication& session = Replication::of(game.engine);
    if ((data[0] & 4) != 0) {
        play_replay(game, data, size);
        session.leave();
        game.engine.request_scene_change("scenes/a.scene.json");
        game.step();
        return 0;
    }
    auto [listening, connecting] = make_memory_pair();
    std::unique_ptr<Transport> mine = toServer ? std::move(connecting) : std::move(listening);
    ServerOptions options;
    if (match)
        options.match.mode = SessionMode::Rollback;
    else
        options.migration = Migration::Full;
    options.grabReach = 0;  // a peer that owns nothing may take the crate, so what follows a grant is reached
    JoinOptions how = match ? JoinOptions{spectator, 0, nullptr} : heir_options();
    const TransportFactory again = [] { return Result<std::unique_ptr<Transport>>(fa::Error{"nobody there", ""}); };
    const auto started = toServer ? session.host(std::move(listening), options)
                                  : session.join(std::move(connecting), match ? TransportFactory{} : again, how);
    if (!started) fa::fuzz::fail("the session did not start");
    game.step();
    mine->update(game.now);
    PeerId other = 0;
    Event event;
    while (mine->poll(event))
        if (event.type == Event::Type::Connected) other = event.peer;
    if (other != 0) {
        if (toServer) {
            handshake_as_client(game, *mine, other);
            // Without this the messages below would never reach what only a ready peer is heard on.
            game.step();
            game.step();
            const Json peers = session.info()["peers"];
            if (peers.empty() || !peers[0]["joined"].get<bool>()) fa::fuzz::fail("the handshake did not join the peer");
            // Its headset messages are heard only about a rig of its own.
            if (!match && !session.set_owner(game.engine.world().find("rig"), peers[0]["id"].get<std::uint32_t>()))
                fa::fuzz::fail("the peer was not given the rig");
        } else if (match)
            handshake_as_match_host(game, *mine, other, spectator);
        else
            handshake_as_server(game, *mine, other);
        if (match) {
            for (int i = 0; i < 3; ++i) game.step();
            if (!session.match_running()) fa::fuzz::fail("the handshake did not start the match");
        }
        std::size_t at = 1;
        for (int message = 0; message < 32 && at + 2 <= size; ++message) {
            const std::size_t length =
                std::min<std::size_t>(static_cast<std::size_t>(data[at] | (data[at + 1] << 8)), size - at - 2);
            at += 2;
            send(game, *mine, other, std::vector<std::uint8_t>(data + at, data + at + length));
            at += length;
            mine->update(game.now);
            while (mine->poll(event)) {
            }
        }
        if (!toServer && !match) {  // the host goes: whatever it said of its heirs is acted on
            mine->close("the server closed");
            mine->update(game.now);
            for (int i = 0; i < 4; ++i) game.step();
        }
    }
    session.leave();
    // What the messages spawned or destroyed does not reach the next input.
    game.engine.request_scene_change("scenes/a.scene.json");
    game.step();
    return 0;
}
