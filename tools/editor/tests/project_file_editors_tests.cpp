// A project's own file editors in the editor (project_file_editors.h): the kinds of file they add, a tab per file, the
// edits and their Undo, saving, the files that change outside, the questions before unsaved work goes, and who may
// write. No window: the editor's frames are run by hand. The document model is tools/common/tests/file_document_test.cpp.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <format>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "ai_runs.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/editor/agent_ui.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "fa_test_paths.h"
#include "file_kinds.h"
#include "settings_dock.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;
using fa::toolui::UiKey;

namespace {

namespace stdfs = std::filesystem;

using Files = std::vector<std::pair<std::string, std::string>>;  // path from the project -> text

void put(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

std::string content(const stdfs::path& file) {
    std::ifstream in(file, std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
}

constexpr int kWidth = 1200;
constexpr int kHeight = 800;

constexpr const char* kQuest = R"js(
export default {
  title: { en: "Quests", es: "Misiones" },
  kind: { endings: [".quest.json"], name: "Quest", badge: "QST", icon: "file" },
  new: { title: "New quest", steps: [] },
  schema: "schemas/quest.schema.json",
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "title", props: { text: "title: " + ctx.doc.title } },
      { kind: "text", id: "count", props: { text: "steps: " + ctx.doc.steps.length } },
      { kind: "button", id: "add", name: "Add step" },
      { kind: "button", id: "rename", name: "Rename" },
    ] };
  },
  on: {
    add(ev, ctx) { ctx.edit("/steps/-", { text: "step " + (ctx.doc.steps.length + 1) }); },
    rename(ev, ctx) { ctx.replace({ ...ctx.doc, title: ctx.doc.title + "!" }); },
  },
};
)js";

constexpr const char* kSchema = R"json({
  "type": "object",
  "required": ["title", "steps"],
  "properties": {
    "title": { "type": "string" },
    "reward": { "type": "integer", "minimum": 0 },
    "steps": { "type": "array", "items": { "type": "object", "properties": { "text": { "type": "string" } } } }
  }
}
)json";

constexpr const char* kOne = "{\n  \"title\": \"Wolves\",\n  \"steps\": []\n}\n";
constexpr const char* kTwo = "{\n  \"title\": \"Bread\",\n  \"steps\": []\n}\n";

Files quests() {
    return {{"tools/editors/quest.js", kQuest},
            {"schemas/quest.schema.json", kSchema},
            {"quests/a.quest.json", kOne},
            {"quests/b.quest.json", kTwo}};
}

