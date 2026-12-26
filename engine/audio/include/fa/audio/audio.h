// Audio: software mixer (sokol_audio output) with WAV / OGG / MP3 / QOA clips.
//
// Headless runs use a null device: the mixer still runs deterministically and
// can record the mixed output to a WAV file, so AIs can verify that sounds
// play (`factoria run --headless --record-audio out.wav`). Every play request
// is also kept in a play log (play_log()) that tests and the `audio.log`
// command read to assert which sounds played, when, and on which bus.
//
// Buses: every voice is summed into the buffer of its bus before the master, and a bus can have a low-pass, a reverb and
// ducking, or be moved to a named snapshot (set_bus_lowpass ... apply_snapshot, below). The buses are a table: sfx, music, ui
// and the master always exist, a project adds its own with a parent (factoria.json "audio.buses", set_buses). A bus is
// mixed, with its effects and volume, and then summed into its parent. All of it runs in the same mixer on the null device,
// so the result is deterministic.
//
// Threads (docs/sound/SOUND_MIXER.md, "The audio callback"): every call below is thread-safe and answers from the game side's own record
// of what it asked for. The device's callback never waits for it: the calls send commands through bounded lock-free queues,
// the callback applies them at the start of its next block, and it takes no lock and allocates nothing. With a device the
// commands of one call reach the mixer together; on the null device each is applied at once, so a headless run stays
// deterministic. What the mixer reports back (voices that ended, the music state) is read at the next call.
//
// Memory: a clip is decoded whole to 44.1 kHz stereo float when it loads, except the long ones. A clip streams when its
// import setting `stream` (assets.json) is "always", or "auto" and it lasts more than 10 seconds: it keeps its encoded
// file and every voice playing it keeps a ring of decoded frames that jobs (fa::jobs) refill ahead of the mixer, so a
// 3-minute track holds a few hundred KB of PCM instead of 63 MB. A ring the jobs did not refill in time plays silence
// (stats().underruns). `normalize` plays a clip at the loudness the import settings ask for (fa/audio/analysis.h).
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/audio/music_player.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/curve.h"
#include "fa/scene/world.h"

