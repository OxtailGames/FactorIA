// LDtk projects: .ldtk (JSON, https://ldtk.io/json/) and the .ldtkl files of "external levels". One MapModel per level.
// Layers keep what LDtk stores: the tiles it painted (Tiles), the tiles its auto-layer rules computed (AutoLayer, and IntGrid
// layers that have rules), the IntGrid values, the entities with their fields, and the rule groups of the layer definitions.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>

#include "fa/core/strings.h"
#include "fa/scene/tilemap.h"
#include "map_read_common.h"

namespace fa::maps {

using namespace detail;

namespace {

struct LayerDef {
    int uid = -1;
    std::string name;
    std::string type;  // IntGrid | Entities | Tiles | AutoLayer
    int gridSize = 16;
    int tilesetUid = -1;
    int autoSourceUid = -1;
    float parallaxX = 1, parallaxY = 1;
    std::vector<MapIntGridValue> values;
    std::vector<MapAutoRuleGroup> groups;
};

struct Defs {
    std::vector<MapTileset> tilesets;
    std::map<int, LayerDef> layers;
    std::vector<MapEnum> enums;
    int defaultGridSize = 16;
};

Where wh(const std::string& file, const std::string& pointer) { return Where{file, 0, 0, pointer}; }

std::string to_hex_color(const Json* v) {
    if (v && v->is_string()) return normalize_tiled_color(v->get<std::string>());
    return {};
}

PropertyType ldtk_type(const std::string& t, std::string& typeName) {
    typeName.clear();
    if (t == "Int") return PropertyType::Int;
    if (t == "Float") return PropertyType::Float;
    if (t == "Bool") return PropertyType::Bool;
    if (t == "String" || t == "Multilines") return PropertyType::String;
    if (t == "Color") return PropertyType::Color;
    if (t == "FilePath") return PropertyType::File;
    if (t == "EntityRef") return PropertyType::Object;
    if (t == "Point" || t == "Tile") {
        typeName = t;
        return PropertyType::Class;
    }
    if (t.starts_with("LocalEnum.") || t.starts_with("ExternEnum.")) {
        typeName = t.substr(t.find('.') + 1);
        return PropertyType::Enum;
    }
    if (t.starts_with("Array<")) {
        typeName = t.substr(6, t.size() > 7 ? t.size() - 7 : 0);
        return PropertyType::Array;
    }
    typeName = t;
    return PropertyType::String;
}

Result<void> read_fields(Ctx& ctx, const Json& node, const char* key, const std::string& file,
                         const std::string& pointer, MapProperties& out) {
    const Json* list = jfind(node, key);
    if (!list || !list->is_array()) return {};
    std::size_t i = 0;
    for (const Json& f : *list) {
        const Where at = wh(file, std::format("{}/{}/{}", pointer, key, i++));
        if (!f.is_object()) continue;
        if (auto r = ctx.count_properties(1, at); !r.ok()) return r;
        MapProperty p;
        p.name = jstr(f, "__identifier");
        const Json* v = jfind(f, "__value");
        if (v) p.value = *v;
        p.type = ldtk_type(jstr(f, "__type"), p.typeName);
        if (p.type == PropertyType::Color && v) p.value = to_hex_color(v);
        if (p.type == PropertyType::Object && v && v->is_object())
            if (const Json* iid = jfind(*v, "entityIid")) p.value = *iid;
        if (json_depth(p.value, ctx.lim().maxPropertyDepth + 1) > ctx.lim().maxPropertyDepth) {
            ctx.warn(at,
                     std::format("field '{}' nests deeper than {} levels, so it is left out", p.name,
                                 ctx.lim().maxPropertyDepth),
                     "Flatten the field.");
            continue;
        }
        out.push_back(std::move(p));
    }
    return {};
}

std::vector<int> int_list(const Json* v) {
    std::vector<int> out;
    if (v && v->is_array())
        for (const Json& e : *v)
            if (e.is_number()) out.push_back(to_int_clamped(e.get<double>()));
    return out;
}

void read_rule_groups(Ctx& ctx, const Json& def, const std::string& file, const std::string& pointer,
                      std::vector<MapAutoRuleGroup>& out) {
    const Json* groups = jfind(def, "autoRuleGroups");
    if (!groups || !groups->is_array()) return;
    std::size_t gi = 0;
    for (const Json& g : *groups) {
        const std::string gp = std::format("{}/autoRuleGroups/{}", pointer, gi++);
        MapAutoRuleGroup group;
        group.uid = jint(g, "uid");
        group.name = jstr(g, "name");
        group.active = jbool(g, "active", true);
        group.isOptional = jbool(g, "isOptional", false);
        if (const Json* rules = jfind(g, "rules"); rules && rules->is_array()) {
            std::size_t ri = 0;
            for (const Json& r : *rules) {
                const std::string rp = std::format("{}/rules/{}", gp, ri++);
                MapAutoRule rule;
                rule.uid = jint(r, "uid");
                rule.active = jbool(r, "active", true);
                rule.size = jint(r, "size", 1);
                rule.pattern = int_list(jfind(r, "pattern"));
                if (rule.size < 1 || rule.size > 15 ||
                    rule.pattern.size() != std::size_t(rule.size) * std::size_t(rule.size)) {
                    ctx.warn(wh(file, rp),
                             std::format("rule {} has size {} but a pattern of {} values: the rule is left out",
                                         rule.uid, rule.size, rule.pattern.size()),
                             "Open the rule in LDtk and save the project again.");
                    continue;
                }
                if (const Json* rects = jfind(r, "tileRectsIds"); rects && rects->is_array()) {
                    for (const Json& rect : *rects) rule.tileRects.push_back(int_list(&rect));
                } else {
                    for (int id : int_list(jfind(r, "tileIds"))) rule.tileRects.push_back({id});
                }
                rule.tileMode = jstr(r, "tileMode", "Single");
                rule.chance = jnum(r, "chance", 1.0);
                rule.flipX = jbool(r, "flipX");
                rule.flipY = jbool(r, "flipY");
                rule.breakOnMatch = jbool(r, "breakOnMatch", true);
                rule.xModulo = std::max(1, jint(r, "xModulo", 1));
                rule.yModulo = std::max(1, jint(r, "yModulo", 1));
                rule.xOffset = jint(r, "xOffset");
                rule.yOffset = jint(r, "yOffset");
                rule.tileXOffset = jint(r, "tileXOffset");
                rule.tileYOffset = jint(r, "tileYOffset");
                rule.tileRandomXMin = jint(r, "tileRandomXMin");
                rule.tileRandomXMax = jint(r, "tileRandomXMax");
                rule.tileRandomYMin = jint(r, "tileRandomYMin");
                rule.tileRandomYMax = jint(r, "tileRandomYMax");
                rule.pivotX = jnum(r, "pivotX");
                rule.pivotY = jnum(r, "pivotY");
                rule.checker = jstr(r, "checker", "None");
                if (const Json* oob = jfind(r, "outOfBoundsValue"); oob && oob->is_number()) {
                    rule.hasOutOfBoundsValue = true;
                    rule.outOfBoundsValue = to_int_clamped(oob->get<double>());
                }
                rule.perlinActive = jbool(r, "perlinActive");
                rule.perlinSeed = jnum(r, "perlinSeed");
                rule.perlinScale = jnum(r, "perlinScale", 0.2);
                rule.perlinOctaves = jint(r, "perlinOctaves", 2);
                group.rules.push_back(std::move(rule));
            }
        }
        out.push_back(std::move(group));
    }
}

Result<void> read_defs(Ctx& ctx, const Json& root, const std::string& file, Defs& defs) {
    defs.defaultGridSize = std::clamp(jint(root, "defaultGridSize", 16), 1, 65536);
    const Json* d = jfind(root, "defs");
    if (!d || !d->is_object()) return {};
    // tilesets
    if (const Json* tilesets = jfind(*d, "tilesets"); tilesets && tilesets->is_array()) {
        if (static_cast<int>(tilesets->size()) > ctx.lim().maxTilesets)
            return ctx.error(wh(file, "/defs/tilesets"),
                             std::format("{} tilesets, over the limit of {}", tilesets->size(), ctx.lim().maxTilesets),
                             "Merge tilesets in LDtk.");
        std::int64_t nextGid = 1;
        std::size_t i = 0;
        for (const Json& t : *tilesets) {
            const std::string ptr = std::format("/defs/tilesets/{}", i++);
            const Where at = wh(file, ptr);
            MapTileset ts;
            ts.uid = jint(t, "uid", -1);
            ts.name = jstr(t, "identifier");
            ts.tileWidth = ts.tileHeight = jint(t, "tileGridSize", 16);
            ts.spacing = std::clamp(jint(t, "spacing"), 0, 65536);
            ts.margin = std::clamp(jint(t, "padding"), 0, 65536);
            ts.imageWidth = jint(t, "pxWid");
            ts.imageHeight = jint(t, "pxHei");
            if (ts.tileWidth < 1 || ts.tileWidth > 65536 || ts.imageWidth < 0 || ts.imageHeight < 0 ||
                ts.imageWidth > 1000000 || ts.imageHeight > 1000000)
                return ctx.error(at,
                                 std::format("tileset '{}' has the grid size {} and the picture size {} x {}", ts.name,
                                             ts.tileWidth, ts.imageWidth, ts.imageHeight),
                                 "Check the tileset in LDtk.");
            ts.columns = jint(t, "__cWid", 0);
            const int rows = jint(t, "__cHei", 0);
            if (ts.columns <= 0)
                ts.columns = static_cast<int>(
                    std::max<std::int64_t>(0, (std::int64_t(ts.imageWidth) - 2 * std::int64_t(ts.margin) + ts.spacing) /
                                                  (std::int64_t(ts.tileWidth) + ts.spacing)));
            const int rowCount =
                rows > 0 ? rows
                         : static_cast<int>(std::max<std::int64_t>(
                               0, (std::int64_t(ts.imageHeight) - 2 * std::int64_t(ts.margin) + ts.spacing) /
                                      (std::int64_t(ts.tileHeight) + ts.spacing)));
            const std::int64_t count = std::int64_t(ts.columns) * rowCount;
            if (count > ctx.lim().maxTileCount)
                return ctx.error(at,
                                 std::format("tileset '{}' has {} tiles, over the limit of {}", ts.name, count,
                                             ctx.lim().maxTileCount),
                                 "Use a smaller tileset picture.");
            ts.tileCount = static_cast<int>(count);
            if (const Json* rel = jfind(t, "relPath"); rel && rel->is_string())
                ts.imagePath = ctx.resolve(file, rel->get<std::string>(), at, "the tileset picture");
            else
                ctx.warn(at, std::format("tileset '{}' has no picture file (it uses an LDtk internal atlas)", ts.name),
                         "Pick a picture file for the tileset in LDtk.");
            if (nextGid + ts.tileCount >= kTileIndexMask)
                return ctx.error(at, "the tilesets hold too many tiles together", "Use smaller tilesets.");
            ts.firstGid = static_cast<int>(nextGid);
            nextGid += ts.tileCount;
            std::map<int, MapTile> tiles;
            auto tileOf = [&](int id) -> MapTile* {
                if (id < 0 || id >= ts.tileCount) {
                    ctx.warn(at,
                             std::format("tileset '{}' mentions tile {}, outside its {} tiles: ignored", ts.name, id,
                                         ts.tileCount),
                             "Open the tileset in LDtk and save again.");
                    return nullptr;
                }
                MapTile& m = tiles[id];
                m.id = id;
                return &m;
            };
            if (const Json* cd = jfind(t, "customData"); cd && cd->is_array())
                for (const Json& e : *cd)
                    if (MapTile* tile = tileOf(jint(e, "tileId", -1))) {
                        if (auto r = ctx.count_properties(1, at); !r.ok()) return r;
                        tile->properties.push_back({"customData", PropertyType::String, jstr(e, "data"), {}});
                    }
            if (const Json* et = jfind(t, "enumTags"); et && et->is_array())
                for (const Json& e : *et) {
                    const std::string tag = jstr(e, "enumValueId");
                    for (int id : int_list(jfind(e, "tileIds")))
                        if (MapTile* tile = tileOf(id)) tile->tags.push_back(tag);
                }
            for (auto& kv : tiles) ts.tiles.push_back(std::move(kv.second));
            defs.tilesets.push_back(std::move(ts));
        }
    }
    // layers
    if (const Json* layers = jfind(*d, "layers"); layers && layers->is_array()) {
        std::size_t i = 0;
        for (const Json& l : *layers) {
            const std::string ptr = std::format("/defs/layers/{}", i++);
            LayerDef def;
            def.uid = jint(l, "uid", -1);
            def.name = jstr(l, "identifier");
            def.type = jstr(l, "type");
            def.gridSize = std::clamp(jint(l, "gridSize", defs.defaultGridSize), 1, 65536);
            def.tilesetUid = jint(l, "tilesetDefUid", -1);
            def.autoSourceUid = jint(l, "autoSourceLayerDefUid", -1);
            def.parallaxX = static_cast<float>(jnum(l, "parallaxFactorX", 0));
            def.parallaxY = static_cast<float>(jnum(l, "parallaxFactorY", 0));
            // LDtk's parallax factor is a shift (0 = fixed to the world); 1 - factor is the scroll speed ratio of a camera
            def.parallaxX = 1.0f - def.parallaxX;
            def.parallaxY = 1.0f - def.parallaxY;
            if (const Json* vals = jfind(l, "intGridValues"); vals && vals->is_array())
                for (const Json& v : *vals)
                    def.values.push_back({jint(v, "value"), jstr(v, "identifier"), to_hex_color(jfind(v, "color"))});
            read_rule_groups(ctx, l, file, ptr, def.groups);
            defs.layers[def.uid] = std::move(def);
        }
    }
    // enums
    for (const char* key : {"enums", "externalEnums"})
        if (const Json* enums = jfind(*d, key); enums && enums->is_array())
            for (const Json& e : *enums) {
                MapEnum en;
                en.name = jstr(e, "identifier");
                if (const Json* vals = jfind(e, "values"); vals && vals->is_array())
                    for (const Json& v : *vals) en.values.push_back(jstr(v, "id"));
                defs.enums.push_back(std::move(en));
            }
    return {};
}

const MapTileset* find_tileset(const Defs& defs, int uid) {
    for (const MapTileset& t : defs.tilesets)
        if (t.uid == uid) return &t;
    return nullptr;
}

// Writes the tiles of `list` ("gridTiles" or "autoLayerTiles") into `grid`.
void fill_tiles(Ctx& ctx, const Json* list, const MapTileset* ts, int cols, int rows, int grid, const std::string& file,
                const std::string& pointer, const std::string& layerName, std::vector<std::int32_t>& out) {
    if (!list || !list->is_array() || list->empty()) return;
    if (!ts) {
        ctx.warn(wh(file, pointer), std::format("layer '{}' has tiles but no tileset: they are left out", layerName),
                 "Pick a tileset for the layer in LDtk.");
        return;
    }
    if (out.empty()) out.assign(std::size_t(cols) * std::size_t(rows), 0);
    std::size_t outside = 0, stacked = 0, badId = 0;
    for (const Json& t : *list) {
        const Json* px = jfind(t, "px");
        if (!px || !px->is_array() || px->size() < 2 || !(*px)[0].is_number() || !(*px)[1].is_number()) {
            ++outside;
            continue;
        }
        const double x = (*px)[0].get<double>(), y = (*px)[1].get<double>();
        const double col = std::floor(x / grid), row = std::floor(y / grid);
        const int id = jint(t, "t", -1);
        if (!(col >= 0 && col < cols && row >= 0 && row < rows)) {
            ++outside;
            continue;
        }
        if (id < 0 || id >= ts->tileCount) {
            ++badId;
            continue;
        }
        const int f = jint(t, "f");
        std::int32_t v = ts->firstGid + id;
        if (f & 1) v |= kTileFlipX;
        if (f & 2) v |= kTileFlipY;
        std::int32_t& cell = out[std::size_t(row) * std::size_t(cols) + std::size_t(col)];
        if (cell != 0) ++stacked;
        cell = v;
    }
    if (outside)
        ctx.warn(wh(file, pointer),
                 std::format("layer '{}': {} tiles lie outside the layer and are left out", layerName, outside),
                 "Check the layer size in LDtk.");
    if (badId)
        ctx.warn(wh(file, pointer),
                 std::format("layer '{}': {} tiles name a tile outside tileset '{}' and are left out", layerName, badId,
                             ts->name),
                 "Check the tileset in LDtk.");
    if (stacked)
        ctx.warn(wh(file, pointer),
                 std::format("layer '{}': {} cells hold more than one tile; only the topmost is kept (the model has "
                             "one tile per cell)",
                             layerName, stacked),
                 "Split stacked tiles over several layers in LDtk.");
}

Result<void> read_level(Ctx& ctx, MapModel& m, const Defs& defs, const Json& level, const std::string& file,
                        const std::string& pointer) {
    const Where at = wh(file, pointer);
    m.name = jstr(level, "identifier");
    m.levelIid = jstr(level, "iid");
    m.levelUid = jint(level, "uid", -1);
    m.worldX = jint(level, "worldX");
    m.worldY = jint(level, "worldY");
    m.pixelWidth = jint(level, "pxWid");
    m.pixelHeight = jint(level, "pxHei");
    m.backgroundColor = to_hex_color(jfind(level, "__bgColor"));
    if (m.pixelWidth < 1 || m.pixelHeight < 1 || m.pixelWidth > ctx.lim().maxSide * 256 ||
        m.pixelHeight > ctx.lim().maxSide * 256)
        return ctx.error(
            at,
            std::format("level '{}' is {} x {} pixels, which is not a valid size", m.name, m.pixelWidth, m.pixelHeight),
            "Resize the level in LDtk.");
    if (auto r = read_fields(ctx, level, "fieldInstances", file, pointer, m.properties); !r.ok()) return r;
    const Json* instances = jfind(level, "layerInstances");
    if (!instances || !instances->is_array()) {
        ctx.warn(at, std::format("level '{}' has no layers", m.name),
                 "Save the project again in LDtk (with its external level files next to it).");
        return {};
    }
    if (static_cast<std::uint64_t>(instances->size()) > ctx.options().limits.maxLayers)
        return ctx.error(at,
                         std::format("level '{}' has {} layers, over the limit of {}", m.name, instances->size(),
                                     ctx.options().limits.maxLayers),
                         "Remove layers in LDtk.");
    m.tileWidth = m.tileHeight = 0;
    // LDtk lists the topmost layer first; the model is bottom first.
    for (std::size_t k = instances->size(); k-- > 0;) {
        const Json& li = (*instances)[k];
        const std::string ptr = std::format("{}/layerInstances/{}", pointer, k);
        const Where lat = wh(file, ptr);
        if (!li.is_object()) continue;
        MapLayer layer;
        const std::string type = jstr(li, "__type");
        layer.name = jstr(li, "__identifier");
        layer.id = jint(li, "layerDefUid", -1);
        layer.visible = jbool(li, "visible", true);
        layer.opacity = static_cast<float>(jnum(li, "__opacity", 1.0));
        layer.offsetX = static_cast<float>(jnum(li, "__pxTotalOffsetX", jnum(li, "pxOffsetX")));
        layer.offsetY = static_cast<float>(jnum(li, "__pxTotalOffsetY", jnum(li, "pxOffsetY")));
        layer.seed = jint(li, "seed");
        const int grid = std::clamp(jint(li, "__gridSize", defs.defaultGridSize), 1, 65536);
        layer.cellWidth = layer.cellHeight = grid;
        const LayerDef* def = nullptr;
        if (auto it = defs.layers.find(jint(li, "layerDefUid", -1)); it != defs.layers.end()) def = &it->second;
        if (def) {
            layer.parallaxX = def->parallaxX;
            layer.parallaxY = def->parallaxY;
        }
        const int cols = jint(li, "__cWid"), rows = jint(li, "__cHei");
        if (type == "Entities") {
            layer.kind = LayerKind::Objects;
            if (const Json* ents = jfind(li, "entityInstances"); ents && ents->is_array()) {
                if (auto r = ctx.count_objects(ents->size(), lat); !r.ok()) return r;
                std::size_t ei = 0;
                for (const Json& e : *ents) {
                    const std::string ep = std::format("{}/entityInstances/{}", ptr, ei);
                    MapObject o;
                    o.id = static_cast<int>(++ei);
                    o.iid = jstr(e, "iid");
                    o.type = jstr(e, "__identifier");
                    o.name = o.type;
                    o.width = static_cast<float>(jnum(e, "width"));
                    o.height = static_cast<float>(jnum(e, "height"));
                    if (const Json* px = jfind(e, "px"); px && px->is_array() && px->size() >= 2) {
                        o.x = static_cast<float>(px->at(0).is_number() ? px->at(0).get<double>() : 0.0);
                        o.y = static_cast<float>(px->at(1).is_number() ? px->at(1).get<double>() : 0.0);
                    }
                    if (const Json* pv = jfind(e, "__pivot"); pv && pv->is_array() && pv->size() >= 2) {
                        o.pivotX = static_cast<float>(pv->at(0).is_number() ? pv->at(0).get<double>() : 0.0);
                        o.pivotY = static_cast<float>(pv->at(1).is_number() ? pv->at(1).get<double>() : 0.0);
                    }
                    o.color = to_hex_color(jfind(e, "__smartColor"));
                    if (const Json* tags = jfind(e, "__tags"); tags && tags->is_array())
                        for (const Json& t : *tags)
                            if (t.is_string()) o.tags.push_back(t.get<std::string>());
                    if (const Json* tile = jfind(e, "__tile"); tile && tile->is_object()) {
                        o.tileTilesetUid = jint(*tile, "tilesetUid", -1);
                        o.tileRectX = jint(*tile, "x");
                        o.tileRectY = jint(*tile, "y");
                        o.tileRectW = jint(*tile, "w");
                        o.tileRectH = jint(*tile, "h");
                    }
                    if (auto r = read_fields(ctx, e, "fieldInstances", file, ep, o.properties); !r.ok()) return r;
                    layer.objects.push_back(std::move(o));
                }
            }
        } else if (type == "IntGrid" || type == "AutoLayer" || type == "Tiles") {
            if (cols < 1 || rows < 1 || cols > ctx.lim().maxSide || rows > ctx.lim().maxSide ||
                std::uint64_t(cols) * std::uint64_t(rows) > ctx.lim().maxLayerCells)
                return ctx.error(lat,
                                 std::format("layer '{}' is {} x {} cells, outside the limits ({} per side, {} cells)",
                                             layer.name, cols, rows, ctx.lim().maxSide, ctx.lim().maxLayerCells),
                                 "Split the level in LDtk.");
            if (auto r = ctx.count_cells(std::uint64_t(cols) * std::uint64_t(rows), lat); !r.ok()) return r;
            layer.width = cols;
            layer.height = rows;
            if (m.tileWidth == 0) m.tileWidth = m.tileHeight = grid;
            int tsUid = jint(li, "overrideTilesetUid", -1);
            if (tsUid < 0) tsUid = jint(li, "__tilesetDefUid", -1);
            if (tsUid < 0 && def) tsUid = def->tilesetUid;
            layer.tilesetUid = tsUid;
            const MapTileset* ts = tsUid >= 0 ? find_tileset(defs, tsUid) : nullptr;
            if (tsUid >= 0 && !ts)
                ctx.warn(
                    lat,
                    std::format("layer '{}' names tileset uid {} that the project does not define", layer.name, tsUid),
                    "Save the project again in LDtk.");
            if (type == "IntGrid") {
                layer.kind = LayerKind::IntGrid;
                const Json* csv = jfind(li, "intGridCsv");
                if (csv && csv->is_array() && !csv->empty()) {
                    if (csv->size() != std::size_t(cols) * std::size_t(rows))
                        return ctx.error(wh(file, ptr + "/intGridCsv"),
                                         std::format("the IntGrid has {} values, but the layer is {} x {} = {}",
                                                     csv->size(), cols, rows, std::size_t(cols) * std::size_t(rows)),
                                         "Save the project again in LDtk.");
                    layer.intGrid.reserve(csv->size());
                    for (const Json& v : *csv)
                        layer.intGrid.push_back(v.is_number() ? to_int_clamped(v.get<double>()) : 0);
                }  // no values stored: the grid stays empty, which means every cell is 0
                if (def) layer.intGridValues = def->values;
                if (def && !def->groups.empty()) {
                    layer.ruleGroups = def->groups;
                    layer.autoSource = layer.name;
                }
                fill_tiles(ctx, jfind(li, "autoLayerTiles"), ts, cols, rows, grid, file, ptr + "/autoLayerTiles",
                           layer.name, layer.tiles);
            } else {
                layer.kind = LayerKind::Tiles;
                if (type == "AutoLayer") {
                    if (def) {
                        layer.ruleGroups = def->groups;
                        auto src = defs.layers.find(def->autoSourceUid);
                        if (src != defs.layers.end())
                            layer.autoSource = src->second.name;
                        else
                            ctx.warn(lat, std::format("auto layer '{}' has no source IntGrid layer", layer.name),
                                     "Pick a source layer in LDtk.");
                    }
                    fill_tiles(ctx, jfind(li, "autoLayerTiles"), ts, cols, rows, grid, file, ptr + "/autoLayerTiles",
                               layer.name, layer.tiles);
                } else {
                    fill_tiles(ctx, jfind(li, "gridTiles"), ts, cols, rows, grid, file, ptr + "/gridTiles", layer.name,
                               layer.tiles);
                }
            }
        } else {
            ctx.warn(lat, std::format("layer '{}' has the unknown type '{}': it is skipped", layer.name, type),
                     "Known types: IntGrid, Entities, Tiles, AutoLayer.");
            continue;
        }
        m.layers.push_back(std::move(layer));
    }
    if (m.tileWidth == 0) m.tileWidth = m.tileHeight = defs.defaultGridSize;
    m.width = (m.pixelWidth + m.tileWidth - 1) / m.tileWidth;
    m.height = (m.pixelHeight + m.tileHeight - 1) / m.tileHeight;
    return {};
}

}  // namespace

Result<std::vector<MapModel>> read_ldtk_project(std::string_view pathIn, const MapReadOptions& options) {
    const std::string path = normalize_path(pathIn);
    MapModel proj;
    proj.file = path;
    proj.format = "ldtk";
    Budget budget;
    Ctx pctx(options, proj, path);
    pctx.share_budget(&budget);
    auto text = pctx.read(path, wh(path, ""));
    if (!text.ok()) return text.error();
    auto parsed = parse_json(*text, path);
    if (!parsed.ok()) return parsed.error();
    text = std::string();
    const Json& root = *parsed;
    if (!root.is_object() || !root.contains("jsonVersion"))
        return pctx.error(wh(path, ""), "this is not an LDtk project (no \"jsonVersion\")",
                          "Open the .ldtk file in LDtk and save it, or pick the right file.");
    Defs defs;
    if (auto r = read_defs(pctx, root, path, defs); !r.ok()) return r.error();

    struct LevelRef {
        const Json* json;
        std::string pointer;
    };
    std::vector<LevelRef> refs;
    if (const Json* lv = jfind(root, "levels"); lv && lv->is_array()) {
        std::size_t i = 0;
        for (const Json& l : *lv) refs.push_back({&l, std::format("/levels/{}", i++)});
    }
    if (const Json* ws = jfind(root, "worlds"); ws && ws->is_array()) {
        std::size_t wi = 0;
        for (const Json& w : *ws) {
            if (const Json* lv = jfind(w, "levels"); lv && lv->is_array()) {
                std::size_t i = 0;
                for (const Json& l : *lv) refs.push_back({&l, std::format("/worlds/{}/levels/{}", wi, i++)});
            }
            ++wi;
        }
    }
    if (refs.empty()) return pctx.error(wh(path, ""), "the project has no levels", "Add a level in LDtk.");

    std::vector<std::string> names;
    for (const LevelRef& r : refs) names.push_back(jstr(*r.json, "identifier"));
    for (const std::string& want : options.levels) {
        bool found = false;
        for (const LevelRef& r : refs)
            if (jstr(*r.json, "identifier") == want || jstr(*r.json, "iid") == want) found = true;
        if (!found)
            return pctx.error(wh(path, ""), std::format("the project has no level '{}'", want),
                              did_you_mean(want, names));
    }

    std::vector<MapModel> out;
    for (const LevelRef& r : refs) {
        const std::string id = jstr(*r.json, "identifier"), iid = jstr(*r.json, "iid");
        if (!options.levels.empty() &&
            std::find(options.levels.begin(), options.levels.end(), id) == options.levels.end() &&
            std::find(options.levels.begin(), options.levels.end(), iid) == options.levels.end())
            continue;
        MapModel m;
        m.file = path;
        m.format = "ldtk";
        m.enums = defs.enums;
        m.warnings = proj.warnings;
        Ctx ctx(options, m, path);
        ctx.share_budget(&budget);
        {
            std::uint64_t entries = defs.tilesets.size() + defs.enums.size();
            for (const MapTileset& t : defs.tilesets) entries += t.tiles.size();
            if (auto c = ctx.count_copies(entries, wh(path, r.pointer)); !c.ok()) return c.error();
        }
        m.tilesets = defs.tilesets;
        const Json* level = r.json;
        std::string levelFile = path, pointer = r.pointer;
        Json external;
        if (!level->contains("layerInstances") || (*level)["layerInstances"].is_null()) {
            if (const Json* rel = jfind(*level, "externalRelPath"); rel && rel->is_string()) {
                const Where at = wh(path, r.pointer + "/externalRelPath");
                const std::string ext = ctx.resolve(path, rel->get<std::string>(), at, "the external level file");
                if (ext.empty())
                    return ctx.error(at, "the external level file of '" + id + "' cannot be used",
                                     "Keep the .ldtkl files inside the project, next to the .ldtk file.");
                auto t = ctx.read(ext, at);
                if (!t.ok()) return t.error();
                auto j = parse_json(*t, ext);
                if (!j.ok()) return j.error();
                external = std::move(*j);
                level = &external;
                levelFile = ext;
                pointer.clear();
            }
        }
        if (auto rr = read_level(ctx, m, defs, *level, levelFile, pointer); !rr.ok()) return rr.error();
        if (auto rr = finish_model(ctx); !rr.ok()) return rr.error();
        out.push_back(std::move(m));
    }
    return out;
}

}  // namespace fa::maps
