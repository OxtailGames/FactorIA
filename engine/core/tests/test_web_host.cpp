#include <doctest.h>

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

#include "fa/core/web_host.h"

using namespace fa;

namespace {
bool allowed(const char* host, const std::vector<std::string>& list) { return web_host_allowed(host, list); }
}  // namespace

TEST_CASE("web host: exact hosts, case, trailing dot and ports") {
    const std::vector<std::string> list = {"Example.com", "games.example.com:8080"};
    CHECK(allowed("example.com", list));
    CHECK(allowed("EXAMPLE.COM", list));
    CHECK(allowed("example.com.", list));
    CHECK(allowed("example.com:3000", list));  // an entry without a port allows any port
    CHECK_FALSE(allowed("www.example.com", list));
    CHECK_FALSE(allowed("example.org", list));
    CHECK_FALSE(allowed("notexample.com", list));
    CHECK(allowed("games.example.com:8080", list));
    CHECK_FALSE(allowed("games.example.com", list));  // the entry names a port
    CHECK_FALSE(allowed("games.example.com:9090", list));
}

TEST_CASE("web host: wildcard entries match subdomains only") {
    const std::vector<std::string> list = {"*.itch.zone", "localhost"};
    CHECK(allowed("html-classic.itch.zone", list));
    CHECK(allowed("a.b.itch.zone", list));
    CHECK(allowed("A.ITCH.ZONE:443", list));
    CHECK_FALSE(allowed("itch.zone", list));
    CHECK_FALSE(allowed("evilitch.zone", list));
    CHECK_FALSE(allowed("itch.zone.evil.com", list));
    CHECK(allowed("localhost:8080", list));
}

TEST_CASE("web host: empty list allows all, empty host nothing, IPv6 in brackets") {
    CHECK(allowed("anything.example", {}));
    CHECK_FALSE(allowed("", {"example.com"}));
    CHECK(allowed("[::1]:3000", {"[::1]"}));
    CHECK_FALSE(allowed("[::2]", {"[::1]"}));
    CHECK(allowed("[::1]:3000", {"[::1]:3000"}));
    CHECK_FALSE(allowed("[::1]:3001", {"[::1]:3000"}));
    CHECK(allowed("xn--bcher-kva.example", {"xn--bcher-kva.example"}));  // IDN as the browser reports it
}

TEST_CASE("web host: a host that is not a host is allowed by nothing") {
    const std::vector<std::string> list = {"*.example.com", "example.com"};
    CHECK_FALSE(allowed("x@a.example.com", list));
    CHECK_FALSE(allowed("evil.com/@a.example.com", list));
    CHECK_FALSE(allowed("evil.com\\.example.com", list));
    CHECK_FALSE(allowed("evil.com?a.example.com", list));
    CHECK_FALSE(allowed("evil.com#.a.example.com", list));
    CHECK_FALSE(allowed("a.example.com ", list));
    CHECK_FALSE(allowed(" a.example.com", list));
    CHECK_FALSE(allowed("a.exa\tmple.com", list));
    CHECK_FALSE(web_host_allowed(std::string_view("a.example.com\0.evil", 19), list));  // a NUL byte
    CHECK_FALSE(allowed("b\xc3\xbc"
                        "cher.example.com",
                        list));
    CHECK_FALSE(allowed("evil.com%2f.example.com", list));  // a percent-encoded slash is no slash, and no host byte
    CHECK_FALSE(allowed("evil.com%40.example.com", list));
    CHECK_FALSE(allowed("a.example.com:80:80", list));
    CHECK_FALSE(allowed("a.example.com:", list));
    CHECK(allowed("a.example.com", list));
    CHECK(allowed("x@a.example.com", {}));  // no list, no restriction
}

TEST_CASE("web host: ports are compared as numbers") {
    CHECK(allowed("example.com:8080", {"example.com:8080"}));
    CHECK_FALSE(allowed("example.com:8080", {"example.com:08080"}));
    CHECK_FALSE(allowed("example.com:08080", {"example.com:8080"}));
    CHECK_FALSE(allowed("example.com:8080", {"example.com:99999"}));
    CHECK_FALSE(allowed("example.com:0", {"example.com:0"}));
    CHECK_FALSE(allowed("example.com:80a", {"example.com"}));
    CHECK(allowed("[::1]:8080", {"[::1]:8080"}));
    CHECK_FALSE(allowed("[::1]:8080", {"[::1]:080"}));
}

