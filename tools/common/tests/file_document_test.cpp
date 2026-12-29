// The document of a project's file editor (fa/tooling/file_document.h): the operations, their Undo, and the file
// written again as it was.
#include <doctest.h>

#include <memory>
#include <string>

#include "fa/tooling/file_document.h"

using namespace fa;

namespace {

Json op(const char* kind, const char* path, Json value = nullptr) {
    Json out{{"op", kind}, {"path", path}};
    if (std::string(kind) != "remove") out["value"] = std::move(value);
    return out;
}

FileDocument of(const std::string& text) {
    FileDocument out;
    out.reset(read_document(text, false));
    return out;
}

}  // namespace

TEST_CASE("file document: an operation and the one that takes it back") {
    const Json was = Json::parse(R"({"a":1,"b":[10,20],"c":{"d":true},"e":0})");
    for (const Json& change :
         {op("replace", "/a", 2), op("add", "/b/1", 15), op("add", "/b/-", 30), op("remove", "/b/0"),
          op("add", "/c/x", "new"), op("remove", "/c"), op("replace", "", Json::array({1}))}) {
        CAPTURE(change.dump());
        Json doc = was, undo, redo;
        REQUIRE(apply_document_op(doc, change, undo) == "");
        CHECK(doc != was);
        REQUIRE(apply_document_op(doc, undo, redo) == "");
        CHECK(doc.dump() == was.dump());  // the keys in their order too
    }
}

TEST_CASE("file document: an operation that cannot be made says why and changes nothing") {
    FileDocument d = of("{\"list\": [1]}\n");
    const std::string before = d.doc().dump();
    for (const Json& change : {op("replace", "/none", 1), op("replace", "/list/1", 1), op("add", "/list/7", 1),
                               op("replace", "list", 1), op("move", "/list", 1), op("remove", "")}) {
        CAPTURE(change.dump());
        CHECK(d.edit(Json::array({change}), 1, "") != "");
        CHECK(d.doc().dump() == before);
    }
    // All or nothing: the first of the two is taken back.
    CHECK(d.edit(Json::array({op("add", "/list/-", 2), op("replace", "/none", 1)}), 1, "") != "");
    CHECK(d.doc().dump() == before);
    CHECK_FALSE(d.dirty());
    CHECK(d.since().empty());
    Json deep = 1;
    for (int i = 0; i < kMaxDocumentDepth; ++i) deep = Json::array({deep});
    CHECK(d.edit(Json::array({op("replace", "/list", deep)}), 1, "").find("levels") != std::string::npos);
}

TEST_CASE("file document: one event or one gesture is one step of Undo, and saved is where it was saved") {
    FileDocument d = of("{\"n\": 0}\n");
    CHECK_FALSE(d.dirty());
    REQUIRE(d.edit(Json::array({op("replace", "/n", 1)}), 7, "") == "");
    REQUIRE(d.edit(Json::array({op("add", "/m", 1)}), 7, "") == "");  // the same event
    CHECK(d.dirty());
    REQUIRE(d.undo());
    CHECK(d.doc().dump() == R"({"n":0})");
    CHECK_FALSE(d.dirty());
    CHECK_FALSE(d.can_undo());
    REQUIRE(d.redo());
    CHECK(d.doc().dump() == R"({"n":1,"m":1})");

    d.saved(d.state());
    CHECK_FALSE(d.dirty());
    // A drag: many events, one step; after seal() the next one is a step of its own.
    for (int i = 0; i < 100; ++i) REQUIRE(d.edit(Json::array({op("replace", "/n", i)}), 100 + i, "drag") == "");
    d.seal();
    REQUIRE(d.edit(Json::array({op("replace", "/n", 500)}), 900, "drag") == "");
    REQUIRE(d.undo());
    CHECK(d.doc()["n"] == 99);
    REQUIRE(d.undo());
    CHECK(d.doc()["n"] == 1);
    CHECK_FALSE(d.dirty());
    REQUIRE(d.undo());
    CHECK(d.dirty());  // before what was saved
    REQUIRE(d.redo());
    CHECK_FALSE(d.dirty());
}

TEST_CASE("file document: only so many steps are kept") {
    FileDocument d = of("{\"n\": 0}\n");
    for (int i = 1; i <= int(kMaxDocumentSteps) + 5; ++i)
        REQUIRE(d.edit(Json::array({op("replace", "/n", i)}), std::uint64_t(i), "") == "");
    std::size_t undone = 0;
    while (d.undo()) ++undone;
    CHECK(undone == kMaxDocumentSteps);
    CHECK(d.doc()["n"] == 5);
    CHECK(d.dirty());
}

TEST_CASE("file document: the steps of Undo hold only so much, the newest always") {
    FileDocument d = of("{\"s\": \"\"}\n");
    const std::size_t big = std::size_t(5) << 20;  // a step holds what was there and what is there: about 10 MB
    for (int i = 0; i < 16; ++i)
        REQUIRE(d.edit(Json::array({op("replace", "/s", std::string(big, char('a' + i)))}), std::uint64_t(i + 1), "") ==
                "");
    CHECK(d.undo_bytes() <= kMaxDocumentUndoBytes);
    std::size_t undone = 0;
    while (d.undo()) ++undone;
    CHECK(undone == 6);
    while (d.redo()) {
    }
    CHECK(d.doc()["s"].get_ref<const std::string&>().front() == 'p');

    FileDocument one = of("{\"list\": []}\n");
    REQUIRE(one.edit(Json::array({op("add", "/list/-", 1)}), 1, "") == "");
    Json huge = Json::array();
    for (int i = 0; i < 9; ++i) huge.push_back(op("add", "/list/-", std::string(std::size_t(8) << 20, 'x')));
    REQUIRE(one.edit(huge, 2, "") == "");
    CHECK(one.undo_bytes() > kMaxDocumentUndoBytes);
    CHECK(one.undo());
    CHECK(one.doc()["list"].size() == 1);
    CHECK_FALSE(one.can_undo());  // the older step went
}