const FileKind* kind_of_id(const FileKinds& kinds, const std::string& id) {
    for (const FileKind& k : kinds)
        if (k.id == id) return &k;
    return nullptr;
}

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    double clock = 1.0;

    explicit Rig(const Files& files, bool trusted = true) {
        dir = stdfs::temp_directory_path() / ("fa_editors_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put(dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Editors","id":"com.example.editors","mainScene":"scenes/main.scene.json"})");
        put(dir / "scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
        for (const auto& [path, text] : files) put(dir / fs::path_from_utf8(path), text);
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        register_fs_commands(ed->engine_->commands(), fs::path_to_utf8(dir));
        ed->openText_ = [](const std::string&) { return std::string(); };  // never a program of this machine
        ed->projectDir_ = fs::path_to_utf8(dir);
        ed->sync_scene_path();
        if (trusted) {
            REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
            ed->trustVerifiedDir_ = ed->projectDir_;
        }
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->projectWindows_ = std::make_unique<ProjectWindows>(*ed);
        settle();
    }
    ~Rig() {
        ed->aiRuns_.clear();
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    ProjectWindows& windows() { return *ed->projectWindows_; }

    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->projectWindows_->frame();
        ed->shell_->begin(kWidth, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->projectWindows_->declare_dialogs();
        (void)ed->projectWindows_->declare_close_ask();
        ed->shell_->end(flags);
        ed->projectWindows_->events();
        ed->queue_.pump([this](const std::string& name, const Json& args) { return ed->run_queued(name, args); }, 10.0);
    }
    // Until no file is being looked at and no script has anything left to run; the bound is far above what the threads
    // take.
    void settle() {
        for (int i = 0; i < 3; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!windows().idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        CHECK(windows().idle());
        for (int i = 0; i < 4; ++i) frame();
    }
    // What changed outside is looked at now.
    void reread() {
        windows().look_again();
        settle();
    }
    bool open(const std::string& path) {
        const bool opened = ed->open_project_file(path, file_type_of(*file_kinds(), path));
        settle();
        return opened;
    }

    const toolui::Node* node(const std::string& end) {
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with(end)) return &n;
        return nullptr;
    }
    std::string said(const std::string& end) {
        const toolui::Node* n = node(end);
        if (!n) return "(no node " + end + ")";
        if (!n->name.empty()) return std::string(n->name);
        return n->value.is_string() ? n->value.get<std::string>() : n->value.dump();
    }
    bool enabled(const std::string& end) {
        const toolui::Node* n = node(end);
        return n && n->enabled;
    }
    void send(const InputEvent& event) {
        (void)ui().feed(event);
        frame();
    }
    void press_at(Vec2 at) {
        clock += 2.0;
        send(InputEvent::move(at.x, at.y, clock));
        send(InputEvent::down(at.x, at.y, clock));
        send(InputEvent::up(at.x, at.y, clock + 0.05));
        settle();
    }
    void click(const std::string& end) {
        INFO(end);
        const toolui::Node* n = node(end);
        REQUIRE(n);
        press_at({n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f});
    }
    void key(UiKey k) {
        clock += 1.0;
        send(InputEvent::key_down(k, 0, clock));
        send(InputEvent::key_up(k, 0, clock + 0.05));
        settle();
    }
    // The close button of the tab of `file`.
    void close_tab_of(const std::string& file) {
        const std::string name = file.substr(file.rfind('/') + 1);
        const toolui::Node* tab = nullptr;
        for (const toolui::Node& n : ui().nodes())
            if (n.role == toolui::Role::Tab && std::string(n.name).find(name) != std::string::npos) tab = &n;
        REQUIRE_MESSAGE(tab, name);
        const std::string id = std::string(tab->id) + "/close";
        click(id);
    }
    const FileTab* tab(const std::string& file) { return windows().tab_of(file); }
    std::string on_disk(const std::string& file) { return content(dir / fs::path_from_utf8(file)); }
    Json doc_of(const std::string& file) {
        const FileTab* t = tab(file);
        return t ? t->document.doc() : Json();
    }
};

const std::string kA = "quests/a.quest.json";
const std::string kB = "quests/b.quest.json";

}  // namespace

TEST_CASE("file editors: a kind of file of the project, a tab per file, edit, undo and save") {
    Rig r(quests());
    const std::shared_ptr<const FileKinds> kinds = file_kinds();
    const FileKind* kind = kind_of_id(*kinds, "editor:quest");
    REQUIRE(kind);
    CHECK(kind->name == "Quest");
    CHECK(file_type_of(*file_kinds(), kA) == "quest");
    CHECK_FALSE(r.windows().runtime("editors/quest"));

    REQUIRE(r.open(kA));
    REQUIRE(r.tab(kA));
    CHECK(r.said("/win/root/title") == "title: Wolves");
    CHECK_FALSE(r.enabled("/doc/bar/save"));
    CHECK_FALSE(r.windows().has_unsaved(kA));

    r.click("/win/root/add");
    r.click("/win/root/add");
    CHECK(r.said("/win/root/count") == "steps: 2");
    CHECK(r.windows().has_unsaved(kA));
    CHECK(r.enabled("/doc/bar/save"));
    CHECK(r.on_disk(kA) == kOne);  // nothing is written before Save
    CHECK_FALSE(r.ed->wakes_.asked("project windows"));

    r.ed->undo();  // the tab has the keyboard: its own Undo, not the scene's
    r.settle();
    CHECK(r.said("/win/root/count") == "steps: 1");
    r.ed->redo();
    r.settle();
    CHECK(r.said("/win/root/count") == "steps: 2");

    r.ed->save_focused_document();
    r.settle();
    CHECK(r.on_disk(kA) ==
          "{\n  \"title\": \"Wolves\",\n  \"steps\": [\n    {\n      \"text\": \"step 1\"\n    },\n    {\n      "
          "\"text\": \"step 2\"\n    }\n  ]\n}\n");
    CHECK_FALSE(r.windows().has_unsaved(kA));

    // A second file is a second tab, with its own document and its own Undo.
    REQUIRE(r.open(kB));
    CHECK(r.said("/win/root/title") == "title: Bread");
    r.click("/win/root/rename");
    CHECK(r.doc_of(kB)["title"] == "Bread!");
    CHECK(r.doc_of(kA)["steps"].size() == 2);
    CHECK(r.windows().dirty_tabs().size() == 1);
}

