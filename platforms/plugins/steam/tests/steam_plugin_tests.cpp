// The Steam backend plugin, for real: the plugin library built from platforms/plugins/steam/src runs in an Engine with
// platformBackend = "steam", and talks to a mock of the Steamworks redistributable (mock_steam_api.cpp) that sits next to it
// under the real file name. The game's scripts call platform.* and the mock records what reached "Steam".
//
// A plugin is loaded once per process, and a failed start is remembered, so the scenarios that need a different Steam run in
// their own process (CMakeLists.txt registers one ctest entry per test-case prefix): "steam services" (Steam running,
// current SDK), "steam legacy" (an SDK 1.58 to 1.60 library), "steam next" (interface versions one above the newest the
// plugin was checked against: the services again on that library, FA_STEAM_TEST_VARIANT=next), "steam future" (interface
// versions far above them), "steam without library", "steam not running", "steam without app id", "steam without remote play"
// (a Steam client that hands out no ISteamRemotePlay), "steam exit".
#include <doctest.h>

#include "../src/json_mini.h"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <dlfcn.h>
#endif

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/runtime/engine.h"
#include "fa/platform/input.h"
#include "fa/runtime/plugins.h"
#include "fa/services/platform.h"
#include "fa/scene/components.h"
#include "fa/ui/ui.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// ---------------------------------------------------------------------------------------------------- the files --
#if defined(_WIN32)
const char* const kPlatformDir = "windows";
const char* const kPluginFile = "steam.dll";
const char* const kLibraryFile = "steam_api64.dll";
#elif defined(__APPLE__)
const char* const kPlatformDir = "macos";
const char* const kPluginFile = "libsteam.dylib";
const char* const kLibraryFile = "libsteam_api.dylib";
#else
const char* const kPlatformDir = "linux";
const char* const kPluginFile = "libsteam.so";
const char* const kLibraryFile = "libsteam_api.so";
#endif

bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

// fa::Json keeps the order of an object's keys and compares objects in that order; the tests do not care about the order.
Json canon(const Json& v) {
    if (v.is_object()) {
        std::vector<std::string> keys;
        for (auto it = v.begin(); it != v.end(); ++it) keys.push_back(it.key());
        std::sort(keys.begin(), keys.end());
        Json out = Json::object();
        for (const std::string& k : keys) out[k] = canon(v.at(k));
        return out;
    }
    if (v.is_array()) {
        Json out = Json::array();
        for (const Json& e : v) out.push_back(canon(e));
        return out;
    }
    return v;
}

std::string logs_since(std::uint64_t seq) {
    std::string out;
    for (const LogEntry& e : recent_logs(2000, LogLevel::Trace, seq)) out += e.category + ": " + e.message + "\n";
    return out;
}

// The messages logged at ERROR level since `seq`: a game that runs without Steam must not log any.
std::string errors_since(std::uint64_t seq) {
    std::string out;
    for (const LogEntry& e : recent_logs(2000, LogLevel::Error, seq)) out += e.category + ": " + e.message + "\n";
    return out;
}

void clear_environment(const char* name) {
#if defined(_WIN32)
    SetEnvironmentVariableA(name, nullptr);
    _putenv_s(name, "");
#else
    unsetenv(name);
#endif
}

[[maybe_unused]] void set_environment(const char* name, const std::string& value) {
#if defined(_WIN32)
    _putenv_s(name, value.c_str());
#else
    setenv(name, value.c_str(), 1);
#endif
}

// ----------------------------------------------------------------------------------------------------- the mock --
// The mock library as the test uses it: loaded by this program too, from the same file the plugin loads, so both see one
// module and one state. MockSteam_Control is its only door (commands: mock_steam_api.cpp).
class Mock {
public:
    explicit Mock(const stdfs::path& file) {
#if defined(_WIN32)
        // By absolute path with the flags the engine's loads use (LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR needs backslashes).
        stdfs::path full = stdfs::absolute(file);
        full.make_preferred();
        HMODULE h =
            LoadLibraryExW(full.c_str(), nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
        control_ =
            h ? reinterpret_cast<Control>(reinterpret_cast<void*>(GetProcAddress(h, "MockSteam_Control"))) : nullptr;
#else
        void* h = dlopen(file.c_str(),
                         RTLD_NOW | RTLD_LOCAL);  // never closed: the plugin keeps using it until the process ends
        control_ = h ? reinterpret_cast<Control>(dlsym(h, "MockSteam_Control")) : nullptr;
#endif
        REQUIRE_MESSAGE(control_ != nullptr, "cannot load the mock Steamworks library " << file.generic_string());
    }

    Json call(const Json& command) {
        const std::string text = command.dump();
        Json answer = Json::parse(control_(text.c_str()));
        INFO("mock " << text << " -> " << answer.dump());
        REQUIRE_FALSE(answer.contains("error"));
        return answer;
    }
    Json state() { return call(Json{{"op", "state"}}); }
    void reset() { call(Json{{"op", "reset"}}); }
    void set(Json options) {
        options["op"] = "set";
        call(options);
    }
    void fire(const std::string& what, Json extra = Json::object()) {
        extra["op"] = "fire";
        extra["what"] = what;
        call(extra);
    }
    // Every call into the mock that is worth knowing about, in order ("StoreStats", "SetAchievement ACH_WIN_ONE_GAME"...).
    std::vector<std::string> calls() {
        std::vector<std::string> out;
        const Json now = state();  // a named value: the elements of a temporary's member would be gone before the loop
        for (const Json& c : now["calls"]) out.push_back(c.get<std::string>());
        return out;
    }
    int count_calls(const std::string& prefix) {
        int n = 0;
        for (const std::string& c : calls()) n += c.rfind(prefix, 0) == 0 ? 1 : 0;
        return n;
    }
    bool called(const std::string& call) {
        for (const std::string& c : calls())
            if (c == call) return true;
        return false;
    }

private:
    using Control = const char* (*)(const char*);
    Control control_ = nullptr;
};

// -------------------------------------------------------------------------------------------------------- a game --
const char* const kCatalog = R"({
  "achievements": [
    {"id": "first_win", "name": "First win", "ids": {"steam": "ACH_WIN_ONE_GAME"}},
    {"id": "hundred_wins", "name": "100 wins", "ids": {"steam": "ACH_WIN_100_GAMES"}},
    {"id": "ghost", "name": "Ghost", "ids": {"steam": "ACH_NOT_THERE"}}
  ],
  "stats": [
    {"id": "wins", "type": "int", "ids": {"steam": "NumWins"}},
    {"id": "feet", "type": "float", "ids": {"steam": "FeetTraveled"}},
    {"id": "nope", "type": "int", "ids": {"steam": "NoSuchStat"}}
  ],
  "leaderboards": [
    {"id": "feet_board", "name": "Feet", "ids": {"steam": "Feet Traveled"}},
    {"id": "fastest", "name": "Fastest", "order": "ascending", "ids": {"steam": "Fastest"}},
    {"id": "ghost_board", "name": "Ghost board", "ids": {"steam": "No Such Board"}},
    {"id": "daily_run", "name": "Daily run", "order": "ascending", "period": "daily", "ids": {"steam": "Daily Run"}},
    {"id": "weekly_run", "name": "Weekly run", "period": "weekly", "ids": {"steam": "Weekly Run"}}
  ],
  "products": [
    {"id": "soundtrack", "type": "nonConsumable", "title": "Soundtrack", "ids": {"steam": "480001"}},
    {"id": "skins", "type": "nonConsumable", "title": "Skins", "ids": {"steam": "480002"}},
    {"id": "gems", "type": "consumable", "title": "Gems", "ids": {"steam": "480003"}},
    {"id": "pass", "type": "subscription", "title": "Season pass", "ids": {"steam": "480004"}},
    {"id": "missing", "type": "nonConsumable", "title": "Not a DLC", "ids": {"steam": "480999"}},
    {"id": "noid", "type": "nonConsumable", "title": "No Steam id"}
  ],
  "backend": "steam"
})";

enum class Library { Current, Legacy, Next, Future, None };

// A project folder with the plugin and (unless Library::None) the mock next to it, as `platform.add_backend` leaves a game.
struct SteamGame {
    stdfs::path dir;
    std::unique_ptr<Mock> mock;

    // exportSteam: the text of export.steam in factoria.json, as an export writes it ("" = the project has none).
    SteamGame(Library library, const std::string& appId, const std::string& exportSteam = std::string()) {
        dir = stdfs::canonical(fs::make_temp_dir("fa_steam_plugin_test")
                                   .value());  // canonical: the plugin and this program must name one file
        const stdfs::path native = dir / "native" / "steam" / kPlatformDir;
        stdfs::create_directories(native);
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json")
            << R"({"format":"factoria.project/1","name":"SteamTest","plugins":{"steam":{"path":"native/steam"}},)"
            << (exportSteam.empty() ? std::string() : R"("export":{"steam":)" + exportSteam + "},") << R"("platform":)"
            << kCatalog << "}";
        std::ofstream(dir / "scenes/main.scene.json") << R"({"format":"factoria.scene/1","entities":[
            {"id":"name_field","components":{"TextField":{"size":[200,30],"text":"Ann","maxLength":8}}}]})";
        if (!appId.empty()) std::ofstream(dir / "steam_appid.txt") << appId << "\n";
        stdfs::copy_file(FA_STEAM_PLUGIN_FILE, native / kPluginFile, stdfs::copy_options::overwrite_existing);
        if (library != Library::None) {
            const char* source = library == Library::Current  ? FA_STEAM_MOCK_CURRENT
                                 : library == Library::Legacy ? FA_STEAM_MOCK_LEGACY
                                 : library == Library::Next   ? FA_STEAM_MOCK_NEXT
                                                              : FA_STEAM_MOCK_FUTURE;
            stdfs::copy_file(source, native / kLibraryFile, stdfs::copy_options::overwrite_existing);
            mock = std::make_unique<Mock>(native / kLibraryFile);
        }
        // Nothing of the developer's own Steam setup may decide the app id.
        clear_environment("SteamAppId");
        clear_environment("SteamGameId");
    }
    ~SteamGame() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);  // best effort: Windows keeps the loaded DLLs
    }
    // exported: the player running the game of its own export (what makes the plugin obey export.steam).
    EngineConfig config(const std::string& backend = "steam", const std::string& fallback = "fake",
                        bool exported = false) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.platformBackend = backend;
        c.platformFallback = fallback;
        c.exportedPlayer = exported;
        c.projectTrusted = [] {
            return true;
        };  // the fixture's own plugin: this test is about what it does once loaded
        return c;
    }
};

// ------------------------------------------------------------------------------------------------------ scripts --
Json run(Engine& engine, const std::string& code) {
    auto r = engine.scripts().eval(code);
    INFO(code << " -> " << (r.ok() ? r.value().dump() : r.error().message));
    REQUIRE(r.ok());
    return r.value();
}

void pump(Engine& engine, int frames = 2) { engine.step(frames); }

// The date game.today() answers (what a daily or weekly leaderboard is addressed by); game.setDate is for tests of the script runner.
void set_date(Engine& engine, const std::string& iso) { CHECK(engine.scripts().set_date(iso).empty()); }

// Starts `expression` (a promise from the platform API), steps frames until it settles, and returns {ok, value} or
// {ok: false, code, message, hint}.
Json settle(Engine& engine, const std::string& expression, int frames = 10) {
    static int counter = 0;
    const std::string slot = "s" + std::to_string(++counter);
    run(engine, "globalThis.__settled = globalThis.__settled || {}; __settled." + slot + " = null; (" + expression +
                    ").then((v) => { __settled." + slot +
                    " = { ok: true, value: v === undefined ? null : v }; }, "
                    "(e) => { __settled." +
                    slot + " = { ok: false, code: e.code, message: String(e.message), hint: e.hint || '' }; }); 0");
    for (int i = 0; i <= frames; ++i) {
        Json done = run(engine, "__settled." + slot);
        if (!done.is_null()) return done;
        engine.step(1);
    }
    FAIL("the promise of " << expression << " did not settle in " << frames << " frames");
    return Json();
}

std::string text(const Json& v, const char* key) { return v.value(key, std::string()); }

// An engine on a game, with the log position at its start.
struct Session {
    Engine engine;
    std::uint64_t seq = log_last_seq();

    Session(const SteamGame& game, const std::string& backend = "steam", const std::string& fallback = "fake",
            bool exported = false) {
        std::string err;
        REQUIRE_MESSAGE(engine.init(game.config(backend, fallback, exported), nullptr, &err), err);
    }
    ~Session() { engine.shutdown(); }
    std::string logs() const { return logs_since(seq); }
};

// What every test of a running Steam checks at its end: the mock saw no misuse of the Steamworks API, every request was
// answered (once), and the plugin logged no error.
void expect_clean(Session& s, Mock& mock) {
    Json state = mock.state();
    CHECK_MESSAGE(state["violations"].empty(), state["violations"].dump());
    CHECK(s.engine.platform_services()->pending() == 0);
    const std::string logs = s.logs();
    CHECK_FALSE(
        has(logs, "not waiting for an answer"));  // the engine's warning for an answer to a request that is not waiting
}

// Whether this process runs the services on the "next" library (the ctest entry steam_plugin_next sets the variable).
bool next_variant() {
    const char* variant = std::getenv("FA_STEAM_TEST_VARIANT");
    return variant && std::string(variant) == "next";
}

// One game for every test of the "steam services" process: the plugin loads once.
SteamGame& services_game() {
    static SteamGame game(next_variant() ? Library::Next : Library::Current, "480");
    return game;
}

}  // namespace

