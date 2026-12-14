// The timed reveal of a Text (Text.revealSpeed): the plan (when each character starts), the system that advances it on the
// engine clock, its events, restart and skip, and a scene saved in the middle of a line. No GPU. How it is drawn is in
// text_effects_tests.cpp.
#include "test_util.h"

#include <cmath>
#include <string>
#include <vector>

#include "fa/render/text_reveal.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"

using namespace fa;
using namespace fa::test;

namespace {

Text& add_text(World& w, const char* id, const std::string& text, float speed,
               RenderSpace space = RenderSpace::Screen) {
    Entity e = make(w, id);
    Text& t = w.add<Text>(e);
    t.text = text;
    t.revealSpeed = speed;
    t.revealPause = 0.0f;
    t.space = space;
    return t;
}

Entity find(World& w, const char* id) { return w.find(id); }

std::vector<GameEvent> take_events(World& w) {
    std::vector<GameEvent> out = std::move(w.events().game);
    w.events().game.clear();
    return out;
}

int count_events(const std::vector<GameEvent>& ev, const char* name) {
    int n = 0;
    for (const GameEvent& g : ev) n += g.name == name ? 1 : 0;
    return n;
}

}  // namespace

TEST_CASE("text reveal: a character appears every 1 / revealSpeed seconds, and the plan ends with the last one") {
    Text t;
    t.text = "Hello";
    t.revealSpeed = 10.0f;
    t.revealPause = 0.0f;
    const TextRevealPlan p = text_reveal_plan(t);
    REQUIRE(p.clusters() == 5);
    for (int i = 0; i < 5; ++i) CHECK(p.start[std::size_t(i)] == doctest::Approx(0.1f * float(i)));
    CHECK(p.end == doctest::Approx(0.4f));  // style none: at rest the moment it starts
    CHECK(p.started(0.0f) == 1);
    CHECK(p.started(0.25f) == 3);
    CHECK(p.started(100.0f) == 5);
    t.revealStyle = TextRevealStyle::Fade;
    t.revealGlyphDuration = 0.3f;
    CHECK(text_reveal_plan(t).end == doctest::Approx(0.7f));  // the last character's own animation counts
    t.text = "";
    CHECK(text_reveal_plan(t).end == doctest::Approx(0.001f));  // never 0: a saved 0 means "not started"
}

TEST_CASE("text reveal: words and lines reveal together with their spaces; tags are not characters") {
    Text t;
    t.text = "ab cd  ef\ngh";
    t.revealSpeed = 2.0f;
    t.revealPause = 0.0f;
    t.revealBy = TextRevealUnit::Word;
    TextRevealPlan p = text_reveal_plan(t);
    REQUIRE(p.clusters() == 12);
    CHECK(p.start[0] == p.start[1]);  // "ab" and its space
    CHECK(p.start[2] == p.start[0]);
    CHECK(p.start[3] == doctest::Approx(0.5f));  // "cd"
    CHECK(p.start[5] == p.start[3]);
    CHECK(p.start[7] == doctest::Approx(1.0f));   // "ef" (after two spaces)
    CHECK(p.start[10] == doctest::Approx(1.5f));  // "gh" after the line break
    t.revealBy = TextRevealUnit::Line;
    p = text_reveal_plan(t);
    CHECK(p.start[0] == 0.0f);
    CHECK(p.start[9] == 0.0f);                    // the line break belongs to its line
    CHECK(p.start[10] == doctest::Approx(0.5f));  // the second line
    // every ideograph is a word
    t.text = "\xE4\xBD\xA0\xE5\xA5\xBD\xE5\x90\x97";
    t.revealBy = TextRevealUnit::Word;
    p = text_reveal_plan(t);
    CHECK(p.start[1] == doctest::Approx(0.5f));
    CHECK(p.start[2] == doctest::Approx(1.0f));
    // markup: [b] and [c:...] take no time; an icon is one character
    Text m;
    m.text = "[b]Hi[/b] [icon:x]";
    m.markup = true;
    m.revealSpeed = 10.0f;
    CHECK(text_reveal_plan(m).clusters() == 4);
    // a letter with its accent is one character
    Text a;
    a.text = "e\xCC\x81x";
    a.revealSpeed = 10.0f;
    CHECK(text_reveal_plan(a).clusters() == 2);
}

