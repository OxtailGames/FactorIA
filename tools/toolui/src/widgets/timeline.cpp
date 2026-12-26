// timeline_view(): fa/toolui/widgets/timeline.h. A canvas_view() whose x is seconds and whose y is logical units down the
// tracks; the ruler and the column of names are drawn over it, and the canvas is told they cover it.
#include <algorithm>
#include <cmath>
#include <unordered_map>
#include <utility>

#include "canvas_core.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/timeline.h"
#include "widget.h"

namespace fa::toolui {

namespace {

using canvasui::Stamp;

constexpr double kClipTop = 2.0, kClipHeight = kTimelineRow - 4.0;
constexpr float kEdgePixels = 6.0f;  // logical units from an end of a clip that trim it
constexpr float kSnapPixels = 6.0f;
constexpr double kMinZoom = 0.01, kMaxZoom = 10000.0;  // logical units per second
constexpr float kPad = 8.0f;                           // logical units before the time 0
constexpr std::size_t kSnapLooks = 4096;               // targets looked at around one time

struct Clip {
    TimelineClip clip;
    std::uint32_t track = 0;
};

// What was read from the model: made again when its revision changes.
struct Data {
    std::vector<TimelineTrack> tracks;
    std::vector<Clip> clips;                              // by track, then start
    std::vector<std::uint32_t> first;                     // of each track in clips, and the end
    std::vector<TimelineMarker> markers;                  // by time
    std::vector<std::pair<double, std::uint32_t>> edges;  // the ends of every clip, sorted
    std::unordered_map<std::string_view, std::uint32_t> byKey;
    double duration = 0.0;
    double last = 0.0;                  // the latest end of anything
    std::size_t over = 0;               // the tracks the model has, when they are more than are shown
    bool doubled = false, cut = false;  // a clip was left out for its key; for being one too many

    std::optional<std::uint32_t> find(std::string_view key) const {
        const auto it = byKey.find(key);
        if (it == byKey.end()) return std::nullopt;
        return it->second;
    }
};

double time_clean(double v) { return std::max(0.0, canvas_clean(v)); }

struct Trim {
    std::string key;
    bool right = false;
    double start0 = 0.0, length0 = 0.0, pressX = 0.0;
    double start = 0.0, length = 0.0;
    bool moved = false;
};

class TimelineCanvas final : public CanvasModel, public CanvasTool {
public:
    // Set by every build.
    Ui* ui = nullptr;
    const TimelineModel* model = nullptr;
    CanvasView* view = nullptr;
    Selection* selection = nullptr;
    TimelineViewResult* out = nullptr;
    std::string id;
    Vec2 size;  // pixels
    float scale = 1.0f, names = 140.0f;
    double playhead = 0.0, fps = 0.0;
    bool snap = true, enabled = true;

    std::shared_ptr<const Data> data = std::make_shared<Data>();
    // A move on its way.
    bool moving = false;
    std::vector<std::string> movingKeys;
    std::vector<std::uint32_t> movingItems;  // rising
    double moveSeconds = 0.0;
    int moveTracks = 0;
    std::optional<std::pair<std::string, Text>> refusal;  // of where the move is: the clip and why
    bool asked = false;                                   // of these items, rows and model
    std::optional<Trim> trim;
    bool trimOver = false;
    bool scrubbing = false;

    bool sync(const TimelineModel* m) {
        const bool same = m == readFrom_ && (!m || (!life_.expired() && m->revision() == revision_));
        if (same) return false;
        readFrom_ = m;
        life_ = m ? m->watch() : std::weak_ptr<const void>{};
        revision_ = m ? m->revision() : 0;
        data = read(m);
        ++generation_;
        asked = false;
        movingItems.clear();
        for (const std::string& k : movingKeys)
            if (const auto i = data->find(k)) movingItems.push_back(*i);
        std::sort(movingItems.begin(), movingItems.end());
        return true;
    }

    CanvasTransform transform() const { return canvas_transform(*view, size, scale); }
    double px_per_second() const { return std::abs(transform().sx); }
    float names_px() const { return names * scale; }
    float ruler_px() const { return kTimelineRuler * scale; }
    double frame() const { return fps > 0.0 ? 1.0 / fps : 0.0; }
    std::optional<std::size_t> row_at(double y) const {
        if (!(y >= 0.0) || y >= double(data->tracks.size()) * kTimelineRow) return std::nullopt;
        return std::size_t(y / kTimelineRow);
    }
    static CanvasRect rect_of(std::uint32_t track, double start, double length) {
        return {start, double(track) * kTimelineRow + kClipTop, length, kClipHeight};
    }

