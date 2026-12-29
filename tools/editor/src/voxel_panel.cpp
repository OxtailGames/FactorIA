#include "voxel_panel.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <memory>

#include "fa/toolui/canvas.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/pickers.h"
#include "panel_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kSide = 264.0f;      // the column of palette, layers, frames and the viewport tool
constexpr float kStacked = 540.0f;   // narrower than this the column goes under the slice and all of it scrolls
constexpr float kSwatch = 24.0f;     // the side of a palette entry
constexpr float kSwatches = 172.0f;  // the height of the palette
constexpr float kRow = 26.0f;        // of a row of the layer and frame lists
constexpr float kMinCell = 2.0f, kMaxCell = 40.0f;
constexpr float kWheelZoom = 1.2f, kWheelPan = 40.0f;
constexpr float kGridFrom = 8.0f;  // cells this big or bigger are ruled

// The slice's empty cells: the dark field the old view painted.
constexpr VoxelColor kEmpty{28, 28, 32, 255};

VoxelColor over(VoxelColor c, float dim) {
    const float a = static_cast<float>(c.a) / 255.0f * dim;
    const auto mix = [a](std::uint8_t top, std::uint8_t under) {
        return static_cast<std::uint8_t>(static_cast<float>(top) * a + static_cast<float>(under) * (1.0f - a) + 0.5f);
    };
    return {mix(c.r, kEmpty.r), mix(c.g, kEmpty.g), mix(c.b, kEmpty.b), 255};
}

Color to_color(VoxelColor c) {
    return Color{static_cast<float>(c.r) / 255.0f, static_cast<float>(c.g) / 255.0f, static_cast<float>(c.b) / 255.0f,
                 static_cast<float>(c.a) / 255.0f};
}

VoxelColor to_voxel(const Color& c) {
    const auto byte = [](float f) {
        return static_cast<std::uint8_t>(static_cast<int>(std::clamp(f, 0.0f, 1.0f) * 255.0f + 0.5f));
    };
    return {byte(c.r), byte(c.g), byte(c.b), byte(c.a)};
}

int number_of_key(std::string_view key) {  // "c12" -> 12, else -1
    if (key.size() < 2) return -1;
    int n = 0;
    for (std::size_t i = 1; i < key.size(); ++i) {
        if (key[i] < '0' || key[i] > '9' || n > 100000) return -1;
        n = n * 10 + (key[i] - '0');
    }
    return n;
}

}  // namespace

std::optional<toolui::Thumbnail> VoxelPanel::Swatches::thumbnail(const std::string& key) {
    const int i = number_of_key(key);
    if (view == 0 || i < 0 || i > 255) return std::nullopt;
    toolui::Thumbnail t;
    t.view = view;
    t.size = {kSwatch, kSwatch};
    const float step = (u1 - u0) / 256.0f;
    // the middle of the entry's pixel, so that no neighbour bleeds in
    t.uv0 = {u0 + step * (static_cast<float>(i) + 0.25f), v0};
    t.uv1 = {u0 + step * (static_cast<float>(i) + 0.75f), v1};
    t.nearest = true;
    return t;
}

VoxelPanel::VoxelPanel(PictureStore& store) : slice_(store), swatchPicture_(store) {}

void VoxelPanel::forget() {
    shownPath_.clear();
    sliceKey_ = {};
    slice_.clear();
    sliceImage_ = Image{};
    swatchVersion_ = ~std::uint64_t{0};
    listsVersion_ = ~std::uint64_t{0};
    editingMaterial_ = 0;
    shownColour_ = -1;
    nameLayer_ = 0;
    fitNext_ = true;
    moved_ = false;
    draggingY_ = false;
    later_.clear();
}

void VoxelPanel::mark(const char* name, std::string id) { nodes_.emplace_back(name, std::move(id)); }

void VoxelPanel::note(toolui::Ui& ui, std::string_view key, const Text& text, bool bad) {
    panel_note(ui, key, text, bad);
}

void VoxelPanel::run(const VoxelHost& host, std::string command, Json args) {
    later_.push_back([&host, command = std::move(command), args = std::move(args)] {
        if (host.run) host.run(command, args);
    });
}

void VoxelPanel::run_first(const VoxelHost& host, std::string command, Json args) {
    run(host, std::move(command), std::move(args));
    std::rotate(later_.begin(), later_.end() - 1, later_.end());
}

