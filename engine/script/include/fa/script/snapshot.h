// The live state of the scripts, captured in memory and put back in place, to take a running game back to an earlier step
// in the same process. It is not a save game and not a file format: an image holds addresses of the runtime it came from
// and dies with it. The World, physics, audio and the rest of the engine are captured by their own modules.
//
// What goes back: everything in the script heap (variables, objects, closures, pending promises, timers, tweens,
// listeners), behaviour instances, loaded modules, navigation grids and flow fields, time.scale.
// What reached the scripts from outside (answers of the platform and http.fetch, WebSocket events, load progress, storage
// reads) is recorded from the first capture on and handed again at the same fixed step, and a request a replay makes again
// is not sent again. What does not go back: saved storage, open sockets, audio, achievements and purchases, pictures of
// run-time textures. docs/SCRIPTING.md, "Snapshots".
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

class ScriptSystem;
struct ScriptImageData;

// One captured state. Keep it and capture into it again: it reuses its buffers.
class ScriptImage {
public:
    ScriptImage();
    ~ScriptImage();
    ScriptImage(ScriptImage&&) noexcept;
    ScriptImage& operator=(ScriptImage&&) noexcept;

    bool empty() const;         // nothing captured
    std::size_t bytes() const;  // memory it holds: nearly all of it is the copy of the heap

private:
    std::unique_ptr<ScriptImageData> data_;
    friend struct ScriptSnapshotAccess;
};

// Something in the running scripts that a replay would not repeat.
struct ScriptSnapshotIssue {
    std::string file;  // project path; empty when it is not one line of code
    int line = 0;
    std::string what, fix;
};

struct ScriptSnapshotAccess {
    // The heap is in an arena, so it can be captured: desktop always; the web and phones only when set_snapshots(true)
    // was called before the scripts started.
    static bool available(const ScriptSystem& scripts);
    static bool debugger_attached(const ScriptSystem& scripts);  // capture() refuses then, too

    // Between calls into the scripts (between frames or between two fixed steps). The first capture starts the record of
    // what arrives from outside. Refused, changing nothing, when there is no arena, a debugger is attached, a script is
    // running, a tilemap.generate or level.assemble is still running (its solver is outside the heap), or an async
    // scene.load is still reading. The switch that load ends in is the engine's, at the end of the frame: wait for it too.
    static Result<void> capture(ScriptSystem& scripts, ScriptImage& into);

    // Puts back what `image` holds. Refused, changing nothing, when the image is of another runtime, a module or a tool
    // was reloaded since, an async scene.load was started since, a WebSocket open at the capture was dropped by a scene
    // change since, or the record of what arrived since is no longer complete. The fixed steps that follow (and
    // dispatch_platform) hand over again what arrived after the capture, each at the step it arrived.
    static Result<void> restore(ScriptSystem& scripts, const ScriptImage& image);

    // What restore() would refuse, without touching anything; it also commits the memory the restore needs, so a
    // restore() right after it does not fail.
    static Result<void> can_restore(ScriptSystem& scripts, const ScriptImage& image);
    // Whether the code is still the one `image` was captured from: false once a module or a tool was (re)loaded, or for
    // another runtime. Cheap; can_restore refuses such an image.
    static bool same_code(const ScriptSystem& scripts, const ScriptImage& image);
    // No image older than `oldest` will be restored: the record drops what only those would need.
    static void forget_before(ScriptSystem& scripts, const ScriptImage& oldest);

    // What a replay or another machine would not repeat: loaded project code that reads the wall clock (Date.now(),
    // new Date(), performance.now()), and work in flight that lives outside the heap. For a determinism check.
    static std::vector<ScriptSnapshotIssue> issues(ScriptSystem& scripts);

    // A script call is on the stack: a capture or a restore has to wait until it has returned.
    static bool running(const ScriptSystem& scripts);

    // What behaviours mark to survive a restore (`static keepOnRestore = ["rewindsLeft"]`, docs/REWIND.md): read before
    // the restore, written back after it into the behaviours that exist then.
    static Json kept_state(ScriptSystem& scripts);
    static void apply_kept_state(ScriptSystem& scripts, const Json& kept);

    // ---- for tests ---------------------------------------------------------------------------------------------------
    static const std::vector<std::uint8_t>& heap(const ScriptImage& image);
    static std::size_t arena_committed(const ScriptSystem& scripts);
    static std::size_t js_heap_in_use(const ScriptSystem& scripts);  // QuickJS's own accounting
    static void run_gc(ScriptSystem& scripts);
    static const char* check_arena(const ScriptSystem& scripts);  // "" when the allocator's structures are sound
    static std::size_t record_bytes(const ScriptSystem& scripts);
    static void set_record_limits(ScriptSystem& scripts, std::size_t bytes, std::size_t entries);
};

}  // namespace fa
