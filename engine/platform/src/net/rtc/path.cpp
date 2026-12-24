// The native WebRTC path (path.h): ICE, DTLS and SCTP over the owner's UDP sockets.
#ifndef __EMSCRIPTEN__

#include <algorithm>
#include <deque>
#include <mutex>
#include <optional>
#include <thread>

#include "dtls.h"
#include "fa/core/crypto.h"
#include "fa/platform/net/datagram.h"
#include "ice.h"
#include "path.h"
#include "sctp.h"
#include "signal.h"

namespace fa::net::rtc {

namespace {

constexpr std::uint64_t kSignalRepeatUs = 1'000'000;
constexpr std::size_t kInbox = 512;
constexpr std::size_t kStunServers = 2;

std::string random_text(std::size_t length) {
    static constexpr char kAlphabet[] = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+/";
    std::vector<std::uint8_t> bytes(length);
    if (!crypto::random_bytes(bytes)) return {};
    std::string out;
    for (const std::uint8_t b : bytes) out.push_back(kAlphabet[b & 63]);
    return out;
}

// The address of a "stun:host:port" server, resolved on a thread of its own.
struct StunServer {
    struct Lookup {
        std::mutex mutex;
        std::vector<Address> addresses;
    };
    std::shared_ptr<Lookup> lookup = std::make_shared<Lookup>();
    Address address;
    StunTransaction transaction{};
    std::uint64_t nextUs = 0;
    int sends = 0;
    bool answered = false;
};

std::optional<StunServer> stun_server(const std::string& url) {
    if (url.rfind("stun:", 0) != 0) return std::nullopt;  // TURN is only the browser's side
    std::string at = url.substr(5);
    if (const std::size_t query = at.find('?'); query != std::string::npos) at.resize(query);
    auto target = split_host_port(at, 3478);
    if (!target.ok()) return std::nullopt;
    StunServer server;
    if (!crypto::random_bytes(server.transaction)) return std::nullopt;
    std::thread([lookup = server.lookup, host = target->host, port = target->port] {
        auto found = resolve_blocking(host, port);
        if (!found.ok()) return;
        const std::lock_guard<std::mutex> lock(lookup->mutex);
        lookup->addresses = std::move(*found);
    }).detach();
    return server;
}

class NativePath final : public PeerPath {
public:
    NativePath(PathOptions options, std::shared_ptr<const DtlsIdentity> identity)
        : options_(std::move(options)), identity_(std::move(identity)) {
        local_.ufrag = random_text(8);
        local_.password = random_text(24);
        for (const Address& a : options_.hostCandidates) add_local(0, a);
        for (const std::string& url : options_.iceServers) {
            if (servers_.size() >= kStunServers) break;
            if (auto server = stun_server(url)) servers_.push_back(std::move(*server));
        }
        if (options_.offerer) describe(SignalKind::Offer, Setup::ActPass);
    }

    ~NativePath() override {
        std::vector<Bytes> packets, records;
        if (sctp_) sctp_->abort(packets);
        if (dtls_) {
            for (const Bytes& p : packets) dtls_->send(p, records);
            dtls_->close(records);
        }
        send_records(records);
    }

    void signal(ByteView bytes, std::uint64_t nowUs) override {
        const auto s = parse_signal(bytes);
        if (!s) return;
        start(nowUs);
        if (s->kind == SignalKind::Offer && !options_.offerer) {
            if (!ice_) {
                const bool dtlsServer =
                    s->setup == Setup::Active || (s->setup == Setup::ActPass && options_.server);
                begin(false, dtlsServer, *s);
                describe(SignalKind::Answer, dtlsServer ? Setup::Passive : Setup::Active);
            }
            due_ = true;  // a repeated offer means the answer was lost
        } else if (s->kind == SignalKind::Answer && options_.offerer && !ice_) {
            if (s->setup == Setup::ActPass) return;
            begin(true, s->setup == Setup::Active, *s);
            out_.clear();  // the offer has its answer
            repeat_ = false;
        }
        if (!ice_) return;
        for (std::size_t i = 0; i < s->count; ++i) add_remote(s->candidates[i]);
    }

    bool next_signal(Bytes& out) override {
        // The offer or answer goes first: candidates that follow it mean nothing without it.
        if (due_ && !out_.empty()) {
            due_ = false;
            out = out_;
            return true;
        }
        if (extra_.empty()) return false;
        out = std::move(extra_.front());
        extra_.pop_front();
        return true;
    }

