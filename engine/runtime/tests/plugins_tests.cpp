// Native plugins (fa/runtime/plugins.h) through the static registration path: the same FaPluginApi a DLL gets, without a
// library to build. tools/cli/tests/plugin_test.py loads a real one (factoria run, export, the exported game).
#include <algorithm>
#include <doctest.h>

#include <cstdint>
#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/input.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/plugins.h"
#include "fa/scene/components.h"
#include "fa/ui/ui.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const FaPluginApi* g_api = nullptr;
int g_inits = 0;

void probe_add(FaCall* call, const char* args, void*) {
    double a = 0, b = 0;
    if (std::sscanf(args, " [ %lf , %lf", &a, &b) != 2)
        return g_api->fail(call, "add(a, b) takes two numbers", "plugins.probe.add(1, 2)");
    char out[64];
    std::snprintf(out, sizeof out, "%.17g", a + b);
    g_api->reply(call, out);
}

void probe_info(FaCall* call, const char* args, void*) {
    g_api->reply(call, (std::string("{\"platform\":\"") + g_api->platform + "\",\"args\":" + args + "}").c_str());
}

void probe_bad_json(FaCall* call, const char*, void*) { g_api->reply(call, "not json"); }

FA_PLUGIN_INIT(probe) {
    g_api = api;
    ++g_inits;
    FaFunctionDesc add = {"add", "add(a, b): the sum of two numbers.", probe_add, nullptr};
    FaFunctionDesc bad = {"badJson", "Answers with text that is not JSON.", probe_bad_json, nullptr};
    FaCommandDesc info = {"probe.info",
                          "Describe the probe plugin.",
                          "Returns {platform, args}.",
                          R"({"type":"object","properties":{"n":{"type":"integer","default":7}}})",
                          1,
                          probe_info,
                          nullptr};
    // Refused registrations: the plugin goes on, without them.
    FaCommandDesc wrongPrefix = {"other.info", "Not this plugin's.", nullptr, nullptr, 1, probe_info, nullptr};
    FaCommandDesc noSummary = {"probe.quiet", nullptr, nullptr, nullptr, 1, probe_info, nullptr};
    FaFunctionDesc noDoc = {"undocumented", nullptr, probe_add, nullptr};
    CHECK(api->version == FA_PLUGIN_API_VERSION);
    CHECK(std::string(api->plugin) == "probe");
    CHECK(api->add_function(api, &add) == 0);
    CHECK(api->add_function(api, &bad) == 0);
    CHECK(api->add_command(api, &info) == 0);
    CHECK(api->add_command(api, &wrongPrefix) != 0);
    CHECK(api->add_command(api, &noSummary) != 0);
    CHECK(api->add_function(api, &noDoc) != 0);
    // Capabilities (version 5): declared after add_command; an unknown name or command is refused.
    FaCommandDesc fetch = {"probe.fetch", "Fetch a page.", nullptr, nullptr, 0, probe_info, nullptr};
    CHECK(api->add_command(api, &fetch) == 0);
    CHECK(api->set_command_capabilities(api, "probe.fetch", R"(["read","network"])") == 0);
    CHECK(api->set_command_capabilities(api, "probe.fetch", R"(["read","netwrok"])") != 0);
    CHECK(api->set_command_capabilities(api, "probe.nothing", R"(["read"])") != 0);
    CHECK(api->set_command_capabilities(api, "probe.fetch", "[]") !=
          0);                                  // a command needs at least read; it keeps {read, network}
    CHECK(api->add_function(api, &add) != 0);  // twice
    api->log(api, 1, "probe ready");
    return 0;
}

int failing_init(const FaPluginApi* api) {
    api->log(api, 3, "no license file");
    return 2;
}

struct Game {
    stdfs::path dir;
    // `extra`: more keys of factoria.json, each starting with a comma (`,"export":{...}`).
    explicit Game(const std::string& plugins, const std::string& entities = "", const std::string& extra = "") {
        dir = fs::make_temp_dir("fa_plugins_test").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json")
            << R"({"format":"factoria.project/1","name":"Plugins","plugins":)" << plugins << extra << "}";
        std::ofstream(dir / "scenes/main.scene.json")
            << R"({"format":"factoria.scene/1","entities":[)" << entities << "]}";
    }
    ~Game() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    EngineConfig cfg() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.projectTrusted = [] { return true; };  // the plugins below are the test's own: the gate has its own cases
        return c;
    }
    EngineConfig untrusted() const {
        EngineConfig c = cfg();
        c.projectTrusted = nullptr;
        return c;
    }
};

