// The script side of a multiplayer session (`net`; docs/MULTIPLAYER.md): what the host hands the scripts, and what it
// asks them. The session itself is the host's (fa/runtime/replication.h).
#include <map>

#include "script_internal.h"

namespace fa {

void ScriptSystem::deliver_net(Json list) {
    Impl& I = *impl_;
    if (!I.initialized || !list.is_array() || list.empty()) return;
    const Impl::FrameScope frameScope(I);
    InboxDelivery delivery{InboxKind::Net, std::move(list), {}};
    if (I.netLive) return I.hand_over(delivery);
    I.deliver(std::move(delivery));
}

void ScriptSystem::set_net_live(bool on) { impl_->netLive = on; }
void ScriptSystem::reset_modules() { impl_->reset_modules(); }
void ScriptSystem::set_in_match_step(bool on) { impl_->inMatchStep = on; }
void ScriptSystem::set_outside_muted(bool on) { impl_->outsideMuted = on; }

Json ScriptSystem::net_call_spec(std::string_view name, Entity e) {
    Impl& I = *impl_;
    if (!I.initialized) return nullptr;
    const Impl::FrameScope frameScope(I);
    ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
    JsVal fn(I.ctx, JS_GetPropertyStr(I.ctx, I.hooks.get(), "netSpec"));
    JsVal n(I.ctx, JS_NewStringLen(I.ctx, name.data(), name.size()));
    JsVal h(I.ctx, e == kNullEntity ? JS_NULL : JS_NewFloat64(I.ctx, static_cast<double>(e.bits())));
    bool failed = false;
    JsVal r(I.ctx, I.call("net call declarations", "", fn.get(), I.hooks.get(), {n.get(), h.get()}, &failed));
    return failed ? Json(nullptr) : I.to_json(r.get());
}

Result<void> ScriptSystem::net_command_call(const Json& args) {
    Impl& I = *impl_;
    if (!I.initialized) return Error{"the game has no scripts running", "A call is run by the scripts of a project."};
    const Impl::FrameScope frameScope(I);
    ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
    JsVal fn(I.ctx, JS_GetPropertyStr(I.ctx, I.hooks.get(), "netCommandCall"));
    JsVal a(I.ctx, I.from_json(args));
    bool failed = false;
    JsVal r(I.ctx, I.call("net.call", "", fn.get(), I.hooks.get(), {a.get()}, &failed));
    I.run_jobs();
    if (failed) return Error{"the call failed", "See game.logs."};
    const Json out = I.to_json(r.get());
    if (out.is_object() && out.contains("error"))
        return Error{out.value("error", std::string()), out.value("hint", std::string())};
    return {};
}

Json ScriptSystem::net_narrowed() const {
    std::map<std::string, std::pair<std::uint8_t, int>> byPath;
    for (const auto& b : impl_->behaviours) {
        if (b->dead || b->runsOn == 0) continue;
        auto& entry = byPath[b->path];
        entry.first = b->runsOn;
        ++entry.second;
    }
    Json out = Json::array();
    for (const auto& [path, entry] : byPath)
        out.push_back(Json::object(
            {{"script", path}, {"runsOn", entry.first == 1 ? "server" : "owner"}, {"entities", entry.second}}));
    return out;
}

}  // namespace fa
