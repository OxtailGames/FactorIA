// Engine::capture and Engine::restore (fa/runtime/snapshot.h): the three parts of a snapshot (World, physics, scripts) and
// what the runtime itself keeps between fixed steps.
//
// WHAT HAPPENS TO EVERYTHING THE LOOP CALLS (engine.cpp, run_frame). Captured: input, the UI's interaction state, the
// looping sounds and music, spline followers, crowds, the wheels handed to the physics, footprints, the built columns of
// LevelGeometry and SplineMesh, the lines of dialogue seen, the scene's props, the accumulator and the step counter.
// Also captured: which cells the tile rules were dressed for. Rebuilt from the World by the next step (caches): spline
// curves, vehicle families, water and model bounds, geometry caches, character textures. Everything else is left as it
// is. engine/runtime/tests/test_snapshot_members.cpp names every member and fails when one appears.
#include <format>

#include "fa/core/log.h"
#include "fa/physics/snapshot.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/internal/rewind.h"
#include "fa/runtime/snapshot.h"
#include "fa/scene/components_world.h"
#include "fa/scene/world_snapshot.h"
#include "fa/script/snapshot.h"

namespace fa {

struct EngineSnapshot::Data {
    bool valid = false;
    std::uint64_t engine = 0;  // LoadTrace::Owner of the engine that captured it
    std::uint64_t sceneSerial = 0, step = 0;
    double time = 0.0, accumulator = 0.0, interpAlpha = 0.0;

    WorldSnapshot world;
    PhysicsImage physics;
    ScriptImage scripts;

    Input input;
    UiSystem ui;
    AudioImage audio;
    // Working list of the voices the engine's own loops hold now (capture leaves them out, restore keeps them).
    mutable std::vector<VoiceId> engineVoices;
    Json sceneProps;
    std::map<std::string, std::set<std::string>> dialogueSeen;
    CrowdSystem::Saved crowds;
    std::size_t wheelsHanded = 0;
    std::unordered_map<std::uint64_t, SplineRuntime::FollowerSeen> followers;
    std::uint64_t splineStep = 0;
    int splineWarnings = 0;
    std::vector<FootprintCache::State> footprints;
    std::uint64_t footprintSeq = 0;
    std::vector<LevelGeometryCache::State> levels;
    std::vector<LevelGeometryCache::Grave> levelGraves;
    std::uint64_t levelCalls = 0;
    std::vector<SplineMeshCache::State> splineMeshes;
    std::vector<SplineJunctionState> junctions;
    std::vector<SplineMeshCache::Grave> splineGraves;
    std::uint64_t splineMeshCalls = 0;
    // Which cells each Tilemap with rules was last dressed for: without it a restore would dress the whole map again,
    // over the cells a script set by hand.
    std::unordered_map<std::uint64_t, TileRulesRuntime::State> tileRules;
    std::uint64_t tileRulesPass = 0;

