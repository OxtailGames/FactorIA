// What the command line of the Log offers while a line is typed.
#include <doctest.h>

#include <string>
#include <vector>

#include "log_command.h"

using fa::editor::log_completions;
using fa::editor::LogCommand;

namespace {

std::vector<LogCommand> commands() {
    return {{"scene.list_entities", "Lists the entities.", {{"limit", "integer", "How many.", false}}},
            {"scene.load", "Loads a scene.", {{"path", "string", "The file.", true}, {"keep", "boolean", "", false}}},
            {"undo", "Undoes.", {}},
            {"view.scene", "Shows the scene.", {}}};
}

std::vector<std::string> lines(const std::string& typed) {
    std::vector<std::string> out;
    for (const auto& offer : log_completions(typed, commands())) out.push_back(offer.line);
    return out;
}

using Lines = std::vector<std::string>;

}  // namespace

TEST_CASE("log completions: command names, those that begin with the text before those that hold it") {
    CHECK(lines("scene") == Lines{"scene.list_entities ", "scene.load ", "view.scene "});
    CHECK(lines("load") == Lines{"scene.load "});
    CHECK(lines("").empty());
    CHECK(lines("> scene").empty());  // JavaScript
    CHECK(lines("nothing").empty());
    CHECK(log_completions("s", commands(), 2).size() == 2);
}

TEST_CASE("log completions: the arguments of a command, with their docs") {
    const auto offers = log_completions("scene.load ", commands());
    REQUIRE(offers.size() == 2);
    CHECK(offers[0].line == "scene.load {\"path\": ");
    CHECK(offers[0].doc == "string, required: The file.");
    CHECK(lines("scene.load {") == Lines{"scene.load {\"path\": ", "scene.load {\"keep\": "});
    CHECK(lines("scene.load {\"ke") == Lines{"scene.load {\"keep\": "});
    // Given ones are not offered again; inside a value its own doc is shown, with nothing to complete.
    CHECK(lines("scene.load {\"path\": \"a{,\", ") == Lines{"scene.load {\"path\": \"a{,\", \"keep\": "});
    const auto value = log_completions("scene.load {\"path\": \"sc", commands());
    REQUIRE(value.size() == 1);
    CHECK(value[0].line.empty());
    CHECK(value[0].doc == "string, required: The file.");
    const auto bare = log_completions("undo ", commands());
    REQUIRE(bare.size() == 1);
    CHECK(bare[0].line.empty());
    CHECK(bare[0].doc == "Undoes.");
}
