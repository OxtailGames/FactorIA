// The wire format is docs/design/NETWORK_PROTOCOL.md, "LAN discovery". Everything received is hostile input.
#include "fa/platform/net/lan.h"

#include <algorithm>
#include <array>
#include <deque>
#include <map>

#include "multicast_lock.h"
#include "wire.h"

namespace fa::net::lan {
namespace {

constexpr u8 kQuery = 1, kAnswer = 2;
constexpr u64 kAskEveryUs = 1'000'000;
constexpr u64 kForgetUs = 5'000'000;
constexpr std::size_t kNonces = 8;        // the last questions whose answers still count
constexpr int kDatagramsPerUpdate = 256;  // per socket
constexpr double kAnswersPerSecond = 20, kAnswersBurst = 40;
constexpr double kPerAskerPerSecond = 4, kPerAskerBurst = 8;

struct Bucket {
    double tokens = 0;
    u64 atUs = 0;
    bool used = false;
    bool take(u64 nowUs, double perSecond, double burst) {
        if (!used) {
            tokens = burst;
            atUs = nowUs;
            used = true;
        }
        tokens = std::min(burst, tokens + perSecond * double(nowUs - atUs) / 1e6);
        atUs = nowUs;
        if (tokens < 1) return false;
        tokens -= 1;
        return true;
    }
};

bool clean(std::string_view text) { return wire::printable_text(text) == text; }

void header(wire::Writer& w, u8 type, u64 nonce, std::string_view gameId) {
    w.u8_('F');
    w.u8_('L');
    w.u8_(1);
    w.u8_(type);
    w.u64_(nonce);
    w.text(gameId);
}

bool read_header(wire::Reader& r, u8 type, u64& nonce, std::string_view gameId) {
    if (r.u8_() != 'F' || r.u8_() != 'L' || r.u8_() != 1 || r.u8_() != type) return false;
    nonce = r.u64_();
    return r.text(kMaxGameIdBytes) == gameId && r.ok;
}

Result<void> check_game(std::string_view gameId) {
    if (gameId.empty() || gameId.size() > kMaxGameIdBytes || !clean(gameId))
        return make_error("lan: the game's id must be 1 to 128 bytes of clean text",
                          "Pass the `id` of factoria.json.");
    return {};
}

Result<void> check_advert(const Advert& a) {
    const auto bad = [](std::string_view what, const std::string& value, std::size_t max) -> Result<void> {
        if (value.size() <= max && clean(value)) return {};
        return make_error("lan: the " + std::string(what) + " is longer than " + std::to_string(max) +
                              " bytes, not UTF-8 or has control characters",
                          "Shorten it or clean it.");
    };
    if (auto r = bad("name", a.name, kMaxNameBytes); !r.ok()) return r;
    if (auto r = bad("version", a.version, kMaxVersionBytes); !r.ok()) return r;
    if (auto r = bad("extra text", a.extra, kMaxExtraBytes); !r.ok()) return r;
    if (a.port == 0) return make_error("lan: no port", "Set it to the port the game server listens on.");
    return {};
}

class HostImpl final : public Host {
public:
    HostImpl(std::string gameId, Advert advert, std::vector<std::unique_ptr<DatagramSocket>> sockets, u64 id)
        : gameId_(std::move(gameId)), advert_(std::move(advert)), sockets_(std::move(sockets)), id_(id) {}

    Result<void> set(const Advert& advert) override {
        if (auto r = check_advert(advert); !r.ok()) return r;
        advert_ = advert;
        return {};
    }

    void update(u64 nowUs) override {
        now_ = std::max(now_, nowUs);
        for (auto& socket : sockets_) {
            socket->advance(now_);
            Address from;
            for (int n = 0; n < kDatagramsPerUpdate && socket->receive(from, in_); ++n) answer(*socket, from);
            socket->flush();
        }
    }

private:
    void answer(DatagramSocket& socket, const Address& from) {
        if (in_.size() != kQueryBytes || !local_network(from)) return;
        wire::Reader r{in_};
        u64 nonce = 0;
        if (!read_header(r, kQuery, nonce, gameId_)) return;
        // Only our own game's questions spend the budget.
        u64 hash = u64(from.family);
        for (std::size_t i = 0; i < from.host_bytes(); ++i) hash = (hash ^ from.ip[i]) * 1099511628211ull;
        if (!askers_[std::size_t(hash % askers_.size())].take(now_, kPerAskerPerSecond, kPerAskerBurst) ||
            !all_.take(now_, kAnswersPerSecond, kAnswersBurst))
            return;
        out_.clear();
        wire::Writer w{out_};
        header(w, kAnswer, nonce, gameId_);
        w.u64_(id_);
        w.u16_(advert_.port);
        w.u16_(u16(std::clamp(advert_.players, 0, 0xffff)));
        w.u16_(u16(std::clamp(advert_.maxPlayers, 0, 0xffff)));
        w.text(advert_.name);
        w.text(advert_.version);
        w.u16_(u16(advert_.extra.size()));
        w.bytes(crypto::as_bytes(advert_.extra));
        if (out_.size() <= in_.size()) socket.send(from, out_);
    }

