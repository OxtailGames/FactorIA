// Finding the active OpenXR runtime: every search path with files in a temporary folder, and manifests that are wrong.
// The Linux, Windows and Android searches run on every host: the machine is an Environment.
#include <doctest.h>

#include <chrono>
#include <map>
#include <string>

#include "fa/core/fs.h"
#include "xr/xr_discovery.h"

using namespace fa;
using namespace fa::xr;
namespace stdfs = std::filesystem;

namespace {

struct TempDir {
    stdfs::path path;
    TempDir() {
        static int counter = 0;
        const auto stamp = std::chrono::steady_clock::now().time_since_epoch().count();
        path = stdfs::temp_directory_path() /
               ("fa_xr_" + std::to_string(stamp) + "_" + std::to_string(++counter));
        stdfs::create_directories(path);
        path = stdfs::canonical(path);
    }
    ~TempDir() {
        std::error_code ec;
        stdfs::remove_all(path, ec);
    }
};

std::string manifest_text(const std::string& library, const std::string& name = "A runtime") {
    return R"({"file_format_version":"1.0.0","runtime":{"name":")" + name + R"(","library_path":")" + library +
           R"("}})";
}

void write(const stdfs::path& file, const std::string& text) {
    REQUIRE(fs::write_text(fs::path_to_utf8(file), text).ok());
}

struct Machine {
    TempDir dir;
    Environment env;
    std::map<std::string, stdfs::path> variables;

    explicit Machine(Os os) {
        env.os = os;
        env.arch = "x86_64";
        env.root = dir.path / "root";
        env.variable = [this](const char* name) -> std::optional<stdfs::path> {
            const auto it = variables.find(name);
            if (it == variables.end()) return std::nullopt;
            return it->second;
        };
    }
    // A manifest of a runtime called `name` at `relative` inside the machine's folder.
    stdfs::path install(const stdfs::path& relative, const std::string& name) {
        const stdfs::path file = dir.path / relative;
        write(file, manifest_text("libruntime.so", name));
        return file;
    }
    std::string found() {
        const Discovery d = discover(env);
        if (d.problem) return "problem: " + d.problem->message;
        return d.manifest ? d.manifest->name + " from " + d.source : "nothing";
    }
};

}  // namespace

TEST_CASE("xr manifest: library paths, names and renamed functions") {
    const stdfs::path file = stdfs::path(u8"/opt/runtimes/é/active.json");
    Result<Manifest> relative = parse_manifest(manifest_text("../lib/libr.so"), file);
    REQUIRE(relative.ok());
    CHECK(relative->library == stdfs::path(u8"/opt/runtimes/lib/libr.so"));
    CHECK_FALSE(relative->bareName);
    CHECK(relative->name == "A runtime");
    CHECK(relative->negotiateFunction == "xrNegotiateLoaderRuntimeInterface");

    Result<Manifest> bare = parse_manifest("\xEF\xBB\xBF" + manifest_text("libopenxr_monado.so"), file);
    REQUIRE(bare.ok());
    CHECK(bare->bareName);
    CHECK(fs::path_to_utf8(bare->library) == "libopenxr_monado.so");

#if !defined(_WIN32)
    Result<Manifest> absolute = parse_manifest(manifest_text("/usr/lib/libr.so"), file);
    REQUIRE(absolute.ok());
    CHECK(fs::path_to_utf8(absolute->library) == "/usr/lib/libr.so");
    CHECK_FALSE(absolute->bareName);
#endif

    Result<Manifest> renamed = parse_manifest(
        R"({"file_format_version":"1.0.0","runtime":{"library_path":"r.so",
            "functions":{"xrNegotiateLoaderRuntimeInterface":"my_negotiate"}}})",
        file);
    REQUIRE(renamed.ok());
    CHECK(renamed->negotiateFunction == "my_negotiate");
    CHECK(renamed->name.empty());
}

