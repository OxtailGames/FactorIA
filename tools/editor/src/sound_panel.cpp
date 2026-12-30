#include "sound_panel.h"

#include "editor_strings.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <format>
#include <string>

#include "fa/audio/audio_doc.h"
#include "fa/audio/sfx.h"
#include "fa/platform/app.h"
#include "fa/tooling/audio_view.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

// Heights of the two pictures and of the ruler, logical units; how near a loop marker a press takes it.
constexpr float kWaveHeight = 150.0f;
constexpr float kSpectrogramHeight = 110.0f;
constexpr float kRuler = 14.0f;
constexpr double kGrab = 6.0;
constexpr double kShortestView = 0.002;  // seconds
constexpr int kMaxWindowColumns = 1100;
constexpr int kMaxVariantRows = 32;

std::string seconds_text(double s) {
    if (s < 1.0) return std::format("{:.0f} ms", s * 1000.0);
    if (s < 60.0) return std::format("{:.2f} s", s);
    return std::format("{}:{:04.1f}", static_cast<int>(s / 60.0), std::fmod(s, 60.0));
}

std::string one_decimal(double v) { return std::format("{:.1f}", v); }

std::string node_key(const std::string& pointer) {
    std::string key = pointer;
    for (char& c : key)
        if (c == '/') c = '.';
    return key.empty() ? std::string("root") : key;
}

// A row that goes to another line when the panel is narrow.
toolui::Layout wrapping_row() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.wrap = true;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

void note(toolui::Ui& ui, std::string_view key, const Text& text, bool bad = false, bool wrap = false) {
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

double number_or(const Json& value, const std::optional<Json>& def, double otherwise) {
    if (value.is_number()) return value.get<double>();
    if (def && def->is_number()) return def->get<double>();
    return otherwise;
}

Text range_text(const toolui::Strings& words, const Text& doc, std::optional<double> min, std::optional<double> max,
                const std::string& def) {
    const std::string about = words.resolve(doc);
    if (min && max && !def.empty())
        return Text("editor.sound.rangeDefaultTip"_k,
                    Json{{"doc", about}, {"min", *min}, {"max", *max}, {"value", def}});
    if (min && max) return Text("editor.sound.rangeTip"_k, Json{{"doc", about}, {"min", *min}, {"max", *max}});
    if (!def.empty()) return Text("editor.sound.defaultTip"_k, Json{{"doc", about}, {"value", def}});
    return doc;
}

bool wide_range(std::optional<double> min, std::optional<double> max) {
    return min && max && *min > 0.0 && *max / *min >= 100.0;
}

toolui::DropOption option(const std::string& key, const Text& name) {
    toolui::DropOption o;
    o.key = key;
    o.name = name;
    return o;
}

long long whole(double v) { return static_cast<long long>(std::llround(std::clamp(v, -9.0e15, 9.0e15))); }

// A number of a patch or of a chain step: a slider inside its range, a number field when the range is wide or open.
toolui::NumberFieldResult number_control(toolui::Ui& ui, const Text& name, double value, std::optional<double> min,
                                         std::optional<double> max, bool integer, const Text& tooltip, bool enabled,
                                         const Text& reason) {
    if (min && max && !wide_range(min, max)) {
        toolui::SliderProps props;
        props.name = name;
        props.value = value;
        props.min = *min;
        props.max = *max;
        props.step = integer ? 1.0 : 0.0;
        props.decimals = integer ? 0 : -1;
        props.tooltip = tooltip;
        props.enabled = enabled;
        props.reason = reason;
        props.layout.grow = 1.0f;
        return toolui::slider(ui, "value", props);
    }
    toolui::NumberFieldProps props;
    props.name = name;
    props.value = value;
    if (min) props.min = *min;
    if (max) props.max = *max;
    props.step = integer ? 1.0 : 0.0;
    props.decimals = integer ? 0 : -1;
    props.tooltip = tooltip;
    props.enabled = enabled;
    props.reason = reason;
    props.layout.grow = 1.0f;
    return toolui::number_field(ui, "value", props);
}

}  // namespace

SoundPanel::SoundPanel() { tool_.panel = this; }

SoundPanel::~SoundPanel() {
    if (pending_.valid()) pending_.wait();
}

void SoundPanel::opened(const std::string& openError) {
    openError_ = openError;
    hasSelection_ = false;
    sel0_ = sel1_ = cursor_ = 0.0;
    fit_ = true;
    openStep_ = -1;
    heard_ = 0;
    drag_ = Drag::None;
    fields_.clear();
    fieldsRevision_ = ~std::uint64_t{0};
    current_.reset();
    ghost_.reset();
}

void SoundPanel::stop(const SoundHost& host) {
    if (host.player) host.player->stop();
    heard_ = 0;
}

void SoundPanel::drop_picture(const std::function<void(std::uint32_t)>& drop) {
    if (picture_ != 0 && drop) drop(picture_);
    picture_ = 0;
    pictureRender_ = 0;
}

void SoundPanel::release(const std::function<void(std::uint32_t)>& drop) {
    drop_picture(drop);
    if (pending_.valid()) pending_.wait();
    pending_ = {};
    window_ = Window{};
    current_.reset();
    ghost_.reset();
}

bool SoundPanel::quiet(const SoundHost& host) const {
    return drag_ == Drag::None && host.model && !host.model->field_previewing() && !host.model->macro_previewing() &&
           !host.model->loop_previewing();
}

double SoundPanel::idle(const SoundHost& host, double now) {
    const double dt = lastNow_ < 0.0 ? 0.0 : std::clamp(now - lastNow_, 0.0, 0.25);
    SoundModel* m = host.model;
    if (!m) return -1.0;
    lastNow_ = now;
    if (m->is_open()) m->tick();
    bool playing = false;
    if (host.player) {
        host.player->update(static_cast<float>(dt));
        playing = host.player->playing();
    }
    if (!playing) heard_ = 0;
    take_window();  // also with the spectrogram not in sight, or it would be waited for for ever
    if (playing) return 0.0;
    if (m->is_open() && m->busy()) return m->rendering() ? 0.1 : 0.0;
    if (pending_.valid()) return 0.03;
    lastNow_ = -1.0;
    return -1.0;
}

void SoundPanel::play_clip(const SoundHost& host, SoundRenderPtr clip, double gainDb, int heard,
                           const std::string& name) {
    if (!clip || !host.player) return;
    SoundPlayRequest req;
    req.clip = clip;
    req.name = name;
    req.gainDb = gainDb;
    req.loop = loop_;
    if (hasSelection_ && playSelection_ && sel1_ > sel0_) {
        req.from = sel0_;
        req.to = sel1_;
    } else {
        req.from = std::clamp(cursor_, 0.0, std::max(0.0, clip->seconds));
        if (loop_ && host.model)
            if (const auto points = host.model->loop_seconds()) {
                req.to = points->second;
                req.loopFrom = points->first;
            }
    }
    // Between A and B the place is kept.
    if (host.player->playing() && heard_ != 0 && heard != 3 && heard_ != heard) {
        host.player->switch_to(clip, gainDb, name);
    } else if (!host.player->play(req)) {
        host.notify("editor.sound.say.theSoundCouldNotBe"_k, 1);
        return;
    }
    heard_ = heard;
}

void SoundPanel::play_slot(const SoundHost& host, int which) {
    SoundModel& m = *host.model;
    const SoundSlot& mine = which == 1 ? slotA_ : slotB_;
    const SoundSlot& other = which == 1 ? slotB_ : slotA_;
    const SoundRenderPtr clip = m.slot(mine);
    if (!clip) {
        host.notify(toolui::Text("editor.sound.say.thatSoundIsNotReady"_k, Json{{"mine", sound_slot_label(mine)}}), 0);
        return;
    }
    double gain = 0.0;
    if (levelMatch_) {
        if (const SoundRenderPtr against = m.slot(other)) {
            const auto g = which == 1 ? sound_level_match(clip->lufs, against->lufs)
                                      : sound_level_match(against->lufs, clip->lufs);
            gain = which == 1 ? g.first : g.second;
        }
    }
    play_clip(host, clip, gain, which, m.path() + " [" + sound_slot_label(mine) + "]");
}

void SoundPanel::toggle_play(const SoundHost& host) {
    if (!host.player || !host.model || !host.model->is_open()) return;
    if (host.player->playing()) {
        stop(host);
        return;
    }
    play_clip(host, host.model->current(), 0.0, 3, host.model->path());
}

void SoundPanel::zoom(double factor) {
    const double length = std::max(1.0e-3, shown_);
    const double center = viewStart_ + viewLen_ * 0.5;
    viewLen_ = std::clamp(viewLen_ * factor, std::min(kShortestView, length), length);
    viewStart_ = center - viewLen_ * 0.5;
}

// ---- The waveform --------------------------------------------------------------------------------------------------

bool SoundPanel::WaveTool::press(toolui::CanvasPoint at, std::uint8_t modifiers, int) {
    SoundPanel& p = *panel;
    if (!p.current_) return false;
    const double length = std::max(1.0e-3, p.shown_);
    const double t = std::clamp(at.x, 0.0, length);
    const double reach = kGrab / std::max(p.canvas_.zoomX, 1.0e-9);
    if (modifiers & toolui::mods::kShift) {
        p.drag_ = Drag::Pan;
        p.dragAnchor_ = at.x;
    } else if (p.editLoop_ && p.loopPoints_ && std::abs(at.x - p.loopPoints_->first) <= reach) {
        p.drag_ = Drag::LoopStart;
    } else if (p.editLoop_ && p.loopPoints_ && std::abs(at.x - p.loopPoints_->second) <= reach) {
        p.drag_ = Drag::LoopEnd;
    } else {
        p.drag_ = Drag::Select;
        p.dragAnchor_ = t;
        p.selectionBefore_ = {p.sel0_, p.sel1_};
        p.hadSelectionBefore_ = p.hasSelection_;
        p.sel0_ = p.sel1_ = t;
        p.hasSelection_ = false;
    }
    return true;
}

