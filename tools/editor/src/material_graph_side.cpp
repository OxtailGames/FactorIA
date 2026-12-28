// The side column of the Graph panel: the material's preview, its params and textures, what is selected, the problems
// and the generated code (docs/editor/EDITOR_PANELS_WORLD.md, "Graph panel").
#include <algorithm>
#include <cmath>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/text.h"
#include "graph_preview.h"
#include "material_graph_internal.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::Text;
using toolui::Ui;

namespace {

constexpr float kSideWidth = 300.0f, kPictureSide = 256.0f, kRowGap = 4.0f, kCodeHeight = 260.0f;
constexpr std::size_t kMaxProblems = 40;
constexpr double kCompileWait = 0.02;  // between looks at a compile that is running

double rounded(double v) { return std::isfinite(v) ? std::round(v * 10000.0) / 10000.0 : 0.0; }

Text data(std::string s) { return toolui::literal_text(std::move(s)); }

toolui::Layout flow() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = toolui::Space::X4;
    row.align = toolui::Align::Center;
    row.wrap = true;
    row.shrink = 0.0f;
    return row;
}

toolui::Layout full() {
    toolui::Layout l;
    l.align = toolui::Align::Stretch;
    l.shrink = 0.0f;
    return l;
}

void line(Ui& ui, std::string_view key, const Text& text, bool dim = true) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = dim;
    p.wrap = true;
    p.layout.shrink = 0.0f;
    toolui::label(ui, key, p);
}

bool press(Ui& ui, std::string_view key, const Text& name, bool enabled = true, const Text& tooltip = {},
           const Text& reason = {}) {
    toolui::ButtonProps p;
    p.name = name;
    p.enabled = enabled;
    p.tooltip = tooltip;
    p.reason = reason;
    return toolui::button(ui, key, p).clicked;
}

bool toggle(Ui& ui, std::string_view key, const Text& name, bool on, const Text& tooltip = {}, bool enabled = true,
            const Text& reason = {}) {
    toolui::ButtonProps p;
    p.name = name;
    p.style = toolui::ButtonStyle::Toggle;
    p.on = on;
    p.tooltip = tooltip;
    p.enabled = enabled;
    p.reason = reason;
    return toolui::button(ui, key, p).clicked;
}

// A value of 1 to 4 numbers as the material writes it.
Json numbers(const std::array<double, 4>& v, int n) {
    if (n == 1) return Json(rounded(v[0]));
    Json out = Json::array();
    for (int i = 0; i < n; ++i) out.push_back(rounded(v[static_cast<std::size_t>(i)]));
    return out;
}

int param_components(const std::string& type) {
    if (type == "vec2") return 2;
    if (type == "vec3") return 3;
    if (type == "vec4" || type == "color") return 4;
    return 1;
}

}  // namespace

// ---- The preview's pictures -------------------------------------------------------------------------------------------

MaterialGraphPanel::PreviewTexture::~PreviewTexture() { drop(); }

void MaterialGraphPanel::PreviewTexture::drop() {
    if (texture) store->destroy(texture);
    texture = 0;
    width = height = 0;
    serial = 0;
}

std::uint32_t MaterialGraphPanel::PreviewTexture::show(const Image& image, std::uint64_t now) {
    if (image.empty() || image.width > 4096 || image.height > 4096 ||
        image.rgba.size() < std::size_t(image.width) * std::size_t(image.height) * 4)
        return 0;
    if (texture && (width != image.width || height != image.height)) drop();
    if (!texture) {
        texture = store->make(image.width, image.height);
        if (!texture) return 0;
        width = image.width;
        height = image.height;
        serial = now + 1;  // nothing is in it yet
    }
    if (serial != now) {
        serial = now;
        store->update(texture, 0, 0, width, height, image.rgba.data(), width * 4);
    }
    return store->view(texture);
}

// ---- Once a frame -----------------------------------------------------------------------------------------------------

bool MaterialGraphPanel::update_preview(const MaterialGraphHost& host) {
    if (!host.preview) return false;
    GraphModel& m = *host.model;
    GraphPreview& pv = *host.preview;
    const bool seen = view_.side && previewOpen_;
    // It compiles also with the preview out of sight: the errors of the shader show on the nodes.
    pv.set_animated(view_.animate && seen);
    pv.set_compare(view_.compare && seen);
    pv.set_shape(view_.shape);
    if (view_.shape == PreviewShape::Model) pv.set_model(view_.model);
    pv.set_document(m.material_json(), m.content_revision(), m.path());
    if (pv.compare()) {
        if (!savedGiven_ || savedGivenAt_ != m.saved_revision()) {
            savedGiven_ = true;
            savedGivenAt_ = m.saved_revision();
            const Json saved = m.saved_material_json();
            pv.set_saved_document(saved.is_null() ? nullptr : &saved, savedGivenAt_);
        }
    } else {
        savedGiven_ = false;
    }
    pv.tick(host.renderer);
    const std::array<std::uint64_t, 5> now = {pv.image_serial(), pv.saved_image_serial(),
                                              static_cast<std::uint64_t>(pv.state()),
                                              static_cast<std::uint64_t>(pv.saved_state()),
                                              static_cast<std::uint64_t>(pv.compiles())};
    const bool changed = now != previewSeen_;
    previewSeen_ = now;
    return changed;
}