TEST_CASE("web host: IPv6 is compared in its canonical form") {
    CHECK(canonical_ipv6("0:0:0:0:0:0:0:1") == "::1");
    CHECK(canonical_ipv6("::1") == "::1");
    CHECK(canonical_ipv6("::") == "::");
    CHECK(canonical_ipv6("2001:DB8:0:0:1:0:0:1") == "2001:db8::1:0:0:1");
    CHECK(canonical_ipv6("2001:db8:0:0:0:0:0:1") == "2001:db8::1");
    CHECK(canonical_ipv6("1:0:0:2:0:0:3:4") == "1::2:0:0:3:4");     // the first of two equal runs
    CHECK(canonical_ipv6("1:0:2:3:4:5:6:7") == "1:0:2:3:4:5:6:7");  // a single zero group stays
    CHECK(canonical_ipv6("::FFFF:1.2.3.4") == "::ffff:102:304");
    CHECK(canonical_ipv6("0001:2::") == "1:2::");
    CHECK_FALSE(canonical_ipv6("").has_value());
    CHECK_FALSE(canonical_ipv6(":::").has_value());
    CHECK_FALSE(canonical_ipv6("1::2::3").has_value());
    CHECK_FALSE(canonical_ipv6("1:2:3:4:5:6:7").has_value());
    CHECK_FALSE(canonical_ipv6("1:2:3:4:5:6:7:8:9").has_value());
    CHECK_FALSE(canonical_ipv6("12345::").has_value());
    CHECK_FALSE(canonical_ipv6("fe80::1%eth0").has_value());
    CHECK_FALSE(canonical_ipv6("1.2.3.4").has_value());
    CHECK_FALSE(canonical_ipv6("::1.2.3").has_value());
    CHECK(canonical_ipv6("::1.2.3.4") == "::102:304");
    CHECK(canonical_ipv6("1:2:3:4:5:6:1.2.3.4") == "1:2:3:4:5:6:102:304");
    CHECK(allowed("[::1]", {"[0:0:0:0:0:0:0:1]"}));
    CHECK(allowed("[0:0:0:0:0:0:0:1]:3000", {"[::1]"}));
    CHECK_FALSE(allowed("[::1", {"[::1]"}));
    CHECK_FALSE(allowed("[::1]x", {"[::1]"}));
}

TEST_CASE("web host: a wildcard never covers an IP address") {
    CHECK_FALSE(allowed("a.1.2.3", {"*.1.2.3"}));
    CHECK_FALSE(allowed("9.1.2.3", {"*.1.2.3"}));
    CHECK_FALSE(allowed("9.1.2.3.4", {"*.1.2.3.4"}));
    CHECK_FALSE(
        allowed("a.example.1", {"*.example.1"}));  // the last label is numeric: a browser reads it as an address
    CHECK(allowed("a.example.com", {"*.example.com"}));
    CHECK(allowed("a.example.c0m", {"*.example.c0m"}));
}

TEST_CASE("web origin: scheme, host, wildcard and port, as the frame-ancestors header reads them") {
    const std::vector<std::string> list = {"https://itch.io", "https://*.itch.zone", "http://localhost:8080"};
    CHECK(web_origin_allowed("https://itch.io", list));
    CHECK(web_origin_allowed("HTTPS://ITCH.IO", list));
    CHECK(web_origin_allowed("https://itch.io:443", list));         // the default port is the same origin
    CHECK_FALSE(web_origin_allowed("https://itch.io:8443", list));  // an entry without a port: the default one only
    CHECK_FALSE(web_origin_allowed("http://itch.io", list));
    CHECK(web_origin_allowed("https://html-classic.itch.zone", list));
    CHECK_FALSE(web_origin_allowed("https://itch.zone", list));
    CHECK_FALSE(web_origin_allowed("https://evilitch.io", list));
    CHECK(web_origin_allowed("http://localhost:8080", list));
    CHECK_FALSE(web_origin_allowed("http://localhost:8081", list));
    CHECK_FALSE(web_origin_allowed("http://localhost", list));
    CHECK_FALSE(web_origin_allowed("null", list));
    CHECK_FALSE(web_origin_allowed("", list));
    CHECK_FALSE(web_origin_allowed("itch.io", list));
    CHECK_FALSE(web_origin_allowed("https://itch.io/path", list));
    CHECK_FALSE(web_origin_allowed("https://itch.io@evil.com", list));
    CHECK_FALSE(web_origin_allowed("https://itch.io", {}));
    CHECK_FALSE(web_origin_allowed("ftp://itch.io", std::vector<std::string>{"ftp://itch.io"}));
}

