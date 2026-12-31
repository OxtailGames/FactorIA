// What a snapshot of a running game (fa/runtime/snapshot.h) does with everything the loop keeps. Every data member of the
// engine and of the systems run_frame calls is listed here under what happens to it, and a new one fails the test until
// somebody says. The World, the physics and the scripts have their own guard tests in their modules.
#include <doctest.h>

#include <initializer_list>
#include <set>
#include <sstream>
#include <string>
#include <vector>

#if !defined(__ANDROID__) && !defined(__EMSCRIPTEN__)  // (the sources are not on the device)

#include "../../core/tests/source_members.h"

namespace {

using fa::test_sources::body_of;
using fa::test_sources::closing;
using fa::test_sources::code_of;

const char* const kHowTo =
    "Say what Engine::restore does with it: captured (copy it in EngineSnapshot::Data::take and put, src/snapshot.cpp, "
    "or in the module's own capture), rebuilt (a cache the next step fills again from the World or from files: be sure "
    "of "
    "it) or left (why it is not part of the game's state). Then list it here.";

struct Group {
    const char* what;  // what happens to these
    const char* names;
};

void check_listed(const std::string& klass, const std::string& body, std::initializer_list<Group> groups) {
    std::string all;
    std::set<std::string> seen;
    for (const Group& g : groups) {
        std::istringstream list(g.names);
        for (std::string name; list >> name;) {
            INFO(klass << "::" << name << " is listed twice (" << g.what << ")");
            CHECK(seen.insert(name).second);
        }
        all += std::string(g.names) + " ";
    }
    fa::test_sources::check_members(klass, body, all, kHowTo);
}

// The body of the function whose definition starts with `signature`.
std::string function_of(const std::string& code, const std::string& signature) {
    const std::size_t at = code.find(signature);
    REQUIRE_MESSAGE(at != std::string::npos, "no " << signature);
    const std::size_t open = code.find('{', code.find(')', at));
    return code.substr(open, closing(code, open) - open);
}

// Whether `text` holds `part` as whole words (no letter, digit or '_' before or after it).
bool has(const std::string& text, const std::string& part) {
    for (std::size_t at = text.find(part); at != std::string::npos; at = text.find(part, at + 1)) {
        const std::size_t end = at + part.size();
        const bool starts =
            at == 0 || !fa::test_sources::word_char(part.front()) || !fa::test_sources::word_char(text[at - 1]);
        const bool ends =
            end >= text.size() || !fa::test_sources::word_char(part.back()) || !fa::test_sources::word_char(text[end]);
        if (starts && ends) return true;
    }
    return false;
}

// Every name is used in `body` as a member of the running system (`owner` + name: "I." for the engine's own, "->" or
// "." for what hangs from one of its systems). The bare word is not enough: the snapshot's field has the same name, so
// a capture or a restore that forgot the running side would still name it.
void check_named(const std::string& body, const char* where, const std::string& owner, const char* names) {
    std::istringstream list(names);
    for (std::string name; list >> name;) {
        INFO(name << " is listed as captured and " << where << " does not use " << owner << name);
        CHECK(has(body, owner + name));
    }
}

std::string runtime_header(const char* name) {
    return code_of(std::string("engine/runtime/include/fa/runtime/") + name);
}

}  // namespace

