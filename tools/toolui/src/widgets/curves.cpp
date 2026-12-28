// curve_editor(): the widget of fa/toolui/widgets/curves.h. The keys are items of a canvas (its selection, box, moves,
// keyboard and registry); the curves, the handles and the scaling box are this file's, as the canvas's tool.
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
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
constexpr float kMarkCell = 8.0f;       // of the marks of a dense curve: one a cell, and it is 10 across
constexpr float kHandleLength = 40.0f;  // of a tangent handle
constexpr float kHandleHit = 6.0f;
constexpr float kSamplePixels = 4.0f;  // a segment that is not a line is sampled this often
constexpr int kMostSamples = 256;      // of one segment
constexpr std::size_t kMostHandles = 64;
constexpr float kNearCurve = 8.0f;  // a double click this near a curve adds a key on it
constexpr float kSnapPixels = 16.0f;
constexpr double kClipMargin = 16.0;    // pixels past what is seen at which the curves are cut
constexpr double kFrameError = 0.6e-3;  // a time this near a frame is that frame: three decimals round it off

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
    // Their times and values, in that order and side by side: the path of the curve reads every key on screen.
    struct At {
        double t, value;
    };
    std::vector<At> at;
    std::unordered_map<std::uint32_t, std::uint32_t> byId;
    bool dense = false;  // too many keys on screen to mark each of them
};

// What a gesture of the widget changes: the keys as they were and as they are now.
struct Change {
    std::vector<std::uint32_t> items;
    std::vector<std::string> names;  // of the items: they are followed by them when the model changes
    std::vector<CurveKeyState> before, now;
    std::vector<std::uint32_t> order;  // of them: by curve and time, kept while a move leaves it so
    std::uint64_t read = 0;            // the reading of the model the items are of
    std::string target;                // Ui::edit_target() when it began

    void clear() {
        items.clear();
        names.clear();
        before.clear();
        now.clear();
        order.clear();
    }
};

// What the fields and the box say of the selected keys.
struct Summary {
    std::size_t count = 0, editable = 0;
    std::uint32_t first = 0, modes = 0;
    int mode = -1;                       // of all of them, -1 when they differ
    std::array<double, 4> value{};       // of the first: time, value, in, out
    std::array<bool, 4> mixed{};         // another one has another
    std::array<bool, 2> sloped{};        // in, out: one has a slope that can be set
    std::array<bool, 2> refused{};       // in, out: one has a slope and its curve takes no kind that sets it
    std::optional<CanvasRect> scalable;  // around the editable ones
};

