#include "fa/tooling/window_typings.h"

#include <string_view>
#include <vector>

#include "fa/core/capability.h"
#include "fa/toolui/icons.h"

namespace fa {

namespace {

// What stands for every window, whatever its kinds. The names a property's type uses are declared here.
constexpr const char* kHead = R"ts(
// --- Windows of the project: tools/windows/<id>.js (factoria docs project-windows) ---
// Written from the toolkit's own table of kinds and properties. Use it in a window's file with
//   /** @type {import("factoria:window").Window} */
//   const panel = { view: (ctx) => ({ kind: "column", id: "root", children: [] }) };
//   export default panel;
declare module "factoria:window" {
  /** A text: one for everybody, or one by language ("en" is needed). */
  export type Text = string | { en: string; es?: string; [language: string]: string | undefined };
  /** A step of the spacing, in points. */
  export type Space = 0 | 2 | 4 | 6 | 8 | 12 | 16 | 24;
  /** A colour: "#RGB", "#RGBA", "#RRGGBB", "#RRGGBBAA", or what an event of a colour field gave. */
  export type Color = string | number[] | { [key: string]: any };
  export interface Choice { id: string; name?: Text; icon?: IconName; tooltip?: Text; enabled?: boolean; reason?: Text }
  export interface Option extends Choice { group?: Text }
  export interface ListRow { id: string; name?: Text; icon?: IconName }
  export interface Tab { id: string; name?: Text; icon?: IconName; tooltip?: Text; closable?: boolean; unsaved?: boolean }
  export type MenuItem =
    | "-"
    | { id: string; label: Text; shortcut?: string; icon?: IconName; enabled?: boolean; reason?: Text; checked?: boolean; tooltip?: Text; items?: MenuItem[] };
  export interface Series { name?: Text; values: number[] }
  /** What happened to a node. */
  export interface Event {
    /** The id of the node. */
    id: string;
    /** The ids from the root: "root/form/apply". */
    path: string;
    event: "press" | "doubleClick" | "middle" | "context" | "dismiss" | "set" | "submit" | "choose" | "begin" | "change" | "commit" | "cancel" | "post";
    /** What was typed or chosen; of a list given its "count", the row's number. */
    value: any;
  }
  export interface Ctx<S = any> {
    /** What the window keeps while it is open: a copy of `state`. */
    state: S;
    /** What the person typed or chose, by the widget's path and by its id. */
    values: { [widget: string]: any };
    /** Runs a command and returns its result; a refusal throws an Error with a `hint`. */
    call(command: string, args?: { [key: string]: any }): any;
    /**
     * Sends the window an event once the tree of this one is shown: `on[id]` runs with `event.value`. For a job done in
     * parts that shows how far it got. For open(ctx) and handlers; view(ctx) and rows may not.
     */
    post(id: string, value?: any): void;
  }
  export type Handler<S = any> = (event: Event, ctx: Ctx<S>) => void | Promise<void>;
  /** A row of a list given its "count". */
  export type Row = Text | number | { name?: Text; id?: string | number; icon?: IconName };
)ts";

constexpr const char* kWindow = R"ts(
  export interface Window<S = any> {
    /** Written as a literal, so the Panels menu knows it without running the file. */
    title?: Text;
    minSize?: [number, number];
    /** The most the window's commands may do; none: read, state and writeProject. */
    capabilities?: Capability[];
    state?: S;
    open?(ctx: Ctx<S>): void | Promise<void>;
    view(ctx: Ctx<S>): Node;
    /** The rows of each list given its "count", by the list's path or id. */
    rows?: { [list: string]: (first: number, count: number, ctx: Ctx<S>) => Row[] | Promise<Row[]> };
    /** By path, else by id, else "*"; or one function for every event. */
    on?: Handler<S> | { [node: string]: Handler<S> };
  }
)ts";

// The project's Inspector controls and actions (docs/EXTENDING_EDITOR.md): the same runtime, other exports and ctx.
constexpr const char* kExtensions = R"ts(
  /** What an Inspector control (tools/inspector/<name>.js) has beside a window's ctx. */
  export interface ControlCtx<S = any> extends Ctx<S> {
    /** The component drawn. */
    component: string;
    /** The fields (for a script, its properties) of the primary selected entity. */
    values: { [field: string]: any };
    /** The names of the fields that differ across the selection. */
    mixed: string[];
    /** The ids of the selected entities. */
    ids: string[];
    /** The JSON Schema of the component. */
    schema: { [key: string]: any };
    /** Writes the field of every selected entity, as the Inspector does. Only `on` writes. */
    set(field: string, value: any): void;
    /** The same while a drag goes on; the whole drag, ended by set, is one step of Undo. */
    preview(field: string, value: any): void;
  }
  export interface Control<S = any> {
    /** A component ("Health"), a field ("Health.max"), a script ("scripts/enemy.js") or a property of one. */
    for: string | string[];
    /** What the control stands for; the Inspector draws the other fields under it. None: all of them. */
    fields?: string[];
    /** The most the control's commands may do; none: read, state and writeProject. */
    capabilities?: Capability[];
    state?: S;
    open?(ctx: ControlCtx<S>): void | Promise<void>;
    view(ctx: ControlCtx<S>): Node;
    rows?: { [list: string]: (first: number, count: number, ctx: ControlCtx<S>) => Row[] | Promise<Row[]> };
    on?: ((event: Event, ctx: ControlCtx<S>) => void | Promise<void>)
      | { [node: string]: (event: Event, ctx: ControlCtx<S>) => void | Promise<void> };
  }
  /** When an action is offered: every part given must hold. */
  export interface ActionWhen {
    /** Every selected entity has all of these components. */
    all?: string[];
    /** Every selected entity has one at least of these. */
    any?: string[];
    /** Every selected entity runs this script ("scripts/enemy.js"). */
    script?: string;
    /** Every selected file is one of these kinds ("texture", "mesh", "table", "scene", ...). */
    fileKinds?: string[];
    /** Every selected file matches this glob. */
    path?: string;
    /** This many are selected. */
    count?: number | { min?: number; max?: number };
    /** The game is running, or is not. */
    playing?: boolean;
  }
  /** What run(ctx) of an action gets: it draws nothing. */
  export interface ActionCtx<S = any> {
    state: S;
    /** The selected entities' ids and the selected files' paths. */
    selection: { ids: string[]; paths: string[] };
    call(command: string, args?: { [key: string]: any }): any;
    /** Runs `on[id]` with `event.value` after this function ends: a job done in parts. */
    post(id: string, value?: any): void;
  }
  export interface Action<S = any> {
    /** What the menus say; none: the file's name. */
    title?: Text;
    where?: Array<"hierarchy" | "files" | "scene" | "search">;
    when?: ActionWhen;
    /** The most the action's commands may do; none: read, state and writeProject. */
    capabilities?: Capability[];
    state?: S;
    open?(ctx: ActionCtx<S>): void | Promise<void>;
    run(ctx: ActionCtx<S>): void | Promise<void>;
    on?: ((event: Event, ctx: ActionCtx<S>) => void | Promise<void>)
      | { [id: string]: (event: Event, ctx: ActionCtx<S>) => void | Promise<void> };
  }
}
)ts";

