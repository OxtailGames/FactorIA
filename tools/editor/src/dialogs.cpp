// Project dialog (open / new from template), validation report, docs viewer, toasts and the update popup.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <filesystem>

#include "fa/core/engine_version.h"
#include "editor_internal.h"
#include "imgui_internal.h"
#include "fa/core/fs.h"
#include "fa/platform/app.h"
#include "fa/tooling/project_trust.h"
#include "sokol_app.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

static void scan_projects(std::vector<std::string>& out) {
    out.clear();
    std::error_code ec;
    // The current folder: itself a project, or holding projects (here or in an examples/ folder of a clone of the
    // repository). The downloaded examples are in the Examples tab, not in a folder this scans.
    const stdfs::path root = stdfs::current_path(ec);
    if (!stdfs::exists(root / kProjectFileName, ec)) {
        for (auto sub : {root, root / "examples"}) {
            if (!stdfs::is_directory(sub, ec)) continue;
            int n = 0;
            for (auto& d : stdfs::directory_iterator(sub, ec)) {
                if (++n > 200) break;
                if (d.is_directory(ec) && stdfs::exists(d.path() / kProjectFileName, ec))
                    out.push_back(fs::path_to_utf8(d.path()));
            }
        }
    } else {
        out.push_back(fs::path_to_utf8(root));
    }
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
}

// Deletes a project folder from disk. Only a folder with factoria.json: a typed path cannot wipe anything else. Returns
// "" or what went wrong.
static std::string delete_project_folder(const std::string& dir) {
    std::error_code ec;
    if (!stdfs::exists(fs::path_from_utf8(dir) / kProjectFileName, ec))
        return "'" + dir + "' is not a FactorIA project (no " + std::string(kProjectFileName) +
               "); nothing was deleted.";
    if (fs::remove_tree(fs::path_from_utf8(dir), ec) == static_cast<std::uintmax_t>(-1) || ec) {
        // Read-only files (a .git folder's objects) stop remove_all on Windows: make them writable and try again.
        std::error_code ec2;
        for (auto it = stdfs::recursive_directory_iterator(dir, ec2);
             !ec2 && it != stdfs::recursive_directory_iterator(); it.increment(ec2))
            stdfs::permissions(it->path(), stdfs::perms::owner_write, stdfs::perm_options::add, ec2);
        ec.clear();
        fs::remove_tree(fs::path_from_utf8(dir), ec);
    }
    if (ec)
        return "Could not delete everything in '" + dir + "': " + ec.message() +
               ". Close the programs using files in it (a terminal, an editor, the game) and delete it again.";
    return {};
}

// ---- the Examples tab (examples_browser.h) -----------------------------------------------------------------------------------

SetupContext Editor::make_examples_context() { return examples_context(); }

void Editor::close_examples_tab() {
    examples_.close();
    dlgExampleSel_.clear();
    dlgExampleNameKey_.clear();
    dlgExampleNameEdited_ = false;
    dlgExampleError_.clear();
}

void Editor::poll_examples_tab() {
    examples_.poll();
    if (auto done = examples_.take_created()) {
        if (done->ok) {
            dlgExampleError_.clear();
            dlgError_.clear();
            open_project(done->dir);  // as New project does
        } else if (done->cancelled) {
            dlgExampleError_ = "Cancelled: no project was created.";
        } else {
            dlgExampleError_ = done->error + (done->hint.empty() ? "" : "\n" + done->hint);
        }
    }
}

