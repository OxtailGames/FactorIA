// The side column of the Model panel, the rest of it: the brush and the layers of Paint, the outline tool, the
// comparison with a reference picture and the two models before and after.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <utility>

#include "fa/core/strings.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/tooling/model_paint.h"
#include "inspector_model.h"
#include "modeler_panel.h"
#include "modeler_panel_ui.h"
#include "project_browser_model.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;
using model_ui::button_of;
using model_ui::line;
using model_ui::note;
using model_ui::section;
using model_ui::toned;
using model_ui::wide;

namespace {

constexpr double kGridSteps[] = {0, 0.01, 0.05, 0.1, 0.25, 0.5, 1};
constexpr int kGridStepCount = static_cast<int>(sizeof kGridSteps / sizeof kGridSteps[0]);

toolui::Layout filling() {
    toolui::Layout l;
    l.grow = 1.0f;
    l.shrink = 1.0f;
    l.minWidth = 0.0f;
    return l;
}

std::string percent_text(double v) { return std::format("{:.0f}%", v * 100.0); }
std::string percent_text1(double v) { return std::format("{:.1f}%", v * 100.0); }

double number_or(const Json& j, const char* key, double fallback) {
    if (!j.is_object()) return fallback;
    const auto it = j.find(key);
    return it != j.end() && it->is_number() ? it->get<double>() : fallback;
}

// "#rrggbb" from the result's `colors`, or `fallback`.
Color colour_of(const Json& result, const char* name, Color fallback) {
    if (!result.is_object() || !result.contains("colors") || !result["colors"].is_object()) return fallback;
    const Json& c = result["colors"];
    if (!c.contains(name) || !c[name].is_string()) return fallback;
    const std::string s = c[name].get<std::string>();
    unsigned r = 0, g = 0, b = 0;
    if (s.size() != 7 || s[0] != '#' || std::sscanf(s.c_str() + 1, "%2x%2x%2x", &r, &g, &b) != 3) return fallback;
    return Color(static_cast<float>(r & 255) / 255.0f, static_cast<float>(g & 255) / 255.0f,
                 static_cast<float>(b & 255) / 255.0f);
}

bool model_file(std::string_view path) {
    return ends_with(path, ".glb") || ends_with(path, ".gltf") || ends_with(path, ".model.json");
}

std::vector<toolui::DropOption> numbered(std::initializer_list<toolui::TextKey> names) {
    std::vector<toolui::DropOption> out;
    out.reserve(names.size());
    for (const toolui::TextKey name : names) {
        toolui::DropOption o;
        o.key = std::to_string(out.size());
        o.name = name;
        out.push_back(std::move(o));
    }
    return out;
}

int index_in(const std::string& key, int count, int fallback) {
    if (key.size() != 1 || key[0] < '0' || key[0] >= '0' + count) return fallback;
    return key[0] - '0';
}

// A box of one colour of a legend.
void swatch(Ui& ui, std::string_view key, Color colour, const Text& name) {
    auto patch = std::make_shared<toolui::Canvas>();
    const float side = std::round(12.0f * ui.scale());
    patch->width = patch->height = side;
    patch->checkers.push_back({{0, 0, side, side}, side + 1.0f, colour, colour});
    toolui::NodeDesc d;
    d.kind = "canvas";
    d.role = toolui::Role::Image;
    d.name = name;
    d.layout.width = 12.0f;
    d.layout.height = 12.0f;
    d.layout.shrink = 0.0f;
    d.canvas = std::move(patch);
    ui.leaf(key, d);
}

// A project file typed, dropped from the Project panel or picked from the list: the box and the list button.
struct PickedPath {
    bool changed = false;
    std::string value;
};

template <class Takes>
PickedPath path_field(Ui& ui, std::string_view key, const Text& name, const std::string& value, std::string_view hint,
                      const Text& tooltip, bool enabled, const std::vector<toolui::DropOption>& options,
                      std::uint64_t revision, const Text& refused, const Takes& takes, std::string* boxNode,
                      std::string* pickNode) {
    PickedPath out{false, value};
    ui.row(key, line());
    const std::string box = ui.child_id("text");
    toolui::TextFieldProps p;
    p.name = name;
    p.value = value;
    p.placeholder = literal_text(std::string(hint));
    p.tooltip = tooltip;
    p.enabled = enabled;
    p.layout = filling();
    const toolui::TextFieldResult typed = toolui::text_field(ui, "text", p);
    if ((typed.changed || typed.committed) && typed.value != value) out = {true, typed.value};
    if (const toolui::DropHover over = ui.drop_target(box); over.data && over.data->kind == "asset") {
        const std::string path = over.data->data.is_string() ? over.data->data.get<std::string>() : std::string();
        if (enabled && takes(path)) {
            ui.drop_verdict(toolui::drop_accept());
            if (over.dropped) out = {true, path};
        } else {
            ui.drop_verdict(toolui::drop_refuse(refused));
        }
    }
    const std::string list = ui.child_id("pick");
    toolui::DropDownProps pick;
    pick.name = name;
    pick.options = options;
    pick.revision = revision;
    pick.value = "";
    pick.enabled = enabled;
    pick.layout = wide(32.0f);
    const toolui::DropDownResult chosen = toolui::drop_down(ui, "pick", pick);
    if (chosen.changed && !chosen.value.empty() && chosen.value != out.value) out = {true, chosen.value};
    ui.close();
    if (boxNode) *boxNode = box;
    if (pickNode) *pickNode = list;
    return out;
}

}  // namespace

