// scene.set_parent: the command the editor's entity tree uses to reparent by drag and drop.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Set Parent Test",
  "id": "com.example.setparent",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "box", "components": { "Transform": { "position": [100, 0, 0] } } },
    { "id": "kid", "components": { "Transform": { "position": [130, 0, 0] } } }
  ]
})";

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_setparent_test").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << kScene;
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
    }
    ~Session() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    CommandResult call(const std::string& cmd, const char* args) {
        return engine.commands().call(cmd, Json::parse(args));
    }
};

}  // namespace

TEST_CASE("scene.set_parent: keeps the world position by default, or the local Transform on request") {
    Session s;
    auto r = s.call("scene.set_parent", R"({"id":"kid","parent":"box"})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["parent"] == "box");
    r = s.call("scene.get_entity", R"({"id":"kid"})");
    CHECK(r.result["parent"] == "box");
    CHECK(r.result["components"]["Transform"]["position"][0].get<double>() ==
          doctest::Approx(30));  // world x stays 130

    REQUIRE(s.call("scene.set_parent", R"({"id":"kid","parent":""})").ok);  // "" = top level
    r = s.call("scene.get_entity", R"({"id":"kid"})");
    CHECK_FALSE(r.result.contains("parent"));
    CHECK(r.result["components"]["Transform"]["position"][0].get<double>() == doctest::Approx(130));

    REQUIRE(s.call("scene.set_parent", R"({"id":"kid","parent":"box","keepWorldTransform":false})").ok);
    r = s.call("scene.get_entity", R"({"id":"kid"})");
    CHECK(r.result["components"]["Transform"]["position"][0].get<double>() == doctest::Approx(130));  // local kept

    r = s.call("scene.set_parent", R"({"id":"kid","parent":null})");
    REQUIRE(r.ok);
    CHECK(r.result["parent"].is_null());
}

TEST_CASE("scene.set_parent: refuses cycles and unknown ids with a hint") {
    Session s;
    REQUIRE(s.call("scene.set_parent", R"({"id":"kid","parent":"box"})").ok);
    auto r = s.call("scene.set_parent", R"({"id":"box","parent":"kid"})");
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("cycle") != std::string::npos);
    CHECK_FALSE(r.error["hint"].get<std::string>().empty());
    CHECK_FALSE(s.call("scene.set_parent", R"({"id":"box","parent":"box"})").ok);

    r = s.call("scene.set_parent", R"({"id":"kid","parent":"bxo"})");  // a typo suggests the real id
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("box") != std::string::npos);
    CHECK_FALSE(s.call("scene.set_parent", R"({"id":"nobody"})").ok);
    r = s.call("scene.get_entity", R"({"id":"kid"})");
    CHECK(r.result["parent"] == "box");  // refused calls changed nothing
}

TEST_CASE("scene.set_parent: index places the child among its siblings and bad indexes teach") {
    Session s;
    REQUIRE(s.call("scene.spawn", R"({"id":"x","parent":"box"})").ok);
    REQUIRE(s.call("scene.spawn", R"({"id":"y","parent":"box"})").ok);
    auto order = [&] {
        std::string out;
        const auto got = s.call("scene.get_entity", R"({"id":"box"})");
        for (const auto& c : got.result["children"]) out += (out.empty() ? "" : ",") + c["id"].get<std::string>();
        return out;
    };
    auto r = s.call("scene.spawn", R"({"id":"z","parent":"box","index":0})");
    REQUIRE(r.ok);
    CHECK(order() == "z,x,y");
    r = s.call("scene.set_parent", R"({"id":"kid","parent":"box","index":1})");
    REQUIRE(r.ok);
    CHECK(r.result["index"] == 1);
    CHECK(order() == "z,kid,x,y");
    r = s.call("scene.set_parent", R"({"id":"z","parent":"box","index":3})");  // within the same parent: 3 others
    REQUIRE(r.ok);
    CHECK(order() == "kid,x,y,z");
    r = s.call("scene.set_parent", R"({"id":"z","parent":"box","index":4})");
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("0 to 3") != std::string::npos);
    CHECK_FALSE(s.call("scene.set_parent", R"({"id":"z","parent":"box","index":-1})").ok);
    CHECK_FALSE(s.call("scene.set_parent", R"({"id":"z","parent":null,"index":0})").ok);
    CHECK_FALSE(s.call("scene.spawn", R"({"id":"w","parent":"box","index":9})").ok);
    CHECK(order() == "kid,x,y,z");
}

