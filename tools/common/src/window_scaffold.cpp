// project.new_window, new_tool, new_control and new_action: a window of the editor (docs/PROJECT_WINDOWS.md), a command
// tool (docs/EXTENDING.md), an Inspector control or a menu action (docs/EXTENDING_EDITOR.md) to start from. Each kind of
// file is a row of the table below.
#include <algorithm>
#include <cctype>
#include <filesystem>
#include <string>
#include <string_view>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/window_runtime.h"
#include "util.h"

namespace fa {
namespace {

constexpr const char* kWindowText =
    R"js(// A window of the editor (docs/PROJECT_WINDOWS.md). Save the file and the window reloads.
// `factoria api --dts` writes its types.

/** @param {import("factoria:window").Ctx} ctx */
function refresh(ctx) {
  const found = ctx.call("scene.list_entities", { limit: 1000 });
  ctx.state.names = found.entities.map((e) => ({ id: e.id, name: e.name }));
  ctx.state.total = found.total;
}

/** @type {import("factoria:window").Window} */
export default {
  title: {{TITLE}},
  capabilities: ["read"], // the most its commands may do; "state" changes the scene, "writeProject" files
  state: { names: [], total: 0 },
  open(ctx) {
    refresh(ctx);
  },
  view(ctx) {
    return {
      kind: "column",
      id: "root",
      props: { gap: 8 },
      children: [
        { kind: "button", id: "refresh", name: "Refresh" },
        { kind: "text", id: "count", props: { text: ctx.state.total + " entities in the scene" } },
        { kind: "list", id: "names", name: "Entities",
          props: { items: ctx.state.names, grow: 1, placeholder: "The scene has no entities." } },
      ],
    };
  },
  on: {
    refresh(event, ctx) {
      refresh(ctx);
    },
  },
};
)js";

constexpr const char* kToolText =
    R"js(// The command project.{{NAME}} (docs/EXTENDING.md). The editor gives it a panel with a form made from `input`.
import { fa } from "factoria";

export default {
  name: "{{NAME}}",
  summary: {{TITLE}},
  description: "Returns {total, names[]} of the entities of the scene. Example: {\"tag\": \"enemy\"}",
  readOnly: true,
  capabilities: ["read"], // the most its commands may do; "state" changes the scene, "writeProject" files
  input: {
    type: "object",
    additionalProperties: false,
    properties: { tag: { type: "string", description: "Only the entities with this tag." } },
  },
  run(args) {
    const found = fa.call("scene.list_entities", args.tag ? { tag: args.tag } : {});
    return { total: found.total, names: found.entities.map((e) => e.name) };
  },
};
)js";

constexpr const char* kControlText =
    R"js(// An Inspector control (docs/EXTENDING_EDITOR.md). Save the file and the Inspector reloads it.
const ONLY = {{ONLY}}; // the fields it shows; null: all of them

/** @type {import("factoria:window").Control} */
export default {
  for: {{FOR}},
  view(ctx) {
    const names = ONLY ?? Object.keys(ctx.values);
    return {
      kind: "column",
      id: "root",
      props: { gap: 8 },
      children: [
        { kind: "text", id: "selection_info",
          props: { text: ctx.ids.length + " selected, " + ctx.mixed.length + " of its fields differ" } },
        // The Inspector's own editor of each field. Put your widgets in the place of any of them.
        ...names.map((id) => ({ kind: "field", id })),
      ],
    };
  },
  // A widget of yours writes a field of every selected entity, in one step of Undo:
  // on: { upright(event, ctx) { ctx.set("rotation", [0, 0, 0]); } },
};
)js";

constexpr const char* kActionText =
    R"js(// An action of the editor's menus (docs/EXTENDING_EDITOR.md). Save the file and the menus have it.

