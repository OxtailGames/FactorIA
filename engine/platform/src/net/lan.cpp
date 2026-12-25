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
constexpr u64 kAskJitterUs = 100'000;  // either way: the browsers of one network must not ask in step
constexpr u64 kForgetUs = 5'000'000;
constexpr u64 kRefreshUs = 5'000'000;       // how often the network cards are looked at again
constexpr u64 kAwayUs = 2'000'000;          // this long without an update: the app was away
constexpr u64 kAddressQuietUs = 2'500'000;  // the shown address of a host gives way after two silent questions
constexpr std::size_t kPerSource = 4;       // hosts listed from one address
constexpr std::size_t kMaxLinks = 16;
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
        return make_error("lan: the game's id must be 1 to 128 bytes of clean text", "Pass the `id` of factoria.json.");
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

UdpSocketOptions small_buffers() {
    UdpSocketOptions o;
    o.sendBufferBytes = 1 << 16;
    o.receiveBufferBytes = 1 << 18;
    o.dontFragment = false;
    return o;
}

// What the caller left out is this computer's.
System completed(System s) {
    if (!s.cards) s.cards = network_interfaces;
    if (!s.open) {
        s.open = [](const Address& bind, const UdpSocketOptions& options) -> Result<std::unique_ptr<DatagramSocket>> {
            auto socket = UdpSocket::open(bind, options);
            if (!socket.ok()) return socket.error();
            return std::unique_ptr<DatagramSocket>(std::move(*socket));
        };
        s.join = [](DatagramSocket& socket, const Address& group, const Address& via) {
            (void)static_cast<UdpSocket&>(socket).join_multicast(group, via);  // what open() above made
        };
    }
    if (!s.join) s.join = [](DatagramSocket&, const Address&, const Address&) {};
    return s;
}

// When to look at the cards again. After a gap every socket is opened anew: iOS takes away those of an app in the
// background without saying so.
struct Refresh {
    u64 lastUs = 0, nextUs = 0;
    bool due(u64 nowUs, bool& away) {
        away = lastUs != 0 && nowUs - lastUs > kAwayUs;
        lastUs = nowUs;
        if (!away && nowUs < nextUs) return false;
        nextUs = nowUs + kRefreshUs;
        return true;
    }
};

class HostImpl final : public Host {
public:
    HostImpl(std::string gameId, Advert advert, u64 id)
        : gameId_(std::move(gameId)), advert_(std::move(advert)), id_(id) {}

    // Sockets of the caller: answered on as they are.
    void use(std::vector<std::unique_ptr<DatagramSocket>> sockets) {
        for (auto& socket : sockets) listeners_.push_back({std::move(socket), Address::Family::None, {}});
    }

    // One socket per address family on `port`, kept to the cards there are.
    Result<void> listen(System system, u16 port) {
        system_ = std::move(system);
        port_ = port;
        for (const auto family : {Address::Family::IPv4, Address::Family::IPv6})
            listeners_.push_back({nullptr, family, {}});
        refresh(true);
        if (std::none_of(listeners_.begin(), listeners_.end(), [](const Listener& l) { return l.socket != nullptr; }))
            return make_error("lan: cannot listen for players: " + why_);
        return {};
    }

    Result<void> set(const Advert& advert) override {
        if (auto r = check_advert(advert); !r.ok()) return r;
        advert_ = advert;
        return {};
    }

    void update(u64 nowUs) override {
        now_ = std::max(now_, nowUs);
        bool away = false;
        if (system_.open && refresh_.due(now_, away)) {
            if (away) hear();  // what waited in the sockets that go: a game may only call this every few seconds
            refresh(away);
        }
        hear();
    }

private:
    struct Listener {
        std::unique_ptr<DatagramSocket> socket;
        Address::Family family;
        std::vector<Address> cards;  // those its multicast group was joined on
    };

    void hear() {
        for (auto& l : listeners_) {
            if (!l.socket) continue;
            l.socket->advance(now_);
            Address from;
            for (int n = 0; n < kDatagramsPerUpdate && l.socket->receive(from, in_); ++n) answer(*l.socket, from);
            l.socket->flush();
        }
    }

