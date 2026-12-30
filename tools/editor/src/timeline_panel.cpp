#include "timeline_panel.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <numeric>

#include "anim_model.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/toolui/widgets/timeline.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kNames = 200.0f;         // the column of track names, logical units
constexpr float kSideWidth = 320.0f;     // the inspector beside the tracks, in a wide panel
constexpr float kStacked = 620.0f;       // narrower than this the inspector goes under the tracks
constexpr float kStackedLeast = 200.0f;  // the two, one over the other, at least; a shorter panel scrolls
constexpr float kStackedSide = 100.0f;   // what the tracks leave the inspector when the two are short
constexpr float kLabel = 92.0f;          // the column of labels of the inspector and of the forms

const char* const kKinds[] = {"property", "animation", "card", "fade", "sound", "music", "event", "command"};

toolui::Layout wrapping_row() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.wrap = true;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

toolui::Layout line() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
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

void note(toolui::Ui& ui, std::string_view key, const Text& text, bool bad = false, bool wrap = true) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.look.tabular = true;
    desc.look.wrap = wrap;
    desc.decor.ink = bad ? toolui::ColorRole::Danger : toolui::ColorRole::TextDim;
    desc.layout.shrink = wrap ? 0.0f : 1.0f;
    ui.leaf(key, desc);
}

// A row "label: control": `control` declares what stands at the right of the label.
template <class Control>
void field_row(toolui::Ui& ui, std::string_view key, const Text& label, Control&& control) {
    ui.row(key, line());
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = label;
    desc.decor.ink = toolui::ColorRole::TextDim;
    desc.layout.width = kLabel;
    desc.layout.shrink = 0.0f;
    ui.leaf("label", desc);
    control();
    ui.close();
}

struct NumberSpec {
    double min = -1e9, max = 1e9;
    int decimals = -1;
    std::string unit;
    bool enabled = true;
    float width = 0.0f;  // 0: what is left of the row
};

// A number that is one edit when it is let go or typed: the value then, else nothing.
std::optional<double> number_edit(toolui::Ui& ui, std::string_view key, const Text& name, double value,
                                  const NumberSpec& spec) {
    toolui::NumberFieldProps props;
    props.name = name;
    props.value = value;
    props.min = spec.min;
    props.max = spec.max;
    props.decimals = spec.decimals;
    props.unit = spec.unit;
    props.enabled = spec.enabled;
    if (spec.width > 0.0f)
        props.layout.width = spec.width;
    else
        props.layout.grow = 1.0f;
    props.layout.minWidth = 0.0f;
    const toolui::NumberFieldResult r = toolui::number_field(ui, key, props);
    if (r.committed) return clip_round_time(r.value);
    return std::nullopt;
}

// The same for a text.
std::optional<std::string> text_edit(toolui::Ui& ui, std::string_view key, const Text& name, const std::string& value,
                                     bool enabled, const Text& placeholder = {}) {
    toolui::TextFieldProps props;
    props.name = name;
    props.value = value;
    props.placeholder = placeholder;
    props.enabled = enabled;
    props.layout.grow = 1.0f;
    props.layout.minWidth = 0.0f;
    const toolui::TextFieldResult r = toolui::text_field(ui, key, props);
    if (r.committed && r.value != value) return r.value;
    return std::nullopt;
}

std::optional<Json> color_edit(toolui::Ui& ui, std::string_view key, const Text& name, const Color& value,
                               bool enabled) {
    toolui::ColorFieldProps props;
    props.name = name;
    props.value = value;
    props.enabled = enabled;
    props.layout.grow = 1.0f;
    const toolui::ColorFieldResult r = toolui::color_field(ui, key, props);
    if (!r.committed) return std::nullopt;
    auto unit = [](float v) { return std::round(double(std::clamp(v, 0.0f, 1.0f)) * 1000.0) / 1000.0; };
    return Json::array({unit(r.value.r), unit(r.value.g), unit(r.value.b), unit(r.value.a)});
}

toolui::DropOption option(const std::string& key, const Text& name) {
    toolui::DropOption o;
    o.key = key;
    o.name = name;
    return o;
}

Text kind_text(TimelineTrackKind kind) {
    switch (kind) {
        case TimelineTrackKind::Property: return "editor.timeline.kindProperty"_k;
        case TimelineTrackKind::Animation: return "editor.timeline.kindAnimation"_k;
        case TimelineTrackKind::Card: return "editor.timeline.kindCard"_k;
        case TimelineTrackKind::Fade: return "editor.timeline.kindFade"_k;
        case TimelineTrackKind::Sound: return "editor.timeline.kindSound"_k;
        case TimelineTrackKind::Music: return "editor.timeline.kindMusic"_k;
        case TimelineTrackKind::Event: return "editor.timeline.kindEvent"_k;
        case TimelineTrackKind::Command: return "editor.timeline.kindCommand"_k;
    }
    return "editor.timeline.kindProperty"_k;
}

// "t12" -> 12, anything else -> -1 (a group row).
int track_of_row(std::string_view row) {
    if (row.size() < 2 || row[0] != 't') return -1;
    int at = 0;
    for (std::size_t i = 1; i < row.size(); ++i) {
        if (row[i] < '0' || row[i] > '9' || at > 100000) return -1;
        at = at * 10 + (row[i] - '0');
    }
    return at;
}

}  // namespace

// ----------------------------------------------------------------------------------------------------------------- curves

bool CutsceneCurves::show(std::shared_ptr<const TimelineDoc> doc, int index) {
    const bool other = index != index_;
    if (doc == doc_ && !other) return false;
    doc_ = std::move(doc);
    index_ = index;
    track_ = nullptr;
    if (doc_ && index >= 0 && std::size_t(index) < doc_->tracks.size() &&
        doc_->tracks[std::size_t(index)].kind == TimelineTrackKind::Property)
        track_ = &doc_->tracks[std::size_t(index)].property;
    editing_ = false;
    working_ = track_ ? *track_ : ClipTrack{};
    sort();
    ++revision_;
    ++keysRevision_;
    return other;
}

void CutsceneCurves::sort() {
    order_.resize(working_.keys.size());
    std::iota(order_.begin(), order_.end(), std::size_t{0});
    std::stable_sort(order_.begin(), order_.end(),
                     [this](std::size_t a, std::size_t b) { return working_.keys[a].t < working_.keys[b].t; });
}

std::size_t CutsceneCurves::curve_count() const {
    return editable() ? std::size_t(std::clamp(track_->channels, 1, 4)) : 0;
}

toolui::CurveInfo CutsceneCurves::curve(std::size_t i) const {
    toolui::CurveInfo info;
    info.key = "c" + std::to_string(i);
    info.name = working_.spelled;
    if (curve_count() > 1) info.name += std::string(".") + "xyzw"[std::min<std::size_t>(i, 3)];
    info.palette = int(std::min<std::size_t>(i, 6));
    info.modes = toolui::curve_mode_bit(toolui::CurveMode::Linear) | toolui::curve_mode_bit(toolui::CurveMode::Step) |
                 toolui::curve_mode_bit(toolui::CurveMode::Free) | toolui::curve_mode_bit(toolui::CurveMode::Broken);
    return info;
}

toolui::CurveKeyPoint CutsceneCurves::key(std::size_t i, std::size_t k) const {
    toolui::CurveKeyPoint point;
    if (i > 3 || k >= order_.size()) return point;
    const ClipKey& c = working_.keys[order_[k]];
    point.id = std::uint32_t(order_[k]) + 1u;
    point.t = double(c.t);
    point.value = double(c.value[i]);
    point.in = double(c.inTan[i]);
    point.out = double(c.outTan[i]);
    point.handles = toolui::CurveHandles::Broken;
    switch (c.interp) {
        case ClipInterp::Step: point.segment = toolui::CurveSegment::Step; break;
        case ClipInterp::Bezier: point.segment = toolui::CurveSegment::Bezier; break;
        case ClipInterp::Ease: point.segment = toolui::CurveSegment::Ease; break;
        default: point.segment = toolui::CurveSegment::Linear; break;
    }
    return point;
}

