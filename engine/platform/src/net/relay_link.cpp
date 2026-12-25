// The two ends of a room: the link to the relay as a DatagramSocket, under the transport of udp_transport.h.
#include <algorithm>
#include <cstring>
#include <map>
#include <mutex>
#include <thread>

#include "connection.h"
#include "fa/platform/net/relay.h"
#include "fa/platform/net/relay_protocol.h"
#include "fa/platform/net/websocket_transport.h"

namespace fa::net {
namespace {

constexpr u64 kPingUs = 1'000'000;
constexpr u64 kLostUs = 3'000'000;  // no word from the relay, or straight from the peer
constexpr u64 kAskUs = 3'000'000;   // no answer to Create or Join: greet again (the cookie may have expired)
constexpr u64 kPunchEveryUs = 200'000;
constexpr u64 kPunchForUs = 3'000'000;
constexpr u64 kHitchUs = 1'000'000;  // the most silence one late update counts as
constexpr u64 kDeniedWaitUs = 500'000, kDeniedMaxWaitUs = 5'000'000;
constexpr std::size_t kMaxMembers = 256;  // what a host remembers, those who left included
constexpr std::size_t kEarly = 4;

// Where the datagrams of the other end of a client's room "come from".
Address relayed_host() { return Address::loopback(Address::Family::IPv4, 2); }

struct Punching {
    Address given;      // where the relay saw the other end
    Address at;         // where the other end is, straight: `given`, then where its punches come from
    Address confirmed;  // where it answered from with our nonce: it receives there
    relay::Id token{};  // all zero = none
    relay::Id mine{};
    u64 untilUs = 0, nextUs = 0;
    bool set() const { return token != relay::Id{}; }
};

struct Member {
    Address address;  // what the transport above knows it by
    Punching punch;
    u16 slot = 0;
    bool present = false;
    bool direct = false;  // it talks straight, until it is silent there for kLostUs
    u64 directHeardUs = 0;
};

class RelayLink final : public DatagramSocket {
public:
    RelayLink(const RelayOptions& options, RelayDialer dialer, bool host)
        : options_(options), dialer_(std::move(dialer)), code_(relay::normal_code(options.code)), host_(host) {}

    ~RelayLink() override {
        if (inner_ && state_ == State::Joined) {
            relay::Message m;
            m.type = relay::Type::Leave;
            m.session = session_;
            tell(m);
            inner_->flush();
        }
    }
    RelayLink(const RelayLink&) = delete;
    RelayLink& operator=(const RelayLink&) = delete;

    Result<void> start() {
        member_ = options_.member;
        return member_ != relay::Id{} ? Result<void>{} : crypto::random_bytes(member_);
    }

    relay::Id member_of(const Address& peer) const {
        for (const auto& [id, m] : members_)
            if (m.address == peer) return id;
        return {};
    }

    void set_heirs(u32 list, std::span<const relay::Id> members) {
        heirList_ = list;
        heirs_.assign(members.begin(), members.begin() + std::ptrdiff_t(std::min(members.size(), relay::kMaxHeirs)));
        tell_heirs();
    }

    const std::string& code() const { return joined_ ? code_ : none_; }
    bool direct_to(const Address& peer) const {
        if (!host_) return direct_;
        const Member* m = member_at(peer);
        return m != nullptr && m->direct;
    }

    Address local_address() const override {
        return inner_ ? inner_->local_address() : Address::loopback(Address::Family::IPv4, 0);
    }
    std::string_view transport_kind() const override { return "relay"; }
    std::string describe(const Address& peer) const override {
        std::string out = host_ ? std::string("relay") : options_.server;
        if (!code_.empty()) out += " room " + code_;
        return out + (direct_to(peer) ? " (direct)" : " (relay)");
    }
    std::string broken() const override { return error_; }

    bool send(const Address& to, std::span<const u8> data) override {
        if (!inner_) return early(data);
        if (!host_) {
            if (direct_) return inner_->send(punch_.confirmed, data);
            if (state_ != State::Joined) return early(data);
            relay::encode_data(session_, 0, data, wrapped_);
            return inner_->send(relayAt_, wrapped_);
        }
        const Member* m = member_at(to);
        if (!m) return false;
        if (m->direct) return inner_->send(m->punch.confirmed, data);
        if (state_ != State::Joined || !m->present) return false;
        relay::encode_data(session_, m->slot, data, wrapped_);
        return inner_->send(relayAt_, wrapped_);
    }