    // The time `v` lands on: the nearest end, marker or the playhead within a few pixels, else a frame.
    double snapped(double v, bool withPlayhead, std::optional<double>* guide) const {
        if (const auto target = nearest(v, withPlayhead)) {
            if (guide) *guide = *target;
            return *target;
        }
        return fps > 0.0 ? std::round(v * fps) / fps : v;
    }
    std::optional<double> nearest(double v, bool withPlayhead) const {
        if (!snap) return std::nullopt;
        const double tolerance = double(kSnapPixels * scale) / px_per_second();
        std::optional<double> best;
        const auto consider = [&](double t) {
            if (std::abs(t - v) <= tolerance && (!best || std::abs(t - v) < std::abs(*best - v))) best = t;
        };
        auto edge = std::lower_bound(data->edges.begin(), data->edges.end(), std::pair{v - tolerance, 0u});
        for (std::size_t n = 0; edge != data->edges.end() && edge->first <= v + tolerance && n < kSnapLooks;
             ++edge, ++n)
            if (!std::binary_search(movingItems.begin(), movingItems.end(), edge->second) &&
                !(trim && data->clips[edge->second].clip.key == trim->key))
                consider(edge->first);
        auto marker = std::lower_bound(data->markers.begin(), data->markers.end(), v - tolerance,
                                       [](const TimelineMarker& m, double t) { return m.time < t; });
        for (std::size_t n = 0; marker != data->markers.end() && marker->time <= v + tolerance && n < kSnapLooks;
             ++marker, ++n)
            consider(marker->time);
        consider(0.0);
        consider(data->duration);
        if (withPlayhead) consider(playhead);
        return best;
    }

    // Keeps a move inside the timeline: nothing before 0, no row past the first or the last.
    void settle(double& seconds, int& tracks, double earliest, std::size_t top, std::size_t bottom) const {
        seconds = std::max(seconds, -earliest);
        const int most = int(data->tracks.size()) - 1 - int(bottom);
        tracks = std::clamp(tracks, -int(top), std::max(0, most));
    }
    // The first clip that would not go to where the move takes it, and why.
    std::optional<std::pair<std::string, Text>> refused(const std::vector<std::uint32_t>& items, int tracks) const {
        if (tracks == 0 || !model) return std::nullopt;
        for (const std::uint32_t i : items) {
            const Clip& c = data->clips[i];
            // (The host may have moved a clip since the drag began.)
            const std::size_t to = std::size_t(std::clamp(int(c.track) + tracks, 0, int(data->tracks.size()) - 1));
            if (auto why = model->refuses(c.clip.key, data->tracks[to].key)) return std::pair{c.clip.key, *why};
        }
        return std::nullopt;
    }

    CanvasPoint snap_move(std::span<const std::uint32_t> items, const CanvasRect& from, CanvasPoint delta, bool free,
                          std::optional<double>& guide) {
        if (items.empty()) return {};
        moving = true;
        // (The keys are copied when what is moved changes, not at every movement of the pointer.)
        if (movingKeys.size() != items.size() ||
            !std::equal(items.begin(), items.end(), movingItems.begin(), movingItems.end())) {
            movingItems.assign(items.begin(), items.end());
            movingKeys.clear();
            for (const std::uint32_t i : items) movingKeys.push_back(data->clips[i].clip.key);
            asked = false;
        }
        double seconds = delta.x;
        if (!free) {
            // Either end of what is moved may land on something; the nearer wins. Else its start lands on a frame.
            const auto left = nearest(from.x + seconds, true), right = nearest(from.right() + seconds, true);
            const double a = left ? *left - (from.x + seconds) : kCanvasLimit;
            const double b = right ? *right - (from.right() + seconds) : kCanvasLimit;
            if (left && std::abs(a) <= std::abs(b)) {
                seconds += a;
                guide = *left;
            } else if (right) {
                seconds += b;
                guide = *right;
            } else if (fps > 0.0) {
                seconds = std::round((from.x + seconds) * fps) / fps - from.x;
            }
        }
        const std::size_t top = std::size_t(std::max(0.0, from.y / kTimelineRow));
        const std::size_t bottom = std::size_t(std::max(0.0, from.bottom() / kTimelineRow));
        int tracks = int(
            std::clamp(std::round(delta.y / kTimelineRow), -double(kMaxTimelineTracks), double(kMaxTimelineTracks)));
        settle(seconds, tracks, from.x, top, bottom);
        if (!asked || tracks != moveTracks) {
            refusal = refused(movingItems, tracks);
            asked = true;
        }
        moveSeconds = seconds;
        moveTracks = tracks;
        return {seconds, double(tracks) * kTimelineRow};
    }

    void stop_move() {
        moving = false;
        movingKeys.clear();
        movingItems.clear();
        moveSeconds = 0.0;
        moveTracks = 0;
        refusal.reset();
        asked = false;
    }

    void seek(double time, bool land) {
        time = std::clamp(land ? snapped(time, false, nullptr) : time, 0.0, std::max(data->duration, data->last));
        if (time != playhead || !out->seek) out->seek = time;
        playhead = time;
    }

    // ---- CanvasModel ----------------------------------------------------------------------------------------------
    std::size_t count() const override { return data->clips.size(); }
    std::string key(std::size_t i) const override { return data->clips[i].clip.key; }
    CanvasRect rect(std::size_t i) const override {
        const Clip& c = data->clips[i];
        return rect_of(c.track, c.clip.start, c.clip.length);
    }
    std::string name(std::size_t i) const override {
        const TimelineClip& c = data->clips[i].clip;
        return c.name.empty() ? c.key : c.name;
    }
    std::uint64_t revision() const override { return generation_; }
    float min_size(std::size_t i) const override { return data->clips[i].clip.length > 0.0 ? 4.0f : 12.0f; }
    bool movable(std::size_t i) const override { return data->clips[i].clip.movable; }

