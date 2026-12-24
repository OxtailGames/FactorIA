// STUN against the vectors of RFC 5769, and the ICE agent between two ends.
#include <doctest.h>

#include <set>
#include <string>

#include "../src/net/rtc/ice.h"
#include "../src/net/rtc/stun.h"
#include "rtc_test_net.h"

using namespace fa::net;
using namespace fa::net::rtc;
using rtc_test::hex;

namespace {

const char* kSampleRequest = "000100582112a442 b7e7a701bc34d686fa87dfae"
                             "80220010 5354554e207465737420636c69656e74"
                             "00240004 6e0001ff"
                             "80290008 932ff9b151263b36"
                             "00060009 6576746a3a68367659 202020"
                             "00080014 9aeaa70cbfd8cb56781ef2b5b2d3f249c1b571a2"
                             "80280004 e57a3bcf";

const char* kSampleResponse = "0101003c2112a442 b7e7a701bc34d686fa87dfae"
                              "8022000b 7465737420766563746f7220"
                              "00200008 0001a147 e112a643"
                              "00080014 2b91f599fd9e90c38c7489f92af9ba53f06be7d7"
                              "80280004 c07d4c96";

Address address(const char* text) {
    auto parsed = Address::parse(text);
    REQUIRE(parsed.ok());
    return *parsed;
}

struct Ends {
    Address a = address("192.168.1.10:50000");
    Address b = address("192.168.1.20:40000");
    IceCredentials ca{"aaaa", "password-of-a-0123456789"};
    IceCredentials cb{"bbbb", "password-of-b-0123456789"};
    IceAgent left{true, ca, cb, 7};
    IceAgent right{false, cb, ca, 9};

    // Runs both for `durationUs`, delivering between the two addresses only.
    void run(rtc_test::Wire& wire, std::uint64_t& nowUs, std::uint64_t durationUs, bool connectedIsEnough = true) {
        const std::uint64_t end = nowUs + durationUs;
        for (; nowUs < end; nowUs += 10'000) {
            std::vector<Outgoing> out;
            int to = 0;
            rtc_test::Bytes packet;
            while (wire.next(nowUs, to, packet)) {
                IceAgent& agent = to == 0 ? left : right;
                agent.input(to == 0 ? b : a, packet, nowUs, out);
                for (Outgoing& o : out)
                    if (o.to == (to == 0 ? b : a)) wire.send(1 - to, std::move(o.bytes), nowUs);
                out.clear();
            }
            left.update(nowUs, out);
            for (Outgoing& o : out)
                if (o.to == b) wire.send(1, std::move(o.bytes), nowUs);
            out.clear();
            right.update(nowUs, out);
            for (Outgoing& o : out)
                if (o.to == a) wire.send(0, std::move(o.bytes), nowUs);
            if (connectedIsEnough && left.connected() && right.connected()) return;
        }
    }
};

}  // namespace

TEST_CASE("rtc stun: the vectors of RFC 5769") {
    const std::string password = "VOkJxbRl1RmTxUk/WvJxBt";
    const rtc_test::Bytes request = hex(kSampleRequest);
    REQUIRE(request.size() == 108);
    CHECK(is_stun(request));
    const auto parsed = parse_stun(request);
    REQUIRE(parsed.has_value());
    CHECK(parsed->type == kStunBindingRequest);
    CHECK(parsed->username == "evtj:h6vY");
    CHECK(parsed->priority == 0x6e0001ffu);
    CHECK(parsed->controlled);
    CHECK(parsed->fingerprint);
    CHECK(parsed->unknownCount == 0);
    CHECK(stun_integrity_ok(request, *parsed, password));
    CHECK_FALSE(stun_integrity_ok(request, *parsed, "another password"));

    const rtc_test::Bytes response = hex(kSampleResponse);
    REQUIRE(response.size() == 80);
    const auto answer = parse_stun(response);
    REQUIRE(answer.has_value());
    CHECK(answer->type == kStunBindingSuccess);
    REQUIRE(answer->mapped.has_value());
    CHECK(*answer->mapped == address("192.0.2.1:32853"));
    CHECK(stun_integrity_ok(response, *answer, password));
}

TEST_CASE("rtc stun: what it writes it reads, and damaged bytes are refused or read, never past their end") {
    StunTransaction transaction{};
    transaction[3] = 9;
    StunWriter writer(kStunBindingSuccess, transaction);
    writer.username("x:y");
    writer.priority(1234);
    writer.use_candidate();
    writer.controlling(42);
    writer.xor_mapped(address("[2001:db8::1]:443"));
    writer.error(487, "Role Conflict");
    const Bytes message = writer.finish("secret");
    const auto parsed = parse_stun(message);
    REQUIRE(parsed.has_value());
    CHECK(parsed->transaction == transaction);
    CHECK(parsed->username == "x:y");
    CHECK(parsed->priority == 1234u);
    CHECK(parsed->useCandidate);
    CHECK(parsed->controlling);
    CHECK(parsed->error == 487);
    REQUIRE(parsed->mapped.has_value());
    CHECK(*parsed->mapped == address("[2001:db8::1]:443"));
    CHECK(stun_integrity_ok(message, *parsed, "secret"));

    for (std::size_t n = 0; n < message.size(); ++n) CHECK_FALSE(parse_stun(ByteView(message).first(n)).has_value());
    rtc_test::Wire random(5, 0, 0, 0);
    for (int i = 0; i < 20000; ++i) {
        Bytes damaged = message;
        for (std::uint32_t changes = 1 + random.number() % 4; changes > 0; --changes)
            damaged[random.number() % damaged.size()] = static_cast<std::uint8_t>(random.number());
        if (damaged == message) continue;
        // A change that the FINGERPRINT does not catch has to have taken the FINGERPRINT away.
        if (const auto read = parse_stun(damaged)) {
            CHECK_FALSE(read->fingerprint);
        }
    }
}

