// The Settings window: AI > Roles (which provider and model plays each role), and what the AI pages that edit the
// project's settings file share: reading ai.json on the first visit, the banner of that file and the question before
// Save replaces one that was never accepted.
#include <algorithm>
#include <mutex>

#include "ai_project_edit.h"
#include "ai_usage.h"
#include "editor_internal.h"
#include "fa/ai/extensions.h"
#include "fa/core/strings.h"
#include "settings_ai_parts.h"

namespace fa::editor {

using namespace toolui;
using namespace aipage;
using toolui::Text;  // not the scene's Text component

namespace {

constexpr const char* kEfforts[] = {"", "low", "medium", "high", "xhigh", "max"};  // "" = the role's default
constexpr u64 kContextLimits[] = {0, 100000, 200000, 300000, 400000, 500000, 600000, 800000};  // 0 = the model's window

std::string model_label(const ai::ModelInfo& m) { return m.name.empty() ? m.id : m.name + "  (" + m.id + ")"; }

// What a model's tooltip says: its description, and the model an alias stands for.
std::string model_tip(const ai::ModelInfo& m) {
    std::string tip = m.description;
    if (!m.resolved.empty()) tip += (tip.empty() ? "= " : "\n= ") + m.resolved;
    return tip;
}

std::string context_label(u64 n) { return n == 0 ? std::string("full") : format_tokens(n); }

std::string user_ai_path(const ai::AiConfig& user) {
    return user.sourcePath.empty() ? ai::default_config_path() : user.sourcePath;
}

}  // namespace

std::string Editor::ai_config_problem() {
    std::lock_guard<std::mutex> lock(aiMu_);
    return aiConfigError_;
}

bool Editor::settings_ai_ready(SettingsForm& form, std::string_view row) {
    if (!aiDetected_.load()) {
        if (!aiDetecting_.load()) ai_refresh_providers();
        if (!row.empty()) form.row(row, [&] { form.note("reading", "editor.settings.banner.reading"_k); });
        form.window.still_reading();
        form.ui.wake_in(0.1);
        return false;
    }
    if (aiSettings_.loaded && aiSettings_.project != projectDir_) ai_settings_discard();  // another project's values
    if (!aiSettings_.loaded) {
        aiRolesOpen_ = true;
        aiRolesKeepEdits_ = false;
        ai_settings_load(ai_user_config());
    }
    return true;
}

void Editor::settings_ai_banner(SettingsForm& form) {
    Ui& ui = form.ui;
    if (const std::string problem = ai_config_problem(); !problem.empty())
        form.note("unreadable", Text("editor.settings.banner.unreadable"_k, Json{{"0", problem}}), true);
    const std::string userPath = user_ai_path(ai_user_config());
    if (!ai_project_open()) {
        form.note("where", Text("editor.settings.banner.noProject"_k, Json{{"0", userPath}}));
        return;
    }
    enum class Act { None, Accept, Ignore, Review, Delete, DeleteOk, DeleteCancel };
    Act act = Act::None;
    const AiProjectUi& p = ai_project_refresh();  // what changes it runs after everything is declared
    const std::string file = ai_project_settings_path();
    const bool asking = aiProj_.deleteAsk;
    std::string pendingHash;
    ui.open("project", stack());
    const auto delete_button = [&] {
        if (press(form, "delete", "aiset:project:delete", "editor.settings.banner.delete"_k,
                  Text("editor.settings.banner.deleteTip"_k, Json{{"0", file}}), !asking))
            act = Act::Delete;
    };
    if (!p.have) {  // the file was accepted before and no longer resolves (for example ai.json changed under it)
        form.note("invalid",
                  Text("editor.settings.banner.cannotUse"_k,
                       Json{{"0", ai::escape_control_chars(p.error ? p.error->message : "")}}),
                  true);
        if (p.error && !p.error->hint.empty()) form.note("hint", text(ai::escape_control_chars(p.error->hint)));
        form.note("meanwhile", Text("editor.settings.banner.meanwhile"_k, Json{{"0", file}}));
        ui.open("buttons", line());
        delete_button();
        ui.close();
    } else {
        const ai::ResolvedAiConfig& r = p.resolved;
        pendingHash = r.fileHash;
        form.note("editing", Text("editor.settings.banner.editing"_k, Json{{"0", userPath}}));
        const bool ignored = r.pendingTrust && r.fileHash == p.ignoredHash;
        if (r.pendingTrust && !ignored) {
            form.warning("waiting", "editor.settings.banner.waiting"_k);
            form.note("came", Text("editor.settings.banner.came"_k, Json{{"0", file}}));
            if (r.invalidError) {
                form.note("cannot",
                          Text("editor.settings.banner.cannotAccept"_k,
                               Json{{"0", ai::escape_control_chars(r.invalidError->message)}}),
                          true);
                if (!r.invalidError->hint.empty())
                    form.note("cannotHint", text(ai::escape_control_chars(r.invalidError->hint)));
            } else if (r.pending.empty()) {
                form.note("nothing", "editor.settings.banner.nothing"_k);
            } else {
                form.note("lets", "editor.settings.banner.lets"_k);
                for (std::size_t i = 0; i < r.pending.size() && i < 40; ++i)
                    form.note("change" + std::to_string(i), text(ai::escape_control_chars(r.pending[i].text())));
                if (r.pending.size() > 40)
                    form.note("moreChanges",
                              Text("editor.settings.banner.moreChanges"_k, Json{{"0", r.pending.size() - 40}}));
            }
            ui.open("buttons", line());
            if (!r.invalidError && press(form, "accept", "aiset:project:accept", "editor.settings.banner.accept"_k,
                                         "editor.settings.banner.acceptTip"_k))
                act = Act::Accept;
            if (press(form, "ignore", "aiset:project:ignore", "editor.settings.banner.ignore"_k,
                      "editor.settings.banner.ignoreTip"_k))
                act = Act::Ignore;
            delete_button();
            ui.close();
        } else if (ignored) {
            form.warning("ignored", "editor.settings.banner.ignored"_k);
            ui.open("buttons", line());
            if (press(form, "review", "aiset:project:review", "editor.settings.banner.review"_k,
                      "editor.settings.banner.reviewTip"_k))
                act = Act::Review;
            ui.close();
        } else if (r.applied) {
            const auto set = std::ranges::count_if(
                r.sources, [](const auto& kv) { return kv.second == ai::SettingSource::Project; });
            form.note("set", Text("editor.settings.banner.set"_k, Json{{"count", static_cast<i64>(set)}, {"0", file}}));
        } else if (!r.fileExists) {
            form.note("none", Text("editor.settings.banner.noFile"_k, Json{{"0", file}}));
        }
        // The warnings of the resolution. The box above already shows the error of a file that cannot be accepted.
        std::size_t shown = 0, more = 0;
        for (const std::string& w : r.config.warnings) {
            if (r.pendingTrust && !ignored && r.invalidError && w.find(r.invalidError->message) != std::string::npos)
                continue;
            if (shown < 5)
                form.warning("warning" + std::to_string(shown++), text(ai::escape_control_chars(w)));
            else
                ++more;
        }
        if (more > 0) form.note("moreWarnings", Text("editor.settings.banner.moreWarnings"_k, Json{{"0", more}}));
    }
    if (asking) {
        form.warning("deleteAsk", "editor.settings.banner.deleteAsk"_k);
        ui.open("confirm", line());
        if (press(form, "yes", "aiset:project:delete-ok", "editor.settings.banner.deleteYes"_k, {}, true, {},
                  ButtonStyle::Danger))
            act = Act::DeleteOk;
        if (press(form, "no", "aiset:project:delete-cancel", "editor.settings.banner.cancel"_k))
            act = Act::DeleteCancel;
        ui.close();
    }
    if (!aiProj_.actionError.empty()) form.note("actionError", text(aiProj_.actionError), true);
    ui.close();

    if (act == Act::None) return;
    switch (act) {
        case Act::Accept: ai_project_accept(); break;
        case Act::Ignore:
            aiProj_.ignoredHash = pendingHash;
            // The person has just seen this file: the rows are made again with it, so a Save soon after does not take
            // it for one that changed behind the page (the watch on the file can be a moment late).
            if (pendingHash != aiRolesProjectHash_ || pendingHash != aiSettings_.projectHash)
                (void)ai_settings_reload_keeping_edits(false);
            break;
        case Act::Review: aiProj_.ignoredHash.clear(); break;
        case Act::Delete: aiProj_.deleteAsk = true; break;
        case Act::DeleteOk:
            aiProj_.deleteAsk = false;
            ai_project_delete_file();
            break;
        case Act::DeleteCancel: aiProj_.deleteAsk = false; break;
        case Act::None: break;
    }
    ui.invalidate();
}

bool Editor::settings_ai_replace_question(SettingsForm& form, std::string_view from) {
    if (!aiProj_.replaceAsk || aiProj_.askFrom != from) return false;
    const AiProjectUi& p = ai_project_refresh();
    if (!p.have || !p.resolved.pendingTrust || p.resolved.fileHash != p.ignoredHash) {
        aiProj_.replaceAsk = false;  // nothing of the project's would be replaced any more
        return false;
    }
    form.warning("replaceAsk", "editor.settings.banner.replaceAsk"_k);
    form.ui.open("replace", line());
    const bool yes = press(form, "yes", "aiset:project:replace-ok", "editor.settings.banner.replaceYes"_k);
    const bool no = press(form, "no", "aiset:project:replace-cancel", "editor.settings.banner.cancel"_k);
    form.ui.close();
    if (yes || no) {
        aiProj_.replaceAsk = false;
        form.ui.invalidate();
    }
    return yes;
}

void Editor::restart_ai_roles(const ai::AiConfig& cfg) {
    std::set<std::string> stillTyping;
    std::map<std::string, ai::RoleConfig> restarted;
    std::string hash;
    if (ai_project_open()) {
        if (const AiProjectUi& p = ai_project_refresh(); p.have) hash = p.resolved.fileHash;
    }
    // A role the person changed that the files have changed since to something else: Save asks before writing over it.
    bool collided = false;
    if (aiRolesKeepEdits_ && aiRolesBase_) {  // the files changed under the page: the rows the person changed stay
        restarted = ai_roles_keep_edits(aiRolesEdit_, *aiRolesBase_, cfg);
        for (const std::string& name : aiRolesTyping_) {
            const auto was = aiRolesEdit_.find(name);
            if (was != aiRolesEdit_.end() && !ai_same_role(was->second, aiRolesBase_->role(name)))
                stillTyping.insert(name);
        }
        const ai::AiConfig user = ai_user_config();
        for (const char* name : ai::kAllRoles) {
            const auto typed = aiRolesEdit_.find(name);
            if (typed == aiRolesEdit_.end()) continue;
            const ai::RoleConfig before = aiRolesBase_->role(name), now = cfg.role(name);
            const bool filesChanged = hash != aiRolesProjectHash_ || !ai_same_role(user.role(name), aiRolesRead_[name]);
            collided = collided || (filesChanged && !ai_same_role(typed->second, before) &&
                                    !ai_same_role(now, before) && !ai_same_role(now, typed->second));
        }
        collided = collided || (aiRolesOutside_ && ai_roles_edited(restarted, cfg));
    } else {
        for (const char* name : ai::kAllRoles) restarted[name] = cfg.role(name);
    }
    aiRolesEdit_ = std::move(restarted);
    for (const char* name : ai::kAllRoles) aiRolesRead_[name] = ai_user_config().role(name);
    aiRolesOutside_ = collided;
    aiRolesProjectHash_ = hash;
    aiRolesTyping_ = std::move(stillTyping);
    aiRolesBase_ = cfg;
    aiRolesKeepEdits_ = false;
    aiRolesOpen_ = false;
}

bool Editor::ai_roles_pending() const {
    if (!aiRolesBase_ || (aiRolesOpen_ && !aiRolesKeepEdits_)) return false;  // they start again from the files
    return ai_roles_edited(aiRolesEdit_, *aiRolesBase_);
}

bool Editor::save_ai_roles(bool asDefaults, bool over) {
    if (pressed_by_agent()) {
        notify("editor.settings_roles.say.onlyYouCanSaveThe"_k, 2);
        return false;
    }
    if (!aiSettings_.loaded) return false;
    if (aiRolesOpen_) restart_ai_roles(ai_window_config());
    if (const std::string problem = ai_config_problem(); !problem.empty()) {
        notify(toolui::Text("editor.settings_roles.say.theRolesWereNotSaved"_k, Json{{"problem", problem}}), 2);
        return false;
    }
    const bool project = ai_project_open();
    if (project && ai_project_locked()) {
        notify("editor.settings_roles.say.theRolesWereNotSaved2"_k, 2);
        return false;
    }
    if (!over && aiRolesOutside_) {
        notify("editor.settings_roles.say.theRolesWereNotSaved3"_k, 2);
        return false;
    }
    // The project's file is compared before anything is written (Save as my defaults writes ai.json first).
    if (project && !over && ai::read_project_settings_file(projectDir_).hash != aiRolesProjectHash_) {
        ai_project_invalidate();
        (void)ai_settings_reload_keeping_edits(false);  // the rows not changed show the file, the changed ones stay
        restart_ai_roles(ai_window_config());
        aiRolesOutside_ = true;
        notify("editor.settings_roles.say.theRolesWereNotSaved4"_k, 2);
        return false;
    }
    if (project && over) ai_project_invalidate();  // written over the file as it is now
    std::optional<ai::ResolvedAiConfig> res;
    if (project) {
        if (const AiProjectUi& p = ai_project_refresh(); p.have) res = p.resolved;
    }
    const ai::AiConfig cfg = ai_window_config();
    const std::string path = user_ai_path(ai_user_config());
    if (project && !asDefaults) {
        if (!ai_project_replace_allowed("roles")) return false;  // the page asks; "Replace it" saves again
        if (!res) {
            notify("editor.settings_roles.say.thisProjectSAiSettings"_k, 2);
            return false;
        }
        // The project's file keeps only what differs from your defaults; a role you did not touch is not pinned.
        auto overrides = ai_project_overrides_for(*res, &aiRolesEdit_, nullptr, nullptr);
        if (!overrides) {
            notify(toolui::literal_text(overrides.error().to_string()), 2);
            return false;
        }
        bool outside = false;
        const std::string from = aiRolesProjectHash_;
        if (auto saved = ai_project_save(*overrides, over ? nullptr : &from, &outside); !saved) {
            aiRolesOutside_ = outside;
            notify(toolui::literal_text(saved.error().to_string()), 2);
            return false;
        }
        notify("editor.settings_roles.say.aiRolesSavedForThis"_k);
    } else {
        // A role the user did not change is not written: artist, audio, artCritic and reviewer follow the
        // orchestrator's and the worker's provider until they are set here (docs/AI_PROVIDERS.md).
        const ai::AiConfig wanted = ai_apply_edits(res ? res->config : cfg, &aiRolesEdit_, nullptr, nullptr);
        bool outside = false;
        if (auto saved = ai::save_roles(ai_roles_for_defaults(res ? res->inherited : cfg, aiRolesEdit_), path,
                                        over ? nullptr : &aiRolesRead_, &outside);
            !saved) {
            aiRolesOutside_ = outside;
            notify(toolui::literal_text(saved.error().to_string()), 2);
            return false;
        }
        if (auto loaded = ai_user_config_reload(); !loaded) {
            notify(toolui::Text("editor.settings_roles.say.savedButAiJsonNo"_k,
                                Json{{"error", loaded.error().to_string()}}),
                   2);
            return false;
        }
        if (auto kept = ai_project_after_defaults(wanted); !kept) {
            notify(toolui::Text("editor.settings_roles.say.yourDefaultsWereSavedIn"_k,
                                Json{{"path", path}, {"error", kept.error().to_string()}}),
                   2);
        } else {
            notify(toolui::Text(project ? toolui::TextKey("editor.settings.say.rolesDefaults"_k)
                                        : toolui::TextKey("editor.settings.say.rolesSaved"_k)));
        }
    }
    aiRolesOpen_ = true;  // the rows start again from the files
    aiRolesKeepEdits_ = false;
    return true;
}

void Editor::settings_roles_page(SettingsForm& form, bool footer) {
    Ui& ui = form.ui;
    if (footer) {
        if (!aiDetected_.load() || !aiSettings_.loaded) return;
    } else if (!settings_ai_ready(form, "roles.orchestrator")) {
        return;
    }
    if (aiRolesOpen_) restart_ai_roles(ai_window_config());
    const bool project = ai_project_open();
    // A copy: Reset re-resolves while the rows are declared.
    std::optional<ai::ResolvedAiConfig> res;
    if (project) {
        if (const AiProjectUi& p = ai_project_refresh(); p.have) res = p.resolved;
    }
    const bool locked = project && ai_project_locked();
    const bool broken = !ai_config_problem().empty();
    const Text lockedWhy = locked ? Text("editor.settings.banner.locked"_k) : Text("editor.settings.banner.broken"_k);

    if (footer) {
        const std::string path = project ? ai_project_settings_path() : user_ai_path(ai_user_config());
        form.note("saved", Text(project ? "editor.settings.roles.savedProject"_k : "editor.settings.roles.savedUser"_k,
                                Json{{"0", path}}));
        bool save = settings_ai_replace_question(form, "roles");
        const bool confirmed = save;
        bool revert = false, resetTab = false, defaults = false, refresh = false;
        ui.open("buttons", line());
        // Over a file that changed outside they are other buttons: a press on Save never turns into them.
        const bool over = aiRolesOutside_;
        if (press(form, over ? "saveOver" : "save", over ? "ai:roles:save-over" : "ai:roles:save",
                  over ? Text("editor.settings.banner.saveOver"_k) : Text("editor.settings.roles.save"_k),
                  project ? Text("editor.settings.roles.saveProjectTip"_k) : Text("editor.settings.roles.saveTip"_k),
                  !locked && !broken, lockedWhy, ButtonStyle::Primary))
            save = true;
        revert = press(form, "revert", "ai:roles:revert",
                       over ? Text("editor.settings.banner.reread"_k) : Text("editor.settings.roles.revert"_k),
                       "editor.settings.roles.revertTip"_k);
        if (project) {
            const bool sets = res && ai_group_source(*res, "/roles") == ai::SettingSource::Project;
            resetTab = press(form, "resetTab", "ai:roles:reset-tab", "editor.settings.roles.resetAll"_k,
                             "editor.settings.roles.resetAllTip"_k, !locked && sets,
                             locked ? lockedWhy : Text("editor.settings.roles.resetAllNone"_k));
            defaults =
                press(form, over ? "defaultsOver" : "defaults",
                      over ? "ai:roles:save-defaults-over" : "ai:roles:save-defaults",
                      over ? Text("editor.settings.banner.defaultsOver"_k) : Text("editor.settings.roles.defaults"_k),
                      Text("editor.settings.roles.defaultsTip"_k, Json{{"0", user_ai_path(ai_user_config())}}), !broken,
                      lockedWhy);
        }
        const bool checking = aiDetecting_.load();
        refresh = press(form, "refresh", "ai:roles:refresh", "editor.settings.roles.refresh"_k,
                        "editor.settings.roles.refreshTip"_k, !checking, "editor.settings.roles.checking"_k);
        ui.close();
        if (over)
            form.warning("outside", "editor.settings.banner.outside"_k);
        else if (ai_roles_pending())
            form.note("unsaved", "editor.settings.banner.unsaved"_k);
        if (checking) {
            form.note("checking", "editor.settings.roles.checking"_k);
            ui.wake_in(0.25);
        }
        if (save) {
            aiProj_.replaceOk = confirmed;
            save_ai_roles(false, over);
            aiProj_.replaceOk = false;
        }
        if (revert) {
            (void)ai_user_config_reload();
            aiRolesOpen_ = true;
            aiRolesKeepEdits_ = false;
        }
        if (resetTab) {
            if (auto done = ai_project_reset("/roles"); !done) {
                notify(toolui::literal_text(done.error().to_string()), 2);
            } else {
                aiRolesOpen_ = true;
                aiRolesKeepEdits_ = false;
                notify("editor.settings_roles.say.theRolesOfThisProject"_k);
            }
        }
        if (defaults) save_ai_roles(true, over);
        if (refresh) ai_refresh_providers();
        if (save || revert || resetTab || defaults || refresh) ui.invalidate();
        return;
    }

    settings_ai_banner(form);
    form.note("blurb", "editor.settings.roles.intro"_k);
    const ai::AiConfig cfg = ai_window_config();
    std::map<std::string, ProviderModels> models;  // copies: the detection thread replaces them
    std::vector<ai::ProviderStatus> status;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        models = aiModels_;
        status = aiStatus_;
    }
    std::string resetRole;
    for (int group = 0; group < ai::kRoleGroupCount; ++group) {
        form.heading("group" + std::to_string(group), text(ai::role_group_title(group)));
        for (const char* name : ai::kAllRoles) {
            if (ai::role_group(name) != group) continue;
            ai::RoleConfig& r = aiRolesEdit_[name];
            const std::string role = name;
            const std::string shown = ai::role_display_name(name);
            const bool orchestrator = role == ai::kRoleOrchestrator;
            form.row("roles." + role, [&] {
                ui.open("c", stack());
                ui.open("main", line());
                bool on = orchestrator || r.enabled;
                const Text onTip = orchestrator ? Text("editor.settings.roles.alwaysOn"_k)
                                   : ai::is_review_role(name)
                                       ? Text("editor.settings.roles.offReview"_k, Json{{"0", shown}})
                                       : Text("editor.settings.roles.off"_k, Json{{"0", shown}});
                if (check(form, "on", "ai:roles:enabled:" + role, "editor.settings.roles.enabled"_k, on, onTip,
                          !orchestrator, "editor.settings.roles.alwaysOn"_k))
                    r.enabled = on;
                const bool used = orchestrator || r.enabled;  // an off role keeps its settings, but they are not used
                const Text offWhy("editor.settings.roles.disabled"_k);

                std::vector<DropOption> providers;
                for (const auto& [pname, pc] : cfg.providers) {
                    if (ai::is_asset_only_kind(pc.kind)) continue;  // they generate assets, they cannot play a role
                    const auto st = std::ranges::find(status, pname, &ai::ProviderStatus::name);
                    DropOption option;
                    option.key = pname;
                    option.name = text(pname);
                    if (st != status.end()) {
                        if (!st->available)
                            option.name = Text("editor.settings.roles.unavailable"_k, Json{{"0", pname}});
                        option.tooltip = text(st->detail + (st->available ? "" : "\n" + st->hint));
                    }
                    providers.push_back(std::move(option));
                }
                std::string provider = r.provider;
                if (drop(form, "provider", "ai:roles:provider:" + role,
                         Text("editor.settings.roles.providerOf"_k, Json{{"0", shown}}), providers, provider, 150.0f,
                         {}, used, offWhy)) {
                    // Another provider: its default model and effort.
                    r = {provider, "", "", r.maxTokens, r.maxContextTokens, r.enabled};
                    aiRolesTyping_.erase(role);
                }

                const auto rstatus = std::ranges::find(status, r.provider, &ai::ProviderStatus::name);
                const auto listed = models.find(r.provider);
                const bool listOk = listed != models.end() && listed->second.error.empty();
                // A provider that could not list its models (Claude Code not installed or not logged in yet) still
                // offers the ones it always accepts, so picking it never leaves a bare text box.
                const auto pcfg = cfg.providers.find(r.provider);
                const std::vector<ai::ModelInfo> fallback = listOk || pcfg == cfg.providers.end()
                                                                ? std::vector<ai::ModelInfo>{}
                                                                : ai::fallback_models(pcfg->second.kind);
                const std::string listError = listed != models.end() ? listed->second.error : std::string();
                const std::vector<ai::ModelInfo>& list = listOk ? listed->second.models : fallback;
                const Text modelName("editor.settings.roles.modelOf"_k, Json{{"0", shown}});
                const std::string modelMark = "ai:roles:model:" + role;
                if (rstatus != status.end() && !rstatus->available) {
                    // Nothing to pick from: say why (the role keeps its model for when the provider is set up).
                    std::string none = "none";
                    const std::vector<DropOption> nothing = {{"none", "editor.settings.roles.notAvailable"_k}};
                    drop(form, "model", modelMark, modelName, nothing, none, 220.0f, {}, false,
                         text(rstatus->detail + "\n" + rstatus->hint));
                } else if ((listOk || !fallback.empty()) && !aiRolesTyping_.contains(role)) {
                    // The models the provider offers; "Other..." types one that is not in the list.
                    const auto def = std::ranges::find(list, "default", &ai::ModelInfo::id);
                    std::vector<DropOption> options;
                    DropOption first{"default", "editor.settings.roles.default"_k};
                    first.tooltip =
                        def == list.end() ? Text("editor.settings.roles.defaultTip"_k) : text(model_tip(*def));
                    options.push_back(std::move(first));
                    for (const ai::ModelInfo& m : list) {
                        if (m.id == "default") continue;  // the option above is the same choice
                        DropOption option;
                        option.key = m.id;
                        option.name = text(model_label(m));
                        option.tooltip = text(model_tip(m));
                        options.push_back(std::move(option));
                    }
                    if (!r.model.empty() && std::ranges::find(list, r.model, &ai::ModelInfo::id) == list.end())
                        options.push_back({r.model, text(r.model)});
                    options.push_back({"+other", "editor.settings.roles.other"_k});
                    std::string model = r.model.empty() ? std::string("default") : r.model;
                    if (drop(form, "model", modelMark, modelName, options, model, 220.0f,
                             listOk ? Text() : Text("editor.settings.roles.noList"_k, Json{{"0", listError}}), used,
                             offWhy)) {
                        if (model == "+other")
                            aiRolesTyping_.insert(role);
                        else
                            r.model = model == "default" ? std::string() : model;
                    }
                } else {
                    TextFieldProps props;
                    props.name = modelName;
                    props.placeholder = "editor.settings.roles.default"_k;
                    props.value = r.model;
                    props.tooltip = listError.empty() ? Text("editor.settings.roles.typeTip"_k)
                                                      : Text("editor.settings.roles.noList"_k, Json{{"0", listError}});
                    props.enabled = used;
                    props.reason = offWhy;
                    props.layout.width = 220.0f;
                    const TextFieldResult typed = text_field(ui, "typed", props);
                    form.mark(modelMark, "typed");
                    if (typed.changed || typed.committed) r.model = typed.value;
                    // Text that is empty or in the list sends the role back to the list.
                    if ((typed.committed || typed.cancelled) && (listOk || !fallback.empty()) &&
                        (r.model.empty() || std::ranges::find(list, r.model, &ai::ModelInfo::id) != list.end())) {
                        aiRolesTyping_.erase(role);
                    }
                }

                std::vector<DropOption> efforts;
                for (const char* e : kEfforts)
                    efforts.push_back(
                        {*e ? e : "default", *e ? text(e) : Text("editor.settings.roles.defaultEffort"_k)});
                std::string effort = r.effort.empty() ? std::string("default") : r.effort;
                if (std::ranges::none_of(efforts, [&](const DropOption& o) { return o.key == effort; }))
                    efforts.push_back({effort, text(effort)});
                if (drop(form, "effort", "ai:roles:effort:" + role,
                         Text("editor.settings.roles.effortOf"_k, Json{{"0", shown}}), efforts, effort, 130.0f,
                         "editor.settings.roles.effortTip"_k, used, offWhy))
                    r.effort = effort == "default" ? std::string() : effort;

                std::vector<DropOption> limits;
                for (const u64 n : kContextLimits) limits.push_back({std::to_string(n), text(context_label(n))});
                std::string context = std::to_string(r.maxContextTokens);
                if (std::ranges::none_of(limits, [&](const DropOption& o) { return o.key == context; }))
                    limits.push_back({context, text(context_label(r.maxContextTokens))});
                if (drop(form, "context", "ai:roles:context:" + role,
                         Text("editor.settings.roles.contextOf"_k, Json{{"0", shown}}), limits, context, 90.0f,
                         "editor.settings.roles.contextTip"_k, used, offWhy)) {
                    for (const u64 n : kContextLimits)
                        if (std::to_string(n) == context) r.maxContextTokens = n;
                }
                ui.close();

                if (res) {
                    const ai::SettingSource source = ai_group_source(*res, "/roles/" + role);
                    // A role the file does not name but that follows one it does (the artist and the audio role follow
                    // the worker): its value is the project's, and the way back is to reset the role it follows.
                    const bool named = res->overrides.is_object() && res->overrides.contains("roles") &&
                                       res->overrides["roles"].is_object() && res->overrides["roles"].contains(name);
                    ui.open("from", line());
                    panel_note(ui, "source",
                               Text(source == ai::SettingSource::Project && !named ? "editor.settings.roles.follows"_k
                                                                                   : "editor.settings.roles.from"_k,
                                    Json{{"0", std::string(ai_source_label(source))}}),
                               false, false, true);
                    if (source == ai::SettingSource::Project && named) {
                        const ai::RoleConfig back = res->inherited.role(name);
                        const std::string was = (res->inherited.role_enabled(name) ? "" : "off, ") + back.provider +
                                                " / " + (back.model.empty() ? "default" : back.model);
                        if (press(form, "reset", "ai:roles:reset:" + role, "editor.settings.roles.reset"_k,
                                  Text("editor.settings.roles.resetTip"_k, Json{{"0", was}}), !locked, lockedWhy))
                            resetRole = role;
                    }
                    ui.close();
                }
                ui.close();
            });
        }
    }
    if (resetRole.empty()) return;
    if (auto done = ai_project_reset("/roles/" + resetRole); !done) {
        notify(toolui::literal_text(done.error().to_string()), 2);
    } else {
        // This row only: it counts as untouched, so the rows start again from the files (the roles that follow this one
        // too) and only what the person changed in the others stays.
        if (aiRolesBase_) aiRolesEdit_[resetRole] = aiRolesBase_->role(resetRole);
        aiRolesTyping_.erase(resetRole);
        aiRolesKeepEdits_ = true;
        aiRolesOpen_ = true;
    }
    ui.invalidate();
}

}  // namespace fa::editor
