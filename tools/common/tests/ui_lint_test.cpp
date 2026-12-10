// ui.lint: one scene per rule, a clean scene that gives nothing, and the DESIGN.md parser.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <vector>

#include "fa/scene/serialize.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/ui_lint.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kDesign = R"(# Design

## UI
<!-- a comment
heading font: ignored.ttf
-->
heading font: assets/fonts/Head.ttf
body font: assets/fonts/Body.ttf
type scale: 16, 24, 48
spacing unit: 8
button variants: primary, quiet
palette: ink=#101820, paper=#f4efe6, accent=#e4572e
minimum contrast: 4.5

## Other
whatever: not read
)";

struct Project {
    testing::TempDir tmp;
    stdfs::path dir;
    Project() {
        REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
        dir = tmp.path / "game";
    }
    void write(const std::string& rel, const std::string& text) { std::ofstream(dir / rel, std::ios::binary) << text; }
    // A scene whose entities are given as JSON text.
    void scene(const std::string& entities) {
        write("scenes/menu.scene.json", R"({"format":"factoria.scene/1","name":"menu","entities":[)" + entities + "]}");
    }
    Json lint(const std::string& scene = "") { return ui_lint_project(dir.string(), scene, ""); }
};

// A centred column Panel `root` (dark fill) with the given children (entity JSON texts); `spacing` is the layout's gap.
std::string panel(const std::vector<std::string>& kids, int spacing = 16) {
    std::string list;
    for (const std::string& k : kids) list += (list.empty() ? "" : ",") + k;
    return R"({"id":"root","components":{"Panel":{"size":[600,500],"anchor":[0.5,0.5],"color":[0.063,0.094,0.125,1],"layout":"column","spacing":)" +
           std::to_string(spacing) + R"(,"padding":[16,16,16,16]}},"children":[)" + list + "]}";
}
std::string child(const char* id, const char* type, const std::string& fields, const std::string& extra = "") {
    return std::string(R"({"id":")") + id + R"(","components":{)" + extra + "\"" + type + "\":" + fields + "}}";
}

bool has_rule(const Json& r, const char* rule) {
    for (const Json& f : r["findings"])
        if (f["rule"] == rule) return true;
    return false;
}

}  // namespace

TEST_CASE("ui.lint design parser: keys, values and line numbers") {
    const UiDesignParse p = parse_ui_design(kDesign);
    CHECK(p.issues.empty());
    CHECK(p.design.present);
    CHECK(p.design.headingFont == "assets/fonts/Head.ttf");
    CHECK(p.design.typeScale == std::vector<float>{16, 24, 48});
    CHECK(p.design.spacingUnit == 8);
    CHECK(p.design.palette.size() == 3);
    CHECK(p.design.minContrast == 4.5);
    CHECK(p.design.buttonVariants.size() == 2);

    const UiDesignParse bad =
        parse_ui_design("## UI\nbodyfont: x.ttf\ntype scale: 12, big\nspacing unit: 0\njust prose\n"
                        "palette: ink=#12\nminimum contrast: 40\nbody font: a.png\n");
    REQUIRE(bad.issues.size() == 7);
    CHECK(bad.issues[0].line == 2);
    CHECK(bad.issues[0].hint.rfind("Did you mean 'body font'?", 0) == 0);  // the suggestion itself, before the key list
    CHECK(bad.issues[1].line == 3);
    CHECK(bad.issues[4].message.find("not `name=#rrggbb`") != std::string::npos);
    CHECK(bad.issues[6].line == 8);
    CHECK_FALSE(parse_ui_design("# Design\nno ui here\n").design.present);
    // A line of only '#', and a byte order mark before the heading: no throw, the section is still found.
    CHECK_NOTHROW(parse_ui_design("##\n#\n## UI\n###\nspacing unit: 4\n"));
    const UiDesignParse bom = parse_ui_design("\xEF\xBB\xBF## UI\nspacing unit: 4\n");
    CHECK(bom.design.present);
    CHECK(bom.design.spacingUnit == 4);
}

TEST_CASE("ui.lint: the DESIGN.md of a new project is scaffolded, commented out, and says it has no settings") {
    Project p;
    REQUIRE(stdfs::exists(p.dir / "DESIGN.md"));
    p.scene(panel({child("a", "Button", R"({"text":"Play"})")}));
    const Json r = p.lint();
    CHECK(r["design"]["found"].get<bool>());
    REQUIRE(r["notes"].size() == 1);
    CHECK(r["notes"][0].get<std::string>().find("no settings yet") != std::string::npos);
    CHECK(r.contains("howToWriteDesign"));
}

