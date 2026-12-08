// The Art check window's logic (art_check_model.h): which rules show a button and what it calls, against the real assets.check_art.
#include <filesystem>
#include <fstream>

#include "art_check_model.h"
#include "doctest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/tooling/asset_import.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    CommandRegistry registry;
    std::vector<std::pair<std::string, Json>> calls;  // what the model called, in order
    Project() {
        dir = fs::make_temp_dir("fa_art_check").value();
        register_asset_commands(registry, dir.string());
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    ArtCheckCall caller() {
        return [this](const std::string& name, const Json& args) {
            calls.push_back({name, args});
            return registry.call(name, args);
        };
    }
    void write(const std::string& rel, const Image& img) {
        stdfs::create_directories((dir / rel).parent_path());
        const auto bytes = encode_png(img);
        std::ofstream f(dir / rel, std::ios::binary);
        f.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(bytes.size()));
    }
};

void put(Image& img, int x, int y, int r, int g, int b, int a) {
    std::uint8_t* q = &img.rgba[(std::size_t(y) * img.width + x) * 4];
    q[0] = std::uint8_t(r), q[1] = std::uint8_t(g), q[2] = std::uint8_t(b), q[3] = std::uint8_t(a);
}

// A red square with a light half-transparent ring: assets.check_art's fringe.partial rule fails on it and offers image.clean_edges.
Image haloed_square() {
    Image img;
    img.width = img.height = 40;
    img.rgba.assign(40 * 40 * 4, 0);
    for (int y = 10; y < 30; ++y)
        for (int x = 10; x < 30; ++x) put(img, x, y, 200, 30, 30, 255);
    for (int i = 9; i <= 30; ++i) {
        put(img, i, 9, 255, 215, 215, 110);
        put(img, i, 30, 255, 215, 215, 110);
        put(img, 9, i, 255, 215, 215, 110);
        put(img, 30, i, 255, 215, 215, 110);
    }
    return img;
}

const ArtCheckRow* find_rule(const ArtCheckUi& s, const std::string& rule) {
    for (const ArtCheckRow& r : s.rows)
        if (r.rule == rule) return &r;
    return nullptr;
}

}  // namespace

TEST_CASE("art_check_rows: failed rules first, a button only for a rule that has a complete fix") {
    const Json result = Json::parse(R"({"assets":[{"path":"a.png","rules":[
        {"rule":"fine","verdict":"ok","message":"all good"},
        {"rule":"warned","verdict":"warn","message":"close","hint":"change x"},
        {"rule":"broken","verdict":"fail","message":"bad","hint":"run y",
         "fix":{"command":"image.clean_edges","args":{"png":"a.png"},"label":"Remove the fringe"}},
        {"rule":"nolabel","verdict":"fail","message":"bad","fix":{"command":"image.clean_edges","args":{"png":"a.png"}}},
        {"rule":"badargs","verdict":"fail","message":"bad","fix":{"command":"image.clean_edges","args":[1]}},
        {"rule":"nocommand","verdict":"warn","message":"bad","fix":{"args":{},"label":"x"}}]}]})");
    const std::vector<ArtCheckRow> rows = art_check_rows(result);
    REQUIRE(rows.size() == 6);
    CHECK(rows[0].rule == "broken");  // the failures first, in the engine's order
    CHECK(rows[1].rule == "nolabel");
    CHECK(rows[2].rule == "badargs");
    CHECK(rows[3].rule == "warned");
    CHECK(rows[4].rule == "nocommand");
    CHECK(rows[5].rule == "fine");
    CHECK(rows[0].hasFix);
    CHECK(rows[0].fixLabel == "Remove the fringe");
    CHECK(rows[0].fixArgs == Json({{"png", "a.png"}}));
    CHECK(rows[1].hasFix);
    CHECK(rows[1].fixLabel == "image.clean_edges");  // the command names the button when the rule gave no label
    CHECK_FALSE(rows[2].hasFix);
    CHECK_FALSE(rows[3].hasFix);
    CHECK(rows[3].hint == "change x");
    CHECK_FALSE(rows[4].hasFix);
    CHECK_FALSE(rows[5].hasFix);
    // anything that is not a result gives no rows
    CHECK(art_check_rows(Json()).empty());
    CHECK(art_check_rows(Json::parse(R"({"assets":[]})")).empty());
    CHECK(art_check_rows(Json::parse(R"({"assets":[{"rules":3}]})")).empty());
}

