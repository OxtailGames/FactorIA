// The pure parts of the tileset palette of the Tilemap tool (docs/editor/EDITOR_TILEMAP.md, "The palette"): the cut of the
// picture, the tile under a pixel, the block of a drag, the animated tiles and the colours of the logic values.
// tilemap_tool_tests.cpp tests them without a window; the canvas that shows them is tilemap_palette_view.cpp.
#include <algorithm>
#include <cmath>

#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"
#include "tilemap_ui.h"

namespace fa::editor {

namespace {
// A tileset cut into more tiles than this has no palette (tilemap_tileset_cut answers an empty cut).
constexpr int kMaxPaletteTiles = 1 << 24;
}  // namespace

// ------------------------------------------------------------------------------------------------------------- pure parts --
TilesetCut tilemap_tileset_cut(const Tilemap& tm, int imageW, int imageH) {
    TilesetCut cut;
    const int count = tileset_tile_count(tm, imageW, imageH);
    const int columns = tileset_columns(tm, imageW);
    // A tileSize far below a pixel cuts billions of tiles: no palette (it would walk them) and no cut to build a block from.
    if (count <= 0 || columns <= 0 || count > kMaxPaletteTiles) return cut;
    cut.columns = columns;
    cut.rows = count / columns;
    cut.count = cut.columns * cut.rows;
    return cut;
}

bool tilemap_tileset_tile_origin(const Tilemap& tm, const TilesetCut& cut, int imageW, int imageH, int index, float& x,
                                 float& y) {
    if (cut.columns <= 0 || index < 0 || index >= cut.count) return false;
    const float margin = float(std::max(0, tm.margin)), spacing = float(std::max(0, tm.spacing));
    x = margin + float(index % cut.columns) * (tm.tileSize.x + spacing);
    y = margin + float(index / cut.columns) * (tm.tileSize.y + spacing);
    return x + tm.tileSize.x <= float(imageW) + 0.01f && y + tm.tileSize.y <= float(imageH) + 0.01f;
}

int tilemap_tileset_index_at(const Tilemap& tm, const TilesetCut& cut, int imageW, int imageH, float x, float y) {
    if (cut.columns <= 0 || !(tm.tileSize.x > 0.0f) || !(tm.tileSize.y > 0.0f) || !std::isfinite(x) ||
        !std::isfinite(y))
        return -1;
    const float margin = float(std::max(0, tm.margin)), spacing = float(std::max(0, tm.spacing));
    const float fx = (x - margin) / (tm.tileSize.x + spacing), fy = (y - margin) / (tm.tileSize.y + spacing);
    if (fx < 0.0f || fy < 0.0f || fx >= float(cut.columns) || fy >= float(cut.rows)) return -1;
    const int index = int(fy) * cut.columns + int(fx);
    float ox = 0, oy = 0;
    return tilemap_tileset_tile_origin(tm, cut, imageW, imageH, index, ox, oy) ? index : -1;
}

TileBlock tilemap_palette_block(const TilesetCut& cut, int a, int b, int flags) {
    TileBlock out;
    if (cut.columns <= 0 || a < 0 || b < 0 || a >= cut.count || b >= cut.count) return out;
    const int c0 = std::min(a % cut.columns, b % cut.columns), c1 = std::max(a % cut.columns, b % cut.columns);
    const int r0 = std::min(a / cut.columns, b / cut.columns), r1 = std::max(a / cut.columns, b / cut.columns);
    out.w = c1 - c0 + 1;
    out.h = r1 - r0 + 1;
    out.tiles.reserve(std::size_t(out.w) * std::size_t(out.h));
    for (int r = r0; r <= r1; ++r)
        for (int c = c0; c <= c1; ++c) out.tiles.push_back((r * cut.columns + c) | flags);
    return out;
}

int tilemap_animation_frame(const TileAnimation& a, double ms) {
    if (a.frames.empty() || !(a.totalMs > 0.0) || !std::isfinite(ms)) return a.tile;
    double at = std::fmod(ms, a.totalMs);
    if (at < 0.0) at += a.totalMs;
    for (const TileAnimationFrame& f : a.frames) {
        if (at < f.ms) return f.tile;
        at -= f.ms;
    }
    return a.frames.back().tile;
}

int tilemap_animated_tile(const std::vector<TileAnimation>& animations, int tile, double ms) {
    for (const TileAnimation& a : animations)
        if (a.tile == tile) return tilemap_animation_frame(a, ms);
    return tile;
}

void tilemap_palette_marks_update(TilemapPaletteMarks& marks, const Tilemap& tm) {
    if (marks.animationsSource != tm.tileAnimations) {
        marks.animationsSource = tm.tileAnimations;
        marks.animations = parse_tile_animations_lenient(tm.tileAnimations);
        marks.animationOf.clear();
        for (std::size_t i = 0; i < marks.animations.size(); ++i)
            marks.animationOf.emplace(marks.animations[i].tile, i);
    }
    if (marks.shapesSource != tm.tileShapes) {
        marks.shapesSource = tm.tileShapes;
        marks.shapes.clear();
        if (tm.tileShapes.is_array())
            for (const Json& e : tm.tileShapes) {
                if (!e.is_object() || !e.contains("tile") || !e["tile"].is_number_integer()) continue;
                if (!e.contains("shapes") || !e["shapes"].is_array() || e["shapes"].empty()) continue;
                const long long t = e["tile"].get<long long>();
                if (t >= 0 && t < (1LL << 28)) marks.shapes.insert(int(t));
            }
    }
    if (marks.terrainsSource != tm.terrains) {
        marks.terrainsSource = tm.terrains;
        auto parsed = parse_terrains(tm.terrains);
        marks.terrains = parsed.ok() ? std::move(*parsed) : std::vector<Terrain>{};
    }
    if (marks.solidSource != tm.solidTiles) {
        marks.solidSource = tm.solidTiles;
        marks.solid.clear();
        if (tm.solidTiles.is_array())
            for (const Json& v : tm.solidTiles)
                if (v.is_number_integer()) {
                    const long long t = v.get<long long>();
                    if (t >= 0 && t < (1LL << 28)) marks.solid.insert(int(t));
                }
    }
}

std::uint32_t tilemap_logic_colour(int value, int alpha) {
    // Saturation 0.6 and value 0.95, the hue walked round the wheel so neighbouring values look apart.
    const float hue = std::fmod(static_cast<float>(value) * 0.137f, 1.0f) * 6.0f;
    const float high = 0.95f, low = high * (1.0f - 0.6f);
    const float part = hue - std::floor(hue);
    const float down = high - (high - low) * part, up = low + (high - low) * part;
    float r = high, g = up, b = low;
    switch (static_cast<int>(hue)) {
        case 1: r = down, g = high, b = low; break;
        case 2: r = low, g = high, b = up; break;
        case 3: r = low, g = down, b = high; break;
        case 4: r = up, g = low, b = high; break;
        case 5: r = high, g = low, b = down; break;
        default: break;
    }
    const auto byte = [](float c) { return static_cast<std::uint32_t>(c * 255.0f); };
    return byte(r) | (byte(g) << 8) | (byte(b) << 16) | (static_cast<std::uint32_t>(std::clamp(alpha, 0, 255)) << 24);
}

}  // namespace fa::editor
