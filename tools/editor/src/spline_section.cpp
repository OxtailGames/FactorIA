#include "spline_section.h"

#include <array>
#include <algorithm>
#include <charconv>
#include <cmath>
#include <format>

#include "fa/toolui/widgets/pickers.h"
#include "spline_tool_model.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

const char* mode_key(SplineMode m) {
    return m == SplineMode::Bezier ? "bezier" : m == SplineMode::Corner ? "corner" : "smooth";
}

Json numbers(const std::array<double, 4>& v, bool flat) {
    const auto at = [&](std::size_t i) { return static_cast<double>(static_cast<float>(v[i])); };
    return flat ? Json::array({at(0), at(1)}) : Json::array({at(0), at(1), at(2)});
}

double hundredths(double v) { return std::round(v * 100.0) / 100.0; }

void named_choices(toolui::Ui& ui, const ToolNamed& named, std::string_view name, std::string_view key,
                   std::initializer_list<const char*> choices) {
    if (!named) return;
    const std::string node = ui.child_id(key);
    named(name, node);
    for (const char* choice : choices) named(std::string(name) + ":" + choice, node + "/" + choice);
}

}  // namespace

std::optional<std::size_t> SplineSection::Points::index_of(std::string_view key) const {
    std::size_t row = 0;
    const auto [end, error] = std::from_chars(key.data(), key.data() + key.size(), row);
    if (error != std::errc{} || end != key.data() + key.size() || row >= rows) return std::nullopt;
    return row;
}

std::string SplineSection::Points::cell(std::size_t row, std::string_view column) const {
    if (!curve || row >= curve->points.size()) return {};
    const SplinePoint& p = curve->points[row];
    if (column == "index") return std::to_string(row);
    if (column == "mode") return mode_key(p.mode);
    return flat ? std::format("{:.2f}, {:.2f}", p.position.x, p.position.y)
                : std::format("{:.2f}, {:.2f}, {:.2f}", p.position.x, p.position.y, p.position.z);
}

void SplineSection::declare(toolui::Ui& ui, const SplineHost& host) {
    SplineUi& u = *host.state;
    toolui::SectionProps head;
    head.name = "editor.spline.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "spl:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "spl:playing", "playing");
            panel_note(ui, "playing", "editor.spline.playing"_k);
        } else if (!host.spline) {
            tool_mark(ui, host.named, "spl:follows", "follows");
            panel_note(ui, "follows",
                       host.uses.empty() ? "editor.spline.followsNothing"_k : "editor.spline.follows"_k);
            ui.row("uses", panel_wrapping_row());
            for (std::size_t i = 0; i < host.uses.size(); ++i) {
                const std::string key = "use" + std::to_string(i);
                tool_mark(ui, host.named, "spl:use:" + std::to_string(i), key);
                if (tool_button(ui, key, Text("editor.spline.select"_k, Json{{"name", host.uses[i].name}}),
                                "editor.spline.selectTip"_k))
                    host.show(host.uses[i].id);
            }
            ui.close();
        } else {
            tool_mark(ui, host.named, "spl:spline", "spline");
            panel_note(ui, "spline", Text("editor.spline.spline"_k, Json{{"name", host.name}}), false, true, false);
            bool editing = u.editing;
            tool_mark(ui, host.named, "spl:editing", "editing");
            if (tool_check(ui, "editing", "editor.spline.editing"_k, editing, "editor.spline.editingTip"_k))
                host.setEditing(editing);
            if (u.editing) {
                tool_mark(ui, host.named, "spl:armed", "armed");
                panel_note(ui, "armed", "editor.spline.armed"_k, false, true, false);
            }
            if (!u.note.empty()) {
                tool_mark(ui, host.named, "spl:note", "note");
                panel_note(ui, "note", literal_text(u.note), true);
            } else {
                declare_points(ui, host);
            }
        }
    }
    toolui::section_end(ui, section);
}