TEST_CASE("snapshot members: everything the engine keeps between steps is accounted for") {
    const std::string source = code_of("engine/runtime/src/snapshot.cpp");
    const std::string impl = body_of(runtime_header("internal/engine_impl.h"), "Engine::Impl");

    // Named in EngineSnapshot's take (or Engine::capture) and in its put (or Engine::restore).
    const char* captured =
        "world physics scripts input ui audio sceneProps dialogueSeen crowds vehicles splines footprints levelGeometry "
        "splineMeshes tileRules accumulator interpAlpha fixedStep";
    const std::string taken =
        function_of(source, "void EngineSnapshot::Data::take(") + function_of(source, "Result<void> Engine::capture(");
    const std::string put =
        function_of(source, "void EngineSnapshot::Data::put(") + function_of(source, "Result<void> Engine::restore(");
    check_named(taken, "the capture", "I.", captured);
    check_named(put, "the restore", "I.", captured);

    check_listed(
        "Engine::Impl", impl,
        {{"captured", captured},
         {"rebuilt: read from files or computed from the World when next asked",
          "visemeTracks moodDocs geoCaches lastMoodsPath lastMoodsEntry characterTextures characterAppearance buoyancy "
          "cpuCameras cpuText liveLipSync liveLipSyncStep liveLipSyncSamples renderer renderStale"},
         {"left: says what each hidden mesh of the room was made from, and the meshes are no snapshot's either",
          "roomMeshes"},
         {"left, their voices go on (see the systems below)", "weatherAudio vehiclePresentation"},
         {"left: this run's and the host's",
          "self cfg startup firstGameFrameMarked loadTrace traceOwner logSeqAtInit project initialized jobsStarted "
          "jobThreadsSource gpuChoice gpuBackendAuto gpuStoreInMemory gpuStoredBackend gpuFallbackReason windowClaimed "
          "jobOwner windowed gpu appWindow clipboard playWorld startupProblems startupQuit pluginsHeldBackForTrust "
          "pluginSteamDeck runtimeCommandNames commands shutdownHooks richStyle matchRunning matchViewDepth matchText "
          "localScreen warnedOutsideStep savedRevision savedEntities"},
         {"left: hooks filled at start, with no state of the game",
          "timelineHost dialogueHost dataFilesChanged dataProbe lipSyncHooks faceHooks removalObservers vfxHost "
          "designToWindow sceneChangeAllow sceneChangeDone"},
         {"left: watching the files on disk, whose time does not go back",
          "dataGeneration endedFrames watched watchSeeded watchTimer projectMtime watcher filesRevision"},
         {"left: outside the game (a purchase or a sent message happened) or the player's choice",
          "platform websocketClient validatorTime i18n"},
         {"left: the machines at the other end do not go back, so play.restore is refused while a session runs",
          "netHub netSession netLobby netRoster testPlay"},
         {"left: of the scene that was loaded, and a restore stays in its scene", "sceneFromJson"},
         {"left: the host's switch to keep the last picture through a paused frame, and what that frame made of it",
          "keepPicture skipDraw"},
         {"left: the headset, a device; what the game knows of it is in Input",
          "xrPlay xrStartPending xrOffPending xrReturnButton"},
         {"left: the session's say on who may take a thing (Engine::set_xr_ownership), not state", "xrOwnership"},
         {"left: how this run draws for the headset: its images, a screenshot's switch and a warning already said",
          "xrGraphics xrPrepared xrImagesApi flatPicture warnedFlatHead captureView"},
         {"left: what the run was started as (a replay) and how it ends, not state", "xrReplay xrRequiredFailure"},
         {"left: the ring and the named snapshots themselves, and the switches that are on only while a step is played "
          "again or while a step of a match runs",
          "rewind resimulating"},
         {"left: the player's picture settings and what measures them",
          "heldScale playerScale dynRes injectedFrameMs injectedGpuMs drawCount tickDrawCount dynSource "
          "gpuFrameScratch xrGpuTimed xrTargetMs "
          "dynSettle dynFreezeS gpuMissFrames appliedProjectDynRes appliedProjectScreen appliedProjectLowRes latency "
          "appliedProjectLatency latencyProfileCache frameGenProfileCache frameGeneration appliedProjectFrameGen "
          "rayTracing appliedProjectRayTracing pathTracer appliedProjectPathTracer injectedRefreshHz "
          "refreshGaveUpPolls "
          "refreshHz refreshSource refreshEstimator refreshPollS refreshPolled refreshPaced refreshDisplayW "
          "refreshDisplayH appliedProjectTooltip appliedProjectMirrorRtl appliedProjectUpscaler graphicsPreset "
          "graphicsLimits upscalerBeforePreset appliedProjectPreset applyingPreset appliedProjectUiScale"},
         {"left: the loop's own counting and control (world.time() and world.frame() are the game's, in the World)",
          "lastRenderDt renderedFrame frame paused wasUserPaused quit appEnded inFrame fixedDt"},
         {"left: the scene that runs (a restore refuses another one, and any moment with a change pending)",
          "currentScene sceneSerial implicitStartScene sceneIssues sceneErrorCount pendingScene hasPendingScene "
          "pendingTraceTag pendingLoadId pendingLoadOrigin nextProps pendingKeepProps"},
         {"left: loads (the scripts' part refuses one in flight; a streamed scene is refused)",
          "loader streamer replayLoadUnits replaying"},
         {"left: tool jobs (the scripts' part refuses a capture while one of theirs runs and drops the later ones)",
          "wfcJobs nextWfcJob assembleJobs nextAssembleJob"},
         {"left: a restore ends an input recording, which could not replay a game that went back",
          "recorder scoreRecording scoreRecordingOverflow scoreCapture"}});
}

