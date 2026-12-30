// The field at the bottom: the search of quick_search.h with 100,000 names, and quick_field.h opened, picked from, left
// with Escape and asked with events, as a person does it.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "editor_strings.h"
#include "interface_settings.h"
#include "quick_field.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::editor::QuickFile;
using fa::editor::QuickFiles;
using fa::editor::QuickHit;
using fa::editor::QuickKind;
using fa::editor::QuickPick;
using fa::editor::QuickSearch;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

stdfs::path fresh_folder(const char* name) {
    const stdfs::path dir = stdfs::temp_directory_path() / name;
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    return dir;
}

void touch(const stdfs::path& file) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file) << "x";
}

std::vector<std::uint64_t> numbers(std::size_t count) {
    std::vector<std::uint64_t> ids(count);
    for (std::size_t i = 0; i < count; ++i) ids[i] = i + 1;
    return ids;
}

int finish(QuickSearch& search, const QuickSearch::NameOf& name_of) {
    int steps = 1;
    while (search.step(name_of) && steps < 1000) ++steps;
    return steps;
}

struct Window {
    stdfs::path dir;
    fa::editor::Shell shell;
    fa::editor::QuickField field;
    fa::editor::QuickFieldHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<QuickPick> picks;
    std::vector<std::string> names{"Player", "Enemy", "Lamp\nline two"};
    std::uint64_t sceneKey = 1;
    double time = 0.0;
    bool elsewhereGone = false;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    explicit Window(const char* name) : dir(fresh_folder(name)), shell(dir / "layout.json", dir / "missing.ini", {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        touch(dir / "project" / "assets" / "player.png");
        touch(dir / "project" / "scripts" / "player.js");
        touch(dir / "project" / "build" / "player.tmp");  // not part of the project
        host.fixed = [] {
            std::vector<fa::editor::QuickFixed> out(3);
            out[0] = {QuickKind::Panel, "console", "Console", "", "", true, ""};
            out[1] = {QuickKind::Action, "edit/undo", "Undo", "", "Ctrl+Z", false, "Nothing to undo"};
            out[2] = {QuickKind::Action, "file/save", "Save", "", "Ctrl+S", true, ""};
            return out;
        };
        host.objectsKey = [this] { return sceneKey; };
        host.objects = [this] { return numbers(names.size()); };
        host.nameOf = [this](std::uint64_t id) { return id >= 1 && id <= names.size() ? names[id - 1] : ""; };
        host.root = dir / "project";
        host.shortcut = "Ctrl+K";
        frame();
        frame();
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc space;
        space.layout.grow = 1.0f;
        ui.open("space", space);
        toolui::ButtonProps other;
        other.name = toolui::literal_text("Elsewhere");
        if (!elsewhereGone) toolui::button(ui, "elsewhere", other);
        ui.close();
        toolui::NodeDesc row;
        row.kind = "status";
        row.layout.direction = toolui::Direction::Row;
        row.layout.height = 30.0f;
        row.layout.shrink = 0.0f;
        ui.open("status", row);
        toolui::Layout layout;
        layout.width = 440.0f;
        QuickPick pick = field.declare(ui, host, layout);
        if (pick.kind != QuickPick::Kind::None) picks.push_back(std::move(pick));
        ui.close();
        shell.end(flags);
    }
    // Enough frames for a search over a handful of names.
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void open() {
        field.focus();
        frame();
        field.finish_walk();
        settle();
    }
    void type(const char* text) { send(InputEvent::typed(text, time)); }
    void press(UiKey key) {
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key));
    }
    void click(const toolui::Node& node) {
        time += 1.0;
        const float x = node.rect.x + node.rect.w * 0.5f, y = node.rect.y + node.rect.h * 0.5f;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time, toolui::PointerButton::Primary));
    }
    const toolui::Node* row(const std::string& name) {
        const auto found = shell.ui().find(toolui::Role::ListItem, name);
        return found.empty() ? nullptr : found.front();
    }
    const toolui::Node* input() { return shell.ui().find("editor/status/ask"); }
};

}  // namespace

