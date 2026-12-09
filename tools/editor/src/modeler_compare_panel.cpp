// The Model panel's "Compare with reference..." section (docs/modeling/MODELING_GAME.md, "Compare with a reference picture"; docs/editor/
// EDITOR_ANIMATION.md, "Model panel"): the user picks a picture of the project and a view, Compare runs model.compare_reference on the
// document as it is on disk (every edit is already written), and the numbers and the difference picture appear beside the model. The command
// runs in a child factoria (child_command_job.h) like the Variants run, so the window never waits for it and Cancel kills it. The numbers are
// several, never one score: the overlap, the outline distances and each band of the height, each with what it means as a tooltip.
#include <algorithm>
#include <cstdio>
#include <format>
#include <fstream>
#include <iterator>
#include <optional>

#include "editor_internal.h"
#include "fa/core/image.h"
#include "imgui_stdlib.h"
#include "inspector_model.h"
#include "project_browser_model.h"
#include "ui_backend.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

const ImVec4 kCompareBad(1.0f, 0.55f, 0.45f, 1);
const ImVec4 kCompareWarn(1.0f, 0.8f, 0.4f, 1);
constexpr double kCompareTimeoutSeconds = 300;  // a safety net far above a normal run (a few seconds)

// The names model.compare_reference accepts for `view` (assets_model_compare.cpp, named_views), front first.
constexpr const char* kViewNames[] = {"front", "back", "left", "right", "three_quarter", "top"};
constexpr int kViewCount = int(sizeof kViewNames / sizeof kViewNames[0]);

std::string percent_text(double v) { return std::format("{:.0f}%", v * 100.0); }
std::string percent_text1(double v) { return std::format("{:.1f}%", v * 100.0); }

double number_or(const Json& j, const char* key, double fallback) {
    if (!j.is_object()) return fallback;
    const auto it = j.find(key);
    return it != j.end() && it->is_number() ? it->get<double>() : fallback;
}

