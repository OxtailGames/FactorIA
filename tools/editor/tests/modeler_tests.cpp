// The Model panel's model (modeler_model.h): every edit is the model.edit call an AI would run and one undo step, a slider being dragged only
// changes the copy the viewport evaluates, the mesh follows the edits, and Save bakes the .glb. No window: the model calls the real commands of
// a temporary project.
#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <map>
#include <thread>

#include "doctest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/asset_import.h"
#include "fa/tooling/model_before_after.h"
#include "fa/tooling/model_view.h"
#include "model_paint_tool.h"
#include "modeler_before_after.h"
#include "modeler_model.h"
#include "outline_draw.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kModel = "assets/models/t.model.json";

struct ModelerProject {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<ModelerModel> model;
    ModelerProject() {
        dir = fs::make_temp_dir("fa_modeler_panel").value();
        register_asset_commands(registry, dir.string());
        model = std::make_unique<ModelerModel>(
            dir.string(), [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        model->set_async(false);
        model->set_debounce_ticks(0);
    }
    ~ModelerProject() {
        model.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    Json ok(const std::string& name, const Json& args) {
        CommandResult r = registry.call(name, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    void open() {
        ok("model.create", Json::parse(R"({"path":"assets/models/t.model.json","bake":false,"nodes":[
            {"op":"box","id":"base","size":[1,0.2,1],"part":"base","align":"bottom"},
            {"op":"group","id":"top","part":"top","position":[0,0.2,0],"children":[
                {"op":"cylinder","id":"post","radius":0.2,"height":1,"align":"bottom"},
                {"op":"sphere","id":"ball","radius":0.3,"position":[0,1.3,0]}]}]})"));
        REQUIRE_MESSAGE(model->open(kModel), model->error());
        REQUIRE_MESSAGE(model->valid(), model->error());
        model->settle();
    }
    std::string text(const std::string& rel = kModel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
    double height() const {
        REQUIRE(model->build());
        return double(model->build()->stats.bmax.y - model->build()->stats.bmin.y);
    }
};

}  // namespace

TEST_CASE("a model document opens, lists its nodes and evaluates to a mesh") {
    ModelerProject p;
    p.open();
    CHECK(p.model->is_open());
    (void)p.model->catalog();
    const std::vector<ModelerRow> rows = p.model->rows();
    REQUIRE(rows.size() == 4);
    CHECK(rows[0].op == "box");
    CHECK(rows[0].id == "base");
    CHECK(rows[0].depth == 0);
    CHECK(rows[0].kind == "primitive");
    CHECK(rows[1].op == "group");
    CHECK(rows[1].container);
    CHECK(rows[2].depth == 1);
    CHECK(rows[2].pointer == "/nodes/1/children/0");
    REQUIRE(p.model->build());
    CHECK(p.model->build_is_fresh());
    CHECK(p.model->build()->stats.triangles > 0);
    const std::vector<std::string> parts = p.model->part_names();
    CHECK(std::find(parts.begin(), parts.end(), "base") != parts.end());
    CHECK(std::find(parts.begin(), parts.end(), "top") != parts.end());
    CHECK(p.model->part_of("/nodes/1/children/0") == "top");
    CHECK(p.model->part_of("/nodes/0") == "base");
    CHECK(p.model->pointer_of("ball") == "/nodes/1/children/1");
    CHECK(p.model->pointer_of("nope").empty());
}

TEST_CASE("the catalog gives every field of an operation with its range and default") {
    ModelerProject p;
    p.open();
    const Json* info = p.model->op_info("cylinder");
    REQUIRE(info);
    bool radius = false;
    for (const Json& f : p.model->fields_of("cylinder"))
        if (f.value("key", std::string()) == "radius") {
            radius = true;
            CHECK(f.contains("default"));
            CHECK(f.contains("min"));
        }
    CHECK(radius);
    CHECK(p.model->op_info("no_such_op") == nullptr);
    // The common fields every node has are offered too.
    bool position = false;
    for (const Json& f : p.model->fields_of("cylinder"))
        position = position || f.value("key", std::string()) == "position";
    CHECK(position);
}

TEST_CASE("setting a parameter is one model.edit, one undo step, and undo and redo restore the file and the mesh") {
    ModelerProject p;
    p.open();
    const std::string original = p.text();
    const double h0 = p.height();
    const ModelerEditOutcome out = p.model->set_values("/nodes/1/children/0", Json::object({{"height", 2.0}}));
    REQUIRE_MESSAGE(out.ok, out.error);
    CHECK(out.step > 0);
    CHECK(p.text() != original);
    CHECK((*p.model->node("/nodes/1/children/0"))["height"] == 2.0);
    p.model->settle();
    CHECK(p.height() > h0);
    // No bake: the .glb is written by Save.
    CHECK(!stdfs::exists(p.dir / "assets/models/t.glb"));

    REQUIRE(p.model->apply_step(out.step, false));
    CHECK(p.text() == original);
    p.model->settle();
    CHECK(p.height() == doctest::Approx(h0));
    REQUIRE(p.model->apply_step(out.step, true));
    CHECK(p.text() != original);
    p.model->settle();
    CHECK(p.height() > h0);
}

TEST_CASE("a value of null puts the field back to its default and a value that changes nothing records no step") {
    ModelerProject p;
    p.open();
    ModelerEditOutcome out = p.model->set_values("/nodes/1/children/0", Json::object({{"radius", Json()}}));
    REQUIRE_MESSAGE(out.ok, out.error);
    CHECK(out.step > 0);
    CHECK(!p.model->node("/nodes/1/children/0")->contains("radius"));
    out = p.model->set_values("/nodes/1/children/0", Json::object({{"radius", Json()}}));
    CHECK(out.ok);
    CHECK(out.step == 0);
}

TEST_CASE("an edit the command refuses leaves the file as it was, records no step and says how to fix it") {
    ModelerProject p;
    p.open();
    const std::string original = p.text();
    const ModelerEditOutcome out = p.model->set_values("/nodes/1/children/0", Json::object({{"radius", -3.0}}));
    CHECK(!out.ok);
    CHECK(out.step == 0);
    CHECK(!out.error.empty());
    CHECK(p.text() == original);
    CHECK(p.model->valid());
    const ModelerEditOutcome gone = p.model->set_values("/nodes/9", Json::object({{"radius", 1.0}}));
    CHECK(!gone.ok);
    CHECK(p.text() == original);
}

TEST_CASE("a slider being dragged changes the mesh without writing the file, and letting go writes it") {
    ModelerProject p;
    p.open();
    const std::string original = p.text();
    const double h0 = p.height();
    const std::uint64_t rev0 = p.model->build_revision();
    p.model->set_live("/nodes/1/children/0", Json::object({{"height", 3.0}}));
    CHECK(p.model->has_live());
    CHECK((*p.model->shown_node("/nodes/1/children/0"))["height"] == 3.0);
    CHECK((*p.model->node("/nodes/1/children/0"))["height"] == 1.0);  // the file's value
    p.model->settle();
    CHECK(p.text() == original);
    CHECK(p.model->build_revision() != rev0);
    CHECK(p.height() > h0);
    // Dropping the live value goes back to the file.
    p.model->clear_live();
    p.model->settle();
    CHECK(!p.model->has_live());
    CHECK(p.height() == doctest::Approx(h0));
    // Letting go: the edit is written and the overlay is gone.
    p.model->set_live("/nodes/1/children/0", Json::object({{"height", 3.0}}));
    const ModelerEditOutcome out = p.model->set_values("/nodes/1/children/0", Json::object({{"height", 3.0}}));
    REQUIRE(out.ok);
    CHECK(out.step > 0);
    CHECK(!p.model->has_live());
    p.model->settle();
    CHECK(p.height() > h0);
}

TEST_CASE("a live value the document would refuse shows the error and keeps the last mesh") {
    ModelerProject p;
    p.open();
    p.model->set_live("/nodes/1/children/0", Json::object({{"radius", -1.0}}));
    p.model->settle();
    CHECK(!p.model->eval_error().empty());
    CHECK(p.model->build());
    p.model->clear_live();
    p.model->settle();
    CHECK(p.model->eval_error().empty());
}

TEST_CASE("adding, disabling, moving and removing nodes are undoable steps that change the tree") {
    ModelerProject p;
    p.open();
    const std::string original = p.text();
    const std::size_t tris = p.model->build()->stats.triangles;

    ModelerEditOutcome add =
        p.model->add_node("top", Json::parse(R"({"op":"torus","id":"ring","position":[0,0.5,0]})"));
    REQUIRE_MESSAGE(add.ok, add.error);
    CHECK(add.step > 0);
    CHECK(p.model->rows().size() == 5);
    CHECK(p.model->pointer_of("ring") == "/nodes/1/children/2");
    p.model->settle();
    CHECK(p.model->build()->stats.triangles > tris);

    ModelerEditOutcome off = p.model->set_enabled("/nodes/1/children/2", false);
    REQUIRE_MESSAGE(off.ok, off.error);
    CHECK(!p.model->rows()[4].enabled);
    p.model->settle();
    CHECK(p.model->build()->stats.triangles == tris);
    ModelerEditOutcome on = p.model->set_enabled("/nodes/1/children/2", true);
    REQUIRE_MESSAGE(on.ok, on.error);
    CHECK(p.model->rows()[4].enabled);
    CHECK(!p.model->node("/nodes/1/children/2")->contains("enabled"));

    ModelerEditOutcome mv = p.model->move_node("/nodes/1/children/2", "", 0);
    REQUIRE_MESSAGE(mv.ok, mv.error);
    CHECK(p.model->rows()[0].id == "ring");

    ModelerEditOutcome rm = p.model->remove_node("/nodes/0");
    REQUIRE_MESSAGE(rm.ok, rm.error);
    CHECK(p.model->rows().size() == 4);
    CHECK(p.model->pointer_of("ring").empty());

    // Undo everything, newest first: the document is the one we started with.
    for (int id : {rm.step, mv.step, on.step, off.step, add.step}) REQUIRE(p.model->apply_step(id, false));
    CHECK(p.text() == original);
    p.model->settle();
    CHECK(p.model->build()->stats.triangles == tris);
}

TEST_CASE("steps nobody points to are dropped") {
    ModelerProject p;
    p.open();
    const int a = p.model->set_values("/nodes/0", Json::object({{"size", Json::array({2, 0.2, 2})}})).step;
    const int b = p.model->set_values("/nodes/0", Json::object({{"size", Json::array({3, 0.2, 3})}})).step;
    REQUIRE(a > 0);
    REQUIRE(b > a);
    CHECK(p.model->step_count() == 2);
    p.model->retain_steps({b});
    CHECK(p.model->step_count() == 1);
    CHECK(p.model->step(a) == nullptr);
    CHECK(p.model->step(b) != nullptr);
    CHECK(p.model->step_document(b) == kModel);
    CHECK(!p.model->apply_step(a, false));
}

TEST_CASE("a change on disk behind the panel's back is read again") {
    ModelerProject p;
    p.open();
    CHECK(!p.model->poll_external());
    p.ok("model.edit", Json::object({{"path", kModel},
                                     {"op", "set"},
                                     {"target", "post"},
                                     {"values", Json::object({{"height", 4.0}})},
                                     {"bake", false}}));
    CHECK(p.model->poll_external());
    CHECK((*p.model->node("/nodes/1/children/0"))["height"] == 4.0);
    p.model->settle();
    CHECK(p.height() > 3.0);
}

TEST_CASE("a document that does not load says why and a good one can be opened after it") {
    ModelerProject p;
    p.open();
    {
        std::ofstream f(p.dir / "assets/models/bad.model.json");
        f << R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,1,"x"]}]})";
    }
    CHECK(!p.model->open("assets/models/bad.model.json"));
    CHECK(p.model->is_open());
    CHECK(!p.model->valid());
    CHECK(!p.model->error().empty());
    CHECK(p.model->rows().empty());
    CHECK(!p.model->set_values("/nodes/0", Json::object({{"size", 2.0}})).ok);
    CHECK(!p.model->open("assets/music/x.song.json"));
    CHECK(p.model->open(kModel));
    CHECK(p.model->valid());
    p.model->settle();
    CHECK(p.model->build());
    CHECK(p.model->eval_error().empty());
}

