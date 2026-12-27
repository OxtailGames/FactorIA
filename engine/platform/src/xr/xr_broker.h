// Android: what the OpenXR runtime broker answers. The broker is a content provider of the system (or of the runtime's
// package) that names the active runtime's library; the loader specification gives its addresses and columns. The
// answer is another program's data: it is taken as it came (BrokerReply) and checked here, so a test gives the engine
// any answer on any host.
#pragma once

#include <cstddef>
#include <string>
#include <string_view>
#include <vector>

namespace fa::xr {

inline constexpr std::size_t kMaxBrokerRows = 8;         // of the active runtime; more are not read
inline constexpr std::size_t kMaxBrokerFunctions = 64;   // of a runtime's function table
inline constexpr std::size_t kMaxBrokerNameBytes = 255;  // a package name, a file name

// The two brokers, in the order they are asked: the installable one, then the system's.
inline constexpr const char* kBrokerAuthorities[] = {"org.khronos.openxr.runtime_broker",
                                                     "org.khronos.openxr.system_runtime_broker"};

struct BrokerFunction {
    std::string name;    // "xrNegotiateLoaderRuntimeInterface"
    std::string symbol;  // what the library exports it as
};

struct BrokerRow {
    std::string packageName;                // column package_name
    std::string nativeLibDir;               // column native_lib_dir
    std::string soFilename;                 // column so_filename
    std::vector<BrokerFunction> functions;  // the runtime's own table, when has_functions said it has one
};

struct BrokerReply {
    std::string uri;  // what was asked
    std::vector<BrokerRow> rows;
    std::string problem;  // the query threw, or its cursor has not the columns
};

// A package name that can go into a broker's address: letters, digits, "_" and ".".
bool broker_package_name(std::string_view name);

// content://<authority>/openxr/1/abi/<abi>/runtimes/active, or, with a package, .../runtimes/<package>/functions.
std::string broker_uri(std::string_view authority, std::string_view abi, std::string_view package = {});

// Asks both brokers through the framework (xr_broker_android.cpp). Android only.
std::vector<BrokerReply> query_brokers();

}  // namespace fa::xr
