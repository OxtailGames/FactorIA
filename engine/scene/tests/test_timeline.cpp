// Timeline documents (fa/scene/timeline.h): the format and its errors, sampling, the crossing rule of one-shot items, loops, loading.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <limits>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/components.h"
#include "fa/scene/timeline.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// One track of each kind on a 20 s timeline: the document of docs/animation/ANIMATION_TIMELINE.md, "Timeline documents".
Json trailer() {
    return Json::parse(R"({
      "format": "factoria.timeline/1",
      "doc": "The trailer.",
      "duration": 20,
      "tracks": [
        {"kind": "property", "name": "camera move", "entity": "cam", "component": "Transform", "field": "position",
         "keys": [{"t": 0, "value": [0, 0, 10]}, {"t": 10, "value": [20, 0, 10], "interp": "quadOut"}]},
        {"kind": "property", "name": "hero spin", "entity": "hero", "component": "Transform", "field": "rotation.z",
         "keys": [{"t": 0, "value": 0}, {"t": 4, "value": 360}]},
        {"kind": "animation", "name": "hero anim", "entity": "hero",
         "items": [{"at": 1, "clip": "walk", "speed": 1.5, "loop": true}, {"at": 6, "clip": "wave", "entity": "friend"}]},
        {"kind": "card", "name": "titles",
         "items": [{"at": 2, "duration": 4, "text": "Coming 2027", "fadeIn": 1, "fadeOut": 1,
                    "style": {"size": 0.1, "color": "#ffcc00", "align": "left", "background": "#00000080"},
                    "position": [0.1, 0.5]},
                   {"at": 8, "duration": 3, "words": [{"t": 0, "text": "Find"}, {"t": 1, "text": "the"}, {"t": 2, "text": "light"}]}]},
        {"kind": "fade", "name": "fades", "items": [{"at": 0, "duration": 2, "from": 1, "to": 0},
                                                      {"at": 18, "duration": 2, "color": "#000000", "from": 0, "to": 1}]},
        {"kind": "sound", "name": "sfx", "items": [{"at": 3, "sound": "assets/sfx/whoosh.wav", "volume": 0.5, "bus": "ui"}]},
        {"kind": "music", "name": "score", "items": [{"at": 0, "music": "assets/music/theme.song.json", "volume": 0.8, "fadeIn": 2, "fadeOut": 3}]},
        {"kind": "event", "name": "cues", "items": [{"at": 12, "name": "title_shown", "data": {"scene": 2}}]},
        {"kind": "command", "name": "shakes", "items": [{"at": 5, "command": "feel.shake", "args": {"amount": 0.5}}]}
      ],
      "markers": [{"t": 10, "name": "drop"}, {"t": 2, "name": "title"}]
    })");
}

std::shared_ptr<const TimelineDoc> parse_ok(const Json& j, std::vector<TimelineIssue>* issues = nullptr) {
    auto r = parse_timeline(j, "t.timeline.json", issues);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
    return *r;
}

// A timeline document with the one track `track` and a duration of 10 s.
Json one_track(const std::string& track, const std::string& extra = {}) {
    return Json::parse(R"({"format": "factoria.timeline/1", "duration": 10, "tracks": [)" + track + "]" +
                       (extra.empty() ? "" : ", " + extra) + "}");
}

const TimelineIssue* find_issue(const std::vector<TimelineIssue>& issues, const std::string& pointer) {
    for (const TimelineIssue& i : issues)
        if (i.pointer == pointer) return &i;
    return nullptr;
}

// Parses `j` and checks that it fails at `pointer` with a message containing `message` and a hint containing `hint`.
void fails_at(const Json& j, const std::string& pointer, const std::string& message, const std::string& hint = {}) {
    std::vector<TimelineIssue> issues;
    auto r = parse_timeline(j, "t.timeline.json", &issues);
    CHECK_MESSAGE(!r.ok(), "expected an error at " << pointer);
    const TimelineIssue* i = find_issue(issues, pointer);
    REQUIRE_MESSAGE(i != nullptr, "no issue at " << pointer << " in: " << j.dump());
    CHECK_MESSAGE(i->error, pointer);
    CHECK_MESSAGE(i->message.find(message) != std::string::npos,
                  pointer << ": '" << i->message << "' lacks '" << message << "'");
    CHECK_MESSAGE(!i->hint.empty(), pointer << " has no hint");
    CHECK_MESSAGE(i->hint.find(hint) != std::string::npos,
                  pointer << ": hint '" << i->hint << "' lacks '" << hint << "'");
    if (!r.ok()) CHECK_MESSAGE(r.error().message.find("t.timeline.json") != std::string::npos, r.error().message);
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ format --

TEST_CASE("timeline: a document with every track kind parses, items sorted, markers sorted") {
    std::vector<TimelineIssue> issues;
    auto doc = parse_ok(trailer(), &issues);
    CHECK(issues.empty());
    const TimelineDoc& d = *doc;
    CHECK(d.duration == 20.0);
    CHECK(d.description == "The trailer.");
    REQUIRE(d.tracks.size() == 9);
    CHECK(d.tracks[0].kind == TimelineTrackKind::Property);
    CHECK(d.tracks[0].name == "camera move");
    CHECK(d.tracks[0].entity == "cam");
    CHECK(d.tracks[0].property.component == "Transform");
    CHECK(d.tracks[0].property.field == "position");
    CHECK(d.tracks[0].property.keys.size() == 2);
    CHECK(d.tracks[1].property.channel == 2);

    const TimelineTrack& anim = d.tracks[2];
    REQUIRE(anim.items.size() == 2);
    CHECK(anim.items[0].clip == "walk");
    CHECK(anim.items[0].entity == "hero");  // the track's entity
    CHECK(anim.items[0].speed == doctest::Approx(1.5f));
    CHECK(anim.items[0].loop);
    CHECK(anim.items[1].entity == "friend");  // the item's own entity wins

    const TimelineTrack& cards = d.tracks[3];
    REQUIRE(cards.items.size() == 2);
    CHECK(cards.items[0].text == "Coming 2027");
    CHECK(cards.items[0].style.size == doctest::Approx(0.1f));
    CHECK(cards.items[0].style.align == TimelineAlign::Left);
    CHECK(cards.items[0].style.color.r == doctest::Approx(1.0f));
    CHECK(cards.items[0].style.background.a == doctest::Approx(0.5f).epsilon(0.01));
    CHECK(cards.items[0].position.x == doctest::Approx(0.1f));
    CHECK(cards.items[1].text == "Find the light");  // joined from the words
    CHECK(cards.items[1].words.size() == 3);

    const TimelineTrack& fades = d.tracks[4];
    CHECK(fades.items[0].from == 1.0f);
    CHECK(fades.items[1].to == 1.0f);

    CHECK(d.tracks[5].items[0].file == "assets/sfx/whoosh.wav");
    CHECK(d.tracks[5].items[0].bus == "ui");
    CHECK(d.tracks[6].items[0].file == "assets/music/theme.song.json");
    CHECK(d.tracks[6].items[0].fadeOut == 3.0);
    CHECK(d.tracks[7].items[0].name == "title_shown");
    CHECK(d.tracks[7].items[0].data["scene"] == 2);
    CHECK(d.tracks[8].items[0].command == "feel.shake");
    CHECK(d.tracks[8].items[0].data["amount"] == 0.5);

    REQUIRE(d.markers.size() == 2);
    CHECK(d.markers[0].name == "title");  // sorted by t
    CHECK(d.markers[1].t == 10.0);
}

TEST_CASE("timeline: items are sorted by at and keep the position they had in the file") {
    auto doc = parse_ok(one_track(R"({"kind": "event", "items": [{"at": 5, "name": "b"}, {"at": 1, "name": "a"}]})"));
    REQUIRE(doc->tracks[0].items.size() == 2);
    CHECK(doc->tracks[0].items[0].name == "a");
    CHECK(doc->tracks[0].items[0].source == 1);
    CHECK(doc->tracks[0].items[1].source == 0);
    CHECK(doc->tracks[0].name == "event0");  // the default name
}

TEST_CASE("timeline: an empty timeline is fine") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 5, "tracks": []})"));
    CHECK(doc->tracks.empty());
    CHECK(sample_timeline(*doc, 1.0).cards.empty());
    CHECK(step_timeline(*doc, 0, 1, false).ended == false);
}

