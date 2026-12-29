#pragma once
// The Inspector as it is declared on the engine's own toolkit: the header of the entity, one section per component with
// the fields of its reflection, the search of components to add and the sections tools add. It reads an InspectorModel
// and asks its host for everything else, so that it runs in a test with no editor and no window.
#include <cstdint>
#include <functional>
#include <set>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "inspector_drawers.h"

namespace fa::editor {

// What the panel asks the editor, besides what the drawers do.
class InspectorViewHost : public InspectorHost {
public:
    virtual void add_component(const std::string& type) = 0;
    // "remove", "reset", "copy", "paste", "revert" or "apply" (the last two of a prefab instance).
    virtual void component_action(const std::string& type, std::string_view action) = 0;
    virtual bool can_paste(const std::string& /*type*/) const { return false; }
    // "revert" or "apply" of one overridden field.
    virtual void field_action(const std::string& /*component*/, const std::string& /*field*/,
                              std::string_view /*action*/) {}
    // The project has a control for this component: the rows are declared through it, `draw` being the default drawer
    // of one (`keys` set: of a map, only the keys it accepts). False: there is none.
    virtual bool project_rows(
        InspectorBlock& /*block*/, std::span<InspectorRow* const> /*rows*/,
        const std::function<void(InspectorRow&, const std::function<bool(std::string_view)>& keys)>& /*draw*/) {
        return false;
    }
    // "plain": the menu offers to show the plain fields; "project": to show the project's control; "": neither.
    virtual std::string control_menu(InspectorBlock& /*block*/) { return {}; }
    // What to say under a component's name (a Transform that is not used), "": nothing.
    virtual std::string component_note(const std::string& /*type*/) { return {}; }
    // The entries of a menu that may be open, for whoever reaches them by name (menus::Item::atName).
    virtual void menu_declared(const std::vector<toolui::menus::Item>& /*items*/) {}
    // True: also name what costs a string each (every entry of the search of components).
    virtual bool wants_names() const { return false; }
    // Why the last edit of this field was refused; null: it was not.
    virtual const std::string* error(const std::string& /*path*/) const { return nullptr; }
};

// What the panel remembers from build to build.
struct InspectorViewState {
    std::string filter;                         // the search of fields
    std::set<std::string, std::less<>> closed;  // components whose section is folded
    // InspectorModel::target() of the last build, and how often it changed: a menu open over one entity has another id
    // over the next.
    std::string target;
    std::uint64_t targets = 0;
    std::set<std::string, std::less<>> asJson;  // paths of the lists and maps of `target` shown as their JSON text
    std::vector<std::string> recent;            // components added, the newest first
    // The field being edited and what the user has in it: what the world says (a running game) does not reach it.
    std::string editPath;
    Json editValue;
    std::uint64_t editRebuilds = 0;
    std::vector<toolui::SearchEntry> addable;  // for the search of components, of `addableAt`
    std::uint64_t addableAt = 0;
    std::uint64_t searchReset = 0;
    std::string bodyId;   // the scroll area of the rows
    float scroll = 0.0f;  // how far it was scrolled when the last build chose which rows to declare whole
    // The rows that build declared light (name, place and value on request), and its number (Ui::builds()).
    struct Light {
        toolui::NodeIndex node = toolui::kNoNode;
        std::uint32_t block = 0, row = 0;  // in InspectorModel::blocks()
        const FieldInfo* field = nullptr;
    };
    std::vector<Light> light;
    // The fields of lists, maps and JSON that have been whole over this target: they stay so.
    std::set<std::string, std::less<>> opened;
    std::uint64_t lightBuild = 0;
    // What a light row reads its value from when somebody asks.
    InspectorModel* model = nullptr;
    const World* world = nullptr;
};

struct InspectorViewContext {
    bool playing = false;   // the game runs
    bool instance = false;  // the primary is part of a prefab instance
    std::string level;      // the scene's name while the level itself is selected (nothing else is); "": it is not
};

// True when the last layout put on screen a row the build had declared light (the window grew, what is above got
// shorter): the caller asks for another build. Between builds.
bool inspector_rows_moved(const toolui::Ui& ui, const InspectorViewState& view);

// `model` is synced to the selection and ticked by the caller.
void declare_inspector(toolui::Ui& ui, InspectorModel& model, const World& world, const InspectorDrawers& drawers,
                       InspectorViewHost& host, InspectorViewState& view, const InspectorViewContext& context);

}  // namespace fa::editor
