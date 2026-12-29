// The Project panel's model (project_browser_model.h): scanning, the folder tree, filter and sort, the 3D drop point.
#include <chrono>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <set>
#include <thread>

#include "doctest.h"
#include "editor_rig.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/core/strings.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "file_kinds.h"
#include "file_thumbnails.h"
#include "files_rows.h"
#include "project_browser_model.h"
#include "sheet_preview_model.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::en;

namespace {

std::vector<std::string> en(const std::vector<toolui::Text>& lines) {
    std::vector<std::string> out;
    for (const toolui::Text& line : lines) out.push_back(fa::editor::testing::en(line));
    return out;
}

ProjectListing sample() {
    ProjectListing l;
    auto add = [&](const char* p, const char* t, std::uint64_t s) { l.files.push_back(BrowserFile{p, t, s, 0}); };
    add("assets/Hero.png", "texture", 4000);
    add("assets/audio/jump.wav", "audio", 90000);
    add("assets/audio/Music.ogg", "audio", 2000000);
    add("prefabs/enemy.prefab.json", "prefab", 300);
    add("scenes/main.scene.json", "scene", 1200);
    add("factoria.json", "other", 200);
    l.folders = {"assets", "assets/audio", "assets/empty", "prefabs", "scenes"};
    return l;
}

std::vector<std::string> paths(const ProjectListing& l, const std::vector<std::size_t>& idx) {
    std::vector<std::string> out;
    for (std::size_t i : idx) out.push_back(l.files[i].path);
    return out;
}

}  // namespace

TEST_CASE("project browser: the folder tree has every folder, empty ones too, with recursive file counts") {
    const FolderNode root = build_folder_tree(sample());
    CHECK(root.path.empty());
    CHECK(root.fileCount == 6);
    REQUIRE(root.children.size() == 3);
    CHECK(root.children[0].name == "assets");
    CHECK(root.children[0].fileCount == 3);
    REQUIRE(root.children[0].children.size() == 2);
    CHECK(root.children[0].children[0].path == "assets/audio");
    CHECK(root.children[0].children[0].fileCount == 2);
    CHECK(root.children[0].children[1].name == "empty");
    CHECK(root.children[0].children[1].fileCount == 0);
}

TEST_CASE("project browser: a folder shows its own files, the root shows all") {
    const ProjectListing l = sample();
    BrowserQuery q;
    CHECK(query_files(l, q).size() == 6);
    q.folder = "assets";
    CHECK(paths(l, query_files(l, q)) == std::vector<std::string>{"assets/Hero.png"});
    q.folder = "assets/audio";
    CHECK(query_files(l, q).size() == 2);
}

TEST_CASE("project browser: the type filter and the case-insensitive search narrow the list") {
    const ProjectListing l = sample();
    BrowserQuery q;
    q.type = "audio";
    CHECK(query_files(l, q).size() == 2);
    q.type = "prefab";
    CHECK(paths(l, query_files(l, q)) == std::vector<std::string>{"prefabs/enemy.prefab.json"});
    q.type = "all";
    q.search = "HERO";
    CHECK(paths(l, query_files(l, q)) == std::vector<std::string>{"assets/Hero.png"});
    q.folder = "scenes";  // a search looks through the whole project
    CHECK(query_files(l, q).size() == 1);
    q.type = "audio";
    CHECK(query_files(l, q).empty());
    q.search = "audio/";
    q.type = "all";
    CHECK(query_files(l, q).size() == 2);
}

TEST_CASE("project browser: sorting by name (case-insensitive), type and size, ascending and descending") {
    const ProjectListing l = sample();
    BrowserQuery q;
    q.folder = "assets/audio";
    CHECK(paths(l, query_files(l, q)).front() == "assets/audio/jump.wav");  // jump before Music
    q.descending = true;
    CHECK(paths(l, query_files(l, q)).front() == "assets/audio/Music.ogg");
    q = BrowserQuery{};
    q.sort = BrowserSort::Size;
    CHECK(paths(l, query_files(l, q)).front() == "factoria.json");
    q.descending = true;
    CHECK(paths(l, query_files(l, q)).front() == "assets/audio/Music.ogg");
    q = BrowserQuery{};
    q.sort = BrowserSort::Type;
    CHECK(l.files[query_files(l, q).front()].type == "audio");
}

TEST_CASE("project browser: scan_project skips hidden, build, node_modules, dist and export, and classifies files") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fa::fs::make_temp_dir_until_exit("fa_browser_scan_test").value();
    auto touch = [&](const char* rel, const char* bytes = "x") {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << bytes;
    };
    touch("assets/a.PNG", "12345");
    touch("prefabs/p.prefab.json");
    touch(".factoria/x.png");
    touch("build/y.png");
    touch("node_modules/z.js");
    touch("export/w.png");
    stdfs::create_directories(dir / "assets/empty");
    const ProjectListing l = scan_project(dir.string());
    REQUIRE(l.files.size() == 2);
    CHECK(l.files[0].path == "assets/a.PNG");
    CHECK(l.files[0].type == "texture");
    CHECK(l.files[0].size == 5);
    CHECK(l.files[1].type == "prefab");
    CHECK(l.folders == std::vector<std::string>{"assets", "assets/empty", "prefabs"});
    stdfs::remove_all(dir);
}