void CutsceneCurves::sample(std::size_t i, std::span<const double> times, std::span<double> values) const {
    for (std::size_t n = 0; n < times.size() && n < values.size(); ++n) {
        std::array<float, 4> out{};
        const Json* raw = nullptr;
        if (i < 4 && !working_.keys.empty()) sample_clip_track(working_, float(times[n]), out, &raw);
        values[n] = i < 4 ? double(out[i]) : 0.0;
    }
}

void CutsceneCurves::apply(const toolui::CurveEdit& edit) {
    if (!editable()) return;
    editing_ = true;
    const double end = doc_->duration;
    for (const toolui::CurveKeyState& s : edit.keys) {
        if (s.key.id == 0 || s.key.id > working_.keys.size() || s.curve > 3) continue;
        ClipKey& k = working_.keys[s.key.id - 1];
        k.t = float(std::clamp(s.key.t, 0.0, end));
        k.value[s.curve] = float(s.key.value);
        const ClipInterp was = k.interp;
        switch (s.key.segment) {
            case toolui::CurveSegment::Step: k.interp = ClipInterp::Step; break;
            case toolui::CurveSegment::Bezier:
            case toolui::CurveSegment::Smooth: k.interp = ClipInterp::Bezier; break;
            case toolui::CurveSegment::Ease: break;  // the widget leaves it as it is
            default: k.interp = ClipInterp::Linear; break;
        }
        if (k.interp != ClipInterp::Ease) k.ease = -1;
        if (k.interp == ClipInterp::Bezier) {
            k.inTan[s.curve] = float(s.key.in);
            k.outTan[s.curve] = float(s.key.out);
        } else if (was == ClipInterp::Bezier) {
            k.inTan = {};
            k.outTan = {};
        }
    }
    sort();
    ++keysRevision_;
}

void CutsceneCurves::give_up() {
    editing_ = false;
    working_ = track_ ? *track_ : ClipTrack{};
    sort();
    ++keysRevision_;
}

Json CutsceneCurves::json_of(const std::vector<ClipKey>& keys) const {
    Json out = Json::array();
    for (const ClipKey& k : keys) out.push_back(key_json(working_, k, double(k.t)));
    return out;
}

Json CutsceneCurves::take() {
    editing_ = false;
    std::vector<ClipKey> keys;
    keys.reserve(order_.size());
    for (const std::size_t i : order_) keys.push_back(working_.keys[i]);
    return json_of(keys);
}

Json CutsceneCurves::with_key(const toolui::CurveAdd& add) const {
    if (!editable() || add.curve > 3 || working_.keys.empty()) return Json::array();
    ClipKey fresh;
    const Json* raw = nullptr;
    sample_clip_track(working_, float(add.key.t), fresh.value, &raw);
    fresh.t = float(std::clamp(add.key.t, 0.0, doc_->duration));
    fresh.value[add.curve] = float(add.key.value);
    std::vector<ClipKey> keys;
    for (const std::size_t i : order_) {
        const ClipKey& k = working_.keys[i];
        if (std::fabs(double(k.t) - double(fresh.t)) < 1e-4) continue;  // the new one takes its place
        if (k.t < fresh.t && k.interp != ClipInterp::Bezier) {
            fresh.interp = k.interp;
            fresh.ease = k.ease;
        }
        keys.push_back(k);
    }
    keys.push_back(fresh);
    std::stable_sort(keys.begin(), keys.end(), [](const ClipKey& a, const ClipKey& b) { return a.t < b.t; });
    return json_of(keys);
}

Json CutsceneCurves::without(const std::vector<toolui::CurveRemove>& ids) const {
    std::vector<ClipKey> keys;
    for (const std::size_t i : order_) {
        const bool gone = std::any_of(ids.begin(), ids.end(),
                                      [i](const toolui::CurveRemove& r) { return std::size_t(r.id) == i + 1; });
        if (!gone) keys.push_back(working_.keys[i]);
    }
    return json_of(keys);
}

// ------------------------------------------------------------------------------------------------------------------ panel

TimelinePanel::TimelinePanel() = default;
TimelinePanel::~TimelinePanel() = default;

void TimelinePanel::opened() {
    view_ = {};
    curveView_ = {};
    curveSelection_.clear();
    markerSelection_.clear();
    issueSelection_.clear();
    curveOf_.clear();
    form_ = Form::None;
    menu_.clear();
}

std::string TimelinePanel::once(const char* key) { return std::string(key) + ":" + std::to_string(++presses_); }

bool TimelinePanel::run(const CutsceneHost& host, const std::string& key, const std::vector<ModelCall>& calls) {
    if (calls.empty() || !host.edit) return false;
    host.model->error.clear();
    return host.edit(key, calls);
}

std::optional<Vec2> TimelinePanel::time_px(const toolui::Ui& ui, double seconds, int row) const {
    const Rect r = ui.last_rect(tracksId_);
    if (r.w <= 0.0f || r.h <= 0.0f) return std::nullopt;
    const double scale = double(ui.scale());
    const double x = double(r.x) + (seconds - view_.x) * view_.zoomX * scale;
    const double y = row < 0 ? double(r.y) + double(toolui::kTimelineRuler) * 0.5 * scale
                             : double(r.y) + ((double(row) + 0.5) * toolui::kTimelineRow - view_.y) * scale;
    return Vec2{float(x), float(y)};
}

void TimelinePanel::declare(toolui::Ui& ui, const CutsceneHost& host) {
    nodes_.clear();
    lists_.clear();
    later_ = nullptr;
    rootId_ = ui.child_id("timeline");
    const Rect last = ui.last_rect(rootId_);
    toolui::NodeDesc root;
    root.kind = "timelinePanel";
    root.role = toolui::Role::Group;
    root.name = "editor.panel.timeline"_k;
    root.layout = filling();
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;  // it takes none itself: a press on a button leaves the keys on the tracks
    if (wantsFocus_ && !tracksId_.empty() && ui.find(tracksId_)) {
        ui.set_focus(tracksId_);
        wantsFocus_ = false;
    }
    ui.open("timeline", root);
    const std::string& focus = ui.focus();
    focused_ = focus == rootId_ ||
               (focus.size() > rootId_.size() && focus.starts_with(rootId_) && focus[rootId_.size()] == '/');

    CutsceneModel* m = host.model;
    if (!host.hasProject || !m) {
        note(ui, "no-project", "editor.timeline.noProject"_k);
        ui.close();
        return;
    }
    // A short panel scrolls as a whole: a toolbar that wraps onto more lines never takes what is below it.
    toolui::ScrollAreaProps page;
    page.name = "editor.panel.timeline"_k;
    page.layout = filling();
    toolui::scroll_area_begin(ui, "page", page);
    declare_toolbar(ui, host);
    declare_form(ui, host);
    if (!host.canEdit) note(ui, "running", "editor.timeline.gameRuns"_k);
    if (!m->error.empty()) note(ui, "error", literal_text(m->error), true);
    if (!host.audioNote.empty()) note(ui, "audio", literal_text(host.audioNote));

    if (m->doc()) {
        const float width = last.w > 0.0f ? last.w / ui.scale() : 1000.0f;
        const float height = last.h > 0.0f ? last.h / ui.scale() : 320.0f;
        const bool stacked = width < kStacked;
        const Rect before = ui.last_rect(ui.child_id("stack"));
        const float room = before.h > 0.0f ? before.h / ui.scale() : height;  // of the two panes, one over the other
        toolui::SplitterProps split;
        split.name = "editor.timeline.split"_k;
        split.direction = stacked ? toolui::Direction::Column : toolui::Direction::Row;
        split.size = stacked ? std::max(96.0f, std::min(height * 0.45f, room - kStackedSide)) : width - kSideWidth;
        split.min = stacked ? 64.0f : 260.0f;
        split.minOther = stacked ? 64.0f : 220.0f;
        split.layout = filling();
        if (stacked) split.layout.height = split.layout.minHeight = kStackedLeast;
        toolui::splitter(
            ui, stacked ? "stack" : "split", split, [&] { declare_tracks(ui, host); }, [&] { declare_side(ui, host); });
    } else if (!m->path.empty()) {
        toolui::ButtonProps create;
        create.name = "editor.timeline.createThis"_k;
        create.icon = toolui::Icon::FileNew;
        create.tooltip = Text("editor.timeline.createThisTip"_k, Json{{"path", m->path}});
        create.enabled = host.canEdit;
        create.reason = "editor.timeline.stopFirst"_k;
        node("tl:createfile", ui.child_id("create"));
        if (toolui::button(ui, "create", create).clicked && host.create) host.create(m->path, 10.0);
    } else {
        note(ui, "help", "editor.timeline.help"_k);
    }
    toolui::scroll_area_end(ui);
    if (later_) {
        later_();
        later_ = nullptr;
    }
    ui.close();
}