void SoundPanel::WaveTool::drag(toolui::CanvasPoint at, bool ended, bool cancelled) {
    SoundPanel& p = *panel;
    const SoundHost* host = p.host_;
    if (!host || !host->model) {
        p.drag_ = Drag::None;
        return;
    }
    SoundModel& m = *host->model;
    const double length = std::max(1.0e-3, p.shown_);
    const double t = std::clamp(at.x, 0.0, length);
    const bool loopDrag = p.drag_ == Drag::LoopStart || p.drag_ == Drag::LoopEnd;
    const auto follow = [&] {
        p.loopPoints_ = m.loop_seconds();
        if (p.loopPoints_ && host->player && host->player->playing())
            host->player->set_loop(p.loopPoints_->first, p.loopPoints_->second);
    };
    if (cancelled) {
        if (p.drag_ == Drag::Select) {
            p.sel0_ = p.selectionBefore_.first;
            p.sel1_ = p.selectionBefore_.second;
            p.hasSelection_ = p.hadSelectionBefore_;
        } else if (loopDrag) {
            m.cancel_loop_preview();
            follow();
        }
        p.drag_ = Drag::None;
        return;
    }
    switch (p.drag_) {
        case Drag::Pan: p.canvas_.x += p.dragAnchor_ - at.x; break;
        case Drag::Select:
            p.sel0_ = std::min(p.dragAnchor_, t);
            p.sel1_ = std::max(p.dragAnchor_, t);
            p.hasSelection_ = (p.sel1_ - p.sel0_) * p.canvas_.zoomX > 3.0;
            break;
        case Drag::LoopStart:
            if (p.loopPoints_ && !ended) {
                m.preview_loop(std::min(t, p.loopPoints_->second - 0.001), p.loopPoints_->second);
                follow();
            }
            break;
        case Drag::LoopEnd:
            if (p.loopPoints_ && !ended) {
                m.preview_loop(p.loopPoints_->first, std::max(t, p.loopPoints_->first + 0.001));
                follow();
            }
            break;
        case Drag::None: break;
    }
    if (!ended) return;
    if (p.drag_ == Drag::Select && !p.hasSelection_) p.cursor_ = std::clamp(p.dragAnchor_, 0.0, length);
    if (loopDrag && m.loop_previewing()) host->edited(m.commit_loop());
    p.drag_ = Drag::None;
}

bool SoundPanel::WaveTool::first_key(const toolui::FieldInput& input) {
    if (input.kind != toolui::FieldInput::Kind::Key || input.modifiers != 0) return false;
    // Space held over the picture pans it; let go without panning, it plays and stops as it does elsewhere.
    if (input.key == toolui::UiKey::Space) {
        if (panel->host_) panel->toggle_play(*panel->host_);
        return true;
    }
    if (input.key != toolui::UiKey::F && input.key != toolui::UiKey::Home) return false;
    panel->fit_ = true;
    return true;
}

std::uint64_t SoundPanel::drawn_state() const {
    std::uint64_t h = 1469598103934665603ull;
    const auto add = [&h](std::uint64_t v) { h = (h ^ v) * 1099511628211ull; };
    const auto add_time = [&add](double v) { add(static_cast<std::uint64_t>(std::hash<double>{}(v))); };
    add(current_ ? current_->id : 0);
    add(ghost_ ? ghost_->id : 0);
    add(static_cast<std::uint64_t>((editLoop_ ? 2 : 0) | (previewing_ ? 4 : 0) | (loopPoints_ ? 8 : 0)));
    if (selection_drawn()) {
        add_time(sel0_);
        add_time(sel1_);
    }
    if (loopPoints_) {
        add_time(loopPoints_->first);
        add_time(loopPoints_->second);
    }
    return h;
}

void SoundPanel::draw_wave(toolui::CanvasPainter& painter) {
    ++wavesDrawn_;
    using toolui::ColorRole;
    if (!current_) return;
    const Vec2 size = painter.size_px();
    const float s = painter.scale();
    const float ruler = kRuler * s;
    const float middle = (ruler + size.y) * 0.5f;
    const float half = std::max(1.0f, (size.y - ruler) * 0.5f - 2.0f * s);
    const toolui::CanvasTransform& transform = painter.transform();
    const auto x_of = [&](double t) { return transform.to_px(toolui::CanvasPoint{t, 0.0}).x; };
    const double perPx = 1.0 / std::max(transform.sx, 1.0e-9);

    painter.px_box({0.0f, 0.0f, size.x, size.y}, painter.color(ColorRole::Sunken));
    if (selection_drawn())
        painter.px_box({x_of(sel0_), ruler, std::max(1.0f, x_of(sel1_) - x_of(sel0_)), size.y - ruler},
                       painter.color(ColorRole::Selected));
    painter.px_box({0.0f, std::floor(middle), size.x, 1.0f}, painter.color(ColorRole::Line));

    // The ruler: steps of 1, 2, 5 times a power of ten, about 90 logical units apart.
    const double want = std::max(1.0e-6, 90.0 * double(s) * perPx);
    double step = std::pow(10.0, std::floor(std::log10(want)));
    for (const double mult : {1.0, 2.0, 5.0, 10.0})
        if (step * mult >= want) {
            step *= mult;
            break;
        }
    const double left = transform.to_canvas({0.0f, 0.0f}).x, right = left + double(size.x) * perPx;
    toolui::CanvasTextLook look;
    look.color = ColorRole::TextDim;
    for (int i = 0; i < 200; ++i) {
        const double t = std::ceil(left / step) * step + double(i) * step;
        if (t >= right) break;
        const float x = std::floor(x_of(t));
        painter.px_box({x, 0.0f, 1.0f, 5.0f * s}, painter.color(ColorRole::LineStrong));
        painter.px_text({x + 3.0f * s, 0.0f}, seconds_text(t), look);
    }

    int columns = 0;
    const auto wave = [&](const SoundRender& render, Color color) {
        const double rate = double(render.rate), frames = double(render.frames());
        const int width = static_cast<int>(std::min(size.x, 8192.0f));
        for (int px = 0; px < width; ++px) {
            const double t0 = left + double(px) * perPx;
            double f0 = t0 * rate, f1 = (t0 + perPx) * rate;
            if (f1 < 0.0 || f0 >= frames) continue;
            f0 = std::max(0.0, f0);
            f1 = std::min(frames, std::max(f1, f0 + 1.0));
            const WaveRange stretch = render.range(static_cast<std::size_t>(f0), static_cast<std::size_t>(f1) + 1);
            if (stretch.frames == 0 || stretch.min > stretch.max) continue;
            ++columns;
            const float top = middle - std::clamp(stretch.max, -1.0f, 1.0f) * half;
            const float bottom = middle - std::clamp(stretch.min, -1.0f, 1.0f) * half;
            painter.px_box({static_cast<float>(px), top, 1.0f, std::max(bottom - top, 1.0f)}, color);
        }
    };
    if (ghost_) wave(*ghost_, painter.color(ColorRole::LineStrong));
    wave(*current_, painter.color(previewing_ ? ColorRole::Text : ColorRole::TextDim));
    columnsRead_ = columns;

    if (loopPoints_) {
        const float from = x_of(loopPoints_->first), to = x_of(loopPoints_->second);
        const Color mark = painter.color(editLoop_ ? ColorRole::Text : ColorRole::TextDim);
        painter.px_box({from, ruler, std::max(0.0f, to - from), size.y - ruler}, painter.color(ColorRole::Text, 0.06f));
        for (const float x : {from, to}) {
            painter.px_box({std::floor(x - s), ruler, std::max(1.0f, 2.0f * s), size.y - ruler}, mark);
            painter.px_box({x - 5.0f * s, ruler, 10.0f * s, 6.0f * s}, mark, 2.0f * s);
        }
    }
}

std::optional<Vec2> SoundPanel::wave_px(const toolui::Ui& ui, double seconds, double yFraction) const {
    const Rect r = ui.last_rect(waveId_);
    if (r.w <= 0.0f || r.h <= 0.0f || viewLen_ <= 0.0) return std::nullopt;
    return Vec2{r.x + static_cast<float>((seconds - viewStart_) / viewLen_) * r.w,
                r.y + static_cast<float>(yFraction) * r.h};
}

