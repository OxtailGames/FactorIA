// The logic of the Set up this computer page: see setup_job.h.
#include "setup_job.h"
#include "editor_strings.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <exception>
#include <filesystem>
#include "fa/platform/app.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

std::string duration_text(double s) {
    char buf[32];
    if (s < 1.0)
        std::snprintf(buf, sizeof buf, "%.0f ms", s * 1000.0);
    else if (s < 60.0)
        std::snprintf(buf, sizeof buf, "%.1f s", s);
    else
        std::snprintf(buf, sizeof buf, "%dm %02ds", int(s / 60.0), int(std::fmod(s, 60.0)));
    return buf;
}

const char* os_label(const std::string& os) {
    if (os == "windows") return "Windows";
    if (os == "linux") return "Linux";
    if (os == "macos") return "macOS";
    return "";
}

const SetupComponent* find_component(const SetupStatus& status, const char* id) { return status.find(id); }

bool has_path(const SetupComponent& c, const std::string& key) {
    return std::any_of(c.paths.begin(), c.paths.end(),
                       [&](const auto& p) { return p.first == key && !p.second.empty(); });
}

bool contains(const std::string& text, const char* what) { return text.find(what) != std::string::npos; }

std::string join_path(const std::string& home, const char* sub) {
    return home.empty() ? std::string(sub) : (std::filesystem::path(home) / sub).string();
}

// A tooltip with how much it downloads, when that is known.
toolui::Text with_size(const toolui::Text& tip, int mb) {
    if (mb <= 0) return tip;
    return toolui::Text("editor.setup_job.say.tipAndDownload"_k, Json{{"tip", tip}, {"size", setup_size_text(mb)}});
}

SetupAction android_action(const SetupComponent& c, const std::string& home, bool reinstall) {
    SetupAction a;
    a.component = "android";
    a.key = "android";
    a.force = reinstall;
    a.label = reinstall ? toolui::Text("editor.setup_job.say.reinstall"_k)
                        : toolui::Text("editor.setup_job.say.installAndroid"_k);
    const Json where = {{"jdk", kSetupJdkMajor}, {"folder", join_path(home, "android")}};
    a.tooltip = with_size(reinstall ? toolui::Text("editor.setup_job.say.androidAgainTip"_k, where)
                                    : toolui::Text("editor.setup_job.say.androidTip"_k, where),
                          c.installSizeMb);
    a.tooltip = toolui::Text("editor.setup_job.say.androidLicenseTip"_k, Json{{"tip", a.tooltip}});
    return a;
}

SetupAction players_action(const std::vector<std::string>& platforms, const std::string& home, bool reinstall,
                           const toolui::Text& label) {
    SetupAction a;
    a.component = "players";
    a.platforms = platforms;
    a.force = reinstall;
    a.label = label;
    a.key = "players";
    for (const std::string& p : platforms) a.key += "-" + p;
    a.tooltip = toolui::Text("editor.setup_job.say.playersTip"_k,
                             Json{{"what", setup_what("players", platforms)}, {"folder", join_path(home, "players")}});
    return a;
}

SetupAction cmake_action(const SetupComponent& c, const std::string& home, bool reinstall) {
    SetupAction a;
    a.component = "cmake";
    a.key = "cmake";
    a.force = reinstall;
    a.label = reinstall ? toolui::Text("editor.setup_job.say.reinstall"_k)
                        : toolui::Text("editor.setup_job.say.installCmake"_k);
    a.tooltip =
        with_size(toolui::Text("editor.setup_job.say.cmakeTip"_k,
                               Json{{"version", kSetupCmakeVersion}, {"folder", join_path(home, "tools/cmake")}}),
                  c.installSizeMb);
    a.tooltip =
        toolui::Text("editor.setup_job.say.cmakeNeedTip"_k, Json{{"tip", a.tooltip}, {"minimum", kSetupCmakeMinimum}});
    return a;
}

SetupAction xcode_action(const SetupComponent& c, bool short_label) {
    SetupAction a;
    a.component = "xcode";
    a.key = "xcode";
    const bool missing = c.state == "missing";
    if (missing)
        a.label = short_label ? toolui::Text("editor.setup_job.say.openAppStore"_k)
                              : toolui::Text("editor.setup_job.say.openAppStoreXcode"_k);
    else
        a.label = short_label ? toolui::Text("editor.setup_job.say.showSteps"_k)
                              : toolui::Text("editor.setup_job.say.showXcodeSteps"_k);
    a.tooltip = missing ? toolui::Text("editor.setup_job.say.xcodeMissingTip"_k)
                        : toolui::Text("editor.setup_job.say.xcodeNotReadyTip"_k);
    return a;
}

