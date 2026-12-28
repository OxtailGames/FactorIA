#include "particle_panel.h"

#include <algorithm>
#include <array>
#include <bit>
#include <charconv>
#include <cmath>
#include <format>

#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kNames = 150.0f;    // the column of part names of the timeline, logical units
constexpr float kStacked = 620.0f;  // narrower than this the fields go under the preview
constexpr std::size_t kMaxParts = 16;
constexpr std::size_t kMaxDots = 4000;  // particles the preview draws

constexpr std::array<const char*, 19> kEssentials = {
    "burst",  "rate",    "lifetime",     "lifetimeVariance", "speed",        "speedVariance", "direction",
    "spread", "gravity", "startSize",    "endSize",          "sizeVariance", "startColor",    "endColor",
    "blend",  "texture", "maxParticles", "worldSpace",       "drag"};
// The emitter fields that have their own place in the panel: curves and gradients, over the fold and under it.
constexpr std::array<const char*, 4> kCurves = {"colorGradient", "sizeCurve", "speedCurve", "alphaCurve"};
constexpr std::array<const char*, 2> kTrailCurves = {"trailWidthCurve", "trailGradient"};

enum Group : int { kEssential, kOther, kAll };

template <class List>
bool one_of(const List& list, const std::string& name) {
    return std::any_of(list.begin(), list.end(), [&](const char* n) { return name == n; });
}

FieldInfo field_of(const char* name, FieldKind kind, const char* doc, float lo = 0, float hi = 0) {
    FieldInfo f;
    f.name = name;
    f.kind = kind;
    f.doc = doc;
    f.minValue = lo;
    f.maxValue = hi;
    return f;
}

const TypeInfo* component_type(const char* name) {
    ensure_builtin_components();
    return TypeRegistry::global().find(name);
}

toolui::Layout row_layout(bool wrap = true) {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.wrap = wrap;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

toolui::Layout filling() {
    toolui::Layout layout;
    layout.grow = 1.0f;
    layout.minWidth = layout.minHeight = 0.0f;
    return layout;
}

void note(toolui::Ui& ui, std::string_view key, const Text& text, toolui::ColorRole ink = toolui::ColorRole::TextDim,
          const Text& tooltip = {}) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.tooltip = tooltip;
    desc.input.hover = !tooltip.empty();
    desc.look.tabular = true;
    desc.look.wrap = true;
    desc.decor.ink = ink;
    desc.layout.shrink = 0.0f;
    ui.leaf(key, desc);
}

std::string number_key(std::size_t i) { return std::to_string(i); }

int index_of_key(std::string_view key) {
    if (key.starts_with('c')) key.remove_prefix(1);
    int i = -1;
    std::from_chars(key.data(), key.data() + key.size(), i);
    return i;
}

}  // namespace

bool particle_tick(ParticlePlayback& state, const ParticleModel& model, ParticlePreview& preview, double dt) {
    if (!model.is_open() || !model.valid()) return false;
    preview.begin_frame();
    preview.set_document(model.doc());  // the document as it is now, a drag in progress included
    preview.catch_up();                 // a seek or an edit rebuilds one bounded share of its steps a frame
    if (!model.doc()) return false;
    if (!state.playing || state.scrubbing) return preview.catching_up();
    const double step = std::clamp(dt, 0.0, 0.1) * double(state.speed);
    if (preview.time() < preview.timeline_length()) {
        preview.advance(step);
    } else if (!state.loop) {
        state.playing = false;
    } else if ((state.loopWait += step) >= 0.4) {
        state.loopWait = 0.0;
        preview.seek(0.0);
    }
    return state.playing || preview.catching_up();
}

// ----------------------------------------------------------------------------------------------- what the fields ask --

class ParticlePanel::Fields final : public InspectorHost {
public:
    Fields(ParticlePanel& panel, const ParticleHost& host) : panel_(panel), host_(host) {}

    toolui::ColorAt dropper() override { return host_.dropper; }
    std::span<const toolui::DropOption> asset_options(const std::string& type, bool looked,
                                                      std::uint64_t& revision) override {
        revision = 0;
        return host_.assets ? host_.assets(type, looked, revision) : std::span<const toolui::DropOption>{};
    }
    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override {
        revision = 1;
        return {};
    }
    std::string entity_label(const std::string& id) override { return id; }
    Json full_value(const std::string&, const std::string&) override { return {}; }
    FieldRange range(const std::string&, const std::string&, std::size_t, std::size_t) override { return {}; }
    Result<Json> material_info(const std::string&) override { return Error{"an effect has no materials", ""}; }
    void edit(const std::string&, const std::string&, const InspectorChange&) override {}
    void named(const std::string& name, std::string_view node, bool /*enabled*/) override {
        panel_.node(name, std::string(node));
        // The curves and gradients of a part have a shorter name too.
        const std::size_t at = name.rfind('/');
        if (at == std::string::npos) return;
        const std::string leaf = name.substr(at + 1);
        if (leaf == "colorGradient" || leaf == "trailGradient")
            panel_.node("pt:grad:" + leaf, std::string(node) + "/colors");  // the stops of colour
        else if (leaf.ends_with("Curve") || leaf == "fade")
            panel_.node("pt:curve:" + leaf, std::string(node) + "/view");  // the picture of the curve
    }

private:
    ParticlePanel& panel_;
    const ParticleHost& host_;
};

// ------------------------------------------------------------------------------------------------------------ panel --