TEST_CASE("text reveal: a sentence pauses, a decimal point does not, closing quotes stay with their word") {
    Text t;
    t.text = "Wait. 3.5 \"No!\" ok";
    t.revealSpeed = 10.0f;
    t.revealPause = 1.0f;
    t.revealBy = TextRevealUnit::Word;
    const TextRevealPlan p = text_reveal_plan(t);
    // words: "Wait. " "3.5 " "\"No!\" " "ok"; a pause after the first and the third
    REQUIRE(p.clusters() == 18);
    CHECK(p.start[0] == 0.0f);
    CHECK(p.start[6] == doctest::Approx(0.1f + 1.0f));   // "3.5": one word later, plus the pause
    CHECK(p.start[10] == doctest::Approx(0.2f + 1.0f));  // no pause after "3.5"
    CHECK(p.start[16] == doctest::Approx(0.3f + 2.0f));  // after "No!" in its quotes
    t.revealBy = TextRevealUnit::Character;
    t.revealPause = 0.5f;
    t.text = "A?! B";
    const TextRevealPlan c = text_reveal_plan(t);
    CHECK(c.start[2] == doctest::Approx(0.2f));         // "!" comes straight after "?"
    CHECK(c.start[3] == doctest::Approx(0.3f + 0.5f));  // the space waits once, after the last mark
    CHECK(c.start[4] == doctest::Approx(0.4f + 0.5f));
    // revealPauseChars chooses the marks; "" turns the pauses off
    t.revealPauseChars = "?";
    CHECK(text_reveal_plan(t).start[3] == doctest::Approx(0.3f));  // "!" is not one, "?!" does not end in "?"
    t.revealPauseChars = "";
    CHECK(text_reveal_plan(t).start[4] == doctest::Approx(0.4f));
    // an ideographic stop pauses with no space after it
    t.revealPauseChars = ".,!?;:\xE3\x80\x82";
    t.text = "\xE4\xBD\xA0\xE3\x80\x82\xE5\xA5\xBD";
    CHECK(text_reveal_plan(t).start[2] == doctest::Approx(0.2f + 0.5f));
}

TEST_CASE("text reveal: the system advances revealElapsed with the frame time, up to the end, the same on every run") {
    auto run = [](const std::vector<float>& dts) {
        World w;
        Text& t = add_text(w, "box", "Hello", 10.0f);
        t.revealStyle = TextRevealStyle::Fade;
        t.revealGlyphDuration = 0.2f;
        for (float dt : dts) {
            update_text_reveal(w, dt, RenderSpace::Screen);
        }
        return w.get<Text>(find(w, "box"))->revealElapsed;
    };
    CHECK(run({0.1f, 0.1f, 0.05f}) == doctest::Approx(0.25f));
    CHECK(run({0.25f}) == run({0.1f, 0.15f}));
    CHECK(run({1.0f, 1.0f}) == doctest::Approx(0.6f));  // the end: the last start (0.4) + 0.2
    World w;
    add_text(w, "box", "Hello", 10.0f);
    update_text_reveal(w, 0.3f, RenderSpace::World);  // another space: untouched
    CHECK(w.get<Text>(find(w, "box"))->revealElapsed == 0.0f);
    w.get<Text>(find(w, "box"))->revealSpeed = 0.0f;  // no reveal: nothing moves
    update_text_reveal(w, 0.3f, RenderSpace::Screen);
    CHECK(w.get<Text>(find(w, "box"))->revealElapsed == 0.0f);
}

TEST_CASE("text reveal: the cached plan follows an edit of the text or of the speed in the middle of a reveal") {
    World w;
    add_text(w, "box", "Hello", 10.0f);
    const Entity e = find(w, "box");
    update_text_reveal(w, 0.25f, RenderSpace::Screen);
    TextRevealInfo a = text_reveal_info(w, e);
    CHECK(a.total == 5);
    CHECK(a.duration == doctest::Approx(0.4f));
    w.get<Text>(e)->text = "Hello there";  // a new text: the plan is the new one and the reveal starts again
    update_text_reveal(w, 0.1f, RenderSpace::Screen);
    TextRevealInfo b = text_reveal_info(w, e);
    CHECK(b.total == 11);
    CHECK(b.duration == doctest::Approx(1.0f));
    CHECK(b.elapsed == doctest::Approx(0.1f));
    w.get<Text>(e)->revealSpeed = 20.0f;  // the same text, another speed: another plan
    CHECK(text_reveal_info(w, e).duration == doctest::Approx(0.5f));
    w.get<Text>(e)->text = "Hello";  // back to a plan that was cached before: still the right one
    CHECK(text_reveal_info(w, e).total == 5);
    CHECK(text_reveal_info(w, e).duration == doctest::Approx(0.2f));
}

