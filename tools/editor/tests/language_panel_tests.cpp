// The editor drawn in other languages: with the pseudo-language nothing on screen is left unmarked but data, and the
// widgets are the same ones under the same ids.
#include <array>
#include <doctest.h>

#include <chrono>
#include <map>
#include <regex>
#include <set>
#include <string>
#include <string_view>
#include <thread>

#include "editor_internal.h"
#include "editor_rig.h"
#include "settings_window.h"
#include "shell.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::EditorRig;

namespace {

void speak(EditorRig& rig, const char* language) {
    rig.ed->interface_.language = language;
    rig.ed->autotestLanguage_ = language;  // a shell built again (the start screen) speaks it too
    rig.ed->apply_interface();
    rig.frames(4);
}

void open(EditorRig& rig, const std::string& panel) {
    rig.ed->open_panel(panel);
    rig.frames(8);
    for (int tries = 0; tries < 5000 && !rig.busy().empty(); ++tries) {
        rig.frame();
        if (tries > 200) std::this_thread::sleep_for(std::chrono::milliseconds(1));  // a file being written
    }
}

}  // namespace

namespace {

// The texts of the editor on screen that the pseudo-language did not mark, so no key says them.
void find_unmarked(EditorRig& rig, const std::string& where, std::set<std::string>& unmarked) {
    // Two words in a row: what a sentence or a label of the editor has, and a name, a number or a path does not.
    static const std::regex kWords(R"([A-Za-z]{2,}[,:;]? +[A-Za-z]{2,}|^[A-Z][a-z]{2,}[.:]?$)");
    // The project's own names, the engine's component names, platform and key names are shown as they are.
    static const std::set<std::string> kData = {"Android", "Box", "Delete", "Linux", "Transform", "Web", "Windows"};
    // What the engine or the tools say in English, shown as they say it: the setup doctor, the documentation of the
    // fields of a command, what a toolchain or a build lacks, the frame generation report, an example of a value, the
    // providers of the AI with what each of their modes allows, and the groups of its roles.
    static const std::array<std::string_view, 14> kEngine = {"/page:setup/row:setup.",
                                                             "/page:graphics/row:graphics.rt",
                                                             "/page:graphics/row:graphics.pt",
                                                             "/page:graphics/frameGenLine",
                                                             "/toolWarning:",
                                                             "/setupWhy:",
                                                             "/row:android.found/",
                                                             "/page:feedback/unavailable",
                                                             "/row:linux.categories/",
                                                             "/page:agents/claude-code/mode",
                                                             "/page:agents/claude-code/provider",
                                                             "/page:agents/codex/mode",
                                                             "/page:agents/codex/provider",
                                                             "/page:roles/group"};
    for (const toolui::Node& node : rig.ui().nodes()) {
        if (!node.shown || node.rect.w <= 0 || node.rect.h <= 0) continue;
        // The engine's documentation and its log are data: both are written in English.
        const std::string_view id = node.id;
        if (id.find("/help/docs/") != std::string_view::npos ||
            id.starts_with("editor/dock/panel/console/area/lines/") ||
            std::ranges::any_of(kEngine,
                                [&](std::string_view part) { return id.find(part) != std::string_view::npos; }))
            continue;
        for (const std::string* said : {&node.name, &node.text, &node.tooltip, &node.reason}) {
            if (said->find('[') != std::string::npos || kData.contains(*said) || !std::regex_search(*said, kWords))
                continue;
            unmarked.insert(where + ": " + said->substr(0, 90) + "  (" + std::string(node.id) + ")");
        }
    }
}

}  // namespace

TEST_CASE("language drawing: with the pseudo-language every text of every panel is marked, or is data") {
    EditorRig rig;
    rig.frames(8);
    speak(rig, "pseudo");
    REQUIRE(rig.ed->shell_->strings().language() == "pseudo");
    rig.ed->select(rig.ed->engine_->world().find("Box"));
    std::set<std::string> unmarked;
    for (const ShellPanel& panel : shell_panels()) {
        open(rig, panel.id);
        find_unmarked(rig, panel.id, unmarked);
    }
    for (const std::string& line : unmarked) MESSAGE(line);
    CHECK(unmarked.empty());
}