void SplineSection::declare_points(toolui::Ui& ui, const SplineHost& host) {
    SplineUi& u = *host.state;
    const Spline& sp = *host.spline;
    const bool flat = sp.space == SplineSpace::Space2D;
    const bool closed = sp.closed;
    const std::size_t n = host.curve->pointCount;
    if (u.selected >= static_cast<int>(n)) u.selected = static_cast<int>(n) - 1;

    tool_mark(ui, host.named, "spl:status", "status");
    panel_note(ui, "status",
               Text(closed ? "editor.spline.statusClosed"_k : "editor.spline.statusOpen"_k,
                    Json{{"points", n}, {"length", std::format("{:.2f}", host.curve->length)}}));
    ui.row("curve", panel_wrapping_row());
    tool_mark(ui, host.named, "spl:closed", "closed");
    bool loop = closed;
    const bool loopChanged =
        tool_check(ui, "closed", "editor.spline.closed"_k, loop, "editor.spline.closedTip"_k);
    named_choices(ui, host.named, "spl:space", "space", {"3d", "2d"});
    toolui::ChoiceProps space;
    space.name = "editor.spline.space"_k;
    space.choices.push_back({"3d", literal_text("3D"), {}, true, {}});
    space.choices.push_back({"2d", literal_text("2D"), {}, true, {}});
    space.value = flat ? "2d" : "3d";
    space.tooltip = "editor.spline.spaceTip"_k;
    space.reportsEdits = false;
    const toolui::ChoiceResult spaced = toolui::segmented(ui, "space", space);
    ui.close();

    // The table: brought to the point picked in the viewport.
    model_.curve = host.curve;
    model_.flat = flat;
    model_.rows = n;
    model_.stamp = host.revision;
    const std::string listId = ui.child_id("points");
    if (shownOwner_ != host.id) {
        shownOwner_ = host.id;
        shownPoint_ = -1;
        picked_.clear();
    }
    if (u.selected != shownPoint_) {
        shownPoint_ = u.selected;
        if (u.selected >= 0) {
            picked_.select(std::to_string(u.selected));
            ui.reveal(listId, std::to_string(u.selected));
        } else {
            picked_.clear();
        }
    }
    toolui::TableProps table;
    table.name = "editor.spline.points"_k;
    table.model = &model_;
    table.selection = &picked_;
    table.multiple = false;
    table.panelKeys = true;  // a press on a row gives it the arrows and Delete
    const auto column = [&](const char* key, const Text& name, float width) {
        toolui::TableColumn c;
        c.key = key;
        c.name = name;
        c.width = width;
        c.minWidth = 24.0f;
        c.sortable = false;
        table.columns.push_back(std::move(c));
    };
    column("index", literal_text("#"), 30.0f);
    column("position", "editor.spline.position"_k, 130.0f);
    column("mode", "editor.spline.mode"_k, 60.0f);
    // One row more than the points in sight: the header.
    table.layout.height = kRow * static_cast<float>(std::min<std::size_t>(n, kRowsInSight) + 1) + 4.0f;
    table.layout.shrink = 0.0f;
    tool_mark(ui, host.named, "spl:list", "points");
    const toolui::TableResult rows = toolui::table(ui, "points", table);
    if (host.named)
        for (std::size_t i = rows.first; i < rows.first + rows.declared && i < n; ++i)
            host.named("spl:row:" + std::to_string(i), toolui::view_row_id(listId, std::to_string(i)));
    if (rows.changed) {
        const std::optional<std::size_t> row = model_.index_of(picked_.cursor);
        u.selected = row && picked_.contains(picked_.cursor) ? static_cast<int>(*row) : -1;
        shownPoint_ = u.selected;
        ui.invalidate();
    }

    declare_point(ui, host);
    panel_note(ui, "help", "editor.spline.help"_k);

    // Written last: what was typed in a field above is in the points by now.
    if (!rows.remove.empty()) delete_point(host);
    if (loopChanged) host.setField("closed", Json(loop));
    if (spaced.changed) host.setField("space", Json(std::string(spaced.value)));
}

