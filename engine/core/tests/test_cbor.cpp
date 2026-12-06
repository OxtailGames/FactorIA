// fa/core/cbor.h: the RFC 8949 Appendix A examples that this strict reader accepts, every refusal (truncation at each level,
// overflow, bad UTF-8, a repeated key, nesting and item bombs, a huge length with few bytes, trailing bytes, indefinite
// lengths) and an App Attest attestation object built by hand with the encoder below.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/cbor.h"

using namespace fa;

namespace {

using Buf = std::vector<std::uint8_t>;

Buf unhex(std::string_view hexText) {
    Buf out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(hexText.substr(i, 2)), nullptr, 16)));
    return out;
}

Result<CborValue> decode_hex(std::string_view hexText, const CborLimits& limits = {}) {
    const Buf bytes = unhex(hexText);
    return cbor_decode(bytes, limits);
}

std::string refusal(const Result<CborValue>& r) { return r ? std::string() : r.error().message; }
bool has(const std::string& text, std::string_view part) { return text.find(part) != std::string::npos; }
Buf bytes_of(const CborValue& v) {
    const auto bytes = v.as_bytes();
    return bytes ? Buf(bytes->begin(), bytes->end()) : Buf{1, 2, 3};
}

// ---- a minimal encoder, the test helper the brief allows ----------------------------------------------------------------

void put_head(Buf& out, int major, std::uint64_t n) {
    const std::uint8_t m = std::uint8_t(major << 5);
    if (n < 24) {
        out.push_back(std::uint8_t(m | n));
        return;
    }
    int bytes = n <= 0xff ? 1 : n <= 0xffff ? 2 : n <= 0xffffffffull ? 4 : 8;
    out.push_back(std::uint8_t(m | (bytes == 1 ? 24 : bytes == 2 ? 25 : bytes == 4 ? 26 : 27)));
    for (int shift = (bytes - 1) * 8; shift >= 0; shift -= 8) out.push_back(std::uint8_t((n >> shift) & 0xff));
}
Buf bytes_item(const Buf& data) {
    Buf b;
    put_head(b, 2, data.size());
    b.insert(b.end(), data.begin(), data.end());
    return b;
}
Buf text_item(std::string_view text) {
    Buf b;
    put_head(b, 3, text.size());
    b.insert(b.end(), text.begin(), text.end());
    return b;
}
Buf array_of(const std::vector<Buf>& items) {
    Buf b;
    put_head(b, 4, items.size());
    for (const Buf& item : items) b.insert(b.end(), item.begin(), item.end());
    return b;
}
Buf map_of(const std::vector<std::pair<Buf, Buf>>& entries) {
    Buf b;
    put_head(b, 5, entries.size());
    for (const auto& [k, v] : entries) {
        b.insert(b.end(), k.begin(), k.end());
        b.insert(b.end(), v.begin(), v.end());
    }
    return b;
}

}  // namespace

TEST_CASE("cbor: the integers of RFC 8949 Appendix A") {
    struct Case {
        const char* hex;
        std::uint64_t value;
    };
    for (const Case& c :
         {Case{"00", 0}, Case{"01", 1}, Case{"0a", 10}, Case{"17", 23}, Case{"1818", 24}, Case{"1819", 25},
          Case{"1864", 100}, Case{"1903e8", 1000}, Case{"1a000f4240", 1000000},
          Case{"1b000000e8d4a51000", 1000000000000ull}, Case{"1bffffffffffffffff", 18446744073709551615ull}}) {
        INFO(c.hex);
        auto v = decode_hex(c.hex);
        REQUIRE(v);
        CHECK(v->type() == CborType::Unsigned);
        CHECK(*v->as_uint() == c.value);
    }
    struct Neg {
        const char* hex;
        std::int64_t value;
    };
    for (const Neg& c : {Neg{"20", -1}, Neg{"29", -10}, Neg{"3863", -100}, Neg{"3903e7", -1000},
                         Neg{"3b7fffffffffffffff", std::numeric_limits<std::int64_t>::min()}}) {
        INFO(c.hex);
        auto v = decode_hex(c.hex);
        REQUIRE(v);
        CHECK(v->type() == CborType::Negative);
        CHECK(*v->as_int() == c.value);
        CHECK_FALSE(v->as_uint());
    }
    // An unsigned integer reads as a signed one when it fits.
    CHECK(*decode_hex("1864")->as_int() == 100);
    auto big = decode_hex("1bffffffffffffffff");
    CHECK(has(big->as_int().error().message, "does not fit a signed 64-bit integer"));
}

