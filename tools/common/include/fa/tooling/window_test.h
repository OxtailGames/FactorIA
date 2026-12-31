// window_test.*: a window of the project (tools/windows/<id>.js, docs/PROJECT_WINDOWS.md) without the editor, for tests
// and AIs. It is opened, read by role and name, pressed and typed into as a person would, and what it called is told. Its
// commands run with the rights of who drives it, no wider than the window declares; a stand-in answer takes the place of
// a command that is not to run.
#pragma once

#include <string>

namespace fa {

class CommandRegistry;

void register_window_test_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