// ---------------------------------------------------------------------------------------------------------------- toolbar

void TimelinePanel::declare_toolbar(toolui::Ui& ui, const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    if (host.files && filesRevision_ != host.filesRevision) {
        fileOptions_.clear();
        for (const std::string& f : *host.files) fileOptions_.push_back(option(f, literal_text(f)));
        filesRevision_ = host.filesRevision;
    }
    ui.row("toolbar", wrapping_row());
    node("tl:open", ui.child_id("open"));
    lists_.emplace_back("tl:file:", ui.child_id("open.list"));
    toolui::DropDownProps files;
    files.name = "editor.timeline.file"_k;
    files.options = fileOptions_;
    files.revision = filesRevision_ + 1;
    files.value = m.path;
    files.tooltip = fileOptions_.empty() ? Text("editor.timeline.noFiles"_k) : Text("editor.timeline.fileTip"_k);
    files.enabled = !fileOptions_.empty();
    files.reason = "editor.timeline.noFiles"_k;
    files.layout.width = 220.0f;
    files.layout.shrink = 1.0f;
    const toolui::DropDownResult picked = toolui::drop_down(ui, "open", files);
    if (picked.changed && picked.value != m.path && host.open) later_ = [&host, v = picked.value] { host.open(v); };

    const auto button = [&](const char* key, const char* at, toolui::ButtonProps props) {
        node(at, ui.child_id(key));
        return toolui::button(ui, key, props).clicked;
    };
    {
        toolui::ButtonProps p;
        p.name = "editor.timeline.new"_k;
        p.icon = toolui::Icon::FileNew;
        p.tooltip = "editor.timeline.newTip"_k;
        p.enabled = host.canEdit;
        p.reason = "editor.timeline.stopFirst"_k;
        if (button("new", "tl:new", p)) form_ = form_ == Form::New ? Form::None : Form::New;
    }
    {
        toolui::ButtonProps p;
        p.name = host.playing ? Text("editor.timeline.pause"_k) : Text("editor.timeline.play"_k);
        p.icon = host.playing ? toolui::Icon::Pause : toolui::Icon::Play;
        p.tooltip = "editor.timeline.playTip"_k;
        p.enabled = doc && host.canEdit;
        p.reason = !host.canEdit ? Text("editor.timeline.stopFirst"_k) : Text("editor.timeline.noDocument"_k);
        if (button("play", "tl:play", p) && host.togglePlay) host.togglePlay();
    }
    {
        toolui::ButtonProps p;
        p.name = "editor.timeline.stop"_k;
        p.icon = toolui::Icon::Stop;
        p.tooltip = "editor.timeline.stopTip"_k;
        p.enabled = doc && host.canEdit;
        p.reason = !host.canEdit ? Text("editor.timeline.stopFirst"_k) : Text("editor.timeline.noDocument"_k);
        if (button("stop", "tl:stop", p) && host.stop) host.stop();
    }
    note(ui, "time", literal_text(std::format("{:.2f} / {:.2f} s", host.playhead, doc ? doc->duration : 0.0)), false,
         false);
    {
        toolui::CheckboxProps p;
        p.name = "editor.timeline.loop"_k;
        p.value = host.loop ? toolui::CheckState::On : toolui::CheckState::Off;
        p.tooltip = "editor.timeline.loopTip"_k;
        p.enabled = doc && host.canEdit;
        p.reason = !host.canEdit ? Text("editor.timeline.stopFirst"_k) : Text("editor.timeline.noDocument"_k);
        node("tl:loop", ui.child_id("loop"));
        const toolui::CheckResult r = toolui::checkbox(ui, "loop", p);
        if (r.changed && host.setLoop) host.setLoop(r.checked);
    }
    {
        toolui::CheckboxProps p;
        p.name = "editor.timeline.snap"_k;
        p.value = snap_ ? toolui::CheckState::On : toolui::CheckState::Off;
        p.tooltip = Text("editor.timeline.snapTip"_k, Json{{"fps", kFps}});
        node("tl:snap", ui.child_id("snap"));
        const toolui::CheckResult r = toolui::checkbox(ui, "snap", p);
        if (r.changed) snap_ = r.checked;
    }
    note(ui, "length-label", "editor.timeline.length"_k, false, false);
    node("tl:duration", ui.child_id("duration"));
    if (const auto v = number_edit(ui, "duration", "editor.timeline.length"_k, doc ? doc->duration : 0.0,
                                   {0.1, 3600.0, 3, "s", doc && host.canEdit, 92.0f}))
        later_ = [this, &host, s = *v] { run(host, once("tl:duration"), host.model->set_duration(s)); };
    {
        toolui::ButtonProps p;
        p.name = "editor.timeline.addTrack"_k;
        p.icon = toolui::Icon::Add;
        p.tooltip = "editor.timeline.addTrackTip"_k;
        p.enabled = doc && host.canEdit;
        p.reason = !host.canEdit ? Text("editor.timeline.stopFirst"_k) : Text("editor.timeline.noDocument"_k);
        if (button("addtrack", "tl:addtrack", p)) form_ = form_ == Form::Track ? Form::None : Form::Track;
    }
    const bool onTrack = doc && m.selectedTrack >= 0 && std::size_t(m.selectedTrack) < doc->tracks.size();
    {
        const bool property = onTrack && doc->tracks[std::size_t(m.selectedTrack)].kind == TimelineTrackKind::Property;
        toolui::ButtonProps p;
        p.name = !onTrack || property ? Text("editor.timeline.addKey"_k) : Text("editor.timeline.addItem"_k);
        p.icon = toolui::Icon::Add;
        p.tooltip = property ? Text("editor.timeline.addKeyTip"_k) : Text("editor.timeline.addItemTip"_k);
        p.enabled = onTrack && host.canEdit;
        p.reason = !host.canEdit ? Text("editor.timeline.stopFirst"_k) : Text("editor.timeline.pickTrack"_k);
        if (button("add", "tl:add", p)) later_ = [this, &host] { add_key_or_item(host); };
    }
    {
        toolui::ButtonProps p;
        p.name = "editor.timeline.delete"_k;
        p.icon = toolui::Icon::Delete;
        p.tooltip = "editor.timeline.deleteTip"_k;
        p.enabled = doc && host.canEdit && m.selection.size() > 0;
        p.reason = !host.canEdit ? Text("editor.timeline.stopFirst"_k) : Text("editor.timeline.pickClips"_k);
        if (button("delete", "tl:delete", p)) later_ = [this, &host] { remove_selected(host); };
    }
    {
        toolui::ButtonProps p;
        p.name = "editor.timeline.check"_k;
        p.icon = toolui::Icon::Check;
        p.tooltip = "editor.timeline.checkTip"_k;
        p.enabled = doc != nullptr;
        p.reason = "editor.timeline.noDocument"_k;
        if (button("check", "tl:check", p) && host.check) {
            host.check();
            tab_ = "check";
        }
    }
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------------ forms

void TimelinePanel::declare_form(toolui::Ui& ui, const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    if (form_ == Form::Item &&
        (!m.doc() || m.selectedTrack < 0 || std::size_t(m.selectedTrack) >= m.doc()->tracks.size() ||
         m.doc()->tracks[std::size_t(m.selectedTrack)].kind == TimelineTrackKind::Property))
        form_ = Form::None;
    if (form_ == Form::None || !host.canEdit) return;
    ui.row("form", wrapping_row());
    const auto button = [&](const char* key, const std::string& at, const Text& name, bool enabled, const Text& reason,
                            bool primary) {
        toolui::ButtonProps p;
        p.name = name;
        p.style = primary ? toolui::ButtonStyle::Primary : toolui::ButtonStyle::Plain;
        p.enabled = enabled;
        p.reason = reason;
        if (!at.empty()) node(at, ui.child_id(key));
        return toolui::button(ui, key, p).clicked;
    };
    const auto field = [&](const char* key, const std::string& at, const Text& name, std::string& value,
                           const Text& placeholder, float width) {
        note(ui, std::string(key) + "-label", name, false, false);
        toolui::TextFieldProps p;
        p.name = name;
        p.value = value;
        p.placeholder = placeholder;
        p.layout.width = width;
        node(at, ui.child_id(key));
        const toolui::TextFieldResult r = toolui::text_field(ui, key, p);
        value = r.value;
        return r.submitted;
    };
    if (form_ == Form::New) {
        bool go = field("name", "tl:new:name", "editor.timeline.name"_k, newForm_.name, {}, 160.0f);
        note(ui, "seconds-label", "editor.timeline.length"_k, false, false);
        node("tl:new:seconds", ui.child_id("seconds"));
        toolui::NumberFieldProps sp;
        sp.name = "editor.timeline.length"_k;
        sp.value = newForm_.seconds;
        sp.min = 0.1;
        sp.max = 3600.0;
        sp.unit = "s";
        sp.layout.width = 92.0f;
        newForm_.seconds = toolui::number_field(ui, "seconds", sp).value;
        go |= button("create", "tl:new:create", "editor.timeline.create"_k, !newForm_.name.empty(),
                     "editor.timeline.needName"_k, true);
        if (button("cancel", "", "editor.timeline.cancel"_k, true, {}, false)) form_ = Form::None;
        if (go && !newForm_.name.empty() && host.create) {
            if (newForm_.name.find_first_of("/\\") != std::string::npos) {
                m.error = ui.strings().resolve("editor.timeline.badName"_k);
            } else {
                form_ = Form::None;
                later_ = [&host, path = "assets/timelines/" + newForm_.name + ".timeline.json",
                          seconds = newForm_.seconds] { host.create(path, seconds); };
            }
        }
    } else if (form_ == Form::Track) {
        static const Text kNamesOfKinds[] = {
            kind_text(TimelineTrackKind::Property), kind_text(TimelineTrackKind::Animation),
            kind_text(TimelineTrackKind::Card),     kind_text(TimelineTrackKind::Fade),
            kind_text(TimelineTrackKind::Sound),    kind_text(TimelineTrackKind::Music),
            kind_text(TimelineTrackKind::Event),    kind_text(TimelineTrackKind::Command)};
        std::vector<toolui::DropOption> kinds;
        for (std::size_t i = 0; i < std::size(kKinds); ++i) kinds.push_back(option(kKinds[i], kNamesOfKinds[i]));
        node("tl:addtrack:kind", ui.child_id("kind"));
        lists_.emplace_back("tl:addtrack:kind:", ui.child_id("kind.list"));
        toolui::DropDownProps kp;
        kp.name = "editor.timeline.kind"_k;
        kp.options = kinds;
        kp.value = trackForm_.kind;
        kp.layout.width = 130.0f;
        const toolui::DropDownResult k = toolui::drop_down(ui, "kind", kp);
        if (k.changed) trackForm_.kind = k.value;
        bool go = field("name", "tl:addtrack:name", "editor.timeline.name"_k, trackForm_.name,
                        "editor.timeline.optional"_k, 120.0f);
        const bool property = trackForm_.kind == "property";
        if (property || trackForm_.kind == "animation")
            go |= field("entity", "tl:addtrack:entity", "editor.timeline.entity"_k, trackForm_.entity,
                        "editor.timeline.ownEntity"_k, 140.0f);
        if (property) {
            go |= field("component", "tl:addtrack:component", "editor.timeline.component"_k, trackForm_.component, {},
                        120.0f);
            go |= field("field", "tl:addtrack:field", "editor.timeline.field"_k, trackForm_.field, {}, 120.0f);
        }
        go |= button("go", "tl:addtrack:add", "editor.timeline.add"_k, true, {}, true);
        if (button("cancel", "", "editor.timeline.cancel"_k, true, {}, false)) form_ = Form::None;
        if (go) later_ = [this, &host] { add_track(host); };
    } else {
        const TimelineTrackKind kind = m.doc()->tracks[std::size_t(m.selectedTrack)].kind;
        bool ready = true;
        bool go = false;
        if (kind == TimelineTrackKind::Command) {
            std::vector<toolui::DropOption> commands;
            for (const std::string& c : timeline_allowed_commands()) commands.push_back(option(c, literal_text(c)));
            node("tl:additem:command", ui.child_id("command"));
            lists_.emplace_back("tl:additem:command:", ui.child_id("command.list"));
            toolui::DropDownProps cp;
            cp.name = "editor.timeline.command"_k;
            cp.options = commands;
            cp.value = itemCommand_;
            cp.layout.width = 200.0f;
            const toolui::DropDownResult c = toolui::drop_down(ui, "command", cp);
            if (c.changed) itemCommand_ = c.value;
            ready = !itemCommand_.empty();
        } else if (kind != TimelineTrackKind::Fade) {
            const Text what = kind == TimelineTrackKind::Card    ? Text("editor.timeline.text"_k)
                              : kind == TimelineTrackKind::Sound ? Text("editor.timeline.soundFile"_k)
                              : kind == TimelineTrackKind::Music ? Text("editor.timeline.musicFile"_k)
                              : kind == TimelineTrackKind::Event ? Text("editor.timeline.eventName"_k)
                                                                 : Text("editor.timeline.clip"_k);
            go = field("text", "tl:additem:text", what, itemText_, {}, 220.0f);
            ready = !itemText_.empty();
        }
        go |= button("go", "tl:additem:add", "editor.timeline.add"_k, ready, "editor.timeline.fillFirst"_k, true);
        if (button("cancel", "", "editor.timeline.cancel"_k, true, {}, false)) form_ = Form::None;
        if (go && ready) later_ = [this, &host] { add_item(host); };
    }
    ui.close();
}

// ----------------------------------------------------------------------------------------------------------------- edits

void TimelinePanel::add_key_or_item(const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    if (!doc || m.selectedTrack < 0 || std::size_t(m.selectedTrack) >= doc->tracks.size()) return;
    const TimelineTrack& tr = doc->tracks[std::size_t(m.selectedTrack)];
    if (tr.kind != TimelineTrackKind::Property) {
        itemText_ = tr.kind == TimelineTrackKind::Card ? "Text" : std::string();
        form_ = Form::Item;
        return;
    }
    const double t = snap_ ? snap_to_frames(host.playhead, kFps) : host.playhead;
    const Json key = Json::object({{"t", clip_round_time(t)}, {"value", value_at(tr.property, t)}});
    const std::string id = CutsceneModel::key_id(m.selectedTrack, t);
    if (run(host, once("tl:add"), m.set_key(m.selectedTrack, key))) m.select_clip(id);
}

void TimelinePanel::add_item(const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    if (!doc || m.selectedTrack < 0 || std::size_t(m.selectedTrack) >= doc->tracks.size()) return;
    const int track = m.selectedTrack;
    const TimelineTrackKind kind = doc->tracks[std::size_t(track)].kind;
    const double at = snap_ ? snap_to_frames(host.playhead, kFps) : host.playhead;
    Json item = Json::object({{"at", clip_round_time(at)}});
    switch (kind) {
        case TimelineTrackKind::Card:
            item["duration"] = 2.0;
            item["text"] = itemText_;
            break;
        case TimelineTrackKind::Fade:
            item["duration"] = 1.0;
            item["color"] = "#000000";
            item["from"] = 0.0;
            item["to"] = 1.0;
            break;
        case TimelineTrackKind::Sound: item["sound"] = itemText_; break;
        case TimelineTrackKind::Music: item["music"] = itemText_; break;
        case TimelineTrackKind::Event: item["name"] = itemText_; break;
        case TimelineTrackKind::Animation: item["clip"] = itemText_; break;
        case TimelineTrackKind::Command: item["command"] = itemCommand_; break;
        case TimelineTrackKind::Property: return;
    }
    const std::size_t before = doc->tracks[std::size_t(track)].items.size();
    if (!run(host, once("tl:additem"), m.add_item(track, item))) return;
    form_ = Form::None;
    // The new item is the last one in the file's order.
    if (m.doc() && std::size_t(track) < m.doc()->tracks.size() &&
        m.doc()->tracks[std::size_t(track)].items.size() > before)
        for (const TimelineItem& it : m.doc()->tracks[std::size_t(track)].items)
            if (it.at == clip_round_time(at)) m.select_clip(CutsceneModel::item_id(track, it.source));
}

void TimelinePanel::add_track(const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    if (!m.doc()) return;
    Json args = Json::object({{"path", m.path}, {"kind", trackForm_.kind}});
    if (!trackForm_.name.empty()) args["name"] = trackForm_.name;
    const bool property = trackForm_.kind == "property";
    if ((property || trackForm_.kind == "animation") && !trackForm_.entity.empty()) args["entity"] = trackForm_.entity;
    if (property) {
        args["component"] = trackForm_.component;
        args["field"] = trackForm_.field;
        const std::optional<Json> value =
            host.liveValue ? host.liveValue(trackForm_.entity, trackForm_.component, trackForm_.field) : std::nullopt;
        if (!value) {
            m.error = "The entity has no field " + trackForm_.component + "." + trackForm_.field + ".";
            return;
        }
        const double t = snap_ ? snap_to_frames(host.playhead, kFps) : host.playhead;
        args["keys"] = Json::array({Json::object({{"t", clip_round_time(t)}, {"value", *value}})});
    } else {
        args["items"] = Json::array();
    }
    const int added = int(m.doc()->tracks.size());
    if (!run(host, once("tl:addtrack"), {{"timeline.add_track", std::move(args)}})) return;
    form_ = Form::None;
    m.select_track(added);
}

void TimelinePanel::remove_selected(const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    std::vector<std::string> clips(m.selection.keys.begin(), m.selection.keys.end());
    std::string why;
    const std::vector<ModelCall> calls = m.remove(clips, &why);
    if (calls.empty()) {
        if (!why.empty()) m.error = why;
        return;
    }
    if (run(host, once("tl:delete"), calls)) {
        m.selection.clear();
        m.selection_changed();
    }
}

// ----------------------------------------------------------------------------------------------------------------- tracks

void TimelinePanel::declare_header(toolui::Ui& ui, const CutsceneHost& host, std::string_view rowKey) {
    CutsceneModel& m = *host.model;
    ui.row("line", line());
    if (rowKey.starts_with("g:")) {
        const std::string group(rowKey.substr(2));
        toolui::ButtonProps p;
        p.name = literal_text(group);
        p.icon = m.folded(group) ? toolui::Icon::ChevronRight : toolui::Icon::ChevronDown;
        p.tooltip = "editor.timeline.foldTip"_k;
        p.layout.shrink = 1.0f;
        node("tl:group:" + group, ui.child_id("fold"));
        if (toolui::button(ui, "fold", p).clicked) later_ = [&m, group] { m.set_folded(group, !m.folded(group)); };
        ui.close();
        return;
    }
    const int track = track_of_row(rowKey);
    const TimelineDoc* doc = m.doc();
    if (track < 0 || !doc || std::size_t(track) >= doc->tracks.size()) {
        ui.close();
        return;
    }
    const TimelineTrack& tr = doc->tracks[std::size_t(track)];
    toolui::ButtonProps name;
    name.name = literal_text(tr.name);
    name.style = toolui::ButtonStyle::Toggle;
    name.on = m.selectedTrack == track;
    name.tooltip = kind_text(tr.kind);
    name.layout.grow = 1.0f;
    name.layout.shrink = 1.0f;
    name.layout.minWidth = 0.0f;
    node("tl:track:" + std::to_string(track), ui.child_id("name"));
    if (toolui::button(ui, "name", name).clicked) later_ = [&m, track] { m.select_track(track); };
    toolui::ButtonProps mute;
    mute.name = "editor.timeline.mute"_k;
    mute.style = toolui::ButtonStyle::Toggle;
    mute.on = tr.muted;
    mute.tooltip = "editor.timeline.muteTip"_k;
    mute.enabled = host.canEdit;
    mute.reason = "editor.timeline.stopFirst"_k;
    node("tl:mute:" + std::to_string(track), ui.child_id("mute"));
    if (toolui::button(ui, "mute", mute).clicked)
        later_ = [this, &host, track, muted = !tr.muted] {
            run(host, once("tl:mute"), host.model->set_track(track, "muted", muted));
        };
    ui.close();
}

void TimelinePanel::declare_tracks(toolui::Ui& ui, const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    toolui::TimelineViewProps view;
    view.name = "editor.timeline.tracks"_k;
    view.model = &m;
    view.view = &view_;
    view.selection = &m.selection;
    view.playhead = host.playhead;
    view.fps = snap_ ? double(kFps) : 0.0;
    view.snap = snap_;
    view.names = kNames;
    view.header = [&](toolui::Ui& inside, std::string_view row) { declare_header(inside, host, row); };
    view.placeholder = "editor.timeline.noTracks"_k;
    view.tooltip = "editor.timeline.tracksTip"_k;
    view.enabled = true;
    view.layout = filling();
    tracksId_ = ui.child_id("tracks");
    node("tl:ruler", tracksId_);
    const toolui::TimelineViewResult r = toolui::timeline_view(ui, "tracks", view);

    if (r.changed) m.selection_changed();
    if (r.seek && host.seek) host.seek(*r.seek);
    if (r.playPause && host.togglePlay && host.canEdit) host.togglePlay();
    if (r.activated) tab_ = "inspector";
    if (!r.refused.empty() && host.notify) host.notify(toolui::literal_text(r.refused), 1);
    if (host.canEdit) {
        if (r.move) {
            std::vector<std::string> moved;
            if (run(host, once("tl:move"), m.move(r.move->keys, r.move->seconds, &moved)) && !moved.empty()) {
                m.selection.clear();
                for (const std::string& k : moved) m.selection.keys.insert(k);
                m.selection_changed();
            }
        }
        if (r.trim) {
            std::vector<std::string> moved;
            run(host, once("tl:trim"), m.trim(r.trim->key, r.trim->start, r.trim->length, &moved));
        }
        if (!r.remove.empty()) {
            std::string why;
            const std::vector<ModelCall> calls = m.remove(r.remove, &why);
            if (calls.empty() && !why.empty()) m.error = why;
            if (run(host, once("tl:delete"), calls)) {
                m.selection.clear();
                m.selection_changed();
            }
        }
        if (r.doubleClicked) {
            const int track = track_of_row(r.doubleClickedTrack);
            if (track >= 0 && m.doc() && std::size_t(track) < m.doc()->tracks.size() &&
                m.doc()->tracks[std::size_t(track)].kind == TimelineTrackKind::Property) {
                const double t = snap_ ? snap_to_frames(*r.doubleClicked, kFps) : *r.doubleClicked;
                const Json key = Json::object(
                    {{"t", clip_round_time(t)}, {"value", value_at(m.doc()->tracks[std::size_t(track)].property, t)}});
                if (run(host, once("tl:add"), m.set_key(track, key))) m.select_clip(CutsceneModel::key_id(track, t));
            }
        }
    }

    // The menu of what was pressed on. Its items are made when it is asked for.
    if (r.context) {
        menuClip_ = r.context->key;
        menuRow_ = r.contextTrack;
        menuTime_ = std::max(0.0, r.context->at.x);
        menu_.clear();
        const auto item = [&](const char* id, const Text& label, const char* at = "") {
            toolui::menus::Item i = toolui::menus::action(ui.strings().resolve(label), {}, host.canEdit);
            i.key = id;
            i.atName = at;
            i.reason = host.canEdit ? std::string() : ui.strings().resolve("editor.timeline.stopFirst"_k);
            menu_.push_back(std::move(i));
        };
        if (!menuClip_.empty()) item("delete", "editor.timeline.delete"_k);
        const int track = track_of_row(menuRow_);
        if (track >= 0 && m.doc() && std::size_t(track) < m.doc()->tracks.size()) {
            item("mute",
                 m.doc()->tracks[std::size_t(track)].muted ? Text("editor.timeline.unmute"_k)
                                                           : Text("editor.timeline.mute"_k),
                 "tl:ctx:mute");
            item("removeTrack", "editor.timeline.removeTrack"_k, "tl:ctx:remove");
        }
        item("marker", "editor.timeline.markerHere"_k);
    }
    toolui::ContextMenuProps menu;
    menu.target = tracksId_;
    menu.name = "editor.timeline.tracksMenu"_k;
    menu.items = menu_;
    const toolui::MenuResult chosen = toolui::context_menu(ui, "menu", menu);
    if (chosen.chosen.empty() || !host.canEdit) return;
    const int track = track_of_row(menuRow_);
    if (chosen.chosen == "delete") {
        if (!m.selection.contains(menuClip_)) m.select_clip(menuClip_);
        remove_selected(host);
    } else if (chosen.chosen == "marker") {
        run(host, once("tl:marker"),
            m.add_marker(snap_ ? snap_to_frames(menuTime_, kFps) : menuTime_,
                         "marker" + std::to_string(m.marker_count() + 1)));
    } else if (track >= 0 && m.doc() && std::size_t(track) < m.doc()->tracks.size()) {
        if (chosen.chosen == "mute")
            run(host, once("tl:mute"), m.set_track(track, "muted", !m.doc()->tracks[std::size_t(track)].muted));
        else if (chosen.chosen == "removeTrack")
            if (run(host, once("tl:removetrack"), m.remove_track(track))) m.select_track(-1);
    }
}

// ------------------------------------------------------------------------------------------------------------------- side

void TimelinePanel::declare_side(toolui::Ui& ui, const CutsceneHost& host) {
    toolui::Layout column = filling();
    column.gap = toolui::Space::X4;
    ui.column("side", column);
    const std::size_t count = host.issues ? host.issues->size() : 0;
    const std::vector<toolui::TabItem> tabs{{"inspector", "editor.timeline.inspector"_k},
                                            {"markers", "editor.timeline.markers"_k},
                                            {"curve", "editor.timeline.curve"_k},
                                            {"check", count
                                                          ? Text("editor.timeline.checkCount"_k, Json{{"count", count}})
                                                          : Text("editor.timeline.check"_k)}};
    toolui::TabsProps tp;
    tp.name = "editor.timeline.sideTabs"_k;
    tp.tabs = tabs;
    tp.value = tab_;
    const toolui::TabsResult t = toolui::tabs(ui, "tabs", tp);
    if (t.changed) tab_ = t.value;
    for (const toolui::TabPlace& p : t.places) node("tl:tab:" + p.key, p.id);
    if (tab_ == "markers") {
        declare_markers(ui, host);
    } else if (tab_ == "curve") {
        declare_curve(ui, host);
    } else if (tab_ == "check") {
        declare_check(ui, host);
    } else {
        toolui::ScrollAreaProps sp;
        sp.name = "editor.timeline.inspector"_k;
        sp.layout = filling();
        toolui::scroll_area(ui, "body", sp, [&] { declare_inspector(ui, host); });
    }
    ui.close();
}

void TimelinePanel::declare_inspector(toolui::Ui& ui, const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    if (!doc) return;
    std::optional<CutsceneModel::ClipRef> one;
    if (m.selection.size() == 1) one = m.ref(*m.selection.keys.begin());
    if (m.selection.size() > 1) {
        note(ui, "many", Text("editor.timeline.many"_k, Json{{"count", m.selection.size()}}));
    } else if (one && !one->item) {
        inspect_key(ui, host, *one);
    } else if (one) {
        inspect_item(ui, host, one->track, one->source);
    } else if (m.selectedTrack >= 0 && std::size_t(m.selectedTrack) < doc->tracks.size()) {
        inspect_track(ui, host, m.selectedTrack);
    } else {
        note(ui, "empty", "editor.timeline.inspectorHelp"_k);
    }
}

void TimelinePanel::inspect_key(toolui::Ui& ui, const CutsceneHost& host, const CutsceneModel::ClipRef& ref) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    const TimelineTrack& tr = doc->tracks[std::size_t(ref.track)];
    const ClipKey* key = m.key_near(ref.track, ref.t);
    if (!key) return;
    const ClipTrack& ct = tr.property;
    const bool edit = host.canEdit;
    // Keyed by the key: what a field was being given is not given to another one.
    const std::string scope = "key:" + CutsceneModel::key_id(ref.track, ref.t);
    toolui::Layout column;
    column.gap = toolui::Space::X4;
    column.shrink = 0.0f;
    ui.column(scope, column);
    note(ui, "header",
         Text("editor.timeline.keyAt"_k, Json{{"time", std::format("{:.3f}", ref.t)},
                                              {"track", tr.name},
                                              {"field", ct.component + "." + ct.spelled}}));
    const std::string path = m.path;
    const int track = ref.track;
    field_row(ui, "time", "editor.timeline.time"_k, [&] {
        node("tl:keytime", ui.child_id("value"));
        if (const auto v =
                number_edit(ui, "value", "editor.timeline.time"_k, ref.t, {0.0, doc->duration, 4, "s", edit}))
            later_ = [this, &host, &m, track, from = ref.t, to = *v] {
                if (run(host, once("tl:keytime"), m.move_key(track, from, to)))
                    m.select_clip(CutsceneModel::key_id(track, to));
            };
    });
    // The key as it is, with what was given instead of its value or its way on.
    const auto put = [this, &host, &m, track](Json next) {
        later_ = [this, &host, &m, track, next = std::move(next)] {
            run(host, once("tl:value"), m.set_key(track, next));
        };
    };
    const Json now = key_json(ct, *key, ref.t);
    field_row(ui, "value", "editor.timeline.value"_k, [&] {
        node("tl:value", ui.child_id("value"));
        if (ct.stepped) {
            if (const auto s = text_edit(ui, "value", "editor.timeline.value"_k, key->raw.dump(), edit)) {
                auto parsed = parse_json(*s, "value");
                if (!parsed.ok()) {
                    m.error = "value is not valid JSON: " + parsed.error().to_string();
                    return;
                }
                Json next = now;
                next["value"] = *parsed;
                put(std::move(next));
            }
        } else if (ct.channels <= 1) {
            if (const auto v = number_edit(ui, "value", "editor.timeline.value"_k, double(key->value[0]),
                                           {-1e9, 1e9, -1, {}, edit})) {
                Json next = now;
                next["value"] = std::round(*v * 1e5) / 1e5;
                put(std::move(next));
            }
        } else {
            toolui::VectorFieldProps p;
            p.name = "editor.timeline.value"_k;
            p.count = std::clamp(ct.channels, 2, 4);
            for (int c = 0; c < p.count; ++c) p.values[std::size_t(c)] = double(key->value[std::size_t(c)]);
            p.enabled = edit;
            p.layout.grow = 1.0f;
            const toolui::VectorFieldResult r = toolui::vector_field(ui, "value", p);
            if (r.committed) {
                Json values = Json::array();
                for (int c = 0; c < p.count; ++c) values.push_back(std::round(r.values[std::size_t(c)] * 1e5) / 1e5);
                Json next = now;
                next["value"] = std::move(values);
                put(std::move(next));
            }
        }
    });
    if (!ct.stepped) {
        field_row(ui, "interp", "editor.timeline.interp"_k, [&] {
            std::vector<toolui::DropOption> options;
            for (const char* n : {"linear", "step", "bezier"}) options.push_back(option(n, literal_text(n)));
            for (const std::string& n : clip_ease_names())
                if (n != "linear") options.push_back(option(n, literal_text(n)));
            node("tl:interp", ui.child_id("value"));
            lists_.emplace_back("tl:interp:", ui.child_id("value.list"));
            toolui::DropDownProps p;
            p.name = "editor.timeline.interp"_k;
            p.options = options;
            p.value = key_interp_name(*key);
            p.enabled = edit;
            p.reason = "editor.timeline.stopFirst"_k;
            p.layout.grow = 1.0f;
            const toolui::DropDownResult r = toolui::drop_down(ui, "value", p);
            if (r.changed && r.value != p.value) {
                Json next = Json::object({{"t", now["t"]}, {"value", now["value"]}});
                if (r.value != "linear") next["interp"] = r.value;
                put(std::move(next));
            }
        });
    }
    ui.close();
}

