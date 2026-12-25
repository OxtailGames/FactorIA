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
    book.reset();
    CHECK(!book.set());
}

namespace {

// What the game hears of the changes since it last looked, "found door, saved door".
struct Heard {
    SetPtr last;
    std::string operator()(const SetPtr& next) {
        constexpr const char* kKinds[] = {"found", "lost", "saved", "notFound", "failed", "removed"};
        std::string out;
        for (const Change& c : changes(last, next)) {
            if (!out.empty()) out += ", ";
            out += std::string(kKinds[static_cast<std::size_t>(c.kind)]) + " " + c.name;
        }
        last = next;
        return out;
    }
};

Request request(Request::Kind kind, const char* name, const std::string& id = {}) {
    Request r;
    r.kind = kind;
    r.name = name;
    r.id = id;
    return r;
}

}  // namespace

TEST_CASE("anchors: every request is answered, also one that changes nothing else") {
    using Kind = Request::Kind;
    Simulated headset;
    Heard heard;
    const auto after = [&](Kind kind, const char* name, const std::string& id = {}) {
        headset.apply(request(kind, name, id));
        return heard(headset.set());
    };
    CHECK(after(Kind::Create, "door") == "found door");
    CHECK(after(Kind::Create, "door") == "found door");  // one that is tracked already
    CHECK(after(Kind::Save, "door") == "saved door");
    CHECK(after(Kind::Save, "door") == "saved door");  // not moved since
    const std::string id = headset.set()->find("door")->saved;
    CHECK(after(Kind::Load, "door", id) == "found door");  // loaded already: found, and saved says nothing
    CHECK(after(Kind::Load, "lamp", "sim:nothing") == "notFound lamp");
    CHECK(after(Kind::Load, "lamp", "sim:nothing") == "notFound lamp");
    CHECK(after(Kind::Save, "lamp") == "failed lamp");
    CHECK(after(Kind::Save, "lamp") == "failed lamp");  // the same refusal again
    CHECK(after(Kind::Remove, "nothing") == "removed nothing");
    CHECK(after(Kind::Remove, "nothing") == "removed nothing");
    CHECK(after(Kind::Remove, "lamp") == "removed lamp");

    for (std::size_t i = 1; i < kMaxAnchors; ++i) after(Kind::Create, std::to_string(i).c_str());
    REQUIRE(headset.set()->anchors.size() == kMaxAnchors);
    CHECK(after(Kind::Create, "more") == "failed more");
    CHECK(headset.set()->replies.back().error.find("already 64 anchors") != std::string::npos);
    CHECK(after(Kind::Create, "more") == "failed more");
    CHECK(after(Kind::Load, "more", id) == "failed more");
    CHECK(after(Kind::Save, "more") == "failed more");
    CHECK(headset.set()->anchors.size() == kMaxAnchors);
    CHECK_FALSE(headset.set()->find("more"));

    // The answers are part of what a recording holds: read back, they are the same set.
    auto read = anchors::from_json(to_json(headset.set()), "");
    REQUIRE(read.ok());
    CHECK(read.value()->anchors == headset.set()->anchors);
    CHECK(read.value()->replies == headset.set()->replies);
    CHECK(Heard{headset.set()}(read.value()).empty());

    for (std::size_t i = 0; i < 2 * kMaxReplies; ++i) headset.apply(request(Kind::Remove, "nothing"));
    CHECK(headset.set()->replies.size() == kMaxReplies);
}

TEST_CASE("anchors: a reply that is wrong is refused") {
    const auto with = [](const Json& replies) {
        return error_of(Json{{"anchors", Json::array()}, {"replies", replies}});
    };
    CHECK(with(Json::array({{{"number", 1}, {"name", "door"}, {"removed", true}}})).empty());
    CHECK(with(Json(1)).find("/xr/anchors/replies") != std::string::npos);
    CHECK(with(Json::array({1})).find("/replies/0") != std::string::npos);
    CHECK(with(Json::array({{{"name", "door"}}})).find("/replies/0") != std::string::npos);
    CHECK(with(Json::array({{{"number", 1e30}, {"name", "door"}}})).find("/replies/0") != std::string::npos);
    Json many = Json::array();
    for (std::size_t i = 0; i <= kMaxReplies; ++i) many.push_back({{"number", i + 1}, {"name", "door"}});
    CHECK(with(many).find("at most 64") != std::string::npos);
}
