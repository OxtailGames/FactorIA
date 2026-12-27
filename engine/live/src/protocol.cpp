#include "fa/live/protocol.h"

#include <algorithm>
#include <cstring>

namespace fa::live {
namespace {

constexpr std::size_t kHeader = 12;  // counter + JSON length

const char* role_name(Role r) { return r == Role::Host ? "host" : "device"; }

void put_be(std::vector<std::uint8_t>& out, std::uint64_t v, int bytes) {
    for (int i = bytes - 1; i >= 0; --i) out.push_back(std::uint8_t(v >> (8 * i)));
}
std::uint64_t get_be(const std::uint8_t* p, int bytes) {
    std::uint64_t v = 0;
    for (int i = 0; i < bytes; ++i) v = (v << 8) | p[i];
    return v;
}

Error refused(std::string why) {
    return make_error("Live link refused: " + std::move(why),
                      "Both ends need the pairing file of the same project (project.live gives its path) and the same "
                      "engine version.");
}

}  // namespace

std::string string_field(const Json& object, const char* key) {
    if (!object.is_object()) return {};
    auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool hex_decode(std::string_view hex, std::uint8_t* bytes, std::size_t size) {
    if (hex.size() != size * 2) return false;
    auto digit = [](char c) {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        return -1;
    };
    for (std::size_t i = 0; i < size; ++i) {
        const int hi = digit(hex[2 * i]), lo = digit(hex[2 * i + 1]);
        if (hi < 0 || lo < 0) return false;
        bytes[i] = std::uint8_t(hi * 16 + lo);
    }
    return true;
}

std::string json_text(const Json& j) { return j.dump(-1, ' ', false, Json::error_handler_t::replace); }

std::span<const std::string_view> device_commands() {
    static constexpr std::string_view kCommands[] = {"audio.log",
                                                     "game.click",
                                                     "game.input",
                                                     "game.logs",
                                                     "game.pause",
                                                     "game.render_stats",
                                                     "game.resume",
                                                     "game.screenshot",
                                                     "game.state",
                                                     "game.state_hash",
                                                     "game.step",
                                                     "net.info",
                                                     "net.stats",
                                                     "play.auto",
                                                     "render.frame_graph",
                                                     "render.output",
                                                     "render.supports",
                                                     "scene.destroy",
                                                     "scene.get_entity",
                                                     "scene.list_entities",
                                                     "scene.set_component",
                                                     "scene.set_components",
                                                     "scene.set_element",
                                                     "scene.spawn",
                                                     "script.errors",
                                                     "script.eval",
                                                     "ui.state",
                                                     "world.stream_status"};
    return kCommands;
}

bool is_device_command(std::string_view name) {
    const auto all = device_commands();
    return std::find(all.begin(), all.end(), name) != all.end();
}

std::vector<std::uint8_t> Channel::seal(const Json& json, std::span<const std::uint8_t> body) {
    const std::string text = json_text(json);
    std::vector<std::uint8_t> out;
    out.reserve(kHeader + text.size() + body.size() + crypto::kDigestSize);
    put_be(out, sent_++, 8);
    put_be(out, text.size(), 4);
    out.insert(out.end(), text.begin(), text.end());
    out.insert(out.end(), body.begin(), body.end());
    const crypto::Digest mac = crypto::hmac_sha256(send_, out);
    out.insert(out.end(), mac.begin(), mac.end());
    return out;
}

Result<Message> Channel::open(std::span<const std::uint8_t> frame) {
    if (frame.size() < kHeader + crypto::kDigestSize || frame.size() > kMaxMessageBytes)
        return refused("a message of " + std::to_string(frame.size()) + " bytes");
    const std::size_t sealed = frame.size() - crypto::kDigestSize;
    const crypto::Digest mac = crypto::hmac_sha256(receive_, frame.first(sealed));
    if (!crypto::constant_time_equal(mac, frame.subspan(sealed))) return refused("a message was altered");
    if (get_be(frame.data(), 8) != received_) return refused("a message was repeated, lost or out of order");
    const std::size_t length = std::size_t(get_be(frame.data() + 8, 4));  // four bytes: they fit a 32-bit size_t
    if (length > kMaxJsonBytes || length > sealed - kHeader) return refused("a message with a wrong length");
    const char* text = reinterpret_cast<const char*>(frame.data()) + kHeader;
    Message m;
    m.json = parse_json_lenient({text, length});
    if (!m.json.is_object()) return refused("a message that is not a JSON object");
    m.body.assign(frame.begin() + std::ptrdiff_t(kHeader + length), frame.begin() + std::ptrdiff_t(sealed));
    ++received_;
    return m;
}

std::string Handshake::proof(Role who) const {
    const std::string transcript =
        std::string(kProtocol) + "\n" + role_name(who) + "\n" + deviceNonce_ + "\n" + hostNonce_;
    return crypto::hex_encode(crypto::hmac_sha256(token_, crypto::as_bytes(transcript)));
}

std::string Handshake::hello() const {
    return json_text(Json::object({{"type", "hello"},
                                   {"protocol", std::string(kProtocol)},
                                   {"role", role_name(role_)},
                                   {"nonce", crypto::hex_encode(nonce_)}}));
}

Result<std::string> Handshake::receive(std::string_view text) {
    if (done_) return refused("a handshake message after the handshake");
    if (text.size() > kMaxHandshakeBytes) return refused("a handshake message that is too long");
    const Json m = parse_json_lenient(text);
    if (!m.is_object()) return refused("a handshake message that is not a JSON object");
    const std::string type = string_field(m, "type");
    const std::string sent = string_field(m, "proof");
    auto proves = [&](Role who) {
        const std::string want = proof(who);
        return crypto::constant_time_equal(crypto::as_bytes(want), crypto::as_bytes(sent));
    };

    if (role_ == Role::Host && challenged_) {
        if (type != "proof") return refused("expected the proof");
        if (!proves(Role::Device)) return refused("the device does not hold this project's token");
        done_ = true;
        return std::string();
    }

    // The message that opens a side's half: the device's hello to the host, the host's challenge to the device.
    const bool host = role_ == Role::Host;
    if (type != (host ? "hello" : "challenge"))
        return refused("expected the " + std::string(host ? "hello" : "challenge"));
    if (string_field(m, "protocol") != kProtocol)
        return refused("the other side speaks another protocol version than " + std::string(kProtocol));
    if (string_field(m, "role") != role_name(host ? Role::Device : Role::Host))
        return refused("both sides say they are the " + std::string(role_name(role_)));
    const std::string peer = string_field(m, "nonce");
    Nonce bytes{};
    if (!hex_decode(peer, bytes.data(), bytes.size()) || bytes == nonce_) return refused("a wrong nonce");
    deviceNonce_ = host ? peer : crypto::hex_encode(nonce_);
    hostNonce_ = host ? crypto::hex_encode(nonce_) : peer;

    if (host) {
        challenged_ = true;
        return json_text(Json::object({{"type", "challenge"},
                                       {"protocol", std::string(kProtocol)},
                                       {"role", "host"},
                                       {"nonce", hostNonce_},
                                       {"proof", proof(Role::Host)}}));
    }
    if (!proves(Role::Host)) return refused("the computer does not hold this project's token");
    done_ = true;
    return json_text(Json::object({{"type", "proof"}, {"proof", proof(Role::Device)}}));
}

Channel Handshake::channel() const {
    if (!done_) return {};
    const std::string salt = deviceNonce_ + hostNonce_;
    auto key = [&](const char* direction) {
        const std::string info = std::string(kProtocol) + " " + direction;
        crypto::Digest out{};
        // 32 bytes is far below HKDF's limit: it cannot fail.
        const auto derived = crypto::hkdf_sha256(token_, crypto::as_bytes(salt), crypto::as_bytes(info), out.size());
        if (derived.ok()) std::copy(derived.value().begin(), derived.value().end(), out.begin());
        return out;
    };
    const crypto::Digest up = key("device to host"), down = key("host to device");
    return role_ == Role::Host ? Channel(down, up) : Channel(up, down);
}

}  // namespace fa::live