int mode_of(const CurveKeyPoint& p) {
    switch (p.segment) {
        case CurveSegment::Linear: return 3;
        case CurveSegment::Step: return 4;
        case CurveSegment::Smooth: return 5;
        case CurveSegment::Bezier: return int(p.handles);
        case CurveSegment::Ease: break;
    }
    return -1;
}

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
    bool typed = false;   // a number field holds a value that is being typed
    // A press that found one: the field commits it, the host has it after this build, and the gesture begins in the next
    // one. `late` is where one that was let go in the same build had been taken.
    bool waits = false;
    std::optional<CanvasPoint> late;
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
    bool draws_over() const override { return true; }
    bool quiet(std::size_t i) const override { return lines[items[i].curve].dense; }

    void draw(std::size_t i, CanvasPainter& painter, const CanvasItemState& state) const override {
        const Item& item = items[i];
        const Line& line = lines[item.curve];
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
            place(line);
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
        const auto value = [&](std::size_t k) { return line.at[k].value; };
        const auto time = [&](std::size_t k) { return line.at[k].t; };
        const auto column = [&](std::size_t k) { return std::floor((t.originX + line.at[k].t * t.sx) * 0.5); };
        const auto index_after = [&](double at) {
            return std::size_t(std::upper_bound(line.at.begin(), line.at.end(), at,
                                                [](double a, const Line::At& k) { return a < k.t; }) -
                               line.at.begin());
        };
        const double from = seen.x, to = seen.right();
        std::size_t first = index_after(from);
        first = first > 0 ? first - 1 : 0;
        const std::size_t last = std::min(index_after(to), n - 1);
        const double pps = std::abs(t.sx);
        line.dense = double(last - first + 1) > double(size.x) / double(8.0f * scale);

        // The times to ask for, and the values already known (the others are NaN).
        // Only the unknown ones are asked of the model, which is what evaluating costs.
        times_.clear();
        given_.clear();
        unknown_.clear();
        const auto ask = [&](double at, double known = std::numeric_limits<double>::quiet_NaN()) {
            times_.push_back(at);
            given_.push_back(known);
            if (std::isnan(known)) unknown_.push_back(at);
        };
        if (from < time(first)) ask(from);
        steps_.clear();
        for (std::size_t k = first; k <= last; ++k) {
            // The keys of one column of two pixels are drawn as its least and its most value, in the order the curve
            // goes through the column; the line comes in at the first key and leaves from the last one, which only
            // shows when the column beside it is not the next one.
            std::size_t end = k;
            const double here = column(k);
            while (end < last && column(end + 1) == here) ++end;
            if (end == k) {
                ask(time(k));
            } else {
                double lo = value(k), hi = lo;
                for (std::size_t j = k + 1; j <= end; ++j) lo = std::min(lo, value(j)), hi = std::max(hi, value(j));
                const bool rises = value(k) <= value(end);
                if (k == first || here - column(k - 1) > 1.0) ask(time(k), value(k));
                ask(time(k), rises ? lo : hi);
                ask(time(k), rises ? hi : lo);
                if (end == last || column(end + 1) - here > 1.0) ask(time(end), value(end));
                k = end;
            }
            if (k == last) break;
            // Every stretch to the next column is drawn as it is evaluated.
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
        values_.assign(unknown_.size(), 0.0);
        if (!unknown_.empty()) model->sample(line.source, unknown_, values_);
        std::size_t sampled = 0;

        // In pixels as doubles, and cut to what is seen: a point far outside would bend the line that reaches it.
        const auto x_of = [&](double at) { return t.originX + at * t.sx; };
        double px = 0.0, py = 0.0;
        bool started_ = false, open = false;
        const auto to_point = [&](double x, double y) {
            if (started_) open = clip(px, py, x, y, open, path);
            px = x, py = y;
            started_ = true;
        };
        std::size_t step = 0;
        for (std::size_t k = 0; k < times_.size(); ++k) {
            const double v = std::isnan(given_[k]) ? canvas_clean(values_[sampled++]) : given_[k];
            const double x = x_of(times_[k]), y = t.originY + v * t.sy;
            if (step < steps_.size() && steps_[step] == k) {
                // Flat across the whole segment, at the value the engine holds there, then up or down at its end.
                to_point(started_ ? px : x, y);
                to_point(k + 1 < times_.size() ? x_of(times_[k + 1]) : x, y);
                ++step;
                continue;
            }
            to_point(x, y);
        }
    }

    // Adds what is seen of a stretch of a line, a new piece when it does not go on from the last one. True: the next
    // stretch can go on from its end.
    bool clip(double ax, double ay, double bx, double by, bool open, std::vector<Vec2>& path) {
        const double dx = bx - ax, dy = by - ay;
        double t0 = 0.0, t1 = 1.0;
        const std::array<double, 4> p{-dx, dx, -dy, dy};
        const std::array<double, 4> q{ax + kClipMargin, double(size.x) + kClipMargin - ax, ay + kClipMargin,
                                      double(size.y) + kClipMargin - ay};
        for (std::size_t i = 0; i < 4; ++i) {
            if (p[i] == 0.0) {
                if (q[i] < 0.0) return false;
                continue;
            }
            const double r = q[i] / p[i];
            if (p[i] < 0.0)
                t0 = std::max(t0, r);
            else
                t1 = std::min(t1, r);
        }
        if (!(t0 <= t1)) return false;
        if (!open || t0 > 0.0) {
            breaks_.push_back(path.size());
            path.push_back({float(ax + dx * t0), float(ay + dy * t0)});
        }
        path.push_back({float(ax + dx * t1), float(ay + dy * t1)});
        return t1 >= 1.0;
    }

    void underlay(CanvasPainter& painter) {
        const float cell = kMarkCell * painter.scale();
        markCols_ = std::size_t(std::ceil(std::max(0.0f, size.x) / cell));
        markRows_ = std::size_t(std::ceil(std::max(0.0f, size.y) / cell));
        marks_.assign(markCols_ * markRows_, false);
        const CanvasTransform& t = painter.transform();
        const CanvasRect seen = painter.visible();
        for (Line& line : lines) {
            breaks_.clear();
            curve_path(line, t, seen, path_);
            const Color color = ink(painter, line, line.info.editable && props->enabled ? 0.9f : 0.5f);
            for (std::size_t piece = 0; piece < breaks_.size(); ++piece) {
                const std::size_t end = piece + 1 < breaks_.size() ? breaks_[piece + 1] : path_.size();
                for (std::size_t from = breaks_[piece]; from + 1 < end; from += DrawList::kMaxPathPoints - 1) {
                    const std::size_t take = std::min(end - from, DrawList::kMaxPathPoints);
                    painter.px_path(std::span<const Vec2>(path_).subspan(from, take), color, 1.5f);
                }
            }
        }
        selected_marks(painter, t, seen);
    }

    // The marks of the selected keys of the dense curves, over all the lines: where keys are closer than their marks,
    // one stands for those it would cover. Drawn here, in one walk, and not item by item (quiet()).
    void selected_marks(CanvasPainter& painter, const CanvasTransform& t, const CanvasRect& seen) {
        const float unit = painter.scale(), cell = kMarkCell * unit, r = 5.0f * unit;
        const Color color = painter.color(ColorRole::Selected);
        const double margin = double(r) / std::abs(t.sx);
        for (const Line& line : lines) {
            if (!line.dense) continue;
            picked();
            const auto first = std::lower_bound(line.at.begin(), line.at.end(), seen.x - margin,
                                                [](const Line::At& k, double at) { return k.t < at; });
            for (auto k = std::size_t(first - line.at.begin()); k < line.at.size(); ++k) {
                if (line.at[k].t > seen.right() + margin) break;
                if (!bits_[line.order[k]]) continue;
                const Vec2 at = t.to_px(CanvasPoint{line.at[k].t, line.at[k].value});
                if (!(at.y >= -r && at.y <= size.y + r)) continue;
                const float x = std::floor(at.x / cell), y = std::floor(at.y / cell);
                if (x >= 0.0f && y >= 0.0f && x < float(markCols_) && y < float(markRows_)) {
                    const std::size_t c = std::size_t(y) * markCols_ + std::size_t(x);
                    if (marks_[c]) continue;
                    marks_[c] = true;
                }
                painter.px_dot(at, r / unit, color);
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

    // The items that are selected, in the order of the set. Found again when the canvas says the selection has other
    // keys, when the model is read anew, and for a press or a key, which may follow a change in the same build.
    const std::vector<std::uint32_t>& picked() {
        if (pickedSelection_ == selectionVersion_ && pickedRead_ == revision_ && !stale_) return picked_;
        picked_.clear();
        bits_.assign(items.size(), 0);
        for (const std::string& k : selection->keys)
            if (const auto it = byName.find(k); it != byName.end())
                picked_.push_back(it->second), bits_[it->second] = 1;
        ui->note_work(selection->keys.size());
        pickedSelection_ = selectionVersion_;
        pickedRead_ = revision_;
        stale_ = false;
        summed_ = false;
        return picked_;
    }

    Summary summarize(const std::vector<std::uint32_t>& of) const {
        Summary s;
        s.count = of.size();
        if (of.empty()) return s;
        s.first = of.front();
        const CurveKeyPoint& one = items[s.first].point;
        s.value = {one.t, one.value, one.in, one.out};
        s.mode = mode_of(one);
        for (const std::uint32_t i : of) {
            const CurveKeyPoint& p = items[i].point;
            const std::array<double, 4> v{p.t, p.value, p.in, p.out};
            for (std::size_t f = 0; f < 4; ++f) s.mixed[f] = s.mixed[f] || v[f] != s.value[f];
            if (mode_of(p) != s.mode) s.mode = -1;
            if (!movable(i)) continue;
            ++s.editable;
            const CurveInfo& info = lines[items[i].curve].info;
            s.modes |= info.modes;
            s.scalable = s.scalable ? s.scalable->united(rect(i)) : rect(i);
            for (std::size_t side_ = 0; side_ < 2; ++side_) {
                if (!has_slopes(i, side_ == 0)) continue;
                (sets_slopes(info) ? s.sloped : s.refused)[side_] = true;
            }
        }
        return s;
    }

    // Of the selection, kept until it or the keys change.
    // While the keys are being moved or scaled, what kind they are stays: only where they are is read again. The handle
    // of one key changes its slopes and its mode, never where it is.
    const Summary& summary() {
        picked();
        const bool turning = gesture == Gesture::Handle;
        const bool gesturing = moving || gesture == Gesture::Scale || turning;
        if (!summed_ || summedKeys_ != generation_ || (partial_ && !gesturing)) {
            partial_ = summed_ && gesturing && !change.items.empty() && summary_.count > 1 &&
                       summedRevision_ == revision_ && summedSelection_ == selectionVersion_;
            if (partial_) {
                ui->note_work(change.items.size());
                const CurveKeyPoint& one = items[summary_.first].point;
                if (turning) {
                    for (const std::uint32_t i : change.items) {
                        const CurveKeyPoint& p = items[i].point;
                        if (p.in != summary_.value[2]) summary_.mixed[2] = true;
                        if (p.out != summary_.value[3]) summary_.mixed[3] = true;
                        if (mode_of(p) != summary_.mode) summary_.mode = -1;
                    }
                } else {
                    summary_.scalable = bounds(change.items);
                }
                summary_.value = {one.t, one.value, one.in, one.out};
            } else {
                ui->note_work(picked_.size());
                summary_ = summarize(picked_);
            }
            summed_ = true;
            summedKeys_ = generation_;
            summedRevision_ = revision_;
            summedSelection_ = selectionVersion_;
        }
        return summary_;
    }

    // Around the keys of `of`.
    CanvasRect bounds(const std::vector<std::uint32_t>& of) const {
        double left = kCanvasLimit, right = -kCanvasLimit, low = kCanvasLimit, high = -kCanvasLimit;
        for (const std::uint32_t i : of) {
            const CurveKeyPoint& p = items[i].point;
            left = std::min(left, p.t), right = std::max(right, p.t);
            low = std::min(low, p.value), high = std::max(high, p.value);
        }
        return CanvasRect::between({left, low}, {right, high});
    }

    // The selected keys that have handles: the editable ones near what is seen, the first kMostHandles.
    template <class Fn>
    void for_handles(const CanvasTransform& t, Fn&& fn) {
        picked();
        const float reach = kHandleLength * scale;
        const double from = t.to_canvas(Vec2{-reach, 0.0f}).x, to = t.to_canvas(Vec2{size.x + reach, 0.0f}).x;
        std::size_t shown = 0;
        for (const Line& line : lines) {
            if (!line.info.editable || picked_.empty()) continue;
            auto it = std::lower_bound(line.order.begin(), line.order.end(), from,
                                       [&](std::uint32_t i, double at) { return items[i].point.t < at; });
            for (; it != line.order.end() && items[*it].point.t <= to; ++it) {
                if (!bits_[*it]) continue;
                if (shown++ == kMostHandles || !fn(*it)) return;
            }
        }
    }

    // The box around several selected keys, with the handles that scale them: left, right, bottom, top.
    struct ScaleBox {
        CanvasRect keys;
        Rect px;
        std::array<Vec2, 4> at;
        std::array<bool, 4> there;
    };
    std::optional<ScaleBox> scale_box(const CanvasTransform& t) {
        const Summary& s = summary();
        if (s.editable < 2) return std::nullopt;
        const CanvasRect all = *s.scalable;
        ScaleBox box;
        box.keys = all;
        box.px = t.to_px(all);
        const float out_ = 10.0f * scale;
        box.px = {box.px.x - out_, box.px.y - out_, box.px.w + 2.0f * out_, box.px.h + 2.0f * out_};
        const float midX = box.px.x + box.px.w * 0.5f, midY = box.px.y + box.px.h * 0.5f;
        box.at = {Vec2{box.px.x, midY}, Vec2{box.px.x + box.px.w, midY}, Vec2{midX, box.px.y + box.px.h},
                  Vec2{midX, box.px.y}};
        box.there = {all.w > 0.0, all.w > 0.0, all.h > 0.0, all.h > 0.0};
        return box;
    }

    void overlay(CanvasPainter& painter) {
        const CanvasTransform& t = painter.transform();
        const float unit = painter.scale(), hair = 1.0f / unit;
        if (props->enabled) {
            for_handles(t, [&](std::uint32_t i) {
                const Vec2 at = t.to_px(CanvasPoint{items[i].point.t, items[i].point.value});
                for (const bool in : {true, false}) {
                    if (!has_slopes(i, in)) continue;
                    const Vec2 end = handle_px(t, i, in);
                    painter.px_line(at, end, painter.color(ColorRole::TextDim), 1.0f);
                    painter.px_dot(end, 3.0f, painter.color(ColorRole::Selected));
                }
                return true;
            });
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
            change.names.push_back(item.name);
            change.before.push_back({lines[item.curve].source, item.point});
        }
        change.now = change.before;
        change.read = revision_;
        change.target.assign(ui->edit_target());
    }

    // A gesture that has not begun: a value that was being typed has reached the keys since the press, and is what
    // the gesture starts from.
    void read_again() {
        for (std::size_t k = 0; k < change.items.size(); ++k) change.before[k].key = items[change.items[k]].point;
        change.now = change.before;
        change.order.clear();
        if (gesture == Gesture::Scale && !change.items.empty()) scaled = bounds(change.items);
    }

    // Finds the keys of the gesture again, by curve and id, after the model was read anew. False: some are gone, and
    // only those still there are left in it.
    bool follow() {
        gone_ = false;
        if (change.read == revision_) return true;
        change.read = revision_;
        std::size_t kept = 0;
        for (std::size_t k = 0; k < change.items.size(); ++k) {
            const auto found = byName.find(change.names[k]);
            if (found == byName.end()) {
                gone_ = true;
                continue;
            }
            const std::size_t source = lines[items[found->second].curve].source;
            change.items[kept] = found->second;
            change.names[kept] = change.names[k];
            change.before[kept] = {source, change.before[k].key};
            change.now[kept] = {source, change.now[k].key};
            ++kept;
        }
        change.items.resize(kept);
        change.names.resize(kept);
        change.before.resize(kept);
        change.now.resize(kept);
        change.order.clear();
        return !gone_;
    }

    bool unchanged() const {
        for (std::size_t k = 0; k < change.now.size(); ++k)
            if (change.now[k].key != change.before[k].key) return false;
        return true;
    }

    void report(bool begins, bool ends, bool cancelled) {
        // A gesture whose keys are all gone is still cancelled.
        if (change.items.empty() && !(cancelled && gone_)) return;
        // A step that changes nothing is none: no Undo step of the host's for it.
        if (begins && ends && !cancelled && !out->edit && unchanged()) return;
        // A copy: the gesture ends, and what the host reads stays until the next build.
        reported_ = cancelled ? change.before : change.now;
        reportedTarget_ = change.target;
        CurveEdit edit{begins, ends, cancelled, reported_, reportedTarget_};
        if (out->edit) edit.started = edit.started || out->edit->started;
        out->edit = edit;
    }

    // The curves are another object's now (Ui::edit_retarget()): `held`, a gesture that goes on, is cancelled with the
    // keys as they were. The model, which is the new one, is not asked.
    void give_up(Change& held) {
        change = std::move(held);
        held.clear();
        report(false, false, true);
        change.clear();
    }

    // Keeps the changed keys of each curve apart from each other and from the rest, and inside its times: one that
    // lands on another goes on upwards.
    void separate() {
        const std::size_t n = change.items.size();
        std::vector<std::uint32_t>& sorted = change.order;
        if (sorted.size() != n) {
            sorted.resize(n);
            for (std::size_t k = 0; k < n; ++k) sorted[k] = std::uint32_t(k);
        }
        const auto earlier = [&](std::uint32_t a, std::uint32_t b) {
            const CurveKeyState &x = change.now[a], &y = change.now[b];
            if (x.curve != y.curve) return x.curve < y.curve;
            if (x.key.t != y.key.t) return x.key.t < y.key.t;
            return change.before[a].key.t < change.before[b].key.t;
        };
        // A move leaves them in their order: they are sorted when a gesture begins, and when a scale turns them over.
        if (!std::is_sorted(sorted.begin(), sorted.end(), earlier)) std::sort(sorted.begin(), sorted.end(), earlier);
        changed_.assign(items.size(), 0);
        for (const std::uint32_t i : change.items) changed_[i] = 1;
        std::size_t from = 0;
        while (from < n) {
            std::size_t to = from + 1;
            while (to < n && change.now[sorted[to]].curve == change.now[sorted[from]].curve) ++to;
            const Line& line = lines[items[change.items[sorted[from]]].curve];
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
                double& t = change.now[sorted[k]].key.t;
                t = std::max(t, line.minTime);
                if (last && t < *last + near_) t = *last + gap;
                while (const auto u = in_way(t)) t = *u + gap;
                last = t;
            }
            // Past the last time there is: back down from it.
            double ceiling = line.maxTime;
            for (std::size_t k = to; k-- > from;) {
                double& t = change.now[sorted[k]].key.t;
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
        // A key already past a limit does not push the others: only what is asked moves them, towards the limits.
        dt = std::max(std::min(low, 0.0), std::min(std::max(high, 0.0), dt));
        for (std::size_t k = 0; k < change.items.size(); ++k) {
            const CurveKeyPoint& was = change.before[k].key;
            change.now[k].key.t = canvas_clean(was.t + dt);
            change.now[k].key.value = canvas_clean(was.value + dv);
        }
        // A vertical move leaves every time as it is.
        if (dt != 0.0) separate();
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
            p.t = ft == 1.0 ? was.t : canvas_clean(pivotT + (was.t - pivotT) * ft);
            p.value = canvas_clean(pivotV + (was.value - pivotV) * fv);
            p.in = clean_slope((ft < 0.0 ? was.out : was.in) * fv / ft);
            p.out = clean_slope((ft < 0.0 ? was.in : was.out) * fv / ft);
        }
        if (ft != 1.0) separate();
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

    static bool sets_slopes(const CurveInfo& info) {
        return allows(info, CurveMode::Free) || allows(info, CurveMode::Broken);
    }

    // Sets one slope of a key: a free key keeps both the same, an automatic one becomes free. Only the kinds its curve
    // has are picked: where there is no free one, a side of a broken key.
    static void set_slope(CurveKeyPoint& p, bool in, double slope, bool oneSide, const CurveInfo& info) {
        if (!sets_slopes(info)) return;
        const bool broken = allows(info, CurveMode::Broken) &&
                            (oneSide || p.handles == CurveHandles::Broken || !allows(info, CurveMode::Free));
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

    // The curve within a few pixels of a point; of two as near, the one that can be edited.
    std::optional<std::uint32_t> curve_near(CanvasPoint at) const {
        const double sy = std::abs(transform().sy);
        std::optional<std::uint32_t> found;
        double away = double(kNearCurve * scale);
        for (std::uint32_t c = 0; c < lines.size(); ++c) {
            if (lines[c].order.empty()) continue;
            const double d = std::abs(value_at(lines[c], at.x) - at.y) * sy;
            const bool nearer = d < away || (d <= away && (!found || lines[c].info.editable));
            if (nearer) found = c, away = d;
        }
        return found;
    }

    // How far the nearest key is from `px`, among those the canvas would take a press for.
    double key_distance(const CanvasTransform& t, Vec2 px) const {
        const float reach = kKeyHit * 0.5f * scale;
        const double from = t.to_canvas(Vec2{px.x - reach, px.y}).x, to = t.to_canvas(Vec2{px.x + reach, px.y}).x;
        double best = std::numeric_limits<double>::infinity();
        for (const Line& line : lines) {
            auto it = std::lower_bound(line.order.begin(), line.order.end(), from,
                                       [&](std::uint32_t i, double at) { return items[i].point.t < at; });
            for (; it != line.order.end() && items[*it].point.t <= to; ++it) {
                const Vec2 k = t.to_px(CanvasPoint{items[*it].point.t, items[*it].point.value});
                if (std::abs(k.x - px.x) <= reach && std::abs(k.y - px.y) <= reach)
                    best = std::min(best, double(std::hypot(k.x - px.x, k.y - px.y)));
            }
        }
        return best;
    }

    // ---- CanvasTool -------------------------------------------------------------------------------------------------
    // However many times it was pressed: a double click on a handle is the handle's too.
    bool press(CanvasPoint at, std::uint8_t modifiers, int) override {
        const CanvasTransform t = transform();
        const Vec2 px = t.to_px(at);
        if (px.x < wide_px() || px.y < thick_px() + strip_px()) return true;  // a ruler or the strip
        stale_ = true;
        waits = typed;
        late.reset();
        const float reach = kHandleHit * scale;
        const auto from_px = [&](Vec2 end) { return std::hypot(px.x - end.x, px.y - end.y); };
        const double key = key_distance(t, px);  // a key nearer than the tip of a handle takes the press
        const auto takes = [&](Vec2 end) { return from_px(end) <= reach && double(from_px(end)) <= key; };
        bool taken = false;
        for_handles(t, [&](std::uint32_t i) {
            if (!sets_slopes(lines[items[i].curve].info)) return true;
            for (const bool in : {false, true}) {
                if (!has_slopes(i, in) || !takes(handle_px(t, i, in))) continue;
                begin({i});
                gesture = Gesture::Handle;
                handleIn = in;
                alone = (modifiers & mods::kAlt) != 0;
                pressAt = at;
                started = false;
                taken = true;
                return false;
            }
            return true;
        });
        if (taken) return true;
        if (const auto box = scale_box(t)) {
            for (std::size_t k = 0; k < 4; ++k) {
                if (!box->there[k] || !takes(box->at[k])) continue;
                begin(picked());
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
        const bool sameBuild = std::exchange(waits, false);  // the first call is in the build of the press
        if (!follow()) cancelled = true;
        if (cancelled) {
            if (started) report(false, false, true);
        } else if (at.x != pressAt.x || at.y != pressAt.y || started) {
            if (!started && sameBuild) {
                if (ended) late = at;
                ui->invalidate();
                return;
            }
            if (!started) read_again();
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
            // A first step that changes nothing is not reported: the gesture has not begun.
            if (started || !unchanged()) {
                report(!started, ended, false);
                started = true;
            }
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
        stale_ = true;
        pick_mode(CurveMode(int(in.key) - int(UiKey::Num1)));
        return true;
    }

    bool key(const FieldInput& in) override {
        const std::uint8_t primary = ui->input_settings().mac ? mods::kSuper : mods::kCtrl;
        if ((in.modifiers & (mods::kAlt | primary)) != 0 || moving || gesture != Gesture::None) return false;
        const bool shift = (in.modifiers & mods::kShift) != 0;
        stale_ = true;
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
            begin(picked());
            if (change.items.empty()) return true;
            double lo = kCanvasLimit, hi = -kCanvasLimit, vlo = kCanvasLimit, vhi = -kCanvasLimit;
            for (const CurveKeyState& s : change.before) {
                lo = std::min(lo, s.key.t), hi = std::max(hi, s.key.t);
                vlo = std::min(vlo, s.key.value), vhi = std::max(vhi, s.key.value);
            }
            // Keys with no extent along the axis have nothing to scale.
            if (shift ? !(vhi > vlo) : !(hi > lo)) {
                change.clear();
                return true;
            }
            const double f = in.key == UiKey::LeftBracket ? 1.0 / 1.1 : 1.1;
            scale_by((lo + hi) * 0.5, (vlo + vhi) * 0.5, shift ? 1.0 : f, shift ? f : 1.0);
            report(true, true, false);
            change.clear();
            return true;
        }
        const bool across = in.key == UiKey::Left || in.key == UiKey::Right;
        if (!across && in.key != UiKey::Up && in.key != UiKey::Down) return false;
        if (summary().editable == 0) return false;
        // A key held down is one build of several repeats.
        const CanvasTransform t = transform();
        const double step =
            across && fps > 0.0 ? 1.0 / fps : canvas_grid_step(std::abs(across ? t.sx : t.sy), 8.0 * double(scale));
        const double way = in.key == UiKey::Left || in.key == UiKey::Down ? -1.0 : 1.0;
        (across ? nudge.x : nudge.y) += way * step * (shift ? 10.0 : 1.0);
        begin(picked());
        shift_by(nudge.x, nudge.y);
        report(true, true, false);
        return true;
    }

    void selection_is(std::uint64_t version) override { selectionVersion_ = version; }

    std::uint64_t drawn() const override {
        Stamp s;
        s.add(generation_).add(fps).add(std::uint64_t(props->enabled ? 1 : 0));
        s.add(props->playhead ? *props->playhead : 0.5).add(std::uint64_t(props->playhead ? 1 : 0));
        s.add(props->stripRevision).add(double(strip_px()));
        s.add(selectionVersion_);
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

    void place(Line& line) const {
        line.at.resize(line.order.size());
        for (std::size_t k = 0; k < line.order.size(); ++k) {
            const CurveKeyPoint& p = items[line.order[k]].point;
            line.at[k] = {p.t, p.value};
        }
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
            place(line);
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
    std::string reportedTarget_;
    std::vector<std::uint32_t> scratch_, picked_, steps_;
    std::vector<std::size_t> breaks_;  // where each piece of path_ begins
    std::vector<std::uint8_t> bits_;   // by item: is selected
    mutable std::vector<bool> marks_;  // of this picture: the cells a selected mark of a dense curve is in
    std::size_t markCols_ = 0, markRows_ = 0;
    std::uint64_t selectionVersion_ = 0, pickedSelection_ = 0, pickedRead_ = 0, summedKeys_ = 0;
    bool stale_ = true, summed_ = false, gone_ = false;
    Summary summary_;
    std::uint64_t summedRevision_ = 0, summedSelection_ = 0;
    bool partial_ = false;  // summary_ was brought up to a gesture, not made anew
    std::vector<double> given_;
    std::vector<std::uint8_t> changed_;
    std::vector<double> times_, unknown_, values_, rest_;
    std::vector<Vec2> path_;
};

struct CurveState {
    std::shared_ptr<CurveCanvas> canvas;
    CanvasView view;
    Selection selection;
    std::optional<CanvasView> onNothing;  // the view of a model with no keys: fitted again when it gets some
    // Of each number field, while it is dragged or typed in: the keys it changes, whatever is selected meanwhile,
    // whether the host was told of the gesture, and whether its keys went away under it.
    std::array<Change, 4> held;
    std::array<bool, 4> told{};
    std::array<std::uint8_t, 4> lost{};  // 1: while typed in, 2: while dragged
    std::optional<CurveMode> picked;     // chosen, and not told to the host yet
};

enum class Field : std::uint8_t { Time, Value, In, Out };

// A grid for what a number field changes, from what is seen.
double field_step(const CurveCanvas& curves, Field what) {
    const CanvasTransform t = curves.transform();
    const double sx = std::abs(t.sx), sy = std::abs(t.sy), px = 8.0 * double(curves.scale);
    if (what == Field::Time) return curves.fps > 0.0 ? 1.0 / curves.fps : canvas_grid_step(sx, px);
    if (what == Field::Value) return canvas_grid_step(sy, px);
    // The tip of a handle moves a couple of pixels.
    return canvas_grid_step(double(kHandleLength * curves.scale) * sy / sx, 2.0 * double(curves.scale));
}

// The number fields and the mode of the selected keys.
void curve_fields(Ui& ui, CurveState& state, const CurveEditorProps& props) {
    CurveCanvas& curves = *state.canvas;

    // The keys a field holds are followed through the model, and its gesture ends when some are gone.
    for (std::size_t f = 0; f < state.held.size(); ++f) {
        if (state.held[f].items.empty()) continue;
        curves.change = std::move(state.held[f]);
        const bool there = curves.follow();
        if (!there && state.told[f]) curves.report(false, false, true);
        if (!there && (state.told[f] || curves.change.items.empty())) {
            state.lost[f] = state.told[f] ? 2 : 1;
            state.told[f] = false;
            curves.change.clear();
        }
        state.held[f] = std::move(curves.change);
        curves.change.clear();
    }

    const Summary& all = curves.summary();
    const bool none = all.count == 0, several = all.count > 1;
    const bool locked = all.editable == 0;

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
        which.text = Text("toolui.curves.several"_k, Json{{"count", all.count}});
    else
        which.text = literal_text(curves.lines[curves.items[all.first].curve].info.name);
    label(ui, "which", which);

    const auto field = [&](const char* key, Field what, Text name, Text reason) {
        const std::size_t f = std::size_t(what);
        Change& held = state.held[f];
        const bool holding = !held.items.empty();
        // Of the keys the field holds, or of the selected ones.
        Summary own;
        if (holding) own = curves.summarize(held.items);
        const Summary& s = holding ? own : curves.summary();
        const bool slope = what == Field::In || what == Field::Out;
        const std::size_t way = what == Field::Out ? 1 : 0;

        NumberFieldProps number;
        number.name = name;
        number.layout.width = 80.0f;
        number.step = field_step(curves, what);
        number.decimals = 3;
        for (double covered = number.step * 1000.0; number.decimals < 9 && covered < 1.0 - 1.0e-9; covered *= 10.0)
            ++number.decimals;
        if (s.count) number.value = s.value[f];
        number.mixed = s.mixed[f];
        if (what == Field::Time && s.count) {
            const Line& line = curves.lines[curves.items[s.first].curve];
            number.min = line.minTime;
            number.max = line.maxTime;
        }
        number.enabled =
            props.enabled && s.editable > 0 && !(what == Field::Time && s.count > 1) && (!slope || s.sloped[way]);
        if (!number.enabled)
            number.reason = !props.enabled            ? props.reason
                            : s.count == 0            ? Text("toolui.curves.none"_k)
                            : s.editable == 0         ? Text("toolui.curves.locked"_k)
                            : slope && s.refused[way] ? Text("toolui.curves.mode_off"_k)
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

        const bool news = got.changed || got.committed || got.cancelled;
        if (state.lost[f]) {
            // What is left of the gesture that was cancelled changes nothing.
            if (got.committed || got.cancelled || (state.lost[f] == 1 && !got.typing)) state.lost[f] = 0;
            return;
        }
        if (!news && (holding || !got.typing)) {
            if (!got.typing && !state.told[f]) held.clear();  // the typing ended with nothing
            return;
        }
        if (holding) {
            curves.change = std::move(held);
        } else {
            std::vector<std::uint32_t> taken;
            for (const std::uint32_t i : curves.picked())
                if (!slope || (curves.has_slopes(i, what == Field::In) &&
                               CurveCanvas::sets_slopes(curves.lines[curves.items[i].curve].info)))
                    taken.push_back(i);
            curves.begin(taken);
        }
        bool& told = state.told[f];
        if (got.cancelled) {
            if (told) curves.report(false, false, true);
        } else if (news) {
            double v = canvas_clean(got.value);
            if (what == Field::Time && curves.fps > 0.0) {
                const double frame = std::round(v * curves.fps) / curves.fps;
                if (std::abs(v - frame) <= kFrameError) v = frame;
            }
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
            if (told || got.committed || !curves.unchanged()) {
                curves.report(!told, got.committed, false);
                told = true;
            }
        }
        if (got.committed || got.cancelled) {
            held.clear();
            told = false;
        } else {
            held = std::move(curves.change);
        }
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
    for (std::size_t m = 0; m < kinds.size(); ++m) {
        Choice choice{kinds[m].first, kinds[m].second, std::nullopt};
        choice.enabled = none || (all.modes & curve_mode_bit(CurveMode(m))) != 0;
        if (!choice.enabled) choice.reason = "toolui.curves.mode_off"_k;
        mode.choices.push_back(std::move(choice));
    }
    if (all.mode >= 0) mode.value = kinds[std::size_t(all.mode)].first;
    mode.enabled = props.enabled && !none && !locked;
    if (!mode.enabled)
        mode.reason = !props.enabled ? props.reason
                      : none         ? Text("toolui.curves.none"_k)
                                     : Text("toolui.curves.locked"_k);
    const ChoiceResult chosen = segmented(ui, "mode", mode);
    if (chosen.changed) {
        for (std::size_t m = 0; m < kinds.size(); ++m)
            if (chosen.value == kinds[m].first) state.picked = CurveMode(m);
    }
    // A build reports one edit. Where a field already has one (its text was committed by the click on a mode), the
    // mode waits for the next build, and so changes the keys as the host then has them.
    if (state.picked && !curves.out->edit) {
        curves.pick_mode(*state.picked);
        state.picked.reset();
    } else if (state.picked) {
        ui.invalidate();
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
    // Another object: what was being done to the keys of the one before is given up, before its curves are read.
    if (ui.edit_retarget(id)) {
        if (curves.moving) curves.give_up(curves.change);
        for (std::size_t f = 0; f < state.held.size(); ++f)
            if (state.told[f]) curves.give_up(state.held[f]);
        curves.change.clear();
        curves.moving = false;
        curves.gesture = Gesture::None;
        state.held = {};
        state.told = {};
        state.lost = {};
        state.picked.reset();
    }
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
    canvas.selectionRevision = props.selectionRevision;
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
    canvas.takesWheel = props.takesWheel;
    canvas.reason = props.reason;
    canvas.movable = props.enabled;
    canvas.layout.grow = 1.0f;

    if (curves.late) curves.drag(*std::exchange(curves.late, std::nullopt), true, false);
    curves.typed = std::any_of(state.held.begin(), state.held.end(), [](const Change& c) { return !c.items.empty(); });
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
            curves.moving = !move.ended;
        }
        if (!curves.follow()) {
            // Keys of the move are gone: it is over, and what is left of it goes back.
            curves.report(false, false, true);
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
            // On a curve that cannot be edited it is that curve's: no other one gets a key.
            if (c && curves.lines[*c].info.editable)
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