TEST_CASE("Save bakes the .glb next to the document and check lists the findings of model.check") {
    ModelerProject p;
    p.open();
    CHECK(p.model->baked_path() == "assets/models/t.glb");
    const ModelerEditOutcome saved = p.model->save();
    CHECK_MESSAGE(saved.ok, saved.error);
    CHECK(stdfs::exists(p.dir / "assets/models/t.glb"));
    const Json check = p.model->check();
    REQUIRE_MESSAGE(check.is_object(), p.model->check_error());
    CHECK(check.contains("findings"));
    CHECK(check["mesh"]["triangles"].get<int>() > 0);
}

TEST_CASE("the document's own fields are edited like a node and are one undo step") {
    ModelerProject p;
    p.open();
    const std::string original = p.text();
    const ModelerEditOutcome out =
        p.model->set_document_field("materials", Json::parse(R"({"wood":{"color":[0.6,0.4,0.2,1]}})"));
    REQUIRE_MESSAGE(out.ok, out.error);
    CHECK(out.step > 0);
    CHECK(p.model->json().contains("materials"));
    REQUIRE(p.model->apply_step(out.step, false));
    CHECK(p.text() == original);
}

namespace {

double extent_x(const ModelerProject& p) {
    REQUIRE(p.model->build());
    return double(p.model->build()->stats.bmax.x - p.model->build()->stats.bmin.x);
}

// The test document with a `width` knob (default 2, 1 to 5) that the first number of the base's size takes.
void make_kit(ModelerProject& p) {
    p.open();
    const ModelerEditOutcome added = p.model->set_knob(
        "width", Json::parse(R"({"default":2,"min":1,"max":5,"step":0.5,"doc":"Width of the base in metres."})"));
    REQUIRE_MESSAGE(added.ok, added.error);
    const ModelerEditOutcome bound = p.model->bind_param("base", "size/0", "width");
    REQUIRE_MESSAGE(bound.ok, bound.error);
    p.model->settle();
}

}  // namespace