TEST_CASE("language drawing: what a right click opens, the questions and the start screen are marked too") {
    EditorRig rig;
    rig.frames(8);
    speak(rig, "pseudo");
    rig.ed->select(rig.ed->engine_->world().find("Box"));
    std::set<std::string> unmarked;
    int menus = 0;
    for (const ShellPanel& panel : shell_panels()) {
        open(rig, panel.id);
        // One place of each kind: the rows of a list differ only in their number.
        std::map<std::string, std::pair<float, float>> places;
        const std::string under = "editor/dock/panel/" + std::string(panel.id) + "/";
        for (const toolui::Node& node : rig.ui().nodes()) {
            if (!node.shown || node.rect.w <= 1 || node.rect.h <= 1 || !std::string_view(node.id).starts_with(under))
                continue;
            std::string kind(node.id);
            std::erase_if(kind, [](char c) { return c >= '0' && c <= '9'; });
            places.try_emplace(kind, node.rect.x + node.rect.w * 0.5f, node.rect.y + node.rect.h * 0.5f);
        }
        for (const auto& [kind, at] : places) {
            const auto send = [&](const toolui::InputEvent& event) {
                (void)rig.ui().feed(event);
                rig.frame();
            };
            const std::size_t before = rig.ui().nodes().size();
            send(toolui::InputEvent::move(at.first, at.second, rig.ed->time_));
            send(toolui::InputEvent::down(at.first, at.second, rig.ed->time_, toolui::PointerButton::Secondary));
            send(toolui::InputEvent::up(at.first, at.second, rig.ed->time_, toolui::PointerButton::Secondary));
            rig.frames(2);
            if (rig.ui().nodes().size() > before) {
                ++menus;
                find_unmarked(rig, std::string(panel.id) + " right click", unmarked);
            }
            send(toolui::InputEvent::key_down(toolui::UiKey::Escape, 0, rig.ed->time_));
            send(toolui::InputEvent::key_up(toolui::UiKey::Escape, 0));
        }
    }
    CHECK(menus > 10);
    for (const SettingsPage& page : settings_pages()) {
        rig.ed->open_settings(page.id);
        rig.frames(4);
        find_unmarked(rig, "settings " + std::string(page.id), unmarked);
    }
    rig.ed->showQuitDialog_ = true;
    rig.frames(4);
    find_unmarked(rig, "quit dialog", unmarked);
    rig.ed->showQuitDialog_ = false;
    rig.ed->showReloadConfirm_ = true;
    rig.frames(4);
    find_unmarked(rig, "reload dialog", unmarked);
    rig.ed->showReloadConfirm_ = false;
    rig.no_project();
    rig.frames(8);
    find_unmarked(rig, "start screen", unmarked);
    for (const std::string& line : unmarked) MESSAGE(line);
    CHECK(unmarked.empty());
}

TEST_CASE("language drawing: what was resolved and kept is resolved again when the language changes") {
    EditorRig rig;
    rig.frames(8);
    const auto send = [&](const toolui::InputEvent& event) {
        (void)rig.ui().feed(event);
        rig.frame();
    };
    // The settings search: the results are open, with their words, when the language changes.
    rig.ed->open_settings("");
    rig.frames(8);
    const toolui::Node* box = nullptr;
    for (const toolui::Node& node : rig.ui().nodes())
        if (node.shown && std::string_view(node.id).ends_with("/settings/search/box")) box = &node;
    REQUIRE(box);
    const float x = box->rect.x + box->rect.w * 0.5f, y = box->rect.y + box->rect.h * 0.5f;
    send(toolui::InputEvent::move(x, y, rig.ed->time_));
    send(toolui::InputEvent::down(x, y, rig.ed->time_, toolui::PointerButton::Primary));
    send(toolui::InputEvent::up(x, y, rig.ed->time_, toolui::PointerButton::Primary));
    send(toolui::InputEvent::typed("e"));
    rig.frames(4);
    const std::vector<toolui::menus::Item> before = rig.ed->view_items();
    speak(rig, "pseudo");
    std::set<std::string> unmarked;
    find_unmarked(rig, "settings search", unmarked);
    for (const std::string& line : unmarked) MESSAGE(line);
    CHECK(unmarked.empty());
    // The View menu's entries are kept between builds.
    const std::vector<toolui::menus::Item>& after = rig.ed->view_items();
    REQUIRE(after.size() == before.size());
    for (std::size_t i = 0; i < after.size(); ++i) {
        CAPTURE(before[i].label);
        if (!before[i].label.empty()) CHECK(after[i].label != before[i].label);
    }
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
        // What a program reads of them (editor.ui.list) stays in English.
        const auto names = [&] {
            std::map<std::string, std::string> out;
            for (const toolui::Node& node : rig.ui().nodes())
                if (node.shown)
                    out[std::string(node.id)] =
                        node.saidName.empty() ? node.name : rig.ui().strings().resolve_english(node.saidName);
            return out;
        };
        const std::map<std::string, std::string> read = names();
        speak(rig, "en");
        // (Menus are the exception: their entries are built as plain text, and their ids are what programs use.)
        for (const auto& [id, name] : names())
            if (!id.starts_with("editor/menubar/"))
                CHECK_MESSAGE((!read.count(id) || read.at(id) == name), id << ": " << name);
    }
}