// ============================================================================================== steam next ======
// A library of a later SDK (SDK 1.65 bumped ISteamUtils to v011): every interface is one version above the newest the
// plugin knows. The accessors are found by probing upwards, the flat functions the plugin calls are the same, so it works,
// and says once that it is running on interface versions it was not checked against. (Run with the services, in
// steam_plugin_next, whose library is this one: the plugin loads once per process, so all its logs are in logs_since(0).)
TEST_CASE("steam next: interfaces newer than the checked SDKs are used, with one warning") {
    if (!next_variant())
        return;  // `steam_plugin_services` has the current library; this test belongs to steam_plugin_next
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    CHECK(run(s.engine, "platform.backend") == "steam");

    const std::string logs = logs_since(0);
    CHECK(has(logs, "are newer than the SDKs this plugin was checked against (1.58 to 1.64); they are used, since "
                    "every function the "
                    "plugin calls is present"));
    CHECK(has(logs, "ISteamUtils v011"));
    CHECK(has(logs, "ISteamUser v024"));
    CHECK(has(logs, "ISteamRemoteStorage v017"));
    std::size_t warnings = 0;
    for (std::size_t at = logs.find("newer than the SDKs this plugin was checked against"); at != std::string::npos;
         at = logs.find("newer than the SDKs this plugin was checked against", at + 1))
        ++warnings;
    CHECK_MESSAGE(warnings == 1, "the warning must be logged once, not per interface or per engine: " << logs);
    CHECK(has(logs, "Steam is ready: app 480"));

    CommandResult status = s.engine.commands().call("steam.status");
    REQUIRE(status.ok);
    CHECK(status.result["checkedSdk"] == "Steamworks SDK 1.58 to 1.64");
    std::vector<std::string> newer;
    for (const Json& n : status.result["newerInterfaces"]) newer.push_back(n.get<std::string>());
    std::sort(newer.begin(), newer.end());
    CHECK(newer == std::vector<std::string>{"ISteamApps v010", "ISteamFriends v019", "ISteamRemoteStorage v017",
                                            "ISteamUser v024", "ISteamUserStats v014", "ISteamUtils v011"});
    CHECK(has(status.result["interfaces"].get<std::string>(), "ISteamUtils v011"));
    CHECK(status.result["statsLoaded"] == true);

    // And it works: the mock hands every method the interface pointer it expects, whatever the version name.
    Json who = settle(s.engine, "platform.signIn()");
    CHECK(who["ok"] == true);
    CHECK(settle(s.engine, "platform.achievements.unlock('first_win')")["ok"] == true);
    expect_clean(s, mock);
}

// ============================================================================================ steam services ======
TEST_CASE("steam services: the backend registers, signs the player in and reports its status") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    CHECK(run(s.engine, "platform.backend") == "steam");
    for (const char* service : {"achievements", "stats", "leaderboards", "cloudSave", "purchases", "overlay",
                                "presence", "remotePlay", "integrity"})
        CHECK_MESSAGE(run(s.engine, std::string("platform.has('") + service + "')") == true, service);

    Json who = settle(s.engine, "platform.signIn()");
    REQUIRE(who["ok"] == true);
    CHECK(canon(who["value"]) == canon(Json::parse(R"({"id":"76561198000000001","name":"Tester","signedIn":true})")));
    CHECK(run(s.engine, "platform.player.name") == "Tester");
    mock.set(Json{{"loggedOn", false}});
    CHECK(settle(s.engine, "platform.signIn()")["value"]["signedIn"] == false);
    mock.set(Json{{"loggedOn", true}});

    // The app id came from the steam_appid.txt in the project folder, handed to Steam as the variables Steam itself sets.
    Json state = mock.state();
    CHECK(state["appIdEnv"] == "480");
    CHECK(state["gameIdEnv"] == "480");
    CHECK(state["manual"] ==
          true);  // the plugin switched Steam to manual dispatch: it never calls SteamAPI_RunCallbacks

    CommandResult status = s.engine.commands().call("steam.status");
    REQUIRE(status.ok);
    CHECK(status.result["backend"] == "steam");
    CHECK(status.result["appId"] == 480);
    CHECK(has(status.result["appIdFrom"].get<std::string>(), "steam_appid.txt in "));
    CHECK(has(status.result["library"].get<std::string>(), kLibraryFile));
    CHECK(has(status.result["interfaces"].get<std::string>(),
              next_variant() ? "ISteamUserStats v014" : "ISteamUserStats v013"));
    CHECK(has(status.result["interfaces"].get<std::string>(), "ISteamRemotePlay v002"));
    CHECK(status.result["newerInterfaces"].size() == (next_variant() ? 6u : 0u));
    CHECK(status.result["player"]["name"] == "Tester");
    CHECK(status.result["overlayEnabled"] == true);
    CHECK(status.result["cloudEnabledForApp"] == true);
    CHECK(status.result["statsLoaded"] == true);
    CHECK(status.result["dlc"] == 2);
    expect_clean(s, mock);
}

// A gamepad player focuses the name field, as the menu does with the d-pad.
void focus_with_pad(Session& s) {
    s.engine.input().set_last_device(InputDevice::Gamepad);
    Entity field = s.engine.world().find("name_field");
    REQUIRE(field != kNullEntity);
    REQUIRE(s.engine.ui()->set_focus(s.engine.world(), field));
    s.engine.step(2);
}
std::string field_text(Session& s) {
    return s.engine.world().get<TextField>(s.engine.world().find("name_field"))->text;
}

TEST_CASE("steam services: nothing opens Steam's keyboard on a desktop Steam") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    focus_with_pad(s);
    CHECK(mock.count_calls("ShowFloatingGamepadTextInput") == 0);
    CHECK(mock.count_calls("ShowGamepadTextInput") == 0);
    CHECK_FALSE(s.engine.input().platform_keyboard());  // the game's own keyboard serves the pad
    expect_clean(s, mock);
}

TEST_CASE("steam services: the floating keyboard opens over the field on a Steam Deck and closes with the focus") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    mock.set(Json{{"onDeck", true}});
    Session s(game);
    focus_with_pad(s);
    REQUIRE(mock.count_calls("ShowFloatingGamepadTextInput") == 1);
    const std::string call = [&] {
        for (const std::string& c : mock.calls())
            if (c.rfind("ShowFloatingGamepadTextInput", 0) == 0) return c;
        return std::string();
    }();
    CHECK_MESSAGE(has(call, "ShowFloatingGamepadTextInput 0 "), call);  // single line
    const bool sized = call.size() >= 8 && call.substr(call.size() - 7) == " 200 30";
    CHECK_MESSAGE(sized, call);  // the field is 200 x 30
    CHECK(s.engine.input().platform_keyboard());
    CHECK(mock.count_calls("ShowGamepadTextInput") == 0);

    // The player confirms in Steam's keyboard: it closes by itself, the focus stays, and so does the claim on the keyboard.
    mock.fire("floatingDismissed");
    s.engine.step(2);
    CHECK(mock.count_calls("ShowFloatingGamepadTextInput") == 1);

    // Leaving the field takes the keyboard down.
    s.engine.ui()->set_focus(s.engine.world(), kNullEntity);
    s.engine.step(2);
    CHECK(mock.count_calls("DismissFloatingGamepadTextInput") == 0);  // it had closed already
    CHECK_FALSE(s.engine.input().platform_keyboard());
    expect_clean(s, mock);
    mock.set(Json{{"onDeck", false}});
}

TEST_CASE("steam services: Big Picture uses the modal keyboard when the floating one is not offered, and its text "
          "fills the field") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    mock.set(Json{{"bigPicture", true}, {"floatingOffered", false}});
    Session s(game);
    s.engine.input().set_last_device(InputDevice::Gamepad);
    focus_with_pad(s);
    CHECK(mock.count_calls("ShowFloatingGamepadTextInput") == 1);  // tried first
    REQUIRE(mock.count_calls("ShowGamepadTextInput") == 1);
    CHECK(mock.called(
        "ShowGamepadTextInput 0 0 Enter text 8 [Ann]"));  // normal, single line, the field's maxLength, its text
    CHECK(s.engine.input().platform_keyboard());

    mock.fire("gamepadText", Json{{"submitted", true}, {"text", "Bartholomew"}});
    s.engine.step(2);
    CHECK(field_text(s) == "Bartholo");  // cut to maxLength 8
    CHECK(s.engine.input().platform_keyboard());

    // A cancelled keyboard changes nothing.
    mock.fire("gamepadText", Json{{"submitted", false}, {"text", "ignored"}});
    s.engine.step(2);
    CHECK(field_text(s) == "Bartholo");

    // Text that arrives after the field lost the focus goes nowhere.
    s.engine.ui()->set_focus(s.engine.world(), kNullEntity);
    s.engine.step(2);
    mock.fire("gamepadText", Json{{"submitted", true}, {"text", "late"}});
    s.engine.step(2);
    CHECK(field_text(s) == "Bartholo");
    CHECK_FALSE(s.engine.input().platform_keyboard());
    expect_clean(s, mock);
    mock.set(Json{{"bigPicture", false}, {"floatingOffered", true}});
}

TEST_CASE("steam services: achievements unlock, report progress, list and reset") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    Json first = settle(s.engine, "platform.achievements.unlock('first_win')");
    REQUIRE(first["ok"] == true);
    CHECK(canon(first["value"]) == canon(Json::parse(R"({"id":"first_win","unlocked":true,"newly":true})")));
    Json state = mock.state();
    CHECK(state["achievements"]["ACH_WIN_ONE_GAME"] == true);
    CHECK(state["stored"]["achievements"]["ACH_WIN_ONE_GAME"] == true);  // stored, not only set
    CHECK(state["storeCalls"] == 1);

    // Again: Steam has it, so nothing is set or stored a second time, and "newly" says so.
    Json again = settle(s.engine, "platform.achievements.unlock('first_win')");
    CHECK(canon(again["value"]) == canon(Json::parse(R"({"id":"first_win","unlocked":true,"newly":false})")));
    CHECK(mock.state()["storeCalls"] == 1);

    // Progress shows Steam's "n of 100" notice; Steam keeps the progress in a stat, so only the notice is sent.
    Json half = settle(s.engine, "platform.achievements.progress('hundred_wins', 0.5)");
    CHECK(canon(half["value"]) == canon(Json::parse(R"({"id":"hundred_wins","progress":0.5,"unlocked":false})")));
    CHECK(mock.called("IndicateAchievementProgress ACH_WIN_100_GAMES 50 100"));
    CHECK(mock.state()["achievements"]["ACH_WIN_100_GAMES"] == false);
    settle(s.engine, "platform.achievements.progress('hundred_wins', 0)");
    CHECK(mock.count_calls("IndicateAchievementProgress") == 1);  // 0 says nothing
    Json full = settle(s.engine, "platform.achievements.progress('hundred_wins', 1)");
    CHECK(canon(full["value"]) == canon(Json::parse(R"({"id":"hundred_wins","progress":1,"unlocked":true})")));
    CHECK(mock.state()["achievements"]["ACH_WIN_100_GAMES"] == true);

    // The list covers the whole catalog; an achievement Steam does not have shows locked, with a warning that teaches.
    Json list = settle(s.engine, "platform.achievements.list()");
    REQUIRE(list["ok"] == true);
    CHECK(canon(list["value"]) ==
          canon(Json::parse(R"([{"id":"first_win","name":"First win","description":"","unlocked":true,"progress":1},)"
                            R"({"id":"hundred_wins","name":"100 wins","description":"","unlocked":true,"progress":1},)"
                            R"({"id":"ghost","name":"Ghost","description":"","unlocked":false,"progress":0}])")));
    const std::string logs = s.logs();
    CHECK(has(logs, "Steam has no achievement \"ACH_NOT_THERE\" for app 480"));
    CHECK(has(logs, "Set ids.steam of \"ghost\""));

    // Unlocking one Steam does not know rejects with where to fix it.
    Json ghost = settle(s.engine, "platform.achievements.unlock('ghost')");
    CHECK(ghost["ok"] == false);
    CHECK(ghost["code"] == "unknownId");
    CHECK(has(text(ghost, "message"),
              "Steam has no achievement \"ACH_NOT_THERE\" for app 480 (the catalog id is \"ghost\")"));
    CHECK(has(text(ghost, "hint"), "Stats & Achievements"));
    CHECK(has(text(ghost, "hint"), "ACH_WIN_ONE_GAME"));

    Json reset = settle(s.engine, "platform.achievements.reset()");
    CHECK(reset["ok"] == true);
    state = mock.state();
    CHECK(state["achievements"]["ACH_WIN_ONE_GAME"] == false);
    CHECK(state["achievements"]["ACH_WIN_100_GAMES"] == false);
    CHECK(mock.called("ResetAllStats true"));
    expect_clean(s, mock);
}

TEST_CASE("steam services: an unlock that Steam cannot store rejects with network") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    mock.set(Json{{"loggedOn", false}});  // SetAchievement works, StoreStats does not
    Json r = settle(s.engine, "platform.achievements.unlock('hundred_wins')");
    CHECK(r["ok"] == false);
    CHECK(r["code"] == "network");
    CHECK(has(text(r, "message"), "Steam did not accept the stats"));
    CHECK(has(text(r, "hint"), "retry"));
    expect_clean(s, mock);
}

TEST_CASE("steam services: stats read, write and add, stored once per frame") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    CHECK(settle(s.engine, "platform.stats.get('wins')")["value"] == 0);
    run(s.engine, "globalThis.set = []; platform.stats.set('wins', 7).then((v) => set.push(v)); 0");
    CHECK(mock.state()["intStats"]["NumWins"] == 7);
    CHECK(mock.state()["storeCalls"] == 0);  // stored by the frame, not by every set
    pump(s.engine, 1);
    CHECK(canon(run(s.engine, "set")) == canon(Json::parse("[7]")));
    CHECK(mock.state()["storeCalls"] == 1);
    CHECK(mock.state()["stored"]["intStats"]["NumWins"] == 7);

    // Several sets in one frame cost one StoreStats (Steam limits how often it may be called).
    run(s.engine, "platform.stats.set('wins', 8); platform.stats.set('wins', 9); platform.stats.set('feet', 1.5); 0");
    pump(s.engine, 1);
    CHECK(mock.state()["storeCalls"] == 2);
    CHECK(mock.state()["intStats"]["NumWins"] == 9);

    CHECK(settle(s.engine, "platform.stats.add('wins', 3)")["value"] == 12);
    CHECK(settle(s.engine, "platform.stats.get('feet')")["value"] == 1.5);
    CHECK(settle(s.engine, "platform.stats.set('feet', 0.1)")["value"] == 0.1);  // 0.1, not 0.10000000149
    pump(s.engine, 1);

    // A stat the game's Steam app does not have, and a value an int stat cannot hold.
    Json unknown = settle(s.engine, "platform.stats.get('nope')");
    CHECK(unknown["code"] == "unknownId");
    CHECK(
        has(text(unknown, "message"), "Steam has no int stat \"NoSuchStat\" for app 480 (the catalog id is \"nope\")"));
    CHECK(has(text(unknown, "hint"), "NumWins"));
    Json big = settle(s.engine, "platform.stats.set('wins', 3000000000)");
    CHECK(big["code"] == "failed");
    CHECK(has(text(big, "message"), "32-bit"));
    expect_clean(s, mock);
}