// A plugin of API 3 that shows a keyboard of its own for the TextFields a gamepad focuses.
struct KeyboardLog {
    std::vector<std::string> asked;  // "focused x y w h text maxLength" for each call
    bool take = true;
    const FaPluginApi* api = nullptr;
} g_keyboard;

int keyboard_handler(const FaTextInput* in, void*) {
    char line[256];
    std::snprintf(line, sizeof line, "%d %g %g %g %g %s %d", in->focused, in->x, in->y, in->width, in->height, in->text,
                  in->max_length);
    g_keyboard.asked.push_back(line);
    return g_keyboard.take ? 1 : 0;
}

int keyboard_init(const FaPluginApi* api) {
    g_keyboard.api = api;
    CHECK(api->version >= 3);
    CHECK(api->add_text_input(api, keyboard_handler, nullptr) == 0);
    CHECK(api->add_text_input(api, keyboard_handler, nullptr) != 0);  // one per plugin
    return 0;
}

// A plugin that never registers a handler, as one built against API 2 does.
int silent_init(const FaPluginApi* api) {
    api->submit_text(api, "nobody asked");  // no field waits for it: dropped
    return 0;
}

}  // namespace

TEST_CASE("plugins: a TextField a gamepad focuses is offered to the plugin's keyboard, and submit_text fills it") {
    fa_register_static_plugin("keyboard", keyboard_init);
    Game game(R"({"keyboard": {"path": "native/keyboard"}})",
              R"({"id":"name","components":{"TextField":{"size":[200,30],"text":"Ann","maxLength":6}}})");
    g_keyboard = KeyboardLog();
    Engine engine;
    std::string err;
    REQUIRE(engine.init(game.cfg(), nullptr, &err));
    Entity field = engine.world().find("name");
    REQUIRE(field != kNullEntity);
    auto text = [&] { return engine.world().get<TextField>(field)->text; };

    // A mouse or keyboard focus is not offered: the player has a keyboard.
    engine.input().set_last_device(InputDevice::Keyboard);
    REQUIRE(engine.ui()->set_focus(engine.world(), field));
    engine.step(2);
    CHECK(g_keyboard.asked.empty());
    CHECK_FALSE(engine.input().platform_keyboard());
    engine.ui()->set_focus(engine.world(), kNullEntity);
    engine.step(1);

    // A pad focus is: the rectangle in window pixels (a headless run has no window: design pixels), the text, the limit.
    engine.input().set_last_device(InputDevice::Gamepad);
    REQUIRE(engine.ui()->set_focus(engine.world(), field));
    engine.step(2);
    REQUIRE(g_keyboard.asked.size() == 1);
    CHECK(g_keyboard.asked[0].find("1 ") == 0);
    CHECK(g_keyboard.asked[0].find(" 200 30 Ann 6") != std::string::npos);
    CHECK(engine.input().platform_keyboard());

    // The keyboard hands text back from any thread; the field takes it on the next frame, cut to maxLength.
    g_keyboard.api->submit_text(g_keyboard.api, "Bartholomew");
    CHECK(text() == "Ann");
    engine.step(1);
    CHECK(text() == "Bartho");

    // The focus leaves: the plugin is told, and text that comes late goes nowhere.
    engine.ui()->set_focus(engine.world(), kNullEntity);
    engine.step(2);
    REQUIRE(g_keyboard.asked.size() == 2);
    CHECK(g_keyboard.asked[1].find("0 ") == 0);
    CHECK_FALSE(engine.input().platform_keyboard());
    g_keyboard.api->submit_text(g_keyboard.api, "late");
    engine.step(2);
    CHECK(text() == "Bartho");

    // A plugin that declines leaves the game's own keyboard to the field.
    g_keyboard.take = false;
    engine.ui()->set_focus(engine.world(), field);
    engine.step(2);
    CHECK_FALSE(engine.input().platform_keyboard());
    engine.shutdown();
}

