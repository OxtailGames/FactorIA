#include "fa/platform/net/websocket_transport.h"

#include <algorithm>
#include <cctype>
#include <deque>
#include <map>

#include "fa/core/log.h"
#include "fa/platform/websocket_codec.h"
#include "wire.h"

namespace fa::net {
namespace {

constexpr std::size_t kMaxHeadBytes = 8192;
constexpr std::size_t kReadPerUpdate = 64u << 10;  // from one connection
constexpr std::size_t kMaxIncomingBytes = 4u
                                          << 20;  // of all, waiting for receive(); beyond it TCP holds the senders back
constexpr std::size_t kDatagramOverhead = 64;     // what a waiting datagram costs besides its bytes
constexpr std::size_t kAcceptsPerUpdate = 64;
constexpr std::size_t kEarlyDatagrams = 4;
constexpr u64 kCloseWaitUs = 1'000'000;

u64 us(double seconds) { return u64(std::clamp(seconds, 0.0, 86400.0) * 1e6); }

bool same_text(std::string_view a, std::string_view b) {
    return a.size() == b.size() && std::equal(a.begin(), a.end(), b.begin(), [](char x, char y) {
               return std::tolower(static_cast<unsigned char>(x)) == std::tolower(static_cast<unsigned char>(y));
           });
}

// A page of this computer: "http://localhost:8000", "https://127.0.0.1", "http://[::1]:80".
bool local_origin(std::string_view origin) {
    const std::size_t scheme = origin.find("://");
    if (scheme == std::string_view::npos) return false;
    auto at = split_host_port(origin.substr(scheme + 3), 80);
    if (!at.ok()) return false;
    if (same_text(at->host, "localhost")) return true;
    const auto numeric = Address::parse(at->host);
    return numeric.ok() && numeric->is_loopback();
}

bool origin_allowed(std::string_view origin, const std::vector<std::string>& allowed) {
    if (origin.empty()) return true;
    if (allowed.empty()) return local_origin(origin);
    return std::any_of(allowed.begin(), allowed.end(),
                       [&](const std::string& a) { return a == "*" || same_text(a, origin); });
}

// ---- server --------------------------------------------------------------------------------------------------------

struct Link {
    std::unique_ptr<StreamSocket> stream;
    Address remote;   // the other end of the TCP connection, or what a trusted proxy says it is
    Address address;  // what the datagrams carry, once the handshake is done
    std::unique_ptr<ws::Session> session;
    std::vector<u8> input;  // the HTTP head
    std::string out;        // not written yet
    u64 sinceUs = 0, openedUs = 0, claimedUs = 0, heardUs = 0, pingedUs = 0, closingUs = 0;
    bool open = false, spoke = false, closing = false, dead = false, proxied = false;
};

class WebSocketServerSocket final : public DatagramSocket {
public:
    WebSocketServerSocket(std::vector<std::unique_ptr<StreamListener>> listeners, const WebSocketServerOptions& options)
        : listeners_(std::move(listeners)), options_(options) {}

    ~WebSocketServerSocket() override {
        for (auto& link : links_) {
            if (link->open && !link->closing) (void)link->session->close(1001, "the server closed");
            write(*link);
        }
    }
    WebSocketServerSocket(const WebSocketServerSocket&) = delete;
    WebSocketServerSocket& operator=(const WebSocketServerSocket&) = delete;

    Address local_address() const override { return listeners_.front()->local_address(); }
    std::vector<Address> local_addresses() const override {
        std::vector<Address> all;
        for (const auto& l : listeners_) all.push_back(l->local_address());
        return all;
    }
    std::string_view transport_kind() const override { return "websocket"; }
    std::string describe(const Address& peer) const override {
        const auto it = open_.find(peer);
        return it == open_.end() ? peer.to_string() : it->second->remote.to_string();
    }

    void claim(const Address& peer) override {
        if (const auto it = open_.find(peer); it != open_.end()) it->second->claimedUs = now_;
    }