ParticlePanel::ParticlePanel() { add_builtin_drawers(drawers_); }

void ParticlePanel::opened() {
    view_ = {};
    timelineView_ = {};
    clipSelection_.clear();
    partSelection_.clear();
    clips_.tracks.clear();
    clips_.markers.clear();
    clips_.seconds = 0.0;
    clips_.changed();
    clipsAt_ = 0;
    synced_ = -2;
    fieldFilter_.clear();
}

void ParticlePanel::focus_keys() { wantsFocus_ = true; }

const Json& ParticlePanel::defaults(const TypeInfo& type) {
    auto it = defaults_.find(type.name);
    if (it == defaults_.end()) {
        DefaultObject object(type);
        it = defaults_.emplace(type.name, object_to_json(type, object.get(), true, false)).first;
    }
    return it->second;
}

std::optional<Vec2> ParticlePanel::time_px(const toolui::Ui& ui, double seconds, double yFraction) const {
    const Rect r = ui.last_rect(timelineId_);
    if (r.w <= 0.0f || r.h <= 0.0f) return std::nullopt;
    const double x = double(r.x) + (seconds - timelineView_.x) * timelineView_.zoomX * double(ui.scale());
    return Vec2{float(x), float(double(r.y) + yFraction * double(r.h))};
}

std::optional<Vec2> ParticlePanel::world_px(const toolui::Ui& ui, float x, float y) const {
    const Rect r = ui.last_rect(canvasId_);
    if (r.w <= 0.0f || r.h <= 0.0f) return std::nullopt;
    const double scale = view_.zoomX * double(ui.scale());
    return Vec2{float(double(r.x) + (double(x) - view_.x) * scale),
                float(double(r.y) + (double(-y) - view_.y) * scale)};
}

void ParticlePanel::toggle_play(const ParticleHost& host) {
    ParticlePlayback& s = *host.state;
    s.playing = !s.playing;
    s.loopWait = 0.0;
    if (s.playing && host.preview->time() >= host.preview->timeline_length()) host.preview->seek(0.0);
}

// Several parts go in one edit, so that one undo brings them all back.
void ParticlePanel::remove_parts(const ParticleHost& host, const std::vector<int>& parts) {
    ParticleModel& m = *host.model;
    if (!host.canEdit || parts.empty()) return;
    if (parts.size() == 1) {
        host.edited(m.remove_field("/parts/" + std::to_string(parts.front()), "Remove part"));
        return;
    }
    const Json& doc = m.saved_json();
    if (!doc.is_object() || !doc.contains("parts") || !doc["parts"].is_array()) return;
    Json kept = Json::array();
    for (std::size_t i = 0; i < doc["parts"].size(); ++i)
        if (std::find(parts.begin(), parts.end(), int(i)) == parts.end()) kept.push_back(doc["parts"][i]);
    host.edited(m.set_field("/parts", kept, "Remove parts"));
}

void ParticlePanel::declare(toolui::Ui& ui, const ParticleHost& host) {
    nodes_.clear();
    after_.clear();
    rootId_ = ui.child_id("particles");
    const Rect last = ui.last_rect(rootId_);
    toolui::NodeDesc root;
    root.kind = "particlePanel";
    root.role = toolui::Role::Group;
    root.name = "editor.panel.particle"_k;
    root.layout = filling();
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;  // it takes none itself: a press on a button leaves the keys where they were
    if (wantsFocus_ && !timelineId_.empty() && ui.find(timelineId_)) {
        ui.set_focus(timelineId_);
        wantsFocus_ = false;
    }
    ui.open("particles", root);

    ParticleModel* m = host.model;
    if (!host.hasProject || !m || !host.preview || !host.state) {
        note(ui, "no-project", "editor.particle.noProject"_k);
        ui.close();
        return;
    }
    declare_toolbar(ui, host);
    if (m->is_open() && m->conflict()) {
        ui.row("conflict", row_layout());
        note(ui, "text", "editor.particle.conflict"_k, toolui::ColorRole::Danger);
        toolui::ButtonProps reload;
        reload.name = "editor.particle.reload"_k;
        reload.tooltip = "editor.particle.conflictTip"_k;
        node("pt:conflict_reload", ui.child_id("reload"));
        if (toolui::button(ui, "reload", reload).clicked && host.reload) host.reload();
        ui.close();
    }
    if (!m->is_open()) {
        note(ui, "help", "editor.particle.help"_k);
        note(ui, "help2", "editor.particle.help2"_k);
        if (!host.openError.empty()) note(ui, "open-error", literal_text(host.openError), toolui::ColorRole::Danger);
    } else if (!m->valid()) {
        note(ui, "invalid", "editor.particle.invalid"_k, toolui::ColorRole::Danger);
        note(ui, "why", literal_text(m->error()), toolui::ColorRole::Danger);
        note(ui, "fix", "editor.particle.fix"_k);
    } else {
        if (!host.canEdit) note(ui, "running", "editor.particle.gameRuns"_k, toolui::ColorRole::Text);
        declare_timeline(ui, host);
        const float width = last.w > 0.0f ? last.w / ui.scale() : 1000.0f;
        const float height = last.h > 0.0f ? last.h / ui.scale() : 500.0f;
        const bool stacked = width < kStacked;
        toolui::SplitterProps split;
        split.name = "editor.particle.split"_k;
        split.direction = stacked ? toolui::Direction::Column : toolui::Direction::Row;
        split.size = stacked ? std::max(96.0f, height * 0.3f) : std::max(220.0f, width * 0.42f);
        split.min = stacked ? 64.0f : 180.0f;
        split.minOther = stacked ? 96.0f : 300.0f;
        split.layout = filling();
        toolui::splitter(
            ui, stacked ? "stack" : "split", split, [&] { declare_preview(ui, host); },
            [&] { declare_side(ui, host); });
    }
    // The fields of the part shown are declared by now: what was typed in one is written, in that part.
    if (!after_.empty()) {
        for (const std::function<void()>& act : after_) act();
        after_.clear();
        ui.invalidate();
    }
    ui.close();
}