/** @type {import("factoria:window").Action} */
export default {
  title: {{TITLE}},
  where: ["hierarchy", "scene", "search"],
  when: { all: ["Transform"] },
  capabilities: ["read", "state"], // the most its commands may do
  run(ctx) {
    // Moves the selected entities to whole units, in one step of Undo.
    const entities = ctx.selection.ids.map((id) => {
      const transform = ctx.call("scene.get_entity", { id }).components.Transform;
      return { id, fields: { position: transform.position.map(Math.round) } };
    });
    ctx.call("scene.set_components", { component: "Transform", entities });
  },
};
)js";

enum class Kind { Window, Tool, Control, Action };

struct Scaffold {
    Kind kind;
    const char* command;
    const char* what;      // "window"
    const char* folder;    // of its file
    const char* text;      // {{NAME}}, {{TITLE}} (a JSON string), and a control's {{FOR}} and {{ONLY}} are replaced
    const char* titleArg;  // nullptr: the file says no title
    const char* titleHelp;
    const char* summary;
    const char* description;
    const char* nameHelp;
};

constexpr Scaffold kScaffolds[] = {
    {Kind::Window, "project.new_window", "window", "tools/windows/", kWindowText, "title",
     "What the Panels menu and the panel's tab say. Default: the name in words.",
     "Write a new window of the editor (tools/windows/<name>.js) from a template.",
     "Writes a window that runs as it is: a button, a count and a list of the scene's entities, with "
     "`capabilities: [\"read\"]`. Never writes over a file. With `dryRun` true nothing is written and `text` holds "
     "what would be. Returns {file, panel, text?, nextSteps[], dryRun?}. Then drive it without the editor with "
     "window_test.open, window_test.read, window_test.press and window_test.type, or open it in the editor "
     "(Panels, under the project's group). Example: {\"name\": \"level_check\", \"title\": \"Level check\"}. "
     "Details: docs_read {\"name\":\"project-windows\"}.",
     "The file's name without .js: letters, digits, _ - and . (at most 64)."},
    {Kind::Tool, "project.new_tool", "tool", "tools/", kToolText, "summary",
     "One line that says what the command does. Default: the name in words.",
     "Write a new command of the project (tools/<name>.js) from a template.",
     "Writes a tool that runs as it is: the command project.<name>, which lists the scene's entities, with "
     "`capabilities: [\"read\"]` and an `input` schema. The editor gives it a panel with a form. Never writes over a "
     "file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, command, text?, "
     "nextSteps[], dryRun?}. Example: {\"name\": \"count_coins\"}. Details: docs_read {\"name\":\"extending\"}.",
     "The command's name after \"project.\": letters, digits and _ (at most 64)."},
    {Kind::Control, "project.new_control", "control", "tools/inspector/", kControlText, nullptr, nullptr,
     "Write a new Inspector control of the project (tools/inspector/<name>.js) from a template.",
     "Writes a control that runs as it is: how many are selected, and the Inspector's own editor of each field of "
     "what `for` names. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would "
     "be. "
     "Returns {file, for, text?, nextSteps[], dryRun?}. Example: {\"name\": \"surface\", \"for\": "
     "\"MeshRenderer\"}. Details: docs_read {\"name\":\"extending-editor\"}.",
     "The file's name without .js: letters, digits, _ - and . (at most 64)."},
    {Kind::Action, "project.new_action", "action", "tools/actions/", kActionText, "title",
     "What the menus say. Default: the name in words.",
     "Write a new menu action of the editor (tools/actions/<name>.js) from a template.",
     "Writes an action that runs as it is: it moves the selected entities to whole units, offered in the menus of "
     "entities that have a Transform. Never writes over a file. With `dryRun` true nothing is written and `text` holds "
     "what would be. Returns {file, text?, nextSteps[], dryRun?}. Example: {\"name\": \"snap\", \"title\": "
     "\"Snap to grid\"}. Details: docs_read {\"name\":\"extending-editor\"}.",
     "The file's name without .js: letters, digits, _ - and . (at most 64)."},
};

