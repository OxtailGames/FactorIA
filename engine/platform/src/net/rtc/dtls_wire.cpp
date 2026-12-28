// DTLS byte formats (dtls_wire.h).
#include "dtls_wire.h"

#include <algorithm>

namespace fa::net::rtc {

namespace {

struct Reader {
    ByteView in;
    bool ok = true;

    ByteView take(std::size_t n) {
        if (!ok || n > in.size()) {
            ok = false;
            return {};
        }
        const ByteView out = in.first(n);
        in = in.subspan(n);
        return out;
    }
    std::uint32_t number(std::size_t bytes) {
        std::uint32_t v = 0;
        for (const std::uint8_t b : take(bytes)) v = (v << 8) | b;
        return v;
    }
    std::uint8_t u8_() { return static_cast<std::uint8_t>(number(1)); }
    std::uint16_t u16_() { return static_cast<std::uint16_t>(number(2)); }
    ByteView vector(std::size_t lengthBytes) { return take(number(lengthBytes)); }
    bool done() const { return ok && in.empty(); }
};

}  // namespace

std::optional<DtlsRecord> parse_dtls_record(ByteView datagram, std::size_t& used) {
    Reader r{datagram};
    DtlsRecord record;
    record.type = r.u8_();
    record.version = r.u16_();
    record.epoch = r.u16_();
    for (const std::uint8_t b : r.take(6)) record.sequence = (record.sequence << 8) | b;
    record.fragment = r.vector(2);
    if (!r.ok || record.type < kDtlsChangeCipherSpec || record.type > kDtlsData ||
        (record.version != kDtls10 && record.version != kDtls12))
        return std::nullopt;
    used = kDtlsRecordHeader + record.fragment.size();
    return record;
}

void write_dtls_record(Bytes& out, std::uint8_t type, std::uint16_t epoch, std::uint64_t sequence, ByteView fragment) {
    DtlsWriter w;
    w.out.swap(out);
    w.u8_(type);
    w.u16_(kDtls12);
    w.u16_(epoch);
    w.u16_(static_cast<std::uint32_t>(sequence >> 32));
    w.u16_(static_cast<std::uint32_t>(sequence >> 16));
    w.u16_(static_cast<std::uint32_t>(sequence));
    w.vector16(fragment);
    out.swap(w.out);
}

std::optional<DtlsFragment> parse_dtls_fragment(ByteView bytes, std::size_t& used) {
    Reader r{bytes};
    DtlsFragment f;
    f.type = r.u8_();
    f.length = r.number(3);
    f.sequence = r.u16_();
    f.offset = r.number(3);
    f.data = r.vector(3);
    if (!r.ok || f.offset > f.length || f.data.size() > f.length - f.offset) return std::nullopt;
    used = kDtlsHandshakeHeader + f.data.size();
    return f;
}

Bytes dtls_handshake_message(std::uint8_t type, std::uint16_t sequence, ByteView body) {
    // Sized first and written in place: GCC 14 takes a byte pushed after a reserve() for a wrong delete.
    const std::uint32_t size = static_cast<std::uint32_t>(body.size());
    Bytes out(kDtlsHandshakeHeader + body.size());
    out[0] = type;
    out[1] = out[9] = static_cast<std::uint8_t>(size >> 16);
    out[2] = out[10] = static_cast<std::uint8_t>(size >> 8);
    out[3] = out[11] = static_cast<std::uint8_t>(size);
    out[4] = static_cast<std::uint8_t>(sequence >> 8);
    out[5] = static_cast<std::uint8_t>(sequence);
    // 6 to 8, the offset of the fragment: 0.
    std::copy(body.begin(), body.end(), out.begin() + std::ptrdiff_t(kDtlsHandshakeHeader));
    return out;
}

std::optional<ClientHello> parse_client_hello(ByteView body) {
    Reader r{body};
    ClientHello h;
    h.version = r.u16_();
    h.random = r.take(32);
    h.sessionId = r.vector(1);
    h.cookie = r.vector(1);
    h.cipherSuites = r.vector(2);
    h.compression = r.vector(1);
    if (!r.ok || h.sessionId.size() > 32 || h.cipherSuites.size() % 2 != 0) return std::nullopt;
    for (std::size_t i = 0; i + 1 < h.cipherSuites.size(); i += 2)  // the SCSV of RFC 5746
        if (h.cipherSuites[i] == 0 && h.cipherSuites[i + 1] == 0xff) h.secureRenegotiation = true;
    if (r.in.empty()) return h;
    Reader e{r.vector(2)};
    if (!r.done()) return std::nullopt;
    while (e.ok && !e.in.empty()) {
        const std::uint16_t type = e.u16_();
        Reader value{e.vector(2)};
        if (!e.ok) return std::nullopt;
        if (type == 10) h.groups = value.vector(2);
        if (type == 13) h.signatureAlgorithms = value.vector(2);
        if (type == 23) h.extendedMasterSecret = true;
        if (type == 0xff01) {
            h.secureRenegotiation = true;
            if (!value.vector(1).empty()) return std::nullopt;  // there is no connection to renegotiate
        }
        if (!value.ok) return std::nullopt;
    }
    return h;
}

std::optional<ServerHello> parse_server_hello(ByteView body) {
    Reader r{body};
    ServerHello h;
    h.version = r.u16_();
    h.random = r.take(32);
    r.vector(1);
    h.cipherSuite = r.u16_();
    h.compression = r.u8_();
    if (!r.ok) return std::nullopt;
    if (r.in.empty()) return h;
    Reader e{r.vector(2)};
    if (!r.done()) return std::nullopt;
    while (e.ok && !e.in.empty()) {
        const std::uint16_t type = e.u16_();
        Reader value{e.vector(2)};
        if (type == 23) h.extendedMasterSecret = true;
        // RFC 5746, 3.4: anything but an empty renegotiation_info in a first handshake ends it.
        if (type == 0xff01 && (!value.vector(1).empty() || !value.done())) return std::nullopt;
    }
    if (!e.ok) return std::nullopt;
    return h;
}

std::optional<ByteView> parse_hello_verify(ByteView body) {
    Reader r{body};
    r.u16_();
    const ByteView cookie = r.vector(1);
    if (!r.done()) return std::nullopt;
    return cookie;
}

std::optional<ByteView> parse_certificate_message(ByteView body) {
    Reader r{body};
    Reader list{r.vector(3)};
    if (!r.done()) return std::nullopt;
    const ByteView first = list.vector(3);
    if (!list.ok || first.empty()) return std::nullopt;
    return first;
}

std::optional<ServerKeyExchange> parse_server_key_exchange(ByteView body) {
    Reader r{body};
    ServerKeyExchange k;
    const std::uint8_t curveType = r.u8_();
    k.group = r.u16_();
    k.publicKey = r.vector(1);
    if (!r.ok || curveType != 3) return std::nullopt;
    k.params = body.first(body.size() - r.in.size());
    k.signatureAlgorithm = r.u16_();
    k.signature = r.vector(2);
    if (!r.done()) return std::nullopt;
    return k;
}

std::optional<ByteView> parse_client_key_exchange(ByteView body) {
    Reader r{body};
    const ByteView key = r.vector(1);
    if (!r.done() || key.empty()) return std::nullopt;
    return key;
}

std::optional<CertificateVerify> parse_certificate_verify(ByteView body) {
    Reader r{body};
    CertificateVerify v;
    v.signatureAlgorithm = r.u16_();
    v.signature = r.vector(2);
    if (!r.done()) return std::nullopt;
    return v;
}

bool dtls_list_has(ByteView list, std::uint16_t value) {
    for (std::size_t i = 0; i + 1 < list.size(); i += 2)
        if (((list[i] << 8) | list[i + 1]) == value) return true;
    return false;
}

}  // namespace fa::net::rtc