TEST_CASE("cbor: integers beyond 64 bits are refused, a bignum tag is kept") {
    // -18446744073709551616 (Appendix A) is below -2^63.
    auto tooLow = decode_hex("3bffffffffffffffff");
    REQUIRE_FALSE(tooLow);
    CHECK(has(refusal(tooLow), "CBOR at byte 0"));
    CHECK(has(refusal(tooLow), "below -2^63"));
    CHECK_FALSE(decode_hex("3b8000000000000000"));  // -2^63 - 1
    // 18446744073709551616 is the tag 2 bignum of 9 bytes: a tag number and a byte string for the caller to read.
    auto bignum = decode_hex("c249010000000000000000");
    REQUIRE(bignum);
    CHECK(bignum->type() == CborType::Tag);
    CHECK(*bignum->tag_number() == 2);
    REQUIRE(bignum->tag_content());
    CHECK(bignum->tag_content()->as_bytes()->size() == 9);
}

TEST_CASE("cbor: floats, half single and double") {
    struct Case {
        const char* hex;
        double value;
    };
    for (const Case& c :
         {Case{"f90000", 0.0}, Case{"f93c00", 1.0}, Case{"fb3ff199999999999a", 1.1}, Case{"f93e00", 1.5},
          Case{"f97bff", 65504.0}, Case{"fa47c35000", 100000.0}, Case{"fa7f7fffff", 3.4028234663852886e+38},
          Case{"fb7e37e43c8800759c", 1.0e+300}, Case{"f90001", 5.960464477539063e-8}, Case{"f90400", 0.00006103515625},
          Case{"f9c400", -4.0}, Case{"fbc010666666666666", -4.1}}) {
        INFO(c.hex);
        auto v = decode_hex(c.hex);
        REQUIRE(v);
        CHECK(v->type() == CborType::Float);
        CHECK(*v->as_double() == c.value);
    }
    CHECK(std::signbit(*decode_hex("f98000")->as_double()));  // -0.0
    CHECK(*decode_hex("f98000")->as_double() == 0.0);
    CHECK(std::isinf(*decode_hex("f97c00")->as_double()));
    CHECK(std::isinf(*decode_hex("fa7f800000")->as_double()));
    CHECK(std::isinf(*decode_hex("fb7ff0000000000000")->as_double()));
    CHECK(*decode_hex("f9fc00")->as_double() < 0);
    CHECK(std::isnan(*decode_hex("f97e00")->as_double()));
    CHECK(std::isnan(*decode_hex("fa7fc00000")->as_double()));
    CHECK(std::isnan(*decode_hex("fb7ff8000000000000")->as_double()));
}

TEST_CASE("cbor: simple values") {
    CHECK(decode_hex("f4")->type() == CborType::False);
    CHECK(*decode_hex("f4")->as_bool() == false);
    CHECK(*decode_hex("f5")->as_bool() == true);
    CHECK(decode_hex("f6")->is_null());
    CHECK_FALSE(decode_hex("f6")->as_bool());
    // undefined and the other simple values are not read.
    CHECK(has(refusal(decode_hex("f7")), "undefined"));
    CHECK(has(refusal(decode_hex("f0")), "simple value"));
    CHECK(has(refusal(decode_hex("f8ff")), "simple value"));
}

