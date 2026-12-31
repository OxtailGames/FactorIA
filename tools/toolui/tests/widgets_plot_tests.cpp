// The plots (fa/toolui/widgets/plot.h): decimation that keeps every peak, the cursor, the selected range and what a
// plot costs while it is still.
#include <algorithm>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/toolui/widgets/plot.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct Chart {
    std::vector<std::vector<float>> values;
    std::uint64_t revision = 1;
    PlotKind kind = PlotKind::Line;
    std::optional<PlotRange> selection;
    PlotResult last;
    Stage stage;

    Chart(std::size_t series, std::size_t samples)
        : values(series, std::vector<float>(samples, 1.0f)), stage([this](Ui& ui) {
              std::vector<PlotSeries> shown;
              for (std::size_t i = 0; i < values.size(); ++i)
                  shown.push_back({literal_text("s" + std::to_string(i)), values[i]});
              PlotProps p;
              p.name = literal_text("Frame");
              p.series = shown;
              p.revision = revision;
              p.kind = kind;
              p.unit = "ms";
              p.selection = selection;
              p.layout.width = 320.0f;
              last = plot(ui, "frames", p);
              selection = last.selection;
          }) {
        stage.frame();
        stage.frame();
    }
    std::shared_ptr<const Canvas> picture() {
        const std::shared_ptr<const Canvas> c = stage.at("frames/area").canvas;
        return c && c->below ? c->below : c;
    }
};

}  // namespace

TEST_CASE("toolui: decimation of a plot keeps every peak and the order of the two ends") {
    std::vector<float> values(10000);
    for (std::size_t i = 0; i < values.size(); ++i) values[i] = float(i % 97);
    values[1234] = 500.0f;
    values[9999] = -500.0f;
    values[5000] = std::numeric_limits<float>::quiet_NaN();
    for (const std::size_t columns : {1u, 7u, 300u, 10000u, 20000u}) {
        std::vector<PlotBucket> out;
        decimate_minmax(values, columns, out);
        REQUIRE(out.size() == std::min<std::size_t>(columns, values.size()));
        float low = 0.0f, high = 0.0f;
        for (const PlotBucket& b : out) {
            low = std::min(low, b.min);
            high = std::max(high, b.max);
        }
        CHECK(low == -500.0f);
        CHECK(high == 500.0f);
    }
    std::vector<PlotBucket> out;
    decimate_minmax(std::vector<float>{3.0f, 1.0f, 2.0f, 4.0f}, 2, out);
    CHECK_FALSE(out[0].minFirst);
    CHECK(out[1].minFirst);
    decimate_minmax({}, 8, out);
    CHECK(out.empty());
}

TEST_CASE("toolui: what a plot draws does not grow with its samples and is kept while nothing changes") {
    Chart small(2, 16), big(2, 100000);
    CHECK_MESSAGE(big.stage.ui.errors().empty(), big.stage.first_error());
    CHECK(small.stage.ui.nodes().size() == big.stage.ui.nodes().size());
    for (const PlotKind kind : {PlotKind::Line, PlotKind::Bars, PlotKind::Stacked}) {
        big.kind = kind;
        big.values[1][77777] = 40.0f;
        ++big.revision;
        big.stage.ui.invalidate();
        big.stage.frame();
        big.stage.frame();
        const std::shared_ptr<const Canvas> drawn = big.picture();
        REQUIRE(drawn);
        std::size_t shapes = drawn->under.size() + drawn->quads.size();
        for (const CanvasLine& l : drawn->lines) shapes += l.points.size();
        CHECK(shapes > 100);
        CHECK(shapes <= 4 * 320 * 2);
        float top = drawn->height;
        for (const CanvasLine& l : drawn->lines)
            for (const Vec2 p : l.points) top = std::min(top, p.y);
        for (const CanvasBox& b : drawn->under) top = std::min(top, b.rect.y);
        for (const CanvasQuad& q : drawn->quads)
            for (const Vec2 p : q.at) top = std::min(top, p.y);
        CHECK(top < 0.1f * drawn->height);  // the peak of one sample in 100,000 is there
        big.stage.ui.invalidate();
        big.stage.frame();
        CHECK(big.picture() == drawn);
    }
}

