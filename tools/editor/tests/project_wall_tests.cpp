// The "My games" wall model (project_wall.h): the entries, the cover picture and its fallbacks, on a temp dir.
#include <cstdint>
#include <filesystem>
#include <fstream>

#include "doctest.h"
#include "fa/core/image.h"
#include "project_wall.h"
#include "recent_projects.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

struct WallTemp {
    stdfs::path dir;
    WallTemp() {
        static int n = 0;
        dir = stdfs::temp_directory_path() /
              ("fa_wall_test_" + std::to_string(n++) + "_" + std::to_string(reinterpret_cast<std::uintptr_t>(this)));
        stdfs::remove_all(dir);
        stdfs::create_directories(dir);
    }
    ~WallTemp() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::string project(const std::string& folder, const std::string& json = "{}") const {
        stdfs::create_directories(dir / folder);
        std::ofstream(dir / folder / "factoria.json", std::ios::binary) << json;
        return (dir / folder).string();
    }
    void write(const std::string& rel, const std::string& bytes) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << bytes;
    }
};

Image gradient(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4];
            p[0] = std::uint8_t(x * 255 / std::max(1, w - 1));
            p[1] = std::uint8_t(y * 255 / std::max(1, h - 1));
            p[2] = 90;
            p[3] = 255;
        }
    return img;
}

}  // namespace

TEST_CASE("build_wall lists the projects by when they were opened, by name, without missing folders") {
    WallTemp t;
    const std::string a = t.project("alpha", R"({"name":"Alpha Quest"})");
    const std::string b = t.project("beta");                  // no name: the folder's
    const std::string c = t.project("gamma", R"({"name":)");  // damaged: the folder's
    const std::string gone = (t.dir / "gone").string();
    std::map<std::string, std::int64_t> times;
    times[normalize_project_path(a)] = 1000;
    times[normalize_project_path(b)] = 3000;
    times[normalize_project_path(c)] = 2000;
    const auto wall = build_wall({a, gone, b, a}, {c, b}, times, 10);
    REQUIRE(wall.size() == 3);  // the missing folder and the repeats are dropped
    CHECK(wall[0].dir == normalize_project_path(b));
    CHECK(wall[0].name == "beta");
    CHECK(wall[0].recent);
    CHECK(wall[1].dir == normalize_project_path(c));
    CHECK(wall[1].name == "gamma");
    CHECK_FALSE(wall[1].recent);
    CHECK(wall[2].name == "Alpha Quest");
    CHECK(wall[2].lastOpened == 1000);
    CHECK(build_wall({a, b, c}, {}, times, 2).size() == 2);  // the cap
    // The same lists give the same order (a tie keeps the order of the lists).
    const auto x = build_wall({a, b, c}, {}, {}, 10);
    const auto y = build_wall({a, b, c}, {}, {}, 10);
    REQUIRE(x.size() == y.size());
    for (std::size_t i = 0; i < x.size(); ++i) CHECK(x[i].dir == y[i].dir);
}

TEST_CASE("build_wall survives a huge or hostile factoria.json") {
    WallTemp t;
    const std::string big = t.project("big", std::string(5u << 20, ' ') + R"({"name":"Late"})");
    const std::string longName = t.project("long", R"({"name":")" + std::string(5000, 'x') + R"("})");
    const std::string wrongType = t.project("typed", R"({"name":42})");
    const auto wall = build_wall({big, longName, wrongType}, {}, {}, 10);
    REQUIRE(wall.size() == 3);
    for (const WallEntry& e : wall) {
        CHECK_FALSE(e.name.empty());
        CHECK(e.name.size() <= 200);
    }
}

TEST_CASE("find_cover prefers the cover, then the icon, then a session picture, then a generated tile") {
    WallTemp t;
    const std::string dir = t.project("game", R"({"name":"G","icon":"art/icon.png"})");
    CHECK(find_cover(dir).kind == CoverKind::Generated);
    // a session whose end screenshot exists
    t.write(".factoria/sessions/s1/session.json", R"({"endScreenshot":"end.png"})");
    t.write("game/.factoria/sessions/s1/session.json", R"({"endScreenshot":"end.png"})");
    t.write("game/.factoria/sessions/s1/end.png", "x");
    CHECK(find_cover(dir).kind == CoverKind::Session);
    t.write("game/art/icon.png", "x");
    CHECK(find_cover(dir).kind == CoverKind::Icon);
    t.write("game/.factoria/cover.png", "x");
    const CoverPick pick = find_cover(dir);
    CHECK(pick.kind == CoverKind::Cover);
    CHECK(pick.path.find("cover.png") != std::string::npos);
    // a caller whose cover was damaged asks again for the kinds after it
    CHECK(find_cover(dir, CoverKind::Icon).kind == CoverKind::Icon);
    CHECK(find_cover(dir, CoverKind::Session).kind == CoverKind::Session);
    CHECK(find_cover(dir, CoverKind::Generated).kind == CoverKind::Generated);
}

