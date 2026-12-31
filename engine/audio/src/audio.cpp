// Audio: the game side of the mixer. Decoded clips -> voices -> buses -> master -> (device | null sink | recorder).
//
// Threads (docs/sound/SOUND_MIXER.md, "The audio callback"). Every public call runs on the game thread side under Impl::apiMu, a
// mutex the audio callback never takes: the mixer (audio_mixer.h) owns what it mixes and the two sides talk through
// lock-free single-producer single-consumer rings. The game keeps a mirror of what it asked for (the voices, the buses,
// the music players) and answers every question from it; it sends what changes as commands, and reads back the commands
// the mixer is done with, the voices that ended, the music state and its events. So the simulation never reads state the
// audio thread writes, the callback never waits for the game, and the mixer never allocates or frees.
//
// Modes. With a device the commands of one API call are staged and committed to the mixer together when the call returns
// (the callback applies them at the start of its next block). On the null device (headless, tests, a device that failed)
// there is no other thread: a command is applied the moment it is sent and advance_null_device() mixes on the calling
// thread, so a run is deterministic. The web's device calls back on the main thread too.
#include "fa/audio/audio.h"
#include "fa/audio/sfx.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <functional>
#include <iterator>
#include <limits>
#include <map>
#include <mutex>
#include <optional>
#include <set>
#include <thread>
#include <utility>

#include "audio_decoder.h"
#include "audio_mixer.h"
#include "audio_testing.h"
#include "bus_fx.h"
#include "music_stream.h"
#include "fa/audio/analysis.h"
#include "fa/audio/music_transport.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/load_trace.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/core/video.h"
#include "fa/scene/feel.h"
#include "sokol_audio.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#if defined(__EMSCRIPTEN__)
#include "audio_web.h"
#endif

namespace fa {

namespace {

// A value the mixer is sent: a NaN or an infinity (a source at a place that is no place gives them through the distance) is the
// fallback, never a volume or a pitch that poisons the voice for good (clamp() and max() let a NaN through).
inline float finite_or(float x, float fallback) { return std::isfinite(x) ? x : fallback; }

using audio_detail::BusBuiltin;
using audio_detail::BusMusic;
using audio_detail::BusRuntime;
using audio_detail::BusSfx;
using audio_detail::BusUi;
using audio_detail::Clip;
using audio_detail::Cmd;
using audio_detail::CmdKind;
using audio_detail::HrtfAim;
using audio_detail::kFirstProjectBus;
using audio_detail::kMasterBus;
using audio_detail::kMaxPlayers;
using audio_detail::kMaxVoices;
using audio_detail::kMusicStreamFrames;
using audio_detail::kNullBlock;
using audio_detail::kRate;
using audio_detail::kStreamFrames;
using audio_detail::kStreamPrefill;
using audio_detail::kStreamRefill;
using audio_detail::kSyncAllBuses;
using audio_detail::Mixer;
using audio_detail::MixTable;
using audio_detail::MixVoice;
using audio_detail::MusicChannel;
using audio_detail::MusicSnap;
using audio_detail::PcmRing;
using audio_detail::Ret;
using audio_detail::SampleRing;
using audio_detail::StreamRing;
using audio_detail::SyncTarget;
using audio_detail::VoiceTap;
static_assert(Audio::kMaxVoiceTaps == audio_detail::kMaxVoiceTaps,
              "the public and the mixer's tap counts are the same");
static_assert(Audio::kMaxVoiceTapRead == audio_detail::kVoiceTapMaxRead,
              "the public and the mixer's read sizes are the same");

constexpr std::size_t kMaxRecordFrames = std::size_t(kRate) * 600;  // 10 minutes
constexpr std::size_t kMaxPlayLog = 4096;
const char* const kBusNames[BusBuiltin] = {"sfx", "music", "ui"};
constexpr std::size_t kMaxEnded = 1024;  // endings waiting for take_ended_voices()
constexpr float kMaxBusVolume = 4.0f;
// Commands staged for a device that has not taken them yet (its callback stalls, or the game sends faster than it mixes).
// Past this many the oldest play or voice setting is dropped, then the oldest bus or music setting; stops and other Keep
// commands are never dropped (audio_mixer.h, CmdKind). Counted in stats() as commandsDropped / settingsDropped.
constexpr std::size_t kMaxStaged = 8192;
// While more than this many commands wait, a Keep command replaces an earlier one of the same kind that it makes useless
// (a second retune of the music, pause, effects reset or stop of everything), so a long stall does not pile those up. A count,
// not a time: which commands reach the mixer never depends on the speed of the machine.
constexpr std::size_t kCoalesceFrom = 1024;
// Past this many staged commands, none of them droppable, the queue is only Keep commands that matter (distinct stops, bus
// tables, music starts): they stay, and the game is told once.
constexpr std::size_t kKeepWarnAt = kMaxStaged * 4;
// A dropped setting is sent again once the queue is down to this many commands.
constexpr std::size_t kResyncBelow = kMaxStaged / 2;
constexpr int kMusicPriority = 256;  // play_music and its layers: above every priority a game can give (0..255)
constexpr int kVideoPriority = 192;  // a Video's sound
constexpr int kStingerPriority =
    192;  // a MusicPlayer's clip stinger: above the effects, so a full mixer does not drop it
constexpr std::size_t kRecordRingFloats = std::size_t(1) << 20;  // about 12 s of 44.1 kHz stereo between two drains

// A voice as the game side knows it: what it asked for. The mixer has its own copy (MixVoice) and says when it ended.
struct GameVoice {
    std::shared_ptr<const Clip> clip;    // kept alive here while the mixer may read it
    std::shared_ptr<StreamRing> stream;  // a streamed clip's ring (a decode job may hold it too)
    std::shared_ptr<PcmRing> pcm;        // a voice the game feeds
    std::string path, source;
    int bus = BusSfx;
    float volume = 1.0f, pitch = 1.0f, pan = 0.0f;  // as last set (the target of a ramp)
    float lowpass = 0.0f;                           // the voice's own low-pass in Hz as last set; 0 = none (occlusion)
    float occGain =
        1.0f;  // the gain of a blocked path on a sound played at a place, apart from `volume` (see MixVoice::occGain)
    HrtfAim hrtf;  // where the head model places it (a listener with spatialization "hrtf"); `on` false = panned
    bool loop = false, notify = false, music = false;
    bool stopped = false;    // stopped by the game: gone for every query, erased once the mixer confirms the end
    bool fadingOut = false;  // fading out to its end: still playing, the first a full mixer steals
    int priority = 128;
    std::size_t streamBytes = 0;  // the ring and the decoder's buffer, measured when it started
};

// A bus as the game side knows it (the mixer's MixBus has the runtime: ramps, filters, the reverb).
struct GameBus {
    std::string name;
    int parent = kMasterBus;
    float vol = 1.0f, snap = 1.0f;  // targets
    float lpHz = 0.0f;              // 0 = off
    float reverb = 0.0f;            // the wet mix asked for, 0 = off
    bool rvMade = false;            // a reverb was handed to the mixer for this bus
    int duckBy = -1;
    DuckSettings duck;
};

// A video's voice (Video components, Audio::update).
struct EntityVideo {
    std::string id;
    std::shared_ptr<VideoDecoder> decoder;  // the decoder this voice carries; a new one (path changed) is a new voice
    VoiceId voice = 0;
    std::uint64_t epoch = 0;
    std::string bus;
    std::uint64_t seen = 0;
};

// A sound's motion for doppler: where it was in the last frame, and the natural log of the pitch factor it follows.
struct DopplerTrack {
    Vec3 prev{};
    bool have = false;
    float logPitch = 0.0f;
};

// A sound's occlusion: the answer of the last ray and the amount (0 open .. 1 blocked) the volume and the low-pass follow.
struct OcclusionTrack {
    float amount = 0.0f;
    bool blocked = false;
    bool measured = false;  // a ray has answered since the sound started wanting one
    float age = 0.0f;       // seconds since that ray (or since the sound started wanting one, while it has none)
    bool known = false;  // a frame has already seen the sound wanting a ray: plan_occlusion_rays() can put it in line
    bool grant = false;  // the plan gave it a ray for this frame (and kept one of the budget for it: `reserved`)
};

// Moves a track one frame and returns the pitch factor to use: exactly 1 with doppler off (level <= 0).
float doppler_step(DopplerTrack& t, Vec3 lpos, Vec3 lvel, float c, Vec3 spos, Vec3 svel, float level, float dt) {
    if (!(level > 0.0f)) {
        t.logPitch = 0.0f;
        return 1.0f;
    }
    const float target = std::log(audio_doppler_pitch(lpos, lvel, spos, svel, c, level));
    if (dt > 0.0f) t.logPitch += (target - t.logPitch) * (1.0f - std::exp(-dt / kDopplerSmoothing));
    return std::exp(t.logPitch);
}

// Moves a track one frame and returns the amount blocked (0..1). `wanted`: the sound asks for occlusion and is audible. A ray is
// asked for the first time a wanted sound is seen and then every kAudioOcclusionRecheck seconds, while `budget` has rays left (the
// first answer sets the amount at once, so a sound that starts behind a wall starts muffled; later answers are walked towards over
// kAudioOcclusionSmoothing seconds). Without a probe nothing is ever blocked. The rays are shared fairly when there are more sounds
// than rays: plan_occlusion_rays() gives a ray (`grant`) to the first sounds of the frame (never measured first, then the oldest
// answer) and keeps them out of `reserved`, so a sound that is new this frame, or one that was not planned, only takes what the
// grants leave (`budget` - `reserved`). A grant that is not used (the sound stopped wanting a ray) is given back at the end of its step.
float occlusion_step(OcclusionTrack& t, bool wanted, World& world, const AudioOcclusionProbe& probe,
                     const AudioOcclusionRay& ray, float dt, int& budget, int& reserved) {
    const bool granted = t.grant;
    if (wanted && probe) {
        t.age += dt;
        const bool due = !t.measured || t.age >= kAudioOcclusionRecheck;
        t.known = true;
        if (due && budget > 0 && (granted || budget > reserved)) {
            --budget;
            t.blocked = probe(world, ray);
            t.age = 0.0f;
            if (!t.measured) {
                t.measured = true;
                t.amount = t.blocked ? 1.0f : 0.0f;
            }
        }
    } else if (!wanted) {
        t.measured = false;
        t.blocked = false;
        t.age = 0.0f;
        t.known = false;
    }
    if (granted) {  // used or not, the sound's share of the budget is no longer kept for it
        t.grant = false;
        if (reserved > 0) --reserved;
    }
    const float target = t.blocked ? 1.0f : 0.0f;
    const float step = dt > 0.0f ? dt / kAudioOcclusionSmoothing : 0.0f;
    if (t.amount < target)
        t.amount = std::min(target, t.amount + step);
    else if (t.amount > target)
        t.amount = std::max(target, t.amount - step);
    return t.amount;
}

// The cutoff of the low-pass an occluded sound gets: `lowpass` Hz when fully blocked, geometrically on the way (20000 = off).
float occlusion_cutoff(float amount, float lowpass) {
    if (!(amount > 0.0f) || !(lowpass < 19900.0f)) return 0.0f;
    const float hz = 20000.0f * std::pow(std::max(lowpass, 20.0f) / 20000.0f, std::min(amount, 1.0f));
    return hz > 19900.0f ? 0.0f : hz;
}

// A sound played at a place (Audio::play_at) that doppler or occlusion keeps following while it plays.
struct SpatialShot {
    VoiceId voice = 0;
    Vec3 pos{}, vel{};
    float level = 0.0f;
    float basePitch =
        1.0f;  // the pitch the sound would have with no doppler (its volume is the voice's own: set_voice_volume)
    bool occlusion = false;
    std::int32_t mask = -1;
    float occGain = 0.4f, occLowpass = 1500.0f;
    DopplerTrack dopp;
    OcclusionTrack occl;
};

// The most sounds played at a place that doppler, occlusion or the head model keep following.
constexpr std::size_t kMaxShots = 256;

// The headRadius and speedOfSound a head-size warning was last given for (`given` false: none yet).
struct HrtfWarned {
    float radius = 0.0f, speed = 0.0f;
    bool given = false;
    // A NaN is the same as a NaN here (it is never == itself, so it would warn again every frame).
    bool is(float r, float c) const {
        const auto same = [](float a, float b) { return a == b || (a != a && b != b); };
        return given && same(radius, r) && same(speed, c);
    }
};

struct EntityAudio {
    Entity e;
    std::string id;
    std::string clip;
    VoiceId voice = 0;
    bool started = false;
    std::uint64_t seen = 0;
    int lastVariant = 0;      // AudioSource.variants: the variant played last (1-based), never picked twice in a row
    std::uint32_t plays = 0;  // how many plays picked a variant: part of the pick's seed
    Json curveSrc;            // AudioSource.rolloffCurve as it was parsed into `curve`
    Curve curve;
    bool curveOk = false;  // `curve` is the parse of curveSrc
    DopplerTrack dopp;
    OcclusionTrack occl;
};

// Import settings come from a file people edit: read them without assuming their types.
std::string setting_string(const Json& settings, const char* key, const char* fallback) {
    auto it = settings.find(key);
    return it != settings.end() && it->is_string() ? it->get<std::string>() : fallback;
}
bool setting_bool(const Json& settings, const char* key, bool fallback) {
    auto it = settings.find(key);
    return it != settings.end() && it->is_boolean() ? it->get<bool>() : fallback;
}
double setting_number(const Json& settings, const char* key, double fallback) {
    auto it = settings.find(key);
    return it != settings.end() && it->is_number() ? it->get<double>() : fallback;
}

#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
constexpr bool kMeasuresAtLoad = false;  // phones play what the export measured (convert_audio)
#else
constexpr bool kMeasuresAtLoad = true;
#endif

void write_le16(std::vector<std::uint8_t>& b, std::uint16_t v) {
    b.push_back(std::uint8_t(v & 0xff));
    b.push_back(std::uint8_t(v >> 8));
}
void write_le32(std::vector<std::uint8_t>& b, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) b.push_back(std::uint8_t((v >> (8 * i)) & 0xff));
}

// ---- adaptive music (MusicPlayer components): the game's side of one player -------------------------------------------------------
constexpr std::size_t kMusicCacheBytes =
    std::size_t(128) << 20;  // sources nobody plays are dropped above this, least recently used first

// A song being rendered or read. With a device it runs as a job (fa::jobs); the null device (tests, headless) and the web run it
// right in the call, so a headless run is deterministic and has the music from the frame it asked.
struct MusicLoad {
    std::string key, path, note;
    MusicMode mode = MusicMode::Live;
    MusicStemPlan plan;
    jobs::Handle job;
    std::atomic<bool> done{false};
    std::shared_ptr<MusicSource> source;
    std::string error;
    LoadTrace::Owner owner = LoadTrace::current_owner();  // the engine that asked: its load trace gets the reads
    void run() {
        LoadTrace::ReadingFor reading(owner);  // on the job's thread too (fa/core/load_trace.h)
        auto r = music_load_source(path, mode, plan, &note);
        if (r)
            source = std::move(*r);
        else
            error = r.error().to_string();
        // Release: `source`, `error` and `note` are written before the game thread sees done (acquire in music_poll).
        done.store(true, std::memory_order_release);
    }
};

// A source the mixer may read because a command named it: kept alive until the mixer's state shows it applied that command
// and no playhead or pending change reads the source any more.
struct HeldSource {
    std::shared_ptr<const MusicSource> src;
    std::uint64_t seq = 0;
};

struct MusicRt {
    Entity e;
    std::string id;
    const World* world = nullptr;
    std::unique_ptr<MusicChannel> ch;  // the transport in the mixer (null when every channel is taken)
    std::vector<HeldSource> held;
    std::uint64_t lastSeq = 0;                // the last command sent to the channel
    std::string song;                         // the song asked for (normalized path; "" = none)
    std::shared_ptr<const MusicSource> src;   // its source (null while it loads, or when it failed)
    std::shared_ptr<const MusicSource> sent;  // the source the transport was last given
    std::string waitKey;                      // the load src is waiting for
    std::string error;                        // why the song could not play
    std::string busName = "music";
    int bus = BusMusic;
    float volume = -1.0f, intensity = -1.0f;
    bool loop = true, playing = false, stopIssued = false, first = true;
    float layerFade = -1.0f, layerRange = -1.0f;
    bool resendLoop = false;  // a dropped set_loop: send it again whatever the component says
    struct Entry {            // how the source that arrives enters the transport
        bool set = false, hard = false;
        bool begin = false;  // crossfadeTo: the other song starts at its beginning, not at the component's startSection
        double startSeconds =
            0.0;  // > 0: starts this far into the song (music.play's startSeconds); wins over a section
        std::string section;
        std::optional<MusicQuantize> quantize;
        float bars = -1.0f;
        bool lenient = false;  // a reload or a device change: a section the new source lacks starts it at the beginning
    } entry;
    std::uint64_t seen = 0;
    bool announcedReady = false;
    bool reload = false;                   // its song changed on disk: fetch it again and crossfade to it
    std::uint64_t epoch = 0;               // the Impl::musicEpoch its mode was resolved at
    MusicMode resolved = MusicMode::Live;  // the mode of the source it asked for
};

// What the game reads of a player's transport: the mixer's latest copy once it has applied the last command sent to it
// (`fresh`); before that, what that command will make of it.
struct MusicView {
    bool fresh = true, playing = false, ended = false, active = false;
    const MusicSource* src = nullptr;
    const MusicTransportState* state = nullptr;  // the mixer's copy (null without a channel)
};

struct CachedSong {
    std::shared_ptr<const MusicSource> src;
    std::uint64_t lastUse = 0;
};

}  // namespace

struct Audio::Impl {
    // The voice taps (set_voice_tap): kMaxVoiceTaps of them, made the first time a voice is tapped (no cost for a game that taps
    // nothing) and handed to the mixer with that command. Declared before the mixer, so they outlive it. Read under apiMu.
    std::unique_ptr<VoiceTap[]> taps;
    Mixer mixer;

    // ---- the game side (every field below): touched only under apiMu, by the game thread or whoever calls the API
    // Recursive: a public call may call another one (update() calls stop(), play_music() ...). The callback never takes it.
    std::recursive_mutex apiMu;
    int depth = 0;  // nesting of public calls: the outermost one commits what they sent (flush())
    std::uint64_t batchSeq = 0, curBatch = 0, cmdSeq = 0;
    std::deque<Cmd*> staged;  // sent with a device and not in the mixer's ring yet (kMaxStaged); see stage_*()
    // What waits in `staged`, kept by stage_push/stage_pop/stage_erase so a full queue of Keep commands (a long stall) is
    // never walked to find out that it holds nothing to drop, coalesce or take back.
    std::size_t stagedDroppable = 0, stagedLossy = 0, stagedPlays = 0;
    std::map<std::uint64_t, std::size_t> stagedKeys;  // coalesceKey -> how many wait
    std::vector<VoiceId>
        pendingEnds;  // voices the mixer ended (or plays that never reached it): process_ends() forgets them
    std::uint64_t commandsDropped = 0, settingsDropped = 0, voicesStolen = 0, voicesRejected = 0;
    std::uint64_t commandsCoalesced = 0;
    bool dropWarned = false, keepWarned = false;
    // Settings a drop left out of step with the mixer: resync_dropped() sends their current state again.
    std::set<VoiceId> resyncVoices;
    std::set<std::string> resyncBuses;  // by name: a bus table swap while the queue is stalled moves the indexes
    bool resyncMusic = false;
    std::set<std::string> rejectWarned;  // clips whose play a full mixer refused (warned once each; at most 256 names)

    bool inited = false;
    bool device = false;  // a device's callback mixes (on another thread, or on the web's main thread between frames)
    bool autoAdvance = false;  // device requested but unavailable -> run as null device driven by update()
    bool manual = false;       // a test drives the mixer as a device (AudioTestAccess::use_manual_device)
    bool web = false;
    bool streamLogged = false;
    std::atomic<bool> streamService{
        true};  // the clip decode jobs and the music service refill the streams (tests switch it off)
    int deviceRate = kRate;
    int deviceChannels = 2;

    std::map<std::string, std::shared_ptr<const Clip>> clips;
    std::map<std::string, std::vector<std::string>>
        untraced;  // adopt_clip: the files of a clip not used yet (load trace)
    std::set<std::string> failedLogged;

    std::map<VoiceId, GameVoice> voices;  // by id: ids only grow, so this is also the order they started in
    VoiceId nextVoice = 1;
    std::vector<GameBus> bus;    // the bus table (see kMasterBus), as the mixer's MixTable has it
    std::vector<VoiceId> ended;  // voices with notify that ended (take_ended_voices)
    // Which voice has each tap (0: free) and the generation it got it under: each new owner of a tap gets the next one, so a
    // read never takes the samples of the owner before (the mixer re-stamps the tap when it applies the change).
    struct TapUse {
        VoiceId voice = 0;
        std::uint32_t gen = 0;
    };
    std::array<TapUse, audio_detail::kMaxVoiceTaps> tapUse{};
    AudioSnapshots snapshots;
    std::string snapshotName;
    VoiceId musicVoice = 0;
    std::string musicPath;
    float layerVolume = 0.6f;   // the `volume` musicLayers got: a layer plays at layerVolume * its level
    bool musicPersist = false;  // the music (or its layers) survives scene loads
    struct Layer {
        std::string name;
        VoiceId voice = 0;
        float level = 1.0f;
    };
    std::vector<Layer> layers;  // audio.musicLayers: voices that started on the same sample

    bool paused = false;  // set_paused: the mix is silent and no voice advances
    bool recording = false;
    std::vector<float> rec;
    int recRate = kRate;
    bool recWarned = false, recLostWarned = false;
    std::shared_ptr<SampleRing> recRing;  // what the mixer writes the output into while recording

    float lastPeak = 0.0f;  // the null device's last advance
    double carry = 0.0;
    std::vector<float> nullBuf;
    std::vector<jobs::Handle> jobsInFlight;  // stream refills and song loads: shutdown() waits for them

    // gameplay-side state
    const World* lastWorld = nullptr;
    std::map<std::uint64_t, EntityAudio> ents;
    std::vector<SpatialShot> shots;  // sounds from Audio::play_at that doppler or occlusion follow
    AudioOcclusionProbe occlusionProbe;
    int rayBudget = kAudioOcclusionRaysPerFrame;  // rays left for this frame (update() refills it when it is done)
    int rayReserved = 0;                    // of those, the ones plan_occlusion_rays() granted to sounds not yet served
    std::vector<OcclusionTrack*> rayPlan;   // scratch of plan_occlusion_rays()
    bool shotCapWarned = false;             // the 256-sounds limit of `shots` has been said once
    Vec3 lastListenerPos{}, listenerVel{};  // the listener's position at the last update() and its velocity
    HrtfWarned hrtfWarned;                  // the headRadius and speedOfSound the clamp warning was last given for
    bool haveLastListener = false;
    std::map<std::uint64_t, EntityVideo> videos;
    std::vector<float> videoScratch;
    std::uint64_t stamp = 0;
    std::string sceneMusic;
    float sceneMusicVolume = -1.0f;

    // adaptive music (MusicPlayer components)
    std::map<std::uint64_t, std::unique_ptr<MusicRt>> musicEnts;
    std::vector<std::unique_ptr<MusicRt>>
        musicOrphans;  // players whose entity is gone: they fade out (or a new player adopts them)
    std::map<std::string, CachedSong> musicCache;  // by "song|mode"
    std::uint64_t musicUse = 0;                    // the clock of the cache's least-recently-used order
    std::size_t musicCacheBudget = kMusicCacheBytes;
    // Every underrun of every streamed stem the cache ever took, also of a source that left the cache (invalidated, evicted) and still plays.
    std::shared_ptr<audio_detail::MusicTally> musicTally = std::make_shared<audio_detail::MusicTally>();
    // Sources music_invalidate took out of the cache while a player or the mixer still held them: their memory stays until they let go.
    std::vector<std::weak_ptr<const MusicSource>> musicDeparted;
    std::map<std::string, std::shared_ptr<MusicLoad>> musicLoads;
    std::map<std::string, std::string> musicErrors;  // why a load failed, by key
    MusicDeviceProfile musicDevice;
    std::uint64_t musicEpoch = 1;  // raised when the device profile changes (players re-resolve `auto`)
    bool channelWarned = false;

    // ---- steps played again (Audio::restore, set_replaying)
    bool replaying = false;
    std::map<VoiceId, VoiceId> alias;  // the id a restored script holds -> the voice that plays it now
    std::vector<VoiceId> parked;  // loops started after the restored capture: stopped unless the replay starts them
    // The one-shots the last steps started (mark_step), and those of them a replay has yet to ask for again.
    struct StepShot {
        std::uint64_t step = 0;
        std::string path, source;
        VoiceId voice = 0;
    };
    static constexpr std::uint64_t kStepShotsKept = 64;  // steps; more than any rollback takes back
    static constexpr std::size_t kMaxStepShots = 512;
    static constexpr float kUndoneFadeSeconds = 0.05f;
    bool stepMarked = false;
    std::uint64_t step = 0;
    std::deque<StepShot> stepShots;
    std::vector<StepShot> redo;

    MusicRt* music_find(const World& world, Entity e);
    MusicRt& music_get(World& world, Entity e);
    void music_request(MusicRt& rt, const MusicPlayer& mp);
    void music_poll();
    void music_trim(const std::string& keepKey);
    void music_drive(World& world, Entity e, MusicPlayer& mp, MusicRt& rt);
    bool music_hand_over(MusicRt& rt, MusicPlayer& mp, std::string* refusal = nullptr);
    MusicChange music_predict(MusicRt& rt, MusicQuantize q);
    void music_update(World& world);
    void music_resync();
    void music_resolve(MusicRt& rt);
    void music_orphan(MusicRt* rt);
    void music_events(World* world, MusicRt& rt);
    void music_shutdown();
    void music_invalidate(const std::string& song);
    std::size_t music_resident_bytes();
    void make_channel(MusicRt& rt);
    void retire(std::unique_ptr<MusicRt> rt);
    MusicView view(MusicRt& rt);
    void chan_stop(MusicRt& rt, MusicQuantize q, float fade);

    // play log (game thread)
    const World* clockWorld = nullptr;
    std::deque<AudioEvent> playLog;
    std::uint64_t playSeq = 0;
    std::uint64_t playDropped = 0;

    Impl() {
        reset_bus_table();
        // Made once: on the null device the mixing thread is the game's, and voices ending mid-game cost no allocation.
        pendingEnds.reserve(kMaxVoices * 4);
        ended.reserve(kMaxEnded);
    }
    // ---------------------------------------------------------------------------------------------------- on demand
    // Audio::set_on_demand(): the output device is opened by the first sound and closed after a silence, both by a thread
    // of its own (opening takes tens of ms, and on Windows the thread that opens has to be the one that closes). From the
    // moment a sound asks for it `device` is true, so commands are staged exactly as with an open device, and the mixer
    // is not armed until the device runs: nothing advances, and the first sound starts at its first sample.
    struct OnDemand {
        double idleSeconds = 0.0;   // 0: off
        double retrySeconds = 5.0;  // after a failed open, the least time before a new sound tries again
        std::mutex mu;              // guards request and stop
        std::condition_variable cv;
        bool request = false, stop = false;
        bool asked = false;  // under apiMu: a try after a failure is on its way
        std::thread thread;
        std::function<bool(int&, int&)> open;  // tests only; empty: sokol_audio
        std::function<void()> close;
    } demand;
    bool held = false;        // hold_device()
    bool openFailed = false;  // on demand: the last open failed (the null device runs until one opens)
    std::chrono::steady_clock::time_point failedAt{};  // when it did

    bool wants_sound() const {
        if (recording) return true;
        if (paused) return false;
        return std::any_of(voices.begin(), voices.end(), [](const auto& v) {
            // (a voice the game feeds is silent once it has played what it was given; the mixer keeps one frame)
            return !v.second.stopped && (!v.second.pcm || v.second.pcm->queued() > 2.5);
        });
    }

