// The picture of the Model panel: the view of the document (orbit, the brush, the outline tool) and the two panes of
// "Before and after". The pictures are made on a thread (modeler_view.h); what is drawn over them is the canvas's.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <utility>

#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/menus.h"
#include "modeler_panel.h"
#include "modeler_panel_ui.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;
using model_ui::bar;
using model_ui::button_of;
using model_ui::column;
using model_ui::note;
using model_ui::toned;
using model_ui::wide;

namespace {

constexpr int kViewMin = 64, kViewMax = 900;
constexpr double kWheelRest = 0.15;  // seconds after a wheel step in which the view still counts as moving
constexpr double kOutlineSteps[] = {0, 0.01, 0.05, 0.1, 0.25, 0.5, 1};
constexpr struct {
    PaintChannel channel;
    toolui::TextKey name;
} kViewChannels[] = {{PaintChannel::Base, "editor.model.channel_base"_k},
                     {PaintChannel::Roughness, "editor.model.channel_roughness"_k},
                     {PaintChannel::Metal, "editor.model.channel_metal"_k},
                     {PaintChannel::Height, "editor.model.channel_height"_k},
                     {PaintChannel::Emission, "editor.model.channel_emission"_k}};

double outline_step(int index) {
    return kOutlineSteps[std::clamp(index, 0, static_cast<int>(std::size(kOutlineSteps)) - 1)];
}

void mix(std::uint64_t& h, std::uint64_t v) {
    h = (h ^ (v + 0x9e3779b97f4a7c15ULL + (h << 6) + (h >> 2))) * 0x100000001b3ULL;
}

// The size a picture is drawn at for a node of `logical` units: never past kViewMax, keeping its shape.
std::pair<int, int> picture_size(Vec2 logical) {
    const float longest = std::max(logical.x, logical.y);
    const float k = longest > static_cast<float>(kViewMax) ? static_cast<float>(kViewMax) / longest : 1.0f;
    return {std::max(kViewMin, static_cast<int>(std::lround(logical.x * k))),
            std::max(kViewMin, static_cast<int>(std::lround(logical.y * k)))};
}

float notches(const toolui::Response& r) { return r.preciseWheel ? r.wheel.y / 20.0f : r.wheel.y; }

toolui::Layout grown() {
    toolui::Layout l;
    l.grow = 1.0f;
    l.shrink = 1.0f;
    l.minWidth = 0.0f;
    l.minHeight = 0.0f;
    l.gap = toolui::Space::X2;
    return l;
}

toolui::NodeDesc picture_node(Text name, std::shared_ptr<const toolui::Canvas> canvas) {
    toolui::NodeDesc d;
    d.kind = "canvas";
    d.role = toolui::Role::Image;
    d.name = std::move(name);
    d.layout.grow = 1.0f;
    d.layout.shrink = 1.0f;
    d.layout.minWidth = static_cast<float>(kViewMin);
    d.layout.minHeight = static_cast<float>(kViewMin);
    d.input.drag = true;
    d.input.presses = true;
    d.input.focus = true;
    d.input.hover = true;
    d.input.wheel = true;
    d.decor.ring = true;
    d.canvas = std::move(canvas);
    return d;
}

std::string bytes_text(double bytes) {
    if (bytes >= 1024.0 * 1024.0) return std::format("{:.2f} MB", bytes / (1024.0 * 1024.0));
    return std::format("{:.1f} KB", bytes / 1024.0);
}

// What the two sides of a comparison differ in: the numbers of assets.compare_models, a label each, so they wrap.
void numbers_row(Ui& ui, const ModelerCompare& c) {
    const Json& n = c.numbers();
    ui.row("numbers", bar());
    const auto item = [&](std::string_view key, const Text& text) {
        toolui::LabelProps p;
        p.text = text;
        p.tooltip = "editor.model.pair_numbers_tip"_k;
        toolui::label(ui, key, p);
    };
    if (n.is_object() && n.contains("before") && n.contains("after") && n["before"].is_object() &&
        n["after"].is_object()) {
        const Json& before = n["before"];
        const Json& after = n["after"];
        const auto counts = [&](const char* key, toolui::TextKey text) {
            if (!before.contains(key) || !after.contains(key)) return;
            item(key, Text(text, Json{{"a", before[key].get<std::int64_t>()}, {"b", after[key].get<std::int64_t>()}}));
        };
        counts("triangles", "editor.model.pair_triangles"_k);
        counts("vertices", "editor.model.pair_vertices"_k);
        counts("materials", "editor.model.pair_materials"_k);
        if (before.contains("fileBytes") && after.contains("fileBytes") && before["fileBytes"].is_number() &&
            after["fileBytes"].is_number()) {
            item("file", Text("editor.model.pair_file"_k, Json{{"a", bytes_text(before["fileBytes"].get<double>())},
                                                               {"b", bytes_text(after["fileBytes"].get<double>())}}));
            const bool saved = n.contains("differences") && n["differences"].is_object() &&
                               n["differences"].contains("bytesSavedPercent") &&
                               n["differences"]["bytesSavedPercent"].is_number();
            if (saved) {
                const double percent = n["differences"]["bytesSavedPercent"].get<double>();
                item("saved", Text(percent >= 0 ? "editor.model.pair_smaller"_k : "editor.model.pair_larger"_k,
                                   Json{{"percent", std::format("{:.1f}", std::fabs(percent))}}));
            } else if (c.sides() && (c.sides()->before.kind == ModelSideKind::Document ||
                                     c.sides()->after.kind == ModelSideKind::Document)) {
                // the numbers give null, not a percentage of a recipe
                item("recipe", Text("editor.model.pair_recipe"_k));
            }
        }
    }
    ui.close();
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ outline --

void ModelPanel::outline_sync(ModelerModel& m) {
    ModelerUi::Outline& d = u_.outline;
    OutlineDraw& t = d.tool;
    if (!d.on || d.path != m.path()) {
        t.reset();
        d.path = m.path();
        d.framedNode.clear();
        d.framedView = -1;
        if (!d.on) return;
    }
    const Json* node = u_.selected.empty() || !m.doc() ? nullptr : m.node(u_.selected);
    if (node)
        t.set_target(outline_target(*m.doc(), u_.selected, node), m.doc_revision());
    else
        t.set_target(std::nullopt, m.doc_revision());
}

void ModelPanel::outline_view(ModelerModel& m, ModelViewOptions& o) {
    ModelerUi::Outline& d = u_.outline;
    const OutlineDraw& t = d.tool;
    std::string node;
    if (t.editing()) node = t.target()->key;
    bool reframe = d.framedView < 0;
    if (node != d.framedNode) {
        if (!d.keepFrame) {
            reframe = true;
            if (!node.empty()) d.view = outline_facing_view(t.target()->plane);
        }
        d.framedNode = node;
        d.keepFrame = false;
    }
    if (d.framedView >= 0 && d.framedView != static_cast<int>(d.view)) reframe = true;
    d.framedView = static_cast<int>(d.view);
    if (reframe) {
        d.zoom = 1;
        const ModelerBuildPtr build = m.build();
        if (t.editing() && !t.loops()[0].empty()) {
            Vec3 lo = t.plane().at(t.loops()[0][0]), hi = lo;
            for (const OutlinePoint& p : t.loops()[0]) lo = min(lo, t.plane().at(p)), hi = max(hi, t.plane().at(p));
            d.center = (lo + hi) * 0.5f;
            d.radius = std::max(0.3f, length(hi - lo) * 0.7f);
        } else if (build && build->stats.triangles > 0) {
            d.center = (build->stats.bmin + build->stats.bmax) * 0.5f;
            d.radius = std::max(1.5f, length(build->stats.bmax - build->stats.bmin) * 0.65f);
        } else {
            d.center = d.view == OutlineView::Top ? Vec3{} : Vec3{0, 1, 0};
            d.radius = 1.5f;
        }
    }
    const OutlineView view = t.drawing() && !t.drawing_hole() ? t.draft_view() : d.view;
    // A new outline lies on a plane through the origin: looking from the model's depth could leave it behind the eye.
    if (!t.editing()) d.center = outline_view_center(d.center, view);
    const OutlineViewInfo& info = outline_view_info(view);
    o.yawDeg = static_cast<double>(info.yaw);
    o.pitchDeg = static_cast<double>(info.pitch);
    o.orthographic = true;
    o.ground = false;  // the drawing has its own grid
    o.center = d.center;
    o.radius = static_cast<double>(d.radius);
    o.zoom = static_cast<double>(d.zoom);
}

void ModelPanel::outline_write(const ModelPanelHost& host, const OutlineWrite& write) {
    ModelerModel& m = *host.model;
    const ModelerEditOutcome out = write.add ? m.add_node("", write.node, -1, write.label)
                                             : m.set_values(write.pointer, write.values, write.label);
    host.edited(out);
    if (!out.ok) return;
    u_.outline.tool.committed();
    if (write.add && out.result.contains("edit") && out.result["edit"].contains("pointer")) {
        u_.selected = out.result["edit"]["pointer"].get<std::string>();
        u_.outline.keepFrame = true;  // the view stays where the outline was drawn
    }
}

// ------------------------------------------------------------------------------------------------------------ options --

ModelViewOptions ModelPanel::view_options(const ModelPanelHost& host, int width, int height) {
    ModelerModel& m = *host.model;
    const bool paint = u_.painting && !u_.outline.on;
    ModelViewOptions o;
    o.width = width;
    o.height = height;
    o.yawDeg = static_cast<double>(u_.yaw);
    o.pitchDeg = static_cast<double>(u_.pitch);
    o.orthographic = u_.orthographic;
    o.shaded = u_.shaded || paint;
    o.wireframe = u_.wireframe;
    o.ground = u_.ground;
    o.zoom = static_cast<double>(u_.zoom);
    o.mode = paint || u_.outline.on ? ModelViewMode::Shaded : m.view_mode();
    if (u_.outline.on) {
        outline_view(m, o);
        return o;
    }
    // what frame_model_items says of the model and the figure, from the boxes: the vertices are not walked here
    const ModelerBuildPtr build = m.build();
    if (!build || build->stats.triangles == 0) return o;
    Vec3 lo = build->stats.bmin, hi = build->stats.bmax;
    if (u_.figure && (paint || o.mode == ModelViewMode::Shaded)) {
        static const std::pair<Vec3, Vec3> figure = [] {
            const MeshData& f = model_reference_figure();
            Vec3 a{}, b{};
            for (std::size_t i = 0; i + 2 < f.positions.size(); i += 3) {
                const Vec3 p{f.positions[i], f.positions[i + 1], f.positions[i + 2]};
                a = i ? min(a, p) : p;
                b = i ? max(b, p) : p;
            }
            return std::pair{a, b};
        }();
        const Vec3 offset = reference_figure_offset(build->stats.bmin, build->stats.bmax);
        lo = min(lo, figure.first + offset);
        hi = max(hi, figure.second + offset);
    }
    o.center = (lo + hi) * 0.5f;
    o.radius = std::max(0.05, static_cast<double>(length(hi - lo)) * 0.5);
    return o;
}

void ModelPanel::follow_atlas(const Image& painted) {
    atlasSlot_ ^= 1U;
    AtlasCopy& copy = atlases_[atlasSlot_];
    // (a copy somebody still holds is left to them)
    if (!copy.image || copy.image.use_count() > 1) {
        copy.image = std::make_shared<Image>(painted);
    } else if (copy.whole || copy.image->width != painted.width || copy.image->height != painted.height) {
        *copy.image = painted;  // into the memory it has: a new 64 MB block costs as much again in page faults
    } else {
        const std::size_t row = static_cast<std::size_t>(painted.width) * 4;
        copy.stale.each([&](const PaintRect& r) {
            for (int y = r.y; y < r.y + r.height; ++y) {
                const std::size_t from = static_cast<std::size_t>(y) * row + static_cast<std::size_t>(r.x) * 4;
                std::copy_n(&painted.rgba[from], static_cast<std::size_t>(r.width) * 4, &copy.image->rgba[from]);
            }
        });
    }
    copy.stale.clear();
    copy.whole = false;
    atlas_ = copy.image;
}

ModelPictureRequest ModelPanel::request(Ui& ui, const ModelPanelHost& host, int width, int height) {
    ModelerModel& m = *host.model;
    const ModelerBuildPtr build = m.build();
    ModelPaintTool* const tool = u_.painting && !u_.outline.on ? &host.paint() : nullptr;
    std::shared_ptr<const ModelPaintSession> session = tool ? tool->shared_session() : nullptr;
    if (session && session->path() != m.path()) session.reset();
    if (!tool && atlas_) {  // painting is over: the copies are large
        atlases_ = {};
        atlas_.reset();
        atlasRevision_ = ~std::uint64_t{0};
    }
    const bool moving = orbiting_ || panning_ || m.has_live() || (wheeled_ >= 0.0 && ui.now() - wheeled_ < kWheelRest);
    const bool stroking = tool && tool->stroking();

    ModelPictureRequest r;
    r.subject = std::hash<std::string>{}(m.path());
    const int shrink = moving ? 2 : 1;
    r.options = view_options(host, std::max(kViewMin, width / shrink), std::max(kViewMin, height / shrink));
    const std::size_t triangles = build->stats.triangles;
    r.options.supersample = moving || stroking || triangles > kModelCoarseAbove ? 1 : 2;
    if (r.options.mode == ModelViewMode::UvDensity) r.options.textureSizes = m.view_texture_sizes();
    if (session) {
        r.hold = session;
        r.mesh = &session->mesh();
        const Image& painted = tool->picture();
        PaintTiles changed;
        const bool whole = tool->take_change(changed);
        for (AtlasCopy& copy : atlases_) {
            copy.whole = copy.whole || whole;
            copy.stale.add(changed);
        }
        // the copies of a picture that was just opened were made with it, off this thread
        if (whole) {
            const auto made = tool->take_copies();
            for (std::size_t i = 0; i < made.size(); ++i)
                if (made[i]) atlases_[i] = {made[i], {}, false};
        }
        if (!painted.empty()) {
            // the thread reads a copy: the tool writes its picture while a stroke goes on
            if (!picture_.busy() && atlasRevision_ != tool->revision()) {
                follow_atlas(painted);
                atlasRevision_ = tool->revision();
            }
            r.atlas = atlas_;
            r.under = tool->under_colors();
            r.grey = paint_channel_is_grey(session->channel());
            r.lit = session->channel() == PaintChannel::Base;
        }
    } else {
        r.hold = build;
        r.mesh = &build->data;
        r.coarse = moving && triangles > kModelCoarseAbove;
        if (const ModelPicture* last = picture_.picture(); last && last->mesh == r.mesh) r.proxy = last->proxy;
    }
    r.highlight = u_.highlight;
    r.figure = u_.figure && (tool || r.options.mode == ModelViewMode::Shaded);

    std::uint64_t key = 1469598103934665603ULL;
    mix(key, r.subject);
    mix(key, m.build_revision());
    mix(key, static_cast<std::uint64_t>(std::llround(r.options.yawDeg * 10)));
    mix(key, static_cast<std::uint64_t>(std::llround(r.options.pitchDeg * 10)));
    mix(key, static_cast<std::uint64_t>(std::llround(r.options.zoom * 1000)));
    for (const double v : {static_cast<double>(r.options.center.x), static_cast<double>(r.options.center.y),
                           static_cast<double>(r.options.center.z), r.options.radius})
        mix(key, std::hash<double>{}(v));
    mix(key, static_cast<std::uint64_t>(r.options.width) * 4096 + static_cast<std::uint64_t>(r.options.height));
    mix(key, static_cast<std::uint64_t>(r.options.supersample));
    mix(key, static_cast<std::uint64_t>(r.options.shaded) | static_cast<std::uint64_t>(r.options.wireframe) << 1 |
                 static_cast<std::uint64_t>(r.options.orthographic) << 2 |
                 static_cast<std::uint64_t>(r.options.ground) << 3 | static_cast<std::uint64_t>(r.figure) << 4 |
                 static_cast<std::uint64_t>(r.coarse) << 5 | static_cast<std::uint64_t>(session != nullptr) << 6);
    mix(key, session ? atlasRevision_ : 0);
    mix(key, std::hash<std::string>{}(r.highlight));
    mix(key, static_cast<std::uint64_t>(r.options.mode));
    r.key = key;
    return r;
}

// -------------------------------------------------------------------------------------------------------------- column --

void ModelPanel::view_column(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    toolui::Layout middle = grown();
    middle.paddingX = toolui::Space::X4;
    middle.paddingY = toolui::Space::X4;
    ui.column("middle", middle);
    const bool usable = m.is_open() && m.valid();
    ui.row("show", bar());
    {
        const auto mode = [&](const char* key, const char* id, const Text& name, bool pair) {
            toolui::ButtonProps p = button_of(name);
            p.style = toolui::ButtonStyle::Toggle;
            p.on = u_.showPair == pair;
            track(id, ui.child_id(key));
            if (toolui::button(ui, key, p).clicked) {
                u_.showPair = pair;
                ui.invalidate();
            }
        };
        mode("model", "mod:show:model", "editor.model.show_model"_k, false);
        mode("pair", "mod:show:pair", "editor.model.show_pair"_k, true);
    }
    ui.close();
    if (u_.showPair) {
        pair_view(ui, host);
    } else if (usable) {
        view_bar(ui, host);
        if (!m.eval_error().empty())
            toned(ui, "eval_error", Text("editor.model.eval_error"_k, Json{{"error", m.eval_error()}}),
                  toolui::ColorRole::Danger);
        const ModelerBuildPtr build = m.build();
        if (!build) {
            note(ui, "waiting",
                 m.eval_error().empty() ? Text("editor.model.evaluating"_k) : Text("editor.model.no_mesh"_k));
        } else {
            note(ui, "stats",
                 toolui::Text("editor.modeler_panel.say.trianglesVerticesPartsXX"_k,
                              Json{{"triangles", build->stats.triangles},
                                   {"vertices", build->stats.vertices},
                                   {"partNames", m.part_names().size()},
                                   {"x", std::format("{:.2f}", build->stats.bmax.x - build->stats.bmin.x)},
                                   {"y", std::format("{:.2f}", build->stats.bmax.y - build->stats.bmin.y)},
                                   {"z", std::format("{:.2f}", build->stats.bmax.z - build->stats.bmin.z)},
                                   {"closed", build->stats.closed() ? ", closed" : ", open surface"}}));
            for (std::size_t i = 0; i < build->warnings.size() && i < 8; ++i)
                toned(ui, "warning" + std::to_string(i), literal_text(build->warnings[i]), toolui::ColorRole::Danger);
            canvas(ui, host);
        }
    }
    ui.close();
}

void ModelPanel::view_modes(Ui& ui, const std::string& prefix, ModelViewMode mode,
                            const std::function<void(ModelViewMode)>& set) {
    static constexpr struct {
        ModelViewMode mode;
        toolui::TextKey name, tip;
    } kModes[] = {{ModelViewMode::Shaded, "editor.model.mode_shaded"_k, "editor.model.mode_shaded_tip"_k},
                  {ModelViewMode::Normals, "editor.model.mode_normals"_k, "editor.model.mode_normals_tip"_k},
                  {ModelViewMode::UvDensity, "editor.model.mode_uv"_k, "editor.model.mode_uv_tip"_k},
                  {ModelViewMode::Overdraw, "editor.model.mode_overdraw"_k, "editor.model.mode_overdraw_tip"_k}};
    for (const auto& entry : kModes) {
        const std::string key = model_view_mode_name(entry.mode);
        toolui::ButtonProps p = button_of(entry.name, true, entry.tip);
        p.style = toolui::ButtonStyle::Toggle;
        p.on = mode == entry.mode;
        track(prefix + ":mode:" + key, ui.child_id(key));
        if (toolui::button(ui, key, p).clicked && mode != entry.mode) {
            set(entry.mode);
            ui.invalidate();
        }
    }
}

void ModelPanel::legend(Ui& ui, ModelViewMode mode) {
    if (mode == ModelViewMode::Shaded) return;
    ui.row("legend", bar());
    note(ui, "text", literal_text(model_view_legend_text(mode)));
    std::size_t i = 0;
    for (const ModelViewSwatch& s : model_view_legend_swatches(mode)) {
        const std::string key = "swatch" + std::to_string(i++);
        auto patch = std::make_shared<toolui::Canvas>();
        const float side = std::round(12.0f * ui.scale());
        patch->width = patch->height = side;
        patch->checkers.push_back({{0, 0, side, side}, side + 1.0f, s.color, s.color});
        toolui::NodeDesc d;
        d.kind = "canvas";
        d.role = toolui::Role::Image;
        d.name = literal_text(s.label);
        d.layout.width = 12.0f;
        d.layout.height = 12.0f;
        d.layout.shrink = 0.0f;
        d.canvas = std::move(patch);
        ui.leaf(key, d);
        note(ui, key + "_text", literal_text(s.label));
    }
    ui.close();
}

void ModelPanel::view_bar(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    const bool analysis = m.view_mode() != ModelViewMode::Shaded;
    ui.row("options", bar());
    const auto box = [&](const char* key, const char* id, const Text& name, bool& value, bool enabled,
                         const Text& tooltip = {}) {
        toolui::CheckboxProps p;
        p.name = name;
        p.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        p.enabled = enabled;
        p.tooltip = tooltip;
        track(id, ui.child_id(key));
        const toolui::CheckResult r = toolui::checkbox(ui, key, p);
        if (r.changed) {
            value = r.checked;
            ui.invalidate();
        }
        return r.changed;
    };
    box("shaded", "mod:shaded", "editor.model.shaded"_k, u_.shaded, !analysis);
    box("wire", "mod:wire", "editor.model.wire"_k, u_.wireframe, !analysis);
    box("ortho", "mod:ortho", "editor.model.ortho"_k, u_.orthographic, !u_.outline.on);
    box("ground", "mod:ground", "editor.model.ground"_k, u_.ground, !analysis && !u_.outline.on);
    box("figure", "mod:figure", "editor.model.figure"_k, u_.figure, !analysis, "editor.model.figure_tip"_k);
    track("mod:reset_view", ui.child_id("reset"));
    if (toolui::button(ui, "reset", button_of("editor.model.reset_view"_k, !u_.outline.on)).clicked) {
        u_.yaw = 30;
        u_.pitch = 20;
        u_.zoom = 1;
        ui.invalidate();
    }
    if (box("paint", "mod:paint", "editor.model.paint"_k, u_.painting, true, "editor.model.paint_tip"_k)) {
        u_.paintPicking = u_.paintPlacing = false;
        if (u_.painting) u_.outline.on = false;
    }
    if (box("draw", "mod:draw", "editor.model.draw"_k, u_.outline.on, true, "editor.model.draw_tip"_k) && u_.outline.on)
        u_.painting = false;
    ui.close();

    if (u_.painting) {
        ModelPaintTool& t = host.paint();
        ui.row("channel", bar());
        std::vector<toolui::DropOption> options;
        for (const auto& c : kViewChannels) {
            toolui::DropOption o;
            o.key = paint_channel_name(c.channel);
            o.name = c.name;
            options.push_back(std::move(o));
        }
        toolui::DropDownProps p;
        p.name = "editor.model.channel_view"_k;
        p.options = options;
        p.value = paint_channel_name(t.settings.view);
        p.enabled = !t.stroking();
        p.layout = wide(140.0f);
        note(ui, "label", "editor.model.channel_view"_k);
        track("mod:paint:view", ui.child_id("view"));
        const toolui::DropDownResult r = toolui::drop_down(ui, "view", p);
        if (r.changed)
            for (const auto& c : kViewChannels)
                if (r.value == paint_channel_name(c.channel)) t.settings.view = c.channel;
        note(ui, "hint", "editor.model.paint_hint"_k);
        if (!t.settings.on[static_cast<std::size_t>(t.settings.view)])
            toned(ui, "unpainted", "editor.model.paint_not_in_view"_k, toolui::ColorRole::Danger);
        ui.close();
    } else if (!u_.outline.on) {
        ui.row("modes", bar());
        view_modes(ui, "mod", m.view_mode(), [&](ModelViewMode mode) { m.set_view_mode(mode); });
        ui.close();
        legend(ui, m.view_mode());
    }
}

// -------------------------------------------------------------------------------------------------------------- canvas --

void ModelPanel::canvas(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    viewId_ = ui.child_id("view");
    const Rect last = ui.last_rect(viewId_);
    const bool sized = last.w >= 1.0f && last.h >= 1.0f;
    viewSize_ = {last.w / scale_, last.h / scale_};
    if (sized) canvas_input(ui, host, viewId_);
    if (wantsCanvas_) {
        ui.set_focus(viewId_);
        wantsCanvas_ = false;
    }
    if (wheeled_ >= 0.0 && ui.now() - wheeled_ >= kWheelRest) wheeled_ = -1.0;  // at rest: the full picture
    u_.viewRect = last;

    auto picture = std::make_shared<toolui::Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    if (sized) {
        const auto [width, height] = picture_size(viewSize_);
        u_.viewK = last.w / static_cast<float>(width);
        // The mode, the brush and the outline each have their own rows above the view: after a change of one the
        // canvas has another height in the next build, so the picture is asked for then, once.
        const int rows = static_cast<int>(m.view_mode()) * 4 + (u_.painting ? 2 : 0) + (u_.outline.on ? 1 : 0);
        const bool moved = std::exchange(viewRows_, rows) != rows;
        if (moved && picture_.picture())
            ui.invalidate();
        else
            picture_.want(request(ui, host, width, height));
        if (picture_.pump()) {  // drawn here (tests, the autotest): it shows in this build
            const ModelPicture& p = *picture_.picture();
            if (shown_.show(p.image)) {
                u_.hasPicture = true;
                u_.pictureWidth = p.image.width;
                u_.renderMs = p.ms;
                ++u_.renderCount;
            }
        }
        toolui::CanvasPainter painter(ui, *picture, {0.0, 0.0, scale_, scale_}, {last.w, last.h}, 1.0f);
        if (u_.hasPicture) {
            toolui::CanvasImage image;
            image.rect = {0, 0, last.w, last.h};
            image.view = shown_.view();
            painter.px_image(image);
        }
        const ModelViewOptions o = view_options(host, width, height);
        const ModelViewCamera camera = model_view_camera(o, o.center, o.radius);
        if (u_.outline.on)
            outline_overlay(ui, painter, camera);
        else if (u_.painting)
            brush_overlay(ui, painter, camera, host);
    }

    toolui::NodeDesc desc = picture_node("editor.model.view"_k, std::move(picture));
    const bool paint = u_.painting, outline = u_.outline.on;
    desc.input.secondary = paint || outline;
    desc.input.pan = true;  // a press gives it the keyboard, and the middle button moves the view
    const bool gesture = u_.paint && paint && (u_.paint->stroking() || u_.paint->pending() || u_.paintArmed);
    desc.input.escape = gesture || outline;
    desc.input.confirms = gesture || outline;
    desc.input.motion = paint || outline;  // the brush and the cursor follow the pointer
    if (!paint && !outline) desc.tooltip = "editor.model.view_tip"_k;
    desc.value = Json{{"model", m.path()}, {"yaw", std::round(u_.yaw)}, {"pitch", std::round(u_.pitch)}};
    track("mod:view", viewId_);
    ui.leaf("view", desc);
    if (!sized) ui.invalidate();
}

void ModelPanel::canvas_input(Ui& ui, const ModelPanelHost& host, const std::string& id) {
    ModelerModel& m = *host.model;
    const toolui::Response r = ui.response(id);
    const auto [width, height] = picture_size(viewSize_);
    const float k = viewSize_.x > 0.0f ? static_cast<float>(width) / viewSize_.x : 1.0f;  // picture pixels per unit
    const bool paint = u_.painting, outline = u_.outline.on;
    const bool other = r.secondaryDrag || r.panDrag;
    const bool moved = r.dragging || r.dragStarted || r.dragEnded;
    pointerOn_ = r.hovered || r.pressed;
    pointerAt_ = {r.pointer.x * k, r.pointer.y * k};
    // In paint mode the left button paints and the other two orbit; in draw mode it draws and the other two pan.
    const bool orbit = !outline && (paint ? other : !other);
    if (orbit && moved && (r.dragDelta.x != 0.0f || r.dragDelta.y != 0.0f)) {
        u_.yaw -= r.dragDelta.x * 0.5f;
        u_.pitch = std::clamp(u_.pitch + r.dragDelta.y * 0.5f, -89.0f, 89.0f);
        while (u_.yaw > 180.0f) u_.yaw -= 360.0f;
        while (u_.yaw < -180.0f) u_.yaw += 360.0f;
        ui.invalidate();
    }
    const bool orbiting = orbit && r.dragging;
    const bool panning = outline && other && r.dragging;
    if (orbiting != orbiting_ || panning != panning_) ui.invalidate();  // the full picture follows the release
    orbiting_ = orbiting;
    panning_ = panning;
    u_.dragging = orbiting || panning;
    const float turned = notches(r);
    if (turned != 0.0f || r.pinch != 1.0f) {
        const float factor = std::pow(1.1f, -turned) * r.pinch;
        if (outline)
            u_.outline.zoom = std::clamp(u_.outline.zoom * factor, 0.2f, 20.0f);
        else
            u_.zoom = std::clamp(u_.zoom * factor, 0.2f, 8.0f);
        wheeled_ = ui.now();
        ui.invalidate();
    }

    const ModelViewOptions o = view_options(host, width, height);
    const ModelViewCamera camera = model_view_camera(o, o.center, o.radius);
    const bool canEdit = can_edit(host);
    if (outline) {
        ModelerUi::Outline& d = u_.outline;
        OutlineDraw& t = d.tool;
        outline_sync(m);
        t.set_view(camera, d.view, outline_step(d.step));
        std::optional<OutlineWrite> write;
        for (const toolui::FieldInput& in : r.input) {
            if (in.kind == toolui::FieldInput::Kind::Press && canEdit && !in.secondary && !r.panDrag &&
                !r.dragCancelled) {
                t.press(static_cast<double>(in.at.x * k), static_cast<double>(in.at.y * k));
                pressed_ = true;
            }
        }
        if (t.pressed()) {
            if (!canEdit || r.dragCancelled)
                t.abandon();  // (Play started under a drag, or the gesture was given up: nothing is written)
            else if (r.pressed)
                t.drag(static_cast<double>(pointerAt_.x), static_cast<double>(pointerAt_.y));
            else
                write = t.release(static_cast<double>(pointerAt_.x), static_cast<double>(pointerAt_.y));
        }
        if (!t.pressed()) pressed_ = false;
        if (other && moved && camera.focal > 0.0) {
            const float scale = k / static_cast<float>(camera.focal);
            d.center = d.center - camera.right * (r.dragDelta.x * scale) + camera.up * (r.dragDelta.y * scale);
            ui.invalidate();
        }
        for (const toolui::FieldInput& in : r.input) {
            if (in.kind != toolui::FieldInput::Kind::Key || !canEdit || write || in.repeat ||
                (in.modifiers & (toolui::mods::kCtrl | toolui::mods::kAlt | toolui::mods::kSuper)) != 0)
                continue;
            if (in.key == toolui::UiKey::Enter)
                write = t.close();
            else if (in.key == toolui::UiKey::Backspace || in.key == toolui::UiKey::Delete)
                write = t.erase();
            else if (in.key == toolui::UiKey::Escape && !t.cancel())
                d.on = false;  // nothing left to cancel: leave Draw mode
            ui.invalidate();
        }
        if (write) outline_write(host, *write);
        if (!r.input.empty() || r.pressed) ui.invalidate();
        return;
    }
    if (!paint) return;

    ModelPaintTool& t = host.paint();
    const auto hit_at = [&](float x, float y) {
        Vec3 origin, direction;
        camera.ray(static_cast<double>(x), static_cast<double>(y), origin, direction);
        return t.raycast(origin, direction);
    };
    const std::optional<PaintHit> before = u_.paintHit;
    u_.paintHit.reset();
    if (pointerOn_) u_.paintHit = hit_at(pointerAt_.x, pointerAt_.y);
    if (before.has_value() != u_.paintHit.has_value() ||
        (before && u_.paintHit && length(before->point - u_.paintHit->point) > 0.0f))
        ui.invalidate();
    if (!host.editing()) return;

    bool justPressed = false;
    Vec2 pressedAt = pointerAt_;
    for (const toolui::FieldInput& in : r.input) {
        if (in.kind == toolui::FieldInput::Kind::Key) {
            if (in.key == toolui::UiKey::Escape && !in.repeat && (t.stroking() || t.pending() || u_.paintArmed)) {
                t.cancel();
                u_.paintArmed = false;
                ui.invalidate();
            }
            continue;
        }
        if (in.kind != toolui::FieldInput::Kind::Press || in.secondary || r.panDrag || r.dragCancelled) continue;
        pressedAt = {in.at.x * k, in.at.y * k};
        const std::optional<PaintHit> hit = hit_at(pressedAt.x, pressedAt.y);
        u_.paintArmed = false;
        if (u_.paintPicking || (in.modifiers & toolui::mods::kAlt) != 0) {
            if (hit && t.pick(*hit)) u_.paintPicking = false;
        } else if (u_.paintPlacing) {
            if (hit) {
                t.settings.stencilPosition = hit->point;
                t.settings.stencilNormal = hit->normal;
                t.settings.stencilPlaced = true;
                u_.paintPlacing = false;
            }
        } else {
            u_.paintArmed = true;
            justPressed = true;
        }
        ui.invalidate();
    }
    if (r.dragCancelled && (t.stroking() || t.pending())) t.cancel();
    const bool down = r.pressed && !other;
    // A drag that starts beside the model begins its stroke where it reaches it. A click shorter than a frame begins
    // and ends in one.
    if (u_.paintArmed && (down || justPressed)) {
        const Vec2 from = justPressed ? pressedAt : pointerAt_;
        if (const std::optional<PaintHit> hit = hit_at(from.x, from.y)) {
            u_.paintArmed = false;
            if (t.begin(hit->point)) {
                u_.paintLastX = from.x;
                u_.paintLastY = from.y;
            }
            ui.invalidate();
        }
    }
    if (!down) u_.paintArmed = false;
    if (!t.stroking()) return;
    // The pointer may move far between two builds: the surface is read along its way, so the stroke follows the model.
    const float dx = pointerAt_.x - u_.paintLastX, dy = pointerAt_.y - u_.paintLastY;
    const int steps = 1 + static_cast<int>(std::min(std::sqrt(dx * dx + dy * dy) / 6.0f, 31.0f));
    if (dx != 0 || dy != 0)
        for (int i = 1; i <= steps; ++i) {
            const float f = static_cast<float>(i) / static_cast<float>(steps);
            if (const auto hit = hit_at(u_.paintLastX + dx * f, u_.paintLastY + dy * f)) t.add(hit->point);
        }
    u_.paintLastX = pointerAt_.x;
    u_.paintLastY = pointerAt_.y;
    if (!down) t.release();
    ui.invalidate();
}

// ------------------------------------------------------------------------------------------------------------ overlays --

void ModelPanel::brush_overlay(Ui& ui, toolui::CanvasPainter& painter, const ModelViewCamera& camera,
                               const ModelPanelHost& host) {
    ModelPaintTool& t = host.paint();
    const ModelPaintSettings& s = t.settings;
    const auto [width, height] = picture_size(viewSize_);
    const float k = static_cast<float>(width) > 0 ? viewSize_.x * scale_ / static_cast<float>(width) : 1.0f;
    const auto project = [&](Vec3 point, Vec2& out) {
        double x = 0, y = 0, depth = 0;
        if (!camera.project(point, x, y, depth)) return false;
        out = {static_cast<float>(x) * k, static_cast<float>(y) * k};
        return true;
    };
    // A circle of `radius` metres around `centre`, in the plane that faces `normal`.
    const auto ring = [&](Vec3 centre, Vec3 normal, float radius, Color color, float thickness) {
        const Vec3 n = normalize(normal);
        const Vec3 ref = std::fabs(n.y) > 0.99f ? Vec3{0, 0, -1} : Vec3{0, 1, 0};
        const Vec3 a = normalize(cross(ref, n)), b = cross(n, a);
        constexpr int kSteps = 48;
        std::array<Vec2, kSteps + 1> points{};
        for (int i = 0; i < kSteps; ++i) {
            const float angle = static_cast<float>(i) / kSteps * 6.2831853f;
            if (!project(centre + a * (std::cos(angle) * radius) + b * (std::sin(angle) * radius),
                         points[static_cast<std::size_t>(i)]))
                return;
        }
        points[kSteps] = points[0];
        painter.px_path(points, color, thickness);
    };
    // The outline of the stencil's rectangle, with the frame model.paint.stroke gives it (a decal's).
    const auto stencil = [&](Vec3 position, Vec3 normal, Color color) {
        const Vec3 n = normalize(normal);
        const Vec3 ref = std::fabs(n.y) > 0.99f ? Vec3{0, 0, -1} : Vec3{0, 1, 0};
        const Vec3 r = normalize(cross(ref, n)), up0 = cross(n, r);
        const float turn = s.stencilRotation * 0.017453293f;
        const Vec3 right = r * std::cos(turn) + up0 * std::sin(turn), up = up0 * std::cos(turn) - r * std::sin(turn);
        const float half = s.stencilSize * 0.5f;
        const Vec3 corners[4] = {position - right * half + up * half, position + right * half + up * half,
                                 position + right * half - up * half, position - right * half - up * half};
        std::array<Vec2, 5> points{};
        for (std::size_t i = 0; i < 4; ++i)
            if (!project(corners[i], points[i])) return;
        points[4] = points[0];
        painter.px_path(points, color, 1.5f);
        painter.px_line(points[0], points[1], color, 3.5f);  // the picture's top edge
    };
    if (s.stencil && s.stencilPlaced) stencil(s.stencilPosition, s.stencilNormal, Color::rgba8(120, 200, 255, 220));
    if (u_.paintHit) {
        const PaintHit& hit = *u_.paintHit;
        if (u_.paintPlacing) {
            stencil(hit.point, hit.normal, Color::rgba8(255, 220, 120));
        } else {
            ring(hit.point, hit.normal, s.radius, Color::rgba8(0, 0, 0, 200), 3.0f);
            ring(hit.point, hit.normal, s.radius, Color::rgba8(255, 255, 255), 1.0f);
            for (int mirror = 1; mirror < 8; ++mirror) {
                const bool mx = mirror & 1, my = mirror & 2, mz = mirror & 4;
                if ((mx && !s.mirrorX) || (my && !s.mirrorY) || (mz && !s.mirrorZ)) continue;
                const Vec3 flip{mx ? -1.0f : 1.0f, my ? -1.0f : 1.0f, mz ? -1.0f : 1.0f};
                ring({hit.point.x * flip.x, hit.point.y * flip.y, hit.point.z * flip.z},
                     {hit.normal.x * flip.x, hit.normal.y * flip.y, hit.normal.z * flip.z}, s.radius,
                     Color::rgba8(255, 255, 255, 110), 1.0f);
            }
        }
    }
    const bool painting = t.pending() || t.writing();
    if (painting || (!t.session() && t.error().empty())) {
        const std::string said =
            ui.strings().resolve(painting ? Text("editor.model.painting"_k) : Text("editor.model.preparing"_k));
        const toolui::CanvasTextLook look;
        const Vec2 size = painter.measure(said, look);
        painter.px_box({6, 6, size.x + 12, size.y + 8}, painter.color(toolui::ColorRole::Raised, 0.9f), 4.0f);
        painter.px_text({12, 10}, said, look);
    }
}

void ModelPanel::outline_overlay(Ui& ui, toolui::CanvasPainter& painter, const ModelViewCamera& camera) {
    ModelerUi::Outline& d = u_.outline;
    OutlineDraw& t = d.tool;
    t.set_view(camera, d.view, outline_step(d.step));
    const auto [width, height] = picture_size(viewSize_);
    const float w = viewSize_.x * scale_, h = viewSize_.y * scale_;
    const float k = width > 0 ? w / static_cast<float>(width) : 1.0f;
    const Color outlineColor = Color::rgba8(255, 200, 80), holeColor = Color::rgba8(110, 210, 255),
                draftColor = Color::rgba8(245, 245, 245), crossColor = Color::rgba8(255, 75, 55),
                gridColor = Color::rgba8(255, 255, 255, 22), axisColor = Color::rgba8(255, 255, 255, 70);
    const auto at = [&](OutlinePoint p, Vec2& out) {
        double x = 0, y = 0;
        if (!t.screen(p, x, y)) return false;
        out = {static_cast<float>(x) * k, static_cast<float>(y) * k};
        return true;
    };
    const auto line = [&](OutlinePoint a, OutlinePoint b, Color color, float thick) {
        Vec2 pa, pb;
        if (at(a, pa) && at(b, pb)) painter.px_line(pa, pb, color, thick);
    };
    const auto text = [&](float x, float y, toolui::ColorRole ink, const std::string& s) {
        toolui::CanvasTextLook look;
        look.color = ink;
        look.maxWidth = std::max(40.0f, viewSize_.x - 12.0f);
        const Vec2 size = painter.measure(s, look);
        const Vec2 p{x, y < 0 ? h + y - size.y : y};
        painter.px_box({p.x - 3, p.y - 1, size.x + 6, size.y + 2}, painter.color(toolui::ColorRole::Raised, 0.9f));
        painter.px_text(p, s, look);
    };
    const auto circle = [&](Vec2 c, float radius, Color color, float thick) {
        std::array<Vec2, 25> points{};
        for (int i = 0; i <= 24; ++i) {
            const float angle = static_cast<float>(i % 24) / 24.0f * 6.2831853f;
            points[static_cast<std::size_t>(i)] = {c.x + std::cos(angle) * radius, c.y + std::sin(angle) * radius};
        }
        painter.px_path(points, color, thick);
    };

    // The grid of the outline's plane, over what the picture shows of it.
    OutlinePoint lo{}, hi{};
    int corners = 0;
    const float pw = static_cast<float>(width), ph = static_cast<float>(height);
    for (const auto& [cx, cy] : {std::pair{0.0f, 0.0f}, std::pair{pw, 0.0f}, std::pair{0.0f, ph}, std::pair{pw, ph}}) {
        Vec3 origin, direction;
        camera.ray(static_cast<double>(cx), static_cast<double>(cy), origin, direction);
        OutlinePoint p;
        if (!t.plane().hit(origin, direction, p)) break;
        for (std::size_t c = 0; c < 2; ++c)
            lo[c] = corners ? std::min(lo[c], p[c]) : p[c], hi[c] = corners ? std::max(hi[c], p[c]) : p[c];
        ++corners;
    }
    if (corners == 4) {
        double step = outline_step(d.step);
        if (step <= 0) step = 0.1;
        while (step * camera.focal * static_cast<double>(length(t.plane().u)) < 8 && step < 1e6) step *= 10;
        for (std::size_t c = 0; c < 2; ++c) {
            const double first = std::ceil(lo[c] / step), last = std::floor(hi[c] / step);
            for (int i = 0; i < 400 && first + i <= last; ++i) {
                const double v = (first + i) * step;
                const OutlinePoint a = c == 0 ? OutlinePoint{v, lo[1]} : OutlinePoint{lo[0], v},
                                   b = c == 0 ? OutlinePoint{v, hi[1]} : OutlinePoint{hi[0], v};
                line(a, b, std::abs(v) < step / 2 ? axisColor : gridColor, 1.0f);
            }
        }
    } else {
        text(6, 6, toolui::ColorRole::Danger, ui.strings().resolve("editor.model.outline_edge_on"_k));
    }

    // The edited node's loops; an edge of the picked point that passes through another is red.
    const OutlineLoops& loops = t.loops();
    const std::optional<OutlinePick> picked = t.picked();
    for (std::size_t l = 0; l < loops.size(); ++l) {
        const ModelOutlineLoop& loop = loops[l];
        const std::size_t n = loop.size();
        for (std::size_t i = 0; i < n; ++i) {
            const bool moving =
                t.pressed() && picked && picked->loop == l && (picked->index == i || picked->index == (i + 1) % n);
            const bool bad = moving && t.crosses(loop[i], loop[(i + 1) % n]);
            line(loop[i], loop[(i + 1) % n], bad ? crossColor : l == 0 ? outlineColor : holeColor, bad ? 3.0f : 2.0f);
        }
        for (std::size_t i = 0; i < n; ++i) {
            Vec2 p;
            if (!at(loop[i], p)) continue;
            const bool mine = picked && picked->loop == l && picked->index == i;
            painter.px_dot(p, mine ? 5.5f : 3.5f, mine ? draftColor : l == 0 ? outlineColor : holeColor);
        }
    }

    // The drawing: its edges, the first point to close on, and the edge to where the mouse is.
    const ModelOutlineLoop& draft = t.draft();
    const std::vector<bool>& crossed = t.draft_crossings();
    for (std::size_t i = 0; i + 1 < draft.size(); ++i)
        line(draft[i], draft[i + 1], crossed[i] ? crossColor : draftColor, crossed[i] ? 3.0f : 2.0f);
    const bool closeCrosses = draft.size() >= 3 && t.crosses(draft.back(), draft.front());
    if (draft.size() >= 3)
        line(draft.back(), draft.front(), closeCrosses ? crossColor : Color::rgba8(245, 245, 245, 70), 1.0f);
    for (std::size_t i = 0; i < draft.size(); ++i) {
        Vec2 p;
        if (!at(draft[i], p)) continue;
        painter.px_dot(p, 3.5f, draftColor);
        if (i == 0) circle(p, 8.0f, draftColor, 1.5f);
    }
    OutlinePoint cursor{};
    const bool over = pointerOn_ && pointerAt_.x >= 0 && pointerAt_.y >= 0 && pointerAt_.x < pw && pointerAt_.y < ph &&
                      t.point_at(static_cast<double>(pointerAt_.x), static_cast<double>(pointerAt_.y), cursor);
    if (over) {
        if (!draft.empty()) line(draft.back(), cursor, t.crosses(draft.back(), cursor) ? crossColor : draftColor, 1.0f);
        Vec2 p;
        if (at(cursor, p)) circle(p, 4.0f, draftColor, 1.0f);
        text(6, 6, toolui::ColorRole::Text, std::format("x {}, y {} m", cursor[0], cursor[1]));
    }
    std::string status = t.message();
    if (status.empty() && closeCrosses) status = ui.strings().resolve("editor.model.outline_crosses"_k);
    if (status.empty() && t.drawing_hole()) status = ui.strings().resolve("editor.model.outline_hole_hint"_k);
    if (status.empty() && t.knob_points()) status = ui.strings().resolve("editor.model.outline_knob_points"_k);
    if (!status.empty()) text(6, -6, toolui::ColorRole::Text, status);
}

// ---------------------------------------------------------------------------------------------------- before and after --

void ModelPanel::pair_view(Ui& ui, const ModelPanelHost& host) {
    ModelerCompare& c = host.pair();
    if (c.state() == ModelerCompare::State::Empty) {
        note(ui, "empty", "editor.model.pair_empty"_k);
        return;
    }
    if (c.state() == ModelerCompare::State::Loading) {
        note(ui, "loading",
             Text("editor.model.pair_loading"_k, Json{{"before", c.before_path()}, {"after", c.after_path()}}));
        return;
    }
    if (c.state() == ModelerCompare::State::Failed || !c.sides()) {
        toned(ui, "failed", literal_text(c.error()), toolui::ColorRole::Danger);
        return;
    }
    const std::shared_ptr<const ModelCompareSides> sides = c.shared_sides();
    ui.row("modes", bar());
    view_modes(ui, "cmp", c.mode(), [&](ModelViewMode mode) { c.set_mode(mode); });
    toolui::CheckboxProps ortho;
    ortho.name = "editor.model.ortho"_k;
    ortho.value = c.orthographic() ? toolui::CheckState::On : toolui::CheckState::Off;
    track("cmp:ortho", ui.child_id("ortho"));
    const toolui::CheckResult flat = toolui::checkbox(ui, "ortho", ortho);
    if (flat.changed) {
        c.set_orthographic(flat.checked);
        ui.invalidate();
    }
    track("cmp:reset_view", ui.child_id("reset"));
    if (toolui::button(ui, "reset", button_of("editor.model.reset_view"_k)).clicked) {
        c.reset_view();
        ui.invalidate();
    }
    ui.close();
    legend(ui, c.mode());
    track("cmp:numbers", ui.child_id("numbers"));
    numbers_row(ui, c);

    const std::string holder = ui.child_id("panes");
    const Rect room = ui.last_rect(holder);
    const bool stacked = room.w > 0 && room.h > room.w;
    toolui::Layout panes = grown();
    panes.direction = stacked ? toolui::Direction::Column : toolui::Direction::Row;
    panes.gap = toolui::Space::X4;
    panes.align = toolui::Align::Stretch;
    ui.row("panes", panes);
    bool dragging = false;
    for (int i = 0; i < 2; ++i) {
        const std::string key = "pane" + std::to_string(i);
        toolui::Layout pane = grown();
        // equal halves of the direction they share; the other size stretches (a 0 there would hide them)
        (stacked ? pane.height : pane.width) = 0.0f;
        ui.column(key, pane);
        note(ui, "label",
             Text(i == 0 ? "editor.model.pair_before"_k : "editor.model.pair_after"_k,
                  Json{{"path", i == 0 ? c.before_path() : c.after_path()}}));
        const std::string id = ui.child_id("view");
        const Rect last = ui.last_rect(id);
        const bool sized = last.w >= 1.0f && last.h >= 1.0f;
        if (sized) {
            const toolui::Response r = ui.response(id);
            // the delta of the builds where the drag begins and ends counts too
            if ((r.dragging || r.dragStarted || r.dragEnded) && !r.panDrag &&
                (r.dragDelta.x != 0.0f || r.dragDelta.y != 0.0f)) {
                c.orbit(r.dragDelta.x, r.dragDelta.y);
                ui.invalidate();
            }
            dragging = dragging || r.dragging;
            const float turned = notches(r);
            if (turned != 0.0f) {
                c.zoom_by(-turned);
                ui.invalidate();
            }
        }
        u_.paneRect[i] = last;
        auto picture = std::make_shared<toolui::Canvas>();
        picture->width = last.w;
        picture->height = last.h;
        if (sized) {
            const auto [width, height] = picture_size({last.w / scale_, last.h / scale_});
            const ModelCompareSide& side = i == 0 ? sides->before : sides->after;
            const bool big = sides->before.mesh.indices.size() > kModelCoarseAbove * 3 ||
                             sides->after.mesh.indices.size() > kModelCoarseAbove * 3;
            const int shrink = u_.paneDragging ? 2 : 1;
            ModelPictureRequest r;
            r.subject = std::hash<std::string>{}(c.before_path() + "\n" + c.after_path());
            r.options = c.options(std::max(kViewMin, width / shrink), std::max(kViewMin, height / shrink),
                                  u_.paneDragging || big ? 1 : 2);
            r.options.textureSizes = side.textureSizes;
            r.hold = sides;
            r.mesh = &side.mesh;
            r.coarse = u_.paneDragging && side.mesh.indices.size() > kModelCoarseAbove * 3;
            if (const ModelPicture* before = panes_[i].picture(); before && before->mesh == r.mesh)
                r.proxy = before->proxy;
            std::uint64_t made = 1469598103934665603ULL;
            mix(made, c.revision());
            mix(made,
                static_cast<std::uint64_t>(r.options.width) * 4096 + static_cast<std::uint64_t>(r.options.height));
            mix(made, static_cast<std::uint64_t>(r.options.supersample) * 2 + (r.coarse ? 1 : 0));
            mix(made, r.subject);
            r.key = made;
            paneWanted_[i] = made;
            paneWantedRevision_[i] = c.revision();
            panes_[i].want(std::move(r));
            if (panes_[i].pump()) {
                const ModelPicture& p = *panes_[i].picture();
                if (paneShown_[i].show(p.image)) {
                    ++u_.paneRenders[i];
                    if (p.key == paneWanted_[i]) u_.paneRevision[i] = paneWantedRevision_[i];
                    if (u_.hashPanes) {
                        std::uint64_t hash = 1469598103934665603ULL;
                        for (const std::uint8_t byte : p.image.rgba) mix(hash, byte);
                        u_.paneHash[i] = hash;
                    }
                }
            }
            if (paneShown_[i].texture) {
                toolui::CanvasPainter painter(ui, *picture, {0.0, 0.0, scale_, scale_}, {last.w, last.h}, 1.0f);
                toolui::CanvasImage image;
                image.rect = {0, 0, last.w, last.h};
                image.view = paneShown_[i].view();
                painter.px_image(image);
            }
        }
        toolui::NodeDesc desc = picture_node(
            Text(i == 0 ? "editor.model.pair_view_before"_k : "editor.model.pair_view_after"_k), std::move(picture));
        desc.tooltip = "editor.model.pair_view_tip"_k;
        track("cmp:view" + std::to_string(i), id);
        ui.leaf("view", desc);
        if (!sized) ui.invalidate();
        ui.close();
    }
    if (dragging != u_.paneDragging) ui.invalidate();
    u_.paneDragging = dragging;
    ui.close();
}

}  // namespace fa::editor
