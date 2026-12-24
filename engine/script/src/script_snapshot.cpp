#include "fa/script/snapshot.h"

#include <algorithm>
#include <cctype>
#include <optional>
#include <string_view>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/js_capability_scan.h"
#include "fa/core/log.h"
#include "fa/render/renderer.h"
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

// The used part of the heap arena and, bit by bit, every JSValue the C++ side holds (no dup, no free: their reference
// counts are in the heap image, so they already match) with the plain state that must agree with the heap.
struct ScriptImageData {
    std::uint64_t runtimeSerial = 0;
    std::vector<std::uint8_t> heap;
    ScriptInbox::Mark mark;  // where the record of the outside stood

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
    bool pausedBySuspend = false;
    double scaleBeforeSuspend = 1.0;

    std::set<std::string> textures;  // ids of the run-time textures alive
    int nextPlainTexture = 1;
    std::size_t wfcJobs = 0, assembleJobs = 0;  // generations the scripts had started
    int nextWebSocketId = 1;
    std::vector<int> openSockets;
    std::uint64_t sceneLoadsStarted = 0;

    struct NavImage {
        std::shared_ptr<NavHandle> handle;
        std::optional<NavCostGrid> grid;
        std::optional<NavFlowField> field;
    };
    std::vector<NavImage> nav;
};

ScriptImage::ScriptImage() = default;
ScriptImage::~ScriptImage() = default;
ScriptImage::ScriptImage(ScriptImage&&) noexcept = default;
ScriptImage& ScriptImage::operator=(ScriptImage&&) noexcept = default;

bool ScriptImage::empty() const { return !data_ || data_->heap.empty(); }

std::size_t ScriptImage::bytes() const {
    if (empty()) return 0;
    const ScriptImageData& d = *data_;
    std::size_t n = sizeof(d) + d.heap.size() + d.behaviours.size() * sizeof(ScriptImageData::BehaviourImage) +
                    d.destroyedOrder.size() * 64 + d.waitingRefs.size() * sizeof(ScriptSystem::Impl::WaitingRef);
    for (const auto& g : d.nav) {
        if (g.grid) n += static_cast<std::size_t>(g.grid->width()) * static_cast<std::size_t>(g.grid->height()) * 4;
        if (g.field) {
            const NavCostGrid& over = g.field->cost_grid();
            n += static_cast<std::size_t>(over.width()) * static_cast<std::size_t>(over.height()) * 5;
        }
    }
    return n;
}

namespace {
Result<void> idle(const ScriptSystem::Impl& I, const char* what) {
    // Built only for a refusal: a capture that goes ahead allocates nothing here.
    const auto head = [what] { return std::string("cannot ") + what + " the scripts: "; };
    if (!I.initialized) return Error{head() + "they are not initialized", "call ScriptSystem::init first"};
    if (!I.arena)
        return Error{
            head() + "their heap cannot be copied in this run",
            "on the web and on phones add \"runtime\": { \"rewind\": {} } to factoria.json, so the scripts know before "
            "they start (from C++: ScriptSystem::set_snapshots(true) before init)"};
    if (I.debugger) return Error{head() + "a debugger is attached", "it holds values of the heap: run without it"};
    if (!I.guards.empty() || I.frameDepth != 0) return Error{head() + "a script is running", "do it between frames"};
    return {};
}
}  // namespace

bool ScriptSnapshotAccess::available(const ScriptSystem& scripts) { return scripts.impl_->arena != nullptr; }

bool ScriptSnapshotAccess::debugger_attached(const ScriptSystem& scripts) { return scripts.impl_->debugger != nullptr; }

const std::vector<std::uint8_t>& ScriptSnapshotAccess::heap(const ScriptImage& image) {
    static const std::vector<std::uint8_t> none;
    return image.data_ ? image.data_->heap : none;
}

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

std::size_t ScriptSnapshotAccess::record_bytes(const ScriptSystem& scripts) { return scripts.impl_->inbox.bytes(); }

void ScriptSnapshotAccess::set_record_limits(ScriptSystem& scripts, std::size_t bytes, std::size_t entries) {
    scripts.impl_->inbox.set_limits(bytes, entries);
}

