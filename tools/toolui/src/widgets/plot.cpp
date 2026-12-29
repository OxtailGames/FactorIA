// The plots of fa/toolui/widgets/plot.h.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <memory>
#include <utility>

#include "fa/toolui/widgets/plot.h"
#include "widgets/pickers_shared.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr float kHeight = 4.0f;  // of the drawing, in rows of the theme

float finite(float v) { return std::isfinite(v) ? v : 0.0f; }

// The samples of a column.
std::pair<std::size_t, std::size_t> column_of(std::size_t column, std::size_t columns, std::size_t samples) {
    const auto at = [&](std::size_t c) {
        return std::size_t(std::uint64_t(c) * std::uint64_t(samples) / std::uint64_t(columns));
    };
    return {at(column), at(column + 1)};
}

std::string number(float v, const std::string& unit) {
    char text[64];
    std::snprintf(text, sizeof text, std::abs(v) < 1000.0f ? "%.2f" : "%.0f", double(finite(v)));
    std::string out = text;
    if (!unit.empty()) out += " " + unit;
    return out;
}

std::span<const float> samples_of(const PlotSeries& series) {
    const std::span<const float> v = series.values;
    return v.size() > kMaxPlotSamples ? v.last(kMaxPlotSamples) : v;
}

struct Extent {
    bool known = false;
    std::uint64_t revision = 0;
    std::size_t series = 0, samples = 0;
    PlotKind kind = PlotKind::Line;
    float min = 0.0f, max = 0.0f;  // of the values; of the totals when stacked
};

struct State {
    Extent extent;
    std::shared_ptr<const Canvas> over, under;  // the cursor over the picture it was made over
    std::ptrdiff_t drawnCursor = -1;
    std::optional<PlotRange> drawnSelection;
    std::ptrdiff_t cursor = -1;  // of the keyboard and the pointer
    Vec2 pointer;
    bool keys = false;  // the keyboard moved it last
    std::size_t anchor = 0;
    bool dragging = false;
    std::optional<PlotRange> before;  // the selection a drag began over
};

void measure(Extent& e, std::span<const PlotSeries> series, const PlotProps& props) {
    std::size_t samples = 0;
    for (const PlotSeries& s : series) samples = std::max(samples, samples_of(s).size());
    if (e.known && e.revision == props.revision && e.series == series.size() && e.samples == samples &&
        e.kind == props.kind)
        return;
    e = {true, props.revision, series.size(), samples, props.kind, 0.0f, 0.0f};
    if (props.kind == PlotKind::Line) {
        for (const PlotSeries& s : series)
            for (const float v : samples_of(s)) {
                e.min = std::min(e.min, finite(v));
                e.max = std::max(e.max, finite(v));
            }
    } else {
        for (std::size_t i = 0; i < samples; ++i) {
            float total = 0.0f;
            for (const PlotSeries& s : series) {
                const std::span<const float> v = samples_of(s);
                if (i < v.size()) total += std::max(0.0f, finite(v[i]));
            }
            e.max = std::max(e.max, finite(total));
        }
    }
}

Color series_color(const Theme& theme, std::size_t i) {
    const std::size_t at = i % (kSyntaxColors + 1);
    return at < kSyntaxColors ? theme.syntax[at] : theme.color(ColorRole::TextDim);
}

struct Scale {
    float low, high, height;
    float y(float v) const { return height - std::clamp((v - low) / (high - low), 0.0f, 1.0f) * height; }
};

