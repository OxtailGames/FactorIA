// The AI settings of the open project, as the editor handles them: the resolution the AI pages of Settings show (where
// each value comes from), the cache invalidation that keeps the UI and the runs from showing stale values, and what the
// banner of those pages does (accept, replace, reset, delete). The pure parts (what to write) are in ai_project_edit.h.
// docs/EDITOR.md ("AI settings"), docs/AI_PROVIDERS.md ("Per project").
#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <mutex>
#include <sstream>
#include <string>
#include <vector>

#include "ai_project_edit.h"
#include "fa/ai/extensions.h"
#include "editor_internal.h"
#include "fa/core/strings.h"

namespace fa::editor {

namespace {

long long steady_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch())
        .count();
}

}  // namespace

void Editor::ai_project_invalidate() {
    aiProjStale_ = true;
    std::lock_guard<std::mutex> lock(aiProjMu_);
    ++aiProjGen_;  // a resolution that is in flight (ai_with_project_config) must not store its answer after this
    aiProjFileDir_.clear();
    aiProjFileAtMs_ = 0;
    aiProjHasFile_ = false;
    aiProjKey_.clear();
    aiProjAtMs_ = 0;
    aiProjConfig_.reset();
    aiProjError_ = Error{};
}

ai::AiConfig Editor::ai_user_config() {
    std::lock_guard<std::mutex> lock(aiMu_);
    return aiConfig_.providers.empty() ? ai::default_config() : aiConfig_;
}

const Editor::AiProjectUi& Editor::ai_project_refresh() {
    if (projectDir_.empty()) {
        aiProj_ = AiProjectUi{};
        return aiProj_;
    }
    const long long now = steady_ms();
    const bool fresh =
        aiProj_.dir == projectDir_ && aiProj_.atMs != 0 && !aiProjStale_.load() && now - aiProj_.atMs < 1000;
    if (fresh) return aiProj_;
    aiProjStale_ = false;  // before resolving: an invalidation that comes during it wins
    if (aiProj_.dir != projectDir_)
        aiProj_ = AiProjectUi{};  // another project: nothing of the last one stays (the ignored file, an error)
    const ai::AiConfig inherited = ai_user_config();
    auto resolved = ai::resolve_ai_config_over(projectDir_, inherited);
    aiProj_.dir = projectDir_;
    aiProj_.atMs = now;
    if (resolved) {
        aiProj_.have = true;
        aiProj_.error.reset();
        aiProj_.resolved = std::move(*resolved);
    } else {
        aiProj_.have = false;
        aiProj_.error = resolved.error();
    }
    return aiProj_;
}

ai::AiConfig Editor::ai_window_config() {
    if (ai_project_open()) {
        const AiProjectUi& p = ai_project_refresh();
        if (p.have) return p.resolved.config;
    }
    return ai_user_config();
}

bool Editor::ai_project_locked() {
    if (!ai_project_open()) return false;
    const AiProjectUi& p = ai_project_refresh();
    if (!p.have) return true;  // the project's file was accepted and cannot be used now: fix or delete it first
    return p.resolved.pendingTrust && p.resolved.fileHash != p.ignoredHash;
}

std::string Editor::ai_project_settings_path() const {
    return projectDir_.empty() ? std::string()
                               : utf8_string(utf8_path(projectDir_) / ".factoria" / "ai" / "settings.json");
}

bool Editor::ai_project_replace_allowed(const char* from) {
    if (!ai_project_open()) return true;
    const AiProjectUi& p = ai_project_refresh();
    if (!p.have || !p.resolved.pendingTrust || p.resolved.fileHash != p.ignoredHash)
        return true;  // nothing of the project's is replaced
    if (aiProj_.replaceOk) return true;
    aiProj_.replaceAsk = true;
    aiProj_.askFrom = from;
    return false;
}

Result<void> Editor::ai_project_keep_replaced_copy() {
    const AiProjectUi& p = ai_project_refresh();
    if (!p.have || !p.resolved.pendingTrust || p.resolved.fileHash != p.ignoredHash)
        return {};  // nothing of the project's is replaced
    // The file that came with the project is kept next to it: the user ignored it, never accepted it, and Save now replaces it.
    if (!aiProj_.replaceOk) {
        return Error{"Saving here replaces the AI settings file that came with this project.",
                     "Press Save again and confirm, or Accept the file first."};
    }
    const std::string file = ai_project_settings_path();
    // std::filesystem paths from utf8_path: fs::read_bytes / fs::write_bytes take a std::string path that Windows reads in the ANSI code page.
    const std::filesystem::path from = utf8_path(file);
    const std::filesystem::path copy = from.parent_path() / "settings.replaced.json";
    std::string failure;
    {
        std::ifstream in(from, std::ios::binary);
        std::ostringstream bytes;
        if (!in) {
            failure = "cannot read " + file;
        } else {
            bytes << in.rdbuf();
            if (in.bad()) failure = "cannot read " + file;
        }
        if (failure.empty()) {
            std::ofstream out(copy, std::ios::binary | std::ios::trunc);
            const std::string data = bytes.str();
            if (out) out.write(data.data(), static_cast<std::streamsize>(data.size()));
            out.flush();
            if (!out) failure = "cannot write " + utf8_string(copy);
        }
    }
    if (!failure.empty()) {
        aiProj_.replaceOk = false;
        return Error{"Cannot keep a copy of the file that Save would replace: " + failure,
                     "Nothing was changed. Free the folder " + utf8_string(from.parent_path()) +
                         " or Delete the file instead."};
    }
    return {};
}

