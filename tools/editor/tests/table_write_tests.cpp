// The cells of a big data table, and the edits of a big Blockout level or voxel model, are written on a thread
// (aside_writes.cpp): a press never waits for the file, and nothing that comes after it (Undo, another command, closing)
// may miss it. No test here depends on timing: with Editor::asideWaits_ a write runs only when the next frame, or
// whoever must wait for it, asks.

#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <sstream>
#include <string>

#include "doctest.h"
#include "editor_rig.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/voxel_doc.h"
#include "level_ui.h"
#include "modeler_jobs.h"
#include "table_panel.h"
#include "voxel_ui.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::en;

namespace {

namespace stdfs = std::filesystem;

const char* const kTable = "assets/data/a.table.json";

std::string table_text(int rows) {
    std::string out = R"({"format":1,"name":"a","columns":[{"name":"id","type":"id"},{"name":"n","type":"int",)"
                      R"("min":0},{"name":"note","type":"text","default":""}],"rows":[)";
    for (int r = 0; r < rows; ++r) {
        if (r) out += ',';
        out += R"({"id":"r)" + std::to_string(r) + R"(","n":)" + std::to_string(r % 97) +
               R"(,"note":"a row of the table of this test"})";
    }
    return out + "]}";
}

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;

    explicit Rig(int rows) {
        dir = stdfs::temp_directory_path() / ("fa_table_write_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets/data");
        write("factoria.json", R"({"format":"factoria.project/1","name":"T","id":"com.example.t",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
        write(kTable, table_text(rows));
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        ed->projectDir_ = dir.generic_string();
        ed->table_.path = kTable;
        ed->table_.files = {kTable};
        ed->asideWaits_ = true;
    }
    ~Rig() {
        close();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    // The editor goes, as when its window is closed.
    void close() {
        if (!ed) return;
        (void)ed->finish_aside_writes();
        ed->engine_->shutdown();
        ed->engine_.reset();
        ed.reset();
    }
    void write(const std::string& path, const std::string& text) {
        std::ofstream(dir / path, std::ios::binary) << text;
    }
    std::string text() const {
        std::ifstream in(dir / kTable, std::ios::binary);
        std::ostringstream out;
        out << in.rdbuf();
        return out.str();
    }
    Json cell(const std::string& row, const std::string& column) const {
        const Json doc = Json::parse(text());
        for (const Json& r : doc.at("rows"))
            if (r.at("id") == row) return r.value(column, Json());
        return Json();
    }
    TableEditResult set(const std::string& row, const Json& value, const std::string& column = "n") {
        return ed->table_edit("cell:" + row + ":" + column + std::to_string(++presses), "data.set",
                              Json{{"table", "a"}, {"row", row}, {"column", column}, {"value", value}});
    }
    int presses = 0;
};

constexpr int kBig = 800;  // about 55 KiB: written aside
constexpr int kSmall = 40;

}  // namespace

TEST_CASE("table writes: the press on a big table returns before the file is written, and its step undoes it") {
    Rig r(kBig);
    const std::string before = r.text();
    REQUIRE(r.set("r3", 500).ok);
    CHECK(r.text() == before);  // nothing was written in the press
    CHECK(r.ed->aside_.size() == 1);
    CHECK(r.ed->undo_.size() == 1);  // the step is there from the press, in its order
    r.ed->poll_aside_writes();       // a frame: the write ends
    CHECK(r.ed->aside_.empty());
    CHECK(r.cell("r3", "n") == 500);
    r.ed->undo();
    CHECK(r.text() == before);
    r.ed->redo();
    CHECK(r.cell("r3", "n") == 500);
}

TEST_CASE("table writes: a tool's run finds the cells typed before it, and its step does not hold them") {
    Rig r(kBig);
    REQUIRE(r.set("r3", 500).ok);
    REQUIRE(r.ed->aside_.size() == 1);
    const Json args{{"table", "a"}, {"row", "r4"}, {"column", "n"}, {"value", 600}};
    REQUIRE(r.ed->run_as_one_step("tool:1", 1, "data.set", args).ok);
    CHECK(r.ed->aside_.empty());
    CHECK(r.cell("r3", "n") == 500);
    CHECK(r.cell("r4", "n") == 600);
    r.ed->undo();
    CHECK(r.cell("r3", "n") == 500);
    CHECK(r.cell("r4", "n") != 600);
}

TEST_CASE("table writes: a small table is written in the press") {
    Rig r(kSmall);
    REQUIRE(r.set("r3", 500).ok);
    CHECK(r.ed->aside_.empty());
    CHECK(r.cell("r3", "n") == 500);
    const TableEditResult refused = r.set("r3", -1);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.find("data.set") != std::string::npos);
}

