// Desktop exports (linux, windows, macos): the factoria_player runtime plus the game, the .app bundle of macOS, and the
// game's icon in the form each platform wants it (docs/EXPORTING.md, "Desktop").
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <set>

#include <cctype>

#include "export_internal.h"
#include "fa/core/build_info.h"
#include "fa/core/integrity.h"
#include "fa/live/protocol.h"
#include "fa/runtime/engine.h"  // kServerMarkerFile
#include "fa/runtime/replication.h"  // project_folder_data_hash
#include "fa/scene/state_hash.h"
#include "fa/core/pack.h"
#include "fa/script/bytecode.h"
#include "fa/tooling/icons.h"
#include "fa/tooling/load_order.h"
#include "fa/tooling/pe_icon.h"
#include "fa/tooling/plugin_manifest.h"
#include "fa/tooling/script_map.h"
#include "fa/tooling/setup.h"

namespace fa::export_detail {

Result<stdfs::path> find_player(const ExportOptions& o, const std::string& platform) {
    std::error_code ec;
    const std::string exe = platform == "windows" ? "factoria_player.exe" : "factoria_player";
    if (!o.playerBinary.empty()) {
        if (!stdfs::is_regular_file(o.playerBinary, ec))
            return err("export: player binary '" + o.playerBinary + "' not found",
                       "build it with `cmake --build <build dir> --target factoria_player`");
        return stdfs::path(o.playerBinary);
    }
    if (platform != host_platform()) {
        // The player `factoria setup players` downloaded for this factoria version (<home>/players/<version>/<os>/).
        if (const std::string installed = installed_player(platform); !installed.empty()) return stdfs::path(installed);
        return err("export: cannot export for " + platform + " from a " + host_platform() +
                       " machine without a player binary built for " + platform,
                   "run `factoria setup players` (the editor: Set up in the Export window) to download the " +
                       platform + " player of this FactorIA version, or build factoria_player on " + platform +
                       " (see docs/design/BUILDING.md) and pass it with --player <path>");
    }
    stdfs::path dir = executable_dir();
    for (const stdfs::path& c :
         {dir / exe, dir.parent_path() / "player" / exe, dir.parent_path().parent_path() / "player" / exe})
        if (stdfs::is_regular_file(c, ec)) return c;
    return err("export: factoria_player not found next to the factoria binary (" + generic(dir) + ")",
               "build it with `cmake --build <build dir> --target factoria_player`, or pass --player <path>");
}

stdfs::path vulkan_player_beside(const stdfs::path& player) {
    stdfs::path stem = player.stem();
    stem += "_vulkan";
    stem += player.extension();  // none on Linux
    return player.parent_path() / stem;
}

std::vector<DesktopPlayerFile> desktop_player_files(const std::string& platform, const stdfs::path& player,
                                                    const stdfs::path& vulkanPlayer, const std::string& exeName) {
    if (platform != "linux" || vulkanPlayer.empty()) return {{player, exeName, false}};
    // The names fa/runtime/gpu_launch.h's gl_player_name expects: the variant that cannot start runs <its name>-gl.
    return {{vulkanPlayer, exeName, true}, {player, exeName + "-gl", false}};
}

namespace {

// True for the first bytes of a Windows (MZ), Linux and Android (ELF) or macOS (Mach-O, fat) executable, a WebAssembly
// module (\0asm) or a static library archive (the iOS player: "!<ar").
bool looks_like_executable(const std::string& head) {
    if (head.size() < 4) return false;
    const auto b = [&](std::size_t i) { return static_cast<unsigned char>(head[i]); };
    if (b(0) == 'M' && b(1) == 'Z') return true;
    if (b(0) == 0 && b(1) == 'a' && b(2) == 's' && b(3) == 'm') return true;
    if (b(0) == '!' && b(1) == '<' && b(2) == 'a' && b(3) == 'r') return true;
    if (b(0) == 0x7f && b(1) == 'E' && b(2) == 'L' && b(3) == 'F') return true;
    const std::uint32_t magic = static_cast<std::uint32_t>(b(0)) << 24 | b(1) << 16 | b(2) << 8 | b(3);
    return magic == 0xFEEDFACEu || magic == 0xFEEDFACFu || magic == 0xCEFAEDFEu || magic == 0xCFFAEDFEu ||
           magic == 0xCAFEBABEu;
}

}  // namespace

Result<void> check_player_build(const ExportOptions& o, const stdfs::path& player, const std::string& platform,
                                std::vector<std::string>& warnings, const std::string& wantProfile) {
    if (platform == "web" && !wantProfile.empty()) {
        // A player with no profile marker (older) is a full one.
        const auto bytes = read_file(player);
        const std::string theirs = bytes ? find_build_profile(*bytes) : std::string();
        const std::string profile = theirs == "playable" ? "playable" : "full";
        if (wantProfile == "full" && profile == "playable") {
            const std::string message = "export: the web player '" + generic(player) +
                                        "' is the small player of playable ads (profile playable), which lacks engine "
                                        "features the game may use";
            if (!o.allowPlayerMismatch)
                return err(
                    message,
                    "For a web export use the full web player: `factoria setup players --platforms web`, or build "
                    "the preset web-release (docs/design/BUILDING.md) and pass its player/ folder with --player "
                    "<folder>. For a playable ad use --platform playable. To bundle this player anyway: "
                    "factoria export --allow-player-mismatch (export command: \"allowPlayerMismatch\": true).");
            warnings.push_back(message +
                               " (exported anyway because allowPlayerMismatch / --allow-player-mismatch is on)");
        } else if (wantProfile == "playable" && profile == "full") {
            warnings.push_back(
                "export: the playable page carries the full web player '" + generic(player) +
                "', not the small player of playable ads, so it will be larger (ad networks limit a playable to a few "
                "MB). "
                "Get the small one with `factoria setup players --platforms web` (the download carries web-playable/) "
                "or, "
                "from the engine source, `factoria setup webplayer --platforms playable` (preset web-playable), then "
                "export again; --player <folder> picks a folder yourself.");
        }
    }
    const std::string mine = build_fingerprint();
    auto data = read_file(player);
    // The development player (the one with the live link: its protocol's name is in the binary) never goes into a release.
    if (o.release && data && data->find(live::kProtocol) != std::string::npos)
        return err("export: '" + generic(player) +
                       "' is the development player (it has the live link), which never goes into a release export",
                   "pass the normal player (factoria_player) with --player or --mobile-dir, or leave release out");
    if (mine == "unknown") return {};
    if (!data || !looks_like_executable(std::string(data->substr(0, 4)))) return {};
    const std::string theirs = find_build_fingerprint(*data);
    if (theirs == mine || theirs == "unknown") return {};
    // The same commit, with uncommitted edits on one side only: the player may be stale, so this warns but does not stop.
    const auto commit = [](const std::string& f) { return f.substr(0, f.find("-dirty")); };
    if (!theirs.empty() && commit(theirs) == commit(mine)) {
        warnings.push_back(
            "export: the " + platform + " player '" + generic(player) + "' was built from " + theirs +
            " and this factoria from " + mine +
            ": the same commit, but one of them had uncommitted changes; rebuild both if you edited the engine");
        return {};
    }
    const std::string what =
        theirs.empty() ? "has no build fingerprint (it is older than this check)" : "was built from " + theirs;
    const std::string message =
        "export: the " + platform + " player '" + generic(player) + "' " + what +
        ", but this factoria was built from " + mine +
        ": a player of another build may lack what the game uses (components, script API) or fail to start";
    if (o.allowPlayerMismatch) {
        warnings.push_back(message + " (exported anyway because allowPlayerMismatch / --allow-player-mismatch is on)");
        return {};
    }
    const std::string passAnyway =
        "To bundle this player anyway: factoria export --allow-player-mismatch (export command: "
        "\"allowPlayerMismatch\": true).";
    if (platform == "web")
        return err(
            message,
            std::string(theirs.empty() ? "This player predates build fingerprints. " : "") +
                "Build the web player from this checkout (`cmake --preset web-release; cmake --build --preset "
                "web-release`, "
                "docs/design/BUILDING.md: the export prefers build/web-release/player), run `factoria setup players "
                "--platforms web` "
                "for the player of this FactorIA version, or pass the matching folder with --player <folder>. " +
                passAnyway);
    if (platform == "android" || platform == "ios")
        return err(message, std::string(theirs.empty() ? "This player predates build fingerprints. " : "") +
                                "Run `factoria setup players` for the mobile players of this FactorIA version, use the "
                                "mobile/ folder of the matching "
                                "FactorIA download (--mobile-dir), or compile the engine from this checkout "
                                "(--engine-root <checkout>). " +
                                passAnyway);
    if (theirs.empty())  // a player of a release before the fingerprint (v0.2.0): reinstalling it changes nothing
        return err(message, "This player predates build fingerprints, so it cannot be compared with this factoria, and "
                            "`factoria setup players` installs "
                            "the same release again. Install a player from a newer release (once one is published), "
                            "build both from one checkout "
                            "(`cmake --build <build dir> --target factoria factoria_player`), or pass the player with "
                            "--player <path>. " +
                                passAnyway);
    return err(message, "Build both from the same checkout (`cmake --build <build dir> --target factoria "
                        "factoria_player`), or for another OS run "
                        "`factoria setup players` (the player of this FactorIA version), or pass the matching player "
                        "with --player <path>. " +
                            passAnyway);
}

namespace {

// Info.plist of the .app. The keys the settings decide (export.macos in factoria.json): LSApplicationCategoryType,
// LSMinimumSystemVersion, NSHumanReadableCopyright, CFBundleVersion (buildNumber), ITSAppUsesNonExemptEncryption; the icon is Contents/Resources/AppIcon.icns, named by CFBundleIconFile.
std::string macos_plist(const Project& p, const std::string& exeName, bool hasIcon) {
    const MacosExportSettings& m = p.settings.macos;
    std::string plist =
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        "<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n"
        "<plist version=\"1.0\">\n<dict>\n"
        "\t<key>CFBundleExecutable</key><string>" +
        xml_escape(exeName) +
        "</string>\n"
        "\t<key>CFBundleIdentifier</key><string>" +
        xml_escape(p.id.empty() ? "com.example.game" : p.id) +
        "</string>\n"
        "\t<key>CFBundleName</key><string>" +
        xml_escape(p.name) +
        "</string>\n"
        "\t<key>CFBundleDisplayName</key><string>" +
        xml_escape(p.name) +
        "</string>\n"
        "\t<key>CFBundlePackageType</key><string>APPL</string>\n"
        "\t<key>CFBundleShortVersionString</key><string>" +
        xml_escape(p.version) +
        "</string>\n"
        "\t<key>CFBundleVersion</key><string>" +
        xml_escape(p.settings.macos_build_number().empty() ? p.version : p.settings.macos_build_number()) +
        "</string>\n"
        "\t<key>ITSAppUsesNonExemptEncryption</key>" +
        (m.usesNonExemptEncryption ? "<true/>" : "<false/>") + "\n";
    if (hasIcon) plist += "\t<key>CFBundleIconFile</key><string>AppIcon</string>\n";
    plist += "\t<key>LSMinimumSystemVersion</key><string>" + xml_escape(m.minimumSystemVersion) +
             "</string>\n"
             "\t<key>NSHighResolutionCapable</key><true/>\n"
             "\t<key>LSApplicationCategoryType</key><string>" +
             xml_escape(m.category) + "</string>\n";
    if (!m.copyright.empty())
        plist += "\t<key>NSHumanReadableCopyright</key><string>" + xml_escape(m.copyright) + "</string>\n";
    // macOS asks the player before an app talks to the local network (network.lan).
    if (const NetworkPolicy network = project_network(p.dir); network.lan)
        plist += "\t<key>NSLocalNetworkUsageDescription</key><string>" + xml_escape(local_network_reason(network)) +
                 "</string>\n";
    return plist + "</dict>\n</plist>\n";
}

// A value of a .desktop file: backslash, newline and tab are escaped (Desktop Entry Specification, "Value types").
std::string desktop_entry_value(const std::string& s) {
    std::string o;
    for (char c : s) {
        if (c == '\\')
            o += "\\\\";
        else if (c == '\n')
            o += "\\n";
        else if (c == '\t')
            o += "\\t";
        else if (c == '\r')
            o += "\\r";
        else
            o += c;
    }
    return o;
}

// <slug>.desktop: the entry that puts the game in the application menu of a Linux desktop. `Exec` (the executable) and `Icon`
// (the slug) are bare names; installing the file (nextSteps) points them at the real folder.
std::string linux_desktop_file(const Project& p, const std::string& slug, const std::string& exeName, bool hasIcon) {
    std::string categories;
    for (std::string c : p.settings.linux.categories) {
        c.erase(std::remove_if(c.begin(), c.end(), [](char ch) { return ch == ';' || ch == '\n' || ch == '\r'; }),
                c.end());
        if (!c.empty()) categories += c + ";";
    }
    std::string out =
        "[Desktop Entry]\nType=Application\nName=" + desktop_entry_value(p.name) + "\nExec=" + exeName + "\n";
    if (hasIcon) out += "Icon=" + slug + "\n";
    out += "Terminal=false\n";
    if (!categories.empty()) out += "Categories=" + categories + "\n";
    return out;
}

Result<void> write_binary(const stdfs::path& path, const std::vector<std::uint8_t>& bytes) {
    std::string e;
    if (!write_file(path, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()), &e))
        return err("export: " + e);
    return {};
}

// Puts the player at `dest`. A Windows export writes the game into the exe's resources (pe_icon.h): its icon, when it
// has one, and its name, version and file name (the version information Explorer and Task Manager show). A player that
// cannot take them is copied as it is, with a warning. `signatureRemoved` tells that the patch cut the exe's signature.
Result<void> install_player(const Project& p, const stdfs::path& player, const stdfs::path& dest,
                            const std::string& platform, const Image& icon, ExportReport& report,
                            bool& signatureRemoved) {
    std::error_code ec;
    if (platform == "windows") {
        if (auto data = read_file(player)) {
            std::vector<std::uint8_t> bytes(data->begin(), data->end());
            data.reset();
            bool changed = false;
            const std::string newer = " Use the factoria_player.exe of this FactorIA version.";
            if (!icon.empty()) {
                const std::string keeps =
                    " The exe keeps the player's own icon; the window still shows the game's icon at run time.";
                auto patched = patch_pe_icon(bytes, icon);
                if (patched.ok() && patched->replaced > 0) {
                    changed = true;
                    signatureRemoved = signatureRemoved || patched->signatureRemoved;
                } else {
                    report.warnings.push_back(patched.ok()
                                                  ? "The player " + generic(player) +
                                                        " has no placeholder icon to replace (it was "
                                                        "built without player/windows/factoria_player.rc)." +
                                                        keeps + newer
                                                  : patched.error().message + "." + keeps + " " + patched.error().hint);
                }
            }
            PeVersionInfo info;
            info.version = p.version;
            info.strings = {{"FileDescription", p.name},
                            {"ProductName", p.name},
                            {"FileVersion", p.version},
                            {"ProductVersion", p.version},
                            {"InternalName", dest.stem().string()},
                            {"OriginalFilename", dest.filename().string()}};
            auto version = patch_pe_version(bytes, info);
            if (version.ok() && version->found) {
                changed = true;
                signatureRemoved = signatureRemoved || version->signatureRemoved;
                for (const std::string& key : version->truncated)
                    report.warnings.push_back(
                        "The " + key + " of the exe's version information is cut short: '" + info.strings[key] +
                        "' is longer than the room the player has for it (79 characters for names, 31 for "
                        "versions). Use a shorter `name` or `version` in factoria.json.");
            } else if (version.ok()) {
                report.warnings.push_back("The player " + generic(player) +
                                          " has no version information to fill in, so Windows shows "
                                          "the exe's file name instead of the game's name and version." +
                                          newer);
            } else if (icon.empty()) {  // with an icon, the icon's warning already says what is wrong with the file
                report.warnings.push_back(version.error().message + ". " + version.error().hint);
            }
            if (changed) return write_binary(dest, bytes);
        }
    }
    stdfs::copy_file(os_path(player), os_path(dest), stdfs::copy_options::overwrite_existing, ec);
    if (ec)
        return err(
            "export: cannot copy the player to " + generic(dest) + ": " + ec.message(),
            fs::is_sharing_violation(ec) && ec != std::errc::permission_denied
                ? "A program holds the file open (the game running from that folder?): close it and export again."
                : "Check that the output folder can be written, then export again.");
    return {};
}

// The release build: every file of the game goes into ONE pack (fa/core/pack.h, read through fa::fs), no loose files. A
// script becomes QuickJS bytecode when export.scriptBytecode is on (fa/script/bytecode.h); the module keeps its path in the
// pack, so nothing in the game changes. A script that does not compile is packed as the source it is, with a warning: the
// game then behaves exactly as it does when run from the folder (the error shows when something loads that script).
// Each file gets the codec export.pack.codecs names for its extension, else the engine's default for its type
// (pack_default_codec, or the one export.pack.codec names); the files go in the order play sessions first read them (fa/tooling/load_order.h) unless
// export.pack.useLoadOrder is false or nothing was recorded.
//
// `protection` (export.protect, prepare_protection; nullptr = none) encrypts and signs the pack, then reads it back once to
// measure what that costs (report.protect).
Result<void> pack_game(const Project& p, const std::string& platform, const std::vector<std::string>& files,
                       const stdfs::path& packFile, const stdfs::path& mapFile, ExportReport& report,
                       const ExportProtection* protection = nullptr) {
    PackWriter writer;
    writer.set_flags(kPackFlagRelease);  // pack_game is only for release exports (desktop --release, web)
    const PackExportSettings& pack = p.settings.pack;
    // export.pack.codec: a name replaces the codec of every file the default would compress; "auto" keeps each type's
    // own, except that a Windows export with the DirectStorage option on packs them as gdeflate.
    if (pack.codec != "auto") {
        auto chosen = parse_codec(pack.codec);
        if (!chosen.ok())
            return err("export: factoria.json export.pack.codec: " + chosen.error().message, chosen.error().hint);
        writer.set_default_codec(chosen.value());
    } else if (platform == "windows" && pack.directStorage) {
        writer.set_default_codec(Codec::GDeflate);
    }
    auto codec_for = [&](const std::string& path) -> std::optional<Codec> {
        if (auto it = pack.codecs.find(fs::extension(path)); it != pack.codecs.end()) return it->second;
        return std::nullopt;  // the writer picks pack_default_codec
    };
    // export.scriptDebugInfo (off for a release export unless the project says so): the scripts are compiled without file
    // names and line tables, and the map that gives them back is written beside the export, never into the pack.
    const bool keepDebugInfo = p.settings.script_debug_info(true);
    ScriptMap scriptMap;
    std::vector<std::pair<std::string, std::string>> compiledScripts;
    for (const std::string& f : files) {
        const auto staged = p.staged.find(f);
        const stdfs::path from = staged != p.staged.end() ? staged->second : p.dir / f;
        const std::string ext = fs::extension(f);
        if (p.settings.scriptBytecode && (ext == ".js" || ext == ".mjs")) {
            auto source = read_file(from);
            if (!source) return err("export: cannot read '" + f + "' to pack it (" + generic(from) + ")");
            bool keep = keepDebugInfo;
            if (!keep && script_needs_module_location(*source)) {
                keep = true;
                scriptMap.keptDebugInfo.push_back(f);
                report.warnings.push_back(
                    "'" + f +
                    "' uses import() or import.meta, which QuickJS can only run in a module that knows its own "
                    "file name: its file name and line numbers stay in the pack (its stack frames are readable as they "
                    "are, and the script map does not list it)");
            }
            std::vector<std::string> imports;
            ScriptBytecodeOptions compileOptions;
            compileOptions.debugInfo = keep;
            compileOptions.imports = &imports;
            auto bytecode = compile_script_bytecode(*source, f, compileOptions);
            if (bytecode.ok()) {
                compiledScripts.emplace_back(f, std::string(bytecode->begin(), bytecode->end()));
                if (!keep) {
                    std::string warning;
                    scriptMap.modules.push_back(make_script_map_module(f, *source, imports, warning));
                    if (!warning.empty()) report.warnings.push_back(warning);
                }
                if (auto r = writer.add_bytes(f, std::move(bytecode.value()), codec_for(f)); !r.ok())
                    return err("export: " + r.error().message, r.error().hint);
                continue;
            }
            report.warnings.push_back(
                bytecode.error().message + " - '" + f +
                "' is packed as plain source, so the game reports this error "
                "when it loads the script (`factoria validate` lists the syntax errors of a project)");
        }
        if (auto r = writer.add_file(f, from, codec_for(f)); !r.ok())
            return err("export: " + r.error().message, r.error().hint);
    }
    std::error_code mapEc;
    if (!scriptMap.modules.empty()) {
        // Only the modules the map lists import each other for the map's purposes.
        std::set<std::string> listed;
        for (const ScriptMapModule& m : scriptMap.modules) listed.insert(m.file);
        for (ScriptMapModule& m : scriptMap.modules)
            std::erase_if(m.imports, [&](const std::string& i) { return !listed.count(i); });
        scriptMap.game = p.name;
        scriptMap.engine = script_bytecode_tag();
        scriptMap.buildId = script_build_id(compiledScripts);
        if (auto r = writer.add_bytes(kScriptBuildFile,
                                      std::vector<std::uint8_t>(scriptMap.buildId.begin(), scriptMap.buildId.end()),
                                      std::nullopt);
            !r.ok())
            return err("export: " + r.error().message, r.error().hint);
        if (auto r = write_text(mapFile, scriptMap.to_json().dump(2) + "\n"); !r.ok()) return r;
        report.scriptMap = fs::path_to_utf8(mapFile);  // UTF-8 (generic() is the ANSI code page on Windows)
    } else {
        stdfs::remove(os_path(mapFile), mapEc);  // a map of an earlier export is not this build's
    }
    report.packOrder = "path";
    if (pack.useLoadOrder) {
        auto recorded = read_load_order(p.dir);
        if (!recorded.ok()) {
            report.warnings.push_back(recorded.error().message + " - the pack is written by path. " +
                                      recorded.error().hint);
        } else if (!recorded.value().empty()) {
            PackOrder order = pack_order(recorded.value(), p.mainScene, files);
            if (!order.files.empty()) {
                report.packOrder = "firstUse";
                writer.set_order(std::move(order.files));
            }
        }
    }
    std::error_code ec;
    stdfs::create_directories(os_path(packFile.parent_path()), ec);
    // The hash of each player file of a signed pack (export_desktop.cpp's record_player_hashes), under the pack's signature.
    if (protection && protection->sign && !protection->playerHashes.empty()) {
        const std::string text = serialize_player_hashes(protection->playerHashes);
        if (auto r = writer.add_bytes(kPlayerHashFile, std::vector<std::uint8_t>(text.begin(), text.end())); !r.ok())
            return err("export: cannot add " + std::string(kPlayerHashFile) + " to the pack: " + r.error().message);
    }
    // The signing certificates of an Android app, also under the pack's signature (export_android.cpp, android_signing_certs).
    if (protection && protection->sign && !protection->signingCerts.empty()) {
        const std::string text = serialize_signing_certs(protection->signingCerts);
        if (auto r = writer.add_bytes(kSigningCertFile, std::vector<std::uint8_t>(text.begin(), text.end())); !r.ok())
            return err("export: cannot add " + std::string(kSigningCertFile) + " to the pack: " + r.error().message);
    }
    // What the machines of a match compare (net::project_folder_data_hash): the pack's own files are not the project's.
    {
        const std::string text = state_hash_hex(net::project_folder_data_hash(p.dir));
        if (auto r = writer.add_bytes(net::kDataHashFile, std::vector<std::uint8_t>(text.begin(), text.end())); !r.ok())
            return err("export: cannot add " + std::string(net::kDataHashFile) + " to the pack: " + r.error().message);
    }
    const bool protectedPack = protection && protection->active();
    PackWriter plainWriter;
    if (protectedPack) {
        plainWriter = writer;  // the same files and order without protection, for the comparison of the load cost
        apply_protection(*protection, writer);
    }
    auto stats = writer.write(packFile);
    if (!stats.ok()) {
        if (!report.scriptMap.empty()) {  // the map of a build that was not written is not a map of anything
            stdfs::remove(os_path(mapFile), mapEc);
            report.scriptMap.clear();
        }
        return err("export: " + stats.error().message, stats.error().hint);
    }
    const PackStats& st = stats.value();
    if (st.compressErrors > 0)
        report.warnings.push_back(std::to_string(st.compressErrors) +
                                  " block(s) of the pack could not be compressed and are stored as "
                                  "they are (" +
                                  st.firstCompressError + "): the game reads them fine, the pack is only bigger");
    report.pack = generic(packFile.filename());
    report.packed = files;
    report.packed.push_back(net::kDataHashFile);
    std::sort(report.packed.begin(), report.packed.end());
    if (!scriptMap.modules.empty()) {  // the pack holds the build id too
        report.packed.push_back(kScriptBuildFile);
        std::sort(report.packed.begin(), report.packed.end());
    }
    if (protection && protection->sign && !protection->playerHashes.empty()) {
        report.packed.push_back(kPlayerHashFile);
        std::sort(report.packed.begin(), report.packed.end());
    }
    if (protection && protection->sign && !protection->signingCerts.empty()) {
        report.packed.push_back(kSigningCertFile);
        std::sort(report.packed.begin(), report.packed.end());
    }
    report.packBytes = st.packBytes;
    report.packFileBytes = st.bytes;
    report.packOrderedFiles = st.orderedFiles;
    report.packCodecs.clear();
    for (std::size_t i = 0; i < st.codecs.size(); ++i)
        if (st.codecs[i].files > 0)
            report.packCodecs.push_back(ExportPackCodec{std::string(codec_name(Codec(i))), st.codecs[i].files,
                                                        st.codecs[i].bytes, st.codecs[i].storedBytes});
    if (protectedPack) {
        for (const ExportPackCodec& c : report.packCodecs)
            if (c.codec == "gdeflate") report.protect.directStorageSkipped = true;
        if (platform == "windows" && pack.directStorage) report.protect.directStorageSkipped = true;
        if (auto r = measure_protection(*protection, plainWriter, packFile, report); !r.ok()) return r;
    }
    return {};
}

// export.pack.directStorage on a Windows release: the DirectStorage DLLs `setup directstorage` installed go next to the
// executable, where the game's pack reader loads them (docs/design/ARCHITECTURE_FILES.md, "DirectStorage"). Without them
// the export still succeeds, with a warning: the game then decompresses its gdeflate blocks on the CPU.
Result<void> copy_directstorage(const ExportOptions& options, const stdfs::path& exeDir, ExportReport& report) {
    const SetupContext defaultContext;
    const SetupContext& ctx = options.setup ? *options.setup : defaultContext;
    const std::string dir = installed_directstorage_dir(ctx);
    if (dir.empty()) {
        report.warnings.push_back(
            "export.pack.directStorage is on, but the DirectStorage DLLs are not installed on this computer: the game "
            "was exported without dstorage.dll and dstoragecore.dll and decompresses its gdeflate blocks on the CPU. "
            "Run "
            "`factoria setup directstorage` and export again.");
        return {};
    }
    for (const char* name : kSetupDirectStorageFiles) {
        const stdfs::path from = fs::path_from_utf8(dir) / name;
        std::error_code ec;
        stdfs::copy_file(os_path(from), os_path(exeDir / name), stdfs::copy_options::overwrite_existing, ec);
        if (ec)
            return err("export: cannot copy " + fs::path_to_utf8(from) + " next to the game (" +
                           fs::path_to_utf8(exeDir) + "): " + ec.message(),
                       "Close the game exported there before if it still runs (Windows keeps a loaded DLL from being "
                       "replaced), check that the output folder is writable, or run `factoria setup directstorage "
                       "--force` if the installed DLLs are damaged.");
    }
    return {};
}

// A windows export with export.pack.vendorSdks: each SDK of Project::vendorSdks puts its DLLs next to the executable, where
// the game loads them, and its license texts in licenses/<id>/. The SDK's obligations (NVIDIA's: notify before a commercial
// release, credits) go to the next steps, so whoever ships the game reads them at the moment of exporting.
Result<void> copy_vendor_sdks(const ExportOptions& options, const Project& p, const stdfs::path& exeDir,
                              ExportReport& report) {
    const SetupContext defaultContext;
    const SetupContext& ctx = options.setup ? *options.setup : defaultContext;
    for (const std::string& id : p.vendorSdks) {
        const VendorSdk* sdk = find_vendor_sdk(id);
        if (!sdk) continue;
        const std::string dir = installed_vendor_sdk_dir(ctx, *sdk);
        if (dir.empty())
            return err("export: the vendor SDK '" + id + "' is no longer installed on this computer",
                       "Run `factoria setup " + id + "` and export again.");
        std::error_code ec;
        const stdfs::path licenses = exeDir / "licenses" / id;
        stdfs::create_directories(os_path(licenses), ec);
        for (int i = 0; i < sdk->fileCount; ++i) {
            const std::string name = vendor_sdk_file_name(sdk->files[i]);
            const stdfs::path from = fs::path_from_utf8(dir) / fs::path_from_utf8(name);
            const stdfs::path to =
                (vendor_sdk_file_is_library(sdk->files[i]) ? exeDir : licenses) / fs::path_from_utf8(name);
            stdfs::copy_file(os_path(from), os_path(to), stdfs::copy_options::overwrite_existing, ec);
            if (ec)
                return err(
                    "export: cannot copy " + fs::path_to_utf8(from) + " next to the game (" + fs::path_to_utf8(to) +
                        "): " + ec.message(),
                    "Close the game exported there before if it still runs (Windows keeps a loaded DLL from being "
                    "replaced), check that the output folder is writable, or run `factoria setup " +
                        id + " --force` (it asks you to accept the license again) if the installed files are damaged.");
        }
        report.nextSteps.push_back(std::string("Shipped ") + sdk->title + " " + sdk->version +
                                   ": its DLLs sit next to the "
                                   "executable and its license texts in licenses/" +
                                   id + "/ (ship that folder with the game). " + sdk->obligations);
    }
    for (const auto& [id, why] : p.vendorSdksMissing)
        report.nextSteps.push_back(
            "Not shipped: the vendor SDK '" + id +
            "' is not installed on this computer, though the project can use it (" + why +
            " in factoria.json); the game falls back to what it has. `factoria setup " + id +
            "` installs it, then export again (export.pack.vendorSdks \"none\" silences this line).");
    return {};
}

}  // namespace