void Editor::draw_examples_tab() {
    constexpr float kWidth = 596.0f;  // the content width of the window (620 minus its padding)
    const ImVec4 red(1, 0.45f, 0.4f, 1), green(0.45f, 0.85f, 0.5f, 1);
    examples_.show(make_examples_context());  // the saved list now, the refresh on a worker thread
    const bool loading = examples_.loading();
    const bool creating = examples_.creating();
    const std::optional<ExamplesList>& list = examples_.list();

    ImGui::PushTextWrapPos(ImGui::GetCursorPosX() + kWidth);
    // What the list is and where it came from.
    bool retry = false;
    if (list && !examples_.error().empty()) {
        ImGui::TextColored(red, "%s", examples_.error().c_str());
        retry = true;
    }
    if (list) {
        if (loading)
            ImGui::TextDisabled("Example games of FactorIA %s: the saved list, checking for the current one...",
                                list->manifest.engineVersion.c_str());
        else if (!list->stale)
            ImGui::TextDisabled("Example games of FactorIA %s. A game is downloaded when you create a project from it.",
                                list->manifest.engineVersion.c_str());
        if (!loading && list->stale) {
            ImGui::TextColored(ImVec4(1, 0.8f, 0.35f, 1), "Showing the saved list: %s", list->staleReason.c_str());
            at_track("examples:stale");
            retry = true;
        }
    } else if (loading) {
        ImGui::TextDisabled("Loading the list of example games...");
        at_track("examples:loading");
    } else if (!examples_.error().empty()) {
        ImGui::TextColored(red, "%s", examples_.error().c_str());
        at_track("examples:error");
        if (!examples_.hint().empty()) ImGui::TextWrapped("%s", examples_.hint().c_str());
        retry = true;
    }
    ImGui::PopTextWrapPos();
    if (retry) {
        ImGui::BeginDisabled(loading);
        if (ImGui::Button("Retry")) examples_.refresh(make_examples_context());
        at_track("examples:retry", !loading);
        ImGui::EndDisabled();
        ImGui::SetItemTooltip("Download the list of example games again.");
    }

    // The games.
    const float listH = std::clamp(ImGui::GetMainViewport()->Size.y * 0.22f, 130.0f, 220.0f);
    if (list) {
        if (!dlgExampleSel_.empty() && !list->manifest.find(dlgExampleSel_).ok()) dlgExampleSel_.clear();
        if (ImGui::BeginChild("##examples", ImVec2(kWidth, listH), ImGuiChildFlags_Borders)) {
            for (const ExampleInfo& ex : list->manifest.examples) {
                const bool downloaded =
                    std::find(list->downloaded.begin(), list->downloaded.end(), ex.name) != list->downloaded.end();
                ImGui::PushID(ex.name.c_str());
                // The text on top of the row's highlight: the highlight (a Selectable over the group's rectangle) is drawn
                // first, in the channel behind.
                ImDrawList* dl = ImGui::GetWindowDrawList();
                dl->ChannelsSplit(2);
                dl->ChannelsSetCurrent(1);
                const float x0 = ImGui::GetCursorPosX();
                const float w = ImGui::GetContentRegionAvail().x;
                ImGui::BeginGroup();
                ImGui::TextUnformatted(ex.title.c_str());
                const std::string size = example_size_text(ex.size);
                const char* mark = "downloaded";
                const float rw =
                    ImGui::CalcTextSize(size.c_str()).x + (downloaded ? ImGui::CalcTextSize(mark).x + 12 : 0);
                ImGui::SameLine(x0 + std::max(w - rw - 4.0f, 100.0f));
                if (downloaded) {
                    ImGui::TextColored(green, "%s", mark);
                    ImGui::SameLine();
                }
                ImGui::TextDisabled("%s", size.c_str());
                ImGui::PushTextWrapPos(0.0f);
                ImGui::TextWrapped("%s", ex.shows.c_str());
                const std::string readFirst = example_read_first_text(ex.readFirst);
                if (!readFirst.empty()) ImGui::TextDisabled("Read first: %s", readFirst.c_str());
                ImGui::PopTextWrapPos();
                ImGui::EndGroup();
                const ImVec2 mn = ImGui::GetItemRectMin(), mx = ImGui::GetItemRectMax();
                ImGui::SetCursorScreenPos(mn);
                dl->ChannelsSetCurrent(0);
                if (ImGui::Selectable("##row", dlgExampleSel_ == ex.name, 0, ImVec2(0, mx.y - mn.y))) {
                    dlgExampleSel_ = ex.name;
                    dlgExampleNameEdited_ = false;
                    dlgExampleNameKey_.clear();
                    dlgExampleError_.clear();
                }
                at_track("examples:row:" + ex.name);
                dl->ChannelsMerge();
                if (ImGui::BeginItemTooltip()) {
                    ImGui::Text("%s", ex.title.c_str());
                    for (const std::string& d : ex.readFirst) ImGui::BulletText("%s", d.c_str());
                    ImGui::EndTooltip();
                }
                ImGui::PopID();
                ImGui::Spacing();
            }
        }
        ImGui::EndChild();
    } else {
        ImGui::Dummy(ImVec2(kWidth, 4));
    }

    // Create: the folder like New project's (<Folder>/<Name>, Folder shared with it), then the download on a worker thread.
    const ExampleInfo* picked = nullptr;
    if (list)
        for (const ExampleInfo& ex : list->manifest.examples)
            if (ex.name == dlgExampleSel_) picked = &ex;
    if (picked) {
        const std::string key = picked->name + "|" + dlgNewParent_;
        if (key != dlgExampleNameKey_) {
            dlgExampleNameKey_ = key;
            if (!dlgExampleNameEdited_)
                dlgExampleName_ = example_folder_name(picked->name, fs::path_from_utf8(dlgNewParent_));
        }
        ImGui::BeginDisabled(creating);
        ImGui::SetNextItemWidth(220);
        if (ImGui::InputText("Name##example", &dlgExampleName_)) dlgExampleNameEdited_ = true;
        at_track("examples:name");
        ImGui::SetNextItemWidth(-150);
        if (ImGui::InputText("Folder##example", &dlgNewParent_)) dlgExampleNameKey_.clear();
        ImGui::SetItemTooltip("The project is created in <folder>/<name>");
        ImGui::SameLine();
        if (ImGui::Button("Browse...##example", ImVec2(80, 0))) {
            std::string p = pick_folder("Folder for the new project", dlgNewParent_);
            if (!p.empty()) dlgNewParent_ = p;
        }
        ImGui::EndDisabled();
        const std::string problem = example_target_problem(dlgNewParent_, dlgExampleName_);
        if (!problem.empty()) {
            ImGui::PushTextWrapPos(ImGui::GetCursorPosX() + kWidth);
            ImGui::TextColored(red, "%s", problem.c_str());
            ImGui::PopTextWrapPos();
        }
        ImGui::BeginDisabled(creating || !problem.empty());
        if (ImGui::Button("Create project##example")) {
            dlgExampleError_.clear();
            const std::string target =
                fs::path_to_utf8(fs::path_from_utf8(dlgNewParent_) / fs::path_from_utf8(dlgExampleName_));
            ScaffoldOptions so;
            so.name = dlgExampleName_;
            examples_.create(make_examples_context(), picked->name, target, so);
        }
        at_track("examples:create", !creating && problem.empty());
        ImGui::EndDisabled();
        ImGui::SetItemTooltip(
            "Downloads %s (%s; nothing if it was downloaded before), checks it and creates the project in "
            "<folder>/<name>, then opens it.",
            picked->title.c_str(), example_size_text(picked->size).c_str());
    } else if (list) {
        ImGui::TextDisabled("Pick a game to create a project from it.");
    }
    if (creating) {
        const int dots = int(std::fmod(time_ * 3.0, 4.0));
        ImGui::Text("%s the project from %s%.*s", examples_.cancelling() ? "Cancelling" : "Creating",
                    examples_.creating_example().c_str(), dots, "...");
        const double fraction = examples_.fraction();
        char overlay[16] = {};
        if (fraction >= 0.0) std::snprintf(overlay, sizeof overlay, "%d%%", int(fraction * 100.0 + 0.5));
        wake_in(0.1, "examples");
        ImGui::ProgressBar(fraction >= 0.0 ? float(fraction) : float(-1.0 * ImGui::GetTime()), ImVec2(kWidth, 0),
                           fraction >= 0.0 ? overlay : "working...");
        at_track("examples:progress");
        const std::string line = examples_.progress_line();
        if (!line.empty()) ImGui::TextDisabled("%s", line.c_str());
        ImGui::BeginDisabled(examples_.cancelling());
        if (ImGui::Button("Cancel##example")) examples_.cancel_create();
        at_track("examples:cancel", !examples_.cancelling());
        ImGui::EndDisabled();
        ImGui::SetItemTooltip("Stops the download; nothing is created.");
    }
    if (!dlgExampleError_.empty()) {
        ImGui::PushTextWrapPos(ImGui::GetCursorPosX() + kWidth);
        ImGui::TextColored(red, "%s", dlgExampleError_.c_str());
        at_track("examples:create-error");
        ImGui::PopTextWrapPos();
    }
}