void VoxelPanel::declare(toolui::Ui& ui, const VoxelHost& host) {
    nodes_.clear();
    later_.clear();
    slice_.collect();
    swatchPicture_.collect();
    VoxelUi& u = *host.state;

    const std::string rootId = ui.child_id("voxel");
    const Rect last = ui.last_rect(rootId);
    toolui::NodeDesc root;
    root.kind = "voxelPanel";
    root.role = toolui::Role::Group;
    root.name = "editor.panel.voxel"_k;
    root.layout = panel_filling();
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;  // a press on a button leaves the keys on the slice
    if (wantsCanvas_ && !canvasId_.empty() && ui.find(canvasId_)) {
        ui.set_focus(canvasId_);
        wantsCanvas_ = false;
    }
    ui.open("voxel", root);

    declare_open(ui, host);
    // A command below replaces u.doc: this one stays valid for the whole build.
    const std::shared_ptr<const VoxelDoc> held = u.doc;
    if (u.openPath != shownPath_) {
        shownPath_ = u.openPath;
        fitNext_ = true;
        moved_ = false;
        editingMaterial_ = 0;
        shownColour_ = -1;
        nameLayer_ = u.sel.layer;
        sliceKey_ = {};
        listsVersion_ = swatchVersion_ = ~std::uint64_t{0};
    }
    if (!held) {
        note(ui, "empty", "editor.voxel.empty"_k);
        if (!u.error.empty()) note(ui, "error", literal_text(u.error), true);
    } else {
        const VoxelDoc& doc = *held;
        u.sel.clamp(doc);
        const float width = last.w > 0.0f ? last.w / ui.scale() : 800.0f;
        const bool stacked = width < kStacked;
        toolui::ScrollAreaProps side;
        side.name = "editor.voxel.tools"_k;
        side.layout.direction = toolui::Direction::Column;
        side.layout.gap = toolui::Space::X4;
        const auto sections = [&] {
            declare_palette(ui, host, doc);
            declare_layers(ui, host, doc);
            declare_frames(ui, host, doc);
            declare_tool(ui, host, doc);
        };
        ui.edit_target(u.openPath);
        if (stacked) {
            // Narrow: all of it scrolls, the slice first with a height of its own.
            side.layout.grow = 1.0f;
            side.layout.minHeight = 0.0f;
            toolui::scroll_area_begin(ui, "stack", side);
            declare_info(ui, host, doc);
            declare_slice(ui, host, doc, std::clamp(width - 24.0f, 160.0f, 360.0f));
            sections();
            toolui::scroll_area_end(ui);
        } else {
            declare_info(ui, host, doc);
            toolui::Layout body = panel_filling();
            body.direction = toolui::Direction::Row;
            body.gap = toolui::Space::X8;
            ui.open("body", toolui::NodeDesc{.layout = body});
            side.layout.width = kSide;
            side.layout.shrink = 0.0f;
            toolui::scroll_area_begin(ui, "side", side);
            sections();
            toolui::scroll_area_end(ui);
            declare_slice(ui, host, doc, 0.0f);
            ui.close();
        }
    }
    ui.close();
    if (!later_.empty()) {
        std::vector<std::function<void()>> now;
        now.swap(later_);
        for (const auto& f : now) f();
        ui.invalidate();
    }
}

void VoxelPanel::declare_open(toolui::Ui& ui, const VoxelHost& host) {
    VoxelUi& u = *host.state;
    ui.row("open-row", panel_line());
    mark("vox:path", ui.child_id("path"));
    toolui::TextFieldProps path;
    path.name = "editor.voxel.path"_k;
    path.value = u.path;
    path.placeholder = toolui::Text("editor.voxel.say.assetsVoxelsTreeVoxelJson"_k);
    path.reportsEdits = false;
    path.layout.grow = 1.0f;
    path.layout.minWidth = 0.0f;
    const toolui::TextFieldResult typed = toolui::text_field(ui, "path", path);
    if (typed.changed || typed.committed) u.path = typed.value;
    mark("vox:open", ui.child_id("open"));
    toolui::ButtonProps open;
    open.name = "editor.voxel.open"_k;
    open.enabled = !u.path.empty();
    open.reason = "editor.voxel.typePath"_k;
    open.layout.shrink = 0.0f;
    const bool pressed = toolui::button(ui, "open", open).clicked;
    if ((pressed || typed.submitted) && !u.path.empty())
        later_.push_back([&host, p = u.path] {
            if (host.open) host.open(p);
        });
    mark("vox:reload", ui.child_id("reload"));
    toolui::ButtonProps reload;
    reload.name = "editor.voxel.reload"_k;
    reload.enabled = !u.openPath.empty();
    reload.reason = "editor.voxel.nothingOpen"_k;
    reload.layout.shrink = 0.0f;
    if (toolui::button(ui, "reload", reload).clicked)
        later_.push_back([&host] {
            if (host.reload) host.reload();
        });
    ui.close();
}

void VoxelPanel::declare_info(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc) {
    VoxelUi& u = *host.state;
    if (!host.editable) note(ui, "running", "editor.voxel.gameRuns"_k);
    if (!u.noUndoNote.empty()) note(ui, "no-undo", literal_text(u.noUndoNote));
    note(ui, "doc", literal_text(u.openPath));
    note(ui, "size",
         Text("editor.voxel.size"_k, Json{{"x", doc.size.x},
                                          {"y", doc.size.y},
                                          {"z", doc.size.z},
                                          {"size", std::format("{:g}", doc.voxelSize)},
                                          {"px", std::format("{:g}", doc.pivot.x)},
                                          {"py", std::format("{:g}", doc.pivot.y)},
                                          {"pz", std::format("{:g}", doc.pivot.z)},
                                          {"layers", doc.layers.size()},
                                          {"frames", doc.frames.size()}}));
    ui.row("bake-row", panel_line());
    mark("vox:bake", ui.child_id("bake"));
    toolui::ButtonProps bake;
    bake.name = "editor.voxel.bake"_k;
    bake.tooltip = "editor.voxel.bakeTip"_k;
    bake.enabled = host.editable && !host.baking;
    bake.reason = host.baking ? Text("editor.voxel.baking"_k) : Text("editor.voxel.gameRuns"_k);
    if (toolui::button(ui, "bake", bake).clicked)
        later_.push_back([&host] {
            if (host.bake) host.bake();
        });
    if (host.baking) {
        mark("vox:cancelBake", ui.child_id("cancel"));
        toolui::ButtonProps cancel;
        cancel.name = "editor.voxel.cancelBake"_k;
        cancel.tooltip = "editor.voxel.cancelBakeTip"_k;
        if (toolui::button(ui, "cancel", cancel).clicked)
            later_.push_back([&host] {
                if (host.cancelBake) host.cancelBake();
            });
    }
    if (!u.status.empty()) panel_note(ui, "status", literal_text(u.status), false, false);
    ui.close();
}