    // Opens again the sockets whose cards changed (all of them when `all`), and those that could not be opened before.
    void refresh(bool all) {
        std::vector<NetworkInterface> cards = system_.cards();
        std::sort(cards.begin(), cards.end(),
                  [](const NetworkInterface& a, const NetworkInterface& b) { return a.address < b.address; });
        for (Listener& l : listeners_) {
            std::vector<Address> now;
            for (const NetworkInterface& card : cards)
                if (card.address.family == l.family) now.push_back(card.address);
            if (l.socket && !all && now == l.cards) continue;
            UdpSocketOptions options = small_buffers();
            options.sharePort = true;
            l.socket.reset();
            auto socket = system_.open(Address::any(l.family, port_), options);
            if (!socket.ok()) {
                why_ = socket.error().message;
                continue;
            }
            // A card that cannot do multicast is still reached by broadcast.
            for (const Address& card : now) {
                Address group = multicast_group(l.family, port_);
                group.scope = card.scope;
                system_.join(**socket, group, card);
            }
            l.socket = std::move(*socket);
            l.cards = std::move(now);
        }
    }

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
    std::vector<Listener> listeners_;
    System system_;  // no open(): the sockets are the caller's
    Refresh refresh_;
    std::string why_ = "no network card";
    u16 port_ = 0;
    u64 id_;
    u64 now_ = 0;
    std::shared_ptr<void> lock_ = multicast_lock();
    Bucket all_;
    std::array<Bucket, 64> askers_{};
    std::vector<u8> in_, out_;
};

class BrowserImpl final : public Browser {
public:
    explicit BrowserImpl(std::string gameId) : gameId_(std::move(gameId)) {}

    // Links of the caller: asked through as they are.
    void use(std::vector<Link> links) {
        for (auto& link : links) links_.push_back({std::move(link), {}});
    }

    // One link per network card, kept to the cards there are.
    Result<void> look(System system, u16 port) {
        system_ = std::move(system);
        port_ = port;
        refresh(true);
        if (links_.empty()) return make_error("lan: cannot look for games: " + why_);
        return {};
    }

    void update(u64 nowUs) override {
        now_ = std::max(now_, nowUs);
        bool away = false;
        if (system_.open && refresh_.due(now_, away)) {
            if (away) hear_all();  // the answers that waited in the sockets that go
            refresh(away);
            if (away) nextAskUs_ = now_;
        }
        for (auto& l : links_) l.link.socket->advance(now_);
        if (now_ >= nextAskUs_) ask();
        hear_all();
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
        Address source;  // who sent the first answer: no port, and only its host_bytes()
        u64 heardUs = 0;
        u64 addressUs = 0;  // when the shown address last answered
    };
    struct Asking {
        Link link;
        NetworkInterface card;
        bool failed = false;  // nothing of the last question left
    };

    void hear_all() {
        for (auto& l : links_) {
            l.link.socket->advance(now_);
            Address from;
            for (int n = 0; n < kDatagramsPerUpdate && l.link.socket->receive(from, in_); ++n) hear(from);
            l.link.socket->flush();
        }
    }

    // Keeps the links of the cards that are still there and opens the rest; all of them anew when `all`.
    void refresh(bool all) {
        std::vector<NetworkInterface> cards = system_.cards();
        // IPv4 first: the IPv6 address that every virtual card has must not push the Wi-Fi out of the links.
        std::stable_partition(cards.begin(), cards.end(),
                              [](const NetworkInterface& c) { return c.address.family == Address::Family::IPv4; });
        std::vector<Asking> next;
        for (const NetworkInterface& card : cards) {
            if (next.size() >= kMaxLinks) break;
            const auto had = std::find_if(links_.begin(), links_.end(), [&](const Asking& a) {
                return a.link.socket && a.card.address == card.address && a.card.broadcast == card.broadcast;
            });
            if (had != links_.end()) {
                if (!all && !had->failed) {
                    next.push_back(std::move(*had));
                    continue;
                }
                had->link.socket.reset();
            }
            const bool v4 = card.address.family == Address::Family::IPv4;
            UdpSocketOptions options = small_buffers();
            options.broadcast = v4;
            options.multicastInterface = card.address;
            Address bind = card.address;
            bind.port = 0;
            auto socket = system_.open(bind, options);
            if (!socket.ok()) {
                why_ = socket.error().message;
                continue;
            }
            Asking a;
            a.card = card;
            a.link.socket = std::move(*socket);
            Address group = multicast_group(card.address.family, port_);
            group.scope = card.address.scope;
            a.link.targets.push_back(group);
            if (card.broadcast.valid()) {
                Address everyone = card.broadcast;
                everyone.port = port_;
                a.link.targets.push_back(everyone);
            }
            if (card.loopback) a.link.targets.push_back(Address::loopback(card.address.family, port_));
            next.push_back(std::move(a));
        }
        links_ = std::move(next);
    }

