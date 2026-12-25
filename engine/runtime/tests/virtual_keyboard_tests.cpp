// The engine's virtual keyboard (docs/UI_WORLD.md): the two hands of a headset, the pad and the mouse type into a
// TextField with it.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/scene/virtual_keyboard.h"
#include "fa/scene/world_canvas.h"
#include "fa/ui/ui.h"
#include "xr_interaction_room.h"

using namespace xrtest;

namespace {

std::string field_on_panel(const std::string& keyboard = "") {
    return R"({"id":"sign","components":{"Transform":{"position":[0,1.3,-0.6]},"WorldCanvas":{"size":[0.4,0.1]}},
        "children":[{"id":"name","components":{"TextField":{"anchor":[0.5,0.5],"size":[360,60],"keyboard":")" +
           keyboard + R"("}}}]})";
}

Entity key_named(World& w, const std::string& token) {
    for (Entity e : w.entities())
        if (!w.pending_destroy(e) && w.info(e).name == "vk:" + token) return e;
    return kNullEntity;
}

// The centre of a widget on a canvas, `out` metres in front of the surface.
Vec3 over(World& w, Entity e, float out) {
    const Entity canvas = canvas_of(w, e);
    REQUIRE(canvas != kNullEntity);
    const Vec2 design = canvas_pixels(*w.get<WorldCanvas>(canvas));
    const std::optional<Rect> r = ui_rect(w, e, design);
    REQUIRE(r);
    const std::optional<Vec3> p = canvas_world_point(w, canvas, {r->x + r->w * 0.5f, r->y + r->h * 0.5f});
    REQUIRE(p);
    return *p + normalize(w.world_matrix(canvas).transform_dir({0, 0, 1})) * out;
}

// A finger goes in through a widget and comes out again. A controller's finger is where it points from, and its hand
// pose is what xr.simulate moves.
void tap(Room& room, const std::string& side, Entity e) {
    REQUIRE(e != kNullEntity);
    const Vec3 front = over(room.world(), e, 0.04f), through = over(room.world(), e, -0.008f);
    room.move(side, front, 3, "", 1);
    room.move(side, through, 3, "", 1);
    room.move(side, front, 3, "", 2);
}

std::string typed(Room& room, const char* id = "name") { return room.get<TextField>(id).text; }

Entity the_keyboard(World& w) {
    for (Entity e : w.entities())
        if (!w.pending_destroy(e) && w.has<VirtualKeyboard>(e)) return e;
    return kNullEntity;
}

struct Flat {
    stdfs::path dir = fs::make_temp_dir("fa_virtual_keyboard_test").value();
    Engine engine;
    explicit Flat(const std::string& mode, const std::string& field = "", bool focused = false) {
        stdfs::create_directories(dir / "keyboards");
        put("factoria.json", R"({"format":"factoria.project/1","name":"Keys","id":"com.example.keys",
              "mainScene":"main.scene.json","display":{"width":1280,"height":720},"ui":{"virtualKeyboard":")" +
                                 mode + R"("}})");
        put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
            {"id":"name","components":{"TextField":{"anchor":[0.5,0.8],"keyboard":")" +
                                   field + R"(","autoFocus":)" + (focused ? "true" : "false") + R"(}}},
            {"id":"other","components":{"Button":{"anchor":[0.1,0.9],"text":"Other"}}}]})");
    }
    void start() {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
        frames(2);
    }
    ~Flat() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    void frames(int count) {
        for (int i = 0; i < count; ++i) engine.frame(kDt);
    }
    void call(const char* command, const std::string& args) {
        auto r = engine.commands().call(command, Json::parse(args));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    void click(const std::string& id) {
        call("game.click", R"({"id":")" + id + R"("})");
        frames(1);
    }
    void pad(const char* button) {
        call("game.input", R"({"gamepad":{"buttons":{")" + std::string(button) + R"(":true}}})");
        frames(2);
        call("game.input", R"({"gamepad":{"buttons":{")" + std::string(button) + R"(":false}}})");
        frames(2);
    }
    World& world() { return engine.world(); }
    std::string text() { return world().get<TextField>(world().find("name"))->text; }
    std::string key_text(const std::string& token) {
        const Entity e = key_named(world(), token);
        REQUIRE(e != kNullEntity);
        return world().get<Button>(e)->text;
    }
};

}  // namespace

