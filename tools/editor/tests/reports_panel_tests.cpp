// The Reports panel built headless: the sessions and their reports read off the frame, two of them side by side, what a
// report opens, deleting with a question, the AI reviews, "Attach last play session" and what a still panel costs.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <optional>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/clipboard.h"
#include "reports_panel.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::ReportsHost;
using fa::editor::ReportsPanel;
using fa::editor::SessionReport;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Board : fa::Clipboard {
    std::string text;
    bool supported() const override { return true; }
    std::string get() override { return text; }
    void set(const std::string& t) override { text = t; }
};

void write(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

std::string bot_session(int marks, double avgMs) {
    Json m = Json::array();
    for (int i = 1; i <= marks; ++i)
        m.push_back({{"n", i},
                     {"frame", 100 * i},
                     {"time", 1.5 * i},
                     {"kind", "stuck"},
                     {"note", "cannot get past the crate"},
                     {"screenshot", i == 1 ? "shot.png" : ""},
                     {"closeUps", Json::array({Json{{"entity", "crate"}}})}});
    return Json{
        {"source", "auto"},
        {"scene", "scenes/main.scene.json"},
        {"durationSec", 30.0},
        {"frames", 1800},
        {"ended", "stuck"},
        {"endedWhy", "it stood still"},
        {"score", nullptr},
        {"phases",
         Json::array({Json{{"name", "cave"}, {"scene", "scenes/cave.scene.json"}, {"frame", 0}, {"time", 0.0}}})},
        {"marks", std::move(m)},
        {"logs", Json::array()},
        {"perf", {{"avgMs", avgMs}, {"p95Ms", 9.0}, {"maxMs", 20.0}, {"over16ms", 2}, {"over33ms", 0}}},
        {"auto", {{"replay", "factoria player --replay x"}}}}
        .dump();
}

std::string person_session(const std::string& note) {
    return Json{{"scene", "scenes/main.scene.json"},
                {"durationSec", 4.0},
                {"frames", 240},
                {"marks", Json::array({Json{{"n", 1}, {"frame", 10}, {"time", 0.2}, {"note", note}}})},
                {"logs", Json::array()}}
        .dump();
}

struct Window {
    stdfs::path dir, sessions;
    fa::editor::Shell shell;
    ReportsPanel panel;
    ReportsHost host;
    Board board;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> did;
    std::vector<SessionReport> attached;
    double seconds = 60.0, time = 1.0;
    bool pictures = true;
    int made = 0, dropped = 0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;
    float width = 0.0f;  // of the panel; 0: the window's
    float height = 600.0f;

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name), sessions(dir / ".factoria" / "sessions"),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        shell.ui().set_clipboard(&board);
        fa::editor::FileThumbnails::Textures textures;
        textures.make = [this](const fa::Image&, std::uint32_t& texture, std::uint32_t& view) {
            texture = view = std::uint32_t(++made);
            return true;
        };
        textures.drop = [this](std::uint32_t, std::uint32_t) { ++dropped; };
        panel.set_pictures(std::move(textures), fa::ImportLimits{});
        host.sessions = sessions;
        host.project = fa::fs::path_to_utf8(dir);
        host.seconds = &seconds;
        host.pictures = &pictures;
        host.run = [this] { did.push_back("run"); };
        host.cancel = [this] { did.push_back("cancel"); };
        host.attach = [this](const SessionReport& r) { attached.push_back(r); };
        host.openPlace = [this](const std::string& scene, const std::string& entity) {
            did.push_back("open " + scene + " " + entity);
        };
        host.notify = [this](const toolui::Text& text, int) { did.push_back("note " + std::string(text.value())); };
        host.send = [this](const fa::ai::Review& r) { did.push_back("post " + r.id); };
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.height = height;
        if (width > 0.0f) area.layout.width = width;
        area.layout.shrink = 0.0f;
        area.input.keepsKeyboard = true;  // as Editor registers the panel: a press leaves it the keyboard
        ui.open("reports", area);
        panel.declare(ui, host);
        ui.close();
        shell.end(flags);
    }
    // What the editor does turn after turn until nothing is being read any more.
    void settle() {
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        for (int quiet = 0; quiet < 4 && std::chrono::steady_clock::now() < until;) {
            const bool changed = panel.poll(host);
            frame();
            if (changed || panel.busy()) {
                quiet = 0;
                std::this_thread::sleep_for(std::chrono::milliseconds(1));
            } else {
                ++quiet;
            }
        }
        REQUIRE_FALSE(panel.busy());
    }
    bool still() {
        toolui::Ui& ui = shell.ui();
        const toolui::FrameNeed n = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !n.build && !n.draw && n.wakeIn < 0.0;
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void press(UiKey key) {
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key, 0));
    }
    const toolui::Node* at(const std::string& name) {
        for (const auto& [node, id] : panel.nodes())
            if (node == name) return shell.ui().find(id);
        return nullptr;
    }
    void click(const std::string& name) {
        const toolui::Node* n = at(name);
        REQUIRE_MESSAGE(n, name);
        const std::string id(n->id);
        shell.reveal(id);
        settle();
        n = shell.ui().find(id);
        REQUIRE_MESSAGE(n, name);
        const float x = n->rect.x + n->rect.w * 0.5f, y = n->rect.y + n->rect.h * 0.5f;
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time, toolui::PointerButton::Primary));
    }
    bool says(const std::string& text) {
        for (const toolui::Node& n : shell.ui().nodes())
            if (std::string_view(n.name).find(text) != std::string_view::npos) return true;
        return false;
    }
    bool asked(const std::string& what) const {
        for (const std::string& d : did)
            if (d == what) return true;
        return false;
    }
    void session(const std::string& name, const std::string& json) { write(sessions / name / "session.json", json); }
};

}  // namespace

