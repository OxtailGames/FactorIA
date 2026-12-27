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
        if (change.value) edits.push_back(component + "." + field + "=" + change.value->dump());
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
