// The logic behind the Hierarchy and Inspector panels, with no window: which widget a reflected field gets, the
// arguments of the command an edit calls, the typing of a material's params, asset file lists, the entity tree's filter and
// the copy a Duplicate spawns. GPU-free, so fa_test_editor covers it (inspector_tests.cpp); the panels (hierarchy_panel.cpp,
// inspector_panel.cpp) only draw and call these.
#pragma once

#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"

namespace fa {
class World;
}

namespace fa::editor {

// ---------------------------------------------------------------------------------------------- field -> widget
enum class FieldWidget {
    Checkbox,
    DragInt,
    DragFloat,
    Text,
    Vec2,
    Vec3,
    Vec4,
    Color,
    Rect,
    EntityCombo,
    EnumCombo,
    AssetPicker,
    JsonText,
    LayerMask  // an int that is a bit mask (the `lightLayers` and `lightChannels` fields): one toggle per bit 0..7 plus the number
};

// Runtime-only fields (serialized == false) are not shown: they are the engine's state, not the scene's.
inline bool inspector_shows(const FieldInfo& f) { return f.serialized; }
inline bool field_has_range(const FieldInfo& f) { return f.minValue != f.maxValue; }
// The array kinds (ArrayI32, ArrayF32, ArrayU8) show as a JSON box holding the array on one line, up to this many
// elements; a longer array shows its length only (the box is rebuilt from the JSON every frame).
inline constexpr std::size_t kInspectorArrayEditMax = 512;
inline bool is_array_kind(FieldKind k) {
    return k == FieldKind::ArrayI32 || k == FieldKind::ArrayF32 || k == FieldKind::ArrayU8;
}
// The element count of an array the Inspector does not show: the panel builds its component JSON with
// component_to_json(..., kInspectorArrayEditMax), which writes a longer array as {"$elements": n}; a plain JSON array
// longer than kInspectorArrayEditMax (a field value from elsewhere) counts too. nullopt for a value that is shown.
inline std::optional<std::size_t> inspector_array_length(const Json& v) {
    if (v.is_object() && v.size() == 1 && v.contains("$elements") && v["$elements"].is_number_unsigned())
        return v["$elements"].get<std::size_t>();
    if (v.is_array() && v.size() > kInspectorArrayEditMax) return v.size();
    return std::nullopt;
}
FieldWidget widget_for(const FieldInfo& f);
// A bit-mask field the Inspector draws as layer toggles: an int field named lightLayers (Sprite, Shape2D, Tilemap, Light2D,
// ShadowCaster2D) or lightChannels (Light, MeshRenderer, Terrain3D).
bool is_layer_mask_field(const FieldInfo& f);
// The layers that have a toggle of their own (the rest are edited through the number next to them).
inline constexpr int kLayerMaskToggles = 8;
// `mask` with layer `bit` (0..31) switched on or off; every other bit, the ones without a toggle included, is kept.
std::int32_t layer_mask_with(std::int32_t mask, int bit, bool on);
inline bool layer_mask_has(std::int32_t mask, int bit) {
    return bit >= 0 && bit < 32 && ((std::uint32_t(mask) >> bit) & 1u) != 0;
}
const char* widget_name(FieldWidget w);
// How many numbers a vector-like widget edits (Vec2 2, Vec3 3, Vec4/Color/Rect 4, a scalar 1, the rest 0).
int widget_arity(FieldWidget w);
// The speed of a drag over the field: a ranged field crosses its range in about 200 pixels, an unbounded one moves 1% of its
// current magnitude per pixel (at least 0.01; whole numbers at least 1).
float drag_speed_for(const FieldInfo& f, double current);

// The arguments of `scene.set_component` that set ONE field. `merge` is for materialParams (RFC 7386, see the command).
Json field_edit_args(const std::string& entityId, const std::string& component, const std::string& field,
                     const Json& value, bool merge = false);
// The `scene.set_component` call of the "Physical value..." picker (material.presets) for one entity: `component` is
// MeshRenderer (color, metallic, roughness, ior, transmission) or Light (color, intensity), `current` its JSON, whose color
// alpha is kept. Null when the component has no presets or there is no preset of that name.
Json physical_preset_args(const std::string& entityId, const std::string& component, const std::string& preset,
                          const Json& current);
// Why a material preset would not show as picked, for the MeshRenderers of the selection (their JSON): a custom material,
// `unlit` or a texture. "" when it shows.
std::string physical_preset_note(const std::vector<Json>& renderers);
// The text of a Json field's box, parsed: the error names the line and column and says how to fix it.
Result<Json> parse_json_box(const std::string& text);
// A short message of a failed command's `error` object ("message" and, when there is one, " " + "hint").
std::string command_error_text(const Json& error);

// ---------------------------------------------------------------------------------------------- several entities
// The Inspector with several entities selected (docs/EDITOR.md, "Selecting things"). `perEntity[i]` is the component names of
// the i-th selected entity; entity 0 is the primary.
struct SharedComponents {
    std::vector<std::string> shared;                   // on every entity, in the primary's order
    std::vector<std::pair<std::string, int>> partial;  // on some but not all: the name and how many entities have it
};
SharedComponents shared_components(const std::vector<std::vector<std::string>>& perEntity);
// How one field reads across the selected entities: `values[0]` is the primary's. A number array (a vector, a colour) is
// compared per number, so `parts[i]` says whether number i differs; `mixed` is true when anything differs.
struct FieldMix {
    bool mixed = false;
    std::vector<bool> parts;  // only for number arrays: one per number of the primary's value
};
FieldMix field_mix(const std::vector<Json>& values);
// What to write to one entity when the user edited a field that showed `shown` (the primary's value) and now holds `edited`.
// A number array is merged per number: only the numbers the user changed (edited[i] != shown[i]) replace the entity's own, so
// editing x of a position leaves the y and z that differ between the entities alone. Anything else is `edited` as it is.
// `forced[i]` (may be shorter or empty) also replaces number i when the user committed it as exactly the value that was shown.
Json multi_edit_value(const Json& entityCurrent, const Json& shown, const Json& edited,
                      const std::vector<bool>& forced = {});
// The `edited` value a layer-mask widget hands to multi_edit_value for one click: {"$layerBit": bit, "on": bool}. The result is
// each entity's own mask with only that bit set or cleared.
inline constexpr const char* kLayerBitKey = "$layerBit";
// "3 entities".
std::string multi_selection_title(size_t count);

// ---------------------------------------------------------------------------------------------- asset fields
// Whether a project-relative file is of an asset type of FieldInfo::assetType ("texture", "mesh", "audio", "font", "script",
// "scene", "prefab", "material", "vfx", "any").
bool asset_file_matches(std::string_view assetType, std::string_view relPath);
// Folders the project listings never enter: hidden ones (.factoria, .git), build, node_modules, dist, export.
bool skip_project_dir(std::string_view name);
// The project's files of that type, sorted, with forward slashes (the build and hidden folders are skipped).
std::vector<std::string> list_asset_files(const std::string& projectDir, std::string_view assetType,
                                          std::size_t limit = 2000);
// What the asset picker of a field offers: `list_asset_files`, and for a "palette" field the built-in palette names first (they are
// not files; a name is a valid value). An empty palette field means the default palette, `kEmptyPaletteIs` (the renderer's own default).
std::vector<std::string> list_asset_choices(const std::string& projectDir, std::string_view assetType,
                                            std::size_t limit = 2000);
inline constexpr const char* kEmptyPaletteIs = "handheld4";

// ---------------------------------------------------------------------------------------------- material params
// The material fields of any component: `material` + `materialParams` (MeshRenderer, Sprite, Shape2D, Tilemap, Text,
// ParticleEmitter, every UI widget) and `skyMaterial` + `skyMaterialParams` (SceneSettings). The material field that
// goes with a params field ("" when `field` is not a params field), and whether a field is a material path.
std::string material_field_of_params(std::string_view paramsField);
bool is_material_field(std::string_view field);
// The name of one control of a params block ("matparam" for the value, "matreset" for its Reset button) of `param` on
// `component`: the coalescing key of its edits, its error slot and its autotest widget ("insp:" + this) all start with
// the component, so two components of one entity that both have material params (Sprite and Text) never share them.
std::string material_param_key(std::string_view component, std::string_view kind, std::string_view param);
// One entry of material.info's `params`.
struct MaterialParamSpec {
    std::string name;
    std::string type;  // float, vec2, vec3, vec4, color
    Json defaultValue;
    std::optional<double> min, max;
    std::string doc;
};
// The numbers a param type holds: float 1, vec2 2, vec3 3, vec4 and color 4; 0 for a type the inspector cannot edit.
int material_param_arity(std::string_view type);
// The params of a `material.info` result (an error when the JSON is not that).
Result<std::vector<MaterialParamSpec>> material_params_from_info(const Json& info);
// The value to show: the entity's override in MeshRenderer.materialParams, else the material's default.
Json material_param_value(const MaterialParamSpec& p, const Json& overrides);
bool material_param_overridden(const MaterialParamSpec& p, const Json& overrides);
// scene.set_component arguments that set / reset (null = back to the default) one param, with merge: true.
Json material_param_edit_args(const std::string& entityId, const MaterialParamSpec& p, const Json& value,
                              const std::string& component = "MeshRenderer",
                              const std::string& paramsField = "materialParams");
Json material_param_reset_args(const std::string& entityId, const MaterialParamSpec& p,
                               const std::string& component = "MeshRenderer",
                               const std::string& paramsField = "materialParams");
// The build error of `materialPath` in Renderer::asset_report() ("" when it builds or is not loaded yet).
std::string material_build_error(const Json& assetReport, const std::string& materialPath);

// ---------------------------------------------------------------------------------------------- entity tree
// The tree's search box: every word of `filter` must be in the name or the id (case-insensitive). Empty filter matches.
bool tree_matches(std::string_view filter, std::string_view name, std::string_view id);
// "Name  (id)", or just the id when the entity has no name.
std::string tree_label(std::string_view name, std::string_view id);

// ---------------------------------------------------------------------------------------------- prefab overrides
// Questions about the `overrides` array of a `prefab.overrides` result (what the Inspector marks). The where-it-stands entry
// of the instance root (`placement`) is not an override: it is never marked.
// The entry of a field of `component` on `entity` that differs from the prefab (a pointer "/name" or deeper, e.g.
// "/position/0", counts for the field "position"), or null.
const Json* prefab_field_override(const Json& overrides, std::string_view entity, std::string_view component,
                                  std::string_view field);
// True when `component` of `entity` is one the prefab does not have.
bool prefab_component_added(const Json& overrides, std::string_view entity, std::string_view component);
// The components of `entity` the prefab has and the instance lost, in the order prefab.overrides lists them (they are not
// drawn: the entity does not have them, so the header names them and Revert puts them back).
std::vector<std::string> prefab_removed_components(const Json& overrides, std::string_view entity);
// How many entries concern `component` of `entity` (the added component itself or its fields).
int prefab_component_override_count(const Json& overrides, std::string_view entity, std::string_view component);
// How many entries are real overrides: the placement entry is left out.
int prefab_override_count(const Json& overrides);
// The arguments of prefab.revert / prefab.apply; `component` and `field` ("name" or "/name") may be empty.
Json prefab_edit_args(const std::string& entityId, const std::string& component, const std::string& field);

// ---------------------------------------------------------------------------------------------- the rows
// What the Inspector shows, with no UI: the selection, one block per component it shares, one row per field. The structure is
// made again when the selection or a set of components changes; after that a row is read again only when something was edited
// (or ten times a second while the game runs), and only when it is asked for: the panel asks for the rows on screen.
struct InspectorRow {
    const FieldInfo* field = nullptr;
    std::string path;          // "Shape2D.thickness": the key of its widget, of its error and of its autotest name
    std::string tip;           // the doc and the range
    std::string readOnly;      // why it cannot be edited here, "": it can
    Json fallback;             // the value of a new component; null for entity references and arrays
    Json value;                // the primary's; a long array is {"$elements": n}, a big object {"$keys": n}
    FieldMix mix;              // across the selected entities
    bool overridden = false;   // differs from the prefab
    std::string prefabValue;   // what the prefab has, as JSON
    std::uint64_t readAt = 0;  // InspectorModel::epoch() when `value` was read
    // `mix` against the other selected entities: the mix epoch it was worked out in (0: never), and the comparison under
    // way, which takes several builds for a long selection (`comparing`: the round it belongs to).
    std::uint64_t mixAt = 0, comparing = 0;
    std::size_t compared = 0;
    FieldMix found;
};

struct InspectorBlock {
    const TypeInfo* type = nullptr;
    bool removable = true;
    bool added = false;  // the prefab of the instance does not have it
    int overrides = 0;   // of its fields, or 1 when added
    std::vector<InspectorRow> rows;
};

// What the header of the Inspector shows of the selection.
struct InspectorHeader {
    std::string id, name, parent;  // of the primary
    std::vector<std::string> tags;
    bool active = true;
    bool mixedName = false, mixedActive = false, mixedTags = false;
    std::uint64_t readAt = 0, mixAt = 0;
};

// How many entities one build compares to find where a selection differs: the rest of a long one waits for the next.
inline constexpr std::size_t kInspectorMixSlice = 10000;

// JSON values with more entries than this are summarised in InspectorRow::value: their editors read the component.
inline constexpr std::size_t kInspectorValueElements = 64;

// The value of one field as the Inspector reads it (InspectorRow::value).
Json inspector_field_value(const World& world, Entity e, const TypeInfo& type, const FieldInfo& f);

class InspectorModel {
public:
    // The selected entities by id, the primary first; `generation` moves when the world is another one (another scene).
    // True when the blocks were made again. Costs nothing while the world's counters stand still.
    bool sync(const World& world, std::span<const std::string> ids, std::uint64_t generation);
    // While the game runs (`live`) the values are read again every tenth of a second.
    void tick(double now, bool live);
    void stale() {
        ++epoch_;
        changed();
    }
    void clear();
    // The `overrides` of prefab.overrides, or null outside an instance: marks the rows and the blocks.
    void set_overrides(Json overrides);

