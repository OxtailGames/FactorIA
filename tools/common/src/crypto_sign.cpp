#include "fa/tooling/crypto_sign.h"

#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <utility>
#include <vector>

#include "fa/core/capability.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/core/fs.h"
#include "fa/core/private_file.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa {
namespace stdfs = std::filesystem;
using crypto::Bytes;

// ---- The key pair and the signature -----------------------------------------------------------------------------------

Ed25519KeyPair::Ed25519KeyPair(Ed25519KeyPair&& other) noexcept : seed(other.seed), publicKey(other.publicKey) {
    crypto::secure_zero(other.seed);
}

Ed25519KeyPair& Ed25519KeyPair::operator=(Ed25519KeyPair&& other) noexcept {
    if (this != &other) {
        seed = other.seed;
        publicKey = other.publicKey;
        crypto::secure_zero(other.seed);
    }
    return *this;
}

Ed25519KeyPair::~Ed25519KeyPair() { crypto::secure_zero(seed); }

Ed25519KeyPair ed25519_keypair_from_seed(const crypto::Ed25519Seed& seed) {
    Ed25519KeyPair pair;
    pair.seed = seed;
    pair.publicKey = crypto::detail::ed25519_public_from_seed(seed);
    return pair;
}

Result<Ed25519KeyPair> ed25519_generate() {
    crypto::Ed25519Seed seed{};
    if (auto r = crypto::random_bytes(seed); !r) {
        crypto::secure_zero(seed);
        return Error{"The operating system gave no random bytes for a key: " + r.error().message, r.error().hint};
    }
    Ed25519KeyPair pair = ed25519_keypair_from_seed(seed);
    crypto::secure_zero(seed);
    return pair;
}

crypto::Ed25519Signature ed25519_sign(const Ed25519KeyPair& key, crypto::ByteView message) {
    return crypto::detail::ed25519_sign_with_seed(key.seed, message);
}

Result<crypto::Ed25519Seed> seed_from_hex(std::string_view text) {
    std::size_t b = 0, e = text.size();
    while (b < e && std::isspace(static_cast<unsigned char>(text[b]))) ++b;
    while (e > b && std::isspace(static_cast<unsigned char>(text[e - 1]))) --e;
    text = text.substr(b, e - b);
    if (text.size() != crypto::kEd25519SeedSize * 2)
        return Error{"A private key is " + std::to_string(crypto::kEd25519SeedSize * 2) +
                         " hex characters, and this text has " + std::to_string(text.size()) + ".",
                     "Use the file `crypto.keygen` wrote: one line of 64 hex characters (0-9, a-f)."};
    crypto::Ed25519Seed seed{};
    for (std::size_t i = 0; i < seed.size(); ++i) {
        int v[2];
        for (int k = 0; k < 2; ++k) {
            const char c = text[i * 2 + std::size_t(k)];
            v[k] = c >= '0' && c <= '9'   ? c - '0'
                   : c >= 'a' && c <= 'f' ? c - 'a' + 10
                   : c >= 'A' && c <= 'F' ? c - 'A' + 10
                                          : -1;
            if (v[k] < 0) {
                crypto::secure_zero(seed);
                return Error{"A private key is hex text (0-9, a-f) and the character at position " +
                                 std::to_string(i * 2 + std::size_t(k)) + " is not a hex digit.",
                             "Use the file `crypto.keygen` wrote: one line of 64 hex characters."};
            }
        }
        seed[i] = std::uint8_t(v[0] * 16 + v[1]);
    }
    return seed;
}

