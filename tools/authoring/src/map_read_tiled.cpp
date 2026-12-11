// Tiled maps: .tmx (XML) and .tmj (JSON), tilesets .tsx / .tsj, object templates .tx / .tj. The XML forms are converted to the
// shape of Tiled's JSON format first (https://doc.mapeditor.org/en/stable/reference/json-map-format/ and the TMX reference),
// so one reader handles both. A converted XML node keeps its line in "_line" / "_col", which messages use instead of a JSON
// pointer.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <map>
#include <memory>
#include <optional>
#include <unordered_map>

#include "fa/core/compress.h"
#include "fa/core/strings.h"
#include "fa/scene/tilemap.h"
#include "map_read_common.h"
#include "xml_reader.h"

namespace fa::maps {

using namespace detail;

namespace {

// ---- XML -> Tiled JSON ------------------------------------------------------------------------------------------

bool in_list(std::string_view key, std::initializer_list<std::string_view> list) {
    return std::find(list.begin(), list.end(), key) != list.end();
}

bool parse_double(const std::string& s, double& out) {
    if (s.empty()) return false;
    char* end = nullptr;
    out = std::strtod(s.c_str(), &end);
    return end == s.c_str() + s.size() && std::isfinite(out);
}

Json number_json(double d) {
    return d == std::floor(d) && std::fabs(d) < 9e15 ? Json(static_cast<std::int64_t>(d)) : Json(d);
}

Json attr_value(std::string_view key, const std::string& value) {
    static constexpr std::initializer_list<std::string_view> numeric = {
        "width",       "height",       "tilewidth",   "tileheight", "tilecount", "columns",
        "margin",      "spacing",      "firstgid",    "id",         "x",         "y",
        "rotation",    "opacity",      "offsetx",     "offsety",    "parallaxx", "parallaxy",
        "gid",         "nextobjectid", "nextlayerid", "startx",     "starty",    "hexsidelength",
        "probability", "tileid",       "duration",    "pixelsize"};
    static constexpr std::initializer_list<std::string_view> boolean = {"visible",   "infinite",  "locked", "repeatx",
                                                                        "repeaty",   "wrap",      "bold",   "italic",
                                                                        "underline", "strikeout", "kerning"};
    if (in_list(key, numeric)) {
        double d = 0;
        if (parse_double(value, d)) return number_json(d);
    } else if (in_list(key, boolean)) {
        return value == "1" || value == "true";
    }
    return value;
}

Json attrs_to_json(const XmlNode& n) {
    Json o = Json::object();
    o["_line"] = n.line;
    o["_col"] = n.column;
    for (const auto& a : n.attrs) o[a.first] = attr_value(a.first, a.second);
    return o;
}

const XmlNode* child_named(const XmlNode& n, std::string_view name) {
    for (const auto& c : n.children)
        if (c->name == name) return c.get();
    return nullptr;
}

Json convert_properties(const XmlNode& props, int depth);

Json convert_property_value(const XmlNode& p, const std::string& type, int depth) {
    if (type == "class") {
        Json members = Json::object();
        if (const XmlNode* sub = child_named(p, "properties"); sub && depth < 64)
            for (const auto& m : convert_properties(*sub, depth + 1))
                members[m.value("name", std::string())] = m.value("value", Json());
        return members;
    }
    const std::string* attr = p.attr("value");
    const std::string& raw = attr ? *attr : p.text;
    if (type == "int" || type == "float" || type == "object") {
        double d = 0;
        if (parse_double(raw, d)) return number_json(d);
        return type == "float" ? Json(0.0) : Json(0);
    }
    if (type == "bool") return raw == "true" || raw == "1";
    return raw;
}

Json convert_properties(const XmlNode& props, int depth) {
    Json list = Json::array();
    for (const auto& c : props.children) {
        if (c->name != "property") continue;
        Json p = Json::object();
        p["_line"] = c->line;
        p["_col"] = c->column;
        const std::string* name = c->attr("name");
        const std::string* type = c->attr("type");
        const std::string* propType = c->attr("propertytype");
        if (name) p["name"] = *name;
        const std::string t = type ? *type : "string";
        p["type"] = t;
        if (propType) p["propertytype"] = *propType;
        p["value"] = convert_property_value(*c, t, depth);
        list.push_back(std::move(p));
    }
    return list;
}

bool is_blank(char c) { return c == ' ' || c == '\n' || c == '\t' || c == '\r'; }

Json convert_points(const std::string& points) {
    Json out = Json::array();
    std::size_t i = 0;
    while (i < points.size()) {
        while (i < points.size() && is_blank(points[i])) ++i;
        if (i >= points.size()) break;
        std::size_t end = i;
        while (end < points.size() && !is_blank(points[end])) ++end;
        const std::string pair = points.substr(i, end - i);
        const std::size_t comma = pair.find(',');
        double x = 0, y = 0;
        if (comma != std::string::npos) {
            parse_double(pair.substr(0, comma), x);
            parse_double(pair.substr(comma + 1), y);
        }
        Json p = Json::object();
        p["x"] = x;
        p["y"] = y;
        out.push_back(std::move(p));
        i = end;
    }
    return out;
}

Json convert_object(const XmlNode& n, int depth) {
    Json o = attrs_to_json(n);
    for (const auto& c : n.children) {
        if (c->name == "properties")
            o["properties"] = convert_properties(*c, depth);
        else if (c->name == "ellipse")
            o["ellipse"] = true;
        else if (c->name == "point")
            o["point"] = true;
        else if (c->name == "polygon")
            o["polygon"] = convert_points(c->attr("points") ? *c->attr("points") : std::string());
        else if (c->name == "polyline")
            o["polyline"] = convert_points(c->attr("points") ? *c->attr("points") : std::string());
        else if (c->name == "text") {
            Json t = attrs_to_json(*c);
            t["text"] = c->text;
            o["text"] = std::move(t);
        }
    }
    return o;
}

Json convert_objects_of(const XmlNode& group, int depth) {
    Json list = Json::array();
    for (const auto& c : group.children)
        if (c->name == "object") list.push_back(convert_object(*c, depth));
    return list;
}

// The text (or the <tile gid> list) of a <data> or <chunk> element.
Json data_of(const XmlNode& holder) {
    bool hasTiles = false;
    Json gids = Json::array();
    for (const auto& t : holder.children)
        if (t->name == "tile") {
            hasTiles = true;
            const std::string* g = t->attr("gid");
            double d = 0;
            if (g) parse_double(*g, d);
            if (!(d >= 0)) d = 0;
            if (d > 4294967295.0) d = 4294967295.0;
            gids.push_back(static_cast<std::int64_t>(d));
        }
    if (hasTiles) return gids;
    return holder.text;
}

void convert_data(const XmlNode& data, Json& layer) {
    if (const std::string* enc = data.attr("encoding")) layer["encoding"] = *enc;
    if (const std::string* comp = data.attr("compression")) layer["compression"] = *comp;
    if (child_named(data, "chunk")) {
        Json chunks = Json::array();
        for (const auto& c : data.children)
            if (c->name == "chunk") {
                Json ch = attrs_to_json(*c);
                ch["data"] = data_of(*c);
                chunks.push_back(std::move(ch));
            }
        layer["chunks"] = std::move(chunks);
        return;
    }
    layer["data"] = data_of(data);
}

Json convert_layers(const XmlNode& parent, int depth);

Json convert_layer(const XmlNode& n, const char* type, int depth) {
    Json l = attrs_to_json(n);
    l["type"] = type;
    for (const auto& c : n.children) {
        if (c->name == "properties")
            l["properties"] = convert_properties(*c, depth);
        else if (c->name == "data")
            convert_data(*c, l);
        else if (c->name == "image") {
            if (c->attr("source")) l["image"] = *c->attr("source");
            if (c->attr("trans")) l["transparentcolor"] = "#" + *c->attr("trans");
        }
    }
    if (std::string_view(type) == "objectgroup") l["objects"] = convert_objects_of(n, depth);
    if (std::string_view(type) == "group") l["layers"] = convert_layers(n, depth + 1);
    return l;
}

Json convert_layers(const XmlNode& parent, int depth) {
    Json layers = Json::array();
    if (depth > 64) return layers;
    for (const auto& c : parent.children) {
        if (c->name == "layer")
            layers.push_back(convert_layer(*c, "tilelayer", depth));
        else if (c->name == "objectgroup")
            layers.push_back(convert_layer(*c, "objectgroup", depth));
        else if (c->name == "imagelayer")
            layers.push_back(convert_layer(*c, "imagelayer", depth));
        else if (c->name == "group")
            layers.push_back(convert_layer(*c, "group", depth));
    }
    return layers;
}

Json convert_tileset(const XmlNode& n, int depth) {
    Json t = attrs_to_json(n);
    Json tiles = Json::array();
    for (const auto& c : n.children) {
        if (c->name == "properties")
            t["properties"] = convert_properties(*c, depth);
        else if (c->name == "image") {
            if (c->attr("source")) t["image"] = *c->attr("source");
            if (c->attr("width")) t["imagewidth"] = attr_value("width", *c->attr("width"));
            if (c->attr("height")) t["imageheight"] = attr_value("height", *c->attr("height"));
            if (c->attr("trans")) t["transparentcolor"] = "#" + *c->attr("trans");
        } else if (c->name == "tileoffset") {
            t["tileoffset"] = attrs_to_json(*c);
        } else if (c->name == "tile") {
            Json tile = attrs_to_json(*c);
            for (const auto& d : c->children) {
                if (d->name == "properties")
                    tile["properties"] = convert_properties(*d, depth);
                else if (d->name == "image") {
                    if (d->attr("source")) tile["image"] = *d->attr("source");
                    if (d->attr("width")) tile["imagewidth"] = attr_value("width", *d->attr("width"));
                    if (d->attr("height")) tile["imageheight"] = attr_value("height", *d->attr("height"));
                } else if (d->name == "animation") {
                    Json frames = Json::array();
                    for (const auto& f : d->children)
                        if (f->name == "frame") frames.push_back(attrs_to_json(*f));
                    tile["animation"] = std::move(frames);
                } else if (d->name == "objectgroup") {
                    Json og = attrs_to_json(*d);
                    og["objects"] = convert_objects_of(*d, depth);
                    tile["objectgroup"] = std::move(og);
                }
            }
            tiles.push_back(std::move(tile));
        }
    }
    if (!tiles.empty()) t["tiles"] = std::move(tiles);
    return t;
}

Json convert_map(const XmlNode& n) {
    Json m = attrs_to_json(n);
    Json tilesets = Json::array();
    for (const auto& c : n.children) {
        if (c->name == "properties")
            m["properties"] = convert_properties(*c, 0);
        else if (c->name == "tileset")
            tilesets.push_back(convert_tileset(*c, 0));
    }
    m["tilesets"] = std::move(tilesets);
    m["layers"] = convert_layers(n, 0);
    return m;
}

Json convert_template(const XmlNode& n) {
    Json t = attrs_to_json(n);
    for (const auto& c : n.children) {
        if (c->name == "tileset")
            t["tileset"] = convert_tileset(*c, 0);
        else if (c->name == "object")
            t["object"] = convert_object(*c, 0);
    }
    return t;
}

// ---- The reader ---------------------------------------------------------------------------------------------------

struct PendingChunk {
    std::size_t layer;  // index in model.layers
    int x, y, w, h;
    std::vector<std::int32_t> tiles;
};

struct GroupState {
    float offsetX = 0, offsetY = 0, opacity = 1, parallaxX = 1, parallaxY = 1;
    bool visible = true, locked = false;
    std::string path;
};

Where at_node(const std::string& file, const Json& node, const std::string& pointer) {
    Where w;
    w.file = file;
    if (node.is_object() && node.contains("_line")) {
        w.line = jint(node, "_line");
        w.column = jint(node, "_col");
    } else {
        w.pointer = pointer;
    }
    return w;
}

std::uint32_t to_u32(double v) {
    if (!(v > 0)) return 0;
    if (v >= 4294967295.0) return 0xFFFFFFFFu;
    return static_cast<std::uint32_t>(v);
}

class TiledReader {
public:
    TiledReader(Ctx& ctx, MapModel& m) : ctx_(ctx), m_(m) {}