namespace fa {

using VoiceId = std::uint32_t;  // 0 = invalid

struct PlayParams {
    float volume = 1.0f;
    float pitch = 1.0f;
    float pan = 0.0f;  // -1 left .. 1 right
    bool loop = false;
    std::string bus = "sfx";  // "sfx" | "music" | "ui" or a bus of the project — each bus has its own volume
    bool notifyEnd = false;   // the voice's end is queued for take_ended_voices()
    std::int64_t delayFrames =
        0;  // output frames of silence before the voice sounds (a music stinger waiting for its beat); 0 = now
    // Voice stealing (docs/SOUND.md): with every voice taken, a play replaces the voice of the lowest priority, the quietest
    // of those, when its own priority is higher, or the same and it is louder; otherwise it does not play. 0..255.
    int priority = 128;
};

// A bus a project declares (factoria.json "audio.buses"): `parent` is "sfx", "music", "ui", "master" or another project bus.
struct AudioBusDef {
    std::string name;
    std::string parent = "master";
};

// One entry of the play log: a play request (kind "play": play() calls from scripts, AudioSource components starting a clip
// and play_music(); failed requests are logged too, with ok = false) or a volume change of a voice that plays (kind
// "setVoiceVolume", set_voice_volume: `volume` is the target, `fade` the seconds it takes, `path` the voice's clip). A play
// a full mixer refused (voice stealing) is logged with ok = true and voice 0.
struct AudioEvent {
    std::string kind = "play";  // "play" | "setVoiceVolume"
    VoiceId voice = 0;          // the voice the request started (0 = it did not start), or changed
    float fade = 0.0f;          // setVoiceVolume: seconds
    std::uint64_t seq = 0;      // increasing id (1, 2, ...); never reused, survives clear_play_log()
    std::uint64_t frame = 0;    // World::frame() of the clock world when requested (what scripts see as time.frame)
    double time = 0.0;          // World::time() of the clock world
    std::string path;           // normalized project-relative clip path
    float volume = 1.0f, pitch = 1.0f, pan = 0.0f;
    std::string bus = "sfx";
    bool loop = false;
    bool music = false;  // started through play_music()
    std::string source;  // entity id when an AudioSource component started it, "" otherwise
    bool ok = true;      // false when the clip could not be loaded (the error is logged once)
    std::string layer;   // the layer name when audio.musicLayers started it, "" otherwise
    Json to_json() const;
};

// One stem of layered music (Audio::play_music_layers).
struct MusicLayer {
    std::string name;
    std::string path;
    float level = 1.0f;  // 0..1 starting level; the voice plays at the music volume times it
};

// Ducking: the bus lowers itself while the bus `by` is loud (Audio::set_bus_duck).
struct DuckSettings {
    std::string by;  // the bus that triggers it: any bus but the master
    float amount =
        0.0f;  // the fraction of the volume removed while `by` plays, 0..1 (0.5 = half as loud, 1 = silent); 0 = no ducking
    float attack = 0.05f;  // time constant in seconds going down once `by` starts (63% of the way in this time)
    float release = 0.5f;  // time constant in seconds coming back once `by` has stopped
};

// What a snapshot says about one bus. The defaults are the neutral values: a bus a snapshot does not list gets all of them.
struct BusSnapshot {
    float volume = 1.0f;   // a scale on the bus's own volume (the one the player's options set), 0..4
    float lowpass = 0.0f;  // low-pass cutoff in Hz; 0 = off
    float reverb = 0.0f;   // wet mix 0..1; 0 = off
    std::optional<DuckSettings> duck;
};

// One entry of the snapshot catalog (factoria.json "audio.snapshots").
struct AudioSnapshot {
    float fade = 0.5f;                         // seconds audio.snapshot takes when the caller gives no time
    std::map<std::string, BusSnapshot> buses;  // by bus name: "sfx", "music", "ui", "master" or a project bus
};
using AudioSnapshots = std::map<std::string, AudioSnapshot>;

struct AudioTestAccess;  // tests only (engine/audio/src/audio_testing.h)

// The volume factor (0..1) of a spatial sound `distance` away from the listener, the one model of AudioSource (spatial) and
// Audio::play_at. `reach` is the range already stretched by the listener's zoom; `refDistance` and `factor` are in the same
// units (refDistance 0 = the default: 0 for linear, reach / 20 for the others). Beyond `reach` it is 0 for every curve.
//   linear:      1 - factor * (d - r) / (reach - r)            (d >= r; 1 below)
//   inverse:     r / (r + factor * (d - r))
//   exponential: (d / r) ^ -factor
//   curve:       audio_curve_gain with the curve you give (this function, with no curve, treats it as linear)
float audio_spatial_gain(AudioRolloff rolloff, float distance, float reach, float refDistance = 0.0f,
                         float factor = 1.0f);

// The gain (0..1) of `curve` at distance / reach, for AudioRolloff::Curve: the curve's value clamped to 0..1, 0 at or beyond
// `reach`. An empty curve is the linear one (1 - distance / reach).
float audio_curve_gain(const Curve& curve, float distance, float reach);

// The gain (0..1) of a sound cone (AudioSource.coneInnerAngle/coneOuterAngle/coneOuterGain, full angles in degrees). `axis` is the
// direction the cone points in the world and `toListener` the vector from the source to the listener (neither needs to be
// normalized). Inside the inner cone it is 1, outside the outer cone `outerGain`, between them it blends linearly in the angle.
// 1 for an inner angle of 360 or more, a zero axis or a listener at the source.
float audio_cone_gain(Vec3 axis, Vec3 toListener, float innerAngle, float outerAngle, float outerGain);

// Everything about a sound from a place that Audio::play_at takes beyond the clip and the position (audio.play's options with a
// `position`). The defaults are the plain linear, omnidirectional sound of an AudioSource with spatial = true.
// A sound with doppler, occlusion or (under an hrtf listener) the head model is followed by Audio::update while it plays; at
// most 256 such sounds are followed at once, the next ones keep what they started with (the log says so once).
struct SpatialSound {
    float range = 800.0f;
    AudioRolloff rolloff = AudioRolloff::Linear;
    float refDistance = 0.0f;
    float rolloffFactor = 1.0f;
    Curve rolloffCurve;       // rolloff Curve: gain over distance / range (empty = linear)
    Vec3 direction{0, 0, 0};  // the way the sound points in the world, for the cone (zero = omnidirectional)
    float coneInnerAngle = 360.0f;
    float coneOuterAngle = 360.0f;
    float coneOuterGain = 0.0f;
    Vec3 velocity{0, 0, 0};     // world units per second of the sound's place, for doppler (kept for the sound's life)
    float dopplerLevel = 0.0f;  // 0 = off (the default); 1 = the real shift; up to 10
    bool occlusion = false;  // a ray from the listener to `position` that hits a collider of occlusionMask muffles it
    std::int32_t occlusionMask = -1;
    float occlusionGain = 0.4f;
    float occlusionLowpass = 1500.0f;  // Hz; 20000 = no filter
};

// ---- Doppler (docs/sound/SOUND_SPATIAL.md, "Doppler"). The velocities of an AudioSource and of the listener are the change of their world
// position between two frames over the frame's dt (never RigidBody): `audio_velocity`. The pitch factor of a sound is
// audio_doppler_pitch, smoothed over kDopplerSmoothing seconds by Audio::update before it multiplies the voice's pitch.
constexpr float kDopplerMinPitch =
    0.25f;  // the pitch factor stays in kDopplerMinPitch..kDopplerMaxPitch (two octaves each way)
constexpr float kDopplerMaxPitch = 4.0f;
constexpr float kDopplerJumpSpeeds = 4.0f;  // a move faster than this many speeds of sound is a teleport: velocity 0
constexpr float kDopplerSmoothing = 0.05f;  // seconds the pitch factor takes to follow its target (63% of the way)

// The velocity (world units per second) of something that moved by `delta` in `dt` seconds. Zero for dt <= 0, and for a jump
// of more than kDopplerJumpSpeeds * speedOfSound per second (a teleport, a respawn, a scene change), so those give no shift.
Vec3 audio_velocity(Vec3 delta, float dt, float speedOfSound);

// The pitch factor (kDopplerMinPitch..kDopplerMaxPitch; 1 = none) a listener hears from a source: with u the unit vector from
// the listener to the source and c the speed of sound, the real shift is (c + listenerVelocity.u) / (c + sourceVelocity.u),
// each speed along u first limited to 0.9 c. `level` is the exponent of that ratio: 0 (or less) gives exactly 1, 1 the real
// shift, 2 doubles it in octaves. Exactly 1 too when the two are at the same place or c <= 0.
float audio_doppler_pitch(Vec3 listenerPos, Vec3 listenerVelocity, Vec3 sourcePos, Vec3 sourceVelocity,
                          float speedOfSound, float level);

// ---- HRTF for headphones (docs/sound/SOUND_SPATIAL.md, "Headphones"): an AudioListener with spatialization "hrtf" places a spatial sound with a
// parametric head model instead of the pan (a delay and a head-shadow filter per ear; no measured data). The head is the listener's
// headRadius over its speedOfSound, in seconds ("head time"); the model takes heads of kHrtfMinHeadRadius to kHrtfMaxHeadRadius meters
// (at a speed of sound of 343 m/s): outside it the head time is clamped and Audio warns once.
constexpr float kHrtfMinHeadRadius = 0.03f;
constexpr float kHrtfMaxHeadRadius = 0.12f;

// The head time of a listener (seconds): headRadius / speedOfSound, clamped to the heads the model takes (kHrtfMinHeadRadius ..
// kHrtfMaxHeadRadius meters at 343 m/s). `clamped` (when given) says whether it had to be; a speedOfSound <= 0 or NaN counts as 343.
float audio_hrtf_head_time(float headRadius, float speedOfSound, bool* clamped = nullptr);

// The interaural time difference of the model (Woodworth's formula for a sphere, (a / c) (beta + sin beta)) in seconds, for a sound
// whose direction makes the angle beta with the median plane, `lateral` = sin(beta) (+1 straight to the right, -1 to the left, 0 in
// front, behind, above or below), and a head time a / c. Positive when the right ear hears it first.
float audio_hrtf_itd(float lateral, float headTime);

// ---- Occlusion (docs/sound/SOUND_SPATIAL.md, "Occlusion"). The audio module cannot cast rays (physics is above it): the engine gives it a
// probe, and Audio decides when to ask, smooths the answer and applies it. Audio asks at most kAudioOcclusionRaysPerFrame
// times per update(), a source at most every kAudioOcclusionRecheck seconds (a source never measured first, then the one asked
// longest ago, so none waits for good), and the volume and the low-pass move to the answer over kAudioOcclusionSmoothing
// seconds (the mixer then ramps the voice to each step in about 20 ms).
constexpr int kAudioOcclusionRaysPerFrame = 8;
constexpr float kAudioOcclusionRecheck = 0.1f;
constexpr float kAudioOcclusionSmoothing = 0.1f;

// The segment a probe checks: from the listener to the source.
struct AudioOcclusionRay {
    Vec3 from;  // the listener's world position
    Vec3 to;    // the source's world position
    Entity
        source;  // the source's entity (its colliders do not block); null for a sound played with audio.play at a position
    Entity listener;         // the listener's entity (its colliders do not block); null when there is none
    std::int32_t mask = -1;  // the physics layers that block
};
// True when something of `ray.mask` stands between `ray.from` and `ray.to`. Called on the game thread, from update().
using AudioOcclusionProbe = std::function<bool(World&, const AudioOcclusionRay&)>;

// What sounds at one moment as the game side knows it, for an engine that goes back to an earlier step
// (fa/runtime/snapshot.h). Not the mixer's state: Audio::restore() makes the voices match it.
struct AudioImage {
    struct Loop {  // a looping sound a script started
        VoiceId id = 0;
        std::string path, source, bus;
        float volume = 1.0f, pitch = 1.0f, pan = 0.0f;
        int priority = 128;
        bool notify = false;                   // played with onEnded
        float lowpass = 0.0f, occGain = 1.0f;  // the voice's own shaping (occlusion)
        // Set for a sound played at a place (play_at) that still follows the listener: where it is, how it moves and
        // what doppler and occlusion had made of it.
        bool placed = false;
        Vec3 position{}, velocity{};
        float dopplerLevel = 0.0f, basePitch = 1.0f, logPitch = 0.0f;
        bool occlusion = false;
        std::int32_t occlusionMask = -1;
        float occlusionGain = 0.4f, occlusionLowpass = 1500.0f, blocked = 0.0f;
    };
    struct Layer {
        std::string name, path;
        float level = 1.0f;
    };
    struct Source {  // an AudioSource: what Audio::update remembers of it apart from the component
        Entity entity;
        std::string id;
        int lastVariant = 0;
        std::uint32_t plays = 0;
        bool started = false;
    };
    std::vector<Loop> loops;
    std::vector<VoiceId> notify;  // voices with onEnded that had not reported their end yet
    std::string music;            // "" = none, or music layers
    float musicVolume = 1.0f;
    bool musicPersist = false;
    std::vector<Layer> layers;
    float layerVolume = 0.6f;
    std::string sceneMusic;
    float sceneMusicVolume = -1.0f;
    std::vector<Source> sources;
    std::size_t bytes() const;
};

class Audio {
public:
    Audio();
    ~Audio();

