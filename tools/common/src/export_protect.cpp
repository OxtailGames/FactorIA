// export.protect of a release export: the keys, the pack's encryption and signature, the player's slot, the load cost.
// (fa/core/pack.h "Format 3", fa/core/player_slot.h, docs/exporting/EXPORTING_DESKTOP.md "Protecting the game files".)
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <fstream>
#include <string>
#include <vector>

#include "export_internal.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/integrity.h"
#include "fa/core/pack.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/pe_icon.h"
#include "fa/tooling/player_slot_patch.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/secret_scan.h"

namespace fa::export_detail {

namespace {

using Clock = std::chrono::steady_clock;

// A bigger pack is not written a second time to compare: the copy takes as long as the pack did to compress, and a release
// export of a large game should not take twice as long for a number.
constexpr std::uint64_t kMeasurePlainMaxBytes = 64ull * 1024 * 1024;

std::uint64_t millis_since(Clock::time_point start) {
    return static_cast<std::uint64_t>(
        std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now() - start).count());
}

// Reads every file of the pack once. An Error names the file.
Result<std::uint64_t> read_whole_pack(const stdfs::path& file, const PackOpenOptions& options,
                                      PackReader::Counters* counters) {
    auto pack = PackReader::open(file, options);
    if (!pack.ok()) return pack.error();
    std::uint64_t total = 0;
    for (const std::string& path : pack.value()->list("", true)) {
        auto bytes = pack.value()->read(path);
        if (!bytes.ok()) return bytes.error();
        total += bytes->size();
    }
    if (counters) *counters = pack.value()->counters();
    return total;
}

}  // namespace

Result<ExportProtection> prepare_protection(const ExportOptions& options, const Project& p, ExportReport& report) {
    ExportProtection out;
    if (!options.release) return out;
    out.encrypt = p.settings.protect.encrypt_for(true);
    out.sign = p.settings.protect.sign_for(true);
    if (!out.active()) return out;
    const ExportEnvLookup env = options.keyEnv ? options.keyEnv : system_export_env();
    auto keys = ensure_project_keys(fs::path_to_utf8(p.dir), ProjectKeyNeeds{out.encrypt, out.sign}, env);
    if (!keys.ok()) {
        std::string hint = keys.error().hint;
        // A --release of a project without an id: protection is on by default, so this is the first thing such a project
        // meets. The id is one way out; the others are leaving the signature out or bringing the keys without the store.
        // (The project's own id, not the wording of the error: the keys are kept under it and nothing else makes it fail.)
        if (p.id.empty()) {
            if (!out.encrypt)
                hint +=
                    " Or leave the signature out with \"export\": {\"protect\": {\"sign\": false}} in factoria.json.";
            hint += std::string(" Or give the keys in the environment, which a CI without an id does: ") +
                    kPackSigningSeedEnv + (out.encrypt ? std::string(" and ") + kPackKeyEnv : std::string()) + ".";
        }
        return err("export: export.protect needs the project's release keys: " + keys.error().message, hint);
    }
    out.keys = std::move(keys.value());
    // The storage secret leaves the pack: it goes into the player slot, and stage_storage_secret_strip() ships a factoria.json
    // without it. A secret the slot cannot hold stopped the plan already; this is the same check for a caller of its own.
    auto secret = project_storage_secret(fs::path_to_utf8(p.dir));
    if (!secret.ok()) return err("export: " + secret.error().message, secret.error().hint);
    out.storageSecret = std::move(secret.value());
    report.protect.storageSecretInPlayer = out.storageSecret.has_value();
    report.protect.encrypted = out.encrypt;
    report.protect.signedPack = out.sign;
    report.protect.keyId = out.sign ? out.keys.key_id_hex() : std::string();
    report.protect.keysCreated = out.keys.created;
    for (const std::string& w : out.keys.warnings) report.warnings.push_back(w);
    return out;
}

bool storage_secret_leaves_pack(const ExportOptions& options, const Project& p) {
    if (!options.release || !(p.settings.protect.encrypt_for(true) || p.settings.protect.sign_for(true))) return false;
    auto secret = project_storage_secret(fs::path_to_utf8(p.dir));
    return secret.ok() && secret.value().has_value();
}

