// The two secrets of a game's release export: the PACK KEY (32 random bytes: encrypts game.pak with ChaCha20-Poly1305) and the
// PACK-SIGNING SEED (an Ed25519 private key: signs game.pak, so a player that carries the public half can tell the pack was
// made by this game's developer). Both are per project and live OUTSIDE the project, in the developer's key store:
//
//   <FACTORIA_HOME or USERPROFILE/.factoria or HOME/.factoria>/keys/projects/<name>/
//       pack.key      64 hex characters and a newline
//       signing.key   64 hex characters and a newline (the Ed25519 seed of RFC 8032, as crypto.keygen writes it)
//
// <name> is the project's `id` in factoria.json (project_key_folder_name). Files are readable by their owner only. A key store
// folder inside the project is refused (a FACTORIA_HOME that points into the repository would put the secrets under version
// control).
//
// CI has no key store: the environment wins over the files, per key.
//   FACTORIA_PACK_KEY            the pack key, 64 hex characters
//   FACTORIA_PACK_SIGNING_SEED   the signing seed, 64 hex characters
// `project.keys {"action":"exportEnv","file":...}` writes both variables to a file for a CI secret store.
//
// A key is created the first time a release needs it (ensure_project_keys) and never replaced: the pack key and the signing
// seed are what every shipped copy of the game was made with. Losing the pack key means the packs already shipped cannot be
// re-made identical (the game still runs: the shipped player carries its own copy); losing the signing seed means a new key,
// which the installs already out there do not trust. Back the folder up (kProjectKeysBackupNote).
//
// No error, warning, result or log line ever carries a key; a bad value is described by its length and position only.
#pragma once

#include <array>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/crypto.h"
#include "fa/core/types.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/export_settings.h"

namespace fa {

struct EngineConfig;

inline constexpr const char* kPackKeyEnv = "FACTORIA_PACK_KEY";
inline constexpr const char* kPackSigningSeedEnv = "FACTORIA_PACK_SIGNING_SEED";

// For a caller's report after keys were created: say it, the developer must act on it.
inline constexpr const char* kProjectKeysBackupNote =
    "New release keys were created. Back up the key folder (a lost signing key means a new key, which the installs "
    "already out "
    "there do not trust for patches; a lost pack key means the packs you shipped cannot be rebuilt with the same key).";

struct ProjectKeyNeeds {
    bool packKey = false;
    bool signingKey = false;
};

enum class KeySource { Missing, File, Environment };
const char* key_source_name(KeySource source);  // "missing" | "file" | "environment"

// Where a project's keys are, without reading or creating anything.
struct ProjectKeyPaths {
    std::string projectId;  // `id` of factoria.json
    std::string name;       // the key folder's name, derived from the id
    std::string folder;     // the key folder (UTF-8, absolute when the home folder is); "" when no home folder is known
    std::string packKeyFile;
    std::string signingSeedFile;
    bool insideProject = false;  // the folder is inside the project's own folder: files there are refused
};

// The folder name for a project id: the id with every character outside letters, digits, `.`, `_` and `-` turned into `_`, no
// leading dot, at most 64 characters, a name Windows reserves (CON, NUL, COM1...) prefixed with `_`. When anything changed an
// 8-hex-digit hash of the exact id is appended, so two ids that clean up to the same text keep separate folders. "" for an empty
// id (the caller reports how to set one). A case-insensitive file system (Windows, macOS) shares one folder between two ids
// that differ only in case.
std::string project_key_folder_name(std::string_view projectId);

// Reads `id` from <projectDir>/factoria.json and derives the folder. Errors: no factoria.json, no `id` (the hint says how to set
// one), no home folder to put the key store in. `insideProject` is set, not an error: a project whose keys all come from the
// environment does not care where its key store would be.
Result<ProjectKeyPaths> project_key_paths(const std::string& projectDir,
                                          const ExportEnvLookup& env = system_export_env());

// A project's keys, loaded. Secrets are wiped when the object dies.
struct ProjectKeys {
    ProjectKeyPaths paths;
    crypto::Key packKey{};
    bool hasPackKey = false;
    KeySource packKeySource = KeySource::Missing;
    Ed25519KeyPair signing;  // seed and public key
    bool hasSigningKey = false;
    KeySource signingKeySource = KeySource::Missing;
    std::vector<std::string> created;   // what ensure_project_keys made, one sentence each ("" when it made nothing)
    std::vector<std::string> warnings;  // a key file other users can read, ...

    ProjectKeys() = default;
    ProjectKeys(const ProjectKeys&) = delete;
    ProjectKeys& operator=(const ProjectKeys&) = delete;
    ProjectKeys(ProjectKeys&& other) noexcept;
    ProjectKeys& operator=(ProjectKeys&& other) noexcept;
    ~ProjectKeys();

    // Lower-case hex of the public key and its id; "" without a signing key.
    std::string public_key_hex() const;
    std::string key_id_hex() const;
};

// Reads the keys that exist: the environment variables first, then the files. Never creates anything; a key that is not there
// is `hasX == false`. A variable or a file that is there but not a valid key is an Error (it never falls back to the other
// source: a CI that set a broken variable must not sign with a different key).
Result<ProjectKeys> load_project_keys(const std::string& projectDir, const ExportEnvLookup& env = system_export_env());

// load_project_keys, then makes the keys `needs` asks for and that are missing (files only; a variable that is set counts as
// present). Creating takes a lock on the key folder, so two exports at once make one key. Describes what it made in `created`;
// the caller shows kProjectKeysBackupNote when `created` is not empty. A key store inside the project is refused.
Result<ProjectKeys> ensure_project_keys(const std::string& projectDir, ProjectKeyNeeds needs,
                                        const ExportEnvLookup& env = system_export_env());

// The storage secret of a game ("storage": {"encryptionSecret"} of factoria.json, the input of the keys of encrypted saves:
// docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"), for the player slot a release export puts it in
// (fa/core/player_slot.h): empty when there is none. An Error when it is longer than the slot holds (kPlayerSlotStorageSecretMax
// bytes; project.create_storage_secret makes 64) or is not a string, that says the limit and how to make a new one. The manifest
// is the parsed factoria.json (Project::raw); project_storage_secret reads <projectDir>/factoria.json first.
Result<std::optional<std::string>> storage_secret_for_slot(const Json& manifest);
Result<std::optional<std::string>> project_storage_secret(const std::string& projectDir);

// A text of 64 hex characters (white space around it ignored) as 32 bytes. `what` names the source in the error ("the
// environment variable FACTORIA_PACK_KEY"); the error never holds the text, only its length and the position of the first
// character that is not hex.
Result<std::array<std::uint8_t, 32>> parse_key_hex(std::string_view text, const std::string& what);

// True when `path` is the folder `folder` or lies inside it (symlinks, case and short names resolved for the parts that exist).
// FAILS CLOSED: an empty path, or a path or folder that cannot be resolved (a symlink loop, ...), is reported as inside, because
// the callers use it to keep secrets out of the project.
bool path_is_inside(const std::string& path, const std::string& folder);

// For a run of the project in the editor, the CLI or a test: when factoria.json has platform.purchases.validate on, puts the project's
// signing public key into `cfg.validatorPublicKey`, so the game can verify the purchase validator's answers (an exported player
// reads the key from its player slot instead). Never creates a key: without one the game warns and every purchase stays pending.
// A key already set in `cfg` is kept.
void apply_project_validator_key(EngineConfig& cfg, const std::string& projectDir,
                                 const ExportEnvLookup& env = system_export_env());

// Registers `project.keys` (status, create, exportEnv) for the project in `projectDir`.
void register_project_keys_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
