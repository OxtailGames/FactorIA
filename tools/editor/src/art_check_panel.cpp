// The art tools of the Image panel (Detect pixel grid, To pixel art, Clean edges, Remove background, Check art) and the Art check window:
// assets.check_art for one picture with a button for every rule that has a fix. The logic is in art_check_model.h and the art actions
// of image_model.h; this file only draws them.
#include <algorithm>
#include <format>

#include "editor_internal.h"
#include "fa/tooling/image_doc.h"

namespace fa::editor {

namespace {

const char* kArtPopup = "##imgartopts";

const ImVec4& verdict_colour(const std::string& v) {
    return v == "fail" ? kStatusFailed : v == "warn" ? kStatusWarn : kStatusReady;
}

}  // namespace

// ------------------------------------------------------------------------------------------------ the Image panel's section --
void Editor::draw_image_art_actions(ImageModel& m) {
    ImageUi& u = image_;
    ImGui::SetNextItemOpen(u.artOpen, ImGuiCond_Always);
    ImGui::CollapsingHeader("Art tools");
    at_track("img:art");
    if (ImGui::IsItemToggledOpen()) u.artOpen = !u.artOpen;
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "Turn a rough picture (scaled-up pixel art, a cut-out with a halo, a flat background) into clean art, and "
            "check the result.");
    if (!u.artOpen) return;
    const bool editable = play_ == PlayState::Edit && m.valid();
    const bool haveLayer = m.layer(m.selected_layer()) != nullptr;
    const Json options = Json::object(
        {{"minCell", u.gridMinCell}, {"maxCell", u.gridMaxCell}, {"minConfidence", double(u.gridMinConfidence)}});
    // The shown grid belongs to the options it was found with: "Snap to grid" runs the search again with the current ones.
    const std::string key =
        m.path() + "|" + m.selected_layer() + "|" + std::to_string(m.doc_revision()) + "|" + options.dump();
    ImGui::PushID("artactions");
    ImGui::TextDisabled("On the selected layer:");
    ImGui::BeginDisabled(!editable || !haveLayer);
    if (ImGui::Button("Detect pixel grid")) {
        u.grid = m.detect_pixel_grid(options);
        u.gridKey = key;
        u.artError.clear();
    }
    at_track("img:art:detect", editable && haveLayer);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Looks for the grid of a picture that was scaled up (pixel art at 4x, a generator's \"pixel "
                          "art\") and shows "
                          "the cell size, the offset and the confidence (image.detect_pixel_grid). Nothing changes.");
    fit_same_line("To pixel art (auto)");
    if (ImGui::Button("To pixel art (auto)")) {
        const ImageEditOutcome out = m.to_pixel_art_auto(options);
        image_edited(out);
        u.artError = out.ok ? std::string() : out.error;
    }
    at_track("img:art:pixelart", editable && haveLayer);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            "Finds the grid, snaps the layer to it and makes the palette-exact art in the indexed layer \"pixel art\" "
            "(image.to_pixel_art with pixelSize auto). The layer stays as it was. Ctrl+Z undoes it.");
    ImGui::SameLine();
    if (ImGui::Button("...")) ImGui::OpenPopup(kArtPopup);
    at_track("img:art:options");
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("The cell sizes and the confidence the grid search uses.");
    if (ImGui::BeginPopup(kArtPopup)) {
        ImGui::TextUnformatted("Pixel grid search");
        ImGui::SetNextItemWidth(110);
        ImGui::InputInt("Smallest cell", &u.gridMinCell);
        ImGui::SetNextItemWidth(110);
        ImGui::InputInt("Largest cell", &u.gridMaxCell);
        u.gridMinCell = std::clamp(u.gridMinCell, 2, 4096);
        u.gridMaxCell = std::clamp(u.gridMaxCell, u.gridMinCell, 4096);
        ImGui::SetNextItemWidth(110);
        ImGui::SliderFloat("Confidence", &u.gridMinConfidence, 0.0f, 1.0f, "%.2f");
        at_track("img:art:confidence");
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip(
                "A grid that lines up less well than this is reported as not found. Raise the largest cell for a big "
                "picture with few art pixels.");
        ImGui::EndPopup();
    }
    const bool animated = m.animated();
    ImGui::BeginDisabled(animated);
    if (ImGui::Button("Clean edges")) {
        const ImageEditOutcome out = m.clean_layer_edges();
        image_edited(out);
        u.artError = out.ok ? std::string() : out.error;
    }
    at_track("img:art:clean", editable && haveLayer && !animated);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            animated ? "This document has frames: this action works on one picture. Add the cleanEdges effect to the "
                       "layer instead (Effects > + Add): it follows every frame."
                     : "Takes the halo (the white or dark fringe of a cut-out) out of the layer's edge "
                       "(image.clean_edges) into a new layer above it and hides the original. For a change you can "
                       "still edit, add the cleanEdges effect to the layer instead (Effects > + Add).");
    fit_same_line("Remove background");
    if (ImGui::Button("Remove background")) {
        const ImageEditOutcome out = m.remove_layer_background();
        image_edited(out);
        u.artError = out.ok ? std::string() : out.error;
    }
    at_track("img:art:background", editable && haveLayer && !animated);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            animated ? "This document has frames: this action works on one picture. Add the removeBackground effect to "
                       "the layer instead (Effects > + Add): it follows every frame."
                     : "Makes the flat background of the layer transparent (image.remove_background) into a new layer "
                       "above it and hides the original. For a change you can still edit (tolerance, softness), add "
                       "the removeBackground effect to the layer instead (Effects > + Add).");
    ImGui::EndDisabled();
    ImGui::EndDisabled();
    ImGui::BeginDisabled(!m.valid());
    if (ImGui::Button("Check art")) {
        const Json bake = Json::object({{"path", m.path()}, {"onlyIfNeeded", true}});
        const CommandResult r = engine_->commands().call("image.bake", bake);
        after_command("image.bake", bake, r);
        if (r.ok)
            open_art_check(image_document_output(m.doc(), m.path()));
        else
            u.artError = "Check art: could not bake the picture first: " + command_error_text(r.error);
    }
    at_track("img:art:check", m.valid());
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            "Opens the Art check window for this picture (assets.check_art on its baked PNG): every rule with its "
            "verdict, and a button for the ones that have a fix.");
    ImGui::EndDisabled();
    if (u.gridKey == key) {
        const ImageModel::PixelGridInfo& g = u.grid;
        if (g.found) {
            ImGui::TextWrapped(
                "Grid: cells of %.4g x %.4g px, offset %.4g, %.4g, %d x %d art pixels, confidence %.2f (%s).",
                g.cellWidth, g.cellHeight, g.offsetX, g.offsetY, g.columns, g.rows, g.confidence, g.method.c_str());
            at_track("img:art:grid");
            const bool havePalette = !m.palette().entries.empty();
            ImGui::BeginDisabled(!editable || !havePalette);
            if (ImGui::Button("Snap to grid")) {
                const ImageEditOutcome out = m.to_pixel_art_auto(options);
                image_edited(out);
                u.artError = out.ok ? std::string() : out.error;
            }
            at_track("img:art:snap", editable && havePalette);
            ImGui::EndDisabled();
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip(havePalette
                                      ? "Snaps the layer to this grid and makes the pixel art from it (the same as To "
                                        "pixel art (auto))."
                                      : "The document has no palette to snap to: give it one first (the palette of "
                                        "the document, or the project's style palette).");
        } else {
            ImGui::TextColored(kStatusWarn, "No pixel grid found.");
            at_track("img:art:nogrid");
            ImGui::TextWrapped("%s", g.error.c_str());
        }
    }
    if (!u.artError.empty()) ImGui::TextColored(kStatusFailed, "%s", u.artError.c_str());
    ImGui::PopID();
    ImGui::Separator();
}

