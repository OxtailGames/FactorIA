// The Model panel's knobs and variants (docs/MODELING.md, "Knobs" and "Variants"; docs/editor/EDITOR_ANIMATION.md, "Model panel"): one widget
// per knob of the document, the form that adds one, the bind buttons of a node's parameters and the Variants form. Every edit that is kept
// is a model.edit call made by ModelerModel (op knob, remove_knob, bind), so the Console and an AI make the same edit and each one is ONE
// undo step; a slider being dragged only shows its value in the viewport (ModelerModel::set_live on /knobs/<name>). Variants run
// model.variants and then review.sheet in child factorias (child_command_job.h): drawing N previews takes seconds, and the sheet sets the
// process-wide project root, so neither belongs on the UI thread or on a worker thread of the editor.
#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstdio>
#include <format>

#include "editor_internal.h"
#include "fa/tooling/model_variants.h"
#include "imgui_stdlib.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

const ImVec4 kBad(1.0f, 0.55f, 0.45f, 1);
const ImVec4 kGood(0.55f, 0.85f, 0.55f, 1);
constexpr double kVariantsTimeoutSeconds = 1800;  // a safety net far above a normal run (24 previews take seconds)

double round6(double v) { return std::round(v * 1e6) / 1e6; }

std::string number_text(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.6g", v);
    return buf;
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

// A colour knob's value as four floats. `hex`: it is written "#rrggbb" (and goes back the same way); `n`: 3 or 4 numbers in a list.
bool read_colour(const Json& v, float out[4], bool& hex, std::size_t& n) {
    out[0] = out[1] = out[2] = 0.0f;
    out[3] = 1.0f;
    hex = false;
    n = 3;
    if (v.is_string()) {
        const std::string s = v.get<std::string>();
        if (s.size() != 7 || s[0] != '#') return false;
        for (int i = 0; i < 3; ++i) {
            const int hi = hex_digit(s[std::size_t(1 + i * 2)]), lo = hex_digit(s[std::size_t(2 + i * 2)]);
            if (hi < 0 || lo < 0) return false;
            out[i] = float(hi * 16 + lo) / 255.0f;
        }
        hex = true;
        return true;
    }
    if (!v.is_array() || (v.size() != 3 && v.size() != 4)) return false;
    for (std::size_t i = 0; i < v.size(); ++i) {
        if (!v[i].is_number()) return false;
        out[i] = v[i].get<float>();
    }
    n = v.size();
    return true;
}

Json colour_json(const float c[4], bool hex, std::size_t n) {
    if (hex) {
        char buf[16];
        auto byte = [](float x) { return int(std::lround(std::clamp(x, 0.0f, 1.0f) * 255.0f)); };
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x", byte(c[0]), byte(c[1]), byte(c[2]));
        return Json(std::string(buf));
    }
    Json a = Json::array();
    for (std::size_t i = 0; i < n; ++i) a.push_back(std::round(double(c[i]) * 1e4) / 1e4);
    return a;
}

// Does a field of this type (as model.info lists it) take a knob of that type?
bool knob_fits(const std::string& fieldType, const std::string& knobType) {
    if (fieldType == "number" || fieldType == "integer" || fieldType == "vec3" || fieldType == "size3" ||
        fieldType == "count2" || fieldType == "count3")
        return knobType == "number";
    if (fieldType == "boolean") return knobType == "boolean";
    if (fieldType == "choice" || fieldType == "string") return knobType == "string";
    if (fieldType == "color") return knobType == "color";
    return false;
}

std::string knob_tip(const ModelKnob& k) {
    std::string tip = k.doc;
    if (!k.uses.empty())
        tip += "\nUsed by " + std::to_string(k.uses.size()) + " reference(s): " + k.uses.front() +
               (k.uses.size() > 1 ? ", ..." : "");
    else
        tip += "\nNothing refers to it yet: bind a parameter to it (the \"bind\" button next to a parameter).";
    tip += "\nDrag: the view follows. Letting go writes the knob's default in the document (one undo step). The value "
           "of one "
           "asset is what model.bake {knobs} records.";
    return tip;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------------ knobs --
void Editor::draw_modeler_knobs(ModelerModel& m, bool folded) {
    ModelerUi& u = modeler_;
    const std::vector<ModelKnob>* declared = m.knobs();
    if (!declared) return;
    const std::vector<ModelKnob> list = *declared;  // a copy: an edit reads the document again and replaces the vector
    const bool canEdit = play_ == PlayState::Edit;
    if (folded) {
        const std::string title = std::format("Knobs ({})##knobs", list.size());
        const bool open = ImGui::CollapsingHeader(title.c_str());
        at_track("mod:knobs:header");
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip("Named values the nodes can use (docs/MODELING.md, \"Knobs\"): one document, a whole "
                              "family of models.");
        if (!open) return;
    } else {
        ImGui::TextUnformatted("Knobs");
        ImGui::SameLine();
        ImGui::TextDisabled("(%zu)", list.size());
    }
    ImGui::BeginDisabled(!canEdit);
    if (list.empty())
        ImGui::TextDisabled(
            "No knobs yet. A knob is a named value (a width, a roof slope, a material) that nodes use, so one "
            "document makes a family of models.");

    for (const ModelKnob& k : list) {
        ImGui::PushID(k.name.c_str());
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(k.name.c_str());
        if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", knob_tip(k).c_str());
        ImGui::SameLine();
        const bool removeNow = ImGui::SmallButton("remove");
        at_track("mod:knob:remove:" + k.name, canEdit);
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip(
                "Removes the knob (model.edit remove_knob). Refused while a node uses it: unbind its parameters "
                "first. Undo brings it back.");
        const Json cur = m.shown_knob_default(k.name);
        const std::string path = "/knobs/" + k.name;
        auto live = [&](const Json& v) { m.set_live(path, Json::object({{"default", v}})); };
        auto commit = [&](const Json& v) {
            modeler_edited(m.set_knob(k.name, Json::object({{"default", v}}), "Set knob " + k.name));
        };
        ImGui::SetNextItemWidth(-1);
        if (k.type == "number") {
            const double now = cur.is_number() ? cur.get<double>() : k.def.is_number() ? k.def.get<double>() : 0.0;
            if (!k.choices.empty()) {
                if (ImGui::BeginCombo("##v", number_text(now).c_str())) {
                    for (const Json& c : k.choices) {
                        if (!c.is_number()) continue;
                        if (ImGui::Selectable(number_text(c.get<double>()).c_str(), c.get<double>() == now) &&
                            c.get<double>() != now)
                            commit(c);
                    }
                    ImGui::EndCombo();
                }
                at_track("mod:knob:" + k.name, canEdit);
                if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", knob_tip(k).c_str());
            } else {
                float v = float(now);
                bool changed = false;
                if (k.min && k.max) {
                    changed = ImGui::SliderFloat("##v", &v, float(*k.min), float(*k.max), "%.3f");
                } else {
                    const float speed = k.step ? float(*k.step) * 0.1f : std::max(0.005f, std::fabs(v) * 0.01f);
                    changed = ImGui::DragFloat("##v", &v, speed, k.min ? float(*k.min) : -FLT_MAX,
                                               k.max ? float(*k.max) : FLT_MAX, "%.3f");
                }
                at_track("mod:knob:" + k.name, canEdit);
                if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", knob_tip(k).c_str());
                if (changed) {
                    double d = double(v);
                    if (k.step && *k.step > 0) {  // the step is a hint for the slider: land on it
                        const double base = k.min.value_or(0.0);
                        d = base + std::round((d - base) / *k.step) * *k.step;
                        if (k.min) d = std::max(d, *k.min);
                        if (k.max) d = std::min(d, *k.max);
                    }
                    live(Json(round6(d)));
                }
                if (ImGui::IsItemDeactivatedAfterEdit()) commit(cur.is_number() ? cur : Json(now));
            }
        } else if (k.type == "boolean") {
            bool v = cur.is_boolean() && cur.get<bool>();
            if (ImGui::Checkbox("##v", &v)) commit(Json(v));
            at_track("mod:knob:" + k.name, canEdit);
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", knob_tip(k).c_str());
        } else if (k.type == "string") {
            const std::string text = cur.is_string() ? cur.get<std::string>() : std::string();
            if (!k.choices.empty()) {
                if (ImGui::BeginCombo("##v", text.c_str())) {
                    for (const Json& c : k.choices) {
                        const std::string name = c.is_string() ? c.get<std::string>() : std::string();
                        if (ImGui::Selectable(name.c_str(), name == text) && name != text) commit(Json(name));
                    }
                    ImGui::EndCombo();
                }
            } else {
                // One buffer, for the knob being typed in: the other free-text knobs show the document's value.
                const bool mine = u.knobTextKey == k.name;
                std::string shownText = mine ? u.knobText : text;
                if (ImGui::InputText("##v", &shownText)) {
                    u.knobTextKey = k.name;
                    u.knobText = shownText;
                }
                if (ImGui::IsItemDeactivatedAfterEdit()) {
                    if (!shownText.empty()) commit(Json(shownText));
                    u.knobTextKey.clear();
                } else if (!ImGui::IsItemActive() && mine) {
                    u.knobTextKey.clear();  // read it from the document again next frame
                }
            }
            at_track("mod:knob:" + k.name, canEdit);
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", knob_tip(k).c_str());
        } else if (k.type == "color") {
            float c[4];
            bool hex = false;
            std::size_t n = 3;
            if (!k.choices.empty()) {
                if (ImGui::BeginCombo("##v", cur.dump().c_str())) {
                    for (const Json& choice : k.choices)
                        if (ImGui::Selectable(choice.dump().c_str(), choice == cur) && choice != cur) commit(choice);
                    ImGui::EndCombo();
                }
            } else if (read_colour(cur, c, hex, n)) {
                const bool changed = n == 4 ? ImGui::ColorEdit4("##v", c, ImGuiColorEditFlags_AlphaPreviewHalf)
                                            : ImGui::ColorEdit3("##v", c);
                if (changed) {
                    u.knobPendingName = k.name;
                    u.knobPending = colour_json(c, hex, n);
                    live(u.knobPending);
                }
            } else {
                ImGui::TextDisabled("%s", cur.dump().c_str());
            }
            at_track("mod:knob:" + k.name, canEdit);
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", knob_tip(k).c_str());
            // A colour is picked in a popup where nothing reports "let go": the mouse button up with nothing held writes it.
            if (u.knobPendingName == k.name && !ImGui::IsMouseDown(ImGuiMouseButton_Left) &&
                !ImGui::IsAnyItemActive()) {
                const Json value = u.knobPending;
                u.knobPendingName.clear();
                u.knobPending = Json();
                commit(value);
            }
        } else {
            ImGui::TextDisabled("%s", cur.dump().c_str());
        }
        ImGui::PopID();
        if (removeNow) {
            modeler_edited(m.remove_knob(k.name));
            break;  // the list is out of date
        }
    }

    // ---- + Knob
    ImGui::SetNextItemOpen(u.knobNewOpen, ImGuiCond_Always);
    u.knobNewOpen = ImGui::CollapsingHeader("+ Knob");
    at_track("mod:knob:newform");
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "Adds a knob to the document (model.edit knob): a name, a type, its default and a sentence that says "
            "what it changes.");
    if (u.knobNewOpen) {
        ImGui::SetNextItemWidth(-1);
        ImGui::InputTextWithHint("##knob_name", "name (letters, digits, _)", &u.knobNewName);
        at_track("mod:knob:new:name", canEdit);
        ImGui::SetNextItemWidth(-1);
        static const char* const kTypes[] = {"number", "switch (true or false)", "colour", "text"};
        ImGui::Combo("##knob_type", &u.knobNewType, kTypes, 4);
        at_track("mod:knob:new:type", canEdit);
        ImGui::SetNextItemWidth(-1);
        if (u.knobNewType == 0) {
            ImGui::InputDouble("default##knob", &u.knobNewDefault, 0.1, 1.0, "%.3f");
            ImGui::Checkbox("Limit the range", &u.knobNewRange);
            at_track("mod:knob:new:range", canEdit);
            if (u.knobNewRange) {
                ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.5f);
                ImGui::InputDouble("min##knob", &u.knobNewMin, 0.0, 0.0, "%.3f");
                ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.5f);
                ImGui::InputDouble("max##knob", &u.knobNewMax, 0.0, 0.0, "%.3f");
            }
        } else if (u.knobNewType == 1) {
            ImGui::Checkbox("default on", &u.knobNewBool);
        } else if (u.knobNewType == 2) {
            ImGui::ColorEdit3("default##knob", u.knobNewColour);
        } else {
            ImGui::InputTextWithHint("##knob_text", "default text (a material or part name)", &u.knobNewText);
        }
        ImGui::SetNextItemWidth(-1);
        ImGui::InputTextWithHint("##knob_doc", "what it changes (a sentence)", &u.knobNewDoc);
        at_track("mod:knob:new:doc", canEdit);
        if (ImGui::Button("Add knob")) {
            if (u.knobNewName.empty() || u.knobNewDoc.empty()) {
                u.knobFormError =
                    "A knob needs a name and a doc: the sentence people and AIs read to know what it changes.";
            } else {
                Json values = Json::object({{"doc", u.knobNewDoc}});
                if (u.knobNewType == 0) {
                    values["default"] = u.knobNewDefault;
                    if (u.knobNewRange) {
                        values["min"] = u.knobNewMin;
                        values["max"] = u.knobNewMax;
                    }
                } else if (u.knobNewType == 1) {
                    values["default"] = u.knobNewBool;
                } else if (u.knobNewType == 2) {
                    const float c[4] = {u.knobNewColour[0], u.knobNewColour[1], u.knobNewColour[2], 1.0f};
                    values["default"] = colour_json(c, false, 3);
                } else {
                    values["default"] = u.knobNewText;
                }
                const ModelerEditOutcome out = m.set_knob(u.knobNewName, values, "Add knob " + u.knobNewName);
                if (out.ok) {
                    modeler_edited(out);
                    u.knobFormError.clear();
                    u.knobNewName.clear();
                    u.knobNewDoc.clear();
                } else {
                    u.knobFormError = out.error;
                }
            }
        }
        at_track("mod:knob:new:add", canEdit);
        if (!u.knobFormError.empty()) ImGui::TextColored(kBad, "%s", u.knobFormError.c_str());
    }

    // ---- Variants...
    ImGui::SetNextItemOpen(u.variantsOpen, ImGuiCond_Always);
    u.variantsOpen = ImGui::CollapsingHeader("Variants...");
    at_track("mod:variants");
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip("Draws several members of the kit from a seed (model.variants): each is its own small "
                          "document with the knob "
                          "values set, and they open as a review sheet to pick one.");
    if (u.variantsOpen) {
        if (list.empty()) {
            ImGui::TextDisabled("Variants need knobs: add one above and bind a parameter to it.");
        } else {
            ImGui::SetNextItemWidth(110);
            ImGui::InputInt("count##variants", &u.variantsCount);
            u.variantsCount = std::clamp(u.variantsCount, 1, kModelVariantsMax);
            at_track_number("mod:variants:count", canEdit);
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("How many variants (1 to %d).", kModelVariantsMax);
            ImGui::SetNextItemWidth(110);
            ImGui::InputInt("seed##variants", &u.variantsSeed);
            u.variantsSeed = std::max(u.variantsSeed, 0);
            at_track_number("mod:variants:seed", canEdit);
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("The same document and seed always draw the same variants.");
            ImGui::TextDisabled("Knobs that vary:");
            std::vector<std::string> vary;
            for (const ModelKnob& k : list) {
                const bool unvaried = k.type == "boolean" ? false : k.type == "string" && k.choices.empty();
                auto found = u.variantsVary.find(k.name);
                bool on = found != u.variantsVary.end() ? found->second : (k.type != "boolean" && !unvaried);
                if (&k != &list.front()) fit_same_line(k.name.c_str());
                if (ImGui::Checkbox((k.name + "##vary").c_str(), &on)) u.variantsVary[k.name] = on;
                at_track("mod:variants:vary:" + k.name, canEdit);
                if (ImGui::IsItemHovered())
                    ImGui::SetTooltip("%s", (k.type == "boolean" ? "A switch varies only when ticked."
                                             : unvaried ? "A text knob with no choices cannot be drawn."
                                                        : "Drawn between its min and max, or among its choices."));
                if (on) vary.push_back(k.name);
            }
            ImGui::Checkbox("Replace the files of an earlier run", &u.variantsOverwrite);
            at_track("mod:variants:overwrite", canEdit);
            if (ImGui::IsItemHovered())
                ImGui::SetTooltip(
                    "Off: a second run stops with a message when <name>.v1.model.json... exist. On: they are written "
                    "again (a variant you edited is lost).");
            const bool running = u.variantsStage != 0;
            if (running) {
                if (ImGui::Button("Cancel##variants")) modelerVariantsJob_.cancel();
                at_track("mod:variants:cancel");
                ImGui::SameLine();
                ImGui::TextDisabled("%s %.0f s",
                                    u.variantsStage == 1 ? "drawing the variants..." : "making the sheet...",
                                    modelerVariantsJob_.elapsed_seconds());
                at_track("mod:variants:running");
            } else {
                const bool can = canEdit && m.valid() && !vary.empty();
                ImGui::BeginDisabled(!can);
                if (ImGui::Button("Make variants")) modeler_start_variants(m, vary);
                ImGui::EndDisabled();
                at_track("mod:variants:run", can);
                agent_replaces(u.variantsOverwrite);
                if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                    ImGui::SetTooltip(
                        "Runs model.variants on the document as it is on disk (every edit is already written), then "
                        "opens the variants in the Review window. Picking one there bakes it as an asset (its knob "
                        "values go into the recipe) and, unless \"Keep the other files where they are\" is ticked, "
                        "moves the other variant documents to the review drop folder.%s",
                        vary.empty() ? "\nTick at least one knob." : "");
            }
            if (!u.variantsMessage.empty()) {
                ImGui::PushStyleColor(ImGuiCol_Text, u.variantsBad ? kBad : kGood);
                ImGui::TextWrapped("%s", u.variantsMessage.c_str());
                ImGui::PopStyleColor();
                at_track("mod:variants:message");
            }
        }
    }
    ImGui::EndDisabled();
}