TEST_CASE("table writes: cells typed one behind another are written in order, and Undo waits for them") {
    Rig r(kBig);
    const std::string before = r.text();
    REQUIRE(r.set("r3", 500).ok);
    REQUIRE(r.set("r4", 600).ok);
    REQUIRE(r.set("r3", 700).ok);
    CHECK(r.ed->aside_.size() == 3);
    CHECK(r.text() == before);
    r.ed->undo();  // pressed while all three wait: they are written, then the last one is undone
    CHECK(r.ed->aside_.empty());
    CHECK(r.cell("r3", "n") == 500);
    CHECK(r.cell("r4", "n") == 600);
    r.ed->undo();
    r.ed->undo();
    CHECK(r.text() == before);
}

TEST_CASE("table writes: a value refused after the press is told, leaves no step and keeps Redo") {
    Rig r(kBig);
    REQUIRE(r.set("r3", 500).ok);
    r.ed->poll_aside_writes();
    r.ed->undo();
    REQUIRE(r.ed->redo_.size() == 1);
    const std::string before = r.text();
    REQUIRE(r.set("r3", -1).ok);  // below the column's minimum: only the write knows
    r.ed->poll_aside_writes();
    CHECK(r.text() == before);
    CHECK(r.ed->undo_.empty());
    CHECK(r.ed->redo_.size() == 1);
    CHECK(en(r.ed->table_.panel->error()).find("data.set") != std::string::npos);
}

TEST_CASE("table writes: a paste in several calls that is refused half way leaves the file as it was") {
    Rig r(kBig);
    const std::string before = r.text();
    Json cells = Json::array();
    for (int i = 0; i < TableModel::kMaxBulkCells; ++i)
        cells.push_back(Json{{"row", "r" + std::to_string(i % kBig)}, {"column", "n"}, {"value", 1}});
    cells.push_back(Json{{"row", "r0"}, {"column", "n"}, {"value", -1}});  // in the second call
    REQUIRE(r.ed->table_edit("paste", "data.set", Json{{"table", "a"}, {"cells", cells}}).ok);
    r.ed->poll_aside_writes();  // the first call
    CHECK(r.text() != before);
    r.ed->poll_aside_writes();  // the second, refused: the first goes back
    CHECK(r.ed->aside_.empty());
    CHECK(r.text() == before);
    CHECK(r.ed->undo_.empty());
}

