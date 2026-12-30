#include "tilemap_palette_view.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/layout.h"
#include "tilemap_section.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

// floor(v) as a tile column or row in 0..hi (clamped as a float: a tiny tile step makes a number no int can hold).
int cell_of(float v, int hi) {
    if (!(v > 0.0f)) return 0;  // also NaN
    return v >= static_cast<float>(hi) ? hi : static_cast<int>(std::floor(v));
}

// The part `src` of the loaded picture (picture pixels) drawn over `dst` (the canvas's pixels), cut to `clip`.
void add_picture(toolui::Canvas& canvas, const ImagePicture& picture, const Rect& src, const Rect& dst,
                 const Rect& clip, std::vector<ImagePicture::Piece>& pieces) {
    if (src.w <= 0.0f || src.h <= 0.0f) return;
    const int x0 = static_cast<int>(std::floor(src.x)), y0 = static_cast<int>(std::floor(src.y));
    pieces.clear();
    picture.pieces(
        {x0, y0, static_cast<int>(std::ceil(src.x + src.w)) - x0, static_cast<int>(std::ceil(src.y + src.h)) - y0},
        pieces);
    const float sx = dst.w / src.w, sy = dst.h / src.h;
    for (const ImagePicture::Piece& p : pieces) {
        const float px = static_cast<float>(p.rect.x), py = static_cast<float>(p.rect.y);
        const float pw = static_cast<float>(p.rect.w), ph = static_cast<float>(p.rect.h);
        // the piece, where it lands, cut to the part asked for and to the canvas
        const float left = std::max({dst.x + (px - src.x) * sx, dst.x, clip.x});
        const float top = std::max({dst.y + (py - src.y) * sy, dst.y, clip.y});
        const float right = std::min({dst.x + (px + pw - src.x) * sx, dst.x + dst.w, clip.x + clip.w});
        const float bottom = std::min({dst.y + (py + ph - src.y) * sy, dst.y + dst.h, clip.y + clip.h});
        if (right <= left || bottom <= top) continue;
        const auto u = [&](float x) { return p.u0 + (p.u1 - p.u0) * ((x - dst.x) / sx + src.x - px) / pw; };
        const auto v = [&](float y) { return p.v0 + (p.v1 - p.v0) * ((y - dst.y) / sy + src.y - py) / ph; };
        toolui::CanvasImage image;
        image.rect = {left, top, right - left, bottom - top};
        image.view = p.view;
        image.uv0 = {u(left), v(top)};
        image.uv1 = {u(right), v(bottom)};
        image.nearest = true;
        canvas.images.push_back(image);
    }
}

void add_box(toolui::Canvas& canvas, toolui::CanvasOp::Kind kind, const Rect& r, const Rect& clip, const Color& color,
             float width = 1.0f) {
    const float left = std::max(r.x, clip.x), top = std::max(r.y, clip.y);
    const float right = std::min(r.x + r.w, clip.x + clip.w), bottom = std::min(r.y + r.h, clip.y + clip.h);
    if (right <= left || bottom <= top) return;
    toolui::CanvasOp op;
    op.kind = kind;
    op.color = color;
    op.width = width;
    op.p[0] = {left, top};
    op.p[1] = {right - left, bottom - top};
    canvas.ops.push_back(op);
}

// The tiles in view, as items of the canvas: an agent finds them and presses them.
class PaletteItems final : public toolui::NodeItems {
public:
    std::string base;
    Rect canvas;  // pixels of the framebuffer
    TilesetCut cut;
    int c0 = 0, c1 = 0, r0 = 0, r1 = 0;  // in view, one past the last
    float zoom = 1.0f, margin = 0.0f, spacing = 0.0f, scale = 1.0f;
    Vec2 tile, scroll;
    int current = -1;