TEST_CASE("timeline: errors name the file, the JSON pointer, and say how to fix it") {
    // the file
    fails_at(Json::array(), "", "must be a JSON object", "factoria.timeline/1");
    fails_at(Json::parse(R"({"duration": 5, "tracks": []})"), "/format", "missing `format`", "Add \"format\"");
    fails_at(Json::parse(R"({"format": "factoria.timeline/1", "tracks": []})"), "/duration", "missing `duration`",
             "\"duration\": 30");
    fails_at(Json::parse(R"({"format": "factoria.timeline/1", "duration": 0, "tracks": []})"), "/duration", "above 0",
             "duration");
    fails_at(Json::parse(R"({"format": "factoria.timeline/1", "duration": 9000, "tracks": []})"), "/duration",
             "up to 3600");
    fails_at(Json::parse(R"({"format": "factoria.timeline/1", "duration": 5})"), "/tracks", "missing `tracks`",
             "\"tracks\": []");
    fails_at(Json::parse(R"({"format": "factoria.timeline/1", "duration": 5, "tracks": [], "track": []})"), "/track",
             "unknown key", "tracks");
    // a track
    fails_at(one_track(R"(5)"), "/tracks/0", "must be an object", "kind");
    fails_at(one_track(R"({"items": []})"), "/tracks/0/kind", "needs a `kind`", "property");
    fails_at(one_track(R"({"kind": "cards"})"), "/tracks/0/kind", "unknown track kind", "card");
    fails_at(one_track(R"({"kind": "card", "keys": []})"), "/tracks/0/keys", "unknown key", "property track");
    fails_at(one_track(R"({"kind": "sound", "entity": "x"})"), "/tracks/0/entity", "unknown key",
             "Only property and animation");
    fails_at(one_track(R"({"kind": "property", "component": "Transform", "field": "position", "items": []})"),
             "/tracks/0/items", "unknown key", "`keys`");
    fails_at(one_track(R"({"kind": "card", "name": "a"}, {"kind": "fade", "name": "a"})"), "/tracks/1/name",
             "two tracks are called 'a'", "own `name`");
    fails_at(one_track(R"({"kind": "card", "muted": 1})"), "/tracks/0/muted", "true or false");
    fails_at(one_track(R"({"kind": "card", "items": 3})"), "/tracks/0/items", "must be an array");
    fails_at(
        one_track(
            R"({"kind": "property", "entity": "a//b", "field": "position", "keys": [{"t": 0, "value": [0, 0, 0]}]})"),
        "/tracks/0/entity", "empty name", "single '/'");
    // property tracks use the clip reader: its pointers, under the track
    fails_at(
        one_track(
            R"({"kind": "property", "field": "position", "keys": [{"t": 0, "value": [0, 0, 0]}, {"t": 99, "value": [0, 0, 0]}]})"),
        "/tracks/0/keys/1/t", "past the clip's duration", "Raise");
    fails_at(one_track(R"({"kind": "property", "field": "pos", "keys": [{"t": 0, "value": 1}]})"), "/tracks/0/field",
             "no field 'pos'", "position");
    fails_at(
        one_track(R"({"kind": "property", "component": "Sprit", "field": "color", "keys": [{"t": 0, "value": 1}]})"),
        "/tracks/0/component", "unknown component", "Sprite");
    fails_at(one_track(R"({"kind": "property", "entity": "a", "field": "rotation.z", "keys": [{"t": 0, "value": 1}]},
                          {"kind": "property", "entity": "a", "field": "rotation.z", "keys": [{"t": 0, "value": 2}]})"),
             "/tracks/1/field", "already driven");
    // items
    fails_at(one_track(R"({"kind": "event", "items": [{"name": "x"}]})"), "/tracks/0/items/0/at", "needs `at`",
             "Example");
    fails_at(one_track(R"({"kind": "event", "items": [{"at": 11, "name": "x"}]})"), "/tracks/0/items/0/at",
             "0 to the timeline's duration");
    fails_at(one_track(R"({"kind": "event", "items": [{"at": 1, "name": "x", "clip": "walk"}]})"),
             "/tracks/0/items/0/clip", "unknown key", "animation track");
    fails_at(one_track(R"({"kind": "event", "items": [{"at": 1}]})"), "/tracks/0/items/0/name", "`name` is missing",
             "world.on");
    fails_at(one_track(R"({"kind": "event", "items": [{"at": 1, "name": "x", "data": []}]})"), "/tracks/0/items/0/data",
             "must be an object");
    fails_at(one_track(R"({"kind": "event", "items": [7]})"), "/tracks/0/items/0", "must be an object");
    fails_at(one_track(R"({"kind": "animation", "items": [{"at": 1}]})"), "/tracks/0/items/0/clip", "`clip` is missing",
             "Animator");
    fails_at(one_track(R"({"kind": "animation", "items": [{"at": 1, "clip": "a", "speed": 99}]})"),
             "/tracks/0/items/0/speed", "0.05 to 20");
    fails_at(one_track(R"({"kind": "sound", "items": [{"at": 1}]})"), "/tracks/0/items/0/sound", "`sound` is missing",
             "whoosh");
    fails_at(one_track(R"({"kind": "sound", "items": [{"at": 1, "sound": "a.wav", "volume": 2}]})"),
             "/tracks/0/items/0/volume", "0 to 1");
    fails_at(one_track(R"({"kind": "sound", "items": [{"at": 1, "sound": "a.wav", "bus": ""}]})"),
             "/tracks/0/items/0/bus", "mixer bus", "sfx");
    // cards
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "text": "x"}]})"), "/tracks/0/items/0/duration",
             "needs `duration`", "seconds");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 0, "text": "x"}]})"),
             "/tracks/0/items/0/duration", "above 0");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 9, "duration": 3, "text": "x"}]})"),
             "/tracks/0/items/0/duration", "after the timeline's duration", "at most 1.00 s");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2}]})"), "/tracks/0/items/0/text",
             "needs `text`", "words");
    fails_at(
        one_track(
            R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "x", "fadeIn": 1.5, "fadeOut": 1.5}]})"),
        "/tracks/0/items/0/fadeOut", "longer than the card's duration", "Shorten");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "x", "style": {"size": 5}}]})"),
             "/tracks/0/items/0/style/size", "fraction of the screen height");
    fails_at(one_track(
                 R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "x", "style": {"align": "middle"}}]})"),
             "/tracks/0/items/0/style/align", "left", "center");
    fails_at(
        one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "x", "style": {"colour": "red"}}]})"),
        "/tracks/0/items/0/style/colour", "unknown key", "color");
    fails_at(
        one_track(
            R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "x", "style": {"color": "notacolor"}}]})"),
        "/tracks/0/items/0/style/color", "not a colour", "#rrggbb");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "x", "position": [2, 0.5]}]})"),
             "/tracks/0/items/0/position", "from 0 to 1", "bottom centre");
    // per-word timing
    fails_at(
        one_track(
            R"({"kind": "card", "items": [{"at": 1, "duration": 2, "words": [{"t": 1, "text": "a"}, {"t": 0.5, "text": "b"}]}]})"),
        "/tracks/0/items/0/words/1/t", "before the previous word", "ascending");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "words": [{"t": 3, "text": "a"}]}]})"),
             "/tracks/0/items/0/words/0/t", "card's duration");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "words": [{"text": "a"}]}]})"),
             "/tracks/0/items/0/words/0/t", "needs `t`");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "words": [{"t": 0}]}]})"),
             "/tracks/0/items/0/words/0/text", "`text` is missing");
    fails_at(one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 2, "words": []}]})"),
             "/tracks/0/items/0/words", "at least one word");
    fails_at(
        one_track(
            R"({"kind": "card", "items": [{"at": 1, "duration": 2, "text": "Hello", "words": [{"t": 0, "text": "Bye"}]}]})"),
        "/tracks/0/items/0/text", "say different things", "Leave `text` out");
    // fades and music do not overlap
    fails_at(one_track(R"({"kind": "fade", "items": [{"at": 1, "duration": 3}, {"at": 2, "duration": 1}]})"),
             "/tracks/0/items/1/at", "two fades cannot overlap", "another fade track");
    fails_at(
        one_track(
            R"({"kind": "music", "items": [{"at": 1, "music": "a.ogg", "duration": 3}, {"at": 2, "music": "b.ogg"}]})"),
        "/tracks/0/items/1/at", "one song at a time", "second music track");
    fails_at(one_track(R"({"kind": "music", "items": [{"at": 1, "music": "a.ogg"}, {"at": 5, "music": "b.ogg"}]})"),
             "/tracks/0/items/1/at", "has no duration and plays");
    fails_at(one_track(R"({"kind": "music", "items": [{"at": 1, "music": "a.ogg", "fadeIn": 6, "fadeOut": 6}]})"),
             "/tracks/0/items/0/fadeOut", "time the music plays");
    fails_at(one_track(R"({"kind": "fade", "items": [{"at": 1, "duration": 1, "from": 2}]})"), "/tracks/0/items/0/from",
             "0 (clear) to 1");
    // commands
    fails_at(one_track(R"({"kind": "command", "items": [{"at": 1, "command": "assets.import"}]})"),
             "/tracks/0/items/0/command", "may not call 'assets.import'", "event");
    fails_at(one_track(R"({"kind": "command", "items": [{"at": 1, "command": "feel.shak"}]})"),
             "/tracks/0/items/0/command", "may not call", "feel.shake");
    fails_at(one_track(R"({"kind": "command", "items": [{"at": 1, "command": "feel.shake", "args": 3}]})"),
             "/tracks/0/items/0/args", "must be an object");
    // markers
    fails_at(one_track(R"({"kind": "card"})", R"("markers": [{"t": 99, "name": "x"}])"), "/markers/0/t",
             "0 to the timeline's duration");
    fails_at(one_track(R"({"kind": "card"})", R"("markers": [{"t": 1}])"), "/markers/0/name", "`name` is missing",
             "drop");
    fails_at(one_track(R"({"kind": "card"})", R"("markers": 4)"), "/markers", "must be an array");
}

