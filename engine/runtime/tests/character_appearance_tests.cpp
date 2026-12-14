// CharacterAppearance (M106.4 P1): the system that dresses an entity from a frames kit with one child Sprite per slot, in the world alone
// and through the running engine. The pictures are tiny sheets of 4 frames of 2x2 pixels in a temp project.
#include <doctest.h>

#include <chrono>
#include <cstdio>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/character_appearance.h"
#include "fa/runtime/engine.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/character_kit.h"
#include "fa/scene/serialize.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/world.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A sheet of 4 frames of 2x2 pixels (8x2): frame f is `base` + 10 f in every channel, alpha 255, except the top left pixel of frame 0
// (alpha 0) so that a recolour has a pixel it must leave alone.
std::vector<std::uint8_t> sheet_png(int base, bool bw = false) {
    Image img;
    img.width = 8;
    img.height = 2;
    img.rgba.assign(8 * 2 * 4, 255);
    for (int y = 0; y < 2; ++y)
        for (int x = 0; x < 8; ++x) {
            std::uint8_t v = bw ? (x < 4 ? 0 : 255) : std::uint8_t(base + 10 * (x / 2));
            std::uint8_t* p = &img.rgba[std::size_t(y * 8 + x) * 4];
            p[0] = p[1] = p[2] = v;
            p[3] = (x == 0 && y == 0) ? 0 : 255;
        }
    return encode_png(img);
}

const char* kKit = R"({
  "format": "factoria.kit/1", "mode": "frames", "sheet": "body.png",
  "slots": [
    {"id": "body", "order": 0, "required": true},
    {"id": "hair", "order": 3},
    {"id": "hat", "order": 4},
    {"id": "cape", "order": -1}
  ],
  "items": [
    {"id": "body_a", "slot": "body", "sheet": "body.png"},
    {"id": "hair_short", "slot": "hair", "sheet": "hair_short.png",
     "ramps": {"brown": ["#102030", "#a0b0c0"], "black": ["#000000", "#333333"]}},
    {"id": "hair_long", "slot": "hair", "sheet": "hair_long.png"},
    {"id": "helmet", "slot": "hat", "sheet": "helmet.png", "hides": ["hair"]},
    {"id": "cloak", "slot": "cape", "sheet": "cloak.png"}
  ]})";

