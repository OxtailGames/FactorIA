// UiMotion: declared transitions played by UiSystem::update (engine/ui/src/motion.cpp).
#include <doctest.h>

#include <cmath>

#include "fa/scene/serialize.h"
#include "fa/ui/ui.h"

using namespace fa;

#include "ui_fixture.h"

namespace {
using fa_ui_test::Ui;

UiMotion& motion_on(Ui& t, Entity e) { return t.w.has<UiMotion>(e) ? *t.w.get<UiMotion>(e) : t.w.add<UiMotion>(e); }
World::UiMotionPose pose(Ui& t, Entity e) { return t.w.ui_motion_pose(e); }
}  // namespace

TEST_CASE("ui motion: appear plays and ends at the authored values") {
    Ui t;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.appear = UiMotionPreset::SlideUp;
    m.appearDuration = 0.25f;
    const Rect rest = t.rect(b);
    t.frame();
    CHECK(pose(t, b).offset.y > 40.0f);  // still near its start, 64 px below
    CHECK(t.rect(b).y > rest.y + 40.0f);
    CHECK(t.w.get<Transform>(b)->position.y == 30.0f);  // the authored position is untouched
    t.frame(8);
    const float mid = pose(t, b).offset.y;
    CHECK(mid > 0.0f);
    CHECK(mid < 40.0f);
    t.frame(20);  // 0.45 s in
    CHECK(pose(t, b).identity());
    CHECK(t.rect(b).y == doctest::Approx(rest.y));
    CHECK_FALSE(t.w.any_ui_motion_pose());
}

TEST_CASE("ui motion: fade appear starts transparent, delay holds it there") {
    Ui t;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.appear = UiMotionPreset::Fade;
    m.appearDuration = 0.25f;
    m.appearDelay = 0.5f;
    t.frame(16);  // 0.25 s: still waiting
    CHECK(pose(t, b).alpha == 0.0f);
    t.frame(24);  // 0.625 s: 0.125 s into the fade
    CHECK(pose(t, b).alpha > 0.1f);
    CHECK(pose(t, b).alpha < 1.0f);
    t.frame(20);
    CHECK(pose(t, b).alpha == 1.0f);
}

TEST_CASE("ui motion: stagger shows the children one after another, in sibling order") {
    Ui t;
    Entity p = t.add<Panel>("p", {0, 0}, {300, 100});
    motion_on(t, p).stagger = 0.25f;
    Entity a = t.button("a", {0, 0}, {50, 20}, p), b = t.button("b", {0, 30}, {50, 20}, p),
           c = t.button("c", {0, 60}, {50, 20}, p);
    for (Entity e : {a, b, c}) {
        UiMotion& m = motion_on(t, e);
        m.appear = UiMotionPreset::Fade;
        m.appearDuration = 0.25f;
    }
    t.frame(8);  // 0.125 s
    CHECK(pose(t, a).alpha > 0.0f);
    CHECK(pose(t, b).alpha == 0.0f);
    CHECK(pose(t, c).alpha == 0.0f);
    t.frame(24);  // 0.5 s: b is done, c just started
    CHECK(pose(t, a).alpha == 1.0f);
    CHECK(pose(t, b).alpha > 0.0f);
    CHECK(pose(t, c).alpha >= 0.0f);
    CHECK(pose(t, c).alpha < pose(t, b).alpha);
}

TEST_CASE("ui motion: hover and press follow the pointer, and replace the instant look") {
    Ui t;
    Entity b = t.button("b", {40, 30}, {80, 20});
    UiMotion& m = motion_on(t, b);
    m.hover = UiMotionPreset::Scale;
    m.hoverDuration = 0.125f;
    m.press = UiMotionPreset::Scale;
    m.pressDuration = 0.125f;
    t.frame(2);
    CHECK_FALSE(t.w.any_ui_motion_pose());
    t.in.on_mouse_move({60, 40});
    t.frame(16);  // 0.25 s
    CHECK(pose(t, b).scale.x == doctest::Approx(1.06f));
    t.in.on_mouse_button(MouseButton::Left, true);
    t.frame(16);
    CHECK(pose(t, b).scale.x == doctest::Approx(0.94f));
    t.in.on_mouse_button(MouseButton::Left, false);
    t.frame(1);
    t.in.on_mouse_move({300, 170});
    t.frame(16);
    CHECK(pose(t, b).identity());
}

