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
    a.caretIn = 0.4;
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.4));
    CHECK(std::string(frame_request(a).wakeOwner) == "caret");
    a.toastIn = 3.0;
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.4));
    a.toastIn = 0.05;
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.05));
    CHECK(std::string(frame_request(a).wakeOwner) == "toast");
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

TEST_CASE("frame policy: a toast or a caret wakes the sleeping loop at its time, once") {
    FramePacer pacer;
    EditorActivity a;
    a.toastIn = 2.0;
    CHECK_FALSE(pacer.step(0.0, frame_request(a), false, false).draw);
    CHECK(pacer.step(0.0, frame_request(a), false, false).wait == doctest::Approx(2.0));
    const FramePacer::Step due = pacer.step(2.0, frame_request({}), false, false);
    CHECK(due.draw);
    CHECK(due.cause == FrameCause::Deadline);
    CHECK(std::string(due.owner) == "toast");
    CHECK_FALSE(pacer.step(2.1, frame_request({}), false, false).draw);
}

TEST_CASE("frame policy: the caret asks for a frame only when it changes, and rests") {
    // ImGui shows the caret while anim <= 0 and in the first 0.8 s of each 1.2 s.
    CHECK(caret_change_in(-0.3, 0.0) == doctest::Approx(1.102));
    CHECK(caret_change_in(0.0, 0.0) == doctest::Approx(0.802));
    CHECK(caret_change_in(0.5, 1.0) == doctest::Approx(0.302));
    CHECK(caret_change_in(1.0, 1.0) == doctest::Approx(0.202));
    CHECK(caret_change_in(1.3, 1.0) == doctest::Approx(0.702));
    // Long without a key: it stays shown.
    CHECK(caret_change_in(0.5, 31.0) < 0.0);
    CHECK(caret_change_in(1.0, 31.0) == doctest::Approx(0.202));  // back to shown first
    // At most twice a second over a whole minute, and none after the rest.
    double anim = -0.3, t = 0.0;
    int changes = 0;
    while (t < 120.0) {
        const double in = caret_change_in(anim, t);
        if (in < 0.0) break;
        t += in;
        anim += in;
        ++changes;
    }
    CHECK(t < 32.0);
    CHECK(changes <= int(t * 2.0) + 1);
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
    CHECK(ms[ms.size() / 2] < 20.0);  // without the wake it would sleep for good: nothing else draws a still editor
}
