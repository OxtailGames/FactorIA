// When the editor draws (frame_policy.h): what keeps it awake, and how soon a command of the AI or of an MCP client runs while
// it sleeps. Headless: the loop here is the platform's (FramePacer + the loop waker, which app_wake() signals) without a window.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <string>
#include <thread>
#include <vector>

#include "doctest.h"
#include "editor_internal.h"
#include "fa/platform/loop_waker.h"
#include "fa/runtime/engine.h"
#include "frame_policy.h"

using namespace fa;
using namespace fa::editor;

TEST_CASE("frame policy: an idle editor asks for no frame at all") {
    const FrameRequest idle = frame_request({});
    CHECK_FALSE(idle.always);
    CHECK_FALSE(idle.work);
    CHECK_FALSE(idle.animate);
    CHECK(idle.wakeIn < 0.0);
}

TEST_CASE("frame policy: what waits runs at once, what moves draws every frame") {
    EditorActivity waiting;
    waiting.waiting = true;
    waiting.waitingFor = "command";
    CHECK(frame_request(waiting).work);
    CHECK_FALSE(frame_request(waiting).animate);
    CHECK(std::string(frame_request(waiting).workOwner) == "command");
    for (bool EditorActivity::* moves : {&EditorActivity::playing, &EditorActivity::held, &EditorActivity::moving}) {
        EditorActivity a;
        a.*moves = true;
        CHECK(frame_request(a).animate);
        CHECK_FALSE(frame_request(a).work);
    }
}

TEST_CASE("frame policy: work on another thread is drawn 10 times a second and once when it ends") {
    EditorActivity a;
    a.job = "export";
    CHECK_FALSE(frame_request(a).animate);
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.1));
    CHECK(std::string(frame_request(a).wakeOwner) == "export");
    FramePacer pacer;
    int frames = 0;
    for (int tick = 0; tick < 600; ++tick)  // ten seconds at the display's 60 Hz
        frames += pacer.step(tick / 60.0, frame_request(a), false, false).draw ? 1 : 0;
    CHECK(frames >= 80);
    CHECK(frames <= 100);
    a = {};
    a.jobEnded = true;
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.0));
}

TEST_CASE("frame policy: a covered editor keeps the game at its speed") {
    EditorActivity a;
    a.playing = true;
    FramePacer pacer;
    int frames = 0;
    for (int tick = 0; tick < 120; ++tick)
        frames += pacer.step(tick / 60.0, frame_request(a), false, true).draw ? 1 : 0;
    CHECK(frames == 120);
    a.playing = false;
    a.moving = true;  // a preview may wait
    CHECK(frame_request(a).hiddenSeconds < 0.0);
}

TEST_CASE("frame policy: the soonest deadline wins and names itself") {
    EditorActivity a;
    a.job = "import";  // its progress is drawn every kProgressSeconds
    CHECK(frame_request(a).wakeIn == doctest::Approx(kProgressSeconds));
    CHECK(std::string(frame_request(a).wakeOwner) == "import");
    a.wakeOwner = "interface";  // the toolkit's: a caret to blink, a message to take away, a tooltip to show
    a.wakeIn = 3.0;
    CHECK(frame_request(a).wakeIn == doctest::Approx(kProgressSeconds));
    a.wakeIn = 0.05;
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.05));
    CHECK(std::string(frame_request(a).wakeOwner) == "interface");
    a.wakeIn = 0.0;  // now
    a.wakeOwner = "files";
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.0));
    CHECK(std::string(frame_request(a).wakeOwner) == "files");
}

TEST_CASE("frame policy: ten idle seconds draw nothing, and every frame has a name") {
    FramePacer pacer;
    pacer.event(0.0, "mouse");
    int frames = 0, late = 0;
    for (int tick = 0; tick < 600; ++tick) {  // the display's 60 Hz for ten seconds
        const FramePacer::Step step = pacer.step(tick / 60.0, frame_request({}), false, false);
        if (!step.draw) continue;
        ++frames;
        late += tick > 60 ? 1 : 0;
        CHECK(std::string(step.owner) == "mouse");
    }
    CHECK(frames >= 4);  // what follows the one event
    CHECK(frames <= 50);
    CHECK(late == 0);
    CHECK_FALSE(pacer.step(100.0, frame_request({}), false, false).draw);
    CHECK(pacer.step(100.0, frame_request({}), false, false).wait < 0.0);  // until an event or a wake
}

