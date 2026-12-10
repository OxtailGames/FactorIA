// Timeline documents: a `*.timeline.json` puts tracks on ONE time line, so a game makes a trailer or a cut-scene as data: entity and
// camera animation, text cards, fades, sounds, music, events for scripts and a few commands. A `Timeline` component plays one in the
// game, and `factoria run --record-video` records it. See docs/animation/ANIMATION_TIMELINE.md.
//
// The file (format "factoria.timeline/1", schemas/timeline.schema.json) is parsed into a TimelineDoc: plain data, checked once, with
// errors that name the file and the JSON pointer and say how to fix it (parse_timeline, load_timeline cached by path, time and size,
// like vfx.h). sample_timeline() and step_timeline() are PURE functions of the document and a time: they say what is on screen and
// what starts when, they touch no world and use no clock or random numbers. update_timeline() is the system that applies them to a
// World once per FIXED step (in this module; the engine fills TimelineHost, timeline_commands.cpp of fa_runtime), so the same timeline at the same steps does the same on every
// run and platform, and a recording is exactly what a player sees.
//
// ---- The commands this milestone (M86) adds, by name, so every package agrees ----
//   runtime (engine/runtime):   timeline.play {entity | path, ...}   timeline.stop   timeline.seek {t}   timeline.state
//                               (the JS API fa.timeline.play / stop / seek calls them)
//   authoring (tools/authoring): timeline.create   timeline.add_track   timeline.remove_track   timeline.set_track
//                               timeline.set_keys   timeline.remove_keys   timeline.move_keys   timeline.add_item
//                               timeline.set_item   timeline.remove_item   timeline.restore (the undo payload)
//                               timeline.check   timeline.snap (beat / bar snapping, M86.3)
//   checks of the milestone:    video.check   play.check
// The edit commands follow the anim.* ones (anim.set_keys, anim.add_track, anim.restore, ...), which is why a keyframe edit is
// `timeline.set_keys` and not `timeline.add_key`. Names were kept as the milestone brief gave them.
//
// ---- The track kinds ----
//   property   keys on ONE reflected field of one entity: a clip track (anim_clip.h: component, field "rotation.z", keys with t,
//              value, interp linear / step / bezier / an easing). Entity animation AND camera moves: a camera track is a property
//              track on the camera entity (Transform.position, Camera.orthoSize, Camera.fov ...). There is no separate `camera` kind: it
//              would be the same keys on the same code path with two fewer names to write, and every tool (commands, editor panel,
//              checks) would need a second case for no new capability.
//   animation  items {at, clip, entity, speed, loop}: start an animation clip / Animator state on an entity.
//   card       items {at, duration, text, style, position, fadeIn, fadeOut, words}: text cards, with optional per-word timing.
//   fade       items {at, duration, color, from, to}: full-screen fades; a fade holds its `to` after it ends until the next one.
//   sound      items {at, sound, volume, bus}: one-shot sounds.
//   music      items {at, music, volume, fadeIn, fadeOut, duration}: a music file or a `.song.json`.
//   event      items {at, name, data}: a game event for scripts (world.on(name, ...)).
//   command    items {at, command, args}: a command from timeline_allowed_commands() (below).
// Items of a track are kept sorted by `at`. Items of one track may NOT overlap where that has no meaning: fades (two colours at once)
// and music (two songs at once); cards may overlap (two lines at a time); sounds, events, commands and animation starts have no
// length. parse_timeline says which track and pointer when they do.
#pragma once

#include <array>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/world.h"

