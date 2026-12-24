// X25519 against the vectors of RFC 7748 (sections 5.2 and 6.1) and the refusal of small-order points.
#include <doctest.h>

#include <string>

#include "fa/core/crypto.h"

using namespace fa;
using fa::crypto::X25519Key;

namespace {

X25519Key key(const char* hex) {
    X25519Key out{};
    for (int i = 0; i < 32; ++i) {
        const auto nibble = [](char c) { return c <= '9' ? c - '0' : c - 'a' + 10; };
        out[std::size_t(i)] = std::uint8_t(nibble(hex[2 * i]) * 16 + nibble(hex[2 * i + 1]));
    }
    return out;
}

std::string hex(const X25519Key& k) { return crypto::hex_encode(crypto::ByteView(k.data(), k.size())); }

}  // namespace

TEST_CASE("x25519: the two vectors of RFC 7748, section 5.2") {
    CHECK(hex(crypto::x25519(key("a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4"),
                             key("e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c"))) ==
          "c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552");
    CHECK(hex(crypto::x25519(key("4b66e9d4d1b4673c5ad22691957d6af5c11b6421e0ea01d42ca4169e7918ba0d"),
                             key("e5210f12786811d3f4b7959d0538ae2c31dbe7106fc03c3efc4cd549c715a493"))) ==
          "95cbde9476e8907d7aade45cb4b873f88b595a68799fa152e6f8f7647aac7957");
}

TEST_CASE("x25519: the iterated vector of RFC 7748 after 1 and 1000 rounds") {
    X25519Key k{}, u{};
    k[0] = u[0] = 9;
    for (int i = 1; i <= 1000; ++i) {
        const X25519Key next = crypto::x25519(k, u);
        u = k;
        k = next;
        if (i == 1) CHECK(hex(k) == "422c8e7a6227d7bca1350b3e2bb7279f7897b87bb6854b783c60e80311ae3079");
    }
    CHECK(hex(k) == "684cf59ba83309552800ef566f2f4d3c1c3887c49360e3875f2eb94d99532c51");
}

TEST_CASE("x25519: the Diffie-Hellman vector of RFC 7748, section 6.1") {
    const X25519Key alice = key("77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a");
    const X25519Key bob = key("5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb");
    const X25519Key alicePublic = crypto::x25519_public_key(alice);
    const X25519Key bobPublic = crypto::x25519_public_key(bob);
    CHECK(hex(alicePublic) == "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a");
    CHECK(hex(bobPublic) == "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f");
    const auto a = crypto::x25519_shared_secret(alice, bobPublic);
    const auto b = crypto::x25519_shared_secret(bob, alicePublic);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(hex(*a) == "4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742");
    CHECK(*a == *b);
}

TEST_CASE("x25519: a public key of small order is refused, the top bit of u is ignored") {
    const X25519Key mine = key("77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a");
    for (const char* point : {"0000000000000000000000000000000000000000000000000000000000000000",
                              "0100000000000000000000000000000000000000000000000000000000000000",
                              // order 8
                              "e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b800",
                              // p - 1, p and p + 1 (not canonical encodings of 0 and 1)
                              "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
                              "edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
                              "eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"}) {
        CAPTURE(point);
        const auto r = crypto::x25519_shared_secret(mine, key(point));
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("all zeros") != std::string::npos);
    }
    X25519Key u = key("e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c");
    const X25519Key without = crypto::x25519(mine, u);
    u[31] |= 0x80;
    CHECK(crypto::x25519(mine, u) == without);
}