    bool receive(Address& from, std::vector<u8>& data) override {
        if (!inner_) return false;
        Address source;
        for (int n = 0; n < 4096 && inner_->receive(source, raw_); ++n) {
            if (source == relayAt_ ? from_relay(from, data) : straight(source, from, data)) return true;
        }
        return false;
    }

    void flush() override {
        if (inner_) inner_->flush();
    }

    void advance(u64 nowUs) override {
        const u64 last = now_;
        now_ = std::max(now_, nowUs);
        if (!error_.empty()) return;
        if (startUs_ == 0) startUs_ = now_;
        // While this end was not updating (a long load, a window being dragged) it neither read nor asked: that time is
        // no sign that the others are gone.
        if (last != 0 && now_ - last > kHitchUs) {
            const u64 skipped = now_ - last - kHitchUs;
            for (u64* since : {&startUs_, &lostUs_, &heardUs_, &directHeardUs_})
                if (*since != 0) *since += skipped;
            for (auto& [id, m] : members_) m.directHeardUs += skipped;
        }
        // A straight path that went quiet is no path: without this a player who left would keep the host from ever
        // noticing that the relay, or its own socket, is gone. It is punched again: the silence may have been a hitch of
        // the other end.
        if (direct_ && now_ - directHeardUs_ >= kLostUs) {
            direct_ = false;
            punch_.untilUs = now_ + kPunchForUs;
        }
        for (auto& [id, m] : members_) {
            if (m.direct && now_ - m.directHeardUs >= kLostUs) {
                m.direct = false;
                m.punch.untilUs = now_ + kPunchForUs;
            }
        }
        if (!inner_ && !dial()) return give_up_if_late();
        inner_->advance(now_);
        const std::string why = inner_->broken();
        if (!why.empty()) {
            if (!joined_) return fail("cannot reach the relay: " + why);
            inner_.reset();
            lose();
            nextSendUs_ = now_ + 1'000'000;
            return;
        }
        if (state_ == State::Joined) {
            if (now_ - heardUs_ >= kLostUs) {
                // The socket itself may be dead (iOS takes away those of an app in the background) without saying so: a new
                // one, unless a straight path lives on this one.
                const bool straightPath = direct_ || std::any_of(members_.begin(), members_.end(),
                                                                 [](const auto& m) { return m.second.direct; });
                if (!straightPath) inner_.reset();
                lose();
                if (!inner_) {
                    nextSendUs_ = now_;  // dialled again at the next update
                    return;
                }
            } else if (now_ >= nextSendUs_) {
                relay::Message m;
                m.type = relay::Type::Ping;
                m.session = session_;
                m.direct = direct_;
                tell(m);
                tell_heirs();  // unreliable: said again with every ping
                nextSendUs_ = now_ + kPingUs;
            }
        }
        if (state_ != State::Joined) {
            if (state_ == State::Asking && now_ - askedUs_ >= kAskUs) greet();
            if (now_ >= nextSendUs_) {
                inner_->send(relayAt_, request_);
                nextSendUs_ = now_ + intervalUs_;
                intervalUs_ = std::min<u64>(intervalUs_ * 3 / 2, 1'000'000);
            }
            give_up_if_late();
        }
        if (!host_) {
            if (!direct_) punch(punch_);
        } else {
            for (auto& [id, m] : members_)
                if (!m.direct) punch(m.punch);
        }
    }

private:
    enum class State : u8 { Greeting, Asking, Joined };

    void fail(std::string why) { error_ = std::move(why); }

    // A relay that stopped answering is tried for a while; one that never did, as long (a client's own transport gives up
    // sooner). A straight path that works needs no relay.
    void give_up_if_late() {
        const u64 since = joined_ ? lostUs_ : startUs_;
        if (direct_ || since == 0 || now_ - since < u64(std::clamp(options_.reconnectSeconds, 1.0, 3600.0) * 1e6))
            return;
        if (host_ && std::any_of(members_.begin(), members_.end(), [](const auto& m) { return m.second.direct; }))
            return;
        fail(!lastDenial_.empty() ? lastDenial_ : "no answer from the relay at " + options_.server);
    }

    bool dial() {
        if (now_ < nextSendUs_) return false;
        std::string why;
        inner_ = dialer_.open(relayAt_, why);
        if (!why.empty()) {
            inner_.reset();
            if (!joined_) fail(why);
            nextSendUs_ = now_ + 1'000'000;
        }
        if (!inner_) return false;
        inner_->advance(now_);
        greet();
        return true;
    }

