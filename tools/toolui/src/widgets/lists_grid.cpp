// The grid of pictures (fa/toolui/widgets/lists.h): the rows of a list as tiles, as many to a line as there is room for,
// with the same selection, keyboard and drag and drop.
#include <algorithm>
#include <cmath>
#include <utility>

#include "fa/toolui/widgets/feedback.h"

#include "clip.h"
#include "widgets/lists_core.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace lists {

namespace {

constexpr float kLeastTile = 16.0f, kMostTile = 512.0f;
constexpr std::size_t kGuessedColumns = 4;  // before the first layout

// Kept by the grid's id.
struct GridMem {
    std::set<std::string, std::less<>> seen;  // the tiles whose pictures the last build asked for
};

class GridView : public View {
public:
    GridView(Ui& ui, std::string_view key, ViewSpec spec, const GridProps& props, ListResult& out)
        : View(ui, key, std::move(spec), props.model, out), props_(props),
          side_(std::isfinite(props.tile) ? std::clamp(props.tile, kLeastTile, kMostTile) : 96.0f) {}

    std::set<std::string, std::less<>> seen;  // by this build

private:
    float gap() const { return ui_.theme().space(Space::X8); }
    float pad() const { return ui_.theme().space(Space::X4); }
    float tile_width() const { return side_ + 2.0f * pad(); }
    // From one tile to the next, as the layout rounds them to pixels.
    double pitch_across() const {
        return double(std::round(tile_width() * scale_) + std::round(gap() * scale_)) / double(scale_);
    }

    std::size_t columns(float widthPx) const override {
        if (!(widthPx > 0.0f)) return kGuessedColumns;
        const float tile = std::max(1.0f, std::round(tile_width() * scale_)), between = std::round(gap() * scale_);
        return std::size_t(std::max(1.0f, std::floor((widthPx + between) / (tile + between))));
    }
    float line_height() const override { return side_ + ui_.theme().size(Size::Control) + 2.0f * pad(); }
    float line_gap() const override { return gap(); }
    float body_width() const override { return 3.0f * ui_.theme().size(Size::Field); }
    std::size_t wanted_lines() const override { return 2; }
    bool even_lines() const override { return true; }
    bool bar_room() const override { return true; }  // so that the bar never changes how many fit a line

    void body_desc(NodeDesc& body) override {
        body.layout.direction = Direction::Row;
        body.layout.wrap = true;
        body.layout.align = Align::Start;
        body.layout.gap = Space::X8;
    }

    std::size_t columns_now() const { return columns(measured_ ? body_.w : 0.0f); }

    std::optional<std::size_t> item_at(double x, double y) const override {
        if (x < 0.0 || y < 0.0 || y >= total()) return std::nullopt;
        const std::size_t line = line_at(y), cols = columns_now();
        if (y > line_top(line) + line_size(line)) return std::nullopt;
        const double column = std::floor(x / pitch_across());
        if (column >= double(cols) || x - column * pitch_across() > double(tile_width())) return std::nullopt;
        const std::size_t i = line * cols + std::size_t(column);
        return i < count() ? std::optional<std::size_t>(i) : std::nullopt;
    }

    DropPlace place_at(double x, double y) const override {
        DropPlace out;
        if (count() == 0) return out;
        const std::size_t cols = columns_now();
        if (const auto i = item_at(x, y)) {
            const double part = (x - double(*i % cols) * pitch_across()) / double(tile_width());
            const bool middle = part >= 0.25 && part <= 0.75;
            if (spec_.dropInto && (!spec_.dropBetween || middle))
                out = {model_->key(*i), DropSide::Into};
            else if (spec_.dropBetween)
                out = {model_->key(*i), part < 0.5 ? DropSide::Before : DropSide::After};
            return out;
        }
        if (!spec_.dropBetween) return out;
        // Between two tiles or past the last of a line: before the next one there, else after the last.
        const std::size_t line = line_at(std::max(0.0, y));
        const double column = std::clamp(std::floor(x / pitch_across()) + 1.0, 0.0, double(cols));
        const std::size_t next = line * cols + std::size_t(column);
        if (y >= total() || next >= count()) return {model_->key(count() - 1), DropSide::After};
        if (std::size_t(column) == cols) return {model_->key(next - 1), DropSide::After};
        return {model_->key(next), DropSide::Before};
    }

    Rect mark_of(const DropPlace& place) const override {
        const auto i = place.key.empty() ? std::nullopt : model_->index_of(place.key);
        if (!i) return View::mark_of({});
        const std::size_t cols = columns_now(), line = *i / cols;
        const float x = float(double(*i % cols) * pitch_across()), y = float(line_top(line));
        const float height = float(line_size(line));
        if (place.side == DropSide::Into) return {x, y, tile_width(), height};
        const float edge = place.side == DropSide::Before ? x - gap() * 0.5f : x + tile_width() + gap() * 0.5f;
        return {std::max(0.0f, edge - 1.0f), y, 2.0f, height};
    }

