// The table of what `factoria setup` downloads (fa/tooling/setup_pins.h): every entry is well formed, the installers hold no
// download address of their own, and the docs list every entry.
#include <doctest.h>

#include <cctype>
#include <filesystem>
#include <fstream>
#include <set>
#include <sstream>
#include <string>
#include <vector>

#include "fa/tooling/setup.h"
#include "fa/tooling/setup_pins.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

bool is_hex64(const std::string& s) {
    if (s.size() != 64) return false;
    for (char c : s)
        if (!std::isxdigit(static_cast<unsigned char>(c)) || std::isupper(static_cast<unsigned char>(c))) return false;
    return true;
}

}  // namespace

TEST_CASE("setup pins: every entry has an https URL on an allowed host, a version and a SHA-256 or a marked source") {
    std::set<std::string> keys;
    std::set<std::string> ids;
    for (const SetupPin& p : setup_pins()) {
        CAPTURE(p.id);
        CAPTURE(p.url);
        CHECK_FALSE(p.id.empty());
        CHECK_FALSE(p.component.empty());
        CHECK_FALSE(p.what.empty());
        CHECK_FALSE(p.version.empty());
        CHECK_FALSE(p.licence.empty());
        CHECK(p.url.rfind("https://", 0) == 0);
        CHECK(is_pin_host_allowed(pin_url_host(p.url)));
        CHECK(keys.insert(p.id + "|" + p.host + "|" + p.arch).second);  // no duplicate
        ids.insert(p.id);
        if (p.source == kPinSourcePinned) {
            CHECK(is_hex64(p.sha256));
        } else {
            CHECK(p.sha256.empty());
            // Only the entries whose checksum comes from the vendor's own HTTPS listing may go without a pin, and they say so.
            CHECK((p.source == kPinSourceVendor || p.source == kPinSourcePerFile || p.source == kPinSourceSigned));
        }
    }
    for (const SetupPin& p : setup_pins()) {
        if (p.source == kPinSourceVendor) CHECK((p.id == "jdk" || p.id == "android-cmdline-tools"));
        if (p.source == kPinSourcePerFile) CHECK(p.id == "fidelityfx");
        // FactorIA's own release: the packages are in the release's signed SHA256SUMS (setup_players.cpp).
        if (p.source == kPinSourceSigned) CHECK(p.id == "players");
    }
    for (const char* id :
         {"cmake", "emsdk", "appimagetool", "appimage-runtime", "sokol-shdc", "ffmpeg", "directstorage", "dxc",
          "streamline", "xess", "fidelityfx", "jdk", "android-cmdline-tools", "players"})
        CHECK_MESSAGE(ids.count(id) == 1, "no pin named " << id);
}

TEST_CASE("setup pins: CMake and emsdk are pinned to a version, a hash and a commit") {
    int cmake = 0;
    for (const SetupPin& p : setup_pins())
        if (p.id == "cmake") {
            ++cmake;
            CHECK(p.version == kSetupCmakeVersion);
            CHECK(p.url.find(std::string("/v") + kSetupCmakeVersion + "/cmake-" + kSetupCmakeVersion + "-") !=
                  std::string::npos);
            CHECK(p.url.find("SHA-256") == std::string::npos);
        }
    CHECK(cmake == 5);
    const SetupPin* mac = find_setup_pin("cmake", "macos", "aarch64");
    REQUIRE(mac != nullptr);
    CHECK(pin_file_name(*mac) == std::string("cmake-") + kSetupCmakeVersion + "-macos-universal.tar.gz");
    CHECK(find_setup_pin("cmake", "linux", "x64") != nullptr);
    CHECK(find_setup_pin("cmake", "windows", "x64") != nullptr);

    const SetupPin* emsdk = find_setup_pin("emsdk");
    REQUIRE(emsdk != nullptr);
    CHECK(emsdk->version == kSetupEmscriptenVersion);
    const std::string prefix = "https://github.com/emscripten-core/emsdk/archive/";
    REQUIRE(emsdk->url.rfind(prefix, 0) == 0);
    const std::string commit = emsdk->url.substr(prefix.size(), emsdk->url.size() - prefix.size() - 7);  // - ".tar.gz"
    CHECK(commit.size() == 40);  // a commit, never a branch such as refs/heads/main
    CHECK(emsdk->url.find("refs/heads") == std::string::npos);
}

TEST_CASE("setup pins: the table is built from the pins setup.h keeps for scripts and CI") {
    for (const FfmpegBinary& b : kSetupFfmpegBinaries) {
        const SetupPin* p = find_setup_pin("ffmpeg", b.host, b.arch);
        REQUIRE(p != nullptr);
        CHECK(p->sha256 == b.sha256);
    }
    for (const DxcBuild& b : kSetupDxcBuilds) {
        const SetupPin* p = find_setup_pin("dxc", b.host, b.arch);
        REQUIRE(p != nullptr);
        CHECK(p->sha256 == b.sha256);
        CHECK(pin_file_name(*p) == b.asset);
    }
    for (const SokolShdcBinary& b : kSetupSokolShdcBinaries) {
        const SetupPin* p = find_setup_pin("sokol-shdc", b.host, b.arch);
        REQUIRE(p != nullptr);
        CHECK(p->sha256 == b.sha256);
        CHECK(p->url.find(std::string("/") + kSetupSokolShdcCommit + "/bin/" + b.dir + "/") != std::string::npos);
    }
    CHECK(find_setup_pin("appimagetool", "linux", "x64")->sha256 == kSetupAppimagetoolSha256);
    CHECK(find_setup_pin("appimage-runtime", "linux", "x64")->sha256 == kSetupAppImageRuntimeSha256);
    CHECK(find_setup_pin("directstorage")->sha256 == kSetupDirectStorage.sha256);
    for (const VendorSdk* sdk : kSetupVendorSdks) {
        const SetupPin* p = find_setup_pin(sdk->id);
        REQUIRE(p != nullptr);
        if (*sdk->archiveUrl) {
            CHECK(p->url == sdk->archiveUrl);
            CHECK(p->sha256 == sdk->archiveSha256);
        } else {
            CHECK(p->source == kPinSourcePerFile);
            for (int i = 0; i < sdk->fileCount; ++i) CHECK(is_hex64(sdk->files[i].sha256));
        }
    }
}

