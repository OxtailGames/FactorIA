// Progress, busy, badge, empty state, toast and picture: what they are to a reader, what each does, and the frames each
// asks for.
#include <doctest.h>

#include <limits>
#include <string>
#include <vector>

#include "fa/toolui/widgets/feedback.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using fa::Vec2;
using toolui_test::check_same_as_data;
using toolui_test::middle;
using toolui_test::Stage;

namespace {

FrameNeed need_at(Stage& s, double now) { return s.ui.next_frame(now, {s.width, s.height, s.scale}); }

// What a host does when the clock reaches `now`: builds if it is asked to. True when it did.
bool run_to(Stage& s, double now) {
    if (!need_at(s, now).build) return false;
    s.frame();
    return true;
}

// The builds asked for until nothing more is; then a still window asks for none, however long it waits.
void check_still(Stage& s) {
    double now = s.ui.now();
    for (int i = 0; i < 10 && run_to(s, now); ++i) now += 1.0 / 60.0;
    const FrameNeed later = need_at(s, now + 3600.0);
    CHECK_FALSE(later.build);
    CHECK_FALSE(later.draw);
    CHECK(later.wakeIn < 0.0);
}

}  // namespace

TEST_CASE("toolui progress: it says how much is done, rounded down, and a still one asks for no frame") {
    float value = 0.4567f;
    Stage s([&](Ui& ui) { progress(ui, "p", {.name = literal_text("Importing"), .value = value}); });
    CHECK(s.at("p").role == Role::Progress);
    CHECK(s.at("p").name == "Importing");
    CHECK(s.at("p").value == 0.457);
    CHECK(s.at("p/percent").text == "45%");
    CHECK(s.at("p/bar").decor.fraction == doctest::Approx(value));
    CHECK(s.at("p/bar").rect.w > 100.0f);
    check_still(s);

    value = 0.999f;
    s.frame();
    CHECK(s.at("p/percent").text == "99%");
    value = 7.0f;
    s.frame();
    CHECK(s.at("p/percent").text == "100%");
    value = std::numeric_limits<float>::quiet_NaN();
    s.frame();
    CHECK(s.at("p/percent").text == "0%");

    check_same_as_data([](Ui& ui) { progress(ui, "p", {.name = literal_text("N"), .value = 0.5f}); },
                       R"({"id": "p", "kind": "progress", "name": "N", "props": {"value": 0.5}})");
}

TEST_CASE("toolui busy: it asks to be painted only while it can be seen, never for a build") {
    bool shown = true;
    bool below = false;
    Stage s([&](Ui& ui) {
        scroll_area(ui, "area", {.layout = {.height = 100.0f}}, [&] {
            if (below) ui.leaf("space", {.layout = {.height = 400.0f, .shrink = 0.0f}});
            busy(ui, "b", {.name = literal_text("Compiling"), .showName = true, .shown = shown});
            if (!below) ui.leaf("space", {.layout = {.height = 400.0f, .shrink = 0.0f}});
        });
    });
    CHECK(s.at("area/b").role == Role::Progress);
    CHECK(s.at("area/b").name == "Compiling");
    CHECK(s.at("area/b").value.is_null());

    double now = 1.0;
    need_at(s, now);
    s.frame();
    int draws = 0, builds = 0;
    for (int i = 0; i < 120; ++i) {  // two seconds of a host at 60 a second
        now += 1.0 / 60.0;
        const FrameNeed need = need_at(s, now);
        CHECK_FALSE(need.animate);
        CHECK(need.wakeIn >= 0.0);
        CHECK(need.wakeIn <= 1.0 / 30.0 + 0.001);
        draws += need.draw ? 1 : 0;
        builds += need.build ? 1 : 0;
    }
    CHECK(builds == 0);
    CHECK(draws >= 55);
    CHECK(draws <= 61);

    below = true;  // out of sight under the fold
    s.frame();
    check_still(s);
    below = false;
    s.frame();
    CHECK(need_at(s, s.ui.now() + 1.0).draw);
    shown = false;
    s.frame();
    check_still(s);

    shown = true;
    InputSettings settings = s.ui.input_settings();
    settings.reduceMotion = true;
    s.ui.set_input_settings(settings);
    s.frame();
    check_still(s);

    check_same_as_data([](Ui& ui) { busy(ui, "b", {.name = literal_text("N")}); },
                       R"({"id": "b", "kind": "busy", "name": "N"})");
}