SetupAction vscode_action(const SetupComponent& c, bool reinstall) {
    SetupAction a;
    a.component = "vscode";
    a.key = "vscode";
    a.force = reinstall;
    a.label =
        reinstall ? toolui::Text("editor.setup_job.say.reinstall"_k) : toolui::Text("editor.setup_job.say.install"_k);
    a.tooltip = toolui::Text("editor.setup_job.say.vscodeTip"_k);
    return a;
}

SetupAction launcher_action(const SetupComponent& c, bool reinstall) {
    SetupAction a;
    a.component = "launcher";
    a.key = "launcher";
    a.force = reinstall;
    a.label = c.state == "partial" ? toolui::Text("editor.setup_job.say.update"_k)
              : reinstall          ? toolui::Text("editor.setup_job.say.reinstall"_k)
                                   : toolui::Text("editor.setup_job.say.install"_k);
    a.tooltip = toolui::Text("editor.setup_job.say.launcherTip"_k);
    return a;
}

// Shown on Windows only: elsewhere the component is "unsupported" (`factoria setup directstorage` still installs it).
SetupAction directstorage_action(const SetupComponent& c, const std::string& home, bool reinstall) {
    SetupAction a;
    a.component = "directstorage";
    a.key = "directstorage";
    a.force = reinstall;
    a.label =
        reinstall ? toolui::Text("editor.setup_job.say.reinstall"_k) : toolui::Text("editor.setup_job.say.install"_k);
    const Json where = {{"folder", join_path(home, "tools")}};
    a.tooltip = with_size(reinstall ? toolui::Text("editor.setup_job.say.directStorageAgainTip"_k, where)
                                    : toolui::Text("editor.setup_job.say.directStorageTip"_k, where),
                          c.installSizeMb);
    return a;
}

// `setup dxc`: DXC compiles the engine's ray tracing kernels, which only a contributor to the engine edits (the generated
// DXIL is committed and a game never ships it), so the window offers it without asking for it. Windows and Linux x86_64
// only: elsewhere the component is "unsupported".
SetupAction dxc_action(const SetupComponent& c, const std::string& home, bool reinstall) {
    SetupAction a;
    a.component = "dxc";
    a.key = "dxc";
    a.force = reinstall;
    a.label =
        reinstall ? toolui::Text("editor.setup_job.say.reinstall"_k) : toolui::Text("editor.setup_job.say.install"_k);
    const Json where = {{"version", kSetupDxcVersion}, {"folder", join_path(join_path(home, "tools"), "dxc")}};
    a.tooltip = with_size(reinstall ? toolui::Text("editor.setup_job.say.dxcAgainTip"_k, where)
                                    : toolui::Text("editor.setup_job.say.dxcTip"_k, where),
                          c.installSizeMb);
    return a;
}