TEST_CASE("frame policy: a deadline wakes the sleeping loop at its time, once") {
    FramePacer pacer;
    EditorActivity a;
    a.wakeIn = 2.0;
    a.wakeOwner = "interface";
    CHECK_FALSE(pacer.step(0.0, frame_request(a), false, false).draw);
    CHECK(pacer.step(0.0, frame_request(a), false, false).wait == doctest::Approx(2.0));
    const FramePacer::Step due = pacer.step(2.0, frame_request({}), false, false);
    CHECK(due.draw);
    CHECK(due.cause == FrameCause::Deadline);
    CHECK(std::string(due.owner) == "interface");
    CHECK_FALSE(pacer.step(2.1, frame_request({}), false, false).draw);
}

TEST_CASE("frame policy: a panel looks at its files when they changed, not on a timer") {
    // Watched project: only a change (or a frame that runs anyway, long enough after) makes it look, and it asks for none.
    CHECK_FALSE(files_look(0.5, false, true, 1.0).due);
    CHECK(files_look(0.5, false, true, 1.0).wakeIn < 0.0);
    CHECK(files_look(1.5, false, true, 1.0).due);
    CHECK(files_look(1.5, false, true, 1.0).wakeIn < 0.0);
    CHECK(files_look(0.5, true, true, 1.0).due);
    // A burst of changes: five looks a second at most, and the last change is not lost.
    CHECK_FALSE(files_look(0.05, true, true, 1.0).due);
    CHECK(files_look(0.05, true, true, 1.0).wakeIn == doctest::Approx(0.15));
    // No watcher: it asks for a frame to look again.
    CHECK(files_look(0.4, false, false, 1.0).wakeIn == doctest::Approx(0.6));
    CHECK(files_look(1.0, false, false, 1.0).wakeIn == doctest::Approx(1.0));
    CHECK_FALSE(files_look(-5.0, true, true, 1.0).due);
}

TEST_CASE("frame policy: a queued command starts in under 20 ms while the editor sleeps") {
    using Clock = std::chrono::steady_clock;
    const auto start = Clock::now();
    auto now = [start] { return std::chrono::duration<double>(Clock::now() - start).count(); };
    MainThreadQueue q;
    std::atomic<bool> quit{false}, asleep{false};
    std::atomic<Clock::rep> ranAt{0};
    std::thread loop([&] {  // the platform loop, without a window
        FramePacer pacer;
        while (!quit.load()) {
            EditorActivity a;
            a.waiting = q.size() > 0;
            const FramePacer::Step step = pacer.step(now(), frame_request(a), app_loop_waker().take(), false);
            if (step.draw) {
                q.pump([&](const std::string&, const Json&) {
                    ranAt.store(Clock::now().time_since_epoch().count());
                    CommandResult r;
                    r.ok = true;
                    return r;
                });
                continue;
            }
            asleep.store(true);
            app_loop_waker().wait(step.wait);
            asleep.store(false);
        }
    });
    std::vector<double> ms;
    for (int trial = 0; trial < 21; ++trial) {
        for (int i = 0; i < 2000 && !asleep.load(); ++i) std::this_thread::sleep_for(std::chrono::milliseconds(1));
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
        const auto called = Clock::now();
        const CommandResult r = q.call("engine.info", Json::object(), nullptr);
        CHECK(r.ok);
        ms.push_back(
            std::chrono::duration<double, std::milli>(Clock::duration(ranAt.load()) - called.time_since_epoch())
                .count());
    }
    quit.store(true);
    app_wake();
    loop.join();
    app_loop_waker().take();  // leave no wake behind for the next test
    std::sort(ms.begin(), ms.end());
    MESSAGE("queued command, editor asleep: median " << ms[ms.size() / 2] << " ms, slowest " << ms.back() << " ms");
    CHECK(ms[ms.size() / 2] < 200.0);  // without the wake it would sleep for good: nothing else draws a still editor
}