// Seconds until the preview needs another frame; negative: none.
double MaterialGraphPanel::preview_wait(const MaterialGraphHost& host) const {
    if (!host.preview) return -1.0;
    const GraphPreview& pv = *host.preview;
    const PreviewState state = pv.state();
    if (state == PreviewState::NoRenderer || state == PreviewState::Unsupported || state == PreviewState::Empty)
        return -1.0;
    if (pv.debouncing()) return 0.0;
    const bool saved = pv.compare() && (pv.saved_state() == PreviewState::Waiting ||
                                        pv.saved_state() == PreviewState::Compiling);
    if (pv.busy() || saved) return kCompileWait;
    return pv.animated() && state == PreviewState::Ready ? 1.0 / 30.0 : -1.0;
}

// ---- The column -------------------------------------------------------------------------------------------------------

void MaterialGraphPanel::side(Ui& ui, const MaterialGraphHost& host) {
    toolui::Layout column;
    column.width = kSideWidth;
    column.shrink = 0.0f;
    column.minHeight = 0.0f;
    column.paddingX = toolui::Space::X8;
    column.paddingY = toolui::Space::X4;
    column.gap = toolui::Space::X8;
    ui.scroll("side", column, "editor.graph.side"_k);

    const auto section = [&](const char* key, const Text& name, bool open, auto&& body) {
        toolui::SectionProps p;
        p.name = name;
        p.defaultOpen = open;
        p.layout = full();
        track(std::string("gr:section:") + key, ui.child_id(key));
        return toolui::section(ui, key, p, body).open;
    };

    const bool previewWas = previewOpen_;
    previewOpen_ = section("preview", "editor.graph.preview"_k, true, [&] { preview_section(ui, host); });
    if (previewOpen_ != previewWas) ui.wake_in(0.0);
    section("node", "editor.graph.selection"_k, true, [&] { selection_section(ui, host); });
    section("params", "editor.graph.params"_k, true, [&] { params_section(ui, host); });
    section("textures", "editor.graph.textures"_k, true, [&] { textures_section(ui, host); });
    section("problems", "editor.graph.problems"_k, true, [&] { problems_section(ui, host); });
    section("code", "editor.graph.code"_k, false, [&] { code_section(ui, host); });
    ui.close();
}