    // device=false -> null output (headless). sampleRate 44100 stereo float.
    bool init(bool device, std::string* error);
    // True when init opened a real output device (a null device only mixes when advance_null_device is called).
    bool has_device() const;
    void shutdown();
    // Stops and closes the output device only (the audio thread is joined: nothing mixes from here on), keeping everything
    // else: the music, the clips and the voices stay as they are and nothing is waited for. For an app whose process ends right after
    // (Android's end, Engine::end_app); shutdown() still works afterwards. The commands still waiting for the device are
    // applied first and later ones run at once, but nothing mixes any more: only shutdown() is expected after it.
    // Does nothing without a real device.
    void close_device();
    // Before init(true, ...), for a tool that is mostly silent (the editor): the device is not opened by init() but by the
    // first sound, and closed again after `idleSeconds` without one (0, the default: opened by init and kept, as a game
    // does). Opening and closing run on a thread of their own, so play() does not wait for the system; the sound waits and
    // starts at its beginning once the device runs. No effect on the web.
    void set_on_demand(double idleSeconds);
    // On demand: true opens the device now and keeps it open through silences (Play); false lets the silence close it.
    void hold_device(bool hold);

    // Preload (optional; play() loads on demand). Returns false + logs a
    // helpful error if the file is missing or unsupported. When the file is missing but `<clipPath>.qoa` exists (the
    // twin an export makes of a WAV) that is the clip.
    bool load(std::string_view clipPath);
    // Background loading (scene.preload, assets.preload; docs/PERFORMANCE.md, "Background loading"): decode_clip reads and
    // decodes a clip as load() does but on any thread and without touching the mixer (null + *error when it cannot);
    // adopt_clip puts the result in the cache, unless the clip is loaded already (false: it was loaded on first use
    // meanwhile, the decoded copy is dropped). `files`: the project files the decode read, reported to the load trace on the
    // clip's first use. Both are thread-safe.
    static std::shared_ptr<const void> decode_clip(std::string_view clipPath, std::string* error);
    bool adopt_clip(std::string_view clipPath, std::shared_ptr<const void> decoded, std::vector<std::string> files);
    bool clip_loaded(std::string_view clipPath) const;
    // Starts a clip; 0 when it cannot be loaded, or when every voice is taken by sounds that win over it (PlayParams::priority).
    VoiceId play(std::string_view clipPath, const PlayParams& params = {});
    // A one-shot heard from a place, without an entity: params.volume and params.pan are replaced by what an AudioSource with
    // `spatial` computes for `position` and `range` (volume falls linearly to 0 at `range` times the listener's zoom, pan by the
    // side of the AudioListener, else the primary camera). The curve is `rolloff` (audio_spatial_gain, the same as an AudioSource's).
    // It does not follow anything after it starts. Without a listener it plays as play() does; beyond the range it returns 0
    // and takes no voice (a volume of 0 inside the range, or a muted listener, still plays and returns an id, as play() does).
    // `outOfRange`, when given, tells whether the 0 returned is for the range (not a clip that failed or a mixer with no free voice).
    // Game thread only: it reads the World.
    // The same with every option of SpatialSound (a rolloff curve, a cone, doppler and occlusion). A sound with doppler or
    // occlusion is followed by update() for as long as it plays: its pitch moves with the listener's velocity and the
    // `velocity` given (its place does not move), and its volume and low-pass follow the occlusion probe.
    VoiceId play_at(World& world, std::string_view clipPath, const PlayParams& params, Vec3 position,
                    const SpatialSound& sound, bool* outOfRange = nullptr);
    VoiceId play_at(World& world, std::string_view clipPath, const PlayParams& params, Vec3 position,
                    float range = 800.0f, AudioRolloff rolloff = AudioRolloff::Linear, float refDistance = 0.0f,
                    float rolloffFactor = 1.0f, bool* outOfRange = nullptr);
    // A voice the game feeds with samples instead of a clip: the sound of a Video component. `sampleRate` is the rate of the
    // samples push_pcm gets (interleaved stereo float); the mixer resamples them. The play is logged under `path` (the video
    // file) with `source` as the entity id. The voice stays open, silent when its queue is dry, until stop(). Returns 0 when
    // the mixer is not running. At most two seconds of samples wait in the queue (the oldest are dropped).
    VoiceId open_pcm_voice(int sampleRate, const PlayParams& params, std::string_view path, std::string_view source);
    void push_pcm(VoiceId voice, const float* stereo, std::size_t frames);
    void clear_pcm(VoiceId voice);  // drops the samples that wait (after a seek)
    // How many frames of a PCM voice's own rate still wait in its queue (the part of the last frame already played does not
    // count); 0 for a voice that is not a PCM voice. The sound panel's playhead is what it pushed minus this.
    double pcm_queued_frames(VoiceId voice) const;
    void set_voice_bus(VoiceId voice, std::string_view bus);
    void stop(VoiceId voice);
    void stop_all();  // every voice, music included (a persisted track too)
    // What a scene load does: stops every voice except music started with persist, and forgets the scene music the last
    // scene had, so update() starts the new scene's SceneSettings.music even when it is the same track.
    void on_scene_load();
    bool is_playing(VoiceId voice) const;
    // The live analysis of a voice (LipSync mode live; docs/animation/ANIMATION_FACES.md, "Live lip sync"). set_voice_tap(voice,
    // true) makes the mixer copy the voice's sound into a tap of its own: one channel (the mean of left and right), after the
    // voice's own volume, fades and occlusion, before its pan, its bus and the master. false gives the tap back. At most
    // kMaxVoiceTaps voices are tapped at once; true when the voice is tapped (it was already, or it got a free tap), false when
    // it does not play or every tap is taken. A voice that ends or is stopped gives its tap back by itself. Presentation only:
    // what a tap holds depends on when the audio device asked for its blocks, so nothing deterministic may read it.
    static constexpr std::size_t kMaxVoiceTaps = 16;
    bool set_voice_tap(VoiceId voice, bool on);
    // The newest samples of a tapped voice, oldest first: copies min(n, kMaxVoiceTapRead, what the tap has) of them into `out`
    // and sets `sampleRate` to their rate (the output device's). Returns how many it copied: fewer than `n` while the tap is
    // new, 0 when the voice is not tapped, plays no more, or no block was mixed since the tap was set (the samples of whatever
    // voice had the tap before are never returned). The samples are the last block the mixer made, which still waits in the device's
    // buffer: what is heard right now is older than them by the output latency (about 2048 samples, ~46 ms, with the sokol
    // device; the web's worklet queue), so a mouth that follows them can run AHEAD of the sound by that latency less the display's.
    // `mixedSamples`, when given and the call returns samples, is how many samples the mixer has written to this tap since it was
    // set: it stays the same while the mixer does not run (paused, a stuck callback, a lost device), so a reader that sees it stand
    // still knows that the samples are old. Never waits for the audio thread; returns 0 with no audio at all.
    static constexpr std::size_t kMaxVoiceTapRead = 2048;
    std::size_t read_voice_tap(VoiceId voice, float* out, std::size_t n, int& sampleRate,
                               std::uint64_t* mixedSamples = nullptr) const;
    // The voice the AudioSource of `e` plays now (0: none, or not an entity update() has seen with an AudioSource).
    VoiceId source_voice(const World& world, Entity e) const;
    // The voices that play now, oldest first: [{id, path, bus, volume, pitch, pan, loop, music, source}]. `volume` is the voice's
    // own volume as last set (a fade in progress reports the volume it moves to), `music` is true for the music track and its layers,
    // `source` the id of the entity whose AudioSource or Video plays it ("" for scripts).
    Json active_voices() const;
    // The voices played with notifyEnd that ended since the last call, in the order they ended: the clip finished, a fade-out
    // reached 0, stop() was called, or a new play stole them (PlayParams::priority). stop_all() and a scene load drop the
    // list instead (the scene that asked is gone).
    std::vector<VoiceId> take_ended_voices();
    // Sets the voice's own volume (the bus and master volumes still apply); with fadeSeconds > 0 it moves there in a
    // straight line over that time of audio. A voice that plays gets a "setVoiceVolume" entry in the play log unless `log` is false (the engine's own
    // per-frame calls, like a Video's level).
    void set_voice_volume(VoiceId voice, float volume, float fadeSeconds = 0.0f, bool log = true);
    // A looping voice that moves and changes pitch with its source (a vehicle's engine): the volume, pan and pitch it has
    // now at `position`, silent from `range` on. Not logged; call it every step.
    void set_voice_at(World& world, VoiceId voice, Vec3 position, float volume, float pitch, float range);
    // Every change of a bus moves its gain in a short ramp (about 10 ms) so it never clicks; with fadeSeconds > 0 it moves in a
    // straight line over that time. An unknown bus logs an error with a "did you mean".
    void set_bus_volume(std::string_view bus, float volume, float fadeSeconds = 0.0f);
    float
    bus_volume(std::string_view bus) const;  // "master", "sfx", "music", "ui" or a project bus; -1 for an unknown bus
    void set_master_volume(float volume);

