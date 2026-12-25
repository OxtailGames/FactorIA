#include "xr/xr_broker.h"

#include <algorithm>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/openxr.h"
#include "fa/platform/xr_runtime.h"
#include "xr/xr_discovery.h"

namespace fa::xr {

bool broker_package_name(std::string_view name) {
    if (name.empty() || name.size() > kMaxBrokerNameBytes || name.front() == '.') return false;
    return std::all_of(name.begin(), name.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '.';
    });
}

std::string broker_uri(std::string_view authority, std::string_view abi, std::string_view package) {
    std::string uri = "content://" + std::string(authority) + "/openxr/1/abi/" + std::string(abi) + "/runtimes/";
    if (package.empty()) return uri + "active";
    return uri + std::string(package) + "/functions";
}

namespace {

// Why a row cannot be used, or "" with the manifest it stands for.
std::string check_row(const BrokerRow& row, Manifest& out) {
    if (!broker_package_name(row.packageName)) return "package_name is not the name of a package";
    const std::string& dir = row.nativeLibDir;
    if (dir.empty() || dir.size() > kMaxManifestPathBytes || dir.front() != '/' || dir.find('\0') != std::string::npos ||
        !is_valid_utf8(dir))
        return "native_lib_dir is not an absolute path of up to " + std::to_string(kMaxManifestPathBytes) + " bytes";
    for (std::size_t start = 0; start <= dir.size();) {
        const std::size_t end = std::min(dir.find('/', start), dir.size());
        if (std::string_view(dir).substr(start, end - start) == "..") return "native_lib_dir goes up with \"..\"";
        start = end + 1;
    }
    const std::string& so = row.soFilename;
    if (so.size() <= 3 || so.size() > kMaxBrokerNameBytes || !so.ends_with(".so") || so.find('/') != std::string::npos ||
        so.find('\0') != std::string::npos || !is_valid_utf8(so))
        return "so_filename is not the name of a library (\"libsomething.so\")";

    out = Manifest{};
    out.library = fs::path_from_utf8(dir) / fs::path_from_utf8(so);
    out.name = row.packageName;
    out.negotiateFunction = openxr::XR_NEGOTIATE_FUNCTION_NAME;
    // Only the two functions the engine calls by name are read; what else the table renames is not its business.
    for (const BrokerFunction& function : row.functions) {
        std::string* renamed = nullptr;
        if (function.name == openxr::XR_NEGOTIATE_FUNCTION_NAME) renamed = &out.negotiateFunction;
        if (function.name == openxr::XR_INITIALIZE_LOADER_FUNCTION_NAME) renamed = &out.initFunction;
        if (!renamed) continue;
        if (!exported_name(function.symbol))
            return "the function table renames " + function.name + " to what is not the name of a function";
        *renamed = function.symbol;
    }
    return {};
}

}  // namespace

Result<std::optional<Manifest>> broker_manifest(const BrokerReply& reply) {
    const auto bad = [&](const std::string& what) {
        return Error{"the OpenXR runtime broker " + reply.uri + " " + what,
                     "update the headset's system software; if it goes on, send this message with `factoria feedback`"};
    };
    if (reply.rows.empty()) {
        if (!reply.problem.empty())
            return bad("could not be asked: " + runtime_text(reply.problem.data(), reply.problem.size()));
        return std::optional<Manifest>{};
    }
    std::optional<Manifest> chosen;
    std::string refused;
    for (std::size_t i = 0; i < std::min(reply.rows.size(), kMaxBrokerRows); ++i) {
        Manifest manifest;
        if (std::string why = check_row(reply.rows[i], manifest); !why.empty()) {
            if (refused.empty()) refused = std::move(why);
            continue;
        }
        manifest.file = fs::path_from_utf8(reply.uri);
        // Every row is the same active runtime: the loader tries their libraries in order.
        if (!chosen)
            chosen = std::move(manifest);
        else
            chosen->others.push_back(std::move(manifest));
    }
    if (!chosen) return bad("names a runtime that cannot be used: " + refused);
    return chosen;
}

}  // namespace fa::xr