TEST_CASE("cbor: byte and text strings") {
    CHECK(decode_hex("40")->as_bytes()->size() == 0);
    auto bytes = decode_hex("4401020304");
    REQUIRE(bytes);
    CHECK(bytes_of(*bytes) == unhex("01020304"));
    CHECK(*decode_hex("60")->as_text() == "");
    CHECK(*decode_hex("6161")->as_text() == "a");
    CHECK(*decode_hex("6449455446")->as_text() == "IETF");
    CHECK(*decode_hex("62225c")->as_text() == "\"\\");
    CHECK(*decode_hex("62c3bc")->as_text() == "\xC3\xBC");
    CHECK(*decode_hex("63e6b0b4")->as_text() == "\xE6\xB0\xB4");
    CHECK(*decode_hex("64f0908591")->as_text() == "\xF0\x90\x85\x91");
    CHECK_FALSE(decode_hex("4401020304")->as_text());
    CHECK_FALSE(decode_hex("6161")->as_bytes());
    CHECK(has(decode_hex("6161")->as_bytes().error().message, "a text string, not a byte string"));
}

TEST_CASE("cbor: arrays, maps and tags of Appendix A") {
    auto empty = decode_hex("80");
    REQUIRE(empty);
    CHECK(empty->array()->empty());
    auto nested = decode_hex("8301820203820405");
    REQUIRE(nested);
    REQUIRE(nested->array()->size() == 3);
    CHECK(*(*nested->array())[0].as_uint() == 1);
    CHECK(*(*nested->array())[1].array()->at(1).as_uint() == 3);
    CHECK(*(*nested->array())[2].array()->at(0).as_uint() == 4);
    CHECK(decode_hex("a0")->map_size() == 0);
    CHECK(decode_hex("a0")->find_text("a") == nullptr);

    auto ints = decode_hex("a201020304");  // {1: 2, 3: 4}
    REQUIRE(ints);
    CHECK(ints->map_size() == 2);
    CHECK(*ints->find_int(3)->as_uint() == 4);
    CHECK(ints->find_int(5) == nullptr);
    CHECK(ints->find_int(-1) == nullptr);
    CHECK(ints->find_text("1") == nullptr);

    auto mixed = decode_hex("a26161016162820203");  // {"a": 1, "b": [2, 3]}
    REQUIRE(mixed);
    CHECK(*mixed->find_text("a")->as_uint() == 1);
    CHECK(mixed->find_text("b")->array()->size() == 2);
    CHECK(mixed->find_text("c") == nullptr);
    CHECK(*mixed->map_key(1)->as_text() == "b");
    CHECK(mixed->map_value(1)->array() != nullptr);
    CHECK(mixed->map_key(2) == nullptr);  // past map_size(): no throw
    CHECK(mixed->map_value(2) == nullptr);
    CHECK(decode_hex("01")->map_key(0) == nullptr);
    CHECK(decode_hex("01")->array() == nullptr);
    CHECK(decode_hex("01")->find_text("a") == nullptr);

    auto inArray = decode_hex("826161a161626163");  // ["a", {"b": "c"}]
    REQUIRE(inArray);
    CHECK(*(*inArray->array())[1].find_text("b")->as_text() == "c");

    auto five = decode_hex("a56161614161626142616361436164614461656145");
    REQUIRE(five);
    CHECK(five->map_size() == 5);
    CHECK(*five->find_text("e")->as_text() == "E");

    auto negKeys = decode_hex("a200012002");  // {0: 1, -1: 2}
    REQUIRE(negKeys);
    CHECK(*negKeys->find_int(-1)->as_uint() == 2);
    CHECK(*negKeys->find_int(0)->as_uint() == 1);

    // 25 items: a length that needs the 1-byte argument.
    auto long25 = decode_hex("98190102030405060708090a0b0c0d0e0f101112131415161718181819");
    REQUIRE(long25);
    CHECK(long25->array()->size() == 25);
    CHECK(*long25->array()->back().as_uint() == 25);

    // Tags: 0("2013-03-21T20:04:00Z"), 1(1363896240), 23(h'01020304'), 32("http://www.example.com").
    auto date = decode_hex("c074323031332d30332d32315432303a30343a30305a");
    REQUIRE(date);
    CHECK(*date->tag_number() == 0);
    CHECK(*date->tag_content()->as_text() == "2013-03-21T20:04:00Z");
    CHECK(*decode_hex("c11a514b67b0")->tag_content()->as_uint() == 1363896240);
    CHECK(*decode_hex("d74401020304")->tag_number() == 23);
    CHECK(*decode_hex("d82076687474703a2f2f7777772e6578616d706c652e636f6d")->tag_number() == 32);
    CHECK(decode_hex("01")->tag_content() == nullptr);
    CHECK_FALSE(decode_hex("01")->tag_number());
}