    void picture(std::size_t row, const std::string& key) {
        // Before thumbnail(), which may change the rows.
        const Icon icon = model_->icon(row).value_or(Icon::File);
        const std::string word = model_->badge(row), wrong = model_->mark(row);
        std::optional<Thumbnail> thumb;
        if (props_.thumbnails && spec_.shown) {
            thumb = props_.thumbnails->thumbnail(key);
            seen.insert(key);
        }
        NodeDesc d;
        d.kind = "picture";
        d.layout.width = d.layout.height = side_;
        d.layout.shrink = 0.0f;
        if (thumb && thumb->view != 0) {
            d.decor.picture = thumb->view;
            d.decor.pictureSize = thumb->size;
            d.decor.uv0 = thumb->uv0;
            d.decor.uv1 = thumb->uv1;
            d.decor.nearest = thumb->nearest;
        } else if (word.empty()) {
            d.decor.icon = icon;
            d.decor.ink = ColorRole::TextDim;
        }
        d.layout.direction = Direction::Column;
        ui_.open("picture", d);
        if (!wrong.empty()) {
            BadgeProps warning;
            warning.text = literal_text(wrong);
            warning.tone = Tone::Warning;
            warning.layout.alignSelf = Align::End;
            toolui::badge(ui_, "mark", warning);
        }
        if ((!thumb || thumb->view == 0) && !word.empty()) {
            NodeDesc label;
            label.kind = "text";
            label.role = Role::Text;
            label.text = literal_text(word);
            label.look.align = render::UiTextAlign::Center;
            label.decor.ink = ColorRole::TextDim;
            label.layout.alignSelf = Align::Stretch;
            label.layout.grow = 1.0f;
            label.layout.minHeight = 0.0f;
            ui_.leaf("word", label);
        }
        ui_.close();
    }

    void declare_renamed() override {
        NodeDesc desc;
        desc.layout.direction = Direction::Column;
        desc.layout.width = desc.layout.minWidth = tile_width();
        desc.layout.height = desc.layout.minHeight = float(line_size(0));
        desc.layout.paddingX = desc.layout.paddingY = Space::X4;
        ui_.open(row_node_key(mem_.renaming), desc);
        rename_field(std::string(mem_.renaming), "", std::string(mem_.renameValue));
        ui_.close();
    }

    void declare_row(std::size_t row, const std::string& nodeKey) override {
        NodeDesc desc;
        const RowInfo info = row_desc(row, desc);
        desc.kind = "tile";
        desc.layout.direction = Direction::Column;
        desc.layout.align = Align::Center;
        desc.layout.width = desc.layout.minWidth = tile_width();
        desc.layout.height = desc.layout.minHeight = float(line_size(0));
        desc.layout.paddingX = desc.layout.paddingY = Space::X4;
        ui_.open(nodeKey, desc);
        picture(row, info.key);
        if (mem_.renaming != info.key || !rename_field(info.key, "", rename_value(row, ""))) {
            NodeDesc label;
            label.kind = "text";
            label.role = Role::Text;
            label.text = literal_text(clipped(info.text, kMaxRowName));
            label.look.align = render::UiTextAlign::Center;
            label.layout.alignSelf = Align::Stretch;
            label.layout.grow = 1.0f;
            label.layout.minHeight = 0.0f;
            ui_.leaf("label", label);
        }
        ui_.close();
    }

    const GridProps& props_;
    float side_;
};

}  // namespace
}  // namespace lists

ListResult grid(Ui& ui, std::string_view key, const GridProps& props) {
    ListResult out;
    lists::ViewSpec spec;
    spec.kind = "grid";
    spec.selection = props.selection;
    spec.multiple = props.multiple;
    spec.renamable = props.renamable;
    spec.renameCheck = &props.renameCheck;
    if (props.rename) spec.rename = &*props.rename;
    spec.dropBetween = props.dropBetween;
    spec.dropInto = props.dropInto;
    spec.panelKeys = props.panelKeys;
    spec.name = props.name;
    spec.placeholder = props.placeholder;
    spec.drag = &props.drag;
    spec.accept = &props.accept;
    spec.tooltip = props.tooltip;
    spec.reason = props.reason;
    spec.enabled = props.enabled;
    spec.shown = props.shown;
    spec.layout = props.layout;
    lists::GridMem& mem = ui.state<lists::GridMem>(ui.child_id(key));
    lists::GridView view(ui, key, std::move(spec), props, out);
    view.run();
    // Tiles a build left out are not tiles that went: their pictures are kept until a whole build.
    if (view.partial()) {
        mem.seen.merge(view.seen);
        return out;
    }
    if (props.thumbnails)
        for (const std::string& was : mem.seen)
            if (!view.seen.count(was)) props.thumbnails->dropped(was);
    mem.seen = std::move(view.seen);
    return out;
}

}  // namespace fa::toolui
