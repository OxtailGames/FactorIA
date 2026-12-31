// The editor's interface is one, on its own toolkit: the panels are the approved ones, none of its sources draws
// with Dear ImGui, and each panel opens in the editor's own frame, costs nothing once still and closes.
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <map>
#include <memory>
#include <random>
#include <set>
#include <sstream>
#include <string>
#include <string_view>
#include <thread>

#include "editor_internal.h"
#include "editor_rig.h"
#include "fa/core/fs.h"
#include "fa/core/notices.h"
#include "fa/platform/integrity.h"
#include "fa/runtime/engine.h"
#include "fa_test_paths.h"
#include "shell.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::EditorRig;
namespace stdfs = std::filesystem;

namespace {

// The approved panels, each with the id the dock keeps it by.
const std::map<std::string, std::string> kApproved = {
    {"Viewport", "viewport"},  {"Hierarchy", "hierarchy"},  {"Inspector", "inspector"},
    {"Files", "project"},      {"Log", "console"},          {"AI", "ai"},
    {"Image", "image"},        {"Vector", "vector"},        {"Sound", "sound"},
    {"Music", "music"},        {"Particles", "particle"},   {"Material Graph", "graph"},
    {"Table", "table"},        {"Dialogue", "dialogue"},    {"Model", "modeler"},
    {"Voxel", "voxel"},        {"Blockout", "level"},       {"Animation", "animation"},
    {"Cutscenes", "timeline"}, {"Performance", "profiler"}, {"Devices", "devices"},
    {"Reports", "reports"},    {"Export", "export"},        {"Settings", "settings"},
    {"Help", "feedback"},
};

}  // namespace

TEST_CASE("editor closing test: the panels are exactly the approved ones") {
    std::set<std::string> approved, registered;
    for (const auto& [name, id] : kApproved) approved.insert(id);
    for (const ShellPanel& panel : shell_panels()) registered.insert(panel.id);
    CHECK(approved.size() == 25);
    CHECK(registered == approved);
}

// The library the editor drew with is gone for good: nothing includes it, builds it, lists it or links it. (The words
// looked for are split or written backwards, so that this file and its binary do not say them.)
TEST_CASE("editor closing test: no source, build file, notice or binary has Dear ImGui") {
    const std::string_view words[] = {"Im"
                                      "Gui::",
                                      "Im"
                                      "DrawList",
                                      "Im"
                                      "Vec2",
                                      "Im"
                                      "Vec4",
                                      "Im"
                                      "GuiIO",
                                      "Im"
                                      "U32",
                                      "sokol_im"
                                      "gui",
                                      "sokol_gfx_im"
                                      "gui",
                                      "#include \"im"
                                      "gui",
                                      "#include <im"
                                      "gui"};
    const stdfs::path repo = fa::fs::path_from_utf8(FA_REPO_ROOT);
    const std::set<std::string> code = {".cpp", ".h", ".mm", ".m", ".c"};
    std::set<std::string> found;
    int read = 0;
    for (const char* folder : {"engine", "tools"}) {
        for (const auto& entry : stdfs::recursive_directory_iterator(repo / folder)) {
            if (!entry.is_regular_file() || !code.contains(fa::fs::path_to_utf8(entry.path().extension()))) continue;
            std::ifstream in(entry.path(), std::ios::binary);
            const std::string text{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
            ++read;
            for (std::size_t from = 0; from < text.size();) {
                std::size_t to = text.find('\n', from);
                if (to == std::string::npos) to = text.size();
                std::string_view line(text.data() + from, to - from);
                line = line.substr(0, line.find("//"));  // a comment may tell how it was
                for (const std::string_view word : words)
                    if (line.find(word) != std::string_view::npos)
                        found.insert(fa::fs::path_to_utf8(entry.path().lexically_relative(repo)));
                from = to + 1;
            }
        }
    }
    CHECK(read > 900);
    CHECK(found == std::set<std::string>{});

    CHECK_FALSE(stdfs::exists(repo / "external/im"
                                     "gui"));
    const auto lower = [](std::string text) {
        for (char& c : text)
            if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
        return text;
    };
    const std::string name = std::string("im") + "gui";
    for (const char* file :
         {"CMakeLists.txt", "external/CMakeLists.txt", "tools/editor/CMakeLists.txt", "tools/toolui/CMakeLists.txt"}) {
        CAPTURE(file);
        std::ifstream in(repo / file, std::ios::binary);
        std::string line;
        int lines = 0;
        for (; std::getline(in, line); ++lines)
            CHECK(lower(line.substr(0, line.find('#'))).find(name) == std::string::npos);
        CHECK(lines > 10);
    }
    for (const ThirdPartyComponent& c : third_party_components())
        CHECK(lower(c.name + " " + c.url).find(name) == std::string::npos);

    // This program links the whole editor: none of the library's names or texts is in it.
    std::ifstream in(running_executable_path(), std::ios::binary);
    std::ostringstream bytes;
    bytes << in.rdbuf();
    const std::string binary = bytes.str();
    CAPTURE(fa::fs::path_to_utf8(running_executable_path()));
    REQUIRE(binary.size() > 1024 * 1024);
    const auto has = [&](std::string backwards) {
        std::reverse(backwards.begin(), backwards.end());
        return binary.find(backwards) != std::string::npos;
    };
    const char* volatile marker = "the closing test finds this text of its own";  // volatile: it has to be in the file
    CHECK(has(std::string(std::string_view(marker).rbegin(), std::string_view(marker).rend())));
    CHECK_FALSE(has("txt.gol_iugmi"));  // the library's log file
    CHECK_FALSE(has("iuGmI5N"));        // its symbols, as GCC and Clang name them
    CHECK_FALSE(has("@@iuGmI@"));       // and as MSVC does
}

TEST_CASE("editor closing test: every panel opens, costs no frame once still, and closes") {
    EditorRig rig;
    rig.frames(8);
    REQUIRE(rig.ed->shell_);
    for (std::size_t i = 0; i < kShellPanels; ++i) {
        const ShellPanel& panel = shell_panels()[i];
        const std::string id = panel.id;
        CAPTURE(id);
        rig.ed->open_panel(id);
        rig.frames(8);
        CHECK(rig.ed->shell_->layout().contains(id));
        CHECK(rig.ed->shell_->shown(id));
        // Its body has something in it: a panel that draws nothing would be still too.
        const std::string body = "editor/dock/panel/" + id;
        bool drawn = false;
        for (const toolui::Node& n : rig.ui().nodes())
            drawn =
                drawn || (n.shown && n.rect.w > 0 && n.rect.h > 0 && std::string_view(n.id).starts_with(body + "/"));
        CHECK(drawn);
        // Whatever it loads when it opens may take a while; then it is still.
        std::string busy = rig.busy();
        for (int tries = 0; tries < 5000 && !busy.empty(); ++tries) {
            rig.frame();
            // The frames' clock runs ahead of the disk's: a file being written gets real time to end.
            if (tries > 200) std::this_thread::sleep_for(std::chrono::milliseconds(1));
            busy = rig.busy();
        }
        CHECK(busy == "");
        if (i == 0) continue;  // the scene's view does not close
        *rig.ed->panel_flags()[i] = false;
        rig.frames(4);
        CHECK_FALSE(rig.ed->shell_->layout().contains(id));
        CHECK_FALSE(rig.ed->shell_->shown(id));
    }
}