// ------------------------------------------------------------------------------------------------------ the Art check window --
void Editor::open_art_check(const std::string& picture) {
    artCheck_.open = true;
    artCheck_.focusNext = true;
    artCheck_.path = picture;
    artCheck_.note.clear();
    const ArtCheckCall call = [this](const std::string& name, const Json& args) {
        CommandResult r = engine_->commands().call(name, args);
        after_command(name, args, r);
        return r;
    };
    art_check_run(artCheck_, call);
}

void Editor::draw_art_check_window() {
    ArtCheckUi& s = artCheck_;
    first_floating_window(ImVec2(220, 110), ImVec2(560, 460));
    if (s.focusNext) {
        ImGui::SetNextWindowFocus();
        s.focusNext = false;
    }
    if (!ImGui::Begin("Art check", &s.open)) {
        ImGui::End();
        return;
    }
    const ArtCheckCall call = [this](const std::string& name, const Json& args) {
        CommandResult r = engine_->commands().call(name, args);
        after_command(name, args, r);
        return r;
    };
    ImGui::AlignTextToFramePadding();
    ImGui::TextWrapped("%s", s.path.c_str());
    at_track("art:path");
    if (ImGui::Button("Check again")) {
        s.note.clear();
        art_check_run(s, call);
    }
    at_track("art:check");
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip("Runs assets.check_art on this picture again (after you changed it).");
    if (s.ran) {
        ImGui::SameLine();
        ImGui::TextColored(verdict_colour(s.verdict), "%s",
                           s.verdict == "ok"     ? "all fine"
                           : s.verdict == "warn" ? "warnings"
                                                 : "problems");
        at_track("art:verdict");
        ImGui::SameLine();
        ImGui::TextDisabled("%d failed, %d warnings, %d fine", s.fail, s.warn, s.ok);
    }
    if (!s.error.empty()) {
        ImGui::TextColored(kStatusFailed, "%s", s.error.c_str());
        at_track("art:error");
    }
    if (!s.note.empty()) ImGui::TextWrapped("%s", s.note.c_str());
    ImGui::Separator();
    ImGui::BeginChild("##artrules", ImVec2(0, 0), false);
    if (s.ran && s.rows.empty()) ImGui::TextDisabled("No rule applies to this picture.");
    for (std::size_t i = 0; i < s.rows.size(); ++i) {
        const ArtCheckRow row = s.rows[i];  // a copy: a fix replaces the rows
        ImGui::PushID(int(i));
        ImGui::TextColored(verdict_colour(row.verdict), "%s",
                           row.verdict == "ok"     ? "ok"
                           : row.verdict == "warn" ? "warning"
                                                   : "error");
        at_track("art:rule:" + row.rule);
        ImGui::SameLine();
        ImGui::TextUnformatted(row.rule.c_str());
        ImGui::TextWrapped("%s", row.message.c_str());
        if (row.verdict != "ok") {
            if (row.hasFix) {
                if (ImGui::Button(row.fixLabel.c_str())) {
                    art_check_apply_fix(s, i, call);
                    ImGui::PopID();
                    break;  // the rows are new
                }
                at_track("art:fix:" + row.rule);
                if (ImGui::IsItemHovered())
                    ImGui::SetTooltip("Runs %s %s", row.fixCommand.c_str(), row.fixArgs.dump().c_str());
            } else if (!row.hint.empty()) {
                ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
                ImGui::TextWrapped("%s", row.hint.c_str());
                ImGui::PopStyleColor();
            }
        }
        ImGui::Separator();
        ImGui::PopID();
    }
    ImGui::EndChild();
    ImGui::End();
}

}  // namespace fa::editor
