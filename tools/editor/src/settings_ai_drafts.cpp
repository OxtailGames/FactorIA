// What the AI pages of Settings hold and have not written: who saves it, who drops it and the page it is on. The
// question asked when Settings closes and the one of a project switch or of quitting go through the same list.
#include <algorithm>

#include "editor_internal.h"
#include "settings_dock.h"

namespace fa::editor {

using toolui::operator""_k;

std::vector<std::pair<const char*, UnsavedThing>> Editor::ai_unsaved_things() {
    std::vector<std::pair<const char*, UnsavedThing>> out;
    // The draft of another project is dropped when a page is next shown: there is nothing to save in it.
    if (aiSettings_.loaded && aiSettings_.project == projectDir_) {
        const auto discard = [this] { ai_settings_discard(); };
        // A save that fails from here (the question of closing Settings, of quitting, of another project) says why where
        // the person is: the page that would show it may be closed.
        static constexpr const char* kReplace =
            "Saving would replace the AI settings file that came with this project: answer the question in Settings, "
            "then save.";
        if (ai_roles_pending())
            out.push_back({"roles",
                           {"AI roles have unsaved changes.",
                            [this] {
                                if (save_ai_roles(false)) return true;
                                if (aiProj_.replaceAsk) notify("editor.settings.say.rolesNotSavedReplaceAsk"_k, 2);
                                return false;  // every other reason was said by the save
                            },
                            discard, true}});
        if (ai_assets_pending())
            out.push_back({"assets",
                           {"AI asset settings have unsaved changes.",
                            [this] {
                                const bool routes = ai_settings_dirty(aiSettings_.base);
                                if (routes && !ai_settings_save_assets(false)) {
                                    const std::string why = aiProj_.replaceAsk ? kReplace : aiSettings_.saveError;
                                    if (!why.empty())
                                        notify(toolui::Text("editor.settings_ai_drafts.say.theAssetSettingsWereNot"_k,
                                                            Json{{"why", why}}),
                                               2);
                                    return false;
                                }
                                if (!ai_limits_edited() || save_ai_limits()) return true;
                                if (!aiSettings_.limError.empty())
                                    notify(toolui::Text(routes
                                                            ? toolui::TextKey("editor.settings.say.routesSaved"_k)
                                                            : toolui::TextKey("editor.settings.say.limitsNotSaved"_k),
                                                        Json{{"error", aiSettings_.limError}}),
                                           2);
                                return false;
                            },
                            discard, true}});
        if (ai_extensions_pending()) {
            const AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
            const bool onlySavers =
                x.inherit == x.inheritLoaded &&
                ai::extensions_to_json({x.user, true}, true) == ai::extensions_to_json({x.userLoaded, true}, true) &&
                ai::extensions_to_json({x.project, true}, false) ==
                    ai::extensions_to_json({x.projectLoaded, true}, false);
            out.push_back({onlySavers ? "savers" : "extensions",
                           {"Extensions and token savers have unsaved changes.",
                            [this] {
                                if (save_ai_extensions()) return true;
                                const std::string& why = aiSettings_.ext.saveError;
                                if (!why.empty())
                                    notify(toolui::Text("editor.settings_ai_drafts.say.extensionsAndTokenSavers"_k,
                                                        Json{{"why", why}}),
                                           2);
                                return false;
                            },
                            discard, true}});
        }
    }
    if (settings_ && tool_servers_pending(settings_->tools))
        out.push_back({"tools",
                       {"Tool servers have unsaved changes.", [this] { return save_unsaved_tool_servers(); },
                        [this] { settings_->tools = {}; }, true}});
    return out;
}

bool Editor::save_ai_drafts() {
    for (auto& [page, thing] : ai_unsaved_things()) {
        if (!thing.save()) return false;
    }
    return true;
}

void Editor::forget_ai_drafts() {
    if (settings_) settings_->tools = {};  // and with it a key typed for a server
    ai_settings_discard();
}

std::string Editor::ai_draft_page() {
    const auto things = ai_unsaved_things();
    if (things.empty()) return "roles";
    const std::string front = settings_ ? settings_->window.page() : std::string();
    const bool there = std::ranges::any_of(things, [&](const auto& t) { return front == t.first; });
    return there ? front : std::string(things.front().first);
}

}  // namespace fa::editor
