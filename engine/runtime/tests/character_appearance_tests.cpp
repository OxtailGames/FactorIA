// CharacterAppearance (M106.4 P1): the system that dresses an entity from a frames kit with one child Sprite per slot, in the world alone
// and through the running engine. The pictures are tiny sheets of 4 frames of 2x2 pixels in a temp project.
#include <doctest.h>

#include <chrono>
#include <cstdio>
#include <filesystem>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/character_appearance.h"
#include "fa/runtime/engine.h"
#include "fa/scene/bones2d.h"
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
    clear_kit_cache();  // the file is read now, whatever an earlier case left in the cache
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

TEST_CASE(
    "character appearance: problems leave the entity drawing its own sprite; a rig kit with no bones dresses nothing") {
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
    // The alias of a texture that went goes with it (the id answers as itself); the one a layer wears is still mapped.
    CHECK(character_texture_source(w, "runtime:1") == "runtime:1");
    CHECK(character_texture_source(w, "runtime:6") == "runtime:6");
    CHECK(character_texture_source(w, "runtime:7") == "hair_short.png");
    CHECK(character_texture_source(w, "runtime:70") == "hair_short.png");
    CHECK(character_appearance_store(w).textureSources.size() == CharacterAppearanceCache::kMaxCached);
}

TEST_CASE("character appearance: the aliases of the recoloured textures go with the world and with the cache that made "
          "them") {
    KitProject p;
    World w;
    FakeHost host;
    {
        CharacterAppearanceCache cache(&host);
        const Entity hero =
            make_hero(w, "hero", Json::parse(R"({"hair":"hair_short"})"), Json::parse(R"({"hair":"brown"})"));
        step(w, &cache);
        const std::string tex = w.get<Sprite>(layer(w, hero, "hair"))->texture;
        REQUIRE(tex.rfind("runtime:", 0) == 0);
        CHECK(character_texture_source(w, tex) == "hair_short.png");
        CHECK(character_appearance_store(w).textureSources.size() == 1);
        // Another cache (ids "runtime:N" of its own): the old aliases would name other pictures. The table starts again and the layer is
        // made again with the new cache's texture.
        CharacterAppearanceCache other(&host);
        step(w, &other);
        CHECK(other.recolors() == 1);
        const std::string tex2 = w.get<Sprite>(layer(w, hero, "hair"))->texture;
        REQUIRE(tex2.rfind("runtime:", 0) == 0);
        CHECK(tex2 != tex);
        CHECK(character_appearance_store(w).textureSources.size() == 1);
        CHECK(character_texture_source(w, tex) == tex);
        CHECK(character_texture_source(w, tex2) == "hair_short.png");
        // No cache at all: the layers show the files and no alias is left.
        step(w, nullptr);
        CHECK(w.get<Sprite>(layer(w, hero, "hair"))->texture == "hair_short.png");
        CHECK(character_appearance_store(w).textureSources.empty());
        step(w, &cache);  // and back to the first cache: its entries are still there, shared
        CHECK(character_texture_source(w, w.get<Sprite>(layer(w, hero, "hair"))->texture) == "hair_short.png");
        // World::clear empties the table.
        CHECK_FALSE(character_appearance_store(w).textureSources.empty());
        w.clear();
        CHECK(character_appearance_store(w).textureSources.empty());
        CHECK(character_appearance_store(w).cacheId == 0);
    }
}

// ---- mode `rig` (M106.4 P6a) ------------------------------------------------------------------------------------------------------------

namespace {

const char* kRigKit = R"({
  "format": "factoria.kit/1", "mode": "rig", "rig": "prefabs/rig.prefab.json",
  "slots": [
    {"id": "body", "order": 0, "required": true},
    {"id": "hair", "order": 3},
    {"id": "hat", "order": 4}
  ],
  "items": [
    {"id": "body_base", "slot": "body", "parts": {"torso": "p_torso.png"}},
    {"id": "hair_a", "slot": "hair", "parts": {"head": "p_hair_a.png"},
     "ramps": {"brown": ["#102030", "#a0b0c0"], "black": ["#000000", "#333333"]}},
    {"id": "hair_b", "slot": "hair", "parts": {"head": "p_hair_b.png"}},
    {"id": "helmet", "slot": "hat", "parts": {"head": "p_helmet.png"}, "hides": ["hair"],
     "ramps": {"steel": ["#222a33", "#667788"]}}
  ]})";

// A rig kit project: the pictures of the parts and the kit, on top of the frames project.
struct RigProject : KitProject {
    RigProject() {
        int base = 40;
        for (const char* n :
             {"p_torso.png", "p_hair_a.png", "p_hair_b.png", "p_helmet.png", "orig_head.png", "orig_torso.png"}) {
            const auto png = sheet_png(base, true);
            REQUIRE(fs::write_bytes(n, png.data(), png.size()).ok());
            base += 9;
        }
        REQUIRE(fs::write_text("rig.kit.json", kRigKit).ok());
    }
};

// The rig of a prefab made by rig2d.create, by hand: root > torso (Bone2D) > head (Bone2D), each bone with a `<bone>_art` child that
// carries the picture (a counter-rotated child at the bone's origin, a pivot, the template's layer).
struct RigEntities {
    Entity root, torso, head, torsoArt, headArt;
};