TEST_CASE("cbor: indefinite lengths are refused with a message that says so") {
    for (const char* hex :
         {"5f42010243030405ff", "7f657374726561646d696e67ff", "9fff", "9f018202039f0405ffff", "bf6161ffff"}) {
        INFO(hex);
        auto r = decode_hex(hex);
        REQUIRE_FALSE(r);
        CHECK(has(r.error().message, "indefinite-length"));
        CHECK(has(r.error().message, "CBOR at byte 0"));
        CHECK(has(r.error().hint, "definite length"));
    }
    CHECK(has(refusal(decode_hex("ff")), "break code"));
    CHECK(has(refusal(decode_hex("1f")), "not well-formed"));
    CHECK(has(refusal(decode_hex("1c")), "reserved"));
    CHECK(has(refusal(decode_hex("1e")), "reserved"));
    // Nested: the offset is that of the inner item.
    CHECK(has(refusal(decode_hex("8201"
                                 "9f")),
              "CBOR at byte 2"));
}

TEST_CASE("cbor: truncation is refused at every level and every length") {
    // Every proper prefix of each valid document is an error that names an offset.
    for (const char* hex : {"1b000000e8d4a51000", "4401020304", "64f0908591", "8301820203820405", "a26161016162820203",
                            "c074323031332d30332d32315432303a30343a30305a", "fb3ff199999999999a", "fa47c35000",
                            "f97bff", "a56161614161626142616361436164614461656145"}) {
        const Buf full = unhex(hex);
        REQUIRE(cbor_decode(full));
        for (std::size_t cut = 0; cut < full.size(); ++cut) {
            INFO(hex << " cut at " << cut);
            const auto r = cbor_decode(std::span<const std::uint8_t>(full.data(), cut));
            REQUIRE_FALSE(r);
            CHECK(has(r.error().message, "CBOR at byte"));
        }
    }
    // The message names where and how much.
    auto r = decode_hex("4401020304"
                        "ff"
                        "ff");
    CHECK(has(refusal(r), "byte(s) follow"));
    auto cut = decode_hex("440102");
    CHECK(has(refusal(cut), "CBOR at byte 0: the input ends: 4 more byte(s) are needed, 2 are left"));
    auto deep = decode_hex("8201"
                           "4401");
    CHECK(has(refusal(deep), "CBOR at byte 2"));
}

TEST_CASE("cbor: text must be UTF-8") {
    for (const char* hex : {"61ff", "62c328", "63e0 8080", "62c080", "63eda080", "64f4908080", "61c3"}) {
        std::string clean;
        for (const char* p = hex; *p; ++p)
            if (*p != ' ') clean.push_back(*p);
        INFO(clean);
        const auto r = decode_hex(clean);
        REQUIRE_FALSE(r);
        CHECK(has(r.error().message, "not valid UTF-8"));
        CHECK(has(r.error().message, "CBOR at byte 0"));
    }
    // The same bytes in a byte string are fine.
    CHECK(decode_hex("41ff"));
    // A bad key text is found at its own offset.
    CHECK(has(refusal(decode_hex("a161ff01")), "CBOR at byte 1"));
}

