// DTLS 1.2 (RFC 6347) as a WebRTC end needs it, both sides: ECDHE_ECDSA with ChaCha20-Poly1305 or AES-128-GCM, X25519 or
// P-256, the extended master secret, a certificate from each side that is checked against the fingerprint the signalling
// announced, a HelloVerifyRequest cookie before anything is kept, retransmission of flights, a replay window and
// reassembly of handshake fragments with a cap. No renegotiation, no resumption, no session tickets, no compression.
//
// A session is a state machine over datagrams: it opens no socket and reads no clock.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "dtls_wire.h"
#include "fa/core/detail/aes_gcm.h"
#include "fa/core/detail/p256.h"

namespace fa::net::rtc {

using Fingerprint = std::array<std::uint8_t, 32>;  // SHA-256 of a certificate (DER)

// A self-signed P-256 certificate made for this process, held in memory only.
struct DtlsIdentity {
    Bytes certificate;
    crypto::detail::P256Scalar key{};
    Fingerprint fingerprint{};
};
Result<std::shared_ptr<const DtlsIdentity>> make_dtls_identity();

inline constexpr std::size_t kDtlsDatagram = 1200;             // what a flight is packed into
inline constexpr std::size_t kDtlsMaxMessage = 8192;           // a reassembled handshake message
inline constexpr std::size_t kDtlsMessageSlots = 8;            // messages ahead of the next one that are kept
inline constexpr int kDtlsFlightSends = 8;                     // a flight and its retransmissions
inline constexpr std::size_t kDtlsDataOverhead = 13 + 8 + 16;  // record header, explicit nonce (GCM), tag

class DtlsSession {
public:
    DtlsSession(bool server, std::shared_ptr<const DtlsIdentity> identity, const Fingerprint& peer);
    ~DtlsSession();
    DtlsSession(const DtlsSession&) = delete;
    DtlsSession& operator=(const DtlsSession&) = delete;

    // The client's first flight and the retransmissions of either side.
    void update(std::uint64_t nowUs, std::vector<Bytes>& out);
    // One datagram from the peer: answers in `out`, application data in `data`. True when a record of it proved to be
    // the peer's (it opened with the keys); before the keys exist nothing does.
    bool input(ByteView datagram, std::uint64_t nowUs, std::vector<Bytes>& out, std::vector<Bytes>& data);
    // Whether its first record is numbered as the peer's next ones are. Cheap, and no proof of anything.
    bool next_in_line(ByteView datagram) const;
    // Application data as one record. False when not connected.
    bool send(ByteView data, std::vector<Bytes>& out);
    void close(std::vector<Bytes>& out);  // close_notify

    bool connected() const { return state_ == State::Connected; }
    bool failed() const { return state_ == State::Failed || state_ == State::Closed; }
    const std::string& error() const { return error_; }
    std::uint16_t cipher_suite() const { return suite_; }

    // For the tests: offer only this suite or group (client), 0 = all.
    void offer_only(std::uint16_t suite, std::uint16_t group) {
        onlySuite_ = suite;
        onlyGroup_ = group;
    }

private:
    enum class State : std::uint8_t { Handshake, Connected, Failed, Closed };
    struct FlightItem {
        std::uint8_t type;
        std::uint16_t epoch;
        Bytes payload;
    };
    struct Slot {
        bool used = false;
        std::uint8_t type = 0;
        std::uint16_t sequence = 0;
        std::uint32_t length = 0;
        Bytes data;
    };
    struct Keys {
        std::array<std::uint8_t, 32> key{};
        std::array<std::uint8_t, 12> iv{};
        std::unique_ptr<crypto::detail::Aes128Gcm> gcm;
    };

    void record(std::uint8_t type, std::uint16_t epoch, ByteView payload, Bytes& datagram);
    void send_flight(std::uint64_t nowUs, std::vector<Bytes>& out);
    void add_message(std::uint8_t type, ByteView body);  // to the flight and the transcript
    void fail(int alert, std::string why, std::vector<Bytes>& out);
    bool decrypt(const DtlsRecord& r, Bytes& plain);
    void handshake_record(ByteView fragment, std::uint16_t epoch, std::uint64_t recordSequence, std::uint64_t nowUs,
                          std::vector<Bytes>& out);
    // Adds a fragment to the message of a slot, which takes its shape from a fragment at offset 0; true once whole.
    static bool gather(Slot& slot, const DtlsFragment& f);
    void drain(std::uint64_t nowUs, std::vector<Bytes>& out);
    void message(const Slot& m, std::uint64_t nowUs, std::vector<Bytes>& out);
    void client_hello();
    void on_client_hello(const Slot& m, std::uint64_t nowUs, std::vector<Bytes>& out);
    void on_server_flight_done(std::uint64_t nowUs, std::vector<Bytes>& out);
    void derive_keys(ByteView sharedSecret);
    Bytes finished_data(const char* label) const;
    bool verify_peer_signature(ByteView signedData, ByteView signature) const;
    Bytes sign(ByteView signedData) const;
    Bytes certificate_message() const;

    bool server_;
    std::shared_ptr<const DtlsIdentity> identity_;
    Fingerprint peerFingerprint_;
    State state_ = State::Handshake;
    std::string error_;
    std::uint8_t expect_;
    std::uint16_t suite_ = 0, group_ = 0, onlySuite_ = 0, onlyGroup_ = 0;
    std::array<std::uint8_t, 32> clientRandom_{}, serverRandom_{}, cookieSecret_{}, ephemeral_{};
    Bytes cookie_, peerPoint_, peerKey_, transcript_;
    std::array<std::uint8_t, 48> master_{};
    Keys readKeys_, writeKeys_;
    bool keys_ = false;
    bool certificateRequested_ = false;

    std::vector<FlightItem> flight_;
    int flightSends_ = 0;
    std::uint64_t retransmitAtUs_ = 0;
    std::uint64_t resentUs_ = 0;
    bool timer_ = false;
    bool started_ = false;

    std::array<Slot, kDtlsMessageSlots> slots_{};
    Slot hello_;  // a server: the ClientHello being put together, until its cookie is checked
    std::uint16_t nextReceive_ = 0, nextSend_ = 0;
    std::array<std::uint64_t, 2> sendSequence_{};   // per epoch
    std::uint64_t replayTop_ = 0, replayMask_ = 0;  // epoch 1
};

}  // namespace fa::net::rtc
