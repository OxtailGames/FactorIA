// The palette of the Tilemap tool (docs/editor/EDITOR_TILEMAP.md, "The palette"): the tileset picture of the target Tilemap cut by
// its tileSize, columns, margin and spacing, in the panel of Panels > Tilemap tool. A click picks a tile, a drag picks a block of tiles
// as a stamp; the flips and the turn of the current pick are set next to it; the tiles that animate (Tilemap.tileAnimations), have
// collision shapes (tileShapes) or are solid (solidTiles) wear a marker; the terrains of the map are listed as brushes. For the logic
// layer the palette is the list of the named values of `rules.values` with their colours.
//
// The first half of this file is the pure parts (the cut, the tile under a pixel, the block of a drag): tilemap_tool_tests.cpp tests
// them without a window.
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"
#include "imgui_internal.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {
// A tileset cut into more tiles than this has no palette (tilemap_tileset_cut answers an empty cut).
constexpr int kMaxPaletteTiles = 1 << 24;
// floor(v) as an index in 0..hi, clamped in float first (a tiny tile step makes a quotient no int can hold).
int clamp_index(float v, int hi) {
    if (!(v > 0.0f)) return 0;  // also NaN
    return v >= float(hi) ? hi : int(std::floor(v));
}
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
    const float hue = std::fmod(float(value) * 0.137f, 1.0f);
    ImVec4 c;
    ImGui::ColorConvertHSVtoRGB(hue, 0.6f, 0.95f, c.x, c.y, c.z);
    return IM_COL32(int(c.x * 255), int(c.y * 255), int(c.z * 255), alpha);
}

// ---------------------------------------------------------------------------------------------------------------- panel --
namespace {

ImTextureRef texture_ref(const TextureEntry& t) {
    return ImTextureRef(ImTextureID(ui::texture_from_view(t.view, true)));
}

// The rectangle of tile `index` of the picture as texture coordinates.
bool tile_uv(const Tilemap& tm, const TilesetCut& cut, const TextureEntry& tex, int index, Vec2& uv0, Vec2& uv1) {
    float x = 0, y = 0;
    if (!tilemap_tileset_tile_origin(tm, cut, tex.w, tex.h, index, x, y)) return false;
    uv0 = {x / float(tex.w), y / float(tex.h)};
    uv1 = {(x + tm.tileSize.x) / float(tex.w), (y + tm.tileSize.y) / float(tex.h)};
    return true;
}

}  // namespace

// One tile as the picture of the tileset shows it (turned and mirrored by the flip bits of `value`) in the rectangle p0..p1.
static void add_tile_image(ImDrawList* dl, const TextureEntry& tex, const Tilemap& tm, const TilesetCut& cut, int value,
                           ImVec2 p0, ImVec2 p1, ImU32 tint = IM_COL32_WHITE) {
    Vec2 a, b;
    if (!tile_uv(tm, cut, tex, tile_index(value), a, b)) return;
    Vec2 uv[4];
    tilemap_tile_quad_uv(value, a, b, uv);
    dl->AddImageQuad(texture_ref(tex), p0, ImVec2(p1.x, p0.y), p1, ImVec2(p0.x, p1.y), ImVec2(uv[0].x, uv[0].y),
                     ImVec2(uv[1].x, uv[1].y), ImVec2(uv[2].x, uv[2].y), ImVec2(uv[3].x, uv[3].y), tint);
}

// A mode that paints (the palette picked a tile): stamp, picker, select, eraser, terrain and off become the brush.
void Editor::tilemap_palette_use_brush() {
    TilemapUi& t = tilemap_;
    const TilemapMode m = t.mode;
    if (m == TilemapMode::Brush || m == TilemapMode::Line || m == TilemapMode::Rect || m == TilemapMode::Fill) return;
    tilemap_stroke_end();
    terrain_stroke_end();  // one brush tool at a time
    foliage_stroke_end();
    terrain_.mode = TerrainMode::Off;
    foliage_.mode = FoliageMode::Off;
    t.mode = TilemapMode::Brush;
}

