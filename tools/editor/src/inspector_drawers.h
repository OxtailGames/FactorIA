#pragma once
// The drawers of the Inspector: how each value of the selection is shown and edited with the engine's own toolkit.
// A drawer declares the widgets of one value and says what the user did; it never writes to the world. What it needs
// from the editor comes through InspectorHost, so a panel built on these runs in a test with no editor and no window.
#include <cstdint>
#include <functional>
#include <map>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "inspector_model.h"
#include "project_browser_model.h"

namespace fa::editor {

// ui.state<T>() of the node `id`, made anew when it was kept for another object (Ui::edit_target()): text not applied,
// the error of it or an open list never pass to the next entity.
template <class T>
T& target_state(toolui::Ui& ui, std::string_view id) {
    struct Held {
        std::string target;
        T value{};
    };
    Held& held = ui.state<Held>(id);
    if (held.target != ui.edit_target()) {
        held.target = ui.edit_target();
        held.value = T{};
    }
    return held.value;
}

// What the user did to one value in this build.
struct InspectorChange {
    std::optional<Json> value;  // the field's new value (of material params: {"name": value, or null to reset})
    std::uint32_t parts = 0;    // of a vector: bit i = number i was given a value. 0: the whole value
    bool done = false;          // the gesture is over: what comes next is another undo step
    // `value` is this element of the array alone: the rest of it is not read or written.
    std::optional<std::size_t> element{};
};

// What the drawers ask the editor.
class InspectorHost {
public:
    virtual ~InspectorHost() = default;
    // The editor's eyedropper for the colours; none: they have no button for it.
    virtual toolui::ColorAt dropper() { return {}; }
    // The files a field of this asset type can take, as choices with "(none)" first, and a number that moves when they
    // do. Asked at every build of a file field, so that the host keeps its list of files fresh; `looked`: somebody is at
    // the list (open, pointed at, or a key or a tool has something for it). Without that nothing is listed and the span
    // may be empty.
    virtual std::span<const toolui::DropOption> asset_options(const std::string& type, bool looked,
                                                              std::uint64_t& revision) = 0;
    // Every entity as a choice (key = id). `revision` moves when the list does. Asked only while a picker is open.
    virtual std::span<const toolui::DropOption> entities(std::uint64_t& revision) = 0;
    virtual std::string entity_label(const std::string& id) = 0;
    virtual void show_entity(const std::string&) {}
    virtual void show_asset(const std::string&) {}
    // What to say under an asset field about this value (a procedural mesh), "": nothing.
    virtual std::string asset_note(const std::string&, const std::string&) { return {}; }
    // The whole of a value the model only counts (a long array or a big object) of the primary entity.
    virtual Json full_value(const std::string& component, const std::string& field) = 0;
    // A part of a long array of the primary: what a list shows of it.
    virtual FieldRange range(const std::string& component, const std::string& field, std::size_t from,
                             std::size_t count) = 0;
    // What material.info answers for a material file.
    virtual Result<Json> material_info(const std::string& path) = 0;
    // The user edited a value: write it to the selection.
    virtual void edit(const std::string& component, const std::string& field, const InspectorChange& change) = 0;
    // A widget a tool may look for by `name` ("insp:Shape2D.thickness") is the node `nodeId`.
    virtual void named(const std::string& /*name*/, std::string_view /*nodeId*/, bool /*enabled*/) {}
};

// One value to draw. The widgets go inside the node that is open: the row of the field.
struct InspectorField {
    toolui::Ui& ui;
    InspectorHost& host;
    std::string path;  // "Shape2D.thickness", "Shape2D.points"
    const TypeInfo& type;
    const FieldInfo& field;
    const Json& value;    // the primary's; a long array is {"$elements": n}, a big object {"$keys": n}
    const FieldMix& mix;  // across the selection
    bool enabled = true;
    std::string reason;  // why not
    std::string tip;
    std::uint64_t readAt = 0;  // moves when `value` was read again
    // Of the same component, by field name; null: none.
    std::function<const Json*(std::string_view)> sibling{};
    // Of a map: only the keys it accepts have a row, and "add" is there when it accepts "" (the others are drawn by a
    // control of the project, project_controls.cpp). Null: all.
    std::function<bool(std::string_view)> keyShown{};
};

using InspectorDrawer = std::function<InspectorChange(InspectorField&)>;

// A component drawn or extended by hand.
struct InspectorComponent {
    toolui::Ui& ui;
    InspectorHost& host;
    const TypeInfo& type;
    const std::vector<InspectorRow>& rows;
    const std::vector<std::string>& ids;  // the selection, primary first
    bool enabled = true;
};

struct InspectorComponentDrawer {
    std::function<void(InspectorComponent&)> body;   // in place of the rows of the fields
    std::function<void(InspectorComponent&)> extra;  // under them
};

// What a section of a tool is asked about and drawn with.
struct InspectorSelection {
    const std::vector<std::string>& ids;  // primary first; empty: nothing is selected
    bool playing = false;
};

// A block of the panel that is not a component: a tool that works on the selection adds one.
struct InspectorSection {
    std::string id;                                          // unique: add_section() of the same id replaces it
    int order = 0;                                           // below 0: above the components; else under them
    std::function<bool(const InspectorSelection&)> applies;  // null: always
    std::function<void(toolui::Ui&, InspectorHost&, const InspectorSelection&)> draw;
};

// What draws what. A field's drawer is the most specific one that was added, by these names, in this order:
// "Component.field", "layers" (bit masks), "asset:<type>", "kind:<kind>" (field_kind_name). A field with none added is
// drawn from its reflection. A script's property is "script:<script file>:<property>".
class InspectorDrawers {
public:
    void add(std::string what, InspectorDrawer drawer);  // replaces the one of the same name
    bool remove(const std::string& what);
    const InspectorDrawer* find(const TypeInfo& type, const FieldInfo& field) const;  // null: the default one
    const InspectorDrawer* find_script(const std::string& script, const std::string& property) const;