    void greet() {
        state_ = State::Greeting;
        if (!crypto::random_bytes(nonce_).ok()) return fail("the system gives no random numbers");
        relay::Message m;
        m.type = relay::Type::Hello;
        m.nonce = nonce_;
        relay::encode(m, request_);
        intervalUs_ = 200'000;
        nextSendUs_ = now_;
    }

    void lose() {
        if (state_ == State::Joined) lostUs_ = now_;
        if (inner_)
            greet();
        else
            state_ = State::Greeting;
    }

    void tell_heirs() {
        if (!host_ || heirList_ == 0 || state_ != State::Joined || !inner_) return;
        relay::Message m;
        m.type = relay::Type::Heirs;
        m.session = session_;
        m.list = heirList_;
        m.heirs = heirs_;
        tell(m);
    }

    void tell(const relay::Message& m) {
        relay::encode(m, wrapped_);
        inner_->send(relayAt_, wrapped_);
    }

    bool early(std::span<const u8> data) {
        if (host_ || early_.size() >= kEarly) return false;
        early_.emplace_back(data.begin(), data.end());
        return true;
    }

    void punch(Punching& p) {
        if (!p.set() || now_ >= p.untilUs || now_ < p.nextUs) return;
        p.nextUs = now_ + kPunchEveryUs;
        say(relay::Type::Punch, p.token, p.mine, p.at);
    }

    void say(relay::Type type, const relay::Id& token, const relay::Id& nonce, const Address& to) {
        relay::Message m;
        m.type = type;
        m.token = token;
        m.nonce = nonce;
        relay::encode(m, wrapped_);
        inner_->send(to, wrapped_);
    }

    void aim(Punching& p, const Address& at, const relay::Id& token) {
        if (!options_.holePunching || !at.valid() || p.token == token) return;
        if (!crypto::random_bytes(p.mine).ok()) return;
        p.given = p.at = at;
        p.token = token;
        p.untilUs = now_ + kPunchForUs;
        p.nextUs = now_;
    }

    const Member* member_at(const Address& address) const {
        for (const auto& [id, m] : members_)
            if (m.address == address) return &m;
        return nullptr;
    }

    bool from_relay(Address& from, std::vector<u8>& data) {
        if (!relay::decode(raw_, in_)) return false;
        switch (in_.type) {
            case relay::Type::Challenge: {
                if (state_ != State::Greeting || in_.nonce != nonce_) return false;
                relay::Message m;
                m.type = host_ ? relay::Type::Create : relay::Type::Join;
                m.nonce = nonce_;
                m.cookieSlot = in_.cookieSlot;
                m.cookie = in_.cookie;
                if (host_ && !options_.token.empty()) m.proof = relay::create_proof(options_.token, m.cookie, nonce_);
                m.punch = options_.holePunching;
                m.code = code_;
                m.member = member_;
                m.maxPeers = u16(std::clamp(options_.maxPeers, 1, int(relay::kMaxRoomPeers)));
                relay::encode(m, request_);
                state_ = State::Asking;
                askedUs_ = now_;
                intervalUs_ = 200'000;
                nextSendUs_ = now_;
                return false;
            }
            case relay::Type::Welcome:
                if (state_ != State::Asking || in_.nonce != nonce_) return false;
                state_ = State::Joined;
                joined_ = true;
                session_ = in_.session;
                code_ = in_.code;
                lastDenial_.clear();
                heardUs_ = now_;
                nextSendUs_ = now_ + (host_ ? 0 : kPingUs);
                lostUs_ = 0;
                deniedWaitUs_ = kDeniedWaitUs;
                list_ = partsHeld_ = 0;
                if (!host_) aim(punch_, in_.other, in_.token);
                for (const auto& d : early_) send(relayed_host(), d);
                early_.clear();
                return false;
            case relay::Type::Denied: {
                if (in_.nonce != nonce_) return false;
                const auto reason = relay::Denial(in_.reason);
                lastDenial_ = relay::denial_text(reason);
                if (!joined_) {
                    fail(lastDenial_);
                } else if (host_ && reason == relay::Denial::CodeTaken && heirList_ != 0) {
                    fail("another player of this room is its host now");  // one of the heirs took it over
                } else {
                    // The relay came back and the room is not there yet, or the host left: ask again for a while.
                    // Less often each time (every try counts against the address), and not in step with others.
                    lose();
                    u8 r = 0;
                    (void)crypto::random_bytes(std::span<u8>(&r, 1));
                    nextSendUs_ = now_ + deniedWaitUs_ + deniedWaitUs_ / 4 * r / 255;
                    deniedWaitUs_ = std::min(deniedWaitUs_ * 2, kDeniedMaxWaitUs);
                }
                return false;
            }
            case relay::Type::Pong:
                if (!host_ && in_.session == session_) heardUs_ = now_;
                return false;
            case relay::Type::Peers:
                if (host_ && state_ == State::Joined && in_.session == session_) part_of_list();
                return false;
            case relay::Type::Data: {
                if (state_ != State::Joined) return false;
                heardUs_ = now_;
                if (!host_) {
                    from = relayed_host();
                } else {
                    const auto m = std::find_if(members_.begin(), members_.end(), [&](const auto& e) {
                        return e.second.present && e.second.slot == in_.slot;
                    });
                    if (m == members_.end()) return false;
                    m->second.direct = false;
                    from = m->second.address;
                }
                data.assign(in_.payload.begin(), in_.payload.end());
                return true;
            }
            default: return false;
        }
    }