    // Under apiMu: what the null device has recorded stays at its rate.
    bool null_recording() {
        if (!autoAdvance || !recording) return false;
        drain_recorder();
        return !rec.empty();
    }

    // Under apiMu: from here on the commands are staged for a device, which mixes once it is armed.
    void leave_null_device() {
        autoAdvance = false;
        mixer.armed.store(false, std::memory_order_release);
        mixer.set_sync_fill(false);
        device = true;
        streamLogged = false;
    }

    // Under apiMu. Asks the thread for the device; returns at once. After an open that failed only a new sound asks again,
    // some seconds later at the soonest, and the null device goes on playing meanwhile: a machine without an output keeps
    // its voices and its music moving.
    void want_device(bool newSound = false) {
        if (demand.idleSeconds <= 0.0 || !inited || device || manual || web || (autoAdvance && !openFailed)) return;
        if (openFailed) {
            const std::chrono::duration<double> since = std::chrono::steady_clock::now() - failedAt;
            if (!newSound || demand.asked || since.count() < demand.retrySeconds || null_recording()) return;
            demand.asked = true;
        } else {
            leave_null_device();
        }
        {
            std::lock_guard<std::mutex> lk(demand.mu);
            demand.request = true;
        }
        demand.cv.notify_all();
        if (!demand.thread.joinable()) demand.thread = std::thread([this] { device_thread(); });
    }

    void device_thread() {
        std::unique_lock<std::mutex> lk(demand.mu);
        for (;;) {
            demand.cv.wait(lk, [this] { return demand.request || demand.stop; });
            if (demand.stop) return;
            demand.request = false;
            lk.unlock();
            run_device();
            lk.lock();
        }
    }

    bool device_stop_asked(std::chrono::duration<double> wait) {
        std::unique_lock<std::mutex> lk(demand.mu);
        return demand.cv.wait_for(lk, wait, [this] { return demand.stop; });
    }

    // One open device, from opening it to closing it (the device thread).
    void run_device() {
        const auto before = std::chrono::steady_clock::now();
        int rate = 0, channels = 0;
        const bool opened = demand.open ? demand.open(rate, channels) : open_sokol(rate, channels);
        bool refused = false;
        {
            Call call(*this);
            demand.asked = false;
            if (!opened) {
                if (!openFailed)
                    FA_WARN("audio", "no audio output device available; running with a silent null device until one "
                                     "opens (it is tried again at the next sound)");
                failedAt = std::chrono::steady_clock::now();
                if (openFailed) return;  // a new try: the null device never stopped
                openFailed = true;
                autoAdvance = true;
                device = false;
                mixer.set_sync_fill(true);
                settle();
                return;
            }
            refused = openFailed && null_recording();  // it began while the device was opening
            if (refused) failedAt = std::chrono::steady_clock::now();
        }
        if (refused) {
            if (demand.close)
                demand.close();
            else
                close_sokol();
            return;
        }
        {
            Call call(*this);
            if (openFailed) leave_null_device();
            openFailed = false;
            const int before_rate = deviceRate;
            deviceRate = std::max(rate, 8000);
            deviceChannels = std::max(channels, 1);
            mixer.set_device_rate(deviceRate);
            // What was made for the rate the device was expected to have: a recording asked for before it opened, and
            // the reverbs.
            if (recording) recRate = deviceRate;
            if (deviceRate != before_rate) remake_reverbs();
            mixer.armed.store(true, std::memory_order_release);
            const std::chrono::duration<double, std::milli> took = std::chrono::steady_clock::now() - before;
            FA_INFO("audio", "output device open: {} Hz, {} channels (opened in {:.0f} ms)", deviceRate, deviceChannels,
                    took.count());
        }
        start_music_service();
        const std::chrono::duration<double> tick(std::min(demand.idleSeconds / 4.0, 0.5));
        auto soundAt = std::chrono::steady_clock::now();
        while (!device_stop_asked(tick)) {
            Call call(*this);
            pump();
            const auto now = std::chrono::steady_clock::now();
            if (held || wants_sound()) soundAt = now;
            if (std::chrono::duration<double>(now - soundAt).count() < demand.idleSeconds) continue;
            mixer.armed.store(false, std::memory_order_release);
            break;
        }
        stop_music_service(false);
        if (demand.close)
            demand.close();
        else
            close_sokol();
        bool stopping = false;
        {
            std::lock_guard<std::mutex> lk(demand.mu);
            stopping = demand.stop;
        }
        Call call(*this);
        device = false;
        mixer.armed.store(false, std::memory_order_release);
        mixer.set_sync_fill(true);
        settle();
        if (!stopping && (held || wants_sound())) want_device();  // a sound came while it was closing
    }

    bool open_sokol(int& rate, int& channels) {
#if defined(__EMSCRIPTEN__)
        (void)rate, (void)channels;
        return false;
#else
        saudio_desc desc{};
        desc.sample_rate = kRate;
        desc.num_channels = 2;
        desc.stream_userdata_cb = &Impl::stream_cb;
        desc.user_data = this;
        saudio_setup(&desc);
        if (!saudio_isvalid()) {
            saudio_shutdown();
            return false;
        }
        rate = saudio_sample_rate();
        channels = saudio_channels();
        return true;
#endif
    }
    static void close_sokol() {
#if !defined(__EMSCRIPTEN__)
        saudio_shutdown();
#endif
    }

    // Not under apiMu (the thread takes it). The device is closed when this returns.
    void stop_device_thread() {
        if (!demand.thread.joinable()) return;
        {
            std::lock_guard<std::mutex> lk(demand.mu);
            demand.stop = true;
        }
        demand.cv.notify_all();
        demand.thread.join();
        {
            std::lock_guard<std::mutex> lk(demand.mu);
            demand.stop = false;
            demand.request = false;
        }
        Call call(*this);
        if (!device) return;  // (still true when it was asked for and never opened)
        device = false;
        mixer.set_sync_fill(true);
        settle();
    }

    ~Impl() {
        stop_device_thread();
        stop_music_service();
        // shutdown() settled the mixer; whatever is left was never sent to it or has come back.
        for (Cmd* c : staged) delete c;
        Cmd* const* c = nullptr;
        while ((c = mixer.commands.front()) != nullptr) {
            delete *c;
            mixer.commands.pop();
        }
        Ret r;
        while (mixer.returns.pop(r)) delete r.cmd;
    }

    // ---------------------------------------------------------------------------------------------------- the API lock
    // Every public call holds one: the lock, and on the way out of the outermost one the commit of what it sent (so the
    // commands of one call reach the mixer together and land in the same block).
    struct Call {
        Impl& im;
        explicit Call(Impl& i) : im(i) {
            im.apiMu.lock();
            if (im.depth++ == 0) im.curBatch = ++im.batchSeq;
        }
        ~Call() {
            if (--im.depth == 0) im.flush();
            im.apiMu.unlock();
        }
        Call(const Call&) = delete;
        Call& operator=(const Call&) = delete;
    };

    // ---------------------------------------------------------------------------------------------------- commands
    static Cmd* make(CmdKind kind, std::function<void(Mixer&, Cmd&)> run) {
        Cmd* c = new Cmd;
        c->kind = kind;
        c->run = std::move(run);
        return c;
    }

    // The staging queue and its counters (every change to `staged` goes through these).
    void stage_push(Cmd* c) {
        staged.push_back(c);
        if (c->kind == CmdKind::Droppable)
            ++stagedDroppable;
        else if (c->kind == CmdKind::Lossy)
            ++stagedLossy;
        if (c->play != 0) ++stagedPlays;
        if (c->coalesceKey != 0) ++stagedKeys[c->coalesceKey];
    }
    // `c` leaves the queue (not deleted): counted out.
    void stage_uncount(const Cmd* c) {
        if (c->kind == CmdKind::Droppable)
            --stagedDroppable;
        else if (c->kind == CmdKind::Lossy)
            --stagedLossy;
        if (c->play != 0) --stagedPlays;
        if (c->coalesceKey != 0) {
            const auto k = stagedKeys.find(c->coalesceKey);
            if (k != stagedKeys.end() && --k->second == 0) stagedKeys.erase(k);
        }
    }
    Cmd* stage_pop_front() {
        Cmd* c = staged.front();
        staged.pop_front();
        stage_uncount(c);
        return c;
    }
    void stage_erase(std::deque<Cmd*>::iterator it) {
        stage_uncount(*it);
        staged.erase(it);
    }

    // Sends a command; returns its sequence number. Without a device nothing else mixes, so it is applied right here; with
    // one it is staged and committed by the outermost call (flush). `c` belongs to the queue from here on.
    std::uint64_t send(Cmd* c) {
        const std::uint64_t seq = ++cmdSeq;
        c->seq = seq;
        c->batch = curBatch;
        if (!device) {
            drain_returns();
            if (!mixer.commands.push(c)) {  // cannot happen: the ring is emptied after every command here
                delete c;
                return seq;
            }
            mixer.commands.commit();
            mixer.apply_commands();
            drain_returns();
            return seq;
        }
        // A long stall: a Keep command that the new one makes useless is taken back instead of waiting with it.
        if (c->coalesceKey != 0 && staged.size() >= kCoalesceFrom && stagedKeys.count(c->coalesceKey) != 0) {
            for (auto it = staged.rbegin(); it != staged.rend(); ++it) {
                if ((*it)->coalesceKey != c->coalesceKey) continue;
                Cmd* useless = *it;
                stage_erase(std::next(it).base());
                delete useless;
                ++commandsCoalesced;
                break;
            }
        }
        stage_push(c);
        if (staged.size() > kMaxStaged) drop_one();
        return seq;
    }

    // The staging queue is full: the oldest play or voice setting goes, else the oldest bus or music setting. Keep commands
    // (stops, removals, starts of music, table swaps, the recorder) are never dropped. What a dropped setting set is marked
    // (resync_dropped() sends it again); a dropped play ends its voice.
    void drop_one() {
        auto oldest = [&](CmdKind k) {
            return std::find_if(staged.begin(), staged.end(), [&](const Cmd* c) { return c->kind == k; });
        };
        // The counters say what the queue holds, so a queue of Keep commands only is not walked.
        const bool lossy = stagedDroppable == 0;
        if (lossy && stagedLossy == 0) {
            if (staged.size() > kKeepWarnAt && !keepWarned) {
                keepWarned = true;
                FA_WARN("audio",
                        "the audio device takes no commands (its callback stalls): {} stops, removals and other "
                        "commands that must reach it are waiting, and they are all kept (more memory until the "
                        "device resumes)",
                        staged.size());
            }
            return;
        }
        const auto it = oldest(lossy ? CmdKind::Lossy : CmdKind::Droppable);
        if (it == staged.end()) return;  // the counters said one is staged; never dereference end() if they drift
        Cmd* c = *it;
        stage_erase(it);
        if (c->play) pendingEnds.push_back(c->play);  // the voice never starts: it ends on the game side
        switch (c->sync) {
            case SyncTarget::Voice: resyncVoices.insert(c->syncId); break;
            case SyncTarget::Bus:
                if (c->syncId == kSyncAllBuses) {
                    for (const GameBus& g : bus) resyncBuses.insert(g.name);
                } else {
                    resyncBuses.insert(c->syncName);
                }
                break;
            case SyncTarget::Music: resyncMusic = true; break;
            case SyncTarget::None: break;
        }
        delete c;
        if (lossy)
            ++settingsDropped;
        else
            ++commandsDropped;
        if (!dropWarned) {
            dropWarned = true;
            FA_WARN("audio",
                    "the audio device takes no commands (its callback stalls): more than {} wait, so the oldest plays "
                    "and settings are dropped (stats(): commandsDropped, settingsDropped)",
                    kMaxStaged);
        }
    }

    // The commands a stall dropped left voices and buses out of step with their mirror (the game thinks the volume is 0.3,
    // the mixer still has the one before): once the queue has emptied they are sent again from the mirror, in one call of
    // their own. Music players do the same in music_update (resyncMusic).
    void resync_dropped() {
        if (staged.size() > kResyncBelow || (resyncVoices.empty() && resyncBuses.empty())) return;
        curBatch = ++batchSeq;
        std::set<VoiceId> vs;
        vs.swap(resyncVoices);
        std::set<std::string> bs;
        bs.swap(resyncBuses);
        for (VoiceId id : vs)
            if (GameVoice* gv = live_voice(id)) send_voice_state(id, *gv);
        for (const std::string& name : bs) {
            const int b = fx_index(name);  // a bus a table swap removed has nothing to send
            if (b >= 0) send_bus_state(b);
        }
    }

    // Hands the staged commands to the mixer, whole calls at a time while they fit (a call bigger than the ring goes in
    // parts, each when the ring is empty), then takes back what the mixer is done with.
    void flush() {
        if (device) {
            resync_dropped();
            bool any = false;
            while (!staged.empty()) {
                const std::uint64_t b = staged.front()->batch;
                std::size_t n = 0;
                while (n < staged.size() && staged[n]->batch == b) ++n;
                const std::size_t room = mixer.commands.free_space();
                if (n > room && room < mixer.commands.capacity()) break;
                const std::size_t take = std::min(n, room);
                for (std::size_t i = 0; i < take; ++i) mixer.commands.push(stage_pop_front());
                any = any || take > 0;
                if (take < n || take == 0) break;
            }
            if (any) mixer.commands.commit();
            service_streams();
        }
        drain_returns();
        process_ends();
    }

    // Takes back the commands the mixer applied (and frees them with what they carry) and the voices that ended.
    void drain_returns() {
        Ret r;
        while (mixer.returns.pop(r)) {
            if (r.kind == Ret::Ended) {
                pendingEnds.push_back(r.voice);
                continue;
            }
            delete r.cmd;
        }
    }

    // The only place voices leave the mirror (never while something iterates it).
    void process_ends() {
        for (VoiceId id : pendingEnds) {
            auto it = voices.find(id);
            if (it == voices.end()) continue;
            if (!it->second.stopped && it->second.notify) note_ended(id);
            if (id == musicVoice) musicVoice = 0;
            release_tap(id);
            voices.erase(it);
        }
        pendingEnds.clear();
    }

    // The voice an id stands for: restore() may have had to start a loop again under a new one.
    VoiceId resolve(VoiceId id) const {
        if (alias.empty()) return id;
        const auto it = alias.find(id);
        return it == alias.end() ? id : it->second;
    }

    void note_ended(VoiceId id) {
        for (const auto& [old, now] : alias)
            if (now == id) id = old;
        if (ended.size() >= kMaxEnded) ended.erase(ended.begin());
        ended.push_back(id);
    }

    // What the mixer said since the last call, before a query reads the mirror.
    void sync_in() {
        drain_returns();
        process_ends();
    }

    // Commits, refills the streams and drains the recorder: what a frame does with a device (update(), service()).
    void pump() {
        flush();
        drain_recorder();
        // Acquire pairs with the callback's release on `callbacks`: the first callback's size is visible.
        if (device && !streamLogged && mixer.callbacks.load(std::memory_order_acquire) > 0) {
            streamLogged = true;
            FA_INFO("audio", "stream running: first callback of {} frames, {} channels",
                    mixer.firstCallbackFrames.load(std::memory_order_relaxed),
                    mixer.firstCallbackChannels.load(std::memory_order_relaxed));
        }
    }

    // Nothing mixes any more (shutdown): runs every command still staged or in the ring.
    void settle() {
        for (int guard = 0; guard < 1 << 20 && (!staged.empty() || !mixer.commands.empty()); ++guard) {
            while (!staged.empty() && mixer.commands.free_space() > 0) mixer.commands.push(stage_pop_front());
            mixer.commands.commit();
            mixer.apply_commands();
            drain_returns();
        }
        drain_returns();
    }

    // ---------------------------------------------------------------------------------------------------- buses
    // The built-in buses alone, all neutral.
    void reset_bus_table() {
        bus.clear();
        bus.resize(std::size_t(kFirstProjectBus));
        for (int i = 0; i < BusBuiltin; ++i) bus[std::size_t(i)].name = kBusNames[i];
        bus[std::size_t(kMasterBus)].name = "master";
    }
    // The index of a bus by name (master included); -1 for an unknown name.
    int fx_index(std::string_view name) const {
        for (std::size_t i = 0; i < bus.size(); ++i)
            if (bus[i].name == name) return int(i);
        return -1;
    }
    // The buses a voice can play on (not the master).
    int bus_index(std::string_view name) const {
        const int b = fx_index(name);
        return b == kMasterBus ? -1 : b;
    }
    std::vector<std::string> bus_names_locked(bool withMaster) const {
        std::vector<std::string> names;
        for (std::size_t i = 0; i < bus.size(); ++i)
            if (withMaster || int(i) != kMasterBus) names.push_back(bus[i].name);
        return names;
    }
    float lowpass_top() const { return std::min(audio_detail::kLowpassOpen, 0.49f * float(deviceRate)); }
    Json bus_state_json(const GameBus& fx) const;

    // A bus command: runs on the mixer's bus `b` (the table at the time it is applied is the one it was sent for: a table
    // swap is a command too, in the same order).
    template <class F>
    void bus_cmd(int b, CmdKind kind, F fn) {
        Cmd* c = make(kind, [b, fn](Mixer& m, Cmd& cmd) {
            if (b >= 0 && std::size_t(b) < m.table->bus.size()) fn(m, m.table->bus[std::size_t(b)].rt, cmd);
        });
        c->sync = SyncTarget::Bus;
        c->syncName = b >= 0 && std::size_t(b) < bus.size() ? bus[std::size_t(b)].name : std::string();
        send(c);
    }
    // The bus gets the reverb it needs the first time one is switched on (made here: the mixer allocates nothing).
    void give_reverb(int b) {
        GameBus& g = bus[std::size_t(b)];
        if (g.rvMade) return;
        g.rvMade = true;
        Cmd* c = make(CmdKind::Keep, [b](Mixer& m, Cmd& cmd) {
            if (b < 0 || std::size_t(b) >= m.table->bus.size()) return;
            BusRuntime& rt = m.table->bus[std::size_t(b)].rt;
            if (!rt.rv) rt.rv = std::move(cmd.reverb);  // a move; one it has already goes back with the command
        });
        c->reverb = std::make_unique<audio_detail::Reverb>(float(deviceRate));
        send(c);
    }
    // The reverbs again, for the device's rate (their delay lines are sized by it).
    void remake_reverbs() {
        for (int b = 0; b < int(bus.size()); ++b) {
            if (!bus[std::size_t(b)].rvMade) continue;
            Cmd* c = make(CmdKind::Keep, [b](Mixer& m, Cmd& cmd) {
                if (std::size_t(b) >= m.table->bus.size()) return;
                m.table->bus[std::size_t(b)].rt.rv.swap(cmd.reverb);  // the old one goes back with the command
            });
            c->reverb = std::make_unique<audio_detail::Reverb>(float(deviceRate));
            send(c);
        }
    }
    void send_lowpass(int b, float hz, float fade) {
        GameBus& g = bus[std::size_t(b)];
        g.lpHz = hz <= 0.0f ? 0.0f : clamp(hz, 20.0f, lowpass_top());
        bus_cmd(b, CmdKind::Lossy, [hz, fade](Mixer& m, BusRuntime& rt, Cmd&) { m.set_lowpass(rt, hz, fade); });
    }
    void send_reverb(int b, float mix, float fade) {
        bus[std::size_t(b)].reverb = std::max(mix, 0.0f);
        if (mix > 0.0f) give_reverb(b);
        bus_cmd(b, CmdKind::Lossy, [mix, fade](Mixer& m, BusRuntime& rt, Cmd&) {
            std::unique_ptr<audio_detail::Reverb> none;  // the reverb came with give_reverb()
            m.set_reverb(rt, mix, fade, none);
        });
    }
    void send_duck(int b, int by, const DuckSettings& duck) {
        GameBus& g = bus[std::size_t(b)];
        g.duckBy = by;
        g.duck = by < 0 ? DuckSettings{} : duck;
        const float amount = duck.amount, attack = duck.attack, release = duck.release;
        bus_cmd(b, CmdKind::Lossy, [by, amount, attack, release](Mixer& m, BusRuntime& rt, Cmd&) {
            m.set_duck(rt, by, amount, attack, release);
        });
    }

    // ---------------------------------------------------------------------------------------------------- play log
    void log_play(std::string_view path, const PlayParams& p, bool music, std::string_view source, bool ok,
                  std::string_view layer = {}, VoiceId voice = 0) {
        if (replaying) return;  // logged when the step ran the first time
        AudioEvent ev;
        ev.voice = voice;
        ev.seq = ++playSeq;
        if (const World* w = clockWorld ? clockWorld : lastWorld) {
            ev.frame = w->frame();
            ev.time = w->time();
        }
        ev.path = fs::normalize(path);
        ev.volume = p.volume;
        ev.pitch = p.pitch;
        ev.pan = p.pan;
        ev.bus = bus_index(p.bus) < 0 ? std::string(kBusNames[BusSfx]) : p.bus;
        ev.loop = p.loop;
        ev.music = music;
        ev.source = std::string(source);
        ev.layer = std::string(layer);
        ev.ok = ok;
        push_log(std::move(ev));
    }
    void push_log(AudioEvent ev) {
        playLog.push_back(std::move(ev));
        if (playLog.size() > kMaxPlayLog) {
            playLog.pop_front();
            ++playDropped;
        }
    }

    // ---------------------------------------------------------------------------------------------------- voices
    // How loud a voice is for voice stealing: its own volume, its clip's normalization and its bus chain's volumes and
    // snapshot scales (the targets the game set; the master is the same for every voice). A voice fading out to its end
    // counts as silent.
    float loudness(const GameVoice& v) const {
        if (v.fadingOut) return 0.0f;
        float g = v.volume * (v.clip ? v.clip->gain : 1.0f);
        int b = v.bus;
        for (std::size_t n = 0; b >= 0 && b != kMasterBus && std::size_t(b) < bus.size() && n < bus.size(); ++n) {
            g *= bus[std::size_t(b)].vol * bus[std::size_t(b)].snap;
            b = bus[std::size_t(b)].parent;
        }
        return g;
    }

    // Voice stealing (docs/sound/SOUND_MIXER.md, "Voice stealing"). With every voice taken, the new voice replaces the voice with the
    // lowest priority, the quietest of those (ties: the one started first), when it has a higher priority, or the same
    // priority and is louder; otherwise the new one is refused. Age never decides. True when there is room now.
    bool make_room(int priority, float loud) {
        std::size_t live = 0;
        for (const auto& [id, v] : voices)
            if (!v.stopped) ++live;
        if (live < kMaxVoices) return true;
        VoiceId victim = 0;
        int vp = 0;
        float vl = 0.0f;
        for (const auto& [id, v] : voices) {
            if (v.stopped) continue;
            const float l = loudness(v);
            if (victim == 0 || v.priority < vp || (v.priority == vp && l < vl)) {
                victim = id;
                vp = v.priority;
                vl = l;
            }
        }
        if (victim == 0) return true;
        if (priority > vp || (priority == vp && loud > vl)) {
            hard_stop(victim, true);
            ++voicesStolen;
            return true;
        }
        ++voicesRejected;
        return false;
    }

    VoiceId next_id() {
        for (;;) {
            const VoiceId id = nextVoice++;
            if (nextVoice == 0) nextVoice = 1;
            if (id != 0 && voices.find(id) == voices.end()) return id;
        }
    }

    // Takes a new voice into the mirror and fills the mixer's copy of it; 0 when the pool refuses it (`*rejected` set). The
    // caller sends the play.
    VoiceId new_voice(GameVoice gv, const PlayParams& p, MixVoice& mv, bool* rejected) {
        want_device(true);
        int b = bus_index(p.bus);
        if (b < 0) {
            FA_ERROR("audio", "Unknown audio bus '{}'. {} (using 'sfx')", p.bus,
                     did_you_mean(p.bus, bus_names_locked(false)));
            b = BusSfx;
        }
        gv.bus = b;
        gv.volume = std::max(p.volume, 0.0f);
        gv.pitch = std::max(p.pitch, 0.001f);
        gv.pan = clamp(p.pan, -1.0f, 1.0f);
        gv.loop = p.loop;
        gv.notify = p.notifyEnd;
        if (!make_room(gv.priority, loudness(gv))) {
            if (rejected) *rejected = true;
            const std::string& key = gv.path;
            if (rejectWarned.size() < 256 && rejectWarned.insert(key).second)
                FA_WARN(
                    "audio",
                    "'{}' did not play: all {} voices play sounds of a higher priority, or as high and louder "
                    "(hint: PlayOptions.priority / AudioSource.priority 0..255, default 128; stats().voicesRejected)",
                    key, kMaxVoices);
            return 0;
        }
        const VoiceId id = next_id();
        mv = MixVoice{};
        mv.id = id;
        mv.clip = gv.pcm ? nullptr : gv.clip.get();
        mv.stream = gv.stream.get();
        mv.pcm = gv.pcm.get();
        mv.volume = gv.volume;
        mv.pitch = gv.pitch;
        mv.pan = gv.pan;
        mv.loop = gv.loop;
        mv.bus = gv.bus;
        mv.delay = long(std::clamp<std::int64_t>(p.delayFrames, 0, std::numeric_limits<std::int32_t>::max()));
        if (gv.pcm) mv.pos = double(gv.pcm->skip());
        voices.emplace(id, std::move(gv));
        return id;
    }

    // The command that starts it in the mixer (a fade-in of `fadeIn` seconds when > 0).
    void send_play(VoiceId id, const MixVoice& mv, float fadeIn, CmdKind kind) {
        Cmd* c = make(kind, [mv, fadeIn](Mixer& m, Cmd&) {
            MixVoice v = mv;
            if (fadeIn > 0.0f) {
                v.fade = 0.0f;
                m.start_fade(v, 1.0f, fadeIn, false);
            }
            if (!m.add_voice(v)) {  // every slot taken (the game side keeps at most kMaxVoices: only a bug gets here)
                m.returns.push(Ret{Ret::Ended, nullptr, v.id});
                m.returns.commit();
            }
        });
        c->play = id;
        send(c);
    }

    // Stops following a voice's place (a voice is followed by one shot at most).
    void drop_shot(VoiceId id) {
        for (auto it = shots.begin(); it != shots.end();) {
            if (it->voice != id) {
                ++it;
                continue;
            }
            drop_grant(it->occl);
            it = shots.erase(it);
        }
    }
    // Ends a voice now (stop(), stealing, a scene load). A play still staged is taken back instead of sent.
    void hard_stop(VoiceId id, bool noteEnd) {
        auto it = voices.find(id);
        if (it == voices.end() || it->second.stopped) return;
        GameVoice& gv = it->second;
        if (noteEnd && gv.notify) note_ended(id);
        gv.stopped = true;
        if (id == musicVoice) musicVoice = 0;
        release_tap(id);  // the command below (or the voice's end) leaves the mixer with no voice on it
        if (stagedPlays > 0) {
            for (auto s = staged.begin(); s != staged.end(); ++s) {
                if ((*s)->play != id) continue;
                Cmd* taken = *s;
                stage_erase(s);
                delete taken;
                pendingEnds.push_back(id);
                return;
            }
        }
        send(make(CmdKind::Keep, [id](Mixer& m, Cmd&) { m.end_voice(id); }));
    }

    // The tap of a voice that ends or is stopped is free again on the game side. The mixer needs no word: the voice leaves it
    // (and its tap with it) by the end or the stop already on its way, before any command that gives the tap to another voice.
    void release_tap(VoiceId id) {
        for (TapUse& t : tapUse)
            if (t.voice == id) t.voice = 0;
    }
    int tap_of(VoiceId id) const {
        for (std::size_t i = 0; i < tapUse.size(); ++i)
            if (tapUse[i].voice == id) return int(i);
        return -1;
    }

    // Fades a voice out over `seconds` and ends it there (0: at once).
    void fade_stop(VoiceId id, float seconds) {
        auto it = voices.find(id);
        if (it == voices.end() || it->second.stopped) return;
        if (seconds <= 0.0f) {
            hard_stop(id, false);
            return;
        }
        it->second.fadingOut = true;
        send(make(CmdKind::Keep, [id, seconds](Mixer& m, Cmd&) {
            if (MixVoice* v = m.find_voice(id)) m.start_fade(*v, 0.0f, seconds, true);
        }));
    }

