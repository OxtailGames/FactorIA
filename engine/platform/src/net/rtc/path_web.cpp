// The web WebRTC path (path.h): the browser's RTCPeerConnection and one negotiated RTCDataChannel, unordered and never
// retransmitted. Like websocket_web.cpp the JavaScript keeps what happens in lists; nothing calls back into C++, the
// update of the transport asks. The SDP the browser wants is built here from signal.h's fields; the only SDP that is read
// is the browser's own.
#ifdef __EMSCRIPTEN__

#include <emscripten.h>

#include <algorithm>
#include <deque>
#include <string>

#include "path.h"
#include "signal.h"

// The JavaScript of EM_JS is not C++: clang-format must not touch it, and the empty string is written "" (see
// websocket_web.cpp).
// clang-format off
// servers: the ICE server URLs, one per line. Returns 0 when the browser has no WebRTC or refuses them.
EM_JS(int, fa_web_rtc_open, (int id, int offerer, const char* servers), {
    const all = (Module.faRtc = Module.faRtc || {});
    if (typeof RTCPeerConnection !== 'function') return 0;
    const urls = UTF8ToString(servers).split('\n').filter((u) => u.length > 0);
    const s = { inbox: [], candidates: [], pending: [], remote: false, local: "", gone: false };
    try {
        s.pc = new RTCPeerConnection({ iceServers: urls.length ? [{ urls: urls }] : [] });
        // The id is the SCTP stream, and the one a native peer sends on is 0 (sctp.cpp).
        s.dc = s.pc.createDataChannel('fa', { negotiated: true, id: 0, ordered: false, maxRetransmits: 0 });
    } catch (e) {
        if (s.pc) s.pc.close();
        return 0;
    }
    s.dc.binaryType = 'arraybuffer';
    s.dc.onmessage = (event) => {
        if (typeof event.data !== 'string' && s.inbox.length < 512) s.inbox.push(new Uint8Array(event.data));
    };
    s.dc.onclose = () => { s.gone = true; };
    s.pc.onconnectionstatechange = () => {
        const state = s.pc.connectionState;
        if (state === 'failed' || state === 'closed') s.gone = true;
    };
    s.pc.onicecandidate = (event) => {
        if (!event.candidate) return;
        // "candidate:foundation component transport priority address port typ type ..."
        const f = event.candidate.candidate.split(' ');
        if (f.length < 8 || f[2].toLowerCase() !== 'udp' || s.candidates.length >= 32) return;
        const type = f[7] === 'host' ? 0 : f[7] === 'relay' ? 2 : 1;
        s.candidates.push({ type: type, host: f[4], port: f[5] | 0 });
    };
    all[id] = s;
    if (offerer) {
        s.pc.createOffer().then((d) => s.pc.setLocalDescription(d))
            .then(() => { s.local = s.pc.localDescription.sdp; }).catch(() => { s.gone = true; });
    }
    return 1;
});
// The peer's offer or answer. An offer is answered.
EM_JS(void, fa_web_rtc_remote,
      (int id, int offer, const char* ufrag, const char* password, const char* fingerprint, const char* setup), {
    const s = Module.faRtc && Module.faRtc[id];
    if (!s) return;
    const sdp = ['v=0', 'o=- 1 1 IN IP4 127.0.0.1', 's=-', 't=0 0', 'a=group:BUNDLE 0',
        'm=application 9 UDP/DTLS/SCTP webrtc-datachannel', 'c=IN IP4 0.0.0.0', 'a=mid:0',
        'a=ice-ufrag:' + UTF8ToString(ufrag), 'a=ice-pwd:' + UTF8ToString(password),
        'a=fingerprint:sha-256 ' + UTF8ToString(fingerprint), 'a=setup:' + UTF8ToString(setup),
        'a=sctp-port:5000', 'a=max-message-size:262144', ""].join('\r\n');
    let done = s.pc.setRemoteDescription({ type: offer ? 'offer' : 'answer', sdp: sdp }).then(() => {
        s.remote = true;
        for (const c of s.pending) s.pc.addIceCandidate(c).catch(() => {});
        s.pending = [];
    });
    if (offer) {
        done = done.then(() => s.pc.createAnswer()).then((d) => s.pc.setLocalDescription(d))
            .then(() => { s.local = s.pc.localDescription.sdp; });
    }
    done.catch(() => { s.gone = true; });
});
EM_JS(void, fa_web_rtc_candidate, (int id, int type, const char* host, int port), {
    const s = Module.faRtc && Module.faRtc[id];
    if (!s || s.pending.length >= 32) return;
    const kind = type === 0 ? 'host' : type === 2 ? 'relay' : 'srflx';
    const priority = type === 0 ? 2130706431 : type === 2 ? 16777215 : 1694498815;
    const c = { candidate: 'candidate:' + (type + 1) + ' 1 udp ' + priority + ' ' + UTF8ToString(host) + ' ' + port +
                ' typ ' + kind, sdpMid: '0', sdpMLineIndex: 0 };
    if (s.remote) s.pc.addIceCandidate(c).catch(() => {});
    else s.pending.push(c);
});
// A value of the browser's own description, "" until there is one. which: 0 ufrag, 1 password, 2 fingerprint, 3 setup.
EM_JS(void, fa_web_rtc_local, (int id, int which, char* out, int capacity), {
    const s = Module.faRtc && Module.faRtc[id];
    const prefix = ['a=ice-ufrag:', 'a=ice-pwd:', 'a=fingerprint:sha-256 ', 'a=setup:'][which];
    let value = "";
    if (s) for (const line of s.local.split('\n')) if (line.startsWith(prefix)) { value = line.slice(prefix.length).trim(); break; }
    stringToUTF8(value, out, capacity);
});
// The local candidate `index`: its host into `out`; returns type * 65536 + port, -1 past the end.
EM_JS(int, fa_web_rtc_local_candidate, (int id, int index, char* out, int capacity), {
    const s = Module.faRtc && Module.faRtc[id];
    const c = s && s.candidates[index];
    if (!c) return -1;
    stringToUTF8(c.host, out, capacity);
    return c.type * 65536 + (c.port & 65535);
});
// 0 connecting, 1 open, 2 gone.
EM_JS(int, fa_web_rtc_state, (int id), {
    const s = Module.faRtc && Module.faRtc[id];
    if (!s || s.gone) return 2;
    return s.dc.readyState === 'open' ? 1 : 0;
});
// A datagram over what the channel may hold back is dropped, as a network does.
EM_JS(void, fa_web_rtc_send, (int id, const char* data, int length), {
    const s = Module.faRtc && Module.faRtc[id];
    if (!s || s.dc.readyState !== 'open' || s.dc.bufferedAmount > 65536) return;
    try { s.dc.send(HEAPU8.slice(data, data + length)); } catch (e) {}
});
// The size of the next datagram, -1 when there is none.
EM_JS(int, fa_web_rtc_next, (int id), {
    const s = Module.faRtc && Module.faRtc[id];
    return s && s.inbox.length ? s.inbox[0].length : -1;
});
EM_JS(void, fa_web_rtc_take, (int id, char* out, int capacity), {
    const data = Module.faRtc[id].inbox.shift();
    if (data.length <= capacity) HEAPU8.set(data, out);
});
EM_JS(void, fa_web_rtc_close, (int id), {
    const s = Module.faRtc && Module.faRtc[id];
    if (!s) return;
    s.dc.onmessage = s.dc.onclose = s.pc.onicecandidate = s.pc.onconnectionstatechange = null;
    try { s.dc.close(); s.pc.close(); } catch (e) {}
    delete Module.faRtc[id];
});
// clang-format on

