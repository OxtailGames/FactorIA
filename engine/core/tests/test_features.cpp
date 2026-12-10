// Feature profiles (core/features.h): the set, its names, parsing, the run-time profile and the profile of this build.
#include <doctest.h>

#include <set>
#include <string>

#include "fa/core/features.h"
#include "fa/core/reflect.h"

using namespace fa;

TEST_CASE("features: every Feature has a unique name and a one-line doc, in enum order") {
    const auto& all = FeatureSet::all_features();
    CHECK(all.size() == kFeatureCount);
    std::set<std::string> names;
    for (std::size_t i = 0; i < all.size(); ++i) {
        CHECK(static_cast<std::size_t>(all[i]) == i);
        std::string name(FeatureSet::name(all[i]));
        std::string doc(FeatureSet::doc(all[i]));
        CHECK_FALSE(name.empty());
        CHECK_FALSE(doc.empty());
        CHECK(doc.find('\n') == std::string::npos);
        CHECK(names.insert(name).second);
        Feature back{};
        CHECK(FeatureSet::from_name(name, back));
        CHECK(back == all[i]);
    }
    CHECK(FeatureSet::name(Feature::PlatformServices) == "PlatformServices");  // the last one
    CHECK(static_cast<std::size_t>(Feature::PlatformServices) + 1 == kFeatureCount);
}

TEST_CASE("features: full, playable and none") {
    CHECK(FeatureSet::full().count() == kFeatureCount);
    for (Feature f : FeatureSet::all_features()) {
        CHECK(FeatureSet::full().has(f));
        CHECK_FALSE(FeatureSet::playable().has(f));
        CHECK_FALSE(FeatureSet::none().has(f));
    }
    CHECK(FeatureSet::playable().empty());
    CHECK(FeatureSet::playable() == FeatureSet::none());
    // Bits beyond the last feature never get in.
    CHECK(FeatureSet::from_mask(~std::uint64_t{0}) == FeatureSet::full());
    FeatureSet s = FeatureSet::none().with(Feature::Terrain).with(Feature::Video);
    CHECK(s.count() == 2);
    CHECK(s.has(Feature::Terrain));
    CHECK_FALSE(s.has(Feature::Mesh3D));
    CHECK(s.without(Feature::Terrain).list() == std::vector<Feature>{Feature::Video});
}

TEST_CASE("features: to_string and parse round-trip") {
    CHECK(FeatureSet::full().to_string() == "full");
    CHECK(FeatureSet::none().to_string() == "none");
    FeatureSet s = FeatureSet::none().with(Feature::Video).with(Feature::Terrain);
    CHECK(s.to_string() == "Terrain,Video");  // enum order, not the order of with()
    auto back = FeatureSet::parse(s.to_string());
    REQUIRE(back.ok());
    CHECK(back.value() == s);
    for (Feature f : FeatureSet::all_features()) {
        auto one = FeatureSet::parse(FeatureSet::name(f));
        REQUIRE(one.ok());
        CHECK(one.value() == FeatureSet::none().with(f));
    }
}

TEST_CASE("features: parse reads names in any case, + and - and the three keywords, left to right") {
    auto a = FeatureSet::parse("mesh3d, TERRAIN;video");
    REQUIRE(a.ok());
    CHECK(a.value() == FeatureSet::none().with(Feature::Mesh3D).with(Feature::Terrain).with(Feature::Video));
    auto b = FeatureSet::parse("full,-RayTracing");
    REQUIRE(b.ok());
    CHECK(b.value() == FeatureSet::full().without(Feature::RayTracing));
    auto c = FeatureSet::parse("playable,Video");
    REQUIRE(c.ok());
    CHECK(c.value() == FeatureSet::playable().with(Feature::Video));
    auto d = FeatureSet::parse("Video full");  // "full" replaces what came before
    REQUIRE(d.ok());
    CHECK(d.value() == FeatureSet::full());
    auto e = FeatureSet::parse("none");
    REQUIRE(e.ok());
    CHECK(e.value().empty());
}

TEST_CASE("features: parse errors say what is wrong and what is valid") {
    auto bad = FeatureSet::parse("Mesh3D,Terain");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("Unknown feature 'Terain'") != std::string::npos);
    CHECK(bad.error().message.find("Mesh3D,Terain") != std::string::npos);
    CHECK(bad.error().hint.find("Did you mean 'Terrain'?") != std::string::npos);
    CHECK(bad.error().hint.find("full,-RayTracing") != std::string::npos);
    auto minus = FeatureSet::parse("-playable");  // a keyword cannot be removed
    REQUIRE_FALSE(minus.ok());
    CHECK(minus.error().message.find("'playable'") != std::string::npos);
    for (const char* empty : {"", "  ", ",;"}) {
        auto r = FeatureSet::parse(empty);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("empty") != std::string::npos);
        CHECK_FALSE(r.error().hint.empty());
    }
}

