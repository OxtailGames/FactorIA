// The Settings window: AI > Token savers, the savers of the built-in loop (ai.json "savers"), what this project's runs
// learned as proposals that wait for an answer, and the TokenEconomizer plugin of Claude Code (docs/AI_PROVIDERS.md,
// "Installing a plugin"). Saved with the Extensions page (settings_extensions_editor.cpp); the install runs on its own
// thread (ai_economizer.cpp).
#include <algorithm>
#include <cmath>
#include <mutex>

#include "editor_internal.h"
#include "fa/ai/savers.h"
#include "fa/core/strings.h"
#include "settings_ai_parts.h"
#include "settings_dock.h"

namespace fa::editor {

using namespace toolui;
using namespace aipage;
using toolui::Text;  // not the scene's Text component

namespace {

std::string lower_copy(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

// `claude plugin install tokeneconomizer@tokeneconomizer`: the program is shown by its name, not by its path.
std::string command_text(const Json& step) {
    const auto argv = step.is_object() ? step.find("command") : step.end();
    std::string out;
    if (!step.is_object() || argv == step.end() || !argv->is_array()) return out;
    for (std::size_t i = 0; i < argv->size(); ++i) {
        std::string a = (*argv)[i].is_string() ? (*argv)[i].get<std::string>() : std::string();
        if (i == 0) a = "claude";
        out += (out.empty() ? "" : " ") + a;
    }
    return out;
}

std::string string_of(const Json& j, const char* key) {
    if (!j.is_object()) return {};
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

i64 count_of(const Json& j, const char* key) {
    if (!j.is_object()) return 0;
    const auto it = j.find(key);
    return it != j.end() && it->is_number() ? static_cast<i64>(std::clamp(it->get<double>(), 0.0, 1e12)) : 0;
}

bool flag_of(const Json& j, const char* key, bool otherwise) {
    if (!j.is_object()) return otherwise;
    const auto it = j.find(key);
    return it != j.end() && it->is_boolean() ? it->get<bool>() : otherwise;
}

}  // namespace

void Editor::settings_savers_page(SettingsForm& form, bool footer) {
    if (footer) {
        settings_extensions_footer(form);
        return;
    }
    if (!settings_ai_ready(form, "savers.loopGuard")) return;
    Ui& ui = form.ui;
    AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
    // What this project's runs learned: read when the page is shown, after an answer and when a file changed.
    if (x.saversAt < 0 || x.saversSeen != files_revision()) {
        x.saversAt = 0;
        x.saversSeen = files_revision();
        x.saversReport = ai::savers_report(ai_window_config(), engine_->commands(), projectDir_);
    }
    form.note("intro", "editor.settings.savers.intro"_k);
    const auto flag = [&](std::string_view row, const char* mark, bool& value) {
        if (form.toggle(row, mark, value)) ui.invalidate();
    };
    flag("savers.loopGuard", "aiset:saver:loopguard", x.savers.loopGuard);
    form.row("savers.judge", [&] {
        std::vector<DropOption> options = {{"none", "editor.settings.savers.noJudge"_k}};
        for (const char* r : ai::kAllRoles) options.push_back({r, text(ai::role_display_name(r))});
        std::string judge = x.savers.loopGuardJudge.empty() ? std::string("none") : x.savers.loopGuardJudge;
        if (drop(form, "v", "aiset:saver:judge", "editor.settings.row.savers.judge"_k, options, judge, 200.0f,
                 "editor.settings.doc.savers.judge"_k, x.savers.loopGuard, "editor.settings.savers.guardOff"_k)) {
            x.savers.loopGuardJudge = judge == "none" ? std::string() : judge;
            ui.invalidate();
        }
    });
    flag("savers.groups", "aiset:saver:groups", x.savers.learnedToolGroups);
    flag("savers.facts", "aiset:saver:facts", x.savers.projectFacts);
    flag("savers.retrospective", "aiset:saver:retrospective", x.savers.retrospective);
    {
        double steps = static_cast<double>(x.savers.retrospectiveSteps);
        NumberFieldProps props;
        props.min = 1.0;
        props.max = 100000.0;
        props.decimals = 0;
        props.enabled = x.savers.retrospective;
        props.reason = "editor.settings.savers.retroOff"_k;
        if (form.number("savers.retroSteps", "aiset:saver:retrospective:steps", steps, std::move(props)))
            x.savers.retrospectiveSteps = static_cast<int>(std::lround(std::clamp(steps, 1.0, 100000.0)));
    }
    {
        NumberFieldProps props;
        props.min = 0.01;
        props.max = 1000000.0;
        props.decimals = 2;
        props.unit = "USD";
        props.enabled = x.savers.retrospective;
        props.reason = "editor.settings.savers.retroOff"_k;
        form.number("savers.retroCost", "aiset:saver:retrospective:cost", x.savers.retrospectiveCostUsd,
                    std::move(props));
    }

    form.block("savers.proposals", [&] {
        const auto proposals = x.saversReport.is_object() ? x.saversReport.find("proposals") : x.saversReport.end();
        const bool any = x.saversReport.is_object() && proposals != x.saversReport.end() && proposals->is_object();
        const Json groups = any ? proposals->value("toolGroups", Json::array()) : Json::array();
        const Json facts = any ? proposals->value("facts", Json::array()) : Json::array();
        if (projectDir_.empty())
            panel_note(ui, "noProject", "editor.settings.savers.noProject"_k, false, true, true);
        else if (groups.empty() && facts.empty())
            panel_note(ui, "nothing",
                       Text("editor.settings.savers.nothing"_k, Json{{"0", ai::kGroupProposalRuns}}), false, true,
                       true);
        const auto answered = [&](std::string message) {
            x.saversMessage = std::move(message);
            x.saversAt = -10;
            ui.invalidate();
        };
        for (const Json& g : groups) {
            const std::string role = string_of(g, "role"), group = string_of(g, "group");
            const std::string key = role + ":" + group;
            std::string commands;
            if (g.is_object() && g.contains("commands") && g["commands"].is_array())
                for (const Json& c : g["commands"])
                    if (c.is_string()) commands += (commands.empty() ? "" : ", ") + c.get<std::string>();
            ui.open("group:" + key, stack());
            panel_note(ui, "what",
                       Text("editor.settings.savers.group"_k,
                            Json{{"0", group},
                                 {"1", role},
                                 {"2", count_of(g, "runs")},
                                 {"3", commands},
                                 {"4", count_of(g, "definitionBytes") / 4}}),
                       false, true, false);
            ui.open("row", line());
            const bool accept = press(form, "accept", "aiset:saver:group-accept:" + key,
                                      "editor.settings.savers.loadUpFront"_k,
                                      "editor.settings.savers.loadTip"_k);
            const bool decline = press(form, "decline", "aiset:saver:group-decline:" + key,
                                       "editor.settings.savers.noThanks"_k);
            ui.close();
            ui.close();
            if (accept || decline) {
                if (pressed_by_agent()) {
                    answered("Only you can answer what was learned.");
                } else {
                    auto r = ai::answer_tool_group(engine_->commands(), projectDir_, role, group,
                                                   accept ? ai::SaverAnswer::Accept : ai::SaverAnswer::Decline);
                    answered(!r       ? r.error().to_string()
                             : accept ? "The " + role + " role loads '" + group +
                                            "' in full from its next run in this project."
                                      : "'" + group +
                                            "' will not be proposed again. Its tools stay reachable through the "
                                            "catalog.");
                }
            }
        }
        for (const Json& f : facts) {
            const std::string id = string_of(f, "id");
            ui.open("fact:" + id, stack());
            panel_note(ui, "what", Text("editor.settings.savers.fact"_k, Json{{"0", count_of(f, "runs")}}), false,
                       true, false);
            panel_note(ui, "line", text(string_of(f, "line")), false, true, false);
            ui.open("row", line());
            const bool accept = press(form, "accept", "aiset:saver:fact-accept:" + id,
                                      "editor.settings.savers.addFact"_k, "editor.settings.savers.addFactTip"_k);
            const bool decline = press(form, "decline", "aiset:saver:fact-decline:" + id,
                                       "editor.settings.savers.noThanks"_k);
            ui.close();
            ui.close();
            if (accept || decline) {
                if (pressed_by_agent()) {
                    answered("Only you can answer what was learned.");
                } else {
                    auto r = ai::answer_fact(projectDir_, id,
                                             accept ? ai::SaverAnswer::Accept : ai::SaverAnswer::Decline);
                    std::string said;
                    if (!r)
                        said = r.error().to_string();
                    else if (!accept)
                        said = "Not proposed again. AGENTS.md was not changed.";
                    else
                        said = "Added to " + r->value("file", std::string("AGENTS.md")) + ".";
                    answered(std::move(said));
                }
            }
        }
        if (!x.saversMessage.empty()) panel_note(ui, "message", text(x.saversMessage), false, true, true);
    });

    form.block("savers.economizer", [&] { declare_ai_economizer(form); });
}

// TokenEconomizer: what is installed (a dry run, aside), and the one button that installs it after saying what will be.
void Editor::declare_ai_economizer(SettingsForm& form) {
    Ui& ui = form.ui;
    AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
    const ai::AiConfig cfg = ai_window_config();
    const ai::PluginInstallRequest preset = ai::token_economizer_request();
    const auto job = aiPluginJob_;
    const bool readable = ai_config_problem().empty();
    const Text broken = "editor.settings.banner.broken"_k;
    panel_note(ui, "what", "editor.settings.savers.ecoWhat"_k, false, true, true);

    bool running = false, installing = false, probeDone = false;
    Json probe = Json::object();
    std::string probeError;
    std::vector<std::string> lines;
    {
        std::lock_guard<std::mutex> lock(job->mu);
        running = job->running;
        installing = job->installing;
        probeDone = job->probeDone;
        probe = job->probe;
        probeError = job->probeError;
        lines = job->lines;
    }
    if (!running && !probeDone && readable && (!autotest_ || aiPluginProbeInTest_)) {
        ai_plugin_start(cfg, preset, false);
        running = true;
    }
    const Json steps = probe.is_object() && probe.contains("steps") && probe["steps"].is_array() ? probe["steps"]
                                                                                                 : Json::array();
    const auto needed = [&](std::size_t i) { return i < steps.size() ? flag_of(steps[i], "needed", true) : true; };
    const bool pluginDone = probeDone && probeError.empty() && steps.size() == 3 && !needed(1);
    const bool entryInDraft = std::ranges::any_of(x.user, [&](const ai::Extension& e) {
        return e.kind == ai::ExtensionKind::Plugin && lower_copy(e.plugin) == lower_copy(preset.plugin);
    });
    const Json python = probe.is_object() && probe.contains("python") ? probe["python"] : Json::object();
    const bool pythonOk = flag_of(python, "ok", false);
    const auto recheck = [&] {
        std::lock_guard<std::mutex> lock(job->mu);
        job->probeDone = false;
        ui.invalidate();
    };
    const auto install = [&] {
        if (pressed_by_agent())
            notify("Only you can install a plugin.", 2);
        else
            ai_plugin_start(cfg, preset, true);
        ui.invalidate();
    };

    if (installing) {
        panel_note(ui, "installing", "editor.settings.savers.installing"_k, false, false, false);
        int n = 0;
        for (const std::string& line_ : lines)
            panel_note(ui, "line" + std::to_string(n++), text(line_), false, true, true);
        ui.open("row", line());
        if (press(form, "stop", "aiset:eco:stop", "editor.settings.savers.stop"_k,
                  "editor.settings.savers.stopTip"_k))
            job->cancel = true;
        ui.close();
        ui.wake_in(0.25);
    } else if (!probeDone) {
        panel_note(ui, "checking",
                   running ? Text("editor.settings.savers.asking"_k) : Text("editor.settings.savers.notAsked"_k),
                   false, false, true);
        if (running) ui.wake_in(0.25);
    } else if (!probeError.empty()) {
        panel_note(ui, "error", text(probeError), true, true, false);
        ui.open("row", line());
        if (press(form, "recheck", "aiset:eco:recheck", "editor.settings.savers.checkAgain"_k)) recheck();
        ui.close();
    } else if (pluginDone && entryInDraft) {
        panel_note(ui, "installed", "editor.settings.savers.installed"_k, false, true, false);
    } else if (pluginDone) {
        panel_note(ui, "notListed", "editor.settings.savers.notListed"_k, false, true, false);
        ui.open("row", line());
        if (press(form, "entry", "aiset:eco:entry", "editor.settings.savers.addEntry"_k,
                  Text("editor.settings.savers.addEntryTip"_k,
                       Json{{"0", preset.plugin}, {"1", aiSettings_.path}}),
                  readable, broken))
            install();
        ui.close();
    } else {
        ui.open("row", line());
        if (press(form, "add", "aiset:eco:add",
                  aiEconomizerConfirm_ ? Text("editor.settings.savers.hide"_k)
                                       : Text("editor.settings.savers.addEco"_k),
                  "editor.settings.savers.addEcoTip"_k)) {
            aiEconomizerConfirm_ = !aiEconomizerConfirm_;
            ui.invalidate();
        }
        ui.close();
    }

    if (aiEconomizerConfirm_ && !installing && probeDone && probeError.empty() && !pluginDone) {
        static const char* const kWhat[3] = {"Add the marketplace", "Install the plugin", "Add the entry"};
        for (std::size_t i = 0; i < steps.size() && i < 3; ++i) {
            std::string said = std::string(kWhat[i]) + " ";
            if (i == 0)
                said += preset.marketplace + " (GitHub)";
            else if (i == 1)
                said += preset.plugin;
            else
                said += "'" + preset.entryName + "' to " + aiSettings_.path + " (your other keys stay)";
            const std::string command = command_text(steps[i]);
            if (!needed(i))
                said += ": already done";
            else if (!command.empty())
                said += ": " + command;
            panel_note(ui, "step" + std::to_string(i), text(said), false, true, false);
        }
        panel_note(ui, "python",
                   Text(pythonOk ? "editor.settings.savers.python"_k : "editor.settings.savers.noPython"_k,
                        Json{{"0", preset.requiresPython}, {"1", string_of(python, "message")}}),
                   !pythonOk, true, false);
        panel_note(ui, "does", "editor.settings.savers.ecoDoes"_k, false, true, true);
        panel_note(ui, "third", "editor.settings.savers.thirdParty"_k, false, true, false);
        ui.open("confirm", line());
        if (press(form, "install", "aiset:eco:confirm", "editor.settings.savers.install"_k, {}, pythonOk && readable,
                  pythonOk ? broken : Text("editor.settings.savers.needsPython"_k), ButtonStyle::Primary))
            install();
        if (press(form, "cancel", "aiset:eco:cancel", "editor.settings.savers.cancel"_k)) {
            aiEconomizerConfirm_ = false;
            ui.invalidate();
        }
        if (press(form, "recheck", "aiset:eco:recheck", "editor.settings.savers.checkAgain"_k)) recheck();
        ui.close();
    }
    if (!aiEconomizerMessage_.empty()) {
        panel_note(ui, "message", text(aiEconomizerMessage_), !aiEconomizerOk_, true, false);
        if (aiEconomizerOk_) panel_note(ui, "kept", "editor.settings.savers.kept"_k, false, true, true);
    }
}

// An install that ended: its result is kept, and the entry it added to ai.json joins the draft without touching what
// is typed there. Looked at by update_settings_panel, whatever page is open.
void Editor::poll_ai_economizer() {
    const auto job = aiPluginJob_;
    bool ok = false;
    std::string message;
    {
        std::lock_guard<std::mutex> lock(job->mu);
        if (!job->finished) return;
        ok = job->ok;
        message = job->message;
        job->finished = false;
        job->probeDone = false;
    }
    aiEconomizerOk_ = ok;
    aiEconomizerMessage_ = std::move(message);
    aiEconomizerConfirm_ = false;
    shell_->ui().invalidate();
    if (!aiSettings_.loaded) return;
    auto loaded = ai::load_config(aiSettings_.path);
    if (!loaded) return;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        aiConfig_ = *loaded;
    }
    ai_project_invalidate();
    AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext;
    const std::string plugin = lower_copy(ai::token_economizer_request().plugin);
    for (const ai::Extension& e : loaded->extensions.entries) {
        if (e.kind != ai::ExtensionKind::Plugin || lower_copy(e.plugin) != plugin) continue;
        const auto has = [&](const std::vector<ai::Extension>& list) {
            return std::ranges::any_of(list, [&](const ai::Extension& o) {
                return o.kind == e.kind && lower_copy(o.plugin) == lower_copy(e.plugin);
            });
        };
        if (!has(x.user)) x.user.push_back(e);
        if (!has(x.userLoaded)) x.userLoaded.push_back(e);
    }
    x.statusAt = -10;
}

}  // namespace fa::editor
