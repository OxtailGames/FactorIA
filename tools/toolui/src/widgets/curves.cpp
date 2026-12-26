// curve_editor(): the widget of fa/toolui/widgets/curves.h. The keys are items of a canvas (its selection, box, moves,
// keyboard and registry); the curves, the handles and the scaling box are this file's, as the canvas's tool.
#include <algorithm>
#include <array>
#include <cmath>
#include <memory>
#include <unordered_map>
#include <unordered_set>
#include <utility>

#include "canvas_core.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/curves.h"
#include "fa/toolui/widgets/fields.h"
#include "widget.h"

namespace fa::toolui {

std::string curve_key_name(std::string_view curve, std::uint32_t id) {
    std::string out(curve);
    out += ':';
    out += std::to_string(id);
    return out;
}

namespace {

using canvasui::Stamp;

constexpr double kMinZoomT = 0.001, kMaxZoomT = 1.0e6;
constexpr double kMinZoomV = 1.0e-6, kMaxZoomV = 1.0e6;
constexpr float kKeyHit = 10.0f;        // logical units: a key keeps this size to be pressed
constexpr float kHandleLength = 40.0f;  // of a tangent handle
constexpr float kHandleHit = 6.0f;
constexpr float kSamplePixels = 4.0f;  // a segment that is not a line is sampled this often
constexpr int kMostSamples = 256;      // of one segment
constexpr std::size_t kMostHandles = 64;
constexpr float kNearCurve = 8.0f;  // a double click this near a curve adds a key on it
constexpr float kSnapPixels = 16.0f;

double clean_slope(double v) { return canvas_clean(v); }

CurveKeyPoint clean(CurveKeyPoint p) {
    p.t = canvas_clean(p.t);
    p.value = canvas_clean(p.value);
    p.in = clean_slope(p.in);
    p.out = clean_slope(p.out);
    return p;
}

struct Item {
    std::uint32_t curve = 0;  // in `lines`
    CurveKeyPoint point;
    std::string name;  // curve_key_name
};

struct Line {
    CurveInfo info;
    std::size_t source = 0;  // in the model
    std::uint64_t revision = 0;
    std::size_t read = 0;  // the keys the model said it has
    double minTime = -kCanvasLimit, maxTime = kCanvasLimit, gap = 0.001;
    std::vector<std::uint32_t> order;  // its items, rising in t
    std::unordered_map<std::uint32_t, std::uint32_t> byId;
    bool dense = false;  // too many keys on screen to mark each of them
};

// What a gesture of the widget changes: the keys as they were and as they are now.
struct Change {
    std::vector<std::uint32_t> items;
    std::vector<CurveKeyState> before, now;

    void clear() {
        items.clear();
        before.clear();
        now.clear();
    }
};

enum class Gesture : std::uint8_t { None, Handle, Scale };

class CurveCanvas : public CanvasModel, public CanvasTool {
public:
    // Set at every build.
    Ui* ui = nullptr;
    const CurveEditorProps* props = nullptr;
    const CurveModel* model = nullptr;
    CanvasView* view = nullptr;
    Selection* selection = nullptr;
    CurveEditorResult* out = nullptr;
    std::string id;  // of the canvas node
    Vec2 size;       // pixels
    float scale = 1.0f;
    double fps = 0.0;

    std::vector<Item> items;
    std::vector<Line> lines;
    std::unordered_map<std::string_view, std::uint32_t> byName;  // views into items
    std::size_t over = 0;                                        // keys or curves left out
    bool doubled = false;

    Change change;        // of the gesture that goes on
    bool moving = false;  // a move of the canvas
    // ---- CanvasModel ------------------------------------------------------------------------------------------------
    std::size_t count() const override { return items.size(); }
    std::string key(std::size_t i) const override { return items[i].name; }
    CanvasRect rect(std::size_t i) const override { return {items[i].point.t, items[i].point.value, 0.0, 0.0}; }
    std::string name(std::size_t i) const override {
        const Item& item = items[i];
        return lines[item.curve].info.name + " " + canvas_tick_label(item.point.t, 0.001) + " = " +
               canvas_tick_label(item.point.value, 0.001);
    }
    std::uint64_t revision() const override { return revision_; }
    std::uint64_t moves() const override { return log_.count(); }
    bool moved_since(std::uint64_t since, std::vector<std::uint32_t>& into) const override {
        return log_.since(since, into);
    }
    float min_size(std::size_t) const override { return kKeyHit; }
    bool movable(std::size_t i) const override { return lines[items[i].curve].info.editable; }

    void draw(std::size_t i, CanvasPainter& painter, const CanvasItemState& state) const override {
        const Item& item = items[i];
        const Line& line = lines[item.curve];
        const bool marked = state.selected || state.hot || state.cursor || state.moving;
        if (line.dense && !marked) return;
        const Vec2 at = painter.transform().to_px(CanvasPoint{item.point.t, item.point.value});
        const float unit = painter.scale();
        const Color color =
            state.selected ? painter.color(ColorRole::Selected) : ink(painter, line, state.off ? 0.5f : 1.0f);
        const float r = (state.selected || state.hot ? 5.0f : 4.0f) * unit;
        switch (item.point.segment) {
            case CurveSegment::Linear: {
                const std::array<Vec2, 5> diamond{Vec2{at.x, at.y - r}, Vec2{at.x + r, at.y}, Vec2{at.x, at.y + r},
                                                  Vec2{at.x - r, at.y}, Vec2{at.x, at.y - r}};
                painter.px_path(diamond, color, 2.0f);
                break;
            }
            case CurveSegment::Step: painter.px_box({at.x - r, at.y - r, 2.0f * r, 2.0f * r}, color); break;
            default: painter.px_dot(at, r / unit, color); break;
        }
        if (state.cursor)
            painter.px_border(
                {at.x - r - 3.0f * unit, at.y - r - 3.0f * unit, 2.0f * r + 6.0f * unit, 2.0f * r + 6.0f * unit},
                painter.color(ColorRole::Focus), 0.0f, painter.theme().focusWidth);
    }

    // ---- Reading ----------------------------------------------------------------------------------------------------
    // Brings the items up to the model; returns how many keys it read.
    std::size_t sync() {
        const bool same = model == readFrom_ && (!model || !life_.expired()) &&
                          (!model || (model->revision() == setRevision_ && model->curve_count() == curves_));
        if (!same) return rebuild();
        if (!model) return 0;
        std::size_t work = 0;
        for (std::uint32_t c = 0; c < lines.size(); ++c) {
            Line& line = lines[c];
            const std::uint64_t now = model->curve_revision(line.source);
            if (now == line.revision) continue;
            line.revision = now;
            const std::size_t n = model->key_count(line.source);
            if (n != line.read || n != line.order.size()) return work + rebuild();
            std::vector<std::uint32_t>& order = scratch_;
            order.clear();
            for (std::size_t k = 0; k < n; ++k) {
                const CurveKeyPoint p = clean(model->key(line.source, k));
                const auto found = line.byId.find(p.id);
                if (found == line.byId.end()) return work + rebuild();
                Item& item = items[found->second];
                if (item.point.t != p.t || item.point.value != p.value) log_.add(found->second, items.size());
                item.point = p;
                order.push_back(found->second);
            }
            line.order = order;
            sort_line(line);
            limits(line);
            ++generation_;
            work += n;
        }
        return work;
    }