Entity add_bone(World& w, Entity parent, const std::string& id, const std::string& name, Vec3 at, float rotZ,
                int layer) {
    const Entity bone = w.create(name, id);
    w.set_parent(bone, parent);
    w.get<Transform>(bone)->position = at;
    w.get<Transform>(bone)->rotation.z = rotZ;
    w.add<Bone2D>(bone);
    const Entity art = w.create(name + "_art", id + "_art");
    w.set_parent(art, bone);
    w.get<Transform>(art)->position = Vec3{0.25f, 0.5f, 0};
    w.get<Transform>(art)->rotation.z = -rotZ;
    Sprite& s = w.add<Sprite>(art);
    s.texture = "orig_" + name + ".png";
    s.size = {2, 3};
    s.pivot = {0.25f, 0.75f};
    s.layer = layer;
    s.color = Color{0.5f, 0.6f, 0.7f, 1.0f};
    return bone;
}

RigEntities make_rig(World& w, const std::string& id, Vec3 at = {}, const Json& items = Json::object(),
                     const Json& ramps = Json::object(), const std::string& kit = "rig.kit.json",
                     bool withHead = true) {
    RigEntities r;
    r.root = w.create(id, id);
    w.get<Transform>(r.root)->position = at;
    r.torso = add_bone(w, r.root, id + "_torso", "torso", {0, 0, 0}, 0, 1);
    if (withHead) r.head = add_bone(w, r.torso, id + "_head", "head", {0, 2, 0}, 30, 2);
    r.torsoArt = w.find(id + "_torso_art");
    if (withHead) r.headArt = w.find(id + "_head_art");
    CharacterAppearance& c = w.add<CharacterAppearance>(r.root);
    c.kit = kit;
    c.items = items;
    c.ramps = ramps;
    return r;
}

// The names of the engine's layers under a bone.
std::vector<std::string> proxies(const World& w, Entity bone) {
    std::vector<std::string> out;
    for (Entity c : w.children(bone))
        if (w.info(c).streamedProxy) out.push_back(w.info(c).name);
    return out;
}

Entity proxy(const World& w, Entity bone, const std::string& name) {
    for (Entity c : w.children(bone))
        if (w.info(c).streamedProxy && w.info(c).name == name) return c;
    return kNullEntity;
}

}  // namespace

TEST_CASE(
    "character appearance rig: the layers stack under the bone, the helmet hides the hair and the art comes back") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    step(w);
    CHECK(proxies(w, r.head) == std::vector<std::string>{"head_art_hair"});
    CHECK(proxies(w, r.torso) == std::vector<std::string>{"torso_art_body"});
    CHECK(w.id_of(proxy(w, r.head, "head_art_hair")) == "hero_head_art_hair");
    CHECK(character_rig_hidden(w,
                               r.headArt));  // the prefab's own art is not drawn while a layer gives its bone a picture
    CHECK(character_rig_hidden(w, r.torsoArt));
    CHECK(w.get<Sprite>(proxy(w, r.head, "head_art_hair"))->texture == "p_hair_a.png");
    CHECK(w.get<Sprite>(r.headArt)->texture == "orig_head.png");  // never written
    CHECK(w.get<Sprite>(r.headArt)->color.a == 1.0f);
    const Entity body = proxy(w, r.torso, "torso_art_body");

    // A helmet that hides the hair takes its place; only that layer is rebuilt.
    CharacterAppearance& c = *w.get<CharacterAppearance>(r.root);
    c.items = Json::parse(R"({"hair":"hair_a","hat":"helmet"})");
    step(w);
    CHECK(proxies(w, r.head) == std::vector<std::string>{"head_art_hat"});
    CHECK(w.get<Sprite>(proxy(w, r.head, "head_art_hat"))->texture == "p_helmet.png");
    CHECK(proxy(w, r.torso, "torso_art_body") == body);
    CHECK(character_rig_hidden(w, r.headArt));
    // Without the helmet the hair comes back.
    c.items = Json::parse(R"({"hair":"hair_a"})");
    step(w);
    CHECK(proxies(w, r.head) == std::vector<std::string>{"head_art_hair"});
    // A hat and hair that both give the head a picture stack in the order of the slots (the hat in front).
    c.items = Json::parse(R"({"hair":"hair_b"})");
    step(w);
    CHECK(w.get<Sprite>(proxy(w, r.head, "head_art_hair"))->texture == "p_hair_b.png");
    // No picture on the head at all: the prefab's own art is drawn again (nothing was ever changed on it).
    c.items = Json::parse(R"({"hair":""})");
    step(w);
    CHECK(proxies(w, r.head).empty());
    CHECK_FALSE(character_rig_hidden(w, r.headArt));
    CHECK(character_rig_hidden(w, r.torsoArt));  // the body still dresses the torso
    CHECK(w.get<Sprite>(r.headArt)->texture == "orig_head.png");
    c.items = Json::parse(R"({"hair":"hair_a"})");
    step(w);
    CHECK(character_rig_hidden(w, r.headArt));
}