    void items(std::vector<toolui::NodeItem>& out) const override {
        for (int r = r0; r < r1; ++r)
            for (int c = c0; c < c1; ++c) out.push_back(make(r * cut.columns + c));
    }
    std::optional<toolui::NodeItem> item(std::string_view id) const override {
        for (int r = r0; r < r1; ++r)
            for (int c = c0; c < c1; ++c)
                if (id == id_of(r * cut.columns + c)) return make(r * cut.columns + c);
        return std::nullopt;
    }
    std::string at(Vec2 point) const override {
        for (int r = r0; r < r1; ++r)
            for (int c = c0; c < c1; ++c) {
                const Rect rect = rect_of(r * cut.columns + c);
                if (point.x >= rect.x && point.y >= rect.y && point.x < rect.x + rect.w && point.y < rect.y + rect.h)
                    return id_of(r * cut.columns + c);
            }
        return {};
    }

private:
    std::string id_of(int index) const { return std::format("{}/t{}", base, index); }
    Rect rect_of(int index) const {
        const float px = margin + static_cast<float>(index % cut.columns) * (tile.x + spacing);
        const float py = margin + static_cast<float>(index / cut.columns) * (tile.y + spacing);
        return {canvas.x + (px * zoom - scroll.x) * scale, canvas.y + (py * zoom - scroll.y) * scale,
                tile.x * zoom * scale, tile.y * zoom * scale};
    }
    toolui::NodeItem make(int index) const {
        toolui::NodeItem it;
        it.id = id_of(index);
        it.name = std::format("tile {}", index);
        it.rect = rect_of(index);
        it.selected = index == current;
        return it;
    }
};

}  // namespace

int TilemapPaletteView::tile_at(const TilemapHost& host, const TilesetCut& cut, Vec2 at) const {
    if (at.x < 0.0f || at.y < 0.0f || at.x >= width_ || at.y >= height_) return -1;
    const float z = std::clamp(host.state->paletteZoom, kMinZoom, kMaxZoom);
    return tilemap_tileset_index_at(*host.map, cut, host.tileset->width, host.tileset->height, (at.x + scroll_.x) / z,
                                    (at.y + scroll_.y) / z);
}

std::optional<Vec2> TilemapPaletteView::tile_middle(const TilemapHost& host, int index) const {
    if (!host.tileset || !host.map) return std::nullopt;
    const TilesetCut cut = tilemap_tileset_cut(*host.map, host.tileset->width, host.tileset->height);
    float x = 0, y = 0;
    if (!tilemap_tileset_tile_origin(*host.map, cut, host.tileset->width, host.tileset->height, index, x, y))
        return std::nullopt;
    const float z = std::clamp(host.state->paletteZoom, kMinZoom, kMaxZoom);
    const Vec2 at{(x + host.map->tileSize.x * 0.5f) * z - scroll_.x, (y + host.map->tileSize.y * 0.5f) * z - scroll_.y};
    if (at.x < 0.0f || at.y < 0.0f || at.x >= width_ || at.y >= height_) return std::nullopt;
    return at;
}

bool TilemapPaletteView::animating(const toolui::Ui& ui) const {
    if (!playing_) return false;
    const toolui::Node* canvas = ui.find(canvasId_);
    return canvas && canvas->visible();
}

Vec2 TilemapPaletteView::scroll_room(const TilemapHost& host) const {
    const float z = std::clamp(host.state->paletteZoom, kMinZoom, kMaxZoom);
    return {std::max(0.0f, static_cast<float>(host.tileset->width) * z - width_),
            std::max(0.0f, static_cast<float>(host.tileset->height) * z - height_)};
}

void TilemapPaletteView::clamp_scroll(const TilemapHost& host) {
    const Vec2 most = scroll_room(host);
    scroll_.x = std::clamp(scroll_.x, 0.0f, most.x);
    scroll_.y = std::clamp(scroll_.y, 0.0f, most.y);
}

void TilemapPaletteView::show_tile(const TilemapHost& host, const TilesetCut& cut, int index) {
    const float z = std::clamp(host.state->paletteZoom, kMinZoom, kMaxZoom);
    float x = 0, y = 0;
    if (!tilemap_tileset_tile_origin(*host.map, cut, host.tileset->width, host.tileset->height, index, x, y)) return;
    // the far edge first: a tile larger than the view shows its near one
    scroll_.x = std::min(std::max(scroll_.x, (x + host.map->tileSize.x) * z - width_), x * z);
    scroll_.y = std::min(std::max(scroll_.y, (y + host.map->tileSize.y) * z - height_), y * z);
    clamp_scroll(host);
}

void TilemapPaletteView::drop_choice(toolui::Ui& ui, TilemapUi& t) {
    t.paletteDragFrom = t.paletteDragTo = -1;
    keyed_ = false;
    ui.invalidate();
}

