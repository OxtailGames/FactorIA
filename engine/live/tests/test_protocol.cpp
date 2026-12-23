// fa-live/1: the two-way challenge and the sealed messages, in memory, and what each side refuses.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/live/files.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"

using namespace fa;
using namespace fa::live;

namespace {

Token token(std::uint8_t fill) {
    Token t{};
    t.fill(fill);
    return t;
}
Nonce nonce(std::uint8_t fill) {
    Nonce n{};
    n.fill(fill);
    return n;
}

// Runs the three messages; false as soon as a side refuses, with why in `why`.
bool shake(Handshake& device, Handshake& host, std::string* why = nullptr) {
    auto fail = [&](const Result<std::string>& r) {
        if (why) *why = r.error().message;
        return false;
    };
    const Result<std::string> challenge = host.receive(device.hello());
    if (!challenge) return fail(challenge);
    const Result<std::string> proof = device.receive(challenge.value());
    if (!proof) return fail(proof);
    const Result<std::string> end = host.receive(proof.value());
    if (!end) return fail(end);
    return device.done() && host.done();
}

std::string with(const std::string& text, const char* key, const std::string& value) {
    Json j = Json::parse(text);
    j[key] = value;
    return j.dump();
}

}  // namespace

TEST_CASE("live protocol: both sides prove the token and the messages open on the other side") {
    Handshake device(Role::Device, token(7), nonce(1)), host(Role::Host, token(7), nonce(2));
    REQUIRE(shake(device, host));
    Channel up = device.channel(), down = host.channel();

    const std::vector<std::uint8_t> body = {1, 2, 3, 0, 255};
    auto a = down.open(up.seal(Json::object({{"type", "have"}})));
    REQUIRE(a.ok());
    CHECK(a->json["type"] == "have");
    CHECK(a->body.empty());
    auto b = up.open(down.seal(Json::object({{"type", "file"}}), body));
    REQUIRE(b.ok());
    CHECK(b->body == body);
    CHECK(down.open(up.seal(Json::object({{"n", 2}}))).ok());

    // The token is in no message.
    const std::string hex = crypto::hex_encode(token(7));
    CHECK(device.hello().find(hex) == std::string::npos);
}

TEST_CASE("live protocol: a wrong token on either side ends the handshake before anything else") {
    std::string why;
    {
        Handshake device(Role::Device, token(7), nonce(1)), host(Role::Host, token(8), nonce(2));
        CHECK_FALSE(shake(device, host, &why));
        CHECK(why.find("the computer does not hold") != std::string::npos);  // the device checks the host first
        CHECK_FALSE(device.done());
        CHECK_FALSE(host.done());
    }
    {
        // A device with the wrong token that answers anyway is refused by the host.
        Handshake device(Role::Device, token(9), nonce(1)), host(Role::Host, token(7), nonce(2));
        REQUIRE(host.receive(device.hello()).ok());
        const auto end = host.receive(Json::object({{"type", "proof"}, {"proof", std::string(64, 'a')}}).dump());
        REQUIRE_FALSE(end.ok());
        CHECK(end.error().message.find("the device does not hold") != std::string::npos);
        CHECK_FALSE(host.done());
        CHECK(end.error().message.find(crypto::hex_encode(token(7))) == std::string::npos);
    }
}

TEST_CASE("live protocol: a replayed proof, another version and two equal roles are refused") {
    Handshake device(Role::Device, token(7), nonce(1)), host(Role::Host, token(7), nonce(2));
    const std::string challenge = host.receive(device.hello()).value();
    const std::string proof = device.receive(challenge).value();
    REQUIRE(host.receive(proof).ok());

    // The same proof on another connection: the host's nonce differs.
    Handshake again(Role::Host, token(7), nonce(3));
    REQUIRE(again.receive(device.hello()).ok());
    CHECK_FALSE(again.receive(proof).ok());
    // The same challenge to another device connection: its nonce differs.
    Handshake later(Role::Device, token(7), nonce(4));
    CHECK_FALSE(later.receive(challenge).ok());

    Handshake h2(Role::Host, token(7), nonce(2));
    const auto version = h2.receive(with(device.hello(), "protocol", "fa-live/2"));
    REQUIRE_FALSE(version.ok());
    CHECK(version.error().message.find("version") != std::string::npos);
    const auto roles = h2.receive(with(device.hello(), "role", "host"));
    REQUIRE_FALSE(roles.ok());
    CHECK(roles.error().message.find("both sides") != std::string::npos);
    Handshake otherDevice(Role::Device, token(7), nonce(5));
    CHECK_FALSE(otherDevice.receive(device.hello()).ok());

    // The host's own proof does not pass for the device's.
    Handshake d3(Role::Device, token(7), nonce(1)), h3(Role::Host, token(7), nonce(2));
    const Json c = Json::parse(h3.receive(d3.hello()).value());
    CHECK_FALSE(h3.receive(Json::object({{"type", "proof"}, {"proof", c["proof"]}}).dump()).ok());

    CHECK_FALSE(h2.receive("not json").ok());
    CHECK_FALSE(h2.receive(std::string(kMaxHandshakeBytes + 1, ' ')).ok());
    CHECK_FALSE(device.receive(challenge).ok());  // nothing more once done
}