void VoxelPanel::update_swatches(const VoxelUi& u, const VoxelDoc& doc) {
    if (swatchVersion_ == u.docVersion && swatchPicture_.width() > 0 && !swatchPicture_.pending()) return;
    if (swatchVersion_ != u.docVersion || swatchPicture_.width() == 0) {
        swatchImage_.width = 256;
        swatchImage_.height = 1;
        swatchImage_.rgba.resize(256 * 4);
        for (std::size_t i = 0; i < 256; ++i) {
            const VoxelColor c = doc.palette[i];
            swatchImage_.rgba[i * 4 + 0] = c.r;
            swatchImage_.rgba[i * 4 + 1] = c.g;
            swatchImage_.rgba[i * 4 + 2] = c.b;
            swatchImage_.rgba[i * 4 + 3] = c.a;
        }
        swatchPicture_.resize(256, 1);
        swatchPicture_.mark_all();
        swatchVersion_ = u.docVersion;
    }
    swatchPicture_.upload(swatchImage_, 256);
    std::vector<ImagePicture::Piece> pieces;
    swatchPicture_.pieces({0, 0, 256, 1}, pieces);
    swatches_.view = 0;
    if (!pieces.empty()) {
        swatches_.view = pieces.front().view;
        swatches_.u0 = pieces.front().u0;
        swatches_.u1 = pieces.front().u1;
        swatches_.v0 = pieces.front().v0;
        swatches_.v1 = pieces.front().v1;
    }
}

void VoxelPanel::declare_palette(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc) {
    VoxelUi& u = *host.state;
    toolui::SectionProps props;
    props.name = "editor.voxel.palette"_k;
    const toolui::SectionResult section = toolui::section_begin(ui, "palette", props);
    if (section.open) {
        update_swatches(u, doc);
        const int count = std::min(255, voxel_palette_count(doc));
        if (static_cast<int>(colours_.items.size()) != count) {
            colours_.items.clear();
            for (int i = 1; i <= count; ++i)
                colours_.items.push_back({"c" + std::to_string(i), std::to_string(i), std::nullopt});
            colours_.changed();
            shownColour_ = -1;
        }
        const std::string gridId = ui.child_id("colours");
        mark("vox:palette", gridId);
        if (u.sel.color != shownColour_) {  // picked by a brush key, the button or a new document: show it
            shownColour_ = u.sel.color;
            const std::string key = "c" + std::to_string(u.sel.color);
            colourSelection_.select(key);
            ui.reveal(gridId, key);
        }
        toolui::GridProps grid;
        grid.name = "editor.voxel.palette"_k;
        grid.model = &colours_;
        grid.selection = &colourSelection_;
        grid.thumbnails = &swatches_;
        grid.tile = kSwatch;
        grid.multiple = false;
        grid.dropInto = false;
        grid.enabled = host.editable;
        grid.reason = "editor.voxel.gameRuns"_k;
        // As tall as its rows, up to kSwatches.
        const float wide = ui.last_rect(gridId).w / std::max(ui.scale(), 0.01f);
        const int columns = std::max(1, static_cast<int>(wide / (kSwatch + 10.0f)));
        const int rows = (count + columns - 1) / columns;
        grid.layout.height = std::min(kSwatches, static_cast<float>(std::max(rows, 1)) * (kSwatch + 34.0f) + 4.0f);
        grid.layout.shrink = 0.0f;
        const toolui::ListResult picked = toolui::grid(ui, "colours", grid);
        if (picked.changed) {
            const int i = number_of_key(colourSelection_.cursor);
            if (i >= 1 && i <= count) u.sel.color = shownColour_ = i;
        }
        if (count < 255) {
            mark("vox:add-colour", ui.child_id("add-colour"));
            toolui::ButtonProps add;
            add.name = "editor.voxel.addColour"_k;
            add.tooltip = "editor.voxel.addColourTip"_k;
            add.enabled = host.editable;
            add.reason = "editor.voxel.gameRuns"_k;
            if (toolui::button(ui, "add-colour", add).clicked) {
                u.sel.color = count + 1;
                run(host, "voxel.set_palette",
                    voxel_palette_color_args(u.openPath, count + 1, VoxelColor{128, 128, 128, 255}));
            }
        }
        const int index = std::clamp(u.sel.color, 1, 255);
        const std::size_t at = static_cast<std::size_t>(index);
        note(ui, "index", Text("editor.voxel.index"_k, Json{{"n", index}, {"hex", voxel_hex(doc.palette[at])}}));
        ui.edit_target(u.openPath + "#" + std::to_string(index));
        mark("vox:colour", ui.child_id("colour"));
        toolui::ColorFieldProps colour;
        colour.name = "editor.voxel.colour"_k;
        colour.value = to_color(doc.palette[at]);
        colour.enabled = host.editable;
        colour.reason = "editor.voxel.gameRuns"_k;
        const toolui::ColorFieldResult picker = toolui::color_field(ui, "colour", colour);
        if (picker.committed && !(to_voxel(picker.value) == doc.palette[at]))
            run(host, "voxel.set_palette", voxel_palette_color_args(u.openPath, index, to_voxel(picker.value)));

        if (editingMaterial_ != index) {
            editingMaterial_ = 0;
            material_ = doc.materials[at];
        }
        const auto slider = [&](const char* key, const char* node, const Text& name, const Text& tip, float& value) {
            ui.row(key, panel_line());
            panel_label(ui, name);
            mark(node, ui.child_id("value"));
            toolui::SliderProps s;
            s.name = name;
            s.tooltip = tip;
            s.value = value;
            s.min = 0.0;
            s.max = 1.0;
            s.decimals = 2;
            s.enabled = host.editable;
            s.reason = "editor.voxel.gameRuns"_k;
            s.layout.grow = 1.0f;
            s.layout.minWidth = 0.0f;
            const toolui::NumberFieldResult r = toolui::slider(ui, "value", s);
            if (r.changed) {
                value = static_cast<float>(std::clamp(r.value, 0.0, 1.0));
                editingMaterial_ = index;
            }
            if (r.committed) {
                editingMaterial_ = 0;
                if (!(material_ == doc.materials[at]))
                    run(host, "voxel.set_palette", voxel_palette_material_args(u.openPath, index, material_));
            } else if (r.cancelled) {
                editingMaterial_ = 0;
                material_ = doc.materials[at];
            }
            ui.close();
        };
        slider("roughness", "vox:roughness", "editor.voxel.roughness"_k, "editor.voxel.roughnessTip"_k,
               material_.roughness);
        slider("metalness", "vox:metalness", "editor.voxel.metalness"_k, "editor.voxel.metalnessTip"_k,
               material_.metalness);
        slider("emissive", "vox:emissive", "editor.voxel.emissive"_k, "editor.voxel.emissiveTip"_k, material_.emissive);
        slider("transparency", "vox:transparency", "editor.voxel.transparency"_k, "editor.voxel.transparencyTip"_k,
               material_.transparency);
        ui.edit_target(u.openPath);
    }
    toolui::section_end(ui, section);
}

