// Private implementation of ScriptSystem (QuickJS glue).
#pragma once

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <deque>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <string>
#include <unordered_map>
#include <vector>

#include <quickjs.h>

#include "fa/core/log.h"
#include "fa/core/profiler.h"

#include "fa/platform/accessibility.h"
#include "fa/platform/websocket.h"
#include "fa/scene/serialize.h"
#include "fa/script/script.h"
#include "fa/services/platform.h"
#include "script_arena.h"
#include "script_inbox.h"
#include "script_clock.h"
#include "script_nav.h"
#include "script_storage.h"

namespace fa {

// A platform answer as the prelude's platformDeliver and platformStart get it: {id, method, ok, result | error: {code, message, hint}}.
Json platform_answer_json(const PlatformAnswer& answer);

// RAII holder for a JSValue (strict ownership).
// The engine's JS object classes (nav.createGrid / nav.flowField handles, debugger frames). QuickJS hands class ids out
// from a per-runtime counter while these live in globals, so every runtime reserves all of them, in this order, right
// after JS_NewRuntime (reserve_class_ids): each runtime's counter starts at the same id, so the ids match everywhere.
extern JSClassID g_navHandleClass;
extern JSClassID g_debugFrameClass;
void reserve_class_ids(JSRuntime* rt);

class JsVal {
public:
    JsVal() = default;
    JsVal(JSContext* ctx, JSValue v) : ctx_(ctx), v_(v) {}
    JsVal(const JsVal&) = delete;
    JsVal& operator=(const JsVal&) = delete;
    JsVal(JsVal&& o) noexcept : ctx_(o.ctx_), v_(o.v_) {
        o.ctx_ = nullptr;
        o.v_ = JS_UNDEFINED;
    }
    JsVal& operator=(JsVal&& o) noexcept {
        if (this != &o) {
            reset();
            ctx_ = o.ctx_;
            v_ = o.v_;
            o.ctx_ = nullptr;
            o.v_ = JS_UNDEFINED;
        }
        return *this;
    }
    ~JsVal() { reset(); }
    void reset() {
        if (ctx_) JS_FreeValue(ctx_, v_);
        ctx_ = nullptr;
        v_ = JS_UNDEFINED;
    }
    JSValue get() const { return v_; }
    JSValue release() {
        JSValue v = v_;
        v_ = JS_UNDEFINED;
        ctx_ = nullptr;
        return v;
    }
    bool valid() const { return ctx_ != nullptr; }

private:
    JSContext* ctx_ = nullptr;
    JSValue v_ = JS_UNDEFINED;
};

inline const std::string kProfOtherName{kProfOtherClass},
    kProfNoPath;  // profiler bucket for script time of no behaviour

struct Behaviour {
    Entity entity;
    std::string path;
    JsVal instance;
    std::string className;
    bool started = false;
    bool enabledState = false;  // onEnable has run and onDisable has not since
    bool loadFailed = false;
    bool faulted = false;  // timed out; skipped until reloaded
    bool ending = false;   // destroy_behaviour is running: its onDisable / onDestroy get no behaviour context
    bool dead = false;
    std::uint8_t runsOn = 0;  // `static runsOn`: 0 everywhere, 1 server, 2 owner
};

// The sentence that says how a person trusts the project (script_tools.cpp).
const char* trust_how_text();
std::shared_ptr<const CapabilityHintProvider>
untrusted_tool_hint();  // the words of a refusal inside an untrusted project's tool

struct ToolEntry {
    std::string commandName;
    std::string file;
    JsVal fn;
    std::string hash;      // sha256 of the tool file as it was read (what ran), first 16 hex digits
    std::string loadedAt;  // UTC ISO 8601 time with ms when the tool was (re)loaded
};

struct ScriptSystem::Impl {
    ScriptHost* host = nullptr;
    ScriptSystem* owner = nullptr;
    std::shared_ptr<ScriptDebugger> debugger;  // debug mode (set_debugger); null for a normal run
    bool exportedPlayer =
        false;  // set_exported_player: no read checks on the API objects; errors may blame an old player
    std::set<std::string> caseWarned;      // component names already warned about for a wrong case (find_type)
    std::set<std::string> netWriteWarned;  // "Component.field" a client's script wrote over the server's value
    bool netLive = false;                  // the network session delivers what arrived in the steps being replayed
    bool outsideMuted = false;             // set_outside_muted: nothing is asked of the platform
    bool inMatchStep = false;  // a step of a match or of net.sync_test: nothing of this machine alone is read
    std::map<std::string, const TypeInfo*>
        caseFixed;  // the same names -> the component they mean, so a repeat skips the search
    JSRuntime* rt = nullptr;
    JSContext* ctx = nullptr;
    // Snapshots (fa/script/snapshot.h): the heap in an arena of ours, so that it can be copied. Desktop: always; the web
    // and phones: when asked for before init (set_snapshots). The arena and the nav handles are declared before the JsVal
    // members, so those are destroyed first.
    bool snapshotsWanted = false;
    bool clockFixed = false;  // runtime.scriptClock "fixed": timers and tweens advance in the fixed step
    std::unique_ptr<ScriptArena> arena;
    ScriptInbox inbox;  // what arrived from outside, to hand it over again after a restore
    std::set<std::uint64_t> orphansLogged;
    std::unique_ptr<NavRegistry> navRegistry;  // only with the arena
    std::uint64_t runtimeSerial = 0;           // tells the images of one runtime from another's
    int observerId = -1;
    bool initialized = false;