    bool send(const Address& to, std::span<const u8> data) override {
        const auto it = open_.find(to);
        if (it == open_.end() || it->second->closing || data.size() > kMaxDatagramBytes) return false;
        Link& link = *it->second;
        if (link.out.size() + link.session->pending_output_bytes() > options_.softQueueBytes) return false;
        return link.session->send_binary(data.data(), data.size()).ok();
    }

    bool receive(Address& from, std::vector<u8>& data) override {
        if (incoming_.empty()) return false;
        from = incoming_.front().first;
        data = std::move(incoming_.front().second);
        incomingBytes_ -= data.size() + kDatagramOverhead;
        incoming_.pop_front();
        return true;
    }

    void take_closed(std::vector<Address>& out) override {
        if (!incoming_.empty()) return;
        out.insert(out.end(), closed_.begin(), closed_.end());
        closed_.clear();
    }

    void advance(u64 nowUs) override {
        now_ = std::max(now_, nowUs);
        accept_new();
        // The first one read changes every time: a flood fills the queue from its own share only.
        const std::size_t count = links_.size();
        for (std::size_t i = 0; i < count; ++i) update(*links_[(first_ + i) % count]);
        ++first_;
        for (auto& link : links_) {
            if (!link->dead || !link->open) continue;
            open_.erase(link->address);
            closed_.push_back(link->address);
        }
        std::erase_if(links_, [](const std::unique_ptr<Link>& link) { return link->dead; });
        // Nobody may be asking: the list does not grow without end.
        if (closed_.size() > 4096) closed_.erase(closed_.begin(), closed_.end() - 4096);
    }

    void flush() override {
        for (auto& link : links_) write(*link);
    }

private:
    bool trusted(const Address& a) const {
        return std::any_of(options_.trustedProxies.begin(), options_.trustedProxies.end(),
                           [&](const Address& p) { return p.family == a.family && p.ip == a.ip; });
    }

    std::size_t connections_of(const Address& host, const Link* but) const {
        std::size_t n = 0;
        for (const auto& link : links_)
            if (link.get() != but && !link->dead && !link->proxied && link->remote.same_host(host)) ++n;
        return n;
    }

    static void refuse(StreamSocket& stream, int status, std::string_view reason) {
        const std::string answer = ws::build_reject_response(status, reason);
        (void)stream.write(std::span<const u8>(reinterpret_cast<const u8*>(answer.data()), answer.size()));
    }

    // Loopback or a private range: where a proxy of one's own connects from.
    static bool inside(const Address& a) {
        if (a.is_loopback()) return true;
        if (a.family == Address::Family::IPv6) return (a.ip[0] & 0xfe) == 0xfc;
        return a.ip[0] == 10 || (a.ip[0] == 172 && (a.ip[1] & 0xf0) == 16) || (a.ip[0] == 192 && a.ip[1] == 168);
    }

    void accept_new() {
        for (auto& listener : listeners_) {
            for (std::size_t n = 0; n < kAcceptsPerUpdate; ++n) {
                auto stream = listener->accept();
                if (!stream) break;
                const Address from = stream->remote_address();
                const bool proxy = trusted(from);
                if (links_.size() >= options_.maxConnections) {
                    refuse(*stream, 503, "Service Unavailable");
                    continue;
                }
                if (!proxy && connections_of(from, nullptr) >= options_.maxConnectionsPerAddress) {
                    refuse(*stream, 429, "Too Many Requests");
                    // A terminator nobody named counts as one player: said once, where its owner looks.
                    if (!toldProxy_ && inside(from)) {
                        toldProxy_ = true;
                        log(LogLevel::Warn, "net",
                            "refused a WebSocket connection: " + from.to_string() +
                                " holds as many as one address may. If it is a TLS terminator in front, name it in "
                                "trustedProxies (factoria relay --trusted-proxies).");
                    }
                    continue;
                }
                auto link = std::make_unique<Link>();
                link->stream = std::move(stream);
                link->remote = from;
                link->proxied = proxy;  // until the head says who is behind it
                link->sinceUs = now_;
                links_.push_back(std::move(link));
            }
        }
    }

