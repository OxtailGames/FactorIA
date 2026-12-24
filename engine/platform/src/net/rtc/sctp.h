// SCTP (RFC 9260) as a WebRTC data channel uses it over DTLS (RFC 8261, RFC 8831), with partial reliability (RFC 3758):
// one association, one stream, unordered messages that are never sent again. An INIT is answered with a signed cookie and
// keeps nothing. What the congestion window of the RFC does not admit is dropped, not queued: the transport above has its
// own reliability and pacing. I-DATA is not offered and stream resets are refused.
//
// A state machine over packets: it opens no socket and reads no clock.
#pragma once

#include <array>
#include <cstdint>
#include <deque>
#include <optional>
#include <vector>

#include "stun.h"  // ByteView, Bytes

namespace fa::net::rtc {

inline constexpr std::uint16_t kSctpPort = 5000;
inline constexpr std::size_t kSctpHeader = 12;
inline constexpr std::size_t kSctpDataOverhead = kSctpHeader + 16;  // common header and DATA chunk header
inline constexpr std::size_t kSctpMtu = 1200;
// A packet with a message and an acknowledgement: with the headers of DTLS (37), UDP and IPv6 (48) it fits in 1280.
inline constexpr std::size_t kSctpPacketBytes = 1195;
inline constexpr std::size_t kSctpMaxMessage = 2048;  // a reassembled message (kMaxDatagramBytes of the transport)
inline constexpr std::size_t kSctpFragments = 32;     // chunks of fragmented messages kept
inline constexpr std::uint32_t kSctpWindow = 1024;    // TSNs ahead of the cumulative one that are tracked
inline constexpr int kSctpSetupSends = 16;            // INIT or COOKIE ECHO and their repeats (about 18 s)

struct SctpChunk {
    std::uint8_t type = 0;
    std::uint8_t flags = 0;
    ByteView value;
};

struct SctpPacket {
    std::uint16_t sourcePort = 0, destinationPort = 0;
    std::uint32_t tag = 0;
    ByteView chunks;
};

std::uint32_t crc32c(ByteView data);
// std::nullopt-like: false when the packet is too short or its checksum is wrong.
bool parse_sctp_packet(ByteView bytes, SctpPacket& out);
// The next chunk of `rest`, which then starts after it. False at the end or at a malformed one.
bool next_sctp_chunk(ByteView& rest, SctpChunk& out);

class SctpAssociation {
public:
    // `initiate` sends the INIT (the DTLS client's side); the other side waits for one.
    // `firstTsn`: the number of the first message, random when not given (tests start next to the wrap).
    explicit SctpAssociation(bool initiate, std::optional<std::uint32_t> firstTsn = std::nullopt);

    void update(std::uint64_t nowUs, std::vector<Bytes>& out);
    void input(ByteView packet, std::uint64_t nowUs, std::vector<Bytes>& out, std::vector<Bytes>& messages);
    // One message, sent once. False when there is no association or the window is full (the message is dropped).
    bool send(ByteView message, std::uint64_t nowUs, std::vector<Bytes>& out);
    void abort(std::vector<Bytes>& out);

    bool established() const { return state_ == State::Established; }
    bool closed() const { return state_ == State::Closed; }

private:
    enum class State : std::uint8_t { Closed, Listen, CookieWait, CookieEchoed, Established };
    struct Sent {
        std::uint32_t tsn;
        std::uint32_t bytes;
        std::uint64_t sentUs;
        int reports = 0;
        bool acked = false;
        bool gone = false;  // acknowledged or given up
    };
    struct Fragment {
        std::uint32_t tsn;
        std::uint8_t flags;
        Bytes data;
    };

    Bytes packet(std::uint32_t tag) const;
    static void chunk(Bytes& packet, std::uint8_t type, std::uint8_t flags, ByteView value);
    static void seal(Bytes& packet);
    void send_chunk(std::uint8_t type, std::uint8_t flags, ByteView value, std::vector<Bytes>& out) const;
    Bytes init_body() const;
    void on_init(const SctpChunk& c, std::vector<Bytes>& out);
    void on_init_ack(const SctpChunk& c, std::uint64_t nowUs, std::vector<Bytes>& out);
    void on_cookie_echo(const SctpChunk& c, std::uint32_t tag, std::vector<Bytes>& out);
    void on_data(const SctpChunk& c, std::vector<Bytes>& messages);
    void on_sack(const SctpChunk& c, std::uint64_t nowUs);
    void on_forward(std::uint32_t tsn);
    void advance_cumulative();
    void reassemble(std::vector<Bytes>& messages);
    Bytes sack_chunk();
    void give_up(std::uint64_t nowUs, std::vector<Bytes>& out);
    void established_now();

    State state_;
    std::uint32_t localTag_ = 0, peerTag_ = 0;
    std::uint32_t nextTsn_ = 0, peerCumulative_ = 0, peerWindow_ = 0;
    std::array<std::uint8_t, 32> secret_{};
    Bytes cookie_;  // of the INIT ACK, until it is acknowledged
    std::uint64_t retryAtUs_ = 0;
    int retries_ = 0;
    // What arrived above the cumulative TSN: bit (tsn % kSctpWindow).
    std::array<bool, kSctpWindow> seen_{};
    std::uint32_t highest_ = 0;
    int unacked_ = 0;
    bool sackNow_ = false;
    std::uint64_t sackAtUs_ = 0;
    std::vector<Fragment> fragments_;
    // Sending.
    std::deque<Sent> outstanding_;
    std::uint32_t flight_ = 0;
    std::uint32_t cwnd_ = 4 * kSctpMtu, ssthresh_ = 1u << 20;
    std::uint64_t srttUs_ = 0;
    std::uint32_t lastCumulative_ = 0;
    std::uint32_t forwarded_ = 0;  // the highest TSN a FORWARD-TSN gave up
    std::uint64_t forwardAtUs_ = 0;
    bool forwardPending_ = false;
};

}  // namespace fa::net::rtc