    JsVal native;    // N: native API object (passed to the prelude)
    JsVal factoria;  // public namespace object of module "factoria"
    JsVal testApi;   // namespace object of module "factoria:test"
    JsVal hooks;     // H: hooks the prelude gives to C++
    JsVal running;   // factoria.js `running`: {of: the behaviour whose code runs}, what timers and listeners end with

    int generateJobs =
        0;  // tilemap.generate generations and level.assemble assemblies the script side still advances (factoria.js); dispatch_platform calls its generateTick while it is above 0
    std::vector<int>
        wfcJobIds;  // the jobs tilemap.generate_start answered to calls of the script (ScriptHost::drop_script_jobs)
    std::vector<int>
        assembleJobIds;  // the jobs level.assemble_start answered to calls of the script (another id space: ScriptHost::drop_script_assemble_jobs)
    // ---- WebSocket connections of the scripts (the `websocket` object of the prelude, docs/NETWORKING.md "WebSocket"). They
    // belong to the scene that opened them: resetScene releases every one, and what a client still reports after that is dropped.
    struct WebSocketEntry {
        std::unique_ptr<WebSocket> ws;
        std::deque<WebSocketEvent> pending;  // polled from the client, not yet given to the script
    };
    std::map<int, WebSocketEntry> websockets;
    int nextWebSocketId = 1;  // never reused, so an event can never be given to another connection
    // Connections opened after a restored capture, set aside until the replay opens them again (fa/script/snapshot.h).
    std::map<int, WebSocketEntry> futureSockets;
    // Connections dropped without an event since the first capture (a scene change): the scripts of an older image still
    // hold them, so that image is refused.
    std::set<int> releasedSockets;
    // scene.load with { async: true }: the engine switches the scene when the files are read, which a replay does not
    // repeat. No image is taken while one is reading, and none survives the start of one.
    std::set<int> readingSceneLoads;
    std::uint64_t sceneLoadsStarted = 0;
    static constexpr std::size_t kMaxWebSockets = 32;  // open at once; a game talks to a few servers
    // Gives the script the events that arrived since the last frame: at most 256 events and 8 MB per frame, the rest next frame.
    void deliver_websockets();
    // Everything that arrives from outside goes through here: handed to the scripts at once, and recorded when snapshots
    // are in use (script_inbox.h).
    void deliver(InboxDelivery what);
    void drain_inbox();                         // hands over what is due after a restore
    void hand_over(const InboxDelivery& what);  // calls the prelude's hook for it
    void hand_over_sockets(const std::vector<std::pair<int, WebSocketEvent>>& events);
    void call_hook(const char* label, const char* hook, std::initializer_list<JSValue> args);  // and runs the jobs
    bool orphaned(InboxKind kind, std::uint64_t id);  // the answer of a request the restored game has not made
    Json without_orphans(InboxKind kind, const Json& list);
    void begin_inbox_step();                 // a fixed step starts
    std::vector<ScriptPlugin> plugins;       // set_plugins: the `plugins` object of scripts
    std::function<bool()> projectTrustedFn;  // set_project_trusted; empty = not trusted
    // The host's answer, kept until the next reload_tools / run_tests / refresh_modules / project_trust_changed (they reset it and
    // ask again; the host's answer reads the trust record and the project's files by (path, size, time), so asking again is a
    // directory walk and a stat per code file, not a new hash of the project).
    std::optional<bool> trustCache;
    std::optional<bool>
        toolsLoadedTrusted;  // the answer reload_tools loaded the tools under (refresh_modules compares it)
    std::vector<SkippedTool> skippedTools;  // reload_tools: tools not evaluated because the project is not trusted
    SkippedTool* stub_for(const std::string& commandName);  // the skipped tool whose stub command is `commandName`
    bool project_trusted() {  // asked lazily; a test run asks only when something needs it
        if (!trustCache) trustCache = projectTrustedFn ? projectTrustedFn() : false;
        return *trustCache;
    }
    // >0 while the code of an untrusted project's tool (its top level, its modules, its handler and the jobs it pumps) runs: the
    // natives that reach the network, the platform's services or the clipboard refuse then, like a command that needs more than
    // {read, state}. The tests of an untrusted project are refused only what is real: a test that reaches the in-memory clipboard,
    // the scripted WebSocket server and the fake store (headless runs, `factoria test`, `factoria call`, the MCP server) touches
    // nothing outside the process. script.eval is bound for commands only (its CommandCapabilityScope), not for these natives.
    int untrustedRunning = 0;
    struct UntrustedCodeScope {
        int& counter;
        bool active;
        UntrustedCodeScope(int& c, bool on) : counter(c), active(on) {
            if (active) ++counter;
        }
        ~UntrustedCodeScope() {
            if (active) --counter;
        }
        UntrustedCodeScope(const UntrustedCodeScope&) = delete;
        UntrustedCodeScope& operator=(const UntrustedCodeScope&) = delete;
    };
    bool untrusted_code_running(bool real) {
        if (untrustedRunning > 0) return true;
        if (!real) return false;
        return inTestRun && !project_trusted();
    }
    // {message, hint} of the refusal of `what` (e.g. "http.fetch") when untrusted code runs, else nothing.
    // `real`: what the call would reach is outside the process (the system clipboard, a real store, the network).
    std::optional<std::pair<std::string, std::string>> untrusted_refusal(const std::string& what, bool real);
    Json plugins_json() const;  // [{name, error?, functions: [{name, doc}]}] (script_api.cpp)

