// The layout: rows and columns, sharing of the space, texts, scroll areas and overlays, in whole pixels.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <random>
#include <string>
#include <vector>

#include "toolui_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

NodeDesc growing(float grow) {
    NodeDesc d;
    d.layout.width = 0;
    d.layout.height = 10;
    d.layout.grow = grow;
    return d;
}

}  // namespace

TEST_CASE("toolui layout: a column places its children with padding and gap") {
    Window w;
    w.build([](Ui& ui) {
        Layout column = sized(200, 100);
        column.padding(Space::X8).gap = Space::X4;
        ui.column("c", column);
        ui.leaf("a", box(kAuto, 20));
        ui.leaf("b", box(50, 30));
        ui.close();
    });
    CHECK_RECT(w.at("c").rect, 0, 0, 200, 100);
    CHECK_RECT(w.at("c/a").rect, 8, 8, 184, 20);
    CHECK_RECT(w.at("c/b").rect, 8, 32, 50, 30);
    CHECK_RECT(w.ui.nodes()[0].rect, 0, 0, 800, 600);
}

TEST_CASE("toolui layout: in a narrow column a width with a smaller minimum gives way, a plain one is kept") {
    Window w;
    w.build([](Ui& ui) {
        ui.column("c", sized(100, 100));
        NodeDesc yields = box(160, 20);
        yields.layout.minWidth = 40;
        ui.leaf("yields", yields);
        ui.leaf("kept", box(160, 20));
        NodeDesc least = box(160, 20);
        least.layout.minWidth = 120;
        ui.leaf("least", least);
        ui.close();
    });
    CHECK(w.at("c/yields").rect.w == 100);
    CHECK(w.at("c/kept").rect.w == 160);
    CHECK(w.at("c/least").rect.w == 120);
}

TEST_CASE("toolui layout: free space is shared by grow, to the pixel") {
    for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f}) {
        Window w;
        w.scale = scale;
        w.width = 1000;
        w.build([](Ui& ui) {
            ui.row("r");
            for (int i = 0; i < 7; ++i) ui.leaf(std::to_string(i), growing(1));
            ui.close();
        });
        float x = 0;
        for (int i = 0; i < 7; ++i) {
            const Rect& rect = w.at("r/" + std::to_string(i)).rect;
            CHECK(rect.x == x);
            CHECK((rect.w == 142 || rect.w == 143));
            x += rect.w;
        }
        CHECK(x == 1000);
    }
}

TEST_CASE("toolui layout: grow weighs, and a maximum leaves the rest to the others") {
    Window w;
    w.width = 400;
    w.build([](Ui& ui) {
        ui.row("r");
        NodeDesc capped = growing(1);
        capped.layout.maxWidth = 50;
        ui.leaf("capped", capped);
        ui.leaf("one", growing(1));
        ui.leaf("four", growing(4));
        ui.close();
    });
    CHECK(w.at("r/capped").rect.w == 50);
    CHECK(w.at("r/one").rect.w == 70);
    CHECK(w.at("r/four").rect.w == 280);
}

TEST_CASE("toolui layout: missing space comes out by size, down to each minimum") {
    Window w;
    w.width = 150;
    w.build([](Ui& ui) {
        NodeDesc soft = box(100, 10);
        soft.layout.minWidth = 0;
        ui.row("r");
        ui.leaf("a", soft);
        ui.leaf("b", soft);
        ui.close();
        ui.row("kept");
        ui.leaf("a", box(100, 10));
        ui.leaf("b", box(100, 10));
        ui.close();
        ui.row("m");
        NodeDesc held = box(100, 10);
        held.layout.minWidth = 90;
        ui.leaf("a", held);
        ui.leaf("b", soft);
        NodeDesc rigid = box(20, 10);
        rigid.layout.shrink = 0;
        ui.leaf("c", rigid);
        ui.close();
    });
    CHECK(w.at("r/a").rect.w == 75);
    CHECK(w.at("r/b").rect.w == 75);
    // A size that was asked for, with no minimum, is kept: the window clips what does not fit.
    CHECK(w.at("kept/a").rect.w == 100);
    CHECK(w.at("kept/b").rect.w == 100);
    CHECK(w.at("kept/b").clip.w == 150);
    CHECK(w.at("m/a").rect.w == 90);
    CHECK(w.at("m/b").rect.w == 40);
    CHECK(w.at("m/c").rect.w == 20);
}

