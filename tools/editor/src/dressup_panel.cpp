// Dress-up window (View > Dress-up): dresses the selected entity's CharacterAppearance from its kit (docs/editor/EDITOR_DRESSUP.md).
// One row per slot of the kit with the item it wears and its colour ramp, a covered slot greyed out with "hidden by <slot>", the
// problems kit_resolve reports, Random (a new seed each press) and Bake (kit.compose: one sprite sheet, or a prefab). The rules and
// the arguments of the commands are in dressup_model.h; this file only draws them. The preview is the viewport itself: the engine
// dresses the entity in the edit view, so a change shows at once. Items have no thumbnails: a picture of each would need a texture
// per item and the sheet's grid, and the viewport already shows the result.
#include <algorithm>
#include <cstdio>

#include "editor_internal.h"

namespace fa::editor {

namespace {

const ImVec4 kBad(1, 0.45f, 0.4f, 1);

constexpr std::uint64_t kViewRefreshFrames = 30;  // the kit file is looked at again about twice a second

bool ends_with_kit(const std::string& path) {
    constexpr const char* kSuffix = ".kit.json";
    const std::size_t n = std::char_traits<char>::length(kSuffix);
    return path.size() > n && path.compare(path.size() - n, n, kSuffix) == 0;
}

// A tooltip for the widget just drawn that also shows while it is disabled (SetItemTooltip does not): a disabled button is where the
// reason it is disabled belongs.
void tooltip_even_when_disabled(const char* text) {
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
        ImGui::SetTooltip("%s", text);
}

}  // namespace

DressupCaller Editor::dressup_caller() {
    return [this](const std::string& name, const Json& args) {
        return engine_ ? engine_->commands().call(name, args) : CommandResult{};
    };
}

// The view of `c` (the selected entity's component): made again when the entity or the component changed, and every few frames so a
// kit file edited on disk shows its new slots.
void Editor::dressup_refresh(const std::string& id, const CharacterAppearance& c) {
    DressupUi& d = dressup_;
    const std::string key =
        id + "\n" + c.kit + "\n" + c.items.dump() + "\n" + c.ramps.dump() + "\n" + std::to_string(c.seed);
    if (d.viewValid && key == d.viewKey && uiFrame_ - d.viewFrame < kViewRefreshFrames) return;
    Result<std::shared_ptr<const KitDoc>> kit = Error{"", ""};
    if (!c.kit.empty()) kit = load_kit(c.kit);
    d.view = dressup_view(c, kit);
    d.kit = kit.ok() ? kit.value() : nullptr;
    d.viewKey = key;
    d.viewFrame = uiFrame_;
    d.viewValid = true;
    if (d.entity != id) {  // another entity: what the last action said was about the one before
        d.message.clear();
        d.messageBad = false;
    }
    d.entity = id;
}

bool Editor::dressup_set_fields(const std::string& what, const Json& fields) {
    DressupUi& d = dressup_;
    d.message.clear();
    d.messageBad = false;
    if (!engine_ || selected_id().empty()) return false;
    std::string error;
    const CommandResult r = edit_command(
        "dressup:" + what + ":" + std::to_string(uiFrame_), "scene.set_component",
        Json::object({{"id", selected_id()}, {"component", "CharacterAppearance"}, {"fields", fields}}), &error);
    d.viewValid = false;  // look at the component again
    if (!r.ok) {
        d.message = (error.empty() ? command_error_text(r.error) : error);
        d.messageBad = true;
    }
    return r.ok;
}

bool Editor::dressup_bake_now(std::string* error) {
    DressupUi& d = dressup_;
    d.message.clear();
    d.messageBad = false;
    auto fail = [&](const std::string& m) {
        d.message = m;
        d.messageBad = true;
        if (error) *error = m;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    if (play_ != PlayState::Edit) return fail("Stop the game first: Bake writes a project file.");
    const Entity e = selected();
    const CharacterAppearance* c =
        e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
    if (!c) return fail("Select an entity with a CharacterAppearance.");
    const CharacterAppearance cur = *c;
    dressup_refresh(selected_id(), cur);
    if (!d.view.ok || !d.kit) return fail("The kit does not load: " + d.view.error + " " + d.view.hint);
    const DressupBakeAs as = d.bakeAs == 1 ? DressupBakeAs::Prefab : DressupBakeAs::Sheet;
    const Result<Json> args = dressup_bake_args(*d.kit, cur, cur.kit, as, d.bakeOut, d.bakeOverwrite);
    if (!args.ok()) return fail(args.error().message + " " + args.error().hint);
    const DressupBake b = dressup_bake(dressup_caller(), args.value());
    if (!b.ok) return fail(b.error);
    after_command("kit.compose", args.value(), b.raw);
    if (b.undo.is_object() && b.undo.contains("command") && b.undo.contains("args")) {
        undo_.push_back(Json::object({{"$kit", b.undo}}));
        redo_.clear();
        lastEditKey_.clear();
        lastEditKind_ = UndoEntry::Kind::Special;
    }
    project_files_changed();
    ++d.bakes;
    d.message = b.note + (d.bakeOverwrite ? " Undo puts the previous file back, or deletes the new one."
                                          : " Undo deletes the file again.");
    notify(d.message, 0);
    return true;
}

// An undo or redo step of a Bake: `$kit` holds {command, args}, the call that takes the written file back (kit.restore) or writes it again.
void Editor::kit_apply_undo(const Json& entry, bool forward) {
    const Json& step = entry["$kit"];
    const std::string command = step.value("command", std::string());
    const Json args = step.contains("args") ? step["args"] : Json::object();
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") + " the bake: " + command_error_text(r.error), 2);
        return;
    }
    after_command(command, args, r);
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].is_object())
        (forward ? undo_ : redo_).push_back(Json::object({{"$kit", r.result["undo"]}}));
    project_files_changed();
}