void Editor::draw_tilemap_palette(const Tilemap& tm) {
    TilemapUi& t = tilemap_;
    const TextureEntry* tex = tm.tileset.empty() ? nullptr : texture_for(tm.tileset);
    const TilesetCut cut = tex ? tilemap_tileset_cut(tm, tex->w, tex->h) : TilesetCut{};
    t.paletteHover = -1;
    int index = tile_index(t.tile);
    tilemap_palette_marks_update(t.paletteMarks, tm);

    if (tex && cut.count > 0) {
        const TilemapPaletteMarks& marks = t.paletteMarks;
        ImGui::SetNextItemWidth(140);
        ImGui::SliderFloat("zoom", &t.paletteZoom, 0.25f, 8.0f, "%.2fx");
        t.paletteZoom = std::clamp(t.paletteZoom, 0.25f, 8.0f);
        at_track("tilemap:palette:zoom");
        ImGui::SetItemTooltip(
            "Size of the tileset picture in the palette (pixels on screen per pixel of the picture).");
        ImGui::SameLine();
        ImGui::Checkbox("grid", &t.paletteGrid);
        at_track("tilemap:palette:grid");
        ImGui::SetItemTooltip("Draw the outline of every tile (only when a tile is at least 6 pixels wide on screen).");

        const float z = t.paletteZoom;
        const ImVec2 imgSize(float(tex->w) * z, float(tex->h) * z);
        ImGui::BeginChild("##tilemap_palette", ImVec2(0, 250), ImGuiChildFlags_Borders,
                          ImGuiWindowFlags_HorizontalScrollbar);
        const ImVec2 p0 = ImGui::GetCursorScreenPos();
        ImDrawList* dl = ImGui::GetWindowDrawList();
        dl->AddRectFilled(p0, ImVec2(p0.x + imgSize.x, p0.y + imgSize.y), IM_COL32(36, 36, 42, 255));
        dl->AddImage(texture_ref(*tex), p0, ImVec2(p0.x + imgSize.x, p0.y + imgSize.y));
        ImGui::InvisibleButton("##tileset", imgSize);
        const bool hovered = ImGui::IsItemHovered();
        const bool pressed = ImGui::IsItemActivated();
        const bool active = ImGui::IsItemActive();
        const bool released = ImGui::IsItemDeactivated();
        at_track("tilemap:palette");
        const ImVec2 mouse = ImGui::GetIO().MousePos;
        const int under = hovered || active ? tilemap_tileset_index_at(tm, cut, tex->w, tex->h, (mouse.x - p0.x) / z,
                                                                       (mouse.y - p0.y) / z)
                                            : -1;
        if (hovered) t.paletteHover = under;
        if (pressed) t.paletteDragFrom = t.paletteDragTo = under;
        if (active && under >= 0 && t.paletteDragFrom >= 0) t.paletteDragTo = under;

        // The part of the picture in view: only its tiles get outlines and markers.
        const ImVec2 clipMin = dl->GetClipRectMin(), clipMax = dl->GetClipRectMax();
        const float tw = tm.tileSize.x * z, th = tm.tileSize.y * z;
        const float stepX = (tm.tileSize.x + float(std::max(0, tm.spacing))) * z,
                    stepY = (tm.tileSize.y + float(std::max(0, tm.spacing))) * z;
        const float m0 = float(std::max(0, tm.margin)) * z;
        const int c0 = clamp_index((clipMin.x - p0.x - m0) / stepX, cut.columns - 1);
        const int c1 = clamp_index((clipMax.x - p0.x - m0) / stepX, cut.columns - 1);
        const int r0 = clamp_index((clipMin.y - p0.y - m0) / stepY, cut.rows - 1);
        const int r1 = clamp_index((clipMax.y - p0.y - m0) / stepY, cut.rows - 1);
        const long long visible = (long long)(c1 - c0 + 1) * (long long)(r1 - r0 + 1);
        const bool detail = visible <= 4000;  // a picture of one-pixel tiles at 0.25x draws no outlines, never 60,000
        auto tile_rect = [&](int c, int r, ImVec2& a, ImVec2& b) {
            a = ImVec2(p0.x + m0 + float(c) * stepX, p0.y + m0 + float(r) * stepY);
            b = ImVec2(a.x + tw, a.y + th);
        };
        if (detail) {
            for (int r = r0; r <= r1; ++r)
                for (int c = c0; c <= c1; ++c) {
                    const int idx = r * cut.columns + c;
                    float ox = 0, oy = 0;
                    if (!tilemap_tileset_tile_origin(tm, cut, tex->w, tex->h, idx, ox, oy)) continue;
                    ImVec2 a, b;
                    tile_rect(c, r, a, b);
                    if (t.paletteGrid && tw >= 6.0f) dl->AddRect(a, b, IM_COL32(255, 255, 255, 38));
                    const float k = std::clamp(std::min(tw, th) * 0.28f, 3.0f, 8.0f);
                    if (marks.animationOf.count(idx)) {
                        dl->AddTriangleFilled(ImVec2(b.x - k - 1, a.y + 1), ImVec2(b.x - 1, a.y + 1),
                                              ImVec2(b.x - 1, a.y + 1 + k), IM_COL32(120, 230, 120, 255));
                    }
                    if (marks.shapes.count(idx))
                        dl->AddRectFilled(ImVec2(a.x + 1, b.y - k - 1), ImVec2(a.x + 1 + k, b.y - 1),
                                          IM_COL32(90, 200, 255, 255));
                    if (marks.solid.count(idx))
                        dl->AddRectFilled(ImVec2(b.x - k - 1, b.y - k - 1), ImVec2(b.x - 1, b.y - 1),
                                          IM_COL32(255, 110, 100, 255));
                    if (at_recording()) {
                        ImVec2 mid((a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f);
                        at_track_at("tilemap:palette:" + std::to_string(idx), Vec2{mid.x, mid.y});
                    }
                }
            // The animated tiles show the frame the clock says (the palette plays them).
            const double ms = ImGui::GetTime() * 1000.0;
            if (!marks.animations.empty()) preview_in(1.0 / 30.0);
            for (const TileAnimation& an : marks.animations) {
                if (an.tile < 0 || an.tile >= cut.count) continue;
                const int c = an.tile % cut.columns, r = an.tile / cut.columns;
                if (c < c0 || c > c1 || r < r0 || r > r1) continue;
                ImVec2 a, b;
                tile_rect(c, r, a, b);
                add_tile_image(dl, *tex, tm, cut, tilemap_animation_frame(an, ms), a, b);
            }
        }
        // The current tile, the drag and the hover.
        auto outline = [&](int idx, ImU32 col, float thick) {
            if (idx < 0 || idx >= cut.count) return;
            ImVec2 a, b;
            tile_rect(idx % cut.columns, idx / cut.columns, a, b);
            dl->AddRect(a, b, col, 0.0f, 0, thick);
        };
        if (t.paletteDragFrom >= 0 && active) {
            const TileBlock drag = tilemap_palette_block(cut, t.paletteDragFrom, t.paletteDragTo, 0);
            if (drag.w > 0) {
                ImVec2 a, b, a2, b2;
                const int lo = std::min(t.paletteDragFrom % cut.columns, t.paletteDragTo % cut.columns);
                const int top = std::min(t.paletteDragFrom / cut.columns, t.paletteDragTo / cut.columns);
                tile_rect(lo, top, a, b);
                tile_rect(lo + drag.w - 1, top + drag.h - 1, a2, b2);
                dl->AddRectFilled(a, b2, IM_COL32(255, 220, 90, 40));
                dl->AddRect(a, b2, IM_COL32(255, 220, 90, 255), 0.0f, 0, 2.0f);
            }
        } else {
            outline(index, IM_COL32(255, 220, 90, 255), 2.0f);
            if (hovered) outline(under, IM_COL32(255, 255, 255, 200), 1.0f);
        }

        // A click picks the tile (keeping the flips of the current pick), a drag picks a block as a stamp.
        if (released && t.paletteDragFrom >= 0) {
            const int from = t.paletteDragFrom, to = t.paletteDragTo;
            t.paletteDragFrom = t.paletteDragTo = -1;
            if (to >= 0 && to != from) {
                TileBlock block = tilemap_palette_block(cut, from, to, tile_flags(t.tile));
                if (block.w > 0) {
                    tilemap_stroke_end();
                    t.stamp = std::move(block);
                    t.stampIsLogic = false;
                    t.stampTurns = 0;
                    t.stampFlipX = t.stampFlipY = false;
                    t.mode = TilemapMode::Stamp;
                    terrain_stroke_end();
                    foliage_stroke_end();
                    terrain_.mode = TerrainMode::Off;
                    foliage_.mode = FoliageMode::Off;
                    ++t.palettePicks;
                    t.notice = std::format(
                        "Picked a block of {} x {} tiles: click in the viewport to stamp it (R turns, X and Y mirror).",
                        t.stamp.w, t.stamp.h);
                }
            } else if (from >= 0) {
                t.tile = from | tile_flags(t.tile);
                index = from;
                tilemap_palette_use_brush();
                ++t.palettePicks;
                t.notice = std::format("Picked tile {}.", from);
            }
        }
        if (!active && !released) t.paletteDragFrom = t.paletteDragTo = -1;

        // What the tile under the mouse is.
        if (hovered && under >= 0) {
            ImGui::BeginTooltip();
            ImGui::Text("tile %d (column %d, row %d)", under, under % cut.columns, under / cut.columns);
            const auto an = std::find_if(marks.animations.begin(), marks.animations.end(),
                                         [&](const TileAnimation& a) { return a.tile == under; });
            if (an != marks.animations.end()) {
                ImGui::Text("animated: %d frame%s, %g ms", int(an->frames.size()), an->frames.size() == 1 ? "" : "s",
                            an->totalMs);
                int shown = 0;
                for (const TileAnimationFrame& f : an->frames) {
                    if (++shown > 16) break;
                    if (shown > 1) ImGui::SameLine();
                    const ImVec2 q = ImGui::GetCursorScreenPos();
                    ImGui::Dummy(ImVec2(32, 32));
                    add_tile_image(ImGui::GetWindowDrawList(), *tex, tm, cut, f.tile, q, ImVec2(q.x + 32, q.y + 32));
                    ImGui::GetWindowDrawList()->AddRect(q, ImVec2(q.x + 32, q.y + 32), IM_COL32(120, 230, 120, 200));
                }
            }
            if (marks.shapes.count(under))
                ImGui::TextColored(ImVec4(0.35f, 0.78f, 1.0f, 1), "has collision shapes (Tilemap.tileShapes)");
            if (marks.solid.count(under))
                ImGui::TextColored(ImVec4(1.0f, 0.43f, 0.4f, 1), "solid: the whole cell collides (Tilemap.solidTiles)");
            ImGui::EndTooltip();
        }
        ImGui::EndChild();
        ImGui::TextDisabled(
            "%d tiles, %d x %d. Click picks, drag picks a block. Green corner: animated, blue: shapes, red: solid.",
            cut.count, cut.columns, cut.rows);
        if (t.paletteHover >= 0) {
            ImGui::Text("under the mouse: tile %d", t.paletteHover);
            at_track("tilemap:palette:hover");
        }
    } else if (!tm.tileset.empty()) {
        ImGui::TextDisabled("The tileset image '%s' cannot be read (or tileSize is zero).", tm.tileset.c_str());
    } else {
        ImGui::TextDisabled("This Tilemap has no tileset image yet (Tilemap.tileset).");
    }
    if (!tex || cut.count <= 0) {  // no picture to click on: the index by hand
        int number = index;
        ImGui::SetNextItemWidth(120);
        if (ImGui::InputInt("tile index", &number)) {
            number = std::max(number, 0);
            t.tile = number | tile_flags(t.tile);
            index = number;
        }
        at_track_number("tilemap:tile");
        ImGui::SetItemTooltip(
            "Index of the tile in the tileset (0 = the first, row by row). With a readable tileset image the palette "
            "above picks it.");
    }

    // ---- the flips and the turn of the current pick, and the pick as it will be drawn
    bool fx = (t.tile & kTileFlipX) != 0, fy = (t.tile & kTileFlipY) != 0, tr = (t.tile & kTileTranspose) != 0;
    auto flag = [&](const char* label, bool& v, int bit, const char* id) {
        if (ImGui::Checkbox(label, &v)) t.tile = v ? (t.tile | bit) : (t.tile & ~bit);
        at_track(id);
    };
    flag("flip X", fx, kTileFlipX, "tilemap:flipx");
    ImGui::SameLine();
    flag("flip Y", fy, kTileFlipY, "tilemap:flipy");
    ImGui::SameLine();
    flag("transpose", tr, kTileTranspose, "tilemap:transpose");
    ImGui::SetItemTooltip("R, X and Y with the mouse over the viewport turn and mirror the current tile.");
    if (ImGui::Button("Turn (R)")) t.tile = tilemap_tile_turned(t.tile);
    at_track("tilemap:turn");
    ImGui::SetItemTooltip("Turn the current tile a quarter turn clockwise (its flip and transpose bits change).");
    if (tex && cut.count > 0) {
        ImGui::SameLine();
        const float side = 56.0f;
        const ImVec2 q = ImGui::GetCursorScreenPos();
        ImGui::Dummy(ImVec2(side, side));
        ImDrawList* dl = ImGui::GetWindowDrawList();
        dl->AddRectFilled(q, ImVec2(q.x + side, q.y + side), IM_COL32(40, 40, 46, 255));
        add_tile_image(dl, *tex, tm, cut, t.tile, q, ImVec2(q.x + side, q.y + side));
        dl->AddRect(q, ImVec2(q.x + side, q.y + side), IM_COL32(120, 120, 130, 255));
        at_track("tilemap:preview");
        ImGui::SetItemTooltip("The current tile as it will be drawn.");
    }

    // ---- the terrains of the map, as brushes
    if (const std::vector<Terrain>& terrains = t.paletteMarks.terrains; !terrains.empty()) {
        ImGui::SeparatorText("Terrains");
        for (std::size_t i = 0; i < terrains.size(); ++i) {
            const Terrain& tr2 = terrains[i];
            ImGui::PushID(int(i));
            const bool on = t.mode == TilemapMode::Terrain && t.terrain == int(i);
            const ImVec2 q = ImGui::GetCursorScreenPos();
            if (ImGui::Selectable("##terrain", on, 0, ImVec2(0, 24))) {
                tilemap_stroke_end();
                terrain_stroke_end();
                foliage_stroke_end();
                terrain_.mode = TerrainMode::Off;
                foliage_.mode = FoliageMode::Off;
                t.terrain = int(i);
                t.mode = TilemapMode::Terrain;
            }
            at_track("tilemap:terrain:" + std::to_string(i));
            ImGui::SetItemTooltip(
                "Paint with this terrain: the tiles around the brush are re-tiled so edges and corners line up.");
            ImDrawList* dl = ImGui::GetWindowDrawList();
            if (tex && cut.count > 0 && !tr2.slots.empty() && !tr2.slots[0].empty())
                add_tile_image(dl, *tex, tm, cut, tr2.slots[0][0], ImVec2(q.x + 2, q.y + 2),
                               ImVec2(q.x + 22, q.y + 22));
            dl->AddText(ImVec2(q.x + 28, q.y + 4), ImGui::GetColorU32(ImGuiCol_Text), tr2.name.c_str());
            ImGui::PopID();
        }
    }
}

// The logic layer: the named values of rules.values, each with its colour, then the number by hand.
void Editor::draw_tilemap_logic_palette(const Tilemap& tm) {
    TilemapUi& t = tilemap_;
    const std::vector<std::pair<int, std::string>> names = tilemap_logic_names(tm.rules);
    ImGui::BeginChild("##tilemap_logic_palette", ImVec2(0, 150), ImGuiChildFlags_Borders);
    auto row = [&](int value, const std::string& label) {
        ImGui::PushID(value);
        const ImVec2 q = ImGui::GetCursorScreenPos();
        if (ImGui::Selectable("##value", t.logicValue == value, 0, ImVec2(0, 20))) t.logicValue = value;
        at_track("tilemap:logic:" + std::to_string(value));
        ImDrawList* dl = ImGui::GetWindowDrawList();
        const ImVec2 a(q.x + 2, q.y + 2), b(q.x + 18, q.y + 18);
        if (value == 0) {
            dl->AddRect(a, b, IM_COL32(160, 160, 170, 255));
            dl->AddLine(a, b, IM_COL32(160, 160, 170, 255));
        } else {
            dl->AddRectFilled(a, b, tilemap_logic_colour(value, 255));
        }
        dl->AddText(ImVec2(q.x + 26, q.y + 3), ImGui::GetColorU32(ImGuiCol_Text), label.c_str());
        ImGui::PopID();
    };
    row(0, "0 (empty)");
    ImGuiListClipper clip;
    clip.Begin(int(names.size()), 20.0f + ImGui::GetStyle().ItemSpacing.y);
    while (clip.Step())
        for (int i = clip.DisplayStart; i < clip.DisplayEnd; ++i)
            row(names[std::size_t(i)].first,
                std::format("{} {}", names[std::size_t(i)].first, names[std::size_t(i)].second));
    if (names.empty()) ImGui::TextDisabled("No names: add them to Tilemap.rules.values, or type a number below.");
    ImGui::EndChild();
    ImGui::TextDisabled("The names come from Tilemap.rules.values. 0 is empty.");
    ImGui::SetNextItemWidth(120);
    ImGui::InputInt("number", &t.logicValue);
    t.logicValue = std::clamp(t.logicValue, 0, 65535);
    at_track_number("tilemap:logicnumber");
}

}  // namespace fa::editor