    Result<void> run(const Json& root, const std::string& file) {
        const Where at = at_node(file, root, "");
        if (!root.is_object() || !(root.contains("layers") || root.contains("tilewidth")))
            return ctx_.error(at, "this is not a Tiled map (no \"layers\" or \"tilewidth\")",
                              "Export the map from Tiled as .tmj or save it as .tmx.");
        if (auto r = read_header(root, at); !r.ok()) return r;
        if (const Json* ts = jfind(root, "tilesets"); ts && ts->is_array()) {
            if (static_cast<int>(ts->size()) > ctx_.lim().maxTilesets)
                return ctx_.error(at_node(file, root, "/tilesets"),
                                  std::format("{} tilesets, over the limit of {}", ts->size(), ctx_.lim().maxTilesets),
                                  "Merge tilesets in Tiled.");
            std::size_t i = 0;
            for (const Json& t : *ts)
                if (auto r = read_tileset_ref(t, file, std::format("/tilesets/{}", i++)); !r.ok()) return r;
        }
        if (const Json* layers = jfind(root, "layers"); layers && layers->is_array())
            if (auto r = read_layers(*layers, file, "/layers", GroupState{}, 0); !r.ok()) return r;
        if (auto r = fold_chunks(at); !r.ok()) return r;
        if (auto r = finish_model(ctx_); !r.ok()) return r;
        check_tile_ids();
        return {};
    }

private:
    // -- header
    Result<void> read_header(const Json& root, const Where& at) {
        const std::string o = jstr(root, "orientation", "orthogonal");
        if (o == "orthogonal")
            m_.orientation = Orientation::Orthogonal;
        else if (o == "isometric")
            m_.orientation = Orientation::Isometric;
        else if (o == "staggered")
            m_.orientation = Orientation::Staggered;
        else if (o == "hexagonal")
            m_.orientation = Orientation::Hexagonal;
        else {
            const std::vector<std::string> names = {"orthogonal", "isometric", "staggered", "hexagonal"};
            return ctx_.error(at, std::format("unknown orientation '{}'", o), did_you_mean(o, names));
        }
        if (m_.orientation == Orientation::Staggered || m_.orientation == Orientation::Hexagonal)
            ctx_.warn(at, std::format("the map is {}: the engine draws orthogonal and isometric maps only", o),
                      "The import command refuses this map; re-draw it as an orthogonal or isometric map.");
        m_.infinite = jbool(root, "infinite", false);
        m_.width = jint(root, "width");
        m_.height = jint(root, "height");
        m_.tileWidth = jint(root, "tilewidth");
        m_.tileHeight = jint(root, "tileheight");
        if (m_.tileWidth < 1 || m_.tileHeight < 1 || m_.tileWidth > 65536 || m_.tileHeight > 65536)
            return ctx_.error(at, std::format("the tile size {} x {} is not valid", m_.tileWidth, m_.tileHeight),
                              "Set the map's tile width and height to a positive number of pixels.");
        if (m_.width < 0 || m_.height < 0 || m_.width > ctx_.lim().maxSide || m_.height > ctx_.lim().maxSide)
            return ctx_.error(
                at, std::format("the map size {} x {} is outside 0..{}", m_.width, m_.height, ctx_.lim().maxSide),
                "Split the map into smaller ones.");
        if (!m_.infinite && (m_.width < 1 || m_.height < 1))
            return ctx_.error(at, "the map has no size",
                              "Set width and height in tiles (an infinite map sets \"infinite\").");
        if (!m_.infinite && std::uint64_t(m_.width) * std::uint64_t(m_.height) > ctx_.lim().maxLayerCells)
            return ctx_.error(at,
                              std::format("the map has {} x {} cells, over the limit of {} per layer", m_.width,
                                          m_.height, ctx_.lim().maxLayerCells),
                              "Split the map into smaller ones.");
        m_.renderOrder = jstr(root, "renderorder");
        m_.staggerAxis = jstr(root, "staggeraxis");
        m_.staggerIndex = jstr(root, "staggerindex");
        m_.hexSideLength = jint(root, "hexsidelength");
        m_.className = jstr(root, "class");
        m_.backgroundColor = normalize_tiled_color(jstr(root, "backgroundcolor"));
        m_.pixelWidth = m_.width * m_.tileWidth;
        m_.pixelHeight = m_.height * m_.tileHeight;
        return parse_tiled_properties(ctx_, root, "properties", at, m_.properties);
    }

