// The Tilemap tool (View > Tilemap tool): paint the tiles (or the logic values) of the selected Tilemap with the mouse, one layer at a
// time (docs/editor/EDITOR_TILEMAP.md). It works on the layer that is selected: a Tilemap entity is one layer of a map, and the
// layer list of the panel switches the selection among its siblings.
//
// A stroke is ONE undo step: the mouse only collects cells (and draws them as ghost tiles); on the release the stroke becomes ONE
// command (tilemap.set_tiles, tilemap.fill, tilemap.stamp or tilemap.paint_terrain) sent through Editor::edit_command, whose
// inverse builder (undo_inverse.cpp) turns it into one tilemap.set_tiles of the old values. Esc during a stroke drops it: nothing
// was sent. After every tilemap command in edit mode Editor::after_command runs the rule layers once (Engine::update_tile_rules),
// so the output layers of a logic stroke are dressed in the same frame, and again after its Undo and Redo.
//
// The first half of this file is the pure parts (cells, picking, stamp, the command of a stroke): tilemap_tool_tests.cpp tests them
// without a window.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>

#include "brush_view.h"
#include "editor_internal.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"
#include "imgui_internal.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

// Cell coordinates stay within +-2^20: a mouse far outside the map still gives a cell, never an overflow.
constexpr int kCoordLimit = 1 << 20;

int clamp_coord(long long v) { return int(std::clamp<long long>(v, -kCoordLimit, kCoordLimit)); }

std::uint64_t cell_key(int col, int row) { return (std::uint64_t(std::uint32_t(row)) << 32) | std::uint32_t(col); }

bool inside(int col, int row, int w, int h) { return w <= 0 || h <= 0 || (col >= 0 && row >= 0 && col < w && row < h); }

}  // namespace

// ------------------------------------------------------------------------------------------------------------- pure parts --
std::vector<CellPos> tilemap_brush_cells(int col, int row, int size, bool round, int width, int height) {
    std::vector<CellPos> out;
    const int n = std::clamp(size, 1, kTilemapMaxBrush);
    const int c0 = col - (n - 1) / 2, r0 = row - (n - 1) / 2;
    const double mid = (n - 1) / 2.0, radius = n / 2.0 - 0.25;
    out.reserve(std::size_t(n) * std::size_t(n));
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            if (round && n >= 3) {
                const double dx = i - mid, dy = j - mid;
                if (dx * dx + dy * dy > radius * radius) continue;
            }
            if (inside(c0 + i, r0 + j, width, height)) out.push_back({c0 + i, r0 + j});
        }
    return out;
}

namespace {
// The Bresenham line from a to b, keeping the cells inside the window [col0, col1] x [row0, row1]. The walk covers the whole line
// (integer steps only, up to about two million for coordinates at the limit); the result is at most as long as the window's longer side.
std::vector<CellPos> line_cells_in(CellPos a, CellPos b, long long col0, long long row0, long long col1,
                                   long long row1) {
    std::vector<CellPos> out;
    long long x0 = clamp_coord(a.col), y0 = clamp_coord(a.row);
    const long long x1 = clamp_coord(b.col), y1 = clamp_coord(b.row);
    const long long dx = std::llabs(x1 - x0), dy = -std::llabs(y1 - y0);
    const long long sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    long long err = dx + dy;
    for (;;) {
        if (x0 >= col0 && x0 <= col1 && y0 >= row0 && y0 <= row1) out.push_back({int(x0), int(y0)});
        if (x0 == x1 && y0 == y1) break;
        const long long e2 = 2 * err;
        if (e2 >= dy) {
            err += dy;
            x0 += sx;
        }
        if (e2 <= dx) {
            err += dx;
            y0 += sy;
        }
    }
    return out;
}
}  // namespace

std::vector<CellPos> tilemap_line_cells(CellPos a, CellPos b, int width, int height) {
    std::vector<CellPos> out;
    long long x0 = clamp_coord(a.col), y0 = clamp_coord(a.row);
    const long long x1 = clamp_coord(b.col), y1 = clamp_coord(b.row);
    const long long dx = std::llabs(x1 - x0), dy = -std::llabs(y1 - y0);
    const long long sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    long long err = dx + dy;
    for (;;) {
        if (inside(int(x0), int(y0), width, height)) out.push_back({int(x0), int(y0)});
        if (x0 == x1 && y0 == y1) break;
        const long long e2 = 2 * err;
        if (e2 >= dy) {
            err += dy;
            x0 += sx;
        }
        if (e2 <= dx) {
            err += dx;
            y0 += sy;
        }
    }
    return out;
}

bool tilemap_rect_clip(CellPos a, CellPos b, int width, int height, int& col, int& row, int& w, int& h) {
    int c0 = clamp_coord(std::min(a.col, b.col)), c1 = clamp_coord(std::max(a.col, b.col));
    int r0 = clamp_coord(std::min(a.row, b.row)), r1 = clamp_coord(std::max(a.row, b.row));
    if (width > 0 && height > 0) {
        c0 = std::max(c0, 0);
        r0 = std::max(r0, 0);
        c1 = std::min(c1, width - 1);
        r1 = std::min(r1, height - 1);
    }
    if (c0 > c1 || r0 > r1) return false;
    col = c0;
    row = r0;
    w = c1 - c0 + 1;
    h = r1 - r0 + 1;
    return true;
}

std::vector<CellPos> tilemap_rect_cells(CellPos a, CellPos b, bool filled, int width, int height) {
    std::vector<CellPos> out;
    const int ca = clamp_coord(std::min(a.col, b.col)), cb = clamp_coord(std::max(a.col, b.col));
    const int ra = clamp_coord(std::min(a.row, b.row)), rb = clamp_coord(std::max(a.row, b.row));
    int col = 0, row = 0, w = 0, h = 0;
    if (!tilemap_rect_clip(a, b, width, height, col, row, w, h)) return out;
    if (width <= 0 || height <= 0) {  // not clipped: the caller promises a small rectangle
        if (std::size_t(w) * std::size_t(h) > kTilemapMaxStrokeCells) return out;
    }
    out.reserve(filled ? std::size_t(w) * std::size_t(h) : std::size_t(2 * (w + h)));
    for (int r = row; r < row + h; ++r) {
        const bool edgeRow = r == ra || r == rb;
        if (filled || edgeRow) {
            for (int c = col; c < col + w; ++c) out.push_back({c, r});
        } else {
            if (ca >= col && ca < col + w) out.push_back({ca, r});
            if (cb != ca && cb >= col && cb < col + w) out.push_back({cb, r});
        }
    }
    return out;
}

