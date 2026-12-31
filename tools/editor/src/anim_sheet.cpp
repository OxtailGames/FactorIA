#include "anim_sheet.h"

#include <algorithm>
#include <charconv>
#include <cmath>

#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

using toolui::CanvasPainter;
using toolui::CanvasPoint;
using toolui::CanvasTextLook;
using toolui::ColorRole;

namespace {
constexpr double kGrab = 6.0;  // logical pixels around a mark that still press it
constexpr double kPad = 12.0;  // between the names and the first second

std::pair<std::size_t, std::size_t> between(const std::vector<double>& t, double a, double b) {
    const auto lo = std::lower_bound(t.begin(), t.end(), a);
    const auto hi = std::upper_bound(lo, t.end(), b);
    return {static_cast<std::size_t>(lo - t.begin()), static_cast<std::size_t>(hi - t.begin())};
}

double ruler_step(double pps) {
    for (const double s : {0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 30.0, 60.0, 120.0, 300.0})
        if (s * pps >= 60.0) return s;
    return 600.0;
}

void mark(CanvasPainter& painter, float x, float cy, SheetShape shape, Color color, float room) {
    const float s = painter.scale();
    // Too many to tell one from the next: a tick each.
    if (room < 6.0f * s) {
        painter.px_box(Rect{std::floor(x - s * 0.5f), cy - 5.0f * s, std::max(1.0f, s), 10.0f * s}, color);
        return;
    }
    const float r = 3.0f * s;
    switch (shape) {
        case SheetShape::Square: painter.px_box(Rect{x - 3.5f * s, cy - 3.5f * s, 7.0f * s, 7.0f * s}, color); break;
        case SheetShape::Circle: painter.px_dot(Vec2{x, cy}, 4.0f, color); break;
        case SheetShape::Hexagon: {
            const std::array<Vec2, 7> p{{{x - r, cy},
                                         {x - r * 0.5f, cy - r},
                                         {x + r * 0.5f, cy - r},
                                         {x + r, cy},
                                         {x + r * 0.5f, cy + r},
                                         {x - r * 0.5f, cy + r},
                                         {x - r, cy}}};
            painter.px_path(p, color, 3.0f);
            break;
        }
        default: {
            const std::array<Vec2, 5> p{{{x, cy - r}, {x + r, cy}, {x, cy + r}, {x - r, cy}, {x, cy - r}}};
            painter.px_path(p, color, 3.0f);
            break;
        }
    }
}
}  // namespace

toolui::CanvasViewResult AnimSheet::declare(toolui::Ui& ui, std::string_view key, const SheetProps& props) {
    id_ = ui.child_id(key);
    const Rect last = ui.last_rect(id_);
    scale_ = ui.scale();
    rect_ = last;
    gutter_ = props.gutter;
    minPps_ = props.minPps;
    maxPps_ = props.maxPps;
    canEdit_ = props.canEdit;
    playhead_ = props.playhead;
    width_ = last.w > 0.0f ? double(last.w) / double(scale_) : 0.0;
    height_ = last.h > 0.0f ? double(last.h) / double(scale_) : 0.0;
    if (fit_ && width_ > 0.0) {
        view_.zoomX =
            std::clamp((width_ - double(gutter_) - 2.0 * kPad) / std::max(0.1, data.duration), minPps_, maxPps_);
        view_.x = -(double(gutter_) + kPad) / view_.zoomX;
        view_.y = -double(top());
        fit_ = false;
        ++stamp_;
    } else if (fit_) {
        ui.invalidate();  // the next build knows its width
    }

    toolui::CanvasViewProps canvas;
    canvas.name = props.name;
    canvas.tooltip = props.tooltip;
    canvas.model = &noItems_;
    canvas.view = &view_;
    canvas.axes = toolui::CanvasAxes::X;
    canvas.limits.minZoomX = minPps_;
    canvas.limits.maxZoomX = maxPps_;
    canvas.grid = false;
    canvas.movable = false;
    canvas.multiple = false;
    canvas.wheelZooms = false;
    canvas.tool = this;
    canvas.underlay = [this](CanvasPainter& painter) { paint(painter); };
    canvas.drawRevision = 1;
    canvas.layout = props.layout;
    const double gutter = gutter_, head = top(), rows = double(data.rows.size()) * kRow, duration = data.duration;
    const float scale = scale_;
    canvas.constrain = [gutter, head, rows, duration, scale](toolui::CanvasView& view, Vec2 sizePx) {
        view.request = toolui::CanvasRequest::None;
        view.zoomY = 1.0;
        const double unit = view.zoomX > 0.0 ? view.zoomX : 1.0;
        const double first = -(gutter + kPad) / unit;
        view.x = std::clamp(view.x, first, std::max(first, std::max(duration, 1.0) - gutter / unit));
        view.y = std::clamp(view.y, -head, std::max(-head, rows - double(sizePx.y / scale)));
    };
    const double t = props.playhead;
    canvas.content = [this, t](toolui::Ui& u, const toolui::CanvasTransform& transform) {
        this->head(u, transform, t);
    };
    return toolui::canvas_view(ui, key, canvas);
}