TEST_CASE(
    "character appearance rig: a layer takes the place and the look of its art and follows the bone when it turns") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {5, 1, 0}, Json::parse(R"({"hair":"hair_a"})"));
    step(w);
    const Entity hair = proxy(w, r.head, "head_art_hair");
    REQUIRE_FALSE(hair.is_null());
    const Sprite* hs = w.get<Sprite>(hair);
    const Sprite* as = w.get<Sprite>(r.headArt);
    CHECK(hs->size == as->size);
    CHECK(hs->pivot == as->pivot);
    CHECK(hs->layer == as->layer);
    CHECK(hs->color.r == doctest::Approx(0.5f));
    CHECK(w.get<Transform>(hair)->position == w.get<Transform>(r.headArt)->position);
    CHECK(w.get<Transform>(hair)->rotation.z == doctest::Approx(-30.0f));
    // The bone turns (a clip, IK2D, a spring): the layer is its child, so it goes where the original art goes.
    w.get<Transform>(r.head)->rotation.z = 120.0f;
    w.get<Transform>(r.torso)->position = Vec3{2, 0, 0};
    w.get<Sprite>(r.headArt)->color = Color{1, 0, 0, 0.5f};  // and the art's own look reaches the layer
    step(w);
    const Vec3 a = w.world_position(r.headArt), b = w.world_position(hair);
    CHECK(b.x == doctest::Approx(a.x));
    CHECK(b.y == doctest::Approx(a.y));
    CHECK(b.x != doctest::Approx(0.0f));
    const Mat4 ma = w.world_matrix(r.headArt), mb = w.world_matrix(hair);
    for (int i = 0; i < 4; ++i)
        for (int j = 0; j < 4; ++j) CHECK(mb.at(i, j) == doctest::Approx(ma.at(i, j)));
    CHECK(w.get<Sprite>(hair)->color.a == doctest::Approx(0.5f));
    CHECK(w.get<Sprite>(hair)->color.g == doctest::Approx(0.0f));
}

TEST_CASE("character appearance rig: the layers are never saved and the prefab instance still saves as an instance") {
    RigProject p;
    REQUIRE(
        fs::write_text("prefabs/rig.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"hero","children":[
      {"id":"torso","name":"torso","components":{"Transform":{},"Bone2D":{}},"children":[
        {"id":"torso_art","name":"torso_art","components":{"Sprite":{"texture":"orig_torso.png","size":[2,3]}}},
        {"id":"head","name":"head","components":{"Transform":{"position":[0,2,0]},"Bone2D":{}},"children":[
          {"id":"head_art","name":"head_art","components":{"Sprite":{"texture":"orig_head.png","size":[2,3]}}}]}]}]}})")
            .ok());
    World w;
    LoadReport report;
    const Entity root = instantiate_prefab(w, "prefabs/rig.prefab.json", kNullEntity, report);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    CharacterAppearance& c = w.add<CharacterAppearance>(root);
    c.kit = "rig.kit.json";
    c.items = Json::parse(R"({"hair":"hair_a"})");
    // The instance is written as {prefab, the differences} (PrefabSave::Keep) before and after the dressing: the layers under the
    // prefab's bones are not "children added to a part of the prefab".
    auto keep = [&](std::vector<PrefabExpanded>& expanded) {
        SaveSceneOptions o;
        o.prefabs = PrefabSave::Keep;
        o.prefabsExpanded = &expanded;
        return save_scene(w, o).dump();
    };
    std::vector<PrefabExpanded> expandedBefore, expandedAfter;
    const std::string sceneBefore = keep(expandedBefore), snapBefore = snapshot_scene(w).dump(),
                      expandedSaveBefore = save_scene(w).dump();
    CHECK(sceneBefore.find("\"prefab\"") != std::string::npos);
    CHECK(expandedBefore.empty());
    step(w);
    const Entity head = w.find("head");
    REQUIRE_FALSE(proxy(w, head, "head_art_hair").is_null());  // dressed
    CHECK(character_rig_hidden(w, w.find("head_art")));
    CHECK(keep(expandedAfter) == sceneBefore);  // not a byte more: no layer, no change on the art, still an instance
    CHECK(expandedAfter.empty());
    CHECK(save_scene(w).dump() == expandedSaveBefore);
    CHECK(snapshot_scene(w).dump() == snapBefore);
    CHECK(save_scene(w).dump().find("head_art_") == std::string::npos);
}

