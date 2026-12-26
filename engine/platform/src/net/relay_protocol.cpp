#include "fa/platform/net/relay_protocol.h"

#include "wire.h"

namespace fa::net::relay {
namespace {

constexpr u8 kMagic0 = 'F', kMagic1 = 'R', kVersion = 1;
constexpr std::string_view kProof = "factoria relay create";

void put_address(wire::Writer& w, const Address& a) {
    w.u8_(u8(a.family));
    if (a.family == Address::Family::None) return;
    w.bytes(std::span<const u8>(a.ip.data(), a.family == Address::Family::IPv4 ? 4 : 16));
    w.u16_(a.port);
}

Address get_address(wire::Reader& r) {
    Address a;
    const u8 family = r.u8_();
    if (family == 0) return a;
    if (family > u8(Address::Family::IPv6)) {
        r.ok = false;
        return a;
    }
    a.family = Address::Family(family);
    const std::span<const u8> ip = r.take(a.family == Address::Family::IPv4 ? 4 : 16);
    if (!ip.empty()) std::memcpy(a.ip.data(), ip.data(), ip.size());
    a.port = r.u16_();
    return a;
}

bool flag(wire::Reader& r) {
    const u8 v = r.u8_();
    if (v > 1) r.ok = false;
    return v == 1;
}

void header(wire::Writer& w, Type type) {
    w.u8_(kMagic0);
    w.u8_(kMagic1);
    w.u8_(kVersion);
    w.u8_(u8(type));
}

}  // namespace

void encode_data(u64 session, u16 slot, std::span<const u8> payload, std::vector<u8>& out) {
    out.clear();
    wire::Writer w{out};
    header(w, Type::Data);
    w.u64_(session);
    w.u16_(slot);
    w.bytes(payload);
}

void encode(const Message& m, std::vector<u8>& out) {
    if (m.type == Type::Data) return encode_data(m.session, m.slot, m.payload, out);
    out.clear();
    wire::Writer w{out};
    header(w, m.type);
    switch (m.type) {
        case Type::Hello:
            w.bytes(m.nonce);
            out.resize(kPaddedHello, 0);
            break;
        case Type::Challenge:
            w.bytes(m.nonce);
            w.u32_(m.cookieSlot);
            w.bytes(m.cookie);
            break;
        case Type::Create:
        case Type::Join:
            w.bytes(m.nonce);
            w.u32_(m.cookieSlot);
            w.bytes(m.cookie);
            if (m.type == Type::Create) w.bytes(m.proof);
            w.u8_(m.punch ? 1 : 0);
            w.text(std::string_view(m.code).substr(0, kMaxCodeBytes));
            w.bytes(m.member);
            if (m.type == Type::Create) w.u16_(m.maxPeers);
            break;
        case Type::Welcome:
            w.bytes(m.nonce);
            w.u64_(m.session);
            w.text(std::string_view(m.code).substr(0, kMaxCodeBytes));
            put_address(w, m.seen);
            put_address(w, m.other);
            w.bytes(m.token);
            break;
        case Type::Denied:
            w.bytes(m.nonce);
            w.u8_(m.reason);
            break;
        case Type::Ping:
            w.u64_(m.session);
            w.u8_(m.direct ? 1 : 0);
            break;
        case Type::Pong:
        case Type::Leave: w.u64_(m.session); break;
        case Type::Peers:
            w.u64_(m.session);
            w.u32_(m.list);
            w.u8_(m.part);
            w.u8_(m.parts);
            w.u8_(u8(std::min(m.peers.size(), kPeersPerPart)));
            for (std::size_t i = 0; i < m.peers.size() && i < kPeersPerPart; ++i) {
                const PeerEntry& p = m.peers[i];
                w.u16_(p.slot);
                w.bytes(p.member);
                put_address(w, p.punch);
                w.bytes(p.token);
            }
            break;
        case Type::Punch:
        case Type::PunchAck:
            w.bytes(m.token);
            w.bytes(m.nonce);
            break;
        case Type::Heirs:
            w.u64_(m.session);
            w.u32_(m.list);
            w.u8_(u8(std::min(m.heirs.size(), kMaxHeirs)));
            for (std::size_t i = 0; i < m.heirs.size() && i < kMaxHeirs; ++i) w.bytes(m.heirs[i]);
            break;
        case Type::Data: break;
    }
}

bool decode(std::span<const u8> bytes, Message& m) {
    wire::Reader r{bytes};
    if (r.u8_() != kMagic0 || r.u8_() != kMagic1 || r.u8_() != kVersion) return false;
    const u8 type = r.u8_();
    if (!r.ok || type < u8(Type::Hello) || type > u8(Type::Heirs)) return false;
    m.type = Type(type);
    m.peers.clear();
    m.heirs.clear();
    m.code.clear();
    m.payload = {};
    switch (m.type) {
        case Type::Hello: r.into(m.nonce); return r.ok && bytes.size() == kPaddedHello;
        case Type::Challenge:
            r.into(m.nonce);
            m.cookieSlot = r.u32_();
            r.into(m.cookie);
            break;
        case Type::Create:
        case Type::Join:
            r.into(m.nonce);
            m.cookieSlot = r.u32_();
            r.into(m.cookie);
            if (m.type == Type::Create) r.into(m.proof);
            m.punch = flag(r);
            m.code = std::string(r.text(kMaxCodeBytes));
            r.into(m.member);
            if (m.type == Type::Create) m.maxPeers = r.u16_();
            break;
        case Type::Welcome:
            r.into(m.nonce);
            m.session = r.u64_();
            m.code = std::string(r.text(kMaxCodeBytes));
            m.seen = get_address(r);
            m.other = get_address(r);
            r.into(m.token);
            break;
        case Type::Denied:
            r.into(m.nonce);
            m.reason = r.u8_();
            break;
        case Type::Data:
            m.session = r.u64_();
            m.slot = r.u16_();
            if (!r.ok || r.left() == 0) return false;
            m.payload = r.take(r.left());
            break;
        case Type::Ping:
            m.session = r.u64_();
            m.direct = flag(r);
            break;
        case Type::Pong:
        case Type::Leave: m.session = r.u64_(); break;
        case Type::Peers: {
            m.session = r.u64_();
            m.list = r.u32_();
            m.part = r.u8_();
            m.parts = r.u8_();
            const std::size_t count = r.u8_();
            if (m.parts == 0 || m.parts > kMaxPeerParts || m.part >= m.parts || count > kPeersPerPart) return false;
            for (std::size_t i = 0; i < count && r.ok; ++i) {
                PeerEntry p;
                p.slot = r.u16_();
                r.into(p.member);
                p.punch = get_address(r);
                r.into(p.token);
                m.peers.push_back(p);
            }
            break;
        }
        case Type::Punch:
        case Type::PunchAck:
            r.into(m.token);
            r.into(m.nonce);
            break;
        case Type::Heirs: {
            m.session = r.u64_();
            m.list = r.u32_();
            const std::size_t count = r.u8_();
            if (count > kMaxHeirs) return false;
            for (std::size_t i = 0; i < count && r.ok; ++i) {
                Id id{};
                r.into(id);
                m.heirs.push_back(id);
            }
            break;
        }
    }
    // A code is shown to people: only its own letters.
    if (!m.code.empty() && normal_code(m.code) != m.code) return false;
    return r.ok && r.left() == 0;
}

std::array<u8, 32> create_proof(std::string_view token, const Id& cookie, const Id& nonce) {
    std::array<u8, kProof.size() + 2 * std::tuple_size_v<Id>> bytes{};
    auto at = std::copy(kProof.begin(), kProof.end(), bytes.begin());
    at = std::copy(cookie.begin(), cookie.end(), at);
    std::copy(nonce.begin(), nonce.end(), at);
    return crypto::hmac_sha256(crypto::as_bytes(token), bytes);
}

std::string normal_code(std::string_view code) {
    if (code.size() < 4 || code.size() > kMaxCodeBytes) return {};
    std::string out;
    for (char c : code) {
        if (c >= 'a' && c <= 'z') c = char(c - 'a' + 'A');
        if (kCodeLetters.find(c) == std::string_view::npos) return {};
        out += c;
    }
    return out;
}

const char* denial_text(Denial reason) {
    switch (reason) {
        case Denial::BadToken: return "the relay does not let this host make a room: the token is wrong or missing";
        case Denial::NoRoom: return "no room has this code";
        case Denial::RoomFull: return "the room is full";
        case Denial::Busy: return "the relay takes no more rooms or connections";
        case Denial::CodeTaken: return "another room has this code";
        case Denial::TooManyTries: return "too many tries from this address: wait a minute";
    }
    return "the relay refused";
}

}  // namespace fa::net::relay