// "level_check" -> "Level check".
std::string in_words(std::string_view name) {
    std::string out;
    for (const char c : name) {
        const bool gap = c == '_' || c == '-' || c == '.';
        if (!gap)
            out += c;
        else if (!out.empty() && out.back() != ' ')
            out += ' ';
    }
    while (!out.empty() && out.back() == ' ') out.pop_back();
    if (!out.empty()) out[0] = char(std::toupper(static_cast<unsigned char>(out[0])));
    return out;
}

// A name that is good for every kind, made from one that is not.
std::string plain_name(std::string_view name) {
    std::string out;
    for (const char c : name.substr(0, 64)) {
        const auto u = static_cast<unsigned char>(c);
        if (u < 128 && std::isalnum(u))
            out += char(std::tolower(u));
        else if (!out.empty() && out.back() != '_')
            out += '_';
    }
    while (!out.empty() && out.back() == '_') out.pop_back();
    return out;
}

bool device_name(std::string_view name) {  // Windows opens a device instead of such a file, whatever its extension
    const std::string stem = to_lower(name.substr(0, name.find('.')));
    if (stem == "con" || stem == "prn" || stem == "aux" || stem == "nul") return true;
    return stem.size() == 4 && (stem.starts_with("com") || stem.starts_with("lpt")) && stem[3] >= '0' && stem[3] <= '9';
}

void check_name(const Scaffold& kind, const std::string& name) {
    bool ok = window_id_ok(name) && name.front() != '.' && !device_name(name);
    if (kind.kind == Kind::Tool)
        ok = ok && std::all_of(name.begin(), name.end(),
                               [](char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0 || c == '_'; });
    if (ok) return;
    const std::string better = plain_name(name);
    throw CommandError("invalid_argument", "'" + name + "' cannot be the name of a " + kind.what,
                       std::string(kind.nameHelp) + (better.empty() || better == name || device_name(better)
                                                         ? std::string()
                                                         : " Try \"" + better + "\"."));
}

// What a control draws: a component, a field of one, a script or a property of one. `only` gets the field or property
// it names. A name that does not exist is refused here, before a file is written.
void check_target(const std::string& projectDir, const std::string& target, Json& only) {
    const auto refused = [](const std::string& why, const std::string& hint) {
        throw CommandError("invalid_argument", "for: " + why, hint);
    };
    if (target.ends_with(".js") || target.find(".js#") != std::string::npos) {
        const std::size_t hash = target.find('#');
        const std::string script = target.substr(0, hash);
        const auto file = resolve_write_path(projectDir, script);
        std::error_code ec;
        if (!file.ok() || !std::filesystem::is_regular_file(*file, ec))
            refused("there is no script \"" + script + "\"", "Name one of the project: \"scripts/enemy.js\".");
        if (hash != std::string::npos) only = Json::array({target.substr(hash + 1)});
        return;
    }
    const std::size_t dot = target.find('.');
    const std::string component = target.substr(0, dot);
    const TypeInfo* type = TypeRegistry::global().find(component);
    if (!type) {
        std::vector<std::string> known;
        for (const TypeInfo* each : TypeRegistry::global().all()) known.push_back(each->name);
        refused("there is no component \"" + component + "\"", did_you_mean(component, known));
    }
    if (dot == std::string::npos) return;
    const std::string field = target.substr(dot + 1);
    if (!type->field(field)) {
        std::vector<std::string> known;
        for (const FieldInfo& each : type->fields) known.push_back(each.name);
        refused(component + " has no field \"" + field + "\"", did_you_mean(field, known));
    }
    only = Json::array({field});
}

