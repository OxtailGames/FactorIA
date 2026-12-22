// The pairing file: where a device finds the computer, and the token both prove they hold. The host writes it in the
// project's .factoria/ folder (project.live); factoria_player_dev reads it (--live <file>).
//   {"format": "factoria.live-pairing/1", "project": "My Game", "urls": ["ws://127.0.0.1:8790/live"], "token": "<64 hex>"}
// The copy a phone gets also names it ("device": "<adb serial or simulator UDID>"): the player says it back, so the
// computer knows which of the attached devices linked.
#pragma once

#include <filesystem>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/live/protocol.h"

namespace fa::live {

inline constexpr std::string_view kPairingFormat = "factoria.live-pairing/1";
inline constexpr std::string_view kPairingFile = ".factoria/live-pairing.json";  // under the project
// The copy a phone reads, in the app's private folder (devices.deploy puts it there).
inline constexpr std::string_view kDevicePairingFile = "factoria-live-pairing.json";

struct Pairing {
    std::string project;
    std::vector<std::string> urls;  // ws://host:port/live, tried in turn
    Token token{};
    std::string device;  // optional, at most 128 bytes
};

Result<Pairing> parse_pairing(std::string_view text);
Result<Pairing> read_pairing_file(const std::filesystem::path& file);
Json pairing_json(const Pairing& pairing);

}  // namespace fa::live