TEST_CASE("project browser: the Delete scan handle finishes, can be taken once, and is safe to cancel or drop while "
          "running") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fa::fs::make_temp_dir_until_exit("fa_browser_delete_scan_test").value();
    const auto touch = [&](const std::string& rel, const std::string& bytes) {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << bytes;
    };
    touch("factoria.json", R"({"format":"factoria.project/1","name":"g","mainScene":"scenes/main.scene.json"})");
    touch("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"bg","components":{"Sprite":{"texture":"assets/bg.png"}}}]})");
    touch("assets/bg.png", "x");
    for (int i = 0; i < 300; ++i)
        touch("scripts/s" + std::to_string(i) + ".js", "export const v = " + std::to_string(i) + ";\n");
    const std::string project = dir.string();
    const auto wait_ready = [](const DeleteScanHandle& h) {
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(30);
        while (!h.ready() && std::chrono::steady_clock::now() < deadline)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        return h.ready();
    };
    {  // a scan to the end: ready, taken once, the handle is empty afterwards
        DeleteScanHandle h;
        CHECK_FALSE(h.valid());
        CHECK(h.take().lines.empty());  // taking from an empty handle is harmless
        h.start(project, "assets/bg.png");
        CHECK(h.valid());
        REQUIRE(wait_ready(h));
        CHECK_FALSE(h.running());
        const DeleteBreaks got = h.take();
        CHECK(got.ok);
        CHECK(got.path == "assets/bg.png");
        REQUIRE(got.lines.size() == 1);
        CHECK(got.lines[0].find("scenes/main.scene.json") != std::string::npos);
        CHECK_FALSE(h.valid());
        CHECK_FALSE(h.ready());
    }
    {  // cancel() lets go at once; starting again replaces a scan in flight and the new one is what is taken
        DeleteScanHandle h;
        h.start(project, "assets/bg.png");
        h.cancel();
        CHECK_FALSE(h.valid());
        CHECK_FALSE(h.running());
        h.start(project, "scenes/main.scene.json");
        h.start(project, "assets/bg.png");
        REQUIRE(wait_ready(h));
        CHECK(h.take().path == "assets/bg.png");
    }
    {  // dropped while running, over and over: the destructor cancels and waits (at most kCloseWaitMs) and never crashes or hangs
        const auto begin = std::chrono::steady_clock::now();
        for (int i = 0; i < 20; ++i) {
            DeleteScanHandle h;
            h.start(project, "assets/bg.png");
        }
        CHECK(std::chrono::steady_clock::now() - begin <
              std::chrono::seconds(20 * DeleteScanHandle::kCloseWaitMs / 1000 + 10));
    }
    {  // a moved handle keeps its scan, the moved-from one is empty
        DeleteScanHandle a;
        a.start(project, "assets/bg.png");
        DeleteScanHandle b(std::move(a));
        CHECK_FALSE(a.valid());  // NOLINT(bugprone-use-after-move): the moved-from state is what is checked
        REQUIRE(b.valid());
        REQUIRE(wait_ready(b));
        CHECK(b.take().ok);
    }
    std::error_code removeEc;  // a scan still reading on a slow VM may hold a file: never throw from the cleanup
    stdfs::remove_all(dir, removeEc);
}

TEST_CASE(
    "project browser: the search by meaning ranks files by what they show, filters by type and runs on a handle") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fa::fs::make_temp_dir_until_exit("fa_browser_meaning_test").value();
    const auto swatch = [&](const std::string& rel, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
        Image img;
        img.width = img.height = 8;
        img.rgba.assign(8 * 8 * 4, 255);
        for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
            img.rgba[i] = r;
            img.rgba[i + 1] = g;
            img.rgba[i + 2] = b;
        }
        stdfs::create_directories((dir / rel).parent_path());
        REQUIRE(save_png(img, (dir / rel).string()).ok());
    };
    swatch("assets/potion_a.png", 220, 20, 20);
    swatch("assets/potion_b.png", 20, 60, 230);
    swatch("assets/sub/gem.png", 20, 60, 230);
    stdfs::create_directories(dir / "scripts");
    std::ofstream(dir / "scripts/blue.js") << "export const v = 1;\n";
    const std::string project = dir.string();

    CHECK(meaning_kind_of_type("texture") == "texture");
    CHECK(meaning_kind_of_type("mesh") == "model");
    CHECK(meaning_kind_of_type("all").empty());
    CHECK(meaning_kind_of_type("script").empty());

    const MeaningResult red = run_meaning_search(project, "a red potion", "all");
    REQUIRE(red.error.empty());
    REQUIRE_FALSE(red.hits.empty());
    CHECK(red.hits[0].file.path == "assets/potion_a.png");
    CHECK(red.hits[0].file.type == "texture");
    CHECK(red.hits[0].file.size > 0);
    CHECK(red.hits[0].score > 0);
    CHECK(red.hits[0].why.find("red") != std::string::npos);
    for (std::size_t i = 1; i < red.hits.size(); ++i) CHECK(red.hits[i - 1].score >= red.hits[i].score);

    const MeaningResult blue = run_meaning_search(project, "blue", "texture");
    REQUIRE(blue.hits.size() == 2);
    CHECK(blue.hits[0].file.path == "assets/potion_b.png");  // equal scores: the path order
    CHECK(blue.hits[1].file.path == "assets/sub/gem.png");
    CHECK(blue.pending == 0);
    const MeaningResult scripts = run_meaning_search(project, "blue", "script");
    for (const MeaningHit& h : scripts.hits) CHECK(h.file.type == "script");  // the type filter keeps only that type

    CHECK_FALSE(
        run_meaning_search(project, "the of a", "all").error.empty());  // only stop words: the command's own message

    {  // on a handle: ready, taken once; a second start replaces the first
        MeaningSearchHandle h;
        h.start(project, "red", "all");
        h.start(project, "blue", "texture");
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(30);
        while (!h.ready() && std::chrono::steady_clock::now() < deadline)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        REQUIRE(h.ready());
        const MeaningResult got = h.take();
        CHECK(got.query == "blue");
        CHECK(got.hits.size() == 2);
        CHECK_FALSE(h.valid());
    }
    {  // dropped while running a few times: the destructor waits at most kCloseWaitMs each, never crashes or hangs
        const auto begin = std::chrono::steady_clock::now();
        for (int i = 0; i < 5; ++i) {
            MeaningSearchHandle h;
            h.start(project, "blue", "all");
        }
        CHECK(std::chrono::steady_clock::now() - begin <
              std::chrono::seconds(5 * MeaningSearchHandle::kCloseWaitMs / 1000 + 10));
    }
    std::error_code removeEc;
    stdfs::remove_all(dir, removeEc);
}

TEST_CASE("project browser: small helpers") {
    CHECK(folder_of("assets/a/b.png") == "assets/a");
    CHECK(folder_of("b.png").empty());
    CHECK(file_name_of("assets/a/b.png") == "b.png");
    CHECK(size_text(812) == "812 B");
    CHECK(size_text(4300) == "4.2 KB");
    CHECK(size_text(1572864) == "1.5 MB");
    CHECK(type_badge("a/b.wav", "audio") == "WAV");
    CHECK(type_badge("a/b.prefab.json", "prefab") == "PFB");
    CHECK(browser_type_filters().front() == "all");
    CHECK(browser_type_filters().size() == 12);
}