// ---------------------------------------------------------------------------------------------------------- toolbar --

void ParticlePanel::declare_toolbar(toolui::Ui& ui, const ParticleHost& host) {
    ParticleModel& m = *host.model;
    ParticlePlayback& s = *host.state;
    if (host.files && filesRevision_ != host.filesRevision) {
        fileOptions_.clear();
        for (const std::string& f : *host.files) fileOptions_.push_back({.key = f, .name = literal_text(f)});
        filesRevision_ = host.filesRevision;
    }
    ui.row("toolbar", row_layout());
    node("pt:open", ui.child_id("open"));
    filesListId_ = ui.child_id("open.list");
    toolui::DropDownProps files;
    files.name = "editor.particle.file"_k;
    files.options = fileOptions_;
    files.revision = filesRevision_ + 1;
    files.value = m.path();
    files.tooltip = fileOptions_.empty() ? Text("editor.particle.noFiles"_k) : Text("editor.particle.fileTip"_k);
    files.enabled = !fileOptions_.empty();
    files.reason = "editor.particle.noFiles"_k;
    files.layout.width = 220.0f;
    files.layout.shrink = 1.0f;
    const toolui::DropDownResult picked = toolui::drop_down(ui, "open", files);
    const std::string chosen = picked.changed && picked.value != m.path() ? picked.value : std::string();

    const auto button = [&](const char* key, const char* at, toolui::ButtonProps props) {
        node(at, ui.child_id(key));
        return toolui::button(ui, key, props).clicked;
    };
    {
        toolui::ButtonProps p;
        p.name = "editor.particle.new"_k;
        p.icon = toolui::Icon::FileNew;
        p.tooltip = "editor.particle.newTip"_k;
        p.enabled = host.canEdit;
        p.reason = "editor.particle.stopFirst"_k;
        if (button("new", "pt:new", p) && host.create) host.create();
    }
    if (!chosen.empty() && host.open) host.open(chosen);
    if (!m.is_open()) {
        ui.close();
        return;
    }
    {
        toolui::ButtonProps p;
        p.name = s.playing ? Text("editor.particle.pause"_k) : Text("editor.particle.play"_k);
        p.icon = s.playing ? toolui::Icon::Pause : toolui::Icon::Play;
        p.shortcut = {toolui::UiKey::Space};
        p.tooltip = "editor.particle.playTip"_k;
        if (button("play", "pt:play", p)) toggle_play(host);
    }
    {
        toolui::ButtonProps p;
        p.name = "editor.particle.restart"_k;
        p.tooltip = "editor.particle.restartTip"_k;
        if (button("restart", "pt:restart", p)) {
            host.preview->seek(0.0);
            s.playing = true;
            s.loopWait = 0.0;
        }
    }
    const auto check = [&](const char* key, const char* at, const Text& name, const Text& tip, bool& value) {
        toolui::CheckboxProps p;
        p.name = name;
        p.tooltip = tip;
        p.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        node(at, ui.child_id(key));
        const toolui::CheckResult r = toolui::checkbox(ui, key, p);
        if (r.changed) value = r.checked;
    };
    check("loop", "pt:loop", "editor.particle.loop"_k, "editor.particle.loopTip"_k, s.loop);
    {
        toolui::ButtonProps p;
        p.name = "editor.particle.reload"_k;
        p.tooltip = "editor.particle.reloadTip"_k;
        if (button("reload", "pt:reload", p) && host.reload) host.reload();
    }
    const auto slider = [&](const char* key, const char* at, const Text& name, const Text& tip, float& value, double lo,
                            double hi) {
        ui.row(std::string(key) + "-group", row_layout(false));
        note(ui, "label", name);
        toolui::SliderProps p;
        p.name = name;
        p.tooltip = tip;
        p.value = double(value);
        p.min = lo;
        p.max = hi;
        p.layout.width = 100.0f;
        node(at, ui.child_id(key));
        const auto r = toolui::slider(ui, key, p);
        if (r.changed || r.cancelled) value = float(std::clamp(r.value, lo, hi));
        ui.close();
    };
    slider("speed", "pt:speed", "editor.particle.speed"_k, "editor.particle.speedTip"_k, s.speed, 0.1, 2.0);
    {
        ui.row("seed-group", row_layout(false));
        note(ui, "label", "editor.particle.seed"_k);
        toolui::NumberFieldProps p;
        p.name = "editor.particle.seed"_k;
        p.tooltip = "editor.particle.seedTip"_k;
        p.value = double(host.preview->seed());
        p.min = 0.0;
        p.max = 99999.0;
        p.step = 1.0;
        p.decimals = 0;
        p.layout.width = 76.0f;
        node("pt:seed", ui.child_id("seed"));
        const auto r = toolui::number_field(ui, "seed", p);
        if (r.changed || r.cancelled)
            host.preview->set_seed(std::uint32_t(std::llround(std::clamp(r.value, 0.0, 99999.0))));
        ui.close();
    }
    slider("zoom", "pt:zoom", "editor.particle.zoom"_k, "editor.particle.zoomTip"_k, s.zoom, 0.25, 6.0);
    check("grid", "pt:grid", "editor.particle.grid"_k, "editor.particle.gridTip"_k, s.grid);
    if (!m.status().empty()) note(ui, "status", literal_text(m.status()));
    ui.close();
}