TEST_CASE("steam services: a daily or weekly leaderboard is one Steam board per period") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    // Day one: the board "Daily Run 2026-10-23" is made with the catalog's order (ascending, numeric) and holds the score.
    set_date(s.engine, "2026-10-23");  // a Friday
    CHECK(settle(s.engine, "platform.leaderboards.submit('daily_run', 61000)")["value"]["best"] == 61000);
    CHECK(mock.called("FindOrCreateLeaderboard Daily Run 2026-10-23 1 1"));
    Json one = settle(s.engine, "platform.leaderboards.entries('daily_run')");
    REQUIRE(one["value"].size() == 1);
    CHECK(one["value"][0]["isPlayer"] == true);
    CHECK(mock.count_calls("FindOrCreateLeaderboard Daily Run 2026-10-23") == 1);  // the handle is kept

    // Day two: another board, empty, and a score worse than yesterday's is this day's best.
    set_date(s.engine, "2026-10-24");
    Json two = settle(s.engine, "platform.leaderboards.entries('daily_run')");
    REQUIRE(two["ok"] == true);
    CHECK(two["value"].size() == 0);
    CHECK(mock.called("FindOrCreateLeaderboard Daily Run 2026-10-24 1 1"));
    CHECK(settle(s.engine, "platform.leaderboards.submit('daily_run', 90000)")["value"]["best"] == 90000);
    CHECK(mock.state()["boards"]["Daily Run 2026-10-23"]["entries"].size() == 1);

    // Back to day one: its board still has its score.
    set_date(s.engine, "2026-10-23");
    CHECK(settle(s.engine, "platform.leaderboards.entries('daily_run')")["value"][0]["score"] == 61000);

    // A weekly board is named after the Monday and keeps its week, Monday to Sunday.
    set_date(s.engine, "2026-10-21");  // a Wednesday
    CHECK(settle(s.engine, "platform.leaderboards.submit('weekly_run', 7)")["value"]["best"] == 7);
    CHECK(mock.called("FindOrCreateLeaderboard Weekly Run 2026-10-19 2 1"));
    set_date(s.engine, "2026-10-25");  // the Sunday of that week
    CHECK(settle(s.engine, "platform.leaderboards.entries('weekly_run')")["value"].size() == 1);
    set_date(s.engine, "2026-10-26");  // the next Monday
    CHECK(settle(s.engine, "platform.leaderboards.entries('weekly_run')")["value"].size() == 0);
    CHECK(mock.called("FindOrCreateLeaderboard Weekly Run 2026-10-26 2 1"));
    CHECK(mock.count_calls("FindOrCreateLeaderboard Weekly Run 2026-10-19") == 1);

    // Weeks of days do not grow the handle cache without bound: every day is one lookup, and the game works on.
    for (int month = 1; month <= 3; ++month)
        for (int day = 1; day <= 28; ++day) {
            char date[16];
            std::snprintf(date, sizeof date, "2027-%02d-%02d", month, day);
            set_date(s.engine, date);
            REQUIRE(settle(s.engine, "platform.leaderboards.entries('daily_run')")["ok"] == true);
        }
    CHECK(mock.count_calls("FindOrCreateLeaderboard Daily Run 2027-") == 84);
    expect_clean(s, mock);
}

TEST_CASE("steam services: leaderboards submit, list and create") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    Json top = settle(s.engine, "platform.leaderboards.entries('feet_board', { range: 'top', count: 2 })");
    REQUIRE(top["ok"] == true);
    REQUIRE(top["value"].size() == 2);
    CHECK(canon(top["value"][0]) ==
          canon(Json::parse(
              R"({"rank":1,"name":"Alice","score":5000,"playerId":"76561198000000002","isPlayer":false})")));
    CHECK(top["value"][1]["name"] == "Bob");

    // A score between Alice and Bob: the player is second, and best is the score.
    Json sub = settle(s.engine, "platform.leaderboards.submit('feet_board', 4000)");
    REQUIRE(sub["ok"] == true);
    CHECK(canon(sub["value"]) == canon(Json::parse(R"({"id":"feet_board","score":4000,"best":4000})")));
    CHECK(mock.called("UploadLeaderboardScore 4000 method 1"));  // keep best
    Json around = settle(s.engine, "platform.leaderboards.entries('feet_board', { range: 'around', count: 3 })");
    REQUIRE(around["value"].size() == 3);
    CHECK(around["value"][0]["name"] == "Alice");
    CHECK(canon(around["value"][1]) ==
          canon(Json::parse(
              R"({"rank":2,"name":"Tester","score":4000,"playerId":"76561198000000001","isPlayer":true})")));
    CHECK(around["value"][2]["name"] == "Bob");

    // A worse score changes nothing and best says what Steam kept.
    Json worse = settle(s.engine, "platform.leaderboards.submit('feet_board', 100)");
    CHECK(canon(worse["value"]) == canon(Json::parse(R"({"id":"feet_board","score":100,"best":4000})")));

    // Friends: the player and the two friends, not Carol.
    Json friends = settle(s.engine, "platform.leaderboards.entries('feet_board', { range: 'friends', count: 10 })");
    REQUIRE(friends["value"].size() == 3);
    CHECK(friends["value"][0]["name"] == "Alice");
    CHECK(friends["value"][2]["name"] == "Bob");
    CHECK(mock.state()["findCalls"] == 1);  // the leaderboard handle is looked up once and kept

    // A leaderboard that does not exist yet is created with the catalog's order, once; its first score is its best.
    Json made = settle(s.engine, "platform.leaderboards.submit('fastest', 61000)");
    REQUIRE(made["ok"] == true);
    CHECK(made["value"]["best"] == 61000);
    CHECK(mock.called("FindOrCreateLeaderboard Fastest 1 1"));  // ascending, numeric
    CHECK(mock.state()["boards"]["Fastest"]["sort"] == 1);
    CHECK(settle(s.engine, "platform.leaderboards.submit('fastest', 59000)")["value"]["best"] == 59000);
    CHECK(mock.count_calls("FindOrCreateLeaderboard Fastest") == 1);

    // When Steam cannot create it the error says where to.
    mock.set(Json{{"createBoards", false}});
    Json ghost = settle(s.engine, "platform.leaderboards.submit('ghost_board', 1)");
    CHECK(ghost["code"] == "unknownId");
    CHECK(has(text(ghost, "message"), "Steam has no leaderboard \"No Such Board\" for app 480"));
    CHECK(has(text(ghost, "hint"), "Feet Traveled"));
    mock.set(Json{{"createBoards", true}});

    // A score Steam cannot hold.
    Json huge = settle(s.engine, "platform.leaderboards.submit('feet_board', 5000000000)");
    CHECK(huge["code"] == "failed");
    CHECK(has(text(huge, "message"), "32-bit"));
    expect_clean(s, mock);
}

TEST_CASE("steam services: cloud saves are <key>.json files") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    Json saved = settle(s.engine, "platform.cloud.save('slot1', { level: 3, name: 'Ana' })");
    REQUIRE(saved["ok"] == true);
    CHECK(saved["value"]["key"] == "slot1");
    CHECK(saved["value"]["bytes"] == static_cast<int>(std::string(R"({"level":3,"name":"Ana"})").size()));
    Json files = mock.state()["files"];
    REQUIRE(files.contains("slot1.json"));
    CHECK(canon(Json::parse(files["slot1.json"].get<std::string>())) ==
          canon(Json::parse(R"({"level":3,"name":"Ana"})")));
    CHECK(canon(settle(s.engine, "platform.cloud.load('slot1')")["value"]) ==
          canon(Json::parse(R"({"level":3,"name":"Ana"})")));
    CHECK(settle(s.engine, "platform.cloud.load('nothing')")["value"].is_null());  // no such key: undefined

    mock.set(Json{{"files", Json{{"slot2.json", "{}"}, {"notes.txt", "not ours"}}}});
    CHECK(canon(settle(s.engine, "platform.cloud.list()")["value"]) ==
          canon(Json::parse(R"(["slot1","slot2"])")));  // only <key>.json files
    CHECK(settle(s.engine, "platform.cloud.remove('slot1')")["ok"] == true);
    CHECK(settle(s.engine, "platform.cloud.remove('slot1')")["ok"] == true);  // removing what is not there is fine
    CHECK(canon(settle(s.engine, "platform.cloud.list()")["value"]) == canon(Json::parse(R"(["slot2"])")));

    mock.set(Json{{"failWrites", true}});
    Json full = settle(s.engine, "platform.cloud.save('slot3', 1)");
    CHECK(full["code"] == "failed");
    CHECK(has(text(full, "message"), "Steam Cloud refused to write \"slot3.json\""));
    mock.set(Json{{"failWrites", false}});

    mock.set(Json{{"cloudApp", false}});
    Json noApp = settle(s.engine, "platform.cloud.save('slot3', 1)");
    CHECK(noApp["code"] == "unavailable");
    CHECK(has(text(noApp, "message"), "Steam Cloud is not enabled for app 480"));
    CHECK(has(text(noApp, "hint"), "App Admin"));
    mock.set(Json{{"cloudApp", true}, {"cloudAccount", false}});
    Json noAccount = settle(s.engine, "platform.cloud.load('slot2')");
    CHECK(noAccount["code"] == "unavailable");
    CHECK(has(text(noAccount, "message"), "turned off for this Steam account"));
    expect_clean(s, mock);
}

// cloud.stat: the size and Steam's own time of a key, without reading its text.
TEST_CASE("steam services: cloud.stat reports the size and the time Steam gives the file") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    // A key that is not there is an answer, not an error.
    Json none = settle(s.engine, "platform.cloud.stat('slot1')");
    REQUIRE(none["ok"] == true);
    CHECK(canon(none["value"]) == canon(Json::parse(R"({"exists":false})")));

    const int size = static_cast<int>(std::string(R"({"level":3})").size());
    REQUIRE(settle(s.engine, "platform.cloud.save('slot1', { level: 3 })")["ok"] == true);
    Json first = settle(s.engine, "platform.cloud.stat('slot1')");
    REQUIRE(first["ok"] == true);
    CHECK(first["value"]["exists"] == true);
    CHECK(first["value"]["size"] == size);
    CHECK(first["value"]["modified"] == 1767225600);  // GetFileTimestamp of "slot1.json"

    // The time is Steam's, per file: a later save of the same key, and another key, have later times.
    REQUIRE(settle(s.engine, "platform.cloud.save('slot1', { level: 30 })")["ok"] == true);
    REQUIRE(settle(s.engine, "platform.cloud.save('slot2', { level: 1 })")["ok"] == true);
    CHECK(settle(s.engine, "platform.cloud.stat('slot1')")["value"]["modified"] == 1767225601);
    CHECK(settle(s.engine, "platform.cloud.stat('slot2')")["value"]["modified"] == 1767225602);
    CHECK(settle(s.engine, "platform.cloud.stat('slot1')")["value"]["size"] == size + 1);

    // A file another computer wrote: whatever time Steam says.
    mock.set(Json{{"files", Json{{"remote.json", "{}"}}}});
    mock.set(Json{{"fileTimes", Json{{"remote.json", 1800000000}}}});
    CHECK(settle(s.engine, "platform.cloud.stat('remote')")["value"]["modified"] == 1800000000);

    CHECK(settle(s.engine, "platform.cloud.remove('slot1')")["ok"] == true);
    CHECK(canon(settle(s.engine, "platform.cloud.stat('slot1')")["value"]) ==
          canon(Json::parse(R"({"exists":false})")));

    mock.set(Json{{"cloudApp", false}});
    Json noApp = settle(s.engine, "platform.cloud.stat('slot2')");
    CHECK(noApp["code"] == "unavailable");
    CHECK(has(text(noApp, "message"), "Steam Cloud is not enabled for app 480"));
    expect_clean(s, mock);
}

TEST_CASE("steam services: purchases are DLC") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    run(s.engine, "globalThis.events = []; platform.on('purchase', (e) => events.push(e)); 0");

    // products(): Steam's DLC list, by the catalog's ids. A product that is not a DLC of the app is left out.
    Json products = settle(s.engine, "platform.purchases.products()");
    REQUIRE(products["ok"] == true);
    REQUIRE(products["value"].size() == 2);
    CHECK(products["value"][0]["id"] == "soundtrack");
    CHECK(products["value"][0]["title"] == "Spacewar Soundtrack");
    CHECK(products["value"][1]["id"] == "skins");
    CHECK(has(s.logs(), "The product \"gems\" is not a DLC of app 480"));
    CHECK(settle(s.engine, "platform.purchases.products(['skins'])")["value"].size() == 1);

    // Already owned: purchased at once. Not owned: the overlay opens Steam's cart and the answer is "pending".
    Json owned = settle(s.engine, "platform.purchases.buy('skins')");
    CHECK(canon(owned["value"]) ==
          canon(Json::parse(R"({"status":"purchased","productId":"skins","transactionId":"dlc-480002"})")));
    Json pending = settle(s.engine, "platform.purchases.buy('soundtrack')");
    CHECK(canon(pending["value"]) == canon(Json::parse(R"({"status":"pending","productId":"soundtrack"})")));
    CHECK(mock.called("ActivateGameOverlayToStore 480001 2"));  // add to cart and show

    // The player buys it in the overlay: Steam's DlcInstalled becomes a purchase event with the catalog's id.
    mock.fire("dlc", Json{{"appId", 480001}});
    pump(s.engine);
    Json events = run(s.engine, "events");
    REQUIRE(events.size() == 1);
    CHECK(canon(events[0]) ==
          canon(Json::parse(
              R"({"status":"purchased","productId":"soundtrack","transactionId":"dlc-480001","receipt":""})")));
    CHECK(settle(s.engine, "platform.purchases.finish('dlc-480001')")["ok"] == true);  // nothing to finish on Steam

    Json restored = settle(s.engine, "platform.purchases.restore()");
    REQUIRE(restored["value"].size() == 2);
    CHECK(restored["value"][0]["productId"] == "soundtrack");
    CHECK(canon(restored["value"][1]) == canon(Json::parse(R"({"productId":"skins","transactionId":"dlc-480002"})")));

    // What Steam cannot sell from a game.
    Json gems = settle(s.engine, "platform.purchases.buy('gems')");
    CHECK(gems["code"] == "unavailable");
    CHECK(has(text(gems, "message"), "Steam cannot sell the consumable \"gems\""));
    CHECK(has(text(gems, "hint"), "ISteamMicroTxn"));
    Json pass = settle(s.engine, "platform.purchases.buy('pass')");
    CHECK(pass["code"] == "unavailable");
    CHECK(has(text(pass, "message"), "subscription \"pass\""));
    Json missing = settle(s.engine, "platform.purchases.buy('missing')");
    CHECK(missing["code"] == "unknownId");
    CHECK(has(text(missing, "message"), "Steam lists no DLC 480999 for app 480"));
    CHECK(has(text(missing, "hint"), "App Admin > DLC"));
    Json noid = settle(s.engine, "platform.purchases.buy('noid')");
    CHECK(noid["code"] == "unknownId");
    CHECK(has(text(noid, "message"), "has no DLC app id for Steam"));
    CHECK(has(text(noid, "hint"), "ids.steam"));
    expect_clean(s, mock);
}