    void draw(std::size_t i, CanvasPainter& painter, const CanvasItemState& state) const override {
        if (std::binary_search(movingItems.begin(), movingItems.end(), std::uint32_t(i))) return;
        const Clip& c = data->clips[i];
        if (trim && c.clip.key == trim->key) return;
        const Rect r = painter.transform().to_px(rect(i));
        // Of the clips thinner than a pixel, one per pixel of a row.
        if (r.w < 1.0f && !state.selected && !state.cursor) {
            if (c.track == drawnTrack_ && r.x < drawnTo_) return;
        }
        drawnTrack_ = c.track;
        drawnTo_ = r.x + std::max(r.w, painter.scale() * 2.0f);
        draw_clip(painter, c.clip, rect(i), state, false);
    }

    void draw_clip(CanvasPainter& painter, const TimelineClip& clip, const CanvasRect& where,
                   const CanvasItemState& state, bool refusedHere) const {
        const Theme& theme = painter.theme();
        const float unit = painter.scale();
        Rect r = painter.transform().to_px(where);
        const ColorRole fill = state.selected ? ColorRole::Selected : state.hot ? ColorRole::Hover : ColorRole::Raised;
        const ColorRole edge = refusedHere ? ColorRole::Danger : ColorRole::LineStrong;
        const float line = refusedHere ? 2.0f : 1.0f;
        const float radius = theme.radius(Radius::Small);
        if (clip.length <= 0.0) {
            const Vec2 middle{r.x, r.y + r.h * 0.5f};
            painter.px_dot(middle, 5.0f, painter.color(refusedHere ? ColorRole::Danger : ColorRole::TextDim));
            painter.px_dot(middle, 4.0f, painter.color(state.selected ? ColorRole::Selected : ColorRole::Raised));
            r = {r.x - 6.0f * unit, r.y, 12.0f * unit, r.h};
        } else {
            r.w = std::max(r.w, unit);
            painter.px_box(r, painter.color(fill), radius);
            if (r.w >= 4.0f * unit) painter.px_border(r, painter.color(edge), radius, line);
        }
        if (state.cursor) painter.px_border(r, painter.color(ColorRole::Focus), radius, theme.focusWidth);
        if (clip.length <= 0.0) return;
        // The name stays in sight while the start of its clip is under the names.
        const float left = std::max(r.x, names_px()) + 6.0f * unit;
        const float room = (std::min(r.x + r.w, size.x) - left) / unit - 6.0f;
        if (room < 16.0f) return;
        CanvasTextLook look;
        look.color = state.off ? ColorRole::TextOff : state.selected ? ColorRole::OnSelected : ColorRole::Text;
        look.maxWidth = room;
        painter.px_text({left, r.y + 3.0f * unit}, clip.name.empty() ? clip.key : clip.name, look);
    }

    // ---- What is under and over the clips -------------------------------------------------------------------------
    std::pair<std::size_t, std::size_t> rows() const {  // on screen: the first and the one past the last
        const CanvasTransform t = transform();
        const double from = t.to_canvas(Vec2{0.0f, ruler_px()}).y, to = t.to_canvas(Vec2{0.0f, size.y}).y;
        const std::size_t all = data->tracks.size();
        const std::size_t a = from > 0.0 ? std::min(all, std::size_t(from / kTimelineRow)) : 0;
        const std::size_t b = to > 0.0 ? std::min(all, std::size_t(std::ceil(to / kTimelineRow - 1.0e-3))) : 0;
        return {a, std::max(a, b)};
    }
    double ruler_step() const {
        const double step = canvas_grid_step(px_per_second(), 64.0 * double(scale), 0.0);
        return std::max(step, frame());
    }
    template <class Fn>
    void ticks(const Fn& fn) const {  // the pixel and the time of each line of the ruler
        const CanvasTransform t = transform();
        const double step = ruler_step();
        const double from = std::max(0.0, t.to_canvas(Vec2{names_px(), 0.0f}).x);
        const double to = t.to_canvas(Vec2{size.x, 0.0f}).x;
        const double start = std::floor(from / step);
        for (int k = 0; k < 2000 && (start + k) * step <= to; ++k) {
            const double time = (start + k) * step;
            fn(t.to_px(CanvasPoint{time, 0.0}).x, time, step);
        }
    }

    void underlay(CanvasPainter& painter) {
        drawnTrack_ = ~0u;
        const CanvasTransform& t = painter.transform();
        const float hair = 1.0f / painter.scale();
        const float end = t.to_px(CanvasPoint{data->duration, 0.0}).x;
        if (end < size.x)
            painter.px_box({std::max(0.0f, end), 0.0f, size.x - std::max(0.0f, end), size.y},
                           painter.color(ColorRole::Shadow, 0.12f));
        ticks([&](float x, double, double) {
            painter.px_line({x, ruler_px()}, {x, size.y}, painter.color(ColorRole::Line, 0.5f), hair);
        });
        const auto [a, b] = rows();
        for (std::size_t row = a; row < b; ++row) {
            const float y = t.to_px(CanvasPoint{0.0, double(row + 1) * kTimelineRow}).y;
            painter.px_line({0.0f, y}, {size.x, y}, painter.color(ColorRole::Line), hair);
        }
    }

