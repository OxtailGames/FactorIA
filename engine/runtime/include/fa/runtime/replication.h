// Replication of a game's world over the network (docs/MULTIPLAYER.md, docs/design/NETWORK_REPLICATION.md): one
// engine, the server, owns the world; the others, its clients, are told what the entities with a `Networked` component
// are doing. A session is made of transports (fa/platform/net/transport.h) somebody hands it, and runs on the game's
// thread from the engine's own loop: nothing here is called every frame by the game.
//
//   fa::net::Replication& net = fa::net::Replication::of(engine);
//   net.host(std::move(transport), {});           // or net.join(std::move(transport))
//   net.register_call("fire", {}, [](const fa::net::RemoteCall& c) { ... });
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/platform/net/lan.h"
#include "fa/platform/net/relay.h"
#include "fa/platform/net/relay_protocol.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/internal/net_hooks.h"

namespace fa {
class Engine;
}

namespace fa::net {

enum class SessionRole : std::uint8_t { Off, Server, Client };

// How the machines of a session agree on the game.
enum class SessionMode : std::uint8_t {
    Replicate,  // the server simulates and tells the clients (docs/MULTIPLAYER.md)
    Rollback,   // every machine runs the game on the players' inputs, predicting those not here yet
    Lockstep,   // every machine runs a step when the inputs of all players for it are here
};
inline constexpr int kMaxInputDelay = 8;      // steps
inline constexpr int kMaxMatchRollback = 16;  // steps
inline constexpr std::size_t kMaxCommandsPerStep = 4;
inline constexpr std::size_t kMaxCommandName = 64;
inline constexpr std::size_t kMaxCommandBytes = 1024;  // of the arguments as JSON text

// Host migration of a Replicate session (docs/MULTIPLAYER.md, "Host migration"): who goes on with the game when its host
// is gone.
enum class Migration : std::uint8_t {
    Off,    // nobody: the session ends
    Known,  // another player, with what it knows of the world
    Full,   // ...and that player is told of everything all along, outside its interest too
};
inline constexpr std::size_t kMaxHeirs = relay::kMaxHeirs;  // players in the order of succession

// Of a session in Rollback or Lockstep (docs/design/NETWORK_MATCH.md).
struct MatchOptions {
    SessionMode mode = SessionMode::Replicate;
    int players = 2;            // 2..kMaxPlayers: the host and players - 1 clients, one player each
    int inputDelay = 2;         // steps between an input and the step it reaches, 0..8; Lockstep: the least
    int maxRollback = 8;        // Rollback: how many steps may be taken back before the game waits, 1..16
    std::uint64_t seed = 0;     // of the match's random numbers; 0 = the host picks one
    bool stopOnDesync = true;   // false: the difference is reported and the game goes on
    double dropSeconds = 10;    // a player nothing is heard from for this long is dropped
    double spectatorDelay = 0;  // host: seconds a spectator sees the match late, at least
};
// The hash of what a game can load from the project `folder`, which the machines of a match compare before it starts.
// Replays, recordings, feedback and what an export leaves out are not part of it. A release export puts it into its pack
// as kDataHashFile, so that the exported game and the project it came from are the same game.
std::uint64_t project_folder_data_hash(const std::filesystem::path& folder);
inline constexpr const char* kDataHashFile = ".factoria-data-hash";
inline constexpr std::size_t kMaxSpectators = 8;  // of a match, besides its players
inline constexpr std::uint32_t kMaxSpectatorDelayMs = 600'000;

// A player who may take the server's place, as the server told it.
struct MigrationHeir {
    std::uint32_t peer = 0;
    std::string address;  // where the server sees it (direct connections only; "" when it cannot say)
    std::optional<crypto::Ed25519PublicKey> key;  // what it listens with, once it is the server
};

// A way in that the player who takes the server's place has opened.
struct ClaimedWay {
    std::unique_ptr<Transport> transport;  // listening
    RelayTransport* relay = nullptr;       // the same one, when it is a room
    std::string relayServer;
    std::uint16_t port = 0;  // of an address listened on
};

// How a client gets to another server than the one it joined. Given with Replication::join by whoever knows how it
// connected; without one this machine neither takes the server's place nor follows who does.
struct MigrationRoad {
    // A relay room is handed over by the relay, which only lets the players the server named take it, in order. Without
    // one the players take turns by the clock.
    bool relayed = false;
    // This machine takes the server's place: a way in for `maxPeers` clients. A room may answer later: the way is kept
    // until its room_code() is set or it fails.
    std::function<Result<ClaimedWay>(int maxPeers)> claim;
    // Connects to `heir` in the server's place, or to the same room. `keys` are those a server may show.
    std::function<Result<std::unique_ptr<Transport>>(const MigrationHeir& heir,
                                                     const std::vector<crypto::Ed25519PublicKey>& keys)>
        reach;
};

// How a client comes into a session.
struct JoinOptions {
    bool spectate = false;  // a rollback or lockstep match: watch it, from its start, instead of playing
    double delay = 0;       // spectate: seconds behind, at least (the host's spectatorDelay when that is more)
    std::shared_ptr<const MigrationRoad> road;
};

struct ServerOptions {
    MatchOptions match;
    float radius = 0;                            // metres for relevance "distance" without its own; 0 = no limit
    std::size_t maxBytesPerSecond = 64u * 1024;  // state bytes per client
    int maxPeers = 32;
    int sendRate = 30;  // state packets per second at most
    // How long the place of a client whose connection was lost is kept, its entities with it (0..600; 0 = not at all).
    int reconnectSeconds = 20;
    Migration migration = Migration::Off;  // Replicate only
    // How far, in metres, a grabbable may be from something a client owns for that client to take it in an XR hand.
    // 0: no limit.
    float grabReach = 6.0f;
    // What a client may say of its rig (XROrigin with Networked), checked by the server. The origin's speed in metres
    // a second, with a second and a half of it saved up for a teleport; and how far from the origin, in the player's
    // room, the head and the hands may be, in metres. 0: no limit.
    float rigMaxSpeed = 20.0f;
    float rigMaxReach = 5.0f;
};

// Makes a connecting transport to the same server again (Replication::join).
using TransportFactory = std::function<Result<std::unique_ptr<Transport>>()>;

// Where a call goes. From a client only Server is possible: the server decides who else hears of it.
enum class CallTarget : std::uint8_t { Server, Owner, All, Peer };
// Who may make this call, checked by the machine that receives it. The server may always call.
enum class CallPermission : std::uint8_t { Server, Owner, Any };

struct CallSpec {
    CallPermission permission = CallPermission::Server;
    double perSecond = 20;        // per caller; more are dropped
    std::size_t maxBytes = 8192;  // of the arguments as JSON text, at most kMaxCallBytes
};
inline constexpr std::size_t kMaxCallBytes = 64u * 1024;

struct RemoteCall {
    std::string name;
    Json args;
    std::uint32_t from = 0;       // the peer that called; 0 = the server
    Entity entity = kNullEntity;  // the entity the call is about, when it names one
};
using CallHandler = std::function<void(const RemoteCall&)>;

struct NetEvent {
    enum class Type : std::uint8_t {
        Joined,        // server: `peer` has the world (again, before Reconnected, if the scene changed while it was
                       // away). client: this machine has it
        Left,          // server: `peer` is gone
        Reconnecting,  // the connection was lost. server: `peer`'s place is kept. client: it is connecting again
        Reconnected,   // server: `peer` is back and has the world. client: this machine is
        Spawned,       // client: `entity` appeared
        Despawned,     // client: `entity` was destroyed on the server
        Irrelevant,    // client: `entity` is too far (or otherwise not of interest); it still lives on the server
        Owner,         // `entity` belongs to `peer` now
        Disconnected,  // the session ended; `text` says why. A server: nobody can reach it any more
        Room,          // server: the relay gave the room its code (`text`)
        // Of a match (Rollback, Lockstep):
        Start,    // it begins at step 0; `peer` is this machine's player number
        Command,  // in the step it belongs to: player `peer` gave the command `text` with the JSON `data`
        Desync,   // the machines do not agree any more; `text` says where
        Lagging,  // the game waits for player `peer`
        Host,     // the server is another one now: `peer`, which may be this machine
    };
    Type type = Type::Joined;
    std::uint32_t peer = 0;
    Entity entity = kNullEntity;  // destroyed right after the call for a spawned one that goes
    std::uint32_t netId = 0;
    std::string text;
    std::string data;
    std::uint32_t previous = 0;  // Host: the peer number of the host that left
};
using NetListener = std::function<void(const NetEvent&)>;

// net.sync_test: a run that looks for what would make the machines of a match disagree.
struct SyncTestOptions {
    struct Input {
        std::uint64_t step = 0;
        int player = 0;
        std::vector<std::pair<std::string, bool>> actions;  // held from this step on (false: let go)
        std::string command;                                // given at this step; "" = none
        std::string args;                                   // its JSON text
    };
    std::string scene;  // "" = the current one
    int steps = 600;
    std::uint64_t seed = 1;
    int players = 2;
    bool rollback = true;  // also take every step back and run it again
    bool random = true;    // with no inputs: every player presses at random, from the seed; false: nobody presses
    std::vector<Input> inputs;
};

class Replication : public SessionHooks {
public:
    // The session of this engine, made and hooked into its loop the first time.
    static Replication& of(Engine& engine);
    // Null when of() was never called.
    static Replication* find(Engine& engine);
    ~Replication() override;