struct KitProject {
    stdfs::path dir, oldRoot;
    KitProject() {
        oldRoot = fs::project_root();
        dir = fs::make_temp_dir("fa_character_appearance").value();
        fs::set_project_root(dir);
        clear_kit_cache();
        const char* names[] = {"body.png", "hair_short.png", "hair_long.png", "helmet.png", "cloak.png"};
        int base = 10;
        for (const char* n : names) {
            const auto png = sheet_png(base, std::string(n) == "hair_short.png");
            REQUIRE(fs::write_bytes(n, png.data(), png.size()).ok());
            base += 7;
        }
        REQUIRE(fs::write_text("hero.kit.json", kKit).ok());
        REQUIRE(assets::update_entry("body.png", [](Json& e) {
                    e["sheet"] = Json::parse(
                        R"({"columns":4,"rows":1,"frameWidth":2,"frameHeight":2,"frames":4,
                    "clips":[{"name":"walk","firstFrame":0,"lastFrame":3,"fps":10,"loop":true},
                             {"name":"idle","firstFrame":0,"lastFrame":0,"fps":10,"loop":true}]})");
                }).ok());
    }
    ~KitProject() {
        fs::set_project_root(oldRoot);
        clear_kit_cache();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

// Makes a character: the entity of the animator and the Sprite (the driver), with the component.
Entity make_hero(World& w, const std::string& id, const Json& items, const Json& ramps = Json::object(), int seed = 0,
                 const std::string& kit = "hero.kit.json") {
    const Entity e = w.create(id, id);
    Sprite& s = w.add<Sprite>(e);
    s.texture = "body.png";
    SpriteAnimator& a = w.add<SpriteAnimator>(e);
    a.clip = "walk";
    CharacterAppearance& c = w.add<CharacterAppearance>(e);
    c.kit = kit;
    c.items = items;
    c.ramps = ramps;
    c.seed = seed;
    return e;
}

// One step: the animators, then the layers (what the engine does in a fixed step).
void step(World& w, CharacterAppearanceCache* cache = nullptr, float dt = 0.1f) {
    update_sprite_animators(w, dt);
    update_character_appearance(w, cache, false);
    w.flush();
}

// A file that changed on disk: its time moves `seconds` into the future (a file system with a coarse clock would not tell two writes apart).
void bump(const KitProject& p, const char* rel, int seconds) {
    std::error_code ec;
    stdfs::last_write_time(p.dir / rel, stdfs::file_time_type::clock::now() + std::chrono::seconds(seconds), ec);
    REQUIRE_FALSE(ec);
}

// One pass that also looks at the files (what the engine does once per frame).
void look(World& w, CharacterAppearanceCache* cache = nullptr) {
    update_character_appearance(w, cache, true);
    w.flush();
}

Entity layer(const World& w, Entity root, const std::string& slot) {
    for (Entity c : w.children(root))
        if (w.info(c).name == slot) return c;
    return kNullEntity;
}

std::vector<std::string> layer_names(const World& w, Entity root) {
    std::vector<std::string> out;
    for (Entity c : w.children(root)) out.push_back(w.info(c).name);
    return out;
}

struct FakeHost final : CharacterTextureHost {
    std::vector<Image> made;
    std::vector<std::string> destroyed;
    bool fail = false;  // the renderer refuses the next textures
    std::string create_texture(const Image& image, std::string* error) override {
        if (fail) {
            if (error) *error = "the fake renderer refuses the texture.";
            return {};
        }
        made.push_back(image);
        return "runtime:" + std::to_string(made.size());
    }
    void destroy_texture(const std::string& id) override { destroyed.push_back(id); }
};

}  // namespace

TEST_CASE(
    "character appearance: one child sprite per visible slot, behind to front, named after the slot, never saved") {
    KitProject p;
    World w;
    const Entity hero = make_hero(w, "hero", Json::parse(R"({"hair":"hair_short","hat":"","cape":"cloak"})"));
    step(w);
    // `cape` is last in the file but has the lowest order: it is drawn first. `body` is required and takes its first item.
    CHECK(layer_names(w, hero) == std::vector<std::string>{"cape", "body", "hair"});
    const CharacterAppearanceRuntime& rt = *w.get<CharacterAppearance>(hero)->rt;
    REQUIRE(rt.layers.size() == 3);
    CHECK(rt.layers[0].slot ==
          "cape");  // rt.layers is the order of the slots, back to front: what the renderer sorts by
    CHECK(rt.dressed);
    for (const CharacterLayerState& l : rt.layers) {
        const Transform* t = w.get<Transform>(l.entity);
        CHECK(t->position ==
              Vec3{0, 0, 0});  // every layer sits on the owner: the renderer orders them by the slot's rank
        CHECK(w.info(l.entity).streamedProxy);
        CHECK(w.get<Sprite>(l.entity)->texture == l.sheet);
    }
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "hair_short.png");
    CHECK(w.id_of(layer(w, hero, "hair")) == "hero_hair");

    // The layers are made by the engine and left out of every save and snapshot.
    const std::string saved = save_scene(w).dump();
    CHECK(saved.find("hero_hair") == std::string::npos);
    CHECK(saved.find("CharacterAppearance") != std::string::npos);
    CHECK(snapshot_scene(w).dump().find("hero_body") == std::string::npos);
    CHECK_FALSE(save_scene(w)["entities"][0].contains("children"));
}