TEST_CASE("reports: a session folder is a name, and deleting takes nothing else") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_reports_names";
    stdfs::remove_all(dir);
    write(dir / "sessions" / "20261201-100000" / "session.json", "{}");
    write(dir / "keep.txt", "x");
    for (const char* bad : {"", ".", "..", "../keep.txt", "a/b", "a\\b", "C:"}) {
        CAPTURE(bad);
        CHECK_FALSE(fa::editor::is_session_folder_name(bad));
        CHECK_FALSE(fa::editor::delete_play_session(dir / "sessions", bad).empty());
    }
    CHECK(stdfs::exists(dir / "keep.txt"));
    CHECK(stdfs::exists(dir / "sessions" / "20261201-100000"));
    CHECK(fa::editor::delete_play_session(dir / "sessions", "20261201-100000").empty());
    CHECK_FALSE(stdfs::exists(dir / "sessions" / "20261201-100000"));
    stdfs::remove_all(dir);
}

TEST_CASE("reports: two sessions side by side say only what one of them says") {
    const SessionReport bot = fa::editor::session_report("a-auto", Json::parse(bot_session(1, 5.5)));
    const SessionReport you = fa::editor::session_report("b", Json::parse(person_session("here")));
    std::vector<std::string> what;
    for (const fa::editor::SessionCompare& c : fa::editor::compare_sessions(bot, you)) {
        what.push_back(c.what);
        if (c.what == "played") {
            CHECK(c.first == "AI");
            CHECK(c.second == "you");
        }
        if (c.what == "avgMs") CHECK(c.second == "-");
    }
    CHECK(std::find(what.begin(), what.end(), "avgMs") != what.end());
    CHECK(std::find(what.begin(), what.end(), "score") == what.end());
    REQUIRE(bot.marks.size() == 1);
    CHECK(bot.marks[0].entity == "crate");
    CHECK(bot.marks[0].scene == "scenes/cave.scene.json");  // the stage it happened in
}

