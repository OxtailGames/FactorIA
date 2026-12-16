#include "fa/runtime/weather_audio.h"

#include <algorithm>
#include <cmath>

namespace fa {

namespace {
constexpr float kFadeIn = 0.75f;       // seconds a new bed takes to come up
constexpr float kFadeMove = 0.3f;      // seconds a change of level takes (the steps of a blend are smoothed by it)
constexpr float kFadeOut = 1.0f;       // seconds a bed that is no longer wanted takes to fade out before it stops
constexpr float kLevelStep = 0.004f;   // a change below this is not sent to the mixer
constexpr float kRetrySeconds = 5.0f;  // a wanted bed whose voice was stopped from outside starts again after this long
constexpr double kSampleRate = 44100.0;
}  // namespace

void WeatherAudio::reset() {
    for (Slot& s : slots_) s = Slot{};
}

int WeatherAudio::voice_count() const {
    int n = 0;
    for (const Slot& s : slots_) n += s.used && s.voice != 0 ? 1 : 0;
    return n;
}

void WeatherAudio::update(World& world, Audio& audio, float dt) {
    const WeatherOutput& o = weather_output(world);
    bool any = false;
    for (const Slot& s : slots_) any = any || s.used;
    if (!any && o.bedCount == 0) return;  // no Weather, or none that sounds: nothing at all happens
    if (!(dt > 0.0f) || !std::isfinite(dt)) dt = 0.0f;

    for (Slot& s : slots_) s.wanted = false;
    for (int i = 0; i < o.bedCount; ++i) {
        const WeatherBed& bed = o.beds[std::size_t(i)];
        Slot* slot = nullptr;
        Slot* freeSlot = nullptr;
        for (Slot& s : slots_) {
            if (s.used && s.clip == bed.clip) {
                slot = &s;
                break;
            }
            if (!s.used && !freeSlot) freeSlot = &s;
        }
        if (!slot) {
            if (!freeSlot) continue;  // every slot holds a bed that is still fading out: it comes with the next step
            slot = freeSlot;
            *slot = Slot{};
            slot->used = true;
            slot->clip = bed.clip;
            slot->bus = bed.bus;
        }
        slot->wanted = true;
        slot->idle = 0.0f;
        if (slot->bus != bed.bus) {
            // The Weather's `ambienceBus` changed while the bed plays: the bus is chosen when a voice starts, so it starts again.
            if (slot->voice != 0) audio.stop(slot->voice);
            const std::string bus = bed.bus;
            *slot = Slot{};
            slot->used = true;
            slot->clip = bed.clip;
            slot->bus = bus;
            slot->wanted = true;
        }
        if (slot->dead) {
            if (!slot->stopped) continue;  // it could not start: not asked again until the clip is not wanted any more
            // Its voice was stopped from outside (a script's audio.stop_all, voice stealing): asked again every few seconds.
            slot->retry += dt;
            if (slot->retry < kRetrySeconds) continue;
            slot->dead = slot->stopped = false;
            slot->retry = 0.0f;
        }
        if (slot->voice != 0 && !audio.is_playing(slot->voice)) {
            slot->voice = 0;
            slot->level = 0.0f;
            slot->dead = slot->stopped = true;
            slot->retry = 0.0f;
            continue;
        }
        if (slot->voice == 0) {
            PlayParams p;
            p.loop = true;
            p.volume = 0.0f;
            p.bus = bed.bus;
            p.priority = 200;
            slot->voice = audio.play(bed.clip, p);
            if (slot->voice == 0) {
                slot->dead = true;  // the mixer logged why; it is not asked again until the clip is not wanted any more
                continue;
            }
            audio.set_voice_volume(slot->voice, bed.volume, kFadeIn, false);
            slot->level = bed.volume;
        } else if (std::abs(bed.volume - slot->level) > kLevelStep) {
            audio.set_voice_volume(slot->voice, bed.volume, kFadeMove, false);
            slot->level = bed.volume;
        }
    }
    for (Slot& s : slots_) {
        if (!s.used || s.wanted) continue;
        if (s.voice == 0 || !audio.is_playing(s.voice)) {
            s = Slot{};
            continue;
        }
        if (s.level > 0.0f) {
            audio.set_voice_volume(s.voice, 0.0f, kFadeOut, false);
            s.level = 0.0f;
            s.idle = 0.0f;
        } else {
            s.idle += dt;
            if (s.idle >= kFadeOut + 0.1f) {
                audio.stop(s.voice);
                s = Slot{};
            }
        }
    }
}

void WeatherAudio::play_thunder(World& world, Audio& audio, std::size_t from) {
    auto& events = world.events().game;
    for (std::size_t i = from; i < events.size(); ++i) {
        const GameEvent& ev = events[i];
        if (ev.name != "weather.lightning" || !world.alive(ev.source)) continue;
        const Weather* w = world.get<Weather>(ev.source);
        if (!w || !w->ambience) continue;
        // A script may emit `weather.lightning` too: read only what has the expected type (nlohmann's value() throws on a
        // field of another type, and nothing may throw out of the step).
        const Json& d = ev.data;
        const auto number = [&d](const char* key, double fallback) {
            if (!d.is_object()) return fallback;
            const auto it = d.find(key);
            return it != d.end() && it->is_number() ? it->get<double>() : fallback;
        };
        const double strength = number("strength", 1.0), distance = std::clamp(number("distance", 0.0), 0.0, 1.0);
        const double pick = std::clamp(number("pick", 0.0), 0.0, 0.999999);
        std::string stateName;
        if (d.is_object())
            if (const auto it = d.find("state"); it != d.end() && it->is_string()) stateName = it->get<std::string>();
        // The clips of the Weather, else the ones of the document of the state.
        std::vector<std::string> clips;
        if (w->thunder.is_array())
            for (const Json& c : w->thunder)
                if (c.is_string() && !c.get_ref<const std::string&>().empty() && int(clips.size()) < kWeatherMaxThunder)
                    clips.push_back(c.get<std::string>());
        if (clips.empty())
            if (auto doc = resolve_weather_state(stateName)) clips = (*doc)->thunder;
        if (clips.empty()) continue;
        PlayParams p;
        p.bus = w->ambienceBus;
        // Like the beds, it follows the strength of this Weather at the camera (a regional Weather far away is quiet).
        const double regional = std::clamp(double(w->rt.strength), 0.0, 1.0);
        p.volume = float(std::clamp(strength, 0.0, 1.0) * (1.0 - 0.6 * distance) *
                         std::clamp(double(w->ambienceVolume), 0.0, 1.0) * regional);
        p.delayFrames = std::int64_t(std::llround(distance * double(kWeatherThunderMaxDelay) * kSampleRate));
        p.priority = 220;
        audio.play(clips[std::size_t(pick * double(clips.size()))], p);
    }
}

}  // namespace fa