TEST_CASE("ui motion: an Interactable state drives hover") {
    Ui t;
    Entity e = t.w.create("i", "i");
    t.w.add<Interactable>(e);
    UiMotion& m = motion_on(t, e);
    m.disabled = UiMotionPreset::Fade;
    m.disabledDuration = 0.0f;
    t.frame(2);
    CHECK(pose(t, e).identity());
    t.w.get<Interactable>(e)->enabled = false;
    t.frame(2);
    CHECK(pose(t, e).alpha == doctest::Approx(0.5f));
    t.w.get<Interactable>(e)->enabled = true;
    t.frame(2);
    CHECK(pose(t, e).identity());
}

TEST_CASE("ui motion: leave then hide, destroy or stay") {
    Ui t;
    Entity h = t.button("h", {0, 0}), d = t.button("d", {0, 30}), n = t.button("n", {0, 60});
    for (Entity e : {h, d, n}) {
        UiMotion& m = motion_on(t, e);
        m.leave = UiMotionPreset::Fade;
        m.leaveDuration = 0.125f;
    }
    motion_on(t, d).onLeave = UiMotionOnLeave::Destroy;
    motion_on(t, n).onLeave = UiMotionOnLeave::None;
    t.frame(2);
    for (Entity e : {h, d, n}) t.w.get<UiMotion>(e)->leaving = true;
    t.frame(4);
    CHECK(t.w.active_in_hierarchy(h));
    CHECK(pose(t, h).alpha < 1.0f);
    CHECK(pose(t, h).alpha > 0.0f);
    t.frame(8);
    CHECK_FALSE(t.w.info(h).active);
    CHECK_FALSE(t.w.get<UiMotion>(h)->leaving);
    CHECK(pose(t, h).identity());
    CHECK(t.w.pending_destroy(d));
    CHECK(pose(t, n).alpha == 0.0f);
    CHECK(t.w.info(n).active);
    // shown again: the appear plays once more
    UiMotion& hm = *t.w.get<UiMotion>(h);
    hm.appear = UiMotionPreset::Fade;
    hm.appearDuration = 0.25f;
    t.w.set_active(h, true);
    t.frame(1);
    CHECK(pose(t, h).alpha < 1.0f);
}

TEST_CASE("ui motion: reduce motion turns a slide into a short fade") {
    Ui t;
    t.w.feel().reduceMotionSetting = true;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.appear = UiMotionPreset::SlideUp;
    m.appearDuration = 1.0f;
    m.hover = UiMotionPreset::Pop;
    t.frame(2);
    CHECK(pose(t, b).offset.y == 0.0f);
    CHECK(pose(t, b).alpha < 1.0f);
    t.frame(12);  // 0.22 s: the fade lasts 0.15 s
    CHECK(pose(t, b).identity());
    t.in.on_mouse_move({60, 40});
    t.frame(16);
    CHECK(pose(t, b).identity());  // a hover pop does nothing
}

TEST_CASE("ui motion: the same dt sequence gives the same values") {
    auto run = [] {
        Ui t;
        Entity b = t.button("b", {40, 30});
        UiMotion& m = motion_on(t, b);
        m.appear = UiMotionPreset::Pop;
        m.hover = UiMotionPreset::Bounce;
        std::vector<float> out;
        for (int i = 0; i < 30; ++i) {
            if (i == 10) t.in.on_mouse_move({60, 40});
            t.frame();
            const World::UiMotionPose p = pose(t, b);
            out.insert(out.end(), {p.offset.x, p.offset.y, p.scale.x, p.scale.y, p.alpha});
        }
        return out;
    };
    const std::vector<float> a = run(), b = run();
    CHECK(a == b);
    bool moved = false;
    for (float v : a) moved = moved || v != a[0];
    CHECK(moved);
}

