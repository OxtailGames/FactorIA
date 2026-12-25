// The ways into a session besides an address: a room on a relay and games found on the local network
// (fa/platform/net/relay.h, lan.h; docs/NETWORKING_REALTIME.md).
#include <algorithm>

#include "net_internal.h"

namespace fa::net {

Json found_games(const std::vector<lan::FoundHost>& hosts) {
    Json games = Json::array();
    for (const lan::FoundHost& host : hosts)
        games.push_back(Json::object({{"name", host.advert.name},
                                      {"players", host.advert.players},
                                      {"maxPlayers", host.advert.maxPlayers},
                                      {"version", host.advert.version},
                                      {"extra", host.advert.extra},
                                      {"address", host.address.to_string()}}));
    return games;
}

void link_failed(Replication::State& s, std::size_t link, std::string why) {
    if (why.empty()) why = "the way in failed";
    if (s.links[link].failure.empty()) FA_WARN("net", "{}", why);
    s.links[link].failure = why;
    s.links[link].room.clear();
    const bool open = std::any_of(s.links.begin(), s.links.end(), [](const Link& l) { return l.failure.empty(); });
    // Nobody is here and nobody can arrive: the session is over, and says why.
    if (!open && s.server && s.server->peers.empty()) s.lost(std::move(why));
}

void ways_update(Replication::State& s) {
    if (s.browser) {
        s.browser->update(s.now());
        if (s.now() >= s.browseUntil) {
            s.scriptEvents.push_back(
                Json::object({{"k", "event"}, {"type", "discovered"}, {"games", found_games(s.browser->hosts())}}));
            s.browser.reset();
        }
    }
    if (s.role != SessionRole::Server) return;
    // The last client left after the last way in failed (link_failed).
    const bool closed = !s.links.empty() &&
                        std::all_of(s.links.begin(), s.links.end(), [](const Link& l) { return !l.failure.empty(); });
    if (closed && s.server->peers.empty() && !s.leaving) return s.lost(s.links.back().failure);
    for (Link& link : s.links) {
        if (!link.relay || !link.failure.empty()) continue;
        std::string code = link.relay->room_code();
        if (code.empty() || code == link.room) continue;
        link.room = std::move(code);
        s.emit({NetEvent::Type::Room, 0, kNullEntity, 0, link.room});
    }
    if (!s.lanHost) return;
    int players = s.game.cfg.dedicatedServer ? 0 : 1;
    for (const auto& [id, peer] : s.server->peers)
        if (peer.hello && !peer.closing && !peer.watching) ++players;
    if (players != s.advert.players) {
        s.advert.players = players;
        if (const auto set = s.lanHost->set(s.advert); !set) FA_WARN("net", "{}", set.error().to_string());
    }
    s.lanHost->update(s.now());
}

void ways_info(const Replication::State& s, Json& out) {
    for (const Link& link : s.links) {
        if (!link.relay) continue;
        Json relay = Json::object({{"server", link.relayServer}, {"room", link.room}});
        if (!link.failure.empty()) relay["failed"] = link.failure;
        out["relay"] = std::move(relay);
    }
    if (s.lanHost)
        out["lan"] = Json::object({{"name", s.advert.name}, {"extra", s.advert.extra}, {"port", s.advert.port}});
}

Result<void> Replication::host_room(std::unique_ptr<RelayTransport> transport, std::string relay,
                                    const ServerOptions& options) {
    if (has_room())
        return Error{"this session already has a room on a relay", "Call net.leave first to make another one."};
    RelayTransport* room = transport.get();
    if (auto hosted = host(std::move(transport), options); !hosted) return hosted.error();
    s_->links.back().relay = room;
    s_->links.back().relayServer = std::move(relay);
    return {};
}

Result<void> Replication::announce(std::unique_ptr<lan::Host> host, lan::Advert advert) {
    if (s_->role != SessionRole::Server)
        return Error{"only a server answers who looks for games", "Call net.host first."};
    s_->lanHost = std::move(host);
    s_->advert = std::move(advert);
    return {};
}

Result<void> Replication::discover(std::unique_ptr<lan::Browser> browser, double seconds) {
    if (s_->browser) return Error{"a search of the local network is already running", "Wait for its answer."};
    s_->browser = std::move(browser);
    s_->browseUntil = s_->now() + static_cast<std::uint64_t>(std::clamp(seconds, 0.0, 60.0) * 1e6);
    return {};
}

Result<NetIdentity> Replication::identity() {
    if (!s_->identity) {
        auto made = NetIdentity::generate();
        if (!made) return made.error();
        s_->identity = made.value();
    }
    return *s_->identity;
}

const ServerOptions* Replication::hosted_options() const { return s_->server ? &s_->server->hosted : nullptr; }

void Replication::set_listen_port(std::uint16_t port) { s_->listenPort = port; }
std::uint16_t Replication::listen_port() const { return s_->listenPort; }

bool Replication::has_room() const {
    return std::any_of(s_->links.begin(), s_->links.end(), [](const Link& l) { return l.relay && l.failure.empty(); });
}

void Replication::set_relay_dialer(RelayDialer dialer) { s_->relayDialer = std::move(dialer); }
void Replication::set_lan_system(lan::System system) { s_->lanSystem = std::move(system); }
const RelayDialer& Replication::relay_dialer() const { return s_->relayDialer; }
const lan::System& Replication::lan_system() const { return s_->lanSystem; }

}  // namespace fa::net
