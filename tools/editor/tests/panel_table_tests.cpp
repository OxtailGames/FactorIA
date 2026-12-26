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
#include "fa_test_paths.h"
#include "shell.h"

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
    {"viewport", kAlways},
    {"hierarchy", kAlways},
    {"inspector", kAlways},
    {"console", kAlways},
    {"project", kAlways},
    {"ai", kAlways},
    {"image", kWithFile},
    {"vector", kWithFile},
    {"sound", kWithFile},
    {"music", kWithFile},
    {"particle", kWithFile},
    {"graph", kWithFile},
    {"table", kWithFile},
    {"dialogue", kWithFile},
    {"modeler", kWithFile},
    {"voxel", kWithFile},
    {"level", kWithFile},
    {"animation", kWithFile},
    {"timeline", kWithFile},
    {"profiler", kPublish},
    {"devices", kPublish},
    {"terrainTool", "right panel, with the selection"},
    {"worldMap", "right panel, with the selection"},
    {"foliageTool", "right panel, with the selection"},
    {"tilemapTool", "right panel, with the selection"},
    {"levelGen", "right panel, with the selection"},
    {"splineTool", "right panel, with the selection"},
    {"softTool", "right panel, with the selection"},
    {"boneTools", "right panel, with the selection"},
    {"dressup", "right panel, with the selection"},
    {"scenePaint", "right panel, with the selection"},
    {"cells", "right panel, with the selection"},
    {"postFx", "right panel, with the selection"},
    {"vehicle", "right panel, with the selection"},
    {"sceneSettings", "right panel, on the level's name"},
    {"lightmap", "right panel, on the level's name"},
    {"graphics", kSettings},
    {"feedback", kHelp},
    {"audio", "Log"},
    {"modelCompare", "Model"},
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
    {"Interface settings", "shell_editor.cpp", "toolkit dialog", kSettings},
    {"Platform settings", "platform_settings_panel.cpp", "ImGui window", kSettings},
    {"AI Settings", "ai_settings.cpp", "ImGui window", kSettings},
    {"Memory", "ai_memory_panel.cpp", "ImGui window", kSettings},
    {"Feedback Settings", "feedback_share_ui.cpp", "ImGui window", kSettings},
    {"Set Up This Computer", "setup_panel.cpp", "ImGui window", kSettings},
    {"Project Trust", "trust_dialog.cpp", "ImGui dialog", kSettings},
    {"Documentation", "dialogs.cpp", "ImGui window", kHelp},
    {"Validation report", "dialogs.cpp", "ImGui window", "Log"},
    {"AI reviews", "ai_review.cpp", "ImGui window", "Play sessions"},
    {"Play on phone", "phone_panel.cpp", "ImGui window", "Devices"},
    {"Art check", "art_check_panel.cpp", "ImGui window", "Image"},
    {"Animation sheets", "anim3d_panel.cpp", "ImGui window", "Animation"},
    {"Review", "review_panel.cpp", "ImGui window", "AI Assistant"},
};

// How many times each file calls ImGui::Begin: the windows above, the notices, the one-asset tickets of Engine Feedback,
// the time bar, the shell's panels. A new call is a window to put in the list.
const std::map<std::string, int> kBegins = {
    {"ai_memory_panel.cpp", 1},
    {"ai_review.cpp", 1},
    {"ai_settings.cpp", 1},
    {"anim3d_panel.cpp", 1},
    {"art_check_panel.cpp", 1},
    {"dialogs.cpp", 5},  // the project dialog, Validation report, Documentation, toasts, the update notice
    {"export_panel.cpp", 1},
    {"feedback_panel.cpp", 1},  // one ticket of Engine Feedback in a window of its own
    {"feedback_share_ui.cpp", 1},
    {"phone_panel.cpp", 1},
    {"platform_settings_panel.cpp", 1},
    {"play_sessions_panel.cpp", 1},
    {"project_browser_panel.cpp", 1},  // a notice
    {"review_panel.cpp", 1},
    {"setup_panel.cpp", 1},
    {"shell.cpp", 1},         // Shell::begin_panel: every panel of the dock
    {"shell_editor.cpp", 1},  // the time bar of the viewport
    {"trust_dialog.cpp", 1},  // the notice while the project's code is looked at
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