TEST_CASE("xr manifest: what is wrong is said with its place") {
    const stdfs::path file = stdfs::path(u8"/opt/r.json");
    const auto error = [&](const std::string& text) {
        Result<Manifest> m = parse_manifest(text, file);
        REQUIRE_FALSE(m.ok());
        CHECK(m.error().message.find("r.json") != std::string::npos);
        CHECK_FALSE(m.error().hint.empty());
        return m.error().message;
    };
    error("not json");
    error("[1, 2]");
    CHECK(error("{}").find("file_format_version") != std::string::npos);
    CHECK(error(R"({"file_format_version":"2.0.0","runtime":{"library_path":"a"}})").find("2.0.0") !=
          std::string::npos);
    CHECK(error(R"({"file_format_version":")" + std::string(5000, '9') + R"("})").size() < 1000);
    CHECK(error(R"({"file_format_version":1})").find("file_format_version") != std::string::npos);
    CHECK(error(R"({"file_format_version":"1.0.0"})").find("/runtime") != std::string::npos);
    CHECK(error(R"({"file_format_version":"1.0.0","runtime":[]})").find("/runtime") != std::string::npos);
    for (const char* runtime : {R"({})", R"({"library_path":5})", R"({"library_path":""})",
                                R"({"library_path":"a\u0000b"})"})
        CHECK(error(std::string(R"({"file_format_version":"1.0.0","runtime":)") + runtime + "}")
                  .find("/runtime/library_path") != std::string::npos);
    error(manifest_text(std::string(kMaxManifestPathBytes + 1, 'a')));
    error(manifest_text("r.so", std::string(300, 'n')));
    for (const char* functions : {R"(3)", R"({"xrNegotiateLoaderRuntimeInterface":4})",
                                  R"({"xrNegotiateLoaderRuntimeInterface":"a b"})",
                                  R"({"xrNegotiateLoaderRuntimeInterface":""})"})
        CHECK(error(std::string(R"({"file_format_version":"1.0.0","runtime":{"library_path":"r","functions":)") +
                    functions + "}}")
                  .find("/runtime/functions") != std::string::npos);
    error(std::string(100000, '['));
}

TEST_CASE("xr manifest: a file that is too big, a folder or nothing") {
    TempDir dir;
    write(dir.path / "big.json", manifest_text("r.so") + std::string(kMaxManifestBytes, ' '));
    Result<Manifest> big = read_manifest(dir.path / "big.json");
    REQUIRE_FALSE(big.ok());
    CHECK(big.error().message.find("big.json") != std::string::npos);
    CHECK_FALSE(read_manifest(dir.path).ok());
    CHECK_FALSE(read_manifest(dir.path / "none.json").ok());
    write(dir.path / u8"café.json", manifest_text("./r.so"));
    Result<Manifest> accented = read_manifest(dir.path / u8"café.json");
    REQUIRE(accented.ok());
    CHECK(accented->library == dir.path / "r.so");
}

TEST_CASE("xr discovery: nothing installed, and the manifest given by hand") {
    for (Os os : {Os::Linux, Os::Windows, Os::Android, Os::MacOs, Os::Other}) {
        Machine m(os);
        CHECK(m.found() == "nothing");
        const stdfs::path file = m.install("given.json", "Given");
        const Discovery d = discover(m.env, file);
        REQUIRE(d.manifest);
        CHECK(d.source == "given");
        const Discovery missing = discover(m.env, m.dir.path / "none.json");
        CHECK_FALSE(missing.manifest);
        REQUIRE(missing.problem);
    }
}

TEST_CASE("xr discovery: XR_RUNTIME_JSON, ignored by an elevated process") {
    Machine m(Os::Linux);
    m.variables["XR_RUNTIME_JSON"] = m.install("mine.json", "Mine");
    m.install("root/etc/openxr/1/active_runtime.json", "System");
    CHECK(m.found() == "Mine from XR_RUNTIME_JSON");
    m.env.elevated = true;
    CHECK(m.found() == "System from active_runtime");
    m.env.elevated = false;
    m.variables["XR_RUNTIME_JSON"] = m.dir.path / "gone.json";
    CHECK(m.found().rfind("problem: ", 0) == 0);  // never another runtime instead
}