std::string hex_of_text(const std::string& text) {
    static const char digits[] = "0123456789abcdef";
    std::string out;
    for (unsigned char c : text) {
        out.push_back(digits[c >> 4]);
        out.push_back(digits[c & 15]);
    }
    return out;
}

TEST_CASE("steam services: microtransactions give a session ticket and turn the overlay's answer into a purchase") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    run(s.engine, "globalThis.events = []; platform.on('purchase', (e) => events.push(e)); 0");

    // integrity.token: the session ticket as hex, made for the challenge as its identity.
    const std::string challenge = "AAAAAAAAAAAAAAAAAAAAAA";
    Json token = settle(s.engine, "platform.integrity.token('" + challenge + "')");
    REQUIRE(token["ok"] == true);
    CHECK(token["value"]["token"] == hex_of_text("ticket:" + challenge));
    CHECK(mock.called("GetAuthTicketForWebApi " + challenge));

    mock.set(Json{{"refuseTicket", true}});
    Json refused = settle(s.engine, "platform.integrity.token('" + challenge + "')");
    CHECK(refused["code"] == "failed");
    mock.set(Json{{"loggedOn", false}});
    CHECK(settle(s.engine, "platform.integrity.token('" + challenge + "')")["code"] == "notSignedIn");
    mock.set(Json{{"refuseTicket", false}, {"loggedOn", true}, {"ticketResult", 3}});
    Json offline = settle(s.engine, "platform.integrity.token('" + challenge + "')");
    CHECK(offline["code"] == "network");
    mock.set(Json{{"ticketResult", 1}});

    // expectOrder: arguments are checked.
    for (const char* bad : {"plugins.steam.expectOrder('12')", "plugins.steam.expectOrder('abc', '480003')",
                            "plugins.steam.expectOrder('123', '')"}) {
        Json threw = run(s.engine, std::string("try { ") + bad + "; 'no' } catch (e) { String(e.message) }");
        CHECK_MESSAGE(has(threw.get<std::string>(), "expectOrder"), bad);
    }

    // An announced order the player approves is a purchase of its item (the catalog's ids.steam maps it to "gems"), with
    // the order id as the transaction and the receipt the validator checks.
    CHECK(run(s.engine, "plugins.steam.expectOrder('1234567890123456789', '480003')").is_null());
    mock.fire("microTxn", Json{{"orderId", "1234567890123456789"}, {"authorized", true}});
    pump(s.engine);
    Json events = run(s.engine, "events");
    REQUIRE(events.size() == 1);
    CHECK(canon(events[0]) ==
          canon(Json::parse(R"({"status":"purchased","productId":"gems","transactionId":"1234567890123456789",
                                "receipt":"1234567890123456789"})")));

    // The same order is not announced again: a second answer is ignored (with one warning).
    const std::uint64_t seq = log_last_seq();
    mock.fire("microTxn", Json{{"orderId", "1234567890123456789"}, {"authorized", true}});
    pump(s.engine);
    CHECK(run(s.engine, "events").size() == 1);
    CHECK(has(logs_since(seq), "did not announce"));

    // Declined, and an order of another app.
    run(s.engine, "plugins.steam.expectOrder('42', '480003')");
    mock.fire("microTxn", Json{{"orderId", "42"}, {"appId", 999}, {"authorized", true}});
    pump(s.engine);
    CHECK(run(s.engine, "events").size() == 1);
    mock.fire("microTxn", Json{{"orderId", "42"}, {"authorized", false}});
    pump(s.engine);
    events = run(s.engine, "events");
    REQUIRE(events.size() == 2);
    CHECK(events[1]["status"] == "failed");
    CHECK(events[1]["productId"] == "gems");
    CHECK(events[1]["transactionId"] == "42");
    CHECK(events[1]["code"] == "cancelled");
    expect_clean(s, mock);
}

TEST_CASE(
    "steam services: a session ticket is cancelled when it expires and when Steam never answers, never when the next "
    "one is made") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    // Every ticket stays valid for the server (the purchase gate, the wallet and the game each hold their own): a second
    // ticket does not cancel the first (handles count from 7001 after a reset).
    CHECK(settle(s.engine, "platform.integrity.token('challenge-first-0000000')")["ok"] == true);
    CHECK(settle(s.engine, "platform.integrity.token('challenge-second-0000000')")["ok"] == true);
    CHECK_FALSE(mock.called("CancelAuthTicket 7001"));
    CHECK_FALSE(mock.called("CancelAuthTicket 7002"));

    // A ticket whose answer carries an error is cancelled at once (7003); the live ones stay.
    mock.set(Json{{"ticketResult", 3}});
    CHECK(settle(s.engine, "platform.integrity.token('challenge-offline-0000000')")["code"] == "network");
    CHECK(mock.called("CancelAuthTicket 7003"));
    CHECK_FALSE(mock.called("CancelAuthTicket 7001"));
    CHECK_FALSE(mock.called("CancelAuthTicket 7002"));
    mock.set(Json{{"ticketResult", 1}});

    // Steam never sends the callback: the request is rejected and the ticket cancelled after the wait (shortened here).
    mock.set(Json{{"holdTicket", true}});
    set_environment("FA_STEAM_TICKET_WAIT_MS", "1");
    Json silent = settle(s.engine, "platform.integrity.token('challenge-silent-0000000')", 5000);
    clear_environment("FA_STEAM_TICKET_WAIT_MS");
    mock.set(Json{{"holdTicket", false}});
    CHECK(silent["code"] == "network");
    CHECK(mock.called("CancelAuthTicket 7004"));

    // Each live ticket is cancelled once its lifetime is over (shortened here), and only once.
    set_environment("FA_STEAM_TICKET_LIVE_MS", "1");
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
    pump(s.engine);
    clear_environment("FA_STEAM_TICKET_LIVE_MS");
    CHECK(mock.count_calls("CancelAuthTicket 7001") == 1);
    CHECK(mock.count_calls("CancelAuthTicket 7002") == 1);
    pump(s.engine);
    CHECK(mock.count_calls("CancelAuthTicket 7001") == 1);
    CHECK(mock.count_calls("CancelAuthTicket 7002") == 1);
    expect_clean(s, mock);
}

TEST_CASE("steam services: at most 64 session tickets are live, the oldest is cancelled past that") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    // Handles count from 7001 after a reset: the first 64 tickets (7001..7064) stay valid.
    for (int i = 0; i < 64; ++i)
        CHECK(settle(s.engine, "platform.integrity.token('challenge-cap-" + std::to_string(i) + "-0000000')")["ok"] ==
              true);
    for (int handle = 7001; handle <= 7064; ++handle)
        CHECK_FALSE(mock.called("CancelAuthTicket " + std::to_string(handle)));
    // The 65th ends the oldest (7001) and nothing else.
    CHECK(settle(s.engine, "platform.integrity.token('challenge-cap-64-0000000')")["ok"] == true);
    CHECK(mock.count_calls("CancelAuthTicket 7001") == 1);
    for (int handle = 7002; handle <= 7065; ++handle)
        CHECK_FALSE(mock.called("CancelAuthTicket " + std::to_string(handle)));
    // The 66th ends the next oldest (7002).
    CHECK(settle(s.engine, "platform.integrity.token('challenge-cap-65-0000000')")["ok"] == true);
    CHECK(mock.count_calls("CancelAuthTicket 7001") == 1);
    CHECK(mock.count_calls("CancelAuthTicket 7002") == 1);
    CHECK_FALSE(mock.called("CancelAuthTicket 7003"));
    // Expire what is left, so the next test starts with no live ticket in the shared backend.
    set_environment("FA_STEAM_TICKET_LIVE_MS", "1");
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
    pump(s.engine);
    clear_environment("FA_STEAM_TICKET_LIVE_MS");
    expect_clean(s, mock);
}

TEST_CASE("steam services: overlay, presence and the events Steam sends") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    CHECK(settle(s.engine, "platform.overlay.open('achievements')")["ok"] == true);
    CHECK(mock.called("ActivateGameOverlay Achievements"));
    CHECK(settle(s.engine, "platform.overlay.open('friends')")["ok"] == true);
    CHECK(mock.called("ActivateGameOverlay Friends"));
    CHECK(settle(s.engine, "platform.overlay.open('leaderboards')")["ok"] == true);
    CHECK(mock.called("ActivateGameOverlayToWebPage https://steamcommunity.com/stats/480/leaderboards/ 0"));
    CHECK(settle(s.engine, "platform.overlay.open('store', 'soundtrack')")["ok"] == true);
    CHECK(mock.called("ActivateGameOverlayToStore 480001 0"));
    CHECK(settle(s.engine, "platform.overlay.open('store')")["ok"] == true);
    CHECK(mock.called("ActivateGameOverlayToStore 480 0"));  // the game's own store page
    mock.set(Json{{"overlayEnabled", false}});
    Json off = settle(s.engine, "platform.overlay.open('friends')");
    CHECK(off["code"] == "unavailable");
    CHECK(has(text(off, "message"), "The Steam overlay is not available"));
    CHECK(has(text(off, "hint"), "Enable the Steam Overlay"));
    mock.set(Json{{"overlayEnabled", true}});

    // Presence: set() replaces what friends see, "" clears it.
    CHECK(settle(s.engine, "platform.presence.set('In a match', { score: '5', connect: '+connect 1.2.3.4' })")["ok"] ==
          true);
    CHECK(canon(mock.state()["presence"]) ==
          canon(Json::parse(R"({"status":"In a match","score":"5","connect":"+connect 1.2.3.4"})")));
    CHECK(settle(s.engine, "platform.presence.set('In the menu')")["ok"] == true);
    CHECK(canon(mock.state()["presence"]) == canon(Json::parse(R"({"status":"In the menu"})")));
    Json tooLong = settle(s.engine, "platform.presence.set('x', { note: '" + std::string(300, 'a') + "' })");
    CHECK(tooLong["code"] == "failed");
    CHECK(has(text(tooLong, "message"), "too long for Steam"));
    CHECK(canon(mock.state()["presence"]) == canon(Json::parse(R"({"status":"In the menu"})")));  // nothing changed
    CHECK(settle(s.engine, "platform.presence.set('')")["ok"] == true);
    CHECK(mock.state()["presence"] == Json::object());

    // Events: the overlay opening and closing, and the connection to Steam.
    run(s.engine, "globalThis.events = []; platform.on('overlay', (e) => events.push(['overlay', e.open]));"
                  "platform.on('player', (p) => events.push(['player', p.signedIn, p.name])); 0");
    mock.fire("overlay", Json{{"active", true}});
    mock.fire("overlay", Json{{"active", false}});
    mock.fire("disconnected");
    pump(s.engine);
    CHECK(canon(run(s.engine, "events")) ==
          canon(Json::parse(R"([["overlay",true],["overlay",false],["player",false,"Tester"]])")));
    CHECK(run(s.engine, "platform.player.signedIn") == false);
    mock.fire("connected");
    pump(s.engine);
    CHECK(run(s.engine, "platform.player.signedIn") == true);
    expect_clean(s, mock);
}

// Remote Play Together: ISteamRemotePlay describes a session while it is connected; the disconnect callback carries only the
// id, so the plugin keeps the description to put in the event.
TEST_CASE("steam services: Remote Play guests are listed, and their coming and going is announced") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    const Json scene = run(s.engine, "scene.current");  // the events below belong to this scene

    CHECK(run(s.engine, "platform.has('remotePlay')") == true);
    Json nobody = settle(s.engine, "platform.remotePlay.sessions()");
    REQUIRE(nobody["ok"] == true);
    CHECK(nobody["value"] == Json::array());

    run(s.engine, "globalThis.guests = []; platform.on('remotePlay', (e) => guests.push([e.status, e.session.id, "
                  "e.session.guestName ?? null, "
                  "e.session.formFactor ?? null])); 0");
    mock.fire("remotePlayConnect", Json{{"id", 7},
                                        {"steamId", "76561198000000002"},
                                        {"device", "Pixel 9"},
                                        {"formFactor", 1},
                                        {"width", 2400},
                                        {"height", 1080}});
    mock.fire("remotePlayConnect", Json{{"id", 8},
                                        {"steamId", "76561198000000003"},
                                        {"device", "Living room"},
                                        {"formFactor", 4},
                                        {"width", 0},
                                        {"height", 0}});
    pump(s.engine);
    CHECK(canon(run(s.engine, "guests")) ==
          canon(Json::parse(R"([["connected",7,"Alice","phone"],["connected",8,"Bob","tv"]])")));

    Json listed = settle(s.engine, "platform.remotePlay.sessions()");
    REQUIRE(listed["ok"] == true);
    CHECK(canon(listed["value"]) == canon(Json::parse(R"([
              {"id":7,"guestName":"Alice","guestId":"76561198000000002","deviceName":"Pixel 9","formFactor":"phone",
               "resolution":{"width":2400,"height":1080}},
              {"id":8,"guestName":"Bob","guestId":"76561198000000003","deviceName":"Living room","formFactor":"tv",
               "resolution":null}])")));

    // The guest has already gone when the callback arrives: the event still carries what the plugin saw while connected.
    run(s.engine, "guests.length = 0; 0");
    mock.fire("remotePlayDisconnect", Json{{"id", 7}});
    pump(s.engine);
    CHECK(canon(run(s.engine, "guests")) == canon(Json::parse(R"([["disconnected",7,"Alice","phone"]])")));
    Json after = settle(s.engine, "platform.remotePlay.sessions()");
    REQUIRE(after["value"].size() == 1);
    CHECK(after["value"][0]["id"] == 8);

    // A session id Steam never announced: the event says only who left.
    run(s.engine, "guests.length = 0; 0");
    mock.fire("remotePlayDisconnect", Json{{"id", 99}});
    pump(s.engine);
    CHECK(canon(run(s.engine, "guests")) == canon(Json::parse(R"([["disconnected",99,null,null]])")));

    // Every ESteamDeviceFormFactor, and one this plugin does not know.
    mock.fire("remotePlayDisconnect", Json{{"id", 8}});
    int next = 20;
    for (int form : {0, 1, 2, 3, 4, 5, 9}) mock.fire("remotePlayConnect", Json{{"id", next++}, {"formFactor", form}});
    pump(s.engine);
    Json forms = settle(s.engine, "platform.remotePlay.sessions().then((list) => list.map((g) => g.formFactor))");
    CHECK(canon(forms["value"]) ==
          canon(Json::parse(R"(["unknown","phone","tablet","computer","tv","vr","unknown"])")));
    CHECK(run(s.engine, "scene.current") == scene);
    expect_clean(s, mock);
}