TEST_CASE("adding a knob, binding a param to it and unbinding are one model.edit and one undo step each") {
    ModelerProject p;
    p.open();
    const std::string original = p.text();
    REQUIRE(p.model->knobs());
    CHECK(p.model->knobs()->empty());
    const ModelerEditOutcome added = p.model->set_knob(
        "width", Json::parse(R"({"default":2,"min":1,"max":5,"step":0.5,"doc":"Width of the base in metres."})"));
    REQUIRE_MESSAGE(added.ok, added.error);
    CHECK(added.step > 0);
    REQUIRE(p.model->knobs());
    REQUIRE(p.model->knobs()->size() == 1);
    CHECK((*p.model->knobs())[0].name == "width");
    CHECK((*p.model->knobs())[0].max.value_or(0) == 5.0);
    const std::string withKnob = p.text();

    const ModelerEditOutcome bound = p.model->bind_param("base", "size/0", "width", 2.0, 0.5);
    REQUIRE_MESSAGE(bound.ok, bound.error);
    CHECK(bound.step > 0);
    const Json* base = p.model->node("/nodes/0");
    REQUIRE(base);
    const std::vector<ModelerBinding> bindings = modeler_bindings((*base)["size"], "size");
    REQUIRE(bindings.size() == 1);
    CHECK(bindings[0].param == "size/0");
    CHECK(bindings[0].knob == "width");
    CHECK(bindings[0].scale == 2.0);
    CHECK(bindings[0].offset == 0.5);
    CHECK(modeler_binding_text(bindings[0]) == "width x 2 + 0.5");
    // The param shows the knob's value (2 * 2 + 0.5), as the engine resolves it, and the view follows it.
    const Json shown = p.model->resolved_field("/nodes/0", "size");
    REQUIRE(shown.is_array());
    CHECK(shown[0].get<double>() == doctest::Approx(4.5));
    p.model->settle();
    CHECK(extent_x(p) == doctest::Approx(4.5));
    const std::string withBinding = p.text();

    // Unbinding writes the value the reference gives now: the field is a plain number, the model does not change.
    const ModelerEditOutcome unbound = p.model->unbind_param("/nodes/0", "size/0");
    REQUIRE_MESSAGE(unbound.ok, unbound.error);
    CHECK(unbound.step > 0);
    CHECK(modeler_bindings((*p.model->node("/nodes/0"))["size"], "size").empty());
    CHECK((*p.model->node("/nodes/0"))["size"][0].get<double>() == doctest::Approx(4.5));
    p.model->settle();
    CHECK(extent_x(p) == doctest::Approx(4.5));

    // Each step undoes to the text before it.
    REQUIRE(p.model->apply_step(unbound.step, false));
    CHECK(p.text() == withBinding);
    REQUIRE(p.model->apply_step(bound.step, false));
    CHECK(p.text() == withKnob);
    REQUIRE(p.model->apply_step(added.step, false));
    CHECK(p.text() == original);
}

TEST_CASE("a knob slider changes the view while it is dragged and writes the default when it is let go") {
    ModelerProject p;
    make_kit(p);
    const std::string original = p.text();
    CHECK(extent_x(p) == doctest::Approx(2.0));
    p.model->set_live("/knobs/width", Json::object({{"default", 4.0}}));
    CHECK(p.model->has_live());
    CHECK(p.model->shown_knob_default("width") == 4.0);
    // A bound param shows the dragged value at once; the file still has the old one.
    const Json shown = p.model->resolved_field("/nodes/0", "size");
    REQUIRE(shown.is_array());
    CHECK(shown[0].get<double>() == doctest::Approx(4.0));
    p.model->settle();
    CHECK(extent_x(p) == doctest::Approx(4.0));
    // A slider held still sends the same value every frame: it changes nothing, so the debounce does not start again
    // and the picture built for it stays current.
    REQUIRE(p.model->build_is_fresh());
    p.model->set_live("/knobs/width", Json::object({{"default", 4.0}}));
    CHECK(p.model->build_is_fresh());
    CHECK(p.text() == original);
    CHECK((*p.model->json()["knobs"].find("width"))["default"] == 2.0);
    // A value the knob refuses (above max) shows the problem and keeps the last mesh.
    p.model->set_live("/knobs/width", Json::object({{"default", 9.0}}));
    p.model->settle();
    CHECK(!p.model->eval_error().empty());
    CHECK(p.model->build());
    // Letting go: one model.edit knob.
    const ModelerEditOutcome out = p.model->set_knob("width", Json::object({{"default", 3.5}}), "Set knob width");
    REQUIRE_MESSAGE(out.ok, out.error);
    CHECK(out.step > 0);
    CHECK(!p.model->has_live());
    p.model->settle();
    CHECK(extent_x(p) == doctest::Approx(3.5));
    CHECK(p.model->shown_knob_default("width") == 3.5);
    REQUIRE(p.model->apply_step(out.step, false));
    p.model->settle();
    CHECK(extent_x(p) == doctest::Approx(2.0));
}

TEST_CASE("a knob a node still uses is not removed, and one nothing uses is, as one undo step") {
    ModelerProject p;
    make_kit(p);
    const std::string kit = p.text();
    const ModelerEditOutcome refused = p.model->remove_knob("width");
    CHECK(!refused.ok);
    CHECK(refused.step == 0);
    CHECK(refused.error.find("width") != std::string::npos);
    CHECK(p.text() == kit);
    CHECK(p.model->valid());
    const ModelerEditOutcome unknown = p.model->bind_param("base", "size/0", "widht");
    CHECK(!unknown.ok);
    CHECK(unknown.error.find("width") != std::string::npos);  // did you mean
    CHECK(p.text() == kit);
    REQUIRE(p.model->unbind_param("/nodes/0", "size/0").ok);
    const ModelerEditOutcome removed = p.model->remove_knob("width");
    REQUIRE_MESSAGE(removed.ok, removed.error);
    CHECK(removed.step > 0);
    CHECK(p.model->knobs()->empty());
    REQUIRE(p.model->apply_step(removed.step, false));
    REQUIRE(p.model->knobs());
    CHECK(p.model->knobs()->size() == 1);
}

