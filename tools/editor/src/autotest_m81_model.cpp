// Autotest section M6: the Model panel's knobs and variants.
// Each section is an Editor::at_section_<id>(AtScript&) that adds its steps to the script, called by at_build_tools_script in the order of
// the full run (autotest_sections.h).
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <functional>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/tooling/model_compare.h"
#include "fa/tooling/model_view.h"
#include "fa/tooling/play_auto.h"  // factoria_executable
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

namespace stdfs = std::filesystem;

}  // namespace

void Editor::at_section_M6(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // The Model panel's knobs (docs/editor/EDITOR_ANIMATION.md, "Model panel"): a document with a `width` knob that the base's size takes; the
    // knob's slider is dragged (the view follows while the mouse is down, one model.edit and one undo step when it is let go), Undo and Redo
    // walk it through the editor's stack, a node's bound parameter shows the knob and Unbind writes a plain value (one undo step), and the
    // Variants form draws three variants (model.variants in a child factoria, then review.sheet) that open in the Review window. The child
    // runs only when a factoria executable is next to the editor or FA_FACTORIA_EXE names one; without it the panel's message says so, and
    // that is what is checked. Every wait is a condition, not a frame count.
    struct Ks {
        std::size_t undo = 0;
        double extent = 0;
        std::uint64_t renders = 0;
        Vec2 start{};
        bool exe = false;
        Rng dice;
        std::uint64_t trees = 0;
        std::string openDoc;  // the document the panel had open before an extra New tree run
        bool raced = false;   // the run finished before the script could act on it
    };
    auto ks = std::make_shared<Ks>();
    const std::string dir = "assets/at-knobs";
    const std::string doc = dir + "/kit.model.json";
    auto wait_until = [this, &step](std::function<bool()> cond, int waits = 1) {
        for (int i = 0; i < waits; ++i)
            step(1, [this, cond] {
                atWaitCount_ = 0;
                atWaitUntil_ = cond;
            });
    };
    auto click_widget = [this, &step](const std::string& name) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name)); });
        step(4, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name)); });
    };
    auto settled = [this] {
        const ModelerModel* m = modeler_.model.get();
        return m && m->is_open() && m->valid() && !m->busy() && m->build_is_fresh() && modeler_.picture.view != 0 &&
               !m->has_live();
    };
    auto extent_x = [this]() -> double {
        const ModelerBuildPtr b = modeler_.model ? modeler_.model->build() : nullptr;
        return b ? double(b->stats.bmax.x - b->stats.bmin.x) : 0.0;
    };
    // The files tree.create writes for `name` (a preset, with the _2.. suffix of a taken name): removed by exact name before
    // the runs and after them, so a leftover of an earlier run never changes the name the next one gets.
    auto drop_tree_files = [this] {
        std::error_code ec;
        for (const char* preset : {"conifer", "grass"})
            for (int n = 1; n <= 6; ++n) {
                const std::string name = n == 1 ? std::string(preset) : std::string(preset) + "_" + std::to_string(n);
                for (const std::string& rel :
                     {"assets/models/" + name + ".model.json", "assets/models/" + name + ".glb",
                      "assets/models/" + name + ".lod1.glb", "assets/models/" + name + ".prefab.json",
                      "assets/textures/" + name + "_bark.png", "assets/textures/" + name + "_leaf.png"})
                    stdfs::remove(fs::path_from_utf8(projectDir_) / fs::path_from_utf8(rel), ec);
            }
        project_files_changed();
    };
    // A click on a widget that is there only while something holds (the Cancel button of a run): nothing happens otherwise.
    auto click_if = [this, &step](const std::string& name, std::function<bool()> cond) {
        step(2, [this, name, cond] {
            if (cond() && at_visible(name)) inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name));
        });
        step(2, [this, name, cond] {
            if (cond() && at_visible(name)) inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name));
        });
        step(4, [this, name, cond] {
            if (cond() && at_visible(name)) inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name));
        });
    };
    auto file_json = [this](const std::string& rel) {
        Json j = Json::parse(read_file(projectDir_ + "/" + rel), nullptr, false);
        return j.is_discarded() ? Json::object() : j;
    };

    // ---- a kit document: one knob, taken by the first number of the base's size
    step(2, [this, ks, dir, doc] {
        std::error_code ec;
        stdfs::remove_all(projectDir_ + "/" + dir, ec);  // a leftover of an earlier run
        write_file(projectDir_ + "/" + doc, R"({
  "format": "factoria.model/1",
  "doc": "A base whose width is a knob.",
  "knobs": {"width": {"default": 2, "min": 1, "max": 5, "step": 0.5, "doc": "Width of the base in metres."}},
  "nodes": [{"op": "box", "id": "base", "size": [{"$knob": "width"}, 0.2, 1], "part": "base", "align": "bottom"}]
}
)");
        ks->exe = !factoria_executable().empty();
        modeler_.variantsOpen = false;
        modeler_.knobNewOpen = false;
        showModeler_ = true;
        open_model_document(doc);
    });
    wait_until([this, settled] { return at_visible("mod:knob:width") && at_visible("mod:knob:newform") && settled(); });
    step(3, [this, ks, extent_x] {
        at_check(modeler_.model->valid(), "the kit document opened");
        at_check(modeler_.model->knobs() && modeler_.model->knobs()->size() == 1, "...with its one knob");
        at_check(at_visible("mod:knob:remove:width") && at_visible("mod:variants"),
                 "...the Knobs section lists the knob with its Remove button, and the Variants form is there");
        at_check(std::fabs(extent_x() - 2.0) < 1e-3, "...the base is as wide as the knob's default");
        ks->undo = undo_depth();
        ks->extent = extent_x();
        ks->renders = modeler_.renderCount;
    });
    snap("editor_model_knobs.png");

    // ---- the slider: the view follows while the mouse is down, the default is written when it is let go
    step(2, [this, ks] {
        const Vec2 c = at_widget("mod:knob:width");
        ks->start = Vec2{c.x, c.y};
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, ks->start);
    });
    step(2, [this, ks] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, ks->start); });
    step(2, [this, ks] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{ks->start.x + 12.0f, ks->start.y}); });
    wait_until([this, ks, extent_x] { return modeler_.model->has_live() && extent_x() > ks->extent + 0.2; });
    step(3, [this, ks, extent_x] {
        at_check(modeler_.model->has_live(), "dragging the knob's slider shows its value only in the view");
        at_check(extent_x() > ks->extent + 0.2, "...the base got wider while the mouse is down");
        at_check(undo_depth() == ks->undo, "...and no undo step exists yet");
        const Json onDisk = Json::parse(read_file(projectDir_ + "/assets/at-knobs/kit.model.json"), nullptr, false);
        at_check(!onDisk.is_discarded() && onDisk.contains("knobs") && onDisk["knobs"].contains("width") &&
                     onDisk["knobs"]["width"].value("default", 0.0) == 2.0,
                 "...the file still says the old default");
    });
    step(4, [this, ks] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{ks->start.x + 12.0f, ks->start.y}); });
    wait_until(settled);
    step(3, [this, ks, extent_x, file_json, doc] {
        const Json f = file_json(doc);
        const double written =
            f.contains("knobs") && f["knobs"].contains("width") ? f["knobs"]["width"].value("default", 0.0) : 0.0;
        at_check(written > 2.2 && written <= 5.0, "letting go wrote the knob's default in the document");
        at_check(std::fabs(extent_x() - written) < 1e-3, "...and the view shows exactly that width");
        at_check(undo_depth() == ks->undo + 1, "...as one undo step");
    });
    step(2, [this] { undo(); });
    wait_until(settled);
    step(3, [this, ks, extent_x] {
        at_check(std::fabs(extent_x() - ks->extent) < 1e-3 && undo_depth() == ks->undo, "Undo brought the width back");
    });
    step(2, [this] { redo(); });
    wait_until(settled);
    step(3, [this, ks, extent_x] {
        at_check(extent_x() > ks->extent + 0.2 && undo_depth() == ks->undo + 1, "Redo made it wider again");
    });
    step(2, [this] { undo(); });
    wait_until(settled);

    // ---- a node picked: its bound parameter shows the knob, and Unbind makes it a plain value
    click_widget("mod:node:0");
    wait_until(
        [this, settled] { return modeler_.selected == "/nodes/0" && at_visible("mod:unbind:size/0") && settled(); });
    step(3, [this, ks] {
        at_check(at_visible("mod:param:position") && !at_visible("mod:param:size"),
                 "the box's bound size is not a slider: it shows the knob that drives it");
        at_check(at_visible("mod:knobs:header"), "...and the Knobs section is a folded header above the tree");
        ks->undo = undo_depth();
        ks->extent = 2.0;
    });
    snap("editor_model_bound.png");
    click_widget("mod:unbind:size/0");
    wait_until(settled);
    step(3, [this, ks, extent_x, file_json, doc] {
        const Json f = file_json(doc);
        const Json size =
            f.contains("nodes") && f["nodes"].is_array() && !f["nodes"].empty() && f["nodes"][0].contains("size")
                ? f["nodes"][0]["size"]
                : Json();
        at_check(size.is_array() && size.size() == 3 && size[0].is_number(),
                 "Unbind wrote the knob's value into the size as a plain number");
        at_check(std::fabs(extent_x() - 2.0) < 1e-3, "...and the model did not change");
        at_check(undo_depth() == ks->undo + 1, "...as one undo step");
        at_check(!at_visible("mod:unbind:size/0") && at_visible("mod:param:size"), "...the size is a slider again");
    });
    step(2, [this] { undo(); });
    wait_until([this, settled] { return at_visible("mod:unbind:size/0") && settled(); });
    step(3, [this, ks] { at_check(undo_depth() == ks->undo, "Undo bound it to the knob again"); });

    // ---- a knob added with the form, refused while a node uses it, removed when nothing does
    step(2, [this, ks] {
        ks->undo = undo_depth();
        modeler_.selected.clear();
        modeler_.knobNewOpen = true;
        modeler_.knobNewName = "height";
        modeler_.knobNewDoc = "Height of the base in metres.";
        modeler_.knobNewType = 0;
        modeler_.knobNewDefault = 0.5;
        modeler_.knobNewRange = false;
    });
    wait_until([this] { return at_visible("mod:knob:new:add") && at_visible("mod:knob:width"); });
    click_widget("mod:knob:new:add");
    wait_until([this, settled] { return at_visible("mod:knob:height") && settled(); });
    step(3, [this, ks] {
        at_check(modeler_.model->knobs() && modeler_.model->knobs()->size() == 2,
                 "Add knob put a second knob in the document");
        at_check(undo_depth() == ks->undo + 1, "...as one undo step");
    });
    click_widget("mod:knob:remove:height");
    wait_until([this, settled] { return !at_visible("mod:knob:height") && settled(); });
    step(3, [this, ks] {
        at_check(modeler_.model->knobs() && modeler_.model->knobs()->size() == 1 && undo_depth() == ks->undo + 2,
                 "Remove took the unused knob out again as one undo step");
    });
    click_widget("mod:knob:remove:width");
    step(6, [this, ks] {
        at_check(modeler_.model->knobs() && modeler_.model->knobs()->size() == 1 && undo_depth() == ks->undo + 2,
                 "Remove on a knob a node still uses changed nothing");
    });
    step(2, [this] { modeler_.knobNewOpen = false; });

    // ---- Variants: three variants drawn in a child factoria, then the sheet
    step(2, [this, ks] {
        ks->undo = undo_depth();
        modeler_.variantsOpen = true;
        modeler_.variantsCount = 3;
        modeler_.variantsSeed = 7;
        modeler_.variantsVary.clear();
        modeler_.variantsOverwrite = true;
        modeler_.variantsMessage.clear();
    });
    wait_until([this] { return at_visible("mod:variants:run") && at_visible("mod:variants:count"); });
    snap("editor_model_variants.png");
    click_widget("mod:variants:run");
    wait_until([this] { return modeler_.variantsStage == 0 && !modeler_.variantsMessage.empty(); }, 2);
    step(3, [this, ks, dir] {
        at_check(undo_depth() == ks->undo, "Make variants is not an edit of the open document: no undo step");
        if (ks->exe) {
            at_check(!modeler_.variantsBad, "model.variants and review.sheet ran: " + modeler_.variantsMessage);
            for (int i = 1; i <= 3; ++i)
                at_check(stdfs::exists(projectDir_ + "/" + dir + "/kit.v" + std::to_string(i) + ".model.json"),
                         "...variant " + std::to_string(i) + " is a document of its own");
            at_check(review_.show && !review_.sheetId.empty(), "...and the sheet opened in the Review window");
        } else {
            at_check(modeler_.variantsBad && !modeler_.variantsMessage.empty(),
                     "with no factoria executable the form says so: " + modeler_.variantsMessage);
            atLog_.push_back(
                "NOTE M6: no factoria next to the editor and no FA_FACTORIA_EXE: the variants run was checked "
                "for its error message only");
        }
    });

    const bool exeHere = !factoria_executable().empty();  // the comparison's child runs only with a factoria executable
    // ---- Compare with reference: a reference drawn from the model itself, the numbers and the picture, then a missing picture
    // (the command's teaching message). The command runs in a child factoria like the variants; without one the message is checked.
    step(2, [this, ks, dir, doc] {
        ks->undo = undo_depth();
        // The Variants run opened the sheet in the Review window, which sits over the Model panel and takes the clicks meant
        // for the Compare form (with no factoria executable no sheet opens, which is why it passed there).
        review_.show = false;
        const ModelerBuildPtr b = modeler_.model ? modeler_.model->build() : nullptr;
        at_check(b != nullptr, "the kit has a mesh to draw a reference from");
        if (!b) return;
        ModelViewItem item;
        item.mesh = &b->data;
        const std::vector<ModelViewItem> items = {item};
        const ModelViewFrame frame = frame_model_items(items);
        ModelViewOptions vo;
        vo.width = vo.height = 256;
        vo.yawDeg = 0;
        vo.pitchDeg = 0;
        vo.orthographic = true;
        vo.center = frame.center;
        vo.radius = frame.radius;
        const SilhouetteMask mask = model_silhouette(items, vo);
        Image ref;
        ref.width = mask.width;
        ref.height = mask.height;
        ref.rgba.assign(std::size_t(mask.width) * std::size_t(mask.height) * 4,
                        0);  // transparent: the shape is the alpha
        for (std::size_t i = 0; i < mask.inside.size(); ++i)
            if (mask.inside[i]) {
                ref.rgba[i * 4 + 0] = 220;
                ref.rgba[i * 4 + 1] = 200;
                ref.rgba[i * 4 + 2] = 160;
                ref.rgba[i * 4 + 3] = 255;
            }
        const std::vector<std::uint8_t> png = encode_png(ref);
        write_file(projectDir_ + "/" + dir + "/ref.png", std::string(png.begin(), png.end()));
        modeler_.compareOpen = true;
        ModelerUi::CompareChoice& choice = modeler_.compareChoice[doc];
        choice.image = dir + "/ref.png";
        choice.view = 0;
        modeler_.compareCount = 0;
    });
    wait_until([this] { return at_visible("mod:compare:run") && at_visible("mod:compare:image"); });
    snap("editor_model_compare_form.png");
    click_widget("mod:compare:run");
    step(1, [this] {
        atWaitCount_ = 0;
        atWaitWhat_ = "model.compare_reference to finish in its child factoria";
        atWaitUntil_ = [this] { return modeler_.compareCount > 0 && !modeler_.compareRunning; };
    });
    step(4, [this, ks] {
        const Json& r = modeler_.compareResult;
        at_check(modeler_.compareCount == 1 && !modeler_.compareRunning, "Compare ran once and finished");
        at_check(undo_depth() == ks->undo, "Compare is not an edit of the open document: no undo step");
        if (ks->exe) {
            at_check(!modeler_.compareBad && modeler_.compareMessage.empty(),
                     "model.compare_reference ran: " + modeler_.compareMessage);
            at_check(r.is_object() && r.value("complete", false), "...and measured both silhouettes");
            const double overlap =
                r.contains("silhouette") && r["silhouette"].is_object() ? r["silhouette"].value("overlap", 0.0) : 0.0;
            at_check(overlap > 0.9, "...a reference drawn from the model overlaps it: " + std::to_string(overlap));
            at_check(r.contains("contour") && r["contour"].is_object() && r["contour"].contains("meanDistance"),
                     "...with outline distances");
            at_check(r.contains("regions") && r["regions"].is_array() && r["regions"].size() == 4,
                     "...and its four bands");
            at_check(modeler_.comparePic.view != 0, "...and the difference picture is a texture");
            // The table's rows are built from these numbers (at_visible of a row does not tell: a clipped row keeps its last rect).
            at_check(r.contains("silhouette") && r["silhouette"].is_object() && r["silhouette"].contains("modelOnly") &&
                         r["silhouette"].contains("referenceOnly") && r.contains("contour") &&
                         r["contour"].is_object() && r["contour"].contains("maxDistance"),
                     "...and the numbers of every row of the table are in the result");
            std::error_code ec;
            std::size_t left = 0;
            for (const auto& e : stdfs::directory_iterator(projectDir_ + "/.factoria/screenshots", ec))
                if (e.path().filename().string().find("_compare.png") != std::string::npos) ++left;
            at_check(left == 0, "...and the temporary picture the child wrote is gone");
        } else {
            at_check(modeler_.compareBad && !modeler_.compareMessage.empty(),
                     "with no factoria executable the section says so: " + modeler_.compareMessage);
            atLog_.push_back(
                "NOTE M6: no factoria next to the editor and no FA_FACTORIA_EXE: the comparison was checked "
                "for its error message only");
        }
    });
    snap("editor_model_compare.png");
    if (exeHere) {
        // The model changes on disk after the comparison: the result stays, with a warning that it is for an older model.
        step(2, [this, file_json, doc] {
            Json f = file_json(doc);
            f["doc"] = "A base whose width is a knob (edited after the comparison).";
            write_file(projectDir_ + "/" + doc, f.dump(2));
        });
        wait_until([this] { return at_visible("mod:compare:stale"); });
        step(2, [this] {
            at_check(modeler_.compareResult.is_object() && !modeler_.compareResult.empty(),
                     "an edit of the model after a comparison keeps the numbers, and warns that they are for the older "
                     "model");
        });
        // Cancel: the run is stopped while the child works, nothing is shown, and the next run is free to start.
        step(2, [this, doc, dir] {
            modeler_.compareChoice[doc].image = dir + "/ref.png";
            modeler_.compareCount = 0;
        });
        wait_until([this] { return at_visible("mod:compare:run"); });
        click_widget("mod:compare:run");
        wait_until([this] { return at_visible("mod:compare:cancel") || modeler_.compareCount > 0; });
        // The same call the Cancel button makes; a child that already finished is fine (the check below accepts it).
        step(1, [this] {
            if (modeler_.compareRunning) modelerCompareJob_.cancel();
        });
        step(1, [this] {
            atWaitCount_ = 0;
            atWaitWhat_ = "the cancelled model.compare_reference to be reaped";
            atWaitUntil_ = [this] { return modeler_.compareCount > 0 && !modeler_.compareRunning; };
        });
        step(3, [this] {
            const bool cancelled = modeler_.compareMessage.rfind("Cancelled", 0) == 0;
            if (cancelled) {
                at_check(!modeler_.compareBad, "Cancel stops the comparison and says so: " + modeler_.compareMessage);
                at_check(!modeler_.compareResult.is_object() || modeler_.compareResult.empty(),
                         "...with no numbers beside it");
            } else {
                atLog_.push_back(
                    "NOTE M6: the comparison finished before Cancel took effect; the cancel was not exercised");
            }
        });
        // A reference with no shape: the command measures nothing and says why (complete false), never numbers.
        step(2, [this, doc, dir] {
            Image blank;
            blank.width = blank.height = 64;
            blank.rgba.assign(std::size_t(64) * 64 * 4, 0);  // every pixel transparent
            const std::vector<std::uint8_t> png = encode_png(blank);
            write_file(projectDir_ + "/" + dir + "/blank.png", std::string(png.begin(), png.end()));
            modeler_.compareChoice[doc].image = dir + "/blank.png";
            modeler_.compareCount = 0;
        });
        wait_until([this] { return at_visible("mod:compare:run"); });
        click_widget("mod:compare:run");
        step(1, [this] {
            atWaitCount_ = 0;
            atWaitWhat_ = "model.compare_reference to measure a reference with no shape";
            atWaitUntil_ = [this] { return modeler_.compareCount > 0 && !modeler_.compareRunning; };
        });
        step(3, [this] {
            const Json& r = modeler_.compareResult;
            at_check(r.is_object() && !r.value("complete", true),
                     "a reference with no shape is complete:false: " + modeler_.compareMessage);
            at_check(r.is_object() && r.value("reason", std::string()).find("transparent") != std::string::npos,
                     "...with the reason (every pixel is transparent)");
            at_check(at_visible("mod:compare:incomplete") && !at_visible("mod:compare:overlap"),
                     "...the section says it is not measured and shows no numbers");
        });
    }
    step(2, [this, doc, dir] {
        modeler_.compareChoice[doc].image = dir + "/missing.png";
        modeler_.compareCount = 0;
    });
    wait_until([this] { return at_visible("mod:compare:run"); });
    click_widget("mod:compare:run");
    step(1, [this] {
        atWaitCount_ = 0;
        atWaitWhat_ = "model.compare_reference to refuse a missing picture";
        atWaitUntil_ = [this] { return modeler_.compareCount > 0 && !modeler_.compareRunning; };
    });
    step(3, [this, ks] {
        if (!ks->exe) return;  // the message of the missing executable was checked above
        at_check(modeler_.compareBad && modeler_.compareMessage.find("missing.png") != std::string::npos &&
                     modeler_.compareMessage.find("does not exist") != std::string::npos,
                 "a picture that is not there is refused with the command's message: " + modeler_.compareMessage);
        at_check(!modeler_.compareResult.is_object() || modeler_.compareResult.empty(),
                 "...and the numbers of the earlier run are not shown beside it");
    });

    // ---- New tree: the dice rolls the editor's own chain, Create runs tree.create in a child factoria and the document it made opens in the
    // panel with its knobs as sliders; the run is no undo step. Without a factoria executable the row's message says so.
    step(2, [this, ks, drop_tree_files] {
        drop_tree_files();
        ks->undo = undo_depth();
        ks->trees = modeler_.treeCount;
        ks->dice = modeler_.treeRng;
        review_.show = false;
        modeler_.treeMessage.clear();
        const std::vector<std::string>& presets = modeler_tree_presets();
        modeler_.treePreset = int(std::find(presets.begin(), presets.end(), "conifer") - presets.begin());
        modeler_.treeSeed = 7;
        modeler_.treeHeight = 0;
        modeler_.treeImpostor = false;
    });
    wait_until(
        [this] { return at_visible("mod:tree:dice") && at_visible("mod:tree:create") && at_visible("mod:tree:seed"); });
    snap("editor_model_new_tree.png");
    click_widget("mod:tree:dice");
    step(3, [this, ks] {
        at_check(modeler_.treeSeed == int(modeler_dice_seed(ks->dice)) && modeler_.treeSeed >= 0 &&
                     modeler_.treeSeed <= 9999,
                 "the dice rolled the next seed of the editor's own chain: " + std::to_string(modeler_.treeSeed));
        at_check(undo_depth() == ks->undo, "...and is no undo step");
    });
    click_widget("mod:tree:create");
    step(1, [this, ks] {
        atWaitCount_ = 0;
        atWaitWhat_ = "tree.create to finish in its child factoria";
        atWaitUntil_ = [this, ks] { return modeler_.treeCount > ks->trees && !modeler_.treeRunning; };
    });
    wait_until([this, settled] { return !modeler_.treeBad ? settled() : true; });
    step(4, [this, ks] {
        at_check(modeler_.treeCount == ks->trees + 1 && !modeler_.treeRunning, "Create ran once and finished");
        at_check(undo_depth() == ks->undo, "Create is not an edit of the open document: no undo step");
        if (ks->exe) {
            const std::string made = "assets/models/conifer.model.json";
            at_check(!modeler_.treeBad, "tree.create ran: " + modeler_.treeMessage);
            at_check(stdfs::exists(projectDir_ + "/" + made) &&
                         stdfs::exists(projectDir_ + "/assets/models/conifer.glb"),
                     "...the document and its baked .glb exist");
            at_check(modeler_.model && modeler_.model->is_open() && modeler_.model->path() == made &&
                         modeler_.model->valid(),
                     "...and the document opened in the panel");
            const std::vector<ModelKnob>* knobs = modeler_.model ? modeler_.model->knobs() : nullptr;
            bool seedKnob = false;
            if (knobs)
                for (const ModelKnob& k : *knobs) seedKnob = seedKnob || k.name == "seed";
            at_check(seedKnob && at_visible("mod:knob:seed"), "...with its seed knob as a slider");
        } else {
            at_check(modeler_.treeBad && !modeler_.treeMessage.empty(),
                     "with no factoria executable the row says so: " + modeler_.treeMessage);
            atLog_.push_back("NOTE M6: no factoria next to the editor and no FA_FACTORIA_EXE: New tree was checked for "
                             "its error message only");
        }
    });

    // ---- New tree, three more runs of the cheap grass preset (a wait of 60 s each, whatever the machine): Cancel stops a run and says
    // so, a run whose project changed opens and says nothing, and a run that ends with the panel closed leaves the open document
    // alone and only tells the user where the new one is. Each needs the child factoria: without it the row refuses to start.
    auto start_grass = [this, ks, &step](const std::string& what) {
        step(2, [this, ks] {
            if (!ks->exe) return;
            ks->trees = modeler_.treeCount;
            ks->raced = false;
            ks->openDoc = modeler_.model && modeler_.model->is_open() ? modeler_.model->path() : std::string();
            modeler_.treeMessage.clear();
            modeler_.treeBad = false;
            const std::vector<std::string>& presets = modeler_tree_presets();
            modeler_.treePreset = int(std::find(presets.begin(), presets.end(), "grass") - presets.begin());
            modeler_.treeSeed = 3;
        });
        // The call the Create button makes (the click itself is checked by the conifer run above): the grass document the
        // panel may have opened can push the row below the window, where a click would land nowhere.
        step(1, [this, ks] {
            if (ks->exe) modeler_start_tree();
        });
        step(1, [this, ks, what] {
            atWaitCount_ = 0;
            atWaitWhat_ = "tree.create (" + what + ") to start in its child factoria";
            atWaitUntil_ = [this, ks] { return !ks->exe || modeler_.treeRunning || modeler_.treeCount > ks->trees; };
        });
    };
    auto finish_run = [this, ks, &step](const std::string& what) {
        step(1, [this, ks, what] {
            atWaitCount_ = 0;
            atWaitWhat_ = "tree.create (" + what + ") to finish in its child factoria";
            atWaitUntil_ = [this, ks] { return !ks->exe || (modeler_.treeCount > ks->trees && !modeler_.treeRunning); };
        });
    };

    // Cancel while it grows.
    start_grass("Cancel");
    click_if("mod:tree:cancel", [this, ks] { return ks->exe && modeler_.treeRunning; });
    finish_run("Cancel");
    step(4, [this, ks] {
        if (!ks->exe) return;
        at_check(modeler_.treeCount == ks->trees + 1 && !modeler_.treeRunning, "a cancelled run ends and counts once");
        if (modeler_.treeMessage.rfind("Cancelled", 0) == 0) {
            at_check(!modeler_.treeBad, "Cancel is not an error");
            at_check(modeler_.model && modeler_.model->is_open() && modeler_.model->path() == ks->openDoc,
                     "...and the document that was open stays open");
        } else {
            // A finished run opens its new document, as it should: only a cancelled one leaves the old one open.
            atLog_.push_back(
                "NOTE M6: tree.create (grass) finished before the click on Cancel: the cancelled message and the "
                "document left open were not checked");
        }
    });

    // The project changes while it grows: the result is dropped without a word and no document opens.
    start_grass("project change");
    step(2, [this, ks] {
        if (!ks->exe) return;
        ks->raced = !modeler_.treeRunning;
        modeler_.treeProject = "/not/this/project";
    });
    finish_run("project change");
    step(4, [this, ks] {
        if (!ks->exe) return;
        if (ks->raced) {
            atLog_.push_back("NOTE M6: tree.create (grass) finished before the project was changed: not checked");
            return;
        }
        at_check(modeler_.treeCount == ks->trees + 1, "the run of the other project ended");
        at_check(modeler_.model && modeler_.model->is_open() && modeler_.model->path() == ks->openDoc,
                 "a result of another project opens no document");
        at_check(modeler_.treeMessage.empty() && !modeler_.treeBad, "...and says nothing: " + modeler_.treeMessage);
    });

    // The panel is closed while it grows: no focus theft, a message says where the document is.
    start_grass("panel closed");
    step(2, [this, ks] {
        if (!ks->exe) return;
        ks->raced = !modeler_.treeRunning;
        showModeler_ = false;
    });
    finish_run("panel closed");
    step(4, [this, ks] {
        if (!ks->exe) return;
        if (ks->raced) {
            atLog_.push_back("NOTE M6: tree.create (grass) finished before the panel was closed: not checked");
            return;
        }
        at_check(!modeler_.treeBad && modeler_.treeMessage.rfind("Made ", 0) == 0 &&
                     modeler_.treeMessage.find("grass") != std::string::npos,
                 "the run says what it made: " + modeler_.treeMessage);
        at_check(!showModeler_, "...without opening the panel again");
        at_check(modeler_.model && modeler_.model->is_open() && modeler_.model->path() == ks->openDoc,
                 "...and without replacing the document that was open");
    });

    // ---- paint mode (docs/editor/EDITOR_MODELING.md, "Painting on a model"): a drag on the view is one model.paint.stroke and
    // one undo step, Escape drops the stroke in progress, Undo and Redo take the files back and forth.
    struct Paint {
        std::size_t undo = 0;
        std::string layer, added;  // the pictures of the two layers, as files
        Vec2 centre{};
        bool figure = false;
    };
    auto pt = std::make_shared<Paint>();
    const std::string crate = dir + "/crate.model.json";
    const std::string layer = dir + "/crate.paint.png";
    auto paint_ready = [this] {
        return modeler_.paint && modeler_.paint->ready() && modeler_.model &&
               modeler_.paint->session()->path() == modeler_.model->path() && modeler_.picture.view != 0 &&
               !modeler_.paint->pending();
    };
    step(2, [this, pt, crate] {
        write_file(projectDir_ + "/" + crate, R"({
  "format": "factoria.model/1",
  "nodes": [{"op": "rounded_box", "id": "body", "size": [1, 1, 1], "radius": 0.08, "part": "body"}],
  "uv": {"method": "unwrap"},
  "texturing": {"size": 256}
}
)");
        pt->figure = modeler_.figure;
        modeler_.figure = false;  // the model alone is framed: the middle of the view is on it
        showModeler_ = true;
        open_model_document(crate);
    });
    wait_until([this, settled] { return at_visible("mod:paint") && settled(); });
    click_widget("mod:paint");
    wait_until(paint_ready);
    step(3, [this, pt] {
        at_check(modeler_.painting && at_visible("mod:paint:radius") && at_visible("mod:paint:view"),
                 "Paint turns the right column into the brush and shows the channel in view");
        pt->undo = undo_depth();
        pt->centre = at_widget("mod:view");
    });
    step(2, [this, pt] {
        modeler_.paint->settings.radius = 0.12f;
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, pt->centre);
    });
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, pt->centre); });
    step(3, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{pt->centre.x + 40.0f, pt->centre.y}); });
    step(1, [this, pt, layer] {
        at_check(modeler_.paint->stroking() && modeler_.paint->point_count() > 1, "a left drag paints a stroke");
        at_check(undo_depth() == pt->undo && !stdfs::exists(projectDir_ + "/" + layer),
                 "...that writes nothing while the button is down");
    });
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{pt->centre.x + 40.0f, pt->centre.y}); });
    wait_until(paint_ready, 2);
    step(3, [this, pt, layer] {
        pt->layer = read_file(projectDir_ + "/" + layer);
        at_check(!pt->layer.empty(), "letting go wrote the layer of the stroke");
        at_check(undo_depth() == pt->undo + 1, "...as one undo step");
    });
    snap("editor_model_paint.png");
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, pt->centre); });
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{pt->centre.x, pt->centre.y + 30.0f}); });
    step(2, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
    step(2, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    step(3, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{pt->centre.x, pt->centre.y + 30.0f}); });
    step(3, [this, pt, layer] {
        at_check(!modeler_.paint->stroking() && !modeler_.paint->pending(), "Escape drops the stroke in progress");
        at_check(undo_depth() == pt->undo + 1 && read_file(projectDir_ + "/" + layer) == pt->layer,
                 "...and nothing was written");
    });
    step(2, [this] { undo(); });
    step(3, [this, pt, layer] {
        at_check(undo_depth() == pt->undo && !stdfs::exists(projectDir_ + "/" + layer),
                 "Undo takes away what the stroke wrote");
    });
    step(2, [this] { redo(); });
    step(3, [this, pt, layer] {
        at_check(undo_depth() == pt->undo + 1 && read_file(projectDir_ + "/" + layer) == pt->layer,
                 "Redo writes it again, byte for byte");
    });
    wait_until(paint_ready, 2);
    // a layer added in the panel is the one the next stroke paints, and not the one that was on top before
    step(2, [this] { modeler_.paintNewLayer = "scratches"; });
    click_widget("mod:paint:add_layer");
    wait_until(paint_ready, 2);
    const std::string scratches = dir + "/crate.layer_scratches.png";
    step(3, [this, pt, scratches] {
        pt->added = read_file(projectDir_ + "/" + scratches);
        at_check(!pt->added.empty() && modeler_.paint->settings.layer == "scratches" &&
                     modeler_.paint->session()->layers().size() == 2,
                 "Add layer adds the layer and picks it");
    });
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, pt->centre); });
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, pt->centre); });
    step(3, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{pt->centre.x, pt->centre.y + 30.0f}); });
    step(2, [this, pt] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{pt->centre.x, pt->centre.y + 30.0f}); });
    wait_until(paint_ready, 2);
    step(3, [this, pt, layer, scratches] {
        at_check(read_file(projectDir_ + "/" + scratches) != pt->added &&
                     read_file(projectDir_ + "/" + layer) == pt->layer,
                 "...and the next stroke goes there, not to the layer below");
    });
    click_widget("mod:paint");
    step(3, [this, pt] {
        at_check(!modeler_.painting && at_visible("mod:reset_view"), "Paint again leaves paint mode");
        modeler_.figure = pt->figure;
    });

    // ---- paint in the scene viewport (View > Model paint; docs/editor/EDITOR_MODELING.md, "Painting in the scene"): the same
    // brush on the selected entity, whose transform and neighbours it respects
    struct ScenePaint {
        std::string scene, before;
        std::size_t undo = 0;
        bool tabs = false;
    };
    auto sp = std::make_shared<ScenePaint>();
    auto on_screen = [this](Vec3 world) {
        Renderer* r = engine_->renderer();
        const Vec2 d = r->world_to_screen(world);
        return Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                    vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
    };
    auto scene_ready = [this, crate] {
        return scenePaint_.doc == crate && scenePaint_.ready && scene_paint_active() && modeler_.paint->ready() &&
               modeler_.paint->session()->path() == crate && !modeler_.paint->pending();
    };
    step(2, [this, sp, dir, project_file] {
        showModeler_ = false;
        sp->scene = read_file(project_file(scenePath_));
        write_file(project_file(scenePath_),
                   R"({"format": "factoria.scene/1", "entities": [
  {"id": "sp_camera", "components": {"Transform": {"position": [0, 0, 4]},
      "Camera": {"projection": "perspective", "fov": 45, "primary": true}}},
  {"id": "sp_sun", "components": {"Transform": {"rotation": [-40, 30, 0]}, "Light": {"intensity": 1}}},
  {"id": "sp_box", "components": {"Transform": {"scale": [2, 1, 1]}, "MeshRenderer": {"mesh": ")" +
                       dir + R"(/crate.glb"}}},
  {"id": "sp_block", "components": {"Transform": {"position": [3, 0, 2], "scale": [0.3, 0.3, 0.3]},
      "MeshRenderer": {"mesh": "cube"}}}
]})");
        reload_scene_from_disk();
        select_id("sp_box");
        showScenePaint_ = true;
        pendingFocus_ = "Model paint";
        dirty_ = false;
    });
    step(4, [this] { pendingFocus_ = "Model paint"; });
    step(3, [this] {
        ImGuiWindow* w = ImGui::FindWindowByName("Model paint");
        at_check(w != nullptr, "View > Model paint opens its window");
        if (!w || w->DockId != 0 || w->DockNode != nullptr) return;
        const bool over = w->Pos.x < vpImageMin_.x + vpImageSize_.x && w->Pos.x + w->Size.x > vpImageMin_.x &&
                          w->Pos.y < vpImageMin_.y + vpImageSize_.y && w->Pos.y + w->Size.y > vpImageMin_.y;
        if (!over) return;
        ImGui::SetWindowPos(w, ImVec2(8, 28));
        ImGui::SetWindowSize(w, ImVec2(std::max(120.0f, std::min(340.0f, vpImageMin_.x - 16.0f)), 520));
    });
    wait_until(scene_ready, 4);
    step(2, [this, on_screen] {
        at_check(at_visible("scenepaint:target") && at_visible("mod:paint:radius"),
                 "the window names the model and shows the brush");
        modeler_.paint->settings.radius = 0.12f;
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, on_screen({0.6f, 0.1f, 0.5f}));
    });
    step(3, [this] {
        const std::optional<PaintHit>& hit = modeler_.paintHit;
        at_check(vpHovered_ && hit && std::abs(hit->point.x - 0.3f) < 0.02f && std::abs(hit->point.y - 0.1f) < 0.02f &&
                     std::abs(hit->point.z - 0.5f) < 0.02f,
                 "the brush finds the point of the model under the mouse, on an entity stretched twice as wide");
    });
    step(2, [this, sp, project_file, dir, on_screen] {
        sp->before = read_file(project_file(dir + "/crate.layer_scratches.png"));
        sp->undo = undo_depth();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, on_screen({0.6f, 0.1f, 0.5f}));
    });
    step(3, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, on_screen({-0.6f, 0.2f, 0.5f})); });
    step(1, [this] {
        at_check(modeler_.paint->stroking() && modeler_.paint->point_count() > 1,
                 "a left drag in the viewport paints a stroke");
    });
    snap("editor_scene_paint.png");
    step(2, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, on_screen({-0.6f, 0.2f, 0.5f})); });
    wait_until(scene_ready, 4);
    step(3, [this, sp, project_file, dir] {
        at_check(read_file(project_file(dir + "/crate.layer_scratches.png")) != sp->before,
                 "letting go wrote the layer of the stroke");
        at_check(undo_depth() == sp->undo + 1 && selected() == world().find_by_id("sp_box"),
                 "...as one undo step, with the entity still selected");
    });
    snap("editor_scene_paint_done.png");
    step(2, [this] { undo(); });
    step(3, [this, sp, project_file, dir] {
        at_check(read_file(project_file(dir + "/crate.layer_scratches.png")) == sp->before && !showModeler_,
                 "Undo takes the paint back without opening the Model panel");
    });
    step(2, [this] { redo(); });
    wait_until(scene_ready, 4);
    // another entity selected while the button is down: the stroke is dropped, nothing is written
    step(2, [this, sp, project_file, dir, on_screen] {
        sp->before = read_file(project_file(dir + "/crate.layer_scratches.png"));
        sp->undo = undo_depth();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, on_screen({0.5f, -0.2f, 0.5f}));
    });
    step(3, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, on_screen({-0.5f, -0.2f, 0.5f})); });
    step(3, [this] { select_id("sp_block"); });
    step(3, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, on_screen({-0.5f, -0.2f, 0.5f})); });
    step(4, [this, sp, project_file, dir] {
        at_check(!modeler_.paint->stroking() && undo_depth() == sp->undo &&
                     read_file(project_file(dir + "/crate.layer_scratches.png")) == sp->before,
                 "selecting another entity mid-drag drops the stroke");
        select_id("sp_box");
    });
    wait_until(scene_ready, 4);
    // something in front: no brush there, and the click selects it
    step(15, [this] {
        const CommandResult c = engine_->commands().call(
            "scene.set_component",
            Json::parse(R"({"id": "sp_block", "component": "Transform", "fields": {"position": [0, 0, 2]}})"));
        at_check(c.ok, "the block moves in front of the model: " + c.error.dump());
    });
    step(3, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, on_screen({0, 0, 2.15f})); });
    step(3, [this] {
        at_check(!modeler_.paintHit && !scenePaint_.behind.empty(), "no brush on the model behind another entity");
    });
    step(2, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, on_screen({0, 0, 2.15f})); });
    step(3, [this, on_screen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, on_screen({0, 0, 2.15f})); });
    step(3, [this, sp] {
        at_check(selected() == world().find_by_id("sp_block") && !modeler_.paint->stroking(),
                 "a click on it selects it and paints nothing");
        select_id("sp_box");
    });
    // behind the Inspector's tab the gizmos have the mouse again
    step(3, [this, sp] {
        const ImGuiWindow* paint = ImGui::FindWindowByName("Model paint");
        const ImGuiWindow* inspector = ImGui::FindWindowByName("Inspector");
        sp->tabs = paint && inspector && paint->DockId != 0 && paint->DockId == inspector->DockId;
        if (sp->tabs) pendingFocus_ = "Inspector";
    });
    step(4, [this, sp] {
        if (!sp->tabs) return;
        at_check(!scene_paint_active(), "the brush is off behind another tab");
        pendingFocus_ = "Model paint";
    });
    step(4, [this] { at_check(scene_paint_active(), "...and on again with its window in front"); });
    step(3, [this] { play(); });
    step(3, [this] { at_check(!scene_paint_active(), "the brush is off while the game runs"); });
    step(3, [this] { stop(); });
    step(4, [this] { modeler_.painting = true; });
    step(4, [this] {
        at_check(!showScenePaint_, "turning Paint on in the Model panel closes the window: one brush");
        modeler_.painting = false;
    });
    step(4, [this, sp, project_file] {
        at_check(!modeler_.paint->session(), "a closed window lets go of the model");
        write_file(project_file(scenePath_), sp->scene);
        reload_scene_from_disk();
        dirty_ = false;
    });

    // ---- clean up
    step(2, [this, dir, drop_tree_files] {
        modeler_cancel_compare();
        modeler_.compareOpen = false;
        modeler_.compareChoice.clear();
        modeler_cancel_variants();
        modeler_cancel_tree();
        review_.show = false;
        reset_review_state();  // the Review reader may hold the previews open (Windows cannot delete them then)
        modeler_.variantsOpen = false;
        showModeler_ = false;
        modeler_close_document();
        std::error_code ec;
        stdfs::remove_all(projectDir_ + "/" + dir, ec);
        drop_tree_files();  // what New tree made, by exact name
        project_files_changed();
    });
}

}  // namespace fa::editor
