// The level.* document commands (tools/authoring/src/level_doc_commands.cpp): every command edits a temp project's *.level.json, reports
// `changed`, writes nothing on dryRun, returns a `restore` call that brings the exact bytes back and names the JSON pointer of a bad
// argument; a file that does not parse is never overwritten by an edit.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <sstream>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/level_doc.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_lvlcmd_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "Level Commands Test", "id": "com.example.lvlcmd",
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
        auto r = call(name, args);
        REQUIRE_FALSE_MESSAGE(r.ok, name << " " << args.dump());
        return r.error.dump();
    }
    CommandResult undo(const Json& restore) {
        REQUIRE(restore.is_object());
        auto r = call(restore["command"].get<std::string>().c_str(), restore["args"]);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r;
    }
    LevelDoc load(const char* rel) {
        auto d = parse_json(p.text(rel), rel);
        REQUIRE(d.ok());
        auto doc = parse_level_doc(*d, rel);
        REQUIRE_MESSAGE(doc.ok(), doc.error().to_string());
        return *doc;
    }
};

const char* kDoc = "assets/levels/a.level.json";

Json args(Json extra) {
    extra["path"] = kDoc;
    return extra;
}

// A level with two boxes: b1 (8 x 2 x 8 at y 1) and b2 (2 x 2 x 2 at x 10).
void make_level(Fixture& f) {
    f.ok("level.create", Json::object({{"path", kDoc}}));
    f.ok("level.add_brush", args(Json::object({{"position", {0, 1, 0}}, {"size", {8, 2, 8}}})));
    f.ok("level.add_brush", args(Json::object({{"position", {10, 1, 0}}, {"size", {2, 2, 2}}})));
}

bool near(double a, double b, double eps = 1e-3) { return std::fabs(a - b) <= eps; }

}  // namespace

TEST_CASE("level commands: every command and argument is documented") {
    Fixture f;
    for (const char* n : {"level.create", "level.info", "level.add_brush", "level.set_brush", "level.remove_brush",
                          "level.move", "level.group", "level.set_material", "level.set_materials", "level.clip",
                          "level.hollow", "level.mirror", "level.array", "level.restore"}) {
        const CommandInfo* info = f.e.commands().info(n);
        REQUIRE_MESSAGE(info != nullptr, n);
        CHECK_MESSAGE(info->description.find("Example") != std::string::npos, n);
        CHECK(info->inputSchema["additionalProperties"] == false);
        for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
            CHECK_MESSAGE(it.value().contains("description"), n << " " << it.key());
        CHECK_MESSAGE(info->capabilities.has(Capability::WriteProject) == (std::string(n) != "level.info"), n);
        CHECK_MESSAGE(info->readOnly == (std::string(n) == "level.info"), n);
    }
}

TEST_CASE("level.create: writes a valid document, refuses to replace, dryRun writes nothing, restore deletes") {
    Fixture f;
    auto dry = f.ok("level.create", Json::object({{"path", kDoc}, {"dryRun", true}}));
    CHECK(dry.result["written"] == false);
    CHECK(dry.result["restore"].is_null());
    CHECK_FALSE(f.p.has(kDoc));
    auto made = f.ok("level.create", Json::object({{"path", kDoc}, {"cellSize", 8}, {"guides", true}}));
    CHECK(made.result["written"] == true);
    REQUIRE(f.p.has(kDoc));
    LevelDoc doc = f.load(kDoc);
    CHECK(doc.cellSize == 8.0f);
    CHECK(doc.guides.has_value());
    CHECK(f.p.text(kDoc).back() == '\n');
    const std::string e1 = f.err("level.create", Json::object({{"path", kDoc}}));
    CHECK(e1.find("already exists") != std::string::npos);
    CHECK(e1.find("/path") != std::string::npos);
    const std::string e2 = f.err("level.create", Json::object({{"path", "assets/levels/a.json"}}));
    CHECK(e2.find(".level.json") != std::string::npos);
    const std::string e3 =
        f.err("level.create", Json::object({{"path", "assets/levels/b.level.json"}, {"cellSize", 5000}}));
    CHECK(e3.find("/cellSize") != std::string::npos);
    // restore deletes the new file
    f.undo(made.result["restore"]);
    CHECK_FALSE(f.p.has(kDoc));
}