void SoundPanel::declare_wave(toolui::Ui& ui, const SoundHost& host) {
    SoundModel& m = *host.model;
    if (!current_) {
        const bool failed = !m.render_error().empty();
        note(ui, "no-render", failed ? literal_text(m.render_error()) : Text("editor.sound.rendered"_k), failed, true);
        return;
    }
    if (!m.render_error().empty())
        note(ui, "stale", Text("editor.sound.stale"_k, Json{{"error", m.render_error()}}), true, true);

    const double length = std::max(1.0e-3, current_->seconds);
    if (shown_ != length) {
        if (viewLen_ <= 0.0 || viewLen_ >= shown_) fit_ = true;
        shown_ = length;
    }
    waveId_ = ui.child_id("wave");
    const float scale = std::max(ui.scale(), 0.01f);
    float width = ui.last_rect(waveId_).w / scale;
    if (width <= 0.0f) {
        width = 600.0f;
        ui.invalidate();
    }
    // Shift and the wheel move along the sound; the wheel alone zooms.
    const toolui::Response response = ui.response(waveId_);
    const bool shiftWheel = (response.wheelModifiers & toolui::mods::kShift) != 0 && response.wheel.y != 0.0f;
    if (shiftWheel) viewStart_ += (response.wheel.y > 0.0f ? 0.1 : -0.1) * viewLen_;

    const double shortest = std::min(kShortestView, length);
    viewLen_ = std::clamp(viewLen_, shortest, length);
    viewStart_ = std::clamp(viewStart_, 0.0, length - viewLen_);
    if (fit_) {
        viewStart_ = 0.0;
        viewLen_ = length;
        fit_ = false;
    }
    canvas_.x = viewStart_;
    canvas_.y = 0.0;
    canvas_.zoomX = double(width) / viewLen_;
    canvas_.zoomY = double(kWaveHeight);

    toolui::CanvasViewProps props;
    props.name = "editor.sound.wave"_k;
    props.model = &noItems_;
    props.view = &canvas_;
    props.axes = toolui::CanvasAxes::X;
    props.limits.minZoomX = double(width) / length;
    props.limits.maxZoomX = double(width) / shortest;
    props.grid = false;
    props.movable = false;
    props.multiple = false;
    props.wheelZooms = !shiftWheel;
    props.tool = &tool_;
    props.underlay = [this](toolui::CanvasPainter& painter) { draw_wave(painter); };
    props.drawRevision = 1;  // the tool's drawn() says when what is drawn is another
    props.tooltip = editLoop_ ? Text("editor.sound.waveTipLoop"_k) : Text("editor.sound.waveTip"_k);
    props.layout.height = kWaveHeight;
    props.layout.grow = 0.0f;
    props.layout.shrink = 0.0f;
    // The view never leaves the sound.
    props.constrain = [length, scale](toolui::CanvasView& view, Vec2 sizePx) {
        view.request = toolui::CanvasRequest::None;
        const double across = double(sizePx.x) / double(scale) / std::max(view.zoomX, 1.0e-9);
        view.x = std::clamp(view.x, 0.0, std::max(0.0, length - across));
        view.y = 0.0;
        view.zoomY = double(kWaveHeight);
    };
    // The place where Play starts, or the one being heard: a line of its own, so that it moves without the waveform
    // being drawn again.
    const bool heard = host.player && host.player->playing();
    const double at = heard ? host.player->position() : cursor_;
    props.content = [this, at](toolui::Ui& u, const toolui::CanvasTransform& transform) {
        // Where the loop's two handles are, as nodes: what is read and clicked by name. The canvas takes the drag.
        if (editLoop_ && loopPoints_) {
            const float s = u.scale();
            const float right = transform.to_px(toolui::CanvasPoint{shown_, 0.0}).x;
            for (const bool last : {false, true}) {
                const float px =
                    transform.to_px(toolui::CanvasPoint{last ? loopPoints_->second : loopPoints_->first, 0.0}).x;
                toolui::NodeDesc handle;
                handle.kind = "loopHandle";
                handle.role = toolui::Role::Group;
                handle.name = last ? Text("editor.sound.loopEnd"_k) : Text("editor.sound.loopStart"_k);
                handle.placed = toolui::Placed{
                    Vec2{std::floor(std::clamp(px, 4.0f * s, std::max(4.0f * s, right - 4.0f * s)) - 3.0f * s),
                         std::floor((kRuler + 2.0f) * s)}};
                handle.layout.width = 6.0f;
                handle.layout.height = 8.0f;
                handle.input.passThrough = true;
                node(last ? "snd:loop_end" : "snd:loop_start", u.child_id(last ? "loopEnd" : "loopStart"));
                u.leaf(last ? "loopEnd" : "loopStart", handle);
            }
        }
        const float x = transform.to_px(toolui::CanvasPoint{at, 0.0}).x;
        const float unit = std::max(1.0f, std::floor(u.scale()));
        const float height = kWaveHeight * u.scale();
        const Color color = u.theme().color(toolui::ColorRole::Text);
        if (!cursorLine_ || cursorLine_->height != height || cursorLine_->width != unit ||
            cursorLine_->over.front().color.to_rgba8() != color.to_rgba8()) {
            auto line = std::make_shared<toolui::Canvas>();
            line->width = unit;
            line->height = height;
            line->over.push_back({Rect{0.0f, 0.0f, unit, height}, color, 0.0f});
            cursorLine_ = std::move(line);
        }
        if (x < 0.0f) return;
        toolui::NodeDesc desc;
        desc.kind = "playhead";
        desc.canvas = cursorLine_;
        desc.placed = toolui::Placed{Vec2{std::floor(x), 0.0f}};
        desc.layout.width = unit / u.scale();
        desc.layout.height = kWaveHeight;
        desc.input.passThrough = true;
        u.leaf("playhead", desc);
    };
    node("snd:wave", waveId_);
    const toolui::CanvasViewResult result = toolui::canvas_view(ui, "wave", props);
    const double across = result.size.x > 0.0f ? double(result.size.x) : double(width);
    waveWidth_ = across;
    if (result.viewChanged) {
        viewLen_ = std::clamp(across / std::max(canvas_.zoomX, 1.0e-9), shortest, length);
        viewStart_ = std::clamp(canvas_.x, 0.0, length - viewLen_);
    }
}

// ---- The spectrogram -------------------------------------------------------------------------------------------------

void SoundPanel::take_window() {
    if (!pending_.valid() || pending_.wait_for(std::chrono::seconds(0)) != std::future_status::ready) return;
    window_ = pending_.get();
    ++windowsComputed_;
    if (pictureWindow_) pictureRender_ = 0;
}

void SoundPanel::declare_spectrogram(toolui::Ui& ui, const SoundHost& host) {
    if (!current_ || !showSpectrogram_) return;
    const AudioSpectrogram& overview = current_->spectrogram;
    if (overview.columns <= 0 || overview.rows <= 0) {
        note(ui, "no-spectrogram", "editor.sound.noSpectrogram"_k);
        return;
    }
    specId_ = ui.child_id("spectrogram");
    take_window();
    const double length = std::max(1.0e-3, shown_);
    const Rect last = ui.last_rect(specId_);
    // Zoomed in until the picture of the whole sound has less than half the columns the room has pixels: the part in
    // sight is computed on its own, on a thread.
    const bool closeUp =
        last.w > 0.0f && viewLen_ < length && double(overview.columns) * viewLen_ / length < double(last.w) * 0.5;
    const int columns = static_cast<int>(std::clamp(last.w, 1.0f, static_cast<float>(kMaxWindowColumns)));
    const double first = viewStart_, end = viewStart_ + viewLen_;
    const bool exact =
        window_.render == current_->id && window_.first == first && window_.last == end && window_.columns == columns;
    if (closeUp && !exact && !pending_.valid() && drag_ == Drag::None) {
        const SoundRenderPtr render = current_;
        const int rows = overview.rows;
        const float maxDb = overview.maxDb;
        pending_ = std::async(std::launch::async, [render, first, end, columns, rows, maxDb] {
            const AppWakeOnExit wake("sound spectrogram");
            Window out;
            out.render = render->id;
            out.first = first;
            out.last = end;
            out.columns = columns;
            AudioSpectrogram part =
                audio_spectrogram_range(render->samples.data(), render->frames(), render->channels, render->rate,
                                        first * render->rate, end * render->rate, columns, rows);
            part.maxDb = maxDb;  // the same brightness as the picture of the whole sound
            out.width = part.columns;
            out.rows = part.rows;
            out.pixels = audio_spectrogram_pixels(part);
            return out;
        });
    }
    if (pending_.valid()) ui.wake_in(0.03);
    // A picture of a part is shown while it covers what is in sight; else the one of the whole sound.
    const bool useWindow = closeUp && window_.render == current_->id && window_.width > 0 &&
                           window_.first <= first + 1.0e-9 && window_.last >= end - 1.0e-9;
    if (pictureRender_ != current_->id || pictureWindow_ != useWindow ||
        (useWindow && (pictureFirst_ != window_.first || pictureLast_ != window_.last))) {
        drop_picture(host.dropPicture);
        if (host.picture) {
            if (useWindow) {
                picture_ = host.picture(window_.width, window_.rows, window_.pixels.data());
            } else {
                const std::vector<std::uint8_t> pixels = audio_spectrogram_pixels(overview);
                picture_ = host.picture(overview.columns, overview.rows, pixels.data());
            }
        }
        pictureRender_ = current_->id;
        pictureWindow_ = useWindow;
        pictureFirst_ = useWindow ? window_.first : 0.0;
        pictureLast_ = useWindow ? window_.last : length;
    }

    toolui::NodeDesc desc;
    desc.kind = "spectrogram";
    desc.role = toolui::Role::Group;
    desc.name = "editor.sound.spectrogram"_k;
    desc.tooltip = "editor.sound.spectrogramTip"_k;
    desc.input.hover = true;
    desc.layout.height = kSpectrogramHeight;
    desc.layout.shrink = 0.0f;
    desc.decor.picture = picture_;
    const double span = std::max(1.0e-9, pictureLast_ - pictureFirst_);
    desc.decor.uv0 = {static_cast<float>(std::clamp((first - pictureFirst_) / span, 0.0, 1.0)), 0.0f};
    desc.decor.uv1 = {static_cast<float>(std::clamp((end - pictureFirst_) / span, 0.0, 1.0)), 1.0f};
    node("snd:spec", specId_);
    ui.open("spectrogram", desc);

    // Selection and playhead over the picture, and the frequencies at their heights.
    const float scale = std::max(ui.scale(), 0.01f);
    const float width = last.w, height = kSpectrogramHeight * scale;
    const auto x_of = [&](double t) {
        return std::floor(static_cast<float>((t - first) / std::max(1.0e-9, end - first)) * width);
    };
    const bool heard = host.player && host.player->playing();
    const float head = x_of(heard ? host.player->position() : cursor_);
    const float from = hasSelection_ ? std::clamp(x_of(sel0_), 0.0f, width) : 0.0f;
    const float to = hasSelection_ ? std::clamp(x_of(sel1_), 0.0f, width) : 0.0f;
    if (width > 0.0f) {
        const Color line = ui.theme().color(toolui::ColorRole::Text);
        const float unit = std::max(1.0f, std::floor(scale));
        if (!specMarks_ || specHead_ != head || specFrom_ != from || specTo_ != to || specMarks_->width != width ||
            specMarks_->height != height || specColor_.to_rgba8() != line.to_rgba8()) {
            auto marks = std::make_shared<toolui::Canvas>();
            marks->width = width;
            marks->height = height;
            if (to > from) {
                Color fill = line;
                fill.a *= 0.15f;
                marks->over.push_back({Rect{from, 0.0f, to - from, height}, fill, 0.0f});
            }
            if (head >= 0.0f && head < width) marks->over.push_back({Rect{head, 0.0f, unit, height}, line, 0.0f});
            specMarks_ = std::move(marks);
            specHead_ = head;
            specFrom_ = from;
            specTo_ = to;
            specColor_ = line;
        }
        toolui::NodeDesc over;
        over.kind = "marks";
        over.canvas = specMarks_;
        over.placed = toolui::Placed{Vec2{0.0f, 0.0f}};
        over.layout.width = width / scale;
        over.layout.height = kSpectrogramHeight;
        over.input.passThrough = true;
        ui.leaf("marks", over);
    }
    static const Text kLabels[3] = {literal_text("100 Hz"), literal_text("1 kHz"), literal_text("10 kHz")};
    constexpr double kHz[3] = {100.0, 1000.0, 10000.0};
    constexpr const char* kKeys[3] = {"hz100", "hz1k", "hz10k"};
    for (int i = 0; i < 3; ++i) {
        if (kHz[i] < overview.minHz || kHz[i] > overview.maxHz) continue;
        const double fraction = std::log(overview.maxHz / kHz[i]) / std::log(overview.maxHz / overview.minHz);
        toolui::NodeDesc hz;
        hz.kind = "label";
        hz.text = kLabels[i];
        hz.look.font = toolui::FontStep::Small;
        hz.decor.ink = toolui::ColorRole::TextDim;
        hz.placed =
            toolui::Placed{Vec2{4.0f * scale, std::floor(static_cast<float>(fraction) * height - 7.0f * scale)}};
        hz.layout.width = 48.0f;
        hz.layout.height = 14.0f;
        hz.input.passThrough = true;
        ui.leaf(kKeys[i], hz);
    }
    ui.close();
}