TEST_CASE("toolui layout: align across and justify along") {
    Window w;
    w.build([](Ui& ui) {
        Layout row = sized(100, 40);
        row.align = Align::Center;
        row.justify = Justify::SpaceBetween;
        ui.row("r", row);
        ui.leaf("a", box(10, 10));
        NodeDesc end = box(10, 10);
        end.layout.alignSelf = Align::End;
        ui.leaf("b", end);
        NodeDesc stretched = box(10);
        stretched.layout.alignSelf = Align::Stretch;
        ui.leaf("c", stretched);
        ui.close();
        Layout column = sized(100, 100);
        column.align = Align::End;
        column.justify = Justify::Center;
        ui.column("c", column);
        ui.leaf("a", box(30, 20));
        ui.close();
        Layout ends = sized(100, 100);
        ends.justify = Justify::End;
        ui.column("e", ends);
        ui.leaf("a", box(30, 20));
        ui.close();
    });
    CHECK_RECT(w.at("r/a").rect, 0, 15, 10, 10);
    CHECK_RECT(w.at("r/b").rect, 45, 30, 10, 10);
    CHECK_RECT(w.at("r/c").rect, 90, 0, 10, 40);
    CHECK_RECT(w.at("c/a").rect, 70, 80, 30, 20);
    CHECK_RECT(w.at("e/a").rect, 0, 220, 30, 20);
}

TEST_CASE("toolui layout: what does not fit a wrapping row goes to the next line") {
    Window w;
    w.width = 100;
    w.build([](Ui& ui) {
        Layout row;
        row.wrap = true;
        row.align = Align::Start;
        row.gap = Space::X4;
        ui.row("r", row);
        for (int i = 0; i < 5; ++i) ui.leaf(std::to_string(i), box(40, 10));
        ui.close();
        ui.leaf("after", box(10, 10));
    });
    CHECK_RECT(w.at("r/0").rect, 0, 0, 40, 10);
    CHECK_RECT(w.at("r/1").rect, 44, 0, 40, 10);
    CHECK_RECT(w.at("r/2").rect, 0, 14, 40, 10);
    CHECK_RECT(w.at("r/4").rect, 0, 28, 40, 10);
    CHECK(w.at("r").rect.h == 38);
    CHECK(w.at("after").rect.y == 38);
}

TEST_CASE("toolui layout: what is declared under keyed() in a wrapping row wraps too") {
    Window w;
    w.width = 100;
    w.build([](Ui& ui) {
        Layout row;
        row.wrap = true;
        row.align = Align::Start;
        row.gap = Space::X4;
        ui.row("r", row);
        ui.keyed("k");
        for (int i = 0; i < 5; ++i) ui.leaf(std::to_string(i), box(40, 10));
        ui.close();
        ui.close();
        ui.leaf("after", box(10, 10));
    });
    CHECK_RECT(w.at("r/k/1").rect, 44, 0, 40, 10);
    CHECK_RECT(w.at("r/k/2").rect, 0, 14, 40, 10);
    CHECK_RECT(w.at("after").rect, 0, 38, 10, 10);
}

TEST_CASE("toolui layout: a wrapping text grows down, another is cut with an ellipsis") {
    const std::string long_text = "a sentence that is far too long for the narrow place it has been given to stand in";
    Window w;
    w.width = 120;
    w.build([&](Ui& ui) {
        TextLook wrapping;
        wrapping.wrap = true;
        ui.text("wrapped", literal_text(long_text), wrapping);
        ui.text("cut", literal_text(long_text));
        ui.text("short", literal_text("ok"));
        ui.row("r");
        ui.text("name", literal_text(long_text));
        ui.leaf("button", box(30, 10));
        ui.close();
    });
    const Node& wrapped = w.at("wrapped");
    const Node& cut = w.at("cut");
    REQUIRE(wrapped.textLayout);
    REQUIRE(cut.textLayout);
    CHECK(wrapped.rect.h >= 3 * cut.rect.h);
    CHECK(wrapped.textLayout->width() <= wrapped.rect.w);
    CHECK(cut.rect.w == 120);
    CHECK(cut.textLayout->width() <= 120);
    CHECK(w.at("cut").rect.y == wrapped.rect.h);
    CHECK(w.at("r/button").rect.w == 30);
    CHECK(w.at("r/button").rect.x + w.at("r/button").rect.w <= 120);
    CHECK(w.at("r/name").textLayout->width() <= w.at("r/name").rect.w);
}

