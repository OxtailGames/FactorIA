// The Animation panel's logic (anim_model.h): rows, key selections, the arguments of the anim.* commands a drag / paste / delete
// builds, and the keys record mode writes. GPU-free; the panel itself is covered by the editor autotest (sections B2 and C2).
#include <algorithm>
#include <array>
#include <cmath>
#include <initializer_list>
#include <vector>

#include "anim_model.h"
#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::editor;

namespace {

std::shared_ptr<const ClipAsset> make_clip() {
    ensure_builtin_components();
    const char* text = R"({"format":"factoria.anim/1","duration":1,"loop":true,"tracks":[
        {"path":"arm","field":"rotation.z","keys":[{"t":0,"value":0},{"t":0.5,"value":40,"interp":"quadOut"},{"t":1,"value":0,"interp":"bezier","in":10,"out":-10}]},
        {"path":"arm","field":"position.x","keys":[{"t":0.25,"value":3}]},
        {"field":"flipX","component":"Sprite","keys":[{"t":0,"value":true},{"t":0.5,"value":false}]}]})";
    auto r = parse_anim_clip(Json::parse(text), "t.anim.json");
    const std::string err = r.ok() ? std::string() : r.error().to_string();
    INFO(err);
    REQUIRE(r.ok());
    return *r;
}

}  // namespace

TEST_CASE("anim model: frames snap, keys are told apart by 0.1 ms, tracks group by part") {
    CHECK(snap_to_frames(0.26, 12) == doctest::Approx(0.25));
    CHECK(snap_to_frames(0.26, 0) == doctest::Approx(0.26));
    CHECK(make_key_id(1, 0.50001) == make_key_id(1, 0.5));
    CHECK(!(make_key_id(1, 0.5) == make_key_id(2, 0.5)));
    auto clip = make_clip();
    const auto groups = group_tracks(*clip);
    REQUIRE(groups.size() == 2);
    CHECK(groups[0].part == "arm");
    CHECK(groups[0].tracks == std::vector<int>{0, 1});
    CHECK(groups[1].title == "(the entity)");
    CHECK(track_title(clip->tracks[0]) == "rotation.z");
    CHECK(track_title(clip->tracks[2]) == "Sprite.flipX");
    CHECK(unique_name({"clip", "clip2"}, "clip") == "clip3");
    CHECK(unique_name({}, "clip") == "clip");
}

TEST_CASE("anim model: a key is written back the way the file keeps it") {
    auto clip = make_clip();
    const ClipTrack& rot = clip->tracks[0];
    CHECK(key_interp_name(rot.keys[1]) == "quadOut");
    CHECK(key_interp_name(rot.keys[0]) == "linear");
    const Json eased = key_json(rot, rot.keys[1], 0.5);
    CHECK(eased["interp"] == "quadOut");
    CHECK(eased["value"].get<double>() == doctest::Approx(40));
    const Json bez = key_json(rot, rot.keys[2], 1.0);
    CHECK(bez["interp"] == "bezier");
    CHECK(bez["in"].get<double>() == doctest::Approx(10));
    CHECK(!key_json(rot, rot.keys[0], 0).contains("interp"));
    CHECK(key_json(clip->tracks[2], clip->tracks[2].keys[1], 0.5)["value"] == false);
    CHECK(track_ref_json(clip->tracks[0]) == Json::parse(R"({"path":"arm","field":"rotation.z"})"));
    CHECK(track_ref_json(clip->tracks[2]) == Json::parse(R"({"component":"Sprite","field":"flipX"})"));
    CHECK(value_at(rot, 0.25).get<double>() > 0.0);
}