namespace {

struct AllowedUrl {
    const char* file;
    const char* fragment;
};

// The addresses an installer file may name outside setup_pins.cpp. Every other http(s) address of a line is an unpinned
// download (or a host nobody reviewed) and fails the scan.
const AllowedUrl kAllowedUrls[] = {
    {"setup_parse.cpp",
     "https://github.com/"},  // is_trusted_download_url and parse_github_release: checks, not downloads
    {"setup_players.cpp", "https://api.github.com/"},  // the release listing of `setup players` (not a download)
    {"setup_players.cpp", "https://github.com/"},      // a link in a message
};

// Hosts that only appear as a link in a message or as an XML name space: nothing is fetched from them.
const char* const kMessageHosts[] = {"developer.android.com", "adoptium.net", "cmake.org", "ffmpeg.org",
                                     "apps.apple.com",        "www.apple.com"};

// The hosts of every http(s) address on `line` that neither the table (setup_pins.cpp) nor the two lists above account
// for.
std::vector<std::string> unaccounted_hosts(const std::string& file, const std::string& line) {
    std::vector<std::string> bad;
    for (std::size_t at = line.find("://"); at != std::string::npos; at = line.find("://", at + 3)) {
        std::size_t begin = at;
        while (begin > 0 && std::isalpha(static_cast<unsigned char>(line[begin - 1]))) --begin;
        const std::string scheme = line.substr(begin, at - begin);
        if (scheme != "https" && scheme != "http") continue;
        std::size_t end = at + 3;
        while (end < line.size() &&
               (std::isalnum(static_cast<unsigned char>(line[end])) || line[end] == '.' || line[end] == '-'))
            ++end;
        const std::string host = line.substr(at + 3, end - at - 3);
        bool ok = false;
        for (const char* m : kMessageHosts)
            if (host == m) ok = true;
        for (const AllowedUrl& a : kAllowedUrls)
            if (file == a.file && line.compare(begin, std::string(a.fragment).size(), a.fragment) == 0) ok = true;
        if (!ok) bad.push_back(scheme + "://" + host);
    }
    return bad;
}

}  // namespace

TEST_CASE("setup pins: no installer holds a download address of its own") {
    // The scan flags what it does not know: an unpinned download URL, a new host, a plain http address.
    CHECK(unaccounted_hosts("setup_cmake.cpp", "const char* u = \"https://example.com/cmake.tar.gz\";").size() == 1);
    CHECK(unaccounted_hosts("setup_cmake.cpp", "\"https://github.com/Kitware/CMake/releases/download/v1/x.zip\"")
              .size() == 1);
    CHECK(unaccounted_hosts("setup_ffmpeg.cpp", "\"http://ffmpeg.org/download.html\"").empty());  // a link in a message
    CHECK(unaccounted_hosts("setup_parse.cpp", "\"https://github.com/\" + repo").empty());
    CHECK(unaccounted_hosts("setup_players.cpp", "\"https://dl.google.com/x\"").size() == 1);

    int files = 0;
    const stdfs::path dir = stdfs::path(FA_REPO_ROOT) / "tools" / "common" / "src";
    for (const auto& entry : stdfs::directory_iterator(dir)) {
        const std::string name = entry.path().filename().string();
        if (name.rfind("setup_", 0) != 0 || entry.path().extension() != ".cpp" || name == "setup_pins.cpp") continue;
        ++files;
        std::ifstream in(entry.path(), std::ios::binary);
        std::string line;
        int n = 0;
        while (std::getline(in, line)) {
            ++n;
            for (const std::string& host : unaccounted_hosts(name, line))
                CHECK_MESSAGE(false, name << ":" << n << " has an address no pin accounts for (" << host
                                          << "); put a download in tools/common/src/setup_pins.cpp");
        }
    }
    CHECK(files >= 15);
}

TEST_CASE("setup pins: the docs list every pin") {
    const std::string doc = testing::read_all(stdfs::path(FA_REPO_ROOT) / "docs" / "exporting" / "EXPORTING_SETUP.md");
    const std::size_t at = doc.find("### What setup downloads");
    REQUIRE(at != std::string::npos);
    const std::string section = doc.substr(at);
    for (const SetupPin& p : setup_pins()) {
        INFO("the pin " << p.id << " is not in the table of \"What setup downloads\"");
        CHECK(section.find("| `" + p.id + "` |") != std::string::npos);
        CHECK(section.find(p.version) != std::string::npos);
    }
}