void Editor::draw_dressup_panel() {
    first_floating_window(ImVec2(100, 60), ImVec2(560, 600));
    if (!ImGui::Begin("Dress-up", &showDressup_)) {
        ImGui::End();
        return;
    }
    DressupUi& d = dressup_;
    if (!engine_) {
        ImGui::TextDisabled("Open a project first.");
        ImGui::End();
        return;
    }
    const bool editing = play_ == PlayState::Edit;
    const Entity e = selected();
    const std::string id = selected_id();
    if (d.entity !=
        id) {  // also for an entity without a CharacterAppearance (dressup_refresh only sees the dressed ones)
        d.message.clear();
        d.messageBad = false;
        d.entity = id;
    }
    const CharacterAppearance* found =
        e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
    if (e.is_null()) {
        ImGui::TextWrapped("Select an entity: its CharacterAppearance is dressed here, or you can give it one.");
        ImGui::End();
        return;
    }
    if (!editing) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextColored(kStatusWarn,
                           "The game is running: stop it to dress the character (changes made now are lost on Stop).");
        ImGui::PopTextWrapPos();
    }

    // --- an entity with no CharacterAppearance: choose a kit and add one
    if (!found) {
        ImGui::Text("'%s' wears nothing yet.", id.c_str());
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextDisabled(
            "Give it a CharacterAppearance with a kit (*.kit.json). It also needs a Sprite with the kit's base sheet "
            "and a SpriteAnimator that plays its clips.");
        ImGui::PopTextWrapPos();
        if (ImGui::BeginCombo("##dressup_kitpick", d.newKit.empty() ? "pick a kit file" : d.newKit.c_str())) {
            bool any = false;
            for (const BrowserFile& f : projBrowser_.listing.files) {
                if (!ends_with_kit(f.path)) continue;
                any = true;
                if (ImGui::Selectable(f.path.c_str(), f.path == d.newKit)) d.newKit = f.path;
                at_track("dressup:kitpick:" + f.path);
            }
            if (!any) ImGui::TextDisabled("The Project panel lists no *.kit.json file.");
            ImGui::EndCombo();
        }
        at_track("dressup:kitpick");
        ImGui::SetItemTooltip("The kit files of the project (the Project panel's list)");
        ImGui::SetNextItemWidth(-1);
        ImGui::InputTextWithHint("##dressup_newkit", "or type one: assets/kits/hero.kit.json", &d.newKit);
        at_track("dressup:newkit");
        ImGui::SetItemTooltip("Project-relative path of the kit. CharacterAppearance.kit");
        ImGui::BeginDisabled(!editing || d.newKit.empty());
        if (ImGui::Button("Dress this entity")) {
            if (dressup_set_fields("add", Json::object({{"kit", d.newKit}})))
                d.message = "'" + id + "' now has a CharacterAppearance with " + d.newKit + ". Ctrl+Z takes it back.";
        }
        at_track("dressup:add", editing && !d.newKit.empty());
        ImGui::EndDisabled();
        tooltip_even_when_disabled(
            "scene.set_component: adds CharacterAppearance {kit} to the selected entity (one undo step). "
            "A required slot wears its default item; Random makes a character.");
        if (!d.message.empty()) {
            ImGui::PushTextWrapPos(0.0f);
            if (d.messageBad)
                ImGui::TextColored(kBad, "%s", d.message.c_str());
            else
                ImGui::TextDisabled("%s", d.message.c_str());
            ImGui::PopTextWrapPos();
        }
        ImGui::End();
        return;
    }

    // --- the character
    const CharacterAppearance cur =
        *found;  // edit_command below may move the component: this copy is what the frame uses
    dressup_refresh(id, cur);
    ImGui::Text("%s", id.c_str());
    ImGui::SameLine();
    ImGui::TextDisabled("wears %s", cur.kit.c_str());
    bool enabled = cur.enabled;
    ImGui::BeginDisabled(!editing);
    if (ImGui::Checkbox("Dressed##dressup_enabled", &enabled))
        (void)dressup_set_fields("enabled", Json::object({{"enabled", enabled}}));
    at_track("dressup:enabled", editing);
    ImGui::EndDisabled();
    tooltip_even_when_disabled(
        "CharacterAppearance.enabled. Off: the layers go away and the entity's own Sprite draws again.");

    if (!d.view.ok) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextColored(kBad, "The kit does not load: %s", d.view.error.c_str());
        if (!d.view.hint.empty()) ImGui::TextColored(kBad, "%s", d.view.hint.c_str());
        ImGui::TextDisabled(
            "Fix the file (kit.check lists every problem) or change CharacterAppearance.kit in the Inspector.");
        ImGui::PopTextWrapPos();
        ImGui::End();
        return;
    }
    if (!d.view.kitDoc.empty()) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextDisabled("%s", d.view.kitDoc.c_str());
        ImGui::PopTextWrapPos();
    }
    if (d.view.mode == KitMode::Rig)
        ImGui::TextDisabled("A rig kit: every item gives one picture per bone of the kit's rig prefab.");

    ImGui::BeginDisabled(!editing || !d.kit);
    if (ImGui::Button("Random")) {
        if (dressup_set_fields("random", dressup_random_fields(*d.kit, dressup_next_seed(cur)))) {
            ++d.randoms;
            d.message = "Random character, seed " + std::to_string(dressup_next_seed(cur)) + ".";
        }
    }
    at_track("dressup:random", editing && d.kit);
    ImGui::EndDisabled();
    tooltip_even_when_disabled(
        "kit_random: a new character from the next seed (the seed is stored in CharacterAppearance.seed). "
        "The same seed makes the same character on every machine. One undo step.");
    ImGui::SameLine();
    ImGui::TextDisabled("seed %d", int(cur.seed));

    // --- one row per slot
    ImGui::SeparatorText("Slots");
    if (ImGui::BeginTable("##dressup_slots", 4, ImGuiTableFlags_RowBg | ImGuiTableFlags_SizingStretchProp)) {
        ImGui::TableSetupColumn("Slot", ImGuiTableColumnFlags_WidthFixed, 110.0f);
        ImGui::TableSetupColumn("Item", ImGuiTableColumnFlags_WidthStretch, 1.4f);
        ImGui::TableSetupColumn("Ramp", ImGuiTableColumnFlags_WidthStretch, 1.0f);
        ImGui::TableSetupColumn("", ImGuiTableColumnFlags_WidthFixed, 110.0f);
        const ImVec4 grey = ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled);
        for (const DressupSlot& row : d.view.slots) {
            ImGui::TableNextRow();
            ImGui::TableSetColumnIndex(0);
            if (row.hidden) ImGui::PushStyleColor(ImGuiCol_Text, grey);
            ImGui::AlignTextToFramePadding();
            ImGui::TextUnformatted((row.id + (row.required ? " *" : "")).c_str());
            if (row.hidden) ImGui::PopStyleColor();
            if (!row.doc.empty() || row.required)
                ImGui::SetItemTooltip("%s%s%s", row.doc.c_str(), !row.doc.empty() && row.required ? "\n" : "",
                                      row.required ? "Required: a character always wears an item here." : "");
            ImGui::TableSetColumnIndex(1);
            ImGui::BeginDisabled(!editing);
            ImGui::SetNextItemWidth(-1);
            if (row.hidden) ImGui::PushStyleColor(ImGuiCol_Text, grey);
            const bool open =
                ImGui::BeginCombo(("##dressup_item_" + row.id).c_str(), row.item.empty() ? "none" : row.item.c_str());
            if (row.hidden) ImGui::PopStyleColor();
            if (open) {
                if (row.canBeNone) {
                    if (ImGui::Selectable("none", row.item.empty())) {
                        const Result<Json> f = dressup_item_fields(*d.kit, cur, row.id, "");
                        if (f.ok())
                            (void)dressup_set_fields("item:" + row.id, f.value());
                        else {
                            d.message = f.error().message + " " + f.error().hint;
                            d.messageBad = true;
                        }
                    }
                    at_track("dressup:item:" + row.id + ":none");
                }
                for (const DressupChoice& choice : row.choices) {
                    if (ImGui::Selectable(choice.id.c_str(), choice.id == row.item)) {
                        const Result<Json> f = dressup_item_fields(*d.kit, cur, row.id, choice.id);
                        if (f.ok())
                            (void)dressup_set_fields("item:" + row.id, f.value());
                        else {
                            d.message = f.error().message + " " + f.error().hint;
                            d.messageBad = true;
                        }
                    }
                    at_track("dressup:item:" + row.id + ":" + choice.id);
                    if (!choice.doc.empty()) ImGui::SetItemTooltip("%s", choice.doc.c_str());
                }
                ImGui::EndCombo();
            }
            at_track("dressup:item:" + row.id, editing);
            ImGui::EndDisabled();
            if (!row.canBeNone)
                ImGui::SetItemTooltip("A required slot always wears an item: the list has no \"none\".");

            ImGui::TableSetColumnIndex(2);
            const DressupChoice* current = nullptr;
            for (const DressupChoice& choice : row.choices)
                if (choice.id == row.item) current = &choice;
            if (current && !current->ramps.empty()) {
                ImGui::BeginDisabled(!editing);
                ImGui::SetNextItemWidth(-1);
                if (row.hidden) ImGui::PushStyleColor(ImGuiCol_Text, grey);
                const bool rampOpen = ImGui::BeginCombo(("##dressup_ramp_" + row.id).c_str(),
                                                        row.ramp.empty() ? "as drawn" : row.ramp.c_str());
                if (row.hidden) ImGui::PopStyleColor();
                if (rampOpen) {
                    if (ImGui::Selectable("as drawn", row.ramp.empty())) {
                        const Result<Json> f = dressup_ramp_fields(*d.kit, cur, row.id, "");
                        if (f.ok()) (void)dressup_set_fields("ramp:" + row.id, f.value());
                    }
                    at_track("dressup:ramp:" + row.id + ":none");
                    for (const std::string& ramp : current->ramps) {
                        if (ImGui::Selectable(ramp.c_str(), ramp == row.ramp)) {
                            const Result<Json> f = dressup_ramp_fields(*d.kit, cur, row.id, ramp);
                            if (f.ok()) (void)dressup_set_fields("ramp:" + row.id, f.value());
                        }
                        at_track("dressup:ramp:" + row.id + ":" + ramp);
                    }
                    ImGui::EndCombo();
                }
                at_track("dressup:ramp:" + row.id, editing);
                ImGui::EndDisabled();
            } else {
                ImGui::TextDisabled("%s", row.item.empty() ? "" : "no ramps");
            }

            ImGui::TableSetColumnIndex(3);
            if (row.hidden) {
                ImGui::AlignTextToFramePadding();
                ImGui::TextDisabled("%s", row.hiddenNote.c_str());
                ImGui::SetItemTooltip(
                    "This slot has an item, but another item covers it (its `hides` list), so the slot is not drawn. "
                    "Take the covering item off to see it.");
            }
        }
        ImGui::EndTable();
    }
    if (!d.view.problems.empty()) {
        ImGui::SeparatorText("Problems");
        ImGui::PushTextWrapPos(0.0f);
        for (const std::string& p : d.view.problems) ImGui::TextColored(kBad, "%s", p.c_str());
        ImGui::PopTextWrapPos();
    }

    // --- Bake
    ImGui::SeparatorText("Bake");
    ImGui::RadioButton("sheet##dressup_as", &d.bakeAs, 0);
    at_track("dressup:as:sheet");
    ImGui::SetItemTooltip("kit.compose as \"sheet\": one sprite sheet with the layers drawn into the kit's base sheet, "
                          "same grid and clips");
    ImGui::SameLine();
    ImGui::RadioButton("prefab##dressup_as", &d.bakeAs, 1);
    at_track("dressup:as:prefab");
    ImGui::SetItemTooltip(
        "kit.compose as \"prefab\": a prefab with this character's art baked in (frames and rig kits)");
    if (!d.bakeOutEdited)
        d.bakeOut = dressup_default_out(cur.kit, id, d.bakeAs == 1 ? DressupBakeAs::Prefab : DressupBakeAs::Sheet);
    ImGui::SetNextItemWidth(-1);
    if (ImGui::InputTextWithHint("##dressup_out", "assets/hero_dressed.png", &d.bakeOut)) d.bakeOutEdited = true;
    at_track("dressup:out");
    ImGui::SetItemTooltip("Where to write (project-relative): a .png for a sheet, a .prefab.json for a prefab");
    ImGui::Checkbox("replace the file if it exists##dressup_overwrite", &d.bakeOverwrite);
    at_track("dressup:overwrite");
    ImGui::SetItemTooltip(
        "Without it an existing file is left alone and the bake says so. With it Undo puts the old file back "
        "(a picture over 8 MiB is not kept: the command says so first).");
    ImGui::BeginDisabled(!editing || !d.kit);
    if (ImGui::Button("Bake...")) (void)dressup_bake_now();
    at_track("dressup:bake", editing && d.kit);
    ImGui::EndDisabled();
    tooltip_even_when_disabled(
        "kit.compose: writes the character as it is now. Undo deletes the file (or puts back the one it replaced).");
    if (!d.message.empty()) {
        ImGui::PushTextWrapPos(0.0f);
        if (d.messageBad)
            ImGui::TextColored(kBad, "%s", d.message.c_str());
        else
            ImGui::TextDisabled("%s", d.message.c_str());
        ImGui::PopTextWrapPos();
    }
    ImGui::End();
}

}  // namespace fa::editor