TEST_CASE("project browser: a prefab dropped in 3D lands on the ground plane, else in front of the camera") {
    // Looking down and forward from (0, 5, 0): hits y = 0 at z = -5.
    const Vec3 hit = drop_point_3d({0, 5, 0}, normalize(Vec3{0, -1, -1}));
    CHECK(std::fabs(hit.y) < 1e-4f);
    CHECK(std::fabs(hit.z + 5.0f) < 1e-3f);
    // Looking up: no ground, 10 units along the ray.
    const Vec3 up = drop_point_3d({0, 5, 0}, {0, 1, 0});
    CHECK(std::fabs(up.y - 15.0f) < 1e-4f);
    // Parallel to the ground.
    const Vec3 flat = drop_point_3d({0, 5, 0}, {0, 0, -1});
    CHECK(std::fabs(flat.z + 10.0f) < 1e-4f);
    // Too far away (grazing the horizon): the fallback again.
    const Vec3 far = drop_point_3d({0, 1, 0}, normalize(Vec3{0, -0.0001f, -1}));
    CHECK(far.z > -11.0f);
}

TEST_CASE("project browser: made assets carry their recipe check; a saved source makes them stale") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fa::fs::make_temp_dir_until_exit("fa_browser_recipes").value();
    stdfs::create_directories(dir / "assets");
    auto write = [&](const char* rel, const std::string& text) { std::ofstream(dir / rel, std::ios::binary) << text; };
    write("assets/src.svg", "<svg>one</svg>");
    write("assets/made.png", "png");
    write("assets/plain.png", "png");
    auto hash = sha256_file_hex(dir / "assets/src.svg");
    REQUIRE(hash.ok());
    write(
        "assets.json",
        R"({"assets":{"assets/made.png":{"provenance":{"origin":"original","recipe":{"command":"assets.rasterize_svg",)"
        R"("args":{"path":"assets/made.png","source":"assets/src.svg"},)"
        R"("inputs":[{"path":"assets/src.svg","sha256":")" +
            hash.value() +
            R"("}]}}},)"
            R"("assets/plain.png":{"provenance":{"origin":"original"}}}})");
    ProjectListing l = scan_project(dir.string());
    REQUIRE(l.recipes.size() == 1);
    const AssetRecipeStatus* made = recipe_of_file(l, "assets/made.png");
    REQUIRE(made);
    CHECK(made->command == "assets.rasterize_svg");
    CHECK(!made->stale());
    CHECK(made->missing.empty());
    CHECK(recipe_of_file(l, "assets/plain.png") == nullptr);
    CHECK(stale_assets(l).empty());
    const std::string before = recipe_inputs_stamp(dir.string(), l);
    CHECK(before.find("assets/src.svg") != std::string::npos);

    write("assets/src.svg", "<svg>two, longer</svg>");  // the source is saved
    CHECK(recipe_inputs_stamp(dir.string(), l) != before);
    l = scan_project(dir.string());
    CHECK(stale_assets(l) == std::vector<std::string>{"assets/made.png"});
    CHECK(recipe_of_file(l, "assets/made.png")->changed == std::vector<std::string>{"assets/src.svg"});

    stdfs::remove(dir / "assets/src.svg");  // the source is deleted: it cannot be made again
    l = scan_project(dir.string());
    REQUIRE(recipe_of_file(l, "assets/made.png"));
    CHECK(recipe_of_file(l, "assets/made.png")->missing == std::vector<std::string>{"assets/src.svg"});
    CHECK(stale_assets(l).empty());
    stdfs::remove_all(dir);
}

TEST_CASE("sheet preview: plays a clip like a SpriteAnimator (fps, loop, padding, pivot) and lists the choices") {
    auto sheet = assets::parse_sheet(
        Json::parse(R"({"columns": 3, "rows": 1, "frameWidth": 8, "frameHeight": 8, "frames": 3, "padding": 1,
        "pivot": [0.5, 0.5], "clips": [{"name": "run", "firstFrame": 1, "lastFrame": 2, "fps": 2, "loop": false, "pivot": [0.5, 1.0]}]})"));
    REQUIRE(sheet);
    const auto choices = editor::sheet_preview_choices(*sheet);
    REQUIRE(choices.size() == 2);
    CHECK(choices[0] == editor::kAllFrames);
    CHECK(choices[1] == "run");

    // texture 30 x 10: cells of 10, frames of 8 inside a 1 px gutter
    editor::SheetPreviewFrame f = editor::sheet_preview_frame(*sheet, "run", 0.0, 30, 10);
    CHECK(f.frame == 1);
    CHECK(f.rect.x == doctest::Approx(11.0f));
    CHECK(f.rect.w == doctest::Approx(8.0f));
    CHECK(f.pivot.y == doctest::Approx(1.0f));                    // from the top-left: the clip's own pivot
    f = editor::sheet_preview_frame(*sheet, "run", 0.6, 30, 10);  // 2 fps: the second frame after 0.5 s
    CHECK(f.frame == 2);
    CHECK(f.ended);
    f = editor::sheet_preview_frame(*sheet, "run", 50.0, 30, 10);  // does not loop: stays
    CHECK(f.frame == 2);

    f = editor::sheet_preview_frame(*sheet, editor::kAllFrames, 0.35, 30, 10);  // all frames at 10 fps, looping
    CHECK(f.steps == 3);
    CHECK(f.frame == 0);  // step 3 wrapped to 0
    CHECK(f.pivot.y == doctest::Approx(0.5f));
    f = editor::sheet_preview_frame(*sheet, "nope", 0.15, 30, 10);  // an unknown name shows every frame
    CHECK(f.frame == 1);
}