void paint_lines(Canvas& c, const Theme& theme, std::span<const PlotSeries> series, std::size_t samples,
                 std::size_t columns, const Scale& scale, float width, float line) {
    std::vector<PlotBucket> buckets;
    for (std::size_t k = 0; k < series.size(); ++k) {
        const std::span<const float> values = samples_of(series[k]);
        if (values.empty()) continue;
        CanvasLine drawn;
        drawn.color = series_color(theme, k);
        drawn.width = line;
        if (values.size() == 1) {  // a line needs two
            const Vec2 at{0.5f * width / float(samples), scale.y(finite(values[0]))};
            c.under.push_back({{at.x - line, at.y - line, 2.0f * line, 2.0f * line}, drawn.color, line});
            continue;
        }
        if (samples <= columns) {
            drawn.points.reserve(values.size());
            for (std::size_t i = 0; i < values.size(); ++i)
                drawn.points.push_back({(float(i) + 0.5f) * width / float(samples), scale.y(finite(values[i]))});
        } else {
            // A shorter series ends where its samples do.
            const std::size_t mine =
                std::max<std::size_t>(1, std::size_t(std::uint64_t(columns) * std::uint64_t(values.size()) / samples));
            decimate_minmax(values, mine, buckets);
            drawn.points.reserve(2 * buckets.size());
            const float step = width * float(values.size()) / float(samples) / float(buckets.size());
            for (std::size_t i = 0; i < buckets.size(); ++i) {
                const PlotBucket& b = buckets[i];
                const float x = (float(i) + 0.5f) * step;
                drawn.points.push_back({x, scale.y(b.minFirst ? b.min : b.max)});
                if (b.min != b.max) drawn.points.push_back({x, scale.y(b.minFirst ? b.max : b.min)});
            }
        }
        c.lines.push_back(std::move(drawn));
    }
}

// Bars and areas: the top of each layer in each column is the largest there of what is under it and itself, which keeps
// every peak of the total and never lets a layer cross the one under it.
std::vector<float> stack(std::span<const PlotSeries> series, std::size_t samples, std::size_t columns) {
    std::vector<float> tops(series.size() * columns, 0.0f);
    for (std::size_t column = 0; column < columns; ++column) {
        const auto [from, to] = column_of(column, columns, samples);
        for (std::size_t i = from; i < to; ++i) {
            float total = 0.0f;
            for (std::size_t k = 0; k < series.size(); ++k) {
                const std::span<const float> v = samples_of(series[k]);
                if (i < v.size()) total += std::max(0.0f, finite(v[i]));
                float& top = tops[k * columns + column];
                top = std::max(top, total);
            }
        }
    }
    return tops;
}

void paint_stacked(Canvas& c, const Theme& theme, std::span<const PlotSeries> series, std::size_t samples,
                   std::size_t columns, const Scale& scale, float width, bool bars) {
    const std::vector<float> tops = stack(series, samples, columns);
    const float step = width / float(columns);
    const float gap = bars && step >= 4.0f ? 1.0f : 0.0f;
    for (std::size_t k = 0; k < series.size(); ++k) {
        const Color color = series_color(theme, k);
        for (std::size_t i = 0; i < columns; ++i) {
            const float top = tops[k * columns + i], base = k == 0 ? 0.0f : tops[(k - 1) * columns + i];
            if (bars || columns == 1) {
                const float y = scale.y(top), h = scale.y(base) - y;
                if (h > 0.0f) c.under.push_back({{float(i) * step, y, step - gap, h}, color, 0.0f});
                continue;
            }
            if (i + 1 >= columns) break;
            const float nextTop = tops[k * columns + i + 1];
            const float nextBase = k == 0 ? 0.0f : tops[(k - 1) * columns + i + 1];
            if (top <= base && nextTop <= nextBase) continue;
            // From the middle of a column to the middle of the next; the first and the last reach the edges.
            const float x0 = i == 0 ? 0.0f : (float(i) + 0.5f) * step;
            const float x1 = i + 2 == columns ? width : (float(i) + 1.5f) * step;
            c.quads.push_back({{Vec2{x0, scale.y(top)}, Vec2{x1, scale.y(nextTop)}, Vec2{x1, scale.y(nextBase)},
                                Vec2{x0, scale.y(base)}},
                               {color, color, color, color}});
        }
    }
}

}  // namespace

void decimate_minmax(std::span<const float> values, std::size_t columns, std::vector<PlotBucket>& out) {
    columns = std::min(columns, values.size());
    out.assign(columns, {});
    for (std::size_t column = 0; column < columns; ++column) {
        const auto [from, to] = column_of(column, columns, values.size());
        float low = finite(values[from]), high = low;
        std::size_t lowAt = from, highAt = from;
        for (std::size_t i = from + 1; i < to; ++i) {
            const float v = finite(values[i]);
            if (v < low) {
                low = v;
                lowAt = i;
            }
            if (v > high) {
                high = v;
                highAt = i;
            }
        }
        out[column] = {low, high, lowAt <= highAt};
    }
}