TEST_CASE("character appearance rig: a ramp is shared between the entities that wear it, and a ramp change rebuilds "
          "one layer") {
    RigProject p;
    World w;
    FakeHost host;
    CharacterAppearanceCache cache(&host);
    const RigEntities a = make_rig(w, "a", {}, Json::parse(R"({"hair":"hair_a"})"), Json::parse(R"({"hair":"brown"})"));
    const RigEntities b =
        make_rig(w, "b", {3, 0, 0}, Json::parse(R"({"hair":"hair_a"})"), Json::parse(R"({"hair":"brown"})"));
    step(w, &cache);
    CHECK(cache.recolors() == 1);  // one texture for the two heads (the body has no ramp)
    CHECK(host.made.size() == 1);
    const Entity ha = proxy(w, a.head, "head_art_hair"), hb = proxy(w, b.head, "head_art_hair");
    CHECK(w.get<Sprite>(ha)->texture == w.get<Sprite>(hb)->texture);
    CHECK(w.get<Sprite>(ha)->texture.rfind("runtime:", 0) == 0);
    const Entity body = proxy(w, a.torso, "torso_art_body");
    w.get<CharacterAppearance>(a.root)->ramps = Json::parse(R"({"hair":"black"})");
    step(w, &cache);
    CHECK(cache.recolors() == 2);
    CHECK(w.get<Sprite>(ha)->texture != w.get<Sprite>(hb)->texture);
    CHECK(proxy(w, a.head, "head_art_hair") == ha);  // the same entity, a new texture
    CHECK(proxy(w, a.torso, "torso_art_body") == body);
    // The helmet hides the hair: its ramp is not asked for the hair any more.
    w.get<CharacterAppearance>(a.root)->items = Json::parse(R"({"hair":"hair_a","hat":"helmet"})");
    w.get<CharacterAppearance>(a.root)->ramps = Json::parse(R"({"hat":"steel"})");
    step(w, &cache);
    CHECK(cache.recolors() == 3);
    CHECK(proxies(w, a.head) == std::vector<std::string>{"head_art_hat"});
}

TEST_CASE("character appearance rig: a bone the kit names and the entity lacks is said once, the rest is dressed") {
    RigProject p;
    World w;
    const RigEntities r =
        make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"), Json::object(), "rig.kit.json", false);
    for (int i = 0; i < 4; ++i) {
        update_sprite_animators(w, 0.1f);
        update_character_appearance(w, nullptr, true);
        w.flush();
    }
    CHECK(proxies(w, r.torso) == std::vector<std::string>{"torso_art_body"});
    const CharacterAppearanceRuntime& rt = *w.get<CharacterAppearance>(r.root)->rt;
    CHECK(rt.warned.size() == 1);
    CHECK(rt.rigRetry);
    // The head shows up later (a prefab still filling): within 8 frames (the entities are counted every 8th) it is dressed.
    const Entity head = add_bone(w, r.torso, "hero_head", "head", {0, 2, 0}, 0, 2);
    int passes = 0;
    while (passes < 8 && proxies(w, head).empty()) {
        update_character_appearance(w, nullptr, true);
        w.flush();
        ++passes;
    }
    CHECK(passes <= 8);
    CHECK(proxies(w, head) == std::vector<std::string>{"head_art_hair"});
    CHECK_FALSE(rt.rigRetry);
}

TEST_CASE("character appearance rig: removing or disabling the component gives the rig back as it was") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    Json before = save_scene(w);
    before["entities"][0].erase("components");  // the component itself is the one thing the rig does not have back
    step(w);
    REQUIRE(character_rig_hidden(w, r.headArt));
    w.get<CharacterAppearance>(r.root)->enabled = false;
    step(w);
    CHECK(proxies(w, r.head).empty());
    CHECK(proxies(w, r.torso).empty());
    CHECK_FALSE(character_rig_hidden(w, r.headArt));
    CHECK(character_appearance_store(w).rigMarks.empty());
    w.get<CharacterAppearance>(r.root)->enabled = true;
    step(w);
    CHECK(character_rig_hidden(w, r.headArt));
    w.remove<CharacterAppearance>(r.root);
    step(w);
    CHECK(proxies(w, r.head).empty());
    CHECK_FALSE(character_rig_hidden(w, r.headArt));
    CHECK_FALSE(character_rig_hidden(w, r.torsoArt));
    CHECK(character_appearance_store(w).all.empty());
    CHECK(character_appearance_store(w).rigMarks.empty());
    CHECK(save_scene(w).dump() == before.dump());
}

TEST_CASE("character appearance rig: a layer a script destroyed is made again, and a bone that goes takes its layers") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    step(w);
    w.destroy(proxy(w, r.head, "head_art_hair"));
    w.flush();
    CHECK(proxies(w, r.head).empty());
    step(w);
    CHECK(proxies(w, r.head) == std::vector<std::string>{"head_art_hair"});
    // The owner's bone is destroyed with its layers: the art goes too, and the rest keeps working.
    w.destroy(r.head);
    w.flush();
    step(w);
    CHECK(proxies(w, r.torso) == std::vector<std::string>{"torso_art_body"});
    CHECK(character_appearance_store(w).rigMarks.size() == 2);  // the torso layer and the torso art
}

// ---- mode `rig`: the art's SpriteSkin on the layers, and the life cycle of the rig (M106.4 P6c) ---------------------------------------------