std::vector<CellPos> tilemap_flood_cells(int width, int height, const std::function<int(int, int)>& at, CellPos start,
                                         bool diagonal, std::size_t maxCells, bool& truncated) {
    truncated = false;
    std::vector<CellPos> out;
    if (width <= 0 || height <= 0 || start.col < 0 || start.row < 0 || start.col >= width || start.row >= height)
        return out;
    const std::uint64_t total = std::uint64_t(width) * std::uint64_t(height);
    if (total > 64'000'000) {  // check before allocating the visited map
        truncated = true;
        return out;
    }
    std::vector<char> seen(std::size_t(total), 0);
    const int target = at(start.col, start.row);
    std::vector<CellPos> stack{start};
    seen[std::size_t(start.row) * std::size_t(width) + std::size_t(start.col)] = 1;
    while (!stack.empty()) {
        const CellPos c = stack.back();
        stack.pop_back();
        if (out.size() >= maxCells) {
            truncated = true;
            break;
        }
        out.push_back(c);
        for (int dr = -1; dr <= 1; ++dr)
            for (int dc = -1; dc <= 1; ++dc) {
                if ((dc == 0 && dr == 0) || (!diagonal && dc != 0 && dr != 0)) continue;
                const int nc = c.col + dc, nr = c.row + dr;
                if (nc < 0 || nr < 0 || nc >= width || nr >= height) continue;
                char& s = seen[std::size_t(nr) * std::size_t(width) + std::size_t(nc)];
                if (s || at(nc, nr) != target) continue;
                s = 1;
                stack.push_back({nc, nr});
            }
    }
    return out;
}

TileBlock tilemap_stamp_preview(const TileBlock& block, int turns, bool flipX, bool flipY, bool logic) {
    const int rotate = ((turns % 4) + 4) % 4 * 90;
    return transform_tile_block(block, logic ? TileLayer::Logic : TileLayer::Tiles, flipX, flipY, rotate);
}

CellPos tilemap_stamp_origin(CellPos at, int w, int h) { return {at.col - w / 2, at.row - h / 2}; }

int tilemap_tile_turned(int value) { return transform_tile_value(value, false, false, 90); }
int tilemap_tile_flipped_x(int value) { return transform_tile_value(value, true, false, 0); }
int tilemap_tile_flipped_y(int value) { return transform_tile_value(value, false, true, 0); }

bool tilemap_cell_at_world(const Tilemap& tm, const Mat4& worldMatrix, Vec2 world, float z, int& col, int& row) {
    if (!(tm.tileSize.x > 0.0f) || !(tm.tileSize.y > 0.0f)) return false;
    const Mat4 inv = worldMatrix.inverse();
    const Vec3 local = inv.transform_point(Vec3{world.x, world.y, z});
    if (!std::isfinite(local.x) || !std::isfinite(local.y)) return false;
    return tilemap_cell_at_local(tm, Vec2{local.x, local.y}, col, row);
}

void tilemap_cell_corners(const Tilemap& tm, int col, int row, Vec2 out[4]) {
    const Vec2 c = tilemap_cell_center(tm, col, row);
    const float hw = tm.tileSize.x * 0.5f;
    if (tilemap_isometric(tm)) {
        const float hh = tilemap_ground_height(tm) * 0.5f;
        out[0] = {c.x, c.y + hh};
        out[1] = {c.x + hw, c.y};
        out[2] = {c.x, c.y - hh};
        out[3] = {c.x - hw, c.y};
        return;
    }
    const float hh = tm.tileSize.y * 0.5f;
    out[0] = {c.x - hw, c.y + hh};
    out[1] = {c.x + hw, c.y + hh};
    out[2] = {c.x + hw, c.y - hh};
    out[3] = {c.x - hw, c.y - hh};
}

std::optional<int> tilemap_pick_value(const Tilemap& tm, bool logic, CellPos c) {
    const TilemapSize size = tilemap_size(tm);
    if (c.col < 0 || c.row < 0 || c.col >= size.width || c.row >= size.height) return std::nullopt;
    return logic ? tilemap_logic_at(tm, size, c.col, c.row) : tilemap_tile_at(tm, size, c.col, c.row);
}

void tilemap_tile_quad_uv(int value, Vec2 uvMin, Vec2 uvMax, Vec2 out[4]) {
    // Corners of the SOURCE tile: top-left, top-right, bottom-right, bottom-left. The screen quad shows the source at (x, y);
    // transposed it shows the source at (y, x), so its top-right shows the source's bottom-left and the other way round.
    out[0] = {uvMin.x, uvMin.y};
    out[1] = {uvMax.x, uvMin.y};
    out[2] = {uvMax.x, uvMax.y};
    out[3] = {uvMin.x, uvMax.y};
    if (value >= 0 && (value & kTileTranspose)) std::swap(out[1], out[3]);
    if (value >= 0 && (value & kTileFlipX)) {
        std::swap(out[0], out[1]);
        std::swap(out[3], out[2]);
    }
    if (value >= 0 && (value & kTileFlipY)) {
        std::swap(out[0], out[3]);
        std::swap(out[1], out[2]);
    }
}

std::vector<Entity> tilemap_layer_entities(const World& w, Entity selected) {
    std::vector<Entity> out;
    if (selected.is_null() || !w.alive(selected) || !w.has<Tilemap>(selected)) return out;
    const Entity parent = w.parent(selected);
    const Entity group = parent.is_null() ? selected : parent;
    if (w.has<Tilemap>(group)) out.push_back(group);
    for (Entity c : w.children(group))
        if (w.has<Tilemap>(c) && c != group) out.push_back(c);
    std::stable_sort(out.begin(), out.end(),
                     [&](Entity a, Entity b) { return w.get<Tilemap>(a)->layer < w.get<Tilemap>(b)->layer; });
    return out;
}

std::vector<std::pair<int, std::string>> tilemap_logic_names(const Json& rules) {
    std::vector<std::pair<int, std::string>> out;
    if (!rules.is_object() || !rules.contains("values") || !rules["values"].is_object()) return out;
    for (auto it = rules["values"].begin(); it != rules["values"].end(); ++it) {
        if (!it.value().is_number_integer()) continue;
        const long long v = it.value().get<long long>();
        if (v >= 1 && v <= 65535) out.emplace_back(int(v), it.key());
    }
    std::sort(out.begin(), out.end());
    return out;
}

std::string tilemap_logic_name(const Json& rules, int value) {
    for (const auto& [v, name] : tilemap_logic_names(rules))
        if (v == value) return name;
    return {};
}

std::size_t tilemap_stroke_extend(TilemapStroke& s, CellPos from, CellPos to) {
    std::size_t added = 0;
    // A brush only paints inside the map, so only the part of the line within the brush's reach of it matters: a mouse that jumps
    // far outside the map collects (and allocates) nothing for the part of the line that is out there.
    const bool bounded = s.mapWidth > 0 && s.mapHeight > 0;
    const long long reach = kTilemapMaxBrush;
    const std::vector<CellPos> line =
        bounded ? line_cells_in(from, to, -reach, -reach, s.mapWidth + reach - 1, s.mapHeight + reach - 1)
                : tilemap_line_cells(from, to, 0, 0);
    for (const CellPos& step : line) {
        for (const CellPos& c : tilemap_brush_cells(step.col, step.row, s.size, s.round, s.mapWidth, s.mapHeight)) {
            if (s.cells.size() >= kTilemapMaxStrokeCells) return added;
            if (s.seen.insert(cell_key(c.col, c.row)).second) {
                s.cells.push_back(c);
                ++added;
            }
        }
    }
    return added;
}