TEST_CASE("table writes: a command, another edit and closing the editor wait for what was typed") {
    Rig r(kBig);
    SUBCASE("a command from the console or an agent reads the cell") {
        REQUIRE(r.set("r3", 500).ok);
        r.ed->fx_preview_before_command("data.get");
        CHECK(r.ed->aside_.empty());
        CHECK(r.cell("r3", "n") == 500);
    }
    SUBCASE("Step, which starts the game as Play does, reads the cell") {
        REQUIRE(r.set("r3", 500).ok);
        REQUIRE(r.ed->aside_.size() == 1);
        r.ed->step_once();
        CHECK(r.ed->aside_.empty());
        CHECK(r.cell("r3", "n") == 500);
        r.ed->stop();
    }
    SUBCASE("a command that cannot touch a table does not wait") {
        REQUIRE(r.set("r3", 500).ok);
        r.ed->fx_preview_before_command("entity.set");
        CHECK(r.ed->aside_.size() == 1);
    }
    SUBCASE("another edit of the table runs after it") {
        REQUIRE(r.set("r3", 500).ok);
        REQUIRE(r.ed->table_edit("remove", "data.remove", Json{{"table", "a"}, {"row", "r4"}}).ok);
        CHECK(r.ed->aside_.empty());
        CHECK(r.cell("r3", "n") == 500);
        CHECK(r.cell("r4", "n").is_null());
    }
    SUBCASE("another writer's change made meanwhile is kept") {
        REQUIRE(r.set("r3", 500).ok);
        std::string outside = r.text();
        const std::size_t at = outside.find("a row of the table of this test");
        REQUIRE(at != std::string::npos);
        outside.replace(at, 1, "A");
        r.write(kTable, outside);
        r.ed->poll_aside_writes();
        CHECK(r.cell("r3", "n") == 500);
        CHECK(r.cell("r0", "note") == "A row of the table of this test");
    }
    SUBCASE("closing the editor") {
        REQUIRE(r.set("r3", 500).ok);
        r.ed.reset();  // no on_cleanup: the last chance is the destructor
        CHECK(r.cell("r3", "n") == 500);
    }
    SUBCASE("an agent's press is answered in the press") {
        const FileCommandsHere here;
        CHECK_FALSE(r.set("r3", -1).ok);
        REQUIRE(r.set("r3", 500).ok);
        CHECK(r.ed->aside_.empty());
        CHECK(r.cell("r3", "n") == 500);
    }
}

namespace {

const char* const kLevel = "assets/levels/a.level.json";
const char* const kVoxel = "assets/voxel/a.voxel.json";

// An editor with a level of `brushes` brushes open (200 are about 60 KiB: written aside).
struct LevelRig : Rig {
    explicit LevelRig(int brushes = 200) : Rig(kSmall) {
        LevelDoc d;
        d.materials.push_back(LevelMaterial{.name = "default"});
        for (int i = 0; i < brushes; ++i) {
            LevelBrush b = level_default_brush(LevelBrushKind::Box, LevelBrushMode::Add, 0.5f);
            b.id = "b" + std::to_string(i);
            b.position = {float(i % 25) * 3.0f, 0.5f, float(i / 25) * 3.0f};
            d.brushes.push_back(std::move(b));
        }
        stdfs::create_directories(dir / "assets/levels");
        write(kLevel, level_doc_to_json(d).dump());
        ed->level_.openPath = kLevel;
        ed->level_reload(true);
        REQUIRE(ed->level_.doc);
    }
    // Brush `id` as the file has it.
    bool locked(const std::string& id) const {
        const auto doc = load_level_doc(kLevel);
        REQUIRE(doc.ok());
        const int at = level_brush_index(doc.value(), id);
        REQUIRE(at >= 0);
        return doc.value().brushes[std::size_t(at)].locked;
    }
    bool lock(const std::string& id) {
        return ed->level_run("level.set_brush", Json{{"path", kLevel}, {"id", id}, {"locked", true}});
    }
    std::size_t brushes() const { return ed->level_.doc->brushes.size(); }
};

}  // namespace

TEST_CASE("level writes: an edit of a big level returns before the file is written, and its step undoes it") {
    LevelRig r;
    REQUIRE(r.lock("b3"));
    CHECK(r.ed->aside_.size() == 1);
    CHECK_FALSE(r.locked("b3"));
    CHECK(r.ed->undo_.size() == 1);  // the step is there from the press
    r.ed->poll_aside_writes();
    CHECK(r.ed->aside_.empty());
    CHECK(r.locked("b3"));
    CHECK(r.ed->level_.doc->brushes[3].locked);  // what the panel shows
    r.ed->undo();
    CHECK_FALSE(r.locked("b3"));
    CHECK_FALSE(r.ed->level_.doc->brushes[3].locked);
}

