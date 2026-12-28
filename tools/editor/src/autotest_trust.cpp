// Autotest section T4: project trust (trust_dialog.cpp, fa/tooling/project_trust.h).
// Editor::at_section_T4(AtScript&) adds its steps to the script, called by at_build_tools_script in the order of the full run
// (autotest_sections.h). The trust record of the autotest is a file of its own (editor_app.cpp sets it at start).
#include <cstdlib>
#include <filesystem>
#include <memory>
#include <optional>
#include <string>
#include <string_view>

#include "autotest_common.h"
#include "autotest_sections.h"
#include "editor_internal.h"
#include "settings_dock.h"
#include "shell.h"
#include "fa/core/fs.h"
#include "fa/tooling/scaffold.h"
#include "sokol_app.h"
#include "trust_prompt_state.h"

namespace fa::editor {

namespace {

// The dialog tracked as `name` is whole inside the editor's window.
bool dialog_fits(const toolui::Ui& ui, const std::vector<std::pair<std::string, std::string>>& nodes,
                 std::string_view name) {
    for (const auto& [mark, id] : nodes) {
        if (mark != name) continue;
        const toolui::Node* node = ui.find(id);
        return node && node->rect.x >= 0.0f && node->rect.y >= 0.0f &&
               node->rect.x + node->rect.w <= static_cast<float>(sapp_width()) &&
               node->rect.y + node->rect.h <= static_cast<float>(sapp_height());
    }
    return false;
}

}  // namespace


namespace stdfs = std::filesystem;
using at_support::read_file;
using at_support::write_file;

namespace {

struct T4World {
    std::string root, project, toolsOnly, nothing, fixtureDir, flat, withId, created, opaque;
    int reopens = 0;
};

}  // namespace

void Editor::at_section_T4(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------- T4. A project that wants to run code asks first
    // A project with a plugin entry (its build is not there: the plugin only has to be named) and a tool that asks for wider
    // capabilities than {read, state}. Opening it shows the modal, which fits the window and lists both; Not now opens it with
    // nothing recorded; Trust this version records the hashes and reopens it trusted; File > Project Trust... then shows the
    // record and Stop trusting forgets it.
    auto w = std::make_shared<T4World>();
    auto wait_open = [this, &step, w] {
        step(1, [this, w] {
            atWaitCount_ = 0;
            atWaitUntil_ = [this, w] {
                std::error_code ec;
                return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 &&
                       stdfs::equivalent(projectDir_, w->project, ec) && !trust_check_pending();
            };
            atWaitWhat_ = "the trust section's project to open and its trust check to end";
        });
    };
    auto wait_check = [this, &step] {
        step(1, [this] {
            atWaitCount_ = 0;
            atWaitUntil_ = [this] { return !trust_check_pending(); };
            atWaitWhat_ = "the project's trust check to end";
        });
    };

    // The editor reads no FACTORIA_TRUSTED_PROJECTS (an AI client may set it for the servers it starts), and what it starts
    // does not inherit it.
    step(1, [this] {
        const char* env = std::getenv("FACTORIA_TRUSTED_PROJECTS");
        at_check(env == nullptr || *env == '\0', "the editor removed FACTORIA_TRUSTED_PROJECTS from its environment");
        at_check(!trusted_projects_env_honoured(), "...and never reads it");
    });

    step(2, [this, w] {
        trustRecordAsk_ = true;  // the question about a project that is not in the record is part of this section
        std::error_code ec;
        w->root = atOutDir_ + "/t4";
        w->fixtureDir = projectDir_;
        stdfs::remove_all(w->root, ec);
        w->project = w->root + "/game";
        ScaffoldOptions so;
        so.name = "Trust Game";
        auto made = create_project(w->project, "2d-empty", so);
        at_check(made.ok(), "the trust section's project was made");
        if (!made.ok()) return;
        auto json = parse_json(read_file(w->project + "/factoria.json"));
        if (json.ok()) {
            Json doc = *json;
            doc["plugins"] = Json::object({{"demo", Json::object({{"path", "plugins/demo"}})}});
            write_file(w->project + "/factoria.json", doc.dump(2));
        }
        write_file(w->project + "/tools/spawn.js",
                   "export default {\n  name: 'game.spawn',\n  capabilities: ['read', 'state', 'writeProject'],\n"
                   "  run() { return {}; }\n};\n");
        open_project(w->project);
    });
    wait_open();

    // The dialog is up with the project.
    step(3, [this, w] {
        at_check(trustShown_ && trustAsked_ && !trust_.trusted && trust_.needsDecision,
                 "a project with a plugin and a wide tool opens with the trust question");
        at_check(at_visible("trust:window") && at_visible("trust:version") && at_visible("trust:folder") &&
                     at_visible("trust:later"),
                 "...with Trust this version, Trust this folder and Not now");
        bool plugin = false, tool = false;
        for (const TrustItem& it : trust_.items) {
            if (it.kind == TrustItemKind::Plugin && it.name == "demo") plugin = true;
            if (it.kind == TrustItemKind::Tool && it.name == "tools/spawn.js" && it.wide) tool = true;
        }
        at_check(plugin && tool, "...the status lists the plugin and the tool that asks for more than {read, state}");
        at_check(dialog_fits(shell_->ui(), settings_dock().dialogNodes, "trust:window"),
                 "...and the dialog fits the editor window");
        // One window and one id (###projecttrust): the record question is not a second dialog on top of this one, and its
        // buttons (trust:record) are not on screen.
        at_check(!at_visible("trust:record"), "...and it is the only dialog: no second one asks about the AI's files");
    });
    snap("editor_trust_dialog.png");

    // Not now: open as it is, nothing recorded.
    click("trust:later");
    step(3, [this, w] {
        at_check(!trustShown_ && engine_ != nullptr, "Not now closes the question and leaves the project open");
        const ProjectTrustStatus st = project_trust_status(fs::path_from_utf8(w->project));
        at_check(!st.recorded && !st.trusted, "...and records nothing");
        at_check(!project_trusted(fs::path_from_utf8(w->project)), "...project_trusted still says no");
    });

    // Trust this version: recorded, the project reopens, no question the second time.
    step(2, [this, w] { open_project(w->project); });
    wait_open();
    step(3, [this] { at_check(trustShown_ && at_visible("trust:version"), "opening it again asks again"); });
    click("trust:version");
    wait_open();
    step(3, [this, w] {
        const ProjectTrustStatus st = project_trust_status(fs::path_from_utf8(w->project));
        at_check(st.recorded && st.trusted && st.mode == TrustMode::Version, "Trust this version records the version");
        at_check(!trustShown_ && trust_.trusted, "...the project reopened trusted and does not ask again");
        const std::string record = read_file(atOutDir_ + "/project-trust.json");
        at_check(record.find("\"version\"") != std::string::npos && record.find("hashes") != std::string::npos,
                 "...in the autotest's own project-trust.json");
        write_file(w->project + "/tools/spawn.js", "export default { name: 'game.spawn', capabilities: ['read'] };\n");
        const ProjectTrustStatus changed = project_trust_status(fs::path_from_utf8(w->project));
        at_check(!changed.trusted && !changed.changes.empty(), "...and a changed tool ends it, with the change listed");
        write_file(w->project + "/tools/spawn.js",
                   "export default {\n  name: 'game.spawn',\n  capabilities: ['read', 'state', 'writeProject'],\n"
                   "  run() { return {}; }\n};\n");
        // FACTORIA_TRUSTED_PROJECTS set in the editor's own process (as an AI client would for a server): ignored. The
        // value comes from a reader given to the check, so the process environment (which the engine's threads read) is
        // never changed by the autotest.
        write_file(w->project + "/tools/spawn.js", "export default { name: 'game.spawn', capabilities: ['read'] };\n");
        ProjectTrustOptions asClient;
        const std::string projectDir = w->project;
        asClient.env = [projectDir](const char* name) -> std::optional<std::string> {
            if (std::string_view(name) == "FACTORIA_TRUSTED_PROJECTS") return projectDir;
            return std::nullopt;
        };
        const ProjectTrustStatus viaEnv = project_trust_status(fs::path_from_utf8(w->project), {}, asClient);
        at_check(!viaEnv.trusted && viaEnv.source != "environment",
                 "...FACTORIA_TRUSTED_PROJECTS set in the editor trusts nothing");
        write_file(w->project + "/tools/spawn.js",
                   "export default {\n  name: 'game.spawn',\n  capabilities: ['read', 'state', 'writeProject'],\n"
                   "  run() { return {}; }\n};\n");
        // File > Project Trust...: the page opens at once and says so while its check runs
        open_settings("trust");
        trust_check_start(TrustCheck::Menu);
        at_check(trust_check_pending(), "...File > Project Trust... starts a check");
    });
    wait_check();
    step(3, [this] {
        at_check(!trustShown_ && shell_->shown("settings") && settings_->window.page() == "trust",
                 "...on the Project trust page of the Settings window, with no question over the editor");
        at_check(at_visible("trust:forget") && !at_visible("trust:later"),
                 "File > Project Trust... of a trusted project offers Stop trusting");
    });
    snap("editor_trust_status.png");
    step(2, [this] { showSettings_ = false; });

    // The engine of a project whose trust is not known yet holds its plugins back; when the check then says "trusted" the
    // editor opens the project once more by itself, and that engine starts verified.
    step(2, [this, w] {
        at_check(trustVerifiedDir_ == projectDir_, "a grant leaves the project verified for the reopen");
        trustVerifiedDir_.clear();
        trustAutoReopen_ = true;
        w->reopens = trustAutoReopens_;
        open_project(w->project);
    });
    wait_open();
    step(3, [this, w] {
        trustAutoReopen_ = false;
        at_check(trustAutoReopens_ == w->reopens + 1,
                 "a trusted project whose engine started before the check ended opens once more by itself");
        at_check(trustVerifiedDir_ == projectDir_ && !trustPluginsHeldBack_,
                 "...and the second engine starts verified, with its plugins allowed");
        open_settings("trust");
        trust_check_start(TrustCheck::Menu);
    });
    wait_check();
    click("trust:forget");
    step(3, [this, w] {
        const ProjectTrustStatus st = project_trust_status(fs::path_from_utf8(w->project));
        at_check(!st.recorded && !st.trusted, "Stop trusting forgets the project");
        showSettings_ = false;
    });

    // A trusted project whose only code is a wide tool (no plugin): its engine starts before the check ends, the tools ask
    // again when the check says "trusted", and nothing is reopened for it (only a held back plugin needs that).
    step(2, [this, w] {
        w->toolsOnly = w->root + "/tools_only";
        ScaffoldOptions so;
        so.name = "Tools Only";
        auto made = create_project(w->toolsOnly, "2d-empty", so);
        at_check(made.ok(), "the tools-only project was made");
        if (!made.ok()) return;
        write_file(w->toolsOnly + "/tools/spawn.js",
                   "export default {\n  name: 'spawn',\n  capabilities: ['read', 'state', 'writeProject'],\n"
                   "  run() { return {}; }\n};\n");
        at_check(grant_project_trust(fs::path_from_utf8(w->toolsOnly), TrustMode::Version).ok(),
                 "...and trusted by version before it opens");
        trustAutoReopen_ = true;
        w->reopens = trustAutoReopens_;
        open_project(w->toolsOnly);
    });
    step(1, [this, w] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this, w] {
            std::error_code ec;
            return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 &&
                   stdfs::equivalent(projectDir_, w->toolsOnly, ec) && !trust_check_pending();
        };
        atWaitWhat_ = "the tools-only project to open and its trust check to end";
    });
    step(3, [this, w] {
        trustAutoReopen_ = false;
        at_check(trust_.trusted && !trustShown_, "a trusted project with a wide tool opens without a question");
        at_check(engine_ && !engine_->plugins_held_back_for_trust() && !trustPluginsHeldBack_,
                 "...its engine held no plugin back (it has none)");
        at_check(trustAutoReopens_ == w->reopens, "...so the check did not reopen it");
        at_check(!trustToolsAskedEarly_, "...and its tools asked again once the check said trusted");
        if (engine_) {
            // A tool's command is "project." + its name.
            const CommandResult spawned = engine_->commands().call("project.spawn", Json::object());
            at_check(spawned.ok, "...and its wide tool runs (project.spawn answers ok): " + spawned.error.dump());
        }
    });

    // A project that is not in the trust record and has nothing gated (a downloaded one, or one made before the record existed) is
    // asked once: Not now is remembered per project, File > Project Trust... opens the question again, Trust this project records
    // the folder (an id in factoria.json) or this version (none). A project the editor's New project made is in the record already.
    auto wait_project = [this, &step, w](std::string T4World::* dir, const char* what) {
        step(1, [this, w, dir, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = [this, w, dir] {
                std::error_code ec;
                return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 &&
                       stdfs::equivalent(projectDir_, (*w).*dir, ec) && !trust_check_pending();
            };
            atWaitWhat_ = what;
        });
    };
    step(2, [this, w] {
        w->flat = w->root + "/flat";
        ScaffoldOptions so;
        so.name = "Flat Project";
        auto made = create_project(w->flat, "2d-empty", so);
        at_check(made.ok(), "the project without an id was made");
        if (!made.ok()) return;
        auto json = parse_json(read_file(w->flat + "/factoria.json"));
        if (json.ok()) {
            Json doc = *json;
            doc.erase("id");
            write_file(w->flat + "/factoria.json", doc.dump(2));
        }
        at_check(project_trust_id(fs::path_from_utf8(w->flat)).empty(), "...and has no id");
        open_project(w->flat);
    });
    wait_project(&T4World::flat, "the project without an id to open and its trust check to end");
    step(3, [this, w] {
        at_check(trustShown_ && trustAsked_ && trust_.trusted && !trust_.inRecord && !trust_.needsDecision,
                 "a project with nothing gated that is not in the trust record opens with the question");
        at_check(at_visible("trust:window") && at_visible("trust:record") && at_visible("trust:later") &&
                     !at_visible("trust:version") && !at_visible("trust:folder"),
                 "...with Trust this project and Not now (one dialog, no version or folder choice)");
        at_check(dialog_fits(shell_->ui(), settings_dock().dialogNodes, "trust:window"),
                 "...which fits the editor window");
        at_check(!project_in_trust_record(fs::path_from_utf8(w->flat)), "...the AI still fences its files");
    });
    snap("editor_trust_record_dialog.png");
    click("trust:later");
    step(3, [this, w] {
        at_check(!trustShown_ && engine_ != nullptr, "Not now closes the question and leaves the project open");
        at_check(trust_prompt_is_dismissed(), "...remembered for this project, in the editor's own folder");
        at_check(!project_in_trust_record(fs::path_from_utf8(w->flat)), "...and the record is untouched");
    });
    step(2, [this, w] { open_project(w->flat); });
    wait_project(&T4World::flat, "the project without an id to open again");
    step(3, [this] {
        at_check(!trustShown_ && !trustAsked_ && !trust_.inRecord, "opening it again does not ask again");
        open_settings("trust");  // File > Project Trust...
        trust_check_start(TrustCheck::Menu);
    });
    wait_check();
    step(3, [this] {
        at_check(!trustShown_ && !trustAsked_ && at_visible("trust:record") && !at_visible("trust:later"),
                 "File > Project Trust... of a project that is not in the record can record it");
        at_check(!trustHasId_, "...and says this version, as factoria.json has no id");
    });
    snap("editor_trust_record_menu.png");
    click("trust:record");
    wait_check();
    step(3, [this, w] {
        const ProjectTrustStatus st = project_trust_status(fs::path_from_utf8(w->flat));
        at_check(st.recorded && st.mode == TrustMode::Version && st.inRecord,
                 "Trust this project records this version");
        showSettings_ = false;
        at_check(project_in_trust_record(fs::path_from_utf8(w->flat)), "...and the AI reads its files as instructions");
        at_check(!trustShown_, "...with no question over the editor");
        at_check(!trust_prompt_is_dismissed(), "...and the Not now answer is cleared");
    });

    // With an id the same button trusts the folder.
    step(2, [this, w] {
        w->withId = w->root + "/with_id";
        ScaffoldOptions so;
        so.name = "Id Project";
        so.id = "com.example.trustid";
        auto made = create_project(w->withId, "2d-empty", so);
        at_check(made.ok(), "the project with an id was made");
        if (!made.ok()) return;
        open_project(w->withId);
    });
    wait_project(&T4World::withId, "the project with an id to open and its trust check to end");
    step(3, [this] {
        at_check(trustShown_ && trustAsked_ && trustHasId_ && at_visible("trust:record"),
                 "a project with an id that is not in the record asks too");
    });
    click("trust:record");
    wait_check();
    step(3, [this, w] {
        const ProjectTrustStatus st = project_trust_status(fs::path_from_utf8(w->withId));
        at_check(st.recorded && st.mode == TrustMode::Folder && st.inRecord, "Trust this project records the folder");
        at_check(!trustShown_, "...and the window closes");
    });
    step(2, [this, w] { open_project(w->withId); });
    wait_project(&T4World::withId, "the project with an id to open again");
    step(3, [this] { at_check(!trustShown_ && trust_.inRecord, "a project in the record opens without a question"); });

    // A project without an id whose code cannot all be listed and hashed (a test that imports a module by a name only
    // running it would tell: the same on every platform and file system): no version can be trusted and no folder can
    // without an id, so Trust this project is off and the amber text says to add one.
    step(2, [this, w] {
        w->opaque = w->root + "/opaque";
        ScaffoldOptions so;
        so.name = "Opaque Project";
        auto made = create_project(w->opaque, "2d-empty", so);
        at_check(made.ok(), "the project whose code cannot all be hashed was made");
        if (!made.ok()) return;
        auto json = parse_json(read_file(w->opaque + "/factoria.json"));
        if (json.ok()) {
            Json doc = *json;
            doc.erase("id");
            write_file(w->opaque + "/factoria.json", doc.dump(2));
        }
        write_file(w->opaque + "/tests/dynamic.test.js",
                   "const name = 'other';\nconst m = await import('./' + name + '.js');\nexport default {};\n");
        at_check(project_trust_id(fs::path_from_utf8(w->opaque)).empty(), "...it has no id");
        open_project(w->opaque);
    });
    wait_project(&T4World::opaque, "the project whose code cannot all be hashed to open and its trust check to end");
    step(3, [this] {
        at_check(trust_.incomplete && !trust_.needsDecision && !trust_.inRecord && !trustHasId_ && !trustCheckFailed_,
                 "a project without an id whose code cannot all be hashed is incomplete, with nothing to decide");
        at_check(trustShown_ && trustAsked_ && at_visible("trust:record") && !at_enabled("trust:record"),
                 "...so it asks, with Trust this project off");
        at_check(at_visible("trust:needid") && !at_visible("trust:checkfailed"),
                 "...and the amber text says what it needs (an id), not that the check failed");
        at_check(at_visible("trust:later") && at_enabled("trust:later"), "...and Not now still works");
        at_check(dialog_fits(shell_->ui(), settings_dock().dialogNodes, "trust:window"),
                 "...which fits the editor window");
    });
    snap("editor_trust_record_incomplete.png");
    click("trust:later");
    step(3, [this] { at_check(!trustShown_ && engine_ != nullptr, "Not now closes it and leaves the project open"); });

    // What the editor's New project made (dialogs.cpp calls trust_created_project) is in the record: no question.
    step(2, [this, w] {
        w->created = w->root + "/created";
        ScaffoldOptions so;
        so.name = "Created Project";
        auto made = create_project(w->created, "2d-empty", so);
        at_check(made.ok(), "the New project's project was made");
        if (!made.ok()) return;
        trust_created_project(fs::path_from_utf8(w->created));
        open_project(w->created);
    });
    wait_project(&T4World::created, "the New project's project to open and its trust check to end");
    step(3, [this] {
        at_check(!trustShown_ && trust_.inRecord, "a project the editor made opens without a question");
        trustRecordAsk_ = false;  // the rest of the autotest opens projects of its own
    });

    // A project with nothing to gate is accepted by the check; a wide tool that appears afterwards (the AI of the editor, a
    // git pull, an unzip) is not covered by that answer: the script system asks the record again at every reload and the
    // tool loads as a stub.
    step(2, [this, w] {
        w->nothing = w->root + "/nothing_to_gate";
        ScaffoldOptions so;
        so.name = "Nothing To Gate";
        auto made = create_project(w->nothing, "2d-empty", so);
        at_check(made.ok(), "the nothing-to-gate project was made");
        if (!made.ok()) return;
        trustAutoReopen_ = true;
        open_project(w->nothing);
    });
    step(1, [this, w] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this, w] {
            std::error_code ec;
            return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 &&
                   stdfs::equivalent(projectDir_, w->nothing, ec) && !trust_check_pending();
        };
        atWaitWhat_ = "the nothing-to-gate project to open and its trust check to end";
    });
    step(3, [this, w] {
        trustAutoReopen_ = false;
        at_check(trust_.trusted && trust_.source == "nothing to gate", "a project with no code to gate is accepted");
        if (!engine_) return;
        write_file(w->nothing + "/tools/late.js",
                   "export default {\n  name: 'late.wide',\n  capabilities: ['read', 'state', 'writeAnywhere'],\n"
                   "  run() { return {}; }\n};\n");
        engine_->scripts().reload_tools();
        bool skipped = false;
        for (const SkippedTool& t : engine_->scripts().skipped_tools())
            if (t.file == "tools/late.js") skipped = true;
        at_check(skipped, "...a wide tool added after that check is left out as a stub, not run with full rights");
    });

    // Back on the fixture.
    step(2, [this, w] { open_project(w->fixtureDir); });
    step(1, [this, w] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this, w] {
            std::error_code ec;
            return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 &&
                   stdfs::equivalent(projectDir_, w->fixtureDir, ec);
        };
        atWaitWhat_ = "the fixture project to open again";
    });
    step(2, [w] {
        std::error_code ec;
        stdfs::remove_all(w->root, ec);
    });
}

}  // namespace fa::editor
