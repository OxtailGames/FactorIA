// Project panel (View > Project): the project's files. A folder tree on the left, the files of the chosen folder on the right
// (thumbnails for pictures, a badge for the rest), a type filter and a search box. The listing is cached (project_browser_model.h)
// and rescanned on Refresh, when the window gains focus and after the editor writes or deletes a file; never per frame.
//
// Actions, all through the commands the AI uses: dragging a file (payload "FA_ASSET", the project-relative path) onto an
// Inspector asset field of the same type sets that field (inspector_panel.cpp) and a prefab onto the Viewport spawns it with
// scene.spawn (viewport.cpp, Editor::viewport_accept_drop); a double click opens a scene; the right-click menu reveals a file in
// the file manager, copies its path, regenerates it, runs an art action on it (project_browser_actions.cpp) or deletes it (fs.delete,
// after a confirmation).
#include <algorithm>
#include <cfloat>
#include <chrono>
#include <cmath>
#include <cstdio>

#include "editor_internal.h"
#include "imgui_internal.h"
#include "fa/runtime/project.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_graph.h"
#include "project_browser_model.h"
#include "sheet_preview_model.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

ImU32 badge_color(std::string_view type) {
    if (type == "audio") return IM_COL32(70, 120, 170, 255);
    if (type == "font") return IM_COL32(120, 100, 160, 255);
    if (type == "mesh") return IM_COL32(60, 140, 110, 255);
    if (type == "script") return IM_COL32(170, 140, 50, 255);
    if (type == "scene") return IM_COL32(170, 90, 70, 255);
    if (type == "prefab") return IM_COL32(70, 150, 190, 255);
    if (type == "material") return IM_COL32(160, 80, 140, 255);
    if (type == "vfx") return IM_COL32(200, 110, 60, 255);
    if (type == "daycycle") return IM_COL32(210, 160, 50, 255);
    if (type == "weather") return IM_COL32(90, 140, 200, 255);
    return IM_COL32(100, 100, 108, 255);
}

constexpr float kTileW = 84.0f, kThumb = 56.0f;

}  // namespace

void Editor::project_files_changed() {
    projBrowser_.stale = true;
    projBrowser_.recipesDirty = true;
    forget_script_check();  // the Export window's check of the scripts reads them again
}