    void overlay(CanvasPainter& painter) {
        const CanvasTransform& t = painter.transform();
        const float unit = painter.scale(), hair = 1.0f / unit;
        // What is on its way.
        std::size_t drawn = 0;
        CanvasItemState state;
        state.selected = true;
        for (const std::uint32_t i : movingItems) {
            const Clip& c = data->clips[i];
            const int row = std::clamp(int(c.track) + moveTracks, 0, int(data->tracks.size()) - 1);
            const CanvasRect r = rect_of(std::uint32_t(row), c.clip.start + moveSeconds, c.clip.length);
            if (!painter.visible(r)) continue;
            draw_clip(painter, c.clip, r, state, refusal && refusal->first == c.clip.key);
            if (++drawn >= 2000) break;
        }
        if (trim) {
            if (const auto i = data->find(trim->key)) {
                const Clip& c = data->clips[*i];
                draw_clip(painter, c.clip, rect_of(c.track, trim->start, trim->length), state, false);
            }
        }

        const float at = t.to_px(CanvasPoint{playhead, 0.0}).x;
        if (at >= names_px() && at <= size.x)
            painter.px_line({at, ruler_px()}, {at, size.y}, painter.color(ColorRole::Text), 1.0f);

        // The ruler.
        painter.px_box({0.0f, 0.0f, size.x, ruler_px()}, painter.color(ColorRole::Surface));
        CanvasTextLook dim;
        dim.color = ColorRole::TextDim;
        ticks([&](float x, double time, double step) {
            if (x < names_px()) return;
            painter.px_line({x, ruler_px() - 6.0f * unit}, {x, ruler_px()}, painter.color(ColorRole::LineStrong), hair);
            painter.px_text({x + 3.0f * unit, 3.0f * unit}, canvas_tick_label(time, step), dim);
        });
        const double seen = t.to_canvas(Vec2{names_px() - 100.0f * unit, 0.0f}).x;
        const double to = t.to_canvas(Vec2{size.x, 0.0f}).x;
        auto marker = std::lower_bound(data->markers.begin(), data->markers.end(), seen,
                                       [](const TimelineMarker& m, double v) { return m.time < v; });
        float taken = -1.0e9f;  // where the name of the marker before ends
        for (std::size_t n = 0; marker != data->markers.end() && marker->time <= to && n < 500; ++marker, ++n) {
            const float x = t.to_px(CanvasPoint{marker->time, 0.0}).x;
            if (x < names_px()) continue;
            painter.px_line({x, 0.0f}, {x, ruler_px()}, painter.color(ColorRole::TextDim), hair);
            if (x < taken || marker->name.empty()) continue;
            CanvasTextLook look;
            look.maxWidth = 80.0f;
            const Vec2 wide = painter.measure(marker->name, look);
            const Rect back{x + 2.0f * unit, 2.0f * unit, wide.x + 4.0f * unit, wide.y};
            painter.px_box(back, painter.color(ColorRole::Surface));
            painter.px_text({x + 4.0f * unit, 2.0f * unit}, marker->name, look);
            taken = back.x + back.w;
        }
        if (at >= names_px() && at <= size.x) {
            painter.px_line({at, 0.0f}, {at, ruler_px()}, painter.color(ColorRole::Text), 1.0f);
            painter.px_dot({at, ruler_px() - 5.0f * unit}, 4.0f, painter.color(ColorRole::Text));
        }
        painter.px_line({0.0f, ruler_px()}, {size.x, ruler_px()}, painter.color(ColorRole::Line), hair);

        // The column of names. The rows wholly in sight have their widgets; a row under the ruler has its name painted.
        const float column = names_px();
        painter.px_box({0.0f, ruler_px(), column, size.y - ruler_px()}, painter.color(ColorRole::Surface));
        const auto [a, b] = rows();
        for (std::size_t row = a; row < b; ++row) {
            const float top = t.to_px(CanvasPoint{0.0, double(row) * kTimelineRow}).y;
            const float bottom = top + float(kTimelineRow) * unit;
            painter.px_line({0.0f, bottom}, {column, bottom}, painter.color(ColorRole::Line), hair);
            if (top >= ruler_px() - 0.5f || bottom <= ruler_px()) continue;
            CanvasTextLook look;
            look.maxWidth = names - 12.0f;
            painter.px_text({kPad * unit, top + 5.0f * unit}, data->tracks[row].name, look,
                            {0.0f, ruler_px(), column, size.y - ruler_px()});
        }
        painter.px_box({0.0f, 0.0f, column, ruler_px()}, painter.color(ColorRole::Surface));
        CanvasTextLook time;
        time.maxWidth = names - 12.0f;
        painter.px_text({kPad * unit, 4.0f * unit}, canvas_tick_label(playhead, 0.01), time);
        painter.px_line({0.0f, ruler_px()}, {column, ruler_px()}, painter.color(ColorRole::Line), hair);
        painter.px_line({column, 0.0f}, {column, size.y}, painter.color(ColorRole::LineStrong), hair);
    }