void AnimSheet::head(toolui::Ui& ui, const toolui::CanvasTransform& transform, double t) {
    const float s = ui.scale();
    const float x = transform.to_px(CanvasPoint{t, 0.0}).x;
    const float height = static_cast<float>(height_) * s;
    const float unit = std::max(1.0f, std::floor(s)), cap = std::floor(4.0f * s);
    const Color color = ui.theme().color(ColorRole::Text);
    if (!(height > 0.0f)) return;
    if (!head_ || head_->height != height || head_->width != cap * 2.0f + unit ||
        head_->over.front().color.to_rgba8() != color.to_rgba8()) {
        auto line = std::make_shared<toolui::Canvas>();
        line->width = cap * 2.0f + unit;
        line->height = height;
        line->over.push_back({Rect{cap, 0.0f, unit, height}, color, 0.0f});
        line->over.push_back({Rect{0.0f, 0.0f, line->width, cap * 1.5f}, color, unit});
        head_ = std::move(line);
    }
    if (x < gutter_ * s) return;
    toolui::NodeDesc desc;
    desc.kind = "playhead";
    desc.canvas = head_;
    desc.placed = toolui::Placed{Vec2{std::floor(x) - cap, 0.0f}};
    desc.layout.width = head_->width / s;
    desc.layout.height = height / s;
    desc.input.passThrough = true;
    ui.leaf("playhead", desc);
}

