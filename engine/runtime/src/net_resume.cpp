// A client that drops and comes back (docs/MULTIPLAYER.md, "When somebody drops"). The server gives every client a
// secret with its Welcome and keeps the place of one whose connection was lost, its number and its entities with it,
// for ServerOptions::reconnectSeconds; the client connects again by itself and shows the secret. A client that left on
// purpose, was refused or broke the protocol is not waited for.
#include <algorithm>
#include <deque>
#include <span>
#include <utility>

#include "fa/core/crypto.h"
#include "net_grab.h"
#include "net_rig.h"
#include "net_internal.h"
#include "net_match.h"

namespace fa::net {

namespace {

using State = Replication::State;

// One update counts for this much of a wait at most: a long load, or an app in the background, is no time spent
// waiting.
constexpr std::uint64_t kMaxWaitStepUs = 1'000'000;
constexpr std::uint64_t kRetryUs = 1'000'000;

std::uint64_t waited(std::uint64_t& clockUs, std::uint64_t now) {
    const std::uint64_t step = now > clockUs ? std::min(now - clockUs, kMaxWaitStepUs) : 0;
    clockUs = now;
    return step;
}

bool make_token(ResumeToken& out) { return static_cast<bool>(crypto::random_bytes(std::span<std::uint8_t>(out))); }

bool matches(const ResumeToken& a, const ResumeToken& b) {
    return crypto::constant_time_equal(crypto::ByteView(a.data(), a.size()), crypto::ByteView(b.data(), b.size()));
}

void write_token(BitWriter& out, const ResumeToken& token) {
    for (const std::uint8_t byte : token) out.u8(byte);
}

}  // namespace

// The link of a client that is connecting again goes; what it knows of the world stays until the server answers.
void client_drop_link(State& s) {
    for (const Link& link : s.links) {
        link.transport->close("reconnecting");
        link.transport->update(s.now());
        s.game.netHub.remove(link.name);
    }
    s.links.clear();
}

ResumeToken read_token(BitReader& in) {
    ResumeToken token{};
    for (std::uint8_t& byte : token) byte = in.u8();
    return token;
}

// ---- server --------------------------------------------------------------------------------------------------------

void server_new_secret(State& s, Peer& peer) {
    peer.resume.seconds = 0;
    int seconds = s.server->options.reconnectSeconds;
    // With host migration every player has a secret: it is how the next server knows it.
    if (s.server->options.migration != Migration::Off) seconds = std::max(seconds, kHeirPlaceSeconds);
    if (seconds > 0 && make_token(peer.resume.token)) peer.resume.seconds = static_cast<std::uint32_t>(seconds);
}

void server_write_secret(const Peer& peer, BitWriter& out) {
    out.varuint(peer.resume.seconds);
    if (peer.resume.seconds > 0) write_token(out, peer.resume.token);
}

bool server_hold(State& s, std::uint32_t id) {
    ServerState& server = *s.server;
    const auto it = server.peers.find(id);
    // With host migration every player has a secret, for the next server: holding its place is the option's alone.
    if (it == server.peers.end() || server.options.reconnectSeconds == 0) return false;
    const Peer& peer = it->second;
    // Only one that had the world is one the game knows about.
    if (!peer.hello || peer.closing || !peer.resume.joinedOnce || peer.resume.seconds == 0) return false;
    Away away{std::move(it->second), std::uint64_t{peer.resume.seconds} * 1'000'000u};
    server.peers.erase(it);
    FA_INFO("net", "peer {} lost its connection: its place is kept for {} s", id, away.peer.resume.seconds);
    const bool wasReturning = away.peer.resume.returning;
    server.away.insert_or_assign(id, std::move(away));
    if (s.rig) s.rig->drop_peer(id);
    if (s.grab) s.grab->drop_peer(id, false);  // a hand that is not there holds nothing
    if (!wasReturning) s.emit({NetEvent::Type::Reconnecting, id, kNullEntity, 0, {}});
    return true;
}

namespace {

std::size_t call_bytes(const PendingCall& call) { return call.name.size() + call.args.size(); }

std::size_t log_bytes(const Peer& peer) {
    std::size_t total = 0;
    for (const SentCall& sent : peer.log.sent) total += call_bytes(sent.call);
    return total;
}

bool about_entity(const PendingCall& call) { return call.e != kNullEntity || !call.about.null(); }

void warn_dropped(ServerState& server, const Peer& peer, const std::string& name) {
    const std::string message = "calls to peer " + std::to_string(peer.id) + " that lost its connection were dropped" +
                                ", from '" + name + "' on: more than " + std::to_string(kMaxKeptCalls) + " calls or " +
                                std::to_string(kMaxKeptCallBytes / 1024) + " KB were waiting for it";
    if (server.warned.size() < 256 && server.warned.insert(message).second) FA_WARN("net", "{}", message);
}

// What was sent and not confirmed goes back to the front of the queue, to be sent again.
void requeue_calls(State& s, Peer& peer, std::uint32_t callsSeen) {
    server_calls_seen(peer, callsSeen);
    if (peer.log.lost > peer.log.seen) warn_dropped(*s.server, peer, peer.log.lostName);
    peer.log.lost = 0;
    peer.log.full = false;
    std::erase_if(peer.calls, [](const PendingCall& call) { return !call.reliable; });  // may be lost, and are
    for (auto it = peer.log.sent.rbegin(); it != peer.log.sent.rend(); ++it) peer.calls.push_front(std::move(it->call));
    peer.log.sent.clear();
    for (PendingCall& call : peer.calls) call.tick = s.tick;  // the wait for its entity starts now
}

}  // namespace

void server_record_call(Peer& peer, std::uint32_t seq, const PendingCall& call) {
    CallLog& log = peer.log;
    if (log.sent.size() < kMaxKeptCalls && log_bytes(peer) + call_bytes(call) <= kMaxKeptCallBytes) {
        log.sent.push_back({seq, call});
        return;
    }
    if (log.lost <= log.seen) log.lostName = call.name;
    log.lost = seq;
}

void server_calls_seen(Peer& peer, std::uint32_t seq) {
    CallLog& log = peer.log;
    log.seen = std::max(log.seen, std::min(seq, log.seq));  // a client cannot have what was not sent
    while (!log.sent.empty() && log.sent.front().seq <= log.seen) log.sent.pop_front();
}

void server_keep_call(ServerState& server, Peer& peer, const PendingCall& call) {
    std::size_t bytes = log_bytes(peer) + call_bytes(call);
    for (const PendingCall& queued : peer.calls) bytes += call_bytes(queued);
    if (!peer.log.full && peer.log.sent.size() + peer.calls.size() < kMaxKeptCalls && bytes <= kMaxKeptCallBytes) {
        peer.calls.push_back(call);
        return;
    }
    peer.log.full = true;
    warn_dropped(server, peer, call.name);
}

void server_drop_entity_calls(Peer& peer, bool queued) {
    std::erase_if(peer.log.sent, [](const SentCall& sent) { return about_entity(sent.call); });
    if (queued) std::erase_if(peer.calls, about_entity);
}

Peer* server_resume(State& s, std::uint32_t fresh, std::uint32_t id, const ResumeToken& token,
                    std::uint32_t callsSeen) {
    ServerState& server = *s.server;
    const auto held = server.away.find(id);
    Peer* old = nullptr;
    if (held != server.away.end()) {
        old = &held->second.peer;
    } else if (const auto it = server.peers.find(id); it != server.peers.end() && id != fresh) {
        // The client noticed before the server did: its old connection is still here.
        if (it->second.hello && !it->second.closing && it->second.resume.joinedOnce) old = &it->second;
    }
    if (!old || old->resume.seconds == 0) return nullptr;
    // One taken over from another server is known by the hash of its secret.
    const ResumeToken proof = old->resume.hashed ? token_hash(token) : token;
    const bool current = matches(proof, old->resume.token);
    if (!current && !(old->resume.previous && matches(proof, *old->resume.previous))) return nullptr;
    ResumeToken next{};
    if (!make_token(next)) return nullptr;
    // Until the client shows it has the new secret, the one it used still serves: the answer may be lost on the way.
    if (old->resume.hashed)
        old->resume.previous = token;
    else if (current)
        old->resume.previous = old->resume.token;
    old->resume.hashed = false;
    old->resume.token = next;
    // One that had not finished coming back was said to be reconnecting already.
    const bool wasReturning = std::exchange(old->resume.returning, true);

    const std::size_t link = server.peers.at(fresh).link;
    const PeerId remote = server.peers.at(fresh).remote;
    server.peers.erase(fresh);
    const bool noticed = held != server.away.end();
    Peer back = std::move(*old);
    if (noticed)
        server.away.erase(held);
    else
        s.links[back.link].transport->disconnect(back.remote, "replaced by a reconnection");
    back.link = link;
    back.remote = remote;
    back.stuck = false;
    back.hasView = false;
    // It is told the whole world again: nothing of it is on its machine already.
    back.spawnKeys.clear();
    back.predictedSpawns.clear();
    Peer& peer = server.peers.insert_or_assign(id, std::move(back)).first->second;
    requeue_calls(s, peer, callsSeen);
    FA_INFO("net", "peer {} is back", id);
    if (!noticed && !wasReturning) s.emit({NetEvent::Type::Reconnecting, id, kNullEntity, 0, {}});
    return &peer;
}

void server_joined(Peer& peer, std::vector<std::pair<std::uint32_t, NetEvent::Type>>& out) {
    const bool back = peer.resume.returning;
    const bool newScene = peer.resume.joinedGeneration != peer.generation;
    peer.resume.returning = false;
    peer.resume.joinedOnce = true;
    peer.resume.joinedGeneration = peer.generation;
    // The scripts of a scene loaded while it was away did not find it among the peers: they hear that it joined.
    if (!back || newScene) out.emplace_back(peer.id, NetEvent::Type::Joined);
    if (back) out.emplace_back(peer.id, NetEvent::Type::Reconnected);
}

void server_resume_update(State& s) {
    ServerState& server = *s.server;
    const std::uint64_t step = waited(server.awayClockUs, s.now());
    std::vector<std::uint32_t> expired;
    for (auto& [id, away] : server.away) {
        if (away.leftUs > step)
            away.leftUs -= step;
        else
            expired.push_back(id);
    }
    for (const std::uint32_t id : expired) {
        server.away.erase(id);
        server_left(s, id);
    }
}

// ---- client --------------------------------------------------------------------------------------------------------

void client_write_secret(const ClientState& c, BitWriter& out) {
    out.flag(c.resume.reconnecting);
    if (!c.resume.reconnecting) return;
    out.varuint(c.localPeer);
    write_token(out, c.resume.token);
    out.varuint(c.resume.callsSeen);
}

NetEvent::Type client_joined(ClientState& c) {
    const bool back = c.resume.reconnecting;
    c.resume.reconnecting = false;
    c.resume.joinedOnce = true;
    return back ? NetEvent::Type::Reconnected : NetEvent::Type::Joined;
}

bool client_dropped(State& s, const Event& event) {
    ClientState& c = *s.client;
    ClientResume& r = c.resume;
    if (r.seconds == 0 || !s.again || !c.rejected.empty() || (s.match && !s.match->can_reconnect())) return false;
    const bool gone = host_gone(s, event);
    const bool lostLink = event.reason == DisconnectReason::Timeout;
    // While it connects again, a server that cannot be reached yet is asked again; one that closed is not.
    const bool trying = r.reconnecting && !c.welcomed &&
                        (event.reason == DisconnectReason::Failed || event.reason == DisconnectReason::ServerFull);
    if (!r.joinedOnce || !(lostLink || trying || gone)) return false;
    const bool first = !r.reconnecting;  // no Reconnecting again before there has been a Reconnected
    const bool afresh = first || c.welcomed;
    r.why = event.text.empty() ? std::string(reason_name(event.reason)) : event.text;
    r.dropped = true;
    if (afresh) {
        FA_WARN("net", "the connection was lost ({}): connecting again for {} s", r.why, r.seconds);
        r.reconnecting = true;
        r.leftUs = std::uint64_t{r.seconds} * 1'000'000u;
        r.clockUs = s.now();
        r.waitUs = 0;
    } else {
        r.waitUs = kRetryUs;
    }
    // What belonged to the connection starts again; the world and what was received of it stay until the answer.
    c.helloSent = c.welcomed = c.awaitingScene = c.ready = c.joined = false;
    c.haveOffset = c.ackDue = false;
    c.ackLatest = 0;
    c.ackMask = 0;
    c.lastPacketTick = 0;
    c.viewDue = c.hasView;
    client_stop_predicting(s);
    if (!s.takeover && s.road && !c.heirs.heirs.empty()) client_host_lost(s, gone && !lostLink);
    if (first) s.emit({NetEvent::Type::Reconnecting, c.localPeer, kNullEntity, 0, {}});
    return true;
}

void client_resume_update(State& s) {
    ClientState& c = *s.client;
    ClientResume& r = c.resume;
    if (r.dropped) {
        client_drop_link(s);
        r.dropped = false;
    }
    // Once the server has answered, the connection's own timeouts are what watch it.
    if (!r.reconnecting || c.welcomed) return;
    const std::uint64_t step = waited(r.clockUs, s.now());
    if (step >= r.leftUs) {
        if (s.takeover) return s.lost("the host is gone and nobody took its place: " + r.why);
        return s.lost("could not connect again in " + std::to_string(r.seconds) + " s: " + r.why);
    }
    r.leftUs -= step;
    r.waitUs -= std::min(r.waitUs, step);
    if (s.takeover) {
        client_migrate_update(s, step);
        if (s.role != SessionRole::Client) return;  // this machine is the server now
    }
    if (!s.links.empty() || r.waitUs > 0) return;
    auto transport = s.again();
    Result<void> added = transport.ok() ? s.add_link(std::move(transport.value())) : Result<void>(transport.error());
    if (!added) {
        r.why = added.error().message;
        r.waitUs = kRetryUs;
    }
}

}  // namespace fa::net