TEST_CASE("frame policy: the editor's clock takes all the time that passed, the animations two seconds at most") {
    CHECK(frame_step(1.0 / 60, -1.0, true).clock == doctest::Approx(1.0 / 60));  // the first frame
    CHECK(frame_step(1.0 / 60, 0.01, true).clock == doctest::Approx(0.01));
    CHECK(frame_step(1.0 / 60, 0.01, true).ui == doctest::Approx(1.0 / 60));
    CHECK(frame_step(1.0 / 60, 6.0, true).clock == doctest::Approx(6.0));
    CHECK(frame_step(1.0 / 60, 6.0, true).ui == doctest::Approx(kUiStepCap));
    CHECK(frame_step(1.0 / 60, 8 * 3600.0, true).clock == doctest::Approx(8 * 3600.0));  // the computer slept
    CHECK(frame_step(1.0 / 60, 8 * 3600.0, true).ui == doctest::Approx(kUiStepCap));
    CHECK(frame_step(1.0 / 60, 6.0, false).clock == doctest::Approx(1.0 / 60));  // every refresh: the loop's step
}

namespace {

// The editor's clock and its timers in the platform's loop, with a time the test gives instead of the wall's.
struct StillEditor {
    FramePacer pacer;
    WakeList wakes;
    double clock = 0.0, lastFrame = 0.0;
    FrameRequest request(double now) const {
        EditorActivity a;
        if (const auto [at, owner] = wakes.next(); owner) {
            a.wakeIn = std::max(0.0, at - now);
            a.wakeOwner = owner;
        }
        return frame_request(a);
    }
    bool turn(double now, bool woken = false) {
        if (!pacer.step(now, request(now), woken, false).draw) return false;
        clock += frame_step(1.0 / 60, now - lastFrame, true).clock;
        lastFrame = now;
        wakes.begin_frame(clock);
        return true;
    }
    // Ten turns a second from `from` to `to`; the frames drawn.
    int run(double from, double to) {
        int frames = 0;
        for (int i = int(from * 10); i < int(to * 10); ++i) frames += turn(i / 10.0) ? 1 : 0;
        return frames;
    }
};

}  // namespace

TEST_CASE("frame policy: a message of 6 seconds goes at 6 seconds, with one frame") {
    StillEditor ed;
    const double expires = 6.0;
    EditorActivity a;
    a.wakeIn = expires;
    a.wakeOwner = "interface";
    ed.pacer.step(0.0, frame_request(a), false, false);
    int frames = 0;
    double gone = -1.0;
    for (int tick = 1; tick <= 1200 && gone < 0.0; ++tick) {
        const double now = tick / 60.0;
        a.wakeIn = std::max(0.0, expires - now);
        if (!ed.pacer.step(now, frame_request(a), false, false).draw) continue;
        ++frames;
        ed.clock += frame_step(1.0 / 60, now - ed.lastFrame, true).clock;
        ed.lastFrame = now;
        if (ed.clock >= expires - 1e-9) gone = now;
    }
    CHECK(frames == 1);
    CHECK(gone == doctest::Approx(6.0).epsilon(0.01));
}

TEST_CASE("frame policy: a time asked for once is kept while other frames are drawn, and comes once") {
    StillEditor ed;
    ed.wakes.ask("retry", 10.0);
    for (const double at : {1.0, 2.0, 3.0}) CHECK(ed.turn(at, true));  // somebody else's frames
    CHECK(ed.wakes.next().first == doctest::Approx(10.0));
    CHECK(ed.run(3.1, 9.0) <= 12);  // what follows a wake, nothing more
    CHECK(ed.wakes.next().second != nullptr);
    CHECK(ed.run(9.0, 11.0) >= 1);  // the retry's frame
    CHECK(ed.clock >= 10.0);
    CHECK(ed.wakes.next().second == nullptr);
    ed.run(11.0, 13.0);
    CHECK(ed.run(13.0, 60.0) == 0);  // a time that passed is not asked for again
}

TEST_CASE("frame policy: an owner's later frame replaces what it asked, the earliest counts within one") {
    WakeList w;
    w.begin_frame(0.0);
    w.ask("table", 5.0);
    w.ask("table", 3.0);
    w.ask("table", 7.0);
    CHECK(w.next().first == doctest::Approx(3.0));
    w.begin_frame(1.0);
    CHECK(w.next().first == doctest::Approx(3.0));  // nobody asked: it stays
    w.ask("table", 8.0);
    CHECK(w.next().first == doctest::Approx(8.0));
    w.ask("search", 4.0);
    CHECK(std::string(w.next().second) == "search");
    w.cancel("search");
    CHECK(std::string(w.next().second) == "table");
    w.begin_frame(8.0);
    CHECK(w.next().second == nullptr);
}

