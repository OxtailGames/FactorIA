// update_lip_sync (M108): morph faces (viseme targets, channel targets, ARKit names), Puppet2D, sprite frames, the clock (start,
// stop, seek, the AudioSource of `source`), smoothing, the base rule against an animator, hostile input and determinism.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <map>
#include <string>

#include "fa/core/features.h"
#include "fa/scene/components.h"
#include "fa/scene/lip_sync.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/viseme.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

// sil, then `aa` from 0.2 to 0.6, `O` from 0.6 to 0.9, then sil: 1.2 seconds.
std::shared_ptr<const VisemeTrack> speech() {
    auto t = std::make_shared<VisemeTrack>();
    t->seconds = 1.2;
    t->cues = {{0.0, Viseme::sil, 1.0f}, {0.2, Viseme::aa, 1.0f}, {0.6, Viseme::O, 1.0f}, {0.9, Viseme::sil, 1.0f}};
    return t;
}

struct Rig {
    World world;
    Entity e;
    LipSyncHooks hooks;
    std::map<std::string, std::shared_ptr<const VisemeTrack>> tracks;
    int loads = 0;
    Rig() {
        ensure_builtin_components();
        tracks["speech.visemes.json"] = speech();
        hooks.track = [this](const std::string& path, std::string& error) -> std::shared_ptr<const VisemeTrack> {
            ++loads;
            auto it = tracks.find(path);
            if (it == tracks.end()) {
                error = "no such file";
                return nullptr;
            }
            return it->second;
        };
        e = world.create("face", "face");
    }
    LipSync& lip() { return *world.get<LipSync>(e); }
    LipSync& add_lip(LipSyncTarget target = LipSyncTarget::Auto) {
        LipSync& l = world.add<LipSync>(e);
        l.visemes = "speech.visemes.json";
        l.target = target;
        l.smoothing = 0.0f;
        return l;
    }
    MorphWeights& add_morph(std::initializer_list<const char*> names) {
        MorphWeights& m = world.add<MorphWeights>(e);
        for (const char* n : names) morph_set_weight(m, n, 0.0f);
        return m;
    }
    void step(int n = 1) {
        for (int i = 0; i < n; ++i) update_lip_sync(world, kDt, hooks);
    }
    // Steps until the track clock reads at least `t` seconds.
    void until(double t) {
        while (lip().playing && lip().time < float(t)) step();
    }
};

}  // namespace

TEST_CASE("lip sync: a face with viseme targets follows the track") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m = r.add_morph({"viseme_sil", "viseme_aa", "viseme_o", "other"});
    r.add_lip().playing = true;
    r.step();
    CHECK(r.lip().playing);
    r.until(0.5);
    CHECK(morph_weight(m, "viseme_aa") == doctest::Approx(1.0f).epsilon(0.01));
    CHECK(morph_weight(m, "viseme_o") == doctest::Approx(0.0f));
    CHECK(morph_weight(m, "other") == 0.0f);
    CHECK(r.lip().viseme == "aa");
    CHECK(r.lip().activity == doctest::Approx(1.0f).epsilon(0.01));
    r.until(0.75);
    CHECK(morph_weight(m, "viseme_o") == doctest::Approx(1.0f).epsilon(0.01));
    CHECK(r.lip().viseme == "O");
}

TEST_CASE(
    "lip sync: a face with only mouth channel targets, and one with ARKit names, speak through the channel table") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    for (auto names : {std::vector<const char*>{"jawOpen", "mouthRound", "smile"},
                       std::vector<const char*>{"jawOpen", "mouthFunnel", "mouthSmileLeft", "mouthSmileRight"}}) {
        Rig r;
        MorphWeights& m = r.add_morph({});
        for (const char* n : names) morph_set_weight(m, n, 0.0f);
        r.add_lip().playing = true;
        r.step();
        r.until(0.5);  // aa: jawOpen 0.8
        CHECK(morph_weight(m, "jawOpen") == doctest::Approx(0.8f).epsilon(0.02));
        r.until(0.8);  // O: jawOpen 0.5, round 0.8
        CHECK(morph_weight(m, "jawOpen") == doctest::Approx(0.5f).epsilon(0.02));
        CHECK(morph_weight(m, names[1]) == doctest::Approx(0.8f).epsilon(0.02));
        CHECK(m.names.size() == names.size());  // nothing was added
    }
}