TEST_CASE("virtual keyboard: two hands type on it by touching it, in the world") {
    Room room(field_on_panel());
    room.hands(R"({"right":{"position":[0.2,1.3,-0.4]},"left":{"position":[-0.2,1.3,-0.4]}})");
    room.frames(2);
    CHECK(the_keyboard(room.world()) == kNullEntity);
    tap(room, "right", room.find("name"));
    const Entity keyboard = the_keyboard(room.world());
    REQUIRE(keyboard != kNullEntity);
    CHECK(room.world().has<WorldCanvas>(keyboard));
    CHECK(room.world().world_position(keyboard).y < 1.55f);
    tap(room, "left", key_named(room.world(), "{shift}"));
    tap(room, "left", key_named(room.world(), "h"));
    tap(room, "right", key_named(room.world(), "i"));
    CHECK(typed(room) == "Hi");
    tap(room, "right", key_named(room.world(), "{backspace}"));
    CHECK(typed(room) == "H");
    tap(room, "left", key_named(room.world(), "{done}"));
    CHECK(the_keyboard(room.world()) == kNullEntity);
    CHECK(room.engine.ui()->focused() == room.find("name"));
    room.frames(4);
    CHECK(the_keyboard(room.world()) == kNullEntity);  // closing it does not open it again
}

TEST_CASE("virtual keyboard: a ray types too, and a recording of it replays to the same state") {
    Json recorded;
    std::string played;
    int count = 0;
    // The hand stands back and points: the aim of a controller is its pose, forward along -Z.
    const auto click = [](Room& room, Entity e) {
        REQUIRE(e != kNullEntity);
        const Vec3 at = over(room.world(), e, 0.0f) + Vec3{0, 0, 0.3f};
        room.move("right", at, 3, R"("trigger":0)", 1);
        room.move("right", at, 2, R"("trigger":1)", 1);
        room.move("right", at, 2, R"("trigger":0)", 2);
    };
    {
        Room room(field_on_panel("numeric"));
        const std::uint64_t first = room.engine.frame_index();
        room.engine.start_input_recording();
        click(room, room.find("name"));
        click(room, key_named(room.world(), "4"));
        click(room, key_named(room.world(), "2"));
        CHECK(typed(room) == "42");
        CHECK(key_named(room.world(), "q") == kNullEntity);
        count = static_cast<int>(room.engine.frame_index() - first);
        played = room.hash();
        recorded = room.engine.stop_input_recording();
    }
    Room room(field_on_panel("numeric"));
    const Json& entries = recorded.at("frames");
    std::vector<std::string> problems;
    for (int i = 0; i < count; ++i) {
        const std::string key = std::to_string(i);
        if (entries.contains(key)) room.engine.apply_input_entry(entries.at(key), problems, i);
        room.frames(1);
    }
    CHECK(problems.empty());
    CHECK(typed(room) == "42");
    CHECK(room.hash() == played);
}