TEST_CASE("ui motion: a scene saved during a transition holds the authored values") {
    Ui t;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.appear = UiMotionPreset::SlideLeft;
    m.hover = UiMotionPreset::Fade;
    const Json before = save_scene(t.w);
    t.frame(3);
    REQUIRE_FALSE(pose(t, b).identity());
    const Json during = save_scene(t.w);
    CHECK(before.dump() == during.dump());
    CHECK(during.dump().find("leaving") == std::string::npos);
}

TEST_CASE("ui motion: settle_motion finishes everything") {
    Ui t;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.appear = UiMotionPreset::SlideRight;
    m.appearDelay = 2.0f;
    t.frame();
    CHECK(pose(t, b).offset.x != 0.0f);
    t.ui.settle_motion(t.w);
    CHECK(pose(t, b).identity());
}

TEST_CASE("ui motion: valueChanged goes out and back, and ends at rest with no jump") {
    Ui t;
    Entity e = t.w.create("tg", "tg");
    Toggle& tg = t.w.add<Toggle>(e);
    t.w.get<Transform>(e)->position = {40, 30, 0};
    UiMotion& m = motion_on(t, e);
    m.valueChanged = UiMotionPreset::Pop;
    m.valueChangedDuration = 0.5f;
    t.frame(2);
    CHECK(pose(t, e).identity());
    tg.value = true;
    float peak = 1.0f, last = 1.0f, prev = 1.0f;
    for (int i = 0; i < 60; ++i) {
        t.frame();
        prev = last;
        last = pose(t, e).scale.x;
        peak = std::max(peak, last);
    }
    CHECK(peak > 1.02f);
    CHECK(pose(t, e).identity());
    CHECK(std::fabs(prev - 1.0f) < 0.02f);  // the frames before the end are already near rest
}

TEST_CASE("ui motion: under reduce motion a disabled transition that cannot play keeps its record empty") {
    Ui t;
    t.w.feel().reduceMotionSetting = true;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.disabled = UiMotionPreset::Scale;
    t.w.get<Button>(b)->interactable = false;
    t.frame(10);
    CHECK(pose(t, b)
              .identity());  // ui2d then draws the instant half-alpha look (render test: ui_motion_render_tests.cpp)
}

TEST_CASE("ui motion: a leave cut short by a deactivation does not replay when shown again") {
    Ui t;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.leave = UiMotionPreset::Fade;
    m.leaveDuration = 5.0f;
    m.onLeave = UiMotionOnLeave::Hide;
    t.frame(2);
    m.leaving = true;
    t.frame(5);
    CHECK(pose(t, b).alpha < 1.0f);
    t.w.set_active(b, false);
    t.frame(2);
    CHECK_FALSE(t.w.get<UiMotion>(b)->leaving);
    t.w.set_active(b, true);
    t.frame(2);
    CHECK_FALSE(t.w.get<UiMotion>(b)->leaving);
    CHECK(pose(t, b).alpha > 0.9f);
}

TEST_CASE("ui motion: the hit area ignores the motion scale and keeps the offset") {
    Ui t;
    Entity b = t.button("b", {40, 30}, {80, 20});
    UiMotion& m = motion_on(t, b);
    m.press = UiMotionPreset::Scale;
    m.pressAmount = 0.5f;  // the button shrinks to half
    m.pressDuration = 0.0f;
    t.frame(2);
    t.in.on_mouse_move({41, 31});  // at the edge of the full-size rectangle
    t.frame(2);
    t.in.on_mouse_button(MouseButton::Left, true);
    t.frame(4);
    CHECK(pose(t, b).scale.x == doctest::Approx(0.5f));
    CHECK(t.w.get<Button>(b)->hovered);  // the pointer did not lose the button
    World::UiMotionPose p;
    p.scale = {0.5f, 0.5f};
    t.w.set_ui_motion_pose(b, p);
    CHECK(ui_contains(t.w, b, t.design, {41, 31}));
    p.offset = {100, 0};
    p.scale = {1, 1};
    t.w.set_ui_motion_pose(b, p);
    CHECK_FALSE(ui_contains(t.w, b, t.design, {41, 31}));
    CHECK(ui_contains(t.w, b, t.design, {141, 31}));
}