TEST_CASE("lip sync: a face that lists no mouth target gets the viseme_<x> names added") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m = r.add_morph({"blink_l"});
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    CHECK(morph_index(m, "viseme_aa") >= 0);
    CHECK(morph_weight(m, "viseme_aa") == doctest::Approx(1.0f).epsilon(0.01));
}

TEST_CASE("lip sync: weights by index with no names are not renamed, and nothing is added") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m =
        r.world.add<MorphWeights>(r.e);  // an ARKit model loaded with no names: weights[0] is not viseme_sil
    m.weights.resize(3, 0.0f);
    m.weights.set(0, 0.3f);
    m.weights.set(1, 0.4f);
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    CHECK(m.names.empty());
    CHECK(m.weights.size() == 3);
    CHECK(std::as_const(m.weights)[0] == doctest::Approx(0.3f));
    CHECK(std::as_const(m.weights)[1] == doctest::Approx(0.4f));
}

TEST_CASE("lip sync: a MorphWeights with no names and no weights is not renamed either (the model's own order)") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m =
        r.world.add<MorphWeights>(r.e);  // an ARKit .glb with MorphWeights{}: names and weights both empty
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    CHECK(m.names.empty());  // no viseme_<x> names pushed in front of the model's own targets
    CHECK(m.weights.size() == 0);
}

TEST_CASE("lip sync: a changed names list builds the map again and keeps the new name") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m = r.add_morph({"other"});
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    CHECK(morph_weight(m, "viseme_aa") == doctest::Approx(1.0f).epsilon(0.01));
    morph_set_weight(m, "viseme_o", 0.0f);  // the list changes: nothing breaks, the new name is kept
    r.step(2);
    CHECK(morph_index(m, "viseme_o") >= 0);
    CHECK(morph_weight(m, "viseme_aa") > 0.5f);
}

TEST_CASE("lip sync: the track ends, the mouth relaxes and the animated value comes back") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m = r.add_morph({"viseme_aa", "viseme_sil", "jawOpen"});
    morph_set_weight(m, "viseme_aa", 0.25f);  // posed by a clip before the voice
    LipSync& l = r.add_lip();
    l.smoothing = 0.05f;
    l.playing = true;
    r.step(30);
    CHECK(morph_weight(m, "viseme_aa") > 0.5f);
    r.step(90);  // past 1.2 s
    CHECK_FALSE(r.lip().playing);
    r.step(60);
    CHECK(morph_weight(m, "viseme_aa") == doctest::Approx(0.25f));  // the base is back
    CHECK(r.lip().viseme == "sil");
    CHECK(r.lip().activity == 0.0f);
}

TEST_CASE("lip sync: a value an animator writes each step is the base, blended with the voice by weight") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig r;
    MorphWeights& m = r.add_morph({"viseme_aa", "viseme_sil"});
    LipSync& l = r.add_lip();
    l.weight = 0.5f;
    l.playing = true;
    r.step();
    r.until(0.3);
    // The animator writes 0.4 before LipSync every step: written = lerp(0.4, 1, 0.5) = 0.7 on every step, no drift.
    for (int i = 0; i < 8; ++i) {
        morph_set_weight(m, "viseme_aa", 0.4f);
        r.step();
        CHECK(morph_weight(m, "viseme_aa") == doctest::Approx(0.7f).epsilon(0.01));
    }
    // A clip that moved on to 0.6 is the new base.
    morph_set_weight(m, "viseme_aa", 0.6f);
    r.step();
    CHECK(morph_weight(m, "viseme_aa") == doctest::Approx(0.8f).epsilon(0.01));
}