TEST_CASE("the variants arguments name the open document, and model.variants writes one document per variant") {
    ModelerProject p;
    make_kit(p);
    const Json args = p.model->variants_args(3, 7, {"width"}, false);
    CHECK(args["path"] == kModel);
    CHECK(args["count"] == 3);
    CHECK(args["seed"] == 7);
    CHECK(args["vary"][0] == "width");
    CHECK(args["overwrite"] == false);
    CHECK(!p.model->variants_args(3, 7, {}, true).contains("vary"));
    CommandResult r = p.registry.call("model.variants", args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["count"] == 3);
    CHECK(r.result["reviewSheet"]["items"].size() == 3);
    for (int k = 1; k <= 3; ++k) {
        CHECK(stdfs::exists(p.dir / ("assets/models/t.v" + std::to_string(k) + ".model.json")));
        CHECK(stdfs::exists(p.dir / ("assets/models/t.v" + std::to_string(k) + ".preview.png")));
    }
    // A second run does not replace them unless asked to.
    r = p.registry.call("model.variants", args);
    CHECK(!r.ok);
}

// ---- view modes and the compare window (M88) --------------------------------------------------------------------------------------

namespace {

// A second document whose bounds are not inside the first one's: a box 4 m to the +X side.
void make_far_box(ModelerProject& p) {
    p.ok("model.create", Json::parse(R"({"path":"assets/models/far.model.json","bake":false,"nodes":[
        {"op":"box","id":"far","size":[1,1,1],"position":[4,0,0]}]})"));
}

}  // namespace

TEST_CASE("the view mode is a state of the model: it changes the picture only, never the document or the mesh") {
    ModelerProject p;
    p.open();
    CHECK(p.model->view_mode() == ModelViewMode::Shaded);
    const std::uint64_t doc = p.model->doc_revision(), build = p.model->build_revision(),
                        mode = p.model->view_mode_revision();
    const std::size_t steps = p.model->step_count();
    CHECK_FALSE(p.model->set_view_mode(ModelViewMode::Shaded));  // it was the mode already
    CHECK(p.model->view_mode_revision() == mode);
    CHECK(p.model->set_view_mode(ModelViewMode::Overdraw));
    CHECK(p.model->view_mode() == ModelViewMode::Overdraw);
    CHECK(p.model->view_mode_revision() != mode);
    CHECK(p.model->set_view_mode(ModelViewMode::UvDensity));
    CHECK(p.model->view_texture_sizes().empty());  // this model has no texture
    CHECK(p.model->doc_revision() == doc);
    CHECK(p.model->build_revision() == build);
    CHECK(p.model->step_count() == steps);
    CHECK(p.model->set_view_mode(ModelViewMode::Shaded));
}

TEST_CASE("the compare window's two panes have one size, side by side or stacked, whichever leaves them larger") {
    const ModelerCompareLayout wide = modeler_compare_layout(1000, 300, 8);
    CHECK_FALSE(wide.stacked);
    CHECK(wide.width == 496);
    CHECK(wide.height == 300);
    const ModelerCompareLayout tall = modeler_compare_layout(300, 1000, 8);
    CHECK(tall.stacked);
    CHECK(tall.width == 300);
    CHECK(tall.height == 496);
    const ModelerCompareLayout tiny = modeler_compare_layout(40, 30, 8);
    CHECK(tiny.width == 64);
    CHECK(tiny.height == 64);
    const ModelerCompareLayout huge = modeler_compare_layout(5000, 5000, 8);
    CHECK(huge.width == 640);
    CHECK(huge.height == 640);
}