// "#rrggbb" from the result's `colors`, or `fallback`.
ImU32 colour_of(const Json& result, const char* name, ImU32 fallback) {
    if (!result.is_object() || !result.contains("colors") || !result["colors"].is_object()) return fallback;
    const Json& c = result["colors"];
    if (!c.contains(name) || !c[name].is_string()) return fallback;
    const std::string s = c[name].get<std::string>();
    unsigned r = 0, g = 0, b = 0;
    if (s.size() != 7 || s[0] != '#' || std::sscanf(s.c_str() + 1, "%2x%2x%2x", &r, &g, &b) != 3) return fallback;
    return IM_COL32(int(r & 255), int(g & 255), int(b & 255), 255);
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------------ panel --
void Editor::draw_modeler_compare(ModelerModel& m) {
    ModelerUi& u = modeler_;
    ImGui::SetNextItemOpen(u.compareOpen, ImGuiCond_Always);
    u.compareOpen = ImGui::CollapsingHeader("Compare with reference...");
    at_track("mod:compare");
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip("Measures how the model's silhouette matches a reference picture seen from the same side "
                          "(model.compare_reference): several numbers, and a picture of where they differ.");
    if (!u.compareOpen) return;

    ModelerUi::CompareChoice& choice = u.compareChoice[m.path()];
    choice.view = std::clamp(choice.view, 0, kViewCount - 1);
    const bool running = u.compareRunning;
    const float childH = std::clamp(ImGui::GetContentRegionAvail().y * 0.6f, 160.0f, 420.0f);
    ImGui::BeginChild("##mod_compare", ImVec2(0, childH), ImGuiChildFlags_Borders);

    // ---- the picture: typed, dropped from the Project panel, or picked among the project's pictures
    ImGui::BeginDisabled(running);
    ImGui::AlignTextToFramePadding();
    ImGui::TextUnformatted("Reference");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(std::max(120.0f, ImGui::GetContentRegionAvail().x - ImGui::GetFrameHeight() -
                                                 ImGui::GetStyle().ItemInnerSpacing.x));
    ImGui::InputTextWithHint("##cmp_image", "references/door.png", &choice.image);
    at_track("mod:compare:image", !running);
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "A picture inside the project: a transparent background, or a flat colour, with one shape. It "
            "is read and measured, never imported.");
    if (ImGui::BeginDragDropTarget()) {
        const ImGuiPayload* live = ImGui::GetDragDropPayload();
        if (live && live->IsDataType(kAssetPayload) && live->Data) {
            const std::string dropped(static_cast<const char*>(live->Data));
            if (!asset_file_matches("texture", dropped)) {
                ImGui::SetTooltip("This takes a picture (png, jpg, bmp or tga)");
            } else if (ImGui::AcceptDragDropPayload(kAssetPayload)) {
                choice.image = dropped;
            }
        }
        ImGui::EndDragDropTarget();
    }
    ImGui::SameLine(0, ImGui::GetStyle().ItemInnerSpacing.x);
    if (ImGui::BeginCombo("##cmp_pick", "", ImGuiComboFlags_NoPreview)) {
        auto& cache =
            assetFiles_["texture"];  // the inspector's list: refreshed at most every 2 s, only while a picker is open
        if (cache.first + 2.0 < time_ || cache.second.empty()) {
            cache.first = time_;
            cache.second = list_asset_choices(projectDir_, "texture");
        }
        for (const std::string& file : cache.second)
            if (ImGui::Selectable(file.c_str(), file == choice.image)) choice.image = file;
        if (cache.second.empty()) ImGui::TextDisabled("No pictures in the project.");
        ImGui::EndCombo();
    }
    at_track("mod:compare:pick", !running);
    if (ImGui::IsItemHovered()) ImGui::SetTooltip("Pick one of the project's pictures");

    // ---- the view, and Compare / Cancel
    ImGui::AlignTextToFramePadding();
    ImGui::TextUnformatted("Seen from");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(140);
    if (ImGui::BeginCombo("##cmp_view", kViewNames[choice.view])) {
        for (int i = 0; i < kViewCount; ++i)
            if (ImGui::Selectable(kViewNames[i], i == choice.view)) choice.view = i;
        ImGui::EndCombo();
    }
    at_track("mod:compare:view", !running);
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "The side the reference was drawn from. The model is drawn exactly from there (no perspective): "
            "no camera is estimated, so a reference seen from another angle will not match however good "
            "the model is.");
    ImGui::EndDisabled();
    if (running) {
        fit_same_line("Cancel");
        if (ImGui::Button("Cancel##compare")) modelerCompareJob_.cancel();
        at_track("mod:compare:cancel");
        ImGui::SameLine();
        ImGui::TextDisabled("comparing... %.0f s", modelerCompareJob_.elapsed_seconds());
        at_track("mod:compare:running");
    } else {
        const bool can = m.valid() && !choice.image.empty();
        fit_same_line("Compare");
        ImGui::BeginDisabled(!can);
        if (ImGui::Button("Compare")) modeler_start_compare(m);
        ImGui::EndDisabled();
        at_track("mod:compare:run", can);
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("Runs model.compare_reference on the document as it is on disk (every edit is already "
                              "written). Nothing in the project changes.%s",
                              choice.image.empty() ? "\nPick a reference picture first." : "");
    }

    // ---- what came back, only for the document it was made for
    const bool mine = u.compareDoc == m.path();
    if (!mine || running) {
        if (running) ImGui::TextDisabled("%s", u.compareMessage.c_str());
        ImGui::EndChild();
        return;
    }
    if (!u.compareMessage.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, u.compareBad ? kCompareBad : kCompareWarn);
        ImGui::TextWrapped("%s", u.compareMessage.c_str());
        ImGui::PopStyleColor();
        at_track("mod:compare:message");
    }
    const Json& r = u.compareResult;
    if (!r.is_object() || r.empty()) {
        ImGui::EndChild();
        return;
    }
    ImGui::Separator();
    ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
    ImGui::TextWrapped("%s  vs  %s, seen from %s", u.compareDoc.c_str(), u.compareImage.c_str(), u.compareView.c_str());
    ImGui::PopStyleColor();
    if (m.doc_revision() != u.compareRev) {
        ImGui::TextColored(kCompareWarn, "The model changed since this comparison: compare again.");
        at_track("mod:compare:stale");
    }
    const bool complete = r.value("complete", false);
    if (!complete) {
        ImGui::PushStyleColor(ImGuiCol_Text, kCompareBad);
        ImGui::TextWrapped("Not measured: %s",
                           r.value("reason", std::string("the silhouettes could not be compared.")).c_str());
        ImGui::PopStyleColor();
        at_track("mod:compare:incomplete");
    } else {
        const Json none = Json::object();
        const Json& sil = r.contains("silhouette") && r["silhouette"].is_object() ? r["silhouette"] : none;
        const Json& con = r.contains("contour") && r["contour"].is_object() ? r["contour"] : none;
        if (ImGui::BeginTable("##cmp_numbers", 2, ImGuiTableFlags_BordersInnerH | ImGuiTableFlags_SizingStretchProp)) {
            ImGui::TableSetupColumn("what", ImGuiTableColumnFlags_WidthStretch, 1.0f);
            ImGui::TableSetupColumn("value", ImGuiTableColumnFlags_WidthStretch, 1.4f);
            auto row = [&](const std::string& label, const std::string& value, const char* tip,
                           const std::string& track) {
                ImGui::TableNextRow();
                ImGui::TableSetColumnIndex(0);
                ImGui::TextUnformatted(label.c_str());
                if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", tip);
                ImGui::TableSetColumnIndex(1);
                ImGui::TextUnformatted(value.c_str());
                at_track(track);
                if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", tip);
            };
            row("Overlap", percent_text(number_or(sil, "overlap", 0)),
                "Intersection over union of the two silhouettes once both are scaled to the same height and centred: "
                "100% is the same shape. It is the share of the union that both cover.",
                "mod:compare:overlap");
            row("Model only", percent_text(number_or(sil, "modelOnly", 0)),
                "The share of the union that only the model covers (orange in the picture): the model is bigger or "
                "wider there.",
                "mod:compare:modelOnly");
            row("Reference only", percent_text(number_or(sil, "referenceOnly", 0)),
                "The share of the union that only the reference covers (blue in the picture): the model lacks that "
                "part.",
                "mod:compare:referenceOnly");
            row("Outline distance, mean", percent_text1(number_or(con, "meanDistance", 0)) + " of the height",
                "How far apart the two outlines are on average (each outline pixel to the nearest pixel of the other "
                "outline, in both directions), as a fraction of the silhouette's height. 0% is the same outline.",
                "mod:compare:meanDistance");
            row("Outline distance, worst", percent_text1(number_or(con, "maxDistance", 0)) + " of the height",
                "The largest distance between the outlines: one far-off spike (a missing arm, an extra roof) shows "
                "here "
                "when the mean looks fine.",
                "mod:compare:maxDistance");
            if (r.contains("regions") && r["regions"].is_array())
                for (const Json& g : r["regions"]) {
                    if (!g.is_object()) continue;
                    const std::string name = g.value("name", std::string("?"));
                    const std::string span = std::format("{} ({:.0f}-{:.0f}%)", name, number_or(g, "from", 0) * 100.0,
                                                         number_or(g, "to", 1) * 100.0);
                    const std::string value =
                        g.value("measured", false)
                            ? std::format("overlap {}, outline off by {:.0f} deg",
                                          percent_text(number_or(g, "overlap", 0)), number_or(g, "contourAngleDeg", 0))
                            : std::string("not measured: ") +
                                  g.value("reason", std::string("neither silhouette has a pixel in this band."));
                    row(span, value,
                        "A band of the silhouette's height (0% the top). Overlap is the intersection over union inside "
                        "the band; the outline angle is how differently the two outlines run there: 0 degrees is the "
                        "same "
                        "direction, 90 is across.",
                        "mod:compare:region:" + name);
                }
            ImGui::EndTable();
        }
    }
    // The legend of the picture's three colours.
    {
        const struct {
            const char* key;
            const char* label;
            ImU32 fallback;
        } legend[] = {{"modelOnly", "model only", IM_COL32(255, 145, 30, 255)},
                      {"referenceOnly", "reference only", IM_COL32(60, 150, 255, 255)},
                      {"both", "both", IM_COL32(205, 208, 214, 255)}};
        for (std::size_t i = 0; i < 3; ++i) {
            if (i > 0) ImGui::SameLine();
            const ImVec2 p = ImGui::GetCursorScreenPos();
            const float sq = ImGui::GetTextLineHeight();
            ImGui::GetWindowDrawList()->AddRectFilled(p, ImVec2(p.x + sq, p.y + sq),
                                                      colour_of(r, legend[i].key, legend[i].fallback));
            ImGui::Dummy(ImVec2(sq, sq));
            ImGui::SameLine(0, 4);
            ImGui::TextUnformatted(legend[i].label);
            ImGui::SameLine(0, 14);
        }
        ImGui::NewLine();
        at_track("mod:compare:legend");
    }
    if (u.comparePic.view) {
        const float w = float(u.comparePic.w), h = float(u.comparePic.h);
        const float scale = std::min(1.0f, ImGui::GetContentRegionAvail().x / std::max(w, 1.0f));
        ImGui::Image(ImTextureRef(ImTextureID(ui::texture_from_view(u.comparePic.view, true))),
                     ImVec2(w * scale, h * scale));
        at_track("mod:compare:picture");
        if (ImGui::IsItemHovered())
            ImGui::SetTooltip(
                "Where the two silhouettes differ, both scaled to one height and centred: orange only the "
                "model covers, blue only the reference, light grey both.");
    }
    if (r.contains("nextSteps") && r["nextSteps"].is_array())
        for (const Json& step : r["nextSteps"]) {
            if (!step.is_string()) continue;
            const std::string text = step.get<std::string>();
            if (text.rfind("Pass `out`", 0) == 0) continue;  // the panel keeps no file
            ImGui::Bullet();
            ImGui::TextWrapped("%s", text.c_str());
        }
    ImGui::EndChild();
}