    SessionRole role() const;
    // Takes a listening transport: the engine is the server now, or, when it already is, has one more way in.
    Result<void> host(std::unique_ptr<Transport> transport, const ServerOptions& options = {});
    // Takes a connecting transport. The client loads the server's scene, is told the world, and is joined().
    // With `again`, a client whose connection is lost connects by itself for as long as the server keeps its place.
    Result<void> join(std::unique_ptr<Transport> transport, TransportFactory again = {}, JoinOptions options = {});
    // The match this engine plays or watches so far, as an input replay ({"frames": {}, "match": {...}}).
    Result<Json> match_replay() const;
    // Plays the "match" of one, without a session: the same project and engine as recorded it.
    Result<void> play(const Json& match);
    // `end`: a server that would be followed by another player (Migration) ends the session for everybody instead.
    void leave(std::string_view reason = "left", bool end = false);

    // Ways in besides an address (docs/NETWORKING_REALTIME.md).
    // Server: a room on a relay as one more way in, or the only one. `relay` is the address it was given (net.info).
    // At most one room a session; its code comes with NetEvent::Type::Room.
    Result<void> host_room(std::unique_ptr<RelayTransport> transport, std::string relay,
                           const ServerOptions& options = {});
    // Server: answers who looks for games on the local network. The number of players is kept up to date.
    Result<void> announce(std::unique_ptr<lan::Host> host, lan::Advert advert);
    // Looks for games on the local network for `seconds` while the game runs; the scripts then get the list.
    Result<void> discover(std::unique_ptr<lan::Browser> browser, double seconds);
    // The server's key, made the first time and the same for every way in until the session ends.
    Result<NetIdentity> identity();
    // The options of the running server session, or null.
    const ServerOptions* hosted_options() const;
    // The UDP port a server listens on, told by who opened it; 0 = none.
    void set_listen_port(std::uint16_t port);
    std::uint16_t listen_port() const;
    bool has_room() const;
    // The session's clock, in microseconds (set_clock).
    std::uint64_t now_us() const;
    // What relay rooms and LAN discovery run on; empty = this computer's sockets (tests give their own).
    void set_relay_dialer(RelayDialer dialer);
    void set_lan_system(lan::System system);
    const RelayDialer& relay_dialer() const;
    const lan::System& lan_system() const;