// The arrows move the choice from the current tile; with Shift it grows from where it was into a block. Enter presses
// the canvas, which picks it as the end of a drag does.
void TilemapPaletteView::key_choice(toolui::Ui& ui, const TilemapHost& host, const toolui::FieldInput& in,
                                    const TilesetCut& cut) {
    TilemapUi& t = *host.state;
    if (in.key == toolui::UiKey::Escape) {
        if (keyed_) drop_choice(ui, t);
        return;
    }
    const int dx = in.key == toolui::UiKey::Left ? -1 : in.key == toolui::UiKey::Right ? 1 : 0;
    const int dy = in.key == toolui::UiKey::Up ? -1 : in.key == toolui::UiKey::Down ? 1 : 0;
    if ((dx == 0 && dy == 0) || cut.count <= 0 || cut.columns <= 0) return;
    const int at = keyed_ ? t.paletteDragTo : t.tile < 0 ? 0 : tile_index(t.tile);
    const int from = std::clamp(at, 0, cut.count - 1);
    const int column = std::clamp(from % cut.columns + dx, 0, cut.columns - 1);
    const int row = std::clamp(from / cut.columns + dy, 0, cut.rows - 1);
    const int to = std::min(row * cut.columns + column, cut.count - 1);
    if ((in.modifiers & toolui::mods::kShift) == 0)
        t.paletteDragFrom = to;
    else if (!keyed_)
        t.paletteDragFrom = from;
    t.paletteDragTo = to;
    keyed_ = true;
    show_tile(host, cut, to);
    ui.invalidate();
}