TEST_CASE("character appearance: changing an item rebuilds only that layer") {
    KitProject p;
    World w;
    const Entity hero = make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"));
    step(w);
    const Entity body = layer(w, hero, "body"), hair = layer(w, hero, "hair");
    REQUIRE_FALSE(hair.is_null());
    w.get<CharacterAppearance>(hero)->items = Json::parse(R"({"hair":"hair_long"})");
    step(w);
    CHECK(layer(w, hero, "body") == body);  // the same entity: only the hair was touched
    CHECK(layer(w, hero, "hair") == hair);
    CHECK(w.get<Sprite>(hair)->texture == "hair_long.png");
    w.get<CharacterAppearance>(hero)->items = Json::parse(R"({})");  // taking the hair off
    step(w);
    CHECK(layer_names(w, hero) == std::vector<std::string>{"body"});
    CHECK(w.get<Sprite>(hero)->texture == "body.png");  // the entity's own Sprite is never rewritten
}

TEST_CASE("character appearance: a helmet hides the hair and taking it off brings the hair back") {
    KitProject p;
    World w;
    const Entity hero = make_hero(w, "hero", Json::parse(R"({"hair":"hair_long"})"));
    step(w);
    CHECK(layer_names(w, hero) == std::vector<std::string>{"body", "hair"});
    CharacterAppearance& c = *w.get<CharacterAppearance>(hero);
    c.items = Json::parse(R"({"hair":"hair_long","hat":"helmet"})");
    step(w);
    CHECK(layer_names(w, hero) == std::vector<std::string>{"body", "hat"});
    c.items = Json::parse(R"({"hair":"hair_long"})");
    step(w);
    CHECK(layer_names(w, hero) == std::vector<std::string>{"body", "hair"});
}

TEST_CASE("character appearance: the same seed makes the same character, with no items to say") {
    KitProject p;
    World w;
    const Entity a = make_hero(w, "a", Json::object(), Json::object(), 12345);
    const Entity b = make_hero(w, "b", Json::object(), Json::object(), 12345);
    step(w);
    const CharacterAppearanceRuntime& ra = *w.get<CharacterAppearance>(a)->rt;
    const CharacterAppearanceRuntime& rb = *w.get<CharacterAppearance>(b)->rt;
    REQUIRE_FALSE(ra.layers.empty());
    REQUIRE(ra.layers.size() == rb.layers.size());
    for (std::size_t i = 0; i < ra.layers.size(); ++i) {
        CHECK(ra.layers[i].item == rb.layers[i].item);
        CHECK(ra.layers[i].ramp == rb.layers[i].ramp);
    }
    // And it is the kit's kit_random, the one kit.random gives.
    auto kit = load_kit("hero.kit.json");
    REQUIRE(kit.ok());
    const KitResolved expect = kit_resolve(**kit, kit_random(**kit, 12345));
    REQUIRE(expect.layers.size() == ra.layers.size());
    for (std::size_t i = 0; i < ra.layers.size(); ++i) CHECK(ra.layers[i].item == expect.layers[i].item);
}

TEST_CASE("character appearance: every layer follows the frame of the animator, also after an item changes in the "
          "middle of a clip") {
    KitProject p;
    World w;
    const Entity hero = make_hero(w, "hero", Json::parse(R"({"hair":"hair_long"})"));
    for (int i = 0; i < 2; ++i) step(w);
    const SpriteAnimator& anim = *w.get<SpriteAnimator>(hero);
    REQUIRE(anim.frame >= 1);
    // A new item in the middle of the clip: its layer shows the frame the others show now, not frame 0.
    w.get<CharacterAppearance>(hero)->items = Json::parse(R"({"hair":"hair_long","cape":"cloak"})");
    update_character_appearance(w, nullptr, false);
    w.flush();
    for (int i = 0; i < 6; ++i) {
        const Rect root = w.get<Sprite>(hero)->region;
        REQUIRE(root.w > 0);
        CHECK(root.x == doctest::Approx(float(anim.frame) * 2.0f));
        for (const char* slot : {"body", "hair", "cape"}) {
            const Sprite* s = w.get<Sprite>(layer(w, hero, slot));
            REQUIRE(s);
            CHECK(s->region.x == doctest::Approx(root.x));
            CHECK(s->region.w == doctest::Approx(root.w));
        }
        step(w);
    }
    // A clip the game switches to is followed too: the idle clip has one frame.
    REQUIRE(sprite_animator_play(w, hero, "idle").ok());
    step(w);
    for (const char* slot : {"body", "hair", "cape"})
        CHECK(w.get<Sprite>(layer(w, hero, slot))->region.x == doctest::Approx(0.0f));
}