// --------------------------------------------------------------------------------------------------------------- paint --

void ModelPanel::paint_section(Ui& ui, const ModelPanelHost& host) {
    toolui::SectionProps head;
    head.name = "editor.model.paint_section"_k;
    section(ui, "paint", head, nullptr, [&] { paint_controls(ui, host, host.model->path()); });
}

void ModelPanel::declare_paint(Ui& ui, const ModelPanelHost& host, const std::string& doc) {
    nodes_.clear();
    refresh_options(host.files());
    if (doc != shownPath_) {
        shownPath_ = doc;
        ++serial_;
    }
    paint_controls(ui, host, doc);
}

void ModelPanel::paint_controls(Ui& ui, const ModelPanelHost& host, const std::string& doc) {
    ModelPaintTool& t = host.paint();
    ModelPaintSettings& s = t.settings;
    const bool canEdit = host.editing();
    ui.column("brush", toolui::Layout{});
    ui.edit_target(doc + "#paint" + std::to_string(serial_));
    const bool here = t.session() && t.session()->path() == doc;
    if (!t.error().empty()) {
        toned(ui, "error", literal_text(t.error()), toolui::ColorRole::Danger);
        if (toolui::button(ui, "again", button_of("editor.model.paint_again"_k, true, "editor.model.paint_again_tip"_k))
                .clicked) {
            t.invalidate();
            ui.invalidate();
        }
    } else if (t.pending() || t.writing()) {
        toned(ui, "state", "editor.model.painting"_k, toolui::ColorRole::Text);
    } else if (!here || t.loading()) {
        toned(ui, "state", "editor.model.paint_preparing"_k, toolui::ColorRole::Text);
    } else if (!t.session()->textured()) {
        note(ui, "state", "editor.model.paint_first"_k);
    }
    if (!t.message().empty()) toned(ui, "message", literal_text(t.message()), toolui::ColorRole::Text);

    const auto amount = [&](const char* key, const char* id, const Text& name, const Text& tooltip, float& value,
                            double lo, double hi, bool enabled) {
        ui.row(key, line());
        note(ui, "name", name);
        toolui::SliderProps p;
        p.name = name;
        p.value = static_cast<double>(value);
        p.min = lo;
        p.max = hi;
        p.decimals = lo > 0.0 ? 3 : 2;
        p.tooltip = tooltip;
        p.enabled = enabled;
        p.layout = filling();
        if (id) track(id, ui.child_id("value"));
        const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
        if (r.changed || r.committed) {
            value = static_cast<float>(std::clamp(r.value, lo, hi));
            ui.invalidate();
        }
        ui.close();
    };
    const auto box = [&](const char* key, const char* id, const Text& name, const Text& tooltip, bool& value) {
        toolui::CheckboxProps p;
        p.name = name;
        p.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        p.tooltip = tooltip;
        p.enabled = canEdit;
        if (id) track(id, ui.child_id(key));
        const toolui::CheckResult r = toolui::checkbox(ui, key, p);
        if (r.changed) {
            value = r.checked;
            ui.invalidate();
        }
        return r.changed;
    };
    const auto toggle = [&](const char* key, const char* id, const Text& name, const Text& tooltip, bool on) {
        toolui::ButtonProps p = button_of(name, canEdit, tooltip);
        p.style = toolui::ButtonStyle::Toggle;
        p.on = on;
        track(id, ui.child_id(key));
        const bool clicked = toolui::button(ui, key, p).clicked;
        if (clicked) ui.invalidate();
        return clicked;
    };

    amount("radius", "mod:paint:radius", "editor.model.paint_radius"_k, "editor.model.paint_radius_tip"_k, s.radius,
           0.002, 2.0, canEdit);
    amount("hardness", nullptr, "editor.model.paint_hardness"_k, "editor.model.paint_hardness_tip"_k, s.hardness, 0.0,
           1.0, canEdit);
    amount("opacity", nullptr, "editor.model.paint_opacity"_k, "editor.model.paint_opacity_tip"_k, s.opacity, 0.0, 1.0,
           canEdit);
    ui.row("tools", line());
    box("erase", "mod:paint:erase", "editor.model.paint_eraser"_k, "editor.model.paint_eraser_tip"_k, s.erase);
    if (toggle("pick", "mod:paint:pick", "editor.model.paint_pick"_k, "editor.model.paint_pick_tip"_k, u_.paintPicking))
        u_.paintPicking = !u_.paintPicking;
    ui.close();

    // ---- what it paints
    static constexpr toolui::TextKey kChannels[] = {"editor.model.channel_base"_k, "editor.model.channel_roughness"_k,
                                                    "editor.model.channel_metal"_k, "editor.model.channel_height"_k,
                                                    "editor.model.channel_emission"_k};
    static_assert(sizeof kChannels / sizeof kChannels[0] == kPaintChannels.size());
    note(ui, "channels", "editor.model.paint_channels"_k);
    for (std::size_t i = 0; i < kPaintChannels.size(); ++i) {
        const PaintChannel c = kPaintChannels[i];
        const std::string channel = paint_channel_name(c);
        ui.row("channel_" + channel, line());
        toolui::CheckboxProps on;
        on.name = kChannels[i];
        on.value = s.on[i] ? toolui::CheckState::On : toolui::CheckState::Off;
        on.tooltip = "editor.model.paint_channel_tip"_k;
        on.enabled = canEdit;
        on.layout = wide(110.0f);
        track("mod:paint:on:" + channel, ui.child_id("on"));
        const toolui::CheckResult checked = toolui::checkbox(ui, "on", on);
        if (checked.changed) {
            s.on[i] = checked.checked;
            ui.invalidate();
        }
        const bool used = canEdit && s.on[i] && !s.erase;
        if (paint_channel_is_grey(c)) {
            float& value = s.grey_value(c);
            toolui::SliderProps p;
            p.name = kChannels[i];
            p.value = static_cast<double>(value);
            p.min = 0.0;
            p.max = 1.0;
            p.decimals = 2;
            p.enabled = used;
            p.layout = filling();
            const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
            if (r.changed || r.committed) value = static_cast<float>(std::clamp(r.value, 0.0, 1.0));
        } else {
            std::array<float, 3>& colour = c == PaintChannel::Base ? s.baseColor : s.emissionColor;
            toolui::ColorFieldProps p;
            p.name = kChannels[i];
            p.value = Color(colour[0], colour[1], colour[2]);
            p.alpha = false;
            p.dropper = host.dropper;
            p.enabled = used;
            const toolui::ColorFieldResult r = toolui::color_field(ui, "value", p);
            if (r.changed || r.committed || r.cancelled) colour = {r.value.r, r.value.g, r.value.b};
        }
        ui.close();
    }

    ui.row("symmetry", line());
    note(ui, "name", "editor.model.paint_symmetry"_k);
    box("x", "mod:paint:mirror_x", "editor.model.axis_x"_k, "editor.model.mirror_x_tip"_k, s.mirrorX);
    box("y", "mod:paint:mirror_y", "editor.model.axis_y"_k, "editor.model.mirror_y_tip"_k, s.mirrorY);
    box("z", "mod:paint:mirror_z", "editor.model.axis_z"_k, "editor.model.mirror_z_tip"_k, s.mirrorZ);
    ui.close();

    // ---- the stencil
    if (box("stencil", "mod:paint:stencil", "editor.model.stencil"_k, "editor.model.stencil_tip"_k, s.stencil) &&
        !s.stencil)
        u_.paintPlacing = false;
    if (s.stencil) {
        std::string boxNode;
        const PickedPath picked = path_field(
            ui, "stencil_image", "editor.model.stencil_image"_k, s.stencilImage, "assets/logo.png",
            "editor.model.stencil_image_tip"_k, canEdit, pictureOptions_, filesRevision_,
            "editor.model.takes_picture"_k, [](const std::string& path) { return asset_file_matches("texture", path); },
            &boxNode, nullptr);
        track("mod:paint:stencil_image", boxNode);
        if (picked.changed) {
            s.stencilImage = picked.value;
            ui.invalidate();
        }
        amount("size", nullptr, "editor.model.stencil_size"_k, "editor.model.stencil_size_tip"_k, s.stencilSize, 0.01,
               5.0, canEdit);
        amount("rotation", nullptr, "editor.model.stencil_rotation"_k, "editor.model.stencil_rotation_tip"_k,
               s.stencilRotation, -180.0, 180.0, canEdit);
        box("tint", nullptr, "editor.model.stencil_tint"_k, "editor.model.stencil_tint_tip"_k, s.stencilTint);
        ui.row("stamping", line());
        if (toggle("place", "mod:paint:place", "editor.model.stencil_place"_k, "editor.model.stencil_place_tip"_k,
                   u_.paintPlacing))
            u_.paintPlacing = !u_.paintPlacing;
        const bool canStamp = canEdit && s.stencilPlaced && !s.stencilImage.empty() && t.ready();
        toolui::ButtonProps stamping =
            button_of("editor.model.stencil_stamp"_k, canStamp, "editor.model.stencil_stamp_tip"_k);
        if (u_.overwriteBaked) stamping.style = toolui::ButtonStyle::Danger;
        // over a .glb the model did not write it replaces a file: a name of its own, which agents do not press
        track(u_.overwriteBaked ? "mod:paint:stamp-over" : "mod:paint:stamp", ui.child_id("stamp"));
        if (toolui::button(ui, "stamp", stamping).clicked) {
            host.painted(t.stamp());
            ui.invalidate();
        }
        ui.close();
        if (!s.stencilPlaced) note(ui, "unplaced", "editor.model.stencil_unplaced"_k);
    }

    paint_layers(ui, host, doc);

    toolui::CheckboxProps foreign;
    foreign.name = "editor.model.overwrite"_k;
    foreign.value = u_.overwriteBaked ? toolui::CheckState::On : toolui::CheckState::Off;
    foreign.tooltip = "editor.model.paint_overwrite_tip"_k;
    foreign.enabled = canEdit;
    const toolui::CheckResult r = toolui::checkbox(ui, "foreign", foreign);
    if (r.changed) {
        u_.overwriteBaked = r.checked;
        ui.invalidate();
    }
    ui.close();
}

