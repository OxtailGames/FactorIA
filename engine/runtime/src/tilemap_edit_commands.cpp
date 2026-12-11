// Block editing of a Tilemap: tilemap.set_tiles, tilemap.fill, tilemap.stamp, tilemap.copy. The editing itself is in
// fa/scene/tilemap_edit.h (shared with the script calls entity.tilemap.setTiles / fill / stamp / copy); these are the command
// forms: they check the arguments (with JSON pointers and did-you-mean), call it and report `previous` for undo.
#include <cmath>
#include <cstdint>

#include "engine_impl.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/tilemap_edit.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad_arg(const std::string& message, const std::string& hint = {}) {
    throw CommandError("invalid_argument", message, hint);
}

[[noreturn]] void throw_error(const Error& e) { throw CommandError("invalid_argument", e.message, e.hint); }

Tilemap& need_tilemap(Engine::Impl& I, const Json& a, Entity& e) {
    e = need_entity(I.world, a);
    Tilemap* tm = I.world.get<Tilemap>(e);
    if (!tm)
        throw CommandError(
            "invalid_argument", "Entity '" + I.world.id_of(e) + "' has no Tilemap component",
            "Pass the id of the entity that holds the Tilemap (scene.place_ascii names it 'tilemap' by default).");
    return *tm;
}

// A whole number of a call, read without narrowing a double that does not fit.
int whole(const Json& v, const std::string& pointer, std::int64_t lo = -2147483647, std::int64_t hi = 2147483647) {
    if (!v.is_number() || v.get<double>() != std::floor(v.get<double>()) || v.get<double>() < double(lo) ||
        v.get<double>() > double(hi))
        bad_arg(pointer + " is " + describe_json_value(v) + ", not a whole number " + std::to_string(lo) + ".." +
                    std::to_string(hi),
                "Use an integer.");
    return int(v.get<double>());
}

int member(const Json& o, const char* key, const std::string& where, bool required, int fallback = 0) {
    if (!o.is_object() || !o.contains(key)) {
        if (required)
            bad_arg(where + "/" + key + " is missing: " + (where.empty() ? "the call" : where) + " needs \"" + key +
                        "\"",
                    "Example: " +
                        (where.empty() ? std::string("{\"id\": \"map\", \"col\": 2, \"row\": 3, ...}")
                                       : where + " is {\"col\": 2, \"row\": 3, ...}") +
                        ".");
        return fallback;
    }
    return whole(o[key], where + "/" + key);
}

TileLayer read_layer(const Json& a) {
    if (!a.contains("layer") || a["layer"].is_null()) return TileLayer::Tiles;
    const std::string s = a["layer"].is_string() ? a["layer"].get<std::string>() : std::string();
    if (s == "tiles") return TileLayer::Tiles;
    if (s == "logic") return TileLayer::Logic;
    const std::vector<std::string> names = {"tiles", "logic"};
    bad_arg("/layer is " + describe_json_value(a["layer"]) + ", not a layer. " + did_you_mean(s, names),
            "layer is \"tiles\" (the tile indices, default) or \"logic\" (the logic values 0..65535).");
}

// How many tiles the tileset image holds, or 0 when it cannot be known (no image, unreadable): then the index is not range-checked.
int tile_count_of(const Tilemap& tm) {
    if (tm.tileset.empty()) return 0;
    auto img = texture_size(tm.tileset);
    if (!img.ok()) return 0;
    return tileset_tile_count(tm, img->width, img->height);
}

bool flag(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return false;
    if (!a[key].is_boolean())
        bad_arg(std::string("/") + key + " is " + describe_json_value(a[key]) + ", not true or false");
    return a[key].get<bool>();
}

Json cells_json(const std::vector<TileCell>& cells) {
    Json out = Json::array();
    for (const TileCell& c : cells) out.push_back(Json::object({{"col", c.col}, {"row", c.row}, {"tile", c.value}}));
    return out;
}

Json outcome_json(const std::string& id, TileLayer layer, const TileEditOutcome& o) {
    return Json::object({{"id", id},
                         {"layer", layer == TileLayer::Tiles ? "tiles" : "logic"},
                         {"changed", o.changed},
                         {"outside", o.outside},
                         {"previous", cells_json(o.previous)}});
}

