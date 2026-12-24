// SCTP for data channels (sctp.h).
#include "sctp.h"

#include <algorithm>

#include "fa/core/crypto.h"

namespace fa::net::rtc {

namespace {

constexpr std::uint8_t kData = 0, kInit = 1, kInitAck = 2, kSack = 3, kHeartbeat = 4, kHeartbeatAck = 5, kAbort = 6,
                       kShutdown = 7, kShutdownAck = 8, kCookieEcho = 10, kCookieAck = 11, kShutdownComplete = 14,
                       kReconfig = 130, kForwardTsn = 192;
constexpr std::uint32_t kReceiveWindow = 256 * 1024;
constexpr std::uint32_t kPpidBinary = 53;
constexpr std::size_t kCookieBytes = 24, kMacBytes = 16;

std::uint32_t get16(const std::uint8_t* p) { return (std::uint32_t(p[0]) << 8) | p[1]; }
std::uint32_t get32(const std::uint8_t* p) { return (get16(p) << 16) | get16(p + 2); }
void put16(Bytes& out, std::uint32_t v) {
    out.push_back(static_cast<std::uint8_t>(v >> 8));
    out.push_back(static_cast<std::uint8_t>(v));
}
void put32(Bytes& out, std::uint32_t v) {
    put16(out, v >> 16);
    put16(out, v & 0xFFFF);
}
// Serial number arithmetic (RFC 1982): a comes after b.
bool after(std::uint32_t a, std::uint32_t b) { return a != b && a - b < 0x80000000u; }

std::uint32_t random32() {
    std::array<std::uint8_t, 4> b{};
    if (!crypto::random_bytes(b)) return 1;
    return get32(b.data());
}

}  // namespace

std::uint32_t crc32c(ByteView data) {
    static const std::array<std::uint32_t, 256> table = [] {
        std::array<std::uint32_t, 256> t{};
        for (std::uint32_t i = 0; i < 256; ++i) {
            std::uint32_t c = i;
            for (int k = 0; k < 8; ++k) c = (c >> 1) ^ (0x82F63B78u & (0u - (c & 1u)));
            t[i] = c;
        }
        return t;
    }();
    std::uint32_t crc = 0xFFFFFFFFu;
    for (const std::uint8_t b : data) crc = table[(crc ^ b) & 0xFF] ^ (crc >> 8);
    return ~crc;
}

bool parse_sctp_packet(ByteView bytes, SctpPacket& out) {
    if (bytes.size() < kSctpHeader + 4 || bytes.size() > 65535) return false;
    Bytes zeroed(bytes.begin(), bytes.end());
    std::fill_n(zeroed.begin() + 8, 4, std::uint8_t(0));
    const std::uint32_t crc = crc32c(zeroed);
    for (std::size_t i = 0; i < 4; ++i)  // the checksum travels least significant byte first
        if (bytes[8 + i] != static_cast<std::uint8_t>(crc >> (8 * i))) return false;
    out.sourcePort = static_cast<std::uint16_t>(get16(bytes.data()));
    out.destinationPort = static_cast<std::uint16_t>(get16(bytes.data() + 2));
    out.tag = get32(bytes.data() + 4);
    out.chunks = bytes.subspan(kSctpHeader);
    return true;
}

bool next_sctp_chunk(ByteView& rest, SctpChunk& out) {
    if (rest.size() < 4) return false;
    const std::size_t length = get16(rest.data() + 2);
    if (length < 4 || length > rest.size()) return false;
    out.type = rest[0];
    out.flags = rest[1];
    out.value = rest.subspan(4, length - 4);
    rest = rest.subspan(std::min(rest.size(), (length + 3) & ~std::size_t(3)));
    return true;
}

SctpAssociation::SctpAssociation(bool initiate, std::optional<std::uint32_t> firstTsn)
    : state_(initiate ? State::CookieWait : State::Listen) {
    localTag_ = random32() | 1u;
    nextTsn_ = firstTsn ? *firstTsn : random32();
    lastCumulative_ = forwarded_ = nextTsn_ - 1;
    if (!crypto::random_bytes(secret_)) state_ = State::Closed;
}

Bytes SctpAssociation::packet(std::uint32_t tag) const {
    Bytes p;
    p.reserve(64);
    put16(p, kSctpPort);
    put16(p, kSctpPort);
    put32(p, tag);
    put32(p, 0);
    return p;
}

void SctpAssociation::chunk(Bytes& p, std::uint8_t type, std::uint8_t flags, ByteView value) {
    p.push_back(type);
    p.push_back(flags);
    put16(p, static_cast<std::uint32_t>(value.size() + 4));
    p.insert(p.end(), value.begin(), value.end());
    while (p.size() % 4 != 0) p.push_back(0);
}

void SctpAssociation::seal(Bytes& p) {
    const std::uint32_t crc = crc32c(p);
    for (std::size_t i = 0; i < 4; ++i) p[8 + i] = static_cast<std::uint8_t>(crc >> (8 * i));
}

void SctpAssociation::send_chunk(std::uint8_t type, std::uint8_t flags, ByteView value, std::vector<Bytes>& out) const {
    Bytes p = packet(peerTag_);
    chunk(p, type, flags, value);
    seal(p);
    out.push_back(std::move(p));
}

Bytes SctpAssociation::init_body() const {
    Bytes b;
    put32(b, localTag_);
    put32(b, kReceiveWindow);
    put16(b, 1024);  // outbound and inbound streams
    put16(b, 1024);
    put32(b, nextTsn_);
    put16(b, 0xC000);  // Forward-TSN supported
    put16(b, 4);
    put16(b, 0x8008);  // supported extensions: FORWARD-TSN
    put16(b, 5);
    b.push_back(kForwardTsn);
    b.resize(b.size() + 3);
    return b;
}

void SctpAssociation::on_init(const SctpChunk& c, std::vector<Bytes>& out) {
    if (c.value.size() < 16 || get32(c.value.data()) == 0) return;
    // Everything needed later travels in the cookie, signed: nothing is kept for an INIT.
    Bytes cookie;
    put32(cookie, get32(c.value.data()));       // the peer's tag
    put32(cookie, get32(c.value.data() + 4));   // its window
    put32(cookie, get32(c.value.data() + 12));  // its first TSN
    put32(cookie, localTag_);
    put32(cookie, nextTsn_);
    put32(cookie, 0);
    const crypto::Digest mac = crypto::hmac_sha256(secret_, cookie);
    cookie.insert(cookie.end(), mac.begin(), mac.begin() + kMacBytes);
    Bytes b = init_body();
    put16(b, 7);  // State Cookie
    put16(b, static_cast<std::uint32_t>(cookie.size() + 4));
    b.insert(b.end(), cookie.begin(), cookie.end());
    Bytes p = packet(get32(c.value.data()));
    chunk(p, kInitAck, 0, b);
    seal(p);
    out.push_back(std::move(p));
}

void SctpAssociation::on_init_ack(const SctpChunk& c, std::uint64_t nowUs, std::vector<Bytes>& out) {
    if (state_ != State::CookieWait || c.value.size() < 16 || get32(c.value.data()) == 0) return;
    ByteView parameters = c.value.subspan(16);
    Bytes cookie;
    while (parameters.size() >= 4) {
        const std::size_t length = get16(parameters.data() + 2);
        if (length < 4 || length > parameters.size()) return;
        if (get16(parameters.data()) == 7)
            cookie.assign(parameters.begin() + 4, parameters.begin() + static_cast<std::ptrdiff_t>(length));
        parameters = parameters.subspan(std::min(parameters.size(), (length + 3) & ~std::size_t(3)));
    }
    if (cookie.empty() || cookie.size() > 4096) return;
    peerTag_ = get32(c.value.data());
    peerWindow_ = get32(c.value.data() + 4);
    peerCumulative_ = highest_ = get32(c.value.data() + 12) - 1;
    cookie_ = std::move(cookie);
    state_ = State::CookieEchoed;
    retries_ = 0;
    retryAtUs_ = nowUs + 500'000;
    send_chunk(kCookieEcho, 0, cookie_, out);
}

void SctpAssociation::established_now() {
    state_ = State::Established;
    cookie_.clear();
}

void SctpAssociation::on_cookie_echo(const SctpChunk& c, std::uint32_t tag, std::vector<Bytes>& out) {
    if (c.value.size() != kCookieBytes + kMacBytes || tag != localTag_) return;
    const ByteView body = c.value.first(kCookieBytes);
    const crypto::Digest mac = crypto::hmac_sha256(secret_, body);
    if (!crypto::constant_time_equal(ByteView(mac).first(kMacBytes), c.value.last(kMacBytes))) return;
    const std::uint32_t peerTag = get32(body.data());
    if (state_ == State::Established) {
        if (peerTag == peerTag_) send_chunk(kCookieAck, 0, {}, out);  // our acknowledgement was lost
        return;
    }
    peerTag_ = peerTag;
    peerWindow_ = get32(body.data() + 4);
    peerCumulative_ = highest_ = get32(body.data() + 8) - 1;
    established_now();
    send_chunk(kCookieAck, 0, {}, out);
}

void SctpAssociation::advance_cumulative() {
    while (seen_[(peerCumulative_ + 1) % kSctpWindow] && !after(peerCumulative_ + 1, highest_)) {
        seen_[(peerCumulative_ + 1) % kSctpWindow] = false;
        ++peerCumulative_;
    }
}

void SctpAssociation::reassemble(std::vector<Bytes>& messages) {
    for (std::size_t first = 0; first < fragments_.size(); ++first) {
        if ((fragments_[first].flags & 2) == 0) continue;  // B
        Bytes whole;
        std::uint32_t tsn = fragments_[first].tsn;
        bool complete = false;
        std::size_t count = 0;
        for (; count < kSctpFragments; ++count, ++tsn) {
            const auto it =
                std::find_if(fragments_.begin(), fragments_.end(), [&](const Fragment& f) { return f.tsn == tsn; });
            if (it == fragments_.end() || (count != 0 && (it->flags & 2) != 0) ||
                whole.size() + it->data.size() > kSctpMaxMessage)
                break;
            whole.insert(whole.end(), it->data.begin(), it->data.end());
            if ((it->flags & 1) != 0) {  // E
                complete = true;
                break;
            }
        }
        if (!complete) continue;
        const std::uint32_t begin = fragments_[first].tsn;
        std::erase_if(fragments_, [&](const Fragment& f) { return f.tsn - begin <= tsn - begin; });
        messages.push_back(std::move(whole));
        return;  // one packet completes one message at most
    }
}

void SctpAssociation::on_data(const SctpChunk& c, std::vector<Bytes>& messages) {
    if (c.value.size() < 13) return;
    const std::uint32_t tsn = get32(c.value.data());
    const ByteView data = c.value.subspan(12);
    ++unacked_;
    if (!after(tsn, peerCumulative_) || tsn - peerCumulative_ >= kSctpWindow) {
        sackNow_ = true;  // a duplicate, or one too far ahead to be tracked
        return;
    }
    if (seen_[tsn % kSctpWindow]) {
        sackNow_ = true;
        return;
    }
    seen_[tsn % kSctpWindow] = true;
    if (after(tsn, highest_)) highest_ = tsn;
    if (tsn != peerCumulative_ + 1) sackNow_ = true;  // a gap
    advance_cumulative();
    if ((c.flags & 3) == 3) {
        if (data.size() <= kSctpMaxMessage) messages.emplace_back(data.begin(), data.end());
        return;
    }
    if (data.size() > kSctpMaxMessage) return;
    if (fragments_.size() >= kSctpFragments) fragments_.erase(fragments_.begin());
    fragments_.push_back({tsn, c.flags, Bytes(data.begin(), data.end())});
    reassemble(messages);
}

void SctpAssociation::on_forward(std::uint32_t tsn) {
    sackNow_ = true;
    ++unacked_;
    if (!after(tsn, peerCumulative_)) return;
    if (tsn - peerCumulative_ >= kSctpWindow) {
        seen_.fill(false);
    } else {
        for (std::uint32_t t = peerCumulative_ + 1; t != tsn + 1; ++t) seen_[t % kSctpWindow] = false;
    }
    peerCumulative_ = tsn;
    if (after(tsn, highest_)) highest_ = tsn;
    advance_cumulative();
    std::erase_if(fragments_, [&](const Fragment& f) { return !after(f.tsn, tsn); });
}

Bytes SctpAssociation::sack_chunk() {
    Bytes b;
    put32(b, peerCumulative_);
    put32(b, kReceiveWindow);
    Bytes gaps;
    std::uint32_t count = 0;
    for (std::uint32_t t = peerCumulative_ + 1; !after(t, highest_) && count < 16; ++t) {
        if (!seen_[t % kSctpWindow]) continue;
        const std::uint32_t start = t;
        while (!after(t + 1, highest_) && seen_[(t + 1) % kSctpWindow]) ++t;
        put16(gaps, start - peerCumulative_);
        put16(gaps, t - peerCumulative_);
        ++count;
    }
    put16(b, count);
    put16(b, 0);  // duplicates are not reported
    b.insert(b.end(), gaps.begin(), gaps.end());
    unacked_ = 0;
    sackNow_ = false;
    sackAtUs_ = 0;
    return b;
}

void SctpAssociation::on_sack(const SctpChunk& c, std::uint64_t nowUs) {
    if (c.value.size() < 12) return;
    const std::uint32_t cumulative = get32(c.value.data());
    const std::size_t gaps = get16(c.value.data() + 8);
    if (c.value.size() < 12 + 4 * gaps) return;
    // An acknowledgement of what was never sent, or an old one, is ignored.
    if (after(cumulative, nextTsn_ - 1) || after(lastCumulative_, cumulative)) return;
    peerWindow_ = get32(c.value.data() + 4);
    lastCumulative_ = cumulative;
    std::uint32_t highestNew = cumulative;  // the highest TSN this SACK is the first to acknowledge
    std::uint32_t ackedBytes = 0;
    for (Sent& s : outstanding_) {
        bool acked = !after(s.tsn, cumulative);
        for (std::size_t g = 0; g < gaps && !acked; ++g) {
            const std::uint32_t from = cumulative + get16(c.value.data() + 12 + 4 * g);
            const std::uint32_t to = cumulative + get16(c.value.data() + 14 + 4 * g);
            acked = !after(from, s.tsn) && !after(s.tsn, to);
        }
        if (!acked) continue;
        if (s.acked) continue;
        if (after(s.tsn, highestNew)) highestNew = s.tsn;
        s.acked = true;
        if (!s.gone) {
            s.gone = true;
            flight_ -= s.bytes;
            ackedBytes += s.bytes;
            const std::uint64_t sample = nowUs - s.sentUs;
            srttUs_ = srttUs_ == 0 ? sample : (7 * srttUs_ + sample) / 8;
        }
    }
    if (ackedBytes != 0) {
        const std::uint32_t mtu = kSctpMtu;
        cwnd_ += cwnd_ <= ssthresh_ ? std::min(ackedBytes, mtu) : std::max(1u, mtu * mtu / cwnd_);
        cwnd_ = std::min(cwnd_, 1u << 20);
    }
    // Missed by three SACKs that acknowledge something later for the first time (RFC 9260, 7.2.4): lost, and given up at
    // once (it is never sent again). A repeated SACK says nothing new.
    bool lost = false;
    for (Sent& s : outstanding_) {
        if (s.gone || !after(highestNew, s.tsn)) continue;
        if (++s.reports < 3) continue;
        s.gone = true;
        flight_ -= s.bytes;
        lost = true;
    }
    if (lost) {
        ssthresh_ = std::max<std::uint32_t>(cwnd_ / 2, 4 * kSctpMtu);
        cwnd_ = ssthresh_;
    }
}

void SctpAssociation::give_up(std::uint64_t nowUs, std::vector<Bytes>& out) {
    const std::uint64_t rto = std::max<std::uint64_t>(200'000, 3 * srttUs_);
    for (Sent& s : outstanding_) {
        if (s.gone || nowUs - s.sentUs < rto) continue;
        s.gone = true;
        flight_ -= s.bytes;
        ssthresh_ = std::max<std::uint32_t>(cwnd_ / 2, 4 * kSctpMtu);
        cwnd_ = 4 * kSctpMtu;
    }
    while (!outstanding_.empty() && outstanding_.front().gone) {
        // The peer's cumulative point has to pass what was given up (RFC 3758).
        if (!outstanding_.front().acked && after(outstanding_.front().tsn, forwarded_)) {
            forwarded_ = outstanding_.front().tsn;
            forwardPending_ = true;
        }
        outstanding_.pop_front();
    }
    if (after(forwarded_, lastCumulative_) && (forwardPending_ || nowUs >= forwardAtUs_)) {
        Bytes b;
        put32(b, forwarded_);
        send_chunk(kForwardTsn, 0, b, out);
        forwardPending_ = false;
        forwardAtUs_ = nowUs + rto;
    }
}

void SctpAssociation::input(ByteView bytes, std::uint64_t nowUs, std::vector<Bytes>& out,
                            std::vector<Bytes>& messages) {
    SctpPacket p;
    if (state_ == State::Closed || !parse_sctp_packet(bytes, p) || p.destinationPort != kSctpPort ||
        p.sourcePort != kSctpPort)
        return;
    ByteView rest = p.chunks;
    SctpChunk c;
    bool first = true;
    bool beat = false, denied = false;  // one answer a packet: a packet of many such chunks asks for no more
    while (next_sctp_chunk(rest, c)) {
        if (c.type == kInit) {
            // Alone in its packet, with tag zero. During our own INIT this is the simultaneous open of RFC 9260, 5.2.1.
            if (first && p.tag == 0 && state_ != State::Established) on_init(c, out);
            return;
        }
        first = false;
        if (c.type == kCookieEcho) {
            on_cookie_echo(c, p.tag, out);
            continue;
        }
        if (p.tag != localTag_) return;
        switch (c.type) {
            case kInitAck: on_init_ack(c, nowUs, out); break;
            case kCookieAck:
                if (state_ == State::CookieEchoed) established_now();
                break;
            case kData:
                if (state_ == State::Established) on_data(c, messages);
                break;
            case kSack:
                if (state_ == State::Established) on_sack(c, nowUs);
                break;
            case kForwardTsn:
                if (state_ == State::Established && c.value.size() >= 4) on_forward(get32(c.value.data()));
                break;
            case kHeartbeat:
                if (!beat) send_chunk(kHeartbeatAck, 0, c.value, out);
                beat = true;
                break;
            case kReconfig:
                // An outgoing or incoming reset request (13, 14) is answered "denied".
                if (!denied && c.value.size() >= 8 &&
                    (get16(c.value.data()) == 13 || get16(c.value.data()) == 14)) {
                    denied = true;
                    Bytes b;
                    put16(b, 16);
                    put16(b, 12);
                    put32(b, get32(c.value.data() + 4));
                    put32(b, 2);
                    send_chunk(kReconfig, 0, b, out);
                }
                break;
            case kShutdown:
                send_chunk(kShutdownAck, 0, {}, out);
                state_ = State::Closed;
                return;
            case kAbort:
            case kShutdownAck:
            case kShutdownComplete: state_ = State::Closed; return;
            default:
                // The top bit of an unknown type says whether to go on with the rest of the packet.
                if ((c.type & 0x80) == 0) rest = {};
                break;
        }
    }
    if (state_ == State::Established && unacked_ > 0) {
        if (sackNow_ || unacked_ >= 2)
            send_chunk(kSack, 0, sack_chunk(), out);
        else if (sackAtUs_ == 0)
            sackAtUs_ = nowUs + 50'000;
    }
}

bool SctpAssociation::send(ByteView message, std::uint64_t nowUs, std::vector<Bytes>& out) {
    if (state_ != State::Established || message.empty() || message.size() > kSctpMtu) return false;
    const std::uint32_t bytes = static_cast<std::uint32_t>(message.size());
    if (flight_ + bytes > std::min(cwnd_, std::max<std::uint32_t>(peerWindow_, kSctpMtu))) return false;
    if (nextTsn_ - 1 - lastCumulative_ >= kSctpWindow - 1) return false;
    Bytes p = packet(peerTag_);
    p.reserve(kSctpDataOverhead + message.size() + 32);
    if (unacked_ > 0) {
        // The acknowledgement rides along while the packet stays small enough for the path, and goes alone otherwise:
        // with gaps to report it grows to 80 bytes.
        const Bytes sack = sack_chunk();
        if (kSctpDataOverhead + ((message.size() + 3) & ~std::size_t(3)) + 4 + sack.size() <= kSctpPacketBytes)
            chunk(p, kSack, 0, sack);
        else
            send_chunk(kSack, 0, sack, out);
    }
    Bytes b;
    b.reserve(12 + message.size());
    put32(b, nextTsn_);
    put32(b, 0);  // stream 0, no sequence: unordered
    put32(b, kPpidBinary);
    b.insert(b.end(), message.begin(), message.end());
    chunk(p, kData, 7, b);  // unordered, beginning and end
    seal(p);
    out.push_back(std::move(p));
    outstanding_.push_back({nextTsn_++, bytes, nowUs});
    flight_ += bytes;
    return true;
}

void SctpAssociation::update(std::uint64_t nowUs, std::vector<Bytes>& out) {
    if (state_ == State::Established) {
        if (sackAtUs_ != 0 && nowUs >= sackAtUs_) send_chunk(kSack, 0, sack_chunk(), out);
        give_up(nowUs, out);
        return;
    }
    if ((state_ != State::CookieWait && state_ != State::CookieEchoed) || nowUs < retryAtUs_) return;
    if (retries_ >= kSctpSetupSends) {
        state_ = State::Closed;
        return;
    }
    retryAtUs_ = nowUs + (std::uint64_t(300'000) << std::min(retries_, 2));
    ++retries_;
    if (state_ == State::CookieWait) {
        Bytes p = packet(0);
        chunk(p, kInit, 0, init_body());
        seal(p);
        out.push_back(std::move(p));
    } else {
        send_chunk(kCookieEcho, 0, cookie_, out);
    }
}

void SctpAssociation::abort(std::vector<Bytes>& out) {
    if (state_ == State::Established) send_chunk(kAbort, 0, {}, out);
    state_ = State::Closed;
}

}  // namespace fa::net::rtc