void Editor::draw_project_panel() {
    // A newly shown panel joins the Console's tab bar instead of floating.
    if (ImGuiWindow* console = ImGui::FindWindowByName("Console"); console && console->DockId != 0)
        ImGui::SetNextWindowDockID(console->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(720, 240), ImGuiCond_FirstUseEver);
    if (!ImGui::Begin("Project", &showProject_)) {
        projBrowser_.windowFocused = false;
        ImGui::End();
        return;
    }
    ProjectBrowser& pb = projBrowser_;
    const bool focused = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
    if (focused && !pb.windowFocused)
        pb.stale = true;  // coming back to the panel: the files may have changed meanwhile
    pb.windowFocused = focused;
    if (pb.project != projectDir_) {  // another project
        pb = ProjectBrowser{};
        pb.project = projectDir_;
    }
    if (pb.stale || !pb.scanned) {
        pb.listing = scan_project(projectDir_);
        pb.tree = build_folder_tree(pb.listing);
        pb.stale = false;
        pb.scanned = true;
        pb.recipesLoaded = true;
        pb.recipesDirty = false;  // scan_project read the recipes too: the watcher must not rescan for the same write
        pb.inputsStamp = recipe_inputs_stamp(projectDir_, pb.listing);
        ++pb.scans;
        const bool known = pb.query.folder.empty() || std::find(pb.listing.folders.begin(), pb.listing.folders.end(),
                                                                pb.query.folder) != pb.listing.folders.end();
        if (!known) pb.query.folder.clear();
    }
    BrowserQuery& q = pb.query;

    // ---- toolbar
    if (ImGui::Button("Refresh")) pb.stale = true;
    at_track("proj:refresh");
    ImGui::SetItemTooltip("Read the project's files again (this also happens when the window gains focus and after the "
                          "editor writes or deletes a file)");
    ImGui::SameLine();
    {  // Regenerate: the selected made asset, else every stale one (assets.regenerate)
        const AssetRecipeStatus* sel = recipe_of_file(pb.listing, pb.selected);
        const std::vector<std::string> staleList = stale_assets(pb.listing);
        const bool canSel = sel && sel->missing.empty();
        ImGui::BeginDisabled(!canSel && staleList.empty());
        const std::string label = canSel ? "Regenerate" : "Regenerate stale (" + std::to_string(staleList.size()) + ")";
        if (ImGui::Button(label.c_str()))
            regenerate_assets(canSel ? Json::object({{"path", pb.selected}}) : Json::object({{"stale", true}}));
        ImGui::EndDisabled();
        at_track("proj:regenerate", canSel || !staleList.empty());
        ImGui::SetItemTooltip(
            "%s", canSel              ? "Make the selected asset again from its recipe (assets.regenerate)"
                  : staleList.empty() ? "Select a made asset (one with a recipe) to make it again; none is out of date"
                                      : "Make every out-of-date asset again (assets.regenerate {stale: true})");
    }
    ImGui::SameLine();
    ImGui::SetNextItemWidth(100);
    if (ImGui::BeginCombo("##projtype", q.type.c_str())) {
        for (const std::string& t : browser_type_filters()) {
            if (ImGui::Selectable(t.c_str(), t == q.type)) q.type = t;
            at_track("proj:type:" + t);
        }
        ImGui::EndCombo();
    }
    at_track("proj:type");
    ImGui::SetItemTooltip(
        "Show only files of this type (all, texture, audio, font, mesh, script, scene, prefab, material)");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(std::max(120.0f, std::min(260.0f, ImGui::GetContentRegionAvail().x - 290.0f)));
    ImGui::InputTextWithHint("##projsearch", pb.byMeaning ? "Describe it: a red potion..." : "Search...", &q.search);
    at_track("proj:search");
    ImGui::SetItemTooltip(
        "Case-insensitive part of a path; a search looks through the whole project, not only the chosen folder.\n"
        "With Meaning on, describe what the asset shows or sounds like (assets.search); it looks at the "
        "whole project, whatever folder is chosen.");
    ImGui::SameLine();
    ImGui::Checkbox("Meaning", &pb.byMeaning);
    at_track("proj:meaning");
    ImGui::SetItemTooltip(
        "Search by what a file shows or sounds like instead of by its path: \"a red potion\", \"footstep on "
        "gravel\", \"short loud sound\". It reads the names, tags and captions of assets.json and what "
        "the pictures, sounds and models are made of, and lists the best matches first with the reason.");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(84);
    static const char* sortNames[] = {"Name", "Type", "Size"};
    if (ImGui::BeginCombo("##projsort", sortNames[int(q.sort)])) {
        for (int i = 0; i < 3; ++i)
            if (ImGui::Selectable(sortNames[i], int(q.sort) == i)) q.sort = BrowserSort(i);
        ImGui::EndCombo();
    }
    ImGui::SetItemTooltip("Sort the files by name, type or size");
    ImGui::SameLine();
    ImGui::Checkbox("Desc", &q.descending);
    ImGui::SetItemTooltip("Reverse the order");

    // By meaning: one search at a time on its own thread, started a moment after the last key and again when the query, the type
    // or the listing changes; the answer shows when it is for what is typed now.
    const std::string meaningQuery(trim(q.search));
    const bool meaningOn = pb.byMeaning && !meaningQuery.empty();
    if (!meaningOn) {
        if (pb.meaningJob.valid()) pb.meaningJob.cancel();
        pb.meaningKey.clear();
        pb.meaningReady = false;
    } else {
        const std::string key = meaningQuery + '\x1f' + q.type + '\x1f' + std::to_string(pb.scans);
        if (key != pb.meaningKey) {
            pb.meaningKey = key;
            pb.meaningReady = false;
            pb.meaningStarted = false;
            pb.meaningJob.cancel();
            pb.meaningStart = ImGui::GetTime() + 0.2;
        }
        if (!pb.meaningStarted && ImGui::GetTime() >= pb.meaningStart) {
            pb.meaningStarted = true;
            pb.meaningJob.start(projectDir_, meaningQuery, q.type);
        } else if (!pb.meaningStarted) {
            wake_in(pb.meaningStart - ImGui::GetTime(), "search");  // the pause after the last key
        }
        if (pb.meaningJob.ready()) {
            MeaningResult got = pb.meaningJob.take();
            if (got.query == meaningQuery && got.type == q.type) {
                pb.meaning = std::move(got);
                pb.meaningReady = true;
            }
        }
    }
    const std::vector<std::size_t> shown = meaningOn ? std::vector<std::size_t>{} : query_files(pb.listing, q);
    ImGui::SameLine();
    if (!meaningOn) {
        ImGui::TextDisabled("%zu file%s%s", shown.size(), shown.size() == 1 ? "" : "s",
                            pb.listing.truncated ? " (list cut)" : "");
    } else if (!pb.meaningReady) {
        ImGui::TextDisabled("Searching...");
    } else if (!pb.meaning.error.empty()) {
        ImGui::TextDisabled("Cannot search: %s", pb.meaning.error.c_str());
    } else {
        ImGui::TextDisabled("%zu match%s%s", pb.meaning.matches, pb.meaning.matches == 1 ? "" : "es",
                            pb.meaning.pending > 0 ? " (some files not measured yet: search again)" : "");
    }

    // ---- folder tree | files
    const float treeW = std::clamp(ImGui::GetContentRegionAvail().x * 0.22f, 130.0f, 240.0f);
    ImGui::BeginChild("##projtree", ImVec2(treeW, 0), ImGuiChildFlags_Borders);
    auto draw_node = [&](auto&& self, const FolderNode& n, bool isRoot) -> void {
        ImGuiTreeNodeFlags fl = ImGuiTreeNodeFlags_OpenOnArrow | ImGuiTreeNodeFlags_SpanAvailWidth;
        if (n.children.empty()) fl |= ImGuiTreeNodeFlags_Leaf;
        if (isRoot) fl |= ImGuiTreeNodeFlags_DefaultOpen;
        if (n.path == q.folder) fl |= ImGuiTreeNodeFlags_Selected;
        const std::string label = (isRoot ? std::string("Project (all files)") : n.name) + "###dir:" + n.path;
        const bool open = ImGui::TreeNodeEx(label.c_str(), fl);
        at_track("proj:folder:" + n.path);
        if (ImGui::IsItemClicked() && !ImGui::IsItemToggledOpen()) q.folder = n.path;
        if (ImGui::IsItemHovered())
            ImGui::SetItemTooltip("%d file%s in it and below", n.fileCount, n.fileCount == 1 ? "" : "s");
        if (open) {
            for (const FolderNode& c : n.children) self(self, c, false);
            ImGui::TreePop();
        }
    };
    draw_node(draw_node, pb.tree, true);
    ImGui::EndChild();
    ImGui::SameLine();

    // A selected picture that has a `sheet` entry gets a preview strip under the files: its clips, played.
    std::shared_ptr<const assets::Sheet> previewSheet;
    if (!pb.selected.empty() && asset_type_of(pb.selected) == "texture") previewSheet = assets::sheet(pb.selected);
    const float previewH = previewSheet ? std::clamp(ImGui::GetContentRegionAvail().y * 0.55f, 96.0f, 150.0f) : 0.0f;
    if (!previewSheet) sheetPreviewFrame_ = -1;

    ImGui::BeginGroup();  // the files and the preview strip are the right-hand column, under the toolbar like the tree
    ImGui::BeginChild("##projfiles", ImVec2(0, -previewH), ImGuiChildFlags_Borders);
    if (meaningOn) {
        if (!pb.meaningReady) {
            ImGui::TextDisabled("Searching the project for \"%s\"...", meaningQuery.c_str());
        } else if (!pb.meaning.error.empty()) {
            ImGui::TextWrapped("%s", pb.meaning.error.c_str());
        } else if (pb.meaning.hits.empty()) {
            ImGui::TextDisabled(
                "Nothing matches \"%s\". Try other words: a colour, a thing, a mood, or how a sound is.",
                meaningQuery.c_str());
        } else {
            // Ranked rows: the picture, the path, the score with the reasons and the caption.
            const float rowH = kThumb + 8.0f;
            ImGuiListClipper clip;
            clip.Begin(int(pb.meaning.hits.size()), rowH + ImGui::GetStyle().ItemSpacing.y);
            while (clip.Step())
                for (int i = clip.DisplayStart; i < clip.DisplayEnd; ++i)
                    draw_project_tile(pb.meaning.hits[std::size_t(i)].file, ImVec2(0, rowH),
                                      &pb.meaning.hits[std::size_t(i)]);
        }
    } else if (shown.empty()) {
        ImGui::TextDisabled(pb.listing.files.empty() ? "The project has no files yet." : "No file matches the filter.");
    } else {
        const float availW = ImGui::GetContentRegionAvail().x;
        const int cols = std::max(1, int(availW / kTileW));
        const int rows = int((shown.size() + std::size_t(cols) - 1) / std::size_t(cols));
        const float tileH = kThumb + ImGui::GetTextLineHeight() + 12.0f;
        ImGuiListClipper clip;
        clip.Begin(rows, tileH + ImGui::GetStyle().ItemSpacing.y);
        while (clip.Step()) {
            for (int row = clip.DisplayStart; row < clip.DisplayEnd; ++row) {
                for (int col = 0; col < cols; ++col) {
                    const std::size_t idx = std::size_t(row) * std::size_t(cols) + std::size_t(col);
                    if (idx >= shown.size()) break;
                    if (col > 0) ImGui::SameLine();
                    draw_project_tile(pb.listing.files[shown[idx]],
                                      ImVec2(kTileW - ImGui::GetStyle().ItemSpacing.x, tileH));
                }
            }
        }
    }
    ImGui::EndChild();
    if (previewSheet) draw_sheet_preview(pb.selected, *previewSheet, previewH);
    ImGui::EndGroup();

    // ---- delete confirmation (the right-click menu asks for it)
    if (!pb.deleteAsk.empty() && !ImGui::IsPopupOpen("Delete file?")) ImGui::OpenPopup("Delete file?");
    if (ImGui::BeginPopupModal("Delete file?", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::Text("Delete '%s'?", pb.deleteAsk.c_str());
        ImGui::TextColored(kStatusFailed,
                           "The file is removed from disk (fs.delete). This cannot be undone with Ctrl+Z.");
        if (pb.deleteAsk == scenePath_) ImGui::TextColored(kStatusWarn, "This is the scene that is open now.");
        // What would point nowhere (project.graph): scanned off the UI thread, shown when it is ready.
        if (pb.deleteGraphFor != pb.deleteAsk) {  // start() drops the scan of an older file
            pb.deleteGraphFor = pb.deleteAsk;
            pb.deleteBreaksReady = false;
            pb.deleteJob.start(projectDir_, pb.deleteAsk);
        }
        if (!pb.deleteBreaksReady && pb.deleteJob.ready()) {
            DeleteBreaks got = pb.deleteJob.take();
            if (got.path == pb.deleteAsk) {
                pb.deleteBreaks = std::move(got);
                pb.deleteBreaksReady = true;
            }
        }
        if (!pb.deleteBreaksReady) {
            ImGui::TextDisabled("Checking what uses it...");
        } else if (!pb.deleteBreaks.ok) {
            ImGui::TextDisabled("Could not check what uses it.");
        } else if (pb.deleteBreaks.lines.empty() && pb.deleteBreaks.weakLines.empty()) {
            ImGui::TextDisabled("Nothing in the project names it.");
        } else {
            // The assets.json lines only describe the file: they go under their own heading, after the references that break.
            std::vector<const std::string*> strong, weak;
            for (const std::string& line : pb.deleteBreaks.lines) strong.push_back(&line);
            for (const std::string& line : pb.deleteBreaks.weakLines) weak.push_back(&line);
            auto list = [&](const std::vector<const std::string*>& lines) {
                const std::size_t shown = std::min<std::size_t>(lines.size(), 10);
                for (std::size_t i = 0; i < shown; ++i) {
                    ImGui::Bullet();
                    ImGui::TextWrapped("%s", lines[i]->c_str());
                }
                if (lines.size() > shown) ImGui::TextDisabled("and %zu more", lines.size() - shown);
            };
            if (!strong.empty()) {
                ImGui::TextColored(kStatusWarn, "These references would point nowhere:");
                list(strong);
            }
            if (!weak.empty()) {
                ImGui::TextDisabled("assets.json also lists it:");
                list(weak);
            }
        }
        const bool cancel = ImGui::Button("Cancel", ImVec2(120, 0)) || ImGui::IsKeyPressed(ImGuiKey_Escape);
        at_track("proj:delete-cancel");
        ImGui::SetItemDefaultFocus();
        ImGui::SameLine();
        const bool confirmed = ImGui::Button("Delete", ImVec2(120, 0));
        at_track("proj:delete-confirm");
        if (confirmed) {
            std::string err;
            CommandResult r = edit_command("proj:delete", "fs.delete", Json::object({{"path", pb.deleteAsk}}), &err);
            if (!r.ok)
                notify("Could not delete " + pb.deleteAsk + ": " + err, 2);
            else
                notify("Deleted " + pb.deleteAsk);
            if (pb.selected == pb.deleteAsk) pb.selected.clear();
            pb.deleteAsk.clear();
            pb.deleteGraphFor.clear();
            pb.deleteJob.cancel();
            pb.stale = true;
            ImGui::CloseCurrentPopup();
        } else if (cancel) {
            pb.deleteAsk.clear();
            pb.deleteGraphFor.clear();
            pb.deleteJob.cancel();
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndPopup();
    }
    draw_browser_action_popup();
    ImGui::End();
}

// The strip under the Project panel for a selected sprite sheet: a menu of its clips ("(all frames)" first), the clip played the way
// a SpriteAnimator plays it (same fps, loop and pivot, the padding gutter skipped), the frame number and the pivot mark.
void Editor::draw_sheet_preview(const std::string& path, const assets::Sheet& sheet, float height) {
    if (path != sheetPreviewPath_) {  // another sheet: start with its first clip
        sheetPreviewPath_ = path;
        const std::vector<std::string> choices = sheet_preview_choices(sheet);
        sheetPreviewChoice_ = choices.size() > 1 ? choices[1] : std::string(kAllFrames);
        sheetPreviewStart_ = time_;
    }
    ImGui::BeginChild("##sheetpreview", ImVec2(0, height), ImGuiChildFlags_Borders);
    const TextureEntry* tex = texture_for(path);
    const float side = height - ImGui::GetStyle().WindowPadding.y * 2 - 4.0f;
    if (!tex || tex->w <= 0 || tex->h <= 0) {
        ImGui::TextDisabled("Cannot show %s.", path.c_str());
        ImGui::EndChild();
        return;
    }
    // The frame, on a dark square, scaled to fit.
    const SheetPreviewFrame fr =
        sheet_preview_frame(sheet, sheetPreviewChoice_, time_ - sheetPreviewStart_, tex->w, tex->h);
    sheetPreviewFrame_ = fr.frame;
    if (fr.steps > 1 && !fr.ended) preview_in(1.0 / 30.0);
    const ImVec2 p0 = ImGui::GetCursorScreenPos();
    const float s = std::min(side / std::max(1.0f, fr.rect.w), side / std::max(1.0f, fr.rect.h));
    const ImVec2 sz(fr.rect.w * s, fr.rect.h * s);
    ImDrawList* dl = ImGui::GetWindowDrawList();
    dl->AddRectFilled(p0, ImVec2(p0.x + side, p0.y + side), IM_COL32(40, 40, 46, 255), 3.0f);
    const ImVec2 a(p0.x + (side - sz.x) * 0.5f, p0.y + (side - sz.y) * 0.5f);
    dl->AddImage(ImTextureRef(ImTextureID(ui::texture_from_view(tex->view, true))), a, ImVec2(a.x + sz.x, a.y + sz.y),
                 ImVec2(fr.rect.x / float(tex->w), fr.rect.y / float(tex->h)),
                 ImVec2((fr.rect.x + fr.rect.w) / float(tex->w), (fr.rect.y + fr.rect.h) / float(tex->h)));
    dl->AddRect(a, ImVec2(a.x + sz.x, a.y + sz.y), IM_COL32(0, 220, 255, 140));
    const ImVec2 pv(a.x + fr.pivot.x * sz.x, a.y + fr.pivot.y * sz.y);
    dl->AddLine(ImVec2(pv.x - 5, pv.y), ImVec2(pv.x + 5, pv.y), IM_COL32(255, 60, 200, 255));
    dl->AddLine(ImVec2(pv.x, pv.y - 5), ImVec2(pv.x, pv.y + 5), IM_COL32(255, 60, 200, 255));
    ImGui::Dummy(ImVec2(side, side));
    ImGui::SameLine();
    ImGui::BeginGroup();
    ImGui::TextUnformatted(path.c_str());
    ImGui::SetNextItemWidth(160);
    if (ImGui::BeginCombo("##sheetclip", sheetPreviewChoice_.c_str())) {
        for (const std::string& c : sheet_preview_choices(sheet)) {
            if (ImGui::Selectable(c.c_str(), c == sheetPreviewChoice_)) {
                sheetPreviewChoice_ = c;
                sheetPreviewStart_ = time_;
            }
            at_track("sheet:choice:" + c);
        }
        ImGui::EndCombo();
    }
    at_track("sheet:clip");
    ImGui::SetItemTooltip(
        "The clip to play. The preview runs the way a SpriteAnimator with this clip would: its fps, loop and pivot.");
    ImGui::SameLine();
    if (ImGui::SmallButton("Restart")) sheetPreviewStart_ = time_;
    at_track("sheet:restart");
    ImGui::Text("frame %d (step %d of %d)%s", fr.frame, fr.step + 1, fr.steps, fr.ended ? ", ended" : "");
    ImGui::TextDisabled("%dx%d grid, frame %.0fx%.0f px, pivot [%.2f, %.2f] from the top-left", sheet.columns,
                        sheet.rows, fr.rect.w, fr.rect.h, fr.pivot.x, fr.pivot.y);
    ImGui::EndGroup();
    ImGui::EndChild();
}

void Editor::draw_project_tile(const BrowserFile& f, ImVec2 size, const MeaningHit* hit) {
    ProjectBrowser& pb = projBrowser_;
    ImGui::PushID(f.path.c_str());
    const ImVec2 p0 = ImGui::GetCursorScreenPos();
    if (hit) size.x = ImGui::GetContentRegionAvail().x;  // a result row spans the list
    const bool isSel = pb.selected == f.path;
    ImGui::Selectable("##tile", isSel, ImGuiSelectableFlags_AllowDoubleClick, size);
    at_track("proj:file:" + f.path);
    const bool hovered = ImGui::IsItemHovered();
    if (ImGui::IsItemClicked(ImGuiMouseButton_Left) || ImGui::IsItemClicked(ImGuiMouseButton_Right))
        pb.selected = f.path;

    // Drag: the payload is the project-relative path (Inspector asset fields and the Viewport accept it).
    if (ImGui::BeginDragDropSource(ImGuiDragDropFlags_None)) {
        ImGui::SetDragDropPayload(kAssetPayload, f.path.c_str(), f.path.size() + 1);
        ImGui::TextUnformatted(f.path.c_str());
        ImGui::TextDisabled("%s", f.type.c_str());
        ImGui::EndDragDropSource();
    }
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && f.type == "scene") {
        if (has_unsaved_scene())
            pendingScene_ = f.path;  // the "Unsaved changes" dialog asks first
        else
            open_scene(f.path);
    }
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".image.json"))
        open_image_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".svg"))
        open_vector_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) &&
        (ends_with(f.path, ".sfx.json") || ends_with(f.path, ".audio.json") || ends_with(f.path, ".wav") ||
         ends_with(f.path, ".ogg")))
        open_sound_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".song.json"))
        open_music_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && f.type == "vfx")
        open_particle_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".material.json") &&
        graph_file_has_graph(projectDir_, f.path))
        open_graph_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".timeline.json"))
        open_timeline_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".voxel.json"))
        open_voxel_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".level.json"))
        open_level_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".table.json"))
        open_table_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(to_lower(f.path), ".dialogue"))
        open_dialogue_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".model.json"))
        open_model_document(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".anim.json") &&
        anim3d_file_is_3d(projectDir_, f.path))
        open_anim3d_clip(f.path);
    if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && ends_with(f.path, ".animgraph.json"))
        open_anim_graph(f.path, "");
    const AssetRecipeStatus* recipe = recipe_of_file(pb.listing, f.path);
    if (hovered && !ImGui::IsMouseDragging(ImGuiMouseButton_Left)) {
        std::string made;
        if (recipe) {
            made = "\nMade by " + recipe->command;
            if (!recipe->missing.empty())
                made += ": input '" + recipe->missing.front() + "' is missing, so it cannot be made again";
            else if (recipe->stale())
                made += ": out of date ('" + recipe->changed.front() + "' changed). Right-click > Regenerate";
            else
                made += ": up to date";
        }
        ImGui::SetTooltip("%s\n%s, %s%s%s", f.path.c_str(), f.type.c_str(), size_text(f.size).c_str(),
                          f.type == "scene" || ends_with(f.path, ".image.json") || ends_with(f.path, ".svg")
                              ? "\nDouble-click to open"
                          : f.type == "prefab" ? "\nDrag onto the Viewport to spawn it"
                                               : "",
                          made.c_str());
    }

    // The thumbnail (pictures), or a badge with the extension.
    ImDrawList* dl = ImGui::GetWindowDrawList();
    const ImVec2 box0(hit ? p0.x + 3.0f : p0.x + (size.x - kThumb) * 0.5f, p0.y + 3.0f);
    const ImVec2 box1(box0.x + kThumb, box0.y + kThumb);
    const TextureEntry* tex = f.type == "texture" && f.size < 16u * 1024u * 1024u ? texture_for(f.path) : nullptr;
    if (tex && tex->w > 0 && tex->h > 0) {
        const float s = std::min(kThumb / float(tex->w), kThumb / float(tex->h));
        const ImVec2 sz(float(tex->w) * s, float(tex->h) * s);
        const ImVec2 a(box0.x + (kThumb - sz.x) * 0.5f, box0.y + (kThumb - sz.y) * 0.5f);
        dl->AddRectFilled(box0, box1, IM_COL32(40, 40, 46, 255), 3.0f);
        dl->AddImage(ImTextureRef(ImTextureID(ui::texture_from_view(tex->view, true))), a,
                     ImVec2(a.x + sz.x, a.y + sz.y));
    } else {
        dl->AddRectFilled(box0, box1, badge_color(f.type), 4.0f);
        const std::string badge = type_badge(f.path, f.type);
        const ImVec2 ts = ImGui::CalcTextSize(badge.c_str());
        dl->AddText(ImVec2(box0.x + (kThumb - ts.x) * 0.5f, box0.y + (kThumb - ts.y) * 0.5f),
                    IM_COL32(255, 255, 255, 235), badge.c_str());
    }
    if (recipe && (recipe->stale() ||
                   !recipe->missing.empty())) {  // the stale badge (orange) / missing input (red) on the corner
        const bool stale = recipe->stale();
        const char* txt = stale ? "stale" : "no src";
        const ImVec2 bs = ImGui::CalcTextSize(txt);
        const ImVec2 b0(box1.x - bs.x - 4.0f, box0.y), b1(box1.x + 2.0f, box0.y + bs.y + 2.0f);
        dl->AddRectFilled(b0, b1, stale ? IM_COL32(220, 130, 20, 255) : IM_COL32(190, 50, 50, 255), 3.0f);
        dl->AddText(ImVec2(b0.x + 2.0f, b0.y + 1.0f), IM_COL32(255, 255, 255, 255), txt);
    }
    if (hit) {  // a search result: the path, the score with what matched, the caption
        const float x = box1.x + 8.0f, lh = ImGui::GetTextLineHeight() + 2.0f;
        dl->PushClipRect(ImVec2(x, p0.y), ImVec2(p0.x + size.x, p0.y + size.y), true);
        dl->AddText(ImVec2(x, p0.y + 3.0f), ImGui::GetColorU32(ImGuiCol_Text), f.path.c_str());
        char score[32];
        std::snprintf(score, sizeof score, "%.1f  ", hit->score);
        const std::string line = score + hit->why;
        dl->AddText(ImVec2(x, p0.y + 3.0f + lh), ImGui::GetColorU32(ImGuiCol_TextDisabled), line.c_str());
        if (!hit->caption.empty())
            dl->AddText(ImVec2(x, p0.y + 3.0f + 2.0f * lh), ImGui::GetColorU32(ImGuiCol_TextDisabled),
                        hit->caption.c_str());
        dl->PopClipRect();
    } else {
        // The name under it, cut to the tile (the tooltip has the whole path).
        const std::string name = file_name_of(f.path);
        const ImVec2 lp(p0.x + 2.0f, box1.y + 3.0f);
        dl->PushClipRect(ImVec2(p0.x, lp.y), ImVec2(p0.x + size.x, p0.y + size.y), true);
        const ImVec2 ts = ImGui::CalcTextSize(name.c_str());
        dl->AddText(ImVec2(ts.x < size.x - 4.0f ? p0.x + (size.x - ts.x) * 0.5f : lp.x, lp.y),
                    ImGui::GetColorU32(ImGuiCol_Text), name.c_str());
        dl->PopClipRect();
    }

    if (ImGui::BeginPopupContextItem("##ctx")) {
        pb.selected = f.path;
        const std::string reveal = std::string("Show in ") + file_manager_name();
        if (ImGui::MenuItem(reveal.c_str())) {
            const std::string err = reveal_in_file_manager(projectDir_ + "/" + f.path);
            if (!err.empty()) notify(err, 1);
        }
        at_track("proj:ctx:reveal");
        if (ImGui::MenuItem("Copy path")) ImGui::SetClipboardText(f.path.c_str());
        at_track("proj:ctx:copy");
        if (recipe) {
            ImGui::BeginDisabled(!recipe->missing.empty());
            if (ImGui::MenuItem("Regenerate")) regenerate_assets(Json::object({{"path", f.path}}));
            ImGui::EndDisabled();
            at_track("proj:ctx:regenerate", recipe->missing.empty());
            if (!recipe->missing.empty() && ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip("Input '%s' no longer exists: restore it, or run %s again with the new path.",
                                  recipe->missing.front().c_str(), recipe->command.c_str());
        }
        // The art actions of this file type (project_browser_actions.cpp): each opens a popup with the command's options.
        for (const BrowserAction act : browser_actions(f.path)) {
            if (ImGui::MenuItem(browser_action_label(act), nullptr, false, !browserAct_.running))
                open_browser_action(act, f.path);
            at_track(std::string("proj:ctx:") + browser_action_track(act), !browserAct_.running);
        }
        if (f.type == "texture") {
            if (ImGui::MenuItem("Check art")) open_art_check(f.path);
            at_track("proj:ctx:checkart");
        }
        ImGui::Separator();
        if (ImGui::MenuItem("Delete...")) pb.deleteAsk = f.path;
        at_track("proj:ctx:delete");
        ImGui::EndPopup();
    }
    ImGui::PopID();
}

