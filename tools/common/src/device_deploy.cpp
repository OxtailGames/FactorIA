// devices.deploy and the attached devices of devices.list (fa/tooling/device_deploy.h).
#include "fa/tooling/device_deploy.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <condition_variable>
#include <cstdlib>
#include <filesystem>
#include <mutex>
#include <optional>
#include <thread>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/private_file.h"
#include "fa/core/process.h"
#include "fa/core/strings.h"
#include "fa/live/pairing.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/live_host.h"

namespace fa {
namespace {

namespace stdfs = std::filesystem;

constexpr const char* kActivity = "android.app.NativeActivity";  // platforms/android: the launcher activity
#if defined(__aarch64__) || defined(_M_ARM64)
constexpr const char* kHostArch = "arm64";  // as Xcode names it
#else
constexpr const char* kHostArch = "x86_64";
#endif

struct Attached {
    std::string id, name, platform, kind, state;
};

std::string env_value(const char* name) {
    const char* v = std::getenv(name);
    return v ? std::string(v) : std::string();
}

// UTF-8 form of a path kept as a native narrow string (the export's report, the project folder).
std::string utf8_of(const std::string& native) { return fs::path_to_utf8(stdfs::path(native)); }

// The end of what a program printed: where its error is.
std::string said(const ProcessResult& r) {
    std::string t = r.stderrText + r.stdoutText;
    while (!t.empty() && std::isspace(static_cast<unsigned char>(t.back()))) t.pop_back();
    if (t.size() > 600) t = "..." + t.substr(t.size() - 600);
    return t.empty() ? "it printed nothing (exit code " + std::to_string(r.exitCode) + ")" : t;
}

// What a failed build says: its first error lines (a compiler or linker stops mid-log, and the log ends with the
// list of failed commands), or the end of the output when it printed none.
std::string build_said(const ProcessResult& r) {
    const std::string t = r.stdoutText + "\n" + r.stderrText;
    std::vector<std::string> lines;
    std::size_t size = 0;
    for (std::size_t at = 0; at < t.size() && lines.size() < 5 && size < 1200;) {
        std::size_t end = t.find('\n', at);
        if (end == std::string::npos) end = t.size();
        const std::string_view line = std::string_view(t).substr(at, end - at);
        at = end + 1;
        if (line.find("error:") == std::string_view::npos && line.find("Undefined symbols") == std::string_view::npos)
            continue;
        std::string kept(line.substr(0, 300));
        if (std::find(lines.begin(), lines.end(), kept) != lines.end()) continue;  // one per architecture
        size += kept.size();
        lines.push_back(std::move(kept));
    }
    return lines.empty() ? said(r) : join(lines, "\n");
}

Result<ProcessResult> run(ProcessOptions po, double seconds, const CancelFlag* cancel) {
    const std::string program = po.argv.empty() ? std::string() : po.argv[0];
    po.timeoutSeconds = seconds;
    po.cancel = cancel;
    auto r = run_process(po);
    if (!r.ok())
        return make_error("deploy: cannot run '" + program + "': " + r.error().message,
                          "check that it is installed; FACTORIA_ADB and FACTORIA_XCRUN name another program");
    if (r->cancelled) return make_error("deploy: cancelled");
    if (r->timedOut)
        return make_error("deploy: '" + program + "' did not answer in " + std::to_string(static_cast<int>(seconds)) +
                              " s",
                          "check the device (unlocked, cable, \"Allow\" dialogs) and try again");
    return r;
}

// Every adb call leaves alone the server adb may start: it holds the `adb reverse` rules.
Result<ProcessResult> adb_run(const std::string& adb, std::vector<std::string> args, double seconds,
                              const CancelFlag* cancel, const std::string& stdinText = {}) {
    ProcessOptions po;
    po.argv = {adb};
    po.argv.insert(po.argv.end(), args.begin(), args.end());
    po.stdinText = stdinText;
    po.keepDescendants = true;
    return run(std::move(po), seconds, cancel);
}

Result<ProcessResult> xcrun_run(const std::string& xcrun, std::vector<std::string> args, double seconds,
                                const CancelFlag* cancel) {
    ProcessOptions po;
    po.argv = {xcrun};
    po.argv.insert(po.argv.end(), args.begin(), args.end());
    return run(std::move(po), seconds, cancel);
}

std::string find_adb(const std::string& given, const AndroidToolchainSearch* androidSearch) {
    if (!given.empty()) return given;
    if (std::string e = env_value("FACTORIA_ADB"); !e.empty()) return utf8_of(e);
    const AndroidToolchainSearch search = androidSearch ? *androidSearch : default_android_toolchain_search();
    const ExportEnvLookup env = search.env ? search.env : system_export_env();
    MachineExportConfig config;
    if (auto machine = load_machine_export_config(machine_export_config_path(env)); machine.ok())
        config = std::move(machine.value());
    const AndroidToolchain toolchain = find_android_toolchain(config, search);
    if (!toolchain.sdk.empty()) {
#if defined(_WIN32)
        const char* exe = "adb.exe";
#else
        const char* exe = "adb";
#endif
        const stdfs::path adb = stdfs::path(toolchain.sdk) / "platform-tools" / exe;
        std::error_code ec;
        if (stdfs::is_regular_file(adb, ec)) return fs::path_to_utf8(adb);
    }
    return which("adb");
}

std::string find_xcrun(const std::string& given, [[maybe_unused]] const CancelFlag* cancel) {
    if (!given.empty()) return given;
    if (std::string e = env_value("FACTORIA_XCRUN"); !e.empty()) return utf8_of(e);
    std::string found = which("xcrun");
#if defined(__APPLE__)
    // /usr/bin/xcrun exists without any developer tools, and running it then opens an install dialog: ask first.
    if (!found.empty()) {
        ProcessOptions po;
        po.argv = {"xcode-select", "-p"};
        auto r = run(std::move(po), 10, cancel);
        if (!r.ok() || r->exitCode != 0) return {};
    }
#endif
    return found;
}

void list_android(const std::string& adb, const CancelFlag* cancel, std::vector<Attached>& out,
                  std::vector<std::string>& problems) {
    if (adb.empty()) return;
    auto r = adb_run(adb, {"devices", "-l"}, 30, cancel);
    if (!r.ok() || r->exitCode != 0) {
        problems.push_back("adb devices: " + (r.ok() ? said(*r) : r.error().message));
        return;
    }
    bool listing = false;
    for (const std::string& line : split(r->stdoutText, '\n')) {
        if (line.rfind("List of devices", 0) == 0) {
            listing = true;
            continue;
        }
        std::string spaced = line;
        std::replace(spaced.begin(), spaced.end(), '\t', ' ');
        std::vector<std::string> words;
        for (const std::string& w : split(spaced, ' '))
            if (!trim(w).empty()) words.emplace_back(trim(w));
        if (!listing || words.size() < 2) continue;
        Attached a;
        a.id = words[0];
        a.name = a.id;
        a.platform = "android";
        a.kind = a.id.rfind("emulator-", 0) == 0 ? "emulator" : "device";
        a.state = words[1] == "device" ? "ready" : words[1] == "unauthorized" ? "unauthorized" : "offline";
        for (const std::string& w : words)
            if (w.rfind("model:", 0) == 0) a.name = w.substr(6);
        out.push_back(std::move(a));
    }
}

// A query of xcrun that a Mac with only the command line tools cannot answer: nothing to report.
bool no_xcode(const ProcessResult& r) { return r.stderrText.find("unable to find utility") != std::string::npos; }

std::string string_at(const Json& object, const char* key) {
    if (!object.is_object()) return {};
    auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

const Json& object_at(const Json& object, const char* key) {
    static const Json empty = Json::object();
    if (!object.is_object()) return empty;
    auto it = object.find(key);
    return it != object.end() ? *it : empty;
}

void list_ios(const std::string& xcrun, const CancelFlag* cancel, std::vector<Attached>& out,
              std::vector<std::string>& problems) {
    if (xcrun.empty()) return;
    auto sims = xcrun_run(xcrun, {"simctl", "list", "devices", "booted", "-j"}, 30, cancel);
    if (!sims.ok()) {
        problems.push_back(sims.error().message);
    } else if (sims->exitCode != 0) {
        if (!no_xcode(*sims)) problems.push_back("xcrun simctl list: " + said(*sims));
    } else {
        const Json listed = Json::parse(sims->stdoutText, nullptr, false);
        const Json& runtimes = object_at(listed, "devices");
        for (auto rt = runtimes.begin(); rt != runtimes.end(); ++rt) {
            if (rt.key().find(".iOS-") == std::string::npos || !rt->is_array()) continue;
            for (const Json& d : *rt) {
                if (string_at(d, "udid").empty()) continue;
                out.push_back({string_at(d, "udid"), string_at(d, "name"), "ios", "simulator", "ready"});
            }
        }
    }
    std::error_code ec;
    const stdfs::path file =
        stdfs::temp_directory_path(ec) /
        ("factoria-devicectl-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()) + ".json");
    if (ec) return;
    auto phones =
        xcrun_run(xcrun, {"devicectl", "list", "devices", "--json-output", fs::path_to_utf8(file)}, 30, cancel);
    if (!phones.ok()) {
        problems.push_back(phones.error().message);
    } else if (phones->exitCode != 0) {
        if (!no_xcode(*phones)) problems.push_back("xcrun devicectl list devices: " + said(*phones));
    } else if (auto text = fs::read_text(fs::path_to_utf8(file)); text.ok()) {
        const Json listed = Json::parse(*text, nullptr, false);
        const Json& devices = object_at(object_at(listed, "result"), "devices");
        if (devices.is_array())
            for (const Json& d : devices) {
                const Json& hw = object_at(d, "hardwareProperties");
                if (string_at(hw, "reality") != "physical" || string_at(hw, "platform") != "iOS") continue;
                const bool paired = string_at(object_at(d, "connectionProperties"), "pairingState") == "paired";
                const bool gone = string_at(object_at(d, "connectionProperties"), "tunnelState") == "unavailable";
                if (gone || string_at(hw, "udid").empty()) continue;  // known to Xcode, not here now
                out.push_back({string_at(hw, "udid"), string_at(object_at(d, "deviceProperties"), "name"), "ios",
                               "device", paired ? "ready" : "unpaired"});
            }
    }
    stdfs::remove(file, ec);
}

std::string names_of(const std::vector<Attached>& list) {
    std::vector<std::string> names;
    for (const Attached& a : list) names.push_back(a.id + " (" + a.name + ", " + a.platform + " " + a.kind + ")");
    return join(names, ", ");
}

Result<Attached> choose(const std::vector<Attached>& all, const DeployOptions& o, const std::string& adb) {
    std::vector<Attached> here;
    for (const Attached& a : all)
        if (o.platform.empty() || a.platform == o.platform) here.push_back(a);
    std::vector<Attached> picked;
    if (o.device.empty()) {
        picked = here;
    } else {
        for (const Attached& a : here)
            if (a.id == o.device) picked.push_back(a);
        if (picked.empty())
            for (const Attached& a : here)
                if (a.platform == "ios" && to_lower(a.name) == to_lower(o.device)) picked.push_back(a);
    }
    if (picked.empty()) {
        if (o.platform == "android" && adb.empty())
            return make_error("deploy: adb was not found, so no Android device can be reached",
                              "run `factoria setup android` (or install Android Studio), then try again");
        const std::string wanted = o.device.empty()
                                       ? std::string(o.platform.empty()    ? "device"
                                                     : o.platform == "ios" ? "booted iOS simulator or iPhone"
                                                                           : "Android device or emulator")
                                       : "device '" + o.device + "'";
        return make_error("deploy: no " + wanted + " is attached" +
                              (all.empty() ? std::string() : "; attached: " + names_of(all)),
                          "connect a phone with USB debugging on (Android) or trust this computer (iPhone), or start "
                          "an emulator or a simulator yourself (`open -a Simulator`); devices.list shows what is seen");
    }
    if (picked.size() > 1)
        return make_error("deploy: several devices are attached: " + names_of(picked),
                          "pass \"device\": the one to run on");
    const Attached& a = picked.front();
    if (a.state == "unauthorized")
        return make_error("deploy: " + a.id + " has not allowed this computer",
                          "unlock the phone and accept the \"Allow USB debugging\" dialog, then try again");
    if (a.state == "offline")
        return make_error("deploy: " + a.id + " is offline", "reconnect the cable, or restart the device");
    if (a.state == "unpaired")
        return make_error("deploy: " + a.name + " is not paired with this computer",
                          "unlock the iPhone and accept \"Trust This Computer\", then try again");
    return a;
}

// Puts `adb reverse` back for the devices deployed to when it is gone (a cable pulled and put back, adb restarted).
class ReverseKeeper {
public:
    ~ReverseKeeper() {
        stop_ = true;
        wake_.notify_all();
        if (thread_.joinable()) thread_.join();
    }
    void add(const std::string& adb, const std::string& serial, int port) {
        const std::lock_guard<std::mutex> lock(mutex_);
        forget(serial);
        items_.push_back({adb, serial, port});
        if (!thread_.joinable()) thread_ = std::thread([this] { loop(); });
    }
    void clear() {
        const std::lock_guard<std::mutex> lock(mutex_);
        items_.clear();
    }

private:
    struct Item {
        std::string adb, serial;
        int port;
    };
    void forget(const std::string& serial) {
        items_.erase(std::remove_if(items_.begin(), items_.end(), [&](const Item& i) { return i.serial == serial; }),
                     items_.end());
    }
    void loop() {
        std::unique_lock<std::mutex> lock(mutex_);
        while (!stop_) {
            wake_.wait_for(lock, std::chrono::seconds(2), [this] { return stop_.load(); });
            if (stop_) return;
            const std::vector<Item> items = items_;
            lock.unlock();
            const std::optional<LiveOptions> serving = live_host().serving();
            for (const Item& i : items) {
                if (!serving || serving->port != i.port) continue;
                const std::string rule = "tcp:" + std::to_string(i.port);
                auto listed = adb_run(i.adb, {"-s", i.serial, "reverse", "--list"}, 10, &stop_);
                if (listed.ok() && listed->exitCode == 0 &&
                    listed->stdoutText.find(rule + " " + rule) == std::string::npos)
                    (void)adb_run(i.adb, {"-s", i.serial, "reverse", rule, rule}, 10, &stop_);  // the next tick retries
            }
            lock.lock();
        }
    }
    std::mutex mutex_;
    std::condition_variable wake_;
    std::vector<Item> items_;
    CancelFlag stop_{false};
    std::thread thread_;
};

ReverseKeeper& keeper() {
    live_host();  // made first, so destroyed last: the keeper's thread asks it
    static ReverseKeeper k;
    return k;
}

struct Deploy {
    const DeployOptions& o;
    Json steps = Json::array();
    Json warnings = Json::array();
    const CancelFlag* cancel() const { return o.build.cancel; }
    void step(const std::string& text) {
        steps.push_back(text);
        if (o.build.progress) o.build.progress("deploy: " + text);
    }
};

// A step of a program that must succeed: its output is the error.
Result<ProcessResult> must(Result<ProcessResult> r, const std::string& what, const std::string& hint) {
    if (!r.ok()) return r;
    if (r->exitCode != 0) return make_error("deploy: " + what + " failed: " + said(*r), hint);
    return r;
}

std::string install_hint(const std::string& output, const std::string& appId) {
    if (output.find("INSTALL_FAILED_UPDATE_INCOMPATIBLE") != std::string::npos)
        return "the installed " + appId +
               " was signed with another key. Nothing was removed: uninstall it on the device yourself (that deletes "
               "its saved data), then deploy again";
    if (output.find("INSTALL_FAILED_VERSION_DOWNGRADE") != std::string::npos)
        return "the installed app has a higher version: raise export.android.versionCode (or \"version\") of "
               "factoria.json, or uninstall it on the device yourself";
    if (output.find("INSTALL_FAILED_INSUFFICIENT_STORAGE") != std::string::npos) return "free some space on the device";
    if (output.find("INSTALL_FAILED_USER_RESTRICTED") != std::string::npos)
        return "allow \"Install via USB\" in the developer options of the phone, and accept its dialog";
    return "unlock the device, accept what it asks, and try again";
}

Result<void> run_android(Deploy& d, const std::string& adb, const Attached& dev, const std::string& appId,
                         const std::string& apk, const std::string& pairing, int port) {
    d.step("install " + apk + " on " + dev.id);
    auto installed = adb_run(adb, {"-s", dev.id, "install", "-r", apk}, 600, d.cancel());
    if (!installed.ok()) return installed.error();
    if (installed->exitCode != 0 || installed->stdoutText.find("Success") == std::string::npos)
        return make_error("deploy: adb install failed: " + said(*installed), install_hint(said(*installed), appId));

    d.step("give the app its pairing (run-as " + appId + ", on standard input)");
    const std::string file = "files/" + std::string(live::kDevicePairingFile);
    const std::string runAsHint = "the app must be the debug build of this export: deploy again";
    // adb joins the arguments into one line of the device's shell, so it is written as that line.
    auto pushed = must(
        adb_run(adb, {"-s", dev.id, "exec-in", "run-as " + appId + " sh -c 'mkdir -p files && cat > " + file + "'"}, 30,
                d.cancel(), pairing),
        "writing the pairing into the app", runAsHint);
    if (!pushed.ok()) return pushed.error();
    // exec-in does not report how the command ended: the size does.
    bool there = false;
    std::string answer;
    for (int attempt = 0; attempt < 5 && !there; ++attempt) {
        if (attempt) std::this_thread::sleep_for(std::chrono::milliseconds(200));
        auto size = adb_run(adb, {"-s", dev.id, "shell", "run-as " + appId + " wc -c " + file}, 30, d.cancel());
        if (!size.ok()) return size.error();
        answer = said(*size);
        there = std::string(trim(size->stdoutText)).rfind(std::to_string(pairing.size()) + " ", 0) == 0;
    }
    if (!there) return make_error("deploy: the pairing did not reach the app: " + answer, runAsHint);

    const std::string rule = "tcp:" + std::to_string(port);
    d.step("adb -s " + dev.id + " reverse " + rule + " " + rule);
    auto reversed = must(adb_run(adb, {"-s", dev.id, "reverse", rule, rule}, 30, d.cancel()), "adb reverse",
                         "Android 5 or newer is needed for USB; or pass lan: true and use the same network");
    if (!reversed.ok()) {
        if (!d.o.lan) return reversed.error();
        d.warnings.push_back(reversed.error().message + " (the device uses the network instead)");
    } else {
        keeper().add(adb, dev.id, port);
    }

    d.step("launch " + appId + "/" + kActivity);
    auto launched = adb_run(adb, {"-s", dev.id, "shell", "am start -n " + appId + "/" + kActivity}, 30, d.cancel());
    if (!launched.ok()) return launched.error();
    if (launched->exitCode != 0 || said(*launched).find("Error") != std::string::npos)
        return make_error("deploy: the app did not start: " + said(*launched), "unlock the device and try again");
    return {};
}

// The .app of a configuration that build_ios.sh left under <export>/build.
std::string find_app(const stdfs::path& build, const std::string& folder, const std::string& app) {
    std::error_code ec;
    stdfs::recursive_directory_iterator it(build, stdfs::directory_options::skip_permission_denied, ec), end;
    for (; !ec && it != end; it.increment(ec)) {
        std::error_code entry;
        if (it.depth() > 4) it.disable_recursion_pending();
        if (it->path().filename() == app && it->path().parent_path().filename() == folder && it->is_directory(entry))
            return fs::path_to_utf8(it->path());
    }
    return {};
}

Result<std::string> build_ios_app(Deploy& d, const Attached& dev, const std::string& outputDir,
                                  const std::string& target) {
    const bool simulator = dev.kind == "simulator";
    const std::string sysroot = simulator ? "iphonesimulator" : "iphoneos";
    d.step(std::string("build the app (./build_ios.sh") + (simulator ? " --simulator" : "") + " --build)");
    ProcessOptions po;
    po.argv = {"bash", "build_ios.sh"};
    if (simulator) po.argv.push_back("--simulator");
    po.argv.push_back("--build");
    // One simulator on this Mac runs one architecture: building the other one would double the wait.
    if (simulator) po.argv.insert(po.argv.end(), {"--", std::string("ARCHS=") + kHostArch, "ONLY_ACTIVE_ARCH=YES"});
    po.workingDir = outputDir;
    if (!simulator) po.env["FA_IOS_DEVICE"] = dev.id;
    if (d.o.build.progress) po.onStdoutLine = [&](std::string_view line) { d.o.build.progress(std::string(line)); };
    auto built = run(std::move(po), 3600, d.cancel());
    if (!built.ok()) return built.error();
    const std::string hint =
        simulator ? "read the first error of the build; Xcode and its iOS platform must be installed"
                  : "read the first error of the build; a device needs a team (export.ios.teamId of factoria.json or "
                    "FA_IOS_DEVELOPMENT_TEAM) signed in to Xcode, and Developer Mode on the iPhone";
    if (built->exitCode != 0) return make_error("deploy: the iOS build failed: " + build_said(*built), hint);
    std::string app = find_app(fs::path_from_utf8(outputDir) / "build", "Debug-" + sysroot, target + ".app");
    if (app.empty()) return make_error("deploy: the build left no " + target + ".app for " + sysroot, hint);
    return app;
}

Result<void> run_simulator(Deploy& d, const std::string& xcrun, const Attached& dev, const std::string& appId,
                           const std::string& app, const std::string& pairing) {
    d.step("install " + app + " on " + dev.name);
    auto installed = must(xcrun_run(xcrun, {"simctl", "install", dev.id, app}, 300, d.cancel()), "simctl install",
                          "boot the simulator and try again");
    if (!installed.ok()) return installed.error();
    d.step("give the app its pairing (a file in its Documents folder)");
    auto container = must(xcrun_run(xcrun, {"simctl", "get_app_container", dev.id, appId, "data"}, 60, d.cancel()),
                          "simctl get_app_container", "boot the simulator and try again");
    if (!container.ok()) return container.error();
    const std::string root(trim(container->stdoutText));
    std::error_code ec;
    const stdfs::path documents = fs::path_from_utf8(root) / "Documents";
    if (root.empty() || !stdfs::is_directory(fs::path_from_utf8(root), ec))
        return make_error("deploy: simctl did not name the app's data folder", "boot the simulator and try again");
    stdfs::create_directories(documents, ec);
    if (auto wrote = fs::write_private(fs::path_to_utf8(documents / live::kDevicePairingFile), pairing); !wrote.ok())
        return make_error("deploy: cannot write the pairing into the app: " + wrote.error().message);
    d.step("launch " + appId);
    auto launched =
        must(xcrun_run(xcrun, {"simctl", "launch", "--terminate-running-process", dev.id, appId}, 120, d.cancel()),
             "simctl launch", "boot the simulator and try again");
    if (!launched.ok()) return launched.error();
    return {};
}

Result<void> run_iphone(Deploy& d, const std::string& xcrun, const Attached& dev, const std::string& appId,
                        const std::string& app, const std::string& pairing) {
    const std::string hint = "unlock the iPhone, keep it connected, with Developer Mode on";
    d.step("install " + app + " on " + dev.name);
    auto installed =
        must(xcrun_run(xcrun, {"devicectl", "device", "install", "app", "--device", dev.id, app}, 600, d.cancel()),
             "devicectl install", hint);
    if (!installed.ok()) return installed.error();

    d.step("give the app its pairing (devicectl device copy to, its Documents folder)");
    // devicectl copies a file: this one stays in the project's own private folder, and only during the copy.
    const stdfs::path held =
        fs::path_from_utf8(utf8_of(d.o.build.projectDir)) / ".factoria" / "live-pairing-device.json";
    if (auto wrote = fs::write_private(fs::path_to_utf8(held), pairing); !wrote.ok())
        return make_error("deploy: cannot write " + fs::path_to_utf8(held) + ": " + wrote.error().message);
    auto copied = must(xcrun_run(xcrun,
                                 {"devicectl", "device", "copy", "to", "--device", dev.id, "--domain-type",
                                  "appDataContainer", "--domain-identifier", appId, "--source", fs::path_to_utf8(held),
                                  "--destination", "Documents/" + std::string(live::kDevicePairingFile)},
                                 120, d.cancel()),
                       "devicectl device copy to", "Xcode 15 or newer is needed; " + hint);
    std::error_code ec;
    stdfs::remove(held, ec);
    if (!copied.ok()) return copied.error();

    d.step("launch " + appId);
    auto launched =
        must(xcrun_run(xcrun,
                       {"devicectl", "device", "process", "launch", "--device", dev.id, "--terminate-existing", appId},
                       120, d.cancel()),
             "devicectl launch", hint);
    if (!launched.ok()) return launched.error();
    return {};
}

std::vector<Json> entries_of(const std::string& ref) {
    std::vector<Json> out;
    const Json status = live_host().status();
    for (const Json& e : object_at(status, "devices"))
        if (string_at(e, "ref") == ref) out.push_back(e);
    return out;
}

Result<Json> wait_for_link(Deploy& d, const Attached& dev, const std::vector<Json>& before) {
    d.step("wait for the game to connect");
    const auto end = std::chrono::steady_clock::now() + std::chrono::milliseconds(d.o.linkTimeoutMs);
    while (std::chrono::steady_clock::now() < end) {
        if (is_cancelled(d.cancel())) return make_error("deploy: cancelled");
        for (const Json& e : entries_of(dev.id)) {
            const bool old = std::any_of(before.begin(), before.end(),
                                         [&](const Json& b) { return object_at(b, "id") == object_at(e, "id"); });
            if (!old && string_at(e, "state") == "upToDate") return e;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }
    std::string hint;
    if (dev.platform == "android")
        hint = "keep the phone unlocked with the game on screen; `adb -s " + dev.id +
               " logcat -s factoria` shows what the app says";
    else if (dev.kind == "simulator")
        hint = "bring the simulator to the front; `xcrun simctl launch --console " + dev.id +
               " <app id>` shows what the app says";
    else
        hint = "allow \"Local Network\" for the app on the iPhone (Settings > Privacy & Security), keep it on the same "
               "network as this computer, and let the computer's firewall accept the connection";
    return make_error(
        "deploy: the app was launched but did not connect in " + std::to_string(d.o.linkTimeoutMs / 1000) + " s", hint);
}

}  // namespace

Json attached_devices(const std::string& adb, const std::string& xcrun, const CancelFlag* cancel) {
    std::vector<Attached> found;
    std::vector<std::string> problems;
    list_android(find_adb(adb, nullptr), cancel, found, problems);
    list_ios(find_xcrun(xcrun, cancel), cancel, found, problems);
    Json devices = Json::array();
    for (const Attached& a : found)
        devices.push_back(
            {{"id", a.id}, {"name", a.name}, {"platform", a.platform}, {"kind", a.kind}, {"state", a.state}});
    return {{"devices", std::move(devices)}, {"problems", problems}};
}

void forget_deployed_devices() { keeper().clear(); }

Result<Json> deploy_to_device(const DeployOptions& o) {
    if (!o.platform.empty() && o.platform != "android" && o.platform != "ios")
        return make_error("deploy: /platform must be \"android\" or \"ios\", not '" + o.platform + "'",
                          "on a computer run factoria_player_dev <project> --live <pairing file> (docs/LIVE_EDITS.md)");
    Deploy d{o};
    DeployOptions want = o;
    Attached dev;
    std::string adb, xcrun;
    if (o.dryRun) {
        if (o.platform.empty())
            return make_error("deploy: /dryRun needs /platform (no device is asked)",
                              "pass \"platform\": \"android\" or \"ios\"");
        dev = {o.device.empty() ? "<device>" : o.device, "<device>", o.platform,
               o.platform == "ios" ? "simulator" : "device", "ready"};
    } else {
        std::vector<Attached> found;
        std::vector<std::string> problems;
        if (o.platform != "ios") {
            adb = find_adb(o.adb, o.build.androidSearch);
            list_android(adb, d.cancel(), found, problems);
        }
        if (o.platform != "android") {
            xcrun = find_xcrun(o.xcrun, d.cancel());
            list_ios(xcrun, d.cancel(), found, problems);
        }
        if (is_cancelled(d.cancel())) return make_error("deploy: cancelled");
        auto chosen = choose(found, o, adb);
        if (!chosen.ok()) {
            Error e = chosen.error();
            if (!problems.empty()) e.message += " (" + join(problems, "; ") + ")";
            return e;
        }
        dev = *chosen;
    }
    want.platform = dev.platform;
    if (dev.platform == "ios" && dev.kind == "device" && !o.lan)
        return make_error("deploy: an iPhone reaches this computer only over the network",
                          "pass \"lan\": true, with both on the same network");

    ExportOptions build = o.build;
    build.platform = dev.platform;
    build.live = true;
    build.release = false;
    build.format = dev.platform == "android" ? "apk" : "";
    build.outDir = (stdfs::path(build.projectDir) / "build" / "live").string();
    auto plan = plan_export(build);
    if (!plan.ok()) return plan.error();
    // The export refused an id with anything but letters, digits, '_' and dots: a device's shell reads nothing in it.
    const std::string appId = plan->appId;

    if (o.dryRun) {
        d.step("start project.live" + std::string(o.lan ? " on the network" : "") + " when it does not run");
        d.step("export the development app (project.export live) into " + utf8_of(plan->outputDir));
        if (dev.platform == "android") {
            d.step("build the APK with Gradle");
            d.step("adb -s " + dev.id + " install -r <apk>");
            d.step("write the pairing into the app's private folder (adb exec-in run-as, on standard input)");
            d.step("adb -s " + dev.id + " reverse tcp:<port> tcp:<port>");
            d.step("adb -s " + dev.id + " shell am start -n " + appId + "/" + kActivity);
        } else {
            d.step("build the app with ./build_ios.sh --simulator --build (an iPhone: without --simulator)");
            d.step("xcrun simctl install " + dev.id + " <app> (an iPhone: devicectl device install app)");
            d.step("write the pairing into the app's Documents folder (an iPhone: devicectl device copy to)");
            d.step("xcrun simctl launch " + dev.id + " " + appId + " (an iPhone: devicectl device process launch)");
        }
        d.step("wait for the game to connect");
        return Json{{"dryRun", true}, {"platform", dev.platform}, {"appId", appId}, {"steps", d.steps}};
    }

    LiveHost& host = live_host();
    LiveOptions live;
    live.projectDir = o.build.projectDir;
    live.lan = o.lan;
    const std::optional<LiveOptions> running = host.serving();
    // A server on the network serves a cable as well: it is kept rather than dropping the devices it holds.
    if (!running || running->projectDir != live.projectDir || (o.lan && !running->lan)) {
        d.step(std::string("start project.live") + (o.lan ? " on the network" : ""));
        if (auto started = host.start(live); !started.ok()) return started.error();
    }
    const std::optional<LiveOptions> serving = host.serving();
    if (!serving) return make_error("deploy: project.live stopped", "start it again");
    const Json status = host.status();
    auto pairing = live::read_pairing_file(fs::path_from_utf8(string_at(status, "pairingFile")));
    if (!pairing.ok()) return pairing.error();
    pairing->device = dev.id;
    const std::string pairingText = live::pairing_json(*pairing).dump() + "\n";

    d.step("export the development app for " + dev.platform);
    auto report = export_project(build);
    if (!report.ok()) return report.error();
    for (const std::string& w : report->warnings) d.warnings.push_back(w);

    std::vector<Json> before;
    if (dev.platform == "android") {
        before = entries_of(dev.id);
        if (auto r = run_android(d, adb, dev, appId, utf8_of(report->artifact), pairingText, serving->port); !r.ok())
            return r.error();
    } else {
        const std::string target = plan->mode == "source" ? "factoria_player_dev" : "factoria_player";
        auto app = build_ios_app(d, dev, utf8_of(report->outputDir), target);
        if (!app.ok()) return app.error();
        before = entries_of(dev.id);
        auto r = dev.kind == "simulator" ? run_simulator(d, xcrun, dev, appId, *app, pairingText)
                                         : run_iphone(d, xcrun, dev, appId, *app, pairingText);
        if (!r.ok()) return r.error();
    }
    auto entry = wait_for_link(d, dev, before);
    if (!entry.ok()) return entry.error();
    return Json{{"device", dev.id},      {"deviceName", dev.name},     {"platform", dev.platform},
                {"lan", serving->lan},   {"entry", std::move(*entry)}, {"steps", d.steps},
                {"warnings", d.warnings}};
}

}  // namespace fa