TEST_CASE("plugins: a plugin without a text input handler sees no keyboard request") {
    fa_register_static_plugin("silent", silent_init);
    Game game(R"({"silent": {"path": "native/silent"}})",
              R"({"id":"name","components":{"TextField":{"size":[200,30],"text":"Ann"}}})");
    Engine engine;
    std::string err;
    REQUIRE(engine.init(game.cfg(), nullptr, &err));
    Entity field = engine.world().find("name");
    engine.input().set_last_device(InputDevice::Gamepad);
    REQUIRE(engine.ui()->set_focus(engine.world(), field));
    engine.step(3);
    CHECK_FALSE(engine.input().platform_keyboard());
    CHECK(engine.world().get<TextField>(field)->text == "Ann");
    engine.shutdown();
}

TEST_CASE("plugins: a plugin's functions and commands reach scripts and the command registry") {
    fa_register_static_plugin("probe", fa_plugin_init);  // FA_PLUGIN_INIT(probe) defines fa_plugin_init (not static)
    fa_register_static_plugin("broken", failing_init);
    const std::string other = std::string(runtime_platform()) == "android" ? "ios" : "android";
    Game game(
        R"({"probe": {"path": "native/probe"}, "broken": {"path": "native/broken"}, "missing": {"path": "nowhere"},
                  "elsewhere": {"path": "x", "platforms": [")" +
        other + R"("]}})");
    Engine engine;
    std::string err;
    REQUIRE(engine.init(game.cfg(), nullptr, &err));

    auto eval = [&](const char* code) { return engine.scripts().eval(code); };
    auto r = eval("plugins.probe.add(1, 2)");
    REQUIRE(r.ok());
    CHECK(r.value() == 3);

    // A failure is an exception with the plugin's message and hint.
    r = eval("plugins.probe.add('x')");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find(
              "plugins.probe.add failed: add(a, b) takes two numbers (hint: plugins.probe.add(1, 2))") !=
          std::string::npos);
    r = eval("plugins.probe.badJson()");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("not JSON") != std::string::npos);
    // An unknown function names the ones there are.
    r = eval("plugins.probe.ad(1, 2)");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("Did you mean 'add'?") != std::string::npos);

    // The command: schema defaults filled in, args passed through, the plugin name as category.
    CommandResult c = engine.commands().call("probe.info", Json::object());
    REQUIRE(c.ok);
    CHECK(c.result["platform"] == runtime_platform());
    CHECK(c.result["args"]["n"] == 7);
    CHECK(engine.commands().info("probe.info")->category == "probe");
    // Declared: probe.fetch needs network; probe.info declares nothing and has the set its read_only implies.
    const CommandInfo* fetch = engine.commands().info("probe.fetch");
    REQUIRE(fetch != nullptr);
    CHECK(fetch->capabilitiesDeclared);
    CHECK(fetch->capabilities == CapabilitySet{Capability::Read, Capability::Network});
    CHECK_FALSE(fetch->readOnly);
    CHECK_FALSE(engine.commands().info("probe.info")->capabilitiesDeclared);
    CHECK(engine.commands().info("probe.info")->capabilities == CapabilitySet{Capability::Read});
    CHECK_FALSE(engine.commands().has("other.info"));
    CHECK_FALSE(engine.commands().has("probe.quiet"));
    r = eval("fa.call('probe.info', {n: 3}).args.n");
    REQUIRE(r.ok());
    CHECK(r.value() == 3);

    // A plugin that did not load: the game runs, and using it says why.
    r = eval("plugins.missing.anything()");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("the native plugin 'missing' is not loaded") != std::string::npos);
    CHECK(r.error().message.find("not found") != std::string::npos);
    r = eval("plugins.broken.x");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("fa_plugin_init returned 2") != std::string::npos);
    // Not built for this platform: undefined, so scripts can test for it.
    r = eval("plugins.elsewhere === undefined && typeof plugins.probe.add");
    REQUIRE(r.ok());
    CHECK(r.value() == "function");

    // Typings and the API manifest carry the doc strings.
    const std::string dts = engine.scripts().typescript_declarations();
    CHECK(dts.find("export interface PluginsAPI") != std::string::npos);
    CHECK(dts.find("readonly probe: {") != std::string::npos);
    CHECK(dts.find("add(a, b): the sum of two numbers.") != std::string::npos);
    // A plugin that did not load is listed without its load error, which names this machine's folders.
    CHECK(dts.find("Native plugin 'missing' (not loaded when these typings were generated") != std::string::npos);
    CHECK(dts.find("not found in") == std::string::npos);
    CHECK(engine.scripts().api_manifest()["plugins"].size() == 3);  // probe, broken, missing

    // A second engine in the same process reuses the loaded plugin: its entry point ran once.
    const int inits = g_inits;
    Engine second;
    REQUIRE(second.init(game.cfg(), nullptr, &err));
    CHECK(g_inits == inits);
    CHECK(second.commands().has("probe.info"));
    second.shutdown();
    engine.shutdown();
}