TEST_CASE("lip sync: Puppet2D mouth parameters, with the base rule") {
    Rig r;
    Puppet2D& p = r.world.add<Puppet2D>(r.e);
    p.mouthSmile = 0.2f;
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    CHECK(p.mouthOpen == doctest::Approx(viseme_puppet_params(Viseme::aa).mouthOpen).epsilon(0.02));
    CHECK(p.mouthRound == doctest::Approx(viseme_puppet_params(Viseme::aa).mouthRound).epsilon(0.02));
    r.step(120);
    r.step(30);
    CHECK_FALSE(r.lip().playing);
    CHECK(p.mouthOpen == 0.0f);
    CHECK(p.mouthSmile == doctest::Approx(0.2f));
}

TEST_CASE("lip sync: start, seek and the AudioSource of source") {
    Rig r;
    Puppet2D& p = r.world.add<Puppet2D>(r.e);
    Entity voice = r.world.create("voice", "voice");
    r.world.add<AudioSource>(voice);
    LipSync& l = r.add_lip();
    l.source = voice;
    r.step(10);
    CHECK_FALSE(r.lip().playing);
    CHECK(p.mouthOpen == 0.0f);
    r.world.get<AudioSource>(voice)->playing = true;  // the sound starts: so does the track
    r.step();
    CHECK(r.lip().playing);
    r.step(24);
    CHECK(r.lip().time == doctest::Approx(24 * kDt).epsilon(0.01));
    r.lip().time = 0.5f;  // seek
    r.step();
    CHECK(r.lip().time == doctest::Approx(0.5f).epsilon(0.01));
    CHECK(p.mouthOpen > 0.5f);
    r.world.get<AudioSource>(voice)->playing = false;  // the sound ends: so does the track
    r.step();
    CHECK_FALSE(r.lip().playing);
    // A destroyed source: the track starts with `playing` and nothing crashes.
    r.world.destroy_immediate(voice);
    r.lip().playing = true;
    r.step(3);
    CHECK(r.lip().playing);
    // Starting again from `playing`: from 0.
    r.lip().playing = false;
    r.step();
    r.lip().playing = true;
    r.step();
    CHECK(r.lip().time < 0.001f);
}

TEST_CASE("lip sync: smoothing is exponential and deterministic") {
    auto run = [](float smoothing) {
        Rig r;
        Puppet2D& p = r.world.add<Puppet2D>(r.e);
        LipSync& l = r.add_lip();
        l.smoothing = smoothing;
        l.playing = true;
        std::vector<float> out;
        for (int i = 0; i < 90; ++i) {
            r.step();
            out.push_back(p.mouthOpen);
        }
        return out;
    };
    const auto sharp = run(0.0f), soft = run(0.2f), again = run(0.2f);
    CHECK(soft == again);
    // At 0.5 s the sharp mouth is fully on aa; the soft one has not left the rest... and is never past the sharp one by much.
    CHECK(sharp[30] == doctest::Approx(0.8f).epsilon(0.02));
    float peakSharp = 0.0f, peakSoft = 0.0f;
    for (std::size_t i = 0; i < sharp.size(); ++i) {
        peakSharp = std::max(peakSharp, sharp[i]);
        peakSoft = std::max(peakSoft, soft[i]);
    }
    CHECK(peakSoft <= peakSharp + 1e-4f);
    CHECK(soft[22] < sharp[22]);  // 0.37 s: the sharp mouth is open, the soft one is catching up
}

TEST_CASE("lip sync: sprite frames map with the fallback chain, and the sprite is handed back") {
    Rig r;
    Sprite& s = r.world.add<Sprite>(r.e);
    s.texture = "face.png";
    SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
    a.columns = 4;
    a.rows = 1;
    a.firstFrame = 0;
    a.lastFrame = 1;
    a.fps = 8.0f;
    a.playing = true;
    LipSync& l = r.add_lip();
    l.frames = Json::parse(R"({"sil":0,"aa":1,"U":2})");  // O falls back to U
    l.playing = true;
    r.step();
    r.until(0.5);
    r.step();
    CHECK(a.frame == 1);
    CHECK_FALSE(a.playing);
    r.until(0.8);
    r.step();
    CHECK(a.frame == 2);
    r.step(120);
    r.step(10);
    CHECK_FALSE(r.lip().playing);
    CHECK(a.playing);
    CHECK(a.lastFrame == 1);
    CHECK(a.columns == 4);
    CHECK(a.clip.empty());
}