TEST_CASE("project browser: a file gets the art actions of its type") {
    using A = BrowserAction;
    CHECK(browser_actions("assets/video/walk.mpg") == std::vector<A>{A::SheetFromVideo});
    CHECK(browser_actions("assets/video/WALK.MPEG") == std::vector<A>{A::SheetFromVideo});
    CHECK(browser_actions("assets/hero.png") == std::vector<A>{A::FixSheet, A::TraceToVector});
    CHECK(browser_actions("assets/Hero.PNG") == std::vector<A>{A::FixSheet, A::TraceToVector});
    CHECK(browser_actions("assets/art.jpg") == std::vector<A>{A::TraceToVector});
    CHECK(browser_actions("assets/art.bmp") == std::vector<A>{A::TraceToVector});
    CHECK(browser_actions("assets/blip.wav").empty());
    CHECK(browser_actions("assets/hero.png.json").empty());
    CHECK(browser_actions("assets.v2/hero").empty());  // a dot in a folder is not an extension
    CHECK(browser_actions("scenes/main.scene.json").empty());
    CHECK(browser_actions("assets/models/hero.glb") == std::vector<A>{A::Retopologise});
    CHECK(browser_actions("assets/models/Hero.GLTF") == std::vector<A>{A::Retopologise});
    CHECK(browser_actions("assets/models/hero.model.json") == std::vector<A>{A::Retopologise});
    CHECK(browser_actions("assets/models/hero.json").empty());
    CHECK(std::string(browser_action_command(A::Retopologise)) == "model.retopo");
    CHECK(en(browser_action_label(A::Retopologise)) == "Retopologise...");
    CHECK(std::string(browser_action_command(A::SheetFromVideo)) == "image.sheet_from_video");
    CHECK(std::string(browser_action_command(A::FixSheet)) == "image.sheet_fix");
    CHECK(std::string(browser_action_command(A::TraceToVector)) == "vector.trace");
    CHECK(en(browser_action_label(A::FixSheet)) == "Fix sheet...");
}

TEST_CASE("project browser: the video popup builds image.sheet_from_video arguments") {
    VideoSheetForm f;
    Json a = video_sheet_args("assets/video/walk.mpg", f, false);
    CHECK(a["path"] == "assets/video/walk.mpg");
    CHECK(a["loop"] == true);
    CHECK(a["minLoopFrames"] == 4);
    CHECK(!a.contains("fps"));  // the video's own rate
    CHECK(!a.contains("background"));
    CHECK(!a.contains("out"));
    CHECK(!a.contains("dryRun"));
    f.fps = 12;
    f.background = "auto";
    f.out = "  assets/walk_sheet.png ";
    f.minLoopFrames = 9999;  // clamped to the command's range
    a = video_sheet_args("assets/video/walk.mpg", f, true);
    CHECK(a["fps"] == 12.0);
    CHECK(a["background"] == "auto");
    CHECK(a["out"] == "assets/walk_sheet.png");
    CHECK(a["minLoopFrames"] == 256);
    CHECK(a["dryRun"] == true);
    f.background = "colour";
    f.colour = "#00FF00";
    f.fps = 500;
    a = video_sheet_args("v.mpg", f, false);
    CHECK(a["background"] == "#00FF00");
    CHECK(a["fps"] == 60.0);
    CHECK(video_sheet_problem("v.mpg", f).empty());
    f.colour = "green";
    CHECK(en(video_sheet_problem("v.mpg", f)).find("/background") == 0);
    f.background = "none";
    f.out = "walk.gif";
    CHECK(en(video_sheet_problem("v.mpg", f)).find("/out") == 0);
}

TEST_CASE("project browser: the sheet popup builds image.sheet_fix arguments and refuses to replace the picture by "
          "accident") {
    SheetFixForm f;
    Json a = sheet_fix_args("assets/hero_walk.png", f, false);
    CHECK(a["path"] == "assets/hero_walk.png");
    CHECK(a["pivot"] == "feet");
    CHECK(!a.contains("mirror"));  // auto is the command's default
    CHECK(!a.contains("keepMotion"));
    CHECK(!a.contains("out"));
    CHECK(!a.contains("columns"));
    f.pivot = "center";
    f.mirror = false;
    f.keepMotion = true;
    f.fps = 10;
    f.columns = 6;
    f.rows = 1;
    a = sheet_fix_args("assets/hero_walk.png", f, true);
    CHECK(a["pivot"] == "center");
    CHECK(a["mirror"] == "off");
    CHECK(a["keepMotion"] == true);
    CHECK(a["fps"] == 10.0);
    CHECK(a["columns"] == 6);
    CHECK(a["rows"] == 1);
    CHECK(a["dryRun"] == true);
    f.pivot = "sideways";  // anything else is the default
    CHECK(sheet_fix_args("a.png", f, false)["pivot"] == "feet");

    SheetFixForm g;
    CHECK(sheet_fix_problem("assets/hero.png", g).empty());
    g.out = "assets/hero.png";
    CHECK(en(sheet_fix_problem("assets/hero.png", g)).find("/out") == 0);  // the picture itself
    g.out = "Assets\\HERO.PNG";                                            // the same file on Windows and macOS
    CHECK(!sheet_fix_problem("assets/hero.png", g).empty());
    // other spellings of the same file are caught too: an empty segment, ".", "..", a backslash
    for (const char* same : {"assets//hero.png", "assets/./hero.png", "assets/x/../hero.png", "./assets/hero.png",
                             "assets\\sub\\..\\Hero.png"}) {
        g.out = same;
        CHECK_MESSAGE(en(sheet_fix_problem("assets/hero.png", g)).find("/out") == 0,
                      same);  // Preview and Apply stay off
        CHECK_MESSAGE(browser_same_file(same, "assets/hero.png"), same);
    }
    CHECK_FALSE(browser_same_file("assets/sub/hero.png", "assets/hero.png"));
    g.out = "Assets\\HERO.PNG";
    g.replaceSource = true;
    CHECK(sheet_fix_problem("assets/hero.png", g).empty());
    g.replaceSource = false;
    g.out = "assets/hero_fixed.png";
    CHECK(sheet_fix_problem("assets/hero.png", g).empty());
    g.out = "assets/hero_fixed.jpg";
    CHECK(!sheet_fix_problem("assets/hero.png", g).empty());
    g.out.clear();
    g.columns = 4;  // rows missing
    CHECK(en(sheet_fix_problem("assets/hero.png", g)).find("/columns") == 0);
    CHECK(!sheet_fix_args("assets/hero.png", g, false).contains("columns"));
}

TEST_CASE("project browser: the trace popup builds vector.trace arguments") {
    TraceForm f;
    Json a = trace_args("assets/art/hero.png", f, false);
    CHECK(a["image"] == "assets/art/hero.png");
    CHECK(a["colours"] == 8);
    CHECK(a["minArea"] == 4);
    CHECK(a["preview"] == false);
    CHECK(!a.contains("out"));
    CHECK(!a.contains("overwrite"));
    CHECK(!a.contains("dryRun"));
    f.colours = 500;
    f.minArea = 1;
    f.out = "assets/art/hero_trace.svg";
    f.overwrite = true;
    a = trace_args("assets/art/hero.png", f, true);
    CHECK(a["colours"] == 64);
    CHECK(a["minArea"] == 1);
    CHECK(a["out"] == "assets/art/hero_trace.svg");
    CHECK(a["overwrite"] == true);
    CHECK(a["dryRun"] == true);
    CHECK(trace_problem("a.png", f).empty());
    f.out = "hero.png";
    CHECK(en(trace_problem("a.png", f)).find("/out") == 0);
}

