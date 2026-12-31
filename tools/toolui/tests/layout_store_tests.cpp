#include <cstdint>
#include <filesystem>
#include <random>
#include <string>
#include <vector>

#include "dock_test_support.h"
#include "fa/core/fs.h"
#include "fa/toolui/layout_store.h"

using namespace dock_test;

namespace {

std::filesystem::path scratch() {
    const fa::Result<std::filesystem::path> dir = fa::fs::make_temp_dir_until_exit("toolui-layout");
    REQUIRE(dir);
    return dir.value();
}

void put(const std::filesystem::path& file, const std::string& text) {
    REQUIRE(fa::fs::write_text(fa::fs::path_to_utf8(file), text));
}

std::string read(const std::filesystem::path& file) {
    const fa::Result<std::string> text = fa::fs::read_text(fa::fs::path_to_utf8(file));
    return text ? text.value() : std::string();
}

DockLayout busy(const PanelRegistry& registry) {
    DockLayout layout = DockLayout::standard(registry);
    for (const char* id : {"project", "console", "inspector", "code", "profiler"}) REQUIRE(layout.open(registry, id));
    REQUIRE(layout.open(registry, "image", "art/\xC3\xA1rbol.png"));
    REQUIRE(layout.set_sizes({{layout.group_of("project")->id, 251.25f}}));
    return layout;
}

}  // namespace

TEST_CASE("layout file: what is saved is what is read, byte for byte the second time") {
    const PanelRegistry registry = panels();
    std::mt19937 random(7u);
    DockLayout layout = busy(registry);
    for (int round = 0; round < 60; ++round) {
        CAPTURE(round);
        const std::vector<const PanelTab*> open = layout.tabs();
        const PanelTab one = *open[random() % open.size()];
        std::vector<std::uint32_t> groups;
        const auto list = [&](auto&& self, const DockNode& n) -> void {
            if (n.kind == DockNode::Kind::Group) groups.push_back(n.id);
            for (const DockNode& child : n.children) self(self, child);
        };
        list(list, layout.root());
        layout.move(registry, one.panel, one.file, {groups[random() % groups.size()], DockZone(random() % 5), -1});

        const std::string text = layout_to_text({layout.windows(), {{"Painting", layout.windows()}}, {}});
        fa::Result<LayoutData> data = layout_from_text(text);
        REQUIRE(data);
        DockLayout loaded;
        loaded.adopt(data.value().windows, registry);
        CHECK(loaded == layout);
        REQUIRE(data.value().named.size() == 1);
        CHECK(layout_to_text({loaded.windows(), data.value().named, data.value().settings}) == text);
    }
}

TEST_CASE("layout file: written a while after a change, in one step, and read back") {
    const PanelRegistry registry = panels();
    const std::filesystem::path file = scratch() / std::filesystem::path(u8"proyecto ñ") / "layout.json";
    {
        LayoutStore store(registry, file);
        CHECK(store.load().source == LayoutSource::Default);
        CHECK_FALSE(store.tick(0.0));  // nothing changed: nothing to write, no wake
        CHECK_FALSE(std::filesystem::exists(file));
        REQUIRE(store.layout().open(registry, "console"));
        CHECK(store.tick(10.0).value_or(0.0) == doctest::Approx(1.0));
        REQUIRE(store.layout().open(registry, "project"));
        CHECK(store.tick(10.5).value_or(0.0) == doctest::Approx(1.0));  // it changed again: a second from now
        CHECK_FALSE(std::filesystem::exists(file));
        store.tick(11.6);
        REQUIRE(store.flush());
        CHECK(std::filesystem::exists(file));
        CHECK_FALSE(store.tick(20.0));
        CHECK(store.take_error().empty());
        // Changes that never stop are written all the same.
        for (int i = 0; i < 20; ++i) {
            if (i % 2)
                REQUIRE(store.layout().open(registry, "ai"));
            else
                store.layout().close(registry, "ai");
            store.tick(30.0 + 0.5 * i);
        }
        REQUIRE(store.flush());
        CHECK(read(file).find("\"console\"") != std::string::npos);
        REQUIRE(store.save_as("Painting"));
        CHECK_FALSE(store.save_as(""));
        CHECK_FALSE(store.save_as("a\nb"));
        CHECK_FALSE(store.save_as(std::string(65, 'x')));
        store.set_setting("drawOnDemand", false);
    }  // the store writes what is left when it goes
    LayoutStore store(registry, file);
    CHECK(store.load().source == LayoutSource::File);
    CHECK(store.layout().contains("console"));
    CHECK(store.names() == std::vector<std::string>{"Painting"});
    CHECK(store.settings().value("drawOnDemand", true) == false);
    const DockLayout painting = store.layout();
    store.reset();
    CHECK(store.layout() == DockLayout::standard(registry));
    CHECK(store.apply("Painting"));
    CHECK(store.layout() == painting);
    CHECK_FALSE(store.apply("nothing"));
    CHECK(store.remove("Painting"));
    CHECK_FALSE(store.remove("Painting"));
    for (std::size_t i = 0; i < kMaxNamedLayouts; ++i) REQUIRE(store.save_as("n" + std::to_string(i)));
    CHECK_FALSE(store.save_as("one more"));
    CHECK(store.save_as("n3"));
}