    void add_component(std::string component, InspectorComponentDrawer drawer);
    bool remove_component(const std::string& component);
    const InspectorComponentDrawer* component(const std::string& component) const;

    void add_section(InspectorSection section);
    bool remove_section(const std::string& id);
    const std::vector<InspectorSection>& sections() const { return sections_; }  // by order, then as added

private:
    std::map<std::string, InspectorDrawer, std::less<>> fields_;
    std::map<std::string, InspectorComponentDrawer, std::less<>> components_;
    std::vector<InspectorSection> sections_;
};

// The drawers the panel has from the start: gradients, curves, material params and the properties of a script (which
// looks up "script:..." in `drawers`, so `drawers` must outlive what it holds).
void add_builtin_drawers(InspectorDrawers& drawers);

// Draws a field with its drawer. A drawer that fails leaves the plain value (the JSON of it) and a line saying why.
InspectorChange draw_inspector_field(const InspectorDrawers& drawers, InspectorField& field);
// The same for a drawer chosen by the caller (null: the default one).
InspectorChange draw_inspector_field(const InspectorDrawer* drawer, InspectorField& field);
// The drawer made from reflection: what an added one can call and then add to.
InspectorChange draw_default_field(InspectorField& field);
// A number as the panel writes it: a whole one inside 32 bits, any other with four decimals.
Json inspector_number(double v, bool whole);
// The first choice of a file field's list: no file.
toolui::DropOption inspector_no_file_option(const std::string& type);
// What that choice has as its key (no file has this name).
inline constexpr std::string_view kInspectorNoFile = "(none)";
// The choices of an entity field: every entity, by name and id. Made again when an entity is created or destroyed, and
// after an edit (looked for at most once a second) only if a name or an id changed: a list of 100,000 stays as it is
// while things move.
class EntityChoices {
public:
    // `revision` moves when the list does. The span stands until the next call.
    std::span<const toolui::DropOption> read(World& world, double now, std::uint64_t& revision);

private:
    std::vector<toolui::DropOption> options_;
    std::vector<std::string> names_;  // the name each choice was made of
    std::uint64_t revision_ = 0, list_ = 0, generation_ = 0, edits_ = 0;
    double lookedAt_ = -1e9;
    bool made_ = false;
};

// The choices of the file fields: for each type of asset, made from the list of the project's files when somebody first
// looks at them, and again when that list has changed.
class AssetChoices {
public:
    // "(none)", then the files of the project this type takes (palettes: the built-in ones first), and in `revision`
    // the number of the list they were made of. The span stands until a list of this type is made again. A list that is
    // due is asked for (`browser.wanted`): the walk of the disk then runs with the Files panel hidden too. With `looked`
    // false nobody is at the list: nothing is made and the span is empty.
    std::span<const toolui::DropOption> read(const std::string& type, ProjectBrowser& browser, bool looked,
                                             std::uint64_t& revision);
    std::uint64_t made() const { return made_; }  // choices made so far: what the lists have cost

private:
    struct Of {
        std::uint64_t listing = ~std::uint64_t{0};
        std::vector<toolui::DropOption> options;
    };
    std::map<std::string, Of> types_;
    std::uint64_t made_ = 0;
};

// The value as JSON in a box, applied when the keyboard leaves it. What every field can always be edited with.
InspectorChange draw_json_field(InspectorField& field);

// The parts of draw_default_field() (inspector_complex.cpp).
InspectorChange draw_array_field(InspectorField& field);
// `of`: the drawer of one property, null: by the type of its value.
InspectorChange draw_map_field(InspectorField& field,
                               const std::function<const InspectorDrawer*(const std::string&)>& of = {});
InspectorChange draw_curve_field(InspectorField& field);
InspectorChange draw_material_params_field(InspectorField& field);

}  // namespace fa::editor