// ---- plugin API 6: read_project_json, is_exported_game, request_quit ---------------------------------------------------
namespace {

struct SettingsSeen {
    const FaPluginApi* api = nullptr;
    int version = 0;
    int exported = -1;
    int appId = -99, appIdText = -99, object = -99, small = -99, missing = -99, noSlash = -99, deepMissing = -99,
        whole = -99, escaped = -99, escapedTilde = -99, oversize = -99, noBuffer = -99, array = -99, badEscape = -99,
        badIndex = -99;
    std::string appIdValue, objectValue, escapedValue, tildeValue, arrayValue;
    char smallBuffer[4] = {'x', 'x', 'x', 'x'};
} g_seen;

int read_settings(const FaPluginApi* api, const char* pointer, char* buffer, std::uint32_t capacity) {
    return api->read_project_json(api, pointer, buffer, capacity);
}

int settings_init(const FaPluginApi* api) {
    SettingsSeen& s = g_seen;
    s.api = api;
    s.version = int(api->version);
    s.exported = api->is_exported_game(api);
    char buf[256];
    s.appId = read_settings(api, "/export/steam/appId", buf, sizeof buf);
    s.appIdValue = buf;
    s.object = read_settings(api, "/export/steam", buf, sizeof buf);
    s.objectValue = buf;
    s.small = read_settings(api, "/export/steam", s.smallBuffer, sizeof s.smallBuffer);
    s.noBuffer = read_settings(api, "/export/steam", nullptr, 0);
    s.missing = read_settings(api, "/export/nothing", buf, sizeof buf);
    s.deepMissing = read_settings(api, "/export/steam/appId/more", buf, sizeof buf);
    s.noSlash = read_settings(api, "export/steam", buf, sizeof buf);
    s.badEscape = read_settings(api, "/a~2b", buf, sizeof buf);
    s.escaped = read_settings(api, "/odd/a~1b", buf, sizeof buf);
    s.escapedValue = s.escaped >= 0 ? buf : "";
    s.escapedTilde = read_settings(api, "/odd/m~0n", buf, sizeof buf);
    s.tildeValue = s.escapedTilde >= 0 ? buf : "";
    s.array = read_settings(api, "/list/1", buf, sizeof buf);
    s.arrayValue = s.array >= 0 ? buf : "";
    s.badIndex = read_settings(api, "/list/01", buf, sizeof buf);
    s.oversize = read_settings(api, "/big", buf, sizeof buf);
    char whole[4096];
    s.whole = read_settings(api, "", whole, sizeof whole);
    return 0;
}

}  // namespace