TEST_CASE("timeline: several problems are all listed, and the Error counts the rest") {
    std::vector<TimelineIssue> issues;
    auto r = parse_timeline(one_track(R"({"kind": "event", "items": [{"at": 1}, {"at": 2}, {"name": "x"}]})"),
                            "t.timeline.json", &issues);
    REQUIRE_FALSE(r.ok());
    CHECK(find_issue(issues, "/tracks/0/items/0/name") != nullptr);
    CHECK(find_issue(issues, "/tracks/0/items/1/name") != nullptr);
    CHECK(find_issue(issues, "/tracks/0/items/2/at") != nullptr);
    CHECK(r.error().message.find("(and 2 more problems)") != std::string::npos);
}

TEST_CASE("timeline: warnings do not stop it") {
    std::vector<TimelineIssue> issues;
    auto doc = parse_ok(one_track(R"({"kind": "fade", "items": [{"at": 1, "duration": 1, "from": 0.5, "to": 0.5}]})",
                                  R"("markers": [{"t": 1, "name": "a"}, {"t": 2, "name": "a"}])"),
                        &issues);
    REQUIRE(issues.size() == 2);
    CHECK_FALSE(issues[0].error);
    CHECK(find_issue(issues, "/tracks/0/items/0/to") != nullptr);
    CHECK(find_issue(issues, "/markers/1/name") != nullptr);
}

TEST_CASE("timeline: the command whitelist is the effects' plus fade, vfx.play and ui.caption") {
    for (const char* c : {"feel.shake", "feel.hitStop", "audio.music", "feel.fade", "vfx.play", "ui.caption"})
        CHECK_MESSAGE(timeline_command_allowed(c), c);
    for (const char* c : {"assets.import", "audio.create", "feel.settings", "scene.load", "timeline.play"})
        CHECK_MESSAGE(!timeline_command_allowed(c), c);
}

TEST_CASE("timeline: the missing files are named with their pointer") {
    auto doc = parse_ok(trailer());
    auto missing = timeline_missing_assets(
        *doc, [](const std::string& f) { return f != "assets/sfx/whoosh.wav" && f != "ui.ttf"; });
    REQUIRE(missing.size() == 1);
    CHECK(missing[0].pointer == "/tracks/5/items/0/sound");
    CHECK(timeline_missing_assets(*doc, [](const std::string&) { return true; }).empty());
    auto music =
        timeline_missing_assets(*doc, [](const std::string& f) { return f.find("theme") == std::string::npos; });
    REQUIRE(music.size() == 1);
    CHECK(music[0].pointer == "/tracks/6/items/0/music");
}

