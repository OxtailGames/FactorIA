// The ImGui widgets of a reflected field and of a material's params, for the panels that are still ImGui (Scene
// settings, Post-processing, Particles). The Inspector is on the engine's own toolkit (inspector_panel.cpp).
#include <algorithm>
#include <cfloat>
#include <climits>
#include <cmath>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "imgui_internal.h"  // ImGuiItemFlags_MixedValue: a checkbox that shows "several values"

namespace fa::editor {

namespace {

float round4(float v) { return std::round(v * 10000.0f) / 10000.0f; }

Json numbers(const float* v, int n) {
    Json a = Json::array();
    for (int i = 0; i < n; ++i) a.push_back(round4(v[i]));
    return a;
}

void read_floats(const Json& cur, float* v, int n, float fallback = 0.0f) {
    for (int i = 0; i < n; ++i)
        v[i] = cur.is_array() && std::size_t(i) < cur.size() && cur[std::size_t(i)].is_number()
                   ? cur[std::size_t(i)].get<float>()
                   : fallback;
}

void tooltip(const std::string& text) {
    if (text.empty() || !ImGui::BeginItemTooltip()) return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextUnformatted(text.c_str());
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

std::string field_tip(const FieldInfo& f, bool disabled) {
    std::string tip = f.doc;
    if (field_has_range(f)) {
        char buf[96];
        std::snprintf(buf, sizeof buf, "\nRange: %g to %g", double(f.minValue), double(f.maxValue));
        tip += buf;
    }
    if (f.readOnly)
        tip += "\nRead-only.";
    else if (disabled)
        tip += "\nNot editable here.";
    return tip;
}

void error_text(const std::string& message) {
    ImGui::PushStyleColor(ImGuiCol_Text, kStatusFailed);
    ImGui::TextWrapped("%s", message.c_str());
    ImGui::PopStyleColor();
}

}  // namespace

bool Editor::draw_field_widget(const std::string& key, const FieldInfo& f, const Json& cur, bool disabled, Json& out,
                               const FieldMix* mix, std::vector<bool>* forced) {
    const FieldWidget kind = widget_for(f);
    // With several entities selected `cur` is the primary's value and `mix` says where the others differ: the widget shows "—"
    // (U+2014) there. A drag or a pick still starts from the primary's value.
    const bool mixed = mix && mix->mixed;
    const char* const dash = "\xE2\x80\x94";
    const std::string tip = field_tip(f, disabled);
    const std::string track = "insp:" + key;
    const std::string editKey = "insp:" + inspEntity_ + ":" + key;
    bool changed = false;
    ImGui::PushID(key.c_str());
    ImGui::BeginDisabled(disabled);
    ImGui::SetNextItemWidth(-FLT_MIN);

    // The vector widgets are one item: the autotest also needs the centre of each number.
    auto track_parts = [&](int n) {
        const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
        for (int i = 0; i < n; ++i)
            at_track_at(track + "." + std::to_string(i),
                        Vec2{a.x + (b.x - a.x) * (float(i) + 0.5f) / float(n), (a.y + b.y) * 0.5f}, !disabled);
    };
    // One drag is ONE undo step: while the item is held, the edit key stays alive however still the mouse is.
    auto keep_step_alive = [&] {
        if (ImGui::IsItemActive() && lastEditKey_ == editKey) lastEditTime_ = time_;
    };

    switch (kind) {
        case FieldWidget::Checkbox: {
            bool v = cur.is_boolean() && cur.get<bool>();
            if (mixed) ImGui::PushItemFlag(ImGuiItemFlags_MixedValue, true);
            if (ImGui::Checkbox("##v", &v)) {
                out = v;
                changed = true;
            }
            if (mixed) ImGui::PopItemFlag();
            at_track(track, !disabled);
            tooltip(tip);
            break;
        }
        case FieldWidget::DragInt: {
            int v = cur.is_number() ? int(std::lround(cur.get<double>())) : 0;
            const bool ranged = field_has_range(f);
            if (ImGui::DragInt("##v", &v, drag_speed_for(f, v), ranged ? int(f.minValue) : 0,
                               ranged ? int(f.maxValue) : 0, mixed ? dash : "%d")) {
                out = v;
                changed = true;
            }
            at_track(track, !disabled);
            tooltip(tip);
            keep_step_alive();
            break;
        }
        case FieldWidget::DragFloat: {
            float v = cur.is_number() ? cur.get<float>() : 0.0f;
            const bool ranged = field_has_range(f);
            if (ImGui::DragFloat("##v", &v, drag_speed_for(f, v), ranged ? f.minValue : 0.0f,
                                 ranged ? f.maxValue : 0.0f, mixed ? dash : "%.3f")) {
                out = round4(v);
                changed = true;
            }
            at_track(track, !disabled);
            tooltip(tip);
            keep_step_alive();
            break;
        }
        case FieldWidget::Vec2:
        case FieldWidget::Vec3:
        case FieldWidget::Vec4:
        case FieldWidget::Rect: {
            const int n = widget_arity(kind);
            float v[4];
            read_floats(cur, v, n, 0.0f);
            const bool ranged = field_has_range(f);
            const float lo = ranged ? f.minValue : 0.0f, hi = ranged ? f.maxValue : 0.0f;
            const float speed =
                drag_speed_for(f, std::max({std::fabs(v[0]), std::fabs(v[1]), n > 2 ? std::fabs(v[2]) : 0.0f}));
            bool edited = false;
            if (forced) forced->assign(size_t(n), false);
            if (mixed) {
                // One drag box per number, so that only the numbers that differ show "—" (DragFloat3 has one format).
                const float total = ImGui::CalcItemWidth(), gap = ImGui::GetStyle().ItemInnerSpacing.x;
                ImGui::BeginGroup();
                for (int i = 0; i < n; ++i) {
                    ImGui::PushID(i);
                    if (i > 0) ImGui::SameLine(0.0f, gap);
                    ImGui::SetNextItemWidth(std::max(1.0f, (total - gap * float(n - 1)) / float(n)));
                    const bool partMixed = i < int(mix->parts.size()) ? bool(mix->parts[size_t(i)]) : true;
                    const bool partEdited = ImGui::DragFloat("##c", &v[i], speed, lo, hi, partMixed ? dash : "%.3f");
                    edited |= partEdited;
                    if (forced) {
                        // The edit counts for this number even when it equals the primary's (then the other entities'
                        // own values must still be replaced): ImGui reports no change for a typed value that equals the
                        // shown one, so the commit is Enter on the box being typed into, or leaving the box (Tab, a click
                        // outside) after the user changed its text; Esc cancels.
                        const ImGuiID pid = ImGui::GetItemID();
                        const bool inBox = ImGui::TempInputIsActive(pid);
                        const bool enter = ImGui::IsKeyPressed(ImGuiKey_Enter, false) ||
                                           ImGui::IsKeyPressed(ImGuiKey_KeypadEnter, false);
                        const bool left = ImGui::IsItemDeactivated() && !ImGui::IsKeyPressed(ImGuiKey_Escape, false);
                        const bool committed =
                            partEdited || (inspTypingId_ == pid && (enter || (left && inspTypingEdited_)));
                        if (committed) {
                            (*forced)[size_t(i)] = true;
                            edited = true;
                        }
                        if (inBox) {
                            if (inspTypingId_ != pid) inspTypingEdited_ = false;
                            inspTypingId_ = pid;
                            const ImGuiInputTextState* st = ImGui::GetInputTextState(pid);
                            if (st && st->EditedBefore) inspTypingEdited_ = true;
                        } else if (inspTypingId_ == pid) {
                            inspTypingId_ = 0;
                            inspTypingEdited_ = false;
                        }
                    }
                    keep_step_alive();
                    ImGui::PopID();
                }
                ImGui::EndGroup();
            } else if (n == 2)
                edited = ImGui::DragFloat2("##v", v, speed, lo, hi, "%.3f");
            else if (n == 3)
                edited = ImGui::DragFloat3("##v", v, speed, lo, hi, "%.3f");
            else
                edited = ImGui::DragFloat4("##v", v, speed, lo, hi, "%.3f");
            if (edited) {
                out = numbers(v, n);
                changed = true;
            }
            at_track(track, !disabled);
            track_parts(n);
            tooltip(tip);
            if (!mixed) keep_step_alive();
            break;
        }
        case FieldWidget::Color: {
            float v[4];
            Color color{1, 1, 1, 1};
            if (Color read; json_to(cur, read, nullptr)) color = read;  // an object when a channel is over 1
            v[0] = color.r, v[1] = color.g, v[2] = color.b, v[3] = color.a;
            if (mixed) {  // the swatch shows the primary's colour; the dash says the others differ
                ImGui::AlignTextToFramePadding();
                ImGui::TextDisabled("%s", dash);
                ImGui::SameLine();
                ImGui::SetNextItemWidth(-FLT_MIN);
            }
            if (ImGui::ColorEdit4("##v", v, ImGuiColorEditFlags_AlphaBar | ImGuiColorEditFlags_Float)) {
                out = to_json(Color{v[0], v[1], v[2], v[3]});
                changed = true;
            }
            at_track(track, !disabled);
            tooltip(tip);
            keep_step_alive();
            break;
        }
        case FieldWidget::EnumCombo: {
            const std::string name = cur.is_string() ? cur.get<std::string>() : std::string();
            if (ImGui::BeginCombo("##v", mixed ? dash : name.c_str())) {
                for (const std::string& n : f.enumNames)
                    if (ImGui::Selectable(n.c_str(), n == name)) {
                        out = n;
                        changed = true;
                    }
                ImGui::EndCombo();
            }
            at_track(track, !disabled);
            tooltip(tip);
            break;
        }
        case FieldWidget::LayerMask: {
            // A bit mask of layers: one toggle per layer 0..7 (lit = the layer is in the mask) and the number below it, which
            // also reaches layers 8..31 and takes -1 for every layer. A click flips ONE bit and keeps the others.
            const std::int32_t mask =
                cur.is_number()
                    ? std::int32_t(std::clamp<long long>(std::llround(cur.get<double>()), INT32_MIN, INT32_MAX))
                    : 0;
            const ImGuiStyle& style = ImGui::GetStyle();
            const float gap = style.ItemInnerSpacing.x;
            // The value column of a narrow Inspector can be about 100 px wide and a table clips its cells: as many toggles per
            // row as fit (8, 4, 2 or 1, so the rows are even), each at least as wide as two digits.
            const float avail = ImGui::GetContentRegionAvail().x;
            const float minSide = std::max(ImGui::CalcTextSize("00").x + style.FramePadding.x * 2.0f, 18.0f);
            const int fit = std::max(1, int(std::floor((avail + gap) / (minSide + gap))));
            int perRow = kLayerMaskToggles;
            while (perRow > 1 && perRow > fit) perRow /= 2;
            const float side = std::clamp((avail - gap * float(perRow - 1)) / float(perRow), 1.0f, 40.0f);
            for (int bit = 0; bit < kLayerMaskToggles; ++bit) {
                ImGui::PushID(bit);
                if (bit % perRow != 0) ImGui::SameLine(0.0f, gap);
                const bool on = layer_mask_has(mask, bit);
                // With several entities selected the toggles show the primary's mask; a click sets or clears that one bit on
                // every selected entity and keeps the rest of each mask (multi_edit_value).
                if (on) ImGui::PushStyleColor(ImGuiCol_Button, style.Colors[ImGuiCol_ButtonActive]);
                const std::string label = std::to_string(bit) + "##bit";
                if (ImGui::Button(label.c_str(), ImVec2(side, 0.0f))) {
                    // The multi-selection caller (mix is set) merges the bit into each entity's mask itself; any other
                    // caller gets the whole new mask.
                    if (mix)
                        out = Json::object({{kLayerBitKey, bit}, {"on", !on}});
                    else
                        out = layer_mask_with(mask, bit, !on);
                    changed = true;
                }
                if (on) ImGui::PopStyleColor();
                at_track(track + ".bit." + std::to_string(bit), !disabled);
                tooltip("Layer " + std::to_string(bit) + (on ? " (in the mask)" : " (not in the mask)") + ": " + tip);
                ImGui::PopID();
            }
            ImGui::SetNextItemWidth(-FLT_MIN);
            int v = mask;
            if (ImGui::DragInt("##v", &v, 1.0f, 0, 0, mixed ? dash : "%d")) {
                out = v;
                changed = true;
            }
            at_track(track, !disabled);
            tooltip(tip);
            keep_step_alive();
            break;
        }
        case FieldWidget::EntityCombo: {
            World& w = world();
            const std::string name = cur.is_string() ? cur.get<std::string>() : std::string();
            if (ImGui::BeginCombo("##v", mixed ? dash : name.empty() ? "(none)" : name.c_str())) {
                if (ImGui::Selectable("(none)", name.empty())) {
                    out = nullptr;
                    changed = true;
                }
                for (Entity o : w.entities()) {
                    const std::string oid = w.id_of(o);
                    if (ImGui::Selectable((tree_label(w.info(o).name, oid) + "###" + oid).c_str(), oid == name)) {
                        out = oid;
                        changed = true;
                    }
                }
                ImGui::EndCombo();
            }
            at_track(track, !disabled);
            tooltip(tip);
            break;
        }
        case FieldWidget::Text:
        case FieldWidget::AssetPicker: {
            JsonBox& b = inspJson_[key];
            if (!b.dirty) b.text = !mixed && cur.is_string() ? cur.get<std::string>() : std::string();
            const bool asset = kind == FieldWidget::AssetPicker;
            if (asset) ImGui::SetNextItemWidth(-(ImGui::GetFrameHeight() + ImGui::GetStyle().ItemInnerSpacing.x));
            ImGui::InputTextWithHint("##v", mixed ? dash : "", &b.text);
            if (ImGui::IsItemEdited()) b.dirty = true;
            const bool commit = ImGui::IsItemDeactivatedAfterEdit();
            if (ImGui::IsItemDeactivated() && !commit) b.dirty = false;  // Escape: the old value comes back
            at_track(track, !disabled);
            tooltip(tip);
            if (commit) {
                out = b.text;
                b.dirty = false;
                changed = true;
            }
            if (asset && ImGui::BeginDragDropTarget()) {
                // A file from the Project panel: only one of this field's asset type is taken; it is written as picking it does.
                const ImGuiPayload* live = ImGui::GetDragDropPayload();
                if (live && live->IsDataType(kAssetPayload) && live->Data) {
                    const std::string dropped(static_cast<const char*>(live->Data));
                    if (!asset_file_matches(f.assetType, dropped)) {
                        ImGui::SetTooltip("This field takes %s files", f.assetType.c_str());
                    } else if (ImGui::AcceptDragDropPayload(kAssetPayload)) {
                        out = dropped;
                        changed = true;
                        b.dirty = false;
                    }
                }
                ImGui::EndDragDropTarget();
            }
            if (asset) {
                ImGui::SameLine(0, ImGui::GetStyle().ItemInnerSpacing.x);
                if (ImGui::BeginCombo("##pick", "", ImGuiComboFlags_NoPreview)) {
                    auto& cache = assetFiles_[f.assetType];
                    if (cache.first + 2.0 < time_ || cache.second.empty()) {
                        cache.first = time_;
                        cache.second = list_asset_choices(projectDir_, f.assetType);
                    }
                    const bool palette = f.assetType == "palette";
                    if (ImGui::Selectable(
                            palette ? (std::string("(empty: default palette ") + kEmptyPaletteIs + ")").c_str()
                                    : "(none)",
                            b.text.empty())) {
                        out = std::string();
                        changed = true;
                        b.dirty = false;
                    }
                    const std::string now = cur.is_string() ? cur.get<std::string>() : std::string();
                    for (const std::string& file : cache.second)
                        if (ImGui::Selectable(file.c_str(), file == now)) {
                            out = file;
                            changed = true;
                            b.dirty = false;
                        }
                    if (cache.second.empty()) ImGui::TextDisabled("No %s files in the project.", f.assetType.c_str());
                    ImGui::EndCombo();
                }
                at_track(track + ":pick", !disabled);
                tooltip(f.assetType == "palette"
                            ? std::string(
                                  "Pick a built-in palette or one of the project's palette files. Empty is not \"no "
                                  "palette\": it means the default palette, ") +
                                  kEmptyPaletteIs
                            : "Pick one of the project's " + f.assetType + " files");
            }
            if (asset && f.assetType == "mesh" && cur.is_string() && MeshStore::is_id(cur.get<std::string>())) {
                // A procedural mesh (mesh.create): what it is, or why the entity shows the placeholder box.
                if (const MeshStore::Entry* m = world().meshes().find(cur.get<std::string>()))
                    ImGui::TextDisabled(
                        "Procedural mesh: %zu vertices, %zu triangles, %zu submeshes (mesh.save writes it as a .glb)",
                        m->data.vertex_count(), m->data.triangle_count(), m->data.submeshes.size());
                else
                    ImGui::TextColored(ImVec4(1.0f, 0.55f, 0.35f, 1.0f),
                                       "This procedural mesh no longer exists (destroyed, or its scene was unloaded): "
                                       "a placeholder box is drawn.");
            }
            break;
        }
        case FieldWidget::JsonText: {
            const bool numbers = is_array_kind(f.kind);
            if (mixed) {  // a JSON box has no way to show several values: edit these one entity at a time
                ImGui::TextDisabled("%s  (differs: select one entity to edit)", dash);
                at_track(track, false);
                tooltip(tip);
                break;
            }
            const std::optional<std::size_t> longArray = inspector_array_length(cur);
            if (numbers && longArray) {
                // Too long for a text box that is rebuilt every frame: say what it is; scripts and commands edit it.
                ImGui::TextDisabled("%s, %zu elements: too many to edit here (scene.set_component or a script)",
                                    field_kind_name(f.kind), *longArray);
                at_track(track, false);
                tooltip(tip);
                break;
            }
            JsonBox& b = inspJson_[key];
            if (!b.dirty) b.text = numbers ? cur.dump() : cur.dump(2);  // a number array on one line, like a vector
            int lines = 1;
            for (char c : b.text) lines += c == '\n';
            lines = std::clamp(lines, 3, 12);
            const float h = ImGui::GetTextLineHeight() * float(lines) + ImGui::GetStyle().FramePadding.y * 2.0f;
            ImGui::InputTextMultiline("##v", &b.text, ImVec2(-FLT_MIN, h));
            if (ImGui::IsItemEdited()) {
                b.dirty = true;
                auto parsed = parse_json_box(b.text);
                b.error = parsed.ok() ? std::string() : parsed.error().message;
            }
            at_track(track, !disabled);
            tooltip(tip + "\nJSON: applied when you click away; invalid JSON is refused.");
            if (ImGui::IsItemDeactivated() && b.dirty) {
                auto parsed = parse_json_box(b.text);
                if (parsed.ok()) {
                    out = *parsed;
                    b.dirty = false;
                    b.error.clear();
                    changed = true;
                } else
                    b.error = parsed.error().message;
            }
            if (b.dirty && !b.error.empty()) {
                error_text("Not applied: " + b.error);
                if (ImGui::SmallButton("Revert")) {
                    b.dirty = false;
                    b.error.clear();
                }
            }
            break;
        }
    }
    ImGui::EndDisabled();
    ImGui::PopID();
    return changed;
}

// material.info of `path`, asked again when the file changed (checked twice a second) or failed before.
const Editor::MaterialInfoEntry& Editor::material_info_for(const std::string& path) {
    MaterialInfoEntry& entry = materialInfo_[path];
    if (entry.checkedAt + 0.5 < time_) {
        entry.checkedAt = time_;
        const std::int64_t mtime = fs::modified_time(path);
        if (mtime != entry.mtime || !entry.error.empty()) {
            entry.mtime = mtime;
            entry.error.clear();
            entry.info = Json();
            if (!engine_ || !engine_->commands().info("material.info")) {
                entry.error = "This build has no material.info command.";
            } else {
                CommandResult r = engine_->commands().call("material.info", Json::object({{"material", path}}));
                if (r.ok)
                    entry.info = r.result;
                else
                    entry.error = command_error_text(r.error);
            }
        }
    }
    return entry;
}

void Editor::draw_material_params(Entity e, const Json& cur, const std::string& component,
                                  const std::string& paramsField) {
    // SceneSettings (the Scene settings section) belongs to the scene: no entity, no id; scene.set_component takes none.
    const bool ofScene = component == "SceneSettings";
    const std::string id = ofScene ? std::string() : world().id_of(e);
    const char* owner = ofScene ? "this scene" : "this entity";
    const std::string materialField = material_field_of_params(paramsField);
    const std::string path = cur.contains(materialField) && cur[materialField].is_string()
                                 ? cur[materialField].get<std::string>()
                                 : std::string();
    const Json overrides = cur.contains(paramsField) ? cur[paramsField] : Json::object();
    const std::string rawKey = component + "." + paramsField;
    FieldInfo rawField;  // the plain JSON box, when there is no material to type the params by
    rawField.name = paramsField;
    rawField.kind = FieldKind::Json;
    rawField.doc = std::string("Overrides of the material's params for ") + owner +
                   ", keyed by the name the material file declares.";
    auto raw = [&] {
        Json out;
        if (draw_field_widget(rawKey, rawField, overrides, false, out)) {
            std::string err;
            CommandResult r = edit_command("insp:" + id + ":" + rawKey, "scene.set_component",
                                           field_edit_args(id, component, paramsField, out), &err);
            if (!r.ok)
                inspErrors_[rawKey] = err;
            else
                inspErrors_.erase(rawKey);
        }
    };
    if (path.empty()) {
        ImGui::TextDisabled("Choose a material above to edit its params.");
        if (overrides.is_object() && !overrides.empty()) raw();
        return;
    }

    const MaterialInfoEntry& entry = material_info_for(path);
    if (!entry.error.empty()) {
        error_text("Cannot read the material's params: " + entry.error);
        raw();
        return;
    }
    auto specs = material_params_from_info(entry.info);
    if (!specs.ok()) {
        error_text(specs.error().message);
        raw();
        return;
    }
    if (specs->empty()) ImGui::TextDisabled("This material declares no params.");

    ImGui::PushID(rawKey.c_str());  // one ID scope per component, so two blocks on an entity never share IDs
    for (const MaterialParamSpec& p : *specs) {
        const int n = material_param_arity(p.type);
        const bool overridden = material_param_overridden(p, overrides);
        const Json value = material_param_value(p, overrides);
        ImGui::PushID(p.name.c_str());
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted((p.name + (overridden ? " *" : "")).c_str());
        {
            std::string tipText = p.doc + "\n" + p.type;
            if (p.min && p.max) {
                char b[64];
                std::snprintf(b, sizeof b, " (%g to %g)", *p.min, *p.max);
                tipText += b;
            }
            tipText += overridden ? std::string("\nSet on ") + owner + " (the material's default is overridden)."
                                  : std::string("\nUsing the material's default.");
            tooltip(tipText);
        }
        ImGui::SameLine();
        const float reset = ImGui::CalcTextSize("Reset").x + ImGui::GetStyle().FramePadding.x * 2.0f;
        ImGui::SetNextItemWidth(-(reset + ImGui::GetStyle().ItemSpacing.x));
        Json out;
        bool changed = false;
        const std::string track = "insp:" + material_param_key(component, "matparam", p.name);
        const std::string errKey = material_param_key(component, "matparam", p.name);
        float v[4];
        read_floats(value.is_number() ? Json::array({value}) : value, v, std::max(n, 1), 0.0f);
        const float lo = p.min ? float(*p.min) : 0.0f, hi = p.max ? float(*p.max) : 0.0f;
        const float speed =
            p.min && p.max ? std::max(1e-4f, (hi - lo) / 200.0f) : std::max(0.01f, std::fabs(v[0]) * 0.01f);
        if (p.type == "float") {
            changed = ImGui::DragFloat("##v", v, speed, lo, hi, "%.3f", ImGuiSliderFlags_ClampOnInput);
            if (changed) out = round4(v[0]);
        } else if (p.type == "vec2") {
            changed = ImGui::DragFloat2("##v", v, speed, lo, hi, "%.3f", ImGuiSliderFlags_ClampOnInput);
            if (changed) out = numbers(v, 2);
        } else if (p.type == "vec3") {
            changed = ImGui::DragFloat3("##v", v, speed, lo, hi, "%.3f", ImGuiSliderFlags_ClampOnInput);
            if (changed) out = numbers(v, 3);
        } else if (p.type == "vec4") {
            changed = ImGui::DragFloat4("##v", v, speed, lo, hi, "%.3f", ImGuiSliderFlags_ClampOnInput);
            if (changed) out = numbers(v, 4);
        } else if (p.type == "color") {
            changed = ImGui::ColorEdit4("##v", v, ImGuiColorEditFlags_AlphaBar | ImGuiColorEditFlags_Float);
            if (changed) out = numbers(v, 4);
        } else {
            ImGui::TextDisabled("%s (not editable here)", p.type.c_str());
        }
        at_track(track);
        const std::string editKey = "insp:" + id + ":" + errKey;
        if (ImGui::IsItemActive() && lastEditKey_ == editKey) lastEditTime_ = time_;
        if (changed) {
            std::string err;
            CommandResult r = edit_command(editKey, "scene.set_component",
                                           material_param_edit_args(id, p, out, component, paramsField), &err);
            if (r.ok)
                inspErrors_.erase(errKey);
            else
                inspErrors_[errKey] = err;
        }
        ImGui::SameLine();
        ImGui::BeginDisabled(!overridden);
        if (ImGui::SmallButton("Reset")) {
            std::string err;
            CommandResult r = edit_command(
                "insp:" + id + ":" + material_param_key(component, "matreset", p.name) + ":" + std::to_string(uiFrame_),
                "scene.set_component", material_param_reset_args(id, p, component, paramsField), &err);
            if (!r.ok)
                inspErrors_[errKey] = err;
            else
                inspErrors_.erase(errKey);
        }
        ImGui::EndDisabled();
        at_track("insp:" + material_param_key(component, "matreset", p.name), overridden);
        tooltip(std::string("Back to the material's default (removes the override from ") + owner + ")");
        if (auto it = inspErrors_.find(errKey); it != inspErrors_.end()) error_text(it->second);
        ImGui::PopID();
    }
    ImGui::PopID();
    // Overrides for names the material does not declare stay in the file; say so rather than hide them.
    if (overrides.is_object()) {
        std::string stray;
        for (auto it = overrides.begin(); it != overrides.end(); ++it) {
            bool known = false;
            for (const MaterialParamSpec& p : *specs) known = known || p.name == it.key();
            if (!known) {
                bool isTexture = false;
                for (const Json& t : entry.info.value("textures", Json::array()))
                    isTexture = isTexture || t.value("name", std::string()) == it.key();
                if (!isTexture) stray += (stray.empty() ? "" : ", ") + it.key();
            }
        }
        if (!stray.empty()) {
            ImGui::PushStyleColor(ImGuiCol_Text, kStatusWarn);
            ImGui::TextWrapped("Overrides this material does not declare: %s", stray.c_str());
            ImGui::PopStyleColor();
        }
    }
}

}  // namespace fa::editor