TEST_CASE("steam services: failures on the way are answered once, and strays are harmless") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);

    // Steam cannot deliver the answer (the connection to its servers failed).
    mock.set(Json{{"failNext", 1}});
    Json network = settle(s.engine, "platform.leaderboards.entries('feet_board')");
    CHECK(network["code"] == "network");
    CHECK(has(text(network, "message"), "connection to Steam's servers failed"));

    // Steam refuses to start the call at all.
    mock.set(Json{{"refuseNext", 1}});
    Json refused = settle(s.engine, "platform.leaderboards.entries('feet_board')");
    CHECK(refused["code"] == "failed");
    CHECK(has(text(refused, "message"), "Steam refused to start the request"));

    // The result takes a while: the promise waits, then the next frames deliver it.
    mock.set(Json{{"hold", true}});
    run(s.engine, "globalThis.late = []; platform.leaderboards.entries('feet_board', { count: 1 }).then((r) => "
                  "late.push(r.length)); 0");
    pump(s.engine, 3);
    CHECK(run(s.engine, "late.length") == 0);
    CHECK(s.engine.platform_services()->pending() == 1);
    mock.call(Json{{"op", "release"}});
    pump(s.engine, 4);
    CHECK(canon(run(s.engine, "late")) == canon(Json::parse("[1]")));

    // An answer for a call the plugin never made does nothing, and the callbacks it does not use are skipped.
    mock.fire("stray");
    pump(s.engine);
    CHECK(settle(s.engine, "platform.stats.get('wins')")["ok"] == true);
    expect_clean(s, mock);
}

TEST_CASE("steam services: an answer that arrives after the engine is gone does nothing") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    {
        Session gone(game);
        mock.set(Json{{"hold", true}});
        run(gone.engine, "platform.leaderboards.entries('feet_board').catch(() => {}); 0");
    }  // the engine ends with the request unanswered
    mock.call(Json{{"op", "release"}});
    Session s(game);
    pump(s.engine,
         4);  // the next engine's frames pump the old call's result: the plugin answers a request nobody waits for
    CHECK(settle(s.engine, "platform.stats.get('wins')")["ok"] == true);
    expect_clean(s, mock);
}

// ================================================================================================ steam legacy =====
// A library of SDK 1.58 to 1.60: no SteamAPI_InitFlat, older interface versions, and stats that arrive after a request.
TEST_CASE("steam legacy: an older library works, and requests wait for the stats") {
    clear_environment("SteamAppId");
    clear_environment("SteamGameId");
    SteamGame game(Library::Legacy, "");
    Mock& mock = *game.mock;
    mock.set(Json{{"failStats", true}});  // the first load of the stats fails
    // A guest was connected before the game started: no callback announces it, but the sessions list it.
    mock.set(Json{{"guests", Json::array({Json{{"id", 3},
                                               {"steamId", "76561198000000003"},
                                               {"device", "Steam Deck"},
                                               {"formFactor", 3},
                                               {"width", 1280},
                                               {"height", 800}}})}});
    Session s(game);
    CHECK(run(s.engine, "platform.backend") == "steam");
    CommandResult status = s.engine.commands().call("steam.status");
    REQUIRE(status.ok);
    CHECK(has(status.result["interfaces"].get<std::string>(), "ISteamUserStats v012"));
    CHECK(has(status.result["interfaces"].get<std::string>(), "ISteamFriends v017"));
    CHECK(has(status.result["interfaces"].get<std::string>(), "ISteamApps v008"));
    CHECK(
        has(status.result["interfaces"].get<std::string>(), "ISteamRemotePlay v001"));  // the older SDK's only version
    CHECK(status.result["statsLoaded"] == false);  // asked for at start, not here yet
    CHECK(mock.count_calls("RequestCurrentStats") == 1);

    // The stats failed to load: the request that waited for them rejects with why, and the next one asks again.
    Json failed = settle(s.engine, "platform.achievements.unlock('first_win')");
    CHECK(failed["ok"] == false);
    CHECK(failed["code"] == "network");
    CHECK(has(text(failed, "message"), "Steam could not load the player's stats"));
    mock.set(Json{{"failStats", false}});
    Json ok = settle(s.engine, "platform.achievements.unlock('first_win')");
    REQUIRE(ok["ok"] == true);
    CHECK(ok["value"]["newly"] == true);
    CHECK(mock.count_calls("RequestCurrentStats") == 2);
    CHECK(mock.state()["achievements"]["ACH_WIN_ONE_GAME"] == true);

    CHECK(run(s.engine, "platform.has('remotePlay')") == true);
    Json early = settle(s.engine, "platform.remotePlay.sessions()");
    REQUIRE(early["ok"] == true);
    REQUIRE(early["value"].size() == 1);
    CHECK(early["value"][0]["guestName"] == "Bob");
    CHECK(early["value"][0]["deviceName"] == "Steam Deck");
    CHECK(early["value"][0]["formFactor"] == "computer");

    // Things that need no stats work, and the older interfaces are called with their own pointers (the mock checks).
    CHECK(settle(s.engine, "platform.purchases.products()")["value"].size() == 2);
    CHECK(settle(s.engine, "platform.overlay.open('friends')")["ok"] == true);
    Json state = mock.state();
    CHECK(state["violations"].empty());
    CHECK(state["inits"] == 1);
    CHECK(s.engine.platform_services()->pending() == 0);
}

// ================================================================================================ steam future =====
TEST_CASE("steam future: a library of a newer SDK is refused with the supported range, and the game falls back") {
    SteamGame game(Library::Future, "");
    Session s(game, "");  // the way `factoria run` starts: factoria.json platform.backend names the plugin
    const std::string logs = s.logs();
    CHECK(has(logs, "has none of the interface accessors this plugin can use"));
    // It says which versions were tried: the ones it was checked against, then the window above them.
    CHECK(has(logs,
              "SteamAPI_SteamUserStats_v013, SteamAPI_SteamUserStats_v012; newer: SteamAPI_SteamUserStats_v014 to "
              "SteamAPI_SteamUserStats_v018"));
    CHECK(has(logs, "SteamAPI_SteamUtils_v010; newer: SteamAPI_SteamUtils_v011 to SteamAPI_SteamUtils_v015"));
    CHECK(has(logs, "Steamworks SDK 1.58 to 1.64"));
    CHECK(has(logs, "plugin 'steam' is not loaded"));
    CHECK(has(logs, "factoria.json platform.backend names the plugin 'steam', which did not load"));
    CHECK(run(s.engine, "platform.backend") == "fake");
    CHECK(run(s.engine, "platform.has('purchases')") == true);  // the fake's
    CHECK(game.mock->state()["inits"] == 0);                    // Steam was never started
    CommandResult info = s.engine.commands().call("engine.info");
    REQUIRE(info.ok);
    bool listed = false;
    for (const Json& p : info.result["startupProblems"])
        listed = listed || has(p.get<std::string>(), "plugin 'steam' is not loaded");
    CHECK(listed);
}

// =========================================================================================== steam without library =====
TEST_CASE("steam without library: the missing redistributable is explained, the game falls back") {
    SteamGame game(Library::None, "480");
    {
        Session s(game, "");
        const std::string logs = s.logs();
        CHECK(has(logs, (std::string("The Steamworks library ") + kLibraryFile + " was not found").c_str()));
        CHECK(has(logs, "partner.steamgames.com"));
        CHECK(has(logs, "platform.add_backend"));
        CHECK(has(logs, "fake platform backend in development"));
        // The plugin is meant to be optional: Valve's library missing is a warning, not an ERROR.
        CHECK_MESSAGE(errors_since(s.seq).empty(), errors_since(s.seq));
        CHECK(run(s.engine, "platform.backend") == "fake");
        CHECK(run(s.engine, "platform.has('achievements')") == true);
    }
    {
        // An exported game has no fake store: it runs without platform services.
        Session shipped(game, "", "none");
        CHECK(run(shipped.engine, "platform.backend") == "none");
        CHECK(run(shipped.engine, "platform.has('achievements')") == false);
        Json r = settle(shipped.engine, "platform.achievements.unlock('first_win')");
        CHECK(r["code"] == "unavailable");
    }
}

// ============================================================================================ steam not running =====
TEST_CASE("steam not running: Steam is not started, the message says what to do, the game falls back") {
    SteamGame game(Library::Current, "480");
    game.mock->set(Json{{"initMode", "norunning"}});
    {
        Session s(game, "");
        const std::string logs = s.logs();
        CHECK(has(logs, "Steam did not start"));
        CHECK(has(logs, "Steam is not running, or the game has no app id"));
        CHECK(has(logs, "Start the Steam client and sign in"));
        CHECK(has(logs, "steam_appid.txt holding 480"));
        CHECK(has(logs, "the fake platform backend in development, none in an exported game"));
        CHECK(has(logs, "The app id came from steam_appid.txt in "));
        CHECK_MESSAGE(errors_since(s.seq).empty(), errors_since(s.seq));  // Steam not running is no error either
        CHECK(run(s.engine, "platform.backend") == "fake");
        CHECK(game.mock->state()["inits"] == 0);
    }
    {
        Session shipped(game, "", "none");
        CHECK(run(shipped.engine, "platform.backend") == "none");
        CHECK(run(shipped.engine, "platform.has('purchases')") == false);
    }
}

// ============================================================================================ steam lobbies =====
// net.lobby.* on Steam's lobbies (lobby.cpp): the engine's own client, the plugin, and the mock's ISteamMatchmaking with
// other players' lobbies and members put there by the test.
namespace {

const char* const kMe = "76561198000000001";
const char* const kAlice = "76561198000000002";
const char* const kBob = "76561198000000003";

u32 low32(const char* steamId) { return static_cast<u32>(std::stoull(steamId)); }

// The lobby of the mock this player is in, with its id; null when in none.
Json my_lobby(Mock& mock) {
    const Json state = mock.state();
    for (const auto& [id, lobby] : state["lobbies"].items())
        for (const Json& member : lobby["members"])
            if (member == kMe) {
                Json out = lobby;
                out["id"] = id;
                return out;
            }
    return Json();
}

// What another player does in a lobby; "" makes a new one. Answers its id.
std::string other(Mock& mock, const std::string& lobby, Json what) {
    what["op"] = "lobby";
    if (!lobby.empty()) what["lobby"] = lobby;
    return mock.call(what)["lobby"].get<std::string>();
}

void listen(Session& s) {
    run(s.engine, "globalThis.heard = []; globalThis.last = {};"
                  "for (const name of ['netLobby', 'netLobbyChat', 'netLobbyLeft', 'netLobbyStarted', 'netInvite'])"
                  "  game.on(name, (e) => { last[name] = e;"
                  "    heard.push(name === 'netLobby' ? 'lobby ' + e.lobby.members.length"
                  "      : name === 'netLobbyChat' ? 'chat ' + e.name + ' ' + e.text"
                  "      : name === 'netLobbyLeft' ? 'left ' + e.reason : name); }); 0");
}

Json heard(Session& s) {
    pump(s.engine, 4);
    return run(s.engine, "const out = heard.slice(); heard.length = 0; out");
}

// The answer of a lobby request that must succeed.
Json ok(Session& s, const std::string& expression) {
    Json done = settle(s.engine, expression, 30);
    REQUIRE_MESSAGE(done["ok"] == true, expression << " -> " << done.dump());
    return done["value"];
}

std::string refusal_of(Session& s, const std::string& expression) {
    Json done = settle(s.engine, expression, 30);
    REQUIRE_MESSAGE(done["ok"] == false, expression << " -> " << done.dump());
    return text(done, "message");
}

bool contains(const Json& list, const std::string& entry) {
    return std::find(list.begin(), list.end(), Json(entry)) != list.end();
}

// A lobby of Bob's for this game and version (read from one the game makes and leaves).
std::string lobby_of_bob(Session& s, Mock& mock, const char* code, int limit = 4) {
    ok(s, "net.lobby.create()");
    const Json mine = my_lobby(mock);
    const Json game = mine["data"]["fa_game"], version = mine["data"]["fa_version"];
    ok(s, "net.lobby.leave()");
    const std::string id = other(mock, "",
                                 Json{{"limit", limit},
                                      {"data",
                                       {{"fa_game", game},
                                        {"fa_version", version},
                                        {"fa_public", "1"},
                                        {"fa_code", code},
                                        {"fa_name", "Bob's"},
                                        {"fa_data", R"({"mode":"duel"})"},
                                        {"fa_d_mode", R"("duel")"}}},
                                      {"member", {{"steamId", kBob}, {"data", {{"fa_name", "Bob"}}}}}});
    heard(s);
    return id;
}

}  // namespace