TEST_CASE("timeline: the entities of a document resolve below the Timeline's entity, or by id") {
    ensure_builtin_components();
    World w;
    Entity root = w.create("director", "director");
    Entity cam = w.create("cam", "cam");
    w.set_parent(cam, root);
    w.add<Camera>(cam);
    Entity hero = w.create("hero", "hero_id");
    w.set_parent(hero, root);
    auto doc = parse_ok(one_track(
        R"({"kind": "property", "entity": "cam", "component": "Camera", "field": "fov", "keys": [{"t": 0, "value": 1}]},
                                     {"kind": "property", "entity": "hero_id", "component": "Camera", "field": "fov", "keys": [{"t": 0, "value": 1}]},
                                     {"kind": "animation", "entity": "heroo", "items": [{"at": 1, "clip": "a"}, {"at": 2, "clip": "b", "entity": "hero"}]})"));
    CHECK(*resolve_timeline_entity(w, root, "") == root);
    CHECK(*resolve_timeline_entity(w, root, "cam") == cam);
    CHECK(*resolve_timeline_entity(w, root, "hero_id") == hero);
    auto issues = timeline_check_entities(w, root, *doc);
    REQUIRE(issues.size() == 2);
    CHECK(issues[0].pointer == "/tracks/1/entity");  // hero has no Camera
    CHECK(issues[0].message.find("no Camera component") != std::string::npos);
    CHECK(issues[1].pointer == "/tracks/2/items/0/entity");
    CHECK(issues[1].hint.find("hero") != std::string::npos);  // did you mean
}

// ----------------------------------------------------------------------------------------------------------- sampling --

TEST_CASE("timeline: property tracks sample like clip tracks") {
    auto doc = parse_ok(trailer());
    TimelineSample s = sample_timeline(*doc, 2.0);
    REQUIRE(s.properties.size() == 2);
    CHECK(s.properties[0].track == 0);
    CHECK(s.properties[0].value[0] > 0.0f);  // quadOut: the camera moved
    CHECK(s.properties[0].value[0] < 20.0f);
    CHECK(s.properties[1].value[0] == doctest::Approx(180.0f));                            // half of the 4 s spin
    CHECK(sample_timeline(*doc, 15.0).properties[1].value[0] == doctest::Approx(360.0f));  // held after the last key
    CHECK(sample_timeline(*doc, -3.0).properties[0].value[2] == doctest::Approx(10.0f));   // clamped to the start
}

TEST_CASE("timeline: a card is shown from at up to, not including, at + duration, with a linear fade in and out") {
    auto doc = parse_ok(trailer());
    CHECK(sample_timeline(*doc, 1.99).cards.empty());
    TimelineSample s = sample_timeline(*doc, 2.0);
    REQUIRE(s.cards.size() == 1);
    CHECK(s.cards[0].alpha == doctest::Approx(0.0));  // shown, fading in
    CHECK(s.cards[0].text == "Coming 2027");
    CHECK(s.cards[0].wordsShown == -1);
    CHECK(sample_timeline(*doc, 2.5).cards[0].alpha == doctest::Approx(0.5));
    CHECK(sample_timeline(*doc, 3.0).cards[0].alpha == doctest::Approx(1.0));
    CHECK(sample_timeline(*doc, 4.9).cards[0].alpha == doctest::Approx(1.0));
    CHECK(sample_timeline(*doc, 5.5).cards[0].alpha == doctest::Approx(0.5));
    CHECK(sample_timeline(*doc, 5.999).cards[0].alpha == doctest::Approx(0.001).epsilon(0.01));
    CHECK(sample_timeline(*doc, 6.0).cards.empty());  // the end is out
    CHECK(sample_timeline(*doc, 2.5).cards[0].localTime == doctest::Approx(0.5));
}

TEST_CASE("timeline: the words of a card appear at their time and stay") {
    auto doc = parse_ok(trailer());
    TimelineSample a = sample_timeline(*doc, 8.0);
    REQUIRE(a.cards.size() == 1);
    CHECK(a.cards[0].wordsShown == 1);
    CHECK(a.cards[0].text == "Find");
    CHECK(a.cards[0].alpha == doctest::Approx(1.0));  // no fades
    CHECK(sample_timeline(*doc, 8.99).cards[0].text == "Find");
    CHECK(sample_timeline(*doc, 9.0).cards[0].text == "Find the");
    CHECK(sample_timeline(*doc, 10.5).cards[0].text == "Find the light");
    CHECK(sample_timeline(*doc, 10.5).cards[0].wordsShown == 3);
    // a card whose first word starts later shows no text yet
    auto late = parse_ok(
        one_track(R"({"kind": "card", "items": [{"at": 1, "duration": 3, "words": [{"t": 1, "text": "x"}]}]})"));
    auto s = sample_timeline(*late, 1.5);
    REQUIRE(s.cards.size() == 1);
    CHECK(s.cards[0].text.empty());
    CHECK(s.cards[0].wordsShown == 0);
}

TEST_CASE("timeline: cards may overlap") {
    auto doc = parse_ok(one_track(
        R"({"kind": "card", "items": [{"at": 1, "duration": 4, "text": "a"}, {"at": 2, "duration": 4, "text": "b"}]})"));
    CHECK(sample_timeline(*doc, 3.0).cards.size() == 2);
}

TEST_CASE("timeline: a fade runs from `from` to `to`, then holds `to` until the next fade") {
    auto doc = parse_ok(trailer());
    TimelineSample s = sample_timeline(*doc, 0.0);
    REQUIRE(s.fades.size() == 1);
    CHECK(s.fades[0].color.a == doctest::Approx(1.0f));  // from black
    CHECK(sample_timeline(*doc, 1.0).fades[0].color.a == doctest::Approx(0.5f));
    CHECK(sample_timeline(*doc, 2.0).fades.empty());   // fully clear: left out
    CHECK(sample_timeline(*doc, 17.9).fades.empty());  // holds 0 between the fades
    CHECK(sample_timeline(*doc, 19.0).fades[0].color.a == doctest::Approx(0.5f));
    CHECK(sample_timeline(*doc, 20.0).fades[0].color.a == doctest::Approx(1.0f));  // the fade to black holds at the end
    CHECK(sample_timeline(*doc, 19.0).fades[0].color.r == doctest::Approx(0.0f));
    // two fade tracks stack
    auto two = parse_ok(one_track(R"({"kind": "fade", "items": [{"at": 0, "duration": 2, "color": "#ff0000"}]},
                                     {"kind": "fade", "items": [{"at": 0, "duration": 2, "color": "#0000ff"}]})"));
    CHECK(sample_timeline(*two, 1.0).fades.size() == 2);
    CHECK(sample_timeline(*two, 1.0).fades[1].track == 1);
    // a colour's own alpha scales the opacity
    auto tint = parse_ok(one_track(
        R"({"kind": "fade", "items": [{"at": 0, "duration": 2, "color": [0, 0, 0, 0.5], "from": 1, "to": 1}]})"));
    CHECK(sample_timeline(*tint, 1.0).fades[0].color.a == doctest::Approx(0.5f));
}

TEST_CASE("timeline: music has a gain from its fades while it plays") {
    auto doc = parse_ok(trailer());  // 0.8 volume, fadeIn 2, fadeOut 3, until the end (20 s)
    CHECK(sample_timeline(*doc, 0.0).music[0].gain == doctest::Approx(0.0));
    CHECK(sample_timeline(*doc, 1.0).music[0].gain == doctest::Approx(0.4));
    CHECK(sample_timeline(*doc, 10.0).music[0].gain == doctest::Approx(0.8));
    CHECK(sample_timeline(*doc, 18.5).music[0].gain == doctest::Approx(0.4));
    CHECK(sample_timeline(*doc, 20.0).music.empty());
    auto short_music =
        parse_ok(one_track(R"({"kind": "music", "items": [{"at": 2, "music": "a.ogg", "duration": 3}]})"));
    CHECK(sample_timeline(*short_music, 1.9).music.empty());
    CHECK(sample_timeline(*short_music, 4.9).music.size() == 1);
    CHECK(sample_timeline(*short_music, 5.0).music.empty());
}

TEST_CASE("timeline: a muted track does nothing") {
    auto doc = parse_ok(one_track(R"({"kind": "card", "muted": true, "items": [{"at": 0, "duration": 5, "text": "x"}]},
                                     {"kind": "sound", "muted": true, "items": [{"at": 1, "sound": "a.wav"}]})"));
    CHECK(doc->tracks[0].muted);
    CHECK(sample_timeline(*doc, 1.0).cards.empty());
    CHECK(step_timeline(*doc, 0, 5, false, true).fires.empty());
}

// ------------------------------------------------------------------------------------------------------------ crossing --

TEST_CASE(
    "timeline: a one-shot item fires when its time is in (time, time + dt]: at the end of a step, never at its start") {
    auto doc = parse_ok(one_track(
        R"({"kind": "event", "items": [{"at": 1, "name": "a"}, {"at": 2, "name": "b"}, {"at": 3, "name": "c"}]})"));
    // exactly at t1 (the new time): fires now
    TimelineStep s = step_timeline(*doc, 0.5, 0.5, false);
    REQUIRE(s.fires.size() == 1);
    CHECK(s.fires[0].item == 0);
    CHECK(s.fires[0].at == 1.0);
    CHECK(s.time == 1.0);
    CHECK_FALSE(s.ended);
    // exactly at t0 (where the step started): fired by the step before
    s = step_timeline(*doc, 1.0, 0.5, false);
    CHECK(s.fires.empty());
    // a long step takes every item in between, in order
    s = step_timeline(*doc, 0.5, 2.0, false);
    REQUIRE(s.fires.size() == 2);
    CHECK(s.fires[0].item == 0);
    CHECK(s.fires[1].item == 1);
    // however the steps are cut, each item fires once
    for (double dt : {0.1, 0.25, 0.3, 1.0 / 60.0, 0.5, 1.0}) {
        double t = 0.0;
        std::vector<int> counts(3, 0);
        bool first = true;
        for (int guard = 0; guard < 2000 && t < 3.0; ++guard) {
            TimelineStep step = step_timeline(*doc, t, dt, false, first);
            first = false;
            for (const TimelineFire& f : step.fires) ++counts[std::size_t(f.item)];
            t = step.time;
        }
        CHECK_MESSAGE((counts == std::vector<int>{1, 1, 1}), "dt " << dt);
    }
}

TEST_CASE("timeline: the first step of a play includes time 0; a seek fires nothing") {
    auto doc = parse_ok(
        one_track(R"({"kind": "sound", "items": [{"at": 0, "sound": "a.wav"}, {"at": 1, "sound": "b.wav"}]})"));
    CHECK(step_timeline(*doc, 0.0, 0.5, false, true).fires.size() == 1);  // fromStart: [0, 0.5]
    CHECK(step_timeline(*doc, 0.0, 0.5, false, false).fires.empty());     // (0, 0.5]
    CHECK(step_timeline(*doc, 0.0, 0.0, false, true).fires.size() == 1);  // dt 0 still plays the item at 0
    // a seek to 1 sets the time; the next step (1, ...] does not fire the item at 1
    CHECK(step_timeline(*doc, 1.0, 0.5, false).fires.empty());
}

TEST_CASE("timeline: a timeline that does not loop ends at its duration, items at the very end included") {
    auto doc =
        parse_ok(one_track(R"({"kind": "event", "items": [{"at": 10, "name": "end"}, {"at": 9, "name": "near"}]})"));
    TimelineStep s = step_timeline(*doc, 9.5, 5.0, false);
    CHECK(s.ended);
    CHECK(s.time == 10.0);
    REQUIRE(s.fires.size() == 1);
    CHECK(doc->tracks[0].items[s.fires[0].item].name == "end");
    s = step_timeline(*doc, 10.0, 1.0, false);  // already at the end: nothing again
    CHECK(s.ended);
    CHECK(s.fires.empty());
    CHECK_FALSE(step_timeline(*doc, 9.0, 0.5, false).ended);
    CHECK(step_timeline(*doc, 9.5, 0.5, false).ended);  // reaching the duration exactly ends it
}

TEST_CASE("timeline: a looping timeline wraps, and an item at 0 fires again at each lap") {
    auto doc = parse_ok(one_track(
        R"({"kind": "event", "items": [{"at": 0, "name": "start"}, {"at": 4, "name": "mid"}, {"at": 10, "name": "end"}]})"));
    TimelineStep s = step_timeline(*doc, 9.0, 2.0, true);
    CHECK_FALSE(s.ended);
    CHECK(s.wraps == 1);
    CHECK(s.time == doctest::Approx(1.0));
    // the end item of the lap that finished, then the start of the new one, in that order
    REQUIRE(s.fires.size() == 2);
    CHECK(doc->tracks[0].items[s.fires[0].item].name == "end");
    CHECK(s.fires[0].at == 10.0);
    CHECK(doc->tracks[0].items[s.fires[1].item].name == "start");
    CHECK(s.fires[1].at == 0.0);
    // landing exactly on the end wraps to 0 and fires both
    s = step_timeline(*doc, 9.0, 1.0, true);
    CHECK(s.wraps == 1);
    CHECK(s.time == 0.0);
    CHECK(s.fires.size() == 2);
    // the next step does not fire the item at 0 a second time
    s = step_timeline(*doc, 0.0, 1.0, true);
    CHECK(s.fires.empty());
    // every lap of a long step
    s = step_timeline(*doc, 0.0, 25.0, true);
    CHECK(s.wraps == 2);
    CHECK(s.time == doctest::Approx(5.0));
    CHECK(s.fires.size() == 7 /* (0, 10]: mid, end; [0, 10]: start, mid, end; [0, 5]: start, mid */);
}

TEST_CASE("timeline: a step longer than kTimelineMaxWraps laps is a count, not a clock") {
    auto doc = parse_ok(one_track(R"({"kind": "event", "items": [{"at": 5, "name": "x"}]})"));
    TimelineStep s = step_timeline(*doc, 0.0, 10.0 * (kTimelineMaxWraps + 5) + 3.0, true);
    CHECK(s.wraps == kTimelineMaxWraps);
    CHECK(s.fires.size() == std::size_t(kTimelineMaxWraps));
    CHECK(s.time == doctest::Approx(3.0));
}

// ------------------------------------------------------------------------------------------------------------ loading --

namespace {
struct TempDir {
    std::filesystem::path dir;
    explicit TempDir(const char* prefix) : dir(fs::make_temp_dir(prefix).value()) {}
    ~TempDir() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
        clear_timeline_cache();
    }
    TempDir(const TempDir&) = delete;
    TempDir& operator=(const TempDir&) = delete;
    std::string file(const char* name) const { return (dir / name).generic_string(); }
};
}  // namespace

TEST_CASE("timeline: every limit is an error with the count, at the array that is too long") {
    {
        Json tracks = Json::array();
        for (int i = 0; i < kTimelineMaxTracks + 1; ++i) tracks.push_back(Json::parse(R"({"kind": "card"})"));
        Json doc = Json::parse(R"({"format": "factoria.timeline/1", "duration": 10})");
        doc["tracks"] = tracks;
        fails_at(doc, "/tracks", "at most 64 tracks, this one has 65", "Merge tracks");
    }
    {
        Json items = Json::array();
        for (int i = 0; i < kTimelineMaxItems + 1; ++i) items.push_back(Json::parse(R"({"at": 1, "name": "x"})"));
        Json track = Json::parse(R"({"kind": "event"})");
        track["items"] = items;
        fails_at(one_track(track.dump()), "/tracks/0/items", "at most 2000 items, this one has 2001", "Split");
    }
    {
        Json keys = Json::array();
        for (int i = 0; i < kTimelineMaxKeys + 1; ++i) keys.push_back(Json::object({{"t", i * 0.0004}, {"value", 1}}));
        Json track =
            Json::parse(R"({"kind": "property", "entity": "a", "component": "Transform", "field": "rotation.z"})");
        track["keys"] = keys;
        fails_at(one_track(track.dump()), "/tracks/0/keys", "at most 20000 keys, this one has 20001", "Fewer keys");
    }
    {
        Json markers = Json::array();
        for (int i = 0; i < kTimelineMaxMarkers + 1; ++i)
            markers.push_back(Json::object({{"t", i * 0.001}, {"name", "m" + std::to_string(i)}}));
        Json doc = one_track(R"({"kind": "card"})");
        doc["markers"] = markers;
        fails_at(doc, "/markers", "at most 1000 markers, this one has 1001", "Keep the markers");
    }
    // the words of a card, and the text of a card, a word and the words joined
    const std::string card = R"({"kind": "card", "items": [)";
    {
        Json words = Json::array();
        for (int i = 0; i < kTimelineMaxWords + 1; ++i)
            words.push_back(Json::object({{"t", i * 0.001}, {"text", "w"}}));
        Json item = Json::object({{"at", 1}, {"duration", 2}, {"words", words}});
        fails_at(one_track(card + item.dump() + "]}"), "/tracks/0/items/0/words", "at most 400 words, this one has 401",
                 "two cards");
    }
    const std::string big(std::size_t(kTimelineMaxTextBytes) + 1, 'x');
    fails_at(one_track(card + R"({"at": 1, "duration": 2, "text": ")" + big + R"("}]})"), "/tracks/0/items/0/text",
             "text is 4001 bytes, a card holds at most 4000", "several cards");
    fails_at(one_track(card + R"({"at": 1, "duration": 2, "words": [{"t": 0, "text": ")" + big + R"("}]}]})"),
             "/tracks/0/items/0/words/0/text", "a word is 4001 bytes", "several cards");
    {
        Json words = Json::array();  // 100 words of 49 bytes: each is small, the joined text is 5000 bytes
        for (int i = 0; i < 100; ++i) words.push_back(Json::object({{"t", i * 0.01}, {"text", std::string(49, 'y')}}));
        Json item = Json::object({{"at", 1}, {"duration", 2}, {"words", words}});
        std::vector<TimelineIssue> issues;
        auto r = parse_timeline(one_track(card + item.dump() + "]}"), "t.timeline.json", &issues);
        CHECK_FALSE(r.ok());
        const TimelineIssue* i = find_issue(issues, "/tracks/0/items/0/words");
        REQUIRE(i != nullptr);
        CHECK(i->message.find("joined are 4999 bytes") != std::string::npos);
        CHECK_FALSE(i->hint.empty());
    }
    // at the limit it parses
    {
        Json words = Json::array();
        for (int i = 0; i < kTimelineMaxWords; ++i) words.push_back(Json::object({{"t", i * 0.001}, {"text", "w"}}));
        Json item = Json::object({{"at", 1}, {"duration", 2}, {"words", words}});
        std::vector<TimelineIssue> issues;
        auto r = parse_timeline(one_track(card + item.dump() + "]}"), "t.timeline.json", &issues);
        CHECK_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
    }
}

TEST_CASE("timeline: `at` that is infinite, NaN or negative is refused at the item") {
    const std::string evt = R"({"kind": "event", "items": [)";
    for (const double bad : {std::numeric_limits<double>::infinity(), -std::numeric_limits<double>::infinity(),
                             std::numeric_limits<double>::quiet_NaN(), -0.5, 10.5}) {
        Json item = Json::parse(R"({"name": "x"})");
        item["at"] = bad;
        Json doc = one_track(evt + item.dump() + "]}");
        if (!std::isfinite(bad))
            doc["tracks"][0]["items"][0]["at"] = bad;  // dump() would write null: set it after parsing
        std::vector<TimelineIssue> issues;
        auto r = parse_timeline(doc, "t.timeline.json", &issues);
        CHECK_FALSE(r.ok());
        const TimelineIssue* i = find_issue(issues, "/tracks/0/items/0/at");
        REQUIRE_MESSAGE(i != nullptr, "at " << bad);
        CHECK(i->message.find("at must be a number of seconds") != std::string::npos);
        CHECK_FALSE(i->hint.empty());
    }
    // 1e999 in the text of the file is infinity for the parser: the same error
    auto parsed = parse_json(
        R"({"format": "factoria.timeline/1", "duration": 10, "tracks": [{"kind": "event", "items": [{"at": 1e999, "name": "x"}]}]})",
        "t.timeline.json");
    if (parsed.ok()) {
        std::vector<TimelineIssue> issues;
        CHECK_FALSE(parse_timeline(*parsed, "t.timeline.json", &issues).ok());
        CHECK(find_issue(issues, "/tracks/0/items/0/at") != nullptr);
    }
}

TEST_CASE("timeline: a track without a name is called after its kind and position; a clash points at the right place") {
    // track 0 is called "card1" explicitly, the second card (position 1) would get the default "card1": the error is on the track
    // that has no name, and says why it is called that
    const Json doc = one_track(R"({"kind": "card", "name": "card1"}, {"kind": "card"})");
    fails_at(doc, "/tracks/1", "has no `name`, so it is called 'card1'", "Give this track a `name`");
    // with a name written for both, the pointer is the `name`
    fails_at(one_track(R"({"kind": "card", "name": "a"}, {"kind": "card", "name": "a"})"), "/tracks/1/name",
             "two tracks are called 'a'");
}

TEST_CASE("timeline: load_timeline reads a file once and again after it changes") {
    TempDir tmp("fa_timeline");
    const std::string path = tmp.file("a.timeline.json");
    REQUIRE(fs::write_text(path, trailer().dump(2)).ok());
    auto a = load_timeline(path);
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? "" : a.error().message));
    CHECK((*a)->tracks.size() == 9);
    CHECK((*load_timeline(path)).get() == (*a).get());  // the same document, from the cache

    Json changed = trailer();
    changed["duration"] = 30;
    REQUIRE(fs::write_text(path, changed.dump(2)).ok());
    auto b = load_timeline(path);
    REQUIRE(b.ok());
    CHECK((*b)->duration == 30.0);  // read again (the content differs)

    REQUIRE(fs::write_text(path, "{ not json").ok());
    auto bad = load_timeline(path);
    CHECK_FALSE(bad.ok());
    auto missing = load_timeline(tmp.file("nope.timeline.json"));
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("cannot read the timeline") != std::string::npos);
    CHECK(missing.error().hint.find("timeline.json") != std::string::npos);

    // a file that changes to a text of the same size is read again: the cache compares the content, not only the size and time
    {
        const std::string one = one_track(R"({"kind": "event", "items": [{"at": 1, "name": "aaa"}]})").dump();
        std::string two = one;
        two.replace(two.find("aaa"), 3, "bbb");
        REQUIRE(two.size() == one.size());
        REQUIRE(fs::write_text(path, one).ok());
        auto first = load_timeline(path);
        REQUIRE(first.ok());
        CHECK((*first)->tracks[0].items[0].name == "aaa");
        // the same size and the same modification time (a coarse file clock, or an editor that restores it): only the content
        // tells, and a file this fresh is compared, not trusted
        const auto stamp = std::filesystem::last_write_time(fs::path_from_utf8(path));
        REQUIRE(fs::write_text(path, two).ok());
        std::filesystem::last_write_time(fs::path_from_utf8(path), stamp);
        // The clock is given, so the decision does not depend on how long this test took: one second after the file's time it is
        // compared (read again), and a day later it is trusted (the cached document, by its size and time).
        const std::int64_t mtimeNs = fs::modified_time(path);
        auto second = load_timeline_at(path, nullptr, mtimeNs + 1'000'000'000);
        REQUIRE(second.ok());
        CHECK((*second)->tracks[0].items[0].name == "bbb");
        REQUIRE(fs::write_text(path, one).ok());
        std::filesystem::last_write_time(fs::path_from_utf8(path), stamp);
        auto trusted = load_timeline_at(path, nullptr, mtimeNs + 86'400'000'000'000);
        REQUIRE(trusted.ok());
        CHECK((*trusted)->tracks[0].items[0].name == "bbb");  // settled: not even read
    }

    REQUIRE(fs::write_text(path, one_track(R"({"kind": "event", "items": [{"at": 1}]})").dump()).ok());
    std::vector<TimelineIssue> issues;
    auto invalid = load_timeline(path, &issues);
    CHECK_FALSE(invalid.ok());
    CHECK(find_issue(issues, "/tracks/0/items/0/name") != nullptr);
}