namespace fa::net::rtc {

namespace {

constexpr std::uint64_t kSignalRepeatUs = 1'000'000;
constexpr int kLargestDatagram = 2048;

int g_lastId = 0;

std::string local_value(int id, int which) {
    char text[200] = {};
    fa_web_rtc_local(id, which, text, static_cast<int>(sizeof(text)));
    return text;
}

// "AB:CD:..." both ways.
std::string fingerprint_text(const std::array<std::uint8_t, 32>& print) {
    static constexpr char kHex[] = "0123456789ABCDEF";
    std::string out;
    for (const std::uint8_t b : print) {
        if (!out.empty()) out.push_back(':');
        out.push_back(kHex[b >> 4]);
        out.push_back(kHex[b & 15]);
    }
    return out;
}

bool fingerprint_bytes(std::string_view text, std::array<std::uint8_t, 32>& out) {
    const auto nibble = [](char c) {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        return c >= 'A' && c <= 'F' ? c - 'A' + 10 : -1;
    };
    if (text.size() != 95) return false;
    for (std::size_t i = 0; i < out.size(); ++i) {
        const int high = nibble(text[i * 3]), low = nibble(text[i * 3 + 1]);
        if (high < 0 || low < 0) return false;
        out[i] = static_cast<std::uint8_t>(high * 16 + low);
    }
    return true;
}

class WebPath final : public PeerPath {
public:
    WebPath(int id, bool offerer) : id_(id), offerer_(offerer) {}
    ~WebPath() override { fa_web_rtc_close(id_); }

