// The engine's side of lobbies (docs/MULTIPLAYER.md, "Lobbies and matchmaking"): it speaks the messages of
// fa/services/lobby.h with a relay or with the platform, tells the game what happens in its lobby and, when the game
// starts, makes the session (the owner hosts, the others join).
#pragma once

#include <functional>
#include <string>

#include "engine_impl.h"
#include "fa/core/json.h"
#include "fa/runtime/internal/net_hooks.h"

namespace fa::net {

class LobbyClient : public SessionHooks {
public:
    // Gets the answer: {"op": "ok", ...} or {"op": "error", "code", "message", "hint"?}. Once, from receive().
    using Done = std::function<void(const Json& reply)>;

    static LobbyClient& of(Engine& engine);

    // `op` as in net.lobby.<op> ("create", "set_data", "quick_match"...). An error: nothing was sent, `done` never runs.
    virtual Result<void> request(const std::string& op, const Json& args, Done done) = 0;
    // For a script: the answer comes to it as the reply `id`.
    virtual Result<void> request_for_script(const std::string& op, const Json& args, std::uint64_t id) = 0;
    virtual Json info() const = 0;

    void before_step() override {}
    void after_step() override {}
    void scene_loaded() override {}
};

}  // namespace fa::net

namespace fa {

// net.lobby.* and net.quick_match.
void register_lobby_commands(Engine& engine, Engine::Impl& I);

}  // namespace fa