    // The project's buses (factoria.json "audio.buses"; the engine calls it when a project loads). Replaces the previous
    // list: a bus that stays keeps its volume and effects, a new one starts neutral, a removed one sends its voices to "sfx".
    // The names must be valid (parse_audio_settings checks them): a bus with a parent that is unknown, a loop or a built-in
    // name is skipped with a log line.
    void set_buses(const std::vector<AudioBusDef>& buses);
    // Every bus: sfx, music, ui, master and then the project's in the order set_buses got them.
    std::vector<std::string> bus_names() const;
    // Bus effects (docs/SCRIPTING.md, "Audio buses"). Every voice of a bus (and the buses under it) is summed into its own
    // buffer; the effects run on that sum, in this order: low-pass, reverb, volume, ducking. A bus with no effect costs
    // nothing extra. `bus` is any bus name, "master" included (not for ducking); an unknown bus or a value out of range is an
    // error that says what to use.
    // A 12 dB/octave low-pass at `hz` (20..20000; 0 = off). With fadeSeconds the cutoff slides (in octaves) from where it is
    // (a bus without a filter starts open).
    Result<void> set_bus_lowpass(std::string_view bus, float hz, float fadeSeconds = 0.0f);
    // A small room reverb: the bus is heard as (1 - mix) dry + mix wet, mix 0..1 (0 = off).
    Result<void> set_bus_reverb(std::string_view bus, float mix, float fadeSeconds = 0.0f);
    // Ducking: lowers `bus` by duck.amount while duck.by is louder than -40 dBFS (measured after its own effects and volume,
    // before its ducking). amount 0 or an empty `by` turns it off.
    Result<void> set_bus_duck(std::string_view bus, const DuckSettings& duck);
    // The state of one bus: volume, snapshotVolume, lowpass, reverb and duck (null when it has none). Null for an unknown bus.
    Json bus_state(std::string_view bus) const;