TEST_CASE("anim model: dragging keys: the offset stays inside the clip, snaps to frames, and is one move_keys call") {
    KeySet sel{make_key_id(0, 0.2), make_key_id(1, 0.4)};
    CHECK(earliest_time(sel) == doctest::Approx(0.2));
    CHECK(latest_time(sel) == doctest::Approx(0.4));
    CHECK(clamp_move_offset(sel, -1.0) == doctest::Approx(-0.2));
    CHECK(snapped_move_offset(sel, 0.13, 10) == doctest::Approx(0.1));  // 0.2 + 0.13 = 0.33 -> 0.3
    CHECK(snapped_move_offset(sel, -5.0, 10) == doctest::Approx(-0.2));
    CHECK(snapped_scale(sel, 2.0, 10) == doctest::Approx(2.0));  // the latest key goes from 0.4 to 0.6: a frame
    CHECK(snapped_scale(sel, 0.0, 0) == doctest::Approx(0.05));
    const KeySet after = moved_keys(sel, 0.1, 2.0);
    CHECK(after.count(make_key_id(0, 0.3)) == 1);
    CHECK(after.count(make_key_id(1, 0.7)) == 1);
    const ModelCall call = move_keys_call("anim/a.anim.json", sel, 0.1, 2.0);
    CHECK(call.first == "anim.move_keys");
    CHECK(call.second["offset"].get<double>() == doctest::Approx(0.1));
    CHECK(call.second["scale"].get<double>() == doctest::Approx(2.0));
    CHECK(call.second["keys"].size() == 2);
    CHECK(call.second["extendDuration"] == true);
    CHECK(!move_keys_call("p", sel, 0.1, 1.0).second.contains("scale"));
}

TEST_CASE("anim model: delete, interpolation and tangents build the commands an AI would call") {
    auto clip = make_clip();
    KeySet sel{make_key_id(0, 0.5), make_key_id(0, 1.0), make_key_id(2, 0.0)};
    const auto del = delete_keys_calls("c.anim.json", *clip, sel);
    REQUIRE(del.size() == 2);
    CHECK(del[0].first == "anim.remove_keys");
    CHECK(del[0].second["times"].size() == 2);
    CHECK(del[1].second["track"]["component"] == "Sprite");
    const ModelCall ease = set_interp_call("c.anim.json", sel, "backInOut");
    CHECK(ease.first == "anim.set_interp");
    CHECK(ease.second["interp"] == "backInOut");
    const ClipTrack& rot = clip->tracks[0];
    const ModelCall tan = set_tangent_call("c.anim.json", rot, rot.keys[2], 0, 0, true, 25.0f);
    CHECK(tan.second["interp"] == "bezier");
    CHECK(tan.second["out"].get<double>() == doctest::Approx(25.0));
    CHECK(!tan.second.contains("in"));
}

namespace {

// One bezier track of three channels: keys at 1, 2 and 3 s.
std::shared_ptr<const ClipAsset> make_curve_clip() {
    ensure_builtin_components();
    const char* text = R"({"format":"factoria.anim/1","duration":4,"loop":true,"tracks":[
        {"path":"arm","field":"position","keys":[
            {"t":1,"value":[1,2,3],"interp":"bezier","in":[1,1,1],"out":[2,2,2]},
            {"t":2,"value":[4,5,6],"interp":"bezier","in":[3,3,3],"out":[4,4,4]},
            {"t":3,"value":[7,8,9],"interp":"bezier","in":[5,5,5],"out":[6,6,6]}]}]})";
    auto r = parse_anim_clip(Json::parse(text), "c.anim.json");
    REQUIRE(r.ok());
    return *r;
}

CurveKeyEdit edit_of(std::size_t key, int channel, double t, float value, float in, float out) {
    CurveKeyEdit e;
    e.key = key;
    e.channel = channel;
    e.t = t;
    e.value = value;
    e.in = in;
    e.out = out;
    return e;
}

}  // namespace