namespace fa {

// ------------------------------------------------------------------------------------------------------------ limits --
constexpr double kTimelineMaxDuration = 3600.0;  // seconds: the longest a timeline may last
constexpr double kTimelineMinLoop =
    0.1;  // a timeline shorter than this does not loop (update_timeline plays it once and says so in the log)
constexpr int kTimelineMaxTracks = 64;
constexpr int kTimelineMaxItems = 2000;  // items in ONE track
constexpr int kTimelineMaxKeys = 20000;  // keys in ONE property track
constexpr int kTimelineMaxMarkers = 1000;
constexpr int kTimelineMaxWords = 400;       // words of one card
constexpr int kTimelineMaxTextBytes = 4000;  // text of one card
constexpr int kTimelineMaxWraps =
    16;  // step_timeline fires the items of at most this many laps of a looping timeline per call

enum class TimelineTrackKind { Property, Animation, Card, Fade, Sound, Music, Event, Command };
const char* timeline_track_kind_name(TimelineTrackKind k);  // "property", "animation", "card", ...
// True and the kind when `name` is one of the names above.
bool timeline_track_kind_from_name(std::string_view name, TimelineTrackKind& out);

enum class TimelineAlign { Left, Center, Right };

// How a card looks. Sizes are fractions of the screen so a recording at any resolution frames the same.
struct TimelineCardStyle {
    float size = 0.06f;       // text height as a fraction of the screen height (0.01 .. 0.5)
    Color color{1, 1, 1, 1};  // text colour
    std::string font;         // font asset path; "" = the engine's default font
    TimelineAlign align = TimelineAlign::Center;
    Color background{0, 0, 0, 0};  // a box behind the text; alpha 0 (default) = none
};

// One word of a card: shown (and kept) from `t` seconds after the card's `at`.
struct TimelineWord {
    double t = 0.0;
    std::string text;
};

// One thing a non-property track does. Which fields are used depends on the track's kind; the rest keep their defaults.
struct TimelineItem {
    int source =
        0;  // index in the file's "items" (items are sorted by `at`, issues and commands point at the file's order)
    double at = 0.0;      // seconds from the start of the timeline
    double duration = 0;  // card, fade: seconds shown (> 0); music: seconds it plays (0 = until the timeline ends)

    // animation
    std::string clip;  // clip / Animator state name
    std::string
        entity;  // animation: the item's entity, or the track's when the item has none ("" = the Timeline's own entity)
    float speed = 1.0f;  // animation: playback speed
    bool loop = false;   // animation: repeat the clip

    // card
    std::string text;  // the whole text (joined from `words` when only those are given)
    TimelineCardStyle style;
    Vec2 position{
        0.5f, 0.85f};  // anchor of the text, fractions of the screen from the top left; `align` says which side of it
    double fadeIn = 0.0;              // card, music: seconds of fade in from `at`
    double fadeOut = 0.0;             // card, music: seconds of fade out before its end
    std::vector<TimelineWord> words;  // card: optional per-word timing, ascending in t

    // fade
    Color color{0, 0, 0, 1};  // fade: the colour (its alpha scales the fade)
    float from = 0.0f;        // fade: opacity at `at`
    float to = 1.0f;          // fade: opacity at the end, held until the next fade

    // sound, music
    std::string file;  // the sound file, or the music file / .song.json
    float volume = 1.0f;
    std::string bus = "sfx";  // sound: mixer bus