    std::string gameId_;
    Advert advert_;
    std::vector<std::unique_ptr<DatagramSocket>> sockets_;
    u64 id_;
    u64 now_ = 0;
    std::shared_ptr<void> lock_ = multicast_lock();
    Bucket all_;
    std::array<Bucket, 64> askers_{};
    std::vector<u8> in_, out_;
};

class BrowserImpl final : public Browser {
public:
    BrowserImpl(std::string gameId, std::vector<Link> links) : gameId_(std::move(gameId)), links_(std::move(links)) {}

    void update(u64 nowUs) override {
        now_ = std::max(now_, nowUs);
        for (auto& link : links_) link.socket->advance(now_);
        if (now_ >= nextAskUs_) ask();
        for (auto& link : links_) {
            Address from;
            for (int n = 0; n < kDatagramsPerUpdate && link.socket->receive(from, in_); ++n) hear(from);
            link.socket->flush();
        }
        std::erase_if(found_, [&](const auto& e) { return now_ - e.second.heardUs >= kForgetUs; });
    }

    std::vector<FoundHost> hosts() const override {
        std::vector<FoundHost> out;
        out.reserve(found_.size());
        for (const auto& [id, e] : found_) {
            out.push_back(e.host);
            out.back().ageSeconds = double(now_ - e.heardUs) / 1e6;
        }
        std::sort(out.begin(), out.end(), [](const FoundHost& a, const FoundHost& b) {
            if (a.advert.name != b.advert.name) return a.advert.name < b.advert.name;
            return a.address < b.address;
        });
        return out;
    }

private:
    struct Entry {
        FoundHost host;
        u64 heardUs = 0;
    };

    void ask() {
        nextAskUs_ = now_ + kAskEveryUs;
        std::array<u8, 8> random{};
        if (!crypto::random_bytes(random).ok()) return;
        wire::Reader r{random};
        const u64 nonce = r.u64_();
        nonces_.push_back(nonce);
        if (nonces_.size() > kNonces) nonces_.pop_front();
        out_.clear();
        wire::Writer w{out_};
        header(w, kQuery, nonce, gameId_);
        out_.resize(kQueryBytes, 0);
        // A card without a route fails to send: that is the system's answer, not an error of the list.
        for (auto& link : links_)
            for (const Address& to : link.targets) link.socket->send(to, out_);
    }

    // How good an address is to reach a host that answered from several.
    static int rank(const Address& a) {
        if (a.is_loopback()) return 3;
        if (a.family == Address::Family::IPv4) return a.ip[0] == 169 && a.ip[1] == 254 ? 2 : 0;
        return a.ip[0] == 0xfe ? 2 : 1;
    }

    void hear(const Address& from) {
        if (in_.size() > kQueryBytes || !local_network(from)) return;
        wire::Reader r{in_};
        u64 nonce = 0;
        if (!read_header(r, kAnswer, nonce, gameId_) ||
            std::find(nonces_.begin(), nonces_.end(), nonce) == nonces_.end())
            return;
        const u64 id = r.u64_();
        Advert a;
        a.port = r.u16_();
        a.players = r.u16_();
        a.maxPlayers = r.u16_();
        a.name = r.text(kMaxNameBytes);
        a.version = r.text(kMaxVersionBytes);
        const u16 extra = r.u16_();
        if (extra > kMaxExtraBytes) return;
        const std::span<const u8> bytes = r.take(extra);
        a.extra.assign(bytes.begin(), bytes.end());
        if (!r.ok || r.left() != 0 || !check_advert(a).ok()) return;
        auto it = found_.find(id);
        if (it == found_.end()) {
            if (found_.size() >= kMaxFoundHosts) return;
            it = found_.emplace(id, Entry{}).first;
        }
        Entry& e = it->second;
        Address at = from;
        at.port = a.port;
        if (!e.host.address.valid() || rank(at) <= rank(e.host.address)) e.host.address = at;
        e.host.advert = std::move(a);
        e.host.id = id;
        e.heardUs = now_;
    }

