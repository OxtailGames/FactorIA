// Native plugins: per-game libraries that add commands and script functions through the C ABI of fa_plugin.h
// (docs/EXTENDING.md, "Native plugins"). factoria.json declares them:
//
//   "plugins": { "example": { "path": "plugins/example" },
//                "steam":   { "path": "${STEAMWORKS_PLUGIN}", "platforms": ["windows", "linux", "macos"] } }
//
// A plugin's folder holds one build per platform (plugin_library):
//   windows/example.dll   macos/libexample.dylib   linux/libexample.so      (each next to the libraries it needs)
//   android/              a Gradle library module (build.gradle) or .aar files; the APK carries libexample.so
//   ios/iphoneos/libexample.a, ios/iphonesimulator/libexample.a           (static: linked into the app)
//
// Engine::init loads the plugins of this platform, only when the host says the project is trusted (EngineConfig::projectTrusted,
// fa/tooling/project_trust.h: a plugin is code that nobody read; docs/EXTENDING.md "Native plugins"). A library is
// loaded once per process and never unloaded, so rebuilding a plugin needs a new process. Init adds their commands to the
// engine's registry and their functions to scripts (plugins.<name>.<function>). A plugin that cannot load is a warning, not a failure: the game runs without it and
// scripts that use it get the reason, so a collaborator without a private SDK can still work on the game.
#pragma once

#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/types.h"
#include "fa/runtime/fa_plugin.h"
#include "fa/runtime/project.h"
#include "fa/script/script.h"
#include "fa/services/platform.h"

namespace fa {

// The plugin's folder: ${NAME} parts replaced by environment variables, then relative to `projectDir`. The error names
// the variable that is not set.
Result<std::string> plugin_folder(const std::string& projectDir, const PluginSettings& plugin);

// The file of the plugin's build for `platform`, relative to its folder: "windows/example.dll", "macos/libexample.dylib",
// "linux/libexample.so", "android" (the folder), "ios/iphoneos/libexample.a".
std::string plugin_library(const std::string& name, const std::string& platform);

// The folder of the plugin's build for `platform` (<folder>/<platform>), once it holds what that build needs: the library
// on desktop, both static libraries on iOS (iphoneos, iphonesimulator), a Gradle module (build.gradle or .kts) or .aar /
// .jar files on Android. The error says what is missing and how to make it. `factoria validate` and the export use it.
Result<std::string> plugin_build(const std::string& projectDir, const PluginSettings& plugin,
                                 const std::string& platform);

// A platform backend a plugin registered with api->add_backend (ABI version 2; docs/platform/PLATFORM_BACKENDS.md, "Writing a backend plugin").
struct PluginBackend {
    std::string plugin;                 // the plugin's name in factoria.json
    std::string name;                   // the backend's name ("steam"): the keys of the catalog's "ids"
    std::vector<std::string> services;  // what it offers: a subset of platform_services_all()
    // A fresh adapter that forwards requests to the plugin: one per engine (the plugin outlives engines).
    std::function<std::unique_ptr<PlatformBackend>()> create;
};

// A text input handler a plugin registered with api->add_text_input (ABI version 3): the platform's own keyboard.
struct PluginTextInput {
    std::string plugin;
    FaTextInputHandler handler = nullptr;
    void* user = nullptr;
};

// What a plugin asked with api->request_quit (ABI version 6): the game ends before its first frame.
struct PluginQuit {
    std::string plugin;
    int exitCode = 0;
    std::string message;  // for the player ("" = nothing to say: a launcher restarted the game elsewhere)
};

struct PluginInstall {
    std::vector<std::string> problems;    // one teaching message per plugin that did not load; also logged as warnings
    std::vector<std::string> failed;      // the names of those plugins
    std::vector<PluginBackend> backends;  // of the plugins that loaded, in the order of factoria.json "plugins"
    std::vector<PluginTextInput> textInputs;  // the same, for the plugins that registered a text input handler
    // What the plugins said with api->set_device_fact("steamDeck", v) (ABI version 4): -1 nobody said, else 0 or 1 (a plugin that
    // says 1 wins).
    int steamDeck = -1;
    // The first request_quit of a plugin that loaded or failed to start (ABI version 6), set only when the gate says the
    // game is an exported one (PluginGate::exportedGame); a plugin's request in any other run is logged and dropped.
    std::optional<PluginQuit> quit;
    // At least one plugin of this platform was left out because the gate said the project is not trusted (the host can ask
    // again once the project is trusted, and start the engine over so they load). False when no plugin was due.
    bool heldBackForTrust = false;
};

// Who may a project's plugins run for (EngineConfig::projectTrusted and ::pluginLibraryUnchanged). A native plugin is code
// of the project that runs with the user's rights, so nothing of it is opened or called (no dlopen, no static entry point)
// unless `trusted` is set and answers true; a project that is not trusted gets one problem per plugin instead, which names
// the file and how to trust the project. `libraryUnchanged`, when set, is asked with each library file right before it is
// opened, and false refuses it (its text goes in the problem).
struct PluginGate {
    std::function<bool()> trusted;
    std::function<bool(const std::string& file, std::string& why)> libraryUnchanged;
    // The game is an exported one: the player the export made, running the game that came with it (what
    // api->is_exported_game answers, ABI version 6).
    bool exportedGame = false;
};

// What Engine::init does: loads (once per process) the plugins `project` declares for this platform and installs what
// they registered into `commands` and `scripts` (ScriptSystem::set_plugins, before its init); the platform backends
// they registered are returned for the engine to choose from (fa/runtime/platform_backend.h). `libraryDir` is where an
// exported game keeps the libraries (next to the executable; "" = each plugin's folder, for development runs). `gate`
// says whether the project may run its plugins at all (default: it may not). `projectDir` and every path here are UTF-8.
PluginInstall install_plugins(const ProjectSettings& project, const std::string& projectDir,
                              const std::string& libraryDir, CommandRegistry& commands, ScriptSystem& scripts,
                              const PluginGate& gate = {});

// Engine::shutdown calls it: what api->read_project_json and api->is_exported_game answer is forgotten (-4 and 0, "no
// game is loaded in this process") until the next engine installs its plugins.
void plugin_game_ended();

// The texts plugins handed back with api->submit_text since the last call, oldest first. The engine takes them once per
// frame and gives them to the TextField that took the platform keyboard (UiSystem::submit_text).
std::vector<std::string> plugin_take_submitted_text();

}  // namespace fa

// A plugin linked into the program (iOS, tests): install_plugins uses it instead of loading a library. The iOS app's
// generated code calls it before main for every plugin of the game.
extern "C" void fa_register_static_plugin(const char* name, FaPluginInitFn init);
