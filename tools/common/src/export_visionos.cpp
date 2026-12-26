// Apple Vision Pro export (docs/EXPORTING.md, "Apple Vision Pro"): the game plus build_visionos.sh, which configures the
// Xcode project from the engine source with CMake. There are no prebuilt players for visionOS. What the app shares with
// the iOS one (the game folder or pack, the privacy manifest, signing) is the iOS export's (export_ios.cpp).
#include <cctype>
#include <filesystem>

#include "export_internal.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/project.h"
#include "fa/services/network.h"
#include "fa/tooling/icons.h"
#include "fa/tooling/ios_privacy.h"
#include "fa/tooling/plugin_manifest.h"
#include "fa/tooling/setup.h"

namespace fa::export_detail {

namespace {

constexpr const char* kVisionosPackFile = "game.pak";
constexpr const char* kVisionosPlayerSlotFile = "player_slot.bin";
constexpr const char* kVisionosPrivacyManifestFile = "PrivacyInfo.xcprivacy";
constexpr const char* kVisionosEntitlementsFile = "factoria_player.entitlements";
constexpr const char* kVisionosInfoPlistExtraFile = "InfoPlistExtra.xml";

// What of the game the app cannot have, one warning each. factoria.json is read again as it is: these sections belong to
// the plugins and the services, not to the export's settings.
void warn_left_out(const Project& p, const ProjectSettings& settings, ExportReport& report) {
    for (const PluginSettings& plugin : settings.plugins) {
        bool phones = false;
        for (const std::string& platform : settings.plugin_platforms(plugin)) phones = phones || platform == "ios";
        if (phones)
            report.warnings.push_back("plugin '" + plugin.name +
                                      "' is left out: native plugins are not built for visionOS, so scripts that call "
                                      "it find it unavailable");
    }
    auto file = load_json_file(fs::path_to_utf8(p.dir / "factoria.json"));
    if (!file.ok() || !file->is_object()) return;
    auto platform = file->find("platform");
    if (platform == file->end() || !platform->is_object()) return;
    if (platform->contains("ads"))
        report.warnings.push_back("factoria.json#/platform/ads: no ads are shown on visionOS");
    if (auto products = platform->find("products"); products != platform->end() && !products->empty())
        report.warnings.push_back("factoria.json#/platform/products: purchases are not available on visionOS (the "
                                  "store plugin is built for iOS only)");
}

// The sentences of the system's permission sheets, for what of the headset the game uses and nothing else. visionOS ends
// an app that asks without its text, so the player asks only for what carries one (senses_visionos.mm).
void add_headset_usage(const Project& p, const ProjectSettings::XrSettings& xr, const VisionosExportSettings& settings,
                       const std::vector<std::string>& files, Json& plist) {
    // The joints are read for hands as controllers, for a XRHand (in a scene, or added by a script) and for a script
    // that asks for them (game.xr.hand). With the text the player is asked when a session starts; without it there are no joints.
    bool hands = xr.handsAsControllers;
    for (const std::string& file : files) {
        if (hands) break;
        const bool script = file.ends_with(".js") || file.ends_with(".ts");
        if (!script && !file.ends_with(".json")) continue;
        auto text = fs::read_text(fs::path_to_utf8(p.dir / fs::path_from_utf8(file)));
        if (!text.ok()) continue;
        hands = script ? text->find("XRHand") != std::string::npos || text->find("xr.hand(") != std::string::npos
                       : text->find("\"XRHand\"") != std::string::npos;
    }
    const auto say = [&plist](const char* key, const std::string& own, const char* standard) {
        plist[key] = own.empty() ? std::string(standard) : own;
    };
    if (hands)
        say("NSHandsTrackingUsageDescription", settings.handsPurpose,
            "Shows your hands in the game and lets you play with them.");
    if (xr.room || xr.anchors || xr.light)
        say("NSWorldSensingUsageDescription", settings.roomPurpose,
            xr.room      ? "Reads the walls and furniture of your room so the game can use them."
            : xr.anchors ? "Keeps things of the game where you put them in your room."
                         : "Reads the light of your room so the game is lit like it.");
    // Spatial controllers, asked for only once one is connected.
    say("NSAccessoryTrackingUsageDescription", settings.controllersPurpose,
        "Follows your spatial controllers so you can play with them.");
    plist["GCSupportedGameControllers"] = Json::array(
        {Json::object({{"ProfileName", "ExtendedGamepad"}}), Json::object({{"ProfileName", "SpatialGamepad"}})});
}

std::string build_script(const Project& p, const ExportOptions& o, const MobileSetup& setup, const std::string& options,
                         const std::string& team, const ExportReport& report) {
    const std::string cmake = host_platform() == "macos" ? find_cmake() : std::string();
    std::string s = "#!/usr/bin/env bash\n";
    s += "# Generated by `factoria export --platform visionos` for \"" + replace_all(p.name, "\n", " ") +
         "\" (mode: " + report.mode + ").\n";
    s += "# Configures the Xcode project from the engine source with the game bundled.\n";
    s += "#   ./build_visionos.sh                    Xcode project for an Apple Vision Pro, then opens it\n";
    s += "#   ./build_visionos.sh --simulator        same for the visionOS Simulator\n";
    s += std::string("#   ./build_visionos.sh --build            also compile (") + (o.release ? "Release" : "Debug") +
         "). A device build needs a team (FA_IOS_DEVELOPMENT_TEAM" +
         (team.empty() ? std::string() : ", default " + team + " from export.ios.teamId of factoria.json") + ")\n";
    s += "#   ./build_visionos.sh [--simulator] --run   build, install and start the game, its console here\n";
    s += "#   ./build_visionos.sh --build -- <args>  everything after -- goes to xcodebuild\n";
    s += "# Needs macOS, Xcode with the visionOS platform (Xcode > Settings > Components) and CMake 3.28+.\n";
    s += "set -euo pipefail\n";
    s += "HERE=\"$(cd \"$(dirname \"${BASH_SOURCE[0]}\")\" && pwd)\"\n";
    s += "CMAKE=\"${FACTORIA_CMAKE:-}\"\n";
    s += "if [ -z \"$CMAKE\" ]; then\n  for c in " + (cmake.empty() ? std::string() : sh_quote(cmake) + " ") +
         "cmake; do if command -v \"$c\" >/dev/null 2>&1; then CMAKE=\"$c\"; break; fi; done\nfi\n";
    s += "[ -n \"$CMAKE\" ] || { echo \"CMake 3.28+ not found: run \\`factoria setup cmake\\` (or install CMake), or "
         "set FACTORIA_CMAKE\" >&2; exit 1; }\n";
    s += "CMAKE_FOUND=\"$(\"$CMAKE\" --version | sed -n '1s/[^0-9]*\\([0-9]*\\.[0-9]*\\).*/\\1/p')\"\n";
    s +=
        "[ \"${CMAKE_FOUND%%.*}\" -gt 3 ] || { [ \"${CMAKE_FOUND%%.*}\" -eq 3 ] && [ \"${CMAKE_FOUND#*.}\" -ge 28 ]; } "
        "|| { echo \"$CMAKE is CMake $CMAKE_FOUND and visionOS needs 3.28 or newer: update it (\\`factoria setup cmake "
        "--force\\` installs a recent one), or set FACTORIA_CMAKE to a newer one\" >&2; exit 1; }\n";
    s += "ENGINE_DIR=\"${FACTORIA_ENGINE_DIR:-" + generic(setup.engine) + "}\"\n";
    s += "SYSROOT=xros\nBUILD=0\nRUN=0\nXCODE_ARGS=()\n";
    s += "while [ $# -gt 0 ]; do\n  case \"$1\" in\n    --simulator) SYSROOT=xrsimulator ;;\n    --build) BUILD=1 ;;\n"
         "    --run) BUILD=1; RUN=1 ;;\n    --) shift; XCODE_ARGS=(\"$@\"); break ;;\n"
         "    *) echo \"unknown option: $1 (options: --simulator, --build, --run, -- <xcodebuild arguments>)\" >&2; "
         "exit 2 ;;\n  esac\n  shift\ndone\n";
    s += "[ -f \"$ENGINE_DIR/CMakeLists.txt\" ] || { echo \"engine not found at $ENGINE_DIR: set FACTORIA_ENGINE_DIR\" "
         ">&2; exit 1; }\n";
    s += "xcrun --sdk \"$SYSROOT\" --show-sdk-path >/dev/null 2>&1 || { echo \"this Xcode has no $SYSROOT SDK: add the "
         "visionOS platform in Xcode > Settings > Components\" >&2; exit 1; }\n";
    s += "\"$CMAKE\" -S \"$ENGINE_DIR\" -B \"$HERE/build\" -G Xcode \\\n"
         "  -DCMAKE_SYSTEM_NAME=visionOS -DCMAKE_OSX_DEPLOYMENT_TARGET=2.0 -DCMAKE_OSX_SYSROOT=\"$SYSROOT\" \\\n"
         "  -DCMAKE_OSX_ARCHITECTURES=arm64 -DFA_BUILD_TOOLS=OFF -DFA_BUILD_TESTS=OFF \\\n" +
         options + "  -DFA_IOS_DEVELOPMENT_TEAM=\"${FA_IOS_DEVELOPMENT_TEAM:-" + team + "}\"\n";
    std::string build = R"SH(if [ "$BUILD" = 0 ]; then
  echo "Open $HERE/build/FactorIA.xcodeproj, pick the 'factoria_player' scheme, set Signing & Capabilities > Team, press Run."
  open "$HERE/build/FactorIA.xcodeproj" 2>/dev/null || true
  exit 0
fi
CONFIG=@CONFIG@
BUNDLE_ID=@BUNDLE_ID@
# The connected Apple Vision Pro (FA_VISIONOS_DEVICE=<udid> picks one).
device_udid() {
  if [ -n "${FA_VISIONOS_DEVICE:-}" ]; then echo "$FA_VISIONOS_DEVICE"; return; fi
  local list; list="$(mktemp)"
  if xcrun devicectl list devices --json-output "$list" >/dev/null 2>&1; then
    python3 -c 'import json, sys
for d in json.load(open(sys.argv[1]))["result"]["devices"]:
    hw, conn = d.get("hardwareProperties", {}), d.get("connectionProperties", {})
    if hw.get("reality") == "physical" and hw.get("platform") in ("visionOS", "xrOS") and conn.get("tunnelState") == "connected":
        print(hw["udid"]); break' "$list"
  fi
  rm -f "$list"
}
# A booted Apple Vision Pro simulator, else the first one of the newest visionOS runtime.
simulator_udid() {
  xcrun simctl list devices available -j | python3 -c 'import json, sys
data = json.load(sys.stdin)["devices"]
def version(key): return [int(p) for p in key.rsplit(".", 1)[-1].split("-")[1:] if p.isdigit()]
runtimes = sorted((k for k in data if ".xrOS-" in k or ".visionOS-" in k), key=version, reverse=True)
devices = [d for k in runtimes for d in data[k] if d.get("isAvailable", True)]
pick = [d for d in devices if d["state"] == "Booted"] or devices
print(pick[0]["udid"] if pick else "")'
}
if [ "$SYSROOT" = xrsimulator ]; then
  # Simulator apps need no team: build unsigned, then sign ad hoc as Xcode does for the simulator.
  "$CMAKE" --build "$HERE/build" --config "$CONFIG" --target factoria_player -- -sdk xrsimulator CODE_SIGNING_ALLOWED=NO \
    ${XCODE_ARGS[@]+"${XCODE_ARGS[@]}"}
else
  DEVICE="$(device_udid)"
  if [ -n "$DEVICE" ]; then
    DESTINATION="id=$DEVICE"
  else
    DESTINATION="generic/platform=visionOS"
    echo "note: no Apple Vision Pro connected: building for any device. A team's first build needs the device paired" >&2
    echo "      and in Developer Mode (Settings > Privacy & Security), so Xcode can register it." >&2
  fi
  xcodebuild -project "$HERE/build/FactorIA.xcodeproj" -scheme factoria_player -configuration "$CONFIG" \
    -destination "$DESTINATION" -allowProvisioningUpdates -allowProvisioningDeviceRegistration build \
    ${XCODE_ARGS[@]+"${XCODE_ARGS[@]}"}
fi
APP="$(find "$HERE/build" -maxdepth 4 -type d -path "*/$CONFIG-$SYSROOT/factoria_player.app" | head -n 1)"
[ -n "$APP" ] || { echo "error: the build left no factoria_player.app for $SYSROOT under $HERE/build" >&2; exit 1; }
echo "Built $APP"
[ "$RUN" = 1 ] || exit 0
if [ "$SYSROOT" = xrsimulator ]; then
  codesign --force --sign - --timestamp=none "$APP"
  SIM="$(simulator_udid)"
  [ -n "$SIM" ] || { echo "error: no visionOS simulator; add one in Xcode (Settings > Components)" >&2; exit 1; }
  xcrun simctl boot "$SIM" 2>/dev/null || true
  open -a Simulator 2>/dev/null || true
  xcrun simctl bootstatus "$SIM" -b >/dev/null
  xcrun simctl install "$SIM" "$APP"
  echo "Starting $BUNDLE_ID in the simulator; its console follows (Ctrl+C ends the game)."
  exec xcrun simctl launch --terminate-running-process --console-pty "$SIM" "$BUNDLE_ID"
fi
[ -n "$DEVICE" ] || { echo "error: connect an Apple Vision Pro (paired, Developer Mode on) to run the game on it" >&2; exit 1; }
xcrun devicectl device install app --device "$DEVICE" "$APP"
echo "Starting $BUNDLE_ID on the device; its console follows (Ctrl+C ends the game)."
exec xcrun devicectl device process launch --console --terminate-existing --device "$DEVICE" "$BUNDLE_ID"
)SH";
    build = replace_all(build, "@CONFIG@", o.release ? "Release" : "Debug");
    build = replace_all(build, "@BUNDLE_ID@", sh_quote(p.id));
    return s + build;
}

}  // namespace