    bool input_udp(const Address& from, ByteView datagram, std::uint64_t nowUs) override {
        if (datagram.empty()) return false;
        if (is_stun(datagram)) {
            if (gathered(from, datagram)) return true;
            if (!ice_) return false;
            std::vector<Outgoing> out;
            const bool ours = ice_->input(from, datagram, nowUs, out);
            send_ice(out);
            return ours;
        }
        // DTLS (RFC 7983), only from an address ICE has authenticated.
        if (datagram[0] < 20 || datagram[0] > 63 || !ice_ || !ice_->knows(from)) return false;
        std::vector<Bytes> records, data;
        dtls_->input(datagram, nowUs, records, data);
        send_records(records, &from);
        if (dtls_->connected()) associate(nowUs);
        for (const Bytes& packet : data) {
            if (!sctp_) break;
            std::vector<Bytes> packets, messages;
            sctp_->input(packet, nowUs, packets, messages);
            send_packets(packets);
            for (Bytes& m : messages) {
                heardUs_ = nowUs;
                if (inbox_.size() < kInbox) inbox_.push_back(std::move(m));
            }
        }
        note_open(nowUs);
        return true;
    }

    void update(std::uint64_t nowUs) override {
        start(nowUs);
        nowUs_ = nowUs;
        gather(nowUs);
        if (repeat_ && nowUs >= signalAtUs_) {
            due_ = true;
            signalAtUs_ = nowUs + kSignalRepeatUs;
        }
        if (ice_) {
            std::vector<Outgoing> out;
            ice_->update(nowUs, out);
            send_ice(out);
            if (ice_->connected()) {
                std::vector<Bytes> records;
                dtls_->update(nowUs, records);
                send_records(records);
            }
            if (sctp_) {
                std::vector<Bytes> packets;
                sctp_->update(nowUs, packets);
                send_packets(packets);
            }
            note_open(nowUs);
        }
        if (!openedUs_ && nowUs - startUs_ >= kPathOpenUs) failed_ = true;
        if (openedUs_ && nowUs - std::max(heardUs_, openedUs_) >= kPathSilentUs) failed_ = true;
        if ((ice_ && ice_->failed()) || (dtls_ && dtls_->failed()) || (sctp_ && sctp_->closed())) failed_ = true;
    }

    bool send(ByteView datagram, std::uint64_t nowUs) override {
        if (!usable(nowUs) || datagram.size() > kPathDatagram) return false;
        std::vector<Bytes> packets;
        sctp_->send(datagram, nowUs, packets);  // a full window drops it, as a network does
        send_packets(packets);
        return true;
    }

    bool receive(Bytes& out) override {
        if (inbox_.empty()) return false;
        out = std::move(inbox_.front());
        inbox_.pop_front();
        return true;
    }

    bool open() const override { return sctp_ && sctp_->established() && !failed_; }
    bool usable(std::uint64_t nowUs) const override {
        return open() && nowUs - std::max(heardUs_, openedUs_) < kPathFreshUs;
    }
    bool failed() const override { return failed_; }

private:
    void start(std::uint64_t nowUs) {
        if (started_) return;
        started_ = true;
        startUs_ = nowUs_ = nowUs;
    }

    void begin(bool controlling, bool dtlsServer, const Signal& s) {
        std::array<std::uint8_t, 8> tie{};
        if (!crypto::random_bytes(tie)) failed_ = true;
        std::uint64_t tieBreaker = 0;
        for (const std::uint8_t b : tie) tieBreaker = (tieBreaker << 8) | b;
        ice_ = std::make_unique<IceAgent>(controlling, local_,
                                          IceCredentials{std::string(s.ufrag), std::string(s.password)}, tieBreaker);
        dtls_ = std::make_unique<DtlsSession>(dtlsServer, identity_, s.fingerprint);
        dtlsServer_ = dtlsServer;
    }

    void add_remote(const SignalCandidate& c) {
        // A ".local" name is not resolved: the browser's own check tells the address.
        auto address = Address::parse(c.host);
        if (!address.ok()) return;
        address->port = c.port;
        if (ice_usable(*address)) ice_->add_remote(*address);
    }

    void add_local(std::uint8_t type, const Address& address) {
        if (localHosts_.size() >= kSignalCandidates) return;
        localHosts_.push_back({type, address.host(), address.port});
    }

    Signal with_candidates(SignalKind kind, std::size_t from) const {
        Signal s;
        s.kind = kind;
        for (std::size_t i = from; i < localHosts_.size() && s.count < kSignalCandidates; ++i)
            s.candidates[s.count++] = {localHosts_[i].type, localHosts_[i].host, localHosts_[i].port};
        return s;
    }