TEST_CASE("toolui: a still plot asks for no frame") {
    Chart c(8, 10000);
    bool still = false;
    double now = c.stage.ui.now();
    for (int i = 0; i < 50 && !still; ++i) {
        const FrameNeed need = c.stage.ui.next_frame(now, {c.stage.width, c.stage.height, c.stage.scale});
        if (need.build) c.stage.frame();
        still = !need.build && need.wakeIn < 0.0;
        now += 1.0 / 60.0;
    }
    CHECK(still);
}

TEST_CASE("toolui: the pointer reads a sample, a drag selects a range and the picture under it stays") {
    Chart c(2, 200);
    c.values[0][100] = 9.0f;
    ++c.revision;
    c.stage.ui.invalidate();
    c.stage.frame();
    const std::shared_ptr<const Canvas> drawn = c.picture();
    const Rect area = c.stage.at("frames/area").rect;
    const float y = area.y + area.h * 0.5f;
    c.stage.ui.feed(InputEvent::move(area.x + area.w * 0.5025f, y));
    c.stage.frame();
    CHECK(c.last.cursor == 100);
    CHECK(c.stage.at("frames/legend/s0/value").text == "9.00 ms");
    CHECK(c.stage.at("frames/head/at").text.find("101") != std::string::npos);
    CHECK(c.picture() == drawn);

    c.stage.drag({area.x + area.w * 0.25f, y}, {area.x + area.w * 0.75f, y});
    c.stage.frame();
    REQUIRE(c.selection);
    CHECK(c.selection->first == 50);
    CHECK(c.selection->last == 150);
    CHECK(c.picture() == drawn);
}

TEST_CASE("toolui: the cursor and the range of a plot work from the keyboard") {
    Chart c(1, 100);
    c.stage.focus("frames/area");
    const auto press = [&](UiKey k, std::uint8_t mods = 0) {
        c.stage.press(k, mods);
        c.stage.frame();
    };
    press(UiKey::End);
    CHECK(c.last.cursor == 99);
    press(UiKey::Home);
    press(UiKey::Right);
    CHECK(c.last.cursor == 1);
    press(UiKey::Right, mods::kShift);
    press(UiKey::Right, mods::kShift);
    REQUIRE(c.selection);
    CHECK(*c.selection == PlotRange{1, 3});
    press(UiKey::Escape);
    CHECK_FALSE(c.selection);
    CHECK_MESSAGE(c.stage.ui.errors().empty(), c.stage.first_error());
}

TEST_CASE("toolui: a press on a plot says which sample, and selects no range") {
    Chart c(1, 100);
    const Rect area = c.stage.at("frames/area").rect;
    const Vec2 at{area.x + area.w * 0.505f, area.y + area.h * 0.5f};
    c.stage.ui.feed(InputEvent::move(at.x, at.y));
    c.stage.frame();
    CHECK_FALSE(c.last.picked);
    c.stage.ui.feed(InputEvent::down(at.x, at.y, 1.0));
    c.stage.frame();
    CHECK(c.last.picked);
    CHECK(c.last.cursor == 50);
    CHECK_FALSE(c.selection);
    c.stage.ui.feed(InputEvent::up(at.x, at.y, 1.0));
    c.stage.frame();
    CHECK_FALSE(c.last.picked);
    CHECK_FALSE(c.selection);
}

TEST_CASE("toolui: a plot of one sample draws it") {
    for (const PlotKind kind : {PlotKind::Line, PlotKind::Stacked, PlotKind::Bars}) {
        CAPTURE(int(kind));
        Chart c(1, 1);
        c.kind = kind;
        ++c.revision;
        c.stage.frame();
        c.stage.frame();
        const std::shared_ptr<const Canvas> picture = c.picture();
        REQUIRE(picture != nullptr);
        CHECK_FALSE(picture->under.empty());
    }
}