namespace {

// A file bigger than this is not signed: the whole file is read into memory (sign a checksum list, not a disk image).
constexpr std::uintmax_t kMaxSignedFileSize = std::uintmax_t(1) << 30;
// A key file is one line of 64 characters; a file this large is not one.
constexpr std::uintmax_t kMaxKeyFileSize = 4096;

[[noreturn]] void fail(std::string_view code, const std::string& message, const std::string& hint = {},
                       Json data = nullptr) {
    throw CommandError(std::string(code), message, hint, std::move(data));
}

bool may_use_machine() { return caller_capabilities().has(Capability::WriteAnywhere); }

// The folder relative paths are inside.
std::string root_of(const std::string& projectDir) {
    if (!projectDir.empty()) return projectDir;
    std::error_code ec;
    return fs::path_to_utf8(stdfs::current_path(ec));
}

// A file the caller names for reading: inside the project, or any absolute path for the command-line user.
stdfs::path read_path(const std::string& root, const std::string& text, const char* argument) {
    if (text.empty())
        fail("invalid_argument", std::string("The argument '") + argument + "' is empty.", "Give a path.");
    const stdfs::path p = fs::path_from_utf8(text);
    if (p.is_absolute()) {
        if (!may_use_machine())
            fail("capability_denied",
                 "'" + text +
                     "' is an absolute path, and only the command-line user may name files outside the project.",
                 "Give a path inside the project (relative to its folder).");
        return p;
    }
    auto r = resolve_project_path(root, text);
    if (!r) fail("invalid_argument", r.error().message, r.error().hint);
    return *r;
}

// A file the command writes: the same rule through resolve_write_path (the tools' folders refused).
stdfs::path write_path(const std::string& root, const std::string& text, const char* argument) {
    if (text.empty())
        fail("invalid_argument", std::string("The argument '") + argument + "' is empty.", "Give a path.");
    auto r = resolve_write_path(root, text);
    if (!r) fail(fs::path_error_code(r.error()), r.error().message, r.error().hint);
    return *r;
}

Bytes read_whole(const stdfs::path& p, const std::string& shown, std::uintmax_t cap, const char* what) {
    std::error_code ec;
    if (!stdfs::is_regular_file(p, ec))
        fail("not_found", std::string("The ") + what + " '" + shown + "' does not exist or is not a file.",
             "Check the path.");
    const std::uintmax_t size = stdfs::file_size(p, ec);
    if (!ec && size > cap)
        fail("too_large",
             std::string("The ") + what + " '" + shown + "' is " + std::to_string(size) + " bytes, more than the " +
                 std::to_string(cap) + " this command reads.",
             std::string("Sign a smaller file; for many files, sign a list of their checksums (SHA256SUMS) and verify "
                         "that list."));
    auto bytes = fs::read_bytes(fs::path_to_utf8(p));
    if (!bytes) fail("failed", bytes.error().message, bytes.error().hint);
    return std::move(*bytes);
}

// The private seed from a file (one line of hex) or from an environment variable, into `out` (the caller wipes it). Every
// temporary copy made here is wiped.
void load_seed(const std::string& root, const Json& args, std::vector<std::string>& warnings,
               crypto::Ed25519Seed& out) {
    const std::string keyArg = tooling_detail::arg_string(args, "key", false);
    const std::string envArg = tooling_detail::arg_string(args, "keyEnv", false);
    if (keyArg.empty() == envArg.empty())
        fail(
            "invalid_argument",
            keyArg.empty()
                ? "No private key was given: pass 'key' (a key file) or 'keyEnv' (the name of an environment variable)."
                : "Both 'key' and 'keyEnv' were given: they are two ways to name the same key.",
            "Pass exactly one of them.");
    std::string text;
    if (!envArg.empty()) {
        if (!may_use_machine())
            fail("capability_denied", "Only the command-line user may read the key from an environment variable.",
                 "Use 'key' with a key file inside the project, or run the command from the command line.");
        bool nameOk = !std::isdigit(static_cast<unsigned char>(envArg[0]));
        for (char c : envArg) nameOk = nameOk && (std::isalnum(static_cast<unsigned char>(c)) || c == '_');
        if (!nameOk)
            fail("invalid_argument",
                 "'" + envArg + "' is not the name of an environment variable (letters, digits and _).",
                 "Example: {\"keyEnv\":\"FACTORIA_SIGNING_KEY\"}.");
        const char* v = std::getenv(envArg.c_str());
        if (!v || !*v)
            fail("not_found", "The environment variable " + envArg + " is not set or is empty.",
                 "Set it to the 64 hex characters of the private key, or use 'key' with the key file.");
        text = v;
    } else {
        const stdfs::path p = read_path(root, keyArg, "key");
        Bytes bytes = read_whole(p, keyArg, kMaxKeyFileSize, "key file");
        text.assign(reinterpret_cast<const char*>(bytes.data()), bytes.size());
        crypto::secure_zero(bytes.data(), bytes.size());
#if !defined(_WIN32)
        std::error_code ec;
        const auto perms = stdfs::status(p, ec).permissions();
        if (!ec && (perms & (stdfs::perms::group_all | stdfs::perms::others_all)) != stdfs::perms::none)
            warnings.push_back(
                "The key file '" + keyArg +
                "' can be read by other users of this computer; `chmod 600` it (crypto.keygen writes it that way).");
#endif
    }
    auto seed = seed_from_hex(text);
    if (!text.empty()) crypto::secure_zero(text.data(), text.size());
    if (!seed) fail("invalid_argument", "The private key is not valid: " + seed.error().message, seed.error().hint);
    out = *seed;
    crypto::secure_zero(seed->data(), seed->size());
}

Json warnings_json(const std::vector<std::string>& w) {
    Json a = Json::array();
    for (const auto& s : w) a.push_back(s);
    return a;
}

Json key_schema(const char* description) { return Json::object({{"type", "string"}, {"description", description}}); }

}  // namespace