    void ask() {
        nextAskUs_ = now_ + kAskEveryUs;
        std::array<u8, 16> random{};
        if (!crypto::random_bytes(random).ok()) return;
        wire::Reader r{random};
        const u64 nonce = r.u64_();
        nextAskUs_ = now_ + kAskEveryUs - kAskJitterUs + r.u64_() % (2 * kAskJitterUs + 1);
        nonces_.push_back(nonce);
        if (nonces_.size() > kNonces) nonces_.pop_front();
        out_.clear();
        wire::Writer w{out_};
        header(w, kQuery, nonce, gameId_);
        out_.resize(kQueryBytes, 0);
        // A card without a route fails to send: that is the system's answer, not an error of the list.
        for (auto& l : links_) {
            bool left = false;
            for (const Address& to : l.link.targets) left = l.link.socket->send(to, out_) || left;
            l.failed = !left && !l.link.targets.empty();
        }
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
            Address source = from;  // as limits count it: an IPv6 machine has its whole /64
            source.port = 0;
            std::fill(source.ip.begin() + std::ptrdiff_t(source.host_bytes()), source.ip.end(), u8(0));
            if (!make_room(source)) return;
            it = found_.emplace(id, Entry{}).first;
            it->second.source = source;
        }
        Entry& e = it->second;
        Address at = from;
        at.port = a.port;
        // The address shown stays while it answers: two as good as each other would otherwise take turns.
        Address shown = e.host.address;
        shown.port = a.port;  // a host may change the port it says
        if (!e.host.address.valid() || at == shown || rank(at) < rank(shown) || now_ - e.addressUs >= kAddressQuietUs) {
            e.host.address = at;
            e.addressUs = now_;
        }
        e.host.advert = std::move(a);
        e.host.id = id;
        e.heardUs = now_;
    }

    // Whether a host not listed yet, heard from `source`, gets a place: one machine that answers as many hosts must not
    // hide the games of the others.
    bool make_room(const Address& source) {
        std::map<Address, std::size_t> held;
        for (const auto& [id, e] : found_) ++held[e.source];
        const auto mine = held.find(source);
        const std::size_t have = mine == held.end() ? 0 : mine->second;
        if (have >= kPerSource) return false;
        if (found_.size() < kMaxFoundHosts) return true;
        // Full: the source with the most gives its longest silent one to a source with two less.
        auto victim = found_.end();
        std::size_t most = have + 1;
        for (auto it = found_.begin(); it != found_.end(); ++it) {
            const std::size_t n = held[it->second.source];
            if (n > most || (victim != found_.end() && n == most && it->second.heardUs < victim->second.heardUs)) {
                victim = it;
                most = n;
            }
        }
        if (victim == found_.end()) return false;
        found_.erase(victim);
        return true;
    }

    std::string gameId_;
    std::vector<Asking> links_;
    System system_;  // no open(): the links are the caller's
    Refresh refresh_;
    std::string why_ = "no network card";
    u16 port_ = 0;
    std::map<u64, Entry> found_;
    std::deque<u64> nonces_;
    u64 now_ = 0, nextAskUs_ = 0;
    std::vector<u8> in_, out_;
};

Result<std::unique_ptr<HostImpl>> new_host(std::string_view gameId, const Advert& advert) {
    if (auto r = check_game(gameId); !r.ok()) return r.error();
    if (auto r = check_advert(advert); !r.ok()) return r.error();
    std::array<u8, 8> random{};
    if (auto r = crypto::random_bytes(random); !r.ok()) return r.error();
    wire::Reader reader{random};
    return std::make_unique<HostImpl>(std::string(gameId), advert, reader.u64_());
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
    auto host = new_host(gameId, advert);
    if (!host.ok()) return host.error();
    if (sockets.empty() || std::any_of(sockets.begin(), sockets.end(), [](const auto& s) { return s == nullptr; }))
        return make_error("lan: no socket to answer on");
    (*host)->use(std::move(sockets));
    return std::unique_ptr<Host>(std::move(*host));
}

Result<std::unique_ptr<Host>> Host::open(std::string_view gameId, const Advert& advert, u16 port, System system) {
    if (!system.open && !UdpSocket::supported())
        return make_error("lan: a web build cannot be found on the local network");
    auto host = new_host(gameId, advert);
    if (!host.ok()) return host.error();
    if (!system.open) ask_local_network_permission();
    if (auto r = (*host)->listen(completed(std::move(system)), port); !r.ok()) return r.error();
    return std::unique_ptr<Host>(std::move(*host));
}

Result<std::unique_ptr<Browser>> Browser::make(std::string_view gameId, std::vector<Link> links) {
    if (auto r = check_game(gameId); !r.ok()) return r.error();
    if (links.empty() || std::any_of(links.begin(), links.end(), [](const Link& l) { return l.socket == nullptr; }))
        return make_error("lan: no socket to ask through");
    auto browser = std::make_unique<BrowserImpl>(std::string(gameId));
    browser->use(std::move(links));
    return std::unique_ptr<Browser>(std::move(browser));
}

Result<std::unique_ptr<Browser>> Browser::open(std::string_view gameId, u16 port, System system) {
    if (!system.open && !UdpSocket::supported()) return make_error("lan: a web build cannot look on the local network");
    if (auto r = check_game(gameId); !r.ok()) return r.error();
    auto browser = std::make_unique<BrowserImpl>(std::string(gameId));
    if (!system.open) ask_local_network_permission();
    if (auto r = browser->look(completed(std::move(system)), port); !r.ok()) return r.error();
    return std::unique_ptr<Browser>(std::move(browser));
}

}  // namespace fa::net::lan