    void signal(ByteView bytes, std::uint64_t) override {
        const auto s = parse_signal(bytes);
        if (!s) return;
        const bool offer = s->kind == SignalKind::Offer;
        const bool description = (offer && !offerer_) || (s->kind == SignalKind::Answer && offerer_);
        if (description && !remote_) {
            remote_ = true;
            static constexpr const char* kSetups[] = {"", "active", "passive", "actpass"};
            fa_web_rtc_remote(id_, offer ? 1 : 0, std::string(s->ufrag).c_str(), std::string(s->password).c_str(),
                              fingerprint_text(s->fingerprint).c_str(), kSetups[static_cast<int>(s->setup)]);
            if (!offer) {
                out_.clear();  // the offer has its answer
                repeat_ = false;
            }
        }
        if (offer && !offerer_) due_ = true;  // a repeated offer means the answer was lost
        if (!remote_) return;
        for (std::size_t i = 0; i < s->count; ++i) {
            const SignalCandidate& c = s->candidates[i];
            fa_web_rtc_candidate(id_, c.type, std::string(c.host).c_str(), c.port);
        }
    }

    bool next_signal(Bytes& out) override {
        if (due_ && !out_.empty()) {
            due_ = false;
            out = out_;
            return true;
        }
        if (extra_.empty()) return false;
        out = std::move(extra_.front());
        extra_.pop_front();
        return true;
    }

    void update(std::uint64_t nowUs) override {
        if (!started_) {
            started_ = true;
            updatedUs_ = nowUs;
        }
        if (!described_) describe(nowUs);
        if (described_) gather();
        if (repeat_ && nowUs >= signalAtUs_) {
            due_ = true;
            signalAtUs_ = nowUs + kSignalRepeatUs;
        }
        state_ = fa_web_rtc_state(id_);
        if (state_ == 1 && openedUs_ == 0) openedUs_ = std::max<std::uint64_t>(nowUs, 1);
        for (int size = fa_web_rtc_next(id_); size >= 0; size = fa_web_rtc_next(id_)) {
            Bytes data(static_cast<std::size_t>(std::min(size, kLargestDatagram)));
            fa_web_rtc_take(id_, reinterpret_cast<char*>(data.data()), static_cast<int>(data.size()));
            heardUs_ = nowUs;
            if (size <= kLargestDatagram && inbox_.size() < 512) inbox_.push_back(std::move(data));
        }
        if (state_ == 2) failed_ = true;
        // As path.cpp counts it: in steps, and for the end that answers from the offer on.
        if (openedUs_ == 0 && (offerer_ || remote_)) openingUs_ += std::min(nowUs - updatedUs_, kPathOpenStepUs);
        updatedUs_ = nowUs;
        if (openedUs_ == 0 && openingUs_ >= kPathOpenUs) failed_ = true;
        if (openedUs_ != 0 && nowUs - std::max(heardUs_, openedUs_) >= kPathSilentUs) failed_ = true;
    }