    // A voice's volume, pitch and pan (an AudioSource every frame).
    // `lowpass`: the voice's own low-pass in Hz (0 = none; occlusion).
    // `ramp`: the volume and the low-pass move to the new values over a few ms, per frame in the mixer (a frame's step of occlusion is
    // 60 times a second, which would be heard as a buzz); false for what a voice starts with.
    void send_params(VoiceId id, float volume, float pitch, float pan, float lowpass, bool ramp = false) {
        volume = finite_or(volume, 0.0f);
        pitch = finite_or(pitch, 1.0f);
        pan = finite_or(pan, 0.0f);
        lowpass = finite_or(lowpass, 0.0f);
        Cmd* c = make(CmdKind::Droppable, [id, volume, pitch, pan, lowpass, ramp](Mixer& m, Cmd&) {
            if (MixVoice* v = m.find_voice(id)) {
                m.start_volume_ramp(*v, volume, ramp ? audio_detail::kVoiceParamRamp : 0.0f);
                v->pitch = pitch;
                v->pan = pan;
                m.set_voice_lowpass(*v, lowpass, ramp);
            }
        });
        c->sync = SyncTarget::Voice;
        c->syncId = id;
        send(c);
    }

    // What doppler and occlusion change on a sound played at a place: its pitch, its low-pass and the gain of a blocked path.
    // Not its `volume`, which stays the script's (set_voice_volume and its fade).
    void send_shaping(VoiceId id, float pitch, float lowpass, float occGain, bool ramp = false) {
        pitch = finite_or(pitch, 1.0f);
        lowpass = finite_or(lowpass, 0.0f);
        occGain = finite_or(occGain, 1.0f);
        Cmd* c = make(CmdKind::Droppable, [id, pitch, lowpass, occGain, ramp](Mixer& m, Cmd&) {
            if (MixVoice* v = m.find_voice(id)) {
                v->pitch = pitch;
                m.set_voice_occ_gain(*v, occGain, ramp);
                m.set_voice_lowpass(*v, lowpass, ramp);
            }
        });
        c->sync = SyncTarget::Voice;
        c->syncId = id;
        send(c);
    }

    // Which sounds get a ray this frame when there are fewer rays than sounds that want one: the ones never measured first, then the
    // ones whose answer is the oldest (so none waits for good, and a sound played at a place is not behind every source of the scene).
    // Only sounds that earlier frames saw (OcclusionTrack::known) are planned; a new one takes what the grants leave (rayReserved).
    // What decides it is the tracks' own state and the frame's dt: the same on every machine.
    void plan_occlusion_rays(float dt) {
        std::vector<OcclusionTrack*>& due = rayPlan;
        due.clear();
        rayReserved = 0;
        const auto look = [&](OcclusionTrack& t) {
            t.grant = false;
            if (t.known && (!t.measured || t.age + dt >= kAudioOcclusionRecheck)) due.push_back(&t);
        };
        for (auto& [key, ea] : ents) look(ea.occl);
        for (SpatialShot& sh : shots) look(sh.occl);
        if (!occlusionProbe) return;
        std::stable_sort(due.begin(), due.end(), [](const OcclusionTrack* a, const OcclusionTrack* b) {
            if (a->measured != b->measured) return !a->measured;
            return a->age > b->age;
        });
        const std::size_t rays = std::size_t(std::max(rayBudget, 0));
        for (std::size_t i = 0; i < due.size() && i < rays; ++i) due[i]->grant = true;
        rayReserved = int(std::min(due.size(), rays));
    }

    // A track that is thrown away or reset before its step gives back the ray the plan kept for it.
    void drop_grant(OcclusionTrack& t) {
        if (t.grant && rayReserved > 0) --rayReserved;
        t.grant = false;
    }

    // Where the head model places a voice (aim.on = false: the pan does).
    void send_hrtf(VoiceId id, const HrtfAim& aim) {
        Cmd* c = make(CmdKind::Droppable, [id, aim](Mixer& m, Cmd&) {
            if (MixVoice* v = m.find_voice(id)) m.set_voice_hrtf(*v, aim);
        });
        c->sync = SyncTarget::Voice;
        c->syncId = id;
        send(c);
    }

    // Everything the mirror knows of a voice's settings, at once and without a ramp (a dropped setting is sent again).
    void send_voice_state(VoiceId id, const GameVoice& gv) {
        const float volume = gv.volume, pitch = gv.pitch, pan = gv.pan, lowpass = gv.lowpass, occGain = gv.occGain;
        const HrtfAim aim = gv.hrtf;
        const int b = gv.bus;
        Cmd* c = make(CmdKind::Droppable, [id, volume, pitch, pan, lowpass, occGain, aim, b](Mixer& m, Cmd&) {
            MixVoice* v = m.find_voice(id);
            if (!v) return;
            m.start_volume_ramp(*v, volume, 0.0f);
            v->pitch = pitch;
            v->pan = pan;
            m.set_voice_occ_gain(*v, occGain, false);
            m.set_voice_lowpass(*v, lowpass);
            m.set_voice_hrtf(*v, aim);
            if (b >= 0 && std::size_t(b) < m.table->bus.size() && b != kMasterBus) v->bus = b;
        });
        c->sync = SyncTarget::Voice;
        c->syncId = id;
        send(c);
    }

    // The same for a bus: its volume, snapshot scale, low-pass, reverb and ducking as the mirror has them.
    void send_bus_state(int b) {
        const GameBus& g = bus[std::size_t(b)];
        const float vol = g.vol, snap = g.snap, lp = g.lpHz, rv = g.reverb, amount = g.duck.amount,
                    attack = g.duck.attack, release = g.duck.release;
        const int by = g.duckBy;
        bus_cmd(b, CmdKind::Lossy, [vol, snap, lp, rv, by, amount, attack, release](Mixer& m, BusRuntime& rt, Cmd&) {
            rt.vol.set(vol, m.ramp_frames(0.0f, true));
            rt.snap.set(snap, m.ramp_frames(0.0f, true));
            m.set_lowpass(rt, lp, 0.0f);
            std::unique_ptr<audio_detail::Reverb> none;  // the reverb came with give_reverb()
            m.set_reverb(rt, rv, 0.0f, none);
            m.set_duck(rt, by, amount, attack, release);
        });
    }

    // A live (non-stopped) voice of the mirror, or null.
    GameVoice* live_voice(VoiceId id) {
        auto it = voices.find(id);
        return it == voices.end() || it->second.stopped ? nullptr : &it->second;
    }

    // Stops every layer of the current layered music, fading out over `fade` seconds (0 = at once).
    void drop_layers(float fade) {
        for (const Layer& l : layers) fade_stop(l.voice, fade);
        layers.clear();
    }

    // ---------------------------------------------------------------------------------------------------- streams
    // A new voice's decoding ring on a streamed clip, with its first frames decoded (null + *err when it cannot be opened).
    // `startFrame` (44100 Hz frames of the clip) > 0 makes the ring begin there: its frame 0 is that frame of the clip.
    static std::shared_ptr<StreamRing> open_ring(const Clip& clip, bool loop, std::size_t frames, std::size_t* bytes,
                                                 std::string* err, std::uint64_t startFrame = 0) {
        auto decoder = audio_detail::open_decoder(clip.encoded->data(), clip.encoded->size(), clip.ext, err);
        if (!decoder) return nullptr;
        audio_detail::Resampler source(clip.encoded, std::move(decoder), loop);
        if (startFrame > 0) source.skip(startFrame);
        auto ring = std::make_shared<StreamRing>(std::move(source), frames);
        if (ring->claim()) {  // nobody else has it yet
            ring->fill(kStreamPrefill);
            *bytes = ring->resident_bytes();
            ring->unclaim();
        }
        return ring;
    }

    // With a device: a decode job for every streamed voice that has room for at least kStreamRefill frames (the claim
    // keeps it to one producer at a time; a voice whose job still runs is skipped).
    void service_streams() {
        if (!device || !streamService) return;
        for (auto& [id, v] : voices) {
            if (v.stopped || !v.stream) continue;
            StreamRing& r = *v.stream;
            if (r.room() < kStreamRefill || !r.claim()) continue;
            std::shared_ptr<StreamRing> ring = v.stream;
            jobsInFlight.push_back(jobs::submit("audio.stream", [ring] {
                ring->fill(ring->room());
                ring->unclaim();
            }));
        }
        prune_jobs();
    }

    // ------------------------------------------------------------------------------------------------ the music service
    // Keeps the streamed stems' windows decoded ahead of every playhead on a thread of its own, so a game that stalls (a long scene load, a
    // breakpoint, a minimized window) does not silence the music. It reads what the mixer published for each stem (music_stream.h) and none
    // of the game's state, so it needs neither the API lock nor a call from the game. It runs only with a device thread: on the null device
    // and the web the mixer decodes what it needs itself.
    struct MusicService {
        std::mutex mu;  // guards the four below
        std::condition_variable cv;
        std::vector<std::weak_ptr<audio_detail::MusicStemStream>>
            streams;  // every streamed stem of every song the cache took
        bool stop = false;
        std::thread thread;
        std::mutex passMu;  // one pass at a time (the thread, or a test's hook)
        std::vector<std::shared_ptr<audio_detail::MusicStemStream>> scratch;
    } svc;

    // A song entered the cache: its streamed stems are the service's from now on (they stay while anything holds them).
    // Only with a device thread (the stems of a null device or the web are decoded by the mixer): otherwise nothing would ever prune the
    // list of expired streams. Every streamed stem counts its underruns in the tally of the Audio, wherever the song ends up.
    void music_register(const MusicSource& src) {
        std::lock_guard<std::mutex> lk(svc.mu);
        for (const MusicStem& s : src.stems) {
            if (!s.stream) continue;
            s.stream->set_tally(musicTally);
            if (!(device || demand.idleSeconds > 0.0) || web) continue;  // on demand: a device may come
            const std::weak_ptr<audio_detail::MusicStemStream> w = s.stream;
            const bool known = std::any_of(svc.streams.begin(), svc.streams.end(),
                                           [&](const auto& o) { return !o.owner_before(w) && !w.owner_before(o); });
            if (!known) svc.streams.push_back(w);
        }
    }

    // One pass over the streamed stems: true when a chunk is still missing somewhere. Takes no lock of the game's.
    bool music_service_pass() {
        if (!streamService.load(std::memory_order_relaxed)) return false;
        std::lock_guard<std::mutex> pass(svc.passMu);
        svc.scratch.clear();
        {
            std::lock_guard<std::mutex> lk(svc.mu);
            for (std::size_t i = 0; i < svc.streams.size();) {
                if (auto s = svc.streams[i].lock()) {
                    svc.scratch.push_back(std::move(s));
                    ++i;
                } else {
                    svc.streams[i] = svc.streams.back();  // gone: nobody plays it
                    svc.streams.pop_back();
                }
            }
        }
        const std::uint64_t seq = mixer.musicSeq.load(std::memory_order_relaxed);
        bool more = false;
        for (const auto& s : svc.scratch) s->tick(seq);
        // The urgent chunks of every stem first, then the rest of each window: one stem with a long way to fill does not keep the others waiting.
        for (const bool urgentOnly : {true, false})
            for (const auto& s : svc.scratch) more = s->service(seq, urgentOnly) || more;
        svc.scratch.clear();
        return more;
    }

    // The mode `asked` comes to for `song` with its stem plan. "auto" with stems that were rendered from another version of the song plays
    // it live, and says so once (until the stems are current again): a song edit is heard in a running game, as a live song's is.
    std::set<std::string> staleLogged;
    MusicMode music_mode_of(MusicMode asked, const std::string& song, const MusicStemPlan& plan,
                            std::string* why = nullptr) {
        const bool stale = asked == MusicMode::Auto && plan.stale && !plan.files.empty();
        if (!stale)
            staleLogged.erase(song);
        else if (staleLogged.insert(song).second)
            FA_WARN("audio",
                    "the stems of '{}' were rendered from an older version of the song; it plays live instead "
                    "(hint: run music.render on it to use the stems again)",
                    song);
        return music_resolve_mode(asked, musicDevice, !plan.files.empty(), why, plan.stale);
    }

    void start_music_service() {
#if !defined(__EMSCRIPTEN__)
        if (svc.thread.joinable()) return;
        {
            std::lock_guard<std::mutex> lk(svc.mu);
            svc.stop = false;
        }
        svc.thread = std::thread([this] {
            std::unique_lock<std::mutex> lk(svc.mu);
            while (!svc.stop) {
                lk.unlock();
                const bool more = music_service_pass();
                lk.lock();
                if (svc.stop) break;
                // Quick while a chunk is missing, slow when the windows are full: the look-ahead is seconds. On Windows a wait ends on
                // the system timer's tick (about 15 ms), so the 2 ms is "as soon as the timer allows" there: the look-ahead (2.2 s) and the
                // window (6 s) are far above that, and the game's own priming (prime) covers a jump.
                svc.cv.wait_for(lk, std::chrono::milliseconds(more ? 2 : 10), [this] { return svc.stop; });
            }
        });
#endif
    }

    // Waits for the thread to end (a pass that is decoding finishes its chunk first). `forget`: the streams too.
    void stop_music_service(bool forget = true) {
        if (!svc.thread.joinable()) return;
        {
            std::lock_guard<std::mutex> lk(svc.mu);
            svc.stop = true;
        }
        svc.cv.notify_all();
        svc.thread.join();
        std::lock_guard<std::mutex> lk(svc.mu);
        if (forget) svc.streams.clear();
    }

    void prune_jobs() {
        jobsInFlight.erase(
            std::remove_if(jobsInFlight.begin(), jobsInFlight.end(), [](const jobs::Handle& h) { return h.done(); }),
            jobsInFlight.end());
    }

    // ---------------------------------------------------------------------------------------------------- recorder
    void drain_recorder() {
        if (!recRing || !recording) return;
        const std::size_t limit = kMaxRecordFrames * 2;
        if (rec.size() < limit) recRing->drain(rec, limit - rec.size());
        if (rec.size() >= limit && recRing->waiting() > 0) {
            recRing->skip_all();
            if (!recWarned) {
                recWarned = true;
                FA_WARN("audio", "audio recording reached the 10 minute limit; further audio is not recorded");
            }
        }
        if (!recLostWarned && recRing->lost() > 0) {
            recLostWarned = true;
            FA_WARN("audio",
                    "audio recording lost {} samples: the game did not take the recorded audio for several seconds",
                    recRing->lost());
        }
    }
    // Points the mixer's recorder at `ring` (null: off). The ring it wrote before stays alive until the command is back.
    void send_rec(std::shared_ptr<SampleRing> ring) {
        SampleRing* p = ring.get();
        Cmd* c = make(CmdKind::Keep, [p](Mixer& m, Cmd&) { m.rec = p; });
        c->rec = std::move(ring);
        c->keep = recRing;
        send(c);
    }

    // ---------------------------------------------------------------------------------------------------- the null device
    void advance(double seconds) {
        if (seconds <= 0.0 || device) return;
        carry += seconds * kRate;
        long total = long(std::floor(carry));
        carry -= double(total);
        nullBuf.resize(std::size_t(kNullBlock) * 2);
        float peak = 0.0f;
        drain_returns();
        while (total > 0) {
            const int n = int(std::min<long>(total, kNullBlock));
            mixer.apply_commands();
            mixer.mix_block(nullBuf.data(), n);
            mixer.publish_music();
            peak = std::max(peak, mixer.block_peak());
            drain_returns();
            drain_recorder();
            total -= n;
        }
        lastPeak = peak;
        process_ends();
    }

    static void stream_cb(float* buffer, int frames, int channels, void* user) {
        static_cast<Impl*>(user)->mixer.render(buffer, frames, channels);
    }

    // play() with the AudioSource entity id that requested it ("" for scripts). `*rejected`: the pool refused it (the clip
    // itself is fine).
    VoiceId start(std::string_view clipPath, const PlayParams& params, std::string_view source,
                  bool* rejected = nullptr) {
        if (!inited) {
            FA_ERROR("audio", "Audio::play('{}') called before Audio::init()", clipPath);
            return 0;
        }
        auto clip = get_clip(clipPath);
        if (!clip) {
            log_play(clipPath, params, false, source, false);
            return 0;
        }
        if (replaying && params.loop) {
            // The same loop was playing before the restore: it is taken up, not started over.
            for (auto p = parked.begin(); p != parked.end(); ++p) {
                GameVoice* v = live_voice(*p);
                if (!v || v->path != clip->path || v->source != source) continue;
                const VoiceId id = *p;
                parked.erase(p);
                // As this play asks: what the time that was left did to it since is not this game's.
                const float volume = std::max(params.volume, 0.0f), pitch = std::max(params.pitch, 0.001f);
                const float pan = clamp(params.pan, -1.0f, 1.0f);
                v->notify = params.notifyEnd;
                if (volume != v->volume || pitch != v->pitch || pan != v->pan) {
                    v->volume = volume;
                    v->pitch = pitch;
                    v->pan = pan;
                    send_params(id, volume, pitch, pan, v->lowpass);
                }
                return id;
            }
        }
        if (replaying && !params.loop && stepMarked) {
            // The same sound this step, or a step near it, started the first time: it goes on, it is not started twice.
            auto best = redo.end();
            std::uint64_t apart = 0;
            for (auto s = redo.begin(); s != redo.end(); ++s) {
                if (s->path != clip->path || s->source != source) continue;
                const std::uint64_t d = s->step > step ? s->step - step : step - s->step;
                if (best == redo.end() || d < apart) best = s, apart = d;
            }
            if (best != redo.end()) {
                const VoiceId id = best->voice;
                redo.erase(best);
                keep_shot(clip->path, source, id);
                return id;
            }
        }
        GameVoice gv;
        gv.path = clip->path;
        gv.source = std::string(source);
        gv.priority = std::clamp(params.priority, 0, 255);
        if (clip->encoded) {
            std::string err;
            gv.stream = open_ring(*clip, params.loop, kStreamFrames, &gv.streamBytes, &err);
            if (!gv.stream) {
                log_play(clipPath, params, false, source, true);
                FA_ERROR("audio", "Audio clip '{}' cannot be streamed: {}", clipPath, err);
                return 0;
            }
        }
        const std::string gvPath = gv.path;
        gv.clip = std::move(clip);
        MixVoice mv;
        const VoiceId id = new_voice(std::move(gv), params, mv, rejected);
        // Heard when the step ran the first time; with marked steps a sound that reaches here never was.
        if (replaying && !params.loop && !stepMarked) mv.heard = 0.0f;
        if (id) send_play(id, mv, 0.0f, CmdKind::Droppable);
        if (id && !params.loop && stepMarked) keep_shot(gvPath, source, id);
        log_play(clipPath, params, false, source, true, {}, id);
        return id;
    }

    void keep_shot(const std::string& path, std::string_view source, VoiceId id) {
        if (stepShots.size() >= kMaxStepShots) stepShots.pop_front();
        stepShots.push_back({step, path, std::string(source), id});
    }

    // ------------------------------------------------------------ decode
    // Uses no state of the mixer: background loading runs it on a job (Audio::decode_clip).
    static std::shared_ptr<const Clip> decode(const std::string& path, std::string* err) {
        AssetLoadScope trace("sound",
                             path);  // the load trace's read and decode time (fa/core/load_trace.h); free without one
        auto file = read_audio_file(path);
        if (!file) {
            std::vector<std::string> cands;
            for (const std::string& f : fs::list("", true)) {
                if (audio_detail::is_audio_extension(fs::extension(f))) cands.push_back(f);
            }
            std::string msg = "Audio clip '" + path + "' could not be loaded: " + file.error().message;
            std::string hint = cands.empty() ? "put .wav/.ogg/.mp3/.qoa files under the project (e.g. assets/sounds/) "
                                               "and use a project-relative path"
                                             : did_you_mean(path, cands);
            *err = msg + " (hint: " + hint + ")";
            return nullptr;
        }
        const std::string ext = fs::extension(file->path);
        auto bytes = std::make_shared<audio_detail::Bytes>(std::move(file->bytes));
        std::string problem;
        auto decoder = audio_detail::open_decoder(bytes->data(), bytes->size(), ext, &problem);
        if (!decoder) {
            *err = "Audio clip '" + path + "' " + problem;
            return nullptr;
        }
        const Json settings = assets::import_settings(path);
        const std::string mode = setting_string(settings, "stream", "auto");
        auto clip = std::make_shared<Clip>();
        clip->path = path;
        clip->srcChannels = decoder->channels();
        clip->srcRate = decoder->rate();
        const double toMixRate = double(kRate) / double(decoder->rate());
        const double loopStartSeconds = setting_number(settings, "loopStart", 0.0),
                     loopEndSeconds = setting_number(settings, "loopEnd", 0.0);
        const bool loopPoints = loopEndSeconds > loopStartSeconds && loopStartSeconds >= 0.0;
        // Loop points need the whole clip in memory (a streamed clip rewinds to its start): they win over `stream`.
        const bool streams =
            !loopPoints &&
            clip_streams(mode, mode == "auto" ? double(decoder->frames()) / double(decoder->rate()) : 0.0);
        if (streams && decoder->frames() > 0) {
            clip->encoded = bytes;
            clip->ext = ext;
            clip->frames = std::size_t(std::ceil(double(decoder->frames()) * toMixRate));
        } else {
            // Whole: through the same resampler a streamed clip plays through.
            const std::uint64_t expected = streams ? 0 : decoder->frames();
            audio_detail::Resampler source(bytes, std::move(decoder), false);
            clip->data.reserve(std::size_t(std::ceil(double(expected) * toMixRate)) * 2);
            for (;;) {
                const std::size_t at = clip->data.size();
                clip->data.resize(at + 2 * 16384);
                const std::size_t got = source.pull(clip->data.data() + at, 16384);
                clip->data.resize(at + 2 * got);
                if (got < 16384) break;
            }
            clip->frames = clip->data.size() / 2;
        }
        if (clip->frames == 0) {
            *err = "Audio clip '" + path + "' contains no audio samples";
            return nullptr;
        }
        if (loopPoints) {
            const std::size_t ls = std::size_t(std::llround(loopStartSeconds * double(kRate))),
                              le = std::min(clip->frames, std::size_t(std::llround(loopEndSeconds * double(kRate))));
            if (le > ls + 1) {
                clip->loopStart = ls;
                clip->loopEnd = le;
            } else {
                FA_WARN("audio",
                        "'{}': loopStart {} and loopEnd {} leave nothing to loop inside the {:.3f} s clip, so the "
                        "whole clip loops",
                        clip->path, loopStartSeconds, loopEndSeconds, double(clip->frames) / double(kRate));
            }
        }
        normalize(*clip, settings, *bytes, ext);
        return clip;
    }

    // Sets clip.gain when the clip's `normalize` import setting is on: from the loudness assets.json holds for this very
    // file, else measured now (once per load, desktop only).
    static void normalize(Clip& clip, const Json& settings, const audio_detail::Bytes& bytes, const std::string& ext) {
        if (!setting_bool(settings, "normalize", false)) return;
        const Json entry = assets::entry(clip.path);
        auto analysis = entry.find("analysis");
        std::optional<Loudness> loudness = cached_loudness(analysis != entry.end() ? *analysis : Json(), bytes);
        const double target = setting_number(settings, "targetLufs", -16.0);
        if (!loudness) {
            if constexpr (!kMeasuresAtLoad) {
                FA_WARN("audio",
                        "'{}' has normalize on but no loudness measured for this file in assets.json, so it plays "
                        "unchanged "
                        "(hint: `factoria export` measures it; on desktop run assets.analyze_audio)",
                        clip.path);
                return;
            }
            auto measured = measure_loudness(bytes, ext);
            if (!measured) {
                FA_WARN("audio", "'{}' cannot be normalized: {}", clip.path, measured.error().message);
                return;
            }
            loudness = *measured;
            FA_INFO("audio",
                    "measured '{}': {:.1f} LUFS, peak {:.1f} dBFS; playing it {:+.1f} dB to reach {:.0f} LUFS "
                    "(hint: assets.analyze_audio keeps the measurement in assets.json)",
                    clip.path, loudness->integratedLufs, loudness->peakDb, normalization_gain_db(*loudness, target),
                    target);
        }
        clip.gain = float(std::pow(10.0, normalization_gain_db(*loudness, target) / 20.0));
    }

    std::shared_ptr<const Clip> get_clip(std::string_view pathIn) {
        std::string path = fs::normalize(pathIn);
        auto it = clips.find(path);
        if (it != clips.end()) {
            // Loaded in the background (adopt_clip): its files enter the load order on this first use.
            if (!untraced.empty() && LoadTrace::current_ahead_tag() == 0)
                if (auto u = untraced.find(path); u != untraced.end()) {
                    for (const std::string& f : u->second) LoadTrace::file_used(f);
                    untraced.erase(u);
                }
            return it->second;
        }
        std::string err;
        auto clip = decode(path, &err);
        if (!clip) {
            if (failedLogged.insert(path).second) FA_ERROR("audio", "{}", err);
            return nullptr;
        }
        failedLogged.erase(path);
        return clips.emplace(path, clip).first->second;
    }

    // ---------------------------------------------------------------------------------------------------- music players
    // A command to a player's transport. The channel lives until the command that removes it from the mixer comes back
    // (retire()), and that command is sent after this one, so the pointer is valid when it runs. Only Keep commands (start,
    // stop, add) change what view() derives from the state, so only they move `lastSeq` (a dropped setting never leaves
    // the view waiting for a command that will not come).
    template <class F>
    void chan_cmd(MusicRt& rt, CmdKind kind, F fn) {
        if (!rt.ch) return;
        MusicChannel* ch = rt.ch.get();
        Cmd* c = make(kind, [ch, fn](Mixer&, Cmd&) { fn(ch->tr); });
        if (kind == CmdKind::Lossy) c->sync = SyncTarget::Music;
        const std::uint64_t seq = send(c);
        if (kind == CmdKind::Keep) rt.lastSeq = seq;
    }
    void send_channel_bus(MusicChannel* ch, int b) {
        Cmd* c = make(CmdKind::Lossy, [ch, b](Mixer& m, Cmd&) {
            if (b >= 0 && std::size_t(b) < m.table->bus.size()) ch->bus = b;
        });
        c->sync = SyncTarget::Music;
        send(c);
    }
    // Starts `src` on the player (a crossfade when the transport plays and `hard` is false), after checking what the
    // transport would refuse. The source stays held until the mixer's state shows nothing reads it.
    bool send_start(MusicRt& rt, const std::shared_ptr<const MusicSource>& src, int section, float intensity,
                    MusicQuantize q, float bars, bool hard, std::string* err, double startFrame = -1.0) {
        if (!rt.ch) {
            *err = "every music channel is taken";
            return false;
        }
        if (!MusicTransport::check_start(src.get(), section, err)) return false;
        const MusicSource* raw = src.get();
        // A streamed song has the first chunks of where it starts decoded before the command runs.
        music_prime(*raw, startFrame >= 0.0 && std::isfinite(startFrame)
                              ? MusicTransport::start_position(raw, startFrame, rt.loop)
                          : section >= 0 && std::size_t(section) < raw->map.sections.size()
                              ? raw->map.spans[std::size_t(raw->map.sections[std::size_t(section)].firstSpan)].start
                              : 0.0);
        chan_cmd(rt, CmdKind::Keep, [raw, section, intensity, q, bars, hard, startFrame](MusicTransport& tr) {
            const MusicSource* from = tr.source();
            if (tr.playing() && !hard && from) {
                const float seconds = float(double(bars) * from->map.barFrames / double(kMusicRate));
                tr.crossfade_to(raw, section, q, seconds, nullptr);
            } else {
                tr.start(raw, section, intensity, nullptr, startFrame);
            }
        });
        rt.held.push_back({src, rt.lastSeq});
        return true;
    }
};

// ===================================================================== API ====

Audio::Audio() : impl_(std::make_unique<Impl>()) {}

Audio::~Audio() { shutdown(); }