    // Says no to the HTTP request and lets the answer leave.
    void reject(Link& link, int status, std::string_view reason) {
        link.out += ws::build_reject_response(status, reason);
        link.closing = true;
        link.closingUs = now_;
    }

    void handshake(Link& link) {
        const std::string_view text(reinterpret_cast<const char*>(link.input.data()), link.input.size());
        const std::size_t end = ws::find_head_end(text);
        if (end == std::string_view::npos) {
            if (link.input.size() > kMaxHeadBytes) link.dead = true;
            return;
        }
        if (end > kMaxHeadBytes) {
            link.dead = true;
            return;
        }
        const auto request = ws::parse_client_request(text.substr(0, end));
        if (!request.ok()) return reject(link, 400, "Bad Request");
        if (!origin_allowed(request->header("origin"), options_.origins)) return reject(link, 403, "Forbidden");
        const bool named = std::find(request->subprotocols.begin(), request->subprotocols.end(),
                                     kWebSocketSubprotocol) != request->subprotocols.end();
        if (!named && !request->subprotocols.empty()) return reject(link, 400, "Bad Request");
        if (link.proxied) {
            // Every line of it, in order: a proxy may add one of its own after the line the client made up.
            std::string forwarded;
            for (const auto& [name, value] : request->headers)
                if (name == "x-forwarded-for") forwarded += "," + value;
            forwarded.erase(0, forwarded.find_last_of(',') + 1);
            forwarded.erase(0, forwarded.find_first_not_of(' '));
            const auto client = Address::parse(forwarded);
            if (client.ok()) {
                link.remote = *client;
                link.proxied = false;
                if (connections_of(link.remote, &link) >= options_.maxConnectionsPerAddress)
                    return reject(link, 429, "Too Many Requests");
            }
        }
        link.address = link.remote;
        do {
            link.address.port = nextPort_;
            nextPort_ = nextPort_ == 65535 ? u16(1) : u16(nextPort_ + 1);
        } while (open_.count(link.address) != 0);
        ws::SessionOptions session;
        session.role = ws::Role::Server;
        session.maxMessageBytes = kMaxDatagramBytes;
        link.session = std::make_unique<ws::Session>(session);
        link.out += ws::build_server_response(*request, named ? kWebSocketSubprotocol : std::string_view{});
        link.open = true;
        link.openedUs = link.claimedUs = link.heardUs = link.pingedUs = now_;
        open_[link.address] = &link;
        const std::vector<u8> rest(link.input.begin() + std::ptrdiff_t(end), link.input.end());
        std::vector<u8>().swap(link.input);
        feed(link, rest);
    }

    void feed(Link& link, const std::vector<u8>& bytes) {
        if (bytes.empty()) return;
        events_.clear();
        link.session->feed(bytes.data(), bytes.size(), events_);
        for (const ws::Event& e : events_) {
            link.heardUs = now_;
            if (e.type == ws::Event::Type::Binary && !link.closing && !e.data.empty()) {
                link.spoke = true;
                incomingBytes_ += e.data.size() + kDatagramOverhead;
                incoming_.emplace_back(link.address, std::vector<u8>(e.data.begin(), e.data.end()));
            } else if (e.type == ws::Event::Type::Text) {
                (void)link.session->close(1003, "only binary messages");
                close_soon(link);
            } else if (e.type == ws::Event::Type::Close || e.type == ws::Event::Type::Failure) {
                close_soon(link);
            }
        }
    }

    void close_soon(Link& link) {
        if (link.closing) return;
        link.closing = true;
        link.closingUs = now_;
    }