    bool send(ByteView datagram, std::uint64_t nowUs) override {
        if (!usable(nowUs) || datagram.size() > kPathDatagram) return false;
        probe(datagram, nowUs);
        return true;
    }

    void probe(ByteView datagram, std::uint64_t) override {
        if (!open() || datagram.size() > kPathDatagram) return;
        fa_web_rtc_send(id_, reinterpret_cast<const char*>(datagram.data()), static_cast<int>(datagram.size()));
    }

    bool receive(Bytes& out) override {
        if (inbox_.empty()) return false;
        out = std::move(inbox_.front());
        inbox_.pop_front();
        return true;
    }

    bool open() const override { return state_ == 1 && openedUs_ != 0 && !failed_; }
    bool usable(std::uint64_t nowUs) const override {
        return open() && nowUs - std::max(heardUs_, openedUs_) < kPathFreshUs;
    }
    bool failed() const override { return failed_; }

private:
    Signal candidates_from(SignalKind kind, int from, int& end, std::deque<std::string>& hosts) const {
        Signal s;
        s.kind = kind;
        end = from;
        char host[kSignalHost + 1] = {};
        while (s.count < kSignalCandidates) {
            const int packed = fa_web_rtc_local_candidate(id_, end, host, static_cast<int>(sizeof(host)));
            if (packed < 0) break;
            ++end;
            hosts.emplace_back(host);
            s.candidates[s.count++] = {static_cast<std::uint8_t>(packed >> 16), hosts.back(),
                                       static_cast<std::uint16_t>(packed & 0xffff)};
        }
        return s;
    }

    // The offer or answer, once the browser has made it.
    void describe(std::uint64_t nowUs) {
        const std::string ufrag = local_value(id_, 0), password = local_value(id_, 1), print = local_value(id_, 2),
                          setup = local_value(id_, 3);
        std::array<std::uint8_t, 32> bytes{};
        if (ufrag.empty() || password.empty() || !fingerprint_bytes(print, bytes)) return;
        int end = 0;
        std::deque<std::string> hosts;
        Signal s = candidates_from(offerer_ ? SignalKind::Offer : SignalKind::Answer, 0, end, hosts);
        s.setup = setup == "active" ? Setup::Active : setup == "passive" ? Setup::Passive : Setup::ActPass;
        s.ufrag = ufrag;
        s.password = password;
        s.fingerprint = bytes;
        out_ = encode_signal(s);
        sent_ = end;
        described_ = true;
        due_ = true;
        repeat_ = offerer_;
        signalAtUs_ = nowUs + kSignalRepeatUs;
    }

    // Candidates the browser found after the description went out.
    void gather() {
        int end = 0;
        std::deque<std::string> hosts;
        const Signal s = candidates_from(SignalKind::Candidates, sent_, end, hosts);
        if (s.count == 0 || extra_.size() >= 4) return;
        sent_ = end;
        extra_.push_back(encode_signal(s));
    }

    int id_;
    bool offerer_;
    bool remote_ = false, described_ = false, due_ = false, repeat_ = false, started_ = false, failed_ = false;
    int state_ = 0, sent_ = 0;
    Bytes out_;
    std::deque<Bytes> extra_, inbox_;
    std::uint64_t updatedUs_ = 0, openingUs_ = 0, openedUs_ = 0, heardUs_ = 0, signalAtUs_ = 0;
};

}  // namespace

std::unique_ptr<PeerPath> make_peer_path(PathOptions options) {
    std::string servers;
    for (const std::string& url : options.iceServers) servers += url + "\n";
    const int id = ++g_lastId;
    if (!fa_web_rtc_open(id, options.offerer ? 1 : 0, servers.c_str())) return nullptr;
    return std::make_unique<WebPath>(id, options.offerer);
}

}  // namespace fa::net::rtc

#endif