namespace {

// Some ancestor scrolls sideways, so what is past its edge is reached by scrolling.
bool scrolls_sideways(const toolui::Ui& ui, const toolui::Node& node) {
    for (toolui::NodeIndex i = node.parent; i != toolui::kNoNode; i = ui.nodes()[i].parent)
        if (ui.nodes()[i].contentSize.x > ui.nodes()[i].rect.w + 1.0f) return true;
    return false;
}

Rect common(const Rect& a, const Rect& b) {
    const float x = std::max(a.x, b.x), y = std::max(a.y, b.y);
    return {x, y, std::max(0.0f, std::min(a.x + a.w, b.x + b.w) - x),
            std::max(0.0f, std::min(a.y + a.h, b.y + b.h) - y)};
}

struct Drawn {
    const toolui::Node* node;
    Rect seen;
};

// What is wrong with what is on screen: text over text, text cut with no ellipsis, a control past its panel's side.
void check_layout(EditorRig& rig, const std::string& where, std::set<std::string>& wrong) {
    const toolui::Ui& ui = rig.ui();
    std::vector<Drawn> texts;
    for (const toolui::Node& node : ui.nodes()) {
        if (!node.shown || node.rect.w <= 0 || node.rect.h <= 0 || node.placedAt || node.canvas) continue;
        const std::string id(node.id);
        const Rect seen = common(node.rect, node.clip);
        if (node.input.click && node.rect.h > 1 && seen.h > 0 && !scrolls_sideways(ui, node) &&
            node.rect.x + node.rect.w > node.clip.x + node.clip.w + 1.5f)
            wrong.insert(where + ": control past the edge  " + id);
        if (seen.w <= 1 || seen.h <= 1 || !node.textLayout || node.text.empty()) continue;
        if (node.role == toolui::Role::TextField) continue;
        texts.push_back({&node, seen});
        const bool elided = node.textLayout->elided();
        if (!elided && (node.textLayout->truncated() || node.textLayout->width() > node.rect.w + 1.5f))
            wrong.insert(where + ": cut with no ellipsis '" + node.text.substr(0, 40) + "'  " + id);
    }
    for (std::size_t i = 0; i < texts.size(); ++i)
        for (std::size_t j = i + 1; j < texts.size(); ++j) {
            if (texts[i].node->layer != texts[j].node->layer) continue;
            const Rect both = common(texts[i].seen, texts[j].seen);
            if (both.w > 2 && both.h > 2)
                wrong.insert(where + ": '" + texts[i].node->text.substr(0, 30) + "' over '" +
                             texts[j].node->text.substr(0, 30) + "'  " + std::string(texts[j].node->id));
        }
}

// The columns beside the scene, at the narrowest the editor is meant for.
void narrow_sides(EditorRig& rig) {
    auto& layout = rig.ed->shell_->layout();
    std::vector<std::pair<std::uint32_t, float>> sizes;
    const toolui::DockNode& root = layout.root();
    if (root.kind == toolui::DockNode::Kind::Row)
        for (const toolui::DockNode& child : root.children) sizes.push_back({child.id, 240.0f});
    if (!sizes.empty()) layout.set_sizes(sizes);
    rig.frames(4);
}

}  // namespace

TEST_CASE("language layout: with the pseudo-language nothing is drawn over, cut or pushed out") {
    struct Size {
        int width, height;
        bool narrow;
    };
    for (const Size size : {Size{1280, 800, false}, Size{1024, 642, false}, Size{1280, 800, true}}) {
        EditorRig rig;
        rig.width = size.width;
        rig.height = size.height;
        rig.frames(8);
        speak(rig, "pseudo");
        const std::string at =
            std::to_string(size.width) + "x" + std::to_string(size.height) + (size.narrow ? " narrow" : "");
        std::set<std::string> wrong;
        rig.ed->select(rig.ed->engine_->world().find("Box"));
        for (const ShellPanel& panel : shell_panels()) {
            open(rig, panel.id);
            if (size.narrow) narrow_sides(rig);
            check_layout(rig, at + " " + panel.id, wrong);
        }
        for (const SettingsPage& page : settings_pages()) {
            rig.ed->open_settings(page.id);
            rig.frames(4);
            if (size.narrow) narrow_sides(rig);
            check_layout(rig, at + " settings " + std::string(page.id), wrong);
        }
        rig.ed->showQuitDialog_ = true;
        rig.frames(4);
        check_layout(rig, at + " quit dialog", wrong);
        rig.ed->showQuitDialog_ = false;
        rig.ed->showReloadConfirm_ = true;
        rig.frames(4);
        check_layout(rig, at + " reload dialog", wrong);
        rig.ed->showReloadConfirm_ = false;
        rig.no_project();
        rig.frames(8);
        check_layout(rig, at + " start screen", wrong);
        for (const std::string& line : wrong) MESSAGE(line);
        CHECK(wrong.empty());
    }
}