    const std::vector<std::string>& ids() const { return ids_; }
    const std::vector<Entity>& entities() const { return entities_; }
    // What the values shown are of (the scene's generation and the entities): the panel gives it to the toolkit
    // (Ui::edit_target), so that what is under way in a widget never reaches another object. "": nothing is shown.
    const std::string& target() const { return target_; }
    std::vector<InspectorBlock>& blocks() { return blocks_; }
    // Components only some of the selected entities have, with how many of them.
    const std::vector<std::pair<const TypeInfo*, int>>& partial() const { return partial_; }
    const InspectorHeader& header(const World& world);
    // The row, read now if it is out of date. Where the selected entities differ is worked out once per change, up to
    // kInspectorMixSlice entities a build: until the first answer the row counts as differing. The comparisons go in
    // rounds: the one in hand ends before the changes made during it start the next one, so changes that come faster than
    // a round takes (a game that runs) do not keep the last rows from ever being compared.
    const InspectorRow& read(const World& world, const InspectorBlock& block, InspectorRow& row);
    bool fresh(const InspectorRow& row) const {
        return row.readAt == epoch_ && (entities_.size() < 2 || row.mixAt == mixEpoch_);
    }
    void begin_build() {
        slice_ = kInspectorMixSlice;
        if (!unfinished_) round_ = mixEpoch_;
        unfinished_ = pending_ = false;
    }
    bool pending() const { return pending_; }  // a row asked for is still being compared
    // While a gesture of the panel writes, what it changes does not make the comparisons start again: they do once, when
    // it lets go.
    void hold_mixes(bool hold);
    // The gesture wrote `parts` (0: all) of a field to every selected entity: they no longer differ there.
    void written(std::string_view component, std::string_view field, std::uint32_t parts);