TEST_CASE("toolui badge: a tone has its icon, one figure makes a round one, and it asks for no frame") {
    Stage s([](Ui& ui) {
        badge(ui, "count", {.text = literal_text("3")});
        badge(ui, "bad", {.text = literal_text("2 errors"), .tone = Tone::Error});
    });
    CHECK(s.at("count").role == Role::Text);
    CHECK(s.at("count").name == "3");
    CHECK_FALSE(s.has("count/icon"));
    CHECK(s.at("count").rect.w == s.at("count").rect.h);
    CHECK(s.at("bad/icon").decor.icon == Icon::Error);
    CHECK(s.at("bad/text").decor.ink == ColorRole::Danger);
    CHECK(s.at("bad").rect.w < 200.0f);  // as wide as what it says, not as the window
    check_still(s);

    check_same_as_data([](Ui& ui) { badge(ui, "b", {.text = literal_text("New"), .tone = Tone::Success}); },
                       R"({"id": "b", "kind": "badge", "props": {"text": "New", "tone": "success"}})");
}

TEST_CASE("toolui empty state: it says what is missing and has the button that fixes it") {
    int asked = 0;
    Stage s([&](Ui& ui) {
        asked += empty_state(ui, "e",
                             {.name = literal_text("No sounds yet"),
                              .hint = literal_text("Drop a file here, or make one."),
                              .icon = Icon::Sound,
                              .action = literal_text("New sound")})
                         .clicked
                     ? 1
                     : 0;
    });
    CHECK(s.at("e").role == Role::Group);
    CHECK(s.at("e").name == "No sounds yet");
    CHECK(s.at("e/hint").text == "Drop a file here, or make one.");
    const fa::Rect button = s.at("e/action").rect;
    CHECK(button.x + button.w * 0.5f == doctest::Approx(float(s.width) * 0.5f).epsilon(0.01));
    CHECK(s.at("e/icon").rect.w > s.ui.theme().iconSize);
    check_still(s);
    s.click_on("e/action");
    CHECK(asked == 1);

    check_same_as_data([](Ui& ui) { empty_state(ui, "e", {.name = literal_text("N"), .action = literal_text("Add")}); },
                       R"({"id": "e", "kind": "emptyState", "name": "N", "props": {"action": "Add"}})");
}