TEST_CASE("cbor: a repeated map key is refused, equal-looking keys of other types are not") {
    auto twice = decode_hex("a2616101616102");
    REQUIRE_FALSE(twice);
    CHECK(has(twice.error().message, "the map key \"a\" appears twice"));
    CHECK(has(twice.error().message, "CBOR at byte 4"));
    CHECK(has(refusal(decode_hex("a201010102")), "the map key 1 appears twice"));
    CHECK(has(refusal(decode_hex("a220012002")), "the map key -1 appears twice"));
    CHECK(decode_hex("a2016161"
                     "6161"
                     "02"));  // {1: "a", "a": 2}
    CHECK(decode_hex("a2200100"
                     "01"));  // {-1: 1, 0: 1}
    CHECK(decode_hex("a2613101"
                     "0102"));  // {"1": 1, 1: 2}
    // A nested map has its own keys.
    CHECK(decode_hex("a26161a1616101"
                     "6162a1616101"));
}

TEST_CASE("cbor: map keys are integers or text") {
    for (const char* hex : {"a1410101",
                            "a18101"
                            "01",
                            "a1f401",
                            "a1a0"
                            "01",
                            "a1c10001", "a1fb3ff000000000000001"}) {
        INFO(hex);
        const auto r = decode_hex(hex);
        REQUIRE_FALSE(r);
        CHECK(has(r.error().message, "a map key is"));
    }
}

TEST_CASE("cbor: nesting and item bombs are refused by a count, before the work") {
    // 100000 nested one-element arrays: refused at the 17th level, whatever the machine.
    Buf bomb(100000, 0x81);
    bomb.push_back(0x00);
    auto r = cbor_decode(bomb);
    REQUIRE_FALSE(r);
    CHECK(has(r.error().message, "CBOR at byte 16"));
    CHECK(has(r.error().message, "maxDepth = 16"));
    // Tags and map values count as levels too.
    CHECK(has(refusal(cbor_decode(Buf(1000, 0xc1))), "maxDepth = 16"));
    Buf maps;
    for (int i = 0; i < 40; ++i) {
        maps.push_back(0xa1);
        maps.push_back(0x00);
    }
    maps.push_back(0x00);
    CHECK(has(refusal(cbor_decode(maps)), "maxDepth = 16"));
    // Exactly 16 levels pass; 17 do not.
    Buf sixteen(16, 0x81);
    sixteen.push_back(0x00);
    CHECK(cbor_decode(sixteen));
    Buf seventeen(17, 0x81);
    seventeen.push_back(0x00);
    CHECK_FALSE(cbor_decode(seventeen));
    // A raised limit works; one beyond the ceiling is lowered to it.
    CborLimits raised;
    raised.maxDepth = 17;
    CHECK(cbor_decode(seventeen, raised));
    CborLimits silly;
    silly.maxDepth = 1000000;
    Buf huge(5000, 0x81);
    huge.push_back(0x00);
    auto lowered = cbor_decode(huge, silly);
    REQUIRE_FALSE(lowered);
    CHECK(has(lowered.error().message, "maxDepth = 64"));

    // Too many items: a flat array of 100001 zeros is over maxItems (100000 with the array itself).
    Buf flat;
    put_head(flat, 4, 100000);
    flat.insert(flat.end(), 100000, 0x00);
    auto many = cbor_decode(flat);
    REQUIRE_FALSE(many);
    CHECK(has(many.error().message, "maxItems = 100000"));
    // Just under the limit is fine.
    Buf under;
    put_head(under, 4, 99999);
    under.insert(under.end(), 99999, 0x00);
    auto ok = cbor_decode(under);
    REQUIRE(ok);
    CHECK(ok->array()->size() == 99999);
    // The items count across containers, not per container.
    CborLimits small;
    small.maxItems = 5;
    CHECK(cbor_decode(unhex("83010203"), small));              // 4 items
    CHECK_FALSE(cbor_decode(unhex("83018202038100"), small));  // 7 items
}

