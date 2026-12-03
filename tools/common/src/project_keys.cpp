#include "fa/tooling/project_keys.h"

#include <algorithm>
#include <cctype>
#include <cstring>
#include <filesystem>

#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/private_file.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/feedback_share.h"
#include "fa/tooling/player_slot_patch.h"
#include "util.h"

namespace fa {
namespace stdfs = std::filesystem;

namespace {

constexpr std::uintmax_t kMaxKeyFileSize = 4096;  // a key file is one line of 64 characters
constexpr std::size_t kMaxFolderName = 64;
constexpr const char* kPackKeyFileName = "pack.key";
constexpr const char* kSigningSeedFileName = "signing.key";
constexpr const char* kKeysLockFileName = "keys.lock";

[[noreturn]] void fail(std::string_view code, const std::string& message, const std::string& hint = {}) {
    throw CommandError(std::string(code), message, hint);
}

std::string trimmed_copy(std::string_view text) {
    std::size_t b = 0, e = text.size();
    while (b < e && std::isspace(static_cast<unsigned char>(text[b]))) ++b;
    while (e > b && std::isspace(static_cast<unsigned char>(text[e - 1]))) --e;
    return std::string(text.substr(b, e - b));
}

bool reserved_windows_name(std::string_view name) {
    std::string stem(name.substr(0, name.find('.')));
    for (char& c : stem) c = static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
    if (stem == "CON" || stem == "PRN" || stem == "AUX" || stem == "NUL") return true;
    return stem.size() == 4 && (stem.compare(0, 3, "COM") == 0 || stem.compare(0, 3, "LPT") == 0) && stem[3] >= '0' &&
           stem[3] <= '9';
}

std::string abs_folder(const std::string& text) {
    std::error_code ec;
    stdfs::path p = stdfs::absolute(fs::path_from_utf8(text), ec);
    return ec ? text : fs::path_to_utf8(p);
}

// The folder that holds every project's key folder. "" and `why` when the machine has no home folder to put it in.
std::string key_store_root(const ExportEnvLookup& env, std::string* why) {
    if (auto h = env("FACTORIA_HOME"); !h.empty()) {
        const stdfs::path p = fs::path_from_utf8(h);
        if (!p.is_absolute()) {
            *why = "FACTORIA_HOME is a relative path, which would put the key store wherever the program runs.";
            return {};
        }
        return fs::path_to_utf8(p / "keys" / "projects");
    }
#ifdef _WIN32
    const char* homeVar = "USERPROFILE";
#else
    const char* homeVar = "HOME";
#endif
    if (auto h = env(homeVar); !h.empty()) {
        const stdfs::path p = fs::path_from_utf8(h);
        if (!p.is_absolute()) {
            *why =
                std::string(homeVar) + " is a relative path, which would put the key store wherever the program runs.";
            return {};
        }
        return fs::path_to_utf8(p / ".factoria" / "keys" / "projects");
    }
    *why = std::string("This computer has no home folder for FactorIA (neither FACTORIA_HOME nor ") + homeVar +
           " is set).";
    return {};
}

Error no_home_error(const std::string& why) {
    return make_error(
        "Cannot find where the release keys live: " + why,
        "Set FACTORIA_HOME to a folder outside your project (the keys go to $FACTORIA_HOME/keys/projects/<name>), or "
        "give the keys through the environment: FACTORIA_PACK_KEY and FACTORIA_PACK_SIGNING_SEED.");
}

Error inside_project_error(const ProjectKeyPaths& paths, const std::string& projectDir) {
    return make_error(
        "The release key folder '" + paths.folder + "' is inside the project folder '" + projectDir +
            "': the keys would be committed or shipped with the game, so FactorIA does not read or write them there.",
        "Point FACTORIA_HOME at a folder outside the project (for example your home folder), or give the keys through "
        "the environment: FACTORIA_PACK_KEY and FACTORIA_PACK_SIGNING_SEED.");
}

void wipe(std::string& s) {
    if (!s.empty()) crypto::secure_zero(s.data(), s.size());
}

// Wipes the secret it watches when the scope ends, whatever path leaves it (early returns, errors).
struct WipeGuard {
    std::string* text = nullptr;
    std::uint8_t* bytes = nullptr;
    std::size_t size = 0;
    explicit WipeGuard(std::string& s) : text(&s) {}
    template <std::size_t N>
    explicit WipeGuard(std::array<std::uint8_t, N>& a) : bytes(a.data()), size(a.size()) {}
    explicit WipeGuard(std::vector<std::uint8_t>& v) : bytes(v.data()), size(v.size()) {}
    WipeGuard(const WipeGuard&) = delete;
    WipeGuard& operator=(const WipeGuard&) = delete;
    ~WipeGuard() {
        if (text) wipe(*text);
        if (bytes) crypto::secure_zero(bytes, size);
    }
};

// A key from an environment variable; unset or blank = not there.
struct EnvKey {
    bool present = false;
    std::array<std::uint8_t, 32> bytes{};
};

Result<EnvKey> read_env_key(const ExportEnvLookup& env, const char* name) {
    std::string text = env(name);
    WipeGuard textGuard(text);
    EnvKey out;
    std::string trimmed = trimmed_copy(text);
    WipeGuard trimmedGuard(trimmed);
    if (trimmed.empty()) return out;
    auto parsed = parse_key_hex(trimmed, std::string("the environment variable ") + name);
    if (!parsed) return parsed.error();
    WipeGuard parsedGuard(*parsed);
    out.present = true;
    out.bytes = *parsed;
    return out;
}

Result<std::array<std::uint8_t, 32>> read_key_file(const stdfs::path& file, const std::string& shown,
                                                   std::vector<std::string>& warnings) {
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec))
        return make_error("The key file '" + shown + "' is not a file.",
                          "Delete it and let FactorIA create a new key, or restore it from your backup.");
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (!ec && size > kMaxKeyFileSize)
        return make_error("The key file '" + shown + "' is " + std::to_string(size) +
                              " bytes; a key file is one line of 64 hex characters.",
                          "Restore the file from your backup.");
    auto bytes = fs::read_bytes(fs::path_to_utf8(file));
    if (!bytes)
        return make_error("Cannot read the key file '" + shown + "': " + bytes.error().message, bytes.error().hint);
    WipeGuard bytesGuard(*bytes);
    std::string text(reinterpret_cast<const char*>(bytes->data()), bytes->size());
    WipeGuard textGuard(text);
    auto parsed = parse_key_hex(text, "the key file '" + shown + "'");
#if !defined(_WIN32)
    const auto perms = stdfs::status(file, ec).permissions();
    if (!ec && (perms & (stdfs::perms::group_all | stdfs::perms::others_all)) != stdfs::perms::none)
        warnings.push_back("The key file '" + shown +
                           "' can be read by other users of this computer; run `chmod 600` on it.");
#endif
    if (!parsed) return parsed.error();
    std::array<std::uint8_t, 32> out = *parsed;
    crypto::secure_zero(parsed->data(), parsed->size());
    return out;
}