TEST_CASE(
    "lip sync: release_lip_sync (a LipSync removed in mid-word) gives back the mouth, the sprite and the activity") {
    {
        Rig r;
        Puppet2D& p = r.world.add<Puppet2D>(r.e);
        p.mouthSmile = 0.2f;
        r.add_lip().playing = true;
        r.step();
        r.until(0.5);
        REQUIRE(p.mouthOpen > 0.3f);
        release_lip_sync(r.world, r.e);
        CHECK(p.mouthOpen == 0.0f);
        CHECK(p.mouthSmile == doctest::Approx(0.2f));
        CHECK(r.lip().viseme == "sil");
        CHECK(r.lip().activity == 0.0f);
        release_lip_sync(r.world, r.e);  // twice: nothing more to give back
        CHECK(p.mouthOpen == 0.0f);
    }
    {
        Rig r;
        r.world.add<Sprite>(r.e).texture = "face.png";
        SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
        a.columns = 4;
        a.rows = 1;
        a.firstFrame = 0;
        a.lastFrame = 1;
        a.fps = 8.0f;
        a.playing = true;
        LipSync& l = r.add_lip();
        l.frames = Json::parse(R"({"sil":0,"aa":1,"U":2})");
        l.playing = true;
        r.step();
        r.until(0.5);
        r.step();
        REQUIRE_FALSE(a.playing);  // the LipSync took the animator
        release_lip_sync(r.world, r.e);
        CHECK(a.playing);
        CHECK(a.lastFrame == 1);
        CHECK(a.columns == 4);
    }
}

TEST_CASE("lip sync: sprite frames from the sheet's viseme_<x> clips") {
    Rig r;
    r.hooks.sheet = [](const std::string&) {
        return assets::parse_sheet(Json::parse(R"({"columns":3,"rows":1,"clips":[
            {"name":"idle","firstFrame":0,"lastFrame":0},{"name":"viseme_sil","firstFrame":0,"lastFrame":0},
            {"name":"viseme_aa","firstFrame":1,"lastFrame":1},{"name":"viseme_O","firstFrame":2,"lastFrame":2}]})"));
    };
    r.world.add<Sprite>(r.e).texture = "face.png";
    SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
    a.clip = "idle";
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    r.step();
    CHECK(a.frame == 1);
    r.until(0.8);
    r.step();
    CHECK(a.frame == 2);
    r.step(120);
    r.step(10);
    CHECK(a.clip == "idle");
    CHECK(a.playing);
}

TEST_CASE("lip sync: a sprite with no frames keeps its animator, and a removed Sprite gives it back") {
    {
        Rig r;  // no frames map and no sheet clips: the animator is not taken
        r.world.add<Sprite>(r.e).texture = "face.png";
        SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
        a.columns = 4;
        a.lastFrame = 3;
        a.playing = true;
        r.add_lip().playing = true;
        r.step();
        r.until(0.5);
        CHECK(a.playing);
        CHECK(a.columns == 4);
        CHECK(a.lastFrame == 3);
    }
    {
        Rig r;
        Sprite& s = r.world.add<Sprite>(r.e);
        s.texture = "face.png";
        SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
        a.columns = 4;
        a.rows = 1;
        a.lastFrame = 1;
        a.playing = true;
        r.add_lip().frames = Json::parse(R"({"sil":0,"aa":1})");
        r.lip().playing = true;
        r.step();
        r.until(0.5);
        r.step();
        CHECK_FALSE(a.playing);  // taken
        r.world.remove<Sprite>(r.e);
        r.step();
        CHECK(a.playing);  // handed back
        CHECK(a.lastFrame == 1);
        CHECK(a.columns == 4);
    }
}

