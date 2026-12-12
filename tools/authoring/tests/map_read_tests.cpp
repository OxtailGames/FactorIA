// The Tiled and LDtk readers (tools/authoring/src/map_read_*.cpp): every encoding, tilesets, shapes, properties, infinite maps, LDtk
// IntGrid / auto layers / entities / external levels, and hostile input. Files are served from memory.
#include <doctest.h>

#include <map>
#include <string>

#include "fa/core/compress.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/tilemap.h"
#include "map_model.h"
#include "xml_reader.h"

using namespace fa;
using namespace fa::maps;

namespace {

struct Files {
    std::map<std::string, std::string> f;
    MapReadOptions options() const {
        MapReadOptions o;
        o.readFile = [this](std::string_view p) -> Result<std::string> {
            auto it = f.find(std::string(p));
            if (it == f.end()) return Error{"no such file", "test"};
            return it->second;
        };
        return o;
    }
};

std::string le_bytes(const std::vector<std::uint32_t>& v) {
    std::string s;
    for (std::uint32_t x : v)
        for (int i = 0; i < 4; ++i) s += static_cast<char>((x >> (8 * i)) & 0xFF);
    return s;
}

std::string b64(const std::string& s) { return base64_encode(s.data(), s.size()); }

std::string gzip_of(const std::string& data) {
    const std::string z = zlib_compress(data);
    std::string g("\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\x03", 10);
    g += z.substr(2, z.size() - 6);
    g += std::string(8, '\0');
    return g;
}

bool has_warning(const MapModel& m, const std::string& text) {
    for (const auto& w : m.warnings)
        if (w.message.find(text) != std::string::npos) return true;
    return false;
}

std::string tmj(const std::string& data, const std::string& extra = "", int w = 3, int h = 2) {
    return R"({"orientation":"orthogonal","width":)" + std::to_string(w) + R"(,"height":)" + std::to_string(h) +
           R"(,"tilewidth":16,"tileheight":16,"infinite":false,
 "tilesets":[{"firstgid":1,"name":"t","tilewidth":16,"tileheight":16,"tilecount":4,"columns":2,"image":"t.png","imagewidth":32,"imageheight":32}],
 "layers":[{"id":1,"name":"g","type":"tilelayer","width":)" +
           std::to_string(w) + R"(,"height":)" + std::to_string(h) + "," + extra + R"("data":)" + data + "}]}";
}

const std::vector<std::uint32_t> kRaw = {1, 2, 3, 0, 0x80000001u, 0xC0000004u};

}  // namespace

TEST_CASE("map read: xml parser errors name line and column, limits hold") {
    auto ok = parse_xml("<?xml version=\"1.0\"?><!-- c --><a x=\"1&amp;&#65;\"><b/><![CDATA[<t>]]>tail</a>", "f.tmx");
    REQUIRE(ok.ok());
    CHECK((*ok)->attr("x") != nullptr);
    CHECK(*(*ok)->attr("x") == "1&A");
    CHECK((*ok)->text == "<t>tail");
    auto bad = parse_xml("<a>\n  <b>\n</a>", "f.tmx");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("f.tmx:3:1") != std::string::npos);
    CHECK_FALSE(parse_xml("<a x=\"&bogus;\"/>", "f").ok());
    CHECK_FALSE(parse_xml("<a x=\"1\" x=\"2\"/>", "f").ok());
    std::string deep;
    for (int i = 0; i < 100000; ++i) deep += "<a>";
    auto d = parse_xml(deep, "f");
    REQUIRE_FALSE(d.ok());
    CHECK(d.error().message.find("nested") != std::string::npos);
    std::string attrs = "<a";
    for (int i = 0; i < 1000000; ++i) attrs += " k" + std::to_string(i) + "=\"1\"";
    auto many = parse_xml(attrs + "/>", "f");
    REQUIRE_FALSE(many.ok());
    CHECK(many.error().message.find("attributes") != std::string::npos);
}

