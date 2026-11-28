// The table of what `factoria setup` downloads (fa/tooling/setup_pins.h). The only file of the setup installers with
// download addresses; setup.h keeps the hashes the scripts and CI read.
#include "fa/tooling/setup_pins.h"

#include <algorithm>

#include "fa/tooling/setup.h"
#include "fa/tooling/setup_parse.h"

namespace fa {

namespace {

constexpr const char* kCmakeDownloadBase = "https://github.com/Kitware/CMake/releases/download/v";

// The SHA-256 values of Kitware's own `cmake-3.31.6-SHA-256.txt` (https://github.com/Kitware/CMake/releases/tag/v3.31.6),
// copied by hand once when the pin was made; the install no longer reads that file. Raising kSetupCmakeVersion means
// copying the five values again (a test fails until the version in the table matches).
struct CmakeAsset {
    const char* host;
    const char* arch;
    const char* name;  // after "cmake-<version>-"
    const char* sha256;
    int sizeMb;
};
constexpr CmakeAsset kCmakeAssets[] = {
    {"macos", "", "macos-universal.tar.gz", "330b9514f5112e5ed4fb08b8b05803b776fd9b539a6ae12927d14dcc0ee2ba8d", 60},
    {"windows", "x64", "windows-x86_64.zip", "d163cd3ab4959b0a53fa8988f2ddbd2e6c501658201e6a154386bad9dbe4f836", 45},
    {"windows", "aarch64", "windows-arm64.zip", "fa648fd417f44e6cb08928964a480ade0d18df421f9b623639dba22f9b301e4e", 40},
    {"linux", "x64", "linux-x86_64.tar.gz", "5a1133ff103c71eb5120e2cc3de922733e7d8a26a98ae716397e8676adb367bf", 50},
    {"linux", "aarch64", "linux-aarch64.tar.gz", "b4cc788d63112b2749b40627e719eb5d3b8ed8f00c36d77189f4019cfe64bc9e",
     50},
};

// emsdk (the installer of the Emscripten SDK, https://github.com/emscripten-core/emsdk): the commit the tag
// kSetupEmscriptenVersion points at and the SHA-256 of GitHub's archive of that commit. `emsdk install` then fetches the
// toolchain (clang, node, python...) with emsdk's own checks: that part is not pinned by FactorIA.
constexpr const char* kEmsdkCommit = "a2b92777574c2feda07994cd4f1079a3dfc151f8";  // tag 6.0.10
constexpr const char* kEmsdkSha256 = "668af94e63a2c906cd2c06f9f4be031754bebb5537eb15eb89db84bef7a46acd";

std::vector<SetupPin> build() {
    std::vector<SetupPin> v;
    auto add = [&](std::string id, std::string component, std::string what, std::string version, std::string host,
                   std::string arch, std::string url, std::string sha, int sizeMb, std::string licence,
                   const char* source = kPinSourcePinned) {
        SetupPin p;
        p.id = std::move(id);
        p.component = std::move(component);
        p.what = std::move(what);
        p.version = std::move(version);
        p.host = std::move(host);
        p.arch = std::move(arch);
        p.url = std::move(url);
        p.sha256 = std::move(sha);
        p.sizeMb = sizeMb;
        p.licence = std::move(licence);
        p.source = source;
        v.push_back(std::move(p));
    };

    // CMake
    for (const CmakeAsset& a : kCmakeAssets)
        add("cmake", "cmake", "CMake (Kitware's official release)", kSetupCmakeVersion, a.host, a.arch,
            std::string(kCmakeDownloadBase) + kSetupCmakeVersion + "/cmake-" + kSetupCmakeVersion + "-" + a.name,
            a.sha256, a.sizeMb, "BSD-3-Clause");

    // The Emscripten SDK installer
    add("emsdk", "webplayer", "emsdk, the Emscripten SDK installer (GitHub archive of one commit)",
        kSetupEmscriptenVersion, "", "",
        std::string("https://github.com/emscripten-core/emsdk/archive/") + kEmsdkCommit + ".tar.gz", kEmsdkSha256, 1,
        "MIT");

    // AppImage tools
    add("appimagetool", "appimage", "appimagetool", kSetupAppimagetoolVersion, "linux", "x64",
        std::string("https://github.com/AppImage/appimagetool/releases/download/") + kSetupAppimagetoolVersion +
            "/appimagetool-x86_64.AppImage",
        kSetupAppimagetoolSha256, 15, "MIT");
    add("appimage-runtime", "appimage", "AppImage runtime (type2-runtime)", kSetupAppImageRuntimeVersion, "linux",
        "x64",
        std::string("https://github.com/AppImage/type2-runtime/releases/download/") + kSetupAppImageRuntimeVersion +
            "/runtime-x86_64",
        kSetupAppImageRuntimeSha256, 1, "MIT");

    // sokol-shdc
    for (const SokolShdcBinary& b : kSetupSokolShdcBinaries)
        add("sokol-shdc", "shaders", "sokol-shdc, the shader cross-compiler (sokol-tools-bin)", kSetupSokolShdcCommit,
            b.host, b.arch,
            std::string("https://raw.githubusercontent.com/floooh/sokol-tools-bin/") + kSetupSokolShdcCommit + "/bin/" +
                b.dir + "/sokol-shdc" + (std::string(b.host) == "windows" ? ".exe" : ""),
            b.sha256, std::string(b.host) == "windows" ? 8 : 12, "see LICENSE in floooh/sokol-tools-bin");

    // ffmpeg
    for (const FfmpegBinary& b : kSetupFfmpegBinaries)
        add("ffmpeg", "ffmpeg", "ffmpeg static build (eugeneware/ffmpeg-static)", kSetupFfmpegRelease, b.host, b.arch,
            std::string("https://github.com/eugeneware/ffmpeg-static/releases/download/") + kSetupFfmpegRelease +
                "/ffmpeg-" + b.asset + ".gz",
            b.sha256, b.sizeMb, "GPL-2.0-or-later (a GPL build with libx264)");

    // DirectStorage
    add("directstorage", "directstorage", "Microsoft.Direct3D.DirectStorage (NuGet package)",
        kSetupDirectStorage.version, "", "",
        std::string("https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.directstorage/") +
            kSetupDirectStorage.version + "/microsoft.direct3d.directstorage." + kSetupDirectStorage.version + ".nupkg",
        kSetupDirectStorage.sha256, kSetupDirectStorage.sizeMb,
        "Microsoft's licence in the package (kept with the DLLs)");

    // DXC
    for (const DxcBuild& b : kSetupDxcBuilds)
        add("dxc", "dxc", "DXC, Microsoft's DirectX Shader Compiler", kSetupDxcVersion, b.host, b.arch,
            std::string("https://github.com/microsoft/DirectXShaderCompiler/releases/download/") + kSetupDxcRelease +
                "/" + b.asset,
            b.sha256, b.sizeMb,
            "LLVM Apache-2.0 with LLVM exceptions / NCSA, and Microsoft's own (kept with the compiler)");

    // Vendor SDKs
    for (const VendorSdk* sdk : kSetupVendorSdks) {
        const bool archive = *sdk->archiveUrl != '\0';
        add(sdk->id, sdk->id, sdk->title, sdk->version, "", "", archive ? sdk->archiveUrl : sdk->baseUrl,
            archive ? sdk->archiveSha256 : "", sdk->sizeMb, sdk->licenseTitle,
            archive ? kPinSourcePinned : kPinSourcePerFile);
    }

    // What the vendor's own listing checks: kept on the vendor's checksum, not pinned
    add("jdk", "android", "Eclipse Temurin JDK (Adoptium's listing of the newest build)",
        std::to_string(kSetupJdkMajor) + " (newest)", "", "",
        "https://api.adoptium.net/v3/assets/latest/" + std::to_string(kSetupJdkMajor) + "/hotspot", "", 200,
        "GPL-2.0 with the Classpath Exception", kPinSourceVendor);
    add("android-cmdline-tools", "android", "Android command-line tools (Google's repository listing)",
        std::string(kSetupAndroidCmdlineTools).substr(std::string(kSetupAndroidCmdlineTools).find(';') + 1), "", "",
        kSdkRepositoryUrl, "", 150, "Android Software Development Kit License Agreement", kPinSourceVendor);

    // The players are FactorIA's own release: the packages are checked against the release's SHA256SUMS, whose signature
    // (SHA256SUMS.sig) is checked against the release keys compiled into factoria. A release older than 0.40.0 has no such
    // list: its packages are checked against the SHA-256 GitHub shows for them, and the pin record says so.
    add("players", "players", "factoria_player packages of this factoria's release (github.com/OxtailGames/FactorIA)",
        "this factoria's release", "", "", "https://github.com/OxtailGames/FactorIA/releases", "", 250, "MIT",
        kPinSourceSigned);
    return v;
}

}  // namespace

const std::vector<SetupPin>& setup_pins() {
    static const std::vector<SetupPin> pins = build();
    return pins;
}

const SetupPin* find_setup_pin(const std::string& id, const std::string& host, const std::string& arch) {
    for (const SetupPin& p : setup_pins())
        if (p.id == id && (p.host.empty() || p.host == host) && (p.arch.empty() || p.arch == arch)) return &p;
    return nullptr;
}

std::string pin_url_host(const std::string& url) {
    const std::string prefix = "https://";
    if (url.compare(0, prefix.size(), prefix) != 0) return {};
    const std::size_t end = url.find_first_of("/?#", prefix.size());
    return url.substr(prefix.size(), end == std::string::npos ? std::string::npos : end - prefix.size());
}

bool is_pin_host_allowed(const std::string& host) {
    static const char* const hosts[] = {"github.com", "raw.githubusercontent.com", "api.nuget.org", "api.adoptium.net",
                                        "dl.google.com"};
    return std::any_of(std::begin(hosts), std::end(hosts), [&](const char* h) { return host == h; });
}

std::string pin_file_name(const SetupPin& pin) {
    const std::size_t slash = pin.url.rfind('/');
    return slash == std::string::npos ? pin.url : pin.url.substr(slash + 1);
}

}  // namespace fa