// ---- Toolbar, transport, measures ------------------------------------------------------------------------------------

void SoundPanel::declare_toolbar(toolui::Ui& ui, const SoundHost& host) {
    SoundModel* m = host.model;
    const bool open = m && m->is_open();
    ui.row("toolbar", wrapping_row());
    if (host.files && (filesRevision_ != host.filesRevision || filesSeen_ != host.files->size())) {
        fileOptions_.clear();
        fileOptions_.reserve(host.files->size());
        for (const std::string& f : *host.files) fileOptions_.push_back(option(f, literal_text(f)));
        filesRevision_ = host.filesRevision;
        filesSeen_ = host.files->size();
    }
    note(ui, "open-label", "editor.sound.open"_k);
    lists_.emplace_back("snd:file:", ui.child_id("open.list"));
    node("snd:open", ui.child_id("open"));
    toolui::DropDownProps files;
    files.name = "editor.sound.open"_k;
    files.options = fileOptions_;
    files.revision = filesRevision_ + 1;
    if (open) files.value = m->path();
    files.tooltip = fileOptions_.empty() ? Text("editor.sound.noFiles"_k) : Text("editor.sound.openTip"_k);
    files.enabled = !fileOptions_.empty();
    files.reason = "editor.sound.noFiles"_k;
    files.layout.width = 220.0f;
    const toolui::DropDownResult picked = toolui::drop_down(ui, "open", files);
    const std::string wanted = picked.changed ? picked.value : std::string();
    if (open) {
        toolui::ButtonProps save;
        save.name = "editor.sound.save"_k;
        save.style = overwrite_ ? toolui::ButtonStyle::Danger : toolui::ButtonStyle::Plain;
        save.enabled = host.canEdit && m->editable() && m->valid();
        save.reason = host.canEdit ? Text("editor.sound.notEditable"_k) : Text("editor.sound.stopFirst"_k);
        save.tooltip = "editor.sound.saveTip"_k;
        node("snd:save", ui.child_id("save"));
        if (toolui::button(ui, "save", save).clicked && host.save) host.save();
        toolui::CheckboxProps overwrite;
        overwrite.name = "editor.sound.overwrite"_k;
        overwrite.value = overwrite_ ? toolui::CheckState::On : toolui::CheckState::Off;
        overwrite.tooltip = "editor.sound.overwriteTip"_k;
        node("snd:overwrite", ui.child_id("overwrite"));
        const toolui::CheckResult checked = toolui::checkbox(ui, "overwrite", overwrite);
        if (checked.changed) {
            overwrite_ = checked.checked;
            ui.invalidate();
        }
        toolui::ButtonProps reload;
        reload.name = "editor.sound.reload"_k;
        reload.tooltip = "editor.sound.reloadTip"_k;
        node("snd:reload", ui.child_id("reload"));
        if (toolui::button(ui, "reload", reload).clicked) {
            m->reload();
            ui.invalidate();
        }
        if (m->busy()) note(ui, "busy", "editor.sound.rendering"_k);
        if (!m->status().empty()) note(ui, "status", literal_text(m->status()));
    }
    ui.close();
    if (!wanted.empty() && host.open) {
        host.open(wanted);
        ui.invalidate();
    }
}

void SoundPanel::declare_transport(toolui::Ui& ui, const SoundHost& host) {
    const bool playing = host.player && host.player->playing();
    ui.row("transport", wrapping_row());
    toolui::ButtonProps play;
    play.name = playing ? Text("editor.sound.stop"_k) : Text("editor.sound.play"_k);
    play.icon = playing ? toolui::Icon::Stop : toolui::Icon::Play;
    play.style = toolui::ButtonStyle::Primary;
    play.shortcut = toolui::Shortcut{toolui::UiKey::Space};
    play.tooltip = "editor.sound.playTip"_k;
    node("snd:play", ui.child_id("play"));
    if (toolui::button(ui, "play", play).clicked) {
        toggle_play(host);
        ui.invalidate();
    }
    const auto box = [&](std::string_view key, const char* name, const Text& label, const Text& tip, bool& value,
                         bool enabled, const Text& reason) {
        toolui::CheckboxProps props;
        props.name = label;
        props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        props.tooltip = tip;
        props.enabled = enabled;
        props.reason = reason;
        node(name, ui.child_id(key));
        const toolui::CheckResult r = toolui::checkbox(ui, key, props);
        if (r.changed) {
            value = r.checked;
            ui.invalidate();
        }
    };
    box("loop", "snd:loop", "editor.sound.loop"_k, "editor.sound.loopTip"_k, loop_, true, {});
    box("selection-only", "snd:play_selection", "editor.sound.playSelection"_k, "editor.sound.playSelectionTip"_k,
        playSelection_, hasSelection_, "editor.sound.noSelection"_k);
    const double at = playing ? host.player->position() : cursor_;
    note(ui, "position",
         literal_text(seconds_text(at) + " / " + (current_ ? seconds_text(current_->seconds) : std::string("-"))));
    if (hasSelection_)
        note(ui, "selected",
             Text("editor.sound.selected"_k, Json{{"a", seconds_text(sel0_)}, {"b", seconds_text(sel1_)}}));
    const auto press = [&](std::string_view key, const char* name, const Text& label, bool enabled,
                           const Text& reason) {
        toolui::ButtonProps props;
        props.name = label;
        props.enabled = enabled;
        props.reason = reason;
        node(name, ui.child_id(key));
        const bool clicked = toolui::button(ui, key, props).clicked;
        if (clicked) ui.invalidate();
        return clicked;
    };
    if (press("zoom-out", "snd:zoom_out", "editor.sound.zoomOut"_k, true, {})) zoom(1.5);
    if (press("zoom-in", "snd:zoom_in", "editor.sound.zoomIn"_k, true, {})) zoom(1.0 / 1.5);
    if (press("fit", "snd:fit", "editor.sound.fit"_k, true, {})) fit_ = true;
    if (press("zoom-selection", "snd:zoom_selection", "editor.sound.zoomSelection"_k, hasSelection_,
              "editor.sound.noSelection"_k)) {
        viewStart_ = sel0_;
        viewLen_ = std::max(kShortestView, sel1_ - sel0_);
    }
    box("spectrogram-on", "snd:spectrogram", "editor.sound.spectrogram"_k, "editor.sound.spectrogramTip"_k,
        showSpectrogram_, true, {});
    ui.close();
}

void SoundPanel::declare_measures(toolui::Ui& ui, const SoundHost& host) {
    if (!current_) return;
    const SoundRender& r = *current_;
    ui.row("measures", wrapping_row());
    note(ui, "lufs", Text("editor.sound.lufs"_k, Json{{"v", one_decimal(r.lufs)}}));
    note(ui, "peak", Text("editor.sound.peak"_k, Json{{"v", one_decimal(r.peakDb)}}));
    note(ui, "true-peak", Text("editor.sound.truePeak"_k, Json{{"v", one_decimal(r.view.truePeakDb)}}),
         r.view.truePeakDb > -1.0);
    note(ui, "length", Text("editor.sound.length"_k, Json{{"v", seconds_text(r.seconds)}}));
    note(ui, "centroid", Text("editor.sound.centroid"_k, Json{{"v", std::format("{:.0f}", r.centroidHz)}}));
    note(ui, "rise", Text("editor.sound.rise"_k, Json{{"v", seconds_text(r.riseSeconds)}}));
    if (r.view.clippedSamples > 0)
        note(ui, "clipping",
             Text("editor.sound.clipping"_k, Json{{"count", static_cast<std::uint64_t>(r.view.clippedSamples)}}), true);
    if (r.loop) {
        const bool click = r.view.seamJumpRatio > 8.0;
        Json args{{"v", one_decimal(r.view.seamJumpRatio)}};
        note(ui, "seam",
             click ? Text("editor.sound.seamClick"_k, std::move(args)) : Text("editor.sound.seam"_k, std::move(args)),
             click);
    }
    if (r.truncated) note(ui, "truncated", "editor.sound.truncated"_k);
    if (const auto points = host.model->import_loop())
        note(ui, "import-loop",
             Text("editor.sound.importLoop"_k,
                  Json{{"a", std::format("{:.3f}", points->first)}, {"b", std::format("{:.3f}", points->second)}}));
    ui.close();
}