std::string js_string(std::string_view s) {
    return Json(std::string(s)).dump(-1, ' ', false, Json::error_handler_t::replace);
}

std::string pascal(std::string_view kind) {
    std::string out(kind);
    if (!out.empty() && out[0] >= 'a' && out[0] <= 'z') out[0] = char(out[0] - 'a' + 'A');
    return out;
}

// A text inside a doc comment.
std::string comment(std::string_view doc) {
    std::string out(doc);
    for (std::size_t at = out.find("*/"); at != std::string::npos; at = out.find("*/")) out.replace(at, 2, "* /");
    return out;
}

std::string union_of(const std::vector<std::string>& values) {
    std::string out;
    for (const std::string& v : values) {
        if (!out.empty()) out += " | ";
        out += js_string(v);
    }
    return out.empty() ? "string" : out;
}

std::string type_of(const Json& prop) {
    const std::string type = prop.value("type", std::string());
    if (type == "bool") return "boolean";
    if (type == "number" || type == "integer") return "number";
    if (type == "string" || type == "shortcut") return "string";
    if (type == "text") return "Text";
    if (type == "enum") return union_of(prop.value("choices", std::vector<std::string>{}));
    if (type == "space") return "Space";
    if (type == "choices") return "Array<string | Choice>";
    if (type == "options") return "Array<string | Option>";
    if (type == "rows") return "Array<string | ListRow>";
    if (type == "tabs") return "Array<string | Tab>";
    if (type == "icon") return "IconName";
    if (type == "menuItems") return "MenuItem[]";
    if (type == "numbers") return "Array<number | null>";
    if (type == "color") return "Color";
    if (type == "gradient") return "Array<[number, Color]> | { [key: string]: any }";
    if (type == "series") return "Series[]";
    return "any";
}