    bool joined() const;
    std::uint32_t local_peer() const;          // 0 on the server
    std::vector<std::uint32_t> peers() const;  // server: the clients that said hello, ascending

    // Server: entities (those with Networked.owner 0 are the server's) and what each client is interested in.
    Result<void> set_owner(Entity e, std::uint32_t peer);
    Result<void> set_team(std::uint32_t peer, std::int32_t team);
    void set_radius(float radius);
    // Client: a point of the world it wants to hear about besides its own entities (a spectator's camera).
    void set_view(const DVec3& absolute);

    // A harness that connects the players of one process itself (NetPlaySession, fa/runtime/net_play.h): while set,
    // net.host takes `ways` (the server's end of each link) instead of opening anything, and net.join and net.discover
    // open nothing. A match hosted then has `players`.
    void set_harness(std::vector<std::unique_ptr<Transport>> ways, int players);
    void end_harness();
    bool harnessed() const;
    // For net.host while harnessed: keeps what the game asked for and hands the links over (none the second time).
    std::vector<std::unique_ptr<Transport>> take_harness_ways(const Json& asked);
    int harness_players() const;
    Json harness_asked() const;  // null when net.host was not called

    void register_call(std::string name, const CallSpec& spec, CallHandler handler);
    // For calls no register_call named (a script host's).
    void set_call_fallback(const CallSpec& spec, CallHandler handler);
    // `peer` for CallTarget::Peer; `entity` for Owner (whose owner) and for calls with CallPermission::Owner. A server
    // calling Server runs its own handler. Reliable calls arrive once and in order, the others may be lost. Those made to
    // a client that lost its connection are kept for it (256 calls and 256 KB at most) until it is back or given up.
    Result<void> call(std::string_view name, const Json& args, CallTarget target, std::uint32_t peer = 0,
                      Entity entity = kNullEntity, bool reliable = true);
    void add_listener(NetListener listener);

