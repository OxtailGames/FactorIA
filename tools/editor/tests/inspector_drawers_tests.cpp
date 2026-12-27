#include <map>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/scene/world.h"
#include "fa/toolui/data.h"
#include "fa/toolui/registry.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"
#include "frame_strings.h"
#include "inspector_drawers.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct FakeHost : InspectorHost {
    std::vector<std::string> files{"art/a.png", "art/b.png"};
    std::vector<toolui::DropOption> all{{.key = "e1", .name = toolui::literal_text("One (e1)")},
                                        {.key = "e2", .name = toolui::literal_text("Two (e2)")}};
    Json full;
    Json info;
    std::map<std::string, std::string> names;  // autotest name -> node
    std::string shown;
    AssetChoices assets;
    ProjectBrowser browser;
    std::uint64_t listing = 1;  // moves when `files` does
    std::size_t read = 0;       // elements of long arrays read

    std::span<const toolui::DropOption> asset_options(const std::string& type, bool looked,
                                                      std::uint64_t& revision) override {
        if (browser.revision != listing) {  // as the editor's: its list of files, the choices made by AssetChoices
            browser.revision = listing;
            browser.listing.files.clear();
            for (const std::string& file : files) browser.listing.files.push_back({.path = file});
        }
        browser.scanned = true;
        browser.stale = false;
        return assets.read(type, browser, looked, revision);
    }
    FieldRange range(const std::string&, const std::string&, std::size_t from, std::size_t count) override {
        FieldRange out;
        out.total = full.size();
        for (std::size_t i = from; i < full.size() && i - from < count; ++i) out.elements.push_back(full[i]);
        read += out.elements.size();
        return out;
    }
    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override {
        revision = 1;
        return all;
    }
    std::string entity_label(const std::string& id) override { return "label of " + id; }
    void show_entity(const std::string& id) override { shown = id; }
    void show_asset(const std::string& path) override { shown = path; }
    Json full_value(const std::string&, const std::string&) override { return full; }
    Result<Json> material_info(const std::string&) override {
        if (info.is_null()) return make_error("no such material", "create it");
        return info;
    }
    void edit(const std::string&, const std::string&, const InspectorChange&) override {}
    std::vector<std::string> renamed;  // names given to a second node
    void named(const std::string& name, std::string_view nodeId, bool) override {
        if (const auto it = names.find(name); it != names.end() && it->second != nodeId) renamed.push_back(name);
        names[name] = std::string(nodeId);
    }
};

// One field of one component drawn alone in a window.
struct Draw {
    World world;  // registers the components
    toolui::Strings strings;
    toolui::Ui ui{"test", strings};
    toolui::Theme theme = toolui::Theme::graphite();
    FakeHost host;
    InspectorDrawers drawers;
    const TypeInfo* type = nullptr;
    const FieldInfo* field = nullptr;
    Json value;
    FieldMix mix;
    std::map<std::string, Json> siblings;
    std::uint64_t readAt = 1;
    std::vector<InspectorChange> changes;
    double now = 0.0;

    Draw(const char* component, const char* name, Json v) : value(std::move(v)) {
        REQUIRE(strings.add("en", frame_strings(), "frame_strings.cpp"));
        add_builtin_drawers(drawers);
        type = TypeRegistry::global().find(component);
        REQUIRE(type);
        field = type->field(name);
        REQUIRE(field);
    }
    void build() {
        ui.begin({360, 800, 1.0f}, theme);
        ui.column("f");
        InspectorField f{ui,        host,  type->name + "." + field->name, *type, *field, value, mix, true, "",
                         "the doc", readAt};
        f.sibling = [this](std::string_view n) -> const Json* {
            const auto it = siblings.find(std::string(n));
            return it == siblings.end() ? nullptr : &it->second;
        };
        InspectorChange c = draw_inspector_field(drawers, f);
        if (c.value || c.done) {
            if (c.value) {  // what the world would now hold
                if (c.element)
                    host.full[*c.element] = *c.value;
                else if (c.value->is_object() && field->name == "materialParams")
                    value.update(*c.value);
                else
                    value = *c.value;
                ++readAt;
            }
            changes.push_back(std::move(c));
        }
        ui.close();
        ui.end();
    }
    void settle() {
        build();
        for (int i = 0; i < 100 && ui.next_frame(now += 1.0, {360, 800, 1.0f}).build; ++i) build();
    }
    std::string node(const std::string& name) {
        INFO(name);
        REQUIRE(host.names.count(name) == 1);
        return host.names[name];
    }
    void set(const std::string& id, const Json& v) {
        INFO(id);
        const auto r = toolui::registry_set(ui, id, v);
        const std::string why = r ? std::string() : r.error().message;
        INFO(why);
        REQUIRE(r);
        settle();
    }
    void press(const std::string& id) {
        INFO(id);
        REQUIRE(toolui::registry_press(ui, id));
        settle();
    }
    const InspectorChange& last() {
        REQUIRE_FALSE(changes.empty());
        return changes.back();
    }
    bool no_errors() { return ui.error_count() == 0; }
};

}  // namespace

