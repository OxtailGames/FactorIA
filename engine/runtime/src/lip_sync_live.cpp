// LipSync mode live (M108): the mouth follows the voice that plays on `LipSync.source` right now, read from a tap of the mixer
// (Audio::set_voice_tap / read_voice_tap) and turned into visemes by the frame features of fa/audio/visemes.h. Presentation only:
// the samples a step reads depend on when the audio device mixed its last block, so nothing deterministic may follow them.
// docs/animation/ANIMATION_FACES.md, "Live lip sync".
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "fa/core/log.h"

namespace fa {

namespace {

// Samples analysed per step: 32 ms of the device's rate (1536 at 48 kHz, 1411 at 44.1 kHz), what VisemeBandAnalyzer reads best,
// at most what one read of the tap gives. Constant while the device keeps its rate, so the analyzer keeps its window (it
// rebuilds it when the count changes). A tap that holds fewer samples (just set) is padded with silence in front.
constexpr double kLiveWindowSeconds = 0.032;
constexpr std::size_t kMinLiveWindow = 256;
// A tap whose count of mixed samples does not move for this long is a mixer that stopped (paused audio, a stuck callback, a lost
// or changed output device): its last samples are old and the mouth goes to rest instead of freezing on a viseme. The count
// moves one device block at a time, so a device with big blocks (4096 frames, 93 ms at 44.1 kHz) waits for two of its
// blocks instead.
constexpr double kStaleSeconds = 0.1;

std::size_t live_window(int rate) {
    if (rate <= 0) return kMinLiveWindow;
    const double n = double(rate) * kLiveWindowSeconds;
    return std::clamp(std::size_t(n), kMinLiveWindow, Audio::kMaxVoiceTapRead);
}

// Gives the tap of `voice` back unless another live LipSync (not `self`) listens to the same voice: two mouths on one source share
// one tap, and the one that stops listening must not shut it under the other.
void release_tap(Engine::Impl& I, VoiceId voice, std::uint64_t self) {
    if (!voice) return;
    for (const auto& [key, other] : I.liveLipSync)
        if (key != self && other.voice == voice) return;
    I.audio.set_voice_tap(voice, false);
}

bool hear(Engine::Impl& I, World& world, Entity e, const LipSync& lip, VisemeWeights& out) {
    auto it = I.liveLipSync.find(e.bits());
    if (it != I.liveLipSync.end() && it->second.id != world.id_of(e)) {  // the slot of an entity that is gone
        release_tap(I, it->second.voice, e.bits());
        I.liveLipSync.erase(it);
        it = I.liveLipSync.end();
    }
    if (it == I.liveLipSync.end()) {
        Engine::Impl::LiveLipSync fresh;
        fresh.id = world.id_of(e);
        fresh.analyzer = std::make_unique<VisemeBandAnalyzer>();
        it = I.liveLipSync.emplace(e.bits(), std::move(fresh)).first;
    }
    Engine::Impl::LiveLipSync& live = it->second;
    live.seen = I.liveLipSyncStep;

    // The voice of the source now: a new sound of the same AudioSource is a new voice, and the old one gave its tap back when it ended.
    const VoiceId voice = lip.source.is_null() ? 0 : I.audio.source_voice(world, lip.source);
    if (voice != live.voice) {
        const VoiceId old = live.voice;
        live.voice = voice;
        release_tap(I, old, e.bits());
        live.havePrev = false;
        live.mixed = 0;
        live.staleSteps = 0;
        live.lastBlock = 0;
    }
    if (!voice) return false;
    if (!I.audio.set_voice_tap(voice,
                               true)) {  // asked every step: a tap that was full frees up when another voice ends
        if (!live.warnedFull) {
            live.warnedFull = true;
            FA_WARN("scene",
                    "entity '{}': LipSync mode live cannot hear its voice: {} voices are already tapped (one per live "
                    "LipSync "
                    "that speaks). The mouth stays at rest until one of them ends.",
                    live.id, Audio::kMaxVoiceTaps);
        }
        return false;
    }
    live.warnedFull = false;

    std::vector<float>& buf = I.liveLipSyncSamples;
    buf.assign(Audio::kMaxVoiceTapRead, 0.0f);  // made once: assign() keeps the capacity
    int rate = 0;
    std::uint64_t mixed = 0;
    const std::size_t got = I.audio.read_voice_tap(voice, buf.data(), buf.size(), rate, &mixed);
    if (got == 0) return false;  // nothing mixed since the tap was set (or no audio at all)
    // The mixer's count of samples did not move: it is not running, and `buf` holds what it made before it stopped.
    if (live.mixed != 0 && mixed == live.mixed) {
        const double block = rate > 0 ? 2.0 * double(live.lastBlock) / double(rate) : 0.0;
        const int limit = std::max(2, int(std::ceil(std::max(kStaleSeconds, block) / std::max(I.fixedDt, 1e-6))));
        live.staleSteps = std::min(live.staleSteps + 1, limit);
        if (live.staleSteps >= limit) return false;
    } else {
        live.staleSteps = 0;
        if (live.mixed != 0 && mixed > live.mixed)
            live.lastBlock = std::min<std::uint64_t>(mixed - live.mixed, 1u << 20);
    }
    live.mixed = mixed;
    const std::size_t window = live_window(rate);
    if (got >= window) {  // the newest `window` samples, at the front
        std::move(buf.begin() + std::ptrdiff_t(got - window), buf.begin() + std::ptrdiff_t(got), buf.begin());
    } else {  // the newest samples at the end of the window, silence before them
        std::move_backward(buf.begin(), buf.begin() + std::ptrdiff_t(got), buf.begin() + std::ptrdiff_t(window));
        std::fill(buf.begin(), buf.begin() + std::ptrdiff_t(window - got), 0.0f);
    }
    VisemeBands bands;
    live.analyzer->compute(buf.data(), window, rate, bands);
    if (live.havePrev) viseme_bands_set_rise(bands, live.prev);
    live.prev = bands;
    live.havePrev = true;
    classify_viseme_bands(bands, out);
    return true;
}

}  // namespace

void install_lip_sync_live(Engine::Impl& I) {
    I.liveLipSyncSamples.reserve(Audio::kMaxVoiceTapRead);
    I.lipSyncHooks.live = [&I](World& world, Entity e, const LipSync& lip, VisemeWeights& out) {
        return hear(I, world, e, lip, out);
    };
}

void sweep_lip_sync_live(Engine::Impl& I) {
    for (auto it = I.liveLipSync.begin(); it != I.liveLipSync.end();) {
        if (it->second.seen == I.liveLipSyncStep) {
            ++it;
            continue;
        }
        release_tap(I, it->second.voice, it->first);
        it = I.liveLipSync.erase(it);
    }
    ++I.liveLipSyncStep;
}

}  // namespace fa
