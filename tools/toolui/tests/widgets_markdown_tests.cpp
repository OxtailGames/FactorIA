// The reader of Markdown: what it makes of a document, that only what is in sight is declared, and that a text that
// is not trusted does nothing by itself.
#include <chrono>
#include <memory>
#include <string>
#include <vector>

#include "fa/toolui/markdown.h"
#include "fa/toolui/widgets/markdown.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

std::vector<MarkdownKind> kinds(const MarkdownDoc& doc) {
    std::vector<MarkdownKind> out;
    for (const MarkdownBlock& b : doc.blocks()) out.push_back(b.kind);
    return out;
}

// How many nodes of a kind the last build declared.
int count(const Ui& ui, const std::string& kind) {
    int n = 0;
    for (const Node& node : ui.nodes()) n += node.kind == kind;
    return n;
}

const Node* first_of(const Ui& ui, const std::string& kind) {
    for (const Node& node : ui.nodes())
        if (node.kind == kind) return &node;
    return nullptr;
}

std::string long_page(int sections) {
    std::string s = "# Long\n\n";
    for (int i = 0; i < sections; ++i)
        s += "## Section " + std::to_string(i) + "\n\nSome words about section " + std::to_string(i) +
             " that wrap when the window is narrow enough to need it.\n\n- one\n- two\n\n";
    return s;
}

struct Reading {
    std::shared_ptr<const MarkdownDoc> doc;
    MarkdownPlace place;
    std::vector<MarkdownMatch> matches;
    std::size_t current = std::size_t(-1);
    std::vector<std::string> links;
    bool copied = false;
    Stage stage;

    explicit Reading(const std::string& source)
        : doc(MarkdownDoc::parse(source)), stage([this](Ui& ui) {
              MarkdownProps props;
              props.doc = doc;
              props.place = &place;
              props.matches = matches;
              props.current = current;
              props.name = literal_text("Page");
              const MarkdownResult r = markdown(ui, "page", props);
              if (r.link) links.push_back(*r.link);
              copied = copied || r.copied;
          }) {
        stage.frame();  // the size is known after the first build
    }
};

}  // namespace

TEST_CASE("toolui markdown: blocks, spans, anchors and tables") {
    const auto doc = MarkdownDoc::parse(
        "# Title\r\n\r\nSome **bold**, *slanted*, `code` and [a link](docs/EDITOR.md#run) here.\n"
        "- first\n  1. nested\n> quoted\n\n---\n\n| Name | Value |\n|---|---|\n| a | 1 |\n\n```cpp\nint x = 0;\n```\n"
        "## Title\n");
    CHECK(kinds(*doc) == std::vector<MarkdownKind>{MarkdownKind::Heading, MarkdownKind::Paragraph, MarkdownKind::Item,
                                                   MarkdownKind::Item, MarkdownKind::Paragraph, MarkdownKind::Rule,
                                                   MarkdownKind::Row, MarkdownKind::Row, MarkdownKind::Code,
                                                   MarkdownKind::Heading});
    const MarkdownBlock& p = doc->blocks()[1];
    CHECK(p.text == "Some bold, slanted, code and a link here.");
    REQUIRE(p.spans.size() >= 4);
    bool link = false;
    for (const MarkdownSpan& s : p.spans)
        if (s.style & kMarkdownLink) {
            link = true;
            CHECK(p.text.substr(s.begin, s.end - s.begin) == "a link");
            CHECK(doc->link(s.link) == "docs/EDITOR.md#run");
        }
    CHECK(link);
    CHECK(doc->blocks()[3].level > doc->blocks()[2].level);
    CHECK(doc->blocks()[3].marker == "1.");
    CHECK(doc->blocks()[6].header);
    CHECK_FALSE(doc->blocks()[7].header);
    CHECK(doc->code(doc->blocks()[8].group) == "int x = 0;");
    CHECK(doc->blocks()[8].language == "cpp");
    REQUIRE(doc->headings().size() == 2);
    CHECK(doc->headings()[0].anchor == "title");
    CHECK(doc->headings()[1].anchor == "title-1");
    CHECK(doc->anchor("title-1") == std::optional<std::uint32_t>(9));
    CHECK_FALSE(doc->anchor("nothing"));
    CHECK(markdown_slug("Run only some sections (M75: `x_y`)") == "run-only-some-sections-m75-x_y");
    CHECK_FALSE(doc->cut());
}