TEST_CASE("scene.set_parent: positionReset says the child went to the slot of a parent that lays out") {
    Session s;
    REQUIRE(s.call("scene.set_component", R"({"id":"box","component":"Panel","fields":{"layout":"column"}})").ok);
    REQUIRE(s.call("scene.set_component", R"({"id":"kid","component":"Button","fields":{}})").ok);
    auto r = s.call("scene.set_parent", R"({"id":"kid","parent":"box","keepWorldTransform":false})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK_FALSE(r.result.contains("positionReset"));  // the local Transform was kept on request
    REQUIRE(s.call("scene.set_parent", R"({"id":"kid","parent":""})").ok);
    r = s.call("scene.set_parent", R"({"id":"kid","parent":"box"})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["positionReset"] == true);
    r = s.call("scene.get_entity", R"({"id":"kid"})");
    CHECK(r.result["components"]["Transform"]["position"][0].get<double>() == doctest::Approx(0));
    r = s.call("scene.set_parent", R"({"id":"kid","parent":"box","index":0})");  // the same parent: only the order
    REQUIRE(r.ok);
    CHECK_FALSE(r.result.contains("positionReset"));
}

// ---- expectedRevision (scene.get_entity / list_entities `revision`; set_component, remove_component, set_parent, destroy)
TEST_CASE("expectedRevision: a stale scene.set_component fails with stale_revision and the current value, a fresh one "
          "passes") {
    Session s;
    auto rev = [&](const char* id) {
        CommandResult g = s.call("scene.get_entity", (std::string("{\"id\":\"") + id + "\"}").c_str());
        REQUIRE_MESSAGE(g.ok, g.error.dump());
        REQUIRE(g.result.contains("revision"));
        return g.result["revision"].get<std::uint64_t>();
    };
    const std::uint64_t r1 = rev("box");
    CommandResult list = s.call("scene.list_entities", "{}");
    REQUIRE(list.ok);
    bool listed = false;
    for (const Json& e : list.result["entities"])
        if (e["id"] == "box") listed = e["revision"].get<std::uint64_t>() == r1;
    CHECK(listed);
    CHECK(rev("box") == r1);  // reading changes nothing

    // Somebody else edits the entity.
    CommandResult other =
        s.call("scene.set_component", R"({"id":"box","component":"Transform","fields":{"position":[7,0,0]}})");
    REQUIRE_MESSAGE(other.ok, other.error.dump());
    const std::uint64_t r2 = rev("box");
    CHECK(r2 > r1);
    CHECK(other.result["revision"].get<std::uint64_t>() == r2);

    // A stale write is refused, changes nothing and teaches.
    CommandResult stale = s.call(
        "scene.set_component",
        (std::string(R"({"id":"box","component":"Transform","fields":{"position":[99,0,0]},"expectedRevision":)") +
         std::to_string(r1) + "}")
            .c_str());
    CHECK(!stale.ok);
    CHECK(stale.error["code"] == "stale_revision");
    const std::string msg = stale.error["message"].get<std::string>();
    CHECK(msg.find(std::to_string(r2)) != std::string::npos);
    const std::string hint = stale.error["hint"].get<std::string>();
    CHECK(hint.find("Transform") != std::string::npos);
    CHECK(hint.find("[7.0,0.0,0.0]") != std::string::npos);  // the current value
    CHECK(hint.find("scene.get_entity") != std::string::npos);
    CHECK(rev("box") == r2);  // a refused call moves nothing
    CommandResult still = s.call("scene.get_entity", R"({"id":"box"})");
    CHECK(still.result["components"]["Transform"]["position"][0] == 7.0);

    // The current revision passes, and the answer carries the next one.
    CommandResult fresh = s.call(
        "scene.set_component",
        (std::string(R"({"id":"box","component":"Transform","fields":{"position":[8,0,0]},"expectedRevision":)") +
         std::to_string(r2) + "}")
            .c_str());
    REQUIRE_MESSAGE(fresh.ok, fresh.error.dump());
    CHECK(fresh.result["revision"].get<std::uint64_t>() > r2);

    // Without the field nothing is checked.
    CommandResult plain =
        s.call("scene.set_component", R"({"id":"box","component":"Transform","fields":{"position":[9,0,0]}})");
    CHECK(plain.ok);

    // A bad value is refused with its pointer, and SceneSettings has no revision to compare.
    CommandResult bad =
        s.call("scene.set_component", R"({"id":"box","component":"Transform","fields":{},"expectedRevision":-1})");
    CHECK(!bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/expectedRevision") != std::string::npos);
    CommandResult settings =
        s.call("scene.set_component", R"({"component":"SceneSettings","fields":{},"expectedRevision":1})");
    CHECK(!settings.ok);
    CHECK(settings.error["code"] == "invalid_argument");
}

TEST_CASE(
    "expectedRevision: remove_component, set_parent and destroy refuse a stale revision and accept the current one") {
    Session s;
    auto rev = [&](const char* id) {
        return s.call("scene.get_entity", (std::string("{\"id\":\"") + id + "\"}").c_str())
            .result["revision"]
            .get<std::uint64_t>();
    };
    REQUIRE(s.call("scene.set_component", R"({"id":"box","component":"Sprite","fields":{}})").ok);
    const std::uint64_t old = rev("box");
    REQUIRE(s.call("scene.set_component", R"({"id":"box","component":"Sprite","fields":{"layer":3}})").ok);
    const std::uint64_t now = rev("box");
    CHECK(now > old);
    auto with = [](const char* base, std::uint64_t r) {
        Json j = Json::parse(base);
        j["expectedRevision"] = r;
        return j;
    };

    CommandResult rm =
        s.engine.commands().call("scene.remove_component", with(R"({"id":"box","component":"Sprite"})", old));
    CHECK(!rm.ok);
    CHECK(rm.error["code"] == "stale_revision");
    CHECK(rm.error["hint"].get<std::string>().find("\"layer\":3") != std::string::npos);
    CHECK(s.call("scene.get_entity", R"({"id":"box"})").result["components"].contains("Sprite"));

    const std::uint64_t kidOld = rev("kid");
    REQUIRE(s.call("scene.set_component", R"({"id":"kid","component":"Transform","fields":{"position":[1,2,0]}})").ok);
    CHECK(rev("kid") != kidOld);
    CommandResult mv = s.engine.commands().call("scene.set_parent", with(R"({"id":"kid","parent":"box"})", kidOld));
    CHECK(!mv.ok);
    CHECK(mv.error["code"] == "stale_revision");
    CHECK(mv.error["hint"].get<std::string>().find("\"id\":\"kid\"") != std::string::npos);
    CHECK(s.call("scene.get_entity", R"({"id":"kid"})").result.contains("parent") == false);
    CommandResult mv2 =
        s.engine.commands().call("scene.set_parent", with(R"({"id":"kid","parent":"box"})", rev("kid")));
    REQUIRE_MESSAGE(mv2.ok, mv2.error.dump());
    CHECK(mv2.result["revision"].get<std::uint64_t>() == rev("kid"));

    const std::uint64_t kidMoved = rev("kid");
    REQUIRE(s.call("scene.set_component", R"({"id":"kid","component":"Transform","fields":{"position":[3,4,0]}})").ok);
    CommandResult kill = s.engine.commands().call("scene.destroy", with(R"({"id":"kid"})", kidMoved));
    CHECK(!kill.ok);
    CHECK(kill.error["code"] == "stale_revision");
    CHECK(s.call("scene.get_entity", R"({"id":"kid"})").ok);
    CHECK(s.engine.commands().call("scene.remove_component", with(R"({"id":"box","component":"Sprite"})", now)).ok);
    CHECK(s.engine.commands().call("scene.destroy", with(R"({"id":"kid"})", rev("kid"))).ok);
    CHECK(!s.call("scene.get_entity", R"({"id":"kid"})").ok);
}

TEST_CASE("expectedRevision: a float that is a whole number is accepted, null, a fraction or a string is refused") {
    Session s;
    const Json g = s.call("scene.get_entity", R"({"id":"box"})").result;
    const std::uint64_t r = g["revision"].get<std::uint64_t>();
    auto set = [&](Json expected) {
        Json a = Json::parse(R"({"id":"box","component":"Transform","fields":{"position":[1,1,0]}})");
        a["expectedRevision"] = std::move(expected);
        return s.engine.commands().call("scene.set_component", a);
    };
    CommandResult asFloat = set(Json(double(r)));  // a script's number arrives as a double
    CHECK_MESSAGE(asFloat.ok, asFloat.error.dump());
    for (Json bad : {Json(nullptr), Json(1.5), Json("3"), Json(true), Json::array()}) {
        CommandResult r2 = set(bad);
        CHECK(!r2.ok);
        // The schema refuses a wrong type ("invalid_arguments"), the handler a negative number ("invalid_argument"): either way
        // the answer names the field.
        CHECK(r2.error.dump().find("expectedRevision") != std::string::npos);
    }
    const std::uint64_t now = s.call("scene.get_entity", R"({"id":"box"})").result["revision"].get<std::uint64_t>();
    CommandResult stale = set(Json(double(r)));  // the float form of an old revision is stale like the integer one
    CHECK(!stale.ok);
    CHECK(stale.error["code"] == "stale_revision");
    CHECK(s.call("scene.get_entity", R"({"id":"box"})").result["revision"].get<std::uint64_t>() == now);
}

namespace {
bool valid_utf8(const std::string& t) {
    for (std::size_t i = 0; i < t.size();) {
        const unsigned char c = static_cast<unsigned char>(t[i]);
        const std::size_t n = c < 0x80 ? 1 : (c >> 5) == 6 ? 2 : (c >> 4) == 14 ? 3 : (c >> 3) == 30 ? 4 : 0;
        if (n == 0 || i + n > t.size()) return false;
        for (std::size_t k = 1; k < n; ++k)
            if ((static_cast<unsigned char>(t[i + k]) & 0xC0) != 0x80) return false;
        i += n;
    }
    return true;
}
}  // namespace

TEST_CASE("expectedRevision: the component JSON in the hint is cut at a character boundary") {
    Session s;
    // A long text of 3-byte characters; the lead-in changes where the 2 KB cut falls, so one of the three cuts a character.
    for (std::size_t lead = 0; lead < 3; ++lead) {
        std::string text(lead, 'a');
        for (int i = 0; i < 2000; ++i) text += "\xE2\x82\xAC";  // the euro sign
        Json a = Json::object({{"id", "box"}, {"component", "Text"}, {"fields", Json::object({{"text", text}})}});
        CommandResult set = s.engine.commands().call("scene.set_component", a);
        REQUIRE_MESSAGE(set.ok, set.error.dump());
        const std::uint64_t r = s.call("scene.get_entity", R"({"id":"box"})").result["revision"].get<std::uint64_t>();
        REQUIRE(
            s.call("scene.set_component", R"({"id":"box","component":"Transform","fields":{"position":[2,2,0]}})").ok);
        Json stale = Json::object({{"id", "box"}, {"component", "Text"}, {"expectedRevision", r}});
        CommandResult res = s.engine.commands().call("scene.set_component", stale);
        REQUIRE(!res.ok);
        const std::string hint = res.error["hint"].get<std::string>();
        CHECK(hint.find("(cut;") != std::string::npos);
        CHECK(valid_utf8(hint));
    }
}