TEST_CASE("map read: tmx csv, flips, tileset animation and collision, properties") {
    Files fs;
    fs.f["maps/a.tmx"] = R"(<?xml version="1.0" encoding="UTF-8"?>
<map version="1.10" orientation="orthogonal" renderorder="right-down" width="3" height="2" tilewidth="16" tileheight="16" infinite="0" backgroundcolor="#80112233">
 <properties>
  <property name="s" value="text"/>
  <property name="i" type="int" value="7"/>
  <property name="f" type="float" value="1.5"/>
  <property name="b" type="bool" value="true"/>
  <property name="c" type="color" value="#ff112233"/>
  <property name="file" type="file" value="x/y.png"/>
  <property name="o" type="object" value="12"/>
  <property name="e" propertytype="Kind" value="big"/>
  <property name="cl" type="class" propertytype="Stats"><properties><property name="hp" type="int" value="3"/></properties></property>
 </properties>
 <tileset firstgid="1" name="t" tilewidth="16" tileheight="16" tilecount="4" columns="2">
  <image source="t.png" width="32" height="32"/>
  <tile id="1"><animation><frame tileid="1" duration="100"/><frame tileid="2" duration="200"/></animation></tile>
  <tile id="0" type="solid"><properties><property name="hard" type="bool" value="true"/></properties>
   <objectgroup><object id="1" x="0" y="0" width="16" height="8"/>
    <object id="2" x="2" y="2"><polygon points="0,0 8,0 8,8"/></object>
    <object id="3" x="4" y="4" width="8" height="8"><ellipse/></object>
    <object id="4" x="0" y="0" width="10" height="4" rotation="90"/></objectgroup></tile>
 </tileset>
 <layer id="1" name="ground" width="3" height="2" opacity="0.5" offsetx="4"><data encoding="csv">
1,2,3,
0,2147483649,3221225476
</data></layer>
</map>)";
    auto m = read_tiled_map("maps/a.tmx", fs.options());
    REQUIRE(m.ok());
    CHECK(m->width == 3);
    CHECK(m->tileWidth == 16);
    CHECK(m->backgroundColor == "#112233"
                                "80");
    REQUIRE(m->layers.size() == 1);
    const MapLayer& l = m->layers[0];
    CHECK(l.opacity == doctest::Approx(0.5f));
    CHECK(l.offsetX == doctest::Approx(4.0f));
    REQUIRE(l.tiles.size() == 6);
    CHECK(l.tiles[0] == 1);
    CHECK(l.tiles[3] == 0);
    CHECK(l.tiles[4] == (1 | kTileFlipX));
    CHECK(l.tiles[5] == (4 | kTileFlipX | kTileFlipY));
    REQUIRE(m->tilesets.size() == 1);
    const MapTileset& ts = m->tilesets[0];
    CHECK(ts.imagePath == "maps/t.png");
    CHECK(ts.columns == 2);
    CHECK(ts.tileCount == 4);
    REQUIRE(ts.find_tile(1) != nullptr);
    CHECK(ts.find_tile(1)->animation.size() == 2);
    CHECK(ts.find_tile(1)->animation[1].ms == 200);
    const MapTile* solid = ts.find_tile(0);
    REQUIRE(solid != nullptr);
    CHECK(solid->type == "solid");
    REQUIRE(solid->collision.size() == 4);
    CHECK(solid->collision[0].kind == ShapeKind::Rectangle);
    CHECK(solid->collision[1].kind == ShapeKind::Polygon);
    CHECK(solid->collision[1].points[1].x == doctest::Approx(10.0f));
    CHECK(solid->collision[2].kind == ShapeKind::Ellipse);
    CHECK(solid->collision[3].kind == ShapeKind::Polygon);  // a turned rectangle
    CHECK(solid->collision[3].points[1].x == doctest::Approx(0.0f).epsilon(0.001));
    CHECK(solid->collision[3].points[1].y == doctest::Approx(10.0f));
    REQUIRE(m->properties.size() == 9);
    CHECK(m->properties[1].type == PropertyType::Int);
    CHECK(m->properties[1].value == 7);
    CHECK(m->properties[2].type == PropertyType::Float);
    CHECK(m->properties[3].value == true);
    CHECK(m->properties[4].type == PropertyType::Color);
    CHECK(m->properties[4].value == "#112233ff");
    CHECK(m->properties[5].type == PropertyType::File);
    CHECK(m->properties[6].type == PropertyType::Object);
    CHECK(m->properties[7].type == PropertyType::Enum);
    CHECK(m->properties[7].typeName == "Kind");
    CHECK(m->properties[8].type == PropertyType::Class);
    CHECK(m->properties[8].value["hp"] == 3);
    CHECK(m->tileset_of(l.tiles[5]) != nullptr);
}

TEST_CASE("map read: tmj data encodings give the same grid") {
    Files fs;
    const std::string raw = le_bytes(kRaw);
    fs.f["a.tmj"] = tmj("\"" + b64(raw) + "\"", R"("encoding":"base64",)");
    fs.f["z.tmj"] = tmj("\"" + b64(zlib_compress(raw)) + "\"", R"("encoding":"base64","compression":"zlib",)");
    fs.f["g.tmj"] = tmj("\"" + b64(gzip_of(raw)) + "\"", R"("encoding":"base64","compression":"gzip",)");
    auto zs = compress(std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(raw.data()), raw.size()),
                       CompressOptions{Codec::Zstd, 3});
    REQUIRE(zs.ok());
    fs.f["s.tmj"] =
        tmj("\"" + base64_encode(zs->data(), zs->size()) + "\"", R"("encoding":"base64","compression":"zstd",)");
    fs.f["c.tmj"] = tmj("[1,2,3,0,2147483649,3221225476]");
    std::vector<std::int32_t> first;
    for (const char* name : {"a.tmj", "z.tmj", "g.tmj", "s.tmj", "c.tmj"}) {
        INFO(name);
        auto m = read_tiled_map(name, fs.options());
        REQUIRE(m.ok());
        REQUIRE(m->layers.size() == 1);
        if (first.empty()) first = m->layers[0].tiles;
        CHECK(m->layers[0].tiles == first);
    }
    CHECK(first[4] == (1 | kTileFlipX));
}

TEST_CASE("map read: tmx base64 zlib in xml") {
    Files fs;
    const std::string raw = le_bytes(kRaw);
    fs.f["a.tmx"] = R"(<map orientation="orthogonal" width="3" height="2" tilewidth="16" tileheight="16">
<tileset firstgid="1" name="t" tilewidth="16" tileheight="16" tilecount="4" columns="2"><image source="t.png" width="32" height="32"/></tileset>
<layer id="1" name="g" width="3" height="2"><data encoding="base64" compression="zlib">
)" + b64(zlib_compress(raw)) +
                    R"(
</data></layer></map>)";
    auto m = read_tiled_map("a.tmx", fs.options());
    REQUIRE(m.ok());
    CHECK(m->layers[0].tiles[5] == (4 | kTileFlipX | kTileFlipY));
}

