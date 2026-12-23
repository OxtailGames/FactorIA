#include "script_snapshot.h"

#include <optional>
#include <utility>

#include "script_arena.h"
#include "script_internal.h"
#include "script_nav.h"

namespace fa {

namespace {
struct HeldValue {
    JSValue value = JS_UNDEFINED;
    bool valid = false;
    static HeldValue of(const JsVal& v) { return {v.get(), v.valid()}; }
    JsVal in(JSContext* ctx) const { return valid ? JsVal(ctx, value) : JsVal(); }
};
}  // namespace

struct ScriptImage {
    std::uint64_t runtimeSerial = 0;
    std::vector<std::uint8_t> heap;

    struct BehaviourImage {
        Entity entity;
        std::string path, className;
        HeldValue instance;
        bool started, enabledState, loadFailed, faulted, ending, dead, indexed;
    };
    std::vector<BehaviourImage> behaviours;
    std::vector<std::pair<std::string, HeldValue>> namespaces;
    struct ToolImage {
        std::string name, loadedAt;
        HeldValue fn;
    };
    std::vector<ToolImage> tools;
    std::vector<std::pair<JSValue, JSValue>> rejections;

    std::map<std::string, int> versions;
    std::map<std::string, std::set<std::string>> importers;
    std::map<std::string, std::string> firstImporter;
    std::map<std::string, std::vector<std::string>> moduleImports;
    std::set<std::string> everLoaded;
    std::map<std::string, std::int64_t> moduleMtime;

    std::vector<ScriptSystem::Impl::WaitingRef> waitingRefs;
    std::unordered_map<std::uint64_t, std::string> destroyedIds;
    std::vector<std::uint64_t> destroyedOrder;
    double timeScale = 1.0;
    float lastDt = 0.0f;
    std::uint64_t seed = 1;
    int generateJobs = 0;
    int nextWebSocketId = 1;

