// The layout rules for a headset (docs/UI_WORLD.md, "Layout checks"): what ui.check_layout says of an XR scene.
#include <algorithm>
#include <string>
#include <vector>

#include "fa/ui/ui.h"
#include "fa/ui/xr_layout.h"
#include "xr_interaction_room.h"

using namespace fa;
using xrtest::Room;

namespace {

// A canvas of 40 x 30 cm with one child, at `position` in the room.
std::string canvas(const std::string& id, const std::string& position, const std::string& child) {
    return R"({"id":")" + id + R"(","components":{"Transform":{"position":)" + position +
           R"(},"WorldCanvas":{"size":[0.4,0.3]}},"children":[{"id":")" + id + R"(Child","components":)" + child +
           "}]}";
}

std::vector<std::string> findings(Room& room) {
    const Json r = room.call("ui.check_layout", Json{{"current", true}, {"pseudo", false}});
    std::vector<std::string> out;
    for (const Json& i : r.at("issues")) {
        const std::string kind = i.value("kind", std::string());
        if (kind.starts_with("xr")) {
            CHECK_FALSE(i.value("message", std::string()).empty());
            CHECK_FALSE(i.value("fix", std::string()).empty());
            out.push_back(kind + " " + i.value("entity", std::string()));
        }
    }
    std::sort(out.begin(), out.end());
    CHECK(r.value("ok", true) == r.at("issues").empty());
    return out;
}

}  // namespace

TEST_CASE("xr layout: a canvas that reads and presses well has no findings") {
    Room room(canvas("good", "[0,1.4,-1]", R"({"Button":{"size":[200,60],"text":"Play","fontSize":32}})"));
    CHECK(findings(room).empty());
}

TEST_CASE("xr layout: small text and targets, a canvas in the eyes or overhead, and a HUD no eye sees") {
    Room room(canvas("far", "[0,1.6,-3]", R"({"Text":{"space":"screen","text":"Hello","fontSize":14}})") + "," +
              canvas("close", "[0,1.6,-0.2]", R"({"Panel":{}})") + "," +
              canvas("small", "[0.3,1.4,-0.4]", R"({"Button":{"size":[10,10],"text":""}})") + "," +
              canvas("overhead", "[0,3.5,-1]", R"({"Panel":{}})") + "," +
              R"({"id":"score","components":{"Text":{"space":"screen","text":"0"}}})");
    CHECK(findings(room) == std::vector<std::string>{"xrDistance close", "xrHud player", "xrOutOfView overhead",
                                                     "xrTargetSize smallChild", "xrTextSize farChild"});
    // What the finding says can be done: a bigger font and a bigger target settle it.
    room.world().get<Text>(room.find("farChild"))->fontSize = 64.0f;
    room.world().get<Button>(room.find("smallChild"))->size = {60, 60};
    room.world().get<XROrigin>(room.find("player"))->uiDistance = 1.5f;
    room.world().get<Text>(room.find("score"))->fontSize = 40.0f;
    CHECK(findings(room) == std::vector<std::string>{"xrDistance close", "xrOutOfView overhead"});
}

TEST_CASE("xr layout: the widgets of a canvas are measured on their canvas, and are clicked through the camera") {
    // Both are at the same pixels, one on a canvas wider than the screen and one on a second canvas.
    const std::string wide =
        R"({"id":"wide","components":{"Transform":{"position":[0,1.4,-1.5]},"WorldCanvas":{"size":[2,0.4]}},)"
        R"("children":[{"id":"ok","components":{"Button":{"anchor":[1,0.5],"pivot":[1,0.5],"size":[200,90],)"
        R"("text":"Right","fontSize":32}}}]})";
    Room room(wide + "," +
              canvas("other", "[0,1.1,-1]",
                     R"({"Button":{"anchor":[0.5,0.5],"size":[200,90],"text":"Other","fontSize":32}})"));
    const Json r = room.call("ui.check_layout", Json{{"current", true}, {"pseudo", false}});
    CHECK(r.at("issues").empty());

    room.call("game.click", Json{{"id", "ok"}});
    CHECK(room.world().get<Button>(room.find("ok"))->pressed == false);
    CHECK(room.engine.ui()->focused() == room.find("ok"));
}

TEST_CASE("xr layout: a scene without a headset player gets none of it") {
    Room room(canvas("close", "[0,1.6,-0.2]", R"({"Panel":{}})"), R"({"id":"eye","components":{"Camera":{}}})", {},
              false);
    CHECK(findings(room).empty());
}