TEST_CASE("compare: the numbers are assets.compare_models', and a missing file fails with a message and a hint") {
    ModelerProject p;
    p.open();
    make_far_box(p);
    ModelerCompare c(p.dir.string());
    c.set_async(false);
    CHECK(c.state() == ModelerCompare::State::Empty);
    c.open(kModel, "assets/models/far.model.json");
    REQUIRE(c.state() == ModelerCompare::State::Ready);
    CommandResult r = p.registry.call(
        "assets.compare_models",
        Json::parse(R"({"before":"assets/models/t.model.json","after":"assets/models/far.model.json"})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    for (const char* key : {"before", "after", "differences"}) {
        REQUIRE(c.numbers().contains(key));
        CHECK(c.numbers()[key] == r.result[key]);  // the same function made both
    }
    c.open(kModel, "assets/models/nope.glb");
    CHECK(c.state() == ModelerCompare::State::Failed);
    CHECK(c.error().find("after") != std::string::npos);
    CHECK(c.sides() == nullptr);
    c.open(kModel, "assets/models/t.png");
    CHECK(c.state() == ModelerCompare::State::Failed);
    c.close();
    CHECK(c.state() == ModelerCompare::State::Empty);
}

TEST_CASE("compare: one camera frames the union of both bounds and both panes are made from it") {
    ModelerProject p;
    p.open();
    make_far_box(p);
    ModelerCompare c(p.dir.string());
    c.set_async(false);
    c.open(kModel, "assets/models/far.model.json");
    REQUIRE(c.ready());
    const ModelCompareSides& s = *c.sides();
    const Vec3 lo = min(s.before.lo, s.after.lo), hi = max(s.before.hi, s.after.hi);
    const ModelViewFrame f = c.frame();
    CHECK(f.center.x == doctest::Approx((lo.x + hi.x) * 0.5f).epsilon(1e-4));
    CHECK(f.center.y == doctest::Approx((lo.y + hi.y) * 0.5f).epsilon(1e-4));
    CHECK(f.radius == doctest::Approx(double(length(hi - lo)) * 0.5).epsilon(1e-4));
    // Neither model alone would frame this much: the union is wider than the first model's own sphere.
    CHECK(f.radius > double(length(s.before.hi - s.before.lo)) * 0.5);
    // The options of the two panes are the same, so is the camera.
    const ModelViewOptions o = c.options(200, 120);
    CHECK(o.center.x == f.center.x);
    CHECK(o.radius == f.radius);
    const ModelViewCamera cam = c.camera(200, 120);
    double sx = 0, sy = 0, depth = 0;
    CHECK(cam.project(lo, sx, sy, depth));
    CHECK(sx >= 0);
    CHECK(cam.project(hi, sx, sy, depth));
    CHECK(sx <= 200);
    CHECK(sy <= 120);
}

TEST_CASE("compare: orbit, zoom and the mode move both pictures, which stay the size they were asked for") {
    ModelerProject p;
    p.open();
    make_far_box(p);
    ModelerCompare c(p.dir.string());
    c.set_async(false);
    c.open(kModel, "assets/models/far.model.json");
    REQUIRE(c.ready());
    using Side = ModelerCompare::Side;
    const Image b0 = c.render(Side::Before, 160, 100, 1), a0 = c.render(Side::After, 160, 100, 1);
    REQUIRE(b0.width == 160);
    REQUIRE(b0.height == 100);
    REQUIRE(a0.width == 160);
    REQUIRE(a0.height == 100);
    CHECK(b0.rgba == c.render(Side::Before, 160, 100, 1).rgba);  // deterministic
    std::uint64_t rev = c.revision();
    c.orbit(40, 10);
    CHECK(c.revision() != rev);
    CHECK(c.render(Side::Before, 160, 100, 1).rgba != b0.rgba);
    CHECK(c.render(Side::After, 160, 100, 1).rgba != a0.rgba);
    rev = c.revision();
    c.zoom_by(3);
    CHECK(c.zoom() > 1.0f);
    CHECK(c.revision() != rev);
    c.reset_view();
    CHECK(c.yaw() == 30.0f);
    CHECK(c.pitch() == 20.0f);
    CHECK(c.zoom() == 1.0f);
    CHECK(c.render(Side::Before, 160, 100, 1).rgba == b0.rgba);  // back to the first picture
    rev = c.revision();
    CHECK_FALSE(c.set_mode(ModelViewMode::Shaded));  // the same mode: nothing to redraw
    CHECK(c.revision() == rev);
    for (ModelViewMode m : {ModelViewMode::Normals, ModelViewMode::UvDensity, ModelViewMode::Overdraw}) {
        CHECK(c.set_mode(m));
        CHECK(c.options(10, 10).mode == m);  // one mode for both sides
        CHECK(c.render(Side::Before, 160, 100, 1).rgba != b0.rgba);
        CHECK(c.render(Side::After, 160, 100, 1).rgba != a0.rgba);
    }
    // Panes of another shape get the same scale: the camera scales with the smaller side.
    CHECK(c.camera(300, 100).focal == doctest::Approx(c.camera(100, 100).focal));
    const Image tall = c.render(Side::After, 90, 200, 1);
    CHECK(tall.width == 90);
    CHECK(tall.height == 200);
}

TEST_CASE("compare: the latest request is the one that shows, and a document compares with its exported .glb") {
    ModelerProject p;
    p.open();
    make_far_box(p);
    REQUIRE_MESSAGE(p.model->save().ok, "bake");
    REQUIRE(p.model->baked_path() == "assets/models/t.glb");
    // The VFS holds this project, as in the editor, so the loads run in a worker (start() loads inline otherwise).
    const stdfs::path oldRoot = fs::project_root();
    fs::set_project_root(p.dir);
    struct RootBack {
        stdfs::path root;
        ~RootBack() { fs::set_project_root(root); }
    } rootBack{oldRoot};
    ModelerCompare c(p.dir.string());
    c.open(kModel, "assets/models/far.model.json");
    c.open(kModel, "assets/models/t.glb");  // replaces the first request while it may still run
    c.settle();
    REQUIRE(c.ready());
    CHECK(c.after_path() == "assets/models/t.glb");
    CHECK(c.sides()->after.path == "assets/models/t.glb");
    CHECK(c.numbers()["differences"]["trianglesRemoved"].is_number());
    // The same document twice: nothing was lost, so nothing differs.
    CHECK(c.numbers()["before"]["triangles"] == c.numbers()["after"]["triangles"]);
    // A load that is still in flight when the window closes does not bring it back: tick() until the worker's result was collected.
    c.open(kModel, "assets/models/far.model.json");
    c.close();
    for (int i = 0; i < 20000 && c.busy(); ++i) {
        c.tick();
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    CHECK_FALSE(c.busy());
    CHECK(c.state() == ModelerCompare::State::Empty);
    CHECK(c.sides() == nullptr);
    CHECK(c.numbers().is_null());
}

TEST_CASE("compare: a window on a project that is not the VFS's loads where it is asked, with the root put back") {
    ModelerProject p;
    p.open();
    make_far_box(p);
    const stdfs::path root = fs::project_root();
    fs::set_project_root(p.dir / "elsewhere");  // the VFS is on another project: no worker may read this one's files
    ModelerCompare c(p.dir.string());
    c.open(kModel, "assets/models/far.model.json");
    CHECK_FALSE(c.busy());  // it ran inside open(): nothing was left to a worker
    CHECK(c.ready());
    CHECK(fs::project_root() == p.dir / "elsewhere");  // and the root is as it was
    fs::set_project_root(root);
}

// ---- New tree (the Model panel's row: tree.create) ---------------------------------------------------------------------------------

TEST_CASE("new tree: the dice is the editor's own repeatable chain, from 0 to 9999") {
    Rng a(0x7472656573656564ULL), b(0x7472656573656564ULL);
    std::int64_t previous = -1;
    bool moved = false;
    for (int i = 0; i < 50; ++i) {
        const std::int64_t s = modeler_dice_seed(a);
        CHECK(s >= 0);
        CHECK(s <= 9999);
        CHECK(s == modeler_dice_seed(b));
        moved = moved || (previous >= 0 && s != previous);
        previous = s;
    }
    CHECK(moved);
}

TEST_CASE(
    "new tree: the arguments name the document and the clamped seed, and leave the height to the preset when it is 0") {
    ModelerTreeRequest req;
    req.preset = "palm";
    req.seed = 99999999999;
    Json a = modeler_tree_args("assets/models/palm.model.json", req);
    CHECK(a["path"] == "assets/models/palm.model.json");
    CHECK(a["preset"] == "palm");
    CHECK(a["seed"] == 2147483647);
    CHECK(a["impostor"] == false);
    CHECK(!a.contains("height"));
    CHECK(!a.contains("overwrite"));
    req.seed = -5;
    req.height = 500;
    req.impostor = true;
    a = modeler_tree_args("assets/models/palm.model.json", req);
    CHECK(a["seed"] == 0);
    CHECK(a["height"] == 100);
    CHECK(a["impostor"] == true);
}

TEST_CASE("new tree: every preset of the row is one tree.create accepts") {
    ModelerProject p;
    REQUIRE(modeler_tree_presets().size() == 6);
    for (const std::string& preset : modeler_tree_presets()) {
        ModelerTreeRequest req;
        req.preset = preset;
        Json args = modeler_tree_args(modeler_free_tree_path(p.dir.string(), preset), req);
        args["dryRun"] = true;
        const CommandResult r = p.registry.call("tree.create", args);
        CHECK_MESSAGE(r.ok, preset << ": " << r.error.dump());
    }
}

TEST_CASE(
    "new tree: Create makes a document that opens with its knobs, never replaces one, and takes the next free name") {
    ModelerProject p;
    ModelerTreeRequest req;
    req.preset = "conifer";
    req.seed = 7;
    const std::string first = modeler_free_tree_path(p.dir.string(), "conifer");
    CHECK(first == "assets/models/conifer.model.json");
    CommandResult r = p.registry.call("tree.create", modeler_tree_args(first, req));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["document"] == first);
    CHECK(stdfs::exists(p.dir / "assets/models/conifer.glb"));

    // The name is taken (its textures and its .glb as well): the next try is conifer_2, and a path forced onto the first is refused with the message the row shows.
    const std::string second = modeler_free_tree_path(p.dir.string(), "conifer");
    CHECK(second == "assets/models/conifer_2.model.json");
    r = p.registry.call("tree.create", modeler_tree_args(first, req));
    CHECK(!r.ok);
    CHECK(r.error["code"] == "exists");
    CHECK(!r.error.value("hint", std::string()).empty());
    std::error_code ec;
    stdfs::remove(p.dir / "assets/models/conifer.model.json",
                  ec);  // only the document is gone: its textures still name the tree
    CHECK(modeler_free_tree_path(p.dir.string(), "conifer") == second);

    // The new document opens in the panel, its seed and height are sliders (knobs), and a slider is one model.edit and one undo step.
    r = p.registry.call("tree.create", modeler_tree_args(second, req));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE_MESSAGE(p.model->open(second), p.model->error());
    REQUIRE_MESSAGE(p.model->valid(), p.model->error());
    p.model->settle();
    const std::vector<ModelKnob>* knobs = p.model->knobs();
    REQUIRE(knobs);
    bool seed = false, height = false;
    for (const ModelKnob& k : *knobs) {
        seed = seed || k.name == "seed";
        height = height || k.name == "height";
    }
    CHECK(seed);
    CHECK(height);
    REQUIRE(p.model->build());
    CHECK(p.model->build()->stats.triangles > 0);
    const ModelerEditOutcome out = p.model->set_knob("seed", Json::object({{"default", 12}}));
    CHECK_MESSAGE(out.ok, out.error);
    CHECK(out.step > 0);
}

// ---- paint mode (model_paint_tool.h) ------------------------------------------------------------------------------------

namespace {

constexpr const char* kPaintedModel = "assets/models/crate.model.json";

struct PaintProject {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<ModelPaintTool> tool;
    PaintProject() {
        dir = fs::make_temp_dir("fa_modeler_paint").value();
        register_asset_commands(registry, dir.string());
        stdfs::create_directories(dir / "assets/models");
        std::ofstream(dir / kPaintedModel, std::ios::binary) << R"({"format": "factoria.model/1",
            "materials": {"wood": {"color": [0.55, 0.35, 0.2, 1]}},
            "nodes": [{"op": "rounded_box", "id": "body", "size": [1, 1, 1], "radius": 0.08, "material": "wood"}],
            "uv": {"method": "unwrap"}, "texturing": {"size": 256}})";
        tool = std::make_unique<ModelPaintTool>(
            dir.string(), [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        tool->set_async(false);
    }
    ~PaintProject() {
        tool.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void tick() { tool->tick(kPaintedModel, 1); }
    void wait_ready() {
        for (int i = 0; i < 4 && !tool->ready(); ++i) tick();
        REQUIRE_MESSAGE(tool->ready(), tool->error());
    }
    Vec3 surface(float x, float y) const {
        const auto hit = tool->raycast({x, y, 3}, {0, 0, -1});
        REQUIRE(hit);
        return hit->point;
    }
    // a drag along a line of the front face; false when it did not start
    bool drag(float x0, float x1, float y) {
        if (!tool->begin(surface(x0, y))) return false;
        for (int i = 1; i <= 8; ++i) tool->add(surface(x0 + (x1 - x0) * float(i) / 8, y));
        return true;
    }
    ModelPaintOutcome let_go() {
        tool->release();
        for (int i = 0; i < 3; ++i) tick();
        auto out = tool->take_outcome();
        REQUIRE(out);
        return *out;
    }
    // every file under assets/, by its path
    std::map<std::string, std::string> files() const {
        std::map<std::string, std::string> out;
        for (const auto& entry : stdfs::recursive_directory_iterator(dir / "assets")) {
            if (!entry.is_regular_file()) continue;
            std::ifstream in(entry.path(), std::ios::binary);
            out[entry.path().lexically_relative(dir).generic_string()] =
                std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
        }
        return out;
    }
    Image png(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        const std::string bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
        auto image = decode_image(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size());
        REQUIRE_MESSAGE(image.ok(), rel);
        return std::move(*image);
    }
};

// Texels that differ by more than a rounding step (a texel nobody sees has no colour to compare).
int differing(const Image& a, const Image& b) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    int n = 0;
    for (std::size_t i = 0; i + 3 < a.rgba.size(); i += 4) {
        if (a.rgba[i + 3] == 0 && b.rgba[i + 3] == 0) continue;
        for (std::size_t c = 0; c < 4; ++c)
            if (std::abs(int(a.rgba[i + c]) - int(b.rgba[i + c])) > 1) {
                ++n;
                break;
            }
    }
    return n;
}

int painted_texels(const Image& a) {
    int n = 0;
    for (std::size_t i = 3; i < a.rgba.size(); i += 4) n += a.rgba[i] != 0;
    return n;
}

}  // namespace

TEST_CASE("the paint tool: the preview is what the one stroke command writes, and a step restores every file") {
    PaintProject p;
    p.wait_ready();
    ModelPaintSettings& set = p.tool->settings;
    set.radius = 0.12f;
    set.hardness = 0.4f;
    set.opacity = 0.6f;
    set.mirrorX = true;
    set.on[std::size_t(PaintChannel::Roughness)] = true;
    const auto before = p.files();
    CHECK(painted_texels(p.tool->picture()) == 0);

    REQUIRE_MESSAGE(p.drag(0.05f, 0.3f, 0.1f), p.tool->message());
    const Image preview = p.tool->picture();
    CHECK(painted_texels(preview) > 100);
    CHECK(p.files() == before);  // nothing is written while the button is down
    const ModelPaintOutcome first = p.let_go();
    REQUIRE_MESSAGE(first.ok, first.error);
    CHECK(first.step > 0);
    CHECK(p.tool->step_count() == 1);
    // (an untextured model has no picture under the layer yet: the preview is the layer itself)
    CHECK(differing(preview, p.png("assets/models/crate.paint.png")) == 0);
    const auto once = p.files();

    // textured now, the picture is the whole document: the paint over the model's own base
    p.wait_ready();
    CHECK(differing(p.tool->picture(), p.png("assets/models/crate.texture.png")) == 0);
    REQUIRE_MESSAGE(p.drag(0.2f, -0.1f, 0.05f), p.tool->message());
    const Image second_preview = p.tool->picture();
    const ModelPaintOutcome second = p.let_go();
    REQUIRE_MESSAGE(second.ok, second.error);
    CHECK(differing(second_preview, p.png("assets/models/crate.texture.png")) == 0);
    const auto twice = p.files();

    // the next stroke starts at once, without reading the model again, and its preview is exact too
    CHECK(p.tool->ready());
    CHECK_FALSE(p.tool->loading());
    set.stencil = false;
    REQUIRE_MESSAGE(p.drag(-0.3f, 0.25f, -0.15f), p.tool->message());
    const Image third_preview = p.tool->picture();
    const ModelPaintOutcome third = p.let_go();
    REQUIRE_MESSAGE(third.ok, third.error);
    CHECK(differing(third_preview, p.png("assets/models/crate.texture.png")) == 0);
    const auto thrice = p.files();

    for (const auto& [step, left] : {std::pair{third.step, &twice}, {second.step, &once}, {first.step, &before}}) {
        const ModelPaintOutcome undone = p.tool->apply_step(step, false);
        REQUIRE_MESSAGE(undone.ok, undone.error);
        CHECK(p.files() == *left);
    }
    for (const int step : {first.step, second.step, third.step}) {
        const ModelPaintOutcome redone = p.tool->apply_step(step, true);
        REQUIRE_MESSAGE(redone.ok, redone.error);
    }
    CHECK(p.files() == thrice);
    p.wait_ready();  // read again after the files changed
    CHECK(differing(third_preview, p.tool->picture()) == 0);

    // the pipette reads the viewed channel where it is pointed
    set.baseColor = {0, 0, 0};
    set.erase = true;
    const auto hit = p.tool->raycast({0.45f, -0.45f, 3}, {0, 0, -1});
    REQUIRE(hit);
    REQUIRE(p.tool->pick(*hit));
    CHECK(set.baseColor[0] == doctest::Approx(0.55f).epsilon(0.05).scale(1));  // the material's colour, encoded
    CHECK_FALSE(set.erase);
}

TEST_CASE("the paint tool: a cancelled stroke writes nothing, a refusal says why, a changed source is kept") {
    PaintProject p;
    p.wait_ready();
    const auto before = p.files();
    p.tool->settings.on = {};
    CHECK_FALSE(p.tool->begin(p.surface(0, 0)));
    CHECK(p.tool->message().find("Tick a channel") != std::string::npos);
    p.tool->settings.on[0] = true;
    p.tool->settings.stencil = true;
    CHECK_FALSE(p.tool->begin(p.surface(0, 0)));
    CHECK(p.tool->message().find("stencil") != std::string::npos);
    p.tool->settings.stencil = false;

    REQUIRE_MESSAGE(p.drag(-0.2f, 0.2f, 0), p.tool->message());
    p.tool->cancel();
    for (int i = 0; i < 3; ++i) p.tick();
    CHECK_FALSE(p.tool->take_outcome());
    CHECK(p.files() == before);
    CHECK(painted_texels(p.tool->picture()) == 0);

    REQUIRE_MESSAGE(p.drag(-0.2f, 0.2f, 0), p.tool->message());
    const ModelPaintOutcome painted = p.let_go();
    REQUIRE_MESSAGE(painted.ok, painted.error);
    // a layer somebody else wrote since: the step is refused whole
    REQUIRE(p.files().count("assets/models/crate.paint.png") == 1);
    p.wait_ready();
    std::ofstream(p.dir / "assets/models/crate.paint.png", std::ios::binary | std::ios::app) << "edited";
    const auto changed = p.files();
    // the preview is never made over files something else wrote: the stroke is refused and the session read again
    CHECK_FALSE(p.tool->begin(p.surface(0, 0)));
    CHECK(p.tool->message().find("changed on disk") != std::string::npos);
    const ModelPaintOutcome refused = p.tool->apply_step(painted.step, false);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.find("changed since this step") != std::string::npos);
    CHECK(p.files() == changed);

    // the oldest steps go when their contents pass the cap; the newest stays
    p.wait_ready();
    REQUIRE_MESSAGE(p.drag(-0.2f, 0.2f, 0.2f), p.tool->message());
    p.tool->set_history_cap(1);
    REQUIRE(p.let_go().ok);
    CHECK(p.tool->step_count() == 1);
    CHECK_FALSE(p.tool->has_step(painted.step));
}