// `setup streamline | xess | fidelityfx`: shown on Windows only (elsewhere the component is "unsupported"). The license
// dialog comes first, like the Android SDK's.
SetupAction vendor_sdk_action(const SetupComponent& c, const VendorSdk& sdk, const std::string& home, bool reinstall) {
    SetupAction a;
    a.component = sdk.id;
    a.key = sdk.id;
    a.force = reinstall;
    a.label =
        reinstall ? toolui::Text("editor.setup_job.say.reinstall"_k) : toolui::Text("editor.setup_job.say.install"_k);
    const Json what = {{"what", setup_what(sdk.id, {})},
                       {"version", sdk.version},
                       {"folder", join_path(join_path(home, "tools"), sdk.id)}};
    a.tooltip = with_size(reinstall ? toolui::Text("editor.setup_job.say.vendorAgainTip"_k, what)
                                    : toolui::Text("editor.setup_job.say.vendorTip"_k, what),
                          c.installSizeMb);
    return a;
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Words

toolui::Text setup_license_name(const std::string& component) {
    if (component == "android") return toolui::literal_text("Android SDK");
    return setup_what(component, {});
}

toolui::Text setup_state_label(const std::string& state) {
    if (state == "installed") return "editor.setup_job.say.installed"_k;
    if (state == "partial") return "editor.setup_job.say.partlyInstalled"_k;
    if (state == "missing") return "editor.setup_job.say.notInstalled"_k;
    if (state == "unsupported") return "editor.setup_job.say.notNeededHere"_k;
    return "editor.setup_job.say.unknown"_k;
}

toolui::Text setup_size_text(int mb) {
    if (mb <= 0) return {};
    if (mb < 1000) return toolui::Text("editor.setup_job.say.aboutMb"_k, Json{{"size", mb}});
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.1f", mb / 1000.0);
    return toolui::Text("editor.setup_job.say.aboutGb"_k, Json{{"size", buf}});
}

toolui::Text setup_what(const std::string& component, const std::vector<std::string>& platforms) {
    if (component == "android") return "editor.setup_job.say.androidTools"_k;
    if (component == "cmake") return toolui::literal_text("CMake");
    if (component == "xcode") return toolui::literal_text("Xcode");
    if (component == "vscode") return "editor.setup_job.say.vscodeDebugger"_k;
    if (component == "launcher") return "editor.setup_job.say.appLauncher"_k;
    if (component == "directstorage") return "editor.setup_job.say.directStorageRuntime"_k;
    if (component == "dxc") return "editor.setup_job.say.dxcWhat"_k;
    if (const VendorSdk* sdk = find_vendor_sdk(component)) {
        std::string title = sdk->title;  // "NVIDIA Streamline (DLSS, ...)" -> "NVIDIA Streamline"
        if (const size_t paren = title.find(" ("); paren != std::string::npos) title.resize(paren);
        return toolui::literal_text(title);
    }
    if (component != "players") return toolui::literal_text(component);
    std::vector<std::string> desktops;
    bool mobile = false, web = false;
    for (const std::string& p : platforms) {
        if (p == "mobile")
            mobile = true;
        else if (p == "web")
            web = true;
        else if (*os_label(p))
            desktops.push_back(os_label(p));
    }
    if (desktops.empty() && !mobile && !web) return "editor.setup_job.say.otherPlayers"_k;
    // "Windows, Linux and macOS players and mobile libraries": each joint is a key, so no language inherits English glue.
    const auto both = [](const toolui::Text& first, const toolui::Text& last) {
        return toolui::Text("editor.setup_job.say.and"_k, Json{{"first", first}, {"last", last}});
    };
    std::optional<toolui::Text> text;
    if (!desktops.empty()) {
        toolui::Text names = toolui::literal_text(desktops.back());
        if (desktops.size() > 1) {
            toolui::Text head = toolui::literal_text(desktops.front());
            for (size_t i = 1; i + 1 < desktops.size(); ++i)
                head = toolui::Text("editor.setup_job.say.comma"_k, Json{{"first", head}, {"next", desktops[i]}});
            names = both(head, names);
        }
        text = toolui::Text("editor.setup_job.say.playersOf"_k, Json{{"count", desktops.size()}, {"systems", names}});
    }
    const auto add = [&](const toolui::Text& more) { text = text ? both(*text, more) : more; };
    if (mobile) add("editor.setup_job.say.mobileLibraries"_k);
    if (web) add("editor.setup_job.say.webPlayer"_k);
    return *text;
}

std::optional<int> parse_progress_percent(const std::string& line) {
    size_t end = line.size();
    while (end > 0 && (line[end - 1] == ' ' || line[end - 1] == '\t' || line[end - 1] == '\r' || line[end - 1] == '\n'))
        --end;
    if (end > 0 && line[end - 1] == ')') --end;
    if (end == 0 || line[end - 1] != '%') return std::nullopt;
    --end;
    size_t begin = end;
    while (begin > 0 && line[begin - 1] >= '0' && line[begin - 1] <= '9') --begin;
    if (begin == end || end - begin > 3) return std::nullopt;
    const int value = std::stoi(line.substr(begin, end - begin));
    return std::clamp(value, 0, 100);
}

// ---------------------------------------------------------------------------------------------------------------------
// What a button runs

SetupInstallOptions SetupAction::options(bool acceptLicenses) const {
    SetupInstallOptions o;
    o.component = component;
    o.acceptLicenses = acceptLicenses;
    o.platforms = platforms;
    o.force = force;
    return o;
}

std::optional<SetupAction> setup_action_for_component(const SetupComponent& c, const std::string& home) {
    if (c.state == "unsupported" || !c.canInstall) return std::nullopt;
    const bool installed = c.state == "installed";
    if (c.id == "android") {
        SetupAction a = android_action(c, home, installed);
        if (!installed) a.label = "editor.setup_job.say.install"_k;
        return a;
    }
    if (c.id == "players") {
        SetupAction a = players_action({}, home, installed,
                                       installed ? toolui::Text("editor.setup_job.say.reinstall"_k)
                                                 : toolui::Text("editor.setup_job.say.install"_k));
        const Json where = {{"folder", join_path(home, "players")}};
        a.tooltip = with_size(installed ? toolui::Text("editor.setup_job.say.allPlayersAgainTip"_k, where)
                                        : toolui::Text("editor.setup_job.say.allPlayersTip"_k, where),
                              c.installSizeMb);
        return a;
    }
    if (c.id == "cmake") {
        SetupAction a = cmake_action(c, home, installed);
        if (!installed) a.label = "editor.setup_job.say.install"_k;
        return a;
    }
    if (c.id == "xcode") {
        if (installed) return std::nullopt;
        return xcode_action(c, true);
    }
    if (c.id == "vscode") return vscode_action(c, installed);
    if (c.id == "launcher") return launcher_action(c, installed);
    if (c.id == "directstorage") return directstorage_action(c, home, installed);
    if (c.id == "dxc") return dxc_action(c, home, installed);
    if (const VendorSdk* sdk = find_vendor_sdk(c.id)) return vendor_sdk_action(c, *sdk, home, installed);
    return std::nullopt;
}

std::vector<SetupAction> setup_actions_for_row(const std::string& platform, const ExportStatus& row,
                                               const SetupStatus& status) {
    std::vector<SetupAction> out;
    if (status.components.empty()) return out;
    const std::string& home = status.home;
    const SetupComponent* players = find_component(status, "players");
    const bool noPrebuilt = !row.ready && contains(row.error, "no prebuilt");
    auto mobile_missing = [&] { return players && players->canInstall && !has_path(*players, "mobile"); };

    if (platform == "android") {
        if (!row.ready) {
            const SetupComponent* android = find_component(status, "android");
            // The toolchain is what the export cannot find: a JDK 17+ and an Android SDK. (Licenses or packages that are only
            // missing do not stop an export from starting, so they are no reason for a button here.)
            if (android && android->canInstall && android->state != "installed" &&
                !(has_path(*android, "jdk") && has_path(*android, "sdk")))
                out.push_back(android_action(*android, home, false));
            if (noPrebuilt && mobile_missing())
                out.push_back(
                    players_action({"mobile"}, home, false, toolui::Text("editor.setup_job.say.downloadMobile"_k)));
        }
    } else if (platform == "windows" || platform == "linux" || platform == "macos") {
        if (!row.ready && export_needs_player(platform) && players && players->canInstall &&
            !has_path(*players, "player-" + platform))
            out.push_back(players_action(
                {platform}, home, false,
                toolui::Text("editor.setup_job.say.downloadPlayer"_k, Json{{"os", os_label(platform)}})));
    } else if (platform == "web") {
        if (!row.ready && players && players->canInstall)
            out.push_back(players_action({"web"}, home, false, toolui::Text("editor.setup_job.say.downloadWeb"_k)));
    } else if (platform == "ios") {
        if (noPrebuilt && mobile_missing())
            out.push_back(
                players_action({"mobile"}, home, false, toolui::Text("editor.setup_job.say.downloadMobile"_k)));
        // build_ios.sh needs CMake and the Xcode project needs Xcode, ready export or not.
        if (const SetupComponent* cmake = find_component(status, "cmake");
            cmake && cmake->canInstall && cmake->state == "missing") {
            out.push_back(cmake_action(*cmake, home, false));
            out.back().why = cmake->problems.empty() ? cmake->details : cmake->problems.front();
        }
        if (const SetupComponent* xcode = find_component(status, "xcode");
            xcode && xcode->canInstall && xcode->state != "installed") {
            out.push_back(xcode_action(*xcode, false));
            out.back().why = xcode->details;
        }
    }
    return out;
}

// ---------------------------------------------------------------------------------------------------------------------
// One install

SetupOutcome run_setup(const SetupInstallOptions& options, const SetupContext& context) {
    SetupOutcome out;
    out.options = options;
    const auto started = std::chrono::steady_clock::now();
    try {
        SetupResult r = setup_install(options, context);
        out.ok = r.ok;
        out.report = std::move(r.report);
        out.code = r.code;
        out.error = r.error.message;
        out.hint = r.error.hint;
    } catch (const std::exception& e) {  // a bug must not take the editor down: report it like any failure
        out.ok = false;
        out.code = "failed";
        out.error = std::string("setup crashed: ") + e.what();
        out.hint = "Run `factoria setup " + options.component + "` in a terminal to see what happens, and report it.";
    }
    out.cancelled = !out.ok && out.code == "cancelled";
    out.licenseRequired = !out.ok && out.code == "license_required";
    out.seconds = out.report.seconds > 0
                      ? out.report.seconds
                      : std::chrono::duration<double>(std::chrono::steady_clock::now() - started).count();
    return out;
}

toolui::Text setup_summary(const SetupOutcome& o) {
    const toolui::Text what = setup_what(o.options.component, o.options.platforms);
    if (o.cancelled) return toolui::Text("editor.setup_job.say.setUpCancelled"_k, Json{{"what", what}});
    if (o.licenseRequired)
        return toolui::Text("editor.setup_job.say.acceptLicense"_k,
                            Json{{"license", setup_license_name(o.options.component)}, {"what", what}});
    if (!o.ok) return toolui::Text("editor.setup_job.say.setUpFailed"_k, Json{{"what", what}, {"why", o.error}});
    if (o.options.component == "xcode")
        return o.report.nextSteps.empty() ? toolui::Text("editor.setup_job.say.xcodeSetUp"_k)
                                          : toolui::Text("editor.setup_job.say.xcodeNextSteps"_k);
    const bool anyInstalled = std::any_of(o.report.steps.begin(), o.report.steps.end(),
                                          [](const SetupStep& s) { return s.outcome == "installed"; });
    if (!anyInstalled) return toolui::Text("editor.setup_job.say.alreadySetUp"_k, Json{{"what", what}});
    return toolui::Text("editor.setup_job.say.installedIn"_k, Json{{"what", what}, {"time", duration_text(o.seconds)}});
}

std::string setup_report_text(const SetupOutcome& o) {
    std::string t = english_of(setup_summary(o)) + "\n";  // a report is copied to whoever helps
    if (!o.ok) {
        t += o.error + "\n";
        if (!o.hint.empty()) t += "How to fix it: " + o.hint + "\n";
        if (!o.code.empty()) t += "Code: " + o.code + "\n";
    }
    if (!o.report.steps.empty()) {
        t += "\nSteps:\n";
        for (const SetupStep& s : o.report.steps) {
            t += "- " + s.title + ": " + s.outcome;
            if (!s.detail.empty()) t += " (" + s.detail + ")";
            if (!s.path.empty()) t += " " + s.path;
            t += "\n";
        }
    }
    if (!o.report.paths.empty()) {
        t += "\nPaths:\n";
        for (const auto& p : o.report.paths) t += "- " + p.first + ": " + p.second + "\n";
    }
    if (!o.report.warnings.empty()) {
        t += "\nWarnings:\n";
        for (const std::string& w : o.report.warnings) t += "- " + w + "\n";
    }
    if (!o.report.nextSteps.empty()) {
        t += "\nNext steps:\n";
        for (size_t i = 0; i < o.report.nextSteps.size(); ++i)
            t += std::to_string(i + 1) + ". " + o.report.nextSteps[i] + "\n";
    }
    return t;
}

SetupJob::~SetupJob() {
    cancel();
    wait();
}

bool SetupJob::start(SetupInstallOptions options, SetupContext context) {
    if (running_) return false;
    wait();  // the previous install's thread has finished: join it
    {
        std::lock_guard<std::mutex> lock(mu_);
        result_.reset();
        lines_.clear();
        percent_ = -1;
        options_ = options;
    }
    cancel_.store(false);
    context.cancel = &cancel_;
    context.progress = [this, outer = std::move(context.progress)](const std::string& line) {
        add_line(line);
        if (outer) outer(line);
    };
    running_ = true;
    thread_ = std::thread([this, o = std::move(options), c = std::move(context)] {
        const AppWakeOnExit wake("set up");
        SetupOutcome out = run_setup(o, c);
        {
            std::lock_guard<std::mutex> lock(mu_);
            result_ = std::move(out);
        }
        running_ = false;
    });
    return true;
}

void SetupJob::add_line(const std::string& raw) {
    size_t b = 0, e = raw.size();
    while (b < e && (raw[b] == ' ' || raw[b] == '\t')) ++b;
    while (e > b && (raw[e - 1] == '\r' || raw[e - 1] == '\n' || raw[e - 1] == ' ' || raw[e - 1] == '\t')) --e;
    if (b == e) return;
    std::string line = raw.substr(b, e - b);
    const std::optional<int> percent = parse_progress_percent(line);
    std::lock_guard<std::mutex> lock(mu_);
    percent_ = percent ? *percent : -1;
    lines_.push_back(std::move(line));
    ++lineCount_;
    while (lines_.size() > kMaxLines) lines_.pop_front();
}

std::uint64_t SetupJob::line_count() const {
    std::lock_guard<std::mutex> lock(mu_);
    return lineCount_;
}

std::string SetupJob::progress_line() const {
    std::lock_guard<std::mutex> lock(mu_);
    return lines_.empty() ? std::string() : lines_.back();
}

double SetupJob::fraction() const {
    std::lock_guard<std::mutex> lock(mu_);
    return percent_ < 0 ? -1.0 : percent_ / 100.0;
}

std::vector<std::string> SetupJob::recent_lines() const {
    std::lock_guard<std::mutex> lock(mu_);
    return std::vector<std::string>(lines_.begin(), lines_.end());
}

SetupInstallOptions SetupJob::options() const {
    std::lock_guard<std::mutex> lock(mu_);
    return options_;
}

std::optional<SetupOutcome> SetupJob::take_result() {
    if (running_) return std::nullopt;
    wait();
    std::lock_guard<std::mutex> lock(mu_);
    std::optional<SetupOutcome> r = std::move(result_);
    result_.reset();
    return r;
}

void SetupJob::wait() {
    if (thread_.joinable()) thread_.join();
}

// ---------------------------------------------------------------------------------------------------------------------
// What the UI shows

bool SetupStatusCache::refresh(const SetupContext& context, double now) {
    if (job_.running()) return false;
    requestedAt_ = now;
    return job_.start([context] { return setup_status(context, "", false); });
}

bool SetupStatusCache::poll() {
    std::optional<SetupStatus> done = job_.take();
    if (!done) return false;
    status_ = std::move(*done);
    has_ = true;
    return true;
}

void SetupStatusCache::set(SetupStatus status, double now) {
    job_.wait();
    status_ = std::move(status);
    has_ = true;
    requestedAt_ = now;
}

bool SetupLicenseLoad::start(const SetupContext& context, const std::string& component) {
    if (job_.running()) return false;
    licenses_.clear();
    error_ = {};
    component_ = component;
    state_ = State::Loading;
    return job_.start([context, component] { return setup_status(context, component, true); });
}

bool SetupLicenseLoad::poll() {
    std::optional<SetupStatus> done = job_.take();
    if (!done) return false;
    apply(*done);
    return true;
}

void SetupLicenseLoad::apply(const SetupStatus& status) {
    const SetupComponent* android = status.find(component_);
    licenses_.clear();
    error_ = {};
    if (!android) {
        state_ = State::Failed;
        error_ = toolui::Text("editor.setup_job.say.unknownComponent"_k, Json{{"component", component_}});
    } else if (!android->licenses.empty()) {
        state_ = State::Ready;
        licenses_ = android->licenses;
    } else if (component_ != "android") {
        // A vendor SDK's license is accepted at every install: without its text there is nothing to agree to.
        state_ = State::Failed;
        for (const std::string& p : android->problems)
            if (contains(p, "license")) {
                error_ = toolui::literal_text(p);
                break;
            }
        if (error_.empty())
            error_ = toolui::Text("editor.setup_job.say.noLicenseText"_k, Json{{"what", setup_what(component_, {})}});
    } else {
        // Not fetched (the licenses are accepted already) or not fetchable (the problem says why): only the second is a failure.
        const bool pending = std::any_of(android->problems.begin(), android->problems.end(), [](const std::string& p) {
            return contains(p, "license is not accepted yet");
        });
        if (!pending) {
            state_ = State::NotNeeded;
        } else {
            state_ = State::Failed;
            for (const std::string& p : android->problems)
                if (contains(p, "Could not fetch the license")) error_ = toolui::literal_text(p);
            if (error_.empty()) error_ = toolui::Text("editor.setup_job.say.licenseNotFetched"_k);
        }
    }
}

void SetupLicenseLoad::reset() {
    job_.wait();
    state_ = State::Idle;
    licenses_.clear();
    error_ = {};
}

void SetupLicenseLoad::set(State state, std::vector<SetupLicense> licenses, std::string error) {
    job_.wait();
    state_ = state;
    licenses_ = std::move(licenses);
    error_ = error.empty() ? toolui::Text() : toolui::literal_text(error);
}

}  // namespace fa::editor