std::unordered_set<std::uint64_t> tilemap_hidden_bits(const World& w, std::unordered_set<std::string>& hidden,
                                                      bool editing) {
    std::unordered_set<std::uint64_t> bits;
    if (!editing) return bits;
    for (auto it = hidden.begin(); it != hidden.end();) {
        const Entity e = w.find_by_id(*it);
        if (e.is_null() || !w.has<Tilemap>(e)) {
            it = hidden.erase(it);
            continue;
        }
        bits.insert(e.bits());
        ++it;
    }
    return bits;
}

TilemapHideScope::TilemapHideScope(Renderer* renderer, std::unordered_set<std::uint64_t> bits) {
    if (!renderer || !renderer->initialized() || bits.empty()) return;
    renderer_ = renderer;
    renderer->set_editor_hidden(std::move(bits));
}

TilemapHideScope::~TilemapHideScope() {
    if (renderer_) renderer_->set_editor_hidden({});
}

std::string tilemap_rules_warning(const Json& r) {
    if (!r.is_object() || !r.contains("errors") || !r["errors"].is_number() || !r.contains("warnings") ||
        !r["warnings"].is_number())
        return "Rules: the check could not run.";
    const int errors = r["errors"].get<int>(), warnings = r["warnings"].get<int>();
    if (errors <= 0 && warnings <= 0) return std::string();
    std::string line = "Rules:";
    if (errors > 0) line += std::format(" {} error{}", errors, errors == 1 ? "" : "s");
    if (warnings > 0) line += std::format("{} {} warning{}", errors > 0 ? "," : "", warnings, warnings == 1 ? "" : "s");
    line += ".";
    if (r.contains("issues") && r["issues"].is_array() && !r["issues"].empty() && r["issues"][0].is_object()) {
        const Json& first = r["issues"][0];
        const std::string pointer =
            first.contains("pointer") && first["pointer"].is_string() ? first["pointer"].get<std::string>() : "";
        const std::string message =
            first.contains("message") && first["message"].is_string() ? first["message"].get<std::string>() : "";
        if (!message.empty()) line += " " + (pointer.empty() ? message : pointer + ": " + message);
    }
    return line;
}

bool tilemap_command_runs_rules(const std::string& command, const Json& args) {
    if (command.rfind("tilemap.", 0) == 0) return true;
    // A Tilemap component set whole or in part (its rules, logic or tiles from the Inspector, the Console or the AI), and the
    // commands that put maps in the scene: the rules must see them in the same frame too.
    if (command == "scene.set_component")
        return args.is_object() && args.contains("component") && args["component"].is_string() &&
               args["component"].get<std::string>() == "Tilemap";
    if (command == "scene.import_map") return true;
    if (command == "scene.import_ascii" || command == "scene.place_ascii")
        return !(args.is_object() && args.contains("path"));  // a file mode run leaves the world as it is
    return false;
}

std::optional<TilemapCall> tilemap_stroke_call(const TilemapStroke& s) {
    TilemapCall call;
    call.args = Json::object({{"id", s.entity}});
    if (s.logic) call.args["layer"] = "logic";
    const int eraseValue = s.logic ? 0 : -1;
    auto set_tiles = [&](const std::vector<CellPos>& cells, int value) -> std::optional<TilemapCall> {
        if (cells.empty()) return std::nullopt;
        Json list = Json::array();
        for (const CellPos& c : cells) list.push_back(Json::object({{"col", c.col}, {"row", c.row}, {"tile", value}}));
        call.command = "tilemap.set_tiles";
        call.args["cells"] = std::move(list);
        return call;
    };
    switch (s.mode) {
        case TilemapMode::Brush: return set_tiles(s.cells, s.invert ? eraseValue : s.value);
        case TilemapMode::Eraser: return set_tiles(s.cells, s.invert ? s.value : eraseValue);
        case TilemapMode::Line: return set_tiles(tilemap_line_cells(s.start, s.end, s.mapWidth, s.mapHeight), s.value);
        case TilemapMode::Rect: {
            if (!s.filled)
                return set_tiles(tilemap_rect_cells(s.start, s.end, false, s.mapWidth, s.mapHeight), s.value);
            int col = 0, row = 0, w = 0, h = 0;
            if (!tilemap_rect_clip(s.start, s.end, s.mapWidth, s.mapHeight, col, row, w, h)) return std::nullopt;
            call.command = "tilemap.fill";
            call.args["value"] = s.value;
            call.args["rect"] = Json::object({{"col", col}, {"row", row}, {"w", w}, {"h", h}});
            return call;
        }
        case TilemapMode::Fill: {
            if (s.start.col < 0 || s.start.row < 0 || s.start.col >= s.mapWidth || s.start.row >= s.mapHeight)
                return std::nullopt;
            call.command = "tilemap.fill";
            call.args["value"] = s.invert ? eraseValue : s.value;
            Json flood = Json::object({{"col", s.start.col}, {"row", s.start.row}});
            if (s.diagonal) flood["diagonal"] = true;
            call.args["flood"] = std::move(flood);
            return call;
        }
        case TilemapMode::Stamp: {
            if (s.stamp.w <= 0 || s.stamp.h <= 0 ||
                s.stamp.tiles.size() != std::size_t(s.stamp.w) * std::size_t(s.stamp.h))
                return std::nullopt;
            const bool swap = s.rotate == 90 || s.rotate == 270;
            const CellPos origin =
                tilemap_stamp_origin(s.end, swap ? s.stamp.h : s.stamp.w, swap ? s.stamp.w : s.stamp.h);
            Json tiles = Json::array();
            for (int v : s.stamp.tiles) tiles.push_back(v);
            call.command = "tilemap.stamp";
            call.args["col"] = origin.col;
            call.args["row"] = origin.row;
            call.args["block"] = Json::object({{"w", s.stamp.w}, {"h", s.stamp.h}, {"tiles", std::move(tiles)}});
            if (s.flipX) call.args["flipX"] = true;
            if (s.flipY) call.args["flipY"] = true;
            if (s.rotate != 0) call.args["rotate"] = s.rotate;
            return call;
        }
        case TilemapMode::Terrain: {
            if (s.cells.empty() || s.terrain.empty() || s.logic) return std::nullopt;
            Json list = Json::array();
            for (const CellPos& c : s.cells) list.push_back(Json::array({c.col, c.row}));
            call.command = "tilemap.paint_terrain";
            call.args["terrain"] = s.terrain;
            call.args["cells"] = std::move(list);
            if (s.invert) call.args["erase"] = true;
            return call;
        }
        case TilemapMode::Off:
        case TilemapMode::Picker:
        case TilemapMode::Select: break;
    }
    return std::nullopt;
}