TEST_CASE("toolui layout: a row with a wrapping text is as tall as the text at the width it got") {
    Window w;
    w.width = 200;
    w.build([](Ui& ui) {
        ui.row("r");
        ui.leaf("icon", box(16, 16));
        TextLook wrapping;
        wrapping.wrap = true;
        Layout takes;
        takes.grow = 1;
        ui.text("t", literal_text("words and words and words and words and words and words and words and words"),
                wrapping, takes);
        ui.close();
        ui.leaf("after", box(10, 10));
    });
    CHECK(w.at("r/t").rect.w == 184);
    CHECK(w.at("r/t").rect.h > 30);
    CHECK(w.at("r").rect.h == w.at("r/t").rect.h);
    CHECK(w.at("after").rect.y == w.at("r").rect.h);
}

TEST_CASE("toolui layout: longer texts stay inside the window at every scale") {
    for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f}) {
        Window w;
        w.scale = scale;
        w.width = int(160 * scale);
        REQUIRE(w.strings.set_language("pseudo"));
        w.build([](Ui& ui) {
            Layout row;
            row.gap = Space::X8;
            row.padding(Space::X8);
            ui.row("r", row);
            ui.text("a", "toolui.close"_k);
            ui.text("b", "toolui.error.title"_k);
            ui.text("c", "toolui.close"_k);
            ui.close();
        });
        for (const Node& n : w.ui.nodes()) {
            CHECK(n.rect.x >= 0);
            CHECK(n.rect.x + n.rect.w <= float(w.width));
            if (n.textLayout) CHECK(n.textLayout->width() <= n.rect.w);
        }
    }
}

TEST_CASE("toolui layout: a hidden node takes no room") {
    Window w;
    w.build([](Ui& ui) {
        Layout column;
        column.gap = Space::X8;
        ui.column("c", column);
        ui.leaf("a", box(10, 10));
        NodeDesc hidden = box(10, 10);
        hidden.shown = false;
        ui.leaf("b", hidden);
        ui.leaf("c", box(10, 10));
        ui.close();
    });
    CHECK(w.at("c/c").rect.y == 18);
    CHECK(w.at("c").rect.h == 28);
}

TEST_CASE("toolui layout: a scroll area clips, moves and keeps its offset inside the content") {
    for (const float scale : {1.0f, 1.25f, 1.5f}) {
        Window w;
        w.scale = scale;
        const auto declare = [](Ui& ui) {
            ui.scroll("s", sized(100, 100));
            for (int i = 0; i < 20; ++i) ui.leaf(std::to_string(i), box(kAuto, 20));
            ui.close();
        };
        w.build(declare);
        const float side = 100 * scale, row = 20 * scale;
        CHECK_RECT(w.at("s").rect, 0, 0, side, side);
        CHECK(w.at("s").contentSize.y == 20 * row);
        CHECK(w.at("s/0").rect.y == 0);
        CHECK(w.at("s/19").rect.y == 19 * row);
        CHECK(w.at("s/19").rect.h == row);
        CHECK_FALSE(w.at("s/19").visible());
        CHECK_RECT(w.at("s/19").clip, 0, 0, side, side);
        w.ui.set_scroll("test/s", {0, 30});
        w.build(declare);
        CHECK(w.at("s/0").rect.y == -std::round(30 * scale));
        CHECK(w.ui.scroll_offset("test/s").y == 30);
        w.ui.set_scroll("test/s", {50, 100000});
        w.build(declare);
        CHECK(w.at("s").scroll.y == 20 * row - side);
        CHECK(w.at("s").scroll.x == 0);
        CHECK(w.at("s/19").rect.y + w.at("s/19").rect.h == side);
        CHECK(w.ui.scroll_offset("test/s").y == doctest::Approx(300));
    }
}

TEST_CASE("toolui layout: a scroll area shrinks to the room a column has") {
    Window w;
    w.height = 100;
    w.build([](Ui& ui) {
        ui.leaf("head", box(kAuto, 30));
        Layout takes;
        takes.grow = 1;
        ui.scroll("s", takes);
        for (int i = 0; i < 20; ++i) ui.leaf(std::to_string(i), box(kAuto, 20));
        ui.close();
        ui.leaf("foot", box(kAuto, 10));
    });
    CHECK(w.at("head").rect.h == 30);
    CHECK_RECT(w.at("s").rect, 0, 30, 800, 60);
    CHECK(w.at("foot").rect.y == 90);
}