TEST_CASE("the editor's field: 100,000 names are indexed and searched in slices, and another text starts again") {
    QuickSearch search;
    std::size_t asked = 0;
    const QuickSearch::NameOf name_of = [&asked](std::uint64_t id) {
        ++asked;
        return id == 100'000 ? std::string("Needle in the hay") : "thing " + std::to_string(id);
    };
    CHECK(search.wants_objects(1, 0.0));
    search.set_objects(1, numbers(100'000));
    CHECK_FALSE(search.wants_objects(2, 9.0));  // the one being made is finished first
    std::size_t last = 0;
    int steps = 0;
    while (search.step(name_of)) {
        CHECK(asked - last <= QuickSearch::kIndexSlice);
        last = asked;
        REQUIRE(++steps < 100);
    }
    CHECK(search.objects().size() == 100'000);
    CHECK_FALSE(search.wants_objects(1, 9.0));
    CHECK_FALSE(search.wants_objects(2, 0.4));  // not sooner than half a second after the last
    CHECK(search.wants_objects(2, 0.5));

    QuickFiles files;
    for (int i = 0; i < 50'000; ++i) {
        QuickFile file = fa::editor::quick_file("assets/sprites/sprite" + std::to_string(i) + ".png");
        files.at.emplace(file.path, files.list.size());
        files.list.push_back(std::move(file));
    }
    search.set_files(std::move(files));

    search.set_query("needle");
    std::uint64_t looked = search.looked();
    steps = 1;
    while (search.step(name_of)) {
        CHECK(search.looked() - looked <= QuickSearch::kSearchSlice);
        looked = search.looked();
        REQUIRE(++steps < 100);
    }
    CHECK(steps >= 15);  // 150,000 names
    REQUIRE(search.hits().size() == 1);
    CHECK(search.hits()[0].kind == QuickKind::Object);
    CHECK(search.object(search.hits()[0]).id == 100'000);

    // A text that changes half way gives up the search: the new one looks at everything once.
    search.set_query("thing");
    (void)search.step(name_of);
    looked = search.looked();
    search.set_query("sprite4999");
    finish(search, name_of);
    CHECK(search.looked() - looked == 150'000);
    CHECK_FALSE(search.hits().empty());
    CHECK(search.hits().size() <= QuickSearch::kPerKind);
    CHECK(search.hits()[0].kind == QuickKind::File);
    CHECK(search.file(search.hits()[0]).path == "assets/sprites/sprite4999.png");

    // A file that goes is no longer found, one that comes is; what is not part of the project is not listed.
    search.change_file("assets/sprites/sprite4999.png", false);
    finish(search, name_of);
    for (const QuickHit& hit : search.hits()) CHECK(search.file(hit).path != "assets/sprites/sprite4999.png");
    search.change_file("assets/fresh_needle.png", true);
    search.change_file("build/needle.o", true);
    search.change_file("assets/.needle", true);
    search.set_query("needle");
    finish(search, name_of);
    CHECK(search.hits().size() == 2);
}

TEST_CASE("the editor's field: a scene that changes in every frame still answers, and the work is bounded") {
    QuickSearch search;
    std::size_t asked = 0, indexes = 0;
    const QuickSearch::NameOf name_of = [&asked](std::uint64_t id) {
        ++asked;
        return id == 100'000 ? std::string("Needle in the hay") : "thing " + std::to_string(id);
    };
    QuickFiles files;
    for (int i = 0; i < 50'000; ++i) {
        QuickFile file = fa::editor::quick_file(i == 7 ? std::string("assets/needle.png")
                                                       : "assets/sprite" + std::to_string(i) + ".png");
        files.at.emplace(file.path, files.list.size());
        files.list.push_back(std::move(file));
    }
    search.set_files(std::move(files));
    search.set_query("needle");
    const auto found = [&search](QuickKind kind) {
        return std::any_of(search.hits().begin(), search.hits().end(),
                           [kind](const QuickHit& hit) { return hit.kind == kind; });
    };

    // Four seconds at 60 frames each, and another state of the scene in each frame.
    int firstFile = -1, firstObject = -1;
    for (int frame = 0; frame < 240; ++frame) {
        const double now = frame / 60.0;
        const std::uint64_t key = std::uint64_t(frame) + 1;
        if (search.wants_objects(key, now)) {
            search.set_objects(key, numbers(100'000), now);
            ++indexes;
        }
        const std::uint64_t looked = search.looked();
        const std::size_t before = asked;
        (void)search.step(name_of, now);
        CHECK(search.looked() - looked <= QuickSearch::kSearchSlice);
        CHECK(asked - before <= QuickSearch::kIndexSlice);
        if (firstFile < 0 && found(QuickKind::File)) firstFile = frame;
        if (firstObject < 0 && found(QuickKind::Object)) firstObject = frame;
        if (firstFile >= 0) CHECK(found(QuickKind::File));  // what was found does not blink
        if (firstObject >= 0) CHECK(found(QuickKind::Object));
    }
    CHECK(firstFile >= 0);
    CHECK(firstFile < 10);  // the files do not wait for the objects
    CHECK(firstObject >= 0);
    CHECK(firstObject < 45);
    CHECK(indexes >= 4);
    CHECK(indexes <= 8);  // at the most two a second
}

TEST_CASE("the editor's field: files that keep changing start one pass at a time, and never cut the one under way") {
    QuickSearch search;
    const QuickSearch::NameOf name_of = [](std::uint64_t) { return std::string(); };
    QuickFiles files;
    for (int i = 0; i < 150'000; ++i) {
        QuickFile file = fa::editor::quick_file("assets/sprite" + std::to_string(i) + ".png");
        files.at.emplace(file.path, files.list.size());
        files.list.push_back(std::move(file));
    }
    search.set_files(std::move(files));
    search.set_query("sprite149999");
    const std::uint64_t start = search.looked();
    int whole = -1;
    for (int frame = 0; frame < 60; ++frame) {
        // A batch in each frame, one of them taking away what the pass has not reached yet.
        for (int i = 0; i < 20; ++i)
            search.change_file("assets/new" + std::to_string(frame) + "_" + std::to_string(i) + ".png", true);
        search.change_file("assets/sprite" + std::to_string(frame) + ".png", false);
        if (!search.step(name_of, frame / 60.0) && whole < 0) whole = frame;
    }
    CHECK(whole >= 0);
    CHECK(whole < 20);  // 150,000 names: 15 slices
    // In one second, the first pass and two more.
    CHECK(search.looked() - start <= 3 * 152'000);
    REQUIRE(search.hits().size() == 1);
    CHECK(search.file(search.hits()[0]).path == "assets/sprite149999.png");
    search.change_file("assets/sprite149999.png", false);
    CHECK(search.hits().empty());
}

TEST_CASE("the editor's field: a long name is one line, cut between characters") {
    CHECK(fa::editor::one_line("a\nb\tc") == "a b c");
    CHECK(fa::editor::one_line("\xC3\xA9\xC3\xA9\xC3\xA9", 3) == "\xC3\xA9");
    const std::string cut = fa::editor::one_line(std::string(100'000, 'x'));
    CHECK(cut.size() <= fa::editor::kMaxQuickNameBytes);
}

TEST_CASE("the editor's field: nothing is kept until it is used, then it finds and picks with the keys") {
    Window window("fa_quick_field_pick");
    CHECK_FALSE(window.field.used());
    REQUIRE(window.input());

    window.open();
    CHECK(window.field.used());
    CHECK(window.field.focused(window.shell.ui()));
    window.type("pla");
    REQUIRE(window.row("Player"));
    CHECK(window.row("player.png  assets"));
    CHECK(window.row("player.js  scripts"));
    CHECK_FALSE(window.row("player.tmp  build"));
    CHECK(window.row("Ask the AI Assistant: pla"));
    CHECK_FALSE(window.row("Console"));
    // The list opens upwards from the bottom of the window and stays inside it.
    const toolui::Node* first = window.row("Player");
    CHECK(first->rect.y >= 0.0f);
    CHECK(first->rect.y + first->rect.h <= window.input()->rect.y + 0.5f);

    window.press(UiKey::Enter);
    REQUIRE(window.picks.size() == 1);
    CHECK(window.picks[0].kind == QuickPick::Kind::Object);
    CHECK(window.picks[0].object == 1);
    CHECK_FALSE(window.field.focused(window.shell.ui()));
    CHECK_FALSE(window.row("Player"));
    CHECK(window.field.search()->query().empty());

    // A name with a line break is shown in one line.
    window.open();
    window.type("lamp");
    CHECK(window.row("Lamp line two"));
}

TEST_CASE("the editor's field: a click opens it, an action that is off can be chosen, Escape gives the keys back") {
    Window window("fa_quick_field_escape");
    const toolui::Node* elsewhere = window.shell.ui().find("editor/space/elsewhere");
    REQUIRE(elsewhere);
    window.shell.ui().set_focus("editor/space/elsewhere");
    window.settle();
    const std::string before = window.shell.ui().focus();
    CHECK(before == "editor/space/elsewhere");

    window.click(*window.input());
    CHECK(window.field.focused(window.shell.ui()));
    window.field.finish_walk();
    window.type("undo");
    const toolui::Node* row = window.row("Undo");
    REQUIRE(row);
    window.field.escape(window.shell.ui());
    window.settle();
    CHECK(window.shell.ui().focus() == before);
    CHECK_FALSE(window.row("Undo"));
    CHECK(window.picks.empty());

    window.open();
    CHECK_FALSE(window.row("Undo"));  // it starts empty again
    window.type("undo");
    window.press(UiKey::Enter);
    REQUIRE(window.picks.size() == 1);
    CHECK(window.picks[0].kind == QuickPick::Kind::Action);
    CHECK(window.picks[0].value == "edit/undo");
}

TEST_CASE("the editor's field: Escape and a pick let the keyboard go when what had it is gone") {
    Window window("fa_quick_field_gone");
    toolui::Ui& ui = window.shell.ui();
    for (const bool pick : {false, true}) {
        window.elsewhereGone = false;
        window.settle();
        ui.set_focus("editor/space/elsewhere");
        window.settle();
        window.open();
        CHECK(window.field.focused(ui));
        window.elsewhereGone = true;
        window.settle();
        if (pick) {
            window.type("undo");
            window.press(UiKey::Enter);
            CHECK(window.picks.size() == 1);
        } else {
            window.field.escape(ui);
            window.settle();
        }
        CHECK_FALSE(window.field.focused(ui));
    }
}

TEST_CASE("the editor's field: once closed it asks for no frame") {
    Window window("fa_quick_field_still");
    window.shell.ui().set_focus("editor/space/elsewhere");
    window.settle();
    window.open();
    window.type("player");
    REQUIRE(window.row("Player"));
    toolui::Ui& ui = window.shell.ui();
    window.field.escape(ui);
    window.settle();
    CHECK_FALSE(window.row("Player"));
    // Long after: nothing to build or draw, and no time to wake up at.
    const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(Window::kWidth), int(Window::kHeight), 1.0f});
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
}

TEST_CASE("the editor's field: what finds nothing is asked of the AI Assistant") {
    Window window("fa_quick_field_ask");
    window.open();
    window.type("make it rain at night");
    REQUIRE(window.row("Ask the AI Assistant: make it rain at night"));
    window.press(UiKey::Enter);
    REQUIRE(window.picks.size() == 1);
    CHECK(window.picks[0].kind == QuickPick::Kind::Ask);
    CHECK(window.picks[0].value == "make it rain at night");

    // A panel is picked by the pointer.
    window.open();
    window.type("cons");
    const toolui::Node* console = window.row("Console");
    REQUIRE(console);
    window.click(*console);
    REQUIRE(window.picks.size() == 2);
    CHECK(window.picks[1].kind == QuickPick::Kind::Panel);
    CHECK(window.picks[1].value == "console");
}

TEST_CASE("the editor's interface settings: a wrong value in the file goes to its default and is named") {
    std::vector<std::string> warnings;
    const fa::editor::InterfaceSettings read = fa::editor::read_interface_settings(
        fa::Json{{"theme", "light"}, {"buttonNames", "yes"}, {"reduceMotion", true}}, warnings);
    const fa::editor::InterfaceSettings defaults;
    CHECK(read.theme == defaults.theme);  // the person's, not the project's
    CHECK(read.buttonNames == defaults.buttonNames);
    CHECK(read.reduceMotion);
    REQUIRE(warnings.size() == 1);
    CHECK(warnings[0].find("/settings/buttonNames") != std::string::npos);

    warnings.clear();
    const fa::editor::InterfaceSettings back =
        fa::editor::read_interface_settings(fa::editor::interface_settings_json(read), warnings);
    CHECK(back == read);
    CHECK(warnings.empty());
}

TEST_CASE("the editor's theme and scale are the person's: one file for every project, wrong values named") {
    const stdfs::path dir = fresh_folder("fa_person_settings");
    const stdfs::path file = dir / "user" / fa::editor::kPersonSettingsFile;
    std::vector<std::string> warnings;
    fa::editor::InterfaceSettings settings;
    fa::editor::read_person_settings(file, settings, warnings);
    CHECK(settings == fa::editor::InterfaceSettings{});  // no file: nothing to say
    CHECK(warnings.empty());

    settings.theme = fa::editor::ThemeChoice::Light;
    settings.scale = 1.5;
    REQUIRE(fa::editor::write_person_settings(file, settings).ok());
    fa::editor::InterfaceSettings other;
    other.buttonNames = false;  // what a project says stays
    fa::editor::read_person_settings(file, other, warnings);
    CHECK(other.theme == fa::editor::ThemeChoice::Light);
    CHECK(other.scale == 1.5);
    CHECK_FALSE(other.buttonNames);
    CHECK(warnings.empty());

    // Two editors: the second one changes its scale only, and the theme the first one has just saved stays.
    fa::editor::InterfaceSettings second = other, secondWas = other;
    settings.theme = fa::editor::ThemeChoice::Dark;
    REQUIRE(fa::editor::write_person_settings(file, settings).ok());
    second.scale = 0.75;
    REQUIRE(fa::editor::write_person_settings(file, second, &secondWas).ok());
    fa::editor::InterfaceSettings both;
    fa::editor::read_person_settings(file, both, warnings);
    CHECK(both.theme == fa::editor::ThemeChoice::Dark);
    CHECK(both.scale == 0.75);

    std::ofstream(file) << R"({"theme": "purple", "uiScale": 1e99, "later": 1})";
    fa::editor::InterfaceSettings read;
    fa::editor::read_person_settings(file, read, warnings);
    CHECK(read == fa::editor::InterfaceSettings{});
    REQUIRE(warnings.size() == 2);
    CHECK(warnings[0].find("/theme") != std::string::npos);
    CHECK(warnings[1].find("/uiScale") != std::string::npos);
    REQUIRE(fa::editor::write_person_settings(file, read).ok());
    std::ifstream in(file);
    const std::string written((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    CHECK(written.find("\"later\"") != std::string::npos);  // what else the file holds stays

    warnings.clear();
    std::ofstream(file) << "not json";
    fa::editor::read_person_settings(file, read, warnings);
    CHECK(warnings.size() == 1);
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