void AnimSheet::paint(CanvasPainter& painter) {
    ++pictures_;
    keysDrawn_ = rowsDrawn_ = 0;
    const float s = painter.scale();
    const Vec2 size = painter.size_px();
    const toolui::Theme& theme = painter.theme();
    const double pps = view_.zoomX;
    const float gutter = gutter_ * s, ruler = kRuler * s, head = top() * s, rowH = kRow * s;
    const float hair = std::max(1.0f, std::floor(s));
    const auto px = [&](double t) { return static_cast<float>((t - view_.x) * pps) * s; };
    const auto py = [&](std::size_t r) { return static_cast<float>(double(r) * kRow - view_.y) * s; };
    const double height = double(size.y / s), width = double(size.x / s);
    const std::size_t count = data.rows.size();
    const auto first = static_cast<std::size_t>(std::max(0.0, std::floor((view_.y + top()) / kRow)));
    const auto last = std::min(count, static_cast<std::size_t>(std::max(0.0, std::ceil((view_.y + height) / kRow))));
    const double from = view_.x + gutter_ / pps, to = view_.x + width / pps;

    for (std::size_t r = first; r < last; ++r) {
        const SheetRow& row = data.rows[r];
        if (row.picked)
            painter.px_box(Rect{0.0f, py(r), size.x, rowH}, painter.color(ColorRole::Hover));
        else if (row.header)
            painter.px_box(Rect{0.0f, py(r), size.x, rowH}, painter.color(ColorRole::Raised));
        painter.px_box(Rect{0.0f, py(r) + rowH - hair, size.x, hair}, painter.color(ColorRole::Line, 0.6f));
    }
    const bool frames = data.fps > 0 && pps / data.fps >= 8.0;
    const double step = frames ? 1.0 / data.fps : ruler_step(pps);
    for (double i = std::ceil(std::max(0.0, from) / step); i * step <= to; i += 1.0)
        painter.px_box(Rect{std::floor(px(i * step)), head, hair, size.y - head}, painter.color(ColorRole::Line, 0.5f));
    const float end = px(data.duration);
    if (end < size.x) {
        const float x = std::max(end, gutter);
        painter.px_box(Rect{x, head, size.x - x, size.y - head}, painter.color(ColorRole::Sunken, 0.6f));
        painter.px_box(Rect{std::floor(end), 0.0f, hair, size.y}, painter.color(ColorRole::LineStrong));
    }

    for (std::size_t r = first; r < last; ++r) {
        ++rowsDrawn_;
        for (const auto& bar : data.rows[r].stance)
            if (bar[1] >= from && bar[0] <= to)
                painter.px_box(
                    Rect{px(bar[0]), py(r) + 2.0f * s, std::max(hair, px(bar[1]) - px(bar[0])), rowH - 4.0f * s},
                    painter.color(ColorRole::Ok, 0.22f));
        paint_keys(painter, r, py(r));
    }

    // The names, over what scrolls under them.
    painter.px_box(Rect{0.0f, head, gutter, size.y - head}, painter.color(ColorRole::Surface));
    for (std::size_t r = first; r < last; ++r) {
        const SheetRow& row = data.rows[r];
        const float y = py(r);
        if (row.picked || row.header)
            painter.px_box(Rect{0.0f, y, gutter, rowH},
                           painter.color(row.picked ? ColorRole::Hover : ColorRole::Raised));
        float x = (8.0f + 10.0f * static_cast<float>(row.indent)) * s;
        if (row.header) {
            const float cx = x + 3.0f * s, cy = y + rowH * 0.5f, a = 3.0f * s;
            const std::array<Vec2, 3> open{{{cx - a, cy - a * 0.5f}, {cx, cy + a * 0.5f}, {cx + a, cy - a * 0.5f}}};
            const std::array<Vec2, 3> shut{{{cx - a * 0.5f, cy - a}, {cx + a * 0.5f, cy}, {cx - a * 0.5f, cy + a}}};
            painter.px_path(row.open ? open : shut, painter.color(ColorRole::TextDim), 1.25f);
            x += 12.0f * s;
        }
        CanvasTextLook look;
        look.bold = row.header;
        look.maxWidth = std::max(8.0f, gutter_ - x / s - 4.0f);
        const Rect clip{0.0f, std::max(y, head), gutter - 2.0f * s, rowH};
        if (!row.label.empty()) {
            const Vec2 used = painter.px_text(Vec2{x, y + 3.0f * s}, row.label, look, clip);
            x += used.x + 8.0f * s;
        }
        if (!row.sub.empty() && x < gutter - 12.0f * s) {
            look.bold = false;
            look.color = ColorRole::TextDim;
            look.maxWidth = std::max(8.0f, gutter_ - x / s - 4.0f);
            painter.px_text(Vec2{x, y + 3.0f * s}, row.sub, look, clip);
        }
        painter.px_box(Rect{0.0f, y + rowH - hair, gutter, hair}, painter.color(ColorRole::Line, 0.6f));
    }
    painter.px_box(Rect{gutter - hair, 0.0f, hair, size.y}, painter.color(ColorRole::Line));

    // The lanes of markers and the ruler stay at the top.
    painter.px_box(Rect{0.0f, 0.0f, size.x, head}, painter.color(ColorRole::Surface));
    for (std::size_t l = 0; l < data.lanes.size(); ++l) {
        const SheetLane& lane = data.lanes[l];
        const float y = ruler + kLane * s * static_cast<float>(l), cy = y + kLane * s * 0.5f;
        CanvasTextLook look;
        look.color = ColorRole::TextDim;
        painter.px_text(Vec2{8.0f * s, y + 2.0f * s}, lane.label, look);
        for (std::size_t i = 0; i < lane.items.size(); ++i) {
            const SheetLaneItem& item = lane.items[i];
            const bool carried = drag_ == Drag::Lane && travelled_ && pressed_.lane == static_cast<int>(l) &&
                                 pressed_.item == static_cast<int>(i);
            const float x = px(carried ? laneT_ : item.t);
            if (x < gutter - 4.0f * s || x > size.x + 4.0f * s) continue;
            const Color color = lane.selected == static_cast<int>(i) ? painter.color(ColorRole::Selected)
                                : item.colour >= 0
                                    ? theme.syntax[static_cast<std::size_t>(item.colour) % theme.syntax.size()]
                                    : painter.color(ColorRole::Text, item.faint ? 0.45f : 1.0f);
            const float a = 4.0f * s;
            const std::array<Vec2, 4> p{{{x - a, cy - a}, {x + a, cy - a}, {x, cy + a * 0.7f}, {x - a, cy - a}}};
            painter.px_path(p, color, 2.0f);
            // The words only when there is room before the next one.
            const float next = i + 1 < lane.items.size() ? px(lane.items[i + 1].t) : size.x;
            const float room = (next - x) / s - 16.0f;
            if (!item.label.empty() && room > 24.0f) {
                CanvasTextLook words;
                words.color = ColorRole::TextDim;
                words.maxWidth = std::min(room, 160.0f);
                painter.px_text(Vec2{x + 8.0f * s, y + 2.0f * s}, item.label, words);
            }
        }
        painter.px_box(Rect{0.0f, y + kLane * s - hair, size.x, hair}, painter.color(ColorRole::Line));
    }
    painter.px_box(Rect{gutter - hair, 0.0f, hair, head}, painter.color(ColorRole::Line));
    const double tick = ruler_step(pps);
    CanvasTextLook dim;
    dim.color = ColorRole::TextDim;
    if (data.fps > 0 && pps / data.fps >= 6.0)
        for (double i = std::ceil(std::max(0.0, from) * data.fps); i / data.fps <= to; i += 1.0)
            painter.px_box(Rect{std::floor(px(i / data.fps)), ruler - 4.0f * s, hair, 4.0f * s},
                           painter.color(ColorRole::LineStrong));
    for (double i = std::ceil(std::max(0.0, from) / tick); i * tick <= to; i += 1.0) {
        const float x = std::floor(px(i * tick));
        painter.px_box(Rect{x, ruler - 8.0f * s, hair, 8.0f * s}, painter.color(ColorRole::LineStrong));
        painter.px_text(Vec2{x + 3.0f * s, 2.0f * s}, toolui::canvas_tick_label(i * tick, tick) + "s", dim);
    }
    painter.px_box(Rect{0.0f, ruler - hair, size.x, hair}, painter.color(ColorRole::Line));

    if (drag_ == Drag::Box && travelled_) {
        const float x0 = px(std::min(from_.x, to_.x)), x1 = px(std::max(from_.x, to_.x));
        const float y0 = static_cast<float>(std::min(from_.y, to_.y) - view_.y) * s;
        const float y1 = static_cast<float>(std::max(from_.y, to_.y) - view_.y) * s;
        const Rect box{std::max(x0, gutter), std::max(y0, head), std::max(0.0f, x1 - std::max(x0, gutter)),
                       std::max(0.0f, y1 - std::max(y0, head))};
        painter.px_box(box, painter.color(ColorRole::Selected, 0.15f));
        painter.px_border(box, painter.color(ColorRole::SelectedLine));
    }
}