Result<ProjectKeyPaths> key_paths_impl(const std::string& projectDir, const ExportEnvLookup& env, bool requireId);

Result<ProjectKeys> load_impl(const std::string& projectDir, const ExportEnvLookup& env, bool tolerateInside,
                              ProjectKeyNeeds needs = {true, true}) {
    // The environment first: it wins over the files, per key.
    auto packEnv = read_env_key(env, kPackKeyEnv);
    if (!packEnv) return packEnv.error();
    WipeGuard packEnvGuard(packEnv->bytes);
    auto seedEnv = read_env_key(env, kPackSigningSeedEnv);
    if (!seedEnv) return seedEnv.error();
    WipeGuard seedEnvGuard(seedEnv->bytes);

    // A key kept in the key store is found by the project's id. A CI that gives every key it needs in the environment has no
    // use for the store, so a project without an id works there.
    const bool needFiles = (needs.packKey && !packEnv->present) || (needs.signingKey && !seedEnv->present) ||
                           (!packEnv->present && !seedEnv->present);
    auto paths = key_paths_impl(projectDir, env, needFiles);
    if (!paths) return paths.error();
    ProjectKeys keys;
    keys.paths = *paths;

    bool filesUsable = false;
    if (needFiles) {
        if (keys.paths.folder.empty()) {
            // No home folder: the files cannot exist, which is "missing" for a load (ensure reports it when it must create).
            filesUsable = false;
        } else if (keys.paths.insideProject) {
            if (!tolerateInside) return inside_project_error(keys.paths, projectDir);
        } else {
            filesUsable = true;
        }
    }

    if (packEnv->present) {
        keys.packKey = packEnv->bytes;
        keys.hasPackKey = true;
        keys.packKeySource = KeySource::Environment;
    } else if (filesUsable) {
        std::error_code ec;
        const stdfs::path file = fs::path_from_utf8(keys.paths.packKeyFile);
        if (stdfs::exists(file, ec)) {
            auto k = read_key_file(file, keys.paths.packKeyFile, keys.warnings);
            if (!k) return k.error();
            WipeGuard kGuard(*k);
            keys.packKey = *k;
            keys.hasPackKey = true;
            keys.packKeySource = KeySource::File;
        }
    }

    if (seedEnv->present) {
        keys.signing = ed25519_keypair_from_seed(seedEnv->bytes);
        keys.hasSigningKey = true;
        keys.signingKeySource = KeySource::Environment;
    } else if (filesUsable) {
        std::error_code ec;
        const stdfs::path file = fs::path_from_utf8(keys.paths.signingSeedFile);
        if (stdfs::exists(file, ec)) {
            auto k = read_key_file(file, keys.paths.signingSeedFile, keys.warnings);
            if (!k) return k.error();
            WipeGuard kGuard(*k);
            keys.signing = ed25519_keypair_from_seed(*k);
            keys.hasSigningKey = true;
            keys.signingKeySource = KeySource::File;
        }
    }
    return keys;
}

Result<void> write_key_file(const std::string& file, const std::array<std::uint8_t, 32>& key) {
    std::string text = crypto::hex_encode(key);
    WipeGuard guard(text);
    text += '\n';
    return fs::write_private(file, text);
}

}  // namespace