    // -- documents
    Result<const Json*> load_doc(const std::string& path, const Where& at, const char* what) {
        if (auto it = docs_.find(path); it != docs_.end()) return static_cast<const Json*>(&it->second);
        auto text = ctx_.read(path, at);
        if (!text.ok()) return text.error();
        const std::string ext = lower_extension(path);
        Json doc;
        if (ext == ".tsx" || ext == ".tx" || ext == ".tmx") {
            XmlLimits xl;
            xl.maxNodes = 1u << 20;
            xl.maxBytes =
                static_cast<std::size_t>(std::min<std::uint64_t>(ctx_.options().limits.maxFileBytes, ~std::size_t(0)));
            auto xml = parse_xml(*text, path, xl);
            if (!xml.ok()) return xml.error();
            const XmlNode& r = **xml;
            if (r.name == "tileset")
                doc = convert_tileset(r, 0);
            else if (r.name == "template")
                doc = convert_template(r);
            else
                return ctx_.error(Where{path, r.line, r.column, {}},
                                  std::format("the root element is <{}>, expected a {}", r.name, what),
                                  "Check that the file is the right kind of Tiled file.");
        } else {
            auto j = parse_json(*text, path);
            if (!j.ok()) return j.error();
            doc = std::move(*j);
        }
        return static_cast<const Json*>(&docs_.emplace(path, std::move(doc)).first->second);
    }

    // -- tilesets
    Result<void> read_tileset_ref(const Json& t, const std::string& file, const std::string& pointer) {
        const Where at = at_node(file, t, pointer);
        if (!t.is_object())
            return ctx_.error(at, "a tileset entry is not an object",
                              "Write {\"firstgid\": 1, \"source\": \"x.tsx\"}.");
        const int firstGid = jint(t, "firstgid", 1);
        if (firstGid < 1)
            return ctx_.error(at, std::format("firstgid {} is not valid", firstGid), "firstgid starts at 1.");
        if (static_cast<int>(m_.tilesets.size()) >= ctx_.lim().maxTilesets)
            return ctx_.error(at, std::format("more than {} tilesets", ctx_.lim().maxTilesets),
                              "Merge tilesets in Tiled.");
        if (const Json* src = jfind(t, "source"); src && src->is_string()) {
            const std::string path = ctx_.resolve(file, src->get<std::string>(), at, "the tileset");
            if (path.empty()) {
                ctx_.warn(at, "a tileset file could not be used: its tiles will have no picture",
                          "Fix the path of the tileset.");
                return {};
            }
            auto doc = load_doc(path, at, "<tileset>");
            if (!doc.ok()) return doc.error();
            auto ts = parse_tileset(**doc, path, "", firstGid);
            if (!ts.ok()) return ts.error();
            ts->source = path;
            m_.tilesets.push_back(std::move(*ts));
            return {};
        }
        auto ts = parse_tileset(t, file, pointer, firstGid);
        if (!ts.ok()) return ts.error();
        m_.tilesets.push_back(std::move(*ts));
        return {};
    }