    // Snapshots: named sets of bus settings (the catalog is factoria.json "audio.snapshots", loaded by the engine). Applying
    // one moves every bus to the snapshot's state over `fadeSeconds` (a negative time = the snapshot's own `fade`): the
    // snapshot's volume scale, low-pass and reverb slide; ducking switches at once. A bus the snapshot does not list goes
    // back to neutral (no effect, scale 1), so the snapshot is the whole picture; the volumes the player set
    // (set_bus_volume) are not touched. An unknown name is an error with a "did you mean".
    Result<void> apply_snapshot(std::string_view name, float fadeSeconds = -1.0f);
    void set_snapshots(AudioSnapshots catalog);
    std::vector<std::string> snapshot_names() const;
    std::string current_snapshot() const;  // the last one applied ("" = none)
    // Switches off every low-pass, reverb and ducking and puts the snapshot scales back to 1, at once (the volumes stay).
    // The test runner calls it before each test.
    void reset_bus_effects();
    // Forgets which "cannot load this file" and "the mixer refused this clip" errors were already logged, so the next failure
    // logs them again. The test runner calls it before each test: a result must not depend on which test ran first. It does
    // not put the list back afterwards (unlike the script system's own), so on a live Play a "missing file" error the game
    // already logged can log once more after a test run: log noise, never a failure.
    void forget_logged_warnings();
    // Pauses the whole mix (every voice, music included, keeps its position and plays on from there) while the app is in the
    // background (ScriptSystem::app_event, project setting pauseOnSuspend). Not a game option: the game's own pause menu
    // keeps using buses and volumes.
    void set_paused(bool paused);
    bool paused() const;
    // Looping music on the "music" bus. The same track again only retunes it. persist = the track survives scene loads.
    // `startSeconds` > 0 starts it that far into the file instead of at its beginning (a Timeline that seeks into a music item;
    // past the end it wraps, the clip loops) and is always a new play: nothing is retuned. A clip that streams from an .ogg seeks;
    // another format streamed (a long .mp3 or .wav) decodes and drops the seconds before the start, which takes a moment.
    void play_music(std::string_view clipPath, float volume = 0.6f, float fadeSeconds = 0.5f, bool persist = false,
                    double startSeconds = 0.0);
    // Layered music: every layer starts on the same mixed sample (their plays reach the mixer together), loops, and is
    // faded with set_layer. Replaces the current music. All or nothing: false (and nothing plays) when a clip fails to load.
    // `volume` scales every layer.
    bool play_music_layers(const std::vector<MusicLayer>& layers, float volume = 0.6f, float fadeSeconds = 0.5f,
                           bool persist = false);
    // Moves a layer of the current layered music to `level` (0..1) over fadeSeconds; false for an unknown layer.
    bool set_layer(std::string_view name, float level, float fadeSeconds = 0.0f);
    std::vector<std::string> layer_names() const;  // names of the current layers, in start order
    void stop_music(float fadeSeconds = 0.5f);     // the track and every layer

