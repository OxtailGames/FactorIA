// The Inspector as it is declared (inspector_view.h): what is on it, what its buttons ask for, that a still one draws no
// frame and that what it declares does not grow with the selection. No window, no engine.
#include <map>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/toolui/data.h"
#include "fa/toolui/registry.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"
#include "frame_strings.h"
#include "inspector_view.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct ViewHost : InspectorViewHost {
    std::map<std::string, std::string> names;  // autotest name -> node
    std::vector<std::string> added, actions, edits;
    std::map<std::string, std::string> errors;
    std::vector<std::string> files;
    std::vector<toolui::DropOption> none;
    const InspectorModel* model = nullptr;
    std::vector<std::string> targets;  // of each edit: the primary it would be written to

    const std::vector<std::string>& assets(const std::string&) override { return files; }
    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override {
        revision = 1;
        return none;
    }
    std::string entity_label(const std::string& id) override { return id; }
    void show_entity(const std::string&) override {}
    void show_asset(const std::string&) override {}
    Json full_value(const std::string&, const std::string&) override { return Json(); }
    Result<Json> material_info(const std::string&) override { return make_error("no material", "make one"); }
    void edit(const std::string& component, const std::string& field, const InspectorChange& change) override {
        if (!change.value) return;
        edits.push_back(component + "." + field + "=" + change.value->dump());
        targets.push_back(model && !model->ids().empty() ? model->ids().front() : std::string());
    }
    void named(const std::string& name, std::string_view node, bool) override { names[name] = std::string(node); }
    void add_component(const std::string& type) override { added.push_back(type); }
    void component_action(const std::string& type, std::string_view action) override {
        actions.push_back(std::string(action) + " " + type);
    }
    const std::string* error(const std::string& path) const override {
        const auto it = errors.find(path);
        return it == errors.end() ? nullptr : &it->second;
    }
};

struct View {
    World world;
    toolui::Strings strings;
    toolui::Ui ui{"test", strings};
    toolui::Theme theme = toolui::Theme::graphite();
    ViewHost host;
    InspectorDrawers drawers;
    InspectorModel model;
    InspectorViewState view;
    std::vector<std::string> ids;
    double now = 0.0;
    int width = 360;

    View() {
        REQUIRE(strings.add("en", frame_strings(), "frame_strings.cpp"));
        add_builtin_drawers(drawers);
        host.model = &model;
    }
    Entity make(const std::string& id, std::initializer_list<const char*> components = {}) {
        const Entity e = world.create(id, id);
        for (const char* name : components) {
            const TypeInfo* t = TypeRegistry::global().find(name);
            REQUIRE(t);
            world.add(e, *t);
        }
        return e;
    }
    void build() {
        host.names.clear();
        model.sync(world, ids, world.scene_generation());
        ui.begin({width, 2400, 1.0f}, theme);
        declare_inspector(ui, model, world, drawers, host, view, {});
        ui.end();
    }
    void settle() {
        build();
        for (int i = 0; i < 100 && ui.next_frame(now += 1.0, {width, 2400, 1.0f}).build; ++i) build();
    }
    // Events as the window's loop feeds them: the build that follows is the one that reads them.
    void type(const std::string& text) {
        ui.feed(toolui::InputEvent::typed(text));
        build();
    }
    void key(toolui::UiKey k) {
        ui.feed(toolui::InputEvent::key_down(k));
        build();
    }
    void focus(const std::string& name) {
        INFO(name);
        REQUIRE(has(name));
        ui.set_focus(host.names[name]);
        build();
    }
    Vec2 middle(const std::string& node) const {
        const toolui::Node* n = ui.find(node);
        REQUIRE(n);
        return {n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    }
    void select(const std::string& id) {
        ids = {id};
        build();
        settle();
    }
    bool still() {
        model.sync(world, ids, world.scene_generation());
        return !ui.next_frame(now += 1.0, {width, 2400, 1.0f}).build;
    }
    bool has(const std::string& name) const { return host.names.count(name) == 1; }
    void press(const std::string& name) {
        INFO(name);
        REQUIRE(has(name));
        REQUIRE(toolui::registry_press(ui, host.names[name]));
        settle();
    }
    std::size_t nodes() const { return ui.nodes().size(); }
};

}  // namespace