// ---- Patches: macros and fields --------------------------------------------------------------------------------------

void SoundPanel::declare_macros(toolui::Ui& ui, const SoundHost& host) {
    SoundModel& m = *host.model;
    toolui::heading(ui, "macros-title", {.text = "editor.sound.macros"_k});
    for (const SoundMacro& macro : m.macros()) {
        toolui::FormRowProps row;
        row.name = literal_text(macro.name);
        toolui::form_row(ui, "macro." + macro.name, row, [&] {
            toolui::SliderProps props;
            props.name = literal_text(macro.name);
            props.value = macro.shown;
            props.min = -1.0;
            props.max = 1.0;
            props.decimals = 2;
            props.reset = 0.0;
            const Json what{{"what", macro.what}};
            props.tooltip =
                macro.builtin ? Text("editor.sound.macroTip"_k, what) : Text("editor.sound.macroOwnTip"_k, what);
            props.enabled = host.canEdit;
            props.reason = "editor.sound.stopFirst"_k;
            props.layout.grow = 1.0f;
            node("snd:knob:" + macro.name, ui.child_id("value"));
            const toolui::NumberFieldResult r = toolui::slider(ui, "value", props);
            if (r.cancelled) {
                m.cancel_macro_preview();
                ui.invalidate();
                return;
            }
            if (r.changed) m.preview_macro(macro.name, r.value);
            if (r.committed) {
                if (!m.macro_previewing()) m.preview_macro(macro.name, r.value);
                host.edited(m.commit_macros("Turn " + macro.name));
                ui.invalidate();
            }
        });
    }
}

const std::vector<SoundField>& SoundPanel::fields_of(SoundModel& m, const std::string& pointer) {
    const auto found = fields_.find(pointer);
    if (found != fields_.end()) return found->second;
    return fields_.emplace(pointer, sfx_fields(m.shown_json(), pointer)).first->second;
}

void SoundPanel::declare_number(toolui::Ui& ui, const SoundHost& host, const SoundField& f) {
    SoundModel& m = *host.model;
    const bool integer = f.kind == "integer";
    const double value = number_or(f.value, f.def, f.min.value_or(0.0));
    const std::string def = f.def ? f.def->dump() : std::string();
    node("snd:field:" + f.pointer, ui.child_id("value"));
    const toolui::NumberFieldResult r =
        number_control(ui, literal_text(f.key), value, f.min, f.max, integer,
                       range_text(ui.strings(), described(ui.strings(), "soundField", f.key, f.doc), f.min, f.max, def),
                       host.canEdit, "editor.sound.stopFirst"_k);
    const auto preview = [&] {
        if (integer)
            m.preview_field(f.pointer, Json(whole(r.value)));
        else
            m.preview_field(f.pointer, Json(f.min && f.max ? sound_round_to_step(r.value, *f.min, *f.max) : r.value));
    };
    if (r.cancelled) {
        m.cancel_field_preview();
        ui.invalidate();
        return;
    }
    if (r.changed) preview();
    if (r.committed) {
        if (!m.field_previewing()) preview();
        host.edited(m.commit_field("Set " + f.key));
        ui.invalidate();
    }
}

void SoundPanel::declare_text_value(toolui::Ui& ui, const SoundHost& host, const SoundField& f) {
    SoundModel& m = *host.model;
    const bool string = f.kind == "string";
    const Json from = f.present ? f.value : (f.def ? Json(*f.def) : Json());
    toolui::TextFieldProps props;
    props.name = literal_text(f.key);
    if (!from.is_null()) props.value = from.is_string() ? from.get<std::string>() : from.dump();
    props.tooltip = described(ui.strings(), "soundField", f.key, f.doc);
    props.enabled = host.canEdit;
    props.reason = "editor.sound.stopFirst"_k;
    props.reportsEdits = false;
    props.layout.grow = 1.0f;
    node("snd:field:" + f.pointer, ui.child_id("value"));
    const toolui::TextFieldResult r = toolui::text_field(ui, "value", props);
    const auto parsed = [&]() -> std::optional<Json> {
        if (string) return Json(r.value);
        Json out = Json::parse(r.value, nullptr, false);
        if (out.is_discarded()) return std::nullopt;
        return out;
    };
    if (r.cancelled) {
        m.cancel_field_preview();
        ui.invalidate();
        return;
    }
    if (r.changed)
        if (const auto value = parsed()) m.preview_field(f.pointer, *value);
    if (r.committed) {
        if (const auto value = parsed()) {
            m.preview_field(f.pointer, *value);
            host.edited(m.commit_field("Set " + f.key));
        } else {
            m.cancel_field_preview();
            host.notify(toolui::Text("editor.sound.say.thatIsNotValidJson"_k, Json{{"key", f.key}}), 1);
        }
        ui.invalidate();
    }
}

void SoundPanel::declare_fields(toolui::Ui& ui, const SoundHost& host, const std::string& pointer, bool top) {
    SoundModel& m = *host.model;
    const Text reason = "editor.sound.stopFirst"_k;
    for (const SoundField& f : fields_of(m, pointer)) {
        const std::string key = node_key(f.pointer);
        const std::string tag = "snd:field:" + f.pointer;
        const auto button = [&](std::string_view id, const std::string& name, const Text& label, bool enabled) {
            toolui::ButtonProps props;
            props.name = label;
            props.enabled = enabled && host.canEdit;
            props.reason = reason;
            node(name, ui.child_id(id));
            const bool clicked = toolui::button(ui, id, props).clicked;
            if (clicked) ui.invalidate();
            return clicked;
        };
        if (f.kind == "object") {
            if (!f.present) {
                if (button(key + ".add", tag + ":add", Text("editor.sound.addField"_k, Json{{"key", f.key}}), true))
                    host.edited(m.set_field(f.pointer, sfx_new_value(m.shown_json(), f.pointer), "Add " + f.key));
                continue;
            }
            toolui::SectionProps section;
            section.name = literal_text(f.key);
            section.defaultOpen = top || f.present;
            section.tooltip = described(ui.strings(), "soundField", f.key, f.doc);
            node(tag, ui.child_id(key));
            toolui::section(ui, key, section, [&] {
                if (!f.required &&
                    button("remove", tag + ":remove", Text("editor.sound.removeField"_k, Json{{"key", f.key}}), true)) {
                    host.edited(m.remove_field(f.pointer, "Remove " + f.key));
                    return;
                }
                declare_fields(ui, host, f.pointer, false);
            });
            continue;
        }
        const SoundArrayInfo array = f.kind == "array" && f.present && f.value.is_array()
                                         ? sfx_array_info(m.shown_json(), f.pointer)
                                         : SoundArrayInfo{};
        if (array.known && array.itemKind == "object") {
            const int count = static_cast<int>(std::min<std::size_t>(f.value.size(), 1000));
            toolui::SectionProps section;
            section.name = Text("editor.sound.itemCount"_k, Json{{"key", f.key}, {"n", count}});
            section.tooltip = described(ui.strings(), "soundField", f.key, f.doc);
            node(tag, ui.child_id(key));
            toolui::section(ui, key, section, [&] {
                for (int i = 0; i < count; ++i) {
                    const std::string item = f.pointer + "/" + std::to_string(i);
                    const std::string itemTag = tag + "/" + std::to_string(i);
                    const Json& v = f.value[static_cast<std::size_t>(i)];
                    std::string title = "#" + std::to_string(i + 1);
                    for (const char* named : {"name", "type", "wave"})
                        if (v.is_object() && v.contains(named) && v.at(named).is_string()) {
                            title += " " + v.at(named).get<std::string>();
                            break;
                        }
                    toolui::SectionProps inner;
                    inner.name = literal_text(title);
                    node(itemTag, ui.child_id(std::to_string(i)));
                    toolui::section(ui, std::to_string(i), inner, [&] {
                        ui.row("order", wrapping_row());
                        const bool up = button("up", itemTag + ":up", "editor.sound.up"_k, i > 0);
                        const bool down = button("down", itemTag + ":down", "editor.sound.down"_k, i + 1 < count);
                        const bool remove =
                            button("remove", itemTag + ":remove", "editor.sound.remove"_k, count > array.minItems);
                        ui.close();
                        if (up || down)
                            host.edited(m.move_item(f.pointer, i, up ? i - 1 : i + 1, "Move " + f.key));
                        else if (remove)
                            host.edited(m.remove_field(item, "Remove " + f.key));
                        else
                            declare_fields(ui, host, item, false);
                    });
                }
                const std::string next = f.pointer + "/" + std::to_string(count);
                const bool room = count < array.maxItems;
                if (f.key == "effects") {
                    std::vector<toolui::DropOption> types;
                    for (const std::string& t : sfx_effect_types()) types.push_back(option(t, literal_text(t)));
                    toolui::DropDownProps add;
                    add.name = "editor.sound.addEffect"_k;
                    add.options = types;
                    add.revision = 1;
                    add.enabled = room && host.canEdit;
                    add.reason = reason;
                    ui.row("add-row", wrapping_row());
                    note(ui, "add-label", "editor.sound.addEffect"_k);
                    lists_.emplace_back(tag + ":add:", ui.child_id("add.list"));
                    node(tag + ":add", ui.child_id("add"));
                    add.layout.width = 140.0f;
                    const toolui::DropDownResult r = toolui::drop_down(ui, "add", add);
                    ui.close();
                    if (r.changed && !r.value.empty()) {
                        host.edited(
                            m.add_item(f.pointer, sfx_new_value(m.shown_json(), next, r.value), -1, "Add " + r.value));
                        ui.invalidate();
                    }
                } else {
                    std::string singular = f.key;
                    if (singular.size() > 1 && singular.back() == 's') singular.pop_back();
                    if (button("add", tag + ":add", Text("editor.sound.addItem"_k, Json{{"key", singular}}), room))
                        host.edited(m.add_item(f.pointer, sfx_new_value(m.shown_json(), next), -1, "Add " + f.key));
                }
            });
            continue;
        }
        toolui::FormRowProps row;
        row.name = literal_text(f.key);
        row.tooltip = described(ui.strings(), "soundField", f.key, f.doc);
        toolui::form_row(ui, key, row, [&] {
            if (f.kind == "number" || f.kind == "integer") {
                declare_number(ui, host, f);
            } else if (f.kind == "boolean") {
                const bool on =
                    f.value.is_boolean() ? f.value.get<bool>() : f.def && f.def->is_boolean() && f.def->get<bool>();
                toolui::CheckboxProps props;
                props.name = literal_text(f.key);
                props.hideName = true;
                props.value = on ? toolui::CheckState::On : toolui::CheckState::Off;
                props.tooltip = described(ui.strings(), "soundField", f.key, f.doc);
                props.enabled = host.canEdit;
                props.reason = reason;
                node(tag, ui.child_id("value"));
                const toolui::CheckResult r = toolui::checkbox(ui, "value", props);
                if (r.changed) {
                    host.edited(m.set_field(f.pointer, Json(r.checked), "Set " + f.key));
                    ui.invalidate();
                }
            } else if (f.kind == "enum") {
                const Json from = f.value.is_string() ? f.value : (f.def ? Json(*f.def) : Json());
                const std::string current = from.is_string() ? from.get<std::string>() : std::string();
                std::vector<toolui::DropOption> choices;
                for (const std::string& c : f.choices) choices.push_back(option(c, literal_text(c)));
                toolui::DropDownProps props;
                props.name = literal_text(f.key);
                props.options = choices;
                props.revision = 1;
                props.value = current;
                props.tooltip = described(ui.strings(), "soundField", f.key, f.doc);
                props.enabled = host.canEdit;
                props.reason = reason;
                props.layout.grow = 1.0f;
                lists_.emplace_back(tag + ":", ui.child_id("value.list"));
                node(tag, ui.child_id("value"));
                const toolui::DropDownResult r = toolui::drop_down(ui, "value", props);
                if (r.changed && !r.value.empty() && r.value != current) {
                    host.edited(m.set_field(f.pointer, Json(r.value), "Set " + f.key));
                    ui.invalidate();
                }
                if (current.empty()) note(ui, "unset", "editor.sound.unset"_k);
            } else {
                declare_text_value(ui, host, f);
            }
        });
    }
}

