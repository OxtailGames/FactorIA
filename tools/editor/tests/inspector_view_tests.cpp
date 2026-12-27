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
    std::vector<toolui::DropOption> none;
    const InspectorModel* model = nullptr;
    std::vector<std::string> targets;  // of each edit: the primary it would be written to

    std::span<const toolui::DropOption> asset_options(const std::string&, bool, std::uint64_t& revision) override {
        revision = 1;
        return none;
    }
    // Long arrays are read from the world, and how much of them was asked for is counted.
    const World* world = nullptr;
    std::size_t elementsRead = 0, wholeReads = 0;
    FieldRange range(const std::string& component, const std::string& field, std::size_t from,
                     std::size_t count) override {
        const auto [info, data] = field_of(component, field);
        if (!data) return {};
        FieldRange out = field_range(*info, data, from, count);
        elementsRead += out.elements.size();
        return out;
    }
    std::pair<const FieldInfo*, const void*> field_of(const std::string& component, const std::string& field) const {
        const TypeInfo* type = TypeRegistry::global().find(component);
        const Entity e = model && !model->ids().empty() ? world->find(model->ids().front()) : kNullEntity;
        const void* data = e && type ? world->get(e, *type) : nullptr;
        return {data ? type->field(field) : nullptr, data};
    }
    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override {
        revision = 1;
        return none;
    }
    std::string entity_label(const std::string& id) override { return id; }
    void show_entity(const std::string&) override {}
    void show_asset(const std::string&) override {}
    Json full_value(const std::string& component, const std::string& field) override {
        const auto [info, data] = field_of(component, field);
        if (!info) return Json();
        ++wholeReads;
        return field_to_json(*info, data);
    }
    Result<Json> material_info(const std::string&) override { return make_error("no material", "make one"); }
    void edit(const std::string& component, const std::string& field, const InspectorChange& change) override {
        if (!change.value) return;
        const std::string at = change.element ? "[" + std::to_string(*change.element) + "]" : std::string();
        edits.push_back(component + "." + field + at + "=" + change.value->dump());
        targets.push_back(model && !model->ids().empty() ? model->ids().front() : std::string());
    }
    void named(const std::string& name, std::string_view node, bool) override { names[name] = std::string(node); }
    bool wants_names() const override { return true; }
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
        host.world = &world;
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
    int height = 2400;
    void build() {
        host.names.clear();
        model.sync(world, ids, world.scene_generation());
        ui.begin({width, height, 1.0f}, theme);
        declare_inspector(ui, model, world, drawers, host, view, {});
        ui.end();
    }
    void settle() {
        build();
        for (int i = 0; i < 100; ++i) {
            if (inspector_rows_moved(ui, view)) ui.invalidate();
            if (!ui.next_frame(now += 1.0, {width, height, 1.0f}).build) break;
            build();
        }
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
        return !ui.next_frame(now += 1.0, {width, height, 1.0f}).build;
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

    p.press("insp:Camera.showTags:add");         // [] of strings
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

TEST_CASE("inspector view: a long array is read by the rows on screen, whatever its length") {
    std::vector<std::size_t> read;
    for (const std::size_t side : {std::size_t(16), std::size_t(128), std::size_t(512)}) {
        INFO(side << " x " << side);
        View p;
        const Entity map = p.make("map", {"Tilemap"});
        const TypeInfo& type = *TypeRegistry::global().find("Tilemap");
        void* data = p.world.get(map, type);
        REQUIRE(type.field("width"));
        REQUIRE(field_from_json(*type.field("width"), data, side).ok());
        REQUIRE(field_from_json(*type.field("height"), data, side).ok());
        Json tiles = Json::array();
        for (std::size_t i = 0; i < side * side; ++i) tiles.push_back(1);
        REQUIRE(field_from_json(*type.field("tiles"), data, tiles).ok());
        p.ids = {"map"};
        p.settle();
        REQUIRE(p.has("insp:Tilemap.tiles[0]"));
        CHECK(p.host.wholeReads == 0);
        read.push_back(p.host.elementsRead);
        CHECK(p.nodes() < 600);
        CHECK(p.still());
        CHECK(p.host.elementsRead == read.back());  // nothing is read while nothing moves

        p.host.elementsRead = 0;
        REQUIRE(toolui::registry_set(p.ui, p.host.names["insp:Tilemap.tiles[0]"], 7));
        p.build();
        p.settle();
        CHECK(p.host.edits.back() == "Tilemap.tiles[0]=7");  // that element alone, not the array
        CHECK(p.host.wholeReads == 0);
        CHECK(p.host.elementsRead <= 128);
        CHECK(p.ui.error_count() == 0);
    }
    CHECK(read[0] == read[1]);
    CHECK(read[1] == read[2]);
    CHECK(read[2] <= 128);
}

TEST_CASE("inspector view: only the rows in sight are read, and what comes into sight is") {
    View p;
    p.make("e", {"Shape2D", "Sprite", "Light", "Text", "AudioSource", "Collider2D", "Tilemap", "MeshRenderer"});
    p.select("e");
    const auto read_again = [&] {
        const std::uint64_t before = p.model.reads();
        p.model.stale();
        p.build();
        return p.model.reads() - before;
    };
    const std::uint64_t all = read_again();
    p.height = 300;
    p.settle();
    (void)read_again();
    const std::uint64_t some = read_again();
    CHECK(all > 40);
    CHECK(some < all / 2);
    // Folding everything above the last component brings it up: its first rows are read in the build that shows them.
    p.height = 500;
    p.settle();
    InspectorBlock& last = p.model.blocks().back();
    REQUIRE(!last.rows.empty());
    p.model.stale();
    p.build();
    CHECK_FALSE(p.model.fresh(last.rows.front()));
    for (const InspectorBlock& block : p.model.blocks())
        if (&block != &last) p.view.closed.insert(block.type->name);
    p.build();
    p.settle();
    CHECK(p.model.fresh(last.rows.front()));
    // A window that grows: what it uncovers is read without anything else happening.
    p.view.closed.clear();
    p.build();
    p.settle();
    p.model.stale();
    p.build();
    CHECK_FALSE(p.model.fresh(p.model.blocks().back().rows.back()));
    p.height = 9000;
    p.build();
    p.settle();
    CHECK(p.model.fresh(p.model.blocks().back().rows.back()));
}

TEST_CASE("inspector view: rows far from the screen are light, and what is declared does not grow with them") {
    const auto declared = [](View& p) {
        std::size_t whole = 0;
        for (const toolui::Node& n : p.ui.nodes()) whole += n.kind == "formRow" ? 1 : 0;
        return whole;
    };
    View few, many;
    few.make("e", {"Shape2D", "Sprite", "Light"});
    many.make("e", {"Shape2D", "Sprite", "Light", "Text", "AudioSource", "Collider2D", "Tilemap", "MeshRenderer"});
    for (View* p : {&few, &many}) {
        p->height = 300;
        p->select("e");
        p->build();
    }
    CHECK(declared(many) == declared(few));
    CHECK(declared(many) < 20);
    CHECK(many.ui.error_count() == 0);
}

TEST_CASE("inspector view: a light row tells its value when asked, takes the keyboard and can be set") {
    View p;
    const Entity e = p.make("e", {"Shape2D", "Sprite", "Light", "Text", "AudioSource", "Collider2D", "MeshRenderer"});
    p.height = 300;
    p.select("e");
    const std::string path = "insp:MeshRenderer.metallic", label = "insp:label:MeshRenderer.metallic";
    REQUIRE(p.has(path));
    const std::string row = p.host.names[path];
    REQUIRE(p.ui.find(row));
    CHECK(p.ui.find(row)->kind == "lightRow");
    CHECK(p.host.names[label] == row + "/name");

    // What the world has is told without a build.
    const TypeInfo* type = TypeRegistry::global().find("MeshRenderer");
    const FieldInfo* field = type->field("metallic");
    REQUIRE(field);
    REQUIRE(field_from_json(*field, p.world.get(e, *type), Json(0.25)));
    p.model.stale();
    CHECK(toolui::registry_node(*p.ui.find(row)).value("value", -1.0) == doctest::Approx(0.25));

    // Set on the light row: refused, brought to the screen, and then taken by the control.
    CHECK_FALSE(toolui::registry_set(p.ui, row, Json(0.5)));
    REQUIRE(toolui::registry_scroll_to(p.ui, row));
    p.settle();
    CHECK(p.host.names[path] != row);
    REQUIRE(toolui::registry_set(p.ui, p.host.names[path], Json(0.5)));
    p.settle();
    CHECK(p.host.edits == std::vector<std::string>{"MeshRenderer.metallic=0.5"});

    // The keyboard on a light row lands in its control.
    View k;
    k.make("e", {"Shape2D", "Sprite", "Light", "Text", "AudioSource", "Collider2D", "MeshRenderer"});
    k.height = 300;
    k.select("e");
    const std::string far = k.host.names[path];
    REQUIRE(k.ui.find(far)->kind == "lightRow");
    k.ui.set_focus(far);
    k.build();
    k.settle();
    CHECK(k.ui.focus() == far + "/control/v");
}

TEST_CASE("inspector view: whatever a row is made of, the keyboard on it while light lands in its control") {
    // One row at a time from the top of the panel: every kind of control these components have.
    View p;
    p.make("e", {"Shape2D", "Sprite", "Light", "Text", "AudioSource", "Collider2D", "MeshRenderer", "ParticleEmitter"});
    p.height = 300;
    p.select("e");
    std::vector<std::string> light;
    for (const toolui::Node& n : p.ui.nodes())
        if (n.kind == "lightRow" && n.enabled) light.emplace_back(n.id);
    REQUIRE(light.size() > 40);
    for (const std::string& row : light) {
        const std::string mark = std::string(row);
        CAPTURE(mark);
        View k;
        k.make("e",
               {"Shape2D", "Sprite", "Light", "Text", "AudioSource", "Collider2D", "MeshRenderer", "ParticleEmitter"});
        k.height = 300;
        k.select("e");
        k.ui.set_focus(row);
        k.build();
        k.settle();
        const std::string at = k.ui.focus();
        const std::size_t slash = row.rfind('/');
        if (!material_field_of_params(row.substr(slash + 1)).empty()) {
            // The parameters of a material are rows beside this one; with no material there is nothing to type in.
            CHECK((at == row || at.starts_with(row.substr(0, slash) + "/params-" + row.substr(slash + 1))));
            continue;
        }
        CHECK(at.starts_with(row + "/"));
        const toolui::Node* n = k.ui.find(at);
        REQUIRE(n);
        CHECK((n->input.focus || n->input.text));
    }
}

TEST_CASE("inspector view: in Play a long array is read ten times a second, not at every frame") {
    View p;
    const Entity map = p.make("map", {"Tilemap"});
    const TypeInfo& type = *TypeRegistry::global().find("Tilemap");
    void* data = p.world.get(map, type);
    REQUIRE(field_from_json(*type.field("width"), data, 64).ok());
    REQUIRE(field_from_json(*type.field("height"), data, 64).ok());
    Json tiles = Json::array();
    for (int i = 0; i < 64 * 64; ++i) tiles.push_back(1);
    REQUIRE(field_from_json(*type.field("tiles"), data, tiles).ok());
    p.ids = {"map"};
    p.settle();
    REQUIRE(p.has("insp:Tilemap.tiles[0]"));
    const std::size_t page = p.host.elementsRead;  // what one reading of the rows on screen is
    REQUIRE(page > 0);
    p.host.elementsRead = 0;
    for (int frame = 1; frame <= 60; ++frame) {  // one second of a game at 60 fps
        tiles[0] = frame;
        REQUIRE(field_from_json(*type.field("tiles"), p.world.get(map, type), tiles).ok());
        p.model.tick(100.0 + frame / 60.0, true);
        p.build();
    }
    CHECK(p.host.elementsRead >= 8 * page);
    CHECK(p.host.elementsRead <= 11 * page);
}