void forget_stripped_secret_findings(SecretScanResult& found, const ExportOptions& options, const Project& p) {
    if (found.findings.empty() || !storage_secret_leaves_pack(options, p)) return;
    auto secret = project_storage_secret(fs::path_to_utf8(p.dir));
    if (!secret.ok() || !secret.value().has_value()) return;
    // The scan reads the project's own factoria.json; the pack gets it without the secret. Only the finding of that secret is
    // forgotten: the rule, the key's name on its line and the SHA-256 of the secret's own full value must all match (the masked
    // excerpt keeps only the first characters and the length, so another secret with the same mask is told apart by the
    // value), so that another secret of the same file (also one on the same line of a minified factoria.json) stays a finding.
    const std::string valueHash = crypto::hex_encode(crypto::sha256(crypto::as_bytes(*secret.value())));
    std::vector<std::string> lines;
    {
        std::ifstream in(os_path(p.dir / "factoria.json"), std::ios::binary);
        for (std::string line; std::getline(in, line);) lines.push_back(std::move(line));
    }
    std::erase_if(found.findings, [&](const SecretFinding& f) {
        return f.file == "factoria.json" && f.rule == "secret-assignment" && f.valueSha256 == valueHash &&
               f.line >= 1 && static_cast<std::size_t>(f.line) <= lines.size() &&
               lines[static_cast<std::size_t>(f.line) - 1].find("\"encryptionSecret\"") != std::string::npos;
    });
}

Result<void> stage_storage_secret_strip(Project& p, const std::string& platform) {
    auto loaded = load_json_file(fs::path_to_utf8(p.dir / "factoria.json"));
    if (!loaded.ok())
        return err("export: cannot read factoria.json to leave the storage secret out of it: " + loaded.error().message,
                   loaded.error().hint);
    Json manifest = std::move(loaded.value());
    if (!manifest.is_object()) return {};
    auto storage = manifest.find("storage");
    if (storage == manifest.end() || !storage->is_object()) return {};
    storage->erase("encryptionSecret");
    if (storage->empty()) manifest.erase("storage");
    const stdfs::path cache = p.dir / ".factoria" / "export-cache" / platform;
    std::error_code ec;
    stdfs::create_directories(os_path(cache), ec);
    const stdfs::path stripped = cache / "factoria.json";
    std::string why;
    if (!write_file(stripped, dump_json(manifest), &why))
        return err("export: cannot write the factoria.json without storage.encryptionSecret (" + generic(stripped) +
                       "): " + why,
                   "The secret goes into the player's slot and must not be in the pack: fix the folder (is "
                   ".factoria/export-cache writable?) and export again.");
    p.staged["factoria.json"] = stripped;
    return {};
}

Result<void> stage_steam_settings(Project& p, const std::string& platform) {
    if (!p.shipsSteamPlugin) return {};
    const auto already = p.staged.find("factoria.json");
    const stdfs::path source = already != p.staged.end() ? already->second : p.dir / "factoria.json";
    auto loaded = load_json_file(fs::path_to_utf8(source));
    if (!loaded.ok())
        return err("export: cannot read factoria.json to write export.steam into the pack's copy: " +
                       loaded.error().message,
                   loaded.error().hint);
    Json manifest = std::move(loaded.value());
    if (!manifest.is_object()) return {};
    Json& exportObject = manifest["export"];
    if (!exportObject.is_object()) exportObject = Json::object();
    Json& steam = exportObject["steam"];
    if (!steam.is_object()) steam = Json::object();
    steam["requireSteam"] = p.requireSteam;
    if (p.settings.steam.app_id) steam["appId"] = *p.settings.steam.app_id;
    const stdfs::path cache = p.dir / ".factoria" / "export-cache" / platform;
    std::error_code ec;
    stdfs::create_directories(os_path(cache), ec);
    const stdfs::path staged = cache / "factoria.json";
    std::string why;
    if (!write_file(staged, dump_json(manifest), &why))
        return err("export: cannot write the factoria.json with export.steam (" + generic(staged) + "): " + why,
                   "Fix the folder (is .factoria/export-cache writable?) and export again.");
    p.staged["factoria.json"] = staged;
    return {};
}

namespace {

// Networked.predict true anywhere under `value`, however a scene, a prefab or an override spells it.
bool asks_for_prediction(const Json& value) {
    if (value.is_array())
        return std::any_of(value.begin(), value.end(), [](const Json& item) { return asks_for_prediction(item); });
    if (!value.is_object()) return false;
    for (auto it = value.begin(); it != value.end(); ++it) {
        const std::string& key = it.key();
        if ((key == "Networked.predict" || key == "Networked/predict") && it.value() == true) return true;
        if (key == "Networked" && it.value().is_object() && it.value().value("predict", Json()) == true) return true;
        if (asks_for_prediction(it.value())) return true;
    }
    return false;
}

}  // namespace

