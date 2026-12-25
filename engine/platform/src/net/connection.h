// One encrypted connection: packet protection and replay window, acknowledgements, resending, the channels, fragments,
// congestion and pacing, MTU probing, keep-alive, timeout and close. It sees datagrams and a clock, never a socket.
#pragma once

#include <array>
#include <deque>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "fa/platform/net/transport.h"
#include "wire.h"

namespace fa::net {

struct ConnectionConfig {
    u64 timeoutUs = 10'000'000;
    u64 keepAliveUs = 1'000'000;
    std::size_t maxQueuedBytes = 8u << 20;
    u32 rekeyAfterPackets = 1u << 24;
};

// The events of a transport, with the bytes they hold: an empty message still takes the room of an Event.
struct EventQueue {
    std::deque<Event> events;
    std::size_t bytes = 0;
    static std::size_t cost(const Event& e) { return sizeof(Event) + e.data.size(); }
    void push(Event&& e) {
        bytes += cost(e);
        events.push_back(std::move(e));
    }
    bool pop(Event& out) {
        if (events.empty()) return false;
        out = std::move(events.front());
        events.pop_front();
        bytes -= cost(out);
        return true;
    }
};

class Connection {
public:
    // Gets every datagram to put on the wire.
    struct Sender {
        virtual void datagram(std::span<const u8> data) = 0;

    protected:
        ~Sender() = default;
    };

    Connection(PeerId peer, const crypto::Key& sendKey, const crypto::Key& receiveKey, const ConnectionConfig& config,
               u64 nowUs);
    ~Connection();
    Connection(const Connection&) = delete;
    Connection& operator=(const Connection&) = delete;

    // Whether this datagram is numbered just after the last authentic one, as the peer's next ones are. Cheap, and no
    // proof of anything: what is looked at while the budget for datagrams that are not authentic is used up.
    bool next_in_line(std::span<const u8> datagram) const;
    // A DATA datagram. False when it is not authentic, was seen before or is too old: nothing happened.
    bool receive(std::span<const u8> datagram, u64 nowUs, EventQueue& events, Sender& out);
    // The frames of one authentic datagram. False when they break the protocol (the connection is then dead).
    bool handle_frames(std::span<const u8> plaintext, u64 nowUs, EventQueue& events);
    // For how long datagrams that ask for an acknowledgement have gone out and none was acknowledged.
    u64 unanswered_for(u64 nowUs) const { return awaitingUs_ == 0 ? 0 : nowUs - awaitingUs_; }
    // Sends what is due: acknowledgements, messages, resends, probes, keep-alives, the close. Checks the timeout.
    void update(u64 nowUs, Sender& out);

    Result<void> send(std::span<const u8> data, const SendOptions& options, u64 nowUs);
    // Sends what is queued as reliable (for up to 2 s), then tells the peer.
    void close(std::string_view text, u64 nowUs);
    // Tells the peer now, once, without waiting for anything: the end of the transport, or a broken protocol.
    void abort(DisconnectReason code, std::string_view text, u64 nowUs, Sender& out);
    // Asks for a PING every 200 ms until the first datagram of the peer arrives (the client's confirmation).
    void confirm() { confirming_ = true; }

    // The signalling of a data channel: frames of their own, only for a peer whose handshake said it takes them
    // (wire::kFeatureDataChannel). Sent once; whoever signals repeats what is not answered. A few wait at most.
    void send_signal(std::vector<u8> signal);
    bool take_signal(std::vector<u8>& out);
    // The largest datagram to build while it may go by a data channel; 0: what MTU probing found.
    void limit_datagram(u16 bytes) { limit_ = bytes; }

    bool closing() const { return closing_; }
    bool dead() const { return dead_; }
    DisconnectReason reason() const { return reason_; }
    const std::string& reason_text() const { return reasonText_; }
    PeerStats stats(u64 nowUs) const;
    double pressure() const;
    u32 send_epoch() const { return sendEpoch_; }
    // What messages that are not delivered yet take: the bytes that arrived, plus a fixed charge per piece.
    std::size_t held_bytes() const { return heldReliableBytes_ + heldUnreliableBytes_; }

private:
    struct OutMessage {
        Delivery delivery{};
        u8 channel = 0;
        u8 priority = 1;
        u64 seq = 0;     // within its delivery and channel; the wire carries the low 32 bits
        u64 offset = 0;  // reliable bytes queued before it
        u64 queuedUs = 0;
        std::vector<u8> data;
        u16 fragments = 1;
        std::vector<bool> acked;
        u16 ackedCount = 0;
        bool done = false;  // left the queue's accounting
    };
    struct Pending {
        std::shared_ptr<OutMessage> message;
        u16 index = 0;
    };
    struct Sent {
        u64 counter = 0;
        u64 sentUs = 0;
        u32 bytes = 0;
        u32 epoch = 0;
        u16 probeMtu = 0;  // not 0: an MTU probe
        std::vector<Pending> reliable;
    };
    // A message that is not complete, or waits for its turn. Its pieces are kept as they arrive and joined at the end,
    // so memory and work follow the bytes received, never the number of fragments a peer claims.
    struct Assembly {
        std::map<u16, std::vector<u8>> pieces;  // by fragment index; one piece for a whole message
        u16 count = 1;
        std::size_t held = 0;  // what it adds to its held-bytes total
        bool complete() const { return pieces.size() == count; }
    };
    struct InStream {
        u64 next = 0;                     // reliable: every message below was delivered
        std::map<u64, Assembly> pending;  // partial, or complete and waiting for its turn
        std::set<u64> delivered;          // unordered: delivered above `next`
    };
    struct OutStream {
        u64 nextSeq = 0;
        std::map<u64, std::shared_ptr<OutMessage>> unacked;  // reliable
    };