// --------------------------------------------------------------------------------------------------------- timeline --

void ParticlePanel::declare_timeline(toolui::Ui& ui, const ParticleHost& host) {
    ParticleModel& m = *host.model;
    ParticlePlayback& s = *host.state;
    ParticlePreview& preview = *host.preview;
    preview.set_document(m.doc());
    const std::vector<ParticlePartInfo> parts = m.parts();
    if (s.selectedPart >= int(parts.size())) s.selectedPart = int(parts.size()) - 1;

    const double length = std::max(0.001, preview.timeline_length());
    if (clipsAt_ != m.doc_revision() || clips_.seconds != length) {
        const bool other = clips_.seconds != length;
        clipsAt_ = m.doc_revision();
        clips_.tracks.clear();
        clips_.markers.clear();
        for (const ParticlePartInfo& p : parts) {
            const bool lasts = p.type == "emitter" || p.type == "light";
            const std::string name = p.name.empty() ? p.type : p.name;
            clips_.tracks.push_back({number_key(std::size_t(p.index)),
                                     std::format("{}  {}", p.index, name),
                                     {{.key = "c" + number_key(std::size_t(p.index)),
                                       .name = name,
                                       .start = p.at,
                                       .length = lasts ? p.duration : 0.0,
                                       .movable = false,
                                       .trimmable = false}}});
        }
        if (m.doc()) clips_.markers.push_back({"", m.doc()->duration});
        clips_.seconds = length;
        clips_.changed();
        if (other) timelineView_.request = toolui::CanvasRequest::Fit;
    }
    if (synced_ != s.selectedPart) {
        synced_ = s.selectedPart;
        clipSelection_.clear();
        partSelection_.clear();
        if (s.selectedPart >= 0) {
            clipSelection_.select("c" + std::to_string(s.selectedPart));
            partSelection_.select(std::to_string(s.selectedPart));
        }
    }

    toolui::TimelineViewProps p;
    p.name = "editor.particle.timeline"_k;
    p.model = &clips_;
    p.view = &timelineView_;
    p.selection = &clipSelection_;
    p.playhead = preview.target_time();
    p.snap = false;
    p.names = kNames;
    p.placeholder = "editor.particle.noParts"_k;
    p.tooltip = "editor.particle.timelineTip"_k;
    const float rows = float(std::clamp<std::size_t>(parts.size(), 1, 6));
    p.layout.height = toolui::kTimelineRuler + float(toolui::kTimelineRow) * rows + 6.0f;
    p.layout.shrink = 0.0f;
    timelineId_ = ui.child_id("timeline");
    node("pt:timeline", timelineId_);
    const toolui::TimelineViewResult r = toolui::timeline_view(ui, "timeline", p);
    if (r.seek) {
        s.playing = false;
        preview.seek(*r.seek);
    }
    s.scrubbing = r.scrubbing;
    if (r.playPause) toggle_play(host);
    if (r.changed) {
        const int i = index_of_key(clipSelection_.cursor);
        if (i >= 0 && clipSelection_.contains(clipSelection_.cursor)) {
            after_.push_back([this, &s, i] {
                s.selectedPart = synced_ = i;
                partSelection_.select(std::to_string(i));
            });
        }
    }
    if (!r.remove.empty()) {
        std::vector<int> gone;
        for (const std::string& key : r.remove) gone.push_back(index_of_key(key));
        after_.push_back([this, &host, gone = std::move(gone)] { remove_parts(host, gone); });
    }
}

// ---------------------------------------------------------------------------------------------------------- preview --

