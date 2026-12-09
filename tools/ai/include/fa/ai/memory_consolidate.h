// Tidying the project memory (memory.h): a pass that merges duplicates, drops facts that name something that is gone and links
// entries that talk about the same thing (docs/ai-providers/AI_PROVIDERS_EXTENSIONS.md, "Project memory").
//
// The RULES always run, with no model:
//   * merge: two entries of the same kind AND the same source whose normalized text (lower case, punctuation and spaces folded) is
//     equal, or one that contains the other as whole words (the shorter one at least 12 characters: "player speed is 4" is not inside
//     "player speed is 40"). The OLDER id stays with the longer text, the links are joined (links to the removed id are moved to the
//     kept one) and the newest lastSeen stays. The entry that goes away, and the survivor's old text when it changes, are put on the
//     store's `deleted` list ("merged into mem-N"), so ai.memory_set {restore} brings them back.
//   * drop: a FACT whose text names a project file (a path with a folder, written in backticks or with a `/`: never a bare name, a
//     number like 16.6/33.3, a URL or a drive path) that is not in the project, or a command (`scene.load`, in backticks, whose first
//     part is a command group of this build) that no longer exists (a `project.<name>` command is not judged when the project has
//     tools/*.js: they may not be loaded). The reason says which. A decision or a preference is never dropped by this rule. A dropped
//     entry goes to the `deleted` list. The rule does nothing, and says so in `notes`, when the folder has no factoria.json or when
//     more than half of the (at least four) files the facts name are missing: the project is probably not loaded.
//   * link: entries that name the same file, command or `entity` (a word in backticks) are linked to each other, in both
//     directions (a name that more than six entries share is too general and links nothing).
// The MODEL part runs only when asked (`useModel`) and a text model can be reached (an AI role is configured): it gets the entries
// that are left (the newest 150) and answers with ONE JSON object, {"merge":[{"keep","drop":[],"text"?,"reason"}],"link":[{"a","b","reason"}]}.
// Every id in the reply is checked against the store: an operation that names an id that does not exist, one the model was not
// shown, entries of two kinds or an id already merged away is ignored and reported, never applied. It may never remove a `user`
// entry, and a merge into one keeps the user's text (the model's `text` is ignored); a text the model wrote is stored as source `ai`.
// A reply that is not JSON, or has the wrong shape, changes nothing: the result of the rules stays. `<private>` spans of a text the
// model writes are stripped.
//
// Before anything is changed the old file is copied to memory.json.bak (the five newest copies are kept: .bak, .bak.1 ...); a dry run
// changes nothing and writes no backup. A pass that would push out more originals than the `deleted` list has room for, without
// forgetting a deletion made by a person, changes nothing and says so in `notes`. A memory file that cannot be read is an error, and
// is not moved aside.
#pragma once

#include <functional>
#include <string>
#include <vector>

#include "fa/ai/config.h"
#include "fa/ai/memory.h"
#include "fa/ai/text_model.h"
#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::ai {

inline constexpr const char* kMemoryBackupFile = ".factoria/ai/memory.json.bak";
inline constexpr int kMemoryConsolidateEveryRuns = 20;  // memory.consolidateEveryRuns default

struct ConsolidateOptions {
    bool dryRun = false;   // report what would change; write nothing (no backup either)
    bool useModel = true;  // ask a text model for merges and links when one can be reached
    TextModelOptions
        text;  // the role that answers (default: fast, which falls back to the orchestrator) and the usage hook
    // Used instead of the configured role (tests): the model of the model part.
    TextModel model;
};

struct ConsolidateResult {
    bool dryRun = false;
    bool changed = false;       // the store was (or, in a dry run, would be) changed
    std::string backup;         // the backup file written ("" in a dry run or when nothing changed)
    std::vector<Json> merged;   // {kept, removed:[id], reason, by rules|model}
    std::vector<Json> dropped;  // {id, kind, text, reason, by}
    std::vector<Json> linked;   // {a, b, reason, by}
    std::vector<Json> ignored;  // model operations that were not applied: {what, why}
    std::vector<std::string>
        notes;  // a step that was skipped, and why (no factoria.json, most files missing, no room to keep the originals)
    bool modelUsed = false;       // a model reply was applied (or checked)
    std::string modelNote;        // why the model part did not run, or what it did
    Json model = Json::object();  // {role, provider, model} of the model that answered
    Json to_json() const;
    // One line for a chat or a terminal: "2 merged, 1 dropped, 3 linked".
    std::string summary() const;
};

// The pass over the project's memory. `registry` says which commands exist (a fact that names one that is gone is stale). An error
// when the project memory cannot be read or written (nothing is changed then); a model that fails is not an error: its note says
// why and the rules' result stands.
Result<ConsolidateResult> memory_consolidate(std::string_view projectDir, const AiConfig& cfg,
                                             const CommandRegistry& registry, const ConsolidateOptions& options = {});

}  // namespace fa::ai