// ---- Names and paths ----------------------------------------------------------------------------------------------------

const char* key_source_name(KeySource source) {
    switch (source) {
        case KeySource::File: return "file";
        case KeySource::Environment: return "environment";
        default: return "missing";
    }
}

std::string project_key_folder_name(std::string_view id) {
    if (id.empty()) return {};
    std::string name;
    bool changed = false;
    for (unsigned char c : id) {
        const bool ok = std::isalnum(c) || c == '.' || c == '_' || c == '-';
        // Upper-case letters count too: on a case-insensitive file system (macOS, Windows) "Com.X" and "com.x" are one folder.
        if (!ok || c >= 0x80 || std::isupper(c)) changed = true;
        name += (ok && c < 0x80) ? static_cast<char>(c) : '_';
    }
    // Several bytes of one UTF-8 character become several underscores; the hash tells such names apart.
    if (!name.empty() && name.front() == '.') {
        name.front() = '_';
        changed = true;
    }
    if (!name.empty() && name.back() == '.') {
        name.back() = '_';
        changed = true;
    }
    if (name.size() > kMaxFolderName) {
        name.resize(kMaxFolderName);
        changed = true;
    }
    if (reserved_windows_name(name)) {
        name.insert(name.begin(), '_');
        changed = true;
    }
    if (changed) {
        const auto digest =
            crypto::sha256(std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(id.data()), id.size()));
        name += "-" + crypto::hex_encode(std::span<const std::uint8_t>(digest.data(), 4));
    }
    return name;
}

bool path_is_inside(const std::string& path, const std::string& folder) {
    // Fail closed: this guards where secrets are written, so a path or folder that cannot be resolved (empty, a symlink loop, a
    // name the file system refuses) counts as inside and the caller refuses it.
    if (path.empty() || folder.empty()) return true;
    std::error_code ec;
    stdfs::path root = stdfs::weakly_canonical(stdfs::absolute(fs::path_from_utf8(folder), ec), ec);
    if (ec) return true;
    stdfs::path p = stdfs::weakly_canonical(stdfs::absolute(fs::path_from_utf8(path), ec), ec);
    if (ec) return true;
    // Walk up from the path; the first part that exists and is the same file as `folder` says it is inside (`equivalent`
    // resolves links, case and short names where the system has them). A folder that does not exist yet cannot be compared that
    // way, so the resolved text is compared too.
    for (;;) {
        if (p == root) return true;
        std::error_code e2;
        const bool exists = stdfs::exists(p, e2);
        if (e2) return true;
        if (exists) {
            const bool same = stdfs::equivalent(p, root, e2);
            if (!e2 && same) return true;
        }
        const stdfs::path parent = p.parent_path();
        if (parent.empty() || parent == p) return false;
        p = parent;
    }
}

Result<std::optional<std::string>> storage_secret_for_slot(const Json& manifest) {
    if (!manifest.is_object()) return std::optional<std::string>();
    const auto storage = manifest.find("storage");
    if (storage == manifest.end() || !storage->is_object()) return std::optional<std::string>();
    const auto secret = storage->find("encryptionSecret");
    if (secret == storage->end() || secret->is_null()) return std::optional<std::string>();
    if (!secret->is_string())
        return make_error("factoria.json /storage/encryptionSecret is not a string.",
                          "Delete the field and run `factoria call project.create_storage_secret` for a random one "
                          "(saves written with the old secret cannot be opened afterwards).");
    std::string text = secret->get<std::string>();
    if (text.empty()) return std::optional<std::string>();
    if (text.size() > kPlayerSlotStorageSecretMax)
        return make_error(
            "factoria.json /storage/encryptionSecret is " + std::to_string(text.size()) +
                " bytes, and the player slot that carries it in a release export holds at most " +
                std::to_string(kPlayerSlotStorageSecretMax) + ".",
            "Make a shorter one: delete the field and run `factoria call project.create_storage_secret` (it makes 64 "
            "hex characters). A NEW secret cannot open the saves written with the old one (they read as damaged), so "
            "do this before the first release, or write a migration that reads the old saves with the old build.");
    return std::optional<std::string>(std::move(text));
}

Result<std::optional<std::string>> project_storage_secret(const std::string& projectDir) {
    auto j = load_json_file(fs::path_to_utf8(fs::path_from_utf8(projectDir) / "factoria.json"));
    if (!j) return j.error();
    return storage_secret_for_slot(*j);
}

