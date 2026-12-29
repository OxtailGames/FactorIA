// The editor drawn in other languages: with the pseudo-language nothing on screen is left unmarked but data, and the
// widgets are the same ones under the same ids.
#include <doctest.h>

#include <regex>
#include <set>
#include <string>
#include <string_view>

#include "editor_internal.h"
#include "editor_rig.h"
#include "shell.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::EditorRig;

namespace {

void speak(EditorRig& rig, const char* language) {
    rig.ed->interface_.language = language;
    rig.ed->apply_interface();
    rig.frames(4);
}

void open(EditorRig& rig, const std::string& panel) {
    rig.ed->open_panel(panel);
    rig.frames(8);
    for (int tries = 0; tries < 600 && !rig.busy().empty(); ++tries) rig.frame();
}

}  // namespace

TEST_CASE("language drawing: with the pseudo-language every text of every panel is marked, or is data") {
    EditorRig rig;
    rig.frames(8);
    speak(rig, "pseudo");
    REQUIRE(rig.ed->shell_->strings().language() == "pseudo");
    rig.ed->select(rig.ed->engine_->world().find("Box"));
    // Two words in a row: what a sentence or a label of the editor has, and a name, a number or a path does not.
    static const std::regex kWords(R"([A-Za-z]{2,}[,:;]? +[A-Za-z]{2,}|^[A-Z][a-z]{2,}[.:]?$)");
    // The project's own names, the engine's component names and platform names are shown as they are.
    static const std::set<std::string> kData = {"Android", "Box", "Linux", "Transform", "Web", "Windows"};
    std::set<std::string> unmarked;
    for (const ShellPanel& panel : shell_panels()) {
        open(rig, panel.id);
        for (const toolui::Node& node : rig.ui().nodes()) {
            if (!node.shown || node.rect.w <= 0 || node.rect.h <= 0) continue;
            // The engine's documentation and its log are data: both are written in English.
            const std::string_view id = node.id;
            if (id.find("/help/docs/") != std::string_view::npos || id.starts_with("editor/dock/panel/console/area/lines/"))
                continue;
            for (const std::string* said : {&node.name, &node.text, &node.tooltip, &node.reason}) {
                if (said->find('[') != std::string::npos || kData.contains(*said) || !std::regex_search(*said, kWords))
                    continue;
                unmarked.insert(std::string(panel.id) + ": " + said->substr(0, 90) + "  (" + std::string(node.id) + ")");
            }
        }
    }
    for (const std::string& line : unmarked) MESSAGE(line);
    CHECK(unmarked.empty());
}

TEST_CASE("language drawing: the widgets and their ids are the same in every language") {
    EditorRig rig;
    rig.frames(8);
    for (const ShellPanel& panel : shell_panels()) {
        CAPTURE(panel.id);
        open(rig, panel.id);
        const auto ids = [&] {
            std::set<std::string> out;
            for (const toolui::Node& node : rig.ui().nodes())
                if (node.shown) out.insert(std::string(node.id));
            return out;
        };
        speak(rig, "en");
        const std::set<std::string> english = ids();
        speak(rig, "es");
        const std::set<std::string> spanish = ids();
        for (const std::string& id : english) CHECK_MESSAGE(spanish.count(id) == 1, "only in English: " << id);
        for (const std::string& id : spanish) CHECK_MESSAGE(english.count(id) == 1, "only in Spanish: " << id);
    }
}