TEST_CASE("inspector view: the header and a section per component, which folds and stays folded") {
    View p;
    p.make("hero", {"Shape2D", "Sprite"});
    p.ids = {"hero"};
    p.settle();
    CHECK(p.has("insp:EntityInfo.name"));
    CHECK(p.has("insp:EntityInfo.tags"));
    CHECK(p.has("insp:hdr:Transform"));
    CHECK(p.has("insp:hdr:Shape2D"));
    CHECK(p.has("insp:label:Shape2D.thickness"));
    CHECK(p.has("insp:add"));
    CHECK(p.ui.error_count() == 0);

    p.press("insp:hdr:Shape2D");
    CHECK(p.view.closed.contains("Shape2D"));
    CHECK_FALSE(p.has("insp:label:Shape2D.thickness"));
    p.make("other", {"Shape2D"});
    p.ids = {"other"};
    p.settle();
    CHECK_FALSE(p.has("insp:label:Shape2D.thickness"));  // folded for every entity
    p.press("insp:hdr:Shape2D");
    CHECK(p.has("insp:label:Shape2D.thickness"));
}

TEST_CASE("inspector view: the X of a component asks to remove it, and Transform has none") {
    View p;
    p.make("hero", {"Sprite"});
    p.ids = {"hero"};
    p.settle();
    CHECK_FALSE(p.has("insp:hdr:Transform:x"));
    p.press("insp:hdr:Sprite:x");
    CHECK(p.host.actions == std::vector<std::string>{"remove Sprite"});
}

TEST_CASE("inspector view: the search shows the fields that match, by name or doc, and empty shows all") {
    View p;
    p.make("hero", {"Shape2D"});
    p.ids = {"hero"};
    p.settle();
    p.view.filter = "thickness";
    p.ui.invalidate();
    p.settle();
    CHECK(p.has("insp:label:Shape2D.thickness"));
    CHECK_FALSE(p.has("insp:label:Shape2D.filled"));
    p.view.filter.clear();
    p.ui.invalidate();
    p.settle();
    CHECK(p.has("insp:label:Shape2D.filled"));
}

TEST_CASE("inspector view: why an edit was refused is under the field") {
    View p;
    p.make("hero", {"Shape2D"});
    p.ids = {"hero"};
    p.host.errors["Shape2D.thickness"] = "thickness must be positive";
    p.settle();
    CHECK(p.has("insp:error:Shape2D.thickness"));
    CHECK_FALSE(p.has("insp:error:Shape2D.filled"));
}

TEST_CASE("inspector view: a still one draws no frame") {
    View p;
    p.make("hero", {"Shape2D", "Sprite", "SpriteAnimator", "Light", "MeshRenderer", "Text"});
    p.ids = {"hero"};
    p.settle();
    for (int i = 0; i < 5; ++i) CHECK(p.still());
    CHECK(p.ui.error_count() == 0);
}

TEST_CASE("inspector view: what is declared does not grow with the number of selected entities") {
    View p;
    for (int i = 0; i < 1000; ++i) p.make("e" + std::to_string(i), {"Shape2D", "Sprite"});
    p.ids = {"e0", "e1"};
    p.settle();
    const std::size_t two = p.nodes();
    for (int i = 2; i < 1000; ++i) p.ids.push_back("e" + std::to_string(i));
    p.settle();
    CHECK(p.has("insp:label:Shape2D.thickness"));
    CHECK(p.nodes() == two);
    CHECK(p.still());
}