// -------------------------------------------------------------------------------------------------------------- variants --
void Editor::modeler_start_variants(ModelerModel& m, const std::vector<std::string>& vary) {
    ModelerUi& u = modeler_;
    if (!engine_ || modelerVariantsJob_.running() || u.variantsStage != 0 || !m.is_open() || !m.valid()) return;
    const Json args =
        m.variants_args(u.variantsCount, std::uint64_t(std::max(u.variantsSeed, 0)), vary, u.variantsOverwrite);
    u.variantsDoc = m.path();
    u.variantsLabel = std::format("Variants of {} (seed {})", m.title(), u.variantsSeed);
    u.variantsBad = false;
    u.variantsMessage = std::format("Drawing {} variants of {}... they open in the Review window when they are done.",
                                    u.variantsCount, m.title());
    u.variantsStage = 1;
    modelerVariantsJob_.start(stdfs::path(projectDir_), "model.variants", args, kVariantsTimeoutSeconds);
}

void Editor::modeler_cancel_variants() {
    modelerVariantsJob_.cancel();
    modelerVariantsJob_.wait();
    (void)modelerVariantsJob_.take_result();
    modeler_.variantsStage = 0;
    modeler_.variantsMessage.clear();
}

void Editor::modeler_poll_variants() {
    ModelerUi& u = modeler_;
    if (u.variantsStage == 0) return;
    std::optional<ChildCommandOutcome> done = modelerVariantsJob_.take_result();
    if (!done) return;
    auto fail_with = [&](const std::string& what) {
        u.variantsStage = 0;
        u.variantsBad = true;
        u.variantsMessage = what;
    };
    const std::string reason = done->error + (done->hint.empty() ? std::string() : " " + done->hint);
    if (done->cancelled) {
        u.variantsMessage = u.variantsStage == 1
                                ? "Cancelled: no sheet was made (model.variants may have written some documents)."
                                : "Cancelled: the variant documents are written, but no sheet was made.";
        u.variantsStage = 0;
        u.variantsBad = false;
        project_files_changed();
        return;
    }
    if (!done->ok) {
        fail_with((u.variantsStage == 1 ? "Could not draw the variants: " : "Could not make the sheet: ") + reason);
        return;
    }
    if (u.variantsStage == 1) {
        project_files_changed();  // the variant documents and their previews are new files
        const Json& items = done->value.contains("reviewSheet") && done->value["reviewSheet"].is_object()
                                ? done->value["reviewSheet"].value("items", Json::array())
                                : Json::array();
        if (!items.is_array() || items.empty()) {
            std::string why = "No variant could be drawn.";
            if (done->value.contains("warnings") && done->value["warnings"].is_array() &&
                !done->value["warnings"].empty() && done->value["warnings"][0].is_string())
                why += " " + done->value["warnings"][0].get<std::string>();
            fail_with(why);
            return;
        }
        u.variantsMessage = std::format("Made {} variant documents. Making the sheet...", items.size());
        u.variantsStage = 2;
        if (!modelerVariantsJob_.start(stdfs::path(projectDir_), "review.sheet",
                                       Json::object({{"label", u.variantsLabel}, {"items", items}}),
                                       kVariantsTimeoutSeconds))
            fail_with("The variant documents are written, but the sheet could not start (another command was still "
                      "running).");
        return;
    }
    // stage 2: the sheet exists
    u.variantsStage = 0;
    const auto s = done->value.find("sheet");
    const std::string id = s != done->value.end() && s->is_string() ? s->get<std::string>() : std::string();
    u.variantsBad = false;
    u.variantsMessage =
        id.empty() ? "The sheet was made."
                   : "Made " + id +
                         ": pick the variant you like in the Review window (1-9 or the arrows, then Enter). The "
                         "pick bakes it and, unless you keep the other files, moves the other variant documents to "
                         "the review drop folder.";
    project_files_changed();
    if (!id.empty()) open_review(id);
}

