// ICE (ice.h).
#include "ice.h"

#include <algorithm>

#include "fa/core/crypto.h"

namespace fa::net::rtc {

namespace {

constexpr std::uint32_t kPeerReflexivePriority = (110u << 24) | (65535u << 8) | 255u;
constexpr std::uint64_t kPaceUs = 20'000;
constexpr std::uint64_t kFirstRtoUs = 200'000;

}  // namespace

bool ice_usable(const Address& a) {
    if (!a.valid() || a.port == 0) return false;
    const std::size_t n = a.family == Address::Family::IPv4 ? 4 : 16;
    if (std::all_of(a.ip.begin(), a.ip.begin() + static_cast<std::ptrdiff_t>(n), [](std::uint8_t b) { return b == 0; }))
        return false;
    if (a.family == Address::Family::IPv4) return a.ip[0] < 224;  // no multicast, reserved or broadcast
    return a.ip[0] != 0xff;
}

IceAgent::IceAgent(bool controlling, IceCredentials local, IceCredentials remote, std::uint64_t tieBreaker)
    : controlling_(controlling), local_(std::move(local)), remote_(std::move(remote)), tieBreaker_(tieBreaker) {
    pairs_.reserve(kIceRemoteCandidates);
}

IceAgent::Pair* IceAgent::find(const Address& address) {
    for (Pair& p : pairs_)
        if (p.address == address) return &p;
    return nullptr;
}

bool IceAgent::knows(const Address& from) const {
    return std::any_of(pairs_.begin(), pairs_.end(),
                       [&](const Pair& p) { return p.address == from && (p.authentic || p.valid); });
}

void IceAgent::add_remote(const Address& address) {
    // One place stays for the address the peer's checks really come from (a router's, or one signalling could not name).
    if (!ice_usable(address) || pairs_.size() >= kIceRemoteCandidates - 1 || find(address)) return;
    Pair p;
    p.address = address;
    pairs_.push_back(p);
}

void IceAgent::send_check(Pair& pair, std::uint64_t nowUs, std::vector<Outgoing>& out) {
    if (!pair.waiting) {
        if (!crypto::random_bytes(pair.transaction)) return;
        pair.waiting = true;
    }
    StunWriter w(kStunBindingRequest, pair.transaction);
    w.username(remote_.ufrag + ":" + local_.ufrag);
    w.priority(kPeerReflexivePriority);
    if (controlling_) {
        w.controlling(tieBreaker_);
        w.use_candidate();
    } else {
        w.controlled(tieBreaker_);
    }
    out.push_back({pair.address, w.finish(remote_.password)});
    ++pair.sends;
    pair.nextUs = nowUs + (kFirstRtoUs << std::min(pair.sends - 1, 4));
}

bool IceAgent::input(const Address& from, ByteView datagram, std::uint64_t nowUs, std::vector<Outgoing>& out) {
    const auto parsed = parse_stun(datagram);
    if (!parsed) return false;
    const StunMessage& m = *parsed;
    if (m.type == kStunBindingRequest) {
        const std::string expected = local_.ufrag + ":" + remote_.ufrag;
        if (m.username != expected) return false;
        if (!ice_usable(from) || !stun_integrity_ok(datagram, m, local_.password)) return true;  // silence
        if (m.unknownCount != 0) {
            StunWriter w(kStunBindingError, m.transaction);
            w.error(420, "Unknown Attribute");
            w.unknown_attributes({m.unknown.data(), m.unknownCount});
            out.push_back({from, w.finish(local_.password)});
            return true;
        }
        Pair* pair = find(from);
        if (!pair) {
            if (pairs_.size() >= kIceRemoteCandidates) return true;
            Pair p;  // a peer-reflexive candidate
            p.address = from;
            pairs_.push_back(p);
            pair = &pairs_.back();
        }
        StunWriter w(kStunBindingSuccess, m.transaction);
        w.xor_mapped(from);
        out.push_back({from, w.finish(local_.password)});
        const bool first = !pair->authentic;
        pair->authentic = true;
        if (!controlling_ && m.useCandidate && !selected_.valid()) {
            selected_ = from;
            consentUs_ = nowUs;
        }
        // A triggered check: it also opens a router's mapping towards an address that signalling could not name.
        if (first && !pair->valid) {
            pair->sends = 0;
            send_check(*pair, nowUs, out);
        }
        return true;
    }
    if (m.type != kStunBindingSuccess && m.type != kStunBindingError) return false;
    for (Pair& p : pairs_) {
        if (!p.waiting || p.transaction != m.transaction) continue;
        if (p.address != from || m.integrityAt == 0 || !stun_integrity_ok(datagram, m, remote_.password)) return true;
        p.waiting = false;
        if (m.type == kStunBindingError) return true;
        p.valid = true;
        if (controlling_ && !selected_.valid()) selected_ = from;
        if (from == selected_) consentUs_ = nowUs;
        return true;
    }
    return false;
}

void IceAgent::update(std::uint64_t nowUs, std::vector<Outgoing>& out) {
    if (failed_) return;
    if (startUs_ == 0) startUs_ = nowUs;
    if (selected_.valid()) {
        if (nowUs - consentUs_ >= kIceConsentTimeoutUs) {
            failed_ = true;
            selected_ = {};
            return;
        }
        Pair* p = find(selected_);
        if (p && nowUs >= p->nextUs) {
            p->waiting = false;  // a new transaction for each consent check
            send_check(*p, nowUs, out);
            p->nextUs = nowUs + kIceConsentIntervalUs;
        }
        return;
    }
    if (nowUs - startUs_ >= kIceConsentTimeoutUs) {
        failed_ = true;
        return;
    }
    if (nowUs - pacedUs_ < kPaceUs) return;
    for (Pair& p : pairs_) {
        if (p.valid || p.sends >= kIceCheckSends || nowUs < p.nextUs) continue;
        pacedUs_ = nowUs;
        send_check(p, nowUs, out);
        break;
    }
}

}  // namespace fa::net::rtc