    // ---- Adaptive music: MusicPlayer components (docs/MUSIC.md, "Playing a song in a game"). update() drives the components;
    // the calls below are what `entity.music` in a script does. They act on the player of `e` (the entity needs a MusicPlayer)
    // and create its mixer side when it has none yet. Results are errors with a hint; a change that waits for a beat or a bar
    // is queued in the mixer and lands on that exact frame.
    // What the device is, for MusicPlayer.mode "auto" (the engine passes Engine::device_info()).
    void set_music_device(const MusicDeviceProfile& device);
    // Starts the song at once ("" = the component's song; a different one replaces what plays) at `section` ("" = startSection)
    // with `intensity` (negative: the component's). `startSeconds` > 0 starts the song that many seconds into its timeline (its
    // tempo is one number, so second s is frame s * 44100 of the song) instead, and `section` is ignored; past the end it wraps
    // inside the loop when MusicPlayer.loop is on, else nothing plays. It always starts anew, even when the same song plays.
    Result<void> music_play(World& world, Entity e, std::string_view song = {}, std::string_view section = {},
                            float intensity = -1.0f, double startSeconds = 0.0);
    // Fades the music out over `fadeSeconds` (negative: 0.3) once the boundary of `quantize` comes.
    void music_stop(World& world, Entity e, MusicQuantize quantize = MusicQuantize::None, float fadeSeconds = -1.0f);
    // Sets the intensity; it reaches the layers on the boundary of `quantize` (empty: the component's layerQuantize).
    // Returns where the layers start to follow it (MusicChange: the frame is empty before the song plays).
    MusicChange music_set_intensity(World& world, Entity e, float intensity,
                                    std::optional<MusicQuantize> quantize = {});
    // Jumps to a section on the boundary (empty: the component's quantize) with a crossfade of `fadeSeconds` (negative: transitionFade).
    // Before the song is loaded it only sets where the song will start. Returns the frame the jump lands on.
    // `inMatchStep`: the call is part of a step every machine of a match runs, and the song may have started on one and
    // not on another. The world is left the same on both (`startSection` is not written), and a section the song does not
    // have is logged and ignored.
    Result<MusicChange> music_go_to_section(World& world, Entity e, std::string_view section,
                                            std::optional<MusicQuantize> quantize = {}, float fadeSeconds = -1.0f,
                                            bool inMatchStep = false);
    Result<void> music_play_stinger(World& world, Entity e, const MusicStingerSpec& stinger);
    // Crosses over to another song on the boundary (empty: the component's quantize) over `bars` bars of the outgoing song
    // (negative: crossfadeBars). It starts at `section` ("" = the beginning of the song, never the component's startSection).
    // Without music playing the song just starts. Returns the frame the crossfade starts on (empty while the song loads).
    Result<MusicChange> music_crossfade_to(World& world, Entity e, std::string_view song, std::string_view section = {},
                                           std::optional<MusicQuantize> quantize = {}, float bars = -1.0f);
    // The state of the player of `e` (exists = false when it has none). With a device it is the mixer's state after its last
    // block: a change sent in this frame shows from the next one.
    MusicStatus music_status(World& world, Entity e) const;
    // Every player: [{entity, ...status}], the ones playing out after a scene change included.
    Json music_players() const;
    // Bytes of music in memory now: the 16-bit PCM of every stem that is decoded whole (2 bytes per sample, stereo at 44.1 kHz =
    // 176400 bytes per second per stem) plus, for a stem that streams from its ogg, its window of decoded chunks, its scratch
    // buffers and its encoded file. Counts the cache, the sources a player still plays after the cache let go of them (a song
    // that changed on disk) and the loads that finished but are not cached yet; a load still decoding is not counted. Cheap; the
    // same number as stats()["musicBytes"].
    std::size_t music_bytes() const;
    // The cached songs as [{song, mode, bytes, streamed, underruns, stems: [{name, bytes, streamed}]}], what music_bytes() adds
    // up. Eviction and unloading remove a song from it.
    Json music_cache_json() const;
    // Frames the mixer has mixed (the musical clock; the null device counts exactly the time update() was given).
    std::uint64_t mixed_frames() const;