TEST_CASE("file editors: a number JavaScript does not hold is refused, and the document's own stay as they were") {
    const Files files{{"tools/editors/tally.js", R"js(export default {
  kind: { endings: [".tally.json"], name: "Tally" },
  view() {
    return { kind: "column", id: "root", children: ["rename", "nan", "endless", "large", "gone"].map(
      (id) => ({ kind: "button", id, name: id })) };
  },
  on: {
    rename(ev, ctx) { ctx.edit("/o", { ...ctx.doc.o, name: "b" }); },
    nan(ev, ctx) { ctx.edit("/n", 0 / 0); },
    endless(ev, ctx) { ctx.replace({ ...ctx.doc, o: { ...ctx.doc.o, list: [1, -Infinity] } }); },
    large(ev, ctx) { ctx.edit("/n", 2 ** 60); },
    gone(ev, ctx) { ctx.edit("/o/list", [ctx.doc.o.id]); },
  },
};
)js"},
                      {"a.tally.json", "{\n  \"n\": 1,\n  \"o\": {\n    \"id\": 9007199254740993,\n    "
                                       "\"rate\": 1.0,\n    \"name\": \"a\"\n  }\n}\n"}};
    Rig r(files);
    REQUIRE(r.open("a.tally.json"));
    r.click("/win/root/rename");
    CHECK(r.doc_of("a.tally.json")["o"]["name"] == "b");
    r.ed->save_focused_document();
    r.settle();
    const std::string saved = r.on_disk("a.tally.json");
    CHECK(saved.find("\"id\": 9007199254740993") != std::string::npos);
    CHECK(saved.find("\"rate\": 1.0") != std::string::npos);

    for (const auto& [button, said] : std::vector<std::pair<std::string, std::string>>{
             {"nan", "/n: NaN is not a JSON number"},
             {"endless", "/o/list/1: -Infinity is not a JSON number"},
             {"large", "/n: 1152921504606847000 is a whole number over 2^53"},
             {"gone", "/o/list/0: 9007199254740992 is a whole number over 2^53"}}) {
        INFO(button);
        r.click("/win/root/" + button);
        CHECK(r.said("/fault").find(said) != std::string::npos);
        CHECK_FALSE(r.windows().has_unsaved("a.tally.json"));
        r.click("/restart");
    }
}

TEST_CASE("file editors: the file keeps its byte order mark and its line ends") {
    Files files = quests();
    const std::string windowsText = "\xEF\xBB\xBF{\r\n\t\"title\": \"Wolves\",\r\n\t\"steps\": []\r\n}\r\n";
    files[2].second = windowsText;
    Rig r(files);
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");
    r.ed->save_focused_document();
    r.settle();
    CHECK(r.on_disk(kA) == "\xEF\xBB\xBF{\r\n\t\"title\": \"Wolves!\",\r\n\t\"steps\": []\r\n}\r\n");
}

TEST_CASE("file editors: a new file holds what the editor says") {
    Rig r(quests());
    const auto fresh = r.windows().new_files();
    REQUIRE(fresh.size() == 1);
    CHECK(fresh[0].first == "quest");
    CHECK(fresh[0].second == "Quest");
    CHECK(r.windows().create_file("quest", "quests") == "");
    r.settle();
    CHECK(r.on_disk("quests/quest.quest.json") == "{\n  \"title\": \"New quest\",\n  \"steps\": []\n}\n");
    CHECK(r.tab("quests/quest.quest.json"));
    CHECK(r.windows().create_file("quest", "quests") == "");
    CHECK(stdfs::exists(r.dir / "quests" / "quest_2.quest.json"));
    CHECK_FALSE(r.windows().create_file("quest", "../out").empty());
}