Json write_new(const CommandRegistry& registry, const std::string& projectDir, const Scaffold& kind, const Json& a) {
    const std::string name = a.at("name").get<std::string>();
    check_name(kind, name);
    const std::string rel = kind.folder + name + ".js";
    if (!std::filesystem::exists(std::filesystem::path(fs::path_from_utf8(projectDir)) / kProjectFileName))
        throw CommandError("not_found", "no factoria.json in " + projectDir, "Run it from a game's folder.");
    const auto file = resolve_write_path(projectDir, rel);
    if (!file.ok()) throw CommandError("invalid_argument", file.error().message, file.error().hint);
    std::error_code ec;
    if (std::filesystem::exists(*file, ec))
        throw CommandError("invalid_argument", rel + " is already there",
                           std::string("Choose another name, or edit that ") + kind.what + ".");
    if (kind.kind == Kind::Tool && registry.has("project." + name))
        throw CommandError("invalid_argument", "there is a command project." + name + " already",
                           "Choose another name: a tool cannot take the name of a command.");
    const auto quoted = [](const Json& value) { return value.dump(-1, ' ', false, Json::error_handler_t::replace); };
    std::string title = kind.titleArg ? a.value(kind.titleArg, std::string()) : std::string();
    if (title.empty()) title = in_words(name);
    std::string text = replace_all(replace_all(kind.text, "{{NAME}}", name), "{{TITLE}}", quoted(title));
    std::string target;
    if (kind.kind == Kind::Control) {
        target = a.value("for", std::string("Transform"));
        Json only;  // null: every field
        check_target(projectDir, target, only);
        text = replace_all(replace_all(text, "{{ONLY}}", quoted(only)), "{{FOR}}", quoted(target));
    }
    const bool dryRun = a.value("dryRun", false);
    if (!dryRun) {
        std::string err;
        if (!tooling_detail::write_file(*file, text, &err)) throw CommandError("failed", err);
    }
    Json out = Json{{"file", rel}};
    Json next = Json::array();
    if (kind.kind == Kind::Tool) {
        out["command"] = "project." + name;
        next.push_back("Run it: factoria call project." + name +
                       " (in an editor or an MCP server that is open, it is "
                       "there once the file is loaded).");
        next.push_back("Edit " + rel + ": `input` is the schema of its arguments, run(args) its code.");
    } else if (kind.kind == Kind::Control) {
        out["for"] = target;
        next.push_back("Select an entity with it in the editor: the Inspector draws the control. Edit " + rel +
                       " and save: it reloads.");
    } else if (kind.kind == Kind::Action) {
        next.push_back("Select an entity with a Transform in the editor and open its menu, or search its title. Edit " +
                       rel + " and save: it reloads.");
    } else {
        out["panel"] = "window." + name;
        next.push_back("Drive it without the editor: window_test.open {\"window\": \"" + name +
                       "\"}, then window_test.read and window_test.press.");
        next.push_back("In the editor it is in the Panels menu, under the project's group. Edit " + rel +
                       " and save: it reloads.");
    }
    out["nextSteps"] = std::move(next);
    if (dryRun) {
        out["dryRun"] = true;
        out["text"] = text;
    }
    return out;
}

}  // namespace

void register_scaffold_commands(CommandRegistry& registry, const std::string& projectDir) {
    for (const Scaffold& kind : kScaffolds) {
        CommandInfo info;
        info.name = kind.command;
        info.category = "project";
        info.readOnly = false;
        info.summary = kind.summary;
        info.description = kind.description;
        Json properties = {
            {"name", {{"type", "string"}, {"description", kind.nameHelp}}},
            {"dryRun",
             {{"type", "boolean"}, {"default", false}, {"description", "true = write nothing, return the text."}}}};
        if (kind.titleArg)
            properties[kind.titleArg] = {{"type", "string"}, {"maxLength", 120}, {"description", kind.titleHelp}};
        if (kind.kind == Kind::Control)
            properties["for"] = {{"type", "string"},
                                 {"default", "Transform"},
                                 {"description", "What it draws: a component, \"Component.field\", a script "
                                                 "(\"scripts/enemy.js\") or a property of one "
                                                 "(\"scripts/enemy.js#patrol\")."}};
        info.inputSchema = Json{{"type", "object"},
                                {"required", Json::array({"name"})},
                                {"additionalProperties", false},
                                {"properties", std::move(properties)}};
        registry.add(
            info, [&registry, projectDir, &kind](const Json& a) { return write_new(registry, projectDir, kind, a); });
        declare_command_capabilities(registry, {{kind.command, capability_sets::writes_project()}});
    }
}

}  // namespace fa
