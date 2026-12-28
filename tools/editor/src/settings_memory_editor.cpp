// The Memory page of Settings (AI > Memory...; docs/editor/EDITOR_ASSISTANT.md, "Memory window"): what the assistant remembers about
// the open project. The logic is in ai_memory_model.h, the page in settings_memory_page.cpp; here is the model of the open
// project and when it is read again.
#include "editor_internal.h"
#include "settings_dock.h"

namespace fa::editor {

void Editor::open_ai_memory() {
    if (projectDir_.empty()) {
        notify("Open a project first: the memory belongs to a project.", 1);
        return;
    }
    open_settings("memory");
    if (aiMemory_ && aiMemory_->project_dir() == projectDir_ && !aiMemory_->tidy_running()) {
        aiMemory_->refresh();
        aiMemory_->dismiss_tidy();  // a preview from an earlier visit describes a file that may be different now
    }
}

void Editor::reset_ai_memory_state() {
    aiMemory_.reset();  // a Tidy still running is cancelled and joined
    if (settings_) settings_->memory = {};
}

void Editor::settings_memory_page(SettingsForm& form) {
    SettingsDock& d = *settings_;
    if (!projectDir_.empty() && (!aiMemory_ || aiMemory_->project_dir() != projectDir_)) {
        aiMemory_.reset();
        d.memory = {};
        ai::AiCommandOptions ao;
        ao.loadConfig = [this]() -> Result<ai::AiConfig> {
            return ai_project_config(true);
        };  // also from Tidy's thread
        ao.providerFactory = aiFactory_;
        aiMemory_ = std::make_unique<AiMemoryModel>(projectDir_, std::move(ao));
        aiMemory_->refresh();
    }
    AiMemoryModel* model = projectDir_.empty() ? nullptr : aiMemory_.get();
    if (model) model->poll_tidy();
    declare_memory_page(form, model, d.memory, memory_epoch_seconds(ai::memory_now()));
    if (model && model->tidy_running()) form.ui.wake_in(0.1);
}

}  // namespace fa::editor
