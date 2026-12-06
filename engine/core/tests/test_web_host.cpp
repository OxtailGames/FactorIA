#include <doctest.h>

#include <string>
#include <vector>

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
