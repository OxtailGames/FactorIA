// Autotest section D4: the Inspector's Dress-up section (docs/editor/EDITOR_DRESSUP.md). Editor::at_section_D4(AtScript&) adds its steps to the
// script, called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "fa/runtime/internal/engine_impl.h"
#include "sokol_app.h"
#include "tool_sections.h"

namespace fa::editor {

using namespace at_support;
namespace stdfs = std::filesystem;

namespace {

// A kit of 16x4 pictures (four frames of 4x4): a required body, tops (a shirt with ramps, a vest without), hair and a helmet that hides it.
const char* const kDressKit = R"JSON({"format":"factoria.kit/1","mode":"frames","sheet":"assets/dress/body.png",
  "slots":[{"id":"body","order":0,"required":true,"default":"body_a"},{"id":"top","order":2},{"id":"hair","order":3},
           {"id":"hat","order":4}],
  "items":[
    {"id":"body_a","slot":"body","sheet":"assets/dress/body.png"},
    {"id":"shirt","slot":"top","sheet":"assets/dress/shirt.png",
     "ramps":{"red":["#200000","#a02020","#ff8080"],"blue":["#000020","#2020a0","#8080ff"]}},
    {"id":"vest","slot":"top","sheet":"assets/dress/vest.png"},
    {"id":"hair_short","slot":"hair","sheet":"assets/dress/hair.png",
     "ramps":{"brown":["#2b1a10","#a8743a"],"black":["#050505","#3a3a3a"]}},
    {"id":"helmet","slot":"hat","sheet":"assets/dress/helmet.png","hides":["hair"]}]})JSON";

const char* const kDressNames[] = {"body", "shirt", "vest", "hair", "helmet"};

}  // namespace