// ------------------------------------------------------------------------------------------------------------------ run --
void Editor::modeler_start_compare(ModelerModel& m) {
    ModelerUi& u = modeler_;
    if (!engine_ || u.compareRunning || modelerCompareJob_.running() || !m.is_open() || !m.valid()) return;
    ModelerUi::CompareChoice& choice = u.compareChoice[m.path()];
    if (choice.image.empty()) return;
    choice.view = std::clamp(choice.view, 0, kViewCount - 1);
    u.compareDoc = m.path();
    u.compareImage = choice.image;
    u.compareView = kViewNames[choice.view];
    u.compareRev = m.doc_revision();
    u.compareResult = Json();
    u.compareBad = false;
    u.compareMessage = "Comparing " + u.compareDoc + " with " + u.compareImage + "...";
    u.compareRunning = true;
    const Json args = Json::object({{"path", u.compareDoc}, {"image", u.compareImage}, {"view", u.compareView}});
    if (!modelerCompareJob_.start(stdfs::path(projectDir_), "model.compare_reference", args, kCompareTimeoutSeconds)) {
        u.compareRunning = false;
        u.compareBad = true;
        u.compareMessage = "The comparison could not start (another command was still running).";
        ++u.compareCount;
    }
}

void Editor::modeler_cancel_compare() {
    modelerCompareJob_.cancel();
    modelerCompareJob_.wait();
    (void)modelerCompareJob_.take_result();
    ModelerUi& u = modeler_;
    u.compareRunning = false;
    u.compareMessage.clear();
    u.compareResult = Json();
}