TEST_CASE("xr discovery: the Linux folders, the first that has a manifest") {
    Machine m(Os::Linux);
    m.install("root/etc/openxr/1/active_runtime.json", "etc");
    CHECK(m.found() == "etc from active_runtime");
    m.install("root/etc/openxr/1/active_runtime.x86_64.json", "etc of this processor");
    CHECK(m.found() == "etc of this processor from active_runtime");
    m.install("root/etc/openxr/1/active_runtime.aarch64.json", "another processor");
    CHECK(m.found() == "etc of this processor from active_runtime");
    m.install("root/etc/xdg/openxr/1/active_runtime.json", "xdg default");
    CHECK(m.found() == "xdg default from active_runtime");
    m.install("home/.config/openxr/1/active_runtime.json", "home");
    m.variables["HOME"] = m.dir.path / "home";
    CHECK(m.found() == "home from active_runtime");
    m.install("config/openxr/1/active_runtime.json", "XDG_CONFIG_HOME");
    m.variables["XDG_CONFIG_HOME"] = m.dir.path / "config";
    CHECK(m.found() == "XDG_CONFIG_HOME from active_runtime");
    m.variables["XDG_CONFIG_HOME"] = "relative/folder";  // the XDG rule: ignored
    CHECK(m.found() == "home from active_runtime");

    // A broken manifest of the first folder is reported, not skipped.
    write(m.dir.path / "home/.config/openxr/1/active_runtime.json", "{");
    CHECK(m.found().rfind("problem: ", 0) == 0);
}

#if !defined(_WIN32)  // XDG_CONFIG_DIRS is a ':' list, and a Windows test folder has a drive letter
TEST_CASE("xr discovery: XDG_CONFIG_DIRS in order, and a link to nothing") {
    Machine m(Os::Linux);
    m.install("second/openxr/1/active_runtime.json", "second");
    m.install("third/openxr/1/active_runtime.json", "third");
    m.variables["XDG_CONFIG_DIRS"] = (m.dir.path / "first").string() + "::" + (m.dir.path / "second").string() + ":" +
                                     (m.dir.path / "third").string();
    CHECK(m.found() == "second from active_runtime");
    stdfs::create_directories(m.dir.path / "first/openxr/1");
    std::error_code ec;
    stdfs::create_symlink(m.dir.path / "removed.json", m.dir.path / "first/openxr/1/active_runtime.json", ec);
    REQUIRE_FALSE(ec);
    CHECK(m.found().rfind("problem: ", 0) == 0);  // an uninstalled runtime that is still the active one
}
#endif

TEST_CASE("xr discovery: Windows asks the registry, Android the broker and then the system folders") {
    Machine windows(Os::Windows);
    windows.install("root/etc/openxr/1/active_runtime.json", "a Linux file");
    const stdfs::path named = windows.install("vendor/runtime.json", "Registered");
    CHECK(windows.found() == "nothing");
    windows.env.registry = [named]() -> std::optional<stdfs::path> { return named; };
    CHECK(windows.found() == "Registered from registry");

    Machine android(Os::Android);
    android.env.arch = "aarch64";
    const char* folders[] = {"product", "odm", "oem", "vendor", "system"};
    for (int i = 4; i >= 0; --i) {
        android.install(stdfs::path("root") / folders[i] / "etc/openxr/1/active_runtime.json", folders[i]);
        CHECK(android.found() == std::string(folders[i]) + " from active_runtime");
    }
    android.install("root/product/etc/openxr/1/active_runtime.aarch64.json", "product 64");
    CHECK(android.found() == "product 64 from active_runtime");
    const stdfs::path brokered = android.install("broker.json", "Broker");
    android.env.broker = [brokered]() -> std::optional<stdfs::path> { return brokered; };
    CHECK(android.found() == "Broker from broker");

    Machine mac(Os::MacOs);
    mac.install("root/etc/openxr/1/active_runtime.json", "a Linux file");
    CHECK(mac.found() == "nothing");
}

TEST_CASE("xr discovery: the machine's own environment can be read") {
    const Environment env = Environment::system();
    CHECK_FALSE(env.arch.empty());
    REQUIRE(env.variable);
    CHECK_FALSE(env.variable("FA_XR_A_VARIABLE_NOBODY_SETS").has_value());
}