    // ---- The view ---------------------------------------------------------------------------------------------------
    float thick_px() const { return canvasui::ruler_size(ui->theme(), scale); }
    float wide_px() const { return std::round(thick_px() * 1.8f); }
    float strip_px() const {
        if (!props->strip) return 0.0f;
        const float h = std::isfinite(props->stripHeight) ? std::clamp(props->stripHeight, 0.0f, 200.0f) : 20.0f;
        return std::round(h * scale);
    }
    CanvasTransform transform() const { return canvas_transform(*view, size, scale, true); }

    // Everything the keys and the curves between them take, or only what is selected.
    std::optional<CanvasRect> bounds(bool selectedOnly) const {
        std::optional<CanvasRect> all;
        const auto take = [&](double t, double v) {
            const CanvasRect r{t, canvas_clean(v), 0.0, 0.0};
            all = all ? all->united(r) : r;
        };
        if (selectedOnly) {
            for (const std::string& k : selection->keys)
                if (const auto it = byName.find(k); it != byName.end())
                    take(items[it->second].point.t, items[it->second].point.value);
            return all;
        }
        std::vector<double> times, values;
        for (const Line& line : lines) {
            times.clear();
            for (std::size_t k = 0; k < line.order.size(); ++k) {
                const CurveKeyPoint& p = items[line.order[k]].point;
                take(p.t, p.value);
                // A bezier segment may go past its keys.
                if (k + 1 < line.order.size() && p.segment != CurveSegment::Linear && p.segment != CurveSegment::Step) {
                    const double next = items[line.order[k + 1]].point.t;
                    for (int s = 1; s < 8; ++s) times.push_back(p.t + (next - p.t) * (double(s) / 8.0));
                }
            }
            if (times.empty()) continue;
            values.assign(times.size(), 0.0);
            model->sample(line.source, times, values);
            for (std::size_t k = 0; k < times.size(); ++k) take(times[k], values[k]);
        }
        return all;
    }

    void constrain(CanvasView& v, Vec2 sizePx) {
        size = sizePx;
        if (v.request == CanvasRequest::None) return;
        std::optional<CanvasRect> what;
        if (v.request == CanvasRequest::FitSelection) what = bounds(true);
        if (!what) what = bounds(false);
        if (!what) what = CanvasRect{0.0, 0.0, 1.0, 1.0};
        // One key, or keys at one value, take a unit of room around them.
        if (!(what->w > 0.0)) what->x -= 0.5, what->w = 1.0;
        if (!(what->h > 0.0)) what->y -= 0.5, what->h = 1.0;
        const Vec2 covered{wide_px(), thick_px() + strip_px()};
        const Vec2 room{std::max(1.0f, sizePx.x - covered.x), std::max(1.0f, sizePx.y - covered.y)};
        canvas_fit(v, what, room, scale, true, CanvasAxes::Both, zoom_limits(), 16.0f);
        // Fitted to what the rulers leave: with y up the bottom stays, and x moves past the ruler of values.
        v.x -= double(covered.x / scale) / v.zoomX;
        v.request = CanvasRequest::None;
    }

    static CanvasLimits zoom_limits() {
        CanvasLimits l;
        l.minZoomX = kMinZoomT;
        l.maxZoomX = kMaxZoomT;
        l.minZoomY = kMinZoomV;
        l.maxZoomY = kMaxZoomV;
        return l;
    }

    // ---- Drawing ----------------------------------------------------------------------------------------------------
    Color ink(const CanvasPainter& painter, const Line& line, float alpha) const {
        const int p = line.info.palette;
        if (p < 0 || p >= int(kSyntaxColors)) return painter.color(ColorRole::Text, alpha);
        Color c = painter.theme().syntax[std::size_t(p)];
        c.a = static_cast<decltype(c.a)>(float(c.a) * alpha);
        return c;
    }

    // The times at which curve `line` is asked for its value to draw what is seen of it, and the path through them.
    void curve_path(Line& line, const CanvasTransform& t, const CanvasRect& seen, std::vector<Vec2>& path) {
        path.clear();
        line.dense = false;
        const std::size_t n = line.order.size();
        if (n == 0) return;
        const auto time = [&](std::size_t k) { return items[line.order[k]].point.t; };
        const auto index_after = [&](double at) {
            return std::size_t(std::upper_bound(line.order.begin(), line.order.end(), at,
                                                [&](double a, std::uint32_t i) { return a < items[i].point.t; }) -
                               line.order.begin());
        };
        const double from = seen.x, to = seen.right();
        std::size_t first = index_after(from);
        first = first > 0 ? first - 1 : 0;
        const std::size_t last = std::min(index_after(to), n - 1);
        const double pps = std::abs(t.sx);
        line.dense = double(last - first + 1) > double(size.x) / double(8.0f * scale);

        if (double(last - first) > double(size.x) * 0.5) {
            // More keys than pixels: of each column of two pixels, the first, the least, the most and the last.
            double column = 0.0;
            float a = 0.0f, lo = 0.0f, hi = 0.0f, b = 0.0f, x = 0.0f;
            bool any = false;
            const auto flush = [&] {
                if (!any) return;
                for (const float y : {a, lo, hi, b}) path.push_back({x, y});
            };
            for (std::size_t k = first; k <= last; ++k) {
                const CurveKeyPoint& p = items[line.order[k]].point;
                const Vec2 px = t.to_px(CanvasPoint{p.t, p.value});
                const double here = std::floor(double(px.x) * 0.5);
                if (!any || here != column) {
                    flush();
                    column = here;
                    x = px.x;
                    a = lo = hi = b = px.y;
                    any = true;
                } else {
                    lo = std::min(lo, px.y);
                    hi = std::max(hi, px.y);
                    b = px.y;
                }
            }
            flush();
            return;
        }

        // Each point: a time to ask for, or (given) a key; `hold` repeats the value of the point before.
        times_.clear();
        const auto ask = [&](double at) { times_.push_back(at); };
        if (from < time(first)) ask(from);
        steps_.clear();
        for (std::size_t k = first; k <= last; ++k) {
            ask(time(k));
            if (k == last) break;
            const CurveSegment segment = items[line.order[k]].point.segment;
            const double a = time(k), b = time(k + 1);
            if (!(b > a)) continue;
            if (segment == CurveSegment::Step) {
                steps_.push_back(std::uint32_t(times_.size()));
                ask(a + (b - a) * 0.5);
            } else if (segment != CurveSegment::Linear) {
                const double lo = std::max(a, from), hi = std::min(b, to);
                if (!(hi > lo)) continue;
                const int cuts =
                    int(std::clamp((hi - lo) * pps / double(kSamplePixels * scale), 1.0, double(kMostSamples)));
                for (int s = 0; s <= cuts; ++s) {
                    const double at = lo + (hi - lo) * (double(s) / double(cuts));
                    if (at > a && at < b) ask(at);
                }
            }
        }
        if (to > time(last) && last + 1 == n) ask(to);
        values_.assign(times_.size(), 0.0);
        model->sample(line.source, times_, values_);
        std::size_t step = 0;
        for (std::size_t k = 0; k < times_.size(); ++k) {
            const Vec2 px = t.to_px(CanvasPoint{times_[k], canvas_clean(values_[k])});
            if (step < steps_.size() && steps_[step] == k) {
                // Flat across the whole segment, at the value the engine holds there, then up or down at its end.
                const float end = k + 1 < times_.size() ? t.to_px(CanvasPoint{times_[k + 1], 0.0}).x : px.x;
                path.push_back({path.empty() ? px.x : path.back().x, px.y});
                path.push_back({end, px.y});
                ++step;
                continue;
            }
            path.push_back(px);
        }
    }