TEST_CASE("project browser: results of the art commands become popup lines and a toast") {
    const Json fix =
        Json::parse(R"({"path":"assets/hero_fixed.png","changed":true,"written":false,"dryRun":true,"pivot":"feet",
        "cell":[20,24],"sourceCell":[16,16],"mirrored":[3],
        "frames":[{"index":0,"offset":[1,-2]},{"index":3,"offset":[0,0],"mirrored":true}],
        "warnings":["a warning"],"nextSteps":["Nothing was written (dryRun)."]})");
    const std::vector<std::string> lines = en(browser_action_preview(BrowserAction::FixSheet, fix));
    REQUIRE(lines.size() >= 5);
    CHECK(lines[0] == "Would write assets/hero_fixed.png (pivot feet).");
    CHECK(lines[1] == "New cell 20 x 24 px (was 16 x 16).");
    CHECK(lines[2] == "Mirrored frames: 3.");
    CHECK(lines[3] == "Frame offsets (frame: dx,dy): 0: 1,-2; 3: 0,0.");
    CHECK(lines[4] == "Warning: a warning");
    CHECK(lines.back() == "Next: Nothing was written (dryRun).");

    const Json clean = Json::parse(R"({"path":"a.png","changed":false,"pivot":"feet","mirrored":[]})");
    CHECK(en(browser_action_preview(BrowserAction::FixSheet, clean)).front().find("needs no change") !=
          std::string::npos);
    // a new speed alone still rewrites the sheet entry: the preview does not say "nothing would be written"
    const std::vector<std::string> speed =
        en(browser_action_preview(BrowserAction::FixSheet, clean, Json{{"fps", 12.0}}));
    REQUIRE(!speed.empty());
    CHECK(speed.front().find("sheet entry") != std::string::npos);
    CHECK(speed.front().find("nothing would be written") == std::string::npos);

    const Json video =
        Json::parse(R"({"wouldWrite":"assets/walk_sheet.png","sampled":{"fps":12,"kept":20,"duplicatesDropped":2},
        "loop":{"enabled":true,"start":3,"end":10,"frames":8,"startTime":0.25,"endTime":0.833,"seamError":0.0123},
        "frameSize":[32,48],"imageSize":[128,96],"background":{"colour":"#00ff00"}})");
    const std::vector<std::string> v = en(browser_action_preview(BrowserAction::SheetFromVideo, video));
    REQUIRE(v.size() == 5);
    CHECK(v[0] == "Would write assets/walk_sheet.png and its sheet entry.");
    CHECK(v[1] == "Sampled at 12.00 fps: 20 frames kept, 2 repeated ones dropped.");
    CHECK(v[2].find("Loop found: 8 frames (3 to 10") == 0);
    CHECK(v[3] == "Each frame is 32 x 48 px; the sheet is 128 x 96 px.");

    const Json trace =
        Json::parse(R"({"width":16,"height":16,"colours":3,"paths":5,"nodes":40,"colourMatch":0.987,"path":"a.svg"})");
    const std::vector<std::string> t = en(browser_action_preview(BrowserAction::TraceToVector, trace));
    CHECK(t[1] == "Colours: 3. Paths: 5. Nodes: 40.");
    CHECK(t[2] == "Colour match 98.7% of the pixels.");

    // A result of the wrong shape never throws and says nothing.
    CHECK(browser_action_preview(BrowserAction::FixSheet, Json::array()).empty());
    CHECK(browser_action_preview(BrowserAction::SheetFromVideo, Json::parse(R"({"sampled":5,"loop":"x"})")).size() <=
          2);

    std::string file;
    CHECK(en(browser_action_done(BrowserAction::TraceToVector,
                                 Json::parse(R"({"written":"a.svg","paths":5,"nodes":40})"), file)) ==
          "Wrote a.svg. Paths: 5. Nodes: 40.");
    CHECK(file == "a.svg");
    CHECK(en(browser_action_done(BrowserAction::FixSheet,
                                 Json::parse(R"({"path":"b.png","written":true,"mirrored":[1,2]})"), file)) ==
          "Wrote b.png (2 frames mirrored).");
    CHECK(file == "b.png");
    browser_action_done(BrowserAction::FixSheet, Json::parse(R"({"path":"b.png","written":false,"changed":false})"),
                        file);
    CHECK(file.empty());
    CHECK(en(browser_action_done(BrowserAction::SheetFromVideo,
                                 Json::parse(R"({"out":"w.png","loop":{"frames":8},"frameSize":[4,5]})"), file)) ==
          "Wrote w.png (8 frames, 4 x 5 px each).");
    CHECK(browser_action_next_step(Json::parse(R"({"nextSteps":[1,"Look at it."]})")) == "Look at it.");
    CHECK(browser_action_next_step(Json::array()).empty());
}

