// The editor's own camera with no window and no engine (editor_camera_model.h).
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <limits>
#include <map>
#include <regex>
#include <string>

#include "editor_camera_model.h"
#include "fa/core/fs.h"
#include "fa_test_paths.h"
#include "sidecar_name.h"

using namespace fa;
using namespace fa::editor;

namespace {

// The point of the pivot's plane under a place of the picture (-1..1, +y up).
DVec3 under(const EditorCamera& c, float nx, float ny, float aspect) {
    const double half =
        c.orthographic ? c.halfHeight : c.distance * std::tan(double(c.fov) * 3.14159265358979323846 / 360.0);
    const Vec3 r = c.right(), u = c.up();
    const double x = double(nx) * half * double(aspect), y = double(ny) * half;
    return {c.pivot.x + double(r.x) * x + double(u.x) * y, c.pivot.y + double(r.y) * x + double(u.y) * y,
            c.pivot.z + double(r.z) * x + double(u.z) * y};
}

bool close(const DVec3& a, const DVec3& b, double eps) {
    return std::fabs(a.x - b.x) < eps && std::fabs(a.y - b.y) < eps && std::fabs(a.z - b.z) < eps;
}

bool finite(const EditorCamera& c) {
    const DVec3 e = c.eye();
    return std::isfinite(e.x) && std::isfinite(e.y) && std::isfinite(e.z) && std::isfinite(c.distance) &&
           std::isfinite(c.halfHeight) && std::isfinite(c.yaw) && std::isfinite(c.pitch) && std::isfinite(c.speed);
}

}  // namespace

TEST_CASE("editor camera: zoom keeps the point under the pointer and never crosses the pivot") {
    for (bool orthographic : {true, false}) {
        EditorCamera c;
        c.orthographic = orthographic;
        c.pivot = {3, -2, 0};
        const DVec3 before = under(c, 0.5f, -0.25f, 2.0f);
        const double size = orthographic ? c.halfHeight : c.distance;
        c.zoom_at(3, 0.5f, -0.25f, 2.0f);
        CHECK((orthographic ? c.halfHeight : c.distance) < size);
        CHECK(close(under(c, 0.5f, -0.25f, 2.0f), before, 1e-6));
        for (int i = 0; i < 200; ++i) c.zoom_at(10, 0, 0, 2.0f);
        CHECK((orthographic ? c.halfHeight : c.distance) > 0.0);
        for (int i = 0; i < 200; ++i) c.zoom_at(-10, 0, 0, 2.0f);
        CHECK(finite(c));
    }
}

TEST_CASE("editor camera: a pan moves the picture with the pointer") {
    EditorCamera c;  // a 2D view: 720 world units high
    c.pan(10, 0, 360.0f);
    CHECK(c.pivot.x == doctest::Approx(-20.0));  // two units per pixel, and the view goes the other way
    c.pan(0, 10, 360.0f);
    CHECK(c.pivot.y == doctest::Approx(20.0));
    const DVec3 was = c.pivot;
    c.pan(10, 10, 0.0f);  // a viewport with no height
    CHECK(close(c.pivot, was, 1e-12));
}

TEST_CASE("editor camera: an orbit turns about its centre and never flips over") {
    EditorCamera c = EditorCamera::from_perspective({0, 0, 10}, {0, 0, -1}, 60, 10);
    CHECK(close(c.pivot, {0, 0, 0}, 1e-5));
    const DVec3 center{1, 2, 0};
    auto seen = [&](const EditorCamera& cam) {
        const DVec3 d = center - cam.eye();
        const Vec3 r = cam.right(), u = cam.up(), f = cam.forward();
        return DVec3{d.x * r.x + d.y * r.y + d.z * r.z, d.x * u.x + d.y * u.y + d.z * u.z,
                     d.x * f.x + d.y * f.y + d.z * f.z};
    };
    const DVec3 before = seen(c);
    c.orbit(120, -60, center);
    CHECK(c.yaw != 0.0f);
    CHECK(close(seen(c), before, 1e-4));  // the centre keeps its place in the picture
    for (int i = 0; i < 100; ++i) c.orbit(0, -100, center);
    CHECK(c.pitch == 90.0f);
    CHECK(c.up().y >= -1e-6f);
    for (int i = 0; i < 100; ++i) c.orbit(0, 100, center);
    CHECK(c.pitch == -90.0f);
    CHECK(finite(c));
}