namespace {

SkinBox box_of(const Sprite& s) {
    return SkinBox{-s.pivot.x * s.size.x, -s.pivot.y * s.size.y, (1 - s.pivot.x) * s.size.x,
                   (1 - s.pivot.y) * s.size.y};
}

// What rig2d.create writes on an art: a SpriteSkin on both bones and a grid (or an outline) to deform.
void skin_art(World& w, Entity art, bool outline) {
    Sprite* s = w.get<Sprite>(art);
    s->meshColumns = 4;
    s->meshRows = 4;
    SpriteSkin& k = w.add<SpriteSkin>(art);
    k.bones = Json::parse(R"(["torso","head"])");
    k.outline = outline;
    k.outlineDetail = 8;
}

// A picture of 8x2 pixels whose left half is transparent: an outline traced from it drops the cells there.
void write_half_png(const char* name) {
    Image img;
    img.width = 8;
    img.height = 2;
    img.rgba.assign(8 * 2 * 4, 255);
    for (int y = 0; y < 2; ++y)
        for (int x = 0; x < 4; ++x) img.rgba[std::size_t(y * 8 + x) * 4 + 3] = 0;
    const auto png = encode_png(img);
    REQUIRE(fs::write_bytes(name, png.data(), png.size()).ok());
}

}  // namespace

TEST_CASE("character appearance rig: a recoloured layer on a skinned art has the art's skin and traces the outline of "
          "the picture file") {
    RigProject p;
    write_half_png("orig_head.png");
    write_half_png("p_hair_a.png");
    invalidate_sprite_outlines();
    struct OutlineGuard {  // the traced outlines are global: dropped even when a REQUIRE below fails
        ~OutlineGuard() { invalidate_sprite_outlines(); }
    } outlineGuard;
    World w;
    FakeHost host;
    CharacterAppearanceCache cache(&host);
    const RigEntities r =
        make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"), Json::parse(R"({"hair":"brown"})"));
    skin_art(w, r.headArt, true);
    bind_pending_skins(w);
    step(w, &cache);
    const Entity hair = proxy(w, r.head, "head_art_hair");
    REQUIRE_FALSE(hair.is_null());
    const Sprite* hs = w.get<Sprite>(hair);
    REQUIRE(hs->texture.rfind("runtime:", 0) == 0);  // recoloured: not a file
    const SpriteSkin* as = w.get<SpriteSkin>(r.headArt);
    const SpriteSkin* ls = w.get<SpriteSkin>(hair);
    REQUIRE(ls);
    REQUIRE(skin_is_bound(w, hair));
    CHECK(ls->bindPose == as->bindPose);
    CHECK(ls->bones == as->bones);
    CHECK(ls->outline);
    CHECK(ls->outlineDetail == 8);
    CHECK(hs->meshColumns == 4);
    CHECK(character_texture_source(w, hs->texture) == "p_hair_a.png");
    // The outline is the one of the file: no "could not be read", and the cells of the transparent half are left out.
    SkinMesh layerMesh, artMesh;
    std::string layerProblem = "x", artProblem = "x";
    REQUIRE(build_skin_mesh(w, hair, *hs, box_of(*hs), layerMesh, &layerProblem));
    REQUIRE(build_skin_mesh(w, r.headArt, *w.get<Sprite>(r.headArt), box_of(*w.get<Sprite>(r.headArt)), artMesh,
                            &artProblem));
    CHECK(layerProblem.empty());
    CHECK(artProblem.empty());
    CHECK(layerMesh.quads.size() == artMesh.quads.size());
    CHECK(layerMesh.quads.size() > 0);
    CHECK(layerMesh.quads.size() < std::size_t(layerMesh.columns * layerMesh.rows));
    // A layer that is not recoloured shows the file itself.
    w.get<CharacterAppearance>(r.root)->ramps = Json::object();
    step(w, &cache);
    CHECK(w.get<Sprite>(hair)->texture == "p_hair_a.png");
    CHECK(character_texture_source(w, "p_hair_a.png") == "p_hair_a.png");
    // The art loses its skin: the layer loses it too.
    w.remove<SpriteSkin>(r.headArt);
    step(w, &cache);
    CHECK_FALSE(w.has<SpriteSkin>(hair));
}

TEST_CASE("character appearance rig: a skinned layer deforms like its art when a bone turns") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    skin_art(w, r.headArt, false);
    bind_pending_skins(w);
    step(w);
    const Entity hair = proxy(w, r.head, "head_art_hair");
    REQUIRE(w.has<SpriteSkin>(hair));
    const Sprite* as = w.get<Sprite>(r.headArt);
    const Sprite* hs = w.get<Sprite>(hair);
    SkinMesh restA, restL;
    REQUIRE(build_skin_mesh(w, r.headArt, *as, box_of(*as), restA, nullptr));
    REQUIRE(build_skin_mesh(w, hair, *hs, box_of(*hs), restL, nullptr));
    w.get<Transform>(r.head)->rotation.z = 75.0f;
    w.get<Transform>(r.torso)->rotation.z = 10.0f;
    step(w);
    SkinMesh a, l;
    REQUIRE(build_skin_mesh(w, r.headArt, *as, box_of(*as), a, nullptr));
    REQUIRE(build_skin_mesh(w, hair, *hs, box_of(*hs), l, nullptr));
    REQUIRE(a.position.size() == l.position.size());
    REQUIRE(a.position.size() == restA.position.size());
    float moved = 0;
    for (std::size_t i = 0; i < a.position.size(); ++i) {
        CHECK(l.position[i].x == doctest::Approx(a.position[i].x));
        CHECK(l.position[i].y == doctest::Approx(a.position[i].y));
        moved = std::max(moved, std::abs(a.position[i].x - restA.position[i].x) +
                                    std::abs(a.position[i].y - restA.position[i].y));
    }
    CHECK(moved > 0.05f);  // the mesh really did deform
    for (std::size_t i = 0; i < restA.position.size(); ++i) {
        CHECK(restL.position[i].x == doctest::Approx(restA.position[i].x));
        CHECK(restL.position[i].y == doctest::Approx(restA.position[i].y));
    }
}