// A file dragged over the Viewport (viewport.cpp calls this right after the viewport's hit item; `design` is the mouse in design
// pixels). A prefab dropped here becomes an entity with scene.spawn {prefab, position} and a geometry cache (.fageo) an entity
// with a GeometryCache that plays it: in 2D at the world point under the mouse on the z = 0 plane, in 3D where the mouse ray
// meets the ground (y = 0), else 10 units in front of the camera. It is selected. Other file types are refused (the tooltip
// says so).
void Editor::viewport_accept_drop(Renderer& r, Vec2 design) {
    if (!ImGui::BeginDragDropTarget()) return;
    const ImGuiPayload* live = ImGui::GetDragDropPayload();
    if (live && live->IsDataType(kAssetPayload) && live->Data) {
        const std::string path(static_cast<const char*>(live->Data));
        const std::string type = asset_type_of(path);
        if (type != "prefab" && type != "geometryCache") {
            ImGui::SetTooltip(
                "Only prefabs (.prefab.json) and geometry caches (.fageo) can be dropped on the Viewport");
        } else if (const ImGuiPayload* got = ImGui::AcceptDragDropPayload(kAssetPayload)) {
            (void)got;
            Json pos;
            if (view_is_flat()) {
                const Vec3 wp = r.view_screen_to_world(design, 0.0f);
                pos = Json::array({wp.x, wp.y});
            } else {
                Vec3 o, d;
                r.view_screen_ray(design, o, d);
                const Vec3 wp = drop_point_3d(o, d);
                pos = Json::array({wp.x, wp.y, wp.z});
            }
            Json args = Json::object({{"prefab", path}, {"position", pos}});
            if (type == "geometryCache") {
                const std::size_t slash = path.find_last_of('/');
                const std::string file = slash == std::string::npos ? path : path.substr(slash + 1);
                args =
                    Json::object({{"name", file.substr(0, file.find_last_of('.'))},
                                  {"position", pos},
                                  {"components", Json::object({{"GeometryCache", Json::object({{"cache", path}})}})}});
            }
            std::string err;
            CommandResult res = edit_command("proj:spawn:" + std::to_string(uiFrame_), "scene.spawn", args, &err);
            if (!res.ok)
                notify("Could not spawn " + path + ": " + err, 2);
            else
                select_id(res.result.value("id", std::string()));
        }
    }
    ImGui::EndDragDropTarget();
}