PlotResult plot(Ui& ui, std::string_view key, const PlotProps& props) {
    PlotResult out;
    const std::string id = ui.child_id(key);
    const std::string area = id + "/area";
    State& s = ui.state_while_declared<State>(area);
    const std::span<const PlotSeries> series = props.series.first(std::min(props.series.size(), kMaxPlotSeries));
    measure(s.extent, series, props);
    const std::size_t samples = s.extent.samples;

    float low = std::isfinite(props.min) ? props.min : s.extent.min;
    float high = std::isfinite(props.max)
                     ? props.max
                     : std::max(s.extent.max, std::isfinite(props.budget) ? props.budget : 0.0f) * 1.05f;
    if (!(high > low)) high = low + 1.0f;

    const Response response = ui.response(area);
    const Rect rect = ui.last_rect(area);
    std::optional<PlotRange> selection = props.selection;
    if (selection) {
        if (samples == 0) {
            selection.reset();
        } else {
            selection->first = std::min(selection->first, samples - 1);
            selection->last = std::clamp(selection->last, selection->first, samples - 1);
        }
    }
    const std::optional<PlotRange> given = selection;
    const auto sample_at = [&](float logicalX) {
        const double at = double(logicalX) * ui.scale() / std::max(1.0, double(rect.w)) * double(samples);
        return std::size_t(std::clamp(at, 0.0, double(samples - 1)));
    };
    const auto span_of = [](std::size_t a, std::size_t b) { return PlotRange{std::min(a, b), std::max(a, b)}; };

    if (samples > 0 && props.enabled) {
        if (response.pointer.x != s.pointer.x || response.pointer.y != s.pointer.y) s.keys = false;
        s.pointer = response.pointer;
        if (response.hovered && !s.keys) s.cursor = std::ptrdiff_t(sample_at(response.pointer.x));
        for (const FieldInput& input : response.input) {
            const bool shift = (input.modifiers & mods::kShift) != 0;
            if (input.kind == FieldInput::Kind::Press) {
                const std::size_t at = sample_at(input.at.x);
                s.before = selection;
                if (!shift || !selection) s.anchor = at;
                s.dragging = true;
                s.keys = false;
                s.cursor = std::ptrdiff_t(at);
                selection = shift ? std::optional<PlotRange>(span_of(s.anchor, at)) : std::nullopt;
                out.picked = !shift;
            } else if (input.kind == FieldInput::Kind::Key) {
                const std::size_t was = s.cursor < 0 ? 0 : std::min(std::size_t(s.cursor), samples - 1);
                const std::size_t page = std::max<std::size_t>(1, samples / 10);
                std::size_t to = was;
                switch (input.key) {
                    case UiKey::Left: to = was > 0 ? was - 1 : 0; break;
                    case UiKey::Right: to = std::min(was + 1, samples - 1); break;
                    case UiKey::PageUp: to = was > page ? was - page : 0; break;
                    case UiKey::PageDown: to = std::min(was + page, samples - 1); break;
                    case UiKey::Home: to = 0; break;
                    case UiKey::End: to = samples - 1; break;
                    case UiKey::Escape: selection.reset(); continue;
                    default: continue;
                }
                if (shift) {
                    if (!selection) s.anchor = was;
                    selection = span_of(s.anchor, to);
                } else {
                    s.anchor = to;
                }
                s.cursor = std::ptrdiff_t(to);
                s.keys = true;
            }
        }
        if (s.dragging) {
            if (response.dragCancelled) {
                selection = s.before;
                s.dragging = false;
            } else {
                if (response.dragging || response.dragEnded) {
                    const std::size_t at = sample_at(response.pointer.x);
                    s.cursor = std::ptrdiff_t(at);
                    selection = span_of(s.anchor, at);
                }
                if (response.dragEnded || !response.pressed) s.dragging = false;
            }
        }
    }
    if (!response.hovered && !response.focused && !s.dragging) s.cursor = -1;
    s.cursor = std::min(s.cursor, std::ptrdiff_t(samples) - 1);
    const std::ptrdiff_t cursor = s.cursor;

    NodeDesc root;
    root.kind = "plot";
    root.role = Role::Group;
    root.name = props.name;
    widget::apply_common(root, props);
    root.layout.direction = Direction::Column;
    root.layout.gap = Space::X4;
    if (root.layout.width == kAuto && root.layout.grow == 0.0f) root.layout.minWidth = ui.theme().size(Size::Field);
    out.node = ui.open(key, root);

    // What the cursor or the selection is on, and the top of the axis.
    Layout line;
    line.direction = Direction::Row;
    line.gap = Space::X8;
    line.justify = Justify::SpaceBetween;
    ui.row("head", line);
    {
        TextLook look;
        look.font = FontStep::Small;
        look.tabular = true;
        Text at = literal_text("");
        if (samples == 0)
            at = "toolui.plot.empty"_k;
        else if (selection)
            at = Text("toolui.plot.range"_k, Json{{"from", selection->first + 1}, {"to", selection->last + 1}});
        else if (cursor >= 0)
            at = Text("toolui.plot.sample"_k, Json{{"index", cursor + 1}});
        ui.text("at", at, look);
        Text top = literal_text("");
        if (std::isfinite(props.budget))
            top = Text("toolui.plot.budget"_k, Json{{"value", number(props.budget, props.unit)}});
        ui.text("budget", top, look);
        ui.text("top", Text("toolui.plot.top"_k, Json{{"value", number(high, props.unit)}}), look);
    }
    ui.close();

    NodeDesc drawing = widget::pad_desc(props.name, ui.theme().size(Size::Control) * kHeight);
    drawing.kind = "plotArea";
    drawing.input.motion = true;
    drawing.input.escape = selection.has_value();
    drawing.layout.grow = 1.0f;
    drawing.layout.minHeight = ui.theme().size(Size::Control);
    Json value{{"samples", samples}, {"cursor", cursor < 0 ? Json() : Json(cursor + 1)}};
    value["selection"] = selection ? Json::array({selection->first + 1, selection->last + 1}) : Json();
    drawing.value = std::move(value);

    const std::array<float, 8> what{float(props.revision & 0xFFFFFF),
                                    float((props.revision >> 24) & 0xFFFFFF),
                                    float(samples),
                                    float(series.size() * 4 + std::size_t(props.kind)),
                                    low,
                                    high,
                                    std::isfinite(props.budget) ? props.budget : -1.0f};
    const std::shared_ptr<const Canvas> picture = widget::picture(ui, area, what, [&](Canvas& c, float w, float h) {
        const Scale scale{low, high, h};
        const std::size_t columns = std::min(samples, std::size_t(std::max(1.0f, std::floor(w))));
        if (columns > 0 && !series.empty()) {
            if (props.kind == PlotKind::Line)
                paint_lines(c, ui.theme(), series, samples, columns, scale, w, std::max(1.0f, ui.scale()));
            else
                paint_stacked(c, ui.theme(), series, samples, columns, scale, w, props.kind == PlotKind::Bars);
        }
        if (std::isfinite(props.budget))
            c.over.push_back({{0.0f, std::floor(scale.y(props.budget)), w, ui.theme().lineWidth},
                              ui.theme().color(ColorRole::Text),
                              0.0f});
    });
    if (cursor < 0 && !selection) {
        drawing.canvas = picture;
        s.over.reset();
    } else {
        if (!s.over || s.under != picture || s.drawnCursor != cursor || s.drawnSelection != selection) {
            auto over = std::make_shared<Canvas>();
            over->width = picture->width;
            over->height = picture->height;
            over->below = picture;
            const float per = over->width / float(std::max<std::size_t>(1, samples));
            if (selection)
                over->over.push_back(
                    {{float(selection->first) * per, 0.0f,
                      std::max(1.0f, float(selection->last - selection->first + 1) * per), over->height},
                     ui.theme().color(ColorRole::SelectedLine).with_alpha(0.25f),
                     0.0f});
            if (cursor >= 0)
                over->over.push_back(
                    {{std::floor((float(cursor) + 0.5f) * per), 0.0f, ui.theme().lineWidth, over->height},
                     ui.theme().color(ColorRole::Text),
                     0.0f});
            s.over = std::move(over);
            s.under = picture;
            s.drawnCursor = cursor;
            s.drawnSelection = selection;
        }
        drawing.canvas = s.over;
    }
    ui.leaf("area", drawing);

    // The names with their value at the cursor, or the last one.
    Layout legend;
    legend.direction = Direction::Row;
    legend.gap = Space::X12;
    legend.wrap = true;
    legend.align = Align::Center;
    ui.row("legend", legend);
    for (std::size_t k = 0; k < series.size(); ++k) {
        const std::span<const float> values = samples_of(series[k]);
        const std::size_t at = cursor >= 0 ? std::size_t(cursor) : samples > 0 ? samples - 1 : 0;
        std::array<char, 8> name{};
        std::snprintf(name.data(), name.size(), "s%u", unsigned(k));
        Layout entry;
        entry.direction = Direction::Row;
        entry.gap = Space::X4;
        entry.align = Align::Center;
        ui.row(name.data(), entry);
        NodeDesc mark;
        mark.kind = "plotMark";
        mark.layout.width = mark.layout.height = ui.theme().size(Size::Bar);
        mark.layout.shrink = 0.0f;
        const Color color = series_color(ui.theme(), k);
        const std::string markId = ui.child_id("mark");
        mark.canvas = widget::picture(ui, markId, {color.r, color.g, color.b}, [&](Canvas& c, float w, float h) {
            c.under.push_back({{0.0f, 0.0f, w, h}, color, 0.0f});
        });
        ui.leaf("mark", mark);
        TextLook look;
        look.font = FontStep::Small;
        look.tabular = true;
        const std::string value_text = at < values.size() ? number(values[at], props.unit) : std::string("-");
        ui.text("name", series[k].name, look);
        ui.text("value", literal_text(value_text), look);
        ui.close();
    }
    ui.close();
    ui.close();

    widget::note_response(out, response);
    out.cursor = cursor;
    out.selection = selection;
    out.selectionChanged = selection != given;
    if (out.selectionChanged) ui.invalidate();
    return out;
}