TEST_CASE("character appearance rig: an art whose skin is not bound yet gives its layer no skin, so the layer is never "
          "bound to an animated pose") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    skin_art(w, r.headArt, false);  // not bound: no bind pose yet
    step(w);
    const Entity hair = proxy(w, r.head, "head_art_hair");
    REQUIRE_FALSE(hair.is_null());
    CHECK_FALSE(w.has<SpriteSkin>(hair));
    // A clip has moved the bones before the skin is bound: the engine binds the ART (to the pose it has now), and the layer has no skin
    // that bind_pending_skins could bind to it.
    w.get<Transform>(r.head)->rotation.z = 80.0f;
    bind_pending_skins(w);
    REQUIRE(skin_is_bound(w, r.headArt));
    CHECK_FALSE(w.has<SpriteSkin>(hair));
    step(w);
    REQUIRE(w.has<SpriteSkin>(hair));
    CHECK(w.get<SpriteSkin>(hair)->bindPose == w.get<SpriteSkin>(r.headArt)->bindPose);
    CHECK(w.get<SpriteSkin>(hair)->bindPose.size() == 12);
}

TEST_CASE("character appearance rig: the layers are made in the order of the hierarchy, and an art is hidden only "
          "while its bone has a layer") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    step(w);
    // The torso comes before the head in the prefab (alphabetically the head would): its layer is the older entity.
    CHECK(proxy(w, r.torso, "torso_art_body").index < proxy(w, r.head, "head_art_hair").index);
    // A bone the kit has no picture for keeps its art drawn.
    w.get<CharacterAppearance>(r.root)->items = Json::parse(R"({"hair":""})");
    step(w);
    CHECK_FALSE(character_rig_hidden(w, r.headArt));
    CHECK(character_rig_hidden(w, r.torsoArt));
}

TEST_CASE("character appearance rig: a rig that lacks a bone is looked at again when its entities change or every 60 "
          "frames, not in every frame") {
    RigProject p;
    World w;
    const RigEntities r =
        make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"), Json::object(), "rig.kit.json", false);
    look(w);
    const CharacterAppearanceRuntime& rt = *w.get<CharacterAppearance>(r.root)->rt;
    REQUIRE(rt.rigRetry);
    CHECK(rt.rigRetryFrames == 0);
    for (int i = 1; i <= 5; ++i) {
        look(w);
        CHECK(rt.rigRetryFrames == i);  // nothing was rebuilt: the counter was not reset
    }
    CHECK(rt.warned.size() == 1);
    for (int i = 0; i < 60; ++i) look(w);
    CHECK(rt.rigRetryFrames ==
          5);  // 65 passes in all: looked at again at the 60th (the counter began again), 5 passes ago
    CHECK(rt.warned.size() == 1);  // and said once
    const std::size_t seen = rt.rigSeen;
    add_bone(w, r.torso, "hero_head", "head", {0, 2, 0}, 0, 2);
    // The entities are counted only every 8th pass: the new bone is found within 8 passes (the counter is at 5, so on the 3rd), not in the
    // next one.
    look(w);
    CHECK(rt.rigRetryFrames == 6);
    CHECK(rt.rigSeen == seen);
    CHECK(rt.rigRetry);
    look(w);
    CHECK(rt.rigSeen == seen);
    look(w);  // pass 8 since the rig was looked at: the count differs
    CHECK(rt.rigSeen > seen);
    CHECK(rt.rigRetryFrames == 0);
    CHECK_FALSE(rt.rigRetry);
}

TEST_CASE("character appearance rig: the mode changes with the kit file, in both directions") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    // The root also has the frames' driver (Sprite and animator) for the frames kit.
    Sprite& s = w.add<Sprite>(r.root);
    s.texture = "body.png";
    w.add<SpriteAnimator>(r.root).clip = "walk";
    CharacterAppearance& c = *w.get<CharacterAppearance>(r.root);
    step(w);
    REQUIRE(proxies(w, r.head) == std::vector<std::string>{"head_art_hair"});
    REQUIRE(character_rig_hidden(w, r.headArt));
    c.kit = "hero.kit.json";  // a frames kit
    c.items = Json::parse(R"({"hair":"hair_long"})");
    step(w);
    CHECK(proxies(w, r.head).empty());
    CHECK(proxies(w, r.torso).empty());
    CHECK_FALSE(character_rig_hidden(w, r.headArt));
    CHECK(character_appearance_store(w).rigMarks.empty());
    CHECK(c.rt->rigLayers.empty());
    CHECK(c.rt->dressed);
    CHECK(layer(w, r.root, "hair") != kNullEntity);
    c.kit = "rig.kit.json";
    c.items = Json::parse(R"({"hair":"hair_a"})");
    step(w);
    CHECK(c.rt->layers.empty());
    CHECK_FALSE(c.rt->dressed);
    CHECK(layer(w, r.root, "hair").is_null());
    CHECK(proxies(w, r.head) == std::vector<std::string>{"head_art_hair"});
    CHECK(character_rig_hidden(w, r.headArt));
}