void ModelPanel::paint_layers(Ui& ui, const ModelPanelHost& host, const std::string& doc) {
    ModelPaintTool& t = host.paint();
    ModelPaintSettings& s = t.settings;
    note(ui, "layers", "editor.model.paint_layers"_k);
    if (!t.session() || t.session()->path() != doc) {
        note(ui, "no_layers", literal_text("..."));
        return;
    }
    // A copy: a command replaces the session and its list.
    const std::vector<PaintSessionLayer> layers = t.session()->layers();
    const auto named = [&](const std::string& name) {
        return std::find_if(layers.begin(), layers.end(), [&](const PaintSessionLayer& l) { return l.name == name; });
    };
    const bool idle = host.editing() && !host.baking() && t.ready() && !t.writing();
    if (t.ready() && !u_.paintAdding.empty()) {  // written, or refused: then the name stays to be tried again
        if (named(u_.paintAdding) != layers.end()) {
            s.layer = u_.paintAdding;
            if (u_.paintNewLayer == u_.paintAdding) u_.paintNewLayer.clear();
        }
        u_.paintAdding.clear();
    }
    // (while the session is read again its list is the old one: a layer just added is not in it yet)
    if (t.ready() && named(s.layer) == layers.end() && !layers.empty()) s.layer = layers.back().name;
    const auto edit = [&](Json args) {
        const ModelPaintOutcome out = t.layer_edit(std::move(args));
        host.painted(out);
        ui.invalidate();
        return out.ok;
    };
    ui.column("layer_list", toolui::Layout{});
    for (std::size_t i = layers.size(); i-- > 0;) {  // the top layer first
        const PaintSessionLayer& l = layers[i];
        toolui::ButtonProps p = button_of(literal_text(
            std::format("{}  ({}{:.0f}%, {})", l.name,
                        l.visible ? std::string() : ui.strings().resolve("editor.modeler_panel_more.say.layerHidden"_k),
                        l.opacity * 100, l.blend)));
        p.style = toolui::ButtonStyle::Toggle;
        p.on = l.name == s.layer;
        p.enabled = host.editing();
        track("mod:paint:layer:" + l.name, ui.child_id(l.name));
        if (toolui::button(ui, l.name, p).clicked) {
            s.layer = l.name;
            u_.paintRemove.clear();
            ui.invalidate();
        }
    }
    ui.close();

    ui.row("add", line());
    toolui::TextFieldProps name;
    name.name = "editor.model.paint_new_layer"_k;
    name.placeholder = "editor.model.paint_new_layer"_k;
    name.value = u_.paintNewLayer;
    name.enabled = idle;
    name.layout = filling();
    track("mod:paint:new_layer", ui.child_id("name"));
    const toolui::TextFieldResult typed = toolui::text_field(ui, "name", name);
    if (typed.changed || typed.committed) u_.paintNewLayer = typed.value;
    track("mod:paint:add_layer", ui.child_id("add"));
    if (toolui::button(ui, "add",
                       button_of("editor.model.paint_add_layer"_k, idle, "editor.model.paint_add_layer_tip"_k))
            .clicked &&
        !u_.paintNewLayer.empty()) {
        const std::string added = u_.paintNewLayer;
        if (edit(Json::object({{"op", "add"}, {"layer", added}}))) {
            u_.paintAdding = added;
        }
        ui.close();
        return;  // the list above is the old one
    }
    ui.close();

    const auto picked = named(s.layer);
    if (picked == layers.end()) return;
    const int index = static_cast<int>(picked - layers.begin());
    const int count = static_cast<int>(layers.size());
    const std::string layer = picked->name;
    ui.column("picked", toolui::Layout{});
    ui.edit_target(doc + "#layer/" + layer);
    ui.row("order", line());
    if (toolui::button(ui, "up",
                       button_of("editor.model.paint_up"_k, idle && index + 1 < count, "editor.model.paint_up_tip"_k))
            .clicked)
        edit(Json::object({{"op", "order"}, {"layer", layer}, {"index", index + 1}}));
    if (toolui::button(ui, "down",
                       button_of("editor.model.paint_down"_k, idle && index > 0, "editor.model.paint_down_tip"_k))
            .clicked)
        edit(Json::object({{"op", "order"}, {"layer", layer}, {"index", index - 1}}));
    track("mod:paint:fill", ui.child_id("fill"));
    if (toolui::button(ui, "fill", button_of("editor.model.paint_fill"_k, idle, "editor.model.paint_fill_tip"_k))
            .clicked) {
        const Json brush = s.brush_args();
        Json args = Json::object({{"op", "fill"}, {"layer", layer}, {"opacity", s.opacity}});
        for (const char* key : {"paint", "erase"})
            if (brush.contains(key)) args[key] = brush[key];
        edit(std::move(args));
    }
    track("mod:paint:remove", ui.child_id("remove"));
    if (toolui::button(ui, "remove", button_of("editor.model.paint_remove"_k, idle, "editor.model.paint_remove_tip"_k))
            .clicked) {
        u_.paintRemove = layer;
        ui.invalidate();
    }
    ui.close();
    if (u_.paintRemove == layer) {
        note(ui, "ask", Text("editor.model.paint_remove_ask"_k, Json{{"layer", layer}}));
        ui.row("answer", line());
        toolui::ButtonProps yes = button_of("editor.model.paint_remove_yes"_k, idle);
        yes.style = toolui::ButtonStyle::Danger;
        track("mod:paint:remove_yes", ui.child_id("yes"));
        if (toolui::button(ui, "yes", yes).clicked) {
            u_.paintRemove.clear();
            edit(Json::object({{"op", "remove"}, {"layer", layer}}));
        }
        if (toolui::button(ui, "keep", button_of("editor.model.paint_keep"_k)).clicked) {
            u_.paintRemove.clear();
            ui.invalidate();
        }
        ui.close();
    }
    // The slider writes when it is let go: one command and one undo step per change.
    if (u_.paintLayerName != layer || !u_.paintLayerEditing) {
        u_.paintLayerName = layer;
        u_.paintLayerOpacity = picked->opacity;
    }
    ui.row("layer_opacity", line());
    note(ui, "name", "editor.model.paint_layer_opacity"_k);
    toolui::SliderProps opacity;
    opacity.name = "editor.model.paint_layer_opacity"_k;
    opacity.value = static_cast<double>(u_.paintLayerOpacity);
    opacity.min = 0.0;
    opacity.max = 1.0;
    opacity.decimals = 2;
    opacity.enabled = idle;
    opacity.layout = filling();
    const toolui::NumberFieldResult r = toolui::slider(ui, "value", opacity);
    ui.close();
    ui.row("layer_blend", line());
    note(ui, "name", "editor.model.paint_blend"_k);
    std::vector<toolui::DropOption> modes;
    for (const std::string& mode : image_blend_names()) {
        toolui::DropOption o;
        o.key = mode;
        o.name = literal_text(mode);
        modes.push_back(std::move(o));
    }
    toolui::DropDownProps blend;
    blend.name = "editor.model.paint_blend"_k;
    blend.options = modes;
    blend.value = picked->blend;
    blend.enabled = idle;
    const toolui::DropDownResult mode = toolui::drop_down(ui, "value", blend);
    ui.close();
    ui.close();
    if (r.cancelled) {
        u_.paintLayerEditing = false;
        ui.invalidate();
    } else if (r.committed) {
        u_.paintLayerEditing = false;
        u_.paintLayerOpacity = static_cast<float>(std::clamp(r.value, 0.0, 1.0));
        edit(Json::object({{"op", "opacity"}, {"layer", layer}, {"opacity", u_.paintLayerOpacity}}));
    } else if (r.changed) {
        u_.paintLayerEditing = true;
        u_.paintLayerOpacity = static_cast<float>(std::clamp(r.value, 0.0, 1.0));
        ui.invalidate();
    } else if (mode.changed && mode.value != picked->blend) {
        edit(Json::object({{"op", "blend"}, {"layer", layer}, {"blend", mode.value}}));
    }
}