// ------------------------------------------------------------------------------------------------- the component, schema --

TEST_CASE("timeline: the Timeline component is registered, with a doc string on every field, and runtime state is not "
          "saved") {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("Timeline");
    REQUIRE(t != nullptr);
    CHECK_FALSE(t->doc.empty());
    for (const char* f : {"path", "autoplay", "loop", "speed", "playing", "time", "duration"}) {
        const FieldInfo* fi = t->field(f);
        REQUIRE_MESSAGE(fi != nullptr, f);
        CHECK_MESSAGE(!fi->doc.empty(), f);
    }
    CHECK_FALSE(t->field("playing")->serialized);
    CHECK_FALSE(t->field("time")->serialized);
    CHECK(t->field("path")->serialized);
    World w;
    Entity e = w.create("t", "t");
    Timeline& tl = w.add<Timeline>(e);
    tl.rt.started = true;
    Timeline copy = tl;
    CHECK_FALSE(copy.rt.started);  // a copy starts its timeline again
}

TEST_CASE("timeline: the schema file lists every key the parser accepts") {
    auto text = fs::read_text(std::string(FA_REPO_ROOT) + "/schemas/timeline.schema.json");
    REQUIRE(text.ok());
    auto schema = parse_json(*text, "timeline.schema.json");
    REQUIRE(schema.ok());
    const Json& top = (*schema)["properties"];
    for (const char* k : {"$schema", "format", "doc", "duration", "tracks", "markers"})
        CHECK_MESSAGE(top.contains(k), k);
    CHECK((*schema)["properties"]["tracks"]["items"]["oneOf"].size() == 8);
    const Json& defs = (*schema)["$defs"];
    auto keys_of = [&](const char* def, std::initializer_list<const char*> keys) {
        REQUIRE_MESSAGE(defs.contains(def), std::string(def));
        for (const char* k : keys) {
            REQUIRE_MESSAGE(defs[def]["properties"].contains(k), (std::string(def) + "." + k));
            const bool described = defs[def]["properties"][k].contains("description") ||
                                   defs[def]["properties"][k].contains("$ref") ||
                                   defs[def]["properties"][k].contains("const");
            CHECK_MESSAGE(described, (std::string(def) + "." + k));
        }
    };
    keys_of("propertyTrack", {"kind", "name", "muted", "entity", "component", "field", "keys"});
    keys_of("animationTrack", {"kind", "name", "muted", "entity", "items"});
    keys_of("animationItem", {"at", "clip", "entity", "speed", "loop"});
    keys_of("cardItem", {"at", "duration", "text", "style", "position", "fadeIn", "fadeOut", "words"});
    keys_of("fadeItem", {"at", "duration", "color", "from", "to"});
    keys_of("soundItem", {"at", "sound", "volume", "bus"});
    keys_of("musicItem", {"at", "music", "volume", "fadeIn", "fadeOut", "duration"});
    keys_of("eventItem", {"at", "name", "data"});
    keys_of("commandItem", {"at", "command", "args"});
    // the easings of a key's `interp` are the clip reader's (clip_ease_names(), "linear" is in the first list with step and bezier)
    {
        REQUIRE(defs.contains("key"));
        const Json& any = defs["key"]["properties"]["interp"]["anyOf"];
        REQUIRE(any.size() == 2);
        std::set<std::string> listedEases;
        for (const Json& n : any[1]["enum"]) listedEases.insert(n.get<std::string>());
        std::set<std::string> eases(clip_ease_names().begin(), clip_ease_names().end());
        eases.erase("linear");
        CHECK(listedEases == eases);
        std::set<std::string> basic;
        for (const Json& n : any[0]["enum"]) basic.insert(n.get<std::string>());
        CHECK(basic == std::set<std::string>{"linear", "step", "bezier"});
    }
    // a card needs `text` or `words`
    {
        const Json& anyOf = defs["cardItem"]["anyOf"];
        REQUIRE(anyOf.size() == 2);
        CHECK(anyOf[0]["required"] == Json::parse(R"(["text"])"));
        CHECK(anyOf[1]["required"] == Json::parse(R"(["words"])"));
    }
    // the commands the schema lists are the ones the parser allows
    std::vector<std::string> listed;
    for (const Json& c : defs["commandItem"]["properties"]["command"]["enum"]) listed.push_back(c.get<std::string>());
    std::vector<std::string> allowed = timeline_allowed_commands();
    std::sort(listed.begin(), listed.end());
    std::sort(allowed.begin(), allowed.end());
    CHECK(listed == allowed);
}