void TimelinePanel::inspect_item(toolui::Ui& ui, const CutsceneHost& host, int track, int source) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    const TimelineItem* item = m.item_at(track, source);
    if (!item) return;
    const TimelineTrack& tr = doc->tracks[std::size_t(track)];
    const bool edit = host.canEdit;
    toolui::Layout column;
    column.gap = toolui::Space::X4;
    column.shrink = 0.0f;
    ui.column("item:" + CutsceneModel::item_id(track, source), column);
    note(ui, "header", Text("editor.timeline.itemOf"_k, Json{{"track", tr.name}}));
    const std::string keyOf = m.path + ":" + std::to_string(track) + ":" + std::to_string(source);
    const auto set = [this, &host, &m, track, source, keyOf](const char* field, Json value) {
        later_ = [this, &host, &m, track, source, keyOf, field, value = std::move(value)] {
            run(host, std::string("tl:item:") + field + ":" + keyOf,
                m.set_item(track, source, Json::object({{field, value}})));
        };
    };
    const auto number = [&](const char* field, const Text& label, double value, double lo, double hi,
                            const char* unit) {
        field_row(ui, field, label, [&] {
            node(std::string("tl:item-field:") + field, ui.child_id("value"));
            if (const auto v = number_edit(ui, "value", label, value, {lo, hi, -1, unit, edit})) set(field, *v);
        });
    };
    const auto text = [&](const char* field, const Text& label, const std::string& value) {
        field_row(ui, field, label, [&] {
            node(std::string("tl:item-field:") + field, ui.child_id("value"));
            if (const auto s = text_edit(ui, "value", label, value, edit)) set(field, *s);
        });
    };
    const auto color = [&](const char* field, const Text& label, const Color& value) {
        field_row(ui, field, label, [&] {
            node(std::string("tl:item-field:") + field, ui.child_id("value"));
            if (const auto c = color_edit(ui, "value", label, value, edit)) set(field, *c);
        });
    };
    const auto json = [&](const char* field, const Text& label, const Json& value) {
        field_row(ui, field, label, [&] {
            node(std::string("tl:item-field:") + field, ui.child_id("value"));
            if (const auto s = text_edit(ui, "value", label, value.is_null() ? "{}" : value.dump(), edit)) {
                auto parsed = parse_json(*s, field);
                if (parsed.ok())
                    set(field, *parsed);
                else
                    m.error = std::string(field) + " is not valid JSON: " + parsed.error().to_string();
            }
        });
    };
    const double end = doc->duration;
    number("at", "editor.timeline.at"_k, item->at, 0.0, end, "s");
    switch (tr.kind) {
        case TimelineTrackKind::Card: {
            number("duration", "editor.timeline.duration"_k, item->duration, 0.05, end, "s");
            text("text", "editor.timeline.text"_k, item->text);
            number("fadeIn", "editor.timeline.fadeIn"_k, item->fadeIn, 0.0, 60.0, "s");
            number("fadeOut", "editor.timeline.fadeOut"_k, item->fadeOut, 0.0, 60.0, "s");
            field_row(ui, "position", "editor.timeline.position"_k, [&] {
                toolui::VectorFieldProps p;
                p.name = "editor.timeline.position"_k;
                p.count = 2;
                p.values = {double(item->position.x), double(item->position.y), 0.0, 0.0};
                p.min = 0.0;
                p.max = 1.0;
                p.decimals = 3;
                p.enabled = edit;
                p.layout.grow = 1.0f;
                const toolui::VectorFieldResult r = toolui::vector_field(ui, "value", p);
                auto unit = [](double v) { return std::round(std::clamp(v, 0.0, 1.0) * 1000.0) / 1000.0; };
                if (r.committed) set("position", Json::array({unit(r.values[0]), unit(r.values[1])}));
            });
            // The style is one object: what the file has, with the one value changed.
            Json style = Json::object();
            const Json& raw = m.raw();
            if (raw.is_object() && raw.contains("tracks") && raw["tracks"].is_array() &&
                std::size_t(track) < raw["tracks"].size()) {
                const Json& items = raw["tracks"][std::size_t(track)];
                if (items.is_object() && items.contains("items") && items["items"].is_array() &&
                    std::size_t(source) < items["items"].size()) {
                    const Json& it = items["items"][std::size_t(source)];
                    if (it.is_object() && it.contains("style") && it["style"].is_object()) style = it["style"];
                }
            }
            field_row(ui, "size", "editor.timeline.size"_k, [&] {
                if (const auto v = number_edit(ui, "value", "editor.timeline.size"_k, double(item->style.size),
                                               {0.01, 0.5, 3, {}, edit})) {
                    Json next = style;
                    next["size"] = *v;
                    set("style", std::move(next));
                }
            });
            field_row(ui, "color", "editor.timeline.color"_k, [&] {
                if (const auto c = color_edit(ui, "value", "editor.timeline.color"_k, item->style.color, edit)) {
                    Json next = style;
                    next["color"] = *c;
                    set("style", std::move(next));
                }
            });
            if (!item->words.empty())
                note(ui, "words", Text("editor.timeline.words"_k, Json{{"count", item->words.size()}}));
            break;
        }
        case TimelineTrackKind::Fade:
            number("duration", "editor.timeline.duration"_k, item->duration, 0.05, end, "s");
            color("color", "editor.timeline.color"_k, item->color);
            number("from", "editor.timeline.from"_k, double(item->from), 0.0, 1.0, "");
            number("to", "editor.timeline.to"_k, double(item->to), 0.0, 1.0, "");
            break;
        case TimelineTrackKind::Sound:
            text("sound", "editor.timeline.soundFile"_k, item->file);
            number("volume", "editor.timeline.volume"_k, double(item->volume), 0.0, 4.0, "");
            text("bus", "editor.timeline.bus"_k, item->bus);
            break;
        case TimelineTrackKind::Music:
            text("music", "editor.timeline.musicFile"_k, item->file);
            number("volume", "editor.timeline.volume"_k, double(item->volume), 0.0, 4.0, "");
            number("duration", "editor.timeline.duration"_k, item->duration, 0.0, end, "s");
            number("fadeIn", "editor.timeline.fadeIn"_k, item->fadeIn, 0.0, 60.0, "s");
            number("fadeOut", "editor.timeline.fadeOut"_k, item->fadeOut, 0.0, 60.0, "s");
            break;
        case TimelineTrackKind::Event:
            text("name", "editor.timeline.eventName"_k, item->name);
            json("data", "editor.timeline.data"_k, item->data);
            break;
        case TimelineTrackKind::Command:
            field_row(ui, "command", "editor.timeline.command"_k, [&] {
                std::vector<toolui::DropOption> commands;
                for (const std::string& c : timeline_allowed_commands()) commands.push_back(option(c, literal_text(c)));
                toolui::DropDownProps p;
                p.name = "editor.timeline.command"_k;
                p.options = commands;
                p.value = item->command;
                p.enabled = edit;
                p.reason = "editor.timeline.stopFirst"_k;
                p.layout.grow = 1.0f;
                const toolui::DropDownResult r = toolui::drop_down(ui, "value", p);
                if (r.changed && r.value != item->command) set("command", r.value);
            });
            json("args", "editor.timeline.args"_k, item->data);
            break;
        case TimelineTrackKind::Animation:
            text("clip", "editor.timeline.clip"_k, item->clip);
            text("entity", "editor.timeline.entity"_k, item->entity);
            number("speed", "editor.timeline.speed"_k, double(item->speed), 0.01, 16.0, "");
            field_row(ui, "loop", "editor.timeline.loop"_k, [&] {
                toolui::CheckboxProps p;
                p.name = "editor.timeline.loop"_k;
                p.hideName = true;
                p.value = item->loop ? toolui::CheckState::On : toolui::CheckState::Off;
                p.enabled = edit;
                p.reason = "editor.timeline.stopFirst"_k;
                const toolui::CheckResult r = toolui::checkbox(ui, "value", p);
                if (r.changed) set("loop", r.checked);
            });
            break;
        case TimelineTrackKind::Property: break;
    }
    ui.close();
}

