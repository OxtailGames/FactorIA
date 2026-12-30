// The draft of Settings > AI > Assets: where each kind of asset is made (provider, model, voice, API key) and which
// websites the AI should look at when it searches for assets (the page is settings_assets_editor.cpp). Save writes
// "assets", "assetSources" and the few provider fields these need into the user's ai.json (ai::save_asset_settings:
// every other section of the file stays) and reloads it. docs/EDITOR.md ("AI settings"), docs/AI_PROVIDERS.md.
#include <algorithm>
#include <array>
#include <tuple>

#include "ai_project_edit.h"
#include "editor_internal.h"
#include "fa/ai/assets.h"
#include "fa/core/strings.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

// The provider the draft's route names, as the config knows it (or the one a first Save would create).
ai::ProviderConfig provider_of(const ai::AiConfig& cfg, const std::string& name) {
    if (const ai::ProviderConfig* p = cfg.provider(name)) return *p;
    ai::ProviderConfig synthetic;
    synthetic.name = name;
    synthetic.kind = ai::ProviderKind::AssetCommand;
    return synthetic;
}

bool same_sites(const std::vector<ai::AssetSite>& a, const std::vector<ai::AssetSite>& b) {
    if (a.size() != b.size()) return false;
    for (std::size_t i = 0; i < a.size(); ++i) {
        if (a[i].url != b[i].url || a[i].note != b[i].note) return false;
    }
    return true;
}

bool same_route(const ai::AssetRoute& a, const ai::AssetRoute& b) {
    return a.provider == b.provider && a.model == b.model && a.voice == b.voice;
}

ai::AssetRoute route_in(const std::map<std::string, ai::AssetRoute>& routes, const std::string& kind) {
    const auto it = routes.find(kind);
    return it == routes.end() ? ai::AssetRoute{} : it->second;
}

// Whether what was read of ai.json (routes, sites, programs) says the same in both.
bool same_read(const ai::AssetSettings& a, const ai::AssetSettings& b) {
    for (ai::MediaKind k : ai::kMediaKinds) {
        const std::string kind = ai::media_kind_name(k);
        if (!same_route(route_in(a.routes, kind), route_in(b.routes, kind))) return false;
    }
    if (a.sources.onlyListed != b.sources.onlyListed) return false;
    for (ai::SiteCategory c : ai::kSiteCategories) {
        if (!same_sites(a.sources.list(c), b.sources.list(c))) return false;
    }
    if (a.providers.size() != b.providers.size()) return false;
    for (const auto& [name, edit] : a.providers) {
        const auto other = b.providers.find(name);
        if (other == b.providers.end() || other->second.command != edit.command || other->second.argv != edit.argv)
            return false;
    }
    return true;
}

constexpr const char* kCollided =
    "The settings files changed while you had unsaved changes to the same values: Save anyway writes yours over them, "
    "Read the file again takes theirs.";

}  // namespace

void Editor::ai_mark_collisions(const AiSettingsDraft& was, bool assets) {
    AiSettingsDraft& d = aiSettings_;
    // A value the person typed, which the file has changed since to something else than what they typed.
    const auto collides = [](const auto& typed, const auto& before, const auto& now, const auto& same) {
        return !same(typed, before) && !same(now, before) && !same(now, typed);
    };
    const auto equal = [](const auto& a, const auto& b) { return a == b; };
    bool limits = collides(was.limRun, was.limWas[0], d.limWas[0], equal) ||
                  collides(was.limDay, was.limWas[1], d.limWas[1], equal) ||
                  collides(was.limAsk, was.limWas[2], d.limWas[2], equal);
    if (limits) d.limError = kCollided;
    d.limOutside = limits || (was.limOutside && ai_limits_edited());
    if (!assets) return;
    // Nothing collides when the files say what they said (accepting the project's file only changes what applies).
    bool found = false;
    if (was.projectHash != d.projectHash || !same_read(was.read, d.read)) {
        for (ai::MediaKind k : ai::kMediaKinds) {
            const std::string kind = ai::media_kind_name(k);
            found = found || collides(route_in(was.routes, kind), route_in(was.base.assets, kind),
                                      route_in(d.base.assets, kind), same_route);
        }
        found = found || collides(was.sources.onlyListed, was.base.assetSources.onlyListed,
                                  d.base.assetSources.onlyListed, equal);
        for (ai::SiteCategory c : ai::kSiteCategories)
            found = found || collides(was.sources.list(c), was.base.assetSources.list(c), d.base.assetSources.list(c),
                                      same_sites);
        for (const auto& [name, program] : was.command) {
            const ai::ProviderConfig* before = was.base.provider(name);
            const ai::ProviderConfig* now = d.base.provider(name);
            if (before && now)
                found = found || collides(std::string(trim(program)), before->command, now->command, equal);
        }
        for (const auto& [name, line] : was.args) {
            const ai::ProviderConfig* before = was.base.provider(name);
            const ai::ProviderConfig* now = d.base.provider(name);
            if (before && now) found = found || collides(ai::split_args(line), before->argv, now->argv, equal);
        }
    }
    if (found) d.saveError = kCollided;
    d.assetsOutside = found || (was.assetsOutside && ai_settings_dirty(d.base));
}