TEST_CASE("toolui toast: it leaves when its time is up, and the time stops under the pointer and the keyboard") {
    int dismissals = 0, actions = 0, under = 0;
    bool kept = true;
    Stage s([&](Ui& ui) {
        ButtonProps back;
        back.name = literal_text("Behind");
        back.layout.grow = 1.0f;
        under += button(ui, "behind", back).clicked ? 1 : 0;
        toasts(ui, "stack", [&] {
            if (!kept) return;
            const ToastResult r = toast(
                ui, "t", {.text = literal_text("Deleted 3 entities"), .action = literal_text("Undo"), .seconds = 6.0});
            dismissals += r.dismissed ? 1 : 0;
            actions += r.action ? 1 : 0;
        });
    });
    CHECK(s.at("stack/t").role == Role::Alert);
    CHECK(s.at("stack/t").name == "Deleted 3 entities");
    const fa::Rect at = s.at("stack/t").rect;
    CHECK(at.x + at.w == doctest::Approx(float(s.width) - 12.0f));
    CHECK(at.y + at.h == doctest::Approx(float(s.height) - 12.0f));

    // The margin around it is the window's.
    const Vec2 margin{float(s.width) - 4.0f, float(s.height) - 4.0f};
    s.ui.feed(InputEvent::move(margin.x, margin.y));
    s.ui.feed(InputEvent::down(margin.x, margin.y));
    s.ui.feed(InputEvent::up(margin.x, margin.y));
    s.frame();
    CHECK(under == 1);

    const double start = s.ui.now();
    const FrameNeed waits = need_at(s, start + 1.0);
    if (waits.build) s.frame();
    CHECK(need_at(s, start + 2.0).wakeIn == doctest::Approx(4.0).epsilon(0.01));

    // Two seconds gone; then ten under the pointer count for nothing.
    const Vec2 text = middle(s, "stack/t/text");
    s.ui.feed(InputEvent::move(text.x, text.y, start + 2.0));
    run_to(s, start + 2.0);
    CHECK_FALSE(run_to(s, start + 12.0));
    CHECK(need_at(s, start + 12.0).wakeIn < 0.0);
    CHECK(dismissals == 0);
    s.ui.feed(InputEvent::move(1.0f, 1.0f, start + 12.0));
    run_to(s, start + 12.0);
    CHECK_FALSE(run_to(s, start + 13.5));  // half a second left of the six
    s.focus("stack/t/close");              // and so does the keyboard
    run_to(s, start + 13.5);
    CHECK_FALSE(run_to(s, start + 30.0));
    s.focus("behind");
    run_to(s, start + 30.0);
    CHECK_FALSE(run_to(s, start + 32.0));
    CHECK(run_to(s, start + 32.6));
    CHECK(dismissals == 1);
    CHECK_FALSE(s.has("stack/t/text"));
    s.frame();
    CHECK(dismissals == 1);  // said once, and it stays gone while the host keeps it
    CHECK_FALSE(s.has("stack/t/text"));
    check_still(s);

    kept = false;
    s.frame();
    kept = true;
    s.frame();
    CHECK(s.has("stack/t/text"));  // another one under the same key
    s.click_on("stack/t/action");
    CHECK(actions == 1);
    CHECK(dismissals == 2);
}

TEST_CASE("toolui toast: closing dismisses it, and one with no time stays") {
    int dismissals = 0;
    double seconds = 0.0;
    Stage s([&](Ui& ui) {
        toasts(ui, "stack", [&] {
            dismissals +=
                toast(ui, "t", {.text = literal_text("Build failed"), .tone = Tone::Error, .seconds = seconds})
                        .dismissed
                    ? 1
                    : 0;
        });
    });
    CHECK(s.at("stack/t/icon").decor.icon == Icon::Error);
    CHECK(s.at("stack/t/close").name == "Close");
    check_still(s);
    CHECK(dismissals == 0);
    s.click_on("stack/t/close");
    CHECK(dismissals == 1);

    const Json tree = Json::parse(R"({"id": "stack", "kind": "toasts", "children": [
        {"id": "t", "kind": "toast", "props": {"text": "Saved", "seconds": 2}}]})");
    Stage d([&](Ui& ui) { build_from_data(ui, tree); });
    CHECK(d.at("stack/t").name == "Saved");
    CHECK(run_to(d, d.ui.now() + 2.5));
    std::string told;
    for (const UiEvent& event : d.ui.take_events()) told += event.value.dump() + " ";
    CHECK(told == R"("dismiss" )");

    check_same_as_data(
        [](Ui& ui) { toasts(ui, "s", [&] { toast(ui, "t", {.text = literal_text("Saved")}); }); },
        R"({"id": "s", "kind": "toasts", "children": [{"id": "t", "kind": "toast", "props": {"text": "Saved"}}]})");
}

TEST_CASE("toolui picture: it has a name, keeps its own size and has a stand-in while there is none") {
    std::uint32_t view = 0;
    Stage s([&](Ui& ui) {
        picture(ui, "p", {.name = literal_text("Grass"), .view = view, .size = {64.0f, 32.0f}, .nearest = true});
    });
    CHECK(s.at("p").role == Role::Image);
    CHECK(s.at("p").name == "Grass");
    CHECK(s.at("p").decor.icon == Icon::Image);
    CHECK(s.at("p").rect.w == 64.0f);
    CHECK(s.at("p").rect.h == 32.0f);
    check_still(s);
    view = 7;
    s.frame();
    CHECK_FALSE(s.at("p").decor.icon);
    CHECK(s.at("p").decor.picture == 7);

    check_same_as_data([](Ui& ui) { picture(ui, "p", {.name = literal_text("N")}); },
                       R"({"id": "p", "kind": "picture", "name": "N"})");
}