TEST_CASE("level.add_brush and level.set_brush: ids, positions, errors with pointers, byte-exact restore") {
    Fixture f;
    f.ok("level.create", Json::object({{"path", kDoc}}));
    const std::string empty = f.p.text(kDoc);
    auto added = f.ok("level.add_brush",
                      args(Json::object({{"kind", "cylinder"}, {"size", {2, 3, 2}}, {"params", {{"sides", 12}}}})));
    CHECK(added.result["id"] == "b1");
    CHECK(added.result["changed"] == true);
    LevelDoc doc = f.load(kDoc);
    REQUIRE(doc.brushes.size() == 1);
    CHECK(doc.brushes[0].kind == LevelBrushKind::Cylinder);
    CHECK(doc.brushes[0].sides == 12);
    // the restore brings the empty level back byte for byte
    const std::string withBrush = f.p.text(kDoc);
    f.undo(added.result["restore"]);
    CHECK(f.p.text(kDoc) == empty);
    // dryRun: nothing written, nothing to undo
    auto dry = f.ok("level.add_brush", args(Json::object({{"dryRun", true}})));
    CHECK(dry.result["changed"] == true);
    CHECK(dry.result["written"] == false);
    CHECK(dry.result["restore"].is_null());
    CHECK(f.p.text(kDoc) == empty);
    // a bad argument names its pointer in the ARGUMENTS
    const std::string badSize = f.err("level.add_brush", args(Json::object({{"size", {1, 20000, 1}}})));
    CHECK(badSize.find("/size/1") != std::string::npos);
    CHECK(badSize.find("/brushes") == std::string::npos);
    const std::string badKind = f.err("level.add_brush", args(Json::object({{"kind", "bxo"}})));
    CHECK(badKind.find("/kind") != std::string::npos);
    const std::string badMat = f.err("level.add_brush", args(Json::object({{"material", "nope"}})));
    CHECK(badMat.find("/material") != std::string::npos);
    CHECK(f.p.text(kDoc) == empty);
    // set_brush
    f.ok("level.add_brush", args(Json::object({{"id", "wall"}, {"size", {4, 3, 0.5}}})));
    auto set = f.ok("level.set_brush",
                    args(Json::object({{"id", "wall"}, {"position", {1, 1.5, 2}}, {"name", "North wall"}})));
    doc = f.load(kDoc);
    CHECK(doc.brushes[0].name == "North wall");
    CHECK(near(doc.brushes[0].position.z, 2.0));
    f.undo(set.result["restore"]);
    CHECK(f.load(kDoc).brushes[0].name.empty());
    const std::string noBrush = f.err("level.set_brush", args(Json::object({{"id", "wal"}})));
    CHECK(noBrush.find("/id") != std::string::npos);
    CHECK(noBrush.find("wall") != std::string::npos);  // did you mean
    f.ok("level.set_brush", args(Json::object({{"id", "wall"}, {"newId", "north"}})));
    CHECK(f.load(kDoc).brushes[0].id == "north");
    f.ok("level.add_brush", args(Json::object({{"id", "other"}})));
    const std::string dup = f.err("level.set_brush", args(Json::object({{"id", "north"}, {"newId", "other"}})));
    CHECK(dup.find("other") != std::string::npos);
    (void)withBrush;
}

