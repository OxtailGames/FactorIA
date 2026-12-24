// A client that drops and comes back (docs/MULTIPLAYER.md, "When somebody drops"). The server gives every client a
// secret with its Welcome and keeps the place of one whose connection was lost, its number and its entities with it,
// for ServerOptions::reconnectSeconds; the client connects again by itself and shows the secret. A client that left on
// purpose, was refused or broke the protocol is not waited for.
#include <algorithm>
#include <span>

#include "fa/core/crypto.h"
#include "net_internal.h"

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

// The link of a client that is connecting again goes; what it knows of the world stays until the server answers.
void drop_link(State& s) {
    for (const Link& link : s.links) {
        link.transport->close("reconnecting");
        link.transport->update(s.now());
        s.game.netHub.remove(link.name);
    }
    s.links.clear();
}

}  // namespace

ResumeToken read_token(BitReader& in) {
    ResumeToken token{};
    for (std::uint8_t& byte : token) byte = in.u8();
    return token;
}

// ---- server --------------------------------------------------------------------------------------------------------

void server_new_secret(State& s, Peer& peer) {
    peer.resume.seconds = 0;
    if (s.server->options.reconnectSeconds > 0 && make_token(peer.resume.token))
        peer.resume.seconds = static_cast<std::uint32_t>(s.server->options.reconnectSeconds);
}

void server_write_secret(const Peer& peer, BitWriter& out) {
    out.varuint(peer.resume.seconds);
    if (peer.resume.seconds > 0) write_token(out, peer.resume.token);
}

bool server_hold(State& s, std::uint32_t id) {
    ServerState& server = *s.server;
    const auto it = server.peers.find(id);
    if (it == server.peers.end()) return false;
    const Peer& peer = it->second;
    // Only one that had the world is one the game knows about.
    if (!peer.hello || peer.closing || !peer.resume.joinedOnce || peer.resume.seconds == 0) return false;
    Away away{std::move(it->second), std::uint64_t{peer.resume.seconds} * 1'000'000u};
    server.peers.erase(it);
    FA_INFO("net", "peer {} lost its connection: its place is kept for {} s", id, away.peer.resume.seconds);
    server.away.insert_or_assign(id, std::move(away));
    s.emit({NetEvent::Type::Reconnecting, id, kNullEntity, 0, {}});
    return true;
}

Peer* server_resume(State& s, std::uint32_t fresh, std::uint32_t id, const ResumeToken& token) {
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
    const bool current = matches(token, old->resume.token);
    if (!current && !(old->resume.previous && matches(token, *old->resume.previous))) return nullptr;
    ResumeToken next{};
    if (!make_token(next)) return nullptr;
    // Until the client shows it has the new secret, the one it used still serves: the answer may be lost on the way.
    if (current) old->resume.previous = old->resume.token;
    old->resume.token = next;
    old->resume.returning = true;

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
    Peer& peer = server.peers.insert_or_assign(id, std::move(back)).first->second;
    FA_INFO("net", "peer {} is back", id);
    if (!noticed) s.emit({NetEvent::Type::Reconnecting, id, kNullEntity, 0, {}});
    return &peer;
}

NetEvent::Type server_joined(Peer& peer) {
    const bool back = peer.resume.returning;
    peer.resume.returning = false;
    peer.resume.joinedOnce = true;
    return back ? NetEvent::Type::Reconnected : NetEvent::Type::Joined;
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
    if (r.seconds == 0 || !s.again || !c.rejected.empty()) return false;
    const bool lostLink = event.reason == DisconnectReason::Timeout;
    // While it connects again, a server that cannot be reached yet is asked again; one that closed is not.
    const bool trying = r.reconnecting && !c.welcomed &&
                        (event.reason == DisconnectReason::Failed || event.reason == DisconnectReason::ServerFull);
    if (!r.joinedOnce || !(lostLink || trying)) return false;
    const bool first = !r.reconnecting || c.welcomed;
    r.why = event.text.empty() ? std::string(reason_name(event.reason)) : event.text;
    r.dropped = true;
    if (first) {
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
    if (first) s.emit({NetEvent::Type::Reconnecting, c.localPeer, kNullEntity, 0, {}});
    return true;
}

void client_resume_update(State& s) {
    ClientState& c = *s.client;
    ClientResume& r = c.resume;
    if (r.dropped) {
        drop_link(s);
        r.dropped = false;
    }
    // Once the server has answered, the connection's own timeouts are what watch it.
    if (!r.reconnecting || c.welcomed) return;
    const std::uint64_t step = waited(r.clockUs, s.now());
    if (step >= r.leftUs) return s.lost("could not connect again in " + std::to_string(r.seconds) + " s: " + r.why);
    r.leftUs -= step;
    r.waitUs -= std::min(r.waitUs, step);
    if (!s.links.empty() || r.waitUs > 0) return;
    auto transport = s.again();
    Result<void> added = transport.ok() ? s.add_link(std::move(transport.value())) : Result<void>(transport.error());
    if (!added) {
        r.why = added.error().message;
        r.waitUs = kRetryUs;
    }
}

}  // namespace fa::net