TEST_CASE("ui motion: the preview functions sample a transition without touching the world") {
    Ui t;
    Entity b = t.button("b", {40, 30});
    UiMotion& m = motion_on(t, b);
    m.appear = UiMotionPreset::SlideUp;
    m.appearDuration = 0.5f;
    m.hover = UiMotionPreset::Scale;
    m.hoverAmount = 0.2f;
    m.hoverDuration = 0.1f;
    m.press = UiMotionPreset::Shake;
    m.pressDuration = 0.2f;
    CHECK(ui_motion_preview_length(t.w, b, 0) == doctest::Approx(0.5f));
    CHECK(ui_motion_preview_length(t.w, b, 1) == 0.0f);                   // no leave preset
    CHECK(ui_motion_preview_length(t.w, b, 2) == doctest::Approx(0.6f));  // on 0.1 s, held 0.4 s, off 0.1 s
    CHECK(ui_motion_preview_length(t.w, b, 3) == doctest::Approx(0.2f));  // a shake plays once
    CHECK(ui_motion_preview_pose(t.w, b, 0, 0.0f).offset.y > 60.0f);      // starts 64 px away, moving up
    CHECK(ui_motion_preview_pose(t.w, b, 0, 0.5f).identity());
    CHECK(ui_motion_preview_pose(t.w, b, 2, 0.3f).scale.x == doctest::Approx(1.2f));  // held
    CHECK(ui_motion_preview_pose(t.w, b, 2, 0.7f).identity());
    CHECK(ui_motion_preview_pose(t.w, b, 1, 0.1f).identity());
    CHECK_FALSE(t.w.any_ui_motion_pose());  // nothing was written
    // The stagger of the parent delays the appear of its second child.
    Entity parent = t.add<Panel>("row", {0, 0}, {100, 100});
    motion_on(t, parent).stagger = 0.1f;
    Entity c1 = t.button("c1", {0, 0}, {80, 20}, parent), c2 = t.button("c2", {0, 0}, {80, 20}, parent);
    motion_on(t, c1).appear = UiMotionPreset::Fade;
    motion_on(t, c2).appear = UiMotionPreset::Fade;
    CHECK(ui_motion_preview_length(t.w, c2, 0) == doctest::Approx(0.25f + 0.1f));
    CHECK(ui_motion_preview_length(t.w, c1, 0) == doctest::Approx(0.25f));
}

TEST_CASE("ui motion: with several states at once the priority is disabled, pressed, hover, focused") {
    Ui t;
    Entity b = t.button("b", {40, 30}, {80, 20});
    t.w.get<Button>(b)->autoFocus = true;
    UiMotion& m = motion_on(t, b);
    m.focus = UiMotionPreset::Fade;  // focus shows as an alpha, hover and press as a scale: told apart in the pose
    m.focusDuration = 0.0f;
    m.hover = UiMotionPreset::Scale;
    m.hoverDuration = 0.0f;
    m.press = UiMotionPreset::Scale;
    m.pressDuration = 0.0f;
    m.disabled = UiMotionPreset::SlideUp;
    m.disabledDuration = 0.0f;
    t.frame(4);
    REQUIRE(t.w.get<Button>(b)->focused);
    CHECK(pose(t, b).alpha < 1.0f);  // focused alone: the focus pose
    CHECK(pose(t, b).scale.x == doctest::Approx(1.0f));
    t.in.on_mouse_move({60, 40});
    t.frame(4);
    CHECK(pose(t, b).scale.x == doctest::Approx(1.06f));  // hover wins over focus: the focus pose is gone
    CHECK(pose(t, b).alpha == doctest::Approx(1.0f));
    t.in.on_mouse_button(MouseButton::Left, true);
    t.frame(4);
    CHECK(pose(t, b).scale.x == doctest::Approx(0.94f));  // press wins over hover and focus
    CHECK(pose(t, b).alpha == doctest::Approx(1.0f));
    t.w.get<Button>(b)->interactable = false;
    t.frame(4);
    CHECK(pose(t, b).scale.x == doctest::Approx(1.0f));  // disabled wins over everything
    CHECK(pose(t, b).offset.y != 0.0f);
    t.w.get<Button>(b)->interactable = true;
    t.in.on_mouse_button(MouseButton::Left, false);
    t.frame(4);
    CHECK(pose(t, b).scale.x == doctest::Approx(1.06f));  // back to hover
    t.in.on_mouse_move({300, 170});
    t.frame(4);
    CHECK(pose(t, b).alpha < 1.0f);  // the pointer left: focus shows again
    CHECK(pose(t, b).scale.x == doctest::Approx(1.0f));
}