bool Audio::init(bool device, std::string* error) {
    if (impl_->inited) shutdown();
    Impl& im = *impl_;
    Impl::Call call(im);
    // Nothing mixes until `armed` (the device's first callbacks may come before the rate is known: they output silence).
    im.mixer.armed.store(false, std::memory_order_release);
    im.deviceRate = kRate;
    im.deviceChannels = 2;
    im.device = false;
    im.autoAdvance = false;
    im.manual = false;
    im.web = false;
    im.streamLogged = false;
    im.held = false;
    im.openFailed = false;
    im.demand.asked = false;
#if defined(__EMSCRIPTEN__)
    im.demand.idleSeconds = 0.0;  // the web's device is opened at once (the browser keeps it quiet)
#endif
    if (device && im.demand.idleSeconds > 0.0) {
        // Nothing to open yet: want_device() does it at the first sound.
    } else if (device) {
#if defined(__EMSCRIPTEN__)
        // The web has its own device (audio_web.cpp): an AudioWorkletNode, a ScriptProcessorNode as the fallback.
        const int webRate = audio_web_open(kRate, 2, &Impl::stream_cb, &im);
        if (webRate > 0) {
            im.device = true;
            im.web = true;
            im.deviceRate = std::max(webRate, 8000);
            im.deviceChannels = 2;
            FA_INFO("audio", "output device open: {} Hz, {} channels", im.deviceRate, im.deviceChannels);
            audio_web_unlock();  // the browser keeps the device silent until the player clicks, touches or presses a key
#else
        saudio_desc desc{};
        desc.sample_rate = kRate;
        desc.num_channels = 2;
        desc.stream_userdata_cb = &Impl::stream_cb;
        desc.user_data = &im;
        saudio_setup(&desc);
        if (saudio_isvalid()) {
            im.device = true;
            im.deviceRate = std::max(saudio_sample_rate(), 8000);
            im.deviceChannels = std::max(saudio_channels(), 1);
            FA_INFO("audio", "output device open: {} Hz, {} channels", im.deviceRate, im.deviceChannels);
#endif
        } else {
#if !defined(__EMSCRIPTEN__)
            saudio_shutdown();
#endif
            FA_WARN("audio", "no audio output device available; running with a silent null device "
                             "(hint: pass --headless to silence this warning)");
            im.autoAdvance = true;
            if (error) error->clear();
        }
    }
    im.mixer.set_device_rate(im.deviceRate);
    // The null device mixes on the game thread and the web's device on the main thread between frames: a streamed voice
    // with nothing decoded decodes right there. A device thread never decodes (decode jobs keep its rings ahead).
    im.mixer.set_sync_fill(!im.device || im.web);
    im.inited = true;
    // Release: the rate and the fill mode above are written before the callback that sees `armed` reads them.
    im.mixer.armed.store(true, std::memory_order_release);
    if (im.device && !im.web)
        im.start_music_service();  // streamed music is kept decoded without the game (Impl::MusicService)
    return true;
}

void Audio::set_on_demand(double idleSeconds) {
    Impl::Call call(*impl_);
    impl_->demand.idleSeconds = std::isfinite(idleSeconds) ? std::max(idleSeconds, 0.0) : 0.0;
}

void Audio::hold_device(bool hold) {
    Impl::Call call(*impl_);
    impl_->held = hold;
    if (hold) impl_->want_device();
}

void Audio::close_device() {
    Impl& im = *impl_;
    if (im.demand.idleSeconds > 0.0) {
        im.stop_device_thread();
        im.demand.idleSeconds = 0.0;  // closed for good
        return;
    }
    Impl::Call call(im);
    if (!im.inited || !im.device || im.manual) return;
#if defined(__EMSCRIPTEN__)
    audio_web_close();
#else
    saudio_shutdown();  // joins the audio thread: nothing mixes from here on
#endif
    im.device = false;  // shutdown() later finds it closed, and every command runs at once on this thread
    // What was staged or in the ring before the close runs first, so a command sent after it cannot overtake an older one
    // (send() applies at once without a device and assumes the ring is empty). sync_fill stays as it was: the music
    // service still decodes on its own thread. settle() may run with the music service alive: it only reads what the
    // mixer has already published.
    im.settle();
}

void Audio::shutdown() {
    Impl& im = *impl_;
    im.stop_device_thread();  // before the lock: the thread takes it
    Impl::Call call(im);
    if (!im.inited) return;
    if (im.device && !im.manual) {
#if defined(__EMSCRIPTEN__)
        audio_web_close();
#else
        saudio_shutdown();  // joins the audio thread: nothing mixes from here on
#endif
    }
    im.stop_music_service();  // after the device: it reads what the mixer published, and songs are released below
    im.mixer.armed.store(false, std::memory_order_release);
    im.device = false;  // from here every command runs at once, on this thread
    im.manual = false;
    im.web = false;
    im.mixer.set_sync_fill(true);
    im.settle();
    for (auto& [id, v] : im.voices) v.stopped = true;
    im.send(Impl::make(CmdKind::Keep, [](Mixer& m, Cmd&) { m.end_all_voices(); }));
    im.music_shutdown();
    if (im.recRing) {
        im.send_rec(nullptr);
        im.recRing.reset();
    }
    im.settle();
    for (const jobs::Handle& h : im.jobsInFlight)
        (void)jobs::wait(h);  // a job still holds what it reads: only tidiness
    im.jobsInFlight.clear();
    im.process_ends();
    im.voices.clear();
    im.ended.clear();
    im.clips.clear();
    im.untraced.clear();
    im.ents.clear();
    im.videos.clear();
    im.musicVoice = 0;
    im.musicPath.clear();
    im.musicPersist = false;
    im.layers.clear();
    im.alias.clear();
    im.parked.clear();
    im.stepMarked = false;
    im.stepShots.clear();
    im.redo.clear();
    im.replaying = false;
    im.recording = false;
    im.rec.clear();
    im.inited = false;
    im.lastWorld = nullptr;
    im.sceneMusic.clear();
    im.sceneMusicVolume = -1.0f;
    im.clockWorld = nullptr;
    im.playLog.clear();
    im.playDropped = 0;
}

bool Audio::load(std::string_view clipPath) {
    Impl::Call call(*impl_);
    return impl_->get_clip(clipPath) != nullptr;
}

std::shared_ptr<const void> Audio::decode_clip(std::string_view clipPath, std::string* error) {
    std::string err;
    auto clip = Impl::decode(fs::normalize(clipPath), &err);
    if (!clip && error) *error = err;
    return clip;
}

bool Audio::clip_loaded(std::string_view clipPath) const {
    const std::string path = fs::normalize(clipPath);
    Impl::Call call(*impl_);
    return impl_->clips.count(path) > 0;
}

bool Audio::adopt_clip(std::string_view clipPath, std::shared_ptr<const void> decoded, std::vector<std::string> files) {
    if (!decoded) return false;
    const std::string path = fs::normalize(clipPath);
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (im.clips.count(path)) return false;  // loaded on first use meanwhile: that one stays
    im.clips.emplace(path, std::static_pointer_cast<const Clip>(decoded));
    im.failedLogged.erase(path);
    if (!files.empty()) im.untraced[path] = std::move(files);
    return true;
}

VoiceId Audio::play(std::string_view clipPath, const PlayParams& params) {
    Impl::Call call(*impl_);
    return impl_->start(clipPath, params, "");
}

VoiceId Audio::open_pcm_voice(int sampleRate, const PlayParams& params, std::string_view path,
                              std::string_view source) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (!im.inited) {
        FA_ERROR("audio", "Audio::open_pcm_voice('{}') called before Audio::init()", path);
        return 0;
    }
    GameVoice gv;
    gv.pcm = std::make_shared<PcmRing>(std::max(sampleRate, 1));
    gv.path = fs::normalize(path);
    gv.source = std::string(source);
    gv.priority = std::clamp(params.priority, 0, 255);
    MixVoice mv;
    const VoiceId id = im.new_voice(std::move(gv), params, mv, nullptr);
    if (id) im.send_play(id, mv, 0.0f, CmdKind::Droppable);
    im.log_play(path, params, false, source, true, {}, id);
    return id;
}

void Audio::push_pcm(VoiceId voice, const float* stereo, std::size_t frames) {
    Impl::Call call(*impl_);
    GameVoice* v = impl_->live_voice(voice);
    if (!v || !v->pcm || frames == 0) return;
    v->pcm->push(stereo, frames);
}

double Audio::pcm_queued_frames(VoiceId voice) const {
    Impl::Call call(*impl_);
    GameVoice* v = impl_->live_voice(voice);
    if (!v || !v->pcm) return 0.0;
    return v->pcm->queued();
}

bool Audio::has_device() const {
    Impl::Call call(*impl_);
    return impl_->device;
}

void Audio::clear_pcm(VoiceId voice) {
    Impl::Call call(*impl_);
    GameVoice* v = impl_->live_voice(voice);
    if (!v || !v->pcm) return;
    v->pcm->clear();
}

void Audio::set_voice_bus(VoiceId voice, std::string_view bus) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    voice = im.resolve(voice);
    GameVoice* v = im.live_voice(voice);
    if (!v) return;
    int b = im.bus_index(bus);
    if (b < 0) {
        FA_ERROR("audio", "Unknown audio bus '{}'. {} (using 'sfx')", bus,
                 did_you_mean(bus, im.bus_names_locked(false)));
        b = BusSfx;
    }
    v->bus = b;
    Cmd* c = Impl::make(CmdKind::Droppable, [voice, b](Mixer& m, Cmd&) {
        MixVoice* mv = m.find_voice(voice);
        if (mv && std::size_t(b) < m.table->bus.size()) mv->bus = b;
    });
    c->sync = SyncTarget::Voice;
    c->syncId = voice;
    im.send(c);
}

void Audio::stop(VoiceId voice) {
    Impl::Call call(*impl_);
    impl_->hard_stop(impl_->resolve(voice), true);
}

void Audio::stop_all() {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.ended.clear();
    for (auto& [id, v] : im.voices) v.stopped = true;
    // A play still staged reaches the mixer before this and is ended by it.
    Cmd* c = Impl::make(CmdKind::Keep, [](Mixer& m, Cmd&) { m.end_all_voices(); });
    c->coalesceKey =
        audio_detail::coalesce_key(audio_detail::CoalesceKind::StopAll);  // a later one ends what this one would
    im.send(c);
    im.musicVoice = 0;
    im.musicPath.clear();
    im.musicPersist = false;
    im.layers.clear();
    // The MusicPlayer components' music too: it fades out over 50 ms and the components read the end (playing = false).
    for (auto& [bits, rt] : im.musicEnts) im.chan_stop(*rt, MusicQuantize::None, 0.05f);
    for (auto& rt : im.musicOrphans) im.chan_stop(*rt, MusicQuantize::None, 0.05f);
}

void Audio::origin_shifted(Vec3 offset) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    // Every position audio remembers moves with the origin and nothing else: a velocity is the difference of two positions of
    // the same frame pair, so it is the same before and after (no doppler spike), and the head model only sees directions.
    im.lastListenerPos -= offset;
    for (auto& [k, ea] : im.ents) {
        (void)k;
        ea.dopp.prev -= offset;
    }
    for (SpatialShot& sh : im.shots) {
        sh.pos -= offset;
        sh.dopp.prev -= offset;
    }
}

std::size_t AudioImage::bytes() const {
    std::size_t n = sizeof(AudioImage) + loops.capacity() * sizeof(Loop) + layers.capacity() * sizeof(Layer) +
                    sources.capacity() * sizeof(Source) + notify.capacity() * sizeof(VoiceId) + music.capacity() +
                    sceneMusic.capacity();
    for (const Loop& l : loops) n += l.path.capacity() + l.source.capacity() + l.bus.capacity();
    for (const Source& s : sources) n += s.id.capacity();
    return n;
}

void Audio::capture(AudioImage& into, const std::vector<VoiceId>& engineOwned) const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.sync_in();
    // The id the scripts hold for a voice.
    const auto asked = [&im](VoiceId now) {
        for (const auto& [old, is] : im.alias)
            if (is == now) return old;
        return now;
    };
    into.notify.assign(im.ended.begin(), im.ended.end());
    for (const auto& [id, v] : im.voices)
        if (!v.stopped && v.notify) into.notify.push_back(asked(id));
    std::size_t loops = 0;
    for (const auto& [id, v] : im.voices) {
        if (v.stopped || !v.loop || v.music || v.pcm || v.priority == kVideoPriority) continue;
        if (std::find(engineOwned.begin(), engineOwned.end(), id) != engineOwned.end()) continue;
        bool ofSource = false;
        for (const auto& [bits, ea] : im.ents) ofSource = ofSource || ea.voice == id;
        if (ofSource) continue;
        if (loops == into.loops.size()) into.loops.emplace_back();
        AudioImage::Loop& l = into.loops[loops++];
        l.id = asked(id);
        l.path = v.path;
        l.source = v.source;
        l.bus = v.bus >= 0 && std::size_t(v.bus) < im.bus.size() ? im.bus[std::size_t(v.bus)].name : "sfx";
        l.volume = v.volume;
        l.pitch = v.pitch;
        l.pan = v.pan;
        l.priority = v.priority;
        l.notify = v.notify;
        l.lowpass = v.lowpass;
        l.occGain = v.occGain;
        l.placed = false;
        for (const SpatialShot& sh : im.shots) {
            if (sh.voice != id) continue;
            l.placed = true;
            l.position = sh.pos;
            l.velocity = sh.vel;
            l.dopplerLevel = sh.level;
            l.basePitch = sh.basePitch;
            l.logPitch = sh.dopp.logPitch;
            l.occlusion = sh.occlusion;
            l.occlusionMask = sh.mask;
            l.occlusionGain = sh.occGain;
            l.occlusionLowpass = sh.occLowpass;
            l.blocked = sh.occl.amount;
        }
    }
    into.loops.resize(loops);
    const GameVoice* music = im.musicVoice ? im.live_voice(im.musicVoice) : nullptr;
    if (music) {
        into.music = im.musicPath;
        into.musicVolume = music->volume;
    } else {
        into.music.clear();
        into.musicVolume = 1.0f;
    }
    into.musicPersist = im.musicPersist;
    into.layers.resize(im.layers.size());
    for (std::size_t i = 0; i < im.layers.size(); ++i) {
        const GameVoice* v = im.live_voice(im.layers[i].voice);
        into.layers[i].name = im.layers[i].name;
        into.layers[i].path = v ? v->path : std::string();
        into.layers[i].level = im.layers[i].level;
    }
    into.layerVolume = im.layerVolume;
    into.sceneMusic = im.sceneMusic;
    into.sceneMusicVolume = im.sceneMusicVolume;
    std::size_t sources = 0;
    for (const auto& [bits, ea] : im.ents) {
        if (sources == into.sources.size()) into.sources.emplace_back();
        AudioImage::Source& s = into.sources[sources++];
        s.entity = ea.e;
        s.id = ea.id;
        s.lastVariant = ea.lastVariant;
        s.plays = ea.plays;
        s.started = ea.started;
    }
    into.sources.resize(sources);
}

void Audio::restore(const AudioImage& image, const std::vector<VoiceId>& keep) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (!im.inited) return;
    im.sync_in();
    // Loops that were not there: parked while steps are played again, stopped otherwise.
    std::vector<VoiceId> extra;
    for (const auto& [id, v] : im.voices) {
        if (v.stopped || !v.loop || v.music || v.pcm || v.priority == kVideoPriority) continue;
        if (std::find(keep.begin(), keep.end(), id) != keep.end()) continue;
        bool known = false;
        for (const auto& [bits, ea] : im.ents) known = known || ea.voice == id;
        for (const AudioImage::Loop& l : image.loops) known = known || im.resolve(l.id) == id;
        if (!known) extra.push_back(id);
    }
    // The image's own loops never take one of these up: it could be another sound of the same clip that the played-again
    // steps start. They are parked once the image's loops are there.
    im.parked.clear();
    if (!im.replaying)
        for (const VoiceId id : extra) im.hard_stop(id, false);
    for (const AudioImage::Loop& l : image.loops) {
        const VoiceId now = im.resolve(l.id);
        if (im.live_voice(now)) {
            set_voice_volume(now, l.volume, 0.0f, false);
            continue;
        }
        PlayParams p;
        p.volume = l.volume;
        p.pitch = l.pitch;
        p.pan = l.pan;
        p.loop = true;
        p.priority = l.priority;
        p.bus = l.bus;
        p.notifyEnd = l.notify;
        const VoiceId id = im.start(l.path, p, l.source);
        if (!id) continue;
        if (id != l.id) im.alias[l.id] = id;
        GameVoice* v = im.live_voice(id);
        if (!v) continue;
        if (l.lowpass != v->lowpass || l.occGain != v->occGain) {
            v->lowpass = l.lowpass;
            v->occGain = l.occGain;
            im.send_shaping(id, v->pitch, l.lowpass, l.occGain);
        }
        im.drop_shot(id);
        if (l.placed && im.shots.size() < kMaxShots) {  // it goes on following the listener from its place
            SpatialShot sh;
            sh.voice = id;
            sh.pos = l.position;
            sh.vel = l.velocity;
            sh.level = l.dopplerLevel;
            sh.basePitch = l.basePitch;
            sh.dopp.logPitch = l.logPitch;
            sh.occlusion = l.occlusion;
            sh.mask = l.occlusionMask;
            sh.occGain = l.occlusionGain;
            sh.occLowpass = l.occlusionLowpass;
            sh.occl.amount = l.blocked;
            im.shots.push_back(std::move(sh));
        }
    }
    if (im.replaying) im.parked = std::move(extra);
    // Who asked to hear of an end asks again: what is pending belongs to the time being left, and a voice that is gone
    // now is reported as ended.
    im.ended.clear();
    for (const VoiceId id : image.notify)
        if (!im.live_voice(im.resolve(id))) im.ended.push_back(id);
    // The music and its layers: left playing when they are the ones of the capture.
    const std::string current = im.musicVoice && im.live_voice(im.musicVoice) ? im.musicPath : std::string();
    bool layersMatch = image.layers.size() == im.layers.size();
    for (std::size_t i = 0; layersMatch && i < im.layers.size(); ++i) {
        const GameVoice* v = im.live_voice(im.layers[i].voice);
        layersMatch = v && im.layers[i].name == image.layers[i].name && v->path == image.layers[i].path;
    }
    if (!image.layers.empty()) {
        if (!layersMatch) {
            std::vector<MusicLayer> layers;
            for (const AudioImage::Layer& l : image.layers) {
                MusicLayer m;
                m.name = l.name;
                m.path = l.path;
                m.level = l.level;
                layers.push_back(std::move(m));
            }
            play_music_layers(layers, image.layerVolume, 0.0f, image.musicPersist);
        } else {
            for (const AudioImage::Layer& l : image.layers) set_layer(l.name, l.level, 0.0f);
        }
    } else if (!image.music.empty()) {
        if (current != image.music) play_music(image.music, image.musicVolume, 0.0f, image.musicPersist, 0.0);
    } else if (!current.empty() || !im.layers.empty()) {
        stop_music(0.0f);
    }
    for (const AudioImage::Source& s : image.sources) {
        auto [it, fresh] = im.ents.try_emplace(s.entity.bits());
        EntityAudio& ea = it->second;
        if (fresh) {
            ea.e = s.entity;
            ea.id = s.id;
            ea.seen = im.stamp;
        }
        if (ea.id != s.id) continue;
        ea.started = s.started;
        ea.lastVariant = s.lastVariant;
        ea.plays = s.plays;
    }
    im.sceneMusic = image.sceneMusic;
    im.sceneMusicVolume = image.sceneMusicVolume;
}

void Audio::alias_voice(VoiceId asked, VoiceId now) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (asked != now && asked != 0 && now != 0 && !im.live_voice(im.resolve(asked))) im.alias[asked] = now;
}

void Audio::requeue_ended(VoiceId voice) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (im.ended.size() < kMaxEnded) im.ended.push_back(voice);
}

bool Audio::replaying() const {
    Impl::Call call(*impl_);
    return impl_->replaying;
}

void Audio::set_replaying(bool on) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.replaying = on;
    if (on) return;
    for (const VoiceId id : im.parked) im.hard_stop(id, false);
    im.parked.clear();
    for (const Impl::StepShot& s : im.redo) im.fade_stop(im.resolve(s.voice), Impl::kUndoneFadeSeconds);
    im.redo.clear();
}

void Audio::mark_step(std::uint64_t step) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.stepMarked = true;
    im.step = step;
    while (!im.stepShots.empty() && im.stepShots.front().step + Impl::kStepShotsKept < step) im.stepShots.pop_front();
}

void Audio::redo_from(std::uint64_t step) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    const auto from = std::stable_partition(im.stepShots.begin(), im.stepShots.end(),
                                            [step](const Impl::StepShot& s) { return s.step < step; });
    im.redo.assign(from, im.stepShots.end());
    im.stepShots.erase(from, im.stepShots.end());
}

void Audio::forget_steps() {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.stepMarked = false;
    im.stepShots.clear();
    im.redo.clear();
}

void Audio::on_scene_load() {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.ended.clear();  // the scene that asked to be told is gone
    im.alias.clear();
    im.parked.clear();
    im.stepShots.clear();
    im.redo.clear();
    std::vector<VoiceId> keep;
    if (im.musicPersist) {
        // The persisted track (or layers) plays on; everything else stops.
        if (im.musicVoice) keep.push_back(im.musicVoice);
        for (const Impl::Layer& l : im.layers) keep.push_back(l.voice);
    } else {
        im.musicVoice = 0;
        im.musicPath.clear();
        im.layers.clear();
    }
    std::vector<VoiceId> stop;
    for (const auto& [id, v] : im.voices)
        if (!v.stopped && std::find(keep.begin(), keep.end(), id) == keep.end()) stop.push_back(id);
    for (VoiceId id : stop) im.hard_stop(id, false);
    // The new scene's SceneSettings.music starts from scratch: update() sees it as a change.
    im.sceneMusic.clear();
    im.sceneMusicVolume = -1.0f;
}

bool Audio::is_playing(VoiceId voice) const {
    Impl::Call call(*impl_);
    impl_->sync_in();
    return impl_->live_voice(impl_->resolve(voice)) != nullptr;
}

bool Audio::set_voice_tap(VoiceId voice, bool on) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    voice = im.resolve(voice);
    im.sync_in();
    const int had = im.tap_of(voice);
    if (!on) {
        if (had < 0) return false;
        im.tapUse[std::size_t(had)].voice = 0;
        im.send(Impl::make(CmdKind::Keep, [had, voice](Mixer& m, Cmd&) { m.detach_tap(had, voice); }));
        return false;
    }
    if (!im.inited || !im.live_voice(voice)) return false;
    if (had >= 0) return true;
    const int slot = im.tap_of(0);
    if (slot < 0) return false;
    if (!im.taps) im.taps = std::make_unique<VoiceTap[]>(audio_detail::kMaxVoiceTaps);  // the game thread: may allocate
    Impl::TapUse& use = im.tapUse[std::size_t(slot)];
    use.voice = voice;
    use.gen = use.gen >= audio_detail::kVoiceTapGenMask ? 1 : use.gen + 1;  // 1..2^20-1, then 1 again (0: never owned)
    VoiceTap* const all = im.taps.get();
    const std::uint32_t gen = use.gen;
    im.send(
        Impl::make(CmdKind::Keep, [all, slot, voice, gen](Mixer& m, Cmd&) { m.attach_tap(all, slot, voice, gen); }));
    return true;
}

std::size_t Audio::read_voice_tap(VoiceId voice, float* out, std::size_t n, int& sampleRate,
                                  std::uint64_t* mixedSamples) const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.sync_in();
    sampleRate = im.deviceRate;
    if (voice == 0 || !out || n == 0 || !im.taps || !im.live_voice(voice)) return 0;
    const int slot = im.tap_of(voice);
    if (slot < 0) return 0;
    return im.taps[std::size_t(slot)].read(im.tapUse[std::size_t(slot)].gen, out, std::min(n, kMaxVoiceTapRead),
                                           mixedSamples);
}

VoiceId Audio::source_voice(const World& world, Entity e) const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.sync_in();
    if (e.is_null() || !world.alive(e)) return 0;
    const auto it = im.ents.find(e.bits());
    if (it == im.ents.end() || it->second.id != world.id_of(e) || !im.live_voice(it->second.voice)) return 0;
    return it->second.voice;
}

void Audio::set_voice_volume(VoiceId voice, float volume, float fadeSeconds, bool log) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    voice = im.resolve(voice);
    GameVoice* v = im.live_voice(voice);
    if (!v) return;
    const float target = std::max(volume, 0.0f);
    v->volume = target;
    Cmd* c = Impl::make(CmdKind::Droppable, [voice, target, fadeSeconds](Mixer& m, Cmd&) {
        if (MixVoice* mv = m.find_voice(voice)) m.start_volume_ramp(*mv, target, fadeSeconds);
    });
    c->sync = SyncTarget::Voice;
    c->syncId = voice;
    im.send(c);
    if (!log) return;
    AudioEvent ev;
    ev.kind = "setVoiceVolume";
    ev.voice = voice;
    ev.seq = ++im.playSeq;
    if (const World* w = im.clockWorld ? im.clockWorld : im.lastWorld) {
        ev.frame = w->frame();
        ev.time = w->time();
    }
    ev.path = v->path;
    ev.volume = target;
    ev.pitch = v->pitch;
    ev.pan = v->pan;
    ev.fade = std::max(fadeSeconds, 0.0f);
    ev.bus = im.bus[std::size_t(v->bus)].name;
    ev.loop = v->loop;
    ev.source = v->source;
    im.push_log(std::move(ev));
}

Json Audio::active_voices() const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.sync_in();
    Json list = Json::array();
    for (const auto& [id, v] : im.voices) {
        if (v.stopped) continue;
        list.push_back(Json::object({{"id", id},
                                     {"path", v.path},
                                     {"bus", im.bus[std::size_t(v.bus)].name},
                                     {"volume", v.volume},
                                     {"pitch", v.pitch},
                                     {"pan", v.pan},
                                     {"loop", v.loop},
                                     {"music", v.music},
                                     {"source", v.source}}));
    }
    return list;
}

std::vector<VoiceId> Audio::take_ended_voices() {
    Impl::Call call(*impl_);
    impl_->sync_in();
    std::vector<VoiceId> out(impl_->ended.begin(), impl_->ended.end());
    impl_->ended.clear();  // keeps its capacity: the next endings cost no allocation
    return out;
}

namespace {

// The error for a bus name no bus has: what to use, with a "did you mean". `names` are the buses that exist.
Error unknown_bus_error(std::string_view name, const std::vector<std::string>& names, bool allowMaster) {
    std::string list;
    for (const std::string& n : names)
        if (allowMaster || n != "master") list += (list.empty() ? "\"" : ", \"") + n + "\"";
    std::vector<std::string> candidates;
    for (const std::string& n : names)
        if (allowMaster || n != "master") candidates.push_back(n);
    return make_error("Unknown audio bus '" + std::string(name) + "'. " + did_you_mean(name, candidates),
                      "Use one of " + list + (allowMaster ? "" : " (the master has no ducking)") +
                          ". A project declares its own in factoria.json \"audio\".\"buses\".");
}

}  // namespace

void Audio::set_bus_volume(std::string_view bus, float volume, float fadeSeconds) {
    volume = clamp(volume, 0.0f, kMaxBusVolume);
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    const int b = im.fx_index(bus);
    if (b < 0) {
        FA_ERROR("audio", "{}", unknown_bus_error(bus, im.bus_names_locked(true), true).message);
        return;
    }
    im.bus[std::size_t(b)].vol = volume;
    im.bus_cmd(b, CmdKind::Lossy, [volume, fadeSeconds](Mixer& m, BusRuntime& rt, Cmd&) {
        rt.vol.set(volume, m.ramp_frames(fadeSeconds, true));
    });
}

float Audio::bus_volume(std::string_view bus) const {
    Impl::Call call(*impl_);
    const int b = impl_->fx_index(bus);
    return b < 0 ? -1.0f : impl_->bus[std::size_t(b)].vol;
}

void Audio::set_master_volume(float volume) { set_bus_volume("master", volume, 0.0f); }

