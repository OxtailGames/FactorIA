// The "2D clips" view of the Animation panel: see anim_clips_panel.h. What an edit does is anim_edit.cpp's; this file
// is what is shown and which gesture makes which command.
#include "anim_clips_panel.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>

#include "editor_internal.h"
#include "fa/scene/animation.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

namespace {

constexpr double kBoth = 1e-9;

// One starting point per game feel action (docs/GAME_FEEL.md, "Effects as data"): a press appends it to the box.
struct FeelPreset {
    const char* action;
    const char* json;
    const char* tip;
};
const FeelPreset kFeelPresets[] = {
    {"hitStop", R"({"action": "hitStop", "duration": 0.06})", "Add: freeze the game for a moment (a hit lands)"},
    {"shake", R"({"action": "shake", "amount": 0.35})", "Add: shake the camera"},
    {"flash", R"({"action": "flash", "color": "#ffffff", "duration": 0.1})", "Add: flash the entity that plays"},
    {"push", R"({"action": "push", "direction": [1, 0], "speed": 6, "local": true})",
     "Add: knock the entity back (local: relative to its facing)"},
    {"squash", R"({"action": "squash", "amount": 0.25, "duration": 0.2})", "Add: squash and stretch the entity"},
    {"spawn", R"({"action": "spawn", "prefab": "prefabs/effect.prefab.json", "lifetime": 1})",
     "Add: spawn a prefab at the entity; lifetime removes it"},
    {"sound", R"({"action": "sound", "path": "audio/hit.wav"})", "Add: play a sound"},
};

// The text box as the `feel` value: null = none, else an action object or an array. An error when it does not parse.
Result<Json> feel_value(const std::string& text) {
    if (text.find_first_not_of(" \t\r\n") == std::string::npos) return Json();
    return parse_json_box(text);
}

std::string event_label(const ClipEvent& e) {
    if (e.feel.empty()) return e.name;
    return (e.name.empty() ? std::string() : e.name + " ") + "[" + e.feel[0].value("action", std::string("feel")) +
           (e.feel.size() > 1 ? "+" : "") + "]";
}

void mark(AnimNodes& nodes, const toolui::Ui& ui, const std::string& name, toolui::NodeIndex node) {
    if (node != toolui::kNoNode) nodes.emplace_back(name, ui.node(node).id);
}

toolui::Layout wrap_row() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.wrap = true;
    row.align = toolui::Align::Center;
    row.gap = toolui::Space::X6;
    row.shrink = 0.0f;
    return row;
}

toolui::Layout sized(float width) {
    toolui::Layout layout;
    layout.width = width;
    layout.shrink = 0.0f;
    return layout;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ curves --
// The drawn tracks as the toolkit's curves, one per channel. While keys or handles are dragged the model shows where
// they go; the command is written when the pointer lets go.
class AnimClipsPanel::Curves final : public toolui::CurveModel {
public:
    struct Line {
        int track = 0, channel = 0;
        std::vector<toolui::CurveKeyPoint> keys, was;
        std::uint64_t revision = 1;
    };

    std::shared_ptr<const ClipAsset> clip;
    std::vector<int> tracks;
    std::vector<Line> lines;
    std::uint64_t stamp = 1;
    bool live = false;

    void build(std::shared_ptr<const ClipAsset> next, std::vector<int> drawn) {
        clip = std::move(next);
        tracks = std::move(drawn);
        lines.clear();
        ++stamp;
        live = false;
        for (int ti : tracks) {
            const ClipTrack& tr = clip->tracks[static_cast<std::size_t>(ti)];
            for (int c = 0; c < tr.channels && lines.size() < toolui::kMaxCurves; ++c) {
                Line line;
                line.track = ti;
                line.channel = c;
                line.revision = stamp;
                line.keys.reserve(tr.keys.size());
                for (std::size_t i = 0; i < tr.keys.size(); ++i) {
                    const ClipKey& k = tr.keys[i];
                    toolui::CurveKeyPoint p;
                    p.id = static_cast<std::uint32_t>(i + 1);
                    p.t = k.t;
                    p.value = k.value[static_cast<std::size_t>(c)];
                    p.in = k.inTan[static_cast<std::size_t>(c)];
                    p.out = k.outTan[static_cast<std::size_t>(c)];
                    p.segment = k.interp == ClipInterp::Step     ? toolui::CurveSegment::Step
                                : k.interp == ClipInterp::Bezier ? toolui::CurveSegment::Bezier
                                : k.interp == ClipInterp::Ease   ? toolui::CurveSegment::Ease
                                                                 : toolui::CurveSegment::Linear;
                    p.handles =
                        k.interp == ClipInterp::Bezier ? toolui::CurveHandles::Broken : toolui::CurveHandles::Auto;
                    line.keys.push_back(p);
                }
                line.was = line.keys;
                lines.push_back(std::move(line));
            }
        }
    }
    static std::string line_key(const Line& l) { return std::format("t{}c{}", l.track, l.channel); }

    std::size_t curve_count() const override { return lines.size(); }
    toolui::CurveInfo curve(std::size_t i) const override {
        const Line& l = lines[i];
        const ClipTrack& tr = clip->tracks[static_cast<std::size_t>(l.track)];
        toolui::CurveInfo info;
        info.key = line_key(l);
        static const char* kChannel[4] = {".x", ".y", ".z", ".w"};
        info.name = (tr.path.empty() ? std::string() : tr.path + " ") + track_title(tr) +
                    (tr.channels > 1 ? kChannel[std::clamp(l.channel, 0, 3)] : "");
        const int axis = tr.channel >= 0 ? tr.channel : l.channel;
        info.palette = std::clamp(axis, 0, 6);
        // Keys keep their kind: the key menu changes it (anim.set_interp takes easing names a curve has no word for).
        info.modes = 0;
        return info;
    }
    std::uint64_t revision() const override { return stamp; }
    std::uint64_t curve_revision(std::size_t i) const override { return lines[i].revision; }
    std::size_t key_count(std::size_t i) const override { return lines[i].keys.size(); }
    toolui::CurveKeyPoint key(std::size_t i, std::size_t k) const override { return lines[i].keys[k]; }
    void sample(std::size_t i, std::span<const double> times, std::span<double> values) const override {
        const Line& l = lines[i];
        const ClipTrack& tr = clip->tracks[static_cast<std::size_t>(l.track)];
        for (std::size_t n = 0; n < times.size() && n < values.size(); ++n) {
            const double t = std::clamp(times[n], 0.0, static_cast<double>(clip->duration));
            if (!live) {
                std::array<float, 4> v{};
                const Json* raw = nullptr;
                sample_clip_track(tr, static_cast<float>(t), v, &raw);
                values[n] = v[static_cast<std::size_t>(l.channel)];
                continue;
            }
            // While a drag shows where the keys go, the line runs through them.
            const auto after = std::upper_bound(l.keys.begin(), l.keys.end(), t,
                                                [](double at, const toolui::CurveKeyPoint& p) { return at < p.t; });
            if (after == l.keys.begin()) {
                values[n] = l.keys.empty() ? 0.0 : l.keys.front().value;
            } else if (after == l.keys.end()) {
                values[n] = l.keys.back().value;
            } else {
                const toolui::CurveKeyPoint& a = *(after - 1);
                const toolui::CurveKeyPoint& b = *after;
                const double span = std::max(1e-9, b.t - a.t), s = (t - a.t) / span;
                if (a.segment == toolui::CurveSegment::Step) {
                    values[n] = a.value;
                } else if (a.segment == toolui::CurveSegment::Bezier) {
                    const double s2 = s * s, s3 = s2 * s;
                    values[n] = (2 * s3 - 3 * s2 + 1) * a.value + (s3 - 2 * s2 + s) * span * a.out +
                                (-2 * s3 + 3 * s2) * b.value + (s3 - s2) * span * b.in;
                } else {
                    values[n] = a.value + (b.value - a.value) * s;
                }
            }
        }
    }
    double min_time(std::size_t) const override { return 0.0; }
};

// --------------------------------------------------------------------------------------------------------- the panel --
AnimClipsPanel::AnimClipsPanel(Editor& ed) : ed_(ed), curves_(std::make_unique<Curves>()) { sheet_.host = this; }
AnimClipsPanel::~AnimClipsPanel() = default;

void AnimClipsPanel::release() {
    cancel();
    clip_.reset();
    built_.reset();
    curves_ = std::make_unique<Curves>();
    cache_.clear();
    groups_.clear();
    sheet_.data = {};
    sheet_.changed();
    sheetShown_ = false;
    nodes_.clear();
    lists_.clear();
    menu_.clear();
    newOpen_ = eventOpen_ = false;
}

void AnimClipsPanel::cancel() {
    sheet_.cancel();
    if (curves_->live && curves_->clip) curves_->build(curves_->clip, curves_->tracks);
}

void AnimClipsPanel::declare(toolui::Ui& ui) {
    AnimUi& u = ed_.anim_;
    nodes_.clear();
    lists_.clear();
    sheetShown_ = false;
    toolui::Layout root;
    root.grow = 1.0f;
    root.minHeight = 0.0f;
    root.gap = toolui::Space::X6;
    root.paddingX = toolui::Space::X8;
    root.paddingY = toolui::Space::X6;
    toolui::ScrollAreaProps area;
    area.name = "editor.anim.clips"_k;
    area.layout = root;
    toolui::scroll_area(ui, "clips", area, [&] {
        const auto message = [&](std::string_view key, const toolui::Text& text) {
            toolui::LabelProps label;
            label.text = text;
            label.wrap = true;
            label.dim = true;
            toolui::label(ui, key, label);
        };
        declare_motion(ui, nodes_);
        // The popups and the drag in hand are about the clip shown.
        const auto give_up = [&] {
            newOpen_ = eventOpen_ = false;
            sheet_.cancel();
        };
        if (ed_.play_ != PlayState::Edit) {
            give_up();
            clip_.reset();
            message("running", "editor.anim.running"_k);
            return;
        }
        ed_.anim_refresh_owner();
        const Entity owner = ed_.anim_owner();
        if (owner.is_null()) {
            give_up();
            clip_.reset();
            const Entity sel = ed_.selected();
            if (sel.is_null()) {
                message("selectOne", "editor.anim.selectOne"_k);
                declare_autorig(ui);  // a rig is made from pictures: it needs no entity
                return;
            }
            message("noAnimator", {"editor.anim.noAnimator"_k, Json::object({{"name", ed_.world().info(sel).name}})});
            toolui::ButtonProps add;
            add.name = "editor.anim.addAnimator"_k;
            add.layout.alignSelf = toolui::Align::Start;
            const auto r = toolui::button(ui, "addAnimator", add);
            mark(nodes_, ui, "anim:addanimator", r.node);
            if (r.clicked) {
                std::string err;
                const CommandResult result = ed_.edit_command(
                    "anim:addanimator:" + std::to_string(ed_.uiFrame_), "scene.set_component",
                    Json::object(
                        {{"id", ed_.world().id_of(sel)}, {"component", "Animator"}, {"fields", Json::object()}}),
                    &err);
                if (!result.ok)
                    ed_.notify(toolui::Text("editor.anim_clips.say.couldNotAddAnAnimator"_k, Json{{"err", err}}), 2);
                ui.invalidate();
            }
            declare_autorig(ui);
            return;
        }
        if (std::string next = ed_.anim_clip_path(); next != path_) {
            give_up();
            path_ = std::move(next);
        }
        // What is being dragged or typed is of this clip: given up when another one shows.
        ui.edit_target(path_);
        clip_.reset();
        if (!path_.empty()) {
            auto loaded = load_anim_clip(path_);
            if (loaded.ok())
                clip_ = *loaded;
            else
                u.error = loaded.error().to_string();
        }
        declare_toolbar(ui);
        if (clip_) {
            declare_sheet(ui);
            if (u.curves) declare_curves(ui);
        } else {
            message("noClip", "editor.anim.noClip"_k);
        }
        if (!u.error.empty()) {
            toolui::LabelProps error;
            error.text = literal_text(u.error);
            error.wrap = true;
            error.selectable = true;
            toolui::label(ui, "error", error);
        }
        declare_generate(ui);
        declare_autorig(ui);
        declare_new_clip(ui);
        declare_event(ui);
        declare_menu(ui);
    });
}

void AnimClipsPanel::declare_toolbar(toolui::Ui& ui) {
    AnimUi& u = ed_.anim_;
    const Entity owner = ed_.anim_owner();
    const Animator* animator = ed_.world().get<Animator>(owner);
    std::vector<std::string> names;
    if (animator && animator->clips.is_object())
        for (auto it = animator->clips.begin(); it != animator->clips.end(); ++it) names.push_back(it.key());

    const auto button = [&](std::string_view key, const std::string& at, toolui::ButtonProps props) {
        const auto r = toolui::button(ui, key, props);
        mark(nodes_, ui, at, r.node);
        return r.clicked;
    };
    const auto toggle = [&](std::string_view key, const std::string& at, const toolui::Text& name,
                            const toolui::Text& tip, bool& value) {
        toolui::ButtonProps props;
        props.name = name;
        props.tooltip = tip;
        props.style = toolui::ButtonStyle::Toggle;
        props.on = value;
        const auto r = toolui::button(ui, key, props);
        mark(nodes_, ui, at, r.node);
        if (r.changed) {
            value = !value;
            ui.invalidate();
        }
        return r.changed;
    };

    ui.row("play", wrap_row());
    {
        toolui::LabelProps who;
        who.text = literal_text(ed_.world().info(owner).name);
        who.dim = true;
        who.layout.shrink = 1.0f;
        toolui::label(ui, "owner", who);
        std::vector<toolui::DropOption> options;
        for (const std::string& n : names) options.push_back({menus::escaped_key(n), literal_text(n)});
        toolui::DropDownProps clips;
        clips.name = "editor.anim.clip"_k;
        clips.tooltip = "editor.anim.clipTip"_k;
        clips.options = options;
        clips.value = u.clipName.empty() ? std::string() : menus::escaped_key(u.clipName);
        clips.allowNone = true;
        clips.layout = sized(140.0f);
        const auto picked = toolui::drop_down(ui, "clip", clips);
        mark(nodes_, ui, "anim:clips", picked.node);
        if (picked.node != toolui::kNoNode) lists_.emplace_back("anim:clip:", ui.node(picked.node).id);
        if (picked.changed)
            for (const std::string& n : names)
                if (menus::escaped_key(n) == picked.value) ed_.anim_select_clip(n);
        toolui::ButtonProps make;
        make.name = "editor.anim.newClip"_k;
        make.icon = toolui::Icon::Add;
        make.tooltip = "editor.anim.newClipTip"_k;
        newAnchor_ = ui.child_id("new");
        if (button("new", "anim:newclip", make)) {
            u.newClipName = unique_name(names, "clip");
            u.error.clear();
            newOpen_ = newFocus_ = !newOpen_;
            ui.invalidate();
        }
        if (clip_) {
            toolui::ButtonProps play;
            play.name = u.playing ? "editor.anim.pause"_k : "editor.anim.play"_k;
            play.icon = u.playing ? toolui::Icon::Pause : toolui::Icon::Play;
            play.style = toolui::ButtonStyle::Primary;
            play.tooltip = "editor.anim.playTip"_k;
            if (button("play", "anim:play", play)) toggle_play();
            toolui::ButtonProps rewind;
            rewind.name = "editor.anim.rewind"_k;
            rewind.icon = toolui::Icon::ChevronLeft;
            rewind.compactable = true;
            rewind.tooltip = "editor.anim.rewindTip"_k;
            if (button("rewind", "anim:rewind", rewind)) {
                u.playing = false;
                ed_.anim_set_playhead(0);
            }
            toggle("loop", "anim:loop", "editor.anim.loop"_k, "editor.anim.loopTip"_k, u.loopPreview);
            toolui::NumberFieldProps speed;
            speed.name = "editor.anim.speed"_k;
            speed.tooltip = "editor.anim.speed"_k;
            speed.value = u.speed;
            speed.min = 0.1;
            speed.max = 4.0;
            speed.step = 0.01;
            speed.decimals = 2;
            speed.unit = "x";
            speed.layout = sized(72.0f);
            const auto s = toolui::number_field(ui, "speed", speed);
            mark(nodes_, ui, "anim:speed", s.node);
            if (s.changed) u.speed = static_cast<float>(s.value);
            toolui::LabelProps time;
            time.text = literal_text(std::format("{:.3f}s  f{}", u.playhead, std::llround(u.playhead * u.fps)));
            time.layout = sized(96.0f);
            toolui::label(ui, "time", time);
        }
    }
    ui.close();
    if (!clip_) return;

    ui.row("modes", wrap_row());
    {
        std::vector<toolui::DropOption> rates;
        for (int f : {12, 24, 30, 60})
            rates.push_back({std::to_string(f), toolui::Text("editor.anim_clips.say.fps"_k, Json{{"f", f}})});
        toolui::DropDownProps fps;
        fps.name = "editor.anim.fps"_k;
        fps.tooltip = "editor.anim.fpsTip"_k;
        fps.options = rates;
        fps.value = std::to_string(u.fps);
        fps.layout = sized(84.0f);
        const auto rate = toolui::drop_down(ui, "fps", fps);
        mark(nodes_, ui, "anim:fps", rate.node);
        if (rate.node != toolui::kNoNode) lists_.emplace_back("anim:fps:", ui.node(rate.node).id);
        if (rate.changed)
            for (int f : {12, 24, 30, 60})
                if (rate.value == std::to_string(f)) u.fps = f;
        toggle("snap", "anim:snap", "editor.anim.snap"_k, "editor.anim.snapTip"_k, u.snap);
        toggle("record", "anim:record", u.recording ? "editor.anim.recording"_k : "editor.anim.record"_k,
               "editor.anim.recordTip"_k, u.recording);
        if (toggle("onion", "anim:onion", "editor.anim.onion"_k, "editor.anim.onionTip"_k, u.onion))
            ed_.wake_in(0.0, "anim onion");
        if (u.onion) {
            const auto count = [&](std::string_view key, const toolui::Text& name, int& value, int low, int high) {
                toolui::NumberFieldProps props;
                props.name = name;
                props.tooltip = name;
                props.value = value;
                props.min = low;
                props.max = high;
                props.step = 1.0;
                props.decimals = 0;
                props.layout = sized(48.0f);
                const auto r = toolui::number_field(ui, key, props);
                mark(nodes_, ui, "anim:onion:" + std::string(key), r.node);
                if (r.changed) {
                    value = static_cast<int>(std::clamp(r.value, static_cast<double>(low), static_cast<double>(high)));
                    ed_.wake_in(0.0, "anim onion");
                }
            };
            count("before", "editor.anim.onionBefore"_k, u.onionBefore, 0, 6);
            count("after", "editor.anim.onionAfter"_k, u.onionAfter, 0, 6);
            count("frames", "editor.anim.onionFrames"_k, u.onionFrames, 1, 30);
        }
        if (toggle("curves", "anim:curves", "editor.anim.curves"_k, "editor.anim.curvesTip"_k, u.curves))
            curveFit_ = true;
    }
    ui.close();

    ui.row("file", wrap_row());
    {
        toolui::LabelProps file;
        file.text = literal_text(path_);
        file.dim = true;
        file.selectable = true;
        file.layout.shrink = 1.0f;
        toolui::label(ui, "path", file);
        toolui::NumberFieldProps duration;
        duration.name = "editor.anim.duration"_k;
        duration.tooltip = "editor.anim.durationTip"_k;
        duration.value = clip_->duration;
        duration.min = 0.1;
        duration.max = 600.0;
        duration.step = 0.05;
        duration.decimals = 2;
        duration.unit = "s";
        duration.reportsEdits = false;
        duration.layout = sized(80.0f);
        const auto d = toolui::number_field(ui, "duration", duration);
        mark(nodes_, ui, "anim:duration", d.node);
        if (d.committed && std::fabs(d.value - static_cast<double>(clip_->duration)) > 1e-6)
            edit("duration", {{"anim.set_clip", Json::object({{"path", path_}, {"duration", d.value}})}});
        toolui::ButtonProps loops;
        loops.name = "editor.anim.clipLoops"_k;
        loops.tooltip = "editor.anim.clipLoopsTip"_k;
        loops.style = toolui::ButtonStyle::Toggle;
        loops.on = clip_->loop;
        if (button("cliploop", "anim:cliploop", loops))
            edit("cliploop", {{"anim.set_clip", Json::object({{"path", path_}, {"loop", !clip_->loop}})}});
        toolui::ButtonProps add;
        add.name = "editor.anim.addEvent"_k;
        add.tooltip = "editor.anim.addEventTip"_k;
        eventAnchor_ = ui.child_id("addEvent");
        if (button("addEvent", "anim:addevent", add)) open_event(-1, u.playhead);
        toolui::ButtonProps fit;
        fit.name = "editor.anim.fit"_k;
        fit.tooltip = "editor.anim.fitTip"_k;
        if (button("fit", "anim:fit", fit)) {
            sheet_.fit();
            curveFit_ = true;
            ui.invalidate();
        }
        if (u.recording) {
            toolui::LabelProps written;
            written.text = {"editor.anim.written"_k, Json::object({{"count", u.recordedKeys}})};
            toolui::label(ui, "written", written);
        }
    }
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------- sheet --
void AnimClipsPanel::build_rows() {
    AnimUi& u = ed_.anim_;
    SheetData& d = sheet_.data;
    d.rows.clear();
    d.lanes.clear();
    d.ruler = "anim:ruler";
    d.playhead = "anim:playhead";
    cache_.clear();
    groups_ = group_tracks(*clip_);
    const ClipAsset& clip = *clip_;
    d.duration = clip.duration;
    d.fps = u.fps;
    for (std::size_t g = 0; g < groups_.size(); ++g) {
        const TrackGroup& group = groups_[g];
        SheetRow head;
        head.name = "anim:group:" + std::to_string(g);
        head.label = group.title;
        head.header = true;
        head.open = u.collapsed.count(group.part) == 0;
        head.group = static_cast<int>(g);
        const bool open = head.open;
        d.rows.push_back(std::move(head));
        if (!open) continue;
        for (int ti : group.tracks) {
            const ClipTrack& tr = clip.tracks[static_cast<std::size_t>(ti)];
            SheetRow row;
            row.name = "anim:track:" + std::to_string(ti);
            row.keyName = "anim:key:" + std::to_string(ti);
            row.label = track_title(tr);
            row.indent = 1;
            row.picked = u.curves && u.curveTracks.count(ti) > 0;
            row.group = static_cast<int>(g);
            row.track = ti;
            d.rows.push_back(std::move(row));
        }
    }
    SheetLane lane;
    lane.name = "anim:lane";
    lane.label = "Events";
    for (std::size_t i = 0; i < clip.events.size(); ++i)
        lane.items.push_back({clip.events[i].t, "anim:event:" + std::to_string(i), event_label(clip.events[i])});
    lane.selected = u.selectedEvent;
    d.lanes.push_back(std::move(lane));
    cache_.resize(d.rows.size());
    built_ = clip_;
    builtCollapsed_ = u.collapsed;
    ++builds_;
    sheet_.changed();
}

const SheetKeys& AnimClipsPanel::keys(std::size_t row) {
    if (cache_[row]) return *cache_[row];
    SheetKeys out;
    const SheetRow& r = sheet_.data.rows[row];
    if (r.track >= 0) {
        const ClipTrack& tr = built_->tracks[static_cast<std::size_t>(r.track)];
        out.t.reserve(tr.keys.size());
        out.shape.reserve(tr.keys.size());
        for (const ClipKey& k : tr.keys) {
            out.t.push_back(k.t);
            out.shape.push_back(tr.stepped || k.interp == ClipInterp::Step ? SheetShape::Square
                                : k.interp == ClipInterp::Bezier           ? SheetShape::Circle
                                : k.interp == ClipInterp::Ease             ? SheetShape::Hexagon
                                                                           : SheetShape::Diamond);
        }
    } else {
        for (int ti : groups_[static_cast<std::size_t>(r.group)].tracks)
            for (const ClipKey& k : built_->tracks[static_cast<std::size_t>(ti)].keys) out.t.push_back(k.t);
        std::sort(out.t.begin(), out.t.end());
        out.t.erase(std::unique(out.t.begin(), out.t.end(), [](double a, double b) { return std::fabs(a - b) < 5e-5; }),
                    out.t.end());
    }
    cache_[row] = std::move(out);
    return *cache_[row];
}

// The keys a mark of the sheet stands for: a header's is every track's key at that time.
std::vector<KeyId> AnimClipsPanel::ids_at(std::size_t row, std::size_t key) const {
    std::vector<KeyId> ids;
    if (!built_ || row >= cache_.size() || !cache_[row] || key >= cache_[row]->t.size()) return ids;
    const SheetRow& r = sheet_.data.rows[row];
    const double t = cache_[row]->t[key];
    const std::vector<int> single = {r.track};
    for (int ti : r.track >= 0 ? single : groups_[static_cast<std::size_t>(r.group)].tracks)
        if (const ClipKey* k = find_key_at(built_->tracks[static_cast<std::size_t>(ti)], t))
            ids.push_back(make_key_id(ti, k->t));
    return ids;
}

bool AnimClipsPanel::selected(std::size_t row, std::size_t first, std::size_t last) const {
    const KeySet& picked = ed_.anim_.selection;
    if (picked.empty() || row >= cache_.size() || !cache_[row] || first >= last) return false;
    const SheetRow& r = sheet_.data.rows[row];
    const std::vector<double>& t = cache_[row]->t;
    const auto any = [&](int track) {
        const KeyId low = make_key_id(track, t[first]), high = make_key_id(track, t[last - 1]);
        const auto it = picked.lower_bound(low);
        return it != picked.end() && !(high < *it);
    };
    if (r.track >= 0) return any(r.track);
    if (last - first == 1) {
        const std::vector<KeyId> ids = ids_at(row, first);
        return !ids.empty() &&
               std::all_of(ids.begin(), ids.end(), [&](const KeyId& id) { return picked.count(id) > 0; });
    }
    for (int ti : groups_[static_cast<std::size_t>(r.group)].tracks)
        if (any(ti)) return true;
    return false;
}

double AnimClipsPanel::snapped(double t) const {
    const AnimUi& u = ed_.anim_;
    return std::max(0.0, u.snap ? snap_to_frames(t, u.fps) : t);
}

void AnimClipsPanel::scrub(double t) {
    ed_.anim_.playing = false;
    ed_.anim_set_playhead(t);
}

bool AnimClipsPanel::pick_key(std::size_t row, std::size_t key, bool shift) {
    AnimUi& u = ed_.anim_;
    const std::vector<KeyId> ids = ids_at(row, key);
    if (ids.empty()) return false;
    pressT_ = cache_[row]->t[key];
    const bool all = std::all_of(ids.begin(), ids.end(), [&](const KeyId& id) { return u.selection.count(id) > 0; });
    u.selectedEvent = -1;
    pressBase_.clear();
    if (shift) {
        for (const KeyId& id : ids) {
            if (all)
                u.selection.erase(id);
            else
                u.selection.insert(id);
        }
    } else if (all) {
        pressBase_.insert(ids.begin(), ids.end());  // let go without a drag: only this key stays
    } else {
        u.selection.clear();
        u.selection.insert(ids.begin(), ids.end());
    }
    sheet_.changed();
    return !u.selection.empty() && !(shift && all);
}

void AnimClipsPanel::narrow_key(std::size_t, std::size_t) {
    if (pressBase_.empty()) return;
    ed_.anim_.selection = pressBase_;
    sheet_.changed();
}

SheetMove AnimClipsPanel::move(double dt, bool scale) {
    const AnimUi& u = ed_.anim_;
    SheetMove m;
    if (u.selection.empty()) return m;
    if (scale) {
        const double first = earliest_time(u.selection), den = pressT_ - first;
        m.anchor = first;
        if (den > 0.02) m.scale = snapped_scale(u.selection, (pressT_ + dt - first) / den, u.snap ? u.fps : 0);
    } else {
        m.dt = snapped_move_offset(u.selection, dt, u.snap ? u.fps : 0);
    }
    return m;
}

void AnimClipsPanel::commit_move(const SheetMove& m) {
    AnimUi& u = ed_.anim_;
    if (std::fabs(m.dt) <= kBoth && std::fabs(m.scale - 1.0) <= kBoth) return;
    const KeySet after = moved_keys(u.selection, m.dt, m.scale);
    if (edit("drag", {move_keys_call(path_, u.selection, m.dt, m.scale)})) u.selection = after;
    sheet_.changed();
}

void AnimClipsPanel::box(std::size_t firstRow, std::size_t lastRow, double t0, double t1, bool add) {
    AnimUi& u = ed_.anim_;
    if (!add) u.selection.clear();
    for (std::size_t row = firstRow; row <= lastRow && row < sheet_.data.rows.size(); ++row) {
        const std::vector<double>& t = keys(row).t;
        const auto first = static_cast<std::size_t>(std::lower_bound(t.begin(), t.end(), t0) - t.begin());
        for (std::size_t k = first; k < t.size() && t[k] <= t1; ++k)
            for (const KeyId& id : ids_at(row, k)) u.selection.insert(id);
    }
    u.selectedEvent = -1;
    sheet_.changed();
}

void AnimClipsPanel::click_empty(int, double, bool shift) {
    AnimUi& u = ed_.anim_;
    if (!shift) u.selection.clear();
    u.selectedEvent = -1;
    sheet_.changed();
}

void AnimClipsPanel::click_row(std::size_t row, bool shift, bool) {
    AnimUi& u = ed_.anim_;
    if (!built_ || row >= sheet_.data.rows.size()) return;
    const SheetRow& r = sheet_.data.rows[row];
    if (r.header) {
        const std::string& part = groups_[static_cast<std::size_t>(r.group)].part;
        if (!u.collapsed.erase(part)) u.collapsed.insert(part);
    } else if (u.curves) {
        if (!u.curveTracks.erase(r.track)) u.curveTracks.insert(r.track);
        curveFit_ = true;
    } else {
        if (!shift) u.selection.clear();
        for (const ClipKey& k : built_->tracks[static_cast<std::size_t>(r.track)].keys)
            u.selection.insert(make_key_id(r.track, k.t));
        u.selectedEvent = -1;
    }
    sheet_.changed();
}

void AnimClipsPanel::pick_lane(std::size_t, int item) {
    AnimUi& u = ed_.anim_;
    u.selectedEvent = item;
    if (item >= 0) u.selection.clear();
    sheet_.changed();
}

void AnimClipsPanel::move_lane(std::size_t, std::size_t item, double t) {
    AnimUi& u = ed_.anim_;
    if (!built_ || item >= built_->events.size()) return;
    if (std::fabs(t - static_cast<double>(built_->events[item].t)) <= 1e-6) return;
    const std::string name = built_->events[item].name;
    if (!edit("drag",
              {{"anim.move_event",
                Json::object({{"path", path_}, {"event", static_cast<int>(item)}, {"to", clip_round_time(t)}})}}))
        return;
    u.selectedEvent = -1;
    if (auto again = load_anim_clip(path_); again.ok())
        for (std::size_t i = 0; i < (*again)->events.size(); ++i)
            if ((*again)->events[i].name == name && std::fabs((*again)->events[i].t - t) < 1e-3)
                u.selectedEvent = static_cast<int>(i);
    sheet_.changed();
}

void AnimClipsPanel::double_lane(std::size_t, int item, double) {
    if (item >= 0) open_event(item, 0.0);
}

bool AnimClipsPanel::sheet_key(const toolui::FieldInput& input) {
    AnimUi& u = ed_.anim_;
    if (!clip_) return false;
    const bool command = (input.modifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0;
    const auto step = [&](int frames) {
        u.playing = false;
        ed_.anim_set_playhead(std::round(u.playhead * u.fps) / u.fps + static_cast<double>(frames) / u.fps);
    };
    switch (input.key) {
        case toolui::UiKey::Space: toggle_play(); return true;
        case toolui::UiKey::Home: ed_.anim_set_playhead(0); return true;
        case toolui::UiKey::Left: step(-1); return true;
        case toolui::UiKey::Right: step(1); return true;
        case toolui::UiKey::Delete:
        case toolui::UiKey::Backspace: delete_selection(); return true;
        case toolui::UiKey::C:
            if (command) copy();
            return command;
        case toolui::UiKey::V:
            if (command) paste();
            return command;
        default: return false;
    }
}

// What the sheet, a menu, a command or the autotest changed in the selection.
void AnimClipsPanel::notice_selection() {
    const AnimUi& u = ed_.anim_;
    const bool other = seenSelection_ != u.selection;
    if (!other && seenEvent_ == u.selectedEvent) return;
    if (other) {
        seenSelection_ = u.selection;
        curvePicks_.clear();
        curvesStale_ = true;
    }
    seenEvent_ = u.selectedEvent;
    sheet_.data.lanes[0].selected = u.selectedEvent;
    sheet_.changed();
}

void AnimClipsPanel::declare_sheet(toolui::Ui& ui) {
    AnimUi& u = ed_.anim_;
    if (built_ != clip_ || builtCollapsed_ != u.collapsed || sheet_.data.fps != u.fps) {
        build_rows();
    } else {
        bool other = false;
        for (SheetRow& row : sheet_.data.rows) {
            const bool picked = u.curves && row.track >= 0 && u.curveTracks.count(row.track) > 0;
            other = other || picked != row.picked;
            row.picked = picked;
        }
        if (other) sheet_.changed();
    }
    notice_selection();
    SheetProps props;
    props.name = "editor.anim.sheet"_k;
    props.tooltip = "editor.anim.sheetTip"_k;
    props.playhead = u.playhead;
    props.layout.grow = 1.0f;
    props.layout.shrink = 0.0f;
    props.layout.minHeight = u.curves ? 120.0f : 160.0f;
    if (u.curves) props.layout.maxHeight = 180.0f;
    if (u.fitNext) {
        sheet_.fit();
        curveFit_ = true;
        u.fitNext = false;
    }
    const auto r = sheet_.declare(ui, "sheet", props);
    sheetShown_ = true;
    nodes_.emplace_back("anim:sheet", sheet_.node_id());
    if (wantsFocus_) {
        ui.set_focus(sheet_.node_id());
        wantsFocus_ = false;
    }
    if (!r.context) return;
    const SheetHit hit = sheet_.hit(r.context->at);
    if (hit.kind == SheetHit::Kind::Lane || hit.kind == SheetHit::Kind::LaneItem) {
        u.selectedEvent = hit.item;
        open_event(hit.item, snapped(hit.t));
    } else if (hit.kind == SheetHit::Kind::Key) {
        const auto row = static_cast<std::size_t>(hit.row);
        const std::vector<KeyId> ids = ids_at(row, static_cast<std::size_t>(hit.key));
        if (!std::all_of(ids.begin(), ids.end(), [&](const KeyId& id) { return u.selection.count(id) > 0; })) {
            u.selection.clear();
            u.selection.insert(ids.begin(), ids.end());
            sheet_.changed();
        }
        if (const auto at = ui.pointer()) menuAt_ = Rect{at->x, at->y, 1.0f, 1.0f};
        menuKeyboard_ = false;
        menu_ = {menus::Item{}};  // filled by declare_menu
    }
    ui.invalidate();
}

// ------------------------------------------------------------------------------------------------------------ curves --
void AnimClipsPanel::declare_curves(toolui::Ui& ui) {
    AnimUi& u = ed_.anim_;
    notice_selection();
    const std::shared_ptr<const ClipAsset> held = clip_;  // an edit below may put another one in its place
    const ClipAsset& clip = *held;
    const auto usable = [&](int t) {
        return t >= 0 && static_cast<std::size_t>(t) < clip.tracks.size() &&
               !clip.tracks[static_cast<std::size_t>(t)].stepped;
    };
    // Which curves: the rows picked, else the tracks of the selected keys, else every one.
    std::vector<int> drawn;
    for (int t : u.curveTracks)
        if (usable(t)) drawn.push_back(t);
    if (drawn.empty()) {
        int last = -1;
        for (const KeyId& id : u.selection)
            if (id.track != last) {
                last = id.track;
                if (usable(last)) drawn.push_back(last);
            }
    }
    if (drawn.empty())
        for (std::size_t t = 0; t < clip.tracks.size() && drawn.size() < toolui::kMaxCurves; ++t)
            if (usable(static_cast<int>(t))) drawn.push_back(static_cast<int>(t));
    Curves& model = *curves_;
    const bool rebuilt = model.clip != clip_ || model.tracks != drawn;
    if (rebuilt) model.build(clip_, std::move(drawn));
    // The toolkit's selection and the panel's are the same keys under other names, written again only after a change.
    if (!model.live && (rebuilt || curvesStale_)) {
        std::vector<std::string> names;
        if (!u.selection.empty()) {
            for (const Curves::Line& line : model.lines) {
                const ClipTrack& tr = clip.tracks[static_cast<std::size_t>(line.track)];
                const std::string curve = Curves::line_key(line);
                for (std::size_t i = 0; i < tr.keys.size(); ++i) {
                    const KeyId id = make_key_id(line.track, tr.keys[i].t);
                    if (curvePicks_.empty() ? u.selection.count(id) > 0
                                            : curvePicks_.count({line.track, line.channel, id}) > 0)
                        names.push_back(toolui::curve_key_name(curve, static_cast<std::uint32_t>(i + 1)));
                }
            }
        }
        const auto& keys = curveSelection_.keys;
        if (names.size() != keys.size() ||
            !std::all_of(names.begin(), names.end(), [&](const std::string& name) { return keys.contains(name); })) {
            curveSelection_.clear();
            for (std::string& name : names) curveSelection_.keys.insert(std::move(name));
            ++curveSelectionRevision_;
        }
        curvesStale_ = false;
    }
    toolui::CurveEditorProps props;
    props.name = "editor.anim.curveEditor"_k;
    props.model = &model;
    props.view = &curveView_;
    props.selection = &curveSelection_;
    props.selectionRevision = curveSelectionRevision_;
    props.fps = u.snap ? u.fps : 0;
    props.playhead = u.playhead;
    props.layout.grow = 2.0f;
    props.layout.shrink = 0.0f;
    props.layout.minHeight = 200.0f;
    if (curveFit_) {
        curveView_ = {};
        curveFit_ = false;
    }
    const auto r = toolui::curve_editor(ui, "curves", props);
    mark(nodes_, ui, "anim:curvearea", r.node);

    // The keys the toolkit's selection names, back as the panel's.
    if (r.changed) {
        curvePicks_.clear();
        u.selection.clear();
        for (const Curves::Line& line : model.lines) {
            if (curveSelection_.keys.empty()) break;
            const ClipTrack& tr = clip.tracks[static_cast<std::size_t>(line.track)];
            const std::string curve = Curves::line_key(line);
            for (std::size_t i = 0; i < tr.keys.size(); ++i) {
                if (!curveSelection_.keys.contains(toolui::curve_key_name(curve, static_cast<std::uint32_t>(i + 1))))
                    continue;
                const KeyId id = make_key_id(line.track, tr.keys[i].t);
                u.selection.insert(id);
                curvePicks_.insert({line.track, line.channel, id});
            }
        }
        u.selectedEvent = -1;
        // Seen: the names the toolkit holds are the ones just read.
        seenSelection_ = u.selection;
        seenEvent_ = -1;
        sheet_.data.lanes[0].selected = -1;
        sheet_.changed();
        ui.invalidate();
    }
    if (r.edit) {
        for (const toolui::CurveKeyState& state : r.edit->keys) {
            if (state.curve >= model.lines.size()) continue;
            Curves::Line& line = model.lines[state.curve];
            if (state.key.id == 0 || state.key.id > line.keys.size()) continue;
            line.keys[state.key.id - 1] = state.key;  // ids count the keys from 1
            line.revision = ++model.stamp;
            model.live = true;
        }
        if (r.edit->cancelled) {
            model.build(clip_, std::vector<int>(model.tracks));
        } else if (r.edit->ended && model.live) {
            // ONE step for the gesture, whatever it did to however many channels.
            std::vector<CurveKeyEdit> edits;
            for (const Curves::Line& line : model.lines)
                for (std::size_t i = 0; i < line.keys.size() && i < line.was.size(); ++i) {
                    const toolui::CurveKeyPoint &p = line.keys[i], &was = line.was[i];
                    CurveKeyEdit e;
                    e.moved = p.t != was.t;
                    e.valued = p.value != was.value;
                    e.sloped = p.in != was.in || p.out != was.out;
                    if (!e.moved && !e.valued && !e.sloped) continue;
                    e.track = line.track;
                    e.key = i;
                    e.channel = line.channel;
                    e.t = p.t;
                    e.value = static_cast<float>(p.value);
                    e.in = static_cast<float>(p.in);
                    e.out = static_cast<float>(p.out);
                    edits.push_back(e);
                }
            const CurveEditCalls done = curve_edit_calls(path_, clip, edits, u.snap ? u.fps : 0);
            if (!done.error.empty()) {
                u.error = done.error;
            } else if (!done.calls.empty() && edit("drag", done.calls)) {
                const auto now = [&](const KeyId& id) {
                    const auto at = done.renamed.find(id);
                    return at == done.renamed.end() ? id : at->second;
                };
                KeySet selection;
                for (const KeyId& id : u.selection) selection.insert(now(id));
                std::set<std::tuple<int, int, KeyId>> picks;
                for (const auto& [track, channel, id] : curvePicks_) picks.insert({track, channel, now(id)});
                u.selection = std::move(selection);
                curvePicks_ = std::move(picks);
                seenSelection_ = u.selection;
            }
            curvesStale_ = true;
            model.build(clip_, std::vector<int>(model.tracks));
            sheet_.changed();
        }
        ui.invalidate();
    }
    if (r.add && r.add->curve < model.lines.size()) {
        const int track = model.lines[r.add->curve].track, channel = model.lines[r.add->curve].channel;
        const toolui::CurveKeyPoint& k = r.add->key;
        const double t = clip_round_time(std::max(0.0, k.t));
        if (edit("insert",
                 {insert_key_call(path_, clip.tracks[static_cast<std::size_t>(track)], t, channel,
                                  static_cast<float>(k.value), static_cast<float>(k.in), static_cast<float>(k.out))})) {
            const KeyId id = make_key_id(track, t);
            u.selection = {id};
            u.selectedEvent = -1;
            curvePicks_ = {{track, channel, id}};
            seenSelection_ = u.selection;
            curvesStale_ = true;
        }
        sheet_.changed();
        ui.invalidate();
    }
    // The panel's keys the curves have no use for. Home is theirs: it fits the view.
    for (const toolui::FieldInput& in : ui.response(std::string(ui.node(r.node).id) + "/view").input) {
        if (in.kind != toolui::FieldInput::Kind::Key) continue;
        const bool command = (in.modifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0;
        const bool mine =
            in.key == toolui::UiKey::Space || (command && (in.key == toolui::UiKey::C || in.key == toolui::UiKey::V));
        if (mine && sheet_key(in)) ui.invalidate();
    }
    if (!r.remove.empty()) delete_selection();
    if (r.context) {
        if (const auto at = ui.pointer()) menuAt_ = Rect{at->x, at->y, 1.0f, 1.0f};
        menuKeyboard_ = false;
        menu_ = {menus::Item{}};
        ui.invalidate();
    }
}

// ----------------------------------------------------------------------------------------------------------- actions --
bool AnimClipsPanel::edit(const std::string& what, const std::vector<ModelCall>& calls) {
    return ed_.anim_edit("anim:" + what + ":" + std::to_string(ed_.uiFrame_), calls);
}

void AnimClipsPanel::toggle_play() {
    AnimUi& u = ed_.anim_;
    if (!clip_) return;
    if (!u.playing && u.playhead >= static_cast<double>(clip_->duration) - 1e-6) ed_.anim_set_playhead(0);
    u.playing = !u.playing;
    ed_.wake_in(0.0, "anim playback");
}

void AnimClipsPanel::copy() {
    AnimUi& u = ed_.anim_;
    if (clip_ && !u.selection.empty()) u.clipboard = copy_keys(*clip_, u.selection);
}

void AnimClipsPanel::paste() {
    AnimUi& u = ed_.anim_;
    if (!clip_ || u.clipboard.empty()) return;
    const double at = u.snap ? snap_to_frames(u.playhead, u.fps) : u.playhead;
    const KeySet pasted = pasted_selection(*clip_, u.clipboard, at);
    if (edit("paste", paste_keys_calls(path_, u.clipboard, at))) u.selection = pasted;
    sheet_.changed();
}

void AnimClipsPanel::delete_selection() {
    AnimUi& u = ed_.anim_;
    if (!clip_) return;
    if (!u.selection.empty()) {
        if (edit("delete", delete_keys_calls(path_, *clip_, u.selection))) u.selection.clear();
    } else if (u.selectedEvent >= 0 && static_cast<std::size_t>(u.selectedEvent) < clip_->events.size()) {
        if (edit("event:delete", {{"anim.remove_event", Json::object({{"path", path_}, {"event", u.selectedEvent}})}}))
            u.selectedEvent = -1;
    }
    sheet_.changed();
}

void AnimClipsPanel::set_interp(const std::string& name) {
    AnimUi& u = ed_.anim_;
    if (!u.selection.empty()) edit("interp", {set_interp_call(path_, u.selection, name)});
    sheet_.changed();
}

void AnimClipsPanel::declare_menu(toolui::Ui& ui) {
    if (menu_.empty()) return;
    AnimUi& u = ed_.anim_;
    const bool any = !u.selection.empty();
    const auto text = [&](toolui::Text t) { return ui.strings().resolve(t); };
    const auto item = [&](const std::string& at, const toolui::Text& label, std::function<void()> run, bool enabled) {
        menus::Item i = menus::action(text(label), std::move(run), enabled);
        i.key = i.atName = at;
        return i;
    };
    std::vector<menus::Item> items;
    items.push_back(item("anim:menu:count",
                         {"editor.anim.keys"_k, Json::object({{"count", static_cast<int>(u.selection.size())}})}, {},
                         false));
    items.push_back(menus::separator());
    items.push_back(item("anim:menu:linear", "editor.anim.linear"_k, [this] { set_interp("linear"); }, any));
    items.push_back(item("anim:menu:step", "editor.anim.step"_k, [this] { set_interp("step"); }, any));
    items.push_back(item("anim:menu:bezier", "editor.anim.bezier"_k, [this] { set_interp("bezier"); }, any));
    std::vector<menus::Item> eases;
    for (const std::string& n : clip_ease_names()) {
        if (n == "linear") continue;
        eases.push_back(item("anim:menu:ease:" + n, literal_text(n), [this, n] { set_interp(n); }, true));
    }
    menus::Item easing = menus::submenu(text("editor.anim.easing"_k), std::move(eases), any);
    easing.key = easing.atName = "anim:menu:easing";
    items.push_back(std::move(easing));
    items.push_back(menus::separator());
    items.push_back(item("anim:menu:copy", "editor.anim.copy"_k, [this] { copy(); }, any));
    items.back().shortcut = "Ctrl+C";
    items.push_back(item("anim:menu:paste", "editor.anim.paste"_k, [this] { paste(); }, !u.clipboard.empty()));
    items.back().shortcut = "Ctrl+V";
    items.push_back(item("anim:menu:delete", "editor.anim.delete"_k, [this] { delete_selection(); }, any));
    items.back().shortcut = "Del";
    menu_ = std::move(items);
    toolui::PopupMenuProps popup;
    popup.name = "editor.anim.keyMenu"_k;
    popup.items = menu_;
    popup.where.rect = menuAt_;
    popup.keyboard = menuKeyboard_;
    if (toolui::popup_menu(ui, "keyMenu", popup).closed) {
        menu_.clear();
        ui.invalidate();
    }
}

// ------------------------------------------------------------------------------------------------------------ popups --
void AnimClipsPanel::declare_new_clip(toolui::Ui& ui) {
    if (!newOpen_) return;
    AnimUi& u = ed_.anim_;
    toolui::PopoverProps popover;
    popover.name = "editor.anim.newClip"_k;
    popover.anchor = newAnchor_;
    popover.layout.width = 240.0f;
    popover.layout.gap = toolui::Space::X6;
    const auto state = toolui::popover(ui, "newClip", popover, [&] {
        toolui::TextFieldProps name;
        name.name = "editor.anim.name"_k;
        name.value = u.newClipName;
        const auto n = toolui::text_field(ui, "name", name);
        mark(nodes_, ui, "anim:newclip:name", n.node);
        if (newFocus_ && n.node != toolui::kNoNode) {
            ui.set_focus(ui.node(n.node).id);
            newFocus_ = false;
        }
        u.newClipName = n.value;
        toolui::NumberFieldProps seconds;
        seconds.name = "editor.anim.seconds"_k;
        seconds.value = u.newClipDuration;
        seconds.min = 0.1;
        seconds.max = 600.0;
        seconds.step = 0.05;
        seconds.decimals = 2;
        seconds.unit = "s";
        const auto s = toolui::number_field(ui, "seconds", seconds);
        mark(nodes_, ui, "anim:newclip:seconds", s.node);
        u.newClipDuration = static_cast<float>(s.value);
        toolui::CheckboxProps loops;
        loops.name = "editor.anim.loops"_k;
        loops.value = u.newClipLoop ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto l = toolui::checkbox(ui, "loops", loops);
        if (l.changed) u.newClipLoop = l.checked;
        toolui::ButtonProps create;
        create.name = "editor.anim.create"_k;
        const auto c = toolui::button(ui, "create", create);
        mark(nodes_, ui, "anim:newclip:create", c.node);
        if (c.clicked || n.submitted) {
            std::string err;
            if (ed_.anim_new_clip(u.newClipName, static_cast<double>(std::max(0.1f, u.newClipDuration)), u.newClipLoop,
                                  &err))
                newOpen_ = false;
            ui.invalidate();
        }
        if (!u.error.empty()) {
            toolui::LabelProps error;
            error.text = literal_text(u.error);
            error.wrap = true;
            toolui::label(ui, "error", error);
        }
    });
    if (state.closed) {
        newOpen_ = false;
        ui.invalidate();
    }
}

void AnimClipsPanel::open_event(int event, double at) {
    AnimUi& u = ed_.anim_;
    u.eventEditing = -1;
    u.eventName = "event";
    u.eventFeel.clear();
    u.eventAt = at;
    u.eventError.clear();
    if (clip_ && event >= 0 && static_cast<std::size_t>(event) < clip_->events.size()) {
        const ClipEvent& e = clip_->events[static_cast<std::size_t>(event)];
        u.eventEditing = event;
        u.eventName = e.name;
        u.eventFeel = e.feel.empty() ? std::string() : Json(e.feel).dump(2);
    }
    eventOpen_ = eventFocus_ = true;
    sheet_.changed();
}

void AnimClipsPanel::apply_event() {
    AnimUi& u = ed_.anim_;
    // The popup's problems are its own: the panel's `error` keeps what it said.
    const auto popup_edit = [&](const std::string& what, const ModelCall& call) {
        const std::string panelError = u.error;
        u.eventError.clear();
        const bool done =
            ed_.anim_edit("anim:event:" + what + ":" + std::to_string(ed_.uiFrame_), {call}, &u.eventError);
        if (!done) u.error = panelError;
        if (done) eventOpen_ = false;
    };
    if (path_.empty()) return;
    const auto feel = feel_value(u.eventFeel);
    if (!feel.ok()) {
        u.eventError = "Game feel actions: " + feel.error().message + " " + feel.error().hint;
    } else if (u.eventName.empty() && feel.value().is_null()) {
        u.eventError = "An event needs a name or game feel actions.";
    } else if (u.eventEditing < 0) {
        Json args = Json::object({{"path", path_}, {"t", clip_round_time(u.eventAt)}, {"extendDuration", true}});
        if (!u.eventName.empty()) args["name"] = u.eventName;
        if (!feel.value().is_null()) args["feel"] = feel.value();
        popup_edit("add", {"anim.add_event", args});
    } else {
        Json args = Json::object({{"path", path_},
                                  {"event", u.eventEditing},
                                  {"name", u.eventName.empty() ? Json() : Json(u.eventName)},
                                  {"feel", feel.value()}});
        popup_edit("rename", {"anim.set_event", args});
    }
}

void AnimClipsPanel::declare_event(toolui::Ui& ui) {
    if (!eventOpen_ || !clip_) return;
    AnimUi& u = ed_.anim_;
    toolui::PopoverProps popover;
    popover.name = "editor.anim.event"_k;
    popover.anchor = eventAnchor_;
    popover.layout.width = 320.0f;
    popover.layout.gap = toolui::Space::X6;
    const auto state = toolui::popover(ui, "event", popover, [&] {
        toolui::TextFieldProps name;
        name.name = "editor.anim.name"_k;
        name.value = u.eventName;
        name.tooltip = "editor.anim.eventNameTip"_k;
        const auto n = toolui::text_field(ui, "name", name);
        mark(nodes_, ui, "anim:event:name", n.node);
        if (eventFocus_ && n.node != toolui::kNoNode) {
            ui.set_focus(ui.node(n.node).id);
            eventFocus_ = false;
        }
        u.eventName = n.value;
        if (u.eventEditing < 0) {
            toolui::NumberFieldProps at;
            at.name = "editor.anim.at"_k;
            at.value = u.eventAt;
            at.min = 0.0;
            at.max = 600.0;
            at.step = 0.01;
            at.decimals = 3;
            at.unit = "s";
            const auto t = toolui::number_field(ui, "at", at);
            mark(nodes_, ui, "anim:event:at", t.node);
            if (t.changed) u.eventAt = t.value;
        }
        toolui::TextAreaProps feel;
        feel.name = "editor.anim.feel"_k;
        feel.value = u.eventFeel;
        feel.placeholder = "editor.anim.feel"_k;
        feel.tooltip = "editor.anim.feelTip"_k;
        feel.rows = 5;
        const auto f = toolui::text_area(ui, "feel", feel);
        mark(nodes_, ui, "anim:event:feel", f.node);
        u.eventFeel = f.value;
        ui.row("presets", wrap_row());
        for (const FeelPreset& preset : kFeelPresets) {
            toolui::ButtonProps add;
            add.name = literal_text(preset.action);
            add.tooltip = literal_text(preset.tip);
            const auto p = toolui::button(ui, preset.action, add);
            mark(nodes_, ui, std::string("anim:event:fx:") + preset.action, p.node);
            if (!p.clicked) continue;
            Json list = Json::array();
            if (auto cur = feel_value(u.eventFeel); cur.ok()) {
                if (cur.value().is_array())
                    list = cur.value();
                else if (cur.value().is_object())
                    list.push_back(cur.value());
            }
            if (auto one = parse_json(preset.json, "preset"); one.ok()) list.push_back(one.value());
            u.eventFeel = list.dump(2);
            ui.invalidate();
        }
        ui.close();
        ui.row("buttons", wrap_row());
        toolui::ButtonProps ok;
        ok.name = u.eventEditing < 0 ? "editor.anim.add"_k : "editor.anim.apply"_k;
        const auto a = toolui::button(ui, "ok", ok);
        mark(nodes_, ui, "anim:event:ok", a.node);
        if (a.clicked || n.submitted) {
            apply_event();
            ui.invalidate();
        }
        if (u.eventEditing >= 0) {
            toolui::ButtonProps remove;
            remove.name = "editor.anim.delete"_k;
            const auto d = toolui::button(ui, "delete", remove);
            mark(nodes_, ui, "anim:event:delete", d.node);
            if (d.clicked) {
                if (edit("event:delete",
                         {{"anim.remove_event", Json::object({{"path", path_}, {"event", u.eventEditing}})}})) {
                    u.selectedEvent = -1;
                    eventOpen_ = false;
                }
                ui.invalidate();
            }
        }
        ui.close();
        if (!u.eventError.empty()) {
            toolui::LabelProps error;
            error.text = literal_text(u.eventError);
            error.wrap = true;
            toolui::label(ui, "error", error);
        }
    });
    if (state.closed) {
        eventOpen_ = false;
        ui.invalidate();
    }
}

// ---------------------------------------------------------------------------------------------------------- playback --
void AnimClipsPanel::update(double now) {
    AnimUi& u = ed_.anim_;
    if (ed_.play_ != PlayState::Edit || ed_.anim_owner().is_null()) return;
    const std::string path = ed_.anim_clip_path();
    if (path.empty()) return;
    auto loaded = load_anim_clip(path);
    if (!loaded.ok()) return;
    const ClipAsset& clip = **loaded;
    if (!u.playing) playedAt_ = -1.0;
    if (u.playing) {
        ed_.keep_previewing();
        const double step = playedAt_ < 0.0 ? 0.0 : std::clamp(now - playedAt_, 0.0, 0.1);
        playedAt_ = now;
        double t = u.playhead + step * static_cast<double>(u.speed);
        if (t >= static_cast<double>(clip.duration)) {
            if (u.loopPreview && clip.duration > 0) {
                t = std::fmod(t, static_cast<double>(clip.duration));
            } else {
                t = clip.duration;
                u.playing = false;
            }
        }
        u.playhead = clip_round_time(t);
        u.dirtyPose = true;
        ed_.wake_in(0.0, "anim playback");
    }
    if (u.dirtyPose || !u.posed || u.posedGeneration != ed_.world().scene_generation())
        if (u.posed || u.error.empty()) ed_.anim_pose();
}

}  // namespace fa::editor