namespace {
Result<ProjectKeyPaths> key_paths_impl(const std::string& projectDir, const ExportEnvLookup& env, bool requireId) {
    const stdfs::path manifest = fs::path_from_utf8(projectDir) / "factoria.json";
    auto j = load_json_file(fs::path_to_utf8(manifest));
    if (!j)
        return make_error("Cannot find the key folder of the project '" + projectDir + "': " + j.error().message,
                          j.error().hint);
    ProjectKeyPaths out;
    if (j->is_object()) {
        auto it = j->find("id");
        if (it != j->end() && it->is_string()) out.projectId = it->get<std::string>();
    }
    out.name = project_key_folder_name(out.projectId);
    if (out.name.empty() && !requireId) return out;  // every key the caller needs comes from the environment
    if (out.name.empty())
        return make_error(
            "factoria.json of '" + projectDir +
                "' has no \"id\", and the release keys are kept under the project's id.",
            "Set \"id\" in factoria.json to a reverse-domain name that stays the same for the life of the game, for "
            "example \"com.yourstudio.yourgame\".");
    std::string why;
    const std::string root = key_store_root(env, &why);
    if (root.empty()) {
        // No home folder: the paths stay empty and a load finds no files; a create reports why.
        return out;
    }
    out.folder = fs::path_to_utf8(fs::path_from_utf8(root) / fs::path_from_utf8(out.name));
    out.packKeyFile = fs::path_to_utf8(fs::path_from_utf8(out.folder) / kPackKeyFileName);
    out.signingSeedFile = fs::path_to_utf8(fs::path_from_utf8(out.folder) / kSigningSeedFileName);
    out.insideProject = path_is_inside(out.folder, abs_folder(projectDir));
    return out;
}
}  // namespace

Result<ProjectKeyPaths> project_key_paths(const std::string& projectDir, const ExportEnvLookup& env) {
    return key_paths_impl(projectDir, env, true);
}

// ---- Parsing ------------------------------------------------------------------------------------------------------------

Result<std::array<std::uint8_t, 32>> parse_key_hex(std::string_view text, const std::string& what) {
    std::string t = trimmed_copy(text);
    WipeGuard tGuard(t);
    if (t.size() != 64)
        return make_error("A key is 64 hex characters (32 bytes), and " + what + " has " + std::to_string(t.size()) +
                              ".",
                          "Use the 64 characters `factoria call project.keys '{\"action\":\"exportEnv\",\"file\":\"<a "
                          "file outside the project>\"}'` "
                          "writes (digits 0-9 and letters a-f, nothing else).");
    std::array<std::uint8_t, 32> out{};
    for (std::size_t i = 0; i < out.size(); ++i) {
        int v[2];
        for (int k = 0; k < 2; ++k) {
            const char c = t[i * 2 + std::size_t(k)];
            v[k] = c >= '0' && c <= '9'   ? c - '0'
                   : c >= 'a' && c <= 'f' ? c - 'a' + 10
                   : c >= 'A' && c <= 'F' ? c - 'A' + 10
                                          : -1;
            if (v[k] < 0) {
                crypto::secure_zero(out.data(), out.size());
                return make_error("A key is hex text (0-9, a-f), and the character at position " +
                                      std::to_string(i * 2 + std::size_t(k)) + " of " + what + " is not a hex digit.",
                                  "Copy the key again without quotes, spaces or line breaks inside it.");
            }
        }
        out[i] = static_cast<std::uint8_t>(v[0] * 16 + v[1]);
    }
    return out;
}

// ---- ProjectKeys --------------------------------------------------------------------------------------------------------

ProjectKeys::ProjectKeys(ProjectKeys&& other) noexcept
    : paths(std::move(other.paths)), packKey(other.packKey), hasPackKey(other.hasPackKey),
      packKeySource(other.packKeySource), signing(std::move(other.signing)), hasSigningKey(other.hasSigningKey),
      signingKeySource(other.signingKeySource), created(std::move(other.created)), warnings(std::move(other.warnings)) {
    crypto::secure_zero(other.packKey);
    other.hasPackKey = false;
    other.hasSigningKey = false;
}

ProjectKeys& ProjectKeys::operator=(ProjectKeys&& other) noexcept {
    if (this != &other) {
        crypto::secure_zero(packKey);
        paths = std::move(other.paths);
        packKey = other.packKey;
        hasPackKey = other.hasPackKey;
        packKeySource = other.packKeySource;
        signing = std::move(other.signing);
        hasSigningKey = other.hasSigningKey;
        signingKeySource = other.signingKeySource;
        created = std::move(other.created);
        warnings = std::move(other.warnings);
        crypto::secure_zero(other.packKey);
        other.hasPackKey = false;
        other.hasSigningKey = false;
    }
    return *this;
}

ProjectKeys::~ProjectKeys() { crypto::secure_zero(packKey); }

std::string ProjectKeys::public_key_hex() const {
    return hasSigningKey ? crypto::hex_encode(signing.publicKey) : std::string();
}

std::string ProjectKeys::key_id_hex() const {
    return hasSigningKey ? crypto::hex_encode(crypto::key_id_of(signing.publicKey)) : std::string();
}

// ---- Load and create ----------------------------------------------------------------------------------------------------

Result<ProjectKeys> load_project_keys(const std::string& projectDir, const ExportEnvLookup& env) {
    return load_impl(projectDir, env, false);
}

