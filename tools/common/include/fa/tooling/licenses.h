// SPDX licence identifiers of assets (`provenance.licenseId` in assets.json, schemas/assets.schema.json) and what each
// one asks of a game that ships the asset. The credits and the export's licence check read the flags; the provenance
// writers and the schema checks read the validators. docs/ASSETS.md ("Provenance and store disclosure") has the fields.
#pragma once

#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

// What a licence asks of a game that ships an asset under it. This is a summary to catch mistakes, not legal advice.
struct LicenseInfo {
    std::string id;     // "CC-BY-4.0", or "LicenseRef-Proprietary"
    std::string name;   // "Creative Commons Attribution 4.0 International"
    bool known = true;  // false for LicenseRef-*: a licence of the game's own, whose terms the engine cannot know
    bool needsAttribution = false;  // the credits must name the author (and the licence)
    bool allowsCommercial = true;   // a game that is sold may ship it (false: CC-BY-NC-*)
    bool shareAlike = false;        // the derived work (and a game that embeds the asset) must carry the same terms
    bool noDerivatives = false;     // the asset may be shipped only as it is (no editing, cropping, recolouring)
};

// The table of known SPDX ids, in the order of the docs.
std::span<const LicenseInfo> known_licenses();
// Every known id (not LicenseRef-*), for did_you_mean and enums.
std::vector<std::string> known_license_ids();

// True for "LicenseRef-" followed by 1 or more of letters, digits, '.' and '-'.
bool is_license_ref(std::string_view id);

// The licence of `id` (an SPDX id of the table, matched exactly, or a LicenseRef-*), or nullopt. A LicenseRef-* answers
// known=false, needsAttribution=false, allowsCommercial=true, no share-alike, no no-derivatives: a caller that must be
// careful checks `known` and asks the person.
std::optional<LicenseInfo> license_info(std::string_view id);

// Checks `id`: a known SPDX id or LicenseRef-*. The error names the id, offers the closest ids ("CC-BY-4" -> "CC-BY-4.0")
// and says how to write a licence the table does not have (LicenseRef-MyStudio).
Result<void> validate_license_id(std::string_view id, const std::string& pointer = "licenseId");

// Checks the M117 fields of a provenance object: `licenseId` (validate_license_id), `caption` and `attribution` (strings
// of 1 to 1000 characters, valid UTF-8). The pointer of an error starts with `pointer` ("assets/hero.png/provenance").
// Fields it does not know are left to the schema.
Result<void> validate_provenance_extras(const Json& provenance, const std::string& pointer = "provenance");

}  // namespace fa