TEST_CASE("the paint tool: while the model's files are held a stroke waits and the other edits are refused") {
    PaintProject p;
    bool held = false;
    p.tool->set_held([&] { return held; });
    p.wait_ready();
    const auto before = p.files();
    REQUIRE_MESSAGE(p.drag(-0.2f, 0.2f, 0), p.tool->message());
    held = true;
    p.tool->release();
    for (int i = 0; i < 6; ++i) p.tick();
    CHECK(p.tool->pending());
    CHECK_FALSE(p.tool->take_outcome());
    CHECK(p.files() == before);
    held = false;
    for (int i = 0; i < 3; ++i) p.tick();
    const auto painted = p.tool->take_outcome();
    REQUIRE(painted);
    CHECK(painted->ok);
    const auto after = p.files();
    CHECK(after != before);
    p.wait_ready();
    held = true;
    const ModelPaintOutcome refused = p.tool->layer_edit(Json::object({{"op", "add"}, {"layer", "rust"}}));
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.find("being saved") != std::string::npos);
    CHECK(p.files() == after);
}

TEST_CASE("the paint tool opens on a worker thread, and leaving it halfway is safe") {
    PaintProject p;
    struct RootBack {
        stdfs::path root = fs::project_root();
        ~RootBack() { fs::set_project_root(root); }
    } back;
    fs::set_project_root(p.dir);  // off the UI thread only while the VFS is on this project
    p.tool->set_async(true);
    const auto wait_open = [&p] {
        for (int i = 0; i < 24000 && !p.tool->ready(); ++i) {
            p.tick();
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
        }
        REQUIRE_MESSAGE(p.tool->ready(), p.tool->error());
    };
    p.tick();
    CHECK(p.tool->loading());
    CHECK_FALSE(p.tool->begin({0, 0, 0.5f}));  // not yet, and it says so
    CHECK_FALSE(p.tool->message().empty());
    const auto wait_prepared = [&p] {
        for (int i = 0; i < 24000 && !p.tool->stroke_prepared(); ++i) {
            p.tick();
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
        }
        REQUIRE(p.tool->stroke_prepared());
    };
    wait_open();
    REQUIRE_MESSAGE(p.drag(-0.2f, 0.2f, 0), p.tool->message());
    CHECK(painted_texels(p.tool->picture()) > 100);
    const ModelPaintOutcome painted = p.let_go();
    REQUIRE_MESSAGE(painted.ok, painted.error);
    wait_open();
    CHECK(differing(p.tool->picture(), p.png("assets/models/crate.texture.png")) == 0);

    // a stroke that starts from the buffers made aside paints what one that makes its own does
    wait_prepared();
    REQUIRE_MESSAGE(p.drag(-0.2f, 0.2f, 0.2f), p.tool->message());
    CHECK_FALSE(p.tool->stroke_prepared());
    const ModelPaintOutcome again = p.let_go();
    REQUIRE_MESSAGE(again.ok, again.error);
    wait_open();
    CHECK(differing(p.tool->picture(), p.png("assets/models/crate.texture.png")) == 0);
    // another layer: what was made for this one is not used
    wait_prepared();
    p.tool->settings.layer = "nowhere";
    CHECK_FALSE(p.tool->begin(p.surface(0, 0)));
    CHECK_FALSE(p.tool->message().empty());
    p.tool->settings.layer = "paint";

    // another model while it opens: what the worker read is dropped
    p.tool->invalidate();
    p.tick();
    REQUIRE(p.tool->loading());
    for (int i = 0; i < 24000 && p.tool->loading(); ++i) {
        p.tool->tick("", 1);
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    }
    p.tool->tick("", 1);
    CHECK(p.tool->session() == nullptr);
    CHECK_FALSE(p.tool->ready());

    // gone while it opens: the tool waits for its worker
    p.tick();
    CHECK(p.tool->loading());
    p.tool.reset();
}