    // ---- CanvasTool -----------------------------------------------------------------------------------------------
    bool press(CanvasPoint at, std::uint8_t modifiers, int presses) override {
        const Vec2 px = transform().to_px(at);
        if (px.y < ruler_px()) {
            if (px.x >= names_px()) {
                scrubbing = true;
                out->seek.reset();
                seek(at.x, (modifiers & mods::kAlt) == 0);
            }
            return true;
        }
        if (px.x < names_px()) return true;
        const std::uint8_t primary = ui->input_settings().mac ? mods::kSuper : mods::kCtrl;
        if (presses != 1 || (modifiers & (mods::kShift | primary)) != 0) return false;
        const auto row = row_at(at.y);
        const double inRow = row ? at.y - double(*row) * kTimelineRow : 0.0;
        if (!row || inRow < kClipTop || inRow > kClipTop + kClipHeight) return false;
        // The end of a clip of this row under the pointer, the nearest one.
        const double pps = px_per_second(), reach = double(kEdgePixels * scale) / pps;
        std::optional<std::uint32_t> found;
        bool right = false;
        double away = reach;
        for (std::uint32_t i = data->first[*row]; i < data->first[*row + 1]; ++i) {
            const TimelineClip& c = data->clips[i].clip;
            if (!c.trimmable || c.length * pps < double(3.0f * kEdgePixels * scale)) continue;
            if (std::abs(at.x - c.start) <= away) found = i, right = false, away = std::abs(at.x - c.start);
            const double end = c.start + c.length;
            if (std::abs(at.x - end) <= away) found = i, right = true, away = std::abs(at.x - end);
        }
        if (!found) return false;
        const TimelineClip& c = data->clips[*found].clip;
        if (selection->keys.size() != 1 || !selection->contains(c.key)) selected = true;
        selection->select(c.key);
        trim = Trim{c.key, right, c.start, c.length, at.x, c.start, c.length, false};
        trimOver = false;
        return true;
    }

    void drag(CanvasPoint at, bool ended, bool cancelled) override {
        const bool land = (ui->response(id).held & mods::kAlt) == 0;
        if (scrubbing) {
            if (!cancelled) {
                const std::optional<double> before = out->seek;
                const double was = playhead;
                seek(at.x, land);
                if (!before && playhead == was) out->seek.reset();  // the pointer rests
            }
            if (ended || cancelled) scrubbing = false;
            return;
        }
        if (!trim) return;
        const auto i = data->find(trim->key);
        if (cancelled || !i) {
            trim.reset();
            return;
        }
        const double delta = at.x - trim->pressX;
        if (delta != 0.0 || trim->moved) {
            trim->moved = true;
            const double end0 = trim->start0 + trim->length0;
            const double least = fps > 0.0 ? 1.0 / fps : 0.001;
            double edge = (trim->right ? end0 : trim->start0) + delta;
            if (land) edge = snapped(edge, true, nullptr);
            if (trim->right) {
                trim->start = trim->start0;
                trim->length = std::max(edge, trim->start0 + least) - trim->start0;
            } else {
                trim->start = std::clamp(edge, 0.0, std::max(0.0, end0 - least));
                trim->length = end0 - trim->start;
            }
        }
        if (ended) {
            if (trim->moved && (trim->start != trim->start0 || trim->length != trim->length0))
                out->trim = TimelineTrim{trim->key, trim->start, trim->length};
            trimOver = true;  // drawn where it went until the host has had it
        }
    }

    bool first_key(const FieldInput& in) override {
        if (in.modifiers != 0 || (in.key != UiKey::Home && in.key != UiKey::End)) return false;
        const double to = in.key == UiKey::Home ? 0.0 : data->duration;
        out->seek = playhead = to;
        reveal_playhead();
        return true;
    }

    bool key(const FieldInput& in) override {
        const std::uint8_t primary = ui->input_settings().mac ? mods::kSuper : mods::kCtrl;
        const bool shift = (in.modifiers & mods::kShift) != 0;
        if (in.key == UiKey::Space && in.modifiers == 0) {
            out->playPause = true;
            return true;
        }
        if ((in.key == UiKey::Comma || in.key == UiKey::Period) && in.modifiers == 0) {
            const double step = fps > 0.0 ? 1.0 / fps : 0.1;
            double to = playhead + (in.key == UiKey::Comma ? -step : step);
            if (fps > 0.0) to = std::round(to * fps) / fps;
            seek(to, false);
            reveal_playhead();
            return true;
        }
        const bool across = in.key == UiKey::Left || in.key == UiKey::Right;
        if (!across && in.key != UiKey::Up && in.key != UiKey::Down) return false;
        if ((in.modifiers & (mods::kAlt | primary)) != 0 || moving) return false;
        std::vector<std::uint32_t> items;
        for (const std::string& k : selection->keys)
            if (const auto i = data->find(k))
                if (data->clips[*i].clip.movable) items.push_back(*i);
        if (items.empty()) return false;
        std::sort(items.begin(), items.end());
        double earliest = kCanvasLimit;
        for (const std::uint32_t i : items) earliest = std::min(earliest, data->clips[i].clip.start);
        double seconds = out->move ? out->move->seconds : 0.0;  // a key held down: several repeats in one build
        int tracks = out->move ? out->move->tracks : 0;
        if (across) {
            const double step = fps > 0.0 ? 1.0 / fps : canvas_grid_step(px_per_second(), 8.0 * double(scale), 0.0);
            seconds += (in.key == UiKey::Left ? -step : step) * (shift ? 10.0 : 1.0);
        } else {
            tracks += in.key == UiKey::Up ? -1 : 1;
        }
        settle(seconds, tracks, earliest, data->clips[items.front()].track, data->clips[items.back()].track);
        if (auto why = refused(items, tracks)) {
            out->refused = ui->strings().resolve(why->second);
            return true;
        }
        if (seconds == 0.0 && tracks == 0) {
            out->move.reset();
            return true;
        }
        TimelineMove move{{}, seconds, tracks};
        for (const std::uint32_t i : items) move.keys.push_back(data->clips[i].clip.key);
        out->move = std::move(move);
        return true;
    }