// ------------------------------------------------------------------------------------------------------------ system --

namespace {

// A host that records what update_timeline asked for, in order. Documents come from memory (`docs`), so no project is needed.
struct Rec {
    std::vector<std::string> log;
    std::map<std::string, std::shared_ptr<const TimelineDoc>> docs;
    int presents = 0;
    float lastGain = -1.0f;
    std::vector<double> musicStarts;  // the start offset each play_music got
    std::size_t lastCards = 0, lastFades = 0;
    TimelineHost host() {
        TimelineHost h;
        h.play_sound = [this](const std::string& f, float v, const std::string& bus) {
            log.push_back("sound " + f + " " + bus + " " + std::to_string(int(v * 100)));
            return true;
        };
        h.play_music = [this](Entity, const std::string& f, float g, double start) {
            log.push_back("music " + f + " " + std::to_string(int(g * 100)));
            musicStarts.push_back(start);
            return true;
        };
        h.set_music_gain = [this](Entity, float g) {
            ++gainCalls;
            lastGain = g;
        };
        h.stop_music = [this](Entity) { log.push_back("stop_music"); };
        h.play_animation = [this](Entity, const std::string& clip, float speed, bool loop) {
            log.push_back("anim " + clip + " " + std::to_string(int(speed * 10)) + (loop ? " loop" : ""));
            return true;
        };
        h.call = [this](const std::string& c, const Json& a) {
            log.push_back("call " + c + " " + a.dump());
            return std::string();
        };
        h.present = [this](Entity, const TimelineSample& s) {
            ++presents;
            lastCards = s.cards.size();
            lastFades = s.fades.size();
        };
        h.load = [this](const std::string& p) -> std::shared_ptr<const TimelineDoc> {
            auto it = docs.find(p);
            return it == docs.end() ? nullptr : it->second;
        };
        return h;
    }
    int gainCalls = 0;
};

std::size_t count_of(const std::vector<std::string>& log, const std::string& prefix) {
    return std::size_t(
        std::count_if(log.begin(), log.end(), [&](const std::string& l) { return l.rfind(prefix, 0) == 0; }));
}

std::size_t game_events(World& w, const std::string& name) {
    std::size_t n = 0;
    for (const GameEvent& e : w.events().game)
        if (e.name == name) ++n;
    return n;
}

// A scene with a Timeline entity "director" (the only one) and a "hero" below it.
struct Scene {
    World w;
    Entity director, hero;
    Rec rec;
    Timeline* tl = nullptr;
    explicit Scene(const std::shared_ptr<const TimelineDoc>& doc, const char* path = "t.timeline.json") {
        ensure_builtin_components();
        director = w.create("director", "director");
        hero = w.create("hero", "hero");
        w.set_parent(hero, director);
        w.add<Transform>(director);
        w.add<Transform>(hero);
        tl = &w.add<Timeline>(director);
        tl->path = path;
        rec.docs[path] = doc;
    }
};

const char* kCues =
    R"({"kind": "sound", "name": "s", "items": [{"at": 0.1, "sound": "a.wav"}, {"at": 0.35, "sound": "b.wav"}]},
                       {"kind": "event", "name": "e", "items": [{"at": 0, "name": "go"}, {"at": 1.7, "name": "late", "data": {"n": 1}}]},
                       {"kind": "animation", "name": "a", "items": [{"at": 0.5, "clip": "wave", "entity": "hero", "speed": 1.5}]},
                       {"kind": "property", "name": "move", "entity": "hero", "component": "Transform", "field": "position",
                        "keys": [{"t": 0, "value": [0, 0, 0]}, {"t": 2, "value": [20, 10, 0]}]})";

}  // namespace

TEST_CASE(
    "timeline: update_timeline plays a document with the world clock: tracks written, items fired once, then ended") {
    Scene s(parse_ok(
        Json::parse(R"({"format": "factoria.timeline/1", "duration": 2, "tracks": [)" + std::string(kCues) + "]}")));
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 1.0f / 60.0f, host);
    CHECK_FALSE(s.tl->playing);  // not playing: waits for play / autoplay
    CHECK(s.rec.log.empty());
    s.tl->playing = true;
    update_timeline(s.w, 1.0f / 60.0f, host);  // the first step includes time 0
    CHECK(game_events(s.w, "go") == 1);
    CHECK(s.tl->duration == doctest::Approx(2.0f));
    for (int i = 0; i < 60; ++i) update_timeline(s.w, 1.0f / 60.0f, host);  // about 1 s in
    CHECK(s.tl->time == doctest::Approx(61.0f / 60.0f).epsilon(0.001));
    CHECK(count_of(s.rec.log, "sound a.wav sfx 100") == 1);
    CHECK(count_of(s.rec.log, "sound b.wav") == 1);
    CHECK(count_of(s.rec.log, "anim wave 15") == 1);
    // the property track wrote the hero's position at the time of the last step
    const Vec3 p = s.w.get<Transform>(s.hero)->position;
    CHECK(p.x == doctest::Approx(20.0f * s.tl->time / 2.0f).epsilon(0.001));
    CHECK(p.y == doctest::Approx(10.0f * s.tl->time / 2.0f).epsilon(0.001));
    CHECK(s.tl->playing);
    for (int i = 0; i < 70; ++i) update_timeline(s.w, 1.0f / 60.0f, host);  // past the end (2 s)
    CHECK_FALSE(s.tl->playing);
    CHECK(s.tl->time == doctest::Approx(2.0f));
    CHECK(game_events(s.w, "late") == 1);
    CHECK(game_events(s.w, "timeline.ended") == 1);
    CHECK(s.w.get<Transform>(s.hero)->position.x == doctest::Approx(20.0f));
    const std::size_t before = s.rec.log.size();
    for (int i = 0; i < 10; ++i) update_timeline(s.w, 1.0f / 60.0f, host);
    CHECK(s.rec.log.size() == before);  // it stays ended: nothing again, and no second ended event
    CHECK(game_events(s.w, "timeline.ended") == 1);
    // the event carries its item's data plus the timeline entity and the time
    bool found = false;
    for (const GameEvent& e : s.w.events().game)
        if (e.name == "late") {
            found = true;
            CHECK(e.data.value("n", 0) == 1);
            CHECK(e.data.value("timeline", std::string()) == "director");
            CHECK(e.data.value("time", 0.0) == doctest::Approx(1.7));
        }
    CHECK(found);
}