TEST_CASE("the paint tool says which texels changed, and hands over the copies of a picture it opens") {
    PaintProject p;
    p.tool->want_copies(true);
    p.wait_ready();
    PaintTiles changed;
    CHECK(p.tool->take_change(changed));  // all of it
    const auto made = p.tool->take_copies();
    REQUIRE(made[0]);
    REQUIRE(made[1]);
    CHECK(made[0]->rgba == p.tool->picture().rgba);
    CHECK(made[1]->rgba == p.tool->picture().rgba);
    CHECK_FALSE(p.tool->take_copies()[0]);

    // a copy brought up to date with only the tiles named is the picture, stroke after stroke
    Image copy = *made[0];
    const auto follow = [&] {
        const Image& picture = p.tool->picture();
        if (p.tool->take_change(changed)) {
            copy = picture;
            return;
        }
        changed.each([&](const PaintRect& r) {
            for (int y = r.y; y < r.y + r.height; ++y) {
                const std::size_t at = (std::size_t(y) * std::size_t(picture.width) + std::size_t(r.x)) * 4;
                std::copy_n(&picture.rgba[at], std::size_t(r.width) * 4, &copy.rgba[at]);
            }
        });
    };
    for (const float y : {0.0f, 0.25f}) {
        REQUIRE_MESSAGE(p.drag(-0.25f, 0.25f, y), p.tool->message());
        follow();
        CHECK(copy.rgba == p.tool->picture().rgba);
        const ModelPaintOutcome out = p.let_go();
        REQUIRE_MESSAGE(out.ok, out.error);
        p.wait_ready();
        follow();
        CHECK(copy.rgba == p.tool->picture().rgba);
    }
    // a stroke given up
    REQUIRE_MESSAGE(p.drag(-0.25f, 0.25f, -0.25f), p.tool->message());
    follow();
    p.tool->cancel();
    follow();
    CHECK(copy.rgba == p.tool->picture().rgba);
}