TEST_CASE("toolui markdown: find is case-insensitive and in order") {
    const auto doc = MarkdownDoc::parse("# Alpha\n\nalpha ALPHA\n\n- beta alpha\n");
    const auto found = doc->find("alpha");
    REQUIRE(found.size() == 4);
    CHECK(found[0] == MarkdownMatch{0, 0, 5});
    CHECK(found[1] == MarkdownMatch{1, 0, 5});
    CHECK(found[2] == MarkdownMatch{1, 6, 11});
    CHECK(found[3].block == 2);
    CHECK(doc->find("alpha", 2).size() == 2);
    CHECK(doc->find("").empty());
    CHECK(doc->find(std::string(5000, 'a')).empty());
}

TEST_CASE("toolui markdown: nested, huge and broken input is bounded and fast") {
    const std::vector<std::string> inputs = {
        std::string(200000, '>') + " deep",
        std::string(200000, '['),
        std::string(200000, '*') + "x",
        std::string(100000, '`') + "x",
        "```\n" + std::string(2000000, 'a'),
        [] {
            std::string s;
            for (int i = 0; i < 5000; ++i) s += std::string(static_cast<std::size_t>(i % 200), ' ') + "- item\n";
            return s;
        }(),
        [] {
            std::string s = "|";
            for (int i = 0; i < 20000; ++i) s += "a|";
            s += "\n|";
            for (int i = 0; i < 20000; ++i) s += "-|";
            return s + "\n";
        }(),
        [] {
            std::string s;
            for (int i = 0; i < 100000; ++i) s += "[a](";
            return s;
        }(),
        [] {
            std::string s;
            for (int i = 0; i < 100000; ++i) s += "<!-- ";
            return s;
        }(),
        std::string("\0\x01\x02 caf\xc3\xa9 \xff\xfe\n", 13),
    };
    const MarkdownLimits limits;
    for (const std::string& input : inputs) {
        const auto start = std::chrono::steady_clock::now();
        const auto doc = MarkdownDoc::parse(input);
        const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
        CHECK_MESSAGE(ms < 5000.0, input.substr(0, 40) << " took " << ms);
        CHECK(doc->blocks().size() <= limits.blocks + 1);
        for (const MarkdownBlock& b : doc->blocks()) {
            CHECK(b.text.size() <= limits.blockBytes + 4);
            CHECK(b.spans.size() <= limits.spans);
            CHECK(b.cells.size() <= limits.columns);
            CHECK(int(b.level) <= std::max(6, int(limits.depth)));
        }
    }
    MarkdownLimits few;
    few.blocks = 10;
    const auto cut = MarkdownDoc::parse(long_page(100), few);
    CHECK(cut->cut());
    REQUIRE_FALSE(cut->blocks().empty());
    CHECK(cut->blocks().back().kind == MarkdownKind::Notice);
    CHECK(cut->blocks().size() <= 11);
}

TEST_CASE("toolui markdown: pictures and HTML are not loaded, links are only reported") {
    Reading r("![secret](https://example.com/track.png)\n\nGo to [the site](https://example.com/a?b=c) now.\n");
    CHECK(r.doc->blocks()[0].text == "[image: secret]");
    CHECK(r.links.empty());
    const Node* link = first_of(r.stage.ui, "markdownLink");
    REQUIRE(link != nullptr);
    CHECK(link->role == Role::Link);
    // The address as it is written is what a person is told before pressing it.
    const Vec2 at{link->rect.x + link->rect.w * 0.5f, link->rect.y + link->rect.h * 0.5f};
    r.stage.ui.feed(InputEvent::move(at.x, at.y));
    r.stage.frame();
    const Node* hot = r.stage.ui.find(r.stage.ui.hot());
    REQUIRE(hot != nullptr);
    CHECK(r.stage.ui.tooltip_of(NodeIndex(hot - &r.stage.ui.node(0))) == "https://example.com/a?b=c");
    CHECK(r.links.empty());
    r.stage.ui.feed(InputEvent::down(at.x, at.y));
    r.stage.ui.feed(InputEvent::up(at.x, at.y));
    r.stage.frame();
    CHECK(r.links == std::vector<std::string>{"https://example.com/a?b=c"});
}