TEST_CASE("virtual keyboard: the mouse types on the flat one; layouts, accents and Backspace held") {
    Flat flat("always");
    flat.put("factoria.json", R"({"format":"factoria.project/1","name":"Keys","id":"com.example.keys",
          "mainScene":"main.scene.json","display":{"width":1280,"height":720},"ui":{"virtualKeyboard":"always"},
          "localization":{"defaultLanguage":"es"}})");
    flat.start();
    flat.click("name");
    const Entity keyboard = the_keyboard(flat.world());
    REQUIRE(keyboard != kNullEntity);
    CHECK_FALSE(flat.world().has<WorldCanvas>(keyboard));
    CHECK(flat.world().info(keyboard).scriptSpawned);
    // The whole of it is on the screen, at the foot of it.
    const Vec2 screen{1280, 720};
    int keys = 0;
    for (Entity e : flat.world().entities()) {
        if (!flat.world().info(e).name.starts_with("vk:")) continue;
        const std::optional<Rect> r = ui_rect(flat.world(), e, screen);
        REQUIRE(r);
        CHECK(r->x >= 0.0f);
        CHECK(r->y >= screen.y * 0.4f);
        CHECK(r->x + r->w <= screen.x);
        CHECK(r->y + r->h <= screen.y);
        ++keys;
    }
    CHECK(keys > 30);
    flat.click("vk:{shift}");
    CHECK(flat.key_text("a") == "A");
    flat.click("vk:ñ");
    CHECK(flat.text() == "Ñ");
    CHECK(flat.key_text("a") == "a");  // one capital, then small letters again
    // Held, a letter shows its accents instead of typing.
    flat.call("game.click", R"({"id":"vk:a","hold":40})");
    flat.frames(1);
    CHECK(flat.text() == "Ñ");
    flat.click("vk:á");
    CHECK(flat.text() == "Ñá");
    CHECK(key_named(flat.world(), "á") == kNullEntity);  // the accents are gone
    flat.click("vk:{left}");
    flat.click("vk:x");
    CHECK(flat.text() == "Ñxá");
    flat.click("vk:{right}");
    flat.call("game.click", R"({"id":"vk:{backspace}","hold":60})");  // repeats while held
    CHECK(flat.text().empty());
    flat.click("vk:{symbols}");
    CHECK(key_named(flat.world(), "a") == kNullEntity);
    flat.click("vk:7");
    CHECK(flat.text() == "7");
    flat.click("vk:{close}");
    CHECK(the_keyboard(flat.world()) == kNullEntity);
    CHECK(flat.engine.ui()->focused() == flat.world().find("name"));
    flat.click("name");  // asked for again
    CHECK(the_keyboard(flat.world()) != kNullEntity);
    flat.click("other");
    CHECK(the_keyboard(flat.world()) == kNullEntity);
}

TEST_CASE("virtual keyboard: a pad walks it, B closes it, and a mouse gets it out of the way") {
    Flat flat("gamepad", "email", true);
    flat.start();
    CHECK(the_keyboard(flat.world()) == kNullEntity);  // the field has the focus, but no pad asked yet
    flat.pad("A");
    const Entity keyboard = the_keyboard(flat.world());
    REQUIRE(keyboard != kNullEntity);
    const Entity first = flat.engine.ui()->focused();
    CHECK(flat.world().info(first).name.starts_with("vk:"));
    CHECK(key_named(flat.world(), "@") != kNullEntity);
    flat.pad("A");
    CHECK(flat.text() == flat.world().info(first).name.substr(3));
    flat.pad("DpadRight");
    CHECK(flat.engine.ui()->focused() != first);
    flat.pad("B");
    CHECK(the_keyboard(flat.world()) == kNullEntity);
    CHECK(flat.engine.ui()->focused() == flat.world().find("name"));
    flat.pad("A");
    CHECK(the_keyboard(flat.world()) != kNullEntity);
    flat.click("other");
    CHECK(the_keyboard(flat.world()) == kNullEntity);
}