TEST_CASE("layout file: a write that fails is told once and tried again") {
    const PanelRegistry registry = panels();
    const std::filesystem::path dir = scratch();
    put(dir / "in-the-way", "a file where a folder is needed");
    LayoutStore store(registry, dir / "in-the-way" / "layout.json");
    store.load();
    REQUIRE(store.layout().open(registry, "console"));
    store.tick(0.0);
    store.tick(2.0);
    CHECK_FALSE(store.flush());
    store.tick(3.0);
    std::filesystem::remove(dir / "in-the-way");
    REQUIRE(store.flush());
    CHECK(std::filesystem::exists(dir / "in-the-way" / "layout.json"));
}

TEST_CASE("layout file: one too large to be read back is refused when saving, and the file stays") {
    const PanelRegistry registry = panels();
    const std::filesystem::path file = scratch() / "layout.json";
    LayoutStore store(registry, file);
    store.load();
    REQUIRE(store.layout().open(registry, "console"));
    REQUIRE(store.flush());
    const std::string good = read(file);
    store.set_setting("huge", std::string(kMaxLayoutBytes, 'a'));
    const fa::Result<void> wrote = store.flush();
    REQUIRE_FALSE(wrote);
    CHECK_FALSE(wrote.error().hint.empty());
    CHECK(read(file) == good);
    // The same while the window runs: told once, and not tried again as it is.
    store.tick(0.0);
    store.tick(2.0);
    CHECK_FALSE(store.take_error().empty());
    CHECK_FALSE(store.tick(3.0));
    CHECK(store.take_error().empty());
    CHECK_FALSE(store.save_as("Painting"));
    CHECK(store.names().empty());
    CHECK(read(file) == good);
    store.set_setting("huge", "small again");
    CHECK(store.save_as("Painting"));
    REQUIRE(store.flush());
    CHECK(read(file).find("small again") != std::string::npos);
}

TEST_CASE("layout file: a damaged one gives the default and is kept under another name") {
    const PanelRegistry registry = panels();
    const std::filesystem::path file = scratch() / "layout.json";
    const std::string bad[] = {"",
                               "{",
                               "[]",
                               "{\"version\": 1}",
                               "{\"version\": 2, \"windows\": [{\"dock\": {}}]}",
                               "{\"version\": 1, \"windows\": [{\"dock\": {\"size\": 1e999}}]}",
                               std::string(2 * kMaxLayoutBytes, ' '),
                               std::string(100000, '[')};
    std::filesystem::path first;
    for (const std::string& text : bad) {
        CAPTURE(text.substr(0, 60));
        put(file, text);
        LayoutStore store(registry, file);
        const LayoutLoad load = store.load();
        CHECK(load.source == LayoutSource::Damaged);
        CHECK_FALSE(load.message.empty());
        CHECK(store.layout() == DockLayout::standard(registry));
        CHECK_FALSE(std::filesystem::exists(file));
        CHECK(std::filesystem::exists(load.keptAs));
        if (first.empty()) first = load.keptAs;
    }
    CHECK(std::filesystem::exists(first));
}

TEST_CASE("layout file: unknown panels are kept as they are, and hostile parts lose no good panel") {
    const PanelRegistry registry = panels();
    const std::string text = R"({"version": 1, "windows": [{"scale": -3, "dock": {"split": "row", "children": [
        {"tabs": [{"panel": "console", "file": "ignored"}, {"panel": "console"}, {"panel": "my.tool", "zoom": 3}, 7,
                  {"panel": 4}, {"panel": ""}], "active": 1e30, "size": -5, "place": "nowhere", "centre": "yes"},
        {"tabs": "none"}, 5, {"split": "column", "children": []},
        {"split": "column", "size": 1e30, "children": [
            {"centre": true, "tabs": [{"panel": "hierarchy"}]},
            {"centre": true, "tabs": [{"panel": "project"}, {"panel": "console"}]}]}
    ]}}, {"dock": {"tabs": [{"panel": "ai"}]}}, {"nothing": 1}, 3]})";
    fa::Result<LayoutData> data = layout_from_text(text);
    REQUIRE(data);
    DockLayout layout;
    layout.adopt(data.value().windows, registry);
    CHECK(tabs_of(layout) ==
          Tabs{{"viewport", ""}, {"console", ""}, {"my.tool", ""}, {"hierarchy", ""}, {"project", ""}, {"ai", ""}});
    REQUIRE(layout.windows().size() == 2);  // kept for a host that opens windows
    const std::string saved = layout_to_text({layout.windows(), {}, {}});
    CHECK(saved.find("\"zoom\": 3") != std::string::npos);
    layout.fold_windows(registry);
    CHECK(layout.windows().size() == 1);
    CHECK(layout.contains("ai"));
    check_invariants(layout, registry, {1200, 800, 1.0f, 8, 24});

    // A tree far deeper than any person makes, and far more groups.
    std::string deep = R"({"version": 1, "windows": [{"dock": )";
    for (int i = 0; i < 60; ++i)
        deep += std::string(R"({"split": ")") + (i % 2 ? "row" : "column") + R"(", "children": [{"tabs": )" +
                R"([{"panel": "image", "file": ")" + std::to_string(i) + R"("}]}, )";
    deep += R"({"tabs": [{"panel": "project"}]})";
    for (int i = 0; i < 60; ++i) deep += "]}";
    deep += "}]}";
    data = layout_from_text(deep);
    REQUIRE(data);
    DockLayout tall;
    tall.adopt(data.value().windows, registry);
    CHECK(tall.tabs().size() == 62);
    check_invariants(tall, registry, {1920, 1080, 1.0f, 8, 24});
    std::string wide = R"({"version": 1, "windows": [{"dock": {"split": "row", "children": [)";
    for (int i = 0; i < 5000; ++i)
        wide += std::string(i ? "," : "") + R"({"tabs": [{"panel": "image", "file": ")" + std::to_string(i) + R"("}]})";
    wide += "]}}]}";
    data = layout_from_text(wide);
    REQUIRE(data);
    DockLayout many;
    many.adopt(data.value().windows, registry);
    CHECK(many.tabs().size() == kMaxDockPanels + 1);  // and the scene, which was not in the file
    check_invariants(many, registry, {1920, 1080, 1.0f, 8, 24});
}

