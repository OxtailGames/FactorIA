// The live link (fa/live): what a peer on the network and a pairing file can hold.
//
// Input: byte 0 picks the reader, the rest is its data.
//   0  Handshake of the host, 1  Handshake of the device: the data cut at NUL bytes into the peer's messages
//   2  Channel::open of the data as it came (a frame nobody signed)
//   3  Channel::open of a frame with a valid MAC around the data (JSON length, JSON, body): the parser behind the MAC
//   4  parse_pairing
//   5  apply_scene_patch of the data as JSON on a small world
// Properties: no handshake is completed without the token, and what a Channel seals the peer's Channel opens.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"
#include "fa/live/scene_patch.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fuzz_support.h"

namespace {

fa::live::Token token() {
    fa::live::Token t{};
    t.fill(0x5a);
    return t;
}

void handshake(fa::live::Role role, std::string_view data) {
    fa::live::Nonce nonce{};
    nonce.fill(0x17);
    fa::live::Handshake h(role, token(), nonce);
    (void)h.hello();
    for (std::size_t at = 0; at <= data.size();) {
        const std::size_t end = std::min(data.find('\0', at), data.size());
        if (!h.receive(data.substr(at, end - at))) break;
        at = end + 1;
    }
    // A proof is an HMAC with the token over this side's own nonce: no input a fuzzer finds holds one.
    if (h.done()) fa::fuzz::fail("a handshake ended without the token");
}

void opened(const std::vector<std::uint8_t>& frame, const fa::crypto::Digest& key) {
    fa::live::Channel device(key, key), host(key, key);
    auto message = device.open(frame);
    if (!message) return;
    const std::vector<std::uint8_t> again = device.seal(message->json, message->body);
    auto read = host.open(again);
    if (!read) fa::fuzz::fail("a sealed message does not open");
    if (read->body != message->body || fa::live::json_text(read->json) != fa::live::json_text(message->json))
        fa::fuzz::fail("a sealed message opens as another one");
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size < 1) return 0;
    const std::string_view rest = fa::fuzz::as_text(data + 1, size - 1);
    const auto* bytes = data + 1;
    fa::crypto::Digest key{};
    key.fill(0x33);

    switch (data[0] % 6) {
        case 0: handshake(fa::live::Role::Host, rest); break;
        case 1: handshake(fa::live::Role::Device, rest); break;
        case 2: opened(std::vector<std::uint8_t>(bytes, bytes + rest.size()), key); break;
        case 3: {
            std::vector<std::uint8_t> frame(8, 0);  // the counter of a first message
            frame.insert(frame.end(), bytes, bytes + rest.size());
            const fa::crypto::Digest mac = fa::crypto::hmac_sha256(key, frame);
            frame.insert(frame.end(), mac.begin(), mac.end());
            opened(frame, key);
            break;
        }
        case 4: (void)fa::live::parse_pairing(rest); break;
        default: {
            const fa::Json patch = fa::Json::parse(rest.begin(), rest.end(), nullptr, false);
            if (patch.is_discarded()) break;
            fa::World world;
            static const fa::Json scene = fa::Json::parse(R"JSON({"format": "factoria.scene/1", "entities": [
                {"id": "a", "components": {"Transform": {"position": [1, 2, 0]}},
                 "children": [{"id": "b", "components": {"Transform": {}}}]},
                {"id": "c", "components": {"Camera": {}}}]})JSON");
            fa::load_scene(world, scene, "<fuzz>");
            (void)fa::live::apply_scene_patch(world, patch);
            break;
        }
    }
    return 0;
}