// ------------------------------------------------------------------------------------------------------------ parameters --
void Editor::draw_modeler_bound_field(ModelerModel& m, const std::string& ptr, const std::string& key,
                                      const std::vector<ModelerBinding>& bound) {
    const Json r = m.resolved_field(ptr, key);
    std::string text = r.is_null() ? std::string("(not readable)") : r.dump();
    if (text.size() > 80) text = text.substr(0, 80) + "...";
    ImGui::TextDisabled("= %s", text.c_str());
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "The value the knobs give now, as the viewport shows it. Change it with the knob (Knobs section), or "
            "Unbind to write this value in the field.");
    for (const ModelerBinding& b : bound) {
        ImGui::PushID(b.param.c_str());
        ImGui::TextColored(ImVec4(0.6f, 0.75f, 0.95f, 1), "%s <- knob %s", b.param.c_str(),
                           modeler_binding_text(b).c_str());
        ImGui::SameLine();
        const bool unbind = ImGui::SmallButton("Unbind");
        at_track("mod:unbind:" + b.param, play_ == PlayState::Edit);
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip(
                "Writes the value the knob gives now in the field: it is a plain value again (one undo step).");
        ImGui::PopID();
        if (unbind) {
            modeler_edited(m.unbind_param(ptr, b.param));
            break;
        }
    }
}