TEST_CASE("ui motion: a moved or scaled element in a layout does not push its neighbours") {
    Ui t;
    Entity panel = t.add<Panel>("p", {100, 50}, {200, 150});
    Panel& p = *t.w.get<Panel>(panel);
    p.layout = UiLayout::Column;
    p.spacing = 10;
    p.padding = {10, 10, 10, 10};
    p.align = UiAlign::Start;
    Entity a = t.button("a", {0, 0}, {100, 20}, panel), b = t.button("b", {0, 0}, {60, 30}, panel);
    t.frame(2);
    const Rect rb = t.rect(b), ra = t.rect(a);
    UiMotion& m = motion_on(t, a);
    m.appear = UiMotionPreset::SlideUp;
    m.appearDuration = 0.5f;
    m.hover = UiMotionPreset::Scale;
    m.hoverAmount = 0.5f;
    m.hoverDuration = 0.0f;
    Entity c = t.button("c", {0, 0}, {60, 30}, panel);
    t.w.set_active(a, false);
    t.w.set_active(a, true);  // the appear plays now
    t.frame(1);
    const Rect rb2 = t.rect(b);
    CHECK(pose(t, a).offset.y > 10.0f);
    CHECK(t.rect(a).y > ra.y + 10.0f);  // a moves
    CHECK(rb2.x == doctest::Approx(rb.x));
    CHECK(rb2.y == doctest::Approx(rb.y));
    t.frame(40);
    t.in.on_mouse_move({ra.x + 5, ra.y + 5});
    t.frame(4);
    CHECK(pose(t, a).scale.x > 1.1f);  // hovered and grown
    CHECK(t.rect(b).x == doctest::Approx(rb.x));
    CHECK(t.rect(b).y == doctest::Approx(rb.y));
    CHECK(t.rect(c).y == doctest::Approx(rb.y + rb.h + 10.0f));
}

TEST_CASE("ui motion: onLeave destroy of a parent whose children are mid-leave cleans everything up") {
    Ui t;
    Entity p = t.add<Panel>("p", {0, 0}, {200, 100});
    Entity a = t.button("a", {0, 0}, {50, 20}, p), b = t.button("b", {0, 30}, {50, 20}, p);
    UiMotion& pm = motion_on(t, p);
    pm.leave = UiMotionPreset::Fade;
    pm.leaveDuration = 0.125f;
    pm.onLeave = UiMotionOnLeave::Destroy;
    for (Entity e : {a, b}) {
        UiMotion& m = motion_on(t, e);
        m.leave = UiMotionPreset::Fade;
        m.leaveDuration = 1.0f;  // outlasts the parent
        m.onLeave = UiMotionOnLeave::Destroy;
    }
    t.frame(2);
    for (Entity e : {p, a, b}) t.w.get<UiMotion>(e)->leaving = true;
    t.frame(4);
    CHECK(t.w.alive(p));
    CHECK(pose(t, a).alpha < 1.0f);
    t.frame(8);  // the parent's leave ends: it is destroyed with its children
    CHECK((!t.w.alive(p) || t.w.pending_destroy(p)));
    t.frame(4);
    CHECK(t.w.pending_destroy(a));  // the children go with it, whatever their own leave had left
    CHECK(t.w.pending_destroy(b));
    t.w.flush();  // the engine flushes at the end of its frame
    CHECK_FALSE(t.w.alive(p));
    CHECK_FALSE(t.w.alive(a));
    CHECK_FALSE(t.w.alive(b));
    CHECK_FALSE(t.w.any_ui_motion_pose());
    t.frame(70);  // nothing is left to play, nothing crashes
    CHECK_FALSE(t.w.any_ui_motion_pose());
}