void AnimSheet::paint_keys(CanvasPainter& painter, std::size_t r, float y) {
    if (!host) return;
    const SheetKeys& keys = host->keys(r);
    if (keys.t.empty()) return;
    const float s = painter.scale();
    const toolui::Theme& theme = painter.theme();
    const double pps = view_.zoomX, width = double(painter.size_px().x / s);
    const double from = view_.x + (gutter_ - kGrab) / pps, to = view_.x + (width + kGrab) / pps;
    const float cy = y + kRow * s * 0.5f;
    const int colour = data.rows[r].colour;
    const Color plain = colour >= 0 ? theme.syntax[static_cast<std::size_t>(colour) % theme.syntax.size()]
                                    : painter.color(ColorRole::Text, data.rows[r].header ? 0.7f : 0.9f);
    const Color picked = painter.color(ColorRole::Selected);
    const bool moving = drag_ == Drag::Keys && travelled_ && !move_.still();

    // Keys that would fall on one pixel are one mark; `at` puts a time where it is drawn.
    const auto run = [&](std::size_t i, std::size_t end, auto&& at, auto&& draw) {
        float behind = -1e9f;
        while (i < end) {
            const float x = static_cast<float>((at(keys.t[i]) - view_.x) * pps) * s;
            std::size_t j = i + 1;
            if (j < end && static_cast<float>((at(keys.t[j]) - view_.x) * pps) * s < x + s) {
                // The first key a pixel further on, found without reading the ones between.
                std::size_t lo = j, hi = end;
                while (lo < hi) {
                    const std::size_t mid = lo + (hi - lo) / 2;
                    if (static_cast<float>((at(keys.t[mid]) - view_.x) * pps) * s < x + s)
                        lo = mid + 1;
                    else
                        hi = mid;
                }
                j = lo;
            }
            const float ahead = j < end ? static_cast<float>((at(keys.t[j]) - view_.x) * pps) * s - x : 1e9f;
            draw(i, j, x, std::min(ahead, x - behind));
            behind = x;
            i = j;
        }
    };
    const auto shape = [&](std::size_t i) { return keys.shape.empty() ? SheetShape::Diamond : keys.shape[i]; };

    const auto [first, last] = between(keys.t, from, to);
    run(
        first, last, [](double t) { return t; },
        [&](std::size_t i, std::size_t j, float x, float room) {
            const bool sel = host->selected(r, i, j);
            Color color = sel ? picked : plain;
            if (moving && sel) color.a *= 0.35f;
            mark(painter, x, cy, shape(i), color, room);
            ++keysDrawn_;
        });
    if (!moving || !(move_.scale > 0.0)) return;
    const auto source = [&](double t) { return (t - move_.dt - move_.anchor) / move_.scale + move_.anchor; };
    const auto [a, b] = between(keys.t, source(from), source(to));
    run(
        a, b, [&](double t) { return move_.at(t); },
        [&](std::size_t i, std::size_t j, float x, float room) {
            if (!host->selected(r, i, j)) return;
            mark(painter, x, cy, shape(i), picked, room);
            ++keysDrawn_;
        });
}