    // ---- errors
    std::vector<ScriptError> errors;
    std::uint64_t errorSerial = 0;  // ScriptError::serial of the last one kept
    std::uint64_t errorEvents =
        0;  // every record_error call, before the duplicates are dropped (ScriptSystem::error_events)
    // ---- the bot (script_autoplay.cpp): game.phase marks are kept only while a play.auto run is on
    bool autoplayOn = false;
    bool autoplayHook =
        false;  // scripts/autoplay.js (or another module) registered a function and the run asked for it
    std::vector<ScriptSystem::AutoplayPhase> autoplayPhases;
    static constexpr std::size_t kMaxAutoplayPhases = 200;  // marks kept between two calls of autoplay_take_phases
    std::set<std::string> loggedKeys;
    std::string errorLabel;  // set_error_label
    // The ERROR records a test run collects itself (run_tests' sink), so a chatty test cannot push an earlier error out of the log ring
    // before testRun reads it. Null outside run_tests.
    struct TestErrors {
        std::mutex mu;
        std::vector<LogEntry> list;  // oldest first, capped at kMaxTestErrors
        std::size_t dropped = 0;
        std::uint64_t lastDroppedSeq =
            0;  // seq of the latest record dropped: logErrors reports the drop only to the test that saw it
    };
    static constexpr std::size_t kMaxTestErrors = 20000;
    std::shared_ptr<TestErrors> testErrors;
    struct Rejection {
        JSValue promise, reason;
    };  // rejected with no handler yet (owned); reported when the job queue drains
    std::vector<Rejection> pendingRejections;
    int promiseJob = 0;  // > 0 while a promise job runs: what an `await` left for later
    void flush_rejections();

    // ---- watchdog cuts (ScriptSystem::watchdog_cuts): every consumer of `timedOut` that is not a debugger terminate calls
    // record_cut, so a cut is never only a line in the log that a duplicate or a quiet call can drop.
    std::uint64_t cutCount = 0;
    // The latest kMaxCuts cuts. cuts[i] is cut number droppedCuts + i (counted from 0, as cutCount counts): when a new cut
    // finds the list full the oldest is dropped, so an index taken from cutCount at some point still finds the cuts after it.
    std::vector<ScriptWatchdogCut> cuts;
    std::uint64_t droppedCuts = 0;
    static constexpr std::size_t kMaxCuts = 100;
    // `label` is "path#method" (a behaviour), or a free text ("eval", "test 'x'"); `file` names the script when the label
    // has none (a test file, a module being loaded).
    void record_cut(const std::string& label, const std::string& file, const std::string& limit);

    // ---- guard (timeouts)
    // A guard limits the CPU time this thread spends in the script (a loaded machine, a script waiting on a native or a
    // debugger pause are not charged) and, as a hard cap for a script blocked forever, the wall clock: kWallCapFactor times
    // the limit.
    struct GuardFrame {
        std::string label;
        double seconds = 0;
        double cpuStart = 0;     // thread_cpu_seconds() when the guard was pushed (the frame budget times from it)
        double cpuDeadline = 0;  // thread_cpu_seconds() value at which the CPU limit runs out
        std::chrono::steady_clock::time_point wallDeadline;
        double wallCredit = 0;  // seconds of engine work the wall clock's deadline has already been moved by
    };
    static constexpr double kWallCapFactor = 8.0;
    double maxWallCredit = 60.0;            // set_wall_cap_factor's maxEngineSeconds
    double wallCapFactor = kWallCapFactor;  // ScriptSystem::set_wall_cap_factor (tests)
    bool timedOutWall = false;  // the frame that ran out hit the wall-clock cap (the CPU limit was not reached)
    std::vector<GuardFrame> guards;
    bool timedOut = false;
    bool lastCallTimedOut = false;
    std::string timedOutLabel;
    size_t timedOutDepth = 0;  // index in `guards` of the frame that ran out (a caller's frame is below the callee's)
    double timedOutSeconds = 0;
    double callbackLimit = 2.0;