Result<void> stage_network_prediction(Project& p, const std::vector<std::string>& files, const std::string& platform) {
    const auto already = p.staged.find("factoria.json");
    const stdfs::path source = already != p.staged.end() ? already->second : p.dir / "factoria.json";
    auto loaded = load_json_file(fs::path_to_utf8(source));
    if (!loaded.ok())
        return err("export: cannot read factoria.json to set network.prediction in the pack's copy: " +
                       loaded.error().message,
                   loaded.error().hint);
    Json manifest = std::move(loaded.value());
    if (!manifest.is_object()) return {};
    const auto network = manifest.find("network");
    if (network != manifest.end() && (!network->is_object() || network->contains("prediction"))) return {};
    const bool wanted = std::any_of(files.begin(), files.end(), [&](const std::string& f) {
        if (!f.ends_with(".scene.json") && !f.ends_with(".prefab.json")) return false;
        const auto json = load_json_file(fs::path_to_utf8(p.dir / fs::path_from_utf8(f)));
        return json.ok() && asks_for_prediction(json.value());
    });
    if (!wanted) return {};
    manifest["network"]["prediction"] = true;
    const stdfs::path cache = p.dir / ".factoria" / "export-cache" / platform;
    std::error_code ec;
    stdfs::create_directories(os_path(cache), ec);
    const stdfs::path staged = cache / "factoria.json";
    std::string why;
    if (!write_file(staged, dump_json(manifest), &why))
        return err("export: cannot write the factoria.json with network.prediction (" + generic(staged) + "): " + why,
                   "Fix the folder (is .factoria/export-cache writable?) and export again.");
    p.staged["factoria.json"] = staged;
    return {};
}

void apply_protection(const ExportProtection& protection, PackWriter& writer) {
    if (protection.encrypt) writer.set_encryption(protection.keys.packKey);
    if (protection.sign) {
        // The pointer is to the key pair `protection` owns, which lives until the pack is written.
        const Ed25519KeyPair* key = &protection.keys.signing;
        writer.set_signer([key](std::span<const std::uint8_t> message) -> Result<std::vector<std::uint8_t>> {
            const crypto::Ed25519Signature signature = ed25519_sign(*key, message);
            return crypto::encode_signature_file(crypto::key_id_of(key->publicKey), signature);
        });
    }
}

PackOpenOptions protection_open_options(const ExportProtection& protection) {
    PackOpenOptions o;
    if (protection.encrypt) o.key = protection.keys.packKey;
    if (protection.sign) {
        o.trustedKeys.push_back(protection.keys.signing.publicKey);
        o.requireSignature = true;
    }
    return o;
}

Result<void> protect_player_file(const ExportProtection& protection, const stdfs::path& file,
                                 const std::string& platform, bool& signatureRemoved) {
    PlayerSlotValues values;
    if (protection.encrypt) values.packKey = protection.keys.packKey;
    if (protection.sign) values.publicKey = protection.keys.signing.publicKey;
    values.storageSecret = protection.storageSecret;
    const auto fail = [&](const Error& e) {
        return err("export: cannot put the game's keys into the player " + generic(file) + ": " + e.message,
                   e.hint.empty() ? "Use the factoria_player of this FactorIA version (`factoria setup players`), "
                                    "then export again."
                                  : e.hint);
    };
    if (platform == "windows") {
        // In memory: the slot, then the PE checksum and the signature the patch made void (the same file the icon patch wrote).
        auto data = read_file(file);
        if (!data) return err("export: cannot read the player " + generic(file) + " to put the game's keys into it");
        std::vector<std::uint8_t> bytes(data->begin(), data->end());
        data.reset();
        if (auto r = patch_player_slot_bytes(bytes, values, generic(file)); !r.ok()) return fail(r.error());
        // A file that is no PE image (a stand-in player; install_player has warned about a real one) has no checksum or signature.
        if (auto refreshed = refresh_pe_after_patch(bytes); refreshed.ok())
            signatureRemoved = signatureRemoved || *refreshed;
        std::string why;
        if (!write_file(file, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()), &why))
            return err("export: cannot write the player " + generic(file) + (why.empty() ? "" : ": " + why));
        return {};
    }
    if (auto r = patch_player_slot(fs::path_to_utf8(file), values); !r.ok()) return fail(r.error());
    return {};
}

Result<void> record_player_hashes(ExportProtection& protection, const std::vector<stdfs::path>& playerFiles) {
    protection.playerHashes.clear();
    for (const stdfs::path& file : playerFiles) {
        auto hash = sha256_file_hex(file);
        if (!hash.ok())
            return err("export: cannot hash the player " + generic(file) +
                           " to record it in the signed pack: " + hash.error().message,
                       hash.error().hint);
        protection.playerHashes[fs::path_to_utf8(file.filename())] = hash.value();
    }
    return {};
}

