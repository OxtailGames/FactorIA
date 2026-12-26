#include "connection.h"

#include <algorithm>
#include <cstring>

namespace fa::net {
namespace {

constexpr u64 kPeerAckDelayUs = 50'000;  // the peer acknowledges at its next update
constexpr u64 kUnreliableLifeUs = 500'000;
constexpr u64 kCloseFlushUs = 2'000'000;
// The goodbye is said again until the peer answers it, at most this many times.
constexpr u64 kCloseRepeatUs = 100'000;
constexpr u8 kCloseSends = 10;
constexpr std::size_t kSignalsKept = 4;  // data channel signals waiting, each way
constexpr double kMinWindow = 8.0 * double(wire::kBaseMtu);
constexpr double kMaxWindow = double(1u << 20);
constexpr double kMinPacedRate = 100'000;  // bytes per second
constexpr int kMaxDatagramsPerUpdate = 256;
// The reliable window: what a sender has past its oldest unacknowledged message is at most this many messages of a
// stream and this many bytes of the connection. A receiver allows more, and closes a peer that goes beyond.
constexpr u64 kWindowMessages = 2048;
constexpr u64 kWindowBytes = 2u << 20;
constexpr u64 kAcceptMessages = 4096;
constexpr std::size_t kAcceptBytes = 6u << 20;
constexpr std::size_t kUnreliableParts = 16;
constexpr std::size_t kUnreliableBytes = 2u << 20;
// What a held piece and a queued message take besides their bytes: the bounds hold for empty and tiny ones too.
constexpr std::size_t kPieceCharge = 96;
constexpr std::size_t kMessageCharge = 128;
// Round trips in a row that lose a large datagram, with none that size arriving, before the path is taken to have shrunk.
constexpr u32 kLargeLossLimit = 3;
constexpr u64 kNextInLine = 64;  // datagrams
constexpr u16 kProbeSizes[] = {1452, 1400};

crypto::Nonce nonce_of(u64 counter) {
    crypto::Nonce n{};
    for (int i = 0; i < 8; ++i) n[std::size_t(4 + i)] = u8(counter >> (8 * i));
    return n;
}

crypto::Key next_key(const crypto::Key& key) {
    static constexpr char kInfo[] = "factoria udp v1 rekey";
    crypto::Key out{};
    const auto derived = crypto::hkdf_sha256(crypto::ByteView(key.data(), key.size()), {}, crypto::as_bytes(kInfo), 32);
    if (derived.ok()) std::memcpy(out.data(), derived->data(), out.size());
    return out;
}

// The full number whose low 32 bits are `low`, nearest to `near_`.
u64 widen(u32 low, u64 reference) {
    const std::int32_t step = static_cast<std::int32_t>(low - u32(reference));
    if (step < 0 && u64(-std::int64_t(step)) > reference) return 0;
    return reference + u64(std::int64_t(step));
}

bool window_bit(const std::array<u64, 16>& w, u64 i) { return (w[std::size_t(i / 64)] >> (i % 64)) & 1u; }

void window_shift(std::array<u64, 16>& w, u64 by) {
    if (by >= 1024) {
        w.fill(0);
        return;
    }
    const std::size_t words = std::size_t(by / 64);
    const unsigned bits = unsigned(by % 64);
    for (std::size_t i = w.size(); i-- > 0;) {
        u64 v = 0;
        if (i >= words) {
            v = w[i - words] << bits;
            if (bits != 0 && i >= words + 1) v |= w[i - words - 1] >> (64 - bits);
        }
        w[i] = v;
    }
}

}  // namespace

Connection::Connection(PeerId peer, const crypto::Key& sendKey, const crypto::Key& receiveKey,
                       const ConnectionConfig& config, u64 nowUs)
    : peer_(peer), config_(config), startUs_(nowUs), sendKey_(sendKey), receiveKey_(receiveKey), pacedUs_(nowUs),
      lastReceivedUs_(nowUs), lastSentUs_(nowUs) {}

Connection::~Connection() {
    crypto::secure_zero(sendKey_.data(), sendKey_.size());
    crypto::secure_zero(receiveKey_.data(), receiveKey_.size());
    crypto::secure_zero(previousReceiveKey_.data(), previousReceiveKey_.size());
}

void Connection::die(DisconnectReason why, std::string text) {
    if (dead_) return;
    dead_ = true;
    reason_ = why;
    reasonText_ = std::move(text);
}

void Connection::fail(const char* what) {
    abortDue_ = !dead_;
    die(DisconnectReason::ProtocolError, what);
}

void Connection::abort(DisconnectReason code, std::string_view text, u64 nowUs, Sender& out) {
    std::vector<u8> frames;
    wire::Writer w{frames};
    w.u8_(wire::kClose);
    w.u8_(u8(code));
    w.text(text.substr(0, wire::kMaxCloseText));
    seal(frames, nowUs, out, 0);
}

void Connection::send_signal(std::vector<u8> signal) {
    if (!dead_ && !signal.empty() && signal.size() <= wire::kMaxSignal && signalsOut_.size() < kSignalsKept)
        signalsOut_.push_back(std::move(signal));
}

bool Connection::take_signal(std::vector<u8>& out) {
    if (signalsIn_.empty()) return false;
    out = std::move(signalsIn_.front());
    signalsIn_.pop_front();
    return true;
}

// ---- receiving -----------------------------------------------------------------------------------------------------

bool Connection::next_in_line(std::span<const u8> datagram) const {
    if (datagram.size() < wire::kDataOverhead) return false;
    wire::Reader header{datagram};
    (void)header.u8_();
    const u64 counter = header.u64_();
    if (!receivedAny_) return counter < kNextInLine;
    return counter > highest_ && counter - highest_ <= kNextInLine;
}

bool Connection::receive(std::span<const u8> datagram, u64 nowUs, EventQueue& events, Sender& out) {
    if (dead_ || datagram.size() < wire::kDataOverhead) return false;
    wire::Reader header{datagram};
    const u8 type = header.u8_();
    if ((type & ~wire::kKeyPhase) != wire::kData) return false;
    const u64 counter = header.u64_();
    if (receivedAny_ && counter <= highest_) {
        const u64 age = highest_ - counter;
        if (age >= 1024 || window_bit(window_, age)) return false;  // a replay, or too old to tell
    }
    const std::span<const u8> aad = datagram.first(wire::kDataHeader);
    const std::span<const u8> sealed = datagram.subspan(wire::kDataHeader);
    const bool samePhase = ((type & wire::kKeyPhase) != 0) == ((receiveEpoch_ & 1u) != 0);
    const bool previous = !samePhase && receiveEpoch_ > 0 && counter < receiveEpochStart_;
    crypto::Key candidate{};
    if (!samePhase && !previous) candidate = next_key(receiveKey_);
    const crypto::Key& key = samePhase ? receiveKey_ : (previous ? previousReceiveKey_ : candidate);
    auto plain = crypto::aead_open(key, nonce_of(counter), aad, sealed);
    if (!plain.ok()) return false;
    if (!samePhase && !previous) {
        previousReceiveKey_ = receiveKey_;
        receiveKey_ = candidate;
        ++receiveEpoch_;
        receiveEpochStart_ = counter;
    }
    crypto::secure_zero(candidate.data(), candidate.size());

    if (!receivedAny_ || counter > highest_) {
        window_shift(window_, receivedAny_ ? counter - highest_ : 1024);
        highest_ = counter;
        highestReceivedUs_ = nowUs;
        receivedAny_ = true;
        window_[0] |= 1u;
    } else {
        const u64 age = highest_ - counter;
        window_[std::size_t(age / 64)] |= u64(1) << (age % 64);
    }
    lastReceivedUs_ = nowUs;
    heard_ = true;
    ++counters_.packetsReceived;
    counters_.bytesReceived += datagram.size();
    handle_frames(*plain, nowUs, events);
    if (replyClose_) {
        replyClose_ = false;
        abort(DisconnectReason::Remote, {}, nowUs, out);
    }
    if (abortDue_) {
        abortDue_ = false;
        abort(DisconnectReason::ProtocolError, reasonText_, nowUs, out);
    }
    // An acknowledgement reaches 256 datagrams back: answer before one could fall out of it.
    if (!dead_ && elicitingSinceAck_ >= 128) {
        scratch_.clear();
        write_ack(scratch_, nowUs);
        seal(scratch_, nowUs, out, 0);
    }
    return true;
}

bool Connection::handle_frames(std::span<const u8> plaintext, u64 nowUs, EventQueue& events) {
    wire::Reader in{plaintext};
    wire::Frame f;
    bool eliciting = false;
    for (;;) {
        if (dead_) return false;
        const wire::Parsed parsed = wire::parse_frame(in, f);
        if (parsed == wire::Parsed::End) break;
        if (parsed == wire::Parsed::Bad) {
            fail("a frame that cannot be read");
            return false;
        }
        if (f.type == wire::kAck) {
            if (!on_ack(f, nowUs)) return false;
        } else if (f.type == wire::kClose) {
            const std::string text =
                wire::printable_text(std::string_view(reinterpret_cast<const char*>(f.data.data()), f.data.size()));
            if (closing_) {
                die(DisconnectReason::Local, closeText_);  // the answer to ours, or both closed at once
                return true;
            }
            replyClose_ = true;
            die(f.code == u8(DisconnectReason::ProtocolError) ? DisconnectReason::ProtocolError
                                                              : DisconnectReason::Remote,
                text);
            return true;
        } else {
            eliciting = true;
            if (f.type == wire::kSignal) {
                if (signalsIn_.size() < kSignalsKept) signalsIn_.emplace_back(f.data.begin(), f.data.end());
            } else if (f.type != wire::kPing && !on_message(f, events)) {
                return false;
            }
        }
    }
    if (eliciting) {
        ackPending_ = true;
        ++elicitingSinceAck_;
    }
    return true;
}

void Connection::add_piece(Assembly& a, u16 index, std::span<const u8> data, std::size_t& heldBytes) {
    a.pieces.emplace(index, std::vector<u8>(data.begin(), data.end()));
    a.held += data.size() + kPieceCharge;
    heldBytes += data.size() + kPieceCharge;
}

std::vector<u8> Connection::join(Assembly& a, std::size_t& heldBytes) {
    heldBytes -= a.held;
    a.held = 0;
    if (a.pieces.size() == 1) return std::move(a.pieces.begin()->second);
    std::size_t size = 0;
    for (const auto& [index, piece] : a.pieces) size += piece.size();
    std::vector<u8> data;
    data.reserve(size);
    for (const auto& [index, piece] : a.pieces) data.insert(data.end(), piece.begin(), piece.end());
    return data;
}

// A partial unreliable message gives way to newer ones: a datagram of its was lost, or it would be complete.
void Connection::make_room_for_unreliable(const std::pair<std::size_t, u64>& keep) {
    for (auto it = unreliableParts_.begin();
         it != unreliableParts_.end() &&
         (unreliableParts_.size() > kUnreliableParts || heldUnreliableBytes_ > kUnreliableBytes);) {
        if (it->first == keep) {
            ++it;
            continue;
        }
        heldUnreliableBytes_ -= it->second.held;
        it = unreliableParts_.erase(it);
    }
}

void Connection::deliver(const wire::Frame& f, std::vector<u8>&& data, EventQueue& events) {
    if (closing_) return;
    Event e;
    e.type = Event::Type::Message;
    e.peer = peer_;
    e.delivery = Delivery(f.delivery);
    e.channel = f.channel;
    e.data = std::move(data);
    events.push(std::move(e));
}

bool Connection::on_message(const wire::Frame& f, EventQueue& events) {
    const std::size_t index = stream_of(f.delivery, f.channel);
    InStream& s = inStreams_[index];
    const Delivery delivery = Delivery(f.delivery);
    const bool whole = f.type == wire::kMessage;

    if (!is_reliable(delivery)) {
        const bool sequenced = delivery == Delivery::UnreliableSequenced;
        const u64 seq = widen(f.seq, s.next);
        // `next` is, for a sequenced stream, one past the last delivered.
        if (sequenced && seq < latestSequencedIn_[f.channel]) return true;
        s.next = std::max(s.next, seq);
        if (whole) {
            if (sequenced) latestSequencedIn_[f.channel] = seq + 1;
            deliver(f, std::vector<u8>(f.data.begin(), f.data.end()), events);
            return true;
        }
        const std::pair<std::size_t, u64> key{index, seq};
        Assembly& a = unreliableParts_[key];
        if (!a.pieces.empty() && a.count != f.count) {
            fail("fragments of one message that disagree");
            return false;
        }
        a.count = f.count;
        if (a.pieces.count(f.index) != 0) return true;
        add_piece(a, f.index, f.data, heldUnreliableBytes_);
        if (!a.complete()) {
            make_room_for_unreliable(key);
            return true;
        }
        std::vector<u8> data = join(a, heldUnreliableBytes_);
        unreliableParts_.erase(key);
        if (sequenced) latestSequencedIn_[f.channel] = seq + 1;
        deliver(f, std::move(data), events);
        return true;
    }

    const u64 seq = widen(f.seq, s.next);
    if (seq < s.next || s.delivered.count(seq) != 0) return true;  // sent again because the acknowledgement was lost
    if (seq - s.next >= kAcceptMessages) {
        fail("a reliable message beyond the window");
        return false;
    }
    const bool ordered = delivery == Delivery::ReliableOrdered;
    const auto found = s.pending.find(seq);
    if (whole && found == s.pending.end() && (!ordered || seq == s.next)) {
        deliver(f, std::vector<u8>(f.data.begin(), f.data.end()), events);
        if (ordered)
            ++s.next;
        else
            s.delivered.insert(seq);
    } else {
        const u16 count = whole ? u16(1) : f.count;
        const u16 at = whole ? u16(0) : f.index;
        if (whole && found != s.pending.end()) return true;  // held already
        if (found != s.pending.end() && found->second.count != count) {
            fail("fragments of one message that disagree");
            return false;
        }
        if (found == s.pending.end() || found->second.pieces.count(at) == 0) {
            if (heldReliableBytes_ + f.data.size() + kPieceCharge > kAcceptBytes) {
                fail("more reliable data waiting than the window allows");
                return false;
            }
            Assembly& a = s.pending[seq];
            a.count = count;
            add_piece(a, at, f.data, heldReliableBytes_);
        }
        const auto it = s.pending.find(seq);
        if (!ordered && it != s.pending.end() && it->second.complete()) {
            std::vector<u8> data = join(it->second, heldReliableBytes_);
            s.pending.erase(it);
            s.delivered.insert(seq);
            deliver(f, std::move(data), events);
        }
    }
    if (ordered) {
        // What was waiting for this one.
        for (auto it = s.pending.begin(); it != s.pending.end() && it->first == s.next && it->second.complete();
             it = s.pending.erase(it)) {
            deliver(f, join(it->second, heldReliableBytes_), events);
            ++s.next;
        }
    } else {
        while (s.delivered.erase(s.next) != 0) ++s.next;
    }
    return true;
}

// ---- acknowledgements, loss and congestion -------------------------------------------------------------------------

void Connection::rtt_sample(u64 sampleUs) {
    const double s = double(std::max<u64>(sampleUs, 1));
    if (!haveRtt_) {
        srttUs_ = s;
        rttVarUs_ = s / 2;
        haveRtt_ = true;
    } else {
        rttVarUs_ = 0.75 * rttVarUs_ + 0.25 * std::abs(srttUs_ - s);
        srttUs_ = 0.875 * srttUs_ + 0.125 * s;
        jitterUs_ += (std::abs(s - latestRttUs_) - jitterUs_) / 16.0;
    }
    latestRttUs_ = s;
}

bool Connection::on_ack(const wire::Frame& f, u64 nowUs) {
    if (f.largest >= nextCounter_) {
        fail("an acknowledgement of a datagram that was never sent");
        return false;
    }
    const bool limited = double(inFlight_) * 2 >= cwnd_;
    u64 ackedBytes = 0;
    const std::size_t waiting = sent_.size();
    for (auto it = sent_.begin(); it != sent_.end() && it->counter <= f.largest;) {
        const u64 age = f.largest - it->counter;
        bool acked = age == 0;
        if (!acked && age - 1 < f.bits.size() * 8) acked = (f.bits[std::size_t((age - 1) / 8)] >> ((age - 1) % 8)) & 1u;
        if (!acked) {
            ++it;
            continue;
        }
        if (age == 0) {
            const u64 elapsed = nowUs - it->sentUs;
            rtt_sample(elapsed - std::min<u64>(elapsed, f.ackDelayUs));
        }
        for (const Pending& p : it->reliable) {
            OutMessage& m = *p.message;
            if (m.acked[p.index]) continue;
            m.acked[p.index] = true;
            if (++m.ackedCount == m.fragments) {
                outStreams_[stream_of(u8(m.delivery), m.channel)].unacked.erase(m.seq);
                finish(m);
            }
        }
        if (it->probeMtu != 0) {
            mtu_ = std::max(mtu_, it->probeMtu);
            probeOut_ = false;
            probeStep_ = u8(std::size(kProbeSizes));
        } else {
            inFlight_ -= std::min<u64>(inFlight_, it->bytes);
            ackedBytes += it->bytes;
        }
        if (it->epoch == sendEpoch_) epochAcked_ = true;
        probeTimeouts_ = 0;
        if (it->bytes >= smallestLargeLost_) largeLosses_ = 0;  // the path still passes that size
        it = sent_.erase(it);
    }
    if (sent_.size() != waiting) awaitingUs_ = sent_.empty() ? 0 : nowUs;
    largestAcked_ = anyAcked_ ? std::max(largestAcked_, f.largest) : f.largest;
    anyAcked_ = true;
    if (ackedBytes != 0 && limited) {
        if (cwnd_ < ssthresh_)
            cwnd_ += double(ackedBytes);
        else
            cwnd_ += double(wire::kBaseMtu) * double(ackedBytes) / cwnd_;
        cwnd_ = std::min(cwnd_, kMaxWindow);
    }
    detect_losses(nowUs);
    return true;
}

void Connection::lost(Sent& packet, u64 nowUs) {
    if (packet.probeMtu != 0) {
        // Not congestion. Two tries of a size, then the next one down.
        probeOut_ = false;
        if (++probeTries_ >= 2) {
            probeTries_ = 0;
            ++probeStep_;
        }
        return;
    }
    ++counters_.packetsLost;
    inFlight_ -= std::min<u64>(inFlight_, packet.bytes);
    // A path that stopped passing large datagrams may still pass the small ones, so acknowledgements of those say
    // nothing: large losses are counted apart, once per round trip (a full queue drops a burst at once).
    if (packet.bytes > wire::kBaseMtu && mtu_ > wire::kBaseMtu) {
        smallestLargeLost_ = largeLosses_ == 0 ? packet.bytes : std::min(smallestLargeLost_, packet.bytes);
        if (largeLosses_ == 0 || packet.sentUs >= largeLossUs_) {
            largeLossUs_ = nowUs;
            if (++largeLosses_ >= kLargeLossLimit) {
                mtu_ = u16(wire::kBaseMtu);
                largeLosses_ = 0;
            }
        }
    }
    // Back to the front of its queue, oldest first.
    for (auto it = packet.reliable.rbegin(); it != packet.reliable.rend(); ++it)
        if (!it->message->acked[it->index]) queue_of(*it->message).push_front(*it);
    // One reduction per round trip.
    if (!anyRecovery_ || packet.sentUs > recoveryStartUs_) {
        ssthresh_ = std::max(cwnd_ * 0.7, kMinWindow);
        cwnd_ = ssthresh_;
        recoveryStartUs_ = nowUs;
        anyRecovery_ = true;
    }
}

void Connection::detect_losses(u64 nowUs) {
    if (!anyAcked_) return;
    const u64 delay = u64(1.125 * std::max(srttUs_, latestRttUs_)) + 5'000;
    // Newest first, so that the queue keeps the oldest at its front.
    for (std::size_t i = sent_.size(); i-- > 0;) {
        Sent& p = sent_[i];
        if (p.counter >= largestAcked_) continue;
        if (largestAcked_ - p.counter >= 3 || p.sentUs + delay <= nowUs) {
            lost(p, nowUs);
            sent_.erase(sent_.begin() + static_cast<std::ptrdiff_t>(i));
        }
    }
}

u64 Connection::probe_timeout() const {
    const u64 base = u64(srttUs_ + std::max(4 * rttVarUs_, 1000.0)) + kPeerAckDelayUs;
    return std::min<u64>(base << std::min<u32>(probeTimeouts_, 6), 2'000'000);
}

// ---- sending -------------------------------------------------------------------------------------------------------

Result<void> Connection::send(std::span<const u8> data, const SendOptions& options, u64 nowUs) {
    if (dead_ || closing_) return make_error("net: the connection is closing");
    if (data.size() > kMaxMessageBytes)
        return make_error("net: a message of " + std::to_string(data.size()) + " bytes",
                          "The limit is 1 MiB (1048576 bytes); send it in parts.");
    if (options.channel >= kChannels || options.priority >= kPriorities || u8(options.delivery) > 3)
        return make_error("net: channel is 0..7, priority 0..3 and delivery one of the four");
    const std::size_t charge = std::max(data.size(), kMessageCharge);
    if (queuedCharge_ + charge > config_.maxQueuedBytes)
        return make_error("net: the send queue is full (" + std::to_string(queuedBytes_) + " bytes waiting)",
                          "Send less, or wait while pressure() is high.");
    auto m = std::make_shared<OutMessage>();
    m->delivery = options.delivery;
    m->channel = options.channel;
    m->priority = options.priority;
    m->queuedUs = nowUs;
    m->data.assign(data.begin(), data.end());
    m->fragments =
        u16(data.size() <= wire::kFragmentBytes ? 1 : (data.size() + wire::kFragmentBytes - 1) / wire::kFragmentBytes);
    OutStream& s = outStreams_[stream_of(u8(m->delivery), m->channel)];
    m->seq = s.nextSeq++;
    if (is_reliable(m->delivery)) {
        m->offset = reliableOffset_;
        reliableOffset_ += data.size();
        m->acked.assign(m->fragments, false);
        s.unacked.emplace(m->seq, m);
    } else if (m->delivery == Delivery::UnreliableSequenced) {
        latestSequencedOut_[m->channel] = m->seq;
    }
    queuedBytes_ += data.size();
    queuedCharge_ += charge;
    for (u16 i = 0; i < m->fragments; ++i) queue_of(*m).push_back(Pending{m, i});
    return {};
}

void Connection::finish(OutMessage& m) {
    if (m.done) return;
    m.done = true;
    queuedBytes_ -= std::min(queuedBytes_, m.data.size());
    queuedCharge_ -= std::min(queuedCharge_, std::max(m.data.size(), kMessageCharge));
}

bool Connection::window_blocks(const OutMessage& m) const {
    const OutStream& s = outStreams_[stream_of(u8(m.delivery), m.channel)];
    if (!s.unacked.empty() && m.seq - s.unacked.begin()->first >= kWindowMessages) return true;
    u64 oldest = m.offset;
    for (const OutStream& other : outStreams_)
        if (!other.unacked.empty()) oldest = std::min(oldest, other.unacked.begin()->second->offset);
    return m.offset + m.data.size() - oldest > kWindowBytes;
}

void Connection::write_ack(std::vector<u8>& frames, u64 nowUs) {
    wire::Writer w{frames};
    u8 bits[wire::kMaxAckBytes] = {};
    std::size_t used = 0;
    for (u64 i = 0; i < wire::kMaxAckBytes * 8; ++i) {
        if (i + 1 > highest_ || !window_bit(window_, i + 1)) continue;
        bits[i / 8] = u8(bits[i / 8] | (1u << (i % 8)));
        used = std::size_t(i / 8) + 1;
    }
    w.u8_(wire::kAck);
    w.u64_(highest_);
    w.u32_(u32(std::min<u64>(nowUs - highestReceivedUs_, 1'000'000)));
    w.u8_(u8(used));
    w.bytes(std::span<const u8>(bits, used));
    ackPending_ = false;
    elicitingSinceAck_ = 0;
}

u64 Connection::seal(const std::vector<u8>& frames, u64 nowUs, Sender& out, std::size_t padTo) {
    const u64 counter = nextCounter_++;
    plain_.assign(frames.begin(), frames.end());
    if (padTo > plain_.size() + wire::kDataOverhead) plain_.resize(padTo - wire::kDataOverhead, wire::kPadding);
    std::vector<u8> datagram;
    datagram.reserve(plain_.size() + wire::kDataOverhead);
    wire::Writer w{datagram};
    w.u8_(u8(wire::kData | ((sendEpoch_ & 1u) != 0 ? wire::kKeyPhase : 0)));
    w.u64_(counter);
    const auto sealed = crypto::aead_seal(sendKey_, nonce_of(counter), datagram, plain_);
    if (!sealed.ok()) return counter;
    w.bytes(*sealed);
    out.datagram(datagram);
    ++counters_.packetsSent;
    counters_.bytesSent += datagram.size();
    lastSentUs_ = nowUs;
    ++sentInEpoch_;
    return counter;
}

bool Connection::sent_and_received_close(u64 nowUs, Sender& out) {
    bool flushed = true;
    for (const OutStream& s : outStreams_) flushed = flushed && s.unacked.empty();
    if (!flushed && nowUs < closeDeadlineUs_) return false;
    if (nowUs >= nextCloseUs_) {
        if (closeSends_ == kCloseSends) {
            die(DisconnectReason::Local, closeText_);
        } else {
            ++closeSends_;
            nextCloseUs_ = nowUs + kCloseRepeatUs;
            if (receivedAny_) {
                std::vector<u8> ack;
                write_ack(ack, nowUs);
                seal(ack, nowUs, out, 0);
            }
            abort(DisconnectReason::Remote, closeText_, nowUs, out);
        }
    }
    return true;
}

void Connection::close(std::string_view text, u64 nowUs) {
    if (dead_ || closing_) return;
    closing_ = true;
    closeDeadlineUs_ = nowUs + kCloseFlushUs;
    closeText_ = std::string(text.substr(0, wire::kMaxCloseText));
}

void Connection::update(u64 nowUs, Sender& out) {
    if (dead_) return;
    if (nowUs - lastReceivedUs_ >= config_.timeoutUs) {
        die(DisconnectReason::Timeout, "nothing heard from the peer");
        return;
    }
    detect_losses(nowUs);
    // Nothing acknowledged for a probe timeout: take the oldest for lost and send something whatever the window says.
    if (!sent_.empty() && nowUs - lastElicitingUs_ >= probe_timeout()) {
        lost(sent_.front(), nowUs);
        sent_.pop_front();
        ++probeTimeouts_;
        sendProbe_ = true;
        if (probeTimeouts_ >= 3) mtu_ = u16(wire::kBaseMtu);  // a path that stopped passing large datagrams
    }
    if (closing_ && sent_and_received_close(nowUs, out)) return;

    // Keys: only after the peer has acknowledged one of this epoch, so it is never more than one step behind.
    if (sentInEpoch_ >= config_.rekeyAfterPackets && epochAcked_) {
        sendKey_ = next_key(sendKey_);
        ++sendEpoch_;
        sentInEpoch_ = 0;
        epochAcked_ = false;
    }

    const double rate = std::max(cwnd_ / std::max(srttUs_, 1000.0) * 1e6 * 1.25, kMinPacedRate);
    const double burst = std::max(cwnd_ / 2, 16.0 * double(mtu_));
    tokens_ = std::min(burst, tokens_ + rate * double(nowUs - pacedUs_) / 1e6);
    pacedUs_ = nowUs;

    const bool keepAlive = nowUs - lastSentUs_ >= config_.keepAliveUs ||
                           (confirming_ && !heard_ && (nextCounter_ == 0 || nowUs - lastSentUs_ >= 200'000));
    bool pingDue = keepAlive;

    for (int n = 0; n < kMaxDatagramsPerUpdate; ++n) {
        std::vector<u8> frames;
        wire::Writer w{frames};
        if (ackPending_) write_ack(frames, nowUs);
        const u16 largest = limit_ != 0 ? std::min(mtu_, limit_) : mtu_;
        const std::size_t budget = std::size_t(largest) - wire::kDataOverhead;
        const bool open = sendProbe_ || ((inFlight_ == 0 || double(inFlight_ + mtu_) <= cwnd_) && tokens_ > 0);
        bool eliciting = false;
        std::vector<Pending> carried;
        bool noRoom = false;  // something waits that did not fit beside the acknowledgement
        if (!signalsOut_.empty() && frames.size() + 3 + signalsOut_.front().size() <= budget) {
            w.u8_(wire::kSignal);
            w.u16_(u16(signalsOut_.front().size()));
            w.bytes(signalsOut_.front());
            signalsOut_.pop_front();
            eliciting = true;
        }
        // From the highest priority down. Within one, the reliable and the unreliable queue take turns to go first:
        // neither a large transfer makes the messages that may be lost wait until they are stale, nor a stream of those
        // that fills the link stops the transfer for ever.
        for (int k = 0; k < 2 * kPriorities && open; ++k) {
            const int priority = kPriorities - 1 - k / 2;
            const bool reliableQueue = (k % 2 == 0) == reliableFirst_;
            std::deque<Pending>& queue = queues_[std::size_t(priority) * 2 + (reliableQueue ? 0 : 1)];
            while (!queue.empty()) {
                const Pending& head = queue.front();
                OutMessage& m = *head.message;
                const bool reliable = is_reliable(m.delivery);
                const bool stale =
                    reliable ? m.acked[head.index]
                             : nowUs - m.queuedUs > kUnreliableLifeUs || (m.delivery == Delivery::UnreliableSequenced &&
                                                                          m.seq < latestSequencedOut_[m.channel]);
                if (stale) {
                    if (!reliable) finish(m);
                    queue.pop_front();
                    continue;
                }
                const std::size_t at = std::size_t(head.index) * wire::kFragmentBytes;
                const std::size_t size = std::min(m.data.size() - at, wire::kFragmentBytes);
                const bool fragment = m.fragments > 1;
                if (frames.size() + size + (fragment ? 12 : 8) > budget) {
                    noRoom = true;
                    break;
                }
                if (reliable && window_blocks(m)) break;
                w.u8_(u8((fragment ? wire::kFragment : wire::kMessage) + u8(m.delivery)));
                w.u8_(m.channel);
                w.u32_(u32(m.seq));
                if (fragment) {
                    w.u16_(head.index);
                    w.u16_(m.fragments);
                }
                w.u16_(u16(size));
                w.bytes(std::span<const u8>(m.data).subspan(at, size));
                eliciting = true;
                if (reliable)
                    carried.push_back(head);
                else if (head.index + 1 == m.fragments)
                    finish(m);
                queue.pop_front();
            }
        }
        if (eliciting) reliableFirst_ = !reliableFirst_;
        if (!eliciting && (pingDue || sendProbe_)) {
            w.u8_(wire::kPing);
            eliciting = true;
        }
        if (frames.empty()) break;
        const u64 epoch = sendEpoch_;
        const u64 before = counters_.bytesSent;
        const u64 counter = seal(frames, nowUs, out, 0);
        pingDue = false;
        sendProbe_ = false;
        if (!eliciting) {  // only the acknowledgement
            if (noRoom) continue;
            break;
        }
        Sent record;
        record.counter = counter;
        record.sentUs = nowUs;
        record.bytes = u32(counters_.bytesSent - before);
        record.epoch = u32(epoch);
        record.reliable = std::move(carried);
        inFlight_ += record.bytes;
        tokens_ -= double(record.bytes);
        lastElicitingUs_ = nowUs;
        sent_.push_back(std::move(record));
        if (awaitingUs_ == 0) awaitingUs_ = nowUs;
    }

    if (haveRtt_ && !probeOut_ && !closing_ && probeStep_ < std::size(kProbeSizes) &&
        (limit_ == 0 || kProbeSizes[probeStep_] <= limit_)) {
        const u16 size = kProbeSizes[probeStep_];
        const std::vector<u8> frames{wire::kPing};
        const u64 counter = seal(frames, nowUs, out, size);
        Sent record;
        record.counter = counter;
        record.sentUs = nowUs;
        record.bytes = size;
        record.epoch = sendEpoch_;
        record.probeMtu = size;
        sent_.push_back(std::move(record));
        if (awaitingUs_ == 0) awaitingUs_ = nowUs;
        lastElicitingUs_ = nowUs;
        probeOut_ = true;
    }
}

PeerStats Connection::stats(u64 nowUs) const {
    PeerStats s = counters_;
    s.rttMs = haveRtt_ ? srttUs_ / 1000.0 : 0;
    s.jitterMs = jitterUs_ / 1000.0;
    s.lossPercent = s.packetsSent != 0 ? 100.0 * double(s.packetsLost) / double(s.packetsSent) : 0;
    s.queuedBytes = queuedBytes_;
    s.inFlightBytes = inFlight_;
    s.congestionWindowBytes = u64(cwnd_);
    s.mtu = mtu_;
    s.connectedSeconds = double(nowUs - startUs_) / 1e6;
    return s;
}

double Connection::pressure() const {
    return config_.maxQueuedBytes == 0 ? 1.0 : std::min(1.0, double(queuedCharge_) / double(config_.maxQueuedBytes));
}

}  // namespace fa::net