    std::uint64_t epoch() const { return epoch_; }
    std::uint64_t rebuilds() const { return rebuilds_; }
    std::uint64_t reads() const { return reads_; }  // of values from the world, one per field and entity

private:
    void rebuild(const World& world);
    void compare(const World& world, const TypeInfo& type, InspectorRow& row);
    void changed() {
        if (held_)
            changedWhileHeld_ = true;
        else
            ++mixEpoch_;
    }
    void mark(InspectorBlock& block) const;

    std::vector<std::string> ids_, asked_;
    std::string target_;
    std::vector<Entity> entities_;
    std::vector<std::vector<const TypeInfo*>> types_;  // of each entity
    std::vector<InspectorBlock> blocks_;
    std::vector<std::pair<const TypeInfo*, int>> partial_;
    InspectorHeader header_;
    Json overrides_;
    std::uint64_t generation_ = 0, revision_ = 0, list_ = 0, seen_ = 0;
    std::uint64_t epoch_ = 1, rebuilds_ = 0, reads_ = 0;
    double tickedAt_ = 0.0;
    std::uint64_t mixEpoch_ = 1, round_ = 1;  // round_: the mix epoch the comparisons under way are for
    std::size_t slice_ = kInspectorMixSlice;
    bool held_ = false, changedWhileHeld_ = false, pending_ = false, unfinished_ = false;
};

}  // namespace fa::editor
