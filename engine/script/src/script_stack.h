// The call stack limit of the engine's QuickJS runtimes (the game's and the bytecode compiler's).
#pragma once

#include <cstddef>

#include "fa/core/thread_stack.h"

namespace fa {

// The most stack a script's calls may use before they throw a RangeError ("Maximum call stack size exceeded"), the same
// for the game's runtime and for the bytecode compiler, so nothing compiles that cannot run.
inline constexpr std::size_t kScriptStackBytes = std::size_t(2) * 1024 * 1024;

// kScriptStackBytes, or less on a thread whose stack cannot hold it with room to spare (an Android or iOS app thread, the
// web build's stack): the limit has to end before the native stack does, or deep recursion kills the process instead of
// throwing. Call it on the thread that runs the runtime, right after JS_NewRuntime or JS_UpdateStackTop.
inline std::size_t script_stack_budget() { return fit_stack_budget(kScriptStackBytes); }

}  // namespace fa