    // ---- budgets (runtime.scriptMemoryMB, runtime.scriptFrameBudgetMs; fa/script/script_budget.h)
    double memoryLimitMB = 768.0;    // the heap cap of this runtime, resolved for this platform at init
    bool memoryLimitDefault = true;  // factoria.json did not set it (the error text says so)
    double frameBudgetMs = 8.0;      // 0 = off
    // Script time of the frame being played: the entry points of a frame (update, fixed_update, events...) add the time they
    // took, outermost one only. CPU time of this thread where the platform measures it finely, else the clock (budget_clock).
    int frameDepth = 0;       // > 0 inside an entry point of a frame
    double frameSeconds = 0;  // script time of the frame so far
    std::unordered_map<std::string, double>
        frameLabels;               // callback label -> time, for the callbacks that took >= 50 us
    double frameSmallSeconds = 0;  // the time of the callbacks that took less, and how many they were
    std::uint64_t frameSmallCalls = 0;
    // Frames still to end that load a scene: on_scene_loaded sets it (2 while the engine's frame is open, since the load is
    // applied before that frame's end_frame and the next frame runs the onStart calls, else 1), end_frame counts it down and
    // leaves those frames out of the budget.
    int loadFramesLeft = 0;
    bool frameOpen = false;                              // between begin_frame() and end_frame() of the engine's frame
    static constexpr double kMinLabelSeconds = 0.00005;  // a callback shorter than this is only counted, not named
    double budgetClock = 0;     // game time (the sum of the frames' dt): the rate limit of the warning counts it
    double nextBudgetWarn = 0;  // game time before which no further warning is logged
    std::uint64_t framesOverSinceWarn = 0;
    bool budgetWarned = false;
    static double budget_clock();
    bool budget_active() const { return frameBudgetMs > 0.0 && !debugger; }
    void end_frame(std::uint64_t frame, double dt);
    // Adds the time of its lifetime to the frame's script time, unless an outer one already counts it.
    struct FrameScope {
        explicit FrameScope(Impl& i) : I(i) {
            if (I.frameDepth++ == 0 && I.budget_active()) t0 = budget_clock();
        }
        ~FrameScope() {
            --I.frameDepth;
            if (t0 >= 0.0) I.frameSeconds += std::max(0.0, budget_clock() - t0);
        }
        FrameScope(const FrameScope&) = delete;
        FrameScope& operator=(const FrameScope&) = delete;
        Impl& I;
        double t0 = -1.0;
    };
    // "(> 5 s of CPU time)" or "(> 40 s on the clock)" for the guard that ran out last.
    std::string limit_text(double seconds) const;
    static double thread_cpu_seconds();
    // The engine did `seconds` of CPU work on a script's behalf (drawing the frame render.captureTexture or a screenshot
    // reads, which loads the scene's assets and, on a software renderer, compiles its shaders on this thread): every open
    // guard's CPU limit moves by that much, so the script is charged for its own work only. The wall-clock cap moves by the
    // `wallSeconds` the work took (a software renderer draws on threads of its own while this one waits), up to
    // maxWallCredit for a guard, so a script that captures in an endless loop is still stopped.
    void credit_engine_work(double cpuSeconds, double wallSeconds);
    // Credits what the engine does on a script's behalf from its construction to its destruction.
    struct EngineWork {
        explicit EngineWork(Impl& impl)
            : owner(impl), cpu(thread_cpu_seconds()), wall(std::chrono::steady_clock::now()) {}
        ~EngineWork() {
            owner.credit_engine_work(thread_cpu_seconds() - cpu,
                                     std::chrono::duration<double>(std::chrono::steady_clock::now() - wall).count());
        }
        EngineWork(const EngineWork&) = delete;
        EngineWork& operator=(const EngineWork&) = delete;
        Impl& owner;
        double cpu;
        std::chrono::steady_clock::time_point wall;
    };

