// The Settings window: AI > Assets (which service makes each kind of asset, the keys and programs of the providers in
// use, the websites the AI takes assets from and what the paid ones may cost). The draft and what Save writes are in
// ai_settings.cpp.
#include <algorithm>
#include <mutex>
#include <set>

#include "ai_project_edit.h"
#include "editor_internal.h"
#include "fa/ai/asset_cost.h"
#include "fa/ai/assets.h"
#include "fa/ai/extensions.h"
#include "fa/core/strings.h"
#include "settings_ai_parts.h"

namespace fa::editor {

using namespace toolui;
using namespace aipage;
using toolui::Text;  // not the scene's Text component

namespace {

// The provider a route names when the config has none that runs a program of the person's.
constexpr const char* kAssetCommand = "asset-command";

bool needs_key(ai::ProviderKind k) {
    return k == ai::ProviderKind::OpenAICompatible || k == ai::ProviderKind::ElevenLabs || k == ai::ProviderKind::Meshy;
}

// The provider the draft's route names, as the config knows it (or the one a first Save would create).
ai::ProviderConfig provider_of(const ai::AiConfig& cfg, const std::string& name) {
    if (const ai::ProviderConfig* p = cfg.provider(name)) return *p;
    ai::ProviderConfig synthetic;
    synthetic.name = name;
    synthetic.kind = ai::ProviderKind::AssetCommand;
    return synthetic;
}

const char* limit_or_none(double usd, std::string& text_) {
    text_ = usd > 0 ? ai::format_usd(usd) : std::string("no limit");
    return text_.c_str();
}

// Where a value of the open project comes from, and the way back to your defaults when the project sets it.
bool source_line(SettingsForm& form, std::string_view key, const std::string& mark,
                 const std::optional<ai::ResolvedAiConfig>& res, const std::string& pointer, bool locked) {
    if (!res) return false;
    const ai::SettingSource source = ai_group_source(*res, pointer);
    bool reset = false;
    form.ui.open(key, line());
    panel_note(form.ui, "source",
               Text("editor.settings.assets.from"_k, Json{{"0", std::string(ai_source_label(source))}}), false, false,
               true);
    if (source == ai::SettingSource::Project)
        reset = press(form, "reset", mark, "editor.settings.assets.reset"_k, "editor.settings.assets.resetTip"_k,
                      !locked, "editor.settings.banner.locked"_k);
    form.ui.close();
    return reset;
}

}  // namespace

bool Editor::ai_limits_edited() const {
    const AiSettingsDraft& d = aiSettings_;
    return d.limRun != d.limWas[0] || d.limDay != d.limWas[1] || d.limAsk != d.limWas[2];
}

bool Editor::ai_assets_pending() {
    return aiSettings_.loaded && (ai_settings_dirty(aiSettings_.base) || ai_limits_edited());
}

bool Editor::save_ai_limits(bool over) {
    if (pressed_by_agent()) {
        notify("Only you can save the spending limits.", 2);
        return false;
    }
    AiSettingsDraft& d = aiSettings_;
    if (!d.loaded) return false;
    d.limMessage.clear();
    if (!over && d.limOutside) {
        d.limError = "Another program changed these limits: Save anyway writes yours over them, Read the file again "
                     "takes theirs.";
        return false;
    }
    ai::Limits limits = ai_user_config().limits;
    ai::Limits read = limits;
    read.maxAssetCostPerRunUsd = d.limWas[0];
    read.maxAssetCostPerDayUsd = d.limWas[1];
    read.askAboveUsd = d.limWas[2];
    limits.maxAssetCostPerRunUsd = d.limRun;
    limits.maxAssetCostPerDayUsd = d.limDay;
    limits.askAboveUsd = d.limAsk;
    bool outside = false;
    if (auto saved = ai::save_asset_limits(limits, d.path, over ? nullptr : &read, &outside); !saved) {
        d.limOutside = outside;
        d.limError = saved.error().to_string();
        return false;
    }
    d.limWas = {d.limRun, d.limDay, d.limAsk};
    d.limOutside = false;
    if (auto loaded = ai_user_config_reload(); !loaded) {
        d.limError = "Saved, but ai.json no longer loads: " + loaded.error().to_string();
        return false;
    }
    d.limError.clear();
    d.limMessage = "Saved in " + d.path + ". The next paid call uses these limits.";
    return true;
}

void Editor::reset_ai_assets_tab() {
    AiSettingsDraft& d = aiSettings_;
    // Two resets, the routes first: when the second fails the first is done, and the draft shows what really is there.
    const auto done = ai_project_reset("/assets");
    Result<void> sitesDone;
    if (done) sitesDone = ai_project_reset("/assetSources");
    if (!done) {
        d.saveError = done.error().to_string();
        return;
    }
    const ai::AiConfig now = ai_window_config();  // typed keys and programs stay: only routes and sites go back
    for (ai::MediaKind k : ai::kMediaKinds) {
        const auto it = now.assets.find(ai::media_kind_name(k));
        d.routes[ai::media_kind_name(k)] = it == now.assets.end() ? ai::AssetRoute{} : it->second;
    }
    if (!sitesDone) {
        d.saveError = "The routes of this project are back to your defaults, but its sites are not: " +
                      sitesDone.error().to_string();
        return;
    }
    d.sources = now.assetSources;
    d.base = now;
    d.saveError.clear();
    notify("The asset settings of this project are back to your defaults.");
}

void Editor::settings_assets_page(SettingsForm& form, bool footer) {
    Ui& ui = form.ui;
    if (footer) {
        if (!aiDetected_.load() || !aiSettings_.loaded) return;
    } else if (!settings_ai_ready(form, "assets.image")) {
        return;
    }
    AiSettingsDraft& d = aiSettings_;
    const bool project = ai_project_open();
    std::optional<ai::ResolvedAiConfig> res;  // a copy: Reset re-resolves while the rows are declared
    if (project) {
        if (const AiProjectUi& p = ai_project_refresh(); p.have) res = p.resolved;
    }
    const bool locked = project && ai_project_locked();
    const bool broken = !ai_config_problem().empty();
    const Text why = locked ? Text("editor.settings.banner.locked"_k) : Text("editor.settings.banner.broken"_k);
    const ai::AiConfig cfg = ai_window_config();

    if (footer) {
        form.note("where", project ? Text("editor.settings.assets.whereProject"_k,
                                          Json{{"0", ai_project_settings_path()}, {"1", d.path}})
                                   : Text("editor.settings.assets.whereUser"_k, Json{{"0", d.path}}));
        if (!d.saveError.empty()) form.note("error", text(d.saveError), true);
        bool save = settings_ai_replace_question(form, "assets");
        const bool confirmed = save;
        bool resetTab = false, defaults = false;
        ui.open("buttons", line());
        // Over a file that changed outside they are other buttons: a press on Save never turns into them.
        const bool over = d.assetsOutside;
        bool reread = false;
        if (press(form, over ? "saveOver" : "save", over ? "aiset:save-over" : "aiset:save",
                  over ? Text("editor.settings.banner.saveOver"_k) : Text("editor.settings.assets.save"_k),
                  project ? Text("editor.settings.assets.saveProjectTip"_k) : Text("editor.settings.assets.saveTip"_k),
                  !locked && !broken, why, ButtonStyle::Primary))
            save = true;
        if (over)
            reread = press(form, "reread", "aiset:reread", "editor.settings.banner.reread"_k,
                           "editor.settings.banner.rereadTip"_k);
        if (project) {
            const bool sets = res && (ai_group_source(*res, "/assets") == ai::SettingSource::Project ||
                                      ai_group_source(*res, "/assetSources") == ai::SettingSource::Project);
            resetTab = press(form, "resetTab", "aiset:reset-tab", "editor.settings.assets.resetAll"_k,
                             "editor.settings.assets.resetAllTip"_k, !locked && !broken && sets,
                             locked || broken ? why : Text("editor.settings.assets.resetAllNone"_k));
            defaults = press(
                form, over ? "defaultsOver" : "defaults", over ? "aiset:save-defaults-over" : "aiset:save-defaults",
                over ? Text("editor.settings.banner.defaultsOver"_k) : Text("editor.settings.assets.defaults"_k),
                Text("editor.settings.assets.defaultsTip"_k, Json{{"0", d.path}}), !broken, why);
        }
        ui.close();
        if (ai_assets_pending()) form.note("unsaved", "editor.settings.banner.unsaved"_k);
        if (save) {
            aiProj_.replaceOk = confirmed;
            ai_settings_save_assets(false, over);
            aiProj_.replaceOk = false;
        }
        if (resetTab) reset_ai_assets_tab();
        if (defaults) ai_settings_save_assets(true, over);
        if (reread) {
            (void)ai_user_config_reload();
            ai_settings_load(ai_user_config(), AiDraftKeep::OtherPages);
        }
        if (save || resetTab || defaults || reread) ui.invalidate();
        return;
    }

    settings_ai_banner(form);
    form.note("intro", "editor.settings.assets.intro"_k);
    const auto status_of = [&](const std::string& name) -> const ai::ProviderStatus* {
        const auto it = std::ranges::find(d.status, name, &ai::ProviderStatus::name);
        return it == d.status.end() ? nullptr : &*it;
    };

    // ---- A service for each kind
    std::set<std::string> used;  // the providers some route names: their key and program rows follow
    std::string resetKind;
    for (ai::MediaKind kind : ai::kMediaKinds) {
        const std::string kname = ai::media_kind_name(kind);
        ai::AssetRoute& route = d.routes[kname];
        form.row("assets." + kname, [&] {
            const SettingsRow* known = settings_row("assets." + kname);
            const std::string shown(known ? std::string(ui.strings().resolve(known->name)) : kname);
            ui.open("c", stack());
            ui.open("main", line());
            std::vector<DropOption> options = {{"none", "editor.settings.assets.none"_k}};
            std::vector<std::string> names;
            for (const auto& [name, p] : cfg.providers)
                if (ai::provider_makes(p.kind, kind)) names.push_back(name);
            if (std::ranges::none_of(cfg.providers,
                                     [](const auto& kv) { return kv.second.kind == ai::ProviderKind::AssetCommand; }))
                names.push_back(kAssetCommand);
            if (!route.provider.empty() && std::ranges::find(names, route.provider) == names.end())
                names.push_back(route.provider);
            for (const std::string& name : names) {
                const ai::ProviderStatus* st = status_of(name);
                DropOption option;
                option.key = name;
                option.name =
                    st && !st->available ? Text("editor.settings.assets.notSetUp"_k, Json{{"0", name}}) : text(name);
                option.tooltip = st ? text(st->detail + (st->available ? "" : "\n" + st->hint))
                                    : Text("editor.settings.assets.commandTip"_k);
                options.push_back(std::move(option));
            }
            std::string provider = route.provider.empty() ? std::string("none") : route.provider;
            if (drop(form, "provider", "aiset:provider:" + kname,
                     Text("editor.settings.assets.providerOf"_k, Json{{"0", shown}}), options, provider, 170.0f)) {
                // Another provider: its default model, no voice of the old one.
                route = {provider == "none" ? std::string() : provider, "", ""};
            }
            const bool none = route.provider.empty();
            const ai::ProviderConfig prov = none ? ai::ProviderConfig{} : provider_of(cfg, route.provider);
            const std::string defModel = none ? std::string() : ai::asset_default_model(prov, kind);
            field(form, "model", "aiset:model:" + kname, "editor.settings.assets.model"_k,
                  none               ? Text("editor.settings.assets.model"_k)
                  : defModel.empty() ? Text("editor.settings.assets.providerDefault"_k)
                                     : text(defModel),
                  route.model, 170.0f, "editor.settings.assets.modelTip"_k, {}, !none);
            if (kind == ai::MediaKind::Voice)
                field(form, "voice", "aiset:voice", "editor.settings.assets.voice"_k,
                      prov.kind == ai::ProviderKind::ElevenLabs ? Text("editor.settings.assets.voiceId"_k)
                                                                : text("alloy"),
                      route.voice, 150.0f, "editor.settings.assets.voiceTip"_k, {}, !none);
            ui.close();
            if (!route.provider.empty()) used.insert(route.provider);

            if (route.provider.empty()) {
                panel_note(ui, "state", "editor.settings.assets.procedural"_k, false, true, true);
            } else {
                const ai::ProviderStatus* st = status_of(route.provider);
                const auto typed = d.keys.find(route.provider);
                const ai::ProviderConfig now = provider_of(cfg, route.provider);
                if (now.kind == ai::ProviderKind::AssetCommand) {
                    const auto cmd = d.command.find(route.provider);
                    const std::string program = cmd == d.command.end() ? std::string() : std::string(trim(cmd->second));
                    panel_note(ui, "state",
                               program.empty() ? Text("editor.settings.assets.setProgram"_k)
                                               : Text("editor.settings.assets.runs"_k, Json{{"0", program}}),
                               false, true, true);
                } else if (typed != d.keys.end() && !typed->second.empty()) {
                    panel_note(ui, "state", "editor.settings.assets.keyTyped"_k, false, true, true);
                } else if (st) {
                    panel_note(ui, "state",
                               st->available ? Text("editor.settings.assets.ready"_k, Json{{"0", st->detail}})
                                             : text(st->detail + (st->hint.empty() ? "" : " " + st->hint)),
                               false, true, true);
                }
            }
            if (source_line(form, "from", "aiset:reset:" + kname, res, "/assets/" + kname, locked)) resetKind = kname;
            ui.close();
        });
    }

    // ---- The keys of the providers in use
    form.block("assets.keys", [&] {
        bool any = false;
        for (const std::string& name : used) {
            const ai::ProviderConfig prov = provider_of(cfg, name);
            if (!needs_key(prov.kind)) continue;
            if (!any) panel_note(ui, "safest", "editor.settings.assets.keySafest"_k, false, true, true);
            any = true;
            const ai::ProviderStatus* st = status_of(name);
            const std::string env = ai::default_key_env(prov);
            const bool removing = d.removeKey.contains(name);
            const bool stored = !prov.apiKey.empty() && !removing;
            const auto typed = d.keys.find(name);
            const bool hasTyped = typed != d.keys.end() && !typed->second.empty();
            ui.open("key:" + name, stack());
            ui.open("line", line());
            panel_label(ui, text(name), "who", 110.0f);
            TextFieldProps props;
            props.name = Text("editor.settings.assets.keyOf"_k, Json{{"0", name}});
            props.placeholder = hasTyped ? Text("editor.settings.assets.keyHeld"_k)
                                : stored ? Text("editor.settings.assets.keyStored"_k)
                                         : Text("editor.settings.assets.keyPaste"_k);
            props.tooltip = Text("editor.settings.assets.keyTip"_k,
                                 Json{{"0", name}, {"1", d.path}, {"2", env.empty() ? std::string("-") : env}});
            props.layout.width = 280.0f;
            props.maxLength = 8000;
            std::string value = hasTyped ? typed->second : std::string();
            if (form.secret("field", "aiset:key:" + name, std::move(props), value)) d.keys[name] = value;
            if (hasTyped) {
                if (press(form, "forget", "aiset:key-forget:" + name, "editor.settings.assets.keyForget"_k)) {
                    d.keys.erase(name);
                    ui.forget_within(ui.child_id("field"));
                    ui.invalidate();
                }
            } else if (stored) {
                if (press(form, "remove", "aiset:key-remove:" + name, "editor.settings.assets.keyRemove"_k,
                          "editor.settings.assets.keyRemoveTip"_k)) {
                    d.removeKey.insert(name);
                    ui.invalidate();
                }
            } else if (removing) {
                if (press(form, "keep", "aiset:key-keep:" + name, "editor.settings.assets.keyKeep"_k)) {
                    d.removeKey.erase(name);
                    ui.invalidate();
                }
            }
            ui.close();
            const std::string source = st ? st->keySource : std::string();
            Text state = Text("editor.settings.assets.noKey"_k);
            if (hasTyped)
                state = "editor.settings.assets.keyTyped"_k;
            else if (removing)
                state = "editor.settings.assets.keyRemoving"_k;
            else if (source == "config")
                state = "editor.settings.assets.keyInFile"_k;
            else if (source.starts_with("env:"))
                state = Text("editor.settings.assets.keyInEnv"_k, Json{{"0", source.substr(4)}});
            else if (!env.empty())
                state = Text("editor.settings.assets.noKeySet"_k, Json{{"0", env}});
            panel_note(ui, "state", state, false, true, true);
            ui.close();
        }
        if (!any) panel_note(ui, "none", "editor.settings.assets.noKeys"_k, false, true, true);
    });

    // ---- A program of the person's
    form.block("assets.program", [&] {
        bool any = false;
        for (const std::string& name : used) {
            if (provider_of(cfg, name).kind != ai::ProviderKind::AssetCommand) continue;
            if (!any) panel_note(ui, "what", "editor.settings.assets.programWhat"_k, false, true, true);
            any = true;
            ui.open("program:" + name, stack());
            ui.open("command", line());
            panel_label(ui, "editor.settings.assets.program"_k, "label", 90.0f);
            field(form, "field", "aiset:program", Text("editor.settings.assets.programOf"_k, Json{{"0", name}}),
                  text("python"), d.command[name], 0.0f, "editor.settings.assets.programTip"_k);
            ui.close();
            ui.open("arguments", line());
            panel_label(ui, "editor.settings.assets.arguments"_k, "label", 90.0f);
            field(form, "field", "aiset:args", Text("editor.settings.assets.argumentsOf"_k, Json{{"0", name}}),
                  text("/path/txt2img.py --prompt {prompt} --out {output}"), d.args[name], 0.0f,
                  "editor.settings.assets.argumentsTip"_k);
            ui.close();
            ui.close();
        }
        if (!any) panel_note(ui, "none", "editor.settings.assets.noProgram"_k, false, true, true);
    });

    // ---- Websites
    std::string resetSources;
    bool onlyListed = d.sources.onlyListed;
    form.row("assets.onlyListed", [&] {
        ui.open("c", stack());
        SwitchProps props;
        props.name = "editor.settings.row.assets.onlyListed"_k;
        props.hideName = true;
        props.value = onlyListed;
        props.tooltip = "editor.settings.doc.assets.onlyListed"_k;
        const ToggleResult flipped = toggle_switch(ui, "v", props);
        form.mark("aiset:only-listed", "v");
        if (flipped.changed) d.sources.onlyListed = flipped.on;
        panel_note(ui, "state",
                   d.sources.empty()      ? Text("editor.settings.assets.noSites"_k)
                   : d.sources.onlyListed ? Text("editor.settings.assets.onlyThese"_k)
                                          : Text("editor.settings.assets.theseFirst"_k),
                   false, true, true);
        if (source_line(form, "from", "aiset:reset:only-listed", res, "/assetSources/onlyListed", locked))
            resetSources = "/assetSources/onlyListed";
        ui.close();
    });
    form.block("assets.sites", [&] {
        panel_note(ui, "what", "editor.settings.assets.sitesWhat"_k, false, true, true);
        for (ai::SiteCategory c : ai::kSiteCategories) {
            const std::string cat = ai::site_category_key(c);
            std::vector<ai::AssetSite>& sites = d.sources.list(c);
            ui.open(cat, stack());
            panel_note(ui, "title",
                       Text("editor.settings.assets.category"_k, Json{{"0", std::string(ai::site_category_title(c))},
                                                                      {"1", static_cast<i64>(sites.size())}}),
                       false, true);
            if (source_line(form, "from", "aiset:reset:" + cat, res, "/assetSources/" + cat, locked))
                resetSources = "/assetSources/" + cat;
            std::size_t remove = sites.size();
            for (std::size_t i = 0; i < sites.size(); ++i) {
                const std::string at = cat + ":" + std::to_string(i);
                ui.open("site" + std::to_string(i), line());
                const bool valid = !ai::asset_site_host(sites[i].url).empty();
                field(form, "url", "aiset:url:" + at, "editor.settings.assets.address"_k, text("opengameart.org"),
                      sites[i].url, 230.0f, {},
                      valid ? Text() : Text("editor.settings.assets.notAddress"_k, Json{{"0", sites[i].url}}));
                field(form, "note", "aiset:note:" + at, "editor.settings.assets.note"_k,
                      "editor.settings.assets.note"_k, sites[i].note, 200.0f, "editor.settings.assets.noteTip"_k);
                if (press(form, "remove", "aiset:remove:" + at, "editor.settings.assets.remove"_k)) remove = i;
                ui.close();
            }
            if (remove < sites.size()) {
                sites.erase(sites.begin() + static_cast<std::ptrdiff_t>(remove));
                ui.invalidate();
            }
            std::string& newUrl = d.newUrl[static_cast<int>(c)];
            std::string& newNote = d.newNote[static_cast<int>(c)];
            ui.open("add", line());
            TextFieldProps props;
            props.name =
                Text("editor.settings.assets.newAddress"_k, Json{{"0", std::string(ai::site_category_title(c))}});
            props.placeholder = "editor.settings.assets.addSite"_k;
            props.value = newUrl;
            props.layout.width = 230.0f;
            const TextFieldResult typed = text_field(ui, "url", props);
            form.mark("aiset:newurl:" + cat, "url");
            if (typed.changed || typed.committed) newUrl = typed.value;
            field(form, "note", "aiset:newnote:" + cat, "editor.settings.assets.note"_k,
                  "editor.settings.assets.note"_k, newNote, 200.0f);
            const bool add =
                press(form, "button", "aiset:add:" + cat, "editor.settings.assets.add"_k) || typed.submitted;
            ui.close();
            if (add && !trim(newUrl).empty()) {
                if (ai::asset_site_host(newUrl).empty()) {
                    d.siteError = "'" + std::string(trim(newUrl)) +
                                  "' is not a web address. Write a domain such as opengameart.org, or an address "
                                  "such as https://kenney.nl/assets.";
                } else {
                    sites.push_back({std::string(trim(newUrl)), std::string(trim(newNote))});
                    newUrl.clear();
                    newNote.clear();
                    d.siteError.clear();
                }
                ui.invalidate();
            }
            ui.close();
        }
        if (!d.siteError.empty()) panel_note(ui, "siteError", text(d.siteError), true, true);
    });

    // ---- Spending limits
    const auto money = [&](std::string_view row, const char* mark, double& value) {
        NumberFieldProps props;
        props.min = 0.0;
        props.max = 1000000.0;
        props.decimals = 2;
        props.unit = "USD";
        form.number(row, mark, value, std::move(props));
    };
    money("assets.askAbove", "aiset:limask", d.limAsk);
    money("assets.perRun", "aiset:limrun", d.limRun);
    money("assets.perDay", "aiset:limday", d.limDay);
    form.note("estimate", "editor.settings.assets.estimate"_k);
    if (project) {
        std::string run, day;
        form.note("projectLimits",
                  Text("editor.settings.assets.projectLimits"_k,
                       Json{{"0", ai::format_usd(cfg.limits.askAboveUsd)},
                            {"1", std::string(limit_or_none(cfg.limits.maxAssetCostPerRunUsd, run))},
                            {"2", std::string(limit_or_none(cfg.limits.maxAssetCostPerDayUsd, day))}}));
    }
    ui.open("limits", line());
    const bool limitsOver = d.limOutside;
    bool rereadLimits = false;
    const bool saveLimits =
        press(form, limitsOver ? "saveOver" : "save", limitsOver ? "aiset:savelimits-over" : "aiset:savelimits",
              limitsOver ? Text("editor.settings.banner.saveOver"_k) : Text("editor.settings.assets.saveLimits"_k),
              Text("editor.settings.assets.saveLimitsTip"_k, Json{{"0", d.path}}), !broken, why);
    if (limitsOver)
        rereadLimits = press(form, "reread", "aiset:limits-reread", "editor.settings.banner.reread"_k,
                             "editor.settings.banner.rereadTip"_k);
    ui.close();
    if (!d.limError.empty())
        form.note("limitError", text(d.limError), true);
    else if (!d.limMessage.empty() && !ai_limits_edited())
        form.note("limitSaved", text(d.limMessage));

    // What re-resolves the settings runs after every row is declared.
    if (saveLimits) {
        save_ai_limits(limitsOver);
        ui.invalidate();
    }
    if (rereadLimits) {
        (void)ai_user_config_reload();
        const ai::Limits now = ai_user_config().limits;
        d.limRun = now.maxAssetCostPerRunUsd;
        d.limDay = now.maxAssetCostPerDayUsd;
        d.limAsk = now.askAboveUsd;
        d.limWas = {d.limRun, d.limDay, d.limAsk};
        d.limOutside = false;
        d.limError.clear();
        ui.invalidate();
    }
    if (!resetKind.empty()) {
        if (auto done = ai_project_reset("/assets/" + resetKind); !done) {
            d.saveError = done.error().to_string();
        } else {
            const ai::AiConfig now = ai_window_config();  // this row only: the others keep their unsaved edits
            const auto back = now.assets.find(resetKind);
            d.routes[resetKind] = back == now.assets.end() ? ai::AssetRoute{} : back->second;
            d.base.assets[resetKind] = d.routes[resetKind];  // what the file says now: nothing here is unsaved
        }
        ui.invalidate();
    }
    if (!resetSources.empty()) {
        if (auto done = ai_project_reset(resetSources); !done) {
            d.saveError = done.error().to_string();
        } else {
            const ai::AiConfig now = ai_window_config();  // this row only
            if (resetSources == "/assetSources/onlyListed") {
                d.sources.onlyListed = d.base.assetSources.onlyListed = now.assetSources.onlyListed;
            } else {
                for (ai::SiteCategory c : ai::kSiteCategories) {
                    if (resetSources == std::string("/assetSources/") + ai::site_category_key(c))
                        d.sources.list(c) = d.base.assetSources.list(c) = now.assetSources.list(c);
                }
            }
        }
        ui.invalidate();
    }
}

}  // namespace fa::editor