TEST_CASE("project browser: the retopology popup builds model.retopo arguments and keeps its report") {
    const std::string path = "assets/models/hero.glb";
    RetopoForm f;
    Json a = retopo_args(path, f);
    CHECK(a == Json::parse(R"({"path":"assets/models/hero.glb","faces":2000,"keepHard":40.0,"bake":{"size":1024}})"));
    CHECK(retopo_problem(path, f).empty());

    f.faces = 800;
    f.symmetry = "x";
    f.bake = false;
    f.uv = "unwrap";
    f.out = "  assets/models/hero_low.model.json ";
    f.overwrite = true;
    a = retopo_args(path, f);
    CHECK(a["symmetry"] == "x");
    CHECK(a["bake"] == false);
    CHECK(a["uv"] == "unwrap");
    CHECK(a["out"] == "assets/models/hero_low.model.json");
    CHECK(a["overwrite"] == true);
    CHECK(retopo_problem(path, f).empty());
    f.out = "scenes/hero.model.json";
    CHECK(en(retopo_problem(path, f)).find("/out:") == 0);
    f.out = "assets/models/hero.glb";
    CHECK(en(retopo_problem(path, f)).find("/out:") == 0);

    const Json result = Json::parse(R"({
        "path":"assets/models/hero_retopo.model.json","summary":"Retopologised.",
        "maps":{"color":"assets/a.png","normal":"assets/b.png"},
        "report":{"meanDistance":0.0012,"maxDistance":0.01,"uv":{"charts":6,"seamInSight":{"share":0.25}},
                  "warnings":["a warning"]},
        "nextSteps":["Open it."]})");
    const std::vector<std::string> lines = en(browser_action_preview(BrowserAction::Retopologise, result));
    REQUIRE(lines.size() == 7);
    CHECK(lines[0] == "Retopologised.");
    CHECK(lines[1] == "Wrote assets/models/hero_retopo.model.json.");
    CHECK(lines[2] == "Distance to the original: 0.0012 on average, 0.0100 at most.");
    CHECK(lines[3] == "UVs: 6 charts, 25% of the seam length in sight.");
    CHECK(lines[4] == "Maps baked: color, normal.");
    CHECK(lines[5] == "Warning: a warning");
    CHECK(lines[6] == "Next: Open it.");
    std::string file;
    CHECK(en(browser_action_done(BrowserAction::Retopologise, result, file)) ==
          "Wrote assets/models/hero_retopo.model.json. Retopologised.");
    CHECK(file == "assets/models/hero_retopo.model.json");
    CHECK(en(browser_action_done(BrowserAction::Retopologise, Json::object(), file)) == "Nothing was written.");
    CHECK(file.empty());
}

TEST_CASE("project browser: the index answers like a fresh sort, with ties kept in path order") {
    ProjectListing l = sample();
    l.files.push_back(BrowserFile{"zz/b.png", "texture", 4000, 0});
    l.files.push_back(BrowserFile{"zz/A.png", "texture", 4000, 0});
    const FileIndex index = index_files(l);
    std::vector<std::uint32_t> found;
    auto run = [&](const BrowserQuery& q) {
        query_files(l, index, q, found);
        return paths(l, std::vector<std::size_t>(found.begin(), found.end()));
    };
    BrowserQuery q;
    q.type = "texture";
    q.sort = BrowserSort::Size;
    q.descending = true;
    CHECK(run(q) == std::vector<std::string>{"assets/Hero.png", "zz/A.png", "zz/b.png"});
    q.sort = BrowserSort::Name;
    CHECK(run(q) == std::vector<std::string>{"zz/b.png", "zz/A.png", "assets/Hero.png"});
    q = BrowserQuery{};
    q.sort = BrowserSort::Type;
    q.descending = true;
    CHECK(run(q) == std::vector<std::string>{"assets/Hero.png", "zz/A.png", "zz/b.png", "scenes/main.scene.json",
                                             "prefabs/enemy.prefab.json", "factoria.json", "assets/audio/jump.wav",
                                             "assets/audio/Music.ogg"});
    q = BrowserQuery{};
    q.folder = "zz";
    CHECK(run(q) == std::vector<std::string>{"zz/A.png", "zz/b.png"});
    q.search = "JUMP";  // a search looks through the whole project
    CHECK(run(q) == std::vector<std::string>{"assets/audio/jump.wav"});
    q = BrowserQuery{};
    q.type = "font";  // a type no file has
    CHECK(run(q).empty());
    q = BrowserQuery{};
    q.folder = "assets/empty";
    CHECK(run(q).empty());
}

TEST_CASE("project browser: folders whose names share a start keep their own children") {
    ProjectListing l;
    l.folders = {"a", "a-b", "a/c", "B"};
    l.files.push_back(BrowserFile{"a/c/x.png", "texture", 1, 0});
    l.files.push_back(BrowserFile{"a-b/y.png", "texture", 1, 0});
    const FolderNode root = build_folder_tree(l);
    REQUIRE(root.children.size() == 3);
    CHECK(root.fileCount == 2);
    CHECK(root.children[0].path == "a");
    CHECK(root.children[1].path == "a-b");
    CHECK(root.children[2].path == "B");
    const FolderMap at = folder_map(root);
    CHECK(at.size() == 4);
    REQUIRE(at.count("a/c") == 1);
    CHECK(at.at("a/c")->fileCount == 1);
    CHECK(at.at("a")->children.size() == 1);
}

TEST_CASE("project browser: a scan stops at its limit or when cancelled, and a read holds everything built from it") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fa::fs::make_temp_dir_until_exit("fa_browser_read_test").value();
    stdfs::create_directories(dir / "assets");
    for (const char* name : {"a.png", "b.png", "c.png", "d.png"}) std::ofstream(dir / "assets" / name) << "x";
    std::ofstream(dir / u8"assets" / u8"canción.wav") << "x";
    const std::string at = fa::fs::path_to_utf8(dir);
    const ProjectListing cut = scan_project(at, 3);
    CHECK(cut.truncated);
    CHECK(cut.files.size() == 3);
    std::atomic<bool> cancel{true};
    CHECK(scan_project(at, kMaxProjectFiles, &cancel).files.empty());
    cancel = false;
    const ProjectSnapshot read = read_project(at, *file_kinds(), cancel);
    CHECK_FALSE(read.listing.truncated);
    REQUIRE(read.listing.files.size() == 5);
    CHECK(read.listing.files[3].path == "assets/canción.wav");
    CHECK(read.listing.files[3].type == "audio");
    CHECK(read.listing.files[3].size == 1);
    CHECK(read.listing.files[3].modified != 0);
    CHECK(read.index.byName.size() == 5);
    CHECK(read.tree.fileCount == 5);
    CHECK(read.folders.count("assets") == 1);
    CHECK(read.stale.empty());

    const RecipeCheck same = check_recipes(at, read.listing.recipes, read.inputsStamp, false);
    CHECK_FALSE(same.changed);
    const RecipeCheck again = check_recipes(at, read.listing.recipes, read.inputsStamp, true);
    CHECK(again.changed);
    CHECK(again.recipes.empty());
}