// ------------------------------------------------------------------------------------------------------------- outline --

void ModelPanel::outline_section(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    ModelerUi::Outline& d = u_.outline;
    OutlineDraw& t = d.tool;
    const bool canEdit = can_edit(host);
    toolui::SectionProps head;
    head.name = "editor.model.outline"_k;
    section(ui, "outline", head, nullptr, [&] {
        std::optional<OutlineWrite> write;
        ui.row("view", line());
        note(ui, "name", "editor.model.outline_view"_k);
        const std::vector<toolui::DropOption> views =
            numbered({"editor.model.view_front"_k, "editor.model.view_side"_k, "editor.model.view_top"_k});
        const int view = static_cast<int>(t.drawing() && !t.drawing_hole() ? t.draft_view() : d.view);
        toolui::DropDownProps from;
        from.name = "editor.model.outline_view"_k;
        from.options = views;
        from.value = std::to_string(view);
        from.tooltip = "editor.model.outline_view_tip"_k;
        from.enabled = !t.drawing() && !t.pressed();
        track("mod:outline:view", ui.child_id("value"));
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "value", from);
        if (chosen.changed) {
            d.view = static_cast<OutlineView>(index_in(chosen.value, 3, view));
            ui.invalidate();
        }
        ui.close();
        ui.row("grid", line());
        note(ui, "name", "editor.model.outline_grid"_k);
        const std::vector<toolui::DropOption> steps = numbered(
            {"editor.model.grid_off"_k, "editor.model.grid_1"_k, "editor.model.grid_5"_k, "editor.model.grid_10"_k,
             "editor.model.grid_25"_k, "editor.model.grid_50"_k, "editor.model.grid_100"_k});
        d.step = std::clamp(d.step, 0, kGridStepCount - 1);
        toolui::DropDownProps grid;
        grid.name = "editor.model.outline_grid"_k;
        grid.options = steps;
        grid.value = std::to_string(d.step);
        grid.tooltip = "editor.model.outline_grid_tip"_k;
        track("mod:outline:grid", ui.child_id("value"));
        const toolui::DropDownResult step = toolui::drop_down(ui, "value", grid);
        if (step.changed) {
            d.step = index_in(step.value, kGridStepCount, d.step);
            ui.invalidate();
        }
        ui.close();

        const auto press = [&](const char* key, const char* id, const Text& name, const Text& tooltip, bool enabled) {
            track(id, ui.child_id(key));
            const bool clicked = toolui::button(ui, key, button_of(name, enabled, tooltip)).clicked;
            if (clicked) ui.invalidate();
            return clicked;
        };
        ui.row("drawing", line());
        if (press("frame", "mod:outline:frame", "editor.model.outline_frame"_k, "editor.model.outline_frame_tip"_k,
                  true))
            d.framedView = -1;
        if (press("close", "mod:outline:close", "editor.model.outline_close"_k, "editor.model.outline_close_tip"_k,
                  canEdit && t.draft().size() >= 3))
            write = t.close();
        if (press("cancel", "mod:outline:cancel", "editor.model.cancel"_k, "editor.model.outline_cancel_tip"_k,
                  t.drawing()))
            t.cancel();
        ui.close();
        ui.row("node", line());
        if (press("new", "mod:outline:new", "editor.model.outline_new"_k, "editor.model.outline_new_tip"_k,
                  t.editing() && !t.drawing())) {
            u_.selected.clear();
            d.keepFrame = true;
        }
        const bool canHole = canEdit && t.editing() && !t.drawing() && !t.knob_points();
        if (press("hole", "mod:outline:hole", "editor.model.outline_hole"_k, "editor.model.outline_hole_tip"_k,
                  canHole))
            t.start_hole();
        if (press("remove_hole", "mod:outline:remove_hole", "editor.model.outline_remove_hole"_k,
                  "editor.model.outline_remove_hole_tip"_k, canHole && t.picked() && t.picked()->loop > 0))
            write = t.remove_hole();
        ui.close();
        note(ui, "how", "editor.model.outline_how"_k);
        if (write) outline_write(host, *write);
        (void)m;
    });
}