// ---- Audio documents: the chain --------------------------------------------------------------------------------------

void SoundPanel::declare_step(toolui::Ui& ui, const SoundHost& host, const SoundChainStep& step) {
    SoundModel& m = *host.model;
    const AudioStepInfo* info = nullptr;
    for (const AudioStepInfo& s : audio_step_types())
        if (s.type == step.type) info = &s;
    if (!info) return;
    const Json& doc = m.shown_json();
    const Json* values = &step.params;
    if (doc.contains("steps") && doc.at("steps").is_array() &&
        static_cast<std::size_t>(step.index) < doc.at("steps").size())
        values = &doc.at("steps").at(static_cast<std::size_t>(step.index));
    const Text reason = "editor.sound.stopFirst"_k;
    const std::string base = "snd:step:" + std::to_string(step.index) + ":";
    for (const AudioFieldInfo& field : info->fields) {
        const bool present = values->is_object() && values->contains(field.key);
        const Json current = present ? values->at(field.key) : (field.def ? Json(*field.def) : Json());
        const std::string tag = base + field.key;
        const std::string label = "Set " + step.type + " " + field.key;
        const std::string def = field.def ? Json(*field.def).dump() : std::string();
        const Text tip =
            range_text(ui.strings(), described(ui.strings(), "audioStep", step.type + "." + field.key, field.doc),
                       field.min, field.max, def);
        toolui::FormRowProps row;
        row.name = literal_text(field.key);
        row.tooltip = described(ui.strings(), "audioStep", step.type + "." + field.key, field.doc);
        toolui::form_row(ui, "field." + field.key, row, [&] {
            if (field.type == "number" || field.type == "integer") {
                const bool integer = field.type == "integer";
                const double value = current.is_number() ? current.get<double>() : field.min.value_or(0.0);
                node(tag, ui.child_id("value"));
                const toolui::NumberFieldResult r = number_control(ui, literal_text(field.key), value, field.min,
                                                                   field.max, integer, tip, host.canEdit, reason);
                const auto preview = [&] {
                    Json change = Json::object();
                    if (integer)
                        change[field.key] = whole(r.value);
                    else
                        change[field.key] =
                            field.min && field.max ? sound_round_to_step(r.value, *field.min, *field.max) : r.value;
                    m.preview_step(step.index, change);
                };
                if (r.cancelled) {
                    m.cancel_step_preview();
                    ui.invalidate();
                    return;
                }
                if (r.changed) preview();
                if (r.committed) {
                    if (!m.field_previewing()) preview();
                    host.edited(m.commit_step(label));
                    ui.invalidate();
                }
            } else if (field.type == "boolean") {
                toolui::CheckboxProps props;
                props.name = literal_text(field.key);
                props.hideName = true;
                props.value =
                    current.is_boolean() && current.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
                props.tooltip = tip;
                props.enabled = host.canEdit;
                props.reason = reason;
                node(tag, ui.child_id("value"));
                const toolui::CheckResult r = toolui::checkbox(ui, "value", props);
                if (r.changed) {
                    host.edited(m.set_step(step.index, Json::object({{field.key, r.checked}}), label));
                    ui.invalidate();
                }
            } else if (!field.choices.empty()) {
                const std::string value = current.is_string() ? current.get<std::string>() : std::string();
                std::vector<toolui::DropOption> choices;
                for (const std::string& c : field.choices) choices.push_back(option(c, literal_text(c)));
                toolui::DropDownProps props;
                props.name = literal_text(field.key);
                props.options = choices;
                props.revision = 1;
                props.value = value;
                props.tooltip = tip;
                props.enabled = host.canEdit;
                props.reason = reason;
                props.layout.grow = 1.0f;
                lists_.emplace_back(tag + ":", ui.child_id("value.list"));
                node(tag, ui.child_id("value"));
                const toolui::DropDownResult r = toolui::drop_down(ui, "value", props);
                if (r.changed && !r.value.empty() && r.value != value) {
                    host.edited(m.set_step(step.index, Json::object({{field.key, r.value}}), label));
                    ui.invalidate();
                }
                if (value.empty()) note(ui, "unset", "editor.sound.unset"_k);
            } else {
                const bool raw = field.type == "string" || field.type == "path";
                toolui::TextFieldProps props;
                props.name = literal_text(field.key);
                if (!current.is_null()) props.value = current.is_string() ? current.get<std::string>() : current.dump();
                props.tooltip = tip;
                props.enabled = host.canEdit;
                props.reason = reason;
                props.reportsEdits = false;
                props.layout.grow = 1.0f;
                node(tag, ui.child_id("value"));
                const toolui::TextFieldResult r = toolui::text_field(ui, "value", props);
                if (r.committed && !r.cancelled) {
                    Json value;
                    bool good = true;
                    if (!r.value.empty() || field.required) {
                        value = raw ? Json(r.value) : Json::parse(r.value, nullptr, false);
                        good = !value.is_discarded();
                    }
                    if (good)
                        host.edited(m.set_step(step.index, Json::object({{field.key, value}}), label));
                    else
                        host.notify(toolui::Text("editor.sound.say.thatIsNotValidJson"_k, Json{{"key", field.key}}), 1);
                    ui.invalidate();
                }
            }
        });
    }
}