void SplineSection::declare_point(toolui::Ui& ui, const SplineHost& host) {
    SplineUi& u = *host.state;
    const std::size_t n = host.curve->pointCount;
    if (u.selected < 0 || u.selected >= static_cast<int>(n)) {
        tool_mark(ui, host.named, "spl:nopoint", "nopoint");
        panel_note(ui, "nopoint", "editor.spline.noPoint"_k);
        return;
    }
    const std::size_t pi = static_cast<std::size_t>(u.selected);
    const SplinePoint p = host.curve->points[pi];
    const bool flat = host.spline->space == SplineSpace::Space2D;

    toolui::Layout column;
    column.direction = toolui::Direction::Column;
    column.gap = toolui::Space::X4;
    column.shrink = 0.0f;
    ui.column("point", column);
    // What is typed belongs to this point of this spline.
    ui.edit_target(std::string(host.id) + ":" + std::to_string(pi));
    panel_note(ui, "title", Text("editor.spline.point"_k, Json{{"index", pi}}), false, true, false);

    const auto written = [&](const char* what, const toolui::WidgetResult& r, const auto& make) {
        if (r.changed) host.typePoints(what, make(host.points()));
        if (r.committed || r.cancelled) host.typeEnd(r.cancelled);
    };
    const auto vector = [&](const char* key, const char* name, const Text& label, const Text& tip, Vec3 value) {
        tool_row(ui, std::string(key) + "-row", label);
        tool_mark(ui, host.named, name, key);
        toolui::VectorFieldProps props;
        props.name = label;
        props.values = {value.x, value.y, value.z, 0.0};
        props.count = flat ? 2 : 3;
        props.decimals = 3;
        props.tooltip = tip;
        props.layout = tool_field_layout();
        const toolui::VectorFieldResult r = toolui::vector_field(ui, key, props);
        ui.close();
        return r;
    };

    const toolui::VectorFieldResult position =
        vector("position", "spl:position", "editor.spline.position"_k, "editor.spline.positionTip"_k, p.position);
    written("position", position, [&](const Json& points) {
        return spline_set_position(points, pi,
                                   Vec3{static_cast<float>(position.values[0]),
                                        static_cast<float>(position.values[1]),
                                        static_cast<float>(position.values[2])},
                                   flat);
    });

    tool_row(ui, "mode-row", "editor.spline.mode"_k);
    named_choices(ui, host.named, "spl:mode", "mode", {"smooth", "bezier", "corner"});
    toolui::ChoiceProps mode;
    mode.name = "editor.spline.mode"_k;
    mode.choices.push_back({"smooth", "editor.spline.smooth"_k, {}, true, {}});
    mode.choices.push_back({"bezier", "editor.spline.bezier"_k, {}, true, {}});
    mode.choices.push_back({"corner", "editor.spline.corner"_k, {}, true, {}});
    mode.value = mode_key(p.mode);
    mode.tooltip = "editor.spline.modeTip"_k;
    mode.reportsEdits = false;
    const toolui::ChoiceResult moded = toolui::segmented(ui, "mode", mode);
    ui.close();

    const auto handle = [&](const char* key, const char* name, const Text& label, Vec3 value) {
        const toolui::VectorFieldResult r = vector(key, name, label, "editor.spline.handleTip"_k, value);
        written(key, r, [&](const Json& points) {
            Json np = points;
            if (pi < np.size() && np[pi].is_object()) np[pi][key] = numbers(r.values, flat);
            return np;
        });
    };
    if (p.mode == SplineMode::Bezier) {
        handle("tangentIn", "spl:tangentIn", "editor.spline.tangentIn"_k, p.tangentIn);
        handle("tangentOut", "spl:tangentOut", "editor.spline.tangentOut"_k, p.tangentOut);
    }

    const auto number = [&](const char* key, const char* name, const Text& label, const Text& tip, float value,
                            double lo, double hi, int decimals, const char* unit) {
        tool_row(ui, std::string(key) + "-row", label);
        tool_mark(ui, host.named, name, key);
        toolui::NumberFieldProps props;
        props.name = label;
        props.value = static_cast<double>(value);
        props.min = lo;
        props.max = hi;
        props.decimals = decimals;
        props.unit = unit;
        props.tooltip = tip;
        props.layout = tool_field_layout();
        const toolui::NumberFieldResult r = toolui::number_field(ui, key, props);
        ui.close();
        written(key, r, [&](const Json& points) {
            Json np = points;
            if (pi >= np.size() || !np[pi].is_object()) return np;
            const double v = hundredths(std::clamp(r.value, lo, hi));
            if (std::string_view(key) == "roll" && v == 0.0)
                np[pi].erase("roll");
            else
                np[pi][key] = v;
            return np;
        });
    };
    if (!flat)
        number("roll", "spl:roll", "editor.spline.roll"_k, "editor.spline.rollTip"_k, p.roll, -kSplineMaxRoll,
               kSplineMaxRoll, 1, "deg");
    number("width", "spl:width", "editor.spline.width"_k, "editor.spline.widthTip"_k, p.width, 0.0, kSplineMaxWidth, 2,
           "m");

    const bool canDelete = n > kSplineToolMinPoints;
    tool_mark(ui, host.named, "spl:delete", "delete");
    const bool remove = tool_button(ui, "delete", "editor.spline.delete"_k, "editor.spline.deleteTip"_k, canDelete);
    ui.close();

    if (moded.changed) {
        const SplineMode next = moded.value == "bezier"   ? SplineMode::Bezier
                                : moded.value == "corner" ? SplineMode::Corner
                                                          : SplineMode::Smooth;
        host.setPoints("mode", spline_set_mode(host.points(), *host.curve, pi, next, flat));
    }
    if (remove) delete_point(host);
}

void SplineSection::delete_point(const SplineHost& host) {
    SplineUi& u = *host.state;
    const Json& points = host.points();
    const std::size_t n = points.is_array() ? points.size() : 0;
    if (u.selected < 0 || static_cast<std::size_t>(u.selected) >= n || n <= kSplineToolMinPoints) return;
    if (host.setPoints("delete", spline_remove_point(points, static_cast<std::size_t>(u.selected))))
        u.selected = std::min(u.selected, static_cast<int>(n) - 2);
}

}  // namespace fa::editor
