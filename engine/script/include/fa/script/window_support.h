// What the editor's windows made by a project (tools/windows/<id>.js, tools/editor) share with the script system, so
// there is one copy of it: the fixes of QuickJS's built-ins and the words of an untrusted project.
#pragma once

#include <memory>

struct JSContext;

namespace fa {

class CapabilityHintProvider;

// Replaces the QuickJS built-ins that have bugs (quickjs_fixes.cpp); called on a new context before any script runs.
void install_quickjs_fixes(JSContext* ctx);

// The sentence that says how a person trusts the project (script_tools.cpp).
const char* trust_how_text();
// The words of a capability refusal inside the code of an untrusted project's tool.
std::shared_ptr<const CapabilityHintProvider> untrusted_tool_hint();

}  // namespace fa