TEST_CASE("inspector view: vectors and a material's params fit a narrow panel") {
    View v;
    v.width = 290;  // the inspector of a 1280 wide window
    v.make("a", {"Transform", "MeshRenderer"});
    v.ids = {"a"};
    v.settle();
    for (const char* name : {"insp:Transform.position", "insp:Transform.scale", "insp:MeshRenderer.uvScale"}) {
        INFO(name);
        REQUIRE(v.has(name));
        const toolui::Node* node = v.ui.find(v.host.names[name]);
        REQUIRE(node);
        for (const char* part : {"/x", "/y", "/z"}) {
            const toolui::Node* box = v.ui.find(v.host.names[name] + part);
            if (!box) continue;
            CHECK(box->rect.x + box->rect.w <= 290.0f);
            CHECK(box->rect.w >= 24.0f);
        }
    }
}

TEST_CASE("inspector view: what is typed for one entity never reaches the next one") {
    View p;
    for (const char* id : {"a", "b"}) p.make(id, {"Shape2D"});
    p.ids = {"a"};
    p.settle();
    for (const char* name : {"insp:EntityInfo.name", "insp:EntityInfo.tags"}) {
        INFO(name);
        p.focus(name);
        p.type("Gate");
        p.ids = {"b"};
        p.key(toolui::UiKey::Enter);  // came with the click that selected the other one
        p.settle();
        CHECK(p.host.edits.empty());
        const toolui::Node* box = p.ui.find(p.host.names[name]);
        REQUIRE(box);
        CHECK(box->value != "Gate");
        p.select("a");
    }
    p.focus("insp:Shape2D.thickness");
    p.key(toolui::UiKey::Enter);  // a number is typed after Enter
    p.type("7");
    p.ids = {"b"};
    p.key(toolui::UiKey::Enter);
    p.settle();
    CHECK(p.host.edits.empty());
}

TEST_CASE("inspector view: a drag under way ends when the selection changes or its entity is destroyed") {
    for (const bool destroyed : {false, true}) {
        CAPTURE(destroyed);
        View p;
        for (const char* id : {"a", "b"}) p.make(id, {"Shape2D"});
        p.ids = destroyed ? std::vector<std::string>{"a", "b"} : std::vector<std::string>{"a"};
        p.settle();
        const Vec2 at = p.middle(p.host.names["insp:Shape2D.thickness"]);
        p.ui.feed(toolui::InputEvent::move(at.x, at.y));
        p.ui.feed(toolui::InputEvent::down(at.x, at.y));
        p.build();
        p.ui.feed(toolui::InputEvent::move(at.x + 40.0f, at.y));
        p.build();
        REQUIRE_FALSE(p.host.edits.empty());
        const std::size_t before = p.host.edits.size();
        if (destroyed)
            p.world.destroy(p.world.find_by_id("a"));  // the primary of the two
        else
            p.ids = {"b"};
        p.ui.feed(toolui::InputEvent::move(at.x + 80.0f, at.y));
        p.build();
        p.ui.feed(toolui::InputEvent::move(at.x + 120.0f, at.y));
        p.build();
        p.ui.feed(toolui::InputEvent::up(at.x + 120.0f, at.y));
        p.settle();
        CHECK(p.host.edits.size() == before);
        CHECK(p.host.targets.back() == "a");
    }
}