TEST_CASE("lip sync: a sheet that is reloaded while the voice speaks is read again") {
    Rig r;
    auto sheet = std::make_shared<std::shared_ptr<const assets::Sheet>>(
        assets::parse_sheet(Json::parse(R"({"columns":3,"rows":1,"clips":[
        {"name":"viseme_sil","firstFrame":0,"lastFrame":0},{"name":"viseme_aa","firstFrame":1,"lastFrame":1}]})")));
    r.hooks.sheet = [sheet](const std::string&) { return *sheet; };
    r.world.add<Sprite>(r.e).texture = "face.png";
    SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
    a.clip = "viseme_sil";
    r.add_lip().playing = true;
    r.step();
    r.until(0.5);
    r.step();
    CHECK(a.frame == 1);
    *sheet = assets::parse_sheet(Json::parse(R"({"columns":6,"rows":1,"clips":[
        {"name":"viseme_sil","firstFrame":0,"lastFrame":0},{"name":"viseme_aa","firstFrame":4,"lastFrame":4}]})"));
    r.step();
    CHECK(a.frame == 4);
    CHECK(a.columns == 6);
}

TEST_CASE("lip sync: hostile input is clamped or logged, never a crash") {
    const float nan = std::numeric_limits<float>::quiet_NaN();
    {
        Rig r;  // NaN weight and smoothing, a frame map with an unknown viseme and a frame outside the sheet
        Puppet2D& p = r.world.add<Puppet2D>(r.e);
        LipSync& l = r.add_lip();
        l.weight = nan;
        l.smoothing = nan;
        l.time = nan;
        l.playing = true;
        r.step(30);
        CHECK(std::isfinite(p.mouthOpen));
        CHECK(p.mouthOpen == 0.0f);  // weight NaN counts as 0
        l.weight = 5.0f;
        l.smoothing = -3.0f;
        r.step(30);
        CHECK(std::isfinite(p.mouthOpen));
        CHECK(p.mouthOpen <= 1.0f);
    }
    {
        Rig r;  // no target at all, a missing track, an empty track
        r.add_lip().playing = true;
        r.step(5);
        CHECK(r.lip().activity == 0.0f);
        Rig q;
        q.world.add<Puppet2D>(q.e);
        LipSync& l = q.add_lip();
        l.visemes = "missing.visemes.json";
        l.playing = true;
        q.step(5);
        CHECK_FALSE(q.lip().playing);
        auto empty = std::make_shared<VisemeTrack>();
        empty->seconds = 1.0;
        q.tracks["empty.visemes.json"] = empty;
        q.lip().visemes = "empty.visemes.json";
        q.lip().playing = true;
        q.step(5);
        CHECK(q.lip().viseme == "sil");
        CHECK(q.world.get<Puppet2D>(q.e)->mouthOpen == 0.0f);
    }
    {
        Rig r;  // bad frames: unknown viseme name, frame beyond the sheet
        r.world.add<Sprite>(r.e).texture = "f.png";
        SpriteAnimator& a = r.world.add<SpriteAnimator>(r.e);
        a.columns = 2;
        LipSync& l = r.add_lip();
        l.frames = Json::parse(R"({"aaa":1,"aa":9,"sil":0})");
        l.playing = true;
        r.step();
        r.until(0.5);
        CHECK(a.frame == 0);
    }
}

TEST_CASE("lip sync: live mode reads the hook and is silent without one") {
    Rig r;
    Puppet2D& p = r.world.add<Puppet2D>(r.e);
    LipSync& l = r.add_lip();
    l.mode = LipSyncMode::Live;
    r.step(10);
    CHECK(p.mouthOpen == 0.0f);
    r.hooks.live = [](World&, Entity, const LipSync&, VisemeWeights& out) {
        out.fill(0.0f);
        out[std::size_t(Viseme::aa)] = 1.0f;
        return true;
    };
    r.step(5);
    CHECK(p.mouthOpen == doctest::Approx(0.8f).epsilon(0.02));
    CHECK(r.lip().viseme == "aa");
}

TEST_CASE("lip sync: the same run gives the same numbers") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    auto run = [] {
        Rig r;
        MorphWeights& m = r.add_morph({"viseme_aa", "viseme_o", "viseme_sil"});
        LipSync& l = r.add_lip();
        l.smoothing = 0.07f;
        l.playing = true;
        std::vector<float> out;
        for (int i = 0; i < 100; ++i) {
            r.step();
            out.push_back(morph_weight(m, "viseme_aa"));
            out.push_back(morph_weight(m, "viseme_o"));
        }
        return out;
    };
    CHECK(run() == run());
}