    // The list of clients arrives in parts and is applied when it is whole. A lost part means waiting for the next list.
    void part_of_list() {
        heardUs_ = now_;
        if (in_.list < list_) return;
        if (in_.list > list_) {
            list_ = in_.list;
            partsHeld_ = 0;
            listed_.clear();
        }
        const u32 part = 1u << in_.part;
        if (partsHeld_ & part) return;
        partsHeld_ |= part;
        listed_.insert(listed_.end(), in_.peers.begin(), in_.peers.end());
        if (partsHeld_ == (1u << in_.parts) - 1) peers_of_room();
    }

    void peers_of_room() {
        for (auto& [id, m] : members_) m.present = false;
        for (const relay::PeerEntry& e : listed_) {
            auto it = members_.find(e.member);
            if (it == members_.end()) {
                if (members_.size() >= kMaxMembers) {
                    const auto gone =
                        std::find_if(members_.begin(), members_.end(), [](const auto& m) { return !m.second.present; });
                    if (gone == members_.end()) continue;
                    members_.erase(gone);
                }
                Member made;
                // An address of its own in a range no network uses: the limits per address above count each one alone.
                const u32 n = ++made_;
                made.address.family = Address::Family::IPv4;
                made.address.ip = {240, u8(n >> 16), u8(n >> 8), u8(n)};
                made.address.port = 1;
                it = members_.emplace(e.member, made).first;
            }
            it->second.slot = e.slot;
            it->second.present = true;
            aim(it->second.punch, e.punch, e.token);
        }
    }

    // A datagram that did not come from the relay: the other end, straight.
    bool straight(const Address& source, Address& from, std::vector<u8>& data) {
        if (!options_.holePunching) return false;
        if (relay::decode(raw_, in_)) {
            if ((in_.type != relay::Type::Punch && in_.type != relay::Type::PunchAck) || in_.token == relay::Id{})
                return false;
            Punching* p = nullptr;
            if (!host_) {
                if (in_.token == punch_.token) p = &punch_;
            } else {
                for (auto& [id, m] : members_)
                    if (m.punch.token == in_.token) p = &m.punch;
            }
            if (!p) return false;
            if (in_.type == relay::Type::Punch) {
                say(relay::Type::PunchAck, p->token, in_.nonce, source);
                p->at = source;  // a NAT may show another port to each destination
            } else if (in_.nonce == p->mine && source.same_host(p->given)) {
                // Only from the host the relay sees: a NAT changes the port, and from any other host it is somebody who
                // read a punch on the way. `at` does not count: a punch with the token, which they read too, moves it. A
                // peer whose router shows another address to each destination stays relayed.
                p->confirmed = source;
                if (!host_) {
                    direct_ = true;  // it got there and back
                    directHeardUs_ = now_;
                }
            }
            return false;
        }
        // Taken from where its punches came too (our own may not be answered yet); it is sent straight only once it
        // answered. What the datagram says is the transport's to authenticate.
        const auto known = [&](const Punching& p) { return p.set() && (source == p.confirmed || source == p.at); };
        if (!host_) {
            if (!known(punch_)) return false;
            if (source == punch_.confirmed) directHeardUs_ = now_;
            from = relayed_host();
        } else {
            const auto m =
                std::find_if(members_.begin(), members_.end(), [&](const auto& e) { return known(e.second.punch); });
            if (m == members_.end()) return false;
            if (source == m->second.punch.confirmed) {
                m->second.direct = true;
                m->second.directHeardUs = now_;
            }
            from = m->second.address;
        }
        data = raw_;
        return true;
    }

