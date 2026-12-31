#include "fa/tooling/assets_move.h"
#include "fa/tooling/tooling.h"

#include <filesystem>

#include "fa/runtime/engine.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/examples.h"
#include "fa/tooling/ci_workflow.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/ios_sim.h"
#include "fa/tooling/level_texture.h"
#include "fa/tooling/live_host.h"
#include "fa/tooling/material_graph.h"
#include "fa/tooling/graphics_settings.h"
#include "fa/tooling/menu_kit.h"
#include "fa/tooling/net_check.h"
#include "fa/tooling/credits.h"
#include "fa/tooling/perf.h"
#include "fa/tooling/project_graph.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/play_auto.h"
#include "fa/tooling/play_tune.h"
#include "fa/tooling/play_best_window.h"
#include "fa/tooling/assets_search.h"
#include "fa/tooling/design_review.h"
#include "fa/tooling/image_regions.h"
#include "fa/tooling/play_to_test.h"
#include "fa/tooling/agent_cost.h"
#include "fa/tooling/self_update.h"
#include "fa/tooling/relay_server.h"
#include "fa/tooling/serve_web.h"
#include "fa/tooling/sign.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/ui_lint.h"
#include "fa/tooling/video_check.h"
#include "fa/tooling/window_test.h"
#include "live_internal.h"
#include "toon_material.h"
#include "usd_export.h"