TEST_CASE("toolui layout: an overlay stands by its anchor, flips and slides to stay in the window") {
    Window w;
    w.width = 300;
    w.height = 200;
    const auto with = [](float x, float y, Side side) {
        return [=](Ui& ui) {
            Overlay where;
            where.rect = Rect(x, y, 40, 20);
            where.side = side;
            ui.overlay("o", where, sized(100, 50));
            ui.close();
        };
    };
    w.build(with(10, 10, Side::Below));
    CHECK_RECT(w.at("o").rect, 10, 30, 100, 50);
    w.build(with(10, 160, Side::Below));
    CHECK_RECT(w.at("o").rect, 10, 110, 100, 50);
    w.build(with(10, 10, Side::Above));
    CHECK_RECT(w.at("o").rect, 10, 30, 100, 50);
    w.build(with(280, 10, Side::Below));
    CHECK_RECT(w.at("o").rect, 200, 30, 100, 50);
    w.build(with(10, 100, Side::Right));
    CHECK_RECT(w.at("o").rect, 50, 100, 100, 50);
    w.build(with(250, 100, Side::Right));
    CHECK_RECT(w.at("o").rect, 150, 100, 100, 50);
    w.build(with(100, 80, Side::Center));
    CHECK_RECT(w.at("o").rect, 70, 65, 100, 50);
}

TEST_CASE("toolui layout: an overlay anchored to a node, as wide as it, with a list cut to the room") {
    Window w;
    w.width = 300;
    w.height = 200;
    w.build([](Ui& ui) {
        ui.leaf("space", box(kAuto, 50));
        ui.row("bar");
        ui.leaf("combo", box(150, 20));
        ui.close();
        Overlay where;
        where.anchor = "bar/combo";
        where.matchWidth = true;
        where.offset = Space::X4;
        ui.overlay("menu", where);
        ui.scroll("list");
        for (int i = 0; i < 30; ++i) ui.leaf(std::to_string(i), box(40, 20));
        ui.close();
        ui.close();
    });
    CHECK_RECT(w.at("menu").rect, 0, 74, 150, 126);
    CHECK(w.at("menu/list").rect.h == 126);
    CHECK(w.at("menu/list").contentSize.y == 600);
    CHECK(w.at("menu/list/0").clip.h == 126);
}

TEST_CASE("toolui layout: an overlay whose anchor is not there is hidden and said") {
    Window w;
    w.build([](Ui& ui) {
        Overlay where;
        where.anchor = "nothing";
        ui.overlay("o", where, sized(10, 10));
        ui.text("t", literal_text("t"));
        ui.close();
    });
    CHECK_FALSE(w.at("o").shown);
    CHECK_FALSE(w.at("o/t").visible());
    REQUIRE(w.ui.errors().size() == 1);
    CHECK(w.first_error().find("'nothing'") != std::string::npos);
    // Nor to what has no place yet: itself, or an overlay declared after it.
    for (const char* anchor : {"first", "second"}) {
        w.build([&](Ui& ui) {
            Overlay where;
            where.anchor = anchor;
            ui.overlay("first", where, sized(10, 10));
            ui.close();
            ui.overlay("second", {}, sized(10, 10));
            ui.close();
        });
        CHECK_FALSE(w.at("first").shown);
        CHECK(w.at("second").shown);
        CHECK(w.ui.errors().size() == 1);
    }
}

namespace {

Layout growing() {
    Layout layout;
    layout.grow = 1;
    return layout;
}

// A wrapping text some thousands of pixels high in a narrow window.
void long_text(Ui& ui, std::string_view key) {
    std::string words;
    for (int i = 0; i < 1500; ++i) words += "word ";
    TextLook look;
    look.wrap = true;
    ui.text(key, literal_text(words), look);
}

}  // namespace

TEST_CASE("toolui layout: a scroll area that holds a long wrapping text scrolls") {
    Window w;
    w.width = 400;
    w.build([](Ui& ui) {
        ui.scroll("s", growing());
        long_text(ui, "t");
        ui.close();
    });
    CHECK(w.at("s").rect.h == 600);
    CHECK(w.at("s").contentSize.y > 1200);
    CHECK(w.at("s/t").rect.h == w.at("s").contentSize.y);
}

