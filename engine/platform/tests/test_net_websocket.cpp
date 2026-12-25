// The real-time transport over WebSocket: the server's own HTTP handshake and limits over streams in memory, hostile and
// slow clients, and once over real sockets on the loopback. Every clock here is the test's own except in that last case.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <string>
#include <thread>

#include "fa/core/log.h"
#include "fa/platform/net/simulator.h"
#include "fa/platform/net/websocket_transport.h"
#include "fa/platform/websocket_codec.h"

using namespace fa;
using namespace fa::net;

namespace {

constexpr u64 kStepUs = 10'000;

Address at(const char* text) {
    auto a = Address::parse(text);
    REQUIRE_MESSAGE(a.ok(), text);
    return *a;
}
std::vector<u8> bytes(const std::string& s) { return std::vector<u8>(s.begin(), s.end()); }
std::string text(const std::vector<u8>& b) { return std::string(b.begin(), b.end()); }
std::span<const u8> span_of(const std::string& s) { return {reinterpret_cast<const u8*>(s.data()), s.size()}; }

// The client's side of a WebSocket over a stream in memory.
class PipeWebSocket final : public WebSocket {
public:
    PipeWebSocket(std::unique_ptr<StreamSocket> stream, const WebSocketRequest& request) : stream_(std::move(stream)) {
        offered_ = request.subprotocols;
        const std::uint8_t random[16] = {1, 2, 3};
        key_ = ws::make_client_key(random);
        auto url = ws::parse_url(request.url);
        REQUIRE(url.ok());
        auto head = ws::build_client_request(*url, key_, offered_, request.headers);
        REQUIRE(head.ok());
        out_ = *head;
        ws::SessionOptions options;
        options.role = ws::Role::Client;
        options.maskKey = [] { return std::uint32_t(0x11223344); };
        options.maxMessageBytes = request.maxMessageBytes;
        session_ = std::make_unique<ws::Session>(options);
    }
    WebSocketState state() const override { return state_; }
    Result<void> send_text(std::string_view message) override { return session_->send_text(message); }
    Result<void> send_binary(const void* data, std::size_t size) override {
        auto queued = session_->send_binary(data, size);
        write();
        return queued;
    }
    Result<void> close(int code, std::string_view reason) override { return session_->close(code, reason); }
    std::size_t buffered_amount() const override { return out_.size(); }
    std::size_t poll(std::vector<WebSocketEvent>& out) override {
        const std::size_t before = out.size();
        if (state_ == WebSocketState::Closed) return 0;
        bool alive = stream_ != nullptr;
        if (alive) {
            write();
            std::vector<u8> read;
            alive = stream_->read(read, 1u << 20);
            in_.append(read.begin(), read.end());
        }
        if (state_ == WebSocketState::Connecting) {
            const std::size_t end = ws::find_head_end(in_);
            if (end != std::string::npos) {
                const auto answer = ws::check_server_response(in_.substr(0, end), key_, offered_);
                status = answer.status;
                if (answer.ok) {
                    state_ = WebSocketState::Open;
                    out.push_back(WebSocketEvent::open(answer.subprotocol));
                    in_.erase(0, end);
                } else {
                    alive = false;
                }
            }
        }
        if (state_ == WebSocketState::Open) {
            std::vector<ws::Event> events;
            session_->feed(in_.data(), in_.size(), events);
            in_.clear();
            for (const ws::Event& e : events) {
                if (e.type == ws::Event::Type::Binary) out.push_back(WebSocketEvent::binary(e.data));
                if (e.type == ws::Event::Type::Close) {
                    closeCode = e.code;
                    write();
                    end_with(out, WebSocketEvent::close(e.code, e.reason, true));
                }
            }
            if (state_ == WebSocketState::Open) write();
        }
        if (!alive && state_ != WebSocketState::Closed) {
            out.push_back(WebSocketEvent::failure("the stream ended", {}, status));
            end_with(out, WebSocketEvent::close(1006, "", false));
        }
        return out.size() - before;
    }
    // The line breaks with no close frame.
    void drop() { stream_.reset(); }

