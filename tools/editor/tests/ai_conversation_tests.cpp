// The AI Assistant's conversation as blocks: what each message becomes, what a piece that arrives touches, folding,
// what is asked, and copying.
#include <doctest.h>

#include <algorithm>
#include <string>
#include <vector>

#include "ai_conversation.h"

using fa::Json;
using fa::editor::AiAsk;
using fa::editor::AiBlock;
using fa::editor::AiBlockKind;
using fa::editor::AiConversation;
using fa::editor::ChatItem;
using K = AiBlockKind;

namespace {

ChatItem message(ChatItem::Kind kind, std::string text) {
    ChatItem c;
    c.kind = kind;
    c.text = std::move(text);
    return c;
}

std::vector<K> kinds(const AiConversation& c) {
    std::vector<K> out;
    for (std::size_t i = 0; i < c.size(); ++i) out.push_back(c.block(i).kind);
    return out;
}

std::string dump(const AiConversation& c) {
    std::string out;
    for (std::size_t i = 0; i < c.size(); ++i) {
        const AiBlock& b = c.block(i);
        out += std::to_string(int(b.kind)) + (b.continued ? "+" : " ") + "[" + b.text + "]";
        for (const auto& s : b.spans)
            out +=
                "(" + std::to_string(s.begin) + "," + std::to_string(s.end) + "," + std::to_string(int(s.style)) + ")";
        out += "\n";
    }
    return out;
}

const char* const kReply = "# What I did\n"
                           "\n"
                           "I moved **the player** and wrote `scripts/player.js`.\r\n"
                           "See [the docs](docs/a.md) or res://art/hero.png.\n"
                           "\n"
                           "```js\n"
                           "const speed = 4; // per second\n"
                           "\n"
                           "player.move(speed);\n"
                           "```\n"
                           "\n"
                           "- one\n"
                           "- two\n"
                           "  still two\n"
                           "\n"
                           "| name | value |\n"
                           "|------|-------|\n"
                           "| speed | 4 |\n"
                           "![shot](art/shot.png)\n"
                           "> quoted\n"
                           "> twice\n";

}  // namespace

TEST_CASE("ai conversation: a message becomes blocks") {
    AiConversation c;
    ChatItem user = message(ChatItem::Kind::User, "move # it\n\n- really");
    user.images = {"art/in.png"};
    c.sync({user, message(ChatItem::Kind::Assistant, kReply)});
    CHECK(kinds(c) == std::vector<K>{K::Speaker, K::Paragraph, K::Picture, K::Speaker, K::Heading, K::Paragraph,
                                     K::Code, K::List, K::Table, K::Picture, K::Paragraph});
    CHECK(c.block(0).user);
    CHECK(c.block(0).text == "You");
    CHECK(c.block(1).text == "move # it\n\n- really");  // the person's text is not Markdown: kept whole
    CHECK(c.block(2).pictures == std::vector<std::string>{"art/in.png"});
    CHECK(c.block(4).text == "What I did");
    CHECK(c.block(4).level == 1);
    CHECK(c.block(5).text == "I moved the player and wrote scripts/player.js.\nSee the docs or res://art/hero.png.");
    std::vector<std::string> targets;
    for (const auto& s : c.block(5).spans) targets.push_back(s.target);
    CHECK(targets == std::vector<std::string>{"", "scripts/player.js", "docs/a.md", "res://art/hero.png"});
    CHECK(c.block(6).info == "js");
    CHECK(c.block(6).text == "const speed = 4; // per second\n\nplayer.move(speed);");
    CHECK(c.block(7).text == "\xE2\x80\xA2 one\n\xE2\x80\xA2 two\n  still two");
    CHECK(c.block(8).text == "name   value\n-----  -----\nspeed  4");
    CHECK(c.block(9).pictures == std::vector<std::string>{"art/shot.png"});
    CHECK(c.block(10).quote);
    CHECK(c.block(10).text == "quoted\ntwice");
}

TEST_CASE("ai conversation: names with underscores stay, and an odd mark is text") {
    AiConversation c;
    c.sync({message(ChatItem::Kind::Assistant,
                    "call scene_list_entities with *care* and 2 * 3 * 4, a `tick and __init__.py")});
    CHECK(c.block(1).text == "call scene_list_entities with care and 2 * 3 * 4, a `tick and __init__.py");
    c.clear();
    c.sync({message(ChatItem::Kind::Assistant, "__very bold__ pkg.__init__ __name__ ``a ` b`` done")});
    CHECK(c.block(1).text == "very bold pkg.__init__ __name__ a ` b done");
}