void register_crypto_commands(CommandRegistry& registry, const std::string& projectDir) {
    // No `root` here: with no project folder the current folder is read when a command RUNS, not when it is registered (an
    // editor or MCP server may have changed folder since).

    {
        CommandInfo info;
        info.name = "crypto.keygen";
        info.category = "crypto";
        info.readOnly = false;
        info.summary =
            "Make an Ed25519 signing key pair: the private key goes to an owner-only file, the public key is returned.";
        info.description =
            "Writes the private key (64 hex characters, one line) to `out` with the permissions of the AI keys file "
            "(mode 0600 "
            "on macOS and Linux, an owner-only ACL on Windows) and REFUSES to overwrite a file that exists. Returns "
            "{out, publicKey, keyId, algorithm}: the public key as 64 hex characters, to compile into a game or "
            "publish, and "
            "its key id (16 hex characters) that a signature file carries. The private key is never returned or "
            "logged. "
            "Keep it outside the project and out of version control. Example: {\"out\":\"/home/me/keys/release.key\"}.";
        info.details =
            "Relative paths are inside the project folder (the current folder at the time of the call when there is no "
            "project); an absolute "
            "path is "
            "for the command-line user. The key file is a text file with the seed of RFC 8032, so any Ed25519 tool "
            "that "
            "takes a 32-byte seed in hex reads the same. Sign with `crypto.sign_file`, check with "
            "`crypto.verify_file`; "
            "a program verifies with fa::crypto::verify_detached (docs/design/ARCHITECTURE_FILES.md, \"Signatures\").";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties",
              Json::object(
                  {{"out",
                    Json::object(
                        {{"type", "string"},
                         {"x-fa-path", "write"},
                         {"description",
                          "Where to write the private key file. A relative path stays inside the project; an absolute "
                          "one, only from the command line, may name any folder. Under the project, .git and "
                          ".factoria (except .factoria/tmp) are refused. Must not exist; missing folders are "
                          "created."}})}})},
             {"required", Json::array({"out"})}});
        registry.add(info, [projectDir](const Json& args) {
            const std::string root = root_of(projectDir);
            const std::string out = tooling_detail::arg_string(args, "out", true);
            const stdfs::path target = write_path(root, out, "out");
            std::error_code ec;
            if (stdfs::exists(stdfs::symlink_status(target, ec)))
                fail("already_exists",
                     "The key file '" + out + "' already exists, and a signing key is never overwritten.",
                     "Choose another name, or delete the old file yourself if you are sure it is not in use "
                     "(signatures made with it can no longer be made again).");
            if (target.has_parent_path()) stdfs::create_directories(target.parent_path(), ec);
            auto pair = ed25519_generate();
            if (!pair) fail("failed", pair.error().message, pair.error().hint);
            std::string text;
            text.reserve(65);  // no reallocation: a freed buffer would keep the key unwiped
            std::string hex = crypto::hex_encode(pair->seed);
            text += hex;
            crypto::secure_zero(hex.data(), hex.size());
            text += '\n';
            auto wrote = fs::write_private_new(fs::path_to_utf8(target), text);
            crypto::secure_zero(text.data(), text.size());
            if (!wrote)
                fail("failed", "The key file '" + out + "' could not be written: " + wrote.error().message,
                     wrote.error().hint);
            std::vector<std::string> warnings;
            if (!stdfs::path(fs::path_from_utf8(out)).is_absolute())
                warnings.push_back("The private key is inside the folder '" + root +
                                   "': keep it out of version control and out of what you ship (a key file in a "
                                   "project is read by anyone who has the project).");
            Json r = Json::object({{"out", out},
                                   {"publicKey", crypto::hex_encode(pair->publicKey)},
                                   {"keyId", crypto::hex_encode(crypto::key_id_of(pair->publicKey))},
                                   {"algorithm", "ed25519"}});
            if (!warnings.empty()) r["warnings"] = warnings_json(warnings);
            return r;
        });
    }

    {
        CommandInfo info;
        info.name = "crypto.sign_file";
        info.category = "crypto";
        info.readOnly = false;
        info.summary = "Sign a file with an Ed25519 private key; writes the detached signature file <file>.sig.";
        info.description =
            "Reads `file` (up to 1 GiB) and writes the 78-byte signature file (\"FASG\": version, algorithm, the "
            "8-byte key id and "
            "the signature) to `out`, default `<file>.sig`; an existing signature file is replaced. The private key "
            "comes "
            "from `key` (a key file `crypto.keygen` wrote) or from `keyEnv` (the NAME of an environment variable that "
            "holds "
            "its 64 hex characters; command line only), exactly one of them. Returns {file, out, keyId, publicKey, "
            "size}; the "
            "key itself is never returned. Example: {\"file\":\"SHA256SUMS\",\"key\":\"/home/me/keys/release.key\"}.";
        info.details =
            "The signature covers the bytes of the file and nothing else. Signing is deterministic (RFC "
            "8032): the same file "
            "and key give the same 78 bytes. `out` may not be the file that is signed or the key file (an existing "
            "file with either identity is refused before the key is read), and an existing signature file at `out` "
            "is replaced. Relative paths are inside the project folder (the current "
            "folder at the time of the call when there is "
            "no project); an absolute path, and `keyEnv`, are for the command-line user.";
        Json props = Json::object(
            {{"file", Json::object({{"type", "string"}, {"x-fa-path", "read"}, {"description", "The file to sign."}})},
             {"key", Json::object({{"type", "string"},
                                   {"x-fa-path", "read"},
                                   {"description", "Private key file (from crypto.keygen). Give this or keyEnv."}})},
             {"keyEnv", key_schema("Name of an environment variable holding the private key as 64 hex characters "
                                   "(command line only). Give this or key.")},
             {"out",
              Json::object({{"type", "string"},
                            {"x-fa-path", "write"},
                            {"description",
                             "Where to write the signature file (default <file>.sig). A relative path stays inside the "
                             "project; an absolute one, only from the command line, may name any folder. Under the "
                             "project, .git and .factoria (except .factoria/tmp) are refused. An existing file is "
                             "replaced, except `file` itself and the `key` file, which are refused; missing folders "
                             "are created."}})}});
        info.inputSchema =
            Json::object({{"type", "object"}, {"properties", props}, {"required", Json::array({"file"})}});
        registry.add(info, [projectDir](const Json& args) {
            const std::string root = root_of(projectDir);
            const std::string file = tooling_detail::arg_string(args, "file", true);
            std::string outArg = tooling_detail::arg_string(args, "out", false);
            if (outArg.empty()) outArg = file + ".sig";
            // Everything that can be refused is refused before the key is read.
            const stdfs::path in = read_path(root, file, "file");
            const stdfs::path out = write_path(root, outArg, "out");
            // The signature must not overwrite what it signs or the key that signed it.
            {
                std::error_code same;
                const std::string keyArg = tooling_detail::arg_string(args, "key", false);
                if (stdfs::exists(out, same) && stdfs::equivalent(out, in, same))
                    fail("invalid_argument",
                         "'out' ('" + outArg + "') is the file to sign ('" + file +
                             "'): the signature would replace the file.",
                         "Leave 'out' out (the default is <file>.sig) or name another file.");
                if (!keyArg.empty() && stdfs::exists(out, same) &&
                    stdfs::equivalent(out, read_path(root, keyArg, "key"), same))
                    fail("invalid_argument",
                         "'out' ('" + outArg + "') is the private key file ('" + keyArg +
                             "'): the signature would destroy the key.",
                         "Name another file for the signature.");
            }
            std::vector<std::string> warnings;
            Bytes message = read_whole(in, file, kMaxSignedFileSize, "file");
            crypto::Ed25519Seed seed{};
            try {
                load_seed(root, args, warnings, seed);
            } catch (...) {
                crypto::secure_zero(seed.data(), seed.size());
                throw;
            }
            Ed25519KeyPair key = ed25519_keypair_from_seed(seed);
            crypto::secure_zero(seed.data(), seed.size());
            const crypto::KeyId id = crypto::key_id_of(key.publicKey);
            const Bytes sig = crypto::encode_signature_file(id, ed25519_sign(key, message));
            std::error_code ec;
            if (out.has_parent_path()) stdfs::create_directories(out.parent_path(), ec);
            auto wrote = fs::write_bytes(fs::path_to_utf8(out), sig.data(), sig.size());
            if (!wrote)
                fail("failed", "The signature file '" + outArg + "' could not be written: " + wrote.error().message,
                     wrote.error().hint);
            Json r = Json::object({{"file", file},
                                   {"out", outArg},
                                   {"keyId", crypto::hex_encode(id)},
                                   {"publicKey", crypto::hex_encode(key.publicKey)},
                                   {"size", Json(double(message.size()))}});
            if (!warnings.empty()) r["warnings"] = warnings_json(warnings);
            return r;
        });
    }

    {
        CommandInfo info;
        info.name = "crypto.verify_file";
        info.category = "crypto";
        info.readOnly = true;
        info.summary = "Check a file against its detached signature file and a public key.";
        info.description =
            "Reads `file`, its signature file (`sig`, default `<file>.sig`) and checks them against `publicKey` (64 "
            "hex "
            "characters). Returns {ok:true, file, sig, keyId, publicKey}. When it fails the error says why and carries "
            "{keyId (the one the signature file names), expectedKeyId (the one of publicKey)}: the file is not a "
            "signature "
            "file, it names another key, the signature does not match (the file was changed or signed with another "
            "key), or "
            "the key or the signature is not a valid Ed25519 encoding. Example: "
            "{\"file\":\"SHA256SUMS\",\"publicKey\":\"d75a98...511a\"}.";
        info.details =
            "The rules are fa::crypto::ed25519_check's: S must be below the group order, R and the key must be "
            "canonical "
            "points of the curve and not of small order (docs/design/ARCHITECTURE_FILES.md, \"Signatures\"). Relative "
            "paths "
            "are inside the project folder (the current folder at the time of the call when there is no project); an "
            "absolute path is for the "
            "command-line user.";
        Json props = Json::object(
            {{"file", Json::object({{"type", "string"}, {"x-fa-path", "read"}, {"description", "The signed file."}})},
             {"sig", Json::object({{"type", "string"},
                                   {"x-fa-path", "read"},
                                   {"description", "The signature file (default <file>.sig)."}})},
             {"publicKey", key_schema("The signer's public key as 64 hex characters.")}});
        info.inputSchema =
            Json::object({{"type", "object"}, {"properties", props}, {"required", Json::array({"file", "publicKey"})}});
        registry.add(info, [projectDir](const Json& args) {
            const std::string root = root_of(projectDir);
            const std::string file = tooling_detail::arg_string(args, "file", true);
            std::string sigArg = tooling_detail::arg_string(args, "sig", false);
            if (sigArg.empty()) sigArg = file + ".sig";
            auto key = crypto::public_key_from_hex(tooling_detail::arg_string(args, "publicKey", true));
            if (!key) fail("invalid_argument", "/publicKey: " + key.error().message, key.error().hint);
            const stdfs::path in = read_path(root, file, "file");
            const stdfs::path sigPath = read_path(root, sigArg, "sig");
            const Bytes sigBytes = read_whole(sigPath, sigArg, 4096, "signature file");
            auto parsed = crypto::parse_signature_file(sigBytes);
            if (!parsed)
                fail("signature_invalid", "'" + sigArg + "' is not a usable signature file: " + parsed.error().message,
                     parsed.error().hint);
            const crypto::KeyId expected = crypto::key_id_of(*key);
            const Json ids = Json::object(
                {{"keyId", crypto::hex_encode(parsed->keyId)}, {"expectedKeyId", crypto::hex_encode(expected)}});
            if (parsed->keyId != expected)
                fail("signature_invalid",
                     "The signature file '" + sigArg + "' was made by the key with id " +
                         crypto::hex_encode(parsed->keyId) + ", and the public key given has id " +
                         crypto::hex_encode(expected) + ".",
                     "Verify with the public key of the signer (crypto.keygen printed it), or ask for a signature made "
                     "with this key.",
                     ids);
            const Bytes message = read_whole(in, file, kMaxSignedFileSize, "file");
            const crypto::VerifyStatus status = crypto::ed25519_check(*key, message, parsed->signature);
            if (status != crypto::VerifyStatus::Ok)
                fail("signature_invalid",
                     std::string("'") + file + "' does not verify: " + crypto::verify_status_text(status),
                     "Do not trust this file. Download it again, or ask for a new signature.", ids);
            return Json::object({{"ok", true},
                                 {"file", file},
                                 {"sig", sigArg},
                                 {"keyId", crypto::hex_encode(parsed->keyId)},
                                 {"publicKey", crypto::hex_encode(*key)}});
        });
    }

    declare_command_capabilities(registry, {{"crypto.keygen", capability_sets::writes_project()},
                                            {"crypto.sign_file", capability_sets::writes_project()},
                                            {"crypto.verify_file", capability_sets::reads()}});
}

}  // namespace fa