void Editor::draw_project_dialog() {
    const bool forced = !engine_;
    if (!showProjectDialog_ && !forced) {
        close_examples_tab();  // a refresh or a create still running is cancelled and its result ignored
        wall_release_textures();
        return;
    }
    if (forced) showProjectDialog_ = true;
    poll_examples_tab();
    if (forced && welcome_settings_open()) return;  // Settings has the window until Back
    if (!dlgScanned_) {
        dlgScanned_ = true;
        scan_projects(detectedProjects_);
        std::error_code ec;
        // New projects go to Documents by default, not to the working directory (factoria's own folder when the
        // editor was started from Explorer).
        if (std::string h = home_dir(); dlgNewParent_.empty()) {
            stdfs::path docs = fs::path_from_utf8(h) / "Documents";
            dlgNewParent_ = !h.empty() && stdfs::is_directory(docs, ec) ? fs::path_to_utf8(docs)
                                                                        : fs::path_to_utf8(stdfs::current_path(ec));
        }
        if (dlgOpenPath_.empty() && !recentProjects_.empty()) dlgOpenPath_ = recentProjects_.front();
        wallStale_ = true;
        rebuild_wall();
        dlgSelectTab_ =
            wall_.empty() ? 1 : 0;  // nothing to show yet: start on Projects (open, new) instead of an empty wall
    }
    ImGuiViewport* vp = ImGui::GetMainViewport();
    ImGui::SetNextWindowPos(vp->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    ImGui::SetNextWindowSize(ImVec2(620, 0), ImGuiCond_Appearing);
    bool open = true;
    ImGuiWindowFlags flags =
        ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoSavedSettings;
    if (!ImGui::Begin(forced ? "Welcome to FactorIA###projectdlg" : "Open or create a project###projectdlg",
                      forced ? nullptr : &open, flags)) {
        ImGui::End();
        if (!open) showProjectDialog_ = false;
        return;
    }
    if (forced) {
        ImGui::TextWrapped("No project is open. Open an existing FactorIA project folder (it contains factoria.json) "
                           "or create a new one from a template.");
        const bool settings = ImGui::Button("Settings...");
        at_track("project:settings");
        if (settings) open_welcome_settings();
    }
    if (!dlgError_.empty()) ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", dlgError_.c_str());
    bool projectsTab = false;
    const bool tabs = ImGui::BeginTabBar("##projtabs");
    if (tabs) {
        const bool wallTab =
            ImGui::BeginTabItem("My games", nullptr, dlgSelectTab_ == 0 ? ImGuiTabItemFlags_SetSelected : 0);
        at_track("project:tab-games");
        if (wallTab) {
            draw_wall_tab();
            ImGui::EndTabItem();
        }
        projectsTab = ImGui::BeginTabItem("Projects", nullptr, dlgSelectTab_ == 1 ? ImGuiTabItemFlags_SetSelected : 0);
        at_track("project:tab-projects");
        dlgSelectTab_ = -1;
    }
    if (projectsTab) {
        ImGui::SeparatorText("Open project");
        ImGui::SetNextItemWidth(-264);
        ImGui::InputTextWithHint("##openpath", "/path/to/project", &dlgOpenPath_);
        ImGui::SameLine();
        bool openNow = false;
        if (ImGui::Button("Browse...##open", ImVec2(80, 0))) {
            std::string p = pick_folder("Open a FactorIA project (the folder with factoria.json)", dlgOpenPath_);
            if (!p.empty()) {
                dlgOpenPath_ = p;
                openNow = true;
            }
        }
        ImGui::SameLine();
        const bool openClicked = ImGui::Button("Open", ImVec2(80, 0));
        at_track("project:open");
        if (openClicked || openNow) {
            std::string dir = dlgOpenPath_;
            std::error_code ec;
            if (!stdfs::exists(fs::path_from_utf8(dir) / kProjectFileName, ec)) {
                std::string root = find_project_root(dir);
                if (!root.empty()) dir = root;
            }
            if (!stdfs::exists(fs::path_from_utf8(dir) / kProjectFileName, ec))
                dlgError_ = "No " + std::string(kProjectFileName) + " in '" + dir +
                            "'. Pick the project's root folder, or create a new project below.";
            else {
                dlgError_.clear();
                open_project(dir);
            }
        }
        ImGui::SameLine();
        {
            std::error_code ec;
            const bool isOpen =
                engine_ && stdfs::equivalent(fs::path_from_utf8(dlgOpenPath_), fs::path_from_utf8(projectDir_), ec);
            ImGui::BeginDisabled(isOpen || !stdfs::exists(fs::path_from_utf8(dlgOpenPath_) / kProjectFileName, ec));
            if (ImGui::Button("Delete...", ImVec2(80, 0))) dlgDelete_ = dlgOpenPath_;
            at_track("project:delete");
            ImGui::EndDisabled();
            ImGui::SetItemTooltip(isOpen ? "This project is open: open another one first to delete it."
                                         : "Delete the selected project from disk (asks first).");
        }
        if (!recentProjects_.empty() || !detectedProjects_.empty()) {
            ImGui::BeginChild("##proj_list", ImVec2(0, 96), ImGuiChildFlags_Borders);
            // The folder name; the full path in the tooltip.
            auto project_row = [&](const std::string& r) {
                ImGui::PushID(r.c_str());
                if (ImGui::Selectable(fs::path_to_utf8(fs::path_from_utf8(r).filename()).c_str(), dlgOpenPath_ == r,
                                      ImGuiSelectableFlags_AllowDoubleClick)) {
                    dlgOpenPath_ = r;
                    if (ImGui::IsMouseDoubleClicked(0)) open_project(r);
                }
                ImGui::SetItemTooltip("%s", r.c_str());
                ImGui::PopID();
            };
            for (const auto& r : recentProjects_) project_row(r);
            for (const auto& r : detectedProjects_)
                if (std::find(recentProjects_.begin(), recentProjects_.end(), r) == recentProjects_.end())
                    project_row(r);
            ImGui::EndChild();
        }
        ImGui::SeparatorText("New project from template");
        static std::vector<TemplateInfo> templates = list_templates();
        if (templates.empty())
            ImGui::TextDisabled("No templates found.");
        else {
            dlgTemplate_ = std::clamp(dlgTemplate_, 0, int(templates.size()) - 1);
            ImGui::SetNextItemWidth(220);
            if (ImGui::BeginCombo("Template", templates[size_t(dlgTemplate_)].name.c_str())) {
                for (int i = 0; i < int(templates.size()); ++i)
                    if (ImGui::Selectable(templates[size_t(i)].name.c_str(), i == dlgTemplate_)) dlgTemplate_ = i;
                ImGui::EndCombo();
            }
            ImGui::SameLine();
            ImGui::TextDisabled("%s", templates[size_t(dlgTemplate_)].description.c_str());
        }
        ImGui::SetNextItemWidth(220);
        ImGui::InputText("Name", &dlgNewName_);
        ImGui::SetNextItemWidth(-150);
        ImGui::InputText("Folder", &dlgNewParent_);
        ImGui::SetItemTooltip("The project is created in <folder>/<name>");
        ImGui::SameLine();
        if (ImGui::Button("Browse...##new", ImVec2(80, 0))) {
            std::string p = pick_folder("Folder for the new project", dlgNewParent_);
            if (!p.empty()) dlgNewParent_ = p;
        }
        ImGui::BeginDisabled(templates.empty() || dlgNewName_.empty());
        if (ImGui::Button("Create project")) {
            // UTF-8 in and out: a folder with accents or CJK characters never goes through the ANSI code page
            const stdfs::path target = fs::path_from_utf8(dlgNewParent_) / fs::path_from_utf8(dlgNewName_);
            ScaffoldOptions so;
            so.name = dlgNewName_;
            auto r = create_project(fs::path_to_utf8(target), templates[size_t(dlgTemplate_)].name, so);
            if (!r)
                dlgError_ = r.error().to_string();
            else {
                dlgError_.clear();
                trust_created_project(
                    fs::path_from_utf8(r->dir));  // made here, so it is the user's own (fa/tooling/project_trust.h)
                open_project(r->dir);
            }
        }
        at_track("project:create", !templates.empty() && !dlgNewName_.empty());
        ImGui::EndDisabled();
        ImGui::EndTabItem();
    }
    if (tabs) {
        const bool examplesTab = ImGui::BeginTabItem("Examples");
        at_track("project:tab-examples");
        if (examplesTab) {
            draw_examples_tab();
            ImGui::EndTabItem();
        }
        ImGui::EndTabBar();
    }
    if (!forced && ImGui::Button("Close")) open = false;

    if (!dlgDelete_.empty() && !ImGui::IsPopupOpen("Delete project?")) ImGui::OpenPopup("Delete project?");
    if (ImGui::BeginPopupModal("Delete project?", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::Text("Delete the project '%s'?", fs::path_to_utf8(fs::path_from_utf8(dlgDelete_).filename()).c_str());
        ImGui::TextDisabled("%s", dlgDelete_.c_str());
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1),
                           "The folder and everything in it are deleted from disk. This cannot be undone.");
        const bool cancel = ImGui::Button("Cancel", ImVec2(120, 0)) || ImGui::IsKeyPressed(ImGuiKey_Escape);
        ImGui::SetItemDefaultFocus();
        ImGui::SameLine();
        const bool confirmed = ImGui::Button("Delete", ImVec2(120, 0));
        at_track("project:delete-confirm");
        if (confirmed) {
            dlgError_ = delete_project_folder(dlgDelete_);
            forget_recent_project(dlgDelete_);
            std::erase(detectedProjects_, dlgDelete_);
            wallStale_ = true;
            if (dlgOpenPath_ == dlgDelete_) dlgOpenPath_.clear();
            if (dlgError_.empty()) notify("Deleted project " + dlgDelete_, 0);
            dlgDelete_.clear();
            ImGui::CloseCurrentPopup();
        } else if (cancel) {
            dlgDelete_.clear();
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndPopup();
    }
    ImGui::End();
    if (!open) showProjectDialog_ = false;
    if (engine_ && pendingOpen_.empty() && !open) dlgScanned_ = false;
}

// Markdown, simply: headings coloured, code blocks indented, the rest as wrapped text (docs and release notes).
static void draw_markdown(const std::string& text) {
    ImGui::PushTextWrapPos(0);
    bool code = false;
    size_t pos = 0;
    while (pos <= text.size()) {
        size_t nl = text.find('\n', pos);
        std::string line = text.substr(pos, nl == std::string::npos ? std::string::npos : nl - pos);
        pos = nl == std::string::npos ? text.size() + 1 : nl + 1;
        if (!line.empty() && line.back() == '\r') line.pop_back();  // GitHub release notes use CRLF
        if (line.rfind("```", 0) == 0) {
            code = !code;
            continue;
        }
        if (code)
            ImGui::TextColored(ImVec4(0.7f, 0.85f, 0.7f, 1), "  %s", line.c_str());
        else if (line.rfind("#", 0) == 0) {
            size_t k = line.find_first_not_of('#');
            ImGui::Spacing();
            ImGui::TextColored(ImVec4(0.55f, 0.75f, 1.0f, 1), "%s",
                               line.substr(k == std::string::npos ? 0 : k).c_str());
        } else if (line.empty())
            ImGui::Spacing();
        else
            ImGui::TextUnformatted(line.c_str());
    }
    ImGui::PopTextWrapPos();
}

void Editor::draw_docs_window() {
    if (!showDocs_) return;
    ImGui::SetNextWindowSize(ImVec2(760, 560), ImGuiCond_FirstUseEver);
    if (ImGui::Begin((docsTitle_ + "###docs").c_str(), &showDocs_)) {
        ImGui::BeginChild("##docbody");
        draw_markdown(docsText_);
        ImGui::EndChild();
    }
    ImGui::End();
}

void Editor::start_update_check(bool manual) {
    if (updateChecking_.exchange(true)) return;
    if (updateThread_.joinable()) updateThread_.join();  // the previous check ended (updateChecking_ was false)
    updateThread_ = std::thread([this, manual] {
        const AppWakeOnExit wake("update check");
        auto r = check_for_update();
        if (!r) {
            FA_WARN("editor", "update check: {}", r.error().to_string());
            if (manual) {
                updateNote_ = "Update check failed: " + r.error().to_string();
                updateNoteLevel_ = 1;
            }
        } else if (r->available()) {
            update_ = std::move(*r);
            updateStage_ = UpdateStage::Offer;
        } else if (manual) {
            updateNote_ = std::string("FactorIA ") + FA_ENGINE_VERSION + " is the newest version.";
            updateNoteLevel_ = 0;
        }
        updateChecking_ = false;
    });
}

void Editor::draw_update_popup() {
    if (const int level = updateNoteLevel_.exchange(-1); level >= 0) notify(updateNote_, level);
    const UpdateStage stage = updateStage_;
    if (stage == UpdateStage::Idle) return;
    const char* id = "FactorIA update###update";
    if (!ImGui::IsPopupOpen(id)) ImGui::OpenPopup(id);
    ImGuiViewport* vp = ImGui::GetMainViewport();
    ImGui::SetNextWindowPos(vp->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (!ImGui::BeginPopupModal(id, nullptr, ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings))
        return;
    auto close = [&] {
        updateStage_ = UpdateStage::Idle;
        ImGui::CloseCurrentPopup();
    };
    ImGui::Text("FactorIA %s is available. You have %s.", update_.latest.c_str(), update_.current.c_str());
    ImGui::BeginChild("##notes", ImVec2(640, 340), ImGuiChildFlags_Borders);
    draw_markdown(update_.notes);
    ImGui::EndChild();
    auto releases_button = [&] {
        if (ImGui::Button("Open Releases page", ImVec2(180, 0))) {
            if (std::string why = open_url(update_.releasesUrl.empty() ? update_releases_url() : update_.releasesUrl);
                !why.empty())
                notify(why, 1);
        }
        at_track("update:releases");
    };
    if (stage == UpdateStage::Offer && !update_.verifiable()) {
        // Without its signed list or its RELEASE_VERSION the editor cannot check what it would download, so it never
        // installs it.
        ImGui::PushTextWrapPos(640);
        ImGui::TextColored(
            ImVec4(1, 0.75f, 0.3f, 1),
            "This release has no signed SHA256SUMS or no RELEASE_VERSION file, so it cannot be verified. "
            "Releases before 0.40.0 have neither; if this one is newer, it is incomplete or was "
            "altered. The editor does not install what it cannot verify.");
        ImGui::TextDisabled("Download it from the Releases page and check it as docs/GETTING_STARTED.md, \"Check your "
                            "download\", says.");
        ImGui::PopTextWrapPos();
        releases_button();
        ImGui::SameLine();
        if (ImGui::Button("Not now", ImVec2(120, 0))) close();
        at_track("update:notnow");
    } else if (stage == UpdateStage::Offer) {
        ImGui::PushTextWrapPos(640);
        ImGui::TextDisabled(
            "Update downloads it, checks it against the release's signed list of checksums, replaces this "
            "version and reopens the editor (and the open project). "
            "Not now keeps this version; the editor asks again the next time it opens.");
        ImGui::PopTextWrapPos();
        if (ImGui::Button("Update", ImVec2(120, 0))) {
            updateProgress_ = 0;
            updateStage_ = UpdateStage::Installing;
            if (updateThread_.joinable()) updateThread_.join();  // the check: already done
            updateThread_ = std::thread([this] {
                const AppWakeOnExit wake("update install");
                auto r = install_update(update_, executable_dir(), [this](double p) { updateProgress_ = float(p); });
                if (!r) updateError_ = r.error().to_string();
                updateStage_ = r ? UpdateStage::Installed : UpdateStage::Failed;
            });
        }
        at_track("update:install");
        ImGui::SameLine();
        if (ImGui::Button("Not now", ImVec2(120, 0))) close();
        at_track("update:notnow");
    } else if (stage == UpdateStage::Installing) {
        std::string label = "Downloading FactorIA " + update_.latest + "...";
        ImGui::ProgressBar(updateProgress_, ImVec2(640, 0), label.c_str());
    } else if (stage == UpdateStage::Failed) {
        ImGui::PushTextWrapPos(640);
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", updateError_.c_str());
        ImGui::PopTextWrapPos();
        releases_button();
        ImGui::SameLine();
        if (ImGui::Button("Close", ImVec2(120, 0))) close();
    } else {  // Installed: quit (the unsaved-changes dialog still asks), on_cleanup starts the new editor
        restartAfterQuit_ = true;
        sapp_request_quit();
        close();
    }
    ImGui::EndPopup();
}

void Editor::draw_toasts() {
    constexpr std::size_t kMostInSight = 3;
    for (std::size_t n = 0; n < toasts_.size(); ++n) {  // the newest first
        Toast& t = toasts_[toasts_.size() - 1 - n];
        const bool button = !t.actionLabel.empty();
        if (n >= kMostInSight && button) {  // folded away with its button: it waits for room
            t.shown = false;
            t.expires = time_ + t.seconds;
            continue;
        }
        // Its time counts from when it is seen: what raised it may have held this frame for longer than it lasts.
        if (!t.shown) t.expires = std::max(t.expires, clock_now() + t.seconds);
        t.shown = true;
        // A toast with a button stays while the mouse is over it.
        if (button && t.expires < time_ && toastHover_) t.expires = time_ + 1.0;
    }
    toasts_.erase(std::remove_if(toasts_.begin(), toasts_.end(), [&](const Toast& t) { return t.expires < time_; }),
                  toasts_.end());
    toastHover_ = false;
    if (toasts_.empty()) return;
    ImGuiViewport* vp = ImGui::GetMainViewport();
    float y = vp->WorkPos.y + ImGui::GetFrameHeight() * 2 + 18;
    std::function<void()> fired;
    // One small window under the one before, in front of everything.
    const auto begin = [&](const std::string& name, const ImVec4& border, bool takesInput) {
        ImGui::SetNextWindowPos(ImVec2(vp->WorkPos.x + vp->WorkSize.x * 0.5f, y), ImGuiCond_Always, ImVec2(0.5f, 0));
        ImGui::SetNextWindowBgAlpha(0.92f);
        ImGui::PushStyleColor(ImGuiCol_Border, border);
        ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 1.0f);
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(10, 6));
        ImGui::Begin(name.c_str(), nullptr,
                     ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize |
                         ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoFocusOnAppearing |
                         ImGuiWindowFlags_NoNav | (takesInput ? 0 : ImGuiWindowFlags_NoInputs) |
                         ImGuiWindowFlags_NoDocking);
        // In front of every window without taking the focus: the toast windows are reused by index, so one made before a window that
        // took the focus later (the Level generator after a pick) would stay behind it, and a click on its button would land on that
        // window instead. Not while a modal popup is open: the modal is in front of everything then, and a toast raised above it would
        // cover the dialog the person is answering.
        if (!ImGui::GetTopMostPopupModal()) ImGui::BringWindowToDisplayFront(ImGui::GetCurrentWindow());
    };
    const auto end = [&] {
        y += ImGui::GetWindowHeight() + 6;
        ImGui::End();
        ImGui::PopStyleVar(2);
        ImGui::PopStyleColor();
    };
    const std::size_t inSight = std::min(toasts_.size(), kMostInSight);
    for (std::size_t i = 0; i < inSight; ++i) {
        Toast& t = toasts_[toasts_.size() - 1 - i];
        begin("##toast" + std::to_string(i),
              t.level >= 2   ? ImVec4(1, 0.4f, 0.38f, 1)
              : t.level == 1 ? ImVec4(1, 0.75f, 0.3f, 1)
                             : ImVec4(0.3f, 0.55f, 0.95f, 1),
              !t.actionLabel.empty());
        ImGui::PushTextWrapPos(460);
        ImGui::TextUnformatted(t.text.c_str());
        ImGui::PopTextWrapPos();
        if (t.count > 1) {
            ImGui::SameLine();
            ImGui::TextDisabled("\xC3\x97%d", t.count);
        }
        if (!t.actionLabel.empty()) {
            if (ImGui::SmallButton((t.actionLabel + "##toastAction").c_str())) {
                fired = std::move(t.action);
                t.actionLabel.clear();
                t.expires = 0;
            }
            at_track(t.actionId);
            if (ImGui::IsWindowHovered(ImGuiHoveredFlags_RootAndChildWindows)) toastHover_ = true;
        }
        end();
    }
    if (toasts_.size() > inSight) {
        const std::size_t folded = toasts_.size() - inSight;
        begin("##toastMore", ImVec4(0.45f, 0.45f, 0.48f, 1), true);
        const bool open = ImGui::SmallButton((std::to_string(folded) + " more##toastMore").c_str());
        at_track("toasts:more");
        ImGui::SetItemTooltip("Open the log");
        end();
        if (open) {
            // The log has them: only the ones with a button stay.
            std::size_t at = 0;
            std::erase_if(toasts_, [&](const Toast& t) { return at++ < folded && t.actionLabel.empty(); });
            show_log();
        }
    }
    if (fired) fired();  // after the loop: the action may notify(), which grows toasts_
}