void Editor::draw_modeler_bind_button(ModelerModel& m, const std::string& ptr, const Json& f, const Json& shown) {
    ModelerUi& u = modeler_;
    const std::vector<ModelKnob>* declared = m.knobs();
    if (!declared || declared->empty()) return;
    const std::string key = f.value("key", std::string());
    const std::string type = f.value("type", std::string());
    bool any = false;
    for (const ModelKnob& k : *declared) any = any || knob_fits(type, k.type);
    if (!any) return;
    ImGui::SameLine();
    if (ImGui::SmallButton("bind")) ImGui::OpenPopup("##bind");
    at_track("mod:bind:" + key, play_ == PlayState::Edit);
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "Points this field at a knob (model.edit bind): it then takes the knob's value, and a knob drag moves it.");
    if (!ImGui::BeginPopup("##bind")) return;
    const std::vector<ModelKnob> list = *declared;  // a copy: the bind below reads the document again
    const bool entries = shown.contains(key) && shown[key].is_array() && !shown[key].empty();
    int index = -1;
    if (entries) {
        const int n = int(std::min<std::size_t>(shown[key].size(), 4));
        u.bindIndex = std::clamp(u.bindIndex, 0, n - 1);
        static const char* const kAxes[] = {"x / 1st", "y / 2nd", "z / 3rd", "4th"};
        ImGui::TextDisabled("Which entry of the list:");
        for (int i = 0; i < n; ++i) {
            if (i > 0) ImGui::SameLine();
            ImGui::RadioButton((std::string(kAxes[i]) + "##bi").c_str(), &u.bindIndex, i);
            at_track("mod:bind:entry:" + std::to_string(i));
        }
        index = u.bindIndex;
    }
    ImGui::SetNextItemWidth(90);
    ImGui::InputDouble("scale##bind", &u.bindScale, 0.0, 0.0, "%.4g");
    if (ImGui::IsItemHovered()) ImGui::SetTooltip("A number knob gives knob * scale + offset.");
    ImGui::SetNextItemWidth(90);
    ImGui::InputDouble("offset##bind", &u.bindOffset, 0.0, 0.0, "%.4g");
    ImGui::Separator();
    for (const ModelKnob& k : list) {
        if (!knob_fits(type, k.type)) continue;
        if (ImGui::Selectable(k.name.c_str())) {
            std::optional<double> scale, offset;
            if (k.type == "number") {
                if (u.bindScale != 1.0) scale = u.bindScale;
                if (u.bindOffset != 0.0) offset = u.bindOffset;
            }
            const std::string param = index >= 0 ? key + "/" + std::to_string(index) : key;
            modeler_edited(m.bind_param(ptr, param, k.name, scale, offset));
            ImGui::CloseCurrentPopup();
        }
        at_track("mod:bind:knob:" + k.name);
        if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", k.doc.c_str());
    }
    ImGui::EndPopup();
}

}  // namespace fa::editor