void MaterialGraphPanel::preview_section(Ui& ui, const MaterialGraphHost& host) {
    if (!host.preview) {
        line(ui, "none", "editor.graph.no_renderer"_k);
        return;
    }
    GraphModel& m = *host.model;
    GraphPreview& pv = *host.preview;
    const PreviewState state = pv.state();
    const bool compare = view_.compare && m.has_saved();

    const auto picture = [&](std::string_view key, PreviewTexture& texture, const Image& image, std::uint64_t serial,
                             const Text& name, const char* track_as, float side) {
        const std::uint32_t view = texture.show(image, serial);
        track(track_as, ui.child_id(key));
        if (!view) {
            line(ui, key, "editor.graph.no_picture"_k);
            return;
        }
        toolui::PictureProps p;
        p.name = name;
        p.view = view;
        p.size = {float(image.width), float(image.height)};
        p.layout.width = side;
        p.layout.height = side;
        p.layout.shrink = 0.0f;
        toolui::picture(ui, key, p);
    };

    if (state == PreviewState::Unsupported) {
        track("gr:preview:unsupported", ui.child_id("unsupported"));
        line(ui, "unsupported", "editor.graph.preview_unsupported"_k, false);
        line(ui, "why", data(pv.message()));
        return;
    }
    if (compare) {
        const float side = (kSideWidth - 2.0f * 8.0f - kRowGap) * 0.5f;
        ui.row("pictures", flow());
        {
            toolui::Layout half;
            half.width = side;
            half.shrink = 0.0f;
            ui.column("saved", half);
            line(ui, "label", "editor.graph.saved"_k);
            picture("picture", savedPicture_, pv.saved_image(), pv.saved_image_serial(), "editor.graph.saved_picture"_k,
                    "gr:preview:saved", side);
            ui.close();
            ui.column("now", half);
            line(ui, "label", "editor.graph.current"_k);
            picture("picture", currentPicture_, pv.image(), pv.image_serial(), "editor.graph.preview_picture"_k,
                    "gr:preview", side);
            ui.close();
        }
        ui.close();
        if (pv.saved_state() == PreviewState::Error)
            line(ui, "savedwhy", Text("editor.graph.saved_broken"_k), false);
        else if (pv.saved_state() == PreviewState::Waiting || pv.saved_state() == PreviewState::Compiling)
            line(ui, "savedwhy", "editor.graph.saved_compiling"_k);
    } else {
        picture("picture", currentPicture_, pv.image(), pv.image_serial(), "editor.graph.preview_picture"_k,
                "gr:preview", std::min(kPictureSide, kSideWidth - 2.0f * 8.0f));
    }

    track("gr:preview:state", ui.child_id("state"));
    if (state == PreviewState::Waiting)
        line(ui, "state", "editor.graph.preview_waiting"_k);
    else if (state == PreviewState::Compiling)
        line(ui, "state", "editor.graph.preview_compiling"_k);
    else if (state == PreviewState::Ready)
        line(ui, "state", "editor.graph.preview_ready"_k);
    else if (state == PreviewState::NoRenderer)
        line(ui, "state", "editor.graph.no_renderer"_k);
    else if (state == PreviewState::Error)
        line(ui, "state", data(pv.message()), false);
    if (state == PreviewState::Error && !m.report().ok()) line(ui, "behind", "editor.graph.preview_behind"_k);
    if (!pv.node_errors().empty())
        line(ui, "marked", Text("editor.graph.preview_marked"_k, Json{{"n", pv.node_errors().size()}}), false);

    const std::string kind = m.report().kind;
    if (kind == "sprite") {
        line(ui, "note", "editor.graph.sprite_note"_k);
    } else if (kind == "post") {
        line(ui, "note", "editor.graph.post_note"_k);
        track("gr:tryscene", ui.child_id("try"));
        const bool dirty = m.dirty();
        if (press(ui, "try", "editor.graph.try_scene"_k, !dirty && host.tryOnCamera != nullptr,
                  "editor.graph.try_tip"_k, "editor.graph.try_dirty"_k))
            host.tryOnCamera(m.path());
    } else {
        ui.row("shapes", flow());
        const std::pair<PreviewShape, const char*> shapes[] = {{PreviewShape::Sphere, "Sphere"},
                                                               {PreviewShape::Cube, "Cube"},
                                                               {PreviewShape::Quad, "Quad"},
                                                               {PreviewShape::Model, "Model"}};
        const Text names[] = {"editor.graph.sphere"_k, "editor.graph.cube"_k, "editor.graph.plane"_k,
                              "editor.graph.model"_k};
        for (std::size_t i = 0; i < 4; ++i) {
            track(std::string("gr:shape:") + shapes[i].second, ui.child_id(shapes[i].second));
            if (toggle(ui, shapes[i].second, names[i], view_.shape == shapes[i].first)) {
                view_.shape = shapes[i].first;
                ui.invalidate();
                ui.wake_in(0.0);
            }
        }
        ui.close();
        if (view_.shape == PreviewShape::Model) {
            // Asked only while the model shape is chosen, and again when files changed.
            if (host.models && (!modelsListed_ || modelsSeen_ != filesSeen_)) {
                models_ = host.models();
                modelsListed_ = true;
                modelsSeen_ = filesSeen_;
            }
            std::vector<toolui::DropOption> options;
            options.reserve(models_.size());
            for (const std::string& rel : models_) {
                toolui::DropOption o;
                o.key = rel;
                o.name = data(rel);
                options.push_back(std::move(o));
            }
            toolui::DropDownProps p;
            p.name = "editor.graph.model_file"_k;
            p.options = options;
            p.revision = modelsSeen_ + 1;
            p.value = view_.model;
            p.enabled = !models_.empty();
            p.reason = "editor.graph.no_models"_k;
            p.layout = full();
            track("gr:model", ui.child_id("model"));
            const std::string rows = ui.child_id("model.list") + "/rows/";
            for (const std::string& rel : models_) track("gr:model:" + rel, rows + toolui::menus::escaped_key("o:" + rel));
            const toolui::DropDownResult r = toolui::drop_down(ui, "model", p);
            if (r.changed && r.value != view_.model) {
                view_.model = r.value;
                ui.wake_in(0.0);
            }
            track("gr:model:message", ui.child_id("model-message"));
            if (view_.model.empty())
                line(ui, "model-message", "editor.graph.pick_model"_k);
            else if (!pv.model_message().empty())
                line(ui, "model-message", data(pv.model_message()), false);
        }
    }

    ui.row("play", flow());
    track("gr:animate", ui.child_id("animate"));
    if (toggle(ui, "animate", "editor.graph.animate"_k, view_.animate, "editor.graph.animate_tip"_k)) {
        view_.animate = !view_.animate;
        ui.wake_in(0.0);
    }
    track("gr:compare", ui.child_id("compare"));
    if (toggle(ui, "compare", "editor.graph.compare"_k, compare, "editor.graph.compare_tip"_k, m.has_saved(),
               "editor.graph.compare_never"_k)) {
        view_.compare = !view_.compare;
        ui.wake_in(0.0);
    }
    ui.close();
}