TEST_CASE("the Reports panel: none yet, and a still one asks for no frame") {
    Window window("fa_reports_empty");
    window.settle();
    CHECK(window.at("rep:none"));
    CHECK(window.at("rep:run"));
    CHECK(window.still());
    CHECK(window.panel.wake_after(window.host) < 0.0);
}

TEST_CASE("the Reports panel: the list is read off the frame and builds only the rows in view") {
    Window window("fa_reports_rows");
    for (int i = 0; i < 4; ++i) window.session("20261201-1000" + std::to_string(10 + i), person_session("a"));
    window.frame();
    CHECK(window.panel.poll(window.host));
    CHECK(window.panel.sessions().empty());  // nothing was read by the call itself
    window.settle();
    CHECK(window.panel.sessions().size() == 4);
    for (int i = 0; i < 60; ++i) window.session("20261102-" + std::to_string(100000 + i), person_session("b"));
    window.click("rep:refresh");
    const std::size_t full = window.shell.ui().nodes().size();  // more sessions than the list shows
    for (int i = 0; i < 600; ++i) window.session("20261101-" + std::to_string(100000 + i), person_session("b"));
    window.click("rep:refresh");
    CHECK(window.panel.sessions().size() == 664);
    CHECK(window.shell.ui().nodes().size() == full);
    CHECK(window.still());
}

TEST_CASE("the Reports panel: a report, what it opens, attaches and copies, and the keyboard in the list") {
    Window window("fa_reports_report");
    window.session("20261201-100000", person_session("the door is stuck"));
    window.session("20261202-100000-auto", bot_session(2, 5.5));
    window.settle();
    CHECK(window.panel.picked() == "20261202-100000-auto");  // the newest
    REQUIRE(window.panel.report());
    CHECK(window.at("rep:ended"));
    CHECK(window.says("it stood still"));
    CHECK(window.says("cave"));

    window.click("rep:open:0");
    CHECK(window.asked("open scenes/cave.scene.json crate"));
    window.click("rep:open");
    CHECK(window.asked("open scenes/main.scene.json "));
    window.click("rep:replay");
    CHECK(window.board.text == "factoria player --replay x");
    window.click("rep:attach");
    REQUIRE(window.attached.size() == 1);
    CHECK(window.attached[0].name == "20261202-100000-auto");

    window.click("rep:row:20261201-100000");
    CHECK(window.panel.picked() == "20261201-100000");
    REQUIRE(window.panel.report());
    CHECK(window.says("the door is stuck"));
    CHECK_FALSE(window.at("rep:replay"));
    window.press(UiKey::Up);
    CHECK(window.panel.picked() == "20261202-100000-auto");
    window.press(UiKey::Down);
    CHECK(window.panel.picked() == "20261201-100000");
    CHECK(window.still());
}

TEST_CASE("the Reports panel: the pictures of a report are read aside and let go of") {
    Window window("fa_reports_pictures");
    window.session("20261201-100000-auto", bot_session(2, 4.0));
    fa::Image shot;
    shot.width = 8;
    shot.height = 4;
    shot.rgba.assign(std::size_t(8 * 4 * 4), 200);
    const std::vector<std::uint8_t> png = fa::encode_png(shot);
    write(window.sessions / "20261201-100000-auto" / "shot.png", std::string(png.begin(), png.end()));
    window.settle();
    CHECK(window.made == 1);
    CHECK(window.still());
    window.panel.release_pictures();
    CHECK(window.dropped == 1);
}