TEST_CASE("character appearance: a ramp recolours the picture pixel by pixel, once, shared by every entity") {
    KitProject p;
    World w;
    FakeHost host;
    {
        CharacterAppearanceCache cache(&host);
        const Entity a = make_hero(w, "a", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
        const Entity b = make_hero(w, "b", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
        const Entity c = make_hero(w, "c", Json::parse(R"({"hair":"hair_short"})"));  // no ramp: the art as drawn
        step(w, &cache);
        REQUIRE(host.made.size() == 1);
        CHECK(cache.recolors() == 1);
        const Image& img = host.made[0];
        REQUIRE(img.width == 8);
        // Black pixels take the first colour of the ramp, white ones the last; the transparent pixel and every alpha stay.
        auto px = [&](int x, int y) {
            return std::array<int, 4>{img.rgba[(y * 8 + x) * 4], img.rgba[(y * 8 + x) * 4 + 1],
                                      img.rgba[(y * 8 + x) * 4 + 2], img.rgba[(y * 8 + x) * 4 + 3]};
        };
        CHECK(px(1, 0) == std::array<int, 4>{0x10, 0x20, 0x30, 255});
        CHECK(px(6, 1) == std::array<int, 4>{0xa0, 0xb0, 0xc0, 255});
        CHECK(px(0, 0)[3] == 0);
        const Sprite* ha = w.get<Sprite>(layer(w, a, "hair"));
        CHECK(ha->texture == "runtime:1");
        CHECK(w.get<Sprite>(layer(w, b, "hair"))->texture == "runtime:1");
        CHECK(w.get<Sprite>(layer(w, c, "hair"))->texture == "hair_short.png");
        // The recoloured picture is a run-time texture: its frame is cut from the size of the decoded image.
        CHECK(ha->region.w == doctest::Approx(2.0f));
        // Another ramp is another texture.
        w.get<CharacterAppearance>(a)->ramps = Json::parse(R"({"hair":"black"})");
        step(w, &cache);
        CHECK(host.made.size() == 2);
        CHECK(w.get<Sprite>(layer(w, a, "hair"))->texture == "runtime:2");
        CHECK(w.get<Sprite>(layer(w, b, "hair"))->texture == "runtime:1");
        CHECK(host.destroyed.empty());
    }
    CHECK(host.destroyed.size() == 2);  // the cache gives its textures back
}

TEST_CASE("character appearance: without a renderer the layers exist and show the pictures as drawn") {
    KitProject p;
    World w;
    const Entity hero =
        make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
    step(w, nullptr);
    REQUIRE_FALSE(layer(w, hero, "hair").is_null());
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "hair_short.png");
    CharacterAppearanceCache noHost(nullptr);
    w.get<CharacterAppearance>(hero)->ramps = Json::parse(R"({"hair":"black"})");
    step(w, &noHost);
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "hair_short.png");
    CHECK(noHost.entries() == 0);
}

TEST_CASE("character appearance: removing or disabling the component removes the layers") {
    KitProject p;
    World w;
    const Entity hero = make_hero(w, "hero", Json::parse(R"({"hair":"hair_long"})"));
    step(w);
    REQUIRE(w.children(hero).size() == 2);
    w.get<CharacterAppearance>(hero)->enabled = false;
    step(w);
    CHECK(w.children(hero).empty());
    CHECK_FALSE(w.get<CharacterAppearance>(hero)->rt->dressed);
    w.get<CharacterAppearance>(hero)->enabled = true;
    step(w);
    CHECK(w.children(hero).size() == 2);
    w.remove<CharacterAppearance>(hero);
    step(w);
    CHECK(w.children(hero).empty());
    CHECK(character_appearance_store(w).all.empty());
}