    Result<MapTileset> parse_tileset(const Json& t, const std::string& file, const std::string& pointer, int firstGid) {
        const Where at = at_node(file, t, pointer);
        MapTileset ts;
        ts.firstGid = firstGid;
        ts.name = jstr(t, "name");
        ts.className = jstr(t, "class");
        ts.tileWidth = jint(t, "tilewidth");
        ts.tileHeight = jint(t, "tileheight");
        ts.margin = std::clamp(jint(t, "margin"), 0, 65536);
        ts.spacing = std::clamp(jint(t, "spacing"), 0, 65536);
        ts.columns = jint(t, "columns");
        ts.tileCount = jint(t, "tilecount");
        ts.imageWidth = jint(t, "imagewidth");
        ts.imageHeight = jint(t, "imageheight");
        ts.transparentColor = normalize_tiled_color(jstr(t, "transparentcolor"));
        if (const Json* off = jfind(t, "tileoffset")) {
            ts.tileOffsetX = jint(*off, "x");
            ts.tileOffsetY = jint(*off, "y");
        }
        if (ts.tileWidth < 1 || ts.tileHeight < 1 || ts.tileWidth > 65536 || ts.tileHeight > 65536)
            return ctx_.error(
                at, std::format("tileset '{}' has the tile size {} x {}", ts.name, ts.tileWidth, ts.tileHeight),
                "Set the tileset's tile width and height to a positive number of pixels.");
        if (const Json* img = jfind(t, "image"); img && img->is_string())
            ts.imagePath = ctx_.resolve(file, img->get<std::string>(), at, "the tileset picture");
        const std::int64_t iw = ts.imageWidth, ih = ts.imageHeight;
        if (iw < 0 || ih < 0 || iw > 1000000 || ih > 1000000)
            return ctx_.error(at, std::format("tileset '{}': the picture size {} x {} is not valid", ts.name, iw, ih),
                              "Check imagewidth and imageheight.");
        if (ts.columns <= 0 && iw > 0)
            ts.columns = static_cast<int>(
                std::max<std::int64_t>(0, (iw - 2 * ts.margin + ts.spacing) / (ts.tileWidth + ts.spacing)));
        if (ts.tileCount <= 0 && ts.columns > 0 && ih > 0) {
            const std::int64_t rows =
                std::max<std::int64_t>(0, (ih - 2 * ts.margin + ts.spacing) / (ts.tileHeight + ts.spacing));
            ts.tileCount = static_cast<int>(std::min<std::int64_t>(rows * ts.columns, 0x7FFFFFFF));
        }
        const Json* tiles = jfind(t, "tiles");
        // Tiled before 1.2 wrote "tiles" as an object keyed by id.
        std::vector<std::pair<const Json*, std::string>> list;
        if (tiles && tiles->is_array()) {
            std::size_t i = 0;
            for (const Json& tile : *tiles) list.emplace_back(&tile, std::format("{}/tiles/{}", pointer, i++));
        } else if (tiles && tiles->is_object()) {
            for (auto it = tiles->begin(); it != tiles->end(); ++it)
                list.emplace_back(&it.value(), std::format("{}/tiles/{}", pointer, it.key()));
        }
        if (ts.tileCount <= 0 && !list.empty()) {  // a collection of pictures: one more than the highest id
            int top = -1;
            for (auto& e : list) top = std::max(top, jint(*e.first, "id", -1));
            ts.tileCount = top + 1;
        }
        if (ts.tileCount < 0 || ts.tileCount > ctx_.lim().maxTileCount)
            return ctx_.error(at,
                              std::format("tileset '{}' has {} tiles, over the limit of {}", ts.name, ts.tileCount,
                                          ctx_.lim().maxTileCount),
                              "Use a smaller tileset picture.");
        if (auto r = parse_tiled_properties(ctx_, t, "properties", at, ts.properties); !r.ok()) return r.error();
        for (auto& [tile, ptr] : list)
            if (auto r = parse_tile(*tile, file, ptr, ts); !r.ok()) return r.error();
        std::stable_sort(ts.tiles.begin(), ts.tiles.end(),
                         [](const MapTile& a, const MapTile& b) { return a.id < b.id; });
        for (std::size_t i = 1; i < ts.tiles.size();)
            if (ts.tiles[i].id == ts.tiles[i - 1].id) {
                ctx_.warn(at,
                          std::format("tileset '{}' lists tile {} twice: the second entry is ignored", ts.name,
                                      ts.tiles[i].id),
                          "Remove one.");
                ts.tiles.erase(ts.tiles.begin() + static_cast<std::ptrdiff_t>(i));
            } else {
                ++i;
            }
        return ts;
    }

    Result<void> parse_tile(const Json& t, const std::string& file, const std::string& pointer, MapTileset& ts) {
        const Where at = at_node(file, t, pointer);
        if (!t.is_object()) return {};
        MapTile tile;
        tile.id = jint(t, "id", -1);
        if (tile.id < 0 || tile.id >= ts.tileCount) {
            ctx_.warn(at,
                      std::format("tile id {} is outside tileset '{}' ({} tiles): the entry is ignored", tile.id,
                                  ts.name, ts.tileCount),
                      "Check the tile ids of the tileset.");
            return {};
        }
        tile.type = jstr(t, "class", jstr(t, "type"));
        tile.probability = static_cast<float>(jnum(t, "probability", 1.0));
        if (const Json* img = jfind(t, "image"); img && img->is_string()) {
            tile.imagePath = ctx_.resolve(file, img->get<std::string>(), at, "the tile picture");
            tile.imageWidth = jint(t, "imagewidth");
            tile.imageHeight = jint(t, "imageheight");
        }
        if (auto r = parse_tiled_properties(ctx_, t, "properties", at, tile.properties); !r.ok()) return r;
        if (const Json* anim = jfind(t, "animation"); anim && anim->is_array()) {
            if (anim->size() > ctx_.lim().maxPoints)
                return ctx_.error(at,
                                  std::format("tile {} has {} animation frames, over the limit of {}", tile.id,
                                              anim->size(), ctx_.lim().maxPoints),
                                  "Shorten the animation.");
            for (const Json& f : *anim) {
                MapAnimationFrame fr;
                fr.tile = jint(f, "tileid", -1);
                fr.ms = std::max(1, jint(f, "duration", 100));
                if (fr.tile < 0 || fr.tile >= ts.tileCount) {
                    ctx_.warn(
                        at,
                        std::format(
                            "an animation frame of tile {} names tile {}, outside the tileset: the frame is left out",
                            tile.id, fr.tile),
                        "Check the animation of the tile.");
                    continue;
                }
                tile.animation.push_back(fr);
            }
        }
        if (const Json* og = jfind(t, "objectgroup"); og && og->is_object())
            if (const Json* objs = jfind(*og, "objects"); objs && objs->is_array()) {
                if (auto r = ctx_.count_objects(objs->size(), at); !r.ok()) return r;
                std::size_t i = 0;
                for (const Json& o : *objs) {
                    auto obj = parse_object(o, file, std::format("{}/objectgroup/objects/{}", pointer, i++));
                    if (!obj.ok()) return obj.error();
                    if (auto shape = shape_of(*obj, at)) tile.collision.push_back(std::move(*shape));
                }
            }
        const bool noteworthy = !tile.collision.empty() || !tile.animation.empty() || !tile.properties.empty() ||
                                !tile.type.empty() || !tile.imagePath.empty() || tile.probability != 1.0f;
        if (noteworthy) ts.tiles.push_back(std::move(tile));
        return {};
    }

    // A tile collision shape from an object: rotation applied, points absolute.
    std::optional<MapShape> shape_of(const MapObject& o, const Where& at) {
        MapShape s;
        s.name = o.name;
        s.type = o.type;
        s.properties = o.properties;
        const double rad = double(o.rotation) * 3.14159265358979323846 / 180.0;
        const double c = std::cos(rad), sn = std::sin(rad);
        auto turn = [&](double dx, double dy) {
            return MapPoint{float(o.x + dx * c - dy * sn), float(o.y + dx * sn + dy * c)};
        };
        switch (o.kind) {
            case MapObject::Kind::Rectangle:
                if (o.rotation == 0.0f) {
                    s.kind = ShapeKind::Rectangle;
                    s.x = o.x;
                    s.y = o.y;
                    s.width = o.width;
                    s.height = o.height;
                } else {
                    s.kind = ShapeKind::Polygon;
                    s.points = {turn(0, 0), turn(o.width, 0), turn(o.width, o.height), turn(0, o.height)};
                }
                return s;
            case MapObject::Kind::Ellipse:
                s.kind = ShapeKind::Ellipse;
                s.x = o.x;
                s.y = o.y;
                s.width = o.width;
                s.height = o.height;
                s.rotation = o.rotation;
                return s;
            case MapObject::Kind::Point:
                s.kind = ShapeKind::Point;
                s.x = o.x;
                s.y = o.y;
                return s;
            case MapObject::Kind::Polygon:
            case MapObject::Kind::Polyline:
                s.kind = o.kind == MapObject::Kind::Polygon ? ShapeKind::Polygon : ShapeKind::Polyline;
                for (const MapPoint& p : o.points) s.points.push_back(turn(p.x, p.y));
                return s;
            default: break;
        }
        ctx_.warn(at, "a tile collision object that is a picture or a text is ignored",
                  "Use rectangles, ellipses, points or polygons.");
        return std::nullopt;
    }

