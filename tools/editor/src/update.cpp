// Engine updates from GitHub Releases: see fa/editor/update.h.
#include "fa/core/engine_version.h"
#include "fa/editor/update.h"

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <fstream>
#include <vector>

#include "ai_chat.h"  // utf8_path
#include "fa/ai/process.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/process.h"
#include "fa/core/strings.h"
#include "fa/tooling/export.h"  // executable_dir
#include "fa/tooling/release_keys.h"
#include "fa/tooling/setup.h"        // editor_restart_command
#include "fa/tooling/setup_parse.h"  // kSetupReleaseRepo
#include "fa/tooling/user_config.h"

#if defined(_WIN32)
#include <windows.h>
#else
#include <unistd.h>
#endif

namespace fa {
namespace stdfs = std::filesystem;

namespace {

#if defined(_WIN32)
constexpr const char* kExe = ".exe";
#else
constexpr const char* kExe = "";
#endif

std::string strip_v(std::string tag) { return !tag.empty() && (tag[0] == 'v' || tag[0] == 'V') ? tag.substr(1) : tag; }

std::vector<long> version_parts(std::string_view v) {
    std::vector<long> parts;
    std::string s = strip_v(std::string(v));
    for (const char* p = s.c_str(); *p;) {
        char* end = nullptr;
        parts.push_back(std::strtol(p, &end, 10));
        if (end == p || *end != '.') break;  // "1.2.3-beta": the suffix is ignored
        p = end + 1;
    }
    return parts;
}

// A string field of a GitHub reply ("" when missing or null: GitHub sends "body": null for empty notes).
std::string str(const Json& j, const char* key) {
    auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// Windows' own bsdtar unpacks .zip; a Git for Windows `tar` found first in PATH would not.
std::string tar_exe() {
#if defined(_WIN32)
    const char* root = std::getenv("SystemRoot");
    return std::string(root ? root : "C:\\Windows") + "\\System32\\tar.exe";
#else
    return "tar";
#endif
}

// The host of an https address, lower case; "" for anything else, for an address with a user name (https://github.com@evil.test/)
// and for a port other than 443.
std::string https_host(std::string_view url) {
    constexpr std::string_view kScheme = "https://";
    if (url.size() <= kScheme.size()) return {};
    for (std::size_t i = 0; i < kScheme.size(); ++i)
        if (std::tolower(static_cast<unsigned char>(url[i])) != kScheme[i]) return {};
    std::string_view rest = url.substr(kScheme.size());
    std::string_view authority = rest.substr(0, rest.find_first_of("/?#"));
    if (authority.find('@') != std::string_view::npos || authority.find('\\') != std::string_view::npos) return {};
    if (const std::size_t colon = authority.find(':'); colon != std::string_view::npos) {
        if (authority.substr(colon) != ":443") return {};
        authority = authority.substr(0, colon);
    }
    std::string host(authority);
    for (char& c : host) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return host;
}

// "refused": what a verification failure of install_update says, with the way out.
Error refusal(const UpdateInfo& info, const std::string& message, const std::string& hint) {
    return make_error("The update to " + info.latest + " was refused and nothing was changed: " + message,
                      (hint.empty() ? std::string() : hint + " ") +
                          "To install this version anyway, download it from " +
                          (info.releasesUrl.empty() ? update_releases_url() : info.releasesUrl) +
                          " and check it as described in docs/GETTING_STARTED.md, \"Check your download\".");
}

#if defined(__APPLE__)
// "TeamIdentifier=ABCDE12345" of `codesign -dv`; "" for an unsigned or ad-hoc signed file ("not set") and when codesign fails.
std::string team_id_of(const stdfs::path& file) {
    ai::ProcessOptions po;
    po.argv = {"codesign", "-dv", "--verbose=2", editor::utf8_string(file)};
    auto r = ai::run_process(po);
    if (!r) return {};
    const std::string& text = r->stderrText;
    const std::string key = "TeamIdentifier=";
    const std::size_t at = text.find(key);
    if (at == std::string::npos) return {};
    std::size_t end = text.find_first_of("\r\n", at);
    std::string id = text.substr(at + key.size(), end == std::string::npos ? std::string::npos : end - at - key.size());
    return id == "not set" ? std::string() : id;
}
#endif

// A small text of the release (SHA256SUMS, its signature): from an allowed address, whole, at most `maxBytes`.
Result<std::string> fetch_release_file(const UpdateInfo& info, const ai::HttpTransport& http, const std::string& url,
                                       const std::string& what, std::size_t maxBytes) {
    ai::HttpRequest rq;
    rq.method = "GET";
    rq.url = url;
    rq.timeoutSeconds = 60;
    rq.connectTimeoutSeconds = 15;
    ai::HttpResponse resp = http(rq);
    if (!resp.ok())
        return refusal(info,
                       "Downloading " + what + " from " + url +
                           " failed: " + (resp.error.empty() ? "HTTP " + std::to_string(resp.status) : resp.error),
                       "Check the internet connection and try again.");
    if (!resp.finalUrl.empty() && !update_url_allowed(resp.finalUrl))
        return refusal(info, what + " came from " + resp.finalUrl + ", which is not a GitHub release address.",
                       "The download was redirected away from GitHub.");
    if (resp.body.size() > maxBytes)
        return refusal(info,
                       what + " is " + std::to_string(resp.body.size()) + " bytes, more than the " +
                           std::to_string(maxBytes) + " a release's file has.",
                       "");
    return std::move(resp.body);
}

}  // namespace

std::string update_releases_url() {
    const std::string repo = update_repo();
    return "https://github.com/" + (repo.empty() ? std::string(kSetupReleaseRepo) : repo) + "/releases";
}

bool update_url_allowed(std::string_view url) {
    const std::string host = https_host(url);
    return host == "github.com" || (ends_with(host, std::string_view(".githubusercontent.com")) && host.size() > 22);
}

std::vector<stdfs::path> find_macho_files(const stdfs::path& root) {
    std::vector<stdfs::path> out;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        std::error_code fec;
        if (!it->is_regular_file(fec) || it->is_symlink(fec)) continue;
        std::ifstream f(it->path(), std::ios::binary);
        unsigned char b[8] = {};
        f.read(reinterpret_cast<char*>(b), sizeof b);
        if (f.gcount() < 8) continue;
        const std::uint32_t big =
            (std::uint32_t(b[0]) << 24) | (std::uint32_t(b[1]) << 16) | (std::uint32_t(b[2]) << 8) | b[3];
        const std::uint32_t little =
            (std::uint32_t(b[3]) << 24) | (std::uint32_t(b[2]) << 16) | (std::uint32_t(b[1]) << 8) | b[0];
        bool macho = big == 0xFEEDFACEu || big == 0xFEEDFACFu || little == 0xFEEDFACEu || little == 0xFEEDFACFu;
        if (big ==
            0xCAFEBABEu) {  // a universal binary; a Java class file has the same magic and a version here (45 and up)
            const std::uint32_t count =
                (std::uint32_t(b[4]) << 24) | (std::uint32_t(b[5]) << 16) | (std::uint32_t(b[6]) << 8) | b[7];
            macho = count >= 1 && count < 30;
        }
        if (macho) out.push_back(stdfs::relative(it->path(), root, fec));
    }
    std::sort(out.begin(), out.end());
    return out;
}

Result<void> check_code_signatures(const stdfs::path& root, const std::string& expectedTeamId) {
#if defined(__APPLE__)
    // Every Mach-O that will replace a file of the installation: the program, its player, sokol-shdc, any dylib. Done before the
    // first file is swapped, so a package that fails leaves the installation alone.
    const std::vector<stdfs::path> files = find_macho_files(root);
    if (files.empty()) return {};
    std::string team = expectedTeamId;
    if (team.empty()) {
        const stdfs::path self = executable_dir() / "factoria";
        team = team_id_of(self);
        if (team.empty())
            return make_error(
                "The running factoria (" + editor::utf8_string(self) +
                    ") has no Apple Team ID (it is unsigned, or only signed ad hoc), so the new programs cannot be "
                    "compared with it.",
                "Install the update by hand from the Releases page, or run a factoria downloaded from there.");
    }
    for (const stdfs::path& rel : files) {
        const stdfs::path file = root / rel;
        const std::string name = editor::utf8_string(rel);
        ai::ProcessOptions po;
        po.argv = {"codesign", "--verify", "--strict", editor::utf8_string(file)};
        po.timeoutSeconds = 120;
        auto r = ai::run_process(po);
        if (!r) return make_error("Cannot run codesign to check " + name + ": " + r.error().message, "");
        if (r->exitCode != 0)
            return make_error(name + " does not pass `codesign --verify --strict`: " +
                                  std::string(fa::trim(r->stderrText.empty() ? r->stdoutText : r->stderrText)),
                              "The file is unsigned or was changed after it was signed.");
        const std::string got = team_id_of(file);
        if (got != team)
            return make_error(name + " carries the Team ID " + (got.empty() ? "(none)" : got) +
                                  " but the running factoria carries " + team + ".",
                              "The update was not signed by the same developer as this FactorIA.");
    }
    return {};
#else
    (void)root;
    (void)expectedTeamId;
    // Windows: Authenticode (WinVerifyTrust) is future work; it needs the code-signing certificate of milestone M8 (the releases
    // are not Authenticode-signed yet). Until then the signed SHA256SUMS above is the whole check.
    return {};
#endif
}

std::string update_settings_file() {
    const std::string dir = user_config_dir();
    return dir.empty() ? std::string() : fs::path_to_utf8(fs::path_from_utf8(dir) / "update.json");
}

bool update_check_enabled(const std::string& file) {
    if (file.empty()) return true;
    std::error_code ec;
    if (!stdfs::exists(fs::path_from_utf8(file), ec)) return true;
    auto j = load_json_file(file);
    if (!j || !j->is_object()) return true;
    auto it = j->find("checkAtStart");
    return it == j->end() || !it->is_boolean() || it->get<bool>();
}

Result<void> set_update_check_enabled(const std::string& file, bool enabled) {
    if (file.empty()) return make_error("No folder for the editor's settings is known on this machine.", "");
    std::error_code ec;
    stdfs::create_directories(fs::path_from_utf8(file).parent_path(), ec);
    return save_json_file(file, Json::object({{"checkAtStart", enabled}}));
}

std::string update_repo() {
    // Started from the AppImage: its files are a read-only mount that install_update cannot replace. Updating means
    // downloading the newer AppImage (docs/GETTING_STARTED.md, "Updates"), so the editor does not offer it.
    if (std::getenv("APPIMAGE")) return {};
    return FA_UPDATE_REPO;
}

std::string update_package_name() {
#if defined(_WIN32)
    return "FactorIA-windows-x64.zip";
#elif defined(__APPLE__)
    // A universal binary (arm64 + x86_64). Editors up to 0.1.2 look for FactorIA-macos-arm64.tar.gz, so
    // .github/workflows/release.yml still uploads this very file under that name too: drop that copy once nobody
    // runs those editors.
    return "FactorIA-macos-universal.tar.gz";
#else
    return "FactorIA-linux-x64.tar.gz";
#endif
}

bool version_newer(std::string_view a, std::string_view b) {
    std::vector<long> x = version_parts(a), y = version_parts(b);
    std::size_t n = std::max(x.size(), y.size());
    x.resize(n), y.resize(n);
    return x > y;
}

Result<UpdateInfo> parse_releases(const Json& releases, std::string_view current) {
    UpdateInfo info;
    info.current = std::string(current);
    if (!releases.is_array())
        return make_error("GitHub releases: expected a JSON array, got " + releases.dump().substr(0, 200));
    std::vector<const Json*> newer;
    for (const Json& r : releases) {
        if (!r.is_object() || r.value("draft", false) || r.value("prerelease", false)) continue;
        if (version_newer(str(r, "tag_name"), current)) newer.push_back(&r);
    }
    if (newer.empty()) return info;
    std::sort(newer.begin(), newer.end(),
              [](const Json* a, const Json* b) { return version_newer(str(*a, "tag_name"), str(*b, "tag_name")); });
    const Json& latest = *newer.front();
    std::string tag = str(latest, "tag_name");
    const std::string package = update_package_name();
    if (auto assets = latest.find("assets"); assets != latest.end() && assets->is_array())
        for (const Json& a : *assets) {
            if (!a.is_object()) continue;
            const std::string name = str(a, "name");
            if (name == package) {
                info.packageUrl = str(a, "browser_download_url");
                if (a.contains("size") && a["size"].is_number_integer() && a["size"].get<std::int64_t>() > 0)
                    info.packageSize = a["size"].get<std::uint64_t>();
            } else if (name == "SHA256SUMS") {
                info.manifestUrl = str(a, "browser_download_url");
            } else if (name == "SHA256SUMS.sig") {
                info.signatureUrl = str(a, "browser_download_url");
            }
        }
    info.releasesUrl = update_releases_url();
    if (info.packageUrl.empty())
        return make_error("Release " + tag + " has no " + package + " package (yet)",
                          "its packages may still be uploading: try again in a few minutes, or download it from the "
                          "Releases page");
    info.latest = strip_v(tag);
    for (const Json* r : newer) {
        std::string name = str(*r, "name"), body = str(*r, "body");
        info.notes += "# " + (name.empty() ? "FactorIA " + str(*r, "tag_name") : name) + "\n\n" +
                      (body.empty() ? "(no release notes)" : body) + "\n\n";
    }
    return info;
}

Result<UpdateInfo> check_for_update(const ai::HttpTransport& http) {
    if (update_repo().empty()) return UpdateInfo{FA_ENGINE_VERSION};
    ai::HttpRequest rq;
    rq.method = "GET";
    rq.url = "https://api.github.com/repos/" + update_repo() + "/releases?per_page=30";
    rq.headers = {{"Accept", "application/vnd.github+json"}};
    rq.timeoutSeconds = 20;
    rq.connectTimeoutSeconds = 10;
    ai::HttpResponse resp = http(rq);
    if (resp.status == 0)
        return make_error("Cannot reach GitHub to check for updates: " + resp.error, "check the internet connection");
    if (!resp.ok())
        return make_error("GitHub answered " + std::to_string(resp.status) + " to " + rq.url + ": " +
                              resp.body.substr(0, 300),
                          resp.status == 403 ? "GitHub limits unauthenticated requests per hour: try again later" : "");
    auto json = parse_json(resp.body, rq.url);
    if (!json) return json.error();
    return parse_releases(*json, FA_ENGINE_VERSION);
}

Result<void> install_update(const UpdateInfo& info, const stdfs::path& installDir,
                            const std::function<void(double)>& progress, const ai::HttpTransport& http,
                            const UpdateTrust& trust) {
    std::error_code ec;
    const stdfs::path staging = installDir / ".update";
    const std::string where = editor::utf8_string(installDir);
    const std::string package = update_package_name();

    // 0. What is checked before anything is written: the release has its signed list, and every address is GitHub's.
    if (!info.verifiable())
        return refusal(info,
                       "release " + info.latest +
                           " has no SHA256SUMS and SHA256SUMS.sig, so its download cannot be verified (releases before "
                           "0.40.0 are not signed).",
                       "");
    const std::pair<std::string, const std::string*> addresses[] = {
        {"the package", &info.packageUrl}, {"SHA256SUMS", &info.manifestUrl}, {"SHA256SUMS.sig", &info.signatureUrl}};
    for (const auto& [what, url] : addresses)
        if (!update_url_allowed(*url))
            return refusal(info,
                           what + " would be downloaded from '" + *url +
                               "', which is not https on github.com or githubusercontent.com.",
                           "FactorIA only updates from GitHub's release hosts.");
    if (info.packageSize == 0)
        return refusal(info, "GitHub lists no size for " + package + ", so the download cannot be checked against it.",
                       "");

    stdfs::remove_all(staging, ec);
    stdfs::create_directories(staging / "x", ec);
    if (ec)
        return make_error("Cannot write to " + where + ": " + ec.message(),
                          "move the FactorIA folder somewhere you can write, such as C:\\FactorIA or ~/FactorIA, "
                          "and open it from there");
    auto fail = [&](std::string message, std::string hint = {}) {
        stdfs::remove_all(staging, ec);
        return Result<void>(make_error(std::move(message), std::move(hint)));
    };
    auto refuse = [&](const std::string& message, const std::string& hint) {
        stdfs::remove_all(staging, ec);
        return Result<void>(refusal(info, message, hint));
    };

    // 1. The signed list of checksums: the signature of a FactorIA release key, and an entry for this package.
    auto sums = fetch_release_file(info, http, info.manifestUrl, "SHA256SUMS", 1 << 20);
    if (!sums) return fail(sums.error().message, sums.error().hint);
    auto sig = fetch_release_file(info, http, info.signatureUrl, "SHA256SUMS.sig", 4096);
    if (!sig) return fail(sig.error().message, sig.error().hint);
    auto manifest = trust.releaseKeys.empty() ? verify_release_manifest(crypto::as_bytes(*sums), crypto::as_bytes(*sig))
                                              : verify_release_manifest_with(trust.releaseKeys, crypto::as_bytes(*sums),
                                                                             crypto::as_bytes(*sig));
    if (!manifest)
        return refuse("the signed list of the release (SHA256SUMS) failed its check: " + manifest.error().message,
                      manifest.error().hint);
    if (!manifest->sha256.count(package))
        return refuse("the signed list of the release has no entry for " + package + ".",
                      "The release is incomplete or damaged.");

    // 2. Download, with the size GitHub lists as the limit.
    const stdfs::path archive = staging / package;
    {
        std::ofstream out(archive, std::ios::binary);
        std::uint64_t got = 0;
        bool tooBig = false;
        ai::HttpRequest rq;
        rq.method = "GET";
        rq.url = info.packageUrl;
        rq.timeoutSeconds = 1800;
        rq.onData = [&](std::string_view chunk) {
            got += chunk.size();
            if (got > info.packageSize) {
                tooBig = true;
                return false;
            }
            out.write(chunk.data(), std::streamsize(chunk.size()));
            if (progress) progress(std::min(1.0, double(got) / double(info.packageSize)));
            return bool(out);
        };
        ai::HttpResponse resp = http(rq);
        out.close();
        if (tooBig)
            return refuse(package + " is bigger than the " + std::to_string(info.packageSize) +
                              " bytes GitHub lists for it.",
                          "The download is not the file of the release.");
        if (!resp.ok() || !out)
            return fail("Downloading " + info.packageUrl +
                            " failed: " + (resp.error.empty() ? "HTTP " + std::to_string(resp.status) : resp.error),
                        "check the internet connection and the free disk space, then try again");
        if (!resp.finalUrl.empty() && !update_url_allowed(resp.finalUrl))
            return refuse(package + " came from " + resp.finalUrl + ", which is not a GitHub release address.",
                          "The download was redirected away from GitHub.");
        if (got != info.packageSize)
            return refuse(package + " has " + std::to_string(got) + " bytes but GitHub lists " +
                              std::to_string(info.packageSize) + ".",
                          "The download is incomplete or damaged: try again.");
    }
    auto sha = sha256_file_hex(archive);
    if (!sha) return fail(sha.error().message, sha.error().hint);
    if (auto ok = check_release_digest(*manifest, package, *sha); !ok)
        return refuse(ok.error().message, ok.error().hint);

    // 3. Unpack. The package holds one folder, FactorIA/, with the files that go next to factoria.
    ai::ProcessOptions po;
    po.argv = {tar_exe(), "-xf", editor::utf8_string(archive), "-C", editor::utf8_string(staging / "x")};
    auto tar = ai::run_process(po);
    const stdfs::path src = staging / "x" / "FactorIA";
    if (!tar || tar->exitCode != 0)
        return fail("Cannot unpack " + editor::utf8_string(archive) + ": " +
                        (tar ? tar->stderrText : tar.error().message),
                    "the download may be damaged: try again");
    if (!stdfs::is_regular_file(src / (std::string("factoria") + kExe), ec))
        return fail("The package " + update_package_name() + " has no FactorIA/factoria" + kExe,
                    "download the package from the Releases page and unzip it over this folder");

    // 4. Before the first swap: on macOS every program of the package is signed by the developer of this factoria.
    if (auto signedOk = check_code_signatures(src, trust.teamId.value_or(std::string())); !signedOk)
        return refuse(signedOk.error().message, signedOk.error().hint);

    // 5. Swap the files: the old ones become <name>.old; on failure put them back.
    struct Swapped {
        stdfs::path dst;
        bool hadOld;
    };
    std::vector<Swapped> done;
    std::string error;
    for (const auto& entry : stdfs::directory_iterator(src, ec)) {
        // Files, and folders such as mobile/ (the prebuilt Android and iOS players that `factoria export` uses: they must
        // match this factoria), are swapped whole.
        if (!entry.is_regular_file(ec) && !entry.is_directory(ec)) continue;
        stdfs::path dst = installDir / entry.path().filename(), old = dst;
        old += ".old";
        bool had = stdfs::exists(dst, ec);
        if (had) {
            stdfs::remove_all(old, ec);
            stdfs::rename(dst, old, ec);
            if (ec) {
                error = "cannot rename " + editor::utf8_string(dst) + ": " + ec.message();
                break;
            }
        }
        stdfs::rename(entry.path(), dst, ec);
        if (ec) {
            error = "cannot replace " + editor::utf8_string(dst) + ": " + ec.message();
            if (had) stdfs::rename(old, dst, ec);
            break;
        }
        done.push_back({dst, had});
    }
    if (!error.empty()) {
        for (auto it = done.rbegin(); it != done.rend(); ++it) {
            stdfs::remove_all(it->dst, ec);
            stdfs::path old = it->dst;
            old += ".old";
            if (it->hadOld) stdfs::rename(old, it->dst, ec);
        }
        return fail("Update to " + info.latest + " failed, the old version was kept: " + error,
                    "close other programs that use files in " + where + " and try again");
    }
    stdfs::remove_all(staging, ec);
    return {};
}

void remove_update_leftovers(const stdfs::path& installDir) {
    std::error_code ec;
    stdfs::remove_all(installDir / ".update", ec);
    for (const auto& entry : stdfs::directory_iterator(installDir, ec)) {
        const stdfs::path& p = entry.path();
        // Only the <name>.old of a file or folder that is still there: the ones install_update made. A running one (the
        // old editor that just restarted) cannot be removed on Windows yet; the next start does it.
        if (p.extension() == ".old" && stdfs::exists(p.parent_path() / p.stem(), ec)) stdfs::remove_all(p, ec);
    }
}

Result<void> start_editor_process(const std::string& projectDir) {
    // Through the launcher the user pinned (the Dock or taskbar icon), when it is ours: a bare `factoria` would show a
    // second FactorIA icon next to it. Any failure falls back to starting the program itself.
    std::error_code absEc;
    const stdfs::path absProject =
        projectDir.empty() ? stdfs::path() : stdfs::absolute(editor::utf8_path(projectDir), absEc);
#if defined(_WIN32)
    const std::vector<std::string> viaLauncher =
        editor_restart_command(SetupContext{}, editor::utf8_string(absProject));
#else
    // macOS: a helper that waits until this editor is gone, so the new one takes the pinned Dock icon.
    const std::vector<std::string> viaLauncher =
        editor_restart_command(SetupContext{}, editor::utf8_string(absProject), static_cast<long long>(getpid()));
#endif
    if (!viaLauncher.empty()) {
#if defined(_WIN32)
        std::wstring cmd = L"\"" + editor::utf8_path(viaLauncher[0]).wstring() + L"\"";
        if (viaLauncher.size() > 1)
            cmd += L" \"" + editor::utf8_path(viaLauncher[1]).wstring() + L"\"";  // none: start screen
        STARTUPINFOW si{};
        si.cb = sizeof si;
        PROCESS_INFORMATION pi{};
        if (CreateProcessW(editor::utf8_path(viaLauncher[0]).c_str(), cmd.data(), nullptr, nullptr, FALSE,
                           CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi)) {
            CloseHandle(pi.hThread);
            CloseHandle(pi.hProcess);
            return {};
        }
#else
        // Detached and not waited for: it waits for this process to exit.
        std::vector<char*> argv;
        for (const std::string& a : viaLauncher) argv.push_back(const_cast<char*>(a.c_str()));
        argv.push_back(nullptr);
        if (pid_t pid = fork(); pid == 0) {
            setsid();  // outlives this editor
            execv(argv[0], argv.data());
            _exit(127);
        } else if (pid > 0) {
            return {};
        }
#endif
    }
    stdfs::path exe = executable_dir() / (std::string("factoria") + kExe);
    stdfs::path project = editor::utf8_path(projectDir);
#if defined(_WIN32)
    std::wstring cmd = L"\"" + exe.wstring() + L"\" editor";
    if (!projectDir.empty()) cmd += L" \"" + project.wstring() + L"\"";
    STARTUPINFOW si{};
    si.cb = sizeof si;
    PROCESS_INFORMATION pi{};
    if (!CreateProcessW(exe.c_str(), cmd.data(), nullptr, nullptr, FALSE, CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi))
        return make_error("Cannot start " + editor::utf8_string(exe) + " (error " + std::to_string(GetLastError()) +
                              ")",
                          "open the editor again yourself");
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
#else
    std::string exeS = exe.string(), projS = project.string();
    pid_t pid = fork();
    if (pid < 0) return make_error("Cannot start " + exeS + ": fork failed", "open the editor again yourself");
    if (pid == 0) {
        setsid();  // outlives this editor
        execl(exeS.c_str(), exeS.c_str(), "editor", projS.empty() ? static_cast<const char*>(nullptr) : projS.c_str(),
              static_cast<char*>(nullptr));
        _exit(127);
    }
#endif
    return {};
}

}  // namespace fa
