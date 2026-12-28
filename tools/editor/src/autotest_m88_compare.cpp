// Autotest section M8: the Model panel's view modes and its "Before and after" view (docs/editor/EDITOR_ANIMATION.md, "Before and after").
// Each section is an Editor::at_section_<id>(AtScript&) that adds its steps to the script, called by at_build_tools_script in the order of
// the full run (autotest_sections.h).
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

namespace stdfs = std::filesystem;

}  // namespace

void Editor::at_section_M8(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // A model and its first LOD (model.generate_lods) are shown in the Model panel's "Before and after" view by its "Compare with LOD 1"
    // (real clicks). Both panes are drawn from one camera in the mode the Model panel had; switching the mode and orbiting over the AFTER pane
    // change BOTH pictures, and the two stay made for the same revision of the one view. Every wait is a condition, not a frame count.
    struct Ms {
        std::uint64_t renders = 0, hash[2] = {0, 0}, rev = 0;
        float yaw = 0;
        Vec2 start{};
    };
    auto ms = std::make_shared<Ms>();
    const std::string dir = "assets/at-compare";
    const std::string doc = dir + "/tree.model.json";
    auto wait_until = [this, &step](std::function<bool()> cond) {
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
    auto panel_ready = [this] {
        const ModelerModel* m = modeler_.model.get();
        return m && m->is_open() && m->valid() && !m->busy() && m->build_is_fresh() && modeler_.hasPicture &&
               !modeler_drawing() && !m->has_live();
    };
    // Both panes show the latest state of the one view.
    auto panes_current = [this] {
        const ModelerCompare* c = modeler_.pair.get();
        const ModelerUi& u = modeler_;
        return c && c->ready() && u.paneRenders[0] > 0 && u.paneRenders[1] > 0 && !modeler_drawing() &&
               u.paneRevision[0] == c->revision() && u.paneRevision[1] == c->revision();
    };
    auto pane_centre = [this](int i) {
        const Rect& r = modeler_.paneRect[i];
        return Vec2{(r.x + r.w * 0.5f) / dpi_, (r.y + r.h * 0.5f) / dpi_};
    };

    // ---- a model with a LOD: model.create, then model.generate_lods writes tree.lod1.glb next to the baked tree.glb
    step(2, [this, doc, dir] {
        std::error_code ec;
        stdfs::remove_all(projectDir_ + "/" + dir, ec);  // a leftover of an earlier run
        modeler_.pickBefore.clear();
        modeler_.pickAfter.clear();
        Json a = Json::parse(R"({"bake":false,"nodes":[
            {"op":"sphere","id":"ball","radius":1,"part":"ball"},
            {"op":"cylinder","id":"post","radius":0.3,"height":1.5,"position":[0,-1.5,0],"part":"post"}]})");
        a["path"] = doc;
        const CommandResult made = engine_->commands().call("model.create", a);
        after_command("model.create", a, made);
        at_check(made.ok, "model.create worked: " + (made.ok ? std::string() : command_error_text(made.error)));
        const Json lodArgs = Json::object({{"model", doc}, {"levels", 1}});
        const CommandResult lods = engine_->commands().call("model.generate_lods", lodArgs);
        after_command("model.generate_lods", lodArgs, lods);
        at_check(lods.ok, "model.generate_lods worked: " + (lods.ok ? std::string() : command_error_text(lods.error)));
        at_check(stdfs::exists(projectDir_ + "/assets/at-compare/tree.lod1.glb"), "...and wrote tree.lod1.glb");
        project_files_changed();
        showModeler_ = true;
        modeler_.showPair = false;
        open_model_document(doc);
    });
    wait_until([this, panel_ready] {
        return at_visible("mod:mode:normals") && at_visible("mod:compare_lod") && panel_ready();
    });

    // ---- the Model panel's view modes: the picture is made again for the new mode and not for anything else
    step(3, [this, ms] {
        at_check(modeler_.model->view_mode() == ModelViewMode::Shaded, "the Model panel starts in the shaded view");
        at_check(at_visible("mod:mode:shaded") && at_visible("mod:mode:uvDensity") && at_visible("mod:mode:overdraw") &&
                     at_visible("mod:compare_glb"),
                 "...with the four mode radios and the two Compare buttons drawn");
        ms->renders = modeler_.renderCount;
    });
    click_widget("mod:mode:normals");
    wait_until([this, ms] { return modeler_.renderCount > ms->renders; });
    step(3, [this, ms] {
        at_check(modeler_.model->view_mode() == ModelViewMode::Normals, "picking Normals set the model's view mode");
        at_check(modeler_.renderCount == ms->renders + 1, "...and the picture was made once more, for the new mode");
        ms->renders = modeler_.renderCount;
    });
    step(8, [this, ms] {
        at_check(modeler_.renderCount == ms->renders, "a view that did not change is not drawn again");
    });

    // ---- Compare with LOD 1 opens the view on the document and its LOD, in the mode the panel had
    click_widget("mod:compare_lod");
    wait_until([this, panes_current] {
        return modeler_.showPair && modeler_.pair && modeler_.pair->ready() && panes_current() &&
               at_visible("cmp:mode:overdraw");
    });
    step(3, [this, ms, doc] {
        const ModelerCompare& c = *modeler_.pair;
        at_check(c.before_path() == doc && c.after_path() == "assets/at-compare/tree.lod1.glb",
                 "Compare with LOD 1 loaded the document and its first level");
        at_check(c.mode() == ModelViewMode::Normals, "...in the view mode the Model panel had");
        at_check(modeler_.paneRenders[0] >= 1 && modeler_.paneRenders[1] >= 1, "...and both panes drew their picture");
        at_check(modeler_.paneHash[0] != modeler_.paneHash[1], "...the LOD's picture differs from the original's");
        const Json& n = c.numbers();
        const bool fewer = n.is_object() && n.contains("differences") &&
                           n["differences"].contains("trianglesRemoved") &&
                           n["differences"]["trianglesRemoved"].get<long long>() > 0;
        at_check(fewer, "...and the numbers say the LOD has fewer triangles");
        at_check(at_visible("cmp:view0") && at_visible("cmp:view1") && at_visible("cmp:mode:shaded"),
                 "...the two panes and the mode radios are drawn");
        ms->hash[0] = modeler_.paneHash[0];
        ms->hash[1] = modeler_.paneHash[1];
        ms->rev = c.revision();
    });
    snap("editor_model_compare.png");

    // ---- a mode picked in that view changes BOTH pictures
    click_widget("cmp:mode:overdraw");
    wait_until([this, ms, panes_current] {
        return modeler_.pair && modeler_.pair->mode() == ModelViewMode::Overdraw &&
               modeler_.pair->revision() != ms->rev && panes_current();
    });
    step(3, [this, ms] {
        const ModelerCompare& c = *modeler_.pair;
        at_check(modeler_.paneHash[0] != ms->hash[0], "Overdraw changed the before picture");
        at_check(modeler_.paneHash[1] != ms->hash[1], "...and the after picture");
        at_check(modeler_.paneRevision[0] == modeler_.paneRevision[1] && modeler_.paneRevision[0] == c.revision(),
                 "...both made for the same state of the one view");
        at_check(modeler_.model->view_mode() == ModelViewMode::Normals,
                 "...and the Model panel's own mode is not touched");
        ms->hash[0] = modeler_.paneHash[0];
        ms->hash[1] = modeler_.paneHash[1];
        ms->rev = c.revision();
        ms->yaw = c.yaw();
    });

    // ---- dragging over the AFTER picture orbits the one camera: the BEFORE picture moves too
    step(2, [this, pane_centre] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, pane_centre(1)); });
    step(2, [this, pane_centre, ms] {
        ms->start = pane_centre(1);
        inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, ms->start);
    });
    step(2, [this, ms] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{ms->start.x + 6.0f, ms->start.y}); });
    step(2, [this, ms] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{ms->start.x + 24.0f, ms->start.y + 6.0f}); });
    step(2, [this, ms] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{ms->start.x + 24.0f, ms->start.y + 6.0f}); });
    wait_until(
        [this, ms, panes_current] { return modeler_.pair && modeler_.pair->revision() != ms->rev && panes_current(); });
    step(3, [this, ms] {
        const ModelerCompare& c = *modeler_.pair;
        at_check(std::fabs(c.yaw() - ms->yaw) > 1.0f, "dragging over the after picture turned the camera");
        at_check(modeler_.paneHash[1] != ms->hash[1], "...the after picture changed");
        at_check(modeler_.paneHash[0] != ms->hash[0], "...and so did the before picture, from the same camera");
        at_check(modeler_.paneRevision[0] == modeler_.paneRevision[1], "...both made for the same state of the view");
        at_check(c.mode() == ModelViewMode::Overdraw, "...in the same mode");
    });
    snap("editor_model_compare_orbit.png");

    // ---- clean up
    step(2, [this, dir] {
        modeler_.showPair = false;
        if (modeler_.pair) modeler_.pair->close();
        showModeler_ = false;
        modeler_close_document();
        std::error_code ec;
        stdfs::remove_all(projectDir_ + "/" + dir, ec);
        project_files_changed();
    });
}

}  // namespace fa::editor