    // Play log (game thread). Entries are stamped with the frame/time of `world` (the engine passes its World; null =
    // the world of the last update()). The log keeps the newest 4096 entries; play_log_dropped() counts the rest.
    void set_clock(const World* world);
    std::vector<AudioEvent> play_log(std::uint64_t afterSeq = 0) const;
    void clear_play_log();
    std::uint64_t play_log_dropped() const;

    // Drives AudioSource/AudioListener components (doppler and occlusion included), the sound of Video components and scene
    // music. `dt` is the frame's time: velocities for doppler are position changes over it.
    void update(World& world, float dt);
    // The world's origin moved by `offset` (World::rebase already shifted the entities): the positions audio remembers (the
    // listener's and each source's place in the last frame, and the place of sounds played at a position) move by -offset, so
    // the velocities doppler measures are the same as without the shift and nothing spikes. Call on the main thread.
    void origin_shifted(Vec3 offset);
    // Who answers the occlusion rays (the engine sets one that casts physics rays). Without a probe nothing is occluded.
    void set_occlusion_probe(AudioOcclusionProbe probe);

    // Headless: mix `seconds` of audio (called by the engine per frame with dt). With a device it mixes nothing and does
    // what service() does.
    void advance_null_device(double seconds);
    // With a device: hands the queued commands to the mixer, refills the streamed voices' rings (decode jobs) and takes the
    // recorded output. update() does it every frame; the engine calls it on frames it skips update() (a paused game).
    void service();
    // Recording of the mixed output (any mode). Stops + writes on stop_recording.
    void start_recording();
    // Writes the WAV (an empty path writes nothing). `pcmOut` / `rateOut` also get the mix as interleaved 16-bit
    // stereo and its sample rate (the audio track of a video, core/avi.h).
    bool stop_recording(std::string_view wavPath, std::string* error, std::vector<std::int16_t>* pcmOut = nullptr,
                        int* rateOut = nullptr);