TEST_CASE("text reveal: the cached plan follows every field that shapes it and survives its eviction") {
    World w;
    add_text(w, "box", "Hello there. [b]Bold[/b] words!\nSecond line.", 10.0f);
    const Entity e = find(w, "box");
    w.get<Text>(e)->revealPause = 0.2f;
    // The cached answer (text_reveal_info) must equal the uncached plan of the same Text, whatever the field changed.
    const auto same = [&]() {
        const Text& t = *w.get<Text>(e);
        const TextRevealPlan plan = text_reveal_plan(t);
        const TextRevealInfo info = text_reveal_info(w, e);
        return info.total == plan.clusters() && info.duration == plan.end;
    };
    CHECK(same());
    const int plain = text_reveal_info(w, e).total;
    w.get<Text>(e)->markup = true;  // the tags are not characters any more
    CHECK(same());
    CHECK(text_reveal_info(w, e).total < plain);
    const float markupEnd = text_reveal_info(w, e).duration;
    w.get<Text>(e)->revealPauseChars = "";  // no sentence pauses: shorter
    CHECK(same());
    CHECK(text_reveal_info(w, e).duration < markupEnd);
    w.get<Text>(e)->revealPauseChars = ".,!?";
    CHECK(same());
    CHECK(text_reveal_info(w, e).duration == doctest::Approx(markupEnd));
    w.get<Text>(e)->revealPause = 1.0f;
    CHECK(same());
    CHECK(text_reveal_info(w, e).duration > markupEnd);
    w.get<Text>(e)->revealBy = TextRevealUnit::Word;
    CHECK(same());
    const float byWord = text_reveal_info(w, e).duration;
    w.get<Text>(e)->revealBy = TextRevealUnit::Line;
    CHECK(same());
    CHECK(text_reveal_info(w, e).duration < byWord);
    w.get<Text>(e)->revealBy = TextRevealUnit::Character;
    w.get<Text>(e)->revealStyle = TextRevealStyle::Pop;
    w.get<Text>(e)->revealGlyphDuration = 0.5f;
    CHECK(same());
    const float popEnd = text_reveal_info(w, e).duration;
    w.get<Text>(e)->revealGlyphDuration = 0.1f;
    CHECK(same());
    CHECK(text_reveal_info(w, e).duration < popEnd);
    // Past 256 different plans the cache starts again: every answer is still the uncached one, also for a plan seen before.
    for (int i = 0; i < 600; ++i) {
        w.get<Text>(e)->text = "line number " + std::to_string(i) + " of many";
        CHECK(same());
    }
    w.get<Text>(e)->text = "line number 0 of many";
    CHECK(same());
    w.get<Text>(e)->text = "line number 599 of many";
    CHECK(same());
}

TEST_CASE("text reveal: world-space and screen-space texts run on their own calls") {
    World w;
    add_text(w, "ui", "abcd", 10.0f, RenderSpace::Screen);
    add_text(w, "world", "abcd", 10.0f, RenderSpace::World);
    update_text_reveal(w, 0.2f, RenderSpace::World);
    CHECK(w.get<Text>(find(w, "world"))->revealElapsed == doctest::Approx(0.2f));
    CHECK(w.get<Text>(find(w, "ui"))->revealElapsed == 0.0f);
    update_text_reveal(w, 0.1f, RenderSpace::Screen);
    CHECK(w.get<Text>(find(w, "ui"))->revealElapsed == doctest::Approx(0.1f));
    CHECK(w.get<Text>(find(w, "world"))->revealElapsed == doctest::Approx(0.2f));
}

