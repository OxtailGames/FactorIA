// The embedded table of ad networks (fa/tooling/ad_networks.h): every network says what the checks and the docs need.
#include <doctest.h>

#include <set>

#include "fa/tooling/ad_networks.h"

using namespace fa;

TEST_CASE("ad networks: the embedded table is there and every network has the fields the checks need") {
    const Json& all = ad_networks();
    REQUIRE(all.is_object());
    CHECK(all.value("checkedOn", "").size() == 10);  // a date, YYYY-MM-DD
    REQUIRE(all.contains("networks"));
    REQUIRE(all["networks"].is_array());
    CHECK(all["networks"].size() >= 5);
    std::set<std::string> ids;
    for (const Json& n : all["networks"]) {
        const std::string id = n.value("id", "");
        INFO("network " << id);
        CHECK_FALSE(id.empty());
        CHECK(ids.insert(id).second);  // ids are unique
        CHECK_FALSE(n.value("name", "").empty());
        CHECK(n.contains("maxBytes"));
        CHECK(n.value("maxBytes", std::uint64_t(0)) > 0);
        const std::string measured = n.value("measuredOn", "");
        CHECK((measured == "zip" || measured == "html"));
        REQUIRE(n.contains("api"));
        CHECK_FALSE(n["api"].value("kind", "").empty());
        REQUIRE(n.contains("sources"));
        CHECK(n["sources"].is_array());
        CHECK_FALSE(n["sources"].empty());
    }
}

TEST_CASE("ad networks: ad_network finds an entry by id, any case, and gives null for an unknown one") {
    const Json google = ad_network("Google");
    REQUIRE(google.is_object());
    CHECK(google.value("id", "") == "google");
    CHECK(ad_network("no-such-network").is_null());
}
