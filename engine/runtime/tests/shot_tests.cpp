// game.screenshot region / zoom / filmstrip / temporary files, render.inspect and render.pick.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/image_exr.h"
#include "fa/core/profiler.h"
#include "fa/core/screenshot_files.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Shot Test",
  "id": "com.example.shottest",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// Pixel-perfect 320x180 view, origin at the centre: x = 160 + worldX, y = 90 - worldY.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": { "clearColor": "#202020" } } },
    { "id": "left", "components": { "Transform": { "position": [-25, 0, 0] },
                                    "Shape2D": { "size": [50, 40], "color": "#808080" } } },
    { "id": "right", "components": { "Transform": { "position": [25, 0, 0] },
                                     "Shape2D": { "size": [50, 40], "color": "#c0c0c0" } } },
    { "id": "mover", "components": { "Transform": { "position": [-150, 60, 0] },
                                     "Shape2D": { "size": [10, 10], "color": "#ff0000", "layer": 9 } } }
  ]
})";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name, const char* scene = kScene) {
        dir = fs::make_temp_dir("fa_shot_test_" + name).value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << scene;
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

EngineConfig headless_cfg(const TempProject& p) {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    return c;
}

std::array<int, 3> rgb(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + x) * 4];
    return {p[0], p[1], p[2]};
}

}  // namespace

TEST_CASE("game.screenshot: region and zoom give round(w * zoom) x round(h * zoom), sharp up to 4x and blocky above") {
    TempProject p("region");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(1);
    auto shot = [&](Json args) {
        args["path"] = (p.dir / "r.png").generic_string();
        auto r = c.call("game.screenshot", args);
        INFO(r.error.dump());
        REQUIRE(r.ok);
        auto img = load_image((p.dir / "r.png").generic_string());
        REQUIRE(img.ok());
        CHECK(r.result["width"] == img->width);
        CHECK(r.result["height"] == img->height);
        return *img;
    };
    // The edge between the grey boxes is at design x = 160 (#808080 on the left, #c0c0c0 on the right).
    Image z4 = shot(Json{{"region", Json::array({150, 80, 20, 10})}, {"zoom", 4}});
    CHECK(z4.width == 80);
    CHECK(z4.height == 40);
    CHECK(rgb(z4, 39, 20)[0] == doctest::Approx(0x80).epsilon(0.03));  // left of x = 160 (160-150 = 10 -> 40 px)
    CHECK(rgb(z4, 41, 20)[0] == doctest::Approx(0xc0).epsilon(0.03));
    // Above 4x: still the exact size, the edge is a hard block at a multiple of the 4x pixel.
    Image z8 = shot(Json{{"region", Json::array({150, 80, 20, 10})}, {"zoom", 8}});
    CHECK(z8.width == 160);
    CHECK(z8.height == 80);
    CHECK(rgb(z8, 79, 40)[0] == doctest::Approx(0x80).epsilon(0.03));
    CHECK(rgb(z8, 81, 40)[0] == doctest::Approx(0xc0).epsilon(0.03));
    Image z32 = shot(Json{{"region", Json::array({155, 85, 10, 5})}, {"zoom", 32}});
    CHECK(z32.width == 320);
    CHECK(z32.height == 160);
    // Fractional zoom and the whole view with zoom.
    CHECK(shot(Json{{"region", Json::array({150, 80, 20, 10})}, {"zoom", 0.5}}).width == 10);
    Image whole = shot(Json{{"zoom", 2}});
    CHECK(whole.width == 640);
    CHECK(whole.height == 360);
    // A region that sticks out of the view is clamped to it.
    Image clamped = shot(Json{{"region", Json::array({300, 160, 100, 100})}, {"zoom", 2}});
    CHECK(clamped.width == 40);
    CHECK(clamped.height == 40);
    // The game is unchanged afterwards.
    CHECK(e.renderer()->target_width() == 320);

    // Mistakes teach.
    for (Json bad : {Json{{"region", Json::array({0, 0, 10, 10})}, {"zoom", 50}},
                     Json{{"region", Json::array({400, 0, 10, 10})}}, Json{{"region", Json::array({0, 0, 0, 10})}},
                     Json{{"zoom", 2}, {"scale", 2}}, Json{{"region", Json::array({0, 0, 320, 180})}, {"zoom", 32}},
                     Json{{"columns", 2}}, Json{{"regoin", Json::array({0, 0, 1, 1})}}}) {
        auto r = c.call("game.screenshot", bad);
        INFO(bad.dump());
        CHECK_FALSE(r.ok);
        CHECK_FALSE(r.error.dump().empty());
    }
    CHECK(c.call("game.screenshot", Json{{"regoin", Json::array({0, 0, 1, 1})}}).error.dump().find("region") !=
          std::string::npos);
}

