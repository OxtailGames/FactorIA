// The commands that play timeline documents (`*.timeline.json`, docs/animation/ANIMATION_TIMELINE.md): timeline.play, timeline.stop,
// timeline.seek and timeline.state. They are the game's API (`fa.timeline` in "factoria"), so the player has them; the commands that
// create and edit a document and check it are in tools/authoring. This file also fills Impl::timelineHost, which update_timeline
// uses every fixed step to play a timeline's sounds and music, start its animation clips, call its commands and draw its cards and
// fades, so it must run in every Engine. The timeline itself (what it does when) is fa/scene/timeline.h.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <memory>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/text_fit.h"
#include "fa/scene/timeline.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

constexpr int kOverlayFadeLayer = 5000;  // fades cover the picture and the game's UI (UI boxes start at 200)
constexpr int kOverlayCardLayer = 5100;  // cards are above the fades: a title on a black screen

// The cards and fades of each Timeline as entities (made by the host and removed by it): the same Text and Panel components a game
// would use, so the renderer, the recorder and a screenshot draw them like any other UI. They are ROOT entities of their own, not
// children of the Timeline entity, so a Timeline that sits on the camera or the hero (moved, scaled or hidden by a track or a script)
// does not move, scale or hide its own cards.
struct Overlay {
    std::vector<Entity> cards, boxes, fades;  // boxes[i]: the background of cards[i] (null when the card has none)
};

// What a Timeline's music is: a song of its own (a MusicPlayer entity), or a file on the mixer's one music track.
struct MusicSlot {
    std::string file;  // "" = none
    Entity song;       // the MusicPlayer made for a .song.json
};

struct TimelineState {
    std::map<std::uint64_t, Overlay> overlays;    // by the Timeline entity's bits
    std::map<std::uint64_t, MusicSlot> music;     // by the Timeline entity's bits
    std::uint64_t fileOwner = ~std::uint64_t(0);  // the Timeline whose music file plays on the mixer's music track now
};

bool alive(const World& w, Entity e) { return !e.is_null() && w.alive(e) && !w.pending_destroy(e); }

void destroy_if_alive(World& w, Entity& e) {
    if (alive(w, e)) w.destroy(e);
    e = kNullEntity;
}

void clear_overlay(World& w, Overlay& o) {
    for (Entity& e : o.cards) destroy_if_alive(w, e);
    for (Entity& e : o.boxes) destroy_if_alive(w, e);
    for (Entity& e : o.fades) destroy_if_alive(w, e);
    o.cards.clear();
    o.boxes.clear();
    o.fades.clear();
}

// Makes `list` exactly `count` long: entities made with `make`, the extra ones (and the dead ones) dropped.
template <class Make>
void resize_entities(World& w, std::vector<Entity>& list, std::size_t count, Make make) {
    for (Entity& e : list)
        if (!alive(w, e)) e = kNullEntity;
    list.erase(std::remove_if(list.begin(), list.end(), [](Entity e) { return e.is_null(); }), list.end());
    while (list.size() > count) {
        w.destroy(list.back());
        list.pop_back();
    }
    while (list.size() < count) list.push_back(make());
}

Entity make_overlay_entity(World& w, const char* name) {
    Entity e = w.create(name);
    w.info(e).scriptSpawned = true;  // scene.save leaves it out: the timeline makes it again
    return e;
}