TEST_CASE("anim model: a gesture in the curves writes every channel of a key at once") {
    const auto clip = make_curve_clip();
    std::vector<CurveKeyEdit> edits;
    for (int c = 0; c < 3; ++c) {
        CurveKeyEdit e = edit_of(1, c, 2.0, 4.0f + float(c), 3.0f, 20.0f + float(c));
        e.sloped = true;
        edits.push_back(e);
    }
    const CurveEditCalls slopes = curve_edit_calls("c.anim.json", *clip, edits, 0);
    CHECK(slopes.error.empty());
    CHECK(slopes.renamed.empty());
    REQUIRE(slopes.calls.size() == 1);
    CHECK(slopes.calls[0].first == "anim.set_keys");
    REQUIRE(slopes.calls[0].second["keys"].size() == 1);
    const Json key = slopes.calls[0].second["keys"][0];
    CHECK(key["out"] == Json::parse("[20.0,21.0,22.0]"));
    CHECK(key["in"] == Json::parse("[3.0,3.0,3.0]"));
    CHECK(key["value"] == Json::parse("[4.0,5.0,6.0]"));

    // The value of one channel and the slope of another of the same key: neither undoes the other.
    CurveKeyEdit value = edit_of(1, 0, 2.0, 40.0f, 3.0f, 4.0f), slope = edit_of(1, 1, 2.0, 5.0f, 3.0f, 9.0f);
    value.valued = slope.sloped = true;
    const CurveKeyEdit both[] = {value, slope};
    const CurveEditCalls mixed = curve_edit_calls("c.anim.json", *clip, both, 0);
    REQUIRE(mixed.calls.size() == 1);
    CHECK(mixed.calls[0].second["keys"][0]["value"] == Json::parse("[40.0,5.0,6.0]"));
    CHECK(mixed.calls[0].second["keys"][0]["out"] == Json::parse("[4.0,9.0,4.0]"));
}

TEST_CASE("anim model: keys moved and stretched in the curves leave no key at the old times") {
    const auto clip = make_curve_clip();
    const auto moved = [&](std::initializer_list<double> times) {
        std::vector<CurveKeyEdit> edits;
        std::size_t key = 0;
        for (const double t : times) {
            for (int c = 0; c < 3; ++c) {
                CurveKeyEdit e = edit_of(key, c, t, 0.0f, 0.0f, 0.0f);
                e.moved = true;
                edits.push_back(e);
            }
            ++key;
        }
        return edits;
    };
    // All by one second: the times 2 and 3 are taken again, so only 1 goes.
    const CurveEditCalls together = curve_edit_calls("c.anim.json", *clip, moved({2.0, 3.0, 4.0}), 0);
    REQUIRE(together.calls.size() == 2);
    CHECK(together.calls[0].second["keys"].size() == 3);
    CHECK(together.calls[0].second["keys"][0]["value"] == Json::parse("[1.0,2.0,3.0]"));
    CHECK(together.calls[0].second["extendDuration"] == true);
    CHECK(together.calls[1].first == "anim.remove_keys");
    REQUIRE(together.calls[1].second["times"].size() == 1);
    CHECK(together.calls[1].second["times"][0].get<double>() == doctest::Approx(1.0));
    CHECK(together.renamed.at(make_key_id(0, 1.0)) == make_key_id(0, 2.0));

    // About the middle: each key goes its own way, and the one in the middle stays.
    const CurveEditCalls scaled = curve_edit_calls("c.anim.json", *clip, moved({0.5, 2.0, 3.5}), 30);
    REQUIRE(scaled.calls.size() == 2);
    REQUIRE(scaled.calls[0].second["keys"].size() == 2);
    CHECK(scaled.calls[0].second["keys"][0]["t"].get<double>() == doctest::Approx(0.5));
    CHECK(scaled.calls[0].second["keys"][1]["t"].get<double>() == doctest::Approx(3.5));
    CHECK(scaled.calls[1].second["times"].size() == 2);
    CHECK(scaled.renamed.size() == 2);

    // Two keys at one time would lose one of them.
    std::vector<CurveKeyEdit> onto = moved({2.0});
    const CurveEditCalls clash = curve_edit_calls("c.anim.json", *clip, onto, 0);
    CHECK(clash.calls.empty());
    CHECK(clash.renamed.empty());
    CHECK(clash.error.find("same time") != std::string::npos);
}