std::string script_map_next_step(const ExportReport& report) {
    // The command is meant to be pasted into a shell: the JSON escapes the path (a backslash, a quote) and the shell quotes
    // the JSON (a path with an apostrophe closes and reopens the single quotes).
    const std::string json = Json::object({{"map", report.scriptMap}, {"trace", "<the trace or the log>"}}).dump();
    std::string quoted = "'";
    for (const char c : json) quoted += c == '\'' ? std::string("'\\''") : std::string(1, c);
    quoted += "'";
    return "Keep " + report.scriptMap +
           ": it is the script map of this build. The scripts in the pack carry no line numbers and no per-function "
           "file "
           "names, so a stack trace in a player's log reads \"at onUpdate (<null>)\"; `factoria call "
           "script.symbolicate " +
           quoted +
           "` turns it back into files and the lines where the functions are defined. It is not part of the game: "
           "never "
           "ship it, and keep the map of every build you release";
}

Result<void> pack_project(const Project& p, const std::vector<std::string>& files, const stdfs::path& packFile,
                          const stdfs::path& mapFile, ExportReport& report, const ExportProtection* protection) {
    return pack_game(p, "web", files, packFile, mapFile, report, protection);
}

// The entitlements of a signed macOS app, from the plugins' manifests: Xcode's build settings ($(TeamIdentifierPrefix),
// $(CFBundleIdentifier)) filled in as codesign needs them, plus the two identifiers a provisioning profile ties them to. The
// Team ID is export.ios.teamId when set (one team signs a developer's apps), else the placeholder TEAMID to replace.
static Json macos_entitlements(const Json& asked, const Project& p, bool release) {
    if (asked.empty()) return Json::object();
    std::string team;
    for (char c : p.settings.ios.teamId)
        if (std::isalnum(static_cast<unsigned char>(c))) team += c;
    if (team.empty()) team = "TEAMID";
    Json out = Json::object();
    out["com.apple.application-identifier"] = team + "." + p.id;
    out["com.apple.developer.team-identifier"] = team;
    for (auto it = asked.begin(); it != asked.end(); ++it) {
        if (it->is_string())
            out[it.key()] = replace_all(replace_all(it->get<std::string>(), "$(TeamIdentifierPrefix)", team + "."),
                                        "$(CFBundleIdentifier)", p.id);
        else
            out[it.key()] = it.value();
    }
    set_app_attest_environment(out, release);  // App Attest (the Apple plugin): production only in --release
    return out;
}