TEST_CASE("ui.lint: lines of DESIGN.md that cannot be read are notes with their line, the rest still lints") {
    Project p;
    p.write(
        "DESIGN.md",
        "## UI\nSome prose about the look.\n- bodyfont: x.ttf\n### Type\ntype scale: 16, 24, 48\nspacing unit: lots\n"
        "# Next\nnot read: at all\n");
    p.scene(
        panel({child("t1", "Text", R"({"text":"Hi","space":"screen","fontSize":30,"font":"assets/fonts/x.ttf"})")}));
    const Json r = p.lint();  // no throw
    CHECK(r["ok"] == true);
    CHECK(r["design"]["hasUiSection"] == true);
    CHECK(r["notes"].size() == 3);
    std::string all;
    for (const Json& n : r["notes"]) all += n.get<std::string>() + "\n";
    CHECK(all.find("DESIGN.md:2: Expected `key: value`") != std::string::npos);
    CHECK(all.find("DESIGN.md:3:") != std::string::npos);
    CHECK(all.find("Did you mean 'body font'?") != std::string::npos);
    CHECK(all.find("DESIGN.md:6:") != std::string::npos);
    CHECK(all.find("DESIGN.md:8") == std::string::npos);  // after `# Next`: not the section
    CHECK(has_rule(r, "type-scale"));  // the `### Type` heading did not end the section: the scale after it counts
    CHECK_THROWS_AS(p.lint("scenes/nope.scene.json"), CommandError);
    // A design file that is not there is still an error.
    CHECK_THROWS_AS(ui_lint_project(p.dir.string(), "", "nope.md"), CommandError);
}

TEST_CASE("ui.lint: a font the design lists gives no font-not-in-design finding") {
    Project p;
    p.write("DESIGN.md", kDesign);
    p.scene(
        panel({child("a", "Text", R"({"text":"A","space":"screen","fontSize":24,"font":"assets/fonts/Head.ttf"})"),
               child("b", "Text", R"({"text":"B","space":"screen","fontSize":24,"font":"assets/fonts/Body.ttf"})")}));
    CHECK_FALSE(has_rule(p.lint(), "font-not-in-design"));
}

TEST_CASE("ui.lint: without DESIGN.md the rules that need it say so once and the others run") {
    Project p;
    stdfs::remove(p.dir / "DESIGN.md");
    p.scene(panel({child("a", "Button", R"({"text":"Play"})"), child("b", "Button", R"({"text":"Options"})"),
                   child("c", "Button", R"({"text":"Quit"})")}));
    const Json r = p.lint();
    CHECK_FALSE(r["design"]["found"].get<bool>());
    CHECK(r["notes"].size() == 1);
    CHECK(r.contains("howToWriteDesign"));
    CHECK(has_rule(r, "default-font"));
    CHECK(has_rule(r, "button-stack"));
    CHECK_FALSE(has_rule(r, "palette"));
    CHECK_FALSE(has_rule(r, "type-scale"));
}

TEST_CASE("ui.lint: each rule triggers on a scene that breaks it") {
    Project p;
    p.write("DESIGN.md", kDesign);
    const std::string paper = R"("color":[0.957,0.937,0.902,1])";

    // Font outside the design, size off the scale.
    p.scene(panel(
        {child("t1", "Text",
               R"({"text":"Hi","space":"screen","fontSize":30,"font":"assets/fonts/Other.ttf",)" + paper + "}")}));
    Json r = p.lint();
    CHECK(has_rule(r, "font-not-in-design"));
    CHECK(has_rule(r, "type-scale"));
    for (const Json& f : r["findings"]) {
        CHECK(f["scene"] == "scenes/menu.scene.json");
        CHECK_FALSE(f["fix"].get<std::string>().empty());
        CHECK(f["rect"].size() == 4);
    }

    // The default font.
    p.scene(panel({child("t1", "Text", R"({"text":"Hi","space":"screen","fontSize":24,)" + paper + "}")}));
    CHECK(has_rule(p.lint(), "default-font"));

    // Hierarchy: three texts of one size.
    p.scene(panel({child("t1", "Text", R"({"text":"A","space":"screen","fontSize":24})"),
                   child("t2", "Text", R"({"text":"B","space":"screen","fontSize":24})"),
                   child("t3", "Text", R"({"text":"C","space":"screen","fontSize":24})")}));
    CHECK(has_rule(p.lint(), "no-hierarchy"));

    // Contrast: dark grey text on the dark panel.
    p.scene(panel({child("t1", "Text", R"({"text":"A","space":"screen","fontSize":24,"color":[0.12,0.14,0.18,1]})")}));
    r = p.lint();
    REQUIRE(has_rule(r, "contrast"));
    for (const Json& f : r["findings"])
        if (f["rule"] == "contrast") {
            CHECK(f["measured"].get<std::string>().find(":1") != std::string::npos);
            // A screen Text has a rectangle (the one ui.state reports), not [0, 0, 0, 0].
            CHECK(f["rect"][2].get<double>() > 0);
            CHECK(f["rect"][3].get<double>() > 0);
        }

    // Palette: a bright green button.
    p.scene(panel({child("b", "Button", R"({"text":"Go","color":[0,1,0,1]})")}));
    CHECK(has_rule(p.lint(), "palette"));

    // Button stack: three identical, centred buttons.
    p.scene(panel({child("a", "Button", R"({"text":"A"})"), child("b", "Button", R"({"text":"B"})"),
                   child("c", "Button", R"({"text":"C"})")}));
    r = p.lint();
    CHECK(has_rule(r, "button-stack"));
    p.scene(panel({child("a", "Button", R"({"text":"A","color":[0.894,0.341,0.18,1]})"),
                   child("b", "Button", R"({"text":"B"})"), child("c", "Button", R"({"text":"C"})")}));
    CHECK_FALSE(has_rule(p.lint(), "button-stack"));  // one of them is different: a primary
}