Result<void> Audio::set_bus_lowpass(std::string_view bus, float hz, float fadeSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    const int b = im.fx_index(bus);
    if (b < 0) return unknown_bus_error(bus, im.bus_names_locked(true), true);
    if (!std::isfinite(hz) || hz < 0.0f)
        return make_error("A low-pass cutoff is a frequency in Hz, got " + std::to_string(hz),
                          "Use 20..20000 Hz, or 0 (or null in a script) to switch the filter off.");
    im.send_lowpass(b, hz, fadeSeconds);
    return {};
}

Result<void> Audio::set_bus_reverb(std::string_view bus, float mix, float fadeSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    const int b = im.fx_index(bus);
    if (b < 0) return unknown_bus_error(bus, im.bus_names_locked(true), true);
    if (!std::isfinite(mix) || mix < 0.0f || mix > 1.0f)
        return make_error("A reverb mix is a number from 0 to 1, got " + std::to_string(mix),
                          "0 is no reverb (and switches it off), 0.3 is a touch of room, 1 is all wet.");
    im.send_reverb(b, mix, fadeSeconds);
    return {};
}

Result<void> Audio::set_bus_duck(std::string_view bus, const DuckSettings& duck) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    const int b = im.fx_index(bus);
    if (b < 0 || b == kMasterBus) return unknown_bus_error(bus, im.bus_names_locked(true), false);
    int by = -1;
    if (!std::isfinite(duck.amount) || duck.amount < 0.0f || duck.amount > 1.0f)
        return make_error("A duck amount is the fraction of the volume removed, 0..1, got " +
                              std::to_string(duck.amount),
                          "0.5 halves the bus while the other one plays, 1 silences it, 0 turns ducking off.");
    if (!duck.by.empty() && duck.amount > 0.0f) {
        by = im.fx_index(duck.by);
        if (by < 0 || by == kMasterBus) return unknown_bus_error(duck.by, im.bus_names_locked(true), false);
        if (by == b)
            return make_error("The bus '" + std::string(bus) + "' cannot duck itself",
                              "Name the other bus, for example the voice-over bus that should push the music down.");
        if (!std::isfinite(duck.attack) || !std::isfinite(duck.release) || duck.attack < 0.0f || duck.release < 0.0f)
            return make_error("Duck attack and release are times in seconds, 0 or more",
                              "Typical values: attack 0.05, release 0.5.");
    }
    im.send_duck(b, by, duck);
    return {};
}

void Audio::set_buses(const std::vector<AudioBusDef>& defs) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    std::vector<GameBus> old = std::move(im.bus);
    std::vector<std::string> oldDuckBy;  // by name: the indexes change with the table
    for (const GameBus& fx : old)
        oldDuckBy.push_back(fx.duckBy >= 0 ? old[std::size_t(fx.duckBy)].name : std::string());
    std::vector<std::string> oldNames;
    for (const GameBus& fx : old) oldNames.push_back(fx.name);
    im.reset_bus_table();
    for (int i = 0; i <= kMasterBus; ++i) im.bus[std::size_t(i)] = old[std::size_t(i)];
    std::vector<int> fromOld;
    for (int i = 0; i <= kMasterBus; ++i) fromOld.push_back(i);
    // Accept the buses whose parent is known, repeating until nothing more is placed (a parent may be declared after its child).
    std::vector<bool> placed(defs.size(), false);
    for (bool progress = true; progress;) {
        progress = false;
        for (std::size_t d = 0; d < defs.size(); ++d) {
            if (placed[d]) continue;
            const AudioBusDef& def = defs[d];
            const int parent = im.fx_index(def.parent.empty() ? "master" : def.parent);
            if (parent < 0 || im.fx_index(def.name) >= 0) continue;
            GameBus fx;
            int from = -1;
            for (std::size_t o = 0; o < oldNames.size(); ++o)
                if (oldNames[o] == def.name) {
                    fx = old[o];
                    from = int(o);
                    break;
                }
            fx.name = def.name;
            fx.parent = parent;
            im.bus.push_back(std::move(fx));
            fromOld.push_back(from);
            placed[d] = true;
            progress = true;
        }
    }
    for (std::size_t d = 0; d < defs.size(); ++d)
        if (!placed[d])
            FA_ERROR("audio",
                     "audio bus '{}' is skipped: its parent '{}' is not a bus, it loops, or the name is taken "
                     "(`factoria validate` checks \"audio\".\"buses\")",
                     defs[d].name, defs[d].parent);
    for (std::size_t i = 0; i < im.bus.size(); ++i) {
        GameBus& fx = im.bus[i];
        fx.duckBy = -1;
        const auto was = std::find(oldNames.begin(), oldNames.end(), fx.name);
        if (was == oldNames.end() || oldDuckBy[std::size_t(was - oldNames.begin())].empty()) {
            fx.duck = DuckSettings{};
            continue;
        }
        const int by = im.bus_index(oldDuckBy[std::size_t(was - oldNames.begin())]);
        if (by >= 0 && by != int(i))
            fx.duckBy = by;
        else
            fx.duck = DuckSettings{};
    }
    // The mixer's table, built whole here: the runtimes (gains, filters, reverbs) move over by name, the voices of a bus
    // that is gone go to sfx.
    auto t = std::make_unique<MixTable>();
    t->bus.resize(im.bus.size());
    t->fromOld = fromOld;
    t->duckBy.assign(im.bus.size(), -1);
    for (std::size_t i = 0; i < im.bus.size(); ++i) {
        t->bus[i].parent = im.bus[i].parent;
        t->duckBy[i] = im.bus[i].duckBy;
    }
    t->voiceRemap.assign(old.size(), int(BusSfx));
    for (std::size_t o = 0; o < old.size(); ++o) {
        if (int(o) < BusBuiltin)
            t->voiceRemap[o] = int(o);
        else if (int(o) >= kFirstProjectBus) {
            const int now = im.bus_index(oldNames[o]);
            t->voiceRemap[o] = now < 0 ? int(BusSfx) : now;
        }
    }
    t->build();
    for (auto& [id, v] : im.voices)
        v.bus =
            v.bus >= 0 && std::size_t(v.bus) < t->voiceRemap.size() ? t->voiceRemap[std::size_t(v.bus)] : int(BusSfx);
    // Music players follow their bus by name; one whose bus is gone plays on "music".
    std::vector<std::pair<MusicChannel*, int>> players;
    auto follow = [&](MusicRt& rt) {
        const int b = im.bus_index(rt.busName);
        rt.bus = b < 0 ? int(BusMusic) : b;
        if (rt.ch) players.emplace_back(rt.ch.get(), rt.bus);
    };
    for (auto& [bits, rt] : im.musicEnts) follow(*rt);
    for (auto& rt : im.musicOrphans) follow(*rt);
    Cmd* c = Impl::make(CmdKind::Keep, [players](Mixer& m, Cmd& cmd) {
        m.swap_table(cmd);
        for (const auto& [ch, b] : players) ch->bus = b;
    });
    c->table = std::move(t);
    im.send(c);
}

std::vector<std::string> Audio::bus_names() const {
    Impl::Call call(*impl_);
    return impl_->bus_names_locked(true);
}

Json Audio::bus_state(std::string_view bus) const {
    Impl::Call call(*impl_);
    const int b = impl_->fx_index(bus);
    if (b < 0) return Json();
    return impl_->bus_state_json(impl_->bus[std::size_t(b)]);
}

Json Audio::Impl::bus_state_json(const GameBus& fx) const {
    Json j = Json::object();
    j["volume"] = fx.vol;
    j["snapshotVolume"] = fx.snap;
    j["lowpass"] = fx.lpHz;
    j["reverb"] = fx.reverb;
    if (fx.duckBy >= 0) {
        j["duck"] = Json::object({{"by", bus[std::size_t(fx.duckBy)].name},
                                  {"amount", fx.duck.amount},
                                  {"attack", fx.duck.attack},
                                  {"release", fx.duck.release}});
    } else {
        j["duck"] = nullptr;
    }
    return j;
}

void Audio::set_snapshots(AudioSnapshots catalog) {
    Impl::Call call(*impl_);
    impl_->snapshots = std::move(catalog);
}

std::vector<std::string> Audio::snapshot_names() const {
    Impl::Call call(*impl_);
    std::vector<std::string> names;
    for (const auto& [name, snap] : impl_->snapshots) names.push_back(name);
    return names;
}

std::string Audio::current_snapshot() const {
    Impl::Call call(*impl_);
    return impl_->snapshotName;
}

Result<void> Audio::apply_snapshot(std::string_view name, float fadeSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    auto it = im.snapshots.find(std::string(name));
    if (it == im.snapshots.end()) {
        std::vector<std::string> names;
        for (const auto& [n, snap] : im.snapshots) names.push_back(n);
        if (names.empty())
            return make_error("There is no audio snapshot '" + std::string(name) + "': the game declares none",
                              "Add \"audio\": {\"snapshots\": {\"" + std::string(name) +
                                  "\": {\"buses\": {\"music\": {\"lowpass\": 800}}}}} to factoria.json "
                                  "(docs/SCRIPTING.md, \"Audio buses\").");
        return make_error("Unknown audio snapshot '" + std::string(name) + "'. " + did_you_mean(name, names),
                          "The snapshots of factoria.json \"audio.snapshots\" are: " + join(names, ", ") + ".");
    }
    const AudioSnapshot& snap = it->second;
    const float fade = fadeSeconds >= 0.0f ? fadeSeconds : snap.fade;
    static const BusSnapshot neutral;
    // One command for every bus: the whole snapshot lands in the same block.
    struct BusWant {
        float volume, lowpass, reverb;
        int duckBy;
        float amount, attack, release;
    };
    std::vector<BusWant> wants;
    for (int b = 0; b < int(im.bus.size()); ++b) {
        GameBus& fx = im.bus[std::size_t(b)];
        auto entry = snap.buses.find(fx.name);
        const BusSnapshot& want = entry != snap.buses.end() ? entry->second : neutral;
        int by = -1;
        if (want.duck && b != kMasterBus && want.duck->amount > 0.0f) by = im.bus_index(want.duck->by);
        if (by == kMasterBus || by == b) by = -1;
        fx.snap = want.volume;
        fx.lpHz = want.lowpass <= 0.0f ? 0.0f : clamp(want.lowpass, 20.0f, im.lowpass_top());
        fx.reverb = std::max(want.reverb, 0.0f);
        if (want.reverb > 0.0f) im.give_reverb(b);
        fx.duckBy = by;
        fx.duck = by >= 0 ? *want.duck : DuckSettings{};
        wants.push_back({want.volume, want.lowpass, want.reverb, by, fx.duck.amount, fx.duck.attack, fx.duck.release});
    }
    Cmd* snapCmd = Impl::make(CmdKind::Lossy, [busWants = std::move(wants), fade](Mixer& m, Cmd&) {
        const std::size_t n = std::min(busWants.size(), m.table->bus.size());
        for (std::size_t b = 0; b < n; ++b) {
            BusRuntime& rt = m.table->bus[b].rt;
            const BusWant& w = busWants[b];
            rt.snap.set(w.volume, m.ramp_frames(fade, true));
            m.set_lowpass(rt, w.lowpass, fade);
            std::unique_ptr<audio_detail::Reverb> none;  // the reverb came with give_reverb()
            m.set_reverb(rt, w.reverb, fade, none);
            m.set_duck(rt, w.duckBy, w.amount, w.attack, w.release);
        }
    });
    snapCmd->sync = SyncTarget::Bus;
    snapCmd->syncId = kSyncAllBuses;
    im.send(snapCmd);
    im.snapshotName = std::string(name);
    return {};
}

void Audio::forget_logged_warnings() {
    Impl::Call call(*impl_);
    impl_->failedLogged.clear();
    impl_->rejectWarned.clear();
}

void Audio::reset_bus_effects() {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    for (GameBus& fx : im.bus) {
        fx.snap = 1.0f;
        fx.lpHz = 0.0f;
        fx.reverb = 0.0f;
        fx.duckBy = -1;
        fx.duck = DuckSettings{};
    }
    Cmd* c = Impl::make(CmdKind::Keep, [](Mixer& m, Cmd&) {
        std::unique_ptr<audio_detail::Reverb> none;
        for (audio_detail::MixBus& mb : m.table->bus) {
            BusRuntime& fx = mb.rt;
            fx.snap.set(1.0f, 0);
            m.set_lowpass(fx, 0.0f, 0.0f);
            m.set_reverb(fx, 0.0f, 0.0f, none);
            m.set_duck(fx, -1, 0.0f, 0.0f, 0.0f);
            fx.duckGain = 1.0f;
            fx.duckEnv = 0.0f;
        }
    });
    c->coalesceKey = audio_detail::coalesce_key(audio_detail::CoalesceKind::ResetFx);
    im.send(c);
    im.snapshotName.clear();
}

void Audio::play_music(std::string_view clipPath, float volume, float fadeSeconds, bool persist, double startSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    auto clip = im.get_clip(clipPath);
    // Where in the clip it starts, in its 44100 Hz frames: a clip that loops wraps a start past its end.
    std::uint64_t startFrame = 0;
    if (clip && std::isfinite(startSeconds) && startSeconds > 0.0 && clip->frames > 0) {
        startFrame = std::uint64_t(std::min(startSeconds, 1.0e7) * double(kRate));
        startFrame %= clip->frames;
    }
    PlayParams p;
    p.volume = volume;
    p.loop = true;
    p.bus = "music";
    // The track is already playing: not a new play (not logged), only a retune.
    const bool retune = clip && startFrame == 0 && im.live_voice(im.musicVoice) && im.musicPath == clip->path;
    if (!retune) im.log_play(clipPath, p, true, "", clip != nullptr);
    if (!clip) return;
    if (retune) {
        im.drop_layers(std::max(fadeSeconds, 0.0f));
        const VoiceId id = im.musicVoice;
        const float vol = std::max(volume, 0.0f), fade = std::max(fadeSeconds, 0.0f);
        im.live_voice(id)->volume = vol;
        im.musicPersist = persist;
        Cmd* c = Impl::make(CmdKind::Keep, [id, vol, fade](Mixer& m, Cmd&) {
            MixVoice* v = m.find_voice(id);
            if (!v) return;
            v->volume = vol;
            v->volFrames = 0;
            if (v->fadeTarget < 1.0f) m.start_fade(*v, 1.0f, fade, false);
        });
        c->coalesceKey = audio_detail::coalesce_key(audio_detail::CoalesceKind::Retune, id);  // the last retune wins
        im.send(c);
        return;
    }
    GameVoice gv;
    gv.path = clip->path;
    gv.music = true;
    gv.priority = kMusicPriority;
    if (clip->encoded) {
        std::string err;
        gv.stream = Impl::open_ring(*clip, true, kMusicStreamFrames, &gv.streamBytes, &err, startFrame);
        if (!gv.stream) {
            FA_ERROR("audio", "Music '{}' cannot be streamed: {}", clipPath, err);
            return;
        }
    }
    gv.clip = clip;
    im.drop_layers(std::max(fadeSeconds, 0.0f));
    if (im.musicVoice) im.fade_stop(im.musicVoice, fadeSeconds);
    MixVoice mv;
    const bool streamed = gv.stream != nullptr;
    const VoiceId id = im.new_voice(std::move(gv), p, mv, nullptr);
    if (id && !streamed && startFrame > 0)
        mv.pos = double(startFrame);  // a whole clip starts at its frame (a ring began there)
    if (id) im.send_play(id, mv, fadeSeconds, CmdKind::Keep);
    im.musicVoice = id;
    im.musicPath = clip->path;
    im.musicPersist = persist;
}

bool Audio::play_music_layers(const std::vector<MusicLayer>& layers, float volume, float fadeSeconds, bool persist) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (layers.empty()) return false;
    struct Loaded {
        std::shared_ptr<const Clip> clip;
        std::shared_ptr<StreamRing> stream;
        std::size_t bytes = 0;
        const MusicLayer* spec;
    };
    PlayParams p;
    p.volume = volume;
    p.loop = true;
    p.bus = "music";
    std::vector<Loaded> loaded;
    bool ok = true;
    for (const MusicLayer& l : layers) {
        auto clip = im.get_clip(l.path);
        im.log_play(l.path, p, true, "", clip != nullptr, l.name);
        if (!clip) {
            ok = false;
            continue;
        }
        Loaded ld{clip, nullptr, 0, &l};
        if (clip->encoded) {
            std::string err;
            ld.stream = Impl::open_ring(*clip, true, kMusicStreamFrames, &ld.bytes, &err);
            if (!ld.stream) {
                FA_ERROR("audio", "Music layer '{}' ('{}') cannot be streamed: {}", l.name, l.path, err);
                ok = false;
                continue;
            }
        }
        loaded.push_back(std::move(ld));
    }
    if (!ok || loaded.empty()) return false;  // all or nothing: a missing layer would drift out of the mix
    if (im.musicVoice) im.fade_stop(im.musicVoice, fadeSeconds);
    im.musicVoice = 0;
    im.musicPath.clear();
    im.drop_layers(std::max(fadeSeconds, 0.0f));
    // Every layer's play is in the commands of this one call: the mixer applies them together, so they start on the
    // same sample.
    for (Loaded& l : loaded) {
        const float level = std::max(l.spec->level, 0.0f);
        PlayParams lp = p;
        lp.volume = volume * level;
        GameVoice gv;
        gv.path = l.clip->path;
        gv.music = true;
        gv.priority = kMusicPriority;
        gv.clip = l.clip;
        gv.stream = l.stream;
        gv.streamBytes = l.bytes;
        MixVoice mv;
        const VoiceId id = im.new_voice(std::move(gv), lp, mv, nullptr);
        if (id) im.send_play(id, mv, fadeSeconds, CmdKind::Keep);
        im.layers.push_back({l.spec->name, id, level});
    }
    im.layerVolume = volume;
    im.musicPersist = persist;
    return true;
}

bool Audio::set_layer(std::string_view name, float level, float fadeSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    for (Impl::Layer& l : im.layers) {
        if (l.name != name) continue;
        l.level = std::max(level, 0.0f);
        if (GameVoice* v = im.live_voice(l.voice)) {
            const float target = std::max(im.layerVolume * l.level, 0.0f);
            v->volume = target;
            const VoiceId id = l.voice;
            Cmd* c = Impl::make(CmdKind::Lossy, [id, target, fadeSeconds](Mixer& m, Cmd&) {
                if (MixVoice* mv = m.find_voice(id)) m.start_volume_ramp(*mv, target, fadeSeconds);
            });
            c->sync = SyncTarget::Voice;
            c->syncId = id;
            im.send(c);
        }
        return true;
    }
    return false;
}

std::vector<std::string> Audio::layer_names() const {
    Impl::Call call(*impl_);
    std::vector<std::string> out;
    for (const Impl::Layer& l : impl_->layers) out.push_back(l.name);
    return out;
}

void Audio::stop_music(float fadeSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (im.musicVoice) im.fade_stop(im.musicVoice, fadeSeconds);
    im.drop_layers(std::max(fadeSeconds, 0.0f));
    im.musicVoice = 0;
    im.musicPath.clear();
    im.musicPersist = false;
}

void Audio::set_paused(bool paused) {
    Impl::Call call(*impl_);
    impl_->paused = paused;
    if (!paused && impl_->wants_sound()) impl_->want_device();
    Cmd* c = Impl::make(CmdKind::Keep, [paused](Mixer& m, Cmd&) { m.paused = paused; });
    c->coalesceKey = audio_detail::coalesce_key(audio_detail::CoalesceKind::Paused);
    impl_->send(c);
}

bool Audio::paused() const {
    Impl::Call call(*impl_);
    return impl_->paused;
}

void Audio::advance_null_device(double seconds) {
    Impl::Call call(*impl_);
    if (impl_->device)
        impl_->pump();
    else
        impl_->advance(seconds);
}

void Audio::service() {
    Impl::Call call(*impl_);
    if (impl_->inited) impl_->pump();
}

void Audio::set_clock(const World* world) {
    Impl::Call call(*impl_);
    impl_->clockWorld = world;
}

std::vector<AudioEvent> Audio::play_log(std::uint64_t afterSeq) const {
    Impl::Call call(*impl_);
    std::vector<AudioEvent> out;
    for (const AudioEvent& ev : impl_->playLog)
        if (ev.seq > afterSeq) out.push_back(ev);
    return out;
}

void Audio::clear_play_log() {
    Impl::Call call(*impl_);
    impl_->playLog.clear();
    impl_->playDropped = 0;
}

std::uint64_t Audio::play_log_dropped() const {
    Impl::Call call(*impl_);
    return impl_->playDropped;
}

Json AudioEvent::to_json() const {
    return Json::object({{"kind", kind},
                         {"voice", voice},
                         {"fade", fade},
                         {"seq", seq},
                         {"frame", frame},
                         {"time", time},
                         {"path", path},
                         {"volume", volume},
                         {"pitch", pitch},
                         {"pan", pan},
                         {"bus", bus},
                         {"loop", loop},
                         {"music", music},
                         {"source", source},
                         {"ok", ok},
                         {"layer", layer}});
}

void Audio::start_recording() {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.rec.clear();
    im.recording = true;
    im.want_device(true);
    im.recWarned = false;
    im.recLostWarned = false;
    im.recRate = im.deviceRate;
    auto ring = std::make_shared<SampleRing>(kRecordRingFloats);
    im.send_rec(ring);
    im.recRing = std::move(ring);
}

bool Audio::stop_recording(std::string_view wavPath, std::string* error, std::vector<std::int16_t>* pcmOut,
                           int* rateOut) {
    std::vector<float> rec;
    int rate;
    {
        Impl::Call call(*impl_);
        Impl& im = *impl_;
        if (!im.recording) {
            if (error) *error = "audio recording was not started (hint: call start_recording() first)";
            return false;
        }
        im.drain_recorder();
        im.recording = false;
        im.send_rec(nullptr);
        im.recRing.reset();
        rec = std::move(im.rec);
        im.rec.clear();
        rate = im.recRate;
    }
    if (pcmOut) {  // the mix as 16-bit stereo for a video file
        pcmOut->resize(rec.size());
        for (std::size_t i = 0; i < rec.size(); ++i) {
            const float s = rec[i] > 1.0f ? 1.0f : (rec[i] < -1.0f ? -1.0f : rec[i]);
            (*pcmOut)[i] = std::int16_t(std::lround(s * 32767.0f));
        }
        if (rateOut) *rateOut = rate;
    }
    if (wavPath.empty()) return true;
    const std::uint32_t dataBytes = std::uint32_t(rec.size() * 2);
    std::vector<std::uint8_t> out;
    out.reserve(44 + dataBytes);
    auto tag = [&](const char* s) {
        for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(s[i]));
    };
    tag("RIFF");
    write_le32(out, 36 + dataBytes);
    tag("WAVE");
    tag("fmt ");
    write_le32(out, 16);
    write_le16(out, 1);
    write_le16(out, 2);
    write_le32(out, std::uint32_t(rate));
    write_le32(out, std::uint32_t(rate) * 4);
    write_le16(out, 4);
    write_le16(out, 16);
    tag("data");
    write_le32(out, dataBytes);
    for (float s : rec) {
        s = s > 1.0f ? 1.0f : (s < -1.0f ? -1.0f : s);
        write_le16(out, std::uint16_t(std::int16_t(std::lround(s * 32767.0f))));
    }
    auto r = fs::write_bytes(wavPath, out.data(), out.size());
    if (!r) {
        if (error) *error = r.error().to_string();
        return false;
    }
    return true;
}

Json Audio::stats() const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    im.sync_in();
    im.drain_recorder();
    Json j = Json::object();
    j["device"] = im.device;
    j["sampleRate"] = im.deviceRate;
    std::size_t active = 0;
    std::size_t decoded = 0;  // PCM resident: clips decoded whole, plus the buffers of the voices that stream
    for (const auto& [id, v] : im.voices) {
        if (v.stopped) continue;
        ++active;
        if (v.stream) decoded += v.streamBytes;
    }
    j["activeVoices"] = active;
    j["loadedClips"] = im.clips.size();
    Json names = Json::array();
    for (const auto& [path, clip] : im.clips) names.push_back(path);
    j["clips"] = names;
    Json streamed = Json::array();
    for (const auto& [path, clip] : im.clips) {
        decoded += clip->data.size() * sizeof(float);
        if (clip->encoded) streamed.push_back(path);
    }
    const std::size_t music = im.music_resident_bytes();
    const std::uint64_t musicUnderruns = im.musicTally->events.load(std::memory_order_relaxed);
    const std::uint64_t musicUnderrunFrames = im.musicTally->frames.load(std::memory_order_relaxed);
    std::size_t streamedSongs = 0;
    for (const auto& [key, song] : im.musicCache) streamedSongs += song.src->streamed() ? 1 : 0;
    j["musicBytes"] = music;
    j["streamedSongs"] = streamedSongs;
    j["decodedBytes"] = decoded + music;
    j["streamedClips"] = streamed;
    float peak = im.lastPeak;
    if (im.device) {
        // Relaxed: a statistic, one value the mixer writes alone; any recent block's peak will do.
        const std::uint32_t bits = im.mixer.peakBits.load(std::memory_order_relaxed);
        std::memcpy(&peak, &bits, sizeof(peak));
    }
    j["peak"] = peak;
    j["master"] = im.bus[std::size_t(kMasterBus)].vol;
    Json buses = Json::object();
    Json effects = Json::object();
    Json parents = Json::object();
    for (std::size_t i = 0; i < im.bus.size(); ++i) {
        const GameBus& fx = im.bus[i];
        if (int(i) != kMasterBus) {
            buses[fx.name] = fx.vol;
            parents[fx.name] = im.bus[std::size_t(fx.parent)].name;
        }
        effects[fx.name] = im.bus_state_json(fx);
    }
    j["busParents"] = parents;
    j["buses"] = buses;
    j["busEffects"] = effects;
    j["snapshot"] = im.snapshotName;
    j["music"] = im.musicPath;
    j["recording"] = im.recording;
    j["recordedSeconds"] = double(im.rec.size() / 2) / double(im.recRate);
    // The real-time path (docs/sound/SOUND_MIXER.md, "The audio callback"). Relaxed loads: counters the mixer alone writes.
    j["musicUnderruns"] = musicUnderruns;
    j["musicUnderrunFrames"] = musicUnderrunFrames;
    // Streamed clips and streamed music together.
    j["underruns"] = im.mixer.underrunEvents.load(std::memory_order_relaxed) + musicUnderruns;
    j["underrunFrames"] = im.mixer.underrunFrames.load(std::memory_order_relaxed) + musicUnderrunFrames;
    j["commandsDropped"] = im.commandsDropped;
    j["settingsDropped"] = im.settingsDropped;
    j["commandsCoalesced"] = im.commandsCoalesced;
    j["voicesStolen"] = im.voicesStolen;
    j["voicesRejected"] = im.voicesRejected;
    return j;
}