    int status = 0;
    int closeCode = 0;

private:
    void end_with(std::vector<WebSocketEvent>& out, WebSocketEvent event) {
        out.push_back(std::move(event));
        state_ = WebSocketState::Closed;
    }
    void write() {
        if (session_->has_output() && state_ != WebSocketState::Connecting) out_ += session_->take_output();
        if (!stream_ || out_.empty()) return;
        const auto n = stream_->write(span_of(out_));
        if (n > 0) out_.erase(0, std::size_t(n));
    }

    std::unique_ptr<StreamSocket> stream_;
    std::unique_ptr<ws::Session> session_;
    std::vector<std::string> offered_;
    std::string key_, out_, in_;
    WebSocketState state_ = WebSocketState::Connecting;
};

class PipeClient final : public WebSocketClient {
public:
    PipeClient(MemoryStreamNetwork& net, const Address& server) : net_(net), server_(server) {}
    std::string name() const override { return "pipe"; }
    bool available() const override { return true; }
    Result<std::unique_ptr<WebSocket>> connect(WebSocketRequest request) override {
        for (const auto& h : headers) request.headers.push_back(h);
        auto made = std::make_unique<PipeWebSocket>(net_.connect(from, server_), request);
        last = made.get();
        return std::unique_ptr<WebSocket>(std::move(made));
    }
    Address from = at("10.0.0.2:0");
    std::vector<std::pair<std::string, std::string>> headers;
    PipeWebSocket* last = nullptr;

private:
    MemoryStreamNetwork& net_;
    Address server_;
};

struct End {
    std::unique_ptr<UdpTransport> transport;
    std::vector<Event> messages, connected, disconnected;
    void collect() {
        Event e;
        while (transport && transport->poll(e)) {
            if (e.type == Event::Type::Connected)
                connected.push_back(std::move(e));
            else if (e.type == Event::Type::Disconnected)
                disconnected.push_back(std::move(e));
            else
                messages.push_back(std::move(e));
        }
    }
    PeerId peer() const { return connected.empty() ? 0 : connected.back().peer; }
};

struct World {
    MemoryStreamNetwork net;
    NetIdentity identity;
    Address serverAt = at("10.0.0.1:443");
    PipeClient pipes{net, at("10.0.0.1:443")};
    End server, client;
    u64 now = 1'000'000;

    World() {
        crypto::Ed25519Seed seed{};
        seed[0] = 9;
        identity = NetIdentity::from_seed(seed);
    }
    std::unique_ptr<DatagramSocket> server_socket(const WebSocketServerOptions& options = {}) {
        std::vector<std::unique_ptr<StreamListener>> listeners;
        listeners.push_back(net.listen(serverAt));
        auto s = websocket_server_socket(std::move(listeners), options);
        REQUIRE(s.ok());
        return std::move(*s);
    }
    void listen(const WebSocketServerOptions& options = {}, const UdpConfig& config = {}) {
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(server_socket(options));
        auto s = UdpTransport::listen(std::move(sockets), identity, config);
        REQUIRE(s.ok());
        server.transport = std::move(*s);
    }
    void dial(const UdpConfig& config = {}) {
        auto socket = websocket_client_socket(pipes, "ws://10.0.0.1:443/play");
        REQUIRE(socket.ok());
        auto c = UdpTransport::connect(std::move(*socket), websocket_server_address(), identity.publicKey, config);
        REQUIRE(c.ok());
        client.transport = std::move(*c);
    }
    void step() {
        now += kStepUs;
        if (client.transport) client.transport->update(now);
        if (server.transport) server.transport->update(now);
        client.collect();
        server.collect();
    }
    void run(double seconds) {
        for (u64 end = now + u64(seconds * 1e6); now < end;) step();
    }
    template <class Done>
    bool until(double seconds, Done done) {
        for (u64 end = now + u64(seconds * 1e6); now < end;) {
            step();
            if (done()) return true;
        }
        return false;
    }
    bool connect(const UdpConfig& config = {}) {
        listen({}, config);
        dial(config);
        return until(5, [&] { return !client.connected.empty() && !server.connected.empty(); });
    }
};

// A socket alone, with a clock: for what a client writes by hand.
struct Door {
    World world;
    std::unique_ptr<DatagramSocket> socket;
    explicit Door(const WebSocketServerOptions& options = {}) : socket(world.server_socket(options)) {}
    void tick(double seconds = 0.01) {
        world.now += u64(seconds * 1e6);
        socket->advance(world.now);
        socket->flush();
    }
    std::unique_ptr<StreamSocket> dial(const char* from = "10.0.0.2:0") {
        return world.net.connect(at(from), world.serverAt);
    }
    static std::string request(const std::string& extra = {}) {
        return "GET / HTTP/1.1\r\nHost: game\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
               "Sec-WebSocket-Version: 13\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n" +
               extra + "\r\n";
    }
    // Sends `head` and returns what comes back.
    std::string answer(StreamSocket& s, const std::string& head) {
        REQUIRE(s.write(span_of(head)) == std::ptrdiff_t(head.size()));
        tick();
        tick();
        std::vector<u8> back;
        (void)s.read(back, 1u << 20);
        return text(back);
    }
    static bool ended(StreamSocket& s) {
        std::vector<u8> back;
        return !s.read(back, 1u << 20);
    }
};

std::string status_of(const std::string& answer) { return answer.substr(0, answer.find('\r')); }

// A masked frame of a client, its mask all zeros.
std::string frame(u8 opcode, const std::string& payload) {
    std::string out;
    out += char(0x80 | opcode);
    if (payload.size() < 126) {
        out += char(0x80 | payload.size());
    } else {
        out += '\xfe';  // masked, and a length of two bytes follows
        out += char(payload.size() >> 8);
        out += char(payload.size() & 0xff);
    }
    out += std::string(4, '\0');
    return out + payload;
}

}  // namespace