    // ---- modules
    std::map<std::string, int> versions;                     // project path -> reload counter (0 = pristine)
    std::map<std::string, std::set<std::string>> importers;  // path -> modules that import it
    std::map<std::string, std::string> firstImporter;        // normalized name -> importer (for error text)
    // Static imports of every project module that was compiled, in source order: module name (with ?v=) -> names it imports.
    // Filled by normalize_module for every import it resolves, whether the loader then loads the target or finds it already
    // loaded, so it also holds the modules a check_syntax or a failed load left compiled and not evaluated, and the imports of
    // a dynamic import() that ran (it resolves its specifier the same way). bump_module_versions erases the entries it retires.
    std::map<std::string, std::vector<std::string>> moduleImports;
    std::map<std::string, JsVal> namespaces;  // normalized name -> module namespace
    std::set<std::string> everLoaded;
    std::map<std::string, std::int64_t> moduleMtime;  // file mtime when each module was last read
    // The last data module (.json) load_module could not parse: check_syntax reports THAT file (with line and column)
    // instead of the script that imports it.
    struct BrokenData {
        std::string file;
        Error error;
    };
    std::optional<BrokenData> brokenData;

    // ---- behaviours
    std::vector<std::unique_ptr<Behaviour>> behaviours;
    std::unordered_map<std::uint64_t, Behaviour*> byEntity;
    bool inSync = false;
    // Entity references that world.spawn could not resolve yet (a slider's knob spawned after the slider): retried after
    // every spawn and every sync, dropped with a warning after kDeferredRefTicks syncs.
    struct WaitingRef {
        DeferredRef ref;
        int ticks = 0;
    };
    std::vector<WaitingRef> waitingRefs;
    void resolve_waiting_refs(bool tick);

    // ---- time
    double timeScale = 1.0;
    bool xrHold = false;  // ScriptSystem::set_xr_hold: the clock stands still whatever timeScale says
    float lastDt = 0.0f;
    std::uint64_t seed = 1;

    // ---- destroyed entity ids (for friendly errors)
    std::unordered_map<std::uint64_t, std::string> destroyedIds;
    std::vector<std::uint64_t> destroyedOrder;

    // ---- entity.bounds(): pixel sizes of texture files (normalized path -> size + file time), so sprites without a `size` are cheap
    struct TexSize {
        int w = 0, h = 0;
        std::int64_t mtime = 0;
    };
    std::unordered_map<std::string, TexSize> texSizes;

    // ---- render.captureTexture / render.textureFromPNG: the pixels of every live run-time texture by id ("runtime:N"), kept
    // here so toPNG() needs no GPU read-back and a run without a renderer still has them. The GPU copy (when there is a renderer)
    // is the renderer's, freed by destroy and by reset_for_test_file.
    std::map<std::string, Image> runtimeTextures;
    int nextPlainTexture = 1;  // ids of textures made without a renderer
    void drop_runtime_textures();

    // ---- tools
    std::map<std::string, ToolEntry> tools;  // by command name
    std::function<void()> toolsChanged;
    bool suppressToolNotify = false;