// ------------------------------------------------------------------------------------------------------------------ strokes --
namespace {

bool brush_like(TilemapMode m) {
    return m == TilemapMode::Brush || m == TilemapMode::Eraser || m == TilemapMode::Terrain;
}

const char* mode_name(TilemapMode m) {
    switch (m) {
        case TilemapMode::Brush: return "brush";
        case TilemapMode::Line: return "line";
        case TilemapMode::Rect: return "rectangle";
        case TilemapMode::Fill: return "flood fill";
        case TilemapMode::Eraser: return "eraser";
        case TilemapMode::Picker: return "picker";
        case TilemapMode::Stamp: return "stamp";
        case TilemapMode::Select: return "select";
        case TilemapMode::Terrain: return "terrain brush";
        case TilemapMode::Off: break;
    }
    return "tool";
}

std::string layer_label(const World& w, Entity e) {
    const Tilemap* tm = w.get<Tilemap>(e);
    return std::format("{} (layer {})", w.info(e).name, tm ? tm->layer : 0);
}

}  // namespace

bool Editor::tilemap_tool_active() {
    if (!showTilemapTool_ || tilemap_.mode == TilemapMode::Off || !engine_ || play_ != PlayState::Edit) return false;
    if (!primary_is_ortho()) return false;  // the tool picks cells on the 2D plane
    const Entity e = selected();
    return !e.is_null() && world().alive(e) && world().has<Tilemap>(e);
}

bool Editor::tilemap_stroke_active() const { return tilemap_.stroke.active; }

void Editor::tilemap_stroke_begin(Entity e, CellPos at) {
    TilemapUi& t = tilemap_;
    const ImGuiIO& io = ImGui::GetIO();
    const Tilemap* tm = world().get<Tilemap>(e);
    TilemapStroke s;
    s.active = true;
    s.entity = world().id_of(e);
    s.mode = t.mode;
    s.logic = t.editLogic;
    s.invert = io.KeyCtrl;  // Dear ImGui swaps Cmd and Ctrl on a Mac
    s.value = t.editLogic ? t.logicValue : t.tile;
    s.size = t.brushSize;
    s.round = t.roundBrush;
    s.filled = t.rectFilled;
    s.diagonal = t.fillDiagonal;
    s.start = s.end = at;
    s.stamp = t.stamp;
    s.rotate = ((t.stampTurns % 4) + 4) % 4 * 90;
    s.flipX = t.stampFlipX;
    s.flipY = t.stampFlipY;
    if (tm) {
        const TilemapSize size = tilemap_size(*tm);
        s.mapWidth = size.width;
        s.mapHeight = size.height;
        if (auto parsed = parse_terrains(tm->terrains); parsed.ok() && !parsed->empty())
            s.terrain = (*parsed)[std::size_t(std::clamp(t.terrain, 0, int(parsed->size()) - 1))].name;
    }
    t.error.clear();
    t.notice.clear();
    if (brush_like(s.mode)) tilemap_stroke_extend(s, at, at);
    if (s.mode == TilemapMode::Fill && tm) {
        // The region the press found: the ghost tiles of the fill. A region over the preview cap is not drawn (the command still fills it).
        const TilemapSize size = tilemap_size(*tm);
        const bool logic = s.logic;
        bool truncated = false;
        s.flood = tilemap_flood_cells(
            size.width, size.height,
            [&](int c, int r) { return logic ? tilemap_logic_at(*tm, size, c, r) : tilemap_tile_at(*tm, size, c, r); },
            at, s.diagonal, kTilemapMaxPreviewCells, truncated);
        if (truncated) s.flood.clear();
    }
    t.stroke = std::move(s);
}

// The mouse went up (or the stroke must stop): what it collected is one command, one undo step.
void Editor::tilemap_stroke_end() {
    TilemapUi& t = tilemap_;
    if (!t.stroke.active) return;
    TilemapStroke s = std::move(t.stroke);
    t.stroke = TilemapStroke{};
    if (!engine_ || play_ != PlayState::Edit || world().find_by_id(s.entity).is_null()) return;
    if (s.mode == TilemapMode::Select) {  // a drag-select copies the block: it becomes the stamp
        int col = 0, row = 0, w = 0, h = 0;
        if (!tilemap_rect_clip(s.start, s.end, s.mapWidth, s.mapHeight, col, row, w, h)) {
            t.notice = "Nothing to copy: the selection is outside the map.";
            return;
        }
        Json args =
            Json::object({{"id", s.entity}, {"rect", Json::object({{"col", col}, {"row", row}, {"w", w}, {"h", h}})}});
        if (s.logic) args["layer"] = "logic";
        const CommandResult res = engine_->commands().call("tilemap.copy", args);
        if (!res.ok || !res.result.is_object() || !res.result.contains("block")) {
            t.error = "tilemap.copy: " + command_error_text(res.error);
            notify(t.error, 2);
            return;
        }
        const Json& b = res.result["block"];
        TileBlock block;
        block.w = b.value("w", 0);
        block.h = b.value("h", 0);
        if (b.contains("tiles") && b["tiles"].is_array())
            for (const Json& v : b["tiles"]) block.tiles.push_back(v.is_number_integer() ? v.get<int>() : -1);
        if (block.w <= 0 || block.h <= 0 || block.tiles.size() != std::size_t(block.w) * std::size_t(block.h)) return;
        t.stamp = std::move(block);
        t.stampIsLogic = s.logic;
        t.stampTurns = 0;
        t.stampFlipX = t.stampFlipY = false;
        t.mode = TilemapMode::Stamp;
        t.notice = std::format("Copied {} x {} cells: click to stamp them (R turns, X and Y mirror).", w, h);
        return;
    }
    if (s.mode == TilemapMode::Stamp && s.logic != t.stampIsLogic) {
        t.error = s.logic
                      ? "This stamp holds tiles, not logic values: copy a block of the logic layer, or switch to Tiles."
                      : "This stamp holds logic values, not tiles: copy a block of the tile layer, or switch to Logic.";
        notify(t.error, 1);
        return;
    }
    const std::optional<TilemapCall> call = tilemap_stroke_call(s);
    if (!call) return;  // nothing inside the map to write
    std::string error;
    const CommandResult res =
        edit_command("tilemap:stroke:" + std::to_string(uiFrame_), call->command, call->args, &error);
    if (!res.ok) {
        t.error = call->command + ": " + error;
        notify(t.error, 2);
        return;
    }
    t.error.clear();
    ++t.strokes;
    const int changed = res.result.is_object() ? res.result.value("changed", 0) : 0;
    t.notice = std::format("{}: {} cell{} changed.", mode_name(s.mode), changed, changed == 1 ? "" : "s");
}

// Esc: the stroke is dropped; nothing was sent yet.
void Editor::tilemap_stroke_cancel() {
    tilemap_.stroke = TilemapStroke{};
    tilemap_.notice.clear();
}

