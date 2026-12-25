// Anchors as a device or a recording reports them (fa/platform/anchors.h): what is refused and what a change is.
#include <doctest.h>

#include <limits>
#include <string>

#include "fa/platform/anchors.h"

using namespace fa;
using namespace fa::anchors;

namespace {

std::string error_of(const Json& list) {
    auto r = anchors::from_json(list, "/xr/anchors");
    return r ? std::string() : r.error().to_string();
}

Json one(const char* name = "poster") {
    return Json{{"name", name}, {"state", "tracked"}, {"position", {0, 1, -2}}, {"rotation", {0, 0, 0, 1}}};
}

}  // namespace

TEST_CASE("anchors: what a device or a recording says is checked before it is kept") {
    CHECK(error_of(Json::array({one()})).empty());
    Json many = Json::array();
    for (std::size_t i = 0; i <= kMaxAnchors; ++i) many.push_back(one(std::to_string(i).c_str()));
    CHECK(error_of(many).find("at most 64") != std::string::npos);
    CHECK(error_of(Json{{"name", "poster"}}).find("array") != std::string::npos);
    CHECK(error_of(Json::array({1})).find("/xr/anchors/0") != std::string::npos);
    CHECK(error_of(Json::array({one(), one()})).find("/xr/anchors/1/name") != std::string::npos);
    CHECK(error_of(Json::array({one("")})).find("/0/name") != std::string::npos);
    CHECK(error_of(Json::array({one(std::string(kMaxName + 1, 'n').c_str())})).find("/0/name") != std::string::npos);
    const auto with = [](const char* key, const Json& value) {
        Json a = one();
        a[key] = value;
        return Json::array({a});
    };
    const double nan = std::numeric_limits<double>::quiet_NaN();
    const double inf = std::numeric_limits<double>::infinity();
    for (const Json& bad : {Json{0, nan, 0}, Json{inf, 0, 0}, Json{0, 0, 1e9}, Json{0, 0}, Json{0, 0, "1"}})
        CHECK(error_of(with("position", bad)).find("/0/position") != std::string::npos);
    CHECK(error_of(with("rotation", Json{0, 0, 0, 0})).find("/0/rotation") != std::string::npos);
    CHECK(error_of(with("rotation", Json{nan, 0, 0, 1})).find("/0/rotation") != std::string::npos);
    CHECK(error_of(with("state", "asleep")).find("asleep") != std::string::npos);

    // The device's own name and message are cut, not refused.
    auto cut = anchors::from_json(with("saved", std::string(10000, 's')), "");
    REQUIRE(cut.ok());
    CHECK(cut.value()->find("poster")->saved.size() == kMaxId);
}

TEST_CASE("anchors: a book holds at most 64 and publishes the same set while nothing changes") {
    Book book;
    CHECK(!book.set());
    for (std::size_t i = 0; i < kMaxAnchors; ++i) {
        Anchor a;
        a.name = std::to_string(i);
        CHECK(book.put(a));
    }
    Anchor more;
    more.name = "more";
    CHECK_FALSE(book.put(more));
    const SetPtr full = book.set();
    CHECK(book.set() == full);
    Anchor same;
    same.name = "0";
    CHECK(book.put(same));
    CHECK(book.set() == full);
    book.erase("0");
    CHECK(book.set() != full);
    CHECK(book.put(more));
}