void present(Engine::Impl& I, TimelineState& st, Entity timeline, const TimelineSample& sample) {
    World& w = I.world;
    if (sample.cards.empty() && sample.fades.empty()) {  // nothing to show (or: remove it)
        auto it = st.overlays.find(timeline.bits());
        if (it != st.overlays.end()) {
            clear_overlay(w, it->second);
            st.overlays.erase(it);
        }
        return;
    }
    if (!alive(w, timeline)) return;
    Overlay& o = st.overlays[timeline.bits()];
    const Vec2 design = I.design_size();
    resize_entities(w, o.fades, sample.fades.size(), [&] {
        Entity e = make_overlay_entity(w, "timeline fade");
        w.add<Panel>(e);
        return e;
    });
    for (std::size_t i = 0; i < sample.fades.size(); ++i) {
        Panel* p = w.get<Panel>(o.fades[i]);
        if (!p) continue;
        p->size = design;
        p->anchor = {0.5f, 0.5f};
        p->pivot = {0.5f, 0.5f};
        p->color = sample.fades[i].color;
        p->layer = kOverlayFadeLayer + int(i);
        p->texture.clear();
        if (Transform* t = w.get<Transform>(o.fades[i])) t->position = {0, 0, 0};
    }
    // Cards: one Text each, and a Panel behind it (one layer below) when the card's style has a `background`.
    resize_entities(w, o.cards, sample.cards.size(), [&] {
        Entity e = make_overlay_entity(w, "timeline card");
        w.add<Text>(e);
        return e;
    });
    for (std::size_t i = o.boxes.size(); i-- > sample.cards.size();) destroy_if_alive(w, o.boxes[i]);
    o.boxes.resize(sample.cards.size(), kNullEntity);
    const TimelineDoc* doc = nullptr;
    if (const Timeline* tl = w.get<Timeline>(timeline)) doc = tl->rt.doc.get();
    for (std::size_t i = 0; i < sample.cards.size(); ++i) {
        const TimelineCardState& c = sample.cards[i];
        Text* t = w.get<Text>(o.cards[i]);
        if (!t) continue;
        const TimelineItem* item = nullptr;
        if (doc && std::size_t(c.track) < doc->tracks.size() &&
            std::size_t(c.item) < doc->tracks[std::size_t(c.track)].items.size())
            item = &doc->tracks[std::size_t(c.track)].items[std::size_t(c.item)];
        if (!item) continue;
        t->text = c.text;
        t->key.clear();
        t->font = item->style.font;
        t->fontSize = std::max(1.0f, item->style.size * design.y);
        t->color = item->style.color;
        t->color.a *= float(c.alpha);
        t->space = RenderSpace::Screen;
        t->anchor = item->position;
        const float px = item->style.align == TimelineAlign::Left    ? 0.0f
                         : item->style.align == TimelineAlign::Right ? 1.0f
                                                                     : 0.5f;
        t->pivot = {px, 0.5f};
        t->align = item->style.align == TimelineAlign::Left    ? Align::Left
                   : item->style.align == TimelineAlign::Right ? Align::Right
                                                               : Align::Center;
        t->maxWidth = design.x * 0.9f;
        t->layer = kOverlayCardLayer + 2 * int(i) + 1;
        if (Transform* tr = w.get<Transform>(o.cards[i])) tr->position = {0, 0, 0};

        // The background: a Panel centred on the text's box, a margin of 0.4 font sizes at the sides and 0.2 above and below, with the
        // card's own opacity (its fades) times the colour's alpha.
        Entity& box = o.boxes[i];
        if (!(item->style.background.a > 0.0f)) {
            destroy_if_alive(w, box);
            continue;
        }
        if (!alive(w, box)) {
            box = make_overlay_entity(w, "timeline card box");
            w.add<Panel>(box);
        }
        // measured is in UI units at the player's text size and the interface scale (the Text is screen space: the very size it is
        // drawn at), so the margin is a share of the font size as drawn: scaled by the text size too, not by the interface scale
        // (the panel is in UI units and is drawn k times as big with the text).
        const VisualMeasure measure = I.measure();
        const Vec2 measured = measure.textSize(*t);
        const float drawnSize = t->fontSize * effective_text_scale(measure.textScale, t->maxTextScale);
        const float padX = 0.4f * drawnSize, padY = 0.2f * drawnSize;
        if (Panel* p = w.get<Panel>(box)) {
            p->size = {measured.x + 2.0f * padX, measured.y + 2.0f * padY};
            p->anchor = item->position;
            p->pivot = {0.5f, 0.5f};
            p->color = item->style.background;
            p->color.a *= float(c.alpha);
            p->layer = kOverlayCardLayer + 2 * int(i);
            p->texture.clear();
            if (Transform* tr = w.get<Transform>(box)) tr->position = {measured.x * (0.5f - px), 0, 0};
        }
    }
}