// Fills the draft from the loaded config (and the status of the providers from this machine).
void Editor::ai_settings_discard() {
    aiSettings_ = AiSettingsDraft{};
    aiRolesKeepEdits_ = false;
    aiRolesBase_.reset();
}

void Editor::ai_settings_load(const ai::AiConfig& cfg, AiDraftKeep keep) {
    AiSettingsDraft& d = aiSettings_;
    AiSettingsDraft old = std::move(d);
    const AiSettingsDraft typed =
        keep == AiDraftKeep::Nothing ? AiSettingsDraft{} : old;  // parts of `old` are moved on
    d = AiSettingsDraft{};
    d.loaded = true;
    d.project = projectDir_;
    d.limRun = cfg.limits.maxAssetCostPerRunUsd;
    d.limDay = cfg.limits.maxAssetCostPerDayUsd;
    d.limAsk = cfg.limits.askAboveUsd;
    d.limWas = {d.limRun, d.limDay, d.limAsk};
    if (ai_project_open()) {
        // a file that does not resolve has a hash too: the one Save compares with
        const AiProjectUi& p = ai_project_refresh();
        d.projectHash = p.have ? p.resolved.fileHash : ai::read_project_settings_file(projectDir_).hash;
    }
    ai_extensions_load(cfg);
    d.read.routes = cfg.assets;
    d.read.sources = cfg.assetSources;
    for (const auto& [name, provider] : cfg.providers) {
        d.read.providers[name].command = provider.command;
        d.read.providers[name].argv = provider.argv;
    }
    d.path = cfg.sourcePath.empty() ? ai::default_config_path() : cfg.sourcePath;
    // The asset routes and sites are the open project's (its resolved config); the providers and extensions are the user's.
    const ai::AiConfig effective = ai_window_config();
    d.base = effective;
    for (ai::MediaKind k : ai::kMediaKinds) {
        const auto it = effective.assets.find(ai::media_kind_name(k));
        d.routes[ai::media_kind_name(k)] = it == effective.assets.end() ? ai::AssetRoute{} : it->second;
    }
    d.sources = effective.assetSources;
    for (const auto& [name, p] : cfg.providers) {
        if (p.kind != ai::ProviderKind::AssetCommand) continue;
        d.command[name] = p.command;
        d.args[name] = ai::join_args(p.argv);
    }
    ai::DetectOptions options;
    options.probeVersions = false;  // only PATH lookups and key checks: nothing slow on the UI thread
    d.status = ai::detect_providers(cfg, options);
    if (keep == AiDraftKeep::Nothing || !old.loaded) return;
    // The Extensions and Token savers pages keep their draft while it has changes to save, or while the files still say
    // what it was made from.
    const auto read_from = [](const AiSettingsDraft::ExtensionsDraft& x) {
        return std::tuple(ai::extensions_to_json({x.userLoaded, x.inheritLoaded}, true), x.saversLoaded, x.projectHash,
                          x.claudeHash);
    };
    if (ai_extensions_edited(old.ext) || read_from(old.ext) == read_from(d.ext)) d.ext = std::move(old.ext);
    if (old.limRun != old.limWas[0]) d.limRun = old.limRun;  // typed and not saved yet
    if (old.limDay != old.limWas[1]) d.limDay = old.limDay;
    if (old.limAsk != old.limWas[2]) d.limAsk = old.limAsk;
    if (keep == AiDraftKeep::OtherPages) {
        ai_mark_collisions(typed, false);
        return;
    }
    d.routes = ai_routes_keep_edits(old.routes, old.base, d.base);
    d.sources = ai_sources_keep_edits(old.sources, old.base, d.base);
    d.keys = std::move(old.keys);
    d.removeKey = std::move(old.removeKey);
    // A program the person did not touch follows the file: Save must not write the old one over it.
    for (auto& [name, program] : old.command) {
        const ai::ProviderConfig* was = old.base.provider(name);
        if (!was || trim(program) != was->command) d.command[name] = std::move(program);
    }
    for (auto& [name, line] : old.args) {
        const ai::ProviderConfig* was = old.base.provider(name);
        if (!was || ai::split_args(line) != was->argv) d.args[name] = std::move(line);
    }
    d.newUrl = std::move(old.newUrl);
    d.newNote = std::move(old.newNote);
    d.siteError = std::move(old.siteError);
    d.saveError = std::move(old.saveError);
    ai_mark_collisions(typed, true);
}