    std::uint64_t drawn() const override {
        Stamp s;
        s.add(playhead).add(fps).add(double(names)).add(generation_);
        s.add(std::uint64_t(movingItems.size())).add(moveSeconds).add(std::uint64_t(moveTracks + 100000));
        s.add(std::uint64_t(refusal ? 1 : 0));
        if (trim) s.add(trim->start).add(trim->length).add(trim->key);
        return s.value();
    }

    void reveal_playhead() const {
        const double pps = px_per_second() / double(scale);
        const double left = view->x + double(names) / pps, right = view->x + double(size.x / scale) / pps;
        if (playhead >= left && playhead <= right) return;
        view->x = playhead - (double(names) + (double(size.x / scale) - double(names)) * 0.5) / pps;
    }

    // Keeps the view on the timeline and answers what was asked of it.
    void constrain(CanvasView& v, Vec2 sizePx) {
        const double w = double(sizePx.x / scale), h = double(sizePx.y / scale);
        const double room = std::max(1.0, w - double(names) - 2.0 * double(kPad));
        if (v.request != CanvasRequest::None) {
            if (v.request == CanvasRequest::Actual) {
                v.zoomX = 100.0;
            } else {
                double from = 0.0, to = std::max(data->duration, data->last);
                if (v.request == CanvasRequest::FitSelection) {
                    double a = kCanvasLimit, b = 0.0;
                    for (const std::string& k : selection->keys)
                        if (const auto i = data->find(k)) {
                            const TimelineClip& c = data->clips[*i].clip;
                            a = std::min(a, c.start);
                            b = std::max(b, c.start + c.length);
                        }
                    if (b >= a) from = a, to = b;
                }
                v.zoomX = std::clamp(room / std::max(to - from, 0.1), kMinZoom, kMaxZoom);
                v.x = from - (double(names) + double(kPad)) / v.zoomX;
            }
            v.request = CanvasRequest::None;
        }
        v.zoomX = std::clamp(v.zoomX, kMinZoom, kMaxZoom);
        v.zoomY = 1.0;
        const double least = -(double(names) + double(kPad)) / v.zoomX;
        v.x = std::clamp(v.x, least, std::max(least, std::max(data->duration, data->last)));
        const double top = -double(kTimelineRuler);
        v.y = std::clamp(v.y, top, std::max(top, double(data->tracks.size()) * kTimelineRow - h));
    }

    bool selected = false;  // a press of the tool changed the selection

private:
    // Takes the clips of `gone` (rising) out, and says again where the others are.
    static void leave_out(Data& d, const std::vector<std::uint32_t>& gone) {
        d.doubled = true;
        d.byKey.clear();
        std::size_t kept = 0, next = 0, t = 0;
        for (std::size_t i = 0; i < d.clips.size(); ++i) {
            while (t + 1 < d.first.size() && d.first[t + 1] <= i) d.first[++t] -= std::uint32_t(next);
            if (next < gone.size() && gone[next] == i) {
                ++next;
                continue;
            }
            if (kept != i) d.clips[kept] = std::move(d.clips[i]);
            ++kept;
        }
        while (t + 1 < d.first.size()) d.first[++t] -= std::uint32_t(next);
        d.clips.resize(kept);
        for (std::uint32_t i = 0; i < d.clips.size(); ++i) d.byKey.emplace(d.clips[i].clip.key, i);
    }

