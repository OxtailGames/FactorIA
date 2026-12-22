// What factoria_player_dev adds to the player: it runs the game with the live link to the computer (engine/live,
// docs/LIVE_EDITS.md). Only that target compiles this folder; the players that ship do not link fa_live.
#pragma once

#include <filesystem>
#include <string>

#include "fa/runtime/engine.h"

namespace player_live {

struct Options {
    // The pairing file of the computer (project.live). Read before every connection, so it may appear or change later.
    std::filesystem::path pairingFile;
    bool headless = false;  // no window and no GPU: the game runs at 60 frames a second until `frames` or game.quit()
    int frames = 0;         // headless: stop after this many frames (0 = never); a window has cfg.maxFrames
    std::string refused;    // why this game must not be linked (a release or encrypted pack); empty = link it
};

// Runs the game and keeps the link while it runs. Returns the process exit code.
int run(const fa::EngineConfig& cfg, bool fullscreen, const Options& options);

}  // namespace player_live