TEST_CASE("character appearance: problems leave the entity drawing its own sprite; a rig kit is not dressed") {
    KitProject p;
    World w;
    REQUIRE(fs::write_text("rig.kit.json", R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/hero.prefab.json",
        "slots":[{"id":"body","required":true}],"items":[{"id":"base","slot":"body","parts":{"head":"a.png"}}]})")
                .ok());
    const Entity missing = make_hero(w, "missing", Json::object(), Json::object(), 0, "nope.kit.json");
    const Entity rig = make_hero(w, "rig", Json::object(), Json::object(), 0, "rig.kit.json");
    // An unknown item is ignored (and said once), the rest of the character is dressed.
    const Entity typo = make_hero(w, "typo", Json::parse(R"({"hair":"hair_lng","hat":"helmet"})"));
    for (int i = 0; i < 3; ++i) update_character_appearance(w, nullptr, true);
    w.flush();
    CHECK(w.children(missing).empty());
    CHECK_FALSE(w.get<CharacterAppearance>(missing)->rt->dressed);
    CHECK(w.get<CharacterAppearance>(missing)->rt->warned.size() == 1);
    CHECK(w.children(rig).empty());
    CHECK(w.get<CharacterAppearance>(rig)->rt->warned.size() == 1);
    CHECK(layer_names(w, typo) == std::vector<std::string>{"body", "hat"});
    CHECK(w.get<CharacterAppearance>(typo)->rt->warned.size() == 1);
}

TEST_CASE("character appearance: the running engine dresses the entity on the fixed step and in the settle pass") {
    KitProject p;
    const stdfs::path& dir = p.dir;
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Sprite":{"texture":"body.png"},"SpriteAnimator":{"clip":"walk"},
        "CharacterAppearance":{"kit":"hero.kit.json","items":{"hair":"hair_short"}}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    for (int i = 0; i < 12; ++i) e.frame(1.0 / 60.0 + 1e-5);
    World& w = e.world();
    const Entity hero = w.find("hero");
    REQUIRE_FALSE(hero.is_null());
    CHECK(layer_names(w, hero) == std::vector<std::string>{"body", "hair"});
    const SpriteAnimator* anim = w.get<SpriteAnimator>(hero);
    CHECK(anim->frame > 0);  // the clip ran
    const Sprite* hair = w.get<Sprite>(layer(w, hero, "hair"));
    CHECK(hair->region.x == doctest::Approx(float(anim->frame) * 2.0f));
    CHECK(save_scene(w).dump().find("hero_hair") == std::string::npos);
    e.shutdown();
}

TEST_CASE(
    "character appearance: a kit that changes on disk is read again, and an item whose sheet changed is rebuilt") {
    KitProject p;
    World w;
    FakeHost host;
    CharacterAppearanceCache cache(&host);
    const Entity hero =
        make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
    step(w, &cache);
    REQUIRE(host.made.size() == 1);
    const Entity hair = layer(w, hero, "hair");
    // Nobody touched the files: looking at them again rebuilds nothing.
    look(w, &cache);
    CHECK(host.made.size() == 1);
    CHECK(layer(w, hero, "hair") == hair);
    // The same item id and the same ramp name, with other colours: the layer is recoloured with the new ones.
    std::string kit = kKit;
    kit.replace(kit.find("#102030"), 7, "#ff0000");
    REQUIRE(fs::write_text("hero.kit.json", kit).ok());
    bump(p, "hero.kit.json", 10);
    look(w, &cache);
    REQUIRE(host.made.size() == 2);
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "runtime:2");
    CHECK(host.made[1].rgba[1 * 4] == 0xff);  // the first colour of the ramp is now red
    // The item names another sheet: its layer shows that picture, with no change of the item id or the ramp.
    kit = kKit;
    kit.replace(kit.find("hair_short.png"), 14, "cloak.png");
    REQUIRE(fs::write_text("hero.kit.json", kit).ok());
    bump(p, "hero.kit.json", 20);
    look(w, &cache);
    CHECK(layer(w, hero, "hair") == hair);
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture != "runtime:2");
    CHECK(w.get<CharacterAppearance>(hero)->rt->layers[1].sheet == "cloak.png");
    // No ramp on that layer: the sheet as drawn.
    w.get<CharacterAppearance>(hero)->ramps = Json::object();
    step(w, &cache);
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "cloak.png");
}