// ---- What is selected -------------------------------------------------------------------------------------------------

void MaterialGraphPanel::selection_section(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    if (selectedLink_) {
        const std::string from = selectedLink_->fromNode + "." + selectedLink_->fromSocket;
        const std::string to = selectedLink_->toNode + "." + selectedLink_->toSocket;
        line(ui, "link", data(from + " -> " + to), false);
        track("gr:cutlink", ui.child_id("cutlink"));
        if (press(ui, "cutlink", "editor.graph.cut_link"_k)) {
            report(host, m.disconnect(to));
            selectedLink_.reset();
            ui.invalidate();
        }
        return;
    }
    const std::set<std::string>& selected = m.selection();
    if (selected.empty()) {
        line(ui, "none", "editor.graph.select_hint"_k);
        return;
    }
    const auto buttons = [&] {
        ui.row("buttons", flow());
        track("gr:side:duplicate", ui.child_id("duplicate"));
        if (press(ui, "duplicate", "editor.graph.duplicate"_k)) duplicate_selection(host);
        track("gr:side:delete", ui.child_id("delete"));
        if (press(ui, "delete", "editor.graph.delete"_k)) delete_selection(host);
        ui.close();
    };
    if (selected.size() > 1) {
        line(ui, "count", Text("editor.graph.nodes_selected"_k, Json{{"n", selected.size()}}), false);
        buttons();
        return;
    }
    const std::string id = *selected.begin();
    const Canvas::Node* found = canvas_->find(id);
    const GraphNodeType* type = m.node_type(id);
    if (!found) return;
    line(ui, "id", data(id + "  (" + found->type + ")"), false);
    if (!found->doc.empty()) line(ui, "doc", data(found->doc));
    for (const std::string& problem : found->problems) line(ui, "problem-" + problem, data(problem), false);
    if (type) {
        if (!found->refKind.empty())
            reference(ui, host, id, found->refKind, found->ref, "gr:side:ref", kSideWidth - 2.0f * 8.0f);
        for (const GraphPort& port : type->inputs) {
            const std::string end = id + "." + port.name;
            const GraphPortId source = m.link_source(id, port.name);
            toolui::Layout row = flow();
            row.wrap = false;
            ui.row("in-" + port.name, row);
            toolui::LabelProps name;
            name.text = data(port.name);
            name.dim = true;
            name.tooltip = data(port.doc);
            name.layout.width = 76.0f;
            name.layout.shrink = 0.0f;
            toolui::label(ui, "name", name);
            if (!source.node.empty()) {
                line(ui, "from", data("<- " + source.node + "." + source.port), false);
                track("gr:cut:" + end, ui.child_id("cut"));
                if (press(ui, "cut", "editor.graph.cut_link"_k)) {
                    report(host, m.disconnect(end));
                    ui.invalidate();
                }
            } else {
                const Input* input = nullptr;
                for (const Input& candidate : found->values)
                    if (candidate.port == port.name) input = &candidate;
                if (input) {
                    value_widget(ui, host, id, *input, "gr:side:in:" + end, 130.0f);
                    if (!input->set.is_null()) {
                        track("gr:reset:" + end, ui.child_id("reset"));
                        if (press(ui, "reset", "editor.graph.reset"_k, true, "editor.graph.reset_tip"_k)) {
                            report(host, m.set_input(id, port.name, Json()));
                            ui.invalidate();
                        }
                    }
                } else {
                    line(ui, "need", "editor.graph.link_a_node"_k);
                }
            }
            ui.close();
        }
    }
    buttons();
}

// ---- Params and textures ----------------------------------------------------------------------------------------------