TEST_CASE("file kinds: a tool adds a kind of its own and takes it away") {
    const std::uint64_t before = file_kinds_revision();
    const auto built = file_kinds();
    REQUIRE(kind_of_file(*built, "a/b.PREFAB.json") != nullptr);
    CHECK(kind_of_file(*built, "a/b.PREFAB.json")->id == "prefab");
    CHECK(kind_of_file(*built, "a/b.animgraph.json")->id == "animGraph");
    CHECK(kind_of_file(*built, "a/b.anim.json")->id == "clip3d");
    CHECK(kind_of_file(*built, "factoria.json") == nullptr);
    CHECK(file_type_of(*built, "a/b.png") == "texture");

    FileKind note;
    note.id = "note";
    note.endings = {".note.json"};
    note.name = "Note";
    note.type = "note";
    CHECK(add_file_kind(note).ok());
    CHECK(file_kinds_revision() == before + 1);
    CHECK(file_type_of(*file_kinds(), "a/b.note.json") == "note");
    CHECK(file_type_filters(*file_kinds()).back() == "note");
    CHECK(kind_of_file(*built, "a/b.note.json") == nullptr);  // a table given out does not change

    CHECK_FALSE(add_file_kind(note).ok());  // the id is taken
    FileKind other = note;
    other.id = "other";
    CHECK_FALSE(add_file_kind(other).ok());  // the ending is taken
    other.endings = {"txt"};
    CHECK_FALSE(add_file_kind(other).ok());  // no dot
    other.endings = {".TXT"};
    CHECK_FALSE(add_file_kind(other).ok());  // not lower case
    other.endings.clear();
    CHECK_FALSE(add_file_kind(other).ok());
    CHECK(file_kinds_revision() == before + 1);

    CHECK(remove_file_kind("note"));
    CHECK_FALSE(remove_file_kind("note"));
    CHECK(file_type_of(*file_kinds(), "a/b.note.json") == "other");
    CHECK(file_type_filters(*file_kinds()) == browser_type_filters());
}

namespace {

// Textures that are only numbers, and pictures of the size the path says ("name_<width>x<height>"; "bad": none).
struct FakePictures {
    std::uint32_t made = 0;
    std::set<std::uint32_t> alive;
    FileThumbnails thumbs;