TEST_CASE("editor camera: looking round keeps the eye; flying does not depend on the frame rate") {
    EditorCamera c = EditorCamera::from_perspective({1, 2, 3}, {0, 0, -1}, 60, 10);
    const DVec3 eye = c.eye();
    c.look(200, 40);
    CHECK(close(c.eye(), eye, 1e-4));

    EditorCamera a = c, b = c;
    for (int i = 0; i < 30; ++i) a.fly(1, 0.5f, 0, 1.0f / 30.0f, false);
    for (int i = 0; i < 120; ++i) b.fly(1, 0.5f, 0, 1.0f / 120.0f, false);
    CHECK(close(a.pivot, b.pivot, 1e-3));
    EditorCamera slow = c, quick = c;
    slow.fly(1, 0, 0, 0.1f, false);
    quick.fly(1, 0, 0, 0.1f, true);
    auto moved = [&](const EditorCamera& cam) {
        const DVec3 d = cam.eye() - c.eye();
        return std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z);
    };
    CHECK(moved(quick) == doctest::Approx(4.0 * moved(slow)));
    c.change_speed(1000);
    CHECK(c.speed <= EditorCamera::kMaxSpeed);
    c.change_speed(-1000);
    CHECK(c.speed >= EditorCamera::kMinSpeed);
}

TEST_CASE("editor camera: framing a box puts all of it in the picture, whatever the box") {
    EditorCamera c;
    c.frame({-10, -5, 0}, {30, 5, 0}, 2.0f, 1.0);  // 40 x 10 in a 2:1 view
    CHECK(c.pivot.x == doctest::Approx(10.0));
    CHECK(c.halfHeight * 2.0 >= 20.0);
    CHECK(c.halfHeight < 40.0);

    c.set_preset(CameraPreset::Perspective);
    c.frame({-1, -1, -1}, {1, 1, 1}, 0.5f, 0.1);
    CHECK(c.distance > 1.7);
    CHECK(finite(c));

    c.frame({5, 5, 5}, {5, 5, 5}, 1.0f, 2.0);  // no size at all
    CHECK(c.distance >= 2.0);
    c.frame({-1e15, -1e15, -1e15}, {1e15, 1e15, 1e15}, 1.0f, 1.0);
    CHECK(finite(c));
    c.frame({0, 0, 0}, {1, 1, 1}, 0.0f, 1.0);  // a viewport with no width
    CHECK(finite(c));
    const double nan = std::numeric_limits<double>::quiet_NaN();
    const EditorCamera was = c;
    c.frame({nan, 0, 0}, {1, 1, 1}, 1.0f, 1.0);
    c.zoom_at(std::numeric_limits<float>::quiet_NaN(), 0, 0, 1);
    c.pan(std::numeric_limits<float>::infinity(), 0, 100);
    CHECK(close(c.pivot, was.pivot, 1e-12));
}

TEST_CASE("editor camera: presets") {
    EditorCamera c = EditorCamera::from_perspective({0, 5, 10}, {0, -0.4f, -1}, 60, 12);
    CHECK(c.preset() == CameraPreset::Perspective);
    for (CameraPreset p : {CameraPreset::Front, CameraPreset::Side, CameraPreset::Top}) {
        c.set_preset(p);
        CHECK(c.orthographic);
        CHECK(c.preset() == p);
    }
    CHECK(c.forward().y == doctest::Approx(-1.0f));
    CHECK(c.view().orthographic);
    c.set_preset(CameraPreset::Perspective);
    CHECK_FALSE(c.orthographic);
    CHECK_FALSE(c.view().orthographic);
}