Result<ProjectKeys> ensure_project_keys(const std::string& projectDir, ProjectKeyNeeds needs,
                                        const ExportEnvLookup& env) {
    auto loaded = load_impl(projectDir, env, false, needs);
    if (!loaded) return loaded.error();
    ProjectKeys keys = std::move(*loaded);
    const bool makePack = needs.packKey && !keys.hasPackKey;
    const bool makeSeed = needs.signingKey && !keys.hasSigningKey;
    if (!makePack && !makeSeed) return keys;

    if (keys.paths.folder.empty()) {
        std::string why;
        key_store_root(env, &why);
        return no_home_error(why);
    }
    // (load_impl refused a folder inside the project when files were needed, and they are, since a key is missing.)
    std::error_code ec;
    const stdfs::path folder = fs::path_from_utf8(keys.paths.folder);
#if !defined(_WIN32)
    const bool parentExisted = stdfs::exists(folder.parent_path(), ec);
#endif
    stdfs::create_directories(folder, ec);
    if (ec)
        return make_error("Cannot create the release key folder '" + keys.paths.folder + "': " + ec.message(),
                          "Check that the folder's parent is writable, or set FACTORIA_HOME to another place.");
#if !defined(_WIN32)
    // 0700 on the key folder and on its parent (`projects`) when this call made it (the files are 0600 as well).
    stdfs::permissions(folder, stdfs::perms::owner_all, stdfs::perm_options::replace, ec);
    if (!parentExisted)
        stdfs::permissions(folder.parent_path(), stdfs::perms::owner_all, stdfs::perm_options::replace, ec);
#endif

    // Two exports at once must make one key: take the lock, look again, then write.
    ShareLock lock(share_env(), folder, -1, kKeysLockFileName);
    if (!lock.held())
        return make_error(
            "Cannot create the release keys in '" + keys.paths.folder +
                "': " + (lock.error().empty() ? std::string("the lock file could not be taken") : lock.error()),
            "Try again in a few seconds. A lock left by a program that crashed expires after about 10 s.");
    auto again = load_impl(projectDir, env, false, needs);
    if (!again) return again.error();
    keys = std::move(*again);

    if (needs.packKey && !keys.hasPackKey) {
        std::array<std::uint8_t, 32> k{};
        WipeGuard kGuard(k);
        if (auto r = crypto::random_bytes(k); !r)
            return make_error("The operating system gave no random bytes for a key: " + r.error().message,
                              r.error().hint);
        auto wrote = write_key_file(keys.paths.packKeyFile, k);
        if (!wrote) {
            return make_error("Cannot write the pack key to '" + keys.paths.packKeyFile + "': " + wrote.error().message,
                              wrote.error().hint);
        }
        keys.packKey = k;
        keys.hasPackKey = true;
        keys.packKeySource = KeySource::File;
        keys.created.push_back("Created the pack key " + keys.paths.packKeyFile + ".");
    }
    if (needs.signingKey && !keys.hasSigningKey) {
        auto pair = ed25519_generate();
        if (!pair) return pair.error();
        // (Ed25519KeyPair wipes its seed when it dies, on every path, and `keys.signing` takes it by move.)
        auto wrote = write_key_file(keys.paths.signingSeedFile, pair->seed);
        if (!wrote)
            return make_error("Cannot write the signing key to '" + keys.paths.signingSeedFile +
                                  "': " + wrote.error().message,
                              wrote.error().hint);
        keys.signing = std::move(*pair);
        keys.hasSigningKey = true;
        keys.signingKeySource = KeySource::File;
        keys.created.push_back("Created the pack-signing key " + keys.paths.signingSeedFile + " (key id " +
                               keys.key_id_hex() + ").");
    }
    return keys;
}

// ---- The command --------------------------------------------------------------------------------------------------------

namespace {

Json key_state(const char* envName, bool exists, KeySource source, const std::string& file) {
    return Json::object(
        {{"exists", exists}, {"source", key_source_name(source)}, {"file", file}, {"environmentVariable", envName}});
}

Json status_json(const ProjectKeys& k) {
    Json pack = key_state(kPackKeyEnv, k.hasPackKey, k.packKeySource, k.paths.packKeyFile);
    Json sign = key_state(kPackSigningSeedEnv, k.hasSigningKey, k.signingKeySource, k.paths.signingSeedFile);
    sign["publicKey"] = k.public_key_hex();
    sign["keyId"] = k.key_id_hex();
    Json r = Json::object({{"projectId", k.paths.projectId},
                           {"keyFolder", k.paths.folder},
                           {"folderInsideProject", k.paths.insideProject},
                           {"packKey", pack},
                           {"signingKey", sign}});
    Json warnings = Json::array();
    for (const auto& w : k.warnings) warnings.push_back(w);
    if (k.paths.insideProject)
        warnings.push_back("The key folder is inside the project folder: its files are neither read nor written. Set "
                           "FACTORIA_HOME to a folder outside the project.");
    if (!warnings.empty()) r["warnings"] = warnings;
    return r;
}

}  // namespace