TEST_CASE("snapshot members: every system of the loop is accounted for") {
    const std::string source = code_of("engine/runtime/src/snapshot.cpp");
    const std::string taken = function_of(source, "void EngineSnapshot::Data::take(");
    const std::string put = function_of(source, "void EngineSnapshot::Data::put(");
    auto copied = [&](const char* names) {
        check_named(taken, "EngineSnapshot::Data::take", ".", names);
        check_named(put, "EngineSnapshot::Data::put", ".", names);
    };

    // ---- vehicles: the wheeled, tracked, hovering, flying and floating families keep their state in the components
    // (World) and in the solver (physics); what they keep themselves is read from the components again.
    copied("handed_");
    check_listed("VehicleSystem", body_of(runtime_header("vehicle.h"), "VehicleSystem"),
                 {{"captured", "handed_"},
                  {"rebuilt", "families_ wheels_ surfaceSource_ surfaces_ surfacesBuilt_"},
                  {"left: a recording a tool asked for goes on", "telemetry_"},
                  {"not a member", "operator"}});

    const std::string feel = body_of(runtime_header("vehicle_feel.h"), "VehiclePresentation");
    check_listed(
        "VehiclePresentation", feel,
        {{"left: the voices go on (their timers are reset); marks and dust are pictures of the time left", "cars_"},
         {"cleared", "compression_"}});
    check_listed("VehiclePresentation::Car", body_of(feel, "Car"), {{"left", "loops seen low high rumbledAt"}});
    check_listed("VehiclePresentation::Loop", body_of(feel, "Loop"), {{"left", "clip voice retryAt silentSince"}});
    check_listed("WeatherAudio", body_of(runtime_header("weather_audio.h"), "WeatherAudio"),
                 {{"left: the beds follow the Weather component and their voices go on", "slots_"}});

    // ---- crowds: the agents live in the components; the system keeps what an agent's grid is built from
    const std::string crowdSource = code_of("engine/runtime/src/crowd.cpp");
    const std::string crowd = body_of(crowdSource, "CrowdSystem::Impl");
    check_listed("CrowdSystem::Impl", crowd,
                 {{"captured (Saved)", "states"},
                  {"rebuilt", "blockers blockerSig collected cands byOrder owners drawn"},
                  {"left: counters and a warning said once", "gridBuilds lastAgents lastCandidates warnedMesh"}});
    const char* saved = "order lastCount spawnCounter hurry dist";
    check_named(function_of(crowdSource, "void CrowdSystem::save("), "CrowdSystem::save", "->", saved);
    check_named(function_of(crowdSource, "void CrowdSystem::load("), "CrowdSystem::load", "->", saved);
    check_listed(
        "CrowdSystem::Impl::State", body_of(crowd, "State"),
        {{"captured (Saved)", saved},
         {"rebuilt from the Crowd and the static colliders", "gridSig goalSig grid solid cols rows blockedCells cs "
                                                             "minX maxX minZ maxZ floorY spawnLo spawnHi fields goals "
                                                             "clipsKnown clipModel clipNames clipDuration"},
         {"rebuilt: working arrays", "live goalScratch pos vel pref out before rad solver"},
         {"left: what the last update saw, and warnings said once",
          "stuckCount visible meanSpeed warnedCap warnedGrid warnedField warnedClips warnedRaster warnedSpawnArea "
          "warnedBounds warnedGoals warnedGoal"}});

    copied("followers_ step_ warnings_");
    check_listed(
        "SplineRuntime", body_of(runtime_header("spline_follower.h"), "SplineRuntime"),
        {{"captured", "followers_ step_ warnings_"}, {"rebuilt", "curves_ bytes_"}, {"left: a counter", "builds_"}});

    copied("states_ nextSeq_");
    check_listed("FootprintCache", body_of(runtime_header("footprints.h"), "FootprintCache"),
                 {{"captured", "states_ nextSeq_"},
                  {"rebuilt: the built-in pictures", "textures_ textureTried_ host_"},
                  {"not a member", "operator"}});

    copied("graves_ calls_");
    check_listed("LevelGeometryCache", body_of(runtime_header("level_geometry_system.h"), "LevelGeometryCache"),
                 {{"captured", "states_ graves_ calls_"}, {"left: budgets", "cellBudget firstBuildBudget"}});

    copied("junctions_");
    check_listed("SplineMeshCache", body_of(runtime_header("spline_mesh_system.h"), "SplineMeshCache"),
                 {{"captured", "states_ junctions_ graves_ calls_"}});

    check_listed("BuoyancySystem", body_of(runtime_header("buoyancy.h"), "BuoyancySystem"),
                 {{"rebuilt: the water found and the bounds of models read from files", "cache_ bounds_ world_"},
                  {"left: when a file that failed is tried again, and a counter", "tick_ floating_"},
                  {"not a member", "operator"}});

    copied("pass_");
    check_listed("TileRulesRuntime", body_of(runtime_header("tile_rules_runtime.h"), "TileRulesRuntime"),
                 {{"captured", "states_ pass_"}, {"left: a counter", "evaluations_"}});
}