TEST_CASE("file document: a number a script sends back stays the document's") {
    const std::string text = "{\"f\": 1.0, \"o\": {\"id\": 9007199254740993, \"f\": 2.0, \"n\": 3}}\n";
    // What JavaScript sends for them.
    const Json sent = Json::parse(R"({"id":9007199254740992,"f":2,"n":4})");
    FileDocument d = of(text);
    REQUIRE(d.edit(Json::array({op("replace", "/o", sent), op("replace", "/f", 5)}), 1, "", nullptr, true) == "");
    CHECK(d.doc().dump() == R"({"f":5.0,"o":{"id":9007199254740993,"f":2.0,"n":4}})");
    FileDocument asked = of(text);
    REQUIRE(asked.edit(Json::array({op("replace", "/o", sent)}), 1, "") == "");
    CHECK(asked.doc()["o"] == sent);
}

TEST_CASE("file document: numbers a script cannot tell apart are never swapped in a list") {
    const std::string text = R"({"l": [{"id": 9007199254740992, "n": 1}, {"id": 9007199254740993, "n": 2}]})";
    FileDocument d = of(text);
    const std::string before = d.doc().dump();
    const Json second = Json::parse(R"([{"id":9007199254740992,"n":2}])");
    const Json whole = Json::object({{"l", second}});
    for (const auto& [path, value] : {std::pair<std::string, Json>{"/l", second}, {"", whole}}) {
        CAPTURE(path);
        const std::string why = d.edit(Json::array({op("replace", path.c_str(), value)}), 1, "", nullptr, true);
        CHECK(why.find("cannot tell apart") != std::string::npos);
        CHECK(d.doc().dump() == before);
        CHECK_FALSE(d.can_undo());
    }
    // The same list back, and one element by its path.
    const Json same = Json::parse(R"([{"id":9007199254740992,"n":1},{"id":9007199254740992,"n":2}])");
    REQUIRE(d.edit(Json::array({op("replace", "/l", same)}), 1, "", nullptr, true) == "");
    CHECK(d.doc().dump() == before);
    REQUIRE(d.edit(Json::array({Json::object({{"op", "remove"}, {"path", "/l/0"}})}), 2, "", nullptr, true) == "");
    CHECK(d.doc().dump() == R"({"l":[{"id":9007199254740993,"n":2}]})");
}

TEST_CASE("file document: what other threads read is the base with what was done since") {
    FileDocument d = of("{\"list\": []}\n");
    for (int i = 0; i < 5; ++i) REQUIRE(d.edit(Json::array({op("add", "/list/-", i)}), std::uint64_t(i + 1), "") == "");
    REQUIRE(d.undo());
    CHECK(apply_document_ops(*d.base(), d.since()) == d.doc());
    const std::size_t done = d.since().size();
    d.rebase(std::make_shared<const Json>(apply_document_ops(*d.base(), d.since())), done);
    CHECK(d.since().empty());
    CHECK(*d.base() == d.doc());
    REQUIRE(d.undo());
    CHECK(apply_document_ops(*d.base(), d.since()) == d.doc());
}

TEST_CASE("file document: a file is written again as it was") {
    const std::string cases[] = {
        "{\n  \"a\": 1,\n  \"b\": [\n    1,\n    2\n  ]\n}\n",  // two spaces
        "{\n  \"at\": [1, 2, 3]\n}\n",                          // lists on a line, as scenes are
        "{\n    \"a\": {\n        \"b\": 1\n    }\n}",          // four spaces, no last line end
        "{\r\n\t\"a\": 1\r\n}\r\n",                             // tabs and CRLF
        "\xEF\xBB\xBF{\n  \"a\": 1\n}\n",                       // a byte order mark
        "{\"a\":1,\"b\":[true,null]}",                          // one line
    };
    for (const std::string& text : cases) {
        CAPTURE(text);
        const ReadDocument read = read_document(text, false);
        REQUIRE(read.problem == "");
        CHECK(write_document(read.doc, read.format, false) == text);
    }
    const std::string words = "\xEF\xBB\xBF"
                              "one\r\ntwo";
    const ReadDocument read = read_document(words, true);
    REQUIRE(read.problem == "");
    CHECK(read.doc == "one\ntwo");
    CHECK(write_document(read.doc, read.format, true) == words);
}

TEST_CASE("file document: a file that cannot be edited says how to fix it") {
    CHECK(read_document("{\n  \"a\": ,\n}\n", false).problem.find("line 2") != std::string::npos);
    CHECK(read_document("\xff\xfe", true).problem.find("UTF-8") != std::string::npos);
    std::string deep(std::size_t(kMaxDocumentDepth) + 2, '[');
    deep += std::string(std::size_t(kMaxDocumentDepth) + 2, ']');
    CHECK(read_document(deep, false).problem.find("levels") != std::string::npos);
    CHECK(read_document(std::string(kMaxDocumentBytes + 1, ' '), false).problem.find("larger") != std::string::npos);
}