    void underlay(CanvasPainter& painter) {
        const CanvasTransform& t = painter.transform();
        const CanvasRect seen = painter.visible();
        for (Line& line : lines) {
            curve_path(line, t, seen, path_);
            const Color color = ink(painter, line, line.info.editable && props->enabled ? 0.9f : 0.5f);
            for (std::size_t from = 0; from + 1 < path_.size(); from += DrawList::kMaxPathPoints - 1) {
                const std::size_t take = std::min(path_.size() - from, DrawList::kMaxPathPoints);
                painter.px_path(std::span<const Vec2>(path_).subspan(from, take), color, 1.5f);
            }
        }
    }

    bool has_slopes(std::uint32_t item, bool in) const {
        const Line& line = lines[items[item].curve];
        if (!in) {
            const CurveSegment s = items[item].point.segment;
            return s == CurveSegment::Bezier && line.order.back() != item;
        }
        // Arriving: of the segment the key before it starts.
        const std::uint32_t before = previous(item);
        return before != item && items[before].point.segment == CurveSegment::Bezier;
    }

    std::uint32_t previous(std::uint32_t item) const {
        const Line& line = lines[items[item].curve];
        auto it = std::lower_bound(line.order.begin(), line.order.end(), items[item].point.t,
                                   [&](std::uint32_t i, double at) { return items[i].point.t < at; });
        while (it != line.order.end() && *it != item) ++it;
        if (it == line.order.end() || it == line.order.begin()) return item;
        return *(it - 1);
    }

    // Where the end of a handle of a key is, in pixels.
    Vec2 handle_px(const CanvasTransform& t, std::uint32_t item, bool in) const {
        const CurveKeyPoint& p = items[item].point;
        const Vec2 at = t.to_px(CanvasPoint{p.t, p.value});
        double x = std::abs(t.sx), y = -(in ? p.in : p.out) * std::abs(t.sy);
        const double length = std::hypot(x, y);
        if (!(length > 0.0) || !std::isfinite(length))
            x = 0.0, y = y < 0.0 ? -1.0 : 1.0;
        else
            x /= length, y /= length;
        const float l = kHandleLength * scale * (in ? -1.0f : 1.0f);
        return {at.x + float(x) * l, at.y + float(y) * l};
    }

    // The items that are selected, in the order of the set.
    const std::vector<std::uint32_t>& picked() {
        picked_.clear();
        for (const std::string& k : selection->keys)
            if (const auto it = byName.find(k); it != byName.end()) picked_.push_back(it->second);
        return picked_;
    }

    // The box around several selected keys, with the handles that scale them: left, right, bottom, top.
    struct ScaleBox {
        CanvasRect keys;
        Rect px;
        std::array<Vec2, 4> at;
        std::array<bool, 4> there;
    };
    std::optional<ScaleBox> scale_box(const CanvasTransform& t) {
        std::size_t editable = 0;
        std::optional<CanvasRect> all;
        for (const std::uint32_t i : picked()) {
            if (!movable(i)) continue;
            ++editable;
            all = all ? all->united(rect(i)) : rect(i);
        }
        if (editable < 2) return std::nullopt;
        ScaleBox box;
        box.keys = *all;
        box.px = t.to_px(*all);
        const float out_ = 10.0f * scale;
        box.px = {box.px.x - out_, box.px.y - out_, box.px.w + 2.0f * out_, box.px.h + 2.0f * out_};
        const float midX = box.px.x + box.px.w * 0.5f, midY = box.px.y + box.px.h * 0.5f;
        box.at = {Vec2{box.px.x, midY}, Vec2{box.px.x + box.px.w, midY}, Vec2{midX, box.px.y + box.px.h},
                  Vec2{midX, box.px.y}};
        box.there = {all->w > 0.0, all->w > 0.0, all->h > 0.0, all->h > 0.0};
        return box;
    }

    void overlay(CanvasPainter& painter) {
        const CanvasTransform& t = painter.transform();
        const float unit = painter.scale(), hair = 1.0f / unit;
        if (props->enabled) {
            std::size_t shown = 0;
            for (const std::uint32_t i : picked()) {
                if (!movable(i)) continue;
                const Vec2 at = t.to_px(CanvasPoint{items[i].point.t, items[i].point.value});
                if (at.x < -kHandleLength * unit || at.x > size.x + kHandleLength * unit) continue;
                if (shown == kMostHandles) break;
                ++shown;
                for (const bool in : {true, false}) {
                    if (!has_slopes(i, in)) continue;
                    const Vec2 end = handle_px(t, i, in);
                    painter.px_line(at, end, painter.color(ColorRole::TextDim), 1.0f);
                    painter.px_dot(end, 3.0f, painter.color(ColorRole::Selected));
                }
            }
            if (const auto box = scale_box(t)) {
                painter.px_border(box->px, painter.color(ColorRole::SelectedLine, 0.6f), 0.0f, hair);
                for (std::size_t k = 0; k < 4; ++k)
                    if (box->there[k])
                        painter.px_box(
                            {box->at[k].x - 3.0f * unit, box->at[k].y - 3.0f * unit, 6.0f * unit, 6.0f * unit},
                            painter.color(ColorRole::Selected));
            }
        }
        if (props->playhead && std::isfinite(*props->playhead)) {
            const float x = t.to_px(CanvasPoint{canvas_clean(*props->playhead), 0.0}).x;
            painter.px_line({x, 0.0f}, {x, size.y}, painter.color(ColorRole::TextDim), 1.0f);
        }
        if (props->strip && strip_px() > 0.0f) {
            const Rect area{wide_px(), thick_px(), std::max(0.0f, size.x - wide_px()), strip_px()};
            painter.px_box(area, painter.color(ColorRole::Sunken));
            props->strip(painter, area);
            painter.px_line({area.x, area.y + area.h}, {area.x + area.w, area.y + area.h},
                            painter.color(ColorRole::Line), hair);
        }
    }