// Drops what the host holds for Timeline entities that are gone (destroyed, a scene loaded over them): their overlays and music.
void sweep(Engine::Impl& I, TimelineState& st) {
    World& w = I.world;
    for (auto it = st.overlays.begin(); it != st.overlays.end();) {
        if (alive(w, Entity::from_bits(it->first)) && w.get<Timeline>(Entity::from_bits(it->first))) {
            ++it;
            continue;
        }
        clear_overlay(w, it->second);
        it = st.overlays.erase(it);
    }
    for (auto it = st.music.begin(); it != st.music.end();) {
        const Entity timeline = Entity::from_bits(it->first);
        if (alive(w, timeline) && w.get<Timeline>(timeline)) {
            ++it;
            continue;
        }
        MusicSlot& slot = it->second;
        if (alive(w, slot.song)) {
            I.audio.music_stop(w, slot.song);
            w.destroy(slot.song);
        }
        if (!slot.file.empty() && !ends_with(slot.file, ".song.json") && st.fileOwner == it->first) {
            I.audio.stop_music(0.0f);
            st.fileOwner = ~std::uint64_t(0);
        }
        it = st.music.erase(it);
    }
}

// Starts a clip of the entity's Animator (or SpriteAnimator) with the item's speed and loop.
bool play_animation(World& w, Entity e, const std::string& clip, float speed, bool loop) {
    if (Animator* a = w.get<Animator>(e)) {
        a->speed = speed;
        a->loop = loop;
        return animator_play(w, e, clip, 0.0f).ok();
    }
    if (w.get<SpriteAnimator>(e)) return sprite_animator_play(w, e, clip, true).ok();
    return false;
}

// The Timeline entities a command acts on: the one `entity` names; else the one whose `path` is given; else, when `all` is allowed,
// every one; else the only one the world has.
std::vector<Entity> targets(Engine::Impl& I, const Json& a, const char* command, bool all) {
    World& w = I.world;
    if (a.contains("entity") && !a["entity"].is_null()) {
        const Entity e = need_entity(w, a, "entity");
        if (!w.get<Timeline>(e))
            throw CommandError("invalid_argument",
                               std::format("{}: '{}' has no Timeline component.", command, w.id_of(e)),
                               "Add one: scene.add_component {\"id\": \"" + w.id_of(e) +
                                   "\", \"component\": \"Timeline\"}, "
                                   "or pass `path` and no entity to play a document on its own entity.");
        return {e};
    }
    std::vector<Entity> list = w.entities_with(&World::type_of<Timeline>());
    list.erase(std::remove_if(list.begin(), list.end(), [&](Entity e) { return !alive(w, e); }), list.end());
    if (all) return list;
    if (list.size() == 1) return list;
    if (list.empty())
        throw CommandError("not_found", std::format("{}: the scene has no Timeline entity.", command),
                           "Add a Timeline component to an entity, or call timeline.play with `path`.");
    std::vector<std::string> ids;
    for (Entity e : list) ids.push_back(w.id_of(e));
    throw CommandError("invalid_argument",
                       std::format("{}: the scene has {} Timeline entities ({}), so say which one.", command,
                                   list.size(), join(ids, ", ")),
                       "Pass `entity`.");
}