TEST_CASE("the Reports panel: two sessions compared") {
    Window window("fa_reports_compare");
    window.session("20261201-100000-auto", bot_session(1, 4.0));
    window.session("20261202-100000-auto", bot_session(2, 8.0));
    window.settle();
    window.click("rep:pin");
    CHECK(window.at("rep:compareSame"));
    CHECK_FALSE(window.at("rep:compare"));
    window.click("rep:row:20261201-100000-auto");
    REQUIRE(window.at("rep:compare"));
    CHECK(window.says("Frame ms, average"));
    CHECK(window.says("20261201-100000-auto beside 20261202-100000-auto"));
    window.click("rep:unpin");
    CHECK_FALSE(window.at("rep:compare"));
    CHECK(window.panel.pinned() == nullptr);
}

TEST_CASE("the Reports panel: delete asks first") {
    Window window("fa_reports_delete");
    window.session("20261201-100000", person_session("a"));
    window.session("20261202-100000", person_session("b"));
    window.settle();
    window.click("rep:delete");
    REQUIRE(window.at("rep:ask:cancel"));
    REQUIRE(window.at("rep:ask:delete"));
    window.click("rep:ask:cancel");
    CHECK(window.panel.asking().empty());
    CHECK(stdfs::exists(window.sessions / "20261202-100000"));

    // From the keyboard: Delete on the row asks, and Escape answers no.
    window.click("rep:row:20261202-100000");
    window.press(UiKey::Delete);
    CHECK(window.panel.asking() == "20261202-100000");
    window.press(UiKey::Escape);
    CHECK(window.panel.asking().empty());
    CHECK(stdfs::exists(window.sessions / "20261202-100000"));

    window.click("rep:delete");
    window.click("rep:ask:delete");
    CHECK_FALSE(stdfs::exists(window.sessions / "20261202-100000"));
    CHECK(window.panel.sessions().size() == 1);
    CHECK(window.panel.picked() == "20261201-100000");
    CHECK(window.still());
}

TEST_CASE("the Reports panel: a session that cannot be read says why") {
    Window window("fa_reports_broken");
    window.session("20261201-100000", "{ not json");
    window.settle();
    CHECK(window.at("rep:cannot"));
    CHECK(window.says("Cannot read this session"));
    CHECK(window.at("rep:delete"));
    CHECK_FALSE(window.at("rep:attach"));
}

TEST_CASE("the Reports panel: the bot's run, its progress and its failure") {
    Window window("fa_reports_bot");
    window.settle();
    window.click("rep:run");
    CHECK(window.asked("run"));
    window.click("rep:pictures");
    CHECK_FALSE(window.pictures);

    window.host.running = true;
    window.host.elapsed = 3.4;
    window.host.progress = "stage 2 of the cave";
    window.settle();
    CHECK(window.says("The AI is playing... 3 s"));
    CHECK(window.says("stage 2 of the cave"));
    CHECK_FALSE(window.at("rep:run")->enabled);
    CHECK(window.panel.wake_after(window.host) > 0.0);
    window.click("rep:cancel");
    CHECK(window.asked("cancel"));
    window.host.cancelling = true;
    window.settle();
    CHECK_FALSE(window.at("rep:cancel")->enabled);

    window.host.running = false;
    window.host.failed = "factoria was not found";
    window.host.hint = "set FA_FACTORIA_EXE";
    window.settle();
    CHECK(window.says("The AI could not play: factoria was not found"));
    CHECK(window.says("set FA_FACTORIA_EXE"));
    window.host.failed.clear();
    window.host.editing = false;
    window.settle();
    CHECK(window.says("Stop the game to let the AI play."));
    CHECK_FALSE(window.at("rep:run")->enabled);
    CHECK(window.still());
}

TEST_CASE("the Reports panel: another project takes nothing of the one before") {
    Window window("fa_reports_switch");
    window.session("20261201-100000", person_session("first project"));
    window.frame();
    (void)window.panel.poll(window.host);  // its list is being read
    const stdfs::path other = window.dir / "other";
    write(other / ".factoria" / "sessions" / "20270101-000000" / "session.json", person_session("second project"));
    window.host.sessions = other / ".factoria" / "sessions";
    window.host.project = fa::fs::path_to_utf8(other);
    window.settle();
    REQUIRE(window.panel.sessions().size() == 1);
    CHECK(window.panel.picked() == "20270101-000000");
    CHECK(window.says("second project"));
    CHECK_FALSE(window.says("first project"));
}