TEST_CASE(
    "plugins: read_project_json reads a JSON pointer of the running game's factoria.json, bounded and read only") {
    fa_register_static_plugin("gamereader", settings_init);
    g_seen = SettingsSeen{};
    const std::string big = std::string(70000, 'x');
    Game game(R"({"gamereader": {"path": "native/gamereader"}})", "",
              R"(,"export":{"steam":{"appId":480,"requireSteam":true}},"odd":{"a/b":5,"m~n":"tilde"},)"
              R"("list":["zero","one"],"big":")" +
                  big + R"(")");
    {
        EngineConfig cfg = game.cfg();
        cfg.exportedPlayer = true;  // with projectTrusted: an exported game
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
        const SettingsSeen& s = g_seen;
        CHECK(s.version == 6);
        CHECK(s.exported == 1);
        CHECK(s.appId == 3);
        CHECK(s.appIdValue == "480");
        CHECK(s.objectValue == R"({"appId":480,"requireSteam":true})");
        CHECK(s.object == int(s.objectValue.size()));
        // A buffer that is too small is left with an empty text, and the length says what to ask for.
        CHECK(s.small == s.object);
        CHECK(s.smallBuffer[0] == '\0');
        CHECK(s.noBuffer == s.object);
        CHECK(s.missing == -1);
        CHECK(s.deepMissing == -1);
        CHECK(s.noSlash == -3);
        CHECK(s.badEscape == -3);
        CHECK(s.escapedValue == "5");
        CHECK(s.tildeValue == "\"tilde\"");
        CHECK(s.arrayValue == "\"one\"");
        CHECK(s.badIndex == -1);
        CHECK(s.oversize == -2);
        CHECK(s.whole == -2);  // the whole file holds the 70000 byte value: over the limit, and the caller is told
        engine.shutdown();
    }
    // After the entry point: the answer is the latest game's, any time; a game that is not exported says so.
    Game second(R"({"gamereader": {"path": "native/gamereader"}})", "", R"(,"export":{"steam":{"appId":1234}})");
    {
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(second.cfg(), nullptr, &err), err);
        char buf[64];
        REQUIRE(g_seen.api->read_project_json(g_seen.api, "/export/steam/appId", buf, sizeof buf) == 4);
        CHECK(std::string(buf) == "1234");
        CHECK(g_seen.api->is_exported_game(g_seen.api) == 0);
        char whole[512];
        const int length = g_seen.api->read_project_json(g_seen.api, "", whole, sizeof whole);
        REQUIRE(length > 0);
        CHECK(std::string(whole).find("\"name\":\"Plugins\"") != std::string::npos);
        engine.shutdown();
        // The game ended: no game is loaded in this process, as the header says.
        CHECK(g_seen.api->read_project_json(g_seen.api, "", whole, sizeof whole) == -4);
        CHECK(g_seen.api->is_exported_game(g_seen.api) == 0);
    }
}

namespace {

int g_quitExit = 7;
std::string g_quitMessage = "Start the game from Steam.";
int g_quitInits = 0;

int quitter_init(const FaPluginApi* api) {
    ++g_quitInits;
    api->request_quit(api, g_quitExit, g_quitMessage.empty() ? nullptr : g_quitMessage.c_str());
    return 1;  // a plugin that ends the game also reports that it did not start
}

}  // namespace

TEST_CASE("plugins: request_quit ends an exported game before it starts, and is only logged anywhere else") {
    fa_register_static_plugin("quitter", quitter_init);
    Game game(R"({"quitter": {"path": "native/quitter"}})");
    {
        EngineConfig cfg = game.cfg();
        cfg.exportedPlayer = true;
        Engine engine;
        std::string err;
        CHECK_FALSE(engine.init(cfg, nullptr, &err));
        REQUIRE(engine.startup_quit().has_value());
        CHECK(engine.startup_quit()->plugin == "quitter");
        CHECK(engine.startup_quit()->exitCode == 7);
        CHECK(engine.startup_quit()->message == "Start the game from Steam.");
        CHECK(err == "Start the game from Steam.");
        engine.shutdown();
    }
    // The request is remembered with the plugin (it loads once per process): a game that is not exported is not ended
    // (`factoria run`, the editor, a player on some other folder), though the plugin's own failure is reported.
    {
        EngineConfig cfg = game.cfg();  // trusted, but exportedPlayer is false: `factoria run`
        Engine engine;
        std::string err;
        CHECK_MESSAGE(engine.init(cfg, nullptr, &err), err);
        CHECK_FALSE(engine.startup_quit().has_value());
        engine.shutdown();
    }
    CHECK(g_quitInits == 1);
}

TEST_CASE("plugins: a plugin that asks to quit outside its entry point is refused") {
    static const FaPluginApi* s_api = nullptr;
    fa_register_static_plugin("latecomer", [](const FaPluginApi* api) {
        s_api = api;
        return 0;
    });
    Game game(R"({"latecomer": {"path": "native/latecomer"}})");
    EngineConfig cfg = game.cfg();
    cfg.exportedPlayer = true;
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
    REQUIRE(s_api != nullptr);
    s_api->request_quit(s_api, 1, "too late");  // logged as an error, changes nothing
    CHECK_FALSE(engine.startup_quit().has_value());
    engine.shutdown();
    Engine again;
    REQUIRE_MESSAGE(again.init(cfg, nullptr, &err), err);
    CHECK_FALSE(again.startup_quit().has_value());
    again.shutdown();
}