TEST_CASE("anim model: a key added on one curve leaves the other channels where they were") {
    const auto clip = make_curve_clip();
    const ClipTrack& track = clip->tracks[0];
    const ModelCall call = insert_key_call("c.anim.json", track, 1.5, 1, 50.0f, 7.0f, 8.0f);
    CHECK(call.first == "anim.set_keys");
    REQUIRE(call.second["keys"].size() == 1);
    const Json key = call.second["keys"][0];
    std::array<float, 4> there{};
    const Json* raw = nullptr;
    sample_clip_track(track, 1.5f, there, &raw);
    CHECK(key["t"].get<double>() == doctest::Approx(1.5));
    CHECK(key["value"][0].get<double>() == doctest::Approx(double(there[0])));
    CHECK(key["value"][1].get<double>() == doctest::Approx(50.0));
    CHECK(key["value"][2].get<double>() == doctest::Approx(double(there[2])));
    CHECK(key["in"][1].get<double>() == doctest::Approx(7.0));
    CHECK(key["out"][1].get<double>() == doctest::Approx(8.0));
}

TEST_CASE("anim model: copy and paste keep the spacing, and the pasted keys are the new selection") {
    auto clip = make_clip();
    KeySet sel{make_key_id(0, 0.5), make_key_id(0, 1.0), make_key_id(1, 0.25)};
    const KeyClipboard cb = copy_keys(*clip, sel);
    REQUIRE(cb.keys.size() == 3);
    double minRel = 1e9;  // the position key at 0.25 is the earliest: it sits at 0
    for (const ClipboardKey& k : cb.keys) minRel = std::min(minRel, k.rel);
    CHECK(minRel == doctest::Approx(0.0));
    const auto calls = paste_keys_calls("c.anim.json", cb, 2.0);
    REQUIRE(calls.size() == 2);
    CHECK(calls[0].first == "anim.set_keys");
    CHECK(calls[0].second["extendDuration"] == true);
    const KeySet pasted = pasted_selection(*clip, cb, 2.0);
    CHECK(pasted.count(make_key_id(1, 2.0)) == 1);
    CHECK(pasted.count(make_key_id(0, 2.25)) == 1);
    CHECK(pasted.count(make_key_id(0, 2.75)) == 1);
    CHECK(copy_keys(*clip, KeySet{}).empty());
}

TEST_CASE("anim model: record mode writes one key per changed channel, and keeps what the part had before") {
    auto clip = make_clip();
    World world;
    const Entity body = world.create("body");
    const Entity arm = world.create("arm");
    world.set_parent(arm, body);
    CHECK(part_path_of(world, body, arm) == std::optional<std::string>("arm"));
    CHECK(part_path_of(world, body, body) == std::optional<std::string>(""));
    CHECK(!part_path_of(world, arm, body));
    const Entity twin = world.create("arm");
    world.set_parent(twin, body);
    CHECK(!part_path_of(world, body, twin));  // the clip would find the first "arm"

    const TypeInfo* tt = TypeRegistry::global().find("Transform");
    REQUIRE(tt);
    const FieldInfo* pos = tt->field("position");
    REQUIRE(pos);
    const Transform live;
    const auto none = record_changes(*tt, *pos, &live, Json::array({0, 0, 0}));
    CHECK(none.empty());
    const auto changes = record_changes(*tt, *pos, &live, Json::array({5, 0, 7}));
    REQUIRE(changes.size() == 2);
    CHECK(changes[0].field == "position.x");
    CHECK(changes[1].field == "position.z");
    CHECK(changes[1].value.get<double>() == doctest::Approx(7));

    // The clip has position.x on "arm" with a key at 0.25: a key there is replaced, any other time adds one.
    const auto calls = record_calls("c.anim.json", *clip, "arm", changes, 0.25);
    REQUIRE(calls.size() == 2);
    CHECK(calls[0].second["track"]["field"] == "position.x");
    CHECK(calls[0].second["keys"].size() == 1);
    CHECK(calls[0].second["keys"][0]["value"].get<double>() == doctest::Approx(5));
    // position.z is a new track and the playhead is later than 0: it starts from the old value at 0.
    CHECK(calls[1].second["keys"].size() == 2);
    CHECK(calls[1].second["keys"][0]["t"].get<double>() == doctest::Approx(0));
    CHECK(calls[1].second["keys"][0]["value"].get<double>() == doctest::Approx(0));
    const auto atZero = record_calls("c.anim.json", *clip, "arm", changes, 0.0);
    CHECK(atZero[1].second["keys"].size() == 1);

    // A stepping field records the whole value; a key that exists keeps its interpolation.
    const TypeInfo* st = TypeRegistry::global().find("Sprite");
    REQUIRE(st);
    const FieldInfo* vis = st->field("flipX");
    REQUIRE(vis);
    {
        const Sprite sprite;
        const auto flip = record_changes(*st, *vis, &sprite, Json(!sprite.flipX));
        REQUIRE(flip.size() == 1);
        const auto c2 = record_calls("c.anim.json", *clip, "", flip, 0.5);
        CHECK(c2[0].second["track"]["component"] == "Sprite");
        CHECK(c2[0].second["keys"][0]["value"] == flip[0].value);
    }
    // An asset steps, so it records; a Json field cannot be animated and records nothing.
    const FieldInfo* texture = st->field("texture");
    REQUIRE(texture);
    const Sprite plain;
    CHECK(record_changes(*st, *texture, &plain, "x.png").size() == 1);
    const TypeInfo* at = TypeRegistry::global().find("Animator");
    REQUIRE(at);
    const FieldInfo* clips = at->field("clips");
    REQUIRE(clips);
    const Animator animator;
    CHECK(record_changes(*at, *clips, &animator, Json::object({{"a", "b"}})).empty());
}

