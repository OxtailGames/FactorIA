// A relay fed by a stranger (fa/tooling/relay_server.h): datagrams from one address that never proved anything.
//
// Input: datagrams, each with its length in two bytes (little-endian) before it. Properties: a relay that asks for a token
// never answers with more bytes than it received, and makes no room.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/platform/net/udp_transport.h"
#include "fa/tooling/relay_server.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    using namespace fa;
    using namespace fa::net;
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size > (1u << 16)) return 0;
    const Address relayAt = *Address::parse("10.0.0.1:1");
    const Address stranger = *Address::parse("10.0.0.2:2");
    MemoryNetwork network;
    std::size_t received = 0, answered = 0;
    network.set_intercept([&](const Address& from, const Address&, std::vector<u8>& bytes) {
        if (from == relayAt) answered += bytes.size();
        return true;
    });
    std::vector<std::unique_ptr<DatagramSocket>> entrances;
    entrances.push_back(network.open(relayAt));
    RelayConfig config;
    config.token = "only the host knows this";
    auto relayServer = RelayServer::make(config, std::move(entrances));
    if (!relayServer.ok()) fa::fuzz::fail("a relay cannot start");
    u64 now = 1'000'000;
    std::size_t at = 0;
    for (int n = 0; n < 256 && at + 2 <= size; ++n) {
        const std::size_t length = std::min<std::size_t>(data[at] | std::size_t(data[at + 1]) << 8, size - at - 2);
        network.inject(stranger, relayAt, {data + at + 2, length});
        at += 2 + length;
        received += length;
        now += 10'000;
        (*relayServer)->update(now);
    }
    if (answered > received) fa::fuzz::fail("an answer larger than the question");
    if ((*relayServer)->counts().rooms != 0) fa::fuzz::fail("a room without the token");
    return 0;
}
