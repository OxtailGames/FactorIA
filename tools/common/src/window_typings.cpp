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

// The project's Inspector controls, actions, scene files and file editors (docs/EXTENDING_EDITOR.md): the same runtime,
// other exports and ctx.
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
)ts";

constexpr const char* kSceneTypes = R"ts(
  /** [x, y] or [x, y, z]. */
  export type Point = number[];
  export interface ShapeBase {
    /** The entity whose space the numbers are in; without it, the primary one. */
    of?: string;
    /** "world" reads them as world coordinates. */
    space?: "local" | "world";
    /** A colour of the theme ("text", "ok", "danger"), "#rrggbb", "#rrggbbaa" or [r, g, b, a] from 0 to 1. */
    color?: string | number[];
    /** 1 to 8. */
    width?: number;
  }
  /** What draw(ctx) of a scene file returns a list of. Angles are in degrees. */
  export type Shape = ShapeBase &
    (
      | { kind: "line"; from: Point; to: Point }
      | { kind: "polyline"; points: Point[]; closed?: boolean }
      | { kind: "circle" | "disc"; at: Point; radius: number; normal?: Point }
      | { kind: "arc"; at: Point; radius: number; from: number; to: number; normal?: Point }
      | { kind: "rect"; at: Point; size: number[]; normal?: Point; fill?: string | number[] }
      | { kind: "box"; at: Point; size: Point }
      | { kind: "sphere"; at: Point; radius: number }
      | { kind: "cone"; at: Point; direction: Point; angle: number; length: number }
      | { kind: "text"; at: Point; text: string }
      | { kind: "icon"; at: Point; icon: IconName; size?: number }
      | {
          kind: "handle"; id: string; at: Point;
          axis?: "x" | "y" | "z" | Point; plane?: "xy" | "xz" | "yz" | Point; screen?: boolean;
          shape?: "dot" | "square" | "diamond" | "arrow";
          /** The handler of `on` that gets its drags; "move" without it. */
          on?: string;
          /** The point lands on the meshes under the pointer, in a 3D view. */
          surface?: boolean;
        }
    );
  export interface SceneEntity {
    id: string;
    name: string;
    selected: boolean;
    component: string;
    position: number[];
    values: { [field: string]: any };
  }
  /** What a handler of a handle gets. */
  export interface Drag {
    on: string;
    id: string;
    of: string | null;
    point: number[];
    local: number[];
    delta: number[];
    start: number[];
    done: boolean;
  }
  /** One dab of a brush's stroke. */
  export interface Dab {
    point: number[];
    normal: number[];
    entity: string | null;
    pressure: number;
    buttons: string[];
    modifiers: { shift: boolean; ctrl: boolean; alt: boolean };
    /** On "tiles": [column, row]. */
    cell?: [number, number];
  }
  export interface BrushSettings { radius: number; strength: number; falloff: number; spacing: number }
  /** What a scene file (tools/scene/<name>.js) has beside a window's ctx. */
  export interface SceneCtx<S = any> extends Ctx<S> {
    /** Up to 200 entities the file is for, the primary one first. */
    entities: SceneEntity[];
    component: string;
    values: { [field: string]: any };
    mixed: string[];
    ids: string[];
    schema: { [key: string]: any };
    /** The view is 2D. */
    flat: boolean;
    /** The game is running or paused. */
    playing: boolean;
    /** The brush as it is now; null for a file without one. */
    brush: BrushSettings | null;
    /** In on.stroke only. */
    stroke?: { id: number; first: boolean; last: boolean };
    /** Writes the field of every selected entity the file is for, or of the one `of` names. Only `on` writes. */
    set(field: string, value: any, of?: { id?: string; component?: string }): void;
  }
  export interface SceneFile<S = any> {
    /** What the menu and the brush's button say; none: the file's name. */
    title?: Text;
    /** A component, a script or a list of them: the file is at work while something it is for is selected. */
    for?: string | string[];
    /** It also draws for the entities that are not selected. */
    always?: boolean;
    brush?: {
      radius?: number; strength?: number; falloff?: number; spacing?: number;
      on?: "surface" | "plane" | "tiles" | Array<"surface" | "plane" | "tiles">;
    };
    capabilities?: Capability[];
    state?: S;
    open?(ctx: SceneCtx<S>): void | Promise<void>;
    draw?(ctx: SceneCtx<S>): Shape[];
    on?: {
      stroke?(ctx: SceneCtx<S>, dabs: Dab[]): void | Promise<void>;
      [handle: string]: ((drag: any, ctx: any) => void | Promise<void>) | undefined;
    };
  }
)ts";

constexpr const char* kEditorTypes = R"ts(
  export interface FileKind {
    /** One to four, such as ".recipe.json". */
    endings: string[];
    /** What one of its files is called. */
    name: string;
    /** Four letters at most. */
    badge?: string;
    icon?: IconName;
  }
  export interface EditOp { op: "add" | "replace" | "remove"; path: string; value?: any }
  /** What a file editor (tools/editors/<name>.js) has beside a window's ctx. */
  export interface EditorCtx<S = any, D = any> extends Ctx<S> {
    /** The file as parsed (the whole text with format "text"), read only. */
    readonly doc: D;
    file: { path: string; name: string; readOnly: boolean };
    /** The places that do not fit the schema. */
    errors: Array<{ pointer: string; message: string; hint: string }>;
    /** Sets what is at a JSON Pointer ("-" is the end of a list); without a value, removes it. Only `on` changes it. */
    edit(path: string, value?: any, options?: { gesture?: string }): void;
    edit(ops: EditOp[], options?: { gesture?: string }): void;
    replace(value: D, options?: { gesture?: string }): void;
  }
  export interface FileEditor<S = any, D = any> {
    title?: Text;
    kind: FileKind;
    /** What a new file holds; none: no New. */
    new?: D;
    format?: "json" | "text";
    /** A JSON Schema of the project, from its folder. */
    schema?: string;
    /** None: read and state. Saving the file needs none. */
    capabilities?: Capability[];
    state?: S;
    open?(ctx: EditorCtx<S, D>): void | Promise<void>;
    /** Without it, the document is a tree of fields. */
    view?(ctx: EditorCtx<S, D>): Node;
    rows?: { [list: string]: (first: number, count: number, ctx: EditorCtx<S, D>) => Row[] | Promise<Row[]> };
    on?: ((event: Event, ctx: EditorCtx<S, D>) => void | Promise<void>)
      | { [node: string]: (event: Event, ctx: EditorCtx<S, D>) => void | Promise<void> };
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
    out += kSceneTypes;
    out += kEditorTypes;
    return out;
}

}  // namespace fa