    // -- objects
    Result<MapObject> parse_object(const Json& raw, const std::string& file, const std::string& pointer) {
        const Where at = at_node(file, raw, pointer);
        if (!raw.is_object())
            return ctx_.error(at, "an object entry is not an object",
                              "Objects are written as {\"x\": 0, \"y\": 0, ...}.");
        Json merged;
        const Json* o = &raw;
        MapObject out;
        int gidShift = 0;
        bool shifted = false;
        if (const Json* tpl = jfind(raw, "template"); tpl && tpl->is_string()) {
            const std::string path = ctx_.resolve(file, tpl->get<std::string>(), at, "the object template");
            if (!path.empty()) {
                auto doc = load_doc(path, at, "<template>");
                if (!doc.ok()) return doc.error();
                if (const Json* base = jfind(**doc, "object"); base && base->is_object()) {
                    merged = *base;
                    for (auto it = raw.begin(); it != raw.end(); ++it)
                        if (it.key() != "template" && it.key() != "properties" && it.key() != "_line" &&
                            it.key() != "_col")
                            merged[it.key()] = it.value();
                    // properties: the instance overrides the template's by name
                    Json props = Json::array();
                    std::unordered_map<std::string, std::size_t> byName;
                    std::optional<Error> counted;
                    std::uint64_t precounted = 0;
                    auto addProps = [&](const Json* list) {
                        if (!list || !list->is_array() || counted) return;
                        if (auto c = ctx_.count_properties(list->size(), at); !c.ok()) {  // before any work on them
                            counted = c.error();
                            return;
                        }
                        precounted += list->size();
                        for (const Json& p : *list) {
                            const std::string name = p.is_object() ? p.value("name", std::string()) : std::string();
                            auto [it, fresh] = byName.emplace(name, props.size());
                            if (fresh)
                                props.push_back(p);
                            else
                                props[it->second] = p;
                        }
                    };
                    addProps(jfind(*base, "properties"));
                    addProps(jfind(raw, "properties"));
                    if (counted) return *counted;
                    ctx_.uncount_properties(precounted);  // the merged list is counted when it is read
                    if (!props.empty()) merged["properties"] = std::move(props);
                    o = &merged;
                    out.templatePath = path;
                    if (const Json* tts = jfind(**doc, "tileset"); tts && tts->is_object() && jnum(*o, "gid") > 0) {
                        if (auto r = template_gid_shift(*tts, path, at, gidShift); !r.ok()) return r.error();
                        shifted = true;
                    }
                } else {
                    ctx_.warn(at, std::format("the template '{}' has no object: the object is read without it", path),
                              "Check the template file.");
                }
            }
        }
        out.id = jint(*o, "id");
        out.name = jstr(*o, "name");
        out.type = jstr(*o, "class", jstr(*o, "type"));
        out.x = static_cast<float>(jnum(*o, "x"));
        out.y = static_cast<float>(jnum(*o, "y"));
        out.width = static_cast<float>(jnum(*o, "width"));
        out.height = static_cast<float>(jnum(*o, "height"));
        out.rotation = static_cast<float>(jnum(*o, "rotation"));
        out.visible = jbool(*o, "visible", true);
        const std::uint32_t rawGid = to_u32(jnum(*o, "gid"));
        auto readPoints = [&](const char* key) -> Result<void> {
            const Json* pts = jfind(*o, key);
            if (!pts || !pts->is_array()) return {};
            if (pts->size() > ctx_.lim().maxPoints)
                return ctx_.error(
                    at, std::format("a {} has {} points, over the limit of {}", key, pts->size(), ctx_.lim().maxPoints),
                    "Simplify the shape.");
            for (const Json& p : *pts)
                out.points.push_back({static_cast<float>(jnum(p, "x")), static_cast<float>(jnum(p, "y"))});
            return {};
        };
        if (jbool(*o, "point", false)) {
            out.kind = MapObject::Kind::Point;
        } else if (jbool(*o, "ellipse", false)) {
            out.kind = MapObject::Kind::Ellipse;
        } else if (jfind(*o, "polygon")) {
            out.kind = MapObject::Kind::Polygon;
            if (auto r = readPoints("polygon"); !r.ok()) return r.error();
        } else if (jfind(*o, "polyline")) {
            out.kind = MapObject::Kind::Polyline;
            if (auto r = readPoints("polyline"); !r.ok()) return r.error();
        } else if (const Json* tx = jfind(*o, "text"); tx && tx->is_object()) {
            out.kind = MapObject::Kind::Text;
            out.text = jstr(*tx, "text");
        } else if (rawGid & 0x0FFFFFFFu) {
            out.kind = MapObject::Kind::Tile;
        }
        if (rawGid) {
            std::int32_t tile = tiled_gid_to_tile(rawGid);
            if (shifted && tile > 0) {
                const std::int64_t moved = std::int64_t(tile & kTileIndexMask) + gidShift;
                if (moved < 1 || moved >= kTileIndexMask) {
                    ctx_.warn(at,
                              std::format("the tile of an object template moves to the id {}, outside the valid range: "
                                          "the object has no tile",
                                          moved),
                              "Check the template's tileset firstgid.");
                    tile = 0;
                } else {
                    tile = static_cast<std::int32_t>(moved) | tile_flags(tile);
                }
            }
            out.tile = tile;
        }
        if (auto r = parse_tiled_properties(ctx_, *o, "properties", at, out.properties); !r.ok()) return r.error();
        return out;
    }

    // The shift to add to the gids of a template's tile object: the template names its own tileset with its own firstgid.
    Result<void> template_gid_shift(const Json& ts, const std::string& tplFile, const Where& at, int& shift) {
        const int tplFirst = jint(ts, "firstgid", 1);
        MapTileset loaded;
        if (const Json* src = jfind(ts, "source"); src && src->is_string()) {
            const std::string source = ctx_.resolve(tplFile, src->get<std::string>(), at, "the template's tileset");
            if (source.empty()) return {};
            for (const MapTileset& t : m_.tilesets)
                if (t.source == source) {
                    shift = t.firstGid - tplFirst;
                    return {};
                }
            auto doc = load_doc(source, at, "<tileset>");
            if (!doc.ok()) return doc.error();
            auto parsed = parse_tileset(**doc, source, "", 1);
            if (!parsed.ok()) return parsed.error();
            loaded = std::move(*parsed);
            loaded.source = source;
        } else {
            auto parsed = parse_tileset(ts, tplFile, "", 1);
            if (!parsed.ok()) return parsed.error();
            loaded = std::move(*parsed);
        }
        std::int64_t next = 1;
        for (const MapTileset& t : m_.tilesets)
            next = std::max<std::int64_t>(next, std::int64_t(t.firstGid) + t.tileCount);
        if (next + loaded.tileCount >= kTileIndexMask || static_cast<int>(m_.tilesets.size()) >= ctx_.lim().maxTilesets)
            return ctx_.error(at, "too many tiles to add the tileset of an object template", "Use fewer tilesets.");
        loaded.firstGid = static_cast<int>(next);
        shift = loaded.firstGid - tplFirst;
        m_.tilesets.push_back(std::move(loaded));
        return {};
    }