TEST_CASE("plugins: a project that is not trusted opens none of its plugins and says how to trust it") {
    static int s_inits;
    s_inits = 0;
    fa_register_static_plugin("gated", [](const FaPluginApi*) {
        ++s_inits;
        return 0;
    });
    const std::string abs = (stdfs::temp_directory_path() / "fa_gated_sdk" / "gated").generic_string();
    Game game(R"({"gated": {"path": "native/gated"}, "sdk": {"path": ")" + abs + R"("}})");
    // The script system asks the same answer when it loads the project's tools (and again on each reload): what a project
    // with no plugin at all is asked is not the plugins' doing.
    int scriptAsks = 0;
    {
        Game bare("{}");
        EngineConfig cfg = bare.untrusted();
        cfg.projectTrusted = [&scriptAsks] {
            ++scriptAsks;
            return false;
        };
        Engine engine;
        std::string err;
        REQUIRE(engine.init(cfg, nullptr, &err));
        CHECK_FALSE(engine.plugins_held_back_for_trust());
        engine.shutdown();
    }
    for (const bool answered : {false, true}) {  // no gate at all, then a gate that says no
        EngineConfig cfg = game.untrusted();
        int asked = 0;
        if (answered)
            cfg.projectTrusted = [&asked] {
                ++asked;
                return false;
            };
        Engine engine;
        std::string err;
        REQUIRE(engine.init(cfg, nullptr, &err));         // the game runs without them
        CHECK(s_inits == 0);                              // the entry point of a static plugin is not called either
        CHECK(asked == (answered ? scriptAsks + 1 : 0));  // by the plugins once, not once per plugin
        CHECK(engine.plugins_held_back_for_trust());
        std::string all;
        for (const std::string& p : engine.runtime_impl().startupProblems) all += p + "\n";
        INFO(all);
        CHECK(all.find("plugin 'gated' is not loaded: this project is not trusted to run native code") !=
              std::string::npos);
        CHECK(all.find("native/gated/" + plugin_library("gated", runtime_platform())) != std::string::npos);
        CHECK(all.find("factoria trust") != std::string::npos);
        CHECK(all.find("File > Project Trust") != std::string::npos);
        // Only the plugin whose path leaves the project says so.
        const std::size_t sdk = all.find("plugin 'sdk'");
        REQUIRE(sdk != std::string::npos);
        CHECK(all.substr(sdk).find("is outside the project") != std::string::npos);
        CHECK(all.substr(0, sdk).find("is outside the project") == std::string::npos);
        // A script that calls it is told, not crashed; nothing of it is registered.
        auto r = engine.scripts().eval("plugins.gated.anything()");
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("not trusted") != std::string::npos);
        CHECK(r.error().message.find("factoria trust") != std::string::npos);
        engine.shutdown();
    }
    // The same project with the answer yes opens it.
    Engine trusted;
    std::string err;
    REQUIRE(trusted.init(game.cfg(), nullptr, &err));
    CHECK(s_inits == 1);
    trusted.shutdown();
    // A project with no plugin for this platform never asks.
    const std::string other = std::string(runtime_platform()) == "android" ? "ios" : "android";
    Game none(R"({"gated": {"path": "x", "platforms": [")" + other + R"("]}})");
    EngineConfig cfg = none.untrusted();
    int asked = 0;
    cfg.projectTrusted = [&asked] {
        ++asked;
        return false;
    };
    Engine quiet;
    REQUIRE(quiet.init(cfg, nullptr, &err));
    CHECK(asked == scriptAsks);  // only the script system asks: no plugin of this platform to gate
    CHECK_FALSE(quiet.plugins_held_back_for_trust());
    CHECK(quiet.runtime_impl().startupProblems.empty());
    quiet.shutdown();
}

TEST_CASE("plugins: a library the trust check did not read is not opened") {
    const std::string platform = runtime_platform();
    if (platform != "windows" && platform != "macos" && platform != "linux") return;  // those load a file by path
    Game game(R"({"swapped": {"path": "native/swapped"}})");
    const stdfs::path file = game.dir / "native/swapped" / plugin_library("swapped", platform);
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << "not a library";
    for (const bool same : {false, true}) {
        EngineConfig cfg = game.cfg();
        std::vector<std::string> asked;
        cfg.pluginLibraryUnchanged = [&asked, same](const std::string& f, std::string& why) {
            asked.push_back(f);
            if (!same) why = "the plugin library changed after the project was checked (test)";
            return same;
        };
        Engine engine;
        std::string err;
        REQUIRE(engine.init(cfg, nullptr, &err));
        REQUIRE(asked.size() == 1);
        CHECK(asked[0].find("native/swapped/") != std::string::npos);
        std::string all;
        for (const std::string& p : engine.runtime_impl().startupProblems) all += p + "\n";
        INFO(all);
        if (!same) {  // refused before the loader saw the file
            CHECK(all.find("changed after the project was checked (test)") != std::string::npos);
            CHECK(all.find("cannot load") == std::string::npos);
        } else {  // it goes on to the loader, which says it is no library
            CHECK(all.find("cannot load") != std::string::npos);
        }
        engine.shutdown();
    }
}