TEST_CASE("character appearance rig: a kit that changes on disk (another part picture, another ramp) is read again") {
    RigProject p;
    World w;
    FakeHost host;
    CharacterAppearanceCache cache(&host);
    const RigEntities r =
        make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"), Json::parse(R"({"hair":"brown"})"));
    step(w, &cache);
    const Entity hair = proxy(w, r.head, "head_art_hair");
    REQUIRE_FALSE(hair.is_null());
    REQUIRE(host.made.size() == 1);
    look(w, &cache);  // nothing changed: nothing is made again
    CHECK(host.made.size() == 1);
    CHECK(proxy(w, r.head, "head_art_hair") == hair);
    // The same ramp name with other colours.
    std::string kit = kRigKit;
    kit.replace(kit.find("#102030"), 7, "#ff0000");
    REQUIRE(fs::write_text("rig.kit.json", kit).ok());
    bump(p, "rig.kit.json", 10);
    look(w, &cache);
    REQUIRE(host.made.size() == 2);
    CHECK(host.made[1].rgba[1 * 4] == 0xff);
    CHECK(proxy(w, r.head, "head_art_hair") == hair);
    CHECK(character_texture_source(w, w.get<Sprite>(hair)->texture) == "p_hair_a.png");
    // The part names another picture.
    kit = kRigKit;
    kit.replace(kit.find("p_hair_a.png"), 12, "p_hair_b.png");
    REQUIRE(fs::write_text("rig.kit.json", kit).ok());
    bump(p, "rig.kit.json", 20);
    look(w, &cache);
    CHECK(proxy(w, r.head, "head_art_hair") == hair);
    CHECK(character_texture_source(w, w.get<Sprite>(hair)->texture) == "p_hair_b.png");
    CHECK(w.get<CharacterAppearance>(r.root)->rt->rigLayers.size() == 2);
    // Without a ramp the picture itself.
    w.get<CharacterAppearance>(r.root)->ramps = Json::object();
    step(w, &cache);
    CHECK(w.get<Sprite>(hair)->texture == "p_hair_b.png");
}

TEST_CASE(
    "character appearance rig: clearing the world with live layers, or destroying the owner, leaves nothing marked") {
    RigProject p;
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a"})"));
    step(w);
    REQUIRE(character_appearance_store(w).rigMarks.size() == 4);
    w.clear();
    CHECK(character_appearance_store(w).rigMarks.empty());
    CHECK(character_appearance_store(w).all.empty());
    // Entities that take the freed indices are neither layers nor hidden arts.
    std::vector<Entity> fresh;
    for (int i = 0; i < 12; ++i) {
        const Entity e = w.create("e" + std::to_string(i), "e" + std::to_string(i));
        w.add<Sprite>(e);
        fresh.push_back(e);
    }
    for (Entity e : fresh) {
        CHECK_FALSE(character_rig_hidden(w, e));
        CHECK(character_rig_block(w, e) == 0);
    }
    step(w);
    CHECK(character_appearance_store(w).rigMarks.empty());

    // Destroying the owner takes its layers and its marks with it.
    const RigEntities q = make_rig(w, "other", {}, Json::parse(R"({"hair":"hair_a"})"));
    step(w);
    REQUIRE(character_appearance_store(w).rigMarks.size() == 4);
    w.destroy(q.root);
    w.flush();
    step(w);
    CHECK(character_appearance_store(w).rigMarks.empty());
    CHECK(character_appearance_store(w).all.empty());
    (void)r;
}

// ---- the order of the layers, and the skin copy (M106.4-5 POLISH-2a) ---------------------------------------------------------------------

namespace {

// Two parts on the head: hair (order 3) and a cap (order 4, hides nothing), and a body on the torso.
const char* kMidKit = R"({
  "format": "factoria.kit/1", "mode": "rig", "rig": "prefabs/rig.prefab.json",
  "slots": [
    {"id": "body", "order": 0, "required": true},
    {"id": "hair", "order": 3},
    {"id": "cap", "order": 4}
  ],
  "items": [
    {"id": "body_base", "slot": "body", "parts": {"torso": "p_torso.png"}},
    {"id": "hair_a", "slot": "hair", "parts": {"head": "p_hair_a.png"}},
    {"id": "cap_a", "slot": "cap", "parts": {"head": "p_helmet.png"}}
  ]})";

}  // namespace