    // Our offer or answer. The offer is repeated until it is answered, the answer when the offer comes again.
    void describe(SignalKind kind, Setup setup) {
        Signal s = with_candidates(kind, 0);
        s.setup = setup;
        s.ufrag = local_.ufrag;
        s.password = local_.password;
        s.fingerprint = identity_->fingerprint;
        out_ = encode_signal(s);
        due_ = true;
        repeat_ = kind == SignalKind::Offer;
        signalAtUs_ = nowUs_ + kSignalRepeatUs;
    }

    // Asks the configured STUN servers where this socket is seen from.
    void gather(std::uint64_t nowUs) {
        for (StunServer& server : servers_) {
            if (server.answered || server.sends >= 3 || nowUs < server.nextUs || !options_.sendUdp) continue;
            if (!server.address.valid()) {
                const std::lock_guard<std::mutex> lock(server.lookup->mutex);
                for (const Address& a : server.lookup->addresses)
                    if (a.family == Address::Family::IPv4) {
                        server.address = a;
                        break;
                    }
                if (!server.address.valid()) continue;
            }
            StunWriter request(kStunBindingRequest, server.transaction);
            options_.sendUdp(server.address, request.finish({}));
            ++server.sends;
            server.nextUs = nowUs + 500'000;
        }
    }

    bool gathered(const Address& from, ByteView datagram) {
        for (StunServer& server : servers_) {
            if (server.answered || !(from == server.address)) continue;
            const auto message = parse_stun(datagram);
            if (!message || message->transaction != server.transaction || message->type != kStunBindingSuccess ||
                !message->mapped)
                continue;
            server.answered = true;
            const std::size_t before = localHosts_.size();
            add_local(1, *message->mapped);
            if (localHosts_.size() > before) {
                // An offer or answer not sent yet carries it too; one already out is followed by it.
                extra_.push_back(encode_signal(with_candidates(SignalKind::Candidates, before)));
            }
            return true;
        }
        return false;
    }

    void associate(std::uint64_t nowUs) {
        if (sctp_) return;
        sctp_ = std::make_unique<SctpAssociation>(!dtlsServer_);
        std::vector<Bytes> packets;
        sctp_->update(nowUs, packets);
        send_packets(packets);
    }

    void note_open(std::uint64_t nowUs) {
        if (!openedUs_ && sctp_ && sctp_->established()) openedUs_ = std::max<std::uint64_t>(nowUs, 1);
    }

    void send_ice(const std::vector<Outgoing>& out) {
        if (!options_.sendUdp) return;
        for (const Outgoing& o : out) options_.sendUdp(o.to, o.bytes);
    }

    // DTLS answers go back where the datagram came from until ICE has chosen a pair.
    void send_records(const std::vector<Bytes>& records, const Address* from = nullptr) {
        if (!options_.sendUdp || !ice_) return;
        const Address* to = ice_->connected() ? &ice_->selected() : from;
        if (!to) return;
        for (const Bytes& r : records) options_.sendUdp(*to, r);
    }

    void send_packets(const std::vector<Bytes>& packets) {
        if (!dtls_) return;
        std::vector<Bytes> records;
        for (const Bytes& p : packets) dtls_->send(p, records);
        send_records(records);
    }

    struct Local {
        std::uint8_t type;
        std::string host;
        std::uint16_t port;
    };

    PathOptions options_;
    std::shared_ptr<const DtlsIdentity> identity_;
    IceCredentials local_;
    std::vector<Local> localHosts_;
    std::vector<StunServer> servers_;
    std::unique_ptr<IceAgent> ice_;
    std::unique_ptr<DtlsSession> dtls_;
    std::unique_ptr<SctpAssociation> sctp_;
    bool dtlsServer_ = false;

    Bytes out_;  // our offer or answer
    bool due_ = false, repeat_ = false;
    std::uint64_t signalAtUs_ = 0;
    std::deque<Bytes> extra_, inbox_;
    std::uint64_t startUs_ = 0, nowUs_ = 0, openedUs_ = 0, heardUs_ = 0;
    bool started_ = false, failed_ = false;
};

}  // namespace

std::unique_ptr<PeerPath> make_peer_path(PathOptions options) {
    // One certificate per path: signing it costs a P-256 operation, and no two peers learn they talk to the same host.
    auto identity = make_dtls_identity();
    if (!identity.ok()) return nullptr;
    auto path = std::make_unique<NativePath>(std::move(options), std::move(*identity));
    return path;
}

}  // namespace fa::net::rtc

#endif