TEST_CASE("inspector view: a JSON box with an error, a map key and an open menu are not the next entity's") {
    View p;
    p.drawers.add("Shape2D.points", draw_json_field);
    for (const char* id : {"a", "b"}) p.make(id, {"Shape2D", "Script"});
    p.ids = {"a"};
    p.settle();

    const std::string points = p.host.names["insp:Shape2D.points"];
    p.focus("insp:Shape2D.points");
    p.type("[[1,");
    p.ui.set_focus("");  // the keyboard leaves the box: applied, and it is not JSON
    p.settle();
    REQUIRE(p.ui.find(points.substr(0, points.rfind('/')) + "/revert"));
    p.select("b");
    CHECK_FALSE(p.ui.find(points.substr(0, points.rfind('/')) + "/revert"));
    CHECK(p.ui.find(points)->value != "[[1,");

    p.select("a");
    const std::string newKey = p.host.names["insp:Script.props"];
    REQUIRE(p.ui.find(newKey));
    p.ui.set_focus(newKey);
    p.build();
    p.type("speed");
    CHECK(p.ui.find(newKey)->value == "speed");
    p.select("b");
    CHECK(p.ui.find(newKey)->value == "");

    p.select("a");
    p.press("insp:hdr:Shape2D:menu");
    REQUIRE_FALSE(p.ui.find(toolui::Role::MenuItem, "Reset to defaults").empty());
    p.select("b");
    CHECK(p.ui.find(toolui::Role::MenuItem, "Reset to defaults").empty());
    CHECK(p.host.edits.empty());
    CHECK(p.host.actions.empty());
    CHECK(p.ui.error_count() == 0);
}

TEST_CASE("inspector view: a new element of a list or a map is of the kind its field documents, or the one asked") {
    View p;
    const Entity e = p.make("a", {"Camera", "LightProbeGroup", "Script"});
    p.world.get<Script>(e)->props = Json::object({{"speed", 1}});
    p.ids = {"a"};
    p.settle();

    p.press("insp:Camera.showTags:add");  // [] of strings
    p.press("insp:LightProbeGroup.points:add");  // [] of [x, y, z]
    REQUIRE(p.host.edits.size() == 2);
    CHECK(p.host.edits[0] == "Camera.showTags=[\"\"]");
    CHECK(p.host.edits[1] == "LightProbeGroup.points=[[0,0,0]]");
    CHECK_FALSE(p.has("insp:Camera.showTags:kind"));  // the field says what they are
    p.host.edits.clear();

    // A map that says nothing about its values asks, and starts from what is there.
    REQUIRE(p.has("insp:Script.props:kind"));
    CHECK(p.ui.find(p.host.names["insp:Script.props:kind"])->value == "number");
    p.focus("insp:Script.props:kind");
    p.key(toolui::UiKey::Down);
    p.settle();
    p.ui.set_focus(p.host.names["insp:Script.props"]);
    p.build();
    p.type("label");
    p.settle();
    p.press("insp:Script.props:add");
    REQUIRE(p.host.edits.size() == 1);
    CHECK(p.host.edits[0] == "Script.props={\"speed\":1,\"label\":\"\"}");
    p.host.edits.clear();

    // A whole number of a map that takes any number is given decimals.
    p.focus("insp:Script.props.speed");
    p.key(toolui::UiKey::Enter);
    p.key(toolui::UiKey::End);
    p.type(".5");
    p.key(toolui::UiKey::Enter);
    p.settle();
    REQUIRE_FALSE(p.host.edits.empty());
    CHECK(p.host.edits.back() == "Script.props={\"speed\":1.5}");
}

TEST_CASE("inspector view: every JSON list or map has Edit as JSON in its menu") {
    View p;
    p.make("a", {"Camera", "Script"});
    p.ids = {"a"};
    p.settle();
    for (const char* field : {"Camera.showTags", "Script.props"}) {
        INFO(field);
        const std::string label = p.host.names[std::string("insp:label:") + field];
        REQUIRE(p.ui.find(label));
        p.ui.set_focus(label);
        p.build();
        p.key(toolui::UiKey::Menu);
        p.settle();
        const auto items = p.ui.find(toolui::Role::MenuItem, "Edit as JSON");
        REQUIRE(items.size() == 1);
        REQUIRE(toolui::registry_press(p.ui, items.front()->id));
        p.settle();
        const std::string box = p.host.names[std::string("insp:") + field];
        REQUIRE(p.ui.find(box));
        CHECK(p.ui.find(box)->role == toolui::Role::TextField);
    }
    CHECK(p.ui.error_count() == 0);
}