Result<void> export_visionos(const ExportOptions& o, const Project& p, const MobileSetup& setup,
                             const stdfs::path& outRoot, const std::vector<std::string>& files, const Image& icon,
                             ExportReport& report) {
    auto settings = load_project(fs::path_to_utf8(p.dir));
    if (!settings.ok()) return settings.error();
    auto protection = prepare_protection(o, p, report);
    if (!protection.ok()) return protection.error();
    const bool protectedPack = protection->active();
    if (protectedPack) {
        const std::string slug = slugify(p.name, '-').empty() ? "game" : slugify(p.name, '-');
        if (auto r =
                pack_project(p, files, outRoot / kVisionosPackFile,
                             outRoot.parent_path() / (slug + "-visionos.scriptmap.json"), report, &protection.value());
            !r.ok())
            return r;
        auto slot = ios_player_slot_blob(*protection);
        if (!slot.ok()) return slot.error();
        if (auto r = write_text(outRoot / kVisionosPlayerSlotFile,
                                std::string(reinterpret_cast<const char*>(slot->data()), slot->size()));
            !r.ok())
            return r;
    } else {
        if (auto r = copy_game(p, files, outRoot / "game"); !r.ok()) return r;
        if (auto w = write_data_hash(p, outRoot / "game"); !w.ok()) return w;
    }
    warn_left_out(p, *settings, report);

    const ProjectSettings::XrSettings& xr = settings->xr;
    const bool immersive = xr.start != "off";
    const NetworkPolicy lan = project_network(p.dir);
    Json plist = Json::object();
    if (lan.lan) plist["NSLocalNetworkUsageDescription"] = local_network_reason(lan);
    if (immersive) add_headset_usage(p, xr, p.settings.visionos, files, plist);
    if (!plist.empty())
        if (auto r = write_text(outRoot / kVisionosInfoPlistExtraFile, info_plist_entries(plist)); !r.ok()) return r;
    const bool multicast = lan.lan && lan.lanIosMulticast;
    if (multicast) {
        Json entitlements = Json::object({{"com.apple.developer.networking.multicast", true}});
        if (auto r = write_text(outRoot / kVisionosEntitlementsFile, entitlements_plist(entitlements)); !r.ok())
            return r;
        report.nextSteps.push_back(
            "Finding players on the local network (network.lan) needs Apple's multicast entitlement: ask for it for "
            "this App ID in the developer account before a device build, or set network.lanIosMulticast to false.");
    }

    const IosExportSettings& ios = p.settings.ios;
    const bool hasIcon = !icon.empty();
    if (hasIcon)
        if (auto r =
                write_visionos_app_icon(outRoot / "Assets.xcassets", icon, icon_color_from_hex(ios.iconBackground));
            !r.ok())
            return r;
    if (auto r =
            write_text(outRoot / kVisionosPrivacyManifestFile, ios_privacy_manifest(app_privacy_settings(p, report)));
        !r.ok())
        return r;

    const std::string immersion = p.settings.visionos.immersion;
    if (immersive) {
        if (xr.eyeGaze)
            report.warnings.push_back(
                "factoria.json#/xr/eyeGaze: visionOS does not tell where the eyes look, only a ray while the fingers "
                "are pinched, so there is no gaze and no hover before the press (docs/XR.md)");
        if (xr.depth)
            report.warnings.push_back(
                "factoria.json#/xr/depth: the depth of the surroundings is not measured on visionOS, and how the "
                "player's hands show over the picture is the system's. For walls and furniture use RealSurface with "
                "xr.room (docs/XR_MIXED_REALITY.md)");
    } else if (immersion == "mixed") {
        report.warnings.push_back(
            "factoria.json#/export/visionos/immersion applies to a game for the headset: xr.start "
            "is \"off\", so the app opens a window");
    }

    std::string team;
    for (char c : ios.teamId)
        if (std::isalnum(static_cast<unsigned char>(c))) team += c;
    const std::string buildNumber =
        safe_version_name(p.settings.ios_build_number().empty() ? p.version : p.settings.ios_build_number());
    std::string options;
    const auto option = [&](const std::string& text) { options += "  " + text + " \\\n"; };
    if (protectedPack) {
        option(std::string("-DFA_GAME_PACK=\"$HERE/") + kVisionosPackFile + "\" -DFA_GAME_PLAYER_SLOT=\"$HERE/" +
               kVisionosPlayerSlotFile + "\"");
    } else {
        option("-DFA_GAME_PROJECT_DIR=\"$HERE/game\"");
    }
    option("-DFA_GAME_BUNDLE_ID=" + sh_quote(p.id));
    option("-DFA_GAME_NAME=" + sh_quote(p.name));
    option("-DFA_GAME_VERSION=" + sh_quote(safe_version_name(p.version)));
    option("-DFA_GAME_BUILD=" + sh_quote(buildNumber));
    option(std::string("-DFA_GAME_IMMERSIVE=") + (immersive ? "ON" : "OFF"));
    option("-DFA_GAME_IMMERSION=" + sh_quote(immersion));
    option(std::string("-DFA_GAME_FOVEATION=") + (xr.foveation != "off" ? "ON" : "OFF"));
    if (hasIcon) option("-DFA_GAME_ASSET_CATALOG=\"$HERE/Assets.xcassets\"");
    option(std::string("-DFA_GAME_PRIVACY_MANIFEST=\"$HERE/") + kVisionosPrivacyManifestFile + "\"");
    if (ios.usesNonExemptEncryption) option("-DFA_GAME_NON_EXEMPT_ENCRYPTION=ON");
    if (!plist.empty()) option(std::string("-DFA_GAME_INFO_PLIST_EXTRA=\"$HERE/") + kVisionosInfoPlistExtraFile + "\"");
    if (multicast) option(std::string("-DFA_GAME_ENTITLEMENTS=\"$HERE/") + kVisionosEntitlementsFile + "\"");
    if (auto r = write_text(outRoot / "build_visionos.sh", build_script(p, o, setup, options, team, report), true);
        !r.ok())
        return r;

    report.nextSteps.insert(
        report.nextSteps.begin(),
        {"On a Mac with Xcode (and its visionOS platform) and CMake 3.28+, open this folder: cd '" + generic(outRoot) +
             "'",
         "./build_visionos.sh --simulator --run   builds the game and starts it in the visionOS Simulator",
         "On an Apple Vision Pro (paired, Developer Mode on): " +
             std::string(team.empty() ? "FA_IOS_DEVELOPMENT_TEAM=<TEAMID> ./build_visionos.sh --run (or set "
                                        "export.ios.teamId in factoria.json)"
                                      : "./build_visionos.sh --run"),
         std::string(immersive ? "The app opens an immersive space (" + immersion + ", xr.start " + xr.start + ")"
                               : std::string("The app opens a window (xr.start is \"off\")")) +
             ". The engine is compiled from " + generic(setup.engine) + "; build number " + buildNumber +
             (hasIcon ? ", layered app icon from Assets.xcassets" : ", no app icon (set `icon` in factoria.json)") +
             ". The visionOS player is new: it has been compiled and linked, never run on a device or in the "
             "simulator (docs/EXPORTING.md, \"Apple Vision Pro\")"});
    if (protectedPack) {
        if (!report.scriptMap.empty()) report.nextSteps.push_back(script_map_next_step(report));
        protection_next_steps(report, "ios", false, report.nextSteps);
    }
    return {};
}

}  // namespace fa::export_detail