    std::string gameId_;
    std::vector<Link> links_;
    std::map<u64, Entry> found_;
    std::deque<u64> nonces_;
    u64 now_ = 0, nextAskUs_ = 0;
    std::vector<u8> in_, out_;
};

UdpSocketOptions small_buffers() {
    UdpSocketOptions o;
    o.sendBufferBytes = 1 << 16;
    o.receiveBufferBytes = 1 << 18;
    o.dontFragment = false;
    return o;
}

}  // namespace

Address multicast_group(Address::Family family, u16 port) {
    Address a;
    a.family = family;
    a.port = port;
    if (family == Address::Family::IPv4) {
        a.ip = {239, 255, 70, 65};
    } else {
        a.ip[0] = 0xff;
        a.ip[1] = 0x02;
        a.ip[14] = 0x46;
        a.ip[15] = 0x41;
    }
    return a;
}

bool local_network(const Address& a) {
    if (a.is_loopback()) return true;
    if (a.family == Address::Family::IPv4)
        return a.ip[0] == 10 || (a.ip[0] == 172 && (a.ip[1] & 0xf0) == 16) || (a.ip[0] == 192 && a.ip[1] == 168) ||
               (a.ip[0] == 169 && a.ip[1] == 254) || (a.ip[0] == 100 && (a.ip[1] & 0xc0) == 64);
    if (a.family != Address::Family::IPv6) return false;
    return (a.ip[0] == 0xfe && (a.ip[1] & 0xc0) == 0x80) || (a.ip[0] & 0xfe) == 0xfc;
}

Result<std::unique_ptr<Host>> Host::make(std::string_view gameId, const Advert& advert,
                                         std::vector<std::unique_ptr<DatagramSocket>> sockets) {
    if (auto r = check_game(gameId); !r.ok()) return r.error();
    if (auto r = check_advert(advert); !r.ok()) return r.error();
    if (sockets.empty() || std::any_of(sockets.begin(), sockets.end(), [](const auto& s) { return s == nullptr; }))
        return make_error("lan: no socket to answer on");
    std::array<u8, 8> random{};
    if (auto r = crypto::random_bytes(random); !r.ok()) return r.error();
    wire::Reader reader{random};
    return std::unique_ptr<Host>(
        std::make_unique<HostImpl>(std::string(gameId), advert, std::move(sockets), reader.u64_()));
}

Result<std::unique_ptr<Host>> Host::open(std::string_view gameId, const Advert& advert, u16 port) {
    if (!UdpSocket::supported()) return make_error("lan: a web build cannot be found on the local network");
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    std::string why = "no network card";
    const std::vector<NetworkInterface> cards = network_interfaces();
    for (const auto family : {Address::Family::IPv4, Address::Family::IPv6}) {
        UdpSocketOptions options = small_buffers();
        options.sharePort = true;
        auto socket = UdpSocket::open(Address::any(family, port), options);
        if (!socket.ok()) {
            why = socket.error().message;
            continue;
        }
        // A card that cannot do multicast is still reached by broadcast.
        for (const NetworkInterface& card : cards) {
            if (card.address.family != family) continue;
            Address group = multicast_group(family, port);
            group.scope = card.address.scope;
            (void)(*socket)->join_multicast(group, card.address);
        }
        sockets.push_back(std::move(*socket));
    }
    if (sockets.empty()) return make_error("lan: cannot listen for players: " + why);
    return make(gameId, advert, std::move(sockets));
}

Result<std::unique_ptr<Browser>> Browser::make(std::string_view gameId, std::vector<Link> links) {
    if (auto r = check_game(gameId); !r.ok()) return r.error();
    if (links.empty() || std::any_of(links.begin(), links.end(), [](const Link& l) { return l.socket == nullptr; }))
        return make_error("lan: no socket to ask through");
    return std::unique_ptr<Browser>(std::make_unique<BrowserImpl>(std::string(gameId), std::move(links)));
}

Result<std::unique_ptr<Browser>> Browser::open(std::string_view gameId, u16 port) {
    if (!UdpSocket::supported()) return make_error("lan: a web build cannot look on the local network");
    std::vector<Link> links;
    std::string why = "no network card";
    for (const NetworkInterface& card : network_interfaces()) {
        if (links.size() >= 16) break;
        const bool v4 = card.address.family == Address::Family::IPv4;
        UdpSocketOptions options = small_buffers();
        options.broadcast = v4;
        options.multicastInterface = card.address;
        Address bind = card.address;
        bind.port = 0;
        auto socket = UdpSocket::open(bind, options);
        if (!socket.ok()) {
            why = socket.error().message;
            continue;
        }
        Link link;
        link.socket = std::move(*socket);
        Address group = multicast_group(card.address.family, port);
        group.scope = card.address.scope;
        link.targets.push_back(group);
        if (card.broadcast.valid()) {
            Address all = card.broadcast;
            all.port = port;
            link.targets.push_back(all);
        }
        if (card.loopback) link.targets.push_back(Address::loopback(card.address.family, port));
        links.push_back(std::move(link));
    }
    if (links.empty()) return make_error("lan: cannot look for games: " + why);
    return make(gameId, std::move(links));
}

}  // namespace fa::net::lan