TEST_CASE("rtc ice: two ends connect, through losses") {
    for (std::uint32_t seed = 0; seed < 200; ++seed) {
        CAPTURE(seed);
        Ends ends;
        ends.left.add_remote(ends.b);
        ends.right.add_remote(ends.a);
        rtc_test::Wire wire(seed, seed % 2 ? 25 : 0, 5, 30'000);
        std::uint64_t now = 1'000'000;
        ends.run(wire, now, 40'000'000);
        CHECK(ends.left.connected());
        CHECK(ends.right.connected());
        CHECK(ends.left.selected() == ends.b);
        CHECK(ends.right.selected() == ends.a);
    }
}

TEST_CASE("rtc ice: an end that was given no candidate learns it from the check, and consent ends") {
    Ends ends;
    ends.left.add_remote(ends.b);
    rtc_test::Wire wire(1, 0, 0, 0);
    std::uint64_t now = 1'000'000;
    ends.run(wire, now, 10'000'000);
    REQUIRE(ends.left.connected());
    REQUIRE(ends.right.connected());
    CHECK(ends.right.knows(ends.a));
    CHECK(ends.right.selected() == ends.a);

    // Consent keeps it alive while the answers arrive, and ends it 30 s after they stop.
    ends.run(wire, now, 60'000'000, false);
    CHECK_FALSE(ends.left.failed());
    CHECK_FALSE(ends.right.failed());
    rtc_test::Wire cut(2, 100, 0, 0);
    ends.run(cut, now, 40'000'000, false);
    CHECK(ends.left.failed());
    CHECK(ends.right.failed());
}

TEST_CASE("rtc ice: a check with the wrong password changes nothing and gets no answer") {
    Ends ends;
    IceAgent stranger(true, {"aaaa", "not-the-password-of-a-000"}, {"bbbb", "not-the-password-of-b-000"}, 1);
    stranger.add_remote(ends.b);
    std::vector<Outgoing> checks, answers;
    stranger.update(1'000'000, checks);
    REQUIRE(checks.size() == 1);
    ends.right.input(ends.a, checks[0].bytes, 1'000'000, answers);
    CHECK(answers.empty());
    CHECK_FALSE(ends.right.knows(ends.a));
    CHECK_FALSE(ends.right.connected());
}

TEST_CASE("rtc ice: an attribute that must be understood and is not gets 420") {
    Ends ends;
    StunTransaction transaction{};
    StunWriter writer(kStunBindingRequest, transaction);
    writer.username("bbbb:aaaa");
    const std::uint8_t value[4] = {1, 2, 3, 4};
    writer.attribute(0x7777, value);
    const Bytes request = writer.finish(ends.cb.password);
    std::vector<Outgoing> answers;
    ends.right.input(ends.a, request, 1'000'000, answers);
    REQUIRE(answers.size() == 1);
    const auto parsed = parse_stun(answers[0].bytes);
    REQUIRE(parsed.has_value());
    CHECK(parsed->type == kStunBindingError);
    CHECK(parsed->error == 420);
}

TEST_CASE("rtc ice: the addresses checked and the checks of each are bounded") {
    Ends ends;
    for (int i = 1; i <= 40; ++i) ends.left.add_remote(address(("10.0.0." + std::to_string(i) + ":9000").c_str()));
    ends.left.add_remote(address("0.0.0.0:9000"));
    ends.left.add_remote(address("224.0.0.1:9000"));
    // Signalling fills all but one place: that one is for where the peer's checks really come from.
    ends.right.add_remote(ends.a);
    std::vector<Outgoing> check, answers;
    ends.right.update(1'000'000, check);
    REQUIRE_FALSE(check.empty());
    ends.left.input(ends.b, check[0].bytes, 1'000'000, answers);
    CHECK_FALSE(answers.empty());
    std::set<std::string> destinations;
    std::size_t sends = 0;
    for (std::uint64_t now = 1'000'000; now < 120'000'000; now += 10'000) {
        std::vector<Outgoing> out;
        ends.left.update(now, out);
        for (const Outgoing& o : out) {
            destinations.insert(o.to.to_string());
            ++sends;
        }
    }
    CHECK(destinations.size() == kIceRemoteCandidates);
    CHECK(destinations.count(ends.b.to_string()) == 1);
    CHECK(sends <= kIceRemoteCandidates * kIceCheckSends);
    CHECK(ends.left.failed());
    CHECK_FALSE(ice_usable(address("0.0.0.0:9000")));
    CHECK_FALSE(ice_usable(address("224.0.0.1:9000")));
    CHECK_FALSE(ice_usable(address("255.255.255.255:9000")));
}