TEST_CASE("inspector drawers: a number, a checkbox, a choice and a text give the new value and end the gesture") {
    Draw number("Shape2D", "thickness", 1.0);
    number.settle();
    number.set(number.node("insp:Shape2D.thickness"), 4.5);
    CHECK(*number.last().value == Json(4.5));
    CHECK(number.last().done);

    Draw check("Shape2D", "filled", true);
    check.settle();
    check.press(check.node("insp:Shape2D.filled"));
    CHECK(*check.last().value == Json(false));

    Draw choice("Shape2D", "shape", "rect");
    choice.settle();
    choice.set(choice.node("insp:Shape2D.shape"), "circle");
    CHECK(*choice.last().value == Json("circle"));
    CHECK(number.no_errors());
    CHECK(check.no_errors());
    CHECK(choice.no_errors());
}

TEST_CASE("inspector drawers: a vector says which of its numbers were given") {
    Draw d("Transform", "position", Json::array({1.0, 2.0, 3.0}));
    d.mix = {true, {false, true, false}};
    d.settle();
    CHECK(d.ui.find(d.node("insp:Transform.position.1")) != nullptr);
    d.set(d.node("insp:Transform.position"), Json::array({nullptr, 7.0, nullptr}));
    CHECK((*d.last().value)[1] == Json(7.0));
    CHECK(d.last().parts == 2u);
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: a list is added to, reordered and shortened; a long one declares the rows on screen") {
    Draw d("Camera", "hideTags", Json::array({"a", "b", "c"}));
    d.settle();
    d.press(d.node("insp:Camera.hideTags:add"));
    REQUIRE(d.value.size() == 4);
    CHECK(d.value[3] == Json(""));
    const std::string first = d.node("insp:Camera.hideTags[0]");
    const std::string row = first.substr(0, first.rfind('/'));
    d.press(row + "/down");
    CHECK(d.value[0] == Json("b"));
    d.press(row + "/remove");
    CHECK(d.value == Json::array({"a", "c", ""}));
    CHECK(d.no_errors());

    Json many = Json::array();
    for (int i = 0; i < 10000; ++i) many.push_back(std::to_string(i));
    Draw big("Camera", "hideTags", Json::object({{"$elements", 10000}}));
    big.host.full = many;
    big.settle();
    CHECK(big.ui.nodes().size() < 200);
    CHECK_FALSE(big.ui.next_frame(big.now += 5.0, {360, 800, 1.0f}).build);  // still: nothing to draw
    CHECK(big.no_errors());
}

TEST_CASE("inspector drawers: a map takes a new key and loses one") {
    Draw d("Script", "props", Json::object({{"speed", 2}, {"name", "a"}}));
    d.siblings["path"] = "scripts/x.js";
    d.settle();
    d.set(d.node("insp:Script.props.speed"), 5);
    CHECK(d.value["speed"] == Json(5));
    const std::string speed = d.host.names["insp:Script.props.speed"];
    d.press(speed.substr(0, speed.rfind('/')) + "/remove");
    CHECK_FALSE(d.value.contains("speed"));
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: a drawer for a script's property, and one that fails leaves the plain value and why") {
    Draw d("Script", "props", Json::object({{"speed", 2}}));
    d.siblings["path"] = "scripts/x.js";
    int drawn = 0;
    d.drawers.add("script:scripts/x.js:speed", [&](InspectorField& f) {
        ++drawn;
        f.ui.text("custom", toolui::literal_text(f.path));
        return InspectorChange{};
    });
    d.settle();
    CHECK(drawn > 0);

    Draw broken("Shape2D", "thickness", 1.0);
    broken.drawers.add("Shape2D.thickness", [](InspectorField& f) -> InspectorChange {
        f.ui.column("half");
        f.ui.push_scope("left open");
        throw std::runtime_error("it broke");
    });
    broken.settle();
    CHECK(broken.no_errors());
    const std::string box = broken.node("insp:Shape2D.thickness");
    CHECK(broken.ui.find(box) != nullptr);
    CHECK(broken.drawers.remove("Shape2D.thickness"));
    broken.host.names.clear();
    broken.settle();
    broken.set(broken.node("insp:Shape2D.thickness"), 2.0);
    CHECK(broken.value == Json(2.0));
}

