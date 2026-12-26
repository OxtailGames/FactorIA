#include "xr/xr_discovery.h"

#include <fstream>
#include <system_error>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/platform/openxr.h"
#include "xr/xr_system.h"

namespace fa::xr {

namespace {

constexpr std::size_t kMaxNameBytes = 256;
constexpr std::size_t kMaxFunctionNameBytes = 128;

// The member `key` of an object, or null: never operator[] on a key that may be missing.
const Json* member(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

}  // namespace

bool exported_name(std::string_view name) {
    if (name.empty() || name.size() > kMaxFunctionNameBytes) return false;
    for (std::size_t i = 0; i < name.size(); ++i) {
        const char c = name[i];
        const bool letter = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
        if (!letter && !(i > 0 && c >= '0' && c <= '9')) return false;
    }
    return true;
}

Result<Manifest> parse_manifest(std::string_view text, const std::filesystem::path& file) {
    const std::string shown = fs::path_to_utf8(file);
    const char* reinstall = "reinstall the headset's software, or choose another active OpenXR runtime";
    const auto bad = [&](const std::string& what) {
        return Error{"OpenXR runtime manifest " + shown + ": " + what, reinstall};
    };
    if (text.size() > kMaxManifestBytes)
        return bad("it is larger than " + std::to_string(kMaxManifestBytes) + " bytes");
    if (text.starts_with("\xef\xbb\xbf")) text.remove_prefix(3);
    Result<Json> parsed = parse_json(text, shown);
    if (!parsed) return Error{"OpenXR runtime manifest " + parsed.error().message, reinstall};
    const Json& root = *parsed;
    if (!root.is_object()) return bad("it is not a JSON object");

    const Json* version = member(root, "file_format_version");
    if (!version || !version->is_string()) return bad("/file_format_version: a string is required");
    const std::string& format = version->get_ref<const std::string&>();
    if (format != "1.0.0")
        return bad("/file_format_version is " +
                   (format.size() <= 32 ? "\"" + format + "\"" : std::string("another version")) +
                   ": the engine reads version 1.0.0");

    const Json* runtime = member(root, "runtime");
    if (!runtime || !runtime->is_object()) return bad("/runtime: an object is required");
    const Json* path = member(*runtime, "library_path");
    if (!path || !path->is_string()) return bad("/runtime/library_path: a string is required");
    const std::string& library = path->get_ref<const std::string&>();
    if (library.empty() || library.size() > kMaxManifestPathBytes || library.find('\0') != std::string::npos)
        return bad("/runtime/library_path: 1 to " + std::to_string(kMaxManifestPathBytes) +
                   " bytes of a path are required");

    Manifest manifest;
    manifest.file = file;
    manifest.negotiateFunction = openxr::XR_NEGOTIATE_FUNCTION_NAME;
    const std::filesystem::path wanted = fs::path_from_utf8(library);
    if (wanted.is_absolute()) {
        manifest.library = wanted;
    } else if (wanted.has_parent_path() || wanted.has_root_path()) {
        manifest.library = (file.parent_path() / wanted).lexically_normal();
    } else {
        manifest.library = wanted;
        manifest.bareName = true;
    }

    if (const Json* name = member(*runtime, "name")) {
        if (!name->is_string()) return bad("/runtime/name: a string is required");
        manifest.name = name->get_ref<const std::string&>();
        if (manifest.name.size() > kMaxNameBytes) return bad("/runtime/name is longer than 256 bytes");
    }
    if (const Json* functions = member(*runtime, "functions")) {
        if (!functions->is_object()) return bad("/runtime/functions: an object is required");
        for (const auto& [function, symbol] :
             {std::pair{openxr::XR_NEGOTIATE_FUNCTION_NAME, &manifest.negotiateFunction},
              std::pair{openxr::XR_INITIALIZE_LOADER_FUNCTION_NAME, &manifest.initFunction}}) {
            const Json* renamed = member(*functions, function);
            if (!renamed) continue;
            if (!renamed->is_string() || !exported_name(renamed->get_ref<const std::string&>()))
                return bad(std::string("/runtime/functions/") + function +
                           ": the name of an exported function is required");
            *symbol = renamed->get<std::string>();
        }
    }
    return manifest;
}

Result<Manifest> read_manifest(const std::filesystem::path& file) {
    const auto bad = [&](const std::string& what) {
        return Error{"OpenXR runtime manifest " + fs::path_to_utf8(file) + " " + what,
                     "reinstall the headset's software, or choose another active OpenXR runtime"};
    };
    std::error_code ec;
    // A relative library_path starts at the folder of the file itself: the active runtime is often a link to it.
    const std::filesystem::path resolved = std::filesystem::canonical(file, ec);
    if (ec) return bad("does not exist");
    if (!std::filesystem::is_regular_file(resolved, ec) || ec) return bad("is not a file");
    std::ifstream in(resolved, std::ios::binary);
    if (!in) return bad("cannot be opened");
    std::string text(kMaxManifestBytes + 1, '\0');
    in.read(text.data(), static_cast<std::streamsize>(text.size()));
    text.resize(static_cast<std::size_t>(in.gcount()));
    return parse_manifest(text, resolved);
}

Environment Environment::system() {
    Environment e;
#if defined(__ANDROID__)
    e.os = Os::Android;
#elif defined(_WIN32)
    e.os = Os::Windows;
#elif defined(__APPLE__)
    e.os = Os::MacOs;
#elif defined(__linux__)
    e.os = Os::Linux;
#endif
    // The "Architecture/ABI Identifiers" of the loader specification.
#if defined(__x86_64__) || defined(_M_X64)
    e.arch = "x86_64";
#elif defined(__i386__) || defined(_M_IX86)
    e.arch = "i686";
#elif defined(__aarch64__) || defined(_M_ARM64)
    e.arch = "aarch64";
#elif defined(__arm__) && defined(__ANDROID__)
    e.arch = "armv7a-vfp";
#elif defined(__riscv) && __riscv_xlen == 64
    e.arch = "riscv64";
#endif
    e.elevated = sys::process_is_elevated();
    e.variable = [](const char* name) { return sys::environment_path(name); };
    e.registry = [] { return sys::registry_active_runtime(); };
#if defined(__ANDROID__)
    e.broker = [] { return query_brokers(); };
#endif
    return e;
}

namespace {

// Something is there under that name: a file, a folder or a link, also a link to nothing.
bool present(const std::filesystem::path& p) {
    std::error_code ec;
    const std::filesystem::file_status status = std::filesystem::symlink_status(p, ec);
    return !ec && status.type() != std::filesystem::file_type::not_found;
}

Discovery take(const std::filesystem::path& file, const char* source) {
    Discovery found;
    found.source = source;
    found.file = file;
    Result<Manifest> manifest = read_manifest(file);
    if (manifest)
        found.manifest = std::move(manifest).value();
    else
        found.problem = manifest.error();
    return found;
}

// active_runtime.<arch>.json, then active_runtime.json, in each folder before the next one.
std::optional<Discovery> search(const std::vector<std::filesystem::path>& folders, const std::string& arch) {
    for (const std::filesystem::path& folder : folders) {
        if (!arch.empty()) {
            const std::filesystem::path file = folder / ("active_runtime." + arch + ".json");
            if (present(file)) return take(file, "active_runtime");
        }
        const std::filesystem::path file = folder / "active_runtime.json";
        if (present(file)) return take(file, "active_runtime");
    }
    return std::nullopt;
}

}  // namespace

Discovery discover(const Environment& env, const std::filesystem::path& given) {
    if (!given.empty()) return take(given, "given");
    const auto variable = [&](const char* name) -> std::optional<std::filesystem::path> {
        if (env.elevated || !env.variable) return std::nullopt;
        std::optional<std::filesystem::path> value = env.variable(name);
        if (value && value->empty()) value.reset();
        return value;
    };
    if (const auto file = variable("XR_RUNTIME_JSON")) {
        Discovery found = take(*file, "XR_RUNTIME_JSON");
        if (found.problem) found.problem->hint = "fix or unset the XR_RUNTIME_JSON environment variable";
        return found;
    }
    if (env.os == Os::Windows) {
        if (env.registry)
            if (const auto file = env.registry(); file && !file->empty()) return take(*file, "registry");
        return {};
    }
    if (env.os == Os::Linux) {
        // The XDG base folders; a relative path in them is ignored, as that specification says.
        std::vector<std::filesystem::path> folders;
        const auto add = [&](const std::filesystem::path& base) {
            if (base.is_absolute()) folders.push_back(base / "openxr" / "1");
        };
        if (const auto home = variable("XDG_CONFIG_HOME"); home && home->is_absolute())
            add(*home);
        else if (const auto user = variable("HOME"))
            add(*user / ".config");
        if (const auto dirs = variable("XDG_CONFIG_DIRS")) {
            const std::string list = fs::path_to_utf8(*dirs);
            std::size_t start = 0;
            while (start <= list.size() && folders.size() < 64) {
                std::size_t end = list.find(':', start);
                if (end == std::string::npos) end = list.size();
                if (end > start) add(fs::path_from_utf8(list.substr(start, end - start)));
                start = end + 1;
            }
        } else {
            add(env.root / "etc" / "xdg");
        }
        add(env.root / "etc");
        return search(folders, env.arch).value_or(Discovery{});
    }
    if (env.os == Os::Android) {
        // A broker that cannot be used does not end the search: the next one and the folders may name a runtime. Only
        // when nothing does is its answer the problem.
        Discovery refused;
        if (env.broker)
            for (const BrokerReply& reply : env.broker()) {
                Result<std::optional<Manifest>> manifest = broker_manifest(reply);
                if (manifest && *manifest) {
                    Discovery found;
                    found.source = "broker";
                    found.file = (*manifest)->file;
                    found.manifest = std::move(**manifest);
                    return found;
                }
                if (!manifest && !refused.problem) {
                    refused.source = "broker";
                    refused.file = fs::path_from_utf8(reply.uri);
                    refused.problem = manifest.error();
                }
            }
        std::vector<std::filesystem::path> folders;
        for (const char* partition : {"product", "odm", "oem", "vendor", "system"})
            folders.push_back(env.root / partition / "etc" / "openxr" / "1");
        return search(folders, env.arch).value_or(refused);
    }
    return {};  // macOS, iOS and the web have no place where a runtime registers itself
}

}  // namespace fa::xr
