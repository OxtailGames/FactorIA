// The mechanics every installer of `factoria setup` uses: downloading with curl, checksums, unpacking, moving a folder
// into place, and the bookkeeping of one install.
#include "fa/core/engine_version.h"
#include <algorithm>
#include <atomic>
#include <cstdlib>
#include <format>
#include <thread>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/tooling/release_keys.h"
#include "fa/tooling/setup_testing.h"
#include "setup_internal.h"
#include "util.h"

#if defined(_WIN32)
#include <process.h>
#else
#include <unistd.h>
#endif

namespace fa {

namespace stdfs = std::filesystem;

namespace {

int process_id() {
#if defined(_WIN32)
    return _getpid();
#else
    return int(::getpid());
#endif
}

std::string url_host(const std::string& url) {
    const std::size_t at = url.find("://");
    if (at == std::string::npos) return url;
    const std::size_t end = url.find('/', at + 3);
    return url.substr(at + 3, end == std::string::npos ? std::string::npos : end - at - 3);
}

std::string first_line(const std::string& text) {
    const std::string_view t = trim(text);
    const std::size_t nl = t.find('\n');
    return std::string(t.substr(0, nl));
}

// The HTTP status of "curl: (22) The requested URL returned error: 404", or 0.
int http_status_of(const std::string& curlStderr) {
    const std::string marker = "returned error: ";
    const std::size_t at = curlStderr.find(marker);
    if (at == std::string::npos) return 0;
    return std::atoi(curlStderr.c_str() + at + marker.size());
}

// The error code of "curl: (37) Couldn't open file ...", or 0. Some curl builds (8.14 on macOS with --retry) print the
// error and still exit with 0, so the code in the text is what tells that the download failed.
int curl_error_in(const std::string& curlStderr) {
    const std::size_t at = curlStderr.find("curl: (");
    if (at == std::string::npos) return 0;
    return std::atoi(curlStderr.c_str() + at + 7);
}

Error curl_failure(int exitCode, const std::string& stderrText, const std::string& what, const std::string& url,
                   int& httpStatus) {
    const std::string host = url_host(url);
    const std::string prefix = "Downloading " + what + " failed: ";
    const std::string network = "Check the internet connection (behind a proxy, set HTTPS_PROXY), then run it again; a "
                                "download that was cut off starts over.";
    // An HTTP error status is in the text whatever the exit code is: curl 8 with --retry reports 56 where older versions say 22.
    httpStatus = http_status_of(stderrText);
    if (httpStatus != 0 || exitCode == 22) {
        std::string message = prefix + "the server answered HTTP " +
                              (httpStatus ? std::to_string(httpStatus) : "an error") + " for " + url + ".";
        std::string hint = "Try again later.";
        if (httpStatus == 404)
            hint = "The file is not there (anymore). Update FactorIA, then run it again.";
        else if ((httpStatus == 403 || httpStatus == 429) && url.find("api.github.com") != std::string::npos)
            hint = "GitHub allows only 60 anonymous requests an hour per network address; try again later or from "
                   "another network.";
        return make_error(message, hint);
    }
    switch (exitCode) {
        case 6: return make_error(prefix + "cannot resolve the address " + host + ".", network);
        case 7: return make_error(prefix + "cannot connect to " + host + ".", network);
        case 28: return make_error(prefix + "the connection to " + host + " timed out or stalled.", network);
        case 56:
        case 52:
        case 18: return make_error(prefix + "the connection to " + host + " broke off.", network);
        case 63:
            return make_error(prefix + "the file is bigger than the limit set for it.",
                              "The download is not the file it should be; nothing was kept.");
        case 23:
            return make_error(prefix + "cannot write the file.",
                              "Check the free disk space and that the folder is writable.");
        case 35:
        case 51:
        case 53:
        case 54:
        case 58:
        case 59:
        case 60:
        case 77:
        case 83:
        case 90:
        case 91:
            return make_error(prefix + "the secure connection to " + host + " failed (" + first_line(stderrText) + ").",
                              "Check the computer's date and time, and a proxy or antivirus that intercepts HTTPS.");
        default: break;
    }
    std::string detail = first_line(stderrText);
    return make_error(
        prefix + "curl exited with code " + std::to_string(exitCode) + (detail.empty() ? "." : ": " + detail), network);
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------
// curl
// ---------------------------------------------------------------------------------------------------------------

Downloader curl_downloader(ProcessRunner run) {
    if (!run) run = [](const ProcessOptions& o) { return fa::run_process(o); };
    return [run = std::move(run)](const DownloadRequest& rq) -> DownloadResult {
        DownloadResult out;
        auto fail = [&](Error e) {
            out.ok = false;
            out.error = std::move(e);
            return out;
        };
        const std::string what = rq.what.empty() ? rq.url : rq.what;
        std::string curl = which("curl");
#if defined(_WIN32)
        if (curl.empty()) {
            const char* root = std::getenv("SystemRoot");
            const stdfs::path candidate = stdfs::path(root ? root : "C:\\Windows") / "System32" / "curl.exe";
            std::error_code ec;
            if (stdfs::is_regular_file(candidate, ec)) curl = fs::path_to_utf8(candidate);
        }
#endif
        if (curl.empty())
            return fail(
                make_error("Cannot download " + what + ": the 'curl' program was not found.",
                           "curl comes with macOS, Windows 10 and later and most Linux systems; on Linux install it "
                           "(sudo apt install curl, sudo dnf install curl)."));
        const stdfs::path dest = fs::path_from_utf8(rq.destination);
        stdfs::path part = dest;
        part += ".part";
        std::error_code ec;
        stdfs::create_directories(dest.parent_path(), ec);
        stdfs::remove(part, ec);

        ProcessOptions po;
        // Six retries wait 1, 2, 4... 32 seconds: a server that answers 503 for half a minute is common.
        po.argv = {curl, "-fL", "-sS", "--retry", "6", "--connect-timeout", "30", "--proto-redir", "=https",
                   "--speed-limit", "1024", "--speed-time", "60",
                   // Where the redirects ended is the only thing curl writes to stdout (the body goes to -o).
                   "-w", "%{url_effective}"};
        if (rq.maxBytes) {
            po.argv.push_back("--max-filesize");
            po.argv.push_back(std::to_string(rq.maxBytes));
        }
        for (const std::string& h : rq.headers) {
            po.argv.push_back("-H");
            po.argv.push_back(h);
        }
        // run_process takes UTF-8 arguments: path::string() is the ANSI code page on Windows and breaks on accented user names.
        po.argv.insert(po.argv.end(), {"-o", fs::path_to_utf8(part), rq.url});
        po.captureStdout = true;
        po.maxCapture = 64 * 1024;
        po.cancel = rq.cancel;

        std::atomic<bool> done{false};
        std::thread poller;
        if (rq.onBytes) {
            poller = std::thread([&] {
                std::uint64_t last = ~std::uint64_t(0);
                while (!done.load()) {
                    std::error_code pec;
                    const std::uint64_t size = stdfs::file_size(part, pec);
                    if (!pec && size != last) {
                        last = size;
                        rq.onBytes(size);
                    }
                    for (int i = 0; i < 10 && !done.load(); ++i)
                        std::this_thread::sleep_for(std::chrono::milliseconds(50));
                }
            });
        }
        auto r = run(po);
        done = true;
        if (poller.joinable()) poller.join();

        if (!r.ok()) {
            stdfs::remove(part, ec);
            return fail(make_error("Cannot download " + what + ": " + r.error().message, r.error().hint));
        }
        if (r->cancelled || is_cancelled(rq.cancel)) {
            stdfs::remove(part, ec);
            out.cancelled = true;
            return fail(make_error("Downloading " + what + " was cancelled.", "Run it again to start over."));
        }
        const int curlCode = r->exitCode != 0 ? r->exitCode : curl_error_in(r->stderrText);
        if (curlCode != 0) {
            stdfs::remove(part, ec);
            Error e = curl_failure(curlCode, r->stderrText, what, rq.url, out.httpStatus);
            out.tooBig = curlCode == 63;  // curl's --max-filesize
            return fail(std::move(e));
        }
        out.finalUrl = std::string(trim(r->stdoutText));
        if (!stdfs::is_regular_file(part, ec))
            return fail(make_error("Downloading " + what + " finished but curl wrote no file at " +
                                       fs::path_to_utf8(part) + ".",
                                   "Check that the folder is writable."));
        stdfs::remove(dest, ec);
        stdfs::rename(part, dest, ec);
        if (ec)
            return fail(make_error("Cannot move the downloaded file into place (" + fs::path_to_utf8(dest) +
                                       "): " + ec.message(),
                                   "Check the free disk space and that the folder is writable."));
        return out;
    };
}

// ---------------------------------------------------------------------------------------------------------------
// SetupContext defaults
// ---------------------------------------------------------------------------------------------------------------

namespace {

std::string native_host() {
#if defined(_WIN32)
    return "windows";
#elif defined(__APPLE__)
    return "macos";
#else
    return "linux";
#endif
}

std::string native_arch() {
#if defined(__aarch64__) || defined(_M_ARM64)
    return "aarch64";
#else
    return "x64";
#endif
}

}  // namespace

std::string SetupContext::home_dir() const { return home.empty() ? factoria_home(env) : home; }
std::string SetupContext::host_os() const { return host.empty() ? native_host() : host; }
std::string SetupContext::host_architecture() const { return hostArch.empty() ? native_arch() : hostArch; }
std::string SetupContext::version() const {
    if (!engineVersion.empty()) return engineVersion;
    return FA_ENGINE_VERSION;
}
std::string SetupContext::config_path() const {
    return machineConfigPath.empty() ? machine_export_config_path(env) : machineConfigPath;
}
AndroidToolchainSearch SetupContext::search() const {
    return toolchainSearch ? *toolchainSearch : default_android_toolchain_search(env);
}
DownloadResult SetupContext::fetch(const DownloadRequest& request) const {
    DownloadRequest rq = request;
    if (!rq.cancel) rq.cancel = cancel;
    DownloadResult r = download ? download(rq) : curl_downloader(run)(rq);
    if (!r.ok) return r;
    // What came back is checked here, whatever downloads it: a download is only kept when it ended on a GitHub release
    // address (a redirect may lead anywhere) and is not bigger than the limit (curl's own limit needs a Content-Length).
    auto refuse = [&](Error e) {
        std::error_code ec;
        stdfs::remove(fs::os_path(fs::path_from_utf8(rq.destination)), ec);
        r.ok = false;
        r.tooBig = false;
        r.error = std::move(e);
        return r;
    };
    const std::string what = rq.what.empty() ? rq.url : rq.what;
    if (rq.githubReleaseOnly && !r.finalUrl.empty() && !release_download_host_allowed(r.finalUrl))
        return refuse(make_error("Downloading " + what + " ended at " + r.finalUrl +
                                     ", which is not a GitHub release address (https on github.com, "
                                     "objects.githubusercontent.com or release-assets.githubusercontent.com).",
                                 "The download was redirected away from GitHub, so it was thrown away. Try again "
                                 "later; if it keeps happening, check for a proxy that rewrites downloads."));
    if (rq.githubReleaseOnly && r.finalUrl.empty() && !download)
        return refuse(make_error("Downloading " + what + ": curl did not say where the download ended.",
                                 "Update curl, then run it again."));
    if (rq.maxBytes) {
        std::error_code ec;
        const std::uint64_t size = stdfs::file_size(fs::os_path(fs::path_from_utf8(rq.destination)), ec);
        if (ec)  // fail closed: a size that cannot be read is not a size under the cap
            return refuse(make_error("Downloading " + what + ": the size of the file that arrived cannot be read (" +
                                         ec.message() + ").",
                                     "Run it again; nothing was kept."));
        if (size > rq.maxBytes) {
            Error e = make_error("Downloading " + what + ": the file has " + std::to_string(size) +
                                     " bytes, more than the " + std::to_string(rq.maxBytes) + " it should have.",
                                 "The download is not the file it should be; nothing was kept.");
            r = refuse(std::move(e));
            r.tooBig = true;
            return r;
        }
    }
    return r;
}
Result<ProcessResult> SetupContext::run_process_with(const ProcessOptions& options) const {
    ProcessOptions po = options;
    if (!po.cancel) po.cancel = cancel;
    return run ? run(po) : fa::run_process(po);
}

}  // namespace fa

namespace fa::setup_detail {

std::string format_bytes(std::uint64_t bytes) {
    if (bytes >= (1ull << 30)) return std::format("{:.1f} GB", double(bytes) / double(1ull << 30));
    if (bytes >= (1ull << 20)) return std::format("{:.0f} MB", double(bytes) / double(1ull << 20));
    if (bytes >= 1024) return std::format("{:.0f} KB", double(bytes) / 1024.0);
    return std::to_string(bytes) + " bytes";
}

int megabytes(std::uint64_t bytes) { return int((bytes + (1ull << 20) - 1) >> 20); }

bool is_file(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_regular_file(p, ec);
}

bool is_dir(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_directory(p, ec);
}

// ---- the install bookkeeping ---------------------------------------------------------------------------------------

Installer::Installer(const SetupContext& context, std::string component)
    : ctx(context), staging_(fs::path_from_utf8(context.home_dir()) / "staging" / component),
      start_(std::chrono::steady_clock::now()) {
    report.component = std::move(component);
}

Installer::~Installer() {
    if (!staged_) return;
    std::error_code ec;
    fs::remove_tree(staging_, ec);
    stdfs::remove(staging_.parent_path(), ec);  // the staging folder itself, when nothing else is in it
}

stdfs::path Installer::staging() {
    if (!staged_) {
        std::error_code ec;
        fs::remove_tree(staging_, ec);  // what a crashed run left behind
        stdfs::create_directories(staging_, ec);
        staged_ = true;
    }
    return staging_;
}

stdfs::path Installer::make_staging_subdir(const std::string& name) {
    const stdfs::path dir = staging() / name;
    std::error_code ec;
    fs::remove_tree(dir, ec);
    stdfs::create_directories(dir, ec);
    return dir;
}

double Installer::elapsed() const {
    return std::chrono::duration<double>(std::chrono::steady_clock::now() - start_).count();
}

void Installer::add_step(SetupStep step) {
    if (step.outcome == "installed") report.changed = true;
    report.steps.push_back(std::move(step));
}

SetupResult Installer::fail(const Fail& f) { return fail(f.code, f.error); }

SetupResult Installer::fail(std::string code, Error error) {
    SetupResult r;
    r.ok = false;
    report.seconds = elapsed();
    r.report = std::move(report);
    r.code = std::move(code);
    r.error = std::move(error);
    return r;
}

void Installer::record_pin(const SetupPin& pin, bool hashChecked, std::string release, std::string check) {
    RecordedPin n{pin, hashChecked, std::move(release), std::move(check)};
    for (auto& p : pins_)
        if (p.pin.id == pin.id) {
            p = std::move(n);
            return;
        }
    pins_.push_back(std::move(n));
}

std::string pin_sha256(const SetupContext& ctx, const SetupPin& pin) {
    if (ctx.testSeams)
        if (auto it = ctx.testSeams->pinSha256.find(pin.id); it != ctx.testSeams->pinSha256.end()) return it->second;
    return pin.sha256;
}

stdfs::path pin_record_path(const SetupContext& ctx, const std::string& component) {
    return fs::path_from_utf8(ctx.home_dir()) / "tools" / "sources" / fs::path_from_utf8(component + ".json");
}

namespace {

struct PinNote {
    bool hashChecked = false;
    std::string version, release, check;
};

// The pins an earlier install recorded: pin id -> what it recorded.
std::map<std::string, PinNote> read_pin_record(const SetupContext& ctx, const std::string& component) {
    std::map<std::string, PinNote> out;
    auto text = fs::read_text(fs::path_to_utf8(pin_record_path(ctx, component)));
    if (!text.ok()) return out;
    auto json = parse_json(*text, "pin record");
    if (!json.ok() || !json->is_object()) return out;
    auto pins = json->find("pins");
    if (pins == json->end() || !pins->is_array()) return out;
    for (const Json& p : *pins) {
        if (!p.is_object() || !p.contains("pin") || !p["pin"].is_string()) continue;
        PinNote n;
        n.hashChecked = p.contains("hashChecked") && p["hashChecked"].is_boolean() && p["hashChecked"].get<bool>();
        const auto text_of = [&p](const char* key) {
            return p.contains(key) && p[key].is_string() ? p[key].get<std::string>() : std::string();
        };
        n.version = text_of("version");
        n.release = text_of("release");
        n.check = text_of("check");
        out[p["pin"].get<std::string>()] = std::move(n);
    }
    return out;
}

}  // namespace

std::vector<SetupOrigin> component_origin(const SetupContext& ctx, const std::string& component) {
    const std::map<std::string, PinNote> recorded = read_pin_record(ctx, component);
    std::vector<SetupOrigin> out;
    for (const SetupPin& p : setup_pins()) {
        if (p.component != component) continue;
        if (!p.host.empty() && p.host != ctx.host_os()) continue;
        if (!p.arch.empty() && p.arch != ctx.host_architecture()) continue;
        const auto it = recorded.find(p.id);
        if (!recorded.empty() && it == recorded.end()) continue;  // this install used other pins of the component
        // No record (installed by an older factoria or by hand): list a pin only when the files it names are in setup's
        // own folder. A JDK or SDK the user already had (a system JDK, Android Studio's SDK) was not downloaded by
        // setup.
        if (recorded.empty() && p.component == "android") {
            const stdfs::path own = fs::path_from_utf8(ctx.home_dir()) / "android";
            std::error_code ec;
            if (p.id == "jdk" && !stdfs::is_directory(own / "jdk", ec)) continue;
            if (p.id == "android-cmdline-tools" && !stdfs::is_directory(own / "sdk" / "cmdline-tools", ec)) continue;
        }
        SetupOrigin o;
        o.pin = p.id;
        o.version = p.version;
        o.urlHost = pin_url_host(p.url);
        o.source = p.source;
        o.hashChecked = it == recorded.end() ? "unknown" : it->second.hashChecked ? "yes" : "no";
        if (it != recorded.end()) {
            o.release = it->second.release;
            o.check = it->second.check;
            if (!it->second.version.empty()) o.version = it->second.version;  // what was installed, not what is pinned
        }
        out.push_back(std::move(o));
    }
    return out;
}

SetupResult Installer::finish() {
    SetupResult r;
    r.ok = true;
    if (!pins_.empty()) {
        // Merge with what earlier installs of the component recorded (an install may skip one of its downloads).
        std::map<std::string, PinNote> all = read_pin_record(ctx, report.component);
        for (const auto& p : pins_) all[p.pin.id] = PinNote{p.hashChecked, p.pin.version, p.release, p.check};
        Json arr = Json::array();
        for (const auto& [id, note] : all) {
            std::string version = note.version;
            if (version.empty())
                for (const SetupPin& p : setup_pins())
                    if (p.id == id) {
                        version = p.version;
                        break;
                    }
            Json entry = Json::object({{"pin", id}, {"version", version}, {"hashChecked", note.hashChecked}});
            if (!note.release.empty()) entry["release"] = note.release;
            if (!note.check.empty()) entry["check"] = note.check;
            arr.push_back(std::move(entry));
        }
        const Json doc = Json::object({{"component", report.component}, {"pins", arr}});
        // Best effort: a record that cannot be written leaves the status saying "unknown", never fails the install.
        (void)fs::write_text(fs::path_to_utf8(pin_record_path(ctx, report.component)), doc.dump(2) + "\n");
    }
    report.seconds = elapsed();
    r.report = std::move(report);
    return r;
}

// ---- network ---------------------------------------------------------------------------------------------------------

std::optional<Fail> download_file(const SetupContext& ctx, const std::string& url, const stdfs::path& destination,
                                  const std::string& what, std::uint64_t expectedBytes, std::uint64_t* bytes,
                                  const std::vector<std::string>& headers, std::uint64_t maxBytes,
                                  bool githubReleaseOnly) {
    DownloadRequest rq;
    rq.url = url;
    rq.destination = fs::path_to_utf8(destination);  // UTF-8, not the ANSI path::string() of Windows
    rq.headers = headers;
    rq.maxBytes = maxBytes;
    rq.githubReleaseOnly = githubReleaseOnly;
    rq.expectedBytes = expectedBytes;
    rq.what = what;
    ctx.say("Downloading " + what + (expectedBytes ? " (" + format_bytes(expectedBytes) + ")" : std::string()) + "...");
    auto lastBucket = std::make_shared<std::atomic<long>>(0);
    rq.onBytes = [&ctx, what, expectedBytes, lastBucket](std::uint64_t got) {
        const long bucket = expectedBytes ? long(got * 10 / expectedBytes) : long(got / (25ull << 20));
        long seen = lastBucket->load();
        if (bucket <= seen || !lastBucket->compare_exchange_strong(seen, bucket)) return;
        ctx.say("Downloading " + what + ": " + format_bytes(got) +
                (expectedBytes ? " of " + format_bytes(expectedBytes) + " (" +
                                     std::to_string(std::min<std::uint64_t>(100, got * 100 / expectedBytes)) + "%)"
                               : std::string()));
    };
    const DownloadResult r = ctx.fetch(rq);
    // A file bigger than its limit is refused like any other file that is not what the release lists (checksum_mismatch:
    // nothing was installed), whichever of curl's limit or the size of the file that arrived caught it.
    if (!r.ok)
        return Fail{r.cancelled || is_cancelled(ctx.cancel) ? "cancelled"
                    : r.tooBig                              ? "checksum_mismatch"
                                                            : "network",
                    r.error};
    if (bytes) {
        std::error_code ec;
        *bytes = stdfs::file_size(fs::os_path(destination), ec);
        if (ec) *bytes = 0;
    }
    return std::nullopt;
}

// The most a JSON or XML listing may have unless the caller says another cap (a release, a JDK listing or a licence text
// are a few KB): the reply is read into memory, so a server that sends more is refused.
constexpr std::uint64_t kMaxTextBytes = 4ull << 20;

std::optional<Fail> fetch_text(const SetupContext& ctx, const std::string& url, const std::string& what,
                               const stdfs::path& scratch, std::string& out, int* httpStatus,
                               const std::vector<std::string>& headers, std::uint64_t maxBytes) {
    static std::atomic<int> counter{0};
    const stdfs::path file =
        scratch / ("fetch-" + std::to_string(process_id()) + "-" + std::to_string(++counter) + ".txt");
    DownloadRequest rq;
    rq.url = url;
    rq.destination = fs::path_to_utf8(file);
    rq.headers = headers;
    rq.what = what;
    rq.maxBytes = maxBytes ? maxBytes : kMaxTextBytes;
    const DownloadResult r = ctx.fetch(rq);
    if (httpStatus) *httpStatus = r.httpStatus;
    // A file bigger than its limit is refused like any other file that is not what the release lists (checksum_mismatch:
    // nothing was installed), whichever of curl's limit or the size of the file that arrived caught it. The server may be
    // sending an error page or a list that changed, so the hint names the address and says to try again later.
    if (!r.ok) {
        if (r.tooBig && !r.cancelled && !is_cancelled(ctx.cancel)) {
            Error e = r.error;
            e.hint = "Nothing was installed. The reply from " + url + " is bigger than the " +
                     format_bytes(rq.maxBytes) + " that " + what +
                     " can have: the server may be sending an error page or a list that changed. Try again later; "
                     "if it keeps happening, open that address in a browser to see what it sends.";
            return Fail{"checksum_mismatch", std::move(e)};
        }
        return Fail{r.cancelled || is_cancelled(ctx.cancel) ? "cancelled" : "network", r.error};
    }
    auto text = tooling_detail::read_file(file);
    std::error_code ec;
    stdfs::remove(file, ec);
    if (!text)
        return Fail{"failed", make_error("Cannot read what was downloaded for " + what + ".",
                                         "Check the free disk space and try again.")};
    out = std::move(*text);
    return std::nullopt;
}

std::optional<Fail> verify_checksum(const stdfs::path& file, const std::string& type, const std::string& expected,
                                    const std::string& what) {
    if (type != "sha1" && type != "sha256")
        return Fail{"failed", make_error("Unknown checksum type '" + type + "' for " + what + ".",
                                         "This is a bug in FactorIA; please report it.")};
    auto actual = type == "sha1" ? sha1_file_hex(file) : sha256_file_hex(file);
    if (!actual.ok()) return Fail{"failed", actual.error()};
    if (to_lower(*actual) != to_lower(expected))
        return Fail{"checksum_mismatch",
                    make_error("The download of " + what + " is damaged or was changed on the way: its " + type +
                                   " is " + *actual + " but the publisher lists " + expected + ".",
                               "Nothing was installed. Run it again; if it keeps failing, check for a proxy or "
                               "antivirus that rewrites downloads.")};
    return std::nullopt;
}

// ---- files ----------------------------------------------------------------------------------------------------------

std::optional<Fail> extract_archive(const SetupContext& ctx, const stdfs::path& archive, const stdfs::path& destination,
                                    const std::vector<std::string>& only) {
    std::error_code ec;
    stdfs::create_directories(fs::os_path(destination),
                              ec);  // `\\?\` form on Windows: a long home folder may pass MAX_PATH
    const std::string archiveName = fs::path_to_utf8(archive.filename());
    const std::string name = to_lower(archiveName);
    const bool zip = ends_with(name, ".zip");
    const bool tarball = ends_with(name, ".tar.gz") || ends_with(name, ".tgz");
    if (!zip && !tarball)
        return Fail{"failed",
                    make_error("Cannot unpack " + archiveName + ": only .zip and .tar.gz archives are supported.",
                               "This is a bug in FactorIA; please report it.")};
    const std::string os = ctx.host_os();
    // run_process takes UTF-8 arguments (it converts them to UTF-16 for CreateProcessW), so the paths are handed over as UTF-8,
    // never as path::string(), which is the ANSI code page on Windows. What tar.exe then does with a name outside that code
    // page is up to the tool (it is bsdtar): a failure names the program, its exit code and its first message line.
    const std::string archiveArg = fs::path_to_utf8(archive);
    const std::string destinationArg = fs::path_to_utf8(destination);
    ProcessOptions po;
    if (os == "linux") {
        if (zip) {
            const std::string unzip = which("unzip");
            if (unzip.empty())
                return Fail{
                    "failed",
                    make_error("Cannot unpack " + archiveName + ": the 'unzip' program is missing.",
                               "Install it (sudo apt install unzip, sudo dnf install unzip) and run the setup again.")};
            po.argv = {unzip, "-q", "-o", archiveArg};
            po.argv.insert(po.argv.end(), only.begin(), only.end());  // the entry list goes before -d
            po.argv.insert(po.argv.end(), {"-d", destinationArg});
        } else {
            po.argv = {"tar", "--no-same-owner", "-xzf", archiveArg, "-C", destinationArg};
            po.argv.insert(po.argv.end(), only.begin(), only.end());
        }
    } else if (os == "macos") {
        // bsdtar reads .zip and .tar.gz alike; the system one, not whatever tar a PATH has first.
        po.argv = {is_file("/usr/bin/tar") ? "/usr/bin/tar" : "tar", "-xf", archiveArg, "-C", destinationArg};
        po.argv.insert(po.argv.end(), only.begin(), only.end());
    } else {
        const char* root = std::getenv("SystemRoot");
        stdfs::path tar = stdfs::path(root ? root : "C:\\Windows") / "System32" / "tar.exe";
        po.argv = {is_file(tar) ? fs::path_to_utf8(tar) : std::string("tar"), "-xf", archiveArg, "-C", destinationArg};
        po.argv.insert(po.argv.end(), only.begin(), only.end());
    }
    ctx.say("Unpacking " + archiveName + "...");
    auto r = ctx.run_process_with(po);
    if (!r.ok())
        return Fail{"failed", make_error("Cannot unpack " + archiveName + ": " + r.error().message,
                                         r.error().hint.empty() ? "Check that the archive tool of this system works."
                                                                : r.error().hint)};
    if (r->cancelled || is_cancelled(ctx.cancel))
        return Fail{"cancelled", make_error("Unpacking " + archiveName + " was cancelled.")};
    if (r->exitCode != 0) {
        std::string detail = first_line(r->stderrText);
        std::string hint = "The download may be damaged, or the disk is full: run it again.";
        if (!only.empty())
            hint += " If the message names an entry the archive does not hold, the release changed its layout: update "
                    "FactorIA.";
        return Fail{"failed", make_error("Cannot unpack " + archiveName + ": " + po.argv[0] + " exited with code " +
                                             std::to_string(r->exitCode) + (detail.empty() ? "." : ": " + detail),
                                         hint)};
    }
    return std::nullopt;
}

int current_process_id() { return process_id(); }

std::optional<Fail> replace_dir(const stdfs::path& from, const stdfs::path& to) {
    static std::atomic<int> counter{0};
    std::error_code ec;
    stdfs::create_directories(to.parent_path(), ec);
    stdfs::path aside;
    if (stdfs::exists(to, ec)) {
        aside = to;
        aside += ".old-" + std::to_string(process_id()) + "-" + std::to_string(++counter);
        stdfs::rename(to, aside, ec);
        if (ec)
            return Fail{
                "failed",
                make_error("Cannot replace " + fs::path_to_utf8(to) + ": " + ec.message(),
                           "Close the programs that use files in that folder (a build, an editor) and run it again.")};
    }
    stdfs::rename(from, to, ec);
    if (ec) {
        const std::string message = ec.message();
        if (!aside.empty()) stdfs::rename(aside, to, ec);
        return Fail{"failed",
                    make_error("Cannot move " + fs::path_to_utf8(from) + " to " + fs::path_to_utf8(to) + ": " + message,
                               "Check the free disk space and that the folder is writable.")};
    }
    if (!aside.empty()) fs::remove_tree(aside, ec);
    return std::nullopt;
}

stdfs::path single_child_dir(const stdfs::path& root) {
    std::error_code ec;
    stdfs::path only;
    int count = 0;
    for (const auto& entry : stdfs::directory_iterator(root, ec)) {
        ++count;
        only = entry.path();
    }
    if (count == 1 && is_dir(only)) return only;
    return root;
}

void make_executable(const stdfs::path& file) {
#if !defined(_WIN32)
    std::error_code ec;
    stdfs::permissions(file, stdfs::perms::owner_exec | stdfs::perms::group_exec | stdfs::perms::others_exec,
                       stdfs::perm_options::add, ec);
#else
    (void)file;
#endif
}

void make_tree_executable(const stdfs::path& dir) {
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec))
        if (it->is_regular_file(ec)) make_executable(it->path());
}

}  // namespace fa::setup_detail