TEST_CASE("features: the profile of this build") {
#ifdef FA_FEATURES_FIXED
    // A playable tree (-DFA_PLAYER_PROFILE=playable): the mask CMake fixed is the playable set, and it cannot change.
    CHECK(kFeaturesFixed);
    CHECK(player_features() == FeatureSet::playable());
    CHECK_FALSE(set_player_features(FeatureSet::full()));
    CHECK(player_features() == FeatureSet::playable());
#else
    CHECK_FALSE(kFeaturesFixed);
    // The run-time profile starts full; a test that changes it puts it back.
    CHECK(player_features() == FeatureSet::full());
    CHECK(set_player_features(FeatureSet::playable()));
    CHECK(player_features() == FeatureSet::playable());
    CHECK_FALSE(player_features().has(Feature::Mesh3D));
    CHECK(set_player_features(FeatureSet::full()));
    CHECK(player_features() == FeatureSet::full());
#endif
}

TEST_CASE("features: a registry records the types a profile leaves out, by name only") {
    struct Ghost {
        int x = 0;
    };
    struct Ghost2 {
        int x = 0;
    };
    TypeRegistry r;
    r.add<Ghost>("Ghost", "A test type.", "Test").field("x", &Ghost::x, "x.");
    CHECK(r.unavailable().empty());
    r.mark_all_unavailable(Feature::Terrain, {"Terrain", "Foliage"});
    r.mark_unavailable("Terrain", Feature::Video);  // already recorded: the first record stays
    r.mark_unavailable("Ghost", Feature::Video);    // registered: not recorded
    r.mark_unavailable("", Feature::Video);
    REQUIRE(r.unavailable().size() == 2);
    CHECK(r.unavailable()[0].name == "Terrain");
    CHECK(r.unavailable()[1].name == "Foliage");
    auto t = r.find_unavailable("Terrain");
    REQUIRE(t);
    CHECK(t->feature == Feature::Terrain);
    auto lower = r.find_unavailable("foliage");  // not case-sensitive, answers the registered spelling
    REQUIRE(lower);
    CHECK(lower->name == "Foliage");
    CHECK_FALSE(r.find_unavailable("Ghost"));
    CHECK_FALSE(r.find_unavailable("Nothing"));
    CHECK(r.find("Terrain") == nullptr);
    CHECK(r.names() == std::vector<std::string>{"Ghost"});  // never listed as a type
    CHECK(r.unmark_unavailable("Terrain"));
    CHECK_FALSE(r.unmark_unavailable("Terrain"));
    CHECK(r.unavailable().size() == 1);

    // The way a registration block is guarded: at the dispatch, with the profile.
    TypeRegistry fullReg, smallReg;
    for (auto [reg, fs] : {std::pair<TypeRegistry*, FeatureSet>{&fullReg, FeatureSet::full()},
                           std::pair<TypeRegistry*, FeatureSet>{&smallReg, FeatureSet::playable()}}) {
        if (fs.has(Feature::Terrain))
            reg->add<Ghost2>("Terrain", "A test terrain.", "Test").field("x", &Ghost2::x, "x.");
        else
            reg->mark_all_unavailable(Feature::Terrain, {"Terrain"});
    }
    CHECK(fullReg.find("Terrain") != nullptr);
    CHECK(fullReg.unavailable().empty());
    CHECK(smallReg.find("Terrain") == nullptr);
    CHECK(smallReg.find_unavailable("Terrain").has_value());
}

TEST_CASE("features: feature_on answers the profile of the build for a FeatureSet parameter") {
    const FeatureSet some = FeatureSet::none().with(Feature::Terrain).with(Feature::Video);
#ifdef FA_FEATURES_FIXED
    // A playable tree ignores the set it is given: the compiler knows the answer whatever the caller passes.
    CHECK(feature_on(FeatureSet::full(), Feature::Terrain) == player_features().has(Feature::Terrain));
    CHECK_FALSE(feature_on(FeatureSet::full(), Feature::Mesh3D));
    CHECK_FALSE(feature_on(some, Feature::Terrain));
#else
    CHECK(feature_on(some, Feature::Terrain));
    CHECK(feature_on(some, Feature::Video));
    CHECK_FALSE(feature_on(some, Feature::Mesh3D));
    CHECK(feature_on(FeatureSet::full(), Feature::Mesh3D));
    CHECK_FALSE(feature_on(FeatureSet::playable(), Feature::Terrain));
    static_assert(feature_on(FeatureSet::full(), Feature::Terrain));
    static_assert(!feature_on(FeatureSet::none(), Feature::Terrain));
#endif
}

TEST_CASE("features: the unavailable error is one text for scenes and commands") {
    const Error e = feature_unavailable_error("Terrain", Feature::Terrain, "it from a.scene.json#/x");
    CHECK(e.message == "Terrain is not in this player: the 'playable' profile has no " +
                           std::string(FeatureSet::doc(Feature::Terrain)));
    CHECK(e.hint == "Export with the full web player (platform web) or remove it from a.scene.json#/x.");
    // A development command is in no export: no way out through the full web player.
    const Error dev = feature_unavailable_error("game.screenshot", Feature::DevCommands, "the call to game.screenshot");
    CHECK(dev.hint.find("full web player") == std::string::npos);
    CHECK(dev.hint.find("development command") != std::string::npos);
    CHECK(dev.hint.find("Remove the call to game.screenshot.") != std::string::npos);
}