TEST_CASE("plugins: folders, ${VARIABLE} parts and library names") {
    PluginSettings p{"steam", "${FA_PLUGINS_TEST_DIR}/steam", {}};
#if defined(_WIN32)
    _putenv_s("FA_PLUGINS_TEST_DIR", "C:/sdk");
#else
    setenv("FA_PLUGINS_TEST_DIR", "/opt/sdk", 1);
#endif
    auto f = plugin_folder("C:/games/g", p);
    REQUIRE(f.ok());
#if defined(_WIN32)
    CHECK(f.value() == "C:/sdk/steam");
#else
    CHECK(f.value() == "/opt/sdk/steam");
#endif
    p.path = "../private/steam";
    CHECK(plugin_folder("/games/g", p).value() == "/games/private/steam");
    p.path = "${FA_PLUGINS_TEST_UNSET_VAR}/steam";
    auto unset = plugin_folder("/games/g", p);
    REQUIRE_FALSE(unset.ok());
    CHECK(unset.error().message.find("FA_PLUGINS_TEST_UNSET_VAR") != std::string::npos);
    CHECK(unset.error().message.find("factoria.json#/plugins/steam/path") != std::string::npos);

    CHECK(plugin_library("steam", "windows") == "windows/steam.dll");
    CHECK(plugin_library("steam", "linux") == "linux/libsteam.so");
    CHECK(plugin_library("steam", "macos") == "macos/libsteam.dylib");
    CHECK(plugin_library("steam", "ios") == "ios/iphoneos/libsteam.a");
}

TEST_CASE("plugins: factoria.json errors name the field and say how to fix it") {
    auto load = [](const std::string& plugins) {
        Game g(plugins);
        return load_project(g.dir.generic_string());
    };
    auto ok = load(R"({"zeta": {"path": "z"}, "alpha": {"path": "a", "platforms": ["android", "ios"]}})");
    REQUIRE(ok.ok());
    REQUIRE(ok->plugins.size() == 2);
    CHECK(ok->plugins[0].name == "alpha");  // sorted
    CHECK(ok->plugin_platforms(ok->plugins[0]) == std::vector<std::string>{"android", "ios"});
    CHECK(ok->plugin_platforms(ok->plugins[1]).size() == 5);  // every native platform; a browser cannot load a plugin
    const auto all = ok->plugin_platforms(ok->plugins[1]);
    CHECK(std::find(all.begin(), all.end(), "web") == all.end());
    CHECK(platform_names().back() == "web");

    CHECK_FALSE(ok->plugins[0].optional);
    auto opt =
        load(R"({"a": {"path": "a", "optional": true}, "b": {"path": "b", "optional": false}, "c": {"path": "c"}})");
    REQUIRE(opt.ok());
    CHECK(opt->plugins[0].optional);
    CHECK_FALSE(opt->plugins[1].optional);
    CHECK_FALSE(opt->plugins[2].optional);

    auto bad = load(R"({"steam": {"path": "s", "optional": "yes"}})");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/plugins/steam/optional") != std::string::npos);
    bad = load(R"({"Steam": {"path": "s"}})");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/plugins/Steam: 'Steam' is not a plugin name") != std::string::npos);
    bad = load(R"({"scene": {"path": "s"}})");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("is a name the engine uses") != std::string::npos);
    bad = load(R"({"steam": {}})");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/plugins/steam/path: missing") != std::string::npos);
    bad = load(R"({"steam": {"path": "s", "platforms": ["window"]}})");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/plugins/steam/platforms/0") != std::string::npos);
    CHECK(bad.error().hint.find("windows") != std::string::npos);
    bad = load(R"(["steam"])");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/plugins: expected an object") != std::string::npos);
}