TEST_CASE("character appearance: a recoloured picture that changes on disk is recoloured again") {
    KitProject p;
    World w;
    FakeHost host;
    CharacterAppearanceCache cache(&host);
    const Entity hero =
        make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
    step(w, &cache);
    REQUIRE(host.made.size() == 1);
    CHECK(host.made[0].rgba[1 * 4] == 0x10);
    // The artist saves a lighter hair: every pixel is white.
    Image white;
    white.width = 8;
    white.height = 2;
    white.rgba.assign(8 * 2 * 4, 255);
    const auto png = encode_png(white);
    REQUIRE(fs::write_bytes("hair_short.png", png.data(), png.size()).ok());
    bump(p, "hair_short.png", 10);
    step(w, &cache);  // the fixed step does not look at files
    CHECK(host.made.size() == 1);
    look(w, &cache);
    REQUIRE(host.made.size() == 2);
    CHECK(host.made[1].rgba[1 * 4] == 0xa0);  // white takes the last colour of the ramp
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "runtime:2");
}

TEST_CASE("character appearance: a recolour that failed is tried again when the picture changes, and said again if it "
          "fails again") {
    KitProject p;
    World w;
    FakeHost host;
    host.fail = true;
    CharacterAppearanceCache cache(&host);
    const Entity hero =
        make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
    step(w, &cache);
    const CharacterAppearanceRuntime& rt = *w.get<CharacterAppearance>(hero)->rt;
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "hair_short.png");  // the picture as drawn
    CHECK(rt.warned.size() == 1);
    // The file did not change: no retry, no second message.
    for (int i = 0; i < 3; ++i) look(w, &cache);
    CHECK(rt.warned.size() == 1);
    CHECK(host.made.empty());
    // The file changes and the renderer refuses again: the message is said again (it names another state of the file).
    bump(p, "hair_short.png", 10);
    look(w, &cache);
    CHECK(rt.warned.size() == 2);
    // The file changes once more and now it works.
    host.fail = false;
    bump(p, "hair_short.png", 20);
    look(w, &cache);
    REQUIRE(host.made.size() == 1);
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "runtime:1");
}

TEST_CASE("character appearance: the textures nobody wears go oldest first past the cap, the ones worn never") {
    KitProject p;
    World w;
    FakeHost host;
    CharacterAppearanceCache cache(&host);
    // 70 different ramp colours of the same picture: 70 textures, one worn at a time by one character.
    const Entity hero =
        make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
    for (int i = 0; i < 70; ++i) {
        char hex[8];
        std::snprintf(hex, sizeof hex, "#%02x0000", i);
        std::string kit = kKit;
        kit.replace(kit.find("#102030"), 7, hex);
        REQUIRE(fs::write_text("hero.kit.json", kit).ok());
        bump(p, "hero.kit.json", 10 + i);
        look(w, &cache);
    }
    CHECK(host.made.size() == 70);
    CHECK(cache.entries() == CharacterAppearanceCache::kMaxCached);  // the 64 most recent, the worn one among them
    CHECK(host.destroyed.size() == 6);
    CHECK(host.destroyed[0] == "runtime:1");  // the oldest went first
    CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "runtime:70");
}