namespace {

// The series of a tree from data, read once for each value of them.
struct DataPlot {
    DataSeen seen;
    std::uint64_t revision = 0;
    std::vector<std::vector<float>> values;
    std::vector<Text> names;
    std::optional<PlotRange> selection;
};

void declare_plot(DataNode& node) {
    DataPlot& held = node.ui.state_while_declared<DataPlot>(node.ui.child_id(node.key));
    if (node.changed(held.seen, "series")) {
        held.values.clear();
        held.names.clear();
        ++held.revision;
        const auto it = node.props.find("series");
        if (it != node.props.end() && it->is_array()) {
            for (const Json& entry : *it) {
                held.names.push_back(widget::text_value(entry, "name"));
                std::vector<float>& values = held.values.emplace_back();
                for (const Json& v : entry.at("values"))
                    values.push_back(float(std::clamp(v.get<double>(), -1e30, 1e30)));
                node.ui.note_work(values.size());
            }
        }
    }
    std::vector<PlotSeries> series;
    for (std::size_t i = 0; i < held.values.size(); ++i) series.push_back({held.names[i], held.values[i]});
    PlotProps props;
    widget::common_from_data(props, node);
    props.name = node.name;
    props.series = series;
    props.revision = held.revision;
    constexpr std::array<PlotKind, 3> kKinds{PlotKind::Line, PlotKind::Bars, PlotKind::Stacked};
    props.kind = kKinds[std::size_t(widget::choice_prop(node.props, "style", "line|bars|stacked", 0))];
    props.unit = widget::text_prop(node.props, "unit");
    const float none = std::numeric_limits<float>::quiet_NaN();
    props.min = float(widget::number_prop(node.props, "min", none));
    props.max = float(widget::number_prop(node.props, "max", none));
    props.budget = float(widget::number_prop(node.props, "budget", none));
    props.selection = held.selection;
    held.selection = plot(node.ui, node.key, props).selection;
}

}  // namespace

void register_plot_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "plot", Role::Group, false,
        {{"series", PropType::Series, 0, 0, "", "", "What it draws: a list of {\"name\", \"values\": [numbers]}."},
         {"style", PropType::Enum, 0, 0, "line|bars|stacked", "\"line\"", "Lines, stacked bars or stacked areas."},
         {"unit", PropType::String, 0, 0, "", "", "Written after the values."},
         {"min", PropType::Number, -1e30, 1e30, "", "", "The bottom of the axis; 0 or the smallest value."},
         {"max", PropType::Number, -1e30, 1e30, "", "", "The top of the axis; the largest value."},
         {"budget", PropType::Number, -1e30, 1e30, "", "", "A line across at this value."}},
        "A plot of samples, with the value under the cursor and a selected range.", declare_plot));
}

}  // namespace fa::toolui