std::string fs_safe_name(const std::string& s) {
    std::string o;
    for (char c : s) o += (std::strchr("/\\:*?\"<>|", c) || static_cast<unsigned char>(c) < 32) ? '_' : c;
    while (!o.empty() && (o.back() == ' ' || o.back() == '.')) o.pop_back();
    return o.empty() ? "Game" : o;
}

std::string desktop_exe_name(const std::string& slug, const std::string& platform) {
    if (platform == "windows") return slug + ".exe";
    return platform == "linux" && slug == "game" ? "game-bin" : slug;
}

// Seals an exported .app with an ad hoc signature; returns "" or what went wrong. The executable inside is a copy of
// factoria_player, which a release download carries signed with FactorIA's Developer ID. That signature covers the
// executable alone, so the finished bundle (its Info.plist, the game files) would fail `codesign --verify` ("code has
// no resources but signature indicates they must be present"), and a Mac that downloads such an app calls it damaged
// instead of offering Open Anyway. Signed as a whole, ad hoc, the bundle is valid and runs on this Mac; to share the
// game, its developer signs it with their own Developer ID (nextSteps, docs/EXPORTING.md).
std::string sign_app_ad_hoc(const stdfs::path& app) {
#if defined(__APPLE__)
    // --deep: the native plugins in Contents/Frameworks are signed too.
    const std::string cmd =
        "/usr/bin/codesign --force --deep --sign - --timestamp=none " + sh_quote(app.string()) + " 2>&1";
    FILE* pipe = popen(cmd.c_str(), "r");
    if (!pipe) return "could not run /usr/bin/codesign";
    std::string out;
    char buf[512];
    while (std::fgets(buf, sizeof buf, pipe)) out += buf;
    const int status = pclose(pipe);
    if (status == 0) return {};
    while (!out.empty() && (out.back() == '\n' || out.back() == '\r')) out.pop_back();
    return out.empty() ? "codesign failed" : out;
#else
    (void)app;
    return "codesign runs only on macOS";
#endif
}

