// LAN discovery (fa/platform/net/lan.h): the questions anyone on the network can send a host and the answers anyone can
// send a browser.
//
// Input: byte 0 = who reads the rest. Even: a host, as a question. Odd: a browser, as the answer to what it just asked
// (its nonce is written over bytes 4..11). Properties: an answer is no larger than the question; a host that gets listed
// has clean texts within their sizes.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/platform/net/lan.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    using namespace fa;
    using namespace fa::net;
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0 || size > 4096) return 0;
    const Address hostAt = *Address::parse("192.168.1.10:47777");
    const Address browserAt = *Address::parse("192.168.1.20:5000");
    MemoryNetwork network;
    if ((data[0] & 1) == 0) {
        std::size_t answered = 0;
        network.set_intercept([&](const Address& from, const Address&, std::vector<u8>& bytes) {
            if (from == hostAt) answered = std::max(answered, bytes.size());
            return true;
        });
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(network.open(hostAt));
        lan::Advert advert;
        advert.name = "host";
        advert.port = 7777;
        auto host = lan::Host::make("g", advert, std::move(sockets));
        if (!host.ok()) fa::fuzz::fail("a host cannot start");
        network.inject(browserAt, hostAt, {data + 1, size - 1});
        (*host)->update(1'000'000);
        if (answered > size - 1) fa::fuzz::fail("an answer larger than the question");
        return 0;
    }
    std::vector<u8> question;
    network.set_intercept([&](const Address& from, const Address&, std::vector<u8>& bytes) {
        if (from == browserAt) question = bytes;
        return true;
    });
    std::vector<lan::Link> links(1);
    links[0].socket = network.open(browserAt);
    links[0].targets.push_back(hostAt);
    auto browser = lan::Browser::make("g", std::move(links));
    if (!browser.ok()) fa::fuzz::fail("a browser cannot start");
    (*browser)->update(1'000'000);
    std::vector<u8> answer(data + 1, data + size);
    if (question.size() >= 12 && answer.size() >= 12)
        std::copy(question.begin() + 4, question.begin() + 12, answer.begin() + 4);
    network.inject(hostAt, browserAt, answer);
    (*browser)->update(1'100'000);
    for (const lan::FoundHost& found : (*browser)->hosts()) {
        const lan::Advert& a = found.advert;
        if (a.name.size() > lan::kMaxNameBytes || a.version.size() > lan::kMaxVersionBytes ||
            a.extra.size() > lan::kMaxExtraBytes || a.port == 0 || !(found.address.port == a.port))
            fa::fuzz::fail("a listed host out of bounds");
        for (const std::string* text : {&a.name, &a.version, &a.extra})
            for (const char c : *text)
                if (static_cast<unsigned char>(c) < 0x20 || c == 0x7f) fa::fuzz::fail("a control character");
    }
    return 0;
}
