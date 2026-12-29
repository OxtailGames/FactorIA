// The table of the editor's panels and windows in docs/design/TOOLUI.md: how each is drawn and where it goes. It is
// generated here from the dock's panels and from the list below, so that a panel or window that comes or goes changes
// the document too.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <iterator>
#include <map>
#include <string>
#include <string_view>

#include "fa/core/fs.h"
#include "fa/toolui/text.h"
#include "cells_ui.h"
#include "level_gen_ui.h"
#include "fa_test_paths.h"
#include "level_sections.h"
#include "postfx_ui.h"
#include "shell.h"
#include "world_map_ui.h"

using namespace fa;
using namespace fa::editor;

namespace {

std::string source_text(const std::filesystem::path& file) {
    std::ifstream in(file, std::ios::binary);
    std::string text{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    std::erase(text, '\r');
    return text;
}

// The places of the interface. The first four keep a place of their own.
constexpr const char* kAlways = "always at hand";
constexpr const char* kWithFile = "opens with its file or the selection";
constexpr const char* kPublish = "try and publish";
constexpr const char* kSettings = "Settings";
constexpr const char* kHelp = "Help";

// Where each panel of the dock goes, by its id.
const std::map<std::string, std::string> kPanelPlaces = {
    {"viewport", kAlways}, {"hierarchy", kAlways},   {"inspector", kAlways},  {"console", kAlways},
    {"project", kAlways},  {"ai", kAlways},          {"image", kWithFile},    {"vector", kWithFile},
    {"sound", kWithFile},  {"music", kWithFile},     {"particle", kWithFile}, {"graph", kWithFile},
    {"table", kWithFile},  {"dialogue", kWithFile},  {"modeler", kWithFile},  {"voxel", kWithFile},
    {"level", kWithFile},  {"animation", kWithFile}, {"timeline", kWithFile}, {"profiler", kPublish},
    {"reports", kPublish}, {"export", kPublish},     {"devices", kPublish},   {"settings", kSettings},
    {"feedback", kHelp},
};

// The windows that are not panels of the dock. `source`: the file that opens it.
struct Loose {
    const char* name;
    const char* source;
    const char* today;
    const char* place;
};
const Loose kLoose[] = {
    // Pages of the Settings window.
    {"Graphics", "settings_graphics_page.cpp", "toolkit page", kSettings},
    {"Interface settings", "settings_interface_page.cpp", "toolkit page", kSettings},
    {"Platform settings", "settings_platform_page.cpp", "toolkit pages", kSettings},
    {"AI Settings", "settings_roles_editor.cpp", "toolkit pages", kSettings},
    {"Memory", "settings_memory_page.cpp", "toolkit page", kSettings},
    {"Feedback Settings", "settings_share_page.cpp", "toolkit page", kSettings},
    {"Set Up This Computer", "setup_panel.cpp", "toolkit page", kSettings},
    {"Project Trust", "trust_dialog.cpp", "toolkit page, and a dialog on opening", kSettings},
    // Tabs of the Help window.
    {"Documentation", "help_docs.cpp", "toolkit view", kHelp},
    {"Engine Feedback", "feedback_panel.cpp", "toolkit view", kHelp},
    {"Audio", "log_views.cpp", "toolkit view", "Log"},
    {"Validation report", "log_views.cpp", "toolkit view", "Log"},
    {"AI reviews", "reports_panel.cpp", "toolkit view", "Reports"},
    {"Art check", "image_panel_side.cpp", "toolkit view", "Image"},
    {"Animation sheets", "anim3d_view_inspector.cpp", "toolkit view", "Animation"},
    {"Review", "review_view.cpp", "toolkit view", "AI Assistant"},
    {"Terrain tool", "terrain_section.cpp", "toolkit view", "Inspector"},
    {"Foliage tool", "foliage_section.cpp", "toolkit view", "Inspector"},
    {"Tilemap tool", "tilemap_section.cpp", "toolkit view", "Inspector"},
    {"Spline tool", "spline_section.cpp", "toolkit view", "Inspector"},
    {"Bone tools", "bone_section.cpp", "toolkit view", "Inspector"},
    {"Vehicle tool", "vehicle_section.cpp", "toolkit view", "Inspector"},
    {"Soft body tool", "soft_body_section.cpp", "toolkit view", "Inspector"},
    {"Dress-up", "dressup_section.cpp", "toolkit view", "Inspector"},
    {"Scene settings", "scene_settings_panel.cpp", "toolkit view", "right panel, on the level's name"},
    {"Lightmap", "lightmap_panel.cpp", "toolkit view", "right panel, on the level's name"},
    {"Post-processing", "postfx_panel.cpp", "toolkit view", "right panel, with the selection"},
    {"Cells", "cells_panel.cpp", "toolkit view", "right panel, with the selection"},
    {"Level generator", "level_gen_panel.cpp", "toolkit view", "right panel, with the selection"},
    {"Model paint", "scene_paint_section.cpp", "toolkit view", "right panel, with the selection"},
    {"World Map", "world_map_section.cpp", "toolkit view", "right panel, with the selection"},
};

}  // namespace

TEST_CASE("editor: docs/design/TOOLUI.md lists every panel and window as they are") {
    const std::filesystem::path sources = fs::path_from_utf8(FA_REPO_ROOT) / "tools/editor/src";
    std::string table = "| Panel or window | Drawn today as | Its place |\n|---|---|---|\n";
    int kept = 0, joined = 0, toolkit = 0;
    const auto row = [&](std::string_view name, std::string_view today, std::string_view place) {
        table += "| " + std::string(name) + " | " + std::string(today) + " | " + std::string(place) + " |\n";
        if (name == "Settings" || name == "Help")
            return;  // the windows other rows join: two of the places, counted below
        const bool own = place == kAlways || place == kWithFile || place == kPublish;
        if (own)
            ++kept;
        else
            ++joined;
        if (today.starts_with("toolkit")) ++toolkit;
    };
    for (const ShellPanel& panel : shell_panels()) {
        const auto place = kPanelPlaces.find(panel.id);
        REQUIRE_MESSAGE(place != kPanelPlaces.end(), "the panel " << panel.id << " has no place in kPanelPlaces");
        row(panel.name, "toolkit panel", place->second);
    }
    CHECK(kPanelPlaces.size() == shell_panels().size());
    for (const Loose& window : kLoose) {
        CHECK_MESSAGE(std::filesystem::exists(sources / window.source), window.source);
        row(window.name, window.today, window.place);
    }
    // Settings and Help are one window each, whatever joins them.
    const int places = kept + 2;
    table += "\n" + std::to_string(places) + " places of their own, with Settings and Help; " + std::to_string(joined) +
             " panels and windows join one of them or another panel. The toolkit draws " + std::to_string(toolkit) +
             " of the " + std::to_string(kept + joined) + ".\n";
    CHECK(places == 25);

    const std::string doc = source_text(fs::path_from_utf8(FA_REPO_ROOT) / "docs/design/TOOLUI.md");
    CHECK_MESSAGE(doc.find(table) != std::string::npos,
                  "docs/design/TOOLUI.md, \"Panels and windows\", must hold this:\n\n"
                      << table);
}

TEST_CASE("editor: the level's sections have their names") {
    toolui::Strings strings;
    REQUIRE(strings.add("en", level_section_strings(), "tools/editor/src/level_sections.cpp"));
    REQUIRE(strings.add("en", postfx_strings(), "tools/editor/src/postfx_panel.cpp"));
    REQUIRE(strings.add("en", cells_strings(), "tools/editor/src/cells_panel.cpp"));
    REQUIRE(strings.add("en", level_gen_strings(), "tools/editor/src/level_gen_panel.cpp"));
    REQUIRE(strings.add("en", world_map_strings(), "tools/editor/src/world_map_section.cpp"));
    for (const LevelSectionEntry& entry : level_section_entries()) {
        CHECK_MESSAGE(strings.has(entry.name.key()), entry.id);
        CHECK_MESSAGE(strings.has(entry.about.key()), entry.id);
    }
}