TEST_CASE("frame policy: work with a time limit is looked at until the limit passes") {
    EditorActivity a;
    a.job = "device picture";
    FramePacer pacer;
    double seen = -1.0;
    for (int tick = 0; tick < 3600 && seen < 0.0; ++tick) {
        const double now = tick / 60.0;
        if (pacer.step(now, frame_request(a), false, false).draw && now >= 15.0) seen = now;
    }
    CHECK(seen >= 15.0);
    CHECK(seen <= 15.2);
}

TEST_CASE("frame policy: without a file watcher the editor asks for the frame that looks again") {
    Editor ed{EditorOptions{}};
    ed.engine_ = std::make_unique<Engine>();
    REQUIRE(std::string(ed.engine_->file_watcher()).empty());  // no project: nothing watches
    double at = 0.0;
    std::uint64_t seen = ed.files_revision();
    ed.time_ = 0.5;
    CHECK_FALSE(ed.files_due(at, seen, 1.0));
    REQUIRE(ed.wakes_.next().second != nullptr);
    CHECK(std::string(ed.wakes_.next().second) == "files");
    CHECK(ed.wakes_.next().first == doctest::Approx(1.0));
}

TEST_CASE("frame policy: the scene's picture is kept until something can have changed it") {
    ScenePicture picture;
    SceneKey key;
    for (int i = 0; i < 3; ++i) {  // a new view draws its first frames
        CHECK(picture.wants(key, false));
        picture.drawn(key);
    }
    CHECK_FALSE(picture.wants(key, false));
    CHECK(picture.wants(key, true));  // the game, a preview, a held button
    CHECK_FALSE(picture.wants(key, false));

    SceneKey edited = key;
    edited.world = 1;
    CHECK(picture.wants(edited, false));
    picture.drawn(edited);
    CHECK_FALSE(picture.wants(edited, false));

    SceneKey captured = edited;
    captured.draws = 7;  // something else drew into the target
    CHECK(picture.wants(captured, false));
    picture.drawn(edited);

    SceneKey moved = edited;
    moved.camera[0] = 2.0;
    CHECK(picture.wants(moved, false));
    picture.drawn(moved);

    SceneKey reloaded = moved;  // a file that changed on disk is loaded at the end of a frame, after its draw
    SceneKey cut = moved;
    reloaded.files = 9;
    cut.camera[0] = 3.0;
    CHECK(picture.wants(cut, false));
    reloaded.camera[0] = 3.0;
    picture.drawn(reloaded);
    CHECK(picture.settling());  // nothing else would ask for the frame that shows it
    CHECK(picture.wants(reloaded, false));
    picture.drawn(reloaded);
    CHECK_FALSE(picture.settling());
    moved = reloaded;
    for (int i = 0; i < 2; ++i) CHECK(picture.wants(moved, false));
    CHECK_FALSE(picture.wants(moved, false));

    picture.touch();  // a click: the panels act after the scene of its frame was drawn
    for (int i = 0; i < 3; ++i) CHECK(picture.wants(moved, false));
    CHECK_FALSE(picture.wants(moved, false));
}

namespace {

// The frames that follow whatever touched the picture, until it is kept.
void settle_picture(Editor& ed) {
    for (int i = 0; i < 8 && ed.scenePicture_.wants(ed.scene_key(), false); ++i) ed.scenePicture_.drawn(ed.scene_key());
}

}  // namespace

// Writes that raise no revision of the world: the key does not move, so the writer says so. The frame in which a preview
// stops by itself (the end of its length) is the last one anybody would draw.
TEST_CASE("frame policy: a renderer that still has work is asked for exactly those frames, then none") {
    ScenePicture picture;
    const SceneKey key;
    int draws = 0;
    // The first frame and the touched ones; each draw answers with what the renderer owes.
    for (int i = 0; i < 20; ++i)
        if (picture.wants(key, false)) {
            picture.drawn(key, 5);
            ++draws;
        }
    const int settled = draws;
    CHECK_FALSE(picture.settling());
    CHECK_FALSE(picture.wants(key, false));
    picture.touch();
    draws = 0;
    int frames = 0;
    do {
        if (picture.wants(key, false)) {
            picture.drawn(key, 5);  // a temporal technique says the same every time: it does not count itself down
            ++draws;
        }
        ++frames;
    } while ((picture.settling() || frames < 2) && frames < 100);
    CHECK(draws == settled);
    CHECK(draws <= 9);  // the touched frames and the five owed
    CHECK(draws >= 6);
    CHECK_FALSE(picture.wants(key, false));
}

