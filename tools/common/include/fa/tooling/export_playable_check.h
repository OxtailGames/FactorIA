// Checks of a playable ad against the rules of an ad network (docs/exporting/EXPORTING_PLAYABLE.md, "Checks per network"): the size
// the network measures, the addresses and requests the page makes, the install call it must reach, the APIs it must not use and the
// orientation it must declare. A pure function over the bytes the export wrote and the network's record of
// tools/common/data/ad_networks.json (fa/tooling/ad_networks.h): fast, no player needed.
#pragma once

#include <cstdint>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"

namespace fa {

// What an export of a playable ad wrote.
struct PlayableArtifact {
    std::string html;         // the page's text (the data blocks of the player, wasm and pack are base64 inside it)
    std::string network;      // the network the page was made for ("" = one page for every network)
    std::string orientation;  // "portrait", "landscape" or "auto" (what factoria.json declares; "auto" = both)
    bool hasZip = false;      // a zip was written (google and tiktok)
    std::uint64_t zipBytes = 0;
    std::vector<std::string> zipEntries;  // names inside the zip
    bool hasStoreUrl = true;              // storeUrl, iosUrl or androidUrl was given
    // The game's own scripts (name, source), scanned for addresses and forbidden APIs. The engine's player is not scanned.
    std::vector<std::pair<std::string, std::string>> scripts;
};

// The findings for one network record (an entry of ad_networks()["networks"]): an array of {network, kind: size | external_url |
// forbidden_api | missing_cta | orientation, severity: error | warning, message, hint}, in a fixed order (size, external_url,
// forbidden_api, missing_cta, orientation; inside a kind, by the order found or by name). Never throws; any bytes are accepted.
Json check_playable(const PlayableArtifact& artifact, const Json& network);

// The result for the network named in the artifact, or for every network of the table when it names none:
// {checkedOn, findings: [...every finding of every network...], table: [{network, name, measuredOn, bytes, limit, verdict, text,
// errors, warnings, unverified, source}]}. `table` has one row per network, in the table's order.
Json check_playable_networks(const PlayableArtifact& artifact);

// One line per row of `table`, for the export's size report.
std::vector<std::string> playable_table_lines(const Json& result);

}  // namespace fa