void VoxelPanel::declare_layers(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc) {
    VoxelUi& u = *host.state;
    if (listsVersion_ != u.docVersion) {
        listsVersion_ = u.docVersion;
        layers_.items.clear();
        for (std::size_t l = 0; l < doc.layers.size(); ++l)
            layers_.items.push_back({"l" + std::to_string(l), doc.layers[l].name, std::nullopt});
        layers_.changed();
        frames_.items.clear();
        for (std::size_t f = 0; f < doc.frames.size(); ++f)
            frames_.items.push_back({"f" + std::to_string(f), std::to_string(f), std::nullopt});
        frames_.changed();
    }
    toolui::SectionProps props;
    props.name = "editor.voxel.layers"_k;
    const toolui::SectionResult section = toolui::section_begin(ui, "layers", props);
    if (section.open) {
        const int count = static_cast<int>(doc.layers.size());
        const std::string listId = ui.child_id("list");
        mark("vox:layers", listId);
        layerSelection_.select("l" + std::to_string(u.sel.layer));
        toolui::ListProps list;
        list.name = "editor.voxel.layers"_k;
        list.model = &layers_;
        list.selection = &layerSelection_;
        list.multiple = false;
        list.typeToFind = false;  // the brush keys go on to the viewport
        list.layout.height = kRow * static_cast<float>(std::min(count, 6)) + 4.0f;
        list.layout.shrink = 0.0f;
        list.content = [this, &host, &doc](toolui::Ui& row, const toolui::RowInfo& info) {
            const int l = number_of_key(info.key);
            if (l < 0 || l >= static_cast<int>(doc.layers.size())) return;
            toolui::CheckboxProps visible;
            visible.name = "editor.voxel.visible"_k;
            visible.tooltip = "editor.voxel.visibleTip"_k;
            visible.hideName = true;
            visible.value =
                doc.layers[static_cast<std::size_t>(l)].visible ? toolui::CheckState::On : toolui::CheckState::Off;
            visible.enabled = host.editable;
            visible.reason = "editor.voxel.gameRuns"_k;
            const toolui::CheckResult r = toolui::checkbox(row, "visible", visible);
            if (r.changed)
                run(host, "voxel.set_layer", voxel_set_layer_args(host.state->openPath, l, "", r.checked ? 1 : 0));
            panel_note(row, "name", literal_text(info.text), false, false, false);
        };
        const toolui::ListResult picked = toolui::list(ui, "list", list);
        if (picked.changed) {
            const int l = number_of_key(layerSelection_.cursor);
            if (l >= 0 && l < count) u.sel.layer = l;
        }
        ui.row("layer-buttons", panel_line());
        mark("vox:add-layer", ui.child_id("add"));
        toolui::ButtonProps add;
        add.name = "editor.voxel.addLayer"_k;
        add.enabled = host.editable;
        add.reason = "editor.voxel.gameRuns"_k;
        if (toolui::button(ui, "add", add).clicked) run(host, "voxel.add_layer", voxel_add_layer_args(u.openPath, ""));
        mark("vox:remove-layer", ui.child_id("remove"));
        toolui::ButtonProps remove;
        remove.name = "editor.voxel.remove"_k;
        remove.tooltip = "editor.voxel.removeLayerTip"_k;
        remove.enabled = host.editable && count > 1;
        remove.reason = count > 1 ? Text("editor.voxel.gameRuns"_k) : Text("editor.voxel.lastLayer"_k);
        if (toolui::button(ui, "remove", remove).clicked)
            run(host, "voxel.remove_layer", voxel_remove_layer_args(u.openPath, u.sel.layer));
        ui.close();
        // The name field shows the layer it showed when the typing began, so that a press on another layer (which takes the
        // keyboard from the field) still renames the one that was typed about.
        const std::string fieldId = ui.child_id("name-row") + "/name";
        const int named = std::clamp(nameLayer_, 0, count - 1);
        ui.row("name-row", panel_line());
        panel_label(ui, "editor.voxel.name"_k);
        mark("vox:layer-name", ui.child_id("name"));
        toolui::TextFieldProps name;
        name.name = "editor.voxel.name"_k;
        name.value = doc.layers[static_cast<std::size_t>(named)].name;
        name.enabled = host.editable;
        name.reason = "editor.voxel.gameRuns"_k;
        name.layout.grow = 1.0f;
        name.layout.minWidth = 0.0f;
        const toolui::TextFieldResult typed = toolui::text_field(ui, "name", name);
        ui.close();
        if (typed.committed && !typed.value.empty() && typed.value != doc.layers[static_cast<std::size_t>(named)].name)
            run_first(host, "voxel.set_layer", voxel_set_layer_args(u.openPath, named, typed.value, -1));
        const int next = ui.focus() == fieldId ? named : u.sel.layer;
        if (next != nameLayer_) {
            nameLayer_ = next;
            ui.invalidate();
        }
        note(ui, "no-lock", "editor.voxel.noLock"_k);
    }
    toolui::section_end(ui, section);
}

