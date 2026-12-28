// Autotest section G2: the Post-processing section of the Inspector (postfx_panel.cpp). It opens it from the menu (which
// selects the level), reads the stack it shows, toggles the A/B switch (the renderer's bypass, no data change), applies
// two looks with their buttons (one undo step each, through postprocess.apply_preset), edits a field through the
// section's own path (postprocess.set), undoes every one of them, and folds the section with the A/B switch still on
// (the picture must get its stack back).
#include <cmath>
#include <memory>
#include <utility>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/render/renderer.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/postprocess.h"
#include "postfx_custom.h"

namespace fa::editor {

using namespace at_support;

namespace {

// The camera the panel shows without a choice: the renderer's main camera, whatever the scene calls it.
Entity main_camera(World& w) {
    const std::vector<Entity> cams = rendering_cameras(w);
    return cams.empty() ? kNullEntity : cams.front();
}

// The effect `name` in the resolved stack the panel shows; nullptr when the panel has no report.
const Json* shown_effect(const Json& report, const std::string& name) {
    if (!report.is_object() || !report.contains("resolved")) return nullptr;
    for (const Json& e : report["resolved"]["effects"])
        if (e.value("name", std::string()) == name) return &e;
    return nullptr;
}

// The panel disables the switch of an effect when render.supports lists it and says it is not supported (no GPU feature
// for it here), whatever the reason: the same condition as the panel's.
bool switch_blocked(const Json& support, const std::string& effect) {
    if (!support.is_object() || !support.contains("features")) return false;
    for (const Json& f : support["features"])
        if (f.value("name", std::string()) == effect) return !f.value("supported", false);
    return false;
}

}  // namespace

void Editor::at_section_G2(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto depth0 = std::make_shared<std::size_t>(0);
    auto hadPost = std::make_shared<bool>(false);
    step(2, [this, depth0, hadPost] {
        const Entity cam = main_camera(world());
        *hadPost = !cam.is_null() && world().get<PostProcess>(cam) != nullptr;
        *depth0 = undo_depth();
    });
    open_panel_by_name("Post-processing");
    step(4, [this] {
        at_check(level_selected() && postFx_.sectionOpen && at_visible("postfx:section"),
                 "Panels > Post-processing selects the level and opens its Post-processing section");
        pendingFocus_ = "Inspector";
    });
    step(4, [this] {
        const Json& r = postFx_.report;
        at_check(r.is_object() && r.value("id", std::string()) == world().id_of(main_camera(world())),
                 "the panel shows the stack of the main camera (the id the answer names)");
        const Json* first = shown_effect(r, "ssao");
        const Json* last = shown_effect(r, "colorFilter");
        at_check(first && last && r["resolved"]["effects"].size() == std::size_t(kPostEffectCount),
                 "the panel lists every effect, from ssao to colorFilter, in the order they run");
        at_check(postFx_.support.is_object() && postFx_.support.contains("features"),
                 "...with what the renderer draws of each (render.supports)");
        const bool blocked = switch_blocked(postFx_.support, "ssao");
        at_check(at_visible("postfx:on:ssao") && at_enabled("postfx:on:ssao") == !blocked,
                 "an effect the renderer does not draw has a disabled switch, one it draws an enabled one");
        at_check(at_enabled("postfx:on:bloom") == !switch_blocked(postFx_.support, "bloom"),
                 "...and the switch of bloom follows what the renderer says of bloom");
        at_check(at_visible("postfx:preset:cinematic") && at_visible("postfx:preset:neutral"),
                 "the look buttons are listed (cinematic, neutral...)");
        pendingFocus_ = "Inspector";
    });

    // Still: nothing the section watches changes, so it asks for no frame.
    auto seen = std::make_shared<std::pair<std::size_t, std::uint64_t>>();
    step(30, [this, seen] { *seen = {postFx_.shown, postFx_.readAt}; });
    step(60, [this, seen] {
        at_check(postFx_.shown == seen->first && postFx_.readAt == seen->second,
                 "with the section open and nothing changing, it finds nothing to build again");
    });

    // A/B: the renderer stops drawing the stack, nothing in the scene changes, no undo step.
    click("postfx:ab");
    step(3, [this, depth0] {
        at_check(postFx_.compare && engine_->renderer() && engine_->renderer()->post_bypass(),
                 "the A/B switch turns the renderer's post-processing off");
        at_check(undo_depth() == *depth0, "...and writes no data: no undo step");
        pendingFocus_ = "Inspector";
    });
    click("postfx:ab");
    step(3, [this] {
        at_check(!postFx_.compare && engine_->renderer() && !engine_->renderer()->post_bypass(),
                 "a second click gives the picture its stack back");
        pendingFocus_ = "Inspector";
    });

    // A look: one button, one undo step; neutral clears it again.
    click("postfx:preset:cinematic");
    step(4, [this, depth0] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(postFx_.error.empty(), "the cinematic look applied without an error: " + postFx_.error);
        at_check(p && p->bloomEnabled && p->tonemapEnabled && p->vignetteEnabled,
                 "the cinematic look switched bloom, tonemap and vignette on in the camera's own PostProcess");
        at_check(undo_depth() == *depth0 + 1, "...as one undo step");
        const Json* bloom = shown_effect(postFx_.report, "bloom");
        at_check(bloom && bloom->value("enabled", false), "the panel now lists bloom as running");
        pendingFocus_ = "Inspector";
    });
    snap("editor_postfx.png");
    click("postfx:preset:neutral");
    step(4, [this, depth0] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(p && !p->bloomEnabled && !p->tonemapEnabled && !p->vignetteEnabled,
                 "the neutral look switches every effect off again");
        at_check(undo_depth() == *depth0 + 2, "...as a second undo step");
        // The panel's field path: postprocess.set through edit_command.
        at_check(postfx_edit(Json::object({{"bloomEnabled", true}, {"bloomIntensity", 0.9}})),
                 "an edit from the panel (postprocess.set) is accepted: " + postFx_.error);
    });
    step(3, [this, depth0] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(p && p->bloomEnabled && std::fabs(p->bloomIntensity - 0.9f) < 0.001f,
                 "...and writes the fields it was given");
        at_check(undo_depth() == *depth0 + 3, "...as one undo step");
        undo();
        undo();
        undo();
    });
    step(3, [this, depth0, hadPost] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(undo_depth() == *depth0, "three undos take the three steps back");
        at_check((p != nullptr) == *hadPost && (!p || (!p->bloomEnabled && !p->tonemapEnabled)),
                 "...and the camera is as it was before the panel: no stack");
        pendingFocus_ = "Inspector";
    });

    // Custom passes (post materials): add through the panel's edit path, open the section, reorder and remove with its
    // buttons, undo every one. The materials need not exist: the panel lists the entry and says it is skipped.
    step(3, [this, depth0] {
        // The second one sits at a place between the screen effects (display-referred): the command takes it.
        const Json two = custom_pass_set(custom_pass_add(custom_pass_add(Json::array(), "materials/one.material.json"),
                                                         "materials/two.material.json"),
                                         1, "position", "after:vignette");
        at_check(postfx_edit(Json::object({{"customPasses", two}})),
                 "adding two custom passes from the panel (postprocess.set) is accepted: " + postFx_.error);
        at_check(undo_depth() == *depth0 + 1, "...as one undo step");
        pendingFocus_ = "Inspector";
    });
    click("postfx:custom");
    step(4, [this] {
        at_check(at_visible("postfx:custom:down:0") && at_visible("postfx:custom:remove:1"),
                 "the Custom passes section lists both passes with their buttons");
        at_check(!at_enabled("postfx:custom:up:0") && at_enabled("postfx:custom:down:0"),
                 "...the first one cannot move up, and can move down");
        pendingFocus_ = "Inspector";
    });
    click("postfx:custom:down:0");
    step(4, [this, depth0] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(p && p->customPasses.is_array() && p->customPasses.size() == 2 &&
                     p->customPasses[0].value("material", std::string()) == "materials/two.material.json",
                 "Down swaps the two passes");
        at_check(p && p->customPasses.is_array() && !p->customPasses.empty() &&
                     p->customPasses[0].value("position", std::string()) == "after:vignette",
                 "...and the position \"after:vignette\" (between the screen effects) went with its pass");
        at_check(undo_depth() == *depth0 + 2, "...as one undo step");
        pendingFocus_ = "Inspector";
    });
    click("postfx:custom:remove:0");
    step(4, [this, depth0] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(p && p->customPasses.size() == 1 &&
                     p->customPasses[0].value("material", std::string()) == "materials/one.material.json",
                 "Remove takes the first pass out of the list");
        at_check(undo_depth() == *depth0 + 3, "...as one undo step");
        undo();
        undo();
        undo();
    });
    step(3, [this, depth0, hadPost] {
        const Entity cam = main_camera(world());
        const PostProcess* p = cam.is_null() ? nullptr : world().get<PostProcess>(cam);
        at_check(undo_depth() == *depth0, "three undos take the custom passes back");
        at_check((p != nullptr) == *hadPost && (!p || p->customPasses.empty()), "...and the camera has none again");
        pendingFocus_ = "Inspector";
    });

    // Folding the section with A/B on gives the picture its stack back.
    click("postfx:ab");
    step(3, [this] {
        at_check(engine_->renderer() && engine_->renderer()->post_bypass(), "A/B on again before the section folds");
    });
    click("postfx:section");
    step(3, [this] {
        at_check(engine_->renderer() && !engine_->renderer()->post_bypass() && !postFx_.compare,
                 "folding the section turns the renderer's post-processing back on");
    });
}

}  // namespace fa::editor