    // event, command
    std::string name;            // event: the game event's name
    std::string command;         // command: the command to call
    Json data = Json::object();  // event: sent with it; command: its arguments
};

struct TimelineTrack {
    TimelineTrackKind kind = TimelineTrackKind::Property;
    std::string name;    // unique in the file; defaults to the kind and index ("card2")
    bool muted = false;  // a muted track does nothing (kept in the file)
    // property, animation: where it applies. An entity id (EntityInfo.id) or the names of entities below the one with the Timeline
    // component joined with '/' (resolve_timeline_entity); "" = the entity that has the Timeline.
    std::string entity;
    ClipTrack property;               // property: component, field, keys (ClipTrack::path holds `entity`)
    std::vector<TimelineItem> items;  // every other kind
};

struct TimelineMarker {
    double t = 0.0;
    std::string name;
};

struct TimelineDoc {
    std::string path;         // where it was read from
    std::string description;  // the file's "doc"
    double duration = 0.0;    // seconds
    std::vector<TimelineTrack> tracks;
    std::vector<TimelineMarker> markers;  // ascending in t
    std::int64_t mtime = 0;               // of the file when it was read (cache validity)
};

// One thing wrong, or useless, in a document. `pointer` is a JSON pointer inside the file ("/tracks/2/items/0/at").
struct TimelineIssue {
    bool error = true;  // false: a warning, the timeline still plays
    std::string pointer;
    std::string message;
    std::string hint;
};

// The commands a `command` item may call, by exact name: the ones an effect may call (vfx_allowed_commands(): the game feel effects
// feel.shake, feel.hitStop, feel.flash, feel.knockback, feel.squash, feel.spawn, feel.sound, and the mixer's playback commands
// audio.bus, audio.snapshot, audio.music) plus what a trailer or a cut-scene needs: feel.fade, vfx.play, ui.caption. Nothing that
// writes a file or changes a player setting (the reasons of vfx.h). parse_timeline rejects any other name and the runtime checks again.
const std::vector<std::string>& timeline_allowed_commands();
bool timeline_command_allowed(std::string_view command);

// Checks a parsed JSON document. On an error the Error names the file, the pointer and the fix of the first problem (and says how
// many more there are); `issues` receives every problem, warnings included, and is filled on success too.
Result<std::shared_ptr<const TimelineDoc>> parse_timeline(const Json& json, std::string_view file,
                                                          std::vector<TimelineIssue>* issues = nullptr);

// Reads a document through fa::fs. Cached per path, modification time and size: every Timeline that plays the same file shares one
// TimelineDoc, and a file that changed on disk is read again by the next call (hot reload: a play that has begun finishes the
// version it started with). A file touched in the last two seconds is also compared by content (a file's time moves in steps), and a
// file the backend gives no time for is always compared by content. An unreadable or invalid file is an Error; the cache keeps the
// last good version. Passing `issues` always parses (to list every problem).
Result<std::shared_ptr<const TimelineDoc>> load_timeline(std::string_view path,
                                                         std::vector<TimelineIssue>* issues = nullptr);
// load_timeline with the clock given (nanoseconds since 1970, as fs::file_time_ns). It exists for tests: "a file touched in the last
// two seconds" (the settle time of vfx_cache_use) is then measured against `nowNs`, so a test decides between trusting the cache and
// comparing the content without waiting for the wall clock. A game or a command calls load_timeline.
Result<std::shared_ptr<const TimelineDoc>> load_timeline_at(std::string_view path, std::vector<TimelineIssue>* issues,
                                                            std::int64_t nowNs);
void clear_timeline_cache();  // forgets every cached document (tests)

// The files a document names that `exists` says are not there (sounds, music, card fonts), as errors with the JSON pointer and the
// fix. `exists` takes the path as written in the file.
std::vector<TimelineIssue> timeline_missing_assets(const TimelineDoc& doc,
                                                   const std::function<bool(const std::string&)>& exists);

// The entity a track or item names, seen from `root` (the entity with the Timeline): "" is `root`; else the entity whose
// EntityInfo.id is `entity`; else the names joined with '/' below `root` (resolve_clip_path, with its "did you mean").
Result<Entity> resolve_timeline_entity(const World& world, Entity root, std::string_view entity);
// Every track (property, animation) and animation item of `doc` whose entity does not resolve below `root`, and every property track
// whose component the entity lacks, as errors with the pointer ("/tracks/1/entity", "/tracks/2/items/0/entity").
std::vector<TimelineIssue> timeline_check_entities(const World& world, Entity root, const TimelineDoc& doc);

// ---------------------------------------------------------------------------------------------------------- sampling --
// What is on screen / playing at one time of the timeline. Muted tracks give nothing. Indexes are into TimelineDoc::tracks (and the
// track's `items`); the pointers stay valid as long as the TimelineDoc does.

// A property track's value at the time: before its first key it holds the first value, after the last it holds the last.
struct TimelinePropertyValue {
    int track = 0;
    std::array<float, 4> value{};  // interpolating field: its channels
    const Json* raw = nullptr;     // stepping field (bool, int, enum, asset, rect): the key's value as written
};
// A card that is shown. `alpha` is its fade in / fade out (linear, 0..1); `text` is what shows now (the words that have started, when
// the card has `words`; else the whole text). The card is shown from `at` up to, not including, `at + duration`.
struct TimelineCardState {
    int track = 0, item = 0;
    double alpha = 1.0;
    double localTime = 0.0;  // seconds since the card's `at`
    int wordsShown = -1;     // words that have started; -1 when the card has no `words`
    std::string text;
};
// A full-screen fade that covers the picture now; `color.a` is its opacity (the colour's alpha times the fade's value). Fades with
// opacity 0 are left out. Two fade tracks stack, in track order.
struct TimelineFadeState {
    int track = 0, item = 0;
    Color color;
};
// The music item that is playing (`at` <= t < its end) and its gain from its fadeIn / fadeOut, times its volume.
struct TimelineMusicState {
    int track = 0, item = 0;
    double gain = 1.0;
};
struct TimelineSample {
    std::vector<TimelinePropertyValue> properties;
    std::vector<TimelineCardState> cards;
    std::vector<TimelineFadeState> fades;
    std::vector<TimelineMusicState> music;
};
// Samples the continuous state at `t` seconds (clamped to 0 .. duration). Pure: the same document and time give the same answer.
TimelineSample sample_timeline(const TimelineDoc& doc, double t);

// An item that starts: an animation, a sound, a music, an event or a command, `at` seconds into the timeline.
struct TimelineFire {
    int track = 0, item = 0;
    double at = 0.0;
};
struct TimelineStep {
    double time = 0.0;   // where the timeline is now (0 .. duration; a non-looping timeline stops at `duration`)
    bool ended = false;  // a non-looping timeline reached its end
    int wraps = 0;       // laps a looping timeline completed in this step
    std::vector<TimelineFire> fires;  // the one-shot items crossed, in time order (then track order)
};
// Advances `time` by `dt` seconds of timeline time (the caller multiplies by Timeline.speed and the game clock) and lists the one-shot
// items it crossed. THE CROSSING RULE: an item fires when its `at` is in the half-open window (time, time + dt], so an item exactly at
// the time the step started was fired by the step before, and one exactly at the new time fires now; each item fires once however the
// steps are cut. `fromStart` (the first step after a play) makes the window [time, time + dt]: an item at 0 fires on play. A seek
// fires nothing: set the time and call the next step without `fromStart`. A looping timeline wraps when the new time reaches
// `duration` or more: it fires (time, duration] and then [0, rest] (an item at 0 fires again at each lap), up to kTimelineMaxWraps
// laps per call (a dt longer than that many laps keeps the rest of the time modulo the duration and fires no more: a count, not a
// clock). A non-looping timeline fires up to `duration` and reports `ended`. Muted tracks fire nothing. A NaN or infinite `dt` or
// `time` counts as 0. The window is exact only when each step starts at the `time` the step before returned, bit for bit: a caller
// keeps that time as a double (update_timeline: TimelineRuntime::clock) and never reads it back from a float.
TimelineStep step_timeline(const TimelineDoc& doc, double time, double dt, bool loop, bool fromStart = false);

// ------------------------------------------------------------------------------------------------------------ system --
// What update_timeline needs from the game. Unset members do nothing (a headless test with no audio).
struct TimelineHost {
    // Plays a one-shot sound; returns false when it could not start (logged by the caller once).
    std::function<bool(const std::string& file, float volume, const std::string& bus)> play_sound;
    // Music of the Timeline `timeline` (each Timeline has its own: a song of its own, and the one music track of the mixer when it is
    // the last to start a music file). play_music starts a music file or song; `gain` follows the item's fades, and
    // set_music_gain sets it again every step while the music plays (0 while the timeline does not advance: paused, time.scale 0,
    // `playing` false). stop_music ends the music this Timeline started. `startSeconds` is how far into the music file or song it
    // starts: 0 when the item begins on its own, and the time since the item's `at` after a seek or `from` (the music then plays
    // what the picture shows). A seek that lands inside the music item that already plays is a stop_music and a play_music again.
    std::function<bool(Entity timeline, const std::string& file, float gain, double startSeconds)> play_music;
    std::function<void(Entity timeline, float gain)> set_music_gain;
    std::function<void(Entity timeline)> stop_music;
    // Called at the start of every update_timeline: drops what the host holds for Timeline entities that are gone (destroyed, or
    // the scene was reloaded): their overlay entities and their music.
    std::function<void()> sweep;
    // Starts an animation clip on an entity (the Animator's play, with the item's speed and loop).
    std::function<bool(Entity entity, const std::string& clip, float speed, bool loop)> play_animation;
    // Calls a command; returns "" when it worked, else what went wrong.
    std::function<std::string(const std::string& command, const Json& args)> call;
    // Sends the game event `name` with `data` (the item's data plus {timeline: the entity's id, time}; "timeline.ended" carries {id, path, time}) to the scripts. Unset (the game): update_timeline
    // pushes it to world.events().game itself, which is where scripts hear it.
    std::function<void(const std::string& name, const Json& data)> send_event;
    // Every step that changes the picture, with what is on screen (cards and fades); an EMPTY sample means "remove them". The game
    // draws it as an overlay of entities (timeline_commands.cpp), so a recording shows exactly what a player sees.
    std::function<void(Entity timeline, const TimelineSample& sample)> present;
    // Where the documents come from. Unset (the game): load_timeline. The editor sets it to play the document it is editing from
    // memory. An empty pointer is a document that cannot be read (logged once, nothing plays).
    std::function<std::shared_ptr<const TimelineDoc>(const std::string& path)> load;
};

// Advances every playing Timeline by `dt` seconds (dt 0: only a change of `playing`, `path` or `time` applies) with the world's clock
// only: loads its document, steps it (step_timeline, dt times Timeline.speed) from TimelineRuntime::clock (a double; Timeline.time is
// its float mirror, and a `time` somebody assigned is a seek: the clock jumps there and nothing fires), writes the property tracks
// into the world (the reflected fields, so a camera track moves the Camera component, never the renderer), and sends the one-shot
// items and the sampled cards and fades to the host. At the end it sends the game event "timeline.ended" {id, path, time} and clears
// `playing`; the last picture stays (fades hold) until the timeline plays again or is stopped. Run once per FIXED step, like
// update_vfx, after the animators, the sprite animators and the particles (a track wins over a clip that animates the same field).
// A Timeline whose entity is not active in the hierarchy does not advance and shows nothing (its music stops, its cards and fades go).
// Defined in fa_scene (timeline.cpp).
void update_timeline(World& world, float dt, const TimelineHost& host);

// What the commands and scripts do to a Timeline component. All act on the component and take effect at the next update_timeline.
// play: loads the document now (errors name the file and JSON pointer), starts from `from` seconds (clamped to the duration; the
// items before it do not fire, the one at `from` does), `loop` (when set) replaces Timeline.loop. A Timeline playing already starts
// over. stop: ends it where it is, stops its music and removes its cards and fades. seek: moves to `t` seconds (clamped), applies
// the property tracks there and fires nothing; a timeline that had ended and is sought before its end can play on.
Result<void> timeline_play(World& world, Entity e, double from = 0.0, std::optional<bool> loop = {});
void timeline_stop(World& world, Entity e);
Result<void> timeline_seek(World& world, Entity e, double t);

}  // namespace fa
