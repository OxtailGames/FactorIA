// The member lists of every struct the World snapshot copies and hashes (snapshot_state.h), and the hooks of the types that
// are not plain lists of members. A struct that gains a member stops compiling here until the member is listed. How to add
// the runtime state of a component: docs/design/ARCHITECTURE_CORE.md, "World snapshots".
#pragma once

#include <array>
#include <unordered_map>

#include "anim_layers_runtime.h"
#include "clip_animator.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/components.h"
#include "fa/scene/feel.h"
#include "fa/scene/interpolation.h"
#include "fa/scene/level_runtime.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/particles.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/screen_fx.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/terrain.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/ui_tooltip.h"
#include "fa/scene/water.h"
#include "fa/scene/weather.h"
#include "fa/scene/world.h"
#include "snapshot_state.h"

namespace fa {

namespace snap {

// What a TypedArray field was last made equal to: while neither side changed, there is nothing to compare or copy.
struct ArrayStamp {
    std::uint64_t srcId = 0, srcVersion = 0, dstId = 0, dstVersion = 0;
};
using ArrayStamps = std::unordered_map<const void*, ArrayStamp>;

// The reflected fields of a component plus its registered runtime members (snapshot_components.cpp). `stamps` may be null.
void assign_component(const TypeInfo& type, void* dst, const void* src, ArrayStamps* stamps);
void describe_component(StateWriter& w, const TypeInfo& type, const void* object);

// Private members, reached through the friend declaration `template <class> friend struct snap::Access;` of the class.
template <class T>
struct Access;

// Components that live inside another piece of state.
template <class C>
struct NestedComponent {
    static void assign(C& d, const C& s) { assign_component(*TypeRegistry::global().of<C>(), &d, &s, nullptr); }
    static void describe(StateWriter& w, const C& v) { describe_component(w, *TypeRegistry::global().of<C>(), &v); }
};
template <>
struct Custom<Animator> : NestedComponent<Animator> {};
template <>
struct Custom<ParticleEmitter> : NestedComponent<ParticleEmitter> {};
template <>
struct Custom<SceneSettings> : NestedComponent<SceneSettings> {};

template <>
struct Custom<Rng> {
    static void assign(Rng& d, const Rng& s) { d = s; }
    static void describe(StateWriter& w, const Rng& v) { snap::describe(w, v.state()); }
};

// A list of writes that only saves work to whoever reads it: it starts empty again, like in any copy.
template <>
struct Custom<TileEditLog> {
    static void assign(TileEditLog& d, const TileEditLog&) { d.clear(); }
    static void describe(StateWriter&, const TileEditLog&) {}
};

template <>
struct Custom<VoxelRuntimeSlot> {
    static void assign(VoxelRuntimeSlot& d, const VoxelRuntimeSlot& s);  // voxel_volume.cpp
    static void describe(StateWriter& w, const VoxelRuntimeSlot& v);
};

// voxel_volume.cpp. After one side of a capture or restore was made equal to the other: `to` has seen its own cells exactly
// as far as `from` had seen its.
void voxel_runtime_follow(const VoxelVolume& from, VoxelVolume& to);
// After a restore: the next chunk versions and epoch are above every number the process has handed out, so a reader (the
// renderer, the physics) that saw what was undone never takes something new for it.
void voxel_runtime_skip_undone(VoxelVolume& v);

// terrain.cpp. copy() makes `d` hold what `s` holds, id and versions included, in the memory `d` already has (the planes
// whose version is the same are not copied). rewind() does it to the heights a World uses.
template <>
struct Access<TerrainHeights> {
    static void copy(TerrainHeights& d, const TerrainHeights& s);
    static void rewind(TerrainHeights& live, const TerrainHeights& s);
};

// The open decoder stays where it is (it belongs to one World): the position is kept and the next update goes back to it.
template <>
struct Custom<VideoRuntime> {
    static void assign(VideoRuntime& d, const VideoRuntime& s) {
        if (d.openedPath != s.openedPath) d.decoder.reset();  // it plays another file
        d.openedPath = s.openedPath;
        d.tried = s.tried;
        d.lastTime = s.lastTime;
        d.resume = true;
    }
    static void describe(StateWriter& w, const VideoRuntime& v) {
        {
            const auto scope = w.field("openedPath");
            snap::describe(w, v.openedPath);
        }
        {
            const auto scope = w.field("tried");
            snap::describe(w, v.tried);
        }
        const auto scope = w.field("lastTime");
        snap::describe(w, v.lastTime);
    }
};

}  // namespace snap

// ------------------------------------------------------------------------------------------------ the World's own --
FA_SNAPSHOT_STRUCT(CollisionEvent, phase, a, b, trigger, point, normal, impulse)
FA_SNAPSHOT_STRUCT(GameEvent, name, data, source)
FA_SNAPSHOT_STRUCT(EntityCall, method, self, other, value)
FA_SNAPSHOT_STRUCT(WorldEvents, collisions, game, calls)
FA_SNAPSHOT_STRUCT(World::BoneFrame, target, bone, offset, rotation, scale, inheritScale)
FA_SNAPSHOT_STRUCT(World::UiMotionPose, offset, scale, alpha)
FA_SNAPSHOT_STRUCT(UiTooltipLine, text, color, pos, fontSize, title)
FA_SNAPSHOT_STRUCT(UiTooltipView, shown, rect, lines, source, widget)
FA_SNAPSHOT_STRUCT(InterpRecord, bits, seen, hasPose, teleport, prev, last, pose)
FA_SNAPSHOT_STRUCT(InterpState, enabled, snapDistance, records, slots, stamp, poseCount, alpha)
FA_SNAPSHOT_STRUCT(Transform, position, rotation, scale)

// ------------------------------------------------------------------------------------------------ feel --
FA_SNAPSHOT_STRUCT(FeelShake, trauma, remaining, decay, frequency, maxOffset, maxAngle, seed, phase, perspective)
FA_SNAPSHOT_STRUCT(FeelFlash, color, duration, remaining, strength, fade)
FA_SNAPSHOT_STRUCT(FeelSquash, amount, duration, time, axis, volume3d)
FA_SNAPSHOT_STRUCT(FeelKnock, velocity, decay, lockRemaining)
FA_SNAPSHOT_STRUCT(FeelPose, position, rotation, scale)
FA_SNAPSHOT_STRUCT(FeelEntity, shake, flash, squash, knock, pose, hasPose)
FA_SNAPSHOT_STRUCT(FeelHitStop, remaining, scale)
FA_SNAPSHOT_STRUCT(SoundOptions, path, volume, pitch, pan, bus)
FA_SNAPSHOT_STRUCT(FeelSound, options, source)
FA_SNAPSHOT_STRUCT(SpawnOptions, prefab, offset, local, lifetime)
FA_SNAPSHOT_STRUCT(FeelSpawn, options, position)
FA_SNAPSHOT_STRUCT(FeelLifetime, entity, remaining)
FA_SNAPSHOT_STRUCT(FloatingTextOptions, text, preset, space, at, anchor, color, size, duration, distance, font,
                   capacity)
FA_SNAPSHOT_STRUCT(FloatingTextRequest, options, side)
FA_SNAPSHOT_STRUCT(FloatingTextLabel, entity, live, serial, age, req)
FA_SNAPSHOT_STRUCT(ScreenFxOptions, kind, duration, screen, atWorld, world, color, strength, intensity, radius, width,
                   region, frequency, speed, samples, fade, fadeIn)
FA_SNAPSHOT_STRUCT(ScreenFx, o, camera, elapsed, fromAlpha, toAlpha, serial)
FA_SNAPSHOT_STRUCT(ScreenFxState, live, started)
FA_SNAPSHOT_STRUCT(FeelState, entities, hitStops, counter, poseCount, pixelsPerMeter, warnedNoCamera, sounds, spawns,
                   lifetimes, floatingTexts, floatingQueue, floatingSerial, warnedClipActions, screenFx, failedSounds,
                   reduceMotionSetting, reducedEffectsSetting, systemReduceMotion)

// ------------------------------------------------------------------------------------------------ animation --
FA_SNAPSHOT_STRUCT(Pose, translation, rotation, scale, weights)
FA_SNAPSHOT_STRUCT(PoseFrame, pos, rot)
FA_SNAPSHOT_STRUCT(ClipHeld, v, mask, raw)
FA_SNAPSHOT_STRUCT(ClipPlayer, name, time, prevTime, lastTime, finished, from, fromTime, fromLoop, fadeElapsed,
                   fadeDuration, fadeCurve, fromReverse, frozen, held)
FA_SNAPSHOT_STRUCT(VfxChild, entity, part, baseIntensity, drainFor, drainLeft, origin)
FA_SNAPSHOT_STRUCT(VfxRuntime, doc, loadedEffect, tried, seen, finished, started, children)
FA_SNAPSHOT_STRUCT(TimelineRuntime, doc, loadedPath, tried, seen, finished, started, clock, lastTime, stopRequested,
                   presented, musicTrack, musicItem, musicMuted, musicSeeked, targets, lastRaw)
FA_SNAPSHOT_STRUCT(DialogueListedChoice, choice, enabled)
FA_SNAPSHOT_STRUCT(DialogueRuntime, doc, loadedFile, seen, listedValid, listed)
FA_SNAPSHOT_STRUCT(ClipIssue, pointer, message, hint)
FA_SNAPSHOT_STRUCT(ClipBinding, name, file, asset, targets, slot, issues)
FA_SNAPSHOT_STRUCT(ClipSlot, entity, type, field, stepped, angle, rest, restJson, channels, refs, dead, written,
                   hasWritten)
FA_SNAPSHOT_STRUCT(AnimMachineRuntime, active, cycles, history, fadeFrom, interrupt, reverse, fadeTail, shortStates,
                   shortWarned)
FA_SNAPSHOT_STRUCT(ClipLayer, name, config, player, state, machine, started, weight, additive, speed, stateSpeed,
                   cfgLoopSet, cfgLoop, stateLoopSet, stateLoop, mask, maskKey, clipSeen)
FA_SNAPSHOT_STRUCT(ClipRuntime, bindings, slots, main, loopForced, layers, layersSeen, warned, sincePoll)
FA_SNAPSHOT_STRUCT(AnimMaskDef, bones, without, weights, morphs, children, feather)
FA_SNAPSHOT_STRUCT(AnimLayerDef, name, weight, weightParam, additive, modelSpace, root, clip, blend, states,
                   transitions, state, sync, speed, hasLoop, loop, masked, mask)
FA_SNAPSHOT_STRUCT(AnimLayer, def, play, weight, rate, overrideWeight, gain, gainRate, once, fadeOut, emptied, live,
                   posed, restored, nodeWeight)
FA_SNAPSHOT_STRUCT(AnimLayers, list, from, file, built, redraw)
FA_SNAPSHOT_STRUCT(AnimRootStart, clip, pos, yaw)
FA_SNAPSHOT_STRUCT(AnimTransitionRecord, step, layer, from, to, reason)
FA_SNAPSHOT_STRUCT(AnimTransitionLog, slots, taken)
FA_SNAPSHOT_STRUCT(AnimBlendVoice, clip, duration, weight, time, from, moved, root)
FA_SNAPSHOT_STRUCT(AnimBlendLayer, def, state, voices, marks, markAt, markLen, phase, dominant, fresh)
FA_SNAPSHOT_STRUCT(AnimSource, clip, time, loop, weight, fadeElapsed, fadeDuration, fadeCurve, reverse, frozen, root,
                   travel, travelYaw, blend)
FA_SNAPSHOT_STRUCT(AnimGraphRuntime, path, file, built, sincePoll, fromParams, fromStates, fromTransitions, params,
                   states, transitions, markers, problem, reloaded, stateGone, stateChanged)
inline bool snapshot_serial(const AnimatorRuntime& v, const void* m) {
    return m == &v.poseSerial || m == &v.baseSerial || m == &v.ragdollSerial;
}
FA_SNAPSHOT_STRUCT(AnimatorRuntime, skeleton, skeletonPath, skeletonLimitsGen, started, warned, activeClip, sources,
                   machine, log, frozenPose, aimSkeleton, aimFrom, aimOrigin, prevTime, lastTime, finished, triggers,
                   conditionsSeen, conditionsQuiet, graph, clip, extraClips, extraClipsFrom, extraClipsBuilt,
                   clipWarnings, morphWritten, pose, solvedPose, needsSolvedPose, ragdollPose, ragdollPartial,
                   ragdollSerial, boneTarget, boneQueried, poseSerial, cuts, cutPending, baseSerial, rootNode,
                   rootNodeKey, rootNodeFor, rootChain, rootModeSeen, rootPending, rootWarned, rateEvery, rateSkipped,
                   palettePending, layers, layer, speedScale, syncPhase, matched, matchedLoop, matchedTime,
                   matchedDuration)
FA_SNAPSHOT_STRUCT(LipSyncRuntime::Slot, base, written, active)
FA_SNAPSHOT_STRUCT(LipSyncRuntime, smooth, presence, t, lastTime, prevPlaying, prevSource, engaged, kind, namesHash,
                   visemeTargets, channelTargets, scratchValue, scratchTouched, mode, mapped, slots, taken, savedClip,
                   savedColumns, savedRows, savedFirst, savedLast, savedFrame, savedPlaying, savedEnded, savedTime,
                   framesSeen, sheetTexture, sheetKey, sheetSeen, frameOf, frameMask, cells, warnedTrack, warnedFrames,
                   warnedNoTarget, warnedSource, warnedSprite, warnedNames)
FA_SNAPSHOT_STRUCT(FaceRuntime::Slot, pre, written, active)
FA_SNAPSHOT_STRUCT(FaceRuntime::MoodTarget, index, name, level, mood)
inline bool snapshot_serial(const FaceRuntime& v, const void* m) { return m == &v.eyeSerial; }
FA_SNAPSHOT_STRUCT(FaceRuntime, moodRaw, mood, moodTo, moodLeft, started, moodSeen, moodPath, docSeen, time, nextBlink,
                   blinkStart, blinking, blinkCurve, lookX, lookY, yawSign, eyeTarget, hasTarget, namesHash, mapped,
                   pos, neg, moodTargets, moodByTarget, morphSlots, morphValue, morphTouched, puppetSlots, eyeSkeleton,
                   eyeNode, eyeTurn, eyeApplied, eyeSerial, eyesDriven, warned)
FA_SNAPSHOT_STRUCT(IK3DRuntime, turn, lift, pelvisShift, started, warned)
FA_SNAPSHOT_STRUCT(BoneAttachmentRuntime, warned)
FA_SNAPSHOT_STRUCT(CrowdRuntime, position, velocity, facing, phase, clipIndex, tint, tier, alive, speedFactor,
                   stuckTime, arrived, prevPosition, prevFacing, version, started, warned)
FA_SNAPSHOT_STRUCT(MotionMatcherRuntime::FootLock, locked, weight, target, contact)
FA_SNAPSHOT_STRUCT(MotionMatcherRuntime::Jump, step, from, to, cost, stayCost)
FA_SNAPSHOT_STRUCT(MotionMatcherRuntime, entry, clipTime, sinceSearch, costTrajectory, costFeet, costHips, costTotal,
                   searches, jumps, rowsVisited, offsetPosition, offsetRotation, blendElapsed, searchBackoff,
                   weightValues, weightsSource, weightsRead, databaseGen, cache, lastPosition, hasLastPosition, started,
                   warned, foot, recentJumps, steps)

// ------------------------------------------------------------------------------------------------ 2D bodies, bones --
FA_SNAPSHOT_STRUCT(SoftBody2DRuntime, owner, signature, scale, points, previous, velocities, rest, plastic, center,
                   previousCenter, angle, previousAngle, lastPos, lastRotZ, lastVelocity, dents, stillTime,
                   tangledSteps, asleep)
FA_SNAPSHOT_STRUCT(SpringColliderShape, centre, radius, tail)
FA_SNAPSHOT_STRUCT(SpringChainState, position, previous, started)
FA_SNAPSHOT_STRUCT(SpringChainInput, root, rest, length, stiffness, damping, gravity, wind, radius, colliders)
FA_SNAPSHOT_STRUCT(SpringStrand, chain, nodes, localDir, tipLength, stiffness, damping, gravity, radius, input)
FA_SNAPSHOT_STRUCT(SpringColliderBinding, node, offset, radius, tail)
inline bool snapshot_serial(const SpringBonesRuntime& v, const void* m) { return m == &v.serial; }
FA_SNAPSHOT_STRUCT(SpringBonesRuntime, chains, chainNames, lastOrigin, windAccel, started, warned, skeleton, strands,
                   colliderBindings, layoutBuilt, keyStiffness, keyDamping, keyGravity, keyChains, keyColliders, pose,
                   frame, worldColliders, asleep, serial, input, world)
FA_SNAPSHOT_STRUCT(SpringBones2DRuntime, bones, restAngle, written, chain, input, colliderEntities, keyRoot,
                   keyColliders, layoutBuilt, lastOrigin, started, warned, statusBones, statusActive, sceneEntities,
                   sinceLookup)
FA_SNAPSHOT_STRUCT(Puppet2DKey, value, position, rotation, scale)
FA_SNAPSHOT_STRUCT(Puppet2DRuntime::Entry, param, slot, keys)
FA_SNAPSHOT_STRUCT(Puppet2DRuntime::Slot, bone, base, written, delta)
FA_SNAPSHOT_STRUCT(Puppet2DRuntime, entries, slots, key, built, hasProblems, sinceBuild, warned, registered,
                   sceneEntities, systemCounts, releases)

// ------------------------------------------------------------------------------------------------ characters --
FA_SNAPSHOT_STRUCT(KitLayer, slot, item, ramp)
FA_SNAPSHOT_STRUCT(KitBoneLayer, slot, item, image)
FA_SNAPSHOT_STRUCT(KitResolved, layers, hidden, problems, bones)
FA_SNAPSHOT_STRUCT(CharacterLayerState, slot, item, ramp, sheet, bone, boneEntity, artEntity, rank, texture, recolorKey,
                   entity, texW, texH, sizeKnown, sheetMtime, recolorWanted, skinSig, hasSkin)
FA_SNAPSHOT_STRUCT(CharacterAppearanceRuntime, owner, built, kitTried, kitPath, kit, itemsKey, rampsKey, kitStamp,
                   kitReloaded, seed, resolved, failedStamp, layers, rigLayers, hiddenArts, rigRetry, rigSeen,
                   rigRetryFrames, marked, dressed, registered, warned)
FA_SNAPSHOT_STRUCT(CharacterRigMark, entity, block, hidden)

// ------------------------------------------------------------------------------------------------ weather --
FA_SNAPSHOT_STRUCT(WeatherBed, clip, volume, bus)
FA_SNAPSHOT_STRUCT(WeatherOutput, active, state, precipitation, kind, wetness, snowCover, puddles, lightningFlash, wind,
                   cloudCoverage, fogDensity, sunDim, beds, bedCount)
FA_SNAPSHOT_STRUCT(WeatherOv, av, a)
FA_SNAPSHOT_STRUCT(WeatherValues, cloudCoverage, cloudDensity, fogColor, wind, windSpeed, windGust, fogDensity,
                   exposure, sunDim, precipitation, wetness, snowCover, puddles, lightning, kind)
FA_SNAPSHOT_STRUCT(WeatherRuntime, seen, initialized, from, to, fromName, toName, blending, elapsed, duration, wetness,
                   snowCover, puddles, flash, lightAcc, lightThreshold, rngPick, rngLight, seedUsed, seededRemaining,
                   scheduleIndex, clock, lastWritten, doc, fromDoc, fromDocTried, docTried, docMtime, docSize,
                   sinceDocCheck, warnedPool, warnedSchedule, current, strength)
FA_SNAPSHOT_STRUCT(OutdoorSlot, base, written, known, driven)
FA_SNAPSHOT_STRUCT(OutdoorState, slots)
FA_SNAPSHOT_STRUCT(PrecipitationState::Built, valid, kind, is3D, height, prefab)
FA_SNAPSHOT_STRUCT(PrecipitationState::Look, path, tried, ok, emitter)
FA_SNAPSHOT_STRUCT(PrecipitationCover::Cell, ix, iz, roof, ground, state)
FA_SNAPSHOT_STRUCT(PrecipitationState, cover, emitter, built, warnedLooks, fullRate, looks)
FA_SNAPSHOT_STRUCT(WeatherStore, output, outdoor, seen, applied, justLoaded, sun, moon, base, precip)
FA_SNAPSHOT_STRUCT(TimeOfDayRuntime, seen, hour, lastTime, lastDay, loadedCycle, cycle, sinceCycleCheck, cycleMtime,
                   cycleSize, cycleFailed, cycleLoads, warnedSecond, warnedSun, warnedMoon, outdoor, outdoorSig,
                   outdoorSigSet)

// ------------------------------------------------------------------------------------------------ particles, meshes --
FA_SNAPSHOT_STRUCT(Particle, pos, vel, age, life, rotation, spin, sizeScale, random, group, trailSlot, trailHead,
                   trailCount)
FA_SNAPSHOT_STRUCT(ParticleTrailPoint, pos, time)
FA_SNAPSHOT_STRUCT(TilemapSize, width, height)
FA_SNAPSHOT_STRUCT(ParticleSim::Link, group, count, chance, inherit)
FA_SNAPSHOT_STRUCT(ParticleSim::Group, emitter, style, on, entityId, styleDirty, tilemap, tilemapWorld, tilemapInv,
                   solidSrc, solid, solidValid, cellMap, tilemapSize, tilemapWarned)
FA_SNAPSHOT_STRUCT(ParticleSim::Retry, parent, kind, depth, link, event, next)
FA_SNAPSHOT_STRUCT(ParticleSim::Event, kind, group, pos, vel, normal)
FA_SNAPSHOT_STRUCT(ParticleEmitterState::GroupPalette, src, colors, valid)
FA_SNAPSHOT_STRUCT(ParticleEmitterState, sim, seen, mesh, meshName, meshWarned, meshLimitsGen, palettes)
FA_SNAPSHOT_STRUCT(MeshMaterial, name, color, texture, metallic, roughness, emissive, doubleSided, blend, clip,
                   alphaCutoff, layers, metalRoughTexture, normalTexture, occlusionTexture, emissiveTexture,
                   normalScale, occlusionStrength)
FA_SNAPSHOT_STRUCT(MaterialLayers, clearcoat, clearcoatRoughness, sheenColor, sheenRoughness, anisotropy,
                   anisotropyRotation, specular, specularColor, ior, transmission, thickness, attenuationColor,
                   attenuationDistance, hair, hairShift, hairSecondaryShift, hairSecondaryColor, hairWrap, hairFlowMap,
                   leafTransmission, leafTransmissionColor, leafBacklightFalloff)
FA_SNAPSHOT_STRUCT(MeshSubmesh, material, start, count, part, quads)
FA_SNAPSHOT_STRUCT(MeshData, positions, normals, uvs, uvs1, tangents, colors, windData, indices, submeshes, hasUvs,
                   bmin, bmax)
FA_SNAPSHOT_STRUCT(LevelRuntime, loadedDocument)
FA_SNAPSHOT_STRUCT(WaterRippleRequest, x, z, radius, strength, water, time)

namespace snap {

template <>
struct Custom<ClipRuntimeBox> {
    static void assign(ClipRuntimeBox& d, const ClipRuntimeBox& s) {
        if (s.get())
            snap::assign(d.ensure(), *s.get());
        else if (d.get())
            d = ClipRuntimeBox{};
    }
    static void describe(StateWriter& w, const ClipRuntimeBox& v) {
        snap::describe(w, v.get() != nullptr);
        if (v.get()) snap::describe(w, *v.get());
    }
};

template <>
struct Custom<AnimLayersBox> {
    static void assign(AnimLayersBox& d, const AnimLayersBox& s) {
        if (s.get())
            snap::assign(d.ensure(), *s.get());
        else
            d.reset();
    }
    static void describe(StateWriter& w, const AnimLayersBox& v) {
        snap::describe(w, v.get() != nullptr);
        if (v.get()) snap::describe(w, *v.get());
    }
};

template <>
struct Custom<LevelRuntimeSlot> {
    static void assign(LevelRuntimeSlot& d, const LevelRuntimeSlot& s) { snap::assign(d.state, s.state); }
    static void describe(StateWriter& w, const LevelRuntimeSlot& v) { snap::describe(w, v.state); }
};

// Parsed from the emitter's own Json fields (which are hashed): copied only when those fields differ.
template <>
struct Access<ParticleStyle> {
    static void assign(ParticleStyle& d, const ParticleStyle& s) {
        const bool same = d.valid_ == s.valid_ && json_same(d.srcColor_, s.srcColor_) &&
                          json_same(d.srcSize_, s.srcSize_) && json_same(d.srcSpeed_, s.srcSpeed_) &&
                          json_same(d.srcAlpha_, s.srcAlpha_) && json_same(d.srcTrailWidth_, s.srcTrailWidth_) &&
                          json_same(d.srcTrailColor_, s.srcTrailColor_) && d.problems == s.problems && d.news == s.news;
        if (!same) d = s;
    }
};
template <>
struct Custom<ParticleStyle> {
    static void assign(ParticleStyle& d, const ParticleStyle& s) { Access<ParticleStyle>::assign(d, s); }
    static void describe(StateWriter&, const ParticleStyle&) {}
};

template <>
struct Access<ParticleSim> {
    template <class S>
    static auto tie(S& s) {
        auto& [particles, emitterTrail, everSpawned, rng_, seeded_, noiseSeed_, clock_, acc_, wasEmitting_, fresh_,
               prewarming_, pendingBurst_, subBudget_, haveLastPos_, lastPos_, emitterVel_, root_, env_, groups_,
               subSpec_, subSpecValid_, problems_, reported_, counts_, events_, retries_, nextLinkSync_, trailPool_,
               freeSlots_, trailsInUse_, cdfSurface_, cdfTriangles_, cdf_] = s;
        return std::tie(particles, emitterTrail, everSpawned, rng_, seeded_, noiseSeed_, clock_, acc_, wasEmitting_,
                        fresh_, prewarming_, pendingBurst_, subBudget_, haveLastPos_, lastPos_, emitterVel_, root_,
                        env_, groups_, subSpec_, subSpecValid_, problems_, reported_, counts_, events_, retries_,
                        nextLinkSync_, trailPool_, freeSlots_, trailsInUse_, cdfSurface_, cdfTriangles_, cdf_);
    }
    static constexpr const char* names =
        "particles, emitterTrail, everSpawned, rng_, seeded_, noiseSeed_, clock_, acc_, wasEmitting_, fresh_, "
        "prewarming_, pendingBurst_, subBudget_, haveLastPos_, lastPos_, emitterVel_, root_, env_, groups_, subSpec_, "
        "subSpecValid_, problems_, reported_, counts_, events_, retries_, nextLinkSync_, trailPool_, freeSlots_, "
        "trailsInUse_, cdfSurface_, cdfTriangles_, cdf_";
};

}  // namespace snap

template <class S>
    requires std::is_same_v<std::remove_const_t<S>, ParticleSim>
auto snapshot_tie(S& s) {
    return snap::Access<ParticleSim>::tie(s);
}
constexpr const char* snapshot_names(const ParticleSim*) { return snap::Access<ParticleSim>::names; }

namespace snap {

template <>
struct Access<PrecipitationCover> {
    static void describe(StateWriter& w, const PrecipitationCover& v) {
        const auto& [cells_, active_, ox_, oz_, refY_, cursor_, rebase_] = v;
        {
            const auto scope = w.field("cells");
            snap::describe(w, cells_);
        }
        const auto scope = w.field("window");
        snap::describe(w, active_);
        snap::describe(w, ox_);
        snap::describe(w, oz_);
        snap::describe(w, refY_);
        snap::describe(w, cursor_);
        snap::describe(w, rebase_);
    }
};
template <>
struct Custom<PrecipitationCover> {
    static void assign(PrecipitationCover& d, const PrecipitationCover& s) { d = s; }
    static void describe(StateWriter& w, const PrecipitationCover& v) { Access<PrecipitationCover>::describe(w, v); }
};

}  // namespace snap

}  // namespace fa