TEST_CASE("toolui layout: a scroll area gives way however deep it is") {
    Window w;
    w.width = 400;
    w.build([](Ui& ui) {
        ui.text("header", literal_text("Header"));
        ui.row("r", growing());
        ui.column("c", growing());
        ui.scroll("s", growing());
        long_text(ui, "t");
        ui.close();
        ui.close();
        ui.close();
        ui.text("footer", literal_text("Footer"));
    });
    const float rest = 600 - w.at("header").rect.h - w.at("footer").rect.h;
    CHECK(w.at("r").rect.h == rest);
    CHECK(w.at("r/c/s").rect.h == rest);
    CHECK(w.at("r/c/s").contentSize.y > 1200);
    CHECK(w.at("footer").rect.y + w.at("footer").rect.h == 600);
}

TEST_CASE("toolui layout: an error in a scrolled list leaves it scrolling") {
    Window w;
    w.width = 400;
    w.build([](Ui& ui) {
        ui.scroll("s", growing());
        for (int i = 0; i < 60; ++i) ui.leaf(std::to_string(i), box(kAuto, 20));
        ui.error("bad", "something is wrong", "put it right");
        ui.close();
        ui.leaf("foot", box(kAuto, 30));
    });
    CHECK(w.at("s").rect.h == 570);
    CHECK(w.at("s").contentSize.y > 1200);
    CHECK(w.at("foot").rect.y == 570);
}

TEST_CASE("toolui layout: the lines of a wrapping row give way too") {
    Window w;
    w.width = 400;
    w.build([](Ui& ui) {
        Layout row;
        row.wrap = true;
        row.height = kAuto;
        ui.row("r", row);
        for (const char* key : {"a", "b"}) {
            Layout area;
            area.width = 300;
            ui.scroll(key, area);
            long_text(ui, "t");
            ui.close();
        }
        ui.close();
        ui.leaf("foot", box(kAuto, 100));
    });
    CHECK(w.at("r").rect.h == 500);
    CHECK(w.at("r/a").rect.h + w.at("r/b").rect.h == 500);
    CHECK(w.at("r/b").rect.y == w.at("r/a").rect.h);
    CHECK(w.at("r/b").contentSize.y > w.at("r/b").rect.h);
}

TEST_CASE("toolui layout: an overlay shrinks to the room through a column around its scroll area") {
    Window w;
    w.build([](Ui& ui) {
        Overlay where;
        where.rect = Rect{100, 280, 50, 20};
        ui.overlay("menu", where);
        ui.column("c");
        ui.scroll("s");
        for (int i = 0; i < 100; ++i) ui.leaf(std::to_string(i), box(80, 20));
        ui.close();
        ui.close();
        ui.close();
    });
    CHECK(w.at("menu").rect.y == 300);
    CHECK(w.at("menu").rect.h == 300);
    CHECK(w.at("menu/c/s").rect.h == 300);
}

TEST_CASE("toolui layout: an anchor is found in a window whose name has a slash") {
    Strings strings;
    Ui ui{"a/b", strings};
    ui.begin({800, 600, 1.0f}, Theme::graphite());
    ui.leaf("x", box(10, 10));
    Overlay where;
    where.anchor = "x";
    ui.overlay("o", where, sized(20, 20));
    ui.close();
    ui.end();
    CHECK(ui.errors().empty());
    const Node* overlay = ui.find("a%2Fb/o");
    REQUIRE(overlay != nullptr);
    CHECK(overlay->rect.y == 10);
}

TEST_CASE("toolui layout: a wrapping column with a height of its own is as wide as its columns") {
    Window w;
    w.build([](Ui& ui) {
        ui.row("r");
        Layout column;
        column.wrap = true;
        column.height = 100;
        ui.column("c", column);
        for (int i = 0; i < 6; ++i) ui.leaf(std::to_string(i), box(40, 40));
        ui.close();
        ui.leaf("next", box(10, 10));
        ui.close();
    });
    CHECK(w.at("r/c").rect.w == 120);
    CHECK(w.at("r/next").rect.x == 120);
}

TEST_CASE("toolui layout: a wrapping column counts the lines of its texts, and one that scrolls is a single column") {
    for (const bool scrolls : {false, true}) {
        CAPTURE(scrolls);
        Window w;
        w.build([&](Ui& ui) {
            ui.row("r");
            Layout column;
            column.wrap = true;
            column.height = 100;
            if (scrolls) column.scroll = ScrollAxis::Y;
            ui.column("c", column);
            for (int i = 0; i < 4; ++i) {
                TextLook look;
                look.wrap = true;
                Layout narrow;
                narrow.maxWidth = 50;
                ui.text(std::to_string(i), literal_text("one two three four five"), look, narrow);
            }
            ui.close();
            ui.close();
        });
        const Node& c = w.at("r/c");
        if (scrolls) {
            CHECK(c.rect.w == 50);
        } else {
            CHECK(c.rect.w > 50);
            const Node& last = w.at("r/c/3");
            CHECK(last.rect.x + last.rect.w <= c.rect.x + c.rect.w);
        }
    }
}