void MaterialGraphPanel::params_section(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    GraphPreview* pv = host.preview;
    ui.row("buttons", flow());
    track("gr:params:add", ui.child_id("add"));
    if (press(ui, "add", "editor.graph.add_param"_k)) open_entry(false);
    track("gr:params:reset", ui.child_id("reset"));
    const bool overridden = pv && pv->param_overrides().is_object() && !pv->param_overrides().empty();
    if (press(ui, "reset", "editor.graph.reset_values"_k, overridden, "editor.graph.reset_values_tip"_k,
              "editor.graph.nothing_to_reset"_k)) {
        pv->reset_params();
        ui.invalidate();
        ui.wake_in(0.0);
    }
    ui.close();
    if (entry_.open && !entry_.texture) entry_form(ui, host);
    entry_message(ui, false);

    // A copy: a button below changes the material and with it the report.
    const std::vector<MaterialParam> params = m.report().material.params;
    bool any = false;
    for (const MaterialParam& param : params) {
        if (param.implicit) continue;
        any = true;
        const std::string& name = param.name;
        const int n = param_components(param.type);
        const bool over = pv && pv->param_overrides().is_object() && pv->param_overrides().contains(name);
        const Json shown = over ? pv->param_overrides().at(name) : param.defaultValue;
        ui.column("p-" + name, full());
        line(ui, "name", over ? Text("editor.graph.preview_only"_k, Json{{"name", name}}) : data(name), false);
        std::array<double, 4> v{};
        for (int i = 0; i < n; ++i) v[static_cast<std::size_t>(i)] = graph_value_at(shown, i);
        const auto set = [&](const Json& now) {
            if (!pv) return;
            pv->set_param(name, now == param.defaultValue ? Json() : now);  // back at the default: no override
            ui.invalidate();
            ui.wake_in(0.0);
        };
        track("gr:param:" + name, ui.child_id("value"));
        if (param.type == "color") {
            toolui::ColorFieldProps p;
            p.name = data(name);
            p.value = Color(float(v[0]), float(v[1]), float(v[2]), float(v[3]));
            p.dropper = host.dropper;
            p.tooltip = data(param.doc);
            p.layout = full();
            p.reportsEdits = false;
            const toolui::ColorFieldResult r = toolui::color_field(ui, "value", p);
            if (r.changed) set(numbers({r.value.r, r.value.g, r.value.b, r.value.a}, 4));
        } else if (n == 1) {
            toolui::NumberFieldProps p;
            p.name = data(name);
            p.value = v[0];
            if (param.min) p.min = *param.min;
            if (param.max) p.max = *param.max;
            p.tooltip = data(param.doc);
            p.layout = full();
            p.reportsEdits = false;
            const toolui::NumberFieldResult r = toolui::number_field(ui, "value", p);
            if (r.changed) set(Json(rounded(r.value)));
        } else {
            toolui::VectorFieldProps p;
            p.name = data(name);
            p.count = n;
            p.values = v;
            if (param.min) p.min = *param.min;
            if (param.max) p.max = *param.max;
            p.tooltip = data(param.doc);
            p.layout = full();
            const toolui::VectorFieldResult r = toolui::vector_field(ui, "value", p);
            if (r.changed) set(numbers(r.values, n));
        }
        ui.row("actions", flow());
        if (over) {
            track("gr:param:reset:" + name, ui.child_id("reset"));
            if (press(ui, "reset", "editor.graph.reset"_k, true, "editor.graph.reset_param_tip"_k)) set(param.defaultValue);
            track("gr:param:default:" + name, ui.child_id("default"));
            if (press(ui, "default", "editor.graph.set_default"_k, true,
                      Text("editor.graph.set_default_tip"_k, Json{{"path", m.path()}}))) {
                const GraphEditOutcome out = m.set_param_default(name, shown);
                report(host, out);
                if (out.ok) pv->set_param(name, Json());
                ui.invalidate();
                ui.wake_in(0.0);
            }
        }
        entry_actions(ui, host, false, name);
        ui.close();
        if (renaming_.open && !renaming_.texture && renaming_.name == name) rename_row(ui, host);
        ui.close();
    }
    if (!any) line(ui, "none", "editor.graph.no_params_yet"_k);
}

void MaterialGraphPanel::textures_section(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    ui.row("buttons", flow());
    track("gr:textures:add", ui.child_id("add"));
    if (press(ui, "add", "editor.graph.add_texture"_k)) open_entry(true);
    ui.close();
    if (entry_.open && entry_.texture) entry_form(ui, host);
    entry_message(ui, true);

    std::vector<std::pair<std::string, std::string>> textures;  // name, doc
    const Json& doc = m.material_json();
    if (const auto it = doc.find("textures"); it != doc.end() && it->is_object())
        for (const auto& [name, entry] : it->items()) {
            const auto text = entry.is_object() ? entry.find("doc") : entry.end();
            textures.emplace_back(name, entry.is_object() && text != entry.end() && text->is_string()
                                            ? text->get<std::string>()
                                            : std::string());
        }
    if (textures.empty()) line(ui, "none", "editor.graph.no_textures_yet"_k);
    for (const auto& [name, what] : textures) {
        ui.column("t-" + name, full());
        ui.row("row", flow());
        toolui::LabelProps p;
        p.text = data(name);
        p.tooltip = data(what);
        track("gr:texture:" + name, ui.child_id("name"));
        toolui::label(ui, "name", p);
        entry_actions(ui, host, true, name);
        ui.close();
        if (renaming_.open && renaming_.texture && renaming_.name == name) rename_row(ui, host);
        ui.close();
    }
}