TEST_CASE("web host: loopback hosts") {
    CHECK(web_host_is_loopback("localhost"));
    CHECK(web_host_is_loopback("LOCALHOST:8080"));
    CHECK(web_host_is_loopback("127.0.0.1:9000"));
    CHECK(web_host_is_loopback("[::1]:9000"));
    CHECK(web_host_is_loopback("game.localhost"));
    CHECK_FALSE(web_host_is_loopback("localhost.evil.com"));
    CHECK_FALSE(web_host_is_loopback("notlocalhost"));
    CHECK_FALSE(web_host_is_loopback("127.0.0.2"));
    CHECK_FALSE(web_host_is_loopback(""));
}

namespace {
const std::vector<std::string> kNone;

WebHostInputs page(const char* host, bool framed = false, std::vector<std::string> ancestors = {}) {
    WebHostInputs in;
    in.host = host;
    in.origin = std::string("https://") + host;
    in.framed = framed;
    in.ancestors = std::move(ancestors);
    return in;
}
}  // namespace

TEST_CASE("web host verdict: no lists, no check") {
    CHECK(web_host_verdict(page("anywhere.example"), kNone, kNone).allow());
    CHECK(web_host_verdict(page("anywhere.example", true), kNone, kNone).allow());
    CHECK(web_host_verdict(page("anywhere.example", true, {"https://evil.example"}), kNone, kNone).allow());
}

TEST_CASE("web host verdict: allowedHosts") {
    const std::vector<std::string> hosts = {"games.example.com", "*.itch.zone"};
    CHECK(web_host_verdict(page("games.example.com"), hosts, kNone).allow());
    const WebHostVerdict bad = web_host_verdict(page("copy.example.net"), hosts, kNone);
    CHECK(bad.refusal == WebHostRefusal::Host);
    CHECK(bad.reason.find("copy.example.net") != std::string::npos);
    CHECK(bad.reason.find("games.example.com") == std::string::npos);  // never tells what is allowed
    CHECK(web_host_verdict(page("x.itch.zone"), hosts, kNone).refusal == WebHostRefusal::None);
    CHECK(web_host_verdict(page(""), hosts, kNone).refusal == WebHostRefusal::Host);  // a page from a file
    // The developer's own computer needs no entry.
    CHECK(web_host_verdict(page("localhost:8080"), hosts, kNone).allow());
    CHECK(web_host_verdict(page("127.0.0.1:3000"), hosts, kNone).allow());
    CHECK(web_host_verdict(page("[::1]:3000"), hosts, kNone).allow());
}

TEST_CASE("web host verdict: framed with no frameAncestors is refused unless the frame is the page's own origin") {
    const std::vector<std::string> hosts = {"games.example.com"};
    CHECK(web_host_verdict(page("games.example.com", true, {"https://other.example"}), hosts, kNone).refusal ==
          WebHostRefusal::Framed);
    CHECK(web_host_verdict(page("games.example.com", true), hosts, kNone).refusal == WebHostRefusal::FramedUnknown);
    CHECK(web_host_verdict(page("games.example.com", true, {"https://games.example.com"}), hosts, kNone).allow());
    CHECK(web_host_verdict(page("games.example.com", true, {"https://GAMES.example.com"}), hosts, kNone).allow());
    CHECK(web_host_verdict(page("games.example.com", false), hosts, kNone).allow());
}