TEST_CASE("ui.lint: fonts compare as normalized paths; a case-only difference says so") {
    Project p;
    p.write("DESIGN.md", kDesign);
    p.scene(
        panel({child("a", "Text", R"({"text":"A","space":"screen","fontSize":24,"font":"./assets/fonts/Body.ttf"})"),
               child("b", "Text", R"({"text":"B","space":"screen","fontSize":24,"font":"assets/fonts/body.ttf"})")}));
    const Json r = p.lint();
    int hits = 0;
    for (const Json& f : r["findings"])
        if (f["rule"] == "font-not-in-design") {
            ++hits;
            CHECK(f["entity"] == "b");
            CHECK(f["measured"].get<std::string>().find("differs only in capitalization") != std::string::npos);
        }
    CHECK(hits == 1);
}

TEST_CASE("ui.lint: spacing off the unit is info, an uneven gap a warning") {
    Project p;
    p.write("DESIGN.md", kDesign);
    auto box = [](const char* id, const std::string& extra = "") {
        return child(id, "Panel", R"({"size":[200,40]})", extra);
    };
    p.scene(panel({box("a"), box("b"), box("c")}, 12));  // gaps of 12: not a multiple of 8
    Json r = p.lint();
    bool unit = false;
    for (const Json& f : r["findings"])
        if (f["rule"] == "spacing-unit") {
            unit = true;
            CHECK(f["severity"] == "info");
            CHECK(f["expected"].get<std::string>().find("8") != std::string::npos);
        }
    CHECK(unit);
    CHECK_FALSE(has_rule(r, "uneven-spacing"));

    // The second box nudged by hand 14 px: the gaps become 2 and 30 (or 30 and 2).
    p.scene(panel({box("a"), box("b", R"("Transform":{"position":[0,14,0]},)"), box("c")}, 16));
    r = p.lint();
    CHECK(has_rule(r, "uneven-spacing"));

    p.scene(panel({box("a"), box("b"), box("c")}, 16));
    r = p.lint();
    CHECK_FALSE(has_rule(r, "uneven-spacing"));
    CHECK_FALSE(has_rule(r, "spacing-unit"));
}

TEST_CASE("ui.lint: a scene that follows its DESIGN.md gives no finding, in a deterministic order") {
    Project p;
    p.write("DESIGN.md", kDesign);
    const std::string font = R"("font":"assets/fonts/Body.ttf",)";
    const std::string paper = R"("color":[0.957,0.937,0.902,1])";
    p.scene(panel(
        {child("title", "Text",
               "{" + font + R"("text":"Title","space":"screen","fontSize":48,"bold":true,)" + paper + "}"),
         child("body", "Text", "{" + font + R"("text":"Body","space":"screen","fontSize":16,)" + paper + "}"),
         child(
             "play", "Button",
             "{" + font +
                 R"("text":"Play","fontSize":24,"size":[240,56],"color":[0.894,0.341,0.18,1],"textColor":[0.063,0.094,0.125,1]})"),
         child(
             "quit", "Button",
             "{" + font +
                 R"("text":"Quit","fontSize":24,"size":[240,56],"color":[0.063,0.094,0.125,1],"textColor":[0.957,0.937,0.902,1]})")}));
    const Json a = p.lint();
    for (const Json& f : a["findings"]) MESSAGE(f.dump());
    CHECK(a["summary"]["findings"].get<int>() == 0);
    CHECK(a["notes"].empty());
    CHECK(p.lint() == a);
}
