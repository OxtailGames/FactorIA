// ICE (RFC 8445) for one peer: the checks, the answers to the peer's checks, peer-reflexive candidates and consent
// (RFC 7675). One component, one candidate pair in use.
//
// WHAT IT NEVER DOES: it sends nothing before it exists, and it is only made from signalling that came over the
// authenticated session. It checks at most kIceRemoteCandidates addresses, a bounded number of times each, so a host
// cannot be used to flood a third party. A datagram that is not an authenticated check or an answer to one of its own
// changes nothing and gets no answer.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "stun.h"

namespace fa::net::rtc {

inline constexpr std::size_t kIceRemoteCandidates = 8;
inline constexpr int kIceCheckSends = 7;                           // one check and its retransmissions
inline constexpr std::uint64_t kIceConsentTimeoutUs = 30'000'000;  // RFC 7675
inline constexpr std::uint64_t kIceConsentIntervalUs = 4'000'000;

struct IceCredentials {
    std::string ufrag;
    std::string password;
};

struct Outgoing {
    Address to;
    Bytes bytes;
};

// Whether ICE may send checks to this address: not the unspecified address, not multicast or broadcast, a port.
bool ice_usable(const Address& address);

class IceAgent {
public:
    IceAgent(bool controlling, IceCredentials local, IceCredentials remote, std::uint64_t tieBreaker);

    // A candidate of the peer's signalling. Ignored when unusable, known, or over kIceRemoteCandidates - 1.
    void add_remote(const Address& address);
    // A STUN datagram. True when it was one of this session's (by its user name or its transaction).
    bool input(const Address& from, ByteView datagram, std::uint64_t nowUs, std::vector<Outgoing>& out);
    void update(std::uint64_t nowUs, std::vector<Outgoing>& out);

    // A pair works and was nominated; selected() is where to send.
    bool connected() const { return selected_.valid(); }
    const Address& selected() const { return selected_; }
    // Consent ran out, or no check was answered and nothing is left to try.
    bool failed() const { return failed_; }
    // Whether datagrams of `from` belong to this peer: an address a check was authenticated from or answered at.
    bool knows(const Address& from) const;
    const IceCredentials& local() const { return local_; }

private:
    struct Pair {
        Address address;
        bool authentic = false;  // the peer's own check came from it
        bool valid = false;      // our check was answered
        int sends = 0;
        std::uint64_t nextUs = 0;
        StunTransaction transaction{};
        bool waiting = false;
    };
    Pair* find(const Address& address);
    void send_check(Pair& pair, std::uint64_t nowUs, std::vector<Outgoing>& out);

    bool controlling_;
    IceCredentials local_, remote_;
    std::uint64_t tieBreaker_;
    std::vector<Pair> pairs_;
    Address selected_;
    std::uint64_t consentUs_ = 0;  // the last answer from the selected address
    std::uint64_t pacedUs_ = 0;
    std::uint64_t startUs_ = 0;
    bool failed_ = false;
};

}  // namespace fa::net::rtc
