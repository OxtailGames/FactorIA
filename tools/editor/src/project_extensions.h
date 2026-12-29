// What a project's Inspector control (tools/inspector/<name>.js), action (tools/actions/<name>.js) and scene file
// (tools/scene/<name>.js) say about themselves, read without running the file (docs/EXTENDING_EDITOR.md): the editor
// knows what a control draws, when an action is offered and what a scene file is for before any script runs. Nothing here touches the editor or the toolkit.
#pragma once

#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa::editor {

// One thing `for` names: a component ("Health"), a field of one ("Health.max"), a script ("scripts/enemy.js") or a
// property of one ("scripts/enemy.js#patrol").
struct ControlTarget {
    std::string text;              // as it was written
    std::string component, field;  // "" script; "" every field
    std::string script, prop;      // "" component; "" every property
    bool is_script() const { return !script.empty(); }
};

// An action's `when`: every part that is given must hold.
struct ActionWhen {
    std::vector<std::string> all, any;      // components every selected entity has
    std::string script;                     // every selected entity runs it
    std::vector<std::string> fileKinds;     // every selected file is one of them (asset_type_of)
    std::string path;                       // glob every selected file matches
    std::optional<int> countMin, countMax;  // of what is selected
    std::optional<bool> playing;
    bool of_files() const { return !fileKinds.empty() || !path.empty(); }
    bool of_entities() const { return !all.empty() || !any.empty() || !script.empty(); }
};

enum class ExtensionKind { Control, Action, Scene };

// `brush` of a scene file. Radius in world units; spacing between dabs as a part of the radius.
struct SceneBrush {
    float radius = 1.0f, strength = 1.0f, falloff = 1.0f, spacing = 0.25f;
    bool surface = false, plane = false, tiles = false;  // what its dabs land on
};

struct ExtensionHead {
    // A scene file: drawn also when what it is for is not selected, and its brush.
    bool always = false;
    std::optional<SceneBrush> brush;
    // A control's and a scene file's.
    std::vector<ControlTarget> targets;
    std::optional<std::vector<std::string>> fields;  // nothing: all of the target's
    // An action's and a scene file's.
    Json title;  // a text or {"en", "es"}; null: not said
    std::vector<std::string> where;
    ActionWhen when;
    // Why the editor cannot use the file, saying how to fix it; "": it can.
    std::string problem;
};

// The head of a file of tools/inspector, tools/actions or tools/scene. A script a `for` names is checked by the caller
// (script_exists), which has the project's folder.
ExtensionHead scan_extension_head(const std::string& source, ExtensionKind kind);

// The properties of the `export default {` of a file whose names are in `wanted`, read without running it:
// {name: value}. `computed` gets the names of those written as something else than a literal. False: no such object.
bool scan_literal_properties(const std::string& source, std::span<const std::string_view> wanted, Json& out,
                             std::string& computed);

// What a `for` or `when` names, as the engine writes its mistakes ("... did you mean ...?").
ControlTarget parse_control_target(std::string_view text, std::string& problem);

}  // namespace fa::editor