TEST_CASE("layout file: a text changed at random never breaks the reader") {
    const PanelRegistry registry = panels();
    const std::string good = layout_to_text({busy(registry).windows(), {}, {}});
    std::mt19937 random(99u);
    const std::string_view pieces[] = {"{",    "}",    "[",    "]",        ",",     ":",      "\"",    "1e308",   "-1",
                                       "null", "true", "tabs", "children", "split", "centre", "panel", "viewport"};
    for (int round = 0; round < 1500; ++round) {
        std::string text = good;
        for (int edit = 0; edit < 1 + int(random() % 4); ++edit) {
            const std::size_t at = random() % (text.size() + 1);
            const std::size_t gone = std::min<std::size_t>(random() % 40, text.size() - at);
            text.replace(at, gone, pieces[random() % std::size(pieces)]);
        }
        fa::Result<LayoutData> data = layout_from_text(text);
        if (!data) continue;
        DockLayout layout;
        layout.adopt(data.value().windows, registry);
        CHECK(layout.contains("viewport"));
        if (round % 50 == 0) check_invariants(layout, registry, {1280, 720, 1.0f, 8, 24});
    }
}

TEST_CASE("layout file: the first start takes over what the ImGui editor had open, once") {
    const PanelRegistry registry = panels();
    // Bits: viewport 0, hierarchy 1, inspector 2, console 3, project 4, ai 5, image 11.
    const std::uint64_t mask = (1u << 0) | (1u << 2) | (1u << 3) | (1u << 4) | (1u << 11);
    const std::string ini = "[Window][Console]\nPos=1,2\n\n[FactorIAEditor][Panels]\r\nOpen=" + std::to_string(mask) +
                            "\r\nDrawOnDemand=0\r\nAiInputHeight=120\r\nViewportView=overdraw\r\nRewind=1,30,256\r\n"
                            "\r\n[Docking][Data]\nDockSpace ID=0x1\n";
    const std::filesystem::path dir = scratch();
    put(dir / "editor_layout2.ini", ini);
    {
        LayoutStore store(registry, dir / "layout.json");
        CHECK(store.load(dir / "editor_layout2.ini").source == LayoutSource::Migrated);
        CHECK(tabs_of(store.layout()) == Tabs{{"viewport", ""}, {"inspector", ""}, {"console", ""}, {"project", ""}});
        CHECK(store.settings() == fa::Json::parse(R"({"drawOnDemand": false, "aiInputHeight": 120.0,
            "viewportView": "overdraw", "rewind": {"keep": true, "seconds": 30.0, "memoryMB": 256.0}})"));
        store.tick(0.0);
    }
    CHECK(std::filesystem::exists(dir / "layout.json"));
    LayoutStore store(registry, dir / "layout.json");
    CHECK(store.load(dir / "editor_layout2.ini").source == LayoutSource::File);
    CHECK(read(dir / "editor_layout2.ini") == ini);  // the ImGui editor keeps its own

    CHECK_FALSE(read_imgui_switches("[Window][x]\nOpen=5\n"));
    CHECK_FALSE(read_imgui_switches(""));
    LayoutStore none(registry, dir / "other.json");
    CHECK(none.load(dir / "missing.ini").source == LayoutSource::Default);
}

TEST_CASE("layout file: one for each project, under the person's folder") {
    const std::filesystem::path user = std::filesystem::path(u8"/home/José/.factoria");
    const std::filesystem::path a = layout_file(user, "/games/one");
    CHECK(a == layout_file(user, "/games/one/"));
    CHECK(a == layout_file(user, "/games/two/../one"));
    CHECK(a != layout_file(user, "/games/two"));
    CHECK(a.parent_path() == user / "layouts");
    CHECK(a.extension() == ".json");
}
