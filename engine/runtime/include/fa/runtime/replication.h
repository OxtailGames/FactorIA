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
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/internal/net_hooks.h"

namespace fa {
class Engine;
}

namespace fa::net {

enum class SessionRole : std::uint8_t { Off, Server, Client };

struct ServerOptions {
    float radius = 0;                            // metres for relevance "distance" without its own; 0 = no limit
    std::size_t maxBytesPerSecond = 64u * 1024;  // state bytes per client
    int maxPeers = 32;
    int sendRate = 30;  // state packets per second at most
};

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
        Joined,        // server: `peer` has the world. client: this machine has it
        Left,          // server: `peer` is gone
        Spawned,       // client: `entity` appeared
        Despawned,     // client: `entity` was destroyed on the server
        Irrelevant,    // client: `entity` is too far (or otherwise not of interest); it still lives on the server
        Owner,         // `entity` belongs to `peer` now
        Disconnected,  // client: the session ended; `text` says why
    };
    Type type = Type::Joined;
    std::uint32_t peer = 0;
    Entity entity = kNullEntity;  // destroyed right after the call for a spawned one that goes
    std::uint32_t netId = 0;
    std::string text;
};
using NetListener = std::function<void(const NetEvent&)>;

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
    Result<void> join(std::unique_ptr<Transport> transport);
    void leave(std::string_view reason = "left");
    bool joined() const;
    std::uint32_t local_peer() const;          // 0 on the server
    std::vector<std::uint32_t> peers() const;  // server: the clients that said hello, ascending

    // Server: entities (those with Networked.owner 0 are the server's) and what each client is interested in.
    Result<void> set_owner(Entity e, std::uint32_t peer);
    Result<void> set_team(std::uint32_t peer, std::int32_t team);
    void set_radius(float radius);
    // Client: a point of the world it wants to hear about besides its own entities (a spectator's camera).
    void set_view(const DVec3& absolute);

    void register_call(std::string name, const CallSpec& spec, CallHandler handler);
    // For calls no register_call named (a script host's).
    void set_call_fallback(const CallSpec& spec, CallHandler handler);
    // `peer` for CallTarget::Peer; `entity` for Owner (whose owner) and for calls with CallPermission::Owner. A server
    // calling Server runs its own handler. Reliable calls arrive once and in order, the others may be lost.
    Result<void> call(std::string_view name, const Json& args, CallTarget target, std::uint32_t peer = 0,
                      Entity entity = kNullEntity, bool reliable = true);
    void add_listener(NetListener listener);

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
    Input* input_after_await(Input& local) override;
    void spawned(Entity e, Entity by) override;
    // Whether `e` and its behaviours are predicted on this machine (Networked.predict).
    bool predicts(Entity e) const;
    void past_begin(Entity by) override;
    void past_end() override;

    struct State;  // internal

private:
    explicit Replication(std::unique_ptr<State> state);
    std::unique_ptr<State> s_;
};

// Empty when the world of `engine` may be put back in time; otherwise the refusal, to show as it is (a session cannot
// follow a world that goes back).
std::string rewind_refusal(Engine& engine);

}  // namespace fa::net