    void update(Link& link) {
        if (link.dead) return;
        bool more = true;
        if (incomingBytes_ < kMaxIncomingBytes) {
            read_.clear();
            more = link.stream->read(read_, kReadPerUpdate);
            if (link.open) {
                feed(link, read_);
            } else if (!link.closing) {
                link.input.insert(link.input.end(), read_.begin(), read_.end());
                handshake(link);
            }
        }
        if (link.open && !link.closing) {
            // Answering pings costs nothing: a place is held by somebody who sends, or whom the owner knows.
            const bool mute = !link.spoke && now_ - link.openedUs >= us(options_.firstMessageSeconds);
            const bool nobody = options_.unclaimedSeconds > 0 && now_ - link.claimedUs >= us(options_.unclaimedSeconds);
            if (now_ - link.heardUs >= us(options_.silenceSeconds)) {
                (void)link.session->close(1001, "silent for too long");
                close_soon(link);
            } else if (mute || nobody) {
                (void)link.session->close(1008, mute ? "no message was sent" : "in no room");
                close_soon(link);
            } else if (now_ - link.pingedUs >= us(options_.pingSeconds)) {
                link.pingedUs = now_;
                (void)link.session->send_ping();
            }
        }
        if (!link.open && !link.closing && now_ - link.sinceUs >= us(options_.handshakeTimeoutSeconds))
            link.dead = true;
        write(link);
        if (link.out.size() > options_.hardQueueBytes) link.dead = true;
        if (!more) link.dead = true;
        // Closing: once the last bytes left, or after a while when the other end does not take them.
        if (link.closing &&
            ((link.out.empty() && (!link.open || link.session->done())) || now_ - link.closingUs >= kCloseWaitUs))
            link.dead = true;
    }

    void write(Link& link) {
        if (link.dead) return;
        if (link.session && link.session->has_output()) link.out += link.session->take_output();
        while (!link.out.empty()) {
            const auto n =
                link.stream->write(std::span<const u8>(reinterpret_cast<const u8*>(link.out.data()), link.out.size()));
            if (n < 0) link.dead = true;
            if (n <= 0) return;
            link.out.erase(0, std::size_t(n));
        }
    }

    std::vector<std::unique_ptr<StreamListener>> listeners_;
    WebSocketServerOptions options_;
    std::vector<std::unique_ptr<Link>> links_;  // in order of arrival
    std::map<Address, Link*> open_;
    std::deque<std::pair<Address, std::vector<u8>>> incoming_;
    std::size_t incomingBytes_ = 0;
    std::vector<Address> closed_;
    bool toldProxy_ = false;
    std::vector<u8> read_;
    std::vector<ws::Event> events_;
    u64 now_ = 0;
    std::size_t first_ = 0;
    u16 nextPort_ = 1;
};

// ---- client --------------------------------------------------------------------------------------------------------

class WebSocketClientSocket final : public DatagramSocket {
public:
    WebSocketClientSocket(std::unique_ptr<WebSocket> socket, std::string url, const WebSocketClientOptions& options)
        : socket_(std::move(socket)), url_(std::move(url)), options_(options) {}

    Address local_address() const override { return Address::loopback(Address::Family::IPv4, 0); }
    std::string_view transport_kind() const override { return "websocket"; }
    std::string describe(const Address&) const override { return url_; }
    std::string broken() const override { return incoming_.empty() ? broken_ : std::string(); }

    bool send(const Address&, std::span<const u8> data) override {
        if (data.size() > kMaxDatagramBytes) return false;
        if (socket_->state() == WebSocketState::Connecting) {
            // The handshake's first datagrams: sent the moment the connection opens, not a resend later.
            if (early_.size() < kEarlyDatagrams) early_.emplace_back(data.begin(), data.end());
            return true;
        }
        if (socket_->state() != WebSocketState::Open) return false;
        if (socket_->buffered_amount() + data.size() > options_.maxQueuedBytes) return false;
        return socket_->send_binary(data.data(), data.size()).ok();
    }

    bool receive(Address& from, std::vector<u8>& data) override {
        if (incoming_.empty()) pump();
        if (incoming_.empty()) return false;
        from = websocket_server_address();
        data.assign(incoming_.front().begin(), incoming_.front().end());
        incoming_.pop_front();
        return true;
    }