SheetHit AnimSheet::hit(CanvasPoint at) const {
    SheetHit h;
    h.t = at.x;
    const double pps = view_.zoomX > 0.0 ? view_.zoomX : 1.0;
    const double sx = (at.x - view_.x) * pps, sy = at.y - view_.y;
    if (sy < kRuler) {
        if (sx >= gutter_) h.kind = SheetHit::Kind::Ruler;
        return h;
    }
    if (sy < top()) {
        h.lane = std::clamp(static_cast<int>((sy - kRuler) / kLane), 0, static_cast<int>(data.lanes.size()) - 1);
        if (sx < gutter_) return h;
        h.kind = SheetHit::Kind::Lane;
        const auto& items = data.lanes[static_cast<std::size_t>(h.lane)].items;
        double best = kGrab + 1.0;
        for (std::size_t i = 0; i < items.size(); ++i) {
            const double off = std::abs((items[i].t - at.x) * pps);
            if (off < best) {
                best = off;
                h.item = static_cast<int>(i);
                h.kind = SheetHit::Kind::LaneItem;
            }
        }
        return h;
    }
    const double row = std::floor(at.y / kRow);
    if (row >= double(data.rows.size())) {
        h.kind = sx >= gutter_ ? SheetHit::Kind::Below : SheetHit::Kind::None;
        return h;
    }
    if (row < 0.0) return h;
    h.row = static_cast<int>(row);
    const SheetRow& r = data.rows[static_cast<std::size_t>(h.row)];
    if (sx < gutter_) {
        h.kind = SheetHit::Kind::RowName;
        h.fold = r.header && sx < 22.0 + 10.0 * r.indent;
        return h;
    }
    h.kind = SheetHit::Kind::Row;
    if (!host) return h;
    const std::vector<double>& t = host->keys(static_cast<std::size_t>(h.row)).t;
    const auto [first, last] = between(t, at.x - kGrab / pps, at.x + kGrab / pps);
    double best = 1e18;
    for (std::size_t i = first; i < last; ++i) {
        const double off = std::abs(t[i] - at.x);
        if (off < best) {
            best = off;
            h.key = static_cast<int>(i);
            h.kind = SheetHit::Kind::Key;
        }
    }
    return h;
}