    static std::shared_ptr<const Data> read(const TimelineModel* m) {
        auto d = std::make_shared<Data>();
        d->first.push_back(0);
        if (!m) return d;
        d->duration = time_clean(m->duration());
        const std::size_t tracks = std::min(m->track_count(), kMaxTimelineTracks);
        if (m->track_count() > tracks) d->over = m->track_count();
        d->tracks.reserve(tracks);
        std::size_t all = 0;
        for (std::size_t t = 0; t < tracks && all < kMaxTimelineClips; ++t)
            all += std::min(m->clip_count(t), kMaxTimelineClips);
        d->clips.reserve(std::min(all, kMaxTimelineClips));
        for (std::size_t t = 0; t < tracks; ++t) {
            d->tracks.push_back(m->track(t));
            const std::size_t from = d->clips.size();
            const std::size_t n = m->clip_count(t);
            for (std::size_t k = 0; k < n && !d->cut; ++k) {
                if (d->clips.size() >= kMaxTimelineClips) {
                    d->cut = true;
                    break;
                }
                TimelineClip c = m->clip(t, k);
                if (c.key.empty()) {
                    d->doubled = true;
                    continue;
                }
                c.start = time_clean(c.start);
                c.length = time_clean(c.length);
                d->last = std::max(d->last, c.start + c.length);
                d->clips.push_back({std::move(c), std::uint32_t(t)});
            }
            const auto earlier = [](const Clip& a, const Clip& b) { return a.clip.start < b.clip.start; };
            const auto mine = d->clips.begin() + std::ptrdiff_t(from);
            if (!std::is_sorted(mine, d->clips.end(), earlier)) std::stable_sort(mine, d->clips.end(), earlier);
            d->first.push_back(std::uint32_t(d->clips.size()));
        }
        d->byKey.reserve(d->clips.size());
        std::vector<std::uint32_t> twice;  // whose key another clip has
        for (std::uint32_t i = 0; i < d->clips.size(); ++i)
            if (!d->byKey.emplace(d->clips[i].clip.key, i).second) twice.push_back(i);
        if (!twice.empty()) leave_out(*d, twice);
        d->edges.reserve(d->clips.size() * 2);
        for (std::uint32_t i = 0; i < d->clips.size(); ++i) {
            const TimelineClip& c = d->clips[i].clip;
            d->edges.emplace_back(c.start, i);
            if (c.length > 0.0) d->edges.emplace_back(c.start + c.length, i);
        }
        std::sort(d->edges.begin(), d->edges.end());
        const std::size_t markers = std::min(m->marker_count(), kMaxTimelineMarkers);
        for (std::size_t k = 0; k < markers; ++k) {
            TimelineMarker marker = m->marker(k);
            marker.time = time_clean(marker.time);
            d->last = std::max(d->last, marker.time);
            d->markers.push_back(std::move(marker));
        }
        std::stable_sort(d->markers.begin(), d->markers.end(),
                         [](const TimelineMarker& a, const TimelineMarker& b) { return a.time < b.time; });
        return d;
    }