TEST_CASE(
    "game.screenshot: without path the picture is temporary, with path it is kept, and an old one is pruned at init") {
    TempProject p("temp");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(3);
    auto r = c.call("game.screenshot", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["temporary"] == true);
    CHECK_FALSE(r.result.contains("path"));  // no path promised as persistent
    CHECK(r.result["$image"]["temporary"] == true);
    CHECK(r.result["note"].get<std::string>().find("path") != std::string::npos);
    const stdfs::path file = r.result["$image"]["path"].get<std::string>();
    CHECK(file.filename() == "frame_3.png");
    CHECK(stdfs::exists(file));
    // A consumer that attached the image deletes it with discard_temporary_image.
    CHECK(discard_temporary_image(r.result["$image"], p.dir));
    CHECK_FALSE(stdfs::exists(file));
    // Other kinds of picture have their own names, so one does not overwrite the other.
    auto reg = c.call("game.screenshot", Json{{"region", Json::array({0, 0, 40, 20})}, {"zoom", 2}});
    REQUIRE(reg.ok);
    CHECK(stdfs::path(reg.result["$image"]["path"].get<std::string>()).filename() == "frame_3_region.png");
    // With a path: kept, `path` in the result, no temporary flag.
    const std::string mine =
        (p.dir / "shots" / "mine.png").generic_string();  // a caller's path: inside the project, not a managed folder
    auto kept = c.call("game.screenshot", Json{{"path", mine}});
    REQUIRE_MESSAGE(kept.ok, kept.error.dump());
    CHECK(stdfs::equivalent(stdfs::path(kept.result["path"].get<std::string>()), stdfs::path(mine)));
    CHECK_FALSE(kept.result.contains("temporary"));
    CHECK_FALSE(kept.result["$image"].contains("temporary"));
    CHECK_FALSE(discard_temporary_image(kept.result["$image"], p.dir));
    CHECK(stdfs::exists(mine));
    e.shutdown();

    // Opening the project again removes engine-named shots older than 3 days, not the user's.
    const stdfs::path shots = p.dir / ".factoria" / "screenshots";
    std::ofstream(shots / "frame_77.png", std::ios::binary) << "x";
    stdfs::last_write_time(shots / "frame_77.png", stdfs::file_time_type::clock::now() - std::chrono::hours(24 * 10));
    stdfs::last_write_time(mine, stdfs::file_time_type::clock::now() - std::chrono::hours(24 * 10));
    Engine again;
    REQUIRE_MESSAGE(again.init(headless_cfg(p), nullptr, &err), err);
    CHECK_FALSE(stdfs::exists(shots / "frame_77.png"));
    CHECK(stdfs::exists(mine));
}