void TilemapPaletteView::input(toolui::Ui& ui, const TilemapHost& host, const toolui::Response& r,
                               const TilesetCut& cut) {
    TilemapUi& t = *host.state;
    float& z = t.paletteZoom;
    z = std::clamp(z, kMinZoom, kMaxZoom);
    const auto zoom_by = [&](float factor) {
        const float next = std::clamp(z * factor, kMinZoom, kMaxZoom);
        if (next == z) return;
        // the point of the picture under the pointer stays there
        scroll_ = (scroll_ + r.pointer) * (next / z) - r.pointer;
        z = next;
        ui.invalidate();
    };
    if (r.wheel.x != 0.0f || r.wheel.y != 0.0f) {
        if ((r.wheelModifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0)
            zoom_by(std::pow(r.preciseWheel ? 1.01f : 1.25f, -r.wheel.y));
        else
            scroll_ = scroll_ + r.wheel * (r.preciseWheel ? 1.0f : 40.0f);
        ui.invalidate();
    }
    if (r.pinch != 1.0f) zoom_by(r.pinch);
    if (r.panDrag) {
        if (r.dragging || r.dragEnded) scroll_ = scroll_ - r.dragDelta;
        clamp_scroll(host);
        return;
    }
    clamp_scroll(host);
    t.paletteHover = r.hovered ? tile_at(host, cut, r.pointer) : -1;

    if (t.paletteDragFrom < 0) keyed_ = false;  // given up elsewhere (the tool was)
    if (r.focusLost && keyed_) drop_choice(ui, t);
    for (const toolui::FieldInput& in : r.input) {
        if (in.kind == toolui::FieldInput::Kind::Press && !in.secondary) {
            keyed_ = false;
            t.paletteDragFrom = t.paletteDragTo = tile_at(host, cut, in.at);
            ui.invalidate();
        } else if (in.kind == toolui::FieldInput::Kind::Key) {
            key_choice(ui, host, in, cut);
        }
    }
    if (r.dragging || r.dragEnded) {
        const int under = tile_at(host, cut, r.pointer);
        if (under >= 0 && under != t.paletteDragTo) {
            t.paletteDragTo = under;
            ui.invalidate();
        }
    }
    if (r.dragCancelled) {
        t.paletteDragFrom = t.paletteDragTo = -1;
        ui.invalidate();
        return;
    }
    if (!r.clicked() && !r.dragEnded) return;
    const int from = t.paletteDragFrom, to = t.paletteDragTo;
    t.paletteDragFrom = t.paletteDragTo = -1;
    keyed_ = false;
    if (from < 0 || from >= cut.count) return;
    ui.invalidate();
    if (to >= 0 && to != from) {
        const TileBlock block = tilemap_palette_block(cut, from, to, tile_flags(t.tile));
        if (block.w <= 0) return;
        host.setMode(TilemapMode::Stamp);  // (ends a stroke, gives the other tools up)
        t.stamp = block;
        t.stampIsLogic = false;
        t.stampTurns = 0;
        t.stampFlipX = t.stampFlipY = false;
        ++t.palettePicks;
        t.notice = std::format("Picked a block of {} x {} tiles: click in the viewport to stamp it (R turns, X and Y "
                               "mirror).",
                               block.w, block.h);
    } else {
        t.tile = from | tile_flags(t.tile);
        host.useBrush();
        ++t.palettePicks;
        t.notice = std::format("Picked tile {}.", from);
    }
}

std::shared_ptr<const toolui::Canvas> TilemapPaletteView::paint(toolui::Ui& ui, const TilemapHost& host,
                                                                const TilesetCut& cut) {
    TilemapUi& t = *host.state;
    const Tilemap& tm = *host.map;
    const ToolTileset& set = *host.tileset;
    const float scale = std::max(ui.scale(), 0.01f);
    const float z = std::clamp(t.paletteZoom, kMinZoom, kMaxZoom);
    const Rect last = ui.last_rect(canvasId_);
    auto canvas = std::make_shared<toolui::Canvas>();
    canvas->width = last.w;
    canvas->height = last.h;
    auto items = std::make_shared<PaletteItems>();
    items->base = canvasId_;
    items->canvas = last;
    items->cut = cut;
    playing_ = false;
    if (last.w <= 0.0f || last.h <= 0.0f) {
        ui.set_items(canvasId_, items);
        return canvas;
    }
    const Rect view{0.0f, 0.0f, last.w, last.h};
    const Color back = Color::rgba8(36, 36, 42);
    canvas->checkers.push_back({view, std::max(last.w, last.h), back, back});

    // picture pixel -> pixel of the canvas
    const auto at = [&](float x, float y, float w, float h) {
        return Rect{(x * z - scroll_.x) * scale, (y * z - scroll_.y) * scale, w * z * scale, h * z * scale};
    };
    const float margin = static_cast<float>(std::max(0, tm.margin)),
                spacing = static_cast<float>(std::max(0, tm.spacing));
    const Vec2 pitch{tm.tileSize.x + spacing, tm.tileSize.y + spacing};
    const float x0 = scroll_.x / z, y0 = scroll_.y / z;
    const float x1 = std::min((scroll_.x + width_) / z, static_cast<float>(set.width));
    const float y1 = std::min((scroll_.y + height_) / z, static_cast<float>(set.height));
    std::vector<ImagePicture::Piece> pieces;
    add_picture(*canvas, *set.picture, {x0, y0, x1 - x0, y1 - y0}, at(x0, y0, x1 - x0, y1 - y0), view, pieces);

    // the tiles in view
    const int c0 = cell_of((x0 - margin) / pitch.x, cut.columns);
    const int c1 = std::min(cut.columns, cell_of((x1 - margin) / pitch.x, cut.columns) + 1);
    const int r0 = cell_of((y0 - margin) / pitch.y, cut.rows);
    const int r1 = std::min(cut.rows, cell_of((y1 - margin) / pitch.y, cut.rows) + 1);
    const bool detail = static_cast<long long>(std::max(0, c1 - c0)) * std::max(0, r1 - r0) <= kDetailTiles;
    const float tw = tm.tileSize.x * z, th = tm.tileSize.y * z;  // logical units
    const auto tile_rect = [&](int index) {
        return at(margin + static_cast<float>(index % cut.columns) * pitch.x,
                  margin + static_cast<float>(index / cut.columns) * pitch.y, tm.tileSize.x, tm.tileSize.y);
    };
    items->zoom = z;
    items->margin = margin;
    items->spacing = spacing;
    items->scale = scale;
    items->tile = tm.tileSize;
    items->scroll = scroll_;
    items->current = t.tile < 0 ? -1 : tile_index(t.tile);
    if (detail) {
        items->c0 = c0;
        items->c1 = c1;
        items->r0 = r0;
        items->r1 = r1;
    }
    ui.set_items(canvasId_, items);

    if (detail) {
        const bool outlines = t.paletteGrid && tw >= 6.0f;
        const float k = std::clamp(std::min(tw, th) * 0.28f, 3.0f, 8.0f) * scale;
        const Color line = Color::rgba8(255, 255, 255, 38);
        const TilemapPaletteMarks& marks = t.paletteMarks;
        for (int row = r0; row < r1; ++row)
            for (int col = c0; col < c1; ++col) {
                const int index = row * cut.columns + col;
                const Rect r = tile_rect(index);
                const auto animation = marks.animationOf.find(index);
                if (animation != marks.animationOf.end() && animation->second < marks.animations.size()) {
                    // the frame it shows now, over its own picture
                    const int frame = tilemap_animation_frame(marks.animations[animation->second], host.nowMs);
                    float fx = 0, fy = 0;
                    if (tilemap_tileset_tile_origin(tm, cut, set.width, set.height, frame, fx, fy))
                        add_picture(*canvas, *set.picture, {fx, fy, tm.tileSize.x, tm.tileSize.y}, r, view, pieces);
                    playing_ = true;
                }
                if (outlines) add_box(*canvas, toolui::CanvasOp::Kind::Border, r, view, line);
                if (animation != marks.animationOf.end())
                    add_box(*canvas, toolui::CanvasOp::Kind::Box, {r.x + r.w - k, r.y, k, k}, view,
                            Color::rgba8(120, 230, 120));
                if (marks.shapes.count(index) != 0)
                    add_box(*canvas, toolui::CanvasOp::Kind::Box, {r.x, r.y + r.h - k, k, k}, view,
                            Color::rgba8(90, 200, 255));
                if (marks.solid.count(index) != 0)
                    add_box(*canvas, toolui::CanvasOp::Kind::Box, {r.x + r.w - k, r.y + r.h - k, k, k}, view,
                            Color::rgba8(255, 110, 100));
            }
    }
    if (items->current >= 0 && items->current < cut.count)
        add_box(*canvas, toolui::CanvasOp::Kind::Border, tile_rect(items->current), view, Color::rgba8(255, 220, 90),
                2.0f * scale);
    if (t.paletteHover >= 0 && t.paletteHover < cut.count)
        add_box(*canvas, toolui::CanvasOp::Kind::Border, tile_rect(t.paletteHover), view,
                Color::rgba8(255, 255, 255, 200), scale);
    if (t.paletteDragFrom >= 0 && t.paletteDragTo >= 0 && (keyed_ || t.paletteDragTo != t.paletteDragFrom) &&
        t.paletteDragFrom < cut.count && t.paletteDragTo < cut.count) {
        const Rect a = tile_rect(t.paletteDragFrom), b = tile_rect(t.paletteDragTo);
        const float left = std::min(a.x, b.x), top = std::min(a.y, b.y);
        const Rect both{left, top, std::max(a.x + a.w, b.x + b.w) - left, std::max(a.y + a.h, b.y + b.h) - top};
        add_box(*canvas, toolui::CanvasOp::Kind::Box, both, view, Color::rgba8(255, 220, 90, 40));
        add_box(*canvas, toolui::CanvasOp::Kind::Border, both, view, Color::rgba8(255, 220, 90), 2.0f * scale);
    }
    // Where the view is in the picture, as a scroll area shows it (the wheel moves it, so there is nothing to drag).
    const float bar = std::max(1.0f, std::round(ui.theme().size(toolui::Size::Bar) * scale));
    const float inset = 2.0f * scale;
    for (const bool vertical : {true, false}) {
        const float length = vertical ? last.h : last.w;
        const float content = static_cast<float>(vertical ? set.height : set.width) * z * scale;
        if (content <= length) continue;
        const float thumb = std::floor(std::max(std::min(length, 3.0f * bar), length * length / content));
        const float scrolled = std::clamp((vertical ? scroll_.y : scroll_.x) * scale, 0.0f, content - length);
        const float start = std::floor((length - thumb) * scrolled / (content - length));
        toolui::CanvasOp mark;
        mark.color = ui.theme().color(toolui::ColorRole::LineStrong);
        mark.p[0] = vertical ? Vec2{last.w - bar + inset, start + inset} : Vec2{start + inset, last.h - bar + inset};
        const float thick = std::max(1.0f, bar - 2.0f * inset), along = std::max(1.0f, thumb - 2.0f * inset);
        mark.p[1] = vertical ? Vec2{thick, along} : Vec2{along, thick};
        mark.radius = thick * 0.5f;
        canvas->ops.push_back(mark);
    }
    return canvas;
}

void TilemapPaletteView::declare(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    const ToolTileset& set = *host.tileset;
    const TilesetCut cut = tilemap_tileset_cut(*host.map, set.width, set.height);
    if (shownFor_ != host.map->tileset) {
        shownFor_ = host.map->tileset;
        scroll_ = {};
        keyed_ = false;
    }
    tool_row(ui, "zoom-row", "editor.tilemap.zoom"_k);
    tool_mark(ui, host.named, "tm:palette:zoom", "zoom");
    tool_slider(ui, "zoom", "editor.tilemap.zoom"_k, t.paletteZoom, kMinZoom, kMaxZoom, 0.25, 2,
                "editor.tilemap.zoomTip"_k);
    ui.close();
    tool_mark(ui, host.named, "tm:palette:grid", "grid");
    tool_check(ui, "grid", "editor.tilemap.grid"_k, t.paletteGrid, "editor.tilemap.gridTip"_k);

    const float height = std::clamp(host.paletteHeight, kMinHeight, kMaxHeight);
    canvasId_ = ui.child_id("palette");
    if (host.named) host.named("tm:palette", canvasId_);
    const float scale = std::max(ui.scale(), 0.01f);
    const Rect last = ui.last_rect(canvasId_);
    width_ = last.w / scale;
    height_ = last.h / scale;
    const toolui::Response r = ui.response(canvasId_);
    if (width_ > 0.0f) input(ui, host, r, cut);

    toolui::NodeDesc node;
    node.kind = "canvas";
    node.role = toolui::Role::Canvas;
    node.name = "editor.tilemap.palette"_k;
    node.value = Json{{"tiles", cut.count},
                      {"columns", cut.columns},
                      {"rows", cut.rows},
                      {"tile", t.tile < 0 ? -1 : tile_index(t.tile)}};
    node.layout.height = height;
    node.layout.shrink = 0.0f;
    node.layout.minWidth = 0.0f;
    node.input.click = node.input.drag = node.input.presses = node.input.wheel = true;
    node.input.motion = node.input.hover = node.input.focus = node.input.pan = true;
    node.input.arrows = true;
    node.input.escape = t.paletteDragFrom >= 0;
    // The wheel goes on to the Inspector where the picture has nothing more that way; a zoom is kept.
    const Vec2 room = scroll_room(host);
    node.input.wheelZooms = true;
    node.input.wheelAxes = room.x > 0.0f ? toolui::ScrollAxis::Both : toolui::ScrollAxis::Y;
    node.input.wheelAtStart = scroll_.y <= 0.5f;
    node.input.wheelAtEnd = scroll_.y >= room.y - 0.5f;
    node.decor.ring = true;
    node.canvas = paint(ui, host, cut);
    // another size than last time (the first build, a wider window): the next build paints for it
    node.decor.measured = true;
    ui.leaf("palette", node);

    declare_grip(ui, host);
    declare_under(ui, host, cut);
}

void TilemapPaletteView::declare_grip(toolui::Ui& ui, const TilemapHost& host) {
    toolui::NodeDesc bar;
    bar.kind = "paletteGrip";
    bar.role = toolui::Role::Splitter;
    bar.name = "editor.tilemap.paletteGrip"_k;
    bar.tooltip = "editor.tilemap.paletteGripTip"_k;
    bar.value = host.paletteHeight;
    bar.input.click = bar.input.drag = bar.input.focus = bar.input.arrows = bar.input.hover = true;
    bar.layout.height = 8.0f;
    bar.layout.shrink = 0.0f;
    bar.layout.align = toolui::Align::Center;
    bar.layout.justify = toolui::Justify::Center;
    const std::string id = ui.child_id("grip");
    if (host.named) host.named("tm:palette:grip", id);
    ui.open("grip", bar);
    toolui::NodeDesc line;
    line.layout.width = 40.0f;
    line.layout.height = 2.0f;
    line.decor.skin = toolui::Skin::Button;
    ui.leaf("line", line);
    ui.close();

    const toolui::Response& r = ui.response(id);
    float wanted = host.paletteHeight;
    if (r.dragStarted) dragHeight_ = std::clamp(host.paletteHeight, kMinHeight, kMaxHeight);
    if ((r.dragging || r.dragEnded) && r.dragTotal.y != 0.0f) wanted = dragHeight_ + r.dragTotal.y;
    for (const toolui::FieldInput& in : r.input) {
        if (in.kind != toolui::FieldInput::Kind::Key || (in.key != toolui::UiKey::Up && in.key != toolui::UiKey::Down))
            continue;
        wanted += in.key == toolui::UiKey::Down ? 20.0f : -20.0f;
    }
    if (r.doubleClicked) wanted = kDefaultHeight;
    wanted = std::clamp(wanted, kMinHeight, kMaxHeight);
    if (wanted != host.paletteHeight && host.setPaletteHeight) {
        host.setPaletteHeight(wanted);
        ui.invalidate();
    }
}

void TilemapPaletteView::declare_under(toolui::Ui& ui, const TilemapHost& host, const TilesetCut& cut) {
    TilemapUi& t = *host.state;
    const TilemapPaletteMarks& marks = t.paletteMarks;
    const int under = t.paletteHover >= 0 && t.paletteHover < cut.count ? t.paletteHover : -1;
    const TileAnimation* animation = nullptr;
    if (under >= 0) {
        const auto it = marks.animationOf.find(under);
        if (it != marks.animationOf.end() && it->second < marks.animations.size())
            animation = &marks.animations[it->second];
    }
    tool_mark(ui, host.named, "tm:palette:hover", "hover");
    if (under < 0) {
        panel_note(ui, "hover", "editor.tilemap.paletteHint"_k, false, false);
    } else {
        // One whole clause a fact.
        const auto say = [&ui](const toolui::Text& text) { return std::string(ui.strings().resolve(text)); };
        std::string what = say({"editor.tilemap.say.underMouse"_k,
                                Json{{"tile", under}, {"column", under % cut.columns}, {"row", under / cut.columns}}});
        if (animation)
            what += "  -  " +
                    say({"editor.tilemap.say.animated"_k,
                         Json{{"count", animation->frames.size()}, {"ms", std::format("{:g}", animation->totalMs)}}});
        if (marks.shapes.count(under) != 0) what += "  -  " + say("editor.tilemap.say.hasShapes"_k);
        if (marks.solid.count(under) != 0) what += "  -  " + say("editor.tilemap.say.solid"_k);
        toolui::LabelProps line;
        line.text = literal_text(what);
        line.tooltip = literal_text(what);
        line.dim = true;
        toolui::label(ui, "hover", line);
    }
    // The frames of the animated tile under the pointer: a row a map with animations always keeps, so nothing jumps.
    if (!marks.animations.empty()) {
        constexpr int kShown = 16;
        toolui::NodeDesc frames;
        frames.kind = "canvas";
        frames.layout.height = 32.0f;
        frames.layout.shrink = 0.0f;
        frames.layout.minWidth = 0.0f;
        frames.decor.measured = true;
        const float scale = std::max(ui.scale(), 0.01f);
        const Rect last = ui.last_rect(ui.child_id("frames"));
        auto picture = std::make_shared<toolui::Canvas>();
        picture->width = last.w;
        picture->height = last.h;
        if (animation) {
            const Rect view{0.0f, 0.0f, last.w, last.h};
            std::vector<ImagePicture::Piece> pieces;
            const int n = static_cast<int>(std::min<std::size_t>(animation->frames.size(), kShown));
            for (int i = 0; i < n; ++i) {
                float fx = 0, fy = 0;
                if (!tilemap_tileset_tile_origin(*host.map, cut, host.tileset->width, host.tileset->height,
                                                 animation->frames[static_cast<std::size_t>(i)].tile, fx, fy))
                    continue;
                add_picture(*picture, *host.tileset->picture, {fx, fy, host.map->tileSize.x, host.map->tileSize.y},
                            {static_cast<float>(i) * 34.0f * scale, 0.0f, 32.0f * scale, 32.0f * scale}, view, pieces);
            }
        }
        frames.canvas = std::move(picture);
        ui.leaf("frames", frames);
    }
    panel_note(
        ui, "legend",
        Text("editor.tilemap.legend"_k, Json{{"count", cut.count}, {"columns", cut.columns}, {"rows", cut.rows}}));
}

}  // namespace fa::editor
