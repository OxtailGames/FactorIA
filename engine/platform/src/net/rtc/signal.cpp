// The signalling format (signal.h).
#include "signal.h"

#include <algorithm>

namespace fa::net::rtc {

namespace {

bool alphanumeric(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9'); }
// The characters of ICE (RFC 8839); browsers also use '-', '_' and '='.
bool credential(char c) { return alphanumeric(c) || c == '+' || c == '/' || c == '-' || c == '_' || c == '='; }
bool host_char(char c) { return alphanumeric(c) || c == '.' || c == ':' || c == '-'; }

struct Reader {
    ByteView in;
    bool ok = true;

    std::uint8_t byte() {
        if (in.empty()) {
            ok = false;
            return 0;
        }
        const std::uint8_t v = in.front();
        in = in.subspan(1);
        return v;
    }
    ByteView take(std::size_t n) {
        if (!ok || n > in.size()) {
            ok = false;
            return {};
        }
        const ByteView out = in.first(n);
        in = in.subspan(n);
        return out;
    }
    std::string_view text(std::size_t atMost, bool (*allowed)(char)) {
        const std::size_t n = byte();
        const ByteView raw = take(n);
        const std::string_view out(reinterpret_cast<const char*>(raw.data()), raw.size());
        if (n == 0 || n > atMost || !std::all_of(out.begin(), out.end(), allowed)) ok = false;
        return out;
    }
};

void put_text(Bytes& out, std::string_view text, std::size_t atMost) {
    const std::size_t n = std::min(text.size(), atMost);
    out.push_back(static_cast<std::uint8_t>(n));
    for (std::size_t i = 0; i < n; ++i) out.push_back(static_cast<std::uint8_t>(text[i]));
}

}  // namespace

std::optional<Signal> parse_signal(ByteView bytes) {
    if (bytes.size() > kSignalMaxBytes) return std::nullopt;
    Reader r{bytes};
    Signal s;
    if (r.byte() != 1) return std::nullopt;
    const std::uint8_t kind = r.byte();
    if (kind < 1 || kind > 3) return std::nullopt;
    s.kind = static_cast<SignalKind>(kind);
    if (s.kind != SignalKind::Candidates) {
        const std::uint8_t setup = r.byte();
        if (setup < 1 || setup > 3) return std::nullopt;
        s.setup = static_cast<Setup>(setup);
        s.ufrag = r.text(kSignalUfrag, credential);
        s.password = r.text(kSignalPassword, credential);
        const ByteView print = r.take(s.fingerprint.size());
        std::copy(print.begin(), print.end(), s.fingerprint.begin());
    }
    const std::size_t count = r.byte();
    if (!r.ok || count > kSignalCandidates) return std::nullopt;
    for (std::size_t i = 0; i < count && r.ok; ++i) {
        SignalCandidate& c = s.candidates[i];
        c.type = r.byte();
        c.host = r.text(kSignalHost, host_char);
        const std::uint32_t high = r.byte();
        c.port = static_cast<std::uint16_t>((high << 8) | r.byte());
        if (c.type > 2) r.ok = false;
    }
    s.count = count;
    if (!r.ok || !r.in.empty()) return std::nullopt;
    return s;
}

Bytes encode_signal(const Signal& s) {
    Bytes out{1, static_cast<std::uint8_t>(s.kind)};
    if (s.kind != SignalKind::Candidates) {
        out.push_back(static_cast<std::uint8_t>(s.setup));
        put_text(out, s.ufrag, kSignalUfrag);
        put_text(out, s.password, kSignalPassword);
        out.insert(out.end(), s.fingerprint.begin(), s.fingerprint.end());
    }
    const std::size_t count = std::min(s.count, kSignalCandidates);
    out.push_back(static_cast<std::uint8_t>(count));
    for (std::size_t i = 0; i < count; ++i) {
        const SignalCandidate& c = s.candidates[i];
        out.push_back(c.type);
        put_text(out, c.host, kSignalHost);
        out.push_back(static_cast<std::uint8_t>(c.port >> 8));
        out.push_back(static_cast<std::uint8_t>(c.port));
    }
    return out;
}

}  // namespace fa::net::rtc