    // -- layers
    Result<void> read_layers(const Json& layers, const std::string& file, const std::string& pointer,
                             const GroupState& g, int depth) {
        if (depth > ctx_.lim().maxGroupDepth)
            return ctx_.error(at_node(file, layers, pointer),
                              std::format("layer groups are nested more than {} levels", ctx_.lim().maxGroupDepth),
                              "Flatten the groups in Tiled.");
        std::size_t i = 0;
        for (const Json& l : layers) {
            const std::string ptr = std::format("{}/{}", pointer, i++);
            const Where at = at_node(file, l, ptr);
            if (!l.is_object())
                return ctx_.error(at, "a layer entry is not an object", "Layers are objects with a \"type\".");
            const std::string type = jstr(l, "type");
            GroupState mine = g;
            mine.offsetX += static_cast<float>(jnum(l, "offsetx"));
            mine.offsetY += static_cast<float>(jnum(l, "offsety"));
            mine.opacity *= static_cast<float>(jnum(l, "opacity", 1.0));
            mine.visible = g.visible && jbool(l, "visible", true);
            mine.locked = g.locked || jbool(l, "locked", false);
            mine.parallaxX *= static_cast<float>(jnum(l, "parallaxx", 1.0));
            mine.parallaxY *= static_cast<float>(jnum(l, "parallaxy", 1.0));
            if (type == "group") {
                mine.path = g.path.empty() ? jstr(l, "name") : g.path + "/" + jstr(l, "name");
                if (const Json* sub = jfind(l, "layers"); sub && sub->is_array())
                    if (auto r = read_layers(*sub, file, ptr + "/layers", mine, depth + 1); !r.ok()) return r;
                continue;
            }
            if (static_cast<std::uint64_t>(m_.layers.size()) >= ctx_.options().limits.maxLayers)
                return ctx_.error(at, std::format("more than {} layers", ctx_.options().limits.maxLayers),
                                  "Merge layers in Tiled.");
            MapLayer layer;
            layer.id = jint(l, "id");
            layer.name = jstr(l, "name");
            layer.className = jstr(l, "class");
            layer.groupPath = g.path;
            layer.visible = mine.visible;
            layer.locked = mine.locked;
            layer.opacity = mine.opacity;
            layer.offsetX = mine.offsetX;
            layer.offsetY = mine.offsetY;
            layer.parallaxX = mine.parallaxX;
            layer.parallaxY = mine.parallaxY;
            layer.tint = normalize_tiled_color(jstr(l, "tintcolor"));
            layer.cellWidth = m_.tileWidth;
            layer.cellHeight = m_.tileHeight;
            if (auto r = parse_tiled_properties(ctx_, l, "properties", at, layer.properties); !r.ok()) return r;
            if (type == "tilelayer") {
                layer.kind = LayerKind::Tiles;
                if (auto r = read_tile_layer(l, file, ptr, layer); !r.ok()) return r;
            } else if (type == "objectgroup") {
                layer.kind = LayerKind::Objects;
                layer.drawOrder = jstr(l, "draworder", "topdown");
                if (const Json* objs = jfind(l, "objects"); objs && objs->is_array()) {
                    if (auto r = ctx_.count_objects(objs->size(), at); !r.ok()) return r;
                    std::size_t k = 0;
                    for (const Json& o : *objs) {
                        auto obj = parse_object(o, file, std::format("{}/objects/{}", ptr, k++));
                        if (!obj.ok()) return obj.error();
                        layer.objects.push_back(std::move(*obj));
                    }
                }
            } else if (type == "imagelayer") {
                layer.kind = LayerKind::Image;
                if (const Json* img = jfind(l, "image"); img && img->is_string())
                    layer.imagePath = ctx_.resolve(file, img->get<std::string>(), at, "the image layer picture");
                layer.repeatX = jbool(l, "repeatx");
                layer.repeatY = jbool(l, "repeaty");
            } else {
                ctx_.warn(at, std::format("layer '{}' has the unknown type '{}': it is skipped", layer.name, type),
                          "Known types: tilelayer, objectgroup, imagelayer, group.");
                continue;
            }
            m_.layers.push_back(std::move(layer));
        }
        return {};
    }