TEST_CASE("toolui layout: at its own preferred width a text is one line, whole") {
    static constexpr const char* kPieces[] = {"a",  "i",    "W",   "m",    " ",       "il", "fi", "AV",
                                              "To", "r.",   "123", "7:45", "é",       "ñ",  "—",  "…",
                                              "Ω",  "word", "(",   ")",    "Guardar", "%",  "_",  "ll"};
    std::mt19937 rng(20260801u);
    std::vector<std::string> texts;
    for (int i = 0; i < 300; ++i) {
        std::string text = "x";
        for (int n = int(rng() % 12u); n >= 0; --n) text += kPieces[rng() % std::size(kPieces)];
        texts.push_back(text + "x");
    }
    Window w;
    w.width = 8000;
    w.height = 8000;
    int bad = 0;
    std::string first;
    for (const float scale : {0.75f, 1.0f, 1.1f, 1.25f, 1.5f, 1.75f, 2.0f, 3.0f}) {
        w.scale = scale;
        w.build([&](Ui& ui) {
            Layout own;
            own.alignSelf = Align::Start;
            for (std::size_t i = 0; i < texts.size(); ++i) {
                TextLook look;
                look.font = FontStep(i % 5);
                look.bold = i % 3 == 0;
                look.tabular = i % 4 == 0;
                look.wrap = i % 2 == 0;
                look.align = i % 7 == 0 ? render::UiTextAlign::End : render::UiTextAlign::Start;
                ui.text(std::to_string(i), literal_text(texts[i]), look, own);
            }
        });
        for (std::size_t i = 0; i < texts.size(); ++i) {
            const Node& n = w.at(std::to_string(i));
            REQUIRE(n.textLayout);
            if (n.textLayout->lines().size() == 1 && !n.textLayout->elided()) continue;
            if (bad++ == 0) first = "'" + texts[i] + "' at scale " + std::to_string(scale);
        }
    }
    CHECK_MESSAGE(bad == 0, first << " (" << bad << " in all)");
}

TEST_CASE("toolui layout: what 5,000 nodes cost") {
    Window w;
    w.width = 1280;
    w.height = 720;
    const auto declare = [](Ui& ui) {
        ui.scroll("s", [] {
            Layout l;
            l.grow = 1;
            return l;
        }());
        // 1,000 rows of an icon, a name, a spacer and a value.
        for (int i = 0; i < 1000; ++i) {
            Layout row;
            row.gap = Space::X8;
            row.paddingX = Space::X4;
            ui.row(std::to_string(i), row);
            ui.leaf("icon", box(16, 16));
            ui.text("name", literal_text("A row of the list, number " + std::to_string(i)));
            ui.spacer("gap");
            ui.text("value", literal_text(std::to_string(i * 7)));
            ui.close();
        }
        ui.close();
    };
    const auto time = [&] {
        const auto start = std::chrono::steady_clock::now();
        w.build(declare);
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
    };
    const double first = time();
    double best = 1e9;
    for (int i = 0; i < 10; ++i) best = std::min(best, time());
    MESSAGE("5,002 nodes: first build " << first << " ms (shapes every text), then " << best << " ms");
    CHECK(w.ui.nodes().size() == 5002);
    CHECK(w.ui.errors().empty());
}

TEST_CASE("toolui layout: a line of a wrapping row does not shrink one that does not shrink") {
    Window w;
    w.width = 400;
    w.build([](Ui& ui) {
        Layout row;
        row.wrap = true;
        row.height = kAuto;
        ui.row("r", row);
        Layout area;
        area.width = 300;
        ui.scroll("a", area);
        for (int i = 0; i < 100; ++i) ui.leaf(std::to_string(i), box(80, 20));
        ui.close();
        area.shrink = 0;
        ui.scroll("b", area);
        ui.leaf("t", box(80, 200));
        ui.close();
        ui.close();
        ui.leaf("foot", box(kAuto, 100));
    });
    CHECK(w.at("r").rect.h == 500);
    CHECK(w.at("r/b").rect.h == 200);
    CHECK(w.at("r/a").rect.h == 300);
}