void TimelinePanel::inspect_track(toolui::Ui& ui, const CutsceneHost& host, int track) {
    CutsceneModel& m = *host.model;
    const TimelineTrack& tr = m.doc()->tracks[std::size_t(track)];
    const bool edit = host.canEdit;
    toolui::Layout column;
    column.gap = toolui::Space::X4;
    column.shrink = 0.0f;
    ui.column("track:" + std::to_string(track), column);
    note(ui, "header", kind_text(tr.kind));
    const auto set = [this, &host, &m, track](const char* field, Json value) {
        later_ = [this, &host, &m, track, field, value = std::move(value)] {
            run(host, once("tl:track"), m.set_track(track, field, value));
        };
    };
    field_row(ui, "name", "editor.timeline.name"_k, [&] {
        node("tl:rename", ui.child_id("value"));
        if (const auto s = text_edit(ui, "value", "editor.timeline.name"_k, tr.name, edit))
            if (!s->empty()) set("name", *s);
    });
    const bool property = tr.kind == TimelineTrackKind::Property;
    if (property || tr.kind == TimelineTrackKind::Animation)
        field_row(ui, "entity", "editor.timeline.entity"_k, [&] {
            node("tl:aim", ui.child_id("value"));
            if (const auto s =
                    text_edit(ui, "value", "editor.timeline.entity"_k, tr.entity, edit, "editor.timeline.ownEntity"_k))
                set("entity", *s);
        });
    if (property)
        note(ui, "what",
             Text("editor.timeline.fieldKeys"_k, Json{{"field", tr.property.component + "." + tr.property.spelled},
                                                      {"count", tr.property.keys.size()}}));
    else
        note(ui, "what", Text("editor.timeline.items"_k, Json{{"count", tr.items.size()}}));
    toolui::CheckboxProps muted;
    muted.name = "editor.timeline.muted"_k;
    muted.value = tr.muted ? toolui::CheckState::On : toolui::CheckState::Off;
    muted.enabled = edit;
    muted.reason = "editor.timeline.stopFirst"_k;
    node("tl:muted", ui.child_id("muted"));
    const toolui::CheckResult r = toolui::checkbox(ui, "muted", muted);
    if (r.changed) set("muted", r.checked);
    ui.close();
}