TEST_CASE("editor camera: JSON round trip; a broken file is refused with the place") {
    EditorCamera c = EditorCamera::from_perspective({1.5, 2.25, -3}, {1, -0.5f, -1}, 45, 8);
    c.speed = 12.5f;
    EditorCamera back;
    std::string error;
    REQUIRE(EditorCamera::from_json(c.to_json(), back, &error));
    CHECK(close(back.pivot, c.pivot, 1e-3));
    CHECK(back.yaw == doctest::Approx(c.yaw).epsilon(0.001));
    CHECK(back.pitch == doctest::Approx(c.pitch).epsilon(0.001));
    CHECK(back.fov == 45.0f);
    CHECK(back.speed == 12.5f);
    CHECK_FALSE(back.orthographic);
    CHECK(back.to_json() == c.to_json());

    EditorCamera untouched;
    CHECK_FALSE(EditorCamera::from_json(Json::parse("[1]"), untouched, &error));
    Json broken = c.to_json();
    broken["pivot"][1] = "up";
    CHECK_FALSE(EditorCamera::from_json(broken, untouched, &error));
    CHECK(error.find("/pivot/1") != std::string::npos);
    broken = c.to_json();
    broken.erase("pitch");
    CHECK_FALSE(EditorCamera::from_json(broken, untouched, &error));
    CHECK(error.find("/pitch") != std::string::npos);
    CHECK(untouched.halfHeight == 360.0);  // left as it was
    broken = c.to_json();
    broken["distance"] = 1e300;  // clamped, not trusted
    REQUIRE(EditorCamera::from_json(broken, untouched, &error));
    CHECK(untouched.distance == EditorCamera::kMaxDistance);
}

TEST_CASE("editor camera: one file per scene, also for scenes with the same name in different folders") {
    CHECK(camera_file_name("").empty());
    CHECK(camera_file_name("scenes/main.scene.json") == ".factoria/editor-view/scenes__main.scene.json.json");
    CHECK(camera_file_name("scenes/a/main.scene.json") != camera_file_name("scenes/b/main.scene.json"));
    CHECK(camera_file_name("a_/b.json") != camera_file_name("a/_b.json"));
    CHECK(sidecar_name("con.scene.json").compare(0, 2, "_r") == 0);
}

TEST_CASE("editor camera: the editor asks the renderer about the picture it shows") {
    // Renderer::world_to_screen, screen_ray and the like answer for the GAME's camera, also while the viewport looks through
    // its own: an overlay or a tool that used one would be wrong in the free view. Each use that is meant is listed here with
    // why; the autotest's sections drive the game's camera and are left out.
    const std::map<std::string, std::pair<int, std::string>> meant = {
        {"editor_camera_ui.cpp", {2, "what the game's camera shows, to start the free camera from it"}},
        {"viewport.cpp", {1, "CameraGeometry::screen_ray of view_geometry(), the view's own: where its pixels land"}},
    };
    const std::regex logic(R"((\.|->)(world_to_screen|screen_to_world|screen_ray|in_front_of_camera|camera_at)\()");
    std::map<std::string, int> found;
    int files = 0;
    const std::filesystem::path sources = fs::path_from_utf8(FA_REPO_ROOT) / "tools/editor/src";
    for (const auto& entry : std::filesystem::directory_iterator(sources)) {
        const std::string name = entry.path().filename().generic_string();
        if (entry.path().extension() != ".cpp" || name.rfind("autotest", 0) == 0) continue;
        std::ifstream in(entry.path(), std::ios::binary);
        const std::string text{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
        ++files;
        const auto uses = std::distance(std::sregex_iterator(text.begin(), text.end(), logic), std::sregex_iterator());
        if (uses > 0) found[name] = int(uses);
    }
    REQUIRE(files > 20);
    for (const auto& [name, uses] : found) {
        CAPTURE(name);
        const auto it = meant.find(name);
        REQUIRE_MESSAGE(it != meant.end(), name << " asks the renderer about the game's camera: use the view_* query");
        CHECK(uses == it->second.first);
    }
    CHECK(found.size() == meant.size());
}