    // ---- Changes ----------------------------------------------------------------------------------------------------
    // Takes the items of `which` as what a gesture changes, as they are now.
    void begin(const std::vector<std::uint32_t>& which) {
        change.clear();
        for (const std::uint32_t i : which) {
            const Item& item = items[i];
            if (!lines[item.curve].info.editable) continue;
            change.items.push_back(i);
            change.before.push_back({lines[item.curve].source, item.point});
        }
        change.now = change.before;
    }

    // False: the model changed under the gesture, and the items it holds are others.
    bool holds() const {
        for (std::size_t k = 0; k < change.items.size(); ++k) {
            const std::uint32_t i = change.items[k];
            if (i >= items.size() || items[i].point.id != change.before[k].key.id ||
                lines[items[i].curve].source != change.before[k].curve)
                return false;
        }
        return true;
    }

    void report(bool begins, bool ends, bool cancelled) {
        if (change.items.empty()) return;
        // A copy: the gesture ends, and what the host reads stays until the next build.
        reported_ = cancelled ? change.before : change.now;
        CurveEdit edit{begins, ends, cancelled, reported_};
        if (out->edit) edit.started = edit.started || out->edit->started;
        out->edit = edit;
    }

    // Keeps the changed keys of each curve apart from each other and from the rest, and inside its times: one that
    // lands on another goes on upwards.
    void separate() {
        const std::size_t n = change.items.size();
        sorted_.resize(n);
        for (std::size_t k = 0; k < n; ++k) sorted_[k] = std::uint32_t(k);
        std::sort(sorted_.begin(), sorted_.end(), [&](std::uint32_t a, std::uint32_t b) {
            const CurveKeyState &x = change.now[a], &y = change.now[b];
            if (x.curve != y.curve) return x.curve < y.curve;
            if (x.key.t != y.key.t) return x.key.t < y.key.t;
            return change.before[a].key.t < change.before[b].key.t;
        });
        changed_.assign(items.size(), 0);
        for (const std::uint32_t i : change.items) changed_[i] = 1;
        std::size_t from = 0;
        while (from < n) {
            std::size_t to = from + 1;
            while (to < n && change.now[sorted_[to]].curve == change.now[sorted_[from]].curve) ++to;
            const Line& line = lines[items[change.items[sorted_[from]]].curve];
            rest_.clear();
            for (const std::uint32_t i : line.order)
                if (!changed_[i]) rest_.push_back(items[i].point.t);
            const double gap = line.gap, near_ = gap * (1.0 - 1.0e-6);
            // The one of the rest that is too near `t`.
            const auto in_way = [&](double t) -> std::optional<double> {
                const auto it = std::upper_bound(rest_.begin(), rest_.end(), t - near_);
                if (it != rest_.end() && *it < t + near_) return *it;
                return std::nullopt;
            };
            std::optional<double> last;
            for (std::size_t k = from; k < to; ++k) {
                double& t = change.now[sorted_[k]].key.t;
                t = std::max(t, line.minTime);
                if (last && t < *last + near_) t = *last + gap;
                while (const auto u = in_way(t)) t = *u + gap;
                last = t;
            }
            // Past the last time there is: back down from it.
            double ceiling = line.maxTime;
            for (std::size_t k = to; k-- > from;) {
                double& t = change.now[sorted_[k]].key.t;
                if (t <= ceiling && !(t > line.maxTime - gap && in_way(t))) break;
                t = std::min(t, ceiling);
                while (const auto u = in_way(t)) t = *u - gap;
                ceiling = t - gap;
            }
            from = to;
        }
    }

    // Moves the keys of the gesture by (dt, dv), all of them as far as the first that reaches its times allows.
    void shift_by(double dt, double dv) {
        double low = -2.0 * kCanvasLimit, high = 2.0 * kCanvasLimit;
        for (std::size_t k = 0; k < change.items.size(); ++k) {
            const Line& line = lines[items[change.items[k]].curve];
            low = std::max(low, line.minTime - change.before[k].key.t);
            high = std::min(high, line.maxTime - change.before[k].key.t);
        }
        dt = std::max(low, std::min(high, dt));
        for (std::size_t k = 0; k < change.items.size(); ++k) {
            const CurveKeyPoint& was = change.before[k].key;
            change.now[k].key.t = canvas_clean(was.t + dt);
            change.now[k].key.value = canvas_clean(was.value + dv);
        }
        separate();
    }

    void scale_by(double pivotT, double pivotV, double factorT, double factorV) {
        const auto held = [](double f) {
            if (!std::isfinite(f)) return 1.0;
            return std::abs(f) < 1.0e-3 ? (f < 0.0 ? -1.0e-3 : 1.0e-3) : std::clamp(f, -1.0e6, 1.0e6);
        };
        const double ft = held(factorT), fv = held(factorV);
        for (std::size_t k = 0; k < change.items.size(); ++k) {
            const CurveKeyPoint& was = change.before[k].key;
            CurveKeyPoint& p = change.now[k].key;
            p.t = canvas_clean(pivotT + (was.t - pivotT) * ft);
            p.value = canvas_clean(pivotV + (was.value - pivotV) * fv);
            p.in = clean_slope((ft < 0.0 ? was.out : was.in) * fv / ft);
            p.out = clean_slope((ft < 0.0 ? was.in : was.out) * fv / ft);
        }
        separate();
    }

    static bool allows(const CurveInfo& info, CurveMode m) { return (info.modes & curve_mode_bit(m)) != 0; }

    // Picks `mode` for the selected keys whose curve has it.
    void pick_mode(CurveMode mode) {
        std::vector<std::uint32_t> which;
        for (const std::uint32_t i : picked())
            if (allows(lines[items[i].curve].info, mode)) which.push_back(i);
        begin(which);
        for (CurveKeyState& state : change.now) {
            CurveKeyPoint& p = state.key;
            switch (mode) {
                case CurveMode::Auto: p.segment = CurveSegment::Bezier, p.handles = CurveHandles::Auto; break;
                case CurveMode::Free:
                    p.segment = CurveSegment::Bezier, p.handles = CurveHandles::Free;
                    p.in = p.out;
                    break;
                case CurveMode::Broken: p.segment = CurveSegment::Bezier, p.handles = CurveHandles::Broken; break;
                case CurveMode::Linear: p.segment = CurveSegment::Linear; break;
                case CurveMode::Step: p.segment = CurveSegment::Step; break;
                case CurveMode::Smooth: p.segment = CurveSegment::Smooth; break;
            }
        }
        report(true, true, false);
        change.clear();
    }