    FakePictures() {
        FileThumbnails::Textures textures;
        textures.make = [this](const Image&, std::uint32_t& texture, std::uint32_t& view) {
            texture = view = ++made;
            alive.insert(texture);
            return true;
        };
        textures.drop = [this](std::uint32_t texture, std::uint32_t) { CHECK(alive.erase(texture) == 1); };
        thumbs.set_functions(std::move(textures), [](const std::string& path) {
            Image out;
            const std::size_t at = path.find_last_of('_');
            if (path.starts_with("bad") || at == std::string::npos) return out;
            out.width = std::atoi(path.c_str() + at + 1);
            out.height = std::atoi(path.c_str() + path.find('x', at) + 1);
            out.rgba.assign(std::size_t(out.width) * std::size_t(out.height) * 4u, 128);
            return out;
        });
    }
    // Until nothing is on its way; false: it took far too long.
    bool settle() {
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(30);
        do {
            thumbs.pump();
            if (!thumbs.busy()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        } while (std::chrono::steady_clock::now() < until);
        return false;
    }
};

}  // namespace

TEST_CASE("files panel: pictures are read on their own thread, scaled, kept and read again when the file changes") {
    FakePictures p;
    CHECK(p.thumbs.get("a_200x100", 1, 64) == nullptr);  // asking is what reads it
    CHECK(p.thumbs.busy());
    CHECK(p.thumbs.get("bad_1x1", 1, 64) == nullptr);
    REQUIRE(p.settle());
    const ThumbnailPicture* a = p.thumbs.get("a_200x100", 1, 64);
    REQUIRE(a != nullptr);
    CHECK(a->width == 200);  // of the file
    CHECK(a->height == 100);
    CHECK(p.thumbs.bytes() == 64u * 32u * 4u);  // of the texture, scaled to the side asked for
    CHECK(p.thumbs.failed("bad_1x1"));
    CHECK_FALSE(p.thumbs.failed("a_200x100"));
    const int reads = p.thumbs.reads();
    CHECK(p.thumbs.get("a_200x100", 1, 64) != nullptr);
    CHECK(p.thumbs.get("bad_1x1", 1, 64) == nullptr);
    CHECK_FALSE(p.thumbs.busy());  // neither is read again
    CHECK(p.thumbs.reads() == reads);

    // Another stamp: the old picture stays until the new one is made, and the old texture is dropped.
    const std::uint32_t old = p.thumbs.get("a_200x100", 1, 64)->view;
    const ThumbnailPicture* meanwhile = p.thumbs.get("a_200x100", 2, 64);
    REQUIRE(meanwhile != nullptr);
    CHECK(meanwhile->view == old);
    REQUIRE(p.settle());
    CHECK(p.thumbs.get("a_200x100", 2, 64)->view != old);
    CHECK(p.alive.size() == 1);
    CHECK(p.thumbs.held() == 1);

    // A large picture of the same file is kept apart from its tile.
    CHECK(p.thumbs.get("a_200x100", 2, 1024) == nullptr);
    REQUIRE(p.settle());
    CHECK(p.thumbs.held() == 2);
    CHECK(p.thumbs.bytes() == 64u * 32u * 4u + 200u * 100u * 4u);
    p.thumbs.clear();
    CHECK(p.alive.empty());
    CHECK(p.thumbs.bytes() == 0);
}

TEST_CASE("files panel: pictures not looked at make room, those on screen stay") {
    FakePictures p;
    // 256 x 256 x 4 bytes each: the budget holds 192.
    const int fit = int(FileThumbnails::kBudget / (256u * 256u * 4u));
    const auto name = [](int i) { return "p" + std::to_string(i) + "_256x256"; };
    for (int i = 0; i < fit; ++i) p.thumbs.get(name(i), 1, 256);
    REQUIRE(p.settle());
    CHECK(p.thumbs.held() == std::size_t(fit));
    for (int i = 0; i < 10; ++i) p.thumbs.release(name(i));
    for (int i = fit; i < fit + 4; ++i) p.thumbs.get(name(i), 1, 256);
    REQUIRE(p.settle());
    CHECK(p.thumbs.bytes() <= FileThumbnails::kBudget);
    CHECK(p.thumbs.held() == std::size_t(fit));
    CHECK(p.thumbs.get(name(fit + 3), 1, 256) != nullptr);
    CHECK(p.thumbs.get(name(20), 1, 256) != nullptr);  // on screen: kept

    // Released before it was read: it is not read at all.
    const int reads = p.thumbs.reads();
    p.thumbs.get("later_8x8", 1, 64);
    p.thumbs.release("later_8x8");
    REQUIRE(p.settle());
    CHECK(p.thumbs.reads() == reads);
    CHECK(p.alive.size() == p.thumbs.held());
}

TEST_CASE("files panel: a build lets go of the tiles it no longer asks for") {
    FakePictures p;
    p.thumbs.get("a_8x8", 1, 64);
    p.thumbs.get("b_8x8", 1, 64);
    p.thumbs.end_build();
    p.thumbs.get("a_8x8", 1, 64);
    p.thumbs.end_build();  // b is no longer shown: still waiting, so it is not read
    REQUIRE(p.settle());
    CHECK(p.thumbs.reads() == 1);
    CHECK(p.thumbs.held() == 1);

    // A whole folder left while no grid is declared (a search shows a list instead): its pictures may make room.
    const int fit = int(FileThumbnails::kBudget / (256u * 256u * 4u));
    const auto name = [](int i) { return "p" + std::to_string(i) + "_256x256"; };
    for (int i = 0; i < fit; ++i) p.thumbs.get(name(i), 1, 256);
    p.thumbs.end_build();
    REQUIRE(p.settle());
    p.thumbs.end_build();  // a build that asks for none
    for (int i = fit; i < fit + 8; ++i) p.thumbs.get(name(i), 1, 256);
    p.thumbs.end_build();
    REQUIRE(p.settle());
    CHECK(p.thumbs.bytes() <= FileThumbnails::kBudget);
}

TEST_CASE("files panel: the prefab an entity dropped on a folder is saved as") {
    CHECK(fa::editor::prefab_path_in("", "enemy") == "prefabs/enemy.prefab.json");
    CHECK(fa::editor::prefab_path_in("prefabs/foes", "enemy_2") == "prefabs/foes/enemy_2.prefab.json");
    // No character of a file name's place, and never a hidden file.
    CHECK(fa::editor::prefab_path_in("art", "a/b:c*d?\"e<f>g|h\\i") == "art/a_b_c_d__e_f_g_h_i.prefab.json");
    CHECK(fa::editor::prefab_path_in("", ".dot") == "prefabs/entity.dot.prefab.json");
    CHECK(fa::editor::prefab_path_in("", "") == "prefabs/entity.prefab.json");
    CHECK(fa::editor::prefab_path_in("", std::string(500, 'x')).size() < 150);
    // A long id is cut between characters, never inside one.
    const std::string accented = "a" + std::string(reinterpret_cast<const char*>(u8"ññññññññññññññññññññññññññññññ")) +
                                 std::string(reinterpret_cast<const char*>(u8"ññññññññññññññññññññññññññññññ"));
    CHECK(fa::is_valid_utf8(fa::editor::prefab_path_in("", accented + accented)));
}

TEST_CASE("files panel: 50,000 files: a build reads what is on screen, and a still one asks for no frame") {
    ProjectBrowser pb;
    for (int folder = 0; folder < 500; ++folder) {
        char name[64];
        std::snprintf(name, sizeof name, "assets/f%03d", folder);
        pb.listing.folders.push_back(name);
        for (int i = 0; i < 100; ++i) {
            char file[96];
            std::snprintf(file, sizeof file, "%s/p%02d.png", name, i);
            pb.listing.files.push_back(BrowserFile{file, "texture", 100, 0});
        }
    }
    REQUIRE(pb.listing.files.size() == kMaxProjectFiles);
    pb.listing.folders.insert(pb.listing.folders.begin(), "assets");
    pb.tree = build_folder_tree(pb.listing);
    pb.folders = folder_map(pb.tree);
    pb.index = index_files(pb.listing);
    pb.scanned = true;

    // Every read of a row by the grid, counted.
    struct CountingRows : FileRows {
        mutable std::size_t reads = 0;
        std::string key(std::size_t i) const override { return ++reads, FileRows::key(i); }
        std::string text(std::size_t i) const override { return ++reads, FileRows::text(i); }
        std::string badge(std::size_t i) const override { return ++reads, FileRows::badge(i); }
        std::string mark(std::size_t i) const override { return ++reads, FileRows::mark(i); }
    } rows;
    rows.browser = &pb;
    FolderRows folders;
    folders.browser = &pb;
    CHECK(rows.answer(false));
    CHECK_FALSE(rows.answer(false));  // the same question: the list stands
    REQUIRE(rows.count() == kMaxProjectFiles);

    toolui::Strings strings;
    toolui::Ui ui{"test", strings};
    const toolui::Theme theme = toolui::Theme::graphite();
    toolui::Selection view, folderView;
    toolui::OpenKeys open;
    open.set(kRootFolder, true, false);
    double now = 0.0;
    std::size_t tiles = 0;
    const auto build = [&] {
        ui.begin({800, 600, 1.0f}, theme);
        toolui::TreeProps tree;
        tree.name = toolui::literal_text("Folders");
        tree.model = &folders;
        tree.selection = &folderView;
        tree.open = &open;
        tree.layout.width = 200.0f;
        tree.layout.height = 250.0f;
        (void)toolui::tree(ui, "folders", tree);
        rows.answer(false);
        toolui::GridProps grid;
        grid.name = toolui::literal_text("Files");
        grid.model = &rows;
        grid.selection = &view;
        grid.tile = 72.0f;
        grid.layout.width = 800.0f;
        grid.layout.height = 300.0f;
        tiles = toolui::grid(ui, "grid", grid).declared;
        ui.end();
    };
    int builds = 0;
    while (builds < 100 && ui.next_frame(now += 5.0, {800, 600, 1.0f}).build) {
        build();
        ++builds;
    }
    CHECK(builds < 20);
    CHECK(ui.errors().empty());
    CHECK(tiles > 0);
    CHECK(tiles < 200);
    CHECK(ui.find(toolui::Role::TreeItem, "f000").size() <= 1);

    rows.reads = 0;
    ui.invalidate();
    build();
    CHECK(rows.reads < 1000);
    while (builds < 120 && ui.next_frame(now += 5.0, {800, 600, 1.0f}).build) {
        build();
        ++builds;
    }
    CHECK_FALSE(ui.next_frame(now += 5.0, {800, 600, 1.0f}).build);  // still: nothing asks for a frame

    // Another question is answered once.
    pb.query.search = "p07";
    CHECK(rows.answer(false));
    CHECK_FALSE(rows.answer(false));
    CHECK(rows.count() == 500);
}
