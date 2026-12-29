// The panels of a project's tools (tool_forms.h): first the pure rules of a form (tool_form_model.h), then the panels in
// an editor with no window, its frames run by hand: what is typed, a run and its one step of Undo, rights, trust, drafts
// and passwords.
#include <doctest.h>
#include <imgui.h>

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <vector>

#include "ai_runs.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "settings_dock.h"
#include "tool_form_model.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;

namespace {

namespace stdfs = std::filesystem;

constexpr const char* kEveryKeyword = R"json({
  "type": "object",
  "required": ["name", "on", "tags", "kind"],
  "properties": {
    "name":   {"type": "string", "minLength": 2, "pattern": "^[a-z]+$", "description": "A name."},
    "notes":  {"type": "string", "maxLength": 5000},
    "body":   {"type": "string", "format": "text"},
    "secret": {"type": "string", "format": "password"},
    "count":  {"type": "integer", "minimum": 0, "maximum": 10, "default": 2},
    "step":   {"type": "number", "multipleOf": 0.5},
    "on":     {"type": "boolean"},
    "mode":   {"enum": ["a", "b"]},
    "kind":   {"const": "wave"},
    "file":   {"type": "string", "format": "path"},
    "asset":  {"type": "string", "x-fa-path": "read"},
    "who":    {"type": "string", "format": "entity"},
    "tint":   {"type": "string", "format": "color"},
    "tags":   {"type": "array", "items": {"type": "string"}, "minItems": 1, "maxItems": 3},
    "opts":   {"type": "object", "properties": {"loud": {"type": "boolean"}, "gain": {"type": "number"}}},
    "either": {"anyOf": [{"type": "integer", "title": "A number"}, {"type": "string", "title": "A word"}]},
    "free":   {"type": "object", "additionalProperties": true}
  },
  "additionalProperties": false
})json";

const toolform::Field& child(const toolform::Field& form, const std::string& name) {
    for (const toolform::Field& f : form.children)
        if (f.name == name) return f;
    FAIL("no field " << name);
    return form;
}

std::string error_at(const std::vector<toolform::FieldError>& errors, const std::string& pointer) {
    for (const toolform::FieldError& e : errors)
        if (e.pointer == pointer) return e.message;
    return "(none)";
}