    // In a match (Rollback, Lockstep): `name` and `args` travel with this player's input, and every machine gets them in
    // the same step, in player order, as NetEvent::Command.
    Result<void> command(std::string_view name, const Json& args);
    // The command net.sync_test. Loads the scene, runs it and loads the scene that was there again. Outside a session and
    // outside scripts.
    Result<Json> sync_test(const SyncTestOptions& options);
    SessionMode mode() const;  // Replicate while no session runs

    // Peers, entities and the bytes each entity and field has cost (net.info).
    Json info() const;
    // The time the transports are given, in microseconds; by default the machine's clock (tests use their own).
    void set_clock(std::function<std::uint64_t()> nowUs);

    // The engine's loop.
    void receive() override;
    void before_step() override;
    void after_step() override;
    void scene_loaded() override;
    Input& input_for(Entity e, Input& local) override;
    bool routes_input() const override;
    void frame_starts(double dt, int steps) override;
    int adjust_steps(int steps) override;
    void frame_ran(double dt) override;
    void input_frame_ended() override;
    bool replaying() const override;
    bool match_steps(double dt, int steps) override;
    bool match_running() const override;
    bool in_match() const override;
    bool holds_scene_change() const override;
    Input* input_after_await(Input& local) override;
    void spawned(Entity e, Entity by) override;
    // Whether `e` and its behaviours are predicted on this machine (Networked.predict).
    bool predicts(Entity e) const;
    void past_begin(Entity by) override;
    void past_end() override;

    struct State;  // internal

private:
    explicit Replication(std::unique_ptr<State> state);
    friend struct ReplicationTestAccess;
    friend class NetPlaySession;  // compares a server's world with its clients'
    std::unique_ptr<State> s_;
};

// Empty when the world of `engine` may be put back in time; otherwise the refusal, to show as it is (a session cannot
// follow a world that goes back).
std::string rewind_refusal(Engine& engine);

}  // namespace fa::net
