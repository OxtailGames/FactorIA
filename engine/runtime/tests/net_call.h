#pragma once
// A command of the engine, for the tests of multiplayer sessions. The small web player ('playable' profile) plays
// matches as every player does but leaves the net.* commands out (they are for development), so there this asks the
// session itself what the command would, and the same tests run in it.
#include <string>
#include <string_view>

#include "fa/core/command.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/replication.h"

#include "../src/net_internal.h"

inline fa::CommandResult net_call(fa::Engine& engine, const std::string& name, const fa::Json& args) {
    using fa::Json;
    if (engine.commands().has(name)) return engine.commands().call(name, args);
    fa::CommandResult out;
    out.ok = true;
    try {
        fa::net::Replication* session = fa::net::Replication::find(engine);
        if (name == "net.info") {
            out.result = session ? session->info() : Json::object({{"role", "off"}});
            if (Json narrowed = engine.runtime_impl().scripts.net_narrowed(); !narrowed.empty())
                out.result["narrowed"] = std::move(narrowed);
        } else if (name == "net.host") {
            out.result = fa::net::host_session(engine, args);
        } else if (name == "net.join") {
            out.result = fa::net::join_session(engine, args);
        } else if (name == "net.leave") {
            const bool running = session && session->role() != fa::net::SessionRole::Off;
            const bool forAll = args.value("end", false);
            if (running) session->leave(forAll ? "the host ended the match" : "left", forAll);
            out.result = Json::object({{"left", running}});
        } else if (name == "net.replay_save" && session && !args.contains("path")) {
            auto replay = session->match_replay();
            out.ok = replay.ok();
            if (replay)
                out.result = Json::object({{"steps", replay.value()["match"]["steps"]}, {"replay", replay.value()}});
            else
                out.error = Json::object({{"message", replay.error().message}, {"hint", replay.error().hint}});
        } else {
            return engine.commands().call(name, args);
        }
    } catch (const fa::CommandError& e) {
        out.ok = false;
        out.error = Json::object({{"code", e.code}, {"message", e.what()}, {"hint", e.hint}});
    }
    return out;
}