// ------------------------------------------------------------------------------------------------ recipes (assets.regenerate)
// Runs assets.regenerate and says what it did: one toast with the count, or the first failure. The panel rescans afterwards.
void Editor::regenerate_assets(const Json& args) {
    std::string err;
    const CommandResult r = edit_command("proj:regen", "assets.regenerate", args, &err);
    ProjectBrowser& pb = projBrowser_;
    pb.stale = true;
    pb.listing.recipes = asset_recipe_statuses(projectDir_);  // the recipes now hold the new hashes
    pb.inputsStamp = recipe_inputs_stamp(projectDir_, pb.listing);
    if (!r.ok) {
        pb.regenerateError = err;
        notify("Could not regenerate: " + err, 2);
        return;
    }
    pb.regenerateError.clear();
    const Json& v = r.result;
    const std::size_t done = v.contains("regenerated") && v["regenerated"].is_array() ? v["regenerated"].size() : 0;
    const std::size_t failed = v.contains("failed") && v["failed"].is_array() ? v["failed"].size() : 0;
    if (failed) {
        std::string first = v["failed"][0].is_object() && v["failed"][0].contains("error")
                                ? v["failed"][0]["error"].value("message", "")
                                : "";
        pb.regenerateError = first;
        notify("Regenerated " + std::to_string(done) + ", " + std::to_string(failed) + " failed: " + first, 2);
    } else {
        notify(done == 0 ? "Nothing to regenerate."
                         : "Regenerated " + std::to_string(done) + " asset" + (done == 1 ? "" : "s") + ".");
    }
}