bool Editor::ai_settings_reload_keeping_edits(bool userChanged) {
    AiSettingsDraft& d = aiSettings_;
    aiRolesOpen_ = true;
    if (!d.loaded) return false;
    const bool rolesEdited = aiRolesBase_ && ai_roles_edited(aiRolesEdit_, *aiRolesBase_);
    const bool limitsEdited = ai_limits_edited();
    const std::array<double, 3> limits = {d.limRun, d.limDay, d.limAsk}, limitsWere = d.limWas;
    bool edited = rolesEdited || limitsEdited || ai_settings_dirty(d.base);
    if (rolesEdited) aiRolesKeepEdits_ = true;
    std::optional<AiSettingsDraft::ExtensionsDraft> ext;
    if (userChanged && ai_extensions_pending()) ext = d.ext;
    // What the person typed, taken before the reload replaces the draft.
    const ai::AiConfig shown = d.base;
    const std::map<std::string, ai::AssetRoute> routes = d.routes;
    const ai::AssetSources sources = d.sources;
    const auto keys = d.keys;
    const auto removeKey = d.removeKey;
    const auto command = d.command;
    const auto args = d.args;
    const auto newUrl = d.newUrl;
    const auto newNote = d.newNote;
    const std::string siteError = d.siteError;
    const AiSettingsDraft typed = d;
    // ai.json unchanged: the draft's own parts (typed keys, programs, the Extensions page) stay as they are. ai.json changed: they load again.
    ai_settings_load(ai_user_config(), userChanged ? AiDraftKeep::Nothing : AiDraftKeep::Typed);
    const ai::AiConfig now = d.base;
    d.routes = ai_routes_keep_edits(routes, shown, now);
    d.sources = ai_sources_keep_edits(sources, shown, now);
    if (userChanged) {
        if (limits[0] != limitsWere[0]) d.limRun = limits[0];
        if (limits[1] != limitsWere[1]) d.limDay = limits[1];
        if (limits[2] != limitsWere[2]) d.limAsk = limits[2];
        d.keys = keys;  // a key is never in the file: what was typed stays
        d.removeKey = removeKey;
        d.newUrl = newUrl;
        d.newNote = newNote;
        d.siteError = siteError;
        for (const auto& [name, program] :
             command) {  // a program the person changed stays; one they did not touch follows the file
            const ai::ProviderConfig* was = shown.provider(name);
            const auto line = args.find(name);
            const bool programEdited = !was || trim(program) != was->command;
            const bool argsEdited = !was || (line != args.end() && ai::split_args(line->second) != was->argv);
            if (programEdited) d.command[name] = program;
            if (argsEdited && line != args.end()) d.args[name] = line->second;
        }
    }
    ai_mark_collisions(typed, true);
    if (ext) {  // the draft stays; if what it was made from changed, the page says what Save and Revert do now
        const AiSettingsDraft::ExtensionsDraft& file = d.ext;
        const bool theirs =
            file.savers != ext->saversLoaded || ai::extensions_to_json({file.userLoaded, file.inheritLoaded}, true) !=
                                                    ai::extensions_to_json({ext->userLoaded, ext->inheritLoaded}, true);
        d.ext = std::move(*ext);
        if (theirs) {
            d.ext.changedOutside = true;
            d.ext.saveError =
                "ai.json changed outside while you had unsaved extension changes: Save anyway writes yours over it, "
                "Read the file again takes the file's.";
            edited = true;
        }
    }
    return edited;
}