void Editor::modeler_poll_compare() {
    ModelerUi& u = modeler_;
    if (!u.compareRunning) return;
    std::optional<ChildCommandOutcome> done = modelerCompareJob_.take_result();
    if (!done) return;
    u.compareRunning = false;
    ++u.compareCount;
    if (done->cancelled) {
        // The killed child may have left its temporary frame_N_compare.png in .factoria/screenshots: the outcome of a cancelled run
        // carries no output, so the name is unknown here; the file is an engine-named screenshot that prune_screenshots removes when
        // a project opens (screenshot_files.h).
        u.compareBad = false;
        u.compareMessage = "Cancelled: nothing was measured.";
        return;
    }
    if (!done->ok) {
        u.compareBad = true;
        u.compareMessage =
            "Could not compare: " + done->error + (done->hint.empty() ? std::string() : " " + done->hint);
        return;
    }
    u.compareBad = false;
    u.compareMessage.clear();
    // The numbers are new: the old difference picture goes first, so a picture that fails to load below never shows beside them.
    if (u.comparePic.image || u.comparePic.view)
        u.graveyard.push_back({u.comparePic.image, u.comparePic.view, uiFrame_});
    u.comparePic = ModelerUi::Texture();
    u.compareResult = done->value;
    // The difference picture is a temporary file the child wrote: read it, then remove it.
    const Json image = done->value.contains("$image") ? done->value["$image"] : Json();
    u.compareResult.erase("$image");
    if (!image.is_object() || !image.contains("path") || !image["path"].is_string()) {
        u.compareBad = true;
        u.compareMessage = "The command returned no difference picture; the numbers are shown without it.";
        return;
    }
    const stdfs::path file =
        fs::path_from_utf8(image["path"].get<std::string>());  // UTF-8 text: the child wrote it with path_to_utf8
    std::vector<std::uint8_t> bytes;
    {
        std::ifstream in(file, std::ios::binary);
        bytes.assign(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    if (image.value("temporary", false)) {
        std::error_code ec;
        stdfs::remove(file, ec);
    }
    auto img = decode_image(bytes.data(), bytes.size(), import_limits(), "the difference picture");
    if (!img.ok()) {
        u.compareBad = true;
        u.compareMessage =
            "Cannot read the difference picture (" + img.error().message + "); the numbers are shown without it.";
        return;
    }
    ModelerUi::Texture t;
    if (img->empty() || !ui::make_texture(img->width, img->height, img->rgba.data(), t.image, t.view)) {
        u.compareBad = true;
        u.compareMessage = "Cannot show the difference picture (no graphics device); the numbers are shown without it.";
        return;
    }
    t.w = img->width;
    t.h = img->height;
    u.comparePic = t;
}

}  // namespace fa::editor