void ParticlePanel::declare_preview(toolui::Ui& ui, const ParticleHost& host) {
    ParticleModel& m = *host.model;
    ParticlePlayback& s = *host.state;
    ParticlePreview& preview = *host.preview;
    ui.column("preview", filling());

    // What is on the canvas, as one number: it is drawn again only when this moves.
    std::uint64_t drawn = 0xcbf29ce484222325ull;
    const auto mix = [&drawn](std::uint64_t v) { drawn = (drawn ^ v) * 0x100000001b3ull; };
    mix(std::bit_cast<std::uint64_t>(preview.time()));
    mix(m.doc_revision());
    mix(preview.seed());
    mix(preview.dots().size());
    mix(std::bit_cast<std::uint32_t>(s.zoom));
    mix(s.grid ? 1u : 2u);
    mix(m.doc() ? 1u : 2u);

    view_.zoomX = view_.zoomY = double(s.zoom);
    toolui::CanvasViewProps c;
    c.name = "editor.particle.preview"_k;
    c.view = &view_;
    c.grid = false;
    c.movable = false;
    c.multiple = false;
    c.limits.minZoomX = c.limits.minZoomY = 0.25;
    c.limits.maxZoomX = c.limits.maxZoomY = 6.0;
    // The effect's position stays in the middle: the preview is not panned.
    c.constrain = [&ui](toolui::CanvasView& v, Vec2 size) {
        v.x = -double(size.x) / double(ui.scale()) / (2.0 * v.zoomX);
        v.y = -double(size.y) / double(ui.scale()) / (2.0 * v.zoomY);
    };
    c.drawRevision = drawn | 1u;
    c.tooltip = "editor.particle.previewTip"_k;
    c.layout = filling();
    c.underlay = [&](toolui::CanvasPainter& painter) {
        if (s.grid) painter.grid(true, true, 50.0);
        const Color axis = painter.color(toolui::ColorRole::TextDim, 0.6f);
        painter.line({-8.0 / double(s.zoom), 0.0}, {8.0 / double(s.zoom), 0.0}, axis);
        painter.line({0.0, -8.0 / double(s.zoom)}, {0.0, 8.0 / double(s.zoom)}, axis);
        if (!m.doc()) return;
        for (const PreviewLight& light : preview.lights()) {
            const float radius = std::min(light.radius * s.zoom, 2000.0f);
            Color color = light.color;
            color.a *= std::clamp(0.05f * light.intensity, 0.0f, 0.5f);
            for (int ring = 1; ring <= 6; ++ring)
                painter.dot({double(light.x), double(light.y)}, radius * float(ring) / 6.0f, color);
        }
        std::size_t drawnDots = 0;
        for (const PreviewDot& dot : preview.dots()) {
            if (++drawnDots > kMaxDots) break;
            const float radius = std::max(0.75f, dot.size * 0.5f * s.zoom);
            Color color = dot.color;
            if (dot.additive) color.a *= 0.8f;
            Color halo = color;
            halo.a *= 0.45f;
            const toolui::CanvasPoint at{double(dot.x), double(dot.y)};
            painter.dot(at, radius, halo);
            painter.dot(at, radius * 0.6f, color);
        }
    };
    canvasId_ = ui.child_id("canvas");
    node("pt:canvas", canvasId_);
    const toolui::CanvasViewResult r = toolui::canvas_view(ui, "canvas", c);
    if (r.viewChanged && float(view_.zoomX) != s.zoom) {
        s.zoom = std::clamp(float(view_.zoomX), 0.25f, 6.0f);
        ui.invalidate();
    }

    if (!m.doc()) note(ui, "broken", "editor.particle.broken"_k, toolui::ColorRole::Danger);
    const bool behind = preview.catching_up();
    note(ui, "stats",
         Text(behind ? "editor.particle.statsBehind"_k : "editor.particle.stats"_k,
              Json{{"time", std::format("{:.2f}", preview.time())},
                   {"particles", preview.live_particles()},
                   {"emitters", preview.live_emitters()},
                   {"lights", preview.lights().size()},
                   {"target", std::format("{:.2f}", preview.target_time())}}));
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------- side --

void ParticlePanel::declare_side(toolui::Ui& ui, const ParticleHost& host) {
    ParticleModel& m = *host.model;
    toolui::ScrollAreaProps scroll;
    scroll.name = "editor.particle.fields"_k;
    scroll.layout = filling();
    scrollId_ = ui.child_id("side");
    node("pt:side", scrollId_);
    toolui::scroll_area(ui, "side", scroll, [&] {
        declare_parts(ui, host);

        toolui::SectionProps effect;
        effect.name = "editor.particle.effect"_k;
        toolui::section(ui, "effect", effect, [&] {
            static const FieldInfo kDoc =
                field_of("doc", FieldKind::String, "What the effect is and where the game plays it.");
            static const FieldInfo kDuration = field_of(
                "duration", FieldKind::Float,
                "Length of the effect in seconds. Left out (the default): until the last part has started and ended. "
                "A part that starts after it is an error.",
                0.05f, 30.0f);
            static const TypeInfo kEffect = [] {
                TypeInfo t;
                t.name = "VfxDoc";
                return t;
            }();
            ui.edit_target(m.path());
            const Json& doc = m.shown_json();
            const bool isObject = doc.is_object();
            const Json text = isObject && doc.contains("doc") ? doc["doc"] : Json("");
            const bool hasText = isObject && doc.contains("doc");
            const bool hasDuration = isObject && doc.contains("duration");
            const Json duration = hasDuration ? doc["duration"] : Json(m.doc() ? m.doc()->duration : 0.0);
            field(ui, host, kEffect, kDoc, "/doc", text, hasText);
            field(ui, host, kEffect, kDuration, "/duration", duration, hasDuration);
        });

        const std::vector<VfxIssue>& issues = m.issues();
        if (!issues.empty()) {
            toolui::SectionProps problems;
            problems.name = Text("editor.particle.problems"_k, Json{{"count", issues.size()}});
            problems.defaultOpen = std::any_of(issues.begin(), issues.end(), [](const VfxIssue& i) { return i.error; });
            node("pt:problems", ui.child_id("problems"));
            toolui::section(ui, "problems", problems, [&] {
                for (std::size_t i = 0; i < issues.size(); ++i)
                    note(ui, number_key(i), literal_text(issues[i].pointer + ": " + issues[i].message),
                         issues[i].error ? toolui::ColorRole::Danger : toolui::ColorRole::Text,
                         literal_text(issues[i].hint));
            });
        }
        declare_part(ui, host);
    });
}

void ParticlePanel::declare_parts(toolui::Ui& ui, const ParticleHost& host) {
    ParticleModel& m = *host.model;
    ParticlePlayback& s = *host.state;
    const std::vector<ParticlePartInfo> parts = m.parts();
    const bool editable = host.canEdit && m.valid();

    std::vector<toolui::VectorModel::Item> items;
    for (const ParticlePartInfo& p : parts)
        items.push_back(
            {.key = number_key(std::size_t(p.index)),
             .text = std::format("{}  {}  {}  {:.2f} s", p.index, p.type, p.name.empty() ? "-" : p.name, p.at),
             .icon = std::nullopt});
    const bool same = items.size() == parts_.items.size() &&
                      std::equal(items.begin(), items.end(), parts_.items.begin(),
                                 [](const auto& a, const auto& b) { return a.key == b.key && a.text == b.text; });
    if (!same) {
        parts_.items = std::move(items);
        parts_.changed();
    }
    toolui::ListProps list;
    list.name = "editor.particle.parts"_k;
    list.model = &parts_;
    list.selection = &partSelection_;
    list.multiple = false;
    list.placeholder = "editor.particle.noParts"_k;
    const float rows = float(std::clamp<std::size_t>(parts.size(), 1, 6));
    list.layout.height = ui.theme().size(toolui::Size::Control) * rows + 8.0f;
    list.layout.shrink = 0.0f;
    const std::string listId = ui.child_id("parts");
    for (const toolui::VectorModel::Item& item : parts_.items)
        node("pt:part:" + item.key, toolui::view_row_id(listId, item.key));
    const toolui::ListResult picked = toolui::list(ui, "parts", list);
    if (picked.changed) {
        const int i = index_of_key(partSelection_.cursor);
        if (i >= 0 && partSelection_.contains(partSelection_.cursor)) {
            after_.push_back([&s, i] { s.selectedPart = i; });
        }
    }
    if (!picked.remove.empty()) {
        std::vector<int> gone;
        for (const std::string& key : picked.remove) gone.push_back(index_of_key(key));
        after_.push_back([this, &host, gone = std::move(gone)] { remove_parts(host, gone); });
    }

    ui.row("part-actions", row_layout());
    const bool full = parts.size() >= kMaxParts;
    const auto button = [&](const char* key, const char* at, const Text& name, std::optional<toolui::Icon> icon,
                            const Text& tip, bool enabled, const Text& why) {
        toolui::ButtonProps p;
        p.name = name;
        p.icon = icon;
        p.tooltip = tip;
        p.enabled = enabled;
        p.reason = why;
        node(at, ui.child_id(key));
        return toolui::button(ui, key, p).clicked;
    };
    const Text why = !editable ? Text("editor.particle.stopFirst"_k) : Text("editor.particle.full"_k);
    const auto add = [&](const char* type, const std::string& what) {
        after_.push_back([&m, &s, &host, type, what] {
            const ParticleEditOutcome out =
                m.add_item("/parts", ParticleModel::starter_part(type, what), -1, std::string("Add ") + type);
            host.edited(out);
            if (out.ok) s.selectedPart = int(m.parts().size()) - 1;
        });
    };
    const bool room = editable && !full;
    const auto plus = toolui::Icon::Add;
    if (button("emitter", "pt:add_emitter", "editor.particle.emitter"_k, plus, "editor.particle.addEmitter"_k, room,
               why))
        add("emitter", "");
    if (button("light", "pt:add_light", "editor.particle.light"_k, plus, "editor.particle.addLight"_k, room, why))
        add("light", "");
    if (button("sound", "pt:add_sound", "editor.particle.sound"_k, plus, "editor.particle.addSound"_k, room, why)) {
        const std::string clip = host.firstSound ? host.firstSound() : std::string();
        if (!clip.empty())
            add("sound", clip);
        else if (host.notify)
            host.notify("No audio file in the project to play: add one first (assets.import or sfx.render).", 1);
    }
    if (button("command", "pt:add_command", "editor.particle.command"_k, plus, "editor.particle.addCommand"_k, room,
               why))
        add("command", "");

    const int sel = s.selectedPart;
    const bool some = sel >= 0 && sel < int(parts.size());
    const Text notNow = editable ? Text("editor.particle.pickPart"_k) : Text("editor.particle.stopFirst"_k);
    const auto move = [&](int to, const char* label) {
        after_.push_back([&m, &s, &host, sel, to, label] {
            const ParticleEditOutcome out = m.move_item("/parts", sel, to, label);
            host.edited(out);
            if (out.ok) s.selectedPart = to;
        });
    };
    if (button("up", "pt:part_up", "editor.particle.up"_k, std::nullopt, "editor.particle.upTip"_k,
               editable && some && sel > 0, notNow))
        move(sel - 1, "Move part up");
    if (button("down", "pt:part_down", "editor.particle.down"_k, std::nullopt, "editor.particle.downTip"_k,
               editable && some && sel + 1 < int(parts.size()), notNow))
        move(sel + 1, "Move part down");
    if (button("remove", "pt:part_remove", "editor.particle.remove"_k, toolui::Icon::Remove,
               "editor.particle.removeTip"_k, editable && some, notNow)) {
        after_.push_back([this, &host, sel] { remove_parts(host, {sel}); });
    }
    ui.close();
}

// ----------------------------------------------------------------------------------------------------------- fields --

// One row: the field's name, its control (the Inspector's) and the way back to the default.
void ParticlePanel::field(toolui::Ui& ui, const ParticleHost& host, const TypeInfo& type, const FieldInfo& f,
                          const std::string& pointer, const Json& cur, bool present, const InspectorDrawer* drawer) {
    ParticleModel& m = *host.model;
    const bool editable = host.canEdit && m.valid();
    std::string key = pointer;
    std::replace(key.begin(), key.end(), '/', '.');
    std::string tip = f.doc;
    if (f.minValue != f.maxValue) tip += std::format("\nRange {:g} to {:g}.", f.minValue, f.maxValue);
    const Text stopFirst = "editor.particle.stopFirst"_k;
    toolui::FormRowProps row;
    row.name = literal_text(f.name);
    row.changed = present;
    row.resettable = true;
    row.tooltip = present ? literal_text(tip) : Text("editor.particle.unset"_k, Json{{"doc", tip}});
    row.enabled = editable;
    row.reason = stopFirst;
    const std::string rowId = ui.child_id(key);
    if (present) node("pt:reset:pt:" + pointer, rowId + "/reset");
    Fields fields(*this, host);
    InspectorChange change;
    const FieldMix mix;
    const toolui::FormRowResult r = toolui::form_row(ui, key, row, [&] {
        InspectorField value{ui,
                             fields,
                             "pt:" + pointer,
                             type,
                             f,
                             cur,
                             mix,
                             editable,
                             editable ? std::string() : "Stop the game to edit the effect.",
                             tip,
                             m.doc_revision()};
        change = drawer ? draw_inspector_field(drawer, value) : draw_inspector_field(drawers_, value);
    });
    if (!editable) return;
    if (change.value) m.preview_field(pointer, *change.value);
    if (change.done && m.field_previewing() && m.preview_pointer() == pointer) {
        host.edited(m.commit_field("Edit " + f.name));
        ui.invalidate();
    }
    if (r.reset) {
        host.edited(m.remove_field(pointer, "Reset " + f.name));
        ui.invalidate();
    }
}

void ParticlePanel::declare_object(toolui::Ui& ui, const ParticleHost& host, const std::string& base,
                                   const TypeInfo& type, const Json& patch, int group) {
    const Json& def = defaults(type);
    const bool emitter = type.name == "ParticleEmitter";
    const std::string filter = group == kOther ? to_lower(fieldFilter_) : std::string();
    for (const FieldInfo& f : type.fields) {
        if (!inspector_shows(f) || f.readOnly) continue;
        if (emitter && (f.name == "emitting" || f.name == "autoDestroy")) continue;  // the effect sets them
        if (emitter && (one_of(kCurves, f.name) || one_of(kTrailCurves, f.name))) continue;
        if (emitter && (group == kEssential) != one_of(kEssentials, f.name)) continue;
        if (!filter.empty() && to_lower(f.name).find(filter) == std::string::npos) continue;
        const bool present = patch.is_object() && patch.contains(f.name);
        const Json cur = present ? patch[f.name] : (def.contains(f.name) ? def[f.name] : Json(nullptr));
        field(ui, host, type, f, base + "/" + f.name, cur, present);
    }
}

void ParticlePanel::declare_part(toolui::Ui& ui, const ParticleHost& host) {
    ParticleModel& m = *host.model;
    const ParticlePlayback& s = *host.state;
    const std::vector<ParticlePartInfo> parts = m.parts();
    const int index = s.selectedPart;
    if (index < 0 || index >= int(parts.size())) {
        note(ui, "pick", "editor.particle.pickPart"_k);
        return;
    }
    const Json& doc = m.shown_json();
    // The file may not be an effect (no `parts`, or not a list): the problems above say so.
    if (!doc.is_object() || !doc.contains("parts") || !doc["parts"].is_array() ||
        std::size_t(index) >= doc["parts"].size()) {
        note(ui, "noPart", "editor.particle.noPart"_k);
        return;
    }
    // A copy: a row below edits the model in this same build, which replaces the document it would point into.
    const Json part = doc["parts"][std::size_t(index)];
    const bool isObject = part.is_object();
    const std::string type =
        isObject && part.contains("type") && part["type"].is_string() ? part["type"].get<std::string>() : std::string();
    const std::string base = "/parts/" + std::to_string(index);

    static const FieldInfo kName = field_of(
        "name", FieldKind::String,
        "Name of the child entity an emitter or a light becomes (letters, digits, '_' and '-'); unique in the effect.");
    static const FieldInfo kAt =
        field_of("at", FieldKind::Float, "Seconds after the effect starts that the part starts.", 0.0f, 30.0f);
    static const FieldInfo kDuration = field_of(
        "duration", FieldKind::Float,
        "emitter: seconds it keeps emitting its `rate` after the burst (0: only the burst). light: seconds it lasts "
        "(default 0.2); it fades out over it.",
        0.0f, 30.0f);
    static const FieldInfo kOffset =
        field_of("offset", FieldKind::Vec3, "[x, y, z] relative to the effect's position.");
    static const FieldInfo kIs3d =
        field_of("is3D", FieldKind::Bool, "true makes a 3D point Light instead of a Light2D.");
    static const FieldInfo kClip = [] {
        FieldInfo f = field_of("clip", FieldKind::Asset, "The audio file (project path) played once.");
        f.assetType = "audio";
        return f;
    }();
    static const FieldInfo kVolume = field_of("volume", FieldKind::Float, "Volume 0..1.", 0.0f, 1.0f);
    static const FieldInfo kPitch = field_of("pitch", FieldKind::Float, "Playback speed, 1 = as recorded.", 0.1f, 4.0f);
    static const FieldInfo kBus =
        field_of("bus", FieldKind::String, "The mixer bus: \"sfx\", \"music\", \"ui\" or a bus of the project.");
    static const FieldInfo kArgs =
        field_of("args", FieldKind::Json, "The arguments of the command, e.g. {\"amount\": 0.5}.");
    static const FieldInfo kCommand = [] {
        FieldInfo f =
            field_of("command", FieldKind::Enum,
                     "The command to call: only the game feel and audio playback commands an effect may use.");
        f.enumNames = vfx_allowed_commands();
        return f;
    }();
    static const FieldInfo kFade =
        field_of("fade", FieldKind::Json,
                 "Multiplies the light's intensity over its life; empty = a straight fade from 1 to 0.");
    static const TypeInfo kPart = [] {
        TypeInfo t;
        t.name = "VfxPart";
        return t;
    }();

    toolui::SectionProps head;
    head.name = Text("editor.particle.partHead"_k, Json{{"index", index}, {"type", type}});
    toolui::section(ui, "part", head, [&] {
        // Of the saved document: the preview of a new name must not give up the field it is typed in.
        const Json& saved = m.saved_json();
        std::string of = m.path() + "#" + std::to_string(index) + ":" + type;
        if (saved.is_object() && saved.contains("parts") && saved["parts"].is_array() &&
            std::size_t(index) < saved["parts"].size()) {
            const Json& was = saved["parts"][std::size_t(index)];
            if (was.is_object() && was.contains("name") && was["name"].is_string())
                of += was["name"].get<std::string>();
        }
        ui.edit_target(of);
        const auto row = [&](const FieldInfo& f, Json fallback) {
            const bool present = isObject && part.contains(f.name);
            field(ui, host, kPart, f, base + "/" + f.name, present ? part[f.name] : fallback, present);
        };
        row(kName, Json(""));
        row(kAt, Json(0.0));
        if (type == "emitter" || type == "light") {
            row(kDuration, Json(type == "light" ? 0.2 : 0.0));
            row(kOffset, Json::array({0, 0, 0}));
        }
        if (type == "light") row(kIs3d, Json(false));
        if (type == "sound") {
            row(kClip, Json(""));
            row(kVolume, Json(1.0));
            row(kPitch, Json(1.0));
            row(kBus, Json("sfx"));
        }
        if (type == "command") {
            row(kCommand, Json("feel.shake"));
            row(kArgs, Json::object());
        }

        if (type == "light") {
            const bool is3d = isObject && part.contains("is3D") && part["is3D"] == true;
            if (!part.contains("light")) {
                toolui::ButtonProps add;
                add.name = "editor.particle.addLightSettings"_k;
                add.tooltip = "editor.particle.addLightSettingsTip"_k;
                add.enabled = host.canEdit;
                add.reason = "editor.particle.stopFirst"_k;
                node("pt:add_light_settings", ui.child_id("lightSettings"));
                if (toolui::button(ui, "lightSettings", add).clicked) {
                    host.edited(m.set_field(base + "/light", Json::object(), "Add light settings"));
                    ui.invalidate();
                }
            } else if (const TypeInfo* t = component_type(is3d ? "Light" : "Light2D")) {
                note(ui, "lightKind", literal_text(t->name));
                const Json light = part["light"];
                declare_object(ui, host, base + "/light", *t, light, kAll);
            }
            static const InspectorDrawer kCurve = draw_curve_field;
            const bool present = part.contains("fade");
            field(ui, host, kPart, kFade, base + "/fade", present ? part["fade"] : Json::array(), present, &kCurve);
        }
    });
    if (type != "emitter") return;

    const TypeInfo* t = component_type("ParticleEmitter");
    if (!t || !part.contains("emitter")) {
        note(ui, "noEmitter", "editor.particle.noEmitter"_k, toolui::ColorRole::Danger);
        return;
    }
    const Json em = part["emitter"];
    const std::string eb = base + "/emitter";
    const std::string of = m.path() + "#" + std::to_string(index) + ":emitter";
    const auto curve = [&](const char* name) {
        const FieldInfo* f = t->field(name);
        if (!f) return;
        const bool present = em.is_object() && em.contains(name);
        field(ui, host, *t, *f, eb + "/" + name, present ? em[name] : Json::array(), present);
    };
    toolui::SectionProps emitterHead;
    emitterHead.name = "editor.particle.emitter"_k;
    toolui::section(ui, "emitter", emitterHead, [&] {
        ui.edit_target(of);
        declare_object(ui, host, eb, *t, em, kEssential);
        for (const char* name : kCurves) curve(name);
    });
    toolui::SectionProps others;
    others.name = "editor.particle.otherFields"_k;
    others.defaultOpen = false;
    node("pt:others", ui.child_id("others"));
    toolui::section(ui, "others", others, [&] {
        ui.edit_target(of);
        toolui::TextFieldProps filter;
        filter.name = "editor.particle.filter"_k;
        filter.placeholder = "editor.particle.filter"_k;
        filter.value = fieldFilter_;
        filter.search = true;
        filter.reportsEdits = false;
        node("pt:filter", ui.child_id("filter"));
        const toolui::TextFieldResult typed = toolui::text_field(ui, "filter", filter);
        if (typed.changed) fieldFilter_ = typed.value;
        declare_object(ui, host, eb, *t, em, kOther);
        const std::string needle = to_lower(fieldFilter_);
        for (const char* name : kTrailCurves)
            if (needle.empty() || to_lower(name).find(needle) != std::string::npos) curve(name);
    });
}

}  // namespace fa::editor