TEST_CASE("file editors: closing a tab with changes asks, and each answer does what it says") {
    Rig r(quests());
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");

    r.close_tab_of(kA);
    REQUIRE(r.node("/buttons/cancel"));
    r.click("/buttons/cancel");
    CHECK(r.tab(kA));
    CHECK(r.doc_of(kA)["title"] == "Wolves!");

    r.close_tab_of(kA);
    r.click("/buttons/discard");
    CHECK_FALSE(r.tab(kA));
    CHECK(r.on_disk(kA) == kOne);

    REQUIRE(r.open(kA));
    r.click("/win/root/rename");
    r.close_tab_of(kA);
    r.click("/buttons/save");
    CHECK_FALSE(r.tab(kA));
    CHECK(r.on_disk(kA).find("Wolves!") != std::string::npos);

    // Without changes it just closes.
    REQUIRE(r.open(kA));
    r.close_tab_of(kA);
    CHECK_FALSE(r.tab(kA));
}

TEST_CASE("file editors: choosing another editor leaves one tab for a file with changes, so no save undoes them") {
    Files files = quests();
    files.push_back({"tools/editors/zquest.js", kQuest});  // the second claimant of the same ending
    Rig r(files);
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");
    REQUIRE(r.tab(kA));
    CHECK(r.tab(kA)->name == "quest");

    CHECK(r.windows().choose("editors", ".quest.json", "zquest"));
    r.settle();
    const auto tabs_of_a = [&r] {
        int n = 0;
        for (const toolui::Node& node : r.ui().nodes())
            if (node.role == toolui::Role::Tab && std::string(node.name).find("a.quest.json") != std::string::npos) ++n;
        return n;
    };
    r.ed->toasts_.clear();
    REQUIRE(r.open(kA));
    // The tab with the changes is the one shown, and the person is told why it is not the chosen editor's.
    CHECK(tabs_of_a() == 1);
    CHECK(r.tab(kA)->name == "quest");
    CHECK(r.doc_of(kA)["title"] == "Wolves!");
    REQUIRE_FALSE(r.ed->toasts_.empty());
    CHECK(r.ed->english(r.ed->toasts_.back().text).find("unsaved changes") != std::string::npos);

    // Saved and closed, the file opens with the chosen one.
    r.close_tab_of(kA);
    r.click("/buttons/save");
    CHECK_FALSE(r.tab(kA));
    CHECK(r.on_disk(kA).find("Wolves!") != std::string::npos);
    REQUIRE(r.open(kA));
    CHECK(tabs_of_a() == 1);
    CHECK(r.tab(kA)->name == "zquest");

    // A tab saved after the choice, and still open, gives way too.
    r.click("/win/root/rename");
    CHECK(r.windows().choose("editors", ".quest.json", "quest"));
    r.settle();
    CHECK(r.windows().save_focused());
    r.settle();
    CHECK(r.tab(kA)->name == "zquest");
    REQUIRE(r.open(kA));
    CHECK(tabs_of_a() == 1);
    CHECK(r.tab(kA)->name == "quest");
    CHECK(r.doc_of(kA)["title"] == "Wolves!!");
}

TEST_CASE("file editors: quitting with two files unsaved names both, and Save all writes both") {
    Rig r(quests());
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");
    REQUIRE(r.open(kB));
    r.click("/win/root/rename");
    const std::vector<UnsavedThing> things = r.ed->unsaved_things();
    REQUIRE(things.size() == 2);
    CHECK((things[0].what + things[1].what).find(kA) != std::string::npos);
    CHECK((things[0].what + things[1].what).find(kB) != std::string::npos);
    std::string failed;
    CHECK(r.ed->save_all_unsaved(&failed));
    CHECK(failed == "");
    CHECK(r.on_disk(kA).find("Wolves!") != std::string::npos);
    CHECK(r.on_disk(kB).find("Bread!") != std::string::npos);
    CHECK(r.ed->unsaved_things().empty());
}