TEST_CASE("level writes: a small level is written in the press") {
    LevelRig r(4);
    REQUIRE(r.lock("b3"));
    CHECK(r.ed->aside_.empty());
    CHECK(r.locked("b3"));
}

TEST_CASE("level writes: the next edit and Undo wait for the write") {
    LevelRig r;
    REQUIRE(r.lock("b3"));
    SUBCASE("a second edit is made after the first, and both stay") {
        REQUIRE(r.lock("b4"));
        CHECK(r.ed->aside_.size() == 1);
        CHECK(r.locked("b3"));
        r.ed->poll_aside_writes();
        CHECK(r.locked("b4"));
        CHECK(r.ed->undo_.size() == 2);
    }
    SUBCASE("a press or a key") {
        r.ed->finish_document_writes();  // what Editor::on_event does for them
        CHECK(r.ed->aside_.empty());
        CHECK(r.locked("b3"));
    }
    SUBCASE("Undo") {
        r.ed->undo();
        CHECK(r.ed->aside_.empty());
        CHECK_FALSE(r.locked("b3"));
    }
    SUBCASE("closing the editor") {
        r.ed.reset();
        CHECK(load_level_doc((r.dir / kLevel).generic_string()).value().brushes[3].locked);
    }
}

TEST_CASE("level writes: a refused edit leaves no step, and one made from an older document writes nothing") {
    LevelRig r;
    SUBCASE("a brush that is not there") {
        REQUIRE(r.lock("nothing"));  // taken: the answer comes after
        r.ed->poll_aside_writes();
        CHECK(r.ed->undo_.empty());
    }
    SUBCASE("the file changed outside") {
        const auto basis = r.ed->level_.doc;
        LevelDoc other = *basis;
        other.brushes[5].position.x += 1.0f;
        r.write(kLevel, level_doc_to_json(other).dump(2));
        LevelDoc mine = *basis;
        mine.brushes[3].locked = true;
        REQUIRE(r.ed->level_run_from("level.restore", level_replace_args(kLevel, mine), *basis));
        r.ed->poll_aside_writes();
        CHECK_FALSE(r.locked("b3"));
        CHECK(r.ed->undo_.empty());
        CHECK_FALSE(r.ed->level_.toolStatus.empty());
        CHECK(r.ed->level_.doc->brushes[5].position.x == other.brushes[5].position.x);
    }
}

TEST_CASE("level writes: a brush added to a big level is selected once it is there") {
    LevelRig r;
    LevelBrush b = level_default_brush(LevelBrushKind::Box, LevelBrushMode::Add, 0.5f);
    b.id = "new";
    REQUIRE(r.ed->level_add_brush(level_brush_args(kLevel, b)));
    CHECK(r.brushes() == 200);
    r.ed->poll_aside_writes();
    CHECK(r.brushes() == 201);
    CHECK(r.ed->level_.selected == std::vector<std::string>{"new"});
}

TEST_CASE("voxel writes: an edit of a model of many cells is written aside, and its step undoes it") {
    Rig r(kSmall);
    auto made = make_voxel_doc({64, 64, 64});  // 2^18 cells, in a small file
    REQUIRE(made);
    stdfs::create_directories(r.dir / "assets/voxel");
    r.write(kVoxel, voxel_doc_to_json(*made).dump());
    r.ed->voxel_.openPath = kVoxel;
    r.ed->voxel_reload(true);
    REQUIRE(r.ed->voxel_.doc);
    const auto cell = [&] { return int(r.ed->voxel_.doc->grid(0, 0).get(1, 2, 3)); };
    REQUIRE(r.ed->voxel_run("voxel.set", Json{{"path", kVoxel}, {"cells", Json::array({Json::array({1, 2, 3, 5})})}}));
    CHECK(r.ed->aside_.size() == 1);
    CHECK(cell() == 0);
    r.ed->poll_aside_writes();
    CHECK(r.ed->aside_.empty());
    CHECK(cell() == 5);
    CHECK(r.ed->undo_.size() == 1);
    r.ed->undo();
    CHECK(cell() == 0);
}