    const TimelineModel* readFrom_ = nullptr;
    std::weak_ptr<const void> life_;
    std::uint64_t revision_ = 0, generation_ = 0;
    mutable std::uint32_t drawnTrack_ = ~0u;
    mutable float drawnTo_ = 0.0f;
};

struct TimelineState {
    std::shared_ptr<TimelineCanvas> canvas;
    CanvasView view;
    Selection selection;
    std::optional<CanvasView> onNothing;  // the view of a timeline with no length: shown whole when it gets one
};

}  // namespace

TimelineViewResult timeline_view(Ui& ui, std::string_view key, const TimelineViewProps& props) {
    TimelineViewResult result;
    const std::string id = ui.child_id(key);
    TimelineState& state = ui.state<TimelineState>(id);
    if (!state.canvas) state.canvas = std::make_shared<TimelineCanvas>();
    TimelineCanvas& timeline = *state.canvas;
    CanvasView& view = props.view ? *props.view : state.view;
    Selection& selection = props.selection ? *props.selection : state.selection;
    const Rect last = ui.last_rect(id);

    timeline.ui = &ui;
    timeline.model = props.model;
    timeline.view = &view;
    timeline.selection = &selection;
    timeline.out = &result;
    timeline.id = id;
    timeline.size = {last.w, last.h};
    timeline.scale = ui.scale();
    timeline.names = std::isfinite(props.names) ? std::clamp(props.names, 40.0f, 600.0f) : 140.0f;
    if (!timeline.scrubbing || !ui.response(id).pressed) timeline.playhead = time_clean(props.playhead);
    timeline.fps = std::isfinite(props.fps) ? std::clamp(props.fps, 0.0, 1000.0) : 0.0;
    timeline.snap = props.snap;
    timeline.enabled = props.enabled;
    timeline.selected = false;
    if (timeline.sync(props.model)) ui.note_work(timeline.data->clips.size());
    // A view nobody has touched shows the whole timeline: as made it would hide the first track under the ruler and
    // give a second one pixel. One with no length yet (its clips are being loaded) is shown whole again when it has it.
    const bool nothing = !(std::max(timeline.data->duration, timeline.data->last) > 0.0);
    const bool made = view.x == 0.0 && view.y == 0.0 && view.zoomX == 1.0 && view.zoomY == 1.0;
    const bool waited = state.onNothing && state.onNothing->x == view.x && state.onNothing->zoomX == view.zoomX;
    if (view.request == CanvasRequest::None && (made || (waited && !nothing))) view.request = CanvasRequest::Fit;
    const bool fits = nothing && view.request == CanvasRequest::Fit;
    if (!nothing) state.onNothing.reset();
    // Told at every build that shows them.
    if (const Data& data = *timeline.data; data.over || data.doubled || data.cut) {
        const std::string name(key);
        if (data.over)
            ui.error(name + "-tracks",
                     "the timeline has " + std::to_string(data.over) + " tracks and shows the first " +
                         std::to_string(kMaxTimelineTracks),
                     "Give it a model of the tracks being looked at.");
        if (data.doubled)
            ui.error(name + "-keys", "a clip of the timeline has no key, or the key of another one, and is left out",
                     "Give every clip of every track its own key.");
        if (data.cut)
            ui.error(name + "-clips", "the timeline shows its first " + std::to_string(kMaxTimelineClips) + " clips",
                     "Give it a model of the tracks being looked at.");
    }

    CanvasViewProps canvas;
    canvas.name = props.name;
    canvas.model = &timeline;
    canvas.view = &view;
    canvas.selection = &selection;
    canvas.axes = CanvasAxes::X;
    canvas.limits.minZoomX = kMinZoom;
    canvas.limits.maxZoomX = kMaxZoom;
    canvas.grid = false;
    canvas.snapItems = false;
    canvas.wheelZooms = false;
    canvas.covered = {timeline.names, kTimelineRuler};
    canvas.tool = &timeline;
    canvas.constrain = [&](CanvasView& v, Vec2 sizePx) {
        timeline.size = sizePx;
        timeline.constrain(v, sizePx);
    };
    canvas.snapMove = [&](std::span<const std::uint32_t> items, const CanvasRect& from, CanvasPoint delta, bool free,
                          std::optional<double>& guide) { return timeline.snap_move(items, from, delta, free, guide); };
    canvas.underlay = [&](CanvasPainter& painter) { timeline.underlay(painter); };
    canvas.overlay = [&](CanvasPainter& painter) { timeline.overlay(painter); };
    canvas.drawRevision = 1;  // what they draw is told by the tool's drawn()
    if (props.accept) {
        canvas.accept = [&](const DragData& data, CanvasPoint at) {
            const Vec2 px = timeline.transform().to_px(at);
            const auto row = timeline.row_at(at.y);
            if (!row || px.x < timeline.names_px() || px.y < timeline.ruler_px()) return DropVerdict{};
            const std::string track = timeline.data->tracks[*row].key;
            return props.accept(data, std::max(0.0, at.x), track);
        };
    }
    if (timeline.data->tracks.empty()) canvas.placeholder = props.placeholder;
    canvas.tooltip = props.tooltip;
    canvas.enabled = props.enabled;
    canvas.reason = props.reason;
    canvas.shown = props.shown;
    canvas.layout = props.layout;
    canvas.content = [&](Ui& inside, const CanvasTransform& t) {
        if (!(timeline.size.x > 0.0f) || !(timeline.size.y > 0.0f)) return;
        // Kept: a header may change the host's timeline, and the next build reads it.
        const std::shared_ptr<const Data> held = timeline.data;
        const auto [a, b] = timeline.rows();
        for (std::size_t row = a; row < b; ++row) {
            const float top = t.to_px(CanvasPoint{0.0, double(row) * kTimelineRow}).y;
            if (top < timeline.ruler_px() - 0.5f) continue;
            const TimelineTrack& track = held->tracks[row];
            NodeDesc cell;
            cell.placed = Placed{{0.0f, top}, 1.0f};
            cell.layout.width = timeline.names;
            cell.layout.height = float(kTimelineRow);
            cell.layout.paddingX = Space::X8;
            cell.layout.justify = Justify::Center;
            inside.open("track-" + menus::escaped_key(track.key), cell);
            if (props.header) {
                props.header(inside, track.key);
            } else {
                LabelProps name;
                name.text = literal_text(track.name);
                name.font = FontStep::Small;
                label(inside, "name", name);
            }
            inside.close();
        }
    };

    const CanvasViewResult on = canvas_view(ui, key, canvas);
    if (fits && view.request == CanvasRequest::None) state.onNothing = view;
    static_cast<WidgetResult&>(result) =
        WidgetResult{on.clicked, on.changed || timeline.selected, false, false, on.hovered, on.focused, on.node};
    result.viewChanged = on.viewChanged;
    result.visible = on.visible;
    result.remove = on.remove;
    result.activated = on.activated;
    result.scrubbing = timeline.scrubbing;
    const Data& data = *timeline.data;
    const auto track_at = [&](double y) {
        const auto row = timeline.row_at(y);
        return row ? data.tracks[*row].key : std::string();
    };
    if (on.context) {
        result.context = on.context;
        result.contextTrack = track_at(on.context->at.y);
    }
    if (on.doubleClicked) {
        const std::string track = track_at(on.doubleClicked->y);
        if (!track.empty()) {
            result.doubleClicked = std::max(0.0, on.doubleClicked->x);
            result.doubleClickedTrack = track;
        }
    }
    if (on.dropped)
        result.dropped = TimelineDrop{on.dropped->data, std::max(0.0, on.dropped->at.x), track_at(on.dropped->at.y)};

    // ---- What is over ---------------------------------------------------------------------------------------------
    bool again = false;
    if (on.move && (on.move->ended || on.move->cancelled)) {
        if (on.move->ended && timeline.moving) {
            if (timeline.refusal)
                result.refused = ui.strings().resolve(timeline.refusal->second);
            else if (timeline.moveSeconds != 0.0 || timeline.moveTracks != 0)
                result.move = TimelineMove{timeline.movingKeys, timeline.moveSeconds, timeline.moveTracks};
        }
        timeline.stop_move();
        again = true;
    }
    if (timeline.trimOver) {
        timeline.trim.reset();
        timeline.trimOver = false;
        again = true;
    }
    if (again) ui.invalidate();  // the picture shows the move on its way; the host has it now
    timeline.out = nullptr;
    return result;
}

}  // namespace fa::toolui
