#include "fa/mcp/http_head.h"

#include <algorithm>
#include <cstddef>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/tooling/net.h"

namespace fa {

std::string mcp_error_body(const std::string& message, const std::string& hint) {
    return Json::object(
               {{"jsonrpc", "2.0"},
                {"id", nullptr},
                {"error",
                 Json::object({{"code", -32600}, {"message", message}, {"data", Json::object({{"hint", hint}})}})}})
        .dump(-1, ' ', false, Json::error_handler_t::replace);
}

namespace {

constexpr std::size_t kMaxHeaderLines = 200;

// A value as the answer shows it: cut short, so a long Origin does not fill the client's log.
std::string shown(const std::string& value) {
    constexpr std::size_t kMax = 100;
    return value.size() <= kMax ? value : value.substr(0, kMax) + "...";
}

}  // namespace

const std::string& McpRequestHead::header(const std::string& lowerName) const {
    static const std::string none;
    const auto it = headers.find(lowerName);
    return it == headers.end() ? none : it->second;
}

Result<McpRequestHead> parse_mcp_request_head(std::string_view head) {
    McpRequestHead out;
    const std::vector<std::string> lines = split(head, '\n', false);
    const std::string_view first = lines.empty() ? std::string_view() : trim(lines[0]);
    const std::vector<std::string> parts = split(first, ' ', false);
    if (parts.size() != 3 || parts[0].empty() || parts[1].empty() || parts[2].empty())
        return make_error("The request line is not \"METHOD target HTTP/1.1\".",
                          "Send a POST to the endpoint's URL with an HTTP/1.1 client.");
    if (parts[1][0] != '/')
        return make_error("The request target does not start with '/'.", "Send the path of the endpoint URL.");
    if (parts[2] != "HTTP/1.1" && parts[2] != "HTTP/1.0")
        return make_error("The HTTP version \"" + shown(parts[2]) + "\" is not HTTP/1.1 or HTTP/1.0.",
                          "Use an HTTP/1.1 client.");
    out.method = parts[0];
    out.target = parts[1];
    out.version = parts[2];
    if (lines.size() - 1 > kMaxHeaderLines)
        return make_error("The request has more than " + std::to_string(kMaxHeaderLines) + " header lines.",
                          "Send the few headers a JSON-RPC POST needs.");
    for (std::size_t i = 1; i < lines.size(); ++i) {
        const std::string_view line = trim(lines[i]);
        if (line.empty()) continue;
        if (lines[i][0] == ' ' ||
            lines[i][0] == '\t')  // obsolete line folding: how a proxy and this parser can read two requests
            return make_error("Header line " + std::to_string(i + 1) +
                                  " starts with a space or a tab (obsolete line folding).",
                              "Write each header on one line, starting at the first column.");
        const std::size_t colon = line.find(':');
        if (colon == std::string_view::npos || colon == 0)
            return make_error("Header line " + std::to_string(i + 1) + " has no \"name: value\" shape.",
                              "A header line is a name, a colon and a value.");
        const std::string_view name = line.substr(0, colon);
        if (name.find_first_of(" \t") != std::string_view::npos)
            return make_error("Header line " + std::to_string(i + 1) + " has a space in the header name.",
                              "A header name has no spaces before the colon.");
        const std::string_view value = trim(line.substr(colon + 1));
        for (char c : value) {
            const unsigned char u = static_cast<unsigned char>(c);
            if ((u < 0x20 && u != '\t') || u == 0x7f)
                return make_error("Header line " + std::to_string(i + 1) + " has a control character in its value.",
                                  "Header values are plain text.");
        }
        const std::string key = to_lower(name);
        const auto old = out.headers.find(key);
        if (old != out.headers.end() && old->second != value && (key == "content-length" || key == "host"))
            return make_error("The request repeats " + key + " with another value.", "Send it once.");
        out.headers[key] = std::string(value);
    }
    return out;
}

std::optional<unsigned long long> parse_mcp_content_length(std::string_view value) {
    if (value.empty() || value.size() > 18 || value.find_first_not_of("0123456789") != std::string_view::npos)
        return std::nullopt;
    unsigned long long n = 0;
    for (char c : value) n = n * 10 + static_cast<unsigned long long>(c - '0');
    return n;
}

bool mcp_target_matches(std::string_view target, std::string_view path) {
    return net::constant_time_equal(target, path);
}

std::optional<McpRefusal> mcp_refuse_web_page(const McpRequestHead& head, std::uint16_t port) {
    const std::string portText = std::to_string(port);
    if (head.has("origin")) {
        McpRefusal r;
        r.body = mcp_error_body(
            "This MCP endpoint does not take requests from a web page: the request carries an Origin header (\"" +
                shown(head.header("origin")) + "\").",
            "MCP clients (Claude Code, Codex, curl, scripts) are programs and send no Origin header; leave it out. A "
            "web "
            "page on this computer must not drive the editor, so a browser cannot call this endpoint.");
        return r;
    }
    if (head.has("host")) {
        const std::string host = to_lower(head.header("host"));
        const bool own =
            host == "127.0.0.1:" + portText || host == "localhost:" + portText || host == "[::1]:" + portText;
        if (!own) {
            McpRefusal r;
            r.body = mcp_error_body(
                "This MCP endpoint answers only to 127.0.0.1:" + portText + ", localhost:" + portText +
                    " and [::1]:" + portText + ", and the request's Host is \"" + shown(head.header("host")) + "\".",
                "Connect with the URL the editor gave (http://127.0.0.1:" + portText +
                    "/mcp/<token>). Another Host name is how a web page that rebound its own name to "
                    "127.0.0.1 reaches this computer, so it is refused.");
            return r;
        }
    }
    return std::nullopt;
}

}  // namespace fa