// ------------------------------------------------------------------------------------------------------------- compare --

void ModelPanel::compare_section(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    u_.compareShown = false;
    if (diffSerial_ != u_.compareDiffSerial) {
        diffSerial_ = u_.compareDiffSerial;
        diff_.drop();
        if (u_.compareDiff && !u_.compareDiff->rgba.empty()) diff_.show(*u_.compareDiff);
    }
    toolui::SectionProps head;
    head.name = "editor.model.compare"_k;
    head.tooltip = "editor.model.compare_tip"_k;
    const std::string header = section(ui, "compare", head, &u_.compareOpen, [&] {
        ModelerUi::CompareChoice& choice = u_.compareChoice[m.path()];
        choice.view = std::clamp(choice.view, 0, kModelCompareViewCount - 1);
        const bool running = u_.compareRunning;
        ui.column("choice", toolui::Layout{});
        ui.edit_target(m.path() + "#compare" + std::to_string(serial_));
        note(ui, "reference", "editor.model.compare_reference"_k);
        std::string boxNode, pickNode;
        const PickedPath picked = path_field(
            ui, "image", "editor.model.compare_reference"_k, choice.image, "references/door.png",
            "editor.model.compare_image_tip"_k, !running, pictureOptions_, filesRevision_,
            "editor.model.takes_picture"_k, [](const std::string& path) { return asset_file_matches("texture", path); },
            &boxNode, &pickNode);
        track("mod:compare:image", boxNode);
        track("mod:compare:pick", pickNode);
        if (picked.changed) {
            choice.image = picked.value;
            ui.invalidate();
        }
        ui.row("from", line());
        note(ui, "name", "editor.model.compare_from"_k);
        const std::vector<toolui::DropOption> views =
            numbered({"editor.model.cmp_front"_k, "editor.model.cmp_back"_k, "editor.model.cmp_left"_k,
                      "editor.model.cmp_right"_k, "editor.model.cmp_three_quarter"_k, "editor.model.cmp_top"_k});
        toolui::DropDownProps from;
        from.name = "editor.model.compare_from"_k;
        from.options = views;
        from.value = std::to_string(choice.view);
        from.tooltip = "editor.model.compare_from_tip"_k;
        from.enabled = !running;
        track("mod:compare:view", ui.child_id("value"));
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "value", from);
        if (chosen.changed) {
            choice.view = index_in(chosen.value, kModelCompareViewCount, choice.view);
            ui.invalidate();
        }
        ui.close();
        ui.row("run", line());
        if (running) {
            track("mod:compare:cancel", ui.child_id("cancel"));
            if (toolui::button(ui, "cancel", button_of("editor.model.cancel"_k)).clicked) {
                host.cancelCompare();
                ui.invalidate();
            }
            track("mod:compare:running", ui.child_id("what"));
            note(ui, "what", Text("editor.model.comparing"_k, Json{{"seconds", std::floor(host.compareSeconds())}}));
        } else {
            const bool can = m.valid() && !choice.image.empty();
            track("mod:compare:run", ui.child_id("go"));
            if (toolui::button(ui, "go",
                               button_of("editor.model.compare_run"_k, can,
                                         choice.image.empty() ? Text("editor.model.compare_run_none"_k)
                                                              : Text("editor.model.compare_run_tip"_k)))
                    .clicked) {
                host.startCompare();
                ui.invalidate();
            }
        }
        ui.close();
        ui.close();

        // ---- what came back, only for the document it was made for
        if (u_.compareDoc != m.path()) return;
        if (running) {
            note(ui, "doing", literal_text(u_.compareMessage));
            return;
        }
        if (!u_.compareMessage.empty()) {
            track("mod:compare:message", ui.child_id("said"));
            toned(ui, "said", literal_text(u_.compareMessage),
                  u_.compareBad ? toolui::ColorRole::Danger : toolui::ColorRole::Text);
        }
        const Json& r = u_.compareResult;
        if (!r.is_object() || r.empty()) return;
        // The command's own English: the same words the Console shows.
        note(ui, "what",
             toolui::Text("editor.modeler_panel_more.say.vsSeenFrom"_k, Json{{"compareDoc", u_.compareDoc},
                                                                             {"compareImage", u_.compareImage},
                                                                             {"compareView", u_.compareView}}));
        if (m.doc_revision() != u_.compareRev) {
            track("mod:compare:stale", ui.child_id("stale"));
            toned(ui, "stale", "editor.model.compare_stale"_k, toolui::ColorRole::Text);
        }
        const auto row = [&](const std::string& key, const Text& label, const Text& value, const Text& tooltip,
                             const std::string& id) {
            ui.row(key, line());
            toolui::LabelProps name;
            name.text = label;
            name.tooltip = tooltip;
            name.dim = true;
            toolui::label(ui, "name", name);
            toolui::LabelProps said;
            said.text = value;
            said.tooltip = tooltip;
            said.wrap = true;
            said.layout = filling();
            track(id, ui.child_id("value"));
            toolui::label(ui, "value", said);
            ui.close();
        };
        if (!r.value("complete", false)) {
            track("mod:compare:incomplete", ui.child_id("incomplete"));
            const std::string reason = r.value("reason", std::string("the silhouettes could not be compared."));
            toned(ui, "incomplete", Text("editor.model.compare_not_measured"_k, Json{{"reason", reason}}),
                  toolui::ColorRole::Danger);
        } else {
            const Json none = Json::object();
            const Json& sil = r.contains("silhouette") && r["silhouette"].is_object() ? r["silhouette"] : none;
            const Json& con = r.contains("contour") && r["contour"].is_object() ? r["contour"] : none;
            const auto share = [&](const char* key, const Text& label, const Text& tooltip) {
                row(key, label, literal_text(percent_text(number_or(sil, key, 0))), tooltip,
                    std::string("mod:compare:") + key);
            };
            share("overlap", "editor.model.cmp_overlap"_k, "editor.model.cmp_overlap_tip"_k);
            share("modelOnly", "editor.model.cmp_model_only"_k, "editor.model.cmp_model_only_tip"_k);
            share("referenceOnly", "editor.model.cmp_reference_only"_k, "editor.model.cmp_reference_only_tip"_k);
            const auto distance = [&](const char* key, const Text& label, const Text& tooltip) {
                row(key, label,
                    Text("editor.model.cmp_of_height"_k, Json{{"share", percent_text1(number_or(con, key, 0))}}),
                    tooltip, std::string("mod:compare:") + key);
            };
            distance("meanDistance", "editor.model.cmp_mean"_k, "editor.model.cmp_mean_tip"_k);
            distance("maxDistance", "editor.model.cmp_worst"_k, "editor.model.cmp_worst_tip"_k);
            if (r.contains("regions") && r["regions"].is_array()) {
                std::size_t i = 0;
                for (const Json& g : r["regions"]) {
                    if (!g.is_object()) continue;
                    const std::string name = g.value("name", std::string("?"));
                    const std::string span = std::format("{} ({:.0f}-{:.0f}%)", name, number_or(g, "from", 0) * 100.0,
                                                         number_or(g, "to", 1) * 100.0);
                    const Text value =
                        g.value("measured", false)
                            ? Text("editor.model.cmp_region"_k,
                                   Json{{"overlap", percent_text(number_or(g, "overlap", 0))},
                                        {"angle",
                                         std::llround(std::clamp(number_or(g, "contourAngleDeg", 0), 0.0, 360.0))}})
                            : Text("editor.model.compare_not_measured"_k,
                                   Json{{"reason",
                                         g.value("reason", std::string("neither silhouette has a pixel in this "
                                                                       "band."))}});
                    row("region" + std::to_string(i++), literal_text(span), value, "editor.model.cmp_region_tip"_k,
                        "mod:compare:region:" + name);
                }
            }
        }
        // The legend of the picture's three colours.
        ui.row("colours", line());
        track("mod:compare:legend", ui.child_id("model"));
        swatch(ui, "model", colour_of(r, "modelOnly", Color(1.0f, 0.57f, 0.12f)), "editor.model.cmp_model_only"_k);
        note(ui, "model_text", "editor.model.cmp_model_only"_k);
        swatch(ui, "reference", colour_of(r, "referenceOnly", Color(0.24f, 0.59f, 1.0f)),
               "editor.model.cmp_reference_only"_k);
        note(ui, "reference_text", "editor.model.cmp_reference_only"_k);
        swatch(ui, "both", colour_of(r, "both", Color(0.80f, 0.82f, 0.84f)), "editor.model.cmp_both"_k);
        note(ui, "both_text", "editor.model.cmp_both"_k);
        ui.close();
        if (diff_.texture) {
            const float w = std::min(static_cast<float>(diff_.width), narrow_ ? 260.0f : 280.0f);
            const float h = std::round(w * static_cast<float>(diff_.height) / static_cast<float>(diff_.width));
            auto picture = std::make_shared<toolui::Canvas>();
            picture->width = std::round(w * ui.scale());
            picture->height = std::round(h * ui.scale());
            toolui::CanvasImage image;
            image.rect = {0, 0, picture->width, picture->height};
            image.view = diff_.view();
            picture->images.push_back(image);
            toolui::NodeDesc desc;
            desc.kind = "canvas";
            desc.role = toolui::Role::Image;
            desc.name = "editor.model.compare_picture"_k;
            desc.tooltip = "editor.model.compare_picture_tip"_k;
            desc.input.hover = true;
            desc.layout.width = w;
            desc.layout.height = h;
            desc.layout.shrink = 0.0f;
            desc.canvas = std::move(picture);
            track("mod:compare:picture", ui.child_id("picture"));
            ui.leaf("picture", desc);
            u_.compareShown = true;
        }
        if (r.contains("nextSteps") && r["nextSteps"].is_array()) {
            std::size_t i = 0;
            for (const Json& step : r["nextSteps"]) {
                if (!step.is_string()) continue;
                const std::string said = step.get<std::string>();
                if (said.rfind("Pass `out`", 0) == 0) continue;  // the panel keeps no file
                note(ui, "next" + std::to_string(i++), literal_text("- " + said));
            }
        }
    });
    track("mod:compare", header);
}