    Result<std::vector<std::uint32_t>> decode_data(const Json& holder, const Json& layerNode, const std::string& file,
                                                   const std::string& pointer, std::uint64_t w, std::uint64_t h) {
        const Where at = at_node(file, holder, pointer + "/data");
        const std::uint64_t cells = w * h;
        const Json* data = jfind(holder, "data");
        if (!data)
            return ctx_.error(at, "the tile layer has no \"data\"", "A tile layer lists its tile ids in \"data\".");
        std::vector<std::uint32_t> out;
        if (data->is_array()) {
            if (data->size() != cells)
                return ctx_.error(
                    at,
                    std::format("the data has {} tile ids, but the layer is {} x {} = {}", data->size(), w, h, cells),
                    "Save the map again in Tiled, or make the data as long as width x height.");
            out.reserve(cells);
            for (const Json& v : *data) {
                if (!v.is_number())
                    return ctx_.error(at, "a tile id in the data is not a number", "Tile ids are numbers.");
                out.push_back(to_u32(v.get<double>()));
            }
            return out;
        }
        if (!data->is_string())
            return ctx_.error(at, "\"data\" is neither an array nor a string",
                              "Use a CSV string, base64 text or an array of ids.");
        const std::string& text = data->get_ref<const std::string&>();
        const std::string encoding = jstr(layerNode, "encoding", "base64");
        if (encoding == "csv") {
            out.reserve(static_cast<std::size_t>(std::min<std::uint64_t>(cells, text.size() / 2 + 1)));
            std::size_t i = 0;
            while (i < text.size()) {
                const char c = text[i];
                if (c == ',' || is_blank(c)) {
                    ++i;
                    continue;
                }
                if (c < '0' || c > '9')
                    return ctx_.error(at, std::format("the CSV data has the character '{}' at offset {}", c, i),
                                      "Tile ids are numbers separated by commas.");
                std::uint64_t v = 0;
                while (i < text.size() && text[i] >= '0' && text[i] <= '9') {
                    v = std::min<std::uint64_t>(v * 10 + std::uint64_t(text[i] - '0'), 0xFFFFFFFFull);
                    ++i;
                }
                if (out.size() >= cells)
                    return ctx_.error(
                        at, std::format("the CSV data has more than the {} tile ids of a {} x {} layer", cells, w, h),
                        "Make the data as long as width x height.");
                out.push_back(static_cast<std::uint32_t>(v));
            }
            if (out.size() != cells)
                return ctx_.error(
                    at,
                    std::format("the CSV data has {} tile ids, but the layer is {} x {} = {}", out.size(), w, h, cells),
                    "Save the map again in Tiled, or make the data as long as width x height.");
            return out;
        }
        if (encoding != "base64")
            return ctx_.error(at, std::format("unknown data encoding '{}'", encoding), "Use csv or base64.");
        // base64: validate first (the decoder skips what it does not know), then unpack with a cap of the exact size
        std::string clean;
        clean.reserve(text.size());
        for (std::size_t i = 0; i < text.size(); ++i) {
            const char c = text[i];
            if (is_blank(c)) continue;
            const bool ok = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '+' ||
                            c == '/' || c == '=';
            if (!ok)
                return ctx_.error(at, std::format("the base64 data has the character '{}' at offset {}", c, i),
                                  "The data is damaged: save the map again in Tiled.");
            clean += c;
        }
        std::size_t pad = 0;
        while (pad < clean.size() && clean[clean.size() - 1 - pad] == '=') ++pad;
        const std::size_t firstEq = clean.find('=');
        if (pad > 2 || (firstEq != std::string::npos && firstEq != clean.size() - pad))
            return ctx_.error(at, "the base64 data is damaged", "Save the map again in Tiled.");
        if (clean.size() % 4 != 0)
            return ctx_.error(at, "the base64 data is cut short (its length is not a multiple of 4)",
                              "Save the map again in Tiled.");
        const std::vector<unsigned char> bytes = base64_decode(clean);
        const std::uint64_t expected = cells * 4;
        const std::string compression = jstr(layerNode, "compression");
        std::string raw;
        auto fail = [&](const Error& e) {
            return ctx_.error(at,
                              std::format("the {} data cannot be unpacked to the {} bytes a {} x {} layer needs: {}",
                                          compression, expected, w, h, e.message),
                              "The data is damaged or does not belong to this layer: save the map again in Tiled.");
        };
        if (compression.empty()) {
            raw.assign(reinterpret_cast<const char*>(bytes.data()), bytes.size());
        } else if (compression == "zlib" || compression == "gzip") {
            std::string_view stream(reinterpret_cast<const char*>(bytes.data()), bytes.size());
            std::string wrapped;
            if (compression == "gzip") {
                // gzip = a header, a raw deflate stream and a trailer: a zlib header put in front of the stream makes it
                // one the capped inflater reads (it ignores what follows the last block, like the Adler-32 of zlib).
                std::size_t p = 10;
                if (bytes.size() < 18 || bytes[0] != 0x1f || bytes[1] != 0x8b || bytes[2] != 8)
                    return ctx_.error(at, "the gzip data has no gzip header",
                                      "The data is damaged: save the map again in Tiled.");
                const unsigned flags = bytes[3];
                if (flags & 4) {
                    p += 2 + (std::size_t(bytes[p]) | (std::size_t(bytes[p + 1]) << 8));
                }
                for (unsigned bit : {8u, 16u})
                    if (flags & bit) {
                        while (p < bytes.size() && bytes[p] != 0) ++p;
                        ++p;
                    }
                if (flags & 2) p += 2;
                if (p >= bytes.size())
                    return ctx_.error(at, "the gzip header is cut short", "Save the map again in Tiled.");
                wrapped = std::string("\x78\x01", 2) + std::string(stream.substr(p));
                stream = wrapped;
            }
            ImportLimits lim = ctx_.options().limits;
            lim.maxDecompressedBytes = std::min<std::uint64_t>(lim.maxDecompressedBytes, expected);
            auto r = zlib_decompress(stream, 0, lim, file);
            if (!r.ok()) return fail(r.error());
            raw = std::move(*r);
        } else if (compression == "zstd") {
            auto r = decompress(Codec::Zstd, std::span<const std::uint8_t>(bytes.data(), bytes.size()),
                                static_cast<std::size_t>(expected));
            if (!r.ok()) return fail(r.error());
            raw.assign(reinterpret_cast<const char*>(r->data()), r->size());
        } else {
            return ctx_.error(at, std::format("unknown data compression '{}'", compression),
                              "Use zlib, gzip, zstd or none.");
        }
        if (raw.size() != expected)
            return ctx_.error(at,
                              std::format("the data holds {} bytes, but a {} x {} layer needs {} (4 per tile)",
                                          raw.size(), w, h, expected),
                              "Save the map again in Tiled, or fix width and height.");
        out.resize(cells);
        for (std::uint64_t i = 0; i < cells; ++i) {
            const auto* p = reinterpret_cast<const unsigned char*>(raw.data()) + i * 4;
            out[i] = std::uint32_t(p[0]) | (std::uint32_t(p[1]) << 8) | (std::uint32_t(p[2]) << 16) |
                     (std::uint32_t(p[3]) << 24);
        }
        return out;
    }

    static std::vector<std::int32_t> to_tiles(const std::vector<std::uint32_t>& raw, bool& hexSeen) {
        std::vector<std::int32_t> t(raw.size());
        for (std::size_t i = 0; i < raw.size(); ++i) {
            bool hex = false;
            t[i] = tiled_gid_to_tile(raw[i], &hex);
            if (hex && t[i] != 0) hexSeen = true;
        }
        return t;
    }

    Result<void> read_tile_layer(const Json& l, const std::string& file, const std::string& pointer, MapLayer& layer) {
        const Where at = at_node(file, l, pointer);
        bool hex = false;
        if (m_.infinite) {
            layer.width = layer.height = 0;  // set when the chunks are folded
            const Json* chunks = jfind(l, "chunks");
            if (!chunks || !chunks->is_array()) {
                if (jfind(l, "data"))
                    return ctx_.error(at, "the map is infinite but this layer has \"data\" instead of \"chunks\"",
                                      "Save the map again in Tiled.");
                pendingLayers_.push_back(m_.layers.size());
                return {};
            }
            std::size_t i = 0;
            for (const Json& c : *chunks) {
                const std::string ptr = std::format("{}/chunks/{}", pointer, i++);
                const Where cat = at_node(file, c, ptr);
                const int cw = jint(c, "width"), ch = jint(c, "height");
                if (cw < 1 || ch < 1 || cw > 4096 || ch > 4096)
                    return ctx_.error(cat, std::format("a chunk of {} x {} cells is outside 1..4096", cw, ch),
                                      "Save the map again in Tiled.");
                if (auto r = ctx_.count_cells(std::uint64_t(cw) * std::uint64_t(ch), cat); !r.ok()) return r;
                auto raw = decode_data(c, l, file, ptr, std::uint64_t(cw), std::uint64_t(ch));
                if (!raw.ok()) return raw.error();
                chunks_.push_back(
                    PendingChunk{m_.layers.size(), jint(c, "x"), jint(c, "y"), cw, ch, to_tiles(*raw, hex)});
            }
            pendingLayers_.push_back(m_.layers.size());
        } else {
            const int lw = jint(l, "width", m_.width), lh = jint(l, "height", m_.height);
            if (lw < 1 || lh < 1 || lw > ctx_.lim().maxSide || lh > ctx_.lim().maxSide ||
                std::uint64_t(lw) * std::uint64_t(lh) > ctx_.lim().maxLayerCells)
                return ctx_.error(at,
                                  std::format("the layer size {} x {} is outside the limits ({} per side, {} cells)",
                                              lw, lh, ctx_.lim().maxSide, ctx_.lim().maxLayerCells),
                                  "Split the map into smaller ones.");
            if (lw != m_.width || lh != m_.height)
                ctx_.warn(at,
                          std::format("layer '{}' is {} x {} cells but the map is {} x {}", layer.name, lw, lh,
                                      m_.width, m_.height),
                          "Resize the layer in Tiled.");
            if (jint(l, "x") != 0 || jint(l, "y") != 0)
                ctx_.warn(at,
                          std::format("layer '{}' starts at cell ({}, {}): the shift is ignored", layer.name,
                                      jint(l, "x"), jint(l, "y")),
                          "Use the layer offset in pixels instead.");
            if (auto r = ctx_.count_cells(std::uint64_t(lw) * std::uint64_t(lh), at); !r.ok()) return r;
            auto raw = decode_data(l, l, file, pointer, std::uint64_t(lw), std::uint64_t(lh));
            if (!raw.ok()) return raw.error();
            layer.width = lw;
            layer.height = lh;
            layer.tiles = to_tiles(*raw, hex);
        }
        if (hex)
            ctx_.warn(at,
                      std::format("layer '{}' uses the hexagonal 120 degree rotation flag, which the engine cannot "
                                  "draw: it is ignored",
                                  layer.name),
                      "Do not rotate tiles of a hexagonal map.");
        return {};
    }

