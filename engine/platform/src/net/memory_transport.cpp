#include <algorithm>
#include <chrono>
#include <deque>

#include "fa/platform/net/transport.h"

namespace fa::net {

const char* reason_name(DisconnectReason reason) {
    switch (reason) {
        case DisconnectReason::Local: return "local";
        case DisconnectReason::Remote: return "remote";
        case DisconnectReason::Timeout: return "timeout";
        case DisconnectReason::VersionMismatch: return "versionMismatch";
        case DisconnectReason::BadServer: return "badServer";
        case DisconnectReason::ServerFull: return "serverFull";
        case DisconnectReason::ProtocolError: return "protocolError";
        case DisconnectReason::Failed: return "failed";
    }
    return "failed";
}

u64 clock_us() {
    return u64(
        std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now().time_since_epoch())
            .count());
}

namespace {

// What waits for an end to take it.
constexpr std::size_t kMaxQueuedBytes = 8u << 20;

struct Box {
    std::deque<Event> incoming;  // sent by the other end, not yet seen by an update()
    std::size_t bytes = 0;
};

struct Link {
    Box box[2];
    bool open = true;
};

class MemoryTransport final : public Transport {
public:
    MemoryTransport(std::shared_ptr<Link> link, int side) : link_(std::move(link)), side_(side) {
        Event connected;
        connected.type = Event::Type::Connected;
        connected.peer = 1;
        events_.push_back(std::move(connected));
    }
    ~MemoryTransport() override { close("closed"); }

    std::string_view kind() const override { return "memory"; }

    void update(u64 nowUs) override {
        if (startUs_ == 0) startUs_ = nowUs;
        nowUs_ = nowUs;
        Box& box = link_->box[side_];
        for (Event& e : box.incoming) {
            if (e.type == Event::Type::Disconnected) connected_ = false;
            if (e.type == Event::Type::Message) {
                stats_.bytesReceived += e.data.size();
                ++stats_.packetsReceived;
            }
            events_.push_back(std::move(e));
        }
        box.incoming.clear();
        box.bytes = 0;
    }

    bool poll(Event& out) override {
        if (events_.empty()) return false;
        out = std::move(events_.front());
        events_.pop_front();
        return true;
    }

    Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options) override {
        if (!connected_ || !link_->open || peer != 1)
            return make_error("net: no connected peer " + std::to_string(peer));
        if (data.size() > kMaxMessageBytes)
            return make_error("net: a message of " + std::to_string(data.size()) + " bytes", "The limit is 1 MiB.");
        if (options.channel >= kChannels || options.priority >= kPriorities)
            return make_error("net: channel is 0..7 and priority 0..3");
        Box& box = link_->box[1 - side_];
        const std::size_t cost = sizeof(Event) + data.size();  // empty messages fill the queue too
        if (box.bytes + cost > kMaxQueuedBytes)
            return make_error("net: the send queue is full", "The peer takes nothing: see pressure().");
        Event e;
        e.type = Event::Type::Message;
        e.peer = 1;
        e.delivery = options.delivery;
        e.channel = options.channel;
        e.data.assign(data.begin(), data.end());
        box.bytes += cost;
        box.incoming.push_back(std::move(e));
        stats_.bytesSent += data.size();
        ++stats_.packetsSent;
        return {};
    }

    void disconnect(PeerId peer, std::string_view text) override {
        if (peer != 1 || !connected_ || !link_->open) return;
        connected_ = false;
        link_->open = false;
        Event e;
        e.type = Event::Type::Disconnected;
        e.peer = 1;
        e.reason = DisconnectReason::Remote;
        e.text = std::string(text);
        link_->box[1 - side_].incoming.push_back(e);
        e.reason = DisconnectReason::Local;
        events_.push_back(std::move(e));
    }

    void close(std::string_view text) override { disconnect(1, text); }

    std::vector<PeerId> peers() const override {
        return connected_ && link_->open ? std::vector<PeerId>{1} : std::vector<PeerId>{};
    }

    std::optional<PeerStats> stats(PeerId peer) const override {
        if (peer != 1 || !connected_ || !link_->open) return std::nullopt;
        PeerStats s = stats_;
        s.address = "memory";
        s.queuedBytes = link_->box[1 - side_].bytes;
        s.connectedSeconds = double(nowUs_ - startUs_) / 1e6;
        return s;
    }

    double pressure(PeerId peer) const override {
        return peer == 1 ? std::min(1.0, double(link_->box[1 - side_].bytes) / double(kMaxQueuedBytes)) : 0.0;
    }

private:
    std::shared_ptr<Link> link_;
    int side_;
    bool connected_ = true;
    std::deque<Event> events_;
    PeerStats stats_;
    u64 startUs_ = 0;
    u64 nowUs_ = 0;
};

}  // namespace

std::pair<std::unique_ptr<Transport>, std::unique_ptr<Transport>> make_memory_pair() {
    auto link = std::make_shared<Link>();
    return {std::make_unique<MemoryTransport>(link, 0), std::make_unique<MemoryTransport>(link, 1)};
}

}  // namespace fa::net
