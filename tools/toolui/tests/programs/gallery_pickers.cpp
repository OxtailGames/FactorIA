#include "gallery_pickers.h"

#include <array>
#include <string>

namespace toolui_gallery {

using namespace fa::toolui;

PickersPage::PickersPage()
    : gradient{{{0.0f, fa::Color{1.0f, 0.95f, 0.6f, 1.0f}},
                {0.35f, fa::Color{0.95f, 0.45f, 0.1f, 1.0f}},
                {1.0f, fa::Color{0.3f, 0.05f, 0.1f, 0.0f}}}} {
    // A made-up run of frame times: a saw, a slower wave and three spikes.
    for (int series = 0; series < 3; ++series) {
        std::vector<float>& values = samples.emplace_back(2000);
        for (int i = 0; i < 2000; ++i) {
            const int saw = (i * (series + 3)) % 41, slow = ((i + series * 130) / 200) % 2;
            values[std::size_t(i)] = 2.0f + float(series) + float(saw) * 0.03f + float(slow) * 0.8f;
        }
        values[std::size_t(500 + series * 450)] += 8.0f;
    }
}

void PickersPage::declare(Ui& ui) {
    Layout page;
    page.direction = Direction::Row;
    page.gap = Space::X16;
    page.padding(Space::X16);
    ui.row("page", page);
    Layout column;
    column.direction = Direction::Column;
    column.gap = Space::X8;
    column.width = 300.0f;
    ui.column("left", column);
    {
        ColorFieldProps field;
        field.name = literal_text("Tint");
        field.value = color;
        field.hdr = true;
        field.dropper = [](fa::Vec2, ColorPicked) {};
        color = color_field(ui, "tint", field).value;
    }
    ui.close();
    Layout right = column;
    right.width = 460.0f;
    ui.column("right", right);
    {
        GradientEditorProps editor;
        editor.name = literal_text("Fire");
        editor.value = gradient;
        gradient = gradient_editor(ui, "gradient", editor).value;
        const std::array<PlotSeries, 3> series{PlotSeries{literal_text("Scripts"), samples[0]},
                                               PlotSeries{literal_text("Physics"), samples[1]},
                                               PlotSeries{literal_text("Render"), samples[2]}};
        for (const PlotKind kind : {PlotKind::Line, PlotKind::Stacked, PlotKind::Bars}) {
            PlotProps plotted;
            plotted.name = literal_text("Frame");
            plotted.series = series;
            plotted.revision = 1;
            plotted.kind = kind;
            plotted.unit = "ms";
            if (kind == PlotKind::Line) plotted.budget = 11.1f;
            if (kind == PlotKind::Stacked) plotted.selection = PlotRange{600, 900};
            plot(ui, "plot" + std::to_string(int(kind)), plotted);
        }
    }
    ui.close();
    ui.close();
}

void PickersPage::drive(Ui& ui, int pass) {
    const Node* field = ui.find("pickers/page/left/tint");
    if (pass != 1 || !field) return;
    const float x = field->rect.x + field->rect.w * 0.5f, y = field->rect.y + field->rect.h * 0.5f;
    ui.feed(InputEvent::move(x, y));
    ui.feed(InputEvent::down(x, y));
    ui.feed(InputEvent::up(x, y));
}

}  // namespace toolui_gallery
