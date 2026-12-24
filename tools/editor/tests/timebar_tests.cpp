// The time bar's model (timebar_model.h): no window, no ImGui.
#include "doctest.h"

#include "timebar_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

// A play.snapshots answer: a ring from step `oldest` to the game at step `now`, at 60 Hz.
Json status(std::uint64_t oldest, std::uint64_t now, Json snapshots = Json::array()) {
    return Json::object({{"snapshots", std::move(snapshots)},
                         {"rewind", Json::object({{"enabled", true},
                                                  {"step", now},
                                                  {"oldestStep", oldest},
                                                  {"captures", 4u},
                                                  {"bytes", 3u * 1024u * 1024u},
                                                  {"memoryMB", 128.0}})}});
}

// The same while looking back at `shown`, the newest moment being `latest`.
Json looking(std::uint64_t oldest, std::uint64_t shown, std::uint64_t latest) {
    Json j = status(oldest, shown);
    j["rewind"]["latestStep"] = latest;
    return j;
}

Json shot(const char* name, std::uint64_t step) {
    return Json::object({{"name", name}, {"step", step}, {"time", 0.0}, {"bytes", 1u}});
}

constexpr double kDt = 1.0 / 60.0;

}  // namespace

TEST_CASE("time bar: the preference is clamped and survives its line of the layout file") {
    TimebarPrefs p;
    CHECK(p.keep);
    CHECK(p.seconds == 10.0);
    CHECK(timebar_prefs_line(p) == "Rewind=1,10,128");
    TimebarPrefs read;
    CHECK(timebar_read_prefs("Rewind=0,25,64", read));
    CHECK_FALSE(read.keep);
    CHECK(read.seconds == 25.0);
    CHECK(read.memoryMB == 64.0);
    CHECK_FALSE(timebar_read_prefs("Open=12", read));
    CHECK_FALSE(timebar_read_prefs("Rewind=1,2", read));
    CHECK(read.seconds == 25.0);
    CHECK(timebar_read_prefs("Rewind=1,100000,1", read));
    CHECK(read.seconds == kTimebarMaxSeconds);
    CHECK(read.memoryMB == kTimebarMinMB);
    CHECK(timebar_read_prefs("Rewind=1,nan,nan", read));
    CHECK(read.seconds == kTimebarMinSeconds);
}

TEST_CASE("time bar: reach, positions and marks") {
    TimebarModel m;
    m.update(status(100, 700, Json::array({shot("start", 40), shot("half", 400)})), kDt);
    CHECK(m.draggable());
    CHECK(m.why().empty());
    CHECK(m.oldest() == 100);
    CHECK(m.now() == 700);
    CHECK(m.latest() == 700);
    CHECK_FALSE(m.looking_back());
    CHECK(m.reach_seconds() == doctest::Approx(10.0));
    CHECK(m.at_step(700) == 1.0f);
    CHECK(m.at_step(400) == doctest::Approx(0.5f));
    CHECK(m.step_at(0.0f) == 100);
    CHECK(m.step_at(0.5f) == 400);
    CHECK(m.step_at(2.0f) == 700);
    CHECK(m.when(700) == "now");
    CHECK(m.when(400) == "-5.0 s");
    CHECK(m.when(699) == "-0.02 s");
    CHECK(m.reach_text() == "Reaches 10.0 s back (600 steps, 4 captures). Memory: 3.0 of 128 MB.");
    REQUIRE(m.marks().size() == 2);
    CHECK(m.marks()[0].beforeReach);
    CHECK(m.marks()[0].at == 0.0f);
    CHECK(m.marks()[1].at == doctest::Approx(0.5f));
    CHECK(m.marks()[1].secondsAgo == doctest::Approx(5.0));
    CHECK(m.free_name() == "moment 1");
    m.update(status(100, 700, Json::array({shot("moment 1", 200), shot("moment 3", 300)})), kDt);
    CHECK(m.free_name() == "moment 2");
}

TEST_CASE("time bar: why it cannot be used") {
    TimebarModel m;
    m.update(Json::object({{"snapshots", Json::array()},
                           {"rewind", Json::object({{"enabled", false}, {"step", 5u}})}}),
             kDt);
    CHECK_FALSE(m.kept());
    CHECK_FALSE(m.draggable());
    CHECK(m.why().find("Keep the past while playing") != std::string::npos);
    m.update(status(5, 5), kDt);
    CHECK_FALSE(m.draggable());
    CHECK(m.why() == "Nothing to go back to yet.");
    Json refused = status(100, 700);
    refused["rewind"]["unavailable"] = "cannot take the game back: a network session is running";
    m.update(refused, kDt);
    CHECK(m.why() == "Cannot take the game back: a network session is running");
    CHECK(m.draggable());  // what was kept before is still there
    m.update(Json(), kDt);  // no engine answer at all
    CHECK_FALSE(m.kept());
}

TEST_CASE("time bar: a drag asks for the newest position only, once") {
    TimebarModel m;
    m.update(status(100, 700), kDt);
    CHECK_FALSE(m.take());
    m.ask_step(500);
    m.ask_step(300);
    m.ask_step(20);  // older than the reach: the oldest
    std::optional<TimebarRequest> r = m.take();
    REQUIRE(r);
    CHECK_FALSE(r->byName);
    CHECK(r->step == 100);
    CHECK_FALSE(m.take());
    m.ask_step(500);
    m.ask_step(700);  // back to what is on screen: nothing to do
    CHECK_FALSE(m.take());
    m.ask_mark("half");
    r = m.take();
    REQUIRE(r);
    CHECK(r->byName);
    CHECK(r->name == "half");

    CHECK(m.ask_step_back());
    CHECK(m.ask_step_back());  // two presses before the engine answered: two steps
    CHECK(m.take()->step == 698);
    m.update(looking(100, 100, 700), kDt);
    CHECK(m.looking_back());
    CHECK_FALSE(m.ask_step_back());
    CHECK_FALSE(m.take());
    m.ask_step(700);
    CHECK(m.take()->step == 700);
}

TEST_CASE("time bar: what a jump does to the edits made while playing") {
    TimebarModel m;
    m.update(status(100, 700), kDt);
    CHECK(m.jumped().empty());
    m.edited();  // at the newest moment, step 700

    m.update(looking(100, 400, 700), kDt);
    CHECK(m.jumped().find("not in this picture") != std::string::npos);
    m.update(looking(100, 300, 700), kDt);
    CHECK(m.jumped().empty());  // said once
    m.update(status(100, 700), kDt);
    CHECK(m.jumped().empty());

    m.update(looking(100, 400, 700), kDt);
    CHECK_FALSE(m.jumped().empty());  // said again: the newest moment was shown in between
    m.edited();                       // while looking back
    CHECK(m.jumped().empty());        // still on that moment
    m.update(looking(100, 350, 700), kDt);
    CHECK(m.jumped().find("were dropped") != std::string::npos);

    // Going on from a moment before an edit drops it: a later jump has nothing to say about it.
    m.resumed();
    CHECK_FALSE(m.looking_back());
    m.update(status(100, 500), kDt);
    m.update(looking(100, 420, 500), kDt);
    CHECK(m.jumped().empty());

    // Edits made while looking back stay when the game goes on from there.
    m.edited();
    m.resumed();
    m.update(status(100, 600), kDt);
    m.update(looking(100, 200, 600), kDt);
    CHECK(m.jumped().find("not in this picture") != std::string::npos);

    m.reset();
    CHECK(m.now() == 0);
    CHECK_FALSE(m.take());
}
