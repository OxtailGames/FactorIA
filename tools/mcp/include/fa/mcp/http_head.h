// The request head of the MCP HTTP endpoint (fa/mcp/http_server.h) as pure functions, so the fuzz target and the tests
// reach them without a socket: parsing the request line and the headers, the strict Content-Length, the guard against
// web pages (Origin, Host) and the constant-time comparison of the token path.
#pragma once

#include <cstdint>
#include <map>
#include <optional>
#include <string>
#include <string_view>

#include "fa/core/types.h"

namespace fa {

// A JSON-RPC error body (id null, code -32600) for a request the endpoint refuses before it is JSON-RPC: what is wrong
// and a hint.
std::string mcp_error_body(const std::string& message, const std::string& hint);

struct McpRequestHead {
    std::string method, target, version;         // "POST", "/mcp/<token>", "HTTP/1.1"
    std::map<std::string, std::string> headers;  // lower-case names, values trimmed
    // The header's value, "" when absent.
    const std::string& header(const std::string& lowerName) const;
    bool has(const std::string& lowerName) const { return headers.count(lowerName) != 0; }
};

// Parses what comes before the empty line: the request line ("METHOD SP target SP HTTP/1.0|1.1") and the header lines
// ("name: value", ended by CRLF or a bare LF). The error says what is wrong (the server answers 400 with it). Refused:
// a request line that is not three parts, a target that does not start with '/', another HTTP version, a header line
// without a colon or with a name that is empty or has a space in it, a line that starts with a space or a tab (obsolete
// line folding), a control character in a value, more than 200 header lines, and a Content-Length or Host that is
// repeated with another value (two lengths are how requests get smuggled past a proxy).
Result<McpRequestHead> parse_mcp_request_head(std::string_view head);

// A Content-Length value: decimal digits only (at most 18), nullopt otherwise ("12abc", "-1", "", "1e3", a number that
// does not fit are not lengths).
std::optional<unsigned long long> parse_mcp_content_length(std::string_view value);

// The request target equals the endpoint's path, compared without stopping at the first difference.
bool mcp_target_matches(std::string_view target, std::string_view path);

// A refusal of a request that comes from a web page.
struct McpRefusal {
    int status = 403;
    std::string body;  // a JSON-RPC error (application/json): what is wrong and what to do
};

// A web page can reach 127.0.0.1 too (fetch, a form, DNS rebinding), so the endpoint serves only what no page can send:
//   - a request with an Origin header is refused (browsers add it to cross-site requests, and to every fetch with a
//     body; MCP clients are programs and send none);
//   - a request with a Host that is not this endpoint's own address, "127.0.0.1:<port>", "localhost:<port>" or
//     "[::1]:<port>" (case-insensitive, the port exact), is refused: a page that rebound its own name to 127.0.0.1
//     sends its own name.
// A request with no Host at all (HTTP/1.0 from a script) is not refused: a browser always sends one. nullopt = let it
// pass.
std::optional<McpRefusal> mcp_refuse_web_page(const McpRequestHead& head, std::uint16_t port);

}  // namespace fa
