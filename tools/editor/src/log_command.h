// What the Log panel's command line offers while a line is typed: the names of the commands, then the arguments of the
// one named, each with its doc, read from the registry. No editor and no drawing: tools/editor/tests/
// log_command_tests.cpp covers it. A line of JavaScript ("> code") is offered nothing.
#pragma once

#include <cstddef>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/command.h"

namespace fa::editor {

struct LogArg {
    std::string name, type, doc;
    bool required = false;
};

struct LogCommand {
    std::string name, summary;
    std::vector<LogArg> args;  // the required ones first, then by name
};

// The commands of a registry, by name, and the two words of the command line itself ("help", "clear").
std::vector<LogCommand> log_commands(const CommandRegistry& registry);

struct LogCompletion {
    std::string label;  // a command or an argument
    std::string doc;
    std::string line;  // the command line with it taken; "": only its doc is shown (a value is being typed)
};
std::vector<LogCompletion> log_completions(std::string_view line, const std::vector<LogCommand>& commands,
                                           std::size_t max = 6);

}  // namespace fa::editor