TEST_CASE("snapshot members: the UI's interaction state and the audio") {
    const char* carried =
        "motion_ autoSizes_ placed_ focus_ hover_ press_ hoverFocused_ prevHover_ pressSurface_ focusCleared_ "
        "pointerOn_ pointerDown_ pointerPrevDown_ pointerOverUi_ wheelConsumed_ pointerPos_ scrollToFocus_ clock_ "
        "caretStart_ nav_ backspace_ delete_ fieldMemo_ clickTime_ clickField_ clickPos_ clickCount_ imeCaret_ "
        "imeCaretValid_ chartHover_ chartHoverSeries_ chartHoverIndex_ viewDrag_ viewLast_ drag_ dragCand_ "
        "dragCandFrom_ dropRules_ worldDrop_ dragImage_ lastDragPos_ lastDragTarget_ lastDragAccepts_ lastPointer_ "
        "manualAt_ scriptTooltips_ worldTooltip_ tooltipRest_ tooltipDelay_ tooltipShown_ tooltipManual_ "
        "tooltipAnchor_ tooltipTarget_ tooltipManualContent_ canvasStates_ canvasInput_ "
        "mouseCanvas_ kbFocus_ kbPressed_ kbHolds_ submitKey_";
    // Both sides of each assignment: the member of this one and the same one of the other.
    const std::string copy = function_of(code_of("engine/ui/src/ui_state.cpp"), "void UiSystem::copy_state_from(");
    check_named(copy, "UiSystem::copy_state_from", "other.", carried);
    std::istringstream names(carried);
    for (std::string name; names >> name;) {
        INFO(name << " is not assigned in UiSystem::copy_state_from");
        CHECK(has(copy, name + " ="));
    }
    check_listed("UiSystem", body_of(code_of("engine/ui/include/fa/ui/ui.h"), "UiSystem"),
                 {{"captured (copy_state_from)", carried},
                  {"left: hooks and what the host gave",
                   "project_ mask_ blocked_ surface_ pageAim_ textInput_ designToWindow_ clipboard_ dropHooks_ "
                   "tooltipHooks_ i18n_ canvasRay_ keyboard_"},
                  {"left: who holds the platform's keyboard and input method now",
                   "imeUpdate_ imeField_ platformField_ askedField_ keyboardRaised_"},
                  {"left: warnings said once",
                   "warnedCounterEasing_ warnedClip_ warnedFit_ warnedBaked_ warnedKnobs_ tooltipWarned_ kbWarned_"},
                  {"not a member", "operator"}});

    // (VoiceTap is how the parser names `std::unique_ptr<VoiceTap[]> taps`)
    check_listed(
        "Audio::Impl", body_of(code_of("engine/audio/src/audio.cpp"), "Audio::Impl"),
        {{"captured: the looping sounds and where they are, the music and its layers, which voice each AudioSource "
          "holds and the ends not yet reported (AudioImage)",
          "voices ents musicVoice musicPath musicPersist layers layerVolume shots ended"},
         {"the restore's own: ids of loops started again, voices parked while steps are played again",
          "alias parked replaying"},
         {"left: which one-shots each step of a rollback match started (mark_step, redo_from): a restore keeps them "
          "for the steps played again",
          "redo step stepMarked stepShots"},
         {"left: the mixer, the device and the queue of commands to it",
          "VoiceTap mixer apiMu depth batchSeq curBatch cmdSeq staged stagedDroppable stagedLossy stagedPlays "
          "stagedKeys demand held "
          "pendingEnds commandsDropped settingsDropped voicesStolen voicesRejected commandsCoalesced dropWarned "
          "keepWarned resyncVoices resyncBuses resyncMusic rejectWarned inited device autoAdvance openFailed failedAt "
          "manual web "
          "streamLogged streamService deviceRate deviceChannels carry lastPeak stamp tapUse paused svc"},
         {"left: caches and loads of files", "clips untraced jobsInFlight musicCache musicCacheBudget musicDeparted "
                                             "musicDevice musicEnts musicEpoch musicErrors musicLoads musicOrphans "
                                             "musicTally musicUse sceneMusic sceneMusicVolume videos videoScratch"},
         {"left: the mix (bus volumes and mix snapshots stay as the game last set them)", "bus snapshots snapshotName"},
         {"left: what is heard now", "listenerVel lastListenerPos haveLastListener lastWorld clockWorld rayBudget "
                                     "rayReserved rayPlan occlusionProbe staleLogged hrtfWarned channelWarned "
                                     "failedLogged"},
         {"left: new voices go on taking new ids (scripts get the recorded ones in a step played again)", "nextVoice"},
         {"left: a recording of the output, the test log of plays and working buffers",
          "rec recording recRate recRing recLostWarned recWarned shotCapWarned playLog playSeq playDropped "
          "nullBuf"}});
}

#endif