void Editor::at_section_D4(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ D4. Dress-up
    // A project with a small kit and a dressed entity: the section lists the kit's slots and the pieces of the chosen one, a click
    // on a piece is one undo step on the component (undone), a covered slot says "hidden by", Random writes a seed and a character
    // (undone), Bake writes a sprite sheet and is one `$kit` undo step (undo deletes the file, redo writes it again), a bake of a
    // character that changed meanwhile is taken back, an entity without a CharacterAppearance gets one from "Dress this entity"
    // (undone), a prefab is baked and undone (both of its files go), a kit that does not load shows its error, and the section
    // leaves with its entity. The closing step puts the project back as it was (assets.json, assets/dress, the scene).
    struct Ds {
        std::size_t undo = 0;
        Json items;
        bool hadManifest = false;
        std::string manifest;  // assets.json before the section wrote its own
    };
    auto d = std::make_shared<Ds>();
    const std::string baked = "assets/autotest_dressed.png";
    const std::string bakedPrefab =
        "assets/autotest_dressed_pf.prefab.json";  // writes assets/autotest_dressed_pf.png next to it
    const std::string bakedPrefabSheet = "assets/autotest_dressed_pf.png";
    auto click_widget = [this, &step](const std::string& name, int button = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button); });
        step(4, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button); });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // No asset load is going on: the editor's engine has no background load (scene or asset preload) left. A cheap guard: a Bake
    // starts none, so what keeps the undo of a Bake off the files it just wrote is that the undo runs in a step of its own.
    auto loads_idle = [this]() {
        if (!engine_) return true;
        const auto& loader = engine_->runtime_impl().loader;
        return !loader || !loader->active();
    };
    // The component of the entity, copied (null kit = none).
    auto component = [this]() -> CharacterAppearance {
        const Entity e = world().find_by_id("dresshero");
        const CharacterAppearance* c =
            e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
        return c ? *c : CharacterAppearance{};
    };

    // ---- the project: the art, the kit, the manifest and the dressed entity
    step(2, [this, d, project_file] {
        stop();
        select_id("");
        d->hadManifest = stdfs::exists(project_file("assets.json"));
        d->manifest = d->hadManifest ? read_file(project_file("assets.json")) : std::string();
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        Json assets = Json::object();
        for (const char* name : kDressNames) {
            Image img;
            img.width = 16;
            img.height = 4;
            img.rgba.assign(std::size_t(16) * 4 * 4, 0);
            for (int i = 0; i < 4; ++i) {  // an opaque pixel in the first frame of each picture: the body fills it
                std::uint8_t* px = &img.rgba[std::size_t(i) * 4 * 4];
                px[0] = std::uint8_t(60 + 40 * i);
                px[1] = 120;
                px[2] = 200;
                px[3] = 255;
            }
            const std::string rel = std::string("assets/dress/") + name + ".png";
            at_check(save_png(img, project_file(rel)).ok(), "the picture " + rel + " was written");
            assets[rel] =
                Json::object({{"sheet", Json::parse(R"({"columns":4,"rows":1,"frameWidth":4,"frameHeight":4,"frames":4,
                "clips":[{"name":"idle","firstFrame":0,"lastFrame":1,"fps":6,"loop":true},
                         {"name":"walk","firstFrame":2,"lastFrame":3,"fps":10,"loop":true}]})")}});
        }
        write_file(project_file("assets/dress/hero.kit.json"), kDressKit);
        write_file(project_file("assets.json"),
                   Json::object({{"format", "factoria.assets/1"}, {"assets", assets}}).dump(2));
        std::string err;
        const CommandResult r = edit_command(
            "at:dresshero", "scene.spawn",
            Json::object(
                {{"id", "dresshero"},
                 {"name", "Dress Hero"},
                 {"components",
                  Json::object({{"Transform", Json::object({{"position", Json::array({300, 250, 0})}})},
                                {"Sprite", Json::object({{"texture", "assets/dress/body.png"}})},
                                {"SpriteAnimator", Json::object()},
                                {"CharacterAppearance", Json::object({{"kit", "assets/dress/hero.kit.json"},
                                                                      {"items", Json::object({{"body", "body_a"},
                                                                                              {"top", "shirt"},
                                                                                              {"hair", "hair_short"}})},
                                                                      {"ramps", Json::object({{"top", "red"}})}})}})}}),
            &err);
        at_check(r.ok, "a dressed entity was spawned: " + err);
        // and one that wears nothing yet: "Dress this entity" gives it a CharacterAppearance
        const CommandResult bare = edit_command(
            "at:dressnaked", "scene.spawn",
            Json::object(
                {{"id", "dressnaked"},
                 {"name", "Dress Naked"},
                 {"components", Json::object({{"Transform", Json::object({{"position", Json::array({400, 250, 0})}})},
                                              {"Sprite", Json::object({{"texture", "assets/dress/body.png"}})},
                                              {"SpriteAnimator", Json::object()}})}}),
            &err);
        at_check(bare.ok, "an entity with no CharacterAppearance was spawned: " + err);
        project_files_changed();
        dressup_ = DressupUi{};
        select_id("dresshero");
        open_tool_section("dressup");
        d->undo = undo_depth();
    });
    wait_until([this] { return at_visible("dress:slot:top") && dressup_.viewValid && dressup_.view.ok; });
    step(3, [this, component] {
        const DressupView& v = dressup_.view;
        at_check(v.slots.size() == 4 && v.slots[0].id == "body" && v.slots[3].id == "hat",
                 "the section lists the kit's four slots in order (" + std::to_string(v.slots.size()) + ")");
        at_check(v.slots[0].required && !v.slots[0].canBeNone, "the required body slot has no \"none\"");
        at_check(v.slots[1].item == "shirt" && v.slots[1].ramp == "red",
                 "the top row shows the shirt and its red ramp");
        at_check(v.problems.empty(), "the character has no problem");
        at_check(at_visible("dress:slot:hair") && at_visible("dress:random") && at_visible("dress:bake"),
                 "the slot rows, Random and Bake are declared");
        at_check(component().kit == "assets/dress/hero.kit.json", "the entity carries the CharacterAppearance");
    });

    // ---- an item: one undo step on the component, undone
    click_widget("dress:slot:top");
    wait_until([this] { return at_visible("dress:item:top:vest") && at_visible("dress:ramp:top:red"); });
    // The shirt's picture is read on a thread.
    wait_until([this] { return toolSections_->dressup.pictures.busy() == false; });
    step(4, [] {});  // the frames that draw them
    snap("editor_dressup_section");
    click_widget("dress:item:top:vest");
    step(4, [this, d, component] {
        const CharacterAppearance c = component();
        at_check(c.items.value("top", std::string()) == "vest",
                 "choosing the vest writes it to the component: " + c.items.dump());
        at_check(!c.ramps.contains("top"), "...the shirt's ramp goes with the shirt: " + c.ramps.dump());
        at_check(c.items.value("hair", std::string()) == "hair_short", "...the other slots keep their item");
        at_check(undo_depth() == d->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, d, component] {
        const CharacterAppearance c = component();
        at_check(c.items.value("top", std::string()) == "shirt" && c.ramps.value("top", std::string()) == "red" &&
                     undo_depth() == d->undo,
                 "Undo puts the shirt and its ramp back: " + c.items.dump() + " " + c.ramps.dump());
    });

    // ---- a helmet covers the hair: the hair row says so
    click_widget("dress:slot:hat");
    wait_until([this] { return at_visible("dress:item:hat:helmet"); });
    click_widget("dress:item:hat:helmet");
    wait_until(
        [this] { return dressup_.viewValid && dressup_.view.slots.size() == 4 && dressup_.view.slots[2].hidden; });
    step(3, [this, d, component] {
        const DressupSlot& hair = dressup_.view.slots[2];
        at_check(hair.hiddenBy == "hat" && hair.hiddenNote == "hidden by hat",
                 "with the helmet on, the hair row says \"hidden by hat\" (" + hair.hiddenNote + ")");
        at_check(component().items.value("hair", std::string()) == "hair_short", "...and still holds its item");
        // the hair's ramp is a problem only when set: none is set, so the character stays clean
        at_check(dressup_.view.problems.empty(), "...with no problem");
        undo();
        at_check(undo_depth() == d->undo, "Undo takes the helmet off");
    });

    // ---- Random: a seed and a character, one undo step, undone
    click_widget("dress:random");
    step(4, [this, d, component] {
        const CharacterAppearance c = component();
        at_check(dressup_.randoms == 1, "Random ran once");
        at_check(c.seed == 1, "...with the next seed (" + std::to_string(c.seed) + ")");
        at_check(dressup_.kit && c.items == dressup_random_fields(*dressup_.kit, 1)["items"],
                 "...and the character kit_random makes from it: " + c.items.dump());
        at_check(undo_depth() == d->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, d, component] {
        const CharacterAppearance c = component();
        at_check(c.seed == 0 && c.items.value("top", std::string()) == "shirt" && undo_depth() == d->undo,
                 "Undo puts the character back");
    });

    // ---- an entity with no CharacterAppearance: "Dress this entity" adds one (one undo step, undone); the message is the entity's
    step(2, [this] {
        dressup_.message = "left over from the entity before";
        select_id("dressnaked");
        open_tool_section("dressup");  // it wears nothing: the section is asked for, as Panels > Dress-up does
    });
    wait_until([this] { return at_visible("dress:add") && at_visible("dress:newkit"); });
    step(3, [this] {
        at_check(dressup_.message.empty(), "selecting another entity drops the message of the one before");
        at_check(!at_enabled("dress:add"), "Dress this entity waits for a kit file");
        dressup_.newKit = "assets/dress/hero.kit.json";
        shell_->ui().invalidate();
    });
    wait_until([this] { return at_enabled("dress:add"); });
    click_widget("dress:add");
    step(4, [this, d] {
        const Entity e = world().find_by_id("dressnaked");
        const CharacterAppearance* c =
            e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
        at_check(c && c->kit == "assets/dress/hero.kit.json",
                 "Dress this entity adds the CharacterAppearance with the kit");
        at_check(undo_depth() == d->undo + 1, "...as one undo step");
        at_check(dressup_.message.find("dressnaked") != std::string::npos && !dressup_.messageBad,
                 "...and says so: " + dressup_.message);
        undo();
    });
    step(3, [this, d] {
        const Entity e = world().find_by_id("dressnaked");
        at_check(!e.is_null() && !static_cast<const World&>(world()).get<CharacterAppearance>(e) &&
                     undo_depth() == d->undo,
                 "Undo takes the CharacterAppearance off again");
        select_id("dresshero");
    });
    wait_until([this] { return at_visible("dress:bake") && dressup_.viewValid && dressup_.view.ok; });

    // ---- Bake a sheet: the file appears, one `$kit` undo step; undo deletes it, redo writes it again
    step(2, [this, baked] {
        dressup_.bakeAs = 0;
        dressup_.bakeOut = baked;
        dressup_.bakeOutEdited = true;
        dressup_.bakeOverwrite = false;
        shell_->ui().invalidate();
    });
    click_widget("dress:bake");
    wait_until([this] { return dressup_.bakes == 1 && !dressup_baking(); });  // the bake runs on a thread
    step(2, [this, d, baked, project_file] {
        at_check(dressup_.bakes == 1, "Bake ran: " + dressup_.message);
        at_check(stdfs::exists(project_file(baked)), "...the sheet was written");
        at_check(undo_depth() == d->undo + 1 && undo_.back().is_special("$kit"), "...as one $kit undo step");
    });
    wait_until(loads_idle);  // the new picture is not being read any more: Windows would refuse to delete it
    step(2, [this] { undo(); });
    step(4, [this, d, baked, project_file] {
        at_check(!stdfs::exists(project_file(baked)), "Undo deletes the baked sheet");
        at_check(undo_depth() == d->undo, "...and the step is gone from the undo stack");
        redo();
    });
    wait_until(loads_idle);
    step(2, [this, baked, project_file] {
        at_check(stdfs::exists(project_file(baked)), "Redo writes the sheet again");
        undo();
    });
    step(3, [this, baked, project_file] {
        at_check(!stdfs::exists(project_file(baked)), "the last Undo leaves the project as it was");
    });

    // ---- the character changes while it is baked: what the bake wrote is taken back, and it gives no undo step
    step(2, [this, component] {
        dressup_.bakeAs = 0;
        std::string err;
        // In one step, so the change comes before the bake's answer is looked at.
        at_check(dressup_bake_start("dresshero", &err), "a second bake started: " + err);
        at_check(dressup_set_fields("dresshero", "seed", Json{{"seed", component().seed + 1}}, false),
                 "the character changes meanwhile");
    });
    wait_until([this] { return !dressup_baking(); });
    step(3, [this, d, baked, project_file] {
        at_check(!stdfs::exists(project_file(baked)), "the dropped bake leaves no sheet: " + dressup_.message);
        at_check(dressup_.bakes == 1 && undo_depth() == d->undo + 1, "...and only the change is an undo step");
        undo();
    });

    // ---- Bake a prefab: the prefab and the sheet next to it appear, one `$kit` undo step; undo deletes both
    step(2, [this, bakedPrefab] {
        dressup_.bakeAs = 1;
        dressup_.bakeOut = bakedPrefab;
        dressup_.bakeOutEdited = true;
        dressup_.bakeOverwrite = false;
        shell_->ui().invalidate();
    });
    click_widget("dress:bake");
    wait_until([this] { return dressup_.bakes == 2 && !dressup_baking(); });
    step(2, [this, d, bakedPrefab, bakedPrefabSheet, project_file] {
        at_check(dressup_.bakes == 2, "Bake as a prefab ran: " + dressup_.message);
        at_check(stdfs::exists(project_file(bakedPrefab)) && stdfs::exists(project_file(bakedPrefabSheet)),
                 "...the prefab and the sheet next to it were written");
        at_check(undo_depth() == d->undo + 1 && undo_.back().is_special("$kit"), "...as one $kit undo step");
    });
    wait_until(loads_idle);
    step(2, [this] { undo(); });
    step(4, [this, d, bakedPrefab, bakedPrefabSheet, project_file] {
        at_check(!stdfs::exists(project_file(bakedPrefab)) && !stdfs::exists(project_file(bakedPrefabSheet)),
                 "Undo deletes the prefab and its sheet");
        at_check(undo_depth() == d->undo, "...and the step is gone from the undo stack");
    });

    // ---- a kit that does not load: the section says why
    step(2, [this, project_file] {
        write_file(project_file("assets/dress/hero.kit.json"), "{ not json");
        dressup_.viewValid = false;
        shell_->ui().invalidate();
    });
    wait_until([this] { return dressup_.viewValid && !dressup_.view.ok; });
    step(3, [this, project_file] {
        at_check(!dressup_.view.error.empty() && !dressup_.view.hint.empty(),
                 "a kit that does not parse shows its error and a hint: " + dressup_.view.error);
        at_check(!at_visible("dress:random") && !at_visible("dress:bake"),
                 "...and no slot list or Bake button is drawn");
        write_file(project_file("assets/dress/hero.kit.json"), kDressKit);
        dressup_.viewValid = false;
        shell_->ui().invalidate();
    });

    // ---- with nothing selected there is no section
    step(3, [this] {
        dressup_ = DressupUi{};
        select_id("");
    });
    step(3, [this] { at_check(!at_visible("dress:section"), "the section leaves with its entity"); });
    // ---- clean up: the pictures, the kit and the manifest of the section are gone, and so are its entities
    step(2, [this, d, project_file, baked, bakedPrefab, bakedPrefabSheet] {
        std::error_code ec;
        for (const std::string& rel : {baked, bakedPrefab, bakedPrefabSheet})
            stdfs::remove(stdfs::path(project_file(rel)), ec);
        stdfs::remove_all(stdfs::path(project_file("assets/dress")), ec);
        if (d->hadManifest)
            write_file(project_file("assets.json"), d->manifest);
        else
            stdfs::remove(stdfs::path(project_file("assets.json")), ec);
        reload_scene_from_disk();  // the fixture scene again: no dresshero, no dressnaked, an empty undo stack
        project_files_changed();
        dirty_ = false;
    });
    step(3, [this, project_file] {
        at_check(world().find_by_id("dresshero").is_null() && world().find_by_id("dressnaked").is_null() && !dirty_,
                 "the section's entities are gone and the scene is clean");
        at_check(!stdfs::exists(stdfs::path(project_file("assets/dress"))), "the section's folder is gone");
    });
}

}  // namespace fa::editor
