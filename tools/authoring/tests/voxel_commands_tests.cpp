// The voxel.* document commands (tools/authoring/src/voxel_commands.cpp): every command edits a temp project's *.voxel.json, reports
// `changed`, writes nothing on dryRun, returns a `restore` call that brings the exact bytes back and names the JSON pointer of a bad argument.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <sstream>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/voxel_doc.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_voxcmd_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "Voxel Commands Test", "id": "com.example.voxcmd",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::string text(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        std::stringstream ss;
        ss << in.rdbuf();
        return ss.str();
    }
    bool has(const std::string& rel) const { return stdfs::exists(dir / rel); }
    void write(const std::string& rel, const std::string& bytes) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << bytes;
    }
};

std::string base64(const std::vector<std::uint8_t>& d) {
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < d.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(d[i]) << 16) | (i + 1 < d.size() ? std::uint32_t(d[i + 1]) << 8 : 0) |
                                (i + 2 < d.size() ? d[i + 2] : 0);
        out += t[(v >> 18) & 63];
        out += t[(v >> 12) & 63];
        out += i + 1 < d.size() ? t[(v >> 6) & 63] : '=';
        out += i + 2 < d.size() ? t[v & 63] : '=';
    }
    return out;
}

// A unit cube [0,1]^3 as a glTF with an embedded buffer (8 vertices, 12 triangles, a red material).
std::string cube_gltf() {
    std::vector<std::uint8_t> buf;
    const float pos[8][3] = {{0, 0, 0}, {1, 0, 0}, {1, 1, 0}, {0, 1, 0}, {0, 0, 1}, {1, 0, 1}, {1, 1, 1}, {0, 1, 1}};
    for (auto& p : pos)
        for (float f : p) {
            std::uint8_t b[4];
            std::memcpy(b, &f, 4);
            buf.insert(buf.end(), b, b + 4);
        }
    const std::uint16_t idx[36] = {0, 2, 1, 0, 3, 2, 4, 5, 6, 4, 6, 7, 0, 1, 5, 0, 5, 4,
                                   3, 6, 2, 3, 7, 6, 0, 4, 7, 0, 7, 3, 1, 2, 6, 1, 6, 5};
    for (std::uint16_t i : idx) {
        buf.push_back(std::uint8_t(i & 255));
        buf.push_back(std::uint8_t(i >> 8));
    }
    return R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1,"material":0}]}],
      "materials":[{"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1]}}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":8,"type":"VEC3","min":[0,0,0],"max":[1,1,1]},
                   {"bufferView":1,"componentType":5123,"count":36,"type":"SCALAR"}],
      "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":96},{"buffer":0,"byteOffset":96,"byteLength":72}],
      "buffers":[{"byteLength":168,"uri":"data:application/octet-stream;base64,)" +
           base64(buf) + R"("}]})";
}

struct Fixture {
    TempProject p;
    Engine e;
    Fixture() {
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    CommandResult call(const char* name, Json args) { return e.commands().call(name, args); }
    CommandResult ok(const char* name, Json args) {
        auto r = call(name, std::move(args));
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r;
    }
    std::string err(const char* name, Json args) {
        auto r = call(name, std::move(args));
        REQUIRE_FALSE_MESSAGE(r.ok, name);
        return r.error.dump();
    }
    CommandResult undo(const Json& restore) {
        auto r = call(restore["command"].get<std::string>().c_str(), restore["args"]);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r;
    }
};

const char* kDoc = "assets/voxels/a.voxel.json";

}  // namespace