    // ---- storage
    Json storage = Json::object();
    bool storageLoaded = false;
    StorageMode storageMode = StorageMode::Persistent;
    bool storageCorrupt = false;  // the save data did not parse at the last load (storage.corrupt)
    bool storageDamage = false;   // ... because a file was damaged (kept aside), not only for a store problem
    std::optional<std::string> storageTextHook;  // game.setStorageText: what the next load reads instead of the file
    // What is known of each key's file: whether it is compressed and its size in bytes (-1: not measured yet, storage.size does it).
    struct StorageMeta {
        bool compressed = false;
        std::int64_t bytes = -1;
        bool encrypted = false;
        bool fromDisk =
            false;  // the value was read from a file at the load (and not written since): storage.get(.., {encrypted: true}) judges it
        int keyVersion = 1;  // 2: sealed with the secret store's bytes too; 3: with the platform account (cloud: true)
        bool rollback = false;  // the file carries a save number the store's counter checks
        std::filesystem::path
            file;  // where it was read from (a value read from disk), empty for one written in this run
    };
    std::map<std::string, StorageMeta> storageMeta;
    // What the secret store gave this run (the bytes of the save key), and the highest save number given to each key whose write
    // may still be on its way to the store (setAsync).
    mutable storage_files::StoreCache storeCache;
    std::map<std::string, std::uint64_t> storageCounters;
    std::set<std::string>
        storageAcceptV1;  // keys whose v1 file the game accepted after the move to v2 (resetProtection(key))
    bool storageFallbackLogged = false;
    // A sealed value the secret store did not let open at the load (storage.problems): its file is left where it is.
    struct StorageProblem {
        std::string key, reason, message;
        std::filesystem::path file;
        bool cloud =
            false;  // the platform's cloud holds a copy of this key (the probe answered): storage.restoreFromCloud(key)
        bool blocking = true;  // false: "damaged" (the file was kept aside), the key may be written again
    };
    std::vector<StorageProblem> storageProblems;
    std::string
        storageAccount;  // the account id ("backend:id", "" = nobody) the values of the last load were opened with
    std::map<std::uint64_t, std::string> storageProbes;  // cloud.stat requests of the problems, by platform request id
    // Asks the platform's cloud (cloud.stat) whether it holds a copy of each problem key that has none known yet.
    void storage_probe_cloud();
    // A platform answer that was one of those probes: true (it is consumed, the scripts never see it).
    bool storage_probe_answer(const PlatformAnswer& answer);
    // The player signed in or out: what a missing or other account refused is read again, and the probes repeat.
    void storage_account_changed();
    storage_files::Writer storageWriter;  // storage.setAsync
    int nextStorageJob = 1;
    // Writes one key's file now. A key that cannot be derived or a value that cannot be encoded is not written: the text goes to
    // `*encodeError` when it is given (storage.set throws it), to the log otherwise.
    // `seal`: how to seal it (null: plain). A failure of the secret store part has its typed reason in `*reason`.
    void storage_write(const std::string& key, bool compress, storage_files::SealPlan* seal = nullptr,
                       std::string* encodeError = nullptr, storage_files::Reason* reason = nullptr);
    // Chooses how `key` is sealed (the secret store is asked here, on the calling thread). False: `error` says why and `reason`
    // is not None when the store is the cause.
    // `account`: seal it with the platform account's key (keyVersion 3, storage.set's cloud: true).
    bool storage_plan_seal(const std::string& key, bool rollback, storage_files::SealPlan& plan,
                           storage_files::Reason& reason, std::string& error, bool account = false);
    // Removes the store counters of these keys (a removed rollback key must not leave one that refuses the next file).
    void storage_forget_counters(const std::set<std::string>& keys);
    // True when `key` has a v2 save the store's key is needed for (it is in storageProblems, was read or written as v2, or its
    // file on disk is v2): a write may not make it over with the v1 key.
    bool storage_v2_locked(const std::string& key) const;
    // Seals every v1 file this run read again with the store's key, one atomic write each, and when none is left raises the
    // store's migration marker: from then on a v1 file is refused. Nothing happens while the store does not answer.
    void migrate_storage();
    void load_storage_file(
        const std::filesystem::path& file);  // one key file: loaded, kept aside, or listed in storageProblems
    storage_files::KeyMaterial storage_material() const;  // the project's encryption secret and game id (the host's)
    void storage_remove_file(const std::string& key);
    Json storage_report();                                      // storage.list: the keys in memory and on disk
    Json storage_clear_keys(const std::string& key, bool all);  // storage.clear
    void storage_drain();                                       // waits for the setAsync writes still running

    // ---- game.accessibility: game.setAccessibility() in tests (windowless runs otherwise give the defaults)
    AccessibilitySettings testAccessibility;

    // ---- tests: a quit request sets a flag instead of stopping the run; game.setSystemLanguages() fakes the device languages
    bool testQuitRequested = false;
    bool quitCancelled = false;  // a game.on("quit") handler called event.cancel() during close_requested()
    bool quitByGame = false;     // game.quit() was called: the app's end (app_ending) does not raise "quit"
    bool appEnded = false;       // app_ending() ran
    std::vector<std::string> testSystemLanguages;
    void request_quit();  // the host's quit, except in a test run, where it only sets testQuitRequested
    // Analytics and remote config (the prelude's serviceTick / serviceSuspend / serviceQuit / servicePending): a quit first
    // flushes the analytics queue and waits, at most kQuitFlushSeconds of engine time, for the request that carries it.
    bool quitDeferred = false;
    double quitWaited = 0.0;
    int service_call(const char* method,
                     std::initializer_list<JSValue> args);  // the prelude's number answer, 0 on failure
    bool begin_quit_flush();           // flushes; true when a request is still in flight (the quit waits)
    void update_quit_wait(double dt);  // each frame while quitDeferred
    void do_request_quit();            // the host's quit itself, without the flush

    // ---- game.device: game.setDevice() in tests overrides some of the host's values
    Json testDevice = Json::object();

    // ---- the calendar date and the app's life (script_system.cpp: ScriptSystem::today / app_event)
    CalendarDate startDate;  // what the host set: EngineConfig::date
    CalendarDate date;       // game.today(): startDate, or what game.setDate set in a test
    ScriptClock clock;       // game.today({ source }): the guarded and validator sources (script_clock.h)
    bool appFocused = true;
    bool appSuspended = false;
    // ---- tampering reports (ScriptSystem::report_tamper), shown by game.integrity().tamper
    int tamperSecure = 0;          // secure values whose check failed (once per value)
    bool speedSuspected = false;   // the speed check says a clock runs fast
    double speedRatio = 1.0;       // steady / platform clock over the last window
    Json speedAt = nullptr;        // {frame, time} when the speed check last became "suspected" (null: never)
    bool pausedBySuspend = false;  // the suspend froze the game (time.scale 0) and will unfreeze it on resume
    double scaleBeforeSuspend = 1.0;