void register_project_keys_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.keys";
    info.category = "project";
    info.readOnly = false;  // `create` and `exportEnv` write key files; listings and MCP must not call it read-only
    // The capabilities of `status`, the default action; the handler asks for writeProject before it writes. Set here (not with
    // declare_command_capabilities, which would also set readOnly) so readOnly stays false.
    info.capabilities = capability_sets::reads();
    info.summary = "The release keys of this project (pack key and pack-signing key): where they are, make the missing "
                   "ones, write them as CI variables.";
    info.description =
        "A release export (`project.export` with `release`) of a desktop, web or Android game signs game.pak with the "
        "PACK-SIGNING key and, with export.protect.encrypt true, encrypts it with the PACK KEY. "
        "Both are per project and live OUTSIDE the project, in `~/.factoria/keys/projects/<name>/` "
        "(`%USERPROFILE%\\.factoria\\...` on "
        "Windows; `FACTORIA_HOME` moves it), where <name> is the `id` of factoria.json made safe for a folder name "
        "(a hash of the exact id is added when it has upper-case letters). `status` only "
        "reads; "
        "`create` and `exportEnv` need the right to write the project. On Windows the user profile's ACL protects the "
        "folder, "
        "elsewhere it is 0700 and the files 0600. A key is made the first time a release needs it and "
        "never replaced. The environment wins over the files: FACTORIA_PACK_KEY and FACTORIA_PACK_SIGNING_SEED (64 hex "
        "characters each) "
        "serve a CI that has no key store. `status` says where each key is and where it comes from, and the signing "
        "key's PUBLIC key and key "
        "id; `create` makes the missing keys; `exportEnv` writes both variables to a file you name (CLI only) "
        "for a CI's secret store. A key is never returned, logged or put in an error. "
        "Example: {\"action\":\"status\"}.";
    info.details = "exportEnv writes outside the project, owner-only, and never overwrites a file. The export puts the "
                   "pack key and the public key into the player it ships, which then refuses a pack "
                   "that was changed or signed by another key (export.protect.sign is on by default, "
                   "export.protect.encrypt off); a development export never signs or encrypts. An Android "
                   "export writes them into the player with project.protect_player, an iOS one with a build phase of "
                   "the app. A project "
                   "without an `id` works in a CI that gives every key the "
                   "export needs in the environment. Back up the key folder: a lost signing key means a new key, "
                   "which the games already shipped do not trust, and a lost pack key means the packs you shipped "
                   "cannot be rebuilt with the same key. The protection stops files being read or changed at a "
                   "glance, not a determined player (the key is in the player). A key "
                   "folder inside the project is refused (it would be committed). Reflected: "
                   "docs/exporting/EXPORTING_SETUP.md, \"Release keys\".";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"properties",
          Json::object(
              {{"action", Json::object({{"type", "string"},
                                        {"enum", Json::array({"status", "create", "exportEnv"})},
                                        {"description", "status: report the keys without a secret (default). create: "
                                                        "make the keys that are missing. exportEnv: "
                                                        "make the missing keys and write FACTORIA_PACK_KEY and "
                                                        "FACTORIA_PACK_SIGNING_SEED to `file` (command line only)."}})},
               {"file", Json::object({{"type", "string"},
                                      {"description", "exportEnv only: the file to write, an absolute path (or "
                                                      "relative to the current folder) OUTSIDE the project. "
                                                      "It must not exist; it is made readable by its owner only. Put "
                                                      "it in your CI's secret store, then delete it."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        std::string action = tooling_detail::arg_string(args, "action", false, "status");
        if (action != "status" && action != "create" && action != "exportEnv")
            fail("invalid_argument", "/action: '" + action + "' is not an action of project.keys.",
                 "Use status, create or exportEnv.");
        const std::string file = tooling_detail::arg_string(args, "file", false);
        if (action != "exportEnv" && !file.empty())
            fail("invalid_argument", "/file: only the action exportEnv takes a file.",
                 "Remove 'file', or use {\"action\":\"exportEnv\",\"file\":...}.");

        if (action == "status") {
            auto keys = load_impl(projectDir, system_export_env(), true);
            if (!keys) fail("failed", keys.error().message, keys.error().hint);
            return status_json(*keys);
        }

        // The command is declared with the capabilities of `status`; the actions that write need the right to write.
        require_capability(Capability::WriteProject, "project.keys", "create and exportEnv write key files");
        std::string target;
        if (action == "exportEnv") {
            require_capability(Capability::WriteAnywhere, "project.keys",
                               "exportEnv writes the secret keys to a file outside the project");
            if (file.empty())
                fail("invalid_argument", "/file: exportEnv needs the file to write.",
                     "Example: {\"action\":\"exportEnv\",\"file\":\"/home/me/ci-keys.env\"}.");
            target = abs_folder(file);
            if (path_is_inside(target, abs_folder(projectDir)))
                fail("invalid_argument",
                     "/file: '" + file + "' is inside the project folder, and secret keys must never be put there.",
                     "Choose a file outside the project, such as one in your home folder.");
            std::error_code ec;
            if (stdfs::exists(stdfs::symlink_status(fs::path_from_utf8(target), ec)))
                fail("already_exists",
                     "The file '" + file +
                         "' already exists, and project.keys never overwrites a file that may hold keys.",
                     "Choose another name, or delete the old file yourself.");
        }

        auto keys = ensure_project_keys(projectDir, ProjectKeyNeeds{true, true}, system_export_env());
        if (!keys) fail("failed", keys.error().message, keys.error().hint);
        Json r = status_json(*keys);
        if (!keys->created.empty()) {
            Json c = Json::array();
            for (const auto& s : keys->created) c.push_back(s);
            r["created"] = c;
            r["note"] = kProjectKeysBackupNote;
        }
        if (action == "exportEnv") {
            std::string text;
            text.reserve(256);  // no reallocation: a freed buffer would keep the keys unwiped
            for (int i = 0; i < 2; ++i) {
                std::string hex =
                    crypto::hex_encode(i == 0 ? crypto::ByteView(keys->packKey) : crypto::ByteView(keys->signing.seed));
                text += i == 0 ? kPackKeyEnv : kPackSigningSeedEnv;
                text += '=';
                text += hex;
                text += '\n';
                wipe(hex);
            }
            auto wrote = fs::write_private_new(target, text);
            wipe(text);
            if (!wrote)
                fail("failed", "The file '" + file + "' could not be written: " + wrote.error().message,
                     wrote.error().hint);
            r["file"] = target;
            r["variables"] = Json::array({kPackKeyEnv, kPackSigningSeedEnv});
        }
        return r;
    });

    CommandInfo patch;
    patch.name = "project.protect_player";
    patch.category = "project";
    patch.readOnly = false;  // writes the player library it is given
    // It rewrites a file that is outside the project (a library of the Gradle build): MCP lists it as not read-only.
    patch.capabilities = CapabilitySet{Capability::Read, Capability::WriteAnywhere};
    patch.summary = "Put this project's release keys into the player slot of an Android libfactoria_player*.so.";
    patch.description =
        "Used by the Gradle project of a protected Android export built from the engine source: the native build "
        "makes libfactoria_player.so (and the Vulkan variant) AFTER the export, so the keys cannot be put in at "
        "export time. A task of app/build.gradle runs `factoria call --project <game> project.protect_player "
        "@args.json` on each "
        "player library after Gradle merged the native libraries and before it signs the APK. The pack key and the "
        "signing key's public key come from the project's key store or the environment "
        "(FACTORIA_PACK_KEY, FACTORIA_PACK_SIGNING_SEED); they are never written into the Gradle project. `file` is "
        "rewritten in place (written whole, then swapped). `storageSecret` true also puts storage.encryptionSecret of "
        "factoria.json into the slot (the exported pack's factoria.json no longer has it). The command fails, and "
        "changes nothing, when the file has "
        "no "
        "player slot, when a key it was asked to put in does not exist, or when `keyId` / `packKeySha256` (what the "
        "export recorded) no longer match the keys of this machine. A key is never returned. "
        "Example: {\"file\":\"/path/libfactoria_player.so\",\"encrypt\":true,\"sign\":true}.";
    patch.details =
        "Patch BEFORE any signature: patching breaks the signature of the file, and Gradle signs the APK after the "
        "native libraries are final. The same slot is what `factoria export` patches for the prebuilt players of "
        "an Android export. Reflected: docs/exporting/EXPORTING_MOBILE.md, \"Protection on Android\".";
    patch.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"file"})},
         {"properties",
          Json::object(
              {{"file", Json::object({{"type", "string"},
                                      {"description", "The player library to patch, a path (absolute, or relative "
                                                      "to the current folder)."}})},
               {"encrypt", Json::object({{"type", "boolean"},
                                         {"description", "Put the project's pack key into the slot (the pack is "
                                                         "encrypted). Default false."}})},
               {"sign", Json::object({{"type", "boolean"},
                                      {"description", "Put the public key of the project's pack-signing key into the "
                                                      "slot (the pack is signed). Default false."}})},
               {"keyId",
                Json::object({{"type", "string"},
                              {"description", "Optional: the key id (16 hex characters) the export signed with; "
                                              "the command fails when this machine's signing key has another."}})},
               {"storageSecret",
                Json::object({{"type", "boolean"},
                              {"description", "Put the project's storage.encryptionSecret (factoria.json) into the "
                                              "slot, so the exported game need not carry it in its factoria.json. "
                                              "Default false."}})},
               {"storageSecretSha256",
                Json::object({{"type", "string"},
                              {"description", "Optional: the SHA-256 (64 hex characters) of the storage secret the "
                                              "export left out of the pack; the command fails when this project's "
                                              "secret is another."}})},
               {"packKeySha256",
                Json::object({{"type", "string"},
                              {"description", "Optional: the SHA-256 (64 hex characters) of the pack key the "
                                              "export encrypted with; the command fails when this "
                                              "machine's pack key has another."}})}})}});
    registry.add(patch, [projectDir](const Json& args) {
        require_capability(Capability::WriteAnywhere, "project.protect_player",
                           "it rewrites the player library it is given, which lives outside the project");
        const std::string file = tooling_detail::arg_string(args, "file", true);
        const bool encrypt = tooling_detail::arg_bool(args, "encrypt", false);
        const bool sign = tooling_detail::arg_bool(args, "sign", false);
        const std::string wantKeyId = tooling_detail::arg_string(args, "keyId", false);
        const std::string wantPackSha = tooling_detail::arg_string(args, "packKeySha256", false);
        const bool storageSecret = tooling_detail::arg_bool(args, "storageSecret", false);
        const std::string wantSecretSha = tooling_detail::arg_string(args, "storageSecretSha256", false);
        if (!encrypt && !sign)
            fail("invalid_argument", "/encrypt and /sign: both are false, so there is nothing to put into the player.",
                 "Set encrypt, sign or both to true (what export.protect of factoria.json asks for).");
        std::error_code ec;
        const stdfs::path target = stdfs::absolute(fs::path_from_utf8(file), ec);
        if (ec || !stdfs::is_regular_file(target, ec))
            fail("not_found", "/file: '" + file + "' is not a file.",
                 "Pass the libfactoria_player.so that Gradle merged (the task of app/build.gradle does).");
        auto keys = load_project_keys(projectDir, system_export_env());
        if (!keys) fail("failed", keys.error().message, keys.error().hint);
        if ((encrypt && !keys->hasPackKey) || (sign && !keys->hasSigningKey))
            fail("missing_key",
                 std::string("This project has no ") +
                     (encrypt && !keys->hasPackKey ? "pack key" : "pack-signing key") +
                     " on this machine, so the player cannot be protected.",
                 "Build where the export was made, or give the keys in the environment (FACTORIA_PACK_KEY, "
                 "FACTORIA_PACK_SIGNING_SEED; `factoria call project.keys '{\"action\":\"exportEnv\",\"file\":...}'` "
                 "writes them), or export again.");
        if (sign && !wantKeyId.empty() && wantKeyId != keys->key_id_hex())
            fail("key_changed",
                 "/keyId: the export signed the game with key id " + wantKeyId + ", but this machine's key is " +
                     keys->key_id_hex() + ".",
                 "Use the key store of the machine that exported, or export again so that the pack and the player "
                 "agree.");
        if (encrypt && !wantPackSha.empty() && wantPackSha != crypto::hex_encode(crypto::sha256(keys->packKey)))
            fail("key_changed",
                 "/packKeySha256: this machine's pack key is not the one the export encrypted the game with.",
                 "Use the key store of the machine that exported, or export again so that the pack and the player "
                 "agree.");
        PlayerSlotValues values;
        if (encrypt) values.packKey = keys->packKey;
        if (sign) values.publicKey = keys->signing.publicKey;
        if (storageSecret) {
            auto secret = project_storage_secret(projectDir);
            if (!secret) fail("failed", secret.error().message, secret.error().hint);
            if (!*secret)
                fail("missing_key",
                     "/storageSecret: factoria.json has no storage.encryptionSecret to put into the player.",
                     "Run `factoria call project.create_storage_secret`, or leave storageSecret out.");
            if (!wantSecretSha.empty() &&
                wantSecretSha != crypto::hex_encode(crypto::sha256(crypto::as_bytes(**secret))))
                fail(
                    "key_changed",
                    "/storageSecretSha256: this project's storage secret is not the one the export left out of the "
                    "pack.",
                    "Use the project the export was made from, or export again so that the pack and the player agree.");
            values.storageSecret = std::move(*secret);
        }
        if (auto r = patch_player_slot(fs::path_to_utf8(target), values); !r.ok())
            fail("failed", "Cannot put the game's keys into " + fs::path_to_utf8(target) + ": " + r.error().message,
                 r.error().hint);
        Json r = Json::object({{"file", fs::path_to_utf8(target)}, {"encrypted", encrypt}, {"signed", sign}});
        if (sign) r["keyId"] = keys->key_id_hex();
        r["storageSecret"] = storageSecret;
        return r;
    });
}