// Every second: has a recipe input changed on disk (a source .svg or .anim.js saved)? Then the check is read again and the
// panel rescans. Cheap: a stat per input; the hashes are read only when the stamp changed.
void Editor::poll_recipe_sources() {
    ProjectBrowser& pb = projBrowser_;
    if (!engine_ || projectDir_.empty()) return;
    if (pb.project != projectDir_) {
        pb = ProjectBrowser{};
        pb.project = projectDir_;
    }
    if (!files_due(pb.inputsPolled, pb.inputsSeen, 1.0)) return;
    if (pb.inputsStamp.empty() && !pb.recipesLoaded) {
        pb.listing.recipes = asset_recipe_statuses(projectDir_);
        pb.inputsStamp = recipe_inputs_stamp(projectDir_, pb.listing);
        pb.recipesLoaded = true;
        return;
    }
    // The editor or an AI wrote files (pb.stale), or a source was saved from outside (its stamp changed): read the check again.
    const std::string stamp = recipe_inputs_stamp(projectDir_, pb.listing);
    if (stamp == pb.inputsStamp && !pb.recipesDirty) return;
    pb.recipesDirty = false;
    pb.listing.recipes = asset_recipe_statuses(projectDir_);
    pb.inputsStamp = recipe_inputs_stamp(projectDir_, pb.listing);
    pb.stale = true;
}

