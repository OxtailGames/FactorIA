// One peer's WebRTC path: an unordered data channel without retransmission beside the connection that carries its
// signalling. Each message of the channel is one datagram of our protocol, which runs on it unchanged.
//
// Natively it is ICE, DTLS and SCTP of this folder over UDP datagrams the owner moves (path.cpp); on the web it is the
// browser's RTCPeerConnection (path_web.cpp). Both speak signal.h. Use it from the thread of the transport.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "stun.h"  // ByteView, Bytes, Address

namespace fa::net::rtc {

// The largest datagram of our protocol the channel takes: with the headers of SCTP, DTLS, UDP and IPv6 it stays under
// 1280 bytes, and a browser sends it in one piece.
inline constexpr std::size_t kPathDatagram = 1150;
inline constexpr std::uint64_t kPathOpenUs = 5'000'000;  // a channel not open by then is given up
// ... counting at most this much per update: a loop that stands still for a scene's load does not use the time up.
inline constexpr std::uint64_t kPathOpenStepUs = 100'000;
inline constexpr std::uint64_t kPathFreshUs = 3'000'000;    // heard this recently: datagrams go by the channel
inline constexpr std::uint64_t kPathSilentUs = 10'000'000;  // nothing for this long: the path is given up

// Natively: the names of STUN servers looked up so far, shared by the paths of one owner (one lookup each, on a thread
// of its own, however many peers).
struct StunLookups {
    struct Lookup {
        std::mutex mutex;
        std::vector<Address> addresses;
        bool done = false;
    };
    std::map<std::string, std::shared_ptr<Lookup>> byServer;
};

struct PathOptions {
    bool offerer = false;                 // makes the offer (a browser does, when one end is native)
    bool server = false;                  // natively: the DTLS role it answers with is the server's
    std::vector<std::string> iceServers;  // "stun:host:port", none by default
    StunLookups* lookups = nullptr;       // natively: null = this path looks the names up itself
    // Natively: where the peer can reach the owner's UDP sockets, and how to send from them.
    std::vector<Address> hostCandidates;
    std::function<void(const Address& to, ByteView datagram)> sendUdp;
};

// What a UDP datagram was to a path.
enum class UdpInput : std::uint8_t {
    NotMine,
    Mine,  // the peer's, or a STUN message that knows the names of this path's session
    Junk,  // DTLS from the peer's address that nothing shows to be the peer's
};

class PeerPath {
public:
    virtual ~PeerPath() = default;

    // A signal of the peer, and the next one for it (again while it is not answered).
    virtual void signal(ByteView bytes, std::uint64_t nowUs) = 0;
    virtual bool next_signal(Bytes& out) = 0;
    // Natively: a UDP datagram that may be this path's (STUN or DTLS).
    virtual UdpInput input_udp(const Address& from, ByteView datagram, std::uint64_t nowUs) {
        (void)from;
        (void)datagram;
        (void)nowUs;
        return UdpInput::NotMine;
    }
    // Whether it is STUN, or DTLS numbered as the peer's next records are: what is looked at while the budget for junk
    // is used up.
    virtual bool likely_udp(ByteView datagram) const {
        (void)datagram;
        return false;
    }
    virtual void update(std::uint64_t nowUs) = 0;
    // True when the channel took the datagram (or dropped it because it is full); false: send it the ordinary way.
    virtual bool send(ByteView datagram, std::uint64_t nowUs) = 0;
    // A datagram on the channel whenever it is open, heard from lately or not.
    virtual void probe(ByteView datagram, std::uint64_t nowUs) = 0;
    // The next datagram that came by the channel.
    virtual bool receive(Bytes& out) = 0;

    virtual bool open() const = 0;
    // Open and heard from lately: what send() takes a datagram on.
    virtual bool usable(std::uint64_t nowUs) const = 0;
    // Given up: the owner drops the path and the connection goes on without it.
    virtual bool failed() const = 0;
};

// nullptr when this platform or browser has no WebRTC, or the system gave no random bytes.
std::unique_ptr<PeerPath> make_peer_path(PathOptions options);

}  // namespace fa::net::rtc