double number_arg(const Json& a, const char* key, const char* command, double fallback, bool required) {
    if (!a.contains(key) || a[key].is_null()) {
        if (required)
            throw CommandError("invalid_argument", std::format("{}: `{}` is required.", command, key),
                               std::format("Example: \"{}\": 12.5 (seconds from the start of the timeline).", key));
        return fallback;
    }
    const double v = a[key].is_number() ? a[key].get<double>() : std::nan("");
    if (!std::isfinite(v) || v < 0.0 || v > 1.0e7)
        throw CommandError("invalid_argument",
                           std::format("{}: `{}` must be a number of seconds from 0, got {}.", command, key,
                                       describe_json_value(a[key])),
                           std::format("Example: \"{}\": 12.5.", key));
    return v;
}

Json state_of(const World& w, Entity e) {
    const Timeline& tl = *w.get<Timeline>(e);
    const double duration = double(tl.duration);
    auto round3 = [](double v) { return std::round(v * 1000.0) / 1000.0; };
    return Json::object({{"id", w.id_of(e)},
                         {"path", tl.path},
                         {"playing", tl.playing},
                         {"ended", tl.rt.finished && !tl.playing && tl.rt.doc != nullptr && tl.time >= tl.duration},
                         {"time", round3(double(tl.time))},
                         {"duration", round3(duration)},
                         {"loop", tl.loop},
                         {"speed", tl.speed}});
}

}  // namespace