TEST_CASE("timeline: many small steps at awkward times fire every item exactly once (the clock is a double)") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 30, "tracks": [
        {"kind": "event", "name": "e", "items": [{"at": 0.1, "name": "a"}, {"at": 7.3, "name": "b"}, {"at": 29.99, "name": "c"},
                                                  {"at": 30, "name": "d"}]}]})"));
    for (float dt : {1.0f / 60.0f, 0.007f, 1.0f / 50.0f, 0.0133f}) {
        Scene s(doc);
        s.tl->playing = true;
        const TimelineHost host = s.rec.host();
        int steps = 0;
        while (s.tl->playing && steps < 20000) {
            update_timeline(s.w, dt, host);
            ++steps;
        }
        CHECK_MESSAGE(!s.tl->playing, "dt " << dt);
        for (const char* n : {"a", "b", "c", "d", "timeline.ended"})
            CHECK_MESSAGE(game_events(s.w, n) == 1, "dt " << dt << " event " << n);
        CHECK(s.tl->time == doctest::Approx(30.0f));
    }
}

TEST_CASE("timeline: a NaN or infinite dt or time moves nothing and fires nothing new") {
    auto doc =
        parse_ok(one_track(R"({"kind": "event", "items": [{"at": 0, "name": "zero"}, {"at": 5, "name": "five"}]})"));
    const double nan = std::nan(""), inf = HUGE_VAL;
    TimelineStep s = step_timeline(*doc, 2.0, nan, false);
    CHECK(s.time == 2.0);
    CHECK(s.fires.empty());
    CHECK_FALSE(s.ended);
    s = step_timeline(*doc, 2.0, inf, false);  // an infinite dt is 0 too, not "the whole timeline"
    CHECK(s.time == 2.0);
    CHECK(s.fires.empty());
    s = step_timeline(*doc, nan, 1.0, false);  // a NaN time restarts at 0
    CHECK(s.time == 1.0);
    s = step_timeline(*doc, -inf, 0.0, false);
    CHECK(s.time == 0.0);
    // the system: a NaN dt and a NaN Timeline.time do not poison the clock
    Scene sc(doc);
    sc.tl->playing = true;
    const TimelineHost host = sc.rec.host();
    update_timeline(sc.w, 0.5f, host);
    CHECK(game_events(sc.w, "zero") == 1);
    update_timeline(sc.w, float(nan), host);
    CHECK(sc.tl->time == doctest::Approx(0.5f));
    sc.tl->time = float(nan);
    update_timeline(sc.w, 0.5f, host);
    CHECK(std::isfinite(sc.tl->time));
    CHECK(sc.tl->time == doctest::Approx(0.5f));  // seeked to 0, then 0.5 s on
    CHECK(game_events(sc.w, "zero") == 1);        // the seek fired nothing
}

TEST_CASE("timeline: assigning Timeline.time seeks: the tracks jump, nothing in between fires") {
    auto doc = parse_ok(
        Json::parse(R"({"format": "factoria.timeline/1", "duration": 10, "tracks": [)" + std::string(kCues) + "]}"));
    Scene s(doc);
    s.tl->playing = true;
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 0.1f, host);
    s.tl->time = 8.0f;
    update_timeline(s.w, 0.1f, host);
    CHECK(s.tl->time == doctest::Approx(8.1f));
    CHECK(count_of(s.rec.log, "sound") == 1);  // the first (0.1 s): the ones between 0.1 and 8 were skipped
    CHECK(game_events(s.w, "late") == 0);
    CHECK(s.w.get<Transform>(s.hero)->position.x == doctest::Approx(20.0f));  // held after the last key
    // a paused timeline that is seeked shows that time too
    s.tl->playing = false;
    s.tl->time = 1.0f;
    update_timeline(s.w, 0.1f, host);
    CHECK(s.w.get<Transform>(s.hero)->position.x == doctest::Approx(10.0f));
    CHECK(s.tl->time == doctest::Approx(1.0f));
}

TEST_CASE("timeline: timeline_play, timeline_stop and timeline_seek") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 4, "tracks": [
        {"kind": "event", "name": "e", "items": [{"at": 0, "name": "zero"}, {"at": 1, "name": "one"}, {"at": 3, "name": "three"}]},
        {"kind": "card", "name": "c", "items": [{"at": 0, "duration": 4, "text": "Hi"}]},
        {"kind": "music", "name": "m", "items": [{"at": 0, "music": "m.ogg", "volume": 0.5}]}]})"));
    // timeline_play reads the file itself (load_timeline), so the document is a file
    TempDir tmp("fa_timeline_play");
    const std::string file = tmp.file("clip.timeline.json");
    REQUIRE(fs::write_text(file, R"({"format": "factoria.timeline/1", "duration": 4, "tracks": [
        {"kind": "event", "name": "e", "items": [{"at": 0, "name": "zero"}, {"at": 1, "name": "one"}, {"at": 3, "name": "three"}]},
        {"kind": "card", "name": "c", "items": [{"at": 0, "duration": 4, "text": "Hi"}]},
        {"kind": "music", "name": "m", "items": [{"at": 0, "music": "m.ogg", "volume": 0.5}]}]})")
                .ok());
    Scene s(doc, file.c_str());
    const TimelineHost host = s.rec.host();
    s.rec.docs.clear();  // the host has no copy: the commands read the file, and update_timeline uses what they read
    // play from 1 s: the item at 1 fires, the one at 0 does not
    REQUIRE(timeline_play(s.w, s.director, 1.0).ok());
    CHECK(s.tl->playing);
    CHECK(s.tl->time == doctest::Approx(1.0f));
    CHECK(s.tl->duration == doctest::Approx(4.0f));
    update_timeline(s.w, 1.0f / 60.0f, host);
    CHECK(game_events(s.w, "zero") == 0);
    CHECK(game_events(s.w, "one") == 1);
    CHECK(s.rec.lastCards == 1);
    CHECK(count_of(s.rec.log, "music m.ogg 50") == 1);
    // seek: shows, fires nothing, keeps playing from there
    REQUIRE(timeline_seek(s.w, s.director, 2.9).ok());
    update_timeline(s.w, 0.2f, host);
    CHECK(game_events(s.w, "three") == 1);  // 2.9 .. 3.1 crosses 3 by playing, not by the seek
    CHECK(game_events(s.w, "one") == 1);
    CHECK(count_of(s.rec.log, "music m.ogg 50") ==
          2);  // the seek landed inside the music item: it starts again where the picture is
    REQUIRE(s.rec.musicStarts.size() == 2);
    CHECK(s.rec.musicStarts[1] == doctest::Approx(3.1));
    // stop: the music and the cards go, nothing fires again, no ended event
    timeline_stop(s.w, s.director);
    update_timeline(s.w, 0.2f, host);
    CHECK_FALSE(s.tl->playing);
    CHECK(count_of(s.rec.log, "stop_music") == 2);  // one for the seek, one for the stop
    CHECK(s.rec.lastCards == 0);
    CHECK(game_events(s.w, "timeline.ended") == 0);
    // the errors teach
    auto bad = timeline_play(s.w, s.director, -1.0);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("`from`") != std::string::npos);
    s.tl->path = tmp.file("missing.timeline.json");
    auto gone = timeline_play(s.w, s.director);
    REQUIRE_FALSE(gone.ok());
    CHECK(gone.error().message.find("missing.timeline") != std::string::npos);
    s.tl->path.clear();
    CHECK_FALSE(timeline_seek(s.w, s.director, 1.0).ok());
    // playing again from the end starts over
    s.tl->path = file;
    REQUIRE(timeline_play(s.w, s.director).ok());
    for (int i = 0; i < 300 && s.tl->playing; ++i) update_timeline(s.w, 0.05f, host);
    CHECK(game_events(s.w, "timeline.ended") == 1);
    REQUIRE(timeline_play(s.w, s.director).ok());
    CHECK(s.tl->playing);
    update_timeline(s.w, 0.05f, host);
    CHECK(s.tl->time == doctest::Approx(0.05f));
    CHECK(game_events(s.w, "zero") == 2);
}