// ------------------------------------------------------------------------------------------------ updated on disk
void Editor::poll_disk_update() {
    // The in-app updater is replacing the files itself (and quits and reopens when it is done): no second notice.
    if (updateStage_ != UpdateStage::Idle || restartAfterQuit_) return;
    UpdateWatch& watch = disk_watch();
    if (!diskFile_ && !autotest_ && !watch.executable().empty()) {
        // A thread looks at the program every few seconds and only a change wakes the loop: a still editor draws nothing
        // for it.
        WatchOptions o;
        o.files = {watch.executable()};
        o.filePollSeconds = 5.0;
        o.wake = [] { app_wake("update"); };
        diskFile_ = FileWatcher::start(std::move(o));
    }
    if (diskFile_ && !diskFile_->take().empty()) diskPollNow_ = true;
    const double every = diskSettling_ ? 1.0 : 5.0;
    if (diskPollNow_ || time_ - diskPolled_ >= every) {
        diskPollNow_ = false;
        diskPolled_ = time_;
        diskSettling_ =
            watch.check() == UpdateCheck::Settling;  // a copy that is still going on is looked at again soon
    }
    if (diskSettling_) wake_in(1.0, "update");
}

bool Editor::disk_update_due() {
    UpdateWatch& watch = disk_watch();
    if (!watch.updated() || updateStage_ != UpdateStage::Idle || restartAfterQuit_) return false;
    return !diskDismissedSet_ || watch.examined_stamp() != diskDismissed_;
}