    // Sets one slope of a key: a free key keeps both the same, an automatic one becomes free.
    static void set_slope(CurveKeyPoint& p, bool in, double slope, bool oneSide, const CurveInfo& info) {
        const bool broken = (oneSide || p.handles == CurveHandles::Broken) && allows(info, CurveMode::Broken);
        p.handles = broken ? CurveHandles::Broken : CurveHandles::Free;
        if (broken)
            (in ? p.in : p.out) = slope;
        else
            p.in = p.out = slope;
    }

    // The curve a key is added to when none is pointed at: of the cursor, of a selected key, or the first.
    std::optional<std::uint32_t> active_line() {
        const auto of = [&](const std::string& k) -> std::optional<std::uint32_t> {
            const auto it = byName.find(k);
            if (it == byName.end() || !lines[items[it->second].curve].info.editable) return std::nullopt;
            return items[it->second].curve;
        };
        if (const auto c = of(selection->cursor)) return c;
        for (const std::string& k : selection->keys)
            if (const auto c = of(k)) return c;
        for (std::uint32_t c = 0; c < lines.size(); ++c)
            if (lines[c].info.editable) return c;
        return std::nullopt;
    }

    double value_at(const Line& line, double t) const {
        const std::array<double, 1> at{t};
        std::array<double, 1> value{0.0};
        model->sample(line.source, at, value);
        return canvas_clean(value[0]);
    }

    // A key at `t` of the curve: on it, or at `value`.
    void add(std::uint32_t curve, double t, std::optional<double> value) {
        const Line& line = lines[curve];
        if (fps > 0.0) t = std::round(t * fps) / fps;
        t = std::max(line.minTime, std::min(line.maxTime, canvas_clean(t)));
        for (const std::uint32_t i : line.order)
            if (std::abs(items[i].point.t - t) < line.gap * (1.0 - 1.0e-6)) return;  // there is one
        CurveAdd wanted;
        wanted.curve = line.source;
        CurveKeyPoint& p = wanted.key;
        p.t = t;
        p.value = value ? canvas_clean(*value) : value_at(line, t);
        if (!line.order.empty()) {
            auto it = std::upper_bound(line.order.begin(), line.order.end(), t,
                                       [&](double a, std::uint32_t i) { return a < items[i].point.t; });
            p.segment = items[it == line.order.begin() ? *it : *(it - 1)].point.segment;
            if (!value) {
                const double h = 1.0e-3;
                p.in = p.out = clean_slope((value_at(line, t + h) - value_at(line, t - h)) / (2.0 * h));
            }
        } else if (allows(line.info, CurveMode::Linear)) {
            p.segment = CurveSegment::Linear;
        }
        if (p.segment == CurveSegment::Bezier && !value && allows(line.info, CurveMode::Free))
            p.handles = CurveHandles::Free;
        out->add = wanted;
    }

    // The editable curve within a few pixels of a point.
    std::optional<std::uint32_t> curve_near(CanvasPoint at) const {
        const double sy = std::abs(transform().sy);
        std::optional<std::uint32_t> found;
        double away = double(kNearCurve * scale);
        for (std::uint32_t c = 0; c < lines.size(); ++c) {
            if (!lines[c].info.editable || lines[c].order.empty()) continue;
            const double d = std::abs(value_at(lines[c], at.x) - at.y) * sy;
            if (d <= away) found = c, away = d;
        }
        return found;
    }

    // ---- CanvasTool -------------------------------------------------------------------------------------------------
    bool press(CanvasPoint at, std::uint8_t modifiers, int presses) override {
        const CanvasTransform t = transform();
        const Vec2 px = t.to_px(at);
        if (px.x < wide_px() || px.y < thick_px() + strip_px()) return true;  // a ruler or the strip
        if (presses != 1) return false;
        const float reach = kHandleHit * scale;
        const auto near_px = [&](Vec2 end) { return std::hypot(px.x - end.x, px.y - end.y) <= reach; };
        std::size_t shown = 0;
        for (const std::uint32_t i : picked()) {
            if (!movable(i)) continue;
            const Vec2 k = t.to_px(CanvasPoint{items[i].point.t, items[i].point.value});
            if (k.x < -kHandleLength * scale || k.x > size.x + kHandleLength * scale) continue;
            if (shown++ == kMostHandles) break;
            for (const bool in : {false, true}) {
                if (!has_slopes(i, in) || !near_px(handle_px(t, i, in))) continue;
                const CurveInfo& info = lines[items[i].curve].info;
                if (!allows(info, CurveMode::Free) && !allows(info, CurveMode::Broken)) continue;
                begin({i});
                gesture = Gesture::Handle;
                handleIn = in;
                alone = (modifiers & mods::kAlt) != 0;
                pressAt = at;
                started = false;
                return true;
            }
        }
        if (const auto box = scale_box(t)) {
            for (std::size_t k = 0; k < 4; ++k) {
                if (!box->there[k] || !near_px(box->at[k])) continue;
                const std::vector<std::uint32_t> which = picked_;
                begin(which);
                gesture = Gesture::Scale;
                side = k;
                scaled = box->keys;
                pressAt = at;
                started = false;
                return true;
            }
        }
        return false;
    }

    void drag(CanvasPoint at, bool ended, bool cancelled) override {
        if (gesture == Gesture::None) return;
        if (!holds()) cancelled = true;
        if (cancelled) {
            if (started) report(false, false, true);
        } else if (at.x != pressAt.x || at.y != pressAt.y || started) {
            if (gesture == Gesture::Handle) {
                const CurveKeyPoint& was = change.before.front().key;
                const CanvasTransform t = transform();
                const double least = 1.0 / std::abs(t.sx);
                const double dt = handleIn ? std::min(at.x - was.t, -least) : std::max(at.x - was.t, least);
                CurveKeyPoint p = was;
                const CurveInfo& info = lines[items[change.items.front()].curve].info;
                set_slope(p, handleIn, clean_slope((at.y - was.value) / dt), alone, info);
                change.now.front().key = p;
            } else {
                // The edge that was taken goes where the pointer took it; the one across from it stays.
                double ft = 1.0, fv = 1.0, pt = 0.0, pv = 0.0;
                if (side < 2) {
                    const double edge = side == 0 ? scaled.x : scaled.right();
                    pt = side == 0 ? scaled.right() : scaled.x;
                    ft = (edge + (at.x - pressAt.x) - pt) / (edge - pt);
                } else {
                    const double edge = side == 2 ? scaled.y : scaled.bottom();
                    pv = side == 2 ? scaled.bottom() : scaled.y;
                    fv = (edge + (at.y - pressAt.y) - pv) / (edge - pv);
                }
                scale_by(pt, pv, ft, fv);
            }
            report(!started, ended, false);
            started = true;
        }
        if (ended || cancelled) {
            gesture = Gesture::None;
            change.clear();
        }
    }

    bool wants_escape() const override { return gesture != Gesture::None; }