TEST_CASE("art check: a fix runs its own command and the check is about the picture it wrote") {
    Project p;
    p.write("assets/halo.png", haloed_square());
    ArtCheckUi s;
    s.path = "assets/halo.png";
    REQUIRE(art_check_run(s, p.caller()));
    REQUIRE(p.calls.size() == 1);
    CHECK(p.calls[0].first == "assets.check_art");
    CHECK(p.calls[0].second == Json({{"path", "assets/halo.png"}}));
    CHECK(s.ran);
    CHECK(s.fail + s.warn + s.ok == int(s.rows.size()));
    const ArtCheckRow* fringe = find_rule(s, "fringe.partial");
    REQUIRE(fringe != nullptr);
    CHECK(fringe->verdict != "ok");
    REQUIRE(fringe->hasFix);
    CHECK(fringe->fixCommand == "image.clean_edges");
    CHECK(s.verdict != "ok");

    std::size_t at = 0;
    for (std::size_t i = 0; i < s.rows.size(); ++i)
        if (s.rows[i].rule == "fringe.partial") at = i;
    const Json fixArgs = s.rows[at].fixArgs;
    REQUIRE(art_check_apply_fix(s, at, p.caller()));
    REQUIRE(p.calls.size() == 3);
    CHECK(p.calls[1].first == "image.clean_edges");
    CHECK(p.calls[1].second == fixArgs);  // exactly what the rule gave
    CHECK(p.calls[2].first == "assets.check_art");
    CHECK(s.path == "assets/halo.clean.png");  // the original is left as it was
    CHECK(p.calls[2].second == Json({{"path", "assets/halo.clean.png"}}));
    CHECK(s.note.find("assets/halo.clean.png") != std::string::npos);
    const ArtCheckRow* after = find_rule(s, "fringe.partial");
    if (after) CHECK(after->verdict == "ok");  // the rule turned ok (or is not needed any more)
    CHECK_FALSE(s.fail > 0);
    CHECK(stdfs::exists(p.dir / "assets/halo.clean.png"));
}

TEST_CASE("art check: errors are reported, not swallowed") {
    Project p;
    ArtCheckUi s;
    CHECK_FALSE(art_check_run(s, p.caller()));  // no picture named
    CHECK_FALSE(s.error.empty());
    CHECK(p.calls.empty());
    s.path = "assets/missing.png";
    CHECK_FALSE(art_check_run(s, p.caller()));
    CHECK_FALSE(s.error.empty());
    CHECK_FALSE(s.ran);
    CHECK(s.rows.empty());
    // a row that has no fix, or no row at all
    CHECK_FALSE(art_check_apply_fix(s, 0, p.caller()));
    s.rows.push_back(ArtCheckRow{});
    CHECK_FALSE(art_check_apply_fix(s, 0, p.caller()));
    CHECK(s.error.find("no fix") != std::string::npos);
    // a fix whose command fails keeps the error and checks nothing again
    s.rows[0].hasFix = true;
    s.rows[0].fixCommand = "image.clean_edges";
    s.rows[0].fixArgs = Json::object({{"png", "assets/missing.png"}});
    const std::size_t calls = p.calls.size();
    CHECK_FALSE(art_check_apply_fix(s, 0, p.caller()));
    CHECK(p.calls.size() == calls + 1);
    CHECK(s.error.find("image.clean_edges") != std::string::npos);
}