// ---------------------------------------------------------------------------------------------------------------- viewport --
bool Editor::tilemap_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    TilemapUi& t = tilemap_;
    if (!engine_ || r.target_width() <= 0) return false;
    World& w = world();
    ImGuiIO& io = ImGui::GetIO();
    const Entity e = selected();
    if (t.stroke.active && (e.is_null() || w.id_of(e) != t.stroke.entity || play_ != PlayState::Edit))
        tilemap_stroke_end();
    const Tilemap* tm = e.is_null() ? nullptr : w.get<Tilemap>(e);
    if (!tm) {
        t.hasCell = false;
        return false;
    }
    const ViewMap map{&r, imgMin, size};

    // Keys while the viewport has the keyboard: R turns, X and Y mirror (the stamp in stamp mode, the current tile otherwise), [ and ]
    // the brush size, Esc drops a stroke.
    const bool keys = (vpHovered_ || vpFocused_) && !io.WantTextInput;
    if (keys && ImGui::IsKeyPressed(ImGuiKey_Escape, false) &&
        t.stroke.active) {  // Esc drops a stroke whatever modifier is held
        tilemap_stroke_cancel();
        return true;
    }
    if (keys && !io.KeyCtrl && !io.KeyAlt) {
        if (!t.stroke.active) {
            const bool turn = ImGui::IsKeyPressed(ImGuiKey_R, false);
            const bool fx = ImGui::IsKeyPressed(ImGuiKey_X, false), fy = ImGui::IsKeyPressed(ImGuiKey_Y, false);
            if (t.mode == TilemapMode::Stamp) {
                if (turn) t.stampTurns = (t.stampTurns + 1) % 4;
                if (fx) t.stampFlipX = !t.stampFlipX;
                if (fy) t.stampFlipY = !t.stampFlipY;
            } else if (!t.editLogic) {
                if (turn) t.tile = tilemap_tile_turned(t.tile);
                if (fx) t.tile = tilemap_tile_flipped_x(t.tile);
                if (fy) t.tile = tilemap_tile_flipped_y(t.tile);
            }
            if (ImGui::IsKeyPressed(ImGuiKey_RightBracket, true))
                t.brushSize = std::min(t.brushSize + 1, kTilemapMaxBrush);
            if (ImGui::IsKeyPressed(ImGuiKey_LeftBracket, true)) t.brushSize = std::max(t.brushSize - 1, 1);
        }
    }

    // The cell under the mouse (while the mouse is down the stroke follows it even outside the image).
    CellPos cell;
    const bool over = hovered || t.stroke.active;
    t.hasCell = false;
    if (over) {
        const Vec3 wp = r.screen_to_world(map.design(io.MousePos), 0.0f);
        const Mat4 m = w.world_matrix(e);
        int c = 0, rw = 0;
        if (tilemap_cell_at_world(*tm, m, Vec2{wp.x, wp.y}, m.translation().z, c, rw)) {
            cell = {clamp_coord(c), clamp_coord(rw)};
            t.hasCell = true;
            t.cell = cell;
            const TilemapSize sz = tilemap_size(*tm);
            t.cellInside = cell.col >= 0 && cell.row >= 0 && cell.col < sz.width && cell.row < sz.height;
        }
    }

    if (t.stroke.active) {
        TilemapStroke& s = t.stroke;
        if (!io.MouseDown[0]) {
            tilemap_stroke_end();
            return true;
        }
        if (t.hasCell && !(cell == s.end)) {
            if (brush_like(s.mode)) tilemap_stroke_extend(s, s.end, cell);
            s.end = cell;
        }
        if (s.cells.size() >= kTilemapMaxStrokeCells) {
            tilemap_stroke_end();  // applied like a release; the panel says why the stroke stopped
            t.notice = std::format(
                "The stroke reached {} cells, the most one stroke holds: it was applied. Press again to go on.",
                kTilemapMaxStrokeCells);
        }
        return true;
    }
    if (hovered && t.hasCell && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
        if (t.mode == TilemapMode::Picker ||
            io.KeyAlt) {  // the eyedropper: the cell's tile and flips, or its logic value
            const std::optional<int> v = tilemap_pick_value(*tm, t.editLogic, cell);
            if (!v) {
                t.notice = "That cell is outside the map.";
            } else if (t.editLogic) {
                t.logicValue = *v;
                const std::string name = tilemap_logic_name(tm->rules, *v);
                t.notice = std::format("Picked logic value {}{}.", *v, name.empty() ? "" : " (" + name + ")");
            } else if (*v < 0) {
                t.notice = "That cell is empty: nothing to pick.";
            } else {
                t.tile = *v;
                t.notice = std::format("Picked tile {}{}.", tile_index(*v), tile_flags(*v) ? " with its flips" : "");
            }
            return true;
        }
        if (t.mode != TilemapMode::Select &&
            t.locked.count(w.id_of(e))) {  // copying only reads: a locked layer can be copied
            t.error = "Layer '" + w.info(e).name + "' is locked: unlock it in the Tilemap tool panel to paint on it.";
            return true;
        }
        if (t.mode == TilemapMode::Stamp && t.stamp.tiles.empty()) {
            t.error = "There is no stamp yet: use the Select mode to copy a block, or Stamp from the current tile.";
            return true;
        }
        tilemap_stroke_begin(e, cell);
        return true;
    }
    return false;
}

namespace {

// The screen corners of cell (col, row) of the map `e` (see tilemap_cell_corners).
void cell_screen(const ViewMap& map, const Tilemap& tm, const Mat4& m, int col, int row, ImVec2 out[4]) {
    Vec2 corners[4];
    tilemap_cell_corners(tm, col, row, corners);
    for (int i = 0; i < 4; ++i) out[i] = map.to_screen(m.transform_point(Vec3{corners[i].x, corners[i].y, 0.0f}));
}

}  // namespace

