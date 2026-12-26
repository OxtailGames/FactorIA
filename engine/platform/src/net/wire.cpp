#include "wire.h"

#include "fa/core/strings.h"
#include "fa/platform/net/transport.h"

namespace fa::net::wire {

bool decode_handshake(std::span<const u8> datagram, Handshake& m) {
    Reader in{datagram};
    m = Handshake{};
    m.type = in.u8_();
    if (in.u32_() != kMagic) return false;
    m.protocol = in.u16_();
    in.into(m.clientNonce);
    switch (m.type) {
        case kHello:
        case kConnect:
            if (datagram.size() < kPaddedHandshake) return false;
            m.gameVersion = in.text(kMaxVersionBytes);
            if (m.protocol == kProtocolVersion) {
                if (m.type == kConnect) {
                    m.slot = in.u32_();
                    in.into(m.cookie);
                }
                in.into(m.ephemeral);
                // The last byte of the padding, which an older end leaves at zero and does not read.
                m.features = datagram[kPaddedHandshake - 1];
            }
            break;
        case kChallenge:
            m.slot = in.u32_();
            in.into(m.cookie);
            break;
        case kAccept:
            in.into(m.ephemeral);
            in.into(m.identity);
            in.into(m.signature);
            if (in.ok && in.left() > 0) m.features = in.u8_();  // an older client ignores it
            break;
        case kReject:
            m.code = in.u8_();
            m.gameVersion = in.text(kMaxVersionBytes);
            break;
        default: return false;
    }
    return in.ok;
}

void encode_handshake(const Handshake& m, std::vector<u8>& out) {
    out.clear();
    Writer w{out};
    w.u8_(m.type);
    w.u32_(kMagic);
    w.u16_(m.protocol);
    w.bytes(m.clientNonce);
    switch (m.type) {
        case kHello:
        case kConnect:
            w.text(m.gameVersion);
            if (m.type == kConnect) {
                w.u32_(m.slot);
                w.bytes(m.cookie);
            }
            w.bytes(m.ephemeral);
            if (out.size() < kPaddedHandshake) out.resize(kPaddedHandshake, 0);
            out[kPaddedHandshake - 1] = m.features;
            break;
        case kChallenge:
            w.u32_(m.slot);
            w.bytes(m.cookie);
            break;
        case kAccept:
            w.bytes(m.ephemeral);
            w.bytes(m.identity);
            w.bytes(m.signature);
            if (m.features != 0) w.u8_(m.features);
            break;
        case kReject:
            w.u8_(m.code);
            w.text(m.gameVersion);
            break;
        default: break;
    }
}

Parsed parse_frame(Reader& in, Frame& f) {
    if (!in.ok) return Parsed::Bad;
    if (in.left() == 0) return Parsed::End;
    f = Frame{};
    const u8 type = in.u8_();
    if (type == kPadding) return Parsed::End;
    if (type == kPing) {
        f.type = kPing;
    } else if (type == kAck) {
        f.type = kAck;
        f.largest = in.u64_();
        f.ackDelayUs = in.u32_();
        const std::size_t n = in.u8_();
        if (n > kMaxAckBytes) return Parsed::Bad;
        f.bits = in.take(n);
    } else if (type == kClose) {
        f.type = kClose;
        f.code = in.u8_();
        const std::size_t n = in.u8_();
        if (n > kMaxCloseText) return Parsed::Bad;
        f.data = in.take(n);
    } else if (type == kSignal) {
        f.type = kSignal;
        const std::size_t n = in.u16_();
        if (n == 0 || n > kMaxSignal) return Parsed::Bad;
        f.data = in.take(n);
    } else if (type >= kMessage && type < kFragment + 4) {
        const bool fragment = type >= kFragment;
        f.type = fragment ? kFragment : kMessage;
        f.delivery = u8(type - f.type);
        f.channel = in.u8_();
        if (f.channel >= kChannels) return Parsed::Bad;
        f.seq = in.u32_();
        if (fragment) {
            f.index = in.u16_();
            f.count = in.u16_();
            if (f.count < 2 || f.count > kMaxFragments || f.index >= f.count) return Parsed::Bad;
        }
        const std::size_t n = in.u16_();
        if (n > kFragmentBytes) return Parsed::Bad;
        // Every fragment but the last is full, so the receiver knows where each one goes.
        if (fragment && (n == 0 || (f.index + 1 < f.count && n != kFragmentBytes))) return Parsed::Bad;
        f.data = in.take(n);
    } else {
        return Parsed::Bad;
    }
    return in.ok ? Parsed::Frame : Parsed::Bad;
}

std::string printable_text(std::string_view text) {
    std::string out;
    out.reserve(text.size());
    for (std::size_t i = 0; i < text.size();) {
        const u8 lead = u8(text[i]);
        const std::size_t length = lead < 0x80 ? 1 : lead >= 0xF0 ? 4 : lead >= 0xE0 ? 3 : 2;
        const std::string_view one = text.substr(i, length);
        if (one.size() != length || !is_valid_utf8(one)) {
            out += "\xEF\xBF\xBD";  // U+FFFD
            ++i;
            continue;
        }
        const bool control =
            (length == 1 && (lead < 0x20 || lead == 0x7F)) || (length == 2 && lead == 0xC2 && u8(one[1]) < 0xA0);
        if (!control) out += one;
        i += length;
    }
    return out;
}

}  // namespace fa::net::wire