TEST_CASE("character appearance rig: a slot put in the middle of the range takes its place in the draw order and the "
          "others keep "
          "theirs") {
    RigProject p;
    REQUIRE(fs::write_text("mid.kit.json", kMidKit).ok());
    World w;
    const RigEntities r = make_rig(w, "hero", {}, Json::parse(R"({"cap":"cap_a"})"), Json::object(), "mid.kit.json");
    step(w);
    const Entity cap = proxy(w, r.head, "head_art_cap");
    const Entity body = proxy(w, r.torso, "torso_art_body");
    REQUIRE_FALSE(cap.is_null());
    REQUIRE_FALSE(body.is_null());
    const std::uint64_t bodyBlock = character_rig_block(w, body), capBlock = character_rig_block(w, cap);
    CHECK(bodyBlock != 0);
    CHECK(bodyBlock < capBlock);
    // The hair (order 3) goes between the body (0) and the cap (4): the cap's rank moves up, the layers that were there stay the same
    // entities.
    w.get<CharacterAppearance>(r.root)->items = Json::parse(R"({"cap":"cap_a","hair":"hair_a"})");
    step(w);
    const Entity hair = proxy(w, r.head, "head_art_hair");
    REQUIRE_FALSE(hair.is_null());
    CHECK(proxy(w, r.head, "head_art_cap") == cap);
    CHECK(proxy(w, r.torso, "torso_art_body") == body);
    const std::uint64_t hairBlock = character_rig_block(w, hair);
    CHECK(character_rig_block(w, body) == bodyBlock);
    CHECK(character_rig_block(w, body) < hairBlock);
    CHECK(hairBlock < character_rig_block(w, cap));
    CHECK(character_rig_block(w, cap) > capBlock);  // the cap is now the third layer
    // Taking it out again puts the cap back where it was.
    w.get<CharacterAppearance>(r.root)->items = Json::parse(R"({"cap":"cap_a"})");
    step(w);
    CHECK(character_rig_block(w, cap) == capBlock);
}

TEST_CASE("character appearance rig: the layers of one art copy its skin when it changes, and say a bone that does not "
          "resolve once "
          "per art") {
    RigProject p;
    REQUIRE(fs::write_text("mid.kit.json", kMidKit).ok());
    World w;
    const RigEntities r =
        make_rig(w, "hero", {}, Json::parse(R"({"hair":"hair_a","cap":"cap_a"})"), Json::object(), "mid.kit.json");
    skin_art(w, r.headArt, false);
    bind_pending_skins(w);
    step(w);
    const Entity hair = proxy(w, r.head, "head_art_hair"), cap = proxy(w, r.head, "head_art_cap");
    REQUIRE(w.has<SpriteSkin>(hair));
    REQUIRE(w.has<SpriteSkin>(cap));
    const CharacterAppearanceRuntime& rt = *w.get<CharacterAppearance>(r.root)->rt;
    std::uint64_t sigs = 0;
    for (const CharacterLayerState& l : rt.rigLayers)
        if (l.entity == hair || l.entity == cap) {
            CHECK(l.hasSkin);
            sigs += l.skinSig != 0 ? 1 : 0;
        }
    CHECK(sigs == 2);
    // The art's skin changes (other weights, an outline): both layers follow.
    SpriteSkin* as = w.get<SpriteSkin>(r.headArt);
    as->outlineDetail = 12;
    as->weights = Json::parse("[[0,1],[1,1]]");
    step(w);
    for (Entity l : {hair, cap}) {
        CHECK(w.get<SpriteSkin>(l)->outlineDetail == 12);
        CHECK(w.get<SpriteSkin>(l)->weights == as->weights);
    }
    // One layer that said "my bones do not resolve" (the renderer sets it while it draws): the art and the other layer know it, so
    // it is not said again.
    CHECK_FALSE(w.get<SpriteSkin>(cap)->warned);
    w.get<SpriteSkin>(hair)->warned = true;
    step(w);
    CHECK(w.get<SpriteSkin>(r.headArt)->warned);
    CHECK(w.get<SpriteSkin>(cap)->warned);
    // Two weights swapped (round numbers differ only in their top bits): the signature still changes, the layers follow, and the
    // changed skin may warn again.
    as = w.get<SpriteSkin>(r.headArt);
    as->weights = Json::parse("[[0,0.5],[1,1.0],[0,1.0],[1,0.5]]");
    step(w);
    as = w.get<SpriteSkin>(r.headArt);
    as->weights = Json::parse("[[0,1.0],[1,0.5],[0,0.5],[1,1.0]]");
    step(w);
    for (Entity l : {hair, cap}) {
        CHECK(w.get<SpriteSkin>(l)->weights == w.get<SpriteSkin>(r.headArt)->weights);
        CHECK_FALSE(w.get<SpriteSkin>(l)->warned);
    }
    CHECK_FALSE(w.get<SpriteSkin>(r.headArt)->warned);
    // A bind pose that is not finite is not bound: the layers lose the skin, as with skin_is_bound.
    w.get<SpriteSkin>(r.headArt)->bindPose[0] = std::numeric_limits<float>::quiet_NaN();
    REQUIRE_FALSE(skin_is_bound(w, r.headArt));
    step(w);
    CHECK_FALSE(w.has<SpriteSkin>(hair));
    CHECK_FALSE(w.has<SpriteSkin>(cap));
}