void MaterialGraphPanel::open_entry(bool texture) {
    entry_ = Entry{};
    entry_.open = true;
    entry_.texture = texture;
    entry_.focus = true;
    renaming_ = Renaming{};
    message_.clear();
}

void MaterialGraphPanel::entry_actions(Ui& ui, const MaterialGraphHost& host, bool texture, const std::string& name) {
    const std::string what = texture ? "gr:texture:" : "gr:param:";
    track(what + "rename:" + name, ui.child_id("rename"));
    if (press(ui, "rename", "editor.graph.rename"_k)) {
        renaming_ = Renaming{true, texture, true, name, name};
        entry_ = Entry{};
        message_.clear();
        ui.invalidate();
    }
    track(what + "delete:" + name, ui.child_id("delete"));
    if (press(ui, "delete", "editor.graph.delete"_k, true,
              texture ? "editor.graph.delete_texture_tip"_k : "editor.graph.delete_param_tip"_k)) {
        const GraphEditOutcome out = host.model->delete_entry(texture, name);
        entry_done(host, out, texture);
        ui.invalidate();
    }
}

// What a rename or a delete of a param or texture gave: told under the section, the nodes that hold it selected.
void MaterialGraphPanel::entry_done(const MaterialGraphHost& host, const GraphEditOutcome& out, bool texture) {
    messageTexture_ = texture;
    if (out.ok) {
        report(host, out);
        message_ = out.note;  // the snippet could not be written again, or still names the old identifier
        renaming_ = Renaming{};
        return;
    }
    message_ = out.error;
    if (!out.nodes.empty()) {  // the nodes that still read it: selected, to point them elsewhere or delete them
        std::set<std::string> ids(out.nodes.begin(), out.nodes.end());
        host.model->select_only(ids);
    }
}

void MaterialGraphPanel::entry_message(Ui& ui, bool texture) {
    if (message_.empty() || messageTexture_ != texture) return;
    track("gr:entry:message", ui.child_id("message"));
    line(ui, "message", data(message_), false);
}

void MaterialGraphPanel::rename_row(Ui& ui, const MaterialGraphHost& host) {
    ui.row("renaming", flow());
    toolui::TextFieldProps p;
    p.name = "editor.graph.new_name"_k;
    p.value = renaming_.text;
    p.layout.width = 150.0f;
    p.holdsEscape = true;
    p.reportsEdits = false;
    const std::string what = renaming_.texture ? "gr:texture:" : "gr:param:";
    const std::string name = renaming_.name;
    track(what + "newname:" + name, ui.child_id("name"));
    const toolui::TextFieldResult r = toolui::text_field(ui, "name", p);
    if (renaming_.focus) ui.set_focus(ui.child_id("name"));
    renaming_.focus = false;
    if (r.changed || r.committed) renaming_.text = r.value;
    track(what + "rename:ok:" + name, ui.child_id("ok"));
    const bool ok = press(ui, "ok", "editor.graph.ok"_k) || (r.committed && r.submitted);
    track(what + "rename:cancel:" + name, ui.child_id("cancel"));
    const bool cancel = press(ui, "cancel", "editor.graph.cancel"_k) || r.cancelled;
    ui.close();
    if (cancel) {
        renaming_ = Renaming{};
        ui.invalidate();
        return;
    }
    if (!ok) return;
    const bool texture = renaming_.texture;
    if (renaming_.text == name) {
        renaming_ = Renaming{};
    } else {
        entry_done(host, host.model->rename_entry(texture, name, renaming_.text), texture);
    }
    ui.invalidate();
}

