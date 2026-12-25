#include "fa/tooling/relay_server.h"

#include <algorithm>
#include <cstring>

#include "fa/core/crypto.h"
#include "relay_lobbies.h"

namespace fa {

namespace relay = net::relay;

namespace {

constexpr u64 kCookieSlotUs = 10'000'000;
constexpr int kDatagramsPerEntrance = 4096;  // per update
// A host with heirs that has said nothing for this long is gone: the first heir may take its room, each next one
// kHeirStepUs later. A room nobody takes closes after kVacantUs.
constexpr u64 kHostGoneUs = 8'000'000;
constexpr u64 kHeirStepUs = 4'000'000;
constexpr u64 kVacantUs = 60'000'000;

u64 to_us(double seconds) { return u64(std::clamp(seconds, 1.0, 1e7) * 1e6); }

}  // namespace

bool RelayServer::Bucket::take(u64 nowUs, double perSecond, double burst, double amount) {
    if (!used) {
        tokens = burst;
        atUs = nowUs;
        used = true;
    }
    tokens = std::min(burst, tokens + perSecond * double(nowUs - atUs) / 1e6);
    atUs = nowUs;
    if (tokens < amount) return false;
    tokens -= amount;
    return true;
}

Result<std::unique_ptr<RelayServer>> RelayServer::make(const RelayConfig& config,
                                                       std::vector<std::unique_ptr<net::DatagramSocket>> entrances) {
    if (entrances.empty() ||
        std::any_of(entrances.begin(), entrances.end(), [](const auto& e) { return e == nullptr; }))
        return make_error("relay: no socket to listen on");
    std::array<u8, 32> secret{};
    auto random = crypto::random_bytes(secret);
    if (!random.ok()) return random.error();
    std::unique_ptr<RelayServer> relay(new RelayServer(config, std::move(entrances), secret));
    if (config.lobbies) {
        lobby::Config of;
        of.token = config.token;
        of.maxLobbies = config.maxLobbies;
        std::vector<net::DatagramSocket*> shared;
        for (const auto& e : relay->entrances_) shared.push_back(e.get());
        auto lobbies = RelayLobbies::make(of, shared, config.maxConnectionsPerAddress);
        if (!lobbies.ok()) return lobbies.error();
        relay->lobbies_ = std::move(lobbies.value());
    }
    return relay;
}

RelayServer::RelayServer(const RelayConfig& config, std::vector<std::unique_ptr<net::DatagramSocket>> entrances,
                         const std::array<u8, 32>& secret)
    : config_(config), entrances_(std::move(entrances)), secret_(secret) {
    config_.maxPeersPerRoom = std::clamp(config_.maxPeersPerRoom, 1, int(relay::kMaxRoomPeers));
}

RelayServer::~RelayServer() {
    for (const auto& [id, s] : sessions_) deny(s.entrance, s.address, s.nonce, relay::Denial::Busy);
    for (auto& e : entrances_) e->flush();
    crypto::secure_zero(secret_);
    crypto::secure_zero(config_.token.data(), config_.token.size());
}

RelayCounts RelayServer::counts() const {
    RelayCounts out = counts_;
    out.rooms = rooms_.size();
    std::size_t hosts = 0;  // a room that waits for an heir has none
    for (const auto& [code, room] : rooms_) hosts += room.host != 0 ? 1u : 0u;
    out.peers = sessions_.size() - hosts;
    if (lobbies_) {
        out.lobbies = lobbies_->lobbies();
        out.lobbyPlayers = lobbies_->players();
    }
    return out;
}

std::size_t RelayServer::update(u64 nowUs) {
    now_ = std::max(now_, nowUs);
    std::size_t arrived = 0;
    std::vector<net::Address> gone;
    for (std::size_t i = 0; i < entrances_.size(); ++i) {
        entrances_[i]->advance(now_);
        net::Address from;
        for (int n = 0; n < kDatagramsPerEntrance && entrances_[i]->receive(from, raw_); ++n) {
            ++arrived;
            // What is not the relay's own protocol is for the lobbies, which share its entrances.
            if (lobbies_ && !(raw_.size() >= 2 && raw_[0] == 'F' && raw_[1] == 'R'))
                lobbies_->feed(i, from, raw_);
            else
                handle(i, from);
        }
        // A stream that closed keeps its place until it has been silent: its owner may come back on another.
        gone.clear();
        entrances_[i]->take_closed(gone);
        if (lobbies_) lobbies_->closed(i, gone);
    }
    if (lobbies_) lobbies_->update(now_);
    if (now_ - sweptUs_ < 100'000 && sweptUs_ != 0) {
        for (auto& e : entrances_) e->flush();
        return arrived;
    }
    sweptUs_ = now_;
    std::vector<u64> idle;
    for (const auto& [id, s] : sessions_)
        if (now_ - s.heardUs >= to_us(config_.idleSeconds)) idle.push_back(id);
    for (const u64 id : idle) remove(id);
    std::vector<std::string> empty;  // rooms no heir came for
    for (const auto& [code, room] : rooms_)
        if (room.host == 0 && now_ >= room.vacantSinceUs + kVacantUs) empty.push_back(code);
    for (const std::string& code : empty) close_room(code);
    for (auto& e : entrances_) e->flush();
    return arrived;
}

void RelayServer::reply(std::size_t entrance, const net::Address& to, const relay::Message& message) {
    relay::encode(message, out_);
    entrances_[entrance]->send(to, out_);
}

void RelayServer::deny(std::size_t entrance, const net::Address& to, const relay::Id& nonce, relay::Denial reason) {
    relay::Message m;
    m.type = relay::Type::Denied;
    m.nonce = nonce;
    m.reason = u8(reason);
    reply(entrance, to, m);
}

// Who is in a room: an entrance that closes connections nobody claims (WebSocket) keeps this one.
void RelayServer::claim(const Session& s) { entrances_[s.entrance]->claim(s.address); }

// Rooms made or joined, or tried, per address (an IPv6 one counts by its /64). The bucket is chosen with the process's
// secret: nobody outside knows which other addresses share it.
bool RelayServer::may_try(const net::Address& from) {
    std::vector<u8> bytes{'t', 'r', 'y', u8(from.family)};
    bytes.insert(bytes.end(), from.ip.begin(), from.ip.begin() + std::ptrdiff_t(from.host_bytes()));
    const crypto::Digest mac = crypto::hmac_sha256(secret_, bytes);
    u64 hash = 0;
    std::memcpy(&hash, mac.data(), sizeof hash);
    const double perMinute = std::max(config_.maxTriesPerMinute, 1);
    return tries_[std::size_t(hash % tries_.size())].take(now_, perMinute / 60.0, perMinute);
}

bool RelayServer::others_send(const Room& room, const Session& but) const {
    const auto lately = [&](u64 id) {
        const Session& s = sessions_.at(id);
        return &s != &but && s.sentUs != 0 && now_ - s.sentUs < 1'000'000;
    };
    return (room.host != 0 && lately(room.host)) || std::any_of(room.clients.begin(), room.clients.end(), lately);
}

relay::Id RelayServer::cookie(std::size_t entrance, const net::Address& from, const relay::Id& nonce, u32 slot) const {
    std::vector<u8> bytes;
    bytes.push_back(u8(entrance));
    bytes.push_back(u8(from.family));
    bytes.insert(bytes.end(), from.ip.begin(), from.ip.end());
    for (int i = 0; i < 2; ++i) bytes.push_back(u8(from.port >> (8 * i)));
    for (int i = 0; i < 4; ++i) bytes.push_back(u8(from.scope >> (8 * i)));
    for (int i = 0; i < 4; ++i) bytes.push_back(u8(slot >> (8 * i)));
    bytes.insert(bytes.end(), nonce.begin(), nonce.end());
    const crypto::Digest mac = crypto::hmac_sha256(secret_, bytes);
    relay::Id out{};
    std::memcpy(out.data(), mac.data(), out.size());
    return out;
}

RelayServer::Session* RelayServer::session_of(std::size_t entrance, const net::Address& from, u64 id) {
    const auto it = sessions_.find(id);
    if (it == sessions_.end() || it->second.entrance != entrance || it->second.address != from) return nullptr;
    return &it->second;
}

void RelayServer::handle(std::size_t entrance, const net::Address& from) {
    if (!relay::decode(raw_, in_)) return;
    switch (in_.type) {
        case relay::Type::Hello: {
            relay::Message m;
            m.type = relay::Type::Challenge;
            m.nonce = in_.nonce;
            m.cookieSlot = u32(now_ / kCookieSlotUs);
            m.cookie = cookie(entrance, from, in_.nonce, m.cookieSlot);
            reply(entrance, from, m);
            return;
        }
        case relay::Type::Create:
        case relay::Type::Join: ask(entrance, from); return;
        default: break;
    }
    Session* s = session_of(entrance, from, in_.session);
    if (!s) return;
    if (in_.type == relay::Type::Data) {
        Room& room = rooms_.at(s->code);
        const double rate = std::max(config_.maxPacketsPerSecond, 1);
        const double bytesRate = double(std::max<u64>(config_.maxBytesPerSecondPerRoom, 1));
        const Session* to = nullptr;
        if (!s->host) {
            if (room.host != 0) to = &sessions_.at(room.host);
        } else {
            for (const u64 id : room.clients)
                if (sessions_.at(id).slot == in_.slot) to = &sessions_.at(id);
        }
        s->heardUs = now_;
        claim(*s);
        if (!to) return;
        s->sentUs = now_;
        const double size = double(in_.payload.size());
        const double burst = std::max(bytesRate, 65536.0);
        bool within = s->packets.take(now_, rate, rate);
        if (within && !s->host) {
            // One client does not spend the whole room: half of it while anyone else is sending.
            const double share = others_send(room, *s) ? 0.5 : 1.0;
            within = s->bytes.take(now_, bytesRate * share, burst * share, size);
        }
        if (!within || !room.bytes.take(now_, bytesRate, burst, size)) {
            ++counts_.droppedOverLimit;
            return;
        }
        relay::encode_data(0, s->host ? u16(0) : s->slot, in_.payload, out_);
        counts_.forwardedBytes += in_.payload.size();
        entrances_[to->entrance]->send(to->address, out_);
    } else if (in_.type == relay::Type::Ping) {
        s->heardUs = now_;
        claim(*s);
        s->direct = in_.direct;
        if (s->host) {
            tell_host(rooms_.at(s->code));
        } else {
            relay::Message m;
            m.type = relay::Type::Pong;
            m.session = in_.session;
            reply(entrance, from, m);
        }
    } else if (in_.type == relay::Type::Heirs) {
        if (!s->host) return;  // only who has the room says who may take it
        Room& room = rooms_.at(s->code);
        s->heardUs = now_;
        if (in_.list < room.heirList) return;  // one that was on its way for longer than a later one
        room.heirList = in_.list;
        room.heirs = in_.heirs;
    } else if (in_.type == relay::Type::Leave) {
        remove(in_.session);
    }
}

bool RelayServer::punching(const Session& host, const Session& client) const {
    // Within a family only: an IPv4 socket cannot send to an IPv6 address.
    return host.punch && client.punch && host.address.family == client.address.family &&
           entrances_[host.entrance]->transport_kind() == "udp" &&
           entrances_[client.entrance]->transport_kind() == "udp";
}

void RelayServer::welcome(u64 id) {
    const Session& s = sessions_.at(id);
    const Room& room = rooms_.at(s.code);
    relay::Message m;
    m.type = relay::Type::Welcome;
    m.nonce = s.nonce;
    m.session = id;
    m.code = s.code;
    m.seen = s.address;
    if (!s.host && room.host != 0 && punching(sessions_.at(room.host), s)) {
        m.other = sessions_.at(room.host).address;
        m.token = s.token;
    }
    reply(s.entrance, s.address, m);
}

void RelayServer::tell_host(Room& room) {
    if (room.host == 0) return;
    const Session& host = sessions_.at(room.host);
    relay::Message m;
    m.type = relay::Type::Peers;
    m.session = room.host;
    m.list = ++room.lists;
    const std::size_t count = room.clients.size();
    m.parts = u8(std::max<std::size_t>((count + relay::kPeersPerPart - 1) / relay::kPeersPerPart, 1));
    for (std::size_t part = 0; part < m.parts; ++part) {
        m.part = u8(part);
        m.peers.clear();
        for (std::size_t i = part * relay::kPeersPerPart; i < std::min(count, (part + 1) * relay::kPeersPerPart); ++i) {
            const Session& s = sessions_.at(room.clients[i]);
            relay::PeerEntry e;
            e.slot = s.slot;
            e.member = s.member;
            if (punching(host, s)) {
                e.punch = s.address;
                e.token = s.token;
            }
            m.peers.push_back(e);
        }
        reply(host.entrance, host.address, m);
    }
}

// The host named who may take its room, in order: the first once the host is gone, each next one a while later.
bool RelayServer::may_claim(const Room& room, const relay::Id& member) const {
    const auto found = std::find(room.heirs.begin(), room.heirs.end(), member);
    u64 goneUs = room.vacantSinceUs;
    if (room.host != 0) {
        goneUs = sessions_.at(room.host).heardUs + kHostGoneUs;
        if (now_ < goneUs) return false;  // the host is here
    } else if (member == room.hostMember) {
        return true;  // the host itself, back before any heir
    }
    return found != room.heirs.end() && now_ >= goneUs + u64(found - room.heirs.begin()) * kHeirStepUs;
}

void RelayServer::ask(std::size_t entrance, const net::Address& from) {
    const u32 slot = u32(now_ / kCookieSlotUs);
    if (in_.cookieSlot != slot && in_.cookieSlot + 1 != slot) return;
    const relay::Id expected = cookie(entrance, from, in_.nonce, in_.cookieSlot);
    if (!crypto::constant_time_equal(expected, in_.cookie)) return;
    // From here the sender is known to receive at this address. Nothing is removed until every check has passed.
    const auto here = std::make_pair(entrance, from);
    u64 before = 0;  // what this address is now
    if (const auto known = byAddress_.find(here); known != byAddress_.end()) {
        before = known->second;
        if (sessions_.at(before).nonce == in_.nonce) return welcome(before);  // asked again
    }
    const auto refuse = [&](relay::Denial reason) {
        ++counts_.refused;
        deny(entrance, from, in_.nonce, reason);
    };

    const bool host = in_.type == relay::Type::Create;
    std::string code = in_.code;
    // A host whose Welcome was lost asks for any code again: it means the room it has.
    if (host && code.empty() && before != 0) {
        const Session& was = sessions_.at(before);
        if (was.host && was.member == in_.member) code = was.code;
    }
    auto room = code.empty() ? rooms_.end() : rooms_.find(code);
    u64 replaced = 0;     // the place it comes back to: only who made it knows the member id
    bool taking = false;  // a host of a room somebody else made, or one that had no host
    if (room != rooms_.end()) {
        if (host) {
            if (room->second.host != 0 && sessions_.at(room->second.host).member == in_.member)
                replaced = room->second.host;
            else
                taking = may_claim(room->second, in_.member);
        } else {
            for (const u64 id : room->second.clients)
                if (sessions_.at(id).member == in_.member) replaced = id;
        }
    }
    // Coming back to one's own place is not one more try: others behind the same NAT may have spent them all.
    // But each one tells the host the list of its players again: past five at once, one a second. It asks again by itself.
    if (replaced == 0 && !may_try(from)) return refuse(relay::Denial::TooManyTries);
    if (replaced != 0 && !sessions_.at(replaced).returns.take(now_, 1, 5)) return;
    if (host && !config_.token.empty() && !taking) {  // an heir was named by a host that had the token
        const auto proof = relay::create_proof(config_.token, in_.cookie, in_.nonce);
        if (!crypto::constant_time_equal(proof, in_.proof)) return refuse(relay::Denial::BadToken);
    }
    if (host && room != rooms_.end() && replaced == 0 && !taking) return refuse(relay::Denial::CodeTaken);
    if (!host) {
        // The address that made the room asks to join it: there is no host left to join.
        if (room == rooms_.end() || (before != 0 && room->second.host == before)) return refuse(relay::Denial::NoRoom);
        // This address as somebody else, in the same room, is about to leave it.
        const std::vector<u64>& in = room->second.clients;
        const int leaving = before != 0 && std::find(in.begin(), in.end(), before) != in.end() ? 1 : 0;
        if (replaced == 0 && int(in.size()) - leaving >= room->second.maxPeers) return refuse(relay::Denial::RoomFull);
    }
    const u64 starting = before != replaced ? before : 0;  // the same address starting over, as somebody else
    std::size_t sameHost = 0;
    for (const auto& [id, s] : sessions_)
        sameHost += id != replaced && id != starting && s.address.same_host(from) ? 1u : 0u;
    // A room that waits for an heir holds no place of its host: its maker answers for it (but not when it asks for it).
    for (const auto& [name, r] : rooms_)
        sameHost += r.host == 0 && name != code && r.maker.same_host(from) ? 1u : 0u;
    if (sameHost >= std::size_t(std::max(config_.maxConnectionsPerAddress, 0))) return refuse(relay::Denial::Busy);
    const std::size_t closing = starting != 0 && sessions_.at(starting).host ? 1u : 0u;
    if (host && replaced == 0 && !taking && rooms_.size() - closing >= std::size_t(std::max(config_.maxRooms, 0)))
        return refuse(relay::Denial::Busy);
    if (starting != 0) remove(starting);

    u64 id = 0;
    std::array<u8, 8> random{};
    Session s;
    s.entrance = entrance;
    s.address = from;
    s.member = in_.member;
    s.nonce = in_.nonce;
    s.host = host;
    s.punch = in_.punch;
    s.heardUs = now_;
    if (replaced != 0) {
        const Session& was = sessions_.at(replaced);
        s.packets = was.packets;  // coming back does not refill what it may send
        s.bytes = was.bytes;
        s.returns = was.returns;
    }
    if (!crypto::random_bytes(s.token).ok()) return;
    while (id == 0 || sessions_.count(id) != 0) {
        if (!crypto::random_bytes(random).ok()) return;
        std::memcpy(&id, random.data(), sizeof id);
    }
    while (host && code.empty()) {
        std::array<u8, relay::kCodeLength> letters{};
        if (!crypto::random_bytes(letters).ok()) return;
        std::string made;
        for (const u8 b : letters) made += relay::kCodeLetters[b % relay::kCodeLetters.size()];
        if (rooms_.count(made) == 0) code = made;
    }
    s.code = code;
    if (host) {
        const bool fresh = rooms_.count(code) == 0;
        Room& made = rooms_[code];
        if (fresh) made.maker = from;
        if (replaced != 0) {
            byAddress_.erase({sessions_.at(replaced).entrance, sessions_.at(replaced).address});
            sessions_.erase(replaced);
        }
        if (taking) {
            if (made.host != 0) {  // the silent host's session goes without taking the room with it
                const Session& old = sessions_.at(made.host);
                deny(old.entrance, old.address, old.nonce, relay::Denial::CodeTaken);
                byAddress_.erase({old.entrance, old.address});
                sessions_.erase(made.host);
            }
            // Its own place as a client, when the Leave was lost.
            std::erase_if(made.clients, [&](u64 c) {
                const Session& was = sessions_.at(c);
                if (was.member != in_.member) return false;
                byAddress_.erase({was.entrance, was.address});
                sessions_.erase(c);
                return true;
            });
            std::erase(made.heirs, in_.member);
            made.heirList = 0;  // the new host numbers its lists by its own count
        }
        made.host = id;
        made.hostMember = in_.member;
        made.vacantSinceUs = 0;
        made.maxPeers = std::clamp(int(in_.maxPeers), 1, config_.maxPeersPerRoom);
    } else {
        Room& into = room->second;
        if (replaced != 0) {
            s.slot = sessions_.at(replaced).slot;
            byAddress_.erase({sessions_.at(replaced).entrance, sessions_.at(replaced).address});
            sessions_.erase(replaced);
            std::erase(into.clients, replaced);
        } else {
            const auto used = [&](u16 n) {
                return std::any_of(into.clients.begin(), into.clients.end(),
                                   [&](u64 c) { return sessions_.at(c).slot == n; });
            };
            while (into.nextSlot == 0 || used(into.nextSlot)) ++into.nextSlot;
            s.slot = into.nextSlot++;
        }
        into.clients.push_back(id);
    }
    sessions_.emplace(id, std::move(s));
    byAddress_[here] = id;
    claim(sessions_.at(id));
    welcome(id);
    tell_host(rooms_.at(code));
}

void RelayServer::remove(u64 id) {
    const auto it = sessions_.find(id);
    if (it == sessions_.end()) return;
    const std::string code = it->second.code;
    if (it->second.host) {
        Room& left = rooms_.at(code);
        // Only an heir who is in the room is worth waiting for.
        const bool heirHere = std::any_of(left.clients.begin(), left.clients.end(), [&](u64 c) {
            return std::find(left.heirs.begin(), left.heirs.end(), sessions_.at(c).member) != left.heirs.end();
        });
        if (!heirHere) return close_room(code);
        // The room waits for an heir; its clients stay in it.
        const u64 heardUs = it->second.heardUs;
        left.vacantSinceUs = now_ >= heardUs + kHostGoneUs ? heardUs + kHostGoneUs : now_;
        left.host = 0;
        byAddress_.erase({it->second.entrance, it->second.address});
        sessions_.erase(it);
        return;
    }
    byAddress_.erase({it->second.entrance, it->second.address});
    sessions_.erase(it);
    Room& room = rooms_.at(code);
    std::erase(room.clients, id);
    tell_host(room);
}

void RelayServer::close_room(const std::string& code) {
    const auto it = rooms_.find(code);
    if (it == rooms_.end()) return;
    std::vector<u64> all = it->second.clients;
    if (it->second.host != 0) all.push_back(it->second.host);
    for (const u64 id : all) {
        const Session& s = sessions_.at(id);
        deny(s.entrance, s.address, s.nonce, relay::Denial::NoRoom);
        byAddress_.erase({s.entrance, s.address});
        sessions_.erase(id);
    }
    rooms_.erase(it);
}

}  // namespace fa
