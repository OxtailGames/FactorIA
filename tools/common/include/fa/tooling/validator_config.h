// validator.json: the server's own configuration, on the server (never in the game project, never shipped: it holds the
// secrets of the stores). Its top-level keys are the checkers' names; each value is that checker's section:
//
//   { "fake": { "enabled": true } }
//   { "server": { "trustedProxies": ["127.0.0.1", "10.0.0.0/8"], "globalRateLimit": 6000 } }
//
// "server" is the one section that is not a store: the settings of the HTTP side. `trustedProxies` lists the peers (IPv4 addresses
// or a.b.c.d/n ranges) whose X-Forwarded-For / X-Real-IP the rate limit believes (default: 127.0.0.0/8, so a terminator on the same
// machine works); `globalRateLimit` is the ceiling of POST requests per window for every address together.
//
// An unknown section is an error with "did you mean". A missing file is not an error for `fake`-less tests, but the server says
// that no store is configured, and every purchase request is then a signed refusal that names the sections that exist.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

// The "server" section of validator.json.
struct ValidatorServerSettings {
    // Trusted peers as IPv4 ranges: {network, mask}, host byte order. Loopback unless validator.json says otherwise.
    struct Range {
        std::uint32_t network = 0, mask = 0;
    };
    std::vector<Range> trustedProxies = {{0x7F000000u, 0xFF000000u}};
    int globalRateLimit = -1;  // -1: not set in the file (the options' value applies)
    // The "scores" section as written (validator_scores.h reads it when the app starts: it needs the game id and the folder of the
    // file); null when the file has none.
    Json scores;

    bool is_trusted(const std::string& ipv4) const;
};
// "a.b.c.d" as a number; false when it is not an IPv4 address.
bool parse_ipv4(const std::string& text, std::uint32_t& out);

// Reads `text` (the content of a validator.json; `source` names it in errors) and installs a configured checker in `checkers`
// for each section. The error says the file, the JSON pointer, what is wrong and how to fix it.
// `settings` (optional) receives the "server" section; without it that section is read and checked but dropped.
Result<void> parse_validator_config(const std::string& text, const std::string& source, ValidatorCheckers& checkers,
                                    ValidatorServerSettings* settings = nullptr);
// The same from a file (UTF-8 path). A file that does not exist is an error naming the path.
Result<void> load_validator_config(const std::string& path, ValidatorCheckers& checkers,
                                   ValidatorServerSettings* settings = nullptr);

}  // namespace fa