void register_timeline_commands(Engine& /*engine*/, Engine::Impl& I) {
    auto state = std::make_shared<TimelineState>();
    TimelineHost& h = I.timelineHost;

    // One-shot sounds go to the mixer; a clip that does not load answers voice 0.
    h.play_sound = [&I](const std::string& file, float volume, const std::string& bus) {
        PlayParams pp;
        pp.volume = volume;
        pp.bus = bus;
        return I.audio.play(file, pp) != 0;
    };
    // Music: a music file on the mixer's music track (the same file again only retunes its volume, which is how the fades of the item
    // reach it; the track is one for the whole game, so the Timeline that started a file last owns it), a .song.json on a MusicPlayer
    // entity of the Timeline's own. `startSeconds` > 0 (a seek or `from` into the item) starts the file or song that far in.
    h.play_music = [&I, state](Entity timeline, const std::string& file, float gain, double startSeconds) {
        World& w = I.world;
        MusicSlot& slot = state->music[timeline.bits()];
        const float volume = std::clamp(gain, 0.0f, 1.0f);
        if (ends_with(file, ".song.json")) {
            const bool fresh = !alive(w, slot.song);
            if (fresh) {
                slot.file.clear();  // a scene reload killed the player: the song starts again
                slot.song = make_overlay_entity(w, "timeline music");
                MusicPlayer& mp = w.add<MusicPlayer>(slot.song);
                mp.playOnStart = false;
            }
            w.get<MusicPlayer>(slot.song)->volume = volume;
            if (slot.file == file && !(startSeconds > 0.0)) return true;
            // The file is kept only once the song plays: a song that failed to start is tried again by the next call.
            if (!I.audio.music_play(w, slot.song, file, {}, -1.0f, startSeconds).ok()) {
                slot.file.clear();
                return false;
            }
            slot.file = file;
            return true;
        }
        slot.file = file;
        state->fileOwner = timeline.bits();
        I.audio.play_music(file, gain, 0.0f, false, startSeconds);
        return true;
    };
    h.set_music_gain = [&I, state](Entity timeline, float gain) {
        auto it = state->music.find(timeline.bits());
        if (it == state->music.end() || it->second.file.empty()) return;
        MusicSlot& slot = it->second;
        if (ends_with(slot.file, ".song.json")) {
            if (MusicPlayer* mp = I.world.get<MusicPlayer>(slot.song)) mp->volume = std::clamp(gain, 0.0f, 1.0f);
            return;
        }
        if (state->fileOwner == timeline.bits()) I.audio.play_music(slot.file, gain, 0.0f, false);
    };
    h.stop_music = [&I, state](Entity timeline) {
        auto it = state->music.find(timeline.bits());
        if (it == state->music.end()) return;
        MusicSlot& slot = it->second;
        if (alive(I.world, slot.song)) {  // a song's player (also one that failed to start: its file is empty)
            I.audio.music_stop(I.world, slot.song);
            I.world.destroy(slot.song);
        } else if (!slot.file.empty() && !ends_with(slot.file, ".song.json") && state->fileOwner == timeline.bits()) {
            I.audio.stop_music(0.0f);
            state->fileOwner = ~std::uint64_t(0);
        }
        state->music.erase(it);
    };
    h.sweep = [&I, state]() { sweep(I, *state); };
    h.play_animation = [&I](Entity e, const std::string& clip, float speed, bool loop) {
        return play_animation(I.world, e, clip, speed, loop);
    };
    // A command part goes through the registry, so hooks and the command log see it; a failure comes back as the message to log.
    h.call = [&I](const std::string& command, const Json& args) -> std::string {
        if (!timeline_command_allowed(command))
            return "a timeline may not call '" + command + "' (allowed: " + join(timeline_allowed_commands(), ", ") +
                   ")";
        if (!I.commands.has(command)) return "there is no command '" + command + "'";
        const CommandResult r = I.commands.call(command, args);
        if (r.ok) return {};
        std::string why = r.error.is_object() ? r.error.value("message", std::string("failed")) : std::string("failed");
        if (r.error.is_object() && r.error.contains("hint") && r.error["hint"].is_string() &&
            !r.error["hint"].get<std::string>().empty())
            why += " (" + r.error["hint"].get<std::string>() + ")";
        return why;
    };
    h.present = [&I, state](Entity timeline, const TimelineSample& sample) { present(I, *state, timeline, sample); };

    I.commands.add({"timeline.play",
                    "Play a timeline document (*.timeline.json) from its start, or from `from` seconds.",
                    "Starts the Timeline component of `entity`, or, with only `path`, the Timeline entity that already "
                    "has that document (made "
                    "when the scene has none). `path` on an entity with a Timeline sets its document. The file is read "
                    "and checked now: an "
                    "invalid one is an error naming the JSON pointer. The timeline advances with the game clock in "
                    "fixed steps (game.step, "
                    "time.scale 0 waits), so the same calls at the same steps give the same result. Its items at "
                    "`from` fire (the ones before "
                    "it do not); at the end it sends the game event \"timeline.ended\" {id, path, time}. Playing one "
                    "that already plays starts "
                    "it over. Example: timeline.play {\"path\":\"assets/timelines/trailer.timeline.json\"}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the Timeline component. Without it: the one with `path`, or the only Timeline of the scene."},
               "path":{"type":"string","description":"Project path of the document, e.g. \"assets/timelines/trailer.timeline.json\". Replaces Timeline.path of `entity`; without `entity` it picks (or makes) the Timeline entity of that document."},
               "from":{"type":"number","minimum":0,"default":0,"description":"Seconds into the timeline to start at (clamped to its length)."},
               "loop":{"type":"boolean","description":"Replaces Timeline.loop: start again at the end. A timeline shorter than 0.1 s never loops."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       World& w = I.world;
                       const std::string path =
                           a.contains("path") && a["path"].is_string() ? a["path"].get<std::string>() : std::string();
                       if (a.contains("path") && !a["path"].is_string())
                           throw CommandError("invalid_argument", "timeline.play: `path` must be a string.",
                                              "Example: \"path\": \"assets/timelines/trailer.timeline.json\".");
                       const double from = number_arg(a, "from", "timeline.play", 0.0, false);
                       Entity e;
                       bool created = false;
                       if (a.contains("entity") && !a["entity"].is_null()) {
                           e = targets(I, a, "timeline.play", false).front();
                       } else if (!path.empty()) {
                           for (Entity c : w.entities_with(&World::type_of<Timeline>()))
                               if (alive(w, c) && w.get<Timeline>(c)->path == path) {
                                   e = c;
                                   break;
                               }
                           if (e.is_null()) {
                               e = w.create("timeline");
                               w.info(e).scriptSpawned = true;
                               w.add<Timeline>(e).path = path;
                               created = true;
                           }
                       } else {
                           e = targets(I, a, "timeline.play", false).front();
                       }
                       Timeline& tl = *w.get<Timeline>(e);
                       const std::string oldPath = tl.path;
                       if (!path.empty()) tl.path = path;
                       std::optional<bool> loop;
                       if (a.contains("loop") && a["loop"].is_boolean()) loop = a["loop"].get<bool>();
                       if (auto r = timeline_play(w, e, from, loop); !r.ok()) {
                           // A failed play changes nothing: the entity keeps the document it was playing, and one made for this call is removed.
                           if (created) {
                               w.destroy(e);  // deferred like every destroy: gone at the end of the frame
                           } else {
                               tl.path = oldPath;
                           }
                           throw CommandError("invalid_argument", "timeline.play: " + r.error().message,
                                              r.error().hint.empty()
                                                  ? "timeline.check (CLI, editor) lists every problem of the file."
                                                  : r.error().hint);
                       }
                       return state_of(w, e);
                   });

    I.commands.add({"timeline.stop", "Stop a playing timeline where it is.",
                    "Ends the Timeline of `entity` (without `entity`: every one that plays): its music stops and its "
                    "cards and fades "
                    "are removed. What the property tracks wrote stays. No \"timeline.ended\" event is sent. Example: "
                    "timeline.stop {}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the Timeline. Without it: all of them."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       Json stopped = Json::array();
                       for (Entity e : targets(I, a, "timeline.stop", true)) {
                           timeline_stop(I.world, e);
                           stopped.push_back(I.world.id_of(e));
                       }
                       return Json::object({{"stopped", stopped}});
                   });

    I.commands.add({"timeline.seek", "Move a timeline to a time and show the picture there; nothing fires.",
                    "Sets the time of the Timeline of `entity` (the only one when it is not given) to `t` seconds "
                    "(clamped to its length). "
                    "The property tracks (entity and camera moves) are applied at that time at the next step, and the "
                    "cards, fades and "
                    "music state follow while it plays; sounds, events, commands and animation starts of the time "
                    "skipped do not fire. Use "
                    "it with game.step to look at one moment: timeline.seek {\"t\": 12.5}, game.step {\"frames\": 1}, "
                    "game.screenshot. "
                    "Example: timeline.seek {\"entity\":\"trailer\",\"t\":12.5}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"required":["t"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the Timeline. Without it: the only Timeline of the scene."},
               "t":{"type":"number","minimum":0,"description":"Seconds from the start of the timeline."}}})"),
                    false, "game"},
                   [&I](const Json& a) {
                       const double t = number_arg(a, "t", "timeline.seek", 0.0, true);
                       const Entity e = targets(I, a, "timeline.seek", false).front();
                       if (auto r = timeline_seek(I.world, e, t); !r.ok())
                           throw CommandError("invalid_argument", "timeline.seek: " + r.error().message,
                                              r.error().hint);
                       return state_of(I.world, e);
                   });

    I.commands.add(
        {"timeline.state", "Which timelines play, and where they are.",
         "Returns {timelines: [{id, path, playing, ended, time, duration, loop, speed}], count} for the Timeline of "
         "`entity`, or for every one. `duration` is 0 until the document has been read (the first step after "
         "timeline.play "
         "or Timeline.autoplay). Example: timeline.state {}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the Timeline. Without it: all of them."}}})"),
         true, "game"},
        [&I](const Json& a) {
            Json list = Json::array();
            for (Entity e : targets(I, a, "timeline.state", true)) list.push_back(state_of(I.world, e));
            return Json::object({{"timelines", list}, {"count", list.size()}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"timeline.play", capability_sets::changes_state()},
                                                 {"timeline.stop", capability_sets::changes_state()},
                                                 {"timeline.seek", capability_sets::changes_state()},
                                                 {"timeline.state", capability_sets::reads()},
                                             });
}

}  // namespace fa
