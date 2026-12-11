// The ad networks a playable ad can be checked against: size limits, how the page is measured (zip or html), which
// calls it must make and what it must not use. The data is tools/common/data/ad_networks.json, embedded in the binary
// like api_since.json, so it can be updated without code. Every network says where its figures come from (`sources`)
// and `checkedOn` says when the file was last compared with the networks' own pages: networks change their rules.
#pragma once

#include <string>

#include "fa/core/json.h"

namespace fa {

inline constexpr const char* kAdNetworksPath = "tools/common/data/ad_networks.json";

// The embedded table: {checkedOn, note, networks[{id, name, maxBytes, measuredOn ("zip" or "html"), singleFile, api{kind,
// ...}, forbidden[], sources[], unverified?, notes?}], notCovered[]}. An empty object when the file is not embedded.
const Json& ad_networks();

// The entry of `id` (case-insensitive) in ad_networks()["networks"], or a null Json.
Json ad_network(const std::string& id);

}  // namespace fa
