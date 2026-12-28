// Project checkpoints: snapshots of every file of a project, so a run of an AI (which edits scripts, tests and assets
// directly) can be taken back as a whole. Stored in <project>/.factoria/checkpoints/:
//   objects/<2 hex>/<sha256>   the content of each distinct file, once (a later checkpoint only copies what changed)
//   <id>.json                  one manifest per checkpoint: id, label, created, files: path -> {hash, size}
//   stat-cache.json            path -> {size, mtime, hash}: an unchanged file is not read again
// Every file of the project is included (assets too) except the folders the other project walks skip: folders starting
// with '.', node_modules and a top-level build/. The newest kCheckpointLimit checkpoints are kept; objects no manifest
// uses are deleted. Commands: checkpoint.create, checkpoint.list, checkpoint.diff, checkpoint.read, checkpoint.restore.
#pragma once

#include <filesystem>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/types.h"

namespace fa {

// How many checkpoints are kept; creating one beyond that deletes the oldest.
inline constexpr int kCheckpointLimit = 30;

struct CheckpointInfo {
    std::string id;  // "20261022-153012-7": UTC time and a sequence number, never reused
    std::string label;
    std::int64_t created = 0;  // epoch seconds
    int files = 0;
    std::uint64_t bytes = 0;  // total size of the files it holds (not what it adds on disk)
};

struct CheckpointCreated {
    CheckpointInfo info;
    std::uint64_t bytesStored = 0;  // bytes newly copied into objects/ (0 when nothing changed since the last one)
    int filesHashed = 0;            // files that had to be read (the others were found unchanged by size and mtime)
};

// What differs between a checkpoint and the files now (project-relative paths, forward slashes, sorted).
struct CheckpointDiff {
    std::vector<std::string> modified;          // in both, content differs
    std::vector<std::string> added;             // exist now, not in the checkpoint
    std::vector<std::string> deleted;           // in the checkpoint, gone now
    std::map<std::string, std::string> hashes;  // of `modified` and `added`: the SHA-256 each had when compared
    bool empty() const { return modified.empty() && added.empty() && deleted.empty(); }
};

struct CheckpointRestored {
    CheckpointDiff changes;         // what restore did: modified/deleted files written back, added files deleted
    std::string safetyId;           // the automatic "Before restoring <label>" checkpoint: restoring it takes this back
    std::vector<std::string> kept;  // AI tools' configuration files that differ and were left as they are
};

// Where a checkpoint keeps the saved content of each of `paths` (project-relative), reading its list once: an empty
// path in the result = the checkpoint holds no such file. For reading many files away from the editor's thread.
Result<std::vector<std::filesystem::path>> checkpoint_objects(const std::string& projectDir, const std::string& id,
                                                              const std::vector<std::string>& paths);

Result<CheckpointCreated> checkpoint_create(const std::string& projectDir, const std::string& label);
std::vector<CheckpointInfo> checkpoint_list(const std::string& projectDir);  // newest first
Result<CheckpointDiff> checkpoint_diff(const std::string& projectDir, const std::string& id);
// The bytes one file had at a checkpoint (`path` project-relative, forward slashes). An unknown id or a path the checkpoint
// does not hold is an Error with a "did you mean". Changes nothing.
Result<std::string> checkpoint_read(const std::string& projectDir, const std::string& id, const std::string& path);
// The paths a checkpoint holds, sorted.
Result<std::vector<std::string>> checkpoint_files(const std::string& projectDir, const std::string& id);
// Puts the project back as the checkpoint had it. With `only`, just those files (project-relative, forward slashes) are
// touched and every other file stays as it is now (the editor reverts one AI run without taking back what another run did
// at the same time); a name in `only` that does not differ from the checkpoint is ignored. The AI tools' configuration
// (fs::is_ai_config_path) is left as it is and listed in `kept`, unless `includeAiConfig`: that is for the user's own
// Revert, never for a command an agent can call.
Result<CheckpointRestored> checkpoint_restore(const std::string& projectDir, const std::string& id,
                                              const std::optional<std::vector<std::string>>& only = std::nullopt,
                                              bool includeAiConfig = false);

// A restore of a few files in two steps, for a caller that must not wait for the disk on its own thread. The first does
// everything that reads and copies what will be written into .factoria/checkpoints/staging; the second only renames
// those files into place, so it takes the same time whatever their size.
struct CheckpointStaged {
    struct File {
        std::string path;                      // project-relative, forward slashes
        std::filesystem::path target, staged;  // staged empty: the target is removed
        bool existed = false;                  // and what the target was when this was made
        std::uint64_t size = 0;
        std::int64_t modified = 0;
        std::string hash;   // SHA-256 of what was there ("" = no file)
        bool done = false;  // put in place by checkpoint_commit_restore
    };
    std::filesystem::path root;
    std::vector<File> files;      // those that differ from the checkpoint
    CheckpointRestored restored;  // what putting it in place does
    std::shared_ptr<void> hold;   // removes what was not put in place when the last copy goes
};
// Changes no file of the project. `paths`, `includeAiConfig`: as `only` of checkpoint_restore. The safety checkpoint it
// makes (restored.safetyId) holds these paths only: restoring it takes this back and touches nothing else. Such partial
// checkpoints are not listed and are not counted against kCheckpointLimit, so restoring one file at a time never
// pushes out the checkpoints of whole projects.
Result<CheckpointStaged> checkpoint_stage_restore(const std::string& projectDir, const std::string& id,
                                                  const std::vector<std::string>& paths, bool includeAiConfig = false);
// Puts a staged restore in place. Fails, having changed nothing, when a file is no longer as it was when staged; a file
// that then cannot be written or removed is also a failure, and `done` says which others were.
Result<CheckpointRestored> checkpoint_commit_restore(CheckpointStaged& staged);

// checkpoint.{create,list,diff,read,restore}
void register_checkpoint_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