TEST_CASE("find_cover does not follow an icon out of the project or a session screenshot with a path") {
    WallTemp t;
    t.write("outside.png", "x");
    const std::string dir = t.project("game", R"({"icon":"../outside.png"})");
    CHECK(find_cover(dir).kind == CoverKind::Generated);
    t.write("game/.factoria/sessions/s1/session.json", R"({"endScreenshot":"../../../../outside.png"})");
    CHECK(find_cover(dir).kind == CoverKind::Generated);
    t.write("game/.factoria/sessions/s2/session.json", R"({"endScreenshot":7})");
    CHECK(find_cover(dir).kind == CoverKind::Generated);
}

TEST_CASE("write_cover writes a 320 x 180 PNG, refuses a flat frame and keeps the old cover") {
    WallTemp t;
    const std::string dir = t.project("game");
    std::string err;
    CHECK(write_cover(dir, gradient(640, 360), &err) == CoverWrite::Written);
    const Image back = load_cover_picture(find_cover(dir).path);
    CHECK(back.width == kCoverWidth);
    CHECK(back.height == kCoverHeight);
    // a tall frame is filled too (the long side loses its edges)
    CHECK(write_cover(dir, gradient(90, 400), &err) == CoverWrite::Written);
    CHECK(load_cover_picture(find_cover(dir).path).height == kCoverHeight);
    // a black frame is no cover and the file stays
    Image flat;
    flat.width = 64;
    flat.height = 64;
    flat.rgba.assign(64 * 64 * 4, 0);
    const auto before = stdfs::file_size(t.dir / "game" / ".factoria" / "cover.png");
    CHECK(write_cover(dir, flat, &err) == CoverWrite::Blank);
    CHECK(write_cover(dir, Image{}, &err) == CoverWrite::Blank);
    CHECK(stdfs::file_size(t.dir / "game" / ".factoria" / "cover.png") == before);
    CHECK(write_cover("", gradient(64, 36), &err) == CoverWrite::Failed);
    CHECK_FALSE(err.empty());
    // A folder with no factoria.json (a deleted project) gets no cover and is not made again.
    const stdfs::path gone = t.dir / "deleted";
    err.clear();
    CHECK(write_cover(gone.string(), gradient(64, 36), &err) == CoverWrite::Failed);
    CHECK(err.find("factoria.json") != std::string::npos);
    CHECK_FALSE(stdfs::exists(gone));
    CHECK(image_is_flat(flat));
    CHECK_FALSE(image_is_flat(gradient(8, 8)));
}

TEST_CASE("load_cover_picture gives an empty image for a damaged, empty or missing file") {
    WallTemp t;
    t.write("junk.png", "not a png at all");
    t.write("empty.png", "");
    CHECK(load_cover_picture((t.dir / "junk.png").string()).empty());
    CHECK(load_cover_picture((t.dir / "empty.png").string()).empty());
    CHECK(load_cover_picture((t.dir / "missing.png").string()).empty());
    CHECK(load_cover_picture((t.dir).string()).empty());  // a folder
    CHECK(load_cover_picture("").empty());
    // a PNG cut in half
    const auto png = encode_png(gradient(100, 100));
    t.write("cut.png", std::string(png.begin(), png.begin() + std::ptrdiff_t(png.size() / 2)));
    CHECK(load_cover_picture((t.dir / "cut.png").string()).empty());
}

TEST_CASE("generated_tile gives stable initials and colour from the name") {
    CHECK(generated_tile("Alpha Quest").initials == "AQ");
    CHECK(generated_tile("space-shooter").initials == "SS");
    CHECK(generated_tile("solo").initials == "S");
    CHECK(generated_tile("  ").initials == "?");
    CHECK(generated_tile("").initials == "?");
    const GeneratedTile a = generated_tile("Alpha Quest"), b = generated_tile("Alpha Quest"),
                        c = generated_tile("Other");
    CHECK(a.r == b.r);
    CHECK(a.g == b.g);
    CHECK(a.b == b.b);
    CHECK((a.r != c.r || a.g != c.g || a.b != c.b));
    CHECK(generated_tile("\xC3\x89mile Zola").initials.size() >= 2);        // a multi-byte first letter is kept whole
    CHECK(generated_tile(std::string(1000, '\xFF')).initials.size() <= 4);  // hostile bytes
}

TEST_CASE("wall_age_text") {
    CHECK(wall_age_text(1000, 0).empty());
    CHECK(wall_age_text(1000, 5000).empty());  // the clock was set back
    CHECK(wall_age_text(1000, 1030) == "just now");
    CHECK(wall_age_text(10000, 10000 - 300) == "5 minutes ago");
    CHECK(wall_age_text(100000, 100000 - 3600) == "1 hour ago");
    CHECK(wall_age_text(1000000, 1000000 - 86400) == "yesterday");
    CHECK(wall_age_text(10000000, 10000000 - 12 * 86400) == "12 days ago");
    CHECK(wall_age_text(100000000, 100000000 - 90 * 86400) == "3 months ago");
    CHECK(wall_age_text(1000000000, 1000000000 - 800 * 86400) == "2 years ago");
}