TEST_CASE("voxel.create writes a document that loads; overwrite and dryRun behave; every argument is documented") {
    Fixture f;
    for (const char* n :
         {"voxel.create",       "voxel.set",          "voxel.box",       "voxel.sphere",    "voxel.fill",
          "voxel.extrude_face", "voxel.mirror",       "voxel.paint",     "voxel.boolean",   "voxel.from_heightmap",
          "voxel.from_model",   "voxel.set_palette",  "voxel.add_layer", "voxel.add_frame", "voxel.restore",
          "voxel.info",         "voxel.check",        "voxel.resize",    "voxel.set_layer", "voxel.set_frame",
          "voxel.remove_layer", "voxel.remove_frame", "voxel.set_info"}) {
        const CommandInfo* info = f.e.commands().info(n);
        REQUIRE_MESSAGE(info != nullptr, n);
        CHECK_MESSAGE(info->description.find("Example") != std::string::npos, n);
        CHECK(info->inputSchema["additionalProperties"] == false);
        for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
            CHECK_MESSAGE(it.value().contains("description"), n << " " << it.key());
    }
    auto r = f.ok("voxel.create", Json{{"path", kDoc},
                                       {"size", Json::array({8, 4, 6})},
                                       {"palette", Json::array({"#ff0000", "#00ff00"})},
                                       {"dryRun", true}});
    CHECK_FALSE(f.p.has(kDoc));
    r = f.ok("voxel.create",
             Json{{"path", kDoc}, {"size", Json::array({8, 4, 6})}, {"palette", Json::array({"#ff0000", "#00ff00"})}});
    auto doc = load_voxel_doc((f.p.dir / kDoc).generic_string());
    REQUIRE_MESSAGE(doc.ok(), doc.error().message);
    CHECK((*doc)->size == VoxelCoord{8, 4, 6});
    CHECK(f.err("voxel.create", Json{{"path", kDoc}}).find("already exists") != std::string::npos);
    const std::string bytes = f.p.text(kDoc);
    f.ok("voxel.create", Json{{"path", kDoc}, {"overwrite", true}, {"size", Json::array({2, 2, 2})}});
    CHECK(f.p.text(kDoc) != bytes);
    f.undo(f.ok("voxel.create", Json{{"path", kDoc}, {"overwrite", true}, {"size", Json::array({3, 3, 3})}})
               .result["restore"]);
    {
        auto back = load_voxel_doc((f.p.dir / kDoc).generic_string());
        REQUIRE(back.ok());
        CHECK((*back)->size == VoxelCoord{2, 2, 2});
    }
    // restore of a fresh create deletes the file
    f.undo(f.ok("voxel.create", Json{{"path", "assets/voxels/b.voxel.json"}}).result["restore"]);
    CHECK_FALSE(f.p.has("assets/voxels/b.voxel.json"));
    // errors carry a pointer
    CHECK(f.err("voxel.create", Json{{"path", "assets/voxels/c.voxel.json"}, {"size", Json::array({0, 4, 4})}})
              .find("/size") != std::string::npos);
    CHECK(f.err("voxel.create", Json{{"path", "assets/voxels/c.json"}}).find("/path") != std::string::npos);
    CHECK(f.err("voxel.create", Json{{"path", "assets/voxels/c.voxel.json"}, {"palette", Json::array({"red"})}})
              .find("/palette/0") != std::string::npos);
}

TEST_CASE("voxel cell commands change cells, dryRun writes nothing, and restore brings the exact bytes back") {
    Fixture f;
    f.ok("voxel.create", Json{{"path", kDoc},
                              {"size", Json::array({8, 8, 8})},
                              {"palette", Json::array({"#ff0000", "#00ff00", "#0000ff"})}});
    const std::string empty = f.p.text(kDoc);
    auto run = [&](const char* cmd, Json args) {
        args["path"] = kDoc;
        const std::string before = f.p.text(kDoc);
        Json dry = args;
        dry["dryRun"] = true;
        auto d = f.ok(cmd, dry);
        CHECK_MESSAGE(f.p.text(kDoc) == before, cmd);
        CHECK(d.result["restore"].is_null());
        auto r = f.ok(cmd, args);
        CHECK_MESSAGE(r.result["changed"] == d.result["changed"], cmd);
        CHECK_MESSAGE(r.result["changed"].get<int>() > 0, cmd);
        CHECK_MESSAGE(f.p.text(kDoc) != before, cmd);
        f.undo(r.result["restore"]);
        CHECK_MESSAGE(f.p.text(kDoc) == before, cmd);
        f.ok(cmd, args);  // leave the edit in place for the next one
    };
    run("voxel.set", Json{{"cells", Json::array({Json::array({1, 0, 1, 1}), Json::array({2, 0, 1, 2})})}});
    run("voxel.extrude_face",
        Json{{"cell", Json::array({1, 0, 1})}, {"face", "+y"}, {"layers", 2}, {"sameColorOnly", false}});
    run("voxel.box", Json{{"from", Json::array({0, 0, 0})}, {"to", Json::array({7, 0, 7})}, {"color", 1}});
    run("voxel.sphere", Json{{"center", Json::array({4, 4, 4})}, {"radius", 2}, {"color", 2}});
    run("voxel.fill", Json{{"at", Json::array({0, 7, 0})}, {"color", 3}});
    run("voxel.paint", Json{{"shape", "box"},
                            {"from", Json::array({0, 0, 0})},
                            {"to", Json::array({7, 0, 7})},
                            {"color", 3},
                            {"onlyIndex", 1}});
    run("voxel.mirror", Json{{"axis", "x"}, {"mode", "flip"}});
    // boolean with a second document
    f.ok("voxel.create", Json{{"path", "assets/voxels/o.voxel.json"}, {"size", Json::array({2, 2, 2})}});
    f.ok("voxel.box", Json{{"path", "assets/voxels/o.voxel.json"},
                           {"from", Json::array({0, 0, 0})},
                           {"to", Json::array({1, 1, 1})},
                           {"color", 2}});
    run("voxel.boolean",
        Json{{"other", "assets/voxels/o.voxel.json"}, {"offset", Json::array({5, 5, 5})}, {"mode", "union"}});
    // info and check
    auto info = f.ok("voxel.info", Json{{"path", kDoc}});
    CHECK(info.result["layers"][0]["filledCells"].get<int>() > 0);
    CHECK(f.ok("voxel.check", Json{{"path", kDoc}}).result["ok"] == true);
    CHECK(empty != f.p.text(kDoc));
}