    RelayOptions options_;
    RelayDialer dialer_;
    std::unique_ptr<DatagramSocket> inner_;
    Address relayAt_;
    std::string code_, error_, lastDenial_;
    const std::string none_;
    relay::Id member_{}, nonce_{};
    State state_ = State::Greeting;
    bool host_;
    bool joined_ = false;  // at least once
    u64 session_ = 0;
    u64 now_ = 0, startUs_ = 0, heardUs_ = 0, askedUs_ = 0, nextSendUs_ = 0, intervalUs_ = 200'000, lostUs_ = 0;
    u64 deniedWaitUs_ = kDeniedWaitUs;
    // A host's list of clients, as its parts arrive.
    u32 list_ = 0, partsHeld_ = 0;
    std::vector<relay::PeerEntry> listed_;
    // A client's straight path to the host.
    Punching punch_;
    bool direct_ = false;
    u64 directHeardUs_ = 0;
    // A host's clients, by the id each one came with.
    std::map<relay::Id, Member> members_;
    u32 made_ = 0;
    // A host's: who may take the room over (RelayTransport::set_heirs).
    std::vector<relay::Id> heirs_;
    u32 heirList_ = 0;
    relay::Message in_;
    std::vector<u8> raw_, wrapped_, request_;
    std::vector<std::vector<u8>> early_;
};

class Relayed final : public RelayTransport {
public:
    Relayed(std::unique_ptr<UdpTransport> inner, RelayLink* link, bool host)
        : inner_(std::move(inner)), link_(link), host_(host) {}

    std::string_view kind() const override { return "relay"; }
    void update(u64 nowUs) override {
        inner_->update(nowUs);
        // A client's transport says it itself; a host's has nobody to lose.
        if (host_ && !told_ && !link_->broken().empty()) {
            told_ = true;
            failure_.type = Event::Type::Disconnected;
            failure_.peer = 0;
            failure_.reason = DisconnectReason::Failed;
            failure_.text = link_->broken();
            pending_ = true;
        }
    }
    bool poll(Event& out) override {
        if (inner_->poll(out)) return true;
        if (!pending_) return false;
        out = failure_;
        pending_ = false;
        return true;
    }
    Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options) override {
        return inner_->send(peer, data, options);
    }
    void admit(PeerId peer) override { inner_->admit(peer); }
    void disconnect(PeerId peer, std::string_view text) override { inner_->disconnect(peer, text); }
    void close(std::string_view text) override { inner_->close(text); }
    std::vector<PeerId> peers() const override { return inner_->peers(); }
    std::optional<PeerStats> stats(PeerId peer) const override { return inner_->stats(peer); }
    double pressure(PeerId peer) const override { return inner_->pressure(peer); }
    bool can_simulate() const override { return true; }
    bool simulate(const Conditions& conditions, u64 seed) override { return inner_->simulate(conditions, seed); }