void apply_project_validator_key(EngineConfig& cfg, const std::string& projectDir, const ExportEnvLookup& env) {
    if (cfg.validatorPublicKey) return;  // a host that chose the key (tests) keeps it
    auto manifest = load_json_file(fs::path_to_utf8(fs::path_from_utf8(projectDir) / "factoria.json"));
    if (!manifest || !manifest->is_object()) return;
    const auto platform = manifest->find("platform");
    if (platform == manifest->end() || !platform->is_object()) return;
    const auto purchases = platform->find("purchases");
    if (purchases == platform->end() || !purchases->is_object() || !purchases->value("validate", false)) return;
    auto keys = load_project_keys(projectDir, env);
    if (!keys.ok()) {
        FA_WARN("platform",
                "purchases.validate is on but the project's keys cannot be read, so purchases stay pending: {}",
                keys.error().message);
        return;
    }
    if (!keys->hasSigningKey) {
        FA_WARN(
            "platform",
            "purchases.validate is on but this machine has no signing key for the project, so the validator's answers "
            "cannot be checked and purchases stay pending. Make the keys with `factoria call project.keys "
            "'{{\"action\":\"create\"}}'` or set {} (docs/platform/PLATFORM_VALIDATOR.md).",
            kPackSigningSeedEnv);
        return;
    }
    cfg.validatorPublicKey = keys->signing.publicKey;
}

}  // namespace fa