TEST_CASE("anim model: SpriteFx and UiMotion fields are animatable, record to keys and a SpriteFx clip track samples") {
    ensure_builtin_components();
    // Record mode: an Inspector change of a SpriteFx float or a UiMotion float / preset becomes a key (M105 B3, the Animation
    // panel shows these as tracks like any other animatable field).
    const TypeInfo* fx = TypeRegistry::global().find("SpriteFx");
    REQUIRE(fx);
    const SpriteFx liveFx;
    for (const char* name : {"flashAmount", "outlineWidth"}) {
        const FieldInfo* f = fx->field(name);
        REQUIRE(f);
        const auto keys = record_changes(*fx, *f, &liveFx, 0.75);
        REQUIRE(keys.size() == 1);
        CHECK(keys[0].field == name);
        CHECK(keys[0].value.get<double>() == doctest::Approx(0.75));
    }
    const TypeInfo* mo = TypeRegistry::global().find("UiMotion");
    REQUIRE(mo);
    const UiMotion liveMo;
    const FieldInfo* duration = mo->field("appearDuration");
    REQUIRE(duration);
    CHECK(record_changes(*mo, *duration, &liveMo, 0.9).size() == 1);
    const FieldInfo* preset = mo->field("appear");
    REQUIRE(preset);
    const auto presetKeys = record_changes(*mo, *preset, &liveMo, "slideUp");
    REQUIRE(presetKeys.size() == 1);
    CHECK(presetKeys[0].value == "slideUp");

    // A clip with a keyframed SpriteFx.flashAmount parses and samples between its keys (the Animator plays it like any track).
    auto r = parse_anim_clip(Json::parse(R"({"format":"factoria.anim/1","duration":1,"loop":false,"tracks":[
            {"path":"","component":"SpriteFx","field":"flashAmount","keys":[{"t":0,"value":0},{"t":1,"value":1}]},
            {"path":"","component":"SpriteFx","field":"outlineWidth","keys":[{"t":0,"value":0},{"t":1,"value":4}]}],
            "events":[]})"),
                             "fx.anim.json");
    const std::string err = r.ok() ? std::string() : r.error().to_string();
    INFO(err);
    REQUIRE(r.ok());
    REQUIRE((*r)->tracks.size() == 2);
    std::array<float, 4> v{};
    sample_clip_track((*r)->tracks[0], 0.5f, v, nullptr);
    CHECK(v[0] == doctest::Approx(0.5f));
    sample_clip_track((*r)->tracks[1], 0.5f, v, nullptr);
    CHECK(v[0] == doctest::Approx(2.0f));
}