void Editor::tilemap_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    TilemapUi& t = tilemap_;
    t.ghostCells = 0;
    if (!engine_ || r.target_width() <= 0 || !tilemap_tool_active()) return;
    if (!t.hasCell && !t.stroke.active) return;
    if (!(vpHovered_ || t.stroke.active)) return;
    World& w = world();
    const Entity e = selected();
    const Tilemap* tm = w.get<Tilemap>(e);
    if (!tm) return;
    const ViewMap map{&r, imgMin, size};
    const Mat4 m = w.world_matrix(e);
    const TilemapSize msize = tilemap_size(*tm);
    const bool locked = t.locked.count(w.id_of(e)) != 0;

    const TilemapStroke& s = t.stroke;
    const bool active = s.active;
    const TilemapMode mode = active ? s.mode : t.mode;
    const bool logic = active ? s.logic : t.editLogic;
    const bool invert = active ? s.invert : ImGui::GetIO().KeyCtrl;
    const CellPos at = active ? s.end : t.cell;
    int value = active ? s.value : (logic ? t.logicValue : t.tile);
    const int eraseValue = logic ? 0 : -1;
    if ((mode == TilemapMode::Eraser) != invert && (mode == TilemapMode::Eraser || mode == TilemapMode::Brush))
        value = eraseValue;

    // The tileset picture for the ghost tiles of an orthogonal map (an isometric tile is drawn as its ground diamond: the image is a
    // tall picture whose place depends on groundOffset).
    const TextureEntry* tex = nullptr;
    int columns = 0;
    if (!logic && !tilemap_isometric(*tm) && !tm->tileset.empty()) {
        tex = texture_for(tm->tileset);
        if (tex) columns = tileset_columns(*tm, tex->w);
        if (columns <= 0 || tex->w <= 0 || tex->h <= 0) tex = nullptr;
    }
    const ImU32 outline = locked ? IM_COL32(255, 110, 100, 255) : IM_COL32(255, 220, 90, 255);
    auto ghost = [&](CellPos c, int v, bool outlineOnly) {
        if (c.col < -kCoordLimit || c.row < -kCoordLimit) return;
        ImVec2 q[4];
        cell_screen(map, *tm, m, c.col, c.row, q);
        if (!outlineOnly) {
            if (logic) {
                dl->AddConvexPolyFilled(q, 4,
                                        v == 0 ? IM_COL32(255, 100, 100, 90) : ImU32(tilemap_logic_colour(v, 130)));
            } else if (v < 0) {
                dl->AddConvexPolyFilled(q, 4, IM_COL32(255, 100, 100, 90));  // an eraser: the cells that will empty
            } else if (tex) {
                const int idx = tile_index(v);
                const float tw = tm->tileSize.x, th = tm->tileSize.y;
                const float px = float(tm->margin) + float(idx % columns) * (tw + float(tm->spacing));
                const float py = float(tm->margin) + float(idx / columns) * (th + float(tm->spacing));
                Vec2 uv[4];
                tilemap_tile_quad_uv(v, Vec2{px / float(tex->w), py / float(tex->h)},
                                     Vec2{(px + tw) / float(tex->w), (py + th) / float(tex->h)}, uv);
                dl->AddImageQuad(ImTextureRef(ImTextureID(ui::texture_from_view(tex->view, true))), q[0], q[1], q[2],
                                 q[3], ImVec2(uv[0].x, uv[0].y), ImVec2(uv[1].x, uv[1].y), ImVec2(uv[2].x, uv[2].y),
                                 ImVec2(uv[3].x, uv[3].y), IM_COL32(255, 255, 255, 170));
            } else {
                dl->AddConvexPolyFilled(q, 4, IM_COL32(120, 200, 255, 90));
            }
            ++t.ghostCells;
        }
        dl->AddPolyline(q, 4, outline, ImDrawFlags_Closed, 1.2f);
    };
    // ONE outline round the cells from (col0, row0) to (col1, row1): what is drawn instead of a polygon per cell once a stroke has more
    // cells than kTilemapMaxGhostCells (a fill of a whole map would otherwise add a polyline per cell to the frame).
    auto ghost_extent = [&](int col0, int row0, int col1, int row1) {
        if (col0 < -kCoordLimit || row0 < -kCoordLimit || col1 > kCoordLimit || row1 > kCoordLimit) return;
        ImVec2 lo(1e30f, 1e30f), hi(-1e30f, -1e30f);
        const CellPos corners[4] = {{col0, row0}, {col1, row0}, {col1, row1}, {col0, row1}};
        for (const CellPos& c : corners) {
            ImVec2 q[4];
            cell_screen(map, *tm, m, c.col, c.row, q);
            for (const ImVec2& p : q) {
                lo = ImVec2(std::min(lo.x, p.x), std::min(lo.y, p.y));
                hi = ImVec2(std::max(hi.x, p.x), std::max(hi.y, p.y));
            }
        }
        dl->AddRect(lo, hi, outline, 0.0f, 0, 1.6f);
    };
    auto ghost_cells = [&](const std::vector<CellPos>& cells, int v) {
        const std::size_t drawn = std::min(cells.size(), kTilemapMaxGhostCells);
        for (std::size_t i = 0; i < drawn; ++i) ghost(cells[i], v, false);
        if (cells.size() <= drawn) return;
        int c0 = cells[0].col, r0 = cells[0].row, c1 = c0, r1 = r0;
        for (const CellPos& c : cells) {
            c0 = std::min(c0, c.col);
            c1 = std::max(c1, c.col);
            r0 = std::min(r0, c.row);
            r1 = std::max(r1, c.row);
        }
        ghost_extent(c0, r0, c1, r1);
    };

    switch (mode) {
        case TilemapMode::Brush:
        case TilemapMode::Eraser:
        case TilemapMode::Terrain:
            if (active)
                ghost_cells(s.cells, mode == TilemapMode::Terrain ? 1 : value);
            else
                ghost_cells(tilemap_brush_cells(at.col, at.row, t.brushSize, t.roundBrush, msize.width, msize.height),
                            mode == TilemapMode::Terrain ? 1 : value);
            break;
        case TilemapMode::Line:
            if (active)
                ghost_cells(tilemap_line_cells(s.start, s.end, msize.width, msize.height), value);
            else
                ghost(at, value, true);
            break;
        case TilemapMode::Rect:
            if (active)
                ghost_cells(tilemap_rect_cells(s.start, s.end, s.filled, msize.width, msize.height), value);
            else
                ghost(at, value, true);
            break;
        case TilemapMode::Fill:
            if (active)
                ghost_cells(s.flood, invert ? eraseValue : value);
            else
                ghost(at, value, true);
            break;
        case TilemapMode::Select:
            if (active)
                for (const CellPos& c : tilemap_rect_cells(s.start, s.end, false, msize.width, msize.height))
                    ghost(c, 0, true);
            else
                ghost(at, 0, true);
            break;
        case TilemapMode::Stamp: {
            const TileBlock& src = active ? s.stamp : t.stamp;
            const int turns = active ? s.rotate / 90 : t.stampTurns;
            const bool fx = active ? s.flipX : t.stampFlipX, fy = active ? s.flipY : t.stampFlipY;
            if (src.tiles.empty() || src.tiles.size() != std::size_t(src.w) * std::size_t(src.h)) {
                ghost(at, value, true);
                break;
            }
            const TileBlock b = tilemap_stamp_preview(src, turns, fx, fy, t.stampIsLogic);
            const CellPos origin = tilemap_stamp_origin(at, b.w, b.h);
            std::size_t drawn = 0;
            bool more = false;
            for (int j = 0; j < b.h; ++j)
                for (int i = 0; i < b.w; ++i) {
                    const int v = b.tiles[std::size_t(j) * std::size_t(b.w) + std::size_t(i)];
                    const CellPos c{origin.col + i, origin.row + j};
                    if (!inside(c.col, c.row, msize.width, msize.height)) continue;
                    if (v != -1 && drawn >= kTilemapMaxGhostCells) {
                        more = true;  // past the cap: one outline round the block, not a polygon per cell
                        continue;
                    }
                    ghost(c, v, v == -1);
                    if (v != -1) ++drawn;
                }
            if (more) ghost_extent(origin.col, origin.row, origin.col + b.w - 1, origin.row + b.h - 1);
            break;
        }
        case TilemapMode::Picker:
        case TilemapMode::Off: ghost(at, value, true); break;
    }
    if (!active && t.hasCell && !t.cellInside) {  // a mouse outside the map: the cell it points to is only an outline
        ImVec2 q[4];
        cell_screen(map, *tm, m, at.col, at.row, q);
        dl->AddPolyline(q, 4, IM_COL32(255, 255, 255, 90), ImDrawFlags_Closed, 1.0f);
    }
}