bool AnimSheet::press(CanvasPoint at, std::uint8_t modifiers, int presses) {
    if (!host) return true;
    cancel();
    pressed_ = hit(at);
    from_ = to_ = at;
    mods_ = modifiers;
    travelled_ = false;
    move_ = {};
    const bool shift = (modifiers & toolui::mods::kShift) != 0;
    const auto row = static_cast<std::size_t>(std::max(0, pressed_.row));
    const auto lane = static_cast<std::size_t>(std::max(0, pressed_.lane));
    ++stamp_;
    switch (pressed_.kind) {
        case SheetHit::Kind::Ruler:
            drag_ = Drag::Scrub;
            host->scrub(host->snapped(at.x));
            break;
        case SheetHit::Kind::Lane:
        case SheetHit::Kind::LaneItem:
            if (presses == 2) {
                host->double_lane(lane, pressed_.item, host->snapped(at.x));
                break;
            }
            host->pick_lane(lane, pressed_.item);
            if (pressed_.item >= 0 && canEdit_) {
                drag_ = Drag::Lane;
                laneT_ = data.lanes[lane].items[static_cast<std::size_t>(pressed_.item)].t;
            }
            break;
        case SheetHit::Kind::RowName: host->click_row(row, shift, pressed_.fold); break;
        case SheetHit::Kind::Key: {
            const auto key = static_cast<std::size_t>(pressed_.key);
            wasSelected_ = !shift && host->selected(row, key, key + 1);
            if (host->pick_key(row, key, shift) && canEdit_) drag_ = Drag::Keys;
            break;
        }
        case SheetHit::Kind::Row:
        case SheetHit::Kind::Below:
            if (presses == 2 && pressed_.kind == SheetHit::Kind::Row) {
                host->double_row(row, host->snapped(at.x));
                break;
            }
            drag_ = Drag::Box;
            break;
        case SheetHit::Kind::None: break;
    }
    return true;
}