TEST_CASE("file editors: a file changed outside is read again, or asked about when there are changes") {
    Rig r(quests());
    REQUIRE(r.open(kA));
    put(r.dir / "quests" / "a.quest.json", "{\n  \"title\": \"Owls\",\n  \"steps\": []\n}\n");
    r.reread();
    CHECK(r.said("/win/root/title") == "title: Owls");
    CHECK_FALSE(r.windows().has_unsaved(kA));

    r.click("/win/root/rename");
    put(r.dir / "quests" / "a.quest.json", "{\n  \"title\": \"Foxes\",\n  \"steps\": []\n}\n");
    r.reread();
    REQUIRE(r.node("/doc/conflict/theirs"));
    CHECK(r.said("/win/root/title") == "title: Owls!");
    r.click("/doc/conflict/compare");
    CHECK(r.said("/doc/difference0").find("title") != std::string::npos);
    r.ed->save_focused_document();  // refused: it must be answered first
    r.settle();
    CHECK(r.on_disk(kA).find("Foxes") != std::string::npos);

    r.click("/doc/conflict/theirs");
    CHECK(r.said("/win/root/title") == "title: Foxes");
    CHECK_FALSE(r.windows().has_unsaved(kA));
    r.click("/doc/bar/undo");  // taking theirs is a step of Undo: mine comes back
    CHECK(r.said("/win/root/title") == "title: Owls!");
    CHECK(r.windows().has_unsaved(kA));

    put(r.dir / "quests" / "a.quest.json", "{\n  \"title\": \"Hares\",\n  \"steps\": []\n}\n");
    r.reread();
    REQUIRE(r.node("/doc/conflict/mine"));
    // What an agent may press in a file's tab: not what writes over the file or drops what is not saved.
    const auto persons = [&r](const char* end) {
        REQUIRE(r.node(end));
        const AgentAccess access = agent_node_access(r.node(end)->id, {}, true, false);
        CHECK(access.classified);
        return access.person != nullptr;
    };
    CHECK(persons("/doc/conflict/mine"));
    CHECK(persons("/doc/conflict/theirs"));
    CHECK_FALSE(persons("/doc/conflict/compare"));
    CHECK_FALSE(persons("/doc/bar/save"));
    CHECK_FALSE(persons("/win/root/rename"));
    r.click("/doc/conflict/mine");
    r.ed->save_focused_document();
    r.settle();
    CHECK(r.on_disk(kA).find("Owls!") != std::string::npos);
}

TEST_CASE("file editors: a file that goes is said, and is written back only when asked") {
    Rig r(quests());
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");
    stdfs::remove(r.dir / "quests" / "a.quest.json");
    r.reread();
    REQUIRE(r.node("/doc/lost/back"));
    r.ed->save_focused_document();
    r.settle();
    CHECK_FALSE(stdfs::exists(r.dir / "quests" / "a.quest.json"));
    r.click("/doc/lost/back");
    CHECK(r.on_disk(kA).find("Wolves!") != std::string::npos);
    CHECK_FALSE(r.node("/doc/lost/back"));
}

TEST_CASE("file editors: the script loaded again loses nothing, and one that fails leaves the fields") {
    Rig r(quests());
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");

    std::string next = kQuest;
    next.replace(next.find("\"title: \""), 9, "\"quest: \"");
    put(r.dir / "tools" / "editors" / "quest.js", next);
    r.reread();
    CHECK(r.said("/win/root/title") == "quest: Wolves!");
    CHECK(r.windows().has_unsaved(kA));

    std::string broken = kQuest;
    broken.replace(broken.find("view(ctx) {"), 11, "view(ctx) { throw new Error(\"nope\");");
    put(r.dir / "tools" / "editors" / "quest.js", broken);
    r.reread();
    REQUIRE(r.node("/doc/fault"));
    CHECK(r.said("/doc/fault").find("nope") != std::string::npos);
    CHECK(r.node("/doc/content/tree"));
    CHECK(r.doc_of(kA)["title"] == "Wolves!");
    r.ed->save_focused_document();
    r.settle();
    CHECK(r.on_disk(kA).find("Wolves!") != std::string::npos);
}

TEST_CASE("file editors: the fields of an object of many follow the file when its members move") {
    const auto text = [](int first) {
        std::string out = "{";
        for (int i = first; i < 150; ++i) out += std::format("{}\n  \"m{:03}\": {}", i == first ? "" : ",", i, i * 7);
        return out + "\n}\n";
    };
    Files files = quests();
    files[0].second = R"js(export default { kind: { endings: [".quest.json"], name: "Quest" } };
)js";
    files[2].second = text(0);
    Rig r(files);
    REQUIRE(r.open(kA));
    const auto check_rows = [&r](int first) {
        int rows = 0;
        for (const toolui::Node& n : r.ui().nodes()) {
            const std::string name(n.name);
            const std::size_t at = name.find('m');
            if (n.role != toolui::Role::TreeItem || at == std::string::npos || name.size() < at + 4) continue;
            const int member = std::atoi(name.c_str() + at + 1);
            CAPTURE(name);
            CHECK(member == first + rows);
            CHECK(name.find(std::to_string(member * 7), at + 4) != std::string::npos);
            ++rows;
        }
        CHECK(rows > 5);
    };
    check_rows(0);
    put(r.dir / "quests" / "a.quest.json", text(3));
    r.reread();
    check_rows(3);
    put(r.dir / "quests" / "a.quest.json", text(0));
    r.reread();
    check_rows(0);
}