TEST_CASE("toolui markdown: only what is in sight is declared, and keys scroll") {
    Reading r(long_page(2000));
    CHECK(r.doc->blocks().size() > 6000);
    CHECK(count(r.stage.ui, "markdownBlock") > 3);
    CHECK(count(r.stage.ui, "markdownBlock") < 60);
    CHECK(r.place.block == 0);
    r.stage.focus("page");
    r.stage.press(UiKey::PageDown);
    r.stage.frame();
    CHECK(r.place.block > 0);
    r.stage.press(UiKey::End);
    r.stage.frame();
    r.stage.frame();
    CHECK(r.place.block > r.doc->blocks().size() - 60);
    CHECK(count(r.stage.ui, "markdownBlock") < 60);
    r.stage.press(UiKey::Home);
    r.stage.frame();
    CHECK(r.place.block == 0);
    CHECK(r.stage.ui.errors().empty());
}

TEST_CASE("toolui markdown: a place given by the host is gone to, and it stays put at another width") {
    Reading r(long_page(500));
    const auto at = r.doc->anchor("section-300");
    REQUIRE(at);
    r.place = {*at, 0.0f, true};
    r.stage.frame();
    r.stage.frame();
    CHECK_FALSE(r.place.jump);
    CHECK(r.place.block == *at);
    CHECK(std::fabs(r.place.offset) < 1.0f);
    r.stage.width = 500;
    for (int i = 0; i < 3; ++i) r.stage.frame();
    CHECK(r.place.block == *at);
    // The end of a document is as far as it goes.
    r.place = {static_cast<std::uint32_t>(r.doc->blocks().size() + 5), 0.0f, true};
    r.stage.frame();
    r.stage.frame();
    CHECK(r.place.block < r.doc->blocks().size());
    CHECK(count(r.stage.ui, "markdownBlock") > 3);
}

TEST_CASE("toolui markdown: the wheel moves the place") {
    Reading r(long_page(200));
    const Vec2 at = middle(r.stage, "page");
    r.stage.ui.feed(InputEvent::move(at.x, at.y));
    r.stage.ui.feed(InputEvent::wheel(at.x, at.y, 0.0f, 10.0f));
    r.stage.frame();
    r.stage.frame();
    const std::uint32_t after = r.place.block;
    CHECK(after > 0);
    r.stage.frame();
    CHECK(r.place.block == after);  // a build without input moves nothing
}

TEST_CASE("toolui markdown: Copy puts the whole block of code on the clipboard as it is") {
    std::string code;
    for (int i = 0; i < 90; ++i) code += "line " + std::to_string(i) + "\n";
    Reading r("```js\n" + code + "```\n");
    CHECK(r.doc->blocks().size() > 1);  // shown in parts
    CHECK(count(r.stage.ui, "markdownCopy") == 1);
    const Node* holder = first_of(r.stage.ui, "markdownCopy");
    REQUIRE(holder != nullptr);
    const Vec2 at{holder->rect.x + holder->rect.w * 0.5f, holder->rect.y + holder->rect.h * 0.5f};
    r.stage.ui.feed(InputEvent::move(at.x, at.y));
    r.stage.ui.feed(InputEvent::down(at.x, at.y));
    r.stage.ui.feed(InputEvent::up(at.x, at.y));
    r.stage.frame();
    CHECK(r.copied);
    CHECK(r.stage.clipboard.get() == code.substr(0, code.size() - 1));
}

TEST_CASE("toolui markdown: matches are marked and a still page shapes nothing new") {
    Reading r("# Alpha\n\nalpha beta alpha\n");
    const Node* before = first_of(r.stage.ui, "markdownBlock");
    REQUIRE(before != nullptr);
    REQUIRE(before->canvas);
    const std::size_t plain = before->canvas->under.size();
    r.stage.frame();
    CHECK(first_of(r.stage.ui, "markdownBlock")->canvas == before->canvas);
    r.matches = r.doc->find("alpha");
    r.current = 0;
    r.stage.frame();
    CHECK(first_of(r.stage.ui, "markdownBlock")->canvas->under.size() > plain);
}