void SoundPanel::declare_chain(toolui::Ui& ui, const SoundHost& host) {
    SoundModel& m = *host.model;
    const Json& doc = m.shown_json();
    const Text reason = "editor.sound.stopFirst"_k;
    toolui::heading(ui, "document-title", {.text = "editor.sound.document"_k});
    toolui::FormRowProps sourceRow;
    sourceRow.name = "editor.sound.source"_k;
    sourceRow.tooltip = "editor.sound.sourceTip"_k;
    toolui::form_row(ui, "source", sourceRow, [&] {
        toolui::TextFieldProps props;
        props.name = "editor.sound.source"_k;
        if (doc.contains("source") && doc.at("source").is_string())
            props.value = doc.at("source").get<std::string>();
        else
            props.placeholder = "editor.sound.seeFile"_k;
        props.tooltip = "editor.sound.sourceTip"_k;
        props.enabled = host.canEdit;
        props.reason = reason;
        props.reportsEdits = false;
        props.layout.grow = 1.0f;
        node("snd:doc:source", ui.child_id("value"));
        const toolui::TextFieldResult r = toolui::text_field(ui, "value", props);
        if (r.committed && !r.cancelled) {
            host.edited(m.set_document(Json::object({{"source", r.value}})));
            ui.invalidate();
        }
    });
    const auto output = [&](const char* field, const Text& name, const char* fallback,
                            std::initializer_list<const char*> choices) {
        toolui::FormRowProps row;
        row.name = name;
        toolui::form_row(ui, field, row, [&] {
            std::string current = fallback;
            const Json& shown = m.shown_json();
            if (shown.contains("output") && shown.at("output").is_object() && shown.at("output").contains(field) &&
                shown.at("output").at(field).is_string())
                current = shown.at("output").at(field).get<std::string>();
            std::vector<toolui::DropOption> options;
            for (const char* c : choices) options.push_back(option(c, literal_text(c)));
            toolui::DropDownProps props;
            props.name = name;
            props.options = options;
            props.revision = 1;
            props.value = current;
            props.enabled = host.canEdit;
            props.reason = reason;
            props.layout.grow = 1.0f;
            lists_.emplace_back(std::string("snd:doc:") + field + ":", ui.child_id("value.list"));
            node(std::string("snd:doc:") + field, ui.child_id("value"));
            const toolui::DropDownResult r = toolui::drop_down(ui, "value", props);
            if (r.changed && !r.value.empty() && r.value != current) {
                host.edited(m.set_document(Json::object({{"output", Json::object({{field, r.value}})}})));
                ui.invalidate();
            }
        });
    };
    output("format", "editor.sound.format"_k, "wav", {"wav", "ogg"});
    output("channels", "editor.sound.channels"_k, "source", {"source", "mono"});

    toolui::heading(ui, "steps-title", {.text = "editor.sound.steps"_k});
    const std::vector<SoundChainStep> chain = m.chain();
    const int count = static_cast<int>(chain.size());
    for (const SoundChainStep& step : chain) {
        const int i = step.index;
        const std::string base = "snd:step:" + std::to_string(i);
        ui.row("step." + std::to_string(i), wrapping_row());
        const auto button = [&](std::string_view id, const std::string& name, const Text& label, bool enabled,
                                const Text& tip, bool toggle, bool on) {
            toolui::ButtonProps props;
            props.name = label;
            props.tooltip = tip;
            props.style = toggle ? toolui::ButtonStyle::Toggle : toolui::ButtonStyle::Plain;
            props.on = on;
            props.enabled = enabled;
            props.reason = reason;
            node(name, ui.child_id(id));
            const bool clicked = toolui::button(ui, id, props).clicked;
            if (clicked) ui.invalidate();
            return clicked;
        };
        toolui::CheckboxProps enable;
        enable.name = "editor.sound.enabled"_k;
        enable.hideName = true;
        enable.value = step.enabled ? toolui::CheckState::On : toolui::CheckState::Off;
        enable.tooltip = "editor.sound.enabledTip"_k;
        enable.enabled = host.canEdit;
        enable.reason = reason;
        node(base + ":enable", ui.child_id("enable"));
        const toolui::CheckResult checked = toolui::checkbox(ui, "enable", enable);
        std::string tip;
        for (const AudioStepInfo& s : audio_step_types())
            if (s.type == step.type) tip = s.doc;
        const Text title = step.reported
                               ? Text("editor.sound.stepMeasured"_k, Json{{"n", i + 1},
                                                                          {"type", step.type},
                                                                          {"s", std::format("{:.2f}", step.seconds)},
                                                                          {"peak", one_decimal(step.peakDb)}})
                               : Text("editor.sound.step"_k, Json{{"n", i + 1}, {"type", step.type}});
        const bool toggled = button("title", base, title, true, literal_text(tip), true, openStep_ == i);
        const bool up = button("up", base + ":up", "editor.sound.up"_k, host.canEdit && i > 0, {}, false, false);
        const bool down =
            button("down", base + ":down", "editor.sound.down"_k, host.canEdit && i + 1 < count, {}, false, false);
        const bool hear = button("hear", base + ":hear", "editor.sound.hear"_k, true, "editor.sound.hearTip"_k, true,
                                 m.stop_after() == i);
        const bool remove = button("remove", base + ":remove", "editor.sound.remove"_k, host.canEdit, {}, false, false);
        ui.close();
        if (checked.changed) {
            host.edited(m.set_step_enabled(i, checked.checked));
            ui.invalidate();
        }
        if (toggled) openStep_ = openStep_ == i ? -1 : i;
        if (hear) m.set_stop_after(m.stop_after() == i ? -1 : (i == count - 1 ? -1 : i));
        if (up || down) {
            const int to = up ? i - 1 : i + 1;
            if (openStep_ == i) openStep_ = to;
            host.edited(m.move_step(i, to));
            break;
        }
        if (remove) {
            openStep_ = -1;
            host.edited(m.remove_step(i));
            break;
        }
        if (openStep_ == i) {
            toolui::Layout inner;
            inner.direction = toolui::Direction::Column;
            inner.paddingX = toolui::Space::X16;
            inner.gap = toolui::Space::X2;
            inner.shrink = 0.0f;
            ui.column("open." + std::to_string(i), inner);
            declare_step(ui, host, step);
            ui.close();
        }
    }
    if (m.stop_after() >= 0) note(ui, "hearing", Text("editor.sound.hearing"_k, Json{{"n", m.stop_after() + 1}}));

    ui.row("new-step", wrapping_row());
    std::vector<toolui::DropOption> types;
    for (const AudioStepInfo& s : audio_step_types()) {
        types.push_back(option(s.type, literal_text(s.type)));
        types.back().tooltip = described(ui.strings(), "audioStep", s.type, s.doc);
    }
    note(ui, "label", "editor.sound.newStep"_k);
    toolui::DropDownProps type;
    type.name = "editor.sound.newStep"_k;
    type.options = types;
    type.revision = 1;
    type.value = newStep_;
    type.enabled = host.canEdit;
    type.reason = reason;
    type.layout.width = 140.0f;
    lists_.emplace_back("snd:step:type:", ui.child_id("type.list"));
    node("snd:step:type", ui.child_id("type"));
    const toolui::DropDownResult chosen = toolui::drop_down(ui, "type", type);
    if (chosen.changed && !chosen.value.empty()) newStep_ = chosen.value;
    toolui::ButtonProps add;
    add.name = "editor.sound.addStep"_k;
    add.tooltip = "editor.sound.addStepTip"_k;
    add.enabled = host.canEdit;
    add.reason = reason;
    node("snd:step:add", ui.child_id("add"));
    const bool pressed = toolui::button(ui, "add", add).clicked;
    ui.close();
    if (pressed) {
        const SoundEditOutcome out = m.add_step(newStep_);
        host.edited(out);
        if (out.ok) openStep_ = static_cast<int>(m.chain().size()) - 1;
        ui.invalidate();
    }
    if (m.loop_step() >= 0) {
        if (const auto points = m.loop_seconds())
            note(ui, "loop-hint",
                 Text("editor.sound.loopHintAt"_k,
                      Json{{"a", std::format("{:.3f}", points->first)}, {"b", std::format("{:.3f}", points->second)}}),
                 false, true);
        else
            note(ui, "loop-hint", "editor.sound.loopHint"_k, false, true);
    }
}

// ---- A / B, variants, presets ----------------------------------------------------------------------------------------

void SoundPanel::declare_ab(toolui::Ui& ui, const SoundHost& host) {
    SoundModel& m = *host.model;
    toolui::heading(ui, "ab-title", {.text = "editor.sound.ab"_k});
    const int variants = m.kind() == SoundKind::Patch ? std::clamp(m.variations().count, 0, 1000) : 0;
    std::vector<toolui::DropOption> slots;
    const auto add = [&](const std::string& key, const SoundSlot& slot, bool enabled) {
        slots.push_back(option(key, literal_text(sound_slot_label(slot))));
        slots.back().enabled = enabled;
    };
    const bool before = m.before() != nullptr;
    add("current", {SoundSlotKind::Current, 0}, true);
    add("before", {SoundSlotKind::Before, 0}, before);
    add("baked", {SoundSlotKind::Baked, 0}, m.kind() != SoundKind::File && !m.baked_path().empty());
    for (int n = 1; n <= variants; ++n) add("v" + std::to_string(n), {SoundSlotKind::Variant, n}, true);
    const auto key_of = [](const SoundSlot& s) -> std::string {
        if (s.kind == SoundSlotKind::Before) return "before";
        if (s.kind == SoundSlotKind::Baked) return "baked";
        if (s.kind == SoundSlotKind::Variant) return "v" + std::to_string(s.variant);
        return "current";
    };
    const auto row = [&](const char* id, const Text& name, SoundSlot& slot, const char* list, const Text& play,
                         int which, const char* playName) {
        ui.row(id, wrapping_row());
        note(ui, "label", name);
        toolui::DropDownProps props;
        props.name = name;
        props.options = slots;
        props.revision = static_cast<std::uint64_t>(slots.size()) * 2 + (before ? 1u : 0u);
        props.value = key_of(slot);
        props.layout.width = 150.0f;
        lists_.emplace_back(std::string(list) + ":", ui.child_id("slot.list"));
        node(list, ui.child_id("slot"));
        const toolui::DropDownResult r = toolui::drop_down(ui, "slot", props);
        if (r.changed && !r.value.empty()) {
            if (r.value == "before")
                slot = {SoundSlotKind::Before, 0};
            else if (r.value == "baked")
                slot = {SoundSlotKind::Baked, 0};
            else if (r.value == "current")
                slot = {SoundSlotKind::Current, 0};
            else
                slot = {SoundSlotKind::Variant, std::atoi(r.value.c_str() + 1)};
            ui.invalidate();
        }
        toolui::ButtonProps button;
        button.name = play;
        button.style = toolui::ButtonStyle::Toggle;
        button.on = heard_ == which;
        node(playName, ui.child_id("play"));
        if (toolui::button(ui, "play", button).clicked) {
            play_slot(host, which);
            ui.invalidate();
        }
        ui.close();
    };
    row("slot-a", "editor.sound.slotA"_k, slotA_, "snd:slot_a", "editor.sound.playA"_k, 1, "snd:ab_a");
    row("slot-b", "editor.sound.slotB"_k, slotB_, "snd:slot_b", "editor.sound.playB"_k, 2, "snd:ab_b");
    ui.row("ab-options", wrapping_row());
    toolui::ButtonProps swap;
    swap.name = "editor.sound.swap"_k;
    node("snd:ab_swap", ui.child_id("swap"));
    if (toolui::button(ui, "swap", swap).clicked) {
        std::swap(slotA_, slotB_);
        ui.invalidate();
    }
    toolui::CheckboxProps level;
    level.name = "editor.sound.level"_k;
    level.value = levelMatch_ ? toolui::CheckState::On : toolui::CheckState::Off;
    level.tooltip = "editor.sound.levelTip"_k;
    node("snd:level", ui.child_id("level"));
    const toolui::CheckResult checked = toolui::checkbox(ui, "level", level);
    if (checked.changed) {
        levelMatch_ = checked.checked;
        ui.invalidate();
    }
    ui.close();
    const SoundRenderPtr a = m.slot(slotA_), b = m.slot(slotB_);
    if (!a || !b) {
        note(ui, "compare", "editor.sound.compareNone"_k, false, true);
        return;
    }
    Json args{{"al", one_decimal(a->lufs)},
              {"ap", one_decimal(a->peakDb)},
              {"bl", one_decimal(b->lufs)},
              {"bp", one_decimal(b->peakDb)}};
    if (levelMatch_) {
        const auto gain = sound_level_match(a->lufs, b->lufs);
        args["ga"] = std::format("{:+.1f}", gain.first);
        args["gb"] = std::format("{:+.1f}", gain.second);
        note(ui, "compare", Text("editor.sound.compareMatch"_k, std::move(args)), false, true);
    } else {
        note(ui, "compare", Text("editor.sound.compare"_k, std::move(args)), false, true);
    }
}