void MaterialGraphPanel::entry_form(Ui& ui, const MaterialGraphHost& host) {
    ui.column("form", full());
    line(ui, "title", entry_.texture ? "editor.graph.new_texture"_k : "editor.graph.new_param"_k, false);
    const auto text = [&](const char* key, const Text& name, const Text& placeholder, const Text& tip,
                          std::string& into) {
        toolui::TextFieldProps p;
        p.name = name;
        p.placeholder = placeholder;
        p.tooltip = tip;
        p.value = into;
        p.layout = full();
        p.reportsEdits = false;
        track(std::string("gr:entry:") + key, ui.child_id(key));
        const toolui::TextFieldResult r = toolui::text_field(ui, key, p);
        if (r.changed || r.committed) into = r.value;
    };
    text("name", "editor.graph.entry_name"_k,
         entry_.texture ? "editor.graph.texture_example"_k : "editor.graph.param_example"_k,
         "editor.graph.entry_name_tip"_k, entry_.name);
    if (entry_.focus) ui.set_focus(ui.child_id("name"));
    entry_.focus = false;

    static constexpr const char* kSamplers[] = {"linear", "linearRepeat", "nearest", "nearestRepeat"};
    static constexpr const char* kTypes[] = {"float", "vec2", "vec3", "vec4", "color"};
    const int kinds = entry_.texture ? 4 : 5;
    std::vector<toolui::DropOption> options;
    for (int i = 0; i < kinds; ++i) {
        toolui::DropOption o;
        o.key = entry_.texture ? kSamplers[i] : kTypes[i];
        o.name = data(o.key);
        options.push_back(std::move(o));
    }
    entry_.type = std::clamp(entry_.type, 0, kinds - 1);
    toolui::DropDownProps type;
    type.name = entry_.texture ? "editor.graph.sampler"_k : "editor.graph.type"_k;
    type.tooltip = entry_.texture ? "editor.graph.sampler_tip"_k : "editor.graph.type_tip"_k;
    type.options = options;
    type.revision = entry_.texture ? 1 : 2;
    type.value = options[static_cast<std::size_t>(entry_.type)].key;
    type.layout = full();
    track("gr:entry:type", ui.child_id("type"));
    const std::string rows = ui.child_id("type.list") + "/rows/";
    for (const toolui::DropOption& o : options)
        track("gr:entry:type:" + o.key, rows + toolui::menus::escaped_key("o:" + o.key));
    const toolui::DropDownResult picked = toolui::drop_down(ui, "type", type);
    if (picked.changed)
        for (int i = 0; i < kinds; ++i)
            if (picked.value == options[static_cast<std::size_t>(i)].key && i != entry_.type) {
                entry_.type = i;
                entry_.value.fill(!entry_.texture && i == 4 ? 1.0 : 0.0);  // a color starts white
                ui.invalidate();
            }

    const bool color = !entry_.texture && entry_.type == 4;
    const int n = color ? 4 : entry_.type + 1;
    if (!entry_.texture) {
        track("gr:entry:default", ui.child_id("default"));
        if (color) {
            toolui::ColorFieldProps p;
            p.name = "editor.graph.default_value"_k;
            p.value = Color(float(entry_.value[0]), float(entry_.value[1]), float(entry_.value[2]),
                            float(entry_.value[3]));
            p.dropper = host.dropper;
            p.layout = full();
            p.reportsEdits = false;
            const toolui::ColorFieldResult r = toolui::color_field(ui, "default", p);
            if (r.changed) entry_.value = {r.value.r, r.value.g, r.value.b, r.value.a};
        } else if (n == 1) {
            toolui::NumberFieldProps p;
            p.name = "editor.graph.default_value"_k;
            p.value = entry_.value[0];
            p.layout = full();
            p.reportsEdits = false;
            const toolui::NumberFieldResult r = toolui::number_field(ui, "default", p);
            if (r.changed) entry_.value[0] = r.value;
        } else {
            toolui::VectorFieldProps p;
            p.name = "editor.graph.default_value"_k;
            p.count = n;
            p.values = entry_.value;
            p.layout = full();
            const toolui::VectorFieldResult r = toolui::vector_field(ui, "default", p);
            if (r.changed) entry_.value = r.values;
        }
        if (!color) {
            track("gr:entry:range", ui.child_id("range"));
            if (toggle(ui, "range", "editor.graph.range"_k, entry_.ranged, "editor.graph.range_tip"_k)) {
                entry_.ranged = !entry_.ranged;
                ui.invalidate();
            }
        }
        if (entry_.ranged && !color) {
            ui.row("limits", flow());
            const auto limit = [&](const char* key, const Text& name, double& into) {
                toolui::NumberFieldProps p;
                p.name = name;
                p.value = into;
                p.layout.width = 100.0f;
                p.reportsEdits = false;
                track(std::string("gr:entry:") + key, ui.child_id(key));
                const toolui::NumberFieldResult r = toolui::number_field(ui, key, p);
                if (r.changed) into = r.value;
            };
            limit("min", "editor.graph.min"_k, entry_.lo);
            limit("max", "editor.graph.max"_k, entry_.hi);
            ui.close();
        }
    }
    text("doc", "editor.graph.entry_doc"_k, "editor.graph.doc_example"_k, "editor.graph.entry_doc_tip"_k, entry_.doc);

    ui.row("confirm", flow());
    track("gr:entry:create", ui.child_id("create"));
    const bool create = press(ui, "create", "editor.graph.create"_k);
    track("gr:entry:cancel", ui.child_id("cancel"));
    const bool cancel = press(ui, "cancel", "editor.graph.cancel"_k);
    ui.close();
    if (!entry_.error.empty()) {
        track("gr:entry:error", ui.child_id("error"));
        line(ui, "error", data(entry_.error), false);
    }
    ui.close();

    if (cancel) {
        entry_ = Entry{};
        ui.invalidate();
        return;
    }
    if (!create) return;
    Json spec = Json::object();
    if (entry_.texture) {
        spec["sampler"] = kSamplers[entry_.type];
    } else {
        spec["type"] = kTypes[entry_.type];
        std::array<double, 4> value = entry_.value;
        const bool ranged = entry_.ranged && !color;
        if (ranged)
            for (double& v : value) v = std::clamp(v, std::min(entry_.lo, entry_.hi), std::max(entry_.lo, entry_.hi));
        spec["default"] = numbers(value, n);
        if (ranged) {
            spec["min"] = rounded(entry_.lo);
            spec["max"] = rounded(entry_.hi);
        }
    }
    if (!entry_.doc.empty()) spec["doc"] = entry_.doc;
    const bool texture = entry_.texture;
    const GraphEditOutcome out = host.model->add_entry(texture, entry_.name, spec);
    if (out.ok) {
        report(host, out);
        entry_ = Entry{};
        message_ = out.note;
        messageTexture_ = texture;
    } else {
        entry_.error = out.error;
    }
    ui.invalidate();
}