TEST_CASE("cbor: counts declared by nested containers add up against maxItems before anything is reserved") {
    // 64 nested headers of "an array of 99999 items" (9a 00 01 86 9f) and 100 KB of padding. Each level alone fits maxItems
    // (100000) and the padding has the bytes for it, but together they declare 64 x 99999 items: the second header is refused,
    // before a second vector of 99999 values (about 10 MB) is reserved.
    Buf bomb;
    for (int i = 0; i < 64; ++i) {
        const Buf header = unhex("9a0001869f");
        bomb.insert(bomb.end(), header.begin(), header.end());
    }
    bomb.insert(bomb.end(), 100000, 0x00);
    CborLimits deep;
    deep.maxDepth = 64;
    for (const CborLimits& limits : {CborLimits{}, deep}) {
        auto r = cbor_decode(bomb, limits);
        REQUIRE_FALSE(r);
        CHECK(has(r.error().message, "maxItems = 100000"));
        CHECK(has(r.error().message, "CBOR at byte 5"));
    }
    // The same for tags and map entries: a count is paid when declared, and an item is not counted twice.
    CborLimits tight;
    tight.maxItems = 4;
    CHECK(cbor_decode(unhex("83000000"), tight));  // 1 + 3
    // An array of 4 items is 5 with itself: over the limit when declared (not "trailing data").
    CHECK(has(refusal(decode_hex("8400000000", tight)), "maxItems = 4"));
    CHECK(cbor_decode(unhex("a10101"), tight));    // 1 + 2
    CHECK(cbor_decode(unhex("c1c1c100"), tight));  // 1 + 1 + 1 + 1
    CHECK_FALSE(cbor_decode(unhex("c1c1c1c100"), tight));
    tight.maxItems = 0;
    CHECK(has(refusal(decode_hex("00", tight)), "maxItems = 0"));
}

TEST_CASE("cbor: a huge declared length with few bytes is refused before it is allocated") {
    // 18 bytes that claim 2^64-1 of everything.
    for (const char* hex :
         {"5bffffffffffffffff", "7bffffffffffffffff", "9bffffffffffffffff", "bbffffffffffffffff", "5aFFFFFFFF",
          "9aFFFFFFFF", "bafFFFFFFF", "5b0000000100000000", "9b0000000100000000", "5a7fffffff"}) {
        INFO(hex);
        const auto r = decode_hex(hex);
        REQUIRE_FALSE(r);
        CHECK(has(r.error().message, "CBOR at byte 0"));
    }
    // A string over maxStringBytes names the limit; one under it but past the input is "cut short".
    CHECK(has(refusal(decode_hex("5bffffffffffffffff")), "maxStringBytes = 1048576"));
    CHECK(has(refusal(decode_hex("5a00100000"
                                 "00")),
              "the input ends"));
    CborLimits tight;
    tight.maxStringBytes = 3;
    CHECK(decode_hex("43010203", tight));
    CHECK(has(refusal(decode_hex("4401020304", tight)), "maxStringBytes = 3"));
    // An array claiming more items than there are bytes left.
    CHECK(has(refusal(decode_hex("98ff0102")), "claims 255 items but only 2 byte(s) are left"));
    CHECK(has(refusal(decode_hex("b8ff0102")), "claims 255 entries but only 2 byte(s) are left"));
    // A count that fits the bytes but not maxItems is refused before the vector is resized.
    CborLimits few;
    few.maxItems = 3;
    CHECK(has(refusal(decode_hex("8400000000", few)), "maxItems = 3"));
    // The input size has its own limit.
    CborLimits small;
    small.maxInputBytes = 4;
    CHECK(decode_hex("4401020304"));
    CHECK(has(refusal(decode_hex("4401020304", small)), "maxInputBytes = 4"));
}