    struct NavImage {
        std::shared_ptr<NavHandle> handle;
        std::optional<NavCostGrid> grid;
        std::optional<NavFlowField> field;
    };
    std::vector<NavImage> nav;
};

namespace {
Result<void> idle(const ScriptSystem::Impl& I, const char* what) {
    const std::string head = std::string("cannot ") + what + " the scripts: ";
    if (!I.initialized) return Error{head + "they are not initialized", "call ScriptSystem::init first"};
    if (!I.arena)
        return Error{head + "the heap is not in an arena", "set FA_SCRIPT_ARENA=1 before the scripts start"};
    if (I.debugger) return Error{head + "a debugger is attached", "it holds values of the heap: run without it"};
    if (!I.guards.empty() || I.frameDepth != 0) return Error{head + "a script is running", "do it between frames"};
    return {};
}
}  // namespace

void ScriptSnapshotAccess::use_arena(ScriptSystem& scripts, bool on) { scripts.impl_->useArena = on; }
bool ScriptSnapshotAccess::uses_arena(const ScriptSystem& scripts) { return scripts.impl_->arena != nullptr; }

std::shared_ptr<ScriptImage> ScriptSnapshotAccess::make_image() { return std::make_shared<ScriptImage>(); }
std::size_t ScriptSnapshotAccess::heap_bytes(const ScriptImage& image) { return image.heap.size(); }
const std::vector<std::uint8_t>& ScriptSnapshotAccess::heap(const ScriptImage& image) { return image.heap; }

std::size_t ScriptSnapshotAccess::arena_committed(const ScriptSystem& scripts) {
    return scripts.impl_->arena ? scripts.impl_->arena->committed() : 0;
}

std::size_t ScriptSnapshotAccess::js_heap_in_use(const ScriptSystem& scripts) {
    if (!scripts.impl_->rt) return 0;
    JSMemoryUsage usage{};
    JS_ComputeMemoryUsage(scripts.impl_->rt, &usage);
    return static_cast<std::size_t>(usage.malloc_size);
}

void ScriptSnapshotAccess::run_gc(ScriptSystem& scripts) {
    if (scripts.impl_->rt) JS_RunGC(scripts.impl_->rt);
}

const char* ScriptSnapshotAccess::check_arena(const ScriptSystem& scripts) {
    return scripts.impl_->arena ? scripts.impl_->arena->check() : "";
}

Result<void> ScriptSnapshotAccess::capture(ScriptSystem& scripts, ScriptImage& into) {
    ScriptSystem::Impl& I = *scripts.impl_;
    if (auto r = idle(I, "capture"); !r) return r;
    into.runtimeSerial = I.runtimeSerial;
    I.arena->capture(into.heap);

    into.behaviours.clear();
    for (const auto& b : I.behaviours) {
        auto it = I.byEntity.find(b->entity.bits());
        into.behaviours.push_back({b->entity, b->path, b->className, HeldValue::of(b->instance), b->started,
                                   b->enabledState, b->loadFailed, b->faulted, b->ending, b->dead,
                                   it != I.byEntity.end() && it->second == b.get()});
    }
    into.namespaces.clear();
    for (const auto& [name, v] : I.namespaces) into.namespaces.emplace_back(name, HeldValue::of(v));
    into.tools.clear();
    for (const auto& [name, t] : I.tools) into.tools.push_back({name, t.loadedAt, HeldValue::of(t.fn)});
    into.rejections.clear();
    for (const auto& r : I.pendingRejections) into.rejections.emplace_back(r.promise, r.reason);

    into.versions = I.versions;
    into.importers = I.importers;
    into.firstImporter = I.firstImporter;
    into.moduleImports = I.moduleImports;
    into.everLoaded = I.everLoaded;
    into.moduleMtime = I.moduleMtime;
    into.waitingRefs = I.waitingRefs;
    into.destroyedIds = I.destroyedIds;
    into.destroyedOrder = I.destroyedOrder;
    into.timeScale = I.timeScale;
    into.lastDt = I.lastDt;
    into.seed = I.seed;
    into.generateJobs = I.generateJobs;
    into.nextWebSocketId = I.nextWebSocketId;

    into.nav.clear();
    for (const auto& [ptr, handle] : I.navRegistry->live) {
        ScriptImage::NavImage n;
        n.handle = handle;
        if (handle->grid) n.grid.emplace(*handle->grid);
        if (handle->field) n.field.emplace(*handle->field);
        into.nav.push_back(std::move(n));
    }
    return {};
}

Result<void> ScriptSnapshotAccess::restore(ScriptSystem& scripts, const ScriptImage& image) {
    ScriptSystem::Impl& I = *scripts.impl_;
    if (auto r = idle(I, "restore"); !r) return r;
    if (image.runtimeSerial != I.runtimeSerial)
        return Error{"cannot restore the scripts: the image is of another script runtime",
                     "an image lives as long as the runtime it was captured from"};
    bool reloaded = image.versions != I.versions || image.tools.size() != I.tools.size();
    for (const auto& t : image.tools) {
        auto it = I.tools.find(t.name);
        reloaded = reloaded || it == I.tools.end() || it->second.loadedAt != t.loadedAt;
    }
    if (reloaded)
        return Error{"cannot restore the scripts: modules or tools were reloaded since the capture", "capture again"};
    // The only step that can fail, and it changes nothing when it does.
    if (!I.arena->restore(image.heap))
        return Error{"cannot restore the scripts: no memory for the heap image", "free memory and try again"};

    // The C++ holders let go of their values WITHOUT freeing them (their counts were in the heap that was just replaced)
    // and take the captured ones without duplicating them (the image already counts those holders).
    for (auto& b : I.behaviours) b->instance.release();
    for (auto& [name, v] : I.namespaces) v.release();
    I.byEntity.clear();
    I.behaviours.clear();
    for (const auto& s : image.behaviours) {
        auto b = std::make_unique<Behaviour>();
        b->entity = s.entity;
        b->path = s.path;
        b->className = s.className;
        b->instance = s.instance.in(I.ctx);
        b->started = s.started;
        b->enabledState = s.enabledState;
        b->loadFailed = s.loadFailed;
        b->faulted = s.faulted;
        b->ending = s.ending;
        b->dead = s.dead;
        if (s.indexed) I.byEntity[s.entity.bits()] = b.get();
        I.behaviours.push_back(std::move(b));
    }
    I.namespaces.clear();
    for (const auto& [name, v] : image.namespaces) I.namespaces.emplace(name, v.in(I.ctx));
    for (const auto& t : image.tools) {
        ToolEntry& entry = I.tools.find(t.name)->second;
        entry.fn.release();
        entry.fn = t.fn.in(I.ctx);
    }
    I.pendingRejections.clear();
    for (const auto& [promise, reason] : image.rejections) I.pendingRejections.push_back({promise, reason});

    I.versions = image.versions;
    I.importers = image.importers;
    I.firstImporter = image.firstImporter;
    I.moduleImports = image.moduleImports;
    I.everLoaded = image.everLoaded;
    I.moduleMtime = image.moduleMtime;
    I.waitingRefs = image.waitingRefs;
    I.destroyedIds = image.destroyedIds;
    I.destroyedOrder = image.destroyedOrder;
    I.timeScale = image.timeScale;
    I.lastDt = image.lastDt;
    I.seed = image.seed;
    I.generateJobs = image.generateJobs;
    // Connections opened after the capture belong to the discarded future: no script knows them any more.
    I.websockets.erase(I.websockets.lower_bound(image.nextWebSocketId), I.websockets.end());

    I.navRegistry->live.clear();
    for (const auto& n : image.nav) {
        I.navRegistry->live.emplace(n.handle.get(), n.handle);
        if (n.grid) *n.handle->grid = *n.grid;
        if (n.field) *n.handle->field = *n.field;
    }
    return {};
}

}  // namespace fa