TEST_CASE("live protocol: an altered, repeated, reordered or foreign message does not open") {
    Handshake device(Role::Device, token(7), nonce(1)), host(Role::Host, token(7), nonce(2));
    REQUIRE(shake(device, host));
    Channel up = device.channel(), down = host.channel();
    const auto first = up.seal(Json::object({{"n", 1}}), std::vector<std::uint8_t>(10, 4));
    const auto second = up.seal(Json::object({{"n", 2}}));
    for (std::size_t at : {std::size_t(0), std::size_t(9), std::size_t(13), first.size() - 40, first.size() - 1}) {
        auto bad = first;
        bad[at] ^= 1;
        Channel fresh = down;
        CHECK_FALSE(fresh.open(bad).ok());
    }
    {
        Channel fresh = down;
        CHECK_FALSE(fresh.open(second).ok());  // out of order
        auto cut = first;
        cut.pop_back();
        CHECK_FALSE(fresh.open(cut).ok());
        CHECK_FALSE(fresh.open(std::vector<std::uint8_t>(3, 0)).ok());
    }
    CHECK(down.open(first).ok());
    CHECK_FALSE(down.open(first).ok());  // repeated
    CHECK_FALSE(up.open(second).ok());   // sent back to its sender: the other direction has its own key
    CHECK(down.open(second).ok());

    // Another connection's frame, at the right place in the count.
    Handshake d2(Role::Device, token(7), nonce(3)), h2(Role::Host, token(7), nonce(4));
    REQUIRE(shake(d2, h2));
    Channel other = h2.channel();
    CHECK_FALSE(other.open(first).ok());

    CHECK_FALSE(other.open(std::vector<std::uint8_t>(kMaxMessageBytes + 1, 0)).ok());
}

TEST_CASE("live protocol: JSON nested past the engine's limit is not a message") {
    Handshake device(Role::Device, token(7), nonce(1)), host(Role::Host, token(7), nonce(2));
    std::string why;
    REQUIRE_MESSAGE(shake(device, host, &why), why);
    Channel up = device.channel(), down = host.channel();
    Json deep = Json::object();
    for (int i = 0; i < kMaxJsonDepth + 10; ++i) deep = Json::object({{"a", std::move(deep)}});
    const auto frame = down.seal(deep);
    CHECK_FALSE(up.open(frame).ok());
}

TEST_CASE("live files: what travels, and paths that never do") {
    for (const char* bad : {"", "/etc/passwd", "../x.js", "scripts/../../x", "a//b", "a/",
                            ".factoria/live-pairing.json", "scripts/.hidden", "C:/x", "a\\b", "a\nb"})
        CHECK_MESSAGE(!valid_path(bad), bad);
    CHECK(valid_path("scripts/player.js"));
    CHECK(file_kind("scripts/player.js") == FileKind::Script);
    CHECK(file_kind("scenes/main.scene.json") == FileKind::Scene);
    CHECK(file_kind("prefabs/a.prefab.json") == FileKind::Prefab);
    CHECK(file_kind("data/a.table.json") == FileKind::Table);
    CHECK(file_kind("locales/es.json") == FileKind::Locale);
    CHECK(file_kind("data/levels.json") == FileKind::Data);
    CHECK(file_kind("assets/a.png") == FileKind::Asset);
    CHECK(file_kind("materials/a.material.json") == FileKind::Asset);
    CHECK(file_kind("factoria.json") == FileKind::Config);
    CHECK(file_kind("tools/make.js") == FileKind::Ignored);
    CHECK(file_kind("scripts/a.test.js") == FileKind::Ignored);
    CHECK(file_kind("types/factoria.d.ts") == FileKind::Ignored);
    CHECK_FALSE(is_sent(FileKind::Asset));
    CHECK_FALSE(is_sent(FileKind::Config));
}

TEST_CASE("live pairing: written and read back, and what is wrong is named") {
    Pairing p;
    p.project = "My Game";
    p.urls = {"ws://127.0.0.1:8790/live"};
    p.token = token(3);
    auto back = parse_pairing(pairing_json(p).dump());
    REQUIRE(back.ok());
    CHECK(back->project == "My Game");
    CHECK(back->urls == p.urls);
    CHECK(back->token == p.token);

    Json j = pairing_json(p);
    j["token"] = "abc";
    CHECK(parse_pairing(j.dump()).error().message.find("/token") != std::string::npos);
    j = pairing_json(p);
    j["urls"] = Json::array({"http://example.com"});
    CHECK(parse_pairing(j.dump()).error().message.find("/urls/0") != std::string::npos);
    CHECK_FALSE(parse_pairing("[]").ok());
}