TEST_CASE("toolui toast: three are shown, the older ones fold into a line, and one with a button waits") {
    std::vector<bool> kept(5, true);
    int dismissals = 0, more = 0, folded = 0;
    Stage s([&](Ui& ui) {
        const ToastsResult all = toasts(ui, "stack", [&] {
            for (std::size_t i = 0; i < kept.size(); ++i) {  // the newest first
                if (!kept[i]) continue;
                ToastProps props;
                props.text = literal_text("Saved " + std::to_string(i));
                props.seconds = i < 3 ? 0.0 : 5.0;
                if (i == 3) props.action = literal_text("Undo");
                if (toast(ui, "t" + std::to_string(i), props).dismissed) {
                    ++dismissals;
                    kept[i] = false;
                }
            }
        });
        folded = all.folded;
        more += all.more ? 1 : 0;
    });
    const auto visible = [&] {
        std::string out;
        for (std::size_t i = 0; i < kept.size(); ++i)
            out += s.has("stack/t" + std::to_string(i) + "/close") ? '1' : '0';
        return out;
    };
    CHECK(visible() == "11100");
    CHECK(folded == 2);
    CHECK(s.has("stack/older"));
    s.click_on("stack/older");
    s.frame();
    CHECK(more == 1);

    // The folded one without a button runs out where it is; the one with a button waits.
    run_to(s, s.ui.now() + 60.0);
    CHECK(dismissals == 1);
    CHECK_FALSE(kept[4]);
    CHECK(folded == 1);
    CHECK(need_at(s, s.ui.now() + 100.0).wakeIn < 0.0);  // no time runs for what is left
    s.click_on("stack/t0/close");
    s.frame();
    s.frame();
    CHECK(visible() == "01110");
    CHECK(folded == 0);
    CHECK_FALSE(s.has("stack/older"));
    run_to(s, s.ui.now() + 6.0);  // its five seconds are all there
    CHECK(dismissals == 3);
}

TEST_CASE("toolui toast: a count is shown and starts its time again") {
    int count = 1, dismissals = 0;
    bool kept = true;
    Stage s([&](Ui& ui) {
        toasts(ui, "stack", [&] {
            if (kept && toast(ui, "t", {.text = literal_text("Saved"), .seconds = 5.0, .count = count}).dismissed) {
                ++dismissals;
                kept = false;
            }
        });
    });
    CHECK_FALSE(s.has("stack/t/count"));
    run_to(s, s.ui.now() + 4.0);
    count = 2;
    s.frame();
    CHECK(s.has("stack/t/count"));
    run_to(s, s.ui.now() + 4.0);
    CHECK(dismissals == 0);
    run_to(s, s.ui.now() + 2.0);
    CHECK(dismissals == 1);
}

TEST_CASE("toolui toast: without a button the pointer goes through it, with one it does not") {
    int under = 0;
    bool withAction = false;
    Stage s([&](Ui& ui) {
        ButtonProps back;
        back.name = literal_text("Behind");
        back.layout.grow = 1.0f;
        under += button(ui, "behind", back).clicked ? 1 : 0;
        toasts(ui, "stack", [&] {
            ToastProps props;
            props.text = literal_text("Saved the scene");
            props.tone = Tone::Success;
            props.seconds = 0.0;
            props.count = 3;
            if (withAction) props.action = literal_text("Undo");
            toast(ui, "t", props);
        });
    });
    s.click_on("stack/t/text");
    s.frame();
    CHECK(under == 1);
    s.click_on("stack/t/icon");
    s.frame();
    CHECK(under == 2);
    withAction = true;
    s.frame();
    s.click_on("stack/t/text");
    s.frame();
    CHECK(under == 2);
}