TEST_CASE("cbor: trailing bytes and empty input") {
    auto trailing = decode_hex("0100");
    REQUIRE_FALSE(trailing);
    CHECK(has(trailing.error().message, "CBOR at byte 1: 1 byte(s) follow the item"));
    CHECK(has(refusal(decode_hex("80"
                                 "00")),
              "byte(s) follow"));
    auto empty = cbor_decode(std::span<const std::uint8_t>());
    REQUIRE_FALSE(empty);
    CHECK(has(empty.error().message, "the input ends"));
}

TEST_CASE("cbor: an App Attest attestation object built by hand") {
    // {"fmt": "apple-appattest", "attStmt": {"x5c": [leaf, intermediate], "receipt": bytes}, "authData": bytes}
    Buf leaf(600), intermediate(500), receipt(5000), authData(37 + 16 + 2 + 32 + 77);
    for (std::size_t i = 0; i < leaf.size(); ++i) leaf[i] = std::uint8_t(i * 7);
    for (std::size_t i = 0; i < intermediate.size(); ++i) intermediate[i] = std::uint8_t(i * 3 + 1);
    for (std::size_t i = 0; i < receipt.size(); ++i) receipt[i] = std::uint8_t(i);
    for (std::size_t i = 0; i < authData.size(); ++i) authData[i] = std::uint8_t(255 - i);
    const Buf object = map_of(
        {{text_item("fmt"), text_item("apple-appattest")},
         {text_item("attStmt"), map_of({{text_item("x5c"), array_of({bytes_item(leaf), bytes_item(intermediate)})},
                                        {text_item("receipt"), bytes_item(receipt)}})},
         {text_item("authData"), bytes_item(authData)}});

    auto v = cbor_decode(object);
    REQUIRE(v);
    CHECK(v->map_size() == 3);
    CHECK(*v->find_text("fmt")->as_text() == "apple-appattest");
    const CborValue* stmt = v->find_text("attStmt");
    REQUIRE(stmt);
    const CborValue* x5c = stmt->find_text("x5c");
    REQUIRE(x5c);
    REQUIRE(x5c->array());
    REQUIRE(x5c->array()->size() == 2);
    CHECK(bytes_of((*x5c->array())[0]) == leaf);
    CHECK(bytes_of((*x5c->array())[1]) == intermediate);
    CHECK(bytes_of(*stmt->find_text("receipt")) == receipt);
    CHECK(bytes_of(*v->find_text("authData")) == authData);
    // The value outlives the bytes it was read from.
    Buf copy = object;
    auto owned = cbor_decode(copy);
    copy.assign(copy.size(), 0);
    CHECK(*owned->find_text("fmt")->as_text() == "apple-appattest");

    // A wrong shape is a typed error the validator can show.
    CHECK(has(v->find_text("fmt")->as_bytes().error().message, "a text string, not a byte string"));
    CHECK(v->find_text("missing") == nullptr);

    // Every proper prefix is refused, and one extra byte too.
    for (std::size_t cut :
         {std::size_t(0), std::size_t(1), std::size_t(9), std::size_t(30), object.size() / 2, object.size() - 1}) {
        INFO("cut " << cut);
        CHECK_FALSE(cbor_decode(std::span<const std::uint8_t>(object.data(), cut)));
    }
    Buf extra = object;
    extra.push_back(0);
    CHECK_FALSE(cbor_decode(extra));
    // A repeated "fmt" is refused.
    const Buf twice = map_of({{text_item("fmt"), text_item("apple-appattest")}, {text_item("fmt"), text_item("x")}});
    CHECK(has(refusal(cbor_decode(twice)), "appears twice"));
}