TEST_CASE("virtual keyboard: the keys work when the field is in a modal dialog, by mouse and by pad") {
    // The dialog stands above the keyboard's own layer (900) in the second run.
    for (const int layer : {200, 950}) {
        for (const bool pad : {false, true}) {
            CAPTURE(layer);
            CAPTURE(pad);
            Flat flat(pad ? "gamepad" : "always", "", pad);
            flat.put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
                {"id":"dialog","components":{"Panel":{"modal":true,"anchor":[0.5,0.2],"size":[500,160],"layer":)" +
                                            std::to_string(layer) + R"(,"layout":"column"}},"children":[
                    {"id":"name","components":{"TextField":{"layer":)" +
                                            std::to_string(layer + 1) + R"(,"autoFocus":)" + (pad ? "true" : "false") +
                                            R"(}}}]}]})");
            flat.start();
            if (pad) {
                flat.pad("A");
                flat.pad("A");  // the first key has the focus
                const Entity first = flat.engine.ui()->focused();
                REQUIRE(flat.world().info(first).name.starts_with("vk:"));
                CHECK(flat.text() == flat.world().info(first).name.substr(3));
                flat.pad("DpadRight");
                CHECK(flat.engine.ui()->focused() != first);
                flat.pad("B");
                CHECK(the_keyboard(flat.world()) == kNullEntity);
                CHECK(flat.engine.ui()->focused() == flat.world().find("name"));
            } else {
                flat.click("name");
                REQUIRE(the_keyboard(flat.world()) != kNullEntity);
                flat.click("vk:h");
                flat.click("vk:i");
                CHECK(flat.text() == "hi");
                CHECK(flat.engine.ui()->focused() == flat.world().find("name"));
            }
        }
    }
}

TEST_CASE("virtual keyboard: hands type into a field of a modal dialog") {
    Room room(
        R"({"id":"dialog","components":{"Panel":{"modal":true,"anchor":[0.5,0.2],"size":[500,160],"layout":"column"}},
        "children":[{"id":"name","components":{"TextField":{"autoFocus":true}}}]})");
    room.hands(R"({"right":{"position":[0.2,1.3,-0.4]},"left":{"position":[-0.2,1.3,-0.4]}})");
    room.frames(4);
    REQUIRE(the_keyboard(room.world()) != kNullEntity);
    tap(room, "left", key_named(room.world(), "h"));
    tap(room, "right", key_named(room.world(), "i"));
    CHECK(typed(room) == "hi");
}

TEST_CASE("virtual keyboard: a headset's own keyboard comes up where no keyboard of the game serves the field") {
    // A headset: the game's keyboard by default, the headset's own with the engine's off.
    for (const bool off : {false, true}) {
        CAPTURE(off);
        Room room(field_on_panel(), kPlayer, {}, true, off ? R"(,"ui":{"virtualKeyboard":"off"})" : "");
        room.hands(R"({"right":{"position":[0.2,1.3,-0.4]},"left":{"position":[-0.2,1.3,-0.4]}})");
        room.frames(2);
        tap(room, "right", room.find("name"));
        CHECK(room.engine.ui()->focused() == room.find("name"));
        CHECK(room.engine.input().keyboard_shown() == off);
        CHECK((the_keyboard(room.world()) == kNullEntity) == off);
    }
}

TEST_CASE("virtual keyboard: a platform's keyboard for pad players is not asked while the game's one serves") {
    for (const bool always : {false, true}) {
        CAPTURE(always);
        Flat flat(always ? "always" : "off", "", true);
        flat.start();
        int asked = 0;
        flat.engine.ui()->set_text_input_handler([&asked](const TextInputRequest&) {
            ++asked;
            return true;
        });
        flat.pad("A");
        CHECK(asked == (always ? 0 : 1));
    }
}

TEST_CASE("virtual keyboard: a pad holds A on a key for its accents, and Backspace repeats") {
    Flat flat("gamepad", "es", true);
    flat.start();
    flat.pad("A");
    REQUIRE(the_keyboard(flat.world()) != kNullEntity);
    const auto hold = [&](const std::string& token, int frames) {
        const Entity key = key_named(flat.world(), token);
        REQUIRE(key != kNullEntity);
        flat.engine.ui()->set_focus(flat.world(), key);
        flat.call("game.input", R"({"gamepad":{"buttons":{"A":true}}})");
        flat.frames(frames);
    };
    const auto release = [&] {
        flat.call("game.input", R"({"gamepad":{"buttons":{"A":false}}})");
        flat.frames(2);
    };
    hold("a", 2);
    CHECK(flat.text().empty());  // typed when let go, as under a pointer
    CHECK(flat.world().get<Button>(key_named(flat.world(), "a"))->pressed);
    release();
    CHECK(flat.text() == "a");
    hold("a", 40);
    CHECK(key_named(flat.world(), "á") != kNullEntity);
    release();
    CHECK(flat.text() == "a");  // the hold showed the accents instead
    hold("á", 2);
    release();
    CHECK(flat.text() == "aá");
    hold("{backspace}", 60);
    CHECK(flat.text().empty());  // repeats while held
    release();
    // Moving on while A is down types nothing.
    hold("q", 2);
    flat.pad("DpadRight");
    release();
    CHECK(flat.text().empty());
}

TEST_CASE("virtual keyboard: the one open for the mouse is modal when a pad takes it to another field") {
    Flat flat("always");
    flat.put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"name","components":{"TextField":{"anchor":[0.3,0.8]}}},
        {"id":"second","components":{"TextField":{"anchor":[0.7,0.8]}}}]})");
    flat.start();
    flat.click("name");
    const Entity keyboard = the_keyboard(flat.world());
    REQUIRE(keyboard != kNullEntity);
    CHECK_FALSE(flat.world().get<Panel>(keyboard)->modal);
    flat.pad("Y");
    flat.engine.ui()->set_focus(flat.world(), flat.world().find("second"));
    flat.frames(2);
    REQUIRE(the_keyboard(flat.world()) == keyboard);
    CHECK(flat.world().get<VirtualKeyboard>(keyboard)->target == "second");
    CHECK(flat.world().get<Panel>(keyboard)->modal);
}