TEST_CASE("voxel commands: layer and frame arguments, errors with pointers and did-you-mean") {
    Fixture f;
    f.ok("voxel.create", Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}, {"palette", Json::array({"#ff0000"})}});
    const std::string base = f.p.text(kDoc);
    auto l = f.ok("voxel.add_layer", Json{{"path", kDoc}, {"name", "leaves"}});
    CHECK(l.result["layer"] == 1);
    auto fr = f.ok("voxel.add_frame", Json{{"path", kDoc}, {"copyFrom", 0}});
    f.ok("voxel.box", Json{{"path", kDoc},
                           {"layer", "leaves"},
                           {"frame", 1},
                           {"from", Json::array({0, 0, 0})},
                           {"to", Json::array({1, 1, 1})},
                           {"color", 1}});
    auto doc = load_voxel_doc((f.p.dir / kDoc).generic_string());
    REQUIRE(doc.ok());
    CHECK((*doc)->grid(1, 1).filled() == 8);
    CHECK((*doc)->grid(0, 1).filled() == 0);
    const std::string e1 = f.err("voxel.box", Json{{"path", kDoc},
                                                   {"layer", "leavs"},
                                                   {"from", Json::array({0, 0, 0})},
                                                   {"to", Json::array({1, 1, 1})},
                                                   {"color", 1}});
    CHECK(e1.find("/layer") != std::string::npos);
    CHECK(e1.find("leaves") != std::string::npos);
    CHECK(f.err("voxel.box", Json{{"path", kDoc},
                                  {"frame", 5},
                                  {"from", Json::array({0, 0, 0})},
                                  {"to", Json::array({1, 1, 1})},
                                  {"color", 1}})
              .find("/frame") != std::string::npos);
    CHECK(f.err("voxel.box",
                Json{{"path", kDoc}, {"from", Json::array({0, 0})}, {"to", Json::array({1, 1, 1})}, {"color", 1}})
              .find("/from") != std::string::npos);
    CHECK(f.err("voxel.box",
                Json{{"path", kDoc}, {"from", Json::array({0, 0, 0})}, {"to", Json::array({1, 1, 1})}, {"color", 300}})
              .find("/color") != std::string::npos);
    CHECK(f.err("voxel.mirror", Json{{"path", kDoc}, {"axis", "w"}}).find("/axis") != std::string::npos);
    CHECK(f.err("voxel.add_layer", Json{{"path", kDoc}, {"name", "leaves"}}).find("/name") != std::string::npos);
    CHECK(f.err("voxel.info", Json{{"path", "assets/voxels/none.voxel.json"}}).find("does not exist") !=
          std::string::npos);
    // undo both additions
    f.undo(fr.result["restore"]);
    f.undo(l.result["restore"]);
    auto d2 = load_voxel_doc((f.p.dir / kDoc).generic_string());
    REQUIRE(d2.ok());
    CHECK((*d2)->layers.size() == 1);
    CHECK((*d2)->frames.size() == 1);
}

TEST_CASE("voxel.set_palette and voxel.from_heightmap") {
    Fixture f;
    f.ok("voxel.create",
         Json{{"path", kDoc}, {"size", Json::array({4, 6, 4})}, {"palette", Json::array({"#ff0000", "#00ff00"})}});
    const std::string base = f.p.text(kDoc);
    auto r = f.ok(
        "voxel.set_palette",
        Json{{"path", kDoc}, {"colors", Json{{"2", "#123456"}}}, {"materials", Json{{"1", Json{{"emissive", 0.5}}}}}});
    CHECK(r.result["changed"] == 2);
    CHECK(f.p.text(kDoc).find("#123456") != std::string::npos);
    f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == base);
    CHECK(f.err("voxel.set_palette", Json{{"path", kDoc}, {"colors", Json{{"0", "#123456"}}}}).find("/colors/0") !=
          std::string::npos);
    CHECK(f.err("voxel.set_palette", Json{{"path", kDoc}, {"materials", Json{{"1", Json{{"emisive", 0.5}}}}}})
              .find("emissive") != std::string::npos);

    Image img;
    img.width = 4;
    img.height = 4;
    img.rgba.assign(64, 255);  // all white: every column full height
    const auto png = encode_png(img);
    f.p.write("assets/maps/h.png", std::string(png.begin(), png.end()));
    auto h = f.ok("voxel.from_heightmap",
                  Json{{"path", kDoc}, {"image", "assets/maps/h.png"}, {"maxHeight", 3}, {"color", 2}});
    CHECK(h.result["changed"] == 48);
    f.undo(h.result["restore"]);
    CHECK(f.p.text(kDoc) == base);
    CHECK(f.err("voxel.from_heightmap", Json{{"path", kDoc}, {"image", "assets/maps/h.png"}, {"color", "nope"}})
              .find("/color") != std::string::npos);
}

TEST_CASE("voxel.from_model voxelises a glTF cube into a document") {
    Fixture f;
    f.p.write("assets/models/cube.gltf", cube_gltf());
    const char* out = "assets/voxels/cube.voxel.json";
    auto dry = f.ok("voxel.from_model",
                    Json{{"path", out}, {"model", "assets/models/cube.gltf"}, {"resolution", 4}, {"dryRun", true}});
    CHECK_FALSE(f.p.has(out));
    auto r = f.ok("voxel.from_model", Json{{"path", out}, {"model", "assets/models/cube.gltf"}, {"resolution", 4}});
    CHECK(r.result["changed"] == dry.result["changed"]);
    CHECK(r.result["changed"] == 64);  // solid 4 x 4 x 4
    auto doc = load_voxel_doc((f.p.dir / out).generic_string());
    REQUIRE_MESSAGE(doc.ok(), doc.error().message);
    CHECK((*doc)->size == VoxelCoord{4, 4, 4});
    CHECK((*doc)->palette[1].r == 255);
    CHECK((*doc)->palette[1].g == 0);
    CHECK(f.err("voxel.from_model", Json{{"path", out}, {"model", "assets/models/cube.gltf"}, {"resolution", 4}})
              .find("already exists") != std::string::npos);
    CHECK(f.err("voxel.from_model", Json{{"path", "assets/voxels/x.voxel.json"}, {"model", "assets/models/cube.gltf"}})
              .find("exactly one") != std::string::npos);
    CHECK(f.err("voxel.from_model",
                Json{{"path", "assets/voxels/x.voxel.json"}, {"model", "assets/models/cube.obj"}, {"resolution", 4}})
              .find("/model") != std::string::npos);
    f.undo(r.result["restore"]);
    CHECK_FALSE(f.p.has(out));
}

TEST_CASE("voxel.from_model warns about a texture that does not load, naming it") {
    Fixture f;
    std::string g = cube_gltf();
    const std::string mat = R"("pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1]})";
    g.replace(g.find(mat), mat.size(),
              R"("pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1],"baseColorTexture":{"index":0}})");
    g.insert(g.rfind('}'), R"(,"textures":[{"source":0}],"images":[{"uri":"gone.png"}])");
    f.p.write("assets/models/tex.gltf", g);
    auto r =
        f.call("voxel.from_model",
               Json{{"path", "assets/voxels/tex.voxel.json"}, {"model", "assets/models/tex.gltf"}, {"resolution", 4}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result.contains("warnings"));
    CHECK(r.result["warnings"][0].get<std::string>().find("gone.png") != std::string::npos);
    // a model without textures has no warnings key
    f.p.write("assets/models/cube.gltf", cube_gltf());
    CHECK_FALSE(
        f.ok("voxel.from_model",
             Json{{"path", "assets/voxels/c.voxel.json"}, {"model", "assets/models/cube.gltf"}, {"resolution", 4}})
            .result.contains("warnings"));
}

TEST_CASE("voxel.from_model warns about an embedded picture it cannot decode only when a submesh would have used it") {
    Fixture f;
    const std::string textured =
        R"({"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1],"baseColorTexture":{"index":0}}})";
    const std::string plain = R"({"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1]}})";
    const std::string pictures =
        R"(,"textures":[{"source":0}],"images":[{"uri":"data:image/png;base64,bm90YXBuZyEh"}]})";
    for (bool drawn : {true, false}) {
        // The picture (9 bytes of text, not an image) is owned by material 0 when drawn, else by material 1, which no primitive uses.
        std::string g = cube_gltf();
        const std::string mats = R"("materials":[{"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1]}}])";
        g.replace(g.find(mats), mats.size(),
                  "\"materials\":[" + (drawn ? textured + "," + plain : plain + "," + textured) + "]");
        g.replace(g.rfind('}'), 1, pictures);
        const std::string name = drawn ? "drawn" : "unused";
        f.p.write("assets/models/" + name + ".gltf", g);
        auto r = f.call("voxel.from_model", Json{{"path", "assets/voxels/" + name + ".voxel.json"},
                                                 {"model", "assets/models/" + name + ".gltf"},
                                                 {"resolution", 4}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        if (drawn) {
            REQUIRE(r.result.contains("warnings"));
            CHECK(r.result["warnings"][0].get<std::string>().find("was not decoded") != std::string::npos);
        } else {
            CHECK_FALSE(r.result.contains("warnings"));
        }
    }
}

TEST_CASE("voxel.resize: anchor, pivot shift, every layer and frame, restore, limits and errors") {
    Fixture f;
    f.ok("voxel.create", Json{{"path", kDoc},
                              {"size", Json::array({4, 4, 4})},
                              {"pivot", Json::array({2, 0, 2})},
                              {"palette", Json::array({"#ff0000"})}});
    f.ok("voxel.add_layer", Json{{"path", kDoc}, {"name", "top"}});
    f.ok("voxel.add_frame", Json{{"path", kDoc}, {"copyFrom", 0}});
    f.ok("voxel.set", Json{{"path", kDoc}, {"cells", Json::array({Json::array({3, 3, 3, 1})})}});
    f.ok("voxel.set",
         Json{{"path", kDoc}, {"layer", "top"}, {"frame", 1}, {"cells", Json::array({Json::array({0, 0, 0, 1})})}});
    const std::string before = f.p.text(kDoc);
    const std::string abs = (f.p.dir / kDoc).generic_string();

    // dryRun: nothing written, no restore, but the same report
    auto dry = f.ok("voxel.resize",
                    Json{{"path", kDoc}, {"size", Json::array({6, 4, 4})}, {"anchor", "max"}, {"dryRun", true}});
    CHECK(f.p.text(kDoc) == before);
    CHECK(dry.result["restore"].is_null());
    CHECK(dry.result["shift"] == Json::array({2, 0, 0}));

    // grow with max on x: cells and pivot move by 2
    auto r =
        f.ok("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({6, 4, 4})}, {"anchor", Json{{"x", "max"}}}});
    CHECK(r.result["droppedCells"] == 0);
    auto doc = load_voxel_doc(abs);
    REQUIRE(doc.ok());
    CHECK((*doc)->size == VoxelCoord{6, 4, 4});
    CHECK((*doc)->pivot.x == 4.0f);
    CHECK((*doc)->grid(0, 0).get(5, 3, 3) == 1);
    CHECK((*doc)->grid(1, 1).get(2, 0, 0) == 1);
    f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == before);

    // shrink with center: the cell at 3 is dropped on y when the middle two rows stay
    auto s =
        f.ok("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({4, 2, 4})}, {"anchor", Json{{"y", "center"}}}});
    CHECK(s.result["shift"] == Json::array({0, -1, 0}));
    CHECK(s.result["droppedCells"] == 2);  // (3,3,3) and (0,0,0) are outside y 1..2
    doc = load_voxel_doc(abs);
    REQUIRE(doc.ok());
    CHECK((*doc)->pivot.y == -1.0f);
    CHECK((*doc)->layers.size() == 2);
    CHECK((*doc)->frames.size() == 2);
    f.undo(s.result["restore"]);
    CHECK(f.p.text(kDoc) == before);

    // the same size changes nothing
    auto same = f.ok("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}});
    CHECK(same.result["changed"] == 0);
    CHECK(same.result["written"] == false);

    // errors with pointers and did-you-mean
    CHECK(f.err("voxel.resize", Json{{"path", kDoc}}).find("size") != std::string::npos);
    CHECK(f.err("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({0, 4, 4})}}).find("/size") !=
          std::string::npos);
    CHECK(f.err("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({1024, 1024, 1024})}}).find("/size") !=
          std::string::npos);
    CHECK(f.err("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}, {"anchor", "midle"}})
              .find("/anchor") != std::string::npos);
    const std::string bad =
        f.err("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}, {"anchor", Json{{"w", "min"}}}});
    CHECK(bad.find("/anchor/w") != std::string::npos);
    // the whole document is limited, not only one grid: 3 layers x 2 frames x 1024 x 128 x 128 cells is over 64 Mi
    f.ok("voxel.add_layer", Json{{"path", kDoc}});
    const std::string three = f.p.text(kDoc);
    CHECK(f.err("voxel.resize", Json{{"path", kDoc}, {"size", Json::array({1024, 128, 128})}}).find("limits") !=
          std::string::npos);
    CHECK(f.p.text(kDoc) == three);
}

TEST_CASE("voxel commands: reads and dry runs need no writeProject, a real edit does") {
    Fixture f;
    f.ok("voxel.create", Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}});
    CommandCapabilityScope scope(capability_sets::game_player());
    CHECK(f.call("voxel.info", Json{{"path", kDoc}}).ok);
    CHECK(f.call("voxel.check", Json{{"path", kDoc}}).ok);
    const std::string before = f.p.text(kDoc);
    CHECK(f.call("voxel.box", Json{{"path", kDoc},
                                   {"from", Json::array({0, 0, 0})},
                                   {"to", Json::array({1, 1, 1})},
                                   {"color", 1},
                                   {"dryRun", true}})
              .ok);
    CHECK(f.p.text(kDoc) == before);
    auto r =
        f.call("voxel.box",
               Json{{"path", kDoc}, {"from", Json::array({0, 0, 0})}, {"to", Json::array({1, 1, 1})}, {"color", 1}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("capability_denied") != std::string::npos);
    CHECK(f.p.text(kDoc) == before);
    // an absolute path is refused for a read
    CHECK_FALSE(f.call("voxel.info", Json{{"path", (f.p.dir / kDoc).generic_string()}}).ok);
}

TEST_CASE("voxel commands: a big edit restores with the previous document, and a corrupt file can be overwritten and "
          "restored") {
    Fixture f;
    f.ok("voxel.create",
         Json{{"path", kDoc}, {"size", Json::array({64, 64, 64})}, {"palette", Json::array({"#ff0000"})}});
    const std::string empty = f.p.text(kDoc);
    auto r =
        f.ok("voxel.box",
             Json{{"path", kDoc}, {"from", Json::array({0, 0, 0})}, {"to", Json::array({63, 63, 63})}, {"color", 1}});
    CHECK(r.result["changed"] == 64 * 64 * 64);
    CHECK(r.result["restore"]["args"].contains("doc"));
    CHECK_FALSE(r.result["restore"]["args"].contains("cells"));
    f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == empty);
    // a corrupt file
    f.p.write("assets/voxels/bad.voxel.json", "{ not json");
    const char* bad = "assets/voxels/bad.voxel.json";
    auto c = f.ok("voxel.create", Json{{"path", bad}, {"overwrite", true}});
    CHECK(c.result["restore"]["args"]["text"] == "{ not json");
    f.undo(c.result["restore"]);
    CHECK(f.p.text(bad) == "{ not json");
    f.p.write("assets/models/cube.gltf", cube_gltf());
    auto m = f.ok("voxel.from_model",
                  Json{{"path", bad}, {"model", "assets/models/cube.gltf"}, {"resolution", 2}, {"overwrite", true}});
    CHECK(m.result["restore"]["args"].contains("text"));
    // voxel.restore {doc} over a corrupt file keeps its text in the restore of the restore
    auto doc = voxel_doc_to_json(*load_voxel_doc((f.p.dir / kDoc).generic_string()).value());
    f.p.write(bad, "garbage");
    auto rr = f.ok("voxel.restore", Json{{"path", bad}, {"doc", doc}});
    CHECK(rr.result["restore"]["args"]["text"] == "garbage");
    f.undo(rr.result["restore"]);
    CHECK(f.p.text(bad) == "garbage");
    // exactly one key
    const std::string e = f.err("voxel.restore", Json{{"path", kDoc}, {"doc", doc}, {"removeLayer", 0}});
    CHECK(e.find("/removeLayer") != std::string::npos);
    CHECK(f.err("voxel.restore", Json{{"path", kDoc}}).find("/doc") != std::string::npos);
}

TEST_CASE("voxel commands: replace_color, layer and frame removal restores, duplicate palette keys, bad numbers") {
    Fixture f;
    f.ok("voxel.create",
         Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}, {"palette", Json::array({"#ff0000", "#00ff00"})}});
    f.ok("voxel.box",
         Json{{"path", kDoc}, {"from", Json::array({0, 0, 0})}, {"to", Json::array({1, 1, 1})}, {"color", 1}});
    auto rc = f.ok("voxel.replace_color", Json{{"path", kDoc}, {"from", 1}, {"to", 2}});
    CHECK(rc.result["changed"] == 8);
    f.undo(rc.result["restore"]);
    CHECK(load_voxel_doc((f.p.dir / kDoc).generic_string()).value()->grid(0, 0).get(0, 0, 0) == 1);
    // layers and frames with drawn cells
    f.ok("voxel.add_layer", Json{{"path", kDoc}});
    auto l = f.ok("voxel.add_layer", Json{{"path", kDoc}});
    CHECK(l.result["name"] == "Layer 3");
    f.ok("voxel.box", Json{{"path", kDoc},
                           {"layer", 1},
                           {"from", Json::array({2, 2, 2})},
                           {"to", Json::array({3, 3, 3})},
                           {"color", 2}});
    f.ok("voxel.add_frame", Json{{"path", kDoc}, {"copyFrom", 0}});
    const std::string full = f.p.text(kDoc);
    auto rl = f.ok("voxel.restore", Json{{"path", kDoc}, {"removeLayer", 1}});
    CHECK(f.p.text(kDoc) != full);
    f.undo(rl.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    auto rf = f.ok("voxel.restore", Json{{"path", kDoc}, {"removeFrame", 1}});
    CHECK(f.p.text(kDoc) != full);
    auto back = f.undo(rf.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    f.undo(back.result["restore"]);  // the restore of that restore removes the frame again
    CHECK(load_voxel_doc((f.p.dir / kDoc).generic_string()).value()->frames.size() == 1);
    // palette keys
    CHECK(f.err("voxel.set_palette", Json{{"path", kDoc}, {"colors", Json{{"1", "#111111"}, {"001", "#222222"}}}})
              .find("twice") != std::string::npos);
    CHECK(f.err("voxel.set_palette", Json{{"path", kDoc}, {"materials", Json{{"1", Json{{"shiny", 1}}}}}})
              .find("/materials/1/shiny") != std::string::npos);
    // numbers
    const Json from = Json::array({0, 0, 0});
    CHECK(f.err("voxel.sphere", Json{{"path", kDoc}, {"center", from}, {"radius", -1}, {"color", 1}}).find("/radius") !=
          std::string::npos);
    CHECK(f.err("voxel.sphere", Json{{"path", kDoc}, {"center", from}, {"radius", 100000000}, {"color", 1}})
              .find("/radius") != std::string::npos);
    CHECK(
        f.err("voxel.sphere", Json{{"path", kDoc}, {"center", from}, {"radius", 1.5}, {"color", 1}}).find("/radius") !=
        std::string::npos);
    CHECK(f.err("voxel.box",
                Json{{"path", kDoc}, {"from", Json::array({0, 0, 99999999999LL})}, {"to", from}, {"color", 1}})
              .find("/from/2") != std::string::npos);
    CHECK(f.err("voxel.set", Json{{"path", kDoc}, {"cells", Json::array({Json::array({0.5, 0, 0, 1})})}})
              .find("/cells/0/0") != std::string::npos);
    CHECK(f.err("voxel.set", Json{{"path", kDoc}, {"cells", Json::array({Json::array({-100000000000LL, 0, 0, 1})})}})
              .find("/cells/0/0") != std::string::npos);
}

TEST_CASE(
    "voxel.set_layer, set_frame, remove_layer, remove_frame and set_info: effects, errors and restore round trips") {
    Fixture f;
    f.ok("voxel.create", Json{{"path", kDoc}, {"size", Json::array({4, 4, 4})}, {"palette", Json::array({"#ff0000"})}});
    f.ok("voxel.add_layer", Json{{"path", kDoc}, {"name", "leaves"}});
    f.ok("voxel.add_frame", Json{{"path", kDoc}, {"copyFrom", 0}});
    f.ok("voxel.box", Json{{"path", kDoc},
                           {"layer", "leaves"},
                           {"frame", 1},
                           {"from", Json::array({0, 0, 0})},
                           {"to", Json::array({1, 1, 1})},
                           {"color", 1}});
    const std::string full = f.p.text(kDoc);
    auto load = [&] { return load_voxel_doc((f.p.dir / kDoc).generic_string()).value(); };

    // set_layer: rename and hide, one restore for both
    auto r = f.ok("voxel.set_layer", Json{{"path", kDoc}, {"layer", "leaves"}, {"name", "crown"}, {"visible", false}});
    CHECK(r.result["changed"] == 1);
    CHECK(load()->layers[1].name == "crown");
    CHECK_FALSE(load()->layers[1].visible);
    // The restore is the same command with the old values, not the whole document.
    CHECK(r.result["restore"]["command"] == "voxel.set_layer");
    CHECK_FALSE(r.result["restore"]["args"].contains("doc"));
    CHECK(r.result["restore"]["args"]["name"] == "leaves");
    CHECK(r.result["restore"]["args"]["visible"] == true);
    CHECK(r.result["restore"].dump().size() < 200);
    auto undone = f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    CHECK(undone.result["restore"]["command"] == "voxel.set_layer");  // and undoing the undo is light too
    f.undo(undone.result["restore"]);
    CHECK(load()->layers[1].name == "crown");
    f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    CHECK(f.ok("voxel.set_layer", Json{{"path", kDoc}, {"layer", 1}, {"name", "leaves"}}).result["restore"].is_null());
    const std::string dry =
        f.ok("voxel.set_layer", Json{{"path", kDoc}, {"layer", 0}, {"visible", false}, {"dryRun", true}}).result.dump();
    CHECK(f.p.text(kDoc) == full);
    CHECK(dry.find("\"written\":false") != std::string::npos);
    CHECK(f.err("voxel.set_layer", Json{{"path", kDoc}, {"layer", 0}, {"name", "leaves"}}).find("/name") !=
          std::string::npos);
    CHECK(f.err("voxel.set_layer", Json{{"path", kDoc}, {"layer", "leavs"}, {"name", "x"}}).find("leaves") !=
          std::string::npos);
    CHECK(f.err("voxel.set_layer", Json{{"path", kDoc}, {"layer", 7}, {"name", "x"}}).find("/layer") !=
          std::string::npos);
    CHECK(f.err("voxel.set_layer", Json{{"path", kDoc}, {"name", "x"}}).find("layer") != std::string::npos);
    CHECK(f.err("voxel.set_layer", Json{{"path", kDoc}, {"layer", 0}}).find("nothing to change") != std::string::npos);

    // set_frame
    auto fr = f.ok("voxel.set_frame", Json{{"path", kDoc}, {"frame", 1}, {"duration", 0.5}});
    CHECK(load()->frames[1].duration == 0.5f);
    CHECK(fr.result["restore"]["command"] == "voxel.set_frame");
    CHECK_FALSE(fr.result["restore"]["args"].contains("doc"));
    f.undo(fr.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    CHECK(f.err("voxel.set_frame", Json{{"path", kDoc}, {"frame", 2}, {"duration", 1}}).find("/frame") !=
          std::string::npos);
    CHECK(f.err("voxel.set_frame", Json{{"path", kDoc}, {"frame", 0}, {"duration", 0}}).find("/duration") !=
          std::string::npos);
    // A hand-written duration the parser accepts (above 0) is one the restore can set back.
    {
        Json hand = Json::parse(full);
        hand["frames"][1]["duration"] = 0.0005;
        f.p.write(kDoc, hand.dump());
        const std::string handText = f.p.text(kDoc);
        auto tiny = f.ok("voxel.set_frame", Json{{"path", kDoc}, {"frame", 1}, {"duration", 0.5}});
        CHECK(load()->frames[1].duration == 0.5f);
        f.undo(tiny.result["restore"]);
        CHECK(load()->frames[1].duration == 0.0005f);
        f.p.write(kDoc, full);
    }

    // set_info
    auto info = f.ok("voxel.set_info", Json{{"path", kDoc}, {"voxelSize", 0.25}, {"pivot", Json::array({1.5, 0, 2})}});
    CHECK(load()->voxelSize == 0.25f);
    CHECK(load()->pivot.x == 1.5f);
    CHECK(info.result["restore"]["command"] == "voxel.set_info");
    CHECK_FALSE(info.result["restore"]["args"].contains("doc"));
    f.undo(info.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    CHECK(f.err("voxel.set_info", Json{{"path", kDoc}}).find("nothing to change") != std::string::npos);
    CHECK(f.err("voxel.set_info", Json{{"path", kDoc}, {"voxelSize", 0}}).find("/voxelSize") != std::string::npos);
    CHECK(f.err("voxel.set_info", Json{{"path", kDoc}, {"pivot", Json::array({1, 2})}}).find("/pivot") !=
          std::string::npos);

    // remove_layer and remove_frame: cells and position come back; the last one is refused
    auto rl = f.ok("voxel.remove_layer", Json{{"path", kDoc}, {"layer", 0}});
    CHECK(load()->layers.size() == 1);
    CHECK(load()->layers[0].name == "leaves");
    CHECK(load()->grid(1, 0).get(0, 0, 0) == 1);
    f.undo(rl.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    auto rf = f.ok("voxel.remove_frame", Json{{"path", kDoc}, {"frame", 0}});
    CHECK(load()->frames.size() == 1);
    CHECK(load()->grid(0, 1).get(0, 0, 0) == 1);
    f.undo(rf.result["restore"]);
    CHECK(f.p.text(kDoc) == full);
    f.ok("voxel.remove_frame", Json{{"path", kDoc}, {"frame", 1}});
    f.ok("voxel.remove_layer", Json{{"path", kDoc}, {"layer", "leaves"}});
    CHECK(f.err("voxel.remove_layer", Json{{"path", kDoc}, {"layer", 0}}).find("only one layer") != std::string::npos);
    CHECK(f.err("voxel.remove_frame", Json{{"path", kDoc}, {"frame", 0}}).find("only one frame") != std::string::npos);
}