TEST_CASE("steam services: a lobby of Steam's is made, changed, talked in and left") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    CHECK(has(s.engine.commands().call("steam.status").result["interfaces"].get<std::string>(),
              "ISteamMatchmaking v009"));
    listen(s);

    const Json made = ok(s, "net.lobby.create({name: 'Night', maxPlayers: 4, player: 'Ana', data: {mode: 'duel'}})");
    const Json lobby = made["lobby"];
    CHECK(lobby["name"] == "Night");
    CHECK(lobby["maxPlayers"] == 4);
    CHECK(lobby["public"] == true);
    CHECK(lobby["data"]["mode"] == "duel");
    CHECK(text(lobby, "code").size() == 6);
    CHECK(made["you"] == low32(kMe));
    CHECK(lobby["owner"] == low32(kMe));
    REQUIRE(lobby["members"].size() == 1);
    CHECK(lobby["members"][0]["name"] == "Ana");
    Json steam = my_lobby(mock);
    CHECK(steam["type"] == 2);
    CHECK(steam["owner"] == kMe);
    CHECK(steam["data"]["fa_name"] == "Night");
    CHECK(steam["data"]["fa_d_mode"] == "\"duel\"");
    CHECK(steam["memberData"][kMe]["fa_name"] == "Ana");
    const std::string id = steam["id"].get<std::string>();
    Json presence = mock.state()["presence"];
    CHECK(presence["connect"] == "+connect_lobby " + id);
    CHECK(presence["steam_player_group"] == id);
    CHECK(presence["steam_player_group_size"] == "1");

    // The game's own rich presence keeps the way into the lobby.
    CHECK(settle(s.engine, "platform.presence.set('Waiting')")["ok"] == true);
    CHECK(mock.state()["presence"]["connect"] == "+connect_lobby " + id);
    CHECK(mock.state()["presence"]["status"] == "Waiting");

    // Another player: what they say about themselves is checked, and Steam's name stands in for a name that is not one.
    heard(s);
    other(mock, id, Json{{"member", {{"steamId", kBob}, {"data", {{"fa_name", "a\nb"}, {"fa_data", "[1]"}}}}}});
    CHECK(contains(heard(s), "lobby 2"));
    Json members = run(s.engine, "last.netLobby.lobby.members");
    CHECK(members[1]["name"] == "Bob");
    CHECK(members[1]["data"].empty());
    CHECK(members[1]["ready"] == false);
    CHECK(mock.state()["presence"]["steam_player_group_size"] == "2");
    other(mock, id, Json{{"member", {{"steamId", kBob}, {"data", {{"fa_ready", "1"}}}}}});
    heard(s);
    CHECK(run(s.engine, "last.netLobby.lobby.members[1].ready") == true);

    ok(s, "net.lobby.chat('hi')");
    CHECK(contains(heard(s), "chat Ana hi"));
    other(mock, id, Json{{"chat", {{"steamId", kBob}, {"text", "hello"}}}});
    other(mock, id, Json{{"chat", {{"steamId", kBob}, {"text", std::string(600, 'x')}}}});  // too long: dropped
    const Json said = heard(s);
    CHECK(said.size() == 1);
    CHECK(contains(said, "chat Player hello"));  // the name Bob gave is not one

    ok(s, "net.lobby.setData({name: 'Day', public: false, data: {level: 2}})");
    heard(s);
    steam = my_lobby(mock);
    CHECK(steam["type"] == 3);
    CHECK(steam["data"]["fa_name"] == "Day");
    CHECK(steam["data"]["fa_d_level"].get<std::string>().rfind('2', 0) == 0);
    CHECK_FALSE(steam["data"].contains("fa_d_mode"));
    CHECK(run(s.engine, "last.netLobby.lobby.public") == false);
    CHECK(run(s.engine, "last.netLobby.lobby.data.level") == 2);
    ok(s, "net.lobby.setReady()");
    CHECK(my_lobby(mock)["memberData"][kMe]["fa_ready"] == "1");

    // Invitations: the overlay's dialog, a friend, and what is not a SteamID.
    Json invite = ok(s, "net.lobby.invite()");
    CHECK(invite["invite"] == "+connect_lobby " + id);
    CHECK(invite["sent"] == true);
    CHECK(mock.called("ActivateGameOverlayInviteDialog " + id));
    mock.set(Json{{"overlayEnabled", false}});
    CHECK(ok(s, "net.lobby.invite()")["sent"] == false);
    CHECK(mock.count_calls("ActivateGameOverlayInviteDialog") == 1);
    CHECK(ok(s, std::string("net.lobby.invite('") + kAlice + "')")["sent"] == true);
    CHECK(mock.called("InviteUserToLobby " + id + " " + kAlice));
    CHECK(has(refusal_of(s, "net.lobby.invite('Alice')"), "SteamID"));

    // Steam has no kick: the owner says who is out, and their plugin leaves.
    heard(s);
    ok(s, "net.lobby.kick(" + std::to_string(low32(kBob)) + ")");
    CHECK(contains(heard(s), "lobby 1"));
    CHECK(my_lobby(mock)["data"]["fa_kicked"] == std::to_string(low32(kBob)));
    CHECK(has(refusal_of(s, "net.lobby.kick(12345)"), "no such member"));

    ok(s, "net.lobby.leave()");
    CHECK(mock.called("LeaveLobby " + id));
    presence = mock.state()["presence"];
    CHECK(presence.value("connect", std::string()).empty());
    CHECK(presence["status"] == "Waiting");

    // The owner starts the game: the way in is written for the members, the lobby takes nobody else, the owner leaves it.
    ok(s, "net.lobby.create()");
    const std::string started = my_lobby(mock)["id"].get<std::string>();
    other(mock, started, Json{{"member", {{"steamId", kBob}}}});
    heard(s);
    ok(s, "net.lobby.start({port: 0, address: '127.0.0.1', advertise: '127.0.0.1:9'})");
    const Json after = mock.state()["lobbies"][started];
    CHECK(after["joinable"] == false);
    CHECK(has(after["data"]["fa_start"].get<std::string>(), "127.0.0.1:9"));
    CHECK(after["members"].size() == 1);
    CHECK_FALSE(contains(heard(s), "left disconnected"));
    CHECK(run(s.engine, "net.lobby.info().lobby") == Json(nullptr));
    run(s.engine, "net.leave(); 0");
    pump(s.engine);
    expect_clean(s, mock);
}

TEST_CASE("steam services: lobbies of other players are listed and joined by code, id, invitation and quick match") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    listen(s);
    const std::string bob = lobby_of_bob(s, mock, "ABC234");

    Json listed = ok(s, "net.lobby.list()")["lobbies"];
    REQUIRE(listed.size() == 1);
    CHECK(listed[0]["name"] == "Bob's");
    CHECK(listed[0]["code"] == "ABC234");
    CHECK(listed[0]["players"] == 1);
    CHECK(listed[0]["maxPlayers"] == 4);
    CHECK(listed[0]["data"]["mode"] == "duel");
    CHECK(ok(s, "net.lobby.list({filter: {mode: 'duel'}})")["lobbies"].size() == 1);
    CHECK(ok(s, "net.lobby.list({filter: {mode: 'race'}})")["lobbies"].empty());

    Json joined = ok(s, "net.lobby.join('abc234', {player: 'Ana'})");
    CHECK(joined["lobby"]["owner"] == low32(kBob));
    CHECK(joined["you"] == low32(kMe));
    CHECK(joined["lobby"]["members"].size() == 2);
    CHECK(my_lobby(mock)["id"] == bob);
    CHECK(has(refusal_of(s, "net.lobby.setData({name: 'mine'})"), "owner"));
    ok(s, "net.lobby.leave()");

    const std::string entry = std::to_string(listed[0]["id"].get<int>());
    CHECK(ok(s, "net.lobby.join(" + entry + ")")["lobby"]["name"] == "Bob's");
    ok(s, "net.lobby.leave()");
    CHECK(ok(s, "net.lobby.join({invite: '+connect_lobby " + bob + "'})")["lobby"]["name"] == "Bob's");
    ok(s, "net.lobby.leave()");

    CHECK(has(refusal_of(s, "net.lobby.join('ZZZ999')"), "no such lobby"));
    CHECK(has(refusal_of(s, "net.lobby.join({invite: 'lobby:ABC234'})"), "not an invitation of Steam"));
    CHECK(has(refusal_of(s, "net.lobby.join('+connect_lobby 7')"), "no such lobby"));
    other(mock, bob, Json{{"limit", 1}});
    CHECK(has(refusal_of(s, "net.lobby.join('+connect_lobby " + bob + "')"), "full"));
    other(mock, bob, Json{{"limit", 4}, {"data", {{"fa_kicked", std::to_string(low32(kMe))}}}});
    CHECK(has(refusal_of(s, "net.lobby.join('ABC234')"), "put out"));
    CHECK(my_lobby(mock).is_null());
    other(mock, bob, Json{{"data", {{"fa_kicked", ""}, {"fa_version", "other"}}}});
    CHECK(has(refusal_of(s, "net.lobby.join('+connect_lobby " + bob + "')"), "version"));
    CHECK(my_lobby(mock).is_null());

    // A lost answer of Steam's is an error, not a wait for ever.
    mock.set(Json{{"failNext", 1}});
    CHECK(has(refusal_of(s, "net.lobby.list()"), "could not complete"));
    mock.set(Json{{"refuseNext", 1}});
    CHECK(has(refusal_of(s, "net.lobby.create()"), "refused to start"));
    expect_clean(s, mock);

    // Quick match: into one that fits, else a new one.
    mock.reset();
    const std::string second = lobby_of_bob(s, mock, "QQQ234");
    const Json quick = ok(s, "net.quickMatch({data: {mode: 'duel'}, player: 'Ana'})");
    CHECK(quick["created"] == false);
    CHECK(quick["lobby"]["name"] == "Bob's");
    CHECK(my_lobby(mock)["id"] == second);
    ok(s, "net.lobby.leave()");
    const Json fresh = ok(s, "net.quickMatch({data: {mode: 'race'}, players: 3})");
    CHECK(fresh["created"] == true);
    CHECK(fresh["lobby"]["maxPlayers"] == 3);
    CHECK(my_lobby(mock)["id"] != second);
    ok(s, "net.lobby.leave()");
    expect_clean(s, mock);
}

TEST_CASE("steam services: invitations arrive, and the ways a lobby ends") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    listen(s);
    const std::string bob = lobby_of_bob(s, mock, "END234");
    const std::string way = "net.lobby.join('+connect_lobby " + bob + "')";

    mock.fire("joinRequested", Json{{"lobby", bob}, {"friendId", kAlice}});
    CHECK(contains(heard(s), "netInvite"));
    CHECK(run(s.engine, "last.netInvite.invite") == "+connect_lobby " + bob);
    CHECK(run(s.engine, "last.netInvite.from") == "Alice");
    mock.fire("richJoin", Json{{"connect", "+connect_lobby " + bob}});
    CHECK(contains(heard(s), "netInvite"));
    mock.fire("richJoin", Json{{"connect", "-connect 10.0.0.1"}});  // the game's own connect string: not a lobby's
    CHECK(heard(s).empty());
    ok(s, "net.lobby.join(last.netInvite)");  // the event itself
    CHECK(has(refusal_of(s, "net.lobby.join('+connect_lobby x')"), "not an invitation of Steam"));

    // The owner starts the game: the member is taken out of the lobby with the way in.
    heard(s);
    other(mock, bob, Json{{"data", {{"fa_start", "{}"}}}});
    CHECK(contains(heard(s), "netLobbyStarted"));
    CHECK(my_lobby(mock).is_null());

    other(mock, bob, Json{{"data", {{"fa_start", ""}}}});
    ok(s, way);
    heard(s);
    other(mock, bob, Json{{"data", {{"fa_kicked", std::to_string(low32(kMe))}}}});
    CHECK(contains(heard(s), "left kicked"));
    CHECK(my_lobby(mock).is_null());

    other(mock, bob, Json{{"data", {{"fa_kicked", ""}}}});
    ok(s, way);
    heard(s);
    mock.fire("lobbyKicked", Json{{"lobby", bob}});
    CHECK(contains(heard(s), "left disconnected"));

    // The owner leaves: Steam hands the lobby to someone else, who is told.
    ok(s, way);
    heard(s);
    other(mock, bob, Json{{"member", {{"steamId", kBob}, {"leaves", true}}}});
    CHECK(contains(heard(s), "lobby 1"));
    CHECK(run(s.engine, "last.netLobby.lobby.owner") == low32(kMe));
    ok(s, "net.lobby.setData({name: 'Mine now'})");
    ok(s, "net.lobby.leave()");
    expect_clean(s, mock);
}

TEST_CASE(
    "steam services: lobby data arrives as the engine measured it, and what does not fit is refused, not emptied") {
    // The plugin writes JSON as long as the engine does (the short escapes), with numbers that read back as they were.
    using Written = steam_plugin::Json;
    CHECK(Written("\n\t\r\b\f\x01").dump() == R"("\n\t\r\b\f\u0001")");
    CHECK(Written(0.1).dump() == "0.1");
    for (const double number : {1.0 / 3, 1234567.8912345678, 2.5e-7, 1.7976931348623157e308})
        CHECK(std::strtod(Written(number).dump().c_str(), nullptr) == number);

    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    listen(s);
    ok(s, "net.lobby.create({data: {mode: 'duel'}})");
    // Near the limits: a line break is 2 bytes of JSON, under the 2048 of a lobby's data and the 512 of a member's.
    ok(s, "net.lobby.setData({data: {mode: 'duel', motd: '\\n'.repeat(1000)}})");
    ok(s, "net.lobby.setMember({data: {note: '\\n'.repeat(250)}})");
    heard(s);
    CHECK(run(s.engine, "last.netLobby.lobby.data.motd.length") == 1000);
    CHECK(run(s.engine, "last.netLobby.lobby.data.mode") == "duel");
    CHECK(run(s.engine, "last.netLobby.lobby.members[0].data.note.length") == 250);
    CHECK(has(refusal_of(s, "(async () => net.lobby.setData({data: {motd: '\\n'.repeat(1100)}}))()"),
              "longer than 2048"));

    // The plugin checks for itself (the engine is not asked here): it says so, and nothing of the request changes.
    PlatformServices& platform = *s.engine.platform_services();
    const Json before = my_lobby(mock);
    REQUIRE(platform
                .lobby_send(Json{
                    {"op", "setData"}, {"rid", 900}, {"name", "Never"}, {"data", {{"motd", std::string(3000, 'x')}}}})
                .ok());
    REQUIRE(
        platform.lobby_send(Json{{"op", "setMember"}, {"rid", 901}, {"data", {{"note", std::string(600, 'x')}}}}).ok());
    int refused = 0;
    for (const Json& answer : platform.take_lobby_messages())
        if ((answer.value("rid", 0) == 900 || answer.value("rid", 0) == 901) &&
            answer.value("code", "") == "badRequest")
            ++refused;
    CHECK(refused == 2);
    CHECK(my_lobby(mock)["data"] == before["data"]);
    CHECK(my_lobby(mock)["memberData"] == before["memberData"]);
    ok(s, "net.lobby.leave()");
    expect_clean(s, mock);
}

TEST_CASE("steam services: who becomes a lobby's owner keeps out who was put out, and lets them in again in time") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    listen(s);
    const std::string bob = lobby_of_bob(s, mock, "KCK234");
    ok(s, "net.lobby.join('KCK234')");
    const std::string alice = std::to_string(low32(kAlice));
    other(mock, bob, Json{{"data", {{"fa_kicked", alice}}}});
    other(mock, bob, Json{{"member", {{"steamId", kBob}, {"leaves", true}}}});
    heard(s);
    REQUIRE(run(s.engine, "net.lobby.info().lobby.owner") == low32(kMe));
    CHECK(my_lobby(mock)["data"]["fa_kicked"] == alice);
    // The tests' plugin keeps a player out for 5 s (FA_STEAM_KICK_SECONDS): then the new owner takes them off the list.
    const auto kicked = [&mock] { return my_lobby(mock)["data"].value("fa_kicked", std::string()); };
    for (int i = 0; i < 600 && !kicked().empty(); ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(50));
        pump(s.engine, 1);
    }
    CHECK(kicked().empty());
    ok(s, "net.lobby.leave()");
    expect_clean(s, mock);
}

TEST_CASE("steam services: a call result that comes late leaves no lobby behind") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    const std::string create = "globalThis.made = ''; net.lobby.create().catch((e) => { made = e.message; }); 0";
    {
        Session s(game);
        listen(s);
        lobby_of_bob(s, mock, "LAT234");
        ok(s, "net.lobby.create()");
        // The game leaves while Steam is still letting it into another lobby.
        mock.set(Json{{"hold", true}});
        run(s.engine, "net.lobby.join('LAT234').catch(() => {}); 0");
        pump(s.engine, 4);
        run(s.engine, "net.lobby.leave().catch(() => {}); 0");
        pump(s.engine, 4);
        mock.call(Json{{"op", "release"}});
        pump(s.engine, 8);
        CHECK(my_lobby(mock).is_null());
        CHECK(run(s.engine, "net.lobby.info().lobby") == Json(nullptr));
        // Steam does not answer: the plugin says so before the engine stops waiting, and leaves what arrives afterwards.
        // (The game's own lobby is made this time: there is none to stay in.)
        mock.set(Json{{"hold", true}});
        run(s.engine, create);
        for (int i = 0; i < 600 && run(s.engine, "made") == ""; ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(50));
            pump(s.engine, 1);
        }
        CHECK(has(run(s.engine, "made").get<std::string>(), "Steam could not complete"));
        mock.call(Json{{"op", "release"}});
        pump(s.engine, 8);
        CHECK(my_lobby(mock).is_null());
        CHECK(run(s.engine, "net.lobby.info().lobby") == Json(nullptr));
        expect_clean(s, mock);
    }
    {
        Session gone(game);
        ok(gone, "net.lobby.list()");
        mock.set(Json{{"hold", true}});
        run(gone.engine, create);
        pump(gone.engine, 4);
    }  // the engine ends while Steam is still making the lobby
    mock.call(Json{{"op", "release"}});
    Session s(game);
    pump(s.engine, 8);
    CHECK(my_lobby(mock).is_null());
    expect_clean(s, mock);
}

// A game started by accepting an invitation has it on its command line, as Steam gives it. Once per process.
TEST_CASE("steam invited: the invitation the game was started with is heard") {
    SteamGame game(Library::Current, "480");
    game.mock->set(Json{{"launchLine", "-novid +connect_lobby 109775240000000123 -x"}});
    Session s(game);
    listen(s);
    CHECK(contains(heard(s), "netInvite"));
    CHECK(run(s.engine, "last.netInvite.invite") == "+connect_lobby 109775240000000123");
    CHECK(run(s.engine, "net.lobby.info().invite.invite") == "+connect_lobby 109775240000000123");
    expect_clean(s, *game.mock);
}

// ====================================================================================== steam without remote play =====
// A Steam client that gives out no ISteamRemotePlay: everything else works, and the service is not offered.
TEST_CASE("steam without remote play: the other services work and remotePlay is not offered") {
    SteamGame game(Library::Current, "480");
    game.mock->set(Json{{"noRemotePlay", true}, {"noMatchmaking", true}});
    Session s(game);
    // Without ISteamMatchmaking there are no lobbies either, and net.lobby says what to use instead.
    auto refused = s.engine.scripts().eval("net.lobby.create()");
    REQUIRE_FALSE(refused.ok());
    CHECK(has(refused.error().message, "has no lobbies"));
    CHECK(run(s.engine, "platform.backend") == "steam");
    CHECK(run(s.engine, "platform.has('cloudSave')") == true);
    CHECK(run(s.engine, "platform.has('remotePlay')") == false);
    CommandResult status = s.engine.commands().call("steam.status");
    REQUIRE(status.ok);
    CHECK_FALSE(has(status.result["interfaces"].get<std::string>(), "ISteamRemotePlay"));

    Json r = settle(s.engine, "platform.remotePlay.sessions()");
    CHECK(r["ok"] == false);
    CHECK(r["code"] == "unavailable");

    // A callback for a feature the plugin did not offer is ignored, not announced.
    run(s.engine, "globalThis.guests = []; platform.on('remotePlay', (e) => guests.push(e.status)); 0");
    game.mock->fire("remotePlayConnect", Json{{"id", 1}});
    pump(s.engine);
    CHECK(run(s.engine, "guests.length") == 0);
    CHECK(settle(s.engine, "platform.cloud.stat('nothing')")["value"]["exists"] == false);
    expect_clean(s, *game.mock);
}

// =========================================================================================== steam without app id =====
TEST_CASE("steam without app id: Steam refuses to start, and the message names steam_appid.txt") {
    SteamGame game(Library::Current, "");
    game.mock->set(Json{{"initMode", "noappid"}});
    Session s(game, "");
    const std::string logs = s.logs();
    CHECK(has(
        logs,
        "Neither SteamAppId nor SteamGameId environment variable nor steam_appid.txt was found"));  // Steam's own words
    CHECK(has(logs, "No app id was found: there is no SteamAppId variable and no steam_appid.txt"));
    CHECK(has(logs, "must not ship a steam_appid.txt"));
    CHECK(run(s.engine, "platform.backend") == "fake");
}

// ============================================================================================ steam ownership =====
TEST_CASE("steam services: ownership answers the licence, how the player got it and the DLC") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    CHECK(run(s.engine, "platform.has('ownership')") == true);

    // The default: owned and bought; the DLC of the app, by app id, owned or not. Steam's own answer is never verified.
    Json o = settle(s.engine, "platform.ownership()");
    REQUIRE(o["ok"] == true);
    CHECK(canon(o["value"]) ==
          canon(Json::parse(R"({"owned":true,"kind":"purchased","dlc":[{"id":"480001","owned":false},)"
                            R"({"id":"480002","owned":true}],"verified":false,"source":"steam"})")));

    // Family Sharing and a free weekend are not purchases (the free weekend is named first when both are on).
    mock.set(Json{{"familySharing", true}});
    CHECK(settle(s.engine, "platform.ownership()")["value"]["kind"] == "familyShared");
    mock.set(Json{{"freeWeekend", true}});
    Json weekend = settle(s.engine, "platform.ownership()");
    CHECK(weekend["value"]["kind"] == "free");
    CHECK(weekend["value"]["owned"] == true);

    // A DLC counts when the account holds its licence (BIsSubscribedApp), installed or not.
    mock.set(Json{{"dlcLicensed", Json{{"480001", true}}}});
    Json dlc = settle(s.engine, "platform.ownership()")["value"]["dlc"];
    REQUIRE(dlc.size() == 2);
    CHECK(dlc[0]["id"] == "480001");
    CHECK(dlc[0]["owned"] == true);
    CHECK(mock.state()["dlc"]["480001"] == false);  // not installed: BIsDlcInstalled would have said no

    // No licence: not owned, and the kind says nothing.
    mock.set(Json{{"subscribed", false}, {"familySharing", false}, {"freeWeekend", false}});
    Json none = settle(s.engine, "platform.ownership()");
    CHECK(none["value"]["owned"] == false);
    CHECK(none["value"]["kind"] == "unknown");
    CHECK(none["value"]["source"] == "steam");
    expect_clean(s, mock);
}

// A validator's gate that records what the engine hands it and answers a verdict of its own (a real one is the engine's
// validator client; the plugin only has to hand the engine the proof).
struct RecordingGate : fa::OwnershipGate {
    std::vector<fa::OwnershipGateRequest> seen;
    fa::OwnershipGateVerdict verdict;
    RecordingGate() {
        verdict.ok = true;
        verdict.result =
            Json::parse(R"({"owned":true,"ownershipKind":"familyShared","dlc":[{"id":"480002","owned":true}]})");
    }
    void check(fa::OwnershipGateRequest request, std::function<void(fa::OwnershipGateVerdict)> done) override {
        seen.push_back(std::move(request));
        done(verdict);
    }
};

TEST_CASE("steam services: ownership with a nonce carries a session ticket as its proof") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    auto gate = std::make_shared<RecordingGate>();
    s.engine.platform_services()->set_ownership_gate(gate);

    // The engine hands the backend a nonce; the ticket is made for it as its identity and travels as the proof, and the
    // validator's verdict replaces the Steam client's own answer.
    Json o = settle(s.engine, "platform.ownership()");
    REQUIRE_MESSAGE(o["ok"] == true, o.dump());
    REQUIRE(gate->seen.size() == 1);
    const std::string nonce = gate->seen[0].nonce;
    CHECK(nonce.size() == 43);
    CHECK(gate->seen[0].proofKind == "steamTicket");
    CHECK(gate->seen[0].source == "steam");
    CHECK(gate->seen[0].token == hex_of_text("ticket:" + nonce));
    CHECK(mock.called("GetAuthTicketForWebApi " + nonce));
    CHECK(canon(o["value"]) ==
          canon(Json::parse(R"({"owned":true,"kind":"familyShared","dlc":[{"id":"480002","owned":true}],)"
                            R"("verified":true,"source":"steam"})")));
    CHECK_FALSE(mock.called("CancelAuthTicket 7001"));  // the validator checks the ticket after this: it stays live

    // A validator that refuses leaves the Steam client's answer, unverified, with the reason.
    gate->verdict = fa::OwnershipGateVerdict();
    gate->verdict.code = "proof_refused";
    gate->verdict.message = "no";
    Json refused = settle(s.engine, "platform.ownership()");
    REQUIRE(refused["ok"] == true);
    CHECK(refused["value"]["verified"] == false);
    CHECK(refused["value"]["kind"] == "purchased");
    CHECK(refused["value"]["validatorError"]["code"] == "proof_refused");
    REQUIRE(gate->seen.size() == 2);
    CHECK(gate->seen[1].nonce != nonce);  // one nonce per request

    // The ticket never reaches a log or the script.
    CHECK_FALSE(has(s.logs(), gate->seen[0].token.c_str()));
    CHECK_FALSE(has(refused.dump() + o.dump(), gate->seen[0].token.c_str()));
    expect_clean(s, mock);
}

TEST_CASE("steam services: ownership still answers when the ticket does not come, with no proof and one warning") {
    SteamGame& game = services_game();
    Mock& mock = *game.mock;
    mock.reset();
    Session s(game);
    auto gate = std::make_shared<RecordingGate>();
    s.engine.platform_services()->set_ownership_gate(gate);

    // Steam never sends the callback: after the wait (shortened here) the Steam client's answer comes, unverified, the ticket
    // is cancelled, and the gate is never asked.
    mock.set(Json{{"holdTicket", true}});
    set_environment("FA_STEAM_OWNERSHIP_WAIT_MS", "1");
    const std::uint64_t seq = log_last_seq();
    Json silent = settle(s.engine, "platform.ownership()", 5000);
    clear_environment("FA_STEAM_OWNERSHIP_WAIT_MS");
    mock.set(Json{{"holdTicket", false}});
    REQUIRE(silent["ok"] == true);
    CHECK(silent["value"]["owned"] == true);
    CHECK(silent["value"]["verified"] == false);
    CHECK(silent["value"]["source"] == "steam");
    CHECK_FALSE(silent["value"].contains("validatorError"));  // no proof was offered, so nothing was refused
    CHECK(gate->seen.empty());
    CHECK(mock.called("CancelAuthTicket 7001"));
    // warn_once is per process: an earlier test may have used this warning up, so the sentence comes once at most in this one.
    const auto count_in = [](const std::string& text, const std::string& what) {
        int n = 0;
        for (std::size_t at = text.find(what); at != std::string::npos; at = text.find(what, at + 1)) ++n;
        return n;
    };
    const std::string ticketWarning = "did not give a session ticket in time";
    CHECK(count_in(logs_since(seq), ticketWarning) <= 1);

    // Steam answers the ticket with an error, and refuses to start one: the same answer; the warning came once already.
    mock.set(Json{{"ticketResult", 3}});
    Json offline = settle(s.engine, "platform.ownership()");
    mock.set(Json{{"ticketResult", 1}, {"refuseTicket", true}});
    Json refused = settle(s.engine, "platform.ownership()");
    mock.set(Json{{"refuseTicket", false}});
    for (const Json* answer : {&offline, &refused}) {
        REQUIRE((*answer)["ok"] == true);
        CHECK((*answer)["value"]["owned"] == true);
        CHECK((*answer)["value"]["verified"] == false);
    }
    CHECK(mock.called("CancelAuthTicket 7002"));
    CHECK(gate->seen.empty());
    const std::string logs = logs_since(seq);
    CHECK_FALSE(has(logs, "EResult 3"));  // one warning in all, the first
    CHECK(count_in(logs, ticketWarning) <= 1);
    CHECK_FALSE(has(logs, "gave no session ticket"));
    expect_clean(s, mock);
}