void TimelinePanel::declare_markers(toolui::Ui& ui, const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    toolui::ButtonProps add;
    add.name = "editor.timeline.addMarker"_k;
    add.icon = toolui::Icon::Add;
    add.tooltip = "editor.timeline.addMarkerTip"_k;
    add.enabled = host.canEdit;
    add.reason = "editor.timeline.stopFirst"_k;
    node("tl:addmarker", ui.child_id("add"));
    if (toolui::button(ui, "add", add).clicked)
        later_ = [this, &host, &m] {
            run(host, once("tl:marker"),
                m.add_marker(snap_ ? snap_to_frames(host.playhead, kFps) : host.playhead,
                             "marker" + std::to_string(m.marker_count() + 1)));
        };
    if (markersOf_.lock() != m.shared()) {
        markersOf_ = m.shared();
        markerRows_.items.clear();
        for (std::size_t i = 0; i < doc->markers.size(); ++i)
            markerRows_.items.push_back({"m" + std::to_string(i), doc->markers[i].name, {}});
        markerRows_.changed();
    }
    toolui::ListProps list;
    list.name = "editor.timeline.markers"_k;
    list.model = &markerRows_;
    list.selection = &markerSelection_;
    list.multiple = false;
    list.typeToFind = false;
    list.placeholder = "editor.timeline.noMarkers"_k;
    list.layout = filling();
    list.content = [&](toolui::Ui& inside, const toolui::RowInfo& row) {
        const int i = int(row.row);
        const TimelineDoc* d = m.doc();
        if (!d || std::size_t(i) >= d->markers.size()) return;
        const auto& marker = d->markers[std::size_t(i)];
        if (const auto s = text_edit(inside, "name", "editor.timeline.name"_k, marker.name, host.canEdit))
            later_ = [this, &host, &m, i, name = *s] { run(host, once("tl:marker"), m.rename_marker(i, name)); };
        if (const auto v = number_edit(inside, "time", "editor.timeline.time"_k, marker.t,
                                       {0.0, d->duration, 3, "s", host.canEdit, 88.0f}))
            later_ = [this, &host, &m, i, t = *v] { run(host, once("tl:marker"), m.move_marker(i, t)); };
        toolui::ButtonProps del;
        del.name = "editor.timeline.delete"_k;
        del.icon = toolui::Icon::Close;
        del.bare = true;
        del.tooltip = "editor.timeline.removeMarker"_k;
        del.enabled = host.canEdit;
        del.reason = "editor.timeline.stopFirst"_k;
        if (toolui::button(inside, "remove", del).clicked)
            later_ = [this, &host, &m, i] { run(host, once("tl:marker"), m.remove_marker(i)); };
    };
    const toolui::ListResult r = toolui::list(ui, "markers", list);
    if (r.activated && host.seek) {
        const std::optional<std::size_t> i = markerRows_.index_of(*r.activated);
        if (i && *i < doc->markers.size()) host.seek(doc->markers[*i].t);
    }
}