TEST_CASE("virtual keyboard: a layout name that no file has and a broken file are each said once") {
    clear_recent_logs();
    const auto said = [](const std::string& needle) {
        int count = 0;
        for (const LogEntry& entry : recent_logs(4096, LogLevel::Warn))
            count += entry.message.find(needle) != std::string::npos ? 1 : 0;
        return count;
    };
    Flat flat("always", "numric", false);
    flat.put("keyboards/es.json", "{\"rows\": [[\"q\"],\n [\"w\", 5]]}");
    flat.put("keyboards/broken.json", "{\"rows\": [[\"q\"],\n ]}");
    flat.start();
    for (int i = 0; i < 2; ++i) {
        flat.click("name");
        flat.click("vk:{done}");
        flat.click("other");
    }
    CHECK(said("TextField 'name' keyboard: there is no keyboard layout 'numric'. Did you mean 'numeric'?") == 1);
    flat.world().get<TextField>(flat.world().find("name"))->keyboard = "es";
    for (int i = 0; i < 2; ++i) {
        flat.click("name");
        CHECK(key_named(flat.world(), "q") != kNullEntity);
        flat.click("vk:{done}");
        flat.click("other");
    }
    CHECK(said("keyboards/es.json: /rows/1/1: a key is a string of 1 to 32 bytes") == 1);
    CHECK(said("The engine's own 'es' is used.") == 1);
    flat.world().get<TextField>(flat.world().find("name"))->keyboard = "broken";
    for (int i = 0; i < 2; ++i) {
        flat.click("name");
        flat.click("vk:{done}");
        flat.click("other");
    }
    CHECK(said("keyboards/broken.json: not valid JSON") == 1);
    CHECK(said("line 2") == 1);
    CHECK(said("Another layout is used.") == 1);
    CHECK(said("there is no keyboard layout 'broken'") == 0);
}

TEST_CASE("virtual keyboard: a project adds a layout, a bad one falls back, and \"off\" opens none") {
    {
        Flat flat("always", "codes");
        flat.put("keyboards/codes.json", R"({"rows":[["A1","B2"],["{done}"]],"labels":{"{done}":"Send"}})");
        flat.start();
        flat.click("name");
        flat.click("vk:A1");
        CHECK(flat.text() == "A1");
        CHECK(flat.key_text("{done}") == "Send");
    }
    {
        Flat flat("always", "codes");
        flat.put("keyboards/codes.json", R"({"rows":[[1,2]]})");
        flat.start();
        flat.click("name");
        CHECK(key_named(flat.world(), "q") != kNullEntity);
    }
    Flat flat("off");
    flat.start();
    flat.click("name");
    CHECK(the_keyboard(flat.world()) == kNullEntity);
}

TEST_CASE("virtual keyboard: every built-in layout is one the keyboard reads") {
    for (const char* name : {"en", "es", "fr", "de", "pt", "it", "email", "numeric", "symbols"}) {
        CAPTURE(name);
        Flat flat("always", name);
        flat.start();
        flat.click("name");
        std::size_t keys = 0;
        for (Entity e : flat.world().entities())
            if (flat.world().info(e).name.starts_with("vk:")) ++keys;
        CHECK(keys >= 12);
    }
}