TEST_CASE("timeline: autoplay starts it once, a looping one shorter than kTimelineMinLoop plays once") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 1, "tracks": [
        {"kind": "event", "name": "e", "items": [{"at": 0, "name": "start"}]}]})"));
    Scene s(doc);
    s.tl->autoplay = true;
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 0.25f, host);
    CHECK(s.tl->playing);
    CHECK(game_events(s.w, "start") == 1);
    for (int i = 0; i < 10; ++i) update_timeline(s.w, 0.25f, host);
    CHECK_FALSE(s.tl->playing);  // ended at 1 s; autoplay does not start it again
    CHECK(game_events(s.w, "start") == 1);
    // a loop shorter than the minimum would restart every step
    auto tiny = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 0.05, "tracks": [
        {"kind": "event", "name": "e", "items": [{"at": 0, "name": "tick"}]}]})"));
    Scene t(tiny);
    t.tl->playing = true;
    t.tl->loop = true;
    const TimelineHost th = t.rec.host();
    for (int i = 0; i < 20; ++i) update_timeline(t.w, 0.05f, th);
    CHECK(game_events(t.w, "tick") == 1);
    CHECK(game_events(t.w, "timeline.ended") == 1);
    // a normal loop wraps and fires its item at 0 at each lap
    Scene l(doc);
    l.tl->playing = true;
    l.tl->loop = true;
    const TimelineHost lh = l.rec.host();
    for (int i = 0; i < 40; ++i) update_timeline(l.w, 0.25f, lh);  // 10 s of a 1 s loop
    CHECK(l.tl->playing);
    CHECK(game_events(l.w, "start") == 11);  // at the play, and at each of the 10 laps
    CHECK(game_events(l.w, "timeline.ended") == 0);
}

TEST_CASE("timeline: cards and fades go to the host, the music follows its item, a command goes through the host") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 6, "tracks": [
        {"kind": "card", "name": "c", "items": [{"at": 1, "duration": 2, "text": "Title"}]},
        {"kind": "fade", "name": "f", "items": [{"at": 0, "duration": 1, "from": 1, "to": 0}]},
        {"kind": "music", "name": "m", "items": [{"at": 2, "duration": 2, "music": "m.ogg", "volume": 0.8}]},
        {"kind": "command", "name": "k", "items": [{"at": 4, "command": "feel.shake", "args": {"amount": 0.5}}]}]})"));
    Scene s(doc);
    s.tl->playing = true;
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 0.5f, host);  // 0.5: the fade shows
    CHECK(s.rec.lastFades == 1);
    CHECK(s.rec.lastCards == 0);
    update_timeline(s.w, 1.0f, host);  // 1.5: the card shows, the fade is over
    CHECK(s.rec.lastCards == 1);
    CHECK(s.rec.lastFades == 0);
    update_timeline(s.w, 1.0f, host);  // 2.5: music starts, the card still shows
    CHECK(count_of(s.rec.log, "music m.ogg 80") == 1);
    update_timeline(s.w, 0.25f, host);
    CHECK(count_of(s.rec.log, "music") == 1);  // the same item only retunes the gain
    CHECK(s.rec.gainCalls >= 1);
    update_timeline(s.w, 1.5f, host);  // 4.25: the music item ended, the command fired
    CHECK(count_of(s.rec.log, "stop_music") == 1);
    CHECK(count_of(s.rec.log, "call feel.shake {\"amount\":0.5}") == 1);
    update_timeline(s.w, 2.0f, host);  // the end
    CHECK_FALSE(s.tl->playing);
    CHECK(s.rec.lastCards == 0);
}

TEST_CASE("timeline: a timeline on an inactive entity waits, and a track that names no entity is logged, not fatal") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 2, "tracks": [
        {"kind": "property", "name": "p", "entity": "nobody", "component": "Transform", "field": "position", "keys": [{"t": 0, "value": [1, 2, 3]}]},
        {"kind": "event", "name": "e", "items": [{"at": 0.5, "name": "half"}]}]})"));
    Scene s(doc);
    s.tl->playing = true;
    s.w.set_active(s.director, false);
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 1.0f, host);
    CHECK(s.tl->time == 0.0f);
    s.w.set_active(s.director, true);
    update_timeline(s.w, 1.0f, host);
    CHECK(game_events(s.w, "half") == 1);  // the rest played
    CHECK(s.tl->time == doctest::Approx(1.0f));
}

TEST_CASE("timeline: its music is silenced while the clock does not move and comes back, and a switched-off entity "
          "shows nothing") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 6, "tracks": [
        {"kind": "card", "name": "c", "items": [{"at": 0, "duration": 6, "text": "Title"}]},
        {"kind": "music", "name": "m", "items": [{"at": 0, "duration": 5, "music": "m.ogg", "volume": 0.8}]}]})"));
    Scene s(doc);
    s.tl->playing = true;
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 0.5f, host);
    CHECK(count_of(s.rec.log, "music m.ogg 80") == 1);
    CHECK(s.rec.lastGain == doctest::Approx(-1.0f));  // started, not retuned yet
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.lastGain == doctest::Approx(0.8f));
    // time.scale 0: dt is 0, the music goes silent and the clock stays
    update_timeline(s.w, 0.0f, host);
    CHECK(s.rec.lastGain == doctest::Approx(0.0f));
    CHECK(s.tl->time == doctest::Approx(1.0f));
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.lastGain == doctest::Approx(0.8f));  // it plays again: the volume is back
    // `playing` false is a pause too
    s.tl->playing = false;
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.lastGain == doctest::Approx(0.0f));
    const int calls = s.rec.gainCalls;
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.gainCalls == calls);  // silenced once, not every step
    s.tl->playing = true;
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.lastGain == doctest::Approx(0.8f));
    // switched off: the card and the music go; switched on, they start again
    s.w.set_active(s.director, false);
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.lastCards == 0);
    CHECK(count_of(s.rec.log, "stop_music") == 1);
    s.w.set_active(s.director, true);
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.lastCards == 1);
    CHECK(count_of(s.rec.log, "music m.ogg 80") == 2);
    // the end of the timeline stops the music the item had not ended yet (it lasts to the end of its item at 5 s: the timeline is 6 s)
    for (int i = 0; i < 40 && s.tl->playing; ++i) update_timeline(s.w, 0.5f, host);
    CHECK_FALSE(s.tl->playing);
    CHECK(count_of(s.rec.log, "stop_music") == 2);
}

TEST_CASE("timeline: music starts as far into its file as the picture is after a seek, a `from`, or being switched on "
          "again") {
    auto doc = parse_ok(Json::parse(R"({"format": "factoria.timeline/1", "duration": 20, "tracks": [
        {"kind": "music", "name": "m", "items": [{"at": 2, "duration": 10, "music": "a.ogg"}, {"at": 14, "music": "b.ogg"}]}]})"));
    Scene s(doc);
    s.tl->playing = true;
    const TimelineHost host = s.rec.host();
    update_timeline(s.w, 1.0f, host);  // 1 s: no music yet
    CHECK(s.rec.musicStarts.empty());
    update_timeline(s.w, 1.5f, host);  // 2.5 s: the item began on its own, 0.5 s ago: from its beginning
    REQUIRE(s.rec.musicStarts.size() == 1);
    CHECK(s.rec.musicStarts[0] == doctest::Approx(0.0));
    update_timeline(s.w, 0.5f, host);  // a step inside the item starts nothing
    CHECK(s.rec.musicStarts.size() == 1);
    // a seek inside the item that plays: stopped and started again 4 s into the file (the item began at 2)
    s.tl->time = 6.0f;
    update_timeline(s.w, 0.5f, host);  // the step runs on to 6.5
    REQUIRE(s.rec.musicStarts.size() == 2);
    CHECK(s.rec.musicStarts[1] == doctest::Approx(4.5));  // where the clock is after the step: 6.5 - 2
    CHECK(count_of(s.rec.log, "stop_music") == 1);
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.musicStarts.size() == 2);  // no second restart
    // a seek into the other item: it starts there, 1 s in (the item at 14: 15 - 14)
    s.tl->time = 14.5f;
    update_timeline(s.w, 0.5f, host);
    REQUIRE(s.rec.musicStarts.size() == 3);
    CHECK(s.rec.musicStarts[2] == doctest::Approx(1.0));
    CHECK(count_of(s.rec.log, "music b.ogg") == 1);
    // a seek out of every item ends the music
    s.tl->time = 0.5f;
    update_timeline(s.w, 0.25f, host);
    CHECK(count_of(s.rec.log, "stop_music") == 3);
    CHECK(s.rec.musicStarts.size() == 3);
    // a paused timeline that is seeked starts the music where it is when it plays again
    s.tl->playing = false;
    s.tl->time = 8.0f;
    update_timeline(s.w, 0.5f, host);
    CHECK(s.rec.musicStarts.size() == 3);
    s.tl->playing = true;
    update_timeline(s.w, 0.5f, host);
    REQUIRE(s.rec.musicStarts.size() == 4);
    CHECK(s.rec.musicStarts[3] == doctest::Approx(6.5));
    // switched off and on again: the music starts where the picture is
    s.w.set_active(s.director, false);
    update_timeline(s.w, 0.5f, host);
    s.w.set_active(s.director, true);
    update_timeline(s.w, 0.5f, host);
    REQUIRE(s.rec.musicStarts.size() == 5);
    CHECK(s.rec.musicStarts[4] > 6.0);
}

TEST_CASE("timeline: a card with words and no duration gives exactly one error, at its /duration") {
    std::vector<TimelineIssue> issues;
    auto r = parse_timeline(
        one_track(
            R"({"kind": "card", "items": [{"at": 1, "words": [{"t": 0, "text": "Find"}, {"t": 1, "text": "light"}]}]})"),
        "t.timeline.json", &issues);
    CHECK_FALSE(r.ok());
    int errors = 0;
    for (const TimelineIssue& i : issues)
        if (i.error) ++errors;
    CHECK(errors == 1);
    const TimelineIssue* d = find_issue(issues, "/tracks/0/items/0/duration");
    REQUIRE(d != nullptr);
    CHECK(d->error);
}
