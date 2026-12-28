// What the Timeline panel does to the running editor while a cutscene is scrubbed or played: the playhead, the values it
// writes into the scene (and puts back), and the sound of the preview. No drawing, no commands, no file.
//
// Scrubbing writes the sampled values into the world WITHOUT marking it changed, and unpose() puts the rest values back
// (before a save, a scene edit, Play, closing the panel). A Play step starts the sound items it crosses and the music item at
// the playhead; a scrub or a stop is silent. Events, commands and animation items are not played.
#pragma once

#include <array>
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/scene/timeline.h"

namespace fa {
class Audio;
}

namespace fa::editor {

class CutscenePreview {
public:
    // A field the pose replaced, and what it held.
    struct Saved {
        std::string entityId, component, spelled;
        const TypeInfo* type = nullptr;
        const FieldInfo* info = nullptr;
        bool stepped = false;
        int channel = -1, channels = 1;
        std::array<float, 4> rest{};
        Json restJson;
    };
    struct Sound {
        bool running = false;  // a Play step ran and nothing stopped it since: the next step starts after the playhead
        std::vector<std::uint32_t> voices;  // the sounds started (Audio::VoiceId), stopped with the preview
        std::string musicFile;              // the music file the preview started ("" = none)
        int musicTrack = -1, musicItem = -1;
        float musicGain = -1.0f;
        std::string note;  // what the preview could not play (a missing file, a song)
    };

    double playhead = 0.0;
    bool playing = false;
    bool active = false;       // scrubbed or played: the scene is posed and the overlay drawn (Stop clears it)
    bool loopWhenFree = true;  // the preview loops when no Timeline component plays the file (else Timeline.loop says)
    bool posed = false;
    bool dirty = true;                  // the playhead or the document changed: pose again
    std::uint64_t posedGeneration = 0;  // World::scene_generation() when it posed: a reload makes the pose moot
    std::vector<Saved> saved;
    Sound sound;
    // Counters the tests and the autotest read.
    int posedFields = 0;                     // fields the last pose wrote
    int soundFires = 0;                      // sound items started (or tried to) since the panel was reset
    int musicStarts = 0;                     // music files started (or tried to)
    int overlayCards = 0, overlayFades = 0;  // what the viewport overlay drew in the last frame

    // Puts the playhead at `t` (clamped to 0..duration) and makes the preview active. True when the sound has to stop: a
    // jump is silent, and a Play going on restarts the music at the new time.
    bool seek(double t, double duration);

    // Writes the values of `doc` at the playhead into the world; `root` is the entity whose tracks name "" (the Timeline's).
    void pose(World& world, Entity root, const TimelineDoc& doc);
    // Puts the rest values back into `world` (null: the world is gone). True when something had been posed.
    bool unpose(World* world);

    // One Play step: the sounds crossed from `from` in `dt` seconds, and the music at the new time.
    void step_sound(Audio& audio, const TimelineDoc& doc, double from, double dt, bool loop);
    void stop_sound(Audio* audio, bool letSoundsFinish = false);
    void reset_counters() { soundFires = musicStarts = posedFields = 0; }
};

// The field as the entity has it now, in the form a key's `value` takes (a number for one channel).
std::optional<Json> live_value(World& world, Entity e, const std::string& component, const std::string& spelled);

}  // namespace fa::editor