struct EditRect {
    int col = 0, row = 0, w = 0, h = 0;
};
EditRect read_rect(const Json& r, const std::string& where) {
    if (!r.is_object())
        bad_arg(where + " is " + describe_json_value(r) + ", not {col, row, w, h}",
                "Example: {\"col\": 2, \"row\": 3, \"w\": 5, \"h\": 4}.");
    EditRect out;
    out.col = member(r, "col", where, true);
    out.row = member(r, "row", where, true);
    const char* wk = r.contains("w") ? "w" : "width";
    const char* hk = r.contains("h") ? "h" : "height";
    out.w = member(r, wk, where, true);
    out.h = member(r, hk, where, true);
    if (out.w < 0 || out.h < 0)
        bad_arg(where + " w and h cannot be negative", "Example: {\"col\": 2, \"row\": 3, \"w\": 5, \"h\": 4}.");
    return out;
}

TileBlock read_block(const Json& b, const std::string& where) {
    if (!b.is_object() || !b.contains("tiles") || !b["tiles"].is_array())
        bad_arg(where + " is " + describe_json_value(b) + ", not a block {w, h, tiles}",
                "Example: {\"w\": 2, \"h\": 2, \"tiles\": [1, 2, 3, -1]} (row 0 first; -1 leaves the cell). "
                "tilemap.copy returns this shape.");
    TileBlock out;
    out.w = member(b, "w", where, true);
    out.h = member(b, "h", where, true);
    if (out.w < 0 || out.h < 0 || std::uint64_t(out.w) * std::uint64_t(out.h) > kMaxTileEditCells)
        bad_arg(where + " is " + std::to_string(out.w) + " x " + std::to_string(out.h) + ", negative or over " +
                    std::to_string(kMaxTileEditCells) + " cells",
                "Use a smaller block.");
    const Json& t = b["tiles"];
    if (t.size() != std::size_t(out.w) * std::size_t(out.h))
        bad_arg(where + "/tiles has " + std::to_string(t.size()) + " entries but w x h is " + std::to_string(out.w) +
                    " x " + std::to_string(out.h) + " = " + std::to_string(std::size_t(out.w) * std::size_t(out.h)),
                "List w * h values, row 0 first.");
    out.tiles.reserve(t.size());
    for (std::size_t i = 0; i < t.size(); ++i) out.tiles.push_back(whole(t[i], where + "/tiles/" + std::to_string(i)));
    return out;
}

}  // namespace