TEST_CASE("file editors: with no view the fields edit the document, with the mouse and then the keys") {
    Files files = quests();
    files[0].second = R"js(export default {
  kind: { endings: [".quest.json"], name: "Quest" },
  schema: "schemas/quest.schema.json",
};
)js";
    files[2].second = "{\n  \"title\": \"Wolves\",\n  \"reward\": -3,\n  \"steps\": []\n}\n";
    Rig r(files);
    REQUIRE(r.open(kA));
    REQUIRE(r.node("/doc/content/tree"));
    CHECK(r.said("/doc/errors").find("1 places") != std::string::npos);

    // The error of the schema leads to its place.
    r.click("/doc/error0");
    CHECK(r.tab(kA)->selection.cursor == "/reward");

    // After a click the tree has the keyboard: no set_focus here.
    const toolui::Node* row = nullptr;
    for (const toolui::Node& n : r.ui().nodes())
        if (n.role == toolui::Role::TreeItem && std::string(n.name).find("title") != std::string::npos) row = &n;
    REQUIRE(row);
    r.press_at({row->rect.x + row->rect.w * 0.5f, row->rect.y + row->rect.h * 0.5f});
    CHECK(r.tab(kA)->selection.cursor == "/title");
    r.key(UiKey::Down);
    CHECK(r.tab(kA)->selection.cursor == "/reward");

    // Saved with errors: it is said, not stopped.
    r.ed->save_focused_document();
    r.settle();
    CHECK(r.on_disk(kA).find("-3") != std::string::npos);
}

TEST_CASE("file editors: an ending a kind of the editor has is refused, and a file that goes takes its kind") {
    Files files = quests();
    files.emplace_back("tools/editors/levels.js", R"js(export default {
  kind: { endings: [".scene.json"], name: "Level" },
};
)js");
    Rig r(files);
    CHECK(kind_of_id(*file_kinds(), "editor:quest"));
    CHECK_FALSE(kind_of_id(*file_kinds(), "editor:levels"));
    CHECK(file_type_of(*file_kinds(), "scenes/main.scene.json") != "editor:levels");

    stdfs::remove(r.dir / "tools" / "editors" / "quest.js");
    r.reread();
    CHECK_FALSE(kind_of_id(*file_kinds(), "editor:quest"));
    CHECK(r.windows().new_files().empty());
}

TEST_CASE("file editors: a read only file keeps the changes and says why it was not saved") {
    Rig r(quests());
    const stdfs::path file = r.dir / "quests" / "a.quest.json";
    stdfs::permissions(file, stdfs::perms::owner_write | stdfs::perms::group_write | stdfs::perms::others_write,
                       stdfs::perm_options::remove);
    REQUIRE(r.open(kA));
    CHECK(r.node("/doc/readonly"));
    r.click("/win/root/rename");
    r.ed->save_focused_document();
    r.settle();
    CHECK(r.windows().has_unsaved(kA));
    CHECK(r.on_disk(kA) == kOne);
    stdfs::permissions(file, stdfs::perms::owner_write, stdfs::perm_options::add);
    r.ed->save_focused_document();
    r.settle();
    CHECK_FALSE(r.windows().has_unsaved(kA));
}