// ------------------------------------------------------------------------------------------------------------------- panel --
void Editor::draw_tilemap_tool_panel() {
    if (ImGuiWindow* insp = ImGui::FindWindowByName("Inspector"); insp && insp->DockId != 0)
        ImGui::SetNextWindowDockID(insp->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(340, 460), ImGuiCond_FirstUseEver);
    if (!ImGui::Begin("Tilemap tool", &showTilemapTool_)) {
        ImGui::End();
        return;
    }
    if (play_ != PlayState::Edit) {
        ImGui::TextDisabled("Stop the game to paint tiles: the tool changes the scene.");
        ImGui::End();
        return;
    }
    World& w = world();
    TilemapUi& t = tilemap_;
    const Entity e = selected();
    const Tilemap* tm = e.is_null() ? nullptr : w.get<Tilemap>(e);
    if (!tm) {
        ImGui::TextWrapped(
            "Select an entity with a Tilemap component (a layer of a map). The tool paints the selected layer in "
            "the viewport.");
        ImGui::End();
        return;
    }
    if (!primary_is_ortho()) {
        ImGui::TextWrapped("The tool picks cells on the 2D plane: look at the map with an orthographic camera.");
        ImGui::End();
        return;
    }

    // ---- the layers of the map
    ImGui::SeparatorText("Layers");
    const std::vector<Entity> layers = tilemap_layer_entities(w, e);
    for (std::size_t i = 0; i < layers.size(); ++i) {
        const Entity le = layers[i];
        const std::string id = w.id_of(le);
        ImGui::PushID(int(i));
        bool visible = t.hidden.count(id) == 0;
        if (ImGui::Checkbox("##eye", &visible)) {
            if (visible)
                t.hidden.erase(id);
            else
                t.hidden.insert(id);
        }
        at_track("tilemap:eye:" + std::to_string(i));
        ImGui::SetItemTooltip(
            "Visible: uncheck to hide this layer in the viewport while you edit the others. Editor-only, not saved "
            "with the "
            "scene, and every layer is drawn in Play and in a screenshot. Selecting and the outline still find it.");
        ImGui::SameLine();
        bool locked = t.locked.count(id) != 0;
        if (ImGui::Checkbox("##lock", &locked)) {
            tilemap_stroke_end();
            if (locked)
                t.locked.insert(id);
            else
                t.locked.erase(id);
        }
        at_track("tilemap:lock:" + std::to_string(i));
        ImGui::SetItemTooltip("Lock: the tool refuses to paint this layer. Editor-only, not saved with the scene.");
        ImGui::SameLine();
        if (ImGui::Selectable(layer_label(w, le).c_str(), le == e)) {
            tilemap_stroke_end();
            select_id(id);
        }
        at_track("tilemap:layer:" + std::to_string(i));
        ImGui::SetItemTooltip(
            "Paint this layer (selects its entity). Layers are drawn in the order of their Tilemap.layer.");
        ImGui::PopID();
    }
    const bool hasLogic = !tm->logic.empty() || (tm->rules.is_object() && !tm->rules.empty());
    if (ImGui::RadioButton("Tiles", !t.editLogic)) {
        tilemap_stroke_end();
        t.editLogic = false;
    }
    at_track("tilemap:edit:tiles");
    ImGui::SameLine();
    ImGui::BeginDisabled(!hasLogic);
    if (ImGui::RadioButton("Logic", t.editLogic && hasLogic)) {
        tilemap_stroke_end();
        t.editLogic = true;
    }
    ImGui::EndDisabled();
    at_track("tilemap:edit:logic", hasLogic);
    ImGui::SetItemTooltip(
        hasLogic ? "Paint the logic layer: integer values (ground, wall, water...) that the rules of this map "
                   "turn into tiles on their output layers."
                 : "This Tilemap has no logic layer and no rules: fill Tilemap.logic or Tilemap.rules in the "
                   "Inspector (or paint a logic value with tilemap.set_tiles) to use it.");
    if (!hasLogic) t.editLogic = false;
    const bool logic = t.editLogic;
    const bool locked = t.locked.count(w.id_of(e)) != 0;
    if (locked) {
        ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.6f, 0.4f, 1));
        ImGui::TextWrapped("'%s' is locked: unlock it above to paint on it.", w.info(e).name.c_str());
        ImGui::PopStyleColor();
    }

    // ---- the mode
    ImGui::SeparatorText("Mode");
    std::vector<std::string> terrainNames;
    tilemap_palette_marks_update(t.paletteMarks, *tm);  // the terrains are parsed once per change, not once per frame
    for (const Terrain& tr : t.paletteMarks.terrains) terrainNames.push_back(tr.name);
    auto mode_button = [&](const char* label, TilemapMode mode, const char* id, const char* tip, bool enabled = true) {
        const bool on = t.mode == mode;
        const float width = ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2;
        const float right = ImGui::GetCursorScreenPos().x + ImGui::GetContentRegionAvail().x;
        if (ImGui::GetCursorPosX() > ImGui::GetStyle().WindowPadding.x + 1 &&
            ImGui::GetItemRectMax().x + ImGui::GetStyle().ItemSpacing.x + width <= right)
            ImGui::SameLine();
        if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.24f, 0.42f, 0.70f, 1));
        ImGui::BeginDisabled(!enabled);
        if (ImGui::Button(label)) {
            tilemap_stroke_end();
            terrain_stroke_end();  // one brush tool at a time
            foliage_stroke_end();
            terrain_.mode = TerrainMode::Off;
            foliage_.mode = FoliageMode::Off;
            t.mode = on ? TilemapMode::Off : mode;
        }
        ImGui::EndDisabled();
        if (on) ImGui::PopStyleColor();
        at_track(id, enabled);
        ImGui::SetItemTooltip("%s", tip);
    };
    mode_button(" Brush ", TilemapMode::Brush, "tilemap:mode:brush",
                "Paint the current tile (or logic value) with a square or round brush. Ctrl (Cmd on a Mac) erases.");
    mode_button(" Line ", TilemapMode::Line, "tilemap:mode:line",
                "Drag a straight line of cells (Bresenham) from the press to the mouse.");
    mode_button(" Rect ", TilemapMode::Rect, "tilemap:mode:rect", "Drag a rectangle, filled or only its border.");
    mode_button(" Fill ", TilemapMode::Fill, "tilemap:mode:fill",
                "Flood fill: every cell connected to the one you click that holds the same value. Ctrl (Cmd on a Mac) "
                "empties the "
                "region instead.");
    mode_button(" Eraser ", TilemapMode::Eraser, "tilemap:mode:eraser",
                "Empty cells (-1 on the tile layer, 0 on the logic layer). Ctrl (Cmd on a Mac) paints instead.");
    mode_button(" Picker ", TilemapMode::Picker, "tilemap:mode:picker",
                "Click a cell to make its tile (with its flips) or logic value the current one. Alt+click does it in "
                "any mode.");
    mode_button(" Stamp ", TilemapMode::Stamp, "tilemap:mode:stamp",
                "Paste the copied block where you click. R turns it, X and Y mirror it. -1 cells of the block leave "
                "the map as it is.");
    mode_button(" Select ", TilemapMode::Select, "tilemap:mode:select",
                "Drag a rectangle to copy its cells (tilemap.copy): the block becomes the stamp and the mode switches "
                "to Stamp.");
    mode_button(" Terrain ", TilemapMode::Terrain, "tilemap:mode:terrain",
                "Paint a terrain of Tilemap.terrains: the tiles around the brush are re-tiled so edges and corners "
                "line up. Ctrl "
                "(Cmd on a Mac) erases.",
                !terrainNames.empty() && !logic);
    if (t.mode == TilemapMode::Off) {
        ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
        ImGui::TextWrapped(
            "Pick a mode. While one is on the viewport gizmo is off (click the mode again to leave it).");
        ImGui::PopStyleColor();
    }

    // ---- what each mode needs
    const bool sizeMode =
        t.mode == TilemapMode::Brush || t.mode == TilemapMode::Eraser || t.mode == TilemapMode::Terrain;
    if (sizeMode) {
        ImGui::SeparatorText("Brush");
        ImGui::SetNextItemWidth(160);
        ImGui::SliderInt("size", &t.brushSize, 1, kTilemapMaxBrush);
        t.brushSize = std::clamp(t.brushSize, 1, kTilemapMaxBrush);
        at_track("tilemap:size");
        ImGui::SetItemTooltip("Side of the brush in cells, 1..16. [ and ] with the mouse over the viewport change it.");
        ImGui::Checkbox("round", &t.roundBrush);
        at_track("tilemap:round");
        ImGui::SetItemTooltip("Off: a square of cells. On: the cells inside the ellipse of the square (from size 3).");
    }
    if (t.mode == TilemapMode::Rect) {
        ImGui::Checkbox("filled", &t.rectFilled);
        at_track("tilemap:filled");
        ImGui::SetItemTooltip("Off: only the border of the rectangle.");
    }
    if (t.mode == TilemapMode::Fill) {
        ImGui::Checkbox("diagonals (8-connected)", &t.fillDiagonal);
        at_track("tilemap:diagonal");
        ImGui::SetItemTooltip("On: cells that only touch at a corner belong to the region too.");
    }
    if (t.mode == TilemapMode::Terrain && !terrainNames.empty()) {
        t.terrain = std::clamp(t.terrain, 0, int(terrainNames.size()) - 1);
        ImGui::SetNextItemWidth(200);
        if (ImGui::BeginCombo("terrain", terrainNames[std::size_t(t.terrain)].c_str())) {
            for (std::size_t i = 0; i < terrainNames.size(); ++i)
                if (ImGui::Selectable(terrainNames[i].c_str(), int(i) == t.terrain)) t.terrain = int(i);
            ImGui::EndCombo();
        }
        at_track("tilemap:terrain");
    }

    // ---- the current tile or logic value
    ImGui::SeparatorText(logic ? "Logic value" : "Tile");
    if (logic) {
        draw_tilemap_logic_palette(*tm);
    } else {
        draw_tilemap_palette(*tm);  // the tileset picture to click on, the flips of the pick, the terrain brushes
    }

    // ---- the stamp
    if (t.mode == TilemapMode::Stamp || t.mode == TilemapMode::Select) {
        ImGui::SeparatorText("Stamp");
        if (t.stamp.tiles.empty()) {
            ImGui::TextDisabled("No block yet. Use Select to copy one, or take the current tile.");
        } else {
            const bool swap = t.stampTurns % 2 != 0;
            ImGui::Text("%d x %d cells (%s), turned %d degrees%s%s", swap ? t.stamp.h : t.stamp.w,
                        swap ? t.stamp.w : t.stamp.h, t.stampIsLogic ? "logic" : "tiles",
                        ((t.stampTurns % 4) + 4) % 4 * 90, t.stampFlipX ? ", mirrored X" : "",
                        t.stampFlipY ? ", mirrored Y" : "");
            at_track("tilemap:stampinfo");
        }
        if (ImGui::Button("Rotate (R)")) t.stampTurns = (t.stampTurns + 1) % 4;
        at_track("tilemap:stamp:rotate");
        ImGui::SameLine();
        if (ImGui::Button("Flip X")) t.stampFlipX = !t.stampFlipX;
        at_track("tilemap:stamp:flipx");
        ImGui::SameLine();
        if (ImGui::Button("Flip Y")) t.stampFlipY = !t.stampFlipY;
        at_track("tilemap:stamp:flipy");
        if (ImGui::Button("Stamp from the current tile")) {
            t.stamp = TileBlock{1, 1, {logic ? t.logicValue : t.tile}};
            t.stampIsLogic = logic;
            t.stampTurns = 0;
            t.stampFlipX = t.stampFlipY = false;
            t.mode = TilemapMode::Stamp;
        }
        at_track("tilemap:stamp:current");
        ImGui::SetItemTooltip("Make a 1 x 1 block of the current tile or logic value. Turning and mirroring it turns "
                              "the tile's own flips too.");
    }

    // ---- state
    ImGui::SeparatorText("Map");
    {
        const TilemapSize size = tilemap_size(*tm);
        ImGui::Text("%d x %d cells, %s, tile %g x %g", size.width, size.height,
                    tilemap_isometric(*tm) ? "isometric" : "orthogonal", tm->tileSize.x, tm->tileSize.y);
        if (t.hasCell) ImGui::Text("cell %d, %d%s", t.cell.col, t.cell.row, t.cellInside ? "" : " (outside the map)");
        at_track("tilemap:status");
    }
    ImGui::TextDisabled("One stroke is one undo step. Esc drops a stroke before you release.");
    if (!t.notice.empty()) {
        ImGui::TextWrapped("%s", t.notice.c_str());
        at_track("tilemap:notice");
    }
    {  // what is wrong in this map's rules: tilemap.check_rules, run again only when the entity changed (never mid-stroke)
        const bool hasRules = tm->rules.is_object() && !tm->rules.empty();
        const std::string id = w.id_of(e);
        const std::uint64_t rev = w.entity_revision(e);
        if (!hasRules) {
            t.rulesWarning.clear();
            t.rulesChecked = false;
        } else if (!t.stroke.active && (!t.rulesChecked || t.rulesCheckId != id || t.rulesCheckRevision != rev)) {
            const CommandResult res = engine_->commands().call("tilemap.check_rules", Json::object({{"id", id}}));
            t.rulesWarning = res.ok ? tilemap_rules_warning(res.result) : tilemap_rules_warning(Json());
            t.rulesCheckId = id;
            t.rulesCheckRevision = rev;
            t.rulesChecked = true;
        }
        if (!t.rulesWarning.empty()) {
            ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.75f, 0.3f, 1));
            ImGui::TextWrapped("%s", t.rulesWarning.c_str());
            ImGui::PopStyleColor();
            ImGui::SetItemTooltip("From tilemap.check_rules: run it for every issue with its pointer and hint.");
            at_track("tilemap:rules_warning");
        }
    }
    if (!t.error.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.45f, 0.4f, 1));
        ImGui::TextWrapped("%s", t.error.c_str());
        ImGui::PopStyleColor();
        at_track("tilemap:error");
    }
    ImGui::End();
}

}  // namespace fa::editor