    // The voices of the loops the engine runs by itself: the weather's beds and the engine, skid and wind of the
    // vehicles. Their owners start and stop them from the World, so a snapshot does not hold them.
    static void engine_voices(const Engine::Impl& I, std::vector<VoiceId>& out);
    void take(Engine::Impl& I);
    void put(Engine::Impl& I, const RestoreOptions& options) const;
    std::size_t bytes() const;
};

EngineSnapshot::EngineSnapshot() = default;
EngineSnapshot::~EngineSnapshot() = default;
EngineSnapshot::EngineSnapshot(EngineSnapshot&&) noexcept = default;
EngineSnapshot& EngineSnapshot::operator=(EngineSnapshot&&) noexcept = default;

const ScriptImage& snapshot_scripts(const EngineSnapshot& snapshot) {
    static const ScriptImage none;
    return snapshot.data_ ? snapshot.data_->scripts : none;
}

bool EngineSnapshot::empty() const { return !data_ || !data_->valid; }
std::size_t EngineSnapshot::bytes() const { return empty() ? 0 : data_->bytes(); }
std::uint64_t EngineSnapshot::step() const { return empty() ? 0 : data_->step; }
double EngineSnapshot::time() const { return empty() ? 0.0 : data_->time; }

void EngineSnapshot::Data::engine_voices(const Engine::Impl& I, std::vector<VoiceId>& out) {
    out.clear();
    for (const auto& slot : I.weatherAudio.slots_)
        if (slot.voice) out.push_back(slot.voice);
    for (const auto& [key, car] : I.vehiclePresentation.cars_)
        for (const auto& loop : car.loops)
            if (loop.voice) out.push_back(loop.voice);
}

std::size_t EngineSnapshot::Data::bytes() const {
    std::size_t n = sizeof(Data) + sizeof(Input) + world.bytes() + physics.bytes() + scripts.bytes() + audio.bytes();
    for (const auto& f : footprints) n += sizeof(f) + f.marks.size() * sizeof(FootprintCache::Mark);
    for (const auto& c : crowds.crowds) n += sizeof(c) + c.dist.size() * sizeof(float);
    for (const auto& s : splineMeshes)
        n += sizeof(s) + s.piece.positions.size() * sizeof(Vec3) + s.piece.indices.size() * sizeof(std::uint32_t);
    for (const auto& l : levels) n += sizeof(l) + l.built.size() * sizeof(LevelGeometryCache::Cell);
    return n;
}

void EngineSnapshot::Data::take(Engine::Impl& I) {
    engine = I.traceOwner;
    sceneSerial = I.sceneSerial;
    step = I.fixedStep;
    time = I.world.time();
    accumulator = I.accumulator;
    interpAlpha = I.interpAlpha;
    fa::capture(I.world, world);
    PhysicsSnapshotAccess::capture(I.physics, physics);
    input = I.input;
    ui.copy_state_from(I.ui);
    engine_voices(I, engineVoices);
    I.audio.capture(audio, engineVoices);
    if (sceneProps != I.sceneProps) sceneProps = I.sceneProps;  // a Json copy allocates even when nothing changed
    dialogueSeen = I.dialogueSeen;
    I.crowds.save(crowds);
    wheelsHanded = I.vehicles.handed_;
    followers = I.splines.followers_;
    splineStep = I.splines.step_;
    splineWarnings = I.splines.warnings_;
    footprints = I.footprints.states_;
    footprintSeq = I.footprints.nextSeq_;
    levels = I.levelGeometry.states_;
    levelGraves = I.levelGeometry.graves_;
    levelCalls = I.levelGeometry.calls_;
    splineMeshes = I.splineMeshes.states_;
    junctions = I.splineMeshes.junctions_;
    splineGraves = I.splineMeshes.graves_;
    splineMeshCalls = I.splineMeshes.calls_;
    tileRules = I.tileRules.states_;
    tileRulesPass = I.tileRules.pass_;
}

void EngineSnapshot::Data::put(Engine::Impl& I, const RestoreOptions& options) const {
    I.accumulator = accumulator;
    I.interpAlpha = interpAlpha;
    I.fixedStep = step;
    if (I.sceneProps != sceneProps) I.sceneProps = sceneProps;
    I.dialogueSeen = dialogueSeen;

    if (options.devices) {
        I.input = input;
        I.ui.copy_state_from(ui);
    } else {
        // What was pressed and not yet read belongs to the time being left.
        I.input.discard_pending_edges();
    }
    I.input.stop_all_rumble();

    I.crowds.load(crowds);
    I.vehicles.handed_ = wheelsHanded;
    I.splines.followers_ = followers;
    I.splines.step_ = splineStep;
    I.splines.warnings_ = splineWarnings;
    I.footprints.states_ = footprints;
    I.footprints.nextSeq_ = footprintSeq;
    I.levelGeometry.states_ = levels;
    I.levelGeometry.graves_ = levelGraves;
    I.levelGeometry.calls_ = levelCalls;
    I.splineMeshes.states_ = splineMeshes;
    I.splineMeshes.junctions_ = junctions;
    I.splineMeshes.graves_ = splineGraves;
    I.splineMeshes.calls_ = splineMeshCalls;
    I.tileRules.states_ = tileRules;
    I.tileRules.pass_ = tileRulesPass;

    // The mouths that follow live audio start listening again; what they were told before is of another moment.
    for (auto& [key, live] : I.liveLipSync)
        if (live.voice) I.audio.set_voice_tap(live.voice, false);
    I.liveLipSync.clear();

    // The voices of the weather and the vehicles are theirs and go on; their timers were of a later time.
    engine_voices(I, engineVoices);
    for (auto& [key, car] : I.vehiclePresentation.cars_) {
        car.rumbledAt = -1.0;
        for (auto& loop : car.loops) {
            loop.retryAt = 0.0;
            loop.silentSince = -1.0;
        }
    }
    I.vehiclePresentation.compression_.clear();
    I.audio.restore(audio, engineVoices);

    if (I.renderer) {
        I.renderer->debug().clear();
        I.renderStale = true;
        // The cameras camera.screenToWorld and the UI's world projection read before the next frame (nothing is drawn).
        I.renderer->update(I.world);
    } else {
        I.cpuCameras.refresh(I.world, I.camera_target());  // what camera.screenToWorld reads before the next frame
    }
}

namespace {

// Why nothing can be captured or restored at this moment.
Result<void> quiet_moment(Engine::Impl& I, const char* what) {
    const auto refuse = [what](std::string_view why, std::string hint) {
        return Error{std::format("cannot {} the game: {}", what, why), std::move(hint)};
    };
    if (!I.initialized) return refuse("the engine is not initialized", "call init() first");
    if (I.inFrame)
        return refuse("a frame or a fixed step is running",
                      "call it between frames; a script or a command asks with game.restore / play.restore, which wait "
                      "for the end of the frame");
    if (I.hasPendingScene)
        return refuse("a scene change is waiting for the end of this frame",
                      "call it once the new scene runs (after the next frame)");
    bool streamed = false;
    I.world.each<StreamedWorld>([&](Entity, StreamedWorld& w) { streamed = streamed || w.enabled; });
    if (streamed)
        return refuse("the scene has a StreamedWorld, and which of its cells are loaded cannot be taken back",
                      "use it in a scene that is not streamed, or set StreamedWorld.enabled false");
    return {};
}

}  // namespace

Result<void> Engine::capture(EngineSnapshot& into) {
    Impl& I = *impl_;
    if (into.data_) into.data_->valid = false;
    if (Result<void> ok = quiet_moment(I, "capture"); !ok) return ok;
    if (!into.data_) into.data_ = std::make_unique<EngineSnapshot::Data>();
    EngineSnapshot::Data& d = *into.data_;
    const jobs::OwnerScope jobScope(&I.jobOwner);
    // The scripts go first: theirs is the part that can refuse.
    if (Result<void> ok = ScriptSnapshotAccess::capture(I.scripts, d.scripts); !ok) return ok;
    d.take(I);
    d.valid = true;
    return {};
}

Result<void> Engine::restore(const EngineSnapshot& from, const RestoreOptions& options) {
    Impl& I = *impl_;
    if (Result<void> ok = quiet_moment(I, "restore"); !ok) return ok;
    if (from.empty()) return Error{"cannot restore the game: the snapshot holds nothing", "capture into it first"};
    const EngineSnapshot::Data& d = *from.data_;
    if (d.engine != I.traceOwner)
        return Error{"cannot restore the game: the snapshot was taken by another engine",
                     "a snapshot lives as long as the engine that captured it"};
    if (d.sceneSerial != I.sceneSerial)
        return Error{"cannot restore the game: the scene changed since the capture",
                     "a snapshot belongs to the scene that was running: capture again in this one"};
    // Every refusal before the first part is touched: a restore happens whole or changes nothing.
    const jobs::OwnerScope jobScope(&I.jobOwner);
    if (Result<void> ok = PhysicsSnapshotAccess::can_restore(I.physics, I.world, d.physics); !ok) return ok;
    if (Result<void> ok = ScriptSnapshotAccess::can_restore(I.scripts, d.scripts); !ok) return ok;

    if (I.recorder.recording() && !options.keepRecording) {
        I.recorder.stop();
        I.scoreRecording = false;
        FA_WARN("rewind", "input recording stopped: the game went back to an earlier step");
    }
    // Entities and components, then physics, then scripts, then the runtime's own. None of them can refuse any more.
    if (Result<void> ok = fa::restore(d.world, I.world); !ok) return ok;
    if (Result<void> ok = PhysicsSnapshotAccess::restore(I.physics, I.world, d.physics); !ok) return ok;
    if (Result<void> ok = ScriptSnapshotAccess::restore(I.scripts, d.scripts); !ok) return ok;
    d.put(I, options);
    if (I.rewind) I.rewind->broken();  // (ignored when the ring is who restores)
    return {};
}

}  // namespace fa