void Audio::reload_clip(std::string_view pathIn) {
    std::string path = fs::normalize(pathIn);
    std::string err;
    auto clip = Impl::decode(path, &err);  // outside the lock: decoding takes a while
    if (!clip) {
        FA_ERROR("audio", "reload failed, keeping the previous version: {}", err);
        return;
    }
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    std::shared_ptr<const Clip> old;
    if (auto it = im.clips.find(path); it != im.clips.end()) old = it->second;
    im.clips[path] = clip;
    im.failedLogged.erase(path);
    // A voice that streams goes on with the file it opened; so does one on a clip that now streams.
    if (old && !clip->encoded) {
        bool any = false;
        for (auto& [id, v] : im.voices)
            if (v.clip == old && !v.stream && !v.pcm) {
                v.clip = clip;
                any = true;
            }
        if (any) {
            const Clip* from = old.get();
            const Clip* to = clip.get();
            Cmd* c = Impl::make(CmdKind::Keep, [from, to](Mixer& m, Cmd&) {
                for (std::size_t i = 0; i < m.voiceCount; ++i) {
                    MixVoice& v = m.voices[i];
                    if (v.clip != from || v.stream || v.pcm) continue;
                    v.clip = to;
                    // Where the new clip's loop (or its end) is: the loop end can lie before the position the voice had, and
                    // the clip can be shorter than the old one. A looping voice wraps into the loop, any other ends. A loop
                    // shorter than one frame is not wrapped into here: the voice keeps its place, between the loop end and
                    // the end of the clip, and the mixer's own loop handling brings it back on its next frame.
                    const double frames = double(to->frames);
                    const double end = to->loopEnd > 0 ? std::min(double(to->loopEnd), frames) : frames;
                    const double start = std::min(double(to->loopStart), end);
                    if (v.pos >= end) {
                        if (v.loop && end - start >= 1.0)
                            v.pos = start + std::fmod(v.pos - start, end - start);
                        else if (v.pos >= frames)
                            v.pos = frames;
                    }
                }
            });
            c->keep = old;  // the mixer may read the old clip until this command has run
            im.send(c);
        }
    }
    // A song played from its rendered stems has them cached: a stem file that changed is a song that changed.
    std::vector<std::string> songs;
    for (const auto& [key, song] : im.musicCache)
        if (key.size() > 6 && key.compare(key.size() - 6, 6, "|stems") == 0)
            songs.push_back(key.substr(0, key.size() - 6));
    for (const std::string& song : songs) {
        const MusicStemPlan plan = music_stem_plan_of(song);
        bool uses = plan.mixPath == path;
        for (const MusicStemFile& f : plan.files) uses = uses || f.path == path;
        if (uses) im.music_invalidate(song);
    }
}

void Audio::reload_song(std::string_view songPath) {
    const std::string song = fs::normalize(songPath);
    if (song.empty()) return;
    Impl::Call call(*impl_);
    impl_->music_invalidate(song);
}

// ============================================================ adaptive music ==

namespace {

std::string music_cache_key(const std::string& song, MusicMode mode) {
    return song + (mode == MusicMode::Stems ? "|stems" : "|live");
}

float music_unit(float v) { return std::isfinite(v) ? clamp(v, 0.0f, 1.0f) : 0.0f; }

const char* const kNoPlayer = "the entity has no MusicPlayer component";

}  // namespace

MusicRt* Audio::Impl::music_find(const World& world, Entity e) {
    auto it = musicEnts.find(e.bits());
    if (it == musicEnts.end() || it->second->world != &world || it->second->id != world.id_of(e)) return nullptr;
    return it->second.get();
}

MusicRt& Audio::Impl::music_get(World& world, Entity e) {
    if (MusicRt* rt = music_find(world, e)) return *rt;
    auto old = musicEnts.find(e.bits());
    if (old != musicEnts.end())
        music_orphan(old->second.get());  // a slot reused after World::clear(), or another world
    auto rt = std::make_unique<MusicRt>();
    rt->e = e;
    rt->id = world.id_of(e);
    rt->world = &world;
    rt->seen = stamp;
    MusicRt& ref = *rt;
    make_channel(ref);
    musicEnts[e.bits()] = std::move(rt);
    return ref;
}

// The player of a gone entity keeps sounding in `musicOrphans` (a player of the next scene with the same song adopts it; update() fades
// the rest out).
void Audio::Impl::music_orphan(MusicRt* rt) {
    auto it = musicEnts.find(rt->e.bits());
    if (it == musicEnts.end() || it->second.get() != rt) return;
    musicOrphans.push_back(std::move(it->second));
    musicEnts.erase(it);
}

// A transport in the mixer for the player. The mixer mixes at most kMaxPlayers: past that an orphan that has finished
// gives its channel up, else the oldest orphan; when every channel plays a live player, this one waits (music_drive asks
// again every frame).
void Audio::Impl::make_channel(MusicRt& rt) {
    if (rt.ch) return;
    std::size_t attached = 0;
    for (const auto& [bits, p] : musicEnts)
        if (p->ch) ++attached;
    for (const auto& p : musicOrphans)
        if (p->ch) ++attached;
    if (attached >= kMaxPlayers) {
        auto victim = musicOrphans.end();
        for (auto o = musicOrphans.begin(); o != musicOrphans.end(); ++o) {
            if (!(*o)->ch) continue;
            const MusicView v = view(**o);
            if (v.fresh && !v.active) {
                victim = o;
                break;
            }
            if (victim == musicOrphans.end()) victim = o;  // the oldest one, unless a finished one comes up
        }
        if (victim == musicOrphans.end()) {
            if (!channelWarned) {
                channelWarned = true;
                FA_WARN("audio", "more than {} MusicPlayers play at once: '{}' waits for one of them to stop",
                        kMaxPlayers, rt.id);
            }
            return;
        }
        std::unique_ptr<MusicRt> gone = std::move(*victim);
        musicOrphans.erase(victim);
        retire(std::move(gone));
    }
    rt.ch = std::make_unique<MusicChannel>();
    rt.ch->bus = rt.bus;
    MusicChannel* ch = rt.ch.get();
    rt.lastSeq = send(make(CmdKind::Keep, [ch](Mixer& m, Cmd&) { m.add_player(ch); }));
}

// Takes the player's transport out of the mixer. The command carries the channel and the sources it may read: they are
// freed when it comes back (drain_returns), after the mixer has let go of them.
void Audio::Impl::retire(std::unique_ptr<MusicRt> rt) {
    if (!rt || !rt->ch) return;
    MusicChannel* ch = rt->ch.get();
    Cmd* c = make(CmdKind::Keep, [ch](Mixer& m, Cmd&) { m.remove_player(ch); });
    c->channel = std::move(rt->ch);
    for (HeldSource& h : rt->held) c->sources.push_back(std::move(h.src));
    rt->held.clear();
    send(c);
}

// Finds the source of rt.song for the mode its component asks: the cache, a load in flight, or a new load (a job when a
// device thread mixes; in the call on the null device and the web, so a headless run has the music at once).
void Audio::Impl::music_request(MusicRt& rt, const MusicPlayer& mp) {
    rt.src.reset();
    rt.error.clear();
    rt.waitKey.clear();
    rt.announcedReady = false;
    if (rt.song.empty()) return;
    MusicStemPlan plan = music_stem_plan_of(rt.song);
    std::string why;
    const MusicMode mode = music_mode_of(mp.mode, rt.song, plan, &why);
    if (mp.mode == MusicMode::Stems && plan.files.empty())
        FA_WARN("audio",
                "MusicPlayer on '{}': mode is \"stems\" but '{}' has no stem files in assets.json; playing it live "
                "(hint: run music.render on the song, or set mode to \"auto\" or \"live\")",
                rt.id, rt.song);
    const std::string key = music_cache_key(rt.song, mode);
    rt.waitKey = key;
    rt.resolved = mode;
    rt.epoch = musicEpoch;
    if (musicCache.find(key) == musicCache.end() && musicLoads.find(key) == musicLoads.end()) {
        auto load = std::make_shared<MusicLoad>();
        load->key = key;
        load->path = rt.song;
        load->mode = mode;
        load->plan = std::move(plan);
        musicLoads[key] = load;
        musicErrors.erase(key);
        if (device && !web && !autoAdvance) {
            // The job holds the load: a load given up meanwhile (music_invalidate) finishes into nothing.
            load->job = jobs::submit("audio.music_load", [load] { load->run(); });
            jobsInFlight.push_back(load->job);
        } else {
            load->run();
        }
    }
    music_poll();
    music_resolve(rt);
}

// Moves the loads that finished into the cache.
void Audio::Impl::music_poll() {
    for (auto it = musicLoads.begin(); it != musicLoads.end();) {
        MusicLoad& l = *it->second;
        // Acquire pairs with the release in MusicLoad::run(): source, error and note are complete.
        if (!l.done.load(std::memory_order_acquire)) {
            ++it;
            continue;
        }
        if (l.source) {
            if (!l.note.empty()) FA_WARN("audio", "song '{}' plays live instead of from its stems: {}", l.path, l.note);
            // A move: the load (which its job's closure may keep alive a while longer) must not hold the song, or the cache
            // could not evict it while that lasts (music_trim counts the holders).
            music_register(*l.source);
            musicCache[l.key] = CachedSong{std::move(l.source), ++musicUse};
            music_trim(l.key);
        } else {
            musicErrors[l.key] = l.error;
            FA_ERROR("audio", "the song '{}' cannot be played: {}", l.path, l.error);
        }
        it = musicLoads.erase(it);
    }
    prune_jobs();
}

// Over the cache's budget, the sources nobody holds go, the least recently used first (`keepKey`, just loaded, stays).
void Audio::Impl::music_trim(const std::string& keepKey) {
    std::size_t total = 0;
    for (const auto& [k, c] : musicCache) total += c.src->bytes();
    while (total > musicCacheBudget) {
        auto victim = musicCache.end();
        for (auto c = musicCache.begin(); c != musicCache.end(); ++c) {
            if (c->first == keepKey || c->second.src.use_count() != 1) continue;  // a player (or the mixer) holds it
            if (victim == musicCache.end() || c->second.lastUse < victim->second.lastUse) victim = c;
        }
        if (victim == musicCache.end()) break;
        total -= victim->second.src->bytes();
        musicCache.erase(victim);
    }
}

void Audio::Impl::music_resolve(MusicRt& rt) {
    if (rt.waitKey.empty()) return;
    auto c = musicCache.find(rt.waitKey);
    if (c != musicCache.end()) {
        c->second.lastUse = ++musicUse;
        rt.src = c->second.src;
        rt.waitKey.clear();
    } else if (musicLoads.find(rt.waitKey) == musicLoads.end()) {
        auto err = musicErrors.find(rt.waitKey);
        rt.error = err != musicErrors.end() ? err->second : std::string("the song could not be loaded");
        rt.waitKey.clear();
    }
}

MusicView Audio::Impl::view(MusicRt& rt) {
    MusicView v;
    if (!rt.ch) return v;  // no transport: nothing plays
    rt.ch->snap.update();
    const MusicSnap& s = rt.ch->snap.front();
    v.state = &s.state;
    v.fresh = s.appliedSeq >= rt.lastSeq;
    if (v.fresh) {
        v.playing = s.state.playing;
        v.ended = s.state.ended;
        v.active = s.state.active;
        v.src = s.state.src;
    } else {  // the last start or stop has not reached the mixer: what it will make of the transport
        v.playing = rt.sent != nullptr;
        v.active = true;
        v.src = rt.sent.get();
    }
    return v;
}

void Audio::Impl::chan_stop(MusicRt& rt, MusicQuantize q, float fade) {
    chan_cmd(rt, CmdKind::Keep, [q, fade](MusicTransport& tr) { tr.stop(q, fade); });
}

// The events the player's transport queued, as game events (a null `world`: dropped, nobody listens), then the sources
// nothing reads any more are let go.
void Audio::Impl::music_events(World* world, MusicRt& rt) {
    if (!rt.ch) return;
    MusicChannel& ch = *rt.ch;
    // The state first, then the events (the mixer pushes the events before it publishes the state): every event made before
    // this state is in the ring now, so the sources freed below are named by no event still to come.
    ch.snap.update();
    MusicEvent ev;
    while (ch.events.pop(ev)) {
        if (!world) continue;
        const MusicMap* map = ev.src ? &ev.src->map : nullptr;
        auto section = [&](int i) {
            return map && i >= 0 && std::size_t(i) < map->sections.size() ? map->sections[std::size_t(i)].name
                                                                          : std::string();
        };
        Json d = Json::object({{"id", rt.id},
                               {"song", ev.src ? ev.src->path : rt.song},
                               {"frame", ev.frame},
                               {"time", double(ev.frame) / double(std::max(deviceRate, 1))}});
        const char* name = "music.beat";
        switch (ev.kind) {
            case MusicEventKind::Beat:
                name = "music.beat";
                d["bar"] = ev.a;
                d["beat"] = ev.b;
                d["section"] = section(ev.c);
                d["index"] = ev.d;
                break;
            case MusicEventKind::Bar:
                name = "music.bar";
                d["bar"] = ev.a;
                d["section"] = section(ev.b);
                d["count"] = ev.c;
                break;
            case MusicEventKind::Section:
                name = "music.section";
                d["section"] = section(ev.a);
                d["pass"] = ev.b;
                d["bar"] = ev.c;
                break;
            case MusicEventKind::Loop:
                name = "music.loop";
                d["count"] = ev.a;
                break;
            case MusicEventKind::Ended:
                name = "music.ended";
                d["stopped"] = ev.a == 1;
                break;
            case MusicEventKind::Stinger:
                name = "music.stinger";
                d["kind"] = ev.a == 0 ? "clip" : "section";
                d["section"] = ev.a == 0 ? Json(nullptr) : Json(section(ev.b));
                break;
            case MusicEventKind::Crossfade: name = "music.crossfade"; break;
        }
        world->events().game.push_back(GameEvent{name, std::move(d), rt.e});
    }
    const MusicSnap& s = ch.snap.front();
    if (s.backlog != 0) return;  // events still in the transport may name any source it had
    rt.held.erase(std::remove_if(rt.held.begin(), rt.held.end(),
                                 [&](const HeldSource& h) {
                                     if (h.seq > s.appliedSeq) return false;  // its start has not run yet
                                     for (std::size_t i = 0; i < s.state.refCount && i < s.state.refs.size(); ++i)
                                         if (s.state.refs[i] == h.src.get()) return false;
                                     return true;
                                 }),
                  rt.held.end());
}

// One MusicPlayer component against its player in the mixer: starts, stops, changes of song, volume, bus and intensity.
void Audio::Impl::music_drive(World& world, Entity e, MusicPlayer& mp, MusicRt& rt) {
    (void)e;
    if (!rt.ch) make_channel(rt);
    const std::string want = mp.song.empty() ? std::string() : fs::normalize(mp.song);
    bool adopted = false;
    std::shared_ptr<const MusicSource> adoptedSrc;  // what the transport of an orphan this player took over is playing
    MusicMode adoptedMode = MusicMode::Live;
    if (rt.first) {
        rt.first = false;
        if (!want.empty() && mp.playOnStart) {
            // The mode this player would play the song in: the source of the cache for it is what the adopted transport must be playing.
            std::string why;
            const MusicStemPlan plan = music_stem_plan_of(want);
            const MusicMode mode = music_mode_of(mp.mode, want, plan, &why);
            const auto cached = musicCache.find(music_cache_key(want, mode));
            for (auto o = musicOrphans.begin(); o != musicOrphans.end() && cached != musicCache.end(); ++o) {
                MusicRt& old = **o;
                if (!old.ch || old.stopIssued) continue;
                // What matters is the song the transport SOUNDS, not the one its player last asked for: a crossfade the old scene
                // started (its component already named the new song) is still waiting for its bar, and the transport plays the old one.
                const MusicView ov = view(old);
                if (!ov.fresh || !ov.playing || ov.ended || ov.src != cached->second.src.get()) continue;
                // The new player takes the old one's transport over, where it is in the song.
                std::unique_ptr<MusicChannel> spare = std::move(rt.ch);
                rt.ch = std::move(old.ch);
                rt.held = std::move(old.held);
                rt.lastSeq = old.lastSeq;
                rt.busName = old.busName;
                rt.bus = old.bus;
                old.ch = std::move(spare);  // the channel made for the new player goes with the orphan (retired below)
                old.held.clear();
                std::unique_ptr<MusicRt> gone = std::move(*o);
                musicOrphans.erase(o);
                retire(std::move(gone));
                // Whatever the old scene queued for a bar that has not come (a section change, a crossfade, a layer change) is not
                // this scene's: the transport goes on in the song it plays now. A Keep command: a stalled queue never drops it.
                chan_cmd(rt, CmdKind::Keep, [](MusicTransport& tr) { tr.drop_pending_changes(); });
                // `old` is gone: what is left to do uses the player that took its place.
                adopted = true;
                adoptedSrc = cached->second.src;
                adoptedMode = mode;
                cached->second.lastUse = ++musicUse;
                break;
            }
        }
        if (adopted) {
            rt.song = want;
            rt.playing = true;
            mp.playing = true;
            // The source the adopted transport plays is the cache's (checked above), so rt.src matches what is sounding.
            rt.waitKey.clear();
            rt.src = adoptedSrc;
            rt.sent = adoptedSrc;
            rt.resolved = adoptedMode;
            rt.epoch = musicEpoch;
        } else if (mp.playOnStart && !mp.playing) {
            mp.playing = true;
        }
    }

    if (mp.bus != rt.busName) {
        int b = bus_index(mp.bus);
        if (b < 0) {
            FA_ERROR("audio", "MusicPlayer on '{}': unknown audio bus '{}'. {} (using 'music')", rt.id, mp.bus,
                     did_you_mean(mp.bus, bus_names_locked(false)));
            b = BusMusic;
        }
        rt.busName = mp.bus;
        rt.bus = b;
        if (rt.ch) {
            MusicChannel* ch = rt.ch.get();
            send_channel_bus(ch, b);
        }
    }

    if (want != rt.song) {
        rt.song = want;
        if (want.empty()) {
            rt.src.reset();
            rt.waitKey.clear();
            rt.error.clear();
            if (rt.sent) chan_stop(rt, MusicQuantize::None, 0.3f);
            rt.sent.reset();
        } else {
            music_request(rt, mp);
        }
    } else if (!rt.waitKey.empty()) {
        music_poll();
        music_resolve(rt);
    }
    // Its song changed on disk, or the device it runs on is another one now and `auto` picks another mode: fetch the source again and
    // crossfade to it at the beat, in the section that sounds (a section the new version lacks starts it at the beginning).
    if (!rt.song.empty()) {
        bool refetch = rt.reload;
        if (!refetch && rt.epoch != musicEpoch && rt.src) {
            rt.epoch = musicEpoch;
            if (mp.mode == MusicMode::Auto) {
                const MusicStemPlan plan = music_stem_plan_of(rt.song);
                refetch = music_mode_of(mp.mode, rt.song, plan) != rt.resolved;
            }
        }
        if (refetch) {
            rt.reload = false;
            std::string current;
            if (mp.playing && rt.sent) {
                const MusicView v = view(rt);
                if (v.playing && v.state) current = MusicTransport::status_of(*v.state).section;
            }
            if (!current.empty()) {
                rt.entry = MusicRt::Entry{};
                rt.entry.set = true;
                rt.entry.section = current;
                rt.entry.quantize = MusicQuantize::Beat;
                rt.entry.bars = 0.5f;
                rt.entry.lenient = true;
            }
            music_request(rt, mp);
        }
    }
    if (rt.src && !rt.announcedReady) {
        rt.announcedReady = true;
        world.events().game.push_back(
            GameEvent{"music.ready", Json::object({{"id", rt.id}, {"song", rt.song}, {"mode", rt.src->mode}}), rt.e});
    }

    // playing -> not playing
    if (mp.playing != rt.playing) {
        if (!mp.playing && !rt.stopIssued) chan_stop(rt, MusicQuantize::None, 0.3f);
        if (!mp.playing) rt.sent.reset();
        rt.stopIssued = !mp.playing;
        rt.playing = mp.playing;
    }

    // hand the source to the transport (not before it has a channel: it waits for one)
    music_hand_over(rt, mp);

    // a song that played through to its end (the mixer's state once it has the last start or stop)
    const MusicView v = view(rt);
    if (mp.playing && rt.sent && v.fresh && v.ended) {
        mp.playing = false;
        rt.playing = false;
        rt.sent.reset();
    }

    const float vol = clamp(std::isfinite(mp.volume) ? mp.volume : 0.0f, 0.0f, 4.0f);
    if (vol != rt.volume && rt.ch) {
        const float fade = rt.volume < 0.0f ? 0.0f : 0.05f;
        chan_cmd(rt, CmdKind::Lossy, [vol, fade](MusicTransport& tr) { tr.set_volume(vol, fade); });
        rt.volume = vol;
    }
    if ((mp.loop != rt.loop || rt.resendLoop) && rt.ch) {
        const bool loop = mp.loop;
        chan_cmd(rt, CmdKind::Lossy, [loop](MusicTransport& tr) { tr.set_loop(loop); });
        rt.loop = mp.loop;
        rt.resendLoop = false;
    }
    if ((mp.layerFade != rt.layerFade || mp.layerRange != rt.layerRange) && rt.ch) {
        const float fade = std::max(mp.layerFade, 0.0f), range = std::max(mp.layerRange, 0.0f);
        chan_cmd(rt, CmdKind::Lossy, [fade, range](MusicTransport& tr) { tr.set_layer_fade(fade, range); });
        rt.layerFade = mp.layerFade;
        rt.layerRange = mp.layerRange;
    }
    const float inten = music_unit(mp.intensity);
    if (rt.sent && inten != rt.intensity) {
        const MusicQuantize q = mp.layerQuantize;
        chan_cmd(rt, CmdKind::Lossy, [inten, q](MusicTransport& tr) { tr.set_intensity(inten, q); });
        rt.intensity = inten;
    }
    // runtime fields: the mixer's latest state (a block behind the commands of this frame with a device)
    const MusicStatus st = v.state ? MusicTransport::status_of(*v.state) : MusicStatus{};
    mp.ready = rt.src != nullptr;
    mp.section = st.section;
    mp.bar = st.playing ? st.bar : 0;
    mp.beat = st.playing ? st.beat : 0;
    mp.tempo = st.playing ? float(st.tempo) : 0.0f;
    mp.activeMode = st.playing ? st.mode : (rt.src ? rt.src->mode : std::string());
    music_events(&world, rt);
}

// Gives the transport the source the player waits to play: a crossfade when it plays and the start is not hard, else a start.
// False when there is nothing to hand over yet (no source, no channel, already given) or the transport refused (then the
// player stops and says why in `error`, and in `*refusal` when given: empty when the answer is false for another reason).
bool Audio::Impl::music_hand_over(MusicRt& rt, MusicPlayer& mp, std::string* refusal) {
    if (!(mp.playing && rt.src && rt.sent != rt.src && rt.ch)) return false;
    const MusicMap& map = rt.src->map;
    // A crossfade to another song starts it at its beginning (`begin`): the component's startSection names a section of the first song.
    const std::string wanted = !rt.entry.section.empty() ? rt.entry.section
                               : rt.entry.begin          ? std::string()
                                                         : mp.startSection;
    int section = -1;
    if (!wanted.empty()) {
        section = map.section_index(wanted);
        if (section < 0 && !rt.entry.lenient)
            FA_ERROR("audio", "MusicPlayer on '{}': song '{}' has no section '{}'. {} (starting at the beginning)",
                     rt.id, rt.song, wanted, did_you_mean(wanted, map.section_names()));
    }
    const MusicQuantize q = rt.entry.quantize.value_or(mp.quantize);
    const float bars = rt.entry.bars >= 0.0f ? rt.entry.bars : mp.crossfadeBars;
    std::string err;
    const double startFrame =
        rt.entry.startSeconds > 0.0 ? std::round(std::min(rt.entry.startSeconds, 1.0e7) * double(kMusicRate)) : -1.0;
    const bool ok = send_start(rt, rt.src, section, music_unit(mp.intensity), q, bars, rt.entry.hard, &err, startFrame);
    rt.entry = MusicRt::Entry{};
    if (ok) {
        rt.sent = rt.src;
        rt.intensity = music_unit(mp.intensity);
        rt.error.clear();
    } else {
        rt.error = err;
        if (refusal) *refusal = err;
        FA_ERROR("audio", "MusicPlayer on '{}' cannot play '{}': {}", rt.id, rt.song, err);
        mp.playing = false;
        rt.playing = false;
    }
    return ok;
}

// Where a change with `q` requested now lands, from the mixer's latest state. The frame stays empty when it cannot be told: nothing
// plays, or the transport has not caught up with the last start or stop.
MusicChange Audio::Impl::music_predict(MusicRt& rt, MusicQuantize q) {
    MusicChange c;
    c.quantize = q;
    const MusicView v = view(rt);
    if (v.fresh && v.state && v.playing) {
        c.frame = MusicTransport::schedule_of(*v.state, q);
        if (c.frame) c.time = double(*c.frame) / double(std::max(deviceRate, 1));
    }
    return c;
}

// A music setting was dropped (the device stalled): once the queue has emptied every player sends its settings again, the
// ones music_drive compares with what it last sent (volume, loop, layers, intensity) and its bus. The intensity goes with
// the component's layerQuantize of that moment (the call that was dropped may have had another). A player that lost its
// entity (an orphan, fading out) has no component to read: it gets the last values it was sent, the intensity with no
// quantize.
void Audio::Impl::music_resync() {
    if (!resyncMusic || staged.size() > kResyncBelow) return;
    resyncMusic = false;
    for (auto& [bits, rt] : musicEnts) {
        if (!rt->ch) continue;
        rt->volume = -1.0f;
        rt->layerFade = -1.0f;
        rt->layerRange = -1.0f;
        rt->intensity = -1.0f;
        rt->resendLoop = true;
        send_channel_bus(rt->ch.get(), rt->bus);
    }
    for (auto& rt : musicOrphans) {
        if (!rt->ch) continue;
        MusicRt& o = *rt;
        if (o.volume >= 0.0f)
            chan_cmd(o, CmdKind::Lossy, [v = o.volume](MusicTransport& tr) { tr.set_volume(v, 0.0f); });
        chan_cmd(o, CmdKind::Lossy, [loop = o.loop](MusicTransport& tr) { tr.set_loop(loop); });
        if (o.layerFade >= 0.0f && o.layerRange >= 0.0f)
            chan_cmd(o, CmdKind::Lossy,
                     [f = o.layerFade, r = o.layerRange](MusicTransport& tr) { tr.set_layer_fade(f, r); });
        if (o.sent && o.intensity >= 0.0f)
            chan_cmd(o, CmdKind::Lossy,
                     [i = o.intensity](MusicTransport& tr) { tr.set_intensity(i, MusicQuantize::None); });
        send_channel_bus(o.ch.get(), o.bus);
    }
}

void Audio::Impl::music_update(World& world) {
    music_poll();
    music_resync();
    // Players whose entity (or component) is gone, or that belong to another world, play on as orphans.
    {
        std::vector<MusicRt*> gone;
        for (auto& [bits, rt] : musicEnts)
            if (rt->world != &world || !world.alive(rt->e) || world.id_of(rt->e) != rt->id ||
                !world.get<MusicPlayer>(rt->e))
                gone.push_back(rt.get());
        for (MusicRt* rt : gone) music_orphan(rt);
    }
    for (Entity e : world.entities_with(&World::type_of<MusicPlayer>())) {
        if (!world.alive(e)) continue;
        MusicPlayer* mp = world.get<MusicPlayer>(e);
        if (!mp) continue;
        MusicRt& rt = music_get(world, e);
        rt.seen = stamp;
        if (!world.active_in_hierarchy(e)) {
            if (rt.playing || mp->playing) {
                if (!rt.stopIssued) chan_stop(rt, MusicQuantize::None, 0.3f);
                mp->playing = false;
                rt.playing = false;
                rt.stopIssued = true;
                rt.sent.reset();
            }
            rt.first = false;
            music_events(&world, rt);
            continue;
        }
        music_drive(world, e, *mp, rt);
    }
    // What nobody adopted fades out and goes once the mixer says it is silent.
    for (auto it = musicOrphans.begin(); it != musicOrphans.end();) {
        MusicRt& o = **it;
        if (!o.ch) {
            it = musicOrphans.erase(it);
            continue;
        }
        if (!o.stopIssued) {
            chan_stop(o, MusicQuantize::None, 0.5f);
            o.stopIssued = true;
        }
        music_events(nullptr, o);  // its entity is gone: nobody listens
        const MusicView v = view(o);
        if (v.fresh && !v.active) {
            std::unique_ptr<MusicRt> gone = std::move(*it);
            it = musicOrphans.erase(it);
            retire(std::move(gone));
        } else {
            ++it;
        }
    }
}

void Audio::Impl::music_shutdown() {
    for (auto& [bits, rt] : musicEnts) retire(std::move(rt));
    for (auto& rt : musicOrphans) retire(std::move(rt));
    musicEnts.clear();
    musicOrphans.clear();
    settle();
    musicLoads.clear();  // a load still running is held by its job (shutdown() waits for the jobs)
    musicCache.clear();
    musicDeparted.clear();
    musicErrors.clear();
}