TEST_CASE("the Reports panel: the saved reviews, their report and its way to the orchestrator") {
    Window window("fa_reports_reviews");
    fa::ai::Review one;
    one.role = "artCritic";
    one.persona = "Painter";
    one.time = "2026-10-28T21:03:01";
    one.text = "The palette is flat.";
    one.score = 6.5;
    one.pixelArt = Json::parse(R"({"outline": {"score": 4, "note": "uneven"}, "odd": 3, "bad": {"score": "x"}})");
    const fa::Result<fa::ai::Review> saved = fa::ai::save_review(window.host.project, one);
    REQUIRE(saved);
    window.panel.open("reviews");
    window.settle();
    REQUIRE(window.panel.review());
    CHECK(window.says("6.5 / 10"));
    CHECK(window.says("outline 4.0"));
    CHECK_FALSE(window.says("odd"));  // a grade that is no object never leaves the saved review
    window.click("rep:review:send");
    CHECK(window.asked("post " + saved->id));
    window.click("rep:review:copy");
    CHECK(window.board.text == "The palette is flat.");
    CHECK(window.still());

    window.host.sendBusy = true;
    window.settle();
    CHECK_FALSE(window.at("rep:review:send")->enabled);
    window.host.sendBusy = false;
    window.host.gameRuns = true;
    window.settle();
    CHECK_FALSE(window.at("rep:review:send")->enabled);

    window.click("rep:tab:sessions");
    CHECK(window.panel.tab() == "sessions");
    CHECK(window.at("rep:run"));
}

TEST_CASE("the Reports panel: a short dock and a narrow one keep the report's buttons in sight") {
    Window window("fa_reports_short");
    fa::ai::Review one;
    one.role = "reviewer";
    one.persona = "all-rounder";
    one.time = "2026-10-28T21:03:01";
    one.text = "Clear and quick.";
    one.score = 7.5;
    REQUIRE(fa::ai::save_review(window.host.project, one));
    window.panel.open("reviews");
    for (const auto& [width, height] :
         {std::pair{480.0f, 200.0f}, std::pair{300.0f, 200.0f}, std::pair{300.0f, 600.0f}}) {
        CAPTURE(width);
        CAPTURE(height);
        window.width = width;
        window.height = height;
        window.settle();
        REQUIRE(window.at("rep:review:send"));
        const auto send = window.at("rep:review:send")->rect;
        CHECK(send.w > 0.0f);
        CHECK(send.x + send.w <= width);
        CHECK(send.y + send.h <= height);
        CHECK(window.still());
    }
}

TEST_CASE("the Reports panel: \"Attach last play session\" takes yours, and says when it is the bot's") {
    Window window("fa_reports_latest");
    const auto latest = [&window] {
        window.panel.attach_latest(window.sessions);
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (std::chrono::steady_clock::now() < until) {
            if (auto got = window.panel.take_latest()) return got;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        return std::optional<ReportsPanel::Latest>();
    };
    auto got = latest();
    REQUIRE(got);
    CHECK_FALSE(got->report);
    window.session("20261201-100000", person_session("mine"));
    window.session("20261202-100000-auto", bot_session(1, 4.0));
    got = latest();
    REQUIRE(got);
    REQUIRE(got->report);
    CHECK(got->report->name == "20261201-100000");
    CHECK_FALSE(got->fellBack);
    stdfs::remove_all(window.sessions / "20261201-100000");
    got = latest();
    REQUIRE(got);
    REQUIRE(got->report);
    CHECK(got->fellBack);

    window.panel.attach_latest(window.sessions);
    window.panel.close_project();
    CHECK_FALSE(window.panel.take_latest());
}