TEST_CASE("game.screenshot: a filmstrip steps the game and lays the captures out in a labelled grid") {
    TempProject p("film");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(2);
    const int start = int(c.call("game.step", Json{{"frames", 0}}).result["frame"]);
    // Tile size = region size * zoom; 13 tiles in 4 columns.
    auto r = c.call("game.screenshot", Json{{"frames", 48},
                                            {"everyFrames", 4},
                                            {"columns", 4},
                                            {"zoom", 1},
                                            {"region", Json::array({100, 60, 120, 60})},
                                            {"path", (p.dir / "film.png").generic_string()}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["tiles"].size() == 13);
    CHECK(r.result["tiles"][0]["offset"] == 0);
    CHECK(r.result["tiles"][0]["frame"] == start);
    CHECK(r.result["tiles"][1]["offset"] == 4);
    CHECK(r.result["tiles"][12]["frame"] == start + 48);
    CHECK(r.result["frame"] == start + 48);  // the game really advanced
    CHECK(r.result["columns"] == 4);
    CHECK(r.result["rows"] == 4);
    CHECK(r.result["tileWidth"] == 120);
    CHECK(r.result["tileHeight"] == 60);
    const int gap = int(r.result["width"]) - 4 * 120;  // 5 gaps
    CHECK(gap % 5 == 0);
    CHECK(r.result["height"] == 4 * 60 + gap);
    auto img = load_image((p.dir / "film.png").generic_string());
    REQUIRE(img.ok());
    CHECK(img->width == r.result["width"]);
    // The first tile shows the grey boxes: below the label, the pixel at design (160, 90) is #c0c0c0 on the right of the edge.
    const int g = gap / 5;
    CHECK(rgb(*img, g + (165 - 100), g + (90 - 60))[0] == doctest::Approx(0xc0).epsilon(0.03));
    // The label of the first tile is drawn in its top-left corner (white pixels).
    bool white = false;
    for (int y = 0; y < 14; ++y)
        for (int x = 0; x < 30; ++x) white |= rgb(*img, g + x, g + y) == std::array<int, 3>{255, 255, 255};
    CHECK(white);

    // Without zoom the tiles are sized so the sheet is about 2048 px wide at most, never enlarged; temporary file name.
    auto auto_zoom = c.call("game.screenshot", Json{{"frames", 4}, {"everyFrames", 2}});
    REQUIRE_MESSAGE(auto_zoom.ok, auto_zoom.error.dump());
    CHECK(auto_zoom.result["tiles"].size() == 3);
    CHECK(auto_zoom.result["width"].get<int>() <= 2100);
    CHECK(auto_zoom.result["zoom"].get<double>() <= 1.0);
    CHECK(stdfs::path(auto_zoom.result["$image"]["path"].get<std::string>()).filename().string().find("_sheet.png") !=
          std::string::npos);
    CHECK(auto_zoom.result["temporary"] == true);

    // Limits teach: too many tiles, a sheet over 8192 px, everyFrames without frames.
    auto many = c.call("game.screenshot", Json{{"frames", 200}, {"everyFrames", 1}});
    REQUIRE_FALSE(many.ok);
    CHECK(many.error.dump().find("everyFrames") != std::string::npos);
    auto huge = c.call("game.screenshot", Json{{"frames", 20}, {"everyFrames", 1}, {"zoom", 8}, {"columns", 8}});
    REQUIRE_FALSE(huge.ok);
    CHECK(huge.error.dump().find("8192") != std::string::npos);
    CHECK_FALSE(c.call("game.screenshot", Json{{"everyFrames", 2}}).ok);
}

TEST_CASE("render.inspect: a luminance profile along a line lists the hard steps") {
    TempProject p("inspect");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(1);
    // Along y = 90: clear colour (32) | #808080 from x = 110 | #c0c0c0 from x = 160 | clear again from x = 210.
    auto r = c.call("render.inspect", Json::parse(R"({"from":[100,90],"to":[220,90],"threshold":20})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["count"] == 121);
    CHECK(r.result["samples"].size() == 121);
    CHECK(r.result["samples"][0].get<int>() == doctest::Approx(32).epsilon(0.1));
    CHECK(r.result["samples"][50].get<int>() == doctest::Approx(128).epsilon(0.03));
    CHECK(r.result["samples"][80].get<int>() == doctest::Approx(192).epsilon(0.03));
    REQUIRE(r.result["steps"].size() == 3);
    CHECK(r.result["steps"][0]["at"][0].get<double>() == doctest::Approx(110.0).epsilon(0.005));
    CHECK(r.result["steps"][0]["delta"].get<double>() > 80);
    CHECK(r.result["steps"][1]["at"][0].get<double>() == doctest::Approx(160.0).epsilon(0.005));
    CHECK(r.result["steps"][1]["delta"].get<double>() == doctest::Approx(64).epsilon(0.05));
    CHECK(r.result["steps"][2]["at"][0].get<double>() == doctest::Approx(210.0).epsilon(0.005));
    CHECK(r.result["steps"][2]["delta"].get<double>() < -100);
    CHECK(r.result["stepCount"] == 3);
    // A threshold above the biggest jump finds nothing; a lower one on a flat stretch finds nothing either.
    CHECK(c.call("render.inspect", Json::parse(R"({"from":[100,90],"to":[220,90],"threshold":200})"))
              .result["steps"]
              .empty());
    CHECK(c.call("render.inspect", Json::parse(R"({"from":[140,90],"to":[155,90],"threshold":1})"))
              .result["steps"]
              .empty());
    // Only the edge between the boxes, at a higher render scale: the position is still in design pixels.
    auto fine = c.call("render.inspect",
                       Json::parse(R"({"from":[150,90],"to":[170,90],"threshold":20,"scale":4,"channel":"red"})"));
    REQUIRE_MESSAGE(fine.ok, fine.error.dump());
    CHECK(fine.result["count"] == 81);
    REQUIRE(fine.result["steps"].size() == 1);
    CHECK(fine.result["steps"][0]["at"][0].get<double>() == doctest::Approx(160.0).epsilon(0.001));
    // A vertical line down the red mover is not in the view's middle; mistakes teach.
    CHECK_FALSE(c.call("render.inspect", Json::parse(R"({"from":[0,0],"to":[500,0]})")).ok);
    CHECK_FALSE(c.call("render.inspect", Json::parse(R"({"from":[0,0],"to":[10,0],"threshold":0})")).ok);
    auto bad = c.call("render.inspect", Json::parse(R"({"from":[0,0],"to":[10,0],"channel":"lum"})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("luminance") != std::string::npos);
    CHECK_FALSE(c.call("render.inspect", Json::parse(R"({"from":[0,0]})")).ok);
}

TEST_CASE("render.frame_graph: the graph of the last frame with the time of every pass") {
    TempProject p("frame-graph");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(1);
    auto r = c.call("render.frame_graph", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json& j = r.result;
    CHECK(j["source"] == "frame");
    CHECK(j["backend"].is_string());
    const Json& order = j["graph"]["order"];
    const Json& times = j["passTimes"];
    REQUIRE(times.size() == order.size());
    REQUIRE(times.size() > 0);
    for (std::size_t i = 0; i < times.size(); ++i) {
        CHECK(times[i]["name"] == order[i]);
        CHECK(times[i]["cpuMs"].get<double>() >= 0.0);
    }
    int passes = 0;
    for (const Json& job : j["jobTimes"]) passes += job["passes"].get<int>();
    CHECK(passes == int(times.size()));
    CHECK(j["gpu"]["supported"].is_boolean());
    CHECK(j["gpu"]["maxTimedPasses"].get<int>() > 0);
    // The stats of the frame carry the sort-key fallback count too.
    auto st = c.call("game.render_stats", Json::object());
    REQUIRE_MESSAGE(st.ok, st.error.dump());
    CHECK(st.result["sortKeyFallbacks"] == 0);
    // `frame` is the engine's frame counter; profileFrames how many frames the call drew to get GPU times.
    CHECK(j["frame"] == Json(e.frame_index()));
    CHECK(j["profileFrames"].is_number_integer());
    // The call puts the profiler back as it found it; the GPU numbers are -1 or not negative.
    CHECK_FALSE(Profiler::on());
    const bool timed = j["gpu"]["supported"].get<bool>();
    if (!timed) {
        CHECK(j["profileFrames"] == 0);  // no GPU timer on this backend: no frame is drawn for nothing
        CHECK(j["gpu"]["reason"].is_string());
    } else {
        CHECK(j["profileFrames"].get<int>() <= 8);
        CHECK(j["gpu"]["measuring"] == true);
    }
    for (const Json& pt : times) CHECK((pt["gpuMs"].get<double>() == -1.0 || pt["gpuMs"].get<double>() >= 0.0));
    // The post-processing passes on their own: a number, or null with "unavailable" and the reason, never 0.
    REQUIRE(j["postProcess"].is_object());
    const Json& post = j["postProcess"];
    CHECK(post["passes"].is_array());
    CHECK(post["cpuMs"].get<double>() >= 0.0);
    if (post["gpuMs"].is_null()) {
        CHECK(post["gpuStatus"] == "unavailable");
        CHECK(post["gpuReason"].is_string());
    } else {
        CHECK(post["gpuStatus"] == "measured");
        CHECK(post["gpuMs"].get<double>() >= 0.0);
    }
    // profileFrames 0 reads what is there: nothing drawn, and the profiler is not touched.
    auto none = c.call("render.frame_graph", Json{{"profileFrames", 0}});
    REQUIRE_MESSAGE(none.ok, none.error.dump());
    CHECK(none.result["profileFrames"] == 0);
    CHECK(none.result["gpu"]["measuring"] == false);
    for (const Json& pt : none.result["passTimes"]) CHECK(pt["gpuMs"].get<double>() == -1.0);
    CHECK_FALSE(Profiler::on());
    // A profiler that is already on stays on and is not fed extra frames.
    {
        Profiler::get().set_enabled(true);
        auto on = c.call("render.frame_graph", Json{{"profileFrames", 5}});
        const bool stillOn = Profiler::on();
        Profiler::get().set_enabled(false);
        REQUIRE_MESSAGE(on.ok, on.error.dump());
        CHECK(stillOn);
        CHECK(on.result["profileFrames"] == 0);
    }
    // The count is checked: an integer from 0 to 60.
    for (const char* text : {R"({"profileFrames":61})", R"({"profileFrames":-1})", R"({"profileFrames":2.5})",
                             R"({"profileFrames":"8"})"}) {
        INFO(text);
        auto badFrames = c.call("render.frame_graph", Json::parse(text));
        REQUIRE_FALSE(badFrames.ok);
        CHECK(badFrames.error.dump().find("profileFrames") != std::string::npos);
    }
    // Unknown arguments say which one.
    auto bad = c.call("render.frame_graph", Json{{"job", "camera:0"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("job") != std::string::npos);
}

TEST_CASE("render.frame_graph: an engine without a renderer says so") {
    TempProject p("frame-graph-none");
    Engine e;
    std::string err;
    EngineConfig cfg = headless_cfg(p);
    cfg.graphics = false;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    auto r = e.commands().call("render.frame_graph", Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("renderer") != std::string::npos);
}

TEST_CASE("render.light_probes: a test by commands reads it until a realtime ProbeVolume is settled") {
    TempProject p("light-probes-settled");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    World& w = e.world();
    // The captures need what a RealtimeGI grid needs: without a renderer, or on a GPU that cannot blend into RGBA16F,
    // nothing is captured and there is nothing to wait for.
    const Entity room = w.create("room");
    w.add<RealtimeGI>(room).size = {2, 0, 2};
    e.step(1);
    auto grid = c.call("render.gi_grid", Json::object());
    if (!grid.ok) {
        CHECK(grid.error.dump().find("renderer") != std::string::npos);
        return;
    }
    REQUIRE(grid.result["grids"].size() == 1);
    if (grid.result["grids"][0]["state"] == "unsupported") {
        MESSAGE("render.light_probes: this GPU cannot capture probes: ", grid.result["grids"][0]["message"].dump());
        return;
    }
    w.destroy(room);
    const Entity floor = w.create("floor");
    w.add<MeshRenderer>(floor).mesh = "plane";
    const Entity volume = w.create("probes");
    auto& v = w.add<ProbeVolumeComponent>(volume);
    v.mode = ProbeVolumeMode::Realtime;
    v.fitScene = false;
    v.size = {2, 2, 2};
    v.minSpacing = 1.0f;
    v.probesPerFrame = 32;
    v.hysteresis = 0.0f;
    Json report;
    bool settled = false;
    for (int i = 0; i < 1000 && !settled; ++i) {
        e.step(1);
        auto r = c.call("render.light_probes", Json::object());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        report = r.result;
        settled = report.contains("captures") && report["captures"].value("settled", false);
    }
    CAPTURE(report.dump());
    REQUIRE(settled);
    CHECK(report["realtimeVolumes"].size() == 1);
    CHECK(report["captures"]["blocks"].get<int>() > 0);
    CHECK(report["captures"]["done"].get<int>() > 0);
    CHECK(report["captures"]["unsettled"] == 0);
    e.step(3);
    auto still = c.call("render.light_probes", Json::object());
    REQUIRE_MESSAGE(still.ok, still.error.dump());
    CHECK(still.result["captures"]["done"] == report["captures"]["done"]);
}

TEST_CASE("render.gi_grid: empty without a RealtimeGI, lists a grid with its probes and says no renderer") {
    TempProject p("gi-grid-command");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto none = c.call("render.gi_grid", Json::object());
    REQUIRE_MESSAGE(none.ok, none.error.dump());
    CHECK(none.result["grids"].empty());
    CHECK(none.result["atlas"].is_null());
    Entity gi = e.world().create("room");
    auto& g = e.world().add<RealtimeGI>(gi);
    g.size = Vec3{4, 0, 4};
    g.spacing = 2.0f;
    e.step(3);
    auto r = c.call("render.gi_grid", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result["grids"].size() == 1);
    const Json& listed = r.result["grids"][0];
    // A GPU that cannot blend into RGBA16F says "unsupported" and why; one that can lists the 3 x 1 x 3 probes.
    if (listed["state"] == "unsupported") {
        MESSAGE("render.gi_grid: this GPU cannot blend into RGBA16F, the grid is unsupported: ",
                listed["message"].dump());
        CHECK(listed["message"].is_string());
    } else {
        CHECK(listed["probes"] == 9);
        CHECK(listed["captured"].get<int>() >= 1);
        CHECK(r.result["atlas"]["height"] == 1156);
    }
    auto bad = c.call("render.gi_grid", Json{{"entity", "room"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("entity") != std::string::npos);

    TempProject q("gi-grid-command-none");
    Engine headless;
    EngineConfig cfg = headless_cfg(q);
    cfg.graphics = false;
    REQUIRE_MESSAGE(headless.init(cfg, nullptr, &err), err);
    auto nr = headless.commands().call("render.gi_grid", Json::object());
    REQUIRE_FALSE(nr.ok);
    CHECK(nr.error.dump().find("renderer") != std::string::npos);
}

TEST_CASE("render.gi2d_field: no fields without GlobalIllumination2D, one field with it and its four PNGs, and no "
          "renderer") {
    TempProject p("gi2d-field-command");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(2);
    auto none = c.call("render.gi2d_field", Json::object());
    REQUIRE_MESSAGE(none.ok, none.error.dump());
    CHECK(none.result["enabled"] == false);
    CHECK(none.result["fields"].empty());
    Entity gi = e.world().create("gi");
    auto& g = e.world().add<GlobalIllumination2D>(gi);
    g.range = 16.0f;
    e.step(2);
    auto r = c.call("render.gi2d_field", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["enabled"] == true);
    {
        // GLCORE, D3D11 and Metal always have RGBA16F render targets that blend and filter: there `supported: false` is a bug to see, not
        // a branch to take. Only GLES 3 and the dummy backend may lack them.
        const std::string backend = fa::Renderer::backend_name();
        if (backend == "glcore" || backend == "d3d11" || backend == "metal") {
            INFO("backend ", backend, ": ", r.result["message"].dump());
            CHECK(r.result["supported"] == true);
        }
    }
    if (r.result["supported"] == false) {
        MESSAGE("render.gi2d_field: this GPU has no RGBA16F render targets: ", r.result["message"].dump());
        CHECK(r.result["message"].get<std::string>().find("2dGlobalIllumination") != std::string::npos);
        CHECK(r.result["fields"].empty());
    } else {
        REQUIRE(r.result["fields"].size() == 1);
        const Json& f = r.result["fields"][0];
        CHECK(f["ready"] == true);
        CHECK(f["width"] ==
              192);  // (320 + 2 x 16) / 2 at the default resolutionScale 0.5, and 2 more, up to a multiple of 32
        CHECK(f["height"] == 128);
        CHECK(f["cascades"]["cascades"] == 4);                      // quality medium
        const std::string prefix = fs::path_to_utf8(p.dir / "gi");  // JSON text: UTF-8
        auto saved = c.call("render.gi2d_field", Json{{"save", prefix}});
        REQUIRE_MESSAGE(saved.ok, saved.error.dump());
        CHECK_FALSE(saved.result.contains("error"));
        REQUIRE(saved.result["files"].size() == 4);
        for (const char* name : {"emission", "occluders", "distance", "irradiance"}) {
            auto img = load_image(fs::path_to_utf8(p.dir / (std::string("gi-") + name + ".png")));
            REQUIRE_MESSAGE(img.ok(), name);
            const bool probes =
                std::string(name) == "irradiance";  // one pixel a probe: the field's size over the spacing of 2
            CHECK(img.value().width == (probes ? 96 : 192));
            CHECK(img.value().height == (probes ? 64 : 128));
        }
        // `save` is a prefix: a file name or a folder gives a teaching error (and writes nothing).
        for (const std::string& bad : {prefix + ".png", prefix + ".PNG", prefix + "/"}) {
            auto refused = c.call("render.gi2d_field", Json{{"save", bad}});
            REQUIRE_FALSE_MESSAGE(refused.ok, bad);
            const std::string text = refused.error.dump();
            CHECK(text.find("invalid_argument") != std::string::npos);
            CHECK(text.find("PREFIX") != std::string::npos);
            CHECK(text.find("-emission.png") != std::string::npos);
        }
        auto missing = c.call("render.gi2d_field", Json{{"save", prefix}, {"job", "camera:99"}});
        REQUIRE_MESSAGE(missing.ok, missing.error.dump());
        CHECK(missing.result["error"].get<std::string>().find("camera:99") != std::string::npos);
    }
    auto bad = c.call("render.gi2d_field", Json{{"save", 5}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("save") != std::string::npos);
    auto unknown = c.call("render.gi2d_field", Json{{"frames", 5}});
    REQUIRE_FALSE(unknown.ok);

    TempProject q("gi2d-field-command-none");
    Engine headless;
    EngineConfig cfg = headless_cfg(q);
    cfg.graphics = false;
    REQUIRE_MESSAGE(headless.init(cfg, nullptr, &err), err);
    auto nr = headless.commands().call("render.gi2d_field", Json::object());
    REQUIRE_FALSE(nr.ok);
    CHECK(nr.error.dump().find("renderer") != std::string::npos);
}

TEST_CASE("render.probes: empty without probes, lists a ReflectionProbe with its tile, and says no renderer") {
    TempProject p("probes-command");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto none = c.call("render.probes", Json::object());
    REQUIRE_MESSAGE(none.ok, none.error.dump());
    CHECK(none.result["probes"].empty());
    CHECK(none.result["atlas"].is_null());
    Entity probe = e.world().create("lobby");
    auto& rp = e.world().add<ReflectionProbe>(probe);
    rp.mode = ProbeMode::Realtime;
    rp.update = ProbeUpdate::EveryFrame;
    rp.resolution = 64;
    e.step(3);
    auto r = c.call("render.probes", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result["probes"].size() == 1);
    const Json& listed = r.result["probes"][0];
    CHECK(listed["mode"] == "realtime");
    CHECK(listed["resolution"] == 64);
    CHECK(r.result["atlas"]["size"] == 1024);
    // A GPU that can draw the probes' passes captured it and gave it a tile; one that cannot says "failed" and why.
    if (listed["state"] == "failed") {
        CHECK(listed["message"].is_string());
    } else {
        CHECK(listed["tile"]["resolution"] == 64);
        CHECK(listed["captures"].get<int>() >= 1);
    }
    auto bad = c.call("render.probes", Json{{"entity", "lobby"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("entity") != std::string::npos);
    // With a mesh: which probes it reflected in the last frame (the sky only here: the probe's box is far away from it).
    Entity ball = e.world().create("ball");
    e.world().get<Transform>(ball)->position = Vec3{100.0f, 0.0f, 0.0f};
    e.world().add<MeshRenderer>(ball).mesh = "sphere";
    e.step(2);
    auto mine = c.call("render.probes", Json{{"entity", "ball"}});
    REQUIRE_MESSAGE(mine.ok, mine.error.dump());
    REQUIRE(mine.result.contains("mesh"));
    CHECK(mine.result["mesh"]["probes"].empty());
    CHECK(mine.result["mesh"]["sky"].get<double>() == doctest::Approx(1.0));
    auto nobody = c.call("render.probes", Json{{"entity", "nobody_here"}});
    REQUIRE_FALSE(nobody.ok);
    CHECK(nobody.error.dump().find("nobody_here") != std::string::npos);

    TempProject q("probes-command-none");
    Engine headless;
    EngineConfig cfg = headless_cfg(q);
    cfg.graphics = false;
    REQUIRE_MESSAGE(headless.init(cfg, nullptr, &err), err);
    auto nr = headless.commands().call("render.probes", Json::object());
    REQUIRE_FALSE(nr.ok);
    CHECK(nr.error.dump().find("renderer") != std::string::npos);
}

TEST_CASE("render.probe_refresh: an on-demand probe captures again when asked, and the errors say what to do") {
    TempProject p("probe-refresh-command");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    Entity probe = e.world().create("lobby");
    const std::string id = e.world().id_of(probe);
    auto& rp = e.world().add<ReflectionProbe>(probe);
    rp.mode = ProbeMode::Realtime;
    rp.update = ProbeUpdate::OnDemand;
    rp.resolution = 64;
    Entity plain = e.world().create("plain");
    Entity baked = e.world().create("baked");
    e.world().add<ReflectionProbe>(baked).mode = ProbeMode::Baked;
    e.step(8);  // the face budget is 2 a frame: a capture takes three
    auto before = c.call("render.probes", Json::object());
    REQUIRE_MESSAGE(before.ok, before.error.dump());
    const Json* listed = nullptr;
    for (const Json& j : before.result["probes"])
        if (j["entity"] == id) listed = &j;
    REQUIRE(listed != nullptr);
    const bool drawn = (*listed)["state"] != "failed";  // a GPU that cannot draw the probes' passes says "failed"
    const int captures = (*listed)["captures"].get<int>();

    auto one = c.call("render.probe_refresh", Json{{"entity", id}});
    if (drawn) {
        REQUIRE_MESSAGE(one.ok, one.error.dump());
        REQUIRE(one.result["refreshed"].size() == 1);
        CHECK(one.result["refreshed"][0] == id);
        CHECK(one.result["skipped"].empty());
        e.step(8);
        auto after = c.call("render.probes", Json::object());
        REQUIRE_MESSAGE(after.ok, after.error.dump());
        for (const Json& j : after.result["probes"])
            if (j["entity"] == id) CHECK(j["captures"].get<int>() == captures + 1);
        auto all = c.call("render.probe_refresh", Json::object());  // every realtime probe: the baked one is not one
        REQUIRE_MESSAGE(all.ok, all.error.dump());
        CHECK(all.result["refreshed"].size() == 1);
    }

    // The errors name the argument and the fix.
    auto notProbe = c.call("render.probe_refresh", Json{{"entity", "plain"}});
    REQUIRE_FALSE(notProbe.ok);
    CHECK(notProbe.error.dump().find("ReflectionProbe") != std::string::npos);
    auto bakedProbe = c.call("render.probe_refresh", Json{{"entity", "baked"}});
    REQUIRE_FALSE(bakedProbe.ok);
    CHECK(bakedProbe.error.dump().find("probe.bake") != std::string::npos);
    auto missing = c.call("render.probe_refresh", Json{{"entity", "nowhere"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error.dump().find("nowhere") != std::string::npos);
    auto notString = c.call("render.probe_refresh", Json{{"entity", 7}});
    REQUIRE_FALSE(notString.ok);
    CHECK(notString.error.dump().find("entity") != std::string::npos);
    auto unknown = c.call("render.probe_refresh", Json{{"probe", "lobby"}});
    REQUIRE_FALSE(unknown.ok);
    CHECK(unknown.error.dump().find("probe") != std::string::npos);
    (void)plain;

    TempProject q("probe-refresh-command-none");
    Engine headless;
    EngineConfig cfg = headless_cfg(q);
    cfg.graphics = false;
    REQUIRE_MESSAGE(headless.init(cfg, nullptr, &err), err);
    auto nr = headless.commands().call("render.probe_refresh", Json::object());
    REQUIRE_FALSE(nr.ok);
    CHECK(nr.error.dump().find("renderer") != std::string::npos);
}

TEST_CASE("render.debug_view: the schema's enum turns a wrong view into an error with a did-you-mean hint") {
    TempProject p("debug-view-enum");
    Engine e;
    std::string err;
    EngineConfig cfg = headless_cfg(p);
    cfg.graphics = false;  // the schema check comes before the "no renderer" answer
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    const CommandInfo* info = e.commands().info("render.debug_view");
    REQUIRE(info != nullptr);
    CHECK(info->inputSchema.dump().find(
              "\"enum\":[\"none\",\"depth\",\"normals\",\"ao\",\"cascades\",\"shadowPages\",\"occlusion\","
              "\"motionVectors\",\"albedo\",\"material\",\"overdraw\",\"cost\","
              "\"uvDensity\",\"probeVolumes\",\"virtualPages\",\"softwareFields\",\"softwareClipmap\","
              "\"softwareCache\",\"clusters\",\"clusterLevels\",\"clusterTiles\",\"clusterStreaming\"]") !=
          std::string::npos);
    auto r = e.commands().call("render.debug_view", Json::parse(R"({"view":"normal"})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_arguments");  // the schema's own error, not a check of the handler
    const std::string text = r.error.dump();
    INFO(text);
    CHECK(text.find("/view") != std::string::npos);
    CHECK(text.find("Did you mean 'normals'?") != std::string::npos);
    r = e.commands().call("render.debug_view", Json::parse(R"({"view":"depth"})"));
    REQUIRE_FALSE(r.ok);  // a valid view passes the schema and reaches the missing renderer
    CHECK(r.error["code"] == "unavailable");
}

TEST_CASE(
    "render.occlusion: without graphics it is unavailable, and a wrong argument is an error that says what to pass") {
    TempProject p("occlusion-command");
    Engine e;
    std::string err;
    EngineConfig cfg = headless_cfg(p);
    cfg.graphics = false;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    auto r = e.commands().call("render.occlusion", Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "unavailable");
    CHECK(r.error.dump().find("graphics") != std::string::npos);
    // A path that is not a .png: invalid_argument, with the hint that shows one.
    r = e.commands().call("render.occlusion", Json::parse(R"({"save":".factoria/tmp/occlusion.txt"})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_argument");
    const std::string text = r.error.dump();
    INFO(text);
    CHECK(text.find(".png") != std::string::npos);
    CHECK(text.find("Pass a path that ends in .png") != std::string::npos);
    // `save` of another type, and an argument the command does not have: an error that names it, nothing written.
    r = e.commands().call("render.occlusion", Json::parse(R"({"save":5})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("save") != std::string::npos);
    CHECK(r.error["code"] != "unavailable");
    r = e.commands().call("render.occlusion", Json::parse(R"({"saev":"a.png"})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] != "unavailable");
    CHECK(r.error.dump().find("saev") != std::string::npos);
}

TEST_CASE("render.pick: lists what draws a pixel, topmost first") {
    const char* scene = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "cam", "components": { "Camera": { "clearColor": "#202020" } } },
        { "id": "back", "name": "Back", "components": { "Shape2D": { "size": [100, 100], "color": "#808080", "layer": 0 } } },
        { "id": "mid", "name": "Mid", "components": { "Sprite": { "size": [32, 32], "layer": 3 } } },
        { "id": "front", "name": "Front", "components": { "Shape2D": { "size": [40, 40], "color": "#ffffff", "layer": 5 } } },
        { "id": "ghost", "components": { "Shape2D": { "size": [100, 100], "color": [1, 1, 1, 0], "layer": 9 } } },
        { "id": "off", "active": false, "components": { "Shape2D": { "size": [100, 100], "color": "#ff0000", "layer": 8 } } },
        { "id": "hud", "name": "Hud", "components": { "Transform": { "position": [120, 50, 0] },
            "Shape2D": { "space": "screen", "anchor": [0, 0], "pivot": [0, 1], "size": [60, 30], "color": "#ff0000", "layer": 0 } } }
      ]
    })";
    TempProject p("pick", scene);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(1);
    auto ids = [](const Json& r) {
        std::vector<std::string> v;
        for (const Json& h : r["hits"]) v.push_back(h["entity"].get<std::string>());
        return v;
    };
    // The centre: front (layer 5), mid (3), back (0); the invisible and the inactive ones are not listed.
    auto r = c.call("render.pick", Json::parse(R"({"position":[160,90]})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(ids(r.result) == std::vector<std::string>{"front", "mid", "back"});
    CHECK(r.result["hits"][0]["component"] == "Shape2D");
    CHECK(r.result["hits"][0]["layer"] == 5);
    CHECK(r.result["hits"][0]["space"] == "world");
    CHECK(r.result["hits"][0]["name"] == "Front");
    CHECK(r.result["hits"][1]["component"] == "Sprite");
    CHECK(r.result["world"][0].get<double>() == doctest::Approx(0.0).epsilon(0.01));
    CHECK(r.result["widget"].is_null());
    // Between the front square and the edge of the back one: back only.
    CHECK(ids(c.call("render.pick", Json::parse(R"({"position":[205,90]})")).result) ==
          std::vector<std::string>{"back"});
    // The screen-space HUD box is above the world visuals under it, at any layer.
    auto hud = c.call("render.pick", Json::parse(R"({"position":[150,60]})"));
    REQUIRE(hud.ok);
    CHECK(ids(hud.result) == std::vector<std::string>{"hud", "back"});
    CHECK(hud.result["hits"][0]["space"] == "screen");
    // Nothing there; `max` cuts the list.
    auto none = c.call("render.pick", Json::parse(R"({"position":[5,5]})"));
    REQUIRE(none.ok);
    CHECK(none.result["hits"].empty());
    CHECK(none.result["hitCount"] == 0);
    auto cut = c.call("render.pick", Json::parse(R"({"position":[160,90],"max":2})"));
    CHECK(cut.result["hits"].size() == 2);
    CHECK(cut.result["truncated"] == true);
    CHECK_FALSE(c.call("render.pick", Json::object()).ok);
    CHECK_FALSE(c.call("render.pick", Json::parse(R"({"position":[1,2],"maks":3})")).ok);
}

TEST_CASE("game.screenshot: .exr holds the scene's linear light past white, without the interface") {
    const char* scene = R"({
  "format": "factoria.scene/1",
  "settings": { "colorSpace": "linear", "skyColor": "#000000", "horizonColor": "#000000" },
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Transform": { "position": [0, 0, 4] },
                                                    "Camera": { "projection": "perspective", "clearColor": "#000000" } } },
    { "id": "lamp", "components": { "Transform": { "scale": [1.5, 1.5, 1.5] },
                                    "MeshRenderer": { "mesh": "cube", "color": "#000000", "emissive": "#ffffff",
                                                      "emissiveStrength": 4, "unlit": true } } },
    { "id": "bar", "components": { "Panel": { "size": [60, 30], "anchor": [0, 0], "pivot": [0.5, 0.5],
                                              "color": "#00ff00" } } }
  ]
})";
    TempProject p("exr", scene);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    e.step(1);
    const std::string png = (p.dir / "a.png").generic_string();
    auto shown = c.call("game.screenshot", Json{{"path", png}});
    if (!shown.ok) {
        MESSAGE("no graphics on this machine: not run");
        return;
    }
    const std::string file = (p.dir / "a.exr").generic_string();
    auto r = c.call("game.screenshot", Json{{"path", file}});
    if (!r.ok && r.error.dump().find("render target") != std::string::npos) {
        MESSAGE("this GPU has no float render targets: not run");
        return;
    }
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["format"] == "exr");
    CHECK(r.result["peak"].get<double>() == doctest::Approx(4.0).epsilon(0.05));
    CHECK(r.result["holds"].get<std::string>().find("tone mapping") != std::string::npos);
    auto picture = load_image(png);
    REQUIRE(picture.ok());
    CHECK(rgb(*picture, 4, 4)[1] > 200);  // the panel is in the picture as shown
    auto light = load_exr(file);
    REQUIRE_MESSAGE(light.ok(), light.error().message);
    CHECK(light->width == picture->width);
    CHECK(light->height == picture->height);
    const float* centre = light->at(light->width / 2, light->height / 2);
    CHECK(centre[0] == doctest::Approx(4.0f).epsilon(0.05));
    const float* corner = light->at(4, 4);
    CHECK(corner[1] < 0.01f);  // and not in the light of the scene
    // The interface is back in the next picture.
    REQUIRE(c.call("game.screenshot", Json{{"path", png}}).ok);
    picture = load_image(png);
    REQUIRE(picture.ok());
    CHECK(rgb(*picture, 4, 4)[1] > 200);

    // A region, zoomed: the middle of the lamp.
    auto part =
        c.call("game.screenshot", Json{{"path", file}, {"region", Json::array({150, 80, 20, 20})}, {"zoom", 2}});
    REQUIRE_MESSAGE(part.ok, part.error.dump());
    CHECK(part.result["width"] == 40);
    CHECK(part.result["height"] == 40);
    light = load_exr(file);
    REQUIRE(light.ok());
    CHECK(light->at(20, 20)[0] == doctest::Approx(4.0f).epsilon(0.05));

    // What cannot be done is refused, and writes nothing.
    const std::string other = (p.dir / "b.exr").generic_string();
    auto refused = [&](Json args, const char* needle) {
        auto bad = c.call("game.screenshot", args);
        CHECK_FALSE(bad.ok);
        CHECK_MESSAGE(bad.error.dump().find(needle) != std::string::npos, bad.error.dump());
        CHECK_FALSE(stdfs::exists(p.dir / "b.exr"));
    };
    refused(Json{{"format", "exr"}}, "path");
    refused(Json{{"format", "png"}, {"path", other}}, "/format");
    refused(Json{{"format", "exr"}, {"path", (p.dir / "b.png").generic_string()}}, ".exr");
    refused(Json{{"format", "xr"}, {"path", other}}, "exr");
    refused(Json{{"path", other}, {"frames", 3}}, "filmstrip");
    refused(Json{{"path", other}, {"simulate", "greyscale"}}, "simulation");

    // A gamma scene has no linear light to give.
    e.world().settings().colorSpace = ColorSpace::Gamma;
    e.step(1);
    refused(Json{{"path", other}}, "linear");
}
