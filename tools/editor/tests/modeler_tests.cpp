// The Model panel's model (modeler_model.h): every edit is the model.edit call an AI would run and one undo step, a slider being dragged only
// changes the copy the viewport evaluates, the mesh follows the edits, and Save bakes the .glb. No window: the model calls the real commands of
// a temporary project.
#include <chrono>
#include <filesystem>
#include <fstream>
#include <thread>

#include "doctest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/asset_import.h"
#include "fa/tooling/model_before_after.h"
#include "modeler_before_after.h"
#include "modeler_model.h"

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