void Editor::ai_project_file_written(const std::string& before) {
    const std::string now = ai::read_project_settings_file(projectDir_).hash;
    if (aiSettings_.projectHash == before) aiSettings_.projectHash = now;
    if (aiRolesProjectHash_ == before) aiRolesProjectHash_ = now;
}

Result<void> Editor::ai_project_save(const Json& overrides, const std::string* expectedHash, bool* changed) {
    const ai::AiConfig user = ai_user_config();
    const AiProjectUi& p = ai_project_refresh();
    const bool replacing = p.have && p.resolved.pendingTrust && p.resolved.fileHash == p.ignoredHash;
    if (auto kept = ai_project_keep_replaced_copy(); !kept) return kept;
    const std::string before = ai::read_project_settings_file(projectDir_).hash;
    auto saved = ai::save_project_settings(projectDir_, overrides, user.sourcePath, ai::system_env(), true,
                                           expectedHash, changed);
    aiProj_.replaceOk = false;
    if (saved && replacing) aiProj_.ignoredHash.clear();
    ai_project_invalidate();
    if (saved) ai_project_file_written(before);
    return saved;
}

void Editor::ai_project_delete_file() {
    const std::string file = ai_project_settings_path();
    const ai::AiConfig user = ai_user_config();
    std::error_code ec;
    const std::string before = ai::read_project_settings_file(projectDir_).hash;
    std::filesystem::remove(utf8_path(file), ec);
    aiProj_.ignoredHash.clear();
    aiProj_.actionError.clear();
    if (ec) {
        aiProj_.actionError = "Cannot delete " + file + ": " + ec.message();
    } else if (auto forgot = ai::forget_project_ai_settings_trust(
                   ai::extensions_trust_path(user.sourcePath.empty() ? ai::default_config_path() : user.sourcePath),
                   projectDir_);
               !forgot) {
        aiProj_.actionError =
            "Deleted the file, but its acceptance could not be forgotten: " + forgot.error().to_string();
    }
    ai_project_invalidate();
    ai_project_file_written(before);
    aiRolesOpen_ = true;
    aiRolesKeepEdits_ = false;  // deleting the file is a way back to the defaults: the roles start from them again
    if (!ec && aiSettings_.loaded) ai_settings_load(ai_user_config(), AiDraftKeep::OtherPages);
}

Result<void> Editor::ai_project_reset(const std::string& pointer) {
    const ai::AiConfig user = ai_user_config();
    const std::string before = ai::read_project_settings_file(projectDir_).hash;
    auto done = ai::reset_project_setting(projectDir_, pointer, user.sourcePath);
    ai_project_invalidate();
    if (done) ai_project_file_written(before);
    return done;
}

Result<void> Editor::ai_project_after_defaults(const ai::AiConfig& wanted) {
    if (!ai_project_open()) return {};
    ai_project_invalidate();
    const AiProjectUi& p = ai_project_refresh();
    if (!p.have || !p.resolved.fileExists || !p.resolved.applied)
        return {};  // nothing of this project's to keep in step
    return ai_project_save(ai::project_overrides_from(wanted, p.resolved.inherited));
}

Result<void> Editor::ai_user_config_reload() {
    std::string path;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        path = aiConfig_.sourcePath;
    }
    if (path.empty()) path = ai::default_config_path();
    auto loaded = ai::load_config(path);
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        if (loaded) aiConfig_ = *loaded;
        aiConfigError_ = loaded ? std::string() : loaded.error().to_string();
    }
    ai_project_invalidate();
    if (!loaded) return loaded.error();
    return {};
}

void Editor::ai_settings_changed_elsewhere() {
    const bool project = aiProjectFileChanged_.exchange(false);
    bool user = false;
    if (aiUserFileChanged_.load() &&
        !aiDetecting_.load()) {  // a detection that is running reads the file as it was: ask again next frame
        aiUserFileChanged_ = false;
        user = true;
    }
    if (!project && !user) return;
    if (user) {
        (void)ai_user_config_reload();
        ai_refresh_providers();
    }
    ai_project_invalidate();
    if (shell_) shell_->ui().invalidate();  // a page of Settings that shows these values
    // The pages show what the files say now; what the person had typed and not saved stays, on top of it.
    if (ai_settings_reload_keeping_edits(user)) {
        notify("The AI settings changed on disk (an AI agent, an MCP client or another program). Settings shows the "
               "new values and keeps what you had changed: Save writes it. Where both changed the same value, it asks "
               "first (Save anyway).");
    }
}

void Editor::ai_project_accept() {
    const AiProjectUi& p = ai_project_refresh();
    if (!p.have || !p.resolved.pendingTrust) return;
    const std::string hash = p.resolved.fileHash;  // what was shown: a file that changed since is refused
    const ai::AiConfig user = ai_user_config();
    auto accepted = ai::accept_project_settings(projectDir_, hash, user.sourcePath);
    ai_project_invalidate();
    if (!accepted) {
        aiProj_.actionError = accepted.error().to_string();
        return;
    }
    aiProj_.actionError.clear();
    aiProj_.ignoredHash.clear();
    // The window shows the values the file now sets; a row the person had changed before accepting stays as they typed it.
    const bool kept = ai_settings_reload_keeping_edits(false);
    notify(kept ? "This project's AI settings accepted. The next message uses them. The rows you had changed in the "
                  "window stay as you set "
                  "them: Save writes them over the file's values."
                : "This project's AI settings accepted. The next message uses them.");
}

}  // namespace fa::editor