TEST_CASE("file editors: 5 MB declare what is in sight") {
    Files files = quests();
    std::string big = "{\n  \"title\": \"Big\",\n  \"steps\": [\n";
    int steps = 0;
    while (big.size() < (std::size_t(5) << 20))
        big += std::format("    {{ \"text\": \"a step with a text of some length, number {}\" }},\n", ++steps);
    big += "    { \"text\": \"last\" }\n  ]\n}\n";
    files[0].second = R"js(export default { kind: { endings: [".quest.json"], name: "Quest" } };
)js";
    files[2].second = big;
    Rig r(files);
    REQUIRE(r.open(kA));
    REQUIRE(r.node("/doc/content/tree"));
    CHECK(r.doc_of(kA)["steps"].size() == std::size_t(steps) + 1);
    CHECK(r.ui().nodes().size() < 400);
    CHECK_FALSE(r.ed->wakes_.asked("project windows"));

    // One value typed into its field, and the file written whole.
    const toolui::Node* row = nullptr;
    for (const toolui::Node& n : r.ui().nodes())
        if (n.role == toolui::Role::TreeItem && std::string(n.name).find("title") != std::string::npos) row = &n;
    REQUIRE(row);
    r.press_at({row->rect.x + row->rect.w * 0.5f, row->rect.y + row->rect.h * 0.5f});
    r.click("/string");
    r.send(InputEvent::typed("Bigger", r.clock += 1.0));
    r.key(UiKey::Enter);
    CHECK(r.doc_of(kA)["title"] == "Bigger");
    r.ed->save_focused_document();
    r.settle();
    CHECK(r.on_disk(kA).find("\"Bigger\"") != std::string::npos);
    CHECK(r.on_disk(kA).find("\"last\"") != std::string::npos);
}

TEST_CASE("file editors: a project that is not trusted runs no script of the editor's on its own") {
    Rig r(quests(), false);
    REQUIRE(r.open(kA));
    REQUIRE(r.tab(kA));
    CHECK(r.doc_of(kA)["title"] == "Wolves");
}

TEST_CASE("file editors: an agent saves only with the right to write the project") {
    Rig r(quests());
    REQUIRE(r.open(kA));
    r.click("/win/root/rename");
    r.ed->agent_held(capability_sets::mcp_read_only(), "", [&] { r.ed->save_focused_document(); });
    r.settle();
    CHECK(r.on_disk(kA) == kOne);
    CHECK(r.windows().has_unsaved(kA));
    r.ed->agent_held(capability_sets::agent(), "", [&] { r.ed->save_focused_document(); });
    CHECK(r.on_disk(kA).find("Wolves!") != std::string::npos);  // written before the call ends: the agent reads it next
    CHECK_FALSE(r.windows().has_unsaved(kA));
}

TEST_CASE("file editors: the examples of docs/EXTENDING_EDITOR.md do what they say") {
    const std::string page = content(fs::path_from_utf8(FA_REPO_ROOT "/docs/EXTENDING_EDITOR.md"));
    std::string doc = page;
    std::erase(doc, '\r');
    // The ```fence block that follows `after`.
    const auto block = [&doc](const std::string& after, const std::string& fence) {
        const std::size_t at = doc.find(after);
        REQUIRE(at != std::string::npos);
        const std::size_t from = doc.find("```" + fence + "\n", at);
        REQUIRE(from != std::string::npos);
        const std::size_t start = from + fence.size() + 4;
        return doc.substr(start, doc.find("```", start) - start);
    };
    const std::string script = block("## A file editor", "js");
    REQUIRE(script.starts_with("// tools/editors/recipes.js\n"));
    Rig r({{"tools/editors/recipes.js", script},
           {"schemas/recipe.schema.json", block("in `schemas/recipe.schema.json`", "json")}});
    r.settle();
    REQUIRE(r.windows().create_file("recipes", "recipes") == "");
    r.settle();
    const std::string file = "recipes/recipes.recipe.json";
    REQUIRE(r.tab(file));
    CHECK(Json::parse(r.on_disk(file)) == Json{{"name", "New recipe"}, {"seconds", 1}, {"parts", Json::array()}});
    CHECK(r.tab(file)->errors.empty());

    r.click("/win/root/add");
    r.click("/win/root/add");
    CHECK(r.doc_of(file)["parts"] ==
          Json::array({Json{{"item", "flour"}, {"count", 1}}, Json{{"item", "flour"}, {"count", 1}}}));
    bool row = false;
    for (const toolui::Node& n : r.ui().nodes()) row = row || std::string_view(n.name) == "flour x 1";
    CHECK(row);

    r.click("/win/root/name");
    r.send(InputEvent::typed(" two", r.clock += 1.0));
    r.key(UiKey::Enter);
    CHECK(r.doc_of(file)["name"].get<std::string>().find("two") != std::string::npos);

    r.ed->save_focused_document();
    r.settle();
    CHECK(Json::parse(r.on_disk(file)) == r.doc_of(file));
}