TEST_CASE("model_view samples the atlas of an item over what lies under it") {
    MeshData mesh;
    for (const Vec3 v : {Vec3{-1, -1, 0}, Vec3{1, -1, 0}, Vec3{1, 1, 0}, Vec3{-1, 1, 0}}) {
        mesh.positions.insert(mesh.positions.end(), {v.x, v.y, v.z});
        mesh.normals.insert(mesh.normals.end(), {0, 0, 1});
        mesh.uvs.insert(mesh.uvs.end(), {(v.x + 1) / 2, (1 - v.y) / 2});
    }
    mesh.indices = {0, 1, 2, 0, 2, 3};
    mesh.hasUvs = true;
    MeshSubmesh all;
    all.count = 6;
    mesh.submeshes.push_back(all);
    // red on the left half of the atlas, nothing on the right
    Image picture;
    picture.width = picture.height = 16;
    picture.rgba.assign(16 * 16 * 4, 0);
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 8; ++x) {
            std::uint8_t* px = &picture.rgba[std::size_t(y * 16 + x) * 4];
            px[0] = 255;
            px[3] = 255;
        }
    ModelViewAtlas atlas;
    atlas.picture = &picture;
    atlas.under = {Color{0, 1, 0, 1}};
    atlas.lit = false;
    ModelViewItem item;
    item.mesh = &mesh;
    item.atlas = &atlas;
    ModelViewOptions o;
    o.width = o.height = 128;
    o.yawDeg = o.pitchDeg = 0;
    o.orthographic = true;
    o.wireframe = false;
    o.ground = false;
    const Image view = render_model_view({item}, o);
    const auto at = [&](int x) { return &view.rgba[std::size_t(64 * view.width + x) * 4]; };
    CHECK(at(44)[0] > 180);
    CHECK(at(44)[1] < 40);
    CHECK(at(84)[1] > 180);
    CHECK(at(84)[0] < 40);
}

TEST_CASE("modeler: a drawn outline is one model.edit and one undo step, and so is each change of its points") {
    ModelerProject p;
    p.open();
    const std::string before = p.text();

    OutlineDraw tool;
    ModelViewOptions o;
    o.width = o.height = 400;
    o.yawDeg = o.pitchDeg = 0;
    o.orthographic = true;
    const ModelViewCamera camera = model_view_camera(o, {0, 0, 0}, 2);
    tool.set_view(camera, OutlineView::Front, 0.25);
    const auto click = [&](double x, double y) {
        double sx = 0, sy = 0;
        REQUIRE(tool.screen({x, y}, sx, sy));
        tool.press(sx, sy);
        return tool.release(sx, sy);
    };
    click(0, 0);
    click(1, 0);
    click(1, 1);
    const std::optional<OutlineWrite> add = tool.close();
    REQUIRE_MESSAGE(add.has_value(), tool.message());
    CHECK(p.text() == before);  // nothing is written while drawing
    const ModelerEditOutcome added = p.model->add_node("", add->node, -1, add->label);
    REQUIRE_MESSAGE(added.ok, added.error);
    CHECK(added.step > 0);
    CHECK(p.model->step_count() == 1);
    tool.committed();
    const std::string pointer = added.result["edit"]["pointer"].get<std::string>();
    const std::string drawn = p.text();

    const Json* written = p.model->node(pointer);
    REQUIRE(written);
    const std::optional<OutlineTarget> target = outline_target(*p.model->doc(), pointer, written);
    REQUIRE(target);
    CHECK_FALSE(target->knobPoints);
    tool.set_target(target, p.model->doc_revision());
    // Now in the node's own plane, around the middle of the drawing: the edge from the second point to the third is at
    // x = 0.5, and a click in its middle adds a point there.
    const std::optional<OutlineWrite> set = click(0.5, 0);
    REQUIRE_MESSAGE(set.has_value(), tool.message());
    const ModelerEditOutcome changed = p.model->set_values(set->pointer, set->values, set->label);
    REQUIRE_MESSAGE(changed.ok, changed.error);
    CHECK(p.model->step_count() == 2);
    CHECK((*p.model->node(pointer))["points"].size() == 4);

    REQUIRE(p.model->apply_step(changed.step, false));
    CHECK(p.text() == drawn);
    REQUIRE(p.model->apply_step(added.step, false));
    CHECK(p.text() == before);
}
