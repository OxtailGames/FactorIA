// The table of the editor's panels and windows in docs/design/TOOLUI.md: which the toolkit draws, which are still
// ImGui's, and where each goes. It is generated here from the dock's panels, from the sources and from the list below, so
// that a window that comes, goes or is ported changes the document too.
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
    {"devices", kPublish}, {"settings", kSettings},  {"feedback", kHelp},
};

// The windows that are not panels of the dock. `source`: the file that opens it.
struct Loose {
    const char* name;
    const char* source;
    const char* today;
    const char* place;
};
const Loose kLoose[] = {
    {"Export", "export_panel.cpp", "ImGui window", kPublish},
    {"Play sessions", "play_sessions_panel.cpp", "ImGui window", kPublish},
    // Pages of the Settings window.
    {"Graphics", "settings_graphics_page.cpp", "toolkit page", kSettings},
    {"Interface settings", "settings_interface_page.cpp", "toolkit page", kSettings},
    {"Platform settings", "settings_platform_page.cpp", "toolkit pages", kSettings},
    {"AI Settings", "ai_settings.cpp", "ImGui window", kSettings},
    {"Memory", "ai_memory_panel.cpp", "ImGui window", kSettings},
    {"Feedback Settings", "feedback_share_ui.cpp", "ImGui window", kSettings},
    {"Set Up This Computer", "setup_panel.cpp", "toolkit page", kSettings},
    {"Project Trust", "trust_dialog.cpp", "toolkit page, and a dialog on opening", kSettings},
    {"Documentation", "dialogs.cpp", "ImGui window", kHelp},
    {"Audio", "log_views.cpp", "toolkit view", "Log"},
    {"Validation report", "log_views.cpp", "toolkit view", "Log"},
    {"AI reviews", "ai_panel_view.cpp", "toolkit view", "AI Assistant"},
    {"Play on phone", "phone_panel.cpp", "ImGui window", "Devices"},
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

// How many times each file calls ImGui::Begin: the windows above, the notices, the one-asset tickets of Engine Feedback,
// the time bar, the shell's panels. A new call is a window to put in the list.
const std::map<std::string, int> kBegins = {
    {"ai_memory_panel.cpp", 1},
    {"ai_settings.cpp", 1},
    {"dialogs.cpp", 4},  // the project dialog, Documentation, toasts, the update notice
    {"export_panel.cpp", 1},
    {"feedback_panel.cpp", 1},  // one ticket of Engine Feedback in a window of its own
    {"feedback_share_ui.cpp", 1},
    {"phone_panel.cpp", 1},
    {"play_sessions_panel.cpp", 1},
    {"shell.cpp", 1},         // Shell::begin_panel: every panel of the dock
    {"shell_editor.cpp", 1},  // the time bar of the viewport
};

}  // namespace

TEST_CASE("editor: docs/design/TOOLUI.md lists every panel and window as they are") {
    const std::filesystem::path sources = fs::path_from_utf8(FA_REPO_ROOT) / "tools/editor/src";
    std::map<std::string, int> begins;
    std::string all;
    for (const auto& entry : std::filesystem::directory_iterator(sources)) {
        const std::string name = fs::path_to_utf8(entry.path().filename());
        if (entry.path().extension() != ".cpp" || name.rfind("autotest", 0) == 0) continue;
        const std::string text = source_text(entry.path());
        for (std::size_t at = text.find("ImGui::Begin("); at != std::string::npos;
             at = text.find("ImGui::Begin(", at + 1))
            ++begins[name];
        all += text;
    }
    REQUIRE(all.size() > 100000);
    CHECK_MESSAGE(begins == kBegins, "a window of ImGui's came or went: update kLoose and kBegins here and the table");

    std::string table = "| Panel or window | Drawn today as | Its place |\n|---|---|---|\n";
    int kept = 0, joined = 0, toolkit = 0;
    const auto row = [&](std::string_view name, std::string_view today, std::string_view place) {
        table += "| " + std::string(name) + " | " + std::string(today) + " | " + std::string(place) + " |\n";
        if (name == "Settings") return;  // the window the Settings rows join: one of the places, counted below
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
        const bool imgui = all.find("begin_panel(\"" + std::string(panel.id) + "\"") != std::string::npos;
        row(panel.name, imgui ? "ImGui panel" : "toolkit panel", place->second);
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
