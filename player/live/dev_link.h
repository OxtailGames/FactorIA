// What factoria_player_dev (libfactoria_player_dev.so on Android, the dev app on iOS) adds to the player: it runs the game with the live link to the computer (engine/live,
// docs/LIVE_EDITS.md). Only that target compiles this folder; the players that ship do not link fa_live.
#pragma once

#include <filesystem>
#include <memory>
#include <string>

#include "fa/live/pairing.h"  // kDevicePairingFile: the pairing file of a phone
#include "fa/platform/app.h"
#include "fa/runtime/engine.h"

namespace fa::live {
class DeviceLink;
}

namespace player_live {

struct Options {
    // The pairing file of the computer (project.live). Read before every connection, so it may appear or change later.
    std::filesystem::path pairingFile;
    bool headless = false;  // no window and no GPU: the game runs at 60 frames a second until `frames` or game.quit()
    int frames = 0;         // headless: stop after this many frames (0 = never); a window has cfg.maxFrames
    std::string refused;    // why this game must not be linked (a release or encrypted pack); empty = link it
};

// The link of a program that shows the game in a window. run() uses it; on Android and iOS sokol_app owns main, so
// player/main.cpp adds it to the app that sokol_main returns.
class AppLink {
public:
    // BEFORE fa::make_app_desc: the game then loads the copy the link holds. A refused link only warns.
    AppLink(const Options& options, const std::string& projectDir);
    // Before fa::make_app_desc too: `desc` then pumps the link before each of its frames.
    void attach(fa::AppDesc& desc) const;

private:
    std::shared_ptr<fa::live::DeviceLink> link_;
    std::shared_ptr<fa::Engine*> engine_;
};

// Runs the game and keeps the link while it runs. Returns the process exit code.
int run(const fa::EngineConfig& cfg, bool fullscreen, const Options& options);

}  // namespace player_live
