// When the editor draws (frame_policy.h): what keeps it awake, and how soon a command of the AI or of an MCP client runs while
// it sleeps. Headless: the loop here is the platform's (FramePacer + the loop waker, which app_wake() signals) without a window.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <thread>
#include <vector>

#include "doctest.h"
#include "editor_internal.h"
#include "fa/platform/loop_waker.h"
#include "frame_policy.h"

using namespace fa;
using namespace fa::editor;

TEST_CASE("frame policy: an idle editor asks for no frame, only for its next poll") {
    const FrameRequest idle = frame_request({});
    CHECK_FALSE(idle.always);
    CHECK_FALSE(idle.work);
    CHECK_FALSE(idle.animate);
    CHECK(idle.wakeIn == doctest::Approx(kPollSeconds));
}

TEST_CASE("frame policy: what waits runs at once, what moves draws every frame") {
    EditorActivity waiting;
    waiting.waiting = true;
    CHECK(frame_request(waiting).work);
    CHECK_FALSE(frame_request(waiting).animate);
    for (bool EditorActivity::* moves :
         {&EditorActivity::playing, &EditorActivity::held, &EditorActivity::background, &EditorActivity::moving}) {
        EditorActivity a;
        a.*moves = true;
        CHECK(frame_request(a).animate);
        CHECK_FALSE(frame_request(a).work);
    }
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

TEST_CASE("frame policy: the soonest deadline wins") {
    EditorActivity a;
    a.typing = true;
    CHECK(frame_request(a).wakeIn == doctest::Approx(kCaretSeconds));
    a.toastIn = 3.0;
    CHECK(frame_request(a).wakeIn == doctest::Approx(kCaretSeconds));
    a.toastIn = 0.05;
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.05));
    a.wakeIn = 0.0;  // now
    CHECK(frame_request(a).wakeIn == doctest::Approx(0.0));
    a = {};
    a.toastIn = 60.0;  // later than the next poll
    CHECK(frame_request(a).wakeIn == doctest::Approx(kPollSeconds));
}

TEST_CASE("frame policy: ten idle seconds are a handful of frames") {
    FramePacer pacer;
    pacer.event(0.0);
    int frames = 0;
    for (int tick = 0; tick < 600; ++tick)  // the display's 60 Hz for ten seconds
        frames += pacer.step(tick / 60.0, frame_request({}), false, false).draw ? 1 : 0;
    CHECK(frames >= 18);  // two polls a second
    CHECK(frames <= 70);  // and what follows the one event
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
    CHECK(ms[ms.size() / 2] < 20.0);  // without the wake it would wait for the half-second poll
}