void put(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

std::string content(const stdfs::path& file) {
    std::ifstream in(file, std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
}

// A tool file: its schema's properties, what it asks for and the body of run(args).
std::string tool(const std::string& name, const std::string& properties, const std::string& caps,
                 const std::string& body) {
    return "import { fa } from 'factoria';\nexport default {\n  name: '" + name + "',\n  summary: 'The tool " + name +
           ".',\n  description: 'Longer words about " + name +
           ".',\n  input: { type: 'object', properties: " + properties + " },\n  capabilities: " + caps +
           ",\n  run(args) {\n" + body + "\n  },\n};\n";
}

#ifdef __APPLE__
constexpr std::uint8_t kPrimary = toolui::mods::kSuper;
#else
constexpr std::uint8_t kPrimary = toolui::mods::kCtrl;
#endif

constexpr int kWidth = 1200;
constexpr int kHeight = 800;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;
    double clock = 1.0;
    std::shared_ptr<int> published = std::make_shared<int>(0);

    explicit Rig(const std::vector<std::pair<std::string, std::string>>& tools, bool trusted = true) {
        dir = stdfs::temp_directory_path() / ("fa_tool_forms_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put(dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Forms","id":"com.example.forms","mainScene":"scenes/main.scene.json"})");
        put(dir / "scenes/main.scene.json",
            R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Transform":{"position":[1,0,0]}}}]})");
        for (const auto& [name, text] : tools) file_of(name, text);
        if (trusted) REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        c.projectTrusted = [at = dir] { return project_trusted(at); };  // as the editor's host answers
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        register_tooling_commands(ed->engine_->commands(), dir.generic_string());
        ed->projectDir_ = dir.generic_string();
        ed->sync_scene_path();
        if (trusted) ed->trustVerifiedDir_ = ed->projectDir_;
        CommandInfo info;
        info.name = "test.publish";
        info.summary = "Count a publication.";
        info.description = "Counts its runs.";
        info.capabilities = {Capability::Publish};
        ed->engine_->commands().add(std::move(info), [runs = published](const Json&) {
            ++*runs;
            return Json::object();
        });
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->projectWindows_ = std::make_unique<ProjectWindows>(*ed);
        ed->toolForms_ = std::make_unique<ToolForms>(*ed);
        settle();
    }
    ~Rig() {
        ed->aiRuns_.clear();
        ed->toolForms_.reset();
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    void file_of(const std::string& name, const std::string& text) const { put(dir / "tools" / (name + ".js"), text); }
    toolui::Ui& ui() { return ed->shell_->ui(); }
    ToolForms& forms() { return *ed->toolForms_; }

    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        if (ed->filesMove_) ed->poll_files_move();
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->projectWindows_->frame();
        ed->toolForms_->frame();
        ed->shell_->begin(kWidth, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        ed->projectWindows_->events();
        ed->toolForms_->events();
    }
    // Frames until nothing is being read, run or written out. The bound is far above what it takes.
    void settle() {
        for (int i = 0; i < 3; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!(forms().idle() && ed->projectWindows_->idle()) && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        CHECK(forms().idle());
        for (int i = 0; i < 4; ++i) frame();
    }
    void reread() {
        forms().look_again();
        settle();
    }
    void open(const std::string& name) {
        ed->open_panel("project." + name);
        settle();
    }
    const toolui::PanelDef* panel(const std::string& name) { return ed->shell_->panels().find("project." + name); }

    const toolui::Node* by_id(std::string_view id) {
        if (id.empty()) return nullptr;
        for (const toolui::Node& n : ui().nodes())
            if (n.id == id) return &n;
        return nullptr;
    }
    const toolui::Node* node(const std::string& name, const std::string& what) {
        return by_id(forms().node(name, what));
    }
    const toolui::Node* ending(const std::string& end) {
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with(end)) return &n;
        return nullptr;
    }
    // What a node reads as: its name, else its value.
    std::string said(const std::string& name, const std::string& what) {
        const toolui::Node* n = node(name, what);
        if (!n) return "(no node " + what + ")";
        if (n->value.is_string() && !n->value.get<std::string>().empty()) return n->value.get<std::string>();
        return n->name;
    }
    void send(const InputEvent& event) {
        (void)ui().feed(event);
        frame();
    }
    Vec2 middle(const std::string& id) {
        INFO(id);
        ed->shell_->reveal(id);
        for (int i = 0; i < 3; ++i) frame();
        const toolui::Node* n = by_id(id);
        REQUIRE(n);
        return Vec2{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    }
    void press_id(const std::string& id) {
        const Vec2 at = middle(id);
        clock += 2.0;
        send(InputEvent::move(at.x, at.y, clock));
        send(InputEvent::down(at.x, at.y, clock));
        send(InputEvent::up(at.x, at.y, clock + 0.05));
    }
    void press(const std::string& name, const std::string& what) {
        INFO(what);
        press_id(forms().node(name, what));
    }
    void click(const std::string& name, const std::string& what) {
        press(name, what);
        settle();
    }
    void type_into(const std::string& name, const std::string& what, const std::string& text) {
        press(name, what);
        send(InputEvent::typed(text, clock));
        settle();
    }
    // As editor.ui.set gives a value to a node.
    void set_value(const std::string& name, const std::string& what, Json value) {
        const Vec2 at = middle(forms().node(name, what));
        InputEvent e;
        e.type = toolui::EventType::SetValue;
        e.time = clock += 1.0;
        e.x = at.x;
        e.y = at.y;
        e.value = std::move(value);
        send(e);
        settle();
    }
    void shortcut_run() {
        send(InputEvent::key_down(toolui::UiKey::Enter, kPrimary, clock += 1.0));
        send(InputEvent::key_up(toolui::UiKey::Enter, kPrimary, clock));
        settle();
    }
    void agent(const std::string& chat) {
        ed->aiRuns_.push_back(std::make_unique<AiRun>(chat));
        ed->aiRuns_.back()->running = true;
        ed->aiTouch_.begin(chat);
    }
    template <class Do>
    void as_agent(Do&& what) {
        ed->agent_held(capability_sets::agent(), "chat-a", std::forward<Do>(what));
        settle();
    }
    const toolform::State& state(const std::string& name) { return ed->toolFormStates_[ed->projectDir_][name]; }
    float x_of_a() { return ed->world().get<Transform>(ed->world().find("a"))->position.x; }
};

const std::string kKit = tool(
    "kit",
    "{ name: { type: 'string', minLength: 2 }, count: { type: 'integer', minimum: 0, maximum: 100000, default: 2 },"
    " list: { type: 'array', items: { type: 'string' } } }",
    "['read','state','writeProject']",
    R"js(
    fa.progress('half way');
    fa.call('fs.write', { path: 'made/a.txt', content: String(args.name) });
    fa.call('scene.set_components', { component: 'Transform',
      entities: [{ id: 'a', fields: { position: [args.count, 0, 0] } }] });
    fa.call('assets.move', { from: 'art/old.txt', to: 'art/new.txt' });
    return { made: 'made/a.txt', who: 'a', count: args.count, list: args.list };
)js");

}  // namespace

TEST_CASE("tool forms: each keyword of a schema is its kind of field, and the call's own check names the field") {
    const Json schema = Json::parse(kEveryKeyword);
    const toolform::Field form = toolform::make_form(schema);
    using toolform::Kind;
    REQUIRE(form.kind == Kind::Group);
    const std::vector<std::pair<const char*, Kind>> kinds = {
        {"name", Kind::Text},     {"notes", Kind::LongText}, {"body", Kind::LongText}, {"secret", Kind::Password},
        {"count", Kind::Integer}, {"step", Kind::Number},    {"on", Kind::Toggle},     {"mode", Kind::Choice},
        {"kind", Kind::Constant}, {"file", Kind::Path},      {"asset", Kind::Path},    {"who", Kind::Entity},
        {"tint", Kind::Color},    {"tags", Kind::List},      {"opts", Kind::Group},    {"either", Kind::Variant},
        {"free", Kind::Json}};
    for (const auto& [name, kind] : kinds) {
        CAPTURE(name);
        CHECK(child(form, name).kind == kind);
    }
    CHECK(child(form, "name").required);
    CHECK(child(form, "name").hint == "A name.");
    CHECK(child(form, "count").fallback == Json(2));
    CHECK(child(form, "step").step == 0.5);
    CHECK(child(form, "tags").maxItems == 3);
    CHECK(child(form, "either").children.size() == 2);
    CHECK(toolform::words_of("spawn_wave") == "Spawn wave");
    CHECK(toolform::words_of("spawnWave") == "Spawn wave");

    const Json fresh = toolform::initial_values(form);
    CHECK(fresh == Json{{"on", false}, {"kind", "wave"}, {"tags", Json::array()}});

    Json args = fresh;
    toolform::set_value(form, args, "/name", "A");
    toolform::set_value(form, args, "/count", 11);
    toolform::set_value(form, args, "/step", 0.75);
    toolform::set_value(form, args, "/opts/gain", "loud");
    const std::vector<toolform::FieldError> errors = toolform::check(schema, args);
    CHECK(error_at(errors, "/name").find("(none)") == std::string::npos);
    CHECK(error_at(errors, "/count").find("10") != std::string::npos);
    CHECK(error_at(errors, "/step").find("0.5") != std::string::npos);
    CHECK(error_at(errors, "/tags") != "(none)");
    CHECK(error_at(errors, "/opts/gain") != "(none)");
    // A property that is missing is said at its own field.
    CHECK(error_at(toolform::check(schema, Json::object()), "/name") != "(none)");

    // The last value of an optional group takes the group with it.
    toolform::erase_value(form, args, "/opts/gain");
    CHECK_FALSE(args.contains("opts"));
    // What no longer fits is dropped from a kept form.
    const std::optional<Json> kept = toolform::pruned(form, Json{{"name", "ab"}, {"gone", 1}, {"count", "x"}});
    REQUIRE(kept);
    CHECK(kept->contains("name"));
    CHECK_FALSE(kept->contains("gone"));
}

TEST_CASE("tool forms: a list's rows carry what was typed, and a result is cut and keeps secrets out") {
    std::set<std::string> typed = {"/tags/0", "/tags/2", "/name"};
    toolform::remap_rows(typed, "/tags", [](std::size_t i) -> std::optional<std::size_t> {
        if (i == 0) return std::nullopt;
        return i - 1;
    });
    CHECK(typed == std::set<std::string>{"/name", "/tags/1"});
    CHECK(toolform::typed_at(typed, "/tags"));
    CHECK_FALSE(toolform::typed_at(typed, "/tag"));

    Json many = Json::array();
    for (int i = 0; i < 1000; ++i) many.push_back(i);
    const toolform::Shown rows = toolform::show_result(many, {});
    CHECK(rows.rows.size() == toolform::kMaxResultRows);
    CHECK(rows.more == 1000 - toolform::kMaxResultRows);
    CHECK_FALSE(rows.cut);

    const toolform::Shown big = toolform::show_result(Json{{"big", std::string(6u << 20, 'x')}}, {});
    CHECK(big.cut);
    CHECK(big.copy.size() <= toolform::kMaxCopyBytes);
    REQUIRE(big.rows.size() == 1);
    CHECK(big.rows[0].text.size() <= toolform::kMaxRowBytes + 3);

    const toolform::Shown hidden = toolform::show_result(Json{{"echo", "pa55word"}}, {"pa55word"});
    CHECK(hidden.copy.find("pa55word") == std::string::npos);
    REQUIRE(hidden.rows.size() == 1);
    CHECK(hidden.rows[0].text.find("pa55word") == std::string::npos);
    CHECK(toolform::cut_text("a\xC3\xA9", 2) == "a");
}

TEST_CASE("tool forms in the editor: a tool is a panel, its form runs it and one Undo takes all of it back") {
    Rig r({{"kit", kKit}});
    put(r.dir / "art" / "old.txt", "picture");
    REQUIRE(r.panel("kit"));
    CHECK(r.panel("kit")->group == toolui::PanelGroup::Own);
    r.open("kit");
    CHECK(r.said("kit", "summary") == "The tool kit.");
    CHECK_FALSE(r.ending("/description"));
    r.click("kit", "about");
    CHECK(r.ending("/description"));

    // The validator's message is at the field it names, and nothing runs.
    r.type_into("kit", "/name", "x");
    r.click("kit", "run");
    CHECK(r.node("kit", "/name:error"));
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK(r.state("kit").runs.empty());

    r.type_into("kit", "/name", "yz");
    CHECK_FALSE(r.node("kit", "/name:error"));
    REQUIRE(r.node("kit", "/name"));
    CHECK_FALSE(r.node("kit", "/name")->decor.error);  // a box with nothing wrong is not marked
    r.set_value("kit", "/count", 7);
    r.click("kit", "run");
    CHECK(content(r.dir / "made" / "a.txt") == "yz");
    CHECK(content(r.dir / "art" / "new.txt") == "picture");
    CHECK_FALSE(stdfs::exists(r.dir / "art" / "old.txt"));
    CHECK(r.x_of_a() == 7.0f);
    CHECK(r.node("kit", "outcome"));
    CHECK(r.said("kit", "progress") == "half way");
    REQUIRE(r.state("kit").runs.size() == 1);
    CHECK(r.state("kit").runs[0].ok);
    CHECK_FALSE(r.ed->wakes_.asked("tool run"));  // at rest it asks for no frame

    r.ed->undo();
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK(content(r.dir / "art" / "old.txt") == "picture");
    CHECK_FALSE(stdfs::exists(r.dir / "art" / "new.txt"));
    CHECK(r.x_of_a() == 1.0f);
    CHECK(r.ed->undo_depth() == 0);
    r.ed->redo();
    CHECK(content(r.dir / "made" / "a.txt") == "yz");
    CHECK(content(r.dir / "art" / "new.txt") == "picture");
    CHECK(r.x_of_a() == 7.0f);
}

TEST_CASE("tool forms in the editor: the keyboard stays in the form after a click, and Mod+Enter runs it") {
    Rig r({{"kit", kKit}});
    put(r.dir / "art" / "old.txt", "picture");
    r.open("kit");
    r.type_into("kit", "/name", "ab");
    r.press("kit", "summary");  // a click beside the fields
    r.shortcut_run();
    CHECK(content(r.dir / "made" / "a.txt") == "ab");

    // A number still being typed goes with the run.
    r.ed->undo();
    r.press("kit", "/count");
    r.send(InputEvent::typed("9", r.clock));
    r.shortcut_run();
    CHECK(r.state("kit").values.value("count", 0) != 2);
    CHECK(r.x_of_a() == static_cast<float>(r.state("kit").values.value("count", 0)));
}

TEST_CASE("tool forms in the editor: rows are added, moved and removed, and a run fills the form again") {
    Rig r({{"kit", kKit}});
    put(r.dir / "art" / "old.txt", "picture");
    r.open("kit");
    r.type_into("kit", "/name", "ab");
    r.click("kit", "/list:add");
    r.click("kit", "/list:add");
    r.type_into("kit", "/list/0", "one");
    r.type_into("kit", "/list/1", "two");  // the keyboard is in that box
    r.click("kit", "/list/1:up");
    CHECK(r.state("kit").values["list"] == Json::array({"two", "one"}));
    r.press("kit", "/list/0");
    r.send(InputEvent::typed("!", r.clock));
    r.click("kit", "/list/1:remove");
    REQUIRE(r.state("kit").values["list"].size() == 1);
    CHECK(r.state("kit").values["list"][0].get<std::string>().find('!') != std::string::npos);
    r.click("kit", "run");
    r.type_into("kit", "/name", "cd");
    r.press("kit", "runs");
    r.settle();
    r.click("kit", "run:1");
    CHECK(r.state("kit").values.value("name", std::string()) == "ab");

    // A link of the result selects the entity it names.
    std::string who;
    for (int i = 0; i < 8; ++i) {
        const toolui::Node* n = r.node("kit", "result:" + std::to_string(i));
        if (n && r.said("kit", "result:" + std::to_string(i)) == "a") who = "result:" + std::to_string(i);
    }
    REQUIRE_FALSE(who.empty());
    r.ed->select_id(std::string());
    r.click("kit", who);
    CHECK(r.ed->selection_.primary() == "a");
}

TEST_CASE("tool forms in the editor: what the person typed stays theirs, and stays across a reload of the tool") {
    Rig r({{"kit", kKit}});
    r.agent("chat-a");
    r.open("kit");
    r.type_into("kit", "/name", "mine");
    r.as_agent([&] { r.set_value("kit", "/name", "theirs"); });
    CHECK(r.state("kit").values.value("name", std::string()) == "mine");
    CHECK(r.node("kit", "note"));
    r.as_agent([&] { r.set_value("kit", "/count", 3); });  // a field nobody typed in
    CHECK(r.state("kit").values.value("count", 0) == 3);

    r.file_of("kit", tool("kit", "{ name: { type: 'string' }, extra: { type: 'boolean' } }", "['read','state']",
                          "return {};"));
    r.reread();
    CHECK(r.node("kit", "/extra"));
    CHECK_FALSE(r.node("kit", "/count"));
    CHECK(r.state("kit").values.value("name", std::string()) == "mine");
    CHECK_FALSE(r.state("kit").values.contains("count"));

    // A tool that goes leaves its open panel saying so, and comes back with its file.
    stdfs::remove(r.dir / "tools" / "kit.js");
    r.reread();
    CHECK(r.node("kit", "missing"));
    r.file_of("kit", kKit);
    r.reread();
    CHECK(r.node("kit", "run"));
}

TEST_CASE("tool forms in the editor: a run has the rights of whoever pressed") {
    Rig r({{"pub", tool("pub", "{}", "['read','state','publish']", "fa.call('test.publish', {}); return 1;")}});
    r.agent("chat-a");
    r.open("pub");
    r.as_agent([&] { r.press("pub", "run"); });
    CHECK(*r.published == 0);
    CHECK(r.said("pub", "message").find("publish") != std::string::npos);
    r.click("pub", "run");
    CHECK(*r.published == 1);
}

TEST_CASE("tool forms in the editor: a tool changed to ask for more waits for the person's Allow") {
    const std::string body = "fa.call('test.publish', {}); return 1;";
    Rig r({{"pub", tool("pub", "{}", "['read','state']", "return 0;")}});
    r.agent("chat-a");
    r.open("pub");
    CHECK_FALSE(r.ending("/allow/yes"));
    r.file_of("pub", tool("pub", "{}", "['read','state','publish']", body));
    r.reread();
    REQUIRE(r.ending("/allow/yes"));
    r.click("pub", "run");
    CHECK(*r.published == 0);
    CHECK_FALSE(r.state("pub").runs.back().ok);
    const std::string allow(r.ending("/allow/yes")->id);
    r.as_agent([&] { r.press_id(allow); });
    CHECK(r.ending("/allow/yes"));
    r.press_id(std::string(r.ending("/allow/yes")->id));
    r.settle();
    CHECK_FALSE(r.ending("/allow/yes"));
    r.click("pub", "run");
    CHECK(*r.published == 1);
}

TEST_CASE("tool forms in the editor: an untrusted project lists its tools and runs the narrow ones only") {
    Rig r({{"wide", tool("wide", "{}", "['read','state','writeProject']", "return 1;")},
           {"narrow", tool("narrow", "{}", "['read','state']",
                           "fa.call('fs.write', { path: 'made/a.txt', content: 'no' }); return 1;")}},
          false);
    r.agent("chat-a");
    REQUIRE(r.panel("wide"));
    r.open("wide");
    CHECK(r.node("wide", "trust"));
    const toolui::Node* run = r.node("wide", "run");
    REQUIRE(run);
    CHECK_FALSE(run->enabled);
    r.as_agent([&] { r.press("wide", "trust"); });
    CHECK_FALSE(r.ed->trustChecking_);

    r.open("narrow");
    r.click("narrow", "run");
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK_FALSE(r.state("narrow").runs.back().ok);
    CHECK(r.ed->undo_depth() == 0);
}

TEST_CASE("tool forms in the editor: a password is masked, kept for one run and never listed or given to an agent") {
    Rig r({{"login", tool("login", "{ user: { type: 'string' }, token: { type: 'string', format: 'password' } }",
                          "['read','state']",
                          "fa.progress('using ' + args.token); return { length: (args.token || '').length, "
                          "echo: args.token || '' };")}});
    r.agent("chat-a");
    r.open("login");
    const auto leaks = [&r] {
        for (const toolui::Node& n : r.ui().nodes()) {
            if (n.name.find("hunter22") != std::string::npos) return true;
            if (n.value.dump().find("hunter22") != std::string::npos) return true;
        }
        return false;
    };
    r.type_into("login", "/token", "hunter22");
    CHECK_FALSE(leaks());
    r.as_agent([&] { r.press("login", "run"); });
    REQUIRE(r.node("login", "result:0"));
    CHECK(r.said("login", "result:0") == "0");  // the agent's run was not given it
    r.click("login", "run");
    CHECK(r.said("login", "result:0") == "8");
    CHECK(r.said("login", "result:1") == "********");
    CHECK_FALSE(leaks());
    for (const toolform::Run& run : r.state("login").runs)
        CHECK(run.values.dump().find("hunter22") == std::string::npos);
    CHECK_FALSE(r.state("login").values.contains("token"));
    r.click("login", "run");
    CHECK(r.said("login", "result:0") == "0");  // held for one run only
}

TEST_CASE("tool forms in the editor: a password its pattern refuses is not quoted in the error") {
    Rig r({{"login", tool("login", "{ token: { type: 'string', format: 'password', pattern: '^[0-9]+$' } }",
                          "['read','state']", "return 1;")}});
    r.open("login");
    r.type_into("login", "/token", "hunter\"22");
    r.click("login", "run");
    CHECK(r.state("login").runs.empty());
    bool told = false;
    for (const toolui::Node& n : r.ui().nodes()) {
        const std::string all = n.name + n.value.dump();
        CHECK(all.find("hunter") == std::string::npos);
        told = told || all.find("not one the tool takes") != std::string::npos;
    }
    CHECK(told);
}

TEST_CASE("tool forms in the editor: a file that starts with a byte order mark runs") {
    Rig r({{"marked", "\xEF\xBB\xBF" + tool("marked", "{}", "['read','state']", "return { n: 7 };")}});
    r.open("marked");
    r.click("marked", "run");
    CHECK(r.said("marked", "result:0") == "7");
}

TEST_CASE("tool forms in the editor: 200 fields and a result of 6 MB stay light") {
    const std::string many = "Object.fromEntries(Array.from({ length: 200 }, (_, i) => ['f' + i, { type: 'string' }]))";
    Rig r({{"many", tool("many", many, "['read','state']", "return 1;")},
           {"big", tool("big", "{}", "['read','state']", "return { big: 'x'.repeat(6 * 1024 * 1024) };")}});
    r.ed->open_panel("project.many");
    const auto timed = [&r] {
        const auto from = std::chrono::steady_clock::now();
        r.frame();
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - from).count();
    };
    const double opening = timed();
    r.settle();
    CHECK(r.node("many", "/f199"));
    std::vector<double> after;
    for (int i = 0; i < 40; ++i) {
        r.ui().invalidate();
        after.push_back(timed());
    }
    std::sort(after.begin(), after.end());
    MESSAGE("200 fields: the frame that opens " << opening << " ms, a rebuilt frame (median) " << after[20] << " ms");
    // Safety nets far above the budgets (2 ms and 1 ms in a release build): a loaded machine runs a debug one here.
    CHECK(opening < 200.0);
    CHECK(after[20] < 100.0);

    r.open("big");
    r.click("big", "run");
    CHECK(r.ending("/cut"));
    CHECK(r.node("big", "copy"));
}