void SoundPanel::declare_variants(toolui::Ui& ui, const SoundHost& host) {
    SoundModel& m = *host.model;
    toolui::heading(ui, "variants-title", {.text = "editor.sound.variants"_k});
    const SoundVariantInfo info = m.variations();
    if (info.count <= 0) {
        note(ui, "none", "editor.sound.noVariants"_k, false, true);
        return;
    }
    note(ui, "summary",
         Text("editor.sound.variantSummary"_k, Json{{"count", info.count},
                                                    {"seed", std::to_string(info.seed)},
                                                    {"pitch", std::format("{:.0f}", info.pitchCents)},
                                                    {"length", std::format("{:.0f}", info.lengthFraction * 100.0)},
                                                    {"gain", one_decimal(info.gainDb)},
                                                    {"filter", std::format("{:.2f}", info.filterOctaves)}}),
         false, true);
    for (int n = 1; n <= std::min(info.count, kMaxVariantRows); ++n) {
        const std::string base = "snd:variant:" + std::to_string(n);
        ui.row("variant." + std::to_string(n), wrapping_row());
        const auto button = [&](std::string_view id, const std::string& name, const Text& label) {
            toolui::ButtonProps props;
            props.name = label;
            node(name, ui.child_id(id));
            const bool clicked = toolui::button(ui, id, props).clicked;
            if (clicked) ui.invalidate();
            return clicked;
        };
        note(ui, "label", Text("editor.sound.variant"_k, Json{{"n", n}}));
        if (button("play", base, "editor.sound.playVariant"_k)) {
            slotA_ = {SoundSlotKind::Variant, n};
            play_slot(host, 1);
        }
        if (button("a", base + ":a", "editor.sound.toA"_k)) slotA_ = {SoundSlotKind::Variant, n};
        if (button("b", base + ":b", "editor.sound.toB"_k)) slotB_ = {SoundSlotKind::Variant, n};
        ui.close();
    }
    if (info.count > kMaxVariantRows)
        note(ui, "more", Text("editor.sound.moreVariants"_k, Json{{"n", info.count - kMaxVariantRows}}));
}

void SoundPanel::declare_presets(toolui::Ui& ui, const SoundHost& host) {
    SoundModel& m = *host.model;
    const Text reason = "editor.sound.stopFirst"_k;
    toolui::heading(ui, "presets-title", {.text = "editor.sound.presets"_k});
    std::vector<toolui::DropOption> presets;
    for (const SfxPresetInfo& p : sfx_presets()) {
        presets.push_back(option(p.name, literal_text(p.name)));
        presets.back().tooltip = literal_text(p.what);
    }
    ui.row("preset", wrapping_row());
    note(ui, "label", "editor.sound.preset"_k);
    toolui::DropDownProps props;
    props.name = "editor.sound.preset"_k;
    props.options = presets;
    props.revision = 1;
    props.value = preset_;
    props.enabled = host.canEdit;
    props.reason = reason;
    props.layout.width = 160.0f;
    lists_.emplace_back("snd:preset:", ui.child_id("pick.list"));
    node("snd:preset", ui.child_id("pick"));
    const toolui::DropDownResult picked = toolui::drop_down(ui, "pick", props);
    if (picked.changed) {
        preset_ = picked.value;
        ui.invalidate();
    }
    toolui::ButtonProps apply;
    apply.name = "editor.sound.replacePatch"_k;
    apply.tooltip = "editor.sound.replaceTip"_k;
    apply.enabled = host.canEdit && !preset_.empty();
    apply.reason = host.canEdit ? Text("editor.sound.pickPreset"_k) : reason;
    node("snd:preset:apply", ui.child_id("apply"));
    const bool replace = toolui::button(ui, "apply", apply).clicked;
    toolui::ButtonProps family;
    family.name = "editor.sound.family"_k;
    family.tooltip = Text("editor.sound.familyTip"_k, Json{{"dir", m.family_dir()}});
    family.enabled = host.canEdit;
    family.reason = reason;
    node("snd:family", ui.child_id("family"));
    const bool make = toolui::button(ui, "family", family).clicked;
    ui.close();
    if (replace) {
        host.edited(m.apply_preset(preset_));
        ui.invalidate();
    }
    if (make) {
        const SoundEditOutcome out = m.make_family("ui");
        host.edited(out);
        if (out.ok)
            host.notify(toolui::Text("editor.sound.say.aFamilyOfSoundsIs"_k, Json{{"familyDir", m.family_dir()}}), 0);
        ui.invalidate();
    }
}

// ---- The panel -------------------------------------------------------------------------------------------------------

void SoundPanel::declare(toolui::Ui& ui, const SoundHost& host) {
    nodes_.clear();
    lists_.clear();
    host_ = &host;
    rootId_ = ui.child_id("sound");
    toolui::NodeDesc root;
    root.kind = "soundPanel";
    root.role = toolui::Role::Group;
    root.name = "editor.sound.sound"_k;
    root.layout.grow = 1.0f;
    root.layout.minWidth = root.layout.minHeight = 0.0f;
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.focus = true;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    if (wantsFocus_) {
        ui.set_focus(rootId_);
        wantsFocus_ = false;
    }
    ui.open("sound", root);
    const std::string& focus = ui.focus();
    focused_ = focus == rootId_ ||
               (focus.size() > rootId_.size() && focus.starts_with(rootId_) && focus[rootId_.size()] == '/');
    const auto look = [&] {
        SoundModel* m = host.model;
        current_ = m && m->is_open() && m->valid() ? m->current() : nullptr;
        ghost_ = current_ ? m->loop_ghost() : nullptr;
        loopPoints_ = current_ ? m->loop_seconds() : std::nullopt;
        editLoop_ = current_ && m->kind() == SoundKind::Document && m->loop_step() >= 0 && host.canEdit;
        previewing_ = current_ && (m->macro_previewing() || m->field_previewing());
    };
    look();

    declare_toolbar(ui, host);
    look();  // another file may have been picked
    SoundModel* m = host.model;
    if (!m || !m->is_open()) {
        note(ui, "help", "editor.sound.openHelp"_k, false, true);
        if (!openError_.empty()) note(ui, "open-error", literal_text(openError_), true, true);
    } else if (!m->valid()) {
        note(ui, "broken", "editor.sound.broken"_k, false, true);
        note(ui, "error", literal_text(m->error()), true, true);
        note(ui, "hint", "editor.sound.brokenHint"_k, false, true);
    } else {
        if (!host.canEdit) note(ui, "running", "editor.sound.gameRuns"_k, false, true);
        declare_transport(ui, host);
        declare_wave(ui, host);
        declare_spectrogram(ui, host);
        declare_measures(ui, host);

        // Read again while a preview changes the values, and once after it: a cancelled one leaves the revision as it was.
        const bool trying = m->field_previewing() || m->macro_previewing();
        if (fieldsRevision_ != m->doc_revision() || trying || fieldsTried_) {
            fields_.clear();
            fieldsRevision_ = m->doc_revision();
        }
        fieldsTried_ = trying;
        toolui::Layout split;
        split.direction = toolui::Direction::Row;
        split.gap = toolui::Space::X12;
        split.grow = 1.0f;
        split.minHeight = 150.0f;
        ui.row("columns", split);
        toolui::ScrollAreaProps left;
        left.name = m->kind() == SoundKind::Document ? Text("editor.sound.document"_k) : Text("editor.sound.patch"_k);
        left.layout.grow = 1.2f;
        left.layout.width = 0.0f;
        left.layout.minWidth = 0.0f;
        toolui::scroll_area(ui, "left", left, [&] {
            if (m->kind() == SoundKind::Patch) {
                declare_macros(ui, host);
                toolui::heading(ui, "patch-title", {.text = "editor.sound.patch"_k});
                declare_fields(ui, host, "", true);
            } else if (m->kind() == SoundKind::Document) {
                declare_chain(ui, host);
            } else {
                note(ui, "plain", "editor.sound.plain"_k, false, true);
                note(ui, "plain-hint", "editor.sound.plainHint"_k, false, true);
                toolui::ButtonProps make;
                make.name = "editor.sound.makeDocument"_k;
                make.tooltip = "editor.sound.makeDocumentTip"_k;
                make.enabled = host.canEdit;
                make.reason = "editor.sound.stopFirst"_k;
                node("snd:make_doc", ui.child_id("make"));
                if (toolui::button(ui, "make", make).clicked) {
                    const SoundEditOutcome out = m->make_document();
                    host.edited(out);
                    if (out.ok) {
                        fit_ = true;
                        host.notify(toolui::Text("editor.sound.say.createdItBakesTo"_k,
                                                 Json{{"path", m->path()}, {"bakedPath", m->baked_path()}}),
                                    0);
                    }
                    ui.invalidate();
                }
            }
        });
        toolui::ScrollAreaProps right;
        right.name = "editor.sound.ab"_k;
        right.layout.grow = 1.0f;
        right.layout.width = 0.0f;
        right.layout.minWidth = 0.0f;
        toolui::scroll_area(ui, "right", right, [&] {
            declare_ab(ui, host);
            if (m->kind() == SoundKind::Patch) {
                declare_variants(ui, host);
                declare_presets(ui, host);
            }
        });
        ui.close();
    }
    ui.close();
    host_ = nullptr;
}

}  // namespace fa::editor