void VoxelPanel::declare_frames(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc) {
    VoxelUi& u = *host.state;
    toolui::SectionProps props;
    props.name = "editor.voxel.frames"_k;
    const toolui::SectionResult section = toolui::section_begin(ui, "frames", props);
    if (section.open) {
        const int count = static_cast<int>(doc.frames.size());
        mark("vox:frames", ui.child_id("list"));
        frameSelection_.select("f" + std::to_string(u.sel.frame));
        toolui::ListProps list;
        list.name = "editor.voxel.frames"_k;
        list.model = &frames_;
        list.selection = &frameSelection_;
        list.multiple = false;
        list.typeToFind = false;
        list.layout.height = kRow * static_cast<float>(std::min(count, 4)) + 4.0f;
        list.layout.shrink = 0.0f;
        list.content = [&doc](toolui::Ui& row, const toolui::RowInfo& info) {
            const int f = number_of_key(info.key);
            if (f < 0 || f >= static_cast<int>(doc.frames.size())) return;
            const float seconds = doc.frames[static_cast<std::size_t>(f)].duration;
            panel_note(row, "name",
                       Text("editor.voxel.frameRow"_k, Json{{"n", f}, {"seconds", std::format("{:.3g}", seconds)}}),
                       false, false, false);
        };
        const toolui::ListResult picked = toolui::list(ui, "list", list);
        if (picked.changed) {
            const int f = number_of_key(frameSelection_.cursor);
            if (f >= 0 && f < count) u.sel.frame = f;
        }
        const float duration = doc.frames[static_cast<std::size_t>(u.sel.frame)].duration;
        ui.row("frame-buttons", panel_line());
        const auto button = [&](const char* key, const char* node, const Text& name, bool enabled, const Text& reason) {
            mark(node, ui.child_id(key));
            toolui::ButtonProps b;
            b.name = name;
            b.enabled = enabled;
            b.reason = reason;
            return toolui::button(ui, key, b).clicked;
        };
        // The duration is read when the command runs: one typed just now is written first.
        const auto add_frame = [&](int from) {
            later_.push_back([&host, from] {
                const VoxelUi& at = *host.state;
                if (!host.run || !at.doc || at.doc->frames.empty()) return;
                const int shown = std::clamp(at.sel.frame, 0, static_cast<int>(at.doc->frames.size()) - 1);
                host.run(
                    "voxel.add_frame",
                    voxel_add_frame_args(at.openPath, from, at.doc->frames[static_cast<std::size_t>(shown)].duration));
            });
        };
        if (button("add", "vox:add-frame", "editor.voxel.addFrame"_k, host.editable, "editor.voxel.gameRuns"_k))
            add_frame(-1);
        if (button("duplicate", "vox:duplicate-frame", "editor.voxel.duplicate"_k, host.editable,
                   "editor.voxel.gameRuns"_k))
            add_frame(u.sel.frame);
        if (button("remove", "vox:remove-frame", "editor.voxel.remove"_k, host.editable && count > 1,
                   count > 1 ? Text("editor.voxel.gameRuns"_k) : Text("editor.voxel.lastFrame"_k)))
            run(host, "voxel.remove_frame", voxel_remove_frame_args(u.openPath, u.sel.frame));
        ui.close();
        ui.row("duration-row", panel_line());
        panel_label(ui, "editor.voxel.duration"_k);
        ui.edit_target(u.openPath + "#frame" + std::to_string(u.sel.frame));
        mark("vox:duration", ui.child_id("duration"));
        toolui::NumberFieldProps number;
        number.name = "editor.voxel.duration"_k;
        number.value = duration;
        number.min = 0.001;
        number.max = 3600.0;
        number.step = 0.005;
        number.decimals = 3;
        number.enabled = host.editable;
        number.reason = "editor.voxel.gameRuns"_k;
        number.layout.grow = 1.0f;
        number.layout.minWidth = 0.0f;
        const toolui::NumberFieldResult r = toolui::number_field(ui, "duration", number);
        const float typed = static_cast<float>(std::clamp(r.value, 0.001, 3600.0));
        if (r.committed && typed != duration)
            run_first(host, "voxel.set_frame", voxel_set_frame_args(u.openPath, u.sel.frame, typed));
        ui.close();
        ui.edit_target(u.openPath);
    }
    toolui::section_end(ui, section);
}

void VoxelPanel::declare_tool(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc) {
    VoxelUi& u = *host.state;
    toolui::SectionProps props;
    props.name = "editor.voxel.viewportTool"_k;
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", props);
    if (section.open) {
        mark("vox:preview", ui.child_id("preview"));
        toolui::CheckboxProps show;
        show.name = "editor.voxel.showPreview"_k;
        show.tooltip = "editor.voxel.showPreviewTip"_k;
        show.value = u.showPreview ? toolui::CheckState::On : toolui::CheckState::Off;
        const toolui::CheckResult preview = toolui::checkbox(ui, "preview", show);
        if (preview.changed) u.showPreview = preview.checked;

        struct ModeEntry {
            VoxelToolMode mode;
            Text name, tip;
        };
        static const ModeEntry kModes[] = {
            {VoxelToolMode::Off, "editor.voxel.off"_k, "editor.voxel.offTip"_k},
            {VoxelToolMode::Add, "editor.voxel.add"_k, "editor.voxel.addTip"_k},
            {VoxelToolMode::Remove, "editor.voxel.erase"_k, "editor.voxel.eraseTip"_k},
            {VoxelToolMode::Paint, "editor.voxel.paint"_k, "editor.voxel.paintTip"_k},
            {VoxelToolMode::Box, "editor.voxel.box"_k, "editor.voxel.boxTip"_k},
            {VoxelToolMode::Extrude, "editor.voxel.extrude"_k, "editor.voxel.extrudeTip"_k}};
        mark("vox:mode", ui.child_id("mode"));
        toolui::ChoiceProps mode;
        mode.name = "editor.voxel.viewportTool"_k;
        mode.reportsEdits = false;
        mode.enabled = host.editable;
        mode.reason = "editor.voxel.gameRuns"_k;
        mode.layout.direction = toolui::Direction::Row;
        mode.layout.wrap = true;
        mode.layout.gap = toolui::Space::X8;
        for (const ModeEntry& entry : kModes)
            mode.choices.push_back(
                {voxel_tool_mode_name(entry.mode), entry.name, std::nullopt, true, Text{}, entry.tip});
        mode.value = voxel_tool_mode_name(u.toolMode);
        const toolui::ChoiceResult chosen = toolui::radio_group(ui, "mode", mode);
        if (chosen.changed)
            for (const ModeEntry& entry : kModes)
                if (chosen.value == voxel_tool_mode_name(entry.mode) && entry.mode != u.toolMode) {
                    u.tool.cancel();
                    u.toolMode = entry.mode;
                    u.toolStatus.clear();
                }
        if (u.toolMode != VoxelToolMode::Off) {
            note(ui, "help",
                 Text("editor.voxel.help"_k, Json{{"layer", doc.layers[static_cast<std::size_t>(u.sel.layer)].name},
                                                  {"frame", u.sel.frame},
                                                  {"color", u.sel.color}}));
            if (!host.editable) note(ui, "read-only", "editor.voxel.readOnly"_k);
            if (host.baking) note(ui, "bake-wait", "editor.voxel.bakeWait"_k);
            if (!doc.layers[static_cast<std::size_t>(u.sel.layer)].visible) note(ui, "hidden", "editor.voxel.hidden"_k);
            if (!u.toolStatus.empty()) note(ui, "tool-status", literal_text(u.toolStatus));
        }
    }
    toolui::section_end(ui, section);
}

