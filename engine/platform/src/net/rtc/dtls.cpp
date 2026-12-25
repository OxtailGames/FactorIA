// DTLS 1.2 (dtls.h).
#include "dtls.h"

#include <algorithm>
#include <cstring>

#include "fa/core/crypto.h"
#include "fa/core/pubkey.h"

namespace fa::net::rtc {

namespace {

namespace ec = crypto::detail;

constexpr std::uint64_t kFirstRetransmitUs = 400'000;
constexpr std::uint64_t kMaxRetransmitUs = 3'200'000;

constexpr int kAlertCloseNotify = 0, kAlertUnexpected = 10, kAlertHandshakeFailure = 40, kAlertBadCertificate = 42,
              kAlertIllegalParameter = 47, kAlertDecode = 50, kAlertDecrypt = 51, kAlertVersion = 70,
              kAlertInternal = 80;

// The pseudo-random function of TLS 1.2 with SHA-256 (RFC 5246, section 5).
Bytes prf(ByteView secret, const char* label, ByteView seed, std::size_t length) {
    Bytes labelSeed;
    for (const char* c = label; *c; ++c) labelSeed.push_back(static_cast<std::uint8_t>(*c));
    labelSeed.insert(labelSeed.end(), seed.begin(), seed.end());
    Bytes out;
    crypto::Digest a = crypto::hmac_sha256(secret, labelSeed);
    while (out.size() < length) {
        Bytes input(a.begin(), a.end());
        input.insert(input.end(), labelSeed.begin(), labelSeed.end());
        const crypto::Digest block = crypto::hmac_sha256(secret, input);
        out.insert(out.end(), block.begin(), block.end());
        a = crypto::hmac_sha256(secret, a);
    }
    out.resize(length);
    return out;
}

// ---- DER, as far as a certificate needs it ----------------------------------------------------------------------------

Bytes der(std::uint8_t tag, ByteView content) {
    DtlsWriter w;
    w.u8_(tag);
    if (content.size() < 128) {
        w.u8_(static_cast<std::uint32_t>(content.size()));
    } else if (content.size() < 256) {
        w.u8_(0x81);
        w.u8_(static_cast<std::uint32_t>(content.size()));
    } else {
        w.u8_(0x82);
        w.u16_(static_cast<std::uint32_t>(content.size()));
    }
    w.bytes(content);
    return w.out;
}

Bytes joined(std::initializer_list<ByteView> parts) {
    Bytes out;
    for (const ByteView p : parts) out.insert(out.end(), p.begin(), p.end());
    return out;
}

Bytes der_integer(ByteView big) {
    std::size_t start = 0;
    while (start + 1 < big.size() && big[start] == 0) ++start;
    Bytes value;
    if (big[start] >= 0x80) value.push_back(0);
    value.insert(value.end(), big.begin() + static_cast<std::ptrdiff_t>(start), big.end());
    return der(0x02, value);
}

Bytes der_signature(const ec::P256Signature& s) {
    const Bytes r = der_integer(ByteView(s).first(32)), t = der_integer(ByteView(s).last(32));
    return der(0x30, joined({r, t}));
}

// A private key for one handshake: any 32 bytes for X25519, a number below the order of the curve for P-256.
Result<void> new_ephemeral(std::uint16_t group, std::array<std::uint8_t, 32>& out) {
    if (group == kGroupX25519) return crypto::random_bytes(out);
    const auto scalar = ec::p256_random_scalar();
    if (!scalar) return scalar.error();
    out = *scalar;
    return {};
}

}  // namespace

Result<std::shared_ptr<const DtlsIdentity>> make_dtls_identity() {
    auto identity = std::make_shared<DtlsIdentity>();
    const auto key = ec::p256_random_scalar();
    if (!key) return key.error();
    identity->key = *key;
    const auto point = ec::p256_public_key(*key);
    if (!point) return point.error();
    std::array<std::uint8_t, 8> serial{};
    if (auto r = crypto::random_bytes(serial); !r) return r.error();
    serial[0] = static_cast<std::uint8_t>((serial[0] & 0x3F) | 0x40);

    static constexpr std::uint8_t kVersion[] = {0xA0, 0x03, 0x02, 0x01, 0x02};  // [0] v3
    static constexpr std::uint8_t kEcdsaSha256[] = {0x30, 0x0A, 0x06, 0x08, 0x2A, 0x86,
                                                    0x48, 0xCE, 0x3D, 0x04, 0x03, 0x02};
    // Name: one commonName "WebRTC". Validity: fixed, since the other end checks the fingerprint and not the dates.
    static constexpr std::uint8_t kName[] = {0x30, 0x11, 0x31, 0x0F, 0x30, 0x0D, 0x06, 0x03, 0x55, 0x04,
                                             0x03, 0x0C, 0x06, 'W',  'e',  'b',  'R',  'T',  'C'};
    static constexpr std::uint8_t kValidity[] = {0x30, 0x1E, 0x17, 0x0D, '2', '5', '0',  '1',  '0', '1', '0',
                                                 '0',  '0',  '0',  '0',  '0', 'Z', 0x17, 0x0D, '4', '9', '1',
                                                 '2',  '3',  '1',  '2',  '3', '5', '9',  '5',  '9', 'Z'};
    static constexpr std::uint8_t kSpkiHead[] = {0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48,
                                                 0xCE, 0x3D, 0x02, 0x01, 0x06, 0x08, 0x2A, 0x86, 0x48,
                                                 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00};
    const Bytes serialDer = der_integer(serial);
    const Bytes tbs =
        der(0x30, joined({kVersion, serialDer, kEcdsaSha256, kName, kValidity, kName, kSpkiHead, *point}));
    const auto signature = ec::p256_sign_digest(*key, crypto::sha256(tbs));
    if (!signature) return signature.error();
    Bytes bits{0};  // no unused bits
    const Bytes value = der_signature(*signature);
    bits.insert(bits.end(), value.begin(), value.end());
    const Bytes bitString = der(0x03, bits);
    identity->certificate = der(0x30, joined({tbs, kEcdsaSha256, bitString}));
    identity->fingerprint = crypto::sha256(identity->certificate);
    return std::shared_ptr<const DtlsIdentity>(std::move(identity));
}

// ---- The session ------------------------------------------------------------------------------------------------------

DtlsSession::DtlsSession(bool server, std::shared_ptr<const DtlsIdentity> identity, const Fingerprint& peer)
    : server_(server), identity_(std::move(identity)), peerFingerprint_(peer),
      expect_(server ? kHsClientHello : kHsServerHello) {
    if (!crypto::random_bytes(cookieSecret_) || !crypto::random_bytes(server ? serverRandom_ : clientRandom_)) {
        state_ = State::Failed;
        error_ = "the system gave no random bytes";
    }
}

DtlsSession::~DtlsSession() {
    crypto::secure_zero(master_);
    crypto::secure_zero(ephemeral_);
    crypto::secure_zero(readKeys_.key);
    crypto::secure_zero(writeKeys_.key);
}

void DtlsSession::record(std::uint8_t type, std::uint16_t epoch, ByteView payload, Bytes& datagram) {
    const std::uint64_t sequence = sendSequence_[epoch]++;
    if (epoch == 0) {
        write_dtls_record(datagram, type, epoch, sequence, payload);
        return;
    }
    std::array<std::uint8_t, 8> number{};
    number[1] = static_cast<std::uint8_t>(epoch);
    for (std::size_t i = 0; i < 6; ++i) number[2 + i] = static_cast<std::uint8_t>(sequence >> (40 - 8 * i));
    std::array<std::uint8_t, 13> aad{};
    std::copy(number.begin(), number.end(), aad.begin());
    aad[8] = type;
    aad[9] = 0xfe;
    aad[10] = 0xfd;
    aad[11] = static_cast<std::uint8_t>(payload.size() >> 8);
    aad[12] = static_cast<std::uint8_t>(payload.size());
    Bytes sealed;
    if (suite_ == kCipherAes128Gcm) {
        std::array<std::uint8_t, 12> nonce{};
        std::copy_n(writeKeys_.iv.begin(), 4, nonce.begin());
        std::copy(number.begin(), number.end(), nonce.begin() + 4);
        sealed.resize(8 + payload.size() + 16);
        std::copy(number.begin(), number.end(), sealed.begin());
        writeKeys_.gcm->seal(nonce, aad, payload, sealed.data() + 8);
    } else {
        crypto::Nonce nonce = writeKeys_.iv;
        for (std::size_t i = 0; i < 8; ++i) nonce[4 + i] ^= number[i];
        auto made = crypto::aead_seal(writeKeys_.key, nonce, aad, payload);
        if (!made) return;
        sealed = std::move(*made);
    }
    write_dtls_record(datagram, type, epoch, sequence, sealed);
}

bool DtlsSession::decrypt(const DtlsRecord& r, Bytes& plain) {
    const bool gcm = suite_ == kCipherAes128Gcm;
    const std::size_t overhead = gcm ? 24 : 16;
    if (!keys_ || r.fragment.size() < overhead) return false;
    std::array<std::uint8_t, 8> number{};
    number[1] = static_cast<std::uint8_t>(r.epoch);
    for (std::size_t i = 0; i < 6; ++i) number[2 + i] = static_cast<std::uint8_t>(r.sequence >> (40 - 8 * i));
    std::array<std::uint8_t, 13> aad{};
    std::copy(number.begin(), number.end(), aad.begin());
    aad[8] = r.type;
    aad[9] = static_cast<std::uint8_t>(r.version >> 8);
    aad[10] = static_cast<std::uint8_t>(r.version);
    const std::size_t length = r.fragment.size() - overhead;
    aad[11] = static_cast<std::uint8_t>(length >> 8);
    aad[12] = static_cast<std::uint8_t>(length);
    if (gcm) {
        std::array<std::uint8_t, 12> nonce{};
        std::copy_n(readKeys_.iv.begin(), 4, nonce.begin());
        std::copy_n(r.fragment.begin(), 8, nonce.begin() + 4);
        plain.resize(length);
        return readKeys_.gcm->open(nonce, aad, r.fragment.subspan(8), plain.data());
    }
    crypto::Nonce nonce = readKeys_.iv;
    for (std::size_t i = 0; i < 8; ++i) nonce[4 + i] ^= number[i];
    auto opened = crypto::aead_open(readKeys_.key, nonce, aad, r.fragment);
    if (!opened) return false;
    plain = std::move(*opened);
    return true;
}

void DtlsSession::send_flight(std::uint64_t nowUs, std::vector<Bytes>& out) {
    Bytes datagram;
    for (const FlightItem& item : flight_) {
        if (!datagram.empty() && datagram.size() + item.payload.size() + kDtlsDataOverhead > kDtlsDatagram) {
            out.push_back(std::move(datagram));
            datagram.clear();
        }
        record(item.type, item.epoch, item.payload, datagram);
    }
    if (!datagram.empty()) out.push_back(std::move(datagram));
    ++flightSends_;
    resentUs_ = nowUs;
    const int doublings = std::min(flightSends_ - 1, 3);
    retransmitAtUs_ = nowUs + std::min(kFirstRetransmitUs << doublings, kMaxRetransmitUs);
}

void DtlsSession::add_message(std::uint8_t type, ByteView body) {
    Bytes whole = dtls_handshake_message(type, nextSend_++, body);
    transcript_.insert(transcript_.end(), whole.begin(), whole.end());
    flight_.push_back({kDtlsHandshake, static_cast<std::uint16_t>(type == kHsFinished ? 1 : 0), std::move(whole)});
}

void DtlsSession::fail(int alert, std::string why, std::vector<Bytes>& out) {
    if (failed()) return;
    const std::uint8_t body[2] = {static_cast<std::uint8_t>(alert == kAlertCloseNotify ? 1 : 2),
                                  static_cast<std::uint8_t>(alert)};
    Bytes datagram;
    record(kDtlsAlert, static_cast<std::uint16_t>(state_ == State::Connected ? 1 : 0), body, datagram);
    out.push_back(std::move(datagram));
    state_ = State::Failed;
    timer_ = false;
    error_ = std::move(why);
}

void DtlsSession::close(std::vector<Bytes>& out) {
    if (state_ != State::Connected) {
        state_ = State::Closed;
        return;
    }
    fail(kAlertCloseNotify, "closed", out);
    state_ = State::Closed;
}

bool DtlsSession::send(ByteView data, std::vector<Bytes>& out) {
    if (state_ != State::Connected || data.size() > 0x3FFF) return false;
    Bytes datagram;
    datagram.reserve(data.size() + kDtlsDataOverhead);
    record(kDtlsData, 1, data, datagram);
    out.push_back(std::move(datagram));
    return true;
}

void DtlsSession::client_hello() {
    DtlsWriter w;
    w.u16_(kDtls12);
    w.bytes(clientRandom_);
    w.u8_(0);  // no session to resume
    w.vector8(cookie_);
    DtlsWriter suites;
    for (const std::uint16_t s : {kCipherChacha20, kCipherAes128Gcm})
        if (onlySuite_ == 0 || onlySuite_ == s) suites.u16_(s);
    w.vector16(suites.out);
    w.u8_(1);
    w.u8_(0);  // no compression
    DtlsWriter groups, e;
    for (const std::uint16_t g : {kGroupX25519, kGroupP256})
        if (onlyGroup_ == 0 || onlyGroup_ == g) groups.u16_(g);
    e.u16_(10);
    e.u16_(static_cast<std::uint32_t>(groups.out.size() + 2));
    e.vector16(groups.out);
    static constexpr std::uint8_t kRest[] = {0x00, 0x0b, 0x00, 0x02, 0x01, 0x00,              // uncompressed points
                                             0x00, 0x0d, 0x00, 0x04, 0x00, 0x02, 0x04, 0x03,  // ecdsa_secp256r1_sha256
                                             0x00, 0x17, 0x00, 0x00,                          // extended master secret
                                             0xff, 0x01, 0x00, 0x01, 0x00};                   // no renegotiation
    e.bytes(kRest);
    w.vector16(e.out);
    flight_.clear();
    flightSends_ = 0;
    transcript_.clear();  // neither the first ClientHello nor HelloVerifyRequest enters it
    add_message(kHsClientHello, w.out);
}

Bytes DtlsSession::certificate_message() const {
    DtlsWriter w;
    w.u24_(static_cast<std::uint32_t>(identity_->certificate.size() + 3));
    w.u24_(static_cast<std::uint32_t>(identity_->certificate.size()));
    w.bytes(identity_->certificate);
    return w.out;
}

Bytes DtlsSession::sign(ByteView signedData) const {
    const auto signature = ec::p256_sign_digest(identity_->key, crypto::sha256(signedData));
    return signature ? der_signature(*signature) : Bytes{};
}

bool DtlsSession::verify_peer_signature(ByteView signedData, ByteView signature) const {
    crypto::PublicKey key;
    key.kind = crypto::KeyKind::EcP256;
    key.ecPoint = peerKey_;
    const crypto::Digest digest = crypto::sha256(signedData);
    return !peerKey_.empty() && crypto::ecdsa_verify_digest(key, digest, signature, crypto::EcdsaFormat::Der).ok();
}

void DtlsSession::derive_keys(ByteView sharedSecret) {
    const crypto::Digest session = crypto::sha256(transcript_);  // through ClientKeyExchange (RFC 7627)
    Bytes master = prf(sharedSecret, "extended master secret", session, 48);
    std::copy(master.begin(), master.end(), master_.begin());
    crypto::secure_zero(master.data(), master.size());
    Bytes seed(serverRandom_.begin(), serverRandom_.end());
    seed.insert(seed.end(), clientRandom_.begin(), clientRandom_.end());
    const bool gcm = suite_ == kCipherAes128Gcm;
    const std::size_t keyLength = gcm ? 16 : 32, ivLength = gcm ? 4 : 12;
    Bytes block = prf(master_, "key expansion", seed, 2 * (keyLength + ivLength));
    Keys& client = server_ ? readKeys_ : writeKeys_;
    Keys& server = server_ ? writeKeys_ : readKeys_;
    const ByteView all(block);
    std::copy_n(all.begin(), keyLength, client.key.begin());
    std::copy_n(all.subspan(keyLength).begin(), keyLength, server.key.begin());
    std::copy_n(all.subspan(2 * keyLength).begin(), ivLength, client.iv.begin());
    std::copy_n(all.subspan(2 * keyLength + ivLength).begin(), ivLength, server.iv.begin());
    if (gcm) {
        client.gcm = std::make_unique<ec::Aes128Gcm>(ByteView(client.key.data(), 16));
        server.gcm = std::make_unique<ec::Aes128Gcm>(ByteView(server.key.data(), 16));
    }
    crypto::secure_zero(block.data(), block.size());
    keys_ = true;
}

Bytes DtlsSession::finished_data(const char* label) const {
    return prf(master_, label, crypto::sha256(transcript_), 12);
}

void DtlsSession::on_client_hello(const Slot& m, std::uint64_t nowUs, std::vector<Bytes>& out) {
    const auto hello = parse_client_hello(ByteView(m.data).subspan(kDtlsHandshakeHeader));
    if (!hello) return fail(kAlertDecode, "a malformed ClientHello", out);
    // DTLS numbers versions downwards: 1.2 is 0xfefd.
    if (hello->version > kDtls12) return fail(kAlertVersion, "the peer speaks no DTLS 1.2", out);
    const std::uint16_t suite = dtls_list_has(hello->cipherSuites, kCipherChacha20)    ? kCipherChacha20
                                : dtls_list_has(hello->cipherSuites, kCipherAes128Gcm) ? kCipherAes128Gcm
                                                                                       : std::uint16_t(0);
    const std::uint16_t group = dtls_list_has(hello->groups, kGroupX25519) ? kGroupX25519
                                : dtls_list_has(hello->groups, kGroupP256) ? kGroupP256
                                                                           : std::uint16_t(0);
    if (suite == 0 || group == 0 || !dtls_list_has(hello->signatureAlgorithms, kSigEcdsaSha256) ||
        !hello->extendedMasterSecret ||
        std::find(hello->compression.begin(), hello->compression.end(), 0) == hello->compression.end())
        return fail(kAlertHandshakeFailure,
                    "the peer offers no ECDHE_ECDSA suite with X25519 or P-256 and the extended master secret", out);
    suite_ = suite;
    group_ = group;
    std::copy(hello->random.begin(), hello->random.end(), clientRandom_.begin());

    DtlsWriter sh;
    sh.u16_(kDtls12);
    sh.bytes(serverRandom_);
    sh.u8_(0);
    sh.u16_(suite_);
    sh.u8_(0);
    DtlsWriter e;
    static constexpr std::uint8_t kExtensions[] = {0x00, 0x17, 0x00, 0x00,               // extended master secret
                                                   0x00, 0x0b, 0x00, 0x02, 0x01, 0x00};  // uncompressed points
    e.bytes(kExtensions);
    if (hello->secureRenegotiation) {
        static constexpr std::uint8_t kEmpty[] = {0xff, 0x01, 0x00, 0x01, 0x00};
        e.bytes(kEmpty);
    }
    sh.vector16(e.out);

    Bytes publicKey;
    if (const auto r = new_ephemeral(group_, ephemeral_); !r) return fail(kAlertInternal, r.error().message, out);
    if (group_ == kGroupX25519) {
        const crypto::X25519Key pub = crypto::x25519_public_key(ephemeral_);
        publicKey.assign(pub.begin(), pub.end());
    } else {
        const auto pub = ec::p256_public_key(ephemeral_);
        if (!pub) return fail(kAlertInternal, pub.error().message, out);
        publicKey.assign(pub->begin(), pub->end());
    }
    DtlsWriter params;
    params.u8_(3);  // named curve
    params.u16_(group_);
    params.vector8(publicKey);
    Bytes signedData(clientRandom_.begin(), clientRandom_.end());
    signedData.insert(signedData.end(), serverRandom_.begin(), serverRandom_.end());
    signedData.insert(signedData.end(), params.out.begin(), params.out.end());
    const Bytes signature = sign(signedData);
    if (signature.empty()) return fail(kAlertInternal, "signing failed", out);
    DtlsWriter ske;
    ske.bytes(params.out);
    ske.u16_(kSigEcdsaSha256);
    ske.vector16(signature);

    DtlsWriter request;
    request.u8_(1);
    request.u8_(64);  // ecdsa_sign
    request.u16_(2);
    request.u16_(kSigEcdsaSha256);
    request.u16_(0);  // no authorities

    flight_.clear();
    flightSends_ = 0;
    nextSend_ = m.sequence;  // ServerHello answers the ClientHello with the cookie, which has the same number
    transcript_ = m.data;
    add_message(kHsServerHello, sh.out);
    add_message(kHsCertificate, certificate_message());
    add_message(kHsServerKeyExchange, ske.out);
    add_message(kHsCertificateRequest, request.out);
    add_message(kHsServerHelloDone, {});
    expect_ = kHsCertificate;
    timer_ = true;
    send_flight(nowUs, out);
}

void DtlsSession::on_server_flight_done(std::uint64_t nowUs, std::vector<Bytes>& out) {
    Bytes publicKey, shared;
    if (const auto r = new_ephemeral(group_, ephemeral_); !r) return fail(kAlertInternal, r.error().message, out);
    if (group_ == kGroupX25519) {
        const crypto::X25519Key pub = crypto::x25519_public_key(ephemeral_);
        publicKey.assign(pub.begin(), pub.end());
        crypto::X25519Key peer{};
        if (peerPoint_.size() != peer.size()) return fail(kAlertIllegalParameter, "a bad X25519 key", out);
        std::copy(peerPoint_.begin(), peerPoint_.end(), peer.begin());
        const auto secret = crypto::x25519_shared_secret(ephemeral_, peer);
        if (!secret) return fail(kAlertIllegalParameter, secret.error().message, out);
        shared.assign(secret->begin(), secret->end());
    } else {
        const auto pub = ec::p256_public_key(ephemeral_);
        const auto secret = ec::p256_shared_secret(ephemeral_, peerPoint_);
        if (!pub || !secret) return fail(kAlertIllegalParameter, "a bad P-256 key", out);
        publicKey.assign(pub->begin(), pub->end());
        shared.assign(secret->begin(), secret->end());
    }
    flight_.clear();
    flightSends_ = 0;
    if (certificateRequested_) add_message(kHsCertificate, certificate_message());
    DtlsWriter cke;
    cke.vector8(publicKey);
    add_message(kHsClientKeyExchange, cke.out);
    derive_keys(shared);
    crypto::secure_zero(shared.data(), shared.size());
    if (certificateRequested_) {
        const Bytes signature = sign(transcript_);
        if (signature.empty()) return fail(kAlertInternal, "signing failed", out);
        DtlsWriter verify;
        verify.u16_(kSigEcdsaSha256);
        verify.vector16(signature);
        add_message(kHsCertificateVerify, verify.out);
    }
    flight_.push_back({kDtlsChangeCipherSpec, 0, Bytes{1}});
    add_message(kHsFinished, finished_data("client finished"));
    expect_ = kHsFinished;
    timer_ = true;
    send_flight(nowUs, out);
}

void DtlsSession::message(const Slot& m, std::uint64_t nowUs, std::vector<Bytes>& out) {
    const ByteView body = ByteView(m.data).subspan(kDtlsHandshakeHeader);
    const auto keep = [&] { transcript_.insert(transcript_.end(), m.data.begin(), m.data.end()); };
    const auto check_certificate = [&]() -> bool {
        const auto first = parse_certificate_message(body);
        if (!first) return false;
        if (!crypto::constant_time_equal(crypto::sha256(*first), peerFingerprint_)) return false;
        const auto parsed = crypto::parse_certificate(*first);
        if (!parsed || parsed->key.kind != crypto::KeyKind::EcP256) return false;
        peerKey_ = parsed->key.ecPoint;
        return true;
    };
    if (m.type != expect_) {
        if (!server_ && expect_ == kHsCertificateRequest && m.type == kHsServerHelloDone) {
            expect_ = kHsServerHelloDone;
        } else {
            return fail(kAlertUnexpected, "a handshake message out of order", out);
        }
    }
    switch (m.type) {
        case kHsClientHello: on_client_hello(m, nowUs, out); break;
        case kHsServerHello: {
            const auto hello = parse_server_hello(body);
            if (!hello) return fail(kAlertDecode, "a malformed ServerHello", out);
            if (hello->version != kDtls12) return fail(kAlertVersion, "the peer chose no DTLS 1.2", out);
            if ((hello->cipherSuite != kCipherChacha20 && hello->cipherSuite != kCipherAes128Gcm) ||
                (onlySuite_ != 0 && hello->cipherSuite != onlySuite_) || hello->compression != 0 ||
                !hello->extendedMasterSecret)
                return fail(kAlertIllegalParameter, "the peer chose parameters that were not offered", out);
            suite_ = hello->cipherSuite;
            std::copy(hello->random.begin(), hello->random.end(), serverRandom_.begin());
            keep();
            expect_ = kHsCertificate;
            break;
        }
        case kHsCertificate:
            if (!check_certificate())
                return fail(kAlertBadCertificate, "the certificate is not the one the signalling announced", out);
            keep();
            expect_ = server_ ? kHsClientKeyExchange : kHsServerKeyExchange;
            break;
        case kHsServerKeyExchange: {
            const auto k = parse_server_key_exchange(body);
            if (!k) return fail(kAlertDecode, "a malformed ServerKeyExchange", out);
            if ((k->group != kGroupX25519 && k->group != kGroupP256) || k->signatureAlgorithm != kSigEcdsaSha256 ||
                (onlyGroup_ != 0 && k->group != onlyGroup_))
                return fail(kAlertIllegalParameter, "the peer chose a group or signature that was not offered", out);
            Bytes signedData(clientRandom_.begin(), clientRandom_.end());
            signedData.insert(signedData.end(), serverRandom_.begin(), serverRandom_.end());
            signedData.insert(signedData.end(), k->params.begin(), k->params.end());
            if (!verify_peer_signature(signedData, k->signature))
                return fail(kAlertDecrypt, "the signature of the key exchange does not verify", out);
            group_ = k->group;
            peerPoint_.assign(k->publicKey.begin(), k->publicKey.end());
            keep();
            expect_ = kHsCertificateRequest;
            break;
        }
        case kHsCertificateRequest:
            certificateRequested_ = true;
            keep();
            expect_ = kHsServerHelloDone;
            break;
        case kHsServerHelloDone:
            keep();
            on_server_flight_done(nowUs, out);
            break;
        case kHsClientKeyExchange: {
            const auto publicKey = parse_client_key_exchange(body);
            if (!publicKey) return fail(kAlertDecode, "a malformed ClientKeyExchange", out);
            Bytes shared;
            if (group_ == kGroupX25519) {
                crypto::X25519Key peer{};
                if (publicKey->size() != peer.size()) return fail(kAlertIllegalParameter, "a bad X25519 key", out);
                std::copy(publicKey->begin(), publicKey->end(), peer.begin());
                const auto secret = crypto::x25519_shared_secret(ephemeral_, peer);
                if (!secret) return fail(kAlertIllegalParameter, secret.error().message, out);
                shared.assign(secret->begin(), secret->end());
            } else {
                const auto secret = ec::p256_shared_secret(ephemeral_, *publicKey);
                if (!secret) return fail(kAlertIllegalParameter, secret.error().message, out);
                shared.assign(secret->begin(), secret->end());
            }
            keep();
            derive_keys(shared);
            crypto::secure_zero(shared.data(), shared.size());
            expect_ = kHsCertificateVerify;
            break;
        }
        case kHsCertificateVerify: {
            const auto v = parse_certificate_verify(body);
            if (!v) return fail(kAlertDecode, "a malformed CertificateVerify", out);
            if (v->signatureAlgorithm != kSigEcdsaSha256 || !verify_peer_signature(transcript_, v->signature))
                return fail(kAlertDecrypt, "the peer's signature does not verify", out);
            keep();
            expect_ = kHsFinished;
            break;
        }
        case kHsFinished: {
            const Bytes expected = finished_data(server_ ? "client finished" : "server finished");
            if (!crypto::constant_time_equal(expected, body))
                return fail(kAlertDecrypt, "the Finished message does not match", out);
            keep();
            if (server_) {
                flight_.clear();
                flightSends_ = 0;
                flight_.push_back({kDtlsChangeCipherSpec, 0, Bytes{1}});
                add_message(kHsFinished, finished_data("server finished"));
                send_flight(nowUs, out);
            }
            if (!server_) flight_.clear();  // the client has no more to say
            timer_ = false;                 // the server's last flight is sent again when the client repeats its own
            expect_ = 0;
            state_ = State::Connected;
            break;
        }
        default: fail(kAlertUnexpected, "an unexpected handshake message", out); break;
    }
}

void DtlsSession::drain(std::uint64_t nowUs, std::vector<Bytes>& out) {
    for (bool again = true; again && !failed();) {
        again = false;
        for (Slot& slot : slots_) {
            if (!slot.used || slot.sequence != nextReceive_ || slot.data.size() != kDtlsHandshakeHeader + slot.length)
                continue;
            const Slot done = std::move(slot);
            slot = Slot{};
            ++nextReceive_;
            message(done, nowUs, out);
            again = true;
            break;
        }
    }
}

bool DtlsSession::gather(Slot& slot, const DtlsFragment& f) {
    const bool other = !slot.used || slot.sequence != f.sequence;
    if (f.offset == 0 && (other || slot.type != f.type || slot.length != f.length)) {
        slot = Slot{};
        slot.used = true;
        slot.type = f.type;
        slot.sequence = f.sequence;
        slot.length = f.length;
        slot.data = dtls_handshake_message(f.type, f.sequence, {});
        for (std::size_t i = 0; i < 3; ++i)  // the header of the message as one fragment
            slot.data[1 + i] = slot.data[9 + i] = static_cast<std::uint8_t>(f.length >> (16 - 8 * i));
    }
    if (!slot.used || slot.sequence != f.sequence || slot.type != f.type || slot.length != f.length) return false;
    // Only what continues the message from its start: the buffer grows with bytes that arrived, never by a length
    // the peer declares, and an overlap adds only its new part. A gap comes again with the retransmission.
    const std::size_t have = slot.data.size() - kDtlsHandshakeHeader;
    if (f.offset <= have && f.offset + f.data.size() > have)
        slot.data.insert(slot.data.end(), f.data.begin() + static_cast<std::ptrdiff_t>(have - f.offset), f.data.end());
    return slot.data.size() == kDtlsHandshakeHeader + slot.length;
}

void DtlsSession::handshake_record(ByteView bytes, std::uint16_t epoch, std::uint64_t recordSequence,
                                   std::uint64_t nowUs, std::vector<Bytes>& out) {
    bool repeated = false;
    while (!bytes.empty() && !failed()) {
        std::size_t used = 0;
        const auto f = parse_dtls_fragment(bytes, used);
        if (!f) break;
        bytes = bytes.subspan(used);
        if (server_ && expect_ == kHsClientHello && state_ == State::Handshake) {
            // Nothing but the pieces of one ClientHello is kept before it shows a valid cookie. A browser's does not
            // fit one datagram, so it has to be put together first (the source is one ICE has authenticated).
            if (f->type != kHsClientHello || f->length > kDtlsMaxMessage || !gather(hello_, *f)) continue;
            const Slot whole = std::move(hello_);
            hello_ = Slot{};
            const auto hello = parse_client_hello(ByteView(whole.data).subspan(kDtlsHandshakeHeader));
            if (!hello) continue;
            Bytes covered(hello->random.begin(), hello->random.end());
            covered.insert(covered.end(), hello->sessionId.begin(), hello->sessionId.end());
            covered.insert(covered.end(), hello->cipherSuites.begin(), hello->cipherSuites.end());
            const crypto::Digest cookie = crypto::hmac_sha256(cookieSecret_, covered);
            if (!crypto::constant_time_equal(hello->cookie, ByteView(cookie).first(20))) {
                DtlsWriter w;
                w.u16_(kDtls10);
                w.vector8(ByteView(cookie).first(20));
                const Bytes verify = dtls_handshake_message(kHsHelloVerifyRequest, f->sequence, w.out);
                Bytes datagram;
                write_dtls_record(datagram, kDtlsHandshake, 0, recordSequence, verify);  // the client's record number
                out.push_back(std::move(datagram));
                continue;
            }
            sendSequence_[0] = std::max(sendSequence_[0], recordSequence);
            nextReceive_ = f->sequence;
            slots_[f->sequence % kDtlsMessageSlots] = whole;
            drain(nowUs, out);
            continue;
        }
        if (!server_ && expect_ == kHsServerHello && f->type == kHsHelloVerifyRequest) {
            if (f->offset != 0 || f->data.size() != f->length || f->sequence != nextReceive_) continue;
            const auto cookie = parse_hello_verify(f->data);
            if (!cookie || !cookie_.empty()) continue;
            cookie_.assign(cookie->begin(), cookie->end());
            ++nextReceive_;
            client_hello();
            send_flight(nowUs, out);
            continue;
        }
        if (f->sequence < nextReceive_) {
            repeated = true;
            continue;
        }
        // Once connected no handshake message is new (there is no renegotiation): one that claims to be is forged, and
        // in the clear anyone who knows the peer's address could send it.
        if (state_ == State::Connected) continue;
        if (static_cast<std::size_t>(f->sequence - nextReceive_) >= kDtlsMessageSlots || f->length > kDtlsMaxMessage)
            continue;
        // Finished is the one message that travels encrypted, and nothing else may.
        if ((f->type == kHsFinished) != (epoch == 1)) continue;
        if (gather(slots_[f->sequence % kDtlsMessageSlots], *f)) drain(nowUs, out);
    }
    // The peer repeats its flight: ours was lost.
    if (repeated && !flight_.empty() && !failed() && nowUs - resentUs_ >= 100'000 && flightSends_ < kDtlsFlightSends)
        send_flight(nowUs, out);
}

bool DtlsSession::next_in_line(ByteView datagram) const {
    constexpr std::uint64_t kNext = 64;  // records
    std::size_t used = 0;
    const auto r = parse_dtls_record(datagram, used);
    return r && keys_ && r->epoch == 1 && r->sequence >= replayTop_ && r->sequence - replayTop_ <= kNext;
}

bool DtlsSession::input(ByteView datagram, std::uint64_t nowUs, std::vector<Bytes>& out, std::vector<Bytes>& data) {
    bool authentic = false;
    while (!datagram.empty() && !failed()) {
        std::size_t used = 0;
        const auto parsed = parse_dtls_record(datagram, used);
        if (!parsed) return authentic;
        datagram = datagram.subspan(used);
        const DtlsRecord& r = *parsed;
        if (r.epoch > 1) continue;
        Bytes plain;
        ByteView payload = r.fragment;
        if (r.epoch == 1) {
            if (r.sequence + 64 <= replayTop_) continue;
            const bool seen = r.sequence <= replayTop_ && ((replayMask_ >> (replayTop_ - r.sequence)) & 1u) != 0;
            if (seen || !decrypt(r, plain)) continue;  // forged and damaged records are dropped in silence
            if (r.sequence > replayTop_) {
                const std::uint64_t shift = r.sequence - replayTop_;
                replayMask_ = shift >= 64 ? 0 : replayMask_ << shift;
                replayTop_ = r.sequence;
            }
            replayMask_ |= std::uint64_t(1) << (replayTop_ - r.sequence);
            payload = plain;
            authentic = true;
        }
        if (r.type == kDtlsHandshake) {
            handshake_record(payload, r.epoch, r.sequence, nowUs, out);
        } else if (r.type == kDtlsData) {
            if (r.epoch == 1 && state_ == State::Connected) data.emplace_back(payload.begin(), payload.end());
        } else if (r.type == kDtlsAlert) {
            // A plain alert cannot end an established session.
            if (payload.size() != 2 || (r.epoch == 0 && state_ == State::Connected)) continue;
            if (payload[0] == 2 || payload[1] == kAlertCloseNotify) {
                error_ = "the peer closed with alert " + std::to_string(payload[1]);
                state_ = payload[1] == kAlertCloseNotify ? State::Closed : State::Failed;
                timer_ = false;
            }
        }
        // ChangeCipherSpec says nothing the epoch of the next record does not.
    }
    return authentic;
}

void DtlsSession::update(std::uint64_t nowUs, std::vector<Bytes>& out) {
    if (failed()) return;
    if (!server_ && !started_) {
        started_ = true;
        client_hello();
        timer_ = true;
        send_flight(nowUs, out);
        return;
    }
    if (!timer_ || nowUs < retransmitAtUs_) return;
    if (flightSends_ >= kDtlsFlightSends) {
        state_ = State::Failed;
        error_ = "the peer stopped answering during the handshake";
        return;
    }
    send_flight(nowUs, out);
}

}  // namespace fa::net::rtc