TEST_CASE("text reveal: events, restart on a new text, skip, and replay by setting revealElapsed back") {
    World w;
    Text& t = add_text(w, "box", "Hi!", 10.0f);
    t.revealCharEvents = true;
    update_text_reveal(w, 0.0f, RenderSpace::Screen);
    std::vector<GameEvent> ev = take_events(w);
    REQUIRE(count_events(ev, "textRevealChar") == 1);  // the first character is there at 0
    CHECK(ev[0].data["index"].get<int>() == 0);
    CHECK(ev[0].data["char"].get<std::string>() == "H");
    update_text_reveal(w, 0.35f, RenderSpace::Screen);  // end at 0.2: two more characters in one step, one event
    ev = take_events(w);
    REQUIRE(count_events(ev, "textRevealChar") == 1);
    CHECK(ev[0].data["count"].get<int>() == 2);
    CHECK(ev[0].data["index"].get<int>() == 2);
    CHECK(ev[0].data["char"].get<std::string>() == "!");
    REQUIRE(count_events(ev, "textRevealed") == 1);
    CHECK(ev[1].data["id"].get<std::string>() == w.id_of(find(w, "box")));
    CHECK(w.get<Text>(find(w, "box"))->revealElapsed == doctest::Approx(0.2f));
    update_text_reveal(w, 1.0f, RenderSpace::Screen);  // finished: nothing again
    CHECK(take_events(w).empty());
    // a new text restarts it
    w.get<Text>(find(w, "box"))->text = "Hey";
    update_text_reveal(w, 0.1f, RenderSpace::Screen);
    CHECK(w.get<Text>(find(w, "box"))->revealElapsed == doctest::Approx(0.1f));
    ev = take_events(w);
    CHECK(count_events(ev, "textRevealed") == 0);
    CHECK(text_reveal_info(w, find(w, "box")).revealing);
    // skip: everything now, the end is announced, the characters that had not shown are counted
    take_events(w);
    CHECK(text_reveal_skip(w, find(w, "box")));
    ev = take_events(w);
    CHECK(count_events(ev, "textRevealed") == 1);
    CHECK(ev[0].data["count"].get<int>() == 1);
    CHECK_FALSE(text_reveal_info(w, find(w, "box")).revealing);
    CHECK(text_reveal_info(w, find(w, "box")).revealed == 3);
    CHECK(text_reveal_skip(w, find(w, "box")));  // again: no second event
    CHECK(take_events(w).empty());
    // restart; and revealElapsed set back replays too
    CHECK(text_reveal_restart(w, find(w, "box")));
    TextRevealInfo i = text_reveal_info(w, find(w, "box"));
    CHECK(i.revealing);
    CHECK(i.elapsed == 0.0f);
    take_events(w);
    update_text_reveal(w, 1.0f, RenderSpace::Screen);
    CHECK(count_events(take_events(w), "textRevealed") == 1);
    w.get<Text>(find(w, "box"))->revealElapsed = 0.0f;
    update_text_reveal(w, 1.0f, RenderSpace::Screen);
    CHECK(count_events(take_events(w), "textRevealed") == 1);
    // a Text without a reveal
    w.get<Text>(find(w, "box"))->revealSpeed = 0.0f;
    CHECK_FALSE(text_reveal_skip(w, find(w, "box")));
    CHECK_FALSE(text_reveal_info(w, find(w, "box")).enabled);
}

TEST_CASE("text reveal: a bad revealElapsed is repaired, a huge one lands on the end") {
    World w;
    Text& t = add_text(w, "box", "abcd", 10.0f);
    t.revealElapsed = std::nanf("");
    update_text_reveal(w, 0.1f, RenderSpace::Screen);
    CHECK(w.get<Text>(find(w, "box"))->revealElapsed == doctest::Approx(0.1f));
    w.get<Text>(find(w, "box"))->revealElapsed = 1.0e9f;
    update_text_reveal(w, 0.1f, RenderSpace::Screen);
    CHECK(w.get<Text>(find(w, "box"))->revealElapsed == doctest::Approx(0.3f));
}