void Audio::set_music_device(const MusicDeviceProfile& device) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    const MusicDeviceProfile& old = im.musicDevice;
    if (old.formFactor != device.formFactor || old.tier != device.tier || old.web != device.web) ++im.musicEpoch;
    im.musicDevice = device;
}

// The song changed on disk: what was rendered of it is stale. The loads that run are given up (their jobs hold them until
// they finish), the cached sources dropped, and every player of the song fetches it again and crossfades into the new render
// (music_drive).
void Audio::Impl::music_invalidate(const std::string& song) {
    for (const char* mode : {"|live", "|stems"}) {
        const std::string key = song + mode;
        musicLoads.erase(key);
        auto cached = musicCache.find(key);
        if (cached != musicCache.end()) {
            std::erase_if(musicDeparted, [](const auto& w) { return w.expired(); });
            if (cached->second.src.use_count() > 1)
                musicDeparted.push_back(cached->second.src);  // a player still plays it
            musicCache.erase(cached);
        }
        musicErrors.erase(key);
    }
    for (auto& [bits, rt] : musicEnts)
        if (rt->song == song) rt->reload = true;
}

// What the music holds in memory: the cache, the sources a player still plays after the cache let go of them (music_invalidate), and the
// loads that finished but were not moved into the cache yet. A load that is still decoding is not counted (its size is not known).
std::size_t Audio::Impl::music_resident_bytes() {
    std::size_t total = 0;
    for (const auto& [key, song] : musicCache) total += song.src->bytes();
    for (auto it = musicDeparted.begin(); it != musicDeparted.end();) {
        if (auto src = it->lock()) {
            total += src->bytes();
            ++it;
        } else {
            it = musicDeparted.erase(it);
        }
    }
    for (const auto& [key, load] : musicLoads)
        if (load->done.load(std::memory_order_acquire) && load->source) total += load->source->bytes();
    return total;
}

std::uint64_t Audio::mixed_frames() const {
    Impl::Call call(*impl_);
    impl_->sync_in();
    // Relaxed: a counter the mixer alone writes.
    return impl_->mixer.mixedTotal.load(std::memory_order_relaxed);
}

namespace {
Error no_player_error(const char* call) {
    return Error{std::string(call) + ": " + kNoPlayer,
                 "Add a MusicPlayer component to the entity (factoria add-component, or the scene JSON "
                 "\"MusicPlayer\": {\"song\": \"music/theme.song.json\"})."};
}
// A song path that names no file fails now, in the call, instead of later in the load.
Result<void> need_song_file(const char* call, std::string_view song) {
    if (song.empty() || fs::exists(song)) return {};
    return make_error(
        std::string(call) + ": the song '" + std::string(song) + "' does not exist",
        "Use the path of a *.song.json in the project, relative to its root, e.g. 'music/theme.song.json'.");
}
}  // namespace

Result<void> Audio::music_play(World& world, Entity e, std::string_view song, std::string_view section, float intensity,
                               double startSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    if (!mp) return no_player_error("music.play");
    if (song.empty() && mp->song.empty())
        return make_error("music.play: there is no song to play",
                          "Pass one, music.play('music/theme.song.json'), or set MusicPlayer.song.");
    if (auto ok = need_song_file("music.play", song); !ok) return ok;
    MusicRt& rt = im.music_get(world, e);
    const bool same = song.empty() || fs::normalize(song) == fs::normalize(mp->song);
    if (same && !section.empty() && rt.src && rt.src->map.section_index(section) < 0)
        return make_error("music.play: song '" + rt.song + "' has no section '" + std::string(section) + "'. " +
                              did_you_mean(section, rt.src->map.section_names()),
                          "Pick one of the song's sections.");
    const bool already =
        mp->playing && same && section.empty() && !(startSeconds > 0.0) && rt.sent && rt.sent == rt.src;
    if (!song.empty()) mp->song = std::string(song);
    if (intensity >= 0.0f) mp->intensity = music_unit(intensity);
    if (already) return {};
    mp->playing = true;
    rt.entry = MusicRt::Entry{};
    rt.entry.hard = true;
    rt.entry.section = std::string(section);
    rt.entry.startSeconds = std::isfinite(startSeconds) && startSeconds > 0.0 ? startSeconds : 0.0;
    rt.sent.reset();
    return {};
}

void Audio::music_stop(World& world, Entity e, MusicQuantize quantize, float fadeSeconds) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    if (!mp) return;
    mp->playing = false;
    MusicRt* rt = im.music_find(world, e);
    if (!rt) return;
    im.chan_stop(*rt, quantize, fadeSeconds < 0.0f ? 0.3f : fadeSeconds);
    rt->sent.reset();
    rt->stopIssued = true;
    rt->playing = false;
}

MusicChange Audio::music_set_intensity(World& world, Entity e, float intensity, std::optional<MusicQuantize> quantize) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    MusicChange none;
    if (!mp) return none;
    mp->intensity = music_unit(intensity);
    const MusicQuantize q = quantize.value_or(mp->layerQuantize);
    none.quantize = q;
    MusicRt* rt = im.music_find(world, e);
    // Not started yet: the intensity is the one the song starts with. Started: it goes to the transport now (not at the next
    // update), so that the frame the layers follow it from is the one the transport will work out from this very state.
    if (!rt || !rt->sent) return none;
    const float inten = mp->intensity;
    const MusicChange change = im.music_predict(*rt, q);
    im.chan_cmd(*rt, CmdKind::Lossy, [inten, q](MusicTransport& tr) { tr.set_intensity(inten, q); });
    rt->intensity = inten;
    return change;
}

Result<MusicChange> Audio::music_go_to_section(World& world, Entity e, std::string_view section,
                                               std::optional<MusicQuantize> quantize, float fadeSeconds,
                                               bool inMatchStep) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    if (!mp) return no_player_error("music.goToSection");
    MusicRt& rt = im.music_get(world, e);
    const MusicSource* playing = im.view(rt).src;
    const MusicSource* known = playing ? playing : rt.src.get();
    if (known) {
        if (known->map.section_index(section) < 0) {
            const std::string what = "music.goToSection: song '" + known->path + "' has no section '" +
                                     std::string(section) + "'. " + did_you_mean(section, known->map.section_names());
            if (!inMatchStep)
                return make_error(what, "Pick one of the song's sections (MusicAPI.sections lists them).");
            // A machine that has not loaded the song cannot know: the step goes on alike on both.
            FA_ERROR("audio", "{}", what);
            MusicChange ignored;
            ignored.quantize = quantize.value_or(mp->quantize);
            return ignored;
        }
    }
    if (!playing || !rt.sent) {  // not started: only where it will start
        if (!inMatchStep) mp->startSection = std::string(section);
        rt.entry.section = std::string(section);
        MusicChange unplaced;
        unplaced.quantize = quantize.value_or(mp->quantize);
        return unplaced;
    }
    const int index = playing->map.section_index(section);
    const MusicQuantize q = quantize.value_or(mp->quantize);
    const float fade = fadeSeconds < 0.0f ? mp->transitionFade : fadeSeconds;
    const MusicChange change = im.music_predict(rt, q);
    music_prime(*playing, playing->map.spans[std::size_t(playing->map.sections[std::size_t(index)].firstSpan)]
                              .start);  // streamed: the target is decoded
    // The transport checks again when the command runs (it may have stopped meanwhile): then the jump is not made.
    im.chan_cmd(rt, CmdKind::Droppable,
                [index, q, fade](MusicTransport& tr) { tr.go_to_section(index, q, fade, nullptr); });
    return change;
}

Result<void> Audio::music_play_stinger(World& world, Entity e, const MusicStingerSpec& spec) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    if (!mp) return no_player_error("music.playStinger");
    if (spec.clip.empty() == spec.section.empty())
        return make_error(
            "music.playStinger: give exactly one of \"clip\" (an audio file) and \"section\" (a section of the song)",
            "For example playStinger({clip: 'sfx/hit.wav', quantize: 'beat'}) or playStinger({section: 'victory'}).");
    MusicRt& rt = im.music_get(world, e);
    const MusicSource* playing = im.view(rt).src;
    if (!playing || !rt.sent || !rt.ch) {
        if (spec.quietIfSilent) {
            FA_INFO("audio", "music.playStinger: nothing is playing yet on this machine, the stinger is left out");
            return {};
        }
        return make_error(
            "music.playStinger: nothing is playing, a stinger plays over the music",
            "Start the music first (music.play), and wait for the 'music.ready' event when the song loads.");
    }
    const MusicQuantize q = spec.quantize.value_or(mp->quantize);
    const float volume = std::isfinite(spec.volume) ? clamp(spec.volume, 0.0f, 4.0f) : 1.0f;
    const float duck = spec.duck > 0.0f ? clamp(spec.duck, 0.0f, 1.0f) : 0.0f;
    const float attack = spec.duckAttack, release = spec.duckRelease;
    if (!spec.section.empty()) {
        const int index = playing->map.section_index(spec.section);
        if (index < 0 && spec.quietIfSilent) {
            FA_WARN("audio", "music.playStinger: song '{}' has no section '{}'. {} The stinger is left out.",
                    playing->path, spec.section, did_you_mean(spec.section, playing->map.section_names()));
            return {};
        }
        if (index < 0)
            return make_error("music.playStinger: song '" + playing->path + "' has no section '" + spec.section +
                                  "'. " + did_you_mean(spec.section, playing->map.section_names()),
                              "Pick one of the song's sections.");
        const MusicSpan& span = playing->map.spans[std::size_t(playing->map.sections[std::size_t(index)].firstSpan)];
        const float tail = std::max(spec.tail, 0.0f);
        const float length = float((span.end - span.start) / double(kMusicRate)) + tail;
        const float hold = spec.duckHold < 0.0f ? length : spec.duckHold;
        music_prime(*playing, span.start);  // streamed: the stinger's first chunks are decoded
        im.chan_cmd(rt, CmdKind::Droppable, [index, q, volume, tail, duck, attack, hold, release](MusicTransport& tr) {
            if (tr.play_section_stinger(index, q, volume, tail, nullptr) && duck > 0.0f)
                tr.duck(q, duck, attack, hold, release);
        });
        return {};
    }
    // A clip: its voice starts on the boundary's frame, which the mixer knows when the command runs.
    auto clip = im.get_clip(spec.clip);
    if (!clip)
        return make_error("music.playStinger: the clip '" + spec.clip + "' could not be loaded",
                          "The error above says why; check the path (assets.list).");
    GameVoice gv;
    gv.path = clip->path;
    gv.source = rt.id;
    if (clip->encoded) {
        std::string err;
        gv.stream = Impl::open_ring(*clip, false, kStreamFrames, &gv.streamBytes, &err);
        if (!gv.stream) return make_error("music.playStinger: " + err, "");
    }
    gv.clip = clip;
    PlayParams p;
    p.volume = volume;
    p.bus = spec.bus.empty() ? rt.busName : spec.bus;
    p.priority = kStingerPriority;
    gv.priority = kStingerPriority;
    const float length = float(double(clip->frames) / double(kRate));
    const float hold = spec.duckHold < 0.0f ? length : spec.duckHold;
    MixVoice mv;
    const VoiceId id = im.new_voice(std::move(gv), p, mv, nullptr);
    if (id) {
        MusicChannel* ch = rt.ch.get();
        Cmd* c = Impl::make(CmdKind::Droppable, [mv, ch, q, duck, attack, hold, release](Mixer& m, Cmd&) {
            MixVoice v = mv;
            v.delay = long(
                std::clamp<std::int64_t>(ch->tr.schedule_clip_stinger(q), 0, std::numeric_limits<std::int32_t>::max()));
            if (duck > 0.0f) ch->tr.duck(q, duck, attack, hold, release);
            if (!m.add_voice(v)) {  // see send_play
                m.returns.push(Ret{Ret::Ended, nullptr, v.id});
                m.returns.commit();
            }
        });
        c->play = id;
        im.send(c);
    }
    im.log_play(spec.clip, p, false, rt.id, true, {}, id);
    return {};
}

Result<MusicChange> Audio::music_crossfade_to(World& world, Entity e, std::string_view song, std::string_view section,
                                              std::optional<MusicQuantize> quantize, float bars) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    if (!mp) return no_player_error("music.crossfadeTo");
    if (song.empty())
        return make_error("music.crossfadeTo: no song given",
                          "Pass the asset path of a *.song.json, music.crossfadeTo('music/battle.song.json').");
    if (auto ok = need_song_file("music.crossfadeTo", song); !ok) return ok.error();
    MusicRt& rt = im.music_get(world, e);
    const MusicQuantize q = quantize.value_or(mp->quantize);
    // Playing already (the transport has a song): where the crossfade will land, worked out before this call's own commands.
    const bool crossfade = rt.sent && rt.playing && !rt.first;
    MusicChange change = crossfade ? im.music_predict(rt, q) : MusicChange{};
    change.quantize = q;
    mp->song = std::string(song);
    mp->playing = true;
    rt.entry = MusicRt::Entry{};
    rt.entry.section = std::string(section);
    rt.entry.begin = true;  // never the component's startSection: that names a section of the first song
    rt.entry.quantize = quantize;
    rt.entry.bars = bars;
    const std::string target = fs::normalize(song);
    if (target == rt.song) {
        rt.sent.reset();  // the same song again: a crossfade to its start (or section)
    } else if (crossfade) {
        rt.song = target;
        im.music_request(rt, *mp);
    }
    // The source is in the cache (or loads at once on the null device): hand it over now, so that the frame above is the one it lands
    // on. Otherwise the next update does it, when the load is done, and the frame is not known yet.
    if (crossfade && rt.src) {
        std::string refusal;
        if (!im.music_hand_over(rt, *mp, &refusal)) {
            if (!refusal.empty())
                return make_error(
                    "music.crossfadeTo: cannot play '" + target + "': " + refusal,
                    "The player has stopped (audio.music_state shows the same text in `error`). Fix the song "
                    "(music.check lists its problems) or name a section it has, and play it again.");
            change = MusicChange{.quantize = q};
        }
    } else {
        change = MusicChange{.quantize = q};
    }
    return change;
}

namespace {
MusicStatus status_with(const MusicTransportState* state, const MusicRt& rt, const MusicPlayer* mp) {
    MusicStatus st = state ? MusicTransport::status_of(*state) : MusicStatus{};
    st.exists = true;
    st.ready = rt.src != nullptr;
    if (rt.src) st.sections = rt.src->map.section_names();
    st.bus = rt.busName;
    st.error = rt.error;
    // The song the player was asked for while another one is audible (a crossfade that the mixer does not have yet: the song is
    // still loading, or loaded and its command is on the way): queued, but with no frame yet. A queued jump the transport holds says more.
    // Only for a player with a component (an orphan asks for nothing), and not when the song failed to load (no load is waited for and
    // the source is still the old one).
    const bool waiting = !rt.waitKey.empty() || (rt.src && rt.src->path == rt.song);
    if (mp && st.playing && st.pendingSong.empty() && !rt.song.empty() && rt.song != st.song && waiting) {
        st.pendingSong = rt.song;
        if (rt.src && rt.src->path == rt.song) {
            const MusicMap& m = rt.src->map;
            int idx = rt.entry.section.empty() ? -1 : m.section_index(rt.entry.section);
            if (idx < 0 && !m.spans.empty()) idx = m.spans.front().section;
            if (idx >= 0 && std::size_t(idx) < m.sections.size()) st.pendingSection = m.sections[std::size_t(idx)].name;
        }
    }
    if (st.song.empty()) st.song = rt.song;
    if (mp)
        st.requestedIntensity = music_unit(mp->intensity);
    else if (rt.intensity >= 0.0f)
        st.requestedIntensity = rt.intensity;
    return st;
}
}  // namespace

MusicStatus Audio::music_status(World& world, Entity e) const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    MusicRt* rt = im.music_find(world, e);
    if (!rt) return MusicStatus{};
    const MusicPlayer* mp = world.alive(e) ? world.get<MusicPlayer>(e) : nullptr;
    return status_with(im.view(*rt).state, *rt, mp);
}

std::size_t Audio::music_bytes() const {
    Impl::Call call(*impl_);
    return impl_->music_resident_bytes();
}

Json Audio::music_cache_json() const {
    Impl::Call call(*impl_);
    Json out = Json::array();
    for (const auto& [key, song] : impl_->musicCache) {
        const MusicSource& src = *song.src;
        Json stems = Json::array();
        for (const MusicStem& s : src.stems)
            stems.push_back(Json::object({{"name", s.name}, {"bytes", s.bytes()}, {"streamed", s.stream != nullptr}}));
        out.push_back(Json::object({{"song", src.path},
                                    {"mode", src.mode},
                                    {"bytes", src.bytes()},
                                    {"streamed", src.streamed()},
                                    {"underruns", src.underrun_events()},
                                    {"stems", stems}}));
    }
    return out;
}

Json Audio::music_players() const {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    Json out = Json::array();
    auto add = [&](MusicRt& rt, bool orphan) {
        // No component here (an orphan has none): the requested intensity is the last one sent to the transport.
        Json j = status_with(im.view(rt).state, rt, nullptr).to_json();
        j["entity"] = rt.id;
        j["orphan"] = orphan;
        out.push_back(std::move(j));
    };
    for (auto& [bits, rt] : im.musicEnts) add(*rt, false);
    for (auto& rt : im.musicOrphans) add(*rt, true);
    return out;
}

// ============================================================ world driving ==

float audio_spatial_gain(AudioRolloff rolloff, float distance, float reach, float refDistance, float factor) {
    reach = std::max(reach, 1e-3f);
    const float d = std::max(distance, 0.0f);
    if (d >= reach) return 0.0f;
    factor = std::max(factor, 0.0f);
    float r = refDistance > 0.0f
                  ? refDistance
                  : (rolloff == AudioRolloff::Linear || rolloff == AudioRolloff::Curve ? 0.0f : reach / 20.0f);
    r = std::min(r, reach * 0.999f);
    const float dc = std::max(d, r);
    switch (rolloff) {
        case AudioRolloff::Inverse: return saturate(r / std::max(r + factor * (dc - r), r));
        case AudioRolloff::Exponential: return r > 0.0f ? saturate(std::pow(dc / r, -factor)) : 1.0f;
        case AudioRolloff::Linear:
        case AudioRolloff::Curve: break;
    }
    return saturate(1.0f - factor * (dc - r) / (reach - r));
}

float audio_curve_gain(const Curve& curve, float distance, float reach) {
    reach = std::max(reach, 1e-3f);
    const float d = std::max(distance, 0.0f);
    if (d >= reach) return 0.0f;
    return curve.empty() ? saturate(1.0f - d / reach) : saturate(curve.eval(d / reach));
}

float audio_hrtf_head_time(float headRadius, float speedOfSound, bool* clamped) {
    const float c = speedOfSound > 0.0f ? speedOfSound : 343.0f;  // false for NaN too
    const float lo = audio_detail::kHrtfMinHeadTime, hi = audio_detail::kHrtfMaxHeadTime;
    const float t = headRadius / c;
    const bool inside = t >= lo && t <= hi;  // false for NaN too
    if (clamped) *clamped = !inside;
    return inside ? t : (t > hi ? hi : lo);
}

float audio_hrtf_itd(float lateral, float headTime) { return audio_detail::hrtf_itd(lateral, headTime); }

float audio_cone_gain(Vec3 axis, Vec3 toListener, float innerAngle, float outerAngle, float outerGain) {
    if (innerAngle >= 360.0f || length_sq(axis) < 1e-12f || length_sq(toListener) < 1e-12f) return 1.0f;
    outerGain = saturate(outerGain);
    const float inner = std::max(innerAngle, 0.0f) * 0.5f;
    const float outer = std::max(std::min(outerAngle, 360.0f) * 0.5f, inner);
    const float c = clamp(dot(normalize(axis), normalize(toListener)), -1.0f, 1.0f);
    const float angle = std::acos(c) * (180.0f / 3.14159265358979f);  // 0 = in front, 180 = behind
    if (angle <= inner) return 1.0f;
    if (angle >= outer) return outerGain;
    return 1.0f + (outerGain - 1.0f) * (angle - inner) / (outer - inner);
}

Vec3 audio_velocity(Vec3 delta, float dt, float speedOfSound) {
    if (!(dt > 0.0f)) return {0, 0, 0};
    const Vec3 v = delta * (1.0f / dt);
    const float jump = kDopplerJumpSpeeds * std::max(speedOfSound, 1e-3f);
    if (!(length_sq(v) <= jump * jump)) return {0, 0, 0};  // also false for NaN
    return v;
}

float audio_doppler_pitch(Vec3 listenerPos, Vec3 listenerVelocity, Vec3 sourcePos, Vec3 sourceVelocity,
                          float speedOfSound, float level) {
    if (!(level > 0.0f) || !(speedOfSound > 0.0f)) return 1.0f;
    const Vec3 d = sourcePos - listenerPos;
    const float dist = length(d);
    if (!(dist > 1e-6f)) return 1.0f;
    const Vec3 u = d * (1.0f / dist);  // from the listener to the source
    const float limit = 0.9f * speedOfSound;
    const float vl = clamp(dot(listenerVelocity, u), -limit, limit);  // towards the source
    const float vs = clamp(dot(sourceVelocity, u), -limit, limit);    // away from the listener
    const float ratio = (speedOfSound + vl) / (speedOfSound + vs);
    return clamp(std::pow(ratio, std::min(level, 10.0f)), kDopplerMinPitch, kDopplerMaxPitch);
}

namespace {
// The listener spatial sounds are heard from: the first active AudioListener entity, else the primary (or first) camera.
struct ListenerPose {
    bool have = false;
    Entity entity;  // null when there is none
    Vec3 pos{}, right{1, 0, 0}, up{0, 1, 0}, forward{0, 0, -1};
    float volume = 1.0f, zoom = 1.0f;
    float speedOfSound = 343.0f;
    bool hrtf = false;  // an AudioListener entity with spatialization "hrtf" (a camera is never one)
    float headRadius = 0.0875f;
};
}  // namespace

static ListenerPose find_listener(World& world) {
    ListenerPose l;
    auto take = [&](Entity e, float vol, float zoom, float speed) {
        l.entity = e;
        l.speedOfSound = speed;
        Mat4 m = world.world_matrix(e);
        l.pos = {m.at(3, 0), m.at(3, 1), m.at(3, 2)};
        Vec3 r{m.at(0, 0), m.at(0, 1), m.at(0, 2)};
        l.right = length_sq(r) > 1e-8f ? normalize(r) : Vec3{1, 0, 0};
        // The head's other axes (the engine looks down -Z): taken from the matrix and made perpendicular to `right`.
        Vec3 u{m.at(1, 0), m.at(1, 1), m.at(1, 2)};
        Vec3 b{m.at(2, 0), m.at(2, 1), m.at(2, 2)};
        u = u - l.right * dot(u, l.right);
        l.up = length_sq(u) > 1e-8f ? normalize(u) : Vec3{0, 1, 0};
        b = b - l.right * dot(b, l.right) - l.up * dot(b, l.up);
        l.forward = length_sq(b) > 1e-8f ? normalize(b) * -1.0f : cross(l.right, l.up) * -1.0f;
        l.volume = vol;
        l.zoom = zoom > 1e-3f ? zoom : 1e-3f;
        l.have = true;
    };
    world.each<AudioListener>([&](Entity e, AudioListener& al) {
        if (!l.have && world.active_in_hierarchy(e)) {
            take(e, al.volume, al.zoom, al.speedOfSound);
            l.hrtf = al.spatialization == AudioSpatialization::Hrtf;
            l.headRadius = al.headRadius;
        }
    });
    if (!l.have) {
        // The first camera drawn (the lowest depth of the primary ones; a split screen has several), else any camera.
        Entity first = kNullEntity, primary = kNullEntity;
        int primaryDepth = 0;
        world.each<Camera>([&](Entity e, Camera& c) {
            if (!world.active_in_hierarchy(e) || !c.renderTarget.empty())
                return;  // a render-target camera is no listener
            if (c.primary) {
                if (primary.is_null() || c.depth < primaryDepth) {
                    primary = e;
                    primaryDepth = c.depth;
                }
            } else if (first.is_null()) {
                first = e;
            }
        });
        if (!primary.is_null())
            take(primary, 1.0f, 1.0f, 343.0f);
        else if (!first.is_null())
            take(first, 1.0f, 1.0f, 343.0f);
    }
    return l;
}

VoiceId Audio::play_at(World& world, std::string_view clipPath, const PlayParams& params, Vec3 position, float range,
                       AudioRolloff rolloff, float refDistance, float rolloffFactor, bool* outOfRange) {
    SpatialSound sound;
    sound.range = range;
    sound.rolloff = rolloff;
    sound.refDistance = refDistance;
    sound.rolloffFactor = rolloffFactor;
    return play_at(world, clipPath, params, position, sound, outOfRange);
}

// The head time of an HRTF listener, with the warning (once per pair of values) when its headRadius and speedOfSound make a head the
// model does not take.
static float listener_head_time(const ListenerPose& l, HrtfWarned& warned) {
    bool clamped = false;
    const float t = audio_hrtf_head_time(l.headRadius, l.speedOfSound, &clamped);
    if (clamped && !warned.is(l.headRadius, l.speedOfSound)) {
        warned = {l.headRadius, l.speedOfSound, true};
        const float c = l.speedOfSound > 0.0f ? l.speedOfSound : 343.0f;
        FA_WARN(
            "audio",
            "AudioListener.headRadius {} with speedOfSound {} is a head of {:.3f} m at 343 m/s, and the head model "
            "takes "
            "{} to {} m; using {:.3f} m (hint: headRadius / speedOfSound is the head's size in seconds, 0.000255 for a "
            "human head: in a world of meters leave headRadius at 0.0875, in another unit set it to speedOfSound * "
            "0.000255)",
            l.headRadius, l.speedOfSound, l.headRadius / c * 343.0f, kHrtfMinHeadRadius, kHrtfMaxHeadRadius,
            t * 343.0f);
    }
    return t;
}

// Where `source` is in the head frame of the HRTF listener `l`: the aim the head model takes. A sound inside the head (nearer than
// its radius) is pulled towards the middle. Off when the listener is not an HRTF one or the device is not stereo (a mono output
// would add the two ears together: comb filters).
static HrtfAim hrtf_aim(const ListenerPose& l, Vec3 source, int deviceChannels, HrtfWarned& warned) {
    HrtfAim aim;
    // Two channels exactly: the model makes the two ears of headphones. A mono output would add them together (comb filters) and
    // a 5.1 or 7.1 one has speakers, which the model would feed with its ears through the two front ones.
    if (!l.hrtf || deviceChannels != 2) return aim;
    aim.on = true;
    aim.headTime = listener_head_time(l, warned);
    const Vec3 d = source - l.pos;
    const float dist = length(d);
    if (!(dist > 1e-6f))
        return aim;  // at the head (or a place that is not a number): straight ahead, no difference between the ears
    const Vec3 u = d * (1.0f / dist);
    const float c = l.speedOfSound > 0.0f ? l.speedOfSound : 343.0f;
    const float inside =
        std::min(1.0f, dist / std::max(aim.headTime * c, 1e-6f));  // the head the model uses, in world units
    // A listener or a source with an infinite coordinate gives NaN here (an infinity over an infinity): that is the centre, not an aim
    // that would poison the voice's delay for good.
    const auto finite = [](float x, float fallback) { return std::isfinite(x) ? x : fallback; };
    aim.side = finite(dot(u, l.right) * inside, 0.0f);
    aim.front = finite(dot(u, l.forward), 1.0f);
    return aim;
}