TEST_CASE("level.remove_brush and level.move") {
    Fixture f;
    make_level(f);
    auto moved = f.ok(
        "level.move",
        args(Json::object({{"ids", {"b2"}}, {"translate", {0, 0, 5}}, {"rotate", {0, 90, 0}}, {"pivot", {0, 0, 0}}})));
    LevelDoc doc = f.load(kDoc);
    CHECK(near(doc.brushes[1].position.x, 0.0));  // Ry(90) maps +x to -z, then +5 along z
    CHECK(near(doc.brushes[1].position.z, -5.0));
    CHECK(near(doc.brushes[1].rotation.y, 90.0));
    f.undo(moved.result["restore"]);
    doc = f.load(kDoc);
    CHECK(near(doc.brushes[1].position.x, 10.0));
    CHECK(near(doc.brushes[1].position.z, 0.0));
    const std::string nothing = f.err("level.move", args(Json::object({{"ids", {"b1"}}})));
    CHECK(nothing.find("/translate") != std::string::npos);
    const std::string noSel = f.err("level.move", args(Json::object({{"translate", {1, 0, 0}}})));
    CHECK(noSel.find("/ids") != std::string::npos);
    const std::string unknown = f.err("level.move", args(Json::object({{"ids", {"b9"}}, {"translate", {1, 0, 0}}})));
    CHECK(unknown.find("/ids/0") != std::string::npos);
    auto removed = f.ok("level.remove_brush", args(Json::object({{"ids", {"b1"}}})));
    CHECK(f.load(kDoc).brushes.size() == 1);
    f.undo(removed.result["restore"]);
    CHECK(f.load(kDoc).brushes.size() == 2);
}

TEST_CASE("level.group, level.set_material and level.set_materials") {
    Fixture f;
    make_level(f);
    f.ok("level.group", args(Json::object({{"group", "rooms"}, {"ids", {"b1", "b2"}}, {"name", "Rooms"}})));
    f.ok("level.group", args(Json::object({{"group", "inner"}, {"parent", "rooms"}, {"ids", {"b2"}}})));
    LevelDoc doc = f.load(kDoc);
    CHECK(doc.groups.size() == 2);
    CHECK(doc.brushes[1].group == "inner");
    f.ok("level.move", args(Json::object({{"group", "rooms"}, {"translate", {0, 0, 1}}})));
    doc = f.load(kDoc);
    CHECK(near(doc.brushes[0].position.z, 1.0));
    CHECK(near(doc.brushes[1].position.z, 1.0));
    const std::string badParent = f.err("level.group", args(Json::object({{"group", "x"}, {"parent", "roms"}})));
    CHECK(badParent.find("/parent") != std::string::npos);
    CHECK(badParent.find("rooms") != std::string::npos);
    auto ungroup = f.ok("level.group", args(Json::object({{"group", "rooms"}, {"ungroup", true}})));
    doc = f.load(kDoc);
    CHECK(doc.groups.size() == 1);
    CHECK(doc.brushes[0].group.empty());
    f.undo(ungroup.result["restore"]);
    CHECK(f.load(kDoc).groups.size() == 2);

    // slots
    f.ok("level.set_materials",
         args(Json::object({{"materials", Json::parse(R"({"brick":{"color":"#a0522d","metresPerTile":1.5}})")}})));
    doc = f.load(kDoc);
    REQUIRE(doc.materials.size() == 2);
    CHECK(doc.materials[1].name == "brick");
    CHECK(doc.materials[1].color.r == 0xa0);
    const std::string badColor =
        f.err("level.set_materials", args(Json::object({{"materials", Json::parse(R"({"brick":{"color":"red"}})")}})));
    CHECK(badColor.find("/materials/brick/color") != std::string::npos);
    auto painted =
        f.ok("level.set_material", args(Json::object({{"ids", {"b1"}}, {"faces", {"+y"}}, {"slot", "brick"}})));
    CHECK(level_face_material(f.load(kDoc).brushes[0], "+y") == "brick");
    f.undo(painted.result["restore"]);
    CHECK(level_face_material(f.load(kDoc).brushes[0], "+y") == "default");
    f.ok("level.set_material", args(Json::object({{"ids", {"b2"}}, {"slot", "brick"}})));
    CHECK(f.load(kDoc).brushes[1].material == "brick");
    const std::string badFace =
        f.err("level.set_material", args(Json::object({{"ids", {"b1"}}, {"faces", {"+q"}}, {"slot", "brick"}})));
    CHECK(badFace.find("/faces/0") != std::string::npos);
    const std::string badSlot = f.err("level.set_material", args(Json::object({{"ids", {"b1"}}, {"slot", "brik"}})));
    CHECK(badSlot.find("brick") != std::string::npos);
    // remove a slot in use needs replaceWith; rename follows
    const std::string inUse =
        f.err("level.set_materials", args(Json::object({{"materials", Json::parse(R"({"brick":null})")}})));
    CHECK(inUse.find("replaceWith") != std::string::npos);
    f.ok("level.set_materials", args(Json::object({{"rename", Json::parse(R"({"brick":"wall"})")}})));
    CHECK(f.load(kDoc).brushes[1].material == "wall");
    f.ok("level.set_materials",
         args(Json::object({{"materials", Json::parse(R"({"wall":null})")}, {"replaceWith", "default"}})));
    doc = f.load(kDoc);
    CHECK(doc.materials.size() == 1);
    CHECK(doc.brushes[1].material == "default");
}

TEST_CASE("level.clip, level.hollow, level.mirror and level.array") {
    Fixture f;
    make_level(f);
    auto clipped =
        f.ok("level.clip", args(Json::object({{"id", "b1"}, {"normal", {0, 1, 0}}, {"offset", 1}, {"keep", "both"}})));
    CHECK(clipped.result["brushes"].size() == 2);
    LevelDoc doc = f.load(kDoc);
    REQUIRE(doc.brushes.size() == 3);
    CHECK(doc.brushes[0].clips.size() == 1);
    CHECK(doc.brushes[1].clips.size() == 1);
    f.undo(clipped.result["restore"]);
    CHECK(f.load(kDoc).brushes.size() == 2);
    const std::string miss =
        f.err("level.clip", args(Json::object({{"id", "b1"}, {"normal", {0, 1, 0}}, {"offset", 9}})));
    CHECK(miss.find("/offset") != std::string::npos);
    const std::string noPlane = f.err("level.clip", args(Json::object({{"id", "b1"}, {"normal", {0, 1, 0}}})));
    CHECK(noPlane.find("/offset") != std::string::npos);
    auto viaPoint = f.ok("level.clip", args(Json::object({{"id", "b1"}, {"normal", {1, 0, 0}}, {"point", {1, 0, 0}}})));
    CHECK(viaPoint.result["changed"] == true);

    auto hollow = f.ok("level.hollow", args(Json::object({{"id", "b2"}, {"thickness", 0.5}, {"open", {"+y"}}})));
    CHECK(hollow.result["inner"].is_string());
    doc = f.load(kDoc);
    CHECK(doc.brushes[2].mode == LevelBrushMode::Subtract);
    const std::string bad = f.err("level.hollow", args(Json::object({{"id", "b2"}, {"open", {"top"}}})));
    CHECK(bad.find("/open/0") != std::string::npos);
    f.undo(hollow.result["restore"]);
    CHECK(f.load(kDoc).brushes.size() == 2);

    auto mirrored = f.ok("level.mirror", args(Json::object({{"ids", {"b2"}}, {"axis", "x"}})));
    doc = f.load(kDoc);
    REQUIRE(doc.brushes.size() == 3);
    CHECK(near(doc.brushes[2].position.x, -10.0));
    CHECK(doc.brushes[2].flip[0]);
    f.undo(mirrored.result["restore"]);
    CHECK(f.load(kDoc).brushes.size() == 2);
    const std::string noAxis = f.err("level.mirror", args(Json::object({{"ids", {"b2"}}})));
    CHECK(noAxis.find("axis") != std::string::npos);

    auto arr =
        f.ok("level.array",
             args(Json::object({{"ids", {"b2"}}, {"count", 4}, {"translate", {0, 0, 3}}, {"intoGroup", "row"}})));
    CHECK(arr.result["count"] == 4);
    doc = f.load(kDoc);
    REQUIRE(doc.brushes.size() == 6);
    CHECK(near(doc.brushes[5].position.z, 12.0));
    CHECK(doc.brushes[5].group == "row");
    const std::string tooMany =
        f.err("level.array", args(Json::object({{"ids", {"b2"}}, {"count", 5000}, {"translate", {0, 0, 3}}})));
    CHECK(tooMany.find("count") != std::string::npos);
    f.undo(arr.result["restore"]);
    CHECK(f.load(kDoc).brushes.size() == 2);
}

TEST_CASE("level.info reports counts, bounds and slots") {
    Fixture f;
    make_level(f);
    auto info = f.ok("level.info", Json::object({{"path", kDoc}}));
    CHECK(info.result["counts"]["brushes"] == 2);
    CHECK(info.result["counts"]["add"] == 2);
    CHECK(info.result["bounds"]["min"][0] == -4.0);
    CHECK(info.result["bounds"]["max"][0] == 11.0);
    CHECK(info.result["materials"][0]["name"] == "default");
    CHECK(info.result["materials"][0]["uses"] == 2);
    CHECK(info.result["cells"]["count"] == 4);  // x -4..11 and z -4..4 straddle the origin of 16 m columns
    const std::string abs = f.err("level.info", Json::object({{"path", "/etc/a.level.json"}}));
    CHECK(abs.find("absolute") != std::string::npos);
    const std::string missing = f.err("level.info", Json::object({{"path", "assets/levels/none.level.json"}}));
    CHECK(missing.find("does not exist") != std::string::npos);
}

TEST_CASE("level commands: dryRun writes nothing and a corrupt file is not overwritten") {
    Fixture f;
    make_level(f);
    const std::string before = f.p.text(kDoc);
    for (const char* cmd : {"level.move", "level.remove_brush", "level.mirror"}) {
        Json a = args(Json::object({{"ids", {"b2"}}, {"dryRun", true}}));
        if (std::string(cmd) == "level.move") a["translate"] = {1, 0, 0};
        if (std::string(cmd) == "level.mirror") a["axis"] = "z";
        auto r = f.ok(cmd, a);
        CHECK_MESSAGE(r.result["written"] == false, cmd);
        CHECK_MESSAGE(r.result["restore"].is_null(), cmd);
        CHECK_MESSAGE(f.p.text(kDoc) == before, cmd);
    }
    // a file that does not parse
    const char* broken = "assets/levels/broken.level.json";
    f.p.write(broken, "{ not json");
    const std::string e1 = f.err("level.add_brush", Json::object({{"path", broken}}));
    CHECK(e1.find("not changed") != std::string::npos);
    CHECK(f.p.text(broken) == "{ not json");
    const char* wrong = "assets/levels/wrong.level.json";
    f.p.write(wrong, R"({"format":"factoria.level/1","brushes":[{"id":"a","kind":"bxo"}]})");
    const std::string e2 =
        f.err("level.move", Json::object({{"path", wrong}, {"ids", {"a"}}, {"translate", {1, 0, 0}}}));
    CHECK(e2.find("/brushes/0/kind") != std::string::npos);
    // create over it needs overwrite, and its restore brings the raw text back
    f.err("level.create", Json::object({{"path", broken}}));
    auto over = f.ok("level.create", Json::object({{"path", broken}, {"overwrite", true}}));
    CHECK(f.p.text(broken) != "{ not json");
    f.undo(over.result["restore"]);
    CHECK(f.p.text(broken) == "{ not json");
}

TEST_CASE("level.restore: a hand-written file comes back byte for byte; doc, text and null") {
    Fixture f;
    const std::string handwritten =
        R"({"format": "factoria.level/1",   "brushes": [ {"id":"a", "kind":"box", "size":[2,2,2]} ]})";
    f.p.write(kDoc, handwritten);
    auto r = f.ok("level.add_brush", args(Json::object({{"id", "b"}})));
    CHECK(f.p.text(kDoc) != handwritten);
    REQUIRE(r.result["restore"]["args"].contains("text"));
    f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == handwritten);
    // exactly one of doc and text
    CHECK(f.err("level.restore", Json::object({{"path", kDoc}})).find("/doc") != std::string::npos);
    CHECK(f.err("level.restore", Json::object({{"path", kDoc}, {"doc", nullptr}, {"text", "x"}})).find("/text") !=
          std::string::npos);
    // a document that is not valid is refused and changes nothing
    const std::string bad =
        f.err("level.restore", Json::object({{"path", kDoc}, {"doc", Json::parse(R"({"format":"nope"})")}}));
    CHECK(bad.find("format") != std::string::npos);
    CHECK(f.p.text(kDoc) == handwritten);
    // doc null deletes the file, and its own restore writes it back
    auto del = f.ok("level.restore", Json::object({{"path", kDoc}, {"doc", nullptr}}));
    CHECK_FALSE(f.p.has(kDoc));
    f.undo(del.result["restore"]);
    CHECK(f.p.text(kDoc) == handwritten);
}

TEST_CASE("level.info pages and filters the brushes; level.set_material takes a group") {
    Fixture f;
    make_level(f);
    f.ok("level.group", args(Json::object({{"group", "rooms"}, {"ids", {"b2"}}})));
    f.ok("level.array", args(Json::object({{"ids", {"b1"}}, {"count", 5}, {"translate", {0, 0, 20}}})));  // 7 brushes
    auto page = f.ok("level.info", args(Json::object({{"offset", 1}, {"limit", 2}})));
    CHECK(page.result["brushes"].size() == 2);
    CHECK(page.result["brushes"][0]["id"] == "b2");
    CHECK(page.result["brushesMatching"] == 7);
    CHECK(page.result["nextOffset"] == 3);
    CHECK(page.result["counts"]["brushes"] == 7);
    auto last = f.ok("level.info", args(Json::object({{"offset", 6}, {"limit", 2}})));
    CHECK(last.result["brushes"].size() == 1);
    CHECK_FALSE(last.result.contains("nextOffset"));
    auto grouped = f.ok("level.info", args(Json::object({{"group", "rooms"}})));
    CHECK(grouped.result["brushes"].size() == 1);
    CHECK(grouped.result["brushesMatching"] == 1);
    CHECK(grouped.result["counts"]["brushes"] == 7);
    CHECK(f.err("level.info", args(Json::object({{"group", "nope"}}))).find("nope") != std::string::npos);

    f.ok("level.set_materials", args(Json::object({{"materials", {{"brick", {{"color", "#a0522d"}}}}}})));
    auto painted = f.ok("level.set_material", args(Json::object({{"group", "rooms"}, {"slot", "brick"}})));
    CHECK(painted.result["painted"].size() == 1);
    LevelDoc doc = f.load(kDoc);
    CHECK(doc.brushes[1].material == "brick");
    CHECK(doc.brushes[0].material == "default");
}

TEST_CASE("level.restore: a big document comes back from a patch, and a byte order mark is kept") {
    Fixture f;
    make_level(f);
    f.ok("level.array", args(Json::object({{"ids", {"b1"}}, {"count", 80}, {"translate", {0, 0, 20}}})));
    const std::string before = f.p.text(kDoc);
    auto moved = f.ok("level.move", args(Json::object({{"ids", {"b2"}}, {"translate", {0, 3, 0}}})));
    CHECK(f.p.text(kDoc) != before);
    REQUIRE(moved.result["restore"].is_object());
    CHECK(moved.result["restore"]["args"].contains("patch"));
    CHECK(moved.result["restore"].dump().size() < before.size() / 2);
    {  // a patch whose merged document does not parse points under /patch, at the entry that was bad; text and patch together too
        Json broken = moved.result["restore"]["args"];
        REQUIRE(broken["patch"]["brushes"].size() >= 1);
        broken["patch"]["brushes"][0]["kind"] = "nope";
        const std::string message = f.err("level.restore", broken);
        CHECK(message.find("/patch/brushes/0") != std::string::npos);
        Json both = moved.result["restore"]["args"];
        both["text"] = "{}";
        CHECK(f.err("level.restore", both).find("/patch") != std::string::npos);
    }
    f.undo(moved.result["restore"]);
    CHECK(f.p.text(kDoc) == before);
    // a patch for a file that is not as the command left it is refused and changes nothing
    f.ok("level.move", args(Json::object({{"ids", {"b1"}}, {"translate", {1, 0, 0}}})));
    const std::string other = f.p.text(kDoc);
    const std::string refused = f.err("level.restore", moved.result["restore"]["args"]);
    CHECK_FALSE(refused.empty());
    CHECK(f.p.text(kDoc) == other);

    // a file with a byte order mark comes back with it
    const std::string handwritten =
        std::string("\xEF\xBB\xBF") +
        R"({"format": "factoria.level/1",   "brushes": [ {"id":"a", "kind":"box", "size":[2,2,2]} ]})";
    f.p.write(kDoc, handwritten);
    auto r = f.ok("level.add_brush", args(Json::object({{"id", "b"}})));
    f.undo(r.result["restore"]);
    CHECK(f.p.text(kDoc) == handwritten);
}
