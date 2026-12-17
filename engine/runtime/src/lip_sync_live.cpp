// LipSync mode live (M108): the mouth follows the voice that plays on `LipSync.source` right now, read from a tap of the mixer
// (Audio::set_voice_tap / read_voice_tap) and turned into visemes by the frame features of fa/audio/visemes.h. Presentation only:
// the samples a step reads depend on when the audio device mixed its last block, so nothing deterministic may follow them.
// docs/animation/ANIMATION_FACES.md, "Live lip sync".
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "fa/core/log.h"

namespace fa {

namespace {

// Samples analysed per step: always the same count, so the analyzer keeps its window (it rebuilds it when the count changes).
// 1536 is 35 ms at 44.1 kHz and 32 ms at 48 kHz, what VisemeBandAnalyzer reads best; a tap that holds fewer (just set) is padded
// with silence in front.
constexpr std::size_t kLiveWindow = 1536;
static_assert(kLiveWindow <= Audio::kMaxVoiceTapRead, "one read fills the window");

bool hear(Engine::Impl& I, World& world, Entity e, const LipSync& lip, VisemeWeights& out) {
    auto it = I.liveLipSync.find(e.bits());
    if (it != I.liveLipSync.end() && it->second.id != world.id_of(e)) {  // the slot of an entity that is gone
        if (it->second.voice) I.audio.set_voice_tap(it->second.voice, false);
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
        if (live.voice) I.audio.set_voice_tap(live.voice, false);
        live.voice = voice;
        live.havePrev = false;
    }
    if (!voice) return false;
    if (!I.audio.set_voice_tap(voice, true)) {  // asked every step: a tap that was full frees up when another voice ends
        if (!live.warnedFull) {
            live.warnedFull = true;
            FA_WARN("scene",
                    "entity '{}': LipSync mode live cannot hear its voice: {} voices are already tapped (one per live LipSync "
                    "that speaks). The mouth stays at rest until one of them ends.",
                    live.id, Audio::kMaxVoiceTaps);
        }
        return false;
    }
    live.warnedFull = false;

    std::vector<float>& buf = I.liveLipSyncSamples;
    buf.assign(kLiveWindow, 0.0f);  // made once: assign() keeps the capacity
    int rate = 0;
    const std::size_t got = I.audio.read_voice_tap(voice, buf.data(), kLiveWindow, rate);
    if (got == 0) return false;  // nothing mixed since the tap was set (or no audio at all)
    if (got < kLiveWindow) {     // the newest samples at the end, silence before them
        std::move_backward(buf.begin(), buf.begin() + std::ptrdiff_t(got), buf.end());
        std::fill(buf.begin(), buf.end() - std::ptrdiff_t(got), 0.0f);
    }
    VisemeBands bands;
    live.analyzer->compute(buf.data(), kLiveWindow, rate, bands);
    if (live.havePrev) viseme_bands_set_rise(bands, live.prev);
    live.prev = bands;
    live.havePrev = true;
    classify_viseme_bands(bands, out);
    return true;
}

}  // namespace

void install_lip_sync_live(Engine::Impl& I) {
    I.liveLipSyncSamples.reserve(kLiveWindow);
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
        if (it->second.voice) I.audio.set_voice_tap(it->second.voice, false);
        it = I.liveLipSync.erase(it);
    }
    ++I.liveLipSyncStep;
}

}  // namespace fa