// -------------------------------------------------------------------------------------------------------- before, after --

void ModelPanel::pair_section(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    toolui::SectionProps head;
    head.name = "editor.model.before_after"_k;
    section(ui, "pair", head, nullptr, [&] {
        const ModelFileLists& files = host.files();
        if (m.is_open()) {
            const std::string glb = m.baked_path();
            if (u_.compareButtonsFor != glb || u_.compareButtonsSeen != files.revision) {
                const auto there = [&](const std::string& path) {
                    return std::binary_search(files.models.begin(), files.models.end(), path);
                };
                u_.compareButtonsFor = glb;
                u_.compareButtonsSeen = files.revision;
                u_.haveCompareGlb = ends_with(glb, ".glb") && there(glb);
                u_.haveCompareLod = ends_with(glb, ".glb") && there(glb.substr(0, glb.size() - 4) + ".lod1.glb");
            }
            const bool haveGlb = m.valid() && u_.haveCompareGlb;
            const bool haveLod = m.valid() && u_.haveCompareLod;
            const auto beside = [&](const std::string& other) {
                open_pair(host, m.path(), other);
                host.pair().set_mode(m.view_mode());  // it opens in the mode this panel is looking in
                ui.invalidate();
            };
            ui.row("exports", line());
            track("mod:compare_glb", ui.child_id("glb"));
            if (toolui::button(ui, "glb",
                               button_of("editor.model.compare_glb"_k, haveGlb,
                                         haveGlb ? Text("editor.model.compare_glb_tip"_k)
                                                 : Text("editor.model.compare_glb_none"_k)))
                    .clicked)
                beside(glb);
            track("mod:compare_lod", ui.child_id("lod"));
            if (toolui::button(ui, "lod",
                               button_of("editor.model.compare_lod"_k, haveLod,
                                         haveLod ? Text("editor.model.compare_lod_tip"_k)
                                                 : Text("editor.model.compare_lod_none"_k)))
                    .clicked)
                beside(glb.substr(0, glb.size() - 4) + ".lod1.glb");
            ui.close();
        }
        const auto pick = [&](const char* key, const Text& name, std::string& value, const std::string& id) {
            note(ui, std::string(key) + "_name", name);
            std::string boxNode, pickNode;
            const PickedPath picked = path_field(
                ui, key, name, value, "assets/models/tree.glb", {}, true, modelOptions_, filesRevision_,
                "editor.model.takes_model"_k, [](const std::string& path) { return model_file(path); }, &boxNode,
                &pickNode);
            track(id + ":text", boxNode);
            track(id, pickNode);
            if (picked.changed) {
                value = picked.value;
                ui.invalidate();
            }
        };
        pick("before", "editor.model.before"_k, u_.pickBefore, "cmp:before");
        pick("after", "editor.model.after"_k, u_.pickAfter, "cmp:after");
        track("cmp:go", ui.child_id("go"));
        if (toolui::button(ui, "go",
                           button_of("editor.model.compare_run"_k, !u_.pickBefore.empty() && !u_.pickAfter.empty(),
                                     "editor.model.pair_go_tip"_k))
                .clicked) {
            const std::string before = u_.pickBefore, after = u_.pickAfter;
            open_pair(host, before, after);
            ui.invalidate();
        }
    });
}

}  // namespace fa::editor