// ---- Problems and the code --------------------------------------------------------------------------------------------

void MaterialGraphPanel::problems_section(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    const MaterialGraphReport& checked = m.report();
    const std::size_t errors = checked.errors.size(), warnings = checked.warnings.size();
    if (errors + warnings == 0) {
        line(ui, "none", "editor.graph.no_problems"_k);
        return;
    }
    line(ui, "count", Text("editor.graph.problem_count"_k, Json{{"errors", errors}, {"warnings", warnings}}), false);
    std::size_t listed = 0;
    std::optional<std::string> go;  // the pointer of the one that was clicked
    const auto list = [&](const std::vector<MaterialIssue>& issues, const char* prefix) {
        for (std::size_t i = 0; i < issues.size() && listed < kMaxProblems; ++i, ++listed) {
            const std::string key = prefix + std::to_string(i);
            toolui::ButtonProps p;
            p.name = data(issues[i].message);
            p.tooltip = data(issues[i].hint);
            p.layout = full();
            track("gr:problem:" + key, ui.child_id(key));
            if (toolui::button(ui, key, p).clicked) go = issues[i].pointer;
        }
    };
    list(checked.errors, "e");
    list(checked.warnings, "w");
    if (errors + warnings > listed)
        line(ui, "more", Text("editor.graph.more_problems"_k, Json{{"n", errors + warnings - listed}}));
    if (go) {
        select_issue(*go, m);
        ui.invalidate();
    }
}

void MaterialGraphPanel::select_issue(const std::string& pointer, GraphModel& m) {
    const auto index = [&](std::string_view prefix) {
        if (!std::string_view(pointer).starts_with(prefix)) return -1;
        std::size_t i = prefix.size();
        int v = -1;
        while (i < pointer.size() && pointer[i] >= '0' && pointer[i] <= '9' && v < 1000000)
            v = (v < 0 ? 0 : v * 10) + (pointer[i++] - '0');
        return v;
    };
    const int node = index("/graph/nodes/"), link = index("/graph/links/");
    if (node >= 0 && node < m.node_count()) {
        selectedLink_.reset();
        m.select_only({m.node_id(node)});
        return;
    }
    const Json& graph = m.graph();
    const auto links = graph.find("links");
    if (link < 0 || links == graph.end() || !links->is_array() || link >= static_cast<int>(links->size())) return;
    const Json& found = (*links)[static_cast<std::size_t>(link)];
    if (!found.is_object()) return;
    const auto end = [&](const char* key) {
        const auto it = found.find(key);
        const std::string text = it != found.end() && it->is_string() ? it->get<std::string>() : std::string();
        const std::size_t dot = text.find('.');
        return std::pair<std::string, std::string>(text.substr(0, dot),
                                                   dot == std::string::npos ? std::string() : text.substr(dot + 1));
    };
    const auto from = end("from"), to = end("to");
    m.select_only({});
    selectedLink_ = toolui::GraphLink{from.first, from.second, to.first, to.second};
}

void MaterialGraphPanel::code_section(Ui& ui, const MaterialGraphHost& host) {
    const std::string& snippet = host.model->report().snippet;
    if (snippet.empty()) {
        line(ui, "none", "editor.graph.no_code"_k);
        return;
    }
    if (!code_) code_ = std::make_unique<toolui::TextEditor>();
    if (snippet != codeShown_) {
        codeShown_ = snippet;
        code_->set_text(snippet);
    }
    toolui::TextEditorProps p;
    p.name = "editor.graph.code"_k;
    p.readOnly = true;
    p.lineNumbers = false;
    p.currentLine = false;
    p.layout = full();
    p.layout.height = kCodeHeight;
    track("gr:code", ui.child_id("code"));
    toolui::text_editor(ui, "code", *code_, p);
}

}  // namespace fa::editor
