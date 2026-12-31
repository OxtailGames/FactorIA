// The Settings window: AI > Extensions, the plugins, skill folders and hooks the AI agents load besides FactorIA's own
// tools, from the person's ai.json ("extensions") and from the open project's .factoria/extensions.json, the skills with
// their switches per role and the trust a project's programs ask for (docs/AI_PROVIDERS.md, "Extensions";
// docs/SKILLS.md; docs/HOOKS.md). What says whether each one loads is read from disk aside. The draft is
// ai_extensions.cpp; the token savers, saved with it, are settings_savers_editor.cpp.
#include <algorithm>
#include <ctime>
#include <filesystem>
#include <mutex>
#include <set>

#include "editor_internal.h"
#include "fa/ai/command_hooks.h"
#include "fa/ai/extension_plan.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/toolui/widgets/text.h"
#include "settings_ai_parts.h"
#include "settings_dock.h"

namespace fa::editor {

using namespace toolui;
using namespace aipage;
using toolui::Text;  // not the scene's Text component

namespace {

namespace stdfs = std::filesystem;

bool role_on(const ai::Extension& e, const char* role) {
    if (!e.roles.empty()) return std::ranges::find(e.roles, std::string(role)) != e.roles.end();
    return std::ranges::any_of(ai::kDefaultExtensionRoles, [&](const char* r) { return std::string_view(r) == role; });
}

// Switches one role of an entry; an entry that lists exactly the default roles goes back to listing none.
void toggle_role(ai::Extension& e, const char* role) {
    std::vector<std::string> now;
    for (const char* r : ai::kAllRoles)
        if (role_on(e, r)) now.push_back(r);
    const auto it = std::ranges::find(now, std::string(role));
    if (it != now.end())
        now.erase(it);
    else
        now.push_back(role);
    std::set<std::string> have(now.begin(), now.end()), def;
    for (const char* r : ai::kDefaultExtensionRoles) def.insert(r);
    e.roles = have == def ? std::vector<std::string>{} : now;
}

std::string status_key(const ai::Extension& e) {
    return std::string(ai::extension_kind_name(e.kind)) + ":" + e.source + ":" + e.name;
}

// "name" for a folder: its last part, of letters, digits, '_' and '-'.
std::string derive_name(const std::string& path) {
    const stdfs::path at = utf8_path(path);
    std::string base = utf8_string(at.filename());
    if (base.empty()) base = utf8_string(at.parent_path().filename());
    if (const auto dot = base.rfind(".zip"); dot != std::string::npos && dot + 4 == base.size()) base.erase(dot);
    std::string out;
    for (char c : base) out += (std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-') ? c : '-';
    if (out.size() > ai::kMaxExtensionName) out.resize(ai::kMaxExtensionName);
    return out;
}

// ~/x for a path inside the home folder (what ai.json should hold: it works on every computer it is copied to).
std::string with_tilde(const std::string& path) {
    const std::string home = home_dir();
    if (home.empty()) return path;
    const stdfs::path rel = utf8_path(path).lexically_relative(utf8_path(home));
    if (rel.empty() || *rel.begin() == ".." || rel.is_absolute()) return path;
    return rel == "." ? "~" : "~/" + fs::path_to_utf8(rel);  // forward slashes on every system: the file travels
}

// The commands a hooks object would run, one per line.
std::string hook_commands(const Json& hooks) {
    std::string out;
    if (!hooks.is_object()) return out;
    for (const auto& [event, groups] : hooks.items()) {
        if (!groups.is_array()) continue;
        for (const Json& group : groups) {
            if (!group.is_object() || !group.contains("hooks") || !group["hooks"].is_array()) continue;
            for (const Json& h : group["hooks"]) {
                if (!h.is_object()) continue;
                std::string what;
                for (const char* key : {"command", "prompt", "url", "type"}) {
                    const auto it = h.find(key);
                    if (it != h.end() && it->is_string()) {
                        what = it->get<std::string>();
                        break;
                    }
                }
                if (what.empty()) what = "hook";
                out += (out.empty() ? "" : "\n") + event + ": " + what;
            }
        }
    }
    return out;
}

i64 hook_events(const Json& hooks) { return hooks.is_object() ? static_cast<i64>(hooks.size()) : 0; }

std::string string_of(const Json& j, const char* key) {
    if (!j.is_object()) return {};
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool flag_of(const Json& j, const char* key, bool otherwise) {
    if (!j.is_object()) return otherwise;
    const auto it = j.find(key);
    return it != j.end() && it->is_boolean() ? it->get<bool>() : otherwise;
}

const Json& array_of(const Json& j, const char* key) {
    static const Json empty = Json::array();
    if (!j.is_object()) return empty;
    const auto it = j.find(key);
    return it != j.end() && it->is_array() ? *it : empty;
}

// What two looks differ in, for waking the window only when there is something new to show.
bool same_look(const AiExtensionsLook& a, const AiExtensionsLook& b) {
    return a.status == b.status && a.hooks == b.hooks && a.trusted == b.trusted && a.denied == b.denied &&
           std::ranges::equal(a.skills, b.skills, [](const ai::SkillInfo& x, const ai::SkillInfo& y) {
               return x.name == y.name && x.enabled == y.enabled && x.problem == y.problem &&
                      x.shadowedBy == y.shadowedBy && x.description == y.description && x.roles == y.roles &&
                      x.entry == y.entry;
           });
}

}  // namespace

// What says whether each extension and skill loads: the folders and the settings files, read aside. Looked at again
// when the draft or a file of the project changed, and once a second while such a page is in sight (the person's own
// files are watched by nothing else).
void Editor::look_at_ai_extensions() {
    SettingsDock& d = settings_dock();
    AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
    if (!aiSettings_.loaded) return;
    if (d.extLook.ready()) {
        AiExtensionsLook look = d.extLook.take();
        if (look.project == projectDir_ && look.trustGen != aiTrustGen_) {
            x.statusAt = -10;  // begun before the trust or the draft changed: look again, with what holds now
        } else if (look.project == projectDir_) {
            x.projectTrusted = x.projectTrusted && look.trusted;
            const bool news = !d.extHave || !same_look(look, d.extSeen);
            d.extSeen = std::move(look);
            d.extHave = true;
            if (news) shell_->ui().invalidate();
        }
    }
    const FilesDue timer = in_view() ? files_look(time_ - d.extAt, false, false, 1.0) : FilesDue{};
    if (timer.wakeIn >= 0.0) wake_in(timer.wakeIn, "extensions");
    const bool stale =
        x.statusAt < 0 || d.extRevision != files_revision() || (d.extHave && d.extSeen.project != projectDir_);
    if ((!stale && !timer.due) || d.extLook.running()) return;
    d.extAt = time_;
    d.extRevision = files_revision();
    x.statusAt = 0;
    AiExtensionsLook asked;
    asked.project = projectDir_;
    asked.trustGen = aiTrustGen_;
    ai::ExtensionContext ctx;
    ctx.projectDir = projectDir_;
    ctx.trustPath = ai::extensions_trust_path(aiSettings_.path);
    ctx.dropStaleTrust = false;
    const ai::AiConfig cfg = ai_user_config();
    const bool programs = x.projectExists || !x.claudeHash.empty();
    auto work = [asked, ctx, cfg, user = x.user, project = x.project, trusted = x.projectTrusted, programs,
                 projectHash = x.projectHash, claudeHash = x.claudeHash](const std::atomic<bool>&) {
        AiExtensionsLook out = asked;
        out.trusted = trusted;
        if (!ctx.projectDir.empty() && programs) {
            // A file may have changed since the draft read it (an AI edited it): the trust is for the bytes read.
            const ai::ProjectExtensions disk = ai::load_project_extensions(ctx.projectDir);
            const ai::ClaudeProjectSettings claude = ai::load_claude_project_settings(ctx.projectDir);
            out.trusted =
                trusted && disk.hash == projectHash && claude.hash == claudeHash &&
                ai::project_extensions_trusted(ctx.trustPath, ctx.projectDir, disk.hash, nullptr, false, claude.hash);
        }
        for (const auto* list : {&user, &project}) {
            for (const ai::Extension& e : *list)
                out.status[status_key(e)] = ai::resolve_extension(e, ctx, out.trusted).problem;
        }
        ai::SkillsContext skills;
        skills.projectDir = ctx.projectDir;
        out.skills = ai::scan_skills(user, project, skills);
        out.hooks = ai::hooks_report(cfg, ctx, "", 25);
        if (!ctx.projectDir.empty())
            for (const ai::DeniedTool& denied : ai::find_denied_factoria_tools(ctx.projectDir))
                out.denied.push_back(ai::format_denied_tool(denied));
        return out;
    };
    d.extLook.start_quiet(
        "extensions", std::move(work),
        [had = d.extHave, seen = d.extSeen](const AiExtensionsLook& look) { return !had || !same_look(look, seen); });
}

bool Editor::ai_extensions_pending() const { return aiSettings_.loaded && ai_extensions_edited(aiSettings_.ext); }

bool Editor::ai_extensions_edited(const AiSettingsDraft::ExtensionsDraft& x) {
    return x.savers != x.saversLoaded ||
           ai::extensions_to_json({x.user, x.inherit}, true) !=
               ai::extensions_to_json({x.userLoaded, x.inheritLoaded}, true) ||
           ai::extensions_to_json({x.project, true}, false) != ai::extensions_to_json({x.projectLoaded, true}, false);
}

// Writes the extensions and the savers to ai.json and the project's entries to its file, each only when the draft
// changed it. The person alone: what it writes are programs that the next run starts.
bool Editor::save_ai_extensions(bool over) {
    if (pressed_by_agent()) {
        notify("editor.settings_extensions.say.onlyYouCanSaveThe"_k, 2);
        return false;
    }
    AiSettingsDraft& d = aiSettings_;
    AiSettingsDraft::ExtensionsDraft& x = d.ext;
    if (!d.loaded) return false;
    x.saveError.clear();
    if (const std::string problem = ai_config_problem(); !problem.empty()) {
        x.saveError = "Nothing was saved, ai.json could not be read: " + problem;
        return false;
    }
    const std::string trustPath = ai::extensions_trust_path(d.path);
    const ai::ExtensionsConfig mine{x.user, x.inherit}, read{x.userLoaded, x.inheritLoaded};
    const bool userChanged = ai::extensions_to_json(mine, true) != ai::extensions_to_json(read, true);
    const bool saversChanged = x.savers != x.saversLoaded;
    const bool projectChanged =
        !projectDir_.empty() && x.projectError.empty() &&
        ai::extensions_to_json({x.project, true}, false) != ai::extensions_to_json({x.projectLoaded, true}, false);
    // Looked at before ai.json is written: a project file that changed leaves everything as it was.
    if (projectChanged && !over && ai::load_project_extensions(projectDir_).hash != x.projectHash) {
        x.changedOutside = true;
        x.saveError = "Nothing was saved: .factoria/extensions.json changed outside since this page read it. Read the "
                      "file again to drop your changes, or save anyway to write yours over it.";
        return false;
    }
    bool outside = false;
    Result<void> saved;
    if (userChanged || saversChanged) {
        ai::UserExtensionSections write{userChanged ? &mine : nullptr, saversChanged ? &x.savers : nullptr};
        const ai::UserExtensionSections expected{&read, &x.saversLoaded};
        saved = ai::save_extension_sections(write, d.path, over ? nullptr : &expected, &outside);
    }
    const bool userSaved = saved && (userChanged || saversChanged);
    if (saved && projectChanged) {
        const ai::ProjectExtensions disk = ai::load_project_extensions(projectDir_);
        const ai::ClaudeProjectSettings claude = ai::load_claude_project_settings(projectDir_);
        const bool wasTrusted =
            x.projectTrusted && disk.hash == x.projectHash && claude.hash == x.claudeHash &&
            ai::project_extensions_trusted(trustPath, projectDir_, disk.hash, nullptr, false, claude.hash);
        saved = ai::save_project_extensions(x.project, projectDir_, over ? nullptr : &x.projectHash, &outside);
        // The person just edited this file here, with its content on screen: a trust they had given carries over.
        if (saved && wasTrusted) {
            const ai::ProjectExtensions now = ai::load_project_extensions(projectDir_);
            if (now.exists) saved = ai::trust_project_extensions(trustPath, projectDir_, now.hash, claude.hash);
        }
    }
    if (!saved) {
        x.changedOutside = outside;
        x.saveError = saved.error().to_string();
        if (!userSaved) return false;
        // ai.json is written and the project's file is not: what was written is no longer unsaved.
        x.userLoaded = x.user;
        x.inheritLoaded = x.inherit;
        x.saversLoaded = x.savers;
        x.saveError = "The changes of ai.json were saved, those of the project's file were not. " + x.saveError;
        (void)ai_user_config_reload();
        return false;
    }
    if (auto loaded = ai_user_config_reload(); !loaded) {
        x.saveError = "Saved, but ai.json no longer loads: " + loaded.error().to_string();
        return false;
    }
    ai_settings_load(ai_user_config(), AiDraftKeep::Typed);  // the other pages keep what they had typed
    ai_extensions_load(ai_user_config());
    notify("editor.settings_extensions.say.extensionsAndTokenSaversSaved"_k);
    if (!aiDetecting_.load()) ai_refresh_providers();
    return true;
}

// The footer of the Extensions and Token savers pages: they are one Save.
void Editor::settings_extensions_footer(SettingsForm& form) {
    if (!aiDetected_.load() || !aiSettings_.loaded) return;
    Ui& ui = form.ui;
    AiSettingsDraft& d = aiSettings_;
    AiSettingsDraft::ExtensionsDraft& x = d.ext;
    const bool broken = !ai_config_problem().empty();
    const Text why = "editor.settings.banner.broken"_k;
    const bool pending = ai_extensions_pending();
    form.note("where", Text(projectDir_.empty() ? "editor.settings.extensions.whereUser"_k
                                                : "editor.settings.extensions.whereProject"_k,
                            Json{{"0", d.path}}));
    if (!x.saveError.empty()) form.note("error", text(x.saveError), true);
    ui.open("buttons", line());
    // Over a file that changed outside it is another button: a press on Save never turns into it.
    const bool over = x.changedOutside;
    const bool save =
        press(form, over ? "saveOver" : "save", over ? "aiset:ext:save-over" : "aiset:ext:save",
              over ? Text("editor.settings.banner.saveOver"_k) : Text("editor.settings.extensions.save"_k),
              "editor.settings.extensions.saveTip"_k, !broken, why, ButtonStyle::Primary);
    const bool revert =
        press(form, "revert", "aiset:ext:revert",
              over ? Text("editor.settings.banner.reread"_k) : Text("editor.settings.extensions.revert"_k),
              "editor.settings.extensions.revertTip"_k, pending || over, "editor.settings.extensions.nothing"_k);
    ui.close();
    if (pending) form.note("unsaved", "editor.settings.banner.unsaved"_k);
    if (save) save_ai_extensions(over);
    if (revert) {
        (void)ai_user_config_reload();
        ai_extensions_load(ai_user_config());
    }
    if (save || revert) ui.invalidate();
}

void Editor::settings_extensions_page(SettingsForm& form, bool footer) {
    if (footer) {
        settings_extensions_footer(form);
        return;
    }
    if (!settings_ai_ready(form, "extensions.list")) return;
    Ui& ui = form.ui;
    SettingsDock& dock = settings_dock();
    AiSettingsDraft& d = aiSettings_;
    AiSettingsDraft::ExtensionsDraft& x = d.ext;
    const bool have = dock.extHave && dock.extSeen.project == projectDir_;
    const auto problem_of = [&](const ai::Extension& e) -> const std::string* {
        if (!have) return nullptr;
        const auto it = dock.extSeen.status.find(status_key(e));
        return it == dock.extSeen.status.end() ? nullptr : &it->second;
    };
    const auto changed = [&] {
        x.statusAt = -10;  // looked at again
        ui.invalidate();
    };
    const auto role_checks = [&](const std::string& mark, const auto& on, const auto& flip, bool enabled) {
        ui.open("roles", line());
        for (const char* r : ai::kAllRoles) {
            bool value = on(r);
            const bool review = std::string_view(r) == ai::kRoleArtCritic || std::string_view(r) == ai::kRoleReviewer;
            if (check(form, r, mark + r, text(ai::role_display_name(r)), value,
                      review ? Text("editor.settings.extensions.reviewRole"_k) : Text(), enabled))
                flip(r, value);
        }
        ui.close();
    };

    // ---- The list
    form.block("extensions.list", [&] {
        panel_note(ui, "what", "editor.settings.extensions.intro"_k, false, true, true);
        if (x.user.empty() && x.project.empty())
            panel_note(ui, "none", "editor.settings.extensions.noneYet"_k, false, true, true);
        std::vector<ai::Extension>* removeFrom = nullptr;
        std::size_t remove = 0;
        for (std::vector<ai::Extension>* list : {&x.user, &x.project}) {
            const bool project = list == &x.project;
            for (std::size_t i = 0; i < list->size(); ++i) {
                ai::Extension& e = (*list)[i];
                const std::string key = std::string(ai::extension_kind_name(e.kind)) + ":" + e.name;
                ui.open((project ? "p:" : "u:") + key, stack());
                ui.open("head", line());
                if (check(form, "on", "aiset:ext:enabled:" + key, text(e.name), e.enabled,
                          "editor.settings.extensions.onTip"_k))
                    changed();
                panel_note(ui, "kind",
                           Text("editor.settings.extensions.entry"_k,
                                Json{{"0", std::string(ai::extension_kind_name(e.kind))},
                                     {"1", std::string(ui.strings().resolve(
                                               project ? Text("editor.settings.extensions.fromProject"_k)
                                                       : Text("editor.settings.extensions.fromYou"_k)))}}),
                           false, false, true);
                const std::string* problem = problem_of(e);
                if (!e.enabled)
                    panel_note(ui, "state", "editor.settings.extensions.off"_k, false, false, true);
                else if (!problem)
                    panel_note(ui, "state", "editor.settings.extensions.looking"_k, false, false, true);
                else if (problem->empty())
                    panel_note(ui, "state", "editor.settings.extensions.ready"_k, false, false, false);
                else
                    panel_note(ui, "state",
                               problem->starts_with("it comes from this project")
                                   ? Text("editor.settings.extensions.notTrusted"_k)
                                   : Text("editor.settings.extensions.cannotLoad"_k),
                               true, false, false);
                if (press(form, "remove", "aiset:ext:remove:" + key, "editor.settings.extensions.remove"_k)) {
                    removeFrom = list;
                    remove = i;
                }
                ui.close();
                if (e.kind == ai::ExtensionKind::Hooks)
                    panel_note(ui, "where", text(hook_commands(e.hooks)), false, true, true);
                else
                    panel_note(ui, "where", text(!e.plugin.empty() ? e.plugin : e.path), false, true, true);
                if (problem && !problem->empty() && e.enabled) panel_note(ui, "why", text(*problem), true, true, false);
                role_checks(
                    "aiset:ext:role:" + key + ":", [&](const char* r) { return role_on(e, r); },
                    [&](const char* r, bool) {
                        toggle_role(e, r);
                        changed();
                    },
                    true);
                ui.close();
            }
        }
        if (removeFrom) {
            removeFrom->erase(removeFrom->begin() + static_cast<std::ptrdiff_t>(remove));
            changed();
        }
    });

    // ---- Skills: FactorIA's own, the person's, the project's and those of the folders above (docs/SKILLS.md)
    form.block("extensions.skills", [&] {
        panel_note(ui, "what", "editor.settings.extensions.skillsWhat"_k, false, true, true);
        if (!have) {
            panel_note(ui, "looking", "editor.settings.extensions.looking"_k, false, false, true);
            return;
        }
        if (dock.extSeen.skills.empty())
            panel_note(ui, "none", "editor.settings.extensions.noSkills"_k, false, true, true);
        // A change is kept as a skill entry of the list above, so Save writes it like any other. The draft's entry
        // also says what the skill is now: the folders are looked at again only a moment after a change.
        const auto draft_of = [&](const ai::SkillInfo& s) -> ai::Extension* {
            if (!s.entry.empty()) {
                for (ai::Extension& e : s.entryScope == "project" ? x.project : x.user)
                    if (e.kind == ai::ExtensionKind::Skill && e.name == s.entry) return &e;
                return nullptr;
            }
            // Made here since the last look.
            for (ai::Extension& e : s.source == "project" && !projectDir_.empty() ? x.project : x.user)
                if (e.kind == ai::ExtensionKind::Skill && e.name == s.name.substr(0, ai::kMaxExtensionName) &&
                    utf8_path(e.path).filename() == utf8_path(s.dir).filename())
                    return &e;
            return nullptr;
        };
        const auto entry_of = [&](const ai::SkillInfo& s) -> ai::Extension& {
            if (ai::Extension* made = draft_of(s)) return *made;
            const bool project = s.source == "project" && !projectDir_.empty();
            std::vector<ai::Extension>& list = project ? x.project : x.user;
            std::string name = s.name.substr(0, ai::kMaxExtensionName);
            const auto taken = [&](const ai::Extension& e) {
                return e.kind == ai::ExtensionKind::Skill && e.name == name;
            };
            for (int n = 2; std::ranges::any_of(list, taken); ++n)
                name = s.name.substr(0, ai::kMaxExtensionName - 4) + "-" + std::to_string(n);
            ai::Extension e;
            e.kind = ai::ExtensionKind::Skill;
            e.name = name;
            e.source = project ? "project" : "user";
            if (s.is_engine())
                e.path = s.dir;
            else if (project)
                e.path = fs::path_to_utf8(utf8_path(s.dir).lexically_relative(utf8_path(projectDir_)));
            else
                e.path = with_tilde(s.dir);
            list.push_back(std::move(e));
            return list.back();
        };
        for (const ai::SkillInfo& s : dock.extSeen.skills) {
            const bool usable = s.problem.empty() && s.shadowedBy.empty();
            const bool open = x.openSkill == s.name;
            ui.open("skill:" + s.name + ":" + s.source, stack());
            ui.open("head", line());
            const ai::Extension* made = draft_of(s);
            bool enabled = made ? made->enabled : s.enabled;
            if (check(form, "on", "aiset:ext:skill:enabled:" + s.name, text(s.name), enabled,
                      "editor.settings.extensions.skillOnTip"_k, usable,
                      s.problem.empty() ? Text("editor.settings.extensions.replaced"_k, Json{{"0", s.shadowedBy}})
                                        : text(s.problem))) {
                entry_of(s).enabled = enabled;
                changed();
            }
            panel_note(ui, "from",
                       s.source == "engine" ? Text("editor.settings.extensions.fromEngine"_k)
                       : s.source == "user" ? Text("editor.settings.extensions.fromYou"_k)
                                            : Text("editor.settings.extensions.fromProject"_k),
                       false, false, true);
            if (!s.problem.empty())
                panel_note(ui, "state", "editor.settings.extensions.cannotLoad"_k, true, false, false);
            if (press(form, "more", "aiset:ext:skill:open:" + s.name,
                      open ? Text("editor.settings.extensions.less"_k) : Text("editor.settings.extensions.more"_k))) {
                x.openSkill = open ? std::string() : s.name;
                ui.invalidate();
            }
            ui.close();
            if (open) {
                panel_note(ui, "about", text(s.description), false, true, true);
                if (!s.is_engine()) panel_note(ui, "dir", text(s.dir), false, true, true);
                if (!s.problem.empty()) panel_note(ui, "why", text(s.problem + " " + s.fix), true, true, false);
                const ai::Extension* drafted = draft_of(s);
                const std::vector<std::string> now = !drafted                 ? s.effective_roles()
                                                     : drafted->roles.empty() ? s.defaultRoles
                                                                              : drafted->roles;
                role_checks(
                    "aiset:ext:skill:role:" + s.name + ":",
                    [&](const char* r) { return std::ranges::find(now, std::string(r)) != now.end(); },
                    [&](const char* r, bool on) {
                        std::vector<std::string> next;
                        for (const char* all : ai::kAllRoles) {
                            const bool wanted =
                                std::string_view(all) == r ? on : std::ranges::find(now, std::string(all)) != now.end();
                            if (wanted) next.push_back(all);
                        }
                        const std::set<std::string> have_(next.begin(), next.end()),
                            def(s.defaultRoles.begin(), s.defaultRoles.end());
                        entry_of(s).roles = have_ == def ? std::vector<std::string>{} : next;
                        changed();
                    },
                    usable);
            }
            ui.close();
        }
    });

    // ---- Add a folder
    form.block("extensions.add", [&] {
        std::vector<DropOption> kinds = {{"plugin", "editor.settings.extensions.kindPlugin"_k},
                                         {"skill", "editor.settings.extensions.kindSkill"_k},
                                         {"installed", "editor.settings.extensions.kindInstalled"_k}};
        static const char* const kKinds[] = {"plugin", "skill", "installed"};
        std::string kind = kKinds[std::clamp(x.addKind, 0, 2)];
        ui.open("first", line());
        if (drop(form, "kind", "aiset:ext:addkind", "editor.settings.extensions.kind"_k, kinds, kind, 220.0f,
                 "editor.settings.extensions.kindTip"_k)) {
            x.addKind = kind == "skill" ? 1 : kind == "installed" ? 2 : 0;
            ui.invalidate();
        }
        field(form, "path", "aiset:ext:addpath", "editor.settings.extensions.path"_k,
              text(x.addKind == 2 ? "superpowers@claude-plugins-official" : "~/my-plugins/notes"), x.addPath, 0.0f,
              x.addKind == 2 ? Text("editor.settings.extensions.installedTip"_k)
                             : Text("editor.settings.extensions.pathTip"_k));
        if (x.addKind != 2 && press(form, "browse", "aiset:ext:browse", "editor.settings.extensions.browse"_k))
            x.browse = true;  // the system's dialog opens after the build
        ui.close();
        ui.open("second", line());
        field(form, "name", "aiset:ext:addname", "editor.settings.extensions.name"_k,
              "editor.settings.extensions.nameHint"_k, x.addName, 180.0f, "editor.settings.extensions.nameTip"_k);
        check(form, "project", "aiset:ext:addproject", "editor.settings.extensions.onlyProject"_k, x.addToProject,
              "editor.settings.extensions.onlyProjectTip"_k, !projectDir_.empty(),
              "editor.settings.extensions.noProject"_k);
        const bool add = press(form, "add", "aiset:ext:add", "editor.settings.extensions.add"_k,
                               "editor.settings.extensions.addTip"_k);
        ui.close();
        if (add) {
            add_ai_extension();
            changed();
        }
        if (!x.addError.empty()) panel_note(ui, "error", text(x.addError), true, true, false);
    });

    // ---- Hooks: paste, what is saved and what ran
    form.block("extensions.hooks", [&] {
        ui.open("toggle", line());
        if (press(form, "paste", "aiset:ext:hooks",
                  x.showHooks ? Text("editor.settings.extensions.hideHooks"_k)
                              : Text("editor.settings.extensions.pasteHooks"_k),
                  "editor.settings.extensions.hooksTip"_k)) {
            x.showHooks = !x.showHooks;
            x.hooksMessage.clear();
            x.hooksText.clear();  // nothing that is not seen is imported later
            ui.invalidate();
        }
        ui.close();
        if (x.showHooks) {
            TextAreaProps area;
            area.name = "editor.settings.extensions.hooksText"_k;
            area.value = x.hooksText;
            area.placeholder = text("{\"hooks\": {\"PostToolUse\": [...]}}");
            area.maxLength = 200000;
            area.rows = 5;
            area.maxRows = 14;
            const TextAreaResult typed = text_area(ui, "text", area);
            form.mark("aiset:ext:hooks-text", "text");
            if (typed.changed || typed.committed) x.hooksText = typed.value;
            ui.open("row", line());
            field(form, "name", "aiset:ext:hooks-name", "editor.settings.extensions.name"_k, text("hooks"), x.hooksName,
                  180.0f);
            check(form, "project", "aiset:ext:hooks-project", "editor.settings.extensions.onlyProject"_k,
                  x.addToProject, {}, !projectDir_.empty(), "editor.settings.extensions.noProject"_k);
            const bool import =
                press(form, "import", "aiset:ext:hooks-import", "editor.settings.extensions.importHooks"_k);
            ui.close();
            if (import) {
                import_ai_hooks();
                changed();
            }
            if (!x.hooksMessage.empty()) panel_note(ui, "message", text(x.hooksMessage), x.hooksFailed, true, false);
        }
        if (!have) {
            panel_note(ui, "looking", "editor.settings.extensions.looking"_k, false, false, true);
            return;
        }
        const Json& report = dock.extSeen.hooks;
        panel_note(ui, "asSaved", "editor.settings.extensions.asSaved"_k, false, true, true);
        std::size_t handlers = 0;
        for (const Json& e : array_of(report, "entries")) {
            const auto events = e.is_object() ? e.find("events") : e.end();
            if (!e.is_object() || events == e.end() || !events->is_object()) continue;
            const std::string problem = string_of(e, "problem");
            const bool on = flag_of(e, "enabled", true);
            for (const auto& [event, groups] : events->items()) {
                if (!groups.is_array()) continue;
                for (const Json& g : groups) {
                    for (const Json& h : array_of(g, "handlers")) {
                        const std::string matcher = string_of(g, "matcher");
                        const bool engineEvent = event == "beforeCommand" || event == "afterCommand";
                        const Text runs = engineEvent ? Text("editor.settings.extensions.runsEngine"_k)
                                          : flag_of(h, "runsHere", false)
                                              ? Text("editor.settings.extensions.runsAll"_k)
                                              : Text("editor.settings.extensions.runsClaude"_k);
                        panel_note(ui, "handler" + std::to_string(handlers++),
                                   text(string_of(e, "name") + "  " + event + "  " +
                                        (matcher.empty() ? std::string("(all)") : matcher) + "  " +
                                        string_of(h, "type") + ": " + string_of(h, "target") + "  (" +
                                        std::string(ui.strings().resolve(runs)) + ")"),
                                   false, true, !on || !problem.empty());
                    }
                }
            }
            if (!problem.empty() && on)
                panel_note(ui, "problem" + std::to_string(handlers), text(string_of(e, "name") + ": " + problem), true,
                           true, false);
        }
        if (handlers == 0) panel_note(ui, "noHooks", "editor.settings.extensions.noHooks"_k, false, true, true);
        if (const std::string broken = string_of(report, "projectFileError"); !broken.empty())
            panel_note(ui, "fileError", Text("editor.settings.extensions.fileIgnored"_k, Json{{"0", broken}}), true,
                       true, false);
        std::size_t notRun = 0;
        for (const Json& n : array_of(report, "notRun"))
            if (n.is_string())
                panel_note(ui, "notRun" + std::to_string(notRun++), text(n.get<std::string>()), false, true, true);

        const Json& runs = array_of(report, "recentRuns");
        i64 failed = 0;
        for (const Json& r : runs) failed += flag_of(r, "failed", false) ? 1 : 0;
        ui.open("runs", line());
        panel_note(ui, "count",
                   Text("editor.settings.extensions.runs"_k, Json{{"0", static_cast<i64>(runs.size())}, {"1", failed}}),
                   failed > 0, false, false);
        if (press(form, "clear", "aiset:ext:hooks-clear", "editor.settings.extensions.clearRuns"_k, {}, !runs.empty(),
                  "editor.settings.extensions.noRuns"_k)) {
            ai::clear_recent_hook_runs();
            changed();
        }
        ui.close();
        const i64 now = static_cast<i64>(std::time(nullptr));
        int row = 0;
        for (auto it = runs.end(); it != runs.begin() && row < 25; ++row) {
            const Json& r = *--it;
            if (!r.is_object()) continue;
            const auto started = r.find("startedMs");
            const i64 at = started != r.end() && started->is_number() ? started->get<i64>() / 1000 : 0;
            const bool bad = flag_of(r, "failed", false);
            std::string result = flag_of(r, "timedOut", false) ? "timed out" : bad ? "failed" : "ok";
            if (const std::string decision = string_of(r, "decision"); !bad && !decision.empty()) result = decision;
            NodeDesc desc;
            desc.kind = "label";
            desc.role = Role::Text;
            desc.text = text(format_clock(at, now) + "  " + string_of(r, "event") + "  " + string_of(r, "matched") +
                             "  " + string_of(r, "extension") + ": " + string_of(r, "target") + "  " + result);
            std::string tip;
            for (const char* key : {"error", "reason", "output", "stderr"}) {
                const std::string said = string_of(r, key);
                if (!said.empty()) tip += (tip.empty() ? "" : "\n") + std::string(key) + ": " + said;
            }
            desc.tooltip = text(std::move(tip));
            desc.look.tabular = true;
            desc.look.wrap = true;
            desc.decor.ink = bad ? ColorRole::Danger : ColorRole::TextDim;
            desc.layout.shrink = 0.0f;
            const std::string key = "run" + std::to_string(row);
            ui.leaf(key, desc);
            if (row == 0) form.mark("aiset:ext:hookrun:first", key);
        }
    });

    form.row("extensions.inherit", [&] {
        SwitchProps props;
        props.name = "editor.settings.row.extensions.inherit"_k;
        props.hideName = true;
        props.value = x.inherit;
        props.tooltip = "editor.settings.doc.extensions.inherit"_k;
        const ToggleResult flipped = toggle_switch(ui, "v", props);
        form.mark("aiset:ext:inherit", "v");
        if (flipped.changed) {
            x.inherit = flipped.on;
            ui.invalidate();
        }
    });

    // ---- The project's trust
    form.block("extensions.trust", [&] {
        if (projectDir_.empty()) {
            panel_note(ui, "none", "editor.settings.extensions.noProject"_k, false, true, true);
            return;
        }
        i64 programs = 0;
        for (const ai::Extension& e : x.project) programs += e.runs_program() ? 1 : 0;
        const bool claudeRuns = !x.claudeHash.empty();
        const std::string trustPath = ai::extensions_trust_path(d.path);
        if (!x.projectError.empty())
            panel_note(ui, "ignored", Text("editor.settings.extensions.fileIgnored"_k, Json{{"0", x.projectError}}),
                       true, true, false);
        if (x.projectError.empty() && !x.projectExists && x.project.empty() && !claudeRuns) {
            panel_note(ui, "noFile", "editor.settings.extensions.noFile"_k, false, true, true);
        } else if (x.projectError.empty() || claudeRuns) {
            if (programs == 0 && !claudeRuns) {
                panel_note(ui, "textOnly", "editor.settings.extensions.textOnly"_k, false, true, true);
            } else if (x.projectTrusted) {
                panel_note(ui, "trusted", "editor.settings.extensions.trusted"_k, false, true, false);
                ui.open("row", line());
                if (press(form, "untrust", "aiset:ext:untrust", "editor.settings.extensions.untrust"_k)) {
                    if (pressed_by_agent()) {
                        x.trustMessage = "Only you can change the trust of a project.";
                    } else if (auto r = ai::forget_project_extensions_trust(trustPath, projectDir_); r) {
                        x.projectTrusted = false;
                        x.trustMessage = "No longer trusted.";
                    } else {
                        x.trustMessage = r.error().to_string();
                    }
                    changed();
                }
                ui.close();
            } else {
                panel_note(ui, "asks",
                           Text("editor.settings.extensions.asks"_k, Json{{"0", programs}, {"1", claudeRuns ? 1 : 0}}),
                           false, true, false);
                ui.open("row", line());
                if (press(form, "review", "aiset:ext:review",
                          x.showTrust ? Text("editor.settings.extensions.hideReview"_k)
                                      : Text("editor.settings.extensions.review"_k))) {
                    x.showTrust = !x.showTrust;
                    ui.invalidate();
                }
                ui.close();
                if (x.showTrust) {
                    int n = 0;
                    for (const ai::Extension& e : x.project) {
                        if (!e.runs_program()) continue;
                        const std::string detail = e.kind == ai::ExtensionKind::Hooks ? hook_commands(e.hooks)
                                                   : !e.plugin.empty()                ? e.plugin
                                                                                      : e.path;
                        panel_note(ui, "runs" + std::to_string(n++),
                                   text(std::string(ai::extension_kind_name(e.kind)) + " " + e.name + "\n" + detail),
                                   false, true, false);
                    }
                    for (const std::string& grant : x.claudeGrants)
                        panel_note(ui, "grant" + std::to_string(n++), text(grant), false, true, false);
                    const bool saved = ai::extensions_to_json({x.project, true}, false) ==
                                       ai::extensions_to_json({x.projectLoaded, true}, false);
                    const bool canTrust = saved && x.projectError.empty() && (x.projectExists || claudeRuns);
                    ui.open("give", line());
                    if (press(form, "trust", "aiset:ext:trust", "editor.settings.extensions.trust"_k,
                              Text("editor.settings.extensions.trustTip"_k, Json{{"0", trustPath}}), canTrust,
                              "editor.settings.extensions.saveFirst"_k)) {
                        // What was read here is what was reviewed: trust exactly that, not what the disk holds now.
                        const bool unchanged = ai::load_project_extensions(projectDir_).hash == x.projectHash &&
                                               ai::load_claude_project_settings(projectDir_).hash == x.claudeHash;
                        if (pressed_by_agent()) {
                            x.trustMessage = "Only you can change the trust of a project.";
                        } else if (!unchanged) {
                            x.trustMessage = "A settings file changed on disk since this page read it. Press Revert "
                                             "and review it again.";
                        } else if (auto r = ai::trust_project_extensions(trustPath, projectDir_, x.projectHash,
                                                                         x.claudeHash);
                                   r) {
                            x.projectTrusted = true;
                            ++aiTrustGen_;
                            x.showTrust = false;
                            x.trustMessage = "Trusted. The next AI run loads this project's plugins, hooks and Claude "
                                             "Code settings.";
                        } else {
                            x.trustMessage = r.error().to_string();
                        }
                        changed();
                    }
                    ui.close();
                }
            }
            if (!x.trustMessage.empty()) panel_note(ui, "message", text(x.trustMessage), false, true, true);
        }
        if (have) {
            int n = 0;
            for (const std::string& denied : dock.extSeen.denied)
                panel_note(ui, "denied" + std::to_string(n++), text(denied), true, true, false);
        }
    });
}

void Editor::add_ai_extension() {
    AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
    x.addError.clear();
    const std::string raw = std::string(trim(x.addPath));
    const bool project = x.addToProject && !projectDir_.empty();
    std::string path = raw;
    if (raw.empty()) {
        x.addError =
            x.addKind == 2 ? "Type the plugin as name@marketplace." : "Choose a folder (Browse...) or type its path.";
        return;
    }
    if (x.addKind != 2) {
        const stdfs::path expanded = utf8_path(ai::expand_home(raw, ai::system_env()));
        if (project) {
            const stdfs::path root = utf8_path(projectDir_);
            const stdfs::path abs = expanded.is_absolute() ? expanded : root / utf8_path(raw);
            const stdfs::path rel = abs.lexically_normal().lexically_relative(root.lexically_normal());
            if (rel.empty() || *rel.begin() == "..") {
                x.addError =
                    "'" + raw + "' is outside the project. Keep it in your ai.json, or move it into the project.";
                return;
            }
            path = fs::path_to_utf8(rel);
        } else {
            path = with_tilde(expanded.is_absolute() ? utf8_string(expanded) : raw);
        }
    }
    std::string name = std::string(trim(x.addName));
    if (name.empty()) name = x.addKind == 2 ? raw.substr(0, raw.find('@')) : derive_name(path);
    const ai::ExtensionKind kind = x.addKind == 1 ? ai::ExtensionKind::Skill : ai::ExtensionKind::Plugin;
    std::vector<ai::Extension>& list = project ? x.project : x.user;
    Json entry = Json::object();
    if (x.addKind == 2)
        entry["plugin"] = raw;
    else
        entry["path"] = path;
    const Json section =
        Json::object({{kind == ai::ExtensionKind::Skill ? "skills" : "plugins", Json::object({{name, entry}})}});
    auto parsed = ai::parse_extensions(section, "the new entry", project ? "project" : "user");
    if (!parsed) {
        x.addError = parsed.error().to_string();
        return;
    }
    // The same name is replaced (a folder added again after it moved); another kind may share a name.
    ai::Extension added = parsed->entries[0];
    const auto same = std::ranges::find_if(
        list, [&](const ai::Extension& e) { return e.kind == added.kind && e.name == added.name; });
    if (same != list.end()) {
        added.roles = same->roles;
        added.note = same->note;
        *same = added;
    } else {
        list.push_back(added);
    }
    x.addPath.clear();
    x.addName.clear();
}

void Editor::import_ai_hooks() {
    AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
    x.hooksFailed = true;
    const Json j = Json::parse(x.hooksText, nullptr, false);
    if (j.is_discarded()) {
        x.hooksMessage = "That is not JSON. Paste {\"hooks\": {\"PostToolUse\": [...]}} or the events object itself.";
        return;
    }
    auto hooks = ai::parse_hooks_json(j);
    if (!hooks) {
        x.hooksMessage = hooks.error().to_string();
        return;
    }
    const bool project = x.addToProject && !projectDir_.empty();
    std::vector<ai::Extension>& list = project ? x.project : x.user;
    std::string name = std::string(trim(x.hooksName));
    if (name.empty()) name = "hooks";
    if (const std::string problem = ai::extension_name_problem(name); !problem.empty()) {
        x.hooksMessage = "The name " + problem;
        return;
    }
    ai::Extension e;
    e.kind = ai::ExtensionKind::Hooks;
    e.name = name;
    e.source = project ? "project" : "user";
    e.hooks = *hooks;
    const auto same =
        std::ranges::find_if(list, [&](const ai::Extension& o) { return o.kind == e.kind && o.name == e.name; });
    if (same != list.end()) {
        e.roles = same->roles;
        *same = e;
    } else {
        list.push_back(e);
    }
    const i64 events = hook_events(*hooks);
    x.hooksMessage = "Imported " + std::to_string(events) + (events == 1 ? " event" : " events") + " as '" + name +
                     "'. Press Save to keep it.";
    x.hooksFailed = false;
    x.hooksText.clear();
}

}  // namespace fa::editor
