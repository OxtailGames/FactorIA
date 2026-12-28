#pragma once

// The spline tool as a section of the Inspector (an entity with a Spline is selected, or one that follows a spline): the
// switch that gives it the viewport, the curve's two fields, the list of points and the numbers of the picked one, over
// the editor's own toolkit. The drags and clicks in the viewport are spline_tool.cpp. What the section asks of the
// editor (or of a test) is SplineHost.

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/scene/spline.h"
#include "fa/toolui/widgets/lists.h"
#include "spline_ui.h"
#include "tool_parts.h"

namespace fa::editor {

// A spline that a mesh or a junction follows.
struct SplineUse {
    std::string id, name;
};

struct SplineHost {
    SplineUi* state = nullptr;  // the picked point and the switch, shared with the viewport tool
    bool playing = false;
    std::string_view id, name;            // of the selected entity
    const Spline* spline = nullptr;       // null: the entity has none of its own, `uses` says what it follows
    const SplineCurve* curve = nullptr;   // built from `spline`
    std::uint64_t revision = 0;           // another value whenever the curve was built again
    std::vector<SplineUse> uses;
    std::function<const Json&()> points;  // Spline.points as they are now
    std::function<void(bool on)> setEditing;
    std::function<void(const char* field, const Json& value)> setField;  // closed, space: an undo step each
    // A new list of points, as an undo step of its own (`what`: "delete", "mode"). False: refused.
    std::function<bool(const char* what, const Json& points)> setPoints;
    // The same while a number is dragged or typed: one undo step from the first value to typeEnd().
    std::function<void(const char* what, const Json& points)> typePoints;
    std::function<void(bool cancel)> typeEnd;
    std::function<void(const std::string& id)> show;  // selects another entity
    ToolNamed named;
};

class SplineSection {
public:
    void declare(toolui::Ui& ui, const SplineHost& host);
    void open() { open_ = true; }

    static constexpr float kRow = 26.0f;    // of a row of the point table, about
    static constexpr int kRowsInSight = 7;  // the table is no taller

private:
    // The points as the table reads them: text is made for the rows that are declared.
    class Points : public toolui::TableModel {
    public:
        const SplineCurve* curve = nullptr;  // of the build going on
        bool flat = false;
        std::size_t rows = 0;
        std::uint64_t stamp = 0;

        std::size_t count() const override { return rows; }
        std::string key(std::size_t row) const override { return std::to_string(row); }
        std::optional<std::size_t> index_of(std::string_view key) const override;
        std::string text(std::size_t row) const override { return std::to_string(row); }
        std::string cell(std::size_t row, std::string_view column) const override;
        std::uint64_t revision() const override { return stamp; }
    };

    void declare_points(toolui::Ui& ui, const SplineHost& host);
    void declare_point(toolui::Ui& ui, const SplineHost& host);
    void delete_point(const SplineHost& host);

    Points model_;
    toolui::Selection picked_;
    std::string shownOwner_;
    int shownPoint_ = -1;  // the point the table was last brought to
    bool open_ = true;
};

}  // namespace fa::editor