    std::string room_code() const override { return link_->code(); }
    RelayRoute route(PeerId peer) const override {
        const Address at = inner_->peer_address(peer);
        return at.valid() && link_->direct_to(at) ? RelayRoute::Direct : RelayRoute::Relayed;
    }
    std::array<u8, 16> member(PeerId peer) const override {
        const Address at = inner_->peer_address(peer);
        return host_ && at.valid() ? link_->member_of(at) : std::array<u8, 16>{};
    }
    void set_heirs(u32 list, std::span<const std::array<u8, 16>> members) override {
        if (host_) link_->set_heirs(list, members);
    }

private:
    std::unique_ptr<UdpTransport> inner_;
    RelayLink* link_;  // inner_ owns it
    bool host_, told_ = false, pending_ = false;
    Event failure_;
};

struct Lookup {
    std::mutex mutex;
    bool started = false, done = false;
    Address address;
    std::string error;
};

Result<RelayDialer> system_dialer(const std::string& server) {
    RelayDialer dialer;
    if (server.rfind("ws://", 0) == 0 || server.rfind("wss://", 0) == 0) {
        std::shared_ptr<WebSocketClient> client = make_system_websocket_client();
        if (!client->available()) return make_error("net: " + client->unavailable_reason());
        dialer.open = [client, server](Address& relayAt, std::string& why) -> std::unique_ptr<DatagramSocket> {
            relayAt = websocket_server_address();
            auto socket = websocket_client_socket(*client, server);
            if (socket.ok()) return std::move(*socket);
            why = socket.error().message;
            return nullptr;
        };
        return dialer;
    }
    auto target = split_host_port(server);
    if (!target.ok()) return target.error();
    if (target->port == 0)
        return make_error("net: the relay '" + server + "' has no port",
                          "Write it as \"host:7778\", or as \"ws://host:7779\" for its WebSocket entrance.");
    if (!UdpSocket::supported())
        return make_error("net: a web build reaches a relay over WebSocket only", "Write it as \"wss://host\".");
    auto lookup = std::make_shared<Lookup>();
    const auto numeric = Address::parse(server);
    if (numeric.ok()) {
        lookup->started = lookup->done = true;
        lookup->address = *numeric;
    }
    dialer.open = [lookup, named = !numeric.ok(), host = target->host,
                   port = target->port](Address& relayAt, std::string& why) -> std::unique_ptr<DatagramSocket> {
        {
            const std::lock_guard<std::mutex> lock(lookup->mutex);
            if (!lookup->started) {
                lookup->started = true;
                std::thread([lookup, host, port] {
                    auto found = resolve_blocking(host, port);
                    const std::lock_guard<std::mutex> inside(lookup->mutex);
                    if (found.ok()) {
                        lookup->address = found->front();
                        for (const Address& a : *found)
                            if (a.family == Address::Family::IPv4) {
                                lookup->address = a;
                                break;
                            }
                    } else {
                        lookup->error = found.error().message;
                    }
                    lookup->done = true;
                }).detach();
            }
            if (!lookup->done) return nullptr;
            why = lookup->error;
            relayAt = lookup->address;
            // The next dial (after a loss) asks for the name again: a relay may have moved.
            if (named) {
                lookup->started = lookup->done = false;
                lookup->error.clear();
            }
        }
        if (!why.empty()) return nullptr;
        const Address bind =
            relayAt.is_loopback() ? Address::loopback(relayAt.family, 0) : Address::any(relayAt.family, 0);
        auto socket = UdpSocket::open(bind);
        if (socket.ok()) return std::move(*socket);
        why = socket.error().message;
        return nullptr;
    };
    return dialer;
}

Result<std::unique_ptr<RelayLink>> make_link(const RelayOptions& options, RelayDialer dialer, bool host) {
    if (!options.code.empty() && relay::normal_code(options.code).empty())
        return make_error("net: '" + wire::printable_text(options.code) + "' is not a room code",
                          "A code is 4 to 8 of the letters " + std::string(relay::kCodeLetters) + ".");
    if (!host && options.code.empty())
        return make_error("net: joining a room needs its code", "Set RelayOptions::code to what the host was given.");
    if (!dialer.open) {
        auto made = system_dialer(options.server);
        if (!made.ok()) return made.error();
        dialer = std::move(*made);
    }
    auto link = std::make_unique<RelayLink>(options, std::move(dialer), host);
    auto started = link->start();
    if (!started.ok()) return started.error();
    return link;
}

// A data channel is a straight path too, and each end learns the other's addresses by it: without hole punching, none.
UdpConfig relayed_config(const RelayOptions& options, UdpConfig config) {
    config.webrtc = config.webrtc && options.holePunching;
    return config;
}

}  // namespace

Result<std::unique_ptr<RelayTransport>> host_via_relay(const RelayOptions& options, const NetIdentity& identity,
                                                       const UdpConfig& config, RelayDialer dialer) {
    auto link = make_link(options, std::move(dialer), true);
    if (!link.ok()) return link.error();
    RelayLink* raw = link->get();
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(std::move(*link));
    auto inner = UdpTransport::listen(std::move(sockets), identity, relayed_config(options, config));
    if (!inner.ok()) return inner.error();
    return std::unique_ptr<RelayTransport>(std::make_unique<Relayed>(std::move(*inner), raw, true));
}

Result<std::unique_ptr<RelayTransport>> join_via_relay(const RelayOptions& options,
                                                       const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                       const UdpConfig& config, RelayDialer dialer) {
    auto link = make_link(options, std::move(dialer), false);
    if (!link.ok()) return link.error();
    RelayLink* raw = link->get();
    auto inner = UdpTransport::connect(std::move(*link), relayed_host(), serverKey, relayed_config(options, config));
    if (!inner.ok()) return inner.error();
    return std::unique_ptr<RelayTransport>(std::make_unique<Relayed>(std::move(*inner), raw, false));
}

}  // namespace fa::net
