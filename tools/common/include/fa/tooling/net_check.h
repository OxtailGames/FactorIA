// `net.check`: what in a multiplayer game's files, and in a session played by `play.auto {clients}`, will go wrong or
// cost more than it needs to (docs/MULTIPLAYER.md, "Finding out what goes wrong").
#pragma once

#include <cstddef>
#include <string>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

class CommandRegistry;

struct NetCheckOptions {
    std::string session;                      // a play.auto {clients} session's name; empty = the files only
    double budgetBytesPerSecond = 2048;       // of one entity, sent to one client
    std::size_t maxFindings = 200;            // the rest is counted, not listed
};

// {findings: [{kind, severity, file?, line?, entity?, field?, why, fix}], total, checked: {scenes, prefabs, scripts,
// session?}, notes: []}. The findings are in a fixed order (kind, then file, entity, field and line).
Result<Json> net_check(const std::string& projectDir, const NetCheckOptions& options);

void register_net_check_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