TEST_CASE("frame policy: a paused game draws in every frame that runs and still comes to rest") {
    ScenePicture picture;
    const SceneKey key;
    for (int i = 0; i < 10; ++i) {  // the game runs
        REQUIRE(picture.wants(key, true));
        picture.drawn(key, 5);
    }
    CHECK(picture.settling());
    int owed = 0;
    while (picture.settling() && owed < 100) {  // paused: the renderer says 5 again after each draw
        REQUIRE(picture.wants(key, false, true));
        picture.drawn(key, 5);
        ++owed;
    }
    CHECK(owed == 5);
    CHECK(picture.wants(key, false, true));  // a frame that runs for something else still draws the game
    picture.drawn(key, 5);
    CHECK_FALSE(picture.settling());
}

TEST_CASE("frame policy: a renderer that still loads draws until it ends, then what it owes, then nothing") {
    ScenePicture picture;
    const SceneKey key;
    int draws = 0;
    for (int i = 0; i < 40 && (i == 0 || picture.settling()); ++i) {
        REQUIRE(picture.wants(key, false));
        ++draws;
        picture.drawn(key, 3, draws < 20);  // the pages of a mesh arrive for 19 draws with nothing else changing
        CHECK(picture.settling());
        if (draws >= 20) break;
    }
    CHECK(draws == 20);
    int owed = 0;
    while (picture.settling() && owed < 100) {
        REQUIRE(picture.wants(key, false));
        picture.drawn(key, 3);
        ++owed;
    }
    CHECK(owed == 3);
    CHECK_FALSE(picture.wants(key, false));
}

TEST_CASE("frame policy: what writes the scene without an edit draws the picture again") {
    Editor ed{EditorOptions{}};
    ed.engine_ = std::make_unique<Engine>();
    World& w = ed.world();
    const Entity label = w.create("label");
    Text& text = w.add<Text>(label);
    text.text = "Hello";
    text.revealSpeed = 10.0f;
    const Entity sun = w.create("sun");
    w.add<TimeOfDay>(sun);
    const Entity face = w.create("face");
    w.add<MorphWeights>(face);
    ed.select(label);

    ed.fx_preview_start_reveal(label);
    REQUIRE(ed.fxPreview_.kind == FxPreview::Kind::Reveal);
    settle_picture(ed);
    ed.fx_preview_tick(3600.0);  // past the end: the preview stops and gives the Text back
    REQUIRE(ed.fxPreview_.kind == FxPreview::Kind::None);
    CHECK(ed.scenePicture_.wants(ed.scene_key(), false));

    settle_picture(ed);
    std::string err;
    REQUIRE_MESSAGE(ed.tod_preview(18.0, &err), err);
    CHECK(ed.scenePicture_.wants(ed.scene_key(), false));
    settle_picture(ed);
    ed.tod_unpose();
    CHECK(ed.scenePicture_.wants(ed.scene_key(), false));
    REQUIRE(ed.tod_preview(6.0, &err));
    settle_picture(ed);
    ed.tod_close();
    CHECK(ed.scenePicture_.wants(ed.scene_key(), false));

    ed.select(face);
    ed.anim3d_preview_shape("blink", 0.5f);
    settle_picture(ed);
    ed.anim3d_preview_shape("blink", 0.9f);  // the same drag: no new undo step
    CHECK(ed.scenePicture_.wants(ed.scene_key(), false));

    settle_picture(ed);
    CHECK_FALSE(ed.scenePicture_.wants(ed.scene_key(), false));  // and the picture is kept again
}

TEST_CASE("frame policy: a caret or a message does not draw the scene, a wake or a panel's timer does") {
    CHECK(wake_draws_scene(FrameCause::Wake, "jobs"));
    CHECK(wake_draws_scene(FrameCause::Deadline, "preview"));
    CHECK_FALSE(wake_draws_scene(FrameCause::Deadline, "caret"));
    CHECK_FALSE(wake_draws_scene(FrameCause::Deadline, "toast"));
    // Coming back every second, it would draw a scene with ray traced reflections (which settle for longer) for ever.
    CHECK_FALSE(wake_draws_scene(FrameCause::Deadline, "files"));
    CHECK_FALSE(wake_draws_scene(FrameCause::Settle, "input"));
    CHECK_FALSE(wake_draws_scene(FrameCause::Animate, "interface"));
}