VoiceId Audio::play_at(World& world, std::string_view clipPath, const PlayParams& params, Vec3 position,
                       const SpatialSound& sound, bool* outOfRange) {
    if (outOfRange) *outOfRange = false;
    Impl::Call call(*impl_);  // the play and what follows it (a low-pass) reach the mixer together
    Impl& im = *impl_;
    const ListenerPose l = find_listener(world);
    PlayParams p = params;
    SpatialShot shot;
    float lowpass = 0.0f, occMul = 1.0f;
    const HrtfAim aim = l.have ? hrtf_aim(l, position, im.deviceChannels, im.hrtfWarned) : HrtfAim{};
    const bool follows = l.have && (sound.dopplerLevel > 0.0f || sound.occlusion || aim.on);
    if (l.have) {
        // The same model as an AudioSource with spatial = true (update() below).
        const Vec3 d = position - l.pos;
        const float reach = std::max(sound.range, 1e-3f) * l.zoom;
        if (length(d) >= reach) {
            if (outOfRange) *outOfRange = true;
            return 0;
        }  // out of range: no voice taken (a quiet sound in range still gets an id)
        const float gain =
            sound.rolloff == AudioRolloff::Curve
                ? audio_curve_gain(sound.rolloffCurve, length(d), reach)
                : audio_spatial_gain(sound.rolloff, length(d), reach, sound.refDistance * l.zoom, sound.rolloffFactor);
        const float cone =
            audio_cone_gain(sound.direction, -d, sound.coneInnerAngle, sound.coneOuterAngle, sound.coneOuterGain);
        p.volume = params.volume * gain * cone * l.volume;
        p.pan = finite_or(clamp(dot(d, l.right) / (reach * 0.5f), -1.0f, 1.0f), 0.0f);
        p.volume = finite_or(p.volume, 0.0f);
        if (follows) {
            shot.pos = position;
            shot.vel = sound.velocity;
            shot.level = clamp(sound.dopplerLevel, 0.0f, 10.0f);
            shot.basePitch = params.pitch;
            shot.occlusion = sound.occlusion;
            shot.mask = sound.occlusionMask;
            shot.occGain = saturate(sound.occlusionGain);
            shot.occLowpass = sound.occlusionLowpass;
            if (shot.level > 0.0f) {  // a new sound has no earlier pitch to glide from
                shot.dopp.logPitch = std::log(
                    audio_doppler_pitch(l.pos, im.listenerVel, position, shot.vel, l.speedOfSound, shot.level));
                p.pitch = params.pitch * std::exp(shot.dopp.logPitch);
            }
            if (shot.occlusion) {
                const AudioOcclusionRay ray{l.pos, position, kNullEntity, l.entity, shot.mask};
                const float amount =
                    occlusion_step(shot.occl, true, world, im.occlusionProbe, ray, 0.0f, im.rayBudget, im.rayReserved);
                if (amount > 0.0f) {
                    occMul = 1.0f + (shot.occGain - 1.0f) * amount;
                    lowpass = occlusion_cutoff(amount, shot.occLowpass);
                }
            }
        }
    }
    const VoiceId id = im.start(clipPath, p, "");
    if (id != 0 && follows) {
        if (aim.on) {  // heard through the head model, which then follows the listener (update() below)
            if (GameVoice* gv = im.live_voice(id)) {
                gv->hrtf = aim;
                im.send_hrtf(id, aim);
            }
        }
        if (lowpass > 0.0f || occMul != 1.0f) {
            if (GameVoice* gv = im.live_voice(id)) {
                gv->lowpass = lowpass;
                gv->occGain = occMul;
                im.send_shaping(id, gv->pitch, lowpass, occMul);
            }
        }
        shot.voice = id;
        im.drop_shot(id);  // a loop taken up again after a restore may still be followed
        if (im.shots.size() < kMaxShots) {
            im.shots.push_back(std::move(shot));
        } else if (!im.shotCapWarned) {
            im.shotCapWarned = true;
            FA_WARN("audio",
                    "{} sounds played at a place are being followed already (the most there can be): this one and the "
                    "next ones "
                    "keep the doppler pitch, the occlusion and the head model they started with until they end "
                    "(hint: sounds played at a place that follow the listener are short; a looping one belongs on an "
                    "AudioSource "
                    "with spatial: true, which has no such limit)",
                    kMaxShots);
        }
    }
    return id;
}

void Audio::set_voice_at(World& world, VoiceId voice, Vec3 position, float volume, float pitch, float range) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    voice = im.resolve(voice);
    GameVoice* v = im.live_voice(voice);
    if (!v) return;
    const ListenerPose l = find_listener(world);
    float gain = 1.0f, pan = 0.0f;
    if (l.have) {  // the attenuation and pan of play_at with a linear rolloff
        const Vec3 d = position - l.pos;
        const float reach = std::max(range, 1e-3f) * l.zoom;
        gain = l.volume * audio_spatial_gain(AudioRolloff::Linear, length(d), reach, 0.0f, 1.0f);
        pan = clamp(dot(d, l.right) / (reach * 0.5f), -1.0f, 1.0f);
    }
    v->volume = std::max(finite_or(volume * gain, 0.0f), 0.0f);
    v->pitch = finite_or(pitch, 1.0f);
    v->pan = finite_or(pan, 0.0f);
    im.send_params(voice, v->volume, v->pitch, v->pan, v->lowpass, true);
}

void Audio::set_occlusion_probe(AudioOcclusionProbe probe) {
    Impl::Call call(*impl_);
    impl_->occlusionProbe = std::move(probe);
}

void Audio::update(World& world, float dt) {
    Impl::Call call(*impl_);
    Impl& im = *impl_;
    if (!im.inited) return;
    if (im.autoAdvance) im.advance(dt);
    im.pump();

    if (im.lastWorld != &world) {
        for (auto& [k, ea] : im.ents)
            if (ea.voice) stop(ea.voice);
        im.ents.clear();
        for (auto& [k, ev] : im.videos)
            if (ev.voice) stop(ev.voice);
        im.videos.clear();
        im.shots.clear();
        im.shotCapWarned = false;  // the new world's sounds can fill the cap again, and that is told again
        im.haveLastListener = false;
        im.listenerVel = {0, 0, 0};
        im.lastWorld = &world;
    }
    ++im.stamp;
    im.plan_occlusion_rays(dt);

    // ---- sounds that game feel actions (clip events, feel.do) queued since the last frame: one-shots on their bus
    for (const FeelSound& fs : feel_take_sounds(world)) {
        FeelState& feel = world.feel();
        if (feel.failedSounds.count(fs.options.path))
            continue;  // it failed before in this scene (said once): not decoded and searched for again
        PlayParams pp;
        pp.volume = fs.options.volume;
        pp.pitch = fs.options.pitch;
        pp.pan = fs.options.pan;
        pp.bus = fs.options.bus;
        bool rejected = false;  // a full mixer refusing it is no failure of the file
        if (im.start(fs.options.path, pp, fs.source, &rejected) == 0 && !rejected && feel.failedSounds.size() < 256)
            feel.failedSounds.insert(fs.options.path);
    }
    // ---- listener: AudioListener entity, else the primary (or first) camera
    const ListenerPose listener = find_listener(world);
    const bool haveListener = listener.have;
    const Vec3 lpos = listener.pos, lright = listener.right;
    const float lvol = listener.volume, lzoom = listener.zoom;
    // The listener's velocity (doppler): its move since the last update over dt. Nothing the first time, and nothing for a jump
    // (another listener, a scene change).
    if (haveListener) {
        if (dt > 0.0f) {
            im.listenerVel = im.haveLastListener ? audio_velocity(lpos - im.lastListenerPos, dt, listener.speedOfSound)
                                                 : Vec3{0, 0, 0};
            im.lastListenerPos = lpos;
            im.haveLastListener = true;
        }
    } else {
        im.haveLastListener = false;
        im.listenerVel = {0, 0, 0};
    }
    const Vec3 lvel = im.listenerVel;
    const float lspeed = listener.speedOfSound;

    // ---- AudioSource components
    for (Entity e : world.entities_with(&World::type_of<AudioSource>())) {
        if (!world.alive(e)) continue;
        AudioSource* src = world.get<AudioSource>(e);
        if (!src) continue;
        auto it = im.ents.find(e.bits());
        if (it != im.ents.end() && it->second.id != world.id_of(e)) {  // slot reused after World::clear()
            if (it->second.voice) stop(it->second.voice);
            im.drop_grant(it->second.occl);
            im.ents.erase(it);
            it = im.ents.end();
        }
        if (it == im.ents.end()) {
            EntityAudio ea;
            ea.e = e;
            ea.id = world.id_of(e);
            it = im.ents.emplace(e.bits(), std::move(ea)).first;
        }
        EntityAudio& ea = it->second;
        ea.seen = im.stamp;

        if (!world.active_in_hierarchy(e)) {
            if (ea.voice) {
                stop(ea.voice);
                ea.voice = 0;
                src->playing = false;
            }
            // Where it was and what a ray said are of the time before: a source that is switched on again after it moved would
            // otherwise have a velocity over the whole gap (a blip of pitch) and a stale answer.
            ea.dopp = DopplerTrack{};
            im.drop_grant(ea.occl);
            ea.occl = OcclusionTrack{};
            continue;
        }
        if (!ea.started) {
            ea.started = true;
            if (src->playOnStart) src->playing = true;
        }
        if (ea.voice != 0 && !is_playing(ea.voice)) {  // clip ended on its own
            ea.voice = 0;
            src->playing = false;
        }
        if (ea.voice != 0 && ea.clip != src->clip) {  // clip swapped by gameplay: restart with the new one
            stop(ea.voice);
            ea.voice = 0;
        }
        if (!src->playing && ea.voice != 0) {
            stop(ea.voice);
            ea.voice = 0;
        }

        float gain = 1.0f, pan = 0.0f, dopplerFactor = 1.0f, lowpassHz = 0.0f;
        HrtfAim aim;
        if (src->spatial && haveListener) {
            const Vec3 spos = world.world_position(e);
            aim = hrtf_aim(listener, spos, im.deviceChannels, im.hrtfWarned);
            Vec3 d = spos - lpos;
            // The listener's zoom stretches the distance a sound is heard at: a zoom of 2 doubles the reach (and the pan's span).
            float range = std::max(src->range, 1e-3f) * lzoom;
            if (src->rolloff == AudioRolloff::Curve) {
                if (!ea.curveOk || ea.curveSrc != src->rolloffCurve) {  // parse again only when the field changed
                    ea.curveSrc = src->rolloffCurve;
                    ea.curveOk = true;
                    ea.curve = Curve{};
                    if (!src->rolloffCurve.is_null() && !(src->rolloffCurve.is_array() && src->rolloffCurve.empty())) {
                        Result<Curve> parsed = Curve::parse(src->rolloffCurve, "AudioSource.rolloffCurve");
                        if (parsed)
                            ea.curve = std::move(*parsed);
                        else
                            FA_WARN("audio", "{} ({}); the sound falls off linearly instead", parsed.error().message,
                                    parsed.error().hint);
                    }
                }
                gain = audio_curve_gain(ea.curve, length(d), range);
            } else {
                gain = audio_spatial_gain(src->rolloff, length(d), range, src->refDistance * lzoom, src->rolloffFactor);
            }
            if (src->coneInnerAngle < 360.0f && length_sq(src->coneAxis) > 1e-12f) {
                const Mat4 m = world.world_matrix(e);
                const Vec3 a = src->coneAxis;
                const Vec3 axis{a.x * m.at(0, 0) + a.y * m.at(1, 0) + a.z * m.at(2, 0),
                                a.x * m.at(0, 1) + a.y * m.at(1, 1) + a.z * m.at(2, 1),
                                a.x * m.at(0, 2) + a.y * m.at(1, 2) + a.z * m.at(2, 2)};
                gain *= audio_cone_gain(axis, -d, src->coneInnerAngle, src->coneOuterAngle, src->coneOuterGain);
            }
            pan = clamp(dot(d, lright) / (range * 0.5f), -1.0f, 1.0f);
            gain = finite_or(gain, 0.0f);  // a source at a place that is no place is silent, not a NaN in the mixer
            pan = finite_or(pan, 0.0f);
            // Doppler: the source's velocity is its move since the last frame (RigidBody is not read), the pitch follows it smoothly.
            if (src->dopplerLevel > 0.0f) {
                const Vec3 svel = ea.dopp.have ? audio_velocity(spos - ea.dopp.prev, dt, lspeed) : Vec3{0, 0, 0};
                dopplerFactor = doppler_step(ea.dopp, lpos, lvel, lspeed, spos, svel, src->dopplerLevel, dt);
            } else {
                ea.dopp.logPitch = 0.0f;
            }
            ea.dopp.prev = spos;
            ea.dopp.have = true;
            // Occlusion: asks the probe (a few rays per frame, see kAudioOcclusionRaysPerFrame) while the sound is audible.
            const AudioOcclusionRay ray{lpos, spos, e, listener.entity, src->occlusionMask};
            const float blocked =
                occlusion_step(ea.occl, src->occlusion && src->playing && !src->clip.empty() && gain > 0.0f, world,
                               im.occlusionProbe, ray, dt, im.rayBudget, im.rayReserved);
            if (blocked > 0.0f) {
                gain *= 1.0f + (saturate(src->occlusionGain) - 1.0f) * blocked;
                lowpassHz = occlusion_cutoff(blocked, src->occlusionLowpass);
            }
        } else {
            ea.dopp = DopplerTrack{};
            im.drop_grant(ea.occl);
            ea.occl = OcclusionTrack{};
        }
        const float volume = src->volume * gain * (haveListener ? lvol : 1.0f);

        if (src->playing && ea.voice == 0) {
            if (src->clip.empty()) {
                src->playing = false;
            } else {
                PlayParams p;
                p.volume = volume;
                p.pitch = src->pitch * dopplerFactor;
                p.pan = pan;
                p.loop = src->loop;
                p.priority = src->priority;
                std::string clip = src->clip;
                if (src->variants >= 2) {
                    // The world RNG's state (not a draw: gameplay's random numbers are untouched), the entity's id and the play
                    // count seed a private generator, so a run with the same seed hears the same takes.
                    std::uint64_t h = 1469598103934665603ull;
                    for (char c : ea.id) h = (h ^ std::uint8_t(c)) * 1099511628211ull;
                    Rng pick(world.rng().state() ^ h ^ (std::uint64_t(++ea.plays) * 0x9E3779B97F4A7C15ull));
                    const int count = std::min<int>(src->variants, 64);
                    int variant = ea.lastVariant >= 1 && ea.lastVariant <= count ? pick.range_int(1, count - 1)
                                                                                 : pick.range_int(1, count);
                    if (ea.lastVariant >= 1 && ea.lastVariant <= count && variant >= ea.lastVariant) ++variant;
                    ea.lastVariant = variant;
                    clip = sfx_variant_path(src->clip, variant, count);
                }
                ea.voice = im.start(clip, p, ea.id);
                ea.clip = src->clip;
                if (ea.voice == 0) {
                    src->playing = false;  // load failed, or a full mixer refused it (both logged)
                } else {
                    if (lowpassHz > 0.0f) {  // a sound that starts behind a wall starts muffled
                        if (GameVoice* v = im.live_voice(ea.voice)) {
                            v->lowpass = lowpassHz;
                            im.send_params(ea.voice, v->volume, v->pitch, v->pan, lowpassHz);
                        }
                    }
                    if (aim.on) {
                        if (GameVoice* v = im.live_voice(ea.voice)) {
                            v->hrtf = aim;
                            im.send_hrtf(ea.voice, aim);
                        }
                    }
                }
            }
        } else if (ea.voice != 0) {
            if (GameVoice* v = im.live_voice(ea.voice)) {
                const float vol = std::max(volume, 0.0f), pitch = std::max(src->pitch * dopplerFactor, 0.001f);
                if (vol != v->volume || pitch != v->pitch || pan != v->pan || lowpassHz != v->lowpass) {
                    // a command only for what changed
                    v->volume = vol;
                    v->pitch = pitch;
                    v->pan = pan;
                    v->lowpass = lowpassHz;
                    im.send_params(ea.voice, vol, pitch, pan, lowpassHz, true);
                }
                if (!(aim == v->hrtf)) {
                    v->hrtf = aim;
                    im.send_hrtf(ea.voice, aim);
                }
            }
        }
    }
    // ---- sounds played at a place (audio.play with a position) that doppler or occlusion follow: their place does not move,
    // their `velocity` is the one they were given, the listener's is the one measured above
    for (auto it = im.shots.begin(); it != im.shots.end();) {
        SpatialShot& sh = *it;
        GameVoice* v = sh.voice != 0 && is_playing(sh.voice) ? im.live_voice(sh.voice) : nullptr;
        if (!v) {
            im.drop_grant(sh.occl);
            it = im.shots.erase(it);
            continue;
        }
        float factor = 1.0f, lowpassHz = 0.0f, occlusionGain = 1.0f;
        // The head model follows the listener (a sound played at a place does not move, but the head does).
        const HrtfAim aim = haveListener ? hrtf_aim(listener, sh.pos, im.deviceChannels, im.hrtfWarned) : HrtfAim{};
        if (!(aim == v->hrtf)) {
            v->hrtf = aim;
            im.send_hrtf(sh.voice, aim);
        }
        if (haveListener) {
            if (sh.level > 0.0f) factor = doppler_step(sh.dopp, lpos, lvel, lspeed, sh.pos, sh.vel, sh.level, dt);
            const AudioOcclusionRay ray{lpos, sh.pos, kNullEntity, listener.entity, sh.mask};
            const float blocked =
                occlusion_step(sh.occl, sh.occlusion, world, im.occlusionProbe, ray, dt, im.rayBudget, im.rayReserved);
            if (blocked > 0.0f) {
                occlusionGain = 1.0f + (sh.occGain - 1.0f) * blocked;
                lowpassHz = occlusion_cutoff(blocked, sh.occLowpass);
            }
        }
        // The voice's volume stays what the script made it (set_voice_volume, a fade running in the mixer): occlusion
        // multiplies it by a gain of its own.
        const float gain = std::max(occlusionGain, 0.0f), pitch = std::max(sh.basePitch * factor, 0.001f);
        if (gain != v->occGain || pitch != v->pitch || lowpassHz != v->lowpass) {
            v->occGain = gain;
            v->pitch = pitch;
            v->lowpass = lowpassHz;
            im.send_shaping(sh.voice, pitch, lowpassHz, gain, true);
        }
        ++it;
    }
    // sweep entities that disappeared (destroyed or component removed)
    for (auto it = im.ents.begin(); it != im.ents.end();) {
        if (it->second.seen != im.stamp) {
            if (it->second.voice) stop(it->second.voice);
            im.drop_grant(it->second.occl);
            it = im.ents.erase(it);
        } else {
            ++it;
        }
    }

    // ---- Video components: their sound goes to a PCM voice on the Video's bus. The decoder (advanced by update_videos from
    // the game clock) releases samples up to a short lead after its position, so a paused game goes silent.
    for (Entity e : world.entities_with<Video>()) {
        if (!world.alive(e)) continue;
        Video* vid = world.get<Video>(e);
        if (!vid) continue;
        auto it = im.videos.find(e.bits());
        if (it != im.videos.end() && it->second.id != world.id_of(e)) {  // slot reused after World::clear()
            if (it->second.voice) stop(it->second.voice);
            im.videos.erase(it);
            it = im.videos.end();
        }
        if (it == im.videos.end()) {
            EntityVideo ev;
            ev.id = world.id_of(e);
            it = im.videos.emplace(e.bits(), std::move(ev)).first;
        }
        EntityVideo& ev = it->second;
        ev.seen = im.stamp;
        const std::shared_ptr<VideoDecoder>& dec = vid->rt.decoder;
        const bool live = world.active_in_hierarchy(e) && dec && dec->info().hasAudio;
        if (ev.voice != 0 && (!live || ev.decoder != dec || !is_playing(ev.voice))) {
            stop(ev.voice);
            ev.voice = 0;
        }
        if (!live) {
            ev.decoder.reset();
            continue;
        }
        if (ev.voice == 0) {
            PlayParams p;
            p.volume = vid->volume;
            p.loop = true;
            p.priority = kVideoPriority;  // above a default sound when the mixer is full
            p.bus = vid->bus;
            ev.voice = open_pcm_voice(dec->info().sampleRate, p, vid->path, ev.id);
            ev.decoder = dec;
            ev.epoch = dec->audio_epoch();
            ev.bus = vid->bus;
            if (ev.voice == 0) continue;
        }
        if (ev.epoch != dec->audio_epoch()) {  // a seek or a loop restart: what waits belongs to the old position
            ev.epoch = dec->audio_epoch();
            clear_pcm(ev.voice);
        }
        if (ev.bus != vid->bus) {
            ev.bus = vid->bus;
            set_voice_bus(ev.voice, vid->bus);
        }
        set_voice_volume(ev.voice, vid->volume, 0.0f, false);  // the video's own per-frame level is not a script's call
        im.videoScratch.clear();
        const std::size_t frames = dec->take_audio(0.08, im.videoScratch);
        if (frames > 0) push_pcm(ev.voice, im.videoScratch.data(), frames);
    }
    for (auto it = im.videos.begin(); it != im.videos.end();) {  // destroyed entities or removed components
        if (it->second.seen != im.stamp) {
            if (it->second.voice) stop(it->second.voice);
            it = im.videos.erase(it);
        } else {
            ++it;
        }
    }

    // ---- MusicPlayer components
    im.music_update(world);

    // ---- scene music (only reacts to changes, so scripts may still call play_music themselves)
    const SceneSettings& ss = world.settings();
    if (ss.music != im.sceneMusic) {
        im.sceneMusic = ss.music;
        im.sceneMusicVolume = ss.musicVolume;
        if (ss.music.empty()) {
            stop_music(0.5f);
        } else {
            // a persisted track that is the scene's own music stays persisted
            const bool keep = im.musicPersist && im.musicPath == fs::normalize(ss.music);
            play_music(ss.music, ss.musicVolume, 0.5f, keep);
        }
    } else if (!ss.music.empty() && ss.musicVolume != im.sceneMusicVolume) {
        im.sceneMusicVolume = ss.musicVolume;
        if (GameVoice* v = im.live_voice(im.musicVoice)) {
            const float vol = std::max(ss.musicVolume, 0.0f);
            const VoiceId id = im.musicVoice;
            v->volume = vol;
            im.send(Impl::make(CmdKind::Keep, [id, vol](Mixer& m, Cmd&) {
                if (MixVoice* mv = m.find_voice(id)) {
                    mv->volume = vol;
                    mv->volFrames = 0;
                }
            }));
        }
    }
    im.rayReserved = 0;
    im.rayBudget =
        kAudioOcclusionRaysPerFrame;  // scripts that play a sound at a place before the next update may use these
}

// ============================================================ test access ==

void AudioTestAccess::use_manual_device(Audio& audio, int rate) {
    Audio::Impl& im = *audio.impl_;
    Audio::Impl::Call call(im);
    im.settle();
    im.mixer.armed.store(false, std::memory_order_release);
    im.deviceRate = rate > 0 ? rate : kRate;
    im.mixer.set_device_rate(im.deviceRate);
    im.device = true;
    im.manual = true;
    im.autoAdvance = false;
    im.mixer.set_sync_fill(false);
    // Release: as in init(), the rate and the fill mode are visible to the render() that sees `armed`.
    im.mixer.armed.store(true, std::memory_order_release);
}

void AudioTestAccess::use_device_backend(Audio& audio, std::function<bool(int&, int&)> open,
                                         std::function<void()> close) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->demand.open = std::move(open);
    audio.impl_->demand.close = std::move(close);
}

void AudioTestAccess::set_device_retry(Audio& audio, double seconds) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->demand.retrySeconds = seconds;
}

void AudioTestAccess::render(Audio& audio, float* out, int frames, int channels) {
    audio.impl_->mixer.render(out, frames, channels);
}

std::recursive_mutex& AudioTestAccess::api_mutex(Audio& audio) { return audio.impl_->apiMu; }

float AudioTestAccess::voice_lowpass(Audio& audio, VoiceId voice) {
    Audio::Impl::Call call(*audio.impl_);
    const GameVoice* v = audio.impl_->live_voice(voice);
    return v ? v->lowpass : -1.0f;
}

float AudioTestAccess::voice_occlusion_gain(Audio& audio, VoiceId voice) {
    Audio::Impl::Call call(*audio.impl_);
    const GameVoice* v = audio.impl_->live_voice(voice);
    return v ? v->occGain : -1.0f;
}

bool AudioTestAccess::voice_hrtf(Audio& audio, VoiceId voice) {
    Audio::Impl::Call call(*audio.impl_);
    const GameVoice* v = audio.impl_->live_voice(voice);
    return v && v->hrtf.on;
}

void AudioTestAccess::set_device_channels(Audio& audio, int channels) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->deviceChannels = channels;
}

void AudioTestAccess::set_voice_lowpass(Audio& audio, VoiceId voice, float hz) {
    Audio::Impl::Call call(*audio.impl_);
    if (GameVoice* v = audio.impl_->live_voice(voice)) {
        v->lowpass = hz;
        audio.impl_->send_params(voice, v->volume, v->pitch, v->pan, hz);
    }
}

void AudioTestAccess::set_music_cache_budget(Audio& audio, std::size_t bytes) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->musicCacheBudget = bytes;
}

void AudioTestAccess::set_stream_service(Audio& audio, bool on) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->streamService = on;
}

std::vector<std::shared_ptr<audio_detail::MusicStemStream>> AudioTestAccess::music_streams(Audio& audio) {
    Audio::Impl::Call call(*audio.impl_);
    std::vector<std::shared_ptr<audio_detail::MusicStemStream>> out;
    for (const auto& [key, song] : audio.impl_->musicCache)
        for (const MusicStem& s : song.src->stems)
            if (s.stream) out.push_back(s.stream);
    return out;
}

bool AudioTestAccess::music_service_pass(Audio& audio) {
    return audio.impl_->music_service_pass();
}  // no API lock, as the service thread

void AudioTestAccess::set_claim_wait_limit(Audio& audio, int milliseconds) {
    for (const auto& s : music_streams(audio)) s->set_claim_wait_limit(milliseconds);
}

void AudioTestAccess::start_music_thread(Audio& audio) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->start_music_service();
}

void AudioTestAccess::pump(Audio& audio) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->pump();
}

std::size_t AudioTestAccess::mirror_voices(Audio& audio) {
    Audio::Impl::Call call(*audio.impl_);
    audio.impl_->sync_in();
    return audio.impl_->voices.size();
}

double AudioTestAccess::voice_position(Audio& audio, VoiceId voice) {
    Audio::Impl::Call call(*audio.impl_);
    const MixVoice* v = audio.impl_->mixer.find_voice(voice);
    return v ? v->pos : -1.0;
}

std::size_t AudioTestAccess::staged_commands(Audio& audio) {
    Audio::Impl::Call call(*audio.impl_);
    return audio.impl_->staged.size();
}

void AudioTestAccess::stage_keeps(Audio& audio, std::size_t count) {
    Audio::Impl::Call call(*audio.impl_);
    for (std::size_t i = 0; i < count; ++i) audio.impl_->send(Audio::Impl::make(CmdKind::Keep, [](Mixer&, Cmd&) {}));
}

bool AudioTestAccess::music_loop(Audio& audio, World& world, Entity e) {
    Audio::Impl::Call call(*audio.impl_);
    const MusicRt* rt = audio.impl_->music_find(world, e);
    return rt && rt->ch && rt->ch->tr.loop();
}

int AudioTestAccess::music_channel_bus(Audio& audio, World& world, Entity e) {
    Audio::Impl::Call call(*audio.impl_);
    const MusicRt* rt = audio.impl_->music_find(world, e);
    return rt && rt->ch ? rt->ch->bus : -1;
}

std::vector<std::pair<std::string, std::size_t>> AudioTestAccess::music_cache(Audio& audio) {
    Audio::Impl::Call call(*audio.impl_);
    std::vector<std::pair<std::string, std::size_t>> out;
    for (const auto& [key, song] : audio.impl_->musicCache) out.emplace_back(key, song.src->bytes());
    return out;
}

void AudioTestAccess::put_music_source(Audio& audio, std::shared_ptr<const MusicSource> src) {
    Audio::Impl::Call call(*audio.impl_);
    Audio::Impl& im = *audio.impl_;
    const std::string key = music_cache_key(src->path, src->mode == "stems" ? MusicMode::Stems : MusicMode::Live);
    im.musicCache[key] = CachedSong{std::move(src), ++im.musicUse};
}

}  // namespace fa