TEST_CASE("map read: external tilesets, escaping and absolute paths are warnings") {
    Files fs;
    fs.f["m/a.tmj"] = R"({"orientation":"orthogonal","width":1,"height":1,"tilewidth":8,"tileheight":8,
 "tilesets":[{"firstgid":1,"source":"../ts/one.tsx"},{"firstgid":10,"source":"two.tsj"},{"firstgid":20,"source":"/etc/x.tsx"}],
 "layers":[{"type":"tilelayer","name":"g","width":1,"height":1,"data":[10]}]})";
    fs.f["ts/one.tsx"] =
        R"(<tileset name="one" tilewidth="8" tileheight="8" tilecount="2" columns="2"><image source="pics/one.png" width="16" height="8"/></tileset>)";
    fs.f["m/two.tsj"] =
        R"({"name":"two","tilewidth":8,"tileheight":8,"tilecount":2,"columns":2,"image":"C:/x/two.png","imagewidth":16,"imageheight":8})";
    auto opt = fs.options();
    auto narrow = read_tiled_map("m/a.tmj", opt);  // root = folder of the map: ../ts leaves it
    REQUIRE(narrow.ok());
    CHECK(has_warning(*narrow, "leaves the project folder"));
    CHECK(narrow->tilesets.size() == 1);
    opt.rootDir = "";
    MapReadOptions wide = fs.options();
    wide.rootDir = ".";
    auto m = read_tiled_map("m/a.tmj", wide);
    REQUIRE(m.ok());
    REQUIRE(m->tilesets.size() == 2);
    CHECK(m->tilesets[0].name == "one");
    CHECK(m->tilesets[0].source == "ts/one.tsx");
    CHECK(m->tilesets[0].imagePath == "ts/pics/one.png");
    CHECK(m->tilesets[1].imagePath.empty());
    CHECK(has_warning(*m, "absolute path"));
    CHECK(m->tileset_of(m->layers[0].tiles[0])->name == "two");
}

TEST_CASE("map read: objects of every shape, templates, group layers") {
    Files fs;
    fs.f["a.tmx"] = R"(<map orientation="orthogonal" width="2" height="2" tilewidth="16" tileheight="16">
<tileset firstgid="1" name="t" tilewidth="16" tileheight="16" tilecount="4" columns="2"><image source="t.png" width="32" height="32"/></tileset>
<group name="G" offsetx="10" offsety="20" opacity="0.5"><group name="H" offsetx="1" visible="0">
 <layer id="2" name="inner" width="2" height="2"><data encoding="csv">0,0,0,0</data></layer></group>
 <objectgroup id="3" name="objs" draworder="index">
  <object id="1" name="r" type="Spawn" x="1" y="2" width="3" height="4"><properties><property name="k" value="v"/></properties></object>
  <object id="2" x="5" y="6"><point/></object>
  <object id="3" x="5" y="6" width="4" height="4"><ellipse/></object>
  <object id="4" x="0" y="0"><polygon points="0,0 4,0 4,4"/></object>
  <object id="5" x="0" y="0"><polyline points="0,0 4,0"/></object>
  <object id="6" gid="2147483650" x="8" y="16" width="16" height="16"/>
  <object id="7" x="0" y="0" width="30" height="10"><text>Hello &amp; bye</text></object>
  <object id="8" template="o.tx" x="40" y="50"><properties><property name="k" value="over"/></properties></object>
 </objectgroup></group>
</map>)";
    fs.f["o.tx"] =
        R"(<template><object name="tpl" type="Coin" width="7" height="8"><properties><property name="k" value="base"/><property name="z" type="int" value="1"/></properties></object></template>)";
    auto m = read_tiled_map("a.tmx", fs.options());
    REQUIRE(m.ok());
    REQUIRE(m->layers.size() == 2);
    const MapLayer& inner = m->layers[0];
    CHECK(inner.groupPath == "G/H");
    CHECK(inner.offsetX == doctest::Approx(11.0f));
    CHECK(inner.offsetY == doctest::Approx(20.0f));
    CHECK(inner.opacity == doctest::Approx(0.5f));
    CHECK_FALSE(inner.visible);
    const MapLayer& og = m->layers[1];
    REQUIRE(og.kind == LayerKind::Objects);
    REQUIRE(og.objects.size() == 8);
    CHECK(og.objects[0].type == "Spawn");
    CHECK(og.objects[0].properties[0].value == "v");
    CHECK(og.objects[1].kind == MapObject::Kind::Point);
    CHECK(og.objects[2].kind == MapObject::Kind::Ellipse);
    CHECK(og.objects[3].kind == MapObject::Kind::Polygon);
    CHECK(og.objects[3].points.size() == 3);
    CHECK(og.objects[4].kind == MapObject::Kind::Polyline);
    CHECK(og.objects[5].kind == MapObject::Kind::Tile);
    CHECK(og.objects[5].tile == (2 | kTileFlipX));
    CHECK(og.objects[6].kind == MapObject::Kind::Text);
    CHECK(og.objects[6].text == "Hello & bye");
    const MapObject& t = og.objects[7];
    CHECK(t.name == "tpl");
    CHECK(t.type == "Coin");
    CHECK(t.x == doctest::Approx(40.0f));
    CHECK(t.width == doctest::Approx(7.0f));
    CHECK(t.templatePath == "o.tx");
    REQUIRE(t.properties.size() == 2);
    CHECK(t.properties[0].value == "over");
}