void AnimSheet::drag(CanvasPoint at, bool ended, bool cancelled) {
    if (drag_ == Drag::None || !host) return;
    if (cancelled) {
        cancel();
        return;
    }
    to_ = at;
    if (!travelled_ && (std::abs((at.x - from_.x) * view_.zoomX) > 3.0 || std::abs(at.y - from_.y) > 3.0))
        travelled_ = true;
    switch (drag_) {
        case Drag::Scrub: host->scrub(host->snapped(at.x)); break;
        case Drag::Keys:
            if (travelled_) {
                const SheetMove next = host->move(at.x - from_.x, (mods_ & toolui::mods::kAlt) != 0);
                if (next.dt != move_.dt || next.scale != move_.scale) ++stamp_;
                move_ = next;
            }
            if (ended) {
                if (travelled_ && !move_.still())
                    host->commit_move(move_);
                else if (!travelled_ && wasSelected_)
                    host->narrow_key(static_cast<std::size_t>(pressed_.row), static_cast<std::size_t>(pressed_.key));
            }
            break;
        case Drag::Box:
            if (travelled_) ++stamp_;
            if (ended) {
                const bool shift = (mods_ & toolui::mods::kShift) != 0;
                if (!travelled_) {
                    host->click_empty(pressed_.row, from_.x, shift);
                } else if (!data.rows.empty()) {
                    const double count = double(data.rows.size() - 1);
                    const auto a =
                        static_cast<std::size_t>(std::clamp(std::floor(std::min(from_.y, at.y) / kRow), 0.0, count));
                    const double low = std::max(from_.y, at.y);
                    if (low >= 0.0) {
                        const auto b = static_cast<std::size_t>(std::clamp(std::floor(low / kRow), 0.0, count));
                        host->box(a, b, std::min(from_.x, at.x), std::max(from_.x, at.x), shift);
                    }
                }
            }
            break;
        case Drag::Lane:
            if (travelled_) {
                const auto lane = static_cast<std::size_t>(pressed_.lane),
                           item = static_cast<std::size_t>(pressed_.item);
                if (lane < data.lanes.size() && item < data.lanes[lane].items.size()) {
                    const double next = host->snapped(data.lanes[lane].items[item].t + (at.x - from_.x));
                    if (next != laneT_) ++stamp_;
                    laneT_ = next;
                    if (ended) host->move_lane(lane, item, laneT_);
                }
            }
            break;
        case Drag::None: break;
    }
    if (ended) {
        drag_ = Drag::None;
        move_ = {};
        ++stamp_;
    }
}

void AnimSheet::cancel() {
    if (drag_ == Drag::None) return;
    drag_ = Drag::None;
    move_ = {};
    travelled_ = false;
    ++stamp_;
    if (host) host->escape_drag();
}

bool AnimSheet::key(const toolui::FieldInput& input) {
    if (input.kind != toolui::FieldInput::Kind::Key || !host) return false;
    if (input.key == toolui::UiKey::Escape && drag_ != Drag::None) {
        cancel();
        return true;
    }
    return host->sheet_key(input);
}

bool AnimSheet::first_key(const toolui::FieldInput& input) {
    if (input.kind != toolui::FieldInput::Kind::Key || input.modifiers != 0 || !host) return false;
    if (input.key != toolui::UiKey::Home && input.key != toolui::UiKey::F) return false;
    return host->sheet_key(input);
}

void AnimSheet::zoom(double factor) {
    const double next = std::clamp(view_.zoomX * factor, minPps_, maxPps_);
    const double middle = view_.x + (double(gutter_) + width_) * 0.5 / view_.zoomX;
    view_.x = middle - (double(gutter_) + width_) * 0.5 / next;
    view_.zoomX = next;
    ++stamp_;
}

