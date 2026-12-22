// The pairing file: where a device finds the computer, and the token both prove they hold. The host writes it in the
// project's .factoria/ folder (project.live); factoria_player_dev reads it (--live <file>).
//   {"format": "factoria.live-pairing/1", "project": "My Game", "urls": ["ws://127.0.0.1:8790/live"], "token": "<64 hex>"}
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

struct Pairing {
    std::string project;
    std::vector<std::string> urls;  // ws://host:port/live, tried in turn
    Token token{};
};

Result<Pairing> parse_pairing(std::string_view text);
Result<Pairing> read_pairing_file(const std::filesystem::path& file);
Json pairing_json(const Pairing& pairing);

}  // namespace fa::live