    // ---- test runner state
    bool inTestRun = false;

    // ---- command capabilities (script_capabilities.cpp): whose set `fa.call` runs a command with.
    // Game: a behaviour or any other game code (the default: the safe one); Test: a test file's code (inside run_tests);
    // Caller: a project tool or an eval, which run with the set of whoever called them (the thread's), never widened or narrowed here.
    // call() puts every JS entry it makes back to Game unless told otherwise, so game code a tool triggers (game.step inside a tool)
    // is still game code, and a tool run by a game script (fa.call("project.x")) keeps the game's set because scopes only narrow.
    enum class CapMode { Game, Caller, Test };
    CapMode capMode = CapMode::Game;
    ScriptSystem::GameRole gameRole = ScriptSystem::GameRole::Player;
    CapabilitySet gameCaps = capability_sets::game_player();
    CapabilitySet testCaps = capability_sets::test_script();  // test_script() + what the running test asked for
    std::shared_ptr<const CapabilityHintProvider> gameHint, testHint;
    void set_game_role(ScriptSystem::GameRole role);
    // Runs a command the way the current CapMode says (inside a CommandCapabilityScope of the game's or the test's set, or as is).
    CommandResult run_command(const std::string& name, const Json& args);
    // Switches capMode for a stretch of code and puts it back.
    struct CapModeScope {
        Impl& impl;
        CapMode previous;
        CapModeScope(Impl& i, CapMode mode) : impl(i), previous(i.capMode) { i.capMode = mode; }
        ~CapModeScope() { impl.capMode = previous; }
        CapModeScope(const CapModeScope&) = delete;
        CapModeScope& operator=(const CapModeScope&) = delete;
    };

    // ================= lifecycle
    bool init(ScriptHost& h, std::string* error);
    void shutdown();

    // ================= errors
    ScriptError error_from_exception(JSValueConst exc, const std::string& entityId, const std::string& where);
    // The stack of the exception the watchdog raised (where the script was when it was stopped), or "".
    std::string cut_stack(JSValueConst exc);
    // The heap holds 90% of runtime.scriptMemoryMB or more (an uncaught null then means QuickJS ran out of memory).
    void pause_for_suspend();  // the app is in the background: time.scale 0 unless the project says not to
    void end_suspend_pause();  // back: undoes the pause the suspend made, if nothing else changed time.scale
    bool heap_near_cap() const;
    void record_error(ScriptError e, const std::string& where);
    void report_pending_exception(const std::string& entityId, const std::string& where);

    // ================= calling JS
    // Keeps `running.of` for the length of a C++ entry into JS and puts it back afterwards, also when the watchdog cuts
    // the script (which skips its own `finally`).
    class RunningScope {
    public:
        explicit RunningScope(const Impl& impl);
        ~RunningScope();
        RunningScope(const RunningScope&) = delete;
        RunningScope& operator=(const RunningScope&) = delete;
        void set(JSValueConst behaviour);

    private:
        JSContext* ctx_ = nullptr;
        JSValue holder_ = JS_UNDEFINED;
        JSValue previous_ = JS_UNDEFINED;
    };
    // Calls fn under a timeout guard. On exception records a ScriptError (unless quiet) and returns JS_UNDEFINED and
    // sets *failed. Result must be freed by the caller.
    JSValue call(const std::string& label, const std::string& entityId, JSValueConst fn, JSValueConst thisVal,
                 std::initializer_list<JSValue> args, bool* failed = nullptr, double limitSeconds = -1,
                 bool quiet = false, CapMode mode = CapMode::Game);
    JSValue call_method(const std::string& label, const std::string& entityId, JSValueConst obj, const char* method,
                        std::initializer_list<JSValue> args, bool* failed = nullptr,
                        const Behaviour* profile = nullptr);
    // push_guard returns the depth of the guard stack before the push; pop_guard(depth) drops every frame above it. A
    // script the watchdog stops skips the N.guardEnd() of each JS guard it was inside (the interrupt cannot be caught),
    // so every C++ entry into JS pops back to its own depth: popping one frame would leave the caller's expired frame on
    // the stack, and every later script would be stopped at its first instruction.
    size_t push_guard(const std::string& label, double seconds);
    void pop_guard(size_t depth);
    bool check_interrupt();
    // The debugger is being terminated (the user pressed Stop): an interrupted script was stopped, not slow.
    bool debug_session_ended() const;
    void run_jobs();
    bool deliver_storage_done();  // the finished storage.setAsync writes reach the scripts; true when there were some