namespace {
bool identifier_char(char c) {
    return std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '$' ||
           (static_cast<unsigned char>(c) & 0x80);
}

// The word that ends right before `at`, white space skipped: its text and where it starts.
std::pair<std::string_view, std::size_t> word_before(std::string_view code, std::size_t at) {
    while (at > 0 && std::isspace(static_cast<unsigned char>(code[at - 1]))) --at;
    std::size_t start = at;
    while (start > 0 && identifier_char(code[start - 1])) --start;
    return {code.substr(start, at - start), start};
}

char next_char(std::string_view code, std::size_t& at) {
    while (at < code.size() && std::isspace(static_cast<unsigned char>(code[at]))) ++at;
    return at < code.size() ? code[at] : '\0';
}

// The word after `.` at `at`, "" when there is none.
std::string_view member_after(std::string_view code, std::size_t at) {
    if (next_char(code, at) != '.') return {};
    ++at;
    next_char(code, at);
    std::size_t end = at;
    while (end < code.size() && identifier_char(code[end])) ++end;
    return code.substr(at, end - at);
}

// Reads of the wall clock in the code of one module (comments and strings already blanked).
void scan_wall_clock(const std::string& file, std::string_view code, std::vector<ScriptSnapshotIssue>& out) {
    const std::string fix =
        "count time with time.elapsed or the dt of onFixedUpdate; for the calendar date use game.today()";
    for (std::size_t at = 0; at < code.size(); ++at) {
        if (!identifier_char(code[at]) || (at > 0 && identifier_char(code[at - 1]))) continue;
        std::size_t end = at;
        while (end < code.size() && identifier_char(code[end])) ++end;
        const std::string_view word = code.substr(at, end - at);
        if (word != "Date" && word != "performance") continue;
        std::size_t start = at;  // where the expression starts: `globalThis.Date` is Date, `level.Date` is not
        auto before = word_before(code, start);
        if (before.first.empty() && before.second > 0 && code[before.second - 1] == '.') {
            const auto owner = word_before(code, before.second - 1);
            if (owner.first != "globalThis" && owner.first != "window") continue;
            start = owner.second;
            before = word_before(code, start);
        }
        std::string what;
        const std::string_view member = member_after(code, end);
        if (member == "now")
            what = std::string(word) + ".now()";
        else if (word == "Date" && member.empty()) {
            std::size_t p = end;
            const bool call = next_char(code, p) == '(';
            const bool made = before.first == "new";
            if (call) ++p;
            const bool empty = call && next_char(code, p) == ')';
            if (made && (empty || !call))
                what = "new Date()";
            else if (!made && call)
                what = "Date()";
        }
        if (what.empty()) continue;
        const int line =
            1 + static_cast<int>(std::count(code.begin(), code.begin() + static_cast<std::ptrdiff_t>(at), '\n'));
        out.push_back({file, line, what + " reads the wall clock: a replay gets another value", fix});
    }
}
}  // namespace

bool ScriptSnapshotAccess::running(const ScriptSystem& scripts) {
    return !scripts.impl_->guards.empty() || scripts.impl_->frameDepth != 0;
}

Json ScriptSnapshotAccess::kept_state(ScriptSystem& scripts) {
    ScriptSystem::Impl& I = *scripts.impl_;
    Json out = Json::array();
    if (!I.initialized) return out;
    const ScriptSystem::Impl::FrameScope frameScope(I);
    for (const auto& b : I.behaviours) {
        if (b->dead || !b->instance.valid()) continue;
        const JsVal type(I.ctx, JS_GetPropertyStr(I.ctx, b->instance.get(), "constructor"));
        const JsVal marked(I.ctx, JS_GetPropertyStr(I.ctx, type.get(), "keepOnRestore"));
        if (JS_IsUndefined(marked.get())) continue;
        const Json names = I.to_json(marked.get());
        const bool strings =
            names.is_array() && std::all_of(names.begin(), names.end(), [](const Json& n) { return n.is_string(); });
        if (!strings) {
            FA_WARN("rewind",
                    "{}: {}.keepOnRestore is an array of property names, e.g. static keepOnRestore = [\"rewindsLeft\"]",
                    b->path, b->className);
            continue;
        }
        for (const Json& n : names) {
            const std::string key = n.get<std::string>();
            const JsVal value(I.ctx, JS_GetPropertyStr(I.ctx, b->instance.get(), key.c_str()));
            if (JS_IsException(value.get())) JS_FreeValue(I.ctx, JS_GetException(I.ctx));  // a getter that threw
            if (JS_IsException(value.get()) || JS_IsUndefined(value.get()) || JS_IsFunction(I.ctx, value.get()))
                continue;
            out.push_back(Json::object({{"entity", b->entity.bits()},
                                        {"class", b->className},
                                        {"key", key},
                                        {"value", I.to_json(value.get())}}));
        }
    }
    return out;
}

void ScriptSnapshotAccess::apply_kept_state(ScriptSystem& scripts, const Json& kept) {
    ScriptSystem::Impl& I = *scripts.impl_;
    if (!I.initialized || !kept.is_array() || kept.empty()) return;
    const ScriptSystem::Impl::FrameScope frameScope(I);
    for (const Json& k : kept) {
        const std::uint64_t entity = k.value("entity", std::uint64_t{0});
        const std::string type = k.value("class", std::string());
        for (const auto& b : I.behaviours) {
            if (b->dead || !b->instance.valid() || b->entity.bits() != entity || b->className != type) continue;
            const std::string key = k.value("key", std::string());
            if (JS_SetPropertyStr(I.ctx, b->instance.get(), key.c_str(), I.from_json(k.value("value", Json()))) < 0)
                JS_FreeValue(I.ctx, JS_GetException(I.ctx));
            break;
        }
    }
}

std::vector<ScriptSnapshotIssue> ScriptSnapshotAccess::issues(ScriptSystem& scripts) {
    ScriptSystem::Impl& I = *scripts.impl_;
    std::vector<ScriptSnapshotIssue> out;
    if (!I.initialized) return out;
    for (const std::string& file : I.everLoaded) {
        // Tools and tests are not part of the game that is replayed.
        if (file.starts_with("tools/") || file.starts_with("tests/")) continue;
        const auto source = fs::read_text(file);
        if (source.ok()) scan_wall_clock(file, mask_js_source(source.value()).bare, out);
    }
    if (I.generateJobs > 0)
        out.push_back({"", 0, "a tilemap.generate or level.assemble is running: its solver is outside the script heap",
                       "capture before it starts or after it has finished (await it while the level loads)"});
    if (!I.readingSceneLoads.empty())
        out.push_back({"", 0,
                       "a scene.load with { async: true } is reading its files: a replay does not switch the scene",
                       "capture before it starts or once the new scene runs"});
    return out;
}

void ScriptSnapshotAccess::forget_before(ScriptSystem& scripts, const ScriptImage& oldest) {
    if (!oldest.empty() && oldest.data_->runtimeSerial == scripts.impl_->runtimeSerial)
        scripts.impl_->inbox.forget_before(oldest.data_->mark);
}

Result<void> ScriptSnapshotAccess::capture(ScriptSystem& scripts, ScriptImage& into) {
    ScriptSystem::Impl& I = *scripts.impl_;
    if (auto r = idle(I, "capture"); !r) return r;
    if (I.generateJobs > 0)
        return Error{"cannot capture the scripts: a tilemap.generate or level.assemble is still running",
                     "its solver is outside the script heap: capture before it starts or after it has finished"};
    if (!I.readingSceneLoads.empty())
        return Error{"cannot capture the scripts: a scene.load with { async: true } is still reading its files",
                     "a replay would not switch the scene again: capture before it starts or once the new scene runs"};
    if (!into.data_) into.data_ = std::make_unique<ScriptImageData>();
    ScriptImageData& d = *into.data_;
    I.inbox.activate();
    d.mark = I.inbox.mark();
    d.runtimeSerial = I.runtimeSerial;
    I.arena->capture(d.heap);

    d.behaviours.clear();
    for (const auto& b : I.behaviours) {
        auto it = I.byEntity.find(b->entity.bits());
        d.behaviours.push_back({b->entity, b->path, b->className, HeldValue::of(b->instance), b->started,
                                b->enabledState, b->loadFailed, b->faulted, b->ending, b->dead,
                                it != I.byEntity.end() && it->second == b.get()});
    }
    d.namespaces.clear();
    for (const auto& [name, v] : I.namespaces) d.namespaces.emplace_back(name, HeldValue::of(v));
    d.tools.clear();
    for (const auto& [name, t] : I.tools) d.tools.push_back({name, t.loadedAt, HeldValue::of(t.fn)});
    d.rejections.clear();
    for (const auto& r : I.pendingRejections) d.rejections.emplace_back(r.promise, r.reason);

    d.versions = I.versions;
    d.importers = I.importers;
    d.firstImporter = I.firstImporter;
    d.moduleImports = I.moduleImports;
    d.everLoaded = I.everLoaded;
    d.moduleMtime = I.moduleMtime;
    d.waitingRefs = I.waitingRefs;
    d.destroyedIds = I.destroyedIds;
    d.destroyedOrder = I.destroyedOrder;
    d.timeScale = I.timeScale;
    d.lastDt = I.lastDt;
    d.seed = I.seed;
    d.pausedBySuspend = I.pausedBySuspend;
    d.scaleBeforeSuspend = I.scaleBeforeSuspend;
    d.textures.clear();
    for (const auto& [id, img] : I.runtimeTextures) d.textures.insert(id);
    d.nextPlainTexture = I.nextPlainTexture;
    d.wfcJobs = I.wfcJobIds.size();
    d.assembleJobs = I.assembleJobIds.size();
    d.nextWebSocketId = I.nextWebSocketId;
    d.openSockets.clear();
    for (const auto& [id, entry] : I.websockets) d.openSockets.push_back(id);
    d.sceneLoadsStarted = I.sceneLoadsStarted;

    d.nav.clear();
    for (const auto& [ptr, handle] : I.navRegistry->live) {
        ScriptImageData::NavImage n;
        n.handle = handle;
        if (handle->grid) n.grid.emplace(*handle->grid);
        if (handle->field) n.field.emplace(*handle->field);
        d.nav.push_back(std::move(n));
    }
    return {};
}

bool ScriptSnapshotAccess::same_code(const ScriptSystem& scripts, const ScriptImage& image) {
    const ScriptSystem::Impl& I = *scripts.impl_;
    if (image.empty()) return false;
    const ScriptImageData& d = *image.data_;
    if (d.runtimeSerial != I.runtimeSerial || d.versions != I.versions || d.tools.size() != I.tools.size())
        return false;
    for (const auto& t : d.tools) {
        const auto it = I.tools.find(t.name);
        if (it == I.tools.end() || it->second.loadedAt != t.loadedAt) return false;
    }
    return true;
}

Result<void> ScriptSnapshotAccess::can_restore(ScriptSystem& scripts, const ScriptImage& image) {
    ScriptSystem::Impl& I = *scripts.impl_;
    if (auto r = idle(I, "restore"); !r) return r;
    if (image.empty()) return Error{"cannot restore the scripts: the image is empty", "capture into it first"};
    const ScriptImageData& d = *image.data_;
    if (d.runtimeSerial != I.runtimeSerial)
        return Error{"cannot restore the scripts: the image is of another script runtime",
                     "an image lives as long as the runtime it was captured from"};
    if (!same_code(scripts, image))
        return Error{"cannot restore the scripts: modules or tools were reloaded since the capture",
                     "a hot reload ends the images taken before it: capture again"};
    if (!I.inbox.can_rewind(d.mark))
        return Error{"cannot restore the scripts: the record of what arrived from outside since this capture is no "
                     "longer complete",
                     "restore a newer image (the record is capped: forget_before() the images you will not use)"};
    if (d.sceneLoadsStarted != I.sceneLoadsStarted)
        return Error{"cannot restore the scripts: a scene.load with { async: true } was started since the capture",
                     "a replay would not switch the scene again: capture again once the new scene runs"};
    for (const int id : d.openSockets)
        if (I.releasedSockets.count(id))
            return Error{"cannot restore the scripts: a WebSocket that was open at the capture was dropped by a scene "
                         "change since",
                         "the restored game would wait on it for ever: capture again in the new scene"};
    if (!I.arena->prepare_restore(d.heap))
        return Error{"cannot restore the scripts: no memory for the heap image", "free memory and try again"};
    return {};
}

Result<void> ScriptSnapshotAccess::restore(ScriptSystem& scripts, const ScriptImage& image) {
    if (auto r = can_restore(scripts, image); !r) return r;
    ScriptSystem::Impl& I = *scripts.impl_;
    const ScriptImageData& d = *image.data_;
    // can_restore() made sure of the memory: this changes nothing when it does fail.
    if (!I.arena->restore(d.heap))
        return Error{"cannot restore the scripts: no memory for the heap image", "free memory and try again"};

    // The C++ holders let go of their values WITHOUT freeing them (their counts were in the heap that was just replaced)
    // and take the captured ones without duplicating them (the image already counts those holders).
    for (auto& b : I.behaviours) b->instance.release();
    for (auto& [name, v] : I.namespaces) v.release();
    // The holders and the nodes of both maps are used again, so a restore of the same game allocates nothing here.
    for (auto& [bits, b] : I.byEntity) b = nullptr;
    I.behaviours.resize(d.behaviours.size());
    for (std::size_t i = 0; i < d.behaviours.size(); ++i) {
        const auto& s = d.behaviours[i];
        if (!I.behaviours[i]) I.behaviours[i] = std::make_unique<Behaviour>();
        Behaviour* b = I.behaviours[i].get();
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
        if (s.indexed) I.byEntity[s.entity.bits()] = b;
    }
    std::erase_if(I.byEntity, [](const auto& e) { return e.second == nullptr; });
    for (const auto& [name, v] : d.namespaces) I.namespaces[name] = v.in(I.ctx);
    if (I.namespaces.size() != d.namespaces.size())  // a module loaded since the capture
        std::erase_if(I.namespaces, [&d](const auto& e) {
            return std::ranges::none_of(d.namespaces, [&e](const auto& kept) { return kept.first == e.first; });
        });
    for (const auto& t : d.tools) {
        ToolEntry& entry = I.tools.find(t.name)->second;
        entry.fn.release();
        entry.fn = t.fn.in(I.ctx);
    }
    I.pendingRejections.clear();
    for (const auto& [promise, reason] : d.rejections) I.pendingRejections.push_back({promise, reason});

    I.versions = d.versions;
    I.importers = d.importers;
    I.firstImporter = d.firstImporter;
    I.moduleImports = d.moduleImports;
    I.everLoaded = d.everLoaded;
    I.moduleMtime = d.moduleMtime;
    I.waitingRefs = d.waitingRefs;
    I.destroyedIds = d.destroyedIds;
    I.destroyedOrder = d.destroyedOrder;
    I.timeScale = d.timeScale;
    I.lastDt = d.lastDt;
    I.seed = d.seed;

    // Whether the app is in the background is the system's to say, now: a pause it made is undone or made to fit.
    I.pausedBySuspend = d.pausedBySuspend;
    I.scaleBeforeSuspend = d.scaleBeforeSuspend;
    if (!I.appSuspended)
        I.end_suspend_pause();
    else
        I.pause_for_suspend();

    // Textures made after the capture belong to the discarded future (a replay makes them again, under the same ids when
    // there is no renderer). One destroyed since stays destroyed.
    for (auto it = I.runtimeTextures.begin(); it != I.runtimeTextures.end();) {
        if (d.textures.count(it->first)) {
            ++it;
            continue;
        }
        if (Renderer* r = I.host->renderer()) r->destroy_runtime_texture(it->first);
        it = I.runtimeTextures.erase(it);
    }
    I.nextPlainTexture = d.nextPlainTexture;

    // Generations running now were started after the capture (none ran then): they are dropped, and a replay starts them
    // again.
    if (I.wfcJobIds.size() > d.wfcJobs) {
        I.host->drop_script_jobs({I.wfcJobIds.begin() + static_cast<std::ptrdiff_t>(d.wfcJobs), I.wfcJobIds.end()});
        I.wfcJobIds.resize(d.wfcJobs);
    }
    if (I.assembleJobIds.size() > d.assembleJobs) {
        I.host->drop_script_assemble_jobs(
            {I.assembleJobIds.begin() + static_cast<std::ptrdiff_t>(d.assembleJobs), I.assembleJobIds.end()});
        I.assembleJobIds.resize(d.assembleJobs);
    }
    I.generateJobs = 0;

    // Sockets stay as they are. Those opened after the capture are set aside until the replay opens them again; ids are
    // never rewound, so no event can reach another connection.
    I.websockets.merge(I.futureSockets);
    for (auto it = I.websockets.lower_bound(d.nextWebSocketId); it != I.websockets.end();)
        I.futureSockets.insert(I.websockets.extract(it++));

    I.navRegistry->live.clear();
    for (const auto& n : d.nav) {
        I.navRegistry->live.emplace(n.handle.get(), n.handle);
        if (n.grid) *n.handle->grid = *n.grid;
        if (n.field) *n.handle->field = *n.field;
    }
    I.inbox.rewind(d.mark);
    return {};
}

}  // namespace fa