TEST_CASE("net: a WebSocket carries the transport's handshake, channels and messages both ways") {
    World w;
    REQUIRE(w.connect());
    CHECK(w.client.transport->kind() == "websocket");
    CHECK(w.server.transport->kind() == "websocket");
    REQUIRE(w.client.transport->send(1, bytes("hello"), {}).ok());
    SendOptions unreliable;
    unreliable.delivery = Delivery::Unreliable;
    REQUIRE(w.server.transport->send(w.server.peer(), bytes("world"), unreliable).ok());
    REQUIRE(w.server.transport->send(w.server.peer(), bytes(std::string(100'000, 'x')), {}).ok());
    REQUIRE(w.until(5, [&] { return w.server.messages.size() == 1 && w.client.messages.size() == 2; }));
    CHECK(text(w.server.messages[0].data) == "hello");
    CHECK(text(w.client.messages[0].data) == "world");
    CHECK(w.client.messages[1].data.size() == 100'000);
    REQUIRE(w.server.transport->stats(w.server.peer()));
    CHECK(w.server.transport->stats(w.server.peer())->address.rfind("10.0.0.2:", 0) == 0);
    REQUIRE(w.client.transport->stats(1));
    CHECK(w.client.transport->stats(1)->address == "ws://10.0.0.1:443/play");

    w.client.transport->close("bye");
    REQUIRE(w.until(5, [&] { return !w.server.disconnected.empty(); }));
    CHECK(w.server.disconnected[0].reason == DisconnectReason::Remote);
    CHECK(w.server.disconnected[0].text == "bye");
}

TEST_CASE("net: a WebSocket that drops ends the connection at once on both ends") {
    World w;
    REQUIRE(w.connect());
    w.pipes.last->drop();
    REQUIRE(w.until(1, [&] { return !w.server.disconnected.empty() && !w.client.disconnected.empty(); }));
    CHECK(w.server.disconnected[0].reason == DisconnectReason::Timeout);  // lost, not closed: it may come back
    CHECK(w.server.disconnected[0].text == "the peer's connection closed");
    CHECK(w.client.disconnected[0].reason == DisconnectReason::Timeout);
    CHECK(w.client.disconnected[0].text.find("the connection was lost: ws://10.0.0.1:443/play") == 0);
    CHECK(w.server.transport->peers().empty());
}

TEST_CASE("net: a WebSocket that nothing answers fails with its address") {
    World w;
    w.dial();
    REQUIRE(w.until(1, [&] { return !w.client.disconnected.empty(); }));
    CHECK(w.client.disconnected[0].reason == DisconnectReason::Failed);
    CHECK(w.client.disconnected[0].text.find("ws://10.0.0.1:443/play: the stream ended") == 0);
}

TEST_CASE("net: a WebSocket stream that takes no more drops datagrams from our queue, and recovers") {
    World w;
    REQUIRE(w.connect());
    w.net.set_window(2000);
    SendOptions unreliable;
    unreliable.delivery = Delivery::Unreliable;
    // The client is not updated: it reads nothing while the server keeps sending.
    auto held = std::move(w.client.transport);
    for (int i = 0; i < 600; ++i) {
        (void)w.server.transport->send(w.server.peer(), bytes(std::string(1000, char('a' + i % 26))), unreliable);
        w.step();
    }
    w.client.transport = std::move(held);
    w.net.set_window(1u << 20);
    w.run(1);
    CHECK(w.server.disconnected.empty());
    CHECK(w.client.disconnected.empty());
    // What had not been written stayed in our queue and expired there: far fewer arrive than the 600 sent.
    CHECK(w.client.messages.size() < 400);
    w.client.messages.clear();
    REQUIRE(w.server.transport->send(w.server.peer(), bytes("after"), {}).ok());
    REQUIRE(w.until(10, [&] { return !w.client.messages.empty(); }));
    CHECK(text(w.client.messages.back().data) == "after");
}

TEST_CASE("net: the simulator works over a WebSocket") {
    World w;
    REQUIRE(w.connect());
    Conditions bad;
    bad.delayMs = 40;
    bad.loss = 0.3;
    REQUIRE(w.client.transport->simulate(bad, 5));
    for (int i = 0; i < 50; ++i) REQUIRE(w.client.transport->send(1, bytes(std::to_string(i)), {}).ok());
    REQUIRE(w.until(20, [&] { return w.server.messages.size() == 50; }));
    CHECK(text(w.server.messages.back().data) == "49");
    // Smoothed from the handshake's undelayed sample, it climbs towards the 80 ms of the simulated round trip.
    CHECK(w.client.transport->stats(1)->rttMs >= 30);
}

TEST_CASE("net: a WebSocket server takes the pages it was told to, and clients that are not pages") {
    const auto ask = [](const std::vector<std::string>& origins, const std::string& header) {
        WebSocketServerOptions options;
        options.origins = origins;
        Door door(options);
        auto s = door.dial();
        return status_of(door.answer(*s, Door::request(header)));
    };
    const std::string yes = "HTTP/1.1 101 Switching Protocols";
    const std::string no = "HTTP/1.1 403 Forbidden";
    CHECK(ask({}, "") == yes);
    CHECK(ask({}, "Origin: http://localhost:8000\r\n") == yes);
    CHECK(ask({}, "Origin: http://127.0.0.1\r\n") == yes);
    CHECK(ask({}, "Origin: http://[::1]:5\r\n") == yes);
    CHECK(ask({}, "Origin: https://example.com\r\n") == no);
    CHECK(ask({}, "Origin: null\r\n") == no);
    CHECK(ask({"https://example.com"}, "Origin: https://EXAMPLE.com\r\n") == yes);
    CHECK(ask({"https://example.com"}, "Origin: https://example.com.evil.net\r\n") == no);
    CHECK(ask({"https://example.com"}, "Origin: http://localhost\r\n") == no);
    CHECK(ask({"*"}, "Origin: https://anything.test\r\n") == yes);
    CHECK(ask({}, "Sec-WebSocket-Protocol: chat\r\n") == "HTTP/1.1 400 Bad Request");
}

TEST_CASE("net: a WebSocket server limits connections per address, behind a proxy by the address it forwards") {
    WebSocketServerOptions options;
    options.maxConnectionsPerAddress = 2;
    options.maxConnections = 5;
    options.trustedProxies = {at("10.0.0.9:0")};
    Door door(options);
    const auto open = [&](const char* from, const std::string& extra) {
        auto s = door.dial(from);
        const std::string status = status_of(door.answer(*s, Door::request(extra)));
        return std::pair<std::unique_ptr<StreamSocket>, std::string>(std::move(s), status);
    };
    const std::string yes = "HTTP/1.1 101 Switching Protocols";
    const std::string tooMany = "HTTP/1.1 429 Too Many Requests";
    auto a = open("10.0.0.2:0", "");
    auto b = open("10.0.0.2:0", "");
    CHECK(a.second == yes);
    CHECK(b.second == yes);
    // Once, and only for an address a terminator of one's own could have, the log says what to do if it is one.
    int told = 0;
    const int sink =
        add_log_sink([&](const LogEntry& e) { told += e.message.find("trustedProxies") != std::string::npos ? 1 : 0; });
    CHECK(open("10.0.0.2:0", "").second == tooMany);
    CHECK(open("10.0.0.2:0", "").second == tooMany);
    remove_log_sink(sink);
    CHECK(told == 1);
    // What the client writes first in the header is its own claim: the proxy's entry, the last, counts.
    auto c = open("10.0.0.9:0", "X-Forwarded-For: 1.2.3.4, 10.0.0.2\r\n");
    CHECK(c.second == tooMany);
    // A proxy that adds a line of its own instead: its line is the last one.
    CHECK(open("10.0.0.9:0", "X-Forwarded-For: 1.2.3.4\r\nX-Forwarded-For: 10.0.0.2\r\n").second == tooMany);
    auto d = open("10.0.0.9:0", "X-Forwarded-For: 10.0.0.2, 10.0.0.7\r\n");
    auto e = open("10.0.0.9:0", "X-Forwarded-For: 10.0.0.7\r\n");
    CHECK(d.second == yes);
    CHECK(e.second == yes);
    CHECK(open("10.0.0.9:0", "X-Forwarded-For: 10.0.0.7\r\n").second == tooMany);
    auto f = open("10.0.0.3:0", "");
    CHECK(f.second == yes);
    CHECK(open("10.0.0.4:0", "").second == "HTTP/1.1 503 Service Unavailable");
    // An address that left frees its place.
    a.first.reset();
    door.tick();
    CHECK(open("10.0.0.2:0", "").second == yes);
}

TEST_CASE("net: a WebSocket server drops hostile and silent clients and keeps serving") {
    Door door;
    Address from;
    std::vector<u8> data;
    const auto open = [&] {
        auto s = door.dial();
        REQUIRE(status_of(door.answer(*s, Door::request())) == "HTTP/1.1 101 Switching Protocols");
        return s;
    };
    {  // half a request: gone after the handshake's time
        auto s = door.dial();
        (void)door.answer(*s, "GET / HTTP/1.1\r\n");
        CHECK_FALSE(Door::ended(*s));
        door.tick(11);
        CHECK(Door::ended(*s));
    }
    {  // a head that never ends
        auto s = door.dial();
        (void)door.answer(*s, "GET / HTTP/1.1\r\nX: " + std::string(9000, 'a'));
        CHECK(Door::ended(*s));
    }
    {  // not HTTP at all
        auto s = door.dial();
        CHECK(status_of(door.answer(*s, std::string("\x16\x03\x01\x02\x00\r\n\r\n", 9))) == "HTTP/1.1 400 Bad Request");
    }
    for (const std::string& bad : {frame(1, "text"), frame(2, std::string(kMaxDatagramBytes + 1, 'x')),
                                   std::string("\x82\x03"
                                               "abc"),
                                   std::string(64, '\xff')}) {
        CAPTURE(bad.size());
        auto s = open();
        (void)door.answer(*s, bad);
        door.tick(2);
        CHECK(Door::ended(*s));
        CHECK_FALSE(door.socket->receive(from, data));
    }
    {  // empty messages are nothing
        auto s = open();
        std::string many;
        for (int i = 0; i < 500; ++i) many += frame(2, "");
        (void)door.answer(*s, many);
        CHECK_FALSE(door.socket->receive(from, data));
    }
    {  // silence, after a message: who never sends one is closed sooner (below)
        auto s = open();
        (void)door.answer(*s, frame(2, "once"));
        REQUIRE(door.socket->receive(from, data));
        door.tick(11);
        std::vector<u8> back;
        (void)s->read(back, 1000);
        REQUIRE(back.size() >= 2);
        CHECK(back[0] == 0x89);  // a ping
        door.tick(31);
        door.tick(2);
        CHECK(Door::ended(*s));
    }
    {  // pings that are never read: the answers pile up to the hard limit
        door.world.net.set_window(1000);
        auto s = open();
        std::string pings;
        for (int i = 0; i < 400; ++i) pings += frame(9, std::string(120, 'p'));
        bool gone = false;
        for (int i = 0; i < 200 && !gone; ++i) {
            (void)s->write(span_of(pings));
            const std::ptrdiff_t probe = s->write(span_of(pings.substr(0, 1)));
            gone = probe < 0;
            door.tick();
        }
        CHECK(gone);
        door.world.net.set_window(1u << 20);
    }
    // And a good one still gets through, both ways.
    auto s = open();
    (void)door.answer(*s, frame(2, "ping"));
    REQUIRE(door.socket->receive(from, data));
    CHECK(text(data) == "ping");
    CHECK(door.socket->send(from, bytes("pong")));
    door.tick();
    std::vector<u8> back;
    (void)s->read(back, 1000);
    CHECK(text(back) == std::string("\x82\x04pong"));
    CHECK_FALSE(door.socket->send(at("10.9.9.9:1"), bytes("nobody")));
}

TEST_CASE("net: answering pings does not hold a WebSocket open") {
    WebSocketServerOptions options;
    options.unclaimedSeconds = 15;
    Door door(options);
    Address from;
    std::vector<u8> data;
    const auto open = [&](const char* at) {
        auto s = door.dial(at);
        REQUIRE(status_of(door.answer(*s, Door::request())) == "HTTP/1.1 101 Switching Protocols");
        return s;
    };
    auto mute = open("10.0.0.2:0"), stranger = open("10.0.0.3:0"), known = open("10.0.0.4:0");
    (void)door.answer(*stranger, frame(2, "hello"));
    REQUIRE(door.socket->receive(from, data));
    (void)door.answer(*known, frame(2, "hello"));
    Address knownAt;
    REQUIRE(door.socket->receive(knownAt, data));
    const auto run = [&](int seconds) {
        for (int i = 0; i < seconds; ++i) {
            door.socket->claim(knownAt);
            for (StreamSocket* s : {mute.get(), stranger.get(), known.get()}) {
                const std::string pong = frame(10, "");
                (void)s->write(span_of(pong));
                std::vector<u8> back;
                (void)s->read(back, 1u << 20);
            }
            door.tick(1);
        }
    };
    run(8);
    CHECK_FALSE(Door::ended(*mute));
    run(4);  // ten seconds without a message
    CHECK(Door::ended(*mute));
    CHECK_FALSE(Door::ended(*stranger));
    run(5);  // fifteen that nobody claimed it
    CHECK(Door::ended(*stranger));
    CHECK_FALSE(Door::ended(*known));
    run(30);
    CHECK_FALSE(Door::ended(*known));
}

TEST_CASE("net: a WebSocket server and client talk over the loopback") {
    crypto::Ed25519Seed seed{};
    seed[0] = 3;
    const NetIdentity identity = NetIdentity::from_seed(seed);
    auto server = listen_websocket({Address::loopback(Address::Family::IPv4, 0)}, {}, identity, {});
    REQUIRE_MESSAGE(server.ok(), server.error().message);
    const std::string url = "ws://" + (*server)->local_addresses().at(0).to_string() + "/";
    std::unique_ptr<WebSocketClient> platform = make_system_websocket_client();
#if !defined(_WIN32)
    if (!platform->available()) platform = make_tcp_websocket_client();
#endif
    REQUIRE(platform->available());
    auto client = connect_websocket(url, identity.publicKey, {}, platform.get());
    REQUIRE_MESSAGE(client.ok(), client.error().message);
    const auto start = std::chrono::steady_clock::now();
    std::string atServer, atClient;
    bool sent = false;
    while (atClient.empty() && std::chrono::steady_clock::now() - start < std::chrono::seconds(20)) {
        const u64 now = u64(
            std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now().time_since_epoch())
                .count());
        (*client)->update(now);
        (*server)->update(now);
        Event e;
        while ((*server)->poll(e)) {
            if (e.type != Event::Type::Message) continue;
            atServer = text(e.data);
            REQUIRE((*server)->send(e.peer, bytes("echo " + atServer), {}).ok());
        }
        while ((*client)->poll(e)) {
            if (e.type == Event::Type::Message) atClient = text(e.data);
            REQUIRE_MESSAGE(e.type != Event::Type::Disconnected, e.text);
            if (e.type == Event::Type::Connected) sent = (*client)->send(1, bytes("over tcp"), {}).ok();
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    CHECK(sent);
    CHECK(atServer == "over tcp");
    CHECK(atClient == "echo over tcp");
}