    // Active voices, loaded clips, peak level of the last frame, decodedBytes (PCM held by loaded clips plus the buffers of the
    // voices that stream, plus musicBytes), musicBytes (the music in memory: the cache's decoded stems and the windows of the
    // streamed ones, plus a source a player still plays after the cache let go of it and a load that finished but is not in the
    // cache yet; part of decodedBytes), streamedSongs (the cached songs with a stem that streams) and streamedClips (the loaded
    // clips that stream), busEffects (the bus_state of every bus, master included) and snapshot (the last one applied, "" = none).
    // The real-time path: underruns / underrunFrames (a streamed voice found nothing decoded and played that many frames of
    // silence), commandsDropped / settingsDropped (a stalled device: the oldest plays and voice settings, then bus and music
    // settings, dropped from the full queue; a dropped setting is sent again from the game's copy once the queue has emptied),
    // commandsCoalesced (repeated pauses, effect resets, stops of everything and music retunes merged while a stalled device has
    // a long queue) and voicesStolen / voicesRejected (voice stealing with every voice taken). musicUnderruns /
    // musicUnderrunFrames count the same for the streamed stems of the music, whether their song is still cached or not (they are
    // part of `underruns`).
    Json stats() const;

    void reload_clip(
        std::string_view path);  // hot reload (a stem file of a song that plays from stems reloads that song too)
    // Hot reload of a `*.song.json`: the cached renders of the song are dropped and every MusicPlayer that plays it fetches it again
    // and crossfades to the new version at the next beat, in the section that sounds. Call it from the game thread.
    void reload_song(std::string_view songPath);

    struct Impl;

    // ---- going back to an earlier step (fa/runtime/snapshot.h)
    // `engineOwned`: the voices of the engine's own loops (weather beds, vehicles). Their owners run them, so they are
    // not part of the image (and restore() takes the same list as `keep`).
    void capture(AudioImage& into, const std::vector<VoiceId>& engineOwned = {}) const;
    // Makes what sounds match `image`: its loops and its music play (a loop that ended is started again and keeps answering
    // to the id it had), loops started after the capture stop, one-shots ring out. Voices in `keep` are left alone: the
    // engine's own loops follow the world by themselves.
    void restore(const AudioImage& image, const std::vector<VoiceId>& keep);
    // While on, steps already run are played again: a one-shot that starts is silent for its whole life, nothing is logged in
    // the play history, and a looping sound that was playing before restore() is taken up again instead of starting over.
    void set_replaying(bool on);
    bool replaying() const;
    // For a game whose steps are taken back and run again while it is heard (a rollback match). mark_step(n) before step n
    // from then on keeps which one-shots each step started. redo_from(n), before set_replaying(true): the one-shots of
    // the steps from n on are about to be asked for again. One asked for again is the one that sounds (its id comes
    // back, nothing starts); one not asked for before is heard; one not asked for again is faded out when
    // set_replaying(false). forget_steps() ends it.
    void mark_step(std::uint64_t step);
    void redo_from(std::uint64_t step);
    void forget_steps();
    // A played-again step was told the first time that its sound was voice `asked`; it is `now` this time. Calls with
    // `asked` reach `now`, unless `asked` still sounds (then they keep reaching the one that is heard).
    void alias_voice(VoiceId asked, VoiceId now);
    // Puts an end that take_ended_voices() handed out back in the queue, for a later call.
    void requeue_ended(VoiceId voice);

private:
    friend struct AudioTestAccess;
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa
