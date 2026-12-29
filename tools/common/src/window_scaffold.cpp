// project.new_window and project.new_tool: a window of the editor (docs/PROJECT_WINDOWS.md) or a command tool
// (docs/EXTENDING.md) to start from. Each kind of file is a row of the table below, so another one is another row.
#include <algorithm>
#include <cctype>
#include <filesystem>
#include <string>
#include <string_view>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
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
  capabilities: ["read"], // the most its commands may do; add "writeProject" to change the project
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
  capabilities: ["read"], // the most its commands may do; add "writeProject" to change the project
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

struct Scaffold {
    const char* command;
    const char* what;    // "window"
    const char* folder;  // of its file
    bool isCommand;      // the file's name is a command's too: project.<name>
    const char* text;    // {{NAME}} and {{TITLE}} (a JSON string) are replaced
    const char* titleArg;
    const char* titleHelp;
    const char* summary;
    const char* description;
    const char* nameHelp;
};

constexpr Scaffold kScaffolds[] = {
    {"project.new_window", "window", "tools/windows/", false, kWindowText, "title",
     "What the Panels menu and the panel's tab say. Default: the name in words.",
     "Write a new window of the editor (tools/windows/<name>.js) from a template.",
     "Writes a window that runs as it is: a button, a count and a list of the scene's entities, with "
     "`capabilities: [\"read\"]`. Never writes over a file. With `dryRun` true nothing is written and `text` holds "
     "what would be. Returns {file, panel, text?, nextSteps[], dryRun?}. Then drive it without the editor with "
     "window_test.open, window_test.read, window_test.press and window_test.type, or open it in the editor "
     "(Panels, under the project's group). Example: {\"name\": \"level_check\", \"title\": \"Level check\"}. "
     "Details: docs_read {\"name\":\"project_windows\"}.",
     "The file's name without .js: letters, digits, _ - and . (at most 64)."},
    {"project.new_tool", "tool", "tools/", true, kToolText, "summary",
     "One line that says what the command does. Default: the name in words.",
     "Write a new command of the project (tools/<name>.js) from a template.",
     "Writes a tool that runs as it is: the command project.<name>, which lists the scene's entities, with "
     "`capabilities: [\"read\"]` and an `input` schema. The editor gives it a panel with a form. Never writes over a "
     "file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, command, text?, "
     "nextSteps[], dryRun?}. Example: {\"name\": \"count_coins\"}. Details: docs_read {\"name\":\"extending\"}.",
     "The command's name after \"project.\": letters, digits and _ (at most 64)."},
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

// A name that is good for both kinds, made from one that is not.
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
    if (kind.isCommand)
        ok = ok && std::all_of(name.begin(), name.end(),
                               [](char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0 || c == '_'; });
    if (ok) return;
    const std::string better = plain_name(name);
    throw CommandError("invalid_argument", "'" + name + "' cannot be the name of a " + kind.what,
                       std::string(kind.nameHelp) + (better.empty() || better == name || device_name(better)
                                                         ? std::string()
                                                         : " Try \"" + better + "\"."));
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
    if (kind.isCommand && registry.has("project." + name))
        throw CommandError("invalid_argument", "there is a command project." + name + " already",
                           "Choose another name: a tool cannot take the name of a command.");
    std::string title = a.value(kind.titleArg, std::string());
    if (title.empty()) title = in_words(name);
    const std::string text = replace_all(replace_all(kind.text, "{{NAME}}", name), "{{TITLE}}",
                                         Json(title).dump(-1, ' ', false, Json::error_handler_t::replace));
    const bool dryRun = a.value("dryRun", false);
    if (!dryRun) {
        std::string err;
        if (!tooling_detail::write_file(*file, text, &err)) throw CommandError("failed", err);
    }
    Json out = Json{{"file", rel}};
    Json next = Json::array();
    if (kind.isCommand) {
        out["command"] = "project." + name;
        next.push_back("Run it: factoria call project." + name +
                       " (in an editor or an MCP server that is open, it is "
                       "there once the file is loaded).");
        next.push_back("Edit " + rel + ": `input` is the schema of its arguments, run(args) its code.");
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
        info.inputSchema = Json{
            {"type", "object"},
            {"required", Json::array({"name"})},
            {"additionalProperties", false},
            {"properties",
             {{"name", {{"type", "string"}, {"description", kind.nameHelp}}},
              {kind.titleArg, {{"type", "string"}, {"maxLength", 120}, {"description", kind.titleHelp}}},
              {"dryRun",
               {{"type", "boolean"}, {"default", false}, {"description", "true = write nothing, return the text."}}}}}};
        registry.add(
            info, [&registry, projectDir, &kind](const Json& a) { return write_new(registry, projectDir, kind, a); });
        declare_command_capabilities(registry, {{kind.command, capability_sets::writes_project()}});
    }
}

}  // namespace fa