// ------------------------------------------------------------------------------------------------------------- the slice --

void VoxelPanel::declare_slice(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc, float height) {
    VoxelUi& u = *host.state;
    toolui::Layout main = panel_filling();
    if (height > 0.0f) {
        main = toolui::Layout{};
        main.shrink = 0.0f;
    }
    main.direction = toolui::Direction::Column;
    main.gap = toolui::Space::X4;
    ui.open("slice", toolui::NodeDesc{.layout = main});

    const auto slider = [&](const char* key, const char* node, const Text& name, double value, double min, double max) {
        panel_label(ui, name, "label", 56.0f);
        mark(node, ui.child_id(std::string(key) + "-value"));
        toolui::SliderProps s;
        s.name = name;
        s.value = value;
        s.min = min;
        s.max = max;
        s.step = 1.0;
        s.decimals = 0;
        s.layout.grow = 1.0f;
        s.layout.minWidth = 0.0f;
        return toolui::slider(ui, std::string(key) + "-value", s);
    };
    ui.row("y-row", panel_line());
    const toolui::NumberFieldResult y =
        slider("y", "vox:y", "editor.voxel.sliceY"_k, u.sel.sliceY, 0, std::max(0, doc.size.y - 1));
    ui.close();
    if (y.changed) u.sel.sliceY = static_cast<int>(std::clamp(y.value, 0.0, double(std::max(0, doc.size.y - 1))));
    draggingY_ = y.changed ? !y.committed : draggingY_ && !y.committed && !y.cancelled;
    ui.row("zoom-row", panel_line());
    const toolui::NumberFieldResult zoom = slider("zoom", "vox:zoom", "editor.voxel.zoom"_k, cell_, kMinCell, kMaxCell);
    if (zoom.changed) {
        const float next = static_cast<float>(std::clamp(zoom.value, double(kMinCell), double(kMaxCell)));
        const Vec2 middle{canvasW_ * 0.5f, canvasH_ * 0.5f};
        origin_ = middle - (middle - origin_) * (next / cell_);
        cell_ = next;
        moved_ = true;
    }
    mark("vox:fit", ui.child_id("fit"));
    toolui::ButtonProps fit;
    fit.name = "editor.voxel.fit"_k;
    fit.tooltip = "editor.voxel.fitTip"_k;
    fit.layout.shrink = 0.0f;
    if (toolui::button(ui, "fit", fit).clicked) {
        fitNext_ = true;
        moved_ = false;
    }
    ui.close();
    note(ui, "hint", Text("editor.voxel.hint"_k, Json{{"color", u.sel.color}}));

    canvasId_ = ui.child_id("canvas");
    mark("vox:canvas", canvasId_);
    const Rect last = ui.last_rect(canvasId_);
    const float scale = std::max(ui.scale(), 0.01f);
    // While the user has not moved the view, it keeps showing the whole slice.
    if (!moved_ && (std::abs(last.w / scale - canvasW_) >= 1.0f || std::abs(last.h / scale - canvasH_) >= 1.0f))
        fitNext_ = true;
    canvasW_ = last.w / scale;
    canvasH_ = last.h / scale;
    if (fitNext_ && canvasW_ >= 8.0f && canvasH_ >= 8.0f) {
        const float side =
            std::min(canvasW_ / static_cast<float>(doc.size.x), canvasH_ / static_cast<float>(doc.size.z));
        cell_ = std::clamp(std::floor(side), kMinCell, kMaxCell);
        origin_ = {std::floor((canvasW_ - static_cast<float>(doc.size.x) * cell_) * 0.5f),
                   std::floor((canvasH_ - static_cast<float>(doc.size.z) * cell_) * 0.5f)};
        fitNext_ = false;
    }
    const toolui::Response r = ui.response(canvasId_);
    slice_input(host, doc, r);
    update_slice(ui, host, doc);

    toolui::NodeDesc node;
    node.kind = "canvas";
    node.role = toolui::Role::Canvas;
    node.name = "editor.voxel.slice"_k;
    node.value = Json{{"y", u.sel.sliceY}, {"cell", static_cast<double>(std::round(cell_ * 100.0f)) / 100.0}};
    if (height > 0.0f) {
        node.layout.height = height;
        node.layout.shrink = 0.0f;
    } else {
        node.layout.grow = 1.0f;
        node.layout.minHeight = 120.0f;
    }
    node.layout.minWidth = 0.0f;
    node.input.drag = true;
    node.input.presses = true;
    node.input.secondary = true;
    node.input.wheel = true;
    node.input.motion = true;
    node.input.hover = true;
    node.input.focus = true;
    node.input.pan = true;
    node.input.escape = u.stroke.active();
    node.decor.ring = true;

    auto picture = std::make_shared<toolui::Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    const VoxelSliceGeom geom{origin_.x, origin_.y, cell_, doc.size.x, doc.size.z};
    if (last.w > 0.0f && last.h > 0.0f) {
        // the cells that can be seen
        const int x0 = std::clamp(static_cast<int>(std::floor(-origin_.x / cell_)), 0, doc.size.x);
        const int x1 = std::clamp(static_cast<int>(std::floor((canvasW_ - origin_.x) / cell_)) + 1, 0, doc.size.x);
        const int z0 = std::clamp(static_cast<int>(std::floor(-origin_.y / cell_)), 0, doc.size.z);
        const int z1 = std::clamp(static_cast<int>(std::floor((canvasH_ - origin_.y) / cell_)) + 1, 0, doc.size.z);
        const auto box = [&](float x, float y0, float w, float h) {
            return Rect{x * scale, y0 * scale, w * scale, h * scale};
        };
        std::vector<ImagePicture::Piece> pieces;
        if (x1 > x0 && z1 > z0) slice_.pieces({x0, z0, x1 - x0, z1 - z0}, pieces);
        for (const ImagePicture::Piece& p : pieces) {
            toolui::CanvasImage image;
            image.rect =
                box(origin_.x + static_cast<float>(p.rect.x) * cell_, origin_.y + static_cast<float>(p.rect.y) * cell_,
                    static_cast<float>(p.rect.w) * cell_, static_cast<float>(p.rect.h) * cell_);
            image.view = p.view;
            image.uv0 = {p.u0, p.v0};
            image.uv1 = {p.u1, p.v1};
            image.nearest = true;
            picture->images.push_back(image);
        }
        const auto op = [&](const Rect& rect, const Color& color, bool border) {
            toolui::CanvasOp o;
            o.kind = border ? toolui::CanvasOp::Kind::Border : toolui::CanvasOp::Kind::Box;
            o.color = color;
            o.width = std::max(1.0f, std::round(scale));
            o.p[0] = {rect.x, rect.y};
            o.p[1] = {rect.w, rect.h};
            picture->ops.push_back(o);
        };
        if (cell_ >= kGridFrom) {
            const Color line{1.0f, 1.0f, 1.0f, 0.09f};
            const float top = origin_.y + static_cast<float>(z0) * cell_;
            const float left = origin_.x + static_cast<float>(x0) * cell_;
            const float high = static_cast<float>(z1 - z0) * cell_, wide = static_cast<float>(x1 - x0) * cell_;
            const float one = 1.0f / scale;
            for (int x = x0; x <= x1; ++x)
                op(box(origin_.x + static_cast<float>(x) * cell_, top, one, high), line, false);
            for (int z = z0; z <= z1; ++z)
                op(box(left, origin_.y + static_cast<float>(z) * cell_, wide, one), line, false);
        }
        const auto hit = r.hovered ? voxel_slice_hit(geom, r.pointer.x, r.pointer.y) : std::nullopt;
        if (hit) {
            float px = 0.0f, py = 0.0f;
            voxel_slice_cell_min(geom, hit->x, hit->z, px, py);
            op(box(px, py, cell_, cell_), Color{1.0f, 1.0f, 1.0f, 0.8f}, true);
            const VoxelGrid& grid =
                doc.grid(static_cast<std::size_t>(u.sel.frame), static_cast<std::size_t>(u.sel.layer));
            node.tooltip =
                Text("editor.voxel.cell"_k, Json{{"x", hit->x},
                                                 {"y", u.sel.sliceY},
                                                 {"z", hit->z},
                                                 {"index", static_cast<int>(grid.get(hit->x, u.sel.sliceY, hit->z))}});
        }
    }
    node.canvas = std::move(picture);
    ui.leaf("canvas", node);
    if (last.w <= 0.0f || last.h <= 0.0f) ui.invalidate();  // a canvas with no size yet is drawn at the next build
    ui.close();
}