Result<void> protect_wasm_copy(const ExportProtection& protection, const stdfs::path& source, const stdfs::path& dest) {
    auto data = read_file(source);
    if (!data) return err("export: cannot read the web player " + generic(source) + " to put the game's keys into it");
    std::vector<std::uint8_t> bytes(data->begin(), data->end());
    data.reset();
    PlayerSlotValues values;
    if (protection.encrypt) values.packKey = protection.keys.packKey;
    if (protection.sign) values.publicKey = protection.keys.signing.publicKey;
    values.storageSecret = protection.storageSecret;
    if (auto r = patch_player_slot_bytes(bytes, values, generic(source)); !r.ok())
        return err(
            "export: the web player " + generic(source) + " cannot take the game's keys: " + r.error().message,
            "The export refuses to ship a player that does not carry them, since it could not open the pack. "
            "Use the web player of this FactorIA version (`factoria setup players --platforms web`, or a build of "
            "the engine source with the web-release preset), or set export.protect to {\"encrypt\": false, "
            "\"sign\": false}.");
    std::string why;
    if (!write_file(dest, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()), &why))
        return err("export: cannot write " + generic(dest) + (why.empty() ? "" : ": " + why));
    return {};
}

Result<void> measure_protection(const ExportProtection& protection, const PackWriter& plainWriter,
                                const stdfs::path& packFile, ExportReport& report) {
    ExportProtect& m = report.protect;
    PackReader::Counters counters;
    const auto started = Clock::now();
    auto total = read_whole_pack(packFile, protection_open_options(protection), &counters);
    if (!total.ok())
        return err("export: the pack that was just written does not read back with the game's keys: " +
                       total.error().message,
                   total.error().hint);
    m.protectedReadMs = millis_since(started);
    m.readBytes = *total;
    m.decryptedBytes = counters.bytesDecrypted;
    m.hashedBytes = counters.bytesHashed;
    m.measured = true;
    if (report.packBytes > kMeasurePlainMaxBytes) return {};
    // The same files without protection, for the comparison: a plain pack of them in the system's temp folder (never in the
    // folder that is published: it would be a copy of the whole game), removed again.
    auto scratch = fs::make_temp_dir("fa_export_plain");
    if (!scratch.ok()) return {};  // no number, no pack: the report just does not compare
    const stdfs::path plain = scratch.value() / "plain.pak";
    auto written = plainWriter.write(plain);
    if (written.ok()) {
        const auto plainStart = Clock::now();
        auto plainTotal = read_whole_pack(plain, PackOpenOptions{}, nullptr);
        if (plainTotal.ok()) {
            m.plainReadMs = millis_since(plainStart);
            m.plainMeasured = true;
        }
    }
    std::error_code ec;
    fs::remove_tree(scratch.value(), ec);
    std::error_code existsEc;
    if (stdfs::exists(os_path(scratch.value()), existsEc))
        report.warnings.push_back(
            "a plain copy of the game, written to measure the cost of protection, could not be deleted: " +
            generic(scratch.value()) + (ec ? " (" + ec.message() + ")" : std::string()) +
            ". It is not part of the export; delete it.");
    return {};
}

void protection_next_steps(const ExportReport& report, const std::string& platform, bool playerSlotPatched,
                           std::vector<std::string>& nextSteps) {
    const ExportProtect& m = report.protect;
    if (!m.active()) return;
    if (!m.keysCreated.empty()) {
        std::string text;
        for (const std::string& c : m.keysCreated) text += c + " ";
        nextSteps.push_back(text + kProjectKeysBackupNote);
    }
    if (playerSlotPatched && platform == "windows")
        nextSteps.push_back(
            "The player carries the game's keys: sign it with your Authenticode certificate AFTER this export, never "
            "before it (a signature made earlier is void once the keys are written, and the export removed it).");
    else if (playerSlotPatched && platform == "macos")
        nextSteps.push_back(
            "The player carries the game's keys: sign the app with your Developer ID AFTER this export (sign.macos "
            "does "
            "it), never before it; the keys are part of the executable, so a signature made earlier no longer fits.");
    else if (playerSlotPatched && platform == "web")
        nextSteps.push_back("The web player's .wasm carries the game's keys: host the files as they are, and run no "
                            "tool over the .wasm "
                            "(wasm-opt, a minifier) after this export: it would move or drop the keys and the page "
                            "could not open the pack.");
    else if (playerSlotPatched && platform == "android")
        nextSteps.push_back(
            "The app's player libraries (libfactoria_player*.so) carry the game's keys and Gradle signs the app after "
            "they were "
            "written: run no tool over the .so files or the APK/AAB after this export (an APK optimiser, a repacker, "
            "a zip tool that recompresses game.pak), because it would void the keys or the pack and the game could not "
            "open its "
            "files. Google Play only re-signs the bundle (docs/exporting/EXPORTING_MOBILE.md, \"Protection on "
            "Android\").");
    else if (playerSlotPatched)
        nextSteps.push_back("The player carries the game's keys: any signature or checksum of the player (AppImage "
                            "signing, a package manager's hash) is made AFTER this export, never before it.");
}

}  // namespace fa::export_detail