TEST_CASE("ai conversation: what the person wrote is shown and copied as it is") {
    const std::string typed = "C:\\proj\\.factoria\\ai `x` **y** [a](b)\n\n\n  # not a heading\n```\n- not a list";
    AiConversation c;
    c.sync({message(ChatItem::Kind::User, typed)});
    REQUIRE(c.size() == 2);
    CHECK(c.block(1).kind == K::Paragraph);
    CHECK(c.block(1).text == typed);
    CHECK(c.block(1).spans.empty());
    CHECK(c.copy(1, 0, 1, c.block(1).text.size(), false) == typed);
    // Typed on top of it: the same from the piece that arrives.
    std::vector<ChatItem> items = {message(ChatItem::Kind::User, "**a**")};
    c.clear();
    c.sync(items);
    items[0].text += " and `b`";
    c.sync(items);
    CHECK(c.block(1).text == "**a** and `b`");
}

TEST_CASE("ai conversation: rows of dashes stay, a line of backticks opens no fence, a long list stays a list") {
    AiConversation c;
    c.sync({message(ChatItem::Kind::Assistant, "| a | b |\n|---|---|\n| - | - |\n| 1 | 2 |")});
    REQUIRE(c.size() == 2);
    CHECK(c.block(1).text == "a  b\n-  -\n-  -\n1  2");
    c.clear();
    c.sync({message(ChatItem::Kind::Assistant, "```x``` is the command\n\nand more")});
    CHECK(kinds(c) == std::vector<K>{K::Speaker, K::Paragraph, K::Paragraph});
    CHECK(c.block(1).text == "x is the command");
    // A list cut in blocks at a line that goes on from its item: read by pieces it is still the list.
    std::string list;
    for (int i = 0; i < 60; ++i) list += "- item " + std::to_string(i) + "\n  goes on\n  and on\n";
    AiConversation whole, pieces;
    whole.sync({message(ChatItem::Kind::Assistant, list)});
    std::vector<ChatItem> items = {message(ChatItem::Kind::Assistant, "")};
    for (std::size_t at = 0; at < list.size(); at += 5) {
        items[0].text += list.substr(at, 5);
        pieces.sync(items);
    }
    for (std::size_t i = 1; i < pieces.size(); ++i) REQUIRE(pieces.block(i).kind == K::List);
    CHECK(dump(pieces) == dump(whole));
}

TEST_CASE("ai conversation: a long chat is read over several calls, and ends the same") {
    std::vector<ChatItem> items;
    for (int i = 0; i < 100; ++i) items.push_back(message(ChatItem::Kind::Assistant, std::string(4000, 'a')));
    AiConversation whole;
    CHECK(whole.sync(items));
    AiConversation c;
    int calls = 1;
    while (!c.sync(items, AiConversation::kSyncBytes) && calls < 200) ++calls;
    CHECK(calls > 1);
    CHECK(calls < 10);
    CHECK(dump(c) == dump(whole));
    // A budget smaller than one message still reads one each call.
    AiConversation one;
    CHECK_FALSE(one.sync(items, 0));
    CHECK(one.size() > 0);
}

TEST_CASE("ai conversation: pieces that arrive end as the whole text and touch only the end") {
    std::string reply = kReply;
    for (int i = 0; i < 60; ++i) reply += "A line of a long paragraph number " + std::to_string(i) + ".\n";
    reply += "```py\n" + std::string(9000, 'x') + "\n```\n" + std::string(5000, 'y') + " end\n";
    AiConversation whole;
    whole.sync({message(ChatItem::Kind::Assistant, reply)});
    for (const std::size_t piece : {std::size_t(1), std::size_t(7), std::size_t(503)}) {
        CAPTURE(piece);
        AiConversation c;
        std::vector<ChatItem> items = {message(ChatItem::Kind::Assistant, "")};
        std::vector<std::uint64_t> seen;
        for (std::size_t at = 0; at < reply.size(); at += piece) {
            items[0].text += reply.substr(at, piece);
            c.sync(items);
            // Only the last block or two of before may have changed.
            for (std::size_t i = 0; i + 2 < seen.size(); ++i) REQUIRE(c.block(i).revision == seen[i]);
            seen.clear();
            for (std::size_t i = 0; i < c.size(); ++i) seen.push_back(c.block(i).revision);
        }
        CHECK(dump(c) == dump(whole));
    }
}