// What the draft would write, or the reason it cannot be written yet.
Result<ai::AssetSettings> Editor::ai_settings_build(const ai::AiConfig& cfg) const {
    const AiSettingsDraft& d = aiSettings_;
    ai::AssetSettings out;
    out.sources = d.sources;
    std::set<std::string> used;
    for (ai::MediaKind k : ai::kMediaKinds) {
        const auto it = d.routes.find(ai::media_kind_name(k));
        if (it == d.routes.end() || it->second.provider.empty()) continue;
        out.routes[ai::media_kind_name(k)] = it->second;
        used.insert(it->second.provider);
    }
    for (ai::SiteCategory c : ai::kSiteCategories) {
        std::size_t index = 0;
        for (const ai::AssetSite& site : out.sources.list(c)) {
            if (ai::asset_site_host(site.url).empty()) {
                return make_error(
                    std::string(ai::site_category_title(c)) + ", site " + std::to_string(index + 1) + ": '" + site.url +
                        "' is not a web address",
                    "Write a domain such as opengameart.org or an address such as https://kenney.nl/assets, "
                    "or remove the row.");
            }
            ++index;
        }
    }
    for (const std::string& name : used) {
        const ai::ProviderConfig p = provider_of(cfg, name);
        if (p.kind != ai::ProviderKind::AssetCommand) continue;
        const auto cmd = d.command.find(name);
        const std::string program = cmd == d.command.end() ? std::string() : std::string(trim(cmd->second));
        if (program.empty()) {
            return make_error(
                "The asset-command provider '" + name + "' needs a program",
                "Fill in Program under \"Your own program\" (for example python), or choose another provider.");
        }
        ai::AssetProviderEdit& edit = out.providers[name];
        edit.command = program;
        const auto args = d.args.find(name);
        edit.argv = ai::split_args(args == d.args.end() ? std::string() : args->second);
        if (!cfg.provider(name)) edit.type = "asset-command";
    }
    for (const auto& [name, key] : d.keys) {
        if (!key.empty() && !trim(key).empty()) out.providers[name].apiKey = std::string(trim(key));
    }
    for (const std::string& name : d.removeKey) {
        if (!d.keys.contains(name) || d.keys.at(name).empty()) out.providers[name].apiKey = std::string();
    }
    return out;
}

bool Editor::ai_settings_dirty(const ai::AiConfig& cfg) const {
    const AiSettingsDraft& d = aiSettings_;
    if (!d.keys.empty() && std::ranges::any_of(d.keys, [](const auto& kv) { return !kv.second.empty(); })) return true;
    if (!d.removeKey.empty()) return true;
    if (d.sources.onlyListed != cfg.assetSources.onlyListed) return true;
    for (ai::SiteCategory c : ai::kSiteCategories) {
        if (!same_sites(d.sources.list(c), cfg.assetSources.list(c))) return true;
    }
    for (ai::MediaKind k : ai::kMediaKinds) {
        const std::string name = ai::media_kind_name(k);
        const auto now = d.routes.find(name);
        const auto was = cfg.assets.find(name);
        const ai::AssetRoute a = now == d.routes.end() ? ai::AssetRoute{} : now->second;
        const ai::AssetRoute b = was == cfg.assets.end() ? ai::AssetRoute{} : was->second;
        if (a.provider != b.provider || a.model != b.model || a.voice != b.voice) return true;
        if (a.provider.empty()) continue;
        const ai::ProviderConfig p = provider_of(cfg, a.provider);
        if (p.kind != ai::ProviderKind::AssetCommand) continue;
        if (trim(d.command.count(a.provider) ? d.command.at(a.provider) : std::string()) != p.command) return true;
        if (ai::split_args(d.args.count(a.provider) ? d.args.at(a.provider) : std::string()) != p.argv) return true;
    }
    return false;
}