void TimelinePanel::declare_curve(toolui::Ui& ui, const CutsceneHost& host) {
    CutsceneModel& m = *host.model;
    const TimelineDoc* doc = m.doc();
    const int track = m.selectedTrack;
    if (track < 0 || std::size_t(track) >= doc->tracks.size() ||
        doc->tracks[std::size_t(track)].kind != TimelineTrackKind::Property) {
        note(ui, "curve-help", "editor.timeline.curveNeedsTrack"_k);
        return;
    }
    curves_.show(m.shared(), track);
    if (!curves_.editable()) {
        note(ui, "curve-stepped", "editor.timeline.curveStepped"_k);
        return;
    }
    const std::string of = m.path + "#" + std::to_string(track);
    if (of != curveOf_) {
        curveOf_ = of;
        curveView_ = {};
        curveSelection_.clear();
    }
    toolui::CurveEditorProps p;
    p.name = "editor.timeline.curve"_k;
    p.model = &curves_;
    p.view = &curveView_;
    p.selection = &curveSelection_;
    p.fps = snap_ ? double(kFps) : 0.0;
    p.playhead = host.playhead;
    p.enabled = host.canEdit;
    p.reason = "editor.timeline.stopFirst"_k;
    p.layout = filling();
    node("tl:curve", ui.child_id("curve"));
    const toolui::CurveEditorResult r = toolui::curve_editor(ui, "curve", p);
    if (r.edit) {
        curves_.apply(*r.edit);
        if (r.edit->ended) {
            if (r.edit->cancelled) {
                curves_.give_up();
            } else {
                const std::vector<ModelCall> calls = m.replace_keys(track, curves_.take());
                if (!run(host, once("tl:curve"), calls)) curves_.give_up();
            }
        }
    }
    if (r.add) run(host, once("tl:curve"), m.replace_keys(track, curves_.with_key(*r.add)));
    if (!r.remove.empty()) {
        Json keys = curves_.without(r.remove);
        if (keys.empty())
            m.error = ui.strings().resolve("editor.timeline.keepOneKey"_k);
        else
            run(host, once("tl:curve"), m.replace_keys(track, std::move(keys)));
    }
}