TEST_CASE("ai conversation: a long reply is read in blocks of a bounded size, and each piece costs its own end") {
    std::string reply;
    while (reply.size() < (1u << 20)) reply += "Words of a paragraph that goes on for a while, then stops here.\n";
    AiConversation c;
    std::vector<ChatItem> items = {message(ChatItem::Kind::Assistant, reply)};
    c.sync(items);
    CHECK(c.size() > 400);
    for (std::size_t i = 0; i < c.size(); ++i) REQUIRE(c.block(i).text.size() <= 2 * AiConversation::kChunkBytes);
    const std::uint64_t before = c.parsed();
    for (int i = 0; i < 100; ++i) {
        items[0].text += " more";
        c.sync(items);
    }
    CHECK((c.parsed() - before) / 100 <= 3 * AiConversation::kCodeChunkBytes);
    CHECK(c.moved() == 0);
}

TEST_CASE("ai conversation: a tool call is folded, and unfolds by itself") {
    AiConversation c;
    ChatItem tool;
    tool.kind = ChatItem::Kind::Tool;
    tool.tool = "scene.create_entity";
    tool.input = Json{{"name", "Box"}};
    std::vector<ChatItem> items = {message(ChatItem::Kind::Assistant, "Working."), tool,
                                   message(ChatItem::Kind::Assistant, "Done.")};
    c.sync(items);
    REQUIRE(kinds(c) == std::vector<K>{K::Speaker, K::Paragraph, K::Tool, K::Speaker, K::Paragraph});
    CHECK(c.block(2).text.empty());
    CHECK(c.block(2).tool == fa::editor::AiToolState::Running);
    c.set_open(2, true, items);
    CHECK(c.block(2).text.find("\"name\": \"Box\"") != std::string::npos);
    const std::uint64_t after = c.block(4).revision;
    items[1].done = true;
    items[1].result = Json{{"id", std::string(10000, 'z')}};
    c.sync(items);
    CHECK(c.block(2).tool == fa::editor::AiToolState::Ok);
    CHECK(c.block(2).open);
    CHECK(c.block(2).text.size() < AiConversation::kShownArgs + AiConversation::kShownResult + 100);
    CHECK(c.block(4).revision == after);
    CHECK(c.moved() == 0);
    c.set_open(2, false, items);
    CHECK(c.block(2).text.empty());
    CHECK(c.find(2, 1) == std::optional<std::size_t>(4));
}

TEST_CASE("ai conversation: a change of many files unfolds to every name it keeps") {
    ChatItem run;
    run.kind = ChatItem::Kind::Run;
    for (int i = 0; i < 10; ++i) run.modified.push_back("scripts/m" + std::to_string(i) + ".js");
    run.added = {"art/last.png"};
    run.omitted = 3;
    AiConversation c;
    const std::vector<ChatItem> items = {run};
    c.sync(items);
    REQUIRE(c.size() == 1);
    CHECK(c.block(0).folds);
    CHECK_FALSE(c.block(0).open);
    CHECK(c.block(0).text.find("scripts/m7.js") != std::string::npos);
    CHECK(c.block(0).text.find("scripts/m8.js") == std::string::npos);
    CHECK(c.block(0).text.ends_with("... +6"));
    c.set_open(0, true, items);
    CHECK(c.block(0).open);
    CHECK(c.block(0).text.find("scripts/m9.js\n+ art/last.png\n... +3") != std::string::npos);
    c.set_open(0, false, items);
    CHECK(c.block(0).text.ends_with("... +6"));
}