// Save (asDefaults false) and Save as my defaults of the Assets page. Without a project both write ai.json. With one, Save writes the
// project's file: the routes and sites that differ from ai.json (the keys and programs of the providers still go to ai.json, a
// project's file cannot hold them); Save as my defaults writes the whole draft to ai.json and keeps the project's file in step.
bool Editor::ai_settings_save_assets(bool asDefaults, bool over) {
    if (pressed_by_agent()) {
        notify("editor.ai_settings.say.onlyYouCanSaveThe"_k, 2);
        return false;
    }
    AiSettingsDraft& d = aiSettings_;
    if (!d.loaded) return false;
    d.saveError.clear();
    if (const std::string problem = ai_config_problem(); !problem.empty()) {
        d.saveError = "Nothing was saved, ai.json could not be read: " + problem;
        return false;
    }
    if (ai_project_open() && !asDefaults && ai_project_locked()) {
        d.saveError = "Nothing was saved: accept or ignore the project's AI settings file first.";
        return false;
    }
    const bool project = ai_project_open();
    if (!over && d.assetsOutside) {
        d.saveError = kCollided;
        return false;
    }
    // The project's file is compared before anything is written: ai.json goes first and must not stay when it is refused.
    if (project && !over && ai::read_project_settings_file(projectDir_).hash != d.projectHash) {
        ai_project_invalidate();
        (void)ai_settings_reload_keeping_edits(false);  // the rows not typed show the file, the typed ones stay
        d.assetsOutside = true;
        d.saveError = "Nothing was saved: this project's AI settings file changed outside. Save anyway writes yours "
                      "over it, Read "
                      "the file again takes the file's.";
        return false;
    }
    if (project && over) ai_project_invalidate();  // written over the file as it is now
    const ai::AiConfig cfg = ai_window_config();
    auto built = ai_settings_build(cfg);
    if (!built) {
        d.saveError = built.error().to_string();
        return false;
    }
    // Before anything is written (the providers' fields go to ai.json first): Save over an ignored file asks, Replace presses Save again.
    if (project && !asDefaults && !ai_project_replace_allowed("assets")) return false;
    // The copy of the file Save is about to replace comes before any write, ai.json's included: when it cannot be made nothing changed.
    if (project && !asDefaults) {
        if (auto kept = ai_project_keep_replaced_copy(); !kept) {
            d.saveError = kept.error().to_string();
            return false;
        }
    }
    const ai::AiConfig wanted = ai_apply_edits(cfg, nullptr, &d.routes, &d.sources);
    ai::AssetSettings forUser = *built;
    if (project && !asDefaults) {  // only the providers' own fields: the user's routes and sites stay as they are
        forUser.routesAndSources = false;
    }
    // What the project's file would say is worked out BEFORE ai.json is written (the write below changes what "differs from your defaults"
    // means only for the providers' own fields, but a failure here must leave both files as they were).
    Json projectOverrides;
    if (project && !asDefaults) {
        const AiProjectUi& now = ai_project_refresh();
        if (!now.have) {
            d.saveError = "This project's AI settings file cannot be used yet: fix or delete it first.";
            return false;
        }
        auto overrides = ai_project_overrides_for(now.resolved, nullptr, &d.routes, &d.sources);
        if (!overrides) {
            d.saveError = overrides.error().to_string();
            return false;
        }
        projectOverrides = std::move(*overrides);
    }
    // Two files, written in this order: ai.json (the providers' fields, and with Save as my defaults the routes and sites) and then the
    // project's file. When the second write fails the first stays written, and the message says so.
    const bool touchesUser = !project || asDefaults || !built->providers.empty();
    if (touchesUser) {
        bool outside = false;
        if (auto saved = ai::save_asset_settings(forUser, d.path, over ? nullptr : &d.read, &outside); !saved) {
            d.assetsOutside = outside;
            d.saveError = saved.error().to_string();
            return false;
        }
        if (auto loaded = ai_user_config_reload(); !loaded) {
            d.saveError = "Saved, but ai.json no longer loads: " + loaded.error().to_string();
            return false;
        }
    }
    const std::string userWritten = !touchesUser ? std::string()
                                    : asDefaults ? "Your defaults were saved in " + d.path + ". "
                                                 : "The providers' keys and programs were saved in " + d.path + ". ";
    if (project && asDefaults) {
        if (auto kept = ai_project_after_defaults(wanted); !kept) {
            d.saveError = userWritten + "This project's AI settings file was not updated: " + kept.error().to_string();
            return false;
        }
    } else if (project) {
        bool outside = false;
        const std::string from = d.projectHash;
        if (auto saved = ai_project_save(projectOverrides, over ? nullptr : &from, &outside); !saved) {
            d.assetsOutside = outside;
            d.saveError = userWritten + "This project's routes and sites were not saved: " + saved.error().to_string();
            return false;
        }
    }
    // Also forgets the typed keys; what the other pages had not saved stays.
    ai_settings_load(ai_user_config(), AiDraftKeep::OtherPages);
    notify(toolui::Text(project && !asDefaults ? toolui::TextKey("editor.ai.say.settingsSavedProject"_k)
                                               : toolui::TextKey("editor.ai.say.settingsSaved"_k)));
    if (!aiDetecting_.load()) ai_refresh_providers();  // the Roles page and the panel see the new providers too
    return true;
}

}  // namespace fa::editor