TEST_CASE("web host verdict: frameAncestors, every ancestor, and an unknown one") {
    const std::vector<std::string> hosts = {"*.itch.zone"};
    const std::vector<std::string> frames = {"https://itch.io"};
    CHECK(web_host_verdict(page("a.itch.zone", true, {"https://itch.io"}), hosts, frames).allow());
    CHECK(web_host_verdict(page("a.itch.zone", true, {"https://evil.example"}), hosts, frames).refusal ==
          WebHostRefusal::Framed);
    // location.ancestorOrigins lists the whole chain: one stranger above is enough.
    CHECK(web_host_verdict(page("a.itch.zone", true, {"https://itch.io", "https://evil.example"}), hosts, frames)
              .refusal == WebHostRefusal::Framed);
    CHECK(web_host_verdict(page("a.itch.zone", true, {"null"}), hosts, frames).refusal == WebHostRefusal::Framed);
    CHECK(web_host_verdict(page("a.itch.zone", true), hosts, frames).refusal == WebHostRefusal::FramedUnknown);
    CHECK(web_host_verdict(page("a.itch.zone"), hosts, frames).allow());  // not framed
    // Only frameAncestors: any host, but framing is checked.
    CHECK(web_host_verdict(page("anywhere.example"), kNone, frames).allow());
    CHECK(web_host_verdict(page("anywhere.example", true, {"https://itch.io"}), kNone, frames).allow());
    CHECK(web_host_verdict(page("anywhere.example", true, {"https://evil.example"}), kNone, frames).refusal ==
          WebHostRefusal::Framed);
    // Both wrong: the host is the reason.
    CHECK(web_host_verdict(page("copy.example", true, {"https://evil.example"}), hosts, frames).refusal ==
          WebHostRefusal::Host);
}

TEST_CASE("web access rules: read from the project's factoria.json as written, whatever is in it") {
    Json raw = parse_json(R"({"export": {"web": {"allowedHosts": ["a.example", 3, "*.b.example"],
        "fallbackUrl": "https://example.com/play", "frameAncestors": ["https://itch.io"]}}})")
                   .value();
    WebAccessRules r = web_access_rules(raw);
    CHECK(r.active());
    CHECK(r.allowedHosts == std::vector<std::string>{"a.example", "*.b.example"});
    CHECK(r.frameAncestors == std::vector<std::string>{"https://itch.io"});
    CHECK(r.fallbackUrl == "https://example.com/play");
    // Mixed types: only the strings of each list are read, in order; a list of the wrong type is skipped as a whole.
    WebAccessRules mixed =
        web_access_rules(parse_json(R"({"export": {"web": {"allowedHosts": [null, "a.example", {}, true, "b.example"],
            "frameAncestors": [1, "https://itch.io", ["x"]], "fallbackUrl": ["https://example.com"]}}})")
                             .value());
    CHECK(mixed.allowedHosts == std::vector<std::string>{"a.example", "b.example"});
    CHECK(mixed.frameAncestors == std::vector<std::string>{"https://itch.io"});
    CHECK(mixed.fallbackUrl.empty());

    CHECK_FALSE(web_access_rules(Json::object()).active());
    CHECK_FALSE(web_access_rules(Json::array()).active());
    CHECK_FALSE(web_access_rules(parse_json(R"({"export": 3})").value()).active());
    CHECK_FALSE(web_access_rules(parse_json(R"({"export": {"web": []}})").value()).active());
    CHECK_FALSE(web_access_rules(parse_json(R"({"export": {"web": {"allowedHosts": "a.example"}}})").value()).active());
    CHECK(web_access_rules(parse_json(R"({"export": {"web": {"fallbackUrl": 5}}})").value()).fallbackUrl.empty());
}

TEST_CASE("web host: a fallback address the player may navigate to") {
    CHECK(web_fallback_url_usable("https://example.com/play?x=1#top"));
    CHECK(web_fallback_url_usable("HTTPS://example.com"));
    CHECK(web_fallback_url_usable("http://localhost:8080/play"));
    CHECK(web_fallback_url_usable("http://127.0.0.1/play"));
    CHECK_FALSE(web_fallback_url_usable("http://example.com/play"));
    CHECK_FALSE(web_fallback_url_usable("javascript:alert(1)"));
    CHECK_FALSE(web_fallback_url_usable("data:text/html,x"));
    CHECK_FALSE(web_fallback_url_usable("//example.com"));
    CHECK_FALSE(web_fallback_url_usable(""));
    CHECK_FALSE(web_fallback_url_usable("https://"));
    CHECK_FALSE(web_fallback_url_usable("https://user@example.com"));
    CHECK_FALSE(web_fallback_url_usable("https://example.com/a b"));
    CHECK_FALSE(web_fallback_url_usable("https://example.com/\"onload="));
    CHECK_FALSE(web_fallback_url_usable("https://example.com/'x"));
    CHECK_FALSE(web_fallback_url_usable("https://example.com/<x>"));
    CHECK_FALSE(web_fallback_url_usable("https://example.com\\evil"));
    CHECK_FALSE(web_fallback_url_usable("https://example.com/\x01"));
}