TEST_CASE("ai conversation: a change lists its files, and what is asked stays at the end") {
    ChatItem run;
    run.kind = ChatItem::Kind::Run;
    run.modified = {"scenes/main.scene.json", "scripts/a.js"};
    run.added = {"art/new.png"};
    run.omitted = 5;
    run.sceneChanged = true;
    AiConversation c;
    std::vector<ChatItem> items = {run};
    c.sync(items);
    REQUIRE(c.size() == 1);
    CHECK(c.block(0).kind == K::Change);
    CHECK(c.block(0).files == 8);
    CHECK(c.block(0).sceneChanged);
    CHECK(c.block(0).text == "~ scenes/main.scene.json\n~ scripts/a.js\n+ art/new.png\n... +5");
    CHECK_FALSE(c.block(0).folds);
    c.set_open(0, true, items);  // nothing more to show
    CHECK_FALSE(c.block(0).open);
    AiAsk ask;
    ask.id = 7;
    ask.title = "Generate an image";
    ask.what = "a red box";
    ask.estimate = "$0.04";
    c.set_asks({ask});
    REQUIRE(c.size() == 2);
    CHECK(c.block(1).kind == K::Permission);
    const std::uint64_t asked = c.block(1).revision;
    items[0].revertedBy = "cp";
    items.push_back(message(ChatItem::Kind::Info, "reverted"));
    c.sync(items);
    CHECK(kinds(c) == std::vector<K>{K::Change, K::Info, K::Permission});
    CHECK(c.block(0).reverted);
    CHECK(c.block(2).revision == asked);
    c.set_asks({});
    CHECK(c.size() == 2);
}

TEST_CASE("ai conversation: copying across blocks, as text and as Markdown") {
    AiConversation c;
    c.sync({message(ChatItem::Kind::User, "please"),
            message(ChatItem::Kind::Assistant, "Some **bold** text.\n\n```js\na();\nb();\n```\n")});
    REQUIRE(c.size() == 5);
    const std::size_t all = 100;
    CHECK(c.copy(0, 0, 4, all, false) == "You\n\nplease\n\nAssistant\n\nSome bold text.\n\na();\nb();");
    CHECK(c.copy(0, 0, 4, all, true) ==
          "**You**\n\nplease\n\n**Assistant**\n\nSome **bold** text.\n\n```js\na();\nb();\n```");
    CHECK(c.copy(3, 5, 4, 3, false) == "bold text.\n\na()");
    CHECK(c.code_of(4) == "a();\nb();");
    CHECK(c.code_of(3).empty());
    c.set_labels({"Tú", "Asistente", "argumentos", "resultado"});
    c.sync({message(ChatItem::Kind::User, "please")});
    CHECK(c.block(0).text == "Tú");
}

TEST_CASE("ai conversation: a long code block is one to copy") {
    std::string code;
    for (int i = 0; i < 100; ++i) code += "line" + std::to_string(i) + "\n";
    AiConversation c;
    c.sync({message(ChatItem::Kind::Assistant, "```\n" + code + "```\n")});
    CHECK(c.size() == 4);  // who says it and three pieces
    code.pop_back();
    CHECK(c.code_of(3) == code);
    CHECK(c.copy(0, 0, 3, std::string::npos, true) == "**Assistant**\n\n```\n" + code + "\n```");
}

TEST_CASE("ai conversation: the colours of a line of code") {
    std::vector<fa::toolui::TextToken> t;
    CHECK(fa::editor::ai_code_tokens("js", "const a = f(\"x\", 2); /* b", 0, &t) == 1);
    REQUIRE(t.size() == 5);
    using R = fa::toolui::SyntaxRole;
    CHECK(t[0].role == R::Keyword);
    CHECK(t[1].role == R::Function);
    CHECK(t[2].role == R::String);
    CHECK(t[3].role == R::Number);
    CHECK(t[4].role == R::Comment);
    CHECK(fa::editor::ai_code_tokens("js", "c */ var", 1, &t) == 0);
    CHECK(fa::editor::ai_code_tokens("py", "x = 1  # not /* open", 0, nullptr) == 0);
}

TEST_CASE("ai conversation: the chats and which run or wait") {
    fa::editor::AiChats chats;
    chats.add(1);
    chats.add(2);
    const std::string first = chats.tabs[0].id;
    const auto rows = fa::editor::ai_chat_rows(
        chats, [&](const std::string& id) { return id == first; }, [](const std::string&) { return false; });
    REQUIRE(rows.size() == chats.tabs.size());
    CHECK(rows[0].running);
    CHECK_FALSE(rows[1].running);
    CHECK(rows.back().active);
}
