// The sound of the weather (docs/outdoors/OUTDOORS_WEATHER.md, "Ambience"): the bridge between the scene's Weather (fa/scene/weather.h, which cannot
// include the audio module) and the mixer.
//
// Every fixed step, right after update_weather(), the engine calls update(): the looping beds in weather_output() are started, moved
// to their level with a short fade (so a crossfade between two states needs no extra work) and stopped once they have faded out;
// and the "weather.lightning" events that step sent are answered with a thunder clip, delayed by how far the strike is. Without a
// Weather (or with every Weather off and its beds gone) it does nothing at all. A step allocates nothing while the beds do not change.
#pragma once

#include <array>
#include <string>

#include "fa/audio/audio.h"
#include "fa/scene/weather.h"

namespace fa {

class WeatherAudio {
public:
    // Moves the beds to weather_output(world). `dt` is the time of the fixed step, NOT scaled by time.scale (the mixer fades in real
    // time, so a faded-out bed is stopped, and a bed whose voice was stopped from outside is asked again, also at time.scale 0).
    void update(World& world, Audio& audio, float dt);
    // Answers the lightning events of `world.events().game` from index `from` on with thunder.
    void play_thunder(World& world, Audio& audio, std::size_t from);
    // Forgets the voices (a scene load stopped them).
    void reset();
    // The beds that have a voice now (tests).
    int voice_count() const;

private:
    friend class EngineSnapshot;  // fa/runtime/snapshot.h
    struct Slot {
        std::string clip;
        VoiceId voice = 0;
        float level = 0.0f;                               // the volume last asked of the mixer
        float idle = 0.0f;                                // seconds since it was last wanted
        float retry = 0.0f;                               // seconds since the voice was stopped from outside
        std::string bus;                                  // the bus the voice was started on
        bool used = false, wanted = false, dead = false;  // dead: it could not play, or was stopped from outside
        bool stopped = false;  // dead because the voice was stopped from outside: it is retried
    };
    std::array<Slot, 2 * kWeatherMaxBeds> slots_;
};

}  // namespace fa