    static bool is_reliable(Delivery d) { return d == Delivery::ReliableOrdered || d == Delivery::ReliableUnordered; }
    static std::size_t stream_of(u8 delivery, u8 channel) { return std::size_t(delivery) * kChannels + channel; }

    void die(DisconnectReason why, std::string text);
    void fail(const char* what);
    bool on_ack(const wire::Frame& f, u64 nowUs);
    bool on_message(const wire::Frame& f, EventQueue& events);
    static void add_piece(Assembly& a, u16 index, std::span<const u8> data, std::size_t& heldBytes);
    static std::vector<u8> join(Assembly& a, std::size_t& heldBytes);
    void make_room_for_unreliable(const std::pair<std::size_t, u64>& keep);
    void deliver(const wire::Frame& f, std::vector<u8>&& data, EventQueue& events);
    void rtt_sample(u64 sampleUs);
    void lost(Sent& packet, u64 nowUs);
    void detect_losses(u64 nowUs);
    u64 probe_timeout() const;
    void write_ack(std::vector<u8>& frames, u64 nowUs);
    u64 seal(const std::vector<u8>& frames, u64 nowUs, Sender& out, std::size_t padTo);
    void finish(OutMessage& m);
    bool window_blocks(const OutMessage& m) const;
    bool sent_and_received_close(u64 nowUs, Sender& out);

    PeerId peer_;
    ConnectionConfig config_;
    u64 startUs_;

    crypto::Key sendKey_, receiveKey_, previousReceiveKey_{};
    u32 sendEpoch_ = 0, receiveEpoch_ = 0;
    u64 sentInEpoch_ = 0;
    bool epochAcked_ = false;
    u64 receiveEpochStart_ = 0;

    u64 nextCounter_ = 0;
    u64 highest_ = 0;
    bool receivedAny_ = false;
    std::array<u64, 16> window_{};  // bit i of the whole array = counter highest_ - i was received
    u64 highestReceivedUs_ = 0;
    bool ackPending_ = false;
    u32 elicitingSinceAck_ = 0;

    std::deque<Sent> sent_;  // ack-eliciting datagrams not yet acknowledged, by counter
    u64 largestAcked_ = 0;
    bool anyAcked_ = false;
    u64 inFlight_ = 0;
    u64 lastElicitingUs_ = 0;
    u64 awaitingUs_ = 0;  // the first one sent since the last was acknowledged, or that moment; 0 = none
    u32 probeTimeouts_ = 0;
    bool sendProbe_ = false;
    u32 largeLosses_ = 0;  // round trips in a row that lost a datagram larger than the base
    u32 smallestLargeLost_ = 0;
    u64 largeLossUs_ = 0;

    std::array<OutStream, 4 * kChannels> outStreams_;
    std::array<InStream, 4 * kChannels> inStreams_;
    std::array<u64, kChannels> latestSequencedOut_{}, latestSequencedIn_{};
    // Two queues per priority, the reliable one first (update() says which goes first in a datagram).
    std::array<std::deque<Pending>, 2 * kPriorities> queues_;
    std::deque<Pending>& queue_of(const OutMessage& m) {
        return queues_[std::size_t(m.priority) * 2 + (is_reliable(m.delivery) ? 0 : 1)];
    }
    u64 reliableOffset_ = 0;
    bool reliableFirst_ = false;
    std::size_t queuedBytes_ = 0;
    std::size_t queuedCharge_ = 0;  // the same, each message counting at least a minimum: what the bound limits
    std::size_t heldReliableBytes_ = 0;
    std::map<std::pair<std::size_t, u64>, Assembly> unreliableParts_;
    std::size_t heldUnreliableBytes_ = 0;

    double srttUs_ = 100'000, rttVarUs_ = 50'000, latestRttUs_ = 100'000, jitterUs_ = 0;
    bool haveRtt_ = false;
    double cwnd_ = 12'000, ssthresh_ = 1e12, tokens_ = 24'000;
    u64 recoveryStartUs_ = 0;
    bool anyRecovery_ = false;
    u64 pacedUs_;

    u16 mtu_ = u16(wire::kBaseMtu);
    u8 probeStep_ = 0;
    u8 probeTries_ = 0;
    bool probeOut_ = false;

    u64 lastReceivedUs_, lastSentUs_;
    bool confirming_ = false;
    bool heard_ = false;

    bool closing_ = false, dead_ = false, abortDue_ = false, replyClose_ = false;
    u64 closeDeadlineUs_ = 0, nextCloseUs_ = 0;
    u8 closeSends_ = 0;
    std::string closeText_;
    DisconnectReason reason_ = DisconnectReason::Local;
    std::string reasonText_;

    PeerStats counters_;
    std::vector<u8> scratch_, plain_;
    std::deque<std::vector<u8>> signalsIn_, signalsOut_;
    u16 limit_ = 0;
};

}  // namespace fa::net