namespace fa {

void register_tooling_commands(CommandRegistry& registry, const std::string& projectDir, bool scratchProject) {
    register_feedback_commands(registry, projectDir);
    register_docs_commands(registry);
    register_api_export_commands(registry);
    register_agent_cost_commands(registry);
    register_fs_commands(registry, projectDir);
    register_asset_commands(registry, projectDir);
    register_asset_move_command(registry, projectDir);
    register_validate_commands(registry, projectDir);
    register_net_check_commands(registry, projectDir);
    register_project_graph_commands(registry, projectDir);
    register_ui_lint_commands(registry, projectDir);
    register_shader_commands(registry, projectDir);
    register_material_graph_commands(registry, projectDir);
    assets_detail::register_toon_material_command(registry, projectDir);
    register_level_texture_commands(registry, projectDir);
    register_translation_commands(registry, projectDir);
    register_export_commands(registry, projectDir);
    register_project_keys_commands(registry, projectDir);
    register_serve_web_commands(registry, projectDir);
    register_live_commands(registry, projectDir);
    register_validator_commands(registry, projectDir);
    register_relay_commands(registry);
    register_publish_commands(registry, projectDir);
    register_ios_sim_commands(registry, projectDir);
    register_audio_commands(registry, projectDir);
    register_plugin_commands(registry, projectDir);
    register_window_test_commands(registry, projectDir);
    register_scaffold_commands(registry, projectDir);
    register_project_trust_commands(registry, projectDir);
    register_sign_commands(registry, projectDir);
    register_crypto_commands(registry, scratchProject ? std::string() : projectDir);  // no project: the current folder
    register_ci_workflow_commands(registry, projectDir);
    register_menu_kit_commands(registry, projectDir);
    register_upgrade_commands(registry, projectDir);
    register_graphics_settings_commands(registry, projectDir);
    register_perf_commands(registry, projectDir);
    register_play_auto_commands(registry, projectDir);
    register_play_tune_commands(registry, projectDir);
    register_play_to_test_commands(registry, projectDir);
    register_play_best_window_commands(registry, projectDir);
    register_design_review_commands(registry, projectDir);
    register_assets_search_commands(registry, projectDir);
    register_screenshot_diff_commands(registry, projectDir);
    register_video_check_commands(registry, projectDir);
    register_script_trace_commands(registry, projectDir);
    register_script_map_commands(registry, projectDir);
    register_checkpoint_commands(registry, projectDir);
    register_credits_commands(registry, projectDir);
    register_examples_commands(registry);
    register_platform_setup_commands(registry, projectDir);
    register_setup_commands(registry);
    register_update_commands(registry);
    usdx::register_usd_export_command(registry, projectDir);
}

ValidateOptions engine_validate_options(Engine& engine) {
    ValidateOptions vo;
    Engine* e = &engine;
    vo.scriptCheck = [e](const std::string&, const std::string& scriptPath) {
        std::vector<ValidationIssue> issues;
        std::string brokenImport;
        auto r = e->scripts().check_syntax(scriptPath, &brokenImport);
        if (!r.ok()) {
            ValidationIssue i;
            if (!brokenImport.empty()) {
                // An imported .json that does not parse: the problem is IN that file ("file:line:column: invalid JSON").
                i.file = brokenImport;
                i.message = r.error().message;
                i.hint = r.error().hint;
            } else {
                i.file = scriptPath;
                i.message = "Syntax error: " + r.error().message;
                i.hint = r.error().hint.empty() ? "Fix the script; 'factoria call script.eval' can test snippets."
                                                : r.error().hint;
            }
            issues.push_back(std::move(i));
        }
        return issues;
    };
    vo.loadCheck = [e](const std::string& scriptPath) { return e->scripts().check_load(scriptPath); };
    vo.skippedToolNotes = [e] {
        std::vector<ValidationIssue> notes;
        for (const SkippedTool& t : e->scripts().skipped_tools())
            notes.push_back(
                {t.file, "",
                 "This tool was not loaded and not checked: it asks for more than {read, state} and the project is "
                 "not trusted, so none of its code ran (" +
                     t.reason + ")",
                 "Read the project's tools and trust it (`factoria trust <folder>`, or the editor's Trust dialog); "
                 "then run the validation again."});
        return notes;
    };
    vo.scriptApi = e->scripts().api_manifest();
    vo.propsCheck = [e](const std::string& modulePath, const Json& props) {
        return e->scripts().check_props(modulePath, props);
    };
    vo.hooksCheck = [e](const std::string& modulePath) { return e->scripts().check_hooks(modulePath); };
    return vo;
}

void register_project_commands(Engine& engine, const std::string& projectDir, bool scratchProject) {
    install_deprecations();  // the runtime warnings of the deprecated commands and fields (a CLI start-up did it already)
    CommandRegistry& registry = engine.commands();
    if (!projectDir.empty()) {
        register_tooling_commands(registry, projectDir, scratchProject);
        // assets.move bound to this engine: the open scene and the watch of the files follow the move.
        {
            Engine* e = &engine;
            register_asset_move_command(registry, projectDir,
                                        {.check = [e](const AssetMove&) { check_engine_for_move(*e); },
                                         .applied = [e](const AssetMove& move) { apply_asset_move(*e, move); },
                                         .fault = {}});
        }
        // project.validate bound to this engine: script syntax and Script.props go through its script system.
        if (const CommandInfo* ci = registry.info("project.validate")) {
            CommandInfo info = *ci;
            info.details +=
                " Warns about Script.props keys that do not exist on the behaviour, and about behaviour "
                "methods that look like misspelled lifecycle hooks (update() or onupdate() instead of "
                "onUpdate()), and about a class field that shadows a Behaviour method (on, after, every, world). "
                "Reports, as file:line:column, "
                "a name imported from \"factoria\" that does not exist, a member the engine's objects lack "
                "(physics.raycats), a literal component name that is wrong, a module whose top level throws, and a "
                "colour array that mixes 0..1 and 0..255, or that has channels over 1 (none over 8) and none in 0..1, "
                "so it reads as "
                "almost black (for MeshRenderer.emissive the warning points to emissiveStrength), or that is written "
                "0..255 throughout, with the 0..1 value to write (not for emissive and light colours) "
                "(docs/SCRIPTING.md, "
                "\"What factoria "
                "validate checks in a script\").";
            Engine* e = &engine;
            registry.add(info, [e, projectDir](const Json&) {
                return validate_project(projectDir, engine_validate_options(*e)).to_json();
            });
        }
    } else {
        register_docs_commands(registry);
        register_api_export_commands(registry);
        register_agent_cost_commands(registry);
        register_setup_commands(registry);
        register_crypto_commands(registry, projectDir);  // a release is signed outside any project
        register_examples_commands(
            registry);  // project.examples works before a project exists (the tooling set has it too)
    }
    register_api_reference_command(registry, engine.scripts());
    {
        CommandInfo info;
        info.name = "project.templates";
        info.summary = "List the project templates `project.create` can start from.";
        info.description = "Returns [{name, description, dimension}]. Example: {}.";
        info.category = "project";
        registry.add(info, [](const Json&) {
            Json arr = Json::array();
            for (const auto& t : list_templates())
                arr.push_back(
                    Json::object({{"name", t.name}, {"description", t.description}, {"dimension", t.dimension}}));
            return arr;
        });
    }
    {
        CommandInfo info;
        info.name = "project.create";
        info.summary = "Create a new game project from a template.";
        info.description =
            "Creates `dir` (relative to the server's working directory unless absolute) with factoria.json, a scene, "
            "scripts, a test, AGENTS.md, ENGINE_FEEDBACK.json and the real types/factoria.d.ts. Afterwards start "
            "`factoria mcp --project <dir>` to work on it. With `example` instead of `template` the project is a copy "
            "of an "
            "example game of the installed version (project.examples lists them): its zip is downloaded from the "
            "GitHub "
            "release (needs the network capability and the internet the first time; it is kept in FactorIA's cache "
            "folder), "
            "checked against the release's size and SHA-256, and unpacked into a hidden folder that is renamed to "
            "`dir` at the "
            "end, so a failure leaves nothing. Examples: "
            "{\"dir\":\"my-game\",\"template\":\"2d-platformer\",\"name\":\"My Game\"} and "
            "{\"dir\":\"block-push\",\"example\":\"block-push\"}.";
        info.readOnly = false;
        info.category = "project";
        info.inputSchema = Json::parse(R"({
          "type":"object","required":["dir"],
          "properties":{
            "dir":{"type":"string","x-fa-path":"write","description":"Target folder (created; must be empty or new). With a project open, a caller that may not write anywhere (an agent, an MCP client) gives a folder inside the project, relative to it; the command line may name any folder."},
            "template":{"type":"string","description":"2d-empty, 2d-platformer, 3d-empty, 3d-racing, retro-2d, retro-3d, diorama or xr-room (see project.templates). Default 2d-empty; not together with `example`."},
            "example":{"type":"string","description":"Start from this example game of the installed version instead of a template (names: project.examples). Downloads it the first time. Not together with `template`."},
            "name":{"type":"string","description":"Display name (default: folder name; an example keeps its own unless given)."},
            "id":{"type":"string","description":"Reverse-DNS id, e.g. com.example.mygame (an example keeps its own unless given)."}
          }})");
        registry.add(info, [](const Json& a) {
            ScaffoldOptions o;
            o.name = a.value("name", std::string());
            o.id = a.value("id", std::string());
            std::error_code ec;
            // With a project open the folder of a caller that may not write anywhere stays inside the project (the same rule as every
            // path a caller gives to a writer); one that may (the command line) names any folder, relative to the working directory.
            std::string dir;
            if (caller_capabilities().has(Capability::WriteAnywhere))
                dir = fs::path_to_utf8(std::filesystem::absolute(fs::path_from_utf8(a.at("dir").get<std::string>()), ec)
                                           .lexically_normal());
            else
                dir = resolve_caller_write_path(a.at("dir").get<std::string>(), "project.create");
            if (a.contains("example")) return create_example_for_command(a, dir);
            auto r = create_project(dir, a.value("template", std::string("2d-empty")), o);
            if (!r.ok()) throw CommandError("failed", r.error().message, r.error().hint);
            // A project the user made is their own; an AI's or an MCP client's is not (fa/tooling/project_trust.h).
            trust_project_created_by_command(fs::path_from_utf8(r->dir));
            return r->to_json();
        });
    }
    // project.create makes a new folder where its caller says (with no project open there is no root to keep it in: the bootstrap flow of
    // `factoria mcp` without a project calls it with an absolute folder), so it is declared writeProject, not writeAnywhere.
    declare_command_capabilities(registry, {{"project.templates", capability_sets::reads()},
                                            {"project.create", capability_sets::writes_project()}});
    if (!projectDir.empty()) register_device_commands(registry, projectDir);  // after the commands it wraps
}

}  // namespace fa