    // The digits are the modes here, so the canvas does not get its 1 (100 %: fit, for curves).
    bool first_key(const FieldInput& in) override {
        if (in.modifiers != 0 || in.key < UiKey::Num1 || in.key > UiKey::Num6 || moving || gesture != Gesture::None)
            return false;
        pick_mode(CurveMode(int(in.key) - int(UiKey::Num1)));
        return true;
    }

    bool key(const FieldInput& in) override {
        const std::uint8_t primary = ui->input_settings().mac ? mods::kSuper : mods::kCtrl;
        if ((in.modifiers & (mods::kAlt | primary)) != 0 || moving || gesture != Gesture::None) return false;
        const bool shift = (in.modifiers & mods::kShift) != 0;
        if ((in.key == UiKey::N || in.key == UiKey::Insert) && !shift) {
            if (const auto c = active_line()) {
                const CanvasTransform t = transform();
                const double at =
                    props->playhead ? *props->playhead : t.to_canvas(Vec2{(size.x + wide_px()) * 0.5f, 0.0f}).x;
                add(*c, at, std::nullopt);
            }
            return true;
        }
        if (in.key == UiKey::LeftBracket || in.key == UiKey::RightBracket) {
            const std::vector<std::uint32_t> which = picked();
            begin(which);
            if (change.items.empty()) return true;
            double lo = kCanvasLimit, hi = -kCanvasLimit, vlo = kCanvasLimit, vhi = -kCanvasLimit;
            for (const CurveKeyState& s : change.before) {
                lo = std::min(lo, s.key.t), hi = std::max(hi, s.key.t);
                vlo = std::min(vlo, s.key.value), vhi = std::max(vhi, s.key.value);
            }
            const double f = in.key == UiKey::LeftBracket ? 1.0 / 1.1 : 1.1;
            scale_by((lo + hi) * 0.5, (vlo + vhi) * 0.5, shift ? 1.0 : f, shift ? f : 1.0);
            report(true, true, false);
            change.clear();
            return true;
        }
        const bool across = in.key == UiKey::Left || in.key == UiKey::Right;
        if (!across && in.key != UiKey::Up && in.key != UiKey::Down) return false;
        const std::vector<std::uint32_t> which = picked();
        if (std::none_of(which.begin(), which.end(), [&](std::uint32_t i) { return movable(i); })) return false;
        // A key held down is one build of several repeats.
        const CanvasTransform t = transform();
        const double step =
            across && fps > 0.0 ? 1.0 / fps : canvas_grid_step(std::abs(across ? t.sx : t.sy), 8.0 * double(scale));
        const double way = in.key == UiKey::Left || in.key == UiKey::Down ? -1.0 : 1.0;
        (across ? nudge.x : nudge.y) += way * step * (shift ? 10.0 : 1.0);
        begin(which);
        shift_by(nudge.x, nudge.y);
        report(true, true, false);
        return true;
    }

    std::uint64_t drawn() const override {
        Stamp s;
        s.add(generation_).add(fps).add(std::uint64_t(props->enabled ? 1 : 0));
        s.add(props->playhead ? *props->playhead : 0.5).add(std::uint64_t(props->playhead ? 1 : 0));
        s.add(props->stripRevision).add(double(strip_px()));
        for (const std::string& k : selection->keys) s.add(k);
        return s.value();
    }

    // Where a move of the canvas goes: frames, lines of the grid, one axis with Shift.
    CanvasPoint snap_move(const CanvasRect& from, CanvasPoint delta, bool free) {
        const CanvasTransform t = transform();
        if ((ui->response(id).held & mods::kShift) != 0) {
            if (std::abs(delta.x * t.sx) >= std::abs(delta.y * t.sy))
                delta.y = 0.0;
            else
                delta.x = 0.0;
        }
        if (free) return delta;
        // The earliest of the keys lands on a frame, the lowest on a line.
        if (fps > 0.0 && delta.x != 0.0) delta.x = std::round((from.x + delta.x) * fps) / fps - from.x;
        if (props->snapValues && delta.y != 0.0) {
            const double step = canvas_grid_step(std::abs(t.sy), double(kSnapPixels * scale));
            delta.y = std::round((from.y + delta.y) / step) * step - from.y;
        }
        return delta;
    }

    Gesture gesture = Gesture::None;
    bool handleIn = false, alone = false, started = false;
    std::size_t side = 0;
    CanvasRect scaled;
    CanvasPoint pressAt, nudge;

private:
    void sort_line(Line& line) const {
        const auto earlier = [&](std::uint32_t a, std::uint32_t b) { return items[a].point.t < items[b].point.t; };
        if (!std::is_sorted(line.order.begin(), line.order.end(), earlier))
            std::stable_sort(line.order.begin(), line.order.end(), earlier);
    }

    void limits(Line& line) const {
        line.minTime = canvas_clean(model->min_time(line.source));
        line.maxTime = std::max(line.minTime, canvas_clean(model->max_time(line.source)));
        const double gap = model->min_gap(line.source);
        line.gap = std::isfinite(gap) ? std::clamp(gap, 1.0e-6, 1.0e6) : 0.001;
    }

    std::size_t rebuild() {
        readFrom_ = model;
        items.clear();
        lines.clear();
        byName.clear();
        over = 0;
        doubled = false;
        ++revision_;
        ++generation_;
        if (!model) return 0;
        life_ = model->watch();
        setRevision_ = model->revision();
        curves_ = model->curve_count();
        const std::size_t curves = std::min(curves_, kMaxCurves);
        if (curves_ > curves) over += curves_ - curves;
        std::unordered_set<std::string> keys;
        for (std::size_t c = 0; c < curves; ++c) {
            Line line;
            line.info = model->curve(c);
            line.source = c;
            line.revision = model->curve_revision(c);
            line.read = model->key_count(c);
            if (line.info.key.empty() || !keys.insert(line.info.key).second) {
                doubled = true;
                continue;
            }
            limits(line);
            const std::size_t room = kMaxCurveEditorKeys - items.size();
            const std::size_t n = std::min(line.read, room);
            over += line.read - n;
            line.order.reserve(n);
            line.byId.reserve(n);
            for (std::size_t k = 0; k < n; ++k) {
                const CurveKeyPoint p = clean(model->key(c, k));
                if (!line.byId.emplace(p.id, std::uint32_t(items.size())).second) {
                    doubled = true;
                    continue;
                }
                line.order.push_back(std::uint32_t(items.size()));
                items.push_back({std::uint32_t(lines.size()), p, curve_key_name(line.info.key, p.id)});
            }
            sort_line(line);
            lines.push_back(std::move(line));
        }
        byName.reserve(items.size());
        for (std::uint32_t i = 0; i < items.size(); ++i) byName.emplace(items[i].name, i);
        return items.size();
    }