std::optional<Rect> AnimSheet::rect_of(std::string_view name, bool scrollTo) {
    if (name.empty() || !(rect_.w > 0.0f)) return std::nullopt;
    const float s = scale_;
    const double pps = view_.zoomX;
    const auto px = [&](double t) { return rect_.x + static_cast<float>((t - view_.x) * pps) * s; };
    const float gutter = rect_.x + gutter_ * s;
    const auto in_time = [&](double t) -> std::optional<float> {
        const float x = px(t);
        if (x >= gutter && x < rect_.x + rect_.w) return x;
        if (scrollTo) {
            view_.x = t - (double(gutter_) + 40.0) / pps;
            ++stamp_;
        }
        return std::nullopt;
    };
    if (name == data.ruler) return Rect{gutter, rect_.y, rect_.x + rect_.w - gutter, kRuler * s};
    if (name == data.playhead) {
        const float x = px(playhead_);
        if (x < gutter) return std::nullopt;
        return Rect{x - 3.0f * s, rect_.y + 2.0f * s, 6.0f * s, 8.0f * s};
    }
    for (std::size_t l = 0; l < data.lanes.size(); ++l) {
        const SheetLane& lane = data.lanes[l];
        const float y = rect_.y + (kRuler + kLane * static_cast<float>(l)) * s;
        if (name == lane.name) return Rect{gutter, y, rect_.x + rect_.w - gutter, kLane * s};
        for (const SheetLaneItem& item : lane.items)
            if (name == item.name) {
                const std::optional<float> x = in_time(item.t);
                if (!x) return std::nullopt;
                return Rect{*x - 4.0f * s, y + 3.0f * s, 8.0f * s, 12.0f * s};
            }
    }
    const auto row_y = [&](std::size_t r) -> std::optional<float> {
        const double sy = double(r) * kRow - view_.y;
        if (sy >= top() - 1.0 && sy + kRow <= height_ + 1.0) return rect_.y + static_cast<float>(sy) * s;
        if (scrollTo) {
            view_.y = double(r) * kRow - top() - std::max(0.0, (height_ - top()) * 0.5 - kRow);
            ++stamp_;
        }
        return std::nullopt;
    };
    for (std::size_t r = 0; r < data.rows.size(); ++r) {
        const SheetRow& row = data.rows[r];
        if (name == row.name) {
            const std::optional<float> y = row_y(r);
            if (!y) return std::nullopt;
            const float x = rect_.x + (24.0f + 10.0f * static_cast<float>(row.indent)) * s;
            return Rect{x, *y + 2.0f * s, std::max(8.0f * s, gutter - x - 8.0f * s), (kRow - 4.0f) * s};
        }
        if (row.keyName.empty() || name.size() <= row.keyName.size() + 1 || !name.starts_with(row.keyName) ||
            name[row.keyName.size()] != ':')
            continue;
        const std::string_view number = name.substr(row.keyName.size() + 1);
        long long ms = 0;
        const auto parsed = std::from_chars(number.data(), number.data() + number.size(), ms);
        if (parsed.ec != std::errc{} || parsed.ptr != number.data() + number.size() || !host) continue;
        const std::vector<double>& t = host->keys(r).t;
        const auto [a, b] = between(t, double(ms) / 1000.0 - 0.0006, double(ms) / 1000.0 + 0.0006);
        if (a == b) return std::nullopt;
        const std::optional<float> y = row_y(r);
        const std::optional<float> x = y ? in_time(t[a]) : std::nullopt;
        if (!x) return std::nullopt;
        return Rect{*x - 4.0f * s, *y + 6.0f * s, 8.0f * s, 8.0f * s};
    }
    return std::nullopt;
}

std::vector<std::string> AnimSheet::visible_names(std::size_t cap) {
    std::vector<std::string> names;
    if (!(rect_.w > 0.0f) || !host) return names;
    const double pps = std::max(1e-9, view_.zoomX);
    const double from = view_.x + gutter_ / pps, to = view_.x + width_ / pps;
    names.push_back(data.ruler);
    names.push_back(data.playhead);
    for (const SheetLane& lane : data.lanes) {
        names.push_back(lane.name);
        for (const SheetLaneItem& item : lane.items)
            if (item.t >= from && item.t <= to) names.push_back(item.name);
    }
    const auto first = static_cast<std::size_t>(std::max(0.0, std::floor((view_.y + top()) / kRow)));
    const auto last =
        std::min(data.rows.size(), static_cast<std::size_t>(std::max(0.0, std::ceil((view_.y + height_) / kRow))));
    std::size_t keys = 0;
    for (std::size_t r = first; r < last; ++r) {
        const SheetRow& row = data.rows[r];
        names.push_back(row.name);
        if (row.keyName.empty()) continue;
        const std::vector<double>& t = host->keys(r).t;
        const auto [a, b] = between(t, from, to);
        for (std::size_t k = a; k < b && keys < cap; ++k, ++keys)
            names.push_back(row.keyName + ":" + std::to_string(std::llround(t[k] * 1000.0)));
    }
    return names;
}

}  // namespace fa::editor