void write_prop(std::string& out, const Json& prop) {
    std::string doc = comment(prop.value("doc", std::string()));
    if (const auto it = prop.find("default"); it != prop.end()) doc += " Default " + comment(it->dump()) + ".";
    out += "    /** " + doc + " */\n";
    out += "    " + prop.value("name", std::string()) + "?: " + type_of(prop) + ";\n";
}

}  // namespace

toolui::KindSpec inspector_field_kind() {
    toolui::KindSpec field;
    field.name = "field";
    field.doc = "In an Inspector control only: the Inspector's own editor of one field (or script property), \"id\" is "
                "its name.";
    return field;
}

std::string window_typings(const toolui::KindTable& table) {
    toolui::KindTable kinds = table;
    if (!kinds.find("field")) kinds.add(inspector_field_kind());
    const Json described = kinds.describe();
    std::vector<std::string> common;
    for (const toolui::PropSpec& p : toolui::KindTable::common_props()) common.emplace_back(p.name);

    std::string out = kHead;
    out += "  export type Capability = " + union_of(capability_names()) + ";\n";
    out += "  export type IconName = " + union_of(toolui::icon_names()) + ";\n";

    // The properties every kind has, once; a kind with its own version of one leaves it out of these.
    toolui::KindTable bare;
    bare.add({});
    out += "  export interface CommonProps {\n";
    const Json everyKind = bare.describe();
    for (const Json& prop : everyKind[0]["props"]) write_prop(out, prop);
    out += "  }\n";

    std::string nodes;
    for (const Json& kind : described) {
        const std::string name = kind.value("kind", std::string());
        const std::string type = pascal(name);
        std::vector<const Json*> own;
        std::string redefined;
        const toolui::KindSpec* spec = kinds.find(name);
        for (const Json& prop : kind["props"]) {
            const std::string propName = prop.value("name", std::string());
            bool mine = false;
            for (const toolui::PropSpec& p : spec->props) mine = mine || p.name == propName;
            if (!mine) continue;
            own.push_back(&prop);
            for (const std::string& c : common)
                if (c == propName) redefined += (redefined.empty() ? "" : " | ") + js_string(c);
        }
        const std::string base = redefined.empty() ? "CommonProps" : "Omit<CommonProps, " + redefined + ">";
        out += "  export interface " + type + "Props extends " + base + " {\n";
        for (const Json* prop : own) write_prop(out, *prop);
        out += "  }\n";
        out += "  /** " + comment(kind.value("doc", std::string())) + " */\n";
        out += "  export interface " + type + "Node {\n";
        out += "    kind: " + js_string(name) + ";\n";
        out += "    /** Unique among its siblings: with its parents', what events and agents call it by. */\n";
        out += "    id: string;\n";
        out += "    name?: Text;\n";
        out += "    props?: " + type + "Props;\n";
        if (kind.value("container", false)) out += "    children?: Node[];\n";
        out += "  }\n";
        nodes += "\n    | " + type + "Node";
    }
    out += "  export type Node =" + nodes + ";\n";
    out += kWindow;
    out += kExtensions;
    return out;
}

}  // namespace fa