TEST_CASE("map read: infinite map folds chunks to the painted area") {
    Files fs;
    fs.f["a.tmj"] = R"({"orientation":"orthogonal","width":0,"height":0,"tilewidth":8,"tileheight":8,"infinite":true,
 "tilesets":[{"firstgid":1,"name":"t","tilewidth":8,"tileheight":8,"tilecount":4,"columns":2,"image":"t.png","imagewidth":16,"imageheight":16}],
 "layers":[{"type":"tilelayer","name":"a","chunks":[
   {"x":-2,"y":0,"width":2,"height":2,"data":[0,0,2,0]},
   {"x":0,"y":0,"width":2,"height":2,"data":[0,0,0,3]}]},
  {"type":"tilelayer","name":"b","chunks":[{"x":0,"y":0,"width":2,"height":2,"data":[1,0,0,0]}]}]})";
    auto m = read_tiled_map("a.tmj", fs.options());
    REQUIRE(m.ok());
    CHECK(m->infinite);
    CHECK(m->originCol == -2);
    CHECK(m->originRow == 0);
    CHECK(m->width == 4);  // columns -2 .. 1 (tile 3 at column 1)
    CHECK(m->height == 2);
    const auto& a = m->layers[0].tiles;
    REQUIRE(a.size() == 8);
    CHECK(a[0 * 4 + 0] == 0);
    CHECK(a[1 * 4 + 0] == 2);  // chunk at x=-2: row 1, col -2
    CHECK(a[1 * 4 + 3] == 3);
    CHECK(m->layers[1].tiles[0 * 4 + 2] == 1);
}

TEST_CASE("map read: hexagonal and unknown orientations") {
    Files fs;
    fs.f["h.tmj"] = tmj("[1,2,3,0,0,0]");
    fs.f["h.tmj"].replace(fs.f["h.tmj"].find("orthogonal"), 10, "hexagonal");
    auto m = read_tiled_map("h.tmj", fs.options());
    REQUIRE(m.ok());
    CHECK(m->orientation == Orientation::Hexagonal);
    CHECK(has_warning(*m, "hexagonal"));
    fs.f["x.tmj"] = tmj("[1,2,3,0,0,0]");
    fs.f["x.tmj"].replace(fs.f["x.tmj"].find("orthogonal"), 10, "orthogonl");
    auto bad = read_tiled_map("x.tmj", fs.options());
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("orthogonal") != std::string::npos);
}

TEST_CASE("map read: hostile tile data") {
    Files fs;
    const std::string raw = le_bytes(kRaw);
    const std::string good = b64(raw);
    // truncated base64
    fs.f["t.tmj"] = tmj("\"" + good.substr(0, good.size() - 3) + "\"", R"("encoding":"base64",)");
    auto t = read_tiled_map("t.tmj", fs.options());
    REQUIRE_FALSE(t.ok());
    CHECK(t.error().message.find("/layers/0/data") != std::string::npos);
    // wrong length (uncompressed and csv and array)
    fs.f["l.tmj"] = tmj("\"" + b64(raw + "abcd") + "\"", R"("encoding":"base64",)");
    CHECK_FALSE(read_tiled_map("l.tmj", fs.options()).ok());
    fs.f["c.tmj"] = tmj("\"1,2,3\"", R"("encoding":"csv",)");
    CHECK_FALSE(read_tiled_map("c.tmj", fs.options()).ok());
    fs.f["r.tmj"] = tmj("[1,2,3]");
    CHECK_FALSE(read_tiled_map("r.tmj", fs.options()).ok());
    // a zlib bomb: 8 MB of zeros for a 3 x 2 layer
    const std::string bomb = zlib_compress(std::string(8 << 20, '\0'));
    fs.f["b.tmj"] = tmj("\"" + b64(bomb) + "\"", R"("encoding":"base64","compression":"zlib",)");
    auto b = read_tiled_map("b.tmj", fs.options());
    REQUIRE_FALSE(b.ok());
    CHECK(b.error().message.find("cannot be unpacked") != std::string::npos);
    // a layer size far over the limit is refused before anything is allocated
    fs.f["big.tmj"] = tmj("[]", "", 100000, 100000);
    CHECK_FALSE(read_tiled_map("big.tmj", fs.options()).ok());
    // garbage gzip and unknown compression
    fs.f["g.tmj"] = tmj("\"" + good + "\"", R"("encoding":"base64","compression":"gzip",)");
    CHECK_FALSE(read_tiled_map("g.tmj", fs.options()).ok());
    fs.f["u.tmj"] = tmj("\"" + good + "\"", R"("encoding":"base64","compression":"lzma",)");
    CHECK_FALSE(read_tiled_map("u.tmj", fs.options()).ok());
}

TEST_CASE("map read: tileset ranges that overlap are refused") {
    Files fs;
    fs.f["o.tmj"] = R"({"orientation":"orthogonal","width":1,"height":1,"tilewidth":8,"tileheight":8,
 "tilesets":[{"firstgid":1,"name":"a","tilewidth":8,"tileheight":8,"tilecount":10,"columns":5,"image":"a.png","imagewidth":40,"imageheight":16},
             {"firstgid":5,"name":"b","tilewidth":8,"tileheight":8,"tilecount":4,"columns":2,"image":"b.png","imagewidth":16,"imageheight":16}],
 "layers":[]})";
    auto m = read_tiled_map("o.tmj", fs.options());
    REQUIRE_FALSE(m.ok());
    CHECK(m.error().message.find("overlap") != std::string::npos);
}

TEST_CASE("map read: tmx hostile xml and wrong root") {
    Files fs;
    fs.f["a.tmx"] = "<map width=\"1\"";
    auto a = read_tiled_map("a.tmx", fs.options());
    REQUIRE_FALSE(a.ok());
    CHECK(a.error().message.find("a.tmx:1:") != std::string::npos);
    fs.f["b.tmx"] = "<tileset name=\"x\"/>";
    CHECK_FALSE(read_tiled_map("b.tmx", fs.options()).ok());
    CHECK_FALSE(read_map_file("nope.txt", fs.options()).ok());
    CHECK_FALSE(read_tiled_map("missing.tmj", fs.options()).ok());
}

TEST_CASE("map read: reads real files from disk") {
    auto dir = fs::make_temp_dir("fa_map_read");
    REQUIRE(dir.ok());
    const std::string base = dir->generic_string();
    REQUIRE(fs::write_text(base + "/a.tmj", tmj("[1,2,3,0,0,0]")).ok());
    auto m = read_map_file(base + "/a.tmj");
    REQUIRE(m.ok());
    REQUIRE(m->size() == 1);
    CHECK((*m)[0].layers[0].tiles[1] == 2);
    CHECK((*m)[0].tilesets[0].imagePath == base + "/t.png");
    std::error_code ec;
    fs::remove_tree(*dir, ec);
}

namespace {
const char* kLdtk = R"({
 "jsonVersion":"1.5.3","defaultGridSize":16,"externalLevels":false,
 "defs":{
  "layers":[
   {"uid":1,"identifier":"Entities","type":"Entities","gridSize":16},
   {"uid":2,"identifier":"Auto","type":"AutoLayer","gridSize":16,"tilesetDefUid":10,"autoSourceLayerDefUid":3,"parallaxFactorX":0.25,
    "autoRuleGroups":[{"uid":50,"name":"walls","active":true,"isOptional":false,"rules":[
      {"uid":60,"active":true,"size":3,"pattern":[0,0,0,0,1,0,0,-1000000,0],"tileRectsIds":[[4],[5]],"chance":0.5,"flipX":true,"breakOnMatch":true,
       "xModulo":2,"yModulo":1,"xOffset":1,"yOffset":0,"tileMode":"Single","outOfBoundsValue":0},
      {"uid":61,"active":true,"size":3,"pattern":[0,0,0],"tileRectsIds":[[1]]}]}]},
   {"uid":3,"identifier":"Ground","type":"IntGrid","gridSize":16,"tilesetDefUid":10,
    "intGridValues":[{"value":1,"identifier":"wall","color":"#FF0000"},{"value":2,"identifier":"water","color":"#0000FF"}],"autoRuleGroups":[]}
  ],
  "tilesets":[{"uid":10,"identifier":"Tiles","relPath":"tiles.png","pxWid":64,"pxHei":32,"tileGridSize":16,"spacing":0,"padding":0,"__cWid":4,"__cHei":2,
     "customData":[{"tileId":2,"data":"solid"}],"enumTags":[{"enumValueId":"Stone","tileIds":[0,1]}]},
     {"uid":11,"identifier":"Other","relPath":null,"pxWid":16,"pxHei":16,"tileGridSize":16,"__cWid":1,"__cHei":1}],
  "enums":[{"uid":20,"identifier":"Kind","values":[{"id":"A"},{"id":"B"}]}]},
 "levels":[
  {"identifier":"Level_0","iid":"aaa","uid":100,"worldX":32,"worldY":64,"pxWid":64,"pxHei":32,"__bgColor":"#112233",
   "fieldInstances":[{"__identifier":"title","__type":"String","__value":"hi"}],
   "layerInstances":[
    {"__identifier":"Entities","__type":"Entities","__cWid":4,"__cHei":2,"__gridSize":16,"layerDefUid":1,"visible":true,"__opacity":1,
     "entityInstances":[{"__identifier":"Player","iid":"e1","width":16,"height":24,"px":[16,32],"__pivot":[0.5,1],"__tags":["hero"],"__smartColor":"#00FF00",
        "__tile":{"tilesetUid":10,"x":0,"y":0,"w":16,"h":16},
        "fieldInstances":[{"__identifier":"hp","__type":"Int","__value":3},{"__identifier":"kind","__type":"LocalEnum.Kind","__value":"B"},
          {"__identifier":"tags","__type":"Array<String>","__value":["x","y"]},{"__identifier":"c","__type":"Color","__value":"#FF8800"},
          {"__identifier":"ref","__type":"EntityRef","__value":{"entityIid":"e2","layerIid":"l","levelIid":"aaa","worldIid":"w"}}]}]},
    {"__identifier":"Auto","__type":"AutoLayer","__cWid":4,"__cHei":2,"__gridSize":16,"__tilesetDefUid":10,"layerDefUid":2,"__opacity":0.5,"visible":true,
     "autoLayerTiles":[{"px":[0,0],"src":[0,0],"f":1,"t":0},{"px":[48,16],"src":[16,16],"f":3,"t":5}]},
    {"__identifier":"Ground","__type":"IntGrid","__cWid":4,"__cHei":2,"__gridSize":16,"__tilesetDefUid":10,"layerDefUid":3,"visible":true,"__opacity":1,
     "intGridCsv":[1,1,0,2, 0,0,2,2],"autoLayerTiles":[]}]},
  {"identifier":"Level_1","iid":"bbb","uid":101,"worldX":0,"worldY":0,"pxWid":32,"pxHei":32,"layerInstances":null,"externalRelPath":"lv/Level_1.ldtkl"}]})";

const char* kLdtkLevel = R"({"identifier":"Level_1","iid":"bbb","uid":101,"worldX":0,"worldY":0,"pxWid":32,"pxHei":32,
 "layerInstances":[{"__identifier":"Ground","__type":"IntGrid","__cWid":2,"__cHei":2,"__gridSize":16,"layerDefUid":3,"visible":true,"intGridCsv":[1,0,0,1],"__opacity":1},
  {"__identifier":"Tiles","__type":"Tiles","__cWid":2,"__cHei":2,"__gridSize":16,"__tilesetDefUid":10,"layerDefUid":2,"visible":true,"__opacity":1,
   "gridTiles":[{"px":[0,0],"src":[0,0],"f":0,"t":1},{"px":[0,0],"src":[0,0],"f":2,"t":3},{"px":[100,0],"src":[0,0],"f":0,"t":1}]}]})";
}  // namespace

TEST_CASE("map read: ldtk levels, intgrid, auto rules, entities, external levels") {
    Files fs;
    fs.f["p/a.ldtk"] = kLdtk;
    fs.f["p/lv/Level_1.ldtkl"] = kLdtkLevel;
    auto all = read_ldtk_project("p/a.ldtk", fs.options());
    REQUIRE(all.ok());
    REQUIRE(all->size() == 2);
    const MapModel& m = (*all)[0];
    CHECK(m.name == "Level_0");
    CHECK(m.levelIid == "aaa");
    CHECK(m.worldX == 32);
    CHECK(m.backgroundColor == "#112233");
    CHECK(m.width == 4);
    CHECK(m.height == 2);
    CHECK(m.tileWidth == 16);
    REQUIRE(m.properties.size() == 1);
    REQUIRE(m.tilesets.size() == 2);
    CHECK(m.tilesets[0].firstGid == 1);
    CHECK(m.tilesets[0].tileCount == 8);
    CHECK(m.tilesets[0].imagePath == "p/tiles.png");
    CHECK(m.tilesets[1].firstGid == 9);
    CHECK(m.tilesets[1].imagePath.empty());
    CHECK(has_warning(m, "internal atlas"));
    REQUIRE(m.tilesets[0].find_tile(2) != nullptr);
    CHECK(m.tilesets[0].find_tile(2)->properties[0].value == "solid");
    CHECK(m.tilesets[0].find_tile(0)->tags[0] == "Stone");
    REQUIRE(m.enums.size() == 1);
    CHECK(m.enums[0].values.size() == 2);
    // layers are bottom first: Ground, Auto, Entities
    REQUIRE(m.layers.size() == 3);
    const MapLayer& ground = m.layers[0];
    CHECK(ground.kind == LayerKind::IntGrid);
    CHECK(ground.name == "Ground");
    CHECK(ground.intGrid == std::vector<std::int32_t>{1, 1, 0, 2, 0, 0, 2, 2});
    REQUIRE(ground.intGridValues.size() == 2);
    CHECK(ground.intGridValues[1].name == "water");
    CHECK(ground.intGridValues[0].color == "#ff0000");
    const MapLayer& autol = m.layers[1];
    CHECK(autol.kind == LayerKind::Tiles);
    CHECK(autol.autoSource == "Ground");
    CHECK(autol.opacity == doctest::Approx(0.5f));
    CHECK(autol.parallaxX == doctest::Approx(0.75f));
    CHECK(autol.tiles[0] == (1 | kTileFlipX));
    CHECK(autol.tiles[1 * 4 + 3] == ((1 + 5) | kTileFlipX | kTileFlipY));
    REQUIRE(autol.ruleGroups.size() == 1);
    REQUIRE(autol.ruleGroups[0].rules.size() == 1);  // the second rule has a pattern of the wrong size and is left out
    const MapAutoRule& r = autol.ruleGroups[0].rules[0];
    CHECK(r.size == 3);
    CHECK(r.pattern[7] == -kAutoRuleAnything);
    CHECK(r.tileRects.size() == 2);
    CHECK(r.chance == doctest::Approx(0.5));
    CHECK(r.flipX);
    CHECK(r.xModulo == 2);
    CHECK(r.xOffset == 1);
    CHECK(r.hasOutOfBoundsValue);
    CHECK(has_warning(m, "pattern of 3 values"));
    const MapLayer& ents = m.layers[2];
    CHECK(ents.kind == LayerKind::Objects);
    REQUIRE(ents.objects.size() == 1);
    const MapObject& p = ents.objects[0];
    CHECK(p.type == "Player");
    CHECK(p.iid == "e1");
    CHECK(p.x == doctest::Approx(16.0f));
    CHECK(p.pivotY == doctest::Approx(1.0f));
    CHECK(p.tags[0] == "hero");
    CHECK(p.tileTilesetUid == 10);
    REQUIRE(p.properties.size() == 5);
    CHECK(p.properties[0].type == PropertyType::Int);
    CHECK(p.properties[1].type == PropertyType::Enum);
    CHECK(p.properties[1].typeName == "Kind");
    CHECK(p.properties[2].type == PropertyType::Array);
    CHECK(p.properties[3].value == "#ff8800");
    CHECK(p.properties[4].type == PropertyType::Object);
    CHECK(p.properties[4].value == "e2");
    // the external level
    const MapModel& l1 = (*all)[1];
    CHECK(l1.name == "Level_1");
    REQUIRE(l1.layers.size() == 2);
    const MapLayer& tiles = l1.layers[0];
    REQUIRE(tiles.tiles.size() == 4);
    CHECK(tiles.tiles[0] == ((1 + 3) | kTileFlipY));
    CHECK(has_warning(l1, "more than one tile"));
    CHECK(has_warning(l1, "outside the layer"));
    // a level filter
    MapReadOptions only = fs.options();
    only.levels = {"Level_1"};
    auto one = read_ldtk_project("p/a.ldtk", only);
    REQUIRE(one.ok());
    CHECK(one->size() == 1);
    only.levels = {"Level_9"};
    auto none = read_ldtk_project("p/a.ldtk", only);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().to_string().find("Level_") != std::string::npos);
}

TEST_CASE("map read: ldtk hostile input") {
    Files fs;
    fs.f["a.ldtk"] = R"({"nothing":true})";
    CHECK_FALSE(read_ldtk_project("a.ldtk", fs.options()).ok());
    fs.f["b.ldtk"] = R"({"jsonVersion":"1","levels":[{"identifier":"L","pxWid":16,"pxHei":16,"layerInstances":[
      {"__identifier":"G","__type":"IntGrid","__cWid":2,"__cHei":2,"__gridSize":8,"intGridCsv":[1,2,3]}]}]})";
    auto b = read_ldtk_project("b.ldtk", fs.options());
    REQUIRE_FALSE(b.ok());
    CHECK(b.error().message.find("/levels/0/layerInstances/0/intGridCsv") != std::string::npos);
    fs.f["c.ldtk"] = R"({"jsonVersion":"1","levels":[{"identifier":"L","pxWid":16,"pxHei":16,"layerInstances":[
      {"__identifier":"G","__type":"IntGrid","__cWid":100000,"__cHei":100000,"__gridSize":8}]}]})";
    CHECK_FALSE(read_ldtk_project("c.ldtk", fs.options()).ok());
    fs.f["d.ldtk"] =
        R"({"jsonVersion":"1","levels":[{"identifier":"L","pxWid":16,"pxHei":16,"layerInstances":null,"externalRelPath":"../../etc/L.ldtkl"}]})";
    CHECK_FALSE(read_ldtk_project("d.ldtk", fs.options()).ok());
    CHECK_FALSE(read_ldtk_project("missing.ldtk", fs.options()).ok());
}

TEST_CASE("map read: references with backslashes, UNC, drive-relative and parent paths") {
    Files fs;
    fs.f["m/a.tmj"] = R"({"orientation":"orthogonal","width":1,"height":1,"tilewidth":8,"tileheight":8,
 "tilesets":[{"firstgid":1,"source":"sub\\ok.tsj"},{"firstgid":10,"source":"..\\..\\x.tsj"},{"firstgid":20,"source":"C:foo.tsj"},
             {"firstgid":30,"source":"\\\\host\\share\\x.tsj"},
             {"firstgid":40,"name":"i","tilewidth":8,"tileheight":8,"tilecount":1,"columns":1,"image":"..\\..\\pic.png","imagewidth":8,"imageheight":8}],
 "layers":[{"type":"objectgroup","name":"o","objects":[{"id":1,"x":0,"y":0,"template":"..\\..\\o.tx"}]}]})";
    fs.f["m/sub/ok.tsj"] =
        R"({"name":"ok","tilewidth":8,"tileheight":8,"tilecount":1,"columns":1,"image":"p.png","imagewidth":8,"imageheight":8})";
    auto m = read_tiled_map("m/a.tmj", fs.options());
    REQUIRE(m.ok());
    REQUIRE(m->tilesets.size() == 2);
    CHECK(m->tilesets[0].name == "ok");
    CHECK(m->tilesets[0].imagePath == "m/sub/p.png");
    CHECK(m->tilesets[1].name == "i");
    CHECK(m->tilesets[1].imagePath.empty());
    CHECK(has_warning(*m, "'..\\..\\x.tsj'"));
    CHECK(has_warning(*m, "'C:foo.tsj'"));
    CHECK(has_warning(*m, "'\\\\host\\share\\x.tsj'"));
    CHECK(has_warning(*m, "'..\\..\\pic.png'"));
    CHECK(has_warning(*m, "'..\\..\\o.tx'"));
    REQUIRE(m->layers.size() == 1);
    CHECK(m->layers[0].objects.size() == 1);
    // the map's own UNC path keeps its two slashes
    fs.f["//host/share/a.tmj"] = tmj("[1,2,3,0,0,0]");
    auto unc = read_tiled_map("\\\\host\\share\\a.tmj", fs.options());
    REQUIRE(unc.ok());
    CHECK(unc->layers[0].tiles[1] == 2);
}

TEST_CASE("map read: a zstd bomb is refused") {
    Files fs;
    const std::string zeros(8 << 20, '\0');
    auto z = compress(std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(zeros.data()), zeros.size()),
                      CompressOptions{Codec::Zstd, 3});
    REQUIRE(z.ok());
    fs.f["z.tmj"] =
        tmj("\"" + base64_encode(z->data(), z->size()) + "\"", R"("encoding":"base64","compression":"zstd",)");
    auto m = read_tiled_map("z.tmj", fs.options());
    REQUIRE_FALSE(m.ok());
    CHECK(m.error().message.find("/layers/0/data") != std::string::npos);
}

TEST_CASE("map read: xml element limit and entities of a DOCTYPE") {
    XmlLimits lim;
    lim.maxNodes = 100;
    std::string doc = "<a>";
    for (int i = 0; i < 200; ++i) doc += "<b/>";
    auto r = parse_xml(doc + "</a>", "f.tmx", lim);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("more than 100 elements") != std::string::npos);
    CHECK(r.error().hint.find("CSV") != std::string::npos);
    // an entity declared in the DOCTYPE is never expanded (no billion laughs)
    auto e = parse_xml("<!DOCTYPE m [<!ENTITY x \"BOOM\">]><m v=\"&x;\"/>", "f.tmx");
    CHECK_FALSE(e.ok());
    auto t = parse_xml("<!DOCTYPE m [<!ENTITY x \"BOOM\">]><m>&x;</m>", "f.tmx");
    CHECK_FALSE(t.ok());
}

TEST_CASE("map read: ldtk limits count all levels together; an IntGrid without values is not allocated") {
    Files fs;
    std::string levels;
    for (int i = 0; i < 50; ++i) {
        if (i) levels += ",";
        levels +=
            R"({"identifier":"L)" + std::to_string(i) +
            R"(","pxWid":128,"pxHei":128,"layerInstances":[{"__identifier":"G","__type":"IntGrid","__cWid":16,"__cHei":16,"__gridSize":8,"intGridCsv":[]}]})";
    }
    fs.f["a.ldtk"] = R"({"jsonVersion":"1","levels":[)" + levels + "]}";
    MapReadOptions opt = fs.options();
    opt.mapLimits.maxTotalCells = 1000;  // one level has 256 cells: four levels fit, fifty do not
    auto r = read_ldtk_project("a.ldtk", opt);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("cells together") != std::string::npos);
    opt.mapLimits.maxTotalCells = 1u << 20;
    auto ok = read_ldtk_project("a.ldtk", opt);
    REQUIRE(ok.ok());
    CHECK(ok->size() == 50);
    // a big grid with no intGridCsv stays empty
    fs.f["b.ldtk"] = R"({"jsonVersion":"1","levels":[{"identifier":"L","pxWid":32000,"pxHei":32000,"layerInstances":[
      {"__identifier":"G","__type":"IntGrid","__cWid":4000,"__cHei":4000,"__gridSize":8}]}]})";
    auto big = read_ldtk_project("b.ldtk", fs.options());
    REQUIRE(big.ok());
    CHECK((*big)[0].layers[0].intGrid.empty());
    CHECK((*big)[0].layers[0].width == 4000);
    // absurd numbers in grid size, spacing and padding do not overflow
    fs.f["c.ldtk"] =
        R"({"jsonVersion":"1","defaultGridSize":2147483647,"defs":{"tilesets":[{"uid":1,"identifier":"T","relPath":"t.png",
      "pxWid":1000,"pxHei":1000,"tileGridSize":16,"spacing":2147483647,"padding":2147483647}]},
      "levels":[{"identifier":"L","pxWid":16,"pxHei":16,"layerInstances":[
      {"__identifier":"G","__type":"IntGrid","__cWid":2,"__cHei":2,"__gridSize":2147483647,"intGridCsv":[1,2,3,4]}]}]})";
    CHECK(read_ldtk_project("c.ldtk", fs.options()).ok());
}

TEST_CASE("map read: huge gid in tmx and template property merge") {
    Files fs;
    fs.f["a.tmx"] = R"(<map orientation="orthogonal" width="2" height="1" tilewidth="8" tileheight="8">
<layer id="1" name="g" width="2" height="1"><data><tile gid="1e300"/><tile gid="-5"/></data></layer></map>)";
    auto m = read_tiled_map("a.tmx", fs.options());
    REQUIRE(m.ok());
    // 1e300 is clamped to the largest gid (4294967295), and a negative one reads as 0 (an empty cell): the same as writing them.
    fs.f["c.tmx"] = R"(<map orientation="orthogonal" width="2" height="1" tilewidth="8" tileheight="8">
<layer id="1" name="g" width="2" height="1"><data><tile gid="4294967295"/><tile gid="0"/></data></layer></map>)";
    auto clamped = read_tiled_map("c.tmx", fs.options());
    REQUIRE(clamped.ok());
    REQUIRE(m->layers.size() == 1);
    REQUIRE(m->layers[0].tiles.size() == 2);
    CHECK(m->layers[0].tiles == clamped->layers[0].tiles);
    fs.f["o.tx"] =
        R"(<template><object name="t" width="1" height="1"><properties><property name="k" value="a"/><property name="k" value="b"/></properties></object></template>)";
    fs.f["b.tmx"] = R"(<map orientation="orthogonal" width="1" height="1" tilewidth="8" tileheight="8">
<objectgroup id="1" name="o"><object id="1" template="o.tx" x="0" y="0"/></objectgroup></map>)";
    MapReadOptions opt = fs.options();
    opt.mapLimits.maxProperties =
        2;  // the template's two properties and the instance's none: counted once, not twice over
    auto b = read_tiled_map("b.tmx", opt);
    CHECK(b.ok());
    opt.mapLimits.maxProperties = 1;
    CHECK_FALSE(read_tiled_map("b.tmx", opt).ok());
}