    // An infinite map becomes the bounding box of its non-empty cells.
    Result<void> fold_chunks(const Where& at) {
        if (!m_.infinite) return {};
        std::int64_t minX = INT64_MAX, minY = INT64_MAX, maxX = INT64_MIN, maxY = INT64_MIN;
        for (const PendingChunk& c : chunks_)
            for (int y = 0; y < c.h; ++y)
                for (int x = 0; x < c.w; ++x)
                    if (c.tiles[std::size_t(y) * std::size_t(c.w) + std::size_t(x)] != 0) {
                        minX = std::min<std::int64_t>(minX, std::int64_t(c.x) + x);
                        maxX = std::max<std::int64_t>(maxX, std::int64_t(c.x) + x);
                        minY = std::min<std::int64_t>(minY, std::int64_t(c.y) + y);
                        maxY = std::max<std::int64_t>(maxY, std::int64_t(c.y) + y);
                    }
        if (minX > maxX) {
            m_.width = m_.height = 0;
            ctx_.warn(at, "the infinite map has no tiles", "Paint some tiles; the layers are imported empty.");
        } else {
            const std::int64_t w = maxX - minX + 1, h = maxY - minY + 1;
            if (w > ctx_.lim().maxSide || h > ctx_.lim().maxSide ||
                std::uint64_t(w) * std::uint64_t(h) > ctx_.lim().maxLayerCells)
                return ctx_.error(
                    at,
                    std::format(
                        "the painted area of the infinite map is {} x {} cells, over the limit ({} per side, {} cells)",
                        w, h, ctx_.lim().maxSide, ctx_.lim().maxLayerCells),
                    "Erase far-away stray tiles in Tiled, or split the map.");
            if (auto r = ctx_.count_cells(std::uint64_t(w) * std::uint64_t(h) * pendingLayers_.size(), at); !r.ok())
                return r;
            m_.width = static_cast<int>(w);
            m_.height = static_cast<int>(h);
            m_.originCol = static_cast<int>(minX);
            m_.originRow = static_cast<int>(minY);
            for (std::size_t li : pendingLayers_) m_.layers[li].tiles.assign(std::size_t(w) * std::size_t(h), 0);
            for (const PendingChunk& c : chunks_) {
                MapLayer& layer = m_.layers[c.layer];
                for (int y = 0; y < c.h; ++y)
                    for (int x = 0; x < c.w; ++x) {
                        const std::int32_t v = c.tiles[std::size_t(y) * std::size_t(c.w) + std::size_t(x)];
                        if (v == 0) continue;
                        const std::int64_t col = std::int64_t(c.x) + x - minX, row = std::int64_t(c.y) + y - minY;
                        layer.tiles[std::size_t(row) * std::size_t(w) + std::size_t(col)] = v;
                    }
            }
        }
        for (std::size_t li : pendingLayers_) {
            m_.layers[li].width = m_.width;
            m_.layers[li].height = m_.height;
        }
        m_.pixelWidth = m_.width * m_.tileWidth;
        m_.pixelHeight = m_.height * m_.tileHeight;
        chunks_.clear();
        chunks_.shrink_to_fit();
        return {};
    }

    void check_tile_ids() {
        for (const MapLayer& layer : m_.layers) {
            std::size_t bad = 0;
            std::int32_t first = 0;
            for (std::int32_t t : layer.tiles)
                if (t > 0 && !m_.tileset_of(t)) {
                    if (!bad) first = t & kTileIndexMask;
                    ++bad;
                }
            for (const MapObject& o : layer.objects)
                if (o.tile > 0 && !m_.tileset_of(o.tile)) {
                    if (!bad) first = o.tile & kTileIndexMask;
                    ++bad;
                }
            if (bad)
                ctx_.warn(
                    Where{m_.file, 0, 0, {}},
                    std::format(
                        "layer '{}' has {} tiles whose id (for example {}) belongs to no tileset: they are drawn empty",
                        layer.name, bad, first),
                    "Add the missing tileset to the map, or erase those tiles.");
        }
    }

    Ctx& ctx_;
    MapModel& m_;
    std::map<std::string, Json> docs_;
    std::vector<PendingChunk> chunks_;
    std::vector<std::size_t> pendingLayers_;
};

}  // namespace

Result<MapModel> read_tiled_map(std::string_view path, const MapReadOptions& options) {
    MapModel model;
    model.file = normalize_path(path);
    model.format = lower_extension(path) == ".tmx" ? "tmx" : "tmj";
    model.name = file_stem(path);
    Ctx ctx(options, model, model.file);
    const Where top{model.file, 0, 0, {}};
    auto text = ctx.read(model.file, top);
    if (!text.ok()) return text.error();
    Json root;
    if (model.format == "tmx") {
        XmlLimits xl;
        xl.maxBytes = static_cast<std::size_t>(std::min<std::uint64_t>(options.limits.maxFileBytes, ~std::size_t(0)));
        auto xml = parse_xml(*text, model.file, xl);
        if (!xml.ok()) return xml.error();
        if ((*xml)->name != "map")
            return ctx.error(Where{model.file, (*xml)->line, (*xml)->column, {}},
                             std::format("the root element is <{}>, a Tiled map starts with <map>", (*xml)->name),
                             "Open the file in Tiled to check that it is a map (a tileset is a .tsx, not a map).");
        root = convert_map(**xml);
    } else {
        auto j = parse_json(*text, model.file);
        if (!j.ok()) return j.error();
        root = std::move(*j);
    }
    text = std::string();
    TiledReader reader(ctx, model);
    if (auto r = reader.run(root, model.file); !r.ok()) return r.error();
    return model;
}

}  // namespace fa::maps