    // ================= modules
    std::string normalize_module(const std::string& base, const std::string& spec, std::string* err);
    JSModuleDef* load_module(const char* name);
    JSModuleDef* load_glob_module(const std::string& name, const std::string& file);  // import "dir/*.json"
    JSModuleDef* make_builtin_module(const std::string& name);
    std::string module_file(const std::string& normalized) const;  // strips ?v=
    std::string module_name_for(const std::string& path) const;    // adds ?v= when reloaded
    // Imports a project module (project-relative path). Returns namespace (valid until module cache is cleared).
    void explain_missing_api(ScriptError& e);  // adds which module/export or method the player lacks
    // Returned value is DUPLICATED, caller frees. The top level of the module runs with `topLevel`'s set: Game for every module (a
    // module first imported while a test or a tool runs is still game code), Test only for the test file run_tests imports.
    Result<JSValue> import_module(const std::string& path, ScriptError* detail = nullptr,
                                  CapMode topLevel = CapMode::Game);
    std::vector<std::string> bump_module_versions(const std::string& path);  // returns affected paths

    // ================= conversion
    Json to_json(JSValueConst v);
    JSValue from_json(const Json& j);
    std::string strip_versions(std::string s) const;

    // ================= behaviours (script_behaviours.cpp)
    void sync();
    // Constructs the behaviour (props applied) but does NOT run onStart; sync()/start_behaviour() do that.
    void create_behaviour(Entity e, const std::string& path, const Json& props);
    void start_behaviour(Behaviour& b);
    std::map<std::uint64_t, Json> restoreAfterStart;  // entity bits: ScriptSystem::restore_after_start
    void restore_fields(Behaviour& b, const Json& fields);
    bool is_active(const Behaviour& b);
    bool runs_here(const Behaviour& b) const;  // `static runsOn` against this machine's part in a session
    bool update_activation(Behaviour& b);
    // Constructs behaviours for Script components of these entities that have none yet (spawn, scene load).
    void construct_for(const std::vector<Entity>& entities);
    void construct_all();
    std::vector<std::string> check_props(const std::string& modulePath, const Json& props);
    std::vector<std::string> check_hooks(const std::string& modulePath);
    void destroy_behaviour(Behaviour& b, bool callOnDestroy);
    void compact();
    void drop_all_behaviours();
    void on_entity_destroyed(Entity e);
    // pausedOnly: time.scale is 0, so only behaviours whose `runWhilePaused` is true are called.
    void run_callbacks(const char* method, float dt, bool pausedOnly);
    void dispatch(const char* method, Entity self, std::initializer_list<JSValue> args);
    Behaviour* find_behaviour(Entity e);
    JSValue entity_object(Entity e);  // JS Entity wrapper (owned)

    // ================= tools & tests (script_tools.cpp)
    // `askAgain` false: the caller (refresh_modules) has just asked the host and the answer in trustCache is the one to load under.
    void reload_tools(bool askAgain = true);
    void unregister_tools();
    // The text of a tool file that reload_tools scanned: the module loader evaluates exactly this text, not a second read of the file.
    std::map<std::string, std::string> pinnedSources;
    // Registers the stub command of a tool left out because the project is not trusted, and lists it (skippedTools).
    void add_skipped_tool(SkippedTool t, const std::string& commandName);
    TestReport run_tests(const std::vector<std::string>& files, std::string_view nameFilter);
    void reset_for_test_file();
    void set_scales_quietly(float uiScale, float textScale);
    void reset_modules();  // every project module gets a fresh instance on its next import
    void after_test_load();
    Result<Json> eval(std::string_view code);
    Result<void> check_syntax(std::string_view path, std::string* brokenImport);
    void reload_module(std::string_view path);

    // ================= api (script_api.cpp)
    Json api_manifest() const;
    std::string typescript_declarations(const ScriptSystem::SinceFn& since) const;
    std::vector<std::string> script_api_keys() const;
    // Where each deprecated export or member (the "script" keys of fa::Deprecations) lives in the module objects, as
    // [{key, test, path}] for the prelude's applyDeprecations; what has no object at run time (an interface, an alias) is left out.
    Json deprecation_targets() const;

    // ================= natives (script_natives.cpp)
    void install_natives(JSValue N);
    void load_storage();
    void prepare_secret_store();  // the web: prepare the save key and the counters, then open what waited for them
    std::shared_ptr<bool> storeAlive =
        std::make_shared<bool>(true);  // the web's prepare answers after this may be gone
    void save_storage();
    void remember_destroyed(Entity e, const std::string& id);
    std::string destroyed_id(Entity e) const;
};

// Replaces the QuickJS built-ins that have bugs (quickjs_fixes.cpp); called on a new context before any script runs.
void install_quickjs_fixes(JSContext* ctx);

// Embedded prelude sources.
std::string_view embedded_script(std::string_view name);
// "\n  <source line>\n  <spaces>^" for a project file position, or "" when the file or line cannot be read.
std::string source_caret(const std::string& file, int line, int column);

}  // namespace fa