namespace {

int g_firstQuitInits = 0;
int g_afterQuitInits = 0;

// What a plugin built against ABI version 5 sees: the members of FaPluginApi up to set_command_capabilities, in the same
// order. A host of a newer version only adds members at the end, so this prefix must keep working.
struct FaPluginApiV5 {
    uint32_t version;
    const char* plugin;
    const char* platform;
    void* host;
    int (*add_command)(const FaPluginApi*, const FaCommandDesc*);
    int (*add_function)(const FaPluginApi*, const FaFunctionDesc*);
    void (*reply)(FaCall*, const char*);
    void (*fail)(FaCall*, const char*, const char*);
    void (*log)(const FaPluginApi*, int, const char*);
    void* (*native_handle)(const char*);
    int (*add_backend)(const FaPluginApi*, const FaBackendDesc*);
    void (*resolve)(FaRequest*, const char*);
    void (*reject)(FaRequest*, const char*, const char*, const char*);
    void (*emit)(const FaPluginApi*, const char*, const char*);
    int (*add_text_input)(const FaPluginApi*, FaTextInputHandler, void*);
    void (*submit_text)(const FaPluginApi*, const char*);
    void (*set_device_fact)(const FaPluginApi*, const char*, int);
    int (*set_command_capabilities)(const FaPluginApi*, const char*, const char*);
};

const FaPluginApiV5* g_v5 = nullptr;

void v5_hello(FaCall* call, const char*, void*) { g_v5->reply(call, "\"old\""); }

int v5_init(const FaPluginApi* host) {
    const auto* api = reinterpret_cast<const FaPluginApiV5*>(host);
    g_v5 = api;
    CHECK(offsetof(FaPluginApiV5, set_command_capabilities) == offsetof(FaPluginApi, set_command_capabilities));
    CHECK(offsetof(FaPluginApiV5, set_device_fact) == offsetof(FaPluginApi, set_device_fact));
    FaCommandDesc hello = {"oldie.hello", "Say hello.", "Returns a string.", nullptr, 1, v5_hello, nullptr};
    if (api->add_command(host, &hello) != 0) return 1;
    if (api->set_command_capabilities(host, "oldie.hello", R"(["read"])") != 0) return 1;
    api->log(host, 1, "a version 5 plugin loaded");
    return 0;
}

}  // namespace

TEST_CASE("plugins: a plugin built against ABI version 5 keeps working on this host") {
    fa_register_static_plugin("oldie", v5_init);
    Game game(R"({"oldie": {"path": "native/oldie"}})");
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(game.cfg(), nullptr, &err), err);
    CHECK(g_v5 != nullptr);
    CommandResult r = engine.commands().call("oldie.hello", Json::object());
    REQUIRE(r.ok);
    CHECK(r.result == "old");
    engine.shutdown();
}

TEST_CASE("plugins: after a plugin ended an exported game the plugins after it are not initialised") {
    fa_register_static_plugin("aaquit", [](const FaPluginApi* api) {
        ++g_firstQuitInits;
        api->request_quit(api, 3, "Stop here.");
        return 1;
    });
    fa_register_static_plugin("zzafter", [](const FaPluginApi*) {
        ++g_afterQuitInits;
        return 0;
    });
    Game game(R"({"aaquit": {"path": "native/aaquit"}, "zzafter": {"path": "native/zzafter"}})");
    EngineConfig cfg = game.cfg();
    cfg.exportedPlayer = true;
    Engine engine;
    std::string err;
    CHECK_FALSE(engine.init(cfg, nullptr, &err));
    REQUIRE(engine.startup_quit().has_value());
    CHECK(engine.startup_quit()->exitCode == 3);
    CHECK(g_firstQuitInits == 1);
    CHECK(g_afterQuitInits == 0);
    engine.shutdown();
}

TEST_CASE("plugins: a headless run of a game a plugin ended exits with the plugin's code") {
    fa_register_static_plugin("quitzero", [](const FaPluginApi* api) {
        api->request_quit(api, 0, nullptr);  // a launcher restarted the game elsewhere: not a failure
        return 1;
    });
    Game game(R"({"quitzero": {"path": "native/quitzero"}})");
    EngineConfig cfg = game.cfg();
    cfg.exportedPlayer = true;
    HeadlessRunOptions options;
    options.frames = 1;
    Json report;
    CHECK(run_headless(cfg, options, &report) == 0);
    CHECK(report["error"].get<std::string>().find("a plugin ended the game before it started") != std::string::npos);
    CHECK(report["exitCode"] == 0);
}