void Editor::draw_recipe_notice() {
    ProjectBrowser& pb = projBrowser_;
    if (!engine_ || pb.project != projectDir_) return;
    const std::vector<std::string> list = stale_assets(pb.listing);
    std::string joined;
    for (const std::string& p : list) joined += p + ";";
    if (list.empty() || joined == pb.offeredStale) return;
    ImGuiViewport* vp = ImGui::GetMainViewport();
    const float lift = disk_update_due() ? 84.0f : 34.0f;
    ImGui::SetNextWindowPos(ImVec2(vp->WorkPos.x + vp->WorkSize.x * 0.5f, vp->WorkPos.y + vp->WorkSize.y - lift),
                            ImGuiCond_Always, ImVec2(0.5f, 1.0f));
    ImGui::SetNextWindowBgAlpha(0.96f);
    ImGui::PushStyleColor(ImGuiCol_Border, ImVec4(0.86f, 0.51f, 0.08f, 1));
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 1.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(12, 8));
    ImGui::Begin("##recipenotice", nullptr,
                 ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings |
                     ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoDocking);
    ImGui::PushTextWrapPos(560);
    ImGui::Text("%zu asset%s out of date: a source they were made from changed (%s%s).", list.size(),
                list.size() == 1 ? " is" : "s are", list.front().c_str(), list.size() > 1 ? ", ..." : "");
    ImGui::PopTextWrapPos();
    at_track("recipe:notice");
    if (ImGui::Button("Regenerate", ImVec2(110, 0))) regenerate_assets(Json::object({{"stale", true}}));
    at_track("recipe:regenerate");
    ImGui::SameLine();
    if (ImGui::Button("Not now", ImVec2(110, 0)))
        pb.offeredStale = joined;  // quiet until the list of stale assets changes
    at_track("recipe:notnow");
    ImGui::End();
    ImGui::PopStyleVar(2);
    ImGui::PopStyleColor();
}

}  // namespace fa::editor