void TimelinePanel::declare_check(toolui::Ui& ui, const CutsceneHost& host) {
    if (!host.checkNote.empty())
        note(ui, "note", literal_text(host.checkNote));
    else
        note(ui, "help", "editor.timeline.checkHelp"_k);
    if (issuesSeen_ != host.issuesRevision) {
        issuesSeen_ = host.issuesRevision;
        issueRows_.items.clear();
        if (host.issues)
            for (std::size_t i = 0; i < host.issues->size(); ++i) {
                const CutsceneIssue& is = (*host.issues)[i];
                issueRows_.items.push_back(
                    {std::to_string(i), std::string(is.error ? "error " : "warning ") + is.pointer + ": " + is.message,
                     is.error ? toolui::Icon::Error : toolui::Icon::Warning});
            }
        issueRows_.changed();
        issueSelection_.clear();
    }
    toolui::ListProps list;
    list.name = "editor.timeline.check"_k;
    list.model = &issueRows_;
    list.selection = &issueSelection_;
    list.multiple = false;
    list.layout = filling();
    const std::string listId = ui.child_id("issues");
    for (std::size_t i = 0; i < issueRows_.items.size() && i < 16; ++i)
        node("tl:issue:" + std::to_string(i), toolui::view_row_id(listId, issueRows_.items[i].key));
    const toolui::ListResult r = toolui::list(ui, "issues", list);
    if ((r.changed || r.activated) && host.issues && host.showIssue && !issueSelection_.cursor.empty()) {
        const std::optional<std::size_t> i = issueRows_.index_of(issueSelection_.cursor);
        if (i && *i < host.issues->size()) host.showIssue((*host.issues)[*i]);
    }
}

}  // namespace fa::editor
