// Project trust in the editor: the modal "This project wants to run code on your computer" and File > Project Trust...
// (fa/tooling/project_trust.h, docs/EDITOR.md "Project trust"). Only a person at the editor can grant: the buttons call
// grant_project_trust, which no command does.
#include <algorithm>
#include <filesystem>

#include "editor_internal.h"

namespace fa::editor {

namespace {

std::string capabilities_text(const TrustItem& it) {
    std::string out;
    for (const std::string& c : it.declaredCapabilities) out += (out.empty() ? "" : ", ") + c;
    return out;
}

std::string imported_by_text(const TrustItem& it) {
    std::string out;
    for (std::size_t i = 0; i < it.importedBy.size() && i < 3; ++i) out += (i ? ", " : "") + it.importedBy[i];
    if (it.importedBy.size() > 3) out += " and " + std::to_string(it.importedBy.size() - 3) + " more";
    return out;
}

}  // namespace

void Editor::trust_check_after_boot() {
    trust_ = project_trust_status(fs::path_from_utf8(projectDir_));
    trustError_.clear();
    trustAsked_ = !trust_.trusted && trust_.needsDecision;
    trustShown_ = trustAsked_;
}

void Editor::trust_grant(TrustMode mode) {
    const std::filesystem::path dir = fs::path_from_utf8(projectDir_);
    // Version: exactly what the list on screen showed (grant_project_trust refuses when a file changed since).
    auto r = grant_project_trust(dir, mode, mode == TrustMode::Version ? &trust_ : nullptr);
    if (!r) {
        trustError_ = r.error().to_string();
        return;
    }
    trustError_.clear();
    trustShown_ = false;
    trustAsked_ = false;
    // The engine loaded this project's plugins (or left them out) when it started, before anybody could answer: starting it again
    // is what makes the answer count. Nothing was edited yet when the window came up with the project; a grant from the menu with
    // unsaved work only says so.
    if (has_unsaved_work()) {
        if (engine_)
            engine_->scripts().project_trust_changed();  // the project's tools load now, not at the next reopening
        trust_ = project_trust_status(dir);
        notify("Trusted. Save your work and reopen the project (File > Recent Projects) to load what it runs.", 1);
    } else {
        notify(mode == TrustMode::Folder ? "This folder is trusted. Reopening the project..."
                                         : "This version is trusted. Reopening the project...");
        pendingOpen_ = projectDir_;
    }
}

void Editor::draw_trust_window() {
    if (!trustShown_) return;
    const std::string title =
        trustAsked_ ? "This project wants to run code on your computer###projecttrust" : "Project trust###projecttrust";
    if (!ImGui::IsPopupOpen(title.c_str())) ImGui::OpenPopup(title.c_str());
    ImGuiViewport* vp = ImGui::GetMainViewport();
    const float width = std::min(760.0f, vp->Size.x - 40.0f);
    ImGui::SetNextWindowPos(vp->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    ImGui::SetNextWindowSize(ImVec2(width, 0), ImGuiCond_Always);
    if (!ImGui::BeginPopupModal(title.c_str(), nullptr,
                                ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings))
        return;
    at_track("trust:window");
    const float wrap = width - 30.0f;
    ImGui::PushTextWrapPos(wrap);
    const bool gated = trust_.needsDecision || !trust_.items.empty();
    if (trust_.trusted) {
        std::string line = trust_.source == "environment"
                               ? "Trusted through FACTORIA_TRUSTED_PROJECTS (this computer's setting)."
                           : trust_.source == "nothing to gate"
                               ? "Nothing in this project runs code beyond the engine: nothing to trust."
                               : std::string("Trusted as ") +
                                     (trust_.mode == TrustMode::Folder ? "this folder (whatever changes in it)"
                                                                       : "this version (exactly the files below)") +
                                     (trust_.when.empty() ? "." : ", since " + trust_.when + ".");
        ImGui::TextUnformatted(line.c_str());
    } else if (trustAsked_) {
        ImGui::TextUnformatted(
            "What follows runs with your rights, and nobody has read it yet. Trust it only if you wrote it or "
            "read it, or you got this project from somebody you trust.");
    } else {
        ImGui::TextUnformatted("This project is not trusted: what it runs on this computer stays off.");
    }
    ImGui::PopTextWrapPos();
    ImGui::Spacing();

    // The list: plugins first (a library runs in this process with your rights), then tools and tests.
    const float listH = std::clamp(vp->Size.y - 330.0f, 90.0f, 280.0f);
    if (ImGui::BeginChild("##trustitems", ImVec2(0, listH), ImGuiChildFlags_Borders)) {
        ImGui::PushTextWrapPos(wrap - 20.0f);
        if (!trust_.changes.empty() && trust_.recorded) {
            ImGui::TextColored(ImVec4(1, 0.75f, 0.3f, 1), "Changed since you trusted it:");
            for (const std::string& c : trust_.changes) ImGui::BulletText("%s", c.c_str());
            ImGui::Separator();
        }
        int shown = 0;
        for (const TrustItem& it : trust_.items) {
            if (it.kind == TrustItemKind::PluginsSection && trust_.items.size() > 1) continue;  // its plugins say it
            const bool plain = it.kind != TrustItemKind::Plugin && it.kind != TrustItemKind::PluginsSection && !it.wide;
            if (plain && it.status == TrustItemStatus::Unchanged)
                continue;  // plain tests: not what the question is about
            ++shown;
            std::string head = std::string(trust_kind_name(it.kind)) + " " + it.name;
            if (it.outsideProject) head += "  (outside the project folder)";
            if (it.status == TrustItemStatus::Missing || (trust_.recorded && it.status != TrustItemStatus::Unchanged))
                head += std::string("  [") + trust_status_name(it.status) + "]";
            ImGui::TextUnformatted(head.c_str());
            if (it.kind == TrustItemKind::Plugin)
                ImGui::TextDisabled("  a native library, loaded into the editor: %s", it.path.c_str());
            else if (it.kind == TrustItemKind::PluginsSection)
                ImGui::TextDisabled("  the plugins section of factoria.json");
            else if (it.kind == TrustItemKind::Module)
                ImGui::TextDisabled("  a module, imported by %s", imported_by_text(it).c_str());
            else if (!it.declaredCapabilities.empty())
                ImGui::TextDisabled("  asks for: %s (%s)", capabilities_text(it).c_str(),
                                    it.capabilitiesSource.c_str());
        }
        if (shown == 0) ImGui::TextDisabled("Nothing asks for more than reading the project and the game's state.");
        ImGui::PopTextWrapPos();
    }
    ImGui::EndChild();
    at_track("trust:list");

    if (!trustError_.empty()) {
        ImGui::PushTextWrapPos(wrap);
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", trustError_.c_str());
        ImGui::PopTextWrapPos();
    }
    if (!trust_.trusted) {
        ImGui::PushTextWrapPos(wrap);
        ImGui::TextDisabled(
            "Trust this version: only these files; a new or changed one asks again.\n"
            "Trust this folder: whatever changes in it, for your own project. Not now: opens it with its native "
            "plugins not loaded and its tools and tests that ask for more than read and state skipped.");
        ImGui::PopTextWrapPos();
    }
    ImGui::Spacing();

    if (!trust_.trusted && gated) {
        if (ImGui::Button("Trust this version")) trust_grant(TrustMode::Version);
        at_track("trust:version");
        ImGui::SameLine();
        if (ImGui::Button("Trust this folder (my own project)")) trust_grant(TrustMode::Folder);
        at_track("trust:folder");
        ImGui::SameLine();
        if (ImGui::Button(trustAsked_ ? "Not now" : "Close")) {
            trustShown_ = false;
            trustAsked_ = false;
        }
        at_track("trust:later");
    } else {
        if (trust_.recorded) {
            if (ImGui::Button("Stop trusting this project")) {
                auto r = forget_project_trust(fs::path_from_utf8(projectDir_));
                if (!r) {
                    trustError_ = r.error().to_string();
                } else {
                    trustError_.clear();
                    trust_ = project_trust_status(fs::path_from_utf8(projectDir_));
                    // Its tools become stubs at once (and run with {read, state} only from now on); plugins already loaded stay
                    // until the project is reopened.
                    if (engine_) engine_->scripts().project_trust_changed();
                    notify("This project is no longer trusted. Reopen it for what it runs to stay off.", 1);
                }
            }
            at_track("trust:forget");
            ImGui::SameLine();
        }
        if (ImGui::Button("Close")) trustShown_ = false;
        at_track("trust:close");
    }
    if (!trustShown_) ImGui::CloseCurrentPopup();
    ImGui::EndPopup();
}

}  // namespace fa::editor