    const CurveModel* readFrom_ = nullptr;
    std::weak_ptr<const void> life_;
    std::uint64_t setRevision_ = 0, revision_ = 0, generation_ = 0;
    std::size_t curves_ = 0;
    MoveLog log_;
    std::vector<CurveKeyState> reported_;
    std::vector<std::uint32_t> scratch_, picked_, sorted_, steps_;
    std::vector<std::uint8_t> changed_;
    std::vector<double> times_, values_, rest_;
    std::vector<Vec2> path_;
};

struct CurveState {
    std::shared_ptr<CurveCanvas> canvas;
    CanvasView view;
    Selection selection;
    std::optional<CanvasView> onNothing;  // the view of a model with no keys: fitted again when it gets some
    Change field;                         // what a number field being dragged or typed in changes
    std::vector<std::uint32_t> fieldItems;
};

enum class Field : std::uint8_t { Time, Value, In, Out };

// The number fields and the mode of the selected keys.
void curve_fields(Ui& ui, CurveState& state, const CurveEditorProps& props) {
    CurveCanvas& curves = *state.canvas;
    const std::vector<std::uint32_t> picked = curves.picked();
    const bool none = picked.empty(), several = picked.size() > 1;
    const bool locked = std::none_of(picked.begin(), picked.end(), [&](std::uint32_t i) { return curves.movable(i); });
    const Item* one = none ? nullptr : &curves.items[picked.front()];

    Layout across;
    across.direction = Direction::Row;
    across.gap = Space::X8;
    across.paddingX = Space::X8;
    across.align = Align::Center;
    across.wrap = true;
    ui.row("fields", across);
    LabelProps which;
    which.font = FontStep::Small;
    which.dim = true;
    which.layout.width = 96.0f;
    if (none)
        which.text = "toolui.curves.none"_k;
    else if (several)
        which.text = Text("toolui.curves.several"_k, Json{{"count", picked.size()}});
    else
        which.text = literal_text(curves.lines[one->curve].info.name);
    label(ui, "which", which);

    const auto field = [&](const char* key, Field what, Text name, Text reason) {
        NumberFieldProps number;
        number.name = name;
        number.layout.width = 80.0f;
        number.decimals = 3;
        const auto of = [&](const CurveKeyPoint& p) {
            return what == Field::Time ? p.t : what == Field::Value ? p.value : what == Field::In ? p.in : p.out;
        };
        const bool slope = what == Field::In || what == Field::Out;
        bool sloped = false;
        if (one) number.value = of(one->point);
        for (const std::uint32_t i : picked) {
            number.mixed = number.mixed || of(curves.items[i].point) != number.value;
            if (slope && curves.movable(i) && curves.has_slopes(i, what == Field::In)) sloped = true;
        }
        if (what == Field::Time && one) {
            const Line& line = curves.lines[one->curve];
            number.min = line.minTime;
            number.max = line.maxTime;
        }
        number.enabled = props.enabled && !none && !locked && !(what == Field::Time && several) && (!slope || sloped);
        if (!number.enabled)
            number.reason = !props.enabled ? props.reason
                            : none         ? Text("toolui.curves.none"_k)
                            : locked       ? Text("toolui.curves.locked"_k)
                                           : std::move(reason);
        // The name is written beside the field, and the two wrap to the next line together.
        Layout pair;
        pair.direction = Direction::Row;
        pair.gap = Space::X4;
        pair.align = Align::Center;
        ui.row(std::string(key) + "-box", pair);
        LabelProps beside;
        beside.text = std::move(name);
        beside.font = FontStep::Small;
        beside.dim = true;
        label(ui, "label", beside);
        const NumberFieldResult got = number_field(ui, key, number);
        ui.close();
        if (!got.changed && !got.committed && !got.cancelled) return;
        const bool begun = !state.field.items.empty();
        curves.change = state.field;
        if (!begun) {
            std::vector<std::uint32_t> taken;
            for (const std::uint32_t i : picked)
                if (!slope || curves.has_slopes(i, what == Field::In)) taken.push_back(i);
            curves.begin(taken);
        } else if (!curves.holds()) {
            state.field.clear();
            curves.change.clear();
            return;
        }
        if (got.cancelled) {
            curves.report(false, false, true);
        } else {
            const double v = canvas_clean(got.value);
            for (std::size_t k = 0; k < curves.change.items.size(); ++k) {
                CurveKeyPoint p = curves.change.before[k].key;
                const Line& line = curves.lines[curves.items[curves.change.items[k]].curve];
                if (what == Field::Time)
                    p.t = v;
                else if (what == Field::Value)
                    p.value = v;
                else
                    CurveCanvas::set_slope(p, what == Field::In, v, false, line.info);
                curves.change.now[k].key = p;
            }
            if (what == Field::Time) curves.separate();
            curves.report(!begun, got.committed, false);
        }
        if (got.committed || got.cancelled)
            state.field.clear();
        else
            state.field = curves.change;
        curves.change.clear();
    };
    field("time", Field::Time, "toolui.curves.time"_k, "toolui.curves.one_only"_k);
    field("value", Field::Value, "toolui.curves.value"_k, "toolui.curves.locked"_k);
    field("in", Field::In, "toolui.curves.in"_k, "toolui.curves.no_slopes"_k);
    field("out", Field::Out, "toolui.curves.out"_k, "toolui.curves.no_slopes"_k);

    ChoiceProps mode;
    mode.name = "toolui.curves.mode"_k;
    const std::array<std::pair<const char*, Text>, 6> kinds{{{"auto", "toolui.curves.auto"_k},
                                                             {"free", "toolui.curves.free"_k},
                                                             {"broken", "toolui.curves.broken"_k},
                                                             {"linear", "toolui.curves.linear"_k},
                                                             {"step", "toolui.curves.step"_k},
                                                             {"smooth", "toolui.curves.smooth"_k}}};
    std::uint32_t some = 0;
    for (const std::uint32_t i : picked)
        if (curves.movable(i)) some |= curves.lines[curves.items[i].curve].info.modes;
    for (std::size_t m = 0; m < kinds.size(); ++m) {
        Choice choice{kinds[m].first, kinds[m].second, std::nullopt};
        choice.enabled = none || (some & curve_mode_bit(CurveMode(m))) != 0;
        if (!choice.enabled) choice.reason = "toolui.curves.mode_off"_k;
        mode.choices.push_back(std::move(choice));
    }
    const auto mode_of = [](const CurveKeyPoint& p) {
        switch (p.segment) {
            case CurveSegment::Linear: return 3;
            case CurveSegment::Step: return 4;
            case CurveSegment::Smooth: return 5;
            case CurveSegment::Bezier: return int(p.handles);
            case CurveSegment::Ease: break;
        }
        return -1;
    };
    if (one) {
        const int first = mode_of(one->point);
        if (first >= 0 && std::all_of(picked.begin(), picked.end(),
                                      [&](std::uint32_t i) { return mode_of(curves.items[i].point) == first; }))
            mode.value = kinds[std::size_t(first)].first;
    }
    mode.enabled = props.enabled && !none && !locked;
    if (!mode.enabled)
        mode.reason = !props.enabled ? props.reason
                      : none         ? Text("toolui.curves.none"_k)
                                     : Text("toolui.curves.locked"_k);
    const ChoiceResult chosen = segmented(ui, "mode", mode);
    if (chosen.changed) {
        for (std::size_t m = 0; m < kinds.size(); ++m)
            if (chosen.value == kinds[m].first) curves.pick_mode(CurveMode(m));
    }
    ui.close();
}

}  // namespace

CurveEditorResult curve_editor(Ui& ui, std::string_view key, const CurveEditorProps& props) {
    CurveEditorResult result;
    const std::string id = ui.child_id(key);
    CurveState& state = ui.state<CurveState>(id);
    if (!state.canvas) state.canvas = std::make_shared<CurveCanvas>();
    CurveCanvas& curves = *state.canvas;
    CanvasView& view = props.view ? *props.view : state.view;
    Selection& selection = props.selection ? *props.selection : state.selection;

    NodeDesc outer;
    outer.role = Role::Group;
    outer.name = props.name;
    widget::apply_common(outer, props);
    outer.layout.direction = Direction::Column;
    if (outer.layout.height == kAuto && outer.layout.grow == 0.0f) outer.layout.grow = 1.0f;
    outer.layout.gap = Space::X4;
    result.node = ui.open(key, outer);

    const std::string canvasId = ui.child_id("view");
    const Rect last = ui.last_rect(canvasId);
    curves.ui = &ui;
    curves.props = &props;
    curves.model = props.model;
    curves.view = &view;
    curves.selection = &selection;
    curves.out = &result;
    curves.id = canvasId;
    curves.size = {last.w, last.h};
    curves.scale = ui.scale();
    curves.fps = std::isfinite(props.fps) ? std::clamp(props.fps, 0.0, 1000.0) : 0.0;
    curves.nudge = {};
    ui.note_work(curves.sync());

    const std::string name(key);
    if (curves.over)
        ui.error(name + "-over",
                 "the curve editor leaves out " + std::to_string(curves.over) + " curves or keys past its limits",
                 "Give it at most " + std::to_string(kMaxCurves) + " curves and " +
                     std::to_string(kMaxCurveEditorKeys) + " keys.");
    if (curves.doubled)
        ui.error(name + "-keys", "a curve has no key or the key of another one, or two keys of one have one id",
                 "Give every curve its own key and every key of a curve its own id.");

    // A view nobody has touched shows all the keys. One with none yet is fitted again when it has them.
    const bool nothing = curves.items.empty();
    const bool made = view.x == 0.0 && view.y == 0.0 && view.zoomX == 1.0 && view.zoomY == 1.0;
    const bool waited = state.onNothing && state.onNothing->x == view.x && state.onNothing->zoomX == view.zoomX;
    if (view.request == CanvasRequest::None && (made || (waited && !nothing))) view.request = CanvasRequest::Fit;
    if (view.request == CanvasRequest::Actual) view.request = CanvasRequest::Fit;
    const bool fits = nothing && view.request == CanvasRequest::Fit;
    if (!nothing) state.onNothing.reset();

    CanvasViewProps canvas;
    canvas.name = props.name;
    canvas.model = &curves;
    canvas.view = &view;
    canvas.selection = &selection;
    canvas.axes = CanvasAxes::Both;
    canvas.limits = CurveCanvas::zoom_limits();
    canvas.yUp = true;
    canvas.rulers = true;
    canvas.snapItems = false;
    canvas.covered = {curves.wide_px() / curves.scale, (curves.thick_px() + curves.strip_px()) / curves.scale};
    canvas.tool = &curves;
    canvas.constrain = [&](CanvasView& v, Vec2 sizePx) { curves.constrain(v, sizePx); };
    canvas.snapMove = [&](std::span<const std::uint32_t>, const CanvasRect& from, CanvasPoint delta, bool free,
                          std::optional<double>&) { return curves.snap_move(from, delta, free); };
    canvas.underlay = [&](CanvasPainter& painter) { curves.underlay(painter); };
    canvas.overlay = [&](CanvasPainter& painter) { curves.overlay(painter); };
    canvas.drawRevision = 1;  // what they draw is told by the tool's drawn()
    if (curves.items.empty()) canvas.placeholder = props.placeholder;
    canvas.tooltip = props.tooltip;
    canvas.enabled = props.enabled;
    canvas.reason = props.reason;
    canvas.movable = props.enabled;
    canvas.layout.grow = 1.0f;

    const CanvasViewResult on = canvas_view(ui, "view", canvas);
    if (fits && view.request == CanvasRequest::None) state.onNothing = view;
    static_cast<WidgetResult&>(result) =
        WidgetResult{on.clicked, on.changed, false, false, on.hovered, on.focused, result.node};
    result.viewChanged = on.viewChanged;
    result.visible = on.visible;
    result.context = on.context;

    // ---- What the canvas says was done ------------------------------------------------------------------------------
    if (on.move && props.enabled) {
        const CanvasMove& move = *on.move;
        if (move.started) {
            std::vector<std::uint32_t> which;
            for (const std::string& k : move.keys)
                if (const auto it = curves.byName.find(k); it != curves.byName.end()) which.push_back(it->second);
            curves.begin(which);
            state.field = {};
            curves.moving = !move.ended;
        }
        if (!curves.holds()) {
            curves.change.clear();
            curves.moving = false;
        } else if (move.cancelled) {
            curves.report(false, false, true);
        } else {
            curves.shift_by(move.dx, move.dy);
            curves.report(move.started, move.ended, false);
        }
        if (move.ended || move.cancelled) {
            curves.change.clear();
            curves.moving = false;
        }
        // The keys go where the host puts them: what it does with this is shown.
        ui.invalidate();
    }
    if (props.enabled) {
        for (const std::string& k : on.remove)
            if (const auto it = curves.byName.find(k); it != curves.byName.end() && curves.movable(it->second))
                result.remove.push_back(
                    {curves.lines[curves.items[it->second].curve].source, curves.items[it->second].point.id});
        if (on.doubleClicked) {
            auto c = curves.curve_near(*on.doubleClicked);
            const bool onCurve = c.has_value();
            if (!c) c = curves.active_line();
            if (c)
                curves.add(*c, on.doubleClicked->x,
                           onCurve ? std::nullopt : std::optional<double>(on.doubleClicked->y));
        }
    }

    // A gesture of a number field keeps `change` of its own: a move of the canvas is not to be lost to it.
    if (props.fields) {
        Change held = std::move(curves.change);
        curve_fields(ui, state, props);
        curves.change = std::move(held);
    }
    ui.close();
    if (result.edit || result.add || !result.remove.empty()) ui.invalidate();
    curves.out = nullptr;
    curves.props = nullptr;
    return result;
}

}  // namespace fa::toolui
