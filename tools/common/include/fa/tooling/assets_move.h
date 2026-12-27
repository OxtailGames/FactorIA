// `assets.move`: rename or move files and folders without breaking the project. The sidecar files go along, and every place
// that names what moved (project.graph's references: scenes, prefabs, data documents, factoria.json, scripts, models,
// dialogues) is rewritten in place, so the rest of each file keeps its bytes.
#pragma once

#include <atomic>
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/json.h"

namespace fa {

class CommandRegistry;
class Engine;

// A test's way to make a write fail: true fails the step ("write", "rename" or "replace") on this file.
using AssetMoveFault = std::function<bool(std::string_view step, const std::string& path)>;

// One move, worked out from the files on disk. Paths are project-relative with forward slashes.
class AssetMove {
public:
    // Reads the project and works out everything the move does; writes nothing. Safe on a worker thread. Throws
    // CommandError (a refusal, or a cancelled scan).
    static AssetMove plan(const std::string& projectDir, const Json& args, const std::atomic<bool>* cancel = nullptr);

    // Writes it, all or nothing: on failure every file is as it was and a CommandError says why. Safe on a worker thread.
    void commit(const AssetMoveFault& fault = {});

    Json result() const;   // the command's answer; `dryRun` until commit()
    bool dry_run() const;  // what the arguments asked for
    // Where `path` (a file or a folder) ends up, "" when the move does not move it. A folder that moves takes every path
    // under it, existing or not.
    std::string moved_to(const std::string& path) const;
    // The new path for a string a component holds that names a moved file, as the files on disk are rewritten; nullptr
    // for any other string (a folder, a name).
    const std::string* followed(const std::string& written) const;
    // Every rename: whole folders and single files, sidecars included.
    const std::vector<std::pair<std::string, std::string>>& renames() const;
    // The files whose content the move rewrites, by the name they had before and by the one they have after.
    std::vector<std::pair<std::string, std::string>> rewrites() const;
    // How many files other than the moved ones are rewritten.
    std::size_t other_files_rewritten() const;

private:
    struct Data;
    std::shared_ptr<Data> d_;
    friend struct AssetMoveBuilder;
};

struct AssetMoveHooks {
    // After planning and before writing, for a dry run too: throws CommandError to refuse (unsaved work, a locked file).
    std::function<void(const AssetMove&)> check;
    // After the files moved: what holds paths in memory follows them.
    std::function<void(const AssetMove&)> applied;
    AssetMoveFault fault;
};

// The extension that says what a file is (".png", ".scene.json"): a rename keeps it.
std::string asset_kind_suffix(const std::string& path);
// A folder the engine looks for by its name ("scenes"): it does not move.
bool asset_folder_fixed(const std::string& path);

// The command: plan, check, commit, applied.
Json run_asset_move(const std::string& projectDir, const Json& args, const AssetMoveHooks& hooks = {});

// Registers assets.move (or replaces its handler: a host adds its own hooks).
void register_asset_move_command(CommandRegistry& registry, const std::string& projectDir, AssetMoveHooks hooks = {});

// The open world following a move, a piece at a time: its components' paths and its prefab links.
class AssetMoveFollow {
public:
    // Moves the watch of the files and the scene's own path at once (Engine::files_moved).
    AssetMoveFollow(Engine& engine, const AssetMove& move);
    ~AssetMoveFollow();
    // Goes on for about `budgetMs` (0: to the end). True once every component has been looked at.
    bool step(double budgetMs);

private:
    struct State;
    std::unique_ptr<State> s_;
};

// The hooks of a running engine. check: refuses while the world is a Play session's. apply: the open world's paths, the
// scene's own path and the watch of the files follow the move, so hot reload sees no file deleted and created.
void check_engine_for_move(Engine& engine);
void apply_asset_move(Engine& engine, const AssetMove& move);

}  // namespace fa