std::string Editor::disk_restart_blocker() {
    // Nothing is stopped silently: what cannot be picked up again on the other side keeps the button off, with the reason.
    if (ai_busy() || ai_running())
        return "An AI run is in progress. Restarting would stop it: wait for it to finish, or stop it from the AI "
               "Assistant.";
    if (play_ != PlayState::Edit) return "A play session is running. Stop it first.";
    if (exportJob_.running()) return "An export is running. Wait for it to finish or cancel it from the Export window.";
    if (setupJob_.running()) return "An installation of Set Up This Computer is running. Wait for it to finish.";
    if (keystoreJob_.running()) return "A keystore is being created. Wait for it to finish.";
    return {};
}

void Editor::request_disk_restart() {
    if (autotest_) {  // the autotest must not quit and reopen itself
        diskRestartRequested_ = true;
        return;
    }
    restartAfterQuit_ = true;  // on_cleanup reopens the editor on this project (open chats are saved by ai_stop)
    sapp_request_quit();
}

void Editor::draw_disk_update_notice() {
    if (!disk_update_due()) return;
    UpdateWatch& watch = disk_watch();
    const std::string blocker = disk_restart_blocker();
    ImGuiViewport* vp = ImGui::GetMainViewport();
    ImGui::SetNextWindowPos(ImVec2(vp->WorkPos.x + vp->WorkSize.x * 0.5f, vp->WorkPos.y + vp->WorkSize.y - 34),
                            ImGuiCond_Always, ImVec2(0.5f, 1.0f));
    ImGui::SetNextWindowBgAlpha(0.96f);
    ImGui::PushStyleColor(ImGuiCol_Border, ImVec4(0.3f, 0.55f, 0.95f, 1));
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 1.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(12, 8));
    ImGui::Begin("##diskupdate", nullptr,
                 ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings |
                     ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoDocking);
    ImGui::PushTextWrapPos(560);
    ImGui::Text("FactorIA was updated on disk (%s -> %s). Restart the editor to use it.",
                watch.running().label().c_str(), watch.on_disk().label().c_str());
    ImGui::PopTextWrapPos();
    at_track("update:disk");
    ImGui::BeginDisabled(!blocker.empty());
    if (ImGui::Button("Restart", ImVec2(110, 0))) request_disk_restart();
    ImGui::EndDisabled();
    at_track("update:restart", blocker.empty());
    if (!blocker.empty() && ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) {
        ImGui::BeginTooltip();
        ImGui::PushTextWrapPos(420);
        ImGui::TextUnformatted(blocker.c_str());
        ImGui::PopTextWrapPos();
        ImGui::EndTooltip();
    }
    ImGui::SameLine();
    if (ImGui::Button("Not now", ImVec2(110, 0))) {  // quiet until the file changes again
        diskDismissed_ = watch.examined_stamp();
        diskDismissedSet_ = true;
    }
    at_track("update:disknotnow");
    if (!blocker.empty()) {
        ImGui::SameLine();
        ImGui::TextDisabled("(Restart is off: hover it)");
    }
    ImGui::End();
    ImGui::PopStyleVar(2);
    ImGui::PopStyleColor();
}

}  // namespace fa::editor
