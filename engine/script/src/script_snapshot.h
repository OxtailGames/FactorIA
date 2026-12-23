// PROTOTYPE (M123 C0): the live state of the scripts, captured in memory and put back in place in the same process.
// Not a public API and not a file format. The World, physics, audio and everything outside the JavaScript heap and the
// maps of ScriptSystem are somebody else's part.
//
// What an image holds: the used part of the heap arena (script_arena.h) and, bit by bit, every JSValue the C++ side holds
// (no dup, no free: their reference counts are in the heap image, so they already match) with the plain maps that must
// agree with the heap (behaviours, loaded modules, tools, unhandled rejections, destroyed ids, nav handles).
// What it does not hold: see ScriptSnapshotAccess::restore.
#pragma once

#include <cstddef>
#include <memory>
#include <vector>

#include "fa/core/types.h"
#include "fa/script/script.h"

namespace fa {

struct ScriptImage;

struct ScriptSnapshotAccess {
    // Must be called before ScriptSystem::init. The environment variable FA_SCRIPT_ARENA=1 does the same.
    static void use_arena(ScriptSystem& scripts, bool on);
    static bool uses_arena(const ScriptSystem& scripts);

    // Between frames only (no script running). `into` keeps its buffers from one capture to the next.
    static Result<void> capture(ScriptSystem& scripts, ScriptImage& into);
    // Puts back what `image` holds. Refused, changing nothing, when the image is of another runtime, or a module or a
    // tool was reloaded since. Not rewound: storage, errors, the calendar, requests in flight in the platform, preload
    // and generation jobs, WebSocket connections, run-time textures' pixels and whatever scripts changed in the engine.
    static Result<void> restore(ScriptSystem& scripts, const ScriptImage& image);

    static std::shared_ptr<ScriptImage> make_image();
    static std::size_t heap_bytes(const ScriptImage& image);
    static const std::vector<std::uint8_t>& heap(const ScriptImage& image);
    static std::size_t arena_committed(const ScriptSystem& scripts);
    static std::size_t js_heap_in_use(const ScriptSystem& scripts);  // QuickJS's own accounting
    static void run_gc(ScriptSystem& scripts);
    // "" when the allocator's structures are sound.
    static const char* check_arena(const ScriptSystem& scripts);
};

}  // namespace fa