Result<void> export_desktop(const ExportOptions& options, const Project& p, const std::string& platform,
                            const stdfs::path& player, const stdfs::path& vulkanPlayer, const stdfs::path& outRoot,
                            const std::vector<std::string>& files, const Image& icon, ExportReport& report) {
    const std::string slug = slugify(p.name, '-').empty() ? "game" : slugify(p.name, '-');
    const std::string exeName = desktop_exe_name(slug, platform);
    std::error_code ec;
    stdfs::path exeDest, gameDest;
    // A dedicated server is the plain folder of every platform: no app bundle, icon or desktop entry.
    if (platform == "macos" && !options.server) {
        stdfs::path app = outRoot / (fs_safe_name(p.name) + ".app") / "Contents";
        exeDest = app / "MacOS" / exeName;
        gameDest = app / "Resources" / "game";
        if (auto r = write_text(app / "Info.plist", macos_plist(p, exeName, !icon.empty())); !r.ok()) return r.error();
        if (!icon.empty())
            if (auto r = write_binary(app / "Resources" / "AppIcon.icns", make_icns(icon)); !r.ok()) return r;
    } else {
        exeDest = outRoot / exeName;
        gameDest = outRoot / "game";
    }
    stdfs::create_directories(os_path(exeDest.parent_path()), ec);
    bool signatureRemoved = false;
    // export.protect: the keys of the game, before any file is written that the keys change (a failure leaves nothing half done).
    auto protection = prepare_protection(options, p, report);
    if (!protection.ok()) return protection.error();
    const std::vector<DesktopPlayerFile> players = desktop_player_files(platform, player, vulkanPlayer, exeName);
    for (const DesktopPlayerFile& f : players) {
        const stdfs::path dest = exeDest.parent_path() / f.name;
        if (auto r = install_player(p, f.source, dest, platform, icon, report, signatureRemoved); !r.ok()) return r;
        if (options.server && platform == "windows")  // before the keys and their hashes: it changes the file
            if (auto r = make_console_program(dest, report, signatureRemoved); !r.ok()) return r;
        stdfs::permissions(os_path(dest),
                           stdfs::perms::owner_exec | stdfs::perms::group_exec | stdfs::perms::others_exec,
                           stdfs::perm_options::add, ec);
    }
    // The pack sits where the game/ folder would: next to the executable, in Contents/Resources of a macOS app.
    const stdfs::path packFile = gameDest.parent_path() / kPackFileName;
    if (options.release) {
        const stdfs::path mapFile = outRoot.parent_path() / (slug + "-" + platform + ".scriptmap.json");
        // The keys go into every copy of the player now: after its icon and version were written (install_player), before any
        // signature (the ad hoc one of a macOS app is made last, by export_project) and BEFORE the pack, because a signed pack
        // records the SHA-256 of each player file as it is now (.player-hash, game.integrity()): the pack's signature covers it.
        if (protection->active())
            for (const DesktopPlayerFile& f : players)
                if (auto r =
                        protect_player_file(*protection, exeDest.parent_path() / f.name, platform, signatureRemoved);
                    !r.ok())
                    return r;
        if (protection->sign) {
            std::vector<stdfs::path> playerFiles;
            for (const DesktopPlayerFile& f : players) playerFiles.push_back(exeDest.parent_path() / f.name);
            if (auto r = record_player_hashes(*protection, playerFiles); !r.ok()) return r;
        }
        if (auto r = pack_game(p, platform, files, packFile, mapFile, report, &protection.value()); !r.ok()) return r;
        if (platform == "windows" && p.settings.pack.directStorage && !options.server)
            if (auto r = copy_directstorage(options, exeDest.parent_path(), report); !r.ok()) return r;
    } else if (auto r = copy_game(p, files, gameDest); !r.ok()) {
        return r;
    } else if (auto w = write_text(gameDest / net::kDataHashFile,
                                   state_hash_hex(net::project_folder_data_hash(p.dir)));
               !w.ok()) {
        return w;
    }
    // Native plugins: their build folder (the library and the ones it needs) next to the executable, where the player
    // looks for them; inside a macOS app that is Contents/Frameworks.
    const stdfs::path libDest = platform == "macos" && !options.server
                                    ? exeDest.parent_path().parent_path() / "Frameworks"
                                    : exeDest.parent_path();
    std::vector<NamedManifest> manifests;
    for (const Project::Plugin& plugin : p.plugins) {
        stdfs::create_directories(os_path(libDest), ec);
        stdfs::copy(os_path(plugin.build), os_path(libDest),
                    stdfs::copy_options::recursive | stdfs::copy_options::overwrite_existing |
                        stdfs::copy_options::copy_symlinks,
                    ec);
        if (ec)
            return err("export: cannot copy the plugin '" + plugin.name + "' (" + generic(plugin.build) + ") to " +
                       generic(libDest) + ": " + ec.message());
        // plugin.json tells the export what the app needs (fa/tooling/plugin_manifest.h); the player never reads it.
        if (stdfs::exists(os_path(plugin.build / kPluginManifestFile), ec)) {
            stdfs::remove(os_path(libDest / kPluginManifestFile), ec);
            if (platform == "macos") {
                auto manifest = read_plugin_manifest(plugin.build);
                if (!manifest.ok())
                    return err("export: the manifest of the plugin '" + plugin.name + "': " + manifest.error().message,
                               manifest.error().hint);
                manifests.push_back({plugin.name, manifest.value()});
            }
        }
    }
    // Capabilities the plugins ask for (Game Center, iCloud): they go into the signature, which needs the developer's own
    // certificate and provisioning profile. The ad hoc signature below cannot carry them (macOS kills an app that claims a
    // restricted entitlement without a profile), so they are written next to the app for the developer's signing step.
    std::string entitlementsFile;
    Json entitlements = Json::object();
    if (!manifests.empty()) {
        auto merged = merge_plugin_manifests(manifests);
        if (!merged.ok()) return err("export: " + merged.error().message, merged.error().hint);
        entitlements = macos_entitlements(merged->entitlements, p, options.release);
        if (!entitlements.empty()) {
            entitlementsFile = slug + ".entitlements";
            if (auto r = write_text(outRoot / entitlementsFile, entitlements_plist(entitlements)); !r.ok()) return r;
        }
    }

    if (options.server) {
        if (auto r = write_text(outRoot / kServerMarkerFile, server_marker_text(p, exeName)); !r.ok()) return r;
        report.nextSteps = {
            "Run it: " + generic(outRoot / exeName) +
                " (no window: it prints the UDP port it listens on and the server's public key; Ctrl+C ends it)",
            "Copy the folder '" + generic(outRoot.filename()) +
                "' to the server's machine and open the UDP port in its firewall (docs/EXPORTING.md, \"A server of "
                "its own\")",
            "The players join with net.join(\"<address>:<port>\") from the game's client, exported without server"};
    } else if (platform == "macos") {
        stdfs::path app = stdfs::path(fs_safe_name(p.name) + ".app");
        report.nextSteps = {"Run it: open '" + generic(outRoot / app) + "'",
                            "To distribute outside your machine, sign it with your Developer ID and have Apple "
                            "notarize it, on a Mac: factoria call sign.macos "
                            "'{\"identity\":\"Developer ID Application: <you> "
                            "(TEAMID)\",\"keychainProfile\":\"<notarytool profile>\"}' signs the app and its plugin "
                            "libraries, notarizes it, staples the ticket and writes " +
                                slug +
                                "-macos.zip to share; add \"dryRun\":true to see the commands first "
                                "(docs/EXPORTING.md, \"Signing and notarizing for macOS\")",
                            "For the Mac App Store: sign.macos with \"distribution\":\"appStore\" sandboxes the app, "
                            "signs it for the store and writes " +
                                slug +
                                "-macos.pkg, which publish.appstore uploads (export.macos.buildNumber / "
                                "usesNonExemptEncryption / entitlements are the store's settings; "
                                "docs/EXPORTING.md, \"Mac App Store\")"};
        if (const NetworkPolicy network = project_network(p.dir);
            network.declared() || network.lan || !network.relay.empty())
            report.nextSteps.push_back(
                std::string("The Mac App Store sandbox cuts the network off unless the signature asks for it: ") +
                "sign.macos with \"distribution\":\"appStore\" adds com.apple.security.network.client" +
                (network.lan ? " and com.apple.security.network.server (factoria.json network.lan)"
                             : " (factoria.json network)"));
        if (!entitlementsFile.empty()) {
            std::vector<std::string> names;
            for (auto it = entitlements.begin(); it != entitlements.end(); ++it) names.push_back(it.key());
            report.nextSteps.push_back("The plugins ask for capabilities (" + join(names, ", ") +
                                       "), which only a signature with your Apple developer "
                                       "certificate and a provisioning profile can carry: until then the app runs and "
                                       "those services answer 'unavailable' with "
                                       "a hint. To turn them on: create a macOS provisioning profile for the App ID " +
                                       p.id +
                                       " with the same capabilities in the "
                                       "Apple Developer portal, replace TEAMID in " +
                                       entitlementsFile +
                                       " with your 10-character Team ID (or set export.ios.teamId "
                                       "in factoria.json and export again), and sign with sign.macos passing "
                                       "\"provisioningProfile\": the path of the profile file; "
                                       "it embeds the profile and applies " +
                                       entitlementsFile + " (docs/PLATFORM.md, section Apple)");
        }
    } else if (platform == "windows") {
        report.nextSteps = {"Run it: " + exeName + " (from " + generic(outRoot) + ")",
                            "Zip the folder '" + generic(outRoot.filename()) + "' to share it; keep " +
                                (options.release ? std::string(kPackFileName) : std::string("game/")) +
                                " next to the exe"};
        if (signatureRemoved)
            report.nextSteps.push_back(
                "The exe's digital signature was removed because the export wrote the game's icon, name, version or "
                "keys "
                "into it (the player of the FactorIA download is signed with FactorIA's certificate). "
                "Windows may show 'unknown publisher'; sign the exe with your own certificate to publish it: "
                "signtool sign /fd SHA256 /a /tr <timestamp server URL> /td SHA256 " +
                exeName);
    } else {
        if (!icon.empty())
            if (auto r = write_png_icon(generic(outRoot / (slug + ".png")), icon, 256); !r.ok()) return r;
        if (auto r = write_text(outRoot / (slug + ".desktop"), linux_desktop_file(p, slug, exeName, !icon.empty()));
            !r.ok())
            return r;
        report.nextSteps = {
            "Run it: " + generic(outRoot / exeName) +
                (players.size() > 1 ? " (the Vulkan player; where Vulkan cannot start it runs the GL player " +
                                          exeName + "-gl, which you can also run yourself)"
                                    : std::string()),
            "To add it to the application menu, run this in the folder where the game will live: sed -e "
            "\"s|^Exec=.*|Exec=$PWD/" +
                exeName + "|\" -e \"s|^Icon=.*|Icon=$PWD/" + slug + ".png|\" " + slug +
                ".desktop > ~/.local/share/applications/" + slug + ".desktop (" + slug +
                ".desktop names the game, "
                "its categories and its icon)",
            "Archive to share: tar czf " + outRoot.filename().string() + ".tar.gz -C " +
                generic(outRoot.parent_path()) + " " + outRoot.filename().string()};
    }
    if (options.release)
        report.nextSteps.push_back(
            std::string("The whole game is in ") + kPackFileName + " (" + std::to_string(files.size()) + " files" +
            (p.settings.scriptBytecode ? ", scripts compiled to bytecode" : ", scripts as source") + "), next to the " +
            (platform == "macos" ? "app's executable inside the .app" : "executable") +
            "; there is no game/ folder. Ship them together");
    if (!report.scriptMap.empty()) report.nextSteps.push_back(script_map_next_step(report));
    protection_next_steps(report, platform, protection->active(), report.nextSteps);
    // After the next steps above, which they join: the vendors' DLLs and license texts, their obligations.
    if (platform == "windows" && !options.server)  // upscalers and the like: a server draws nothing
        if (auto r = copy_vendor_sdks(options, p, exeDest.parent_path(), report); !r.ok()) return r;
    return {};
}

}  // namespace fa::export_detail