// ============================================================================================ steam restart =========
// export.steam.requireSteam with an appId, in a game that Steam did not start: the plugin asks Steam to start it
// (SteamAPI_RestartAppIfNecessary, before SteamAPI_Init) and the game quits at once with exit code 0.
TEST_CASE("steam restart: a game Steam did not start asks Steam to start it and quits") {
    SteamGame game(Library::Current, "", R"({"appId":480,"requireSteam":true})");
    game.mock->set(Json{{"restartAnswer", true}});
    Engine engine;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    CHECK_FALSE(engine.init(game.config("steam", "none", true), nullptr, &err));
    REQUIRE(engine.startup_quit().has_value());
    CHECK(engine.startup_quit()->plugin == "steam");
    CHECK(engine.startup_quit()->exitCode == 0);
    CHECK(engine.startup_quit()->message.empty());
    CHECK(game.mock->called("RestartAppIfNecessary 480"));
    const Json state = game.mock->state();
    CHECK(state["inits"] == 0);  // Steam was never initialised: Steam starts the game again itself
    CHECK_MESSAGE(state["violations"].empty(), state["violations"].dump());
    const std::string logs = logs_since(seq);
    CHECK(has(logs, "asking Steam to start app 480 and quitting"));
    CHECK(errors_since(seq).empty());
    engine.shutdown();
}

// ====================================================================================== steam needs steam =========
// requireSteam, and Steam does not start (not running, or the game was not started from it): no fallback, the game quits
// with a message the player can act on and the log carries Steam's own reason.
TEST_CASE("steam needs steam: a required Steam that does not start ends the game with a message") {
    SteamGame game(Library::Current, "480", R"({"appId":480,"requireSteam":true})");
    game.mock->set(Json{{"initMode", "norunning"}});
    Engine engine;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    CHECK_FALSE(engine.init(game.config("steam", "none", true), nullptr, &err));
    REQUIRE(engine.startup_quit().has_value());
    CHECK(engine.startup_quit()->exitCode == 1);
    CHECK(has(engine.startup_quit()->message, "This game must be started from Steam"));
    CHECK(has(err, "started from Steam"));
    const std::string logs = logs_since(seq);
    CHECK(has(logs, "Steam did not start"));
    CHECK(has(logs, "This export requires Steam (export.steam.requireSteam), so the game quits"));
    CHECK_FALSE(has(logs, "runs without Steam's services"));
    // The restart was asked for first, and answered false (Steam did not take over the start), before any SteamAPI_Init.
    CHECK(game.mock->called("RestartAppIfNecessary 480"));
    CHECK(game.mock->state()["inits"] == 0);
    CHECK(game.mock->state()["violations"].empty());
    engine.shutdown();
}

TEST_CASE("steam lost library: a required Steam whose library is missing ends the game with a message") {
    SteamGame game(Library::None, "480", R"({"appId":480,"requireSteam":true})");
    Engine engine;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    CHECK_FALSE(engine.init(game.config("steam", "none", true), nullptr, &err));
    REQUIRE(engine.startup_quit().has_value());
    CHECK(engine.startup_quit()->exitCode == 1);
    CHECK(has(engine.startup_quit()->message, "the Steam library it came with is missing"));
    CHECK(has(logs_since(seq), (std::string("The Steamworks library ") + kLibraryFile + " was not found").c_str()));
    engine.shutdown();
}

// ====================================================================================== steam started from steam =====
// requireSteam, and the game was started by Steam: RestartAppIfNecessary answers false, Steam starts as always.
TEST_CASE("steam started from steam: a required Steam that is running starts normally, after the restart check") {
    SteamGame game(Library::Current, "480", R"({"appId":480,"requireSteam":true})");
    Session s(game, "steam", "none", true);
    CHECK_FALSE(s.engine.startup_quit().has_value());
    CHECK(run(s.engine, "platform.backend") == "steam");
    const std::vector<std::string> calls = game.mock->calls();
    REQUIRE_FALSE(calls.empty());
    CHECK(calls.front() == "RestartAppIfNecessary 480");
    CHECK(game.mock->state()["inits"] == 1);
    CHECK(game.mock->state()["violations"].empty());
    CHECK(run(s.engine, "platform.has('ownership')") == true);
}

// ====================================================================================== steam optional =============
// An export that does not require Steam (requireSteam false, or no export.steam at all) behaves as before: no restart, and
// a Steam that does not start leaves the game running without its services.
TEST_CASE("steam optional: without requireSteam a Steam that does not start changes nothing") {
    SteamGame game(Library::Current, "480", R"({"appId":480,"requireSteam":false})");
    game.mock->set(Json{{"initMode", "norunning"}});
    {
        Engine engine;
        std::string err;
        const std::uint64_t seq = log_last_seq();
        CHECK_MESSAGE(engine.init(game.config("steam", "none", true), nullptr, &err), err);
        CHECK_FALSE(engine.startup_quit().has_value());
        CHECK(run(engine, "platform.backend") == "none");
        CHECK(has(logs_since(seq), "The game runs without Steam's services"));
        CHECK(errors_since(seq).empty());
        engine.shutdown();
    }
    CHECK_FALSE(
        game.mock->called("RestartAppIfNecessary 480"));  // not required: Steam is never asked to restart the game
}

// A game that is not an exported one never obeys export.steam: a developer's `factoria run` is not restarted through Steam
// or closed because Steam is not running (the settings are there, the plugin is told it is not a shipped game).
TEST_CASE("steam development: export.steam is ignored when the game is not an exported one") {
    SteamGame game(Library::Current, "480", R"({"appId":480,"requireSteam":true})");
    game.mock->set(Json{{"initMode", "norunning"}, {"restartAnswer", true}});
    Session s(game, "steam", "fake", false);
    CHECK_FALSE(s.engine.startup_quit().has_value());
    CHECK(run(s.engine, "platform.backend") == "fake");
    CHECK_FALSE(game.mock->called("RestartAppIfNecessary 480"));
}

// ====================================================================================== steam without restart ======
// A library without SteamAPI_RestartAppIfNecessary and the two licence-kind functions (the legacy mock leaves them out): a
// required Steam starts without the restart, and ownership can only say "purchased".
TEST_CASE("steam without restart: missing optional functions are skipped") {
    SteamGame game(Library::Legacy, "480", R"({"appId":480,"requireSteam":true})");
    Session s(game, "steam", "none", true);
    CHECK_FALSE(s.engine.startup_quit().has_value());
    CHECK(run(s.engine, "platform.backend") == "steam");
    CHECK_FALSE(game.mock->called("RestartAppIfNecessary 480"));
    Json o = settle(s.engine, "platform.ownership()");
    REQUIRE(o["ok"] == true);
    CHECK(o["value"]["owned"] == true);
    CHECK(o["value"]["kind"] == "purchased");
    // A library without GetAuthTicketForWebApi (before SDK 1.57): no "integrity" service, and a nonce gets no proof, only
    // the Steam client's answer.
    CHECK(run(s.engine, "platform.has('integrity')") == false);
    auto gate = std::make_shared<RecordingGate>();
    s.engine.platform_services()->set_ownership_gate(gate);
    Json noProof = settle(s.engine, "platform.ownership()");
    REQUIRE(noProof["ok"] == true);
    CHECK(noProof["value"]["owned"] == true);
    CHECK(noProof["value"]["verified"] == false);
    CHECK(gate->seen.empty());
    CHECK(game.mock->state()["violations"].empty());
}

// ================================================================================================== steam exit =====
// The process ends while Steam runs: the plugin cancels every live session ticket once, stores the stats set since the
// last frame and shuts Steam down (atexit). A child process, since the exit is what is tested; the mock appends a line
// per CancelAuthTicket, StoreStats and Shutdown to a file.
TEST_CASE("steam child: start Steam, set a stat, end the process") {
    const char* log = std::getenv("FA_STEAM_EXIT_LOG");
    if (!log) return;  // only meaningful when "steam exit" starts it
    SteamGame game(Library::Current, "480");
    game.mock->set(Json{{"exitLog", std::string(log)}});
    Session s(game);
    // Three live session tickets (handles 7001 to 7003): the exit cancels each of them once, before it stores and shuts
    // down.
    for (const char* challenge : {"challenge-exit-a-0000000", "challenge-exit-b-0000000", "challenge-exit-c-0000000"})
        CHECK(settle(s.engine, std::string("platform.integrity.token('") + challenge + "')")["ok"] == true);
    run(s.engine, "platform.stats.set('wins', 5); 0");  // set, not stored yet: the next frame would
}

TEST_CASE("steam exit: the plugin stores pending stats and shuts Steam down when the process ends") {
#if defined(_WIN32)
    MESSAGE(
        "Windows runs a DLL's exit handlers after Steam's own DLL is gone, so the plugin does not call Steam there");
#else
    const stdfs::path log = stdfs::canonical(fs::make_temp_dir("fa_steam_exit").value()) / "exit.log";
    set_environment("FA_STEAM_EXIT_LOG", log.generic_string());
    const std::string command =
        std::string("\"") + FA_STEAM_TEST_EXE + "\" \"--test-case=steam child*\" > /dev/null 2>&1";
    const int rc = std::system(command.c_str());
    clear_environment("FA_STEAM_EXIT_LOG");
    CHECK(rc == 0);
    std::ifstream in(log);
    const std::string content((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    CHECK(content == "CancelAuthTicket 7001\nCancelAuthTicket 7002\nCancelAuthTicket 7003\nStoreStats\nShutdown\n");
    std::error_code ec;
    stdfs::remove_all(log.parent_path(), ec);
#endif
}

// ============================================================================= start policy on older engines =========
// The plugin's entry point called with a FaPluginApi of our own, as an engine of another ABI version would: the engine
// itself always offers version 6. Only an exported game on an engine with the version 6 accessors enforces requireSteam.
namespace {

struct FakeHost {
    FaPluginApi api{};
    std::string settings;  // what read_project_json answers for "/export/steam" ("" = no such value)
    bool exported = true;
    int quits = -1;  // the exit code request_quit was given (-1: it was not called)
    std::string quitMessage;
    std::vector<std::string> logs;
};

FakeHost* g_fakeHost = nullptr;

int fake_ok_command(const FaPluginApi*, const FaCommandDesc*) { return 0; }
int fake_ok_function(const FaPluginApi*, const FaFunctionDesc*) { return 0; }
int fake_ok_backend(const FaPluginApi*, const FaBackendDesc*) { return 0; }
void fake_log(const FaPluginApi*, int, const char* message) { g_fakeHost->logs.push_back(message ? message : ""); }
int fake_exported(const FaPluginApi*) { return g_fakeHost->exported ? 1 : 0; }
int fake_read(const FaPluginApi*, const char* pointer, char* buffer, std::uint32_t capacity) {
    if (std::string(pointer) != "/export/steam" || g_fakeHost->settings.empty()) return -1;
    const std::string& text = g_fakeHost->settings;
    if (capacity <= text.size() || !buffer) return static_cast<int>(text.size());
    std::copy(text.begin(), text.end(), buffer);
    buffer[text.size()] = '\0';
    return static_cast<int>(text.size());
}
void fake_quit(const FaPluginApi*, int code, const char* message) {
    g_fakeHost->quits = code;
    g_fakeHost->quitMessage = message ? message : "";
}

// Loads the plugin of `game` (the one file next to its mock library) and runs its entry point against `host`.
int run_plugin_entry(const SteamGame& game, FakeHost& host, std::uint32_t version, bool withSettingsAccessors) {
    g_fakeHost = &host;
    host.api.version = version;
    host.api.plugin = "steam";
    host.api.platform = "test";
    host.api.add_command = fake_ok_command;
    host.api.add_function = fake_ok_function;
    host.api.add_backend = fake_ok_backend;
    host.api.log = fake_log;
    host.api.request_quit = fake_quit;
    host.api.read_project_json = withSettingsAccessors ? fake_read : nullptr;
    host.api.is_exported_game = withSettingsAccessors ? fake_exported : nullptr;
    const stdfs::path file = game.dir / "native" / "steam" / kPlatformDir / kPluginFile;
    using Entry = int (*)(const FaPluginApi*);
#if defined(_WIN32)
    stdfs::path full = stdfs::absolute(file);
    full.make_preferred();
    HMODULE h =
        LoadLibraryExW(full.c_str(), nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
    Entry entry = h ? reinterpret_cast<Entry>(reinterpret_cast<void*>(GetProcAddress(h, "fa_plugin_init"))) : nullptr;
#else
    void* h = dlopen(file.c_str(), RTLD_NOW | RTLD_LOCAL);
    Entry entry = h ? reinterpret_cast<Entry>(dlsym(h, "fa_plugin_init")) : nullptr;
#endif
    REQUIRE_MESSAGE(entry != nullptr, "cannot load the Steam plugin " << file.generic_string());
    return entry(&host.api);
}

}  // namespace

TEST_CASE("steam start policy: an engine without the version 6 accessors never enforces requireSteam") {
    const std::string enforced = R"({"appId":480,"requireSteam":true})";
    {  // plugin API 5: no read_project_json, no is_exported_game, no request_quit: the plugin behaves as it always did
        SteamGame game(Library::Current, "");
        game.mock->set(Json{{"initMode", "norunning"}, {"restartAnswer", true}});
        FakeHost host;
        host.settings = enforced;
        CHECK(run_plugin_entry(game, host, 5, true) == 1);  // Steam did not start: the game goes on without it
        CHECK(host.quits == -1);
        CHECK_FALSE(game.mock->called("RestartAppIfNecessary 480"));
    }
    {  // version 6 with the accessors null (a host that skipped them): the same
        SteamGame game(Library::Current, "");
        game.mock->set(Json{{"initMode", "norunning"}, {"restartAnswer", true}});
        FakeHost host;
        host.settings = enforced;
        CHECK(run_plugin_entry(game, host, 6, false) == 1);
        CHECK(host.quits == -1);
        CHECK_FALSE(game.mock->called("RestartAppIfNecessary 480"));
    }
    {  // version 6 with the accessors and an exported game: it quits (Steam took over the start: exit code 0)
        SteamGame game(Library::Current, "");
        game.mock->set(Json{{"initMode", "norunning"}, {"restartAnswer", true}});
        FakeHost host;
        host.settings = enforced;
        CHECK(run_plugin_entry(game, host, 6, true) == 1);
        CHECK(host.quits == 0);
        CHECK(game.mock->called("RestartAppIfNecessary 480"));
    }
    {  // version 6, not an exported game: not enforced
        SteamGame game(Library::Current, "");
        game.mock->set(Json{{"initMode", "norunning"}, {"restartAnswer", true}});
        FakeHost host;
        host.settings = enforced;
        host.exported = false;
        CHECK(run_plugin_entry(game, host, 6, true) == 1);
        CHECK(host.quits == -1);
        CHECK_FALSE(game.mock->called("RestartAppIfNecessary 480"));
    }
}