void register_tilemap_edit_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"tilemap.set_tiles", "Write a list of cells of a Tilemap in one step (a brush stroke): tiles or logic values.",
         "Writes every {col, row, tile} of `cells` into the Tilemap on entity `id` (0-based, row 0 = TOP row) in the "
         "order given, "
         "in place, through the same write as tilemap.set_tile, so 2D physics, navigation and the tile rules see it. "
         "`layer` is "
         "\"tiles\" (default; `tile` is a tileset index plus optional flip bits, or -1 for empty) or \"logic\" (`tile` "
         "is the logic "
         "value 0..65535). Cells outside the map are skipped and counted in `outside`; a value that is not valid "
         "writes nothing. "
         "Returns {id, layer, changed, outside, previous}: `previous` lists {col, row, tile} with the OLD value of "
         "every cell that "
         "changed, so tilemap.set_tiles with `cells` = `previous` (same layer) restores them exactly. It changes the "
         "RUNNING "
         "world only (scene.save keeps it). Script form: `entity.tilemap.setTiles(cells)`. Example: tilemap.set_tiles "
         "{\"id\":\"map\",\"cells\":[{\"col\":1,\"row\":2,\"tile\":5},{\"col\":2,\"row\":2,\"tile\":5}]}",
         parse_schema(R"json({"type":"object","required":["id","cells"],"properties":{
               "id":{"type":"string","description":"Id (or name) of the entity that has the Tilemap."},
               "layer":{"type":"string","enum":["tiles","logic"],"description":"What the cells hold: \"tiles\" (default) or \"logic\" (the logic layer, values 0..65535)."},
               "cells":{"type":"array","description":"The cells to write, in order.","items":{"type":"object","required":["col","row","tile"],"properties":{
                   "col":{"type":"integer","description":"Column, 0 = leftmost."},
                   "row":{"type":"integer","description":"Row, 0 = TOP row."},
                   "tile":{"type":"integer","description":"Tile index plus optional flip bits (-1 = empty), or the logic value 0..65535 on the logic layer."}}}}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            Entity e;
            Tilemap& tm = need_tilemap(I, a, e);
            const TileLayer layer = read_layer(a);
            if (!a.contains("cells") || !a["cells"].is_array())
                bad_arg("/cells is missing or not an array",
                        "Example: \"cells\": [{\"col\": 1, \"row\": 2, \"tile\": 5}].");
            if (a["cells"].size() > kMaxTileEditCells)
                bad_arg("/cells lists " + std::to_string(a["cells"].size()) + " cells, more than " +
                            std::to_string(kMaxTileEditCells),
                        "Split the stroke into several calls.");
            std::vector<TileCell> cells;
            cells.reserve(a["cells"].size());
            for (std::size_t i = 0; i < a["cells"].size(); ++i) {
                const Json& c = a["cells"][i];
                const std::string where = "/cells/" + std::to_string(i);
                TileCell cell;
                cell.col = member(c, "col", where, true);
                cell.row = member(c, "row", where, true);
                cell.value = member(c, "tile", where, true);
                cells.push_back(cell);
            }
            auto r = tilemap_set_cells(tm, layer, cells, layer == TileLayer::Tiles ? tile_count_of(tm) : 0);
            if (!r.ok()) throw_error(r.error());
            return outcome_json(I.world.id_of(e), layer, *r);
        });

    I.commands.add({"tilemap.fill",
                    "Fill a rectangle, or the connected region around a cell, of a Tilemap with a tile or logic value.",
                    "Sets cells of the Tilemap on entity `id` to `value`: either every cell of `rect` ({col, row, w, "
                    "h}, clipped to the map; "
                    "the cells outside are counted in `outside`) or, with `flood` ({col, row, diagonal?}), the region "
                    "of cells that hold "
                    "the same value as that start cell, connected by edges (or also by corners with `diagonal`). Give "
                    "`rect` or `flood`, "
                    "not both. `layer` is \"tiles\" (default; value = tileset index plus optional flip bits, -1 = "
                    "empty) or \"logic\" "
                    "(0..65535). A flood over 1,048,576 cells is refused and writes nothing. Returns {id, layer, "
                    "changed, outside, "
                    "previous}; `previous` is the list tilemap.set_tiles takes as `cells` to undo it. RUNNING world "
                    "only. Script form: "
                    "`entity.tilemap.fill(value, {rect})` / `fill(value, {flood})`. Example: tilemap.fill "
                    "{\"id\":\"map\",\"value\":3,\"flood\":{\"col\":4,\"row\":4}}",
                    parse_schema(R"json({"type":"object","required":["id","value"],"properties":{
               "id":{"type":"string","description":"Id (or name) of the entity that has the Tilemap."},
               "layer":{"type":"string","enum":["tiles","logic"],"description":"\"tiles\" (default) or \"logic\"."},
               "value":{"type":"integer","description":"Tile index plus optional flip bits (-1 = empty), or the logic value 0..65535."},
               "rect":{"type":"object","description":"The rectangle to fill, clipped to the map.","required":["col","row","w","h"],"properties":{
                   "col":{"type":"integer","description":"Left column."},"row":{"type":"integer","description":"Top row."},
                   "w":{"type":"integer","minimum":0,"description":"Width in cells."},"h":{"type":"integer","minimum":0,"description":"Height in cells."}}},
               "flood":{"type":"object","description":"Flood fill from this cell.","required":["col","row"],"properties":{
                   "col":{"type":"integer","description":"Column of the start cell."},"row":{"type":"integer","description":"Row of the start cell."},
                   "diagonal":{"type":"boolean","description":"true = 8-connected region (corners count), default false."}}}}})json"),
                    false, "scene"},
                   [&I](const Json& a) {
                       Entity e;
                       Tilemap& tm = need_tilemap(I, a, e);
                       const TileLayer layer = read_layer(a);
                       const bool hasRect = a.contains("rect") && !a["rect"].is_null(),
                                  hasFlood = a.contains("flood") && !a["flood"].is_null();
                       if (hasRect && hasFlood)
                           bad_arg("/rect and /flood are both given",
                                   "Give one: a rectangle to fill, or a start cell to flood from.");
                       if (!hasRect && !hasFlood)
                           bad_arg("Neither /rect nor /flood is given",
                                   "Example: \"rect\": {\"col\": 0, \"row\": 0, \"w\": 4, \"h\": 3} or \"flood\": "
                                   "{\"col\": 2, \"row\": 2}.");
                       const int value = whole(a.contains("value") ? a["value"] : Json(), "/value");
                       const int count = layer == TileLayer::Tiles ? tile_count_of(tm) : 0;
                       if (hasRect) {
                           const EditRect r = read_rect(a["rect"], "/rect");
                           auto res = tilemap_fill_rect(tm, layer, r.col, r.row, r.w, r.h, value, count);
                           if (!res.ok()) throw_error(res.error());
                           return outcome_json(I.world.id_of(e), layer, *res);
                       }
                       const Json& f = a["flood"];
                       if (!f.is_object())
                           bad_arg("/flood is " + describe_json_value(f) + ", not {col, row}",
                                   "Example: {\"col\": 2, \"row\": 2}.");
                       const int col = member(f, "col", "/flood", true), row = member(f, "row", "/flood", true);
                       auto res = tilemap_fill_flood(tm, layer, col, row, value, flag(f, "diagonal"), count);
                       if (!res.ok()) throw_error(res.error());
                       return outcome_json(I.world.id_of(e), layer, *res);
                   });

    I.commands.add(
        {"tilemap.stamp", "Write a block of tiles (or logic values) into a Tilemap, optionally flipped or rotated.",
         "Writes `block` ({w, h, tiles: [w*h values, row 0 first]}) with its top-left corner at (`col`, `row`) of the "
         "Tilemap on "
         "entity `id`. A -1 in the block leaves that cell as it is (as in a rule stamp). The block is first turned "
         "`rotate` degrees "
         "clockwise (0, 90, 180, 270) and then mirrored by `flipX` / `flipY`; on the tiles layer each tile's own flip "
         "bits are "
         "turned with it (a 90 degree turn is transpose + flip), so a rotated stamp looks like the same picture "
         "turned. The "
         "stamped block is h x w for 90 and 270. Cells outside the map are clipped and counted in `outside`. `layer` "
         "is "
         "\"tiles\" (default) or \"logic\" (the block then holds logic values 0..65535; only its layout is turned). "
         "Returns {id, "
         "layer, changed, outside, previous} like tilemap.set_tiles. tilemap.copy returns the `block` shape. RUNNING "
         "world only. "
         "Script form: `entity.tilemap.stamp(col, row, block, options)`. Example: tilemap.stamp "
         "{\"id\":\"map\",\"col\":3,\"row\":2,\"block\":{\"w\":2,\"h\":1,\"tiles\":[7,8]},\"rotate\":90}",
         parse_schema(R"json({"type":"object","required":["id","col","row","block"],"properties":{
               "id":{"type":"string","description":"Id (or name) of the entity that has the Tilemap."},
               "layer":{"type":"string","enum":["tiles","logic"],"description":"\"tiles\" (default) or \"logic\"."},
               "col":{"type":"integer","description":"Column of the block's top-left cell."},
               "row":{"type":"integer","description":"Row of the block's top-left cell."},
               "block":{"type":"object","required":["w","h","tiles"],"description":"The block to write (the shape tilemap.copy returns).","properties":{
                   "w":{"type":"integer","minimum":0,"description":"Width in cells."},"h":{"type":"integer","minimum":0,"description":"Height in cells."},
                   "tiles":{"type":"array","items":{"type":"integer"},"description":"w*h values, row-major, row 0 first; -1 leaves the cell."}}},
               "flipX":{"type":"boolean","description":"Mirror the block left-right after turning it."},
               "flipY":{"type":"boolean","description":"Mirror the block top-bottom after turning it."},
               "rotate":{"type":"integer","enum":[0,90,180,270],"description":"Clockwise turn of the block in degrees (default 0)."}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            Entity e;
            Tilemap& tm = need_tilemap(I, a, e);
            const TileLayer layer = read_layer(a);
            const int col = member(a, "col", "", true), row = member(a, "row", "", true);
            if (!a.contains("block"))
                bad_arg("/block is missing", "Pass {\"w\": 2, \"h\": 2, \"tiles\": [...]} (tilemap.copy returns one).");
            const TileBlock block = read_block(a["block"], "/block");
            int rotate = 0;
            if (a.contains("rotate") && !a["rotate"].is_null()) {
                rotate = whole(a["rotate"], "/rotate");
                if (rotate != 0 && rotate != 90 && rotate != 180 && rotate != 270)
                    bad_arg("/rotate is " + std::to_string(rotate) + ", not 0, 90, 180 or 270",
                            "Turns are clockwise: 0, 90, 180, 270.");
            }
            auto r = tilemap_stamp_block(tm, layer, col, row, block, flag(a, "flipX"), flag(a, "flipY"), rotate,
                                         layer == TileLayer::Tiles ? tile_count_of(tm) : 0);
            if (!r.ok()) throw_error(r.error());
            return outcome_json(I.world.id_of(e), layer, *r);
        });

    I.commands.add(
        {"tilemap.copy", "Read a rectangle of a Tilemap as a block that tilemap.stamp can write elsewhere.",
         "Returns {id, layer, block: {w, h, tiles}} for the cells of `rect` ({col, row, w, h}) of the Tilemap on "
         "entity `id`: "
         "`tiles` has w*h values, row 0 first, with the tile flip bits kept. Cells outside the map read as -1 (tiles) "
         "or 0 (logic). "
         "`layer` is \"tiles\" (default) or \"logic\". Read only. Note that a -1 in a block is left alone when "
         "stamped, so a "
         "copied empty cell does not clear its target. Script form: `entity.tilemap.copy(rect)`. Example: tilemap.copy "
         "{\"id\":\"map\",\"rect\":{\"col\":0,\"row\":0,\"w\":3,\"h\":3}}",
         parse_schema(R"json({"type":"object","required":["id","rect"],"properties":{
               "id":{"type":"string","description":"Id (or name) of the entity that has the Tilemap."},
               "layer":{"type":"string","enum":["tiles","logic"],"description":"\"tiles\" (default) or \"logic\"."},
               "rect":{"type":"object","required":["col","row","w","h"],"description":"The rectangle to read.","properties":{
                   "col":{"type":"integer","description":"Left column."},"row":{"type":"integer","description":"Top row."},
                   "w":{"type":"integer","minimum":0,"description":"Width in cells."},"h":{"type":"integer","minimum":0,"description":"Height in cells."}}}}})json"),
         true, "scene"},
        [&I](const Json& a) {
            Entity e;
            Tilemap& tm = need_tilemap(I, a, e);
            const TileLayer layer = read_layer(a);
            if (!a.contains("rect"))
                bad_arg("/rect is missing", "Example: \"rect\": {\"col\": 0, \"row\": 0, \"w\": 3, \"h\": 3}.");
            const EditRect r = read_rect(a["rect"], "/rect");
            auto res = tilemap_copy_block(tm, layer, r.col, r.row, r.w, r.h);
            if (!res.ok()) throw_error(res.error());
            Json tiles = Json::array();
            for (int v : res->tiles) tiles.push_back(v);
            return Json::object({{"id", I.world.id_of(e)},
                                 {"layer", layer == TileLayer::Tiles ? "tiles" : "logic"},
                                 {"block", Json::object({{"w", res->w}, {"h", res->h}, {"tiles", tiles}})}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"tilemap.set_tiles", capability_sets::changes_state()},
                                                 {"tilemap.fill", capability_sets::changes_state()},
                                                 {"tilemap.stamp", capability_sets::changes_state()},
                                                 {"tilemap.copy", capability_sets::reads()},
                                             });
}

}  // namespace fa
