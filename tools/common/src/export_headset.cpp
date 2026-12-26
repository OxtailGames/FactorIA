// The headsets of the Android export (export.android.headset, `factoria export --headset`): what each build adds to the
// manifest, the SDK levels it uses and what is checked before a build. Every value here is one that the OpenXR
// specification, Android's documentation or the maker's publishing pages state; where they say nothing for a headset,
// nothing is written for it.
#include <algorithm>
#include <cctype>
#include <string>
#include <string_view>

#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/services/network.h"

namespace fa::export_detail {

namespace {

std::string feature(std::string_view name, bool required, std::string_view version = {}) {
    std::string out = "<uses-feature android:name=\"" + std::string(name) + "\"";
    if (!version.empty()) out += " android:version=\"" + std::string(version) + "\"";
    return out + " android:required=\"" + (required ? "true" : "false") + "\" />";
}

std::string meta_data(std::string_view name, std::string_view value) {
    return "\n\n        <meta-data android:name=\"" + std::string(name) + "\" android:value=\"" + std::string(value) +
           "\" />";
}

std::string category(std::string_view name) {
    return "\n                <category android:name=\"" + std::string(name) + "\" />";
}

// How the OpenXR loader specification lets an app see the runtime broker and the runtime's services (Android 11+ hides
// other apps otherwise).
constexpr const char* kRuntimeQueries =
    "\n        <provider android:authorities=\"org.khronos.openxr.runtime_broker;"
    "org.khronos.openxr.system_runtime_broker\" />\n"
    "        <intent>\n"
    "            <action android:name=\"org.khronos.openxr.OpenXRRuntimeService\" />\n"
    "        </intent>\n"
    "        <intent>\n"
    "            <action android:name=\"org.khronos.openxr.OpenXRApiLayerService\" />\n"
    "        </intent>";

// Meta's published list of the permissions its store does not take (android.permission.<name>); every BIND_* too.
constexpr const char* kQuestProhibited[] = {"ACCEPT_HANDOVER",
                                            "ACCESS_BACKGROUND_LOCATION",
                                            "ACCESS_CHECKIN_PROPERTIES",
                                            "ACCESS_LOCATION_EXTRA_COMMANDS",
                                            "ACCESS_NOTIFICATION_POLICY",
                                            "ACCOUNT_MANAGER",
                                            "ACTIVITY_RECOGNITION",
                                            "ADD_VOICEMAIL",
                                            "ANSWER_PHONE_CALLS",
                                            "BLUETOOTH_PRIVILEGED",
                                            "BODY_SENSORS",
                                            "BROADCAST_PACKAGE_REMOVED",
                                            "BROADCAST_SMS",
                                            "BROADCAST_WAP_PUSH",
                                            "CALL_PHONE",
                                            "CALL_PRIVILEGED",
                                            "CAPTURE_AUDIO_OUTPUT",
                                            "CHANGE_COMPONENT_ENABLED_STATE",
                                            "CHANGE_CONFIGURATION",
                                            "CLEAR_APP_CACHE",
                                            "CONTROL_LOCATION_UPDATES",
                                            "DELETE_CACHE_FILES",
                                            "DELETE_PACKAGES",
                                            "DIAGNOSTIC",
                                            "DUMP",
                                            "FACTORY_TEST",
                                            "GET_ACCOUNTS",
                                            "GET_ACCOUNTS_PRIVILEGED",
                                            "INSTALL_LOCATION_PROVIDER",
                                            "INSTALL_PACKAGES",
                                            "INSTANT_APP_FOREGROUND_SERVICE",
                                            "LOADER_USAGE_STATS",
                                            "LOCATION_HARDWARE",
                                            "MANAGE_DOCUMENTS",
                                            "MANAGE_MEDIA",
                                            "MANAGE_ONGOING_CALLS",
                                            "MASTER_CLEAR",
                                            "MEDIA_CONTENT_CONTROL",
                                            "MODIFY_PHONE_STATE",
                                            "MOUNT_FORMAT_FILESYSTEMS",
                                            "MOUNT_UNMOUNT_FILESYSTEMS",
                                            "PACKAGE_USAGE_STATS",
                                            "PROCESS_OUTGOING_CALLS",
                                            "QUERY_ALL_PACKAGES",
                                            "READ_CALENDAR",
                                            "READ_CALL_LOG",
                                            "READ_CONTACTS",
                                            "READ_INPUT_STATE",
                                            "READ_LOGS",
                                            "READ_PHONE_NUMBERS",
                                            "READ_PHONE_STATE",
                                            "READ_PRECISE_PHONE_STATE",
                                            "READ_SMS",
                                            "READ_VOICEMAIL",
                                            "REBOOT",
                                            "RECEIVE_MMS",
                                            "RECEIVE_SMS",
                                            "RECEIVE_WAP_PUSH",
                                            "REQUEST_DELETE_PACKAGES",
                                            "REQUEST_INSTALL_PACKAGES",
                                            "SEND_RESPOND_VIA_MESSAGE",
                                            "SEND_SMS",
                                            "SET_ALWAYS_FINISH",
                                            "SET_ANIMATION_SCALE",
                                            "SET_DEBUG_APP",
                                            "SET_PROCESS_LIMIT",
                                            "SET_TIME",
                                            "SET_TIME_ZONE",
                                            "SIGNAL_PERSISTENT_PROCESSES",
                                            "SMS_FINANCIAL_TRANSACTIONS",
                                            "START_FOREGROUND_SERVICES_FROM_BACKGROUND",
                                            "START_VIEW_PERMISSION_USAGE",
                                            "STATUS_BAR",
                                            "SYSTEM_ALERT_WINDOW",
                                            "UNINSTALL_SHORTCUT",
                                            "UPDATE_DEVICE_STATS",
                                            "USB_CAMERA",
                                            "USE_ICC_AUTH_WITH_DEVICE_IDENTIFIER",
                                            "USE_SIP",
                                            "UWB_RANGING",
                                            "WRITE_APN_SETTINGS",
                                            "WRITE_CALENDAR",
                                            "WRITE_CALL_LOG",
                                            "WRITE_CONTACTS",
                                            "WRITE_GSERVICES",
                                            "WRITE_SECURE_SETTINGS",
                                            "WRITE_SETTINGS",
                                            "WRITE_VOICEMAIL"};

bool quest_prohibits(std::string_view permission) {
    constexpr std::string_view kPrefix = "android.permission.";
    if (permission.substr(0, kPrefix.size()) != kPrefix) return false;
    const std::string_view name = permission.substr(kPrefix.size());
    if (name.substr(0, 5) == "BIND_") return true;
    return std::any_of(std::begin(kQuestProhibited), std::end(kQuestProhibited),
                       [&](const char* p) { return name == p; });
}

// The images assets.json says to ship uncompressed: at most `limit` names, the count in `total`.
std::vector<std::string> uncompressed_textures(const Project& p, std::size_t limit, std::size_t& total) {
    std::vector<std::string> names;
    total = 0;
    std::ifstream file(os_path(p.dir / assets::kManifestFile), std::ios::binary);
    if (!file) return names;
    const Json manifest = Json::parse(file, nullptr, false);
    if (!manifest.is_object()) return names;  // the export itself says what is wrong with it
    const auto entries = manifest.find("assets");
    if (entries == manifest.end() || !entries->is_object()) return names;
    for (const auto& entry : entries->items()) {
        std::string lower = entry.key();
        for (char& c : lower) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        const auto ends = [&](std::string_view suffix) {
            return lower.size() >= suffix.size() &&
                   lower.compare(lower.size() - suffix.size(), suffix.size(), suffix) == 0;
        };
        if (!ends(".png") && !ends(".jpg") && !ends(".jpeg")) continue;
        const Json settings = assets::import_settings(manifest, entry.key());
        if (!settings.is_object() || settings.value("compression", Json()) != Json("none")) continue;
        if (++total <= limit) names.push_back(entry.key());
    }
    return names;
}

}  // namespace

Json project_json(const Project& p) {
    std::ifstream file(os_path(p.dir / "factoria.json"), std::ios::binary);
    return Json::parse(file, nullptr, false);
}

HeadsetManifest headset_manifest(const std::string& headset, const HeadsetUses& uses) {
    HeadsetManifest m;
    if (headset.empty()) return m;
    // OpenXR: the broker's permission, and the permission of the hand joints (XR_EXT_aosp_hand_tracking_permission).
    m.permissions = {"org.khronos.openxr.permission.OPENXR_SYSTEM",
                     "org.khronos.openxr.permission.ACCESS_DETAILED_HAND_DATA"};
    // Android takes an app to need a touch screen unless it says otherwise.
    m.features = {feature("android.hardware.touchscreen", false), feature("android.hardware.faketouch", false),
                  feature("org.khronos.openxr.detailed_hand_data", false)};
    m.queries = kRuntimeQueries;
    if (headset == "quest") {
        m.manifestAttributes = "\n    android:installLocation=\"auto\"";
        m.features.push_back(feature("android.hardware.vr.headtracking", true, "1"));
        m.features.push_back(feature("oculus.software.handtracking", false));  // controllers and hands
        // Passthrough (XROrigin.background, RealSurface): without it the headset shows black behind the game.
        m.features.push_back(feature("com.oculus.feature.PASSTHROUGH", false));
        m.permissions.push_back("com.oculus.permission.HAND_TRACKING");
        // Asked for while the game runs (game.xr.permission): the room's, and the anchors' granted at install.
        // The depth of the surroundings is behind the same permission as the room.
        if (uses.room || uses.depth) m.permissions.push_back("com.oculus.permission.USE_SCENE");
        if (uses.anchors) m.permissions.push_back("com.oculus.permission.USE_ANCHOR_API");
        if (uses.eyeGaze) {
            m.features.push_back(feature("oculus.software.eye_tracking", false));
            m.permissions.push_back("com.oculus.permission.EYE_TRACKING");
        }
        m.application = meta_data("com.oculus.supportedDevices", "quest2|questpro|quest3|quest3s|vrglasses");
        m.activityAttributes =
            "\n            android:excludeFromRecents=\"true\"\n            android:resizeableActivity=\"false\"";
        m.launchCategories = category("com.oculus.intent.category.VR");
    } else if (headset == "pico") {
        m.features.push_back(feature("android.hardware.vr.headtracking", false, "1"));
        m.application = meta_data("pvr.app.type", "vr");
    } else if (headset == "androidxr") {
        // 0x00010000: OpenXR 1.0, the oldest version the engine runs on.
        m.features.push_back(feature("android.software.xr.api.openxr", true, "0x00010000"));
        m.features.push_back(feature("android.hardware.xr.input.controller", false));
        m.features.push_back(feature("android.hardware.xr.input.hand_tracking", false));
        m.permissions.push_back("android.permission.HAND_TRACKING");
        if (uses.room || uses.anchors) m.permissions.push_back("android.permission.SCENE_UNDERSTANDING_COARSE");
        if (uses.eyeGaze) {
            m.features.push_back(feature("android.hardware.xr.input.eye_tracking", false));
            m.permissions.push_back("android.permission.EYE_TRACKING_FINE");
        }
        m.application =
            "\n\n        <property android:name=\"android.window.PROPERTY_XR_ACTIVITY_START_MODE\"\n"
            "            android:value=\"XR_ACTIVITY_START_MODE_FULL_SPACE_UNMANAGED\" />\n"
            "        <uses-native-library android:name=\"libopenxr.google.so\" android:required=\"false\" />";
        m.launchCategories = category("org.khronos.openxr.intent.category.IMMERSIVE_HMD");
    }
    return m;
}

HeadsetSdk headset_sdk(const std::string& headset, const AndroidExportSettings& s, const Json& game) {
    HeadsetSdk sdk{s.minSdk, s.targetSdk};
    if (headset != "quest") return sdk;
    const auto written = [&](const char* pointer) {
        const Json::json_pointer at(pointer);
        return game.is_object() && game.contains(at) && !game.at(at).is_null();
    };
    const bool minWritten = written("/export/android/minSdk");
    // A written minSdk above the shop's level raises the target with it: an app cannot target less than it needs.
    if (!written("/export/android/targetSdk")) sdk.targetSdk = std::max(34, minWritten ? s.minSdk : 0);
    if (!minWritten) sdk.minSdk = std::min(32, sdk.targetSdk);
    return sdk;
}

void check_headset(const AndroidPlan& a, const Project& p, std::vector<std::string>& warnings) {
    const AndroidExportSettings& s = p.settings.android;
    const Json game = project_json(p);
    const auto value = [&](const char* pointer) {
        return game.is_object() ? game.value(Json::json_pointer(pointer), Json()) : Json();
    };

    if (const Json start = value("/xr/start"); start != Json("auto") && start != Json("required"))
        warnings.push_back("factoria.json#/xr/start: this build is for a headset and the game starts none by itself. "
                           "Set \"xr\": {\"start\": \"auto\"}, unless a script calls xr.start().");
    if (a.headset == "quest") {
        if (a.targetSdk != s.targetSdk || a.minSdk != s.minSdk)
            warnings.push_back("This Quest build uses targetSdk " + std::to_string(a.targetSdk) + " and minSdk " +
                               std::to_string(a.minSdk) +
                               ", what Meta's store asks, in place of the engine's defaults. Write "
                               "export.android.targetSdk and minSdk to choose them.");
        if (a.targetSdk != 34 && !value("/export/android/targetSdk").is_null())
            warnings.push_back("factoria.json#/export/android/targetSdk: Meta's store takes immersive apps with "
                               "targetSdk 34, and this one has " +
                               std::to_string(a.targetSdk) + ". Set it to 34, or remove the key.");
        if (a.minSdk < 29 || a.minSdk > 34)
            warnings.push_back("factoria.json#/export/android/minSdk: Meta's store takes a minSdk from 29 to 34, and "
                               "this one has " +
                               std::to_string(a.minSdk) + ". Set it to 32, or remove the key.");
        for (std::size_t i = 0; i < s.permissions.size(); ++i)
            if (quest_prohibits(s.permissions[i]))
                warnings.push_back("factoria.json#/export/android/permissions/" + std::to_string(i) +
                                   ": Meta's store does not take " + s.permissions[i] + ". Remove it.");
        if (a.format == "aab")
            warnings.push_back("Meta's store takes an APK, not an Android App Bundle: export with --format apk.");
    } else if (a.headset == "pico" && value("/xr/eyeGaze") == Json(true)) {
        warnings.push_back("factoria.json#/xr/eyeGaze: this export writes no eye-tracking entry in a Pico app's "
                           "manifest, so the headset may give no gaze. Test it on the headset, and leave the game "
                           "playable without it.");
    } else if (a.headset == "androidxr" && a.targetSdk < 34) {
        warnings.push_back("factoria.json#/export/android/targetSdk: Google Play asks Android XR apps for targetSdk 34 "
                           "or higher, and this one has " +
                           std::to_string(a.targetSdk) + ". Raise it, or remove the key.");
    }

    const std::string internet = "android.permission.INTERNET";
    if (const auto at = std::find(s.permissions.begin(), s.permissions.end(), internet);
        !a.live && at != s.permissions.end()) {
        const NetworkParse network =
            parse_network(game.is_object() && game.contains(kNetworkKey) ? game[kNetworkKey] : Json());
        if (network.ok() && network.policy.hosts.empty())
            warnings.push_back("factoria.json#/export/android/permissions/" +
                               std::to_string(at - s.permissions.begin()) +
                               ": the app asks for INTERNET and factoria.json declares no network host. A headset shop "
                               "asks for the permissions the app uses only: remove it if the game never goes online.");
    }

    std::size_t uncompressed = 0;
    const std::vector<std::string> names = uncompressed_textures(p, 5, uncompressed);
    if (uncompressed > 0) {
        std::string list;
        for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
        if (uncompressed > names.size()) list += " and " + std::to_string(uncompressed - names.size()) + " more";
        warnings.push_back("assets.json: " + std::to_string(uncompressed) +
                           " texture(s) ship uncompressed (import "
                           "setting compression \"none\": " +
                           list +
                           "). A headset's GPU samples them as ASTC only when the export compresses them: set "
                           "\"auto\" or \"uastc\".");
    }

    // The settings for these GPUs are proposed, never written: the game's author decides (docs/XR.md).
    if (value("/xr/msaa").is_null())
        warnings.push_back("factoria.json#/xr/msaa: not set, so a headset's edges are not smoothed. Proposed for a "
                           "headset: \"xr\": {\"msaa\": 4, \"cpuLevel\": \"sustainedHigh\", \"gpuLevel\": "
                           "\"sustainedHigh\"}, post effects off, and \"renderScale\" under 1 if frames are late. The "
                           "export changes none of them; write \"msaa\": 1 to keep it off.");
}

}  // namespace fa::export_detail
