// The read-only registry: what is on screen as JSON, in a stable order.
#include <string>

#include "toolui_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

void declare(Ui& ui) {
    ui.column("panel", {}, "toolui.error.title"_k);
    NodeDesc close = box(60, 20);
    close.kind = "button";
    close.role = Role::Button;
    close.name = "toolui.close"_k;
    ui.leaf("close", close);
    NodeDesc slider = box(60, 20);
    slider.role = Role::Slider;
    slider.name = literal_text("Volume");
    slider.value = 0.1 + 0.2;
    slider.enabled = false;
    slider.reason = literal_text("No sound device.");
    ui.leaf("volume", slider);
    ui.column("plain");  // no role: not listed
    ui.close();
    ui.close();
}

}  // namespace

TEST_CASE("toolui registry: id, role, name, value, rect and state, in a stable order") {
    Window w;
    w.ui.set_focus("test/panel/close");
    w.build(declare);
    const Json all = registry_json(w.ui);
    CHECK(all.dump() ==
          R"([{"id":"test","role":"window","name":"test","rect":[0,0,800,600],"enabled":true,"shown":true,"focused":false},)"
          R"({"id":"test/panel","role":"group","name":"Something here could not be shown","rect":[0,0,800,40],"enabled":true,"shown":true,"focused":false},)"
          R"({"id":"test/panel/close","role":"button","name":"Close","rect":[0,0,60,20],"enabled":true,"shown":true,"focused":true},)"
          R"({"id":"test/panel/volume","role":"slider","name":"Volume","value":0.3,"rect":[0,20,60,20],"enabled":false,)"
          R"("reason":"No sound device.","shown":true,"focused":false}])");
    CHECK(registry_find(w.ui, "test/panel/close") == all[2]);
    CHECK(registry_find(w.ui, "test/panel/none").is_null());
    CHECK(registry_find(w.ui, "button", "Close") == Json::array({all[2]}));
    CHECK(registry_find(w.ui, "button", "Open").empty());
    CHECK(registry_find(w.ui, "no role", "Close").empty());

    REQUIRE(w.strings.set_language("es"));
    w.build(declare);
    const Json spanish = registry_json(w.ui);
    REQUIRE(spanish.size() == all.size());
    for (std::size_t i = 0; i < all.size(); ++i) CHECK(spanish[i]["id"] == all[i]["id"]);
    CHECK(registry_find(w.ui, "button", "Cerrar").size() == 1);
}

TEST_CASE("toolui registry: every role has a name that gives it back") {
    for (int i = 0; i < int(Role::Count); ++i) {
        const Role role = Role(i);
        CHECK(node_role_from_name(node_role_name(role)) == role);
    }
    CHECK_FALSE(node_role_from_name("nothing"));
}