TEST_CASE("inspector drawers: the params of a material, set and put back") {
    Draw d("MeshRenderer", "materialParams", Json::object());
    d.siblings["material"] = "m.material.json";
    d.host.info = Json::object(
        {{"params", Json::array({Json::object({{"name", "glow"}, {"type", "float"}, {"default", 0.5}})})}});
    d.settle();
    d.set(d.node("insp:MeshRenderer:matparam:glow"), 2.0);
    CHECK(*d.last().value == Json::object({{"glow", 2.0}}));
    d.press(d.node("insp:MeshRenderer:matreset:glow"));
    CHECK(*d.last().value == Json::object({{"glow", nullptr}}));
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: a curve, a gradient, an asset and an entity declare without errors") {
    Draw curve("ParticleEmitter", "sizeCurve", Json::array({Json::array({0, 1}), Json::array({1, 0})}));
    curve.settle();
    CHECK(curve.ui.find(curve.node("insp:ParticleEmitter.sizeCurve")) != nullptr);
    CHECK(curve.no_errors());
    CHECK(curve.changes.empty());

    Draw gradient("ParticleEmitter", "colorGradient", Json::array());
    gradient.settle();
    CHECK(gradient.no_errors());
    CHECK(gradient.changes.empty());

    Draw asset("Sprite", "texture", "art/a.png");
    asset.settle();
    asset.set(asset.node("insp:Sprite.texture:pick"), "art/b.png");
    CHECK(*asset.last().value == Json("art/b.png"));
    asset.press(asset.node("insp:Sprite.texture:show"));
    CHECK(asset.host.shown == "art/b.png");
    CHECK(asset.no_errors());

    Draw entity("BoneAttachment", "target", "e1");
    entity.settle();
    entity.press(entity.node("insp:BoneAttachment.target:show"));
    CHECK(entity.host.shown == "e1");
    CHECK(entity.changes.empty());
    CHECK(entity.no_errors());
}

TEST_CASE("inspector drawers: a closed file field lists no file, and an open one lists them once") {
    Draw d("Sprite", "texture", "art/file-0.png");
    d.host.files.clear();
    for (int i = 0; i < 50000; ++i) d.host.files.push_back("art/file-" + std::to_string(i) + ".png");
    d.settle();
    d.build();
    CHECK(d.host.assets.made() == 0);
    d.press(d.node("insp:Sprite.texture:pick"));
    CHECK(d.host.assets.made() == 50001);  // "(none)" and the files
    d.build();
    d.settle();
    CHECK(d.host.assets.made() == 50001);
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: a new file reaches a list that is open") {
    Draw d("Sprite", "texture", "art/a.png");
    d.settle();
    d.press(d.node("insp:Sprite.texture:pick"));
    d.settle();
    CHECK(d.host.assets.made() == 3);
    const auto listed = [&](std::string_view file) {
        for (const toolui::Node& node : d.ui.nodes())
            if (node.name == file) return true;
        return false;
    };
    CHECK(listed("art/b.png"));
    CHECK_FALSE(listed("art/c.png"));
    d.host.files.push_back("art/c.png");
    ++d.host.listing;
    d.ui.invalidate();
    d.settle();
    CHECK(listed("art/c.png"));
    CHECK(d.host.assets.made() == 7);
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: an overridden texture is declared, and a vector param keeps its range") {
    Draw d("MeshRenderer", "materialParams",
           Json::object({{"bark", "art/b.png"}, {"wind", Json::array({0.5, 0.5})}, {"gone", 1}}));
    d.siblings["material"] = "m.material.json";
    d.host.info = Json::object(
        {{"params",
          Json::array({Json::object(
              {{"name", "wind"}, {"type", "vec2"}, {"default", Json::array({0, 0})}, {"min", 0.0}, {"max", 1.0}})})},
         {"textures", Json::array({Json::object({{"name", "bark"}})})}});
    d.settle();
    std::string shown;
    for (const toolui::Node& n : d.ui.nodes())
        if (n.text.find("does not declare") != std::string::npos) shown = n.text;
    CHECK(shown == "Overrides this material does not declare: gone");
    const std::string wind = d.node("insp:MeshRenderer:matparam:wind");
    // Outside the range: refused, or clamped to it.
    const std::size_t before = d.changes.size();
    if (toolui::registry_set(d.ui, wind, Json::array({5.0, 0.5}))) d.settle();
    for (std::size_t i = before; i < d.changes.size(); ++i)
        if (d.changes[i].value) CHECK((*d.changes[i].value)["wind"][0].get<double>() <= 1.0);
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: the text box of a JSON value has one name") {
    Draw d("Script", "props", Json(5));  // not a map: edited as its text
    d.settle();
    d.node("insp:Script.props");
    CHECK(d.host.renamed.empty());
    CHECK(d.no_errors());
}

TEST_CASE("inspector drawers: the entity choices are made again for another list or another name only") {
    World world;
    const Entity one = world.create("One", "one");
    world.create("Two", "two");
    EntityChoices choices;
    std::uint64_t first = 0, now = 0;
    CHECK(choices.read(world, 0.0, first).size() == 2);
    world.bump_revision(one);  // something moved
    choices.read(world, 2.0, now);
    CHECK(now == first);
    world.info(one).name = "Uno";
    world.bump_revision(one);
    choices.read(world, 2.5, now);  // looked for once a second
    CHECK(now == first);
    CHECK(choices.read(world, 3.5, now).front().key == "one");
    CHECK(now != first);
    const std::uint64_t renamed = now;
    world.create("Three", "three");
    CHECK(choices.read(world, 3.6, now).size() == 3);  // another list: at once
    CHECK(now != renamed);
    world.destroy_immediate(one);
    CHECK(choices.read(world, 3.7, now).size() == 2);
}