TEST_CASE("ui motion: nested panels with stagger appear one after another, each level on its own delay") {
    Ui t;
    Entity root = t.add<Panel>("root", {0, 0}, {300, 170});
    motion_on(t, root).stagger = 0.25f;
    Entity q1 = t.add<Panel>("q1", {0, 0}, {140, 80}, root), q2 = t.add<Panel>("q2", {150, 0}, {140, 80}, root);
    Entity a1 = t.button("a1", {0, 0}, {50, 20}, q1), b1 = t.button("b1", {0, 30}, {50, 20}, q1),
           a2 = t.button("a2", {0, 0}, {50, 20}, q2), b2 = t.button("b2", {0, 30}, {50, 20}, q2);
    for (Entity q : {q1, q2}) {
        UiMotion& m = motion_on(t, q);
        m.appear = UiMotionPreset::Fade;
        m.appearDuration = 0.25f;
        m.stagger = 0.25f;
    }
    for (Entity e : {a1, b1, a2, b2}) {
        UiMotion& m = motion_on(t, e);
        m.appear = UiMotionPreset::Fade;
        m.appearDuration = 0.25f;
    }
    t.frame(8);  // 0.125 s: the first panel and its first button run, the rest wait
    CHECK(pose(t, q1).alpha > 0.0f);
    CHECK(pose(t, a1).alpha > 0.0f);
    CHECK(pose(t, b1).alpha == 0.0f);
    CHECK(pose(t, q2).alpha == 0.0f);
    CHECK(pose(t, a2).alpha > 0.0f);  // its parent waits, but the first child of a panel has no delay of its own
    CHECK(pose(t, b2).alpha == 0.0f);
    t.frame(32);  // 0.625 s
    CHECK(pose(t, q1).alpha == 1.0f);
    CHECK(pose(t, b1).alpha == 1.0f);
    CHECK(pose(t, q2).alpha > 0.0f);  // started at 0.25 s
    CHECK(pose(t, b2).alpha > 0.0f);  // started at 0.25 s
    t.frame(40);
    CHECK_FALSE(t.w.any_ui_motion_pose());
}

TEST_CASE(
    "ui motion: the preview pose at time t is the pose the running update gives after t seconds, stagger included") {
    Ui t;
    Entity row = t.add<Panel>("row", {0, 0}, {200, 100});
    motion_on(t, row).stagger = 0.1f;
    Entity c1 = t.button("c1", {0, 0}, {80, 20}, row), c2 = t.button("c2", {0, 20}, {80, 20}, row);
    for (const Entity c : {c1, c2}) {
        UiMotion& m = motion_on(t, c);
        m.appear = UiMotionPreset::SlideUp;
        m.appearDuration = 0.4f;
    }
    for (int n = 1; n <= 24; ++n) {
        t.frame();
        const float at = float(n) * t.dt;  // the frame that just ran has moved appearT to n * dt
        for (const Entity c : {c1, c2}) {
            const World::UiMotionPose live = pose(t, c);
            const World::UiMotionPose prev = ui_motion_preview_pose(t.w, c, 0, at);
            CHECK(live.offset.x == doctest::Approx(prev.offset.x).epsilon(1e-4));
            CHECK(live.offset.y == doctest::Approx(prev.offset.y).epsilon(1e-4));
            CHECK(live.scale.x == doctest::Approx(prev.scale.x).epsilon(1e-4));
            CHECK(live.alpha == doctest::Approx(prev.alpha).epsilon(1e-4));
        }
    }
}