TEST_CASE("text reveal: a scene saved in the middle of a line goes on from there, without repeating events") {
    World a;
    Text& t = add_text(a, "box", "Hello", 10.0f);
    t.revealCharEvents = true;
    update_text_reveal(a, 0.25f, RenderSpace::Screen);
    take_events(a);
    const Json saved = save_scene(a);
    World b;
    load_scene(b, saved, "reveal");
    const Text* loaded = b.get<Text>(find(b, "box"));
    REQUIRE(loaded);
    CHECK(loaded->revealElapsed == doctest::Approx(0.25f));
    CHECK(loaded->revealSpeed == 10.0f);
    CHECK(loaded->revealSeen == 0);  // the runtime state is not saved
    update_text_reveal(b, 0.0f, RenderSpace::Screen);
    CHECK(b.get<Text>(find(b, "box"))->revealElapsed == doctest::Approx(0.25f));  // adopted, not restarted
    CHECK(take_events(b).empty());
    update_text_reveal(b, 0.05f, RenderSpace::Screen);
    const std::vector<GameEvent> ev = take_events(b);
    REQUIRE(count_events(ev, "textRevealChar") == 1);
    CHECK(ev[0].data["index"].get<int>() == 3);  // 0.3 s: the fourth character, the third was announced before the save
    update_text_reveal(b, 1.0f, RenderSpace::Screen);
    CHECK(count_events(take_events(b), "textRevealed") == 1);
    // a scene saved after the end loads as finished: no second "textRevealed"
    const Json done = save_scene(b);
    World c;
    load_scene(c, done, "reveal");
    update_text_reveal(c, 0.5f, RenderSpace::Screen);
    CHECK(take_events(c).empty());
}

TEST_CASE("text reveal: the look of a character: fade, pop with overshoot, slides, reduce motion is a fade") {
    using S = TextRevealStyle;
    CHECK(text_reveal_glyph(S::None, 0.0f, false).alpha == 1.0f);
    CHECK(text_reveal_glyph(S::Fade, 0.25f, false).alpha == doctest::Approx(0.25f));
    CHECK(text_reveal_glyph(S::Fade, 0.25f, false).scale == 1.0f);
    const TextGlyphReveal early = text_reveal_glyph(S::Pop, 0.2f, false);
    CHECK(early.scale < 1.0f);
    CHECK(early.scale > 0.0f);
    CHECK(text_reveal_glyph(S::Pop, 0.8f, false).scale > 1.0f);  // the overshoot
    CHECK(text_reveal_glyph(S::Pop, 1.0f, false).scale == 1.0f);
    CHECK(text_reveal_glyph(S::SlideUp, 0.0f, false).dy < 0.0f);
    CHECK(text_reveal_glyph(S::SlideDown, 0.0f, false).dy > 0.0f);
    CHECK(text_reveal_glyph(S::SlideUp, 1.0f, false).dy == 0.0f);
    for (S s : {S::Pop, S::SlideUp, S::SlideDown}) {
        const TextGlyphReveal r = text_reveal_glyph(s, 0.4f, true);
        CHECK(r.scale == 1.0f);
        CHECK(r.dy == 0.0f);
        CHECK(r.alpha == doctest::Approx(0.4f));
    }
}

TEST_CASE(
    "text reveal: a text of one character, or none, that ended before a save does not announce its end again on load") {
    for (const char* text : {"A", ""}) {
        World a;
        add_text(a, "box", text, 10.0f);
        update_text_reveal(a, 0.0f, RenderSpace::Screen);  // the settle before the first draw
        CHECK(count_events(take_events(a), "textRevealed") == 0);
        update_text_reveal(a, 0.5f, RenderSpace::Screen);
        CHECK(count_events(take_events(a), "textRevealed") == 1);
        const Json saved = save_scene(a);
        World b;
        load_scene(b, saved, "reveal");
        update_text_reveal(b, 0.0f, RenderSpace::Screen);
        update_text_reveal(b, 0.5f, RenderSpace::Screen);
        CHECK(take_events(b).empty());
        CHECK_FALSE(text_reveal_info(b, find(b, "box")).revealing);
    }
}

TEST_CASE("text reveal: a text no step has touched is drawn whole, a restarted one is not") {
    Text t;
    t.text = "Hello";
    t.revealSpeed = 10.0f;
    float elapsed = -1;
    CHECK_FALSE(text_reveal_draw_time(t, elapsed));  // the editor's edit view: no step ever runs
    t.revealElapsed = 0.2f;                          // a saved scene: goes on from there
    CHECK(text_reveal_draw_time(t, elapsed));
    CHECK(elapsed == doctest::Approx(0.2f));
    World w;
    add_text(w, "box", "Hello", 10.0f);
    Text* live = w.get<Text>(find(w, "box"));
    CHECK_FALSE(text_reveal_draw_time(*live, elapsed));
    update_text_reveal(w, 0.0f, RenderSpace::Screen);  // the settle of the engine: hidden from the first draw on
    CHECK(text_reveal_draw_time(*live, elapsed));
    CHECK(elapsed == 0.0f);
}
