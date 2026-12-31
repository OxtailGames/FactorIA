// Plots of samples (a profiler's frame times): lines, bars or stacked areas, with the value under the cursor and a
// selected range. What is drawn has at most as many columns as pixels: a column of many samples keeps their smallest
// and their largest, so no peak is lost. The values are the host's; a picture of them is made again only when
// `revision`, the size or the theme is another one (docs/design/TOOLUI_PICKERS.md).
#pragma once

#include <cstddef>
#include <cstdint>
#include <limits>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

inline constexpr std::size_t kMaxPlotSeries = 16;         // further ones are not drawn
inline constexpr std::size_t kMaxPlotSamples = 1u << 20;  // of a longer series the last ones are drawn

enum class PlotKind : std::uint8_t { Line, Bars, Stacked };

struct PlotSeries {
    Text name;
    std::span<const float> values;  // read while the widget is declared, not kept; not finite is 0
};

struct PlotRange {
    std::size_t first = 0, last = 0;  // samples, both inside
    bool operator==(const PlotRange&) const = default;
};

// The smallest and the largest of the samples of a column.
struct PlotBucket {
    float min = 0.0f, max = 0.0f;
    bool minFirst = true;  // the smallest comes before the largest
};
// `values` in `columns` runs of samples, of the same length give or take one. Fewer samples than columns: one each.
void decimate_minmax(std::span<const float> values, std::size_t columns, std::vector<PlotBucket>& out);

struct PlotProps {
    Text name;
    std::span<const PlotSeries> series;
    // Grows when a value, a series or the order of them is another one: the widget does not compare the samples.
    std::uint64_t revision = 0;
    PlotKind kind = PlotKind::Line;
    std::string unit;  // after the values: "ms", "MB"
    // The ends of the axis; not a number: 0 (or the smallest value, if below) and the largest value.
    float min = std::numeric_limits<float>::quiet_NaN();
    float max = std::numeric_limits<float>::quiet_NaN();
    float budget = std::numeric_limits<float>::quiet_NaN();  // a line across at this value
    std::optional<PlotRange> selection;                      // the host's: what the last result said
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

struct PlotResult : WidgetResult {
    std::ptrdiff_t cursor = -1;  // the sample under the pointer or the keyboard, -1 none
    std::optional<PlotRange> selection;
    bool selectionChanged = false;
    // The pointer went down on the plot without Shift: `cursor` is the sample pressed. It selects no range by itself.
    bool picked = false;
};
PlotResult plot(Ui& ui, std::string_view key, const PlotProps& props);

}  // namespace fa::toolui