void VoxelPanel::slice_input(const VoxelHost& host, const VoxelDoc& doc, const toolui::Response& r) {
    VoxelUi& u = *host.state;
    // ---- the view
    if (r.wheel.x != 0.0f || r.wheel.y != 0.0f || r.pinch != 1.0f || (r.panDrag && r.dragging)) moved_ = true;
    if (r.wheel.x != 0.0f || r.wheel.y != 0.0f) {
        const bool mod = (r.wheelModifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0;
        const float step = r.preciseWheel ? 1.0f : kWheelPan;
        if (r.wheel.y != 0.0f && (mod || !r.preciseWheel)) {
            const float factor = std::pow(r.preciseWheel ? 1.01f : kWheelZoom, -r.wheel.y);
            const float next = std::clamp(cell_ * factor, kMinCell, kMaxCell);
            origin_ = r.pointer - (r.pointer - origin_) * (next / cell_);
            cell_ = next;
            origin_.x -= r.wheel.x * step;
        } else {
            origin_.x -= r.wheel.x * step;
            origin_.y -= r.wheel.y * step;
        }
    }
    if (r.pinch != 1.0f) {
        const float next = std::clamp(cell_ * r.pinch, kMinCell, kMaxCell);
        origin_ = r.pointer - (r.pointer - origin_) * (next / cell_);
        cell_ = next;
    }
    if (r.panDrag && (r.dragging || r.dragStarted || r.dragEnded)) origin_ = origin_ + r.dragDelta;
    // the picture never leaves the view altogether
    if (canvasW_ > 0.0f && canvasH_ > 0.0f) {
        const float w = static_cast<float>(doc.size.x) * cell_, h = static_cast<float>(doc.size.z) * cell_;
        const float keep = 24.0f;
        origin_.x = std::clamp(origin_.x, std::min(keep - w, 0.0f), std::max(canvasW_ - keep, 0.0f));
        origin_.y = std::clamp(origin_.y, std::min(keep - h, 0.0f), std::max(canvasH_ - keep, 0.0f));
    }

    // ---- the stroke: collected while a button is down, sent as one command at the release
    const VoxelSliceGeom geom{origin_.x, origin_.y, cell_, doc.size.x, doc.size.z};
    const auto give_up = [&] {
        if (u.stroke.active()) u.stroke.cancel();
    };
    if (u.stroke.active() && (!host.editable || host.focusLosses != strokeLosses_ || r.dragCancelled ||
                              u.stroke.layer() != u.sel.layer || u.stroke.frame() != u.sel.frame))
        give_up();
    for (const toolui::FieldInput& in : r.input) {
        if (in.kind == toolui::FieldInput::Kind::Key && in.key == toolui::UiKey::Escape) {
            give_up();
        } else if (in.kind == toolui::FieldInput::Kind::Press && !r.panDrag && !r.dragCancelled && host.editable &&
                   !u.stroke.active()) {
            const auto hit = voxel_slice_hit(geom, in.at.x, in.at.y);
            if (!hit) continue;
            const std::uint8_t value =
                in.secondary ? std::uint8_t{0} : static_cast<std::uint8_t>(std::clamp(u.sel.color, 0, 255));
            u.stroke.begin(u.sel.layer, u.sel.frame, u.sel.sliceY, value, *hit, doc.size.x, doc.size.z);
            strokeLosses_ = host.focusLosses;
            painted_ = 0;
        }
    }
    if (!u.stroke.active()) return;
    if (r.pressed && !r.dragging && !r.dragStarted) return;
    // The pointer as the drag left it (also at the release).
    if (const auto hit = voxel_slice_hit(geom, r.pointer.x, r.pointer.y);
        hit && (r.dragging || r.dragEnded || r.dragStarted))
        u.stroke.add(*hit);
    if (r.pressed) return;
    const Json args = u.stroke.finish(u.openPath);
    if (!args.is_null()) run(host, "voxel.set", args);
}

void VoxelPanel::update_slice(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc) {
    VoxelUi& u = *host.state;
    const int sx = doc.size.x, sz = doc.size.z;
    const std::size_t cells = static_cast<std::size_t>(sx) * static_cast<std::size_t>(sz);
    // the neighbouring layers, dimmed
    if (draggingY_ && voxel_ghost_cost(doc, u.sel.layer) > kVoxelGhostDragCost) {
        // A big slice over many layers: no ghost while the thumb is held, it is built when the slider is let go.
        if (u.ghost.size() != cells || u.ghostVersion != ~std::uint64_t{0}) {
            u.ghost.assign(cells, 0);
            u.ghostVersion = ~std::uint64_t{0};
            ++ghostSerial_;
        }
    } else if (u.ghost.size() != cells || u.ghostVersion != u.docVersion || u.ghostFrame != u.sel.frame ||
               u.ghostLayer != u.sel.layer || u.ghostY != u.sel.sliceY) {
        u.ghost = voxel_ghost_slice(doc, u.sel.frame, u.sel.layer, u.sel.sliceY);
        u.ghostVersion = u.docVersion;
        u.ghostFrame = u.sel.frame;
        u.ghostLayer = u.sel.layer;
        u.ghostY = u.sel.sliceY;
        ++ghostSerial_;
    }
    const SliceKey key{u.docVersion, ghostSerial_, u.sel.frame, u.sel.layer, u.sel.sliceY, u.stroke.active()};
    if (slice_.width() != sx || slice_.height() != sz) {
        slice_.resize(sx, sz);
        sliceImage_.width = sx;
        sliceImage_.height = sz;
        sliceImage_.rgba.assign(cells * 4, 0);
        sliceKey_ = {};
    }
    const bool stroke = u.stroke.active() && u.stroke.cells().size() > 0 && u.sel.sliceY == u.ghostY;
    if (!(key == sliceKey_)) {
        sliceKey_ = key;
        composeRow_ = 0;
        painted_ = 0;
    }
    const VoxelGrid& grid = doc.grid(static_cast<std::size_t>(u.sel.frame), static_cast<std::size_t>(u.sel.layer));
    const auto paint = [&](int x, int z, int value) {
        float dim = 1.0f;
        const std::size_t at = static_cast<std::size_t>(x) + static_cast<std::size_t>(sx) * static_cast<std::size_t>(z);
        if (value == 0) {
            value = static_cast<int>(u.ghost[at]);
            dim = 0.35f;
        }
        const VoxelColor c = value == 0 ? kEmpty : over(doc.palette[static_cast<std::size_t>(value)], dim);
        std::uint8_t* out = sliceImage_.rgba.data() + at * 4;
        out[0] = c.r;
        out[1] = c.g;
        out[2] = c.b;
        out[3] = 255;
    };
    if (composeRow_ < sz) {
        const int rows = static_cast<int>(std::max<std::size_t>(1, kComposeCells / static_cast<std::size_t>(sx)));
        const int end = std::min(sz, composeRow_ + rows);
        for (int z = composeRow_; z < end; ++z)
            for (int x = 0; x < sx; ++x) paint(x, z, int(grid.get(x, u.sel.sliceY, z)));
        slice_.mark({0, composeRow_, sx, end - composeRow_});
        composeRow_ = end;
    }
    // What the stroke wrote over the file, the new cells of it only.
    if (stroke) {
        const std::vector<VoxelStrokeCell>& drawn = u.stroke.cells();
        for (std::size_t i = painted_; i < drawn.size(); ++i) {
            const VoxelStrokeCell& c = drawn[i];
            if (c.y != u.sel.sliceY || c.z >= composeRow_) continue;
            paint(c.x, c.z, int(c.color));
            slice_.mark({c.x, c.z, 1, 1});
        }
        painted_ = composeRow_ >= sz ? drawn.size() : 0;
    }
    if (slice_.pending()) slice_.upload(sliceImage_, kComposeCells);
    if (composeRow_ < sz || slice_.pending()) ui.wake_in(0.008);
}

}  // namespace fa::editor