    void advance(u64) override {
        if (incoming_.empty()) pump();
    }

private:
    void pump() {
        events_.clear();
        socket_->poll(events_);
        for (WebSocketEvent& e : events_) {
            if (e.type == WebSocketEvent::Type::Open) {
                for (const auto& d : early_) (void)socket_->send_binary(d.data(), d.size());
                early_.clear();
            } else if (e.type == WebSocketEvent::Type::Binary) {
                if (e.data.size() <= kMaxDatagramBytes) incoming_.push_back(std::move(e.data));
            } else if (e.type == WebSocketEvent::Type::Error) {
                error_ = wire::printable_text(e.error);
            } else if (e.type == WebSocketEvent::Type::Close) {
                if (!error_.empty())
                    broken_ = url_ + ": " + error_;
                else
                    broken_ = url_ + " closed the connection (code " + std::to_string(e.code) +
                              (e.reason.empty() ? "" : ": " + wire::printable_text(e.reason)) + ")";
            }
        }
    }

    std::unique_ptr<WebSocket> socket_;
    std::string url_;
    WebSocketClientOptions options_;
    std::deque<std::string> incoming_;
    std::vector<std::vector<u8>> early_;
    std::string error_, broken_;
    std::vector<WebSocketEvent> events_;
};

}  // namespace

Result<std::unique_ptr<DatagramSocket>> websocket_server_socket(std::vector<std::unique_ptr<StreamListener>> listeners,
                                                                const WebSocketServerOptions& options) {
    if (listeners.empty() ||
        std::any_of(listeners.begin(), listeners.end(), [](const auto& l) { return l == nullptr; }))
        return make_error("net: a WebSocket server needs a listener");
    return std::unique_ptr<DatagramSocket>(std::make_unique<WebSocketServerSocket>(std::move(listeners), options));
}

Address websocket_server_address() { return Address::loopback(Address::Family::IPv4, 1); }

Result<std::unique_ptr<DatagramSocket>> websocket_client_socket(WebSocketClient& client, const std::string& url,
                                                                const WebSocketClientOptions& options) {
    WebSocketRequest request;
    request.url = url;
    request.subprotocols = {std::string(kWebSocketSubprotocol)};
    request.connectTimeoutSec = std::clamp(options.connectTimeoutSeconds, 0.1, 3600.0);
    request.maxMessageBytes = kMaxDatagramBytes;
    auto socket = client.connect(std::move(request));
    if (!socket.ok()) return socket.error();
    return std::unique_ptr<DatagramSocket>(std::make_unique<WebSocketClientSocket>(std::move(*socket), url, options));
}

Result<std::unique_ptr<UdpTransport>> listen_websocket(const std::vector<Address>& addresses,
                                                       const WebSocketServerOptions& options,
                                                       const NetIdentity& identity, const UdpConfig& config) {
    std::vector<std::unique_ptr<StreamListener>> listeners;
    for (const Address& a : addresses) {
        auto listener = listen_tcp(a);
        if (!listener.ok()) return listener.error();
        listeners.push_back(std::move(*listener));
    }
    auto socket = websocket_server_socket(std::move(listeners), options);
    if (!socket.ok()) return socket.error();
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(std::move(*socket));
    return UdpTransport::listen(std::move(sockets), identity, config);
}

Result<std::unique_ptr<UdpTransport>> connect_websocket(const std::string& url,
                                                        const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                        const UdpConfig& config, WebSocketClient* client) {
    std::unique_ptr<WebSocketClient> system;
    if (!client) {
        system = make_system_websocket_client();
        client = system.get();
    }
    WebSocketClientOptions options;
    options.connectTimeoutSeconds = config.timeoutSeconds;
    auto socket = websocket_client_socket(*client, url, options);
    if (!socket.ok()) return socket.error();
    return UdpTransport::connect(std::move(*socket), websocket_server_address(), serverKey, config);
}

}  // namespace fa::net
