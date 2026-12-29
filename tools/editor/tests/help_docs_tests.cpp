// The Documentation tab of the Help window: where a link goes, the way back and forward, search and find, and that a
// web address is opened only after a yes.
#include <chrono>
#include <map>
#include <string>
#include <thread>
#include <vector>

#include "doctest.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/theme.h"
#include "help_docs.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Reading {
    toolui::Strings strings;
    toolui::Ui ui{"test", strings};
    const toolui::Theme theme = toolui::Theme::graphite();
    MemoryClipboard clipboard;
    HelpDocs docs;
    std::map<std::string, std::string> nodes;  // the marks of the last build: name -> node id
    std::vector<std::string> opened;
    double now = 0.0;

    Reading() {
        REQUIRE(strings.add("en", help_panel_strings(), "help_strings.cpp").ok());
        ui.set_clipboard(&clipboard);
    }

    void frame() {
        (void)ui.next_frame(now += 0.02, {900, 640, 1.0f});
        nodes.clear();
        ui.begin({900, 640, 1.0f}, theme);
        HelpDocsHost host;
        host.openWeb = [this](const std::string& url) { opened.push_back(url); };
        host.mark = [this](const std::string& name, const std::string& id) { nodes[name] = id; };
        docs.declare(ui, host);
        ui.end();
    }

    // Builds until what runs aside is done and on screen.
    void settle() {
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(20);
        frame();
        while (!docs.idle() && std::chrono::steady_clock::now() < until) {
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
            frame();
        }
        REQUIRE(docs.idle());
        frame();
    }

    void click(const std::string& name) {
        REQUIRE_MESSAGE(nodes.count(name) == 1, name);
        const toolui::Node* node = ui.find(nodes[name]);
        REQUIRE_MESSAGE(node, name);
        const Vec2 at{node->rect.x + node->rect.w * 0.5f, node->rect.y + node->rect.h * 0.5f};
        ui.feed(toolui::InputEvent::move(at.x, at.y, now));
        ui.feed(toolui::InputEvent::down(at.x, at.y, now));
        ui.feed(toolui::InputEvent::up(at.x, at.y, now));
        frame();
    }

    bool wants_frame() { return ui.next_frame(now += 5.0, {900, 640, 1.0f}).build; }
};

}  // namespace

TEST_CASE("editor: help links go to a page, a heading or the web, and nowhere else") {
    const HelpLink near = help_link("docs/EDITOR.md", "design/ARCHITECTURE.md#testing");
    CHECK(near.kind == HelpLink::Kind::Page);
    CHECK(near.target == "docs/design/ARCHITECTURE.md");
    CHECK(near.anchor == "testing");
    const HelpLink up = help_link("docs/design/TOOLUI.md", "../EDITOR.md");
    CHECK(up.kind == HelpLink::Kind::Page);
    CHECK(up.target == "docs/EDITOR.md");
    CHECK(help_link("docs/EDITOR.md", "#run").kind == HelpLink::Kind::Anchor);
    CHECK(help_link("docs/EDITOR.md", "HTTPS://example.com/a").kind == HelpLink::Kind::Web);
    for (const char* bad : {"", "file:///etc/passwd", "javascript:alert(1)", "mailto:a@b.c", "/etc/passwd", "C:\\x.txt",
                            "..\\x.md", "../../../secret.md"}) {
        CAPTURE(bad);
        CHECK(help_link("docs/EDITOR.md", bad).kind == HelpLink::Kind::Other);
    }
}

TEST_CASE("editor: the documentation reader opens, follows links, goes back and forward, and then rests") {
    Reading r;
    r.settle();
    CHECK(r.docs.page() == "docs/AI_GUIDE.md");
    CHECK(r.ui.errors().empty());
    CHECK(r.nodes.count("help:pages") == 1);
    CHECK(r.nodes.count("help:page") == 1);
    CHECK_FALSE(r.docs.can_back());
    // Nothing left to do: no frame is asked for.
    r.settle();
    CHECK_FALSE(r.wants_frame());

    r.docs.show("EDITOR.md");
    CHECK_FALSE(r.docs.idle());
    r.settle();
    CHECK(r.docs.page() == "docs/EDITOR.md");
    CHECK(r.docs.can_back());
    r.click("help:back");
    r.settle();
    CHECK(r.docs.page() == "docs/AI_GUIDE.md");
    CHECK(r.docs.can_forward());
    r.click("help:forward");
    r.settle();
    CHECK(r.docs.page() == "docs/EDITOR.md");

    r.docs.follow("ENGINE_FEEDBACK.md");
    r.settle();
    CHECK(r.docs.page() == "docs/ENGINE_FEEDBACK.md");
    r.docs.follow("nothing-like-this.md");
    r.settle();
    CHECK(r.docs.page() == "docs/ENGINE_FEEDBACK.md");
    CHECK(r.nodes.count("help:note") == 1);
    r.docs.follow("#no-such-heading");
    r.settle();
    CHECK(r.nodes.count("help:note") == 1);
    CHECK_FALSE(r.wants_frame());
}

TEST_CASE("editor: a page asked for before the list is there is the one that opens") {
    Reading r;
    r.docs.show("ai-providers");
    r.settle();
    CHECK(r.docs.page().find("AI_PROVIDERS") != std::string::npos);
    CHECK_FALSE(r.docs.can_back());
}

TEST_CASE("editor: a web link shows its address and opens only after a yes") {
    Reading r;
    r.settle();
    r.docs.follow("https://example.com/page");
    r.settle();
    CHECK(r.docs.web_asked() == "https://example.com/page");
    CHECK(r.opened.empty());
    REQUIRE(r.nodes.count("help:web:address") == 1);
    r.click("help:web:cancel");
    r.settle();
    CHECK(r.docs.web_asked().empty());
    CHECK(r.opened.empty());

    r.docs.follow("https://example.com/page");
    r.settle();
    r.click("help:web:copy");
    r.settle();
    CHECK(r.clipboard.get() == "https://example.com/page");
    CHECK(r.opened.empty());

    r.docs.follow("https://example.com/page");
    r.settle();
    r.click("help:web:open");
    r.settle();
    CHECK(r.opened == std::vector<std::string>{"https://example.com/page"});
    CHECK(r.docs.web_asked().empty());
}

TEST_CASE("editor: the documentation is searched and a page is searched in") {
    Reading r;
    r.settle();
    r.docs.set_search("feedback");
    CHECK_FALSE(r.docs.idle());
    r.settle();
    CHECK_FALSE(r.docs.results().empty());
    CHECK(r.nodes.count("help:results") == 1);
    CHECK(r.nodes.count("help:pages") == 0);
    r.docs.set_search("");
    r.settle();
    CHECK(r.docs.results().empty());
    CHECK(r.nodes.count("help:pages") == 1);

    r.docs.set_find("the");
    r.settle();
    REQUIRE(r.docs.matches().size() > 3);
    CHECK(r.nodes.count("help:count") == 1);
    const std::size_t first = r.docs.match();
    r.click("help:next");
    CHECK(r.docs.match() == (first + 1) % r.docs.matches().size());
    r.click("help:previous");
    r.click("help:previous");
    CHECK(r.docs.match() == (first + r.docs.matches().size() - 1) % r.docs.matches().size());
    r.docs.set_find("zz-no-such-words-zz");
    r.settle();
    CHECK(r.docs.matches().empty());
    CHECK_FALSE(r.wants_frame());
}
